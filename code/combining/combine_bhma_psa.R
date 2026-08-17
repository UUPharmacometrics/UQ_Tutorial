library(posterior)
library(tidyverse)

combine_bhma_psa <- function(
    psa,
    fit,
    bias_var = "ratio_bias_TIN",
    sigma_var = "extra_var_TIN",
    reference_gmr = 1.34
){
  
  post <- fit$draws(
    variables = c(
      bias_var,
      sigma_var
    ),
    format = "draws_df"
  )
  
  bias_col <- grep(
    paste0("^", bias_var),
    names(post),
    value = TRUE
  )[1]
  
  sigma_col <- grep(
    paste0("^", sigma_var),
    names(post),
    value = TRUE
  )[1]
  
  n <- length(psa)
  
  idx <- sample(
    seq_len(nrow(post)),
    size = n,
    replace = TRUE
  )
  
  bias <- post[[bias_col]][idx]
  
  sigma <- sqrt(
    post[[sigma_col]][idx]
  )
  
  z <- rnorm(n)
  
  # Combined uncertainty
  combined <- exp(
    log(psa) +
      bias +
      z * sigma
  )
  
  # BHMA uncertainty only
  bhma_only <- exp(
    log(reference_gmr) +
      bias +
      z * sigma
  )
  
  # Summary data for plotting
  dfPredInterval.single <-
    tibble(
      type = c(
        "PSA",
        "BHMA",
        "Combined"
      ),
      median = c(
        median(psa),
        median(bhma_only),
        median(combined)
      ),
      lower = c(
        quantile(psa, 0.05),
        quantile(bhma_only, 0.05),
        quantile(combined, 0.05)
      ),
      upper = c(
        quantile(psa, 0.95),
        quantile(bhma_only, 0.95),
        quantile(combined, 0.95)
      )
    )
  
  list(
    combined = combined,
    bhma_only = bhma_only,
    summary = dfPredInterval.single
  )
}