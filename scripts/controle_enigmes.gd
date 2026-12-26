class_name EnigmesControle
extends Node
## Chapitre 9 : les énigmes du centre de contrôle (v74), E65 à E71. E72 est le seuil (controle.gd).
##
##   E65  le planning : quatre jetons à leur poste. Le plan donne la place de chaque numéro, les
##        plaques de la salle donnent la forme de chaque place.
##   E66  les relais : quatre lignes à relier. La couleur reste, la forme se retourne.
##   E67  la conversation coupée : cinq bandes à remettre bout à bout, par le sens ou par les formes.
##   E68  les traces : un négatif à retourner et à glisser sur son tirage, puis une différence à montrer.
##   E69  le calendrier : six documents, chacun événement, enregistrement ou correction.
##   E70  les trois conclusions : une preuve pour chacune, et une seule conclusion à garder.
##   E71  le choix : garder les faits, les transmettre, ou demander à voir T-06. Jamais bloquant.
##
## Règles communes (les mêmes qu'au pavillon) : une pièce mal placée reste en place, VALIDER dit ce
## qui est juste, rien n'est perdu et une erreur ne coûte rien. Une étape faite se fige. Aucun son
## n'est nécessaire, et aucune couleur n'est seule à porter une information.
##
## La visite a son fichier (CHEMIN), séparé de la campagne et de la visite du pavillon.

const VERSION_ETAT := 1
const ETAPES := ["E65", "E66", "E67", "E68", "E69", "E70", "E71"]
const NOTES := DonneesControle.NOTES
const AIDES := DonneesControle.AIDES

## Au-delà, les textes et les petites pièces ne sont plus dessinés : on ne les lirait pas.
const VUE := 10.0
const ENCRE := Color("#22241f")
const TOUCHE := Color("#d8cfae")
const VALIDE := Color("#cfe0c8")

## Une forme va toujours avec une couleur ; le nom est écrit partout où il compte.
const FORMES := {
	"rond": Color("#2f6f9a"), "carre": Color("#4f8a4a"), "triangle": Color("#b9782a"), "losange": Color("#a3352c"),
}

## Cases et pièce juste. L'identifiant complet est « E65_1 ».
const CASES := {
	"E65": {"1": "FILS", "2": "VOIX", "3": "COPIE", "4": "REPONSES"},
	"E67": {"1": "C", "2": "E", "3": "A", "4": "D", "5": "B"},
	"E70": {"1": "NEGATIF", "2": "TAMPON", "3": "BANDE"},
}
## Toutes les pièces : nom affiché et taille. Le dessus est vers Y.
const PIECES := {
	"E65_VOIX": ["Le jeton losange", Vector3(0.16, 0.02, 0.16)],
	"E65_REPONSES": ["Le jeton rond", Vector3(0.16, 0.02, 0.16)],
	"E65_FILS": ["Le jeton triangle", Vector3(0.16, 0.02, 0.16)],
	"E65_COPIE": ["Le jeton carré", Vector3(0.16, 0.02, 0.16)],
	"E67_A": ["La bande A", Vector3(0.36, 0.014, 0.16)],
	"E67_B": ["La bande B", Vector3(0.36, 0.014, 0.16)],
	"E67_C": ["La bande C", Vector3(0.36, 0.014, 0.16)],
	"E67_D": ["La bande D", Vector3(0.36, 0.014, 0.16)],
	"E67_E": ["La bande E", Vector3(0.36, 0.014, 0.16)],
	"E70_BANDE": ["La bande recollée", Vector3(0.36, 0.012, 0.16)],
	"E70_NEGATIF": ["Le négatif 17-A", Vector3(0.36, 0.012, 0.16)],
	"E70_TAMPON": ["Le tampon du registre", Vector3(0.36, 0.012, 0.16)],
}
const JETONS := {"E65_VOIX": ["losange", "VOIX"], "E65_REPONSES": ["rond", "RÉPONSES"], "E65_FILS": ["triangle", "FILS"], "E65_COPIE": ["carre", "COPIE"]}
const NOMS_CASES := {
	"E65_1": "poste 1", "E65_2": "poste 2", "E65_3": "poste 3", "E65_4": "poste 4",
	"E67_1": "bande 1", "E67_2": "bande 2", "E67_3": "bande 3", "E67_4": "bande 4", "E67_5": "bande 5",
	"E70_1": "preuve de la conclusion 1", "E70_2": "preuve de la conclusion 2", "E70_3": "preuve de la conclusion 3",
}
## E67 : forme à gauche, forme à droite, texte.
const BANDES := {
	"A": ["carre", "triangle", "Cabine 2 : « La porte s'ouvre. On emporte une chaise. »"],
	"B": ["losange", "", "Cabine 2 : « Et la cinquième personne, je l'écris où ? »"],
	"C": ["", "rond", "Cabine 2 : « 15 h 20. Ils sont cinq à table. Je note cinq ? »"],
	"D": ["triangle", "losange", "Poste voix : « Alors notez quatre. Et coupez la bande. »"],
	"E": ["rond", "carre", "Poste voix : « Oui, cinq. Attendez, il se passe quelque chose ? »"],
}
## E70 : ce que dit chaque carte.
const PREUVES := {"E70_BANDE": "« 15 h 20. On emporte\nune chaise. »", "E70_NEGATIF": "Cinq personnes\nà la table.", "E70_TAMPON": "« Quatre présents »,\ntamponné à 17 h."}
const CONCLUSIONS := ["« Ils étaient quatre,\ncomme toujours. »", "« Le compte rendu a été\nchangé après coup. »", "« À 15 h 20, personne\nn'a rien bougé. »"]
const BONNE_CONCLUSION := 1

## E66 : [couleur, forme, nom]. La prise juste a la même couleur et l'autre forme.
const LIGNES := [["bleu", "rond", "ANNONCES"], ["ocre", "carre", "TÉLÉPHONES"], ["bleu", "carre", "SÉANCE N° 17"], ["ocre", "rond", "PORTES"]]
const PRISES := [["ocre", "carre", "SERRURES"], ["bleu", "rond", "CABINE 2"], ["ocre", "rond", "RÉCEPTION"], ["bleu", "carre", "HAUT-PARLEURS"]]
const COULEURS := {"bleu": Color("#2f6f9a"), "ocre": Color("#b9782a")}

## E68 : tailles des cinq personnes ; à la place D, le tirage montre une plante.
const TAILLES := [0.22, 0.17, 0.27, 0.20, 0.25]
const PLACE_EFFACEE := 3
const PAS_NEGATIF := 0.025
const LIMITE_NEGATIF := 4
const NEGATIF_DEPART := [3, -2, 1]

