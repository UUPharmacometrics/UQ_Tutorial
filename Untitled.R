```{r}
library(ospsuite)
library(tidyverse)
library(triangle)
library(truncnorm)

mida.path <-  "Organism|PeripheralVenousBlood|Midazolam|Plasma (Peripheral Venous Blood)"
kcat.path <- "Midazolam-CYP3A4-Patki et al.|kcat"
km.path <- "Midazolam-CYP3A4-Patki et al.|Km"

# 1. load simulation  ####
control.sim <- loadSimulation("../code/psa/Olkkolla 1994 - 7.5 mg Midazolam Control - individual (M45).pkml")
ddi.sim <- loadSimulation("../code/psa/Olkkolla 1994 - 7.5 mg Midazolam + 400 mg qdx3d Keto tablet fasted - individual(M47).pkml")

# 2. generate input distributions
nsims <- 100

km_vals <- data.frame(value = double(), dist=character())

km_vals_tri <- data.frame(value = rtriangle(n = nsims, a = 0.5, b = 10, c = 2.73),
                          dist = "Triangular")

km_vals_lnorm <- data.frame(value = rlnorm(n=nsims, meanlog = 1, sdlog = 0.6),
                            dist = "Log-normal")

km_vals_unif <- data.frame(value = runif(n=nsims, min = 0.5, max = 10),
                           dist = "Uniform")

km_vals_norm <- data.frame(value = rnorm(n=nsims, mean = 2.73, sd = 0.8),
                           dist = "Normal")

km_vals_tnorm <- data.frame(value = rtruncnorm(n=nsims, mean = 2.73, sd = 1, a = 0, b = Inf),
                            dist = "Truncated normal")

km_vals <- rbind(km_vals_tri,km_vals_lnorm,km_vals_unif,km_vals_norm,km_vals_tnorm)

ggplot(km_vals,aes(value))+
  geom_histogram()+
  facet_wrap(~dist,scale="free")+
  theme_bw()

ratio.res.km <- data.frame(simnr = integer(), km = double(), cmax_ratio= double(), auc_ratio=double(), dist = character())

kcat_vals_lnorm <- data.frame(value = rlnorm(n=nsims, meanlog = 2.6, sdlog = 0.3),
                              dist = "Log-normal")

kcat_vals_tnorm <- data.frame(value = rtruncnorm(n=nsims, mean = 13, sd = 9, a = 0, b = Inf),
                              dist = "Truncated normal")

kcat_vals <- rbind(kcat_vals_lnorm,kcat_vals_tnorm)
#kcat_vals <- rtriangle(n = nsims, a = 8, b = 18, c = 13)

ratio.res.kcat <- data.frame(simnr = integer(), kcat = double(), cmax_ratio= double(), auc_ratio=double(), dist = character())

ggplot(kcat_vals,aes(value))+
  geom_histogram()+
  facet_wrap(~dist,scale="free")+
  theme_bw()

# 3. Loop over all values, simulate and calculate metric ratios, store in dataframe
#for (i in c(seq(from=500,to=550),seq(from=1000,to=1050),seq(from=1500,to=1550),seq(from=2000,to=2050))){
for (i in 1:length(kcat_vals$value)){
  setParameterValues(parameters = getParameter(kcat.path,control.sim), 
                     values = kcat_vals$value[i])
  setParameterValues(parameters = getParameter(kcat.path,ddi.sim), 
                     values = kcat_vals$value[i])
  
  sim.res.c <- runSimulations(control.sim)
  sim.res.d <- runSimulations(ddi.sim)
  
  metric.res.c <- calculatePKAnalyses(results = sim.res.c[[1]])
  metric.res.d <- calculatePKAnalyses(results = sim.res.d[[1]])
  metric.ratio.cmax.c <- metric.res.c$pKParameterFor(quantityPath = mida.path,
                                                     pkParameter = "C_max")$values
  metric.ratio.cmax.d <- metric.res.d$pKParameterFor(quantityPath = mida.path,
                                                     pkParameter = "C_max")$values
  
  metric.ratio.auc.c <- metric.res.c$pKParameterFor(quantityPath = mida.path,
                                                    pkParameter = "AUC_inf")$values
  metric.ratio.auc.d <- metric.res.d$pKParameterFor(quantityPath = mida.path,
                                                    pkParameter = "AUC_inf")$values
  
  metric.ratio.cmax <- metric.ratio.cmax.d/metric.ratio.cmax.c
  metric.ratio.auc <- metric.ratio.auc.d/metric.ratio.auc.c
  
  tmp <- data.frame(simnr = i, kcat = kcat_vals$value[i], cmax_ratio= metric.ratio.cmax, auc_ratio=metric.ratio.auc, dist = kcat_vals$dist[i])
  ratio.res.kcat <- rbind(ratio.res.kcat,tmp)
  #metric.ratio.cmax
  #metric.ratio.auc
  
}

# Some data wrangling specific to my run where I could not get 500 simulations/distribution
ratio.res.km_triangular <- ratio.res.km[1:500,]
ratio.res.km_lognormal <- ratio.res.km[ratio.res.km$dist=="Log-normal",]
ratio.res.km_lognormal_1 <- ratio.res.km_lognormal[49:99,]
ratio.res.km_uniform <- ratio.res.km[ratio.res.km$dist=="Uniform",]
ratio.res.km_normal <- ratio.res.km[ratio.res.km$dist=="Normal",]
ratio.res.km_truncnormal <- ratio.res.km[ratio.res.km$dist=="Truncated normal",]
ratio.res.km_tot <- rbind(ratio.res.km_triangular, ratio.res.km_lognormal_1,ratio.res.km_uniform,ratio.res.km_normal,ratio.res.km_truncnormal)


km.hist <- ggplot(ratio.res.km_tot,aes(km))+
  geom_histogram()+
  facet_wrap(~dist,scales="free")+
  theme_bw()
km.hist
```