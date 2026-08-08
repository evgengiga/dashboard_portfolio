# Analytics Dashboard (Portfolio)

Обезличенная портфолио-копия персонализированного дашборда с аналитикой из PostgreSQL и Planfix.

> Реальные домены, учётные данные, токены API и корпоративные идентификаторы удалены или заменены на плейсхолдеры. Для запуска подставьте свои значения в `.env` (см. примеры ниже).

## Стек

- **Backend:** Python, FastAPI, SQLAlchemy, JWT
- **Frontend:** React, Vite, Axios
- **БД:** PostgreSQL
- **Интеграции:** Planfix REST / XML API

## Возможности

- Вход по email сотрудника (проверка через Planfix)
- JWT-аутентификация и регистрация пароля при первом входе
- Персонализированные виджеты/таблицы из PostgreSQL
- Ссылки на задачи в Planfix
- Светлая/тёмная тема UI
- Docker / Railway / Render деплой-конфиги

## Быстрый старт (локально)

### Backend

```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env
# заполните .env своими значениями
python run.py
```

API docs: `http://localhost:8000/api/docs`

### Frontend

```bash
cd frontend
npm install
cp .env.example .env
npm run dev
```

UI: `http://localhost:5173`

## Переменные окружения

См. шаблоны:

- [`backend/.env.example`](backend/.env.example)
- [`frontend/.env.example`](frontend/.env.example)

Обязательные для backend: `DB_*`, `PLANFIX_API_URL`, `PLANFIX_API_TOKEN`, `SECRET_KEY`.  
Для XML-фолбэка Planfix: `PLANFIX_ACCOUNT`, `PLANFIX_XML_API_KEY`, `PLANFIX_XML_TOKEN`.

## Docker

```bash
# задайте переменные в docker-compose.yml или через .env
docker compose up --build
```

## Документация

- [START.md](START.md) — локальный запуск
- [INSTRUCTIONS_RU.md](INSTRUCTIONS_RU.md) — подробная инструкция
- [RAILWAY_DEPLOY.md](RAILWAY_DEPLOY.md) / [DOCKER_DEPLOY.md](DOCKER_DEPLOY.md) — варианты деплоя
- [backend/README.md](backend/README.md) / [frontend/README.md](frontend/README.md)

## Структура

```
backend/          # FastAPI приложение
frontend/         # React (Vite) UI
docker-compose.yml
render.yaml
```

## Лицензия

Portfolio / demonstration copy. Не содержит рабочих секретов и не предназначена для продакшен-использования «как есть».
