class_name ExtrasPavillon
extends Node
## Chapitre 8 : ce qui est facultatif dans le pavillon (v69). Rien ici n'ouvre une porte, ne donne
## une réponse ni ne compte dans la partie : tout est gardé avec la visite.
##
##   P81  registre du programme (réception, derrière le comptoir)
##   P82  étiquette d'une chaise (activités, étagère)
##   P83  copie annotée (souvenirs, porte-documents sur la table)
##   P84  protestation (observation, tiroir au bout du pupitre)
##
##   félicitations  distributeur mural de la réception, trois tickets au plus
##   table          le jeu de mémoire récompense la table (activités)
##   tampon         trois empreintes au plus, la dernière se dénonce (bureau)
##   plante         le rapport de bien-être de la plante (réception)

const PREUVES := {
	"P81": ["Registre du programme", "Hier : 9 h la chanson, 11 h le jardin, 15 h le jeu.\nAujourd'hui : 9 h la chanson, 11 h le jardin, 15 h le jeu.\n\nEn bas de page, à la main :\n« Demande de changement : une promenade. Modification refusée. Motif : ce n'était pas au programme. »"],
	"P82": ["Étiquette de chaise", "CHAISE N° 5\nAttribuée à : (le nom est couvert de blanc)\n\nDessous, une autre écriture :\n« Réattribuée. Nouveau numéro : 0. Ne plus compter. »"],
	"P83": ["Copie annotée", "« Correction administrative n° 17. La ligne des présents a été mise à jour. »\n\nLa date est là, la signature aussi. À la ligne « justification », quelqu'un a écrit :\n« Sans objet. »"],
	"P84": ["Protestation", "Transcription, dossier classé sans suite :\n\n« Votre rapport ne dit pas ce que j'ai vu. J'étais derrière la vitre. Je demande que ma phrase soit gardée telle quelle. »\n\nRéponse du service : « Phrase gardée. Dans un tiroir. »"],
}
const LIEUX_PREUVES := {"P81": "reception", "P82": "activites", "P83": "souvenirs", "P84": "observation"}
const BETISES := {
	"felicitations": "A été félicité d'avoir attendu son tour, seul.",
	"table": "A perdu au jeu de mémoire contre une table.",
	"tampon": "A fait avouer un tampon.",
	"plante": "A consulté le dossier médical d'une plante.",
}
const TICKETS := ["FÉLICITATIONS\nVous avez attendu\nvotre tour.", "FÉLICITATIONS\nVous étiez le seul\ndans la file.", "FÉLICITATIONS\nCeci était\nla dernière."]
const MARQUES := ["ABSOLUMENT CONFORME", "ABSOLUMENT CONFORME", "TAMPON NON CONFORME"]
const RAPPORT_PLANTE := "Résidente : plante verte, pot n° 1.\n\nHumeur : stable.\nParticipation aux activités : silencieuse.\nVisites reçues : une mouche, non déclarée.\nSommeil : non observé, donc bon.\n\nConclusion : absence de plainte. Excellent état."

var pavillon: Pavillon
var preuves: Array = []
var betises: Array = []
var tickets := 0
var marques := 0
var boutons: Dictionary = {}
var _tickets: Array = []
var _marques: Array = []
var _cartes: Array = []
var _brevet: Node3D
var _tiroir: Bouton
var _tampon: Node3D
var _lues: Dictionary = {}
var _tweens: Dictionary = {}
var _fin_gag := -10.0


func _init(p: Pavillon) -> void:
	pavillon = p
	name = "Extras"


func construire() -> void:
	_preuves()
	_distributeur()
	_memoire()
	_bureau()
	_plante()
	montrer()


# =========================================================================
# Outils
# =========================================================================

func _bouton(nom: String, invite: String, t: Transform3D, taille: Vector3, centre := Vector3.ZERO) -> Bouton:
	var b := Bouton.new()
	b.name = nom
	b.nom = invite
	b.transform = t
	pavillon.add_child(b)
	b.forme_boite(taille, centre)
	b.fn_invite = func(_tenu): return invite
	boutons[nom] = b
	return b


## Un modèle Blender porté par un nœud qui peut bouger ; une boîte simple s'il manquait.
func _modele(parent: Node3D, nom: String, secours: Vector3) -> MeshInstance3D:
	var maillage := pavillon.decor.maillage(nom)
	if maillage == null:
		return Fab.boite(parent, secours, Vector3.ZERO, Pavillon.gris())
	var mi := MeshInstance3D.new()
	mi.name = nom
	mi.mesh = maillage
	parent.add_child(mi)
	return mi


