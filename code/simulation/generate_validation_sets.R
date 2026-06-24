simulate_validation_data <- function(n_studies,n_sub){
 data.frame(
  study_id=1:n_studies,
  gmr_pred=rlnorm(n_studies),
  gmr_obs=rlnorm(n_studies),
  sigma_obs=rep(0.1,n_studies),
  NSub = sample(12:30,n_studies,replace=T)
 )
}
