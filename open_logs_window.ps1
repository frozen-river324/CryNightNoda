param(
    [string]$RemoteHost = "localroot",
    [string]$RemoteDir = "/opt/p2pool-node"
)

$remoteCmd = "cd '$RemoteDir'; docker compose --env-file .env logs -f --since=5m monerod p2pool | grep --line-buffered -E 'Synced|monerod is|not synchronized|busy syncing|Stratum|SideChain|WARNING|ERROR'"
$fullCmd = "ssh $RemoteHost `"$remoteCmd`""

Start-Process pwsh -ArgumentList "-NoExit", "-Command", $fullCmd | Out-Null
Write-Host "Opened logs window for $RemoteHost ($RemoteDir)."