## E69 : [nom, texte, nature].
const NATURES := ["ÉVÉNEMENT", "ENREGISTREMENT", "CORRECTION"]
const DOCUMENTS := [
	["Le mot du couloir", "« 15 h 20. J'étais là. J'ai vu passer une chaise, seule avec un monsieur. » Écrit sur place.", 0],
	["La bande de la cabine 2", "15 h 20, bruit de chaise, puis une porte. Bande lancée à 15 h, arrêtée à 16 h.", 1],
	["La page du registre", "« 15 h 20 : quatre présents. » Tampon en bas de page : écrit à 17 h, remplace la page d'avant.", 2],
	["Le compteur électrique", "15 h 24 : coupure de quarante secondes, imprimée toute seule par la machine.", 1],
	["La lettre du gardien", "« 15 h 24, plus de lumière. J'ai compté jusqu'à quarante, à voix haute, dans le noir. » Écrit sur place.", 0],
	["La note de service", "« 15 h 24 : aucune coupure n'a eu lieu. » Datée du lendemain, annule le compteur.", 2],
]

## E71 : [identifiant, titre, ce que ça annonce, réponse, mot du sas].
const CHOIX := [
	["garder", "GARDER\nLES FAITS", "La vraie version reste\navec toi.",
		"L'imprimante sort une copie, puis une copie de la copie. Le dossier est à toi.",
		"Vous avez gardé une copie. C'est prudent. Ici, les originaux voyagent mal.\n\nT-06"],
	["transmettre", "TRANSMETTRE\nLES FAITS", "L'antenne envoie la version\nque les faits soutiennent.",
		"L'antenne grésille. Quelque part, quelqu'un répond : « Bien reçu. Cinq. »",
		"Vous avez transmis. Quelqu'un a répondu « cinq ». Je n'avais plus entendu ce chiffre depuis longtemps.\n\nT-06"],
	["voir", "DEMANDER\nÀ VOIR T-06", "Tu demandes un rendez-vous.\nPersonne n'a promis d'heure.",
		"Une réponse s'affiche aussitôt : « Demande acceptée. Motif : curiosité partagée. »",
		"Vous avez demandé à me voir. Je vous attends plus loin. Ne prenez pas l'ascenseur, il prend des notes.\n\nT-06"],
]

## Le fichier de la visite. Les tests en changent.
static var CHEMIN := "user://visite_controle.json"

var centre: CentreControle
## Vrai dans le jeu seulement : ni les tests ni les images n'écrivent la vraie visite.
var persistant := false
## La dernière écriture a échoué : le joueur est prévenu, et on réessaie toutes les 20 s.
var echec := false
var boutons: Dictionary = {}
var pieces: Dictionary = {}
## Case → pièce posée (« E65_1 » → « E65_FILS »).
var contenu: Dictionary = {}
## E66 : prise de chaque ligne (-1 : libre), et la ligne que l'on tient.
var fils: Array = [-1, -1, -1, -1]
var ligne := -1
## E68 : décalage en pas, et 1 si le négatif est à l'envers.
var negatif: Array = NEGATIF_DEPART.duplicate()
var place := -1
var natures: Array = [-1, -1, -1, -1, -1, -1]
var gardee_c := -1
var choix := -1
var notes: Array = []
var aides: Dictionary = {}
var _visuels: Dictionary = {}
var _textes: Dictionary = {}
var _marques: Dictionary = {}
var _cables: Array = []
var _negatif: Node3D
var _attente := 0.0


func _init(c: CentreControle) -> void:
	centre = c
	name = "Enigmes"


func construire() -> void:
	_e65()
	_e66()
	_e67()
	_e68()
	_e69()
	_e70()
	_e71()
	_mot_du_sas()
	_montrer()
	for n in boutons.values() + pieces.values():
		for g in (n as Node).find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).visibility_range_end = VUE


func _process(delta: float) -> void:
	if Jeu.en_pause or not persistant or centre.chapitre_fini:
		return
	_attente += delta
	if _attente >= 20.0:
		enregistrer()


# =========================================================================
# Outils de construction
# =========================================================================

func texte_note(id: String) -> String:
	return texte_de(id, choix)


## Le texte d'une note pour un choix d'E71 donné (-1 : pas encore de choix).
static func texte_de(id: String, c: int) -> String:
	match id:
		"N99":
			var r := []
			for b in BANDES:
				r.append("Bande %s. %s" % [b, BANDES[b][2]])
			return "\n".join(r)
		"C92":
			var r := []
			for i in DOCUMENTS.size():
				r.append("%d. %s : %s" % [i + 1, DOCUMENTS[i][0], DOCUMENTS[i][1]])
			return "\n".join(r)
		"C94":
			return "" if c < 0 else str(CHOIX[c][4])
	return NOTES[id][1]


func _ajouter(id: String) -> void:
	if centre.campagne:
		Jeu.ajouter_note(id, NOTES[id][0], texte_note(id))
	elif not notes.has(id):
		notes.append(id)


## Une note lue va au carnet, de la partie ou de la visite.
func lire(id: String) -> void:
	if not (Jeu.a_note(id) if centre.campagne else notes.has(id)):
		_ajouter(id)
		enregistrer()
	Jeu.lire(NOTES[id][0], texte_note(id))


func _bouton(nom: String, invite: String, t: Transform3D, taille: Vector3) -> Bouton:
	var b := Bouton.new()
	b.name = nom
	b.nom = invite
	b.transform = t
	centre.add_child(b)
	b.forme_boite(taille)
	boutons[nom] = b
	return b


func _touche(nom: String, texte: String, t: Transform3D, taille: Vector2, action: Callable, couleur := TOUCHE, police := 30) -> Bouton:
	var b := _bouton(nom, texte.replace("\n", " "), t, Vector3(taille.x, taille.y, 0.04))
	Fab.boite(b, Vector3(taille.x, taille.y, 0.024), Vector3.ZERO, Fab.simple("touche_ct_" + couleur.to_html(false), couleur, 0.6))
	var l := Fab.texte(b, texte, Vector3(0, 0, 0.0135), police, 0.00105)
	l.name = "Texte"
	_textes[nom] = l
	b.sur_activer = func(_tenu): action.call()
	return b


## Une barre rouge à gauche et un mot : le choix se voit sans la couleur.
func _marque(nom: String, taille: Vector2, mot: String, pos: Vector3) -> void:
	var b: Bouton = boutons[nom]
	var n := Node3D.new()
	n.name = "Marque"
	n.visible = false
	b.add_child(n)
	Fab.boite(n, Vector3(0.025, taille.y, 0.034), Vector3(-taille.x / 2, 0, 0), Fab.simple("marque_ct", Color("#a3352c"), 0.6))
	if mot != "":
		Fab.texte(n, mot, pos + Vector3(0, 0, 0.014), 30, 0.0009, Vector3.ZERO, Color("#a3352c"))
	_marques[nom] = n


func _ecrire(t: Transform3D, texte: String, pos: Vector3, police: int, largeur := 0.0, couleur := ENCRE) -> Label3D:
	var l := Fab.texte(centre, texte, Vector3.ZERO, police, 0.001, Vector3.ZERO, couleur)
	l.transform = t * Fab.t_pos(pos)
	l.visibility_range_end = VUE
	if largeur > 0.0:
		l.width = largeur * 1000.0
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _lisible(id: String, t: Transform3D, taille: Vector2) -> void:
	var b := _bouton("Lire_" + id, "Lire : " + str(NOTES[id][0]), t, Vector3(taille.x, taille.y, 0.03))
	b.sur_activer = func(_tenu): lire(id)


