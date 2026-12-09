-- =====================================================================
--  05 — RECETTE TRIPARTITE COMPLÈTE : STAGING / ODS / DWH (2021–2025+)
--  Vérifie 0 écart sur Accidents, Lieux (bridge), Véhicules, Victimes,
--  l'intégrité des 7 dimensions (et sentinelles -1), et les gravités.
-- =====================================================================

-- 1. Rapprochement tripartite STAGING / ODS / DWH par millésime
WITH stg_acc AS (SELECT annee_source, COUNT(*) AS nb FROM BAAC_STAGING.dbo.STG_CARACTERISTIQUES GROUP BY annee_source),
     ods_acc AS (SELECT annee_source, COUNT(*) AS nb FROM BAAC_ODS.dbo.ODS_CARACTERISTIQUES     GROUP BY annee_source),
     dwh_acc AS (SELECT annee_source, COUNT(*) AS nb, SUM(nb_vehicules_impliques) AS veh_dwh
                 FROM BAAC_DWH.dbo.FAIT_ACCIDENT GROUP BY annee_source),
     ods_lie AS (SELECT annee_source, COUNT(*) AS nb FROM BAAC_ODS.dbo.ODS_LIEUX                GROUP BY annee_source),
     dwh_lie AS (SELECT annee_source, COUNT(*) AS nb, SUM(CAST(est_voie_principale AS INT)) AS nb_principales
                 FROM BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU GROUP BY annee_source),
     ods_veh AS (SELECT annee_source, COUNT(*) AS nb FROM BAAC_ODS.dbo.ODS_VEHICULES            GROUP BY annee_source),
     stg_usa AS (SELECT annee_source, COUNT(*) AS nb FROM BAAC_STAGING.dbo.STG_USAGERS          GROUP BY annee_source),
     ods_usa AS (SELECT annee_source, COUNT(*) AS nb FROM BAAC_ODS.dbo.ODS_USAGERS              GROUP BY annee_source),
     dwh_vic AS (SELECT annee_source, COUNT(*) AS nb FROM BAAC_DWH.dbo.FAIT_VICTIME             GROUP BY annee_source)
SELECT
    s.annee_source,
    s.nb  AS acc_stg,   o.nb  AS acc_ods,   d.nb  AS acc_dwh,   (d.nb - o.nb)         AS ecart_acc,
    ol.nb AS lieux_ods, dl.nb AS lieux_dwh, (dl.nb - ol.nb)     AS ecart_lieux,
    dl.nb_principales   AS voies_principales,
    ov.nb AS veh_ods,   d.veh_dwh,          (d.veh_dwh - ov.nb) AS ecart_veh,
    su.nb AS usa_stg,   ou.nb AS usa_ods,   dv.nb AS vic_dwh,   (dv.nb - ou.nb)       AS ecart_vic
FROM stg_acc s
JOIN ods_acc o       ON o.annee_source  = s.annee_source
JOIN dwh_acc d       ON d.annee_source  = s.annee_source
JOIN ods_lie ol      ON ol.annee_source = s.annee_source
LEFT JOIN dwh_lie dl ON dl.annee_source = s.annee_source
JOIN ods_veh ov      ON ov.annee_source = s.annee_source
JOIN stg_usa su      ON su.annee_source = s.annee_source
JOIN ods_usa ou      ON ou.annee_source = s.annee_source
JOIN dwh_vic dv      ON dv.annee_source = s.annee_source
ORDER BY s.annee_source;

