#MongoDB
install.packages("mongolite") # rmongodb y RMongo se retiraron de CRAN

# El CSV del vídeo (Kaggle, 1,4 millones de filas) no está en el repositorio: usamos chicago-crime.csv
crimes <- read.csv("../data/tema12/chicago-crime.csv")
crimes$Date <- strptime(crimes$Date, format = "%m/%d/%y %H:%M") |> as.POSIXct()
crimes$Year <- as.integer(format(crimes$Date, "%Y"))
crimes$Hour <- as.integer(format(crimes$Date, "%H"))

library(mongolite)



#Funciones de mongo lite
crime_collection = mongo(collection = "full_crimes", 
                         db = "Chicago")

crime_collection$insert(crimes)

crime_collection$count()
crime_collection$iterate()$one()


#Mongo Lite
crime_collection$count('{ "Hour" : 23 }')

library(dplyr)
crimes <- crime_collection$find('{}', 
                                fields = '{"Hour" : 1, "Year":1}')

crimes %>% group_by(Hour) %>% 
  summarize(Count=n()) %>% arrange(desc(Count)) %>% head(10)

crimes %>% group_by(Year) %>%
  summarize(Count = n()) %>% arrange(desc(Count))


library(ggplot2)
crime_collection$aggregate('[{"$group":{"_id":"$Hour", "Count":{"$sum":1}}}]') %>% na.omit() %>%
  arrange(desc(Count))%>%head(10) %>%
  ggplot(aes(x=reorder(`_id`, Count), y = Count)) +
  geom_bar(stat = "identity", fill="#C678EF")+
  geom_text(aes(label = Count), color = "red")+
  coord_flip() + xlab("Hora del crimen") + ylab("Número de crímenes")


library(maps)
query <- crime_collection$find('{}', '{"_id":0, "Latitude":1, "Longitude":1, "Year":1}')
counts <- as.data.frame(table(round(query$Longitude, 2), round(query$Latitude,2)))

counts$Long <- as.numeric(as.character(counts$Var1))
counts$Lat <- as.numeric(as.character(counts$Var2))
counts$Var1 <- NULL
counts$Var2 <- NULL


chicago <- ggplot() +
  geom_polygon(data = map_data("county", "illinois,cook"), aes(x = long, y = lat, group = group),
               fill = "grey95", colour = "grey60") +
  coord_quickmap(xlim = c(-87.95, -87.5), ylim = c(41.63, 42.05))

chicago +
  geom_tile(data=counts, aes(x=Long, y = Lat, alpha = Freq), fill = "red")+
  ggtitle("Distribución de Crímenes en Chicago")+
  labs(alpha="Número de crímenes") + 
  theme(plot.title = element_text(color = "red", hjust = 0.5))
