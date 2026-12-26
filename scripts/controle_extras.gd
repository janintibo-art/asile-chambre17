class_name ExtrasControle
extends Node
## Chapitre 9 : ce qui est facultatif dans le centre de contrôle (v75). Rien ici n'ouvre une porte
## ni ne donne une réponse. Tout est gardé avec la visite ; dans la campagne (v76), les preuves et les
## bêtises sont celles de la partie (Jeu).
##
##   P91  étiquette d'une boîte de bande (cabines, étagère à bandes)
##   P92  étiquette du crochet vide (repos, vestiaire)
##   P93  papier pincé à la place de la photo qui manque (traces, séchoir)
##   P94  brouillon de la version officielle (décision, bout de la grande table)
##
##   cafe      trois cafés, de moins en moins (repos)
##   employe   le tableau de l'employé du mois (repos)
##   temoin    la plante de la photo (repos)
##   antenne   le micro de l'émetteur répond (liaison)

const PREUVES := DonneesControle.PREUVES
const LIEUX_PREUVES := {"P91": "cabines", "P92": "repos", "P93": "traces", "P94": "decision"}
const BETISES := DonneesControle.BETISES
## Le café : [écran, ce qu'il y a dans le gobelet, commentaire].
const CAFES := [
	["CAFÉ", Color("#3a2214"), "Un café, tiède. Le règlement interdit l'enthousiasme."],
	["CAFÉ\nSANS CAFÉ", Color("#a9c4cc"), "« Café sans café. » C'est de l'eau. Elle a l'air sincère."],
	["SUCRE\nSANS CAFÉ", Color("#f4f1e8"), "« Sucre sans café. » La machine considère que le dossier avance."],
]
const FIN_CAFE := "« Quota atteint. » La machine te suggère de dormir. Elle ne dit pas où."
## [mois, employé, motif].
const EMPLOYES := [
	["OCTOBRE", "LA CHAISE N° 5", "Toujours à l'heure.\nN'a jamais quitté son poste."],
	["NOVEMBRE", "LA CHAISE N° 5", "Écoute tout le monde.\nNe répète rien."],
	["DÉCEMBRE", "POSTE NON POURVU", "La lauréate a été\nemportée à 15 h 20."],
]

var centre: CentreControle
var preuves: Array = []
var betises: Array = []
var cafes := 0
var mois := 0
var boutons: Dictionary = {}
var _lues: Dictionary = {}
var _boissons: Array = []
var _ecran: Label3D
var _employe: Array = []
var _portrait: Node3D
var _lampe: Node3D
var _tweens: Dictionary = {}
var _fin_gag := -10.0


func _init(c: CentreControle) -> void:
	centre = c
	name = "Extras"


func construire() -> void:
	_preuves()
	_machine()
	_palmares()
	_plante()
	_micro()
	for b in boutons.values():
		for g in (b as Node).find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).visibility_range_end = EnigmesControle.VUE
	montrer()


func _bouton(nom: String, invite: String, t: Transform3D, taille: Vector3, centre_boite := Vector3.ZERO) -> Bouton:
	var b := Bouton.new()
	b.name = nom
	b.nom = invite
	b.transform = t
	centre.add_child(b)
	b.forme_boite(taille, centre_boite)
	b.fn_invite = func(_tenu): return invite
	boutons[nom] = b
	return b


func _anime(nom: String) -> Tween:
	if _tweens.has(nom) and (_tweens[nom] as Tween).is_valid():
		(_tweens[nom] as Tween).kill()
	_tweens[nom] = create_tween()
	return _tweens[nom]


## Tout s'arrête net, chaque chose à sa place finale.
func arreter() -> void:
	for nom in _tweens:
		if (_tweens[nom] as Tween).is_valid():
			(_tweens[nom] as Tween).kill()
	_tweens.clear()
	montrer()


## Une réponse à la fois, jamais pendant une annonce ni après la fin.
func _gag_permis() -> bool:
	if centre.chapitre_fini or Jeu.temps() < _fin_gag or centre.ambiance.voix_en_cours():
		return false
	_fin_gag = Jeu.temps() + 1.0
	return true


func _betise(id: String) -> void:
	if not betises.has(id):
		betises.append(id)
		if centre.campagne:
			Jeu.noter_betise(id, 4.0)
	centre.enigmes.enregistrer()


# =========================================================================
# Preuves P91 à P94
# =========================================================================

## Une étiquette de carton, face vers +Z.
func _etiquette(b: Node3D, taille: Vector2, titre: String, texte: String) -> void:
	Fab.boite(b, Vector3(taille.x, taille.y, 0.004), Vector3.ZERO, Fab.simple("carton_etiquette", Color("#d8bd84"), 0.9))
	Fab.texte(b, titre, Vector3(0, taille.y / 2 - 0.028, 0.0032), 26, 0.0009)
	Fab.texte(b, texte, Vector3(0, -0.016, 0.0032), 22, 0.0009, Vector3.ZERO, Color("#a3352c"))


