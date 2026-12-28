class_name Perimetre
extends Node3D
## Chapitre 10 : « Au-delà du périmètre » (v77 : plan, décor et visite ; v78 : les énigmes, dans
## perimetre_enigmes.gd, et leurs textes dans perimetre_donnees.gd ; v79 : sons dans
## perimetre_ambiance.gd, preuves et bêtises dans perimetre_extras.gd).
##
## Deux façons d'y être, avec le même décor et les mêmes énigmes (v80) :
##   la campagne (« campagne » vrai) : le chapitre 10 de la partie. Jeu est seul à garder les étapes,
##     les notes, les aides, les preuves, les bêtises, la durée et le rapport (perimetre_partie.gd) ;
##   la visite d'essai : hors de la partie, avec son fichier à part (EnigmesPerimetre), par le menu
##     Partie ou « --visite-perimetre ». Rien ne passe de l'une à l'autre.
##
## Plan : le dernier sas du centre de contrôle (reconstruit) s'ouvre enfin dehors, à l'aube. Du quai
## de livraison on arrive à un carrefour, et on choisit son chemin : au nord le bois de bouleaux puis
## l'étang, au sud la vieille voie ferrée puis la halte. Les deux se rejoignent au verger. Il faut
## avoir vu les deux pour continuer ; dès que le premier est fait, un raccourci ramène du verger au
## carrefour. Puis le belvédère, la dernière barrière, la route et son abribus.
## Repère : celui du centre de contrôle prolongé vers l'est. X vers l'est, Z vers le sud, en mètres.
## Le sol où l'on marche est plat, à y = 0 partout : le relief n'est que du décor, hors d'atteinte.
##
## Même contrat que les autres niveaux pour ce qui sert à la visite : destination_permise,
## dans_limites, dans_meuble_ferme, zone_sure, position_joueur, volume_libre, arreter_narration.

const CHAPITRE := 10
const E := 0.18
## Hauteur du dernier sas, le seul lieu couvert.
const H := 3.0
const H_FACADE := 11.0
const H_PORTE := 2.15
const L_PORTE := 1.4
const L_MODELE := 1.10
## Collision des limites, plus haute que ce que l'on voit : on ne passe pas par-dessus un muret.
const H_LIMITE := 4.0
const DEPART := Vector3(231.6, 0.0, 14.5)
const CAP_DEPART := -PI / 2
const HAUT_PARLEUR := Vector3(237.0, 3.2, 12.6)
const EMPRISE := Rect2(230.0, -12.0, 98.0, 47.0)

## Les onze lieux (axes des limites). L'intérieur est ce rectangle rétréci d'une demi-épaisseur.
const ZONES := {
	"sas": Rect2(230, 11, 6, 7),
	"quai": Rect2(236, 8, 12, 13),
	"carrefour": Rect2(248, 8, 20, 13),
	"bois": Rect2(248, -12, 20, 20),
	"etang": Rect2(268, -12, 20, 20),
	"voie": Rect2(248, 21, 20, 14),
	"halte": Rect2(268, 21, 20, 14),
	"verger": Rect2(268, 8, 20, 13),
	"belvedere": Rect2(288, 8, 14, 13),
	"barriere": Rect2(302, 8, 12, 13),
	"route": Rect2(314, 8, 14, 13),
}
const NOMS := {
	"sas": "le dernier sas", "quai": "le quai de livraison", "carrefour": "le carrefour",
	"bois": "le bois de bouleaux", "etang": "l'étang", "voie": "la vieille voie ferrée", "halte": "la halte",
	"verger": "le verger", "belvedere": "le belvédère", "barriere": "la dernière barrière", "route": "la route",
}
## Une couche de rendu par lieu : le soleil n'entre pas dans le sas, dont le plafond n'arrête pas la
## lumière là où il n'y a pas d'ombres (casque autonome).
const COUCHES := {"sas": 4, "quai": 8, "carrefour": 16, "bois": 32, "etang": 64, "voie": 128,
	"halte": 256, "verger": 512, "belvedere": 1024, "barriere": 2048, "route": 4096, "loin": 8192}

## Le sol de chaque lieu. « dalle » : clair, sombre, côté, longueur / largeur, damier, brillance, joint
## (shaders/sol.gdshader). « terrain » : deux couleurs, taches, chemin (shaders/terrain.gdshader).
const SOLS := {
	# Le même béton clair que le sas du centre de contrôle.
	"sas": {"dalle": [Color("#d4d3cd"), Color("#cbcac4"), 1.5, 1.0, 1.0, 0.05, 0.0]},
	# Béton taché, encore l'asile.
	"quai": {"dalle": [Color("#a9a79f"), Color("#9b9a93"), 2.4, 1.0, 1.0, 0.45, 0.0]},
	# Gravier clair, un peu d'herbe : le premier sol qui ne résonne pas.
	"carrefour": {"terrain": [Color("#8d8167"), Color("#a09277"), Color("#6c7040"), Color("#b3a182"), 0.75, 0.42, 2.2, 0.0]},
	# Feuilles mortes et humus.
	"bois": {"terrain": [Color("#6b4a26"), Color("#a87a34"), Color("#3f2f1e"), Color("#6a5238"), 0.55, 0.5, 1.7, 0.0]},
	# Herbe mouillée, vert froid.
	"etang": {"terrain": [Color("#3f5434"), Color("#5a6a40"), Color("#3a3527"), Color("#5c4d36"), 0.4, 0.35, 1.3, 0.8]},
	# Ballast violet et gris, poussière de rouille.
	"voie": {"terrain": [Color("#6b6468"), Color("#837a78"), Color("#6b4a38"), Color("#8a7a66"), 0.6, 0.6, 3.1, 0.0]},
	# Pavés crème, bien rangés.
	"halte": {"dalle": [Color("#c9b48c"), Color("#b59c74"), 0.24, 1.6, 0.6, 0.15, 0.5]},
	# Herbe grasse, un peu jaune.
	"verger": {"terrain": [Color("#6f8436"), Color("#93984a"), Color("#4f6a2c"), Color("#a08a5c"), 0.55, 0.4, 1.5, 0.0]},
	# Plancher de bois gris.
	"belvedere": {"dalle": [Color("#a08a6c"), Color("#8c775b"), 0.16, 90.0, 0.0, 0.05, 0.5]},
	# Enrobé froid, presque bleu.
	"barriere": {"dalle": [Color("#6a7078"), Color("#5f656e"), 3.0, 1.0, 1.0, 0.6, 0.0]},
	# Bas-côté sec ; la chaussée est posée dessus.
	"route": {"terrain": [Color("#8a7d4c"), Color("#a3945c"), Color("#6b6a3a"), Color("#8f8468"), 0.5, 0.45, 1.8, 0.0]},
}
## Chemins de terre battue : x, z du début, x, z de la fin.
const CHEMINS := {
	"carrefour": [Vector4(248, 14.5, 254.6, 14.5), Vector4(254.6, 14.5, 256, 8), Vector4(254.6, 14.5, 256, 21), Vector4(254.6, 14.5, 257.6, 16.4), Vector4(257.6, 16.4, 268, 14.5)],
	"bois": [Vector4(256, 8, 255, 0), Vector4(255, 0, 259, -7), Vector4(259, -7, 264, -4.6), Vector4(264, -4.6, 268, -4)],
	"etang": [Vector4(268, -4, 271, -4), Vector4(278, 3.5, 278, 8)],
	"voie": [Vector4(256, 21, 255, 25), Vector4(255, 25, 268, 26), Vector4(255, 25, 251.5, 24.2)],
	"verger": [Vector4(268, 14.5, 279.6, 14.6), Vector4(279.6, 14.6, 288, 14.5), Vector4(278, 8, 279.6, 14.6), Vector4(281, 21, 279.6, 14.6)],
}
## Creux du décor : l'eau de l'étang, la tranchée de la voie devant la halte. Le regard y descend, le
## corps non : CREUX_SOLIDES les ferme.
const BASSIN := Rect2(271.0, -11.0, 14.5, 14.5)
const TRANCHEE := Rect2(268.0, 30.8, 62.0, 3.6)
const CREUX_SOLIDES := [Rect2(271, -11, 14.5, 5), Rect2(271, -6, 6.2, 1.2), Rect2(271, -3.2, 6.2, 6.7),
	Rect2(280, -6, 5.5, 4), Rect2(278.8, -2, 6.7, 5.5), Rect2(268.1, 30.8, 19.8, 3.6)]

## Limites entre deux lieux ou vers le dehors (""). Tout ce qui n'est pas ici est un mur plein.
const LIMITES := {
	"quai|": "grille", "carrefour|quai": "grille", "bois|carrefour": "lisse",
	"carrefour|voie": "muret", "carrefour|verger": "muret", "bois|": "ronces", "bois|etang": "lisse",
	"etang|": "roseaux", "etang|verger": "haie", "voie|": "ronces", "halte|voie": "palissade", "halte|": "palissade",
	"halte|verger": "palissade", "belvedere|verger": "muret", "belvedere|": "garde_corps", "barriere|belvedere": "beton",
	"barriere|": "beton", "barriere|route": "beton", "route|": "glissiere",
}

## Passages. angle 0 : s'ouvre vers le nord ; 180 : vers le sud ; -90 : vers l'est ; 90 : vers l'ouest.
## « si » : étapes à avoir faites ; vide : on l'ouvre à la main. « un_de » : une seule de ces étapes
## suffit. « genre » : porte, fer, bois, rustique ou bras (la barrière qui se lève).
const PORTES := {
	"dehors": {"de": "sas", "vers": "quai", "centre": Vector3(236, 0, 14.5), "angle": -90.0, "plaque": "SORTIE", "retour": "CENTRE DE CONTRÔLE", "genre": "porte", "si": []},
	"quai": {"de": "quai", "vers": "carrefour", "centre": Vector3(248, 0, 14.5), "angle": -90.0, "plaque": "LE CARREFOUR", "retour": "LE QUAI", "genre": "fer", "si": ["E73"]},
	"bois": {"de": "carrefour", "vers": "bois", "centre": Vector3(256, 0, 8), "angle": 0.0, "plaque": "LE BOIS", "retour": "LE CARREFOUR", "genre": "rustique", "si": ["E73"]},
	"voie": {"de": "carrefour", "vers": "voie", "centre": Vector3(256, 0, 21), "angle": 180.0, "plaque": "LA VOIE", "retour": "LE CARREFOUR", "genre": "bois", "si": ["E73"]},
	"etang": {"de": "bois", "vers": "etang", "centre": Vector3(268, 0, -4), "angle": -90.0, "plaque": "L'ÉTANG", "retour": "LE BOIS", "genre": "rustique", "si": ["E74"]},
	"halte": {"de": "voie", "vers": "halte", "centre": Vector3(268, 0, 26), "angle": -90.0, "plaque": "LA HALTE", "retour": "LA VOIE", "genre": "bois", "si": ["E76"]},
	"verger_nord": {"de": "etang", "vers": "verger", "centre": Vector3(278, 0, 8), "angle": 180.0, "plaque": "LE VERGER", "retour": "L'ÉTANG", "genre": "rustique", "si": ["E75"]},
	"verger_sud": {"de": "halte", "vers": "verger", "centre": Vector3(281, 0, 21), "angle": 0.0, "plaque": "LE VERGER", "retour": "LA HALTE", "genre": "bois", "si": ["E77"]},
	"raccourci": {"de": "verger", "vers": "carrefour", "centre": Vector3(268, 0, 14.5), "angle": 90.0, "plaque": "LE CARREFOUR", "retour": "LE VERGER — RACCOURCI", "genre": "rustique", "si": [], "un_de": ["E75", "E77"]},
	"belvedere": {"de": "verger", "vers": "belvedere", "centre": Vector3(288, 0, 14.5), "angle": -90.0, "plaque": "LE BELVÉDÈRE", "retour": "LE VERGER", "genre": "rustique", "si": ["E78"]},
	"barriere": {"de": "belvedere", "vers": "barriere", "centre": Vector3(302, 0, 14.5), "angle": -90.0, "plaque": "LA BARRIÈRE", "retour": "LE BELVÉDÈRE", "genre": "fer", "si": ["E79"]},
	"route": {"de": "barriere", "vers": "route", "centre": Vector3(314, 0, 14.5), "angle": -90.0, "plaque": "", "retour": "", "genre": "bras", "largeur": 4.0, "si": ["E80"]},
	"controle": {"de": "sas", "vers": "", "centre": Vector3(230, 0, 14.5), "angle": 90.0, "plaque": "CENTRE DE CONTRÔLE", "genre": "porte", "condamnee": true},
}

