class_name CentreControle
extends Node3D
## Chapitre 9 : « Le centre de contrôle » (v72 : plan et visite ; v73 : un décor par salle, voir
## AMBIANCES ; v74 : les énigmes, dans controle_enigmes.gd ; v75 : sons dans controle_ambiance.gd,
## preuves et gags dans controle_extras.gd).
##
## Deux façons d'y être, avec le même décor et les mêmes énigmes (v76) :
##   la campagne (« campagne » vrai) : le chapitre 9 de la partie. Jeu est seul à garder les étapes,
##     les notes, les aides, les preuves, les bêtises, la durée et le rapport (controle_partie.gd) ;
##   la visite d'essai : hors de la partie, avec son fichier à part (EnigmesControle), par le menu
##     Partie ou « --visite-controle ». Rien ne passe de l'une à l'autre.
##
## Plan : on arrive par le sas de sortie du pavillon (reconstruit), puis la salle des postes. Au nord,
## les relais et les cabines de voix ; on redescend par la salle de repos, qui rouvre sur les postes
## (petite boucle). Puis les traces, les incidents au nord, l'atelier de décision, la liaison et le
## dernier sas. Un raccourci relie les traces à l'atelier.
## Deux vraies vitres d'observation : des relais vers les cabines, des traces vers l'atelier.
## Repère : celui du pavillon prolongé vers l'est. X vers l'est, Z vers le sud, en mètres.
##
## Même contrat que les autres niveaux pour ce qui sert à la visite : destination_permise,
## dans_limites, dans_meuble_ferme, zone_sure, position_joueur, volume_libre, arreter_narration.

const CHAPITRE := 9
const E := 0.18
const H_PORTE := 2.15
const L_PORTE := 1.4
const L_MODELE := 1.10
const DEPART := Vector3(176.0, 0.0, 14.5)
const CAP_DEPART := -PI / 2
const HAUT_PARLEUR := Vector3(177.0, 2.75, 11.4)
const EMPRISE := Rect2(174.0, -1.0, 62.0, 21.0)

## Les dix lieux (axes des murs). L'intérieur est ce rectangle rétréci d'une demi-épaisseur.
const ZONES := {
	"sas_pavillon": Rect2(174, 11, 6, 7),
	"postes": Rect2(180, 9, 12, 11),
	"relais": Rect2(180, -1, 12, 10),
	"cabines": Rect2(192, -1, 12, 10),
	"repos": Rect2(192, 9, 6, 11),
	"traces": Rect2(198, 9, 12, 11),
	"incidents": Rect2(204, -1, 12, 10),
	"decision": Rect2(210, 9, 12, 11),
	"liaison": Rect2(222, 9, 8, 11),
	"sas_sortie": Rect2(230, 11, 6, 7),
}
const NOMS := {
	"sas_pavillon": "le sas du pavillon", "postes": "la salle des postes", "relais": "la salle des relais",
	"cabines": "les cabines de voix", "repos": "la salle de repos", "traces": "la salle des traces",
	"incidents": "la salle des incidents", "decision": "l'atelier de décision",
	"liaison": "la liaison", "sas_sortie": "le dernier sas",
}
## Une couche de rendu par lieu : une lampe n'éclaire pas la pièce d'à côté à travers le mur.
const COUCHES := {"sas_pavillon": 4, "postes": 8, "relais": 16, "cabines": 32, "repos": 64,
	"traces": 128, "incidents": 256, "decision": 512, "liaison": 1024, "sas_sortie": 2048}

## Le décor de chaque lieu (v73) : hauteur sous plafond, revêtement du mur (shaders/revetement.gdshader),
## sol, plafond et lampes. Aucune salle ne ressemble à la précédente.
## « lampes » : forme, couleur, énergie, portée, places depuis le centre. « sol » : clair, sombre,
## côté de la dalle, longueur / largeur, force du damier, brillance.
const AMBIANCES := {
	# Encore le pavillon : le même blanc, et le repère du centre.
	"sas_pavillon": {"haut": 3.0, "plafond": Color("#c9c8c0"), "sol": [Color("#a7aca8"), Color("#8f9692"), 0.5, 1.0, 1.0, 0.1],
		"lampes": {"forme": "plafonnier", "couleur": Color("#f2efe4"), "energie": 1.1, "portee": 6.0, "places": [Vector2.ZERO]}},
	# La régie : haute, lames de bois, moquette pétrole, lumière d'ambre.
	"postes": {"haut": 4.2, "plafond": Color("#23282b"), "sol": [Color("#2c4a4f"), Color("#28444a"), 0.6, 1.0, 1.0, 0.0],
		"mur": {"motif": 1, "pas": 0.16, "couleur": Color("#9a6a3e"), "couleur_b": Color("#6b4426"), "couleur_c": Color("#c9a45a"), "hauteur_bande": 0.9, "couleur_bande": Color("#23424a"), "rugosite": 0.6},
		"lampes": {"forme": "suspendue", "couleur": Color("#ffc98a"), "energie": 2.1, "portee": 8.0, "places": [Vector2(-2.6, -2.3), Vector2(2.6, -2.3), Vector2(0, 2.8)]}},
	# Les machines : béton brut, tôle au sol, chemins de câbles, néons verdâtres.
	"relais": {"haut": 3.7, "plafond": Color("#5c605c"), "sol": [Color("#6d716c"), Color("#5e625e"), 1.2, 1.0, 0.5, 0.5],
		"mur": {"motif": 5, "pas": 2.0, "couleur": Color("#8b8f88"), "couleur_b": Color("#6d716a"), "couleur_c": Color("#c9a227"), "hauteur_bande": 0.35, "couleur_bande": Color("#4a4f4a"), "rugosite": 0.95, "salete": 0.8},
		"lampes": {"forme": "neon", "couleur": Color("#cfe8c8"), "energie": 1.1, "portee": 7.0, "places": [Vector2(-3.0, 1.0), Vector2(3.0, 1.0)]}},
	# Le studio : bas de plafond, mousse lie-de-vin, parquet, presque pas d'écho.
	"cabines": {"haut": 2.75, "plafond": Color("#2b2524"), "sol": [Color("#a9764a"), Color("#8c5c36"), 0.14, 7.0, 0.0, 0.1],
		"mur": {"motif": 2, "pas": 0.14, "couleur": Color("#8a3b3a"), "couleur_b": Color("#4a1d1f"), "couleur_c": Color("#7a5230"), "hauteur_bande": 0.75, "couleur_bande": Color("#5a3a22"), "rugosite": 1.0, "salete": 0.1},
		"lampes": {"forme": "plafonnier", "couleur": Color("#ffd9ae"), "energie": 1.15, "portee": 6.5, "places": [Vector2(-3.0, 0.5), Vector2(1.6, -1.6), Vector2(1.6, 2.6)]}},
	# Le salon du personnel : papier peint rayé, moquette moutarde, globes.
	"repos": {"haut": 2.8, "plafond": Color("#d8cbb0"), "sol": [Color("#a87a32"), Color("#9c6f2c"), 0.5, 1.0, 1.0, 0.0],
		"mur": {"motif": 3, "pas": 0.36, "couleur": Color("#e0cfa4"), "couleur_b": Color("#c9702f"), "couleur_c": Color("#6b3a1f"), "hauteur_bande": 0.0, "couleur_plinthe": Color("#5a3a22"), "rugosite": 0.9, "salete": 0.2},
		"lampes": {"forme": "globe", "couleur": Color("#ffcf94"), "energie": 1.2, "portee": 6.0, "places": [Vector2(0, -2.6), Vector2(0, 2.8)]}},
	# La chambre noire : murs sombres, lampes rouges, et la table qui éclaire.
	"traces": {"haut": 3.0, "plafond": Color("#17151a"), "sol": [Color("#3a3638"), Color("#2c292c"), 0.3, 1.0, 1.0, 0.1],
		"mur": {"motif": 7, "couleur": Color("#6a5d62"), "couleur_c": Color("#9a4a40"), "hauteur_bande": 1.2, "couleur_bande": Color("#41363b"), "rugosite": 0.7},
		"lampes": {"forme": "inactinique", "couleur": Color("#ff3a24"), "energie": 2.6, "portee": 8.0, "places": [Vector2(-3.6, -3.2), Vector2(-2.6, 3.4), Vector2(3.6, 0.2)]}},
	# Les registres : blanc administratif, damier, dalles lumineuses, très clair.
	"incidents": {"haut": 3.4, "plafond": Color("#dfe2dd"), "sol": [Color("#dcded6"), Color("#3f4a4c"), 0.5, 1.0, 1.0, 0.1],
		"mur": {"motif": 7, "couleur": Color("#d3dbd2"), "couleur_c": Color("#5f7a6c"), "hauteur_bande": 1.1, "couleur_bande": Color("#7f9c8c"), "couleur_plinthe": Color("#3f4a4c"), "rugosite": 0.6, "salete": 0.4},
		"lampes": {"forme": "dalle", "couleur": Color("#eef6ff"), "energie": 1.35, "portee": 7.5, "places": [Vector2(-3.4, 0), Vector2(0, 0), Vector2(3.4, 0)]}},
	# La salle du conseil : panneaux de bois sombre, moquette verte, une seule lampe basse.
	"decision": {"haut": 3.8, "plafond": Color("#2a211b"), "sol": [Color("#234035"), Color("#1f392f"), 0.8, 1.0, 1.0, 0.0],
		"mur": {"motif": 6, "pas": 1.1, "couleur": Color("#5e3a24"), "couleur_b": Color("#432817"), "couleur_c": Color("#b08a4a"), "couleur_plinthe": Color("#24150c"), "rugosite": 0.45, "salete": 0.05},
		"lampes": {"forme": "applique", "couleur": Color("#ffd7a0"), "energie": 1.1, "portee": 6.5, "places": [Vector2(-4.6, 4.4), Vector2(3.6, 3.4), Vector2(3.8, -3.8), Vector2(-3.6, -3.0)]}},
	# Le puits de l'antenne : très haut, métal bleu nuit, un pylône qui traverse le plafond.
	"liaison": {"haut": 4.7, "plafond": Color("#10141f"), "sol": [Color("#3c4456"), Color("#333a4a"), 0.9, 1.0, 1.0, 0.6],
		"mur": {"motif": 4, "pas": 1.2, "couleur": Color("#3d4a68"), "couleur_b": Color("#2c3650"), "couleur_c": Color("#8b97b0"), "rugosite": 0.42, "metal": 0.35, "salete": 0.2},
		"lampes": {"forme": "plafonnier", "couleur": Color("#8fc0ff"), "energie": 2.4, "portee": 8.0, "places": [Vector2(-1.8, -1.5), Vector2(1.6, 2.8)]}},
	# Le dernier sas : du béton clair et un grand jour blanc. Plus rien à regarder.
	"sas_sortie": {"haut": 3.6, "plafond": Color("#e6e6e2"), "sol": [Color("#d4d3cd"), Color("#cbcac4"), 1.5, 1.0, 1.0, 0.05],
		"mur": {"motif": 5, "pas": 2.4, "couleur": Color("#dddcd6"), "couleur_b": Color("#cfcdc6"), "couleur_plinthe": Color("#b9b7b0"), "rugosite": 0.95, "salete": 0.05},
		"lampes": {"forme": "verriere", "couleur": Color("#ffffff"), "energie": 1.7, "portee": 6.5, "places": [Vector2.ZERO]}},
}

