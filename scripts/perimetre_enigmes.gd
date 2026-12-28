class_name EnigmesPerimetre
extends Node
## Chapitre 10 : les énigmes de l'extérieur (v78), E73 à E80. L'arrivée à l'abribus est dans perimetre.gd.
##
##   E73  le registre : cinq sorties, toutes « rentrées ». Les bottes et les lanternes qui manquent
##        sur le quai disent laquelle ment.
##   E74  les balises : des flèches clouées aux bouleaux. On les suit, puis on trace le chemin.
##   E75  la passerelle : cinq vannes, l'eau de l'étang monte ou descend vraiment.
##   E76  l'aiguillage : quatre wagons à trier avec deux garages ; trois règles donnent l'ordre.
##   E77  l'horloge : l'heure du village, et ce qu'elle devient à l'asile.
##   E78  les pommiers : quatre étiquettes à accrocher aux bons arbres ; le cinquième n'en a pas.
##   E79  la longue-vue : une vraie image du paysage, et trois choses à y reconnaître.
##   E80  la barrière : cinq appareils qui se surveillent, à couper dans le bon ordre.
##
## Règles communes (les mêmes qu'au centre de contrôle) : une erreur ne coûte rien et ne défait rien,
## VALIDER dit ce qui cloche, une étape faite se fige. Aucun son n'est nécessaire, et aucune couleur
## n'est seule à porter une information.
##
## La visite a son fichier (CHEMIN), séparé de la campagne et des autres visites.

const VERSION_ETAT := 1
const ETAPES := ["E73", "E74", "E75", "E76", "E77", "E78", "E79", "E80"]
const NOTES := DonneesPerimetre.NOTES
const AIDES := DonneesPerimetre.AIDES

## Au-delà, les textes et les petites pièces ne sont plus dessinés : on ne les lirait pas.
const VUE := 10.0
const ENCRE := Color("#22241f")
const ROUGE := Color("#a3352c")
const TOUCHE := Color("#e4dabb")
const VALIDE := Color("#cfe0c8")
## Un poste dehors : une tablette et un panneau de bois sous un petit toit.
const H_TABLETTE := 0.88
const BAS := 0.94

## E73 : [heure, qui, bottes, lanterne, retour].
const SORTIES := [
	["3 h 50", "LE CUISINIER", 43, 4, "4 h 05"], ["4 h 10", "LE JARDINIER", 41, 5, "4 h 30"], ["4 h 40", "(tache d'encre)", 41, 4, "4 h 41"],
	["5 h 05", "LA LINGÈRE", 38, 1, "5 h 15"], ["5 h 20", "LE LAITIER", 40, 3, "5 h 25"],
]
const BONNE_SORTIE := 2
const BOTTES := [38, 40, 41, 43, 45]
## Places vides : pointures, puis crochets. Celles qui ont une explication écrite.
const BOTTES_VIDES := [41, 45]
const LANTERNES_VIDES := [2, 4]
const EXPLIQUEES := [45, 2]

## E74 : les bouleaux marqués, numéro → place (la même que dans Perimetre.ARBRES).
const BALISES := {1: Vector2(249.8, -7.2), 2: Vector2(260.2, -1.2), 3: Vector2(250.4, 5.2), 4: Vector2(259.6, 5.0),
	5: Vector2(252.0, -1.6), 6: Vector2(254.2, -10.0), 7: Vector2(264.4, 0.4), 8: Vector2(265.6, -9.8)}
const SENTIER := [4, 7, 2, 5, 1, 6]

## E75 : [nom, effet sur le niveau]. Le niveau part de 100, vannes fermées.
const VANNES := [["MOULIN", -45], ["FOSSÉ", -20], ["VERGER", -30], ["SOURCE", 15], ["RUISSEAU", 10]]
const NIVEAU_PLEIN := 100
const NIVEAU_VOULU := 40

## E76 : le premier de la liste est au fond, le dernier peut sortir.
const WAGONS := {"LAIT": Color("#e9e6da"), "COURRIER": Color("#d9b13f"), "CHARBON": Color("#4a4a4c"), "VIDE": Color("#b9583c")}
const VOIES := ["DÉPART", "GARAGE 1", "GARAGE 2", "HALTE"]
const DEPART_WAGONS := ["LAIT", "CHARBON", "COURRIER", "VIDE"]
const ARRIVEE := ["LAIT", "COURRIER", "CHARBON", "VIDE"]
const PLACES_GARAGE := 2

## E77 : minutes depuis minuit.
const HEURE_CAR := 372
const AVANCE := 17
const CADRAN_DEPART := 360

## E78 : arbre (rang dans la liste) → étiquette. Le dernier n'en a pas.
const POMMIERS := [Vector2(271.6, 12.0), Vector2(283.0, 10.4), Vector2(284.6, 18.2), Vector2(275.6, 17.6), Vector2(272.4, 18.6)]
const ETIQUETTES := {
	"E78_REINETTE": ["REINETTE", "Ses voisines\nbourdonnent."],
	"E78_CALVILLE": ["CALVILLE", "On y monte à l'échelle,\njamais par ambition."],
	"E78_BOSKOOP": ["BOSKOOP", "La première que l'on salue\nen venant de la halte."],
	"E78_COURTPENDU": ["COURT-PENDU", "Pousse à côté du bureau.\nIl écoute."],
}
const BONNES := {"E78_1": "E78_REINETTE", "E78_2": "E78_CALVILLE", "E78_3": "E78_BOSKOOP", "E78_4": "E78_COURTPENDU"}
const TAILLE_ETIQUETTE := Vector3(0.34, 0.014, 0.17)

## E79 : douze directions de 30 degrés, depuis le nord dans le sens de l'horloge.
const CAPS := ["NORD", "30°", "60°", "EST", "120°", "150°", "SUD", "210°", "240°", "OUEST", "300°", "330°"]
const OEIL := Vector3(296.0, 4.3, 14.5)
## Directions où la longue-vue vise une chose précise : point, ouverture en degrés.
const VISEES := {3: [Vector3(326.0, 1.5, 14.5), 11.0], 5: [Vector3(358.0, -4.0, 98.0), 17.0], 9: [Vector3(226.0, 21.0, 20.0), 11.0]}
## [phrase, direction juste].
const REPERES := [["CE QUI SURVEILLE", 9], ["CE QUI DORT", 5], ["CE QUI ATTEND", 3]]

## E80 : appareil → celui qui le surveille ("" : personne).
const GARDIENS := {"SIRÈNE": "TÉLÉPHONE", "LAMPE": "PROJECTEUR", "MOTEUR": "SIRÈNE", "PROJECTEUR": "", "TÉLÉPHONE": "LAMPE"}
const COUPURES := ["PROJECTEUR", "LAMPE", "TÉLÉPHONE", "SIRÈNE", "MOTEUR"]

## Le fichier de la visite. Les tests en changent.
static var CHEMIN := "user://visite_perimetre.json"

var lieu: Perimetre
## Vrai dans le jeu seulement : ni les tests ni les images n'écrivent la vraie visite.
var persistant := false
## La dernière écriture a échoué : le joueur est prévenu, et on réessaie toutes les 20 s.
var echec := false
var boutons: Dictionary = {}
var pieces: Dictionary = {}
## E78 : arbre → étiquette accrochée (« E78_1 » → « E78_REINETTE »).
var contenu: Dictionary = {}
var sortie := -1
var chemin: Array = []
var vannes: Array = [0, 0, 0, 0, 0]
var voies: Array = [DEPART_WAGONS.duplicate(), [], [], []]
## E76 : la voie d'où l'on va sortir un wagon (-1 : aucune).
var voie := -1
var minutes := CADRAN_DEPART
var cap := 0
var reperes: Array = [-1, -1, -1]
var ordre: Array = []
var notes: Array = []
## Le courrier reçu sur le quai, dans la campagne : le choix d'E71 ("" : pas de boîte aux lettres).
var courrier := ""
var aides: Dictionary = {}
var _textes: Dictionary = {}
var _marques: Dictionary = {}
var _visuels: Dictionary = {}
var _trace: Node3D
var _curseur: Node3D
var _roues: Array = []
var _rames: Node3D
var _aiguilles: Array = []
var _oculaire: SubViewport
var _camera: Camera3D
var _cap_vu := -1
var _feu: Node3D
var _attente := 0.0


func _init(p: Perimetre) -> void:
	lieu = p
	name = "Enigmes"