## Un poste par énigme (E73 à E80), dessiné par EnigmesPerimetre._poste.
const BORNES := {
	"E73": {"zone": "quai", "pos": Vector3(242.5, 0, 8.5), "angle": 0.0, "titre": "LE REGISTRE DU QUAI", "si": [], "largeur": 2.0, "haut": 1.06,
		"bois": Color("#7d7f7a"), "bord": Color("#4a5a50"),
		"consigne": "Cinq sorties cette nuit, cinq retours. Une ligne ment. Regarde ce qui manque sur le quai.",
		"fait": "Quelqu'un est sorti avant toi, à 4 h 40. Le portillon du quai s'ouvre. Au carrefour, deux chemins : le bois ou la voie ferrée. Prends celui que tu veux."},
	"E74": {"zone": "bois", "pos": Vector3(259.4, 0, -10.6), "angle": 0.0, "titre": "LES BALISES", "si": ["E73"], "largeur": 2.0, "haut": 1.1,
		"bois": Color("#6b5640"), "bord": Color("#4c3b28"),
		"consigne": "Quelqu'un a marqué les bouleaux. Suis ses flèches, puis trace le même chemin ici.",
		"fait": "Un mot est accroché au dernier bouleau. Il est au carnet. Le passage vers l'étang s'ouvre, à l'est."},
	"E75": {"zone": "etang", "pos": Vector3(278.6, 0, -5.5), "angle": 0.0, "titre": "LA PASSERELLE", "si": ["E74"], "largeur": 2.1, "haut": 1.0,
		"bois": Color("#7a6d58"), "bord": Color("#3d5a5c"),
		"consigne": "L'eau cache quelque chose. Amène son niveau au trait rouge. Essaie, rien ne casse.",
		"fait": "Un panneau sort de l'eau, à droite : « Sortie des témoins ». Le verger s'ouvre, au sud. Le raccourci vers le carrefour aussi."},
	"E76": {"zone": "voie", "pos": Vector3(248.6, 0, 24.2), "angle": 90.0, "titre": "L'AIGUILLAGE", "si": ["E73"], "largeur": 2.0, "haut": 1.08,
		"bois": Color("#6a5f5a"), "bord": Color("#8a4a30"),
		"consigne": "Range les wagons à la halte. Règle n° 1 : le VIDE ferme la marche.",
		"fait": "Le signal passe au vert. Le portillon de la halte s'ouvre, à l'est."},
	"E77": {"zone": "halte", "pos": Vector3(287.2, 0, 26.4), "angle": -90.0, "titre": "L'HORLOGE ARRÊTÉE", "si": ["E76"], "largeur": 2.0, "haut": 1.02,
		"bois": Color("#d9d2bd"), "bord": Color("#2f5d46"),
		"consigne": "Quand le car passe, quelle heure est-il à l'asile ?",
		"fait": "6 h 29 à l'asile : voilà pourquoi tout le monde rate le car. Le verger s'ouvre, au nord. Le raccourci vers le carrefour aussi."},
	"E78": {"zone": "verger", "pos": Vector3(278.4, 0, 19.6), "angle": 180.0, "titre": "LES CINQ POMMIERS", "si": ["E75", "E77"], "largeur": 2.0, "haut": 0.92,
		"bois": Color("#8a7350"), "bord": Color("#5f7a34"),
		"consigne": "Accroche chaque étiquette à son arbre.",
		"fait": "Quatre arbres ont leur nom. Le cinquième a un numéro. Le belvédère s'ouvre, à l'est."},
	"E79": {"zone": "belvedere", "pos": Vector3(293.0, 0, 8.6), "angle": 0.0, "titre": "LA LONGUE-VUE", "si": ["E78"], "largeur": 2.0, "haut": 1.06,
		"bois": Color("#a08a6c"), "bord": Color("#b08a3c"),
		"consigne": "Tourne la longue-vue. Pour chaque phrase, note la bonne direction.",
		"fait": "Ce qui surveille, ce qui dort, ce qui attend : tout est à sa place. Le portillon de la barrière s'ouvre."},
	"E80": {"zone": "barriere", "pos": Vector3(308.6, 0, 8.6), "angle": 0.0, "titre": "LA DERNIÈRE BARRIÈRE", "si": ["E79"], "largeur": 2.1, "haut": 1.04,
		"bois": Color("#8f959b"), "bord": Color("#a3352c"),
		"consigne": "Coupe les appareils dans l'ordre, puis lance le moteur. L'asile ne doit rien remarquer.",
		"fait": "Pas une sonnerie. La barrière se lève. La route est juste derrière."},
}
## Ce qui manque quand une borne ou un portillon refuse.
const MANQUE := {
	"E73": "Commence par le registre, sur le quai.",
	"E74": "Il manque les balises, dans le bois.",
	"E75": "Il manque la passerelle, à l'étang. On y va par le bois.",
	"E76": "Il manque l'aiguillage, sur la voie ferrée.",
	"E77": "Il manque l'horloge, à la halte. On y va par la voie ferrée.",
	"E78": "Il manque les cinq pommiers, au verger.",
	"E79": "Il manque la longue-vue, au belvédère.",
	"E80": "La barrière est encore baissée.",
}
const PROFONDEUR_POSTE := 0.56

## Ce qui est solide : [lieu, taille droite, centre au sol (x, z), modèle, angle]. Modèle vide : une
## boîte seule, pour un morceau d'un grand modèle posé dans HABILLAGE.
const MEUBLES := [
	["sas", Vector3(1.8, 0.45, 0.45), Vector2(233.0, 11.4), "banc_sas", 0.0],
	["quai", Vector3(0.3, 2.9, 3.0), Vector2(236.26, 18.6), "PeRideauFer", 90.0],
	["quai", Vector3(1.4, 0.9, 0.7), Vector2(239.6, 20.3), "PeFuts", 0.0],
	["quai", Vector3(0.81, 1.16, 0.62), Vector2(241.4, 20.3), "Caisses", 0.0],
	["quai", Vector3(0.6, 1.2, 0.6), Vector2(237.0, 10.0), "PeDiable", 40.0],
	# Les bottes et les lanternes de l'énigme E73, dessinées par EnigmesPerimetre.
	["quai", Vector3(1.94, 1.2, 0.4), Vector2(239.4, 8.45), "", 0.0],
	["quai", Vector3(1.6, 1.9, 0.3), Vector2(245.5, 8.36), "", 0.0],
	["quai", Vector3(0.35, 3.95, 0.35), Vector2(246.4, 20.0), "Lampadaire", 0.0],
	["carrefour", Vector3(0.5, 2.88, 0.5), Vector2(259.4, 13.4), "PeIndicateur", 0.0],
	["carrefour", Vector3(1.8, 2.1, 0.6), Vector2(251.6, 9.0), "PePlan", 0.0],
	["carrefour", Vector3(1.8, 0.91, 0.6), Vector2(262.6, 19.9), "Banc", 180.0],
	["bois", Vector3(3.2, 0.5, 0.6), Vector2(262.6, 2.8), "PeTroncCouche", 0.0],
	["bois", Vector3(0.9, 0.45, 0.9), Vector2(254.0, -5.4), "PeSouche", 0.0],
	["etang", Vector3(0.6, 0.91, 1.8), Vector2(269.0, 3.6), "Banc", 90.0],
	["etang", Vector3(0.9, 0.45, 0.9), Vector2(284.4, 5.8), "PeSouche", 70.0],
	["voie", Vector3(5.8, 3.4, 2.7), Vector2(254.4, 31.0), "PeWagon", 180.0],
	["voie", Vector3(0.95, 1.3, 2.3), Vector2(265.6, 31.0), "PeHeurtoir", 0.0],
	["voie", Vector3(0.8, 1.2, 0.5), Vector2(260.6, 28.7), "PeAiguille", 0.0],
	["voie", Vector3(0.6, 4.6, 0.6), Vector2(262.4, 33.8), "PeSignal", 180.0],
	["halte", Vector3(6.1, 4.6, 2.9), Vector2(274.0, 22.6), "PeHalte", 0.0],
	["halte", Vector3(0.26, 2.9, 0.26), Vector2(273.1, 28.4), "", 0.0],
	["halte", Vector3(0.26, 2.9, 0.26), Vector2(276.9, 28.4), "", 0.0],
	["halte", Vector3(1.8, 0.91, 0.6), Vector2(275.0, 28.0), "Banc", 0.0],
	["halte", Vector3(0.6, 2.95, 0.6), Vector2(282.0, 29.4), "PeHorloge", 0.0],
	["halte", Vector3(0.6, 1.2, 0.6), Vector2(278.4, 22.0), "PeDiable", -20.0],
	["verger", Vector3(1.8, 0.76, 1.5), Vector2(275.0, 11.4), "PeTablePique", 0.0],
	["verger", Vector3(0.95, 2.1, 1.15), Vector2(285.2, 11.0), "PeEchelle", 0.0],
	["verger", Vector3(1.1, 0.6, 0.6), Vector2(281.0, 11.0), "PeCagettes", 0.0],
	["verger", Vector3(0.6, 1.1, 0.6), Vector2(269.0, 9.0), "PeRuche", 20.0],
	["verger", Vector3(0.6, 1.1, 0.6), Vector2(270.2, 8.8), "PeRuche", 0.0],
	["verger", Vector3(0.6, 1.1, 0.6), Vector2(269.0, 10.3), "PeRuche", 75.0],
	["belvedere", Vector3(0.7, 1.6, 0.85), Vector2(298.6, 19.9), "PeLongueVue", 180.0],
	["belvedere", Vector3(1.2, 0.9, 1.2), Vector2(294.4, 19.2), "PeOrientation", 0.0],
	["belvedere", Vector3(1.8, 0.91, 0.6), Vector2(290.6, 17.6), "Banc", 0.0],
	["barriere", Vector3(2.4, 2.8, 2.2), Vector2(304.9, 10.2), "PeGuerite", 0.0],
	["barriere", Vector3(1.8, 0.8, 0.6), Vector2(306.4, 19.0), "PeBloc", 0.0],
	["barriere", Vector3(1.8, 0.8, 0.6), Vector2(309.6, 18.2), "PeBloc", 0.0],
	["barriere", Vector3(0.5, 5.0, 0.5), Vector2(303.0, 20.2), "PeProjecteur", 125.0],
	["barriere", Vector3(0.5, 1.1, 0.5), Vector2(313.5, 17.0), "PePiedBarriere", -90.0],
	["route", Vector3(0.12, 2.4, 3.4), Vector2(326.66, 14.5), "", 0.0],
	["route", Vector3(0.75, 2.4, 0.12), Vector2(326.32, 12.9), "", 0.0],
	["route", Vector3(0.75, 2.4, 0.12), Vector2(326.32, 16.1), "", 0.0],
	["route", Vector3(0.42, 0.5, 2.8), Vector2(326.38, 14.5), "", 0.0],
	["route", Vector3(0.4, 2.6, 0.4), Vector2(323.6, 11.4), "PePoteauBus", -90.0],
	["route", Vector3(0.3, 0.7, 0.45), Vector2(324.0, 19.4), "PeBorneKm", -90.0],
]
## Les arbres où l'on marche : [lieu, modèle, x, z, échelle, angle]. Un tronc de 40 cm est solide.
const ARBRES := [
	["carrefour", "ArbreErable", 264.4, 10.8, 1.1, 40.0],
	["bois", "PeBouleau", 250.4, 5.2, 1.0, 0.0], ["bois", "PeBouleau", 252.0, -1.6, 1.12, 80.0],
	["bois", "PeBouleau", 249.8, -7.2, 0.95, 200.0], ["bois", "PeBouleau", 254.2, -10.0, 1.05, 140.0],
	["bois", "PeBouleau", 259.6, 5.0, 1.08, 260.0], ["bois", "PeBouleau", 260.2, -1.2, 1.0, 20.0],
	["bois", "PeBouleau", 266.2, 5.2, 0.92, 310.0], ["bois", "PeBouleau", 265.6, -9.8, 1.1, 60.0],
	["bois", "PeBouleau", 256.6, -4.2, 0.98, 170.0], ["bois", "PeBouleau", 264.4, 0.4, 1.05, 110.0],
	["bois", "PeBouleauJeune", 252.6, 2.4, 1.0, 30.0], ["bois", "PeBouleauJeune", 262.8, -7.8, 1.1, 90.0],
	["bois", "PeBouleauJeune", 249.6, 1.0, 0.9, 210.0], ["bois", "PeSapin", 257.4, 1.8, 0.75, 0.0],
	["etang", "PeSapin", 286.8, -9.6, 0.9, 50.0], ["etang", "PeBouleauJeune", 269.4, -9.6, 1.1, 10.0],
	["halte", "ArbreTilleul", 285.6, 23.2, 0.85, 0.0],
	["verger", "PePommier", 272.4, 18.6, 0.95, 0.0], ["verger", "PePommier", 275.6, 17.6, 0.9, 130.0],
	["verger", "PePommier", 284.6, 18.2, 1.0, 220.0], ["verger", "PePommier", 283.0, 10.4, 0.92, 80.0],
	["verger", "PePommier", 271.6, 12.0, 0.9, 300.0],
]
## Ce qui n'est pas solide, ou dont la boîte est donnée à part : [lieu, modèle, position, angle].
const HABILLAGE := [
	["halte", "PeAuvent", Vector3(275.0, 0, 28.4), 0.0],
	["route", "PeAbribus", Vector3(325.9, 0, 14.5), -90.0],
	["etang", "PeBarque", Vector3(274.2, -0.32, 0.4), 28.0],
]
## Les bras du poteau du carrefour : texte, hauteur, angle (0 : l'est ; 90 : le nord).
const FLECHES := [["LE BOIS · L'ÉTANG", 2.5, 90.0], ["LA VOIE · LA HALTE", 2.24, -90.0], ["LA ROUTE 0,1 km", 1.98, 0.0], ["L'ASILE", 1.72, 180.0]]