func _preuves() -> void:
	# Une boîte qui dépasse de l'étagère à bandes (façade vers le nord).
	var b := _preuve("P91", Fab.t_pos(Vector3(199.9, 1.18, 8.36), Vector3(0, 180, 0)), Vector3(0.26, 0.2, 0.06), Vector3(0.11, 0.07, 0.004))
	Fab.boite(b, Vector3(0.25, 0.19, 0.08), Vector3(0, 0, -0.043), Fab.simple("boite_bande_ct", Color("#5a2a26"), 0.8))
	_etiquette(b, Vector2(0.23, 0.12), "BANDE N° 17", "effacée\nune voix de trop")
	# Au crochet vide du vestiaire (façade vers l'ouest).
	b = _preuve("P92", Fab.t_pos(Vector3(197.6, 0, 11.6), Vector3(0, -90, 0)) * Fab.t_pos(Vector3(0.3, 1.46, -0.055)), Vector3(0.24, 0.24, 0.08), Vector3(0.08, 0.04, 0.004), 0.27)
	Fab.boite(b, Vector3(0.003, 0.11, 0.003), Vector3(0, 0.115, -0.003), Fab.simple("ficelle", Color("#8d7a58"), 1.0))
	_etiquette(b, Vector2(0.24, 0.13), "CROCHET EN TROP", "à réclamer\nau magasin")
	# Sur le fil du milieu, à la place de la photo qui manque.
	b = _preuve("P93", Fab.t_pos(Vector3(201.5 + 0.28, 1.09, 9.48)), Vector3(0.24, 0.3, 0.08), Vector3(0.08, 0.09, 0.004), 0.19)
	Fab.boite(b, Vector3(0.21, 0.24, 0.003), Vector3.ZERO, Fab.m_papier())
	Fab.boite(b, Vector3(0.014, 0.05, 0.02), Vector3(0, 0.13, -0.01), Fab.simple("pince_ct", Color("#8a5a3c"), 0.8))
	Fab.texte(b, "VUE 17-A\nretirée du fil\nà 17 h 05\n\nmatériel\nà arroser", Vector3(0, 0, 0.003), 26, 0.0009)
	# Au bout de la grande table, tournée vers qui s'approche par le nord.
	b = _preuve("P94", Fab.t_pos(Vector3(216.0, 0.785, 13.76), Vector3(-90, 180, 0)), Vector3(0.3, 0.38, 0.06), Vector3(0.1, 0.13, 0.004))
	Fab.boite(b, Vector3(0.27, 0.36, 0.004), Vector3.ZERO, Fab.m_papier())
	Fab.texte(b, "VERSION OFFICIELLE\nbrouillon", Vector3(0, 0.12, 0.0032), 26, 0.0009)
	Fab.texte(b, "Ils étaient\ncinq\nquatre\nau complet.", Vector3(0, -0.03, 0.0032), 34, 0.0009)
	for y in [-0.013, -0.048]:
		Fab.boite(b, Vector3(0.1, 0.003, 0.001), Vector3(0, y, 0.0036), Fab.simple("rature_ct", Color("#a3352c"), 0.8))


func _preuve(id: String, t: Transform3D, taille: Vector3, pastille: Vector3, avance := 0.0) -> Bouton:
	# « avance » : le meuble est solide jusqu'à sa façade, la zone à viser se met devant.
	var b := _bouton("Preuve_" + id, "", t, taille, Vector3(0, 0, avance))
	b.fn_invite = func(_tenu): return ("Relire : " if preuves.has(id) else "Regarder : ") + str(PREUVES[id][0]).to_lower()
	b.sur_activer = func(_tenu): trouver(id)
	# Un petit point vert : déjà lue.
	var p := Fab.boite(b, Vector3(0.012, 0.012, 0.012), pastille, Fab.emissif("voyant_fait", Color("#4fa35a"), 1.4))
	p.name = "Lue"
	_lues[id] = p
	return b


func trouver(id: String) -> void:
	if not preuves.has(id):
		preuves.append(id)
		if centre.campagne:
			Jeu.ajouter_note(id, PREUVES[id][0], PREUVES[id][1])
		Jeu.dire("Preuve trouvée : %s (%d sur %d). Elle est dans ton carnet." % [str(PREUVES[id][0]).to_lower(), preuves.size(), PREUVES.size()], 4.0)
		centre.enigmes.enregistrer()
	Sons.jouer("sfx_papier", (boutons["Preuve_" + id] as Node3D).global_position, -8.0)
	(_lues[id] as Node3D).visible = true
	lire(id)


