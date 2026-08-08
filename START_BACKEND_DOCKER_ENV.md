# 🐳 Запуск Backend в Docker окружении (как вчера)

## ✅ Как это работало вчера

1. Заходили в Docker окружение через `ssh localhost -p222`
2. Создавали venv внутри Docker с помощью `~/.local/bin/python3.11`
3. Запускали backend внутри Docker окружения

---

## 🎯 Пошаговая инструкция

### ШАГ 1: Зайти в Docker окружение

**Выполни в PuTTY:**

```bash
ssh localhost -p222
```

**Если не работает, попробуй:**

```bash
ssh 127.0.0.1 -p222
```

**Или проверь, какой порт используется:**

```bash
ss -tuln | grep 222
```

---

### ШАГ 2: Перейти в папку backend

**Внутри Docker окружения выполни:**

```bash
cd ~/dashboard.example.com/backend
```

---

### ШАГ 3: Создать/проверить виртуальное окружение

**Если venv еще не создан:**

```bash
~/.local/bin/python3.11 -m venv venv
```

**Если venv уже есть, активируй его:**

```bash
source venv/bin/activate
```

---

### ШАГ 4: Установить зависимости (если нужно)

**Внутри venv выполни:**

```bash
pip install --upgrade pip
pip install -r requirements.txt
```

---

### ШАГ 5: Создать .env файл (если нет)

**Выполни:**

```bash
cat > .env << EOF
DB_HOST=
DB_PORT=
DB_USER=your_db_user
DB_PASSWORD=
DB_NAME=
PLANFIX_API_URL=
PLANFIX_API_TOKEN=
SECRET_KEY=change-me-to-a-long-random-secret-key
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=1440
APP_NAME=Dashboard Service
DEBUG=False
CORS_ORIGINS=https://dashboard.example.com
EOF
```

---

### ШАГ 6: Запустить backend

**Вариант A: В фоне (рекомендуется)**

```bash
source venv/bin/activate
nohup uvicorn app.main:app --host 0.0.0.0 --port 8001 > backend.log 2>&1 &
```

**Проверь, что запустилось:**

```bash
sleep 3
ps aux | grep uvicorn | grep -v grep
ss -tuln | grep 8001
curl http://127.0.0.1:8001/api/health
```

**Вариант B: В интерактивном режиме (для отладки)**

```bash
source venv/bin/activate
uvicorn app.main:app --host 0.0.0.0 --port 8001
```

---

### ШАГ 7: Выйти из Docker окружения (если запустил в фоне)

**Нажми `Ctrl+C` (если в интерактивном режиме) или просто:**

```bash
exit
```

Backend продолжит работать в фоне.

---

## 🔍 Проверка работы

**Из основного сервера (не из Docker окружения):**

```bash
# Проверь порт
ss -tuln | grep 8001

# Проверь health endpoint
curl http://127.0.0.1:8001/api/health

# Или через внешний адрес
curl http://dashboard.example.com/api/health
```

---

## 🔄 Перезапуск backend

**Если нужно перезапустить:**

1. Зайди в Docker окружение: `ssh localhost -p222`
2. Перейди в папку: `cd ~/dashboard.example.com/backend`
3. Останови старый процесс:
   ```bash
   pkill -f "uvicorn app.main:app"
   ```
4. Запусти заново:
   ```bash
   source venv/bin/activate
   nohup uvicorn app.main:app --host 0.0.0.0 --port 8001 > backend.log 2>&1 &
   ```

---

## 📝 Логи

**Просмотр логов:**

```bash
# Внутри Docker окружения
cd ~/dashboard.example.com/backend
tail -f backend.log
```

---

## ⚠️ Важные замечания

1. **Порт 8001:** Backend работает на порту 8001 внутри Docker окружения
2. **Python 3.11:** Работает внутри Docker, потому что там правильная GLIBC
3. **venv:** Создан внутри Docker окружения, используя `~/.local/bin/python3.11`
4. **Автозапуск:** Если Docker окружение перезагружается, нужно запускать backend заново

---

## 🆘 Если что-то не работает

1. **Не могу зайти через `ssh localhost -p222`:**
   - Проверь порт: `ss -tuln | grep 222`
   - Попробуй другой порт или способ доступа к Docker

2. **Python 3.11 не найден:**
   - Проверь: `ls -la ~/.local/bin/python3.11`
   - Если нет, нужно установить Python 3.11 в Docker окружении

3. **Backend не запускается:**
   - Проверь логи: `tail -50 backend.log`
   - Проверь, что порт свободен: `ss -tuln | grep 8001`
   - Проверь переменные окружения: `cat .env`

---

**Последнее обновление:** 2025-01-14




