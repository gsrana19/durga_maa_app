@echo off
setlocal

set "ROOT_DIR=%~dp0"
set "BACKEND_DIR=%ROOT_DIR%durgamaa-ms"
set "JAR_PATH=%BACKEND_DIR%\target\durgamaa-ms.jar"

echo =========================================
echo Starting DurgaMaa backend...
echo =========================================

if not exist "%BACKEND_DIR%" (
  echo ERROR: Backend directory not found: "%BACKEND_DIR%"
  exit /b 1
)

echo Building backend first...
cd /d "%BACKEND_DIR%"
call mvn -DskipTests clean package
if errorlevel 1 (
  echo ERROR: Build failed. Backend not started.
  exit /b 1
)

if not exist "%JAR_PATH%" (
  echo ERROR: Expected JAR not found after build: "%JAR_PATH%"
  exit /b 1
)

if "%DB_HOST%"=="" set "DB_HOST=localhost"
if "%DB_PORT%"=="" set "DB_PORT=5432"
if "%DB_NAME%"=="" set "DB_NAME=durgamaa_db"
if "%DB_USERNAME%"=="" set "DB_USERNAME=postgres"
if "%DB_PASSWORD%"=="" set "DB_PASSWORD=S@ubhash24"

echo Using DB_HOST=%DB_HOST%
echo Using DB_PORT=%DB_PORT%
echo Using DB_NAME=%DB_NAME%
echo Using DB_USERNAME=%DB_USERNAME%

if "%APP_PROFILE%"=="" set "APP_PROFILE=dev"
echo Using APP_PROFILE=%APP_PROFILE%

rem Default: run in same window (more reliable)
rem Pass "newwindow" to open separate terminal window.
if /I "%~1"=="newwindow" (
  start "DurgaMaa Backend" cmd /k "cd /d \"%BACKEND_DIR%\" && java -jar \"%JAR_PATH%\" --spring.profiles.active=%APP_PROFILE%"
  echo Backend launch command sent in new window.
  echo To stop backend, run: stop-backend.bat
  endlocal
  exit /b 0
)

echo Starting backend in current window...
cd /d "%BACKEND_DIR%"
java -jar "%JAR_PATH%" --spring.profiles.active=%APP_PROFILE%

echo.
echo Backend process exited. Use stop-backend.bat if it is still running on port 8081.

endlocal