## Portes. angle 0 : s'ouvre vers le nord ; 180 : vers le sud ; -90 : vers l'est ; 90 : vers l'ouest.
## « si » : étapes à avoir faites ; vide : elle s'ouvre à la main. « condamnee » : devant un mur plein.
const PORTES := {
	"entree": {"de": "sas_pavillon", "vers": "postes", "centre": Vector3(180, 0, 14.5), "angle": -90.0, "plaque": "SALLE DES POSTES", "si": []},
	"relais": {"de": "postes", "vers": "relais", "centre": Vector3(186, 0, 9), "angle": 0.0, "plaque": "RELAIS", "si": ["E65"]},
	"cabines": {"de": "relais", "vers": "cabines", "centre": Vector3(192, 0, 6.5), "angle": -90.0, "plaque": "CABINES DE VOIX", "si": ["E66"]},
	"repos": {"de": "cabines", "vers": "repos", "centre": Vector3(195, 0, 9), "angle": 180.0, "plaque": "REPOS", "si": ["E67"]},
	"boucle": {"de": "repos", "vers": "postes", "centre": Vector3(192, 0, 14.5), "angle": 90.0, "plaque": "SALLE DES POSTES", "si": ["E67"]},
	"traces": {"de": "repos", "vers": "traces", "centre": Vector3(198, 0, 14.5), "angle": -90.0, "plaque": "TRACES", "si": ["E67"]},
	"incidents": {"de": "traces", "vers": "incidents", "centre": Vector3(207, 0, 9), "angle": 0.0, "plaque": "INCIDENTS", "si": ["E68"]},
	"decision": {"de": "incidents", "vers": "decision", "centre": Vector3(213, 0, 9), "angle": 180.0, "plaque": "DÉCISION", "si": ["E69"]},
	"raccourci": {"de": "traces", "vers": "decision", "centre": Vector3(210, 0, 17), "angle": -90.0, "plaque": "DÉCISION — RACCOURCI", "si": ["E69"]},
	"liaison": {"de": "decision", "vers": "liaison", "centre": Vector3(222, 0, 14.5), "angle": -90.0, "plaque": "LIAISON", "si": ["E70"]},
	"sortie": {"de": "liaison", "vers": "sas_sortie", "centre": Vector3(230, 0, 14.5), "angle": -90.0, "plaque": "DERNIER SAS", "si": ["E71"]},
	"pavillon": {"de": "sas_pavillon", "vers": "", "centre": Vector3(174, 0, 14.5), "angle": 90.0, "plaque": "PAVILLON", "condamnee": true},
	"suite": {"de": "sas_sortie", "vers": "", "centre": Vector3(236, 0, 14.5), "angle": -90.0, "plaque": "SUITE — À VENIR", "condamnee": true},
}

## Vitres d'observation percées dans un mur le long de Z : on voit, on ne passe pas.
const VITRES := [
	{"x": 192.0, "z": 2.5, "largeur": 3.0},
	{"x": 210.0, "z": 12.0, "largeur": 3.0},
]
const VITRE_BAS := 0.95