func _anime(nom: String) -> Tween:
	if _tweens.has(nom) and (_tweens[nom] as Tween).is_valid():
		(_tweens[nom] as Tween).kill()
	_tweens[nom] = create_tween()
	return _tweens[nom]


func arreter() -> void:
	for nom in _tweens:
		if (_tweens[nom] as Tween).is_valid():
			(_tweens[nom] as Tween).kill()
	_tweens.clear()
	montrer()


## Une réponse à la fois, jamais pendant une annonce ni après la fin.
func _gag_permis() -> bool:
	if pavillon.chapitre_fini or Jeu.temps() < _fin_gag or pavillon.ambiance.voix_en_cours():
		return false
	_fin_gag = Jeu.temps() + 1.0
	return true


func _betise(id: String) -> void:
	if not betises.has(id):
		betises.append(id)
	pavillon.enigmes.enregistrer()


# =========================================================================
# Preuves P81 à P84
# =========================================================================

func _preuves() -> void:
	# Le registre du comptoir : il se lit du côté de l'employé.
	var b := _preuve("P81", Fab.t_pos(Vector3(154.65, 1.0765, 11.95), Vector3(0, 90, 0)), Vector3(0.4, 0.05, 0.28), Vector3(0.16, 0, -0.1))
	for x in [-0.095, 0.095]:
		Fab.texte(b, ("HIER" if x < 0 else "AUJOURD'HUI") + "\n9 h  la chanson\n11 h  le jardin\n15 h  le jeu", Vector3(x, 0.0005, 0), 24, 0.0009, Vector3(-90, 0, 0), Color("#22241f"))
	Fab.boite(b, Vector3(0.002, 0.001, 0.25), Vector3.ZERO, Fab.simple("pli_registre", Color("#8d8268"), 0.9))
	# L'étiquette pend au bord d'une planche.
	b = _preuve("P82", Fab.t_pos(Vector3(146.605, 1.297, 1.6), Vector3(0, 90, 0)), Vector3(0.2, 0.16, 0.04), Vector3(0.075, 0.03, 0.003))
	Fab.boite(b, Vector3(0.18, 0.1, 0.004), Vector3.ZERO, Fab.simple("carton_etiquette", Color("#d8bd84"), 0.9))
	Fab.boite(b, Vector3(0.1, 0.026, 0.002), Vector3(0.02, -0.004, 0.0025), Fab.simple("blanc_etiquette", Color("#f4f1e8"), 0.7))
	Fab.boite(b, Vector3(0.002, 0.045, 0.002), Vector3(0, 0.07, 0), Fab.simple("ficelle", Color("#8d7a58"), 1.0))
	Fab.texte(b, "CHAISE N° 5", Vector3(0, 0.03, 0.0035), 24, 0.0009)
	Fab.texte(b, "nouveau n° : 0", Vector3(0, -0.034, 0.0035), 20, 0.0009, Vector3.ZERO, Color("#a3352c"))
	# Le porte-documents ouvert sur la table, à côté de l'album.
	b = _preuve("P83", Fab.t_pos(Vector3(158.55, 0.751, 1.42), Vector3(0, -8, 0)), Vector3(0.5, 0.05, 0.34), Vector3(0.2, 0.0115, -0.11))
	_modele(b, "PvPorteDocuments", Vector3(0.5, 0.01, 0.34))
	Fab.texte(b, "PRÉSENTS\nautour de la table :\nquatre", Vector3(-0.127, 0.0115, -0.03), 24, 0.0009, Vector3(-90, 0, 0))
	Fab.texte(b, "CORRECTION\nn° 17\n\nJustification :", Vector3(0.127, 0.0115, -0.03), 24, 0.0009, Vector3(-90, 0, 0))
	Fab.texte(b, "sans objet", Vector3(0.127, 0.0115, 0.075), 30, 0.0009, Vector3(-90, 6, 0), Color("#a3352c"))
	# Le tiroir, au bout du pupitre de projection : il s'ouvre, puis la feuille se lit.
	_tiroir = _preuve("P84", _place_tiroir(0.0), Vector3(0.42, 0.17, 0.06), Vector3(0.18, 0.045, 0.017))
	_modele(_tiroir, "PvTiroir", Vector3(0.42, 0.15, 0.02))
	Fab.boite(_tiroir, Vector3(0.21, 0.002, 0.25), Vector3(0, -0.035, -0.15), Fab.m_papier())
	Fab.texte(_tiroir, "PROTESTATION\n\nclassée\nsans suite", Vector3(0, -0.0335, -0.15), 26, 0.0009, Vector3(-90, 0, 0))


