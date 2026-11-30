remove(list=ls())

# 0. Cargo paquetes ------
pacman::p_load(tidyverse, httr2)
source("R/datos.R")

# 1. Discos a consultar ------
#### discos con 3 escuchas o más (cubren ~97% de las escuchas); incremental: solo los que faltan
archivo <- "data/lanzamientos.parquet"
MIN_ESCUCHAS <- 3

discos <- leer_escuchas() %>%
  filter(!is.na(album), album != "") %>%
  group_by(artista, album) %>%
  summarise(escuchas = n(), mbid = first(na.omit(na_if(mbid_album, ""))), .groups = "drop") %>%
  filter(escuchas >= MIN_ESCUCHAS) %>%
  arrange(desc(escuchas))

previo <- if (file.exists(archivo)) leer_parquet(archivo) else NULL
pendientes <- if (is.null(previo)) discos else anti_join(discos, previo, by = c("artista", "album"))
message("Discos con ", MIN_ESCUCHAS, " escuchas o más: ", nrow(discos), " | por consultar: ", nrow(pendientes))

# 2. Consultas a MusicBrainz ------
#### una consulta por segundo (regla de MusicBrainz) y un User-Agent genérico
normalizar <- function(x) str_to_lower(stringi::stri_trans_general(x, "Latin-ASCII")) %>% str_remove_all("[^a-z0-9]")
#### título sin "(Deluxe)", "- Remastered 2011" ni similares, para la búsqueda
limpiar_titulo <- function(x) x %>%
  str_remove("\\s*[\\(\\[][^\\)\\]]*(deluxe|remaster|edition|edición|expanded|anniversary|version|versión)[^\\)\\]]*[\\)\\]]") %>%
  str_remove("\\s+-\\s+.*(remaster|edition|edición|deluxe|version|versión).*$") %>%
  str_squish()

#### espera solo lo que falta para completar un segundo desde la consulta anterior (la demora de la respuesta cuenta)
ultima_consulta <- Sys.time() - 2
consultar <- function(url) {
  espera <- 1.05 - as.numeric(difftime(Sys.time(), ultima_consulta, units = "secs"))
  if (espera > 0) Sys.sleep(espera)
  ultima_consulta <<- Sys.time()
  tryCatch(
    request(url) %>%
      req_user_agent("escuchas-last/1.0") %>%
      req_timeout(30) %>%
      req_retry(max_tries = 3, backoff = function(i) 5 * i) %>%
      req_perform() %>%
      resp_body_json(simplifyVector = FALSE)
    ,error = function(e) NULL)
}

anio_de <- function(fecha) suppressWarnings(as.integer(substr(fecha %||% "", 1, 4)))

#### con mbid: el grupo de lanzamiento trae la fecha del primer lanzamiento (no la de una reedición)
por_mbid <- function(mbid) {
  r <- consultar(paste0("https://musicbrainz.org/ws/2/release/", mbid, "?inc=release-groups&fmt=json"))
  if (is.null(r)) return(NA_integer_)
  anio_de(r$`release-group`$`first-release-date` %||% r$date)
}

#### sin mbid (o si el mbid no trae fecha): búsqueda por artista y título, con coincidencia exacta normalizada
por_busqueda <- function(artista, album) {
  titulo <- limpiar_titulo(album)
  consulta <- sprintf('releasegroup:"%s" AND artist:"%s"', str_replace_all(titulo, '"', ""), str_replace_all(artista, '"', ""))
  r <- consultar(paste0("https://musicbrainz.org/ws/2/release-group/?fmt=json&limit=5&query=", URLencode(consulta, reserved = TRUE)))
  if (is.null(r) || !length(r$`release-groups`)) return(NA_integer_)
  calza <- keep(r$`release-groups`, function(g) {
    normalizar(g$title) == normalizar(titulo) &&
      any(map_lgl(g$`artist-credit`, ~ normalizar(.x$name %||% .x$artist$name) == normalizar(artista)))
  })
  if (!length(calza)) return(NA_integer_)
  anios <- map_int(calza, ~ anio_de(.x$`first-release-date`) %||% NA_integer_)
  if (all(is.na(anios))) NA_integer_ else min(anios, na.rm = TRUE)
}

# 3. Descarga por lotes de 100, guardando cada lote ------
lotes <- split(pendientes, ceiling(seq_len(nrow(pendientes)) / 100))
iwalk(lotes, function(lote, i) {
  resultado <- lote %>%
    mutate(
      anio_mbid = map_int(mbid, ~ if (is.na(.x)) NA_integer_ else por_mbid(.x))
      ,anio_busqueda = pmap_int(list(artista, album, anio_mbid), function(a, b, m) if (!is.na(m)) NA_integer_ else por_busqueda(a, b))
      ,anio = coalesce(anio_mbid, anio_busqueda)
      ,fuente = case_when(!is.na(anio_mbid) ~ "mbid", !is.na(anio_busqueda) ~ "busqueda", TRUE ~ "sin_dato")
      ,consultado = Sys.Date()
    ) %>%
    select(artista, album, anio, fuente, consultado)
  previo <- if (file.exists(archivo)) leer_parquet(archivo) else NULL
  guardar_parquet(bind_rows(previo, resultado), archivo)
  message(format(Sys.time(), "%H:%M:%S"), " lote ", i, "/", length(lotes), ": ", sum(!is.na(resultado$anio)), " de ", nrow(resultado), " con año")
})

# 4. Resumen ------
if (file.exists(archivo)) {
  l <- leer_parquet(archivo)
  message("Lanzamientos: ", nrow(l), " discos, ", sum(!is.na(l$anio)), " con año (", round(100 * mean(!is.na(l$anio))), "%)")
}
