-- ================================================================
--  ENTREPÔT DE DONNÉES — BASE BAAC  (VERSION FINALE)
--  Schéma en CONSTELLATION — Approche KIMBALL
--  Compatible Looping (Rétroconception)
--  Syntaxe SQL standard — sans extensions MySQL
-- ================================================================
--
--  CONVENTIONS :
--    tk_XXX  = Clé Technique (surrogate key, PK de la table)
--    NPK_XXX = Clé Naturelle source (uniquement dans les DIMENSIONS)
--
--  CHOIX DE MODÉLISATION :
--    ✔ Dimensions : TK (PK) + NPK (clé source pour traçabilité ETL)
--    ✔ Faits : TK uniquement comme PK
--              → pas de NPK car la source BAAC n'a pas de clé
--                métier unique et simple pour les accidents/victimes
--              → le DWH est purement analytique, pas de drill-through
--    ✔ Les deux tables de faits ne sont PAS liées entre elles par FK
--              → lien logique via DIM_TEMPS + DIM_LOCALISATION
--
--  CONSTELLATION :
--    FAIT_ACCIDENT --> DIM_TEMPS, DIM_LOCALISATION,
--                      DIM_CONDITIONS, DIM_LIEU_ROUTE
--    FAIT_VICTIME  --> DIM_TEMPS, DIM_LOCALISATION,
--                      DIM_VEHICULE, DIM_PROFIL_USAGER, DIM_GRAVITE
-- ================================================================


-- ================================================================
--  PARTIE 1 — 7 TABLES DE DIMENSIONS (TK + NPK)
-- ================================================================

-- ── DIM_TEMPS ──────────────────────────────────────────────────
-- Hiérarchie : Année → Trimestre → Mois → Semaine → Jour → Heure
-- NPK_temps   : code naturel YYYYMMDDHH (ex: 2024011514)
CREATE TABLE DIM_TEMPS (
    tk_temps             INTEGER      NOT NULL,
    NPK_temps            VARCHAR(12)  NOT NULL,
    annee                INTEGER      NOT NULL,
    trimestre            INTEGER      NOT NULL,
    libelle_trim         VARCHAR(5)   NOT NULL,
    num_mois             INTEGER      NOT NULL,
    libelle_mois         VARCHAR(20)  NOT NULL,
    num_semaine          INTEGER,
    jour                 INTEGER      NOT NULL,
    heure                INTEGER,
    periode_journee      VARCHAR(20),
    num_jour_semaine     INTEGER,
    jour_semaine         VARCHAR(15),
    est_weekend          INTEGER      NOT NULL,
    PRIMARY KEY (tk_temps)
);

-- ── DIM_LOCALISATION ───────────────────────────────────────────
-- Hiérarchie : Région → Département → Commune
-- NPK_localisation : code_dept + code_commune (ex: 75056)
CREATE TABLE DIM_LOCALISATION (
    tk_localisation      INTEGER       NOT NULL,
    NPK_localisation     VARCHAR(10)   NOT NULL,
    code_dept            VARCHAR(3)    NOT NULL,
    nom_dept             VARCHAR(60),
    code_region          VARCHAR(3),
    nom_region           VARCHAR(60),
    code_commune         VARCHAR(5),
    nom_commune          VARCHAR(80),
    type_zone            VARCHAR(30),
    lat                  DECIMAL(10,7),
    long_                DECIMAL(10,7),
    PRIMARY KEY (tk_localisation)
);

-- ── DIM_CONDITIONS ─────────────────────────────────────────────
-- Conditions générales au moment de l'accident
-- NPK_conditions : combinaison des codes lum + atm + col + inter
CREATE TABLE DIM_CONDITIONS (
    tk_conditions        INTEGER      NOT NULL,
    NPK_conditions       VARCHAR(20)  NOT NULL,
    code_lum             INTEGER,
    luminosite           VARCHAR(50),
    code_atm             INTEGER,
    conditions_atm       VARCHAR(60),
    code_col             INTEGER,
    type_collision       VARCHAR(80),
    code_inter           INTEGER,
    type_intersection    VARCHAR(60),
    PRIMARY KEY (tk_conditions)
);

