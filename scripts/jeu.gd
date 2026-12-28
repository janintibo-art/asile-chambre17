extends Node
## État global de la partie : drapeaux d'énigmes, carnet, réglages, sauvegarde.

signal drapeaux_changes
signal message(texte: String, duree: float)
signal sous_titre(texte: String, duree: float)
signal carnet_change
signal reglages_changes
signal lecture(titre: String, texte: String)

const SCHEMA := 1
var CHEMIN_SAUVEGARDE := "user://sauvegarde.json"
var CHEMIN_TEMP := "user://sauvegarde.tmp"
var CHEMIN_PRECEDENTE := "user://sauvegarde.bak"
var CHEMIN_REGLAGES := "user://reglages.cfg"
const CODE := "0317"
const DELAI_AIDE := 180.0
## Preuves facultatives (lettre, dossier médical, gravure du radiateur, photographie).
const PREUVES := ["N01", "N02", "N03", "N04"]
## Bêtises (v19) : les gags trouvés par le joueur, comptés dans le carnet et dans le rapport
## de sortie. Le texte est celui que le personnel note dans le dossier du patient.
const BETISES := {
	"ragout": "A goûté le ragoût du chef.",
	"boite": "A tiré la boîte « NE PAS TIRER ».",
	"sonnette": "A cassé la sonnette d'appel.",
	"robinet": "A fait couler l'eau rouillée.",
	"poulet": "A fait couiner le poulet en caoutchouc.",
}
## Bêtises de l'aile abandonnée (v23).
const BETISES_AILE := {
	"tampon": "A tamponné « ABSENT » sur la feuille de service.",
	"gobelets": "A fait tomber les gobelets du distributeur.",
	"chasse": "A tiré la chasse d'eau, pour voir.",
	"combine": "A décroché le combiné d'un standard fermé.",
}
## Preuves facultatives de l'aile abandonnée (v23) : liste des lits, cassette, photographies, bon de transfert.
const PREUVES_AILE := ["P21", "P22", "P23", "P24"]
## Preuves facultatives des archives (v28) : registre de rectification, négatif et tirage,
## note interne, plan de transfert.
const PREUVES_ARCHIVES := ["P31", "P32", "P33", "P34"]
## Bêtises des archives (v28).
const BETISES_ARCHIVES := {
	"photocopie": "A photocopié une vitre vide.",
	"machine": "A laissé la machine à écrire répondre à sa place.",
	"chaise": "A fait grincer la chaise de l'administration.",
	"trombones": "A ouvert le tiroir des trombones dépliés.",
}
## Chapitre 4 (v44, audit n°9 GA10) : journal des transferts, fiche du D-41, rapport
## d'interruption 03:17, note sur la limite du Gardien.
const PREUVES_SOUS_SOL := ["P41", "P42", "P43", "P44"]
## Bêtises du sous-sol (v44).
const BETISES_SOUS_SOL := {
	"manometre": "A tapoté un manomètre très probablement normal.",
	"tampon": "A reporté une intervention urgente d'un coup de tampon.",
	"gants": "A pris des gants qui ne vont à personne.",
}
## Chapitre 5 : le laboratoire L-04 (v40) : registre, photographies, boîte d'étiquettes, bon.
const PREUVES_LABO := ["P51", "P52", "P53", "P54"]
## Bêtises du laboratoire (v40).
const BETISES_LABO := {
	"tampon": "A rendu un document deux fois plus confidentiel.",
	"etiquette": "A fait imprimer l'étiquette d'une étiquette manquante.",
	"imprimante": "A testé une imprimante sans papier.",
	"interphone": "A appelé le service mémoire sans se souvenir de rien.",
}
## Chapitre 6 : la sortie de service (v47) : registre, ciel commun, projecteur, carnet de T-06.
const PREUVES_SORTIE := ["P61", "P62", "P63", "P64"]
## Chapitre 7 : la cour du silence (v52, dossier asile_chapitre7_v1) : plan du réseau, étiquettes
## botaniques, journal de maintenance, registre des rondes. Leur découverte arrive en v53.
const PREUVES_COUR := ["P71", "P72", "P73", "P74"]
## Bêtises de la cour (dossier, 01 §6 ; jouables en v53).
const BETISES_COUR := {
	"fontaine": "A attendu que l'eau soit validée par l'administration.",
	"arrosoir": "A arrosé un jardin avec un arrosoir vide.",
	"meteo": "A demandé la météo à une radio sous réserve de conformité.",
	"panneau": "A retourné le panneau pour savoir qui avait mangé le budget.",
}
## Bêtises de la sortie de service (v47).
const BETISES_SORTIE := {
	"badges": "A demandé un badge de visiteur pour sortir de chez lui.",
	"meteo": "A redemandé le beau temps à une borne.",
	"tampon": "S'est déclaré sorti à coups de tampon.",
	"interphone": "A demandé à l'interphone comment partir.",
}

var drapeaux: Dictionary = {}
var notes: Array = []
var preuves: Array = []
## Bêtises trouvées (clés de BETISES), dans l'ordre où le joueur les a faites.
var betises: Array = []
## Temps passé dans la chambre, en secondes (menus et écrans d'accueil non comptés).
## -1 : inconnu (partie commencée avant la version 19).
var duree_jeu := 0.0
## Vrai tant qu'une partie se joue (mis par la scène principale) : le temps est compté.
var chrono_actif := false
var intro_terminee := false
var point_controle := "chambre17"
var etats_objets: Dictionary = {}
var niveau_aide: Dictionary = {}
var dernier_progres := 0.0
var erreur_chargement := ""
var derniere_erreur_sauvegarde := ""
var donnees_chargees: Dictionary = {}
## État des éléments de la chambre (horloge, vis, armoire...) relu de la sauvegarde.
var etats_pieces: Dictionary = {}
## Fourni par la chambre : renvoie l'état de ses éléments au moment de sauvegarder.
var source_pieces: Callable

## Campagne (v21). Chapitre en cours : 1 (la chambre 17) ou 2 (l'aile abandonnée).
## Tout ce qui précède (drapeaux, carnet, durée, objets...) est l'état du chapitre en cours.
const CHAPITRES := 10
const PREUVES_PAVILLON := ["P81", "P82", "P83", "P84"]
const PREUVES_CONTROLE := ["P91", "P92", "P93", "P94"]
const PREUVES_PERIMETRE := ["P101", "P102", "P103", "P104"]
## Où est rangé chaque chapitre dans le fichier : la chambre 17 à la racine, les autres sous
## « campagne » (v26).
const CLES_BLOC := {2: "aile", 3: "archives", 4: "sous_sol", 5: "laboratoire", 6: "sortie_service", 7: "cour", 8: "pavillon", 9: "controle", 10: "perimetre"}
## Drapeau posé quand un chapitre est terminé, et point de départ de chaque chapitre.
const FINS := {1: "chapitre_2", 2: "chapitre_3", 3: "chapitre_4", 4: "chapitre_5", 5: "chapitre_6", 6: "chapitre_7", 7: "chapitre_8", 8: "chapitre_9", 9: "chapitre_10", 10: "chapitre_11"}
const DEPARTS := {1: "chambre17", 2: "aile_entree", 3: "archives_entree", 4: "sous_sol_entree", 5: "labo_entree", 6: "sortie_entree", 7: "cour_entree", 8: "pavillon_entree", 9: "controle_entree", 10: "perimetre_entree"}
const NOMS_CHAPITRE := {1: "la chambre 17", 2: "l'aile abandonnée", 3: "les archives interdites", 4: "le sous-sol", 5: "le Protocole 17", 6: "la dernière porte", 7: "la cour du silence", 8: "le pavillon condamné", 9: "le centre de contrôle", 10: "au-delà du périmètre"}
## Registre des chapitres (v39, audit n°9 GA09) : tout ce qui change d'un chapitre à l'autre, à un
## seul endroit. Les tables ci-dessus restent (anciens appels, format du fichier) et doivent
## concorder avec lui (test RG01). Ajouter un chapitre = une entrée ici, son niveau dans
## Principal, son bloc dans la sauvegarde.
##   cle : bloc dans « campagne » ("" : racine du fichier) ; fin : drapeau de fin ; depart : point
##   de départ ; nom ; titre_bilan ; preuves ; betises ; aides ; recommencer / aller_vers : menu
##   Partie ; rien : quand tout est résolu ; chaine_fin : étapes exigées pour qu'une fin relue
##   ouvre le chapitre suivant (migration).
const REGISTRE := {
	1: {"cle": "", "fin": "chapitre_2", "depart": "chambre17", "nom": "la chambre 17", "titre_bilan": TITRE_BILAN,
		"preuves": PREUVES, "betises": BETISES, "aides": AIDES, "recommencer": "Recommencer la chambre 17",
		"aller_vers": "à la chambre 17", "rien": "Plus rien à résoudre dans cette chambre.",
		"chaine_fin": ["chapitre_2", "porte_ouverte", "porte_deverrouillee"]},
	2: {"cle": "aile", "fin": "chapitre_3", "depart": "aile_entree", "nom": "l'aile abandonnée", "titre_bilan": TITRE_BILAN_AILE,
		"preuves": PREUVES_AILE, "betises": BETISES_AILE, "aides": AIDES_AILE, "recommencer": "Recommencer l'aile abandonnée",
		"aller_vers": "à l'aile abandonnée", "rien": "Plus rien à résoudre dans cette aile.",
		"chaine_fin": ["chapitre_3", "grille_ouverte", "courant", "liaison"]},
	3: {"cle": "archives", "fin": "chapitre_4", "depart": "archives_entree", "nom": "les archives interdites", "titre_bilan": TITRE_BILAN_ARCHIVES,
		"preuves": PREUVES_ARCHIVES, "betises": BETISES_ARCHIVES, "aides": AIDES_ARCHIVES, "recommencer": "Recommencer les archives",
		"aller_vers": "aux archives (chapitre 3)", "rien": "Plus rien à résoudre dans les archives.",
		"chaine_fin": CHAINE_FIN_ARCHIVES},
	4: {"cle": "sous_sol", "fin": "chapitre_5", "depart": "sous_sol_entree", "nom": "le sous-sol", "titre_bilan": TITRE_BILAN_SOUS_SOL,
		"preuves": PREUVES_SOUS_SOL, "betises": BETISES_SOUS_SOL, "aides": AIDES_SOUS_SOL, "recommencer": "Recommencer le sous-sol",
		"aller_vers": "au sous-sol (chapitre 4)", "rien": "Plus rien à résoudre au sous-sol.",
		"chaine_fin": CHAINE_FIN_SOUS_SOL},
	5: {"cle": "laboratoire", "fin": "chapitre_6", "depart": "labo_entree", "nom": "le Protocole 17", "titre_bilan": TITRE_BILAN_LABO,
		"preuves": PREUVES_LABO, "betises": BETISES_LABO, "aides": AIDES_LABO, "recommencer": "Recommencer le laboratoire",
		"aller_vers": "au laboratoire (chapitre 5)", "rien": "Plus rien à résoudre au laboratoire.",
		"chaine_fin": CHAINE_FIN_LABO},
	6: {"cle": "sortie_service", "fin": "chapitre_7", "depart": "sortie_entree", "nom": "la dernière porte", "titre_bilan": TITRE_BILAN_SORTIE,
		"preuves": PREUVES_SORTIE, "betises": BETISES_SORTIE, "aides": AIDES_SORTIE, "recommencer": "Recommencer la sortie de service",
		"aller_vers": "à la sortie de service (chapitre 6)", "rien": "Plus rien à résoudre à la sortie de service.",
		"chaine_fin": CHAINE_FIN_SORTIE},
	7: {"cle": "cour", "fin": "chapitre_8", "depart": "cour_entree", "nom": "la cour du silence", "titre_bilan": TITRE_BILAN_COUR,
		"preuves": PREUVES_COUR, "betises": BETISES_COUR, "aides": AIDES_COUR, "recommencer": "Recommencer la cour",
		"aller_vers": "à la cour (chapitre 7)", "rien": "Plus rien à résoudre dans la cour.",
		"chaine_fin": CHAINE_FIN_COUR},
	8: {"cle": "pavillon", "fin": "chapitre_9", "depart": "pavillon_entree", "nom": "le pavillon condamné", "titre_bilan": RapportPavillon.TITRE,
		"preuves": PREUVES_PAVILLON, "betises": DonneesPavillon.BETISES, "aides": DonneesPavillon.AIDES, "recommencer": "Recommencer le pavillon",
		"aller_vers": "au pavillon (chapitre 8)", "rien": "Plus rien à résoudre dans le pavillon.",
		"chaine_fin": PartiePavillon.CHAINE_FIN},
	9: {"cle": "controle", "fin": "chapitre_10", "depart": "controle_entree", "nom": "le centre de contrôle", "titre_bilan": PartieControle.TITRE_BILAN,
		"preuves": PREUVES_CONTROLE, "betises": DonneesControle.BETISES, "aides": DonneesControle.AIDES, "recommencer": "Recommencer le centre de contrôle",
		"aller_vers": "au centre de contrôle (chapitre 9)", "rien": "Plus rien à résoudre dans le centre de contrôle.",
		"chaine_fin": PartieControle.CHAINE_FIN},
	10: {"cle": "perimetre", "fin": "chapitre_11", "depart": "perimetre_entree", "nom": "au-delà du périmètre", "titre_bilan": PartiePerimetre.TITRE_BILAN,
		"preuves": PREUVES_PERIMETRE, "betises": DonneesPerimetre.BETISES, "aides": DonneesPerimetre.AIDES, "recommencer": "Recommencer le chapitre 10",
		"aller_vers": "au-delà du périmètre (chapitre 10)", "rien": "Plus rien à résoudre dehors.",
		"chaine_fin": PartiePerimetre.CHAINE_FIN},
}


static func registre(ch: int) -> Dictionary:
	return REGISTRE[clampi(ch, 1, CHAPITRES)]
var chapitre := 1
## Plus haut chapitre ouvert : le 2 s'ouvre quand le joueur est sorti de la chambre 17.
## Rejouer la chambre ne le referme pas.
var chapitre_ouvert := 1
## État gardé des chapitres qui ne sont pas en cours, au format de la sauvegarde.
var blocs: Dictionary = {}
## v51 (audit n°10, A10-06 ; choix de Tibo du 17/12) : instantané de la fin du chapitre 6 pris à
## l'entrée de l'acte II (chapitre 7) : {"priorite", "methode_g61"}. Vide tant que l'acte II n'a
## pas commencé. Une fois pris, il ne change plus : rejouer le chapitre 6 garde ses propres
## rapports sans changer la mission du chapitre 7. Écrit sous « campagne », clé « acte2 ».
var instantane_acte2: Dictionary = {}
## Équipement du sous-sol (v37) : {"version": 1, "ceinture": "O41" ou ""}. Vide ailleurs.
var equipement: Dictionary = {}
const VERSION_EQUIPEMENT := 1
## Le décor construit par la scène principale (Chambre ou Aile), ou null.
var niveau: Node = null
## La scène vient d'être rechargée pour changer de chapitre : la partie en mémoire continue
## sans repasser par l'écran d'accueil.
var reprise_directe := false

var en_vr := false
var mobile := false
var en_pause := false
var demarrage_direct := false
var objets: Dictionary = {}
var acteur: Node = null

var reglages := {
	"deplacement": "continu",
	"vitesse": 1.6,
	"rotation": "fluide",
	"angle_cran": 30.0,
	"vitesse_rotation": 90.0,
	"vignette": true,
	"assis": false,
	"sous_titres": true,
	"taille_texte": 1.0,
	"sans_clignotement": false,
	## Combat fictif du sous-sol (v34) : exploration (aucune attaque), assiste, normal, difficile.
	"difficulte": "normal",
	## Intensité des vibrations (v35) : 0 coupées, 0,5 réduites, 1 normales.
	"vibrations": 1.0,
	## Ceinture du sous-sol en VR (v37) : côté et hauteur (mètres, par rapport au réglage de base).
	"ceinture_cote": "droite",
	"ceinture_hauteur": 0.0,
	"luminosite": 1.0,
	## Qualité de l'image (v63, voir qualite.gd) ; « profil » : suivre le profil choisi.
	"qualite": "qualite",
	"qualite_msaa": "profil",
	"qualite_effets": "profil",
	"qualite_ombres": "profil",
	"qualite_echelle": "profil",
	"contraste_indices": false,
	"aides_immediates": false,
	"vol_general": 1.0,
	"vol_voix": 1.0,
	"vol_ambiance": 0.8,
	"vol_effets": 1.0,
	"vol_musique": 0.75,
	"indications": true,
	"sensibilite": 1.0,
	"plein_ecran": true,
	"manette_inverser": false,
	"mesures": false,
	# Malaises adoucis (v20) : voile plus léger, pas de vue qui penche, vibrations réduites.
	"malaise_doux": false,
	# Mains VR (v17) : réglées dans le casque, menu Confort, « Régler les mains ».
	"main_avant": 0.0,
	"main_haut": 0.0,
	"main_ecart": 0.0,
	"main_inclinaison": 0.0,
	"main_rotation": 0.0,
	"main_taille": 100.0,
	"doigts_repos": 18.0,
	"doigts_serres": 80.0,
	"distance_prise": 10.0,
	"devissage_inverse": false,
	"montrer_prise": false,
}

## Valeurs de départ des réglages des mains, pour « Remettre les mains par défaut ».
const MAINS_DEFAUT := {
	"main_avant": 0.0,
	"main_haut": 0.0,
	"main_ecart": 0.0,
	"main_inclinaison": 0.0,
	"main_rotation": 0.0,
	"main_taille": 100.0,
	"doigts_repos": 18.0,
	"doigts_serres": 80.0,
	"distance_prise": 10.0,
	"devissage_inverse": false,
	"montrer_prise": false,
}

