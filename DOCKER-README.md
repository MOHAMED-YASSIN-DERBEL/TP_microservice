# Docker Deployment Guide

## 🐳 Architecture Docker

Chaque microservice a son propre Dockerfile utilisant un build multi-stage :
- **Stage 1 (Build):** Maven compile le projet
- **Stage 2 (Runtime):** Image JRE légère pour exécuter l'application

## 📁 Structure

```
tpmicroservice/
├── docker-compose.yml              # Orchestration complète
├── docker-compose-infra.yml        # Infrastructure seule
├── order-service/
│   ├── Dockerfile                  # Build order-service
│   └── .dockerignore
├── inventory-service/
│   ├── Dockerfile                  # Build inventory-service
│   └── .dockerignore
├── notification-service/
│   ├── Dockerfile                  # Build notification-service
│   └── .dockerignore
├── docker-start.ps1                # Démarrer tout
├── docker-stop.ps1                 # Arrêter tout
└── docker-logs.ps1                 # Voir les logs
```

## 🚀 Démarrage Rapide

### Option 1 : Tout avec Docker Compose (Recommandé)

```powershell
# Démarrer tout (infrastructure + microservices)
.\docker-start.ps1

# Ou manuellement
docker-compose build
docker-compose up -d
```

### Option 2 : Infrastructure seulement

```powershell
# Démarrer uniquement Kafka et les bases de données
.\start-infrastructure.ps1

# Puis lancer les services localement avec Maven
cd order-service; mvn spring-boot:run
cd inventory-service; mvn spring-boot:run
cd notification-service; mvn spring-boot:run
```

## 📦 Build des Images Docker

### Build tous les services

```powershell
docker-compose build
```

### Build un service spécifique

```powershell
# Order Service
docker build -t order-service:latest ./order-service

# Inventory Service
docker build -t inventory-service:latest ./inventory-service

# Notification Service
docker build -t notification-service:latest ./notification-service
```

## 🎯 Commandes Docker Compose

### Démarrer les services

```powershell
# En mode détaché (background)
docker-compose up -d

# Avec logs en temps réel
docker-compose up
```

### Arrêter les services

```powershell
# Arrêter sans supprimer les conteneurs
docker-compose stop

# Arrêter et supprimer les conteneurs
docker-compose down

# Supprimer aussi les volumes (données)
docker-compose down -v
```

### Voir les logs

```powershell
# Tous les services
.\docker-logs.ps1

# Service spécifique
.\docker-logs.ps1 order-service
.\docker-logs.ps1 inventory-service
.\docker-logs.ps1 notification-service

# Ou directement avec docker-compose
docker-compose logs -f order-service
```

### Vérifier le statut

```powershell
# Voir tous les conteneurs
docker-compose ps

# Vérifier les ressources utilisées
docker stats
```

### Redémarrer un service

```powershell
docker-compose restart order-service
docker-compose restart inventory-service
docker-compose restart notification-service
```

## 🔍 Accès aux Services

| Service | URL | Description |
|---------|-----|-------------|
| Order Service | http://localhost:8081 | API REST pour les commandes |
| Inventory Service | http://localhost:8082 | Consumer Kafka + MongoDB |
| Notification Service | http://localhost:8083 | Consumer Kafka + MariaDB |
| Kafka UI | http://localhost:8080 | Interface Kafka |
| PostgreSQL | localhost:5432 | Base de données orders |
| MongoDB | localhost:27017 | Base de données inventory |
| MariaDB | localhost:3306 | Base de données notifications |

## 🧪 Tester l'Application

### Créer une commande

```powershell
# Avec Invoke-RestMethod
$body = @{
    productName = "Laptop"
    quantity = 2
    price = 999.99
    customerEmail = "test@example.com"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8081/api/orders" -Method POST -Body $body -ContentType "application/json"

# Ou utiliser le script de test
.\test-services.ps1
```

### Vérifier les bases de données

```powershell
# PostgreSQL
docker exec -it postgres-order psql -U postgres -d orderdb -c "SELECT * FROM orders;"

# MongoDB
docker exec -it mongodb-inventory mongosh -u admin -p admin --authenticationDatabase admin --eval "use inventorydb; db.inventory.find().pretty()"

# MariaDB
docker exec -it mariadb-notification mysql -u notifuser -pnotifpass notificationdb -e "SELECT * FROM notifications;"

# Ou utiliser le script
.\verify-databases.ps1
```

