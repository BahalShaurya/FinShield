# FinShield: verify that crAPI is only reachable on loopback.
# Prints every host port Docker publishes and fails if any is bound to a non-loopback address.
# Usage: powershell -File scripts\check-exposure.ps1

$docker = 'C:\Program Files\Docker\Docker\resources\bin\docker.exe'
$now = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
$bad = 0

Write-Output "check-exposure run at $now"
Write-Output ""
Write-Output "== Docker published ports (container -> host binding) =="
$ids = & $docker ps -q
foreach ($id in $ids) {
    $name = & $docker inspect -f '{{.Name}}' $id
    $ports = & $docker port $id
    foreach ($p in $ports) {
        $hostSide = ($p -split ' -> ')[1]
        $ip = $hostSide.Substring(0, $hostSide.LastIndexOf(':'))
        $ok = $ip -in @('127.0.0.1', '[::1]')
        if (-not $ok) { $bad++ }
        $flag = if ($ok) { 'OK' } else { 'EXPOSED' }
        Write-Output ("{0,-8} {1,-35} {2}" -f $flag, $name.TrimStart('/'), $p)
    }
}

Write-Output ""
Write-Output "== Windows listeners on crAPI ports =="
Get-NetTCPConnection -State Listen |
    Where-Object { $_.LocalPort -in 8888, 30080, 8443, 30443, 8025, 5500 } |
    Sort-Object LocalPort |
    Format-Table LocalAddress, LocalPort, OwningProcess -AutoSize | Out-String | Write-Output

if ($bad -gt 0) { Write-Output "RESULT: FAIL ($bad non-loopback bindings)"; exit 1 }
Write-Output "RESULT: PASS (all published ports are loopback-only)"