## Valeurs permises des réglages chiffrés : [minimum, maximum], les mêmes que dans les menus.
## Un fichier de réglages abîmé ou modifié à la main ne peut pas en sortir (v20).
const BORNES := {
	"vitesse": [1.0, 2.2],
	"angle_cran": [15.0, 45.0],
	"vitesse_rotation": [60.0, 140.0],
	"taille_texte": [1.0, 1.6],
	"luminosite": [0.8, 1.5],
	"vol_general": [0.0, 1.0],
	"vibrations": [0.0, 1.0],
	"ceinture_hauteur": [-0.16, 0.16],
	"vol_voix": [0.0, 1.0],
	"vol_ambiance": [0.0, 1.0],
	"vol_effets": [0.0, 1.0],
	"vol_musique": [0.0, 1.0],
	"sensibilite": [0.6, 2.0],
	"main_avant": [-8.0, 8.0],
	"main_haut": [-8.0, 8.0],
	"main_ecart": [-5.0, 5.0],
	"main_inclinaison": [-60.0, 60.0],
	"main_rotation": [-45.0, 45.0],
	"main_taille": [70.0, 130.0],
	"doigts_repos": [0.0, 60.0],
	"doigts_serres": [40.0, 110.0],
	"distance_prise": [5.0, 20.0],
}
## Réglages à choix : les seules valeurs connues.
const CHOIX := {
	"deplacement": ["continu", "teleportation"],
	"rotation": ["crans", "fluide"],
	"difficulte": ["exploration", "assiste", "normal", "difficile"],
	"ceinture_cote": ["droite", "gauche"],
	"qualite": ["confort", "equilibre", "qualite"],
	"qualite_msaa": ["profil", "non", "2x", "4x"],
	"qualite_effets": ["profil", "reduits", "moderes", "complets"],
	"qualite_ombres": ["profil", "reduites", "completes"],
	"qualite_echelle": ["profil", "70", "85", "100"],
}
## Valeurs de départ de tous les réglages (copie faite au lancement, avant de lire le fichier).
var _defauts: Dictionary = {}

var _sauvegarde_demandee := false
## Une partie est-elle chargée ou commencée ? Faux au lancement, tant que le joueur n'a pas choisi
## « Continuer » ou « Nouvelle partie » : jusque-là, rien n'est jamais écrit dans la sauvegarde (v24).
var session_ouverte := false
## Visite du pavillon en cours (v66) : aucune partie n'est ouverte pendant ce temps.
var visite := false
## Le chapitre visité : 8 (le pavillon) ou 9 (le centre de contrôle, v72).
var visite_chapitre := 8
## La partie d'essai ou la visite demandée au lancement est déjà prête : la scène peut être rechargée.
var essai_prepare := false
## Nouveaux essais d'une sauvegarde automatique qui a échoué : attente en secondes avant
## chacun. Après le dernier, le jeu attend la prochaine étape (v25).
const DELAIS_ESSAI := [5.0, 15.0, 45.0, 120.0]
var _essais := 0
var _prochain_essai := 0.0
var _temps := 0.0
## Temps écoulé depuis le lancement, menus compris (les sous-titres s'effacent même en pause).
var _temps_reel := 0.0
var _fin_message := 0.0
var _annonce_betise := -1.0


func _ready() -> void:
	mobile = OS.has_feature("android") or OS.has_feature("mobile")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_defauts = reglages.duplicate(true)
	if mode_essai(OS.get_cmdline_args() + OS.get_cmdline_user_args()):
		# Les tests et les captures n'écrasent jamais la vraie sauvegarde ni les réglages.
		CHEMIN_SAUVEGARDE = "user://test_sauvegarde.json"
		CHEMIN_TEMP = "user://test_sauvegarde.tmp"
		CHEMIN_PRECEDENTE = "user://test_sauvegarde.bak"
		CHEMIN_REGLAGES = "user://test_reglages.cfg"
		return
	var args := OS.get_cmdline_args() + OS.get_cmdline_user_args()
	if chapitre_essai(args) > 0 or visite_demandee(args):
		# Essai d'un chapitre choisi (v42) : une partie à part, la vraie sauvegarde n'est pas
		# touchée ; les réglages (confort, rotation…) restent ceux du joueur.
		CHEMIN_SAUVEGARDE = "user://essai_sauvegarde.json"
		CHEMIN_TEMP = "user://essai_sauvegarde.tmp"
		CHEMIN_PRECEDENTE = "user://essai_sauvegarde.bak"
	charger_reglages()


func _process(delta: float) -> void:
	_temps_reel += delta
	if not en_pause:
		_temps += delta
		if chrono_actif and duree_jeu >= 0.0 and not a(drapeau_fin()):
			duree_jeu += delta
	# La bêtise est annoncée après le gag, quand ses propres messages sont passés.
	if _annonce_betise >= 0.0 and _temps >= _annonce_betise and _temps >= _fin_message + 1.0:
		_annonce_betise = -1.0
		if not a(drapeau_fin()):
			dire("Bêtise notée dans le carnet (%d sur %d)." % [betises.size(), betises_de(chapitre).size()], 3.5)
	# Sauvegarde automatique : si l'écriture échoue, la demande reste en attente et le jeu
	# réessaie quelques fois, de plus en plus tard, jamais à chaque image (v25).
	if _sauvegarde_demandee and _temps_reel >= _prochain_essai:
		if sauvegarder():
			_sauvegarde_demandee = false
		else:
			_essais += 1
			if _essais >= DELAIS_ESSAI.size() + 1:
				# Abandon jusqu'à la prochaine étape du jeu ; l'état reste « erreur ».
				_sauvegarde_demandee = false
			else:
				_prochain_essai = _temps_reel + DELAIS_ESSAI[_essais - 1]


## Temps de jeu : il s'arrête quand le carnet ou un menu est ouvert (et sur les écrans d'accueil
## et de fin). Lire un papier ne l'arrête pas : le temps de lecture compte dans la durée du séjour.
func temps() -> float:
	return _temps


## Temps réel : il continue pendant les menus (v20). Les sous-titres s'effacent d'après lui,
## car la voix qu'ils accompagnent ne s'arrête pas quand on ouvre le carnet.
func temps_reel() -> float:
	return _temps_reel


# --- Drapeaux -------------------------------------------------------------

func a(drapeau: String) -> bool:
	return drapeaux.get(drapeau, false)


func poser(drapeau: String) -> void:
	if a(drapeau):
		return
	drapeaux[drapeau] = true
	if drapeau == FINS[chapitre] and chapitre < CHAPITRES:
		chapitre_ouvert = maxi(chapitre_ouvert, chapitre + 1)
	dernier_progres = _temps
	drapeaux_changes.emit()
	carnet_change.emit()
	demander_sauvegarde()


func demander_sauvegarde() -> void:
	# Sur l'écran d'accueil, aucune partie n'est encore chargée : rien à écrire (v24).
	if session_ouverte:
		if not _sauvegarde_demandee and _essais >= DELAIS_ESSAI.size() + 1:
			# Les essais précédents étaient épuisés : une nouvelle étape relance un cycle.
			_essais = 0
			_prochain_essai = 0.0
		_sauvegarde_demandee = true


## Où en est la sauvegarde : "ok", "attente" (une écriture est demandée ou sera réessayée)
## ou "erreur" (les essais sont épuisés, la dernière sauvegarde valide est gardée).
func etat_sauvegarde() -> String:
	if _sauvegarde_demandee:
		return "attente"
	return "erreur" if derniere_erreur_sauvegarde != "" else "ok"


## Le décor va être détruit (recommencer, changer de chapitre, nouvelle partie) : ce qui sera
## écrit avant la reconstruction ne doit plus rien tenir de lui, ni ses objets ni l'état de
## ses pièces (v24).
func detacher_decor() -> void:
	objets = {}
	source_pieces = Callable()
	_sauvegarde_demandee = false


## Quitter : la partie n'est écrite que si une partie est vraiment en cours. Quitter depuis
## l'écran d'accueil ne touche ni à la sauvegarde ni à sa copie précédente (v24).
func sauvegarder_en_quittant() -> bool:
	if not session_ouverte:
		return false
	return sauvegarder()


## Même chose, en distinguant les trois cas (v25) : "aucune" (pas de partie ouverte, rien à
## écrire, on peut quitter), "ok" (partie écrite) ou "echec" (l'écriture a échoué : c'est au
## joueur de décider s'il quitte quand même).
func sauvegarder_pour_quitter() -> String:
	if not session_ouverte:
		return "aucune"
	return "ok" if sauvegarder() else "echec"


## Revient à l'état du lancement du jeu : aucune partie chargée (utilisé par les tests).
func fermer_session() -> void:
	session_ouverte = false
	_sauvegarde_demandee = false
	_essais = 0
	_prochain_essai = 0.0
	derniere_erreur_sauvegarde = ""
	chapitre = 1
	chapitre_ouvert = 1
	blocs = {}
	instantane_acte2 = {}
	_etat_neuf()


# --- Carnet ---------------------------------------------------------------

## Drapeau posé quand le chapitre en cours est terminé.
func drapeau_fin() -> String:
	return FINS[chapitre]


static func preuves_de(ch: int) -> Array:
	return registre(ch)["preuves"]


static func betises_de(ch: int) -> Dictionary:
	return registre(ch)["betises"]


func objectif() -> String:
	if chapitre == 10:
		return PartiePerimetre.objectif()
	if chapitre == 9:
		return PartieControle.objectif()
	if chapitre == 8:
		return PartiePavillon.objectif()
	if chapitre == 7:
		if a("chapitre_8"):
			return "Le sas du pavillon est franchi : chapitre 8, le pavillon condamné, par l'écran de fin ou le menu Partie."
		if a("s7_b71_valide"):
			return "Entrer entièrement dans le sas du pavillon."
		if a("s7_b71_imprime"):
			return "Présenter l'autorisation B71 au lecteur du sas du pavillon."
		if a("s7_d71_resolu") and a("s7_g71_resolu"):
			return "Au pupitre de l'approche, demander ACCÈS PAVILLON."
		if a("s7_courant"):
			return "Traverser le jardin : depuis le sol vert du refuge, apaiser D-71 et renvoyer G-71 en maintenance."
		if a("s7_signal") and a("s7_copie"):
			return "Au coffret du parvis : ONDE et ANNEAU dans leurs logements, puis MARCHE."
		if a("s7_plan"):
			var reste := []
			if not a("s7_signal"):
				reste.append("le signal de secours au kiosque (nord)")
			if not a("s7_copie"):
				reste.append("la copie au relais (sud)")
			return "Remettre les deux circuits en service : " + " et ".join(PackedStringArray(reste)) + ", dans l'ordre de ton choix."
		if a("s7_sortie"):
			return "Explorer la cour : lire le plan du parvis, puis choisir l'allée nord ou sud."
		return "Ouvrir la porte du sas (OUVRIR), puis sortir dans la cour."
	if chapitre == 6:
		if a("chapitre_7"):
			return "Acte I terminé. La cour existe ; le périmètre est fermé. Chapitre 7, la cour du silence : par l'écran de fin ou le menu Partie."
		if a("s6_l61_valide"):
			return "Entrer dans le sas de la cour."
		if a("s6_choix"):
			return "Présenter l'autorisation L61 au lecteur du sas de la cour, dans l'atelier."
		if a("s6_contact"):
			return "Choisir la priorité au panneau de la liaison, puis confirmer."
		if a("s6_g61_resolu"):
			return "Appeler la liaison T-06."
		if a("s6_g61_vu"):
			return "Renvoyer le Veilleur G-61 en maintenance, depuis le sol vert du refuge."
		if a("s6_derivation"):
			return "Passer par l'atelier de projection."
		if a("s6_controle"):
			return "Trouver la vraie sortie au pupitre du contrôle."
		if a("s6_contradiction"):
			return "Présenter la carte C61 au lecteur du contrôle."
		if a("s6_hall"):
			return "Comparer l'image de validation et le vitrage du hall."
		if a("s6_transfert"):
			return "Présenter le ticket T61 au lecteur du hall."
		return "Valider les formalités de sortie au poste de sécurité."
	if chapitre == 5:
		if a("chapitre_6"):
			return "Le laboratoire a livré ses originaux. La sortie de service est ouverte : chapitre 6, la dernière porte."
		if a("s5_l51_valide"):
			return "Franchir le sas de sortie."
		if a("s5_p51_s2"):
			return "Prendre la copie L51 et la présenter au lecteur de la sortie."
		if a("s5_noyau"):
			return "Arrêter le Conservateur depuis le refuge du noyau."
		if a("s5_lecture"):
			return "Entrer dans le noyau avec le badge NOYAU."
		if a("s5_originaux"):
			return "Lire l'original au terminal d'archives."
		if a("s5_r51_resolu"):
			return "Ouvrir le coffre et porter l'original à la salle des originaux."
		if a("s5_essai"):
			return "Traiter la trace de la chambre d'essai, depuis le refuge."
		if a("s5_reference"):
			return "Synchroniser les références et retrouver la bonne séquence."
		return "Retrouver les enregistrements originaux et sortir du secteur L-04."
	if chapitre == 4:
		if a("chapitre_5"):
			return "Le laboratoire L-04 est ouvert : chapitre 5, le Protocole 17."
		if a("s4_sas"):
			return "Franchir le sas du laboratoire."
		if a("s4_g41_resolu"):
			return "Présenter l'autorisation L-04 au lecteur du sas."
		if a("s4_a41"):
			return "Gagner le sas du laboratoire. Le monte-charge est gardé."
		if a("s4_d41_resolu"):
			return "Trouver l'autorisation de service dans le confinement."
		if a("s4_confinement"):
			return "Explorer le secteur de confinement. Le refuge est toujours ouvert."
		if a("s4_courant"):
			return "Obtenir l'autorisation de secteur, à la chaufferie."
		return "Remettre le secteur sous tension et trouver le laboratoire."
	if chapitre == 3:
		if a("chapitre_4"):
			return "Le niveau -1 est ouvert : continuer vers le chapitre 4."
		if a("a3_porte"):
			return "Franchir la porte du niveau -1."
		if a("a3_badge"):
			return "Présenter le badge à la porte « SERVICE — NIVEAU -1 »."
		return "Découvrir ce que les archives disent du patient 17."
	if chapitre == 2:
		if a("chapitre_3"):
			return "Les archives sont ouvertes : continuer vers le chapitre 3."
		if a("grille_ouverte"):
			return "Entrer dans les archives."
		return "Ouvrir la grille des archives, au bout du couloir."
	if a("chapitre_2"):
		return "Explorer l'aile abandonnée."
	return "Trouver comment sortir de la chambre."


func ajouter_note(id: String, titre: String, texte: String) -> void:
	for n in notes:
		if n["id"] == id:
			return
	notes.append({"id": id, "titre": titre, "texte": texte})
	# Seuil passé : la note reste lisible, mais le rapport de sortie ne change plus.
	if id in preuves_de(chapitre) and not preuves.has(id) and bilan_fige.is_empty():
		preuves.append(id)
	carnet_change.emit()
	demander_sauvegarde()


func a_note(id: String) -> bool:
	for n in notes:
		if n["id"] == id:
			return true
	return false


func dire(texte: String, duree := 2.5) -> void:
	_fin_message = _temps + duree
	message.emit(texte, duree)


## Un message est-il encore affiché ?
func message_en_cours() -> bool:
	return _temps < _fin_message


func afficher_sous_titre(texte: String, duree: float) -> void:
	sous_titre.emit(texte, duree)


func lire(titre: String, texte: String) -> void:
	lecture.emit(titre, texte)


# --- Bêtises et rapport de sortie (v19) ---------------------------------------

## Note une bêtise (une seule fois chacune). Renvoie vrai si elle est nouvelle.
## delai_annonce : secondes avant le petit message « Bêtise notée » (le temps que le gag
## finisse) ; négatif : rien n'est annoncé ni sauvegardé (reprise d'une partie).
func noter_betise(id: String, delai_annonce := 10.0) -> bool:
	if not betises_de(chapitre).has(id) or betises.has(id):
		return false
	# Seuil passé : le rapport de sortie est figé, plus rien ne s'y ajoute.
	if not bilan_fige.is_empty():
		return false
	betises.append(id)
	carnet_change.emit()
	if delai_annonce >= 0.0:
		_annonce_betise = maxf(_annonce_betise, _temps + delai_annonce)
		demander_sauvegarde()
	return true


## Les bêtises trouvées, dans l'ordre du dossier (une phrase par bêtise).
func betises_trouvees() -> Array:
	var r := []
	var table := betises_de(chapitre)
	for id in table:
		if betises.has(id):
			r.append(table[id])
	return r


## Rapport de sortie figé quand le joueur passe le seuil (v20). Vide tant qu'il est dans la chambre.
## Ce qu'il fait ensuite dans le couloir ne le change plus, et la partie reprise affiche le même.
var bilan_fige: Dictionary = {}
## Pièces du chapitre 6 normalisées pendant la relecture d'un bloc (v51).
var _pieces6 = null


func figer_bilan() -> void:
	if bilan_fige.is_empty():
		bilan_fige = _calculer_bilan()


## Ce que le joueur a fait dans la chambre, pour l'écran de fin du chapitre.
func bilan() -> Dictionary:
	if not bilan_fige.is_empty():
		return bilan_fige.duplicate()
	return _calculer_bilan()


## Méthodes de résolution des rencontres du sous-sol, d'après l'état vivant (v33).
func _rencontres_vivantes() -> Dictionary:
	var m = _pieces_vivantes().get("methodes", {})
	if typeof(m) != TYPE_DICTIONARY:
		m = {}
	var r := {}
	if a("s4_d41_resolu"):
		r["d41"] = str(m.get("d41", "calmer"))
	if a("s4_g41_resolu"):
		r["g41"] = str(m.get("g41", "contournement"))
	return r


func _calculer_bilan() -> Dictionary:
	var aides := 0
	for k in niveau_aide:
		aides += clampi(int(niveau_aide[k]), 0, 3)
	var trouvees := 0
	for id in preuves_de(chapitre):
		if preuves.has(id):
			trouvees += 1
	var b := {
		"duree": duree_jeu,
		"aides": aides,
		"preuves": trouvees,
		"preuves_total": preuves_de(chapitre).size(),
		"betises": betises.size(),
		"betises_total": betises_de(chapitre).size(),
	}
	if chapitre == 4:
		# v33 : la manière dont chaque rencontre a été résolue est figée avec le rapport.
		b["rencontres"] = _rencontres_vivantes()
	elif chapitre == 5:
		b["rencontres"] = _rencontres_labo_vivantes()
	elif chapitre == 6:
		# v47 : la manière dont le Veilleur a été résolu et la priorité choisie sont figées.
		b["rencontres"] = _rencontres_sortie_vivantes()
		b["priorite"] = _priorite_vivante()
	elif chapitre == 7:
		# v52 : la priorité d'origine (figée à l'entrée de l'acte II), jamais la valeur vivante du 6.
		# v53 : méthodes des gardiens et ordre des branches.
		b["priorite"] = priorite_origine()
		b["rencontres"] = _rencontres_cour_de(_pieces_vivantes())
		b["ordre"] = _ordre_cour_de(_pieces_vivantes())
	elif chapitre == 8:
		b.merge(PartiePavillon.complement_bilan())
	elif chapitre == 9:
		b.merge(PartieControle.complement_bilan())
	elif chapitre == 10:
		b.merge(PartiePerimetre.complement_bilan())
	return b