## Ce que l'on entend sous la semelle ; ailleurs, le pas habituel (béton, pavés, enrobé).
const PAS := {"carrefour": "gravier", "bois": "feuilles", "etang": "herbe", "voie": "gravier", "verger": "herbe",
	"belvedere": "bois", "route": "herbe"}

## Fin de la visite : le corps entier sous l'abribus.
const ZONE_FINALE := Rect2(323.4, 12.2, 3.0, 4.6)
const MARGE_SEUIL := 0.25
const ANGLE_OUVERT := 95.0
const ANGLE_PASSAGE := 80.0
const DUREE_PORTE := 1.6

const FICHIERS := ["res://modeles/perimetre.glb", "res://modeles/cour.glb"]
const CIEL := "res://textures/ciel_aube.png"
## D'où vient le soleil : de l'est, un peu au nord. Plus haut que celui du ciel peint, sinon le sol
## serait presque noir.
const SOLEIL := Vector3(-0.93, -0.33, 0.16)
## Au-delà, les herbes et les petits détails ne sont plus dessinés.
const DISTANCE_PETITS := 30.0
const DISTANCE_GRANDS := 60.0
## Un texte ne se lit plus au-delà.
const DISTANCE_TEXTES := 16.0
## Le grand terrain du décor, en carreaux de 10 m, et la partie laissée vide pour les creux.
const TERRAIN := Rect2(110.0, -200.0, 470.0, 440.0)
const TROU_TERRAIN := Rect2(260.0, -20.0, 70.0, 60.0)

## Les villages de la vallée : x, z, angle.
const VILLAGES := {"PeHameau": [Vector3(352, 104, 15), Vector3(385, 122, 200), Vector3(428, 44, 90), Vector3(452, 12, 250)],
	"PeClocher": [Vector3(366, 92, 30), Vector3(440, 28, 100)]}

signal fin_visite
signal fin_chapitre

var monde: StaticBody3D
var objets_noeud: Node3D
var lumieres: Node3D
var soleil: DirectionalLight3D
var lots: Dictionary = {}
var decor: DecorGlb
var vantaux: Dictionary = {}
var bloqueurs: Dictionary = {}
var enigmes: EnigmesPerimetre
var ambiance: AmbiancePerimetre
var extras: ExtrasPerimetre
## Le bilan, figé à l'abribus.
var rapport: Dictionary = {}
## Le regard du joueur (donné par la scène principale).
var lire_cap := Callable()
## Où l'on commence : le sas, ou l'endroit où l'on avait laissé la visite.
var depart := DEPART
var cap_depart := CAP_DEPART
var zone_niveau: Area3D
var chapitre_fini := false
## Vrai dans la campagne ; à choisir avant l'ajout à la scène.
var campagne := false
## Étapes de la visite déjà faites (E73 à E80), dans l'ordre choisi par le joueur.
var faits: Array = []
## Lieux où le joueur est vraiment passé.
var visites: Dictionary = {}
var duree := 0.0
var _lieu := ""
var _eau: MeshInstance3D
var _barque: Node3D
var _ouvertes: Dictionary = {}
var _en_ouverture: Dictionary = {}
var _voyants: Dictionary = {}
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
	decor = DecorGlb.new(self, COUCHES, FICHIERS)
	for z in COUCHES:
		lots[z] = Fab.Lot.new()
	_sols()
	_creux()
	for s in segments():
		_limite(s)
	for nom in PORTES:
		_porte(nom)
	for m in MEUBLES:
		_meuble(m)
	for a in ARBRES:
		_arbre(a)
	for h in HABILLAGE:
		var n := decor.poser(h[0], h[1], Fab.t_pos(h[2], Vector3(0, h[3], 0)))
		if h[1] == "PeBarque":
			_barque = n
	enigmes = EnigmesPerimetre.new(self)
	add_child(enigmes)
	enigmes.construire()
	ambiance = AmbiancePerimetre.new(self)
	add_child(ambiance)
	ambiance.construire()
	extras = ExtrasPerimetre.new(self)
	add_child(extras)
	extras.construire()
	_voyants_poser()
	_details()
	_vegetation()
	_asile()
	_lointain()
	_eclairer()
	for l in find_children("*", "Label3D", true, false):
		if (l as Label3D).visibility_range_end == 0.0:
			(l as Label3D).visibility_range_end = l.get_meta("vue", DISTANCE_TEXTES)
	Charte.poser_repere(self, lots["sas"], CHAPITRE, Fab.t_pos(Vector3(235.91, 1.6, 12.6), Vector3(0, -90, 0)))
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
		if z == "belvedere" and _lieu != z:
			enigmes.rafraichir_vue()
		if z == "quai" and not visites.has(z) and enigmes.courrier != "":
			Jeu.dire("À côté de la porte, une lettre dépasse d'une boîte jaune.", 6.0)
		_lieu = z
		visites[z] = true
	if faits.has("E80") and porte_ouverte("route") and corps_au_seuil():
		franchir_seuil()


## L'arrivée à l'abribus, une seule fois : le rapport est figé avant le fondu.
func franchir_seuil() -> void:
	if chapitre_fini or not faits.has("E80"):
		return
	enigmes._ajouter("C106")
	chapitre_fini = true
	arreter_narration()
	if campagne:
		Jeu.figer_bilan()
		Jeu.poser(PartiePerimetre.FIN)
		Jeu.sauvegarder()
		fin_chapitre.emit()
		return
	rapport = {"duree": duree, "lieux": visites.size(), "notes": enigmes.notes.size(), "aides": enigmes.aides.values().reduce(func(a, b): return a + b, 0),
		"preuves": extras.preuves.size(), "betises": extras.betises.size()}
	fin_visite.emit()


## Campagne : le dehors tel que la partie relue le décrit, sans son ni animation.
func restaurer_etat() -> void:
	enigmes.restaurer(PartiePerimetre.etat_complet())
	if Jeu.a(PartiePerimetre.FIN):
		chapitre_fini = true
		Jeu.figer_bilan()


# =========================================================================
# Ciel (un seul WorldEnvironment : celui de la scène principale)
# =========================================================================

## L'aube : ciel peint (outils/modeles/perimetre.py), brume chaude, lumière ambiante du ciel.
static func regler_environnement(e: Environment, mobile: bool) -> void:
	var s := Sky.new()
	var tex: Texture2D = load(CIEL) if ResourceLoader.exists(CIEL) else null
	if tex != null:
		var pano := PanoramaSkyMaterial.new()
		pano.panorama = tex
		s.sky_material = pano
	else:
		var ciel := ProceduralSkyMaterial.new()
		ciel.sky_top_color = Color("#3c5478")
		ciel.sky_horizon_color = Color("#e8b088")
		ciel.ground_bottom_color = Color("#3a3a36")
		ciel.ground_horizon_color = Color("#a08a78")
		s.sky_material = ciel
	s.radiance_size = Sky.RADIANCE_SIZE_64 if mobile else Sky.RADIANCE_SIZE_128
	e.sky = s
	e.background_mode = Environment.BG_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_sky_contribution = 0.9
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.fog_enabled = true
	e.fog_light_color = Color("#cfa58c")
	e.fog_density = 0.0042
	e.fog_sky_affect = 0.0
	e.volumetric_fog_density = 0.004


# =========================================================================
# Sols, creux, relief
# =========================================================================

static func interieur(zone: String) -> Rect2:
	return (ZONES[zone] as Rect2).grow(-E / 2)


static func sol_de(zone: String) -> ShaderMaterial:
	var s: Dictionary = SOLS[zone]
	if s.has("dalle"):
		var m := Fab.shader_mat("res://shaders/sol.gdshader")
		var d: Array = s["dalle"]
		for i in 7:
			m.set_shader_parameter(["clair", "sombre", "taille", "rapport", "damier_force", "humidite", "decalage"][i], d[i])
		return m
	return _terrain(s["terrain"], CHEMINS.get(zone, []))


static func _terrain(t: Array, chemins: Array) -> ShaderMaterial:
	var m := Fab.shader_mat("res://shaders/terrain.gdshader")
	for i in 8:
		m.set_shader_parameter(["couleur_a", "couleur_b", "couleur_c", "couleur_chemin", "taches", "grain", "echelle_grain", "humidite"][i], t[i])
	var v := PackedVector4Array()
	for i in 6:
		v.append(chemins[i] if i < chemins.size() else Vector4.ZERO)
	m.set_shader_parameter("chemins", v)
	m.set_shader_parameter("nb_chemins", chemins.size())
	return m


