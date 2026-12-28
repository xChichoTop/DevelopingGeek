"""Paso de CodeShip Pro. Redis se inicia como servicio dependiente."""
import subprocess
import sys
import time
from pruebas_ci import http


def main():
    with subprocess.Popen([sys.executable, '-m', 'gunicorn', '--bind', '127.0.0.1:5000',
                           '--workers', '2', 'app:app']) as web:
        try:
            for _ in range(90):
                if web.poll() is not None:
                    raise RuntimeError('Gunicorn terminó antes de recibir peticiones')
                try:
                    if http('/salud')[0] == 200:
                        break
                except OSError:
                    pass
                time.sleep(1)
            else:
                raise TimeoutError('Redis y Gunicorn no estuvieron disponibles a tiempo')
            return subprocess.call([sys.executable, 'ci/pruebas_ci.py', '--salida', '/tmp/reportes'])
        finally:
            web.terminate()


if __name__ == '__main__':
    raise SystemExit(main())