func construire() -> void:
	_e73()
	_e74()
	_e75()
	_e76()
	_e77()
	_e78()
	_e79()
	_e80()
	_abribus()
	_montrer()
	for n in boutons.values() + pieces.values():
		for g in (n as Node).find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).visibility_range_end = VUE
			(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _process(delta: float) -> void:
	if Jeu.en_pause or not persistant or lieu.chapitre_fini:
		return
	_attente += delta
	if _attente >= 20.0:
		enregistrer()


# =========================================================================
# Outils de construction
# =========================================================================

func _ajouter(id: String) -> void:
	if lieu.campagne:
		Jeu.ajouter_note(id, NOTES[id][0], NOTES[id][1])
	elif not notes.has(id):
		notes.append(id)


## Une note lue va au carnet, de la partie ou de la visite.
func lire(id: String) -> void:
	if not (Jeu.a_note(id) if lieu.campagne else notes.has(id)):
		_ajouter(id)
		enregistrer()
	Jeu.lire(NOTES[id][0], NOTES[id][1])


func _bouton(nom: String, invite: String, t: Transform3D, taille: Vector3) -> Bouton:
	var b := Bouton.new()
	b.name = nom
	b.nom = invite
	b.transform = t
	lieu.add_child(b)
	b.forme_boite(taille)
	boutons[nom] = b
	return b


func _touche(nom: String, texte: String, t: Transform3D, taille: Vector2, action: Callable, couleur := TOUCHE, police := 46) -> Bouton:
	var b := _bouton(nom, texte.replace("\n", " "), t, Vector3(taille.x, taille.y, 0.04))
	Fab.boite(b, Vector3(taille.x, taille.y, 0.024), Vector3.ZERO, _eclaire("touche_pe_" + couleur.to_html(false), couleur.darkened(0.08)))
	var l := Fab.texte(b, texte, Vector3(0, 0, 0.0135), police, 0.001)
	_textes[nom] = l
	b.sur_activer = func(_tenu): action.call()
	return b


## Une barre rouge à gauche et un mot : le choix se voit sans la couleur.
func _marque(nom: String, taille: Vector2, mot := "", pos := Vector3.ZERO) -> void:
	var n := Node3D.new()
	n.name = "Marque"
	n.visible = false
	boutons[nom].add_child(n)
	Fab.boite(n, Vector3(0.025, taille.y, 0.034), Vector3(-taille.x / 2, 0, 0), Fab.simple("marque_ct", ROUGE, 0.6))
	if mot != "":
		Fab.texte(n, mot, pos + Vector3(0, 0, 0.014), 90 if mot.length() == 1 else 36, 0.0009, Vector3.ZERO, ROUGE)
	_marques[nom] = n


func _ecrire(t: Transform3D, texte: String, pos: Vector3, police: int, largeur := 0.0, couleur := ENCRE) -> Label3D:
	var l := Fab.texte(lieu, texte, Vector3.ZERO, police, 0.001, Vector3.ZERO, couleur)
	l.transform = t * Fab.t_pos(pos)
	l.set_meta("vue", VUE)
	if largeur > 0.0:
		l.width = largeur * 1000.0
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _lot(id: String) -> Fab.Lot:
	return lieu.lots[Perimetre.BORNES[id]["zone"]]


static func _papier() -> StandardMaterial3D:
	return _eclaire("papier_pe", Color("#d6d0bf"))


## Une matière que l'on lit même à contre-jour : le soleil est bas, et souvent derrière le panneau.
static func _eclaire(cle: String, couleur: Color) -> StandardMaterial3D:
	var m := Fab.simple(cle, couleur, 0.9)
	m.emission_enabled = true
	m.emission = couleur
	m.emission_energy_multiplier = 0.42
	return m


## Une feuille que l'on lit de près et que l'on garde au carnet.
func _feuille(id: String, zone: String, t: Transform3D, taille: Vector2, texte: String, police := 44) -> void:
	(lieu.lots[zone] as Fab.Lot).boite(Vector3(taille.x, taille.y, 0.014), t, _papier())
	_ecrire(t, texte, Vector3(0, 0, 0.009), police, taille.x - 0.05)
	_bouton("Lire_" + id, "Lire : " + str(NOTES[id][0]), t * Fab.t_pos(Vector3(0, 0, 0.02)), Vector3(taille.x, taille.y, 0.03)).sur_activer = func(_tenu): lire(id)


## Repère d'un poste : au sol, face au joueur vers +Z.
static func repere(id: String) -> Transform3D:
	var b: Dictionary = Perimetre.BORNES[id]
	return Fab.t_pos(b["pos"], Vector3(0, float(b["angle"]), 0))


## Le poste d'une énigme : tablette, panneau, petit toit, titre et consigne. Rend le repère de la face
## écrite, origine au milieu du bas.
func _poste(id: String) -> Transform3D:
	var b: Dictionary = Perimetre.BORNES[id]
	var l: float = b["largeur"]
	var haut: float = b["haut"]
	var t := repere(id)
	var lot := _lot(id)
	var bois := Fab.simple("poste_pe_" + id, b["bois"], 0.85)
	var bord := Fab.simple("poste_bord_pe_" + id, b["bord"], 0.8)
	var p := Perimetre.PROFONDEUR_POSTE
	lot.boite(Vector3(l, 0.04, p), t * Fab.t_pos(Vector3(0, H_TABLETTE - 0.02, 0)), bord)
	lot.boite(Vector3(l - 0.16, 0.12, 0.03), t * Fab.t_pos(Vector3(0, H_TABLETTE - 0.1, p / 2 - 0.05)), bois)
	for x in [-l / 2 + 0.05, l / 2 - 0.05]:
		lot.boite(Vector3(0.09, H_TABLETTE - 0.04, 0.09), t * Fab.t_pos(Vector3(x, (H_TABLETTE - 0.04) / 2, p / 2 - 0.07)), bois)
		lot.boite(Vector3(0.09, BAS + haut + 0.14, 0.09), t * Fab.t_pos(Vector3(x, (BAS + haut + 0.14) / 2, -0.235)), bois)
	lot.boite(Vector3(l - 0.1, 0.05, 0.05), t * Fab.t_pos(Vector3(0, 0.25, -0.235)), bois)
	lot.boite(Vector3(l, haut, 0.03), t * Fab.t_pos(Vector3(0, BAS + haut / 2, -0.175)), _papier())
	for y in [BAS - 0.015, BAS + haut + 0.015]:
		lot.boite(Vector3(l + 0.02, 0.04, 0.05), t * Fab.t_pos(Vector3(0, y, -0.175)), bord)
	for x in [-l / 2, l / 2]:
		lot.boite(Vector3(0.04, haut + 0.06, 0.05), t * Fab.t_pos(Vector3(x, BAS + haut / 2, -0.175)), bord)
	lot.boite(Vector3(l + 0.24, 0.035, 0.42), t * Fab.t_pos(Vector3(0, BAS + haut + 0.15, -0.14), Vector3(12, 0, 0)), bord)
	Fab.collision(lieu.monde, Vector3(l, H_TABLETTE, p), t * Vector3(0, H_TABLETTE / 2, 0), Vector3(0, float(b["angle"]), 0))
	Fab.collision(lieu.monde, Vector3(l, haut + 0.1, 0.09), t * Vector3(0, BAS + haut / 2, -0.21), Vector3(0, float(b["angle"]), 0))
	var face := t * Fab.t_pos(Vector3(0, BAS, -0.16))
	_ecrire(face, b["titre"], Vector3(0, haut - 0.065, 0.001), 58)
	_ecrire(face, b["consigne"], Vector3(0, haut - 0.165, 0.001), 44, l - 0.1)
	return face


func _valider_touche(etape: String, t: Transform3D, texte := "VALIDER") -> void:
	_touche("Valider_" + etape, texte, t, Vector2(0.34, 0.085), func(): verifier(etape), VALIDE, 50)


func _noeud(t: Transform3D) -> Node3D:
	var n := Node3D.new()
	n.transform = t
	lieu.add_child(n)
	return n


func _clic(nom: String, son := "sfx_clic") -> void:
	Sons.jouer(son, (boutons[nom] as Node3D).global_position, -8.0)


## Après un geste du joueur : le clic, l'image, l'écriture.
func _fait(nom: String, son := "sfx_clic") -> void:
	_clic(nom, son)
	_montrer()
	enregistrer()


static func _vider(n: Node3D) -> void:
	for e in n.get_children():
		n.remove_child(e)
		e.queue_free()


static func _s(n: int) -> String:
	return "s" if n > 1 else ""


# =========================================================================
# Vérification
# =========================================================================

func _refus(etape: String, texte: String) -> bool:
	lieu.refuser(boutons["Valider_" + etape], texte)
	return false


func verifier(etape: String) -> bool:
	if lieu.faits.has(etape):
		return false
	var raison := lieu.manque(Perimetre.BORNES[etape]["si"])
	if raison == "":
		raison = _reproche(etape)
	return _refus(etape, raison) if raison != "" else lieu.valider(etape)


## Ce qui ne va pas encore dans la réponse du joueur ("" : tout est juste).
func _reproche(etape: String) -> String:
	match etape:
		"E73":
			if sortie < 0:
				return "Choisis d'abord une ligne du registre."
			if sortie != BONNE_SORTIE:
				var s: Array = SORTIES[sortie]
				if not BOTTES_VIDES.has(s[2]) and not LANTERNES_VIDES.has(s[3]):
					return "Les bottes %d et la lanterne %d sont à leur place." % [s[2], s[3]]
				return "La lanterne %d est à son crochet." % s[3] if BOTTES_VIDES.has(s[2]) else "Les bottes %d sont à leur place." % s[2]
		"E74":
			if chemin.is_empty() or chemin[0] != SENTIER[0]:
				return "Le chemin commence au bouleau marqué DÉPART."
			var n := 0
			while n < chemin.size() and n < SENTIER.size() and chemin[n] == SENTIER[n]:
				n += 1
			if n < chemin.size():
				return "Jusqu'au bouleau %d, c'est juste. Retourne voir sa flèche." % chemin[n - 1] if n < SENTIER.size() else "Le sentier s'arrête au bouleau %d." % SENTIER[-1]
			if n < SENTIER.size():
				return "C'est juste jusqu'ici, mais le sentier continue après le bouleau %d." % chemin[-1]
		"E75":
			var e := niveau() - NIVEAU_VOULU
			if e != 0:
				return "L'eau est encore %s de %d." % ["trop haute" if e > 0 else "trop basse", absi(e)]
		"E76":
			var h: Array = voies[3]
			for i in h.size():
				if h[i] != ARRIVEE[i]:
					return "Le wagon %s est arrivé trop tôt à la halte. Relis les trois règles, puis REMETTRE EN PLACE." % h[i]
			if h.size() < 4:
				return "Il manque %d wagon%s à la halte." % [4 - h.size(), _s(4 - h.size())]
		"E77":
			if minutes == HEURE_CAR:
				return "6 h 12, c'est l'heure du village. L'asile, lui, vit à la sienne."
			if minutes == HEURE_CAR - AVANCE:
				return "Dans l'autre sens : l'asile est en avance, pas en retard."
			if minutes != HEURE_CAR + AVANCE:
				return "Ce n'est pas l'heure de l'asile au passage du car. Il faut deux informations, toutes les deux à la halte."
		"E78":
			var reste := 4 - contenu.size()
			if reste > 0:
				return "Il reste %d étiquette%s à accrocher." % [reste, _s(reste)]
			var justes := BONNES.keys().filter(func(c): return contenu.get(c, "") == BONNES[c]).size()
			if justes < 4:
				return "%s sur 4 au bon arbre. Elles restent accrochées, tu peux échanger." % ("Aucune étiquette" if justes == 0 else "%d étiquette%s" % [justes, _s(justes)])
		"E79":
			if reperes.has(-1):
				return "Il reste %d phrase%s sans direction." % [reperes.count(-1), _s(reperes.count(-1))]
			for i in 3:
				if reperes[i] != REPERES[i][1]:
					return "« %s » : ce n'est pas ce que l'on voit dans cette direction." % REPERES[i][0]
		"E80":
			for i in ordre.size():
				var g: String = GARDIENS[ordre[i]]
				if g != "" and not ordre.slice(0, i).has(g):
					return "%s en numéro %d : trop tôt, %s le surveille encore. Rien n'a été coupé." % [ordre[i], i + 1, g.to_lower()]
			if ordre.size() < 5:
				return "Il manque %d appareil%s dans l'ordre." % [5 - ordre.size(), _s(5 - ordre.size())]
	return ""


# =========================================================================
# E73 : le registre du quai
# =========================================================================

func _e73() -> void:
	var face := _poste("E73")
	for i in SORTIES.size():
		var s: Array = SORTIES[i]
		var k := i
		var nom := "Sortie_%d" % i
		_touche(nom, "%s   %s   bottes %d   lanterne %d   rentré à %s" % s, face * Fab.t_pos(Vector3(0, 0.755 - i * 0.112, 0.012)), Vector2(1.86, 0.098), func(): choisir_sortie(k), Color("#efe8d2"), 52).nom = "Montrer la sortie de " + str(s[0])
		_marque(nom, Vector2(1.86, 0.098), ">", Vector3(-0.88, 0, 0))
	_valider_touche("E73", face * Fab.t_pos(Vector3(0, 0.13, 0.012)))
	# Le rangement à bottes, contre la grille.
	var lot := _lot("E73")
	var bois := Fab.simple("portique_bois", Color("#6b5640"), 0.95)
	var gomme := Fab.simple("botte_pe", Color("#2f3b2c"), 0.5)
	var t := Fab.t_pos(Vector3(239.4, 0, 8.45))
	for y in [0.34, 1.18]:
		lot.boite(Vector3(1.9, 0.04, 0.36), t * Fab.t_pos(Vector3(0, y, 0)), bois)
	lot.boite(Vector3(1.9, 0.13, 0.02), t * Fab.t_pos(Vector3(0, 1.14, 0.18)), _papier())
	for x in [-0.93, 0.93]:
		lot.boite(Vector3(0.05, 1.5, 0.36), t * Fab.t_pos(Vector3(x, 0.75, 0)), bois)
	for i in 5:
		var x := -0.72 + i * 0.36
		if not BOTTES_VIDES.has(BOTTES[i]):
			for s in [-0.065, 0.065]:
				lot.cylindre(0.05, 0.36, t * Fab.t_pos(Vector3(x + s, 0.56, -0.05)), gomme, 9)
				lot.boite(Vector3(0.095, 0.09, 0.25), t * Fab.t_pos(Vector3(x + s, 0.405, 0.03)), gomme)
		_ecrire(t, str(BOTTES[i]), Vector3(x, 1.14, 0.192), 110)
	_feuille("N101", "quai", t * Fab.t_pos(Vector3(0, 1.38, 0.1)), Vector2(1.7, 0.3), "BOTTES DU PERSONNEL\nPlaces vides : 41 et 45.\nLa 45 est chez le cordonnier.", 62)
	# Les crochets à lanternes.
	var u := Fab.t_pos(Vector3(245.5, 0, 8.45))
	lot.boite(Vector3(1.6, 0.16, 0.05), u * Fab.t_pos(Vector3(0, 1.36, -0.08)), _papier())
	for x in [-0.76, 0.76]:
		lot.boite(Vector3(0.08, 1.9, 0.08), u * Fab.t_pos(Vector3(x, 0.95, -0.13)), bois)
	for i in 5:
		var x := -0.6 + i * 0.3
		lot.boite(Vector3(0.02, 0.02, 0.1), u * Fab.t_pos(Vector3(x, 1.31, -0.02)), Fab.simple("fer_barbele", Color("#6d6a66"), 0.6, 0.6))
		_ecrire(u, str(i + 1), Vector3(x, 1.385, -0.052), 110)
		if not LANTERNES_VIDES.has(i + 1):
			_lanterne(lot, u * Fab.t_pos(Vector3(x, 1.02, 0.02)))
	_feuille("N102", "quai", u * Fab.t_pos(Vector3(0, 1.66, 0.075)), Vector2(1.4, 0.32), "LANTERNES DE SERVICE\nCrochets vides : 2 et 4.\nLa 2 est en réparation.", 62)


## Une lanterne de 28 cm, posée sur son origine.
static func _lanterne(lot: Fab.Lot, t: Transform3D) -> void:
	var fer := Fab.simple("lanterne_pe", Color("#3b3a37"), 0.5, 0.5)
	lot.cylindre(0.065, 0.03, t * Fab.t_pos(Vector3(0, 0.015, 0)), fer, 10)
	lot.cylindre(0.045, 0.13, t * Fab.t_pos(Vector3(0, 0.095, 0)), Fab.emissif("verre_lanterne_pe", Color("#ffc773"), 1.1), 10)
	lot.cylindre(0.06, 0.03, t * Fab.t_pos(Vector3(0, 0.175, 0)), fer, 10)
	for x in [-0.055, 0.055]:
		lot.boite(Vector3(0.008, 0.2, 0.008), t * Fab.t_pos(Vector3(x, 0.19, 0)), fer)
	lot.boite(Vector3(0.118, 0.008, 0.008), t * Fab.t_pos(Vector3(0, 0.29, 0)), fer)


func choisir_sortie(i: int) -> void:
	if lieu.faits.has("E73"):
		return
	sortie = -1 if sortie == i else i
	_fait("Sortie_%d" % i)


# =========================================================================
# E74 : les balises
# =========================================================================

const CARTE := Vector3(-0.44, 0.45, 0.0)
const ECHELLE_CARTE := 0.0385


static func _sur_carte(q: Vector2) -> Vector3:
	var c := (Perimetre.ZONES["bois"] as Rect2).get_center()
	return CARTE + Vector3(q.x - c.x, -(q.y - c.y), 0) * ECHELLE_CARTE


func _e74() -> void:
	var face := _poste("E74")
	var lot := _lot("E74")
	lot.boite(Vector3(0.82, 0.82, 0.006), face * Fab.t_pos(CARTE + Vector3(0, 0, 0.002)), _eclaire("carte_bois_pe", Color("#d9c79c")))
	_ecrire(face, "ENTRÉE", _sur_carte(Vector2(256, 7.2)) + Vector3(0, 0, 0.007), 30, 0.0, ROUGE)
	_ecrire(face, "TU ES ICI", _sur_carte(Vector2(260.0, -11.2)) + Vector3(0, 0, 0.007), 30, 0.0, ROUGE)
	_ecrire(face, "L'ÉTANG", _sur_carte(Vector2(266.2, -4.0)) + Vector3(0, 0, 0.007), 28)
	_trace = _noeud(face)
	for n in BALISES:
		var k: int = n
		_touche("Balise_%d" % n, str(n), face * Fab.t_pos(_sur_carte(BALISES[n]) + Vector3(0, 0, 0.016)), Vector2(0.09, 0.09), func(): tracer(k), Color("#f4efe0"), 52).nom = "Passer par le bouleau %d" % n
	_ecrire(face, "TON CHEMIN", Vector3(0.5, 0.78, 0.001), 40)
	_textes["Chemin"] = _ecrire(face, "", Vector3(0.5, 0.66, 0.001), 60, 0.84, ROUGE)
	_ecrire(face, "Six bouleaux, du DÉPART à l'ARRIVÉE.\nLes numéros sont sur les arbres.", Vector3(0.5, 0.46, 0.001), 42, 0.9)
	_touche("Effacer_E74", "EFFACER", face * Fab.t_pos(Vector3(0.3, 0.2, 0.012)), Vector2(0.34, 0.085), effacer_chemin)
	_valider_touche("E74", face * Fab.t_pos(Vector3(0.7, 0.2, 0.012)))
	for n in BALISES:
		_balise(n)


## La marque d'un bouleau : son numéro des quatre côtés, et une flèche de bois vers l'arbre suivant.
func _balise(n: int) -> void:
	var q: Vector2 = BALISES[n]
	var lot := _lot("E74")
	var pied := Fab.t_pos(Vector3(q.x, 0, q.y))
	var blanc := _eclaire("balise_blanche", Color("#f4f0e2"))
	lot.cylindre(0.23, 0.26, pied * Fab.t_pos(Vector3(0, 1.98, 0)), blanc, 14)
	for a in 4:
		_ecrire(pied * Fab.t_pos(Vector3.ZERO, Vector3(0, a * 90.0, 0)), str(n), Vector3(0, 1.98, 0.236), 190)
	var rang := SENTIER.find(n)
	if rang < 0:
		# Une croix : mauvaise direction, comme sur les vrais sentiers.
		for a in 4:
			for s in [-45.0, 45.0]:
				lot.boite(Vector3(0.34, 0.06, 0.012), pied * Fab.t_pos(Vector3.ZERO, Vector3(0, a * 90.0, 0)) * Fab.t_pos(Vector3(0, 1.62, 0.235), Vector3(0, 0, s)), Fab.simple("marque_ct", ROUGE, 0.6))
		return
	if rang == 0 or rang == SENTIER.size() - 1:
		for a in 4:
			_ecrire(pied * Fab.t_pos(Vector3.ZERO, Vector3(0, a * 90.0, 0)), "DÉPART" if rang == 0 else "ARRIVÉE", Vector3(0, 2.2, 0.236), 84, 0.0, ROUGE)
	if rang == SENTIER.size() - 1:
		return
	var vers: Vector2 = BALISES[SENTIER[rang + 1]] - q
	var t := pied * Fab.t_pos(Vector3(0, 1.62, 0), Vector3(0, angle_fleche(vers), 0))
	lieu.decor.poser("bois", "PeFleche", t * Fab.t_pos(Vector3(0.2, 0, 0)), false, Perimetre.DISTANCE_PETITS)
	# Deux traits jaunes sur la flèche, des deux côtés : elle se voit de loin.
	for z in [-0.018, 0.018]:
		lot.boite(Vector3(0.86, 0.17, 0.003), t * Fab.t_pos(Vector3(0.66, 0, z * 0.95)), _eclaire("balise_blanche", Color("#f4f0e2")))
		for x in [0.62, 0.74]:
			lot.boite(Vector3(0.06, 0.18, 0.004), t * Fab.t_pos(Vector3(x, 0, z)), Fab.simple("balise_jaune", Color("#e2b52c"), 0.7))


## L'angle (autour de Y) qui tourne le modèle de flèche, dessiné vers +X, dans cette direction du sol.
static func angle_fleche(vers: Vector2) -> float:
	return rad_to_deg(atan2(-vers.y, vers.x))


## Ajoute un bouleau au chemin ; appuyer sur le dernier l'enlève.
func tracer(n: int) -> void:
	if lieu.faits.has("E74"):
		return
	if not chemin.is_empty() and chemin[-1] == n:
		chemin.pop_back()
	elif chemin.has(n):
		Jeu.dire("Le bouleau %d est déjà sur ton chemin." % n, 2.5)
		return
	else:
		chemin.append(n)
	_fait("Balise_%d" % n)


func effacer_chemin() -> void:
	if lieu.faits.has("E74"):
		return
	chemin = []
	_fait("Effacer_E74")


func _montrer_chemin() -> void:
	(_textes["Chemin"] as Label3D).text = "aucun arbre" if chemin.is_empty() else " · ".join(chemin.map(func(n): return str(int(n))))
	_vider(_trace)
	for i in chemin.size() - 1:
		var a := _sur_carte(BALISES[chemin[i]])
		var b := _sur_carte(BALISES[chemin[i + 1]])
		Fab.boite(_trace, Vector3(a.distance_to(b), 0.014, 0.004), (a + b) / 2 + Vector3(0, 0, 0.008), Fab.simple("marque_ct", ROUGE, 0.6), Vector3(0, 0, rad_to_deg(Vector2(b.x - a.x, b.y - a.y).angle())))


# =========================================================================
# E75 : la passerelle et l'eau de l'étang
# =========================================================================

const JAUGE := Vector3(0.79, 0.18, 0.0)
const H_JAUGE := 0.56


func _e75() -> void:
	var face := _poste("E75")
	for i in VANNES.size():
		var k := i
		var nom := "Vanne_%d" % i
		var pos := Vector3(-0.79 + i * 0.31, 0.53, 0.012)
		var b := _touche(nom, "", face * Fab.t_pos(pos), Vector2(0.29, 0.36), func(): tourner(k), Color("#dfe6e2"), 48)
		(_textes[nom] as Label3D).position.y = -0.13
		Fab.texte(b, VANNES[i][0], Vector3(0, 0.145, 0.0135), 48, 0.001)
		b.nom = "Tourner la vanne " + str(VANNES[i][0]).to_lower()
		# La roue : un cercle, une barre qui dit « ouvert » (dans le sens de l'eau) ou « fermé » (en travers).
		var roue := Node3D.new()
		roue.position = Vector3(0, 0.02, 0.02)
		b.add_child(roue)
		var fer := Fab.simple("roue_pe", Color("#8a2f24"), 0.5, 0.3)
		for j in 12:
			Fab.boite(roue, Vector3(0.045, 0.016, 0.016), Vector3(sin(j * PI / 6), cos(j * PI / 6), 0) * 0.08, fer, Vector3(0, 0, -j * 30.0))
		Fab.boite(roue, Vector3(0.15, 0.022, 0.014), Vector3.ZERO, fer)
		_roues.append(roue)
	# L'échelle, répétée au poste : le niveau, et le trait rouge à atteindre.
	var lot := _lot("E75")
	lot.boite(Vector3(0.1, H_JAUGE, 0.008), face * Fab.t_pos(JAUGE + Vector3(0, H_JAUGE / 2, 0.003)), _eclaire("jauge_pe", Color("#fbf8ee")))
	for n in range(0, 141, 20):
		lot.boite(Vector3(0.04, 0.006, 0.004), face * Fab.t_pos(JAUGE + Vector3(0.03, n / 140.0 * H_JAUGE, 0.008)), Fab.simple("trait_pe", ENCRE, 0.8))
	lot.boite(Vector3(0.16, 0.014, 0.01), face * Fab.t_pos(JAUGE + Vector3(0, NIVEAU_VOULU / 140.0 * H_JAUGE, 0.008)), Fab.simple("marque_ct", ROUGE, 0.6))
	_ecrire(face, "40", JAUGE + Vector3(0.115, NIVEAU_VOULU / 140.0 * H_JAUGE, 0.001), 40, 0.0, ROUGE)
	_curseur = _noeud(face)
	Fab.boite(_curseur, Vector3(0.07, 0.02, 0.012), Vector3(-0.06, 0, 0.012), Fab.simple("eau_jauge", Color("#2f6f9a"), 0.4))
	_textes["Niveau"] = _ecrire(face, "", Vector3(-0.44, 0.19, 0.001), 60)
	_valider_touche("E75", face * Fab.t_pos(Vector3(0.32, 0.19, 0.012)))
	# Le panneau noyé, au fond, à droite de la plate-forme : l'eau est opaque, on ne le voit qu'au bon niveau.
	var q := Fab.t_pos(Vector3(281.7, -0.52, -3.9), Vector3(0, -90, 0)) * Fab.t_pos(Vector3.ZERO, Vector3(-68, 0, 0))
	lot.boite(Vector3(1.7, 0.6, 0.04), q, _eclaire("panneau_noye", Color("#c9c3a6")))
	for x in [-0.7, 0.7]:
		lot.boite(Vector3(0.08, 1.1, 0.06), q * Fab.t_pos(Vector3(x, -0.35, -0.04)), Fab.simple("portique_bois", Color("#6b5640"), 0.95))
	_ecrire(q, "SORTIE DES TÉMOINS", Vector3(0, 0.02, 0.023), 150, 0.0, Color("#7a1f18"))


func niveau() -> int:
	var n := NIVEAU_PLEIN
	for i in VANNES.size():
		n += int(vannes[i]) * int(VANNES[i][1])
	return n


func tourner(i: int) -> void:
	if lieu.faits.has("E75"):
		return
	vannes[i] = 1 - int(vannes[i])
	_fait("Vanne_%d" % i, "sfx_verrou")


func _montrer_eau() -> void:
	for i in VANNES.size():
		(_textes["Vanne_%d" % i] as Label3D).text = "OUVERTE" if vannes[i] == 1 else "FERMÉE"
		(_roues[i] as Node3D).rotation.z = PI / 2 if vannes[i] == 1 else 0.0
	var n := niveau()
	(_textes["Niveau"] as Label3D).text = "NIVEAU %d · TRAIT ROUGE %d" % [n, NIVEAU_VOULU]
	_curseur.transform = repere("E75") * Fab.t_pos(Vector3(0, BAS, -0.16)) * Fab.t_pos(JAUGE + Vector3(0, n / 140.0 * H_JAUGE, 0))
	lieu.regler_eau(n)


# =========================================================================
# E76 : l'aiguillage
# =========================================================================

func _e76() -> void:
	var face := _poste("E76")
	for i in 4:
		var k := i
		var nom := "Voie_%d" % i
		_touche(nom, VOIES[i], face * Fab.t_pos(Vector3(0, 0.79 - i * 0.155, 0.012)), Vector2(1.86, 0.14), func(): toucher_voie(k), Color("#ddd6c4"), 48).fn_invite = func(_tenu): return _invite_voie(k)
		(_textes[nom] as Label3D).position = Vector3(-0.72, -0.016, 0.0135)
		_marque(nom, Vector2(1.86, 0.14), "SORTIR D'ICI", Vector3(-0.72, 0.045, 0))
		for y in [-0.05, 0.05]:
			Fab.boite(boutons[nom], Vector3(1.38, 0.008, 0.004), Vector3(0.2, y, 0.013), Fab.simple("rail_pe", Color("#7b7672"), 0.5, 0.4))
	_rames = _noeud(face)
	_touche("Remettre", "REMETTRE EN PLACE", face * Fab.t_pos(Vector3(-0.35, 0.16, 0.012)), Vector2(0.56, 0.085), remettre_wagons)
	_valider_touche("E76", face * Fab.t_pos(Vector3(0.35, 0.16, 0.012)))
	_feuille("N103", "voie", Fab.t_pos(Vector3(253.2, 1.75, 29.66), Vector3(0, 180, 0)), Vector2(0.9, 0.5), "RÈGLE N° 2\nLe LAIT entre en premier.\nPassé 6 h 12, il devient fromage.", 60)
	_feuille("N104", "voie", Fab.t_pos(Vector3(265.0, 1.5, 31.0), Vector3(0, -90, 0)), Vector2(0.9, 0.5), "RÈGLE N° 3\nLe COURRIER passe avant\nle CHARBON.", 68)
	for z in [-0.35, 0.35]:
		_lot("E76").boite(Vector3(0.05, 1.7, 0.05), Fab.t_pos(Vector3(265.05, 0.85, 31.0 + z)), Fab.simple("portique_bois", Color("#6b5640"), 0.95))
	# Le feu vert du signal, éteint tant que les wagons ne sont pas à la halte.
	_feu = _noeud(Fab.t_pos(Vector3(262.56, 4.03, 33.64)))
	Fab.cylindre(_feu, 0.065, 0.03, Vector3.ZERO, Fab.emissif("feu_vert_pe", Color("#4fe07a"), 3.0), Vector3(90, 0, 0), 14)


func _invite_voie(i: int) -> String:
	if voie < 0:
		return "Sortir un wagon : " + str(VOIES[i]).to_lower()
	return "Laisser le wagon" if voie == i else "Envoyer le wagon : " + str(VOIES[i]).to_lower()


## Premier appui : la voie d'où sort le wagon de tête. Deuxième appui : la voie où il va.
func toucher_voie(i: int) -> void:
	if lieu.faits.has("E76"):
		return
	var nom := "Voie_%d" % i
	if voie < 0:
		if i == 3:
			Jeu.dire("Un wagon arrivé à la halte ne repart pas.", 2.5)
		elif (voies[i] as Array).is_empty():
			Jeu.dire("Il n'y a pas de wagon ici.", 2.5)
		else:
			voie = i
			_fait(nom)
		return
	if i == voie:
		voie = -1
		_fait(nom)
	elif i == 0:
		Jeu.dire("On ne recule pas vers le départ. REMETTRE EN PLACE, si besoin.", 3.0)
	elif i != 3 and (voies[i] as Array).size() >= PLACES_GARAGE:
		Jeu.dire("Ce garage est plein : deux wagons, pas un de plus.", 3.0)
	else:
		(voies[i] as Array).append((voies[voie] as Array).pop_back())
		voie = -1
		_fait(nom, "sfx_fixation")


func remettre_wagons() -> void:
	if lieu.faits.has("E76"):
		return
	voies = [DEPART_WAGONS.duplicate(), [], [], []]
	voie = -1
	_fait("Remettre")


func _montrer_wagons() -> void:
	_vider(_rames)
	for i in 4:
		(_marques["Voie_%d" % i] as Node3D).visible = voie == i
		var v: Array = voies[i]
		for k in v.size():
			# À droite, le wagon de tête : le premier arrivé à la halte, le dernier entré ailleurs.
			var place: int = k if i == 3 else v.size() - 1 - k
			var pos := Vector3(0.74 - place * 0.325, 0.79 - i * 0.155, 0.034)
			var nom: String = v[k]
			Fab.boite(_rames, Vector3(0.3, 0.085, 0.02), pos, Fab.simple("wagon_pe_" + nom, WAGONS[nom], 0.7))
			for x in [-0.09, 0.09]:
				Fab.cylindre(_rames, 0.02, 0.014, pos + Vector3(x, -0.045, 0.002), Fab.simple("trait_pe", ENCRE, 0.8), Vector3(90, 0, 0), 10)
			Fab.texte(_rames, nom, pos + Vector3(0, 0.003, 0.0115), 48, 0.001, Vector3.ZERO, Color("#f6f0dc") if nom in ["CHARBON", "VIDE"] else ENCRE)
	for g in _rames.get_children():
		(g as GeometryInstance3D).visibility_range_end = VUE
	_feu.visible = lieu.faits.has("E76")


# =========================================================================
# E77 : l'horloge arrêtée
# =========================================================================

const CADRAN := Vector3(-0.5, 0.45, 0.0)


func _e77() -> void:
	var face := _poste("E77")
	var lot := _lot("E77")
	var rond := Vector3(90, 0, 0)
	lot.cylindre(0.33, 0.02, face * Fab.t_pos(CADRAN + Vector3(0, 0, 0.004), rond), Fab.simple("poste_bord_pe_E77", Perimetre.BORNES["E77"]["bord"], 0.8), 36)
	lot.cylindre(0.3, 0.02, face * Fab.t_pos(CADRAN + Vector3(0, 0, 0.007), rond), _eclaire("jauge_pe", Color("#fbf8ee")), 36)
	for i in 12:
		var a := i * PI / 6
		_ecrire(face, str(12 if i == 0 else i), CADRAN + Vector3(sin(a), cos(a), 0) * 0.25 + Vector3(0, 0, 0.0185), 44)
	for d in [[0.15, 0.022], [0.22, 0.014]]:
		var n := _noeud(face * Fab.t_pos(CADRAN + Vector3(0, 0, 0.022 + 0.004 * _aiguilles.size())))
		Fab.boite(n, Vector3(d[1], d[0], 0.004), Vector3(0, d[0] / 2 - 0.02, 0), Fab.simple("trait_pe", ENCRE, 0.8))
		n.set_meta("base", n.transform)
		_aiguilles.append(n)
	_ecrire(face, "L'HEURE DE L'ASILE", Vector3(0.42, 0.72, 0.001), 40)
	_textes["Heure"] = _ecrire(face, "", Vector3(0.42, 0.61, 0.001), 110, 0.0, ROUGE)
	for d in [["Moins10", "- 10 min", Vector2(0.2, 0.46), -10], ["Plus10", "+ 10 min", Vector2(0.64, 0.46), 10], ["Moins1", "- 1 min", Vector2(0.2, 0.34), -1], ["Plus1", "+ 1 min", Vector2(0.64, 0.34), 1]]:
		var n: int = d[3]
		var nom: String = d[0]
		_touche(nom, d[1], face * Fab.t_pos(Vector3(d[2].x, d[2].y, 0.012)), Vector2(0.38, 0.1), func(): avancer(n, nom), TOUCHE, 60)
	_valider_touche("E77", face * Fab.t_pos(Vector3(0.42, 0.17, 0.012)))
	_feuille("N105", "halte", Fab.t_pos(Vector3(274.0, 1.14, 24.12)), Vector2(0.72, 0.56), "HEURE DE L'ASILE\nL'établissement vit\n17 minutes en avance\nsur le village.", 58)
	_feuille("N106", "halte", Fab.t_pos(Vector3(282.0, 1.5, 29.07), Vector3(0, 180, 0)), Vector2(0.62, 0.42), "HEURE DU VILLAGE\nArrêtée au passage\ndu car.", 56)


func avancer(n: int, nom: String) -> void:
	if lieu.faits.has("E77"):
		return
	minutes = posmod(minutes + n, 720)
	_fait(nom)


func _montrer_heure() -> void:
	(_textes["Heure"] as Label3D).text = "%d h %02d" % [minutes / 60, minutes % 60]
	for i in 2:
		var tour := minutes / (720.0 if i == 0 else 60.0) * TAU
		(_aiguilles[i] as Node3D).transform = (_aiguilles[i] as Node3D).get_meta("base") * Transform3D(Basis(Vector3.BACK, -tour), Vector3.ZERO)


# =========================================================================
# E78 : les cinq pommiers
# =========================================================================

func _e78() -> void:
	var face := _poste("E78")
	var t := repere("E78")
	_ecrire(face, "Chaque étiquette dit où pousse son arbre.\nPrends-la, lis-la, accroche-la au piquet de l'arbre.\n\nCinq arbres au verger, quatre sur la liste.\nNe pas demander d'explication au cinquième.", Vector3(0, 0.44, 0.001), 54, 1.9)
	_valider_touche("E78", face * Fab.t_pos(Vector3(0, 0.12, 0.012)))
	var i := 0
	for id in ETIQUETTES:
		_piece(id, t * Fab.t_pos(Vector3(-0.66 + i * 0.44, H_TABLETTE + 0.008, 0.09)))
		i += 1
	for k in POMMIERS.size():
		_case("E78_%d" % (k + 1), piquet(k), k + 1)
	# L'entaille du cinquième.
	_feuille("N107", "verger", piquet(4) * Fab.t_pos(Vector3(0, 0.27, 0)), Vector2(0.3, 0.16), "5", 130)


## Le piquet planté devant un pommier, tourné vers le milieu du verger ; repère de son ardoise.
static func piquet(k: int) -> Transform3D:
	var q: Vector2 = POMMIERS[k]
	var vers := (Vector2(278.2, 14.6) - q).normalized()
	var p := q + vers * 0.55
	return Fab.t_pos(Vector3(p.x, 1.25, p.y), Vector3(0, rad_to_deg(atan2(vers.x, vers.y)), 0))


func _piece(id: String, t: Transform3D) -> void:
	var o := Objet.new()
	o.id_objet = id
	o.nom = "L'étiquette « %s »" % ETIQUETTES[id][0]
	o.name = id
	o.essentiel = true
	o.matiere = "carton"
	o.mass = 0.15
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = TAILLE_ETIQUETTE
	cs.shape = b
	o.add_child(cs)
	var dessin := Node3D.new()
	dessin.transform = Fab.t_pos(Vector3.ZERO, Vector3(-90, 0, 0))
	o.add_child(dessin)
	_apparence(dessin, id)
	lieu.objets_noeud.add_child(o)
	o.global_transform = t
	o.ancre_secours = t
	pieces[id] = o


## Le dessin d'une étiquette, face vers +Z : le même en main et sur son piquet.
static func _apparence(n: Node3D, id: String) -> void:
	var t := TAILLE_ETIQUETTE
	Fab.boite(n, Vector3(t.x, t.z, t.y), Vector3.ZERO, _eclaire("etiquette_pe", Color("#f3e7bd")))
	Fab.texte(n, ETIQUETTES[id][0], Vector3(0, 0.05, t.y / 2 + 0.001), 42, 0.0009, Vector3.ZERO, Color("#7a2a22"))
	Fab.texte(n, ETIQUETTES[id][1], Vector3(0, -0.025, t.y / 2 + 0.001), 36, 0.0008)


func _case(id: String, t: Transform3D, numero: int) -> void:
	var lot := _lot("E78")
	var bois := Fab.simple("portique_bois", Color("#6b5640"), 0.95)
	lot.boite(Vector3(0.05, 1.42, 0.03), t * Fab.t_pos(Vector3(0, -0.55, -0.03)), bois)
	var b := _bouton("Case_" + id, "Arbre %d" % numero, t, Vector3(0.38, 0.22, 0.05))
	Fab.boite(b, Vector3(0.38, 0.22, 0.012), Vector3.ZERO, Fab.simple("fond_piquet_pe", Color("#8a7350"), 0.9))
	b.add_to_group("reception")
	b.point_reception = Vector3(0, 0, 0.04)
	b.rayon_reception = 0.16
	b.condition_recevoir = func(o): return _accepte(o) and not contenu.has(id)
	b.sur_recevoir = func(o): placer(id, o)
	b.fn_invite = func(tenu):
		if _accepte(tenu):
			return "%s %s" % ["Échanger avec" if contenu.has(id) else "Accrocher", tenu.nom]
		return ("" if lieu.faits.has("E78") else "Reprendre ") + str((pieces[contenu[id]] as Objet).nom) if contenu.has(id) else "Un pommier sans étiquette"
	b.sur_activer = func(tenu):
		if lieu.faits.has("E78"):
			Jeu.dire("C'est déjà validé.", 2.0)
		elif _accepte(tenu):
			placer(id, tenu)
		elif contenu.has(id):
			retirer(id)
		else:
			Jeu.dire("Ce piquet attend une étiquette. Elles sont sur le bureau du verger.", 3.0)


func _accepte(o: Objet) -> bool:
	return o != null and pieces.has(o.id_objet) and not lieu.faits.has("E78")


## Une étiquette sur un piquet, juste ou non : elle y reste. Celle qui y était revient au bureau.
func placer(id: String, o: Objet, avec_son := true) -> bool:
	if not _accepte(o) or o.consomme:
		return false
	if contenu.has(id):
		_rendre(id)
	contenu[id] = o.id_objet
	o.consommer()
	_montrer_case(id)
	if avec_son:
		_clic("Case_" + id, "sfx_fixation")
		enregistrer()
	return true


func retirer(id: String) -> bool:
	if not contenu.has(id) or lieu.faits.has("E78"):
		return false
	var o: Objet = pieces[contenu[id]]
	_rendre(id)
	_clic("Case_" + id)
	Jeu.dire("%s est de retour sur le bureau." % o.nom, 2.5)
	enregistrer()
	return true


func _rendre(id: String) -> void:
	var o: Objet = pieces[contenu[id]]
	contenu.erase(id)
	_montrer_case(id)
	o.consomme = false
	o.activer_objet(true)
	o.recuperer()


func _montrer_case(id: String) -> void:
	if _visuels.has(id):
		(_visuels[id] as Node).queue_free()
		_visuels.erase(id)
	if not contenu.has(id):
		return
	var v := Node3D.new()
	v.position = Vector3(0, 0, 0.014)
	_apparence(v, contenu[id])
	boutons["Case_" + id].add_child(v)
	_visuels[id] = v


# =========================================================================
# E79 : la longue-vue
# =========================================================================

const IMAGE := Vector3(-0.47, 0.5, 0.0)


func _e79() -> void:
	var face := _poste("E79")
	# L'oculaire : une petite image du vrai paysage, refaite seulement quand on tourne la longue-vue.
	_oculaire = SubViewport.new()
	_oculaire.name = "Oculaire"
	_oculaire.size = Vector2i(256, 256) if Jeu.mobile else Vector2i(448, 448)
	_oculaire.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_oculaire.positional_shadow_atlas_size = 0
	add_child(_oculaire)
	_camera = Camera3D.new()
	_camera.far = 500.0
	_camera.near = 0.3
	_oculaire.add_child(_camera)
	var ecran := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.62, 0.62)
	ecran.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = _oculaire.get_texture()
	ecran.material_override = m
	ecran.transform = face * Fab.t_pos(IMAGE + Vector3(0, 0, 0.012))
	ecran.visibility_range_end = VUE
	lieu.add_child(ecran)
	var lot := _lot("E79")
	lot.boite(Vector3(0.68, 0.68, 0.01), face * Fab.t_pos(IMAGE + Vector3(0, 0, 0.004)), Fab.simple("trait_pe", ENCRE, 0.8))
	_touche("Tourner_g", "GAUCHE", face * Fab.t_pos(Vector3(-0.71, 0.09, 0.012)), Vector2(0.24, 0.09), func(): viser(-1), TOUCHE, 40).nom = "Tourner la longue-vue vers la gauche"
	_touche("Tourner_d", "DROITE", face * Fab.t_pos(Vector3(-0.23, 0.09, 0.012)), Vector2(0.24, 0.09), func(): viser(1), TOUCHE, 40).nom = "Tourner la longue-vue vers la droite"
	_textes["Cap"] = _ecrire(face, "", Vector3(-0.47, 0.09, 0.001), 50, 0.0, ROUGE)
	for i in 3:
		var k := i
		var nom := "Repere_%d" % i
		_touche(nom, "", face * Fab.t_pos(Vector3(0.44, 0.72 - i * 0.17, 0.012)), Vector2(0.88, 0.145), func(): noter(k), Color("#efe8d2"), 54).fn_invite = func(_tenu): return "Noter cette direction pour « %s »" % str(REPERES[k][0]).to_lower()
	_valider_touche("E79", face * Fab.t_pos(Vector3(0.44, 0.13, 0.012)))
	# Les quatre points cardinaux, sur la table d'orientation.
	for d in [["N", 0.0], ["E", -90.0], ["S", 180.0], ["O", 90.0]]:
		_ecrire(Fab.t_pos(Vector3(294.4, 0.896, 19.2), Vector3(0, d[1], 0)) * Fab.t_pos(Vector3(0, 0, -0.42), Vector3(-90, 0, 0)), d[0], Vector3.ZERO, 110)