static func _papier() -> StandardMaterial3D:
	return Fab.simple("papier_ct", Color("#f0ecdf"), 0.8)


func _lot(id: String) -> Fab.Lot:
	return centre.lots[CentreControle.BORNES[id]["zone"]]


## Repère d'un poste : au sol, face au joueur vers +Z.
static func repere(id: String) -> Transform3D:
	var b: Dictionary = CentreControle.BORNES[id]
	return Fab.t_pos(b["pos"], Vector3(0, float(b["angle"]), 0))


## Le poste d'une énigme, dans les matières de sa salle : la table, le panneau encadré, le titre et
## la consigne. Rend le repère de la face écrite, origine au milieu du bas.
func _poste(id: String, haut := 1.0) -> Transform3D:
	var b: Dictionary = CentreControle.BORNES[id]
	var l: float = b["largeur"]
	var t := repere(id)
	var lot := _lot(id)
	var h := CentreControle.H_POSTE
	var p := CentreControle.PROFONDEUR_POSTE
	var corps := Fab.simple("poste_corps_" + id, b["corps"], 0.7)
	var bord := Fab.simple("poste_bord_" + id, b["bord"], 0.5)
	lot.boite(Vector3(l - 0.1, 0.08, p - 0.1), t * Fab.t_pos(Vector3(0, 0.04, 0)), Fab.simple("poste_socle_ct", Color("#1c1c1c"), 0.8))
	lot.boite(Vector3(l - 0.04, h - 0.12, p - 0.04), t * Fab.t_pos(Vector3(0, 0.08 + (h - 0.12) / 2, 0)), corps)
	lot.boite(Vector3(l, 0.04, p), t * Fab.t_pos(Vector3(0, h - 0.02, 0)), bord)
	# Façade : trois panneaux en relief, avec une prise de main.
	var lp := (l - 0.16) / 3
	for i in 3:
		var x := (i - 1) * (lp + 0.02)
		lot.boite(Vector3(lp, h - 0.26, 0.012), t * Fab.t_pos(Vector3(x, 0.45, p / 2 - 0.014)), corps)
		lot.boite(Vector3(0.14, 0.018, 0.014), t * Fab.t_pos(Vector3(x, 0.68, p / 2 - 0.004)), bord)
	Fab.collision(centre.monde, Vector3(l, h, p), t * Vector3(0, h / 2, 0), Vector3(0, float(b["angle"]), 0))
	var bas := h + 0.06
	lot.boite(Vector3(l, haut, 0.04), t * Fab.t_pos(Vector3(0, bas + haut / 2, -0.24)), _papier())
	for x in [-l / 2, l / 2]:
		lot.boite(Vector3(0.04, haut + 0.1, 0.06), t * Fab.t_pos(Vector3(x, bas + haut / 2 - 0.01, -0.24)), bord)
	for y in [bas - 0.015, bas + haut + 0.015]:
		lot.boite(Vector3(l, 0.035, 0.06), t * Fab.t_pos(Vector3(0, y, -0.24)), bord)
	Fab.collision(centre.monde, Vector3(l, haut, 0.04), t * Vector3(0, bas + haut / 2, -0.24), Vector3(0, float(b["angle"]), 0))
	var face := t * Fab.t_pos(Vector3(0, bas, -0.219))
	_ecrire(face, b["titre"], Vector3(0, haut - 0.07, 0), 62)
	_ecrire(face, b["consigne"], Vector3(0, haut - 0.145, 0), 34, l - 0.06)
	return face


## Une forme plate, face vers +Z.
static func _forme(n: Node3D, forme: String, pos: Vector3, taille: float, couleur := Color.TRANSPARENT) -> void:
	var c: Color = FORMES[forme] if couleur.a == 0.0 else couleur
	var m := Fab.simple("forme_ct_" + c.to_html(false), c, 0.7)
	match forme:
		"rond":
			Fab.cylindre(n, taille / 2, 0.004, pos, m, Vector3(90, 0, 0), 28)
		"carre":
			Fab.boite(n, Vector3(taille * 0.88, taille * 0.88, 0.004), pos, m)
		"losange":
			Fab.boite(n, Vector3(taille * 0.76, taille * 0.76, 0.004), pos, m, Vector3(0, 0, 45))
		"triangle":
			var mi := MeshInstance3D.new()
			var p := PrismMesh.new()
			p.size = Vector3(taille, taille * 0.9, 0.004)
			mi.mesh = p
			mi.material_override = m
			mi.position = pos
			n.add_child(mi)


func _noeud(t: Transform3D) -> Node3D:
	var n := Node3D.new()
	n.transform = t
	centre.add_child(n)
	return n


# =========================================================================
# Pièces et cases (E65, E67, E70)
# =========================================================================

func _piece(id: String, t: Transform3D) -> void:
	var o := Objet.new()
	o.id_objet = id
	o.nom = PIECES[id][0]
	o.name = id
	o.essentiel = true
	o.matiere = {"E65": "plastique", "E67": "plastique", "E70": "papier"}[id.left(3)]
	o.mass = 0.15
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = PIECES[id][1]
	cs.shape = b
	o.add_child(cs)
	var dessin := Node3D.new()
	dessin.transform = Fab.t_pos(Vector3.ZERO, Vector3(-90, 0, 0))
	o.add_child(dessin)
	_apparence(dessin, id)
	centre.objets_noeud.add_child(o)
	o.global_transform = t
	o.ancre_secours = t
	pieces[id] = o


## Le dessin d'une pièce, face vers +Z : le même en main et dans sa case.
static func _apparence(n: Node3D, id: String) -> void:
	var t: Vector3 = PIECES[id][1]
	var z := t.y / 2 + 0.0012
	var plat := Vector3(t.x, t.z, t.y)
	match id.left(3):
		"E65":
			Fab.boite(n, plat, Vector3.ZERO, Fab.simple("jeton_ct", Color("#f3efe2"), 0.5))
			_forme(n, JETONS[id][0], Vector3(0, 0.022, t.y / 2), 0.085)
			Fab.texte(n, JETONS[id][1], Vector3(0, -0.056, z), 38, 0.0008)
		"E67":
			var b: Array = BANDES[id.right(1)]
			Fab.boite(n, plat, Vector3.ZERO, Fab.simple("bande_ct", Color("#e6d9b8"), 0.6))
			Fab.texte(n, "BANDE " + id.right(1), Vector3(0, 0.02, z), 44, 0.0009)
			for c in 2:
				var x := -0.135 if c == 0 else 0.135
				if b[c] != "":
					_forme(n, b[c], Vector3(x, 0.01, t.y / 2), 0.065)
				else:
					Fab.texte(n, "DÉBUT" if c == 0 else "FIN", Vector3(x, 0.01, z), 30, 0.0008, Vector3.ZERO, Color("#7a2a22"))
			Fab.boite(n, Vector3(t.x, 0.012, 0.002), Vector3(0, -0.06, t.y / 2), Fab.simple("bord_bande_ct", Color("#4a2f22"), 0.4))
		"E70":
			Fab.boite(n, plat, Vector3.ZERO, Fab.m_papier())
			Fab.texte(n, str(PIECES[id][0]).to_upper(), Vector3(0, 0.05, z), 32, 0.0008, Vector3.ZERO, Color("#7a2a22"))
			Fab.texte(n, PREUVES[id], Vector3(0, -0.018, z), 38, 0.0008)


