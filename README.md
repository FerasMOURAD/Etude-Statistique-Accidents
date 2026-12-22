# Accidents Corporels de la Circulation (France) — Stats, Machine Learning & BI

Ce projet universitaire (**BUT Science des Données — 3e année, Université de Lille**, réalisé en binôme par **Feras Mourad** et **Arsène Tognifode**) exploite les bases officielles **BAAC** (ONISR / Ministère de l'Intérieur, `data.gouv.fr`) enrichies par les populations légales 2024 de l'**INSEE** à travers **trois volets complémentaires** :

1. **Analyse statistique, économétrie & spatialisation (R — 2024)** : `50 486` accidents corporels en France métropolitaine continentale (`94` départements), tests non paramétriques, régression linéaire multiple (`stepAIC`, erreurs robustes HC3, tests de Wald) et autocorrélation spatiale (Moran *I*, Geary *C*).
2. **Data Mining & Machine Learning (Python — 2024)** : benchmark de régression (`kNN`, `Random Forest`, `XGBoost`) sur le même découpage `train`/`test` que R (`35 340 / 15 146`), importance par permutation, étude d'ablation, diagnostic stratifié des erreurs et prolongement opérationnel en classification (`1` vs `2+` victimes).
3. **Ingénierie décisionnelle, ETL & Power BI (SQL Server / SSIS / Python — 2021–2025)** : rétroconception 3NF → entrepôt en **constellation de Kimball** (`BAAC_STAGING → BAAC_ODS → BAAC_DWH`), double ETL harmonisé (SSIS + API Python `data.gouv.fr`), recette tripartite (`0` écart) et rapport interactif **Power BI 5 pages**.

> **Portfolio en ligne :** [ferasmourad.github.io/Portfolio/projet.html?id=1](https://ferasmourad.github.io/Portfolio/projet.html?id=1)

---

## Problématique (Volet Statistique & ML — 2024)

> **« Dans quelle mesure la saisonnalité et les conditions météorologiques influencent-elles le nombre de victimes par accident, et observe-t-on une dépendance spatiale du nombre de victimes à l'échelle départementale ? »**

---

## Principaux résultats

### 1. Statistique, Économétrie & Spatialisation (R — `n = 50 486`)
- **Saisonnalité & météo :** à nombre d'usagers impliqués et types de véhicules fixés, la saison n'a pas d'effet propre (test de Wald HC3 : *p* = `0,73`) et l'effet météo est faible/instable (*p* = `0,042` sur `train`, *p* = `0,073` sur l'ensemble).
- **Dépendance spatiale :** autocorrélation positive significative sur le nombre moyen de victimes par département (**Moran *I* = `0,235`**, *p* = `1,7×10⁻⁴` ; **Geary *C* = `0,764`**), entièrement absorbée sur les résidus du modèle linéaire (*I* = `0,014`, *p* = `0,71`).

### 2. Machine Learning — Régression & Classification (Python — jeu de test `n = 15 146`)

| Modèle | RMSE CV (5 plis) | RMSE Test | MAE Test | R² Test |
|---|---:|---:|---:|---:|
| Moyenne seule (baseline) | `0,8595` | `0,8293` | `0,5092` | — |
| Régression linéaire (`nb_usagers` seul) | `0,6632` | `0,6504` | `0,4115` | `38,5 %` |
| `kNN` (`k = 11`, var. continues std.) | `0,6413` | `0,6203` | `0,3034` | `44,0 %` |
| Régression linéaire (18 variables R) | `0,6212` | `0,6087` | `0,3177` | `46,1 %` |
| `Random Forest` (`n=300, d=10, mf=0,5`) | `0,6194` | `0,5878` | `0,2911` | `49,8 %` |
| **`XGBoost` (`n=200, d=4, lr=0,10`)** | **`0,6059`** | **`0,5792`** | **`0,2913`** | **`51,2 %`** |

- **Ablation & interprétabilité :** `nb_usagers` domine largement (`ΔRMSE = +0,3851`). Retirer totalement `saison` et `atm_label` améliore même légèrement `XGBoost` (**`RMSE = 0,5742`**, **`R² = 52,1 %`**), confirmant l'analyse économétrique R.
- **Diagnostic stratifié :** les `2,3 %` d'accidents impliquant `6` usagers ou plus (bus/cars) concentrent `40,1 %` de la SSE.
- **Classification opérationnelle (`Classification_gravite.ipynb`, `1` vs `2+` victimes) :** `XGBClassifier` obtient **`ROC-AUC = 0,911`** (`Accuracy = 85,4 %` au seuil `0,50` ; au seuil optimisé CV `0,34`, **`Recall = 79,7 %`**, `F1 = 0,6771`).

### 3. Plateforme Décisionnelle & Power BI (`Decisionnel_BI/` — BAAC 2021–2025)

| Indicateur consolidé (2021–2025) | Valeur |
|---|---:|
| Accidents corporels (`FAIT_ACCIDENT`) | **276 137** |
| Usagers impliqués (`FAIT_VICTIME`) | **633 262** |
| Victimes (tués + blessés, hors indemnes) | **364 474** |
| Personnes tuées | **17 114** |
| Blessés hospitalisés | **96 351** |
| Lignes totales DWH (`BAAC_DWH`) | **1 901 809** |
| Écart de réconciliation Staging / ODS / DWH | **0 (100 %)** |

- **Architecture SQL Server 3 couches :** `BAAC_STAGING` (DSA brute idempotente) → `BAAC_ODS` (nettoyée, typée, indexée) → `BAAC_DWH` (constellation de Kimball : 7 dimensions avec sentinelles `-1`, 2 tables de faits + table pont `BRIDGE_ACCIDENT_LIEU` pour conserver 100 % des `28,8 %` de carrefours multi-voies depuis 2023 sans double-comptage).
- **Double chaîne ETL harmonisée :** 5 packages **SSIS** (`.dtsx` complets et incrémentaux) + pipeline **Python** automatisé (API v2 `data.gouv.fr`, reprise sur incident, chargement transactionnel ODS → DWH).
- **Restitution Power BI (5 pages, DAX) :** vue d'ensemble, territoire (107 départements & DROM-COM), conditions/routes (nuit éclairée divisant la létalité par `3,8`), véhicules/nouvelles mobilités et profils/sécurité (ceinture `1,68 %` vs `20,79 %` non-port, biais de déclaration documenté).

---

## Architecture du Projet

```text
Etude-Statistique-Accidents/
├── Code_R/                        # Volet 1 : Statistique, régression HC3 & spatial (2024)
│   ├── preparation_donnees.R      # Pipeline ETL R : nettoyage, imputations & enrichissement INSEE
│   ├── code_modelisation.R        # Tests bivariés, stepAIC, HC3, Wald, Moran I & Geary C
│   ├── export_figures.R           # Export des graphiques EDA du rapport
│   └── export_figures_annexes.R   # Export des graphiques annexes et cartes
│
├── Code_Python/                   # Volet 2 : Data Mining & Machine Learning (2024)
│   ├── Data_mining.ipynb          # Régression ML (parité stricte train/test avec R)
│   └── Classification_gravite.ipynb # Prolongement classification (alertes multi-victimes)
│
├── Decisionnel_BI/                # Volet 3 : Ingénierie Décisionnelle & Power BI (2021–2025)
│   ├── SQL/                       # DDL STAGING/ODS/DWH, indexation, recette tripartite & audit
│   ├── ETL/                       # Solution SSIS (5 packages .dtsx) + scripts Python API v2
│   ├── PowerBI/                   # Rapport 5 pages (.pbix), mesures DAX, thème JSON & REF_DEP
│   ├── Modele_decisionnel/        # Looping (.loo), dictionnaire, MCD, MLD et MPD
│   ├── Rapport/                   # RAPPORT_FINAL_MOURAD_TOGNIFODE.pdf, main.tex & figures/
│   └── README.md                  # Guide détaillé d'installation et d'exécution BI
│
├── Rapport/                       # Rapport LaTeX (Sections 1 à 7) & figures R/Python (300 dpi)
├── Ressources/                    # Données brutes BAAC 2024 / INSEE & tables consolidées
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
- **Enrichissement usagers & véhicules :** `nb_usagers`, `nb_vehicules_impliquees`, `age_moyen_usagers`, indicatrices de jeunes (`18–24 ans`) et seniors (`65+ ans`), `non_port_ceinture_casque`, `implique_pieton` et 5 indicatrices de typologie de véhicules (`voiture`, `moto`, `velo_edp`, `poids_lourd`, `transp_commun`).
- **Standardisation démographique :** intégration des populations légales INSEE 2024 (taux pour `100 000` habitants).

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
3. **Modélisation Machine Learning & classification (Python) :**
   ```bash
   jupyter notebook Code_Python/Data_mining.ipynb
   jupyter notebook Code_Python/Classification_gravite.ipynb
   ```
4. **Chaîne décisionnelle SQL Server / SSIS / Power BI (2021–2025) :**
   Consulter [Decisionnel_BI/README.md](Decisionnel_BI/README.md) pour la création des bases, l'exécution des pipelines Python/SSIS et l'ouverture du classeur `REPORTING_MOURAD_TOGNIFODE.pbix`.

---

## Technologies Utilisées

- **Langages & Formats :** R, Python (Jupyter), T-SQL, DAX, LaTeX
- **Data Science & Spatial (R) :** `tidyverse` (`dplyr`, `ggplot2`, `tidyr`, `readr`), `lubridate`, `MASS`, `lmtest`, `sandwich`, `spdep`, `sf`
- **Machine Learning (Python) :** `pandas`, `numpy`, `scikit-learn`, `xgboost`, `matplotlib`, `seaborn`
- **Data Engineering & BI :** SQL Server, SSMS, Visual Studio / SSIS (`.dtsx`), Power BI Desktop, Looping (MCD/MLD/MPD), API v2 `data.gouv.fr`
- **Sources :** ONISR / `data.gouv.fr` (BAAC 2021–2025) & INSEE (populations légales 2024)
