# Reconocimiento de imágenes con torch (mxnet está retirado: Apache Attic, 2023)
install.packages(c("torch", "torchvision"))
torch::install_torch() # una sola vez, unos 180 MB; después, reinicia R
library(torch)
library(torchvision)

model <- model_resnet18(pretrained = TRUE) # entrenada con las 1000 clases de ImageNet
model$eval()
synsets <- readLines("../data/tema8/synset.txt")

classify.image <- function(file){
  image <- base_loader(file) |>
    transform_to_tensor() |>
    transform_resize(256) |>
    transform_center_crop(224) |>
    transform_normalize(c(0.485, 0.456, 0.406), c(0.229, 0.224, 0.225))
  prob <- nnf_softmax(model(image$unsqueeze(1)), 2)
  top <- torch_topk(prob, 5)
  data.frame(cat = synsets[as.integer(top[[2]])],
             prob = round(100 * as.numeric(top[[1]]), 1))
}

classify.image("../data/tema8/elephant.jpg")
classify.image("../data/tema8/kangaroo.jpg")
classify.image("../data/tema8/leopard.jpg")
classify.image("../data/tema8/policy.jpg")
classify.image("../data/tema8/donuts.jpeg")
