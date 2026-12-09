-- =====================================================================
--  01 — CRÉATION DE LA ZONE DE STAGING (DSA) : BAAC_STAGING
--  Projet : Plateforme Décisionnelle BAAC (2021–2025)
--  SGBD   : Microsoft SQL Server 2017+ (T-SQL)
-- =====================================================================
--  Notes techniques :
--    1. Les colonnes sont typées en NVARCHAR de taille fixe (DT_WSTR)
--       et non en NVARCHAR(MAX) (DT_NTEXT) afin d'assurer une compatibilité
--       totale avec les packages SSIS (ODS_BAAC*.dtsx) sans erreur 0x80040E21.
--    2. Les mots réservés SQL Server sont renommés conformément au pipeline
--       Python (import_staging_multi_annees.py) et aux flux SSIS :
--         int  -> inter
--         long -> long_
--         plan -> plan_
--    3. La casse des colonnes (minuscules + Num_Acc) correspond exactement
--       à la normalisation effectuée par import_staging_multi_annees.py.
-- =====================================================================

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'BAAC_STAGING')
BEGIN
    CREATE DATABASE BAAC_STAGING
        COLLATE French_CI_AS;
END
GO

USE BAAC_STAGING;
GO

-- =====================================================================
--  1. SUPPRESSION PROPRE DES TABLES EXISTANTES
-- =====================================================================
IF OBJECT_ID('dbo.STG_USAGERS', 'U')         IS NOT NULL DROP TABLE dbo.STG_USAGERS;
IF OBJECT_ID('dbo.STG_VEHICULES', 'U')       IS NOT NULL DROP TABLE dbo.STG_VEHICULES;
IF OBJECT_ID('dbo.STG_LIEUX', 'U')           IS NOT NULL DROP TABLE dbo.STG_LIEUX;
IF OBJECT_ID('dbo.STG_CARACTERISTIQUES', 'U') IS NOT NULL DROP TABLE dbo.STG_CARACTERISTIQUES;
GO

-- =====================================================================
--  2. CRÉATION DES 4 TABLES DE STAGING
-- =====================================================================

-- 2.1 STG_CARACTERISTIQUES (Source : caracteristiques-XXXX.csv)
CREATE TABLE dbo.STG_CARACTERISTIQUES (
    Num_Acc         NVARCHAR(20),
    jour            NVARCHAR(10),
    mois            NVARCHAR(10),
    an              NVARCHAR(10),
    hrmn            NVARCHAR(10),
    lum             NVARCHAR(10),
    dep             NVARCHAR(10),
    com             NVARCHAR(10),
    agg             NVARCHAR(10),
    inter           NVARCHAR(10),       -- Renommé depuis 'int' (mot réservé SQL)
    atm             NVARCHAR(10),
    col             NVARCHAR(10),
    adr             NVARCHAR(500),
    lat             NVARCHAR(50),       -- Coordonnées brutes avec virgule décimale
    long_           NVARCHAR(50),       -- Renommé depuis 'long' (mot réservé SQL)
    annee_source    INT,
    date_chargement DATETIME DEFAULT GETDATE()
);
GO

-- 2.2 STG_LIEUX (Source : lieux-XXXX.csv)
CREATE TABLE dbo.STG_LIEUX (
    Num_Acc         NVARCHAR(20),
    catr            NVARCHAR(10),
    voie            NVARCHAR(500),
    v1              NVARCHAR(20),
    v2              NVARCHAR(20),
    circ            NVARCHAR(10),
    nbv             NVARCHAR(20),       -- Élargi à 20 (tolère les valeurs brutes '#ERREUR')
    vosp            NVARCHAR(10),
    prof            NVARCHAR(10),
    pr              NVARCHAR(20),
    pr1             NVARCHAR(20),
    plan_           NVARCHAR(10),       -- Renommé depuis 'plan' (mot réservé SQL)
    lartpc          NVARCHAR(20),
    larrout         NVARCHAR(20),
    surf            NVARCHAR(10),
    infra           NVARCHAR(10),
    situ            NVARCHAR(10),
    vma             NVARCHAR(10),
    annee_source    INT,
    date_chargement DATETIME DEFAULT GETDATE()
);
GO

-- 2.3 STG_VEHICULES (Source : vehicules-XXXX.csv)
CREATE TABLE dbo.STG_VEHICULES (
    Num_Acc         NVARCHAR(20),
    id_vehicule     NVARCHAR(20),
    num_veh         NVARCHAR(20),
    senc            NVARCHAR(10),
    catv            NVARCHAR(10),
    obs             NVARCHAR(10),
    obsm            NVARCHAR(10),
    choc            NVARCHAR(10),
    manv            NVARCHAR(10),
    motor           NVARCHAR(10),
    occutc          NVARCHAR(10),
    annee_source    INT,
    date_chargement DATETIME DEFAULT GETDATE()
);
GO

-- 2.4 STG_USAGERS (Source : usagers-XXXX.csv)
CREATE TABLE dbo.STG_USAGERS (
    Num_Acc         NVARCHAR(20),
    id_usager       NVARCHAR(20),
    id_vehicule     NVARCHAR(20),
    num_veh         NVARCHAR(20),
    place           NVARCHAR(10),
    catu            NVARCHAR(10),
    grav            NVARCHAR(10),
    sexe            NVARCHAR(10),
    an_nais         NVARCHAR(10),
    trajet          NVARCHAR(10),
    secu1           NVARCHAR(10),
    secu2           NVARCHAR(10),
    secu3           NVARCHAR(10),
    locp            NVARCHAR(10),
    actp            NVARCHAR(10),
    etatp           NVARCHAR(10),
    annee_source    INT,
    date_chargement DATETIME DEFAULT GETDATE()
);
GO

-- =====================================================================
--  3. INDEX CIBLÉS POUR L'INGESTION INCRÉMENTALE PAR MILLÉSIME
-- =====================================================================
CREATE NONCLUSTERED INDEX IX_STG_CARACT_Annee ON dbo.STG_CARACTERISTIQUES (annee_source);
CREATE NONCLUSTERED INDEX IX_STG_LIEUX_Annee  ON dbo.STG_LIEUX (annee_source);
CREATE NONCLUSTERED INDEX IX_STG_VEH_Annee    ON dbo.STG_VEHICULES (annee_source);
CREATE NONCLUSTERED INDEX IX_STG_USA_Annee    ON dbo.STG_USAGERS (annee_source);
GO
