#R Google Maps
library(leaflet)

lat <- 39.637492
lon <- 2.644557

# En el vídeo, GetMap() y PlotOnStaticMap() de RgoogleMaps (siguen en CRAN); ggmap, en cambio, pide clave de Google
leaflet() |>
  addTiles() |>
  setView(lng = lon, lat = lat, zoom = 17)

#satellite, roadmap, terrain