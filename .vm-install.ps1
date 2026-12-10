# Auto-install Weavela and start it. Placed in the VM by the host.
$ErrorActionPreference = "Continue"
$log = "C:\Users\Public\weavela-install.log"
function Log($m) { Add-Content -Path $log -Value ("[" + (Get-Date -Format "HH:mm:ss") + "] " + $m) }
Log "start"
$setup = "C:\Users\Public\Weavela-0.4.0-x64-setup.exe"
if (Test-Path $setup) {
  Log "installing"
  $p = Start-Process $setup -ArgumentList "/S" -Wait -PassThru
  Log ("install exit=" + $p.ExitCode)
} else { Log "setup not found" }
$exe = "C:\Program Files\Weavela\nectarlink-desktop.exe"
if (Test-Path $exe) {
  Log ("installed: " + (Get-Item $exe).VersionInfo.FileVersion)
  # Start it so it publishes a short code
  Start-Process $exe -ArgumentList "--ui-check","--data-dir","C:\Users\Public\weavela-data"
  Log "started"
} else { Log "exe not found" }
Log "done"