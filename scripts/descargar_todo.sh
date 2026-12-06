#!/usr/bin/env bash
# Descarga incremental de todas las bases, sin renderizar ni publicar.
# Cada paso pide solo lo que falta o lo que venció:
#   - escuchas: desde la última guardada, con 7 días de solape para los scrobbles atrasados (DIAS_SOLAPE)
#   - etiquetas y oyentes: artistas nuevos y los consultados hace más de 180 días (DIAS_VIGENCIA),
#     con un tope de 500 por corrida (N_REFRESCO)
#   - letras, audio y lanzamientos: canciones y discos que aún no se consultaron
#   - clima: desde 10 días antes del último guardado
#   - embeddings: letras sin vector
# Lo usan flujo_nocturno.sh y actualizar.bat; también se puede correr solo:
#
# Uso: bash scripts/descargar_todo.sh [--desde-cero]
#   --desde-cero  vuelve a bajar todo el historial de Last.fm y lo verifica contra un respaldo
#
# Reintentos: 4 para lo que falla por la red y 2 para los embeddings. Si un paso falla,
# sigue con el resto y el script termina con código 1 (queda en el log).

cd /c/git_joako/escuchas_last || exit 1
R="/c/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"
S=data/respaldo
mkdir -p data/logs "$S"
LOG=${LOG_DESCARGAS:-data/logs/descargas.log}

# Entorno de R limpio (ver flujo_nocturno.sh): sin variables ni PATH de otro R
for v in $(env | grep -oE '^R_[A-Z_0-9]+'); do unset "$v"; done
PATH=$(echo "$PATH" | tr ':' '\n' | grep -v 'rig/data/r' | paste -sd:); export PATH

DESDE_CERO=0
[ "$1" = "--desde-cero" ] && DESDE_CERO=1

log() { echo "[$(date '+%H:%M:%S')] $*" | tee -a "$LOG"; }
FALLAS=0
reintentar() {
  local max=$1 desc=$2; shift 2
  for i in $(seq 1 "$max"); do
    log "$desc: intento $i de $max"
    "$@" >> "$LOG" 2>&1; local cod=$?
    if [ "$cod" = 0 ]; then log "$desc: OK"; return 0; fi
    # código 3: la API negó el acceso (p. ej. Last.fm sin Pro); reintentar no sirve
    if [ "$cod" = 3 ]; then log "$desc: sin acceso a la API, no se reintenta"; FALLAS=$((FALLAS + 1)); return 1; fi
    log "$desc: falló"
    [ "$i" -lt "$max" ] && sleep 60
  done
  log "$desc: FALLÓ $max veces"
  FALLAS=$((FALLAS + 1))
  return 1
}

# Candado compartido con actualizar.bat y flujo_nocturno.sh. Si lo llama uno de ellos,
# el candado ya está tomado y lo avisa con FLUJO_CANDADO_TOMADO=1.
if [ "${FLUJO_CANDADO_TOMADO:-0}" != 1 ]; then
  find data/flujo.lock -maxdepth 0 -mmin +720 -exec rmdir {} \; 2>/dev/null
  if ! mkdir data/flujo.lock 2>/dev/null; then
    log "Hay otro flujo en curso (data/flujo.lock): no se descarga"
    exit 1
  fi
  trap 'rmdir data/flujo.lock 2>/dev/null' EXIT
fi

log "==== Descarga incremental (desde cero: $DESDE_CERO) ===="

# 0. Respaldo de las escuchas, siempre, antes de tocar nada
if [ -f data/escuchas.parquet ]; then
  cp data/escuchas.parquet "$S/escuchas_respaldo.parquet"
  log "Respaldo de escuchas hecho"
elif [ "$DESDE_CERO" = 1 ]; then
  log "No hay escuchas que respaldar: la descarga desde cero se hace sin verificación"
fi

# 1. Escuchas, con verificación contra el respaldo (total, rango, huecos y duplicados)
verificar_escuchas() {
  "$R" scripts/01.verificar_escuchas.R "$S/escuchas_respaldo.parquet"
}
if [ "$DESDE_CERO" = 1 ] && [ -f "$S/escuchas_respaldo.parquet" ]; then
  rm -f data/escuchas.parquet
  if reintentar 4 "Escuchas desde cero" "$R" scripts/00.descargar_escuchas.R && verificar_escuchas >> "$LOG" 2>&1; then
    log "Escuchas: descarga desde cero verificada contra el respaldo"
  else
    log "Descarga desde cero incompleta: restauro el respaldo y completo de forma incremental"
    cp "$S/escuchas_respaldo.parquet" data/escuchas.parquet
    reintentar 4 "Escuchas (incremental)" "$R" scripts/00.descargar_escuchas.R
  fi
else
  reintentar 4 "Escuchas (incremental)" "$R" scripts/00.descargar_escuchas.R
  if [ -f "$S/escuchas_respaldo.parquet" ] && ! verificar_escuchas >> "$LOG" 2>&1; then
    log "Escuchas: menos que el respaldo, se restaura"
    cp "$S/escuchas_respaldo.parquet" data/escuchas.parquet
  fi
fi
# Base consolidada: Last.fm + Spotify en los huecos del scrobbler
"$R" scripts/01.1.consolidar_escuchas.R >> "$LOG" 2>&1 && log "Base consolidada con Spotify"

# 2. Artistas, letras y lo demás
reintentar 4 "Etiquetas y oyentes" "$R" scripts/02.descargar_tags.R
reintentar 4 "Letras" "$R" scripts/03.descargar_letras.R
"$R" scripts/03.1.sumar_letras_web.R >> "$LOG" 2>&1   # letras buscadas en la web, donde LRCLIB no tiene
"$R" scripts/03.3.marcar_instrumentales.R >> "$LOG" 2>&1   # instrumentales marcadas por Joaquín en input/letras_por_revisar.xlsx
# Embeddings de las letras y de las ideas ancla: único paso en Python (entorno .venv)
if [ -x .venv/Scripts/python.exe ]; then
  reintentar 2 "Embeddings de letras" .venv/Scripts/python.exe scripts/03.2.embeddings_letras.py
  reintentar 2 "Embeddings de anclas" .venv/Scripts/python.exe scripts/03.4.embeddings_anclas.py
fi
reintentar 4 "Clima" "$R" scripts/04.descargar_clima.R
reintentar 4 "Audio" "$R" scripts/04.1.descargar_audio.R            # ReccoBeats
reintentar 4 "Lanzamientos" "$R" scripts/04.2.descargar_lanzamientos.R   # MusicBrainz, 1 consulta por segundo

if [ "$FALLAS" -gt 0 ]; then
  log "Descarga terminada con $FALLAS paso(s) fallido(s)"
  exit 1
fi
log "Descarga terminada sin fallas"
