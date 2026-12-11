@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist "ASILE_PC_VR.exe" goto absent
echo Lancement de ASILE (PC VR) dans le casque.
echo Le Quest 3 doit etre relie au PC (Link ou Air Link) avant de lancer.
start "" "ASILE_PC_VR.exe"
exit /b 0
:absent
echo Le jeu n'est pas encore dans ce dossier.
echo Telecharge l'artefact "asile-2-pc-vr-et-outils" sur GitHub et decompresse-le ici.
pause
exit /b 1
