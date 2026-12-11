@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist "Asile_Chambre17.exe" goto absent
echo Lancement de ASILE - Chambre 17 sur l'ecran (clavier et souris, sans casque).
start "" "Asile_Chambre17.exe" --xr-mode off -- --ecran
exit /b 0
:absent
echo Le jeu n'est pas encore dans ce dossier.
echo Telecharge l'artefact "asile-chambre17-windows-hd" sur GitHub et decompresse-le ici.
pause
exit /b 1
