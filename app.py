from pathlib import Path
import psycopg
from fastapi import FastAPI, HTTPException

app = FastAPI()

def status(result):
    if result != (1,):
        raise HTTPException(503)
    return {"database": "ready"}

@app.get("/ready")
def ready():
    try:
        with psycopg.connect(host="db", user="postgres", connect_timeout=3,
                             password=Path("/run/secrets/password").read_text().strip()) as db:
            return status(db.execute("SELECT 1").fetchone())
    except psycopg.Error:
        raise HTTPException(503)
