# Gestor de tareas con Flask y Redis

Énfasis Profesional I (Integración Continua)

Entrega 3, semanas 7 y 8

El gestor permite registrar, consultar y eliminar tareas. Para evaluar su funcionamiento me interesa una pregunta concreta. ¿Qué pasa con una tarea guardada si Redis deja de responder y se reemplaza el contenedor?

En la [ejecución 1 de Jenkins](evidencias/jenkins/jenkins.json) pasaron las 14 pruebas. La aplicación devolvió HTTP 503 durante la interrupción. Al recuperar el servicio con el mismo volumen, la tarea conservó su identificador y su contenido en Redis. El texto también apareció en la página de Flask.

| Versión | Qué se comprobó |
|---|---|
| [Semana 3](https://github.com/xChichoTop/DevelopingGeek/tree/entrega-1-semana-3) | Operaciones básicas del gestor con Flask y Redis. |
| [Semana 5](https://github.com/xChichoTop/DevelopingGeek/tree/entrega-2-semana-5) | Descarga del código desde GitHub y publicación de 13 pruebas en Jenkins con procesos locales. |
| [Semanas 7 y 8](evidencias/README.md) | Construcción de la imagen y ejecución de 14 pruebas con Docker, incluida la respuesta ante la caída de Redis. |

## Funcionamiento

El navegador accede a [Mis tareas](http://127.0.0.1:5000) en el puerto 5000. Flask valida el título, le asigna un identificador y lo guarda en Redis. El contenedor web localiza a Redis en `datos:6379` mediante la red de Compose. Redis registra las escrituras en el volumen `tareas` con AOF.

La consulta a [/salud](http://127.0.0.1:5000/salud) distingue dos situaciones que podrían confundirse en la interfaz.

| Situación | Respuesta |
|---|---|
| Redis responde y no hay tareas | HTTP 200, conexión correcta y contador en cero. |
| Redis no responde | HTTP 503, estado degradado y error de conexión. |

## Ejecución local

El proyecto requiere Docker con Compose y contenedores Linux. En Windows, con Docker Desktop activo, `INICIAR.bat` construye los servicios y abre el navegador. La secuencia equivalente en la raíz del proyecto es la siguiente.

```sh
docker compose up -d --build --wait --wait-timeout 180
docker compose ps
docker compose exec -T datos redis-cli ping
```

Ambos servicios deben figurar como `healthy`. Redis responde `PONG`.

### Prueba de recuperación

1. Registrar «Preparar sustentación» y consultar el contador en `/salud`.
2. Detener Redis con `docker compose stop datos` y actualizar `/salud`. La respuesta esperada es HTTP 503.
3. Recrear el servicio con `docker compose up -d --no-deps --force-recreate --wait datos`.
4. Verificar que la tarea permanece en la página y que `/salud` responde con HTTP 200. Eliminar la tarea y comprobar que el contador disminuye en una unidad.

El cierre con `docker compose down` o `DETENER.bat` conserva el volumen. La opción `-v` elimina los datos y se reserva al proyecto temporal de pruebas.

## Pruebas automáticas

| Ejecución | Alcance |
|---|---|
| `VERIFICAR.bat` | Doce casos de aplicación y datos con el gestor activo. Durante la prueba del contador conviene evitar registros simultáneos desde la interfaz. |
| `sh ci/integrar.sh` | Catorce casos con contenedores desde Linux o WSL con acceso a Docker. El script crea un proyecto independiente sin puertos publicados, guarda los resultados en `reportes/` y elimina el entorno temporal. |
| `python ci/validar_local.py` | Control adicional con procesos locales en Linux. Requiere Python 3.12, Redis y las dependencias de `pip install -r requirements.txt` en un entorno virtual. |

El [detalle de las pruebas](evidencias/README.md) explica por qué los doce casos del paso de CodeShip aparecen dos veces en la consola y se contabilizan una sola vez.

## Configuración de Jenkins

El agente Linux necesita Git y acceso a Docker con Compose. El controlador utiliza los [complementos del proyecto](ci/jenkins/plugins.txt). La opción de arranque para Windows, `INICIAR_JENKINS.bat`, crea un entorno de prácticas en [localhost:8080](http://localhost:8080) con un motor Docker aislado. Ese motor requiere modo privilegiado y está previsto solo para código de confianza.

| Campo del trabajo Pipeline | Valor |
|---|---|
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository URL | https://github.com/xChichoTop/DevelopingGeek.git |
| Branch Specifier | `*/entrega-3-semanas-7-8` |
| Script Path | `Jenkinsfile` |

La primera ejecución se inicia con **Build Now**. Jenkins publica los informes JUnit, archiva los registros y consulta la rama cada 15 minutos. En el entorno para Windows, `DETENER_JENKINS.bat` conserva el historial al cerrar los servicios.

## Plataformas de integración

**Travis CI.** La configuración de [.travis.yml](.travis.yml) selecciona la rama final. Los [tres comandos ejecutados en el entorno local](evidencias/travis-local/travis-local.json) terminaron con código 0. Queda pendiente una ejecución alojada en Travis CI.

**CodeShip Pro.** Los archivos [codeship-services.yml](codeship-services.yml) y [codeship-steps.yml](codeship-steps.yml) definen los servicios y el paso de prueba. Tras el [fin del soporte de CloudBees](https://docs.cloudbees.com/docs/cloudbees-common/latest/cloudbees-codeship-eol), la comprobación se hizo con Docker Compose en un contenedor web temporal conectado a Redis.

**GitHub Actions.** El [flujo alternativo](.github/workflows/integracion-final.yml) utiliza el mismo script. La [ejecución registrada](https://github.com/xChichoTop/DevelopingGeek/actions/runs/52336230536) se detuvo antes de iniciar las pruebas. La evidencia de la integración completa con Docker corresponde a Jenkins.

## Diagnóstico

| Síntoma | Comprobación |
|---|---|
| El puerto 5000 está ocupado | Consultar `docker ps`. Si se cambia el puerto del equipo en `compose.yaml`, ajustar la dirección del navegador. |
| La aplicación devuelve 503 | Consultar `docker compose ps` y `docker compose logs --tail 40 datos`. Con Redis activo, verificar la respuesta a PING. |
| Jenkins no encuentra el archivo | Comprobar la rama, la ruta del Jenkinsfile y la revisión descargada. |
| Docker no construye la imagen | Comprobar las versiones de Docker y Compose y el acceso del agente a las imágenes y dependencias. |
| Falta una tarea tras el reinicio | Verificar el proyecto, el volumen montado en `/data` y el archivo AOF antes de escribir datos nuevos. |