## La direction regardée, au sol, pour un des douze crans.
static func direction(c: int) -> Vector3:
	var a := c * PI / 6
	return Vector3(sin(a), 0, -cos(a))


func viser(sens: int) -> void:
	if lieu.faits.has("E79"):
		return
	cap = posmod(cap + sens, 12)
	_fait("Tourner_d" if sens > 0 else "Tourner_g")


## La direction visée pour une phrase ; appuyer deux fois au même endroit l'efface.
func noter(i: int) -> void:
	if lieu.faits.has("E79"):
		return
	reperes[i] = -1 if reperes[i] == cap else cap
	_fait("Repere_%d" % i)


func _montrer_vue() -> void:
	(_textes["Cap"] as Label3D).text = CAPS[cap]
	for i in 3:
		(_textes["Repere_%d" % i] as Label3D).text = "« %s »\n%s" % [REPERES[i][0], "à trouver" if reperes[i] < 0 else "noté : " + CAPS[reperes[i]]]
	if _cap_vu == cap or not lieu.is_inside_tree():
		return
	_cap_vu = cap
	var cible: Vector3 = VISEES[cap][0] if VISEES.has(cap) else OEIL + direction(cap) * 60.0 - Vector3(0, 1.5, 0)
	_camera.fov = VISEES[cap][1] if VISEES.has(cap) else 24.0
	_camera.look_at_from_position(OEIL, cible)
	_oculaire.render_target_update_mode = SubViewport.UPDATE_ONCE


