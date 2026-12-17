# Controller layer: a small API between the frontend and the database.
# psycopg gets the database address and password from PG* environment variables.
from pathlib import Path

import psycopg
from flask import Flask, request
from psycopg.rows import dict_row

app = Flask(__name__, static_folder="../frontend", static_url_path="")


def database():
    return psycopg.connect(row_factory=dict_row)


with database() as db:
    db.execute(Path("../database/schema.sql").read_text())


@app.get("/")
def home():
    return app.send_static_file("index.html")


@app.get("/api/trees")
def list_trees():
    with database() as db:
        return db.execute("SELECT * FROM trees ORDER BY id").fetchall()


@app.post("/api/trees")
def register_tree():
    with database() as db:
        db.execute(
            "INSERT INTO trees (species, location, planted) VALUES (%(species)s, %(location)s, %(planted)s)",
            request.json,
        )
    return "", 201
