# SmartCanteen

**Application de gestion de cantine basée sur une architecture microservices.**

SmartCanteen est une application permettant de centraliser la gestion des plats, des menus, des disponibilités et des commandes d'une cantine. Elle propose deux espaces : Administrateur et Client.

##  Objectifs du projet

- Faciliter la gestion des plats et des menus.
- Permettre aux clients de consulter les menus publiés.
- Gérer les disponibilités et les quantités des plats.
- Permettre aux clients de consulter ses commandes et leur statut (confirmée ou annulée).
- Assurer une communication fiable entre les microservices.
- Sécuriser l'accès aux fonctionnalités selon les rôles des utilisateurs.

## Profils utilisateurs

### Administrateur

- Gérer les plats et leurs catégories.
- Créer, modifier, publier et annuler des menus.
- Consulter et gérer les disponibilités des plats.
- Définir et valider les quantités nécessaires.
- Consulter et gérer les commandes.

### Client

- Créer un compte et s'authentifier.
- Consulter les menus publiés et leurs plats.
- Vérifier les disponibilités avant de commander.
- Passer des commandes et consulter leur état.
- Consulter ses notifications.

##  Architecture technique

Le backend repose sur une architecture microservices développée avec Spring Boot.

| Composant | Responsabilité | Port |
|---|---|---:|
| API Gateway | Point d'entrée des requêtes | 8080 |
| Config Server | Centralisation des configurations | 8888 |
| Eureka Server | Découverte des services | 8761 |
| MS Auth | Authentification et gestion des utilisateurs | 8084 |
| MS Menu | Gestion des menus et des plats | 8081 |
| MS Availability | Gestion des disponibilités | 8082 |
| MS Commande | Gestion des commandes et notifications | 8083 |
| RabbitMQ | Messagerie asynchrone | 5672 |

##  Technologies utilisées

### Backend

- Java 21
- Spring Boot
- Spring Security
- Spring Data JPA
- Spring Cloud Gateway
- Spring Cloud Netflix Eureka
- Spring Cloud Config
- Spring RestClient

### Frontend

- Flutter
- Dart

### Base de données et communication

- MariaDB
- Flyway
- RabbitMQ

### Sécurité

- JWT (Access Token et Refresh Token)
- BCrypt

##  Communication entre microservices

Deux modes de communication sont utilisés :

- **Communication synchrone :** les échanges HTTP/REST sont réalisés avec `RestClient`, notamment pour consulter les menus et gérer les disponibilités lors d'une commande.
- **Communication asynchrone :** RabbitMQ permet de transmettre les événements entre les microservices.

Deux événements principaux sont gérés :

- `CommandeCreeeEvent` : transmission des informations d'une commande à MS Availability pour conserver un historique.
- `MenuAnnuleEvent` : notification de MS Commande lorsqu'un menu est annulé.

##  Sécurité

L'authentification est assurée par MS Auth avec Spring Security et JWT.

- Access Token avec une durée de validité de 15 minutes.
- Refresh Token avec une durée de validité de 7 jours.
- Gestion des rôles `ADMIN` et `CLIENT`.
- Protection des routes selon les autorisations.
- Vérification des tokens au niveau de la Gateway et des microservices.

##  Structure du dépôt

```text
SmartCanteen/
│
├── ConfigServer/
├── DiscoveryServer/
├── GatewayServer/
├── config-repo/
│
├── ms-auth/
├── ms-menu/
├── ms-availability/
├── ms-cmd/
│
├── frontend/
│   ├── lib/
│   ├── android/
│   ├── ios/
│   ├── web/
│   ├── pubspec.yaml
│   └── ...
│
└── README.md
```

##  Exécution du projet

### Prérequis

- JDK 21
- Maven
- Flutter SDK
- XAMPP (MariaDB)
- Docker Desktop (RabbitMQ)
- IDE compatible avec Java et Flutter

### Démarrage du backend

1. Lancer XAMPP et démarrer MySQL (MariaDB).
2. Démarrer le conteneur RabbitMQ avec Docker :

   ```bash
   docker start smartcanteen-rabbitmq
   ```

3. Démarrer le Config Server.
4. Démarrer le Discovery Server (Eureka).
5. Démarrer les microservices :
    - MS Auth
    - MS Menu
    - MS Availability
    - MS Commande
6. Démarrer l'API Gateway.

### Démarrage du frontend

Depuis le dossier `frontend/` :

```bash
flutter pub get
flutter run
```

##  État du projet

Le backend des différents microservices est développé avec les fonctionnalités principales de gestion, de communication et de sécurité.

Le frontend Flutter est en cours de développement, avec les interfaces des espaces Client et Administrateur.


