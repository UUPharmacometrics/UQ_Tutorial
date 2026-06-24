data {
  int<lower=1> N;
  vector[N] log_gmr_obs;
  vector[N] log_gmr_pred;
  vector[N] sigma_obs;
  array[N] int NSub;
}
parameters {
  real beta_gmr;
  real<lower=0> sigma_stu;
}
transformed parameters {
  vector[N] log_corrected_ratio;
  vector[N] total_SD_of_ratio;
  
  for (n in 1:N){
    log_corrected_ratio[n] = log_gmr_pred[n] + beta_gmr;
    total_SD_of_ratio[n] = sqrt(square(sigma_obs[n])/NSub[n]+square(sigma_stu));
  }
}
model {
  beta_gmr ~ normal(0,1);
  sigma_stu ~ cauchy(0,1);
  for (i in 1:N)
    log_gmr_obs[i] ~ normal(log_corrected_ratio[i], total_SD_of_ratio[i]);
}

generated quantities {
  int<lower = 0, upper = 1> ratio_mean_gt;
  int<lower = 0, upper = 1> ratio_sd_gt;
  
  vector[N] predR;   
  
  for (n in 1:N) {
    predR[n] = lognormal_rng(log_corrected_ratio[n], total_SD_of_ratio[n]);
  }
  // ratio_mean_gt = mean(predR) > mean(exp(log_gmr_obs));
  // ratio_sd_gt = sd(predR) > sd(exp(log_gmr_obs));
  
  ratio_mean_gt = mean(((log(predR) - log_corrected_ratio).^2)./total_SD_of_ratio.^2) > mean(((log_gmr_obs - log_corrected_ratio).^2)./total_SD_of_ratio.^2);
  ratio_sd_gt = sd(((log(predR) - log_corrected_ratio).^2)./total_SD_of_ratio.^2) > sd(((log_gmr_obs - log_corrected_ratio).^2)./total_SD_of_ratio.^2);

}
