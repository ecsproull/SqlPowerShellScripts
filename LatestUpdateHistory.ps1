$s = New-Object -ComObject Microsoft.Update.Session
$h = $s.CreateUpdateSearcher()
$h.QueryHistory(0, 20) | select Date, Title, ResultCode, ClientApplicationID | ft -AutoSize