## Le joueur arrive au belvédère : l'image est refaite, le décor autour a pu changer.
func rafraichir_vue() -> void:
	_cap_vu = -1
	_montrer_vue()


# =========================================================================
# E80 : la dernière barrière
# =========================================================================

func _e80() -> void:
	var face := _poste("E80")
	_ecrire(face, "La SIRÈNE surveille le moteur : s'il tourne, elle hurle.\nLa LAMPE surveille le téléphone : s'il se tait, elle clignote vers l'asile.", Vector3(0, 0.71, 0.001), 48, 2.0)
	_ecrire(face, "Le reste du règlement est affiché sur la guérite et sur le projecteur.", Vector3(0, 0.575, 0.001), 44, 2.0, ROUGE)
	var i := 0
	for a in GARDIENS:
		var nom: String = a
		_touche("Appareil_" + nom, "", face * Fab.t_pos(Vector3(-0.78 + i * 0.39, 0.4, 0.012)), Vector2(0.36, 0.2), func(): couper(nom), Color("#d5dce2"), 50).nom = "Ajouter : " + ("lancer le moteur" if nom == "MOTEUR" else "couper " + nom.to_lower())
		i += 1
	_touche("Effacer_E80", "EFFACER", face * Fab.t_pos(Vector3(-0.35, 0.14, 0.012)), Vector2(0.34, 0.085), effacer_ordre)
	_valider_touche("E80", face * Fab.t_pos(Vector3(0.35, 0.14, 0.012)), "LEVER")
	_feuille("N108", "barriere", Fab.t_pos(Vector3(304.9, 1.75, 11.34)), Vector2(1.15, 0.62), "RÈGLEMENT, SUITE\nLe TÉLÉPHONE surveille la sirène : si on la coupe, il appelle.\nLe PROJECTEUR surveille la lampe : si elle s'éteint, il cherche quelqu'un.", 54)
	_feuille("N109", "barriere", Fab.t_pos(Vector3(303.0, 1.5, 19.92), Vector3(0, 180, 0)), Vector2(0.76, 0.5), "RÈGLEMENT, FIN\nPersonne ne surveille\nle PROJECTEUR.", 58)


