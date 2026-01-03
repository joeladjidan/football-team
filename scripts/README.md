# Scripts pour démarrer backend et frontend

Usage (PowerShell):

```powershell
# depuis la racine du repo
.\scripts\start-all.ps1 -Profile dev
# ou
.\scripts\start-all.ps1 -Profile prod
```

Le script ouvre deux fenêtres PowerShell : une pour le backend (Maven) et une pour le frontend (npm/ng).

Usage (Bash / WSL / Linux / macOS):

```bash
# depuis la racine du repo
./scripts/start-all.sh dev
# ou
./scripts/start-all.sh prod
```

Notes:
- Le backend est lancé via Maven: `mvn -f backend/pom.xml spring-boot:run -Dspring-boot.run.profiles=<profile>`.
- Le frontend est lancé via `npm start` (exécute `ng serve`). Le script lancera `npm install` si nécessaire.
- Pour le backend, vous pouvez aussi construire le jar puis lancer :
  `mvn -f backend/pom.xml clean package` puis `java -Dspring.profiles.active=dev -jar backend/target/football-backend-1.0.0.jar`.
- Si votre frontend attend un paramètre spécifique, adaptez la lecture de `PROFILE` dans le code Angular.
