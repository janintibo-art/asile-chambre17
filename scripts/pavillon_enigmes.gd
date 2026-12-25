class_name EnigmesPavillon
extends Node
## Chapitre 8 : les énigmes du pavillon condamné (v67), E57 à E63. E64 est le seuil (pavillon.gd).
##
##   E57  la réception : trois activités (forme, couleur, mot) à placer à leur heure, d'après le
##        programme au mur. Le même programme chaque jour.
##   E58  la séance : quatre objets autour de la table, avec deux indices qui se complètent (la
##        photo ne montre que la tasse, la feuille ne donne que l'ordre).
##   E59  l'album : deux comptes rendus ; un seul écart change le sens, les autres sont de forme.
##   E60  les messages : quatre affiches numérotées, un mot repassé à la main sur chacune.
##   E61  la projection : deux scènes montées à part ; l'horloge remet les quatre faits en ordre.
##   E62  le tableau : les conclusions des deux ailes, reliées.
##   E63  la certification : trois affirmations du système, une preuve contre chacune.
##
## Règles communes : une pièce mal placée reste en place, VALIDER dit combien sont justes, rien
## n'est jamais perdu et une erreur ne coûte rien. Une étape faite se fige. Aucun son n'est
## nécessaire, et aucune couleur n'est seule à porter une information.
##
## La visite a son propre fichier (CHEMIN), jamais celui de la campagne. Les pièces posées, les
## réglages, les notes et les aides y sont ; une pièce qui traînait revient à sa place de départ.

const VERSION_ETAT := 1
const ETAPES := ["E57", "E58", "E59", "E60", "E61", "E62", "E63"]

## Cases et pièce juste de chaque énigme à placer. L'identifiant complet est « E57_9H ».
const CASES := {
	"E57": {"9H": "CHANSON", "11H": "JARDIN", "15H": "JEU"},
	"E58": {"1": "LIVRE", "2": "PELOTE", "3": "TASSE", "4": "RADIO"},
	"E60": {"1": "PERSONNE", "2": "NEST", "3": "JAMAIS", "4": "PARTI"},
	"E62": {"VU": "PAGE", "RECOPIE": "OFFICIELLE", "MOMENT": "PROJECTION", "DIT": "MESSAGE"},
}
## Toutes les pièces, leurres compris : nom affiché et taille. Le dessus est vers Y.
const PIECES := {
	"E57_JEU": ["Le jeu", Vector3(0.18, 0.02, 0.18)],
	"E57_CHANSON": ["La chanson", Vector3(0.18, 0.02, 0.18)],
	"E57_JARDIN": ["Le jardin", Vector3(0.18, 0.02, 0.18)],
	"E58_TASSE": ["La tasse", Vector3(0.09, 0.1, 0.09)],
	"E58_RADIO": ["La radio", Vector3(0.18, 0.12, 0.08)],
	"E58_LIVRE": ["Le livre", Vector3(0.14, 0.04, 0.19)],
	"E58_PELOTE": ["La pelote", Vector3(0.11, 0.11, 0.11)],
	"E60_PARTI": ["PARTI", Vector3(0.24, 0.05, 0.1)],
	"E60_TOUT": ["TOUT", Vector3(0.24, 0.05, 0.1)],
	"E60_PERSONNE": ["PERSONNE", Vector3(0.24, 0.05, 0.1)],
	"E60_JAMAIS": ["JAMAIS", Vector3(0.24, 0.05, 0.1)],
	"E60_BIEN": ["BIEN", Vector3(0.24, 0.05, 0.1)],
	"E60_NEST": ["N'EST", Vector3(0.24, 0.05, 0.1)],
	"E62_PROJECTION": ["La projection", Vector3(0.34, 0.012, 0.16)],
	"E62_OFFICIELLE": ["La version officielle", Vector3(0.34, 0.012, 0.16)],
	"E62_MESSAGE": ["Le message des affiches", Vector3(0.34, 0.012, 0.16)],
	"E62_PAGE": ["La page d'origine", Vector3(0.34, 0.012, 0.16)],
}
const NOMS_CASES := {
	"E57_9H": "9 h", "E57_11H": "11 h", "E57_15H": "15 h",
	"E58_1": "place 1", "E58_2": "place 2", "E58_3": "place 3", "E58_4": "place 4",
	"E60_1": "mot 1", "E60_2": "mot 2", "E60_3": "mot 3", "E60_4": "mot 4",
	"E62_VU": "Ce qui a été vu", "E62_RECOPIE": "Ce qui a été recopié",
	"E62_MOMENT": "Le moment où ça change", "E62_DIT": "Ce que quelqu'un veut dire",
}
const CARTES := {"E62_PAGE": "LA PAGE D'ORIGINE\nIls étaient cinq.", "E62_OFFICIELLE": "LA VERSION OFFICIELLE\nIls étaient quatre.",
	"E62_PROJECTION": "LA PROJECTION\nÀ 15 h 20, une chaise s'en va.", "E62_MESSAGE": "LE MESSAGE DES AFFICHES\nPersonne n'est jamais parti."}
## Les cartes du salon arrivent avec la conclusion de leur aile.
const CARTES_SI := {"E62_PAGE": "E59", "E62_OFFICIELLE": "E59", "E62_PROJECTION": "E61", "E62_MESSAGE": "E61"}

## E59 : ligne d'origine, ligne officielle, ce que vaut l'écart.
const LIGNES := [
	["Séance n° 17, à 15 heures", "Séance n° 17, à 15 h 00", "C'est la même heure, écrite autrement."],
	["Lieu : la salle d'activités", "Lieu : salle d'activités", "C'est la même salle. Il manque seulement un petit mot."],
	["Objets : tasse, radio, livre, pelote", "Objets : livre, pelote, radio, tasse", "Ce sont les mêmes objets, rangés par ordre alphabétique."],
	["Présents autour de la table : cinq", "Présents autour de la table : quatre", ""],
	["Fin : tout le monde a applaudi", "Fin : applaudissements de tous", "Cela dit la même chose."],
]
const BONNE_LIGNE := 3

const AFFICHES := [
	{"avant": "Au pavillon,", "mot": "PERSONNE", "apres": "ne s'ennuie.", "pos": Vector3(147.4, 1.6, 20.1), "angle": 0.0},
	{"avant": "La porte", "mot": "N'EST", "apres": "pas fermée.\nElle se repose.", "pos": Vector3(152.0, 1.6, 20.1), "angle": 0.0},
	{"avant": "Ici, on ne dit", "mot": "JAMAIS", "apres": "« encore ».", "pos": Vector3(154.2, 1.6, 20.1), "angle": 0.0},
	{"avant": "Le goûter est", "mot": "PARTI", "apres": "Merci de ne pas\nle suivre.", "pos": Vector3(155.9, 1.6, 22.2), "angle": -90.0},
]

## E61 : les quatre faits, dans l'ordre juste. « scene » : celle où on le voit.
const FAITS := [
	{"court": "CINQ PERSONNES\nS'ASSOIENT", "scene": 0, "heure": "15 h 00", "texte": "Cinq personnes s'assoient autour de la table."},
	{"court": "ON EMPORTE\nUNE CHAISE", "scene": 1, "heure": "15 h 20", "texte": "Quelqu'un en blouse emporte une chaise."},
	{"court": "QUATRE PERSONNES\nAPPLAUDISSENT", "scene": 0, "heure": "15 h 40", "texte": "Quatre personnes applaudissent."},
	{"court": "ON PHOTOGRAPHIE\nLA TABLE", "scene": 1, "heure": "16 h 00", "texte": "On photographie la table, bien rangée."},
]
const NOMS_SCENES := ["LE GOÛTER", "LE RANGEMENT"]
## L'ordre dans lequel une touche fait défiler les faits (-1 : vide).
const DEFILE := [-1, 2, 0, 3, 1]
const DUREE_IMAGE := 5.0
## Le fait qui contredit la version officielle : tout se tait pendant cette image.
const IMAGE_CHAISE := 1

