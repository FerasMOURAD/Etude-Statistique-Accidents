# Dictionnaire de Données — Base Nationale des Accidents Corporels
## Accidents corporels de la circulation routière (millésimes 2021–2025)
> Source : ONISR — Observatoire national interministériel de la sécurité routière (`data.gouv.fr`)  
> SGBD cible : **Microsoft SQL Server (T-SQL)** — cohérent avec `SQL/02_create_BAAC_ODS.sql`

---

## Table CARACTERISTIQUES (`ODS_CARACTERISTIQUES`)

| Nom du champ | Désignation | Type SQL Server | Contrainte | Valeurs / Remarques (2021–2025) |
|---|---|---|---|---|
| **Num_Acc** | Identifiant de l'accident | `NVARCHAR(20)` | PK, NOT NULL | Identifiant unique de l'accident (12 caractères) |
| jour | Jour de l'accident | `INT` | NOT NULL | 1–31 |
| mois | Mois de l'accident | `INT` | NOT NULL | 1–12 |
| an | Année de l'accident | `INT` | NOT NULL | ex. 2021 à 2025 |
| hrmn | Heure et minutes de l'accident | `NVARCHAR(10)` | NULL | Format `HH:MM` dans les fichiers 2021–2025 (décomposé en `heure` et `minute_acc` en ODS) |
| lum | Conditions d'éclairage (Lumière) | `INT` | NULL | -1=NR, 1=Plein jour, 2=Crépuscule/aube, 3=Nuit sans éclairage, 4=Nuit éclairage éteint, 5=Nuit éclairage allumé |
| dep | Code département (INSEE) | `NVARCHAR(10)` | NULL | ex. `75`, `2A`, `2B`, `971`, `988` |
| com | Code commune (INSEE) | `NVARCHAR(10)` | NULL | Dept + 3 chiffres |
| agg | Localisation (agglomération) | `INT` | NULL | -1=NR, 1=Hors agglomération, 2=En agglomération |
| inter (`int` en CSV) | Type d'intersection | `INT` | NULL | -1=NR, 1=Hors intersection, 2=En X, 3=En T, 4=En Y, 5=+4 branches, 6=Giratoire, 7=Place, 8=Passage à niveau, 9=Autre |
| atm | Conditions atmosphériques | `INT` | NULL | -1=NR, 1=Normale, 2=Pluie légère, 3=Pluie forte, 4=Neige/grêle, 5=Brouillard/fumée, 6=Vent fort/tempête, 7=Éblouissant, 8=Couvert, 9=Autre |
| col | Type de collision | `INT` | NULL | -1=NR, 1=Frontale (2 véh.), 2=Arrière (2 véh.), 3=Côté (2 véh.), 4=En chaîne (3+), 5=Multiples (3+), 6=Autre, 7=Sans collision |
| adr | Adresse postale | `NVARCHAR(500)` | NULL | Texte libre (notamment en agglomération) |
| lat | Latitude (WGS84) | `DECIMAL(11,8)` | NULL | Géolocalisation GPS (virgule décimale convertie en point lors du passage Staging → ODS) |
| long_ (`long` en CSV) | Longitude (WGS84) | `DECIMAL(11,8)` | NULL | Géolocalisation GPS (`long` renommé `long_` pour éviter le mot réservé SQL) |

---

## Table LIEUX (`ODS_LIEUX`)

> **Évolution ONISR (à partir de 2023)** : `Num_Acc` n'est plus unique dans `lieux.csv` (~28,8 % des accidents 2023–2025 décrivent plusieurs voies impliquées à une intersection). La table ODS utilise donc une clé technique `id_lieu INT IDENTITY(1,1)` et l'entrepôt `BAAC_DWH` conserve l'exhaustivité des lignes dans `BRIDGE_ACCIDENT_LIEU`.

