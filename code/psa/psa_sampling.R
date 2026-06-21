library(MASS)
sample_psa_parameters <- function(n,mean,se){
 data.frame(kcat=rlnorm(n,log(mean),se/mean))
}
