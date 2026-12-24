@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "TROUVE=0"
set "SOURCE_PC=%APPDATA%\Godot\app_userdata\Asile - Chambre 17\mesures"
if not exist "%SOURCE_PC%\*.csv" goto quest
if not exist "mesures_pc" mkdir "mesures_pc"
xcopy /y /q "%SOURCE_PC%\*.csv" "mesures_pc\" >nul
xcopy /y /q "%SOURCE_PC%\*_conditions.txt" "mesures_pc\" >nul 2>&1
echo Mesures du PC copiees dans le dossier mesures_pc.
set "TROUVE=1"
:quest
if not exist "platform-tools\adb.exe" goto fin
"platform-tools\adb.exe" get-state >nul 2>&1
if errorlevel 1 goto sans_quest
if exist "mesures_quest_tmp" rmdir /s /q "mesures_quest_tmp"
"platform-tools\adb.exe" pull /sdcard/Android/data/com.asile.chambre17/files/mesures "mesures_quest_tmp" >nul 2>&1
if not exist "mesures_quest_tmp\*.csv" goto quest_vide
if not exist "mesures_quest" mkdir "mesures_quest"
xcopy /y /q "mesures_quest_tmp\*.csv" "mesures_quest\" >nul
xcopy /y /q "mesures_quest_tmp\*_conditions.txt" "mesures_quest\" >nul 2>&1
rmdir /s /q "mesures_quest_tmp"
echo Mesures du Quest copiees dans le dossier mesures_quest.
set "TROUVE=1"
goto fin
:quest_vide
if exist "mesures_quest_tmp" rmdir /s /q "mesures_quest_tmp"
echo Aucune mesure trouvee sur le Quest.
goto fin
:sans_quest
echo Quest non branche : seules les mesures du PC sont recuperees.
:fin
echo.
if "%TROUVE%"=="0" goto rien
echo Chaque fichier .csv s'ouvre avec Excel ou LibreOffice (une ligne par seconde de jeu).
start "" "%CD%"
pause
exit /b 0
:rien
echo Aucune mesure trouvee.
echo Dans le jeu : menu, Affichage et son, active "Mesures de performance (fichier CSV)",
echo joue quelques minutes, quitte le jeu, puis relance ce fichier.
pause
exit /b 1