## Ce qui reste d'un rectangle quand on lui retire des trous, en rectangles.
static func decouper(r: Rect2, trous: Array) -> Array:
	var xs := [r.position.x, r.end.x]
	var zs := [r.position.y, r.end.y]
	for t in trous:
		for x in [t.position.x, t.end.x]:
			if x > r.position.x and x < r.end.x and not xs.has(x):
				xs.append(x)
		for z in [t.position.y, t.end.y]:
			if z > r.position.y and z < r.end.y and not zs.has(z):
				zs.append(z)
	xs.sort()
	zs.sort()
	var res := []
	for j in zs.size() - 1:
		var debut := NAN
		for i in xs.size():
			var plein := false
			if i < xs.size() - 1:
				var c := Vector2((xs[i] + xs[i + 1]) / 2, (zs[j] + zs[j + 1]) / 2)
				plein = not trous.any(func(t): return (t as Rect2).has_point(c))
			if plein and is_nan(debut):
				debut = xs[i]
			elif not plein and not is_nan(debut):
				res.append(Rect2(debut, zs[j], xs[i] - debut, zs[j + 1] - zs[j]))
				debut = NAN
	return res


func _sols() -> void:
	for z in ZONES:
		var mat := sol_de(z)
		for r in decouper(ZONES[z], [BASSIN, TRANCHEE]):
			var c: Vector2 = r.get_center()
			(lots[z] as Fab.Lot).boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, -0.05, c.y)), mat)
	# Un seul sol solide sous tout le chapitre, plat : marche et téléportation ne tombent jamais.
	var e := EMPRISE.get_center()
	Fab.collision(monde, Vector3(EMPRISE.size.x + 0.6, 0.1, EMPRISE.size.y + 0.6), Vector3(e.x, -0.05, e.y))
	# Le plafond du sas.
	var s := (ZONES["sas"] as Rect2).get_center()
	(lots["sas"] as Fab.Lot).boite(Vector3(6, 0.1, 7), Fab.t_pos(Vector3(s.x, H + 0.05, s.y)), Fab.simple("plafond_perimetre", Color("#e6e6e2"), 0.9))
	Fab.collision(monde, Vector3(6, 0.1, 7), Vector3(s.x, H + 0.05, s.y))


## L'étang et la tranchée de la voie : un fond plus bas que le sol, des bords, et des boîtes qui
## retiennent le corps du joueur.
func _creux() -> void:
	for r in CREUX_SOLIDES:
		var c: Vector2 = r.get_center()
		Fab.collision(monde, Vector3(r.size.x, 1.2, r.size.y), Vector3(c.x, 0.6, c.y))
	# L'étang : un fond de vase, des bords, et l'eau à part : elle bouge avec les vannes (E75).
	var vase := Fab.simple("berge", Color("#3a2f22"), 1.0)
	_fosse("etang", BASSIN, 1.05, vase, vase)
	_eau = Fab.boite(self, Vector3(BASSIN.size.x, 0.02, BASSIN.size.y), Vector3(BASSIN.get_center().x, -0.23, BASSIN.get_center().y), Fab.simple("eau_etang", Color("#1c2a2c"), 0.06, 0.55))
	_eau.name = "Eau"
	_eau.layers = COUCHES["etang"]
	_eau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Une marche de vase le long des bords : les roseaux y restent plantés quand l'eau descend.
	for m in [[Vector2(278.25, -10.3), Vector2(14.5, 1.4)], [Vector2(284.9, -3.75), Vector2(1.2, 14.5)], [Vector2(273.8, 2.95), Vector2(5.6, 1.1)]]:
		(lots["etang"] as Fab.Lot).boite(Vector3(m[1].x, 0.8, m[1].y), Fab.t_pos(Vector3(m[0].x, -0.66, m[0].y)), vase)
	_fosse("halte", TRANCHEE, 0.85, _terrain([Color("#6b6468"), Color("#837a78"), Color("#6b4a38"), Color("#8a7a66"), 0.6, 0.6, 3.1, 0.0], []), CourSilence.beton_cour())


func _fosse(zone: String, r: Rect2, fond: float, mat: Material, bord: Material) -> void:
	var lot: Fab.Lot = lots[zone]
	var c := r.get_center()
	lot.boite(Vector3(r.size.x, 0.04, r.size.y), Fab.t_pos(Vector3(c.x, -fond - 0.02, c.y)), mat)
	for s in [-1.0, 1.0]:
		lot.boite(Vector3(r.size.x + 0.1, fond + 0.1, 0.05), Fab.t_pos(Vector3(c.x, -(fond + 0.1) / 2 - 0.004, c.y + s * (r.size.y / 2 + 0.02))), bord)
		lot.boite(Vector3(0.05, fond + 0.1, r.size.y), Fab.t_pos(Vector3(c.x + s * (r.size.x / 2 + 0.02), -(fond + 0.1) / 2 - 0.004, c.y)), bord)


## Le niveau de l'eau (100 : plein ; voir EnigmesPerimetre.niveau). La barque descend avec elle.
func regler_eau(niveau: int) -> void:
	var y := -0.22 - (100 - niveau) * 0.007
	_eau.position.y = y - 0.01
	if _barque != null:
		_barque.position.y = y - 0.1


## Le projecteur de la barrière, coupé en premier pour ne prévenir personne (E80).
func eteindre_projecteur(coupe: bool) -> void:
	var l := lumieres.get_node_or_null("Projecteur") as OmniLight3D
	if l != null:
		l.visible = not coupe


## Hauteur du décor lointain : à plat autour du chapitre, des collines au nord et au sud, une vallée
## à l'est et au sud-est, où dorment les villages.
static func relief(x: float, z: float) -> float:
	var dx := maxf(maxf(215.0 - x, x - 335.0), 0.0)
	var dz := maxf(maxf(-24.0 - z, z - 46.0), 0.0)
	var d := sqrt(dx * dx + dz * dz)
	if d <= 0.0:
		return -0.05
	var colline := smoothstep(0.0, 130.0, d) * (15.0 + 9.0 * sin(x * 0.031 + 1.3) * cos(z * 0.027) + 5.0 * sin(x * 0.07 + z * 0.05))
	var vallee := 1.0 - smoothstep(45.0, 95.0, Vector2((x - 345.0) * 0.8, z - 110.0).length())
	vallee = maxf(vallee, smoothstep(335.0, 380.0, x) * (1.0 - smoothstep(455.0, 540.0, x)) * (1.0 - smoothstep(50.0, 110.0, absf(z - 25.0))))
	var h := lerpf(colline, -7.0 * smoothstep(0.0, 45.0, d), vallee)
	# La route reste à plat jusqu'aux premières pentes.
	h = lerpf(h * 0.12, h, smoothstep(6.0, 34.0, absf(x - 319.5)))
	return h - 0.05


# =========================================================================
# Limites et passages
# =========================================================================

## Le lieu dont le rectangle contient strictement ce point, sinon "".
static func zone_stricte(q: Vector2) -> String:
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		if q.x > r.position.x and q.x < r.end.x and q.y > r.position.y and q.y < r.end.y:
			return z
	return ""


## Les limites, calculées depuis ZONES : une limite commune à deux lieux n'est construite qu'une fois.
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
		var bouts: Array = lignes[cle]
		bouts.sort()
		for i in bouts.size() - 1:
			var a: float = bouts[i]
			var b: float = bouts[i + 1]
			if b - a < 0.01:
				continue
			var v: float = cle[1]
			var m := (a + b) / 2
			var avant := zone_stricte(Vector2(v - 0.05, m) if cle[0] else Vector2(m, v - 0.05))
			var apres := zone_stricte(Vector2(v + 0.05, m) if cle[0] else Vector2(m, v + 0.05))
			if avant != apres:
				res.append([v, a, b, cle[0], avant, apres])
	return res


## Ce qui sépare deux lieux : le mur de l'asile, une grille, un muret, une haie...
static func type_limite(s: Array) -> String:
	var a: String = s[4]
	var b: String = s[5]
	if a == "sas" or b == "sas" or (s[3] and a == "" and b == "quai"):
		return "mur"
	var noms := [a, b]
	noms.sort()
	var cle := "%s|%s" % ([noms[1], ""] if noms[0] == "" else noms)
	return LIMITES.get(cle, "mur")


static func largeur(nom: String) -> float:
	return float(PORTES[nom].get("largeur", L_PORTE))


## Le passage (non condamné) percé dans cette limite, ou "".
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


func _limite(s: Array) -> void:
	var type := type_limite(s)
	var nom := porte_du_mur(s)
	var bout := E / 2 - 0.004 if s[3] else 0.0
	if nom == "":
		_pan(type, s, s[1] - bout, s[2] + bout)
		return
	var c: Vector3 = PORTES[nom]["centre"]
	var milieu := c.z if s[3] else c.x
	var l := largeur(nom) / 2
	_pan(type, s, s[1] - bout, milieu - l)
	_pan(type, s, milieu + l, s[2] + bout)
	if type == "mur":
		_mur(s, milieu - l, milieu + l, H_PORTE, H if s[4] == "" else H_FACADE)


## Un pan de limite posé au sol : une collision haute, et ce que l'on voit.
func _pan(type: String, s: Array, debut: float, fin: float) -> void:
	if fin - debut < 0.05:
		return
	var m := (debut + fin) / 2
	var ep := 0.4 if type == "muret" else E
	Fab.collision(monde, Vector3(ep, H_LIMITE, fin - debut) if s[3] else Vector3(fin - debut, H_LIMITE, ep),
		Vector3(s[0], H_LIMITE / 2, m) if s[3] else Vector3(m, H_LIMITE / 2, s[0]))
	if type == "mur":
		# Vers le quai, la façade monte à trois étages.
		_mur(s, debut, fin, 0.0, H_FACADE if s[5] == "quai" else H)
		return
	_habiller_limite(type, s, debut, fin)


func _mur(s: Array, debut: float, fin: float, bas: float, haut: float) -> void:
	var l := fin - debut
	var m := (debut + fin) / 2
	for cote in [[s[4], -1.0], [s[5], 1.0]]:
		var h: float = minf(haut, H) if cote[0] == "sas" else haut
		if cote[0] == "" or h <= bas:
			continue
		var centre := Vector3(s[0], (bas + h) / 2, m) if s[3] else Vector3(m, (bas + h) / 2, s[0])
		var demi := Vector3(E / 2, h - bas, l) if s[3] else Vector3(l, h - bas, E / 2)
		var ecart := Vector3(E / 4, 0, 0) if s[3] else Vector3(0, 0, E / 4)
		(lots[cote[0]] as Fab.Lot).boite(demi, Fab.t_pos(centre + ecart * float(cote[1])), mur_sas() if cote[0] == "sas" else CourSilence.facade())


static func mur_sas() -> Material:
	return Charte.mur(CHAPITRE)


## Transformations de « pas » mètres qui couvrent un pan, tournées dans son sens. Les modèles font 2 m.
static func _morceaux(s: Array, debut: float, fin: float, pas := 2.0) -> Array:
	var l := fin - debut
	var n := maxi(1, roundi(l / pas))
	var e := l / n / pas
	var r := []
	for i in n:
		var d := debut + (i + 0.5) * l / n
		var t := Fab.t_pos(Vector3(s[0], 0, d) if s[3] else Vector3(d, 0, s[0]), Vector3(0, -90.0 if s[3] else 0.0, 0))
		r.append(t * Transform3D(Basis.from_scale(Vector3(e, 1, 1)), Vector3.ZERO))
	return r