func lire(id: String) -> void:
	Jeu.lire(PREUVES[id][0], PREUVES[id][1])


# =========================================================================
# La machine à café
# =========================================================================

func _machine() -> void:
	var m := Fab.t_pos(Vector3(192.6, 0, 18.4), Vector3(0, 90, 0))
	var b := _bouton("Cafe", "Demander un café", m * Fab.t_pos(Vector3(0, 1.32, 0.315)), Vector3(0.56, 0.5, 0.07))
	_ecran = Fab.texte(b, "", Vector3(0, 0.18, 0.004), 40, 0.0009, Vector3.ZERO, Color("#3a2214"))
	# Le niveau dans le gobelet du modèle : une couleur par boisson, et l'écran la nomme.
	for i in CAFES.size():
		_boissons.append(Fab.cylindre(b, 0.0315, 0.003, Vector3(0.03, -0.541, 0.005), Fab.simple("boisson_ct_%d" % i, CAFES[i][1], 0.3), Vector3.ZERO, 14))
	b.sur_activer = func(_tenu): demander_cafe()


func demander_cafe() -> void:
	if not _gag_permis():
		return
	var pos: Vector3 = (boutons["Cafe"] as Node3D).global_position
	if cafes >= CAFES.size():
		Sons.jouer("sfx_erreur", pos, -12.0)
		Jeu.dire(FIN_CAFE, 3.5)
		return
	var i := cafes
	cafes += 1
	_fin_gag = Jeu.temps() + 2.8
	Sons.jouer("sfx_cafe", pos, -7.0)
	montrer()
	var n: Node3D = _boissons[i]
	var haut := n.position
	n.visible = false
	var tw := _anime("cafe")
	tw.tween_interval(1.0)
	tw.tween_callback(func(): n.visible = true)
	tw.tween_method(func(v: float): n.position = haut - Vector3(0, 0.05 * (1.0 - v), 0), 0.0, 1.0, 1.3)
	Jeu.dire(CAFES[i][2], 4.5)
	if cafes == CAFES.size():
		_betise("cafe")
	else:
		centre.enigmes.enregistrer()


# =========================================================================
# L'employé du mois
# =========================================================================

func _palmares() -> void:
	var b := _bouton("Employe", "Tourner la page de l'employé du mois", Fab.t_pos(Vector3(192.105, 1.5, 16.7), Vector3(0, 90, 0)), Vector3(0.56, 0.76, 0.05), Vector3(0, 0, 0.02))
	Fab.boite(b, Vector3(0.56, 0.76, 0.02), Vector3(0, 0, 0.004), Fab.simple("cadre_employe_ct", Color("#5a3a22"), 0.5))
	Fab.boite(b, Vector3(0.5, 0.7, 0.004), Vector3(0, 0, 0.015), Fab.m_papier())
	Fab.texte(b, "EMPLOYÉ DU MOIS", Vector3(0, 0.3, 0.0182), 46, 0.0009, Vector3.ZERO, Color("#7a2a22"))
	Fab.boite(b, Vector3(0.24, 0.26, 0.003), Vector3(0, 0.09, 0.018), Fab.simple("fond_portrait_ct", Color("#a9c0b0"), 0.9))
	for d in [[-0.075, 36], [-0.115, 34], [-0.21, 28]]:
		_employe.append(Fab.texte(b, "", Vector3(0, d[0], 0.0182), d[1], 0.0009))
	# Le portrait : une chaise de face, un peu fière.
	_portrait = Node3D.new()
	b.add_child(_portrait)
	var lot := Fab.Lot.new()
	var bois := Fab.simple("portrait_chaise_ct", Color("#6b3a1f"), 0.7)
	for d in [[0.1, 0.075, 0.0, 0.135], [0.12, 0.018, 0.0, 0.07]]:
		lot.boite(Vector3(d[0], d[1], 0.003), Fab.t_pos(Vector3(d[2], d[3], 0.021)), bois)
	for x in [-0.045, 0.045]:
		lot.boite(Vector3(0.012, 0.19, 0.003), Fab.t_pos(Vector3(x, 0.095, 0.0205)), bois)
	lot.valider(_portrait, "Chaise", 1)
	b.sur_activer = func(_tenu): tourner_page()


func tourner_page() -> void:
	if not _gag_permis():
		return
	mois = (mois + 1) % EMPLOYES.size()
	Sons.jouer("sfx_papier", (boutons["Employe"] as Node3D).global_position, -6.0)
	montrer()
	Jeu.dire("%s : %s." % [str(EMPLOYES[mois][0]).capitalize(), str(EMPLOYES[mois][1]).to_lower()], 3.0)
	if mois == EMPLOYES.size() - 1:
		_betise("employe")
	else:
		centre.enigmes.enregistrer()