## Ajoute un appareil à l'ordre ; appuyer sur le dernier l'enlève.
func couper(nom: String) -> void:
	if lieu.faits.has("E80"):
		return
	if not ordre.is_empty() and ordre[-1] == nom:
		ordre.pop_back()
	elif ordre.has(nom):
		Jeu.dire("%s : déjà en numéro %d. EFFACER pour recommencer." % [nom, ordre.find(nom) + 1], 3.0)
		return
	else:
		ordre.append(nom)
	_fait("Appareil_" + nom)


func effacer_ordre() -> void:
	if lieu.faits.has("E80"):
		return
	ordre = []
	_fait("Effacer_E80")


func _montrer_ordre() -> void:
	for a in GARDIENS:
		var n := ordre.find(a)
		(_textes["Appareil_" + str(a)] as Label3D).text = "%s\n%s" % [a, "-" if n < 0 else "N° %d" % (n + 1)]
	lieu.eteindre_projecteur(lieu.faits.has("E80"))


# =========================================================================
# L'abribus : ce que l'autre personne a laissé
# =========================================================================

func _abribus() -> void:
	var lot: Fab.Lot = lieu.lots["route"]
	var gomme := Fab.simple("botte_pe", Color("#2f3b2c"), 0.5)
	for z in [15.35, 15.49]:
		lot.cylindre(0.05, 0.36, Fab.t_pos(Vector3(326.12, 0.19, z)), gomme, 9)
		lot.boite(Vector3(0.25, 0.09, 0.095), Fab.t_pos(Vector3(326.04, 0.045, z)), gomme)
	_lanterne(lot, Fab.t_pos(Vector3(326.08, 0.0, 15.75)))