var _clotures: Dictionary = {}

func _habiller_limite(type: String, s: Array, debut: float, fin: float) -> void:
	var zone: String = s[4] if s[4] != "" else s[5]
	# Le lieu qui regarde la clôture de dehors : son modèle se tourne vers lui.
	var retourner: bool = s[4] == ""
	var pieces := _morceaux(s, debut, fin)
	if retourner:
		pieces = pieces.map(func(t): return t * Fab.t_pos(Vector3.ZERO, Vector3(0, 180, 0)))
	match type:
		"lisse": _noter_cloture("PeLisse", pieces)
		"palissade": _noter_cloture("PePalissade", pieces)
		"muret": _noter_cloture("PeMuret", pieces)
		"garde_corps": _noter_cloture("PeGardeCorps", pieces)
		"glissiere": _noter_cloture("PeGlissiere", pieces)
		"haie": _noter_cloture("Haie", _morceaux(s, debut, fin, 3.0).map(func(t): return t * Transform3D(Basis.from_scale(Vector3(0.92, 1.35, 0.6)), Vector3.ZERO)))
		"ronces", "roseaux":
			var k := 0
			for t in _morceaux(s, debut, fin, 1.3 if type == "ronces" else 1.0):
				var g := _alea(t.origin.x * 1.7 + t.origin.z * 3.1 + k)
				var u: Transform3D = Fab.t_pos(t.origin, Vector3(0, g * 360.0, 0)) if type == "roseaux" else t.orthonormalized() * Fab.t_pos(Vector3.ZERO, Vector3(0, 180.0 * (k % 2), 0))
				_noter_cloture("PeRonces" if type == "ronces" else "PeRoseaux", [u * Transform3D(Basis.from_scale(Vector3.ONE * (0.95 + 0.4 * g)), Vector3.ZERO)])
				k += 1
		"grille", "beton":
			var haut := 2.4 if type == "grille" else 2.8
			var l := fin - debut
			var m := (debut + fin) / 2
			var centre := Vector3(s[0], haut / 2, m) if s[3] else Vector3(m, haut / 2, s[0])
			(lots[zone] as Fab.Lot).boite(Vector3(0.02, haut - 0.1, l) if s[3] else Vector3(l, haut - 0.1, 0.02), Fab.t_pos(centre), CourSilence.grillage())
			if type == "beton":
				_noter_cloture("PePoteauBeton", pieces.map(func(t): return t * Fab.t_pos(Vector3(-0.97, 0, 0))))
				var fer := Fab.simple("fer_barbele", Color("#6d6a66"), 0.6, 0.6)
				for i in 3:
					var h := 2.86 + i * 0.13
					var sens := -1.0 if retourner else 1.0
					var ec := (0.06 + i * 0.09) * sens
					var c := Vector3(s[0] - ec, h, m) if s[3] else Vector3(m, h, s[0] + ec)
					(lots[zone] as Fab.Lot).boite(Vector3(0.012, 0.012, l) if s[3] else Vector3(l, 0.012, 0.012), Fab.t_pos(c), fer)
			else:
				var vert := Fab.simple("poteau_grille", Color("#34453d"), 0.6, 0.3)
				for t in pieces:
					(lots[zone] as Fab.Lot).boite(Vector3(0.06, 2.45, 0.06), Fab.t_pos((t * Fab.t_pos(Vector3(-0.97, 1.22, 0))).origin), vert)
				for y in [0.08, 2.38]:
					(lots[zone] as Fab.Lot).boite(Vector3(0.05, 0.05, l) if s[3] else Vector3(l, 0.05, 0.05), Fab.t_pos(Vector3(centre.x, y, centre.z)), vert)


## Les clôtures d'un même modèle partent en un seul dessin par matériau (voir _vegetation).
func _noter_cloture(modele: String, places: Array) -> void:
	if not _clotures.has(modele):
		_clotures[modele] = []
	(_clotures[modele] as Array).append_array(places)


static func repere_porte(nom: String) -> Transform3D:
	var p: Dictionary = PORTES[nom]
	return Fab.t_pos(p["centre"], Vector3(0, float(p["angle"]), 0))


## Le vantail fermé : son repère, gonds à gauche. Le bras de la barrière, lui, pivote en hauteur.
static func _ferme(nom: String) -> Transform3D:
	var l := largeur(nom)
	match PORTES[nom]["genre"]:
		"porte": return repere_porte(nom) * Fab.t_pos(Vector3(-l / 2, 0, E / 2 + 0.04 if PORTES[nom].has("condamnee") else -0.12))
		# Fermé, le bras descend vers le nord : « à droite » quand on regarde vers l'est, d'où le pivot.
		"bras": return repere_porte(nom) * Fab.t_pos(Vector3(l / 2 + 0.3, 1.0, 0.12), Vector3(0, 180, 0))
	return repere_porte(nom) * Fab.t_pos(Vector3(-l / 2, 0, 0))


static func _angle_vantail(nom: String, ang: float) -> Transform3D:
	return Fab.t_pos(Vector3.ZERO, Vector3(0, 0, ang * 0.86) if PORTES[nom]["genre"] == "bras" else Vector3(0, ang, 0))


func _porte(nom: String) -> void:
	var p: Dictionary = PORTES[nom]
	var condamnee: bool = p.has("condamnee")
	var repere := repere_porte(nom)
	var l := largeur(nom)
	var genre: String = p["genre"]
	var v := Bouton.new()
	v.name = "Porte_" + nom
	v.nom = "Barrière" if genre == "bras" else ("Porte" if genre == "porte" else "Portillon")
	v.transform = _ferme(nom)
	add_child(v)
	vantaux[nom] = v
	if genre == "porte":
		var elargir := Transform3D(Basis.from_scale(Vector3(L_PORTE / L_MODELE, 1, 1)), Vector3.ZERO)
		var cadre := Fab.Lot.new()
		cadre.modele("CadrePorte", repere * elargir * Fab.t_pos(Vector3(-2.8, 0, -4.89)))
		cadre.valider(self, "Cadre_" + nom, 1)
		Fab.instance_modele(v, "Porte").scale.x = L_PORTE / L_MODELE
		v.forme_boite(Vector3(l, 2.14, 0.12 if condamnee else 0.27), Vector3(l / 2, 1.07, 0.03 if condamnee else 0.11))
	else:
		var mi := MeshInstance3D.new()
		mi.name = "Vantail"
		mi.mesh = decor.maillage({"fer": "PePortillonFer", "bois": "PePortillonBois", "rustique": "PePortillonRustique", "bras": "PeLisseBarriere"}[genre])
		v.add_child(mi)
		if genre == "bras":
			v.forme_boite(Vector3(4.6, 0.3, 0.2), Vector3(2.2, 0, 0))
		else:
			v.forme_boite(Vector3(l, 2.0 if genre == "fer" else 1.25, 0.14), Vector3(l / 2, 1.0 if genre == "fer" else 0.62, 0))
			_portique(p["de"], repere, genre)
	if p["plaque"] != "":
		_plaque(p["de"], repere, p["plaque"], genre)
	if condamnee:
		v.fn_invite = func(_t): return "Porte fermée"
		v.sur_activer = func(_t): refuser(v, "Tu viens de là. Il n'y a plus rien pour toi derrière cette porte.")
		return
	# Côté opposé : le nom du lieu d'où l'on vient, pour savoir revenir.
	if p["retour"] != "":
		_plaque(p["vers"], repere * Fab.t_pos(Vector3.ZERO, Vector3(0, 180, 0)), p["retour"], genre)
	bloqueurs[nom] = Fab.collision(monde, Vector3(l, H_PORTE, E), p["centre"] + Vector3(0, H_PORTE / 2, 0), Vector3(0, float(p["angle"]), 0))
	v.fn_invite = func(_t): return v.nom if porte_ouverte(nom) else ("Ouvrir" if manque_porte(nom) == "" else v.nom + " verrouillé" + ("" if v.nom == "Portillon" else "e"))
	v.sur_activer = func(_t): pousser(nom)


## Deux montants et un linteau : on voit de loin où l'on passe, même au-dessus d'une haie.
func _portique(zone: String, repere: Transform3D, genre: String) -> void:
	var lot: Fab.Lot = lots[zone]
	var mat: Material = {"fer": Fab.simple("portique_fer", Color("#34453d"), 0.6, 0.3), "bois": Fab.simple("portique_blanc", Color("#d9d6ca"), 0.8),
		"rustique": Fab.simple("portique_bois", Color("#6b5640"), 0.95)}[genre]
	for s in [-1.0, 1.0]:
		lot.boite(Vector3(0.12, 2.75, 0.12), repere * Fab.t_pos(Vector3(s * (L_PORTE / 2 + 0.06), 1.375, 0)), mat)
	lot.boite(Vector3(L_PORTE + 0.5, 0.11, 0.14), repere * Fab.t_pos(Vector3(0, 2.72, 0)), mat)


func _plaque(zone: String, repere: Transform3D, texte: String, genre: String) -> void:
	var recul := E / 2 + 0.006 if genre == "porte" else 0.02
	var bois := genre == "rustique"
	(lots[zone] as Fab.Lot).boite(Vector3(1.4, 0.2, 0.02), repere * Fab.t_pos(Vector3(0, 2.45, recul)),
		Fab.simple("plaque_bois", Color("#c9b48c"), 0.9) if bois else Fab.simple("plaque_perimetre", Color("#ece8da"), 0.7))
	var l := Fab.texte(self, texte, Vector3.ZERO, 46 if texte.length() > 16 else 62, 0.0011, Vector3.ZERO, Color("#22241f"))
	l.transform = repere * Fab.t_pos(Vector3(0, 2.45, recul + 0.014))


## La main sur un portillon : il s'ouvre si ses étapes sont faites, sinon il dit ce qui manque.
func pousser(nom: String) -> void:
	if porte_ouverte(nom) or _en_ouverture.has(nom):
		return
	var raison := manque_porte(nom)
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


func manque_porte(nom: String) -> String:
	var p: Dictionary = PORTES[nom]
	var un: Array = p.get("un_de", [])
	if not un.is_empty() and not un.any(func(id): return faits.has(id)):
		return "Le verger s'atteint d'abord par l'étang ou par la halte. Ce passage s'ouvrira de l'autre côté."
	return manque(p.get("si", []))


func refuser(n: Node3D, texte: String) -> void:
	Sons.jouer("sfx_verrou", n.global_position + Vector3(0, 1, 0), -8.0, 1.2)
	Jeu.dire(texte, 4.0)


