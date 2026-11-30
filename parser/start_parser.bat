@echo off
chcp 65001 > nul
echo ========================================
echo 🔧 Запуск парсера конфигураций 1С
echo ========================================
echo.

cd /d "%~dp0"

:: Настраиваем пути к папкам конфигураций ОТНОСИТЕЛЬНО текущей папки (parser\)
:: Папки ожидаются в .\in_conf и .\out_conf рядом с батником
set "INPUT_CONFIGS_DIR=%~dp0\in_conf"
set "OUTPUT_CONFIGS_DIR=%~dp0\out_conf"

:: Создаём папки при отсутствии
if not exist "%INPUT_CONFIGS_DIR%" (
    mkdir "%INPUT_CONFIGS_DIR%"
)
if not exist "%OUTPUT_CONFIGS_DIR%" (
    mkdir "%OUTPUT_CONFIGS_DIR%"
)

echo INPUT_CONFIGS_DIR=%INPUT_CONFIGS_DIR%
echo OUTPUT_CONFIGS_DIR=%OUTPUT_CONFIGS_DIR%

:: Проверяем наличие виртуального окружения
if not exist "venv" (
    echo [1/3] Создание виртуального окружения...
    python -m venv venv
    if errorlevel 1 (
        echo ❌ Ошибка: не удалось создать виртуальное окружение
        echo Убедитесь что Python установлен: python --version
        pause
        exit /b 1
    )
)

:: Активируем виртуальное окружение
echo [2/3] Активация окружения...
call venv\Scripts\activate.bat

:: Устанавливаем зависимости
echo [3/3] Проверка зависимостей...
pip install -q -r requirements.txt

:: Запускаем Streamlit
echo.
echo ========================================
echo ✅ Запуск Parser UI на http://localhost:8504
echo ========================================
echo.
streamlit run parser_ui.py --server.port 8504 --server.headless false

:: При закрытии деактивируем окружение
deactivate

