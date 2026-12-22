install.packages("jsonlite")
library(jsonlite)


dat.1 <- fromJSON("../data/tema1/students.json")
dat.2 <- fromJSON("../data/tema1/student-courses.json")



install.packages('curl')
library(curl)
# Yahoo cerró la dirección del vídeo (error 404). Frankfurter publica los cambios del BCE, sin clave
url <- "https://api.frankfurter.dev/v1/latest?base=USD"
currencies <- fromJSON(url)

currency.data <- data.frame(name = paste0("USD/", names(currencies$rates)),
                            price = unlist(currencies$rates))


head(dat.1, 3)
dat.1$Email

currency.data[1:5,1:2]
dat.1[c(2,5,8),]
dat.1[,c(2,5)]

head(dat.2,3)
