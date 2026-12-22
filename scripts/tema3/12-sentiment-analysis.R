# twitteR y sentiment ya no se instalan en R 4.x y la API de Twitter de entonces no existe.
# Aquí se usan textos propios y el léxico NRC de syuzhet, que también está en español
install.packages(c("RColorBrewer", "ggplot2", "syuzhet"))
library(syuzhet)

texts <- c("RT @ana: Me encanta este curso de machine learning, es maravilloso http://t.co/abc",
           "Odio cuando el modelo falla, qué desastre y qué tristeza",
           "Hoy he entrenado 3 modelos de clasificación",
           "Tengo miedo de que el servidor se rompa otra vez @soporte",
           "Gran sorpresa: la regresión funciona y el equipo está feliz")

clean.data <- function(text){
  #eliminar re-tweets y @ del texto original
  text = gsub("(RT|VIA)((?:\\b\\W*@\\w+)+)", "", text)
  text = gsub("@\\w+", "", text)
  
  #eliminar signos de puntuación y dígitos del 0 al 9
  text = gsub("[[:punct:]]", "", text)
  text = gsub("[[:digit:]]", "", text)
  
  #eliminar links html, tabulaciones y espacios adicionales
  text = gsub("http\\w+","",text)
  text = gsub("[ \t]{2,}", "", text)
  text = gsub("^\\s+|\\s+$", "", text)
}

texts <- clean.data(texts)

head(texts)

handle.error <- function(x){
  #crear el valor omitido
  y = NA
  #try_catch error
  try_error <- tryCatch(tolower(x), error=function(e) e)
  #si no hay error
  if(!inherits(try_error, "error"))
    y = tolower(x)
  #devolvemos el resultado
  return(y)
}

texts = sapply(texts, handle.error)

head(texts)

texts <- texts[!is.na(texts)]

names(texts) <- NULL


##analisis de sentimiento

emo <- get_nrc_sentiment(texts, language = "spanish")
head(emo)

emotion <- names(emo)[1:8][max.col(emo[,1:8], ties.method = "first")]
emotion[rowSums(emo[,1:8]) == 0] <- "unknown"
head(emotion)

#analisis de la polaridad
polarity <- ifelse(emo$positive > emo$negative, "positive",
                   ifelse(emo$positive < emo$negative, "negative", "neutral"))

sent_df <- data.frame(text = texts, 
                      emotion = emotion, polarity = polarity, stringsAsFactors = F)

sent_df <- within(sent_df, emotion <- factor(emotion, levels = names(sort(table(emotion), decreasing= T))))


library(RColorBrewer)
library(ggplot2)

ggplot(sent_df, aes(x=emotion))+
  geom_bar(aes(y = after_stat(count), fill=emotion))+
  scale_fill_brewer(palette = "Set2")+
  labs(x="Categorías de emocion", y = "Número de Tweets")+
  labs(title = "Análisis de Sentimiento acerca de Machine Learning")


ggplot(sent_df, aes(x=polarity))+
  geom_bar(aes(y = after_stat(count), fill = polarity))+
  scale_fill_brewer(palette = "Set3")+
  labs(x="Categorías de polaridad", y = "Número de Tweets")+
  labs(title="Análisis de Sentimiento acerca de Machine Learning")
