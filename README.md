# ASILE — Le Protocole 17 · Chapitre 1 : la chambre 17 · Chapitre 2 : l'aile abandonnée

Escape game horrifique en réalité virtuelle pour **Meta Quest 3**, en trois versions :

| Version | Installateur | Jeu | Pour |
|---|---|---|---|
| **PC VR** | `Installer_ASILE_PC_VR.exe` | `ASILE_PC_VR.exe` | PC Windows + Quest 3 relié par Link / Air Link (ou SteamVR) |
| **PC Écran** | `Installer_ASILE_PC_Ecran.exe` | `ASILE_PC_Ecran.exe` | PC Windows, clavier et souris ou manette, sans casque |
| **Quest** | (par câble, `5_installer_sur_le_quest.bat`) | `ASILE_Quest.apk` | Quest 3 tout seul, version plus légère |

Raccourcis Windows : « ASILE (PC VR) » et « ASILE (PC Écran) ». Dans le casque : « ASILE ».
La version PC Écran n'active jamais la VR (fonction d'export `ecran`, `xr/openxr/enabled.ecran=false`).

La **chambre 17** (chapitre 1) et **l'aile abandonnée** (chapitre 2) se jouent en entier. On entre dans l'aile après être sorti de la chambre (bouton « Continuer : chapitre 2, l'aile abandonnée » sur l'écran de fin). Le chapitre 2 a huit énigmes (E09 à E16), quatre preuves et quatre gags facultatifs, et son propre rapport. **Les archives interdites** (chapitre 3) se jouent aussi en entier : huit énigmes (E17 à E24), quatre preuves, quatre gags, quatre annonces parlées et un rapport. Le chapitre 4 n'existe pas encore.

## Compilation

Chaque envoi sur GitHub lance la compilation automatique (onglet **Actions**) :

1. import du projet avec Godot 4.7.2 ;
2. tests automatiques de la chambre, une centaine (les jeux PC ne sont pas fabriqués si un test échoue ; le journal `tests.log` est joint) ;
3. export Windows VR et Windows écran (`.exe`), puis les deux installateurs (Inno Setup 6.7.4, sur un serveur Windows) ;
4. en parallèle, export Quest 3 (`.apk`, plugin Meta OpenXR 5.2.1) ;
5. des artefacts à télécharger, gardés 7 jours :
   `asile-1-installateurs-pc`, `asile-2-pc-vr-et-outils` (avec les `.bat`),
   `asile-3-pc-ecran`, `asile-4-quest`
   et `asile-5-journal-tests` (toujours envoyé, même si un test échoue).

L'artefact `asile-2-pc-vr-et-outils` contient aussi les fichiers `.bat` de test (voir `outils/windows/LISEZMOI.txt`).

## Choix techniques

