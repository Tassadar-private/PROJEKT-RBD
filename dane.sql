-- =====================================================================
-- Projekt zaliczeniowy: StreetBite
-- Plik: dane.sql  (dane przykladowe, realistyczne i spojne)
-- Autor: Marek Molenda, s27277
-- =====================================================================
USE streetbite;

-- Czyszczenie (na wypadek ponownego uruchomienia)
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE sprzedaz;
TRUNCATE TABLE event_pracownicy;
TRUNCATE TABLE eventy;
TRUNCATE TABLE truck_menu;
TRUNCATE TABLE dania_alergeny;
TRUNCATE TABLE dania;
TRUNCATE TABLE alergeny;
TRUNCATE TABLE kategorie;
TRUNCATE TABLE lokalizacje;
TRUNCATE TABLE pracownicy;
TRUNCATE TABLE food_trucki;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------------------
-- FOOD_TRUCKI (3 sztuki + zapas) - 10 rekordow
-- ---------------------------------------------------------------------
INSERT INTO food_trucki (nazwa, nr_rejestracyjny, rok_produkcji, aktywny) VALUES
('StreetBite Classic',  'WX12345',  2018, TRUE),
('StreetBite Veggie',   'WX23456',  2020, TRUE),
('StreetBite Grill',    'WX34567',  2021, TRUE),
('StreetBite Sweet',    'WX45678',  2019, TRUE),
('StreetBite Asia',     'WX56789',  2022, TRUE),
('StreetBite Mexico',   'WX67890',  2023, TRUE),
('StreetBite Bar',      'WX78901',  2017, FALSE),
('StreetBite Mini',     'WX89012',  2016, FALSE),
('StreetBite Reserve',  'WX90123',  2024, TRUE),
('StreetBite Old',      'WX01234',  2015, FALSE);

-- ---------------------------------------------------------------------
-- PRACOWNICY - 12 rekordow (kazdy truck 2-3 osoby)
-- ---------------------------------------------------------------------
INSERT INTO pracownicy (imie, nazwisko, pesel, telefon, stawka_godzinowa, data_zatrudnienia) VALUES
('Anna',     'Kowalska',  '95010112345', '600100200', 32.00, '2023-03-15'),
('Piotr',    'Nowak',     '92020223456', '600100201', 35.00, '2022-06-01'),
('Katarzyna','Wisniewska','94030334567', '600100202', 33.50, '2023-09-10'),
('Tomasz',   'Wojcik',    '90040445678', '600100203', 38.00, '2021-04-20'),
('Magdalena','Kowalczyk', '96050556789', '600100204', 30.00, '2024-01-05'),
('Lukasz',   'Kaminski',  '91060667890', '600100205', 36.00, '2022-11-15'),
('Joanna',   'Lewandowska','93070778901','600100206', 34.00, '2023-05-22'),
('Marcin',   'Zielinski', '89080889012', '600100207', 40.00, '2020-07-30'),
('Aleksandra','Szymanska','97090990123', '600100208', 31.00, '2024-04-18'),
('Kamil',    'Wozniak',   '88100101234', '600100209', 37.50, '2021-09-12'),
('Natalia',  'Dabrowska', '95111112345', '600100210', 33.00, '2023-12-01'),
('Jakub',    'Krawczyk',  '92121223456', '600100211', 35.50, '2022-08-08');

-- ---------------------------------------------------------------------
-- LOKALIZACJE - 12 miejsc
-- ---------------------------------------------------------------------
INSERT INTO lokalizacje (nazwa, miasto, adres, typ, pojemnosc_osob) VALUES
('Open Festival',          'Warszawa', 'ul. Targowa 1',         'festiwal',         5000),
('Park Skaryszewski',      'Warszawa', 'al. Zieleniecka 5',     'impreza_miejska',  2000),
('Google Campus',          'Warszawa', 'ul. Emilii Plater 53',  'parking_firmowy',  300),
('Mlode Wino Festival',    'Krakow',   'Rynek Glowny',          'festiwal',         8000),
('CD Projekt HQ',          'Warszawa', 'ul. Jagiellonska 74',   'parking_firmowy',  500),
('Pol-And-Rock',           'Czaplinek','ul. Festiwalowa 1',     'festiwal',        15000),
('Piknik nad Wisla',       'Warszawa', 'Bulwary Wislane',       'impreza_miejska',  4000),
('Allegro Office',         'Poznan',   'ul. Grunwaldzka 182',   'parking_firmowy',  400),
('Juwenalia UW',           'Warszawa', 'Krakowskie Przedmiescie','impreza_miejska', 3000),
('Burger Festival',        'Wroclaw',  'Rynek',                 'festiwal',         6000),
('Asseco Park',            'Rzeszow',  'ul. Olchowa 14',        'parking_firmowy',  250),
('Noc Muzeow',             'Warszawa', 'Plac Defilad',          'impreza_miejska',  3500);

