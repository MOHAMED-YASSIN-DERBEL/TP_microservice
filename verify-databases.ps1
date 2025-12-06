# Verify databases

Write-Host "=== Verifying Databases ===" -ForegroundColor Cyan

# PostgreSQL
Write-Host "`nPostgreSQL (Order Service):" -ForegroundColor Green
docker exec -it postgres-order psql -U postgres -d orderdb -c "SELECT id, product_name, quantity, price, customer_email, status, created_at FROM orders ORDER BY id DESC LIMIT 5;"

# MongoDB
Write-Host "`nMongoDB (Inventory Service):" -ForegroundColor Green
docker exec -it mongodb-inventory mongosh -u admin -p admin --authenticationDatabase admin --eval "use inventorydb; db.inventory.find().sort({_id:-1}).limit(5).pretty()"

# MariaDB
Write-Host "`nMariaDB (Notification Service):" -ForegroundColor Green
docker exec -it mariadb-notification mysql -u notifuser -pnotifpass notificationdb -e "SELECT id, order_id, recipient_email, LEFT(message, 50) as message, status, sent_at FROM notifications ORDER BY id DESC LIMIT 5;"

Write-Host "`n=== Verification Complete ===" -ForegroundColor Cyan
