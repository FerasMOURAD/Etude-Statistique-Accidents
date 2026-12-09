-- =====================================================================
--  03 — CRÉATION DU DATA WAREHOUSE EN CONSTELLATION : BAAC_DWH
--  Projet : Plateforme Décisionnelle BAAC (2021–2025)
--  SGBD   : Microsoft SQL Server 2017+ (T-SQL)
-- =====================================================================
--  Architecture Kimball :
--    • 7 Dimensions avec clés techniques (tk_* INT IDENTITY(1,1))
--      + membres sentinelles « Non renseigné » (tk_* = -1) sur les
--      6 dimensions variables (et tk_gravite = 5 sur DIM_GRAVITE).
--    • 2 Tables de Faits (FAIT_ACCIDENT, FAIT_VICTIME) 100 % numériques.
--    • 1 Table pont dédiée (BRIDGE_ACCIDENT_LIEU) conservant 100 % des
--      lignes multi-lieux (2023+) avec poids_lieu anti double-comptage.
-- =====================================================================

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'BAAC_DWH')
BEGIN
    CREATE DATABASE BAAC_DWH
        COLLATE French_CI_AS;
END
GO

USE BAAC_DWH;
GO

-- =====================================================================
--  1. SUPPRESSION PROPRE DES ANCIENNES TABLES
-- =====================================================================
IF OBJECT_ID('dbo.BRIDGE_ACCIDENT_LIEU', 'U') IS NOT NULL DROP TABLE dbo.BRIDGE_ACCIDENT_LIEU;
IF OBJECT_ID('dbo.FAIT_VICTIME', 'U')         IS NOT NULL DROP TABLE dbo.FAIT_VICTIME;
IF OBJECT_ID('dbo.FAIT_ACCIDENT', 'U')        IS NOT NULL DROP TABLE dbo.FAIT_ACCIDENT;

IF OBJECT_ID('dbo.DIM_TEMPS', 'U')            IS NOT NULL DROP TABLE dbo.DIM_TEMPS;
IF OBJECT_ID('dbo.DIM_LOCALISATION', 'U')     IS NOT NULL DROP TABLE dbo.DIM_LOCALISATION;
IF OBJECT_ID('dbo.DIM_CONDITIONS', 'U')       IS NOT NULL DROP TABLE dbo.DIM_CONDITIONS;
IF OBJECT_ID('dbo.DIM_LIEU_ROUTE', 'U')       IS NOT NULL DROP TABLE dbo.DIM_LIEU_ROUTE;
IF OBJECT_ID('dbo.DIM_VEHICULE', 'U')         IS NOT NULL DROP TABLE dbo.DIM_VEHICULE;
IF OBJECT_ID('dbo.DIM_PROFIL_USAGER', 'U')    IS NOT NULL DROP TABLE dbo.DIM_PROFIL_USAGER;
IF OBJECT_ID('dbo.DIM_GRAVITE', 'U')          IS NOT NULL DROP TABLE dbo.DIM_GRAVITE;
GO

-- =====================================================================
--  2. LES 7 DIMENSIONS AVEC CLÉS TECHNIQUES (TK_...)
-- =====================================================================

-- 2.1 DIM_TEMPS
CREATE TABLE dbo.DIM_TEMPS (
    tk_temps            INT IDENTITY(1,1) PRIMARY KEY,
    date_complete       DATE,
    jour                INT,
    mois                INT,
    annee               INT,
    nom_mois            NVARCHAR(20),
    trimestre           INT,
    semestre            INT,
    heure               INT,
    minute_acc          INT,
    tranche_horaire     NVARCHAR(30),
    periode_journee     NVARCHAR(20)
);
GO

-- 2.2 DIM_LOCALISATION
CREATE TABLE dbo.DIM_LOCALISATION (
    tk_localisation     INT IDENTITY(1,1) PRIMARY KEY,
    dep                 NVARCHAR(10),
    nom_departement     NVARCHAR(100),
    code_commune        NVARCHAR(10),
    agg_code            INT,
    agg_libelle         NVARCHAR(50),
    adr                 NVARCHAR(500),
    lat                 DECIMAL(11,8),
    long_               DECIMAL(11,8)
);
GO