-- ---------------------------------------------------------------------
-- KATEGORIE - 10 sztuk
-- ---------------------------------------------------------------------
INSERT INTO kategorie (nazwa) VALUES
('burger'),('wrap'),('salatka'),('napoj'),('deser'),
('dodatek'),('zupa'),('makaron'),('kanapka'),('sniadanie');

-- ---------------------------------------------------------------------
-- DANIA - 15 pozycji
-- ---------------------------------------------------------------------
INSERT INTO dania (nazwa, opis, cena, koszt_skladnikow, kategoria_id, wegetarianskie, weganskie) VALUES
('Classic Beef Burger',  'Wolowina 150g, cheddar, salata, pomidor, sos BBQ',     28.00, 9.50,  1, FALSE, FALSE),
('Chicken Crunch',       'Chrupiacy kurczak, slaw, sos chipotle',                26.00, 8.00,  1, FALSE, FALSE),
('Veggie Burger',        'Kotlet z ciecierzycy, awokado, salata',                25.00, 7.00,  1, TRUE,  TRUE),
('Halloumi Wrap',        'Halloumi, hummus, kolendra, tortilla',                 22.00, 6.50,  2, TRUE,  FALSE),
('Falafel Wrap',         'Falafel, tahini, salatka, tortilla',                   20.00, 5.50,  2, TRUE,  TRUE),
('Chicken Wrap',         'Kurczak, sos czosnkowy, sałata, tortilla',         21.00, 6.00,  2, FALSE, FALSE),
('Caesar Salad',         'Salata, kurczak, parmezan, sos cezar',                 24.00, 8.50,  3, FALSE, FALSE),
('Quinoa Bowl',          'Quinoa, awokado, granat, dynia',                       26.00, 9.00,  3, TRUE,  TRUE),
('Cola',                 'Coca-Cola 0.33L',                                       7.00, 2.00,  4, TRUE,  TRUE),
('Lemoniada',            'Lemoniada miata-cytryna 0.4L',                          9.00, 2.50,  4, TRUE,  TRUE),
('Kawa',                 'Espresso/Americano',                                    8.00, 2.00,  4, TRUE,  TRUE),
('Brownie',              'Brownie czekoladowe z lodami',                         14.00, 4.00,  5, TRUE,  FALSE),
('Churros',              'Churros z sosem czekoladowym',                         13.00, 3.50,  5, TRUE,  FALSE),
('Frytki belgijskie',    'Frytki z majonezem belgijskim',                        10.00, 2.50,  6, TRUE,  TRUE),
('Onion Rings',          'Krazki cebulowe panierowane',                          11.00, 3.00,  6, TRUE,  FALSE);

-- ---------------------------------------------------------------------
-- ALERGENY - 10 sztuk
-- ---------------------------------------------------------------------
INSERT INTO alergeny (nazwa, opis) VALUES
('gluten',     'Pszenica, jeczmien, zyto'),
('laktoza',    'Mleko i przetwory mleczne'),
('orzechy',    'Orzechy drzewne'),
('jaja',       'Produkty zawierajace jaja'),
('soja',       'Soja i jej pochodne'),
('seler',      'Seler'),
('musztarda',  'Musztarda'),
('sezam',      'Sezam'),
('ryby',       'Ryby'),
('skorupiaki', 'Skorupiaki morskie');

