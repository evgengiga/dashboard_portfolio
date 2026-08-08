# 🔧 План действий: Поднять Backend и предотвратить отказы

## 📋 Анализ проблемы

**Текущая ситуация:**
- ✅ Backend работал вчера на порту 8001
- ❌ Сегодня backend не запускается
- ❌ Python 3.11 не работает из-за GLIBC (требует более новую версию)
- ❌ Нет прав на Docker (permission denied)
- ❌ Нет sudo прав
- ⚠️ Порт 8000 занят другим процессом (192.168.8.237:8000)

**Причина:** Python 3.11 был скомпилирован в Docker окружении (где GLIBC новее), но сейчас пытаемся запустить вне Docker, где GLIBC старее.

**Решение:** Запускать backend ВНУТРИ Docker контейнера, где Python 3.11 работает.

---

## 🎯 План действий (пошагово) - БЕЗ поддержки Beget

### ✅ РЕШЕНИЕ: Запуск в Docker окружении (как вчера)

**Вчера вы заходили в Docker окружение через `ssh localhost -p222` и запускали backend там.**

**Полная инструкция:** См. файл `START_BACKEND_DOCKER_ENV.md`

**Краткая версия:**

1. Зайди в Docker окружение: `ssh localhost -p222`
2. Перейди в папку: `cd ~/dashboard.example.com/backend`
3. Активируй venv: `source venv/bin/activate`
4. Запусти backend: `nohup uvicorn app.main:app --host 0.0.0.0 --port 8001 > backend.log 2>&1 &`

---

### ШАГ 0: Диагностика - понять текущее состояние

**Выполни диагностический скрипт:**

```bash
cd ~/dashboard.example.com
chmod +x diagnose_server.sh
./diagnose_server.sh
```

**Или выполни команды вручную:**

```bash
# 1. Проверь Docker
docker ps 2>&1
docker ps -a 2>&1 | grep dashboard

# 2. Проверь Python
which python3.8 python3.7 python3.6 python3
find /usr/bin -name "python3*" -type f 2>/dev/null | head -5

# 3. Проверь порты
ss -tuln | grep -E ":(8000|8001)"

# 4. Проверь процессы
ps aux | grep -E "(python|uvicorn)" | grep -v grep

# 5. Проверь историю - как запускали вчера
history | grep -E "(docker|8001)" | tail -10
```

**Цель:** Понять, что доступно и как это работало вчера.

---

### ШАГ 0.5: Использовать автоматический скрипт запуска (РЕКОМЕНДУЕТСЯ)

**Самый простой способ - использовать готовый скрипт:**

1. **Скопируй скрипт на сервер** (через FileZilla или scp):
   - Файл: `start_backend_server.sh`
   - Положи в: `~/dashboard.example.com/start_backend_server.sh`

2. **Сделай скрипт исполняемым и запусти:**

```bash
cd ~/dashboard.example.com
chmod +x start_backend_server.sh
./start_backend_server.sh
```

**Скрипт автоматически:**
- Попробует запустить через Docker (если есть права)
- Если Docker не работает, найдет рабочий Python 3
- Создаст/обновит venv
- Установит зависимости
- Запустит backend на порту 8001

---

### ШАГ 1: Проверить историю команд - как запускали вчера

**Выполни в PuTTY:**

```bash
# Проверь историю команд
history | grep -E "(docker|uvicorn|python|8001|nohup)" | tail -30

# Или посмотри все команды за последние 100
history | tail -100
```

**Цель:** Найти команду, которой запускали backend вчера.

---

### ШАГ 2: Проверить, может быть контейнер уже запущен

**Выполни в PuTTY:**

```bash
# Проверь все процессы Python/uvicorn
ps aux | grep -E "(python|uvicorn)" | grep -v grep

# Проверь, что слушает порт 8001
ss -tuln | grep 8001
lsof -i :8001 2>/dev/null

# Проверь, может быть есть запущенные контейнеры (даже без прав)
docker ps 2>&1 | head -20
```

