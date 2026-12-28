![SQL Animator — The Shining in color ASCII on a desktop monitor](docs/sql-animator-monitor.jpg)

[![Tests](https://github.com/lszel/sql-animator/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/lszel/sql-animator/actions/workflows/test.yml)
[![MariaDB 11.4](https://img.shields.io/badge/MariaDB-11.4-003545)](compose.yaml)
[![Docker Compose](https://img.shields.io/badge/Docker-Compose-1769e0)](compose.yaml)
[![License MIT](https://img.shields.io/badge/License-MIT-f2c94c)](LICENSE)
[![Made with SQL](https://img.shields.io/badge/Made_with-SQL-7446b8)](sql/)
![Display Terminal](https://img.shields.io/badge/Display-Terminal-008080.svg)
![Animation Color ASCII](https://img.shields.io/badge/Animation-Color%20ASCII-orange.svg)

[Magyarul](README.hu.md) · [How it works](#how-it-works) · [Media credits](NOTICE.md)

– **What can't you use SQL for?**<br>
– Playing movies, for one.<br>
– Hold my beer. 🍺

```sql
CALL play_shining();
```

A terminal-based ASCII movie player and real-time animation engine, written entirely in SQL.

| Star Wars | The Shining |
|:---:|:---:|
| <img src="docs/terminal.gif" alt="Star Wars in a simulated terminal" width="420"> | <img src="docs/shining.gif" alt="The Shining in color ASCII" width="420"> |
| **Fire** | **Plasma** |
| <img src="docs/fire.gif" alt="SQL-generated fire" width="420"> | <img src="docs/plasma.gif" alt="SQL-generated plasma" width="420"> |

## Quick start

You'll need Docker with Compose v2 and a UTF-8 terminal with ANSI color support. On Windows, use Docker Desktop in Linux container mode. The database includes the frames and timing data. No video decoder, Python or manual import is needed for playback.

```sh
git clone https://github.com/lszel/sql-animator.git
cd sql-animator
docker compose up -d --wait
docker compose exec db sh /client.sh -Nsrq --unbuffered
```

At the MariaDB prompt, try `CALL fire_for(5);`. Press **Ctrl+C** to interrupt playback and type `exit` to leave the client.

**Linux and macOS** — After cloning, run one of these commands from the project directory. The launcher starts MariaDB and plays in the current terminal. Fire and plasma default to 120 seconds. Set a duration of 1–9999 whole seconds with the optional second argument. Press `Ctrl+C` to stop.

```sh
./play.sh fire
./play.sh plasma 12
./play.sh starwars
./play.sh shining
```

**Windows shortcut** — After cloning, double-click any launcher below. It runs Compose, waits for MariaDB and sizes a separate console window. [terminal.cmd](terminal.cmd) opens the interactive SQL prompt.

| Launcher | SQL | Duration | Terminal size (columns × rows) |
|---|---|---:|---:|
| [starwars.cmd](starwars.cmd) | `CALL play_starwars();` | 17 min 45 s | 69 × 14 |
| [shining.cmd](shining.cmd) | `CALL play_shining();` | 43 s | 161 × 46 |
| [fire.cmd](fire.cmd) | `CALL fire_for(120);` | 2 min | 77 × 17 |
| [plasma.cmd](plasma.cmd) | `CALL plasma_for(120);` | 2 min | 77 × 17 |

## How it works

The MariaDB client streams text to the terminal. Each stored procedure sends one result set per frame. The terminal interprets the ANSI escape sequences in that text. If you see a table of escape codes, use the client command above. If the picture wraps, enlarge the window or reduce the font size.

```sql
-- Clear the screen, move the cursor home and display a single frame.
SELECT CONCAT(CHAR(27), '[2J', CHAR(27), '[H', frame_text)
FROM frames WHERE frame_id = 100;
```

- [Star Wars](sql/playback.sql) stores 3,411 frames with timing in 1/15-second ticks. Each frame has a deadline measured from the start of playback. The procedure sleeps only for the time left, so processing delays don't accumulate.
- [The Shining](sql/clips.sql) uses 430 color ASCII frames at 100 ms each. The 43-second excerpt is silent.
- [Fire](sql/fire.sql) updates a 76 × 32 heat map. Heat rises from the bottom row, drifts sideways and cools. Each ▀ character displays two cells using foreground and background colors.
- [Plasma](sql/plasma.sql) combines two traveling waves with a moving circular ripple. A full cycle takes 12 seconds. Both effects target 15 frames per second. `CALL fire();` and `CALL plasma();` run for 30 seconds.

Want to play a movie with just a query? Try `SELECT screen FROM starwars;`. The view adds 32 KiB of NUL padding per row to flush buffers. Use the procedure for lower bandwidth.

## Storage and testing

- MariaDB 11.4 listens on `127.0.0.1:3312`. The user and database are both `animator`. The launchers handle the generated password. Optionally set `DB_PORT` and `DB_PASSWORD` in a local `.env` before first startup. Keep that password for the lifetime of the volume.
- [Compose](compose.yaml) loads [the SQL archive](data/films.sql.gz) and installs the procedures on first startup with an empty volume. Existing volumes retain their data and routines. **`docker compose down` keeps the volume. Adding `-v` deletes all local database changes.**
- Run `python3 tests/smoke.py` with Docker and Python 3 to test the four animations, the SELECT view and persistence in an isolated Compose project. The test removes its own volume afterwards.

## FAQ

**Why?** Because I could.

**Can it run Doom?** Please don't give me ideas.

**Is it production-ready?** Depends on what you're producing.

**Can you optimize the queries?** Yes. Unfortunately, that would ruin the movie.

## Add an animation

[Write your first SQL animation](CONTRIBUTING.md) with a moving dot, then wire it into the launchers and the playback test.

## Known issues

- No sound.
- No separate subtitle track.
- No hardware acceleration.
- Your database administrator may have stopped reading at `CALL fire();`.

## License

[MIT](LICENSE) for the original software. Film data and previews are excluded. See [media credits and redistribution notes](NOTICE.md).
