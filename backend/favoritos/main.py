import os

import jwt
import psycopg
from fastapi import Depends, FastAPI, Header, HTTPException

DATABASE_URL = os.environ["DATABASE_URL"]
JWT_SEGREDO = os.environ["JWT_SEGREDO"]

app = FastAPI(title="Serviço de Favoritos")


def usuario_logado(authorization: str = Header("")) -> int:
    token = authorization.removeprefix("Bearer ")
    try:
        dados = jwt.decode(
            token,
            JWT_SEGREDO,
            algorithms=["HS256"],
            options={"require": ["sub", "exp"]},
        )
    except jwt.InvalidTokenError:
        raise HTTPException(401, "Token inválido ou expirado")
    return int(dados["sub"])


@app.get("/favoritos")
def listar(usuario_id: int = Depends(usuario_logado)):
    with psycopg.connect(DATABASE_URL) as con:
        linhas = con.execute(
            "SELECT animal_id FROM favoritos WHERE usuario_id = %s ORDER BY animal_id",
            (usuario_id,),
        ).fetchall()
    return {"favoritos": [linha[0] for linha in linhas]}


@app.put("/favoritos/{animal_id}", status_code=204)
def adicionar(animal_id: int, usuario_id: int = Depends(usuario_logado)):
    try:
        with psycopg.connect(DATABASE_URL) as con:
            con.execute(
                "INSERT INTO favoritos (usuario_id, animal_id) VALUES (%s, %s) "
                "ON CONFLICT DO NOTHING",
                (usuario_id, animal_id),
            )
    except psycopg.errors.ForeignKeyViolation:
        raise HTTPException(404, "Animal ou usuário não encontrado")


@app.delete("/favoritos/{animal_id}", status_code=204)
def remover(animal_id: int, usuario_id: int = Depends(usuario_logado)):
    with psycopg.connect(DATABASE_URL) as con:
        con.execute(
            "DELETE FROM favoritos WHERE usuario_id = %s AND animal_id = %s",
            (usuario_id, animal_id),
        )
