; Installateur Windows de ASILE - Le Protocole 17 (chapitre 1 : la chambre 17).
; Un seul script pour les deux éditions PC :
;   ISCC.exe /DEdition=VR    /DSourceJeu=<dossier du jeu VR>    /DVersionJeu=0.1.0 /DSortie=<dossier> asile.iss
;   ISCC.exe /DEdition=Ecran /DSourceJeu=<dossier du jeu écran> /DVersionJeu=0.1.0 /DSortie=<dossier> asile.iss
; Testé avec Inno Setup 6.7.4.

#ifndef Edition
  #define Edition "VR"
#endif
#ifndef VersionJeu
  #define VersionJeu "0.1.0"
#endif
#ifndef SourceJeu
  #error Indiquer le dossier du jeu exporté avec /DSourceJeu=...
#endif
#ifndef Sortie
  #define Sortie "sortie"
#endif

#if Edition == "VR"
  #define IdApp "{{011E57F5-421D-437A-AD1D-4DA1AA19A4E2}"
  #define NomEdition "PC VR"
  #define Exe "ASILE_PC_VR.exe"
  #define Dossier "ASILE PC VR"
  #define Raccourci "ASILE (PC VR)"
  #define AncienExe "Asile_Chambre17.exe"
  #define AncienRaccourci "Asile - Chambre 17 (VR)"
  #define Lancer "Lancer le jeu maintenant (le Quest 3 doit être relié au PC)"
#else
  #define IdApp "{{46531E87-0B54-4F37-8DF1-844AFCE82802}"
  #define NomEdition "PC Écran"
  #define Exe "ASILE_PC_Ecran.exe"
  #define Dossier "ASILE PC Ecran"
  #define Raccourci "ASILE (PC Écran)"
  #define AncienExe "Asile_Chambre17_Ecran.exe"
  #define AncienRaccourci "Asile - Chambre 17 (écran)"
  #define Lancer "Lancer le jeu maintenant"
#endif