# =========================================================================
# La plante, témoin
# =========================================================================

func _plante() -> void:
	var b := _bouton("Plante", "Interroger la plante", Fab.t_pos(Vector3(197.5, 1.0, 19.4), Vector3(0, -150, 0)), Vector3(0.66, 0.8, 0.66))
	var n := Node3D.new()
	n.transform = Fab.t_pos(Vector3(0, -0.52, 0.255), Vector3(-12, 0, 0))
	b.add_child(n)
	Fab.boite(n, Vector3(0.24, 0.11, 0.004), Vector3.ZERO, Fab.simple("badge_ct", Color("#f3efe2"), 0.6))
	Fab.texte(n, "REMPLAÇANTE\nn° 5", Vector3(0, 0, 0.003), 30, 0.0009)
	b.sur_activer = func(_tenu): interroger()


func interroger() -> void:
	if not _gag_permis():
		return
	Sons.jouer("sfx_tissu", (boutons["Plante"] as Node3D).global_position, -12.0)
	if centre.faits.has("E68"):
		Jeu.dire("Où étais-tu le jour de la photo ? La plante ne nie pas. C'est bien elle, à la place D.", 5.0)
	else:
		Jeu.dire("Où étais-tu à 15 h 20 ? La plante demande à consulter son pot.", 4.5)
	_betise("temoin")


# =========================================================================
# Le micro de l'émetteur
# =========================================================================

func _micro() -> void:
	var m := Fab.t_pos(Vector3(226.0, 0, 19.3), Vector3(0, 180, 0))
	var b := _bouton("Antenne", "Parler dans le micro", m * Fab.t_pos(Vector3(0.1, 1.03, 0.32)), Vector3(0.2, 0.32, 0.18))
	_lampe = Fab.boite(b, Vector3(0.09, 0.03, 0.02), Vector3(0.18, -0.15, 0.03), Fab.emissif("antenne_ct", Color("#e0402c"), 1.6))
	Fab.texte(b, "À L'ANTENNE", Vector3(0.18, -0.12, 0.03), 24, 0.0009, Vector3.ZERO, Color("#dfe6f2"))
	b.sur_activer = func(_tenu): parler()


func parler() -> void:
	if not _gag_permis():
		return
	var b: Node3D = boutons["Antenne"]
	Sons.jouer("sfx_gresillement", b.global_position, -14.0)
	centre.ambiance.parler(AmbianceControle.ANTENNE[0], AmbianceControle.ANTENNE[1], b.global_position + Vector3(0, 0.7, 0))
	_lampe.visible = true
	var tw := _anime("antenne")
	tw.tween_interval(7.0)
	tw.tween_callback(func(): _lampe.visible = false)
	_betise("antenne")


# =========================================================================
# État
# =========================================================================

## Tout dans sa position finale, sans son ni mouvement.
func montrer() -> void:
	for id in _lues:
		(_lues[id] as Node3D).visible = preuves.has(id)
	for i in _boissons.size():
		(_boissons[i] as Node3D).visible = i == cafes - 1
		(_boissons[i] as Node3D).position = Vector3(0.03, -0.541, 0.005)
	_ecran.text = "PRÊT" if cafes == 0 else CAFES[cafes - 1][0]
	for i in 3:
		(_employe[i] as Label3D).text = EMPLOYES[mois][i]
	_portrait.visible = mois < EMPLOYES.size() - 1
	_lampe.visible = false


func etat() -> Dictionary:
	return {"cafes": cafes, "mois": mois, "annonces": centre.ambiance.dites.duplicate()}


## Relit les extras. Une valeur abîmée est ignorée ; une preuve d'un lieu encore fermé aussi.
func restaurer(d) -> void:
	if not d is Dictionary:
		return
	for id in EnigmesPavillon._liste(d.get("preuves")):
		if id is String and PREUVES.has(id) and not preuves.has(id) and (centre.campagne or centre.zone_accessible(LIEUX_PREUVES[id])):
			preuves.append(id)
	for id in EnigmesPavillon._liste(d.get("betises")):
		if id is String and BETISES.has(id) and not betises.has(id):
			betises.append(id)
	cafes = EnigmesControle._entier(d.get("cafes"), 0, 0, CAFES.size())
	mois = EnigmesControle._entier(d.get("mois"), 0, 0, EMPLOYES.size() - 1)
	for a in EnigmesPavillon._liste(d.get("annonces")):
		if a is String and AmbianceControle.ANNONCES.has(a) and not centre.ambiance.dites.has(a):
			centre.ambiance.dites.append(a)
	montrer()