-- ---------------------------------------------------------------------
-- DANIA_ALERGENY (M:N)
-- ---------------------------------------------------------------------
INSERT INTO dania_alergeny (danie_id, alergen_id) VALUES
(1,1),(1,2),(1,7),         -- Classic Beef Burger: gluten, laktoza, musztarda
(2,1),(2,4),               -- Chicken Crunch
(3,1),                     -- Veggie Burger
(4,1),(4,2),(4,8),         -- Halloumi Wrap
(5,1),(5,8),               -- Falafel Wrap
(6,1),(6,2),               -- Chicken Wrap
(7,2),(7,4),(7,9),         -- Caesar Salad
(8,3),                     -- Quinoa Bowl
(12,1),(12,2),(12,4),      -- Brownie
(13,1),(13,2),(13,4),      -- Churros
(15,1),(15,4);             -- Onion Rings

-- ---------------------------------------------------------------------
-- TRUCK_MENU (M:N) - 3 glowne trucki, ich menu (czesc pozycji wspolna)
-- Truck 1 (Classic): burgery, frytki, napoje
-- Truck 2 (Veggie):  wege/wegan, salatki, napoje
-- Truck 3 (Grill):   burgery, wrapy, deser, napoje
-- ---------------------------------------------------------------------
INSERT INTO truck_menu (truck_id, danie_id, cena_lokalna) VALUES
-- Truck 1 - Classic
(1,1,NULL),(1,2,NULL),(1,9,NULL),(1,11,NULL),(1,14,NULL),(1,15,NULL),
-- Truck 2 - Veggie
(2,3,NULL),(2,4,NULL),(2,5,NULL),(2,7,NULL),(2,8,NULL),(2,10,NULL),(2,11,NULL),
-- Truck 3 - Grill
(3,1,29.00),(3,2,27.00),(3,4,NULL),(3,5,NULL),(3,6,NULL),(3,9,NULL),(3,12,NULL),(3,13,NULL),(3,14,NULL);

-- ---------------------------------------------------------------------
-- EVENTY - 15 eventow (3 trucki x kilka dni)
-- ---------------------------------------------------------------------
INSERT INTO eventy (truck_id, lokalizacja_id, data_eventu, godzina_start, godzina_koniec, status) VALUES
(1, 1, '2026-05-15', '12:00:00', '22:00:00', 'zamkniety'),
(1, 3, '2026-05-16', '11:00:00', '15:00:00', 'zamkniety'),
(1, 4, '2026-05-20', '10:00:00', '23:00:00', 'zamkniety'),
(2, 2, '2026-05-15', '14:00:00', '20:00:00', 'zamkniety'),
(2, 7, '2026-05-18', '12:00:00', '22:00:00', 'zamkniety'),
(2, 9, '2026-05-22', '10:00:00', '20:00:00', 'zamkniety'),
(3, 5, '2026-05-15', '11:00:00', '15:00:00', 'zamkniety'),
(3, 6, '2026-05-17', '12:00:00', '23:00:00', 'zamkniety'),
(3,10, '2026-05-19', '12:00:00', '22:00:00', 'zamkniety'),
(1, 8, '2026-05-25', '11:00:00', '15:00:00', 'aktywny'),
(2,11, '2026-05-26', '11:00:00', '15:00:00', 'planowany'),
(3,12, '2026-05-27', '18:00:00', '23:00:00', 'planowany'),
(1, 7, '2026-05-28', '12:00:00', '20:00:00', 'planowany'),
(2, 1, '2026-05-29', '12:00:00', '22:00:00', 'planowany'),
(3, 4, '2026-05-30', '10:00:00', '23:00:00', 'planowany');

-- ---------------------------------------------------------------------
-- EVENT_PRACOWNICY (M:N) - kto pracowal na ktorym evencie i ile godzin
-- ---------------------------------------------------------------------
INSERT INTO event_pracownicy (event_id, pracownik_id, godziny_przepracowane) VALUES
(1, 1, 10.00),(1, 2, 10.00),
(2, 1, 4.00), (2, 3, 4.00),
(3, 2, 13.00),(3, 3, 13.00),(3, 4, 13.00),
(4, 5, 6.00), (4, 6, 6.00),
(5, 5, 10.00),(5, 7, 10.00),
(6, 6, 10.00),(6, 7, 10.00),
(7, 8, 4.00), (7, 9, 4.00),
(8, 8, 11.00),(8,10, 11.00),(8,11, 11.00),
(9, 9, 10.00),(9,10, 10.00),
(10, 1, 4.00),(10, 2, 4.00),
(11, 5, 4.00),(11,12, 4.00),
(12, 8, 5.00),(12,11, 5.00);

