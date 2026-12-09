import os
import re
import sys
import urllib.parse
from datetime import datetime
import requests
import pandas as pd
from sqlalchemy import create_engine, text
from etl_ods_dwh_sql import ODBC_DRIVER, charger_ods_et_dwh

# ── 1. CONFIGURATION ──────────────────────────────────────────────────────────
SERVEUR    = os.getenv("BAAC_SQL_SERVER", r"LAPTOP-80C6VBPV\SQLEXPRESS")
BASE       = "BAAC_STAGING"
ANNEE_MIN  = 2021
SIMULATION = False  # False = téléchargement API + alimentation complète STAGING -> ODS -> DWH
TOLERER_LIGNES_INVALIDES = False  # False = arrêt explicite si un CSV contient une ligne mal formée

DATASET_ID = "53698f4ca3a729239d2036df"
API_URL    = f"https://www.data.gouv.fr/api/2/datasets/{DATASET_ID}/resources/?page=1&page_size=50&type=main"

MOTIFS_TABLES = {
    # Tolère la coquille ONISR sur data.gouv.fr ('carcteristiques-2021.csv', 'carcteristiques-2022.csv')
    "caracteristiques": re.compile(r"cara?ct(?:[eéè]ristiques)?[-_](20\d{2})", re.I),
    "lieux":            re.compile(r"lieux[-_](20\d{2})", re.I),
    "vehicules":        re.compile(r"vehicules[-_](20\d{2})", re.I),
    "usagers":          re.compile(r"usagers[-_](20\d{2})", re.I),
}

TABLES_FICHIERS = [
    ("caracteristiques", "STG_CARACTERISTIQUES"),
    ("lieux",            "STG_LIEUX"),
    ("vehicules",        "STG_VEHICULES"),
    ("usagers",          "STG_USAGERS"),
]

DOSSIER_SCRIPT = os.path.dirname(os.path.abspath(__file__))
DOSSIER_PROJET = os.path.dirname(os.path.dirname(DOSSIER_SCRIPT))
DOSSIER_DATA   = os.path.join(DOSSIER_PROJET, "Data")
LOG_REJETS_CSV = os.path.join(DOSSIER_PROJET, "rejets_csv.log")

ODBC = (
    f"DRIVER={{{ODBC_DRIVER}}};"
    f"SERVER={SERVEUR};"
    f"DATABASE={BASE};"
    f"Trusted_Connection=yes;"
    f"TrustServerCertificate=yes;"
    f"Encrypt=yes;"
)

engine = create_engine(
    "mssql+pyodbc:///?odbc_connect=" + urllib.parse.quote_plus(ODBC),
    fast_executemany=True,
)


