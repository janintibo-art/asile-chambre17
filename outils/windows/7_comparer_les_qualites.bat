@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist "ASILE_PC_VR.exe" goto absent
echo Le jeu va visiter la cour trois fois tout seul, SANS casque :
echo profil Confort, puis Equilibre, puis Qualite. Compter environ 30 minutes.
echo Ne touche a rien pendant ce temps. Tes reglages et ta partie ne changent pas.
echo.
for %%Q in (confort equilibre qualite) do (
  echo Profil %%Q en cours...
  "ASILE_PC_VR.exe" --xr-mode off -- --ecran --parcours=31 --parcours-cour --qualite=%%Q
)
echo.
echo Termine. Les fichiers bilan_... contiennent une ligne par lieu.
echo Dans un casque, les chiffres seront differents : voir LISEZMOI.txt, point 7.
call "6_mesures_de_performance.bat"
exit /b 0
:absent
echo Le jeu n'est pas encore dans ce dossier.
echo Telecharge l'artefact "asile-2-pc-vr-et-outils" sur GitHub et decompresse-le ici.
pause
exit /b 1
