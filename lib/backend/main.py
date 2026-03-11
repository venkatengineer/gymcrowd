from fastapi import FastAPI
from pydantic import BaseModel
from database import conn
from gym_logic import get_crowd, enter_gym, leave_gym

app = FastAPI()


class Login(BaseModel):
    username: str
    password: str


class GymStatus(BaseModel):
    user_id: int


@app.post("/login")
def login(data: Login):

    cursor = conn.cursor()

    cursor.execute(
        "SELECT id FROM users WHERE username=? AND password=?",
        (data.username, data.password)
    )

    user = cursor.fetchone()

    if user:
        return {"user_id": user[0]}

    return {"error": "invalid credentials"}


@app.get("/crowd")
def crowd():
    return {"current_crowd": get_crowd()}


@app.post("/enter")
def enter(data: GymStatus):
    enter_gym(data.user_id)
    return {"status": "entered gym"}


@app.post("/leave")
def leave(data: GymStatus):
    leave_gym(data.user_id)
    return {"status": "left gym"}