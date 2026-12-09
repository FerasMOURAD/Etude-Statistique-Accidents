# MCD — Modèle Conceptuel de Données
## Accidents corporels de la circulation routière (2021–2025)

> Notation : **Merise** (vue synthétique des 4 entités métier cœur).  
> Le modèle complet normalisé avec les 28 tables de nomenclatures `REF_*` (réalisé sous Looping) est fourni dans `SQL/Modelisation/looping_retroconception_complet.sql`.

---

## Diagramme MCD (vue cœur à 4 entités)

```mermaid
erDiagram
    CARACTERISTIQUE {
        string Num_Acc PK
        int jour
        int mois
        int an
        string hrmn
        int lum
        string dep
        string com
        int agg
        int inter
        int atm
        int col
        string adr
        decimal lat
        decimal long_
    }

    LIEU {
        int id_lieu PK
        int catr
        string voie
        string v1
        string v2
        int circ
        int nbv
        int vosp
        int prof
        string pr
        string pr1
        int plan_
        string lartpc
        decimal larrout
        int surf
        int infra
        int situ
        int vma
    }

    VEHICULE {
        string id_vehicule PK
        string num_veh
        int senc
        int catv
        int obs
        int obsm
        int choc
        int manv
        int motor
        int occutc
    }

    USAGER {
        string id_usager PK
        string num_veh
        int place
        int catu
        int grav
        int sexe
        int an_nais
        int trajet
        int secu1
        int secu2
        int secu3
        int locp
        string actp
        int etatp
    }

    CARACTERISTIQUE ||--|{ LIEU       : "se produit à (1:1 <= 2022, 1:n >= 2023)"
    CARACTERISTIQUE ||--|{ VEHICULE   : "implique"
    CARACTERISTIQUE ||--|{ USAGER     : "concerne"
    VEHICULE        ||--o{ USAGER     : "est associé à (occupant ou piéton heurté)"
```

---

## Description des entités

### CARACTERISTIQUE
Entité centrale décrivant les circonstances générales d'un accident corporel : date, heure, luminosité, conditions atmosphériques, type de collision, localisation administrative (`dep`, `com`) et coordonnées GPS (`lat`, `long_`).

- **Identifiant** : `Num_Acc` (`NVARCHAR(20)`).
- **Volumétrie 2021–2025** : `276 137` accidents (`~55 000` par an).

### LIEU
Décrit chaque voie impliquée dans l'accident : catégorie de route, régime de circulation, nombre de voies, profil, tracé en plan, surface, infrastructure, situation et vitesse maximale autorisée (`vma`).

- **Évolution ONISR depuis 2023** : jusqu'en 2022, chaque accident comptait exactement une ligne de lieu (`1:1`). À partir de 2023, un accident en intersection peut comporter plusieurs lignes de lieux (`~28,8 %` des accidents 2023–2025, soit `1:n`).
- **Traduction dans `BAAC_DWH`** : la totalité des `324 044` lignes de lieux 2021–2025 est conservée dans la table pont `BRIDGE_ACCIDENT_LIEU` (avec rang déterministe `rang_lieu` et poids `poids_lieu`), tandis que `FAIT_ACCIDENT` référence la voie principale (`rang_lieu = 1`).

### VEHICULE
Décrit chaque véhicule impliqué dans un accident (catégorie `catv`, point de choc `choc`, obstacles `obs`/`obsm`, manœuvre `manv`, motorisation `motor`).

- **Identifiant** : couple `(Num_Acc, id_vehicule)` (`id_vehicule` est alphanumérique avec espaces dans les CSV ONISR).

### USAGER
Décrit chaque personne impliquée : conducteur (`catu = 1`), passager (`catu = 2`) ou piéton (`catu = 3`), ainsi que sa gravité (`grav`), son profil (`sexe`, `an_nais`, `trajet`) et ses équipements de sécurité (`secu1` à `secu3`).

- **Lien avec VEHICULE** : tout usager est relié à un `id_vehicule`. Pour les piétons (`catu = 3`), il s'agit du véhicule qui les a heurtés (raison pour laquelle les analyses « effet carrosserie » filtrent sur les seuls occupants `catu IN {1, 2}`).
- **Usagers en fuite (depuis 2021)** : `sexe`, `an_nais` et parfois `grav` peuvent être absents (`NULL` / `-1`).

---

## Associations et cardinalités Merise

| Association | Entité 1 | Card. côté Entité 1 | Card. côté Entité 2 | Entité 2 | Sémantique |
|---|---|---|---|---|---|
| **se produit à** | `CARACTERISTIQUE` | `1,n` (`1,1` ≤ 2022) | `1,1` | `LIEU` | Un accident concerne une ou plusieurs voies (depuis 2023) ; une ligne de lieu décrit un seul accident |
| **implique** | `CARACTERISTIQUE` | `1,n` | `1,1` | `VEHICULE` | Un accident implique au moins un véhicule ; chaque enregistrement véhicule appartient à un seul accident |
| **concerne** | `CARACTERISTIQUE` | `1,n` | `1,1` | `USAGER` | Un accident concerne au moins un usager ; chaque enregistrement usager appartient à un seul accident |
| **est associé à** | `VEHICULE` | `0,n` | `0,1` | `USAGER` | Un véhicule est associé à zéro (ex. véhicule en stationnement/fuite) ou plusieurs usagers ; un usager est rattaché à au plus un véhicule (occupant ou piéton heurté) |
