# pin_versions.R : ramène chaque paquet R non de base de environment/R_packages_tested.csv (versions testées par les auteurs du paquet)
# à sa version exacte. Deux passes (une dépendance posée plus tard peut débloquer un paquet) ; les erreurs sont affichées, non masquées.
# Les écarts restants sont écrits dans /opt/ecarts_versions.txt et imprimés ; ils ne font pas échouer la construction, le rapport les dit.
options(Ncpus = 4)
install.packages("remotes", repos = "https://cloud.r-project.org")
pk <- read.csv("/opt/R_packages_tested.csv", stringsAsFactors = FALSE)
pk <- pk[is.na(pk$Priority) & !(pk$Package %in% c("littler", "pkgKitten")), ]
ok <- function(p, v) requireNamespace(p, quietly = TRUE) && as.character(packageVersion(p)) == v
for (passe in 1:2) {
  for (i in seq_len(nrow(pk))) {
    p <- pk$Package[i]; v <- pk$Version[i]
    if (!ok(p, v)) {
      cat("PASSE", passe, ":", p, v, "\n")
      tryCatch(remotes::install_version(p, version = v, repos = "https://cloud.r-project.org", upgrade = "never", dependencies = FALSE, quiet = FALSE),
               error = function(e) cat("ERREUR", p, v, conditionMessage(e), "\n"))
    }
  }
}
bad <- character()
for (i in seq_len(nrow(pk))) {
  p <- pk$Package[i]; v <- pk$Version[i]
  inst <- if (requireNamespace(p, quietly = TRUE)) as.character(packageVersion(p)) else "absent"
  if (inst != v) bad <- c(bad, paste0(p, " testé ", v, " installé ", inst))
}
writeLines(if (length(bad)) bad else "aucun écart", "/opt/ecarts_versions.txt")
cat("=== écarts aux versions testées :\n"); cat(readLines("/opt/ecarts_versions.txt"), sep = "\n")
