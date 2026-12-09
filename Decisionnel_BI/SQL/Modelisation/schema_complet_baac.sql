-- ============================================================
--  SCHÉMA RELATIONNEL COMPLET — BASE BAAC
--  Accidents corporels de la circulation routière (2005-2024)
--  ONISR — Observatoire national interministériel de la sécurité routière
-- ============================================================
--  Structure :
--    1. Tables de référence (nomenclatures)
--    2. Tables principales
--    3. Insertions des nomenclatures
-- ============================================================

CREATE DATABASE IF NOT EXISTS baac
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE baac;

-- ==============================================================
--  PARTIE 1 — TABLES DE RÉFÉRENCE (nomenclatures)
-- ==============================================================

-- ── REF_LUMINOSITE (champ : lum) ──────────────────────────────
CREATE TABLE REF_LUMINOSITE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(60) NOT NULL,
    CONSTRAINT pk_ref_lum PRIMARY KEY (code)
);

-- ── REF_LOCALISATION (champ : agg) ────────────────────────────
CREATE TABLE REF_LOCALISATION (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ref_agg PRIMARY KEY (code)
);

-- ── REF_INTERSECTION (champ : int) ────────────────────────────
CREATE TABLE REF_INTERSECTION (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(60) NOT NULL,
    CONSTRAINT pk_ref_int PRIMARY KEY (code)
);

-- ── REF_ATM (champ : atm) ─────────────────────────────────────
CREATE TABLE REF_ATM (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(60) NOT NULL,
    CONSTRAINT pk_ref_atm PRIMARY KEY (code)
);

-- ── REF_COLLISION (champ : col) ───────────────────────────────
CREATE TABLE REF_COLLISION (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(80) NOT NULL,
    CONSTRAINT pk_ref_col PRIMARY KEY (code)
);

-- ── REF_CAT_ROUTE (champ : catr) ──────────────────────────────
CREATE TABLE REF_CAT_ROUTE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(80) NOT NULL,
    CONSTRAINT pk_ref_catr PRIMARY KEY (code)
);

-- ── REF_CIRCULATION (champ : circ) ────────────────────────────
CREATE TABLE REF_CIRCULATION (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(60) NOT NULL,
    CONSTRAINT pk_ref_circ PRIMARY KEY (code)
);

-- ── REF_VOIE_SPECIALE (champ : vosp) ──────────────────────────
CREATE TABLE REF_VOIE_SPECIALE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ref_vosp PRIMARY KEY (code)
);

-- ── REF_PROFIL (champ : prof) ─────────────────────────────────
CREATE TABLE REF_PROFIL (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ref_prof PRIMARY KEY (code)
);

-- ── REF_PLAN (champ : plan) ───────────────────────────────────
CREATE TABLE REF_PLAN (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ref_plan PRIMARY KEY (code)
);

-- ── REF_SURFACE (champ : surf) ────────────────────────────────
CREATE TABLE REF_SURFACE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ref_surf PRIMARY KEY (code)
);

-- ── REF_INFRASTRUCTURE (champ : infra) ────────────────────────
CREATE TABLE REF_INFRASTRUCTURE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(60) NOT NULL,
    CONSTRAINT pk_ref_infra PRIMARY KEY (code)
);

-- ── REF_SITUATION (champ : situ) ──────────────────────────────
CREATE TABLE REF_SITUATION (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(60) NOT NULL,
    CONSTRAINT pk_ref_situ PRIMARY KEY (code)
);

-- ── REF_SENS_CIRC (champ : senc) ──────────────────────────────
CREATE TABLE REF_SENS_CIRC (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(80) NOT NULL,
    CONSTRAINT pk_ref_senc PRIMARY KEY (code)
);

-- ── REF_CAT_VEHICULE (champ : catv) ───────────────────────────
CREATE TABLE REF_CAT_VEHICULE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(120) NOT NULL,
    actif       BOOLEAN     NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_ref_catv PRIMARY KEY (code)
);

-- ── REF_OBS_FIXE (champ : obs) ────────────────────────────────
CREATE TABLE REF_OBS_FIXE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(80) NOT NULL,
    CONSTRAINT pk_ref_obs PRIMARY KEY (code)
);

