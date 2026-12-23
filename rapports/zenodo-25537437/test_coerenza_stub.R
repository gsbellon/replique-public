## Correction « Hors paquet » (zenodo-25537437) : `R/03_run.R` et `R/04_uncertainty.R` font `source("tests/test_coerenza.R")`,
## fichier absent du paquet livré. Ce remplaçant définit les 16 fonctions de test appelées par 03_run.R (liste : appels_tests.log)
## comme des fonctions qui ne font rien. Il ne vérifie donc RIEN : les seize tests d'acceptation du paquet ne sont pas exécutés ;
## le calcul des résultats (R/02_engine.R, R/03_run.R, R/04_uncertainty.R) n'est pas modifié.
for (nm in c("test_integrita", "test_nYP", "test_plausibilita_gdp", "test_identita_elasticita", "test_omogeneita_entro_classe",
             "test_effetto_area", "test_magnitudine", "test_identita_VuA", "test_ancore", "test_continuita",
             "test_riconciliazione", "test_riferimenti", "test_sconto", "test_moltiplicatore", "test_decomposizione",
             "test_lmdi"))
  assign(nm, function(...) invisible(NULL))
