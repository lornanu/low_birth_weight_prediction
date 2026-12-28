library(MASS)
library(caret)
library(pROC)
library(car)

data("birthwt")
head(birthwt)
str(birthwt)

#----------- DATA EXPLORATION + PREPARATION ------------
#
nrow(birthwt) #189 rows
#10 vars
sum(is.na(birthwt)) #0 missing values


mean(birthwt$age) #23.2381
median(birthwt$lwt) #121

sum(birthwt$low==1)/(sum(birthwt$low==1)+sum(birthwt$low==0))*100
#31.21% low birth weight


birthwt$low <- factor(birthwt$low, levels=c(0,1))
birthwt$race <- factor(birthwt$race)
birthwt$smoke <- factor(birthwt$smoke)
birthwt$ptl <- factor(birthwt$ptl)
birthwt$ht <- factor(birthwt$ht)
birthwt$ui <- factor(birthwt$ui)
birthwt$ftv <- factor(birthwt$ftv)

birthwt$ptl_any <- factor(as.character(birthwt$ptl) != "0")

#this is important to do because:
#there are some numbers that do not show up at all - rank deficiency.
#instead, we are saying if there is ANY history of premature births, they get counted as 1.

plot(birthwt$smoke, birthwt$low, main="relationship between maternal smoking and low birth weight in babies.",
     xlab="smoking (0= no, 1= yes)",ylab="low birth weight (0=no, 1=yes")

#------- 02. MODEL ----------
set.seed(42)
index<- createDataPartition(birthwt$low,p=0.8, list=FALSE)

train <- birthwt[index,]
test <- birthwt[-index,]


model <- glm(low~. -ptl -bwt, family="binomial", data=train)
summary(model)

exp(cbind(OR = coef(model), confint(model)))


better_glm <- glm(low~race+ptl_any +ht +lwt, family="binomial", data=train)
summary(better_glm)

exp(cbind(OR = coef(better_glm), confint(better_glm)))

vif(better_glm)

#model 2 has a slightly lower AIC

#One limitation of using this observational data is that there may be implicit bias in sampling.
#We don't necessarily know that maternal smoking = low weight because we have sampled from a small group of people who have accessed healthcare and consented having their data collectede patient data.

#Another potential limitation of just using observational data here is that alrhough we can identify a relationship, we are unable to explain exactly why it exists.
#The data alone does not explain why smoking leads to a lower weight in babies, or if this relationship is caused by smoking or another confounding variable.



#---------- PREDICTION + EVALUATION ---------------

model <- train(low ~ lwt + race + ptl_any + ht,data = train,method = "glm",
  family = binomial, trControl = trainControl(method = "none"))


model_pred <- predict(model, newdata = test)
confusionMatrix(model_pred,test$low, positive= "1")


probs <- predict(model, newdata = test,type="prob")
rocresult <- roc(response = test$low,probs[["1"]],levels = c(0, 1),direction = "<")
auc(rocresult) #0.7762


#plot ROC-AUC
plot(rocresult,main = "ROC Curve - Logistic Regression", col = "hotpink", lwd = 2)
abline(a = 0, b = 1, lty = 2, col = "grey")

#12
#sensitivity = 0.273, specificity = 0.923
#suggests we could lower the classification threshold in favour of sensitivity.

#threshold
threshold <- 0.3

#if prob is more than 0.3, classify yes. otherwise, no.
model_pred <- factor(ifelse(probs[["1"]] >= 0.30, "1", "0"), levels=c("0","1"))


confusionMatrix(model_pred,test$low, positive= "1")