-- 2.3 DIM_CONDITIONS
CREATE TABLE dbo.DIM_CONDITIONS (
    tk_conditions       INT IDENTITY(1,1) PRIMARY KEY,
    lum_code            INT,
    lum_libelle         NVARCHAR(50),
    atm_code            INT,
    atm_libelle         NVARCHAR(50),
    col_code            INT,
    col_libelle         NVARCHAR(100),
    inter_code          INT,
    inter_libelle       NVARCHAR(50)
);
GO

-- 2.4 DIM_LIEU_ROUTE
CREATE TABLE dbo.DIM_LIEU_ROUTE (
    tk_lieu_route       INT IDENTITY(1,1) PRIMARY KEY,
    catr_code           INT,
    catr_libelle        NVARCHAR(50),
    circ_code           INT,
    circ_libelle        NVARCHAR(50),
    nbv                 INT,
    vosp_code           INT,
    prof_code           INT,
    plan_code           INT,
    surf_code           INT,
    surf_libelle        NVARCHAR(50),
    infra_code          INT,
    situ_code           INT,
    vma                 INT,
    tranche_vitesse     NVARCHAR(30)
);
GO

-- 2.5 DIM_VEHICULE
CREATE TABLE dbo.DIM_VEHICULE (
    tk_vehicule         INT IDENTITY(1,1) PRIMARY KEY,
    catv_code           INT,
    catv_libelle        NVARCHAR(100),
    senc_code           INT,
    obs_code            INT,
    obsm_code           INT,
    choc_code           INT,
    choc_libelle        NVARCHAR(50),
    manv_code           INT,
    motor_code          INT,
    motor_libelle       NVARCHAR(50)
);
GO

-- 2.6 DIM_PROFIL_USAGER
CREATE TABLE dbo.DIM_PROFIL_USAGER (
    tk_profil_usager    INT IDENTITY(1,1) PRIMARY KEY,
    catu_code           INT,
    catu_libelle        NVARCHAR(50),
    sexe_code           INT,
    sexe_libelle        NVARCHAR(20),
    an_nais             INT,
    age_usager          INT,
    tranche_age         NVARCHAR(30),
    trajet_code         INT,
    trajet_libelle      NVARCHAR(50),
    secu1               INT,
    secu2               INT,
    secu3               INT
);
GO

-- 2.7 DIM_GRAVITE
CREATE TABLE dbo.DIM_GRAVITE (
    tk_gravite          INT IDENTITY(1,1) PRIMARY KEY,
    grav_code           INT,
    grav_libelle        NVARCHAR(50),
    ordre_gravite       INT
);
GO

-- =====================================================================
--  3. LES 2 TABLES DE FAITS (CLÉS TECHNIQUES TK_, DIMENSION DÉGÉNÉRÉE Num_Acc)
-- =====================================================================

