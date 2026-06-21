library(posterior)
combine_bhma_psa <- function(psa,fit){
 draws <- as_draws_df(fit$draws())
 idx <- sample(seq_along(psa),1000,TRUE)
 exp(log(psa[idx]) + rnorm(1000,0,mean(draws$sigma_stu)))
}
