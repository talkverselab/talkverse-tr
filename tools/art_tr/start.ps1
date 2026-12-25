$a = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File D:\models\art_local\tr_1225\gen.ps1"
$p = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
$s = New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Hours 12)
Register-ScheduledTask -TaskName "TR art 1225" -Action $a -Principal $p -Settings $s -Force | Out-Null
Start-ScheduledTask -TaskName "TR art 1225"; Start-Sleep 2; (Get-ScheduledTask -TaskName "TR art 1225").State