func ouvrir_porte(nom: String, avec_animation: bool) -> void:
	if not bloqueurs.has(nom) or porte_ouverte(nom) or _en_ouverture.has(nom):
		return
	var v: Bouton = vantaux[nom]
	var ferme := _ferme(nom)
	if not avec_animation or not is_inside_tree():
		v.transform = ferme * _angle_vantail(nom, ANGLE_OUVERT)
		(bloqueurs[nom] as CollisionShape3D).disabled = true
		_ouvertes[nom] = true
		return
	_en_ouverture[nom] = true
	Sons.jouer("sfx_porte", (PORTES[nom]["centre"] as Vector3) + Vector3(0, 1.0, 0), -2.0)
	var tw := create_tween()
	_tweens.append(tw)
	# Le passage ne se libère que lorsque le vantail est assez ouvert.
	tw.tween_method(func(ang: float):
		v.transform = ferme * _angle_vantail(nom, ang)
		if ang >= ANGLE_PASSAGE and _en_ouverture.has(nom):
			_en_ouverture.erase(nom)
			_ouvertes[nom] = true
			(bloqueurs[nom] as CollisionShape3D).set_deferred("disabled", true), 0.0, ANGLE_OUVERT, DUREE_PORTE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func porte_ouverte(nom: String) -> bool:
	return _ouvertes.has(nom)


# =========================================================================
# Étapes
# =========================================================================

## Un voyant sur chaque poste : orange, puis vert une fois l'étape faite (VALIDÉ est aussi écrit dessous).
func _voyants_poser() -> void:
	for id in BORNES:
		var b: Dictionary = BORNES[id]
		var voyant := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.03
		s.height = 0.06
		s.radial_segments = 12
		s.rings = 6
		voyant.mesh = s
		voyant.transform = EnigmesPerimetre.repere(id) * Fab.t_pos(Vector3(float(b["largeur"]) / 2 - 0.09, EnigmesPerimetre.BAS + float(b["haut"]) - 0.065, -0.14))
		voyant.visibility_range_end = DISTANCE_PETITS
		add_child(voyant)
		_voyants[id] = voyant
		_voyant(id)


func _voyant(id: String) -> void:
	(_voyants[id] as MeshInstance3D).material_override = Fab.emissif("voyant_fait", Color("#4fa35a"), 1.4) if faits.has(id) else Fab.emissif("voyant_attente", Color("#c9812a"), 1.2)
	if faits.has(id):
		(enigmes._textes["Valider_" + id] as Label3D).text = "VALIDÉ"


## Une étape de la visite. Refusée si une étape d'avant manque ; les passages qu'elle libère s'ouvrent.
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
		Jeu.poser(PartiePerimetre.drapeau(id))
	enigmes.figer(id)
	_voyant(id)
	Sons.jouer("sfx_succes", touche.global_position, -10.0)
	var texte: String = BORNES[id]["fait"]
	# Le deuxième chemin mène à un verger déjà connu.
	if id in ["E75", "E77"] and faits.has("E75") and faits.has("E77"):
		texte = "Les deux chemins sont faits. Il reste les cinq pommiers, au verger."
	Jeu.dire(texte, 8.0)
	if id == "E80":
		# Pas une sonnerie : tout se tait un instant, puis les oiseaux reviennent.
		ambiance.faire_silence(5.0)
	for nom in PORTES:
		var p: Dictionary = PORTES[nom]
		var liste: Array = p.get("si", []) + p.get("un_de", [])
		if liste.has(id) and manque_porte(nom) == "":
			ouvrir_porte(nom, true)
	enigmes.enregistrer()
	return true


## Reprise de la visite : les passages comme on les avait laissés, sans son ni animation.
func remettre_en_etat() -> void:
	for nom in bloqueurs:
		var libre: bool = (PORTES[nom]["si"] as Array).is_empty() and not PORTES[nom].has("un_de")
		if (visites.size() > 1 or not faits.is_empty()) if libre else manque_porte(nom) == "":
			ouvrir_porte(nom, false)
	for id in faits:
		_voyant(id)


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
			depart = devant_borne(id)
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


## Ce qu'il reste à faire, pour le menu de la visite.
const OBJECTIFS := {
	"E73": "Sortir enfin, et comprendre le registre du quai.",
	"E74": "Suivre les balises du bois de bouleaux.",
	"E75": "Faire baisser l'eau de l'étang, sur la passerelle.",
	"E76": "Ranger les wagons, sur la vieille voie ferrée.",
	"E77": "Comprendre l'horloge arrêtée, à la halte.",
	"E78": "Rendre leurs étiquettes aux pommiers du verger.",
	"E79": "Monter au belvédère et regarder dans la longue-vue.",
	"E80": "Lever la dernière barrière sans prévenir l'asile.",
}


func objectif() -> String:
	if chapitre_fini:
		return "Visite terminée."
	return reste_a_faire(faits)


static func reste_a_faire(deja: Array) -> String:
	var reste := possibles(deja)
	if reste.is_empty():
		return "Traverser la route jusqu'à l'abribus."
	if reste.size() == 2:
		return "Deux chemins, dans l'ordre que tu veux. Au nord : %s Au sud : %s" % [OBJECTIFS[reste[0]], OBJECTIFS[reste[1]]]
	return OBJECTIFS[reste[0]]


## Les étapes que l'on peut faire maintenant : deux tant que les deux chemins sont ouverts.
func etapes_possibles() -> Array:
	return possibles(faits)


static func possibles(deja: Array) -> Array:
	return BORNES.keys().filter(func(id): return not deja.has(id) and (BORNES[id]["si"] as Array).all(func(e): return deja.has(e)))


## La prochaine énigme de la visite ("" : toutes faites).
func etape_courante() -> String:
	var r := etapes_possibles()
	return "" if r.is_empty() else str(r[0])


# =========================================================================
# Décor
# =========================================================================

func _meuble(m: Array) -> void:
	var taille: Vector3 = m[1]
	var c: Vector2 = m[2]
	Fab.collision(monde, taille, Vector3(c.x, taille.y / 2, c.y))
	if m[3] == "banc_sas":
		var lot: Fab.Lot = lots[m[0]]
		lot.boite(Vector3(1.8, 0.1, 0.45), Fab.t_pos(Vector3(c.x, 0.4, c.y)), CourSilence.beton_cour())
		for s in [-0.6, 0.6]:
			lot.boite(Vector3(0.2, 0.35, 0.36), Fab.t_pos(Vector3(c.x + s, 0.175, c.y)), CourSilence.beton_cour())
	elif m[3] != "":
		# Un petit meuble disparaît de loin et ne fait pas d'ombre : l'extérieur se voit de partout, et
		# chaque objet dessiné compte.
		decor.poser(m[0], m[3], Fab.t_pos(Vector3(c.x, 0, c.y), Vector3(0, m[4], 0)), taille.y > 0.7, DISTANCE_PETITS if taille.y < 1.3 else DISTANCE_GRANDS)


func _arbre(a: Array) -> void:
	var p := Vector3(a[2], 0, a[3])
	var t := Fab.t_pos(p, Vector3(0, a[5], 0)) * Transform3D(Basis.from_scale(Vector3.ONE * float(a[4])), Vector3.ZERO)
	_noter(a[0], a[1], t)
	if a[1] == "PePommier":
		_noter(a[0], "PePommes", t)
	Fab.collision(monde, Vector3(0.4, 3.0, 0.4), p + Vector3(0, 1.5, 0))


func _details() -> void:
	# Le poteau du carrefour.
	var pied := Vector3(259.4, 0, 13.4)
	for f in FLECHES:
		var t := Fab.t_pos(pied + Vector3(0, f[1], 0), Vector3(0, f[2], 0))
		decor.poser("carrefour", "PeFleche", t * Fab.t_pos(Vector3(0.06, 0, 0)), false, DISTANCE_PETITS)
		# Le texte se lit des deux côtés.
		for cote in [0.0, 180.0]:
			var l := Fab.texte(self, f[0], Vector3.ZERO, 46, 0.0012, Vector3.ZERO, Color("#22241f"))
			l.transform = t * Fab.t_pos(Vector3(0.56, 0, 0), Vector3(0, cote, 0)) * Fab.t_pos(Vector3(0, 0, 0.018))
	# Le plan sous son petit toit : un dessin du chapitre, à l'échelle, et le point « tu es ici ».
	_plan(Fab.t_pos(Vector3(251.6, 1.25, 9.0)))
	# La passerelle, en deux bras et une plate-forme ; des cordes des deux côtés.
	for i in 3:
		_troncon(Vector3(272.03 + i * 2.067, 0, -4.0), 0.0, 1.0335)
		_troncon(Vector3(278.0, 0, -1.083 + i * 1.833), 90.0, 0.9167)
	var planche := Fab.simple("planche_passerelle", Color("#8b7a62"), 0.9)
	for i in 21:
		(lots["etang"] as Fab.Lot).boite(Vector3(2.8, 0.05, 0.17), Fab.t_pos(Vector3(278.6, -0.027, -5.9 + i * 0.19), Vector3(0, _alea(i) - 0.5, 0)), planche)
	for c in [[Vector3(278.6, 0, -5.97), 0.0, 1.4], [Vector3(279.97, 0, -4.0), 90.0, 2.0], [Vector3(277.23, 0, -5.4), 90.0, 0.55], [Vector3(277.23, 0, -2.6), 90.0, 0.55]]:
		_noter("etang", "PeCorde", Fab.t_pos(c[0], Vector3(0, c[1], 0)) * Transform3D(Basis.from_scale(Vector3(c[2], 1, 1)), Vector3.ZERO))
	for p in [Vector2(277.23, -5.97), Vector2(279.97, -5.97), Vector2(279.97, -2.03), Vector2(277.23, -2.03)]:
		(lots["etang"] as Fab.Lot).cylindre(0.05, 2.14, Fab.t_pos(Vector3(p.x, -0.12, p.y)), Fab.simple("portique_bois", Color("#6b5640"), 0.95), 7)
	# La voie : au ras du ballast dans le lieu abandonné, au fond de la tranchée devant la halte.
	var rails := []
	for i in 8:
		rails.append(Fab.t_pos(Vector3(249.2 + i * 2.0, -0.13, 31.0)))
	for i in 31:
		rails.append(Fab.t_pos(Vector3(269.0 + i * 2.0, -0.85, 32.6)))
	_multiple("PeVoie", rails, "voie", true)
	decor.poser("halte", "PeHeurtoir", Fab.t_pos(Vector3(269.0, -0.85, 32.6), Vector3(0, 180, 0)))
	(lots["halte"] as Fab.Lot).boite(Vector3(19.8, 0.012, 0.16), Fab.t_pos(Vector3(278.0, 0.006, 30.1)), Fab.simple("bande_quai", Color("#ece6d2"), 0.8))
	_ecrit("LES GLYCINES", Vector3(274.0, 2.62, 24.02), 0.0, 110, 0.0018, Color("#1f3a5c"))
	# La chaussée : elle traverse le lieu, et continue des deux côtés dans le paysage.
	var bitume := Fab.usure("bitume", {"couleur": Color("#3d4148"), "salete": 0.3, "echelle": 0.8, "rugosite": 0.8, "contraste": 0.12})
	(lots["route"] as Fab.Lot).boite(Vector3(5.2, 0.02, 13.0), Fab.t_pos(Vector3(319.5, 0.002, 14.5)), bitume)
	var blanc := Fab.simple("marquage_route", Color("#d8d6cc"), 0.8)
	for z in [-52.0, 68.0]:
		var long := 120.0 if z < 0 else 94.0
		(lots["loin"] as Fab.Lot).boite(Vector3(5.2, 0.05, long), Fab.t_pos(Vector3(319.5, -0.02, z)), bitume)
	for i in range(-24, 27):
		var z := 14.5 + i * 4.0
		(lots["route"] as Fab.Lot).boite(Vector3(0.12, 0.004, 1.5), Fab.t_pos(Vector3(319.5, 0.015, z)), blanc)
	# Le passage jusqu'à la chaussée.
	(lots["route"] as Fab.Lot).boite(Vector3(3.0, 0.02, 4.6), Fab.t_pos(Vector3(315.4, 0.001, 14.5)), bitume)
	_ecrit("BUS", Vector3(323.54, 2.45, 11.4), -90.0, 110, 0.0016, Color("#22241f"))
	_ecrit("LIGNE 17\n6 h 12", Vector3(323.53, 1.5, 11.4), -90.0, 60, 0.0011, Color("#22241f"))
	_ecrit("HORAIRES\n\n6 h 12\n\nUn seul passage\npar jour", Vector3(326.58, 1.5, 15.25), -90.0, 52, 0.001, Color("#22241f"))
	_ecrit("LES GLYCINES\nPROCHAIN ARRÊT :\nLE VILLAGE", Vector3(326.58, 1.55, 13.75), -90.0, 60, 0.0011, Color("#22241f"))
	_ecrit("D 17", Vector3(323.87, 0.52, 19.4), -90.0, 60, 0.0011, Color("#22241f"))
	# Un panneau d'administration de chaque côté du périmètre.
	for q in [[Vector3(301.86, 1.7, 11.4), -90.0, "belvedere", "FIN DU DOMAINE\nLes patients accompagnés\nfont demi-tour ici."], [Vector3(302.14, 1.7, 17.6), 90.0, "barriere", "PÉRIMÈTRE 17\nAu-delà, l'établissement\nne répond plus de rien."]]:
		var t2 := Fab.t_pos(q[0], Vector3(0, q[1], 0))
		(lots[q[2]] as Fab.Lot).boite(Vector3(1.5, 0.75, 0.02), t2 * Fab.t_pos(Vector3(0, 0, -0.012)), Fab.simple("plaque_perimetre", Color("#ece8da"), 0.7))
		_ecrit(q[3], q[0], q[1], 60, 0.0013, Color("#7a1f18"))


func _ecrit(texte: String, pos: Vector3, angle: float, police: int, pixel: float, couleur: Color) -> void:
	var l := Fab.texte(self, texte, pos, police, pixel, Vector3(0, angle, 0), couleur)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _troncon(pos: Vector3, angle: float, echelle: float) -> void:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0)) * Transform3D(Basis.from_scale(Vector3(echelle, 1, 1)), Vector3.ZERO)
	_noter("etang", "PePasserelle", t)
	for z in [-0.72, 0.72]:
		_noter("etang", "PeCorde", t * Fab.t_pos(Vector3(0.1, 0, z)))


