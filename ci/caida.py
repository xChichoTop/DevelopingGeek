"""Validar que el servicio web reconoce la indisponibilidad de Redis."""
import argparse
import json
import xml.etree.ElementTree as ET
from datetime import datetime, timezone
from pathlib import Path
from pruebas_ci import http


def verificar(salida):
    salida.mkdir(exist_ok=True, parents=True)
    registro = {'fecha_utc': datetime.now(timezone.utc).isoformat(), 'ruta': '/salud'}
    detalle = ''
    try:
        codigo, cuerpo = http('/salud')
        registro.update(http=codigo, respuesta=json.loads(cuerpo))
        if codigo != 503 or registro['respuesta'] != {'estado': 'degradado', 'conexion_datos': 'error'}:
            raise AssertionError('Se esperaba HTTP 503 y el estado degradado con Redis detenido')
    except Exception as error:
        detalle = repr(error)
    registro.update(resultado='FALLIDA' if detalle else 'APROBADA', detalle=detalle)
    texto = json.dumps(registro, ensure_ascii=False, indent=2)
    print(texto)
    (salida / 'caida.json').write_text(texto, encoding='utf-8')
    xml = ET.Element('testsuite', name='Disponibilidad', tests='1', failures=str(int(bool(detalle))), errors='0')
    caso = ET.SubElement(xml, 'testcase', classname='Disponibilidad', name='salud_503_sin_redis')
    if detalle:
        ET.SubElement(caso, 'failure').text = detalle
    ET.ElementTree(xml).write(salida / 'junit-caida.xml', encoding='utf-8', xml_declaration=True)
    return int(bool(detalle))


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--salida', type=Path, default=Path('/tmp/reportes'))
    raise SystemExit(verificar(parser.parse_args().salida))