# ── 2. FONCTIONS DE CHARGEMENT, NORMALISATION & CONTRÔLE CSV ──────────────────
def charger_csv(chemin_fichier):
    with open(chemin_fichier, "r", encoding="utf-8-sig", errors="replace") as f:
        premiere_ligne = f.readline()
        sep = ";" if premiere_ligne.count(";") > premiere_ligne.count(",") else ","

    rejets = []
    try:
        # Lecture rapide et stricte : détecte immédiatement toute ligne mal formée
        df = pd.read_csv(
            chemin_fichier,
            sep=sep,
            encoding="utf-8-sig",
            dtype=str,
            on_bad_lines="error",
        )
    except pd.errors.ParserError as err:
        # Relecture contrôlée avec journalisation exhaustive des lignes mal formées
        def _capturer_rejet(bad_line):
            rejets.append(bad_line)
            return None

        df = pd.read_csv(
            chemin_fichier,
            sep=sep,
            encoding="utf-8-sig",
            dtype=str,
            engine="python",
            on_bad_lines=_capturer_rejet,
        )
        horodatage = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        with open(LOG_REJETS_CSV, "a", encoding="utf-8") as logf:
            logf.write(f"=== [{horodatage}] {os.path.basename(chemin_fichier)} : {len(rejets)} ligne(s) invalide(s) ===\n")
            for ligne in rejets:
                logf.write(f"  {ligne}\n")

        msg = (
            f"{len(rejets)} ligne(s) mal formée(s) détectée(s) dans {os.path.basename(chemin_fichier)} "
            f"(détail journalisé dans {os.path.basename(LOG_REJETS_CSV)})"
        )
        if not TOLERER_LIGNES_INVALIDES:
            raise ValueError(f"[ERREUR QUALITÉ CSV] {msg}") from err
        print(f"  [ALERTE CSV] {msg}")

    # Nettoyage des noms de colonnes
    df.columns = [re.sub(r"^[^a-zA-Z0-9_]+", "", c.lower().strip()) for c in df.columns]

    # Gestion des variations de noms entre millésimes (Schema Drift ONISR)
    renommage = {
        "accident_id": "Num_Acc",
        "num_acc":     "Num_Acc",
        "id_usager":   "id_usager",
        "usager_id":   "id_usager",
        "id_vehicule": "id_vehicule",
        "vehicule_id": "id_vehicule",
        "int":         "inter",
        "long":        "long_",
        "plan":        "plan_",
    }
    df = df.rename(columns=renommage)

    # Normalisation des espaces insécables ONISR (\xa0, \u202f), trim et cellules vides -> NULL SQL
    df = df.replace(r"[\u00a0\u202f]", " ", regex=True)
    for col in df.columns:
        df[col] = df[col].str.strip()
    df = df.where(df.notna(), other=None)
    df = df.replace(r"^\s*$", None, regex=True)
    return df


def resoudre_chemin_csv(prefixe, annee):
    """Retourne le chemin local du CSV (y compris variantes ONISR carcteristiques/caract/*_excel.csv)."""
    candidats = [f"{prefixe}-{annee}.csv"]
    if prefixe == "caracteristiques":
        candidats.extend([
            f"carcteristiques-{annee}.csv",
            f"caract-{annee}.csv",
            f"caract-{annee}_excel.csv",
            f"caracteristiques-{annee}_excel.csv",
        ])
    else:
        candidats.append(f"{prefixe}-{annee}_excel.csv")

    for nom in candidats:
        chemin = os.path.join(DOSSIER_DATA, nom)
        if os.path.exists(chemin):
            return chemin
    return os.path.join(DOSSIER_DATA, f"{prefixe}-{annee}.csv")


def detecter_ressources_api(annee_min=ANNEE_MIN):
    url = API_URL
    par_annee = {}  # annee -> table -> (score, url)

    while url:
        resp = requests.get(url, timeout=30)
        resp.raise_for_status()
        payload = resp.json()

        for res in payload.get("data", []):
            if (res.get("format") or "").lower() != "csv":
                continue

            texte = f"{res.get('title', '')} {res.get('url', '')}"
            texte_low = texte.lower()
            if "immatricul" in texte_low:
                continue
            # Ignore les archives agrégées multi-années (ex. 2005-2024)
            if re.search(r"20\d{2}[-_]20\d{2}", texte_low):
                continue

            for table, motif in MOTIFS_TABLES.items():
                m = motif.search(texte)
                if m:
                    annee = int(m.group(m.lastindex))
                    if annee >= annee_min:
                        # Priorité déterministe : CSV standard (non _excel) puis dernière mise à jour
                        est_standard = 0 if "excel" in texte_low else 1
                        last_mod = res.get("last_modified") or ""
                        score = (est_standard, last_mod)
                        actuel = par_annee.setdefault(annee, {}).get(table)
                        if actuel is None or score > actuel[0]:
                            par_annee[annee][table] = (score, res["url"])
                    break

        url = (payload.get("links") or {}).get("next") or payload.get("next_page")

    return {
        a: {t: info[1] for t, info in fichiers.items()}
        for a, fichiers in sorted(par_annee.items())
        if len(fichiers) == 4
    }


