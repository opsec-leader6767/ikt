# Adatbázis: táblaterv (05. Projekt, #21)

Egytáblás adatbázis a hálózat végpontjairól és felhasználóiról: melyik eszköz kié, melyik VLAN-ban van, milyen címet kapott, mi a MAC-címe, és melyik kapcsolóportra csatlakozik. A portbiztonsági bemutató (#19) sértő laptopja a MAC-címe alapján ebből a táblából azonosítható (#22).

## Adatbázis-kezelő és fájlok

- **Adatbázis-kezelő:** SQLite, a megnyitáshoz és a futtatáshoz **DB Browser for SQLite** (minden iskolai gépen megvan).
- **Adatbázisfájl:** `ikt05.db` (egyetlen fájl, nincs szerver, nem kell telepíteni semmit).
- **Tábla:** `eszkozok`

| Fájl | Mit csinál | Issue |
|---|---|---|
| `ikt05.db` | a kész adatbázis: a `letrehozas.sql` és az `adatok.sql` lefuttatásával készült | #21 |
| `letrehozas.sql` | létrehozza az `eszkozok` táblát (újrafuttatható: a régi táblát törli) | #21 |
| `adatok.sql` | feltölti a táblát a 10 végponttal (újrafuttatható: előbb kiüríti a táblát) | #21 |
| `lekerdezesek.sql` | lekérdezések és módosítások, magyarázat: [lekerdezesek.md](lekerdezesek.md) | #22 |

## Futtatás DB Browser for SQLite-ban

**A kész adatbázis megnyitása:** **Open Database** (Adatbázis megnyitása), `ikt05.db`, majd a **Browse Data** (Adatok böngészése) fülön az `eszkozok` tábla.

**Az adatbázis elkészítése a scriptekből:**

1. **New Database** (Új adatbázis), mentés `ikt05.db` néven. A felugró táblaszerkesztő ablakot zárd be (**Cancel**), a táblát a script hozza létre.
2. **Execute SQL** (SQL végrehajtása) fül, **Open SQL file** (mappa ikon), `letrehozas.sql`, majd futtatás: **F5** (vagy **Ctrl+Return**, vagy a lejátszás gomb).
3. Ugyanígy az `adatok.sql`.
4. **Write Changes** (Változások írása, **Ctrl+S**): enélkül a változások nem kerülnek a fájlba.
5. A `lekerdezesek.sql`-t is így lehet megnyitni. Ha nincs semmi kijelölve, az **F5** az összes utasítást lefuttatja, és csak az utolsó eredményét mutatja; ha egy utasítást kijelölsz, az **F5** csak azt futtatja.

A módosítások (INSERT, UPDATE, DELETE) a **Write Changes**-ig csak ideiglenesek: a **Revert Changes** (Változások elvetése) visszavonja őket.

Parancssorból ugyanez: `sqlite3 ikt05.db ".read letrehozas.sql" ".read adatok.sql"`

## Az `eszkozok` tábla

| Oszlop | Típus | Lehet üres? | Kulcs, megszorítás | Leírás | Példa |
|---|---|---|---|---|---|
| `id` | INTEGER | nem | elsődleges kulcs (PRIMARY KEY) | azonosító, az SQLite magától számozza | 1 |
| `nev` | VARCHAR(20) | nem | egyedi (`uq_eszkozok_nev`) | az eszköz neve, a Packet Tracer Display Name-je | PC1 |
| `tipus` | VARCHAR(10) | nem | csak `pc`, `szerver` vagy `laptop` (`ck_eszkozok_tipus`) | az eszköz típusa | pc |
| `felhasznalo` | VARCHAR(60) | igen | | a felhasználó neve; a szervernél és az illetéktelen laptopoknál üres | Kovács Anna |
| `vlan` | INTEGER | igen | 1 és 4094 között (`ck_eszkozok_vlan`) | a VLAN száma; SRV1 a szerver LAN-ban van, ott nincs VLAN | 10 |
| `cimzes` | VARCHAR(8) | nem | csak `DHCP` vagy `statikus` (`ck_eszkozok_cimzes`) | a címzés módja | DHCP |
| `ipv4` | VARCHAR(15) | nem | egyedi (`uq_eszkozok_ipv4`) | IPv4 cím pontozott alakban (legfeljebb 15 karakter) | 192.168.10.10 |
| `ipv6` | VARCHAR(39) | igen | | IPv6 cím; a teljesen kiírt alak is elfér (8 × 4 jegy + 7 kettőspont = 39) | 2001:db8:acad:10:200:ff:fe00:1 |
| `mac` | CHAR(14), COLLATE NOCASE | nem | egyedi (`uq_eszkozok_mac`); pontosan 14 karakter, `xxxx.xxxx.xxxx` alakban hexadecimális jegyekkel (`ck_eszkozok_mac`) | MAC-cím a Cisco és a Packet Tracer alakjában | 0001.C7A4.1C01 |
| `csatlakozik` | VARCHAR(10) | igen | | melyik hálózati eszközre csatlakozik | S1 |
| `port` | VARCHAR(20) | igen | | annak az eszköznek a portja | Fa0/1 |
| `engedelyezett` | INTEGER | nem | csak 0 vagy 1 (`ck_eszkozok_engedelyezett`), alapérték: 1 | engedélyezett eszköz-e a portbiztonság szerint (1 = igen, 0 = nem) | 1 |

### Miért így?

- **Elsődleges kulcs:** a mesterséges `id`. A név is egyedi, de egy eszköz átnevezhető, az `id` viszont soha nem változik. Az SQLite-ban az `INTEGER PRIMARY KEY` oszlop magától kap értéket: beszúráskor nem kell megadni.
- **Egyedi oszlopok:** két eszköznek nem lehet ugyanaz a neve, IPv4 címe vagy MAC-címe. A MAC-cím egyedisége miatt ad a MAC szerinti keresés pontosan egy eszközt.
- **COLLATE NOCASE a MAC-címen:** a kis- és nagybetű nem számít, így a `0001.c7a4.1c01` ugyanaz, mint a `0001.C7A4.1C01`: a keresés így is megtalálja, és ugyanaz a cím kétszer sem kerülhet be.
- **Szöveges címek:** az IP- és a MAC-címek szövegként vannak tárolva, mert így olvashatók és a Packet Tracerből változtatás nélkül bemásolhatók.
- **A hosszak:** az SQLite a `VARCHAR(n)` hosszát nem ellenőrzi, ott csak leírás. A MAC-címnél ezért külön szabály (CHECK) ellenőrzi, hogy pontosan 14 karakter és jó alakú legyen.
- **Logikai érték:** az SQLite-ban nincs külön logikai típus, ezért az `engedelyezett` egész szám, amely csak 0 vagy 1 lehet.
- **Üres (NULL) értékek:** csak ott, ahol az adat valóban nem létezik: a szervernek nincs VLAN-ja és felhasználója, a laptopoknak nincs IPv6 címe, az illetéktelen laptopok gazdája ismeretlen.
- **CHECK megszorítások:** az adatbázis-kezelő nem enged hibás adatot a táblába. Kipróbálva: a `00:11:22:33:44:55` alakú, a végén `:10`-et tartalmazó vagy kötőjeles MAC-cím, a `nyomtato` típus, az 5000-es VLAN, a 2-es `engedelyezett` érték, egy már meglévő MAC-cím (kisbetűvel is) vagy név beszúrása hibával leáll.

## Az adatok (`adatok.sql`)

A sorok forrása a [docs/eszkozleltar.csv](../docs/eszkozleltar.csv): a 7 végpont (PC1-PC6, SRV1) és a #19 bemutató 3 laptopja. A felhasználók a modellezett cég kitalált dolgozói.

| nev | tipus | felhasznalo | vlan | cimzes | ipv4 | csatlakozik, port | engedelyezett |
|---|---|---|---|---|---|---|---|
| PC1 | pc | Kovács Anna | 10 | DHCP | 192.168.10.10 | S1 Fa0/1 | 1 |
| PC2 | pc | Nagy Péter | 20 | DHCP | 192.168.10.70 | S1 Fa0/11 | 1 |
| PC3 | pc | Szabó Eszter | 10 | DHCP | 192.168.10.11 | S2 Fa0/1 | 1 |
| PC4 | pc | Tóth Gábor | 20 | DHCP | 192.168.10.71 | S2 Fa0/11 | 1 |
| PC5 | pc | Horváth Zsófia | 30 | DHCP | 192.168.10.100 | S3 Fa0/1 | 1 |
| PC6 | pc | Varga Bence | 30 | DHCP | 192.168.10.101 | S3 Fa0/2 | 1 |
| SRV1 | szerver | | | statikus | 192.168.10.130 | R3 Gi0/0 | 1 |
| LAPTOP1 | laptop | Kiss Réka | 10 | statikus | 192.168.10.51 | S1 Fa0/2 (hub) | 1 |
| LAPTOP2 | laptop | | 10 | statikus | 192.168.10.52 | S1 Fa0/2 (hub) | 0 |
| LAPTOP3 | laptop | | 10 | statikus | 192.168.10.53 | S1 Fa0/2 (hub) | 0 |

### A MAC-címek és az IPv6 címek kitöltése

Az `adatok.sql` MAC-címei (`0000.0000.0001` és társai) és a PC-k IPv6 címei **helykitöltők**. A #21 akkor kész, ha a valós, Packet Tracerből kiolvasott értékek kerültek a helyükre:

1. PC-n, laptopon és SRV1-en: **Desktop** fül, **Command Prompt**, `ipconfig /all`. A **Physical Address** a MAC-cím (pl. `0001.C7A4.1C01`), az **IPv6 Address** a SLAAC-kal kapott cím.
2. Ellenőrzés a kapcsolón: `show mac address-table` (a MAC-cím és a port egyezzen).
3. Az `adatok.sql` megfelelő sorában a helykitöltőt kicserélni, majd a `letrehozas.sql`-t és az `adatok.sql`-t újra lefuttatni az `ikt05.db`-n, és **Write Changes**.

A PC-k IPv6 címének vége a MAC-címből készül (EUI-64), ezért a MAC cseréjekor az IPv6 címet is cserélni kell. Példa: a `0001.C7A4.1C01` MAC-címből a középre illesztett `FFFE` és az első bájt 7. bitjének megfordítása (`00` helyett `02`) után `0201:C7FF:FEA4:1C01` lesz, így a VLAN 10-ben a cím `2001:db8:acad:10:201:c7ff:fea4:1c01`.

A `lekerdezesek.sql`-ben a sértő MAC-cím (`0000.0000.0052`) három helyen szerepel: mindhárom helyre a #19-ben felírt Last Source Address kerül.
