
# SparkR salió de CRAN en 2021 y está obsoleto desde Spark 4.0, pero sigue viniendo dentro de Spark
install.packages("sparklyr")
sparklyr::spark_install(version = "4.3") # hace falta Java 17 o posterior
Sys.setenv(SPARK_HOME = sparklyr::spark_install_find("4.3")$sparkVersionDir)
library(SparkR, lib.loc = file.path(Sys.getenv("SPARK_HOME"), "R", "lib"))
sparkR.session()

iris.df <- createDataFrame(iris)

showDF(iris.df, 5)

sub.iris.df <- select(iris.df, 
                      c("Sepal_Length", "Petal_Length"))  
showDF(sub.iris.df, 5)

library(magrittr)

agr.iris.df <- iris.df %>% groupBy("Species") %>%
  avg("Sepal_Length") %>%
  withColumnRenamed("avg(Sepal_Length)", "Avg_Sepal_Length") %>%
  orderBy("Species")
agr.iris.df$Avg_Sepal_Length <- format_number(agr.iris.df$Avg_Sepal_Length,2)

showDF(agr.iris.df)

createOrReplaceTempView(iris.df, "IrisTable")
collect(sql("SELECT * FROM IrisTable LIMIT 10"))
collect(sql(paste("SELECT Species sp, avg(Sepal_Length) avg_sl, ",
                  "avg(Sepal_Width) avg_sw FROM IrisTable ",
                  "GROUP BY sp ORDER BY avg_sl desc")))