def _annees_communes(conn, tables_qualifiees):
    ensembles = []
    for table_sql in tables_qualifiees:
        existe = conn.execute(
            text("SELECT CASE WHEN OBJECT_ID(:tbl, 'U') IS NOT NULL THEN 1 ELSE 0 END"),
            {"tbl": table_sql},
        ).scalar()
        if not existe:
            return set()
        rows = conn.execute(
            text(f"SELECT DISTINCT annee_source FROM {table_sql} WHERE annee_source IS NOT NULL")
        ).fetchall()
        ensembles.append({int(r[0]) for r in rows})
    return set.intersection(*ensembles) if ensembles else set()


def obtenir_etat_couches(engine_stg):
    """Retourne les millésimes complets pour chacune des 3 couches (STAGING, ODS, DWH)."""
    with engine_stg.connect() as conn:
        stg = _annees_communes(conn, [f"BAAC_STAGING.dbo.{t}" for _, t in TABLES_FICHIERS])
        ods = _annees_communes(conn, [
            "BAAC_ODS.dbo.ODS_CARACTERISTIQUES",
            "BAAC_ODS.dbo.ODS_LIEUX",
            "BAAC_ODS.dbo.ODS_VEHICULES",
            "BAAC_ODS.dbo.ODS_USAGERS",
        ])
        dwh = _annees_communes(conn, [
            "BAAC_DWH.dbo.FAIT_ACCIDENT",
            "BAAC_DWH.dbo.FAIT_VICTIME",
            "BAAC_DWH.dbo.BRIDGE_ACCIDENT_LIEU",
        ])
    return stg, ods, dwh


def telecharger_csv(url, chemin_dest):
    """Téléchargement atomique via fichier temporaire .part pour éviter tout CSV tronqué."""
    os.makedirs(os.path.dirname(chemin_dest), exist_ok=True)
    chemin_tmp = chemin_dest + ".part"
    try:
        with requests.get(url, stream=True, timeout=60) as r:
            r.raise_for_status()
            with open(chemin_tmp, "wb") as f:
                for chunk in r.iter_content(chunk_size=1024 * 256):
                    if chunk:
                        f.write(chunk)
        os.replace(chemin_tmp, chemin_dest)
    except Exception:
        if os.path.exists(chemin_tmp):
            os.remove(chemin_tmp)
        raise


def charger_staging_annee(engine_stg, annee, urls_annee):
    """Charge les 4 fichiers CSV d'un millésime dans BAAC_STAGING en une seule transaction atomique."""
    dataframes = []
    for prefixe, table_sql in TABLES_FICHIERS:
        chemin_complet = resoudre_chemin_csv(prefixe, annee)
        nom_fichier = os.path.basename(chemin_complet)

        if not os.path.exists(chemin_complet):
            if not urls_annee or prefixe not in urls_annee:
                raise FileNotFoundError(f"Fichier introuvable en local et absent de l'API : {nom_fichier}")
            print(f"  [DL] Téléchargement de {nom_fichier}...")
            telecharger_csv(urls_annee[prefixe], chemin_complet)

        df = charger_csv(chemin_complet)
        if "Num_Acc" not in df.columns:
            raise ValueError(f"Colonne clé 'Num_Acc' absente dans {nom_fichier} : {list(df.columns)}")
        df["annee_source"] = annee
        dataframes.append((table_sql, nom_fichier, df))

    # Transaction atomique sur les 4 tables STG_* : tout passe ou tout est annulé
    with engine_stg.begin() as conn:
        for table_sql, nom_fichier, df in dataframes:
            colonnes_cibles = [
                col for col in conn.execute(text(f"SELECT TOP 0 * FROM {table_sql}")).keys()
                if col.lower() != "date_chargement"
            ]
            # Correspondance insensible à la casse entre colonnes CSV et schéma SQL cible
            index_df = {c.lower(): c for c in df.columns}
            renommage_cible = {}
            colonnes_manquantes = []
            for col_sql in colonnes_cibles:
                col_df = index_df.get(col_sql.lower())
                if col_df is not None:
                    renommage_cible[col_df] = col_sql
                else:
                    colonnes_manquantes.append(col_sql)

            if colonnes_manquantes:
                print(
                    f"  [ALERTE SCHÉMA] {table_sql} ({annee}) : colonne(s) absente(s) de {nom_fichier} -> {colonnes_manquantes}"
                )

            df_cible = df[list(renommage_cible.keys())].rename(columns=renommage_cible)

            conn.execute(text(f"DELETE FROM {table_sql} WHERE annee_source = :annee"), {"annee": annee})
            df_cible.to_sql(table_sql, con=conn, if_exists="append", index=False, chunksize=5000)
            print(f"  [OK] {table_sql} ({annee}) : {len(df_cible):,} lignes insérées depuis {nom_fichier}".replace(",", " "))