-- 2. Intégrité des 7 dimensions et présence des membres sentinelles (min_tk = -1)
SELECT 'DIM_TEMPS'         AS table_dwh, COUNT(*) AS nb_lignes, MIN(tk_temps)         AS min_tk, MAX(tk_temps)         AS max_tk FROM BAAC_DWH.dbo.DIM_TEMPS
UNION ALL SELECT 'DIM_LOCALISATION',     COUNT(*), MIN(tk_localisation),  MAX(tk_localisation)  FROM BAAC_DWH.dbo.DIM_LOCALISATION
UNION ALL SELECT 'DIM_CONDITIONS',       COUNT(*), MIN(tk_conditions),    MAX(tk_conditions)    FROM BAAC_DWH.dbo.DIM_CONDITIONS
UNION ALL SELECT 'DIM_LIEU_ROUTE',       COUNT(*), MIN(tk_lieu_route),    MAX(tk_lieu_route)    FROM BAAC_DWH.dbo.DIM_LIEU_ROUTE
UNION ALL SELECT 'DIM_VEHICULE',         COUNT(*), MIN(tk_vehicule),      MAX(tk_vehicule)      FROM BAAC_DWH.dbo.DIM_VEHICULE
UNION ALL SELECT 'DIM_PROFIL_USAGER',    COUNT(*), MIN(tk_profil_usager), MAX(tk_profil_usager) FROM BAAC_DWH.dbo.DIM_PROFIL_USAGER
UNION ALL SELECT 'DIM_GRAVITE',          COUNT(*), MIN(tk_gravite),       MAX(tk_gravite)       FROM BAAC_DWH.dbo.DIM_GRAVITE;

-- 3. Concordance des sommes de contrôle de gravité (ODS vs FAIT_ACCIDENT vs FAIT_VICTIME)
SELECT N'Tués' AS indicateur,
       (SELECT COUNT(*) FROM BAAC_ODS.dbo.ODS_USAGERS WHERE grav = 2)     AS ods_source,
       (SELECT SUM(nb_tues) FROM BAAC_DWH.dbo.FAIT_ACCIDENT)              AS fait_accident,
       (SELECT SUM(est_tue) FROM BAAC_DWH.dbo.FAIT_VICTIME)               AS fait_victime
UNION ALL
SELECT N'Blessés hospitalisés',
       (SELECT COUNT(*) FROM BAAC_ODS.dbo.ODS_USAGERS WHERE grav = 3),
       (SELECT SUM(nb_blesses_hospitalises) FROM BAAC_DWH.dbo.FAIT_ACCIDENT),
       (SELECT SUM(est_hospitalise) FROM BAAC_DWH.dbo.FAIT_VICTIME)
UNION ALL
SELECT N'Blessés légers',
       (SELECT COUNT(*) FROM BAAC_ODS.dbo.ODS_USAGERS WHERE grav = 4),
       (SELECT SUM(nb_blesses_legers) FROM BAAC_DWH.dbo.FAIT_ACCIDENT),
       (SELECT SUM(est_blesse_leger) FROM BAAC_DWH.dbo.FAIT_VICTIME)
UNION ALL
SELECT N'Indemnes',
       (SELECT COUNT(*) FROM BAAC_ODS.dbo.ODS_USAGERS WHERE grav = 1),
       (SELECT SUM(nb_indemnes) FROM BAAC_DWH.dbo.FAIT_ACCIDENT),
       (SELECT SUM(est_indemne) FROM BAAC_DWH.dbo.FAIT_VICTIME);

-- 4. Intégrité de jointure BRIDGE_ACCIDENT_LIEU <-> FAIT_ACCIDENT <-> FAIT_VICTIME via Num_Acc
SELECT
    (SELECT COUNT(*) FROM BAAC_DWH.dbo.FAIT_ACCIDENT) AS nb_fait_accident,
    (SELECT COUNT(DISTINCT Num_Acc) FROM BAAC_DWH.dbo.FAIT_VICTIME) AS nb_acc_distincts_victime,
    (SELECT COUNT(DISTINCT Num_Acc) FROM BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU) AS nb_acc_distincts_bridge,
    (SELECT CAST(ROUND(SUM(CAST(poids_lieu AS DECIMAL(18,6))), 0) AS INT) FROM BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU) AS somme_poids_bridge,
    (SELECT COUNT(*) FROM BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU b
      LEFT JOIN BAAC_DWH.dbo.FAIT_ACCIDENT f ON f.Num_Acc = b.Num_Acc
      WHERE f.Num_Acc IS NULL) AS bridge_orphelins;