## Le poste de chaque énigme. « si » : étapes nécessaires. « corps » et « bord » : ses matières.
const BORNES := {
	"E65": {"zone": "postes", "pos": Vector3(186.0, 0, 18.9), "angle": 180.0, "titre": "LE PLANNING DES POSTES", "si": [], "largeur": 2.0,
		"corps": Color("#6b4426"), "bord": Color("#a8803f"),
		"consigne": "Rends à chaque poste le jeton de celui qui y travaillait.", "fait": "La salle des relais s'ouvre, au nord."},
	"E66": {"zone": "relais", "pos": Vector3(182.0, 0, 3.5), "angle": 90.0, "titre": "LES RELAIS", "si": ["E65"], "largeur": 2.0,
		"corps": Color("#5e625e"), "bord": Color("#8a7430"),
		"consigne": "Prends une ligne à gauche, puis branche-la à droite.", "fait": "La séance n° 17 arrivait en cabine 2. Les cabines de voix s'ouvrent, derrière la vitre."},
	"E67": {"zone": "cabines", "pos": Vector3(199.0, 0, -0.4), "angle": 0.0, "titre": "LA CONVERSATION COUPÉE", "si": ["E66"], "largeur": 2.14,
		"corps": Color("#5a3a22"), "bord": Color("#a9764a"),
		"consigne": "Remets les cinq bandes bout à bout.", "fait": "La conversation tient d'un seul morceau. La salle de repos s'ouvre : elle ramène aux postes et mène aux traces."},
	"E68": {"zone": "traces", "pos": Vector3(204.0, 0, 14.5), "angle": -90.0, "titre": "LES TRACES", "si": ["E67"], "largeur": 1.96,
		"corps": Color("#3a3036"), "bord": Color("#5f3a3a"),
		"consigne": "Pose le négatif rouge exactement sur le tirage, puis montre la place qui diffère.", "fait": "Cinq personnes sur le négatif, quatre et une plante verte sur le tirage. La salle des incidents s'ouvre, au nord."},
	"E69": {"zone": "incidents", "pos": Vector3(210.0, 0, -0.4), "angle": 0.0, "titre": "LE CALENDRIER", "si": ["E68"], "largeur": 1.9,
		"corps": Color("#7f9c8c"), "bord": Color("#3f4a4c"),
		"consigne": "Pour chaque document : événement, enregistrement ou correction ?", "fait": "Les corrections arrivent toujours après. L'atelier de décision s'ouvre, et son raccourci vers les traces aussi."},
	"E70": {"zone": "decision", "pos": Vector3(217.0, 0, 19.2), "angle": 180.0, "titre": "LES TROIS CONCLUSIONS", "si": ["E69"], "largeur": 2.1,
		"corps": Color("#432817"), "bord": Color("#b08a4a"),
		"consigne": "Pose sous chaque conclusion la preuve qui en parle, puis garde celle qui tient.", "fait": "Le dossier est cohérent. La liaison s'ouvre."},
	"E71": {"zone": "liaison", "pos": Vector3(226.0, 0, 9.9), "angle": 0.0, "titre": "LE CHOIX", "si": ["E70"], "largeur": 2.0,
		"corps": Color("#2c3650"), "bord": Color("#8b97b0"),
		"consigne": "Que fais-tu du dossier ? Les trois réponses ouvrent le dernier sas.", "fait": "Le dernier sas s'ouvre."},
}
## Ce qui manque quand une borne ou une porte refuse.
const MANQUE := {
	"E65": "Commence par le planning, dans la salle des postes.",
	"E66": "Il manque les relais.",
	"E67": "Il manque la conversation, dans les cabines de voix.",
	"E68": "Il manque la comparaison, dans la salle des traces.",
	"E69": "Il manque le calendrier des incidents.",
	"E70": "Il manque la conclusion, à l'atelier de décision.",
	"E71": "Il manque ton choix, à la liaison.",
}

## Meubles : [lieu, boîte solide, centre au sol (x, z), nom, modèle, angle]. Le modèle (façade vers
## +Z avant de tourner) tient dans la boîte. S'il manquait, la boîte grise et le nom reviendraient.
const MEUBLES := [
	["sas_pavillon", Vector3(1.8, 0.45, 0.45), Vector2(177.0, 11.4), "BANC", "PvBancSas", 0.0],
	["postes", Vector3(3.0, 1.9, 0.12), Vector2(189.4, 19.8), "PLAN DES POSTES", "CtPlanPostes", 180.0],
	["postes", Vector3(2.4, 1.15, 0.9), Vector2(183.4, 12.2), "PUPITRE", "CtPupitre", 0.0],
	["postes", Vector3(2.4, 1.15, 0.9), Vector2(188.6, 12.2), "PUPITRE", "CtPupitre", 0.0],
	["postes", Vector3(0.7, 1.0, 0.7), Vector2(188.6, 13.4), "FAUTEUIL", "CtFauteuil", 180.0],
	["postes", Vector3(0.5, 1.6, 2.4), Vector2(180.4, 18.2), "CASIER À JETONS", "CtCasierJetons", 90.0],
	["relais", Vector3(1.2, 2.0, 0.6), Vector2(184.5, -0.55), "ARMOIRE À RELAIS", "CtArmoireRelais", 0.0],
	["relais", Vector3(1.2, 2.0, 0.6), Vector2(186.5, -0.55), "ARMOIRE À RELAIS", "CtArmoireRelais", 0.0],
	["relais", Vector3(1.2, 2.0, 0.6), Vector2(188.5, -0.55), "ARMOIRE À RELAIS", "CtArmoireRelais", 0.0],
	["relais", Vector3(2.0, 1.2, 0.9), Vector2(187.0, 3.6), "TABLE DE BRASSAGE", "CtTableBrassage", 0.0],
	["relais", Vector3(0.9, 0.9, 0.9), Vector2(181.0, 7.9), "TOURET DE CÂBLE", "CtTouret", 90.0],
	["cabines", Vector3(1.9, 2.2, 1.9), Vector2(202.8, 0.4), "CABINE 1", "CtCabine", -90.0],
	["cabines", Vector3(1.9, 2.2, 1.9), Vector2(202.8, 3.2), "CABINE 2", "CtCabine", -90.0],
	["cabines", Vector3(1.9, 2.2, 1.9), Vector2(202.8, 6.0), "CABINE 3", "CtCabine", -90.0],
	["cabines", Vector3(2.2, 1.0, 0.9), Vector2(197.4, 3.2), "TABLE DE MONTAGE", "CtTableMontage", 0.0],
	["cabines", Vector3(2.0, 1.8, 0.45), Vector2(199.4, 8.6), "ÉTAGÈRE À BANDES", "CtEtagereBandes", 180.0],
	["repos", Vector3(2.0, 0.75, 0.9), Vector2(195.0, 19.2), "CANAPÉ", "PvCanape", 180.0],
	["repos", Vector3(1.1, 0.4, 1.1), Vector2(195.0, 17.6), "TABLE BASSE", "PvTableBasse", 0.0],
	["repos", Vector3(0.7, 1.7, 0.7), Vector2(192.6, 18.4), "MACHINE À CAFÉ", "CtMachineCafe", 90.0],
	["repos", Vector3(0.45, 1.9, 1.6), Vector2(197.6, 11.6), "VESTIAIRE", "CtVestiaire", -90.0],
	["repos", Vector3(0.45, 1.1, 0.45), Vector2(197.5, 19.4), "PLANTE", "PvPlante", 0.0],
	["traces", Vector3(1.0, 0.85, 2.0), Vector2(205.3, 14.5), "TABLE LUMINEUSE", "CtTableLumineuse", -90.0],
	["traces", Vector3(2.4, 0.9, 0.8), Vector2(204.0, 19.3), "BACS À PHOTOS", "CtBacs", 180.0],
	["traces", Vector3(0.5, 1.5, 2.4), Vector2(198.45, 18.2), "NÉGATIFS", "CtNegatifs", 90.0],
	["traces", Vector3(2.2, 1.9, 0.45), Vector2(201.5, 9.45), "SÉCHOIR", "CtSechoir", 0.0],
	["incidents", Vector3(3.2, 1.9, 0.12), Vector2(213.6, -0.8), "CALENDRIER", "CtCalendrier", 0.0],
	["incidents", Vector3(0.5, 2.0, 2.9), Vector2(204.45, 3.0), "REGISTRES", "Rayonnage280", 90.0],
	["incidents", Vector3(0.5, 2.0, 2.9), Vector2(215.55, 3.0), "REGISTRES", "Rayonnage280", -90.0],
	["incidents", Vector3(2.2, 0.8, 1.1), Vector2(210.0, 4.2), "TABLE DE TRI", "CtTableTri", 0.0],
	["decision", Vector3(3.6, 0.76, 1.4), Vector2(216.0, 14.2), "GRANDE TABLE", "CtGrandeTable", 0.0],
	["decision", Vector3(0.5, 0.95, 0.5), Vector2(215.0, 12.9), "CHAISE", "ChaiseTissu", 0.0],
	["decision", Vector3(0.5, 0.95, 0.5), Vector2(217.0, 12.9), "CHAISE", "ChaiseTissu", 0.0],
	["decision", Vector3(0.5, 0.95, 0.5), Vector2(215.0, 15.5), "CHAISE", "ChaiseTissu", 180.0],
	["decision", Vector3(0.5, 0.95, 0.5), Vector2(217.0, 15.5), "CHAISE", "ChaiseTissu", 180.0],
	["decision", Vector3(3.0, 1.8, 0.3), Vector2(218.5, 9.35), "MUR D'ÉCRANS", "CtMurEcrans", 0.0],
	["decision", Vector3(0.8, 1.2, 0.8), Vector2(221.3, 18.6), "LECTEUR DE BANDES", "CtLecteur", -90.0],
	["liaison", Vector3(2.0, 1.9, 0.8), Vector2(226.0, 19.3), "ÉMETTEUR", "CtEmetteur", 180.0],
	["liaison", Vector3(0.8, 4.6, 0.8), Vector2(228.2, 11.4), "PYLÔNE", "CtPylone", 0.0],
	["liaison", Vector3(0.5, 1.9, 1.8), Vector2(222.45, 10.6), "VERSIONS OFFICIELLES", "PvArchives", 90.0],
	["liaison", Vector3(0.45, 0.45, 1.8), Vector2(229.5, 18.2), "BANC", "PvBancSas", -90.0],
	["sas_sortie", Vector3(1.8, 0.45, 0.45), Vector2(233.0, 11.4), "BANC", "CtBancBeton", 0.0],
]
## Décor posé contre un mur, au sol ou au plafond, sans rien de solide : [lieu, modèle, position, angle].
const HABILLAGE := [
	["postes", "PvHorloge", Vector3(182.4, 2.1, 9.13), 0.0],
	["postes", "PvHorloge", Vector3(183.4, 2.1, 9.13), 0.0],
	["postes", "PvHorloge", Vector3(184.4, 2.1, 9.13), 0.0],
	["relais", "CoffretElectrique", Vector3(180.2, 0.45, 1.2), 90.0],
	["relais", "Extincteur", Vector3(191.75, 0.9, 8.0), -90.0],
	["repos", "PvTapisSalon", Vector3(195.0, 0.004, 17.4), 0.0],
	["repos", "PvFausseFenetre", Vector3(195.0, 1.6, 19.86), 180.0],
	["repos", "PvHorloge", Vector3(192.13, 1.9, 11.4), 90.0],
	["incidents", "PvHorloge", Vector3(210.0, 2.6, 8.87), 180.0],
	["incidents", "CartonsSol", Vector3(205.0, 0.0, 7.6), 60.0],
	["decision", "CtSuspension", Vector3(216.0, 3.8, 14.2), 0.0],
	["decision", "CtDossiersTable", Vector3(216.0, 0.76, 14.2), 0.0],
]
const MODELES := ["res://modeles/controle.glb", "res://modeles/pavillon.glb", "res://modeles/archives.glb", "res://modeles/sortie.glb", "res://modeles/sous_sol.glb"]
const H_POSTE := 0.86
const PROFONDEUR_POSTE := 0.6
## Fin de la visite : le corps entier dans le dernier sas.
const ZONE_FINALE := Rect2(231.0, 11.3, 4.6, 6.4)
const MARGE_SEUIL := 0.25
const ANGLE_OUVERT := 95.0
const ANGLE_PASSAGE := 80.0
const DUREE_PORTE := 1.6

