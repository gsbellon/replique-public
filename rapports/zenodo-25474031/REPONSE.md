# Réponse de l'auteur — zenodo-25474031

Reçue le 2026-12-23 de l'adresse notifiée. L'auteur a demandé que le texte placé entre les deux lignes de son message soit joint au rapport publié comme sa réponse : il est reproduit ci-dessous sans modification. Le reste de sa correspondance n'est pas publié, à sa demande (décision du propriétaire, 2026-12-24).

---

Thank you for re-running my package and for such a clear and careful
report. Your finding is correct. I reproduced it, found the cause, and
corrected it within a day of your message. Both corrected records are now
public on Zenodo:

- Replication package v1.1: DOI 10.5281/zenodo.25566875
- Preprint v1.1: DOI 10.5281/zenodo.25567164

What caused the differences
All 96 differences come from the ordered logit models. In v1.0 these were
fitted with BFGS, which stops at a finite gradient tolerance and uses
numerical derivatives, so the last digits depend on the processor. With the
same package versions, v1.0 matched the shipped values exactly on my
Windows computer, while on Linux I found between 49 and 82 differences,
always in the five result sets you listed. The README should have stated a
numerical tolerance instead of only calling the results deterministic.

What I changed
Version 1.1 completes each ordered logit with Newton steps and analytic
derivatives. It also adopts your criterion (1e-6 relative, 1e-9 absolute
near zero) as its stated tolerance, and every full run ends by checking
itself against reference files. The released code met the criterion in all
156 runs on 12 Linux machines with Intel, AMD and Arm processors.

What it means for the results
The data, clubs, tiers, profiles and all CSV files are unchanged. In the
preprint, six cells of Table 7 and three cut points of Table S6 change
slightly. The largest change in Table 7 is a standard error that moves from
8.988 to 8.999, and one p-value that is also quoted in the text moves from
0.020 to 0.019. No coefficient changes sign, none crosses the 10, 5, 1 or
0.1 per cent level, and the conclusions are the same.

If your procedure allows it, I would welcome a re-run of version 1.1 by
Réplique.

Muhammad Hayyu Hani Nuril
Universitas Dr. Soetomo, Surabaya, Indonesia
ORCID 0009-0006-3077-2580
