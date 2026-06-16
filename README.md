# Projekt zaliczeniowy - Relacyjne Bazy Danych

**Autor:** Marek Molenda, s27277
**Scenariusz 9:** System zarzadzania food truckiem **StreetBite**
**DBMS:** MySQL 8

---

## 1. Klient i problem

Pan Darek prowadzi 3 food trucki, ktore jezdza po festiwalach, parkingach
firmowych i imprezach miejskich. Potrzebuje systemu, ktory pozwoli:

- katalogowac dania (z alergenami, kategoria, oznaczeniem wege/wegan),
- definiowac menu osobno dla kazdego trucka (czesc pozycji sie pokrywa),
- planowac eventy (truck + lokalizacja + data + godziny + obsada),
- rejestrowac sprzedaz na evencie,
- liczyc dzienny przychod per truck, koszt skladnikow, koszt pracy i zysk,
- wskazywac najlepiej sprzedajace sie dania oraz najbardziej dochodowe eventy.

---

## 2. Struktura bazy

11 tabel, 3 relacje M:N, 5 relacji 1:N.

| # | Tabela | Opis |
|---|--------|------|
| 1 | `food_trucki` | flota - 3 aktywne trucki + zapasowe |
| 2 | `pracownicy` | stawka godzinowa, PESEL, telefon |
| 3 | `lokalizacje` | festiwal / parking_firmowy / impreza_miejska |
| 4 | `kategorie` | burger, wrap, salatka, napoj, deser, dodatek |
| 5 | `dania` | bazowa baza dan (cena, koszt, kategoria, wege/wegan) |
| 6 | `alergeny` | slownik alergenow |
| 7 | `dania_alergeny` | **M:N** dania <-> alergeny |
| 8 | `truck_menu` | **M:N** food_trucki <-> dania (z opcjonalna cena lokalna) |
| 9 | `eventy` | dzienny wyjazd: truck + lokalizacja + okno czasowe |
| 10 | `event_pracownicy` | **M:N** eventy <-> pracownicy (+ godziny) |
| 11 | `sprzedaz` | rejestr transakcji na evencie |

### Relacje

- **M:N:** `dania_alergeny`, `truck_menu`, `event_pracownicy`
- **1:N:** `kategorie -> dania`, `food_trucki -> eventy`,
  `lokalizacje -> eventy`, `eventy -> sprzedaz`, `dania -> sprzedaz`

### Uzyte ograniczenia

| Typ | Przyklady |
|-----|-----------|
| `PRIMARY KEY` | w kazdej tabeli (auto_increment lub klucz zlozony w M:N) |
| `FOREIGN KEY` | wszystkie relacje, z `ON UPDATE CASCADE` i przemyslanym `ON DELETE` |
| `NOT NULL` | wszystkie kolumny biznesowe |
| `UNIQUE` | `nr_rejestracyjny`, `pesel`, `nazwa` dania, `nazwa+miasto` lokalizacji, `nazwa` kategorii/alergenu, `(truck_id, data_eventu, godzina_start)` |
| `CHECK` | `cena > 0`, `cena > koszt_skladnikow`, `godzina_koniec > godzina_start`, `ilosc > 0`, `wegan => wegetarianskie`, `pojemnosc > 0`, `rok BETWEEN 1990 AND 2030`, `stawka > 0`, `godziny BETWEEN 0 AND 24` |
| `DEFAULT` | `aktywny=TRUE`, `data_zatrudnienia=CURRENT_DATE`, `pojemnosc=100`, `status='planowany'`, `godziny=8`, `ilosc=1`, `data_godzina=CURRENT_TIMESTAMP`, wege/wegan domyslnie `FALSE` |

---

## 3. Uzasadnienie 3NF

**1NF** - wszystkie atrybuty atomowe; wielokrotnosci wydzielone do osobnych tabel
(alergeny dania, menu trucka, obsada eventu nie sa pchane do jednego pola CSV).

**2NF** - wszystkie tabele z kluczem prostym automatycznie spelniaja 2NF.
W tabelach z kluczem zlozonym (`dania_alergeny`, `truck_menu`,
`event_pracownicy`) atrybuty nie-kluczowe zaleza od **calego** klucza:
`cena_lokalna` zalezy od pary (truck, danie), `godziny_przepracowane`
od pary (event, pracownik).

