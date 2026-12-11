@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist "ASILE_PC_VR.exe" goto absent
set "DOSSIER=%~dp0captures"
set "DOSSIER=%DOSSIER:\=/%"
echo Le jeu va s'ouvrir, prendre 20 captures de la chambre, puis se fermer tout seul.
echo Ne touche a rien pendant ce temps.
"ASILE_PC_VR.exe" --xr-mode off -- --captures="%DOSSIER%"
echo Captures terminees : dossier "captures".
start "" "%~dp0captures"
exit /b 0
:absent
echo Le jeu n'est pas encore dans ce dossier.
echo Telecharge l'artefact "asile-2-pc-vr-et-outils" sur GitHub et decompresse-le ici.
pause
exit /b 1
