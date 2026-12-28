#!/bin/sh
# Un proyecto Compose único por ejecución mantiene el volumen de demostración aparte.
set -eu
cd "$(dirname "$0")/.."
fase=${1:-todo}
if [ "$fase" = todo ] || [ "$fase" = preparar ]; then
  mkdir -p reportes
  rm -f reportes/*.xml reportes/*.json reportes/*.log reportes/*.txt
  printf 'gestor-ci-%s-%s\n' "$(date +%s)" "$$" >reportes/proyecto.txt
fi
if [ ! -s reportes/proyecto.txt ]; then
  if [ "$fase" = cerrar ]; then exit 0; fi
  echo "Primero se debe preparar el entorno." >&2
  exit 1
fi
nombre=$(cat reportes/proyecto.txt)
echo "$nombre" | grep -Eq '^gestor-ci-[0-9]+-[0-9]+$' || exit 1
export IMAGEN_CI="gestor-pruebas:$nombre"
dc() { docker compose -p "$nombre" -f compose.ci.yaml "$@"; }
en_web() { dc exec -T web python "$@"; }
preparar() {
  docker version --format 'Docker Engine {{.Server.Version}}'
  docker compose version
  dc config --quiet
  if [ -n "${PAQUETES_CI:-}" ]; then
    cp "$PAQUETES_CI"/*.whl ci/paquetes/
  fi
  docker build -t "$IMAGEN_CI" .
  dc up -d --wait --wait-timeout 240
  dc ps | tee reportes/servicios.txt
  en_web --version
  dc exec -T datos redis-server --version
}
pruebas() {
  en_web ci/pruebas_ci.py --salida /tmp/reportes
}
compatibilidad() {
  servicio=$(awk '$1=="service:" {print $2}' codeship-steps.yml)
  paso=$(awk '$1=="command:" {print $2" "$3}' codeship-steps.yml)
  test "$servicio" = web && test "$paso" = 'python ci/codeship.py' || return 1
  echo "Comprobación local del paso de CodeShip Pro en Docker Compose"
  dc run --rm -T --no-deps "$servicio" python ci/codeship.py
}
recuperacion() {
  en_web ci/persistencia.py guardar
  dc stop datos
  en_web ci/caida.py
  dc up -d --no-deps --force-recreate --wait --wait-timeout 240 datos
  en_web ci/persistencia.py verificar
  en_web -c "import urllib.request as u; print(u.urlopen('http://127.0.0.1:5000/salud',timeout=15).read().decode())"
  dc cp web:/tmp/reportes/. reportes/
  for informe in junit.xml junit-caida.xml junit-persistencia.xml; do
    test -s "reportes/$informe"
  done
}
cerrar() {
  dc logs --no-color >reportes/contenedores.log 2>&1 || true
  dc cp web:/tmp/reportes/. reportes/ >/dev/null 2>&1 || true
  dc down -v --remove-orphans
  docker image rm "$IMAGEN_CI" >/dev/null 2>&1 || true
  if [ -n "${PAQUETES_CI:-}" ]; then rm -f ci/paquetes/*.whl; fi
}
case "$fase" in
  todo) trap cerrar EXIT; preparar; pruebas; compatibilidad; recuperacion ;;
  preparar) preparar ;;
  pruebas) pruebas ;;
  compatibilidad) compatibilidad ;;
  recuperacion) recuperacion ;;
  cerrar) cerrar ;;
  *) echo "Fase desconocida"; exit 2 ;;
esac
