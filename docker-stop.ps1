# Stop Docker Compose

Write-Host "Stopping all services..." -ForegroundColor Yellow
docker-compose down

Write-Host "`nAll services stopped." -ForegroundColor Green
Write-Host "To remove volumes (delete all data), run: docker-compose down -v" -ForegroundColor Yellow