## E63 : ce que dit le système, la preuve qui le contredit, ce qu'il répond.
const TOURS := [
	{"dit": "« Quatre personnes participaient à la séance. Le compte est bon. Il a toujours été bon. »", "preuve": 1,
		"reponse": "« Cinq. La page d'origine est donc plus exacte que nous. C'est noté comme un défaut de la page. »"},
	{"dit": "« La séance s'est déroulée sans aucune interruption. Tout le monde est resté à sa place. »", "preuve": 2,
		"reponse": "« 15 h 20 : une chaise change de service. Nous n'avions pas envisagé que quelqu'un regarde l'horloge. »"},
	{"dit": "« Les résidents sont tous rentrés chez eux. Aucun message n'a été laissé. »", "preuve": 3,
		"reponse": "« Personne n'est jamais parti. Cette phrase n'est pas homologuée. Elle est seulement vraie. »"},
]
const CHOIX := ["D'ACCORD", "LA PAGE\nD'ORIGINE", "LA\nPROJECTION", "LE MESSAGE\nDES AFFICHES"]
const FIN_CERTIF := "« Certification refusée : dossier trop authentique. Félicitations. Le sas de sortie est ouvert, veuillez l'emprunter avec cohérence. »"

## Notes de la visite : elles restent dans le carnet de la visite, jamais dans celui de la partie.
const NOTES := {
	"N81": ["Programme du jour", "9 h : la chanson (rond bleu).\n11 h : le jardin (carré vert).\n15 h : le jeu (triangle ocre).\n\nHier : même programme.\nDemain : même programme."],
	"N82": ["Photo de la séance", "La table vue d'en haut. La tasse est à la place 3. Les trois autres objets sont flous."],
	"N83": ["Feuille de la séance", "On compte les places dans l'ordre 1, 2, 3, 4, puis de nouveau 1.\n\nLa pelote est juste avant la tasse.\nLa radio est juste après la tasse."],
	"N84": ["L'album : page d'origine", ""],
	"N85": ["L'album : version officielle", ""],
	"N86": ["Affiche n° 1", ""], "N87": ["Affiche n° 2", ""], "N88": ["Affiche n° 3", ""], "N89": ["Affiche n° 4", ""],
	"N90": ["Transcription : le goûter", ""], "N91": ["Transcription : le rangement", ""],
	"N92": ["Mot laissé à l'entrée", ""], "N93": ["Mot laissé près de la sortie", ""],
	"C81": ["Conclusion de l'aile nord", "Ils étaient cinq autour de la table. La version officielle n'en garde que quatre."],
	"C82": ["Conclusion de l'aile sud", "Les deux scènes sont un seul après-midi. Entre les cinq qui s'assoient et les quatre qui applaudissent, on a emporté une chaise."],
	"C83": ["Le message des affiches", "Un mot repassé à la main sur chaque affiche : PERSONNE N'EST JAMAIS PARTI. L'encre est celle de T-06."],
}

## Trois niveaux : où regarder, comment faire, la réponse.
const AIDES := {
	"E57": ["Le programme est affiché au mur, près de la porte des activités.", "Chaque heure du programme a une forme et un mot. Mets la même plaque sous la même heure.", "9 h la chanson, 11 h le jardin, 15 h le jeu, puis VALIDER."],
	"E58": ["Il y a une photo au mur et une feuille sur le pupitre. Il faut les deux.", "La photo donne la place de la tasse. La feuille dit ce qui vient juste avant et juste après elle.", "Place 1 le livre, 2 la pelote, 3 la tasse, 4 la radio, puis VALIDER au pupitre."],
	"E59": ["Compare les deux pages ligne par ligne.", "Oublie la façon d'écrire. Cherche la ligne qui ne raconte plus la même chose.", "Marque la quatrième ligne, le nombre de présents, puis CONFIRMER."],
	"E60": ["Quatre affiches sont aux murs de l'atelier. Chacune a un numéro.", "Sur chaque affiche, un mot est repassé à la main. Place les mots dans l'ordre des numéros.", "PERSONNE, N'EST, JAMAIS, PARTI, puis IMPRIMER."],
	"E61": ["Regarde les deux scènes jusqu'au bout.", "Une horloge est visible sur chaque image. Mélange les deux scènes pour suivre les heures.", "Cinq personnes s'assoient, on emporte une chaise, quatre personnes applaudissent, on photographie la table, puis VALIDER."],
	"E62": ["Les cartes viennent des deux ailes. Relis tes conclusions dans le carnet.", "La page d'origine a été vue, la version officielle a été recopiée. L'heure explique le changement.", "En haut : la page d'origine, puis la version officielle. En bas : la projection, puis le message des affiches."],
	"E63": ["Lis ce que le système affirme. Une de tes preuves dit le contraire.", "Le nombre de présents, l'interruption, les départs : chaque phrase a sa preuve.", "Dans l'ordre : la page d'origine, la projection, le message des affiches. CONFIRMER à chaque fois."],
}

## Le fichier de la visite. Les tests en changent.
static var CHEMIN := "user://visite_pavillon.json"

var pavillon: Pavillon
## Vrai dans le jeu seulement : ni les tests ni les images n'écrivent la vraie visite.
var persistant := false
## La dernière écriture a échoué : le joueur est prévenu (v69), et on réessaie toutes les 20 s.
var echec := false
var boutons: Dictionary = {}
var pieces: Dictionary = {}
## Case → pièce posée (« E57_9H » → « E57_CHANSON »).
var contenu: Dictionary = {}
var marque := -1
var ordre: Array = [-1, -1, -1, -1]
var tour := 0
var choix := -1
var notes: Array = []
var aides: Dictionary = {}
var scene := -1
var image := 0
var en_pause := false
var _reste := 0.0
var _visuels: Dictionary = {}
var _textes: Dictionary = {}
var _images: Array = []
var _cadres: Array = []
var _attente := 0.0


func _init(p: Pavillon) -> void:
	pavillon = p
	name = "Enigmes"


func construire() -> void:
	_e57()
	_e58()
	_e59()
	_e60()
	_e61()
	_e62()
	_e63()
	_mots()
	_montrer()


func _process(delta: float) -> void:
	if Jeu.en_pause:
		return
	if scene >= 0 and not en_pause and _reste > 0.0:
		_reste -= delta
		if _reste <= 0.0:
			_image_suivante()
	if persistant and not pavillon.chapitre_fini:
		_attente += delta
		if _attente >= 20.0:
			enregistrer()


# =========================================================================
# Outils de construction
# =========================================================================

static func texte_note(id: String, contexte := ContextePavillon.new()) -> String:
	match id:
		"N92":
			return contexte.entree()
		"N93":
			return contexte.sortie()
		"C83":
			return NOTES[id][1] + ContextePavillon.AFFICHES[contexte.priorite]
		"N84":
			return "\n".join(LIGNES.map(func(l): return l[0]))
		"N85":
			return "\n".join(LIGNES.map(func(l): return l[1]))
		"N86", "N87", "N88", "N89":
			var a: Dictionary = AFFICHES[int(id.substr(1)) - 86]
			return "%s %s %s\n\nLe mot %s est repassé à la main, d'une autre encre." % [a["avant"], a["mot"], str(a["apres"]).replace("\n", " "), a["mot"]]
		"N90", "N91":
			var s := int(id.substr(1)) - 90
			return "\n".join(FAITS.filter(func(f): return f["scene"] == s).map(func(f): return "Horloge %s : %s" % [f["heure"], f["texte"]]))
	return NOTES[id][1]


## Une note lue va au carnet de la visite. Rend vrai si elle est nouvelle.
func noter(id: String) -> bool:
	if notes.has(id):
		return false
	notes.append(id)
	enregistrer()
	return true


func lire(id: String) -> void:
	noter(id)
	Jeu.lire(NOTES[id][0], texte_note(id, pavillon.contexte))


