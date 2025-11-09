## Idea

User wants to create a social network focused on local tourism near the user's location. The motivation is that typical tourism options (beach or mountains) are limited - beach isn't suitable due to sensitive skin, and mountains are expensive. The app should show nearby tourism options, accessible events (concerts, food fairs, sports events), and promote local city tourism. Sometimes users are bored without knowing what to do. Users should have friends and easily organize outings together. The server already has PHP 8.4, Apache, and MariaDB installed.

## System Architecture (Clean Architecture + DDD)

```
┌─────────────────────────────────────────────┐
│         Presentation Layer (UI/API)         │
│  Controllers, Views, API Endpoints, DTOs    │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│        Application Layer (Use Cases)        │
│  Services, Commands, Queries, Validators    │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│          Domain Layer (Business Logic)      │
│  Entities, Value Objects, Domain Services   │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│       Infrastructure Layer (Tech Details)   │
│  Repositories, Database, External APIs      │
└─────────────────────────────────────────────┘
```

## Core Domain Entities
Key Aggregates:

1. User (Authentication, Profile, Location)
2. Event (Concerts, Fairs, Sports, etc.)
3. Place (Tourist spots, venues)
4. Friendship (Connections between users)
5. Outing (Planned group activities)

## Project Structure

```
├── public/
│   ├── index.php              # Entry point
│   ├── .htaccess              # Apache routing
│   └── assets/                # CSS, JS, images
├── src/
│   ├── Domain/
│   │   ├── User/
│   │   │   ├── Entity/
│   │   │   │   └── User.php
│   │   │   ├── ValueObject/
│   │   │   │   ├── UserId.php
│   │   │   │   ├── Email.php
│   │   │   │   └── Location.php
│   │   │   └── Repository/
│   │   │       └── UserRepositoryInterface.php
│   │   ├── Event/
│   │   ├── Place/
│   │   ├── Friendship/
│   │   └── Outing/
│   ├── Application/
│   │   ├── User/
│   │   │   ├── CreateUser/
│   │   │   │   ├── CreateUserCommand.php
│   │   │   │   └── CreateUserHandler.php
│   │   │   └── FindNearbyUsers/
│   │   ├── Event/
│   │   │   ├── ListNearbyEvents/
│   │   │   └── CreateEvent/
│   │   └── Outing/
│   ├── Infrastructure/
│   │   ├── Persistence/
│   │   │   ├── MariaDB/
│   │   │   │   ├── Connection.php
│   │   │   │   └── UserRepository.php
│   │   │   └── Migrations/
│   │   ├── Http/
│   │   │   ├── Router.php
│   │   │   └── Request.php
│   │   └── Security/
│   │       ├── PasswordHasher.php
│   │       └── CsrfToken.php
│   └── Presentation/
│       ├── Controllers/
│       │   ├── UserController.php
│       │   ├── EventController.php
│       │   └── OutingController.php
│       └── Views/
│           └── templates/
├── config/
│   ├── database.php
│   ├── routes.php
│   └── container.php          # Dependency Injection
├── tests/
│   ├── Unit/
│   └── Integration/
├── vendor/                     # Composer dependencies
├── composer.json
└── .env                    
```