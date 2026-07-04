# ---------------------------------------------------------
# Fit final BHMA Model F
#
# CONFIRMS project
#
# Inputs required in data:
#
# study_id
# NSub
# CYP
# TIN
# Obs_BSV_of_ratio
# Obs_ratio
# BSV_simcyp_pred
# simcyp_ratio
#
# ---------------------------------------------------------

fit_bhma_final <- function(
    data,
    stan_file = "../code/bhma/m205_update.stan",
    chains = 4,
    parallel_chains = 4,
    iter_warmup = 1000,
    iter_sampling = 1000,
    seed = 123
){

  if(!requireNamespace("cmdstanr", quietly = TRUE)){
    stop("cmdstanr is required")
  }

  required_columns <- c(
    "NSub",
    "CYP",
    "TIN",
    "Obs_BSV_of_ratio",
    "Obs_ratio",
    "BSV_simcyp_pred",
    "simcyp_ratio"
  )

  missing_columns <- setdiff(
    required_columns,
    names(data)
  )

  if(length(missing_columns) > 0){
    stop(
      paste(
        "Missing required columns:",
        paste(missing_columns, collapse = ", ")
      )
    )
  }

  N <- nrow(data)

  K <- length(unique(data$CYP))

  L <- length(unique(data$TIN))

  stan_data <- list(

    N = N,

    K = K,

    L = L,

    NSub = as.integer(data$NSub),

    CYP = as.integer(data$CYP),

    TIN = as.integer(data$TIN),

    Obs_BSV_of_ratio =
      as.vector(data$Obs_BSV_of_ratio),

    Obs_ratio =
      as.vector(data$Obs_ratio),

    BSV_simcyp_pred =
      as.vector(data$BSV_simcyp_pred),

    simcyp_ratio =
      as.vector(data$simcyp_ratio)

  )

  mod <- cmdstanr::cmdstan_model(
    stan_file
  )

  fit <- mod$sample(

    data = stan_data,

    chains = chains,

    parallel_chains = parallel_chains,

    iter_warmup = iter_warmup,

    iter_sampling = iter_sampling,

    seed = seed,

    refresh = 100

  )

  return(fit)

}