## Méthode du Veilleur G-61, d'après l'état vivant (chapitre 6).
func _rencontres_sortie_vivantes() -> Dictionary:
	var r := {}
	if a("s6_g61_resolu"):
		var m := EnigmesSortie.methode_relue(_pieces_vivantes())
		r["g61"] = m if m != "" else "maintenance"
	return r


## Priorité transmise à T-06 (« temoin » ou « copie »), "" avant le choix.
func _priorite_vivante() -> String:
	if not a("s6_choix"):
		return ""
	var c := EnigmesSortie.choix_relu(_pieces_vivantes())
	return c if c != "" else "temoin"


## Méthodes de résolution du laboratoire (R-51, séquences de P-51), d'après l'état vivant.
func _rencontres_labo_vivantes() -> Dictionary:
	var m = _pieces_vivantes().get("methodes", {})
	if typeof(m) != TYPE_DICTIONARY:
		m = {}
	var r := {}
	for c in [["r51", "s5_r51_resolu", "stabilisation"], ["p51_s1", "s5_p51_s1", "pupitre"], ["p51_s2", "s5_p51_s2", "pupitre"]]:
		if a(c[1]):
			var x = m.get(c[0], c[2])
			r[c[0]] = str(x) if typeof(x) == TYPE_STRING and EnigmesLabo.METHODES_PAR[c[0]].has(x) else c[2]
	return r


## « 41 s », « 23 min 05 s », « 1 h 02 min ».
static func texte_duree(secondes: float) -> String:
	var total := int(round(maxf(0.0, secondes)))
	var h := floori(total / 3600.0)
	var m := floori((total % 3600) / 60.0)
	var s := total % 60
	if h > 0:
		return "%d h %02d min" % [h, m]
	if m > 0:
		return "%d min %02d s" % [m, s]
	return "%d s" % s


## Ce que le personnel pense du patient, selon ses bêtises et les preuves qu'il a trouvées.
static func avis_personnel(b: Dictionary) -> String:
	var n := int(b.get("betises", 0))
	var avis := "Patient modèle. Beaucoup trop calme pour être honnête."
	if n >= int(b.get("betises_total", 5)):
		avis = "Patient ingérable. A fait toutes les bêtises possibles."
	elif n >= 3:
		avis = "Patient agité. Ne rien laisser à sa portée."
	elif n >= 1:
		avis = "Patient curieux. À surveiller."
	if int(b.get("preuves", 0)) >= int(b.get("preuves_total", 4)):
		avis += " Il en sait trop."
	return avis


const TITRE_BILAN := "Rapport de sortie du patient 17"
const TITRE_BILAN_AILE := "Rapport d'exploration — Secteur B"
const TITRE_BILAN_ARCHIVES := "Rapport de consultation — Archives"
const TITRE_BILAN_SOUS_SOL := "Rapport d'intervention — Niveau -1"
const TITRE_BILAN_LABO := "Rapport de session — Laboratoire L-04"
const TITRE_BILAN_SORTIE := "Rapport de sortie — Sortie de service"
const TITRE_BILAN_COUR := "Rapport de passage — Cour de service"


func titre_bilan() -> String:
	return registre(chapitre)["titre_bilan"]


## Rencontres du sous-sol : combien sont résolues, et comment (la manière ne change rien à la fin).
func texte_rencontres() -> String:
	# Rapport figé (fin du chapitre) : ses rencontres ; sinon l'état vivant.
	var m: Dictionary = bilan_fige["rencontres"] if bilan_fige.has("rencontres") else _rencontres_vivantes()
	return texte_rencontres_de(m)


## Les rencontres d'un rapport, en une ligne (v36 : aussi pour les bilans du carnet global).
static func texte_rencontres_de(m: Dictionary) -> String:
	var details := []
	if m.has("d41"):
		details.append("présence D-41 " + str({"calmer": "calmée depuis le refuge", "combat": "neutralisée"}.get(m["d41"], "résolue")))
	if m.has("g41"):
		details.append("Gardien " + str({"contournement": "contourné", "combat": "neutralisé"}.get(m["g41"], "résolu")))
	var t := "%d sur 2" % details.size()
	if not details.is_empty():
		t += " (" + ", ".join(PackedStringArray(details)) + ")"
	return t


## Avis du service de sécurité sur le passage au sous-sol (chapitre 4).
static func avis_sous_sol(b: Dictionary) -> String:
	var avis := "Le patient a traversé le niveau -1."
	if int(b.get("betises", 0)) >= 2:
		avis = "Le patient a dérangé le matériel de maintenance."
	if int(b.get("preuves_total", 0)) > 0 and int(b.get("preuves", 0)) >= int(b.get("preuves_total", 0)):
		avis += " Transferts consultés sans autorisation."
	return avis


## La Rémanence dans un rapport du laboratoire (la manière ne change rien à la fin).
static func texte_r51(m: Dictionary) -> String:
	if not m.has("r51"):
		return "non résolue"
	return {"stabilisation": "stabilisée", "combat": "dissipée par le stabilisateur"}.get(m["r51"], "résolue")


## Le Conservateur dans un rapport du laboratoire, séquence par séquence.
static func texte_p51(m: Dictionary) -> String:
	var d := []
	for k in [["p51_s1", "séquence 1"], ["p51_s2", "séquence 2"]]:
		if m.has(k[0]):
			d.append("%s %s" % [k[1], {"pupitre": "au pupitre", "combat": "au stabilisateur"}.get(m[k[0]], "résolue")])
	return "arrêté (" + ", ".join(PackedStringArray(d)) + ")" if d.size() == 2 else ("en cours (" + ", ".join(PackedStringArray(d)) + ")" if not d.is_empty() else "non résolu")


## Le Veilleur dans un rapport de la sortie de service.
static func texte_g61(m: Dictionary) -> String:
	if not m.has("g61"):
		return "non résolu"
	return {"maintenance": "renvoyé en maintenance", "combat": "neutralisé à l'émetteur"}.get(m["g61"], "résolu")


## Les gardiens du jardin dans un rapport de la cour (la manière ne change rien à la fin).
static func texte_gardiens(m: Dictionary) -> String:
	var d := []
	if m.has("d71"):
		d.append("D-71 " + str({"calmer": "calmé depuis le refuge", "combat": "neutralisé à l'émetteur"}.get(m["d71"], "résolu")))
	if m.has("g71"):
		d.append("G-71 " + str({"maintenance": "renvoyé en maintenance", "combat": "neutralisé à l'émetteur"}.get(m["g71"], "résolu")))
	return ", ".join(PackedStringArray(d)) if not d.is_empty() else "non résolus"


static func texte_ordre(o) -> String:
	return {"nord_sud": "le signal (nord), puis la copie (sud)", "sud_nord": "la copie (sud), puis le signal (nord)",
		"nord": "le signal (nord) seulement", "sud": "la copie (sud) seulement"}.get(str(o), "aucune branche")


## Avis du service des jardins (chapitre 7) : jamais de jugement selon la priorité ou l'ordre.
static func avis_cour(b: Dictionary) -> String:
	var avis := "Passage dans la cour enregistré."
	if int(b.get("betises", 0)) >= 2:
		avis = "Le patient a dérangé le matériel des jardins."
	if int(b.get("preuves_total", 0)) > 0 and int(b.get("preuves", 0)) >= int(b.get("preuves_total", 0)):
		avis += " Le réseau a été observé de trop près."
	return avis


## La priorité transmise à T-06 dans un rapport.
static func texte_priorite_origine(p) -> String:
	if p == "temoin" or p == "copie":
		return texte_priorite(p)
	return "aucune reçue (ancienne partie)"


static func texte_priorite(p) -> String:
	return {"temoin": "signal de secours du témoin T-06", "copie": "copie du registre"}.get(str(p), "aucune")


## Avis du service des sorties (chapitre 6) : jamais de jugement selon la priorité choisie.
static func avis_sortie(b: Dictionary) -> String:
	var avis := "Sortie enregistrée."
	if int(b.get("preuves_total", 0)) > 0 and int(b.get("preuves", 0)) >= int(b.get("preuves_total", 0)):
		avis += " Le décor a été examiné de trop près."
	return avis


## Avis du laboratoire L-04 (chapitre 5) : jamais de jugement selon le nombre de coups.
static func avis_labo(b: Dictionary) -> String:
	var avis := "Session 17 enregistrée."
	if int(b.get("preuves_total", 0)) > 0 and int(b.get("preuves", 0)) >= int(b.get("preuves_total", 0)):
		avis += " Divergences consultées sans autorisation."
	return avis


## Avis de l'administration sur la consultation des archives (chapitre 3).
static func avis_archives(b: Dictionary) -> String:
	var avis := "Le patient a consulté les documents autorisés."
	if int(b.get("betises", 0)) >= 2:
		avis = "Il a posé trop de questions."
	if int(b.get("preuves_total", 0)) > 0 and int(b.get("preuves", 0)) >= int(b.get("preuves_total", 0)):
		avis += " Identité toujours non résolue."
	return avis


## Avis du personnel sur l'exploration de l'aile (chapitre 2).
static func avis_aile(b: Dictionary) -> String:
	var n := int(b.get("betises", 0))
	var avis := "Le patient observe."
	if n >= 3:
		avis = "Le personnel regrette de ne pas avoir rangé le matériel."
	elif n >= 1:
		avis = "Le patient explore les installations avec une curiosité inhabituelle."
	if int(b.get("preuves_total", 0)) > 0 and int(b.get("preuves", 0)) >= int(b.get("preuves_total", 0)):
		avis += " Le patient a rassemblé des éléments qui ne lui étaient pas destinés."
	return avis


## Les lignes du rapport de sortie affiché à la fin du chapitre.
func lignes_bilan() -> Array:
	var b := bilan()
	if chapitre == 4 and not b.has("rencontres"):
		b["rencontres"] = _rencontres_vivantes()
	elif chapitre == 5 and not b.has("rencontres"):
		b["rencontres"] = _rencontres_labo_vivantes()
	elif chapitre == 6:
		if not b.has("rencontres"):
			b["rencontres"] = _rencontres_sortie_vivantes()
		if not b.has("priorite"):
			b["priorite"] = _priorite_vivante()
	elif chapitre == 7:
		if not b.has("priorite"):
			b["priorite"] = priorite_origine()
		if not b.has("rencontres"):
			b["rencontres"] = _rencontres_cour_de(_pieces_vivantes())
		if not b.has("ordre"):
			b["ordre"] = _ordre_cour_de(_pieces_vivantes())
	return lignes_bilan_de(b, chapitre)


## Les lignes d'un rapport de sortie (celui du chapitre en cours ou un rapport figé d'un autre
## chapitre, pour le carnet global de la v36).
static func lignes_bilan_de(b: Dictionary, ch: int) -> Array:
	if ch >= 2:
		var r := [
			"Durée : " + (texte_duree(b["duree"]) if b["duree"] >= 0.0 else "non mesurée"),
			"Aides demandées : " + (str(b["aides"]) if b["aides"] > 0 else "aucune"),
		]
		if int(b["preuves_total"]) > 0:
			r.append("Preuves trouvées : %d sur %d" % [b["preuves"], b["preuves_total"]])
		if int(b["betises_total"]) > 0:
			r.append("Bêtises : %d sur %d" % [b["betises"], b["betises_total"]])
		if ch == 10:
			r.append_array(PartiePerimetre.lignes_bilan(b))
		elif ch == 9:
			r.append_array(PartieControle.lignes_bilan(b))
		elif ch == 8:
			r.append_array(PartiePavillon.lignes_bilan(b))
		elif ch == 7:
			r.append("Gardiens du jardin : %s" % texte_gardiens(b.get("rencontres", {})))
			r.append("Ordre des branches : %s" % texte_ordre(b.get("ordre", "")))
			r.append("Priorité d'origine : %s" % texte_priorite_origine(b.get("priorite", "")))
			r.append("Avis du service des jardins : « %s »" % avis_cour(b))
		elif ch == 6:
			r.append("Veilleur G-61 : %s" % texte_g61(b.get("rencontres", {})))
			r.append("Priorité transmise : %s" % texte_priorite(b.get("priorite", "")))
			r.append("Avis du service des sorties : « %s »" % avis_sortie(b))
		elif ch == 5:
			r.append("Rémanence : %s" % texte_r51(b.get("rencontres", {})))
			r.append("Conservateur : %s" % texte_p51(b.get("rencontres", {})))
			r.append("Avis du laboratoire : « %s »" % avis_labo(b))
		elif ch == 4:
			r.append("Rencontres résolues : %s" % texte_rencontres_de(b.get("rencontres", {})))
			r.append("Avis de la sécurité : « %s »" % avis_sous_sol(b))
		elif ch == 3:
			r.append("Avis de l'administration : « %s »" % avis_archives(b))
		else:
			r.append("Avis du personnel : « %s »" % avis_aile(b))
		return r
	return [
		"Durée du séjour : " + (texte_duree(b["duree"]) if b["duree"] >= 0.0 else "non mesurée"),
		"Aides demandées : " + (str(b["aides"]) if b["aides"] > 0 else "aucune"),
		"Preuves trouvées : %d sur %d" % [b["preuves"], b["preuves_total"]],
		"Bêtises : %d sur %d" % [b["betises"], b["betises_total"]],
		"Avis du personnel : « %s »" % avis_personnel(b),
	]


## Le rapport en un seul texte, titre compris.
func texte_bilan() -> String:
	return titre_bilan() + "\n" + "\n".join(lignes_bilan())


# --- Carnet d'enquête global (v36) ----------------------------------------

## Notes regroupées dans une seule note assemblée : on ne montre plus les morceaux.
const NOTES_ASSEMBLEES := {1: ["D01", "D02", "D03"]}
const DRAPEAU_ASSEMBLEE := {1: "note_assemblee"}


## Les notes lues dans tous les chapitres déjà ouverts, en lecture seule.
## filtre 0 : tous ; 1 à CHAPITRES : ce chapitre seulement. Chaque entrée est une copie :
## {"chapitre", "id", "titre", "texte", "preuve"}. Le chapitre en cours vient de l'état vivant,
## les autres de leur bloc gardé (un bloc abîmé est ignoré). Jamais rien d'un chapitre pas
## encore ouvert. Ordre : par chapitre, puis dans l'ordre de découverte ; une même note
## (chapitre, identifiant) n'apparaît qu'une fois.
func carnet_global(filtre := 0) -> Array:
	var r := []
	for ch in range(1, mini(chapitre_ouvert, CHAPITRES) + 1):
		if filtre != 0 and filtre != ch:
			continue
		var liste: Array
		var flags: Dictionary
		if ch == chapitre:
			liste = notes
			flags = drapeaux
		else:
			var b = blocs.get(ch, {})
			if not bloc_valide(b, ch):
				continue
			liste = b.get("notes", [])
			flags = b.get("flags", {})
		var masquees: Array = NOTES_ASSEMBLEES.get(ch, []) if bool(flags.get(DRAPEAU_ASSEMBLEE.get(ch, ""), false)) else []
		var vus := {}
		for n in liste:
			if typeof(n) != TYPE_DICTIONARY:
				continue
			var id := str(n.get("id", ""))
			if id == "" or vus.has(id) or id in masquees:
				continue
			vus[id] = true
			r.append({"chapitre": ch, "id": id, "titre": str(n.get("titre", "")), "texte": str(n.get("texte", "")),
				"preuve": id in preuves_de(ch)})
	return r


## Les chapitres déjà ouverts, pour le filtre du carnet global.
func chapitres_decouverts() -> Array:
	var r := []
	for ch in range(1, mini(chapitre_ouvert, CHAPITRES) + 1):
		r.append(ch)
	return r


## Les rapports de sortie figés des chapitres terminés : [{"chapitre", "titre", "lignes"}].
## Le chapitre en cours ne compte que si son rapport est déjà figé ; les compteurs en cours
## n'y figurent jamais.
func bilans_figes() -> Array:
	var r := []
	for ch in range(1, mini(chapitre_ouvert, CHAPITRES) + 1):
		var b: Dictionary = {}
		if ch == chapitre:
			b = bilan_fige.duplicate(true)
		else:
			var bloc = blocs.get(ch, {})
			if not bloc_valide(bloc, ch) or not bool((bloc.get("flags", {}) as Dictionary).get(FINS[ch], false)):
				continue
			if bloc.has("bilan"):
				b = bilan_propre(bloc["bilan"], ch)
		if b.is_empty():
			continue
		r.append({"chapitre": ch, "titre": "Chapitre %d : %s" % [ch, NOMS_CHAPITRE[ch]], "lignes": lignes_bilan_de(b, ch)})
	return r


# --- Objets essentiels ----------------------------------------------------

func enregistrer_objet(objet: Node) -> void:
	objets[objet.id_objet] = objet


func objets_tenus_ou_consommes() -> Array:
	var r := []
	for id in objets:
		var o = objets[id]
		if is_instance_valid(o) and (o.consomme or o.tenu):
			r.append(id)
	return r


const ORDRE_RAPPEL := ["K01", "UV01", "B01", "T01", "F01", "D01", "D02", "D03",
	# Aile abandonnée (v22)
	"K21", "B21", "B22", "M21", "M22", "M23", "C21",
	# Archives interdites (v30), dans l'ordre où on les trouve : ticket, dossiers, rapport,
	# cassette, trace, badge.
	"T31", "D31", "D32", "D33", "R31", "C31", "TR31", "B31",
	# Sous-sol (v32) : clé, bâton de service, modules, autorisation L-04 (jamais consommée).
	"K41", "O41", "M41", "M42", "A41",
	# Laboratoire (v41) : le stabilisateur O51.
	"O51",
	# Sortie de service (v49) : l'émetteur de service O61.
	"O61",
	# Cour du silence (v53) : plaque, module, cartouches (rappelables tant qu'ils ne sont pas logés),
	# autorisation B71 (réutilisable) ; v54 : l'émetteur de jardin O71 (facultatif).
	"M71", "M72", "A71", "A72", "B71", "O71"]


## Objets essentiels que l'on peut rappeler à tout moment : déjà pris en main une fois
## (jamais un objet encore caché ou enfermé), ni tenus ni utilisés.
func objets_rappelables() -> Array:
	var r := []
	for id in ORDRE_RAPPEL:
		var o = objets.get(id)
		if o == null or not is_instance_valid(o) or not a(Objet.DRAPEAUX_PRISE.get(id, "")):
			continue
		if o.essentiel and o.actif and not o.consomme and not o.tenu and not o.range_ceinture:
			r.append(id)
	return r