# =========================================================================
# Le courrier du quai (campagne, v80)
# =========================================================================

## Une boîte aux lettres près de la porte du sas, et la lettre qui en dépasse. Rien si aucun choix
## n'a été fait au centre de contrôle.
func _poser_courrier(c: String) -> void:
	if c == "" or courrier != "":
		return
	courrier = c
	var t := Fab.t_pos(Vector3(236.13, 1.36, 12.5), Vector3(0, 90, 0))
	var b := _bouton("Courrier", "Lire le courrier", t * Fab.t_pos(Vector3(0, 0.05, 0.1)), Vector3(0.42, 0.56, 0.16))
	Fab.boite(b, Vector3(0.36, 0.34, 0.14), Vector3(0, -0.07, -0.02), Fab.simple("boite_lettres", Color("#c9a53a"), 0.5, 0.2))
	Fab.boite(b, Vector3(0.38, 0.03, 0.17), Vector3(0, 0.11, -0.01), Fab.simple("boite_lettres_toit", Color("#8a6d22"), 0.5, 0.2))
	Fab.boite(b, Vector3(0.24, 0.17, 0.006), Vector3(0.02, 0.16, 0.02), _papier(), Vector3(0, 0, -7))
	Fab.texte(b, "COURRIER\nSORTANT", Vector3(0, -0.06, 0.0515), 48, 0.001)
	Fab.texte(b, "T-06", Vector3(0.02, 0.19, 0.0245), 34, 0.001, Vector3(0, 0, -7), ROUGE)
	for g in b.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).visibility_range_end = VUE
	b.sur_activer = func(_tenu): lire_courrier()


