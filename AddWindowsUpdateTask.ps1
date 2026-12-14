$a  = New-ScheduledTaskAction -Execute powershell.exe -Argument '-NoProfile -ExecutionPolicy Bypass -File C:\SqlScripts\Invoke-WU.ps1'
$t  = New-ScheduledTaskTrigger -Daily -At 2am          # stagger per machine
$p  = New-ScheduledTaskPrincipal -UserId SYSTEM -RunLevel Highest
$st = New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Hours 3) -StartWhenAvailable
Register-ScheduledTask -TaskName 'Nightly WU' -Action $a -Trigger $t -Principal $p -Settings $st

# Stop the built-in scheduler from staging updates on its own timeline
$au = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'
New-Item $au -Force | Out-Null
Set-ItemProperty $au AUOptions 2                       # notify only; your task does the installing
Set-ItemProperty $au NoAutoRebootWithLoggedOnUsers 0
Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' ExcludeWUDriversInQualityUpdate 1 -Type DWord
# Kill LAN peer sharing of update files
New-Item 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' -Force | Out-Null
Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' DODownloadMode 0