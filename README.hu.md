![SQL Animator – a Ragyogás színes ASCII-változata egy monitoron](docs/sql-animator-monitor.jpg)

[![Tests](https://github.com/lszel/sql-animator/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/lszel/sql-animator/actions/workflows/test.yml)
[![MariaDB 11.4](https://img.shields.io/badge/MariaDB-11.4-003545)](compose.yaml)
[![Docker Compose](https://img.shields.io/badge/Docker-Compose-1769e0)](compose.yaml)
[![License MIT](https://img.shields.io/badge/License-MIT-f2c94c)](LICENSE)
[![Made with SQL](https://img.shields.io/badge/Made_with-SQL-7446b8)](sql/)
![Display Terminal](https://img.shields.io/badge/Display-Terminal-008080.svg)
![Animation Color ASCII](https://img.shields.io/badge/Animation-Color%20ASCII-orange.svg)

[English](README.md) · [Működés](#működés) · [Források](NOTICE.md)

– **Mire nem lehet használni az SQL-t?**<br>
– Filmlejátszásra például.<br>
– Fogd meg a söröm! 🍺

```sql
CALL play_shining();
```

Teljes egészében SQL-ben írt, terminálban futó ASCII-filmlejátszó és valós idejű animációs motor.

| Star Wars | Ragyogás |
|:---:|:---:|
| <img src="docs/terminal.gif" alt="Star Wars terminálelőnézet" width="420"> | <img src="docs/shining.gif" alt="Ragyogás – színes ASCII" width="420"> |
| **Tűz** | **Plazma** |
| <img src="docs/fire.gif" alt="SQL-ben számolt tűz" width="420"> | <img src="docs/plasma.gif" alt="SQL-ben számolt plazma" width="420"> |

## Indítás

Docker Compose v2 és ANSI-színeket támogató UTF-8-as terminál szükséges. Windowson a Docker Desktopot Linux-konténerekkel használd. A képkockákat és az időzítést a projekt tartalmazza. A lejátszáshoz nincs szükség Pythonra, FFmpegre vagy külön importra.

```sh
git clone https://github.com/lszel/sql-animator.git
cd sql-animator
docker compose up -d --wait
docker compose exec db sh /client.sh -Nsrq --unbuffered
```

A MariaDB parancssorában próbáld ki a `CALL fire_for(5);` parancsot. A **Ctrl+C** megszakítja a lejátszást, az `exit` kilép a kliensből.

**Linux és macOS** – Klónozás után a projekt mappájából indítsd el az egyik animációt. A `play.sh` elindítja a MariaDB-t, majd az aktuális terminálban játszik. A tűz és a plazma alapból 120 másodpercig fut. Második paraméterként 1 és 9999 közötti egész másodpercet adhatsz meg. A `Ctrl+C` megszakítja a lejátszást.

```sh
./play.sh fire
./play.sh plasma 12
./play.sh starwars
./play.sh shining
```

**Windowson** klónozás után rögtön kattinthatsz a kívánt indítóra. A szkript elindítja a Compose-szolgáltatást, megvárja a MariaDB-t és a képhez méretezi az ablakot. A [terminal.cmd](terminal.cmd) interaktív SQL-konzolt nyit.

| Indító | SQL-parancs | Időtartam | Oszlop × sor |
|---|---|---:|---:|
| [starwars.cmd](starwars.cmd) | `CALL play_starwars();` | 17 perc 45 mp | 69 × 14 |
| [shining.cmd](shining.cmd) | `CALL play_shining();` | 43 mp | 161 × 46 |
| [fire.cmd](fire.cmd) | `CALL fire_for(120);` | 2 perc | 77 × 17 |
| [plasma.cmd](plasma.cmd) | `CALL plasma_for(120);` | 2 perc | 77 × 17 |

## Működés

A tárolt eljárás minden képkockát külön eredményhalmazként küld el. A MariaDB-kliens azonnal kiírja a szöveget, a terminál végrehajtja a benne lévő ANSI vezérlőparancsokat. Ha a karakterek táblázatban jelennek meg, használd a fenti kliensparancsot. Ha a képsorok megtörnek, növeld az ablakot vagy csökkentsd a betűméretet.

```sql
-- Képernyőtörlés, kurzor a bal felső sarokba, majd egy képkocka.
SELECT CONCAT(CHAR(27), '[2J', CHAR(27), '[H', frame_text)
FROM frames WHERE frame_id = 100;
```

- A [Star Wars](sql/playback.sql) 3411 képkockájának időzítése 1/15 másodperces egységekben van megadva. Az eljárás a vetítés kezdetétől számolja, mikor jön a következő kép. A feldolgozással eltelt időt levonja a várakozásból.
- A [Ragyogás](sql/clips.sql) 43 másodperces, néma részlete 430 színes ASCII-képkockából áll. Egy kép 100 ezredmásodpercig látható.
- A [tűz](sql/fire.sql) egy 76 × 32 cellás rácson terjed felfelé. A hő oldalra sodródik és fokozatosan csökken. A ▀ jel előtér- és háttérszínével két cella fér el egy karakterhelyen.
- A [plazma](sql/plasma.sql) két haladó hullám és egy mozgó középpontú körhullám összege. Egy ciklus 12 másodpercig tart. Mindkét effektus célsebessége 15 képkocka másodpercenként. A `CALL fire();` és a `CALL plasma();` 30 másodpercig fut.

Egyetlen lekérdezéssel is indíthatsz filmet. A `SELECT screen FROM starwars;` nézet soronként 32 KiB kitöltést küld a pufferelés miatt. A tárolt eljárás kevesebb adatot továbbít.

## Adattárolás és tesztelés

- A MariaDB 11.4 a `127.0.0.1:3312` címen érhető el. Az adatbázis és a felhasználó neve `animator`. Az indítók kezelik az automatikusan generált jelszót. Saját portot és jelszót a helyi `.env` fájlban adhatsz meg az első indítás előtt a `DB_PORT` és a `DB_PASSWORD` változókkal. A kötet használata alatt őrizd meg a jelszót.
- A [Compose](compose.yaml) üres köteten automatikusan betölti a [tömörített SQL-fájlt](data/films.sql.gz) és telepíti az eljárásokat. Meglévő köteten az adatok és az eljárások változatlanok maradnak. **A `docker compose down` megtartja a kötetet. A `-v` kapcsolóval a helyi adatbázis módosításai törlődnek.**
- A `python3 tests/smoke.py` Docker és Python 3 segítségével külön tesztkörnyezetben ellenőrzi a négy animációt, a SELECT-es lejátszást és az adatok megmaradását. A végén törli a saját tesztkötetét.

## Gyakori kérdések

**Miért?** Mert lehetett.

**A Doom is elfut rajta?** Ne adjatok ötleteket.

**Éles környezetben is használható?** Attól függ, mi megy műsoron.

**Lehetne gyorsítani a lekérdezéseken?** Lehetne. Csak akkor hamarabb vége lenne a filmnek.

## Saját animáció

A [közreműködési útmutatóban](CONTRIBUTING.hu.md) egy mozgó pont példáján követheted végig az első tárolt eljárástól az automatikus tesztig vezető lépéseket.

## Ismert hibák

- Nincs hang.
- Nincs külön feliratsáv.
- Nincs hardveres gyorsítás.
- Az adatbázis-adminisztrátorok egy része már az első három pontig sem jut el.

## Licenc

A saját programkódra az [MIT-licenc](LICENSE) vonatkozik. A filmadatokra és az előnézetekre nem terjed ki. [Források és terjesztési feltételek](NOTICE.md).
