# Plateforme Décisionnelle — Accidents Corporels de la Circulation Routière (BAAC 2021–2025)

**Formation :** BUT 3 Science des Données — SAE Outil décisionnel & Rétroconception  
**Auteurs :** Arsène TOGNIFODE & Feras MOURAD  
**Source des données :** Fichiers BAAC ouverts du Ministère de l'Intérieur / ONISR ([data.gouv.fr](https://www.data.gouv.fr/fr/datasets/bases-de-donnees-annuelles-des-accidents-corporels-de-la-circulation-routiere-annees-de-2005-a-2024/) — Licence Ouverte Etalab 2.0)

---

## Vue d'ensemble du projet

Ce dépôt regroupe l'ensemble de la chaîne décisionnelle complète (*end-to-end*) construite autour des **Bases de données Annuelles des Accidents Corporels de la circulation routière (BAAC)** sur 5 millésimes consolidés (**2021 à 2025**) :

- **Rétroconception & Modélisation** : dictionnaire de données, MCD / MLD / MPD source et schéma dimensionnel en **constellation de Kimball** (7 dimensions, 2 tables de faits, clés techniques `tk_*`) sous Looping.
- **Architecture SQL Server 3 couches** : `BAAC_STAGING` (DSA brute) → `BAAC_ODS` (données nettoyées et typées) → `BAAC_DWH` (entrepôt en constellation : 7 dimensions avec membres sentinelles `tk_* = -1`, 2 tables de faits + table pont `BRIDGE_ACCIDENT_LIEU` conservant 100 % des lieux multiples 2023+).
- **Double chaîne ETL harmonisée** :
  - **SSIS (Visual Studio 2022)** : chargement complet (`ODS_BAAC.dtsx`, `LOAD_DWH.dtsx`, `MASTER_PIPELINE.dtsx`) et incrémental (`ODS_BAAC_INCREMENTAL.dtsx`, `LOAD_DWH_INCREMENTAL.dtsx`), alignés sur les mêmes nomenclatures ONISR et règles déterministes que Python.
  - **Pipeline Python automatisé** : interrogation de l'API `data.gouv.fr`, détection multi-couches (avec reprise automatique après incident sur `STAGING`/`ODS`/`DWH`), validation stricte des CSV (journalisation des rejets), alimentation transactionnelle ODS → DWH et recette tripartite sur 4 axes (accidents, lieux, véhicules, victimes : `0` écart).
- **Restitution BI (Power BI Desktop)** : tableau de bord interactif de **5 pages** (`PowerBI/REPORTING_MOURAD_TOGNIFODE.pbix`) enrichi de mesures DAX, d'un référentiel géographique complet (107 départements & DROM-COM) et d'une charte graphique dédiée.

### Chiffres clés consolidés (2021–2025)

| Indicateur | Valeur (2021–2025) |
|---|---:|
| Accidents corporels (`FAIT_ACCIDENT`) | **276 137** |
| Usagers impliqués (`FAIT_VICTIME`) | **633 262** |
| Victimes (tués + blessés, hors indemnes) | **364 474** |
| Personnes tuées | **17 114** |
| Blessés hospitalisés | **96 351** |
| Écart de réconciliation Staging / ODS / DWH | **0 (100 %)** |

---

## Architecture décisionnelle

```text
API data.gouv.fr (CSV BAAC : caracteristiques, lieux, vehicules, usagers)
        │
        ▼  import_staging_multi_annees.py (ou lancer_pipeline_baac.bat)
┌───────────────────────────┐
│  1. STAGING (BAAC_STAGING)│  4 tables STG_* brutes (NVARCHAR), idempotent par année
└─────────────┬─────────────┘
              │  ETL SSIS (ODS_BAAC*.dtsx) ou Python (etl_ods_dwh_sql.py)
              ▼
┌───────────────────────────┐
│  2. ODS (BAAC_ODS)        │  4 tables ODS_* nettoyées, typées (INT/DECIMAL), champs calculés
└─────────────┬─────────────┘
              │  ETL SSIS (LOAD_DWH*.dtsx) ou Python (etl_ods_dwh_sql.py)
              ▼
┌───────────────────────────┐
│  3. DWH (BAAC_DWH)        │  Constellation Kimball : 7 DIM_* + 2 faits + BRIDGE_ACCIDENT_LIEU
└─────────────┬─────────────┘
              │  Connexion directe SQL Server + REF_DEPARTEMENTS.csv
              ▼
┌───────────────────────────┐
│  4. BI (Power BI Desktop) │  PowerBI/REPORTING_MOURAD_TOGNIFODE.pbix (5 pages + DAX)
└───────────────────────────┘
```