## Repère d'un poste : au sol, face au joueur vers +Z.
static func repere(id: String) -> Transform3D:
	var b: Dictionary = Pavillon.BORNES[id]
	return Fab.t_pos(b["pos"], Vector3(0, float(b["angle"]), 0))


func _bouton(nom: String, invite: String, t: Transform3D, taille: Vector3) -> Bouton:
	var b := Bouton.new()
	b.name = nom
	b.nom = invite
	b.transform = t
	pavillon.add_child(b)
	b.forme_boite(taille)
	boutons[nom] = b
	return b


func _touche(nom: String, texte: String, t: Transform3D, taille: Vector2, action: Callable, couleur := Color("#d8cfae"), police := 30) -> Bouton:
	var b := _bouton(nom, texte.replace("\n", " "), t, Vector3(taille.x, taille.y, 0.04))
	Fab.boite(b, Vector3(taille.x, taille.y, 0.024), Vector3.ZERO, Fab.simple("touche_pav_" + couleur.to_html(false), couleur, 0.6))
	var l := Fab.texte(b, texte, Vector3(0, 0, 0.0135), police, 0.0008)
	l.name = "Texte"
	_textes[nom] = l
	b.sur_activer = func(_tenu): action.call()
	return b


func _ecrire(t: Transform3D, texte: String, pos: Vector3, police: int, largeur := 0.0, couleur := Color("#22241f")) -> Label3D:
	var l := Fab.texte(pavillon, texte, Vector3.ZERO, police, 0.001, Vector3.ZERO, couleur)
	l.transform = t * Fab.t_pos(pos)
	if largeur > 0.0:
		l.width = largeur * 1000.0
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## Une feuille ou un panneau que l'on vise pour le relire en grand ; la note va au carnet.
func _lisible(id: String, t: Transform3D, taille: Vector2) -> void:
	var invite := "Lire : " + str(NOTES[id][0])
	var b := _bouton("Lire_" + id, invite, t, Vector3(taille.x, taille.y, 0.03))
	b.sur_activer = func(_tenu): lire(id)


func _lot(id: String) -> Fab.Lot:
	return pavillon.lots[Pavillon.BORNES[id]["zone"]]


static func _creme() -> StandardMaterial3D:
	return Fab.simple("panneau_maquette", Color("#f0ecdf"), 0.8)


## Le panneau vertical derrière un poste : titre et consigne en haut. Rend le repère de sa face,
## origine au milieu du bas.
func _panneau(id: String, haut := 1.0) -> Transform3D:
	var b: Dictionary = Pavillon.BORNES[id]
	var l: float = b["largeur"]
	var t := repere(id)
	var bas := Pavillon.H_POSTE + 0.06
	_lot(id).boite(Vector3(l, haut, 0.04), t * Fab.t_pos(Vector3(0, bas + haut / 2, -0.24)), _creme())
	for x in [-l / 2 + 0.05, l / 2 - 0.05]:
		_lot(id).boite(Vector3(0.05, 0.1, 0.03), t * Fab.t_pos(Vector3(x, Pavillon.H_POSTE + 0.03, -0.24)), Pavillon.gris())
	Fab.collision(pavillon.monde, Vector3(l, haut, 0.04), (t * Vector3(0, bas + haut / 2, -0.24)), Vector3(0, float(b["angle"]), 0))
	var face := t * Fab.t_pos(Vector3(0, bas, -0.219))
	_ecrire(face, b["titre"], Vector3(0, haut - 0.07, 0), 62)
	_ecrire(face, b["consigne"], Vector3(0, haut - 0.145, 0), 34, l - 0.06)
	return face


# =========================================================================
# Pièces et cases (E57, E58, E60, E62)
# =========================================================================

func _piece(id: String, t: Transform3D) -> void:
	var o := Objet.new()
	o.id_objet = id
	o.nom = PIECES[id][0]
	o.name = id
	o.essentiel = true
	o.matiere = {"E57": "carton", "E60": "plastique", "E62": "papier"}.get(id.left(3), "livre" if id == "E58_LIVRE" else ("tissu" if id == "E58_PELOTE" else "verre" if id == "E58_TASSE" else "plastique"))
	o.mass = 0.15
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = PIECES[id][1]
	cs.shape = b
	o.add_child(cs)
	_apparence(o, id)
	pavillon.objets_noeud.add_child(o)
	o.global_transform = t
	o.ancre_secours = t
	pieces[id] = o


## Le dessin d'une pièce : le même en main et dans sa case.
static func _apparence(n: Node3D, id: String) -> void:
	var taille: Vector3 = PIECES[id][1]
	var dessus := Vector3(-90, 0, 0)
	var y := taille.y / 2 + 0.0012
	match id.left(3):
		"E57":
			Fab.boite(n, taille, Vector3.ZERO, Fab.simple("plaque_activite", Color("#f3efe2"), 0.8))
			_forme(n, id, Vector3(0, taille.y / 2, -0.025), 0.1, false)
			Fab.texte(n, {"E57_CHANSON": "LA CHANSON", "E57_JARDIN": "LE JARDIN", "E57_JEU": "LE JEU"}[id], Vector3(0, y, 0.066), 30, 0.0008, dessus)
		"E58":
			match id:
				"E58_TASSE":
					var bleu := Fab.simple("tasse_seance", Color("#8fb0bd"), 0.4)
					Fab.cylindre(n, 0.042, 0.1, Vector3.ZERO, bleu)
					Fab.cylindre(n, 0.034, 0.002, Vector3(0, 0.0505, 0), Fab.simple("fond_tasse", Color("#4a3020"), 0.5))
					Fab.boite(n, Vector3(0.03, 0.05, 0.012), Vector3(0.052, 0, 0), bleu)
				"E58_RADIO":
					Fab.boite(n, taille, Vector3.ZERO, Fab.simple("radio_seance", Color("#8a5a3c"), 0.6))
					Fab.cylindre(n, 0.036, 0.004, Vector3(-0.04, 0, 0.041), Fab.simple("hp_radio", Color("#2f2a24"), 0.9), Vector3(90, 0, 0))
					Fab.texte(n, "RADIO", Vector3(0.045, 0.02, 0.041), 24, 0.0007, Vector3.ZERO, Color("#f3efe2"))
				"E58_LIVRE":
					Fab.boite(n, taille, Vector3.ZERO, Fab.simple("livre_seance", Color("#a3473f"), 0.8))
					Fab.boite(n, Vector3(0.13, 0.03, 0.185), Vector3(0.007, 0, 0), Fab.m_papier())
					Fab.texte(n, "LIVRE", Vector3(0, y, 0), 34, 0.0008, dessus, Color("#f3efe2"))
				"E58_PELOTE":
					var mi := MeshInstance3D.new()
					var s := SphereMesh.new()
					s.radius = 0.055
					s.height = 0.11
					s.radial_segments = 16
					s.rings = 8
					mi.mesh = s
					mi.material_override = Fab.simple("pelote_seance", Color("#c9a53c"), 0.95)
					n.add_child(mi)
		"E60":
			Fab.boite(n, taille, Vector3.ZERO, Fab.simple("caractere_presse", Color("#4b4f50"), 0.5, 0.4))
			Fab.texte(n, PIECES[id][0], Vector3(0, y, 0), 46, 0.0009, dessus, Color("#f3efe2"))
		"E62":
			Fab.boite(n, taille, Vector3.ZERO, Fab.m_papier())
			var lignes: PackedStringArray = (CARTES[id] as String).split("\n")
			Fab.texte(n, lignes[0], Vector3(0, y, -0.032), 25, 0.0008, dessus)
			Fab.texte(n, lignes[1], Vector3(0, y, 0.03), 24, 0.0008, dessus, Color("#7a2a22"))


