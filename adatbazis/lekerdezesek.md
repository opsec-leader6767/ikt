# Adatbázis: lekérdezések és módosítások (05. Projekt, #22)

A [lekerdezesek.sql](lekerdezesek.sql) utasításai az `eszkozok` táblán (szerkezete: [tablaterv.md](tablaterv.md)). Előtte a `letrehozas.sql`-t és az `adatok.sql`-t kell lefuttatni. A lenti eredmények a jelenlegi `adatok.sql`-lel, MariaDB 10.11-en, lefuttatva készültek. A valós MAC-címek beírása után csak a `mac` oszlop értékei változnak.

## Előkészítés: a sértő MAC-cím

```sql
SET @serto_mac = '0000.0000.0052';
```

Ide kerül a #19 portbiztonsági bemutatóban felírt **Last Source Address**, vagyis a sértő laptop MAC-címe. A `show port-security interface fa0/2` így írja ki: `0001.C7A4.1C01:10`. A végén a `:10` a VLAN száma, ez nem kell. A 3. és a 9. utasítás ezt a változót használja.

A változó csak abban a kapcsolatban él, amelyikben beállították: phpMyAdmin SQL fülén a `SET` sort a lekérdezéssel együtt kell lefuttatni (egy mezőbe másolva), vagy a `@serto_mac` helyére közvetlenül a MAC-címet kell írni.

## Lekérdezések

### 1. Az összes eszköz VLAN szerint rendezve

```sql
SELECT nev, tipus, felhasznalo, vlan, cimzes, ipv4, mac
FROM eszkozok
ORDER BY vlan, nev;
```

Az `ORDER BY vlan, nev` először VLAN, azon belül név szerint rendez. Az üres (NULL) VLAN-ú SRV1 kerül előre.

| nev | tipus | felhasznalo | vlan | cimzes | ipv4 | mac |
|---|---|---|---|---|---|---|
| SRV1 | szerver | NULL | NULL | statikus | 192.168.10.130 | 0000.0000.0007 |
| LAPTOP1 | laptop | Kiss Réka | 10 | statikus | 192.168.10.51 | 0000.0000.0051 |
| LAPTOP2 | laptop | NULL | 10 | statikus | 192.168.10.52 | 0000.0000.0052 |
| LAPTOP3 | laptop | NULL | 10 | statikus | 192.168.10.53 | 0000.0000.0053 |
| PC1 | pc | Kovács Anna | 10 | DHCP | 192.168.10.10 | 0000.0000.0001 |
| PC3 | pc | Szabó Eszter | 10 | DHCP | 192.168.10.11 | 0000.0000.0003 |
| PC2 | pc | Nagy Péter | 20 | DHCP | 192.168.10.70 | 0000.0000.0002 |
| PC4 | pc | Tóth Gábor | 20 | DHCP | 192.168.10.71 | 0000.0000.0004 |
| PC5 | pc | Horváth Zsófia | 30 | DHCP | 192.168.10.100 | 0000.0000.0005 |
| PC6 | pc | Varga Bence | 30 | DHCP | 192.168.10.101 | 0000.0000.0006 |

### 2. Egy VLAN eszközei (VLAN 10, IRODA)

```sql
SELECT nev, tipus, felhasznalo, ipv4, csatlakozik, port
FROM eszkozok
WHERE vlan = 10
ORDER BY nev;
```

| nev | tipus | felhasznalo | ipv4 | csatlakozik | port |
|---|---|---|---|---|---|
| LAPTOP1 | laptop | Kiss Réka | 192.168.10.51 | S1 | Fa0/2 (hub) |
| LAPTOP2 | laptop | NULL | 192.168.10.52 | S1 | Fa0/2 (hub) |
| LAPTOP3 | laptop | NULL | 192.168.10.53 | S1 | Fa0/2 (hub) |
| PC1 | pc | Kovács Anna | 192.168.10.10 | S1 | Fa0/1 |
| PC3 | pc | Szabó Eszter | 192.168.10.11 | S2 | Fa0/1 |

### 3. Keresés MAC-cím alapján: kié a sértő MAC-cím?

```sql
SELECT nev, felhasznalo, ipv4, csatlakozik, port, engedelyezett
FROM eszkozok
WHERE mac = @serto_mac;
```

Mivel a `mac` oszlop egyedi, legfeljebb egy sort ad. A `utf8mb4_hungarian_ci` rendezés miatt a kis- és nagybetű nem számít (`0001.c7a4.1c01` = `0001.C7A4.1C01`).

