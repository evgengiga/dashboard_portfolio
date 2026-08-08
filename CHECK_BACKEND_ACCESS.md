# 🔍 Проверка доступности Backend

## Проблема

`.htaccess` настроен на порт 8002, но все равно не работает. Нужно проверить, доступен ли backend с основного сервера.

---

## Проверка

**На основном сервере (НЕ в Docker окружении):**

```bash
# 1. Проверь, что порт 8002 слушает
netstat -tuln | grep 8002
# Или
ss -tuln | grep 8002

# 2. Проверь доступность backend
curl http://127.0.0.1:8002/api/health
curl http://localhost:8002/api/health

# 3. Проверь, что процесс запущен
ps aux | grep uvicorn | grep 8002
```

---

## Возможные проблемы

### Проблема 1: Backend запущен только внутри Docker окружения

**Если backend запущен внутри Docker окружения (`ssh localhost -p222`), он может быть недоступен с основного сервера.**

**Решение:** Backend должен быть доступен с основного сервера. Проверь:

```bash
# Выйди из Docker окружения
exit

# Проверь доступность
curl http://127.0.0.1:8002/api/health
```

**Если не работает**, нужно настроить проброс порта или запустить backend на основном сервере.

---

### Проблема 2: .htaccess использует localhost вместо 127.0.0.1

**Проверь .htaccess:**

```bash
cd ~/dashboard.example.com/public_html
cat .htaccess | grep 8002
```

**Если там `localhost:8002`, попробуй изменить на `127.0.0.1:8002`:**

```bash
nano .htaccess
```

**Измени:**
```apache
RewriteRule ^api/(.*)$ http://127.0.0.1:8002/api/$1 [P,L]
```

**Сохрани:** `Ctrl+O`, `Enter`, `Ctrl+X`

---

### Проблема 3: Backend не слушает на 0.0.0.0

**Проверь, как запущен backend:**

```bash
# Войди в Docker окружение
ssh localhost -p222

# Проверь процесс
ps aux | grep uvicorn
```

**Должно быть:**
```
uvicorn app.main:app --host 0.0.0.0 --port 8002
```

**Если там `--host 127.0.0.1`, измени на `0.0.0.0`:**

```bash
pkill -f uvicorn
source venv/bin/activate
nohup uvicorn app.main:app --host 0.0.0.0 --port 8002 > backend.log 2>&1 &
```

---

## Полная проверка

**Выполни все команды по порядку:**

```bash
# 1. На основном сервере проверь порт
ss -tuln | grep 8002

# 2. Проверь доступность
curl -v http://127.0.0.1:8002/api/health

# 3. Проверь .htaccess
cat ~/dashboard.example.com/public_html/.htaccess | grep 8002

# 4. Если не работает, проверь логи Apache
tail -50 /var/log/apache2/error.log
# Или
tail -50 /var/log/httpd/error_log
```

**Пришли результаты всех команд.**