signal fin_visite
signal fin_chapitre

var monde: StaticBody3D
var objets_noeud: Node3D
var lumieres: Node3D
var lots: Dictionary = {}
var decor: DecorGlb
var _murs: Dictionary = {}
var vantaux: Dictionary = {}
var bloqueurs: Dictionary = {}
var zone_niveau: Area3D
var chapitre_fini := false
## Vrai dans la campagne ; à choisir avant l'ajout à la scène.
var campagne := false
## Étapes de la visite déjà faites (E65 à E71), dans l'ordre.
var faits: Array = []
## Lieux où le joueur est vraiment passé.
var visites: Dictionary = {}
var duree := 0.0
var enigmes: EnigmesControle
var ambiance: AmbianceControle
var extras: ExtrasControle
## Le rapport de la visite (E72), vide jusqu'au dernier sas ; ensuite il ne change plus.
var rapport: Dictionary = {}
## Donne la direction du regard du joueur (principal.gd) ; vide dans les tests.
var lire_cap := Callable()
## Où la visite reprend (le sas, ou l'endroit où on l'avait laissée) et vers où l'on regarde.
var depart := DEPART
var cap_depart := CAP_DEPART
var _ouvertes: Dictionary = {}
var _en_ouverture: Dictionary = {}
var _tweens: Array = []


func _ready() -> void:
	Jeu.objets.clear()
	Jeu.source_pieces = Callable()
	Fab.init()
	add_to_group("niveau")
	monde = StaticBody3D.new()
	monde.name = "Monde"
	monde.collision_layer = 1
	monde.collision_mask = 0
	add_child(monde)
	objets_noeud = Node3D.new()
	objets_noeud.name = "Objets"
	objets_noeud.add_to_group("objets_monde")
	add_child(objets_noeud)
	lumieres = Node3D.new()
	lumieres.name = "Lumieres"
	add_child(lumieres)
	for z in ZONES:
		lots[z] = Fab.Lot.new()
	decor = DecorGlb.new(self, COUCHES, MODELES)
	_sols_et_plafonds()
	for s in segments():
		_mur(s)
	for nom in PORTES:
		_porte(nom)
	for m in MEUBLES:
		_meuble(m)
	enigmes = EnigmesControle.new(self)
	add_child(enigmes)
	enigmes.construire()
	ambiance = AmbianceControle.new(self)
	add_child(ambiance)
	ambiance.construire()
	extras = ExtrasControle.new(self)
	add_child(extras)
	extras.construire()
	for v in VITRES:
		_vitre(v)
	for h in HABILLAGE:
		decor.poser(h[0], h[1], Fab.t_pos(h[2], Vector3(0, h[3], 0)), false)
	_details()
	_eclairer()
	Charte.poser_repere(self, lots["sas_pavillon"], CHAPITRE, Fab.t_pos(Vector3(179.91, 1.6, 12.6), Vector3(0, -90, 0)))
	for z in lots:
		(lots[z] as Fab.Lot).valider(self, "Decor_" + z, COUCHES[z])
	zone_niveau = _zone_joueur("ZoneNiveau", EMPRISE)
	if campagne:
		Jeu.source_pieces = enigmes.etat_decor
	Sons.etouffer_couloir(false)


func _physics_process(delta: float) -> void:
	if chapitre_fini:
		return
	if not Jeu.en_pause:
		duree += delta
	var c := corps_joueur()
	if c == null:
		return
	var z := nom_zone(c.global_position)
	if z != "":
		visites[z] = true
	if faits.has("E71") and porte_ouverte("sortie") and corps_au_seuil():
		franchir_seuil()


## La fin (E72), une seule fois : le rapport est figé avant le fondu.
func franchir_seuil() -> void:
	if chapitre_fini or not faits.has("E71"):
		return
	chapitre_fini = true
	arreter_narration()
	if campagne:
		Jeu.figer_bilan()
		Jeu.poser(PartieControle.FIN)
		Jeu.sauvegarder()
		fin_chapitre.emit()
		return
	rapport = {"duree": duree, "lieux": visites.size(), "notes": enigmes.notes.size(), "aides": enigmes.aides.values().reduce(func(a, b): return a + b, 0), "choix": enigmes.choix,
		"preuves": extras.preuves.size(), "betises": extras.betises.size()}
	fin_visite.emit()


## Campagne : le centre tel que la partie relue le décrit, sans son ni animation.
func restaurer_etat() -> void:
	enigmes.restaurer(PartieControle.etat_complet())
	if Jeu.a(PartieControle.FIN):
		chapitre_fini = true
		Jeu.figer_bilan()


# =========================================================================
# Sols, murs, portes
# =========================================================================

static func interieur(zone: String) -> Rect2:
	return (ZONES[zone] as Rect2).grow(-E / 2)


static func hauteur(zone: String) -> float:
	return AMBIANCES[zone]["haut"]


func mur_de(zone: String) -> ShaderMaterial:
	if not AMBIANCES[zone].has("mur"):
		return Charte.mur(CHAPITRE)
	if not _murs.has(zone):
		var m := Fab.shader_mat("res://shaders/revetement.gdshader")
		var p: Dictionary = AMBIANCES[zone]["mur"]
		for cle in p:
			m.set_shader_parameter(cle, p[cle])
		_murs[zone] = m
	return _murs[zone]