-- ---------------------------------------------------------------------
-- SPRZEDAZ - rejestr transakcji (~40 rekordow)
-- ---------------------------------------------------------------------
INSERT INTO sprzedaz (event_id, danie_id, ilosc, cena_jednostkowa, data_godzina) VALUES
-- Event 1 (Truck 1, Open Festival)
(1, 1, 45, 28.00, '2026-05-15 13:15:00'),
(1, 2, 38, 26.00, '2026-05-15 14:00:00'),
(1, 9, 80,  7.00, '2026-05-15 14:30:00'),
(1,14, 50, 10.00, '2026-05-15 15:00:00'),
(1,15, 30, 11.00, '2026-05-15 17:00:00'),
-- Event 2 (Truck 1, Google Campus)
(2, 1, 18, 28.00, '2026-05-16 12:30:00'),
(2, 2, 22, 26.00, '2026-05-16 13:00:00'),
(2, 9, 35,  7.00, '2026-05-16 13:30:00'),
-- Event 3 (Truck 1, Mlode Wino - Krakow)
(3, 1, 60, 28.00, '2026-05-20 13:00:00'),
(3, 2, 52, 26.00, '2026-05-20 15:00:00'),
(3, 9,100,  7.00, '2026-05-20 16:00:00'),
(3,14, 70, 10.00, '2026-05-20 18:00:00'),
-- Event 4 (Truck 2 Veggie, Park Skaryszewski)
(4, 3, 25, 25.00, '2026-05-15 15:00:00'),
(4, 5, 18, 20.00, '2026-05-15 16:00:00'),
(4, 8, 12, 26.00, '2026-05-15 17:00:00'),
(4,10, 30,  9.00, '2026-05-15 18:00:00'),
-- Event 5 (Truck 2, Piknik nad Wisla)
(5, 3, 40, 25.00, '2026-05-18 14:00:00'),
(5, 5, 35, 20.00, '2026-05-18 15:00:00'),
(5, 7, 28, 24.00, '2026-05-18 16:00:00'),
(5,10, 55,  9.00, '2026-05-18 17:00:00'),
-- Event 6 (Truck 2, Juwenalia UW)
(6, 3, 22, 25.00, '2026-05-22 12:00:00'),
(6, 5, 30, 20.00, '2026-05-22 13:00:00'),
(6, 8, 15, 26.00, '2026-05-22 14:00:00'),
-- Event 7 (Truck 3 Grill, CD Projekt HQ)
(7, 1, 20, 29.00, '2026-05-15 12:30:00'),
(7, 4, 15, 22.00, '2026-05-15 13:00:00'),
(7,12, 10, 14.00, '2026-05-15 14:00:00'),
-- Event 8 (Truck 3, Pol-And-Rock)
(8, 1, 85, 29.00, '2026-05-17 14:00:00'),
(8, 2, 70, 27.00, '2026-05-17 15:30:00'),
(8, 4, 50, 22.00, '2026-05-17 16:00:00'),
(8, 6, 60, 21.00, '2026-05-17 17:00:00'),
(8, 9,180,  7.00, '2026-05-17 18:00:00'),
(8,12, 40, 14.00, '2026-05-17 20:00:00'),
(8,13, 35, 13.00, '2026-05-17 21:00:00'),
-- Event 9 (Truck 3, Burger Festival Wroclaw)
(9, 1, 70, 29.00, '2026-05-19 13:00:00'),
(9, 2, 55, 27.00, '2026-05-19 14:00:00'),
(9, 6, 30, 21.00, '2026-05-19 15:00:00'),
(9,14, 60, 10.00, '2026-05-19 16:00:00'),
(9,12, 25, 14.00, '2026-05-19 19:00:00');