### Modèle décisionnel en constellation

![Modèle décisionnel en constellation](Rapport/figures/conception_capture_c2_modele_decisionnel_initial.png)

---

## Structure du projet

| Dossier / Fichier | Rôle |
|---|---|
| `SQL/` | Scripts SQL Server (`01` à `06` : création Staging/ODS/DWH avec sentinelles `-1` et `BRIDGE_ACCIDENT_LIEU`, indexation, recette tripartite et audit qualité) + scripts de rétroconception Looping (`SQL/Modelisation/`) |
| `ETL/BAAC_ETL/` | Solution Visual Studio / SSIS (`BAAC_ETL.sln`, `BAAC_ETL.dtproj` et les 5 packages `.dtsx` harmonisés) |
| `ETL/Scripts/` | Pipeline automatisé (`import_staging_multi_annees.py` via API `data.gouv.fr`, `etl_ods_dwh_sql.py` transactionnel ODS → DWH et lanceur `lancer_pipeline_baac.bat`) |
| `PowerBI/` | Rapport Power BI (`REPORTING_MOURAD_TOGNIFODE.pbix`), mesures DAX (`mesures_*.dax`), thème (`theme_baac.json`) et référentiel géographique (`REF_DEPARTEMENTS.csv`) |
| `Modele_decisionnel/` | Fichier Looping (`modele_decisionel.loo`), dictionnaire de données et documents MCD / MLD / MPD (`01_*` à `04_*`) |
| `Rapport/` | Rapport final PDF (`RAPPORT_FINAL_MOURAD_TOGNIFODE.pdf`), source LaTeX (`main.tex`) et figures (`figures/`) |
| `Documentation/` | Documentation officielle ONISR des variables BAAC (`description-des-bases-de-donnees-annuelles.pdf`) |

> **Note sur `Data/`** : Les 20 fichiers CSV bruts (~158 Mo) ne sont pas versionnés sur GitHub (`.gitignore`). Ils sont téléchargés automatiquement dans `Data/` par `import_staging_multi_annees.py` depuis l'API officielle `data.gouv.fr`.

---

## Prérequis

- **SQL Server 2022/2025 Express** (ou édition supérieure) + **SSMS**
- **ODBC Driver 17 for SQL Server** et **Microsoft OLE DB Driver for SQL Server (`MSOLEDBSQL`)**
- **Python 3.10+** avec les dépendances listées dans `requirements.txt`
- **Visual Studio 2022** avec l'extension *SQL Server Integration Services Projects* (`ProtectionLevel = DontSaveSensitive` pour ouverture portable sans clé utilisateur)
- **Microsoft Power BI Desktop** (pour ouvrir `PowerBI/REPORTING_MOURAD_TOGNIFODE.pbix`)

---

## Installation et exécution

### 1. Installer les dépendances Python

```bash
pip install -r requirements.txt
```

### 2. Créer les 3 bases SQL Server (`BAAC_STAGING`, `BAAC_ODS`, `BAAC_DWH`)

