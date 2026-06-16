-- =====================================================================
-- Projekt zaliczeniowy: StreetBite
-- Plik: zapytania.sql  (SELECTy + widok + funkcja + procedura + trigger + transakcja)
-- Autor: Marek Molenda, s27277
-- =====================================================================
USE streetbite;

-- ====================================================================
-- CZESC 1: 10 ZAPYTAN SELECT
-- ====================================================================

-- ---------------------------------------------------------------------
-- 1. WHERE z roznymi operatorami (BETWEEN, LIKE, IN, AND)
--    Dania wegetarianskie z cena 20-26 zl, ktorych nazwa nie zaczyna sie na "Chicken"
-- ---------------------------------------------------------------------
SELECT danie_id, nazwa, cena, kategoria_id
FROM dania
WHERE cena BETWEEN 20 AND 26
  AND wegetarianskie = TRUE
  AND nazwa NOT LIKE 'Chicken%'
  AND kategoria_id IN (1,2,3);

-- ---------------------------------------------------------------------
-- 2. INNER JOIN - rejestr sprzedazy z nazwa dania i numerem trucka
-- ---------------------------------------------------------------------
SELECT s.sprzedaz_id,
       d.nazwa            AS danie,
       ft.nazwa           AS truck,
       l.nazwa            AS lokalizacja,
       s.ilosc,
       s.cena_jednostkowa,
       s.ilosc * s.cena_jednostkowa AS wartosc
FROM sprzedaz s
INNER JOIN dania       d  ON d.danie_id       = s.danie_id
INNER JOIN eventy      e  ON e.event_id       = s.event_id
INNER JOIN food_trucki ft ON ft.truck_id      = e.truck_id
INNER JOIN lokalizacje l  ON l.lokalizacja_id = e.lokalizacja_id
ORDER BY s.data_godzina;

-- ---------------------------------------------------------------------
-- 3. LEFT JOIN - wszystkie trucki + ich eventy (nawet bez eventow)
--    Pokazuje rowniez nieaktywne trucki bez zaplanowanych wyjazdow.
-- ---------------------------------------------------------------------
SELECT ft.nazwa AS truck,
       ft.aktywny,
       e.event_id,
       e.data_eventu,
       e.status
FROM food_trucki ft
LEFT JOIN eventy e ON e.truck_id = ft.truck_id
ORDER BY ft.truck_id, e.data_eventu;

-- ---------------------------------------------------------------------
-- 4. GROUP BY + HAVING - trucki z przychodem > 5000 zl
-- ---------------------------------------------------------------------
SELECT ft.truck_id,
       ft.nazwa AS truck,
       SUM(s.ilosc * s.cena_jednostkowa) AS przychod_pln,
       COUNT(DISTINCT e.event_id)        AS liczba_eventow
FROM food_trucki ft
JOIN eventy      e ON e.truck_id = ft.truck_id
JOIN sprzedaz    s ON s.event_id = e.event_id
GROUP BY ft.truck_id, ft.nazwa
HAVING SUM(s.ilosc * s.cena_jednostkowa) > 5000
ORDER BY przychod_pln DESC;

-- ---------------------------------------------------------------------
-- 5. ORDER BY + LIMIT - TOP 5 najlepiej sprzedajacych sie dan (po sztukach)
-- ---------------------------------------------------------------------
SELECT d.nazwa,
       SUM(s.ilosc)                       AS sztuk_sprzedanych,
       SUM(s.ilosc * s.cena_jednostkowa)  AS przychod_pln
FROM dania d
JOIN sprzedaz s ON s.danie_id = d.danie_id
GROUP BY d.danie_id, d.nazwa
ORDER BY sztuk_sprzedanych DESC
LIMIT 5;

-- ---------------------------------------------------------------------
-- 6. Podzapytanie WHERE ... IN (SELECT ...)
--    Wszystkie dania zawierajace gluten LUB laktoze.
-- ---------------------------------------------------------------------
SELECT d.danie_id, d.nazwa, d.cena
FROM dania d
WHERE d.danie_id IN (
    SELECT da.danie_id
    FROM dania_alergeny da
    JOIN alergeny a ON a.alergen_id = da.alergen_id
    WHERE a.nazwa IN ('gluten','laktoza')
)
ORDER BY d.nazwa;

-- ---------------------------------------------------------------------
-- 7. EXISTS - lokalizacje, na ktorych odbyl sie co najmniej jeden zamkniety event
-- ---------------------------------------------------------------------
SELECT l.lokalizacja_id, l.nazwa, l.miasto, l.typ
FROM lokalizacje l
WHERE EXISTS (
    SELECT 1 FROM eventy e
    WHERE e.lokalizacja_id = l.lokalizacja_id
      AND e.status = 'zamkniety'
);

