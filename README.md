# escuchas_last

Proyecto en donde se descarga mi historial de escuchas de [Last.fm](https://www.last.fm/user/jgaldamesh), se completa con el historial de mi cuenta de Spotify en los meses en que el registro se cortó, se enriquece con géneros, países, ánimo, popularidad, imágenes, letras y clima, y se generan reportes interactivos en HTML sobre lo que escucho desde 2013.

## 🌐 Ver los reportes

- 🏠 **Portada:** https://joakonib.github.io/escuchas_last/docs/
- 📈 **Reporte general:** https://joakonib.github.io/escuchas_last/docs/analisis_escuchas.html
- 📆 **Reporte del mes:** https://joakonib.github.io/escuchas_last/docs/reporte_mensual.html
- 🔧 **Cómo está hecho (metodología):** https://joakonib.github.io/escuchas_last/docs/metodologia.html

## Cómo fluyen los datos

Los archivos se numeran según el orden en que corren.

```
Last.fm API ─► scripts/00.descargar_escuchas.R ─► data/escuchas.parquet
                      01.verificar_escuchas.R     (compara contra el respaldo)
Spotify (ZIP) ─► scripts/01.1.consolidar_escuchas.R ► data/escuchas_consolidadas.parquet
                                                  (Last.fm + huecos con Spotify; base de todo lo que sigue)
Last.fm API ─► scripts/02.descargar_tags.R ─────► data/tags_artistas.parquet
                                                  data/info_artistas.parquet
LRCLIB API ──► scripts/03.descargar_letras.R ───► data/letras.parquet
Navegador ───► data/letras_web.json ─► 03.1.sumar_letras_web.R ─► data/letras.parquet
Python (.venv) ► scripts/03.2.embeddings_letras.py ─► data/embeddings_letras.parquet
Open-Meteo ──► scripts/04.descargar_clima.R ────► data/clima.parquet
                      05.chequear_letras.R y 06.chequear_estilo.R (controles en el log)
Deezer API ──► R/imagenes.R ────────────────────► data/imagenes/
                                                        │
                                                        ▼
reportes_qmd/07.analisis_escuchas.qmd ─────────► analisis_escuchas.html ──► docs/
reportes_qmd/11.letras.qmd ────────────────────► letras.html ──► docs/
08.generar_reporte_mensual.R + reportes_qmd/08.reporte_mensual.qmd ► reporte_mensual.html ──► docs/
reportes_qmd/09.metodologia.qmd ───────────────► metodologia.html ──► docs/
reportes_qmd/10.flujo_de_trabajo.qmd ──────────► flujo.html ──► docs/
```

## Estructura

| Carpeta / archivo | Qué contiene |
|---|---|
| `reportes_qmd/` | Los reportes: `07.analisis_escuchas.qmd` (general; guarda los resultados clave en `data/resultados.rds`), `11.letras.qmd` (letras a fondo), `08.reporte_mensual.qmd` (un mes, parámetro `mes` AAAA-MM), `09.metodologia.qmd` y `10.flujo_de_trabajo.qmd`. El código corre desde la raíz (`_quarto.yml`). |
| `actualizar.bat` | Flujo mensual automático: descarga, reportes y publicación. |
| `scripts/` | Scripts numerados y `flujo_nocturno.sh`, la corrida completa con revisión de textos. |
| `R/` | Funciones de apoyo (detalle más abajo). |
| `assets/` | `estilo.css`, `redibujar.html` (gráficos dentro de pestañas) e ilustraciones de Ciro, la mascota. |
| `docs/` | Lo que se publica en GitHub Pages. |
| `docs_proyecto/` | Documentos del proyecto: `FLUJO_DE_TRABAJO.txt` (paso a paso de los dos flujos, criterios de diseño y de análisis, e historial de cambios), `FUENTES.md` (maestro de fuentes: APIs, papers y decisiones propias) y `ESTILO.md` (cómo se escriben los textos y el código). |

No se suben a GitHub (`.gitignore`): `data/`, `reportes/`, `input/`, `.Renviron` (credenciales) y los HTML que quedan en `reportes_qmd/` al renderizar (se publican desde `docs/`).

### Scripts

| Script | Qué hace |
|---|---|
| `00.descargar_escuchas.R` | Baja las escuchas con `user.getRecentTracks`. Incremental: solo pide lo posterior a la última escucha guardada. |
| `01.verificar_escuchas.R` | Compara la base con un respaldo (total no menor, rango, meses sin escuchas y duplicados). Si hay menos escuchas, se restaura el respaldo. |
| `01.1.consolidar_escuchas.R` | Junta Last.fm con los datos de la cuenta de Spotify (`data/my_spotify_data.zip`): reproducciones de 30 s o más, cruce uno a uno por artista y título, y suma solo las que Last.fm no registró. Columna `fuente`: lastfm, ambas o spotify. |
| `02.descargar_tags.R` | Baja hasta 30 etiquetas, oyentes y reproducciones globales de cada artista. Incremental, guarda cada 200 artistas (tope con `N_ARTISTAS`). |
| `03.descargar_letras.R` | Baja de LRCLIB las letras de las canciones con 2 escuchas o más (`MIN_ESCUCHAS`). Incremental, guarda cada 100 canciones; con una segunda pasada de títulos limpios y una tercera de búsqueda libre en LRCLIB y en lyrics.ovh. |
| `03.1.sumar_letras_web.R` | Suma las letras buscadas en la web (`data/letras_web.json`) donde LRCLIB no tiene, sin pisar ninguna. |
| `03.3.marcar_instrumentales.R` | Marca como instrumentales solo las canciones que Joaquín marcó "Sí" en `input/letras_por_revisar.xlsx` (lista de las que siguen sin letra). |
| `04.2.descargar_lanzamientos.R` | Baja de MusicBrainz el año del primer lanzamiento de cada disco con 3 escuchas o más (una consulta por segundo). Incremental. |
| `04.1.descargar_audio.R` | Baja de ReccoBeats la valencia, la energía y otras medidas del audio de las canciones de mis playlists de Spotify (únicas con identificador). Incremental. |
| `03.2.embeddings_letras.py` | Único paso en Python (entorno `.venv`): convierte cada letra en un vector de significado multilingüe (`paraphrase-multilingual-MiniLM-L12-v2`). Incremental. El resto del modelo de temas (UMAP, k-means, c-TF-IDF) está en `R/temas_semanticos.R`. |
| `04.descargar_clima.R` | Baja de Open-Meteo el clima diario de Santiago. Incremental. |
| `05.chequear_letras.R` | Resume las letras: filas, % encontradas, instrumentales, duplicadas, vacías y % de escuchas con letra. |
| `06.chequear_estilo.R` | Revisa que los textos del reporte sigan `docs_proyecto/ESTILO.md`. Solo informa. |
| `08.generar_reporte_mensual.R` | Renderiza el reporte de un mes (por defecto, el anterior), lo guarda en `reportes/` y lo copia a `reportes_qmd/`. |
| `descargar_todo.sh` | Descarga incremental de todas las bases, sin render ni publicación: `[--desde-cero]`. La usan `actualizar.bat` y `flujo_nocturno.sh`. |
| `flujo_nocturno.sh` | Corrida completa: `[--mes AAAA-MM] [--desde-cero] [--reentrenar] [--apagar]`. |

Si una consulta falla por la red, la canción o el artista no se registra y se reintenta en la próxima corrida.

### Funciones

| Archivo | Qué contiene |
|---|---|
| `R/datos.R` | Lectura y escritura segura de los datos, compartida por scripts y reportes. |
| `R/etiquetas.R` | Diccionarios de países y ánimo, y género y país de cada artista. |
| `R/letras.R` | Idioma, separación en palabras, sentimiento y nombres de los temas. |
| `R/modelos_estables.R` | LDA congelado para temas y playlists: lo nuevo se clasifica sin mover los temas. |
| `R/acm.R` | Análisis de correspondencias múltiples de los artistas. |
| `R/imagenes.R` | Fotos y portadas desde Deezer. |
| `R/visual.R` | Tablas, gráficos interactivos, navegación entre páginas y `redondear()` (cifras con el 0,5 hacia arriba). |
| `R/estilo_graficos.R` | Paleta, tema de los gráficos y formatos de cifras, compartidos por los reportes. |
| `R/rafagas.R` | Ráfagas de Kleinberg (temporadas de obsesión), para el reporte general y el mensual. |

## Qué hay en los reportes

**General:** parte con un mapa de una tarjeta por sección y, bajo cada título, su idea principal ("En corto"); la teoría y el laboratorio quedan plegados a un clic. Contiene perfil musical, transiciones entre géneros, popularidad y huella en Last.fm, línea de tiempo (con tendencia, estaciones y pronóstico), ritmo (franjas, sesiones, aperturas y cierres, discos o canciones, y qué tan predecibles son mis sesiones), artistas y discos, exploración y omnivorismo (con descubrimientos a igual esfuerzo), genealogía de descubrimientos, momentos (estaciones y pandemia), ánimo musical (con mis modos de escucha, según un modelo oculto de Markov), clima, eras musicales, etapas de mi vida (las eras por etapa, si se me cierra el gusto, la edad de la música y el pico de reminiscencia, sin mostrar mi edad), laboratorio (mapa de artistas con artist2vec, playlists ocultas, supervivencia y clasificación), letras (idioma, palabras, temas, y letra frente a sonido), lectura psicológica, obsesiones (con temporadas de obsesión detectadas como ráfagas), flechazos, reencuentros, hitos y explorador de artistas.

**Mensual:** lo mejor del mes, la comparación con los dos meses anteriores (cifras lado a lado, descubrimientos que se quedaron y obsesiones del mes), artistas, discos, canciones y descubrimientos, géneros y países, ritmo, día a día y una comparación del mes con toda mi historia.

## Uso

1. Crear `.Renviron` en la raíz con `LASTFM_API_KEY=...` y `LASTFM_USER=...` (API key en https://www.last.fm/api/account/create). Desde el 01-12-2026 Last.fm exige que el dueño de la clave tenga Last.fm Pro para leer datos de la API (error 33); sin Pro, las escuchas y las etiquetas no se actualizan y la descarga lo registra sin reintentar.
2. Instalar `pacman`: los demás paquetes se cargan, y se instalan si faltan, con `pacman::p_load`.
3. Correr `actualizar.bat`, solo las descargas con `bash scripts/descargar_todo.sh`, o los pasos por separado:
   ```
   Rscript scripts/00.descargar_escuchas.R
   Rscript scripts/02.descargar_tags.R
   Rscript scripts/03.descargar_letras.R
   Rscript scripts/04.descargar_clima.R
   quarto render reportes_qmd/07.analisis_escuchas.qmd
   quarto render reportes_qmd/11.letras.qmd
   Rscript scripts/08.generar_reporte_mensual.R [AAAA-MM]
   quarto render reportes_qmd/09.metodologia.qmd
   ```

## Actualización

- **Mensual automática:** la tarea **"Last.fm escuchas"** del Programador de tareas de Windows corre `actualizar.bat` el día 1 de cada mes a las 10:00, o en cuanto se prenda el computador si ese día estaba apagado. El log queda en `data/logs/actualizacion.log`.
- **Corrida completa:** `scripts/flujo_nocturno.sh` agrega una pausa para revisar datos y textos antes de publicar. El log queda en `data/logs/noche.log`.
- **Candado:** `data/flujo.lock` impide que los dos flujos corran a la vez.
- **Modelos:** los temas y playlists solo se reentrenan si lo nuevo supera el 15 % o con `--reentrenar`, y en ese caso hay que revisar sus textos.

El detalle está en `docs_proyecto/FLUJO_DE_TRABAJO.txt`.