func rappeler(id: String) -> bool:
	if not objets_rappelables().has(id):
		return false
	var o = objets[id]
	o.recuperer()
	dire("%s : replacé à son point de récupération." % o.nom)
	return true


func recuperer_objets_perdus() -> int:
	var n := 0
	for id in objets:
		var o = objets[id]
		if not is_instance_valid(o):
			continue
		if o.essentiel and o.actif and not o.consomme and not o.tenu:
			if o.est_perdu(true):
				o.recuperer()
				n += 1
	if n > 0:
		dire("Objet replacé à son point de récupération.")
	else:
		dire("Aucun objet perdu.")
	return n


# --- Aides graduées -------------------------------------------------------

const AIDES := {
	"E01": ["Le lit.", "Examine la couture.", "Soulève le coin du matelas pour récupérer la clé."],
	"E02": ["La table de nuit.", "Essaie la serrure du tiroir supérieur.", "Insère la clé du matelas."],
	"E03": ["Un objet fonctionne avec une pile.", "Retourne l'horloge.", "Place sa pile dans la lampe UV."],
	"E04": ["Le lavabo et son miroir.", "Essaie une autre lumière.", "Allume la lampe UV devant le miroir."],
	"E05": ["Le paysage.", "Il est encadré.", "Décroche le tableau pour trouver la cartouche."],
	"E06": ["Sous le lavabo.", "Cherche un outil et examine le panneau de la porte.", "Ouvre le panneau avec l'outil, insère le fusible et referme."],
	"E07": ["Les papiers jetés.", "Assemble les trois fragments.", "Lis l'ordre de service pour connaître le format du code."],
	"E08": ["L'heure arrêtée.", "Quatre chiffres HHMM.", "Saisis 0317 puis VALIDER."],
}


## Aides de l'aile abandonnée (v22), énigmes E09 à E16.
const AIDES_AILE := {
	"E09": ["Un objet a été oublié dans une chambre vide.", "Examine le tiroir de la table de nuit, chambre 16.", "Ouvre le tiroir du haut et prends la clé dans le bac."],
	"E10": ["La clé porte une étiquette.", "P désigne le poste des infirmiers : cherche le casier 2.", "Ouvre le casier 2 avec la clé et prends le badge SERVICE B."],
	"E10b": ["Le casier 2 est déjà ouvert.", "Regarde sur sa tablette.", "Prends le badge SERVICE B dans le casier 2 du poste."],
	"E11b": ["La boîte de maintenance est déjà ouverte.", "Regarde à l'intérieur.", "Prends le badge MAINTENANCE dans la boîte, chambre 18."],
	"E11": ["Les agents laissaient leurs consignes près des interventions.", "Lis la fiche des sanitaires, puis examine la boîte de la chambre 18.", "Molettes sur triangle, cercle, carré, puis tire le loquet et prends le badge MAINTENANCE."],
	"E12": ["Le lecteur du local technique a une batterie autonome.", "Le badge MAINTENANCE lui correspond.", "Présente le badge MAINTENANCE au lecteur, à droite de la porte."],
	"E13": ["Le schéma du tableau indique trois logements.", "Compare les formes et les noms des modules.", "Cercle : éclairage. Triangle : standard. Carré : archives. Puis appuie sur MARCHE."],
	"E14": ["Le standard du poste est alimenté.", "Cherche le cordon C21 et les prises étiquetées.", "Branche le cordon sur POSTE et sur ARCHIVES, puis appuie sur LIAISON."],
	"E15": ["La liaison est prête : il manque l'identification.", "Le badge des infirmiers était dans le casier 2.", "Présente le badge SERVICE B au lecteur de la grille."],
	"E16": ["La grille est ouverte.", "Le passage est devant toi.", "Franchis le seuil des archives."],
}


func aides_table() -> Dictionary:
	return registre(chapitre)["aides"]


## Aides du laboratoire (v40), énigmes E33 à E40. Les variantes « b » et « c » servent quand une
## étape est à moitié faite. Le code du comparateur n'est donné qu'au troisième niveau.
const AIDES_LABO := {
	"E33": ["Le transfert attend.", "Le terminal vert de l'accueil.", "Appuie sur CONSULTER au terminal de l'accueil, puis prends le ticket T51 dans le bac."],
	"E33b": ["Le ticket ouvre une porte.", "Le lecteur de la salle de référence, dans le couloir.", "Présente le ticket T51 au lecteur, à droite de la porte RÉFÉRENCE."],
	"E34": ["Le pupitre attend deux plaques.", "Une est en préparation, l'autre dans la salle de référence.", "Place la plaque ONDE (tablette de la préparation) et la plaque ANNEAU (tiroir de la référence) dans leurs logements, puis SYNC."],
	"E34b": ["Les deux plaques sont en place.", "Le pupitre a un bouton pour les relier.", "Appuie sur SYNC, au pupitre de la référence."],
	"E35": ["La plaque n'a pas toujours dit la même chose.", "Le pupitre change la phase de la salle : relève la plaque dans chaque phase.", "Appuie sur RELEVER en AVANT et en APRÈS, puis traduis la séquence avec la table."],
	"E35b": ["Tu as les deux relevés.", "Remplace chaque symbole de la séquence par son chiffre.", "Tape 241 au comparateur, puis OK."],
	"E35c": ["Le badge ESSAI est imprimé.", "Regarde le bac du comparateur.", "Prends le badge ESSAI et présente-le au lecteur de la chambre d'essai."],
	"E36": ["La trace n'agit pas en phase APRÈS.", "Le pupitre est dans le refuge.", "Depuis le refuge : ISOLER en phase APRÈS, puis passe en AVANT et STABILISER."],
	"E36b": ["La trace est isolée.", "Il reste la référence.", "Passe le pupitre du refuge en AVANT, attends la phase, puis STABILISER."],
	"E37": ["La trace a libéré quelque chose.", "Le coffre de la chambre d'essai.", "Ouvre le coffre, prends le dossier D51 et présente-le au lecteur de la salle des originaux."],
	"E38": ["L'original doit être lu.", "Le terminal d'archives de la salle des originaux.", "Insère D51 dans le terminal, puis appuie sur LECTURE."],
	"E38b": ["Le badge NOYAU est imprimé.", "Regarde le bac du terminal d'archives.", "Prends le badge NOYAU et présente-le au lecteur du noyau."],
	"E39": ["Le Conservateur suit deux motifs.", "La note N55, et le pupitre du refuge du noyau.", "Depuis le refuge : en AVANT, ONDE puis CERCLE ; ensuite en APRÈS, LOSANGE puis ANNEAU."],
	"E39b": ["La première séquence est résolue.", "La seconde se fait dans l'autre phase.", "Passe le pupitre en APRÈS, puis LOSANGE et ANNEAU, depuis le refuge."],
	"E40": ["La copie de sortie est imprimée.", "La console du noyau, puis la porte au bout du couloir.", "Prends L51 à la console de sortie et présente-la au lecteur de la sortie."],
	"E40b": ["La sortie est ouverte.", "Le sas est devant toi.", "Entre entièrement dans le sas de sortie."],
}


## Étape du laboratoire à aider : ce qui reste réellement à faire.
func _etape_labo() -> String:
	if a("chapitre_6"):
		return ""
	if a("s5_l51_valide"):
		return "E40b"
	if a("s5_p51_s2"):
		return "E40"
	if a("s5_p51_s1"):
		return "E39b"
	if a("s5_noyau"):
		return "E39"
	if a("s5_lecture"):
		return "E38b"
	if a("s5_originaux"):
		return "E38"
	if a("s5_r51_resolu"):
		return "E37"
	if a("s5_r51_isole"):
		return "E36b"
	if a("s5_essai"):
		return "E36"
	if a("s5_b51_imprime"):
		return "E35c"
	if a("s5_sync"):
		return "E35b" if a("s5_releve_avant") and a("s5_releve_apres") else "E35"
	if a("s5_reference"):
		var l = _pieces_vivantes().get("logements", ["", ""])
		if typeof(l) == TYPE_ARRAY and l.size() == 2 and str(l[0]) != "" and str(l[1]) != "":
			return "E34b"
		return "E34"
	return "E33b" if a("s5_transfert") else "E33"


## Aides de la sortie de service (v47), énigmes E41 à E48. Les variantes « b » servent quand une
## étape est à moitié faite. Jamais de code arbitraire ; la conclusion n'est donnée qu'au
## troisième niveau.
const AIDES_SORTIE := {
	"E41": ["Une sortie, ça se demande.", "Le terminal du poste de sécurité.", "Appuie sur SORTIE au terminal du poste, puis prends le ticket T61 dans le bac."],
	"E41b": ["Le ticket a une destination.", "Le hall de réintégration, au bout de la galerie.", "Présente le ticket T61 au lecteur, à droite de la porte du hall."],
	"E42": ["Ce monde est un peu trop parfait.", "Une photographie à l'orientation, un panneau d'entretien près du vitrage du hall.", "RELEVER PHOTO au bureau de l'orientation ; OBSERVER puis RELEVER BOUCLE au panneau du hall."],
	"E43": ["Tu as deux observations.", "Le comparateur du poste propose trois conclusions.", "Au comparateur, choisis « simulation enregistrée », puis prends la carte C61 dans le bac."],
	"E43b": ["La carte ouvre une porte.", "Le contrôle, au nord de la galerie.", "Présente la carte C61 au lecteur, à droite de la porte CONTRÔLE."],
	"E44": ["Les plans ne disent pas la même chose selon la phase.", "Le pupitre du contrôle : relève dans chaque phase.", "Appuie sur RELEVER en AVANT et en APRÈS, attends chaque fois la phase stable."],
	"E44b": ["Tu as les deux relevés.", "La phase AVANT montre une autre sortie.", "En AVANT stable, mets le SÉLECTEUR sur COUR, puis VALIDER."],
	"E45": ["Le Veilleur garde l'atelier.", "Le refuge vert de l'atelier a un pupitre.", "Depuis le sol vert : STATION, VALIDER, attends « Arrivé à quai », puis CONFIRMER ; ou ISOLER puis CONFIRMER."],
	"E46": ["Quelqu'un attend de l'autre côté.", "L'interphone de la liaison.", "Appuie sur APPELER à l'interphone de la liaison."],
	"E46b": ["T-06 attend ta décision.", "Le panneau au mur de la liaison.", "Touche l'une des deux priorités, lis sa conséquence, puis CONFIRMER."],
	"E47": ["La vraie issue est derrière l'atelier.", "Le lecteur du sas de la cour, dans l'atelier.", "Prends L61 sur le bureau de la liaison et présente-la au lecteur, à droite de la porte COUR — SERVICE."],
	"E48": ["La porte de la cour est ouverte.", "Le sas est devant toi.", "Entre entièrement dans le sas de la cour."],
}


## Aides de la cour (dossier, 02 : trois niveaux par étape E49 à E56). E51b / E52b : la cartouche
## est encore dans son bac (dossier : la demander plutôt que recommencer l'énigme).
const AIDES_COUR := {
	"E49": ["Regarde le sas.", "Le pupitre près de la porte.", "Appuie sur OUVRIR, puis traverse quand la porte est dégagée."],
	"E50": ["Cherche un plan.", "Un panneau sur le parvis.", "Lis le plan N72 ; nord ou sud, au choix."],
	"E51": ["Une pièce optique manque.", "Fouille la serre et regarde le kiosque.", "M71 dans FEUILLE, T-06, TRANSMETTRE, prends A71."],
	"E51b": ["Le signal est parti.", "La cartouche ONDE est sortie au kiosque.", "Prends A71 dans le bac du kiosque, puis va au coffret du parvis."],
	"E52": ["Une référence manque.", "La maintenance, puis le relais.", "M72 dans SPIRALE, L-04, COPIER, prends A72."],
	"E52b": ["La copie est enregistrée.", "La cartouche ANNEAU est sortie au relais.", "Prends A72 dans le bac du relais, puis va au coffret du parvis."],
	"E53": ["Le coffret demande deux circuits.", "Retourne au parvis.", "A71 dans ONDE, A72 dans ANNEAU, puis MARCHE."],
	"E54": ["Le sol vert est sûr.", "Chaque gardien a sa commande.", "FEUILLE puis CALMER pour D-71 ; STATION, VALIDER puis CONFIRMER, ou ISOLER puis CONFIRMER pour G-71. L'outil est facultatif."],
	"E55": ["Le pupitre de l'approche.", "ACCÈS PAVILLON.", "Récupère B71, puis présente-la au lecteur."],
	"E56": ["L'autorisation ne suffit pas.", "Attends que la porte soit dégagée.", "Traverse complètement le sas."],
}
## Étapes de la cour exigées pour que sa fin compte (dossier, 03). O71, preuves, bêtises et ordre
## des branches ne comptent pas.
const CHAINE_FIN_COUR := ["chapitre_8", "s7_sortie", "s7_arrivee", "s7_plan", "s7_m71", "s7_signal", "s7_m72", "s7_copie",
	"s7_a71", "s7_a72", "s7_courant", "s7_d71_vu", "s7_g71_vu", "s7_d71_resolu", "s7_g71_resolu", "s7_b71_imprime", "s7_b71_valide"]
## Ordre de la cour (dossier, 03, chaîne de normalisation topologique) : une étape sans ses
## prérequis est retirée avec ce qui en dépend.
const ORDRE_COUR := [["s7_arrivee", ["s7_sortie"]], ["s7_plan", ["s7_arrivee"]],
	["s7_signal", ["s7_plan", "s7_m71"]], ["s7_copie", ["s7_plan", "s7_m72"]],
	["s7_a71", ["s7_signal"]], ["s7_a72", ["s7_copie"]], ["s7_courant", ["s7_a71", "s7_a72"]],
	["s7_d71_vu", ["s7_courant"]], ["s7_g71_vu", ["s7_courant"]],
	["s7_d71_resolu", ["s7_d71_vu"]], ["s7_g71_resolu", ["s7_g71_vu"]],
	["s7_b71_imprime", ["s7_courant", "s7_d71_resolu", "s7_g71_resolu"]], ["s7_b71", ["s7_b71_imprime"]],
	["s7_b71_valide", ["s7_b71_imprime"]], ["chapitre_8", ["s7_b71_valide"]]]


## Étape de la cour à aider : ce qui reste réellement à faire (v53 : la branche commencée, puis la
## cartouche encore dans son bac plutôt que l'énigme déjà résolue).
func _etape_cour() -> String:
	if a("chapitre_8"):
		return ""
	if a("s7_b71_valide"):
		return "E56"
	if a("s7_d71_resolu") and a("s7_g71_resolu"):
		return "E55"
	if a("s7_courant"):
		return "E54"
	if a("s7_a71") and a("s7_a72"):
		return "E53"
	if a("s7_plan"):
		# La branche commencée d'abord (objet déjà pris), puis la cartouche restée dans son bac.
		if a("s7_signal") and not a("s7_a71"):
			return "E51b"
		if a("s7_copie") and not a("s7_a72"):
			return "E52b"
		if not a("s7_signal") and not (a("s7_m72") and not a("s7_m71") and not a("s7_copie")):
			return "E51"
		if not a("s7_copie"):
			return "E52"
		if not a("s7_signal"):
			return "E51"
		return "E53"
	if a("s7_sortie"):
		return "E50"
	return "E49"


## Étape de la sortie de service à aider : ce qui reste réellement à faire.
func _etape_sortie() -> String:
	if a("chapitre_7"):
		return ""
	if a("s6_l61_valide"):
		return "E48"
	if a("s6_choix"):
		return "E47"
	if a("s6_contact"):
		return "E46b"
	if a("s6_g61_resolu"):
		return "E46"
	if a("s6_derivation"):
		return "E45"
	if a("s6_controle"):
		return "E44b" if a("s6_avant") and a("s6_apres") else "E44"
	if a("s6_contradiction"):
		return "E43b"
	if a("s6_hall"):
		return "E43" if a("s6_photo") and a("s6_boucle") else "E42"
	return "E41b" if a("s6_transfert") else "E41"
## Étapes de la sortie de service exigées pour que sa fin compte (dossier, 03 : chaîne complète).
## O61, les preuves et les bêtises ne comptent pas.
const CHAINE_FIN_SORTIE := ["chapitre_7", "s6_transfert", "s6_hall", "s6_photo", "s6_boucle", "s6_contradiction",
	"s6_controle", "s6_avant", "s6_apres", "s6_derivation", "s6_g61_vu", "s6_g61_resolu", "s6_contact", "s6_choix",
	"s6_l61_valide"]
## Ordre de la sortie de service (dossier, 03) : chaque étape demande les précédentes ; une étape
## sans ses prérequis est retirée avec tout ce qui en dépend (ordre du début vers la fin).
const ORDRE_SORTIE := [["s6_hall", ["s6_transfert"]], ["s6_photo", ["s6_hall"]], ["s6_boucle", ["s6_hall"]],
	["s6_contradiction", ["s6_photo", "s6_boucle"]], ["s6_controle", ["s6_contradiction"]],
	["s6_avant", ["s6_controle"]], ["s6_apres", ["s6_controle"]], ["s6_derivation", ["s6_avant", "s6_apres"]],
	["s6_g61_vu", ["s6_derivation"]], ["s6_g61_resolu", ["s6_g61_vu"]], ["s6_contact", ["s6_g61_resolu"]],
	["s6_choix", ["s6_contact"]], ["s6_l61_valide", ["s6_choix"]], ["chapitre_7", ["s6_l61_valide"]]]
## Un objet de la sortie de service ne peut pas avoir été pris avant d'exister.
const PRISES_SORTIE := [["s6_t61", "s6_transfert"], ["s6_c61", "s6_contradiction"], ["s6_l61", "s6_choix"]]


## Étapes du laboratoire exigées pour que sa fin compte (migration vers le chapitre 6).
const CHAINE_FIN_LABO := ["chapitre_6", "s5_transfert", "s5_reference", "s5_sync", "s5_releve_avant", "s5_releve_apres",
	"s5_b51_imprime", "s5_essai", "s5_r51_isole", "s5_r51_resolu", "s5_originaux", "s5_lecture", "s5_noyau",
	"s5_p51_s1", "s5_p51_s2", "s5_l51_valide"]