| nev | felhasznalo | ipv4 | csatlakozik | port | engedelyezett |
|---|---|---|---|---|---|
| LAPTOP2 | NULL | 192.168.10.52 | S1 | Fa0/2 (hub) | 0 |

### 4. Eszközök száma VLAN-onként (GROUP BY)

```sql
SELECT vlan, COUNT(*) AS eszkozok_szama
FROM eszkozok
GROUP BY vlan
ORDER BY vlan;
```

A `GROUP BY vlan` VLAN-onként egy csoportba vonja a sorokat, a `COUNT(*)` megszámolja, hány sor van egy csoportban.

| vlan | eszkozok_szama |
|---|---|
| NULL | 1 |
| 10 | 5 |
| 20 | 2 |
| 30 | 2 |

### 5. Az illetéktelen eszközök

```sql
SELECT nev, ipv4, mac, csatlakozik, port
FROM eszkozok
WHERE engedelyezett = FALSE;
```

| nev | ipv4 | mac | csatlakozik | port |
|---|---|---|---|---|
| LAPTOP2 | 192.168.10.52 | 0000.0000.0052 | S1 | Fa0/2 (hub) |
| LAPTOP3 | 192.168.10.53 | 0000.0000.0053 | S1 | Fa0/2 (hub) |

### 6. Melyik kapcsolóra (routerre) hány végpont csatlakozik

```sql
SELECT csatlakozik, COUNT(*) AS vegpontok_szama
FROM eszkozok
GROUP BY csatlakozik
ORDER BY csatlakozik;
```

| csatlakozik | vegpontok_szama |
|---|---|
| R3 | 1 |
| S1 | 5 |
| S2 | 2 |
| S3 | 2 |

## Módosítások

### 7. INSERT: új munkaállomás a VLAN 20-ba

```sql
INSERT INTO eszkozok (nev, tipus, felhasznalo, vlan, cimzes, ipv4, ipv6, mac, csatlakozik, port)
VALUES ('PC7', 'pc', 'Fehér Dávid', 20, 'DHCP', '192.168.10.72', NULL, '0000.0000.0008', 'S2', 'Fa0/12');
```

A `192.168.10.72` a VLAN 20 DHCP-készletének következő szabad címe: a .65-.69 ki van zárva, a .70 és a .71 foglalt (PC2, PC4). Az `id` oszlopot nem kell megadni, az AUTO_INCREMENT osztja ki, az `engedelyezett` az alapértékét (TRUE) kapja. Ellenőrzés:

| nev | felhasznalo | vlan | ipv4 | csatlakozik | port |
|---|---|---|---|---|---|
| PC7 | Fehér Dávid | 20 | 192.168.10.72 | S2 | Fa0/12 |

### 8. UPDATE: az új gép átkerül az IRODA VLAN-ba

```sql
UPDATE eszkozok
SET vlan = 10, ipv4 = '192.168.10.12'
WHERE nev = 'PC7';
```

Más VLAN más alhálózat, ezért a cím is változik: a `192.168.10.12` a VLAN 10 készletének következő szabad címe (a .1-.9 és az .51-.53 kizárva, a .10 és a .11 foglalt). A `WHERE` nélkül az összes sor megváltozna. Ellenőrzés:

| nev | vlan | ipv4 |
|---|---|---|
| PC7 | 10 | 192.168.10.12 |

### 9. DELETE: a sértő laptop törlése

```sql
DELETE FROM eszkozok
WHERE mac = @serto_mac;
```

Ellenőrzés: a sértő MAC-címre már nincs találat, és 10 sor maradt (10 + PC7 - a törölt laptop).

| serto_mac_talalat |
|---|
| 0 |

| sorok_szama |
|---|
| 10 |

## Megjegyzések

- **Visszaállítás:** a módosítások után az eredeti 10 sor az `adatok.sql` újbóli futtatásával áll vissza.
- **MySQL Workbench, Safe Updates:** a Workbench alapból nem enged kulcs nélküli `WHERE`-rel UPDATE-et és DELETE-et (Error Code 1175). Itt mindkettő egyedi kulcsra szűr (`nev`, `mac`), ezért ez a beállítás mellett is lefut (kipróbálva).
- **Képernyőképek (#22):** minden lekérdezés eredményéről a `docs/kepek/` mappába, például `sql-1-vlan-szerint.png` ... `sql-9-delete.png` néven.
