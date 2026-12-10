from database import init_db, get_program_complet, get_locuri_libere


def main():
    print("Initializare baza de date Casa de Bilete...")
    init_db()
    print("Baza de date (14 tabele + View-uri) a fost incarcata cu succes!\n")

    print("=== PROGRAM EVENIMENTE (din View-ul v_program_complet) ===")
    for ev, cladire, sala, data_ora, status in get_program_complet():
        print(f"- {ev} | {cladire} ({sala}) | {data_ora} | Status: {status}")

    print("\n=== VERIFICARE LOCURI LIBERE (Programarea 1 - Hamlet) ===")
    locuri = get_locuri_libere(1)
    for id_loc, sector, rand, nr in locuri:
        print(f"Loc ID {id_loc}: Sector {sector}, Rand {rand}, Scaun {nr}")


if __name__ == "__main__":
    main()