| Nom du champ | Désignation | Type SQL Server | Contrainte | Valeurs / Remarques (2021–2025) |
|---|---|---|---|---|
| **id_lieu** | Identifiant technique de la ligne lieu (ODS) | `INT IDENTITY` | PK, NOT NULL | Permet de conserver le lien `1:n` depuis 2023 |
| **Num_Acc** | Identifiant de l'accident | `NVARCHAR(20)` | FK → CARACTERISTIQUES, NOT NULL | Unique jusqu'en 2022, multiple (`1:n`) depuis 2023 |
| catr | Catégorie de route | `INT` | NULL | -1=NR, 1=Autoroute, 2=Nationale, 3=Départementale, 4=Communale, 5=Hors réseau, 6=Parking, 7=Métropole urbaine, 9=Autre |
| voie | Numéro / libellé de la route | `NVARCHAR(500)` | NULL | Chaîne alphanumérique parfois longue en 2021–2025 |
| v1 | Indice numérique du numéro de route | `NVARCHAR(20)` | NULL | ex. `0`, `1`, `2` |
| v2 | Lettre indice alphanumérique de la route | `NVARCHAR(20)` | NULL | ex. `A`, `B`, `bis` |
| circ | Régime de circulation | `INT` | NULL | -1=NR, 1=Sens unique, 2=Bidirectionnelle, 3=Chaussées séparées, 4=Voies d'affectation variable |
| nbv | Nombre total de voies de circulation | `INT` | NULL | Valeur entière (`#ERREUR` ou vide converti en `NULL` puis `-1` en DWH) |
| vosp | Existence voie réservée | `INT` | NULL | -1=NR, 0=Sans objet, 1=Piste cyclable, 2=Bande cyclable, 3=Voie réservée |
| prof | Profil en long de la route | `INT` | NULL | -1=NR, 1=Plat, 2=Pente, 3=Sommet de côte, 4=Bas de côte |
| pr | Numéro du PR de rattachement | `NVARCHAR(20)` | NULL | Contient des valeurs non numériques (ex. `(1)`) dans les CSV récents |
| pr1 | Distance en mètres au PR | `NVARCHAR(20)` | NULL | Contient également des valeurs textuelles comme `(1)` |
| plan_ (`plan` en CSV) | Tracé en plan | `INT` | NULL | -1=NR, 1=Rectiligne, 2=Courbe gauche, 3=Courbe droite, 4=En S |
| lartpc | Largeur du terre-plein central (m) | `NVARCHAR(20)` | NULL | Rarement renseigné en 2021–2025 |
| larrout | Largeur de la chaussée (m) | `DECIMAL(10,2)` | NULL | En mètres, hors BAU et TPC |
| surf | État de la surface | `INT` | NULL | -1=NR, 1=Normale, 2=Mouillée, 3=Flaques, 4=Inondée, 5=Enneigée, 6=Boue, 7=Verglacée, 8=Corps gras/huile, 9=Autre |
| infra | Aménagement / Infrastructure | `INT` | NULL | -1=NR, 0=Aucun, 1=Tunnel, 2=Pont, 3=Bretelle, 4=Voie ferrée, 5=Carrefour, 6=Zone piétonne, 7=Péage, 8=Chantier, 9=Autre |
| situ | Situation de l'accident | `INT` | NULL | -1=NR, 0=Aucun, 1=Sur chaussée, 2=Sur BAU, 3=Sur accotement, 4=Sur trottoir, 5=Sur piste cyclable, 6=Autre voie, 8=Autres |
| vma | Vitesse maximale autorisée (km/h) | `INT` | NULL | En km/h (`-1` si non renseigné, distingué des zones `<= 30 km/h`) |

---

## Table VEHICULES (`ODS_VEHICULES`)

| Nom du champ | Désignation | Type SQL Server | Contrainte | Valeurs / Remarques (2021–2025) |
|---|---|---|---|---|
| **Num_Acc** | Identifiant de l'accident | `NVARCHAR(20)` | PK (partiel) / FK → CARACTERISTIQUES, NOT NULL | Lien vers l'accident |
| **id_vehicule** | Identifiant unique du véhicule | `NVARCHAR(50)` | PK (partiel), NOT NULL | Chaîne alphanumérique contenant des espaces insécables dans les CSV ONISR (ex. `201 764`) |
| num_veh | Identifiant alphanumérique du véhicule | `NVARCHAR(20)` | NULL | Code court (`A01`, `B01`, …) |
| senc | Sens de circulation | `INT` | NULL | -1=NR, 0=Inconnu, 1=PK/PR croissant, 2=PK/PR décroissant, 3=Sans repère |
| catv | Catégorie du véhicule | `INT` | NULL | -1/0=NR, 01=Vélo, 02/30=Cyclo/Scooter <50, 03=Voiturette, 07=VL, 10/13-17=VU/PL, 20=Engin spécial, 21=Tracteur, 31-32=Moto/Scooter 50-125, 33-34=Moto/Scooter >125, 35-36=Quad, 37-38=Bus/Car, 39-40=Train/Tram, 41-43=3RM, 50=EDPM moteur, 60=EDP sans moteur, 80=VAE, 99=Autre |
| obs | Obstacle fixe heurté | `INT` | NULL | -1=NR, 0=Sans objet, 1 à 17 (véhicule stationné, arbre, glissière, parapet, buse…) |
| obsm | Obstacle mobile heurté | `INT` | NULL | -1=NR, 0=Aucun, 1=Piéton, 2=Véhicule, 4=Véhicule sur rail, 5=Animal dom., 6=Animal sauvage, 9=Autre |
| choc | Point de choc initial | `INT` | NULL | -1=NR, 0=Aucun, 1=Avant, 2=Avant droit, 3=Avant gauche, 4=Arrière, 5=Arrière droit, 6=Arrière gauche, 7=Côté droit, 8=Côté gauche, 9=Chocs multiples (tonneaux) |
| manv | Manœuvre principale avant l'accident | `INT` | NULL | -1=NR, 0=Inconnue, 1 à 26 |
| motor | Type de motorisation | `INT` | NULL | -1=NR, 0=Inconnue, 1=Hydrocarbures, 2=Hybride électrique, 3=Électrique, 4=Hydrogène, 5=Humaine, 6=Autre |
| occutc | Nombre d'occupants dans le transport en commun | `INT` | NULL | Applicable aux véhicules TC uniquement |

