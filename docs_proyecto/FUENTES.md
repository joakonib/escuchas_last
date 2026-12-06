# Fuentes

Maestro de fuentes del proyecto: de dónde salen los datos y en qué se basan los análisis.
Se actualiza cada vez que se agrega una fuente nueva.

## Datos

| Fuente | Qué se obtiene | Dónde se usa |
|---|---|---|
| [API de Last.fm](https://www.last.fm/api) — `user.getRecentTracks` | Historial completo de escuchas (fecha, artista, canción, álbum) | `00.descargar_escuchas.R` → `data/escuchas.parquet` |
| [API de Last.fm](https://www.last.fm/api) — `artist.getTopTags` | Hasta 30 etiquetas por artista, con su peso (géneros, países, ánimo) | `02.descargar_tags.R` → `data/tags_artistas.parquet` |
| [API de Last.fm](https://www.last.fm/api) — `artist.getInfo` | Oyentes y reproducciones globales de cada artista | `02.descargar_tags.R` → `data/info_artistas.parquet` |
| [Letras.com](https://www.letras.com), [Musica.com](https://www.musica.com), [Genius](https://genius.com) (búsqueda en el navegador), [Metal Kingdom](https://www.metalkingdom.net), [Dark Lyrics](http://www.darklyrics.com), el Bandcamp de cada banda y letras aportadas por Joaquín en `input/letras_por_revisar.xlsx` | Letras de las canciones más escuchadas que LRCLIB no tiene | `03.1.sumar_letras_web.R`, desde `data/letras_web.json` → `data/letras.parquet` (fuente `web`) |
| [API pública de Deezer](https://developers.deezer.com/api) — `search/artist`, `search/album` | Fotos de artistas y portadas de discos (solo coincidencias exactas de nombre) | `R/imagenes.R` → `data/imagenes/` |
| Datos de la cuenta de Spotify (`StreamingHistory_music_*`, 15-10-2025 al 30-10-2026) | Cada reproducción del último año: fin al minuto (UTC), artista, canción y milisegundos escuchados | `R/datos.R` → `leer_spotify()`; `01.1.consolidar_escuchas.R` la cruza con Last.fm y rellena sus huecos → `data/escuchas_consolidadas.parquet` |
| Historial ampliado de Spotify (*pendiente*) | Todo el historial, con hora al segundo | Rellenar huecos de años anteriores |
| [API de MusicBrainz](https://musicbrainz.org/doc/MusicBrainz_API) — `release` (con `release-groups`) y búsqueda de `release-group` | Año del primer lanzamiento de cada disco con 3 escuchas o más | `04.2.descargar_lanzamientos.R` → `data/lanzamientos.parquet`; reporte general, sección "Mi música y las etapas de mi vida" |

## Marcos de análisis

| Fuente | Qué se toma | Dónde se usa |
|---|---|---|
| [Tourmaline](https://next.tangled.org/ewancroft.uk/tourmaline) | Idea de un índice de nicho según la popularidad del artista | Sección "¿Qué tan de nicho es lo que escucho?" |
| [Puntaje de eclecticismo en Last.fm](https://www.spudart.org/blog/what-is-your-eclectic-score/amp/) | Idea de medir diversidad del gusto | Tabla "Diversidad por año" |
| Rentfrow, Goldberg y Levitin (2011); [Kosinski y otros (2012), replicación del modelo MUSIC](https://www.gsb.stanford.edu/index%2Ephp/node/428616) | Cinco dimensiones de preferencia musical: Mellow, Unpretentious, Sophisticated, Intense, Contemporary | Sección "Mis gustos según el modelo MUSIC" |
| [Russell (1980), modelo circunflejo del afecto](https://doi.org/10.1037/h0077714) | Ubicar emociones en dos ejes: valencia y activación (energía) | Sección "Mi ánimo musical" |
| Rentfrow y Gosling (2003), *The do re mi's of everyday life*, Journal of Personality and Social Psychology | Relación entre dimensiones de preferencia musical y rasgos de personalidad | Sección "Lectura psicológica" |
| North (2008), estudio de Heriot-Watt University sobre gusto musical y personalidad | Rasgos asociados a fans de metal y de música clásica | Sección "Lectura psicológica" |
| Vuoskoski, Thompson, McIlwain y Eerola (2012), *Who enjoys listening to sad music and why?*, Music Perception | Quienes disfrutan la música triste puntúan más alto en empatía y apertura | Sección "Lectura psicológica" |
| Sharman y Dingle (2015), *Extreme metal music and anger processing*, Frontiers in Human Neuroscience | Escuchar música extrema tras enojarse ayuda a regular la rabia | Sección "Lectura psicológica" |
| Encuesta de Deezer (2018) sobre la edad en que se deja de descubrir música | En promedio, alrededor de los 30 años | Sección "Lectura psicológica" |

| Bourdieu (1979), *La distinción* | El gusto como marca social y el análisis de correspondencias como "espacio de los gustos" | Laboratorio: "El espacio de mis gustos" |
| Peterson (1992); Peterson y Kern (1996), *Changing highbrow taste: from snob to omnivore*, American Sociological Review | El omnívoro cultural como nuevo signo de distinción | Pestaña "¿Soy omnívoro?" |
| DeNora (2000), *Music in Everyday Life* | La música como "tecnología del yo" para regular el ánimo en la vida cotidiana | Sección "Mi ritmo" |
| Zajonc (1968), efecto de mera exposición; Berlyne (1971), *Aesthetics and Psychobiology* | Repetición y gusto, curva en U invertida | Pestaña "En loop" |
| Krumhansl y Zupnick (2013), *Cascading reminiscence bumps in popular music*, Psychological Science | Pico de reminiscencia musical | Pestaña "Ranking año a año" |
| Arnett (2000), *Emerging adulthood*, American Psychologist; Bonneville-Roussy, Rentfrow, Xu y Potter (2013), *Music through the ages*, Journal of Personality and Social Psychology | La adultez emergente como etapa de exploración y la apertura musical que se asienta con la edad | Reporte general: "Las eras en mi vida" y "¿Se me cierra el gusto?" |
| Grimm (1987), *CONISS: a FORTRAN 77 program for stratigraphically constrained cluster analysis*, Computers & Geosciences | Clustering jerárquico con restricción de contigüidad (Ward) | Sección "Mis eras musicales" |
| Blei, Ng y Jordan (2003), *Latent Dirichlet Allocation*, Journal of Machine Learning Research | Modelo de tópicos | Laboratorio: "Playlists ocultas" (y respaldo de los temas de las letras) |
| Grootendorst (2022), *BERTopic: Neural topic modeling with a class-based TF-IDF procedure*, arXiv:2203.05794 | Enfoque de temas por significado: embeddings, reducción, agrupación y c-TF-IDF | Temas de las letras (`R/temas_semanticos.R`) |
| Reimers y Gurevych (2019; 2020), *Sentence-BERT* y *Making monolingual sentence embeddings multilingual using knowledge distillation*, EMNLP | Modelo `paraphrase-multilingual-MiniLM-L12-v2` (sentence-transformers) | Embeddings de las letras (`03.2.embeddings_letras.py`, Python) |
| McInnes, Healy y Melville (2018), *UMAP: Uniform Manifold Approximation and Projection*, arXiv:1802.03426 (`uwot`) | Reducción de los embeddings a 5 dimensiones | Temas de las letras |
| MacQueen (1967); Hartigan y Wong (1979), k-means | Agrupación de las letras en 10 temas | Temas de las letras |
| Detectores de idioma de Google, CLD3 y CLD2 (paquetes `cld3` y `cld2`) | Idioma de cada letra (otro idioma solo si ambos coinciden) | Sección "¿Canto en español o en inglés?" |
| Chen y Guestrin (2016), *XGBoost*, KDD | Gradient boosting, ajustado con validación cruzada agrupada por artista | Laboratorio: "¿Puede una máquina adivinar cuándo escucho?" |
| Shannon (1948); número efectivo de categorías (exponencial de la entropía) | Medida de diversidad de géneros | Pestaña "¿Soy omnívoro?" |
| Hothorn, Hornik y Zeileis (2006), *Unbiased Recursive Partitioning: A Conditional Inference Framework*, Journal of Computational and Graphical Statistics (`partykit`) | Árbol de inferencia condicional | Laboratorio: "¿Puede una máquina adivinar cuándo escucho?" |
| Venables y Ripley (2002), *Modern Applied Statistics with S* (`nnet`) | Regresión logística multinomial | Laboratorio: "¿Puede una máquina adivinar cuándo escucho?" |
| Breiman (2001), *Random Forests*, Machine Learning; Wright y Ziegler (2017), *ranger*, Journal of Statistical Software | Random forest | Laboratorio: "¿Puede una máquina adivinar cuándo escucho?" |
| Friedman (2001), *Greedy Function Approximation: A Gradient Boosting Machine*, Annals of Statistics; Chen y Guestrin (2016), *XGBoost* | Gradient boosting | Laboratorio: "¿Puede una máquina adivinar cuándo escucho?" |
| [LRCLIB](https://lrclib.net) | Letras de las canciones más escuchadas (solo análisis local; el reporte muestra palabras y tópicos agregados) | `03.descargar_letras.R` → `data/letras.parquet` |
| [lyrics.ovh](https://lyrics.ovh) | Letras de las canciones que LRCLIB no tiene, en la tercera pasada (22-11-2026) | `03.descargar_letras.R` → `data/letras.parquet` (fuente `ovh`) |
| [Sitio de Tenemos Explosivos](https://tenemosexplosivos.com/letras/) | Letras de la banda (de cada canción se toma la letra y no la introducción que la acompaña), copiadas desde el navegador al portapapeles y de ahí a `data/letras_web.json` (22-11-2026) | `03.1.sumar_letras_web.R` → `data/letras.parquet` (fuente `web`) |
| [ReccoBeats](https://reccobeats.com), API de características de audio | Valencia, energía, bailabilidad, tempo y otras medidas del audio, por identificador de Spotify (reemplazo de las de Spotify, cerradas en noviembre de 2024) | `04.1.descargar_audio.R` → `data/audio.parquet`; pestaña "¿Las etiquetas aciertan?" |
| Morris (2017), *Are Pop Lyrics Getting More Repetitive?*, The Pudding | Repetición de las letras medida por compresión (LZ77/gzip) | Pestaña "¿Qué tan repetitivas son?" |
| Matteson y James (2014), *A Nonparametric Approach for Multiple Change Point Analysis of Multivariate Data*, JASA (`ecp`) | Puntos de cambio E-Divisive en la mezcla mensual de géneros | Pestaña "¿Coinciden con otro método?" (eras) |
| Blondel, Guillaume, Lambiotte y Lefebvre (2008), *Fast unfolding of communities in large networks*, J. Stat. Mech.; Fruchterman y Reingold (1991) (`igraph`) | Comunidades de artistas que suenan en la misma sesión (Louvain) y su dibujo | Pestaña "Quiénes suenan juntos" |
| Benson, Kumar y Tomkins (2016), *Modeling User Consumption Sequences*, WWW | Intervalos que crecen antes de abandonar algo (aburrimiento) | Pestaña "Antes del adiós" |
| Anderson y Schooler (1991), *Reflections of the Environment in Memory*, Psychological Science; Reiter-Haas y otros (2021), *Predicting Music Relistening Behavior Using the ACT-R Framework*, RecSys | Activación de nivel base (ACT-R) para predecir a quién vuelvo | Pestaña "¿A quién vuelvo?" |
| Trabajos de Deezer sobre la mezcla de canciones conocidas y nuevas en una sesión (RecSys 2025, [arXiv 2507.17356](https://arxiv.org/abs/2507.17356)) | Medir lo conocido y lo nuevo dentro de cada sesión | Pestaña "Dentro de cada sesión" |
| Mohammad y Turney (2013), *Crowdsourcing a Word-Emotion Association Lexicon*, Computational Intelligence (léxico NRC, paquete `syuzhet`); Plutchik (1980), *Emotion: A Psychoevolutionary Synthesis* | Las ocho emociones básicas de cada palabra (alegría, tristeza, rabia, miedo, confianza, asco, sorpresa y anticipación) | Reporte de letras: emociones por año y era, y letras según la hora y el clima (`R/letras_profundo.R`) |
| Pennebaker (2011), *The Secret Life of Pronouns*; Tausczik y Pennebaker (2010), *The Psychological Meaning of Words: LIWC and Computerized Text Analysis Methods*, Journal of Language and Social Psychology | Los pronombres como marcadores de foco (yo, tú, nosotros, ellos); listas propias en español e inglés al estilo del LIWC | Reporte de letras: "Yo, tú, nosotros" |
| McCarthy y Jarvis (2010), *MTLD, vocd-D, and HD-D: A validation study of sophisticated approaches to lexical diversity assessment*, Behavior Research Methods | Riqueza del vocabulario que no depende del largo del texto (MTLD, umbral 0,72) | Reporte de letras: riqueza del vocabulario (implementación propia en `R/letras_profundo.R`) |
| Reimers y Gurevych (2019; 2020), modelo `paraphrase-multilingual-MiniLM-L12-v2`; McInnes, Healy y Melville (2018), UMAP (`uwot`) | Vectores de significado de las letras y de las ideas ancla, y su reducción a un plano | Reporte de letras: mapa de significados e ideas guiadas (`03.4.embeddings_anclas.py`, `scripts/anclas_letras.csv`) |
| Matteson y James (2014), E-Divisive (`ecp`) | Puntos de cambio sobre los centroides mensuales de significado, comparados con las eras | Reporte de letras: deriva del significado |
| Mantel (1967), *The detection of disease clustering and a generalized regression approach*, Cancer Research | Comparar dos matrices de similitud (letra y etiquetas) con la correlación de todos sus pares | Reporte de letras: artistas parecidos por letra y por sonido |
| Regresión con efectos fijos (comparación dentro de cada artista) | Qué rasgos de la letra se asocian a escuchar más una canción, descontando el gusto por el artista | Reporte de letras: letras que enganchan |
| Shannon (1948), *A Mathematical Theory of Communication*, Bell System Technical Journal; Song, Qu, Blumm y Barabási (2010), *Limits of Predictability in Human Mobility*, Science | Entropía y entropía condicional como medida de cuán predecible es una secuencia; cadena de Markov de primer orden | Reporte general: "¿Qué tan predecible soy?" (Mi ritmo) |
| Sanders (1968), *Marine benthic diversity*, American Naturalist; Hurlbert (1971), *The nonconcept of species diversity*, Ecology; Gotelli y Colwell (2001), *Quantifying biodiversity*, Ecology Letters | Rarefacción: especies (artistas) esperadas en una muestra de igual tamaño | Reporte general: "Descubrir a igual esfuerzo" (Explorar o volver) |
| Cleveland, Cleveland, McRae y Terpenning (1990), *STL: A Seasonal-Trend Decomposition Procedure Based on Loess*, Journal of Official Statistics; Wang, Smith y Hyndman (2006), *Characteristic-based clustering for time series data*, Data Mining and Knowledge Discovery; Holt (1957) y Winters (1960) | Descomposición en tendencia, estacionalidad y resto; fuerza de cada componente; pronóstico con suavizamiento exponencial | Reporte general: "Tendencia y estaciones" (La línea de tiempo) |
| Harris (1954), *Distributional structure*, Word; Mikolov y otros (2013), *Distributed representations of words and phrases*, NeurIPS; Levy y Goldberg (2014), *Neural word embedding as implicit matrix factorization*, NeurIPS; Barkan y Koenigstein (2016), *Item2vec*, IEEE MLSP; McInnes, Healy y Melville (2018), UMAP | Vectores de artistas a partir de la co-escucha en sesión (PPMI + SVD, equivalente a word2vec) y su mapa en un plano | Reporte general: "Mi mapa de artistas" (Laboratorio), en reemplazo del ACM |
| Kleinberg (2003), *Bursty and hierarchical structure in streams*, Data Mining and Knowledge Discovery | Detección de ráfagas con un autómata de dos estados y el algoritmo de Viterbi | Reporte general: "Temporadas de obsesión" (Obsesiones y amores olvidados) |
| Cox (1972), *Regression models and life-tables*, JRSS B; Grambsch y Therneau (1994), prueba de riesgos proporcionales; Hosmer, Lemeshow y Sturdivant (2013), *Applied Logistic Regression* | Modelo de Cox para la permanencia de un artista y regresión logística para la exploración en una sesión | Reporte general: "¿Cuánto dura un amor musical?" (Laboratorio) y "¿Qué me empuja a explorar?" |
| Rabiner (1989), *A tutorial on hidden Markov models*, Proceedings of the IEEE; Visser y Speekenbrink (2010), *depmixS4*, Journal of Statistical Software; Schwarz (1978), *Estimating the dimension of a model*, Annals of Statistics | Modelo oculto de Markov gaussiano sobre las sesiones; número de estados con BIC | Reporte general: "Mis modos de escucha" (Mi ánimo musical) |
| Wagner, Soumerai, Zhang y Ross-Degnan (2002), *Segmented regression analysis of interrupted time series studies in medication use research*, Journal of Clinical Pharmacy and Therapeutics; Bernal, Cummins y Gasparrini (2017), *Interrupted time series regression for the evaluation of public health interventions: a tutorial*, International Journal of Epidemiology | Serie de tiempo interrumpida: regresión segmentada con salto de nivel y cambio de pendiente, con errores AR(1) | Reporte general: "El estallido social" (Momentos) |
| Eyerman y Jamison (1998), *Music and Social Movements: Mobilizing Traditions in the Twentieth Century*, Cambridge University Press | Las protestas reactivan canciones y escenas locales | Reporte general: "El estallido social" (Momentos) |
| Wixted y Ebbesen (1991), *On the form of forgetting*, Psychological Science; Crane y Sornette (2008), *Robust dynamic classes revealed by measuring the response function of a social system*, PNAS | Ley de potencia frente a exponencial en el olvido y en la atención | Reporte general: "La vida de un disco" (Obsesiones) |
| Hirt, Zillmann, Erickson y Kennedy (1992), *Costs and benefits of allegiance: changes in fans' self-ascribed competencies after team victory versus defeat*, Journal of Personality and Social Psychology | El ánimo de los hinchas tras un triunfo del equipo propio | Reporte general: "Cuando Colo-Colo sale campeón" (Momentos), estudio de eventos con prueba de placebo |
| Sherrill-Mix y Clarke (2017), `vipor`: *Plot Categorical Data Using Quasirandom Noise and Density Estimates* (paquete de R) | Posición cuasialeatoria de los puntos en un enjambre (beeswarm) | Reporte general: "Cada artista, un punto" (¿Qué tan de nicho?) |

## Cruces

| Fuente | Qué se toma | Dónde se usa |
|---|---|---|
| [Open-Meteo, Historical Weather API](https://open-meteo.com/en/docs/historical-weather-api) | Temperatura media, lluvia y horas de sol diarias de Santiago | Sección "La música y el clima"; reporte de letras: letras según el clima |
| Léxico NRC (Mohammad y Turney, 2013), vía paquete `syuzhet` | Palabras positivas y negativas en inglés y español | Pestaña "Lo que dice y cómo suena" |

## Estilo de los textos

| Fuente | Qué se toma | Dónde se usa |
|---|---|---|
| Trabajos propios anteriores a 2025 (tesis, tareas e informes, solo como muestra local) | Rasgos de escritura medidos; no se reproduce su contenido | `ESTILO.md` y `scripts/06.chequear_estilo.R` |

## Contexto

| Fuente | Qué se toma | Dónde se usa |
|---|---|---|
| Estado de excepción constitucional de catástrofe en Chile (18-03-2020 al 30-09-2021) | Fechas del período "pandemia" | Sección "Antes, durante y después de la pandemia" |
| Estallido social en Chile (18-10-2019) | Fecha del corte de la serie interrumpida | Pestaña "El estallido social" |
| [Wikipedia, Colo-Colo](https://es.wikipedia.org/wiki/Club_Social_y_Deportivo_Colo-Colo) y artículos de cada torneo | Fecha en que se aseguró cada título de liga dentro del historial (13-04-2014, 09-12-2017, 23-10-2022 y 10-11-2024) | Pestaña "Cuando Colo-Colo sale campeón" |

## Decisiones propias (no vienen de una fuente)

- Diccionarios que asignan etiquetas a países, a dimensiones MUSIC y a valencia/energía.
- Duración promedio de 3,5 minutos por canción para estimar horas.
- Número de eras (k = 5) en el análisis de clusters.
- Cobertura: etiquetas y oyentes de todos los artistas (tope de 5.000; 3.282 al 08-11-2026) y letras de las canciones con 3 escuchas o más.
- Tope de 30 s por consulta a LRCLIB, con reintento: sin él, una conexión que el servidor dejó abierta congeló la descarga (24-10-2026).

## Portada (`docs/index.html`)

| Fuente | Qué se toma | Dónde se usa |
|---|---|---|
| `proyecto_cv/datos/cv.yml` (mi CV) | Perfil breve y enlace a LinkedIn (sin teléfono ni correo, porque la página es pública) | Sección «Sobre mí» |
| Foto propia de Ciro (`ciro_tatu1.jpg`) | Imagen de la portada | `docs/img/joako_ciro.jpg` |
| Ilustraciones de Ciro (stickers generados con IA a partir de fotos propias; originales en `input/ciro_ilustraciones/`, prompt en `input/ciro_prompts/prompt_ciro.md`) | Mascota: natural, metalero, post-punk, rapero, encuestador, con café y camisa hawaiana, hardcore, Ozzy, con audífonos, ingeniero del flujo, detective de letras y, desde el 22-11-2026, bajo la lluvia, crooner, cumbiero, explorador, hincha de Colo-Colo (con el escudo del club; único con azul), torre de cassettes (línea de tiempo) y bajo la neblina de amplificadores (ánimo). Las nuevas se hicieron con Gemini a partir de las fotos de `input/ciro_referencias/` y de las ilustraciones anteriores como referencia de estilo, revisando cada una contra las fotos. Fondo quitado y azules pasados a verde con `scripts/ciro_sin_fondo.py` (opción `fondo-blanco` para las de fondo blanco liso y `contorno=N` cuando el borde blanco no se distingue del fondo; prompts en `input/ciro_prompts/prompt_ciro_lote3.md`) | `assets/ciro/` (saludos y secciones de los reportes) y `docs/img/` (portada) |
| Skill de visualización de datos (dataviz) de Claude Code | Validación de la paleta para daltonismo y contraste; separación blanca de 1,5 px entre barras | `R/visual.R` (`interactivo()`) |

## Diseño y accesibilidad

| Fuente | Qué se toma | Dónde se usa |
|---|---|---|
| W3C, [WCAG 2.2](https://www.w3.org/TR/WCAG22/), aprobada como norma [ISO/IEC 40500:2025](https://www.w3.org/WAI/news/2025-10-21/wcag22-iso) | Nivel AA: contraste de texto 4,5:1 y de controles 3:1 (1.4.3, 1.4.11), texto alternativo en imágenes (1.1.1), reflujo sin deslizar de lado a 320 px (1.4.10), saltar al contenido (2.4.1), foco no tapado (2.4.11), controles de al menos 24×24 px (2.5.8), idioma de la página (3.1.1) | `assets/estilo.css`, `assets/saltar.html`, `R/visual.R`, portada y los tres reportes |
| Guía de herramientas (`docs_proyecto/GUIA_HERRAMIENTAS.html`, local) | Herramientas y criterios del flujo de render: /dataviz, verificación de cifras antes de publicar, revisión de código, revisar en el navegador | Todo el flujo (ver `docs_proyecto/FLUJO_DE_TRABAJO.txt`) |
