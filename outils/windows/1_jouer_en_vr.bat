@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist "Asile_Chambre17.exe" goto absent
echo Lancement de ASILE - Chambre 17 en VR.
echo Le Quest 3 doit etre relie au PC (Link ou Air Link) avant de lancer.
start "" "Asile_Chambre17.exe"
exit /b 0
:absent
echo Le jeu n'est pas encore dans ce dossier.
echo Telecharge l'artefact "asile-chambre17-windows-hd" sur GitHub et decompresse-le ici.
pause
exit /b 1
