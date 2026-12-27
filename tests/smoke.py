"""Run in a disposable Compose project, never against the developer's volume."""
import os
import subprocess
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECT = 'animator-test-' + uuid.uuid4().hex[:12]


def compose(*args, sql=None):
    cmd = ['docker', 'compose', '--env-file', os.devnull, '-f', 'compose.yaml',
           '-p', PROJECT, *args]
    return subprocess.run(cmd, cwd=ROOT, check=True, timeout=180,
                          env={**os.environ, 'DB_PORT': '0', 'DB_PASSWORD': ''},
                          input=sql, stdout=subprocess.PIPE if sql else None).stdout


def query(stmt):
    return compose('exec', '-T', 'db', 'sh', '/client.sh', '-BNr', '--quick',
                   '--unbuffered', sql=stmt.encode())


def verify_data():
    rows = query("SELECT COUNT(*), SUM(duration_ticks) FROM frames;"
                 "SELECT COUNT(*), SUM(delay_ms) FROM ascii_clips WHERE clip='shining';")
    if rows.splitlines() != [b'3411\t15974', b'430\t43000']:
        raise RuntimeError(f'Unexpected film data: {rows!r}')


def check(statement, minimum, marker):
    # Limit the films to their first three frames inside this connection only.
    output = query("START TRANSACTION; DELETE FROM frames WHERE frame_id>3;"
                   "DELETE FROM ascii_clips WHERE seq>3;" + statement + "; ROLLBACK;")
    count = output.count(b'\x1b[H')
    if count < minimum or marker not in output:
        raise RuntimeError(f'{statement}: invalid output ({count} frames)')
    print(f'{statement}: {count} frames', flush=True)


def check_launcher():
    env = {**os.environ, 'COMPOSE_PROJECT_NAME': PROJECT, 'DB_PORT': '0',
           'DB_PASSWORD': '', 'COMPOSE_FILE': str(ROOT / 'compose.yaml')}
    for args in ([], ['unknown'], ['fire', '0'], ['plasma', '1;'], ['shining', '1']):
        result = subprocess.run([str(ROOT / 'play.sh'), *args], env=env,
                                capture_output=True, timeout=10)
        if result.returncode != 2:
            raise RuntimeError(f'Expected usage error for {args}')
    for effect in ('fire', 'plasma'):
        data = subprocess.check_output([str(ROOT / 'play.sh'), effect, '1'],
                                       cwd=ROOT.parent, env=env, timeout=90)
        if data.count(b'\x1b[H') < 2 or b'\x1b[48;5;' not in data:
            raise RuntimeError(f'Launcher failed for {effect}')


if __name__ == '__main__':
    try:
        compose('up', '-d', '--wait')
        verify_data()
        check('CALL play_starwars()', 3, b'ASCIIMATION')
        check('SELECT screen FROM starwars LIMIT 3', 3, b'ASCIIMATION')
        check('CALL play_shining()', 3, b'\x1b[38;2;')
        for effect in ('fire', 'plasma'):
            check(f'CALL {effect}_for(1)', 2, b'\x1b[48;5;')
        if os.name == 'posix':
            check_launcher()
        compose('up', '-d', '--force-recreate', '--wait')
        verify_data()
    finally:
        compose('down', '-v')
