# 🔍 Финальная диагностика после исправления .htaccess

## Пошаговая проверка

### ШАГ 1: Проверь, что backend работает внутри Docker

**Войди в Docker окружение:**

```bash
ssh localhost -p222
cd ~/dashboard.example.com/backend

# Проверь процесс
ps aux | grep uvicorn | grep -v grep

# Проверь логи
tail -20 backend.log

# Проверь доступность изнутри Docker
curl http://127.0.0.1:8002/api/health
```

**Ожидаемый результат:** Должен вернуться JSON с `{"status": "healthy"}` или похожий ответ.

---

### ШАГ 2: Проверь доступность с основного сервера

**Выйди из Docker окружения:**

```bash
exit
```

**На основном сервере проверь:**

```bash
# Проверь порт
ss -tuln | grep 8002

# Проверь доступность
curl http://127.0.0.1:8002/api/health
curl http://localhost:8002/api/health
```

**Если не работает**, значит backend недоступен с основного сервера (проблема с пробросом порта из Docker).

---

### ШАГ 3: Проверь .htaccess

**На основном сервере:**

```bash
cd ~/dashboard.example.com/public_html
cat .htaccess
```

**Убедись, что там:**
```apache
RewriteRule ^api/(.*)$ http://127.0.0.1:8002/api/$1 [P,L]
```

**Или:**
```apache
RewriteRule ^api/(.*)$ http://localhost:8002/api/$1 [P,L]
```

---

### ШАГ 4: Проверь логи Apache

**На основном сервере:**

```bash
# Попробуй найти логи Apache
tail -50 /var/log/apache2/error.log 2>/dev/null
# Или
tail -50 /var/log/httpd/error_log 2>/dev/null
# Или
tail -50 /home/user/logs/error.log 2>/dev/null
```

**Смотри на ошибки проксирования.**

---

### ШАГ 5: Проверь через браузер (Network tab)

**В браузере:**
1. Открой Developer Tools (F12)
2. Перейди на вкладку Network
3. Попробуй войти
4. Найди запрос к `/api/auth/login`
5. Посмотри:
   - Статус ответа
   - URL запроса
   - Response (если есть)

---

## Возможные решения

### Решение 1: Backend недоступен с основного сервера

**Если `curl http://127.0.0.1:8002/api/health` не работает с основного сервера:**

Backend запущен внутри Docker окружения, но порт не проброшен наружу. Нужно либо:
- Запустить backend на основном сервере (не в Docker)
- Или настроить проброс порта из Docker

**Попробуй запустить backend на основном сервере:**

```bash
# На основном сервере (НЕ в Docker)
cd ~/dashboard.example.com/backend

# Проверь, есть ли рабочий Python
python3 --version 2>&1

# Если есть, создай venv и запусти
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Создай .env
cat > .env << EOF
DB_HOST=
DB_PORT=
DB_USER=
DB_PASSWORD=
DB_NAME=your_db_name
PLANFIX_API_URL=
PLANFIX_API_TOKEN=
SECRET_KEY=change-me-to-a-long-random-secret-key
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=1440
APP_NAME=Dashboard Service
DEBUG=False
CORS_ORIGINS=https://dashboard.example.com
EOF

# Запусти
nohup uvicorn app.main:app --host 0.0.0.0 --port 8002 > backend.log 2>&1 &
```

---

### Решение 2: Проблема с mod_rewrite или mod_proxy

**Проверь, включены ли модули Apache:**

```bash
# На основном сервере
apache2ctl -M 2>/dev/null | grep -E "(rewrite|proxy)"
# Или
httpd -M 2>/dev/null | grep -E "(rewrite|proxy)"
```

**Если модули не включены, нужно их включить (может потребоваться помощь поддержки Beget).**

---

### Решение 3: Использовать другой способ проксирования

**Попробуй изменить .htaccess на использование ProxyPass:**

```apache
<IfModule mod_proxy.c>
    ProxyPass /api http://127.0.0.1:8002/api
    ProxyPassReverse /api http://127.0.0.1:8002/api
</IfModule>
```

**Вместо RewriteRule.**

---

## Что делать дальше

1. **Выполни ШАГ 1 и ШАГ 2** - проверь доступность backend
2. **Пришли результаты** всех команд
3. **Проверь Network tab в браузере** - посмотри, какой именно запрос идет и что возвращается

После этого смогу точно сказать, в чем проблема.