[Setup]
AppId={#IdApp}
AppName=ASILE - Le Protocole 17 ({#NomEdition})
AppVersion={#VersionJeu}
AppVerName=ASILE - Le Protocole 17 ({#NomEdition}) {#VersionJeu}
VersionInfoVersion={#VersionJeu}
VersionInfoDescription=Installation de ASILE - Le Protocole 17 ({#NomEdition})
DefaultDirName={autopf}\{#Dossier}
DefaultGroupName=ASILE
DisableProgramGroupPage=yes
DisableWelcomePage=no
DisableDirPage=no
DisableReadyPage=no
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#Sortie}
#if Edition == "VR"
OutputBaseFilename=Installer_ASILE_PC_VR
#else
OutputBaseFilename=Installer_ASILE_PC_Ecran
#endif
SetupIconFile=..\..\images\icone.ico
UninstallDisplayIcon={app}\{#Exe}
UninstallDisplayName=ASILE - Le Protocole 17 ({#NomEdition})
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern dark includetitlebar
WizardImageFile=images\grande_100.png,images\grande_150.png,images\grande_200.png
WizardSmallImageFile=images\petite_100.png,images\petite_150.png,images\petite_200.png
WizardBackImageFile=images\fond_100.png,images\fond_150.png,images\fond_200.png
ShowLanguageDialog=no

[Languages]
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"

[Messages]
WelcomeLabel1=Bienvenue dans ASILE%nLe Protocole 17
#if Edition == "VR"
WelcomeLabel2=Ce programme va installer ASILE (PC VR) : la version VR du chapitre 1, « La chambre 17 ».%n%nTu te réveilles enfermé dans une chambre d'hôpital psychiatrique, sans aucun souvenir. Fouille, observe, assemble les indices... et trouve comment sortir.%n%nPour jouer : un Meta Quest 3 relié au PC (Link ou Air Link), avec Meta Horizon Link ou SteamVR.
#else
WelcomeLabel2=Ce programme va installer ASILE (PC Écran) : la version écran du chapitre 1, « La chambre 17 », à jouer au clavier et à la souris, sans casque.%n%nTu te réveilles enfermé dans une chambre d'hôpital psychiatrique, sans aucun souvenir. Fouille, observe, assemble les indices... et trouve comment sortir.
#endif
FinishedHeadingLabel=ASILE est installé
FinishedLabel=Le jeu a été installé sur ton ordinateur. Tu peux le lancer avec le raccourci « {#Raccourci} ».%n%nLa partie est sauvegardée automatiquement après chaque étape.

[Tasks]
Name: "bureau"; Description: "Créer un raccourci sur le Bureau"; GroupDescription: "Raccourcis :"

[Files]
Source: "{#SourceJeu}\{#Exe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#SourceJeu}\libgodotopenxrvendors.dll"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#SourceJeu}\LISEZMOI.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#SourceJeu}\CREDITS.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#SourceJeu}\GODOT_COPYRIGHT.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#SourceJeu}\AUTRES_LICENCES.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "images\apercu_*.png"; Flags: dontcopy

[InstallDelete]
; Noms utilisés jusqu'à la version 5 : on les retire pour ne pas garder deux raccourcis.
Type: files; Name: "{app}\{#AncienExe}"
Type: files; Name: "{autoprograms}\{#AncienRaccourci}.lnk"
Type: files; Name: "{autodesktop}\{#AncienRaccourci}.lnk"

[Icons]
Name: "{autoprograms}\{#Raccourci}"; Filename: "{app}\{#Exe}"; WorkingDir: "{app}"
Name: "{autodesktop}\{#Raccourci}"; Filename: "{app}\{#Exe}"; WorkingDir: "{app}"; Tasks: bureau

[Run]
Filename: "{app}\{#Exe}"; WorkingDir: "{app}"; Description: "{#Lancer}"; Flags: nowait postinstall skipifsilent

[Code]
const
  NB_IMAGES = 6;

var
  PageApercu: TWizardPage;
  ImageApercu: TBitmapImage;
  LegendeApercu: TNewStaticText;
  BoutonAvant: TNewButton;
  BoutonApres: TNewButton;
  NumeroApercu: Integer;
  ImageInstallation: TBitmapImage;
  LegendeInstallation: TNewStaticText;
  NumeroInstallation: Integer;

function Legende(N: Integer): String;
begin
  case N of
    1: Result := 'La chambre 17. Tu te réveilles ici, sans aucun souvenir.';
    2: Result := 'Chaque meuble peut cacher quelque chose. Regarde partout.';
    3: Result := 'Ouvre, soulève, fouille : tout se prend en main.';
    4: Result := 'Les indices se lisent, se retournent, se rassemblent.';
    5: Result := 'La porte est fermée par un digicode. Trouve le code.';
    6: Result := 'Derrière la porte, un couloir qui n''attendait que toi.';
  else
    Result := '';
  end;
end;

function FichierImage(N: Integer): String;
begin
  Result := ExpandConstant('{tmp}\apercu_') + IntToStr(N) + '.png';
end;

procedure Afficher(Image: TBitmapImage; Texte: TNewStaticText; N: Integer);
begin
  Image.PngImage.LoadFromFile(FichierImage(N));
  Texte.Caption := IntToStr(N) + ' / ' + IntToStr(NB_IMAGES) + '   ' + Legende(N);
end;

procedure ImageSuivante(Sender: TObject);
begin
  NumeroApercu := NumeroApercu + 1;
  if NumeroApercu > NB_IMAGES then
    NumeroApercu := 1;
  Afficher(ImageApercu, LegendeApercu, NumeroApercu);
end;

procedure ImagePrecedente(Sender: TObject);
begin
  NumeroApercu := NumeroApercu - 1;
  if NumeroApercu < 1 then
    NumeroApercu := NB_IMAGES;
  Afficher(ImageApercu, LegendeApercu, NumeroApercu);
end;

procedure ImageCliquee(Sender: TObject);
begin
  ImageSuivante(Sender);
end;

procedure PlacerImage(Image: TBitmapImage; Gauche, Haut, LargeurMax, HauteurMax: Integer);
var
  L, H: Integer;
begin
  L := LargeurMax;
  H := (L * 9) div 16;
  if H > HauteurMax then
  begin
    H := HauteurMax;
    L := (H * 16) div 9;
  end;
  Image.Left := Gauche + (LargeurMax - L) div 2;
  Image.Top := Haut;
  Image.Width := L;
  Image.Height := H;
  Image.Stretch := True;
end;

procedure CreerPageApercu;
var
  Surface: TNewNotebookPage;
  HauteurBas: Integer;
begin
  PageApercu := CreateCustomPage(wpWelcome, 'Aperçu du jeu', 'Quelques images de la chambre 17. Clique sur l''image ou sur « Suivante » pour avancer.');
  Surface := PageApercu.Surface;
  HauteurBas := ScaleY(30);

  ImageApercu := TBitmapImage.Create(PageApercu);
  ImageApercu.Parent := Surface;
  PlacerImage(ImageApercu, 0, 0, Surface.Width, Surface.Height - HauteurBas - ScaleY(6));
  ImageApercu.OnClick := @ImageCliquee;
  ImageApercu.Cursor := crHand;

  BoutonAvant := TNewButton.Create(PageApercu);
  BoutonAvant.Parent := Surface;
  BoutonAvant.Caption := '< Précédente';
  BoutonAvant.Width := ScaleX(96);
  BoutonAvant.Height := ScaleY(24);
  BoutonAvant.Left := 0;
  BoutonAvant.Top := Surface.Height - BoutonAvant.Height;
  BoutonAvant.OnClick := @ImagePrecedente;

  BoutonApres := TNewButton.Create(PageApercu);
  BoutonApres.Parent := Surface;
  BoutonApres.Caption := 'Suivante >';
  BoutonApres.Width := ScaleX(96);
  BoutonApres.Height := ScaleY(24);
  BoutonApres.Left := Surface.Width - BoutonApres.Width;
  BoutonApres.Top := Surface.Height - BoutonApres.Height;
  BoutonApres.OnClick := @ImageSuivante;

  LegendeApercu := TNewStaticText.Create(PageApercu);
  LegendeApercu.Parent := Surface;
  LegendeApercu.AutoSize := False;
  LegendeApercu.WordWrap := True;
  LegendeApercu.Left := BoutonAvant.Width + ScaleX(10);
  LegendeApercu.Width := Surface.Width - 2 * (BoutonAvant.Width + ScaleX(10));
  LegendeApercu.Top := Surface.Height - HauteurBas;
  LegendeApercu.Height := HauteurBas;

  NumeroApercu := 1;
  Afficher(ImageApercu, LegendeApercu, NumeroApercu);
end;

procedure CreerDiaporamaInstallation;
var
  Page: TNewNotebookPage;
  Haut, HauteurTexte: Integer;
begin
  Page := WizardForm.InstallingPage;
  Haut := WizardForm.ProgressGauge.Top + WizardForm.ProgressGauge.Height + ScaleY(14);
  HauteurTexte := ScaleY(30);

  ImageInstallation := TBitmapImage.Create(WizardForm);
  ImageInstallation.Parent := Page;
  PlacerImage(ImageInstallation, WizardForm.ProgressGauge.Left, Haut, WizardForm.ProgressGauge.Width, Page.Height - Haut - HauteurTexte - ScaleY(4));

  LegendeInstallation := TNewStaticText.Create(WizardForm);
  LegendeInstallation.Parent := Page;
  LegendeInstallation.AutoSize := False;
  LegendeInstallation.WordWrap := True;
  LegendeInstallation.Left := ImageInstallation.Left;
  LegendeInstallation.Width := ImageInstallation.Width;
  LegendeInstallation.Top := ImageInstallation.Top + ImageInstallation.Height + ScaleY(4);
  LegendeInstallation.Height := HauteurTexte;

  NumeroInstallation := 1;
  Afficher(ImageInstallation, LegendeInstallation, NumeroInstallation);
end;

procedure InitializeWizard;
var
  I: Integer;
begin
  for I := 1 to NB_IMAGES do
    ExtractTemporaryFile('apercu_' + IntToStr(I) + '.png');
  CreerPageApercu;
  CreerDiaporamaInstallation;
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  { Entrée doit toujours passer à la page suivante, pas changer d'image. }
  if CurPageID = PageApercu.ID then
    WizardForm.ActiveControl := WizardForm.NextButton;
end;

procedure CurInstallProgressChanged(CurProgress, MaxProgress: Integer);
var
  N: Integer;
begin
  if MaxProgress <= 0 then
    Exit;
  N := 1 + (CurProgress * NB_IMAGES) div (MaxProgress + 1);
  if N > NB_IMAGES then
    N := NB_IMAGES;
  if N <> NumeroInstallation then
  begin
    NumeroInstallation := N;
    Afficher(ImageInstallation, LegendeInstallation, N);
  end;
end;
