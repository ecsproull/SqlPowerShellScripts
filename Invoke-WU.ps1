# On: each Windows machine — C:\SqlScripts\Invoke-WU.ps1
$ErrorActionPreference = 'Stop'
Start-Transcript "C:\SqlScripts\wu-logs\wu-$(Get-Date -f yyyyMMdd).log" -Append

function Test-PendingReboot {
  $k = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion'
  (Test-Path "$k\Component Based Servicing\RebootPending") -or
  (Test-Path "$k\WindowsUpdate\Auto Update\RebootRequired")
}

$s    = New-Object -ComObject Microsoft.Update.Session
# Type='Software' excludes WU-delivered drivers (likely network-degradation source)
$r    = $s.CreateUpdateSearcher().Search("IsInstalled=0 and IsHidden=0 and Type='Software'")
$coll = New-Object -ComObject Microsoft.Update.UpdateColl
foreach ($u in $r.Updates) { if (-not $u.EulaAccepted) { $u.AcceptEula() }; [void]$coll.Add($u) }

if ($coll.Count) {
  $d = $s.CreateUpdateDownloader(); $d.Updates = $coll; [void]$d.Download()
  $i = $s.CreateUpdateInstaller();  $i.Updates = $coll; $i.ForceQuiet = $true
  $res = $i.Install()
  "Installed $($coll.Count): Result=$($res.ResultCode) RebootRequired=$($res.RebootRequired)"
}

if (Test-PendingReboot) { "Rebooting"; Stop-Transcript; Restart-Computer -Force }
Stop-Transcript