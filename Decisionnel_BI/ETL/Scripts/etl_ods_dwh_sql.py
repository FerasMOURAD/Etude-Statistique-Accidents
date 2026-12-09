import os
import sys
import time
import pyodbc

# ── CONFIGURATION ─────────────────────────────────────────────────────────────
SERVEUR = os.getenv("BAAC_SQL_SERVER", r"LAPTOP-80C6VBPV\SQLEXPRESS")


def detecter_pilote_odbc():
    """Détecte automatiquement ODBC Driver 18/17 (ou utilise BAAC_ODBC_DRIVER)."""
    force = os.getenv("BAAC_ODBC_DRIVER")
    if force:
        return force
    installes = pyodbc.drivers()
    for candidat in ("ODBC Driver 18 for SQL Server", "ODBC Driver 17 for SQL Server"):
        if candidat in installes:
            return candidat
    return "ODBC Driver 17 for SQL Server"


ODBC_DRIVER = detecter_pilote_odbc()
CONN_STR = (
    f"DRIVER={{{ODBC_DRIVER}}};"
    f"SERVER={SERVEUR};"
    f"DATABASE=BAAC_DWH;"
    f"Trusted_Connection=yes;"
    f"TrustServerCertificate=yes;"
    f"Encrypt=yes;"
)


def assurer_structure_et_sentinelles(cur):
    """Garantit la présence de BRIDGE_ACCIDENT_LIEU et des membres sentinelles (tk_* = -1)."""
    cur.execute("""
        IF OBJECT_ID('BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU', 'U') IS NULL
        BEGIN
            CREATE TABLE BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU (
                tk_accident_lieu    INT IDENTITY(1,1) PRIMARY KEY,
                Num_Acc             NVARCHAR(20) NOT NULL,
                tk_lieu_route       INT          NOT NULL,
                rang_lieu           INT          NOT NULL,
                est_voie_principale BIT          NOT NULL DEFAULT 0,
                poids_lieu          DECIMAL(6,4) NOT NULL,
                annee_source        INT          NOT NULL,
                date_chargement     DATETIME     DEFAULT GETDATE(),
                CONSTRAINT FK_BRIDGE_FAIT_ACC
                    FOREIGN KEY (Num_Acc) REFERENCES BAAC_DWH.dbo.FAIT_ACCIDENT(Num_Acc),
                CONSTRAINT FK_BRIDGE_LIEU_ROUTE
                    FOREIGN KEY (tk_lieu_route) REFERENCES BAAC_DWH.dbo.DIM_LIEU_ROUTE(tk_lieu_route)
            );
            CREATE NONCLUSTERED INDEX IX_BRIDGE_LIEU_Annee
                ON BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU (annee_source, Num_Acc);
            CREATE NONCLUSTERED INDEX IX_BRIDGE_LIEU_NumAcc
                ON BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU (Num_Acc);
            CREATE NONCLUSTERED INDEX IX_BRIDGE_LIEU_Route
                ON BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU (tk_lieu_route);
        END
    """)

    cur.execute("""
        IF NOT EXISTS (SELECT 1 FROM BAAC_DWH.dbo.DIM_TEMPS WHERE tk_temps = -1)
        BEGIN
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_TEMPS ON;
            INSERT INTO BAAC_DWH.dbo.DIM_TEMPS (
                tk_temps, date_complete, jour, mois, annee, nom_mois, trimestre, semestre,
                heure, minute_acc, tranche_horaire, periode_journee
            )
            VALUES (-1, NULL, -1, -1, -1, N'Inconnu', -1, -1, -1, -1, N'Inconnue', N'Inconnue');
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_TEMPS OFF;
        END

        IF NOT EXISTS (SELECT 1 FROM BAAC_DWH.dbo.DIM_LOCALISATION WHERE tk_localisation = -1)
        BEGIN
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_LOCALISATION ON;
            INSERT INTO BAAC_DWH.dbo.DIM_LOCALISATION (
                tk_localisation, dep, nom_departement, code_commune, agg_code, agg_libelle, adr, lat, long_
            )
            VALUES (-1, N'N/A', N'Non renseigné', N'N/A', -999, N'Non renseigné', N'Non renseigné', NULL, NULL);
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_LOCALISATION OFF;
        END

        IF NOT EXISTS (SELECT 1 FROM BAAC_DWH.dbo.DIM_CONDITIONS WHERE tk_conditions = -1)
        BEGIN
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_CONDITIONS ON;
            INSERT INTO BAAC_DWH.dbo.DIM_CONDITIONS (
                tk_conditions, lum_code, lum_libelle, atm_code, atm_libelle,
                col_code, col_libelle, inter_code, inter_libelle
            )
            VALUES (-1, -999, N'Non renseigné', -999, N'Non renseigné', -999, N'Non renseigné', -999, N'Non renseigné');
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_CONDITIONS OFF;
        END

        IF NOT EXISTS (SELECT 1 FROM BAAC_DWH.dbo.DIM_LIEU_ROUTE WHERE tk_lieu_route = -1)
        BEGIN
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_LIEU_ROUTE ON;
            INSERT INTO BAAC_DWH.dbo.DIM_LIEU_ROUTE (
                tk_lieu_route, catr_code, catr_libelle, circ_code, circ_libelle, nbv,
                vosp_code, prof_code, plan_code, surf_code, surf_libelle,
                infra_code, situ_code, vma, tranche_vitesse
            )
            VALUES (
                -1, -999, N'Non renseigné', -999, N'Non renseigné', -999,
                -999, -999, -999, -999, N'Non renseigné',
                -999, -999, -999, N'Non renseigné'
            );
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_LIEU_ROUTE OFF;
        END

        IF NOT EXISTS (SELECT 1 FROM BAAC_DWH.dbo.DIM_VEHICULE WHERE tk_vehicule = -1)
        BEGIN
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_VEHICULE ON;
            INSERT INTO BAAC_DWH.dbo.DIM_VEHICULE (
                tk_vehicule, catv_code, catv_libelle, senc_code, obs_code, obsm_code,
                choc_code, choc_libelle, manv_code, motor_code, motor_libelle
            )
            VALUES (
                -1, -999, N'Non renseigné', -999, -999, -999,
                -999, N'Non renseigné', -999, -999, N'Non renseigné'
            );
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_VEHICULE OFF;
        END

        IF NOT EXISTS (SELECT 1 FROM BAAC_DWH.dbo.DIM_PROFIL_USAGER WHERE tk_profil_usager = -1)
        BEGIN
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_PROFIL_USAGER ON;
            INSERT INTO BAAC_DWH.dbo.DIM_PROFIL_USAGER (
                tk_profil_usager, catu_code, catu_libelle, sexe_code, sexe_libelle,
                an_nais, age_usager, tranche_age, trajet_code, trajet_libelle,
                secu1, secu2, secu3
            )
            VALUES (
                -1, -999, N'Non renseigné', -999, N'Non renseigné',
                -999, -999, N'Inconnu', -999, N'Non renseigné',
                -999, -999, -999
            );
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_PROFIL_USAGER OFF;
        END

        IF NOT EXISTS (SELECT 1 FROM BAAC_DWH.dbo.DIM_GRAVITE WHERE tk_gravite = 5)
        BEGIN
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_GRAVITE ON;
            INSERT INTO BAAC_DWH.dbo.DIM_GRAVITE (tk_gravite, grav_code, grav_libelle, ordre_gravite)
            VALUES (5, -1, N'Non renseigné', 0);
            SET IDENTITY_INSERT BAAC_DWH.dbo.DIM_GRAVITE OFF;
        END
    """)


