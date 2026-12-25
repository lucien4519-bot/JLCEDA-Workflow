@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "BRIDGE_SELF=%~f0"
rem Default: STATUS only. Use EasyEDA-Bridge-Stop.bat to stop.
set "BRIDGE_MODE="
if "%~1"=="" set "BRIDGE_MODE=status"
if /i "%~1"=="status" set "BRIDGE_MODE=status"
if /i "%~1"=="start" set "BRIDGE_MODE=start"
if /i "%~1"=="stop" set "BRIDGE_MODE=stop"
if not defined BRIDGE_MODE exit /b 2
powershell.exe -NoProfile -NonInteractive -Command "$src=[IO.File]::ReadAllText($env:BRIDGE_SELF,[Text.Encoding]::UTF8); & ([scriptblock]::Create($src.Substring($src.LastIndexOf('###BRIDGE_PS###')+15)))"
set "rc=%errorlevel%"
if not "%~1"=="" exit /b %rc%
if not "%rc%"=="0" (pause) else (timeout /t 3 /nobreak >nul)
exit /b %rc%
###BRIDGE_PS###
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
$root=Join-Path $HOME '.workbuddy\skills\easyeda-api'
$entry=Join-Path $root 'scripts\bridge-server.mjs'
$port=49626
$mode=$env:BRIDGE_MODE
if($mode -notin 'start','stop','status'){exit 2}
$lock=New-Object Threading.Mutex($false,'Local\JLCEDA_Workflow_Bridge')
if(!$lock.WaitOne(0)){Write-Host '正在切换，请勿重复操作。';exit 1}
function Health([int]$n){
  $h=Invoke-RestMethod -Uri "http://127.0.0.1:$n/health" -TimeoutSec 2 -MaximumRedirection 0
  if($h.service -ne 'easyeda-bridge' -or $h.status -ne 'ok'){throw "端口 $n 不是正常的 EasyEDA Bridge，未操作。"}
  return $h
}
function ShowState($h){Write-Host "Bridge ON | 端口 $port | EDA 窗口 $($h.edaWindowCount) | 处理中 $($h.pendingRequests)";if(!$h.edaConnected){Write-Host '服务已运行。请在 EDA 的 API Gateway 中重新连接，不要再次双击。'}}
try {
  $pattern='^\s*(?:"[^"]*node\.exe"|\S*node(?:\.exe)?)\s+"?'+[regex]::Escape($entry)+'"?\s*$'
  $workers=@(Get-CimInstance Win32_Process -Filter "Name='node.exe'" | Where-Object {($_.CommandLine -replace '/','\') -match $pattern})
  $listeners=@(Get-NetTCPConnection -State Listen | Where-Object {$_.LocalPort -ge 49620 -and $_.LocalPort -le 49629})
  if($workers.Count -gt 1){throw '检测到多个 Bridge，未切换。'}
  if($workers.Count -eq 1){
    $worker=$workers[0];$ports=@($listeners | Where-Object {$_.OwningProcess -eq $worker.ProcessId} | Select-Object -ExpandProperty LocalPort -Unique)
    if($ports.Count -ne 1){throw 'Bridge 进程存在但监听状态不明确，未重复启动。'}
    $port=$ports[0];$h=Health $port
    if($mode -in 'status','start'){ShowState $h;return}
    if($null -eq $h.pendingRequests -or $h.pendingRequests -ne 0){throw '有请求正在执行或状态未知，暂不关闭。'}
    $proc=Get-Process -Id $worker.ProcessId
    if($proc.ProcessName -ne 'node' -or [Math]::Abs(($proc.StartTime-$worker.CreationDate).TotalSeconds) -gt 1){throw '进程已变化，取消关闭。'}
    if((Health $port).pendingRequests -ne 0){throw 'Bridge 正忙，请稍后再试。'}
    Stop-Process -InputObject $proc -ErrorAction Stop
    if(!$proc.WaitForExit(4000)){throw '尚未确认服务退出。'}
    Write-Host "Bridge OFF | 已关闭端口 $port 对应的后台，未关闭 EDA。"
  } else {
    if($listeners.LocalPort -contains $port){throw "端口 $port 已被占用，未启动或关闭任何程序。"}
    if($mode -in 'status','stop'){Write-Host 'Bridge OFF';return}
    if(!(Test-Path -LiteralPath $entry)){throw "未找到 $entry"}
    $node=(Get-Command node.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
    if(!$node){$node=Get-ChildItem "$HOME\.workbuddy\binaries\node\versions\*\node.exe" -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName}
    if(!$node){throw '未找到 Node.js。'}
    $child=Start-Process -FilePath $node -ArgumentList ('"'+$entry+'"') -WorkingDirectory $root -WindowStyle Hidden -PassThru
    $limit=[DateTime]::UtcNow.AddSeconds(8)
    do {
      if($child.HasExited){throw 'Bridge 启动后立即退出，请检查端口和依赖。'}
      $socket=Get-NetTCPConnection -State Listen -OwningProcess $child.Id -ErrorAction SilentlyContinue | Where-Object {$_.LocalPort -ge 49620 -and $_.LocalPort -le 49629} | Select-Object -First 1
      if($socket){$port=$socket.LocalPort;ShowState (Health $port);if($port -ne 49626){Write-Warning '当前端口与项目预设 49626 不同。'};return}
    } while([DateTime]::UtcNow -lt $limit)
    throw '启动状态未确认。请先运行 EasyEDA-Bridge.bat status 检查。'
  }
} catch {Write-Host $_.Exception.Message -ForegroundColor Red;exit 1} finally {$lock.ReleaseMutex();$lock.Dispose()}
