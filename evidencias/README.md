# Resultados del 28 de diciembre de 2026

La ejecución 1 de Jenkins verificó la [revisión 056c671](https://github.com/xChichoTop/DevelopingGeek/commit/056c6710b8ab500dd1c6f6684b404e38915dbd39). El trabajo terminó en `SUCCESS`. JUnit registró **14 pruebas aprobadas, 0 fallidas y 0 omitidas**.

## Qué ocurrió durante la prueba

| Momento | Resultado | Registro |
|---|---|---|
| Inicio | Los servicios web y datos alcanzaron el estado saludable. | [Estado de los contenedores](jenkins/reportes/servicios.txt) |
| Funcionamiento normal | Pasaron los 12 casos de interfaz, validación y almacenamiento. | [Resultados por caso](jenkins/reportes/resultados.json) |
| Interrupción de Redis | La ruta /salud devolvió HTTP 503 con el estado degradado. | [Respuesta de la aplicación](jenkins/reportes/caida.json) |
| Recuperación | Redis conservó el registro tras recrear el contenedor y Flask volvió a mostrar el texto. | [Resultado de persistencia](jenkins/reportes/persistencia.json) |

La prueba escribe una tarea de control y la retira después de comparar el valor almacenado con el que muestra la página. Esto explica por qué el contador vuelve a cero al final de la ejecución.

## Cómo interpreto los resultados

El [resumen de Jenkins](jenkins/jenkins.json) registra 171,637 segundos para todo el trabajo. El [informe JUnit](jenkins/junit-jenkins.json) suma 7,118 segundos de los casos que informan su duración. La diferencia incluye el tiempo de descarga del código, construcción de la imagen, arranque, recreación y cierre de los servicios.

En la [consola de Jenkins](jenkins/consola.txt) aparecen dos bloques de doce pruebas. El segundo corresponde al comando de CodeShip Pro ejecutado mediante Compose. Para medir la cobertura cuento una vez esos doce casos y agrego las pruebas de indisponibilidad y persistencia.

## Ejecuciones locales y externas

- Los [comandos de Travis CI](travis-local/travis-local.json) terminaron con código 0 en el mismo entorno Docker. La [consola local](travis-local/prueba-travis.txt) recoge esa ejecución. No hay un resultado remoto de Travis CI.
- El paso de CodeShip Pro se ejecutó en un contenedor temporal. CloudBees [finalizó el soporte en enero de 2026](https://docs.cloudbees.com/docs/cloudbees-common/latest/cloudbees-codeship-eol).
- [GitHub Actions](https://github.com/xChichoTop/DevelopingGeek/actions/runs/52336230536) no llegó a iniciar las pruebas.

## Entorno

Jenkins 2.580.2 obtuvo el código desde GitHub. El agente Linux se conectó a Docker Engine 28.5.2 mediante TLS y usó Compose 5.8.0. Las imágenes y los paquetes de Python estaban descargados antes de la construcción. La aplicación utilizó Python 3.12.16, Gunicorn 23.0.0 y Redis 7.4.12.

Los informes usan UTC. En la consola se omitieron los códigos de color y la ruta privada del equipo se sustituyó por [directorio de prueba].
