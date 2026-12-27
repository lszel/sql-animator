# Saját SQL-animáció készítése

[English](CONTRIBUTING.md) · [Vissza a projekthez](README.hu.md)

## Mozgass meg egy karaktert

Mentsd a példát az `sql/moving_dot.sql` fájlba. Minden SELECT egy képkockát küld. Az első két vezérlőkód a bal felső sarokba viszi a kurzort és törli a képernyőt. Az utolsó kettő ciánkékre színezi a csillagot, majd visszaállítja a terminál színét.

```sql
USE animator;
DELIMITER //
CREATE OR REPLACE PROCEDURE moving_dot()
SQL SECURITY INVOKER
BEGIN
    DECLARE x INT DEFAULT 0;
    animation: WHILE x < 40 DO
        SELECT CONCAT(CHAR(27), '[H', CHAR(27), '[2J',
                      SPACE(x), CHAR(27), '[96m*', CHAR(27), '[0m') AS screen;
        IF SLEEP(0.05) THEN
            LEAVE animation;
        END IF;
        SET x = x + 1;
    END WHILE;
END//
DELIMITER ;
```

A projekt gyökeréből futtasd ezeket a parancsokat POSIX-parancsértelmezőben. Windowson a [terminal.cmd](terminal.cmd) ablakába is bemásolhatod a fenti SQL-kódot. Utána írd be a `CALL moving_dot();` parancsot.

```sh
docker compose up -d --wait
docker compose exec -T db sh /client.sh < sql/moving_dot.sql
echo 'CALL moving_dot();' | docker compose exec -T db sh /client.sh -BNr --quick --unbuffered
```

A ciánkék csillag körülbelül két másodperc alatt 40 oszlopot halad jobbra. A példát a `DROP PROCEDURE IF EXISTS moving_dot;` SQL-paranccsal törölheted.

## Az animáció beépítése

1. A [compose.yaml](compose.yaml) fájlban a db szolgáltatás volumes listájához add hozzá az alábbi sort. A MariaDB csak üres köteten futtatja automatikusan. Meglévő köteten töltsd be kézzel a fenti módon.
   ```yaml
   - ./sql/moving_dot.sql:/docker-entrypoint-initdb.d/07-moving-dot.sql:ro
   ```
2. A [play.sh](play.sh) indítóban az alapértelmezett hibaág elé illeszd be a `dot) sql="CALL moving_dot();" ;;` ágat. Csak előre meghatározott SQL-parancsokat engedj futtatni.
3. Másold a [fire.cmd](fire.cmd) fájlt `dot.cmd` néven, és az utolsó argumentumát írd át `dot` értékre. A [window.ps1](scripts/window.ps1) ValidateSet listájába vedd fel a `'dot'` nevet, a switch blokkba pedig a `dot { 42, 10, 24, 'CALL moving_dot();' }` sort. A számok az oszlopok és sorok számát, valamint a betűmagasságot adják meg.
4. A [tests/smoke.py](tests/smoke.py) többi lejátszási próbája után írd be a `check('CALL moving_dot()', 40, b'\x1b[96m*')` sort. Futtasd a `python3 tests/smoke.py` parancsot. A teszt külön adatbázist használ, és a végén eltávolítja a saját kötetét.
5. Frissítsd az [angol](README.md) és a [magyar](README.hu.md) leírást. A pull requestben add meg az indítóparancsot, a szükséges ablakméretet és azt, hogyan tesztelted az animációt.

Hosszabb jelenetnél a [playback.sql](sql/playback.sql) példáját követve az indulástól számítsd a következő képkocka idejét. Állandó várakozásnál a képkockák előállításának ideje összeadódik.
