@echo off
cd /d "%~dp0"
docker compose up -d --build --wait --wait-timeout 180
if errorlevel 1 (
  docker compose logs --tail 40
  pause
  exit /b 1
)
start "" http://127.0.0.1:5000
docker compose ps
pause