func lire_courrier() -> void:
	if courrier == "":
		return
	var texte: String = DonneesPerimetre.COURRIER[courrier][0]
	if not Jeu.a_note(DonneesPerimetre.ID_COURRIER):
		Jeu.ajouter_note(DonneesPerimetre.ID_COURRIER, DonneesPerimetre.TITRE_COURRIER, texte)
		enregistrer()
	Sons.jouer("sfx_papier", (boutons["Courrier"] as Node3D).global_position, -8.0)
	Jeu.lire(DonneesPerimetre.TITRE_COURRIER, texte)


# =========================================================================
# État visible
# =========================================================================

func _montrer() -> void:
	for i in SORTIES.size():
		(_marques["Sortie_%d" % i] as Node3D).visible = sortie == i
	_montrer_chemin()
	_montrer_eau()
	_montrer_wagons()
	_montrer_heure()
	_montrer_vue()
	_montrer_ordre()


const NOTE_FINALE := {"E73": "C101", "E74": "C102", "E75": "C103", "E77": "C104", "E78": "C105"}


## Une étape faite montre sa réponse et n'en bouge plus.
func figer(etape: String) -> void:
	match etape:
		"E73":
			sortie = BONNE_SORTIE
		"E74":
			chemin = SENTIER.duplicate()
		"E75":
			vannes = [1, 0, 1, 1, 0]
		"E76":
			voies = [[], [], [], ARRIVEE.duplicate()]
			voie = -1
		"E77":
			minutes = HEURE_CAR + AVANCE
		"E78":
			# D'abord les étiquettes mal placées, rendues ; ensuite les bonnes. Aucune ne peut disparaître.
			for id in contenu.keys():
				if BONNES.get(id, "") != contenu[id]:
					_rendre(id)
			for id in BONNES:
				if not contenu.has(id):
					contenu[id] = BONNES[id]
					(pieces[contenu[id]] as Objet).consommer()
				_montrer_case(id)
		"E79":
			reperes = REPERES.map(func(r): return r[1])
		"E80":
			ordre = COUPURES.duplicate()
	if NOTE_FINALE.has(etape):
		_ajouter(NOTE_FINALE[etape])
	_montrer()


