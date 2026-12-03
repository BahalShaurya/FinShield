# FinShield Phase 3: ship crAPI's nginx access log into the Wazuh manager.
# Streams crapi-web's stdout straight into the manager container's own log file
# (/var/ossec/logs/crapi-web-access.log), which the manager tails via a localfile.
# Uses a native cmd pipe (PowerShell's object pipeline buffers and locks files).
# Run in its own terminal; Ctrl-C to stop. Re-runnable.
$docker = 'C:\Program Files\Docker\Docker\resources\bin\docker.exe'
Write-Host "Shipping crapi-web -> finshield-wazuh:/var/ossec/logs/crapi-web-access.log (Ctrl-C to stop)"
cmd /c "`"$docker`" logs -f --since 1s crapi-web 2>&1 | `"$docker`" exec -i finshield-wazuh tee -a /var/ossec/logs/crapi-web-access.log >nul"
