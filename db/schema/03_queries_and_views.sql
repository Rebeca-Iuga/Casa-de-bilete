-- ==========================================
-- PARTEA 1: VIEW-URI (3 View-uri utile)
-- ==========================================

-- View 1: Programul complet al evenimentelor (leaga 5 tabele)
CREATE VIEW v_program_complet AS
SELECT 
    p.id_programare,
    e.titlu AS eveniment,
    t.denumire AS tip_eveniment,
    o.nume_companie AS organizator,
    c.nume_cladire AS cladire,
    s.nume_sala AS sala,
    p.data_ora_inceput,
    e.durata_minute,
    p.status
FROM Programare p
JOIN Eveniment e ON p.id_eveniment = e.id_eveniment
JOIN Tip_Eveniment t ON e.id_tip = t.id_tip
JOIN Organizator o ON e.id_organizator = o.id_organizator
JOIN Sala s ON p.id_sala = s.id_sala
JOIN Cladire c ON s.id_cladire = c.id_cladire;

-- View 2: Detalii complete despre biletele vandute (leaga 7 tabele)
CREATE VIEW v_bilete_detaliate AS
SELECT 
    b.id_bilet,
    cl.nume || ' ' || cl.prenume AS client,
    e.titlu AS eveniment,
    c.nume_cladire AS cladire,
    s.nume_sala AS sala,
    sec.nume_sector AS sector,
    l.rand,
    l.numar_loc,
    cat.denumire AS categorie_bilet,
    b.pret_final
FROM Bilet b
JOIN Comanda_Tranzactie cmd ON b.id_comanda = cmd.id_comanda
JOIN Client cl ON cmd.id_client = cl.id_client
JOIN Programare p ON b.id_programare = p.id_programare
JOIN Eveniment e ON p.id_eveniment = e.id_eveniment
JOIN Loc l ON b.id_loc = l.id_loc
JOIN Sector_Sala sec ON l.id_sector = sec.id_sector
JOIN Sala s ON sec.id_sala = s.id_sala
JOIN Cladire c ON s.id_cladire = c.id_cladire
JOIN Categorie_Bilet cat ON b.id_categorie = cat.id_categorie;

-- View 3: Situatia incasarilor pe fiecare eveniment
CREATE VIEW v_raport_incasari_evenimente AS
SELECT 
    e.titlu AS eveniment,
    COUNT(b.id_bilet) AS bilete_vandute,
    COALESCE(SUM(b.pret_final), 0) AS total_incasari
FROM Eveniment e
LEFT JOIN Programare p ON e.id_eveniment = p.id_eveniment
LEFT JOIN Bilet b ON p.id_programare = b.id_programare
GROUP BY e.id_eveniment, e.titlu;


-- ==========================================
-- PARTEA 2: CELE 20 DE INTEROGARI SQL
-- ==========================================

-- 1. Selectare simpla: Toate cladirile din hub-ul cultural
SELECT * FROM Cladire;

-- 2. Filtrare si ordonare: Salile cu capacitate mai mare de 400 de locuri, ordonate descrescator
SELECT nume_sala, capacitate_totala, tip_sala 
FROM Sala 
WHERE capacitate_totala > 400 
ORDER BY capacitate_totala DESC;

-- 3. Filtrare cu LIKE: Clientii care au adresa de email pe domeniul 'email.ro'
SELECT nume, prenume, email 
FROM Client 
WHERE email LIKE '%@email.ro';

-- 4. JOIN simplu: Sali si cladirea din care fac parte
SELECT c.nume_cladire, s.nume_sala, s.capacitate_totala
FROM Sala s
JOIN Cladire c ON s.id_cladire = c.id_cladire;

-- 5. JOIN multiplu: Artistii care participa la fiecare eveniment
SELECT e.titlu AS eveniment, a.nume_artist, a.gen_artistic
FROM Eveniment e
JOIN Eveniment_Artist ea ON e.id_eveniment = ea.id_eveniment
JOIN Artist a ON ea.id_artist = a.id_artist
ORDER BY e.titlu;

-- 6. JOIN cu filtrare: Toate evenimentele programate la 'Teatrul National'
SELECT eveniment, sala, data_ora_inceput, status
FROM v_program_complet
WHERE cladire = 'Teatrul National';