# =========================================================================
# Aides et fichier de la visite
# =========================================================================

## L'énigme dont l'aide parle : celle du lieu où l'on est si elle est faisable, sinon la prochaine.
func etape_aidee() -> String:
	var possibles := lieu.etapes_possibles()
	var ici := Perimetre.nom_zone(lieu.position_joueur())
	for id in possibles:
		if Perimetre.BORNES[id]["zone"] == ici:
			return id
	return lieu.etape_courante()


func demander_aide() -> String:
	var id := etape_aidee()
	if id == "":
		return "Plus rien à résoudre ici."
	var n := mini(int(aides.get(id, 0)) + 1, 3)
	aides[id] = n
	enregistrer()
	return AIDES[id][n - 1]


func etat() -> Dictionary:
	var d := etat_decor()
	d.merge({"faits": lieu.faits.duplicate(), "duree": lieu.duree, "notes": notes.duplicate(), "aides": aides.duplicate()})
	d["extras"].merge({"preuves": lieu.extras.preuves.duplicate(), "betises": lieu.extras.betises.duplicate()})
	return d


## Ce que seul le décor sait : c'est aussi tout ce que la campagne range pour lui (v80).
func etat_decor() -> Dictionary:
	# Tant que le corps n'est pas suivi (reprise, casque pas encore prêt), on garde l'endroit de reprise.
	var c := lieu.corps_joueur()
	var p := c.global_position if c != null else lieu.depart
	var regard = lieu.cap_depart if c == null else (float(lieu.lire_cap.call()) if lieu.lire_cap.is_valid() else null)
	return {"version": VERSION_ETAT, "visites": lieu.visites.keys(), "pos": [p.x, p.z], "cap": regard, "courrier": courrier,
		"sortie": sortie, "chemin": chemin.duplicate(), "vannes": vannes.duplicate(), "voies": voies.duplicate(true), "minutes": minutes,
		"cases": contenu.duplicate(), "longue_vue": cap, "reperes": reperes.duplicate(), "ordre": ordre.duplicate(), "extras": lieu.extras.etat()}


## Écrit la visite. Faux si rien n'a été écrit ; « echec » dit si c'est une vraie panne.
## Dans la campagne, c'est Jeu qui écrit la partie, avec ses propres essais en cas de panne.
func enregistrer() -> bool:
	_attente = 0.0
	if lieu.campagne:
		if not lieu.chapitre_fini:
			Jeu.demander_sauvegarde()
		return false
	if not persistant or lieu.chapitre_fini or not lieu.is_inside_tree():
		return false
	var avant := echec
	echec = not _ecrire_fichier()
	if echec and not avant:
		Jeu.dire("La visite n'a pas pu être enregistrée. Nouvel essai dans un instant, tu peux continuer.", 5.0)
	elif avant and not echec:
		Jeu.dire("La visite est de nouveau enregistrée.", 3.0)
	return not echec


## Vrai si l'on peut partir sans rien perdre.
func gardee() -> bool:
	return not persistant or lieu.chapitre_fini or enregistrer()


func _ecrire_fichier() -> bool:
	var temp := CHEMIN + ".tmp"
	var f := FileAccess.open(temp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(etat()))
	f.flush()
	var bon := f.get_error() == OK
	f.close()
	return bon and DirAccess.rename_absolute(temp, CHEMIN) == OK


static func effacer() -> void:
	for c in [CHEMIN, CHEMIN + ".tmp"]:
		if FileAccess.file_exists(c):
			DirAccess.remove_absolute(c)


## Relit la visite. Rend vrai si une visite commencée a été retrouvée.
func reprendre() -> bool:
	if not FileAccess.file_exists(CHEMIN):
		return false
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(CHEMIN)) != OK or not j.data is Dictionary:
		return false
	return restaurer(j.data)


static func _entier(v, defaut: int, mini_: int, maxi_: int) -> int:
	return clampi(int(EnigmesPavillon._nombre(v, defaut)), mini_, maxi_)


## Une liste sans double, dont chaque valeur est connue.
static func _connus(v, permis: Array) -> Array:
	var r := []
	for x in EnigmesPavillon._liste(v):
		var y = int(x) if x is float else x
		if permis.any(func(p): return typeof(p) == typeof(y) and p == y) and not r.has(y):
			r.append(y)
	return r


## Une valeur abîmée est ignorée, et une étape n'est reprise que si toutes celles d'avant le sont.
func restaurer(d: Dictionary) -> bool:
	if _entier(d.get("version"), 0, 0, 99) != VERSION_ETAT:
		return false
	for id in _connus(d.get("faits"), ETAPES):
		if lieu.manque(Perimetre.BORNES[id]["si"]) == "":
			lieu.faits.append(id)
	for z in _connus(d.get("visites"), Perimetre.ZONES.keys()):
		lieu.visites[z] = true
	lieu.duree = clampf(EnigmesPavillon._nombre(d.get("duree"), 0.0), 0.0, 360000.0)
	notes = _connus(d.get("notes"), NOTES.keys())
	var lues = d.get("aides")
	if lues is Dictionary:
		for id in lues:
			if AIDES.has(id):
				aides[id] = _entier(lues[id], 0, 0, 3)
	sortie = _entier(d.get("sortie"), -1, -1, SORTIES.size() - 1)
	chemin = _connus(d.get("chemin"), BALISES.keys())
	var v := EnigmesPavillon._liste(d.get("vannes"))
	if v.size() == VANNES.size():
		vannes = v.map(func(x): return _entier(x, 0, 0, 1))
	_restaurer_voies(d.get("voies"))
	minutes = _entier(d.get("minutes"), CADRAN_DEPART, 0, 719)
	cap = _entier(d.get("longue_vue"), 0, 0, 11)
	var r := EnigmesPavillon._liste(d.get("reperes"))
	if r.size() == 3:
		reperes = r.map(func(x): return _entier(x, -1, -1, 11))
	ordre = _connus(d.get("ordre"), GARDIENS.keys())
	var cases = d.get("cases")
	if cases is Dictionary:
		for id in cases:
			var p = cases[id]
			if boutons.has("Case_" + str(id)) and p is String and pieces.has(p) and not contenu.has(id):
				placer(id, pieces[p], false)
	for id in lieu.faits:
		figer(id)
	lieu.remettre_en_etat()
	lieu.extras.restaurer(d.get("extras"))
	if lieu.campagne:
		_poser_courrier(PartiePerimetre.courrier_propre(d.get("courrier", "")))
	_montrer()
	var pos := EnigmesPavillon._liste(d.get("pos"))
	if pos.size() == 2:
		lieu.choisir_reprise(Vector3(EnigmesPavillon._nombre(pos[0], 0), 0, EnigmesPavillon._nombre(pos[1], 0)), EnigmesPavillon._nombre(d.get("cap"), NAN))
	return true


## Les wagons ne sont repris que s'ils y sont tous les quatre, une seule fois, et si les garages tiennent.
func _restaurer_voies(v) -> void:
	var lues := EnigmesPavillon._liste(v)
	if lues.size() != 4:
		return
	var tous := []
	for l in lues:
		tous.append_array(EnigmesPavillon._liste(l))
	if tous.size() != 4 or _connus(tous, WAGONS.keys()).size() != 4 or (lues[1] as Array).size() > PLACES_GARAGE or (lues[2] as Array).size() > PLACES_GARAGE:
		return
	voies = lues.map(func(l): return (l as Array).duplicate())