# ── 3. DÉTECTION DES MILLÉSIMES, REPRISE APRÈS ERREUR & INGESTION ─────────────
def main():
    dry_run = SIMULATION or ("--dry-run" in sys.argv)
    annees_forcees = []
    if "--force" in sys.argv:
        idx = sys.argv.index("--force")
        annees_forcees = sorted({int(a) for a in sys.argv[idx + 1:] if a.isdigit()})

    print("=" * 70)
    print(" DÉTECTION AUTOMATIQUE DES MILLÉSIMES BAAC (API data.gouv.fr)")
    print("=" * 70)

    # En mode --force, autorise le rechargement hors-ligne si les CSV sont déjà dans Data/
    if annees_forcees:
        tous_locaux = all(
            os.path.exists(resoudre_chemin_csv(prefixe, a))
            for a in annees_forcees
            for prefixe, _ in TABLES_FICHIERS
        )
        if tous_locaux:
            api_annees = {}
        else:
            api_annees = detecter_ressources_api(ANNEE_MIN)
    else:
        api_annees = detecter_ressources_api(ANNEE_MIN)
    stg_annees, ods_annees, dwh_annees = obtenir_etat_couches(engine)
    chaine_complete = stg_annees & ods_annees & dwh_annees

    if annees_forcees:
        annees_a_traiter = annees_forcees
    else:
        annees_a_traiter = sorted(set(api_annees.keys()) - chaine_complete)

    print(f"Années complètes à l'API  : {sorted(api_annees.keys())}")
    print(f"Années en Staging         : {sorted(stg_annees)}")
    print(f"Années en ODS             : {sorted(ods_annees)}")
    print(f"Années en DWH (+ Bridge)  : {sorted(dwh_annees)}")
    print(f"Années à traiter / reprise: {annees_a_traiter}")

    if dry_run:
        print("\n[MODE SIMULATION / --dry-run] Aucune écriture effectuée en base.")
        return

    if not annees_a_traiter:
        print("\n[OK] La chaîne BAAC (STAGING / ODS / DWH) est déjà à jour, rien à charger.")
        return

    for annee in annees_a_traiter:
        print(f"\n>>> Traitement du millésime : {annee}")
        if (annee not in stg_annees) or (annee in annees_forcees):
            charger_staging_annee(engine, annee, api_annees.get(annee, {}))
        else:
            print(f"  [REPRISE] Millésime {annee} déjà présent en Staging -> relance directe ODS -> DWH.")

        # Enchaînement automatique incrémental BAAC_ODS -> BAAC_DWH + recette tripartite
        charger_ods_et_dwh(annee)

    print("\n" + "=" * 70)
    print(" PIPELINE COMPLET (STAGING -> ODS -> DWH) TERMINÉ AVEC SUCCÈS !")
    print("=" * 70)


if __name__ == "__main__":
    main()