---

## Table USAGERS (`ODS_USAGERS`)

| Nom du champ | Désignation | Type SQL Server | Contrainte | Valeurs / Remarques (2021–2025) |
|---|---|---|---|---|
| **Num_Acc** | Identifiant de l'accident | `NVARCHAR(20)` | PK (partiel) / FK → CARACTERISTIQUES, NOT NULL | Lien vers l'accident |
| **id_usager** | Identifiant unique de l'usager | `NVARCHAR(50)` | PK (partiel), NOT NULL | Chaîne contenant des espaces dans les CSV ONISR (ex. `267 638`) |
| id_vehicule | Identifiant du véhicule associé | `NVARCHAR(50)` | FK → VEHICULES, NULL | Les piétons (`catu = 3`) sont rattachés à l'`id_vehicule` du véhicule qui les a heurtés |
| num_veh | Identifiant alphanumérique du véhicule | `NVARCHAR(20)` | NULL | Code court (`A01`, `B01`, …) |
| place | Place occupée dans le véhicule | `INT` | NULL | `10` = Piéton ; `1` = Conducteur ; voir schéma ONISR |
| catu | Catégorie d'usager | `INT` | NULL | -1=NR, 1=Conducteur, 2=Passager, 3=Piéton |
| grav | Gravité des blessures | `INT` | NULL | -1=Non renseigné (usagers en fuite), 1=Indemne, 2=Tué, 3=Blessé hospitalisé, 4=Blessé léger |
| sexe | Sexe de l'usager | `INT` | NULL | -1=NR, 1=Masculin, 2=Féminin (`-1`/`NULL` pour usagers en fuite depuis 2021) |
| an_nais | Année de naissance de l'usager | `INT` | NULL | `NULL` / `-1` pour usagers en fuite ; sert à dériver `age_usager` en ODS |
| trajet | Motif du déplacement | `INT` | NULL | -1/0=NR, 1=Domicile-travail, 2=Domicile-école, 3=Courses/achats, 4=Professionnel, 5=Promenade/loisirs, 9=Autre |
| secu1 | Équipement de sécurité 1 | `INT` | NULL | -1=NR, 0=Aucun, 1=Ceinture, 2=Casque, 3=Dispositif enfant, 4=Gilet réfléchissant, 5=Airbag (2RM/3RM), 6=Gants, 7=Gants+Airbag, 8=Non déterminable, 9=Autre |
| secu2 | Équipement de sécurité 2 | `INT` | NULL | Mêmes valeurs que `secu1` |
| secu3 | Équipement de sécurité 3 | `INT` | NULL | Mêmes valeurs que `secu1` |
| locp | Localisation du piéton | `INT` | NULL | -1=NR, 0=Sans objet, 1 à 9 |
| actp | Action du piéton | `NVARCHAR(10)` | NULL | -1=NR, 0 à 9, `A`=Monte/descend, `B`=Inconnue |
| etatp | État du piéton (seul ou accompagné) | `INT` | NULL | -1=NR, 1=Seul, 2=Accompagné, 3=En groupe |

---

## Légende

| Symbole | Signification |
|---|---|
| **PK** | Clé primaire (Primary Key) |
| **FK** | Clé étrangère (Foreign Key) |
| **NOT NULL** | Valeur obligatoire |
| **NULL** | Valeur facultative / absente possible |
| **NR** | Non renseigné (code `-1` dans les fichiers ONISR et normalisé à `-1` dans le DWH) |
| **BAU / TPC / PR** | Bande d'Arrêt d'Urgence / Terre-Plein Central / Point de Repère |
| **EDP / EDPM / VAE** | Engin de Déplacement Personnel (Motorisé) / Vélo à Assistance Électrique |
| **VL / VU / PL** | Véhicule Léger / Véhicule Utilitaire / Poids Lourd |