-- ---------------------------------------------------------------------
-- 8. Dzienny przychod per truck (raport dla pana Darka)
-- ---------------------------------------------------------------------
SELECT e.data_eventu,
       ft.nazwa AS truck,
       SUM(s.ilosc * s.cena_jednostkowa) AS przychod_dzienny
FROM eventy      e
JOIN food_trucki ft ON ft.truck_id = e.truck_id
JOIN sprzedaz    s  ON s.event_id  = e.event_id
GROUP BY e.data_eventu, ft.truck_id, ft.nazwa
ORDER BY e.data_eventu, przychod_dzienny DESC;

-- ---------------------------------------------------------------------
-- 9. Koszt pracy per event (godziny x stawka)
-- ---------------------------------------------------------------------
SELECT e.event_id,
       e.data_eventu,
       ft.nazwa AS truck,
       l.nazwa  AS lokalizacja,
       SUM(ep.godziny_przepracowane)                          AS lacznie_godzin,
       SUM(ep.godziny_przepracowane * p.stawka_godzinowa)     AS koszt_pracy_pln
FROM eventy             e
JOIN event_pracownicy   ep ON ep.event_id     = e.event_id
JOIN pracownicy         p  ON p.pracownik_id  = ep.pracownik_id
JOIN food_trucki        ft ON ft.truck_id     = e.truck_id
JOIN lokalizacje        l  ON l.lokalizacja_id= e.lokalizacja_id
GROUP BY e.event_id, e.data_eventu, ft.nazwa, l.nazwa
ORDER BY koszt_pracy_pln DESC;

-- ---------------------------------------------------------------------
-- 10. Najlepsza lokalizacja po przychodzie (z liczba transakcji)
-- ---------------------------------------------------------------------
SELECT l.nazwa                            AS lokalizacja,
       l.miasto,
       l.typ,
       COUNT(s.sprzedaz_id)               AS transakcji,
       SUM(s.ilosc * s.cena_jednostkowa)  AS przychod_pln
FROM lokalizacje l
JOIN eventy   e ON e.lokalizacja_id = l.lokalizacja_id
JOIN sprzedaz s ON s.event_id       = e.event_id
GROUP BY l.lokalizacja_id, l.nazwa, l.miasto, l.typ
ORDER BY przychod_pln DESC
LIMIT 10;

-- ====================================================================
-- CZESC 2: WIDOK
-- ====================================================================
-- v_raport_eventow: kompletne podsumowanie kazdego eventu
--   - przychod, koszt skladnikow, koszt pracy, zysk netto
-- ----------------------------------------------------------------------
DROP VIEW IF EXISTS v_raport_eventow;
CREATE VIEW v_raport_eventow AS
SELECT
    e.event_id,
    e.data_eventu,
    ft.nazwa  AS truck,
    l.nazwa   AS lokalizacja,
    l.miasto,
    e.status,
    COALESCE(sp.przychod,          0) AS przychod_pln,
    COALESCE(sp.koszt_skladnikow,  0) AS koszt_skladnikow_pln,
    COALESCE(pr.koszt_pracy,       0) AS koszt_pracy_pln,
    COALESCE(sp.przychod, 0)
        - COALESCE(sp.koszt_skladnikow, 0)
        - COALESCE(pr.koszt_pracy, 0)  AS zysk_pln
FROM eventy e
JOIN food_trucki ft ON ft.truck_id      = e.truck_id
JOIN lokalizacje l  ON l.lokalizacja_id = e.lokalizacja_id
LEFT JOIN (
    SELECT s.event_id,
           SUM(s.ilosc * s.cena_jednostkowa) AS przychod,
           SUM(s.ilosc * d.koszt_skladnikow) AS koszt_skladnikow
    FROM sprzedaz s
    JOIN dania d ON d.danie_id = s.danie_id
    GROUP BY s.event_id
) sp ON sp.event_id = e.event_id
LEFT JOIN (
    SELECT ep.event_id,
           SUM(ep.godziny_przepracowane * p.stawka_godzinowa) AS koszt_pracy
    FROM event_pracownicy ep
    JOIN pracownicy p ON p.pracownik_id = ep.pracownik_id
    GROUP BY ep.event_id
) pr ON pr.event_id = e.event_id;

-- Uzycie widoku:
-- SELECT * FROM v_raport_eventow ORDER BY zysk_pln DESC;