-- ── DIM_LIEU_ROUTE ─────────────────────────────────────────────
-- Caractéristiques de la route et du lieu de l'accident
-- NPK_lieu : Num_Acc issu de la table LIEUX source
CREATE TABLE DIM_LIEU_ROUTE (
    tk_lieu              INTEGER       NOT NULL,
    NPK_lieu             VARCHAR(20)   NOT NULL,
    code_catr            INTEGER,
    categorie_route      VARCHAR(80),
    code_circ            INTEGER,
    regime_circ          VARCHAR(60),
    code_vosp            INTEGER,
    voie_speciale        VARCHAR(40),
    code_prof            INTEGER,
    profil_route         VARCHAR(40),
    code_plan            INTEGER,
    trace_plan           VARCHAR(40),
    code_surf            INTEGER,
    surface_route        VARCHAR(40),
    code_infra           INTEGER,
    infrastructure       VARCHAR(60),
    code_situ            INTEGER,
    situation_acc        VARCHAR(60),
    vma                  INTEGER,
    nb_voies             INTEGER,
    largeur_chaussee     DECIMAL(5,2),
    largeur_tpc          DECIMAL(5,2),
    PRIMARY KEY (tk_lieu)
);

-- ── DIM_VEHICULE ───────────────────────────────────────────────
-- Caractéristiques du véhicule impliqué dans l'accident
-- NPK_vehicule : id_vehicule issu de la table VEHICULES source
CREATE TABLE DIM_VEHICULE (
    tk_vehicule          INTEGER       NOT NULL,
    NPK_vehicule         VARCHAR(20)   NOT NULL,
    code_catv            INTEGER,
    categorie_vehicule   VARCHAR(120),
    code_motor           INTEGER,
    type_motorisation    VARCHAR(40),
    code_senc            INTEGER,
    sens_circulation     VARCHAR(80),
    code_obs             INTEGER,
    obstacle_fixe        VARCHAR(80),
    code_obsm            INTEGER,
    obstacle_mobile      VARCHAR(40),
    code_choc            INTEGER,
    point_choc           VARCHAR(40),
    code_manv            INTEGER,
    manoeuvre            VARCHAR(80),
    categorie_manoeuvre  VARCHAR(40),
    PRIMARY KEY (tk_vehicule)
);

-- ── DIM_PROFIL_USAGER ──────────────────────────────────────────
-- Profil socio-démographique et comportemental de l'usager
-- NPK_profil : id_usager issu de la table USAGERS source
CREATE TABLE DIM_PROFIL_USAGER (
    tk_profil            INTEGER      NOT NULL,
    NPK_profil           VARCHAR(20)  NOT NULL,
    code_catu            INTEGER,
    categorie_usager     VARCHAR(20),
    code_sexe            INTEGER,
    sexe                 VARCHAR(10),
    tranche_age          VARCHAR(20),
    code_trajet          INTEGER,
    motif_trajet         VARCHAR(40),
    code_secu1           INTEGER,
    equipement_secu1     VARCHAR(60),
    code_secu2           INTEGER,
    equipement_secu2     VARCHAR(60),
    code_secu3           INTEGER,
    equipement_secu3     VARCHAR(60),
    code_locp            INTEGER,
    localisation_pieton  VARCHAR(60),
    code_actp            VARCHAR(2),
    action_pieton        VARCHAR(60),
    code_etatp           INTEGER,
    etat_pieton          VARCHAR(20),
    PRIMARY KEY (tk_profil)
);

