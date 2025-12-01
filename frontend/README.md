# Booking Frontend (React)

This is the React (JavaScript) frontend for the Booking Starter project. It is a Vite app.

Quick start (dev):

```powershell
cd C:\\sure\\javafullstack\\frontend
npm install
npm run dev
```

Build (for production):

```powershell
npm run build
```

The app expects the backend API base URL via Vite env `VITE_API_BASE` when built for Docker. In Docker Compose the service sets `VITE_API_BASE=http://backend:8080`.