# FinShield Phase 3: stand up the Wazuh manager and load FinShield config + rules.
# Manager-only deployment (no indexer/dashboard) to fit the 16 GB lab; ~270 MiB RAM.
# Reproducible: re-running recreates the container and reloads config/rules.
#
# After this, in a SEPARATE terminal run:  powershell -File scripts\ship-logs.ps1
# Then generate traffic (scripts\phase3_attacks.py) and read alerts with:
#   docker exec finshield-wazuh tail -f /var/ossec/logs/alerts/alerts.json
$ErrorActionPreference = 'Stop'
$docker = 'C:\Program Files\Docker\Docker\resources\bin\docker.exe'
$root = Split-Path $PSScriptRoot -Parent
$img = 'wazuh/wazuh-manager:4.9.2'

Write-Host "1/5 pulling $img ..."
& $docker pull $img | Out-Null

Write-Host "2/5 (re)creating container finshield-wazuh ..."
& $docker rm -f finshield-wazuh 2>$null | Out-Null
# No bind mounts inside /var/ossec: that breaks first-boot config generation.
& $docker run -d --name finshield-wazuh -m 1800m $img | Out-Null

Write-Host "3/5 waiting for first-boot config generation ..."
$ready = $false
for ($i = 0; $i -lt 24; $i++) {
    Start-Sleep 15
    $c = & $docker exec finshield-wazuh sh -c "test -f /var/ossec/etc/ossec.conf && echo ok" 2>$null
    if ($c -eq 'ok') { $ready = $true; break }
}
if (-not $ready) { throw "manager did not initialise in time" }

Write-Host "4/5 installing FinShield config + rules ..."
& $docker cp "$root\wazuh\config\ossec.conf" finshield-wazuh:/var/ossec/etc/ossec.conf
& $docker cp "$root\wazuh\rules\local_rules.xml" finshield-wazuh:/var/ossec/etc/rules/local_rules.xml
& $docker exec finshield-wazuh sh -c "touch /var/ossec/logs/crapi-web-access.log; chown wazuh:wazuh /var/ossec/etc/ossec.conf /var/ossec/etc/rules/local_rules.xml /var/ossec/logs/crapi-web-access.log"

Write-Host "5/5 restarting manager ..."
& $docker restart finshield-wazuh | Out-Null
Start-Sleep 40
$running = & $docker exec finshield-wazuh sh -c "/var/ossec/bin/wazuh-control status | grep -c 'is running'"
Write-Host "done. daemons running: $running. Mem:"
& $docker stats --no-stream --format '{{.Name}} {{.MemUsage}}' finshield-wazuh
Write-Host "`nNext: run scripts\ship-logs.ps1 in another terminal, then scripts\phase3_attacks.py"
