#!/bin/bash

# Скрипт для запуска всех сервисов

echo "🚀 Запуск всех сервисов..."

# docker compose (v2) или docker-compose (v1)
if docker compose version >/dev/null 2>&1; then
    COMPOSE="docker compose"
else
    COMPOSE="docker-compose"
fi

# GPU-оверлей подключается только при наличии NVIDIA GPU
COMPOSE_FILES="-f docker-compose.yml"
if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi >/dev/null 2>&1; then
    echo "🎮 Обнаружена NVIDIA GPU - эмбеддинги будут считаться на GPU"
    COMPOSE_FILES="$COMPOSE_FILES -f docker-compose.gpu.yml"
else
    echo "💻 NVIDIA GPU не найдена - эмбеддинги будут считаться на CPU"
fi

# Запуск всех сервисов
$COMPOSE $COMPOSE_FILES up --build -d || exit 1

echo "✅ Все сервисы запущены!"
echo ""
echo "📊 Доступные сервисы:"
echo "- Loader (Streamlit):        http://localhost:8501"
echo "- Syntax Loader (Streamlit): http://localhost:8502"
echo "- Embedding Service:         http://localhost:5000"
echo "- Qdrant:                    http://localhost:6333/dashboard"
echo "- MCP Server:                http://localhost:9000/mcp"
echo ""
echo "💡 Рекомендуемый порядок работы:"
echo "1. Parser (./parser/start_parser.sh, http://localhost:8504) - парсинг и объединение конфигураций"
echo "2. Loader (8501) - загрузка результатов в Qdrant"
echo "3. Syntax Loader (8502) - загрузка синтакс-помощника (syntax_loader/structure.json)"
echo "4. MCP Server (9000) - RAG запросы через AI агентов"
