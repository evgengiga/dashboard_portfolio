"""
Скрипт для применения миграции через Python.
Параметры БД читаются из переменных окружения (или backend/.env).
"""
import os
from pathlib import Path

import psycopg2
from dotenv import load_dotenv

load_dotenv(Path(__file__).parent / ".env")

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "localhost"),
    "port": int(os.getenv("DB_PORT", "5432")),
    "database": os.getenv("DB_NAME", "your_db_name"),
    "user": os.getenv("DB_USER", "your_db_user"),
    "password": os.getenv("DB_PASSWORD", ""),
}


def apply_migration():
    """Применяет миграцию из файла"""
    migration_file = Path(__file__).parent / "migrations" / "001_create_users_table.sql"

    with open(migration_file, "r", encoding="utf-8") as f:
        sql_script = f.read()

    conn = None
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        cursor = conn.cursor()

        print("✅ Подключение к БД успешно!")

        cursor.execute(sql_script)
        conn.commit()

        print("✅ Миграция применена успешно!")

        cursor.execute(
            """
            SELECT EXISTS (
                SELECT FROM information_schema.tables
                WHERE table_name = 'users'
            );
            """
        )

        if cursor.fetchone()[0]:
            print("✅ Таблица 'users' создана!")
        else:
            print("❌ Таблица 'users' не найдена!")

        cursor.close()
        conn.close()

    except Exception as e:
        print(f"❌ Ошибка: {e}")
        if conn:
            conn.rollback()
            conn.close()


if __name__ == "__main__":
    apply_migration()
