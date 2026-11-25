-- =====================================================================
-- 05. Projekt: eszközleltár adatbázis, 2. lépés: az adatok (#21)
-- Előtte: letrehozas.sql. Újra lefuttatható: először kiüríti a táblát.
--
-- Forrás: docs/eszkozleltar.csv (név, csatlakozás, port, VLAN, címzés, IPv4).
-- A felhasználók a modellezett cég (kitalált) dolgozói.
--
-- FONTOS: a MAC-címek (0000.0000.xxxx) és a PC-k IPv6 címe HELYKITÖLTŐK.
-- A valós értékeket a Packet Tracerből kell átírni:
--   PC, laptop, SRV1: Desktop fül, Command Prompt, ipconfig /all
--     Physical Address = MAC-cím, IPv6 Address = a SLAAC-kal kapott cím
--   ellenőrzés a kapcsolón: show mac address-table
-- A Packet Tracer a MAC-címet 0001.C7A4.1C01 alakban írja, így kell beírni.
-- A PC-k IPv6 címének vége a MAC-címből készül (EUI-64), ezért a MAC
-- cseréjekor az IPv6 címet is cserélni kell.
-- =====================================================================
SET NAMES utf8mb4 COLLATE utf8mb4_hungarian_ci;
USE ikt05;

TRUNCATE TABLE eszkozok;

INSERT INTO eszkozok
  (nev, tipus, felhasznalo, vlan, cimzes, ipv4, ipv6, mac, csatlakozik, port, engedelyezett)
VALUES
  ('PC1',     'pc',      'Kovács Anna',    10,   'DHCP',     '192.168.10.10',  '2001:db8:acad:10:200:ff:fe00:1', '0000.0000.0001', 'S1', 'Fa0/1',       TRUE),
  ('PC2',     'pc',      'Nagy Péter',     20,   'DHCP',     '192.168.10.70',  '2001:db8:acad:20:200:ff:fe00:2', '0000.0000.0002', 'S1', 'Fa0/11',      TRUE),
  ('PC3',     'pc',      'Szabó Eszter',   10,   'DHCP',     '192.168.10.11',  '2001:db8:acad:10:200:ff:fe00:3', '0000.0000.0003', 'S2', 'Fa0/1',       TRUE),
  ('PC4',     'pc',      'Tóth Gábor',     20,   'DHCP',     '192.168.10.71',  '2001:db8:acad:20:200:ff:fe00:4', '0000.0000.0004', 'S2', 'Fa0/11',      TRUE),
  ('PC5',     'pc',      'Horváth Zsófia', 30,   'DHCP',     '192.168.10.100', '2001:db8:acad:30:200:ff:fe00:5', '0000.0000.0005', 'S3', 'Fa0/1',       TRUE),
  ('PC6',     'pc',      'Varga Bence',    30,   'DHCP',     '192.168.10.101', '2001:db8:acad:30:200:ff:fe00:6', '0000.0000.0006', 'S3', 'Fa0/2',       TRUE),
  ('SRV1',    'szerver', NULL,             NULL, 'statikus', '192.168.10.130', '2001:db8:acad:40::10',           '0000.0000.0007', 'R3', 'Gi0/0',       TRUE),
  ('LAPTOP1', 'laptop',  'Kiss Réka',      10,   'statikus', '192.168.10.51',  NULL,                             '0000.0000.0051', 'S1', 'Fa0/2 (hub)', TRUE),
  ('LAPTOP2', 'laptop',  NULL,             10,   'statikus', '192.168.10.52',  NULL,                             '0000.0000.0052', 'S1', 'Fa0/2 (hub)', FALSE),
  ('LAPTOP3', 'laptop',  NULL,             10,   'statikus', '192.168.10.53',  NULL,                             '0000.0000.0053', 'S1', 'Fa0/2 (hub)', FALSE);

-- Ellenőrzés: 10 sor
SELECT COUNT(*) AS sorok_szama FROM eszkozok;
SELECT * FROM eszkozok ORDER BY id;