## Ordre du laboratoire (v40) : chaque étape demande les précédentes (normalisation des
## sauvegardes incohérentes, du début vers la fin).
const ORDRE_LABO := [["s5_reference", ["s5_transfert"]], ["s5_sync", ["s5_reference"]],
	["s5_releve_avant", ["s5_sync"]], ["s5_releve_apres", ["s5_sync"]],
	["s5_b51_imprime", ["s5_releve_avant", "s5_releve_apres"]], ["s5_essai", ["s5_b51_imprime"]],
	["s5_r51_vu", ["s5_essai"]], ["s5_r51_isole", ["s5_r51_vu"]], ["s5_r51_resolu", ["s5_r51_isole"]],
	["s5_originaux", ["s5_r51_resolu"]], ["s5_lecture", ["s5_originaux"]], ["s5_noyau", ["s5_lecture"]],
	["s5_p51_vu", ["s5_noyau"]], ["s5_p51_s1", ["s5_p51_vu"]], ["s5_p51_s2", ["s5_p51_s1"]],
	["s5_l51_valide", ["s5_p51_s2"]], ["chapitre_6", ["s5_l51_valide"]]]
## Un objet ne peut pas avoir été pris avant d'exister.
const PRISES_LABO := [["s5_t51", "s5_transfert"], ["s5_m52", "s5_reference"], ["s5_b51", "s5_b51_imprime"],
	["s5_d51", "s5_r51_resolu"], ["s5_b52", "s5_lecture"], ["s5_l51", "s5_p51_s2"]]


## Aides du sous-sol (v32), énigmes E25 à E32. E26 (l'entraînement) est facultative : l'aide
## n'y renvoie jamais. Les variantes « b » servent quand une étape est à moitié faite.
const AIDES_SOUS_SOL := {
	"E25": ["Quelqu'un a laissé un accès de service.", "Fouille le tiroir de l'entrée.", "Prends la clé K41 et utilise-la sur la serrure de la maintenance."],
	"E25b": ["Tu as la clé.", "La porte de la maintenance a une serrure, côté couloir.", "Présente la clé K41 à la serrure, à droite de la porte de la maintenance."],
	"E26": ["Tu peux apprendre à te défendre ici.", "Regarde le banc et le mannequin.", "Prends le bâton et touche le mannequin, ou appuie sur PASSER L'ENTRAÎNEMENT."],
	"E27": ["Le pupitre attend deux pièces.", "Maintenance et réserve.", "Place le module losange et le module cercle dans les logements de la salle des pompes, puis MARCHE."],
	"E27b": ["Les deux modules sont en place.", "Le pupitre de la salle des pompes a un bouton.", "Appuie sur MARCHE, au mur de la salle des pompes."],
	"E28": ["Le courant n'est pas une autorisation.", "Lis la plaque de la chaufferie.", "Mets les roues sur LOSANGE, CERCLE, TRIANGLE, puis VALIDER."],
	"E29": ["Tu n'es pas obligé d'affronter la créature.", "Le refuge est indiqué dans le confinement.", "Dans le refuge, appuie sur ÉCRAN puis sur CALMER."],
	"E30": ["Le journal mentionne un transfert.", "Boîtier du confinement, après la rencontre.", "Ouvre le boîtier de contrôle et prends l'autorisation A41."],
	"E31": ["Le Gardien peut être contourné.", "Cherche la commande dans le renfoncement protégé.", "Au pupitre du renfoncement, appuie sur HEXAGONE puis sur ÉTOILE."],
	"E32": ["Le laboratoire attend son autorisation.", "Lecteur du sas au bout du couloir.", "Présente l'autorisation A41 au lecteur, à gauche de la porte du sas."],
	"E32b": ["Le sas est ouvert.", "Le passage est devant toi.", "Franchis la porte du sas."],
}


## État vivant des éléments du décor (ou celui relu, sans décor).
func _pieces_vivantes() -> Dictionary:
	var p = source_pieces.call() if source_pieces.is_valid() else etats_pieces
	return p if typeof(p) == TYPE_DICTIONARY else {}


## Étape du sous-sol à aider. La réserve (M42) peut se faire avant la maintenance ; l'aide
## suit ce qui reste réellement à faire.
func _etape_sous_sol() -> String:
	if a("chapitre_5"):
		return ""
	if a("s4_sas"):
		return "E32b"
	if a("s4_g41_resolu"):
		return "E32"
	if a("s4_a41"):
		return "E31"
	if a("s4_d41_resolu"):
		return "E30"
	if a("s4_confinement"):
		return "E29"
	if a("s4_courant"):
		return "E28"
	var l = _pieces_vivantes().get("logements", ["", ""])
	if typeof(l) == TYPE_ARRAY and l.size() == 2 and str(l[0]) != "" and str(l[1]) != "":
		return "E27b"
	if not a("s4_maintenance"):
		return "E25b" if a("s4_cle") else "E25"
	return "E27"


## Aides des archives interdites (v27), énigmes E17 à E24. Les variantes « b » servent quand une
## étape est à moitié faite : on ne demande jamais de refaire ce qui est déjà fait.
const AIDES_ARCHIVES := {
	"E17": ["La recherche vient de finir.", "Suis le bruit de l'imprimante, à la réception.", "Prends le ticket dans le bac de l'imprimante."],
	"E18": ["Il faut localiser les dossiers.", "Regarde le terminal du catalogue, à la réception.", "Glisse le ticket dans le lecteur du catalogue, puis appuie sur RECHERCHER."],
	"E19": ["Les casiers sont identifiés.", "Casiers R2, S4 et T1, dans la salle des dossiers.", "Récupère les dossiers encore manquants."],
	"E20": ["Un nom ne suffit pas.", "La table de comparaison a trois supports.", "Pose les trois dossiers sur les supports, puis appuie sur COMPARER."],
	"E20b": ["La comparaison est faite.", "Regarde ce qui est sorti sur la table.", "Prends le rapport de comparaison sur la table de la salle des dossiers."],
	"E21": ["Une copie de contrôle existe.", "Cherche dans le tiroir du meuble de la salle audio.", "Mets la cassette dans le lecteur de bandes, puis appuie sur LECTURE."],
	"E22": ["Il manque l'état de référence.", "L'appareil de la salle de consultation a deux logements.", "Insère le rapport et la bande (éjecte-la du lecteur de la salle audio), puis appuie sur CONSULTER."],
	"E22b": ["L'appareil a retrouvé la référence.", "Le sélecteur change l'état de la salle. Lis la plaque du registre dans chaque état.", "Mets le sélecteur sur AVANT, puis appuie sur RELEVER, à droite du lutrin."],
	"E22c": ["La trace est éditée.", "Regarde dans le bac, à droite du lutrin.", "Prends la trace de consultation dans le bac de la salle de consultation."],
	"E23": ["La trace autorise une vérification.", "L'armoire de l'administration a un boîtier sur le mur.", "Glisse la trace dans le lecteur du boîtier, tape 2406, puis OK."],
	"E23b": ["L'armoire est ouverte.", "Regarde sur sa tablette.", "Prends le badge SERVICE / NIVEAU -1 dans l'armoire de l'administration."],
	"E24": ["Le niveau inférieur est accessible.", "La porte « SERVICE — NIVEAU -1 » est au fond du couloir, au sud.", "Présente le badge au lecteur, à côté de la porte."],
	"E24b": ["La porte est ouverte.", "Le passage est devant toi.", "Franchis le seuil du vestibule."],
}
const DOSSIERS_ARCHIVES := [["a3_d31", "casier R2 (dossier R-17)"], ["a3_d32", "casier S4 (dossier S-17)"], ["a3_d33", "casier T1 (dossier T-17)"]]


## Étape des archives à aider. Deux pistes se mènent dans l'ordre que l'on veut : les dossiers
## (ticket, catalogue, casiers, table) et la bande (cassette, lecteur). L'aide suit celle qui est
## commencée ; les deux sont exigées au moment de la consultation.
func _etape_archives() -> String:
	if a("chapitre_4"):
		return ""
	if a("a3_porte"):
		return "E24b"
	if a("a3_badge"):
		return "E24"
	if a("a3_armoire"):
		return "E23b"
	if a("a3_trace"):
		return "E23" if a("a3_trace_prise") else "E22c"
	if a("a3_consultation"):
		return "E22b"
	var dossiers := "E17"
	if a("a3_comparaison"):
		dossiers = "" if a("a3_rapport") else "E20b"
	elif a("a3_catalogue"):
		dossiers = "E20" if a("a3_d31") and a("a3_d32") and a("a3_d33") else "E19"
	elif a("a3_ticket"):
		dossiers = "E18"
	var bande := "" if a("a3_bande_lue") else "E21"
	if dossiers == "":
		return bande if bande != "" else "E22"
	if bande != "" and a("a3_cassette") and not a("a3_ticket"):
		return bande
	return dossiers


## Texte d'une aide. La troisième aide des casiers nomme seulement les dossiers qui manquent.
func texte_aide(e: String, n: int) -> String:
	if chapitre == 3 and e == "E19" and n == 2:
		var manque := []
		for d in DOSSIERS_ARCHIVES:
			if not a(d[0]):
				manque.append(d[1])
		if not manque.is_empty():
			return "Ouvre et vide : %s." % ", ".join(PackedStringArray(manque))
	return aides_table()[e][n]


## Étape de l'aile à aider. Deux pistes se mènent dans l'ordre que l'on veut : le badge de service
## (clé, casier) et le courant (fiche, boîte, local technique, tableau). L'aide suit celle qui est
## commencée ; le badge de service n'est exigé qu'au moment d'ouvrir la grille.
func _etape_aile() -> String:
	if a("chapitre_3"):
		return ""
	if a("grille_ouverte"):
		return "E16"
	# Piste du badge de service : ce qu'il reste à faire, d'après ce qui est réellement ouvert
	# et pris (un casier déjà ouvert n'est pas à rouvrir, il reste à y prendre le badge).
	var service := "E09"
	if a("b21"):
		service = ""
	elif a("casier_ouvert"):
		service = "E10b"
	elif a("k21"):
		service = "E10"
	if not a("courant"):
		# Piste du courant : boîte, badge de maintenance, local, tableau.
		var courant_etape := "E11"
		if a("local_ouvert"):
			courant_etape = "E13"
		elif a("b22"):
			courant_etape = "E12"
		elif a("boite_ouverte"):
			courant_etape = "E11b"
		var commencee := a("fiche_lue") or a("boite_ouverte") or a("b22") or a("local_ouvert") or a("module_1") or a("module_2") or a("module_3")
		if commencee or service == "":
			return courant_etape
		return service
	if not a("liaison"):
		return "E14"
	if service != "":
		return service
	return "E15"


func etape_courante() -> String:
	if chapitre == 10:
		return PartiePerimetre.etape()
	if chapitre == 9:
		return PartieControle.etape()
	if chapitre == 8:
		return PartiePavillon.etape()
	if chapitre == 7:
		return _etape_cour()
	if chapitre == 6:
		return _etape_sortie()
	if chapitre == 5:
		return _etape_labo()
	if chapitre == 4:
		return _etape_sous_sol()
	if chapitre == 3:
		return _etape_archives()
	if chapitre == 2:
		return _etape_aile()
	if a("porte_deverrouillee"):
		return ""
	# Si le joueur avance déjà par la voie directe (tableau, outil, panneau),
	# l'aide suit cette voie au lieu de le renvoyer vers la clé et la lampe.
	var voie_directe := a("tableau_retire") or a("fusible") or a("outil") or a("panneau_ouvert") or a("vis_retirees")
	if not voie_directe:
		if not a("tiroir_ouvert"):
			return "E02" if a("cle") else "E01"
		if not a("uv_alimentee"):
			return "E03"
		if not a("miroir_lu"):
			return "E04"
	if not a("fusible"):
		return "E05"
	if not a("digicode_alimente"):
		return "E06"
	if not a("note_assemblee"):
		return "E07"
	return "E08"


func aide_disponible() -> bool:
	if reglages["aides_immediates"]:
		return true
	return _temps - dernier_progres >= DELAI_AIDE


func secondes_avant_aide() -> int:
	return int(max(0.0, DELAI_AIDE - (_temps - dernier_progres)))


func demander_aide() -> String:
	var e := etape_courante()
	if e == "":
		return "Plus rien à résoudre ici."
	# niveau_aide = nombre d'aides déjà vues (0 à 3) ; la 3e reste lisible ensuite.
	var vues: int = clampi(int(niveau_aide.get(e, 0)), 0, 3)
	var n: int = mini(vues, 2)
	var texte: String = texte_aide(e, n)
	niveau_aide[e] = maxi(vues, n + 1)
	carnet_change.emit()
	demander_sauvegarde()
	return texte


func aides_vues() -> Array:
	var e := etape_courante()
	if e == "":
		return []
	var r := []
	for i in range(clampi(int(niveau_aide.get(e, 0)), 0, 3)):
		r.append(texte_aide(e, i))
	return r


# --- Réglages -------------------------------------------------------------

## Intensité des vibrations choisie (v35) : 0 coupées, 1 normales.
func facteur_vibrations() -> float:
	return clampf(float(reglages.get("vibrations", 1.0)), 0.0, 1.0)


func regler(cle: String, valeur) -> void:
	reglages[cle] = reglage_sur(cle, valeur)
	sauver_reglages()
	reglages_changes.emit()


## Valeur sûre pour un réglage (v20) : du bon type, un nombre fini ramené dans ses bornes,
## un choix connu. Sinon la valeur de départ du jeu.
func reglage_sur(cle: String, valeur):
	if not _defauts.has(cle):
		return valeur
	var defaut = _defauts[cle]
	match typeof(defaut):
		TYPE_BOOL:
			return valeur if typeof(valeur) == TYPE_BOOL else defaut
		TYPE_FLOAT:
			if not _nombre_fini(valeur):
				return defaut
			var f := float(valeur)
			if BORNES.has(cle):
				f = clampf(f, float(BORNES[cle][0]), float(BORNES[cle][1]))
			return f
		TYPE_STRING:
			if typeof(valeur) != TYPE_STRING or (CHOIX.has(cle) and not (CHOIX[cle] as Array).has(valeur)):
				return defaut
			return valeur
	return valeur if typeof(valeur) == typeof(defaut) else defaut


## Remet la qualité de l'image à ses valeurs de départ (v63, une seule sauvegarde).
func qualite_par_defaut() -> void:
	for k in ["qualite", "qualite_msaa", "qualite_effets", "qualite_ombres", "qualite_echelle"]:
		reglages[k] = _defauts[k]
	sauver_reglages()
	reglages_changes.emit()


## Remet tous les réglages des mains à leur valeur de départ (une seule sauvegarde).
func mains_par_defaut() -> void:
	for k in MAINS_DEFAUT:
		reglages[k] = MAINS_DEFAUT[k]
	sauver_reglages()
	reglages_changes.emit()


## Code court des réglages des mains, à lire dans le casque et à envoyer :
## MAINS a(avant cm) h(haut cm) e(écart cm) i(inclinaison °) r(rotation °) t(taille %)
## d(doigts au repos °) s(doigts serrés °) p(distance de prise cm) v(dévissage inversé 0/1)
func code_mains() -> String:
	var r := reglages
	return "MAINS a%s h%s e%s i%s r%s t%s d%s s%s p%s v%d" % [
		_nombre(r["main_avant"]), _nombre(r["main_haut"]), _nombre(r["main_ecart"]),
		_nombre(r["main_inclinaison"]), _nombre(r["main_rotation"]), _nombre(r["main_taille"]),
		_nombre(r["doigts_repos"]), _nombre(r["doigts_serres"]), _nombre(r["distance_prise"]),
		1 if r["devissage_inverse"] else 0]


static func _nombre(v) -> String:
	var f := snappedf(float(v), 0.1)
	if is_equal_approx(f, roundf(f)):
		return str(int(roundf(f)))
	return str(f)


func sauver_reglages() -> void:
	var cf := ConfigFile.new()
	for k in reglages:
		cf.set_value("reglages", k, reglages[k])
	cf.save(CHEMIN_REGLAGES)


func charger_reglages() -> void:
	var cf := ConfigFile.new()
	if cf.load(CHEMIN_REGLAGES) != OK:
		return
	for k in reglages:
		if cf.has_section_key("reglages", k):
			reglages[k] = reglage_sur(k, cf.get_value("reglages", k))


## « --essai-chapitre=N » : jouer directement le chapitre N, dans une partie d'essai à part (v42).
## Rend N (borné de 1 au dernier chapitre), ou 0 sans cet argument.
static func chapitre_essai(args: PackedStringArray) -> int:
	for a in args:
		if a.begins_with("--essai-chapitre="):
			return clampi(int(a.substr(17)), 1, CHAPITRES)
	return 0


## « --visite-pavillon » (v71) : la visite d'essai du pavillon, hors de la partie. Le chapitre 8 de la
## campagne s'essaie comme les autres, avec « --essai-chapitre=8 ».
static func visite_demandee(args: PackedStringArray) -> bool:
	return chapitre_visite(args) > 0


## Le chapitre à visiter demandé au lancement, ou 0. « --visite-controle » (v72) : le centre de contrôle ;
## « --visite-perimetre » (v77) : au-delà du périmètre, chapitre 10, qui n'est pas encore dans la campagne.
static func chapitre_visite(args: PackedStringArray) -> int:
	if args.has("--visite-perimetre"):
		return 10
	if args.has("--visite-controle"):
		return 9
	return 8 if args.has("--visite-pavillon") else 0


## Commence la visite du chapitre n : la partie en cours est d'abord écrite, puis refermée. Pendant la
## visite, aucune partie n'est ouverte, donc rien ne peut être sauvegardé. Rend faux (et ne change
## rien) si l'écriture échoue.
func commencer_visite(n := 8) -> bool:
	if sauvegarder_pour_quitter() == "echec":
		return false
	detacher_decor()
	fermer_session()
	visite = true
	visite_chapitre = n
	return true


## Fin de la visite : l'accueil relira la partie dans son fichier, comme au lancement du jeu.
func finir_visite() -> void:
	visite = false
	detacher_decor()
	fermer_session()


## Prépare la partie d'essai du chapitre n (v42) : si elle est déjà sur ce chapitre, elle continue ;
## sinon elle repart de zéro, chapitres 1 à n ouverts, au début du chapitre n. Rend vrai si une
## nouvelle partie d'essai a été écrite.
func preparer_essai(n: int) -> bool:
	n = clampi(n, 1, CHAPITRES)
	var ex := examiner_sauvegarde()
	if (ex["statut"] == "ok" or ex["statut"] == "precedente") and chapitre_de(ex["donnees"]) == n:
		return false
	nouvelle_partie()
	if n == 1:
		return sauvegarder()
	chapitre_ouvert = n
	return changer_chapitre(n)


