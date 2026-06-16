-- =====================================================================
-- Projekt zaliczeniowy: Relacyjne Bazy Danych
-- Scenariusz 9: System zarzadzania food truckiem "StreetBite"
-- Autor: Marek Molenda, s27277
-- DBMS: MySQL 8
-- Plik: schemat.sql  (DDL - tabele, klucze, ograniczenia)
-- =====================================================================

DROP DATABASE IF EXISTS streetbite;
CREATE DATABASE streetbite CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE streetbite;

-- ---------------------------------------------------------------------
-- 1. FOOD_TRUCKI - flota pana Darka
-- ---------------------------------------------------------------------
CREATE TABLE food_trucki (
    truck_id          INT AUTO_INCREMENT PRIMARY KEY,
    nazwa             VARCHAR(60)  NOT NULL,
    nr_rejestracyjny  VARCHAR(10)  NOT NULL UNIQUE,
    rok_produkcji     SMALLINT     NOT NULL,
    aktywny           BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_truck_rok CHECK (rok_produkcji BETWEEN 1990 AND 2030)
);

-- ---------------------------------------------------------------------
-- 2. PRACOWNICY
-- ---------------------------------------------------------------------
CREATE TABLE pracownicy (
    pracownik_id      INT AUTO_INCREMENT PRIMARY KEY,
    imie              VARCHAR(40)    NOT NULL,
    nazwisko          VARCHAR(60)    NOT NULL,
    pesel             CHAR(11)       NOT NULL UNIQUE,
    telefon           VARCHAR(15)    NOT NULL,
    stawka_godzinowa  DECIMAL(6,2)   NOT NULL,
    data_zatrudnienia DATE           NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT chk_prac_stawka CHECK (stawka_godzinowa > 0),
    CONSTRAINT chk_prac_pesel  CHECK (CHAR_LENGTH(pesel) = 11)
);

-- ---------------------------------------------------------------------
-- 3. LOKALIZACJE - festiwale, parkingi firmowe, imprezy miejskie
-- ---------------------------------------------------------------------
CREATE TABLE lokalizacje (
    lokalizacja_id    INT AUTO_INCREMENT PRIMARY KEY,
    nazwa             VARCHAR(80)  NOT NULL,
    miasto            VARCHAR(60)  NOT NULL,
    adres             VARCHAR(120) NOT NULL,
    typ               ENUM('festiwal','parking_firmowy','impreza_miejska') NOT NULL,
    pojemnosc_osob    INT          NOT NULL DEFAULT 100,
    CONSTRAINT chk_lok_pojemnosc CHECK (pojemnosc_osob > 0),
    CONSTRAINT uk_lok_nazwa_miasto UNIQUE (nazwa, miasto)
);

-- ---------------------------------------------------------------------
-- 4. KATEGORIE - burger, wrap, salatka, napoj, deser
-- ---------------------------------------------------------------------
CREATE TABLE kategorie (
    kategoria_id  INT AUTO_INCREMENT PRIMARY KEY,
    nazwa         VARCHAR(40) NOT NULL UNIQUE
);