func sol_de(zone: String) -> ShaderMaterial:
	var d: Array = AMBIANCES[zone]["sol"]
	var m := Charte.sol(CHAPITRE)
	m.set_shader_parameter("clair", d[0])
	m.set_shader_parameter("sombre", d[1])
	m.set_shader_parameter("sale", (d[1] as Color).darkened(0.25))
	# Moquette (brillance nulle) : pas de joint. Parquet : des joints à peine plus sombres que le bois.
	m.set_shader_parameter("joint", d[1] if d[5] == 0.0 else (d[1] as Color).darkened(0.35 if d[3] == 1.0 else 0.12))
	m.set_shader_parameter("taille", d[2])
	m.set_shader_parameter("rapport", d[3])
	m.set_shader_parameter("decalage", 0.5 if d[3] > 1.0 else 0.0)
	m.set_shader_parameter("damier_force", d[4])
	m.set_shader_parameter("humidite", d[5])
	return m


func _sols_et_plafonds() -> void:
	for z in ZONES:
		# Chaque dalle va jusqu'aux axes des murs : le sol continue sous les portes.
		var r: Rect2 = ZONES[z]
		var c := r.get_center()
		var lot: Fab.Lot = lots[z]
		var h := hauteur(z)
		lot.boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, -0.05, c.y)), sol_de(z))
		lot.boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, h + 0.05, c.y)), Fab.simple("plafond_controle_" + z, AMBIANCES[z]["plafond"], 0.95))
		Fab.collision(monde, Vector3(r.size.x, 0.1, r.size.y), Vector3(c.x, h + 0.05, c.y))
	var e := EMPRISE.get_center()
	Fab.collision(monde, Vector3(EMPRISE.size.x + 0.6, 0.1, EMPRISE.size.y + 0.6), Vector3(e.x, -0.05, e.y))


## Le lieu dont le rectangle contient strictement ce point, sinon "".
static func zone_stricte(q: Vector2) -> String:
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		if q.x > r.position.x and q.x < r.end.x and q.y > r.position.y and q.y < r.end.y:
			return z
	return ""


## Les murs, calculés depuis ZONES : une limite commune à deux lieux n'est construite qu'une fois.
## Entrées : [ligne, début, fin, le_long_de_z, lieu à l'ouest ou au nord, lieu à l'est ou au sud].
static func segments() -> Array:
	var lignes := {}
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		for bord in [[true, r.position.x, r.position.y, r.end.y], [true, r.end.x, r.position.y, r.end.y],
				[false, r.position.y, r.position.x, r.end.x], [false, r.end.y, r.position.x, r.end.x]]:
			var cle := [bord[0], bord[1]]
			if not lignes.has(cle):
				lignes[cle] = []
			(lignes[cle] as Array).append_array([bord[2], bord[3]])
	var res := []
	for cle in lignes:
		var bornes_mur: Array = lignes[cle]
		bornes_mur.sort()
		for i in bornes_mur.size() - 1:
			var a: float = bornes_mur[i]
			var b: float = bornes_mur[i + 1]
			if b - a < 0.01:
				continue
			var v: float = cle[1]
			var m := (a + b) / 2
			var avant := zone_stricte(Vector2(v - 0.05, m) if cle[0] else Vector2(m, v - 0.05))
			var apres := zone_stricte(Vector2(v + 0.05, m) if cle[0] else Vector2(m, v + 0.05))
			if avant != apres:
				res.append([v, a, b, cle[0], avant, apres])
	return res


## La porte (non condamnée) percée dans ce mur, ou "".
static func porte_du_mur(s: Array) -> String:
	for nom in PORTES:
		var p: Dictionary = PORTES[nom]
		if p.has("condamnee"):
			continue
		var c: Vector3 = p["centre"]
		var le_long_de_z: bool = absf(float(p["angle"])) == 90.0
		if le_long_de_z != s[3] or not is_equal_approx(c.x if s[3] else c.z, s[0]):
			continue
		var d := c.z if s[3] else c.x
		if d > s[1] and d < s[2]:
			return nom
	return ""


## Les ouvertures de ce mur, dans l'ordre : [milieu, largeur, bas du trou]. Une porte part du sol.
static func ouvertures(s: Array) -> Array:
	var r := []
	var nom := porte_du_mur(s)
	if nom != "":
		var c: Vector3 = PORTES[nom]["centre"]
		r.append([c.z if s[3] else c.x, L_PORTE, 0.0])
	if s[3]:
		for v in VITRES:
			if is_equal_approx(v["x"], s[0]) and v["z"] > s[1] and v["z"] < s[2]:
				r.append([v["z"], v["largeur"], VITRE_BAS])
	r.sort()
	return r


func _mur(s: Array) -> void:
	# Les murs le long de Z débordent d'une demi-épaisseur : les coins sont fermés. À 4 mm près, pour
	# que leur bout ne perce pas dans la pièce d'à côté.
	var bout := E / 2 - 0.004 if s[3] else 0.0
	var debut: float = s[1] - bout
	for o in ouvertures(s):
		var a: float = o[0] - o[1] / 2
		var b: float = o[0] + o[1] / 2
		_pan(s, debut, a, 0.0)
		_pan(s, a, b, H_PORTE)
		if o[2] > 0.0:
			_pan(s, a, b, 0.0, o[2])
		debut = b
	_pan(s, debut, s[2] + bout, 0.0)


## Un pan de mur plein, de « bas » à « haut » (sans « haut » : jusqu'au plafond, qui n'est pas le même
## des deux côtés) : une collision, et l'habillage de chaque lieu de son côté.
func _pan(s: Array, debut: float, fin: float, bas: float, haut := 0.0) -> void:
	var l := fin - debut
	var m := (debut + fin) / 2
	var plus_haut := haut
	for cote in [[s[4], -1.0], [s[5], 1.0]]:
		if cote[0] == "":
			continue
		var sommet := haut if haut > 0.0 else hauteur(cote[0])
		plus_haut = maxf(plus_haut, sommet)
		var h := sommet - bas
		var ligne: float = s[0] + E / 4 * float(cote[1])
		(lots[cote[0]] as Fab.Lot).boite(Vector3(E / 2, h, l) if s[3] else Vector3(l, h, E / 2),
			Fab.t_pos(Vector3(ligne, bas + h / 2, m) if s[3] else Vector3(m, bas + h / 2, ligne)), mur_de(cote[0]))
	var h2 := plus_haut - bas
	Fab.collision(monde, Vector3(E, h2, l) if s[3] else Vector3(l, h2, E), Vector3(s[0], bas + h2 / 2, m) if s[3] else Vector3(m, bas + h2 / 2, s[0]))


static func repere_porte(nom: String) -> Transform3D:
	var p: Dictionary = PORTES[nom]
	return Fab.t_pos(p["centre"], Vector3(0, float(p["angle"]), 0))


func _porte(nom: String) -> void:
	var p: Dictionary = PORTES[nom]
	var condamnee: bool = p.has("condamnee")
	var repere := repere_porte(nom)
	var elargir := Transform3D(Basis.from_scale(Vector3(L_PORTE / L_MODELE, 1, 1)), Vector3.ZERO)
	var cadre := Fab.Lot.new()
	cadre.modele("CadrePorte", repere * elargir * Fab.t_pos(Vector3(-2.8, 0, -4.89)))
	cadre.valider(self, "Cadre_" + nom, 1)
	var v := Bouton.new()
	v.name = "Porte_" + nom
	v.nom = "Porte"
	v.transform = repere * Fab.t_pos(Vector3(-L_PORTE / 2, 0, E / 2 + 0.04 if condamnee else -0.12))
	add_child(v)
	Fab.instance_modele(v, "Porte").scale.x = L_PORTE / L_MODELE
	v.forme_boite(Vector3(L_PORTE, 2.14, 0.12 if condamnee else 0.27), Vector3(L_PORTE / 2, 1.07, 0.03 if condamnee else 0.11))
	vantaux[nom] = v
	_plaque(p["de"], repere, p["plaque"])
	if condamnee:
		v.fn_invite = func(_t): return "Porte condamnée"
		v.sur_activer = func(_t): refuser(v, "Cette porte ne s'ouvre pas pendant la visite.")
		return
	# Côté opposé : le nom du lieu d'où l'on vient, pour savoir revenir.
	_plaque(p["vers"], repere * Fab.t_pos(Vector3.ZERO, Vector3(0, 180, 0)), PLAQUES_RETOUR.get(p["de"], ""))
	bloqueurs[nom] = Fab.collision(monde, Vector3(L_PORTE, H_PORTE, E), p["centre"] + Vector3(0, H_PORTE / 2, 0), Vector3(0, float(p["angle"]), 0))
	v.fn_invite = func(_t): return "Porte" if porte_ouverte(nom) else ("Ouvrir" if manque(p["si"]) == "" else "Porte verrouillée")
	v.sur_activer = func(_t): pousser(nom)


