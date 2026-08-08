# 🔍 Диагностика: Backend не запускается

## Проблема

Backend запускается, но сразу падает с ошибкой `Exit 1`.

## Шаг 1: Проверить логи

**Внутри Docker окружения выполни:**

```bash
cd ~/dashboard.example.com/backend
cat backend.log
```

**Или посмотри последние строки:**

```bash
tail -50 backend.log
```

---

## Шаг 2: Проверить зависимости

**Проверь, что все зависимости установлены:**

```bash
source venv/bin/activate
pip list | grep -E "(fastapi|uvicorn|sqlalchemy)"
```

**Если чего-то не хватает:**

```bash
pip install -r requirements.txt
```

---

## Шаг 3: Проверить .env файл

**Проверь, что .env файл существует и заполнен:**

```bash
cat .env
```


---

## Шаг 4: Попробовать запустить в интерактивном режиме

**Это покажет ошибку сразу:**

```bash
source venv/bin/activate
uvicorn app.main:app --host 0.0.0.0 --port 8001
```

**Смотри на ошибки в выводе!**

---

## Шаг 5: Проверить Python и зависимости

**Проверь версию Python:**

```bash
source venv/bin/activate
python --version
which python
```

**Проверь, что uvicorn установлен:**

```bash
which uvicorn
uvicorn --version
```

---

## Частые проблемы и решения

### Проблема 1: Отсутствуют зависимости

**Решение:**
```bash
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
```

### Проблема 2: Ошибка подключения к БД

**Решение:** Проверь .env файл и доступность БД:
```bash
# Проверь подключение к БД
psql -h your-db-host.example.com -p 5433 -U your_db_user -d your_db_name -c "SELECT 1;"
```

### Проблема 3: Порт занят

**Решение:** Проверь и освободи порт:
```bash
ss -tuln | grep 8001
# Если занят, убей процесс или используй другой порт
```

### Проблема 4: Ошибка импорта модулей

**Решение:** Переустанови зависимости:
```bash
source venv/bin/activate
pip install --force-reinstall -r requirements.txt
```

---

## Следующие шаги

1. **Выполни Шаг 1** - посмотри логи и пришли ошибку
2. **Выполни Шаг 4** - запусти в интерактивном режиме и пришли вывод
3. После этого я смогу точно сказать, в чем проблема