---

### ШАГ 3: Попробовать запустить через готовый Python образ (если есть доступ)

**Вариант A: Через docker-compose (может работать без прямого docker)**

```bash
cd ~/dashboard.example.com
docker-compose up -d backend 2>&1
```

**Вариант B: Использовать готовый образ Python через другой механизм**

Проверь, может быть на Beget есть готовые Python окружения:

```bash
# Проверь, может быть есть готовые Python образы
ls -la ~/.local/bin/python* 2>/dev/null
find /opt -name "python3*" -type f 2>/dev/null | head -10
```

---

### ШАГ 4: Запустить через nohup с Python внутри Docker (если есть доступ к Docker окружению)

Если вчера использовался Python 3.11 из `/home/user/.local/bin/python3.11`, но он не работает из-за GLIBC, попробуй найти альтернативный способ.

**Проверь, может быть есть скрипт запуска:**

```bash
cd ~/dashboard.example.com
find . -name "*.sh" -type f
ls -la *.sh 2>/dev/null
ls -la backend/*.sh 2>/dev/null
```

---

### ШАГ 5: Если ничего не помогло - создать скрипт запуска через системный Python (если есть)

**Проверь, есть ли системный Python 3:**

```bash
# Проверь все доступные Python
which python3.6 python3.7 python3.8 python3.9 python3.10 2>/dev/null
find /usr -name "python3*" -type f 2>/dev/null | grep -v python2 | head -10
```

Если найдешь рабочий Python 3 (даже старый), можно пересоздать venv с ним:

```bash
cd ~/dashboard.example.com/backend
rm -rf venv
python3.8 -m venv venv  # или другая версия, которая работает
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
```

---

### ШАГ 6: Остановить и удалить старый контейнер (если есть)

**Выполни в PuTTY:**

```bash
# Проверь, есть ли запущенные контейнеры
docker ps -a

# Если есть контейнер dashboard-backend, останови и удали его
docker stop dashboard-backend 2>/dev/null
docker rm dashboard-backend 2>/dev/null
```

---

### ШАГ 7: Попробовать запустить через Docker (если права есть или появятся)

**Сначала проверь права:**

```bash
# Попробуй выполнить команду Docker
docker ps 2>&1

# Если работает, запусти контейнер:
cd ~/dashboard.example.com/backend

docker run -d \
  --name dashboard-backend \
  -p 8001:8000 \
  --restart unless-stopped \
  -v $(pwd):/app \
  -w /app \
  -e DB_HOST=your-db-host.example.com \
  -e DB_PORT= \
  -e DB_USER= \
  -e DB_PASSWORD= \
  -e DB_NAME= \
  -e PLANFIX_API_URL= \
  -e PLANFIX_API_TOKEN= \
  -e SECRET_KEY=change-me-to-a-long-random-secret-key \
  -e ALGORITHM=HS256 \
  -e ACCESS_TOKEN_EXPIRE_MINUTES=1440 \
  -e APP_NAME=Dashboard\ Service \
  -e DEBUG=False \
  -e CORS_ORIGINS=https://dashboard.example.com \
  python:3.11-slim \
  bash -c "pip install --no-cache-dir -r requirements.txt && uvicorn app.main:app --host 0.0.0.0 --port 8000"
```

**Если нет прав на Docker, переходи к ШАГУ 8.**

**Что делает эта команда:**
- Создает контейнер `dashboard-backend`
- Маппит порт 8001 (внешний) → 8000 (внутри контейнера)
- Монтирует папку `backend` в `/app` внутри контейнера
- Устанавливает все переменные окружения
- Использует `python:3.11-slim` образ (где Python 3.11 работает)
- Устанавливает зависимости и запускает uvicorn
- `--restart unless-stopped` - автоматически перезапускает при падении

---

### ШАГ 8: Альтернатива - запуск через nohup с системным Python (если найден рабочий Python 3)