## Rond bleu, carré vert, triangle ocre : la forme et la couleur disent la même chose. À plat (axe
## Y) sur une plaque, debout (axe Z) sur un panneau.
static func _forme(n: Node3D, id: String, pos: Vector3, taille: float, debout: bool) -> void:
	var incline := Vector3(90, 0, 0) if debout else Vector3.ZERO
	match id:
		"E57_CHANSON":
			Fab.cylindre(n, taille / 2, 0.004, pos, Fab.simple("forme_chanson", Color("#2f6f9a"), 0.7), incline, 28)
		"E57_JARDIN":
			Fab.boite(n, Vector3(taille * 0.9, 0.004, taille * 0.9), pos, Fab.simple("forme_jardin", Color("#4f8a4a"), 0.7), incline)
		"E57_JEU":
			var mi := MeshInstance3D.new()
			var m := PrismMesh.new()
			m.size = Vector3(taille, taille * 0.9, 0.004)
			mi.mesh = m
			mi.material_override = Fab.simple("forme_jeu", Color("#b9782a"), 0.7)
			# Le prisme pointe vers Y : debout tel quel, couché sur une plaque.
			mi.transform = Fab.t_pos(pos, Vector3.ZERO if debout else Vector3(-90, 0, 0))
			n.add_child(mi)


func _case(id: String, t: Transform3D, taille: Vector2, etiquette: String, pos_etiquette := Vector3.ZERO) -> void:
	var etape := id.left(3)
	var b := _bouton("Case_" + id, NOMS_CASES[id], t, Vector3(taille.x, taille.y, 0.05))
	Fab.boite(b, Vector3(taille.x, taille.y, 0.006), Vector3.ZERO, Fab.simple("fond_case", Color("#c4bda6"), 0.9))
	if etiquette != "":
		Fab.texte(b, etiquette, pos_etiquette + Vector3(0, 0, 0.005), 40, 0.001)
	b.add_to_group("reception")
	b.point_reception = Vector3(0, 0, 0.04)
	b.rayon_reception = 0.13
	b.condition_recevoir = func(o): return _accepte(etape, o) and not contenu.has(id)
	b.sur_recevoir = func(o): placer(id, o)
	b.fn_invite = func(tenu):
		var nom: String = NOMS_CASES[id]
		if pavillon.faits.has(etape):
			return "%s : %s" % [nom, PIECES[contenu[id]][0]] if contenu.has(id) else nom
		if _accepte(etape, tenu):
			return "%s : %s %s" % [nom, "échanger avec" if contenu.has(id) else "placer", tenu.nom]
		return "%s : reprendre %s" % [nom, PIECES[contenu[id]][0]] if contenu.has(id) else "%s (vide)" % nom
	b.sur_activer = func(tenu):
		if pavillon.faits.has(etape):
			Jeu.dire("C'est déjà validé.", 2.0)
		elif _accepte(etape, tenu):
			placer(id, tenu)
		elif contenu.has(id):
			retirer(id)
		else:
			Jeu.dire("Cette place attend une pièce du même jeu.", 2.5)


func _accepte(etape: String, o: Objet) -> bool:
	return o != null and pieces.has(o.id_objet) and o.id_objet.begins_with(etape) and not pavillon.faits.has(etape)


## Une pièce dans une case, juste ou non : elle y reste. Celle qui y était revient à son départ.
func placer(id: String, o: Objet, avec_son := true) -> bool:
	if not _accepte(id.left(3), o) or o.consomme:
		return false
	if contenu.has(id):
		retirer(id, false)
	contenu[id] = o.id_objet
	o.consommer()
	_montrer_case(id)
	if avec_son:
		Sons.jouer("sfx_fixation", (boutons["Case_" + id] as Node3D).global_position, -6.0)
		enregistrer()
	return true


func retirer(id: String, avec_message := true) -> bool:
	if not contenu.has(id) or pavillon.faits.has(id.left(3)):
		return false
	var o: Objet = pieces[contenu[id]]
	contenu.erase(id)
	_montrer_case(id)
	o.consomme = false
	o.activer_objet(true)
	o.recuperer()
	if avec_message:
		Sons.jouer("sfx_clic", o.global_position, -8.0)
		Jeu.dire("%s : de retour à sa place de départ." % o.nom, 2.5)
		enregistrer()
	return true


func _montrer_case(id: String) -> void:
	if _visuels.has(id):
		(_visuels[id] as Node).queue_free()
		_visuels.erase(id)
	if not contenu.has(id):
		return
	var v := Node3D.new()
	v.name = "Posee"
	var haut: float = (PIECES[contenu[id]][1] as Vector3).y
	v.transform = Fab.t_pos(Vector3(0, 0, 0.004 + haut / 2), Vector3(90, 0, 0))
	_apparence(v, contenu[id])
	boutons["Case_" + id].add_child(v)
	_visuels[id] = v


## VALIDER d'une énigme à placer.
func verifier(etape: String) -> bool:
	if pavillon.faits.has(etape):
		return false
	var raison := pavillon.manque(Pavillon.BORNES[etape]["si"])
	if raison != "":
		pavillon.refuser(boutons["Valider_" + etape], raison)
		return false
	var justes := 0
	var posees := 0
	for c in CASES[etape]:
		var id := "%s_%s" % [etape, c]
		if contenu.has(id):
			posees += 1
			if contenu[id] == "%s_%s" % [etape, CASES[etape][c]]:
				justes += 1
	var total: int = CASES[etape].size()
	if posees < total:
		pavillon.refuser(boutons["Valider_" + etape], "Il reste %d place%s vide%s." % [total - posees, "s" if total - posees > 1 else "", "s" if total - posees > 1 else ""])
		return false
	if justes < total:
		pavillon.refuser(boutons["Valider_" + etape], "%s sur %d à la bonne place. Tout reste posé, tu peux échanger." % ["Aucune pièce" if justes == 0 else str(justes), total])
		return false
	return pavillon.valider(etape)


func _valider_touche(etape: String, t: Transform3D, texte := "VALIDER") -> void:
	_touche("Valider_" + etape, texte, t, Vector2(0.26, 0.08), func(): verifier(etape), Color("#cfe0c8"), 38)


# =========================================================================
# E57 : la réception
# =========================================================================

func _e57() -> void:
	var face := _panneau("E57")
	var t := repere("E57")
	var x := -0.5
	for h in CASES["E57"]:
		_case("E57_" + h, face * Fab.t_pos(Vector3(x, 0.42, 0.004)), Vector2(0.24, 0.24), "")
		_ecrire(face, str(NOMS_CASES["E57_" + h]).to_upper(), Vector3(x, 0.6, 0), 56)
		x += 0.5
	_valider_touche("E57", face * Fab.t_pos(Vector3(0, 0.12, 0.012)))
	x = -0.5
	for id in ["E57_JEU", "E57_CHANSON", "E57_JARDIN"]:
		_piece(id, t * Fab.t_pos(Vector3(x, Pavillon.H_POSTE + 0.011, 0.08)))
		x += 0.5
	# Le programme, au mur nord, à côté de la porte des activités.
	var m := Fab.t_pos(Vector3(152.6, 1.6, 9.1))
	_lot("E57").boite(Vector3(1.6, 1.1, 0.02), m, _creme())
	_ecrire(m, "PROGRAMME DU JOUR", Vector3(0, 0.44, 0.012), 70)
	var y := 0.26
	for l in [["9 H", "E57_CHANSON", "LA CHANSON"], ["11 H", "E57_JARDIN", "LE JARDIN"], ["15 H", "E57_JEU", "LE JEU"]]:
		_ecrire(m, l[0], Vector3(-0.56, y, 0.012), 64)
		var n := Node3D.new()
		n.transform = m
		pavillon.add_child(n)
		_forme(n, l[1], Vector3(-0.28, y, 0.012), 0.13, true)
		_ecrire(m, l[2], Vector3(0.22, y, 0.012), 64)
		y -= 0.18
	_ecrire(m, "Hier : même programme.\nDemain : même programme.", Vector3(0, -0.4, 0.012), 44)
	_lisible("N81", m * Fab.t_pos(Vector3(0, 0, 0.02)), Vector2(1.6, 1.1))


# =========================================================================
# E58 : la séance
# =========================================================================

