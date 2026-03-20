@echo off
setlocal

echo =========================================
echo Stopping DurgaMaa backend on port 8081...
echo =========================================

set "PID_FOUND="
for /f "tokens=5" %%P in ('netstat -ano ^| findstr ":8081" ^| findstr "LISTENING"') do (
  set "PID_FOUND=%%P"
)

if "%PID_FOUND%"=="" (
  echo No LISTENING process found on port 8081.
  echo Backend may already be stopped.
  exit /b 0
)

echo Found process PID: %PID_FOUND%
taskkill /PID %PID_FOUND% /F >nul 2>&1

if errorlevel 1 (
  echo Failed to stop process %PID_FOUND%.
  echo Try running terminal as Administrator.
  exit /b 1
)

echo Backend stopped successfully.
endlocal
