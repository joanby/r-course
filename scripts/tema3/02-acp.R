usarrests <- read.csv("../data/tema3/USArrests.csv", stringsAsFactors = F)
rownames(usarrests) <- usarrests$X 
usarrests$X <- NULL
head(usarrests)

apply(usarrests, 2, var)

acp <- prcomp(usarrests, 
              center = TRUE, scale = TRUE)
print(acp)

plot(acp, type = "l")

summary(acp)

biplot(acp, scale = 0)


# En el vídeo, apply(acp$rotation[,1]*usarrests, 1, sum): R recicla los 4 pesos por filas y no por
# columnas, y los datos van sin estandarizar. Las puntuaciones están en acp$x
pc1 <- acp$x[,1]
pc2 <- acp$x[,2]

usarrests$pc1 <- pc1 
usarrests$pc2 <- pc2
usarrests[,1:4] <- NULL