## Le plan du chapitre, dessiné depuis ZONES : il ne peut pas mentir.
func _plan(t: Transform3D) -> void:
	var lot: Fab.Lot = lots["carrefour"]
	var e := 1.28 / EMPRISE.size.x
	var m := EMPRISE.get_center()
	# Une seule petite image pour les onze lieux : un seul dessin.
	var img := Image.create(int(EMPRISE.size.x) * 4, int(EMPRISE.size.y) * 4, false, Image.FORMAT_RGB8)
	img.fill(Color("#e6dfc6"))
	for z in ZONES:
		var r := ZONES[z] as Rect2
		var s: Dictionary = SOLS[z]
		var couleur: Color = (s["terrain"] if s.has("terrain") else s["dalle"])[1]
		img.fill_rect(Rect2i(Vector2i((r.position - EMPRISE.position) * 4.0) + Vector2i.ONE, Vector2i(r.size * 4.0) - Vector2i.ONE * 2), couleur)
	var carte := Fab.simple("plan_perimetre", Color.WHITE, 0.9)
	carte.albedo_texture = ImageTexture.create_from_image(img)
	var feuille := QuadMesh.new()
	feuille.size = EMPRISE.size * e
	lot.ajouter(feuille, t * Fab.t_pos(Vector3(0, 0.04, 0.036)), carte)
	var ici := (Vector2(251.6, 10.4) - m) * e
	lot.cylindre(0.014, 0.003, t * Fab.t_pos(Vector3(ici.x, -ici.y + 0.04, 0.037), Vector3(90, 0, 0)), Fab.simple("point_rouge", Color("#b8261c"), 0.6), 12)
	for l in [["LE BOIS", 258.0, -2.0], ["L'ÉTANG", 278.0, -2.0], ["LA VOIE", 258.0, 28.0], ["LA HALTE", 278.0, 28.0], ["LE VERGER", 278.0, 14.5], ["LA ROUTE", 321.0, 14.5]]:
		var c := (Vector2(l[1], l[2]) - m) * e
		var x := Fab.texte(self, l[0], Vector3.ZERO, 30, 0.0008, Vector3.ZERO, Color("#16170f"))
		x.transform = t * Fab.t_pos(Vector3(c.x, -c.y + 0.04, 0.039))
	var titre := Fab.texte(self, "DOMAINE DES GLYCINES", Vector3.ZERO, 44, 0.001, Vector3.ZERO, Color("#22241f"))
	titre.transform = t * Fab.t_pos(Vector3(0, 0.39, 0.036))


static func _alea(v: float) -> float:
	var x := sin(v * 12.9898 + 78.233) * 43758.5453
	return x - floor(x)


## Plusieurs fois le même modèle en un seul dessin par matériau.
func _multiple(nom: String, places: Array, zone: String, ombre := false, distance := 0.0) -> MultiMeshInstance3D:
	var m := decor.maillage(nom)
	if m == null or places.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = places.size()
	for i in places.size():
		mm.set_instance_transform(i, places[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "%s_%s" % [nom, zone]
	mmi.multimesh = mm
	mmi.layers = int(COUCHES[zone])
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if distance > 0.0:
		mmi.visibility_range_end = distance
		mmi.visibility_range_end_margin = 3.0
	decor.racine.add_child(mmi)
	return mmi


## Un modèle posé plusieurs fois dans un même lieu : tout part en un seul dessin (_vegetation).
var _repetes: Dictionary = {}

func _noter(zone: String, modele: String, t: Transform3D) -> void:
	var cle := [zone, modele]
	if not _repetes.has(cle):
		_repetes[cle] = []
	(_repetes[cle] as Array).append(t)


## Herbes au hasard, toujours les mêmes : [lieu, modèle, nombre, échelle la plus petite, la plus grande].
const SEMIS := [
	["carrefour", "PeHautesHerbes", 26, 0.6, 1.0], ["carrefour", "PeFeuilles", 5, 0.8, 1.1],
	["bois", "PeFougere", 34, 0.8, 1.4], ["bois", "PeFeuilles", 16, 0.9, 1.3],
	["etang", "PeHautesHerbes", 16, 0.7, 1.1], ["etang", "PeRoseaux", 6, 0.7, 0.9],
	["voie", "PeHautesHerbes", 34, 0.7, 1.3], ["voie", "PeRonces", 5, 0.7, 1.0],
	["verger", "PeHautesHerbes", 40, 0.5, 0.85], ["route", "PeHautesHerbes", 16, 0.7, 1.1],
]


## Un endroit dégagé pour une herbe : ni sur un chemin, ni sous un meuble, ni dans un passage.
static func place_herbe(zone: String, q: Vector2) -> bool:
	for r in emprises():
		if (r as Rect2).grow(0.35).has_point(q):
			return false
	for nom in PORTES:
		var c: Vector3 = PORTES[nom]["centre"]
		if q.distance_to(Vector2(c.x, c.z)) < 1.8:
			return false
	for id in BORNES:
		var d: Vector3 = devant_borne(id)
		if q.distance_to(Vector2(d.x, d.z)) < 0.9:
			return false
	for v in CHEMINS.get(zone, []):
		var a := Vector2(v.x, v.y)
		if q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, Vector2(v.z, v.w))) < 1.0:
			return false
	return not (zone == "route" and q.x < 323.2) and not ZONE_FINALE.grow(0.6).has_point(q) and not BASSIN.grow(0.2).has_point(q)


func _vegetation() -> void:
	var n := 0
	for s in SEMIS:
		var r := interieur(s[0]).grow(-0.5)
		var places := []
		for i in int(s[2]) * 4:
			if places.size() >= int(s[2]):
				break
			n += 1
			var q := r.position + Vector2(_alea(n * 1.31), _alea(n * 2.17 + 5.0)) * r.size
			if place_herbe(s[0], q):
				var e := lerpf(s[3], s[4], _alea(n * 3.7))
				places.append(Fab.t_pos(Vector3(q.x, 0, q.y), Vector3(0, _alea(n * 4.9) * 360.0, 0)) * Transform3D(Basis.from_scale(Vector3.ONE * e), Vector3.ZERO))
		_multiple(s[1], places, s[0], false, DISTANCE_PETITS)
	# Les roseaux du bord de l'eau, sur trois de ses côtés.
	var rive := []
	for i in 34:
		var c := BASSIN.position + Vector2(_alea(i * 5.1) * BASSIN.size.x, 0.35 + _alea(i * 2.3) * 0.8)
		if i % 3 == 1:
			c = Vector2(BASSIN.end.x - 0.3 - _alea(i * 1.9) * 0.9, BASSIN.position.y + _alea(i * 7.7) * BASSIN.size.y)
		elif i % 3 == 2:
			c = Vector2(BASSIN.position.x + _alea(i * 3.3) * 5.4, BASSIN.end.y - 0.3 - _alea(i * 8.1) * 0.7)
		rive.append(Fab.t_pos(Vector3(c.x, -0.22, c.y), Vector3(0, _alea(i * 9.7) * 360.0, 0)) * Transform3D(Basis.from_scale(Vector3.ONE * (0.8 + 0.35 * _alea(i * 1.1))), Vector3.ZERO))
	_multiple("PeRoseaux", rive, "etang", false, DISTANCE_PETITS + 10.0)
	for cle in _repetes:
		_multiple(cle[1], _repetes[cle], cle[0], cle[1] not in ["PeCorde", "PePommes"], DISTANCE_PETITS if cle[1] in ["PeCorde", "PePommes"] else 0.0)
	for nom in _clotures:
		_multiple(nom, _clotures[nom], "loin", true)


## Derrière nous : la façade de l'asile, ses trois étages, et une seule fenêtre allumée.
func _asile() -> void:
	var lot: Fab.Lot = lots["loin"]
	var mur := CourSilence.facade()
	# Les ailes nord et sud, et le corps du bâtiment au-dessus du sas.
	lot.boite(Vector3(22, H_FACADE, 46), Fab.t_pos(Vector3(224.95, H_FACADE / 2, -15.0)), mur)
	lot.boite(Vector3(22, H_FACADE, 40), Fab.t_pos(Vector3(224.95, H_FACADE / 2, 41.0)), mur)
	lot.boite(Vector3(22, H_FACADE - 3.3, 13), Fab.t_pos(Vector3(224.9, 3.3 + (H_FACADE - 3.3) / 2, 14.5)), mur)
	lot.boite(Vector3(22.6, 0.4, 100), Fab.t_pos(Vector3(225.0, H_FACADE, 11.0)), CourSilence.beton_cour())
	var fen := []
	for y in [4.4, 7.6]:
		for i in 26:
			fen.append(Fab.t_pos(Vector3(236.12, y, -36.0 + i * 3.7), Vector3(0, 90, 0)))
	_multiple("FenetreHaute", fen, "loin")
	lot.boite(Vector3(0.05, 1.5, 1.2), Fab.t_pos(Vector3(236.17, 7.6, -36.0 + 11 * 3.7)), Fab.emissif("fenetre_jaune", Color("#e8b85a"), 1.6))
	# Le pylône du centre de contrôle dépasse du toit : c'est de là que l'on vient.
	var rouge := Fab.simple("pylone_loin", Color("#7a2a22"), 0.7, 0.2)
	for s in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		lot.boite(Vector3(0.12, 13.0, 0.12), Fab.t_pos(Vector3(226.0 + s.x * 0.5, 17.4, 20.0 + s.y * 0.5), Vector3(s.y * -2.0, 0, s.x * 2.0)), rouge)
	for i in 6:
		lot.boite(Vector3(1.2 - i * 0.11, 0.08, 1.2 - i * 0.11), Fab.t_pos(Vector3(226.0, 12.6 + i * 2.1, 20.0)), rouge)
	lot.boite(Vector3(0.3, 0.3, 0.3), Fab.t_pos(Vector3(226.0, 24.0, 20.0)), Fab.emissif("feu_pylone", Color("#ff3a24"), 3.0))


