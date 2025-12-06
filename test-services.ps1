# Test Script for Kafka Microservices Lab

Write-Host "=== Kafka Microservices Lab Test Suite ===" -ForegroundColor Cyan

# Test 1: Basic Order
Write-Host "`nTest 1: Creating a basic order..." -ForegroundColor Green
$body1 = @{
    productName = "Laptop"
    quantity = 2
    price = 999.99
    customerEmail = "test@example.com"
} | ConvertTo-Json

try {
    $response1 = Invoke-RestMethod -Uri "http://localhost:8081/api/orders" -Method POST -Body $body1 -ContentType "application/json"
    Write-Host "✓ Order created: $($response1.id)" -ForegroundColor Green
} catch {
    Write-Host "✗ Failed to create order: $_" -ForegroundColor Red
}

Start-Sleep -Seconds 2

# Test 2: Multiple Orders (Same User - Same Partition)
Write-Host "`nTest 2: Creating 5 orders with same user (testing partitioning)..." -ForegroundColor Green
for ($i=1; $i -le 5; $i++) {
    $body = @{
        productName = "Product $i"
        quantity = $i
        price = 99.99
        customerEmail = "same-user@example.com"
    } | ConvertTo-Json
    
    try {
        $response = Invoke-RestMethod -Uri "http://localhost:8081/api/orders" -Method POST -Body $body -ContentType "application/json"
        Write-Host "✓ Order $i created: $($response.id)" -ForegroundColor Green
    } catch {
        Write-Host "✗ Failed to create order $i" -ForegroundColor Red
    }
    Start-Sleep -Milliseconds 500
}

# Test 3: Error Handling (Invalid Quantity)
Write-Host "`nTest 3: Testing error handling with invalid quantity..." -ForegroundColor Green
$body3 = @{
    productName = "Invalid Product"
    quantity = -5
    price = 99.99
    customerEmail = "error@example.com"
} | ConvertTo-Json

try {
    $response3 = Invoke-RestMethod -Uri "http://localhost:8081/api/orders" -Method POST -Body $body3 -ContentType "application/json"
    Write-Host "✓ Order created (will fail in consumer): $($response3.id)" -ForegroundColor Yellow
} catch {
    Write-Host "✗ Failed to create order: $_" -ForegroundColor Red
}

Start-Sleep -Seconds 2

# Check Health Endpoints
Write-Host "`nChecking service health..." -ForegroundColor Green

try {
    $health1 = Invoke-RestMethod -Uri "http://localhost:8081/actuator/health"
    Write-Host "✓ Order Service: $($health1.status)" -ForegroundColor Green
} catch {
    Write-Host "✗ Order Service: DOWN" -ForegroundColor Red
}

try {
    $health2 = Invoke-RestMethod -Uri "http://localhost:8082/actuator/health"
    Write-Host "✓ Inventory Service: $($health2.status)" -ForegroundColor Green
} catch {
    Write-Host "✗ Inventory Service: DOWN" -ForegroundColor Red
}

try {
    $health3 = Invoke-RestMethod -Uri "http://localhost:8083/actuator/health"
    Write-Host "✓ Notification Service: $($health3.status)" -ForegroundColor Green
} catch {
    Write-Host "✗ Notification Service: DOWN" -ForegroundColor Red
}

Write-Host "`n=== Test Complete ===" -ForegroundColor Cyan
Write-Host "`nVerification Steps:" -ForegroundColor Yellow
Write-Host "1. Check Kafka UI: http://localhost:8080"
Write-Host "2. Check PostgreSQL: docker exec -it postgres-order psql -U postgres -d orderdb -c 'SELECT * FROM orders;'"
Write-Host "3. Check MongoDB: docker exec -it mongodb-inventory mongosh -u admin -p admin --authenticationDatabase admin --eval 'use inventorydb; db.inventory.find().pretty()'"
Write-Host "4. Check MariaDB: docker exec -it mariadb-notification mysql -u notifuser -pnotifpass notificationdb -e 'SELECT * FROM notifications;'"
