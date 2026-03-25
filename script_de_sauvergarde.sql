
--fichier backup_fastloc.bat
@ECHO OFF
SETLOCAL ENABLEDELAYEDEXPANSION

REM ===================================================================
REM ==                                                               ==
REM ==    SCRIPT DE SAUVEGARDE PROFESSIONNEL POUR POSTGRESQL         ==
REM ==    PROJET FASTLOC                                             ==
REM ==                                                               ==
REM ===================================================================

ECHO #############################################################
ECHO #   DEBUT DE LA SAUVEGARDE DE LA BASE DE DONNEES FASTLOC    #
ECHO #############################################################
ECHO.

REM -------------------------------------------------------------------
REM --                SECTION 1 : CONFIGURATION                      --
REM --     Modifiez uniquement les variables dans cette section      --
REM -------------------------------------------------------------------

REM >> Chemin vers le dossier bin de PostgreSQL. Adaptez la version si besoin.
SET PG_BIN="C:\Program Files\PostgreSQL\16\bin"

REM >> Dossier principal pour stocker les sauvegardes et les logs.
SET BACKUP_DIR="C:\Users\LENOVO\pg_backups"

REM >> Nom de la base de données à sauvegarder.
SET DB_NAME=fastloc_db

REM >> Nom de l'utilisateur PostgreSQL pour la connexion.
REM >> Le mot de passe doit être dans le fichier pgpass.conf.
SET DB_USER=admin_fastloc

REM >> Adresse du serveur PostgreSQL.
SET DB_HOST=localhost

REM >> Nombre de jours pendant lesquels conserver les sauvegardes.
SET RETENTION_DAYS=7


REM -------------------------------------------------------------------
REM --            SECTION 2 : PREPARATION (NE PAS MODIFIER)          --
REM -------------------------------------------------------------------

REM -- Création d'un horodatage unique et triable (AAAA-MM-JJ_HH-MM-SS)
FOR /f "tokens=2 delims==" %%a in ('wmic OS Get localdatetime /value') do set "dt=%%a"
SET "TIMESTAMP=%dt:~0,4%-%dt:~4,2%-%dt:~6,2%_%dt:~8,2%h%dt:~10,2%m%dt:~12,2%s"

REM -- Définition des chemins complets pour les fichiers de sortie
SET BACKUP_FILE_PATH="%BACKUP_DIR%\%DB_NAME%_%TIMESTAMP%.dump"
SET LOG_FILE_PATH="%BACKUP_DIR%\log_%TIMESTAMP%.txt"


REM -------------------------------------------------------------------
REM --            SECTION 3 : EXECUTION DE LA SAUVEGARDE             --
REM -------------------------------------------------------------------

ECHO. > %LOG_FILE_PATH%
ECHO ======================================================= >> %LOG_FILE_PATH%
ECHO =            JOURNAL DE SAUVEGARDE FASTLOC            = >> %LOG_FILE_PATH%
ECHO ======================================================= >> %LOG_FILE_PATH%
ECHO. >> %LOG_FILE_PATH%
ECHO Heure de début: %TIMESTAMP% >> %LOG_FILE_PATH%
ECHO Base de données: %DB_NAME% >> %LOG_FILE_PATH%
ECHO Fichier de sauvegarde: %BACKUP_FILE_PATH% >> %LOG_FILE_PATH%
ECHO. >> %LOG_FILE_PATH%
ECHO Lancement de pg_dump... >> %LOG_FILE_PATH%
ECHO ------------------------------------------------------- >> %LOG_FILE_PATH%

REM -- Exécution de la commande pg_dump.
REM -- -Fc : Format "Custom", compressé et flexible.
REM -- -v  : Mode Verbeux pour avoir des détails dans le log.
REM -- 2>&1 : Redirige les messages d'erreur dans le même fichier de log.
%PG_BIN%\pg_dump.exe -h %DB_HOST% -U %DB_USER% -Fc -v -f %BACKUP_FILE_PATH% %DB_NAME% >> %LOG_FILE_PATH% 2>&1

REM -- Vérification du code de retour de pg_dump. 0 = succès.
IF %ERRORLEVEL% NEQ 0 (
    ECHO. >> %LOG_FILE_PATH%
    ECHO ------------------------------------------------------- >> %LOG_FILE_PATH%
    ECHO !!! ERREUR !!! La commande pg_dump a échoué. >> %LOG_FILE_PATH%
    ECHO Code d'erreur: %ERRORLEVEL% >> %LOG_FILE_PATH%
    ECHO La sauvegarde a été interrompue. >> %LOG_FILE_PATH%
    ECHO.
    ECHO !!! LA SAUVEGARDE A ECHOUE. Consultez %LOG_FILE_PATH% !!!
    GOTO END
)

ECHO ------------------------------------------------------- >> %LOG_FILE_PATH%
ECHO La commande pg_dump s'est terminée avec succès. >> %LOG_FILE_PATH%
ECHO. >> %LOG_FILE_PATH%


REM -------------------------------------------------------------------
REM --         SECTION 4 : NETTOYAGE DES ANCIENNES FICHIERS          --
REM -------------------------------------------------------------------

ECHO Nettoyage des fichiers de plus de %RETENTION_DAYS% jours... >> %LOG_FILE_PATH%
ECHO ------------------------------------------------------- >> %LOG_FILE_PATH%

REM -- Utilisation de forfiles pour supprimer les anciens .dump et .txt
forfiles /P %BACKUP_DIR% /M *.dump /D -%RETENTION_DAYS% /C "cmd /c ECHO Suppression de @path... && del @path" >> %LOG_FILE_PATH% 2>&1
forfiles /P %BACKUP_DIR% /M *.txt /D -%RETENTION_DAYS% /C "cmd /c del @path" >> %LOG_FILE_PATH% 2>&1

ECHO ------------------------------------------------------- >> %LOG_FILE_PATH%
ECHO Nettoyage terminé. >> %LOG_FILE_PATH%
ECHO. >> %LOG_FILE_PATH%
ECHO Sauvegarde complète terminée avec succès. >> %LOG_FILE_PATH%

ECHO.
ECHO #############################################################
ECHO #             SAUVEGARDE TERMINEE AVEC SUCCES               #
ECHO #             Consultez le log : %LOG_FILE_PATH%               #
ECHO #############################################################


:END
ENDLOCAL


--fichier pgpass.conf
localhost:5432:fastloc_db:admin_fastloc:DEV_admin_bd_password