func _case(id: String, t: Transform3D, taille: Vector2) -> void:
	var etape := id.left(3)
	var b := _bouton("Case_" + id, NOMS_CASES[id], t, Vector3(taille.x, taille.y, 0.05))
	Fab.boite(b, Vector3(taille.x, taille.y, 0.006), Vector3.ZERO, Fab.simple("fond_case_ct", Color("#c4bda6"), 0.9))
	b.add_to_group("reception")
	b.point_reception = Vector3(0, 0, 0.04)
	b.rayon_reception = 0.13
	b.condition_recevoir = func(o): return _accepte(etape, o) and not contenu.has(id)
	b.sur_recevoir = func(o): placer(id, o)
	b.fn_invite = func(tenu):
		var nom: String = NOMS_CASES[id]
		if centre.faits.has(etape):
			return "%s : %s" % [nom, PIECES[contenu[id]][0]]
		if _accepte(etape, tenu):
			return "%s : %s %s" % [nom, "échanger avec" if contenu.has(id) else "placer", tenu.nom]
		return "%s : reprendre %s" % [nom, PIECES[contenu[id]][0]] if contenu.has(id) else "%s (vide)" % nom
	b.sur_activer = func(tenu):
		if centre.faits.has(etape):
			Jeu.dire("C'est déjà validé.", 2.0)
		elif _accepte(etape, tenu):
			placer(id, tenu)
		elif contenu.has(id):
			retirer(id)
		else:
			Jeu.dire("Cette place attend une pièce de cette table.", 2.5)


func _accepte(etape: String, o: Objet) -> bool:
	return o != null and pieces.has(o.id_objet) and o.id_objet.begins_with(etape) and not centre.faits.has(etape)


## Une pièce dans une case, juste ou non : elle y reste. Celle qui y était revient à son départ.
func placer(id: String, o: Objet, avec_son := true) -> bool:
	if not _accepte(id.left(3), o) or o.consomme:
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
	if not contenu.has(id) or centre.faits.has(id.left(3)):
		return false
	var o: Objet = pieces[contenu[id]]
	_rendre(id)
	_clic("Case_" + id)
	Jeu.dire("%s : de retour à sa place de départ." % o.nom, 2.5)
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
	v.position = Vector3(0, 0, 0.004 + (PIECES[contenu[id]][1] as Vector3).y / 2)
	_apparence(v, contenu[id])
	boutons["Case_" + id].add_child(v)
	_visuels[id] = v


func _clic(nom: String, son := "sfx_clic") -> void:
	Sons.jouer(son, (boutons[nom] as Node3D).global_position, -8.0)


## Étape encore à faire, et tout ce qu'il faut avant est fait. Sinon le poste le dit.
func _peut_valider(etape: String) -> bool:
	if centre.faits.has(etape):
		return false
	var raison := centre.manque(CentreControle.BORNES[etape]["si"])
	if raison != "":
		return _refus(etape, raison)
	return true


func _refus(etape: String, texte: String) -> bool:
	centre.refuser(boutons["Valider_" + etape], texte)
	return false


static func _s(n: int) -> String:
	return "s" if n > 1 else ""


## Les pièces d'une étape : toutes posées et toutes justes ? Sinon, dit combien.
func _pieces_justes(etape: String) -> bool:
	var justes := 0
	var posees := 0
	for c in CASES[etape]:
		var id := "%s_%s" % [etape, c]
		if contenu.has(id):
			posees += 1
			justes += int(contenu[id] == "%s_%s" % [etape, CASES[etape][c]])
	var total: int = CASES[etape].size()
	if posees < total:
		return _refus(etape, "Il reste %d place%s vide%s." % [total - posees, _s(total - posees), _s(total - posees)])
	if justes < total:
		return _refus(etape, "%s sur %d à la bonne place. Tout reste posé, tu peux échanger." % ["Aucune pièce" if justes == 0 else str(justes), total])
	return true


func verifier(etape: String) -> bool:
	if not _peut_valider(etape):
		return false
	match etape:
		"E65", "E67":
			if not _pieces_justes(etape):
				return false
		"E66":
			var justes := range(4).filter(func(i): return fils[i] >= 0 and _compatible(i, fils[i])).size()
			if fils.has(-1):
				var n := fils.count(-1)
				return _refus(etape, "Il reste %d ligne%s sans prise." % [n, _s(n)])
			if justes < 4:
				return _refus(etape, "%s. Les fils restent en place, relis les deux règles." % ("Aucune ligne ne passe" if justes == 0 else "%d ligne%s sur 4 passe%s" % [justes, _s(justes), "nt" if justes > 1 else ""]))
		"E68":
			if negatif[2] == 1:
				return _refus(etape, "L'horloge n'est pas du même côté sur les deux images.")
			if negatif[0] != 0 or negatif[1] != 0:
				return _refus(etape, "Les croix des coins ne se recouvrent pas encore.")
			if place < 0:
				return _refus(etape, "Les deux images se recouvrent. Montre maintenant la place qui diffère.")
			if place != PLACE_EFFACEE:
				return _refus(etape, "À la place %s, les deux images disent la même chose." % "ABCDE"[place])
		"E69":
			if natures.has(-1):
				var n := natures.count(-1)
				return _refus(etape, "Il reste %d document%s à classer." % [n, _s(n)])
			var justes := range(6).filter(func(i): return natures[i] == DOCUMENTS[i][2]).size()
			if justes < 6:
				return _refus(etape, "%s sur 6 bien classé%s. Demande-toi quand chacun a été écrit." % ["Aucun document" if justes == 0 else "%d document%s" % [justes, _s(justes)], _s(justes)])
		"E70":
			if not _pieces_justes(etape):
				return false
			if gardee_c < 0:
				return _refus(etape, "Les preuves sont bien placées. Choisis maintenant la conclusion à garder.")
			if gardee_c != BONNE_CONCLUSION:
				return _refus(etape, "La preuve posée sous cette conclusion dit le contraire.")
		"E71":
			if choix < 0:
				return _refus(etape, "Choisis d'abord une des trois cartes. Il n'y a pas de piège.")
	return centre.valider(etape)


func _valider_touche(etape: String, t: Transform3D, texte := "VALIDER") -> void:
	_touche("Valider_" + etape, texte, t, Vector2(0.28, 0.08), func(): verifier(etape), VALIDE, 38)


# =========================================================================
# E65 : le planning
# =========================================================================

