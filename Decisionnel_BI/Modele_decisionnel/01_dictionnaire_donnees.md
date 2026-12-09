# Dictionnaire de Données — Base BAAC
## Accidents corporels de la circulation routière (2005–2024)
> Source : ONISR — Observatoire national interministériel de la sécurité routière  
> Mise à jour : 21 octobre 2025

---

## Table CARACTERISTIQUES

| Nom du champ | Désignation | Type | Taille | Contrainte | Valeurs / Remarques |
|---|---|---|---|---|---|
| **Num_Acc** | Numéro d'identifiant de l'accident | VARCHAR | 20 | PK, NOT NULL | Identifiant unique de l'accident |
| jour | Jour de l'accident | TINYINT | 2 | NOT NULL | 1–31 |
| mois | Mois de l'accident | TINYINT | 2 | NOT NULL | 1–12 |
| an | Année de l'accident | SMALLINT | 4 | NOT NULL | ex : 2024 |
| hrmn | Heure et minutes de l'accident | VARCHAR | 4 | NOT NULL | Format HHMM |
| lum | Conditions d'éclairage (Lumière) | TINYINT | 1 | NOT NULL | 1=Plein jour, 2=Crépuscule/aube, 3=Nuit sans éclairage, 4=Nuit éclairage non allumé, 5=Nuit éclairage allumé |
| dep | Code département (INSEE) | VARCHAR | 3 | NOT NULL | ex : 75, 2A, 2B |
| com | Code commune (INSEE) | VARCHAR | 5 | NOT NULL | Dept + 3 chiffres |
| agg | Localisation (agglomération) | TINYINT | 1 | NOT NULL | 1=Hors agglomération, 2=En agglomération |
| int | Type d'intersection | TINYINT | 1 | NOT NULL | 1=Hors intersection, 2=En X, 3=En T, 4=En Y, 5=+4 branches, 6=Giratoire, 7=Place, 8=Passage à niveau, 9=Autre |
| atm | Conditions atmosphériques | TINYINT | 2 | NOT NULL | -1=NR, 1=Normale, 2=Pluie légère, 3=Pluie forte, 4=Neige/grêle, 5=Brouillard, 6=Vent fort, 7=Éblouissant, 8=Couvert, 9=Autre |
| col | Type de collision | TINYINT | 2 | NOT NULL | -1=NR, 1=Frontale(2veh), 2=Par l'arrière(2veh), 3=Par le côté(2veh), 4=En chaîne(3+), 5=Multiples(3+), 6=Autre, 7=Sans collision |
| adr | Adresse postale | VARCHAR | 255 | NULL | Renseigné en agglomération uniquement |
| lat | Latitude (WGS84) | DECIMAL | (10,7) | NULL | Géolocalisation GPS |
| long | Longitude (WGS84) | DECIMAL | (10,7) | NULL | Géolocalisation GPS |

---

## Table LIEUX

