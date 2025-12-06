# Quick Start Scripts

# Start infrastructure
Write-Host "Starting infrastructure..." -ForegroundColor Green
docker-compose -f docker-compose-infra.yml up -d

Write-Host "`nWaiting for containers to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

Write-Host "`nChecking container status..." -ForegroundColor Green
docker ps

Write-Host "`nInfrastructure is ready!" -ForegroundColor Green
Write-Host "Kafka UI: http://localhost:8080" -ForegroundColor Cyan
Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "1. Open 3 terminals and navigate to each service directory"
Write-Host "2. Run 'mvn clean package' in each service"
Write-Host "3. Run 'mvn spring-boot:run' in each service"
