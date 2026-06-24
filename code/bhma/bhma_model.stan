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
model {
  beta_gmr ~ normal(0,1);
  sigma_stu ~ cauchy(0,1);
  for (i in 1:N)
    log_gmr_obs[i] ~ normal(log_gmr_pred[i] + beta_gmr,
      sqrt(square(sigma_obs[i])/NSub[i]+square(sigma_stu)));
}
