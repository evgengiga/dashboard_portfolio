#!/bin/bash
# Скрипт для автоматической настройки backend на сервере

set -e

echo "🚀 Настройка Dashboard Backend..."

# Цвета для вывода
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Проверка, что скрипт запущен из правильной директории
if [ ! -f "backend/requirements.txt" ]; then
    echo "❌ Ошибка: Запустите скрипт из корневой директории проекта"
    exit 1
fi

cd backend

# Создание виртуального окружения
if [ ! -d "venv" ]; then
    echo -e "${YELLOW}📦 Создание виртуального окружения...${NC}"
    python3 -m venv venv
fi

# Активация виртуального окружения
echo -e "${YELLOW}🔧 Активация виртуального окружения...${NC}"
source venv/bin/activate

# Установка зависимостей
echo -e "${YELLOW}📥 Установка зависимостей...${NC}"
pip install --upgrade pip
pip install -r requirements.txt

# Проверка наличия .env файла
if [ ! -f ".env" ]; then
    echo -e "${YELLOW}⚠️  Файл .env не найден. Создайте его вручную!${NC}"
    echo "Пример содержимого:"
    echo "DB_HOST=your-db-host.example.com"
    echo "DB_PORT=5433"
    echo "DB_USER=your_db_user"
    echo "DB_PASSWORD=ваш-пароль"
    echo "DB_NAME=your_db_name"
    echo "PLANFIX_API_URL=https://your-account.planfix.ru/rest/"
    echo "PLANFIX_API_TOKEN=ваш-токен"
    echo "SECRET_KEY=ваш-секретный-ключ-минимум-32-символа"
    echo "DEBUG=False"
    echo "CORS_ORIGINS=https://ваш-домен.com"
else
    echo -e "${GREEN}✅ Файл .env найден${NC}"
fi

# Применение миграций
echo -e "${YELLOW}🗄️  Применение миграций базы данных...${NC}"
if [ -f "apply_migration.py" ]; then
    python3 apply_migration.py || echo "⚠️  Не удалось применить миграции автоматически. Выполните вручную."
else
    echo "⚠️  Скрипт apply_migration.py не найден. Примените миграции вручную."
fi

echo -e "${GREEN}✅ Backend настроен!${NC}"
echo ""
echo "Следующие шаги:"
echo "1. Убедитесь, что файл .env заполнен правильно"
echo "2. Создайте systemd сервис (см. DEPLOY_OWN_SERVER.md)"
echo "3. Запустите сервис: sudo systemctl start dashboard-backend"







