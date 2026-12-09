# MPD — Modèle Physique de Données
## Base BAAC — Accidents corporels de la circulation routière

> SGBD cible : **MySQL / MariaDB** (compatible PostgreSQL avec ajustements mineurs)  
> Encodage : **UTF-8**

---

## Script SQL de création

```sql
-- ============================================================
-- MPD - Base de données BAAC
-- Accidents corporels de la circulation routière (2005-2024)
-- ONISR — Observatoire national interministériel de la sécurité routière
-- ============================================================

CREATE DATABASE IF NOT EXISTS baac
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE baac;

-- ============================================================
-- TABLE 1 : CARACTERISTIQUES
-- Décrit les circonstances générales de l'accident
-- ============================================================

CREATE TABLE CARACTERISTIQUES (
    Num_Acc     VARCHAR(20)     NOT NULL,
    jour        TINYINT UNSIGNED NOT NULL        COMMENT 'Jour de l''accident (1-31)',
    mois        TINYINT UNSIGNED NOT NULL        COMMENT 'Mois de l''accident (1-12)',
    an          SMALLINT UNSIGNED NOT NULL       COMMENT 'Année de l''accident',
    hrmn        VARCHAR(4)      NOT NULL         COMMENT 'Heure et minutes (HHMM)',
    lum         TINYINT         NOT NULL         COMMENT '1=Plein jour, 2=Crépuscule, 3=Nuit sans éclairage, 4=Nuit éclairage éteint, 5=Nuit éclairage allumé',
    dep         VARCHAR(3)      NOT NULL         COMMENT 'Code département INSEE (ex: 75, 2A, 2B)',
    com         VARCHAR(5)      NOT NULL         COMMENT 'Code commune INSEE (dept + 3 chiffres)',
    agg         TINYINT         NOT NULL         COMMENT '1=Hors agglomération, 2=En agglomération',
    `int`       TINYINT         NOT NULL         COMMENT '1=Hors intersection, 2=En X, 3=En T, 4=En Y, 5=+4 branches, 6=Giratoire, 7=Place, 8=Passage à niveau, 9=Autre',
    atm         TINYINT         NOT NULL         COMMENT '-1=NR, 1=Normale, 2=Pluie légère, 3=Pluie forte, 4=Neige/grêle, 5=Brouillard, 6=Vent fort, 7=Éblouissant, 8=Couvert, 9=Autre',
    col         TINYINT         NOT NULL         COMMENT '-1=NR, 1=Frontale, 2=Par arrière, 3=Par côté, 4=En chaîne, 5=Multiples, 6=Autre, 7=Sans collision',
    adr         VARCHAR(255)    NULL             COMMENT 'Adresse postale (agglomération uniquement)',
    lat         DECIMAL(10,7)   NULL             COMMENT 'Latitude WGS84',
    `long`      DECIMAL(10,7)   NULL             COMMENT 'Longitude WGS84',

    -- Contraintes
    CONSTRAINT pk_caracteristiques PRIMARY KEY (Num_Acc),
    CONSTRAINT chk_jour  CHECK (jour  BETWEEN 1 AND 31),
    CONSTRAINT chk_mois  CHECK (mois  BETWEEN 1 AND 12),
    CONSTRAINT chk_lum   CHECK (lum   BETWEEN 1 AND 5),
    CONSTRAINT chk_agg   CHECK (agg   IN (1, 2)),
    CONSTRAINT chk_col   CHECK (col   BETWEEN -1 AND 7),
    CONSTRAINT chk_atm   CHECK (atm   BETWEEN -1 AND 9)
) ENGINE=InnoDB
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci
  COMMENT='Caractéristiques générales des accidents corporels';


-- ============================================================
-- TABLE 2 : LIEUX
-- Décrit le lieu principal de l'accident
-- ============================================================

CREATE TABLE LIEUX (
    Num_Acc     VARCHAR(20)     NOT NULL,
    catr        TINYINT         NOT NULL         COMMENT '1=Autoroute, 2=Nationale, 3=Départementale, 4=Communale, 5=Hors réseau, 6=Parking, 7=Métropole urbaine, 9=Autre',
    voie        VARCHAR(10)     NULL             COMMENT 'Numéro de la route',
    V1          VARCHAR(5)      NULL             COMMENT 'Indice numérique de route (bis, ter...)',
    V2          VARCHAR(5)      NULL             COMMENT 'Indice alphanumérique de route',
    circ        TINYINT         NOT NULL         COMMENT '-1=NR, 1=Sens unique, 2=Bidirectionnel, 3=Chaussées séparées, 4=Voies variables',
    nbv         TINYINT UNSIGNED NULL            COMMENT 'Nombre total de voies de circulation',
    vosp        TINYINT         NOT NULL         COMMENT '-1=NR, 0=Sans objet, 1=Piste cyclable, 2=Bande cyclable, 3=Voie réservée',
    prof        TINYINT         NOT NULL         COMMENT '-1=NR, 1=Plat, 2=Pente, 3=Sommet de côte, 4=Bas de côte',
    pr          INT             NULL             COMMENT 'Numéro du PR de rattachement (-1 si NR)',
    pr1         INT             NULL             COMMENT 'Distance en mètres au PR (-1 si NR)',
    plan        TINYINT         NOT NULL         COMMENT '-1=NR, 1=Rectiligne, 2=Courbe gauche, 3=Courbe droite, 4=En S',
    lartpc      DECIMAL(5,2)    NULL             COMMENT 'Largeur du terre-plein central en mètres',
    larrout     DECIMAL(5,2)    NULL             COMMENT 'Largeur de la chaussée en mètres',
    surf        TINYINT         NOT NULL         COMMENT '-1=NR, 1=Normale, 2=Mouillée, 3=Flaques, 4=Inondée, 5=Enneigée, 6=Boue, 7=Verglacée, 8=Corps gras, 9=Autre',
    infra       TINYINT         NOT NULL         COMMENT '-1=NR, 0=Aucun, 1=Tunnel, 2=Pont, 3=Bretelle, 4=Voie ferrée, 5=Carrefour, 6=Zone piétonne, 7=Péage, 8=Chantier, 9=Autre',
    situ        TINYINT         NOT NULL         COMMENT '-1=NR, 0=Aucun, 1=Sur chaussée, 2=BAU, 3=Accotement, 4=Trottoir, 5=Piste cyclable, 6=Autre voie, 8=Autres',
    vma         SMALLINT UNSIGNED NULL           COMMENT 'Vitesse maximale autorisée en km/h',

    -- Contraintes
    CONSTRAINT pk_lieux PRIMARY KEY (Num_Acc),
    CONSTRAINT fk_lieux_acc FOREIGN KEY (Num_Acc)
        REFERENCES CARACTERISTIQUES (Num_Acc)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_catr CHECK (catr IN (1,2,3,4,5,6,7,9)),
    CONSTRAINT chk_surf CHECK (surf BETWEEN -1 AND 9),
    CONSTRAINT chk_prof CHECK (prof IN (-1,1,2,3,4))
) ENGINE=InnoDB
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci
  COMMENT='Caractéristiques du lieu de l''accident';


-- ============================================================
-- TABLE 3 : VEHICULES
-- Décrit chaque véhicule impliqué dans un accident
-- ============================================================

CREATE TABLE VEHICULES (
    Num_Acc     VARCHAR(20)     NOT NULL,
    id_vehicule INT             NOT NULL,
    Num_Veh     VARCHAR(5)      NOT NULL         COMMENT 'Identifiant alphanumérique du véhicule (A, B, C...)',
    senc        TINYINT         NOT NULL         COMMENT '-1=NR, 0=Inconnu, 1=PK/PR croissant, 2=PK/PR décroissant, 3=Sans repère',
    catv        TINYINT         NOT NULL         COMMENT '00=Indéterminable, 01=Vélo, 02=Cyclo<50, 07=VL, 10=VU, 13=PL 3,5-7,5T, 14=PL>7,5T, 37=Bus, 40=Tramway, 50=EDP moteur, 60=EDP sans moteur, 80=VAE, 99=Autre',
    obs         TINYINT         NOT NULL         COMMENT '-1=NR, 0=Sans objet, 1-17=Type obstacle fixe',
    obsm        TINYINT         NOT NULL         COMMENT '-1=NR, 0=Aucun, 1=Piéton, 2=Véhicule, 4=Véhicule rail, 5=Animal dom., 6=Animal sauvage, 9=Autre',
    choc        TINYINT         NOT NULL         COMMENT '-1=NR, 0=Aucun, 1=Avant, 2=Avant droit, 3=Avant gauche, 4=Arrière, 5=Arrière droit, 6=Arrière gauche, 7=Côté droit, 8=Côté gauche, 9=Multiples',
    manv        TINYINT         NOT NULL         COMMENT '-1=NR, 0=Inconnue, 1-26=Type de manœuvre',
    motor       TINYINT         NOT NULL         COMMENT '-1=NR, 0=Inconnu, 1=Hydrocarbures, 2=Hybride, 3=Électrique, 4=Hydrogène, 5=Humaine, 6=Autre',
    occutc      SMALLINT UNSIGNED NULL           COMMENT 'Nombre d''occupants dans le transport en commun',

    -- Contraintes
    CONSTRAINT pk_vehicules PRIMARY KEY (Num_Acc, id_vehicule),
    CONSTRAINT fk_vehicules_acc FOREIGN KEY (Num_Acc)
        REFERENCES CARACTERISTIQUES (Num_Acc)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_motor CHECK (motor BETWEEN -1 AND 6),
    CONSTRAINT chk_choc  CHECK (choc  BETWEEN -1 AND 9),
    CONSTRAINT chk_obsm  CHECK (obsm  IN (-1,0,1,2,4,5,6,9))
) ENGINE=InnoDB
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci
  COMMENT='Véhicules impliqués dans les accidents';


-- ============================================================
-- TABLE 4 : USAGERS
-- Décrit chaque usager (conducteur, passager, piéton)
-- ============================================================

CREATE TABLE USAGERS (
    Num_Acc     VARCHAR(20)     NOT NULL,
    id_usager   INT             NOT NULL,
    id_vehicule INT             NOT NULL,
    num_Veh     VARCHAR(5)      NOT NULL         COMMENT 'Identifiant alphanumérique du véhicule',
    place       TINYINT         NULL             COMMENT 'Place dans le véhicule ; 10=Piéton',
    catu        TINYINT         NOT NULL         COMMENT '1=Conducteur, 2=Passager, 3=Piéton',
    grav        TINYINT         NOT NULL         COMMENT '1=Indemne, 2=Tué, 3=Blessé hospitalisé, 4=Blessé léger',
    sexe        TINYINT         NULL             COMMENT '1=Masculin, 2=Féminin ; NULL si usager en fuite',
    An_nais     SMALLINT        NULL             COMMENT 'Année de naissance ; NULL si usager en fuite',
    trajet      TINYINT         NULL             COMMENT '-1/0=NR, 1=Dom-Travail, 2=Dom-École, 3=Courses, 4=Pro, 5=Loisirs, 9=Autre',
    secu1       TINYINT         NULL             COMMENT '-1=NR, 0=Aucun, 1=Ceinture, 2=Casque, 3=Dispositif enfant, 4=Gilet, 5=Airbag, 6=Gants, 7=Gants+Airbag, 8=Non déterminable, 9=Autre',
    secu2       TINYINT         NULL             COMMENT 'Idem secu1 — 2ème équipement de sécurité',
    secu3       TINYINT         NULL             COMMENT 'Idem secu1 — 3ème équipement de sécurité',
    locp        TINYINT         NULL             COMMENT '-1=NR, 0=Sans objet, 1-9=Localisation du piéton',
    actp        VARCHAR(2)      NULL             COMMENT '-1=NR, 0-9, A, B=Action du piéton',
    etatp       TINYINT         NULL             COMMENT '-1=NR, 1=Seul, 2=Accompagné, 3=En groupe',

    -- Contraintes
    CONSTRAINT pk_usagers PRIMARY KEY (Num_Acc, id_usager),
    CONSTRAINT fk_usagers_acc FOREIGN KEY (Num_Acc)
        REFERENCES CARACTERISTIQUES (Num_Acc)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_usagers_veh FOREIGN KEY (Num_Acc, id_vehicule)
        REFERENCES VEHICULES (Num_Acc, id_vehicule)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_catu  CHECK (catu  IN (1, 2, 3)),
    CONSTRAINT chk_grav  CHECK (grav  IN (1, 2, 3, 4)),
    CONSTRAINT chk_sexe  CHECK (sexe  IN (1, 2) OR sexe IS NULL),
    CONSTRAINT chk_etatp CHECK (etatp IN (-1, 1, 2, 3) OR etatp IS NULL)
) ENGINE=InnoDB
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci
  COMMENT='Usagers impliqués dans les accidents (conducteurs, passagers, piétons)';


-- ============================================================
-- INDEX pour optimiser les jointures et requêtes fréquentes
-- ============================================================

-- Index sur LIEUX (déjà indexé via PK = Num_Acc)

-- Index sur VEHICULES
CREATE INDEX idx_vehicules_num_acc ON VEHICULES (Num_Acc);
CREATE INDEX idx_vehicules_catv    ON VEHICULES (catv);

-- Index sur USAGERS
CREATE INDEX idx_usagers_num_acc     ON USAGERS (Num_Acc);
CREATE INDEX idx_usagers_id_vehicule ON USAGERS (Num_Acc, id_vehicule);
CREATE INDEX idx_usagers_grav        ON USAGERS (grav);
CREATE INDEX idx_usagers_catu        ON USAGERS (catu);

-- Index géographique sur CARACTERISTIQUES
CREATE INDEX idx_carac_dep_com ON CARACTERISTIQUES (dep, com);
CREATE INDEX idx_carac_an      ON CARACTERISTIQUES (an);
```

---

## Notes de modélisation physique

| Aspect | Choix retenu | Justification |
|---|---|---|
| Moteur | InnoDB | Support des clés étrangères et transactions ACID |
| Encodage | utf8mb4 | Gestion des caractères accentués français |
| PK CARACTERISTIQUES | VARCHAR(20) | `Num_Acc` est alphanumérique dans les CSV source |
| PK VEHICULES | (Num_Acc, id_vehicule) | Composite — un véhicule est unique dans le contexte d'un accident |
| PK USAGERS | (Num_Acc, id_usager) | Composite — même raisonnement que VEHICULES |
| FK ON DELETE CASCADE | Toutes les FK | La suppression d'un accident supprime tous les enregistrements liés |
| Types TINYINT | Codes catégoriels | Valeurs courtes (-1 à 99), économie d'espace de stockage |
| DECIMAL(10,7) | lat / long | Précision GPS suffisante (~1 cm de résolution) |
| NULL autorisés | Données BAAC incomplètes | Valeur -1 ou NULL selon le champ (spécification ONISR) |