const TABLE_SEANCE := Vector3(148.4, 0.75, 4.2)
## Où sont les places, vues d'en haut (nord en haut) : elles tournent comme une montre.
const PLACES := {"1": Vector3(0, 0, -0.6), "2": Vector3(0.6, 0, 0), "3": Vector3(0, 0, 0.6), "4": Vector3(-0.6, 0, 0)}


func _e58() -> void:
	var face := _panneau("E58")
	_lot("E58").boite(Vector3(0.95, 0.5, 0.008), face * Fab.t_pos(Vector3(0, 0.51, 0.004)), Fab.m_papier())
	_ecrire(face, "La pelote est juste avant la tasse.\nLa radio est juste après la tasse.\n\nLes places se comptent\n1, 2, 3, 4, puis de nouveau 1.", Vector3(0, 0.51, 0.009), 44)
	_lisible("N83", face * Fab.t_pos(Vector3(0, 0.51, 0.018)), Vector2(0.95, 0.5))
	_valider_touche("E58", face * Fab.t_pos(Vector3(0, 0.13, 0.012)))
	var angles := {"1": 180.0, "2": 90.0, "3": 0.0, "4": -90.0}
	for c in PLACES:
		_case("E58_" + c, Fab.t_pos(TABLE_SEANCE + PLACES[c] + Vector3(0, 0.004, 0), Vector3(-90, angles[c], 0)), Vector2(0.3, 0.3), c, Vector3(0, -0.12, 0))
	var i := 0
	for id in ["E58_TASSE", "E58_LIVRE", "E58_RADIO", "E58_PELOTE"]:
		var h: float = (PIECES[id][1] as Vector3).y
		_piece(id, Fab.t_pos(TABLE_SEANCE + Vector3(-0.15 if i % 2 == 0 else 0.15, h / 2 + 0.001, -0.13 if i < 2 else 0.13)))
		i += 1
	# La photo, au mur nord : la table vue d'en haut, la tasse seule est nette.
	var m := Fab.t_pos(Vector3(148.4, 1.6, 0.1))
	_lot("E58").boite(Vector3(1.0, 1.1, 0.02), m, _creme())
	_lot("E58").boite(Vector3(0.86, 0.74, 0.006), m * Fab.t_pos(Vector3(0, 0.1, 0.012)), Fab.simple("photo_fond", Color("#8b857a"), 0.9))
	_lot("E58").boite(Vector3(0.6, 0.6, 0.004), m * Fab.t_pos(Vector3(0, 0.1, 0.016)), Fab.simple("photo_table", Color("#c9b48e"), 0.9))
	for c in PLACES:
		var p: Vector3 = PLACES[c]
		var q := Vector3(p.x, -p.z, 0) * 0.36 + Vector3(0, 0.1, 0.02)
		_ecrire(m, c, Vector3(p.x, -p.z, 0) * 0.6 + Vector3(0, 0.1, 0.019), 46)
		if c == "3":
			_lot("E58").cylindre(0.05, 0.004, m * Fab.t_pos(q, Vector3(90, 0, 0)), Fab.simple("tasse_seance", Color("#8fb0bd"), 0.4), 24)
			_lot("E58").cylindre(0.036, 0.004, m * Fab.t_pos(q + Vector3(0, 0, 0.002), Vector3(90, 0, 0)), Fab.simple("fond_tasse", Color("#4a3020"), 0.5), 24)
		else:
			_lot("E58").cylindre(0.055, 0.004, m * Fab.t_pos(q, Vector3(90, 0, 0)), Fab.simple("photo_floue", Color("#b3a285"), 1.0), 24)
	_ecrire(m, "SÉANCE DU MATIN\nLa tasse est nette, le reste est flou.", Vector3(0, -0.41, 0.012), 42)
	_lisible("N82", m * Fab.t_pos(Vector3(0, 0, 0.03)), Vector2(1.0, 1.1))


# =========================================================================
# E59 : l'album
# =========================================================================

func _e59() -> void:
	var face := _panneau("E59", 1.05)
	for cote in [[-0.56, "LA PAGE D'ORIGINE", 0], [0.56, "LA VERSION OFFICIELLE", 1]]:
		_lot("E59").boite(Vector3(1.06, 0.68, 0.008), face * Fab.t_pos(Vector3(cote[0], 0.52, 0.004)), Fab.m_papier())
		_ecrire(face, cote[1], Vector3(cote[0], 0.81, 0.009), 44)
	for i in LIGNES.size():
		var y := 0.7 - i * 0.115
		_ecrire(face, LIGNES[i][0], Vector3(-0.56, y, 0.009), 44)
		var k := i
		var b := _touche("Ligne_%d" % i, LIGNES[i][1], face * Fab.t_pos(Vector3(0.56, y, 0.02)), Vector2(1.0, 0.1), func(): marquer(k), Color("#e8e2cf"), 55)
		b.fn_invite = func(_tenu): return "Marquer : « %s »" % LIGNES[k][1]
		var cadre := Fab.boite(b, Vector3(0.03, 0.1, 0.03), Vector3(-0.515, 0, 0), Fab.simple("marque_album", Color("#a3352c"), 0.6))
		var fleche := Fab.texte(b, "MARQUÉ", Vector3(0.44, 0.032, 0.0135), 24, 0.0007, Vector3.ZERO, Color("#a3352c"))
		_cadres.append([cadre, fleche])
	_touche("Lire_page", "RELIRE", face * Fab.t_pos(Vector3(-0.72, 0.1, 0.012)), Vector2(0.26, 0.08), func(): lire("N84"), Color("#d8cfae"), 34).nom = "Relire la page d'origine"
	_touche("Lire_officielle", "RELIRE", face * Fab.t_pos(Vector3(0.9, 0.1, 0.012)), Vector2(0.26, 0.08), func(): lire("N85"), Color("#d8cfae"), 34).nom = "Relire la version officielle"
	_touche("Valider_E59", "CONFIRMER", face * Fab.t_pos(Vector3(0.3, 0.1, 0.012)), Vector2(0.3, 0.08), confirmer_marque, Color("#cfe0c8"), 36)


func marquer(i: int) -> void:
	if pavillon.faits.has("E59"):
		return
	marque = -1 if marque == i else i
	noter("N84")
	noter("N85")
	Sons.jouer("sfx_clic", (boutons["Ligne_%d" % i] as Node3D).global_position, -8.0)
	_montrer()
	enregistrer()


func confirmer_marque() -> bool:
	if pavillon.faits.has("E59"):
		return false
	if marque < 0:
		pavillon.refuser(boutons["Valider_E59"], "Marque d'abord une ligne de la version officielle.")
		return false
	if marque != BONNE_LIGNE:
		pavillon.refuser(boutons["Valider_E59"], LIGNES[marque][2] + " Cherche l'écart qui change l'histoire.")
		return false
	return pavillon.valider("E59")


# =========================================================================
# E60 : les messages
# =========================================================================

