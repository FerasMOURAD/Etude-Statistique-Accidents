# MCD — Modèle Conceptuel de Données
## Base BAAC — Accidents corporels de la circulation routière

> Notation : **Merise**  
> Représentation : entités, associations, cardinalités

---

## Diagramme MCD

```mermaid
erDiagram
    ACCIDENT {
        string Num_Acc PK
        int jour
        int mois
        int an
        string hrmn
        int lum
        string dep
        string com
        int agg
        int int_
        int atm
        int col
        string adr
        decimal lat
        decimal long_
    }

    LIEU {
        string Num_Acc PK
        int catr
        string voie
        string V1
        string V2
        int circ
        int nbv
        int vosp
        int prof
        int pr
        int pr1
        int plan
        decimal lartpc
        decimal larrout
        int surf
        int infra
        int situ
        int vma
    }

    VEHICULE {
        string Num_Acc PK
        int id_vehicule PK
        string Num_Veh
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
        string Num_Acc PK
        int id_usager PK
        int id_vehicule FK
        string num_Veh
        int place
        int catu
        int grav
        int sexe
        int An_nais
        int trajet
        int secu1
        int secu2
        int secu3
        int locp
        string actp
        int etatp
    }

    ACCIDENT ||--|{ LIEU       : "se produit à (1:1 <= 2022, 1:n >= 2023)"
    ACCIDENT ||--o{ VEHICULE   : "implique"
    VEHICULE ||--o{ USAGER     : "transporte"
```

> **Note méthodologique (évolution ONISR depuis 2023) :** Jusqu'en 2022, la relation `ACCIDENT — LIEU` était strictement `1:1`. À partir du millésime 2023, un accident survenant à une intersection peut comporter plusieurs lignes dans `lieux.csv` (~28,8 % des accidents en 2023–2025, relation `1:n`). Dans l'entrepôt `BAAC_DWH`, l'intégralité des lignes de lieux est conservée dans la table pont `BRIDGE_ACCIDENT_LIEU` (avec facteur de pondération `poids_lieu`), tandis que `FAIT_ACCIDENT` retient la voie principale par une règle déterministe de complétude.

---

## Description des entités

### ACCIDENT
Entité centrale. Décrit les **circonstances générales** de l'accident : date, heure, conditions météo, type de collision, localisation administrative et géographique.

- **Identifiant** : `Num_Acc`
- **Occurrences** : 1 ligne par accident (entre ~50 000 et ~80 000 par an)

---

### LIEU
Décrit le **lieu précis** de l'accident : caractéristiques de la route (catégorie, profil, largeur, état de surface, infrastructure).

- **Identifiant** : `Num_Acc` (même valeur que l'accident)
- **Relation** : Un accident a **exactement un** lieu décrit → association 1,1 – 1,1

---

### VEHICULE
Décrit chaque **véhicule impliqué** dans un accident. Plusieurs véhicules peuvent être liés à un même accident.

- **Identifiant** : `(Num_Acc, id_vehicule)` — clé composite
- **Relation avec ACCIDENT** : Un accident implique **un ou plusieurs** véhicules → 1,1 – 1,n
- **Relation avec USAGER** : Un véhicule transporte **un ou plusieurs** usagers → 1,1 – 1,n

---

### USAGER
Décrit chaque **usager** (conducteur, passager, piéton) impliqué dans un accident.

- **Identifiant** : `(Num_Acc, id_usager)` — clé composite
- **Lien avec véhicule** : via `id_vehicule` (les piétons sont rattachés au véhicule qui les a heurtés)
- **Données sensibles** : sexe, An_nais et grav peuvent être absents pour les usagers en fuite (depuis 2021)

---

## Associations et cardinalités

| Association | Entité 1 | Card. 1 | Card. 2 | Entité 2 | Sémantique |
|---|---|---|---|---|---|
| **se produit à** | ACCIDENT | 1,1 | 1,1 | LIEU | Chaque accident a exactement un lieu ; chaque lieu correspond à un seul accident |
| **implique** | ACCIDENT | 1,1 | 1,n | VEHICULE | Un accident implique au moins un véhicule ; un véhicule appartient à un seul accident |
| **transporte** | VEHICULE | 1,1 | 1,n | USAGER | Un véhicule a au moins un usager associé ; un usager est lié à un seul véhicule |

> **Note** : La relation ACCIDENT – LIEU est de type **1,1 – 1,1** car les deux tables partagent la même clé primaire `Num_Acc`. Dans une modélisation stricte Merise, LIEU peut être vu comme une entité faible ou une extension d'ACCIDENT.
