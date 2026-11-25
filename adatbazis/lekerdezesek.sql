-- =====================================================================
-- 05. Projekt: eszközleltár adatbázis, 3. lépés: lekérdezések és
-- módosítások az eszkozok táblán (#22)
-- Előtte: letrehozas.sql és adatok.sql. Az utasítások sorban futnak.
-- A módosítások (7-9.) után az eredeti adatok az adatok.sql újbóli
-- futtatásával állnak vissza.
-- =====================================================================
SET NAMES utf8mb4 COLLATE utf8mb4_hungarian_ci;
USE ikt05;

-- A #19 portbiztonsági bemutatóban felírt Last Source Address: a sértő
-- laptop MAC-címe. A "show port-security interface fa0/2" így írja:
-- 0001.C7A4.1C01:10 (a végén a VLAN száma). Ide csak a MAC kell, a :10 nélkül.
-- A 3. és a 9. utasítás ezt használja, ezért velük együtt kell lefuttatni.
SET @serto_mac = '0000.0000.0052';

-- 1. Az összes eszköz VLAN, azon belül név szerint rendezve
--    (a VLAN nélküli SRV1 kerül előre).
SELECT nev, tipus, felhasznalo, vlan, cimzes, ipv4, mac
FROM eszkozok
ORDER BY vlan, nev;

-- 2. Egy VLAN eszközei: a VLAN 10 (IRODA).
SELECT nev, tipus, felhasznalo, ipv4, csatlakozik, port
FROM eszkozok
WHERE vlan = 10
ORDER BY nev;

-- 3. Keresés MAC-cím alapján: kié a portsértést okozó MAC-cím?
SELECT nev, felhasznalo, ipv4, csatlakozik, port, engedelyezett
FROM eszkozok
WHERE mac = @serto_mac;

-- 4. Eszközök száma VLAN-onként.
SELECT vlan, COUNT(*) AS eszkozok_szama
FROM eszkozok
GROUP BY vlan
ORDER BY vlan;

-- 5. Az illetéktelen (nem engedélyezett) eszközök.
SELECT nev, ipv4, mac, csatlakozik, port
FROM eszkozok
WHERE engedelyezett = FALSE;

-- 6. Melyik kapcsolóra (routerre) hány végpont csatlakozik.
SELECT csatlakozik, COUNT(*) AS vegpontok_szama
FROM eszkozok
GROUP BY csatlakozik
ORDER BY csatlakozik;

-- 7. INSERT: új munkaállomás (PC7) a VLAN 20-ba (FEJLESZTES), az S2 Fa0/12-re.
--    A 192.168.10.72 a VLAN 20 DHCP-készletének következő szabad címe
--    (a .65-.69 kizárva, a .70 és a .71 foglalt). Az IPv6 cím akkor lesz
--    meg, ha a gép csatlakozott, ezért most üres.
INSERT INTO eszkozok (nev, tipus, felhasznalo, vlan, cimzes, ipv4, ipv6, mac, csatlakozik, port)
VALUES ('PC7', 'pc', 'Fehér Dávid', 20, 'DHCP', '192.168.10.72', NULL, '0000.0000.0008', 'S2', 'Fa0/12');

SELECT nev, felhasznalo, vlan, ipv4, csatlakozik, port
FROM eszkozok
WHERE nev = 'PC7';

-- 8. UPDATE: PC7 átkerül az IRODA VLAN-ba (10), ezért új címet kap:
--    a 192.168.10.12 a VLAN 10 készletének következő szabad címe
--    (a .1-.9 és az .51-.53 kizárva, a .10 és a .11 foglalt).
UPDATE eszkozok
SET vlan = 10, ipv4 = '192.168.10.12'
WHERE nev = 'PC7';

SELECT nev, vlan, ipv4
FROM eszkozok
WHERE nev = 'PC7';

-- 9. DELETE: a sértő (illetéktelen) laptop törlése a MAC-címe alapján.
DELETE FROM eszkozok
WHERE mac = @serto_mac;

-- Ellenőrzés: a sértő MAC-cím már nincs a táblában (0), összesen 10 sor
-- maradt (10 + PC7 - a törölt laptop).
SELECT COUNT(*) AS serto_mac_talalat FROM eszkozok WHERE mac = @serto_mac;
SELECT COUNT(*) AS sorok_szama FROM eszkozok;
