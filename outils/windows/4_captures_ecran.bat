@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist "Asile_Chambre17.exe" goto absent
set "DOSSIER=%~dp0captures"
set "DOSSIER=%DOSSIER:\=/%"
echo Le jeu va s'ouvrir, prendre 18 captures de la chambre, puis se fermer tout seul.
echo Ne touche a rien pendant ce temps.
"Asile_Chambre17.exe" --xr-mode off -- --captures="%DOSSIER%"
echo Captures terminees : dossier "captures".
start "" "%~dp0captures"
exit /b 0
:absent
echo Le jeu n'est pas encore dans ce dossier.
echo Telecharge l'artefact "asile-chambre17-windows-hd" sur GitHub et decompresse-le ici.
pause
exit /b 1
