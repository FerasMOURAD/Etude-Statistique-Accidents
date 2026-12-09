# MLD — Modèle Logique de Données
## Accidents corporels de la circulation routière (2021–2025)

> Notation : **Relationnelle** — cohérente avec la base `BAAC_ODS` (`SQL/02_create_BAAC_ODS.sql`).  
> Convention : **PK** = clé primaire (`_souligné_`), **FK** = clé étrangère (`#`).  
> Le schéma relationnel complet incluant les 28 tables de référence `REF_*` se trouve dans `SQL/Modelisation/looping_retroconception_complet.sql`.

---

## Schéma relationnel (couche ODS)

### ODS_CARACTERISTIQUES (`_Num_Acc_`, jour, mois, an, hrmn, heure, minute_acc, lum, dep, com, agg, inter, atm, col, adr, lat, long_, annee_source)

### ODS_LIEUX (`_id_lieu_`, Num_Acc#, catr, voie, v1, v2, circ, nbv, vosp, prof, pr, pr1, plan_, lartpc, larrout, surf, infra, situ, vma, annee_source)
> *Multiplicité `1:n` depuis 2023 :* `Num_Acc` n'est plus unique dans `lieux.csv` à partir de 2023 (~28,8 % d'accidents multi-voies). `id_lieu` (clé de substitution `IDENTITY`) garantit l'unicité physique sans perte de ligne en ODS, et `BRIDGE_ACCIDENT_LIEU` propage cette cardinalité `1:n` dans l'entrepôt `BAAC_DWH`.

### ODS_VEHICULES (`_Num_Acc#_`, `_id_vehicule_`, num_veh, senc, catv, obs, obsm, choc, manv, motor, occutc, annee_source)

### ODS_USAGERS (`_Num_Acc#_`, `_id_usager_`, id_vehicule#, num_veh, place, catu, grav, sexe, an_nais, age_usager, trajet, secu1, secu2, secu3, locp, actp, etatp, annee_source)

---

## Détail des tables (types SQL Server)

### Table : `ODS_CARACTERISTIQUES`

| Attribut | Type SQL Server | Contrainte |
|---|---|---|
| **Num_Acc** | `NVARCHAR(20)` | PK, NOT NULL |
| jour | `INT` | NULL |
| mois | `INT` | NULL |
| an | `INT` | NULL |
| hrmn | `NVARCHAR(10)` | NULL |
| heure | `INT` | NULL (dérivé de `hrmn`) |
| minute_acc | `INT` | NULL (dérivé de `hrmn`) |
| lum | `INT` | NULL |
| dep | `NVARCHAR(10)` | NULL |
| com | `NVARCHAR(10)` | NULL |
| agg | `INT` | NULL |
| inter | `INT` | NULL |
| atm | `INT` | NULL |
| col | `INT` | NULL |
| adr | `NVARCHAR(500)` | NULL |
| lat | `DECIMAL(11,8)` | NULL |
| long_ | `DECIMAL(11,8)` | NULL |
| annee_source | `INT` | NOT NULL |

---

### Table : `ODS_LIEUX`

| Attribut | Type SQL Server | Contrainte |
|---|---|---|
| **id_lieu** | `INT IDENTITY(1,1)` | PK, NOT NULL |
| **Num_Acc** | `NVARCHAR(20)` | FK → `ODS_CARACTERISTIQUES(Num_Acc)`, NOT NULL |
| catr | `INT` | NULL |
| voie | `NVARCHAR(500)` | NULL |
| v1 | `NVARCHAR(20)` | NULL |
| v2 | `NVARCHAR(20)` | NULL |
| circ | `INT` | NULL |
| nbv | `INT` | NULL |
| vosp | `INT` | NULL |
| prof | `INT` | NULL |
| pr | `NVARCHAR(20)` | NULL |
| pr1 | `NVARCHAR(20)` | NULL |
| plan_ | `INT` | NULL |
| lartpc | `NVARCHAR(20)` | NULL |
| larrout | `DECIMAL(10,2)` | NULL |
| surf | `INT` | NULL |
| infra | `INT` | NULL |
| situ | `INT` | NULL |
| vma | `INT` | NULL |
| annee_source | `INT` | NOT NULL |

