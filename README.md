
# Projet Full Stack – Java 17 (Spring Boot) & Angular 18 avec Docker, Jenkins et Flyway (MySQL)

Ce projet propose une API REST et une interface web pour gérer des équipes et joueurs de football (exemple : OGC Nice), conformément à l'énoncé fourni (liste paginée/triée des équipes et ajout d'une équipe avec/ sans joueurs). 

## Empilement technique
- **Backend** : Java 17, Spring Boot 3, Spring Data JPA, Flyway, MySQL
- **Frontend** : Angular 18 (TypeScript), NGINX pour la mise en prod
- **CI/CD** : Jenkins (Jenkinsfile), Docker & Docker Compose

## Prérequis
- Docker (et Docker Compose)
- Optionnel pour exécution locale : Java 17, Maven 3.9+, Node.js 20+ et Angular CLI 18

## Démarrage rapide (Docker Compose)
```bash
# À la racine du projet
docker compose up -d --build
# Vérifier les logs du backend
docker logs backend-app -f
```

- **Backend API** : http://localhost:8080
  - `GET /api/teams?page=0&size=10&sort=name,asc` : Liste paginée & triée des équipes
  - `POST /api/teams` : Ajout d'une équipe (JSON ci-dessous)
- **Frontend** : http://localhost:4200 (servi par NGINX)

### Exemple de payload JSON pour POST /api/teams
```json
{
  "name": "OGC Nice",
  "acronym": "OGCN",
  "budget": 120000000,
  "players": [
    { "name": "Jean Dupont", "position": "FW" },
    { "name": "Marc Martin", "position": "GK" }
  ]
}
```

## Exécution locale (hors Docker)
### Backend
```bash
cd backend
./mvnw spring-boot:run
```
### Frontend
```bash
cd frontend
npm install
npm run build
# (Optionnel) npm start pour dev
```

## Choix techniques
- **Flyway** : garantit la gestion versionnée du schéma (migrations `V1__init.sql`).
- **Spring Data Pageable & Sort** : prise en charge native de la pagination/tri côté serveur.
- **Docker multi-stage** : images légères en prod (JRE pour backend, NGINX pour frontend).
- **Jenkins** : pipeline déclaratif (build, tests, image, push, déploiement par Compose).

## Tests
- `TeamControllerIT` : test d'intégration minimal de l'API.

## Variables & sécurité
- Secrets (mots de passe, token registre) injectés via variables d'environnement/credentials Jenkins.

## Déploiement
- Personnaliser le `docker-compose.yml` (ports, volumes, variables MYSQL/SPRING).



## Authentification JWT (MySQL via JPA)
- **Users** stockés en base (`users`), gérés par JPA (`JpaUserDetailsService`).
- **Migration Flyway `V2__users.sql`** crée la table et un utilisateur de démo: `admin / admin123` (mot de passe `{noop}` pour démo). 
- **À faire en prod**: migrer vers `{bcrypt}` (ex: BCrypt) et gérer la rotation de clés.

### Exemple de login
```
POST /api/auth/login
{ "username": "admin", "password": "admin123" }
```
Réponse: `{ "token": "<JWT>" }`

Ajoute ensuite l'en-tête `Authorization: Bearer <JWT>` sur les appels API.


### Migration Flyway V3 (admin bcrypt)
- Fichier: `V3__admin_bcrypt.sql`
- Crée/Met à jour l'utilisateur `admin` avec un mot de passe **BCrypt** (`{bcrypt}`) et rôles `ROLE_USER,ROLE_ADMIN`.
- Exemple mot de passe: **Admin#2025!** (à changer en production).


## Générer un hash BCrypt (Maven)
Exécute la commande suivante dans le dossier `backend` :
```bash
mvn -q -Ptools -Dpassword=MonMotDePasse exec:java   -Dexec.mainClass=tools.com.testtechnique.football.BcryptGenerator
```
La sortie sera au format **Spring Delegating** : `{bcrypt}<hash>`, prêt à insérer dans la BDD ou une migration Flyway.
