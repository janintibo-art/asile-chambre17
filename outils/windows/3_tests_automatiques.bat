@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist "ASILE_PC_VR.console.exe" goto absent
echo Tests automatiques de la chambre 17 en cours (une a deux minutes)...
echo.
"ASILE_PC_VR.console.exe" --headless --xr-mode off -- --test > "resultats_tests.txt" 2>&1
set "CODE=%ERRORLEVEL%"
type "resultats_tests.txt"
echo.
if "%CODE%"=="0" (
  echo RESULTAT : tous les tests sont passes.
) else (
  echo RESULTAT : au moins un test a echoue. Envoie le fichier resultats_tests.txt.
)
echo Le detail est enregistre dans resultats_tests.txt
pause
exit /b %CODE%
:absent
echo Le jeu n'est pas encore dans ce dossier.
echo Telecharge l'artefact "asile-2-pc-vr-et-outils" sur GitHub et decompresse-le ici.
pause
exit /b 1