func _e65() -> void:
	var face := _poste("E65")
	var t := repere("E65")
	var i := 0
	for c in CASES["E65"]:
		var x := -0.75 + i * 0.5
		_case("E65_" + c, face * Fab.t_pos(Vector3(x, 0.42, 0.004)), Vector2(0.22, 0.22))
		_ecrire(face, "POSTE " + c, Vector3(x, 0.6, 0), 50)
		i += 1
	_ecrire(face, "POSTE 5 : supprimé à 15 h 20.", Vector3(-0.62, 0.14, 0), 34, 0.0, Color("#7a2a22"))
	_valider_touche("E65", face * Fab.t_pos(Vector3(0.1, 0.14, 0.012)))
	i = 0
	for id in JETONS:
		_piece(id, t * Fab.t_pos(Vector3(-0.6 + i * 0.4, CentreControle.H_POSTE + 0.011, 0.08)))
		i += 1
	# Le grand plan : la salle vue d'en haut, nord en haut, quatre numéros et ce qu'il y a autour.
	var m := Fab.t_pos(Vector3(189.4, 1.13, 19.70), Vector3(0, 180, 0))
	var lot := _lot("E65")
	lot.boite(Vector3(2.7, 1.42, 0.02), m, _papier())
	_ecrire(m, "LA SALLE DES POSTES, VUE D'EN HAUT", Vector3(0, 0.6, 0.012), 72)
	var encre := Fab.simple("trait_plan_ct", Color("#23424a"), 0.8)
	for y in [-0.5, 0.42]:
		lot.boite(Vector3(1.9, 0.016, 0.004), m * Fab.t_pos(Vector3(0, y, 0.012)), encre)
	for x in [-0.95, 0.95]:
		lot.boite(Vector3(0.016, 0.92, 0.004), m * Fab.t_pos(Vector3(x, -0.04, 0.012)), encre)
	for p in [["1", Vector3(0.28, 0.25, 0), "PORTE DES RELAIS", 0.12], ["2", Vector3(-0.42, 0.25, 0), "HORLOGES", 0.12], ["3", Vector3(-0.72, -0.27, 0), "CASIER", 0.12], ["4", Vector3(0.44, -0.04, 0), "FAUTEUIL", -0.13]]:
		var pos: Vector3 = p[1]
		lot.cylindre(0.065, 0.004, m * Fab.t_pos(pos + Vector3(0, 0, 0.012), Vector3(90, 0, 0)), encre, 24)
		_ecrire(m, p[0], pos + Vector3(0, 0, 0.016), 80, 0.0, Color("#f3efe2"))
		_ecrire(m, p[2], pos + Vector3(0, p[3], 0.012), 56)
	_ecrire(m, "TU ES ICI", Vector3(-0.05, -0.42, 0.012), 52, 0.0, Color("#7a2a22"))
	for a in [["N94", Vector3(183.4, 1.5, 9.105), 0.0, "losange", "VOIX"], ["N95", Vector3(180.105, 1.85, 18.2), 90.0, "carre", "COPIE"], ["N96", Vector3(187.6, 1.5, 9.105), 0.0, "triangle", "FILS"]]:
		var q := Fab.t_pos(a[1], Vector3(0, a[2], 0))
		lot.boite(Vector3(0.6, 0.42, 0.02), q, _papier())
		_forme(_noeud(q), a[3], Vector3(0, 0.06, 0.012), 0.2)
		_ecrire(q, a[4], Vector3(0, -0.13, 0.012), 70)
		_lisible(a[0], q * Fab.t_pos(Vector3(0, 0, 0.02)), Vector2(0.6, 0.42))


# =========================================================================
# E66 : les relais
# =========================================================================

static func _compatible(l: int, p: int) -> bool:
	return LIGNES[l][0] == PRISES[p][0] and LIGNES[l][1] != PRISES[p][1]


func _e66() -> void:
	var face := _poste("E66", 1.1)
	for cote in 2:
		var liste: Array = LIGNES if cote == 0 else PRISES
		for i in 4:
			var k := i
			var nom := ("Ligne_%d" if cote == 0 else "Prise_%d") % i
			var d: Array = liste[i]
			var t := face * Fab.t_pos(Vector3(-0.68 if cote == 0 else 0.68, 0.76 - i * 0.15, 0.012))
			var b := _touche(nom, "%s\n%s %s" % [d[2], str(d[0]).to_upper(), "CARRÉ" if d[1] == "carre" else "ROND"], t, Vector2(0.56, 0.125), func(): (prendre_ligne(k) if cote == 0 else brancher(k)), Color("#e8e2cf"), 34)
			(_textes[nom] as Label3D).position.x = -0.06 if cote == 0 else 0.06
			_forme(b, d[1], Vector3(0.215 if cote == 0 else -0.215, 0, 0.013), 0.09, COULEURS[d[0]])
			b.nom = ("Prendre la ligne : " if cote == 0 else "Brancher ici : ") + str(d[2]).to_lower()
			if cote == 0:
				_marque(nom, Vector2(0.56, 0.125), "TENUE", Vector3(-0.225, 0.045, 0))
	for i in 4:
		var c := Node3D.new()
		c.transform = face
		centre.add_child(c)
		_cables.append(c)
	_valider_touche("E66", face * Fab.t_pos(Vector3(0, 0.13, 0.012)), "METTRE EN LIGNE")
	(_textes["Valider_E66"] as Label3D).font_size = 26
	var r := [["N97", Vector3(186.5, 1.5, -0.235), 0.0, "RÈGLE N° 1\nLa couleur ne change jamais."], ["N98", Vector3(183.5, 1.55, 8.895), 180.0, "RÈGLE N° 2\nLa forme se retourne toujours.\nRond devient carré,\ncarré devient rond."]]
	for a in r:
		var q := Fab.t_pos(a[1], Vector3(0, a[2], 0))
		_lot("E66").boite(Vector3(0.86, 0.46, 0.012), q, _papier())
		_ecrire(q, a[3], Vector3(0, 0, 0.008), 50)
		_lisible(a[0], q * Fab.t_pos(Vector3(0, 0, 0.016)), Vector2(0.86, 0.46))


func prendre_ligne(i: int) -> void:
	if centre.faits.has("E66"):
		return
	# Reprendre une ligne branchée la débranche.
	ligne = -1 if ligne == i else i
	fils[i] = -1
	_clic("Ligne_%d" % i)
	_montrer()
	enregistrer()


func brancher(p: int) -> void:
	if centre.faits.has("E66"):
		return
	if ligne < 0:
		Jeu.dire("Prends d'abord une ligne, à gauche.", 2.5)
		return
	var avant := fils.find(p)
	if avant >= 0:
		fils[avant] = -1
	fils[ligne] = p
	ligne = -1
	_clic("Prise_%d" % p, "sfx_fixation")
	_montrer()
	enregistrer()


func _montrer_cables() -> void:
	for i in 4:
		var c: Node3D = _cables[i]
		for e in c.get_children():
			e.queue_free()
		if fils[i] < 0:
			continue
		var a := Vector2(-0.4, 0.76 - i * 0.15)
		var b := Vector2(0.4, 0.76 - fils[i] * 0.15)
		var m := Fab.simple("cable_ct_" + str(LIGNES[i][0]), COULEURS[LIGNES[i][0]], 0.6)
		var z := 0.016 + i * 0.014
		Fab.boite(c, Vector3(a.distance_to(b), 0.016, 0.012), Vector3(0, (a.y + b.y) / 2, z), m, Vector3(0, 0, rad_to_deg((b - a).angle())))
		for q in [a, b]:
			Fab.cylindre(c, 0.018, 0.03 + z, Vector3(q.x, q.y, z / 2), Fab.simple("fiche_ct", Color("#2a2a2a"), 0.5), Vector3(90, 0, 0), 14)


