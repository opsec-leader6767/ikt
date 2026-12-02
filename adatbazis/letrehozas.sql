-- =====================================================================
-- 05. Projekt: eszközleltár adatbázis, 1. lépés: a tábla létrehozása (#21)
-- Adatbázis-kezelő: SQLite (DB Browser for SQLite), adatbázisfájl: ikt05.db
-- Sorrend: letrehozas.sql, adatok.sql, lekerdezesek.sql
-- Újra lefuttatható: a régi táblát törli, és elölről létrehozza.
-- SQLite-ban a VARCHAR(n) hossza csak leírás, az SQLite nem ellenőrzi;
-- a MAC-cím hosszát és alakját a ck_eszkozok_mac szabály ellenőrzi.
-- =====================================================================

DROP TABLE IF EXISTS eszkozok;

CREATE TABLE eszkozok (
  id            INTEGER     PRIMARY KEY,           -- azonosító, magától számozódik
  nev           VARCHAR(20) NOT NULL,              -- eszköz neve (Display Name), pl. PC1
  tipus         VARCHAR(10) NOT NULL,              -- pc, szerver vagy laptop
  felhasznalo   VARCHAR(60),                       -- a felhasználó neve, ha van
  vlan          INTEGER,                           -- VLAN száma, a szerver LAN-nál üres
  cimzes        VARCHAR(8)  NOT NULL,              -- DHCP vagy statikus
  ipv4          VARCHAR(15) NOT NULL,              -- IPv4 cím, pl. 192.168.10.10
  ipv6          VARCHAR(39),                       -- IPv6 cím (SLAAC vagy statikus)
  mac           CHAR(14)    NOT NULL COLLATE NOCASE, -- MAC-cím Cisco alakban: 0001.C7A4.1C01
  csatlakozik   VARCHAR(10),                       -- melyik eszközre csatlakozik, pl. S1
  port          VARCHAR(20),                       -- annak az eszköznek a portja, pl. Fa0/1
  engedelyezett INTEGER     NOT NULL DEFAULT 1,    -- engedélyezett eszköz-e: 1 = igen, 0 = nem
  CONSTRAINT uq_eszkozok_nev    UNIQUE (nev),
  CONSTRAINT uq_eszkozok_ipv4   UNIQUE (ipv4),
  CONSTRAINT uq_eszkozok_mac    UNIQUE (mac),
  CONSTRAINT ck_eszkozok_tipus  CHECK (tipus IN ('pc', 'szerver', 'laptop')),
  CONSTRAINT ck_eszkozok_vlan   CHECK (vlan BETWEEN 1 AND 4094),
  CONSTRAINT ck_eszkozok_cimzes CHECK (cimzes IN ('DHCP', 'statikus')),
  CONSTRAINT ck_eszkozok_engedelyezett CHECK (engedelyezett IN (0, 1)),
  CONSTRAINT ck_eszkozok_mac    CHECK (length(mac) = 14 AND mac GLOB
    '[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f].[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f].[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]')
);

-- Ellenőrzés: a tábla oszlopai
PRAGMA table_info(eszkozok);