def charger_ods(cur, annee: int):
    """Recharge BAAC_ODS de manière incrémentale pour un millésime donné."""
    print(f"  [ODS] Purge + chargement incrémental de BAAC_ODS pour {annee}...")

    # 1. ODS_CARACTERISTIQUES
    cur.execute("DELETE FROM BAAC_ODS.dbo.ODS_CARACTERISTIQUES WHERE annee_source = ?", annee)
    cur.execute("""
        INSERT INTO BAAC_ODS.dbo.ODS_CARACTERISTIQUES (
            Num_Acc, jour, mois, an, hrmn, heure, minute_acc, lum,
            dep, com, agg, inter, atm, col, adr, lat, long_, annee_source
        )
        SELECT
            TRIM(REPLACE(Num_Acc, NCHAR(160), N' ')),
            TRY_CAST(TRIM(jour) AS INT),
            TRY_CAST(TRIM(mois) AS INT),
            TRY_CAST(TRIM(an) AS INT),
            TRIM(hrmn),
            CASE
                WHEN CHARINDEX(':', TRIM(hrmn)) > 1
                    THEN TRY_CAST(LEFT(TRIM(hrmn), CHARINDEX(':', TRIM(hrmn)) - 1) AS INT)
                ELSE TRY_CAST(SUBSTRING(TRIM(hrmn), 1, 2) AS INT)
            END,
            CASE
                WHEN CHARINDEX(':', TRIM(hrmn)) > 0
                    THEN TRY_CAST(SUBSTRING(TRIM(hrmn), CHARINDEX(':', TRIM(hrmn)) + 1, 2) AS INT)
                ELSE TRY_CAST(SUBSTRING(TRIM(hrmn), 3, 2) AS INT)
            END,
            TRY_CAST(TRIM(lum) AS INT),
            TRIM(REPLACE(dep, NCHAR(160), N' ')),
            TRIM(REPLACE(com, NCHAR(160), N' ')),
            TRY_CAST(TRIM(agg) AS INT),
            TRY_CAST(TRIM(inter) AS INT),
            TRY_CAST(TRIM(atm) AS INT),
            TRY_CAST(TRIM(col) AS INT),
            TRIM(REPLACE(adr, NCHAR(160), N' ')),
            TRY_CAST(TRIM(REPLACE(lat, ',', '.')) AS DECIMAL(11,8)),
            TRY_CAST(TRIM(REPLACE(long_, ',', '.')) AS DECIMAL(11,8)),
            annee_source
        FROM BAAC_STAGING.dbo.STG_CARACTERISTIQUES
        WHERE annee_source = ?
    """, annee)
    n_caract = cur.rowcount

    # 2. ODS_LIEUX
    cur.execute("DELETE FROM BAAC_ODS.dbo.ODS_LIEUX WHERE annee_source = ?", annee)
    cur.execute("""
        INSERT INTO BAAC_ODS.dbo.ODS_LIEUX (
            Num_Acc, catr, voie, v1, v2, circ, nbv, vosp, prof, pr, pr1,
            plan_, lartpc, larrout, surf, infra, situ, vma, annee_source
        )
        SELECT
            TRIM(REPLACE(Num_Acc, NCHAR(160), N' ')),
            TRY_CAST(TRIM(catr) AS INT),
            TRIM(REPLACE(voie, NCHAR(160), N' ')), v1, v2,
            TRY_CAST(TRIM(circ) AS INT),
            TRY_CAST(TRIM(nbv) AS INT),
            TRY_CAST(TRIM(vosp) AS INT),
            TRY_CAST(TRIM(prof) AS INT),
            pr, pr1,
            TRY_CAST(TRIM(plan_) AS INT),
            TRY_CAST(TRIM(REPLACE(lartpc, ',', '.')) AS DECIMAL(8,2)),
            TRY_CAST(TRIM(REPLACE(larrout, ',', '.')) AS DECIMAL(8,2)),
            TRY_CAST(TRIM(surf) AS INT),
            TRY_CAST(TRIM(infra) AS INT),
            TRY_CAST(TRIM(situ) AS INT),
            TRY_CAST(TRIM(vma) AS INT),
            annee_source
        FROM BAAC_STAGING.dbo.STG_LIEUX
        WHERE annee_source = ?
    """, annee)
    n_lieux = cur.rowcount

    # 3. ODS_VEHICULES
    cur.execute("DELETE FROM BAAC_ODS.dbo.ODS_VEHICULES WHERE annee_source = ?", annee)
    cur.execute("""
        INSERT INTO BAAC_ODS.dbo.ODS_VEHICULES (
            Num_Acc, id_vehicule, num_veh, senc, catv, obs, obsm,
            choc, manv, motor, occutc, annee_source
        )
        SELECT
            TRIM(REPLACE(Num_Acc, NCHAR(160), N' ')),
            TRIM(REPLACE(id_vehicule, NCHAR(160), N' ')),
            TRIM(num_veh),
            TRY_CAST(TRIM(senc) AS INT),
            TRY_CAST(TRIM(catv) AS INT),
            TRY_CAST(TRIM(obs) AS INT),
            TRY_CAST(TRIM(obsm) AS INT),
            TRY_CAST(TRIM(choc) AS INT),
            TRY_CAST(TRIM(manv) AS INT),
            TRY_CAST(TRIM(motor) AS INT),
            TRY_CAST(TRIM(occutc) AS INT),
            annee_source
        FROM BAAC_STAGING.dbo.STG_VEHICULES
        WHERE annee_source = ?
    """, annee)
    n_veh = cur.rowcount

    # 4. ODS_USAGERS
    cur.execute("DELETE FROM BAAC_ODS.dbo.ODS_USAGERS WHERE annee_source = ?", annee)
    cur.execute("""
        INSERT INTO BAAC_ODS.dbo.ODS_USAGERS (
            Num_Acc, id_usager, id_vehicule, num_veh, place, catu, grav, sexe,
            an_nais, age_usager, trajet, secu1, secu2, secu3, locp, actp, etatp, annee_source
        )
        SELECT
            TRIM(REPLACE(Num_Acc, NCHAR(160), N' ')),
            TRIM(REPLACE(id_usager, NCHAR(160), N' ')),
            TRIM(REPLACE(id_vehicule, NCHAR(160), N' ')),
            TRIM(num_veh),
            TRY_CAST(TRIM(place) AS INT),
            TRY_CAST(TRIM(catu) AS INT),
            TRY_CAST(TRIM(grav) AS INT),
            TRY_CAST(TRIM(sexe) AS INT),
            TRY_CAST(TRIM(an_nais) AS INT),
            CASE
                WHEN TRY_CAST(TRIM(an_nais) AS INT) IS NULL
                  OR TRY_CAST(TRIM(an_nais) AS INT) < 1900
                  OR TRY_CAST(TRIM(an_nais) AS INT) > annee_source THEN -1
                ELSE annee_source - TRY_CAST(TRIM(an_nais) AS INT)
            END,
            TRY_CAST(TRIM(trajet) AS INT),
            TRY_CAST(TRIM(secu1) AS INT),
            TRY_CAST(TRIM(secu2) AS INT),
            TRY_CAST(TRIM(secu3) AS INT),
            TRY_CAST(TRIM(locp) AS INT),
            actp,
            TRY_CAST(TRIM(etatp) AS INT),
            annee_source
        FROM BAAC_STAGING.dbo.STG_USAGERS
        WHERE annee_source = ?
    """, annee)
    n_usa = cur.rowcount

    print(
        f"  [OK ODS] Caract={n_caract:,} | Lieux={n_lieux:,} | Veh={n_veh:,} | Usagers={n_usa:,}"
        .replace(",", " ")
    )