-- 7. Agregare + GROUP BY: Numarul de sali din fiecare cladire
SELECT c.nume_cladire, COUNT(s.id_sala) AS numar_sali, SUM(s.capacitate_totala) AS capacitate_cladire
FROM Cladire c
LEFT JOIN Sala s ON c.id_cladire = s.id_cladire
GROUP BY c.id_cladire, c.nume_cladire;

-- 8. Agregare + GROUP BY: Totalul cheltuit de fiecare client
SELECT cl.nume, cl.prenume, COUNT(cmd.id_comanda) AS nr_comenzi, SUM(cmd.total_plata) AS total_cheltuit
FROM Client cl
JOIN Comanda_Tranzactie cmd ON cl.id_client = cmd.id_client
GROUP BY cl.id_client, cl.nume, cl.prenume
ORDER BY total_cheltuit DESC;

-- 9. GROUP BY + HAVING: Clientii care au cheltuit peste 200 RON in total
SELECT cl.nume, cl.prenume, SUM(cmd.total_plata) AS total_cheltuit
FROM Client cl
JOIN Comanda_Tranzactie cmd ON cl.id_client = cmd.id_client
GROUP BY cl.id_client, cl.nume, cl.prenume
HAVING SUM(cmd.total_plata) > 200;

-- 10. GROUP BY + HAVING: Evenimentele care au cel putin 2 programari
SELECT e.titlu, COUNT(p.id_programare) AS nr_reprezentatii
FROM Eveniment e
JOIN Programare p ON e.id_eveniment = p.id_eveniment
GROUP BY e.id_eveniment, e.titlu
HAVING COUNT(p.id_programare) >= 2;

-- 11. Agregare pe categorii: Cate bilete s-au vandut din fiecare categorie de reducere
SELECT cat.denumire, cat.reducere_procent, COUNT(b.id_bilet) AS nr_bilete, ROUND(AVG(b.pret_final), 2) AS pret_mediu
FROM Categorie_Bilet cat
LEFT JOIN Bilet b ON cat.id_categorie = b.id_categorie
GROUP BY cat.id_categorie, cat.denumire, cat.reducere_procent;

-- 12. Subinterogare in WHERE: Evenimentele cu durata mai mare decat durata medie a tuturor evenimentelor
SELECT titlu, durata_minute
FROM Eveniment
WHERE durata_minute > (SELECT AVG(durata_minute) FROM Eveniment);

-- 13. Subinterogare cu IN: Clientii care au cumparat bilete la evenimente de tip 'Teatru'
SELECT nume, prenume, email
FROM Client
WHERE id_client IN (
    SELECT cmd.id_client
    FROM Comanda_Tranzactie cmd
    JOIN Bilet b ON cmd.id_comanda = b.id_comanda
    JOIN Programare p ON b.id_programare = p.id_programare
    JOIN Eveniment e ON p.id_eveniment = e.id_eveniment
    JOIN Tip_Eveniment t ON e.id_tip = t.id_tip
    WHERE t.denumire = 'Teatru'
);

-- 14. Subinterogare pentru locuri libere: Locurile disponibile pentru programarea cu id = 1
SELECT l.id_loc, sec.nume_sector, l.rand, l.numar_loc
FROM Loc l
JOIN Sector_Sala sec ON l.id_sector = sec.id_sector
JOIN Programare p ON sec.id_sala = p.id_sala
WHERE p.id_programare = 1
  AND l.id_loc NOT IN (SELECT id_loc FROM Bilet WHERE id_programare = 1);

-- 15. Interogare pe VIEW: Top evenimente dupa incasari
SELECT * FROM v_raport_incasari_evenimente ORDER BY total_incasari DESC;

-- 16. Interogare pe VIEW: Biletele emise pentru clientul 'Popescu Andrei'
SELECT * FROM v_bilete_detaliate WHERE client = 'Popescu Andrei';

-- 17. DML - INSERT: Adaugarea unui client nou
INSERT INTO Client (id_client, nume, prenume, email) 
VALUES (6, 'Munteanu', 'Elena', 'elena.munteanu@email.ro');

-- 18. DML - UPDATE: Modificarea numarului de telefon al unui organizator
UPDATE Organizator 
SET telefon = '0722999888' 
WHERE id_organizator = 1;

-- 19. DML - UPDATE: Anularea unei programari (ex: programarea 6)
UPDATE Programare 
SET status = 'Anulat' 
WHERE id_programare = 6;

-- 20. DML - DELETE: Stergerea clientului de test adaugat la interogarea 17
DELETE FROM Client 
WHERE id_client = 6;