- **Godot 4.7.2** (gratuit, compilable sans licence sur GitHub Actions) avec **OpenXR**.
- PC : rendu Forward+ (ombres douces, occlusion ambiante, poussière dans la lumière ; sur écran en plus : brouillard volumétrique, lumière qui rebondit (SSIL) et reflets des flaques (SSR)), Vulkan.
- Quest 3 : rendu Mobile, fovéation dynamique, 72 Hz, une seule ombre dynamique.
- Physique Jolt. Décor statique regroupé en quelques maillages (peu d'appels de rendu).
- Textures, sons et décor générés par le code : le dépôt pèse environ 6 Mo, surtout à cause des images du logo et des installateurs.
- Meubles et décor en 3D : lit, matelas, couverture, oreiller, table de nuit, tiroirs, armoire, vêtements, lavabo, bureau, chaise (v7), puis porte et huisserie, fenêtre et grille, radiateur, poubelle, lampe de chevet, horloge et aiguilles, tableau, panneau électrique (cache, vis, logement du fusible), digicode et touches, haut-parleur, réglette du néon (v8). Modèles faits par le projet avec Blender, sans droits tiers. Petits objets à prendre (v13) : pile AA, clé à étiquette, tournevis cruciforme, cartouche fusible, lampe UV, cartons, petite boîte, flacons de pharmacie, livres, carnet, gobelet émaillé, serviette, linge plié, papier froissé. Gags (v14) : plateau repas, bol, ragoût, flaque et grosse boîte d'archives ; puis (v16) croisillons du robinet, boîtier et bouton d'appel de l'infirmière, poulet en caoutchouc. Le script `outils/modeles/meubles.py` les fabrique dans `modeles/meubles.glb` (58 modèles, environ 84 000 triangles, mêmes cotes que le plan). Dans le jeu, leurs matériaux sont remplacés par les matériaux usés de `fab.gd`. Les collisions et les énigmes ne dépendent pas des modèles.
- Signature de l'APK : une clé jetable est créée par `keytool` à chaque compilation, puis effacée. Rien n'est stocké (ni dans le dépôt, ni dans les secrets GitHub). Chaque `.apk` a donc sa propre signature : il faut désinstaller l'ancienne version avant d'installer la nouvelle (`5_installer_sur_le_quest.bat` le propose). Une clé permanente sera nécessaire plus tard pour le Play Store ou des mises à jour sans désinstaller.
- Sons (v9) : pluie dehors et sur la vitre, orage (éclairs doux à la fenêtre, aucun flash en mode sans clignotement, puis tonnerre), quatre bruits de pas sur le carrelage, radiateur qui cogne, porte métallique qui grince, pas et porte au loin dans le couloir. Le couloir s'entend étouffé tant que la porte de la chambre est fermée (bus audio « Couloir » avec filtre passe-bas). Pour les gags (v14) : haut-le-cœur et éclaboussure, choc de la boîte, boîte qui tombe, sifflement d'oreille, mouches. Pour les gags (v16) : sonnette d'appel (et sonnette cassée), tuyaux qui cognent et crachotent, filet d'eau du robinet, couinement du poulet. Pour la fin du chapitre (v19) : sirène du couloir (klaxon en boucle) et verrous de la sortie de secours. Tous ces sons sont synthétisés par `outils/sons/sons.py` (numpy, scipy, ffmpeg), sans enregistrement ni droits tiers.
- Gestes à la main en VR (v10) : on serre la poignée près d'une pièce et elle suit la main. Tiroirs sur leur glissière, portes de l'armoire, cache du panneau et porte de la chambre autour de leur charnière, matelas soulevé par le bord, tableau et horloge soulevés de leur clou. En lâchant, la pièce finit sa course vers l'état le plus proche. Les vis se dévissent au poignet : la pointe du tournevis dans la vis, on tourne dans le sens inverse des aiguilles d'une montre, par petits coups comme un cliquet (un tour complet par vis). Le gant a des doigts en deux phalanges qui se plient avec la poignée et la gâchette. La gâchette à distance garde son action habituelle (aide pour jouer assis), et la version PC Écran ne change pas.
- Réglage des mains VR (v17) : dans le casque, menu, onglet « Confort », bouton « Régler les mains ». Boutons − et + pour avancer, monter, écarter, incliner, tourner et agrandir le gant, plier les doigts au repos et serrés, et changer la distance de prise. On peut aussi inverser le sens pour dévisser et montrer les points de prise (jaune : objets, vert : poignées, bleu : bout de l'index). Le gant et les points de prise bougent tout de suite ; les deux mains sont réglées en miroir. Les valeurs sont gardées dans les réglages, et la page affiche un code court (par exemple `MAINS a0 h0 e0 i0 r0 t100 d18 s80 p10 v0`) à envoyer pour en faire les valeurs de départ. Fermer le menu pour essayer, il se rouvre sur cette page.
- Manette sur PC Écran (v18) : stick gauche pour marcher, stick droit pour regarder, A ou gâchette droite pour prendre / utiliser, X pour utiliser l'objet tenu, Y pour lire, B pour lâcher, LB maintenu pour tourner l'objet, Select pour le carnet, Start pour le menu. Dans les menus : croix ou stick, A, B, LB / RB pour les onglets ; le bouton choisi a un cadre doré. Les aides à l'écran passent toutes seules du clavier à la manette. Réglages : sensibilité (commune avec la souris) et « inverser haut / bas ». La manette vibre pendant les gags. Tout est dans `manette.gd`, `joueur_pc.gd` et `interface_pc.gd`.
- Aide à la visée (v18) : sur PC comme en VR, un petit objet à prendre (clé, pile, fusible...) est visé même si le rayon passe à moins de 3 cm de lui, jamais à travers un mur ou un meuble (`Interaction.viser`). En VR, le chiffre du digicode se tape quand le bout de l'index visible touche la touche (il suit le pli du doigt et les réglages des mains).
- Voix de l'interphone (v11) : synthèse SVOX Pico (licence Apache 2.0) passée dans un filtre de vieux haut-parleur de couloir (bande étroite, légère saturation, écho du couloir, grésillement au début et à la fin). Le script `outils/sons/voix.py` la fabrique dans `audio/voix_patient17.ogg`. L'ancienne voix (MBROLA fr1, licence non commerciale) n'est plus utilisée. Les trois réponses à la sonnette (v16) sont faites de la même façon (`voix.py appels`, fichiers `audio/voix_appel_1.ogg` à `_3`), l'annonce d'alerte de la fin du chapitre (v19) aussi (`voix.py alerte`, fichier `audio/voix_alerte.ogg`).
- Bruits des chocs (v15) : chaque objet sonne selon sa matière quand il tombe ou cogne (métal, verre, carton, livre, papier, tissu, plastique, chaise), trois variantes par matière tirées au hasard. Le volume suit la vitesse du choc : un objet posé doucement ne fait pas de bruit, un objet lâché de haut s'entend fort ; les petits objets sonnent plus aigu. Sons synthétisés par `outils/sons/sons.py` (`sfx_impact_*`).
- Gags (v14) : un repas douteux sur le bureau (ragoût gris, mouches). Le manger (touche F sur PC, A / X ou bol porté à la bouche en VR) fait vomir : voile vert, haut-le-cœur, flaque par terre devant le joueur. Une grosse boîte « LOURD / NE PAS TIRER » sur l'armoire : la tirer (E sur PC, à la main en VR) la fait tomber sur la tête, le joueur est sonné 5 secondes (voile noir, étoiles, sifflement d'oreille, sons étouffés, déplacements bloqués). En VR la vue ne bouge jamais et le voile ne clignote pas en mode sans clignotement ; sur PC la vue se penche un peu. Le bol vide, la flaque et la boîte au sol sont gardés dans la sauvegarde. Tout est dans `chambre.gd` (le décor) et `malaise.gd` (ce que ressent le joueur).
- Gags (v16) : une sonnette « APPEL INFIRMIÈRE » près du lit. Les trois premiers appels ont une réponse de plus en plus agacée à l'interphone, le quatrième casse la sonnette (elle ne marche plus, gardé dans la sauvegarde). Avant la fin de l'introduction, personne ne répond et l'appel ne compte pas. Le robinet du lavabo : la première fois, les tuyaux cognent, l'eau crachote et sort brune, puis devient presque claire. Un poulet en caoutchouc sur le radiateur : on le presse (F sur PC, A / X ou gâchette en VR) et il couine, il couine aussi quand il tombe. Aucun de ces gags ne compte pour les énigmes.
- Bêtises (v19) : chaque gag trouvé est une « bêtise » notée dans le dossier du patient (ragoût goûté, boîte tirée, sonnette cassée, eau rouillée, poulet pressé : 5 en tout). Un petit message l'annonce quelques secondes après le gag, sans couper le message du gag. Le carnet montre alors la rubrique « Bêtises : n sur 5 » avec la liste. Les bêtises sont gardées dans la sauvegarde (clé `betises`) ; pour une partie commencée avant la v19, elles sont retrouvées d'après l'état de la chambre (sauf le poulet).
- Fin du chapitre (v19) : au fond du couloir, une sortie de secours (porte double, enseigne verte « SORTIE »). Quand le joueur passe le seuil de la chambre, la sirène part, la lumière rouge du couloir bat lentement (une fois toutes les 1,6 s, jamais d'éclair ; fixe en mode sans clignotement) et le haut-parleur annonce : « Attention. Le patient numéro 17 a quitté sa chambre. Fermeture de toutes les issues. » Le joueur peut encore marcher. À la fin de l'annonce, un lourd verrou claque, l'enseigne passe au rouge « CONDAMNÉE », le joueur est arrêté et l'écran passe au noir (les sous-titres restent lisibles). Puis l'écran « Chapitre 1 terminé » affiche le rapport de sortie du patient 17 : durée du séjour (le temps passé dans les menus n'est pas compté ; clé `duree` de la sauvegarde), aides demandées, preuves trouvées sur 4, bêtises sur 5 et l'avis du personnel, qui change selon les bêtises et les preuves. En VR, le panneau des écrans d'accueil et de fin a la même marge au-dessus du titre et sous le dernier bouton, et l'annonce de la suite est détachée du rapport. Tout est dans `fin.gd` (le déroulement), `chambre.gd` (couloir, sirène, sortie) et `jeu.gd` (bêtises, durée, rapport).
- Corrections de l'audit n°4 (v20) :
  - Porte et fin du chapitre : le passage ne se libère que lorsque le vantail a assez tourné (80° sur 95°, voir `Chambre.passage_libre`) ; avant, on ne traverse pas la porte et le couloir n'est pas une destination de téléportation. La fin se déclenche partout dans le couloir, donc aussi après une téléportation au fond. La téléportation revérifie sa destination au moment où le stick est relâché.
  - Une seule règle dit si le monde répond au joueur (`Interaction.monde_actif`) : rien pendant un menu, une lecture, un écran, ni quand le joueur est arrêté (sonné par la grosse boîte, issues verrouillées). Elle sert aux mains VR, au clavier, à la souris et à la manette. Un geste interrompu remet la pièce comme elle était, sans rien déclencher.
  - En VR, la main ne prend plus rien à travers un mur, une porte ou un tiroir fermé (il faut un chemin libre depuis la main ou depuis les yeux), et un objet peut passer d'une main à l'autre.
  - Sauvegarde : chaque valeur est vérifiée (types, nombres finis, positions dans la chambre) et un fichier abîmé est refusé au profit de la copie précédente ; des drapeaux qui se contredisent sont ramenés à l'état le plus prudent ; un objet essentiel ne peut ni se perdre ni exister en double. Les réglages sont ramenés dans leurs bornes (`Jeu.BORNES`, les mêmes que dans les menus). Les anciennes sauvegardes restent lisibles.
  - Le rapport de sortie est figé quand le joueur passe le seuil (clé `bilan` de la sauvegarde) : ce qui se passe ensuite dans le couloir ne le change plus, et la partie reprise affiche le même.
  - Les vis à moitié dévissées (clé `progres_vis`), les gags interrompus (la flaque et la boîte sont retenues dès le début du gag) et le nombre de pressions sur le poulet (clé `couics`) sont gardés dans la sauvegarde.
  - Les sous-titres s'effacent d'après le temps réel (la voix ne s'arrête pas pendant un menu). La durée du séjour compte le temps passé à lire un papier, pas le temps passé dans le carnet ou les menus. Au verrouillage des issues, le carnet ou la lecture ouverts se ferment.
  - Manette : les boutons maintenus et la gâchette droite sont relus à chaque image (plus de bouton « resté enfoncé » après un menu), la gâchette doit être nettement relâchée avant de compter à nouveau, et une seule manette pilote le jeu à la fois (la dernière utilisée).
  - Mesures : les images par seconde sont le nombre d'images divisé par la durée réelle de la fenêtre, « N/A » veut dire « non mesuré », et trois colonnes sont ajoutées à la fin du fichier (`image_p99_ms`, `images_lentes`, `fenetre_s`). Ce sont les chiffres du jeu : les images vraiment montrées par le casque se lisent dans les outils du casque.
  - Confort : réglage « Malaises adoucis » (voile léger, pas de vue qui penche sur écran, vibrations faibles, étourdissement plus court). Les gags restent et comptent toujours comme bêtises.
- Photographie (v20) : la photo « 17 — avant » montre la vraie chambre, rangée, repeinte et éclairée par le jour, avec un ton sépia. Les deux images (`textures/photo_avant.png` et `textures/photo_avant_b.png`) sont fabriquées par `captures.gd` (option `--photos`) ; la seconde ne diffère que par la toile du tableau, devenue noire. Rien de ce qui sert aux énigmes n'est dans le cadre. Sans ces fichiers, `photo.gd` dessine une image simple, comme avant.
- Campagne à plusieurs chapitres (v21) : `Jeu.chapitre` (1 ou 2), `Jeu.chapitre_ouvert`, `Jeu.changer_chapitre`, `Jeu.recommencer_chapitre`.
  - Fichier de sauvegarde : la chambre 17 reste à la racine, exactement comme avant (les sauvegardes des versions précédentes se lisent sans changement, et une chambre déjà terminée ouvre le chapitre 2). La campagne est rangée sous la clé `campagne` : `chapitre` (en cours), `ouvert` (plus haut chapitre ouvert) et `aile` (l'état de l'aile, au même format qu'un chapitre). Tout est vérifié à la lecture ; un fichier incohérent est refusé et la copie précédente est proposée.
  - Chaque chapitre garde son propre état (drapeaux, carnet, durée, objets, rapport). Passer de l'un à l'autre demande une confirmation (menu Partie) et ne perd rien. « Recommencer » ne remet à zéro que le chapitre en cours ; « Nouvelle partie » (écran d'accueil) remet tout à zéro.
  - `principal.gd` construit le décor du chapitre en cours (`Chambre` ou `Aile`) et recharge la scène quand on change de chapitre.
- L'aile abandonnée (v21, `scripts/aile.gd`) : couloir rouge du chapitre 1 (sortie condamnée, porte de la chambre 17 refermée), porte latérale qui se déverrouille à l'arrivée, couloir principal, poste des infirmiers, chambres 16 et 18, sanitaires, local technique verrouillé (lecteur de badge), deux portes condamnées, grille des archives fermée.
  - Plan : repère de la chambre 17. Les pièces du nord sont décalées de 1,6 m vers l'est par rapport au plan de conception, qui les faisait recouvrir la chambre 17.
  - Un lot de décor et une couche de rendu par lieu (`Aile.ZONES`, `Aile.COUCHES`) : chaque lampe n'éclaire que son lieu et chaque maillage ne reçoit que quelques lampes (important sur le Quest). Les murs ont une face par côté.
  - Règles de déplacement : `Aile.destination_permise` (téléportation : jamais derrière une porte fermée ni derrière la grille), `Aile.dans_limites` (objets), `Aile.nom_zone` (mesures).
  - Voix d'arrivée : `audio/voix_aile.ogg` (`voix.py aile`).
- Énigmes de l'aile (v22, `scripts/aile_enigmes.gd`, classe `EnigmesAile`) :
  - E09 tiroir de la table de nuit de la chambre 16 : clé du casier 2 (K21). E10 casier 2 du poste : badge SERVICE B (B21). E11 fiche des sanitaires (triangle, cercle, carré), boîte de maintenance à trois molettes de la chambre 18 : badge MAINTENANCE (B22). E12 lecteur du local technique (B22). E13 tableau : modules M21 à M23 dans les logements repérés par une forme, puis MARCHE : le courant revient (la lumière monte en 3 s, sans éclair). E14 standard du poste : cordon C21 entre POSTE et ARCHIVES, puis LIAISON. E15 lecteur de la grille (B21, après courant et liaison). E16 franchir le seuil des archives : fin du chapitre.
  - Deux pistes se mènent dans l'ordre que l'on veut (badge de service ; courant et liaison). Un mauvais objet est refusé sans être perdu, chaque refus dit ce qui manque, le cordon se débranche tant que la liaison n'est pas validée, les badges servent sans disparaître.
  - Sauvegarde : drapeaux `tiroir16_ouvert`, `casier_ouvert`, `fiche_lue`, `boite_ouverte`, `local_ouvert`, `module_1` à `module_3`, `courant`, `liaison`, `grille_ouverte`, `chapitre_3` ; état des molettes, des prises et des tiroirs dans `room_state`. Des drapeaux qui se contredisent sont ramenés à l'état le plus prudent.
  - Aides graduées de l'aile : `Jeu.AIDES_AILE` (trois niveaux par énigme). Fin : `Aile.franchir_seuil`, `principal._fin_aile`, écran « Chapitre 2 terminé » avec le rapport d'exploration (durée, aides, avis), chapitre 3 annoncé.
  - Voix : `audio/voix_liaison.ogg` (`voix.py liaison`) et `audio/voix_archives.ogg` (`voix.py archives`).
  - Images de contrôle : `--captures=dossier --chapitre=2` (les lieux, puis les énigmes e01 à e16 ; `--enigmes` pour les énigmes seules). Tests : groupe `enigmes`.
- Preuves, gags et décor de l'aile (v23, `scripts/aile_extras.gd`, classe `ExtrasAile`) : rien ici ne bloque la progression.
  - Preuves (`Jeu.PREUVES_AILE`) : P21 liste des lits (bureau du poste), P22 cassette « 03:17 » (valise de la chambre 18, à écouter sur le magnétophone du poste une fois le courant revenu ; le texte s'affiche toujours), P23 deux photographies de la chambre 18 (cadre au mur et enveloppe sur le lit : la preuve est notée quand les deux ont été vues), P24 bon de transfert (local technique).
  - Gags (`Jeu.BETISES_AILE`) : tampon ABSENT sur la feuille de service (six marques au plus), distributeur de gobelets (trois gobelets au plus), chasse d'eau solennelle (moins forte avec « Malaises adoucis »), combiné du standard hors liaison (jamais par-dessus la voix de la liaison).
  - Décor : tasse de café qui fume encore (vapeur coupée à plus de 5 m), valises, miroirs, affiche du règlement, toilettes ; lumière un peu plus chaude au poste quand le courant revient.
  - Rapport d'exploration : durée, aides, preuves sur 4, bêtises sur 4, avis du personnel.
  - Sons : `sfx_imprimante`, `sfx_chasse`, `sfx_tampon`, `sfx_distributeur` (`sons.py`), `voix_combine` et `voix_cassette` (`voix.py combine`, `voix.py cassette` : la voix française de Pico descendue et ralentie pour faire une voix d'homme fatigué sur une vieille bande).
  - Sauvegarde : seuls les objets essentiels gardent leur place exacte ; le nombre de coups de tampon et de gobelets sortis est gardé dans `room_state`. Images de contrôle x01 à x11 (`--extras` pour elles seules). Tests : groupe `extras`.
  - Gestes à la main dans l'aile (v29), `EnigmesAile._gestes` : les deux tiroirs de la chambre 16 se tirent, la porte du casier 2 se pousse et se tire une fois la clé utilisée, le couvercle de la boîte se soulève quand les trois molettes sont bonnes, les molettes se tournent au poignet (`Geste.Type.CRANS` : un cran tous les 40 degrés, dans les deux sens, `sur_cran`, `sur_tourne`). Un geste peut garder sa valeur ailleurs que dans une propriété (`Geste.lire`, `Geste.ecrire`). Les clics et la gâchette à distance gardent leur action. Cordon C21 : un bout branché, le cordon pend entre la prise et le bout libre (`cable_libre`) ; tiré à plus de `LONGUEUR_CORDON` (2,5 m), il se débranche (`_arracher`).
  - Anomalie de la chambre 18 (v29), `ExtrasAile.anomalie` : après le retour du courant, la chaise change de place une seule fois, quand le joueur n'est pas dans la chambre et ne la regarde pas (`placer_chaise`, drapeaux `anomalie_18` et `anomalie_18_vue`, note N2A au carnet). Facultatif, rien n'en dépend.
  - Images de contrôle y01 à y05 (`--gestes` pour elles seules). Tests : groupe `gestes_aile`.
- Audit n°5 (v24) : protection de la partie et fiabilité de l'aile.
  - Aucune écriture avant d'avoir choisi : `Jeu.session_ouverte` est faux au lancement et ne devient vrai qu'avec « Continuer » (`appliquer_donnees`) ou « Nouvelle partie » (`nouvelle_partie`). Tant qu'il est faux, `sauvegarder()` et la sauvegarde automatique n'écrivent rien ; « Quitter » passe par `Jeu.sauvegarder_en_quittant()`. Quitter depuis l'accueil, même avec une sauvegarde illisible, ne touche ni au fichier ni à sa copie.
  - Transitions : `Jeu.detacher_decor()` avant d'écrire un chapitre neuf (recommencer, nouvelle partie depuis l'aile, changement de chapitre) : rien du décor qui va être détruit n'entre dans le fichier. `Jeu.changer_chapitre` revient en arrière et renvoie faux si l'écriture échoue ; le jeu le dit et reste dans le chapitre en cours. L'option `--chapitre=N` n'agit plus que pour les tests et les captures.
  - Aides de l'aile d'après ce qui est réellement ouvert et pris (étapes `E10b` et `E11b` : casier ou boîte déjà ouverts, badge à prendre).
  - `Aile.dans_meuble_ferme` : les mains VR ne prennent rien dans le tiroir, le casier 2 ou la boîte tant qu'ils ne sont pas assez ouverts. Le tiroir du bas demande la sauvegarde.
  - Fin du chapitre 2 : `Aile.arreter_narration()` fait taire cassette, standard et chasse d'eau au seuil des archives ; pendant la scène de fin, les gags ne relancent aucun son.
  - Tampon : il faut le relever de la feuille avant un nouveau coup. Mesures : les zéros sont écartés avant la médiane du temps GPU. Tests : groupe `audit5`.
- Audit n°6 (v25) : pannes d'écriture, prise, réceptions, sons.
  - Candidats : nouvelle partie, recommencer et changement de chapitre préparent d'abord le fichier à écrire (`Jeu.candidat_nouvelle_partie`, `candidat_recommencer`, `candidat_chapitre`) sans rien changer à la partie en cours. `Jeu.engager(candidat)` l'écrit puis seulement l'applique. En cas d'échec, la partie, le décor, le chrono et les deux fichiers restent tels quels, et la scène principale propose « Réessayer » ou « Annuler ». Une seule écriture avant le rechargement de la scène (la partie neuve reprend par `reprise_directe`).
  - Quitter : `Jeu.sauvegarder_pour_quitter()` renvoie « aucune » (accueil : on quitte sans écrire), « ok » ou « echec ». En cas d'échec : « Réessayer », « Rester dans le jeu » ou « Quitter sans sauvegarder ». Fermer la fenêtre passe par le même chemin ; une mise en veille (casque) tente une écriture.
  - Sauvegarde automatique : après un échec, nouveaux essais espacés (`Jeu.DELAIS_ESSAI` : 5, 15, 45, 120 s), puis attente de la prochaine étape. `Jeu.etat_sauvegarde()` (« ok », « attente », « erreur ») est affiché dans le menu, onglet « Partie ».
  - Prise : `Objet.peut_etre_saisi()` refuse tout objet enfermé dans un meuble encore fermé (`Objet.enferme()`), pour la main VR de près, le rayon VR, la souris et la manette.
  - Réceptions en VR : `MainVR.reception_du_bon_cote` (`Interaction.chemin_libre`) : un logement ne prend l'objet tenu que s'il n'y a pas de cloison entre lui et la tête du joueur.
  - Sons : `Sons.jouer` renvoie un jeton, `Sons.arreter(jeton)` coupe ce son-là seulement, `Sons.arreter_ponctuels()` avant de reconstruire un décor. Au seuil des archives, les sons des gags sont coupés ; tampon et distributeur ne font plus rien pendant la scène de fin.
  - Le combiné répond aussi après la liaison (la bêtise ne peut plus être manquée). Tests : groupe `audit6`, avec la vraie scène principale (`PrincipalEssai`).
- Chapitre 3 « Les archives interdites » (v26 : les lieux et la campagne à trois chapitres ; v27 : les énigmes E17 à E24 et la fin du chapitre ; v28 : les deux états de la salle de consultation, les preuves, les gags et les voix).
  - Campagne : `Jeu.CHAPITRES = 3`. Tables par chapitre `Jeu.CLES_BLOC` (où est rangé son état dans le fichier : `campagne.aile`, `campagne.archives`), `Jeu.FINS` (drapeau de fin : `chapitre_2`, `chapitre_3`, `chapitre_4`), `Jeu.DEPARTS`. Finir l'aile ouvre le chapitre 3 ; une sauvegarde d'avant la v26 où l'aile est terminée l'ouvre aussi, sans rien rejouer.
  - `scripts/archives.gd` (classe `Archives`, même contrat que `Aile`) : sas derrière la grille, couloir, réception, salle des dossiers, administration, salle audio, salle de consultation, vestibule du niveau -1 (porte verrouillée, lecteur de badge). `ZONES`, `COUCHES`, `PORTES`, `destination_permise`, `dans_limites`, `nom_zone`. On ne repasse pas la grille : le retour au chapitre 2 se fait par le menu, onglet « Partie ».
  - Entrée : bouton « Continuer : chapitre 3, les archives interdites » sur l'écran de fin de l'aile. Le menu « Partie » propose tous les chapitres ouverts.
  - Énigmes (v27), `scripts/archives_enigmes.gd` (classe `EnigmesArchives`) : ticket T31 et catalogue (`inserer_ticket`, `rechercher`), casiers R2, S4, T1 (`ouvrir_casier`), table de comparaison à trois supports (`placer_dossier`, `retirer_dossier`, `comparer`), cassette C31 et lecteur de bandes (`inserer_cassette`, `ejecter_cassette`, `lecture`), appareil de consultation (`inserer_console`, `consulter`, `regler_phase`, `relever`), armoire à code 2406 (`inserer_trace`, `appuyer_touche`, `ouvrir_armoire`), porte du niveau -1 (`ouvrir_porte`). Drapeaux `a3_ticket`, `a3_catalogue`, `a3_d31` à `a3_d33`, `a3_comparaison`, `a3_rapport`, `a3_cassette`, `a3_bande_lue`, `a3_consultation`, `a3_trace`, `a3_trace_prise`, `a3_armoire`, `a3_badge`, `a3_porte`, `chapitre_4`. État des pièces : `ticket_insere`, `casiers`, `supports`, `tiroir_audio`, `lecteur_audio`, `lecteur_rapport`, `lecteur_bande`, `phase`, `trace_inseree`. Tout ce qui est posé ou inséré se reprend tant que l'étape n'est pas validée ; le code en cours de saisie n'est pas sauvegardé.
  - Aides `Jeu.AIDES_ARCHIVES` (E17 à E24 et variantes b, c), `Jeu._etape_archives`, `Jeu.texte_aide`. Fin : `Archives.franchir_seuil` puis `Principal._fin_archives` et `_ecran_fin_archives`. Aucun chapitre 4 n'est ouvert.
  - Images de contrôle : `-- --ecran --captures=dossier --chapitre=3` (v01 à v12, le plan vu de dessus, les preuves, les gags et la salle de consultation h01 à h15, puis les énigmes g01 à g20 ; `--enigmes` : les énigmes seules ; `--extras` : les images h seules). Tests : groupes `archives`, `archives_enigmes` et `archives_extras`.
  - Preuves, gags et décor (v28), `scripts/archives_extras.gd` (classe `ExtrasArchives`) : preuves P31 à P34 (`Jeu.PREUVES_ARCHIVES` ; registre de rectification, négatif et tirage à lire tous les deux, note interne, plan de transfert), gags (`Jeu.BETISES_ARCHIVES` : photocopieur `copier` limité à trois feuilles, machine à écrire `taper`, chaise `tourner_chaise`, tiroir `ouvrir_trombones`), accessoires de la salle de consultation (portrait, horloge, registre, planning) échangés par `montrer_phase(avant)` pendant que la lampe baisse. État des pièces en plus : `copies`, `mots`, `tiroir_trombones`. Les gags ne répondent plus après la fin du chapitre.
  - Voix (v28) : `audio/voix_archives_intro.ogg`, `voix_bande04.ogg`, `voix_consultation.ogg`, `voix_niveau_moins1.ogg`, refaites par `outils/sons/voix.py archives_intro`, `bande04`, `consultation`, `niveau`. La bande 04 a la voix grave et lente de la cassette du chapitre 2 ; le jeu ne dit jamais à qui elle appartient.
- Audit n°7 (v30) : rappel des objets des archives, meubles refermables, cordon, AVANT/APRÈS, chaise de la chambre 18.
  - Rappel : les huit objets des archives (T31, D31–D33, R31, C31, TR31, B31) sont dans `Jeu.ORDRE_RAPPEL`. Leurs points de récupération sont à hauteur de main : dossiers sur la table de comparaison (`_ancre_support`), trace reprise et badge sur le bureau de l'administration (`EnigmesArchives.ANCRE_TRACE_REPRISE`, `ANCRE_BADGE`), plus rien par terre.
  - Casier 2 et boîte de maintenance : l'accès au contenu suit l'angle réel de la porte ou du couvercle (`EnigmesAile.degage_selon_angle` : dégagé à 60°, refermé sous 50°), à chaque image, animation ou geste interrompu compris. Une fois déverrouillés, ils s'ouvrent et se ferment aussi au clic et à la gâchette (`basculer_casier`, `basculer_couvercle`). La fermeture à la main est sauvegardée (`room_state` : `casier_ferme`, `boite_fermee` ; absent = ouverts, comme avant la v30) ; ils ne se reverrouillent jamais.
  - Cordon C21 : un bout branché, il ne se débranche que s'il reste plus de `LONGUEUR_CORDON` loin de sa prise pendant `DUREE_ARRACHEMENT` (0,15 s) ; à la reprise, s'il est hors de portée de sa prise, il revient sur sa tablette sans se débrancher (`garder_cordon_a_portee`).
  - Salle de consultation : `phase_avant` est la phase demandée (sauvegardée), `phase_appliquee_avant` celle que montre la salle. Plaque, accessoires et couleur changent ensemble au creux de la transition (`_appliquer_phase`) ; RELEVER attend la phase AVANT appliquée. Plusieurs bascules rapides : la dernière demande gagne. Avec « sans clignotement », la salle change d'un coup.
  - Chaise de la chambre 18 : la nouvelle place est vérifiée par une requête physique (objets, même longs, et corps du joueur à moins de 60 cm ou dans la chambre, même au seuil) ; dans le doute, elle attend. La note N2A n'est ajoutée que quand on regarde vraiment la chaise.
  - Gestes VR : une poignée ne se saisit que si on la voit de la tête (`Geste.visible_depuis`, pas à travers un mur) ; manette plus suivie (`MainVR.suivi_present`) : la pièce tenue revient sans rien déclencher ; molette : au plus 60° comptés par image (`SAUT_MAX_CRANS`).
  - Fichiers : un document ne peut plus être « pris » avant d'exister (dossiers avant le catalogue, rapport, trace, badge) ; la cassette n'est dans le lecteur que si elle a été prise.
  - Sons des gags : seuls les jetons des sons en cours sont gardés. Les « 4 ObjectDB instances leaked » de la CI venaient de deux `FauxPrincipal` des tests jamais libérés (corrigé dans `tests.gd`).
  - Images de contrôle z01 à z06 (`--chapitre=3 --audit7`) et z07, z08 (`--chapitre=2 --audit7`). Tests : groupe `audit7` (X01–X35, dont 20 tours chambre 17 → aile → archives avec relevé des objets, nœuds et ressources).
- Crédits et licences (v11) : `licences/CREDITS.txt`, `licences/GODOT_COPYRIGHT.txt` (licence MIT de Godot et composants tiers du moteur, tirée du moteur par `outils/licences/extraire.gd`) et `licences/AUTRES_LICENCES.txt` (greffon OpenXR, chargeurs OpenXR, voix, polices). Ils sont copiés à côté des jeux PC, dans les installateurs et à côté de l'APK. Dans le jeu : menu, onglet « Partie », boutons « Crédits » et « Licences ».

## Organisation

```
project.godot            réglages du projet (OpenXR activé)
export_presets.cfg       exports « PC VR », « PC Ecran » et « Quest »
images/                  logo, icône (.png et .ico), écran de démarrage, icônes du Quest
textures/                les deux images de la photographie (v20, fabriquées par captures.gd --photos)
scenes/main.tscn         scène de départ
scripts/
  principal.gd           démarrage, VR ou écran, décor du chapitre en cours, introduction, fin du chapitre, changement de chapitre
  chambre.gd             construction de la chambre 17 et logique des énigmes E01 à E08
  aile.gd                chapitre 2 : construction de l'aile abandonnée (les lieux, les portes, la grille, la fin)
  aile_enigmes.gd        chapitre 2 : énigmes E09 à E16 (v22)
  aile_extras.gd         chapitre 2 : preuves, gags et décor facultatifs (v23)
  jeu.gd                 état de la partie, campagne (chapitres), sauvegarde, aides graduées, réglages, bêtises et rapport de sortie
  sons.gd                sons 3D et ambiances
  joueur_vr.gd           joueur VR (déplacement, téléportation, rotation, mode assis)
  main_vr.gd             mains VR (prendre, lancer, viser, appuyer, vibrations)
  geste.gd               gestes à la main en VR (pièce sur glissière ou charnière, molette à crans)
  devissage.gd           dévissage au poignet avec le tournevis
  malaise.gd             gags : nausée après le ragoût, sonné par la boîte (v14)
  fin.gd                 fin du chapitre : alerte, verrouillage des issues, rapport de sortie (v19)
  appui_doigt.gd         appui du doigt sur le digicode (un appui par contact)
  interface_vr.gd        menus, sous-titres et lecture en VR
  joueur_pc.gd           joueur écran (clavier, souris, manette)
  manette.gd             manette sur PC Écran : sticks, zone morte, vibrations
  interface_pc.gd        menus, sous-titres et lecture sur écran
  menu.gd                contenu des menus (carnet, aides, confort, affichage, partie)
  objet.gd, lampe_uv.gd, photo.gd, interactif.gd, bouton.gd...  objets et éléments interactifs
  fab.gd                 matériaux procéduraux et regroupement des maillages
  tests.gd               tests automatiques (lancer avec -- --test ; un seul groupe avec --groupes=nom)
  captures.gd            captures d'écran automatiques (-- --captures=dossier ; l'aile avec --chapitre=2) et images de la photographie (--photos)
  mesures.gd             mesures de performance en fichier CSV (réglage ou -- --mesures)
shaders/                 peinture usée, carrelage, pluie, vitre, fondu, vignette
audio/                   sons et ambiances (.ogg)
outils/                  miroir Maven pour Gradle, fichiers .bat pour Windows
outils/installateur/     script Inno Setup (asile.iss) et images des installateurs
outils/sons/             sons.py : fabrique les sons dans audio/ (python3 -I outils/sons/sons.py [noms])
                         voix.py : fabrique la voix de l'interphone (python3 -I outils/sons/voix.py pico, puis appels, puis alerte, puis aile)
outils/licences/         extraire.gd : écrit licences/GODOT_COPYRIGHT.txt (à relancer si on change de version de Godot)
licences/                crédits et textes des licences fournis avec le jeu
outils/modeles/          meubles.py : fabrique les meubles et le décor en 3D avec Blender (python3 -I outils/modeles/meubles.py, module bpy 5.3)
modeles/                 meubles.glb : les meubles et le décor en 3D
.github/workflows/       compilation automatique
```

## Lancer à la main (avec l'éditeur Godot 4.7.2)

```
godot --path . --xr-mode off -- --ecran          # jouer sur l'écran
godot --headless --path . -- --test              # tests automatiques
godot --headless --path . -- --test --groupes=audit4,manette  # seulement certains groupes de tests
godot --path . --xr-mode off -- --captures=caps  # 22 captures
godot --path . --xr-mode off -- --ecran --captures=caps_aile --chapitre=2  # 15 captures de l'aile abandonnée
godot --path . --xr-mode off -- --ecran --mesures  # jouer en écrivant les mesures CSV
godot --path . --xr-mode off -- --ecran --captures=textures --photos  # refaire les deux images de la photographie
```
