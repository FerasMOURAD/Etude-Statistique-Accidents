USE BAAC_ODS;
GO

-- 1. Index ciblés pour le chargement incrémental par millésime
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ODS_CARACT_Annee')
    CREATE NONCLUSTERED INDEX IX_ODS_CARACT_Annee
    ON dbo.ODS_CARACTERISTIQUES (annee_source, Num_Acc);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ODS_LIEUX_Annee')
    CREATE NONCLUSTERED INDEX IX_ODS_LIEUX_Annee
    ON dbo.ODS_LIEUX (annee_source, Num_Acc, catr);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ODS_VEH_Annee')
    CREATE NONCLUSTERED INDEX IX_ODS_VEH_Annee
    ON dbo.ODS_VEHICULES (annee_source, Num_Acc) INCLUDE (id_vehicule);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ODS_USA_Annee')
    CREATE NONCLUSTERED INDEX IX_ODS_USA_Annee
    ON dbo.ODS_USAGERS (annee_source, Num_Acc) INCLUDE (id_usager, grav);
GO

-- 2. Mise à jour des statistiques après le rechargement ODS
UPDATE STATISTICS dbo.ODS_CARACTERISTIQUES WITH FULLSCAN;
UPDATE STATISTICS dbo.ODS_LIEUX           WITH FULLSCAN;
UPDATE STATISTICS dbo.ODS_VEHICULES       WITH FULLSCAN;
UPDATE STATISTICS dbo.ODS_USAGERS         WITH FULLSCAN;
GO

-- 3. Nettoyage des anciens plans en cache et vérification mémoire libre
DBCC FREEPROCCACHE;
SELECT session_id, requested_memory_kb, granted_memory_kb, wait_time_ms
FROM sys.dm_exec_query_memory_grants;