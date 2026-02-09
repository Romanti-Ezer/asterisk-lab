# PowerShell script to start Asterisk Lab v2
# Requires Docker Desktop for Windows

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Asterisk Lab v2 - Startup Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get the Windows host IP address
$HOST_IP = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object {
    $_.InterfaceAlias -notlike "*Loopback*" -and 
    $_.InterfaceAlias -notlike "*Docker*" -and
    $_.IPAddress -notlike "169.254.*"
} | Select-Object -First 1).IPAddress

if (-not $HOST_IP) {
    Write-Host "❌ Could not detect host IP address" -ForegroundColor Red
    Write-Host "Please ensure you have a network connection and try again." -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ Detected host IP: $HOST_IP" -ForegroundColor Green

# Update pjsip.conf with the detected IP
Write-Host "✓ Updating PJSIP configuration..." -ForegroundColor Green
$templateContent = Get-Content -Path "config\pjsip.conf.template" -Raw
$configContent = $templateContent -replace "REPLACE_WITH_HOST_IP", $HOST_IP
Set-Content -Path "config\pjsip.conf" -Value $configContent -NoNewline

# Stop existing container if running
Write-Host "✓ Stopping any existing containers..." -ForegroundColor Green
docker-compose down 2>$null

# Build and start the container
Write-Host "✓ Building Docker image (this may take a few minutes on first run)..." -ForegroundColor Green
docker-compose build --no-cache

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to build Docker image" -ForegroundColor Red
    exit 1
}

Write-Host "✓ Starting Asterisk container..." -ForegroundColor Green
docker-compose up -d

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to start container" -ForegroundColor Red
    exit 1
}

# Wait for Asterisk to be ready
Write-Host "✓ Waiting for Asterisk to start..." -ForegroundColor Green
Start-Sleep -Seconds 5

# Check if container is running
$containerStatus = docker-compose ps -q asterisk
if (-not $containerStatus) {
    Write-Host "❌ Container failed to start" -ForegroundColor Red
    Write-Host "Check logs with: docker-compose logs" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  ✅ Asterisk Lab is RUNNING!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Container Management:" -ForegroundColor Cyan
Write-Host "  View logs:    docker-compose logs -f" -ForegroundColor White
Write-Host "  Stop:         docker-compose down" -ForegroundColor White
Write-Host "  Restart:      docker-compose restart" -ForegroundColor White
Write-Host "  CLI access:   docker-compose exec asterisk asterisk -r" -ForegroundColor White
Write-Host ""
Write-Host "📱 SIP Client Configuration:" -ForegroundColor Cyan
Write-Host "  Server:       $HOST_IP" -ForegroundColor White
Write-Host "  Username:     1001" -ForegroundColor White
Write-Host "  Password:     supersecret" -ForegroundColor White
Write-Host "  Port:         5060 (UDP)" -ForegroundColor White
Write-Host ""
Write-Host "📞 Test Extensions:" -ForegroundColor Cyan
Write-Host "  1001 - Hello World message" -ForegroundColor White
Write-Host "  1002 - Echo test (two-way audio test) ⭐" -ForegroundColor White
Write-Host "  1003 - Music on hold" -ForegroundColor White
Write-Host "  1004 - Voicemail test" -ForegroundColor White
Write-Host ""
Write-Host "💡 Tips:" -ForegroundColor Magenta
Write-Host "  • Allow Docker ports 5060 and 10000-10100 UDP in Windows Firewall" -ForegroundColor White
Write-Host "  • Disable VPN for best audio quality" -ForegroundColor White
Write-Host "  • Test two-way audio with extension 1002" -ForegroundColor White
Write-Host "  • Your Ryzen 5 2600X should handle two-way audio perfectly!" -ForegroundColor White
Write-Host ""