static func _place_tiroir(ouvert: float) -> Transform3D:
	return Fab.t_pos(Vector3(161.902 + 0.27 * ouvert, 0.6, 27.6), Vector3(0, 90, 0))


func _preuve(id: String, t: Transform3D, taille: Vector3, pastille: Vector3) -> Bouton:
	var b := _bouton("Preuve_" + id, "", t, taille)
	b.fn_invite = func(_tenu): return ("Relire : " if preuves.has(id) else "Regarder : ") + str(PREUVES[id][0]).to_lower()
	b.sur_activer = func(_tenu): trouver(id)
	# Un petit point vert : déjà lue.
	var p := Fab.boite(b, Vector3(0.012, 0.012, 0.012), pastille, Fab.emissif("voyant_fait", Color("#4fa35a"), 1.4))
	p.name = "Lue"
	_lues[id] = p
	return b


func trouver(id: String) -> void:
	var nouvelle := not preuves.has(id)
	if nouvelle:
		preuves.append(id)
		Jeu.dire("Preuve trouvée : %s (%d sur %d). Elle est dans ton carnet." % [str(PREUVES[id][0]).to_lower(), preuves.size(), PREUVES.size()], 4.0)
		pavillon.enigmes.enregistrer()
	Sons.jouer("sfx_tiroir" if id == "P84" and nouvelle else "sfx_papier", (boutons["Preuve_" + id] as Node3D).global_position, -8.0)
	if id == "P84" and nouvelle:
		_anime("tiroir").tween_method(func(v: float): _tiroir.transform = _place_tiroir(v), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	(_lues[id] as Node3D).visible = true
	lire(id)


func lire(id: String) -> void:
	Jeu.lire(PREUVES[id][0], PREUVES[id][1])


# =========================================================================
# Le distributeur de félicitations
# =========================================================================

func _distributeur() -> void:
	var b := _bouton("Distributeur", "Prendre un ticket de félicitations", Fab.t_pos(Vector3(144.09, 1.35, 11.9), Vector3(0, 90, 0)), Vector3(0.34, 0.48, 0.2), Vector3(0, 0, 0.09))
	_modele(b, "PvDistributeur", Vector3(0.32, 0.46, 0.15))
	Fab.texte(b, "FÉLICITATIONS", Vector3(0, 0.185, 0.1265), 34, 0.0009, Vector3.ZERO, Color("#fdf8ec"))
	Fab.texte(b, "Attendez votre tour.", Vector3(0, 0.152, 0.1265), 22, 0.0009, Vector3.ZERO, Color("#fdf8ec"))
	Fab.texte(b, "PRENEZ\nUN TICKET", Vector3(-0.04, -0.075, 0.1215), 26, 0.0009)
	for i in TICKETS.size():
		var n := Node3D.new()
		n.name = "Ticket_%d" % i
		b.add_child(n)
		Fab.boite(n, Vector3(0.15, 0.1, 0.0015), Vector3.ZERO, Fab.m_papier())
		Fab.texte(n, TICKETS[i], Vector3(0, 0, 0.0012), 18, 0.0009)
		_tickets.append(n)
	b.sur_activer = func(_tenu): prendre_ticket()


## Où finit le ticket i : dans le bac, l'un devant l'autre, le texte lisible.
static func _place_ticket(i: int) -> Transform3D:
	return Fab.t_pos(Vector3(0.012 * (i - 1), -0.135, 0.128 + 0.012 * i), Vector3(-14, 0, 4.0 * (i - 1)))


func prendre_ticket() -> void:
	if not _gag_permis():
		return
	var pos: Vector3 = (boutons["Distributeur"] as Node3D).global_position
	if tickets >= TICKETS.size():
		Sons.jouer("sfx_erreur", pos, -12.0)
		Jeu.dire("Le distributeur est à court de fierté.", 3.0)
		return
	var i := tickets
	tickets += 1
	Sons.jouer("sfx_distributeur", pos, -8.0)
	montrer()
	var sortie := Fab.t_pos(Vector3(0, 0.015, 0.123), Vector3(0, 0, 0))
	var arrivee := _place_ticket(i)
	var n: Node3D = _tickets[i]
	n.transform = sortie
	_anime("ticket").tween_method(func(v: float): n.transform = sortie.interpolate_with(arrivee, v), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	Jeu.dire("« %s »" % (TICKETS[i] as String).replace("FÉLICITATIONS\n", "Félicitations. ").replace("\n", " "), 3.5)
	_betise("felicitations")


# =========================================================================
# Le jeu de mémoire
# =========================================================================

const TABLE_JEUX := Vector3(153.4, 0.75, 6.6)


func _memoire() -> void:
	var t := Fab.t_pos(TABLE_JEUX + Vector3(0, 0, -0.5), Vector3(0, 180, 0))
	var b := _bouton("Memoire", "Retourner deux cartes", t, Vector3(0.62, 0.06, 0.26), Vector3(0, 0.02, 0))
	for i in 4:
		var n := Node3D.new()
		n.position = Vector3(-0.225 + i * 0.15, 0.004, 0)
		b.add_child(n)
		Fab.boite(n, Vector3(0.11, 0.004, 0.15), Vector3.ZERO, Fab.simple("dos_carte", Color("#7d3b36"), 0.7))
		Fab.boite(n, Vector3(0.1, 0.001, 0.14), Vector3(0, -0.0025, 0), Fab.m_papier())
		Fab.texte(n, "LA\nTABLE" if i in [1, 2] else "UNE\nCHAISE", Vector3(0, -0.0035, 0), 28, 0.0009, Vector3(90, 180, 0)).name = "Face"
		_cartes.append(n)
	_brevet = Node3D.new()
	_brevet.name = "Brevet"
	_brevet.transform = Fab.t_pos(Vector3(0, 0, -0.24), Vector3(0, 0, 0))
	b.add_child(_brevet)
	_modele(_brevet, "PvBrevet", Vector3(0.26, 0.19, 0.012))
	Fab.texte(_brevet, "BREVET", Vector3(0, 0.15, 0.0085), 30, 0.0009, Vector3.ZERO, Color("#7a2a22"))
	Fab.texte(_brevet, "MEUBLE EXEMPLAIRE", Vector3(0, 0.112, 0.0085), 22, 0.0009)
	Fab.texte(_brevet, "décerné à la table", Vector3(0, 0.072, 0.0085), 20, 0.0009)
	b.fn_invite = func(_tenu): return "Relire le brevet de la table" if betises.has("table") else "Retourner deux cartes"
	b.sur_activer = func(_tenu): jouer_memoire()


func jouer_memoire() -> void:
	if not _gag_permis():
		return
	if betises.has("table"):
		Jeu.dire("« Meuble exemplaire. » La table ne se vante pas.", 3.0)
		return
	_betise("table")
	var b: Bouton = boutons["Memoire"]
	Sons.jouer("sfx_papier", b.global_position, -6.0)
	montrer()
	_brevet.scale = Vector3.ONE * 0.01
	var tw := _anime("memoire")
	tw.tween_method(_retourner, 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): Sons.jouer("sfx_carillon", b.global_position, -14.0))
	tw.tween_property(_brevet, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_SINE)
	Jeu.dire("Une paire ! La table s'est reconnue. Elle gagne, toi non.", 4.5)


## Les deux cartes du milieu se retournent en se soulevant à peine.
func _retourner(v: float) -> void:
	for i in _cartes.size():
		# À l'envers, le dessous d'une carte ne se dessine pas : il est contre la table.
		(_cartes[i].get_node("Face") as Node3D).visible = v > 0.0 and i in [1, 2]
	for i in [1, 2]:
		var n: Node3D = _cartes[i]
		n.position.y = 0.004 + sin(v * PI) * 0.07
		n.rotation = Vector3(0, 0, PI * v)


# =========================================================================
# Le tampon
# =========================================================================

const FEUILLE_TAMPON := Vector3(168.1, 0.787, 17.42)


func _bureau() -> void:
	var b := _bouton("Tampon", "Tamponner la feuille", Fab.t_pos(FEUILLE_TAMPON, Vector3(0, 180, 0)), Vector3(0.56, 0.14, 0.4), Vector3(0.1, 0.06, 0))
	Fab.boite(b, Vector3(0.3, 0.002, 0.38), Vector3.ZERO, Fab.m_papier())
	Fab.texte(b, "CONTRÔLE DU TAMPON", Vector3(0, 0.002, -0.155), 24, 0.0009, Vector3(-90, 0, 0))
	for i in MARQUES.size():
		var l := Fab.texte(b, MARQUES[i], _place_marque(i), 25, 0.0009, Vector3(-90, [4.0, -3.0, 7.0][i], 0), Color("#a3352c"))
		l.name = "Marque_%d" % i
		_marques.append(l)
	_tampon = Node3D.new()
	_tampon.name = "Tampon"
	_tampon.position = REPOS_TAMPON
	b.add_child(_tampon)
	_modele(_tampon, "PvTampon", Vector3(0.15, 0.11, 0.05))
	b.sur_activer = func(_tenu): tamponner()


const REPOS_TAMPON := Vector3(0.28, 0.0, 0.05)


static func _place_marque(i: int) -> Vector3:
	return Vector3(0, 0.002, -0.08 + i * 0.09)


func tamponner() -> void:
	if not _gag_permis():
		return
	if marques >= MARQUES.size():
		Jeu.dire("Le tampon attend son propre contrôle. Il a pris un numéro.", 3.5)
		return
	var i := marques
	marques += 1
	var b: Bouton = boutons["Tampon"]
	var tw := _anime("tampon")
	montrer()
	(_marques[i] as Node3D).visible = false
	var but := _place_marque(i)
	tw.tween_property(_tampon, "position", but + Vector3(0, 0.1, 0), 0.22).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_tampon, "position", but, 0.08)
	tw.tween_callback(func():
		(_marques[i] as Node3D).visible = true
		Sons.jouer("sfx_tampon", b.global_position, -4.0))
	tw.tween_property(_tampon, "position", but + Vector3(0, 0.1, 0), 0.15)
	tw.tween_property(_tampon, "position", REPOS_TAMPON, 0.25).set_trans(Tween.TRANS_SINE)
	Jeu.dire("« %s »%s" % [MARQUES[i], " C'est la première chose vraie qu'il imprime." if i == 2 else ""], 3.5)
	if i == MARQUES.size() - 1:
		_betise("tampon")
	else:
		pavillon.enigmes.enregistrer()