def charger_dwh(cur, annee: int):
    """Met à jour les 6 dimensions en différentiel puis recharge les faits et BRIDGE_ACCIDENT_LIEU."""
    print(f"  [DWH] Purge sélective des faits/bridge + mise à jour différentielle pour {annee}...")

    assurer_structure_et_sentinelles(cur)

    # 1. Purge des faits et de la table pont uniquement (clés IDENTITY des dimensions intactes)
    cur.execute("DELETE FROM BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU WHERE annee_source = ?", annee)
    cur.execute("DELETE FROM BAAC_DWH.dbo.FAIT_VICTIME         WHERE annee_source = ?", annee)
    cur.execute("DELETE FROM BAAC_DWH.dbo.FAIT_ACCIDENT        WHERE annee_source = ?", annee)

    # 2. Enrichissement différentiel des 6 dimensions variables (nomenclatures ONISR exactes)
    cur.execute("""
        WITH Candidats AS (
            SELECT DISTINCT
                TRY_CONVERT(DATE, CONCAT(an, '-', RIGHT('0' + CAST(mois AS VARCHAR(2)), 2), '-', RIGHT('0' + CAST(jour AS VARCHAR(2)), 2))) AS date_complete,
                jour, mois, an AS annee,
                CAST(CASE mois
                    WHEN 1 THEN N'Janvier' WHEN 2 THEN N'Février' WHEN 3 THEN N'Mars'
                    WHEN 4 THEN N'Avril' WHEN 5 THEN N'Mai' WHEN 6 THEN N'Juin'
                    WHEN 7 THEN N'Juillet' WHEN 8 THEN N'Août' WHEN 9 THEN N'Septembre'
                    WHEN 10 THEN N'Octobre' WHEN 11 THEN N'Novembre' WHEN 12 THEN N'Décembre'
                    ELSE N'Inconnu' END AS NVARCHAR(20)) AS nom_mois,
                CASE WHEN mois BETWEEN 1 AND 3 THEN 1 WHEN mois BETWEEN 4 AND 6 THEN 2
                     WHEN mois BETWEEN 7 AND 9 THEN 3 WHEN mois BETWEEN 10 AND 12 THEN 4 ELSE -1 END AS trimestre,
                CASE WHEN mois BETWEEN 1 AND 6 THEN 1 WHEN mois BETWEEN 7 AND 12 THEN 2 ELSE -1 END AS semestre,
                ISNULL(heure, -1) AS heure,
                ISNULL(minute_acc, -1) AS minute_acc,
                CAST(CASE
                    WHEN heure BETWEEN 0 AND 5 THEN N'00h-06h (Nuit)'
                    WHEN heure BETWEEN 6 AND 11 THEN N'06h-12h (Matin)'
                    WHEN heure BETWEEN 12 AND 17 THEN N'12h-18h (Après-midi)'
                    WHEN heure BETWEEN 18 AND 23 THEN N'18h-24h (Soirée)'
                    ELSE N'Inconnue' END AS NVARCHAR(30)) AS tranche_horaire,
                CAST(CASE
                    WHEN heure BETWEEN 7 AND 20 THEN N'Jour'
                    WHEN heure BETWEEN 0 AND 23 THEN N'Nuit'
                    ELSE N'Inconnue' END AS NVARCHAR(20)) AS periode_journee
            FROM BAAC_ODS.dbo.ODS_CARACTERISTIQUES
            WHERE jour IS NOT NULL AND mois IS NOT NULL AND an IS NOT NULL AND annee_source = ?
        )
        INSERT INTO BAAC_DWH.dbo.DIM_TEMPS (
            date_complete, jour, mois, annee, nom_mois, trimestre, semestre,
            heure, minute_acc, tranche_horaire, periode_journee
        )
        SELECT date_complete, jour, mois, annee, nom_mois, trimestre, semestre,
               heure, minute_acc, tranche_horaire, periode_journee
        FROM Candidats src
        WHERE NOT EXISTS (
            SELECT 1 FROM BAAC_DWH.dbo.DIM_TEMPS d
            WHERE d.tk_temps > 0
              AND d.annee = src.annee AND d.mois = src.mois AND d.jour = src.jour
              AND d.heure = src.heure AND d.minute_acc = src.minute_acc
        )
    """, annee)
    d_temps = cur.rowcount

    cur.execute("""
        WITH Candidats AS (
            SELECT DISTINCT
                ISNULL(dep, N'') AS dep,
                ISNULL(dep, N'') AS nom_departement,
                ISNULL(com, N'') AS code_commune,
                ISNULL(agg, -1)  AS agg_code,
                CAST(CASE agg WHEN 1 THEN N'Hors agglomération' WHEN 2 THEN N'En agglomération'
                              ELSE N'Non renseigné' END AS NVARCHAR(50)) AS agg_libelle,
                ISNULL(adr, N'') AS adr,
                lat, long_
            FROM BAAC_ODS.dbo.ODS_CARACTERISTIQUES
            WHERE annee_source = ?
        )
        INSERT INTO BAAC_DWH.dbo.DIM_LOCALISATION (
            dep, nom_departement, code_commune, agg_code, agg_libelle, adr, lat, long_
        )
        SELECT dep, nom_departement, code_commune, agg_code, agg_libelle, adr, lat, long_
        FROM Candidats src
        WHERE NOT EXISTS (
            SELECT 1 FROM BAAC_DWH.dbo.DIM_LOCALISATION d
            WHERE d.tk_localisation > 0
              AND ISNULL(d.dep, N'') = src.dep
              AND ISNULL(d.code_commune, N'') = src.code_commune
              AND ISNULL(d.agg_code, -1) = src.agg_code
              AND ISNULL(d.adr, N'') = src.adr
              AND ISNULL(d.lat, -999) = ISNULL(src.lat, -999)
              AND ISNULL(d.long_, -999) = ISNULL(src.long_, -999)
        )
    """, annee)
    d_loc = cur.rowcount

    cur.execute("""
        WITH Candidats AS (
            SELECT DISTINCT
                ISNULL(lum, -1) AS lum_code,
                CAST(CASE lum WHEN 1 THEN N'Plein jour' WHEN 2 THEN N'Crépuscule ou aube'
                              WHEN 3 THEN N'Nuit sans éclairage' WHEN 4 THEN N'Nuit avec éclairage éteint'
                              WHEN 5 THEN N'Nuit avec éclairage allumé' ELSE N'Non renseigné' END AS NVARCHAR(50)) AS lum_libelle,
                ISNULL(atm, -1) AS atm_code,
                CAST(CASE atm WHEN 1 THEN N'Normale' WHEN 2 THEN N'Pluie légère' WHEN 3 THEN N'Pluie forte'
                              WHEN 4 THEN N'Neige - grêle' WHEN 5 THEN N'Brouillard - fumée'
                              WHEN 6 THEN N'Vent fort - tempête' WHEN 7 THEN N'Temps éblouissant'
                              WHEN 8 THEN N'Temps couvert' WHEN 9 THEN N'Autre'
                              ELSE N'Non renseigné' END AS NVARCHAR(50)) AS atm_libelle,
                ISNULL(col, -1) AS col_code,
                CAST(CASE col WHEN 1 THEN N'Deux véhicules - frontale' WHEN 2 THEN N'Deux véhicules - arrière'
                              WHEN 3 THEN N'Deux véhicules - côté' WHEN 4 THEN N'Trois véhicules et plus - en chaîne'
                              WHEN 5 THEN N'Trois véhicules et plus - collisions multiples'
                              WHEN 6 THEN N'Autre collision' WHEN 7 THEN N'Sans collision'
                              ELSE N'Non renseigné' END AS NVARCHAR(100)) AS col_libelle,
                ISNULL(inter, -1) AS inter_code,
                CAST(CASE inter WHEN 1 THEN N'Hors intersection' WHEN 2 THEN N'Intersection en X'
                                WHEN 3 THEN N'Intersection en T' WHEN 4 THEN N'Intersection en Y'
                                WHEN 5 THEN N'Intersection à plus de 4 branches'
                                WHEN 6 THEN N'Giratoire' WHEN 7 THEN N'Place'
                                WHEN 8 THEN N'Passage à niveau' WHEN 9 THEN N'Autre intersection'
                                ELSE N'Non renseigné' END AS NVARCHAR(50)) AS inter_libelle
            FROM BAAC_ODS.dbo.ODS_CARACTERISTIQUES
            WHERE annee_source = ?
        )
        INSERT INTO BAAC_DWH.dbo.DIM_CONDITIONS (
            lum_code, lum_libelle, atm_code, atm_libelle, col_code, col_libelle, inter_code, inter_libelle
        )
        SELECT lum_code, lum_libelle, atm_code, atm_libelle, col_code, col_libelle, inter_code, inter_libelle
        FROM Candidats src
        WHERE NOT EXISTS (
            SELECT 1 FROM BAAC_DWH.dbo.DIM_CONDITIONS d
            WHERE d.tk_conditions > 0
              AND ISNULL(d.lum_code, -1) = src.lum_code
              AND ISNULL(d.atm_code, -1) = src.atm_code
              AND ISNULL(d.col_code, -1) = src.col_code
              AND ISNULL(d.inter_code, -1) = src.inter_code
        )
    """, annee)
    d_cond = cur.rowcount

    cur.execute("""
        WITH Candidats AS (
            SELECT DISTINCT
                ISNULL(catr, -1) AS catr_code,
                CAST(CASE catr WHEN 1 THEN N'Autoroute' WHEN 2 THEN N'Route nationale'
                               WHEN 3 THEN N'Route départementale' WHEN 4 THEN N'Voie communale'
                               WHEN 5 THEN N'Hors réseau public' WHEN 6 THEN N'Parc de stationnement'
                               WHEN 7 THEN N'Routes de métropole urbaine' WHEN 9 THEN N'Autre'
                               ELSE N'Non renseigné' END AS NVARCHAR(50)) AS catr_libelle,
                ISNULL(circ, -1) AS circ_code,
                CAST(CASE circ WHEN 1 THEN N'À sens unique' WHEN 2 THEN N'Bidirectionnelle'
                               WHEN 3 THEN N'À chaussées séparées' WHEN 4 THEN N'Voies d''affectation variable'
                               ELSE N'Non renseigné' END AS NVARCHAR(50)) AS circ_libelle,
                ISNULL(nbv, -1) AS nbv,
                ISNULL(vosp, -1) AS vosp_code,
                ISNULL(prof, -1) AS prof_code,
                ISNULL(plan_, -1) AS plan_code,
                ISNULL(surf, -1) AS surf_code,
                CAST(CASE surf WHEN 1 THEN N'Normale' WHEN 2 THEN N'Mouillée' WHEN 3 THEN N'Flaques'
                               WHEN 4 THEN N'Inondée' WHEN 5 THEN N'Enneigée' WHEN 6 THEN N'Boue'
                               WHEN 7 THEN N'Verglacée' WHEN 8 THEN N'Corps gras - huile'
                               WHEN 9 THEN N'Autre' ELSE N'Non renseigné' END AS NVARCHAR(50)) AS surf_libelle,
                ISNULL(infra, -1) AS infra_code,
                ISNULL(situ, -1) AS situ_code,
                ISNULL(vma, -1) AS vma,
                CAST(CASE WHEN vma IS NULL OR vma < 10 OR vma > 130 THEN N'Non renseigné'
                          WHEN vma <= 30  THEN N'<= 30 km/h (Zone apaisée)'
                          WHEN vma <= 50  THEN N'50 km/h (Ville)'
                          WHEN vma <= 80  THEN N'60-80 km/h (Secondaire)'
                          WHEN vma <= 110 THEN N'90-110 km/h (Voie rapide)'
                          WHEN vma <= 130 THEN N'120-130 km/h (Autoroute)'
                          ELSE N'Non renseigné' END AS NVARCHAR(30)) AS tranche_vitesse
            FROM BAAC_ODS.dbo.ODS_LIEUX
            WHERE annee_source = ?
        )
        INSERT INTO BAAC_DWH.dbo.DIM_LIEU_ROUTE (
            catr_code, catr_libelle, circ_code, circ_libelle, nbv, vosp_code, prof_code,
            plan_code, surf_code, surf_libelle, infra_code, situ_code, vma, tranche_vitesse
        )
        SELECT catr_code, catr_libelle, circ_code, circ_libelle, nbv, vosp_code, prof_code,
               plan_code, surf_code, surf_libelle, infra_code, situ_code, vma, tranche_vitesse
        FROM Candidats src
        WHERE NOT EXISTS (
            SELECT 1 FROM BAAC_DWH.dbo.DIM_LIEU_ROUTE d
            WHERE d.tk_lieu_route > 0
              AND ISNULL(d.catr_code, -1) = src.catr_code
              AND ISNULL(d.circ_code, -1) = src.circ_code
              AND ISNULL(d.nbv, -1) = src.nbv
              AND ISNULL(d.vosp_code, -1) = src.vosp_code
              AND ISNULL(d.prof_code, -1) = src.prof_code
              AND ISNULL(d.plan_code, -1) = src.plan_code
              AND ISNULL(d.surf_code, -1) = src.surf_code
              AND ISNULL(d.infra_code, -1) = src.infra_code
              AND ISNULL(d.situ_code, -1) = src.situ_code
              AND ISNULL(d.vma, -1) = src.vma
        )
    """, annee)
    d_route = cur.rowcount

    cur.execute("""
        WITH Candidats AS (
            SELECT DISTINCT
                ISNULL(catv, -1) AS catv_code,
                CAST(CASE WHEN catv = 7                   THEN N'Voiture particulière'
                          WHEN catv = 1                   THEN N'Vélo'
                          WHEN catv = 80                  THEN N'VAE (Vélo électrique)'
                          WHEN catv = 50                  THEN N'EDPM à moteur (Trottinette)'
                          WHEN catv = 60                  THEN N'EDP sans moteur'
                          WHEN catv IN (2, 30)            THEN N'Cyclomoteur / Scooter <50 cm³'
                          WHEN catv IN (31, 32)           THEN N'Moto / Scooter 50-125 cm³'
                          WHEN catv IN (33, 34)           THEN N'Moto / Scooter >125 cm³'
                          WHEN catv IN (41, 42, 43)       THEN N'3 roues motorisé'
                          WHEN catv IN (35, 36)           THEN N'Quad'
                          WHEN catv = 3                   THEN N'Voiturette'
                          WHEN catv IN (10, 13, 14, 15, 16, 17) THEN N'Véhicule utilitaire / Poids lourd'
                          WHEN catv IN (37, 38)           THEN N'Autobus / Autocar'
                          WHEN catv IN (39, 40)           THEN N'Train / Tramway'
                          WHEN catv = 21                  THEN N'Tracteur agricole'
                          WHEN catv = 20                  THEN N'Engin spécial'
                          WHEN catv IN (-1, 0) OR catv IS NULL THEN N'Non renseigné'
                          ELSE N'Autre véhicule' END AS NVARCHAR(100)) AS catv_libelle,
                ISNULL(senc, -1) AS senc_code,
                ISNULL(obs, -1)  AS obs_code,
                ISNULL(obsm, -1) AS obsm_code,
                ISNULL(choc, -1) AS choc_code,
                CAST(CASE choc WHEN 0 THEN N'Aucun'
                               WHEN 1 THEN N'Avant'
                               WHEN 2 THEN N'Avant droit'
                               WHEN 3 THEN N'Avant gauche'
                               WHEN 4 THEN N'Arrière'
                               WHEN 5 THEN N'Arrière droit'
                               WHEN 6 THEN N'Arrière gauche'
                               WHEN 7 THEN N'Côté droit'
                               WHEN 8 THEN N'Côté gauche'
                               WHEN 9 THEN N'Chocs multiples (tonneaux)'
                               ELSE N'Non renseigné' END AS NVARCHAR(50)) AS choc_libelle,
                ISNULL(manv, -1)  AS manv_code,
                ISNULL(motor, -1) AS motor_code,
                CAST(CASE motor WHEN 0 THEN N'Inconnue'
                                WHEN 1 THEN N'Hydrocarbures'
                                WHEN 2 THEN N'Hybride électrique'
                                WHEN 3 THEN N'Électrique'
                                WHEN 4 THEN N'Hydrogène'
                                WHEN 5 THEN N'Humaine'
                                WHEN 6 THEN N'Autre'
                                ELSE N'Non renseigné' END AS NVARCHAR(50)) AS motor_libelle
            FROM BAAC_ODS.dbo.ODS_VEHICULES
            WHERE annee_source = ?
        )
        INSERT INTO BAAC_DWH.dbo.DIM_VEHICULE (
            catv_code, catv_libelle, senc_code, obs_code, obsm_code,
            choc_code, choc_libelle, manv_code, motor_code, motor_libelle
        )
        SELECT catv_code, catv_libelle, senc_code, obs_code, obsm_code,
               choc_code, choc_libelle, manv_code, motor_code, motor_libelle
        FROM Candidats src
        WHERE NOT EXISTS (
            SELECT 1 FROM BAAC_DWH.dbo.DIM_VEHICULE d
            WHERE d.tk_vehicule > 0
              AND ISNULL(d.catv_code, -1) = src.catv_code
              AND ISNULL(d.senc_code, -1) = src.senc_code
              AND ISNULL(d.obs_code, -1) = src.obs_code
              AND ISNULL(d.obsm_code, -1) = src.obsm_code
              AND ISNULL(d.choc_code, -1) = src.choc_code
              AND ISNULL(d.manv_code, -1) = src.manv_code
              AND ISNULL(d.motor_code, -1) = src.motor_code
        )
    """, annee)
    d_veh = cur.rowcount

    cur.execute("""
        WITH Candidats AS (
            SELECT DISTINCT
                ISNULL(catu, -1) AS catu_code,
                CAST(CASE catu WHEN 1 THEN N'Conducteur' WHEN 2 THEN N'Passager' WHEN 3 THEN N'Piéton'
                               ELSE N'Non renseigné' END AS NVARCHAR(50)) AS catu_libelle,
                ISNULL(sexe, -1) AS sexe_code,
                CAST(CASE sexe WHEN 1 THEN N'Masculin' WHEN 2 THEN N'Féminin'
                               ELSE N'Non renseigné' END AS NVARCHAR(20)) AS sexe_libelle,
                ISNULL(an_nais, -1)    AS an_nais,
                ISNULL(age_usager, -1) AS age_usager,
                CAST(CASE WHEN age_usager IS NULL OR age_usager < 0 THEN N'Inconnu'
                          WHEN age_usager < 18 THEN N'0-17 ans'
                          WHEN age_usager < 25 THEN N'18-24 ans'
                          WHEN age_usager < 65 THEN N'25-64 ans'
                          ELSE N'65 ans et plus' END AS NVARCHAR(30)) AS tranche_age,
                ISNULL(trajet, -1) AS trajet_code,
                CAST(CASE trajet WHEN 1 THEN N'Domicile - travail' WHEN 2 THEN N'Domicile - école'
                                 WHEN 3 THEN N'Courses - achats' WHEN 4 THEN N'Utilisation professionnelle'
                                 WHEN 5 THEN N'Promenade - loisirs' WHEN 9 THEN N'Autre'
                                 ELSE N'Non renseigné' END AS NVARCHAR(50)) AS trajet_libelle,
                ISNULL(secu1, -1) AS secu1,
                ISNULL(secu2, -1) AS secu2,
                ISNULL(secu3, -1) AS secu3
            FROM BAAC_ODS.dbo.ODS_USAGERS
            WHERE annee_source = ?
        )
        INSERT INTO BAAC_DWH.dbo.DIM_PROFIL_USAGER (
            catu_code, catu_libelle, sexe_code, sexe_libelle, an_nais, age_usager,
            tranche_age, trajet_code, trajet_libelle, secu1, secu2, secu3
        )
        SELECT catu_code, catu_libelle, sexe_code, sexe_libelle, an_nais, age_usager,
               tranche_age, trajet_code, trajet_libelle, secu1, secu2, secu3
        FROM Candidats src
        WHERE NOT EXISTS (
            SELECT 1 FROM BAAC_DWH.dbo.DIM_PROFIL_USAGER d
            WHERE d.tk_profil_usager > 0
              AND ISNULL(d.catu_code, -1) = src.catu_code
              AND ISNULL(d.sexe_code, -1) = src.sexe_code
              AND ISNULL(d.an_nais, -1) = src.an_nais
              AND ISNULL(d.age_usager, -1) = src.age_usager
              AND ISNULL(d.trajet_code, -1) = src.trajet_code
              AND ISNULL(d.secu1, -1) = src.secu1
              AND ISNULL(d.secu2, -1) = src.secu2
              AND ISNULL(d.secu3, -1) = src.secu3
        )
    """, annee)
    d_usag = cur.rowcount

    print(
        f"  [OK DIM] +Temps={d_temps} | +Loc={d_loc} | +Cond={d_cond} | "
        f"+Route={d_route} | +Veh={d_veh} | +Usag={d_usag}"
    )

    # 3. Classement déterministe des lieux dans #LieuxClasses (permet d'insérer FAIT_ACCIDENT avant BRIDGE pour FK_BRIDGE_FAIT_ACC)
    cur.execute("IF OBJECT_ID('tempdb..#LieuxClasses') IS NOT NULL DROP TABLE #LieuxClasses")
    cur.execute("""
        CREATE TABLE #LieuxClasses (
            Num_Acc             NVARCHAR(20) NOT NULL,
            tk_lieu_route       INT          NOT NULL,
            rang_lieu           INT          NOT NULL,
            est_voie_principale BIT          NOT NULL,
            poids_lieu          DECIMAL(6,4) NOT NULL,
            annee_source        INT          NOT NULL
        )
    """)
    cur.execute("""
        WITH Lieux_Classes AS (
            SELECT
                Num_Acc, catr, circ, nbv, vosp, prof, plan_, surf, infra, situ, vma, annee_source,
                ROW_NUMBER() OVER (
                    PARTITION BY Num_Acc
                    ORDER BY
                        CASE WHEN vma  IS NOT NULL AND vma  BETWEEN 10 AND 130 THEN 0 ELSE 1 END ASC,
                        CASE WHEN circ IS NOT NULL AND circ > 0 THEN 0 ELSE 1 END ASC,
                        CASE WHEN surf IS NOT NULL AND surf > 0 THEN 0 ELSE 1 END ASC,
                        CASE WHEN nbv  IS NOT NULL AND nbv  > 0 THEN 0 ELSE 1 END ASC,
                        CASE WHEN voie IS NOT NULL AND LTRIM(RTRIM(voie)) NOT IN (N'', N'N/A', N'NC', N'-1') THEN 0 ELSE 1 END ASC,
                        ISNULL(vma, -1)  DESC,
                        ISNULL(catr, 99) ASC,
                        ISNULL(circ, 99) ASC,
                        ISNULL(surf, 99) ASC,
                        ISNULL(nbv, -1)  DESC,
                        ISNULL(voie, N'') ASC,
                        ISNULL(pr, N'')   ASC,
                        ISNULL(pr1, N'')  ASC
                ) AS rang_lieu,
                COUNT(*) OVER (PARTITION BY Num_Acc) AS nb_lieux_acc
            FROM BAAC_ODS.dbo.ODS_LIEUX
            WHERE annee_source = ?
        ),
        DimRoute AS (
            SELECT MIN(tk_lieu_route) AS tk_lieu_route,
                   ISNULL(catr_code, -1) AS catr_code, ISNULL(circ_code, -1) AS circ_code,
                   ISNULL(nbv, -1) AS nbv, ISNULL(vosp_code, -1) AS vosp_code,
                   ISNULL(prof_code, -1) AS prof_code, ISNULL(plan_code, -1) AS plan_code,
                   ISNULL(surf_code, -1) AS surf_code, ISNULL(infra_code, -1) AS infra_code,
                   ISNULL(situ_code, -1) AS situ_code, ISNULL(vma, -1) AS vma
            FROM BAAC_DWH.dbo.DIM_LIEU_ROUTE
            WHERE tk_lieu_route > 0
            GROUP BY ISNULL(catr_code, -1), ISNULL(circ_code, -1), ISNULL(nbv, -1),
                     ISNULL(vosp_code, -1), ISNULL(prof_code, -1), ISNULL(plan_code, -1),
                     ISNULL(surf_code, -1), ISNULL(infra_code, -1), ISNULL(situ_code, -1),
                     ISNULL(vma, -1)
        )
        INSERT INTO #LieuxClasses (
            Num_Acc, tk_lieu_route, rang_lieu, est_voie_principale, poids_lieu, annee_source
        )
        SELECT
            l.Num_Acc,
            ISNULL(dr.tk_lieu_route, -1),
            l.rang_lieu,
            CASE WHEN l.rang_lieu = 1 THEN 1 ELSE 0 END,
            CAST(1.0 / l.nb_lieux_acc AS DECIMAL(6,4)),
            l.annee_source
        FROM Lieux_Classes l
        LEFT JOIN DimRoute dr
               ON dr.catr_code = ISNULL(l.catr, -1) AND dr.circ_code = ISNULL(l.circ, -1)
              AND dr.nbv = ISNULL(l.nbv, -1) AND dr.vosp_code = ISNULL(l.vosp, -1)
              AND dr.prof_code = ISNULL(l.prof, -1) AND dr.plan_code = ISNULL(l.plan_, -1)
              AND dr.surf_code = ISNULL(l.surf, -1) AND dr.infra_code = ISNULL(l.infra, -1)
              AND dr.situ_code = ISNULL(l.situ, -1) AND dr.vma = ISNULL(l.vma, -1)
    """, annee)
    cur.execute("CREATE CLUSTERED INDEX IX_LieuxClasses_NumAcc ON #LieuxClasses (Num_Acc, rang_lieu)")

    # 4. Table temporaire #AccKeys (s'appuie sur la voie principale rang_lieu = 1 de #LieuxClasses)
    cur.execute("IF OBJECT_ID('tempdb..#AccKeys') IS NOT NULL DROP TABLE #AccKeys")
    cur.execute("""
        CREATE TABLE #AccKeys (
            Num_Acc         NVARCHAR(20) NOT NULL,
            annee_source    INT          NOT NULL,
            tk_temps        INT          NOT NULL,
            tk_localisation INT          NOT NULL,
            tk_conditions   INT          NOT NULL,
            tk_lieu_route   INT          NOT NULL
        )
    """)
    cur.execute("""
        WITH DimTemps AS (
            SELECT MIN(tk_temps) AS tk_temps, annee, mois, jour,
                   ISNULL(heure, -1) AS heure, ISNULL(minute_acc, -1) AS minute_acc
            FROM BAAC_DWH.dbo.DIM_TEMPS
            WHERE tk_temps > 0
            GROUP BY annee, mois, jour, ISNULL(heure, -1), ISNULL(minute_acc, -1)
        ),
        DimLoc AS (
            SELECT MIN(tk_localisation) AS tk_localisation,
                   ISNULL(dep, N'') AS dep, ISNULL(code_commune, N'') AS code_commune,
                   ISNULL(agg_code, -1) AS agg_code, ISNULL(adr, N'') AS adr,
                   ISNULL(lat, -999) AS lat, ISNULL(long_, -999) AS long_
            FROM BAAC_DWH.dbo.DIM_LOCALISATION
            WHERE tk_localisation > 0
            GROUP BY ISNULL(dep, N''), ISNULL(code_commune, N''), ISNULL(agg_code, -1),
                     ISNULL(adr, N''), ISNULL(lat, -999), ISNULL(long_, -999)
        ),
        DimCond AS (
            SELECT MIN(tk_conditions) AS tk_conditions,
                   ISNULL(lum_code, -1) AS lum_code, ISNULL(atm_code, -1) AS atm_code,
                   ISNULL(col_code, -1) AS col_code, ISNULL(inter_code, -1) AS inter_code
            FROM BAAC_DWH.dbo.DIM_CONDITIONS
            WHERE tk_conditions > 0
            GROUP BY ISNULL(lum_code, -1), ISNULL(atm_code, -1),
                     ISNULL(col_code, -1), ISNULL(inter_code, -1)
        )
        INSERT INTO #AccKeys (Num_Acc, annee_source, tk_temps, tk_localisation, tk_conditions, tk_lieu_route)
        SELECT
            c.Num_Acc,
            c.annee_source,
            ISNULL(dt.tk_temps, -1),
            ISNULL(dl.tk_localisation, -1),
            ISNULL(dc.tk_conditions, -1),
            ISNULL(b.tk_lieu_route, -1)
        FROM BAAC_ODS.dbo.ODS_CARACTERISTIQUES c
        LEFT JOIN #LieuxClasses b
               ON b.Num_Acc = c.Num_Acc AND b.est_voie_principale = 1
        LEFT JOIN DimTemps dt
               ON dt.annee = c.an AND dt.mois = c.mois AND dt.jour = c.jour
              AND dt.heure = ISNULL(c.heure, -1) AND dt.minute_acc = ISNULL(c.minute_acc, -1)
        LEFT JOIN DimLoc dl
               ON dl.dep = ISNULL(c.dep, N'') AND dl.code_commune = ISNULL(c.com, N'')
              AND dl.agg_code = ISNULL(c.agg, -1) AND dl.adr = ISNULL(c.adr, N'')
              AND dl.lat = ISNULL(c.lat, -999) AND dl.long_ = ISNULL(c.long_, -999)
        LEFT JOIN DimCond dc
               ON dc.lum_code = ISNULL(c.lum, -1) AND dc.atm_code = ISNULL(c.atm, -1)
              AND dc.col_code = ISNULL(c.col, -1) AND dc.inter_code = ISNULL(c.inter, -1)
        WHERE c.annee_source = ?
    """, annee)
    cur.execute("CREATE CLUSTERED INDEX IX_AccKeys_NumAcc ON #AccKeys (Num_Acc)")

    # 5. Chargement FAIT_ACCIDENT (avec dimension dégénérée Num_Acc = PK clusterisée)
    cur.execute("""
        WITH Aggr_Vehicules AS (
            SELECT Num_Acc, COUNT(DISTINCT id_vehicule) AS nb_vehicules_impliques
            FROM BAAC_ODS.dbo.ODS_VEHICULES
            WHERE annee_source = ?
            GROUP BY Num_Acc
        ),
        Aggr_Usagers AS (
            SELECT Num_Acc,
                   COUNT(*) AS nb_usagers_impliques,
                   SUM(CASE WHEN grav = 2 THEN 1 ELSE 0 END) AS nb_tues,
                   SUM(CASE WHEN grav = 3 THEN 1 ELSE 0 END) AS nb_blesses_hospitalises,
                   SUM(CASE WHEN grav = 4 THEN 1 ELSE 0 END) AS nb_blesses_legers,
                   SUM(CASE WHEN grav = 1 THEN 1 ELSE 0 END) AS nb_indemnes
            FROM BAAC_ODS.dbo.ODS_USAGERS
            WHERE annee_source = ?
            GROUP BY Num_Acc
        )
        INSERT INTO BAAC_DWH.dbo.FAIT_ACCIDENT (
            Num_Acc, tk_temps, tk_localisation, tk_conditions, tk_lieu_route,
            nb_vehicules_impliques, nb_usagers_impliques,
            nb_tues, nb_blesses_hospitalises, nb_blesses_legers, nb_indemnes,
            annee_source
        )
        SELECT
            k.Num_Acc, k.tk_temps, k.tk_localisation, k.tk_conditions, k.tk_lieu_route,
            ISNULL(v.nb_vehicules_impliques, 0),
            ISNULL(u.nb_usagers_impliques, 0),
            ISNULL(u.nb_tues, 0),
            ISNULL(u.nb_blesses_hospitalises, 0),
            ISNULL(u.nb_blesses_legers, 0),
            ISNULL(u.nb_indemnes, 0),
            k.annee_source
        FROM #AccKeys k
        LEFT JOIN Aggr_Vehicules v ON k.Num_Acc = v.Num_Acc
        LEFT JOIN Aggr_Usagers   u ON k.Num_Acc = u.Num_Acc
    """, annee, annee)
    n_f_acc = cur.rowcount

    # 6. Chargement intégral de BRIDGE_ACCIDENT_LIEU (après FAIT_ACCIDENT pour respecter FK_BRIDGE_FAIT_ACC)
    cur.execute("""
        INSERT INTO BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU (
            Num_Acc, tk_lieu_route, rang_lieu, est_voie_principale, poids_lieu, annee_source
        )
        SELECT Num_Acc, tk_lieu_route, rang_lieu, est_voie_principale, poids_lieu, annee_source
        FROM #LieuxClasses
    """)
    n_bridge = cur.rowcount

    # 7. Chargement FAIT_VICTIME (avec dimension dégénérée Num_Acc + sentinelles tk_* = -1 / tk_gravite = 5)
    cur.execute("""
        WITH DimVeh AS (
            SELECT MIN(tk_vehicule) AS tk_vehicule,
                   ISNULL(catv_code, -1) AS catv_code, ISNULL(senc_code, -1) AS senc_code,
                   ISNULL(obs_code, -1) AS obs_code, ISNULL(obsm_code, -1) AS obsm_code,
                   ISNULL(choc_code, -1) AS choc_code, ISNULL(manv_code, -1) AS manv_code,
                   ISNULL(motor_code, -1) AS motor_code
            FROM BAAC_DWH.dbo.DIM_VEHICULE
            WHERE tk_vehicule > 0
            GROUP BY ISNULL(catv_code, -1), ISNULL(senc_code, -1), ISNULL(obs_code, -1),
                     ISNULL(obsm_code, -1), ISNULL(choc_code, -1), ISNULL(manv_code, -1),
                     ISNULL(motor_code, -1)
        ),
        DimUsag AS (
            SELECT MIN(tk_profil_usager) AS tk_profil_usager,
                   ISNULL(catu_code, -1) AS catu_code, ISNULL(sexe_code, -1) AS sexe_code,
                   ISNULL(an_nais, -1) AS an_nais, ISNULL(age_usager, -1) AS age_usager,
                   ISNULL(trajet_code, -1) AS trajet_code,
                   ISNULL(secu1, -1) AS secu1, ISNULL(secu2, -1) AS secu2, ISNULL(secu3, -1) AS secu3
            FROM BAAC_DWH.dbo.DIM_PROFIL_USAGER
            WHERE tk_profil_usager > 0
            GROUP BY ISNULL(catu_code, -1), ISNULL(sexe_code, -1), ISNULL(an_nais, -1),
                     ISNULL(age_usager, -1), ISNULL(trajet_code, -1),
                     ISNULL(secu1, -1), ISNULL(secu2, -1), ISNULL(secu3, -1)
        )
        INSERT INTO BAAC_DWH.dbo.FAIT_VICTIME (
            Num_Acc, tk_temps, tk_localisation, tk_conditions, tk_lieu_route,
            tk_vehicule, tk_profil_usager, tk_gravite,
            nb_victimes, est_tue, est_hospitalise, est_blesse_leger, est_indemne,
            annee_source
        )
        SELECT
            u.Num_Acc, k.tk_temps, k.tk_localisation, k.tk_conditions, k.tk_lieu_route,
            ISNULL(dv.tk_vehicule, -1),
            ISNULL(du.tk_profil_usager, -1),
            ISNULL(dg.tk_gravite, 5),
            1,
            CASE WHEN u.grav = 2 THEN 1 ELSE 0 END,
            CASE WHEN u.grav = 3 THEN 1 ELSE 0 END,
            CASE WHEN u.grav = 4 THEN 1 ELSE 0 END,
            CASE WHEN u.grav = 1 THEN 1 ELSE 0 END,
            u.annee_source
        FROM BAAC_ODS.dbo.ODS_USAGERS u
        INNER JOIN #AccKeys k ON k.Num_Acc = u.Num_Acc
        LEFT JOIN BAAC_ODS.dbo.ODS_VEHICULES v
               ON v.Num_Acc = u.Num_Acc AND v.id_vehicule = u.id_vehicule AND v.annee_source = u.annee_source
        LEFT JOIN DimVeh dv
               ON dv.catv_code = ISNULL(v.catv, -1) AND dv.senc_code = ISNULL(v.senc, -1)
              AND dv.obs_code = ISNULL(v.obs, -1) AND dv.obsm_code = ISNULL(v.obsm, -1)
              AND dv.choc_code = ISNULL(v.choc, -1) AND dv.manv_code = ISNULL(v.manv, -1)
              AND dv.motor_code = ISNULL(v.motor, -1)
        LEFT JOIN DimUsag du
               ON du.catu_code = ISNULL(u.catu, -1) AND du.sexe_code = ISNULL(u.sexe, -1)
              AND du.an_nais = ISNULL(u.an_nais, -1) AND du.age_usager = ISNULL(u.age_usager, -1)
              AND du.trajet_code = ISNULL(u.trajet, -1)
              AND du.secu1 = ISNULL(u.secu1, -1) AND du.secu2 = ISNULL(u.secu2, -1)
              AND du.secu3 = ISNULL(u.secu3, -1)
        LEFT JOIN BAAC_DWH.dbo.DIM_GRAVITE dg
               ON dg.grav_code = ISNULL(u.grav, -1)
        WHERE u.annee_source = ?
    """, annee)
    n_f_vic = cur.rowcount

    cur.execute("DROP TABLE #LieuxClasses")
    cur.execute("DROP TABLE #AccKeys")
    print(
        f"  [OK FAITS] FAIT_ACCIDENT={n_f_acc:,} | FAIT_VICTIME={n_f_vic:,} | "
        f"BRIDGE_ACCIDENT_LIEU={n_bridge:,}".replace(",", " ")
    )


