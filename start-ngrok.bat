@echo off
echo Starting ngrok tunnel to port 3001...
echo.
echo This will create a public URL you can access from anywhere!
echo.
echo Keep this window open while you want the tunnel active.
echo Press Ctrl+C to stop ngrok.
echo.
cd /d "%USERPROFILE%\Downloads\ngrok"
ngrok.exe http 3001