# =========================================================================
# La plante
# =========================================================================

func _plante() -> void:
	var b := _bouton("Plante", "Lire le rapport de bien-être de la plante", Fab.t_pos(Vector3(146.2, 1.35, 9.09)), Vector3(0.36, 0.44, 0.05), Vector3(0, 0, 0.02))
	_modele(b, "PvPancarte", Vector3(0.3, 0.42, 0.012))
	Fab.texte(b, "RAPPORT\nDE BIEN-ÊTRE", Vector3(0, 0.1, 0.0155), 32, 0.0009)
	Fab.texte(b, "Résidente :\nplante verte, pot n° 1\n\nPlaintes : aucune\nÉtat : excellent", Vector3(0, -0.06, 0.0155), 24, 0.0009)
	b.sur_activer = func(_tenu): lire_plante()


func lire_plante() -> void:
	if not _gag_permis():
		return
	Sons.jouer("sfx_papier", (boutons["Plante"] as Node3D).global_position, -8.0)
	_betise("plante")
	Jeu.lire("Rapport de bien-être", RAPPORT_PLANTE)


# =========================================================================
# État
# =========================================================================

## Tout dans sa position finale, sans son ni mouvement.
func montrer() -> void:
	for id in _lues:
		(_lues[id] as Node3D).visible = preuves.has(id)
	_tiroir.transform = _place_tiroir(1.0 if preuves.has("P84") else 0.0)
	for i in _tickets.size():
		(_tickets[i] as Node3D).visible = i < tickets
		(_tickets[i] as Node3D).transform = _place_ticket(i)
	for i in _marques.size():
		(_marques[i] as Node3D).visible = i < marques
	_tampon.position = REPOS_TAMPON
	_retourner(1.0 if betises.has("table") else 0.0)
	_brevet.visible = betises.has("table")
	_brevet.scale = Vector3.ONE


func etat() -> Dictionary:
	return {"preuves": preuves.duplicate(), "betises": betises.duplicate(), "tickets": tickets, "marques": marques, "annonces": pavillon.ambiance.dites.duplicate()}


## Relit les extras. Une valeur abîmée est ignorée ; une preuve d'un lieu encore fermé aussi.
func restaurer(d) -> void:
	if not d is Dictionary:
		return
	for id in EnigmesPavillon._liste(d.get("preuves")):
		if id is String and PREUVES.has(id) and not preuves.has(id) and pavillon.zone_accessible(LIEUX_PREUVES[id]):
			preuves.append(id)
	tickets = clampi(int(EnigmesPavillon._nombre(d.get("tickets"), 0)), 0, TICKETS.size())
	marques = clampi(int(EnigmesPavillon._nombre(d.get("marques"), 0)), 0, MARQUES.size())
	for id in EnigmesPavillon._liste(d.get("betises")):
		if id is String and BETISES.has(id) and not betises.has(id):
			betises.append(id)
	for a in EnigmesPavillon._liste(d.get("annonces")):
		if a is String and AmbiancePavillon.ANNONCES.has(a) and not pavillon.ambiance.dites.has(a):
			pavillon.ambiance.dites.append(a)
	montrer()
