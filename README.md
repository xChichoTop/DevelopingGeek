# Gestor de tareas con Flask y Redis

Proyecto de Énfasis Profesional I, Integración Continua. Entrega 3, semanas 7 y 8.

Esta rama contiene la versión final en la raíz. Las entregas anteriores se conservan en [semana 3](https://github.com/xChichoTop/DevelopingGeek/tree/entrega-1-semana-3) y [semana 5](https://github.com/xChichoTop/DevelopingGeek/tree/entrega-2-semana-5).

## Ejecución

Se requiere Docker con el complemento Compose y contenedores Linux. La primera construcción descarga las imágenes y las dependencias. En Windows, con Docker Desktop iniciado, se puede abrir **INICIAR.bat**. Desde una terminal, en la carpeta que contiene este archivo, la secuencia es la siguiente.

```sh
docker compose up -d --build --wait --wait-timeout 180
docker compose ps
docker compose exec -T datos redis-cli ping
```

En [Mis tareas](http://127.0.0.1:5000) se puede crear y eliminar una tarea. El navegador habla con Flask en el puerto 5000. La aplicación se conecta a `datos:6379` en una red interna. Redis conserva las escrituras en el volumen `tareas` mediante AOF. No hace falta publicar el puerto de Redis.

## Demostración de recuperación

1. Agregar «Preparar sustentación» y consultar [la conexión y el contador](http://127.0.0.1:5000/salud).
2. Ejecutar `docker compose stop datos`. Recargar la consulta. Debe indicar `degradado` con HTTP 503.
3. Ejecutar `docker compose up -d --no-deps --force-recreate --wait datos`. Recargar la página principal. La tarea debe seguir allí.
4. Eliminarla y revisar el contador. Finalizar con `docker compose down` o **DETENER.bat**. La opción `-v` borra el volumen y se reserva al proyecto de pruebas.

## Pruebas

- **VERIFICAR.bat** ejecuta las 12 pruebas HTTP y Redis con la aplicación encendida. Conviene dejar la interfaz en reposo mientras se comprueba el contador.
- En Linux o Git Bash, `sh ci/integrar.sh` crea un proyecto Compose temporal sin puertos publicados. Construye la imagen, espera a los dos servicios, ejecuta los 12 casos, repite los mismos casos mediante el paso de CodeShip y comprueba la caída y la recuperación de Redis. Los resultados de los 14 casos distintos quedan en `reportes/`. La limpieza solo elimina el proyecto temporal. En Windows se recomienda usar WSL para esta secuencia.
- Como control adicional sin Docker, con Linux, Python 3.12 y Redis instalados, usar un entorno virtual, ejecutar `pip install -r requirements.txt` y después `python ci/validar_local.py`. Los procesos usan puertos temporales y un directorio de datos independiente.

## Integración continua

**Jenkins.** Un agente Linux requiere Git, Docker, Compose y los complementos indicados en `ci/jenkins/plugins.txt`. En Windows, **INICIAR_JENKINS.bat** construye el laboratorio de Jenkins y un motor Docker aislado. Este último necesita modo privilegiado. Usar únicamente en un equipo de prácticas de confianza. El acceso web se limita a [localhost:8080](http://localhost:8080). Completar el asistente y crear un proyecto de tipo Pipeline.

| Campo | Valor |
|---|---|
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository URL | https://github.com/xChichoTop/DevelopingGeek.git |
| Branch Specifier | `*/entrega-3-semanas-7-8` |
| Script Path | `Jenkinsfile` |

Guardar y ejecutar **Build Now**. Jenkins muestra las etapas, publica JUnit y archiva los registros. Después de la primera ejecución consulta cambios cada 15 minutos. **DETENER_JENKINS.bat** apaga el laboratorio sin eliminar el historial.

**Travis CI.** El archivo [.travis.yml](.travis.yml) selecciona la rama final y ejecuta el mismo script con Docker. El titular de la cuenta debe autorizar el repositorio, comprobar la disponibilidad de créditos y solicitar una compilación de la rama. [Guía de activación](https://docs.travis-ci.com/user/getting-started/).

**CodeShip Pro.** [CloudBees terminó el soporte en enero de 2026](https://docs.cloudbees.com/docs/cloudbees-common/latest/cloudbees-codeship-eol). Se conserva la definición de los servicios y del paso en [codeship-services.yml](codeship-services.yml) y [codeship-steps.yml](codeship-steps.yml). El script comprueba el servicio y el comando del paso y lo ejecuta en otro contenedor web conectado a Redis. Esta ejecución local no genera una compilación remota de CodeShip.

**GitHub Actions.** El flujo [integracion-final.yml](.github/workflows/integracion-final.yml) es una alternativa para los cambios de código de la rama final. Usa el mismo script y conserva los informes como artefactos si el repositorio dispone de ejecutores.

## Diagnóstico

| Síntoma | Comprobación y medida |
|---|---|
| El puerto 5000 está ocupado | Revisar `docker ps`. Detener la instancia anterior o cambiar solo el puerto de la izquierda en `compose.yaml` y ajustar la URL. |
| La web devuelve 503 | Revisar `docker compose ps`, `docker compose logs --tail 40 datos` y `docker compose exec -T datos redis-cli ping`. Restaurar el servicio. |
| Jenkins no encuentra el archivo | Revisar la rama, la ruta en la raíz y el identificador del cambio descargado. |
| Docker falla al construir la imagen | Verificar `docker version`, `docker compose version`, la conexión del agente y el acceso a las imágenes y dependencias. |
| La tarea desapareció al reiniciar | Revisar el proyecto, el volumen y el uso de AOF. Volver a conectar el volumen original si sigue disponible. |

## Resultados de la entrega final

La [ejecución de Jenkins y las pruebas en Docker](evidencias/README.md) corresponden a la versión 056c671. Los resultados distinguen las pruebas ejecutadas en el laboratorio de la disponibilidad de cada plataforma externa.
