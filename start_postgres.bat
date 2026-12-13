@echo off
set "PGBIN=%LOCALAPPDATA%\Programs\PostgreSQL\15\pgsql\bin"
set "PGDATA=%LOCALAPPDATA%\Programs\PostgreSQL\15\data"
set "PGLOG=%LOCALAPPDATA%\Programs\PostgreSQL\15\postgres.log"

"%PGBIN%\pg_isready.exe" -h localhost -p 5432 >nul 2>&1
if %errorlevel%==0 (
    echo PostgreSQL is already running on localhost:5432.
    exit /b 0
)

echo Starting PostgreSQL 15 on localhost:5432...
"%PGBIN%\pg_ctl.exe" -D "%PGDATA%" -l "%PGLOG%" -o "-p 5432" start
if %errorlevel%==0 (
    echo PostgreSQL started successfully.
) else (
    echo Failed to start PostgreSQL. Check "%PGLOG%".
)
pause
