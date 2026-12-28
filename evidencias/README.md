# Resultados de integración del 28 de diciembre de 2026

Las dos ejecuciones usaron la [revisión 056c671](https://github.com/xChichoTop/DevelopingGeek/commit/056c6710b8ab500dd1c6f6684b404e38915dbd39). La actualización de evidencias no cambia el código probado.

| Ejecución | Evidencia | Resultado |
|---|---|---|
| Jenkins 2.580.2, trabajo Gestor-de-tareas, ejecución 1 | [Resumen](jenkins/jenkins.json), [consola](jenkins/consola.txt) y [JUnit publicado](jenkins/junit-jenkins.json) | SUCCESS. 14 pruebas aprobadas, 0 fallidas y 0 omitidas. |
| Comandos de Travis CI en el laboratorio Docker | [Pasos y códigos de salida](travis-local/travis-local.json) y [consola](travis-local/prueba-travis.txt) | Los tres comandos de before_script y script terminaron con código 0. No se ejecutaron en la nube de Travis CI. |
| Paso de CodeShip Pro mediante Compose | Etapa «Paso local de CodeShip» en la consola de Jenkins | Un contenedor web temporal ejecutó de nuevo las 12 pruebas HTTP y Redis. Son las mismas pruebas y se cuentan una sola vez. |

## Alcance de los resultados

El agente de Jenkins obtuvo la rama desde GitHub. El laboratorio empleó Docker Engine 28.5.2 con TLS y Compose 5.8.0 en un entorno Linux aislado. Las imágenes base y los paquetes de Python se descargaron previamente para construir sin conexión. La aplicación corrió con Gunicorn 23.0.0, Python 3.12.16 y Redis 7.4.12. Las fechas de los informes se expresan en UTC. Los registros de consola omiten los códigos de color y sustituyen la ruta privada del equipo por [directorio de prueba].

La interfaz del laboratorio de Jenkins es local. Los resultados se conservan aquí para su consulta sin acceso al servidor.

- [Servicios en estado saludable](jenkins/reportes/servicios.txt)
- [12 pruebas de aplicación y datos](jenkins/reportes/resultados.json)
- [Respuesta HTTP 503 al detener Redis](jenkins/reportes/caida.json)
- [Recuperación del registro tras recrear el contenedor](jenkins/reportes/persistencia.json)

La comprobación de persistencia escribe un registro identificable, recrea el servicio con el volumen existente, coteja el valor en Redis y en la página y retira ese registro. El contador final en cero corresponde a la limpieza prevista.

CloudBees [finalizó el soporte de CodeShip](https://docs.cloudbees.com/docs/cloudbees-common/latest/cloudbees-codeship-eol) en enero de 2026. La verificación local documenta el comando conservado en el repositorio. La [ejecución de GitHub Actions](https://github.com/xChichoTop/DevelopingGeek/actions/runs/52336230536) se detuvo antes de iniciar las pruebas y no forma parte del conteo.
