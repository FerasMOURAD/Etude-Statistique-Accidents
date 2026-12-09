# MPD — Modèle Physique de Données (SQL Server)
## Chaîne décisionnelle sur les accidents corporels (2021–2025)

> SGBD cible : **Microsoft SQL Server 2022/2025 Express (T-SQL)**  
> Encodage : **UTF-8 / NVARCHAR (Unicode)**  
> Scripts exécutables faisant foi :
> - `SQL/01_create_BAAC_STAGING.sql` — Couche **Staging** (ingestion brute `NVARCHAR`, tolérante aux anomalies CSV)
> - `SQL/02_create_BAAC_ODS.sql` — Couche **ODS** (typage fort, nettoyage GPS/heures/âges, conservation `1:n` des lieux)
> - `SQL/03_create_BAAC_DWH.sql` — Couche **DWH** (constellation : 7 dimensions + sentinelles `-1`, 2 faits, 1 table pont `BRIDGE_ACCIDENT_LIEU` + index)
> - `SQL/04_indexation_BAAC_ODS.sql` — Indexation de la couche ODS `(annee_source, Num_Acc)` pour le chargement incrémental
> - `SQL/05_recette_tripartite_STG_ODS_DWH.sql` et `SQL/06_audit_qualite_lookups_DWH.sql` — Contrôles de réconciliation et qualité DWH
> - `SQL/Modelisation/schema_complet_baac.sql` et `SQL/Modelisation/looping_retroconception_complet.sql` — Schéma normalisé de rétroconception (avec les 28 tables de nomenclatures `REF_*`)

---

## Architecture physique en 3 bases SQL Server

| Base SQL Server | Rôle | Tables principales | Stratégie de chargement |
|---|---|---|---|
| **`BAAC_STAGING`** | Zone d'atterrissage brute (100 % texte `NVARCHAR`) | `STG_CARACTERISTIQUES`, `STG_LIEUX`, `STG_VEHICULES`, `STG_USAGERS` | Ingestion Python incrémentale par `annee_source` avec détection stricte des rejets CSV |
| **`BAAC_ODS`** | Zone intégrée, typée et nettoyée | `ODS_CARACTERISTIQUES`, `ODS_LIEUX`, `ODS_VEHICULES`, `ODS_USAGERS` | Purge par `annee_source` + typage `TRY_CAST` / `TRY_CONVERT` (`ODS_BAAC_INCREMENTAL.dtsx` ou `etl_ods_dwh_sql.py`) |
| **`BAAC_DWH`** | Entrepôt décisionnel en constellation | 7 dimensions (`DIM_TEMPS`, `DIM_LOCALISATION`, `DIM_CONDITIONS`, `DIM_LIEU_ROUTE`, `DIM_VEHICULE`, `DIM_PROFIL_USAGER`, `DIM_GRAVITE`), 2 faits (`FAIT_ACCIDENT`, `FAIT_VICTIME`), 1 table pont (`BRIDGE_ACCIDENT_LIEU`) | Alimentation différentielle des dimensions (`NOT EXISTS`), rechargement incrémental des faits et du pont (`LOAD_DWH_INCREMENTAL.dtsx` ou `etl_ods_dwh_sql.py`) |

---

## Extrait synthétique T-SQL (couche ODS — `SQL/02_create_BAAC_ODS.sql`)