## Vrai pour les tests (--test) et les captures (--captures=dossier) :
## ils utilisent des fichiers à part pour ne pas toucher la partie du joueur.
static func mode_essai(args: PackedStringArray) -> bool:
	for a in args:
		if a == "--test" or a.begins_with("--captures=") or a.begins_with("--parcours"):
			return true
	return false


# --- Sauvegarde -----------------------------------------------------------

## L'état du chapitre en cours, au format de la sauvegarde.
func bloc_courant() -> Dictionary:
	# Décor pas encore construit (on vient de changer de chapitre) : les places relues sont gardées.
	var objets_sauves: Dictionary = etats_objets if objets.is_empty() else {}
	for id in objets:
		var o = objets[id]
		# Pavillon et centre de contrôle : les pièces sont décrites par leurs cases (room_state) (v71, v76).
		if not is_instance_valid(o) or not o.essentiel or chapitre >= 8:
			continue
		objets_sauves[id] = o.etat_sauvegarde()
	var donnees := {
		"schema_version": SCHEMA,
		"flags": drapeaux,
		"essential_object_locations": objets_sauves,
		"optional_evidence": preuves,
		"notes": notes,
		"intro_finished": intro_terminee,
		"checkpoint": point_controle,
		"aides": niveau_aide,
		"room_state": source_pieces.call() if source_pieces.is_valid() else etats_pieces,
		"betises": betises,
	}
	if duree_jeu >= 0.0:
		donnees["duree"] = snappedf(duree_jeu, 0.1)
	if not bilan_fige.is_empty():
		donnees["bilan"] = bilan_fige
	if OUTILS_CEINTURE.has(chapitre) and not equipement.is_empty():
		donnees["equipement"] = equipement.duplicate()
	return donnees


## Le plus petit état valide d'un chapitre (chapitre jamais commencé).
static func bloc_neuf() -> Dictionary:
	return {"schema_version": SCHEMA, "flags": {}}


## Le fichier complet : la chambre 17 reste à la racine, comme avant la version 21 (les anciennes
## sauvegardes se lisent sans changement) ; la campagne et l'aile sont rangées sous « campagne ».
func contenu_fichier() -> Dictionary:
	var parts := _parts()
	parts[chapitre] = bloc_courant()
	return _fichier(chapitre, chapitre_ouvert, parts)


## Copie des blocs des chapitres qui ne sont pas en cours : {numéro: bloc}.
func _parts() -> Dictionary:
	var parts := {}
	for k in range(1, CHAPITRES + 1):
		parts[k] = (blocs.get(k, {}) as Dictionary).duplicate(true)
	return parts


## Assemble un fichier de sauvegarde à partir des blocs des chapitres ({numéro: bloc}).
func _fichier(ch: int, ouvert: int, parts: Dictionary) -> Dictionary:
	var racine: Dictionary = parts.get(1, {})
	if ch != 1 and not bloc_valide(racine, 1):
		racine = bloc_neuf()
	var campagne := {"chapitre": ch, "ouvert": ouvert}
	var autres := false
	for k in CLES_BLOC:
		var b: Dictionary = parts.get(k, {})
		if not b.is_empty():
			campagne[CLES_BLOC[k]] = b
			autres = true
	if not instantane_acte2.is_empty():
		campagne["acte2"] = instantane_acte2.duplicate()
		autres = true
	if ch != 1 or ouvert > 1 or autres:
		racine["campagne"] = campagne
	return racine


## L'état d'un chapitre qui commence, tel qu'il est écrit dans le fichier.
static func bloc_depart(ch: int) -> Dictionary:
	return {
		"schema_version": SCHEMA,
		"flags": {},
		"essential_object_locations": {},
		"optional_evidence": [],
		"notes": [],
		"intro_finished": false,
		"checkpoint": DEPARTS[ch],
		"aides": {},
		"room_state": {},
		"betises": [],
		"duree": 0.0,
	}


# --- Candidats (v25) ------------------------------------------------------------------------
# Nouvelle partie, recommencer, changer de chapitre : le fichier à écrire est d'abord préparé
# à part, sans rien changer à la partie en cours. Il n'est appliqué que si l'écriture a réussi.
# En cas d'échec, la partie, le décor, le chrono et les deux fichiers restent tels quels.

## Tout recommencer : la chambre 17 à zéro, plus rien de l'aile.
func candidat_nouvelle_partie() -> Dictionary:
	var f := _fichier(1, 1, {1: bloc_depart(1)})
	# v52 : une nouvelle partie totale efface aussi la priorité d'origine de l'acte II.
	if f.has("campagne"):
		(f["campagne"] as Dictionary).erase("acte2")
		if (f["campagne"] as Dictionary).size() == 2:
			f.erase("campagne")
	return f


## Recommencer seulement le chapitre en cours ; l'autre chapitre et la campagne sont gardés.
func candidat_recommencer() -> Dictionary:
	var parts := _parts()
	parts[chapitre] = bloc_depart(chapitre)
	return _fichier(chapitre, chapitre_ouvert, parts)


## Passer au chapitre n : le chapitre quitté est gardé tel qu'il est, l'autre est repris
## (ou commencé). Vide si le changement n'est pas permis.
func candidat_chapitre(n: int) -> Dictionary:
	if n == chapitre or n < 1 or n > chapitre_ouvert:
		return {}
	var parts := _parts()
	parts[chapitre] = bloc_courant().duplicate(true)
	if (parts[n] as Dictionary).is_empty():
		parts[n] = bloc_depart(n)
	var f := _fichier(n, chapitre_ouvert, parts)
	# v52 : première entrée dans l'acte II (la cour) : l'instantané de la priorité est écrit avec
	# la partie qui commence (une seule écriture, rien ne change si elle échoue). Déjà pris : gardé.
	if n == 7 and instantane_acte2.is_empty():
		f["campagne"]["acte2"] = instantane_depuis(parts[6])
	return f


## Écrit le candidat ; s'il est bien écrit, il devient la partie en cours. Sinon rien ne change.
## garder_decor : vrai seulement quand le décor construit est neuf et sert à cette partie
## (nouvelle partie depuis l'accueil) ; sinon le décor va être reconstruit.
func engager(candidat: Dictionary, garder_decor := false) -> bool:
	if candidat.is_empty() or not ecrire_fichier(candidat):
		return false
	appliquer_candidat(candidat, garder_decor)
	return true


## Le candidat devient la partie en cours, sans écriture.
func appliquer_candidat(candidat: Dictionary, garder_decor := false) -> void:
	if not garder_decor:
		detacher_decor()
	_sauvegarde_demandee = false
	appliquer_donnees(candidat.duplicate(true))


func sauvegarder() -> bool:
	if not session_ouverte:
		return false
	return ecrire_fichier(contenu_fichier())


## Écrit un fichier de sauvegarde complet (fichier temporaire, relecture, puis remplacement).
func ecrire_fichier(donnees: Dictionary) -> bool:
	var texte := JSON.stringify(donnees, "\t")
	var f := FileAccess.open(CHEMIN_TEMP, FileAccess.WRITE)
	if f == null:
		return _echec_sauvegarde("écriture impossible (%s)" % error_string(FileAccess.get_open_error()))
	f.store_string(texte)
	f.flush()
	var erreur_ecriture := f.get_error()
	f.close()
	# Le fichier neuf est relu et validé avant de toucher aux bonnes copies.
	var relu := _lire_fichier(CHEMIN_TEMP)
	if erreur_ecriture != OK or relu.is_empty() or relu.has("_erreur"):
		DirAccess.remove_absolute(_absolu(CHEMIN_TEMP))
		return _echec_sauvegarde("fichier écrit incomplet")
	# Remplacement en deux temps : l'ancienne sauvegarde devient la copie précédente.
	# Chaque étape est vérifiée : en cas d'échec, la dernière copie valide reste en place.
	if FileAccess.file_exists(CHEMIN_SAUVEGARDE):
		if _lire_fichier(CHEMIN_SAUVEGARDE).has("_erreur"):
			# Un fichier abîmé ne remplace jamais une bonne copie précédente :
			# il est mis de côté (jamais effacé).
			var abime := CHEMIN_SAUVEGARDE.replace(".json", "_abimee.json")
			if FileAccess.file_exists(abime):
				DirAccess.remove_absolute(_absolu(abime))
			if DirAccess.rename_absolute(_absolu(CHEMIN_SAUVEGARDE), _absolu(abime)) != OK:
				return _echec_sauvegarde("fichier abîmé impossible à mettre de côté")
		else:
			var prec := _absolu(CHEMIN_PRECEDENTE)
			if FileAccess.file_exists(CHEMIN_PRECEDENTE) or DirAccess.dir_exists_absolute(prec):
				if DirAccess.remove_absolute(prec) != OK:
					return _echec_sauvegarde("copie précédente impossible à remplacer")
			if DirAccess.rename_absolute(_absolu(CHEMIN_SAUVEGARDE), prec) != OK:
				return _echec_sauvegarde("copie précédente impossible à créer")
	if DirAccess.rename_absolute(_absolu(CHEMIN_TEMP), _absolu(CHEMIN_SAUVEGARDE)) != OK:
		# L'ancienne sauvegarde vient d'être rangée comme copie précédente : elle reprend sa
		# place si c'est possible (v25). Sinon la copie précédente reste valide et sera
		# proposée au prochain lancement.
		if not FileAccess.file_exists(CHEMIN_SAUVEGARDE) and FileAccess.file_exists(CHEMIN_PRECEDENTE):
			DirAccess.rename_absolute(_absolu(CHEMIN_PRECEDENTE), _absolu(CHEMIN_SAUVEGARDE))
		return _echec_sauvegarde("remplacement impossible")
	if derniere_erreur_sauvegarde != "":
		dire("Sauvegarde rétablie.", 3.0)
	derniere_erreur_sauvegarde = ""
	_essais = 0
	_prochain_essai = 0.0
	return true


func _absolu(chemin: String) -> String:
	return ProjectSettings.globalize_path(chemin)


func _echec_sauvegarde(raison: String) -> bool:
	push_warning("Sauvegarde impossible : " + raison)
	if derniere_erreur_sauvegarde == "":
		dire("Sauvegarde impossible pour le moment. La dernière sauvegarde valide est conservée.", 4.0)
	derniere_erreur_sauvegarde = raison
	return false


static func _nombre_fini(v) -> bool:
	return (typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT) and is_finite(float(v))


## Vérifie les types et les plages de toute la sauvegarde avant de l'utiliser.
static func donnees_valides(d) -> bool:
	if not bloc_valide(d, 1):
		return false
	return not d.has("campagne") or campagne_valide(d["campagne"])


## La partie « campagne » du fichier (v21) : chapitre en cours, chapitre ouvert, état de l'aile.
static func campagne_valide(c) -> bool:
	if typeof(c) != TYPE_DICTIONARY:
		return false
	for cle in ["chapitre", "ouvert"]:
		var v = c.get(cle, 1)
		if not _nombre_fini(v) or float(v) != floorf(float(v)) or int(v) < 1 or int(v) > CHAPITRES:
			return false
	# On ne peut pas être dans un chapitre qui n'est pas ouvert.
	if int(c.get("chapitre", 1)) > int(c.get("ouvert", 1)):
		return false
	for k in CLES_BLOC:
		if c.has(CLES_BLOC[k]) and not bloc_valide(c[CLES_BLOC[k]], k):
			return false
	if c.has("acte2") and not instantane_valide(c["acte2"]):
		return false
	return true


## Priorités d'origine possibles de l'acte II (v52) : « neutre » quand le chapitre 6 ne donne pas de
## choix fiable (ancienne partie, chapitre 6 rejoué sans fin, sources contradictoires).
const PRIORITES_ORIGINE := ["temoin", "copie", "neutre"]
const SOURCES_ORIGINE := ["chapitre6", "absent", "contradiction"]


## L'instantané de l'acte II relu (v51, v52 : « neutre » permis, sans méthode) : priorité et
## méthode du Veilleur connues ; « source » facultative.
static func instantane_valide(x) -> bool:
	if typeof(x) != TYPE_DICTIONARY:
		return false
	var pr = (x as Dictionary).get("priorite")
	var m = (x as Dictionary).get("methode_g61")
	if typeof(pr) != TYPE_STRING or not PRIORITES_ORIGINE.has(pr) or typeof(m) != TYPE_STRING:
		return false
	if (x as Dictionary).has("source") and (typeof(x["source"]) != TYPE_STRING or not SOURCES_ORIGINE.has(x["source"])):
		return false
	return (pr == "neutre" and m == "") or (pr != "neutre" and EnigmesSortie.METHODES_G61.has(m))


## Chapitre en cours d'après une sauvegarde déjà validée (1 pour les sauvegardes d'avant la v21).
static func chapitre_de(d: Dictionary) -> int:
	var c = d.get("campagne", {})
	if typeof(c) != TYPE_DICTIONARY:
		return 1
	return clampi(int(c.get("chapitre", 1)), 1, CHAPITRES)


## L'état d'un chapitre : la chambre 17 (ch 1, racine du fichier) ou l'aile abandonnée (ch 2).
static func bloc_valide(d, ch := 1) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	var version = d.get("schema_version", -1)
	if not _nombre_fini(version) or int(version) != SCHEMA:
		return false
	var flags = d.get("flags")
	if typeof(flags) != TYPE_DICTIONARY:
		return false
	for k in flags:
		if typeof(flags[k]) != TYPE_BOOL:
			return false
	var objs = d.get("essential_object_locations", {})
	if typeof(objs) != TYPE_DICTIONARY:
		return false
	for id in objs:
		var e = objs[id]
		if typeof(e) != TYPE_DICTIONARY:
			return false
		var p = e.get("pos", [])
		var r = e.get("rot", [])
		if typeof(p) != TYPE_ARRAY or p.size() != 3 or typeof(r) != TYPE_ARRAY or r.size() != 4:
			return false
		# v53 : la cour s'étend jusqu'à X 144 ; v76 : le centre de contrôle jusqu'à X 236 ;
		# v80 : la route du chapitre 10 jusqu'à X 328.
		var portee := 400.0 if ch >= 10 else 300.0 if ch == 9 else (200.0 if ch >= 7 else 100.0)
		for x in p:
			if not _nombre_fini(x) or abs(float(x)) > portee:
				return false
		var norme := 0.0
		for x in r:
			if not _nombre_fini(x):
				return false
			norme += float(x) * float(x)
		if norme < 0.5 or norme > 1.5:
			return false
		for cle in ["actif", "consomme", "deplace"]:
			if e.has(cle) and typeof(e[cle]) != TYPE_BOOL:
				return false
	var liste_notes = d.get("notes", [])
	if typeof(liste_notes) != TYPE_ARRAY:
		return false
	for n in liste_notes:
		if typeof(n) != TYPE_DICTIONARY:
			return false
		for cle in ["id", "titre", "texte"]:
			if typeof(n.get(cle)) != TYPE_STRING:
				return false
	var liste_preuves = d.get("optional_evidence", [])
	if typeof(liste_preuves) != TYPE_ARRAY:
		return false
	for x in liste_preuves:
		if typeof(x) != TYPE_STRING:
			return false
	if d.has("intro_finished") and typeof(d["intro_finished"]) != TYPE_BOOL:
		return false
	if d.has("checkpoint") and typeof(d["checkpoint"]) != TYPE_STRING:
		return false
	var aides = d.get("aides", {})
	if typeof(aides) != TYPE_DICTIONARY:
		return false
	for k in aides:
		if not _nombre_fini(aides[k]) or int(aides[k]) < 0 or int(aides[k]) > 3:
			return false
	# État des éléments du décor : chaque valeur est vérifiée (v20).
	var pieces = d.get("room_state", {})
	var pieces_ok := false
	match ch:
		1: pieces_ok = Chambre.pieces_valides(pieces)
		2: pieces_ok = Aile.pieces_valides(pieces)
		3: pieces_ok = Archives.pieces_valides(pieces)
		4: pieces_ok = SousSol.pieces_valides(pieces)
		5: pieces_ok = Laboratoire.pieces_valides(pieces)
		6: pieces_ok = SortieService.pieces_valides(pieces)
		7: pieces_ok = CourSilence.pieces_valides(pieces)
		8: pieces_ok = PartiePavillon.pieces_valides(pieces)
		9: pieces_ok = PartieControle.pieces_valides(pieces)
		10: pieces_ok = PartiePerimetre.pieces_valides(pieces)
	if not pieces_ok:
		return false
	# Ajouts de la version 19 : absents des sauvegardes plus anciennes.
	var liste_betises = d.get("betises", [])
	if typeof(liste_betises) != TYPE_ARRAY:
		return false
	for x in liste_betises:
		if typeof(x) != TYPE_STRING:
			return false
	if d.has("duree") and (not _nombre_fini(d["duree"]) or float(d["duree"]) < 0.0):
		return false
	# Ajout de la version 20 : le rapport de sortie figé (parties terminées).
	if d.has("bilan") and not bilan_valide(d["bilan"]):
		return false
	return true


## Le rapport de sortie sauvegardé : des nombres finis, dans des plages possibles.
static func bilan_valide(b) -> bool:
	if typeof(b) != TYPE_DICTIONARY:
		return false
	if not _nombre_fini(b.get("duree")) or float(b["duree"]) < -1.0:
		return false
	for cle in ["aides", "preuves", "betises"]:
		if not _nombre_fini(b.get(cle)) or float(b[cle]) < 0.0 or float(b[cle]) > 100.0:
			return false
	return true


