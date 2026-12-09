-- =====================================================================
--  06 — AUDIT QUALITÉ DES LOOKUPS (SENTINELLES -1), NOMENCLATURES & BI
-- =====================================================================
USE BAAC_DWH;
GO

-- 1. Audit des Lookups (taux de repli vers sentinelle tk_* = -1) dans FAIT_ACCIDENT
SELECT annee_source,
       COUNT(*) AS nb_accidents,
       CAST(100.0 * SUM(CASE WHEN tk_temps = -1        THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_temps_inconnu,
       CAST(100.0 * SUM(CASE WHEN tk_localisation = -1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_loc_inconnu,
       CAST(100.0 * SUM(CASE WHEN tk_conditions = -1   THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_cond_inconnu,
       CAST(100.0 * SUM(CASE WHEN tk_lieu_route = -1   THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_route_inconnu
FROM dbo.FAIT_ACCIDENT
GROUP BY annee_source
ORDER BY annee_source;

-- 2. Audit des Lookups (sentinelle tk_* = -1, et tk_gravite = 5) dans FAIT_VICTIME
SELECT annee_source,
       COUNT(*) AS nb_victimes,
       CAST(100.0 * SUM(CASE WHEN tk_temps = -1         THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_temps_inconnu,
       CAST(100.0 * SUM(CASE WHEN tk_localisation = -1  THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_loc_inconnu,
       CAST(100.0 * SUM(CASE WHEN tk_vehicule = -1      THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_veh_inconnu,
       CAST(100.0 * SUM(CASE WHEN tk_profil_usager = -1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_usag_inconnu,
       CAST(100.0 * SUM(CASE WHEN tk_gravite = 5        THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_grav_inconnu
FROM dbo.FAIT_VICTIME
GROUP BY annee_source
ORDER BY annee_source;

-- 3. Contrôle qualité spécifique sur les corrections critiques (VMA <= 0, CHOC, CATV, MOTOR)
SELECT N'VMA <= 0 mal classée en <=30 km/h (doit être 0)' AS controle,
       COUNT(*) AS nb_anomalies
FROM dbo.DIM_LIEU_ROUTE
WHERE tk_lieu_route > 0 AND (vma IS NULL OR vma <= 0) AND tranche_vitesse LIKE N'<= 30%'
UNION ALL
SELECT N'CATV=2 (Cyclo) classé à tort en Vélo (doit être 0)',
       COUNT(*)
FROM dbo.DIM_VEHICULE
WHERE catv_code = 2 AND catv_libelle LIKE N'%Vélo%'
UNION ALL
SELECT N'CATV=80 (VAE) non identifié (doit être 0)',
       COUNT(*)
FROM dbo.DIM_VEHICULE
WHERE catv_code = 80 AND catv_libelle NOT LIKE N'%VAE%'
UNION ALL
SELECT N'MOTOR=5 (Humaine) non décodé (doit être 0)',
       COUNT(*)
FROM dbo.DIM_VEHICULE
WHERE motor_code = 5 AND motor_libelle <> N'Humaine'
UNION ALL
SELECT N'CHOC=2 non décodé en Avant droit (doit être 0)',
       COUNT(*)
FROM dbo.DIM_VEHICULE
WHERE choc_code = 2 AND choc_libelle <> N'Avant droit'
UNION ALL
SELECT N'VMA aberrante (<10 ou >130) hors Non renseigné (doit être 0)',
       COUNT(*)
FROM dbo.DIM_LIEU_ROUTE
WHERE tk_lieu_route > 0 AND (vma < 10 OR vma > 130) AND vma <> -1 AND tranche_vitesse <> N'Non renseigné';

-- 4. Contrôle de propreté des colonnes d'affichage Power BI (hors sentinelles tk_* = -1)
SELECT 'DIM_TEMPS' AS dim_table,
       COUNT(*) AS nb_lignes,
       SUM(CASE WHEN date_complete IS NULL OR nom_mois IS NULL THEN 1 ELSE 0 END) AS nb_nulls_cles,
       CONVERT(VARCHAR(10), MIN(date_complete), 23) + ' -> ' + CONVERT(VARCHAR(10), MAX(date_complete), 23) AS info_controle
FROM dbo.DIM_TEMPS
WHERE tk_temps > 0
UNION ALL
SELECT 'DIM_LOCALISATION',
       COUNT(*),
       SUM(CASE WHEN nom_departement IS NULL OR LTRIM(RTRIM(nom_departement)) = '' THEN 1 ELSE 0 END),
       'dep distincts=' + CAST(COUNT(DISTINCT dep) AS VARCHAR(10))
       + ' | GPS à 0=' + CAST(SUM(CASE WHEN lat = 0 OR long_ = 0 THEN 1 ELSE 0 END) AS VARCHAR(10))
FROM dbo.DIM_LOCALISATION
WHERE tk_localisation > 0
UNION ALL
SELECT 'DIM_CONDITIONS', COUNT(*),
       SUM(CASE WHEN lum_libelle IS NULL OR atm_libelle IS NULL OR col_libelle IS NULL OR inter_libelle IS NULL THEN 1 ELSE 0 END),
       'OK si 0 null'
FROM dbo.DIM_CONDITIONS
WHERE tk_conditions > 0
UNION ALL
SELECT 'DIM_LIEU_ROUTE', COUNT(*),
       SUM(CASE WHEN catr_libelle IS NULL OR circ_libelle IS NULL OR surf_libelle IS NULL OR tranche_vitesse IS NULL THEN 1 ELSE 0 END),
       'OK si 0 null'
FROM dbo.DIM_LIEU_ROUTE
WHERE tk_lieu_route > 0
UNION ALL
SELECT 'DIM_VEHICULE', COUNT(*),
       SUM(CASE WHEN catv_libelle IS NULL OR choc_libelle IS NULL OR motor_libelle IS NULL THEN 1 ELSE 0 END),
       'OK si 0 null'
FROM dbo.DIM_VEHICULE
WHERE tk_vehicule > 0
UNION ALL
SELECT 'DIM_PROFIL_USAGER', COUNT(*),
       SUM(CASE WHEN catu_libelle IS NULL OR sexe_libelle IS NULL OR tranche_age IS NULL OR trajet_libelle IS NULL THEN 1 ELSE 0 END),
       'OK si 0 null'
FROM dbo.DIM_PROFIL_USAGER
WHERE tk_profil_usager > 0;
