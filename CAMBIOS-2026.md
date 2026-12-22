# Cambios de la rama `update-2026`

> Esta rama es el mismo curso —Curso completo de Machine Learning: Data Science con RStudio—, con el código
> adaptado a R y los paquetes de hoy (R 4.6.2, caret 7.1, igraph 2.3, sf 1.1, sp 2.2, ggplot2 4.0; diciembre
> de 2026). La rama principal sigue exactamente como en el vídeo.

> **Cómo se ha comprobado (diciembre de 2026).** Cada script se ha ejecutado línea a línea con R 4.6.2, desde la
> carpeta `scripts/` (por eso leen `../data/…`). De los 94 scripts de los temas 1 a 12 y los dos primeros del 13,
> 91 terminan sin ningún error. Los de MySQL, MongoDB y Spark se han probado aparte, contra MySQL 8.4, MongoDB 8 y
> Spark 4.3, también sin errores. Las cinco aplicaciones de Shiny arrancan.
>
> **Lo que sigue sin funcionar tal cual:**
> - `tema2/02`: una línea falla a propósito, como en el vídeo.
> - `tema7/08` (mapas de fondo): Stadia Maps pide una clave gratuita, `register_stadiamaps()`. No se ha probado.
> - `tema8/05` (mxnet): el proyecto se retiró en 2023. En su lugar, `tema8/05b-image-recognition-torch.R`, probado
>   en Linux x86; en Mac y en Windows no se ha comprobado.
> - Las llamadas a las API de Meetup y Twitter: ya no existen como entonces. Los scripts parten de los datos que se
>   guardaron en `data/tema9`.
> - `tema13/03` y `tema13/06` necesitan el conector de MySQL 9.5.0: descarga `mysql-connector-j-9.5.0.jar` de
>   [Maven Central](https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/9.5.0/) y déjalo en `lib/`.
> - `ShinyMarkdown.Rmd` compila, pero sin la captura de la aplicación (necesita PhantomJS).

## Qué ha cambiado y por qué

### Paquetes retirados de CRAN

- **`maptools` y `rgdal`** (tema 12, mapas) se retiraron de CRAN en 2023. Se cambian solo las líneas que los usaban
  y todo lo demás (los objetos de `sp`, `spplot`…) sigue como en el vídeo:
  - `readOGR(carpeta, capa)` → `as(sf::st_read(carpeta, capa, stringsAsFactors = TRUE), "Spatial")`.
  - `map2SpatialPolygons(nj.map, IDs = nj.county, …)` →
    `spChFIDs(as(sf::st_geometry(sf::st_as_sf(nj.map)), "Spatial"), nj.county)`.
  - `spCbind(nj.spdf, pop.density)` → `nj.spdf$pop.density <- pop.density`.
- **`dummies`** (tema 1, variables dummy) se retiró de CRAN y no funciona con R 4.3 o posterior. Lo sustituye
  `fastDummies`: `dummy.data.frame(students, sep = ".")` → `dummy_cols(students, remove_selected_columns = TRUE)`.
  Salen las mismas columnas, con otro nombre (`State_NJ` en vez de `State.NJ`) y al final de la tabla.

### R y paquetes

- **R 4.0: `read.csv()` ya no convierte el texto en factores.** `boxplot(auto)` (tema 2, gráficos) fallaba con la
  columna de texto `car_name`; la lectura lleva ahora `stringsAsFactors = TRUE`, como hacía R cuando se grabó.
- **`sample()` cambió en R 3.6**, así que `set.seed(2018)` ya no elige las mismas filas que en el vídeo. El árbol de
  clasificación (tema 3) sale distinto y su tabla `cptable` tiene menos filas: la poda usaba la fila 8, que ya no
  existe, y ahora usa la penúltima. Los dos árboles son válidos. Si quieres las filas del vídeo, ejecuta antes
  `RNGkind(sample.kind = "Rounding")`.
- **igraph 2:** `graph.incidence()` ya no acepta un `data.frame` (tema 9, grafo bipartito):
  `graph.incidence(as.matrix(membership))`.

### Servicios y paquetes que ya no están

- **Tema 1, JSON:** la dirección de divisas de Yahoo da error 404. Se usa `api.frankfurter.dev` (cambios del Banco
  Central Europeo), sin clave.
- **Tema 3, sentimiento:** `twitteR` y `sentiment` no se instalan. Se usan textos de ejemplo y `syuzhet`.
- **Tema 4, KNN:** `dummies` → `fastDummies`.
- **Tema 8, tarjetas:** `DMwR` → `themis::smote()`. El fichero comprimido se lee sin descomprimirlo.
- **Tema 12, Chicago:** el fichero completo no está en el repositorio; se usa `chicago-crime.csv` y el contorno de
  `maps`.
- **Tema 13:** `RMongo` → `mongolite`; SparkR ya no está en CRAN y se carga desde la carpeta de Spark, que se instala
  con `sparklyr::spark_install(version = "4.3")` y pide Java 17 o posterior.
- **Claves:** los scripts ya no llevan claves escritas. Ponlas en tu fichero `.Renviron` y léelas con
  `Sys.getenv()`.

### Código que se ejecutaba, pero no hacía lo que se explica

- `tema1/12`: borraba la columna `rad` antes de imputarla.
- `tema1/13`: el estado se tomaba del número de fila y no de la columna `X`.
- `tema3/02`: las puntuaciones del ACP salen de `acp$x`.
- `tema3/07`: la matriz de confusión de Bayes estaba traspuesta.
- `tema4/04`: el bagging usaba las filas de otra tabla (`education`), y el boosting se medía con los mismos datos con
  los que se entrena. Ahora se vuelve a partir Boston y los dos se validan aparte.
- `tema5/01`: la distancia incluía el nombre del país.
- `tema6/03` y `tema6/04`: sobraba un mes en el retardo, y la estacionalidad se resta antes de deshacer el logaritmo.
- `tema7/10`: la dosis tiene que ser un factor para que salgan tres cajas.
- `tema8/02`: el recomendador elegía el grupo de número más alto, no el mejor valorado, y volvía a recomendar
  películas ya vistas.
- `tema9/03`: el grosor de la arista usa ahora su peso.
- `tema10`: `intro-markdown.Rmd` compila también a Word y PDF, y dos aplicaciones de Shiny cargan ya los datos
  `auto` y `mtcars`.
- `tema13/06`: el recomendador de Spark se entrenaba con los datos de prueba.

### Otras correcciones

- `../data/tema6/INFY-monthly.csv` → `infy-monthly.csv` (tema 6, series temporales), que es como se llama el
  fichero: en Mac y Windows da igual mayúsculas que minúsculas, en Linux no.
- **Caché de knitr subida al repositorio** (`scripts/tema10/intro-markdown_cache`): se ha borrado; RStudio la vuelve
  a crear.

Si te sale el aviso de que una función está *deprecated* (por ejemplo `graph.incidence()`, hoy
`graph_from_biadjacency_matrix()`), el código sigue funcionando: son avisos amarillos.
