# Réponse de l'auteur — zenodo-25577605

Reçue le 2026-12-25 de l'adresse notifiée. L'auteur a demandé que sa réponse aux deux points du rapport soit jointe au rapport publié : elle est reproduite ci-dessous sans modification, sans la salutation ni la signature de son message. Le reste de sa correspondance n'est pas publié.

---

  1.
ligament_net_traction_change in data/checks.json. This entry is a round-off check: the ratio |ΣR|/Σ|R| of the change in ligament reactions, a sum of nearly cancelling terms whose exact value should be zero. Its digits depend on the library versions and platform. Re-running the package unchanged with Python 3.13.18, NumPy 2.5.3, SciPy 1.18.1 and Matplotlib 3.11.2 reproduces the shipped value (7.467768162173975e-06) and all other entries of checks.json exactly. Your value with NumPy 2.5.0 and SciPy 1.18.0 (5.22e-06) is consistent with this. The manuscript uses only the bound ("below 10^-5 of its absolute sum"), which both values satisfy. Two other entries, h_cell_mean_FE and reciprocity_maxdiff, are round-off checks of the same kind.
  2.
data/sweep_curves.json. This file was an intermediate cache left over from building the package and was included by mistake. reproduce.py does not use or write it. Its curves are the same as those in data/share_c_s.csv, apart from the entry at t = 0, where the share is undefined.

A new version of the deposit is now published: https://doi.org/10.5281/zenodo.25642455. It removes sweep_curves.json, pins the exact library versions in requirements.txt, and states in the README which checks are round-off checks and which bounds the paper uses. The original version (25577605) remains available unchanged, so your report still refers to the files you tested.