-- ── DIM_GRAVITE ────────────────────────────────────────────────
-- Niveau de gravité des blessures (4 valeurs fixes)
-- NPK_gravite : code_grav de la table USAGERS source (1, 2, 3, 4)
CREATE TABLE DIM_GRAVITE (
    tk_gravite           INTEGER      NOT NULL,
    NPK_gravite          INTEGER      NOT NULL,
    libelle_gravite      VARCHAR(40)  NOT NULL,
    est_victime          INTEGER      NOT NULL,
    est_fatal            INTEGER      NOT NULL,
    niveau_gravite       INTEGER      NOT NULL,
    PRIMARY KEY (tk_gravite)
);


-- ================================================================
--  PARTIE 2 — 2 TABLES DE FAITS
--  TK uniquement comme PK — pas de NPK (inutile ici)
--  Les deux faits ne sont pas liés entre eux par FK
-- ================================================================

-- ── FAIT_ACCIDENT ──────────────────────────────────────────────
-- Granularité : 1 ligne = 1 accident
-- Mesures     : nb_vehicules, nb_usagers, nb_tues,
--               nb_blesses_hosp, nb_blesses_legers, nb_indemnes
-- Lien avec FAIT_VICTIME : via DIM_TEMPS + DIM_LOCALISATION
CREATE TABLE FAIT_ACCIDENT (
    tk_fait_accident     INTEGER      NOT NULL,
    tk_temps             INTEGER      NOT NULL,
    tk_localisation      INTEGER      NOT NULL,
    tk_conditions        INTEGER      NOT NULL,
    tk_lieu              INTEGER      NOT NULL,
    nb_vehicules         INTEGER      NOT NULL,
    nb_usagers           INTEGER      NOT NULL,
    nb_tues              INTEGER      NOT NULL,
    nb_blesses_hosp      INTEGER      NOT NULL,
    nb_blesses_legers    INTEGER      NOT NULL,
    nb_indemnes          INTEGER      NOT NULL,
    indicateur_accident  INTEGER      NOT NULL,
    PRIMARY KEY (tk_fait_accident),
    FOREIGN KEY (tk_temps)        REFERENCES DIM_TEMPS        (tk_temps),
    FOREIGN KEY (tk_localisation) REFERENCES DIM_LOCALISATION (tk_localisation),
    FOREIGN KEY (tk_conditions)   REFERENCES DIM_CONDITIONS   (tk_conditions),
    FOREIGN KEY (tk_lieu)         REFERENCES DIM_LIEU_ROUTE   (tk_lieu)
);

-- ── FAIT_VICTIME ───────────────────────────────────────────────
-- Granularité : 1 ligne = 1 usager impliqué dans 1 accident
-- Mesures     : age_usager, indicateurs de gravité,
--               nb_equipements_secu
-- Lien avec FAIT_ACCIDENT : via DIM_TEMPS + DIM_LOCALISATION
CREATE TABLE FAIT_VICTIME (
    tk_fait_victime         INTEGER      NOT NULL,
    tk_temps                INTEGER      NOT NULL,
    tk_localisation         INTEGER      NOT NULL,
    tk_vehicule             INTEGER      NOT NULL,
    tk_profil               INTEGER      NOT NULL,
    tk_gravite              INTEGER      NOT NULL,
    age_usager              INTEGER,
    indicateur_tue          INTEGER      NOT NULL,
    indicateur_blesse_hosp  INTEGER      NOT NULL,
    indicateur_blesse_leger INTEGER      NOT NULL,
    indicateur_indemne      INTEGER      NOT NULL,
    nb_equipements_secu     INTEGER,
    PRIMARY KEY (tk_fait_victime),
    FOREIGN KEY (tk_temps)        REFERENCES DIM_TEMPS         (tk_temps),
    FOREIGN KEY (tk_localisation) REFERENCES DIM_LOCALISATION  (tk_localisation),
    FOREIGN KEY (tk_vehicule)     REFERENCES DIM_VEHICULE      (tk_vehicule),
    FOREIGN KEY (tk_profil)       REFERENCES DIM_PROFIL_USAGER (tk_profil),
    FOREIGN KEY (tk_gravite)      REFERENCES DIM_GRAVITE       (tk_gravite)
);