const PLAQUES_RETOUR := {"sas_pavillon": "PAVILLON", "postes": "SALLE DES POSTES", "relais": "RELAIS", "cabines": "CABINES DE VOIX",
	"repos": "REPOS", "traces": "TRACES", "incidents": "INCIDENTS", "decision": "DÉCISION", "liaison": "LIAISON"}


func _plaque(zone: String, repere: Transform3D, texte: String) -> void:
	(lots[zone] as Fab.Lot).boite(Vector3(1.3, 0.16, 0.012), repere * Fab.t_pos(Vector3(0, 2.45, E / 2 + 0.006)), Fab.simple("plaque_controle", Color("#e3e6ea"), 0.7))
	var l := Fab.texte(self, texte, Vector3.ZERO, 44 if texte.length() > 16 else 54, 0.0011, Vector3.ZERO, Color("#22241f"))
	l.transform = repere * Fab.t_pos(Vector3(0, 2.45, E / 2 + 0.014))


## La main sur une porte : elle s'ouvre si ses étapes sont faites, sinon elle dit ce qui manque.
func pousser(nom: String) -> void:
	if porte_ouverte(nom) or _en_ouverture.has(nom):
		return
	var raison := manque(PORTES[nom]["si"])
	if raison != "":
		refuser(vantaux[nom], raison)
		return
	ouvrir_porte(nom, true)


## La première étape qui manque dans cette liste, en clair ("" : rien ne manque).
func manque(etapes: Array) -> String:
	for id in etapes:
		if not faits.has(id):
			return MANQUE[id]
	return ""


func refuser(n: Node3D, texte: String) -> void:
	Sons.jouer("sfx_verrou", n.global_position + Vector3(0, 1, 0), -8.0, 1.2)
	Jeu.dire(texte, 4.0)


func ouvrir_porte(nom: String, avec_animation: bool) -> void:
	if not bloqueurs.has(nom) or porte_ouverte(nom) or _en_ouverture.has(nom):
		return
	var v: Bouton = vantaux[nom]
	var ferme := repere_porte(nom) * Fab.t_pos(Vector3(-L_PORTE / 2, 0, -0.12))
	if not avec_animation or not is_inside_tree():
		v.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, ANGLE_OUVERT, 0))
		(bloqueurs[nom] as CollisionShape3D).disabled = true
		_ouvertes[nom] = true
		return
	_en_ouverture[nom] = true
	Sons.jouer("sfx_porte", (PORTES[nom]["centre"] as Vector3) + Vector3(0, 1.0, 0), -2.0)
	var tw := create_tween()
	_tweens.append(tw)
	# Le passage ne se libère que lorsque le vantail est assez ouvert.
	tw.tween_method(func(ang: float):
		v.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, ang, 0))
		if ang >= ANGLE_PASSAGE and _en_ouverture.has(nom):
			_en_ouverture.erase(nom)
			_ouvertes[nom] = true
			(bloqueurs[nom] as CollisionShape3D).set_deferred("disabled", true), 0.0, ANGLE_OUVERT, DUREE_PORTE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func porte_ouverte(nom: String) -> bool:
	return _ouvertes.has(nom)


# =========================================================================
# Meubles, bornes, détails, lumières
# =========================================================================

static func gris() -> StandardMaterial3D:
	return Fab.simple("maquette_gris", Color("#9a9a96"), 0.9)


func _meuble(m: Array) -> void:
	var taille: Vector3 = m[1]
	var c: Vector2 = m[2]
	Fab.collision(monde, taille, Vector3(c.x, taille.y / 2, c.y))
	if decor.poser(m[0], m[4], Fab.t_pos(Vector3(c.x, 0, c.y), Vector3(0, m[5], 0))) != null:
		return
	(lots[m[0]] as Fab.Lot).boite(taille, Fab.t_pos(Vector3(c.x, taille.y / 2, c.y)), gris())
	var l := Fab.texte(self, m[3], Vector3(c.x, taille.y + 0.14, c.y), 48, 0.0013, Vector3.ZERO, Color("#f2efe4"))
	l.outline_size = 10
	l.outline_modulate = Color("#22241f")
	l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y


## Une étape de la visite. Refusée si une étape d'avant manque ; les portes qu'elle libère s'ouvrent.
func valider(id: String) -> bool:
	if chapitre_fini or faits.has(id) or not BORNES.has(id):
		return false
	var touche: Node3D = enigmes.boutons["Valider_" + id]
	var raison := manque(BORNES[id]["si"])
	if raison != "":
		refuser(touche, raison)
		return false
	faits.append(id)
	if campagne:
		Jeu.poser(PartieControle.drapeau(id))
	enigmes.figer(id)
	Sons.jouer("sfx_succes", touche.global_position, -10.0)
	var texte: String = BORNES[id]["fait"]
	if id == "E71":
		texte = "%s %s" % [EnigmesControle.CHOIX[enigmes.choix][3], texte]
	Jeu.dire(texte, 8.0)
	if id == "E67":
		# On vient d'entendre la chaise partir : les machines se taisent un instant.
		ambiance.faire_silence(6.0)
	for nom in PORTES:
		var si: Array = PORTES[nom].get("si", [])
		if si.has(id) and manque(si) == "":
			ouvrir_porte(nom, true)
	enigmes.enregistrer()
	return true


## Reprise de la visite : les portes comme on les avait laissées, sans son ni animation.
func remettre_en_etat() -> void:
	for nom in bloqueurs:
		var si: Array = PORTES[nom]["si"]
		if (si.is_empty() and (visites.size() > 1 or not faits.is_empty())) or (not si.is_empty() and manque(si) == ""):
			ouvrir_porte(nom, false)


## Reprend à cette position si un corps y tient dans un lieu ouvert, sinon devant l'énigme du lieu,
## sinon au départ.
func choisir_reprise(p: Vector3, cap := NAN) -> void:
	var zone := nom_zone(p)
	if zone == "" or not zone_accessible(zone):
		return
	if place_libre(p):
		depart = p
		if is_finite(cap):
			cap_depart = wrapf(cap, -PI, PI)
		return
	for id in BORNES:
		if BORNES[id]["zone"] == zone:
			depart = EnigmesControle.repere(id) * Vector3(0, 0, 0.95)
			var vers: Vector3 = BORNES[id]["pos"] - depart
			cap_depart = atan2(-vers.x, -vers.z)


