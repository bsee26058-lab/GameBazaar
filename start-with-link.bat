@echo off
title GameBazaar public link
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js is not installed. Get the LTS version from https://nodejs.org then run this again.
  pause
  exit /b 1
)
if not exist cloudflared.exe (
  echo First run: downloading the free Cloudflare tunnel tool, about 40 MB...
  powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe' -OutFile 'cloudflared.exe'"
  if not exist cloudflared.exe (
    echo Could not download it. Check your internet, or download cloudflared-windows-amd64.exe yourself,
    echo rename it to cloudflared.exe and put it in this folder.
    pause
    exit /b 1
  )
)
if exist link.txt del link.txt
if exist tunnel.log del tunnel.log
start "GameBazaar server (keep open)" cmd /k node server.js
timeout /t 2 /nobreak >nul
echo Opening the public link, this takes a few seconds...
start /b "" cloudflared.exe tunnel --no-autoupdate --url http://localhost:3000 > tunnel.log 2>&1
set /a tries=0
:wait
timeout /t 2 /nobreak >nul
powershell -NoProfile -Command "$m=Select-String -Path tunnel.log -Pattern 'https://(?!api\.)[a-z0-9-]+\.trycloudflare\.com' -ErrorAction SilentlyContinue | Select-Object -First 1; if($m){$m.Matches[0].Value | Set-Content -NoNewline link.txt}"
if exist link.txt goto found
set /a tries+=1
if %tries% lss 25 goto wait
echo Could not get a link. Last lines from the tunnel:
type tunnel.log
pause
exit /b 1
:found
set /p LINK=<link.txt
echo %LINK%| clip
echo.
echo ================================================================
echo   SEND THIS LINK TO YOUR FRIEND (already copied to clipboard):
echo.
echo       %LINK%
echo.
echo   Keep BOTH windows open. Closing either one stops the link.
echo   The link is new every time you start this.
echo ================================================================
echo.
pause
taskkill /f /im cloudflared.exe >nul 2>nul
