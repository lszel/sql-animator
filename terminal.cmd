@echo off
cd /d "%~dp0"
docker compose up -d --wait db || exit /b 1
docker compose exec db sh /client.sh -Nsrq --unbuffered