# =========================================================================
# E67 : la conversation coupée
# =========================================================================

func _e67() -> void:
	var face := _poste("E67", 1.18)
	var t := repere("E67")
	_lot("E67").boite(Vector3(2.04, 0.44, 0.008), face * Fab.t_pos(Vector3(0, 0.74, 0.004)), Fab.m_papier())
	_ecrire(face, texte_note("N99"), Vector3(0, 0.74, 0.009), 42)
	_lisible("N99", face * Fab.t_pos(Vector3(0, 0.74, 0.018)), Vector2(2.04, 0.44))
	for i in 5:
		var x := -0.84 + i * 0.42
		_case("E67_%d" % (i + 1), face * Fab.t_pos(Vector3(x, 0.32, 0.004)), Vector2(0.39, 0.19))
		_ecrire(face, str(i + 1), Vector3(x, 0.46, 0), 46)
		_piece("E67_" + "ABCDE"[i], t * Fab.t_pos(Vector3(x, CentreControle.H_POSTE + 0.008, 0.1)))
	_valider_touche("E67", face * Fab.t_pos(Vector3(0, 0.13, 0.012)), "RECOLLER")


# =========================================================================
# E68 : les traces
# =========================================================================

const IMAGE := Vector3(-0.32, 0.55, 0.0)


func _e68() -> void:
	var face := _poste("E68", 1.12)
	var lot := _lot("E68")
	lot.boite(Vector3(1.2, 0.6, 0.006), face * Fab.t_pos(IMAGE + Vector3(0, 0, 0.003)), Fab.emissif("verre_ct", Color("#e9e4d2"), 0.5))
	var tirage := _noeud(face * Fab.t_pos(IMAGE + Vector3(0, 0, 0.008)))
	_image(tirage, false)
	_negatif = _noeud(face)
	_image(_negatif, true)
	for i in 5:
		var k := i
		var nom := "Place_%d" % i
		_touche(nom, "ABCDE"[i], face * Fab.t_pos(Vector3(IMAGE.x - 0.4 + i * 0.2, 0.17, 0.012)), Vector2(0.16, 0.08), func(): montrer_place(k), Color("#e8e2cf"), 44).nom = "Montrer la place " + "ABCDE"[i]
		_marque(nom, Vector2(0.16, 0.08), "ICI", Vector3(0.05, 0.022, 0))
	var u := Vector3(0.62, 0.62, 0.012)
	_ecrire(face, "LE NÉGATIF", u + Vector3(0, 0.215, -0.01), 38)
	for d in [["Haut", "HAUT", Vector3(0, 0.12, 0), 0, 1], ["Gauche", "GAUCHE", Vector3(-0.15, 0, 0), -1, 0], ["Droite", "DROITE", Vector3(0.15, 0, 0), 1, 0], ["Bas", "BAS", Vector3(0, -0.12, 0), 0, -1]]:
		var dx: int = d[3]
		var dy: int = d[4]
		_touche(d[0], d[1], face * Fab.t_pos(u + d[2]), Vector2(0.24, 0.09), func(): glisser(dx, dy), TOUCHE, 34).nom = "Glisser le négatif : " + str(d[1]).to_lower()
	_touche("Retourner", "RETOURNER", face * Fab.t_pos(Vector3(0.62, 0.36, 0.012)), Vector2(0.36, 0.08), retourner, Color("#bcd0dc"), 34).nom = "Retourner le négatif"
	_valider_touche("E68", face * Fab.t_pos(Vector3(0.62, 0.17, 0.012)))


## Le tirage (silhouettes pleines, sombres) ou le négatif (contours clairs). Même dessin, sauf D.
func _image(n: Node3D, en_negatif: bool) -> void:
	var m := Fab.simple("negatif_ct", Color("#c2371f"), 0.7) if en_negatif else Fab.simple("tirage_ct", Color("#4a453d"), 0.9)
	var z := 0.0
	# Un seul maillage par image : elle ne coûte qu'un appel de dessin.
	var lot := Fab.Lot.new()
	# Les croix des quatre coins.
	for x in [-0.5, 0.5]:
		for y in [-0.2, 0.2]:
			lot.boite(Vector3(0.07, 0.008, 0.002), Fab.t_pos(Vector3(x, y, z)), m)
			lot.boite(Vector3(0.008, 0.07, 0.002), Fab.t_pos(Vector3(x, y, z)), m)
	Fab.texte(n, "NÉGATIF 17-A" if en_negatif else "TIRAGE 17-B", Vector3(0.24 if en_negatif else -0.24, -0.24, 0.002), 44, 0.0009, Vector3.ZERO, Color("#c2371f") if en_negatif else Color("#4a453d"))
	var plein := func(taille: Vector2, pos: Vector3):
		if not en_negatif:
			lot.boite(Vector3(taille.x, taille.y, 0.002), Fab.t_pos(pos), m)
			return
		for s in [-1.0, 1.0]:
			lot.boite(Vector3(taille.x, 0.007, 0.002), Fab.t_pos(pos + Vector3(0, s * taille.y / 2, 0)), m)
			lot.boite(Vector3(0.007, taille.y, 0.002), Fab.t_pos(pos + Vector3(s * taille.x / 2, 0, 0)), m)
	var rond := func(rayon: float, pos: Vector3):
		if not en_negatif:
			lot.cylindre(rayon, 0.002, Fab.t_pos(pos, Vector3(90, 0, 0)), m, 20)
			return
		for k in 16:
			var ang := k * 22.5
			lot.boite(Vector3(rayon * 0.42, 0.007, 0.002), Fab.t_pos(pos + Vector3(sin(deg_to_rad(ang)), cos(deg_to_rad(ang)), 0) * rayon, Vector3(0, 0, -ang)), m)
	# L'horloge, à gauche seulement : elle dit si le négatif est à l'envers.
	rond.call(0.05, Vector3(-0.3, 0.2, z))
	plein.call(Vector2(0.96, 0.03), Vector3(0, -0.15, z))
	for i in 5:
		var x := -0.4 + i * 0.2
		var h: float = TAILLES[i]
		if i == PLACE_EFFACEE and not en_negatif:
			# La plante : un pot et cinq feuilles.
			plein.call(Vector2(0.07, 0.07), Vector3(x, -0.095, z))
			for a in [-50.0, -25.0, 0.0, 25.0, 50.0]:
				lot.boite(Vector3(0.018, 0.13, 0.002), Fab.t_pos(Vector3(x + sin(deg_to_rad(a)) * 0.065, -0.06 + cos(deg_to_rad(a)) * 0.065, z), Vector3(0, 0, -a)), m)
			continue
		plein.call(Vector2(0.1, h - 0.1), Vector3(x, -0.13 + (h - 0.1) / 2, z))
		rond.call(0.036, Vector3(x, -0.13 + h - 0.06, z))
	lot.valider(n, "Image", CentreControle.COUCHES["traces"])


