# Kafka Microservices Lab - Complete Setup

## Project Structure

```
tpmicroservice/
├── docker-compose-infra.yml    # Infrastructure setup
├── order-service/              # Producer service (PostgreSQL)
├── inventory-service/          # Consumer service (MongoDB)
├── notification-service/       # Consumer service (MariaDB)
└── README.md
```

## Quick Start Guide

### 1. Start Infrastructure

Start Kafka, PostgreSQL, MongoDB, MariaDB, and Kafka UI:

```powershell
docker-compose -f docker-compose-infra.yml up -d
```

Verify all containers are running:

```powershell
docker ps
```

You should see 5 containers: kafka, postgres-order, mongodb-inventory, mariadb-notification, kafka-ui

### 2. Build All Services

Open 3 PowerShell terminals and build each service:

**Terminal 1 - Order Service:**
```powershell
cd order-service
mvn clean package
```

**Terminal 2 - Inventory Service:**
```powershell
cd inventory-service
mvn clean package
```

**Terminal 3 - Notification Service:**
```powershell
cd notification-service
mvn clean package
```

### 3. Run All Services

Keep the 3 terminals open and run:

**Terminal 1 - Order Service (Port 8081):**
```powershell
cd order-service
mvn spring-boot:run
```

**Terminal 2 - Inventory Service (Port 8082):**
```powershell
cd inventory-service
mvn spring-boot:run
```

**Terminal 3 - Notification Service (Port 8083):**
```powershell
cd notification-service
mvn spring-boot:run
```

### 4. Test the System

Create an order using curl (open a 4th terminal):

```powershell
curl -X POST http://localhost:8081/api/orders `
  -H "Content-Type: application/json" `
  -d '{
    "productName": "Laptop",
    "quantity": 2,
    "price": 999.99,
    "customerEmail": "customer@example.com"
  }'
```

Or using Invoke-RestMethod:

```powershell
$body = @{
    productName = "Laptop"
    quantity = 2
    price = 999.99
    customerEmail = "customer@example.com"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8081/api/orders" -Method POST -Body $body -ContentType "application/json"
```

## Verification

### Check Services Health

```powershell
# Order Service
curl http://localhost:8081/actuator/health

# Inventory Service
curl http://localhost:8082/actuator/health

# Notification Service
curl http://localhost:8083/actuator/health
```

### Check Databases

**PostgreSQL (Order Service):**
```powershell
docker exec -it postgres-order psql -U postgres -d orderdb -c "SELECT * FROM orders;"
```

**MongoDB (Inventory Service):**
```powershell
docker exec -it mongodb-inventory mongosh -u admin -p admin --authenticationDatabase admin --eval "use inventorydb; db.inventory.find().pretty()"
```

**MariaDB (Notification Service):**
```powershell
docker exec -it mariadb-notification mysql -u notifuser -pnotifpass notificationdb -e "SELECT * FROM notifications;"
```

### Check Kafka UI

Open your browser and navigate to:
- **Kafka UI:** http://localhost:8080

You can see:
- Topics: `order-events`, `order-events-dlq`
- Messages and partitions
- Consumer groups

## Features Implemented

### Part 1: Basic Producer-Consumer Pattern
- ✅ Order Service publishes events to Kafka
- ✅ Inventory Service consumes events
- ✅ PostgreSQL for orders
- ✅ MongoDB for inventory

### Part 2: Multiple Consumers
- ✅ Notification Service as second consumer
- ✅ MariaDB for notifications
- ✅ Independent consumer groups
- ✅ Parallel event processing

### Part 3: Advanced Features
- ✅ **Partitioning:** 3 partitions for scalability
- ✅ **Partition Keys:** Customer email for ordering
- ✅ **Error Handling:** Dead Letter Queue (DLQ)
- ✅ **Manual Acknowledgment:** Better control
- ✅ **Health Checks:** Kafka connectivity monitoring
- ✅ **Kafka UI:** Visual monitoring

## Testing Scenarios

### Test 1: Basic Order Flow

```powershell
$body = @{
    productName = "Smartphone"
    quantity = 1
    price = 699.99
    customerEmail = "john@example.com"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8081/api/orders" -Method POST -Body $body -ContentType "application/json"
```

Expected: Order saved in PostgreSQL, inventory reserved in MongoDB, notification sent in MariaDB