| Nom du champ | Désignation | Type | Taille | Contrainte | Valeurs / Remarques |
|---|---|---|---|---|---|
| **Num_Acc** | Identifiant de l'accident | VARCHAR | 20 | PK/FK → CARACTERISTIQUES, NOT NULL | Lien vers la table CARACTERISTIQUES |
| catr | Catégorie de route | TINYINT | 1 | NOT NULL | 1=Autoroute, 2=Nationale, 3=Départementale, 4=Communale, 5=Hors réseau, 6=Parking, 7=Métropole urbaine, 9=Autre |
| voie | Numéro de la route | VARCHAR | 10 | NULL | Numéro de route |
| V1 | Indice numérique du numéro de route | VARCHAR | 5 | NULL | ex : 2bis, 3ter |
| V2 | Lettre indice alphanumérique de la route | VARCHAR | 5 | NULL | Indice lettre |
| circ | Régime de circulation | TINYINT | 2 | NOT NULL | -1=NR, 1=Sens unique, 2=Bidirectionnel, 3=Chaussées séparées, 4=Voies d'affectation variable |
| nbv | Nombre total de voies de circulation | TINYINT | 2 | NULL | Valeur entière |
| vosp | Existence voie réservée | TINYINT | 2 | NOT NULL | -1=NR, 0=Sans objet, 1=Piste cyclable, 2=Bande cyclable, 3=Voie réservée |
| prof | Profil en long de la route | TINYINT | 2 | NOT NULL | -1=NR, 1=Plat, 2=Pente, 3=Sommet de côte, 4=Bas de côte |
| pr | Numéro du PR de rattachement | INT | 6 | NULL | -1 si non renseigné |
| pr1 | Distance en mètres au PR | INT | 6 | NULL | -1 si non renseigné |
| plan | Tracé en plan | TINYINT | 2 | NOT NULL | -1=NR, 1=Rectiligne, 2=Courbe gauche, 3=Courbe droite, 4=En S |
| lartpc | Largeur du terre-plein central (m) | DECIMAL | (5,2) | NULL | En mètres, NULL si absent |
| larrout | Largeur de la chaussée (m) | DECIMAL | (5,2) | NULL | En mètres, hors BAU et TPC |
| surf | État de la surface | TINYINT | 2 | NOT NULL | -1=NR, 1=Normale, 2=Mouillée, 3=Flaques, 4=Inondée, 5=Enneigée, 6=Boue, 7=Verglacée, 8=Corps gras, 9=Autre |
| infra | Aménagement / Infrastructure | TINYINT | 2 | NOT NULL | -1=NR, 0=Aucun, 1=Tunnel, 2=Pont, 3=Bretelle, 4=Voie ferrée, 5=Carrefour, 6=Zone piétonne, 7=Péage, 8=Chantier, 9=Autre |
| situ | Situation de l'accident | TINYINT | 2 | NOT NULL | -1=NR, 0=Aucun, 1=Sur chaussée, 2=Sur BAU, 3=Sur accotement, 4=Sur trottoir, 5=Sur piste cyclable, 6=Autre voie, 8=Autres |
| vma | Vitesse maximale autorisée (km/h) | SMALLINT | 3 | NULL | En km/h |

---

## Table VEHICULES

| Nom du champ | Désignation | Type | Taille | Contrainte | Valeurs / Remarques |
|---|---|---|---|---|---|
| **Num_Acc** | Identifiant de l'accident | VARCHAR | 20 | PK (partiel) / FK → CARACTERISTIQUES, NOT NULL | Lien vers la table CARACTERISTIQUES |
| **id_vehicule** | Identifiant unique du véhicule | INT | 10 | PK (partiel), NOT NULL | Numérique, unique par accident |
| Num_Veh | Identifiant alphanumérique du véhicule | VARCHAR | 5 | NOT NULL | Code alphanumérique (A, B, C…) |
| senc | Sens de circulation | TINYINT | 2 | NOT NULL | -1=NR, 0=Inconnu, 1=PK/PR croissant, 2=PK/PR décroissant, 3=Sans repère |
| catv | Catégorie du véhicule | TINYINT | 2 | NOT NULL | 00=Indéterminable, 01=Vélo, 02=Cyclo<50, 07=VL, 10=VU, 13=PL 3,5-7,5T, 14=PL>7,5T, 30=Scooter<50, 37=Bus, 40=Tramway, 50=EDP moteur, 60=EDP sans moteur, 80=VAE, 99=Autre |
| obs | Obstacle fixe heurté | TINYINT | 2 | NOT NULL | -1=NR, 0=Sans objet, 1=Véhicule stationné, 2=Arbre, 3=Glissière métal., 4=Glissière béton … 17=Buse |
| obsm | Obstacle mobile heurté | TINYINT | 2 | NOT NULL | -1=NR, 0=Aucun, 1=Piéton, 2=Véhicule, 4=Véhicule sur rail, 5=Animal dom., 6=Animal sauvage, 9=Autre |
| choc | Point de choc initial | TINYINT | 2 | NOT NULL | -1=NR, 0=Aucun, 1=Avant, 2=Avant droit, 3=Avant gauche, 4=Arrière, 5=Arrière droit, 6=Arrière gauche, 7=Côté droit, 8=Côté gauche, 9=Chocs multiples |
| manv | Manœuvre principale avant l'accident | TINYINT | 2 | NOT NULL | -1=NR, 0=Inconnue, 1 à 26 (voir liste complète dans le PDF) |
| motor | Type de motorisation | TINYINT | 2 | NOT NULL | -1=NR, 0=Inconnu, 1=Hydrocarbures, 2=Hybride, 3=Électrique, 4=Hydrogène, 5=Humaine, 6=Autre |
| occutc | Nombre d'occupants dans le transport en commun | SMALLINT | 4 | NULL | Applicable aux véhicules TC uniquement |

