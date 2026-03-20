@echo off
echo Starting ngrok tunnel to backend port 8083...
echo.
echo This will create a public URL for the backend API!
echo.
echo IMPORTANT: Copy the HTTPS URL (e.g., https://xxxx-xx-xx-xx-xx.ngrok-free.app)
echo and update frontend/.env with: REACT_APP_API_URL=https://xxxx-xx-xx-xx-xx.ngrok-free.app/api
echo.
echo Keep this window open while you want the tunnel active.
echo Press Ctrl+C to stop ngrok.
echo.
cd /d "%USERPROFILE%\Downloads\ngrok"
ngrok.exe http 8083

