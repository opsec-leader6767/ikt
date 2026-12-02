# Adatbázis: lekérdezések és módosítások (05. Projekt, #22)

A [lekerdezesek.sql](lekerdezesek.sql) utasításai az `eszkozok` táblán (szerkezete: [tablaterv.md](tablaterv.md)). Előtte a `letrehozas.sql`-t és az `adatok.sql`-t kell lefuttatni, vagy megnyitni a kész `ikt05.db`-t. A lenti eredmények a jelenlegi `adatok.sql`-lel, SQLite-ban lefuttatva készültek. A valós MAC-címek beírása után csak a `mac` oszlop értékei változnak.

**Futtatás DB Browser for SQLite-ban:** **Execute SQL** fül, **Open SQL file**: `lekerdezesek.sql`. Jelöld ki egérrel az egyik utasítást, és nyomj **F5**-öt: csak a kijelölt rész fut le, alul megjelenik az eredménye. Kijelölés nélkül az összes utasítás lefut, de csak az utolsó eredménye látszik.

## A sértő MAC-cím

A `0000.0000.0052` három helyen szerepel a fájlban: a 3. és a 9. utasításban és a legutolsó ellenőrzésben. Mindhárom helyre a #19 portbiztonsági bemutatóban felírt **Last Source Address** kerül, vagyis a sértő laptop MAC-címe. A `show port-security interface fa0/2` így írja ki: `0001.C7A4.1C01:10`. A végén a `:10` a VLAN száma, ez nem kell. A cseréhez a legegyszerűbb a Jegyzettömb **Csere** funkciója (**Ctrl+H**, **Az összes cseréje**).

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
WHERE mac = '0000.0000.0052';
```

Mivel a `mac` oszlop egyedi, legfeljebb egy sort ad. A `COLLATE NOCASE` miatt a kis- és nagybetű nem számít (`0001.c7a4.1c01` = `0001.C7A4.1C01`).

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
WHERE engedelyezett = 0;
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

A `192.168.10.72` a VLAN 20 DHCP-készletének következő szabad címe: a .65-.69 ki van zárva, a .70 és a .71 foglalt (PC2, PC4). Az `id` oszlopot nem kell megadni, az SQLite magától számozza, az `engedelyezett` az alapértékét (1) kapja. Ellenőrzés:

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
WHERE mac = '0000.0000.0052';
```

Ellenőrzés: a sértő MAC-címre már nincs találat, és 10 sor maradt (10 + PC7 - a törölt laptop).

| serto_mac_talalat | sorok_szama |
|---|---|
| 0 | 10 |

## Megjegyzések

- **Visszaállítás:** DB Browserben a módosítások a **Write Changes**-ig ideiglenesek, a **Revert Changes** visszavonja őket. Ha már mentetted őket, az `adatok.sql` újbóli futtatása visszaállítja az eredeti 10 sort.
- **Képernyőképek (#22):** minden lekérdezés eredményéről a `docs/kepek/` mappába, például `sql-1-vlan-szerint.png` ... `sql-9-delete.png` néven.