-- 3.1 FAIT_ACCIDENT (grain : 1 accident corporel, relié à sa voie principale et à BRIDGE_ACCIDENT_LIEU via Num_Acc)
CREATE TABLE dbo.FAIT_ACCIDENT (
    -- Dimension dégénérée & clé primaire clusterisée (supprime le Heap et relie BRIDGE_ACCIDENT_LIEU / FAIT_VICTIME)
    Num_Acc             NVARCHAR(20) NOT NULL,

    -- Clés Étrangères Techniques (100 % TK_)
    tk_temps            INT NOT NULL,
    tk_localisation     INT NOT NULL,
    tk_conditions       INT NOT NULL,
    tk_lieu_route       INT NOT NULL,

    -- Mesures Numériques Agrégées
    nb_vehicules_impliques      INT DEFAULT 0,
    nb_usagers_impliques        INT DEFAULT 0,
    nb_tues                     INT DEFAULT 0,
    nb_blesses_hospitalises     INT DEFAULT 0,
    nb_blesses_legers           INT DEFAULT 0,
    nb_indemnes                 INT DEFAULT 0,
    annee_source                INT,
    date_chargement             DATETIME DEFAULT GETDATE(),

    -- Clé primaire et contraintes d'intégrité référentielle
    CONSTRAINT PK_FAIT_ACCIDENT  PRIMARY KEY CLUSTERED (Num_Acc),
    CONSTRAINT FK_FAIT_ACC_TEMPS FOREIGN KEY (tk_temps)        REFERENCES dbo.DIM_TEMPS(tk_temps),
    CONSTRAINT FK_FAIT_ACC_LOC   FOREIGN KEY (tk_localisation) REFERENCES dbo.DIM_LOCALISATION(tk_localisation),
    CONSTRAINT FK_FAIT_ACC_COND  FOREIGN KEY (tk_conditions)   REFERENCES dbo.DIM_CONDITIONS(tk_conditions),
    CONSTRAINT FK_FAIT_ACC_ROUTE FOREIGN KEY (tk_lieu_route)   REFERENCES dbo.DIM_LIEU_ROUTE(tk_lieu_route)
);
GO

