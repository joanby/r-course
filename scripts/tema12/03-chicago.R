#Crimenes de Chicago
install.packages(c("ggplot2", "maps"))
library(ggplot2)
library(maps)

crimes <- read.csv("../data/tema12/chicago-crime.csv")

crimes$Date <- strptime(crimes$Date, format = "%m/%d/%y %H:%M")
head(crimes)

# Google pide hoy una clave con facturación: el fondo es el condado de Cook, del paquete maps
chicago <- ggplot() +
  geom_polygon(data = map_data("county", "illinois,cook"), aes(x = long, y = lat, group = group),
               fill = "grey95", colour = "grey60") +
  coord_quickmap(xlim = c(-87.95, -87.5), ylim = c(41.63, 42.05))
chicago +
  geom_point(data = crimes[1:500,], aes(x=Longitude, y = Latitude))


counts <- as.data.frame(table(round(crimes$Longitude,2),
                              round(crimes$Latitude,2)
                              )
                        )
counts$Lon <- as.numeric(as.character(counts$Var1))
counts$Lat <- as.numeric(as.character(counts$Var2))
counts$Var1 <- NULL
counts$Var2 <- NULL

summary(counts)

chicago +
  geom_tile(data = counts, aes(x = Lon, y = Lat, alpha = Freq),
            fill = "red")
