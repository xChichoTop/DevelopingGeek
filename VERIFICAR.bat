@echo off
cd /d "%~dp0"
docker compose exec -T web python ci/pruebas_ci.py --salida /tmp/reportes
if errorlevel 1 (
  echo No se completo la prueba. Comprueba el estado de los servicios.
  pause
  exit /b 1
)
echo Se completaron las 12 pruebas de la interfaz y Redis.
pause
