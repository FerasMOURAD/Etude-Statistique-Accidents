@echo off
chcp 65001 >nul
set PYTHONIOENCODING=utf-8
cd /d "%~dp0"

echo ====================================================================== >> pipeline_baac.log
echo [%DATE% %TIME%] Lancement du pipeline automatique BAAC (API -> STG -> ODS -> DWH) >> pipeline_baac.log
echo ====================================================================== >> pipeline_baac.log

python import_staging_multi_annees.py >> pipeline_baac.log 2>&1
set EXIT_CODE=%ERRORLEVEL%

echo [%DATE% %TIME%] Fin d'execution (code retour = %EXIT_CODE%) >> pipeline_baac.log
echo. >> pipeline_baac.log
exit /b %EXIT_CODE%