**Если нашел рабочий Python 3 (например, python3.8), создай новый venv:**

```bash
cd ~/dashboard.example.com/backend

# Удали старый venv
rm -rf venv

# Создай новый venv с рабочим Python
python3.8 -m venv venv  # замени на найденную версию

# Активируй venv
source venv/bin/activate

# Установи зависимости
pip install --upgrade pip
pip install -r requirements.txt

# Создай .env файл (если нет)
cat > .env << EOF
DB_HOST=your-db-host.example.com
DB_PORT=5433
DB_USER=your_db_user
DB_PASSWORD=
DB_NAME=your_db_name
PLANFIX_API_URL=https://your-account.planfix.ru/rest/
PLANFIX_API_TOKEN=
SECRET_KEY=change-me-to-a-long-random-secret-key
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=1440
APP_NAME=Dashboard Service
DEBUG=False
CORS_ORIGINS=https://dashboard.example.com
EOF

# Запусти через nohup на порту 8001
nohup uvicorn app.main:app --host 0.0.0.0 --port 8001 > backend.log 2>&1 &
```

**Проверь, что запустилось:**

```bash
ps aux | grep uvicorn | grep -v grep
ss -tuln | grep 8001
tail -20 backend.log
```

---

### ШАГ 9: Проверить, что backend запустился

**Выполни в PuTTY:**

```bash
# Проверь статус контейнера
docker ps

# Должен быть контейнер dashboard-backend со статусом "Up"

# Проверь логи
docker logs dashboard-backend

# Должны быть логи запуска uvicorn
```

---

### ШАГ 5: Проверить, что backend отвечает

**Выполни в PuTTY:**

```bash
# Проверь health endpoint
curl http://localhost:8001/api/health

# Или проверь через внешний адрес
curl http://dashboard.example.com/api/health
```

**Ожидаемый результат:** Должен вернуться JSON с `{"status": "healthy"}` или похожий ответ.

---

### ШАГ 6: Настроить автозапуск при перезагрузке сервера

**Docker уже настроен:** Флаг `--restart unless-stopped` в команде запуска обеспечивает автозапуск контейнера при перезагрузке сервера.

**Проверь, что автозапуск включен:**

```bash
# Проверь политику перезапуска
docker inspect dashboard-backend | grep RestartPolicy

# Должно быть: "RestartPolicy": {"Name": "unless-stopped"}
```

**Если нужно изменить политику перезапуска:**

```bash
# Останови контейнер
docker stop dashboard-backend

# Обнови политику перезапуска
docker update --restart unless-stopped dashboard-backend

# Запусти снова
docker start dashboard-backend
```

---

### ШАГ 10: Настроить автозапуск через cron (если нет systemd)

**Если нет sudo для systemd, используй cron:**

```bash
# Открой crontab
crontab -e

# Добавь строку для автозапуска при перезагрузке (замени путь на свой)
@reboot ~/dashboard.example.com/start_backend_server.sh >> ~/dashboard.example.com/backend/cron.log 2>&1

# Или добавь проверку каждые 5 минут (если процесс упал)
*/5 * * * * ~/dashboard.example.com/start_backend_server.sh >> ~/dashboard.example.com/backend/cron.log 2>&1
```

**Сохрани:** `Ctrl+O`, `Enter`, `Ctrl+X`

---

### ШАГ 11: Создать скрипт для быстрого перезапуска

**Создай файл `~/dashboard.example.com/restart_backend.sh`:**

```bash
cd ~/dashboard.example.com
nano restart_backend.sh
```

**Вставь содержимое:**