func _e60() -> void:
	var face := _panneau("E60")
	var t := repere("E60")
	for i in 4:
		var x := -0.66 + i * 0.44
		_case("E60_%d" % (i + 1), face * Fab.t_pos(Vector3(x, 0.45, 0.004)), Vector2(0.32, 0.18), "")
		_ecrire(face, "%d" % (i + 1), Vector3(x, 0.61, 0), 60)
	_valider_touche("E60", face * Fab.t_pos(Vector3(0, 0.14, 0.012)), "IMPRIMER")
	var n := 0
	for id in PIECES:
		if (id as String).begins_with("E60"):
			_piece(id, t * Fab.t_pos(Vector3(-0.75 + n * 0.3, Pavillon.H_POSTE + 0.026, 0.1)))
			n += 1
	for i in AFFICHES.size():
		var a: Dictionary = AFFICHES[i]
		var m := Fab.t_pos(a["pos"], Vector3(0, a["angle"], 0))
		_lot("E60").boite(Vector3(0.9, 1.1, 0.02), m, _creme())
		_lot("E60").boite(Vector3(0.9, 0.2, 0.004), m * Fab.t_pos(Vector3(0, 0.45, 0.011)), Fab.simple("bandeau_affiche", Color("#a9606a"), 0.8))
		_ecrire(m, "AFFICHE N° %d" % (i + 1), Vector3(0, 0.45, 0.015), 70, 0.0, Color("#fdf8ec"))
		_ecrire(m, a["avant"], Vector3(0, 0.22, 0.012), 72)
		var mot := _ecrire(m, a["mot"], Vector3(0, 0.03, 0.012), 120, 0.0, Color("#1f3f8f"))
		mot.rotate_object_local(Vector3(0, 0, 1), deg_to_rad(3.0))
		# Repassé à la main : souligné deux fois, un peu de travers.
		for dy in [-0.075, -0.1]:
			_lot("E60").boite(Vector3(0.6, 0.008, 0.002), m * Fab.t_pos(Vector3(0, dy, 0.012), Vector3(0, 0, 3.0 if dy > -0.09 else 1.5)), Fab.simple("encre_t06", Color("#1f3f8f"), 0.8))
		_ecrire(m, a["apres"], Vector3(0, -0.27, 0.012), 72)
		_lisible("N%d" % (86 + i), m * Fab.t_pos(Vector3(0, 0, 0.025)), Vector2(0.9, 1.1))


# =========================================================================
# E61 : la projection
# =========================================================================

const ECRAN := Vector3(161.0, 2.12, 28.89)


func _e61() -> void:
	var b: Dictionary = Pavillon.BORNES["E61"]
	var t := repere("E61")
	# Un pupitre incliné, bas : l'écran reste visible au-dessus, même assis.
	var plan := t * Fab.t_pos(Vector3(0, Pavillon.H_POSTE + 0.13, 0), Vector3(-60, 0, 0))
	_lot("E61").boite(Vector3(b["largeur"], 0.56, 0.03), plan * Fab.t_pos(Vector3(0, 0, -0.016)), _creme())
	_ecrire(plan, str(b["titre"]) + " : " + str(b["consigne"]), Vector3(0, 0.235, 0.001), 40)
	for i in 4:
		var x := -0.66 + i * 0.44
		var k := i
		_ecrire(plan, ["D'ABORD", "PUIS", "ENSUITE", "ENFIN"][i], Vector3(x, 0.17, 0.001), 34)
		var s := _touche("Fait_%d" % i, "?", plan * Fab.t_pos(Vector3(x, 0.065, 0.012)), Vector2(0.4, 0.14), func(): tourner(k), Color("#e8e2cf"), 40)
		s.fn_invite = func(_tenu): return "Changer ce moment"
	for i in 2:
		var k := i
		_touche("Scene_%d" % i, NOMS_SCENES[i], plan * Fab.t_pos(Vector3(-0.66 + i * 0.44, -0.13, 0.012)), Vector2(0.4, 0.1), func(): projeter(k), Color("#bcd0dc"), 38).nom = "Projeter : " + NOMS_SCENES[i].to_lower()
	_touche("Pause", "PAUSE", plan * Fab.t_pos(Vector3(0.18, -0.13, 0.012)), Vector2(0.32, 0.1), basculer_pause, Color("#d8cfae"), 38)
	_touche("Valider_E61", "VALIDER", plan * Fab.t_pos(Vector3(0.66, -0.13, 0.012)), Vector2(0.36, 0.1), verifier_ordre, Color("#cfe0c8"), 38)
	# L'écran, au mur sud : lumière fixe, l'image change sans éclair.
	var e := Fab.t_pos(ECRAN, Vector3(0, 180, 0))
	_lot("E61").boite(Vector3(2.5, 1.3, 0.03), e, Fab.simple("cadre_ecran", Color("#3a3d3c"), 0.7))
	_lot("E61").boite(Vector3(2.4, 1.2, 0.006), e * Fab.t_pos(Vector3(0, 0, 0.017)), Fab.emissif("toile_ecran", Color("#cfc8b0"), 0.35))
	_textes["Ecran_repos"] = _ecrire(e, "Choisis une scène au pupitre.", Vector3(0, 0, 0.024), 90)
	for i in FAITS.size():
		_images.append(_dessiner_image(e, i))


## Un tableau projeté : l'horloge, les silhouettes et la phrase. Tout est aussi écrit.
func _dessiner_image(e: Transform3D, i: int) -> Node3D:
	var n := Node3D.new()
	n.name = "Image_%d" % i
	n.transform = e
	n.visible = false
	pavillon.add_child(n)
	var f: Dictionary = FAITS[i]
	var noir := Fab.simple("ombre_projetee", Color("#3b352c"), 0.95)
	var clair := Fab.simple("horloge_projetee", Color("#f3eedd"), 0.9)
	Fab.cylindre(n, 0.17, 0.004, Vector3(0.93, 0.36, 0.022), noir, Vector3(90, 0, 0), 28)
	Fab.cylindre(n, 0.155, 0.004, Vector3(0.93, 0.36, 0.025), clair, Vector3(90, 0, 0), 28)
	Fab.texte(n, f["heure"], Vector3(0.93, 0.36, 0.028), 64, 0.001)
	Fab.texte(n, NOMS_SCENES[f["scene"]], Vector3(-0.8, 0.5, 0.022), 70, 0.001)
	Fab.texte(n, f["texte"], Vector3(0, -0.5, 0.022), 84, 0.001)
	# La table, puis les gens selon l'image.
	Fab.boite(n, Vector3(1.0, 0.035, 0.003), Vector3(-0.15, -0.1, 0.0235), noir)
	for x in [-0.6, 0.3]:
		Fab.boite(n, Vector3(0.03, 0.24, 0.003), Vector3(x, -0.24, 0.0225), noir)
	var gens: Array = [[-0.59, -0.37, -0.15, 0.07, 0.29], [0.62], [-0.59, -0.37, 0.07, 0.29], [0.66]][i]
	for x in gens:
		var debout: bool = i == 1 or i == 3
		var y := 0.0 if debout else 0.02
		Fab.boite(n, Vector3(0.13, 0.5 if debout else 0.2, 0.003), Vector3(x, y - (0.1 if debout else 0.0), 0.022), noir)
		Fab.cylindre(n, 0.055, 0.003, Vector3(x, y + 0.21, 0.022), noir, Vector3(90, 0, 0), 20)
		if i == 2:
			for dx in [-0.075, 0.075]:
				Fab.boite(n, Vector3(0.025, 0.15, 0.003), Vector3(x + dx, 0.13, 0.0215), noir, Vector3(0, 0, -20.0 * signf(dx)))
	if i == 1:
		# La chaise que l'on emporte.
		Fab.boite(n, Vector3(0.18, 0.025, 0.003), Vector3(0.82, 0.0, 0.023), noir)
		Fab.boite(n, Vector3(0.025, 0.36, 0.003), Vector3(0.9, 0.02, 0.0225), noir)
		Fab.boite(n, Vector3(0.025, 0.15, 0.003), Vector3(0.74, -0.08, 0.0225), noir)
	elif i == 3:
		# L'appareil sur son pied, et les quatre objets rangés sur la table.
		Fab.boite(n, Vector3(0.13, 0.09, 0.003), Vector3(0.55, 0.06, 0.023), noir)
		for x in [-0.5, -0.27, -0.04, 0.19]:
			Fab.boite(n, Vector3(0.08, 0.08, 0.003), Vector3(x, -0.045, 0.022), noir)
	return n


func projeter(s: int) -> void:
	scene = s
	image = 0
	en_pause = false
	Sons.jouer("sfx_clic", (boutons["Scene_%d" % s] as Node3D).global_position, -6.0)
	noter("N%d" % (90 + s))
	_reste = DUREE_IMAGE
	_montrer_image()


## Une image défile en ce moment : le projecteur tourne, personne d'autre ne parle.
func projection_en_cours() -> bool:
	return scene >= 0 and not en_pause and _reste > 0.0


