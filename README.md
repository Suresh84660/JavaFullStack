# Booking System (Java Full-Stack) — Starter

This repository is a minimal starter for the "Booking System" full-stack project.

Backend: Spring Boot (Java 17), Spring Data JPA
Database: MySQL (via Docker Compose)
Frontend: React (JavaScript, Vite)

How to run (Docker):

```powershell
# from repository root
docker compose up --build

# then open http://localhost:3000
```

Local run (requires JDK 17 + Maven and Node):

Backend:
1. Edit `backend/src/main/resources/application.properties` if needed.
2. mvn -DskipTests package
3. java -jar target/booking-backend-0.0.1-SNAPSHOT.jar

Frontend (dev):
1. cd frontend
2. npm install
3. npm run dev

Admin credentials (for development):
- username: admin
- password: password

Use POST /api/auth/login to obtain a JWT token for admin actions.