-- ---------------------------------------------------------------------
-- 5. DANIA - stala baza dan (menu sezonowo zmienia sie poprzez truck_menu)
-- ---------------------------------------------------------------------
CREATE TABLE dania (
    danie_id          INT AUTO_INCREMENT PRIMARY KEY,
    nazwa             VARCHAR(80)  NOT NULL UNIQUE,
    opis              VARCHAR(255),
    cena              DECIMAL(7,2) NOT NULL,
    koszt_skladnikow  DECIMAL(7,2) NOT NULL,
    kategoria_id      INT          NOT NULL,
    wegetarianskie    BOOLEAN      NOT NULL DEFAULT FALSE,
    weganskie         BOOLEAN      NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_dania_kategoria
        FOREIGN KEY (kategoria_id) REFERENCES kategorie(kategoria_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_dania_cena   CHECK (cena > 0),
    CONSTRAINT chk_dania_koszt  CHECK (koszt_skladnikow >= 0),
    CONSTRAINT chk_dania_marza  CHECK (cena > koszt_skladnikow),
    CONSTRAINT chk_dania_wege   CHECK (NOT (weganskie = TRUE AND wegetarianskie = FALSE))
);

-- ---------------------------------------------------------------------
-- 6. ALERGENY - gluten, laktoza, orzechy, ...
-- ---------------------------------------------------------------------
CREATE TABLE alergeny (
    alergen_id  INT AUTO_INCREMENT PRIMARY KEY,
    nazwa       VARCHAR(40) NOT NULL UNIQUE,
    opis        VARCHAR(120)
);

-- ---------------------------------------------------------------------
-- 7. DANIA_ALERGENY (M:N)  dania <-> alergeny
-- ---------------------------------------------------------------------
CREATE TABLE dania_alergeny (
    danie_id    INT NOT NULL,
    alergen_id  INT NOT NULL,
    PRIMARY KEY (danie_id, alergen_id),
    CONSTRAINT fk_da_danie
        FOREIGN KEY (danie_id)   REFERENCES dania(danie_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_da_alergen
        FOREIGN KEY (alergen_id) REFERENCES alergeny(alergen_id)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- 8. TRUCK_MENU (M:N)  truck <-> dania
--    Kazdy truck ma wlasne menu (czesc pozycji sie pokrywa).
--    cena_lokalna pozwala nadpisac cene bazowa dla danego trucka.
-- ---------------------------------------------------------------------
CREATE TABLE truck_menu (
    truck_id      INT          NOT NULL,
    danie_id      INT          NOT NULL,
    cena_lokalna  DECIMAL(7,2) DEFAULT NULL,
    PRIMARY KEY (truck_id, danie_id),
    CONSTRAINT fk_tm_truck
        FOREIGN KEY (truck_id) REFERENCES food_trucki(truck_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_tm_danie
        FOREIGN KEY (danie_id) REFERENCES dania(danie_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_tm_cena CHECK (cena_lokalna IS NULL OR cena_lokalna > 0)
);

-- ---------------------------------------------------------------------
-- 9. EVENTY - codzienne wyjazdy: truck + lokalizacja + data + godziny
-- ---------------------------------------------------------------------
CREATE TABLE eventy (
    event_id        INT AUTO_INCREMENT PRIMARY KEY,
    truck_id        INT       NOT NULL,
    lokalizacja_id  INT       NOT NULL,
    data_eventu     DATE      NOT NULL,
    godzina_start   TIME      NOT NULL,
    godzina_koniec  TIME      NOT NULL,
    status          ENUM('planowany','aktywny','zamkniety','odwolany')
                    NOT NULL DEFAULT 'planowany',
    CONSTRAINT fk_ev_truck
        FOREIGN KEY (truck_id)       REFERENCES food_trucki(truck_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ev_lokalizacja
        FOREIGN KEY (lokalizacja_id) REFERENCES lokalizacje(lokalizacja_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_ev_godziny CHECK (godzina_koniec > godzina_start),
    CONSTRAINT uk_ev_truck_data UNIQUE (truck_id, data_eventu, godzina_start)
);

-- ---------------------------------------------------------------------
-- 10. EVENT_PRACOWNICY (M:N)  event <-> pracownik
--     Plus liczba godzin przepracowanych przez danego pracownika.
-- ---------------------------------------------------------------------
CREATE TABLE event_pracownicy (
    event_id              INT          NOT NULL,
    pracownik_id          INT          NOT NULL,
    godziny_przepracowane DECIMAL(4,2) NOT NULL DEFAULT 8.00,
    PRIMARY KEY (event_id, pracownik_id),
    CONSTRAINT fk_ep_event
        FOREIGN KEY (event_id)     REFERENCES eventy(event_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ep_pracownik
        FOREIGN KEY (pracownik_id) REFERENCES pracownicy(pracownik_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_ep_godziny CHECK (godziny_przepracowane BETWEEN 0 AND 24)
);

-- ---------------------------------------------------------------------
-- 11. SPRZEDAZ - rejestr sprzedazy poszczegolnych dan na eventach
-- ---------------------------------------------------------------------
CREATE TABLE sprzedaz (
    sprzedaz_id       INT AUTO_INCREMENT PRIMARY KEY,
    event_id          INT          NOT NULL,
    danie_id          INT          NOT NULL,
    ilosc             INT          NOT NULL DEFAULT 1,
    cena_jednostkowa  DECIMAL(7,2) NOT NULL,
    data_godzina      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_sp_event
        FOREIGN KEY (event_id) REFERENCES eventy(event_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_sp_danie
        FOREIGN KEY (danie_id) REFERENCES dania(danie_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_sp_ilosc CHECK (ilosc > 0),
    CONSTRAINT chk_sp_cena  CHECK (cena_jednostkowa > 0)
);

-- ---------------------------------------------------------------------
-- INDEKSY pomocnicze (przyspieszaja raporty)
-- ---------------------------------------------------------------------
CREATE INDEX idx_eventy_data        ON eventy(data_eventu);
CREATE INDEX idx_sprzedaz_event     ON sprzedaz(event_id);
CREATE INDEX idx_sprzedaz_danie     ON sprzedaz(danie_id);
CREATE INDEX idx_sprzedaz_data      ON sprzedaz(data_godzina);