## Assez de place pour le corps du joueur, d'après le plan seul (la physique n'est pas encore prête).
static func place_libre(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	for r in emprises():
		if (r as Rect2).grow(0.35).has_point(q):
			return false
	var zone := nom_zone(p)
	return zone != "" and interieur(zone).grow(-0.35).has_point(q)


## Ce qu'il reste à faire, pour le carnet de la visite.
const OBJECTIFS := {
	"E65": "Entrer dans la salle des postes et compléter le planning.",
	"E66": "Passer aux relais, au nord de la salle des postes.",
	"E67": "Entrer dans les cabines de voix, derrière la vitre des relais.",
	"E68": "Souffler dans la salle de repos, puis rejoindre les traces à l'est.",
	"E69": "Monter à la salle des incidents, au nord des traces.",
	"E70": "Rejoindre l'atelier de décision.",
	"E71": "Passer à la liaison et faire ton choix.",
}


func objectif() -> String:
	return "Visite terminée." if chapitre_fini else PartieControle.reste_a_faire(faits)


## La prochaine énigme de la visite ("" : toutes faites).
func etape_courante() -> String:
	for id in BORNES:
		if not faits.has(id):
			return id
	return ""


## Une vitre d'observation : transparente, solide, avec un cadre de chaque côté.
func _vitre(v: Dictionary) -> void:
	var centre := Vector3(v["x"], (VITRE_BAS + H_PORTE) / 2, v["z"])
	var h := H_PORTE - VITRE_BAS
	var l: float = v["largeur"]
	Fab.collision(monde, Vector3(E, h, l), centre)
	var verre := Fab.simple("vitre_controle", Color(0.62, 0.74, 0.78, 0.18), 0.08)
	verre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var plaque := Fab.boite(self, Vector3(0.02, h, l), centre, verre)
	plaque.name = "Vitre_%d" % int(v["x"])
	plaque.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cadre := Fab.Lot.new()
	var metal := Fab.simple("cadre_vitre_controle", Color("#4b525c"), 0.6)
	for y in [-1.0, 1.0]:
		cadre.boite(Vector3(E + 0.04, 0.06, l + 0.06), Fab.t_pos(centre + Vector3(0, y * h / 2, 0)), metal)
		cadre.boite(Vector3(E + 0.04, h, 0.06), Fab.t_pos(centre + Vector3(0, 0, y * l / 2)), metal)
	cadre.valider(self, "CadreVitre_%d" % int(v["x"]), 1)


## Ce qui donne sa forme à chaque salle, sans rien de solide à hauteur du joueur.
func _details() -> void:
	# Relais : chemins de câbles au plafond et tuyaux le long du mur nord.
	var lot: Fab.Lot = lots["relais"]
	var tole := Fab.simple("chemin_cables_controle", Color("#7b8078"), 0.5, 0.5)
	var cables := [Fab.simple("cable_noir_controle", Color("#1c1c1c"), 0.8), Fab.simple("cable_rouge_controle", Color("#8c2f24"), 0.7), Fab.simple("cable_ocre_controle", Color("#b98a2e"), 0.7)]
	for x in [184.5, 188.5]:
		lot.boite(Vector3(0.5, 0.03, 9.6), Fab.t_pos(Vector3(x, 2.85, 4.0)), tole)
		for cote in [-0.25, 0.25]:
			lot.boite(Vector3(0.02, 0.1, 9.6), Fab.t_pos(Vector3(x + cote, 2.89, 4.0)), tole)
		for i in 6:
			lot.cylindre(0.028, 9.6, Fab.t_pos(Vector3(x - 0.18 + i * 0.07, 2.9, 4.0), Vector3(90, 0, 0)), cables[i % 3], 8)
		for z in [0.4, 4.0, 7.6]:
			for cote in [-0.25, 0.25]:
				lot.cylindre(0.008, 0.82, Fab.t_pos(Vector3(x + cote, 3.28, z)), tole, 6)
	for i in 3:
		lot.cylindre(0.05 + 0.02 * i, 11.6, Fab.t_pos(Vector3(186.0, 3.0 + i * 0.22, -0.78), Vector3(0, 0, 90)), Fab.simple("tuyau_controle_%d" % i, [Color("#6f7a6f"), Color("#8c5a3a"), Color("#a8a89c")][i], 0.5, 0.4), 12)
	# Une bande jaune au sol devant les armoires.
	lot.boite(Vector3(6.4, 0.004, 0.09), Fab.t_pos(Vector3(186.5, 0.003, 0.35)), Fab.simple("bande_jaune_controle", Color("#c9a227"), 0.8))
	# Cabines : des baffles de feutre sous le plafond bas.
	for i in 7:
		(lots["cabines"] as Fab.Lot).boite(Vector3(0.06, 0.26, 5.0), Fab.t_pos(Vector3(193.6 + i * 1.15, 2.6, 2.6)), Fab.simple("baffle_controle", Color("#5f2a2b"), 1.0))
	# Incidents : une grille de faux plafond.
	for i in 5:
		(lots["incidents"] as Fab.Lot).boite(Vector3(11.8, 0.02, 0.04), Fab.t_pos(Vector3(210.0, 3.39, 0.6 + i * 1.7)), Fab.simple("grille_plafond_controle", Color("#a9aea8"), 0.6))
	for i in 7:
		(lots["incidents"] as Fab.Lot).boite(Vector3(0.04, 0.02, 9.8), Fab.t_pos(Vector3(204.9 + i * 1.7, 3.39, 4.0)), Fab.simple("grille_plafond_controle", Color("#a9aea8"), 0.6))
	# Décision : un plafond à caissons.
	var poutre := Fab.simple("poutre_controle", Color("#4a2d1b"), 0.5)
	for i in 5:
		(lots["decision"] as Fab.Lot).boite(Vector3(0.16, 0.24, 10.8), Fab.t_pos(Vector3(211.6 + i * 2.2, 3.68, 14.5)), poutre)
	for i in 4:
		(lots["decision"] as Fab.Lot).boite(Vector3(11.8, 0.2, 0.16), Fab.t_pos(Vector3(216.0, 3.7, 11.2 + i * 2.2)), poutre)
	# Liaison : des nervures montent le long des murs, un anneau de lumière froide en haut.
	var nervure := Fab.simple("nervure_controle", Color("#5a688a"), 0.4, 0.5)
	for z in [9.17, 19.83]:
		for i in 5:
			(lots["liaison"] as Fab.Lot).boite(Vector3(0.1, 2.0, 0.14), Fab.t_pos(Vector3(222.8 + i * 1.6, 3.7, z)), nervure)
		(lots["liaison"] as Fab.Lot).boite(Vector3(7.6, 0.05, 0.05), Fab.t_pos(Vector3(226.0, 3.2, z + (0.08 if z < 14.0 else -0.08))), Fab.emissif("filet_liaison", Color("#6fb0ff"), 1.6))


func _eclairer() -> void:
	for z in ZONES:
		var c := (ZONES[z] as Rect2).get_center()
		var d: Dictionary = AMBIANCES[z]["lampes"]
		var i := 0
		for place in d["places"]:
			var q: Vector2 = c + place
			var y := _luminaire(z, d["forme"], q, d["couleur"])
			i += 1
			_lampe("Lampe_%s_%d" % [z, i], Vector3(q.x, y, q.y), d["couleur"], d["energie"], d["portee"], COUCHES[z])
	# La lampe basse du conseil et la table lumineuse éclairent vraiment.
	_lampe("Lampe_table_decision", Vector3(216.0, 2.1, 14.2), Color("#ffe2b0"), 1.9, 5.0, COUCHES["decision"])
	_lampe("Lampe_ecrans", Vector3(218.5, 1.5, 10.3), Color("#5c9ae0"), 0.8, 3.5, COUCHES["decision"])
	_lampe("Lampe_table_lumineuse", Vector3(205.3, 1.5, 14.5), Color("#eef4ff"), 1.0, 3.2, COUCHES["traces"])
	# Une petite lampe blanche par borne : ce qui se lit est toujours éclairé.
	for id in BORNES:
		var b: Dictionary = BORNES[id]
		var t := Fab.t_pos(b["pos"], Vector3(0, float(b["angle"]), 0))
		_lampe("Lampe_" + id, t * Vector3(0, 2.4, 0.9), Color("#fff2dc"), 0.6, 3.0, COUCHES[b["zone"]])


## Pose le luminaire et rend la hauteur de sa lumière.
func _luminaire(zone: String, forme: String, q: Vector2, couleur: Color) -> float:
	var lot: Fab.Lot = lots[zone]
	var h := hauteur(zone)
	var vif := Fab.emissif("luminaire_controle_" + zone, couleur, 1.5)
	var noir := Fab.simple("luminaire_noir_controle", Color("#1d1e20"), 0.5)
	match forme:
		"plafonnier":
			lot.cylindre(0.24, 0.06, Fab.t_pos(Vector3(q.x, h - 0.03, q.y)), vif, 20)
		"suspendue":
			lot.cylindre(0.01, 1.0, Fab.t_pos(Vector3(q.x, h - 0.5, q.y)), noir, 6)
			var cone := CylinderMesh.new()
			cone.top_radius = 0.07
			cone.bottom_radius = 0.34
			cone.height = 0.24
			cone.radial_segments = 20
			cone.rings = 1
			lot.ajouter(cone, Fab.t_pos(Vector3(q.x, h - 1.1, q.y)), noir)
			lot.cylindre(0.26, 0.02, Fab.t_pos(Vector3(q.x, h - 1.225, q.y)), vif, 20)
			return h - 1.35
		"neon":
			lot.boite(Vector3(0.22, 0.05, 1.5), Fab.t_pos(Vector3(q.x, 2.78, q.y)), noir)
			lot.boite(Vector3(0.06, 0.05, 1.4), Fab.t_pos(Vector3(q.x, 2.74, q.y)), vif)
			for cote in [-0.6, 0.6]:
				lot.cylindre(0.006, h - 2.8, Fab.t_pos(Vector3(q.x, (h + 2.8) / 2, q.y + cote)), noir, 6)
			return 2.6
		"globe":
			lot.cylindre(0.008, 0.3, Fab.t_pos(Vector3(q.x, h - 0.15, q.y)), noir, 6)
			var boule := SphereMesh.new()
			boule.radius = 0.17
			boule.height = 0.34
			boule.radial_segments = 20
			boule.rings = 10
			lot.ajouter(boule, Fab.t_pos(Vector3(q.x, h - 0.45, q.y)), vif)
			return h - 0.6
		"inactinique":
			lot.boite(Vector3(0.34, 0.16, 0.22), Fab.t_pos(Vector3(q.x, h - 0.08, q.y)), noir)
			lot.boite(Vector3(0.28, 0.02, 0.16), Fab.t_pos(Vector3(q.x, h - 0.165, q.y)), vif)
			return h - 0.4
		"dalle":
			for dz in [-2.5, 0.9]:
				lot.boite(Vector3(1.6, 0.03, 1.6), Fab.t_pos(Vector3(q.x, h - 0.012, q.y + dz)), vif)
		"applique":
			lot.cylindre(0.12, 0.08, Fab.t_pos(Vector3(q.x, h - 0.04, q.y)), noir, 16)
			lot.cylindre(0.09, 0.02, Fab.t_pos(Vector3(q.x, h - 0.085, q.y)), vif, 16)
			return h - 0.6
		"verriere":
			lot.boite(Vector3(3.6, 0.03, 4.4), Fab.t_pos(Vector3(q.x, h - 0.012, q.y)), vif)
			for i in 4:
				lot.boite(Vector3(0.05, 0.05, 4.4), Fab.t_pos(Vector3(q.x - 1.8 + i * 1.2, h - 0.04, q.y)), noir)
	return h - 0.45


func _lampe(nom: String, pos: Vector3, couleur: Color, energie: float, portee: float, couche: int) -> void:
	var l := OmniLight3D.new()
	l.name = nom
	l.light_color = couleur
	l.light_energy = energie
	l.omni_range = portee
	l.omni_attenuation = 1.1
	l.light_cull_mask = couche | 3
	l.position = pos
	lumieres.add_child(l)


# =========================================================================
# Règles de déplacement
# =========================================================================

static func nom_zone(p: Vector3) -> String:
	for z in ZONES:
		if (ZONES[z] as Rect2).has_point(Vector2(p.x, p.z)):
			return z
	return ""


## Aucun adversaire dans la maquette : tout y est sûr.
static func zone_sure(p: Vector3) -> bool:
	return nom_zone(p) != ""


func zone_accessible(zone: String, _vus := {}) -> bool:
	if zone == "sas_pavillon":
		return true
	if _vus.has(zone):
		return false
	_vus[zone] = true
	for nom in bloqueurs:
		if not porte_ouverte(nom):
			continue
		var p: Dictionary = PORTES[nom]
		if p["vers"] == zone and zone_accessible(p["de"], _vus):
			return true
		if p["de"] == zone and zone_accessible(p["vers"], _vus):
			return true
	return false


## Emprise au sol d'une borne (rectangle droit : les bornes sont tournées par quarts de tour).
static func emprise_borne(id: String) -> Rect2:
	var b: Dictionary = BORNES[id]
	var t := Vector2(b["largeur"], PROFONDEUR_POSTE)
	if absf(float(b["angle"])) == 90.0:
		t = Vector2(t.y, t.x)
	return Rect2(Vector2(b["pos"].x, b["pos"].z) - t / 2, t)


static func emprises() -> Array:
	var r := []
	for m in MEUBLES:
		var t := Vector2(m[1].x, m[1].z)
		r.append(Rect2(m[2] - t / 2, t))
	for id in BORNES:
		r.append(emprise_borne(id))
	return r


## Destination de téléportation permise : au sol, dans un lieu accessible, à 15 cm des murs et des
## meubles, ou sur le seuil d'une porte ouverte.
func destination_permise(p: Vector3) -> bool:
	if p.y > 0.5 or p.y < -0.3:
		return false
	var q := Vector2(p.x, p.z)
	for r in emprises():
		if (r as Rect2).grow(0.15).has_point(q):
			return false
	for z in ZONES:
		if interieur(z).grow(-0.15).has_point(q):
			return zone_accessible(z)
	for nom in bloqueurs:
		var d := repere_porte(nom).affine_inverse() * Vector3(p.x, 0, p.z)
		if absf(d.x) < L_PORTE / 2 - 0.15 and absf(d.z) < E / 2 + 0.2:
			return porte_ouverte(nom) and zone_accessible(PORTES[nom]["de"])
	return false


func dans_limites(p: Vector3) -> bool:
	if p.y < -0.3 or p.y > hauteur("liaison") + 0.3:
		return false
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E).has_point(Vector2(p.x, p.z)):
			return true
	return false