-- 3.2 FAIT_VICTIME (grain : 1 usager impliqué ; Num_Acc permet DISTINCTCOUNT d'accidents sur Pages 4-5)
CREATE TABLE dbo.FAIT_VICTIME (
    -- Dimension dégénérée (lien direct vers FAIT_ACCIDENT et BRIDGE_ACCIDENT_LIEU)
    Num_Acc             NVARCHAR(20) NOT NULL,

    -- Clés Étrangères Techniques (100 % TK_)
    tk_temps            INT NOT NULL,
    tk_localisation     INT NOT NULL,
    tk_conditions       INT NOT NULL,
    tk_lieu_route       INT NOT NULL,
    tk_vehicule         INT NOT NULL,
    tk_profil_usager    INT NOT NULL,
    tk_gravite          INT NOT NULL,

    -- Mesures Numériques & Indicateurs Booléens
    nb_victimes         INT DEFAULT 1,
    est_tue             INT DEFAULT 0,
    est_hospitalise     INT DEFAULT 0,
    est_blesse_leger    INT DEFAULT 0,
    est_indemne         INT DEFAULT 0,
    annee_source        INT,
    date_chargement     DATETIME DEFAULT GETDATE(),

    -- Contraintes d'intégrité référentielle
    CONSTRAINT FK_FAIT_VIC_ACC   FOREIGN KEY (Num_Acc)          REFERENCES dbo.FAIT_ACCIDENT(Num_Acc),
    CONSTRAINT FK_FAIT_VIC_TEMPS FOREIGN KEY (tk_temps)         REFERENCES dbo.DIM_TEMPS(tk_temps),
    CONSTRAINT FK_FAIT_VIC_LOC   FOREIGN KEY (tk_localisation)  REFERENCES dbo.DIM_LOCALISATION(tk_localisation),
    CONSTRAINT FK_FAIT_VIC_COND  FOREIGN KEY (tk_conditions)    REFERENCES dbo.DIM_CONDITIONS(tk_conditions),
    CONSTRAINT FK_FAIT_VIC_ROUTE FOREIGN KEY (tk_lieu_route)    REFERENCES dbo.DIM_LIEU_ROUTE(tk_lieu_route),
    CONSTRAINT FK_FAIT_VIC_VEH   FOREIGN KEY (tk_vehicule)      REFERENCES dbo.DIM_VEHICULE(tk_vehicule),
    CONSTRAINT FK_FAIT_VIC_USAG  FOREIGN KEY (tk_profil_usager) REFERENCES dbo.DIM_PROFIL_USAGER(tk_profil_usager),
    CONSTRAINT FK_FAIT_VIC_GRAV  FOREIGN KEY (tk_gravite)       REFERENCES dbo.DIM_GRAVITE(tk_gravite)
);
GO

-- 3.3 BRIDGE_ACCIDENT_LIEU (conservation intégrale des lieux multiples 2023+, reliée à FAIT_ACCIDENT via Num_Acc)
--     Conserve 100 % des lignes de ODS_LIEUX sans altérer le grain additif de FAIT_ACCIDENT.
CREATE TABLE dbo.BRIDGE_ACCIDENT_LIEU (
    tk_accident_lieu    INT IDENTITY(1,1) PRIMARY KEY,
    Num_Acc             NVARCHAR(20) NOT NULL,
    tk_lieu_route       INT          NOT NULL,
    rang_lieu           INT          NOT NULL,      -- 1 = voie principale retenue dans FAIT_ACCIDENT
    est_voie_principale BIT          NOT NULL DEFAULT 0,
    poids_lieu          DECIMAL(6,4) NOT NULL,      -- 1.0 / nb_lieux (facteur de pondération Kimball)
    annee_source        INT          NOT NULL,
    date_chargement     DATETIME     DEFAULT GETDATE(),

    CONSTRAINT FK_BRIDGE_FAIT_ACC   FOREIGN KEY (Num_Acc)       REFERENCES dbo.FAIT_ACCIDENT(Num_Acc),
    CONSTRAINT FK_BRIDGE_LIEU_ROUTE FOREIGN KEY (tk_lieu_route) REFERENCES dbo.DIM_LIEU_ROUTE(tk_lieu_route)
);
GO

-- =====================================================================
--  4. INITIALISATION DES MEMBRES SENTINELLES (« Non renseigné »)
--     Garantit qu'aucun échec de lookup ne pointe vers une vraie donnée.
-- =====================================================================

-- 4.1 DIM_TEMPS (sentinelle tk_temps = -1)
SET IDENTITY_INSERT dbo.DIM_TEMPS ON;
INSERT INTO dbo.DIM_TEMPS (
    tk_temps, date_complete, jour, mois, annee, nom_mois, trimestre, semestre,
    heure, minute_acc, tranche_horaire, periode_journee
)
VALUES (-1, NULL, -1, -1, -1, N'Inconnu', -1, -1, -1, -1, N'Inconnue', N'Inconnue');
SET IDENTITY_INSERT dbo.DIM_TEMPS OFF;
DBCC CHECKIDENT ('dbo.DIM_TEMPS', RESEED, 0);
GO

-- 4.2 DIM_LOCALISATION (sentinelle tk_localisation = -1)
SET IDENTITY_INSERT dbo.DIM_LOCALISATION ON;
INSERT INTO dbo.DIM_LOCALISATION (
    tk_localisation, dep, nom_departement, code_commune, agg_code, agg_libelle, adr, lat, long_
)
VALUES (-1, N'N/A', N'Non renseigné', N'N/A', -999, N'Non renseigné', N'Non renseigné', NULL, NULL);
SET IDENTITY_INSERT dbo.DIM_LOCALISATION OFF;
DBCC CHECKIDENT ('dbo.DIM_LOCALISATION', RESEED, 0);
GO

-- 4.3 DIM_CONDITIONS (sentinelle tk_conditions = -1)
SET IDENTITY_INSERT dbo.DIM_CONDITIONS ON;
INSERT INTO dbo.DIM_CONDITIONS (
    tk_conditions, lum_code, lum_libelle, atm_code, atm_libelle,
    col_code, col_libelle, inter_code, inter_libelle
)
VALUES (-1, -999, N'Non renseigné', -999, N'Non renseigné', -999, N'Non renseigné', -999, N'Non renseigné');
SET IDENTITY_INSERT dbo.DIM_CONDITIONS OFF;
DBCC CHECKIDENT ('dbo.DIM_CONDITIONS', RESEED, 0);
GO

-- 4.4 DIM_LIEU_ROUTE (sentinelle tk_lieu_route = -1)
SET IDENTITY_INSERT dbo.DIM_LIEU_ROUTE ON;
INSERT INTO dbo.DIM_LIEU_ROUTE (
    tk_lieu_route, catr_code, catr_libelle, circ_code, circ_libelle, nbv,
    vosp_code, prof_code, plan_code, surf_code, surf_libelle,
    infra_code, situ_code, vma, tranche_vitesse
)
VALUES (
    -1, -999, N'Non renseigné', -999, N'Non renseigné', -999,
    -999, -999, -999, -999, N'Non renseigné',
    -999, -999, -999, N'Non renseigné'
);
SET IDENTITY_INSERT dbo.DIM_LIEU_ROUTE OFF;
DBCC CHECKIDENT ('dbo.DIM_LIEU_ROUTE', RESEED, 0);
GO

-- 4.5 DIM_VEHICULE (sentinelle tk_vehicule = -1)
SET IDENTITY_INSERT dbo.DIM_VEHICULE ON;
INSERT INTO dbo.DIM_VEHICULE (
    tk_vehicule, catv_code, catv_libelle, senc_code, obs_code, obsm_code,
    choc_code, choc_libelle, manv_code, motor_code, motor_libelle
)
VALUES (
    -1, -999, N'Non renseigné', -999, -999, -999,
    -999, N'Non renseigné', -999, -999, N'Non renseigné'
);
SET IDENTITY_INSERT dbo.DIM_VEHICULE OFF;
DBCC CHECKIDENT ('dbo.DIM_VEHICULE', RESEED, 0);
GO

-- 4.6 DIM_PROFIL_USAGER (sentinelle tk_profil_usager = -1)
SET IDENTITY_INSERT dbo.DIM_PROFIL_USAGER ON;
INSERT INTO dbo.DIM_PROFIL_USAGER (
    tk_profil_usager, catu_code, catu_libelle, sexe_code, sexe_libelle,
    an_nais, age_usager, tranche_age, trajet_code, trajet_libelle,
    secu1, secu2, secu3
)
VALUES (
    -1, -999, N'Non renseigné', -999, N'Non renseigné',
    -999, -999, N'Inconnu', -999, N'Non renseigné',
    -999, -999, -999
);
SET IDENTITY_INSERT dbo.DIM_PROFIL_USAGER OFF;
DBCC CHECKIDENT ('dbo.DIM_PROFIL_USAGER', RESEED, 0);
GO

-- 4.7 DIM_GRAVITE (table de référence fixe, sentinelle tk_gravite = 5)
SET IDENTITY_INSERT dbo.DIM_GRAVITE ON;
INSERT INTO dbo.DIM_GRAVITE (tk_gravite, grav_code, grav_libelle, ordre_gravite)
VALUES
    (1,  1, N'Indemne',            1),
    (2,  2, N'Tué',                4),
    (3,  3, N'Blessé hospitalisé', 3),
    (4,  4, N'Blessé léger',       2),
    (5, -1, N'Non renseigné',      0);
SET IDENTITY_INSERT dbo.DIM_GRAVITE OFF;
GO

-- =====================================================================
--  5. INDEX SUR LES FAITS ET LA TABLE PONT (PURGE INCRÉMENTALE & BI)
-- =====================================================================
CREATE NONCLUSTERED INDEX IX_FAIT_ACC_Annee      ON dbo.FAIT_ACCIDENT (annee_source);
CREATE NONCLUSTERED INDEX IX_FAIT_VIC_Annee      ON dbo.FAIT_VICTIME (annee_source);
CREATE NONCLUSTERED INDEX IX_FAIT_VIC_NumAcc     ON dbo.FAIT_VICTIME (Num_Acc);
CREATE NONCLUSTERED INDEX IX_BRIDGE_LIEU_Annee   ON dbo.BRIDGE_ACCIDENT_LIEU (annee_source, Num_Acc);
CREATE NONCLUSTERED INDEX IX_BRIDGE_LIEU_NumAcc  ON dbo.BRIDGE_ACCIDENT_LIEU (Num_Acc);
CREATE NONCLUSTERED INDEX IX_BRIDGE_LIEU_Route   ON dbo.BRIDGE_ACCIDENT_LIEU (tk_lieu_route);
GO
