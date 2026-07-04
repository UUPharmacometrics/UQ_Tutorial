generate_validation_data_model_F <- function(
    n_studies = 50,
    seed = 123,
    n_sub = 15
){

  set.seed(seed)

  TIN <- sample(
    c(1,2,3),
    size = n_studies,
    replace = TRUE,
    prob = c(
      0.3,
      0.4,
      0.3
    )
  )

  CYP <- sample(
    c(1,2,3),
    size = n_studies,
    replace = TRUE
  )

  NSub <- sample(
    8:24,
    n_studies,
    replace = TRUE
  )

  simcyp_ratio <- c(

    rlnorm(
      sum(TIN == 1),
      log(3),
      0.25
    ),

    rlnorm(
      sum(TIN == 2),
      log(2),
      0.20
    ),

    rlnorm(
      sum(TIN == 3),
      log(1.3),
      0.10
    )

  )

  simcyp_ratio <- sample(
    simcyp_ratio
  )

  BSV_simcyp_pred <- rlnorm(
    n_studies,
    log(0.20),
    0.30
  )

  ratio_bias <- c(
    -0.05,
     0.00,
     0.03
  )

  obs_ratio <- simcyp_ratio *
    exp(
      ratio_bias[TIN] +
      rnorm(
        n_studies,
        0,
        0.20
      )
    )

  obs_bsv <- BSV_simcyp_pred *
    exp(
      rnorm(
        n_studies,
        0,
        0.25
      )
    )

  tibble::tibble(

    study_id = seq_len(n_studies),

    NSub = NSub,

    CYP = CYP,

    TIN = TIN,

    Obs_BSV_of_ratio = obs_bsv,

    Obs_ratio = obs_ratio,

    BSV_simcyp_pred =
      BSV_simcyp_pred,

    simcyp_ratio =
      simcyp_ratio

  )

}
