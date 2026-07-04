//final model model_F with new syntax

data {
  int<lower=0> N;
  int<lower=0> K;
  int<lower=0> L;
  array[N] int NSub;
  array[N] int CYP;
  array[N] int TIN;
  vector[N] Obs_BSV_of_ratio;
  vector[N] Obs_ratio;
  vector[N] BSV_simcyp_pred;
  vector[N] simcyp_ratio;
}
parameters {
  vector[L] ratio_bias_TIN;
  real mean_BSV_bias;
  real<lower=0> log_sd_BSV_bias;
  vector<lower=0>[L] extra_var_TIN;
  vector[N] BSV_bias_std; 
}
transformed parameters {
  vector[N] mean_bias;
  vector[N] log_corrected_ratio;
  vector[N] BSV_bias;
  vector[N] true_BSV_of_ratio;
  vector[N] shape;
  vector[N] scale;
  vector[N] rate;
  vector[N] extra_var_of_ratio;
  vector[N] total_var_of_ratio;
  vector[N] total_SD_of_ratio;

  for (n in 1:N){
    mean_bias[n] = ratio_bias_TIN[TIN[n]];
    log_corrected_ratio[n] = log(simcyp_ratio[n]) + mean_bias[n];
    BSV_bias[n] = mean_BSV_bias + BSV_bias_std[n] * log_sd_BSV_bias;
    true_BSV_of_ratio[n] = exp(log(BSV_simcyp_pred[n]) + BSV_bias[n]);
    shape[n] = NSub[n]/2.0; // alpha in STAN
    scale[n] = true_BSV_of_ratio[n]/shape[n];
    rate[n]  = 1/scale[n]; // beta in STAN
    extra_var_of_ratio[n] = extra_var_TIN[TIN[n]];
    total_var_of_ratio[n] = true_BSV_of_ratio[n]/NSub[n] + extra_var_of_ratio[n];
    total_SD_of_ratio[n] = sqrt(total_var_of_ratio[n]);
  }
}
model {
  // adaptive priors (describing the random effects distributions)
  BSV_bias_std ~ std_normal();
  // hyper-priors (describing the priors for the parameters for the random effects distributions)
  mean_BSV_bias ~ std_normal();
  log_sd_BSV_bias ~ cauchy(0, 1);  
  // regular priors
  ratio_bias_TIN ~ std_normal();
  extra_var_TIN ~ cauchy(0, 1);
  // likelihood definition
  Obs_BSV_of_ratio ~ gamma(shape, rate);
  Obs_ratio ~ lognormal(log_corrected_ratio, total_SD_of_ratio);  
}
generated quantities {
  array[N] real predBSV = gamma_rng(shape, rate);
  array[N] real predR   = lognormal_rng(log_corrected_ratio, total_SD_of_ratio);
//  array[N] real predBSV2 = gamma_rng(shape*1000, 1000/scale);
//  array[N] real predR2   = lognormal_rng(log_corrected_ratio, sqrt(extra_var_of_ratio));
//  vector[K] sim_log_corrected_ratio = log(sim_ratio) + mean_bias;
//  array[K] real simR   = lognormal_rng(sim_log_corrected_ratio, sqrt(extra_var_of_ratio));
  vector[N] log_lik;
  for (n in 1:N) log_lik[n] = gamma_lpdf(Obs_BSV_of_ratio[n]|shape[n], rate[n]) + lognormal_lpdf(Obs_ratio[n]|log_corrected_ratio[n], total_SD_of_ratio[n]);
}



