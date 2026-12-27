# Add an SQL animation

[Magyarul](CONTRIBUTING.hu.md) · [Back to SQL Animator](README.md)

## Make one character move

Save this example as `sql/moving_dot.sql`. Each SELECT emits one frame. The first two escape sequences move the cursor home and clear the screen. The last two color the star cyan and reset the terminal color.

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

Run these commands from the repository root in a POSIX shell. On Windows you can also paste the SQL above into [terminal.cmd](terminal.cmd) and run `CALL moving_dot();`.

```sh
docker compose up -d --wait
docker compose exec -T db sh /client.sh < sql/moving_dot.sql
echo 'CALL moving_dot();' | docker compose exec -T db sh /client.sh -BNr --quick --unbuffered
```

You should see a cyan star travel 40 columns in about two seconds. To remove the example, run `DROP PROCEDURE IF EXISTS moving_dot;` in the SQL client.

## Include it in a fresh installation

1. Under the db service's volumes in [compose.yaml](compose.yaml), add the line below. MariaDB runs it only on an empty volume. Reapply the SQL manually on existing volumes.
   ```yaml
   - ./sql/moving_dot.sql:/docker-entrypoint-initdb.d/07-moving-dot.sql:ro
   ```
2. Add a fixed `dot) sql="CALL moving_dot();" ;;` case to [play.sh](play.sh) before the fallback. Never pass arbitrary command-line input to SQL.
3. For Windows, copy [fire.cmd](fire.cmd) to `dot.cmd`, change its final argument to `dot`, and add `'dot'` to the ValidateSet in [window.ps1](scripts/window.ps1). Add `dot { 42, 10, 24, 'CALL moving_dot();' }` to its switch. These numbers set columns, rows and font height.
4. Add `check('CALL moving_dot()', 40, b'\x1b[96m*')` after the other playback checks in [tests/smoke.py](tests/smoke.py). Run `python3 tests/smoke.py`. It uses a separate database and removes its own volume.
5. Update [the English README](README.md) and [the Hungarian README](README.hu.md). Include the command, minimum terminal dimensions and a short description of what you tested in your pull request.

For longer scenes, measure the elapsed time against a target frame deadline as in [playback.sql](sql/playback.sql). Fixed pauses add rendering time to every frame.
