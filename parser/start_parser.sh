#!/bin/bash
echo "========================================"
echo "🔧 Запуск парсера конфигураций 1С"
echo "========================================"
echo ""

cd "$(dirname "$0")"

# Проверяем наличие виртуального окружения
if [ ! -d "venv" ]; then
    echo "[1/3] Создание виртуального окружения..."
    python3 -m venv venv
    if [ $? -ne 0 ]; then
        echo "❌ Ошибка: не удалось создать виртуальное окружение"
        echo "Убедитесь что Python установлен: python3 --version"
        exit 1
    fi
fi

# Активируем виртуальное окружение
echo "[2/3] Активация окружения..."
source venv/bin/activate

# Устанавливаем зависимости
echo "[3/3] Проверка зависимостей..."
pip install -q -r requirements.txt

# Запускаем Streamlit
echo ""
echo "========================================"
echo "✅ Запуск Parser UI на http://localhost:8504"
echo "========================================"
echo ""
streamlit run parser_ui.py --server.port 8504 --server.headless false

# При закрытии деактивируем окружение
deactivate

