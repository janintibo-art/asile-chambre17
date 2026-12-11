@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "APK="
for %%F in ("*.apk") do set "APK=%%~fF"
if not defined APK goto sans_apk
if exist "platform-tools\adb.exe" goto installer
echo Telechargement des outils Android officiels (adb) depuis Google...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-WebRequest -Uri 'https://dl.google.com/android/repository/platform-tools-latest-windows.zip' -OutFile 'platform-tools.zip'; Expand-Archive -Force 'platform-tools.zip' '.'; Remove-Item 'platform-tools.zip'"
if not exist "platform-tools\adb.exe" goto sans_adb
:installer
echo.
echo Branche le Quest 3 au PC avec un cable USB-C (mode developpeur active).
echo Mets le casque : si une fenetre demande d'autoriser le debogage USB, accepte.
echo En attente du casque...
"platform-tools\adb.exe" wait-for-device
echo Installation de %APK%
"platform-tools\adb.exe" install -r "%APK%"
if errorlevel 1 goto echec
echo.
echo C'est installe. Dans le casque : Bibliotheque, puis Sources inconnues, puis Asile Chambre 17.
pause
exit /b 0
:echec
echo.
echo L'installation a echoue. Verifie le cable, le mode developpeur, puis relance ce fichier.
pause
exit /b 1
:sans_apk
echo Aucun fichier .apk dans ce dossier.
echo Telecharge l'artefact "asile-chambre17-quest" sur GitHub et mets le fichier .apk ici.
pause
exit /b 1
:sans_adb
echo Le telechargement des outils Android a echoue. Verifie la connexion internet.
pause
exit /b 1