## Remet le rapport relu dans sa forme exacte (nombres entiers, totaux du jeu).
static func bilan_propre(b: Dictionary, ch := 1) -> Dictionary:
	var r := {
		"duree": float(b["duree"]),
		"aides": int(b["aides"]),
		"preuves": mini(int(b["preuves"]), preuves_de(ch).size()),
		"preuves_total": preuves_de(ch).size(),
		"betises": mini(int(b["betises"]), betises_de(ch).size()),
		"betises_total": betises_de(ch).size(),
	}
	if ch == 4:
		r["rencontres"] = rencontres_propres(b.get("rencontres"))
	elif ch == 5:
		var m = b.get("rencontres", {})
		var propre := {}
		if typeof(m) == TYPE_DICTIONARY:
			for id in EnigmesLabo.METHODES_PAR:
				if m.has(id) and typeof(m[id]) == TYPE_STRING and EnigmesLabo.METHODES_PAR[id].has(m[id]):
					propre[id] = m[id]
		r["rencontres"] = propre
	elif ch == 6:
		var m6 = b.get("rencontres", {})
		r["rencontres"] = {}
		if typeof(m6) == TYPE_DICTIONARY and typeof(m6.get("g61")) == TYPE_STRING and EnigmesSortie.METHODES_G61.has(m6["g61"]):
			r["rencontres"] = {"g61": m6["g61"]}
		var p6 = b.get("priorite", "")
		r["priorite"] = p6 if typeof(p6) == TYPE_STRING and EnigmesSortie.CHOIX.has(p6) else ""
	elif ch == 7:
		var p7 = b.get("priorite", "")
		r["priorite"] = p7 if typeof(p7) == TYPE_STRING and PRIORITES_ORIGINE.has(p7) else "neutre"
		var m7 = b.get("rencontres", {})
		r["rencontres"] = {}
		if typeof(m7) == TYPE_DICTIONARY:
			for enc in EnigmesCour.METHODES:
				if EnigmesCour.methode_valide(enc, m7.get(enc)):
					r["rencontres"][enc] = m7[enc]
		var o7 = b.get("ordre", "")
		r["ordre"] = o7 if typeof(o7) == TYPE_STRING and ORDRES_COUR.has(o7) else ""
	elif ch == 8:
		r.merge(PartiePavillon.complement_propre(b))
	elif ch == 9:
		r.merge(PartieControle.complement_propre(b))
	elif ch == 10:
		r.merge(PartiePerimetre.complement_propre(b))
	return r


## Rencontres d'un rapport relu (v33). Une méthode inconnue ou non permise pour cette rencontre
## est écartée ; un rapport de la v32 (sans détail) avait forcément calmé D41 et contourné G41.
static func rencontres_propres(m) -> Dictionary:
	if m == null:
		return {"d41": "calmer", "g41": "contournement"}
	var r := {}
	if typeof(m) != TYPE_DICTIONARY:
		return r
	for id in EnigmesSousSol.METHODES_PAR:
		if m.has(id) and typeof(m[id]) == TYPE_STRING and EnigmesSousSol.METHODES_PAR[id].has(m[id]):
			r[id] = m[id]
	return r


