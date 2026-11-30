@echo off
chcp 65001 >nul
rem Скрипт для запуска всех сервисов (Windows)
cd /d "%~dp0"

set COMPOSE_FILES=-f docker-compose.yml
where nvidia-smi >nul 2>&1
if %ERRORLEVEL%==0 (
    nvidia-smi >nul 2>&1
    if not errorlevel 1 (
        echo Обнаружена NVIDIA GPU - эмбеддинги будут считаться на GPU
        set COMPOSE_FILES=-f docker-compose.yml -f docker-compose.gpu.yml
    )
)
if "%COMPOSE_FILES%"=="-f docker-compose.yml" echo NVIDIA GPU не найдена - эмбеддинги будут считаться на CPU

docker compose %COMPOSE_FILES% up --build -d
if errorlevel 1 exit /b 1

echo.
echo Все сервисы запущены:
echo - Loader:            http://localhost:8501
echo - Syntax Loader:     http://localhost:8502
echo - Embedding Service: http://localhost:5000
echo - Qdrant:            http://localhost:6333/dashboard
echo - MCP Server:        http://localhost:9000/mcp
echo.
echo Parser запускается отдельно: parser\start_parser.bat (http://localhost:8504)