### Test 2: Partitioning (Same User)

Create 5 orders with the same email to see partition routing:

```powershell
for ($i=1; $i -le 5; $i++) {
    $body = @{
        productName = "Product $i"
        quantity = $i
        price = 99.99
        customerEmail = "same-user@example.com"
    } | ConvertTo-Json
    
    Invoke-RestMethod -Uri "http://localhost:8081/api/orders" -Method POST -Body $body -ContentType "application/json"
    Start-Sleep -Seconds 1
}
```

Check Kafka UI to see all messages in the same partition.

### Test 3: Error Handling (Invalid Quantity)

```powershell
$body = @{
    productName = "Invalid Product"
    quantity = -5
    price = 99.99
    customerEmail = "error@example.com"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8081/api/orders" -Method POST -Body $body -ContentType "application/json"
```

Expected: Message sent to DLQ (`order-events-dlq` topic)

### Test 4: Load Test

Create 20 orders rapidly:

```powershell
for ($i=1; $i -le 20; $i++) {
    $body = @{
        productName = "Product $i"
        quantity = (Get-Random -Minimum 1 -Maximum 10)
        price = (Get-Random -Minimum 50 -Maximum 1000)
        customerEmail = "user$i@example.com"
    } | ConvertTo-Json
    
    Invoke-RestMethod -Uri "http://localhost:8081/api/orders" -Method POST -Body $body -ContentType "application/json"
}
```

## Troubleshooting

### Kafka Connection Issues

If services can't connect to Kafka:

```powershell
# Check Kafka logs
docker logs kafka

# Restart Kafka
docker-compose -f docker-compose-infra.yml restart kafka
```

### Database Connection Issues

```powershell
# Check container status
docker ps

# Check logs
docker logs postgres-order
docker logs mongodb-inventory
docker logs mariadb-notification
```

### Port Already in Use

If ports 8081, 8082, or 8083 are already in use:

```powershell
# Find process using port
netstat -ano | findstr :8081

# Kill process (replace PID with actual process ID)
taskkill /PID <PID> /F
```

## Clean Up

### Stop Services

Press `Ctrl+C` in each terminal running the services.

### Stop Infrastructure

```powershell
docker-compose -f docker-compose-infra.yml down
```

### Remove Volumes (Delete all data)

```powershell
docker-compose -f docker-compose-infra.yml down -v
```

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                          Client / API                           │
└────────────────────────────┬────────────────────────────────────┘
                             │ POST /api/orders
                             ▼
                  ┌──────────────────────┐
                  │   Order Service      │
                  │   (Port 8081)        │
                  │   PostgreSQL         │
                  └──────────┬───────────┘
                             │ Publishes event
                             ▼
                  ┌──────────────────────┐
                  │   Apache Kafka       │
                  │   (3 Partitions)     │
                  │   Topic: order-events│
                  └──────┬──────┬────────┘
                         │      │
            ┌────────────┘      └────────────┐
            │                                │
            ▼                                ▼
┌───────────────────────┐      ┌───────────────────────┐
│ Inventory Service     │      │ Notification Service  │
│ (Port 8082)           │      │ (Port 8083)           │
│ Consumer Group: inv   │      │ Consumer Group: notif │
│ MongoDB               │      │ MariaDB               │
└───────────────────────┘      └───────────────────────┘
```

## Key Concepts Demonstrated

1. **Event-Driven Architecture:** Services communicate through events
2. **Loose Coupling:** Services don't know about each other
3. **Scalability:** Partitions enable parallel processing
4. **Reliability:** DLQ for error handling
5. **Polyglot Persistence:** Different databases for different services
6. **Health Monitoring:** Actuator endpoints
7. **Consumer Groups:** Independent consumption
8. **Manual Acknowledgment:** Control over message processing

## Next Steps

1. Add authentication and authorization
2. Implement saga pattern for distributed transactions
3. Add service discovery (Eureka)
4. Implement circuit breakers (Resilience4j)
5. Add distributed tracing (Zipkin)
6. Containerize services with Docker
7. Deploy to Kubernetes
8. Add monitoring with Prometheus/Grafana

## Resources

- [Apache Kafka Documentation](https://kafka.apache.org/documentation/)
- [Spring Kafka](https://spring.io/projects/spring-kafka)
- [Microservices Patterns](https://microservices.io/patterns/)
