# Build and Run with Docker Compose

Write-Host "=== Building and Starting All Services with Docker ===" -ForegroundColor Cyan

Write-Host "`nStep 1: Building Docker images..." -ForegroundColor Green
docker-compose build

Write-Host "`nStep 2: Starting all services..." -ForegroundColor Green
docker-compose up -d

Write-Host "`nStep 3: Waiting for services to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

Write-Host "`nStep 4: Checking service status..." -ForegroundColor Green
docker-compose ps

Write-Host "`n=== All Services Started ===" -ForegroundColor Cyan
Write-Host "`nServices:" -ForegroundColor Yellow
Write-Host "- Order Service: http://localhost:8081/api/orders" -ForegroundColor White
Write-Host "- Inventory Service: http://localhost:8082/actuator/health" -ForegroundColor White
Write-Host "- Notification Service: http://localhost:8083/actuator/health" -ForegroundColor White
Write-Host "- Kafka UI: http://localhost:8080" -ForegroundColor White

Write-Host "`nTo view logs:" -ForegroundColor Yellow
Write-Host "docker-compose logs -f order-service" -ForegroundColor White
Write-Host "docker-compose logs -f inventory-service" -ForegroundColor White
Write-Host "docker-compose logs -f notification-service" -ForegroundColor White

Write-Host "`nTo stop all services:" -ForegroundColor Yellow
Write-Host "docker-compose down" -ForegroundColor White