func glisser(dx: int, dy: int) -> void:
	if centre.faits.has("E68"):
		return
	negatif[0] = clampi(negatif[0] + dx, -LIMITE_NEGATIF, LIMITE_NEGATIF)
	negatif[1] = clampi(negatif[1] + dy, -LIMITE_NEGATIF, LIMITE_NEGATIF)
	_clic("Retourner")
	_montrer()
	enregistrer()


func retourner() -> void:
	if centre.faits.has("E68"):
		return
	negatif[2] = 1 - int(negatif[2])
	_clic("Retourner")
	_montrer()
	enregistrer()


func montrer_place(i: int) -> void:
	if centre.faits.has("E68"):
		return
	place = -1 if place == i else i
	_clic("Place_%d" % i)
	_montrer()
	enregistrer()


# =========================================================================
# E69 : le calendrier
# =========================================================================

func _e69() -> void:
	var face := _poste("E69", 1.18)
	for i in 6:
		var y := 0.9 - i * 0.118
		var k := i
		_ecrire(face, "%d. %s" % [i + 1, DOCUMENTS[i][0]], Vector3(-0.45, y, 0), 44)
		_touche("Nature_%d" % i, "?", face * Fab.t_pos(Vector3(0.52, y, 0.012)), Vector2(0.62, 0.1), func(): classer(k), Color("#e8e2cf"), 44).fn_invite = func(_tenu): return "Changer la nature du document %d" % (k + 1)
	_ecrire(face, "Les documents sont derrière toi,\nsur la table de tri.", Vector3(-0.45, 0.14, 0), 34, 0.0, Color("#3f4a4c"))
	_valider_touche("E69", face * Fab.t_pos(Vector3(0.52, 0.14, 0.012)))
	# La table de tri : un pupitre de lecture posé dessus, tourné vers le poste.
	var m := Fab.t_pos(Vector3(210.0, 1.08, 4.0), Vector3(-35, 180, 0))
	var lot := _lot("E69")
	lot.boite(Vector3(2.0, 0.56, 0.02), m, Fab.simple("lutrin_ct", Color("#7f9c8c"), 0.6))
	for x in [-0.8, 0.8]:
		lot.boite(Vector3(0.04, 0.3, 0.04), Fab.t_pos(Vector3(210.0 + x, 0.94, 4.1)), Fab.simple("lutrin_ct", Color("#7f9c8c"), 0.6))
	for i in 6:
		var q := m * Fab.t_pos(Vector3(-0.66 + (i % 3) * 0.66, 0.135 - (i / 3) * 0.27, 0.012))
		lot.boite(Vector3(0.63, 0.255, 0.004), q, Fab.m_papier())
		_ecrire(q, "%d. %s" % [i + 1, str(DOCUMENTS[i][0]).to_upper()], Vector3(0, 0.102, 0.003), 32, 0.0, Color("#7a2a22"))
		_ecrire(q, DOCUMENTS[i][1], Vector3(0, -0.02, 0.003), 34, 0.6)
	_lisible("C92", m * Fab.t_pos(Vector3(0, 0, 0.03)), Vector2(2.0, 0.56))


func classer(i: int) -> void:
	if centre.faits.has("E69"):
		return
	natures[i] = (int(natures[i]) + 1) % NATURES.size()
	_clic("Nature_%d" % i)
	_montrer()
	enregistrer()


# =========================================================================
# E70 : les trois conclusions
# =========================================================================

func _e70() -> void:
	var face := _poste("E70", 1.12)
	var t := repere("E70")
	for i in 3:
		var x := -0.68 + i * 0.68
		var k := i
		_lot("E70").boite(Vector3(0.62, 0.2, 0.006), face * Fab.t_pos(Vector3(x, 0.78, 0.003)), Fab.m_papier())
		_ecrire(face, "CONCLUSION %d" % (i + 1), Vector3(x, 0.85, 0.008), 28, 0.0, Color("#7a2a22"))
		_ecrire(face, CONCLUSIONS[i], Vector3(x, 0.765, 0.008), 44)
		_ecrire(face, "LA PREUVE QUI EN PARLE", Vector3(x, 0.64, 0), 28)
		_case("E70_%d" % (i + 1), face * Fab.t_pos(Vector3(x, 0.52, 0.004)), Vector2(0.39, 0.19))
		var nom := "Garder_%d" % i
		_touche(nom, "GARDER", face * Fab.t_pos(Vector3(x, 0.345, 0.012)), Vector2(0.4, 0.09), func(): garder(k), Color("#e8e2cf"), 38).nom = "Garder la conclusion %d" % (i + 1)
		_marque(nom, Vector2(0.4, 0.09), "CHOISIE", Vector3(0.148, 0.031, 0))
	_valider_touche("E70", face * Fab.t_pos(Vector3(0, 0.14, 0.012)))
	var n := 0
	for id in PREUVES:
		_piece(id, t * Fab.t_pos(Vector3(-0.6 + n * 0.6, CentreControle.H_POSTE + 0.007, 0.1)))
		n += 1


func garder(i: int) -> void:
	if centre.faits.has("E70"):
		return
	gardee_c = -1 if gardee_c == i else i
	_clic("Garder_%d" % i)
	_montrer()
	enregistrer()


# =========================================================================
# E71 : le choix, et le mot du dernier sas
# =========================================================================

func _e71() -> void:
	var face := _poste("E71")
	for i in 3:
		var x := -0.66 + i * 0.66
		var k := i
		var nom := "Choix_%d" % i
		_touche(nom, CHOIX[i][1], face * Fab.t_pos(Vector3(x, 0.55, 0.012)), Vector2(0.58, 0.24), func(): choisir(k), Color("#dfe6f2"), 52)
		_marque(nom, Vector2(0.58, 0.24), "CHOISI", Vector3(0.2, 0.1, 0))
		_ecrire(face, CHOIX[i][2], Vector3(x, 0.35, 0), 36)
	_valider_touche("E71", face * Fab.t_pos(Vector3(0, 0.14, 0.012)), "CONFIRMER")


func choisir(i: int) -> void:
	if centre.faits.has("E71"):
		return
	choix = -1 if choix == i else i
	_clic("Choix_%d" % i)
	_montrer()
	enregistrer()


func _mot_du_sas() -> void:
	var q := Fab.t_pos(Vector3(233.0, 1.55, 17.895), Vector3(0, 180, 0))
	(centre.lots["sas_sortie"] as Fab.Lot).boite(Vector3(1.1, 0.7, 0.012), q, Fab.m_papier())
	_textes["Mot"] = _ecrire(q, "", Vector3(0, 0, 0.008), 50, 1.0, Color("#1f3f8f"))
	_lisible("C94", q * Fab.t_pos(Vector3(0, 0, 0.018)), Vector2(1.1, 0.7))


# =========================================================================
# État visible
# =========================================================================