-- ── REF_OBS_MOBILE (champ : obsm) ─────────────────────────────
CREATE TABLE REF_OBS_MOBILE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ref_obsm PRIMARY KEY (code)
);

-- ── REF_CHOC (champ : choc) ───────────────────────────────────
CREATE TABLE REF_CHOC (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ref_choc PRIMARY KEY (code)
);

-- ── REF_MANOEUVRE (champ : manv) ──────────────────────────────
CREATE TABLE REF_MANOEUVRE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(80) NOT NULL,
    categorie   VARCHAR(40),
    CONSTRAINT pk_ref_manv PRIMARY KEY (code)
);

-- ── REF_MOTORISATION (champ : motor) ──────────────────────────
CREATE TABLE REF_MOTORISATION (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ref_motor PRIMARY KEY (code)
);

-- ── REF_CAT_USAGER (champ : catu) ─────────────────────────────
CREATE TABLE REF_CAT_USAGER (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(20) NOT NULL,
    CONSTRAINT pk_ref_catu PRIMARY KEY (code)
);

-- ── REF_GRAVITE (champ : grav) ────────────────────────────────
CREATE TABLE REF_GRAVITE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ref_grav PRIMARY KEY (code)
);

-- ── REF_SEXE (champ : sexe) ───────────────────────────────────
CREATE TABLE REF_SEXE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(10) NOT NULL,
    CONSTRAINT pk_ref_sexe PRIMARY KEY (code)
);

-- ── REF_TRAJET (champ : trajet) ───────────────────────────────
CREATE TABLE REF_TRAJET (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ref_trajet PRIMARY KEY (code)
);

-- ── REF_SECURITE (champs : secu1, secu2, secu3) ───────────────
CREATE TABLE REF_SECURITE (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(60) NOT NULL,
    CONSTRAINT pk_ref_secu PRIMARY KEY (code)
);

-- ── REF_LOC_PIETON (champ : locp) ─────────────────────────────
CREATE TABLE REF_LOC_PIETON (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(60) NOT NULL,
    categorie   VARCHAR(30),
    CONSTRAINT pk_ref_locp PRIMARY KEY (code)
);

-- ── REF_ACTION_PIETON (champ : actp) ──────────────────────────
CREATE TABLE REF_ACTION_PIETON (
    code        VARCHAR(2)  NOT NULL,
    libelle     VARCHAR(60) NOT NULL,
    categorie   VARCHAR(30),
    CONSTRAINT pk_ref_actp PRIMARY KEY (code)
);

-- ── REF_ETAT_PIETON (champ : etatp) ───────────────────────────
CREATE TABLE REF_ETAT_PIETON (
    code        TINYINT     NOT NULL,
    libelle     VARCHAR(20) NOT NULL,
    CONSTRAINT pk_ref_etatp PRIMARY KEY (code)
);


-- ==============================================================
--  PARTIE 2 — TABLES PRINCIPALES
-- ==============================================================

