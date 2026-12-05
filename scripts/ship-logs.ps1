# FinShield: ship logs into the Wazuh manager (crAPI access log + gateway decision log).
# Streams each container's stdout into a file the manager tails (localfile).
# Native cmd pipes (PowerShell's object pipeline buffers and locks files).
# Run in its own terminal; Ctrl-C stops both. Re-runnable.
$docker = 'C:\Program Files\Docker\Docker\resources\bin\docker.exe'

# crAPI nginx access log -> /var/ossec/logs/crapi-web-access.log
Start-Process -NoNewWindow cmd -ArgumentList '/c',"`"$docker`" logs -f --since 1s crapi-web 2>&1 | `"$docker`" exec -i finshield-wazuh tee -a /var/ossec/logs/crapi-web-access.log >nul"

# Gateway decision log (JSON) -> /var/ossec/logs/finshield-gateway.json  (only the JSON lines)
Start-Process -NoNewWindow cmd -ArgumentList '/c',"`"$docker`" logs -f --since 1s finshield-gateway 2>&1 | findstr /C:`"\`"decision\`"`" | `"$docker`" exec -i finshield-wazuh tee -a /var/ossec/logs/finshield-gateway.json >nul"

Write-Host "Shipping crapi-web access log and finshield-gateway decision log into finshield-wazuh."
Write-Host "Press Ctrl-C to stop (closes this window's shippers)."
while ($true) { Start-Sleep 60 }
