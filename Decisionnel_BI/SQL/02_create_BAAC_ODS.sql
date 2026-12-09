-- =====================================================================
--  02 — CRÉATION DE L'OPERATIONAL DATA STORE (ODS) : BAAC_ODS
--  Projet : Plateforme Décisionnelle BAAC (2021–2025)
--  SGBD   : Microsoft SQL Server 2017+ (T-SQL)
-- =====================================================================
--  Notes techniques :
--    1. Données nettoyées, typées (INT, DECIMAL) et enrichies (heure,
--       minute_acc, age_usager) à la granularité source (4 tables).
--    2. Schéma aligné à 100 % avec les packages SSIS (ODS_BAAC.dtsx,
--       ODS_BAAC_INCREMENTAL.dtsx) et le pipeline Python (etl_ods_dwh_sql.py).
--    3. Inclut les 4 index non-clustered ciblés pour accélérer le
--       chargement incrémental vers BAAC_DWH par millésime.
-- =====================================================================

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'BAAC_ODS')
BEGIN
    CREATE DATABASE BAAC_ODS
        COLLATE French_CI_AS;
END
GO

USE BAAC_ODS;
GO

-- =====================================================================
--  1. SUPPRESSION PROPRE DES TABLES EXISTANTES
-- =====================================================================
IF OBJECT_ID('dbo.ODS_USAGERS', 'U')         IS NOT NULL DROP TABLE dbo.ODS_USAGERS;
IF OBJECT_ID('dbo.ODS_VEHICULES', 'U')       IS NOT NULL DROP TABLE dbo.ODS_VEHICULES;
IF OBJECT_ID('dbo.ODS_LIEUX', 'U')           IS NOT NULL DROP TABLE dbo.ODS_LIEUX;
IF OBJECT_ID('dbo.ODS_CARACTERISTIQUES', 'U') IS NOT NULL DROP TABLE dbo.ODS_CARACTERISTIQUES;
GO

-- =====================================================================
--  2. CRÉATION DES 4 TABLES ODS
-- =====================================================================

-- 2.1 ODS_CARACTERISTIQUES (1 ligne = 1 accident)
CREATE TABLE dbo.ODS_CARACTERISTIQUES (
    Num_Acc         NVARCHAR(20)    NOT NULL,
    jour            INT,
    mois            INT,
    an              INT,
    hrmn            NVARCHAR(10),
    heure           INT,            -- Extrait de hrmn
    minute_acc      INT,            -- Extrait de hrmn
    lum             INT,
    dep             NVARCHAR(10),   -- Élargi à 10 (Corse 2A/2B, DROM-COM 97X/98X)
    com             NVARCHAR(10),
    agg             INT,
    inter           INT,
    atm             INT,
    col             INT,
    adr             NVARCHAR(500),
    lat             DECIMAL(11,8),  -- Calibré à 8 décimales (WGS84)
    long_           DECIMAL(11,8),  -- Calibré à 8 décimales (WGS84)
    annee_source    INT,
    date_chargement DATETIME DEFAULT GETDATE()
);
GO

-- 2.2 ODS_LIEUX (Caractéristiques des voies)
CREATE TABLE dbo.ODS_LIEUX (
    Num_Acc         NVARCHAR(20)    NOT NULL,
    catr            INT,
    voie            NVARCHAR(500),
    v1              NVARCHAR(20),
    v2              NVARCHAR(20),
    circ            INT,
    nbv             INT,
    vosp            INT,
    prof            INT,
    pr              NVARCHAR(20),
    pr1             NVARCHAR(20),
    plan_           INT,
    lartpc          DECIMAL(8,2),
    larrout         DECIMAL(8,2),
    surf            INT,
    infra           INT,
    situ            INT,
    vma             INT,
    annee_source    INT,
    date_chargement DATETIME DEFAULT GETDATE()
);
GO

-- 2.3 ODS_VEHICULES (Véhicules impliqués)
CREATE TABLE dbo.ODS_VEHICULES (
    Num_Acc         NVARCHAR(20)    NOT NULL,
    id_vehicule     NVARCHAR(20)    NOT NULL,
    num_veh         NVARCHAR(20),
    senc            INT,
    catv            INT,
    obs             INT,
    obsm            INT,
    choc            INT,
    manv            INT,
    motor           INT,
    occutc          INT,
    annee_source    INT,
    date_chargement DATETIME DEFAULT GETDATE()
);
GO

-- 2.4 ODS_USAGERS (Usagers & victimes)
CREATE TABLE dbo.ODS_USAGERS (
    Num_Acc         NVARCHAR(20)    NOT NULL,
    id_usager       NVARCHAR(20)    NOT NULL,
    id_vehicule     NVARCHAR(20),
    num_veh         NVARCHAR(20),
    place           INT,
    catu            INT,
    grav            INT,
    sexe            INT,
    an_nais         INT,
    age_usager      INT,            -- Calculé : annee_source - an_nais (-1 si inconnu)
    trajet          INT,
    secu1           INT,
    secu2           INT,
    secu3           INT,
    locp            INT,
    actp            NVARCHAR(10),   -- Alphanumérique (codes A, B, etc.)
    etatp           INT,
    annee_source    INT,
    date_chargement DATETIME DEFAULT GETDATE()
);
GO

-- =====================================================================
--  3. INDEX CIBLÉS POUR LE CHARGEMENT INCRÉMENTAL VERS BAAC_DWH
-- =====================================================================
CREATE NONCLUSTERED INDEX IX_ODS_CARACT_Annee
    ON dbo.ODS_CARACTERISTIQUES (annee_source, Num_Acc);

CREATE NONCLUSTERED INDEX IX_ODS_LIEUX_Annee
    ON dbo.ODS_LIEUX (annee_source, Num_Acc, catr);

CREATE NONCLUSTERED INDEX IX_ODS_VEH_Annee
    ON dbo.ODS_VEHICULES (annee_source, Num_Acc)
    INCLUDE (id_vehicule);

CREATE NONCLUSTERED INDEX IX_ODS_USA_Annee
    ON dbo.ODS_USAGERS (annee_source, Num_Acc)
    INCLUDE (id_usager, grav);
GO
