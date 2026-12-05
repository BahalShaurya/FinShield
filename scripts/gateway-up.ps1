# FinShield Phase 4: stand up the hardening gateway (OpenResty) in front of crAPI.
# Listens on 127.0.0.1:8880 and proxies to crapi-web:80 on crAPI's docker network.
# Reproducible: re-running recreates the container with the current nginx.conf.
$ErrorActionPreference = 'Stop'
$docker = 'C:\Program Files\Docker\Docker\resources\bin\docker.exe'
$root = Split-Path $PSScriptRoot -Parent
$img = 'openresty/openresty:alpine'
$net = 'docker_default'   # crAPI's compose network (crapi-web lives here)

& $docker pull $img | Out-Null
& $docker rm -f finshield-gateway 2>$null | Out-Null
& $docker run -d --name finshield-gateway --network $net -m 192m `
    -p 127.0.0.1:8880:8880 `
    -v "$root\gateway\nginx.conf:/usr/local/openresty/nginx/conf/nginx.conf:ro" `
    $img | Out-Null
Start-Sleep 4
$cfg = & $docker exec finshield-gateway openresty -t 2>&1
Write-Host $cfg
& $docker ps --filter name=finshield-gateway --format '{{.Names}} {{.Status}} {{.Ports}}'
Write-Host "Hardened entry: http://127.0.0.1:8880  (crAPI direct remains http://127.0.0.1:8888)"