**3NF** - brak zaleznosci przechodnich:

- Kategoria dania trzymana jest jako `kategoria_id` (FK), nie jako
  zdublowana nazwa - zapobiega anomaliom przy zmianie nazwy kategorii.
- Lokalizacja w `eventy` to FK; miasto i adres nie sa duplikowane przy kazdym
  evencie.
- Pracownik (z PESELem, stawka) trzymany raz w `pracownicy`; w
  `event_pracownicy` jest tylko `pracownik_id` + godziny.
- Cena bazowa dania trzymana w `dania`; w `truck_menu` opcjonalna
  `cena_lokalna` dotyczy wylacznie odchylki dla konkretnego trucka.
- W `sprzedaz` zapisujemy `cena_jednostkowa` z chwili transakcji
  (cena moze sie pozniej zmienic) - to **swiadome odstepstwo**, bo cena
  historyczna jest faktem, a nie zaleznoscia przechodnia od dania.

---

## 4. Diagram ERD

Plik: [erd.drawio](erd.drawio) - mozna otworzyc na <https://app.diagrams.net>
(File -> Open... wybrac erd.drawio) lub w lokalnej aplikacji draw.io.

Schemat relacji (skrot tekstowy):

```
kategorie 1---N dania
dania     M---N alergeny           (przez dania_alergeny)
food_trucki M-N dania              (przez truck_menu)
food_trucki 1-N eventy
lokalizacje 1-N eventy
eventy     M---N pracownicy        (przez event_pracownicy)
eventy     1---N sprzedaz
dania      1---N sprzedaz
```

---

## 5. Obiekty bazy

### Widok `v_raport_eventow`
Zwraca dla kazdego eventu: przychod, koszt skladnikow, koszt pracy
(godziny x stawka) i wyliczony **zysk netto**. Glowny raport biznesowy
- wystarczy `SELECT * FROM v_raport_eventow ORDER BY zysk_pln DESC`.

### Funkcja `f_marza_dania(danie_id) -> DECIMAL(5,2)`
Liczy procentowa marze dania: `(cena - koszt) / cena * 100`.
Uzywana przy analizie rentownosci pozycji menu.

### Procedura `p_zamknij_event(event_id)`
Zamyka event (status -> `zamkniety`) i zwraca jego podsumowanie z widoku
`v_raport_eventow`. Sygnalizuje blad gdy event nie istnieje albo jest juz
zamkniety.

### Trigger `trg_sprzedaz_check_menu`
Przed `INSERT` do `sprzedaz` sprawdza, czy danie znajduje sie w menu trucka
prowadzacego dany event. Gdy nie - rzuca `SIGNAL SQLSTATE '45000'`.
Gwarantuje, ze nie zapiszemy sprzedazy dania, ktorego truck fizycznie nie
oferuje.

### Transakcja (BEGIN / COMMIT)
W `zapytania.sql` na koncu: tworzymy nowy event i jednoczesnie przypisujemy
do niego pracownikow - oba kroki musza sie udac (atomicznie), inaczej
`ROLLBACK`.

---

## 6. Co oddaje

| Plik | Zawartosc |
|------|-----------|
| [schemat.sql](schemat.sql) | DDL - tabele, klucze, ograniczenia, indeksy |
| [dane.sql](dane.sql) | min. 10 rekordow w kazdej tabeli, realistyczne |
| [zapytania.sql](zapytania.sql) | 10 SELECT + widok + funkcja + procedura + trigger + transakcja |
| [erd.drawio](erd.drawio) | diagram ERD do otwarcia w draw.io |
| [README.md](README.md) | dokumentacja (ten plik) |

---

## 7. Jak uruchomic

```sql
-- W kliencie MySQL 8 (DataGrip / MySQL Workbench / mysql CLI):
SOURCE schemat.sql;
SOURCE dane.sql;
SOURCE zapytania.sql;
```

Wymagania: MySQL 8.0+ (z uwagi na obslugiwane CHECK constrainty i
`DEFAULT (CURRENT_DATE)`).
