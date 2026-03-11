import sqlite3

conn = sqlite3.connect("gym.db", check_same_thread=False)
cursor = conn.cursor()

cursor.execute("""
CREATE TABLE IF NOT EXISTS users(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT,
    password TEXT,
    in_gym INTEGER DEFAULT 0
)
""")

conn.commit()