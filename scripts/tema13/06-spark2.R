Sys.setenv(SPARK_HOME = sparklyr::spark_install_find("4.3")$sparkVersionDir)
library(SparkR, lib.loc = file.path(Sys.getenv("SPARK_HOME"), "R", "lib"))
sparkR.session(sparkConfig = list(spark.driver.extraClassPath = "../lib/mysql-connector-j-9.5.0.jar"))

#Las casas de boston y ejemplo de clasificación


df <- read.df("../data/tema13/boston-housing-logistic.csv",
              "csv", header = "true", inferSchema = "true", 
              na.strings = "NA")
showDF(df, 5)

train.data<- sample(df, FALSE, 0.8)
test.data <- except(df, train.data)

model <- glm(CLASS ~ NOX + DIS + RAD+ TAX + PTRATIO, 
             data = train.data, family = "binomial")
prediction <- predict(model, newData = test.data)
showDF(prediction, 6)


# Sistema de recomendación con bases de datos en MySQL

db.url <- "jdbc:mysql://localhost:3306/RecommendationSystem?useSSL=false&allowPublicKeyRetrieval=true"
df.rates <- read.jdbc(db.url, "RecommendationSystem.Rating",
                      driver = "com.mysql.cj.jdbc.Driver",
                      user = "jb", password = "1234")



install.packages("sparklyr")
library(sparklyr)
sparkR.session.stop()
detach("package:SparkR") # sus funciones tapan las de dplyr


config <- spark_config()
config$`sparklyr.shell.driver-class-path` <- 
  "../lib/mysql-connector-j-9.5.0.jar"

sc <- spark_connect(master = "local",
                    version = "4.3",
                    config = config)

df.rates <- spark_read_jdbc(sc, "Movies_JDBC", options=list(
                            url=db.url,
                            user="jb", 
                            password="1234",
                            dbtable="Rating")
                            )

library(dplyr)
summarise(df.rates, count = n())

train <- sdf_sample(df.rates, 0.7, replacement = F, seed = 2018) # sample_frac() repite el sorteo y mezcla train y test
summarise(train, count = n())

test <- anti_join(df.rates, train)
summarise(test, count = n())

model <- ml_als(train, rating_col = "rating", 
                user_col = "userID", item_col = "movieID",
                max_iter = 5, reg_param = 0.01)

summary(model)

pred <- ml_predict(model, test)
head(pred)

filter(pred, userID == 4344 & prediction > 3)
filter(pred, movieID == 924) %>% 
  summarise(rate = mean(prediction, na.rm = T), count = n())
