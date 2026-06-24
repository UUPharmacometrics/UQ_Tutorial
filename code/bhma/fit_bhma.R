library(cmdstanr)
fit_bhma <- function(data){
 stan_data <- list(
  N=nrow(data),
  log_gmr_obs=log(data$gmr_obs),
  log_gmr_pred=log(data$gmr_pred),
  sigma_obs=data$sigma_obs,
  NSub=data$NSub
 )
 mod <- cmdstan_model("../code/bhma/bhma_model.stan")
 mod$sample(data=stan_data,chains=2,iter_sampling=500)
}
