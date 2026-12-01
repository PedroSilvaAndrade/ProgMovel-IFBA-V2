import os
import time

import psycopg
from fastapi import FastAPI, HTTPException, Query
from psycopg.rows import dict_row

DATABASE_URL = os.environ["DATABASE_URL"]
ATRASO_MS = int(os.getenv("ATRASO_MS", "0"))

app = FastAPI(title="Serviço de Animais")


def conectar():
    return psycopg.connect(DATABASE_URL, row_factory=dict_row)


@app.get("/animais")
def listar(pagina: int = Query(1, ge=1), limite: int = Query(15, ge=1, le=50)):
    time.sleep(ATRASO_MS / 1000)
    with conectar() as con:
        total = con.execute("SELECT COUNT(*) AS total FROM animais").fetchone()["total"]
        itens = con.execute(
            "SELECT id, nome, especie, idade, foto FROM animais "
            "ORDER BY id LIMIT %s OFFSET %s",
            (limite, (pagina - 1) * limite),
        ).fetchall()
    return {
        "itens": itens,
        "pagina": pagina,
        "total": total,
        "tem_mais": pagina * limite < total,
    }


@app.get("/animais/{animal_id}")
def detalhar(animal_id: int):
    with conectar() as con:
        animal = con.execute(
            "SELECT * FROM animais WHERE id = %s", (animal_id,)
        ).fetchone()
    if animal is None:
        raise HTTPException(404, "Animal não encontrado")
    return animal