func _lointain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for i in int(TERRAIN.size.x / 10):
		for j in int(TERRAIN.size.y / 10):
			var x := TERRAIN.position.x + i * 10.0
			var z := TERRAIN.position.y + j * 10.0
			if TROU_TERRAIN.has_point(Vector2(x + 5, z + 5)):
				continue
			var p := []
			for c in [Vector2(x, z), Vector2(x + 10, z), Vector2(x + 10, z + 10), Vector2(x, z + 10)]:
				p.append(Vector3(c.x, relief(c.x, c.y), c.y))
			for k in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(p[k])
	st.index()
	st.generate_normals()
	var herbe := _terrain([Color("#5c6434"), Color("#7d7a44"), Color("#46502c"), Color("#000000"), 0.6, 0.3, 0.5, 0.0], [])
	var mi := MeshInstance3D.new()
	mi.name = "Relief"
	mi.mesh = st.commit()
	mi.material_override = herbe
	mi.layers = COUCHES["loin"]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	# Autour des creux, le terrain est posé en morceaux : on voit l'eau et la tranchée à travers.
	for r in decouper(TROU_TERRAIN, [ZONES["etang"], ZONES["halte"], TRANCHEE]):
		var c: Vector2 = r.get_center()
		(lots["loin"] as Fab.Lot).boite(Vector3(r.size.x, 0.02, r.size.y), Fab.t_pos(Vector3(c.x, -0.06, c.y)), herbe)
	# La lisière tout autour, puis la forêt sombre au loin.
	var pres := {"PeSapin": [], "PeBouleau": []}
	var loin := []
	for i in 900:
		var q := TERRAIN.position + Vector2(_alea(i * 1.7 + 0.3), _alea(i * 2.9 + 0.7)) * TERRAIN.size
		var d := maxf(maxf(EMPRISE.position.x - q.x, q.x - EMPRISE.end.x), maxf(EMPRISE.position.y - q.y, q.y - EMPRISE.end.y))
		if d < 2.5 or absf(q.x - 319.5) < 7.0 or q.x < 244.0 and q.y > -44.0 and q.y < 66.0:
			continue
		# Les vues dégagées : le soleil à l'est, la vallée et les villages au sud-est.
		if q.x > 326.0 and absf(q.y - 18.0) < 26.0 + (q.x - 326.0) * 0.4 or q.x > 288.0 and q.y > 20.0 and q.y < 190.0 and q.x < 440.0:
			continue
		if TRANCHEE.grow(2.0).has_point(q):
			continue
		var t := Fab.t_pos(Vector3(q.x, relief(q.x, q.y) - 0.1, q.y), Vector3(0, _alea(i * 5.5) * 360.0, 0)) * Transform3D(Basis.from_scale(Vector3.ONE * (0.8 + 0.6 * _alea(i * 6.1))), Vector3.ZERO)
		if d < 14.0 or q.x > 288.0 and d < 30.0:
			(pres["PeBouleau" if q.x < 270.0 and q.y < 0.0 and i % 3 != 0 else "PeSapin"] as Array).append(t)
		else:
			loin.append(t)
	# Une rangée serrée derrière les ronces, pour ne jamais voir le vide entre les arbres.
	for i in 44:
		var nord := i < 22
		var x := 248.0 + (i % 22) * 1.95 + _alea(i * 3.1)
		if not nord and x > 287.0:
			continue
		var p := Vector3(x, -0.1, (-15.5 if nord else 39.0) + _alea(i * 4.3) * 3.0)
		var u := Fab.t_pos(p, Vector3(0, _alea(i) * 360.0, 0))
		# Un arbre détaillé sur deux : les autres ne sont que des silhouettes derrière lui.
		if i % 2 == 0:
			(pres["PeBouleau" if nord and x < 268.0 else "PeSapin"] as Array).append(u)
		else:
			loin.append(Transform3D(u.basis, u.origin + Vector3(0, 0, -5.0 if nord else 5.0)))
	for nom in pres:
		_multiple(nom, pres[nom], "loin")
	_multiple("PeSapinLoin", loin, "loin")
	# Deux villages allumés dans la vallée, et le clocher.
	for nom in VILLAGES:
		_multiple(nom, (VILLAGES[nom] as Array).map(func(v): return Fab.t_pos(Vector3(v.x, relief(v.x, v.y) - 0.2, v.y), Vector3(0, v.z, 0))), "loin")


## Une nappe de brume : une image douce, face au joueur, sans ombre ni lumière.
func _brume(zone: String, pos: Vector3, taille: Vector2, force: float) -> void:
	var cle := "brume_aube_%d" % int(force * 100)
	var m := Fab.simple(cle, Color(0.93, 0.85, 0.82, force), 1.0)
	if m.albedo_texture == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		var tex := GradientTexture2D.new()
		tex.gradient = g
		tex.width = 64
		tex.height = 64
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(0.5, 0.0)
		# Le bord de l'image est vide : elle touche l'eau sans dessiner de ligne.
		m.albedo_texture = tex
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
		m.distance_fade_min_distance = 1.0
		m.distance_fade_max_distance = 5.0
	var mi := MeshInstance3D.new()
	mi.name = "Brume"
	var q := QuadMesh.new()
	q.size = taille
	mi.mesh = q
	mi.position = pos
	mi.material_override = m
	mi.layers = COUCHES[zone]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Une couleur de lampe par lieu, en plus du soleil : [lieu, position, couleur, énergie, portée].
const LAMPES := [
	["sas", Vector3(233.0, 2.6, 14.5), Color("#ffffff"), 1.5, 6.5],
	["quai", Vector3(246.4, 3.4, 20.0), Color("#ff9a3c"), 2.4, 8.0],
	["quai", Vector3(237.0, 3.0, 11.6), Color("#ff9a3c"), 1.8, 6.0],
	["halte", Vector3(275.0, 2.5, 28.2), Color("#ffc27a"), 1.6, 6.5],
	["halte", Vector3(272.2, 1.8, 24.6), Color("#ffb45a"), 1.4, 4.0],
	["barriere", Vector3(304.9, 2.2, 10.6), Color("#cfe8ff"), 1.8, 5.0],
	["barriere", Vector3(305.4, 4.4, 18.6), Color("#cfe4ff"), 3.0, 11.0],
	["route", Vector3(325.6, 2.2, 14.5), Color("#d8f0ff"), 1.6, 4.5],
]


func _eclairer() -> void:
	soleil = DirectionalLight3D.new()
	soleil.name = "SoleilLevant"
	soleil.light_color = Color("#ffc48a")
	soleil.light_energy = 2.1
	soleil.basis = Basis.looking_at(SOLEIL)
	soleil.light_cull_mask = 0xFFFFF & ~int(COUCHES["sas"])
	soleil.shadow_enabled = not Jeu.mobile
	soleil.add_to_group(Qualite.GROUPE_OMBRES)
	soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	soleil.directional_shadow_max_distance = 40.0
	lumieres.add_child(soleil)
	for d in LAMPES:
		var l := OmniLight3D.new()
		l.name = "Projecteur" if d[1].y > 4.0 else "Lampe_" + d[0]
		l.light_color = d[2]
		l.light_energy = d[3]
		l.omni_range = d[4]
		l.omni_attenuation = 1.2
		l.light_cull_mask = int(COUCHES[d[0]]) | 3
		l.position = d[1]
		lumieres.add_child(l)
	# Le plafonnier du sas et l'applique du quai.
	(lots["sas"] as Fab.Lot).boite(Vector3(1.6, 0.04, 1.6), Fab.t_pos(Vector3(233.0, H - 0.02, 14.5)), Fab.emissif("verriere_perimetre", Color("#ffffff"), 1.6))
	(lots["quai"] as Fab.Lot).boite(Vector3(0.18, 0.22, 0.4), Fab.t_pos(Vector3(236.2, 3.0, 11.6)), Fab.emissif("applique_quai", Color("#ffb060"), 2.6))
	(lots["quai"] as Fab.Lot).boite(Vector3(0.2, 0.26, 0.2), Fab.t_pos(Vector3(246.4, 3.46, 20.0)), Fab.emissif("applique_quai", Color("#ffb060"), 2.6))
	for b in [["etang", Vector3(274.0, 0.7, -8.4), Vector2(9, 1.8), 0.4], ["etang", Vector3(282.8, 0.6, -4.0), Vector2(6, 1.6), 0.4],
			["etang", Vector3(274.4, 0.45, 1.8), Vector2(6, 1.3), 0.4], ["bois", Vector3(251.6, 1.2, -9.4), Vector2(9, 2.4), 0.25],
			["bois", Vector3(265.6, 1.0, 6.2), Vector2(8, 2.0), 0.25], ["voie", Vector3(262.0, 0.8, 34.0), Vector2(9, 1.6), 0.25]]:
		_brume(b[0], b[1], b[2], b[3])


# =========================================================================
# Règles de déplacement
# =========================================================================

static func nom_zone(p: Vector3) -> String:
	for z in ZONES:
		if (ZONES[z] as Rect2).has_point(Vector2(p.x, p.z)):
			return z
	return ""


## Aucun adversaire dans la visite : tout y est sûr.
## Le bruit d'un pas ici (v79) : la terre, les feuilles, le gravier et les planches ne sonnent pas pareil.
static func son_de_pas(p: Vector3) -> String:
	var zone := nom_zone(p)
	var genre: String = PAS.get(zone, "")
	if zone == "etang" and BASSIN.has_point(Vector2(p.x, p.z)):
		genre = "bois"
	elif zone == "route" and p.x < 322.1:
		genre = ""
	return "sfx_pas" if genre == "" else "sfx_pas_" + genre


static func zone_sure(p: Vector3) -> bool:
	return nom_zone(p) != ""


func zone_accessible(zone: String, _vus := {}) -> bool:
	if zone == "sas":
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


## Où le joueur se tient pour lire une borne.
static func devant_borne(id: String) -> Vector3:
	var b: Dictionary = BORNES[id]
	return Fab.t_pos(b["pos"], Vector3(0, float(b["angle"]), 0)) * Vector3(0, 0, 0.85)


## Emprise au sol d'une borne (rectangle droit : les bornes sont tournées par quarts de tour).
static func emprise_borne(id: String) -> Rect2:
	var b: Dictionary = BORNES[id]
	var t := Vector2(b["largeur"], PROFONDEUR_POSTE)
	if absf(float(b["angle"])) == 90.0:
		t = Vector2(t.y, t.x)
	return Rect2(Vector2(b["pos"].x, b["pos"].z) - t / 2, t)


static var _emprises: Array = []

static func emprises() -> Array:
	if _emprises.is_empty():
		for m in MEUBLES:
			var t := Vector2(m[1].x, m[1].z)
			_emprises.append(Rect2(m[2] - t / 2, t))
		for a in ARBRES:
			_emprises.append(Rect2(a[2] - 0.2, a[3] - 0.2, 0.4, 0.4))
		for id in BORNES:
			_emprises.append(emprise_borne(id))
		_emprises.append_array(CREUX_SOLIDES)
	return _emprises


## Destination de téléportation permise : au sol, dans un lieu accessible, à 15 cm des limites, des
## meubles, des arbres et de l'eau, ou sur le seuil d'un passage ouvert.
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
		if absf(d.x) < largeur(nom) / 2 - 0.15 and absf(d.z) < E / 2 + 0.2:
			return porte_ouverte(nom) and zone_accessible(PORTES[nom]["de"])
	return false


func dans_limites(p: Vector3) -> bool:
	if p.y < -0.3 or p.y > H_LIMITE:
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
	return Vector3(c.global_position.x, 0, c.global_position.z) if c != null else DEPART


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
