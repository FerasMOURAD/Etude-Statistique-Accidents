# Étude Statistique, Spatiale et Prédictive des Accidents Corporels (France — 2024)

Ce projet universitaire (BUT Science des Données — 3e année) analyse les **50 486 accidents corporels de la circulation** survenus en 2024 en France métropolitaine continentale (94 départements), à partir des bases officielles **BAAC** (ONISR / Ministère de l'Intérieur) enrichies par les populations légales 2024 de l'**INSEE**.

---

## Problématique

> **« Dans quelle mesure la saisonnalité et les conditions météorologiques influencent-elles le nombre de victimes par accident, et observe-t-on une dépendance spatiale du nombre de victimes à l'échelle départementale ? »**

L'étude s'articule autour de trois volets complémentaires :
1. **Analyse statistique, modélisation linéaire et spatialisation (R)** : nettoyage/enrichissement, tests non paramétriques (Wilcoxon, Kruskal–Wallis, $\chi^2$ / V de Cramer), régression linéaire multiple (`stepAIC`, erreurs standard robustes HC3, tests de Wald) et autocorrélation spatiale départementale (Moran $I$, Geary $C$).
2. **Modélisation Machine Learning en régression (Python)** : comparaison sur les mêmes 18 variables et le même découpage `train`/`test` (35 340 / 15 146) entre baselines, Régression Linéaire, `kNN`, `Random Forest` et `XGBoost`, avec importance par permutation, étude d'ablation et diagnostic stratifié des erreurs.
3. **Prolongement opérationnel pour la soutenance (Python)** : reformulation en classification par niveaux d'alerte (`1` vs `2+` victimes, puis 3 classes `1 / 2 / 3+` et `1 / 2–4 / 5+ massif`).

---

## Principaux résultats (jeu de test, $n = 15\,146$)

- **Saisonnalité & météo :** à nombre d'usagers impliqués et types de véhicules fixés, la saison n'a pas d'effet propre (test de Wald HC3 : $p = 0{,}73$) et l'effet météo est négligeable/instable ($p = 0{,}042$ sur train, $p = 0{,}073$ sur l'ensemble). L'importance par permutation et l'ablation sous `XGBoost` confirment ce résultat (retirer `saison` et `atm_label` ne dégrade pas le RMSE test : `0,5742` contre `0,5792`).
- **Dépendance spatiale :** autocorrélation positive significative sur le nombre moyen de victimes par département (Moran $I = 0{,}235$, $p = 1{,}7\times 10^{-4}$), entièrement absorbée sur les résidus du modèle linéaire ($I = 0{,}014$, $p = 0{,}71$).
- **Prédiction en régression (`Nb_victimes`) :**
  - Moyenne seule : `RMSE = 0,8293`
  - Régression Linéaire (18 variables R) : `RMSE = 0,6087` | `MAE = 0,3177` | `R² = 46,1 %`
  - `kNN` (`k = 11`, variables continues standardisées) : `RMSE = 0,6203` | `MAE = 0,3034` | `R² = 44,0 %`
  - `Random Forest` (`n = 300, d = 10, max_features = 0,5`) : `RMSE = 0,5878` | `MAE = 0,2911` | `R² = 49,8 %`
  - **`XGBoost` (`n = 200, d = 4, lr = 0,10`) :** **`RMSE = 0,5792`** | **`MAE = 0,2913`** | **`R² = 51,2 %`**
- **Prolongement en classification (`Classification_gravite.ipynb`) :**
  - Binaire `1` vs `2+` victimes (`XGBClassifier`) : `ROC-AUC = 0,911`, `Accuracy = 85,4 %` (seuil `0,50`) ; au seuil optimisé CV `0,34`, `Recall = 79,7 %` (`F1 = 0,6771`).

---

## Architecture du Projet

```text
Etude-Statistique-Accidents/
├── Code_R/
│   ├── preparation_donnees.R      # Pipeline ETL : nettoyage, imputations et enrichissement
│   ├── code_modelisation.R        # Analyses bivariées, régression linéaire (HC3), analyse spatiale
│   ├── export_figures.R           # Export des graphiques EDA du rapport
│   └── export_figures_annexes.R   # Export des graphiques annexes et cartes
│
├── Code_Python/
│   ├── Data_mining.ipynb          # Volet Machine Learning en régression (parité stricte avec R)
│   └── Classification_gravite.ipynb # Prolongement opérationnel (classification — soutenance)
│
├── Rapport/
│   ├── rapport.tex                # Rapport LaTeX complet (Sections 1 à 7)
│   └── figures/                   # Figures R et Python (300 dpi)
│
├── Ressources/                    # Données brutes BAAC/INSEE et tables consolidées
│   ├── caract-2024.csv
│   ├── lieux-2024.csv
│   ├── vehicules-2024.csv
│   ├── usagers-2024.csv
│   ├── Insee.csv
│   ├── accidents_2024.csv         # Table consolidée France métropolitaine continentale (50 486 x 35)
│   └── accidents_modele.csv       # Table modélisable avec split train/test commun R/Python (50 486 x 36)
│
├── UML/                           # Rétroconception relationnelle et modèle décisionnel
├── .gitignore
└── README.md
```

---

## Préparation des Données (`Code_R/preparation_donnees.R`)

- **Variable cible (`Nb_victimes`) :** somme exacte par accident des usagers non indemnes (`grav %in% c(2, 3, 4)` : tués, hospitalisés, blessés légers).
- **Imputations contextuelles (zéro suppression d'accident continental) :**
  - `col == -1` (5 cas continentaux) reclassés en *Sans collision*.
  - `surf == -1` (38 cas) imputés par appariement contextuel avec `atm`.
  - `obs == -1` (27 cas) imputés par le mode (`0`) ; `choc_obstacle_fixe` couvre les codes BAAC `1` à `15` et `17` (excluant le code `16`, sortie de chaussée sans obstacle).
  - `vma` : correction des erreurs de frappe, agrégation par `max(vma)` aux intersections avant imputation selon le Code de la route (`50 km/h` en agglomération, `80 km/h` hors agglomération).
- **Enrichissement usagers & véhicules :** `nb_usagers`, `nb_vehicules_impliquees`, `age_moyen_usagers`, indicatrices de jeunes (`18–24 ans`) et seniors (`65+ ans`) basées sur les âges documentés, `non_port_ceinture_casque` (non-port documenté), `implique_pieton` et 5 indicatrices de typologie de véhicules (`voiture`, `moto`, `velo_edp`, `poids_lourd`, `transp_commun`).
- **Standardisation démographique :** intégration des populations légales INSEE 2024 (taux pour 100 000 habitants).

---

## Ordre d'Exécution

1. **Préparation des données (R) :**
   ```r
   source("Code_R/preparation_donnees.R")
   ```
2. **Modélisation statistique, spatiale et export du split commun (R) :**
   ```r
   source("Code_R/code_modelisation.R")
   source("Code_R/export_figures.R")
   ```
3. **Modélisation Machine Learning & prolongement classification (Python) :**
   ```bash
   jupyter notebook Code_Python/Data_mining.ipynb
   jupyter notebook Code_Python/Classification_gravite.ipynb
   ```

---

## Technologies Utilisées
- **Langages :** R, Python (Jupyter), LaTeX
- **Librairies R :** `tidyverse` (`dplyr`, `ggplot2`, `tidyr`, `readr`), `lubridate`, `MASS`, `lmtest`, `sandwich`, `spdep`, `sf`
- **Librairies Python :** `pandas`, `numpy`, `scikit-learn`, `xgboost`, `matplotlib`, `seaborn`
- **Sources :** ONISR / data.gouv.fr (BAAC 2024) & INSEE

---

## Volet Ingénierie Décisionnelle, ETL & Power BI (Decisionnel_BI/)

Le dossier [Decisionnel_BI/](Decisionnel_BI/) contient l'intégralité de la chaîne décisionnelle multi-années (**BAAC 2021–2025**) associée au projet :

- **SQL/** : scripts T-SQL complets de création (BAAC_STAGING, BAAC_ODS, BAAC_DWH en constellation avec sentinelles -1 et table pont BRIDGE_ACCIDENT_LIEU), indexation, recette tripartite et audit qualité, ainsi que les scripts de rétroconception Looping (SQL/Modelisation/).
- **ETL/** : solution Visual Studio / SSIS (ETL/BAAC_ETL/, 5 packages .dtsx complets et incrémentaux) et pipeline Python automatisé (ETL/Scripts/ : API data.gouv.fr → Staging → ODS → DWH + lanceur Windows).
- **PowerBI/** : rapport interactif 5 pages (REPORTING_MOURAD_TOGNIFODE.pbix), mesures DAX, thème JSON et référentiel géographique (REF_DEPARTEMENTS.csv).
- **Modele_decisionnel/** : fichier source Looping (modele_decisionel.loo), dictionnaire de données, MCD, MLD et MPD.
- **Rapport/** : rapport final complet (RAPPORT_FINAL_MOURAD_TOGNIFODE.pdf), sources LaTeX (main.tex) et captures (igures/).

Voir [Decisionnel_BI/README.md](Decisionnel_BI/README.md) pour le guide détaillé d'installation et d'exécution.
