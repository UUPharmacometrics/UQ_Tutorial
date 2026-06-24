simulate_validation_data <- function(n_studies,n_sub){
 data.frame(
  study_id=1:n_studies,
  gmr_pred=rlnorm(n_studies,0,0.2),
  gmr_obs=rlnorm(n_studies,0.1,0.2),
  sigma_obs=rep(0.1,n_studies),
  NSub = sample(12:30,n_studies,replace=T)
 )
}
