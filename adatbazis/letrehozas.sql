-- =====================================================================
-- 05. Projekt: eszközleltár adatbázis, 1. lépés: a tábla létrehozása (#21)
-- Adatbázis-kezelő: MySQL 8.0.16+ vagy MariaDB 10.3+ (pl. XAMPP + phpMyAdmin)
-- Sorrend: letrehozas.sql, adatok.sql, lekerdezesek.sql
-- Újra lefuttatható: a régi táblát törli, és elölről létrehozza.
-- =====================================================================
SET NAMES utf8mb4 COLLATE utf8mb4_hungarian_ci;

CREATE DATABASE IF NOT EXISTS ikt05
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_hungarian_ci;
USE ikt05;

DROP TABLE IF EXISTS eszkozok;

CREATE TABLE eszkozok (
  id            INT UNSIGNED      NOT NULL AUTO_INCREMENT COMMENT 'azonosító',
  nev           VARCHAR(20)       NOT NULL COMMENT 'eszköz neve (Display Name), pl. PC1',
  tipus         VARCHAR(10)       NOT NULL COMMENT 'pc, szerver vagy laptop',
  felhasznalo   VARCHAR(60)       NULL     COMMENT 'a felhasználó neve, ha van',
  vlan          SMALLINT UNSIGNED NULL     COMMENT 'VLAN száma, a szerver LAN-nál üres',
  cimzes        VARCHAR(8)        NOT NULL COMMENT 'DHCP vagy statikus',
  ipv4          VARCHAR(15)       NOT NULL COMMENT 'IPv4 cím, pl. 192.168.10.10',
  ipv6          VARCHAR(39)       NULL     COMMENT 'IPv6 cím (SLAAC vagy statikus)',
  mac           CHAR(14)          NOT NULL COMMENT 'MAC-cím Cisco alakban: 0001.C7A4.1C01',
  csatlakozik   VARCHAR(10)       NULL     COMMENT 'melyik eszközre csatlakozik, pl. S1',
  port          VARCHAR(20)       NULL     COMMENT 'a kapcsoló (router) portja, pl. Fa0/1',
  engedelyezett BOOLEAN           NOT NULL DEFAULT TRUE COMMENT 'engedélyezett eszköz-e',
  CONSTRAINT pk_eszkozok        PRIMARY KEY (id),
  CONSTRAINT uq_eszkozok_nev    UNIQUE (nev),
  CONSTRAINT uq_eszkozok_ipv4   UNIQUE (ipv4),
  CONSTRAINT uq_eszkozok_mac    UNIQUE (mac),
  CONSTRAINT ck_eszkozok_tipus  CHECK (tipus IN ('pc', 'szerver', 'laptop')),
  CONSTRAINT ck_eszkozok_vlan   CHECK (vlan BETWEEN 1 AND 4094),
  CONSTRAINT ck_eszkozok_cimzes CHECK (cimzes IN ('DHCP', 'statikus')),
  CONSTRAINT ck_eszkozok_mac    CHECK (mac REGEXP '^[0-9A-Fa-f]{4}[.][0-9A-Fa-f]{4}[.][0-9A-Fa-f]{4}$')
) ENGINE = InnoDB
  COMMENT = 'A 05. Projekt hálózatának végpontjai és felhasználói';

-- Ellenőrzés: a tábla szerkezete
DESCRIBE eszkozok;
