# Stop all services and infrastructure

Write-Host "Stopping infrastructure..." -ForegroundColor Yellow
docker-compose -f docker-compose-infra.yml down

Write-Host "Infrastructure stopped." -ForegroundColor Green
Write-Host "To remove volumes (delete all data), run: docker-compose -f docker-compose-infra.yml down -v" -ForegroundColor Yellow
