from database import conn

def get_crowd():
    cursor = conn.cursor()
    cursor.execute("SELECT COUNT(*) FROM users WHERE in_gym = 1")
    return cursor.fetchone()[0]


def enter_gym(user_id):
    cursor = conn.cursor()
    cursor.execute(
        "UPDATE users SET in_gym = 1 WHERE id = ?",
        (user_id,)
    )
    conn.commit()


def leave_gym(user_id):
    cursor = conn.cursor()
    cursor.execute(
        "UPDATE users SET in_gym = 0 WHERE id = ?",
        (user_id,)
    )
    conn.commit()