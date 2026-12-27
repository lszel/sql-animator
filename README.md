# SQL Animator

ASCII-filmek és színes effektek MariaDB-ből, Windows-konzolban.

| Star Wars | Ragyogás |
|:---:|:---:|
| <img src="docs/terminal.gif" alt="Star Wars" width="420"> | <img src="docs/shining.gif" alt="Ragyogás – színes ASCII" width="420"> |
| **Tűz** | **Plazma** |
| <img src="docs/fire.gif" alt="Tűz" width="420"> | <img src="docs/plasma.gif" alt="Plazma" width="420"> |

## Indítás egy paranccsal

A klónozott projekt gyökerében futtasd az alábbi parancsot. Windows alatt Docker Desktop szükséges Linux-konténerekkel.

```powershell
docker compose up -d --wait
```

Első indításkor a MariaDB üres adatköteten automatikusan betölti a [tömörített SQL-fájlból](data/films.sql.gz) a Star Wars 3411 és a Ragyogás 430 képkockáját az időzítéssel együtt. Telepíti a lejátszókat, a tüzet és a plazmát is. Ehhez nincs szükség Pythonra, FFmpegre, külön videófájlra vagy kézi importra.

Az indítók megvárják, amíg az adatbázis készen áll. Windows alatt futó Docker Desktop mellett közvetlenül is kattinthatsz a kívánt CMD-fájlra. Az indító szükség esetén elindítja a Compose-szolgáltatást. Mindegyik külön ablakot nyit és a képhez igazítja a betűméretet. A Ctrl+C megszakítja a lejátszást.

| Indító | SQL-parancs | Időtartam |
|---|---|---|
| [starwars.cmd](starwars.cmd) | `CALL play_starwars();` | 17 perc 45 mp |
| [shining.cmd](shining.cmd) | `CALL play_shining();` | 43 mp |
| [fire.cmd](fire.cmd) | `CALL fire_for(120);` | 2 perc |
| [plasma.cmd](plasma.cmd) | `CALL plasma_for(120);` | 2 perc |

Az SQL-parancsokat a [terminal.cmd](terminal.cmd) konzoljában adhatod ki.

## Adattárolás és kapcsolat

A `docker compose down` megőrzi az adatokat. Meglévő kötetnél az indítás kihagyja az importot, így a helyi változtatások megmaradnak. A `docker compose down -v` törli a kötetet és a helyi módosításokat.

A MariaDB alapértelmezésben a 127.0.0.1:3312 címen érhető el. Az adatbázis és a felhasználó neve `animator`. A jelszó automatikusan létrejön és a köteten marad. Ha saját jelszót használsz, az első indítás előtt állítsd be a `DB_PASSWORD` értékét a helyi .env fájlban, majd őrizd meg a fájlt. A portot a `DB_PORT` változóval módosíthatod.

Interaktív SQL-konzol Windows nélkül is indítható.

```sh
docker compose exec db sh /client.sh -Nsrq --unbuffered
```

## Lejátszás és időzítés

A Star Wars 3411 képkockája a `frames` táblában van. A kezdőidő és az időtartam egysége 1/15 másodperc. A `SELECT screen FROM starwars;` szintén lejátszható, de a kliens pufferelése miatt képkockánként 32 KiB kitöltést küld.

A tüzet és a plazmát a MariaDB élőben számolja ki. A `CALL fire();` és a `CALL plasma();` 30 másodpercig fut. A `fire_for` és a `plasma_for` paramétere az időtartam másodpercben.

## Források

A [Star Wars Asciimation](https://www.asciimation.co.nz/) Simon Jansen munkája. A képkockák a [mgracanin/ASCIIStarWars](https://github.com/mgracanin/ASCIIStarWars) projektből származnak. A [data](data/) mappa csak a tömörített SQL-adatokat tartalmazza.