---

### Table : `ODS_VEHICULES`

| Attribut | Type SQL Server | Contrainte |
|---|---|---|
| **Num_Acc** | `NVARCHAR(20)` | PK (partiel), FK → `ODS_CARACTERISTIQUES(Num_Acc)`, NOT NULL |
| **id_vehicule** | `NVARCHAR(50)` | PK (partiel), NOT NULL |
| num_veh | `NVARCHAR(20)` | NULL |
| senc | `INT` | NULL |
| catv | `INT` | NULL |
| obs | `INT` | NULL |
| obsm | `INT` | NULL |
| choc | `INT` | NULL |
| manv | `INT` | NULL |
| motor | `INT` | NULL |
| occutc | `INT` | NULL |
| annee_source | `INT` | NOT NULL |

---

### Table : `ODS_USAGERS`

| Attribut | Type SQL Server | Contrainte |
|---|---|---|
| **Num_Acc** | `NVARCHAR(20)` | PK (partiel), FK → `ODS_CARACTERISTIQUES(Num_Acc)`, NOT NULL |
| **id_usager** | `NVARCHAR(50)` | PK (partiel), NOT NULL |
| id_vehicule | `NVARCHAR(50)` | FK logique → `ODS_VEHICULES(Num_Acc, id_vehicule)`, NULL |
| num_veh | `NVARCHAR(20)` | NULL |
| place | `INT` | NULL |
| catu | `INT` | NULL |
| grav | `INT` | NULL |
| sexe | `INT` | NULL |
| an_nais | `INT` | NULL |
| age_usager | `INT` | NULL (dérivé : `annee_source - an_nais`, `-1` si hors `[1900, annee_source]`) |
| trajet | `INT` | NULL |
| secu1 | `INT` | NULL |
| secu2 | `INT` | NULL |
| secu3 | `INT` | NULL |
| locp | `INT` | NULL |
| actp | `NVARCHAR(10)` | NULL |
| etatp | `INT` | NULL |
| annee_source | `INT` | NOT NULL |

---

## Schéma de jointure

```
ODS_CARACTERISTIQUES (1)
       │
       ├─── 1:n (Num_Acc) ──────────────► ODS_LIEUX (id_lieu)
       │
       ├─── 1:n (Num_Acc) ──────────────► ODS_VEHICULES (Num_Acc, id_vehicule)
       │                                         │
       └─── 1:n (Num_Acc) ───┐                   │ 0:n (Num_Acc, id_vehicule)
                             ▼                   ▼
                       ODS_USAGERS (Num_Acc, id_usager)
```

---

## Règles de passage MCD → MLD (puis MLD → DWH)

| Règle appliquée | Résultat |
|---|---|
| Entité `CARACTERISTIQUE` → `ODS_CARACTERISTIQUES` | `Num_Acc` devient clé primaire |
| Association `1,n` `CARACTERISTIQUE`–`LIEU` → `ODS_LIEUX` | Clé technique `id_lieu` + clé étrangère `Num_Acc` (sans perte multi-lieux 2023+) |
| Association `1,n` `CARACTERISTIQUE`–`VEHICULE` → `ODS_VEHICULES` | Clé composite `(Num_Acc, id_vehicule)` |
| Associations `CARACTERISTIQUE`/`VEHICULE`–`USAGER` → `ODS_USAGERS` | Clé composite `(Num_Acc, id_usager)` + référence `id_vehicule` |
| Passage ODS → Entrepôt `BAAC_DWH` (`SQL/03_create_BAAC_DWH.sql`) | Modèle en constellation : 7 dimensions avec sentinelles `-1`, 2 tables de faits (`FAIT_ACCIDENT`, `FAIT_VICTIME`) et 1 table pont (`BRIDGE_ACCIDENT_LIEU`) |
