import sqlite3
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
DB_PATH = Path(__file__).resolve().parent / "casa_bilete.db"
SCHEMA_DIR = BASE_DIR / "db" / "schema"


def init_db():
    """Creeaza baza de date SQLite din fisierele SQL daca nu exista."""
    if DB_PATH.exists():
        DB_PATH.unlink()  # Reseteaza la starea initiala curata pentru demo

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute("PRAGMA foreign_keys = ON;")

    for sql_file in ["01_create_tables.sql", "02_insert_data.sql", "03_queries_and_views.sql"]:
        file_path = SCHEMA_DIR / sql_file
        if file_path.exists():
            # Executam doar partea de CREATE/INSERT/VIEW din 03 (pana la interogarile SELECT)
            script = file_path.read_text(encoding="utf-8")
            if sql_file == "03_queries_and_views.sql":
                script = script.split("-- PARTEA 2:")[0]
            cursor.executescript(script)

    conn.commit()
    conn.close()


def get_program_complet():
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute("SELECT eveniment, cladire, sala, data_ora_inceput, status FROM v_program_complet;")
    rows = cursor.fetchall()
    conn.close()
    return rows


def get_locuri_libere(id_programare):
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute("""
        SELECT l.id_loc, sec.nume_sector, l.rand, l.numar_loc
        FROM Loc l
        JOIN Sector_Sala sec ON l.id_sector = sec.id_sector
        JOIN Programare p ON sec.id_sala = p.id_sala
        WHERE p.id_programare = ?
          AND l.id_loc NOT IN (SELECT id_loc FROM Bilet WHERE id_programare = ?);
    """, (id_programare, id_programare))
    rows = cursor.fetchall()
    conn.close()
    return rows