## 🔧 Configuration

### Variables d'environnement

Les services sont configurés via variables d'environnement dans `docker-compose.yml` :

**Order Service:**
```yaml
SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/orderdb
SPRING_KAFKA_BOOTSTRAP_SERVERS: kafka:29092
```

**Inventory Service:**
```yaml
SPRING_DATA_MONGODB_HOST: mongodb
SPRING_KAFKA_BOOTSTRAP_SERVERS: kafka:29092
```

**Notification Service:**
```yaml
SPRING_DATASOURCE_URL: jdbc:mariadb://mariadb:3306/notificationdb
SPRING_KAFKA_BOOTSTRAP_SERVERS: kafka:29092
```

### Réseau Docker

Tous les services sont sur le même réseau `microservices-network` pour communiquer entre eux.

## 🐛 Dépannage

### Les services ne démarrent pas

```powershell
# Vérifier les logs
docker-compose logs order-service
docker-compose logs inventory-service
docker-compose logs notification-service

# Vérifier que l'infrastructure est prête
docker-compose ps
```

### Rebuild après changement de code

```powershell
# Rebuild et redémarrer
docker-compose up -d --build

# Ou rebuild un service spécifique
docker-compose up -d --build order-service
```

### Erreur de connexion Kafka

```powershell
# Vérifier que Kafka est prêt
docker logs kafka

# Attendre 30 secondes après le démarrage
Start-Sleep -Seconds 30
```

### Port déjà utilisé

```powershell
# Trouver le processus
netstat -ano | findstr :8081

# Arrêter Docker Compose
docker-compose down

# Redémarrer
docker-compose up -d
```

### Nettoyer complètement

```powershell
# Arrêter et supprimer tout
docker-compose down -v

# Supprimer les images
docker rmi order-service inventory-service notification-service

# Nettoyer Docker
docker system prune -a
```

## 📊 Monitoring

### Health Checks

```powershell
# Order Service
curl http://localhost:8081/actuator/health

# Inventory Service
curl http://localhost:8082/actuator/health

# Notification Service
curl http://localhost:8083/actuator/health
```

### Métriques

```powershell
# Métriques Prometheus
curl http://localhost:8081/actuator/prometheus
curl http://localhost:8082/actuator/prometheus
curl http://localhost:8083/actuator/prometheus
```

### Kafka UI

Accédez à http://localhost:8080 pour :
- Voir les topics et partitions
- Consulter les messages
- Monitorer les consumer groups
- Vérifier les offsets

## 🏗️ Build des Images Optimisées

Les Dockerfiles utilisent le pattern multi-stage :

```dockerfile
# Stage 1: Build
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests

# Stage 2: Runtime
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8081
ENTRYPOINT ["java", "-jar", "app.jar"]
```

**Avantages:**
- Image finale légère (JRE seulement, pas de Maven)
- Build rapide avec cache des dépendances
- Sécurité améliorée (moins de surface d'attaque)

## 📈 Scaling

### Scaler un service

```powershell
# Augmenter le nombre d'instances
docker-compose up -d --scale inventory-service=3

# Vérifier
docker-compose ps
```

Note: Pour le scaling en production, utilisez Kubernetes ou Docker Swarm.

## 🚀 Production

Pour la production, considérez :

1. **Utiliser des images taguées**
   ```powershell
   docker tag order-service:latest myregistry/order-service:1.0.0
   ```

2. **Push vers un registry**
   ```powershell
   docker push myregistry/order-service:1.0.0
   ```

3. **Ajouter des health checks**
4. **Configurer les ressources (CPU/RAM)**
5. **Mettre en place un reverse proxy (Nginx)**
6. **Utiliser des secrets pour les mots de passe**
7. **Déployer sur Kubernetes**

## 📚 Ressources

- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Multi-stage Builds](https://docs.docker.com/build/building/multi-stage/)
- [Spring Boot Docker Guide](https://spring.io/guides/gs/spring-boot-docker/)