func _montrer() -> void:
	_montrer_cables()
	for i in 4:
		(_marques["Ligne_%d" % i] as Node3D).visible = ligne == i
	_negatif.transform = repere("E68") * Fab.t_pos(Vector3(0, CentreControle.H_POSTE + 0.06, -0.219)) * Fab.t_pos(IMAGE + Vector3(negatif[0] * PAS_NEGATIF, negatif[1] * PAS_NEGATIF, 0.014), Vector3(0, 180.0 * negatif[2], 0))
	for i in 5:
		(_marques["Place_%d" % i] as Node3D).visible = place == i
	for i in 6:
		(_textes["Nature_%d" % i] as Label3D).text = "?" if natures[i] < 0 else NATURES[natures[i]]
	for i in 3:
		(_marques["Garder_%d" % i] as Node3D).visible = gardee_c == i
		(_marques["Choix_%d" % i] as Node3D).visible = choix == i
	(_textes["Mot"] as Label3D).text = texte_note("C94") if centre.faits.has("E71") else ""


## Une étape faite montre sa réponse et n'en bouge plus.
func figer(etape: String) -> void:
	if CASES.has(etape):
		# D'abord les pièces mal placées, rendues ; ensuite les bonnes. Aucune ne peut disparaître.
		for c in CASES[etape]:
			var id := "%s_%s" % [etape, c]
			if contenu.has(id) and contenu[id] != "%s_%s" % [etape, CASES[etape][c]]:
				_rendre(id)
		for c in CASES[etape]:
			var id := "%s_%s" % [etape, c]
			if not contenu.has(id):
				contenu[id] = "%s_%s" % [etape, CASES[etape][c]]
				(pieces[contenu[id]] as Objet).consommer()
			_montrer_case(id)
	match etape:
		"E66":
			ligne = -1
			for i in 4:
				fils[i] = range(4).filter(func(p): return _compatible(i, p))[0]
		"E67":
			_ajouter("N99")
		"E68":
			negatif = [0, 0, 0]
			place = PLACE_EFFACEE
			_ajouter("C91")
		"E69":
			natures = DOCUMENTS.map(func(d): return d[2])
			_ajouter("C92")
		"E70":
			gardee_c = BONNE_CONCLUSION
			_ajouter("C93")
		"E71":
			choix = maxi(choix, 0)
	_montrer()


# =========================================================================
# Aides et fichier de la visite
# =========================================================================

func demander_aide() -> String:
	var id := centre.etape_courante()
	if id == "":
		return "Plus rien à résoudre ici."
	var n := mini(int(aides.get(id, 0)) + 1, 3)
	aides[id] = n
	enregistrer()
	return AIDES[id][n - 1]


func etat() -> Dictionary:
	var d := etat_decor()
	d.merge({"faits": centre.faits.duplicate(), "duree": centre.duree, "notes": notes.duplicate(), "aides": aides.duplicate()})
	d["extras"].merge({"preuves": centre.extras.preuves.duplicate(), "betises": centre.extras.betises.duplicate()})
	return d


## Ce que seul le décor sait : c'est aussi tout ce que la campagne range pour lui (v76).
func etat_decor() -> Dictionary:
	# Tant que le corps n'est pas suivi (reprise, casque pas encore prêt), on garde l'endroit de reprise.
	var c := centre.corps_joueur()
	var p := c.global_position if c != null else centre.depart
	var cap = centre.cap_depart if c == null else (float(centre.lire_cap.call()) if centre.lire_cap.is_valid() else null)
	return {"version": VERSION_ETAT, "visites": centre.visites.keys(),
		"pos": [p.x, p.z], "cap": cap, "cases": contenu.duplicate(), "fils": fils.duplicate(), "negatif": negatif.duplicate(),
		"place": place, "natures": natures.duplicate(), "gardee": gardee_c, "choix": choix, "extras": centre.extras.etat()}


## Écrit la visite. Faux si rien n'a été écrit ; « echec » dit si c'est une vraie panne.
## Dans la campagne, c'est Jeu qui écrit la partie, avec ses propres essais en cas de panne.
func enregistrer() -> bool:
	_attente = 0.0
	if centre.campagne:
		if not centre.chapitre_fini:
			Jeu.demander_sauvegarde()
		return false
	if not persistant or centre.chapitre_fini or not centre.is_inside_tree():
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
	return not persistant or centre.chapitre_fini or enregistrer()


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


static func _entier(v, defaut: int, mini_: int, maxi_: int) -> int:
	return clampi(int(EnigmesPavillon._nombre(v, defaut)), mini_, maxi_)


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
	if _entier(d.get("version"), 0, 0, 99) != VERSION_ETAT:
		return false
	for id in EnigmesPavillon._liste(d.get("faits")):
		if id is String and ETAPES.has(id) and not centre.faits.has(id) and centre.manque(CentreControle.BORNES[id]["si"]) == "":
			centre.faits.append(id)
	for z in EnigmesPavillon._liste(d.get("visites")):
		if z is String and CentreControle.ZONES.has(z):
			centre.visites[z] = true
	centre.duree = clampf(EnigmesPavillon._nombre(d.get("duree"), 0.0), 0.0, 360000.0)
	choix = _entier(d.get("choix"), -1, -1, CHOIX.size() - 1)
	for n in EnigmesPavillon._liste(d.get("notes")):
		if n is String and NOTES.has(n) and (n != "C94" or centre.faits.has("E71")):
			_ajouter(n)
	var lues = d.get("aides")
	if lues is Dictionary:
		for id in lues:
			if AIDES.has(id):
				aides[id] = _entier(lues[id], 0, 0, 3)
	var cases = d.get("cases")
	if cases is Dictionary:
		for id in cases:
			var p = cases[id]
			if NOMS_CASES.has(id) and p is String and pieces.has(p) and not contenu.has(id):
				placer(id, pieces[p], false)
	var f := EnigmesPavillon._liste(d.get("fils"))
	if f.size() == 4:
		for i in 4:
			var p := _entier(f[i], -1, -1, 3)
			fils[i] = -1 if fils.has(p) else p
	var g := EnigmesPavillon._liste(d.get("negatif"))
	if g.size() == 3:
		for i in 2:
			negatif[i] = _entier(g[i], NEGATIF_DEPART[i], -LIMITE_NEGATIF, LIMITE_NEGATIF)
		negatif[2] = _entier(g[2], 1, 0, 1)
	place = _entier(d.get("place"), -1, -1, 4)
	var n := EnigmesPavillon._liste(d.get("natures"))
	if n.size() == 6:
		for i in 6:
			natures[i] = _entier(n[i], -1, -1, 2)
	gardee_c = _entier(d.get("gardee"), -1, -1, 2)
	for id in centre.faits:
		figer(id)
	centre.remettre_en_etat()
	centre.extras.restaurer(d.get("extras"))
	_montrer()
	var pos := EnigmesPavillon._liste(d.get("pos"))
	if pos.size() == 2:
		centre.choisir_reprise(Vector3(EnigmesPavillon._nombre(pos[0], 0), 0, EnigmesPavillon._nombre(pos[1], 0)), EnigmesPavillon._nombre(d.get("cap"), NAN))
	return true