```sql
USE BAAC_ODS;
GO

CREATE TABLE dbo.ODS_CARACTERISTIQUES (
    Num_Acc       NVARCHAR(20)  NOT NULL PRIMARY KEY,
    jour          INT           NULL,
    mois          INT           NULL,
    an            INT           NULL,
    hrmn          NVARCHAR(10)  NULL,
    heure         INT           NULL,
    minute_acc    INT           NULL,
    lum           INT           NULL,
    dep           NVARCHAR(10)  NULL,
    com           NVARCHAR(10)  NULL,
    agg           INT           NULL,
    inter         INT           NULL,
    atm           INT           NULL,
    col           INT           NULL,
    adr           NVARCHAR(500) NULL,
    lat           DECIMAL(11,8) NULL,
    long_         DECIMAL(11,8) NULL,
    annee_source  INT           NOT NULL
);

CREATE TABLE dbo.ODS_LIEUX (
    id_lieu       INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Num_Acc       NVARCHAR(20)      NOT NULL,
    catr          INT               NULL,
    voie          NVARCHAR(500)     NULL,
    v1            NVARCHAR(20)      NULL,
    v2            NVARCHAR(20)      NULL,
    circ          INT               NULL,
    nbv           INT               NULL,
    vosp          INT               NULL,
    prof          INT               NULL,
    pr            NVARCHAR(20)      NULL,
    pr1           NVARCHAR(20)      NULL,
    plan_         INT               NULL,
    lartpc        NVARCHAR(20)      NULL,
    larrout       DECIMAL(10,2)     NULL,
    surf          INT               NULL,
    infra         INT               NULL,
    situ          INT               NULL,
    vma           INT               NULL,
    annee_source  INT               NOT NULL
);

CREATE TABLE dbo.ODS_VEHICULES (
    Num_Acc       NVARCHAR(20) NOT NULL,
    id_vehicule   NVARCHAR(50) NOT NULL,
    num_veh       NVARCHAR(20) NULL,
    senc          INT          NULL,
    catv          INT          NULL,
    obs           INT          NULL,
    obsm          INT          NULL,
    choc          INT          NULL,
    manv          INT          NULL,
    motor         INT          NULL,
    occutc        INT          NULL,
    annee_source  INT          NOT NULL,
    CONSTRAINT PK_ODS_VEHICULES PRIMARY KEY (Num_Acc, id_vehicule)
);

CREATE TABLE dbo.ODS_USAGERS (
    Num_Acc       NVARCHAR(20) NOT NULL,
    id_usager     NVARCHAR(50) NOT NULL,
    id_vehicule   NVARCHAR(50) NULL,
    num_veh       NVARCHAR(20) NULL,
    place         INT          NULL,
    catu          INT          NULL,
    grav          INT          NULL,
    sexe          INT          NULL,
    an_nais       INT          NULL,
    age_usager    INT          NULL,
    trajet        INT          NULL,
    secu1         INT          NULL,
    secu2         INT          NULL,
    secu3         INT          NULL,
    locp          INT          NULL,
    actp          NVARCHAR(10) NULL,
    etatp         INT          NULL,
    annee_source  INT          NOT NULL,
    CONSTRAINT PK_ODS_USAGERS PRIMARY KEY (Num_Acc, id_usager)
);
```

---

## Notes de modélisation physique (SQL Server)

| Aspect | Choix retenu | Justification |
|---|---|---|
| **Types chaînes** | `NVARCHAR` (Unicode) | Prise en charge native des accents français, adresses longues (`voie NVARCHAR(500)`), et identifiants alphanumériques ONISR (`id_vehicule`, `id_usager`, `pr`, `pr1`) |
| **Clé primaire `ODS_LIEUX`** | `id_lieu INT IDENTITY(1,1)` | Indispensable depuis le millésime 2023 où ~28,8 % des accidents possèdent plusieurs lignes de lieux (`1:n`) |
| **Coordonnées GPS** | `DECIMAL(11,8)` | Précision WGS84 adaptée aux 6–8 décimales fournies par l'ONISR ; valeur sentinelle `-999` lors des jointures ETL (évite toute collision avec le méridien `0°` qui traverse la France) |
| **Codes inconnus (`-1` / `NULL`)** | Normalisation à `-1` dans les dimensions + membres sentinelles `tk_* = -1` | Évite les échecs silencieux de `Lookup` SSIS (`NULL != -1`) et garantit 0 ligne perdue dans les tables de faits |
| **Table pont `BRIDGE_ACCIDENT_LIEU`** | `(Num_Acc, rang_lieu)` + `poids_lieu DECIMAL(6,4)` | Préserve l'intégralité des `324 044` lieux (2021–2025) tout en maintenant le grain exact de `FAIT_ACCIDENT` (`276 137` accidents) |
| **Indexation** | Index non-clusterisés sur les clés étrangères (`tk_*`) et `annee_source` | Accélère les agrégations Power BI (mode Import) et les purges/rechargements incrémentaux par millésime |