func _images_de(s: int) -> Array:
	return range(FAITS.size()).filter(func(i): return FAITS[i]["scene"] == s)


func _image_suivante() -> void:
	if image + 1 >= _images_de(scene).size():
		_reste = 0.0
		return
	image += 1
	_reste = DUREE_IMAGE
	_montrer_image()


func basculer_pause() -> void:
	if scene < 0 or _reste <= 0.0:
		Jeu.dire("Rien ne défile. Choisis une scène, tu peux la revoir autant que tu veux.", 3.0)
		return
	en_pause = not en_pause
	Sons.jouer("sfx_clic", (boutons["Pause"] as Node3D).global_position, -8.0)
	_montrer()


func _montrer_image() -> void:
	var i: int = _images_de(scene)[image]
	Jeu.afficher_sous_titre("[Projection, %s] %s" % [FAITS[i]["heure"], FAITS[i]["texte"]], DUREE_IMAGE)
	if i == IMAGE_CHAISE:
		pavillon.ambiance.faire_silence(DUREE_IMAGE)
	_montrer()


func tourner(i: int) -> void:
	if pavillon.faits.has("E61"):
		return
	ordre[i] = DEFILE[(DEFILE.find(ordre[i]) + 1) % DEFILE.size()]
	Sons.jouer("sfx_clic", (boutons["Fait_%d" % i] as Node3D).global_position, -8.0)
	_montrer()
	enregistrer()


func verifier_ordre() -> bool:
	if pavillon.faits.has("E61"):
		return false
	var justes := 0
	for i in 4:
		justes += int(ordre[i] == i)
	if ordre.has(-1):
		pavillon.refuser(boutons["Valider_E61"], "Il reste un moment sans rien.")
		return false
	if justes < 4:
		pavillon.refuser(boutons["Valider_E61"], "%s à sa place. Regarde l'horloge de chaque image." % ("Aucun fait n'est" if justes == 0 else ("Un seul fait est" if justes == 1 else "%d faits sur 4, chacun" % justes)))
		return false
	return pavillon.valider("E61")


# =========================================================================
# E62 : le tableau du salon
# =========================================================================

func _e62() -> void:
	var face := _panneau("E62", 1.12)
	var t := repere("E62")
	var lien := Fab.simple("trait_tableau", Color("#8a4a3f"), 0.8)
	for c in [["VU", -0.6, 0.72], ["RECOPIE", 0.6, 0.72], ["MOMENT", -0.6, 0.37], ["DIT", 0.6, 0.37]]:
		_case("E62_" + c[0], face * Fab.t_pos(Vector3(c[1], c[2], 0.004)), Vector2(0.4, 0.2), "")
		_ecrire(face, str(NOMS_CASES["E62_" + c[0]]).to_upper(), Vector3(c[1], c[2] + 0.13, 0), 38)
	# Les liens : ce qui a été vu contredit ce qui a été recopié ; l'heure explique, le mot prévient.
	for l in [["CONTREDIT", 0.72], ["ÉCLAIRE", 0.37]]:
		_lot("E62").boite(Vector3(0.74, 0.012, 0.006), face * Fab.t_pos(Vector3(0, l[1], 0.002)), lien)
		_ecrire(face, l[0], Vector3(0, float(l[1]) + 0.045, 0), 44, 0.0, Color("#7a2a22"))
	_valider_touche("E62", face * Fab.t_pos(Vector3(0, 0.13, 0.012)))
	var x := -0.72
	for id in ["E62_PROJECTION", "E62_PAGE", "E62_MESSAGE", "E62_OFFICIELLE"]:
		_piece(id, t * Fab.t_pos(Vector3(x, Pavillon.H_POSTE + 0.007, 0.1)))
		x += 0.48


# =========================================================================
# E63 : la certification
# =========================================================================

func _e63() -> void:
	var face := _panneau("E63", 1.15)
	_lot("E63").boite(Vector3(1.7, 0.42, 0.012), face * Fab.t_pos(Vector3(0, 0.72, 0.006)), Fab.simple("ecran_systeme", Color("#20302a"), 0.4))
	_textes["Systeme"] = _ecrire(face, "", Vector3(0, 0.72, 0.014), 52, 1.6, Color("#d5e8c8"))
	for i in CHOIX.size():
		var k := i
		_touche("Choix_%d" % i, CHOIX[i], face * Fab.t_pos(Vector3(-0.66 + i * 0.44, 0.38, 0.012)), Vector2(0.4, 0.14), func(): choisir(k), Color("#e8e2cf"), 42)
	_touche("Valider_E63", "CONFIRMER", face * Fab.t_pos(Vector3(0, 0.13, 0.012)), Vector2(0.32, 0.09), confirmer_choix, Color("#cfe0c8"), 38)


## Le choix se change autant qu'on veut avant CONFIRMER.
func choisir(i: int) -> void:
	if pavillon.faits.has("E63"):
		return
	choix = -1 if choix == i else i
	Sons.jouer("sfx_clic", (boutons["Choix_%d" % i] as Node3D).global_position, -8.0)
	_montrer()
	enregistrer()


func confirmer_choix() -> bool:
	if pavillon.faits.has("E63"):
		return false
	if choix < 0:
		pavillon.refuser(boutons["Valider_E63"], "Choisis d'abord une réponse.")
		return false
	var c := choix
	choix = -1
	if c != TOURS[tour]["preuve"]:
		_montrer()
		if c == 0:
			Jeu.dire("« Merci. Votre cohérence est appréciée. » Mais la porte reste fermée, et la phrase est toujours fausse.", 6.0)
		else:
			Jeu.dire("« Cette pièce ne parle pas de cela. » Essaie une autre preuve.", 5.0)
		return false
	var reponse: String = TOURS[tour]["reponse"]
	if tour < TOURS.size() - 1:
		tour += 1
		Sons.jouer("sfx_imprimante", (boutons["Valider_E63"] as Node3D).global_position, -10.0)
		Jeu.dire(reponse, 7.0)
		_montrer()
		enregistrer()
		return true
	var fait := pavillon.valider("E63")
	if fait:
		Jeu.dire(reponse, 7.0)
	return fait


# =========================================================================
# Les deux mots (v70) : seul le texte dépend du choix de l'acte I
# =========================================================================

const MOTS := {"N92": [Vector3(143.905, 1.45, 16.3), -90.0, "sas_cour"], "N93": [Vector3(173.905, 1.45, 16.3), -90.0, "bureau"]}


func _mots() -> void:
	for id in MOTS:
		var b := _bouton("Lire_" + id, "Lire : " + str(NOTES[id][0]), Fab.t_pos(MOTS[id][0], Vector3(0, MOTS[id][1], 0)), Vector3(0.4, 0.54, 0.03))
		# Un carton sombre derrière la feuille : elle se détache du mur clair.
		Fab.boite(b, Vector3(0.4, 0.54, 0.002), Vector3(0, 0, -0.001), Fab.simple("carton_mot", Color("#4a3a2c"), 0.9))
		Fab.boite(b, Vector3(0.36, 0.5, 0.003), Vector3.ZERO, Fab.emissif("feuille_mot", Color("#f6f1e2"), 0.16))
		Fab.boite(b, Vector3(0.09, 0.025, 0.002), Vector3(0, 0.25, 0.002), Fab.simple("ruban_mot", Color("#d9c98f"), 0.6))
		var l := Fab.texte(b, "", Vector3(0, 0, 0.0025), 30, 0.0009)
		l.width = 360.0
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_textes[id] = l
		b.sur_activer = func(_tenu): lire(id)


## Change de variante (visite seulement) : des phrases, rien d'autre.
func essayer_contexte(priorite: String) -> void:
	pavillon.contexte = ContextePavillon.new(priorite)
	_montrer()
	enregistrer()


# =========================================================================
# État visible, étape figée
# =========================================================================

