# View logs for all services

param(
    [string]$service = ""
)

if ($service -eq "") {
    Write-Host "Showing logs for all services..." -ForegroundColor Green
    docker-compose logs -f
} else {
    Write-Host "Showing logs for $service..." -ForegroundColor Green
    docker-compose logs -f $service
}
