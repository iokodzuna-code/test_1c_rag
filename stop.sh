#!/bin/bash

# Скрипт для остановки всех сервисов

echo "🛑 Остановка всех сервисов..."

if docker compose version >/dev/null 2>&1; then
    docker compose down
else
    docker-compose down
fi

echo "✅ Все сервисы остановлены!"