---

## Table USAGERS

| Nom du champ | Désignation | Type | Taille | Contrainte | Valeurs / Remarques |
|---|---|---|---|---|---|
| **Num_Acc** | Identifiant de l'accident | VARCHAR | 20 | PK (partiel) / FK → CARACTERISTIQUES, NOT NULL | Lien vers CARACTERISTIQUES |
| **id_usager** | Identifiant unique de l'usager | INT | 10 | PK (partiel), NOT NULL | Code numérique unique |
| id_vehicule | Identifiant unique du véhicule | INT | 10 | FK → VEHICULES, NOT NULL | Lien vers VEHICULES |
| num_Veh | Identifiant alphanumérique du véhicule | VARCHAR | 5 | NOT NULL | Code alphanumérique |
| place | Place occupée dans le véhicule | TINYINT | 2 | NULL | 10=Piéton (non applicable) ; voir illustration BAAC |
| catu | Catégorie d'usager | TINYINT | 1 | NOT NULL | 1=Conducteur, 2=Passager, 3=Piéton |
| grav | Gravité des blessures | TINYINT | 1 | NOT NULL | 1=Indemne, 2=Tué, 3=Blessé hospitalisé, 4=Blessé léger |
| sexe | Sexe de l'usager | TINYINT | 1 | NULL | 1=Masculin, 2=Féminin ; NULL pour usagers en fuite (depuis 2021) |
| An_nais | Année de naissance de l'usager | SMALLINT | 4 | NULL | NULL pour usagers en fuite (depuis 2021) |
| trajet | Motif du déplacement | TINYINT | 2 | NULL | -1/0=NR, 1=Domicile-travail, 2=Domicile-école, 3=Courses/achats, 4=Professionnel, 5=Promenade/loisirs, 9=Autre |
| secu1 | Équipement de sécurité 1 | TINYINT | 2 | NULL | -1=NR, 0=Aucun, 1=Ceinture, 2=Casque, 3=Dispositif enfant, 4=Gilet, 5=Airbag, 6=Gants, 7=Gants+Airbag, 8=Non déterminable, 9=Autre |
| secu2 | Équipement de sécurité 2 | TINYINT | 2 | NULL | Mêmes valeurs que secu1 |
| secu3 | Équipement de sécurité 3 | TINYINT | 2 | NULL | Mêmes valeurs que secu1 |
| locp | Localisation du piéton | TINYINT | 2 | NULL | -1=NR, 0=Sans objet, 1=+50m passage, 2=-50m passage, 3=Passage sans signal., 4=Passage avec signal., 5=Trottoir, 6=Accotement, 7=Refuge/BAU, 8=Contre-allée, 9=Inconnue |
| actp | Action du piéton | VARCHAR | 2 | NULL | -1=NR, 0=NR/sans objet, 1=Sens veh., 2=Sens inverse, 3=Traversant, 4=Masqué, 5=Jouant, 6=Avec animal, 9=Autre, A=Monte/descend, B=Inconnue |
| etatp | État du piéton (seul ou accompagné) | TINYINT | 2 | NULL | -1=NR, 1=Seul, 2=Accompagné, 3=En groupe |

---

## Légende

| Symbole | Signification |
|---|---|
| **PK** | Clé primaire (Primary Key) |
| **FK** | Clé étrangère (Foreign Key) |
| **NOT NULL** | Valeur obligatoire |
| **NULL** | Valeur facultative / non renseignée possible |
| **NR** | Non renseigné (code -1 dans les données) |
| **BAU** | Bande d'Arrêt d'Urgence |
| **TPC** | Terre-Plein Central |
| **PR** | Point de Repère (borne kilométrique) |
| **EDP** | Engin de Déplacement Personnel |
| **VAE** | Vélo à Assistance Électrique |
| **VL** | Véhicule Léger |
| **VU** | Véhicule Utilitaire |
| **PL** | Poids Lourd |