def verifier_reconciliation(cur, annee: int):
    """Contrôle tripartite automatique STAGING == ODS == DWH (accidents, lieux, véhicules, victimes)."""
    cur.execute("""
        SELECT
            (SELECT COUNT(*) FROM BAAC_STAGING.dbo.STG_CARACTERISTIQUES WHERE annee_source = ?) AS acc_stg,
            (SELECT COUNT(*) FROM BAAC_ODS.dbo.ODS_CARACTERISTIQUES     WHERE annee_source = ?) AS acc_ods,
            (SELECT COUNT(*) FROM BAAC_DWH.dbo.FAIT_ACCIDENT            WHERE annee_source = ?) AS acc_dwh,
            (SELECT COUNT(*) FROM BAAC_STAGING.dbo.STG_LIEUX            WHERE annee_source = ?) AS lie_stg,
            (SELECT COUNT(*) FROM BAAC_ODS.dbo.ODS_LIEUX                WHERE annee_source = ?) AS lie_ods,
            (SELECT COUNT(*) FROM BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU     WHERE annee_source = ?) AS lie_dwh,
            (SELECT COUNT(*) FROM BAAC_STAGING.dbo.STG_VEHICULES        WHERE annee_source = ?) AS veh_stg,
            (SELECT COUNT(*) FROM BAAC_ODS.dbo.ODS_VEHICULES            WHERE annee_source = ?) AS veh_ods,
            (SELECT ISNULL(SUM(nb_vehicules_impliques), 0) FROM BAAC_DWH.dbo.FAIT_ACCIDENT WHERE annee_source = ?) AS veh_dwh,
            (SELECT COUNT(*) FROM BAAC_STAGING.dbo.STG_USAGERS          WHERE annee_source = ?) AS usa_stg,
            (SELECT COUNT(*) FROM BAAC_ODS.dbo.ODS_USAGERS              WHERE annee_source = ?) AS usa_ods,
            (SELECT COUNT(*) FROM BAAC_DWH.dbo.FAIT_VICTIME             WHERE annee_source = ?) AS vic_dwh
    """, (annee,) * 12)
    (
        acc_stg, acc_ods, acc_dwh,
        lie_stg, lie_ods, lie_dwh,
        veh_stg, veh_ods, veh_dwh,
        usa_stg, usa_ods, vic_dwh,
    ) = cur.fetchone()

    ok = (
        (acc_stg == acc_ods == acc_dwh)
        and (lie_stg == lie_ods == lie_dwh)
        and (veh_stg == veh_ods == veh_dwh)
        and (usa_stg == usa_ods == vic_dwh)
    )
    print(
        f"  [RECETTE {annee}] Accidents: {acc_stg}/{acc_ods}/{acc_dwh} | "
        f"Lieux: {lie_stg}/{lie_ods}/{lie_dwh} | "
        f"Véhicules: {veh_stg}/{veh_ods}/{veh_dwh} | "
        f"Victimes: {usa_stg}/{usa_ods}/{vic_dwh} -> {'OK (0 écart)' if ok else 'ÉCART DÉTECTÉ !'}"
    )
    if not ok:
        raise RuntimeError(f"Écart de réconciliation détecté sur le millésime {annee} !")


def charger_ods_et_dwh(annee: int):
    """Exécute la chaîne incrémentale ODS -> DWH + contrôle tripartite dans une transaction atomique."""
    t0 = time.time()
    print(f"\n>>> Pipeline incrémental ODS -> DWH pour le millésime {annee}")
    conn = pyodbc.connect(CONN_STR, autocommit=False)
    conn.timeout = 0
    try:
        cur = conn.cursor()
        charger_ods(cur, annee)
        charger_dwh(cur, annee)
        verifier_reconciliation(cur, annee)
        conn.commit()
        print(f"  [COMMIT] Millésime {annee} validé en {time.time() - t0:.1f} s.")
    except Exception:
        conn.rollback()
        print(f"  [ROLLBACK] Erreur sur {annee} : aucune modification appliquée.")
        raise
    finally:
        conn.close()


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage : python etl_ods_dwh_sql.py <annee1> [annee2 ...]")
        raise SystemExit(1)

    for arg in sys.argv[1:]:
        charger_ods_et_dwh(int(arg))