-- ── CARACTERISTIQUES ──────────────────────────────────────────
CREATE TABLE CARACTERISTIQUES (
    Num_Acc     VARCHAR(20)     NOT NULL,
    jour        TINYINT         NOT NULL,
    mois        TINYINT         NOT NULL,
    an          SMALLINT        NOT NULL,
    hrmn        VARCHAR(4)      NOT NULL,
    lum         TINYINT         NOT NULL,
    dep         VARCHAR(3)      NOT NULL,
    com         VARCHAR(5)      NOT NULL,
    agg         TINYINT         NOT NULL,
    int_        TINYINT         NOT NULL,
    atm         TINYINT         NOT NULL,
    col         TINYINT         NOT NULL,
    adr         VARCHAR(255)    NULL,
    lat         DECIMAL(10,7)   NULL,
    long_       DECIMAL(10,7)   NULL,

    CONSTRAINT pk_caracteristiques  PRIMARY KEY (Num_Acc),
    CONSTRAINT fk_carac_lum         FOREIGN KEY (lum)  REFERENCES REF_LUMINOSITE   (code),
    CONSTRAINT fk_carac_agg         FOREIGN KEY (agg)  REFERENCES REF_LOCALISATION (code),
    CONSTRAINT fk_carac_int         FOREIGN KEY (int_) REFERENCES REF_INTERSECTION (code),
    CONSTRAINT fk_carac_atm         FOREIGN KEY (atm)  REFERENCES REF_ATM          (code),
    CONSTRAINT fk_carac_col         FOREIGN KEY (col)  REFERENCES REF_COLLISION    (code),
    CONSTRAINT chk_jour             CHECK (jour  BETWEEN 1 AND 31),
    CONSTRAINT chk_mois             CHECK (mois  BETWEEN 1 AND 12)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
  COMMENT='Caractéristiques générales des accidents corporels';


-- ── LIEUX ─────────────────────────────────────────────────────
CREATE TABLE LIEUX (
    Num_Acc     VARCHAR(20)     NOT NULL,
    catr        TINYINT         NOT NULL,
    voie        VARCHAR(10)     NULL,
    V1          VARCHAR(5)      NULL,
    V2          VARCHAR(5)      NULL,
    circ        TINYINT         NOT NULL,
    nbv         TINYINT         NULL,
    vosp        TINYINT         NOT NULL,
    prof        TINYINT         NOT NULL,
    pr          INT             NULL,
    pr1         INT             NULL,
    plan        TINYINT         NOT NULL,
    lartpc      DECIMAL(5,2)    NULL,
    larrout     DECIMAL(5,2)    NULL,
    surf        TINYINT         NOT NULL,
    infra       TINYINT         NOT NULL,
    situ        TINYINT         NOT NULL,
    vma         SMALLINT        NULL,

    CONSTRAINT pk_lieux         PRIMARY KEY (Num_Acc),
    CONSTRAINT fk_lieux_acc     FOREIGN KEY (Num_Acc) REFERENCES CARACTERISTIQUES (Num_Acc) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_lieux_catr    FOREIGN KEY (catr)    REFERENCES REF_CAT_ROUTE    (code),
    CONSTRAINT fk_lieux_circ    FOREIGN KEY (circ)    REFERENCES REF_CIRCULATION  (code),
    CONSTRAINT fk_lieux_vosp    FOREIGN KEY (vosp)    REFERENCES REF_VOIE_SPECIALE(code),
    CONSTRAINT fk_lieux_prof    FOREIGN KEY (prof)    REFERENCES REF_PROFIL       (code),
    CONSTRAINT fk_lieux_plan    FOREIGN KEY (plan)    REFERENCES REF_PLAN         (code),
    CONSTRAINT fk_lieux_surf    FOREIGN KEY (surf)    REFERENCES REF_SURFACE      (code),
    CONSTRAINT fk_lieux_infra   FOREIGN KEY (infra)   REFERENCES REF_INFRASTRUCTURE(code),
    CONSTRAINT fk_lieux_situ    FOREIGN KEY (situ)    REFERENCES REF_SITUATION    (code)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
  COMMENT='Caractéristiques du lieu de l''accident';


-- ── VEHICULES ─────────────────────────────────────────────────
CREATE TABLE VEHICULES (
    Num_Acc     VARCHAR(20)     NOT NULL,
    id_vehicule INT             NOT NULL,
    Num_Veh     VARCHAR(5)      NOT NULL,
    senc        TINYINT         NOT NULL,
    catv        TINYINT         NOT NULL,
    obs         TINYINT         NOT NULL,
    obsm        TINYINT         NOT NULL,
    choc        TINYINT         NOT NULL,
    manv        TINYINT         NOT NULL,
    motor       TINYINT         NOT NULL,
    occutc      SMALLINT        NULL,

    CONSTRAINT pk_vehicules     PRIMARY KEY (Num_Acc, id_vehicule),
    CONSTRAINT fk_veh_acc       FOREIGN KEY (Num_Acc) REFERENCES CARACTERISTIQUES (Num_Acc) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_veh_senc      FOREIGN KEY (senc)    REFERENCES REF_SENS_CIRC    (code),
    CONSTRAINT fk_veh_catv      FOREIGN KEY (catv)    REFERENCES REF_CAT_VEHICULE (code),
    CONSTRAINT fk_veh_obs       FOREIGN KEY (obs)     REFERENCES REF_OBS_FIXE     (code),
    CONSTRAINT fk_veh_obsm      FOREIGN KEY (obsm)    REFERENCES REF_OBS_MOBILE   (code),
    CONSTRAINT fk_veh_choc      FOREIGN KEY (choc)    REFERENCES REF_CHOC         (code),
    CONSTRAINT fk_veh_manv      FOREIGN KEY (manv)    REFERENCES REF_MANOEUVRE    (code),
    CONSTRAINT fk_veh_motor     FOREIGN KEY (motor)   REFERENCES REF_MOTORISATION (code)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
  COMMENT='Véhicules impliqués dans les accidents';


-- ── USAGERS ───────────────────────────────────────────────────
CREATE TABLE USAGERS (
    Num_Acc     VARCHAR(20)     NOT NULL,
    id_usager   INT             NOT NULL,
    id_vehicule INT             NOT NULL,
    num_Veh     VARCHAR(5)      NOT NULL,
    place       TINYINT         NULL,
    catu        TINYINT         NOT NULL,
    grav        TINYINT         NOT NULL,
    sexe        TINYINT         NULL,
    An_nais     SMALLINT        NULL,
    trajet      TINYINT         NULL,
    secu1       TINYINT         NULL,
    secu2       TINYINT         NULL,
    secu3       TINYINT         NULL,
    locp        TINYINT         NULL,
    actp        VARCHAR(2)      NULL,
    etatp       TINYINT         NULL,

    CONSTRAINT pk_usagers       PRIMARY KEY (Num_Acc, id_usager),
    CONSTRAINT fk_usa_acc       FOREIGN KEY (Num_Acc)              REFERENCES CARACTERISTIQUES (Num_Acc)        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_usa_veh       FOREIGN KEY (Num_Acc, id_vehicule) REFERENCES VEHICULES        (Num_Acc, id_vehicule) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_usa_catu      FOREIGN KEY (catu)                 REFERENCES REF_CAT_USAGER   (code),
    CONSTRAINT fk_usa_grav      FOREIGN KEY (grav)                 REFERENCES REF_GRAVITE      (code),
    CONSTRAINT fk_usa_sexe      FOREIGN KEY (sexe)                 REFERENCES REF_SEXE         (code),
    CONSTRAINT fk_usa_trajet    FOREIGN KEY (trajet)               REFERENCES REF_TRAJET       (code),
    CONSTRAINT fk_usa_secu1     FOREIGN KEY (secu1)                REFERENCES REF_SECURITE     (code),
    CONSTRAINT fk_usa_secu2     FOREIGN KEY (secu2)                REFERENCES REF_SECURITE     (code),
    CONSTRAINT fk_usa_secu3     FOREIGN KEY (secu3)                REFERENCES REF_SECURITE     (code),
    CONSTRAINT fk_usa_locp      FOREIGN KEY (locp)                 REFERENCES REF_LOC_PIETON   (code),
    CONSTRAINT fk_usa_actp      FOREIGN KEY (actp)                 REFERENCES REF_ACTION_PIETON(code),
    CONSTRAINT fk_usa_etatp     FOREIGN KEY (etatp)                REFERENCES REF_ETAT_PIETON  (code)
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
  COMMENT='Usagers impliqués dans les accidents (conducteurs, passagers, piétons)';


-- ==============================================================
--  PARTIE 3 — INSERTIONS DES NOMENCLATURES
-- ==============================================================

-- ── REF_LUMINOSITE ────────────────────────────────────────────
INSERT INTO REF_LUMINOSITE VALUES
(1, 'Plein jour'),
(2, 'Crépuscule ou aube'),
(3, 'Nuit sans éclairage public'),
(4, 'Nuit avec éclairage public non allumé'),
(5, 'Nuit avec éclairage public allumé');

-- ── REF_LOCALISATION ──────────────────────────────────────────
INSERT INTO REF_LOCALISATION VALUES
(1, 'Hors agglomération'),
(2, 'En agglomération');

-- ── REF_INTERSECTION ──────────────────────────────────────────
INSERT INTO REF_INTERSECTION VALUES
(1, 'Hors intersection'),
(2, 'Intersection en X'),
(3, 'Intersection en T'),
(4, 'Intersection en Y'),
(5, 'Intersection à plus de 4 branches'),
(6, 'Giratoire'),
(7, 'Place'),
(8, 'Passage à niveau'),
(9, 'Autre intersection');

-- ── REF_ATM ───────────────────────────────────────────────────
INSERT INTO REF_ATM VALUES
(-1, 'Non renseigné'),
(1,  'Normale'),
(2,  'Pluie légère'),
(3,  'Pluie forte'),
(4,  'Neige - grêle'),
(5,  'Brouillard - fumée'),
(6,  'Vent fort - tempête'),
(7,  'Temps éblouissant'),
(8,  'Temps couvert'),
(9,  'Autre');

-- ── REF_COLLISION ─────────────────────────────────────────────
INSERT INTO REF_COLLISION VALUES
(-1, 'Non renseigné'),
(1,  'Deux véhicules - frontale'),
(2,  'Deux véhicules – par l''arrière'),
(3,  'Deux véhicules – par le côté'),
(4,  'Trois véhicules et plus – en chaîne'),
(5,  'Trois véhicules et plus - collisions multiples'),
(6,  'Autre collision'),
(7,  'Sans collision');

-- ── REF_CAT_ROUTE ─────────────────────────────────────────────
INSERT INTO REF_CAT_ROUTE VALUES
(1, 'Autoroute'),
(2, 'Route nationale'),
(3, 'Route départementale'),
(4, 'Voie communale'),
(5, 'Hors réseau public'),
(6, 'Parc de stationnement ouvert à la circulation publique'),
(7, 'Routes de métropole urbaine'),
(9, 'Autre');

-- ── REF_CIRCULATION ───────────────────────────────────────────
INSERT INTO REF_CIRCULATION VALUES
(-1, 'Non renseigné'),
(1,  'A sens unique'),
(2,  'Bidirectionnelle'),
(3,  'A chaussées séparées'),
(4,  'Avec voies d''affectation variable');

-- ── REF_VOIE_SPECIALE ─────────────────────────────────────────
INSERT INTO REF_VOIE_SPECIALE VALUES
(-1, 'Non renseigné'),
(0,  'Sans objet'),
(1,  'Piste cyclable'),
(2,  'Bande cyclable'),
(3,  'Voie réservée');

-- ── REF_PROFIL ────────────────────────────────────────────────
INSERT INTO REF_PROFIL VALUES
(-1, 'Non renseigné'),
(1,  'Plat'),
(2,  'Pente'),
(3,  'Sommet de côte'),
(4,  'Bas de côte');

-- ── REF_PLAN ──────────────────────────────────────────────────
INSERT INTO REF_PLAN VALUES
(-1, 'Non renseigné'),
(1,  'Partie rectiligne'),
(2,  'En courbe à gauche'),
(3,  'En courbe à droite'),
(4,  'En « S »');

-- ── REF_SURFACE ───────────────────────────────────────────────
INSERT INTO REF_SURFACE VALUES
(-1, 'Non renseigné'),
(1,  'Normale'),
(2,  'Mouillée'),
(3,  'Flaques'),
(4,  'Inondée'),
(5,  'Enneigée'),
(6,  'Boue'),
(7,  'Verglacée'),
(8,  'Corps gras – huile'),
(9,  'Autre');

-- ── REF_INFRASTRUCTURE ────────────────────────────────────────
INSERT INTO REF_INFRASTRUCTURE VALUES
(-1, 'Non renseigné'),
(0,  'Aucun'),
(1,  'Souterrain - tunnel'),
(2,  'Pont - autopont'),
(3,  'Bretelle d''échangeur ou de raccordement'),
(4,  'Voie ferrée'),
(5,  'Carrefour aménagé'),
(6,  'Zone piétonne'),
(7,  'Zone de péage'),
(8,  'Chantier'),
(9,  'Autres');

-- ── REF_SITUATION ─────────────────────────────────────────────
INSERT INTO REF_SITUATION VALUES
(-1, 'Non renseigné'),
(0,  'Aucun'),
(1,  'Sur chaussée'),
(2,  'Sur bande d''arrêt d''urgence'),
(3,  'Sur accotement'),
(4,  'Sur trottoir'),
(5,  'Sur piste cyclable'),
(6,  'Sur autre voie spéciale'),
(8,  'Autres');

-- ── REF_SENS_CIRC ─────────────────────────────────────────────
INSERT INTO REF_SENS_CIRC VALUES
(-1, 'Non renseigné'),
(0,  'Inconnu'),
(1,  'PK ou PR ou numéro d''adresse postale croissant'),
(2,  'PK ou PR ou numéro d''adresse postale décroissant'),
(3,  'Absence de repère');

-- ── REF_CAT_VEHICULE ──────────────────────────────────────────
INSERT INTO REF_CAT_VEHICULE (code, libelle, actif) VALUES
(0,  'Indéterminable',                                                           TRUE),
(1,  'Bicyclette',                                                                TRUE),
(2,  'Cyclomoteur <50cm3',                                                        TRUE),
(3,  'Voiturette (Quadricycle à moteur carrossé)',                                 TRUE),
(4,  'Référence inutilisée depuis 2006 (scooter immatriculé)',                    FALSE),
(5,  'Référence inutilisée depuis 2006 (motocyclette)',                           FALSE),
(6,  'Référence inutilisée depuis 2006 (side-car)',                               FALSE),
(7,  'VL seul',                                                                   TRUE),
(8,  'Référence inutilisée depuis 2006 (VL + caravane)',                          FALSE),
(9,  'Référence inutilisée depuis 2006 (VL + remorque)',                          FALSE),
(10, 'VU seul 1,5T <= PTAC <= 3,5T avec ou sans remorque',                        TRUE),
(11, 'Référence inutilisée depuis 2006 (VU + caravane)',                          FALSE),
(12, 'Référence inutilisée depuis 2006 (VU + remorque)',                          FALSE),
(13, 'PL seul 3,5T < PTCA <= 7,5T',                                               TRUE),
(14, 'PL seul > 7,5T',                                                            TRUE),
(15, 'PL > 3,5T + remorque',                                                      TRUE),
(16, 'Tracteur routier seul',                                                     TRUE),
(17, 'Tracteur routier + semi-remorque',                                          TRUE),
(18, 'Référence inutilisée depuis 2006 (transport en commun)',                    FALSE),
(19, 'Référence inutilisée depuis 2006 (tramway)',                                FALSE),
(20, 'Engin spécial',                                                             TRUE),
(21, 'Tracteur agricole',                                                         TRUE),
(30, 'Scooter < 50 cm3',                                                          TRUE),
(31, 'Motocyclette > 50 cm3 et <= 125 cm3',                                        TRUE),
(32, 'Scooter > 50 cm3 et <= 125 cm3',                                             TRUE),
(33, 'Motocyclette > 125 cm3',                                                    TRUE),
(34, 'Scooter > 125 cm3',                                                         TRUE),
(35, 'Quad léger <= 50 cm3 (Quadricycle à moteur non carrossé)',                   TRUE),
(36, 'Quad lourd > 50 cm3 (Quadricycle à moteur non carrossé)',                    TRUE),
(37, 'Autobus',                                                                   TRUE),
(38, 'Autocar',                                                                   TRUE),
(39, 'Train',                                                                     TRUE),
(40, 'Tramway',                                                                   TRUE),
(41, '3RM <= 50 cm3',                                                              TRUE),
(42, '3RM > 50 cm3 <= 125 cm3',                                                    TRUE),
(43, '3RM > 125 cm3',                                                             TRUE),
(50, 'EDP à moteur',                                                              TRUE),
(60, 'EDP sans moteur',                                                           TRUE),
(80, 'VAE (Vélo à Assistance Électrique)',                                        TRUE),
(99, 'Autre véhicule',                                                            TRUE);

-- ── REF_OBS_FIXE ──────────────────────────────────────────────
INSERT INTO REF_OBS_FIXE VALUES
(-1, 'Non renseigné'),
(0,  'Sans objet'),
(1,  'Véhicule en stationnement'),
(2,  'Arbre'),
(3,  'Glissière métallique'),
(4,  'Glissière béton'),
(5,  'Autre glissière'),
(6,  'Bâtiment, mur, pile de pont'),
(7,  'Support de signalisation verticale ou poste d''appel d''urgence'),
(8,  'Poteau'),
(9,  'Mobilier urbain'),
(10, 'Parapet'),
(11, 'Ilot, refuge, borne haute'),
(12, 'Bordure de trottoir'),
(13, 'Fossé, talus, paroi rocheuse'),
(14, 'Autre obstacle fixe sur chaussée'),
(15, 'Autre obstacle fixe sur trottoir ou accotement'),
(16, 'Sortie de chaussée sans obstacle'),
(17, 'Buse – tête d''aqueduc');

-- ── REF_OBS_MOBILE ────────────────────────────────────────────
INSERT INTO REF_OBS_MOBILE VALUES
(-1, 'Non renseigné'),
(0,  'Aucun'),
(1,  'Piéton'),
(2,  'Véhicule'),
(4,  'Véhicule sur rail'),
(5,  'Animal domestique'),
(6,  'Animal sauvage'),
(9,  'Autre');

-- ── REF_CHOC ──────────────────────────────────────────────────
INSERT INTO REF_CHOC VALUES
(-1, 'Non renseigné'),
(0,  'Aucun'),
(1,  'Avant'),
(2,  'Avant droit'),
(3,  'Avant gauche'),
(4,  'Arrière'),
(5,  'Arrière droit'),
(6,  'Arrière gauche'),
(7,  'Côté droit'),
(8,  'Côté gauche'),
(9,  'Chocs multiples (tonneaux)');

-- ── REF_MANOEUVRE ─────────────────────────────────────────────
INSERT INTO REF_MANOEUVRE VALUES
(-1, 'Non renseigné',                                   NULL),
(0,  'Inconnue',                                        NULL),
(1,  'Sans changement de direction',                    'Général'),
(2,  'Même sens, même file',                            'Général'),
(3,  'Entre 2 files',                                   'Général'),
(4,  'En marche arrière',                               'Général'),
(5,  'A contresens',                                    'Général'),
(6,  'En franchissant le terre-plein central',          'Général'),
(7,  'Dans le couloir bus, dans le même sens',          'Général'),
(8,  'Dans le couloir bus, dans le sens inverse',       'Général'),
(9,  'En s''insérant',                                  'Général'),
(10, 'En faisant demi-tour sur la chaussée',            'Général'),
(11, 'Changeant de file – à gauche',                    'Changement de file'),
(12, 'Changeant de file – à droite',                    'Changement de file'),
(13, 'Déporté – à gauche',                              'Déporté'),
(14, 'Déporté – à droite',                              'Déporté'),
(15, 'Tournant – à gauche',                             'Tournant'),
(16, 'Tournant – à droite',                             'Tournant'),
(17, 'Dépassant – à gauche',                            'Dépassant'),
(18, 'Dépassant – à droite',                            'Dépassant'),
(19, 'Traversant la chaussée',                          'Divers'),
(20, 'Manœuvre de stationnement',                       'Divers'),
(21, 'Manœuvre d''évitement',                           'Divers'),
(22, 'Ouverture de porte',                              'Divers'),
(23, 'Arrêté (hors stationnement)',                     'Divers'),
(24, 'En stationnement (avec occupants)',                'Divers'),
(25, 'Circulant sur trottoir',                          'Divers'),
(26, 'Autres manœuvres',                               'Divers');

-- ── REF_MOTORISATION ──────────────────────────────────────────
INSERT INTO REF_MOTORISATION VALUES
(-1, 'Non renseigné'),
(0,  'Inconnue'),
(1,  'Hydrocarbures'),
(2,  'Hybride électrique'),
(3,  'Electrique'),
(4,  'Hydrogène'),
(5,  'Humaine'),
(6,  'Autre');

-- ── REF_CAT_USAGER ────────────────────────────────────────────
INSERT INTO REF_CAT_USAGER VALUES
(1, 'Conducteur'),
(2, 'Passager'),
(3, 'Piéton');

-- ── REF_GRAVITE ───────────────────────────────────────────────
INSERT INTO REF_GRAVITE VALUES
(1, 'Indemne'),
(2, 'Tué'),
(3, 'Blessé hospitalisé'),
(4, 'Blessé léger');

-- ── REF_SEXE ──────────────────────────────────────────────────
INSERT INTO REF_SEXE VALUES
(1, 'Masculin'),
(2, 'Féminin');

-- ── REF_TRAJET ────────────────────────────────────────────────
INSERT INTO REF_TRAJET VALUES
(-1, 'Non renseigné'),
(0,  'Non renseigné'),
(1,  'Domicile – travail'),
(2,  'Domicile – école'),
(3,  'Courses – achats'),
(4,  'Utilisation professionnelle'),
(5,  'Promenade – loisirs'),
(9,  'Autre');

-- ── REF_SECURITE ──────────────────────────────────────────────
INSERT INTO REF_SECURITE VALUES
(-1, 'Non renseigné'),
(0,  'Aucun équipement'),
(1,  'Ceinture'),
(2,  'Casque'),
(3,  'Dispositif enfants'),
(4,  'Gilet réfléchissant'),
(5,  'Airbag (2RM/3RM)'),
(6,  'Gants (2RM/3RM)'),
(7,  'Gants + Airbag (2RM/3RM)'),
(8,  'Non déterminable'),
(9,  'Autre');

-- ── REF_LOC_PIETON ────────────────────────────────────────────
INSERT INTO REF_LOC_PIETON VALUES
(-1, 'Non renseigné',                        NULL),
(0,  'Sans objet',                            NULL),
(1,  'A + 50 m du passage piéton',           'Sur chaussée'),
(2,  'A – 50 m du passage piéton',           'Sur chaussée'),
(3,  'Sans signalisation lumineuse',          'Sur passage piéton'),
(4,  'Avec signalisation lumineuse',          'Sur passage piéton'),
(5,  'Sur trottoir',                          'Divers'),
(6,  'Sur accotement',                        'Divers'),
(7,  'Sur refuge ou BAU',                     'Divers'),
(8,  'Sur contre allée',                      'Divers'),
(9,  'Inconnue',                              'Divers');

-- ── REF_ACTION_PIETON ─────────────────────────────────────────
INSERT INTO REF_ACTION_PIETON VALUES
('-1', 'Non renseigné',                       NULL),
('0',  'Non renseigné ou sans objet',         'Se déplaçant'),
('1',  'Sens véhicule heurtant',              'Se déplaçant'),
('2',  'Sens inverse du véhicule',            'Se déplaçant'),
('3',  'Traversant',                          'Divers'),
('4',  'Masqué',                              'Divers'),
('5',  'Jouant – courant',                    'Divers'),
('6',  'Avec animal',                         'Divers'),
('9',  'Autre',                               'Divers'),
('A',  'Monte/descend du véhicule',           'Divers'),
('B',  'Inconnue',                            'Divers');

-- ── REF_ETAT_PIETON ───────────────────────────────────────────
INSERT INTO REF_ETAT_PIETON VALUES
(-1, 'Non renseigné'),
(1,  'Seul'),
(2,  'Accompagné'),
(3,  'En groupe');


-- ==============================================================
--  INDEX (optimisation des jointures fréquentes)
-- ==============================================================

CREATE INDEX idx_carac_an      ON CARACTERISTIQUES (an);
CREATE INDEX idx_carac_dep_com ON CARACTERISTIQUES (dep, com);
CREATE INDEX idx_carac_col     ON CARACTERISTIQUES (col);
CREATE INDEX idx_carac_lum     ON CARACTERISTIQUES (lum);

CREATE INDEX idx_lieux_catr    ON LIEUX (catr);
CREATE INDEX idx_lieux_surf    ON LIEUX (surf);

CREATE INDEX idx_veh_num_acc   ON VEHICULES (Num_Acc);
CREATE INDEX idx_veh_catv      ON VEHICULES (catv);
CREATE INDEX idx_veh_motor     ON VEHICULES (motor);

CREATE INDEX idx_usa_num_acc   ON USAGERS (Num_Acc);
CREATE INDEX idx_usa_veh       ON USAGERS (Num_Acc, id_vehicule);
CREATE INDEX idx_usa_grav      ON USAGERS (grav);
CREATE INDEX idx_usa_catu      ON USAGERS (catu);