Exécuter les 4 scripts DDL/indexation dans l'ordre sous SSMS :
1. `SQL/01_create_BAAC_STAGING.sql` — crée `BAAC_STAGING`, les 4 tables `STG_*` (avec `inter`, `long_`, `plan_` et types `NVARCHAR` bornés compatibles SSIS) et leurs index.
2. `SQL/02_create_BAAC_ODS.sql` — crée `BAAC_ODS` et les 4 tables `ODS_*` typées.
3. `SQL/03_create_BAAC_DWH.sql` — crée `BAAC_DWH`, les 7 dimensions (avec sentinelles `-1`), les 2 tables de faits (`Num_Acc` en PK/dimension dégénérée), `BRIDGE_ACCIDENT_LIEU` (avec FK vers `FAIT_ACCIDENT`) et initialise `DIM_GRAVITE`.
4. `SQL/04_indexation_BAAC_ODS.sql` — crée les 4 index non-clusterisés `(annee_source, Num_Acc)` sur `BAAC_ODS` pour accélérer les chargements incrémentaux.

*(Après chargement, `SQL/05_recette_tripartite_STG_ODS_DWH.sql` et `SQL/06_audit_qualite_lookups_DWH.sql` permettent de contrôler l'absence d'écart sur l'ensemble des millésimes.)*

### 3. Adapter le nom de l'instance SQL Server

Les scripts Python lisent `BAAC_SQL_SERVER` (défaut : `LAPTOP-80C6VBPV\SQLEXPRESS`) et détectent automatiquement `ODBC Driver 18/17 for SQL Server` (surchargeable via `BAAC_ODBC_DRIVER`). Pour un test à blanc sans écriture, lancer `python ETL/Scripts/import_staging_multi_annees.py --dry-run`. Pour les packages SSIS, adapter les *Connection Managers* dans Visual Studio si besoin.

### Gestion des lieux multiples (2023–2025)

Depuis le millésime 2023, l'ONISR peut enregistrer plusieurs lignes dans `lieux.csv` pour un même accident (~28,8 % des cas aux intersections). L'entrepôt applique une double garantie :
- **Conservation intégrale** : 100 % des lignes de `ODS_LIEUX` sont chargées dans `BRIDGE_ACCIDENT_LIEU` avec leur rang et un facteur de pondération Kimball (`poids_lieu = 1 / nb_lieux`).
- **Voie principale déterministe sur `FAIT_ACCIDENT`** : sélection reproductible priorisant la ligne la plus complète (`vma > 0`, `circ > 0`, `surf > 0`, `nbv > 0`, `voie` renseignée), préservant l'additivité stricte des indicateurs Power BI sans double-comptage.

### 4. Lancer le pipeline complet

- **Via le script batch Windows** : double-cliquer sur `ETL/Scripts/lancer_pipeline_baac.bat` (journalisé dans `pipeline_baac.log`).
- **En ligne de commande** :
  ```bash
  python ETL/Scripts/import_staging_multi_annees.py
  ```
- **Ou pour rejouer uniquement ODS → DWH sur un millésime précis** :
  ```bash
  python ETL/Scripts/etl_ods_dwh_sql.py 2025
  ```
- **Ou via SSIS** : ouvrir `ETL/BAAC_ETL/BAAC_ETL.sln` dans Visual Studio et exécuter `MASTER_PIPELINE.dtsx` (chargement complet) ou les packages `*_INCREMENTAL.dtsx`.

### 5. Consulter la restitution Power BI

Ouvrir `PowerBI/REPORTING_MOURAD_TOGNIFODE.pbix` dans Power BI Desktop et actualiser la source SQL Server (`BAAC_DWH`) si nécessaire.

---

## Aperçu du tableau de bord Power BI

| Page 1 — Vue d'ensemble | Page 2 — Territoire |
| :---: | :---: |
| ![Vue d'ensemble](Rapport/figures/powerbi_page1_vue_ensemble.png) | ![Territoire](Rapport/figures/powerbi_page2_territoire.png) |

| Page 3 — Conditions & Routes | Page 4 — Véhicules & Mobilités |
| :---: | :---: |
| ![Conditions & Routes](Rapport/figures/powerbi_page3_conditions_routes.png) | ![Véhicules & Mobilités](Rapport/figures/powerbi_page4_vehicules_mobilites.png) |

| Page 5 — Profil & Sécurité |
| :---: |
| ![Profil & Sécurité](Rapport/figures/powerbi_page5_profil_securite.png) |
