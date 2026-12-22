library(caret)
install.packages(c("pROC", "themis", "caTools")) # DMwR se retiró de CRAN en 2021
library(pROC)
library(themis)
library(caTools)

ccdata <- read.csv(unz("../data/tema8/creditcard.csv.zip", "creditcard.csv")) # sin descomprimir

head(ccdata)
ccdata$Class <- factor(ifelse(ccdata$Class==0, "0", "1"))
table(ccdata$Class)

t.id <- createDataPartition(ccdata$Class, p = 0.7, list = F, times = 1)
training <- ccdata[t.id,]
test <- ccdata[-t.id,]
table(training$Class)
table(test$Class)

# En el vídeo: SMOTE(Class ~ ., training, perc.under = 100, perc.over = 200). Con themis:
# el doble de casos normales que de fraudes y, después, fraudes sintéticos hasta igualarlos (en el vídeo, hasta triplicarlos)
fraude <- sum(training$Class == "1")
normal <- sample(which(training$Class == "0"), 2 * fraude)
training <- training[c(normal, which(training$Class == "1")),]
training <- smote(training, var = "Class", over_ratio = 1)
training <- as.data.frame(training)
table(training$Class)

training$Class <- as.numeric(training$Class)
trControl <- trainControl(method = "cv", number = 10)
model <- train(Class ~., data = training, method = "treebag",
               trControl = trControl)
model

predictors <- names(training)[names(training)!='Class']
pred <- predict(model$finalModel, test[,predictors])

auc <- roc(test$Class, pred)
auc

plot(auc, ylim = c(0,1), print.thres= T, 
     main = paste("AUC con SMOTE: ", round(auc$auc[[1]],2)) )
abline(h=1, col = "green", lwd=2)
abline(h=0, col = "red", lwd = 2)
