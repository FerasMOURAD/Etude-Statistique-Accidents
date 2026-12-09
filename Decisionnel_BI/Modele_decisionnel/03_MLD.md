# MLD — Modèle Logique de Données
## Base BAAC — Accidents corporels de la circulation routière

> Notation : **Relationnelle**  
> Convention : **PK** = clé primaire, **FK** = clé étrangère, _souligné_ = clé primaire

---

## Schéma relationnel

### CARACTERISTIQUES (_Num_Acc_, jour, mois, an, hrmn, lum, dep, com, agg, int, atm, col, adr, lat, long)

### LIEUX (_Num_Acc#_, catr, voie, V1, V2, circ, nbv, vosp, prof, pr, pr1, plan, lartpc, larrout, surf, infra, situ, vma)
> *Évolution ONISR (2023+) :* `Num_Acc` n'est plus strictement unique dans les fichiers `lieux` à partir de 2023 (plusieurs voies possibles pour un même accident aux intersections, ~28,8 % des cas). Dans `BAAC_DWH`, cette multiplicité `1:n` est conservée intégralement dans `BRIDGE_ACCIDENT_LIEU` (`Num_Acc`, `tk_lieu_route`, `rang_lieu`, `est_voie_principale`, `poids_lieu`).

### VEHICULES (_Num_Acc#_, _id_vehicule_, Num_Veh, senc, catv, obs, obsm, choc, manv, motor, occutc)

### USAGERS (_Num_Acc#_, _id_usager_, id_vehicule#, num_Veh, place, catu, grav, sexe, An_nais, trajet, secu1, secu2, secu3, locp, actp, etatp)

> **Convention** : `#` après un attribut signifie qu'il s'agit d'une clé étrangère.

---

## Détail des tables

### Table : CARACTERISTIQUES

| Attribut | Type | Contrainte |
|---|---|---|
| **Num_Acc** | VARCHAR(20) | PK, NOT NULL |
| jour | TINYINT | NOT NULL |
| mois | TINYINT | NOT NULL |
| an | SMALLINT | NOT NULL |
| hrmn | VARCHAR(4) | NOT NULL |
| lum | TINYINT | NOT NULL |
| dep | VARCHAR(3) | NOT NULL |
| com | VARCHAR(5) | NOT NULL |
| agg | TINYINT | NOT NULL |
| int | TINYINT | NOT NULL |
| atm | TINYINT | NOT NULL |
| col | TINYINT | NOT NULL |
| adr | VARCHAR(255) | NULL |
| lat | DECIMAL(10,7) | NULL |
| long | DECIMAL(10,7) | NULL |

---

### Table : LIEUX

| Attribut | Type | Contrainte |
|---|---|---|
| **Num_Acc** | VARCHAR(20) | PK, FK → CARACTERISTIQUES(Num_Acc), NOT NULL |
| catr | TINYINT | NOT NULL |
| voie | VARCHAR(10) | NULL |
| V1 | VARCHAR(5) | NULL |
| V2 | VARCHAR(5) | NULL |
| circ | TINYINT | NOT NULL |
| nbv | TINYINT | NULL |
| vosp | TINYINT | NOT NULL |
| prof | TINYINT | NOT NULL |
| pr | INT | NULL |
| pr1 | INT | NULL |
| plan | TINYINT | NOT NULL |
| lartpc | DECIMAL(5,2) | NULL |
| larrout | DECIMAL(5,2) | NULL |
| surf | TINYINT | NOT NULL |
| infra | TINYINT | NOT NULL |
| situ | TINYINT | NOT NULL |
| vma | SMALLINT | NULL |

---

### Table : VEHICULES

| Attribut | Type | Contrainte |
|---|---|---|
| **Num_Acc** | VARCHAR(20) | PK (partiel), FK → CARACTERISTIQUES(Num_Acc), NOT NULL |
| **id_vehicule** | INT | PK (partiel), NOT NULL |
| Num_Veh | VARCHAR(5) | NOT NULL |
| senc | TINYINT | NOT NULL |
| catv | TINYINT | NOT NULL |
| obs | TINYINT | NOT NULL |
| obsm | TINYINT | NOT NULL |
| choc | TINYINT | NOT NULL |
| manv | TINYINT | NOT NULL |
| motor | TINYINT | NOT NULL |
| occutc | SMALLINT | NULL |

> **Clé primaire composite** : (Num_Acc, id_vehicule)

---

### Table : USAGERS

| Attribut | Type | Contrainte |
|---|---|---|
| **Num_Acc** | VARCHAR(20) | PK (partiel), FK → CARACTERISTIQUES(Num_Acc), NOT NULL |
| **id_usager** | INT | PK (partiel), NOT NULL |
| id_vehicule | INT | FK → VEHICULES(id_vehicule) — avec Num_Acc, NOT NULL |
| num_Veh | VARCHAR(5) | NOT NULL |
| place | TINYINT | NULL |
| catu | TINYINT | NOT NULL |
| grav | TINYINT | NOT NULL |
| sexe | TINYINT | NULL |
| An_nais | SMALLINT | NULL |
| trajet | TINYINT | NULL |
| secu1 | TINYINT | NULL |
| secu2 | TINYINT | NULL |
| secu3 | TINYINT | NULL |
| locp | TINYINT | NULL |
| actp | VARCHAR(2) | NULL |
| etatp | TINYINT | NULL |

> **Clé primaire composite** : (Num_Acc, id_usager)  
> **Clé étrangère composite** : (Num_Acc, id_vehicule) → VEHICULES(Num_Acc, id_vehicule)

---

## Schéma de jointure

```
CARACTERISTIQUES
       │
       │ Num_Acc (1,1)
       ├──────────────────────────► LIEUX (1,1)
       │                            Num_Acc
       │
       │ Num_Acc (1,n)
       └──────────────────────────► VEHICULES (1,n)
                                    (Num_Acc, id_vehicule)
                                           │
                                           │ (Num_Acc, id_vehicule) (1,n)
                                           └──────────────────────────► USAGERS (1,n)
                                                                        (Num_Acc, id_usager)
```

---

## Règles de passage MCD → MLD

| Règle appliquée | Résultat |
|---|---|
| Entité ACCIDENT → table CARACTERISTIQUES | `Num_Acc` devient PK |
| Entité LIEU → table LIEUX | `Num_Acc` est PK et FK (relation 1,1 – extension d'ACCIDENT) |
| Association 1,n ACCIDENT–VEHICULE | `Num_Acc` migre dans VEHICULES comme FK |
| Association 1,n VEHICULE–USAGER | `(Num_Acc, id_vehicule)` migre dans USAGERS comme FK composite |
| Clés composites pour VEHICULES et USAGERS | Nécessaires car un même véhicule/usager peut appartenir à plusieurs accidents (réidentification par Num_Acc) |
