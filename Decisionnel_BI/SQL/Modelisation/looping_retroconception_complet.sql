-- ============================================================
--  SCRIPT RETROCONCEPTION LOOPING — BASE BAAC
--  Syntaxe : SQL standard (compatible Looping)
--  Pas de ENGINE, CHARSET, backticks ni extensions MySQL
-- ============================================================

-- ============================================================
--  PARTIE 1 — TABLES DE REFERENCE (nomenclatures)
-- ============================================================

CREATE TABLE REF_LUMINOSITE (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(60)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_LOCALISATION (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(40)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_INTERSECTION (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(60)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_ATM (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(60)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_COLLISION (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(80)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_CAT_ROUTE (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(80)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_CIRCULATION (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(60)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_VOIE_SPECIALE (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(40)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_PROFIL (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(40)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_PLAN (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(40)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_SURFACE (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(40)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_INFRASTRUCTURE (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(60)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_SITUATION (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(60)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_SENS_CIRC (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(80)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_CAT_VEHICULE (
    code     INTEGER       NOT NULL,
    libelle  VARCHAR(120)  NOT NULL,
    actif    INTEGER       NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_OBS_FIXE (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(80)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_OBS_MOBILE (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(40)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_CHOC (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(40)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_MANOEUVRE (
    code      INTEGER      NOT NULL,
    libelle   VARCHAR(80)  NOT NULL,
    categorie VARCHAR(40),
    PRIMARY KEY (code)
);

CREATE TABLE REF_MOTORISATION (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(40)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_CAT_USAGER (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(20)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_GRAVITE (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(40)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_SEXE (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(10)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_TRAJET (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(40)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_SECURITE (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(60)  NOT NULL,
    PRIMARY KEY (code)
);

CREATE TABLE REF_LOC_PIETON (
    code      INTEGER      NOT NULL,
    libelle   VARCHAR(60)  NOT NULL,
    categorie VARCHAR(30),
    PRIMARY KEY (code)
);

CREATE TABLE REF_ACTION_PIETON (
    code      VARCHAR(2)   NOT NULL,
    libelle   VARCHAR(60)  NOT NULL,
    categorie VARCHAR(30),
    PRIMARY KEY (code)
);

CREATE TABLE REF_ETAT_PIETON (
    code     INTEGER      NOT NULL,
    libelle  VARCHAR(20)  NOT NULL,
    PRIMARY KEY (code)
);

-- ============================================================
--  PARTIE 2 — TABLES PRINCIPALES
-- ============================================================

CREATE TABLE CARACTERISTIQUES (
    Num_Acc  VARCHAR(20)   NOT NULL,
    jour     INTEGER       NOT NULL,
    mois     INTEGER       NOT NULL,
    an       INTEGER       NOT NULL,
    hrmn     VARCHAR(4)    NOT NULL,
    lum      INTEGER       NOT NULL,
    dep      VARCHAR(3)    NOT NULL,
    com      VARCHAR(5)    NOT NULL,
    agg      INTEGER       NOT NULL,
    inter    INTEGER       NOT NULL,
    atm      INTEGER       NOT NULL,
    col      INTEGER       NOT NULL,
    adr      VARCHAR(255),
    lat      DECIMAL(10,7),
    long_    DECIMAL(10,7),
    PRIMARY KEY (Num_Acc),
    FOREIGN KEY (lum)   REFERENCES REF_LUMINOSITE   (code),
    FOREIGN KEY (agg)   REFERENCES REF_LOCALISATION  (code),
    FOREIGN KEY (inter) REFERENCES REF_INTERSECTION  (code),
    FOREIGN KEY (atm)   REFERENCES REF_ATM            (code),
    FOREIGN KEY (col)   REFERENCES REF_COLLISION      (code)
);

CREATE TABLE LIEUX (
    Num_Acc  VARCHAR(20)   NOT NULL,
    catr     INTEGER       NOT NULL,
    voie     VARCHAR(10),
    V1       VARCHAR(5),
    V2       VARCHAR(5),
    circ     INTEGER       NOT NULL,
    nbv      INTEGER,
    vosp     INTEGER       NOT NULL,
    prof     INTEGER       NOT NULL,
    pr       INTEGER,
    pr1      INTEGER,
    plan     INTEGER       NOT NULL,
    lartpc   DECIMAL(5,2),
    larrout  DECIMAL(5,2),
    surf     INTEGER       NOT NULL,
    infra    INTEGER       NOT NULL,
    situ     INTEGER       NOT NULL,
    vma      INTEGER,
    PRIMARY KEY (Num_Acc),
    FOREIGN KEY (Num_Acc) REFERENCES CARACTERISTIQUES (Num_Acc),
    FOREIGN KEY (catr)    REFERENCES REF_CAT_ROUTE     (code),
    FOREIGN KEY (circ)    REFERENCES REF_CIRCULATION    (code),
    FOREIGN KEY (vosp)    REFERENCES REF_VOIE_SPECIALE  (code),
    FOREIGN KEY (prof)    REFERENCES REF_PROFIL         (code),
    FOREIGN KEY (plan)    REFERENCES REF_PLAN           (code),
    FOREIGN KEY (surf)    REFERENCES REF_SURFACE        (code),
    FOREIGN KEY (infra)   REFERENCES REF_INFRASTRUCTURE (code),
    FOREIGN KEY (situ)    REFERENCES REF_SITUATION      (code)
);

CREATE TABLE VEHICULES (
    Num_Acc     VARCHAR(20)  NOT NULL,
    id_vehicule INTEGER      NOT NULL,
    Num_Veh     VARCHAR(5)   NOT NULL,
    senc        INTEGER      NOT NULL,
    catv        INTEGER      NOT NULL,
    obs         INTEGER      NOT NULL,
    obsm        INTEGER      NOT NULL,
    choc        INTEGER      NOT NULL,
    manv        INTEGER      NOT NULL,
    motor       INTEGER      NOT NULL,
    occutc      INTEGER,
    PRIMARY KEY (Num_Acc, id_vehicule),
    FOREIGN KEY (Num_Acc) REFERENCES CARACTERISTIQUES (Num_Acc),
    FOREIGN KEY (senc)    REFERENCES REF_SENS_CIRC     (code),
    FOREIGN KEY (catv)    REFERENCES REF_CAT_VEHICULE   (code),
    FOREIGN KEY (obs)     REFERENCES REF_OBS_FIXE       (code),
    FOREIGN KEY (obsm)    REFERENCES REF_OBS_MOBILE     (code),
    FOREIGN KEY (choc)    REFERENCES REF_CHOC           (code),
    FOREIGN KEY (manv)    REFERENCES REF_MANOEUVRE      (code),
    FOREIGN KEY (motor)   REFERENCES REF_MOTORISATION   (code)
);

CREATE TABLE USAGERS (
    Num_Acc     VARCHAR(20)  NOT NULL,
    id_usager   INTEGER      NOT NULL,
    id_vehicule INTEGER      NOT NULL,
    num_Veh     VARCHAR(5)   NOT NULL,
    place       INTEGER,
    catu        INTEGER      NOT NULL,
    grav        INTEGER      NOT NULL,
    sexe        INTEGER,
    An_nais     INTEGER,
    trajet      INTEGER,
    secu1       INTEGER,
    secu2       INTEGER,
    secu3       INTEGER,
    locp        INTEGER,
    actp        VARCHAR(2),
    etatp       INTEGER,
    PRIMARY KEY (Num_Acc, id_usager),
    FOREIGN KEY (Num_Acc, id_vehicule) REFERENCES VEHICULES        (Num_Acc, id_vehicule),
    FOREIGN KEY (Num_Acc)              REFERENCES CARACTERISTIQUES  (Num_Acc),
    FOREIGN KEY (catu)                 REFERENCES REF_CAT_USAGER    (code),
    FOREIGN KEY (grav)                 REFERENCES REF_GRAVITE       (code),
    FOREIGN KEY (sexe)                 REFERENCES REF_SEXE          (code),
    FOREIGN KEY (trajet)               REFERENCES REF_TRAJET        (code),
    FOREIGN KEY (secu1)                REFERENCES REF_SECURITE      (code),
    FOREIGN KEY (secu2)                REFERENCES REF_SECURITE      (code),
    FOREIGN KEY (secu3)                REFERENCES REF_SECURITE      (code),
    FOREIGN KEY (locp)                 REFERENCES REF_LOC_PIETON    (code),
    FOREIGN KEY (actp)                 REFERENCES REF_ACTION_PIETON (code),
    FOREIGN KEY (etatp)                REFERENCES REF_ETAT_PIETON   (code)
);