```bash
#!/bin/bash
# Скрипт для перезапуска backend

echo "🔄 Перезапуск Dashboard Backend..."

cd ~/dashboard.example.com/backend

# Останови и удали старый контейнер
docker stop dashboard-backend 2>/dev/null
docker rm dashboard-backend 2>/dev/null

# Запусти новый контейнер
docker run -d \
  --name dashboard-backend \
  -p 8001:8000 \
  --restart unless-stopped \
  -v $(pwd):/app \
  -w /app \
  -e DB_HOST=your-db-host.example.com \
  -e DB_PORT=5433 \
  -e DB_USER=your_db_user \
  -e DB_PASSWORD= \
  -e DB_NAME=your_db_name \
  -e PLANFIX_API_URL=https://your-account.planfix.ru/rest/ \
  -e PLANFIX_API_TOKEN= \
  -e SECRET_KEY=change-me-to-a-long-random-secret-key \
  -e ALGORITHM=HS256 \
  -e ACCESS_TOKEN_EXPIRE_MINUTES=1440 \
  -e APP_NAME=Dashboard\ Service \
  -e DEBUG=False \
  -e CORS_ORIGINS=https://dashboard.example.com \
  python:3.11-slim \
  bash -c "pip install --no-cache-dir -r requirements.txt && uvicorn app.main:app --host 0.0.0.0 --port 8000"

echo "✅ Backend перезапущен!"
echo "Проверь логи: docker logs dashboard-backend"
```

**Сделай скрипт исполняемым:**

```bash
chmod +x ~/dashboard.example.com/restart_backend.sh
```

**Теперь можно быстро перезапускать:**

```bash
~/dashboard.example.com/restart_backend.sh
```

---

## 🔍 Мониторинг и диагностика

### Полезные команды для проверки состояния:

```bash
# Статус контейнера
docker ps | grep dashboard-backend

# Логи в реальном времени
docker logs -f dashboard-backend

# Последние 50 строк логов
docker logs --tail 50 dashboard-backend

# Проверка порта
ss -tuln | grep 8001

# Проверка health endpoint
curl http://localhost:8001/api/health
```

---

## ⚠️ Что делать, если backend снова упал

1. **Проверь логи:**
   ```bash
   docker logs dashboard-backend
   ```

2. **Проверь статус контейнера:**
   ```bash
   docker ps -a | grep dashboard-backend
   ```

3. **Если контейнер остановлен, перезапусти:**
   ```bash
   docker start dashboard-backend
   ```

4. **Если контейнер не существует, запусти заново:**
   ```bash
   ~/dashboard.example.com/restart_backend.sh
   ```

5. **Если проблема с правами Docker:**
   - Обратись в поддержку Beget
   - Или переподключись по SSH (может быть права обновились)

---

## 📝 Важные замечания

1. **Порт 8001:** Backend работает на порту 8001 (внешний) → 8000 (внутри контейнера)

2. **Переменные окружения:** Все настройки передаются через `-e` флаги. Если нужно изменить, пересоздай контейнер.

3. **Автозапуск:** Контейнер автоматически перезапускается при:
   - Перезагрузке сервера
   - Падении процесса внутри контейнера
   - Перезапуске Docker daemon

4. **Обновление кода:** Если обновил код в `backend/`, перезапусти контейнер:
   ```bash
   docker restart dashboard-backend
   ```

5. **Обновление зависимостей:** Если изменил `requirements.txt`, пересоздай контейнер:
   ```bash
   ~/dashboard.example.com/restart_backend.sh
   ```

---

## ✅ Чеклист успешного запуска

- [ ] Получены права на Docker (команда `docker ps` работает)
- [ ] Контейнер `dashboard-backend` запущен (`docker ps` показывает контейнер)
- [ ] Логи показывают успешный запуск uvicorn
- [ ] Health endpoint отвечает (`curl http://localhost:8001/api/health`)
- [ ] Политика перезапуска установлена (`unless-stopped`)
- [ ] Скрипт `restart_backend.sh` создан и работает

---

## 🆘 Если что-то пошло не так

1. **Проверь логи:** `docker logs dashboard-backend`
2. **Проверь права Docker:** `docker ps`
3. **Проверь порт:** `ss -tuln | grep 8001`
4. **Обратись в поддержку Beget** с описанием проблемы и логами

---

**Последнее обновление:** 2025-01-14

