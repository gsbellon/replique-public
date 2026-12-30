# Appelé par le Containerfile. Versions de DEPENDENCY_LOCK.csv (type "package"), recopiées telles quelles.
lock <- c(Rcpp = "1.0.12", RcppArmadillo = "0.12.4.1.0", Matrix = "1.6.0", progress = "1.2.2", dplyr = "1.1.2",
          tidyr = "1.3.0", ggplot2 = "3.5.2", stringr = "1.5.0", knitr = "1.43", rmarkdown = "2.23",
          kableExtra = "1.4.0", ggpattern = "1.2.1", purrr = "1.0.1", readr = "2.1.4", glue = "1.6.2",
          coda = "0.19.4.1", mcmcse = "1.5.0", posterior = "1.6.1")
options(Ncpus = 2)
p3m <- "https://packagemanager.posit.co/cran/__linux__/jammy/2025-06-01"
install.packages("remotes", repos = p3m)
# 1. paquets du verrou et leurs dépendances, à l'état de l'instantané
install.packages(names(lock), repos = p3m, dependencies = TRUE)
# 2. versions exactes du verrou, depuis l'archive CRAN, dépendances laissées en l'état
for (p in names(lock)) {
  if (as.character(packageVersion(p)) != lock[[p]]) {
    message("installe ", p, " ", lock[[p]])
    remotes::install_version(p, version = lock[[p]], repos = "https://cloud.r-project.org", dependencies = FALSE, upgrade = "never")
  }
}
bad <- character()
for (p in names(lock)) if (as.character(packageVersion(p)) != lock[[p]]) bad <- c(bad, p)
if (length(bad)) stop(paste("écart au verrou :", paste(bad, collapse = " ")))
