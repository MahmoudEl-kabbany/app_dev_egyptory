# Frees the Firebase emulator ports after `firebase emulators:start` is stopped.
#
# On Windows, Ctrl+C often leaves the Firestore emulator (a java process)
# running, so the next start fails with "port taken". Run this, then start the
# emulators again:
#
#   powershell -ExecutionPolicy Bypass -File scripts\kill-emulators.ps1
#
# Only processes that are Firebase emulators are stopped (checked by their
# command line), so other apps on these ports, such as XAMPP, are left alone.
# Ports match firebase.json.

$ports = 4000, 4400, 4500, 5001, 8085, 9099, 9150, 9199
$emulator = 'firebase|cloud-firestore-emulator|cloud-storage-rules|firebase-tools'

$pids = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue |
  Where-Object { $ports -contains $_.LocalPort } |
  Select-Object -ExpandProperty OwningProcess -Unique

if (-not $pids) {
  Write-Host 'All emulator ports are free.'
  exit 0
}

foreach ($id in $pids) {
  $proc = Get-CimInstance Win32_Process -Filter "ProcessId=$id"
  if (-not $proc) { continue } # already exited (the CLI quits when Firestore stops)
  $usedPorts = (Get-NetTCPConnection -State Listen -OwningProcess $id -ErrorAction SilentlyContinue |
    Where-Object { $ports -contains $_.LocalPort }).LocalPort -join ', '
  if ($proc.CommandLine -match $emulator) {
    Stop-Process -Id $id -Force -ErrorAction SilentlyContinue
    Write-Host "Stopped emulator PID $id (ports $usedPorts)"
  } else {
    Write-Host "Left PID $id alone on ports $usedPorts : $($proc.Name) is not a Firebase emulator"
  }
}
