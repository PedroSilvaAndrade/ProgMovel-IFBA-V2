import os
from datetime import datetime, timedelta, timezone

import jwt
import psycopg
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

DATABASE_URL = os.environ["DATABASE_URL"]
JWT_SEGREDO = os.environ["JWT_SEGREDO"]

app = FastAPI(title="Serviço de Autenticação")


class Credenciais(BaseModel):
    usuario: str
    senha: str


@app.post("/login")
def login(dados: Credenciais):
    with psycopg.connect(DATABASE_URL) as con:
        linha = con.execute(
            "SELECT id, usuario FROM usuarios "
            "WHERE usuario = %s AND senha_hash = crypt(%s, senha_hash)",
            (dados.usuario, dados.senha),
        ).fetchone()
    if linha is None:
        raise HTTPException(401, "Usuário ou senha inválidos")

    validade = datetime.now(timezone.utc) + timedelta(hours=8)
    token = jwt.encode(
        {"sub": str(linha[0]), "exp": validade}, JWT_SEGREDO, algorithm="HS256"
    )
    return {"token": token, "usuario": linha[1]}
