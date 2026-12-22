#Heat Map
install.packages(c("ggmap", "maps"))
library(ggmap)
tartu.data <- read.csv("../data/tema7/tartu_housing.csv",
                       sep = ";") 
head(tartu.data)

# Google pide hoy una clave con facturación. Con Stadia Maps basta una cuenta gratuita y guardar
# la clave una vez: register_stadiamaps("TU-CLAVE", write = TRUE)
tartu <- c(left = 26.62, bottom = 58.33, right = 26.82, top = 58.42)
tartu.map <- get_stadiamap(tartu, zoom = 12, maptype = "stamen_toner_lite")
ggmap(tartu.map, extent = "device")+
  geom_point(data = tartu.data, aes(x=lon, y = lat), 
             colour = "red", alpha = 0.12, size = 2)

tartu.map2 <- get_stadiamap(tartu, zoom = 13, maptype = "stamen_toner_lite")
ggmap(tartu.map2, extent = "device")+
  geom_density2d(data = tartu.data, aes(x=lon, y = lat),
                 linewidth = .3)+
  stat_density2d(data = tartu.data, aes(x=lon, y = lat,
                                        fill = after_stat(level),
                                        alpha = after_stat(level)),
                 linewidth = 0.01, bins = 16, geom = "polygon")+
  scale_fill_gradient(low = "green", high = "red") + 
  scale_alpha(range=c(0,0.25), guide = "none")