func _lire_fichier(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		return {}
	var f := FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return {"_erreur": true}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		return {"_erreur": true}
	var d = json.data
	if not donnees_valides(d):
		return {"_erreur": true}
	return d


func sauvegarde_existe() -> bool:
	var d := _lire_fichier(CHEMIN_SAUVEGARDE)
	if not d.is_empty() and not d.has("_erreur"):
		return true
	# Une copie précédente abîmée ne compte pas comme une sauvegarde disponible.
	var b := _lire_fichier(CHEMIN_PRECEDENTE)
	return not b.is_empty() and not b.has("_erreur")


## Examine la sauvegarde sans rien appliquer.
## Renvoie {"statut": "ok" | "precedente" | "aucune" | "illisible", "donnees": {...}}
func examiner_sauvegarde() -> Dictionary:
	var d := _lire_fichier(CHEMIN_SAUVEGARDE)
	if not d.is_empty() and not d.has("_erreur"):
		return {"statut": "ok", "donnees": d}
	var b := _lire_fichier(CHEMIN_PRECEDENTE)
	var principale_existe := FileAccess.file_exists(CHEMIN_SAUVEGARDE)
	if not b.is_empty() and not b.has("_erreur"):
		return {"statut": "precedente", "donnees": b}
	if principale_existe or FileAccess.file_exists(CHEMIN_PRECEDENTE):
		return {"statut": "illisible", "donnees": {}}
	return {"statut": "aucune", "donnees": {}}


## Charge la sauvegarde. Renvoie "ok", "precedente", "aucune" ou "illisible".
func charger() -> String:
	erreur_chargement = ""
	var d := _lire_fichier(CHEMIN_SAUVEGARDE)
	var resultat := "ok"
	if d.is_empty() and not FileAccess.file_exists(CHEMIN_SAUVEGARDE):
		var b0 := _lire_fichier(CHEMIN_PRECEDENTE)
		if b0.is_empty() or b0.has("_erreur"):
			return "aucune"
		d = b0
		resultat = "precedente"
	elif d.has("_erreur"):
		var b := _lire_fichier(CHEMIN_PRECEDENTE)
		if b.is_empty() or b.has("_erreur"):
			erreur_chargement = "La sauvegarde est illisible et aucune copie précédente n'est valide."
			return "illisible"
		d = b
		resultat = "precedente"
	appliquer_donnees(d)
	return resultat


func appliquer_donnees(d: Dictionary) -> void:
	session_ouverte = true
	var campagne: Dictionary = d.get("campagne", {})
	var chambre17 := d.duplicate(true)
	chambre17.erase("campagne")
	var aile: Dictionary = campagne.get("aile", {})
	chapitre = chapitre_de(d)
	chapitre_ouvert = clampi(int(campagne.get("ouvert", 1)), chapitre, CHAPITRES)
	# Sauvegarde d'avant la version 46 : le laboratoire terminé (toute sa chaîne validée, méthodes
	# des rencontres reconnues) ouvre le chapitre 6. Un drapeau de fin isolé n'ouvre rien.
	if labo_termine(campagne.get("laboratoire", {})):
		chapitre_ouvert = maxi(chapitre_ouvert, 6)
	# Sauvegarde d'avant la version 52 : la sortie de service vraiment finie (chaîne E41–E48, méthode
	# et choix cohérents, règles de la v51) ouvre la cour. Un drapeau chapitre_7 isolé n'ouvre rien.
	if sortie_terminee(campagne.get("sortie_service", {})):
		chapitre_ouvert = maxi(chapitre_ouvert, 7)
	# Sauvegarde d'avant la version 71 : la cour vraiment finie (chaîne E49–E56, cartouches logées,
	# méthodes des gardiens connues) ouvre le pavillon. Un drapeau chapitre_8 isolé n'ouvre rien.
	if cour_terminee(campagne.get("cour", {})):
		chapitre_ouvert = maxi(chapitre_ouvert, 8)
	# Sauvegarde d'avant la version 76 : le pavillon vraiment fini (chaîne E57–E63) ouvre le centre de
	# contrôle. Un drapeau chapitre_9 isolé n'ouvre rien.
	if PartieControle.pavillon_termine(campagne.get("pavillon", {})):
		chapitre_ouvert = maxi(chapitre_ouvert, 9)
	# Sauvegarde d'avant la version 80 : même règle, le centre de contrôle vraiment fini (chaîne E65–E71)
	# ouvre le chapitre 10.
	if PartiePerimetre.controle_termine(campagne.get("controle", {})):
		chapitre_ouvert = maxi(chapitre_ouvert, 10)
	# Sauvegarde d'avant la version 39 : le sous-sol terminé (toute sa chaîne validée) ouvre le
	# chapitre 5. Sans ces traces (sous-sol rejoué depuis), rien n'est inventé.
	if sous_sol_termine((campagne.get("sous_sol", {}) as Dictionary).get("flags", {})):
		chapitre_ouvert = maxi(chapitre_ouvert, 5)
	# Sauvegarde d'avant la version 31 : les archives terminées (toute la chaîne des énigmes
	# validée) ouvrent le chapitre 4. Le chapitre en cours ne change pas.
	if archives_terminees((campagne.get("archives", {}) as Dictionary).get("flags", {})):
		chapitre_ouvert = maxi(chapitre_ouvert, 4)
	# Sauvegarde d'avant la version 26 : l'aile terminée ouvre le chapitre 3.
	var drapeaux_aile: Dictionary = aile.get("flags", {})
	if drapeaux_aile.get("chapitre_3", false) and drapeaux_aile.get("grille_ouverte", false) and drapeaux_aile.get("courant", false) and drapeaux_aile.get("liaison", false):
		chapitre_ouvert = maxi(chapitre_ouvert, 3)
	# Sauvegarde d'avant la version 21 : la chambre terminée ouvre le chapitre 2.
	var drapeaux17: Dictionary = chambre17.get("flags", {})
	if drapeaux17.get("chapitre_2", false) and drapeaux17.get("porte_ouverte", false) and drapeaux17.get("porte_deverrouillee", false):
		chapitre_ouvert = maxi(chapitre_ouvert, 2)
	instantane_acte2 = {}
	if instantane_valide(campagne.get("acte2")):
		instantane_acte2 = (campagne["acte2"] as Dictionary).duplicate()
	blocs = {}
	var parts := {1: chambre17}
	for k in CLES_BLOC:
		parts[k] = (campagne.get(CLES_BLOC[k], {}) as Dictionary).duplicate(true)
	for k in parts:
		if k != chapitre and (k == 1 or not (parts[k] as Dictionary).is_empty()):
			blocs[k] = parts[k]
	var bloc: Dictionary = parts[chapitre]
	_appliquer_bloc(bloc if not bloc.is_empty() else bloc_neuf())
	donnees_chargees = d


## Change de chapitre : l'état du chapitre quitté est gardé, celui de l'autre est repris
## (ou commencé), puis tout est sauvegardé. La scène principale reconstruit ensuite le décor.
func changer_chapitre(n: int) -> bool:
	# Écriture impossible : rien n'est touché, pas même le délai des aides, l'annonce d'une
	# bêtise ou une sauvegarde automatique en attente (v25).
	return engager(candidat_chapitre(n))


## Recommence seulement le chapitre en cours : l'autre chapitre et la campagne sont gardés.
func recommencer_chapitre() -> void:
	_etat_neuf()


## Étapes des archives exigées pour que la fin du chapitre 3 compte (v31).
const CHAINE_FIN_ARCHIVES := ["chapitre_4", "a3_porte", "a3_armoire", "a3_trace", "a3_consultation",
	"a3_comparaison", "a3_bande_lue", "a3_catalogue"]


## Étapes du sous-sol exigées pour que sa fin ouvre le laboratoire (v39). Le tutoriel (E26),
## les preuves et les bêtises ne comptent pas.
const CHAINE_FIN_SOUS_SOL := ["chapitre_5", "s4_cle", "s4_maintenance", "s4_m41", "s4_m42", "s4_courant",
	"s4_confinement", "s4_d41_resolu", "s4_a41", "s4_g41_resolu", "s4_sas"]


## Vrai si un bloc du laboratoire montre le chapitre 5 fini : toute sa chaîne d'étapes, et des
## méthodes de rencontre connues (combat ou pacifique) quand elles sont écrites (v46).
static func labo_termine(bloc) -> bool:
	if typeof(bloc) != TYPE_DICTIONARY:
		return false
	var f = (bloc as Dictionary).get("flags", {})
	if typeof(f) != TYPE_DICTIONARY:
		return false
	for k in CHAINE_FIN_LABO:
		if f.get(k, false) != true:
			return false
	# Chaque étape avec ses prérequis (ordre du laboratoire, rencontres vues comprises).
	for c in ORDRE_LABO:
		if f.get(c[0], false) != true:
			return false
	var pieces = (bloc as Dictionary).get("room_state", {})
	if typeof(pieces) != TYPE_DICTIONARY:
		return false
	var m = (pieces as Dictionary).get("methodes", {})
	if typeof(m) != TYPE_DICTIONARY:
		return false
	for k in m:
		if not EnigmesLabo.METHODES_PAR.has(k) or not EnigmesLabo.METHODES_PAR[k].has(m[k]):
			return false
	return true


## v51 (A10-06) : vrai si un bloc de la sortie de service montre le chapitre 6 vraiment fini :
## toute la chaîne E41–E48 avec ses prérequis, une méthode du Veilleur avec un arrêt cohérent et
## une priorité connue. Un drapeau de fin seul ne suffit jamais.
static func sortie_terminee(bloc) -> bool:
	if typeof(bloc) != TYPE_DICTIONARY:
		return false
	var f = (bloc as Dictionary).get("flags", {})
	if typeof(f) != TYPE_DICTIONARY:
		return false
	for k in CHAINE_FIN_SORTIE:
		if f.get(k, false) != true:
			return false
	for c in ORDRE_SORTIE:
		for avant in c[1]:
			if f.get(avant, false) != true:
				return false
	var p = (bloc as Dictionary).get("room_state", {})
	var m := EnigmesSortie.methode_relue(p)
	if m == "" or EnigmesSortie.choix_relu(p) == "":
		return false
	var arret = (p as Dictionary).get("g61_arret", "")
	return typeof(arret) == TYPE_STRING and EnigmesSortie.couple_g61_valide(m, arret)


## v71 : vrai si un bloc de la cour montre le chapitre 7 vraiment fini, avec les règles de sa relecture.
static func cour_terminee(bloc) -> bool:
	if typeof(bloc) != TYPE_DICTIONARY:
		return false
	var f = (bloc as Dictionary).get("flags", {})
	if typeof(f) != TYPE_DICTIONARY:
		return false
	for k in CHAINE_FIN_COUR:
		if f.get(k, false) != true:
			return false
	var p = pieces_cour_propres((bloc as Dictionary).get("room_state", {}))
	if typeof(p) != TYPE_DICTIONARY or typeof(p.get("sockets")) != TYPE_DICTIONARY:
		return false
	for id in ["M71", "M72", "A71", "A72"]:
		if p["sockets"].get(id, false) != true:
			return false
	return EnigmesCour.methode_relue(p, "d71") != "" and EnigmesCour.methode_relue(p, "g71") != ""


## v51 (A10-06) : lecteur validé de la fin du chapitre 6, pour le chapitre 7. Vide si le chapitre 6
## n'est pas vraiment fini. Une copie : {"priorite", "methode_g61", "arret_g61", "bilan"}.
func lecture_chapitre6() -> Dictionary:
	var bloc: Dictionary = bloc_courant() if chapitre == 6 else (blocs.get(6, {}) as Dictionary)
	return lecture_sortie(bloc)


## Même lecture, sur un bloc du chapitre 6 donné (v52 : sert au candidat d'entrée dans la cour).
static func lecture_sortie(bloc) -> Dictionary:
	if not bloc_valide(bloc, 6) or not sortie_terminee(bloc):
		return {}
	var p: Dictionary = bloc["room_state"]
	var b: Dictionary = bilan_propre(bloc["bilan"], 6) if bloc.has("bilan") and bilan_valide(bloc["bilan"]) else {}
	return {
		"priorite": EnigmesSortie.choix_relu(p),
		"methode_g61": EnigmesSortie.methode_relue(p),
		"arret_g61": str(p["g61_arret"]),
		"bilan": b.duplicate(true),
	}


## v51 (A10-06, choix de Tibo) : à appeler à l'entrée de l'acte II (chapitre 7, pas encore écrit).
## Prend l'instantané du chapitre 6 une seule fois ; ensuite, rejouer le chapitre 6 ne le change
## plus. Faux si l'instantané existe déjà ou si le chapitre 6 n'est pas vraiment fini.
func prendre_instantane_acte2() -> bool:
	if not instantane_acte2.is_empty():
		return false
	var l := lecture_chapitre6()
	if l.is_empty():
		return false
	instantane_acte2 = {"priorite": l["priorite"], "methode_g61": l["methode_g61"], "source": "chapitre6"}
	return true


## v52 (dossier du chapitre 7, 03) : l'instantané pris à la première entrée dans la cour, d'après le
## bloc du chapitre 6 tel qu'il est sauvegardé (jamais l'état vivant). Choix et rapport figé doivent
## concorder ; sinon « neutre » avec la raison (source), et le bloc du 6 n'est pas touché.
static func instantane_depuis(bloc6) -> Dictionary:
	var l := lecture_sortie(bloc6)
	if l.is_empty():
		return {"priorite": "neutre", "methode_g61": "", "source": "absent"}
	var b: Dictionary = l["bilan"]
	if not b.is_empty() and b.get("priorite", "") != l["priorite"]:
		return {"priorite": "neutre", "methode_g61": "", "source": "contradiction"}
	return {"priorite": l["priorite"], "methode_g61": l["methode_g61"], "source": "chapitre6"}


## La priorité d'origine de la cour : celle de l'instantané, « neutre » s'il n'y en a pas.
func priorite_origine() -> String:
	return str(instantane_acte2.get("priorite", "neutre")) if not instantane_acte2.is_empty() else "neutre"


## La priorité que verra le chapitre 7 : l'instantané s'il existe, sinon la lecture validée du
## chapitre 6 (avant l'acte II), sinon "".
func priorite_acte2() -> String:
	if not instantane_acte2.is_empty():
		return str(instantane_acte2["priorite"])
	return str(lecture_chapitre6().get("priorite", ""))


static func sous_sol_termine(f) -> bool:
	if typeof(f) != TYPE_DICTIONARY:
		return false
	for k in CHAINE_FIN_SOUS_SOL:
		if f.get(k, false) != true:
			return false
	return true


## Vrai si les drapeaux des archives montrent le chapitre 3 fini avec toute sa chaîne.
static func archives_terminees(f) -> bool:
	if typeof(f) != TYPE_DICTIONARY:
		return false
	for k in CHAINE_FIN_ARCHIVES:
		if not bool(f.get(k, false)):
			return false
	return true


## v51 (A10-06) : pièces du chapitre 6 relues, normalisées (copie). La méthode du Veilleur décide :
## un arrêt absent, abîmé ou incompatible devient l'arrêt de cette méthode (combat → neutralisé,
## maintenance → quai, ou isolé s'il était écrit) ; sans méthode connue, l'arrêt est retiré
## (la rencontre recommencera). Le choix de priorité n'est jamais inventé ici.
static func pieces_sortie_propres(p) -> Variant:
	if typeof(p) != TYPE_DICTIONARY:
		return p
	var r: Dictionary = (p as Dictionary).duplicate(true)
	var m := EnigmesSortie.methode_relue(r)
	var arret = r.get("g61_arret", "")
	var arret_s: String = str(arret) if typeof(arret) == TYPE_STRING else ""
	if m == "":
		r.erase("g61_arret")
	elif not EnigmesSortie.couple_g61_valide(m, arret_s):
		r["g61_arret"] = "neutralise" if m == "combat" else "quai"
	if r.has("choix") and EnigmesSortie.choix_relu(r) == "":
		r.erase("choix")
	return r


## Notes du chapitre 6 qui découlent d'une étape (v51, A10-06) : [id, titre, texte, condition].
func _notes_derivees_sortie() -> Array:
	var c := EnigmesSortie.choix_relu(etats_pieces)
	return [
		["N65", EnigmesSortie.TITRE_N65, EnigmesSortie.TEXTE_N65, a("s6_g61_resolu")],
		["N66", EnigmesSortie.TITRE_N66, EnigmesSortie.TEXTE_N66, a("s6_contact")],
		["N67T", EnigmesSortie.TITRE_N67T, EnigmesSortie.TEXTE_N67T, a("s6_choix") and c == "temoin"],
		["N67C", EnigmesSortie.TITRE_N67C, EnigmesSortie.TEXTE_N67C, a("s6_choix") and c == "copie"],
		["N68", EnigmesSortie.TITRE_N68, EnigmesSortie.TEXTE_N68, a("s6_l61_valide")],
		["N69", EnigmesSortie.TITRE_N69, EnigmesSortie.TEXTE_N69, a("chapitre_7")],
	]


## v51 (A10-06) : après la normalisation des étapes, les notes dérivées suivent l'état (une note
## sans son étape est retirée, une étape sans sa note la retrouve, jamais deux fois) ; les
## preuves facultatives ne sont pas touchées. Un rapport figé qui contredit l'état (priorité ou
## méthode différentes) reprend les valeurs de l'état relu, le reste du rapport est gardé.
func _reconcilier_sortie() -> void:
	var garder := []
	var vues := {}
	var derivees := {}
	for x in _notes_derivees_sortie():
		derivees[x[0]] = x
	for n in notes:
		if typeof(n) != TYPE_DICTIONARY:
			continue
		var id := str(n.get("id", ""))
		if derivees.has(id) and (not bool(derivees[id][3]) or vues.has(id)):
			continue
		vues[id] = true
		garder.append(n)
	for id in derivees:
		if bool(derivees[id][3]) and not vues.has(id):
			garder.append({"id": id, "titre": derivees[id][1], "texte": derivees[id][2]})
	notes = garder
	if not bilan_fige.is_empty():
		var vivant := {"rencontres": _rencontres_sortie_vivantes(), "priorite": _priorite_vivante()}
		for k in vivant:
			if bilan_fige.get(k) != vivant[k]:
				bilan_fige[k] = vivant[k]


## v53 : pièces de la cour relues, normalisées (copie). Une méthode inconnue d'un gardien est retirée
## (son étape le sera aussi) ; l'arrêt de G-71 suit sa méthode (combat → neutralisé, maintenance →
## quai sauf « isolé » écrit) ou disparaît sans méthode. Rien n'est inventé.
static func pieces_cour_propres(p) -> Variant:
	if typeof(p) != TYPE_DICTIONARY:
		return p
	var r: Dictionary = (p as Dictionary).duplicate(true)
	if r.has("methodes") and typeof(r["methodes"]) == TYPE_DICTIONARY:
		var m := {}
		for enc in EnigmesCour.METHODES:
			var x := EnigmesCour.methode_relue(r, enc)
			if x != "":
				m[enc] = x
		r["methodes"] = m
	var mg := EnigmesCour.methode_relue(r, "g71")
	var arret = r.get("g71_arret", "")
	if mg == "":
		r.erase("g71_arret")
	elif typeof(arret) != TYPE_STRING or not EnigmesCour.couple_g71_valide(mg, str(arret)):
		r["g71_arret"] = "neutralise" if mg == "combat" else "quai"
	return r


## Les gardiens résolus et leur méthode, d'après des pièces relues ou vivantes.
func _rencontres_cour_de(pieces) -> Dictionary:
	var r := {}
	for enc in ["d71", "g71"]:
		if a("s7_%s_resolu" % enc):
			var m := EnigmesCour.methode_relue(pieces, enc)
			if m != "":
				r[enc] = m
	return r


## L'ordre des branches validées : "nord_sud", "sud_nord", "nord", "sud" ou "".
func _ordre_cour_de(pieces) -> String:
	var o = pieces.get("ordre_branches", []) if typeof(pieces) == TYPE_DICTIONARY else []
	var r := []
	if typeof(o) == TYPE_ARRAY:
		for b in o:
			if (b == "nord" and a("s7_signal")) or (b == "sud" and a("s7_copie")):
				if not r.has(b):
					r.append(b)
	return "_".join(PackedStringArray(r))


const ORDRES_COUR := ["", "nord", "sud", "nord_sud", "sud_nord"]


## Notes de la cour qui découlent d'une étape (v53) : [id, titre, texte, condition]. L'indice du plan
## suit la priorité d'origine (figée) : une seule des trois variantes.
func _notes_derivees_cour() -> Array:
	var p := EnigmesCour.priorite()
	var r := [["N72", EnigmesCour.TITRE_N72, CourSilence.TEXTE_N72, a("s7_plan")]]
	for k in EnigmesCour.IDS_N72P:
		r.append([EnigmesCour.IDS_N72P[k], EnigmesCour.TITRES_N72P[k], EnigmesCour.TEXTES_N72P[k], a("s7_plan") and k == p])
	r.append_array([
		["N74", EnigmesCour.TITRE_N74, EnigmesCour.TEXTE_N74, a("s7_signal")],
		["N76", EnigmesCour.TITRE_N76, EnigmesCour.TEXTE_N76, a("s7_copie")],
		["N77", EnigmesCour.TITRE_N77, EnigmesCour.TEXTE_N77, a("s7_courant")],
		["V74", EnigmesCour.TITRE_V74, EnigmesCour.TEXTE_V74, a("s7_d71_vu")],
		["V75", EnigmesCour.TITRE_V75, EnigmesCour.TEXTE_V75, a("s7_g71_vu")],
		["N78", EnigmesCour.TITRE_N78, EnigmesCour.TEXTE_N78, a("s7_b71_valide")],
		["N79", CourSilence.TITRE_N79, CourSilence.TEXTE_N79, a("chapitre_8")],
	])
	return r


## v53 : comme au chapitre 6, les notes dérivées suivent les étapes relues (ni orphelines, ni
## manquantes, jamais deux fois) ; les preuves et les notes facultatives ne sont pas touchées. Un
## rapport figé qui contredit les méthodes ou l'ordre relus les reprend ; le reste est gardé.
func _reconcilier_cour() -> void:
	var garder := []
	var vues := {}
	var derivees := {}
	for x in _notes_derivees_cour():
		derivees[x[0]] = x
	for n in notes:
		if typeof(n) != TYPE_DICTIONARY:
			continue
		var id := str(n.get("id", ""))
		if derivees.has(id) and (not bool(derivees[id][3]) or vues.has(id)):
			continue
		vues[id] = true
		garder.append(n)
	for id in derivees:
		if bool(derivees[id][3]) and not vues.has(id):
			garder.append({"id": id, "titre": derivees[id][1], "texte": derivees[id][2]})
	notes = garder
	if not bilan_fige.is_empty():
		var vivant := {"rencontres": _rencontres_cour_de(etats_pieces), "ordre": _ordre_cour_de(etats_pieces)}
		for k in vivant:
			if bilan_fige.get(k) != vivant[k]:
				bilan_fige[k] = vivant[k]


func _appliquer_bloc(d: Dictionary) -> void:
	var fin: String = FINS[chapitre]
	drapeaux = {}
	for k in d.get("flags", {}):
		drapeaux[str(k)] = bool(d["flags"][k])
	# Drapeaux qui se contredisent (fichier modifié ou abîmé) : on garde l'état le plus prudent.
	# Une porte ne peut pas être ouverte sans avoir été déverrouillée, ni le chapitre terminé
	# sans que la porte ait été ouverte (v20).
	if chapitre == 1:
		if a("porte_ouverte") and not a("porte_deverrouillee"):
			drapeaux.erase("porte_ouverte")
		if a("chapitre_2") and not a("porte_ouverte"):
			drapeaux.erase("chapitre_2")
	elif chapitre == 2:
		# Aile abandonnée (v22) : le courant demande les trois modules, la liaison demande
		# le courant, la grille demande le courant et la liaison, la fin demande la grille.
		if a("courant") and not (a("module_1") and a("module_2") and a("module_3")):
			drapeaux.erase("courant")
		if a("liaison") and not a("courant"):
			drapeaux.erase("liaison")
		if a("grille_ouverte") and not (a("courant") and a("liaison")):
			drapeaux.erase("grille_ouverte")
		if a("chapitre_3") and not a("grille_ouverte"):
			drapeaux.erase("chapitre_3")
	elif chapitre == 4:
		# Sous-sol (v32) : chaque étape validée demande la précédente ; la maintenance demande la
		# clé, le courant les deux modules, le sas les deux rencontres et l'autorisation.
		var chaine4 := [["s4_maintenance", ["s4_cle"]], ["s4_m41", ["s4_maintenance"]], ["s4_courant", ["s4_m41", "s4_m42"]],
			["s4_confinement", ["s4_courant"]], ["s4_d41_resolu", ["s4_confinement"]], ["s4_a41", ["s4_d41_resolu"]],
			["s4_g41_resolu", ["s4_a41"]], ["s4_sas", ["s4_d41_resolu", "s4_g41_resolu", "s4_a41"]], ["chapitre_5", ["s4_sas"]]]
		for c in chaine4:
			for avant in c[1]:
				if a(c[0]) and not a(avant):
					drapeaux.erase(c[0])
	elif chapitre == 6:
		# Sortie de service (v47) : une méthode du Veilleur ou une priorité inconnue retire son
		# étape (et, plus bas, tout ce qui en dépend), jamais les étapes d'avant (L6-41).
		# v51 (A10-06) : couple méthode / arrêt ramené à un couple connu (la méthode décide).
		var p6 = pieces_sortie_propres(d.get("room_state", {}))
		_pieces6 = p6
		if a("s6_g61_resolu") and EnigmesSortie.methode_relue(p6) == "":
			drapeaux.erase("s6_g61_resolu")
		if a("s6_choix") and EnigmesSortie.choix_relu(p6) == "":
			drapeaux.erase("s6_choix")
		# Du début vers la fin, une étape sans ses prérequis est retirée.
		for c in ORDRE_SORTIE:
			for avant in c[1]:
				if a(c[0]) and not a(avant):
					drapeaux.erase(c[0])
		for c in PRISES_SORTIE:
			if a(c[0]) and not a(c[1]):
				drapeaux.erase(c[0])
	elif chapitre == 7:
		# Cour (v53, dossier 03) : une étape validée sans son logement rempli, une rencontre résolue
		# sans méthode connue sont retirées (jamais de méthode par défaut) ; puis, du début vers la
		# fin, une étape sans ses prérequis est retirée.
		var p7 = pieces_cour_propres(d.get("room_state", {}))
		_pieces6 = p7
		var s7: Dictionary = p7.get("sockets", {}) if typeof(p7) == TYPE_DICTIONARY and typeof(p7.get("sockets", {})) == TYPE_DICTIONARY else {}
		for c in [["s7_signal", "M71"], ["s7_copie", "M72"], ["s7_courant", "A71"], ["s7_courant", "A72"]]:
			if a(c[0]) and s7.get(c[1], false) != true:
				drapeaux.erase(c[0])
		for enc in ["d71", "g71"]:
			if a("s7_%s_resolu" % enc) and EnigmesCour.methode_relue(p7, enc) == "":
				drapeaux.erase("s7_%s_resolu" % enc)
		for c in ORDRE_COUR:
			for avant in c[1]:
				if a(c[0]) and not a(avant):
					drapeaux.erase(c[0])
	elif chapitre == 8:
		PartiePavillon.normaliser(drapeaux)
	elif chapitre == 9:
		PartieControle.normaliser(drapeaux)
	elif chapitre == 10:
		PartiePerimetre.normaliser(drapeaux)
	elif chapitre == 5:
		# Laboratoire (v40) : du début vers la fin, une étape sans ses prérequis est retirée ;
		# un objet pris avant d'exister aussi (il reviendra à sa place).
		for c in ORDRE_LABO:
			for avant in c[1]:
				if a(c[0]) and not a(avant):
					drapeaux.erase(c[0])
		for c in PRISES_LABO:
			if a(c[0]) and not a(c[1]):
				drapeaux.erase(c[0])
	elif chapitre == 3:
		# Archives (v27) : chaque étape validée demande la précédente. La consultation demande
		# la comparaison des dossiers et l'écoute de la bande.
		var chaine := [["a3_comparaison", ["a3_catalogue"]], ["a3_consultation", ["a3_comparaison", "a3_bande_lue"]],
			["a3_trace", ["a3_consultation"]], ["a3_armoire", ["a3_trace"]], ["a3_porte", ["a3_armoire"]], ["chapitre_4", ["a3_porte"]]]
		for c in chaine:
			for avant in c[1]:
				if a(c[0]) and not a(avant):
					drapeaux.erase(c[0])
		# Un document ne peut pas avoir été pris avant d'exister (v30) : dossiers avant le
		# catalogue, rapport avant la comparaison, trace avant RELEVER, badge avant l'armoire.
		var prises := [["a3_d31", "a3_catalogue"], ["a3_d32", "a3_catalogue"], ["a3_d33", "a3_catalogue"],
			["a3_rapport", "a3_comparaison"], ["a3_trace_prise", "a3_trace"], ["a3_badge", "a3_armoire"]]
		for c in prises:
			if a(c[0]) and not a(c[1]):
				drapeaux.erase(c[0])
	notes = d.get("notes", [])
	preuves = d.get("optional_evidence", [])
	intro_terminee = bool(d.get("intro_finished", false))
	if chapitre == 1:
		point_controle = str(d.get("checkpoint", "chambre17")) if a("chapitre_2") else "chambre17"
	elif chapitre == 4:
		# Sous-sol (v33) : on reprend au dernier point de reprise débloqué ; un point inconnu,
		# abîmé ou pas encore atteint ramène à l'entrée sans rien effacer.
		var cp = d.get("checkpoint", "")
		point_controle = str(cp) if typeof(cp) == TYPE_STRING and SousSol.ancre_valide(str(cp)) else DEPARTS[chapitre]
	elif chapitre == 5:
		var cp5 = d.get("checkpoint", "")
		point_controle = str(cp5) if typeof(cp5) == TYPE_STRING and Laboratoire.ancre_valide(str(cp5)) else DEPARTS[chapitre]
	elif chapitre == 6:
		var cp6 = d.get("checkpoint", "")
		point_controle = str(cp6) if typeof(cp6) == TYPE_STRING and SortieService.ancre_valide(str(cp6)) else DEPARTS[chapitre]
	elif chapitre == 7:
		var cp7 = d.get("checkpoint", "")
		point_controle = str(cp7) if typeof(cp7) == TYPE_STRING and CourSilence.ancre_valide(str(cp7)) else DEPARTS[chapitre]
	else:
		point_controle = DEPARTS[chapitre]
	etats_objets = d.get("essential_object_locations", {})
	niveau_aide = {}
	var aides: Dictionary = d.get("aides", {})
	for k in aides:
		niveau_aide[str(k)] = clampi(int(aides[k]), 0, 3)
	etats_pieces = d.get("room_state", {})
	if (chapitre == 6 or chapitre == 7) and typeof(_pieces6) == TYPE_DICTIONARY:
		etats_pieces = _pieces6
	_pieces6 = null
	betises = []
	var connues: Dictionary = betises_de(chapitre)
	for x in d.get("betises", []):
		if connues.has(x) and not betises.has(x):
			betises.append(x)
	# Partie commencée avant la version 19 : la durée n'a pas été mesurée.
	duree_jeu = float(d["duree"]) if d.has("duree") and _nombre_fini(d["duree"]) else -1.0
	# Partie terminée : le rapport de sortie tel qu'il a été figé au passage du seuil.
	# (Sauvegarde d'avant la version 20 : la chambre le fige après avoir tout remis en place.)
	bilan_fige = {}
	if a(fin) and d.has("bilan") and bilan_valide(d["bilan"]):
		bilan_fige = bilan_propre(d["bilan"], chapitre)
	if chapitre == 6:
		_reconcilier_sortie()
	elif chapitre == 7:
		_reconcilier_cour()
	elif chapitre == 8:
		PartiePavillon.reconcilier()
	elif chapitre == 9:
		PartieControle.reconcilier()
	elif chapitre == 10:
		PartiePerimetre.reconcilier()
	# Ceinture (v37) : champ facultatif ; abîmé ou incohérent, la ceinture est vide.
	equipement = equipement_propre(d.get("equipement"), drapeaux, etats_objets, chapitre) if OUTILS_CEINTURE.has(chapitre) else {}
	_annonce_betise = -1.0
	dernier_progres = _temps


## Équipement relu (v37) : seulement la version connue, et le bâton O41 s'il a été découvert.
## Tout le reste donne une ceinture vide (le bâton reprend alors sa place habituelle).
## v38 (audit n°9 GA07) : la version doit être exactement l'entier connu (1,5 ou vrai : refusés),
## et le bâton ne doit pas être noté consommé ou retiré du jeu dans l'état des objets.
## v45 : par chapitre, l'outil de sa ceinture et le drapeau qui le dit découvert.
## v49 : 6 → l'émetteur O61 (dossier du chapitre 6) ; 4 et 5 inchangés.
const OUTILS_CEINTURE := {4: ["O41", "s4_outil"], 5: ["O51", "s5_o51"], 6: ["O61", "s6_o61"], 7: ["O71", "s7_o71"]}


static func equipement_propre(e, flags: Dictionary, objets_relus: Dictionary = {}, ch := 4) -> Dictionary:
	if typeof(e) != TYPE_DICTIONARY or not OUTILS_CEINTURE.has(ch):
		return {}
	var id: String = OUTILS_CEINTURE[ch][0]
	var dr: String = OUTILS_CEINTURE[ch][1]
	var v = e.get("version")
	if not _nombre_fini(v) or float(v) != floorf(float(v)) or int(v) != VERSION_EQUIPEMENT:
		return {}
	var c = e.get("ceinture", "")
	if typeof(c) != TYPE_STRING or c != id or typeof(flags.get(dr, false)) != TYPE_BOOL or not flags.get(dr, false):
		return {}
	var etat = objets_relus.get(id)
	if typeof(etat) == TYPE_DICTIONARY and (etat.get("consomme", false) == true or etat.get("actif", true) == false):
		return {}
	return {"version": VERSION_EQUIPEMENT, "ceinture": id}


## Tout recommencer : la chambre 17 à zéro, et plus rien de l'aile abandonnée.
func nouvelle_partie() -> void:
	session_ouverte = true
	chapitre = 1
	chapitre_ouvert = 1
	blocs = {}
	instantane_acte2 = {}
	_etat_neuf()


func _etat_neuf() -> void:
	drapeaux = {}
	equipement = {}
	notes = []
	preuves = []
	intro_terminee = false
	point_controle = DEPARTS[chapitre]
	etats_objets = {}
	etats_pieces = {}
	niveau_aide = {}
	betises = []
	bilan_fige = {}
	duree_jeu = 0.0
	_annonce_betise = -1.0
	dernier_progres = _temps
	donnees_chargees = {}