func dans_meuble_ferme(_p: Vector3) -> bool:
	return false


## Une capsule de joueur (rayon 0,3 m, 1,7 m) tient ici sans toucher le décor.
func volume_libre(pos: Vector3) -> bool:
	if not is_inside_tree():
		return false
	var q := PhysicsShapeQueryParameters3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.3
	c.height = 1.7
	q.shape = c
	q.transform = Transform3D(Basis.IDENTITY, pos + Vector3(0, 0.9, 0))
	q.collision_mask = Interaction.MASQUE_MONDE
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _zone_joueur(nom: String, r: Rect2) -> Area3D:
	var a := Area3D.new()
	a.name = nom
	a.collision_layer = 0
	a.collision_mask = Interaction.MASQUE_JOUEUR
	a.position = Vector3(r.get_center().x, 1.0, r.get_center().y)
	add_child(a)
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(r.size.x, 2.0, r.size.y)
	cs.shape = b
	a.add_child(cs)
	return a


## Le corps réel du joueur (groupe « corps_joueur »), jamais la tête ni les mains.
func corps_joueur() -> Node3D:
	if zone_niveau == null:
		return null
	for b in zone_niveau.get_overlapping_bodies():
		if (b as Node).is_in_group("corps_joueur"):
			return b as Node3D
	return null


func position_joueur() -> Vector3:
	var c := corps_joueur()
	return Vector3(c.global_position.x, 0, c.global_position.z) if c != null else depart


func corps_au_seuil() -> bool:
	var c := corps_joueur()
	return c != null and ZONE_FINALE.grow(-MARGE_SEUIL).has_point(Vector2(c.global_position.x, c.global_position.z))


func arreter_narration() -> void:
	for tw in _tweens:
		if (tw as Tween).is_valid():
			(tw as Tween).kill()
	_tweens.clear()
	ambiance.arreter()
	extras.arreter()