-- ====================================================================
-- CZESC 3: FUNKCJA UZYTKOWNIKA
-- ====================================================================
-- f_marza_dania(p_danie_id) -> procentowa marza dania (cena vs koszt)
-- ----------------------------------------------------------------------
DROP FUNCTION IF EXISTS f_marza_dania;
DELIMITER //
CREATE FUNCTION f_marza_dania(p_danie_id INT)
RETURNS DECIMAL(5,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_cena   DECIMAL(7,2);
    DECLARE v_koszt  DECIMAL(7,2);
    DECLARE v_marza  DECIMAL(5,2);

    SELECT cena, koszt_skladnikow
      INTO v_cena, v_koszt
      FROM dania WHERE danie_id = p_danie_id;

    IF v_cena IS NULL OR v_cena = 0 THEN
        RETURN NULL;
    END IF;

    SET v_marza = ROUND((v_cena - v_koszt) / v_cena * 100, 2);
    RETURN v_marza;
END //
DELIMITER ;

-- Przyklad uzycia:
-- SELECT nazwa, cena, koszt_skladnikow, f_marza_dania(danie_id) AS marza_proc
-- FROM dania ORDER BY marza_proc DESC;


-- ====================================================================
-- CZESC 4: PROCEDURA SKLADOWANA
-- ====================================================================
-- p_zamknij_event: zamyka event i zwraca podsumowanie
-- (zmienia status na 'zamkniety' + zwraca przychod, koszty, zysk)
-- ----------------------------------------------------------------------
DROP PROCEDURE IF EXISTS p_zamknij_event;
DELIMITER //
CREATE PROCEDURE p_zamknij_event(IN p_event_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status INTO v_status FROM eventy WHERE event_id = p_event_id;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Event o podanym ID nie istnieje';
    END IF;

    IF v_status = 'zamkniety' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Event jest juz zamkniety';
    END IF;

    UPDATE eventy
       SET status = 'zamkniety'
     WHERE event_id = p_event_id;

    SELECT event_id,
           data_eventu,
           truck,
           lokalizacja,
           przychod_pln,
           koszt_skladnikow_pln,
           koszt_pracy_pln,
           zysk_pln
    FROM v_raport_eventow
    WHERE event_id = p_event_id;
END //
DELIMITER ;

-- Przyklad uzycia:
-- CALL p_zamknij_event(10);


-- ====================================================================
-- CZESC 5: TRIGGER
-- ====================================================================
-- trg_sprzedaz_check_menu: przed INSERTem do sprzedazy sprawdza,
-- czy danie jest faktycznie w menu trucka prowadzacego event.
-- (gwarancja spojnosci - truck nie moze sprzedac dania ktorego nie ma w menu)
-- ----------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_sprzedaz_check_menu;
DELIMITER //
CREATE TRIGGER trg_sprzedaz_check_menu
BEFORE INSERT ON sprzedaz
FOR EACH ROW
BEGIN
    DECLARE v_truck_id INT;
    DECLARE v_count    INT;

    SELECT truck_id INTO v_truck_id
      FROM eventy WHERE event_id = NEW.event_id;

    SELECT COUNT(*) INTO v_count
      FROM truck_menu
     WHERE truck_id = v_truck_id
       AND danie_id = NEW.danie_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Truck nie ma tego dania w swoim menu';
    END IF;
END //
DELIMITER ;

-- Test triggera (powinien zwrocic blad - truck 1 nie ma w menu dania nr 8):
-- INSERT INTO sprzedaz (event_id, danie_id, ilosc, cena_jednostkowa)
-- VALUES (1, 8, 1, 26.00);


-- ====================================================================
-- CZESC 6: TRANSAKCJA (BEGIN / COMMIT / ROLLBACK)
-- ====================================================================
-- Atomowe utworzenie nowego eventu wraz z przypisaniem pracownikow.
-- Jezeli ktorykolwiek krok sie nie powiedzie - rollback.
-- ----------------------------------------------------------------------
START TRANSACTION;

INSERT INTO eventy (truck_id, lokalizacja_id, data_eventu, godzina_start, godzina_koniec, status)
VALUES (1, 2, '2026-06-05', '12:00:00', '20:00:00', 'planowany');

SET @nowy_event = LAST_INSERT_ID();

INSERT INTO event_pracownicy (event_id, pracownik_id, godziny_przepracowane)
VALUES
    (@nowy_event, 1, 8.00),
    (@nowy_event, 2, 8.00);

-- jezeli wszystko sie udalo:
COMMIT;

-- przykladowy rollback (gdyby cos sie zlamalo):
-- ROLLBACK;