func _montrer() -> void:
	for i in LIGNES.size():
		_cadres[i][0].visible = marque == i
		_cadres[i][1].visible = marque == i
	for i in 4:
		(_textes["Fait_%d" % i] as Label3D).text = "?" if ordre[i] < 0 else FAITS[ordre[i]]["court"]
	(_textes["Pause"] as Label3D).text = "REPRENDRE" if en_pause else "PAUSE"
	var visible_i: int = _images_de(scene)[image] if scene >= 0 else -1
	for i in _images.size():
		(_images[i] as Node3D).visible = i == visible_i
	(_textes["Ecran_repos"] as Label3D).visible = scene < 0
	for i in CHOIX.size():
		(_textes["Choix_%d" % i] as Label3D).text = ("> " + CHOIX[i].replace("\n", "\n> ")) if choix == i else CHOIX[i]
		(_textes["Choix_%d" % i] as Label3D).modulate = Color("#a3352c") if choix == i else Color("#1b1712")
	(_textes["Systeme"] as Label3D).text = FIN_CERTIF if pavillon.faits.has("E63") else "%d / %d\n%s" % [tour + 1, TOURS.size(), TOURS[tour]["dit"]]
	for id in MOTS:
		(_textes[id] as Label3D).text = texte_note(id, pavillon.contexte)
		(_textes[id] as Label3D).modulate = pavillon.contexte.encre()
	# Le second mot n'est glissé là qu'une fois la certification refusée.
	var glisse: bool = pavillon.faits.has("E63")
	var mot: Bouton = boutons["Lire_N93"]
	mot.visible = glisse
	mot.desactive = not glisse
	mot.collision_layer = Interactif.COUCHE if glisse else 0
	for id in CARTES_SI:
		var o: Objet = pieces[id]
		if not o.consomme and not o.tenu:
			o.activer_objet(pavillon.faits.has(CARTES_SI[id]))


## L'étape est faite : sa solution reste en place et ne bouge plus.
func figer(etape: String) -> void:
	if CASES.has(etape):
		# D'abord les pièces mal placées, rendues ; ensuite les bonnes. Aucune ne peut disparaître.
		for c in CASES[etape]:
			var id := "%s_%s" % [etape, c]
			if contenu.has(id) and contenu[id] != "%s_%s" % [etape, CASES[etape][c]]:
				var rendue: Objet = pieces[contenu[id]]
				contenu.erase(id)
				rendue.consomme = false
				rendue.activer_objet(true)
				rendue.recuperer()
		for c in CASES[etape]:
			var id := "%s_%s" % [etape, c]
			var juste := "%s_%s" % [etape, CASES[etape][c]]
			if contenu.get(id, "") != juste:
				contenu[id] = juste
				(pieces[juste] as Objet).consommer()
			_montrer_case(id)
	match etape:
		"E59":
			marque = BONNE_LIGNE
			_ajouter("C81")
		"E60":
			_ajouter("C83")
		"E61":
			ordre = [0, 1, 2, 3]
			_ajouter("C82")
		"E63":
			tour = TOURS.size() - 1
			choix = -1
	_montrer()


func _ajouter(id: String) -> void:
	if not notes.has(id):
		notes.append(id)


# =========================================================================
# Aides de la visite
# =========================================================================

## L'énigme du lieu où l'on est si elle est à faire, sinon la première possible.
func etape_courante() -> String:
	var zone := Pavillon.nom_zone(pavillon.position_joueur())
	var premiere := ""
	for id in ETAPES:
		if pavillon.faits.has(id) or pavillon.manque(Pavillon.BORNES[id]["si"]) != "":
			continue
		if Pavillon.BORNES[id]["zone"] == zone:
			return id
		if premiere == "":
			premiere = id
	return premiere


func demander_aide() -> String:
	var id := etape_courante()
	if id == "":
		return "Plus rien à résoudre ici."
	var n := mini(int(aides.get(id, 0)) + 1, 3)
	aides[id] = n
	enregistrer()
	return AIDES[id][n - 1]


# =========================================================================
# Fichier de la visite
# =========================================================================

func etat() -> Dictionary:
	var p := pavillon.position_joueur()
	return {"version": VERSION_ETAT, "faits": pavillon.faits.duplicate(), "visites": pavillon.visites.keys(), "duree": pavillon.duree,
		"pos": [p.x, p.z], "cap": float(pavillon.lire_cap.call()) if pavillon.lire_cap.is_valid() else null, "cases": contenu.duplicate(), "marque": marque, "ordre": ordre.duplicate(), "tour": tour, "choix": choix, "extras": pavillon.extras.etat(), "contexte": pavillon.contexte.priorite,
		"notes": notes.duplicate(), "aides": aides.duplicate()}


## Écrit la visite. Faux si rien n'a été écrit ; « echec » dit si c'est une vraie panne.
func enregistrer() -> bool:
	_attente = 0.0
	if not persistant or pavillon.chapitre_fini or not pavillon.is_inside_tree():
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
	return not persistant or pavillon.chapitre_fini or enregistrer()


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


static func _nombre(v, defaut: float) -> float:
	return float(v) if (v is float or v is int) and is_finite(float(v)) else defaut


static func _liste(v) -> Array:
	return v if v is Array else []


## Relit la visite. Rend vrai si une visite commencée a été retrouvée. Une valeur abîmée est
## ignorée, et une étape n'est reprise que si toutes celles d'avant le sont.
func reprendre() -> bool:
	if not FileAccess.file_exists(CHEMIN):
		return false
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(CHEMIN)) != OK or not j.data is Dictionary:
		return false
	return restaurer(j.data)


func restaurer(d: Dictionary) -> bool:
	if int(_nombre(d.get("version"), 0)) != VERSION_ETAT:
		return false
	if d.get("contexte") is String:
		pavillon.contexte = ContextePavillon.new(d["contexte"])
	for id in _liste(d.get("faits")):
		if id is String and ETAPES.has(id) and not pavillon.faits.has(id) and pavillon.manque(Pavillon.BORNES[id]["si"]) == "":
			pavillon.faits.append(id)
	for z in _liste(d.get("visites")):
		if z is String and Pavillon.ZONES.has(z):
			pavillon.visites[z] = true
	pavillon.duree = clampf(_nombre(d.get("duree"), 0.0), 0.0, 360000.0)
	for n in _liste(d.get("notes")):
		if n is String and NOTES.has(n) and (n != "N93" or pavillon.faits.has("E63")):
			_ajouter(n)
	var lues = d.get("aides")
	if lues is Dictionary:
		for id in lues:
			if AIDES.has(id):
				aides[id] = clampi(int(_nombre(lues[id], 0)), 0, 3)
	var cases = d.get("cases")
	if cases is Dictionary:
		for id in cases:
			var p = cases[id]
			if NOMS_CASES.has(id) and p is String and pieces.has(p) and not contenu.has(id) and pavillon.manque(Pavillon.BORNES[id.left(3)]["si"]) == "" and not (CARTES_SI.has(p) and not pavillon.faits.has(CARTES_SI[p])):
				placer(id, pieces[p], false)
	# La ligne marquée n'est reprise que si la salle des souvenirs était déjà ouverte.
	if pavillon.faits.has("E58"):
		marque = clampi(int(_nombre(d.get("marque"), -1)), -1, LIGNES.size() - 1)
	var o := _liste(d.get("ordre"))
	if o.size() == 4:
		for i in 4:
			ordre[i] = clampi(int(_nombre(o[i], -1)), -1, FAITS.size() - 1)
	if pavillon.faits.has("E62"):
		tour = clampi(int(_nombre(d.get("tour"), 0)), 0, TOURS.size() - 1)
		choix = clampi(int(_nombre(d.get("choix"), -1)), -1, CHOIX.size() - 1)
	for id in pavillon.faits:
		figer(id)
	pavillon.remettre_en_etat()
	pavillon.extras.restaurer(d.get("extras"))
	_montrer()
	var pos := _liste(d.get("pos"))
	if pos.size() == 2:
		pavillon.choisir_reprise(Vector3(_nombre(pos[0], 0), 0, _nombre(pos[1], 0)), _nombre(d.get("cap"), NAN))
	return true
