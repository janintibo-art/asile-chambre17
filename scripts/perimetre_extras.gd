class_name ExtrasPerimetre
extends Node
## Chapitre 10 : ce qui est facultatif dehors (v79). Rien ici n'ouvre un portillon ni ne donne une
## réponse. Tout est gardé avec la visite ; dans la campagne (v80), les preuves et les bêtises sont celles
## de la partie (Jeu).
##
##   P101  carte corrigée, accrochée au côté du panneau (carrefour)
##   P102  boîte à biscuits sur la souche (bois)
##   P103  compte des billets, épinglé au pilier de l'auvent (halte)
##   P104  cahier d'observation, sur la table d'orientation (belvédère)
##
##   caillou     trois cailloux, dont un que l'étang rend (étang)
##   guichet     la clochette du guichet (halte)
##   ruche       frapper poliment à une ruche (verger)
##   interphone  sonner à la guérite (barrière)

const PREUVES := DonneesPerimetre.PREUVES
const BETISES := DonneesPerimetre.BETISES
const LIEUX_PREUVES := {"P101": "carrefour", "P102": "bois", "P103": "halte", "P104": "belvedere"}
const CAILLOUX := [
	"Plouf. L'étang avale le caillou sans commentaire.",
	"Plouf. Quelque chose, au fond, prend note.",
	"Plouf. L'étang te le rend. Il dit que ce n'est pas le bon.",
]
const FIN_CAILLOU := "C'est le même caillou, encore mouillé. Vous n'avez plus rien à vous dire."
## [ce que dit la pancarte, commentaire].
const GUICHET := [
	["OUVERT", "« Ouvert. » Il est de nouveau ouvert, tant qu'on ne demande rien."],
	["FERMÉ", "Le guichet a ouvert, pour t'annoncer qu'il est fermé."],
	["REVENEZ HIER", "« Revenez hier. » Au moins, c'est précis."],
	["COMPLET", "« Complet. » Il n'y a personne. C'est sans doute pour ça."],
]
const RUCHES := [
	"Toc, toc. Les abeilles demandent si tu as rendez-vous.",
	"Toc, toc. On te répond que la reine est en réunion.",
	"Toc, toc. On te prie de laisser un message, puis de laisser les abeilles.",
]
const PLATEAU := Vector3(270.86, 0.86, 0.6)
const CIBLE_CAILLOU := Vector3(274.4, -0.25, -1.4)

var lieu: Perimetre
var preuves: Array = []
var betises: Array = []
var cailloux := 0
var guichet := 0
var ruche := 0
var boutons: Dictionary = {}
var _lues: Dictionary = {}
var _pierres: Array = []
var _rond: Node3D
var _pancarte: Label3D
var _lampe: Node3D
var _tweens: Dictionary = {}
var _fin_gag := -10.0


func _init(p: Perimetre) -> void:
	lieu = p
	name = "Extras"


func construire() -> void:
	_preuves()
	_etang()
	_halte()
	_ruche()
	_interphone()
	for b in boutons.values():
		for g in (b as Node).find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).visibility_range_end = EnigmesPerimetre.VUE
			(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	montrer()


func _bouton(nom: String, invite: String, t: Transform3D, taille: Vector3, centre_boite := Vector3.ZERO) -> Bouton:
	var b := Bouton.new()
	b.name = nom
	b.nom = invite
	b.transform = t
	lieu.add_child(b)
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
func _gag_permis(duree := 1.0) -> bool:
	if lieu.chapitre_fini or Jeu.temps() < _fin_gag or lieu.ambiance.voix_en_cours():
		return false
	_fin_gag = Jeu.temps() + duree
	return true


func _betise(id: String) -> void:
	if not betises.has(id):
		betises.append(id)
		if lieu.campagne:
			Jeu.noter_betise(id, 4.0)
	lieu.enigmes.enregistrer()


# =========================================================================
# Preuves P101 à P104
# =========================================================================

func _feuille(b: Node3D, taille: Vector2, titre: String, texte: String) -> void:
	Fab.boite(b, Vector3(taille.x, taille.y, 0.006), Vector3.ZERO, EnigmesPerimetre._papier())
	Fab.texte(b, titre, Vector3(0, taille.y / 2 - 0.05, 0.0042), 34, 0.0012, Vector3.ZERO, EnigmesPerimetre.ROUGE)
	Fab.texte(b, texte, Vector3(0, -0.03, 0.0042), 32, 0.0012)


func _preuves() -> void:
	var bois := Fab.simple("portique_bois", Color("#6b5640"), 0.95)
	# Sur le côté du panneau du plan, tournée vers l'est.
	var b := _preuve("P101", Fab.t_pos(Vector3(252.56, 1.3, 9.0), Vector3(0, 90, 0)), Vector3(0.44, 0.44, 0.06), Vector3(0.19, -0.19, 0.005))
	Fab.boite(b, Vector3(0.1, 0.1, 0.2), Vector3(0, 0, -0.1), bois)
	_feuille(b, Vector2(0.42, 0.42), "CARTE CORRIGÉE", "ici : forêt\n\nl'asile est une\nerreur d'impression")
	# Une boîte en fer sur la souche, tournée vers l'entrée du bois.
	b = _preuve("P102", Fab.t_pos(Vector3(254.0, 0.5, -5.4), Vector3(0, 20, 0)), Vector3(0.36, 0.16, 0.28), Vector3(0.12, 0.066, 0.08), 0.0)
	Fab.boite(b, Vector3(0.32, 0.12, 0.22), Vector3.ZERO, Fab.simple("boite_biscuits", Color("#a8482f"), 0.4, 0.3))
	Fab.boite(b, Vector3(0.33, 0.02, 0.23), Vector3(0, 0.055, 0), Fab.simple("couvercle_biscuits", Color("#c9a14a"), 0.35, 0.5))
	Fab.boite(b, Vector3(0.3, 0.1, 0.004), Vector3(0, -0.004, 0.111), EnigmesPerimetre._papier())
	Fab.texte(b, "POUR LA PERSONNE\nSUIVANTE", Vector3(0, -0.004, 0.1135), 28, 0.001)
	# Au pilier de l'auvent, tournée vers le bâtiment.
	b = _preuve("P103", Fab.t_pos(Vector3(276.9, 1.45, 28.24), Vector3(0, 180, 0)), Vector3(0.44, 0.44, 0.05), Vector3(0.19, -0.19, 0.005))
	_feuille(b, Vector2(0.42, 0.42), "BILLETS, LIGNE 17", "vendus : 5\ncompostés : 4\n\nécart : normal")
	# À plat sur la table d'orientation, lisible depuis le banc.
	b = _preuve("P104", Fab.t_pos(Vector3(293.95, 0.915, 18.97), Vector3(-90, 180, 0)), Vector3(0.4, 0.44, 0.05), Vector3(0.17, -0.19, 0.012))
	Fab.boite(b, Vector3(0.4, 0.44, 0.016), Vector3(0, 0, -0.004), Fab.simple("cahier_pe", Color("#2f4a6b"), 0.7))
	var page := Node3D.new()
	page.position = Vector3(0, 0, 0.007)
	b.add_child(page)
	_feuille(page, Vector2(0.37, 0.41), "OBSERVATIONS", "4 h 39 : rien\n4 h 40 : quelqu'un\n4 h 41 : rien,\nsur ordre")


func _preuve(id: String, t: Transform3D, taille: Vector3, pastille: Vector3, avance := 0.01) -> Bouton:
	var b := _bouton("Preuve_" + id, "", t, taille, Vector3(0, 0, avance))
	b.fn_invite = func(_tenu): return ("Relire : " if preuves.has(id) else "Regarder : ") + str(PREUVES[id][0]).to_lower()
	b.sur_activer = func(_tenu): trouver(id)
	# Un petit point vert : déjà lue.
	var p := Fab.boite(b, Vector3(0.014, 0.014, 0.014), pastille, Fab.emissif("voyant_fait", Color("#4fa35a"), 1.4))
	p.name = "Lue"
	_lues[id] = p
	return b


func trouver(id: String) -> void:
	if not preuves.has(id):
		preuves.append(id)
		if lieu.campagne:
			Jeu.ajouter_note(id, PREUVES[id][0], PREUVES[id][1])
		Jeu.dire("Preuve trouvée : %s (%d sur %d). Elle est dans ton carnet." % [str(PREUVES[id][0]).to_lower(), preuves.size(), PREUVES.size()], 4.0)
		lieu.enigmes.enregistrer()
	Sons.jouer("sfx_papier", (boutons["Preuve_" + id] as Node3D).global_position, -8.0)
	(_lues[id] as Node3D).visible = true
	lire(id)


func lire(id: String) -> void:
	Jeu.lire(PREUVES[id][0], PREUVES[id][1])


# =========================================================================
# Le caillou de l'étang
# =========================================================================

func _etang() -> void:
	var bois := Fab.simple("portique_bois", Color("#6b5640"), 0.95)
	var pierre := Fab.simple("caillou_pe", Color("#9a968c"), 0.9)
	var b := _bouton("Caillou", "Lancer un caillou", Fab.t_pos(PLATEAU, Vector3(0, -90, 0)), Vector3(0.36, 0.2, 0.22), Vector3(0, 0.04, 0.02))
	Fab.boite(b, Vector3(0.07, PLATEAU.y, 0.07), Vector3(0, -PLATEAU.y / 2, -0.06), bois)
	Fab.boite(b, Vector3(0.36, 0.03, 0.26), Vector3.ZERO, bois)
	Fab.boite(b, Vector3(0.36, 0.12, 0.012), Vector3(0, -0.05, 0.136), EnigmesPerimetre._papier())
	Fab.texte(b, "CAILLOUX\nà rapporter", Vector3(0, -0.05, 0.1435), 38, 0.001)
	for i in CAILLOUX.size():
		_pierres.append(Fab.boite(b, Vector3(0.085, 0.05, 0.065), _place_pierre(i), pierre, Vector3(8, 25 + i * 50, 6)))
	# Un rond dans l'eau, prêt d'avance : aucun objet n'est créé en jouant.
	_rond = Node3D.new()
	_rond.name = "RondDansLeau"
	_rond.position = CIBLE_CAILLOU
	lieu.add_child(_rond)
	var anneau := MeshInstance3D.new()
	var tore := TorusMesh.new()
	tore.inner_radius = 0.92
	tore.outer_radius = 1.0
	tore.rings = 24
	tore.ring_segments = 4
	anneau.mesh = tore
	anneau.material_override = Fab.simple("rond_eau", Color("#b9c4c8"), 0.3)
	anneau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rond.add_child(anneau)
	b.sur_activer = func(_tenu): lancer()


## La place d'un caillou sur le plateau.
static func _place_pierre(i: int) -> Vector3:
	return Vector3(-0.11 + i * 0.11, 0.042, 0.01 * (i % 2))


## Le caillou vole, tombe à l'eau ; au troisième lancer, il revient.
func lancer() -> void:
	if not _gag_permis(4.0):
		return
	if cailloux >= CAILLOUX.size():
		Jeu.dire(FIN_CAILLOU, 3.5)
		_fin_gag = Jeu.temps() + 1.0
		return
	var i := cailloux
	cailloux += 1
	var pierre: Node3D = _pierres[i]
	var depart: Vector3 = (boutons["Caillou"] as Node3D).transform * _place_pierre(i)
	var eau := Vector3(CIBLE_CAILLOU.x, lieu._eau.position.y, CIBLE_CAILLOU.z)
	Sons.jouer("sfx_tissu", depart, -12.0)
	var tw := _anime("caillou")
	tw.tween_method(func(v: float): _vol(pierre, depart, eau, v), 0.0, 1.0, 0.9)
	tw.tween_callback(func(): _plouf(pierre, eau))
	tw.tween_method(func(v: float): _rond.scale = Vector3(0.15 + v * 1.1, maxf(0.02, 0.25 * (1.0 - v)), 0.15 + v * 1.1), 0.0, 1.0, 1.1)
	tw.tween_callback(func(): _rond.visible = false)
	if i == CAILLOUX.size() - 1:
		tw.tween_callback(func(): pierre.visible = true)
		tw.tween_method(func(v: float): _vol(pierre, eau, depart, v), 0.0, 1.0, 0.8)
		tw.tween_callback(func(): Sons.jouer("sfx_choc", depart, -16.0))
	tw.tween_callback(montrer)
	Jeu.dire(CAILLOUX[i], 4.5)
	if i == CAILLOUX.size() - 1:
		_betise("caillou")
	else:
		lieu.enigmes.enregistrer()


func _vol(pierre: Node3D, de: Vector3, vers: Vector3, v: float) -> void:
	pierre.global_position = lieu.global_transform * (de.lerp(vers, v) + Vector3(0, 4.0 * v * (1.0 - v) * 1.1, 0))


func _plouf(pierre: Node3D, eau: Vector3) -> void:
	Sons.jouer("sfx_plouf", eau, -4.0)
	pierre.visible = false
	_rond.position = eau + Vector3(0, 0.012, 0)
	_rond.scale = Vector3(0.15, 0.25, 0.15)
	_rond.visible = true


# =========================================================================
# Le guichet de la halte
# =========================================================================

func _halte() -> void:
	var b := _bouton("Guichet", "Sonner au guichet", Fab.t_pos(Vector3(272.2, 1.2, 24.12)), Vector3(0.6, 0.42, 0.12), Vector3(0, 0.08, 0.02))
	Fab.cylindre(b, 0.055, 0.03, Vector3(0, -0.06, 0), Fab.simple("socle_cloche", Color("#3a2c20"), 0.6), Vector3.ZERO, 14)
	Fab.cylindre(b, 0.042, 0.035, Vector3(0, -0.028, 0), Fab.simple("cloche_pe", Color("#d2ab4e"), 0.25, 0.8), Vector3.ZERO, 14)
	Fab.boite(b, Vector3(0.2, 0.02, 0.14), Vector3(0, -0.085, 0), Fab.simple("portique_bois", Color("#6b5640"), 0.95))
	Fab.boite(b, Vector3(0.56, 0.17, 0.014), Vector3(0, 0.2, 0), Fab.simple("pancarte_guichet", Color("#2f5d46"), 0.7))
	_pancarte = Fab.texte(b, "", Vector3(0, 0.2, 0.0085), 62, 0.001, Vector3.ZERO, Color("#f3efe2"))
	b.sur_activer = func(_tenu): sonner_guichet()


func sonner_guichet() -> void:
	if not _gag_permis(1.5):
		return
	guichet = (guichet + 1) % GUICHET.size()
	Sons.jouer("sfx_sonnette", (boutons["Guichet"] as Node3D).global_position, -10.0, 1.5)
	montrer()
	Jeu.dire(GUICHET[guichet][1], 4.0)
	if guichet == GUICHET.size() - 1:
		_betise("guichet")
	else:
		lieu.enigmes.enregistrer()


# =========================================================================
# La ruche
# =========================================================================

func _ruche() -> void:
	# Devant la ruche, qui est solide jusqu'à z = 9,1.
	var b := _bouton("Ruche", "Frapper à la ruche", Fab.t_pos(Vector3(270.2, 0.72, 9.13)), Vector3(0.44, 0.4, 0.06), Vector3(0, 0, 0.02))
	Fab.boite(b, Vector3(0.42, 0.16, 0.012), Vector3.ZERO, EnigmesPerimetre._papier())
	Fab.texte(b, "FRAPPER\nAVANT D'ENTRER", Vector3(0, 0, 0.0075), 40, 0.0011)
	Fab.boite(b, Vector3(0.05, 0.05, 0.2), Vector3(0, 0, -0.1), Fab.simple("portique_bois", Color("#6b5640"), 0.95))
	b.sur_activer = func(_tenu): frapper()


func frapper() -> void:
	if not _gag_permis(2.0):
		return
	var pos: Vector3 = (boutons["Ruche"] as Node3D).global_position
	Sons.jouer("sfx_choc", pos, -18.0, 1.6)
	Sons.jouer("sfx_abeilles", pos, -9.0)
	Jeu.dire(RUCHES[ruche], 4.0)
	ruche = mini(ruche + 1, RUCHES.size() - 1)
	_betise("ruche")


# =========================================================================
# L'interphone de la guérite
# =========================================================================

func _interphone() -> void:
	var b := _bouton("Interphone", "Sonner à la guérite", Fab.t_pos(Vector3(305.94, 1.4, 11.35)), Vector3(0.24, 0.36, 0.07), Vector3(0, 0, 0.01))
	Fab.boite(b, Vector3(0.2, 0.32, 0.05), Vector3.ZERO, Fab.simple("coffre_interphone", Color("#59626a"), 0.5, 0.3))
	for i in 4:
		Fab.boite(b, Vector3(0.12, 0.008, 0.004), Vector3(0, 0.1 - i * 0.02, 0.026), Fab.m_noir())
	Fab.cylindre(b, 0.026, 0.014, Vector3(0, -0.02, 0.028), Fab.simple("bouton_interphone", Color("#d8d3c4"), 0.4), Vector3(90, 0, 0), 14)
	Fab.texte(b, "SONNER\nPUIS NIER", Vector3(0, -0.1, 0.0262), 32, 0.001, Vector3.ZERO, Color("#f3efe2"))
	_lampe = Fab.boite(b, Vector3(0.05, 0.02, 0.01), Vector3(0, 0.135, 0.027), Fab.emissif("antenne_ct", Color("#e0402c"), 1.6))
	b.sur_activer = func(_tenu): sonner_guerite()


func sonner_guerite() -> void:
	if not _gag_permis():
		return
	var pos: Vector3 = (boutons["Interphone"] as Node3D).global_position
	Sons.jouer("sfx_gresillement", pos, -14.0)
	lieu.ambiance.parler(AmbiancePerimetre.INTERPHONE[0], AmbiancePerimetre.INTERPHONE[1], pos, "Interphone")
	_lampe.visible = true
	var tw := _anime("interphone")
	tw.tween_interval(6.5)
	tw.tween_callback(func(): _lampe.visible = false)
	_betise("interphone")


# =========================================================================
# État
# =========================================================================

## Tout dans sa position finale, sans son ni mouvement.
func montrer() -> void:
	for id in _lues:
		(_lues[id] as Node3D).visible = preuves.has(id)
	# Les cailloux lancés sont partis, sauf le dernier : l'étang l'a rendu.
	for i in _pierres.size():
		(_pierres[i] as Node3D).visible = i >= mini(cailloux, _pierres.size() - 1)
		(_pierres[i] as Node3D).position = _place_pierre(i)
	_rond.visible = false
	_pancarte.text = GUICHET[guichet][0]
	_lampe.visible = false


func etat() -> Dictionary:
	return {"cailloux": cailloux, "guichet": guichet, "ruche": ruche,
		"annonces": lieu.ambiance.dites.duplicate()}


## Relit les extras. Une valeur abîmée est ignorée ; une preuve d'un lieu encore fermé aussi.
func restaurer(d) -> void:
	if not d is Dictionary:
		return
	preuves = EnigmesPerimetre._connus(d.get("preuves"), PREUVES.keys()).filter(func(id): return lieu.campagne or lieu.zone_accessible(LIEUX_PREUVES[id]))
	betises = EnigmesPerimetre._connus(d.get("betises"), BETISES.keys())
	cailloux = EnigmesPerimetre._entier(d.get("cailloux"), 0, 0, CAILLOUX.size())
	guichet = EnigmesPerimetre._entier(d.get("guichet"), 0, 0, GUICHET.size() - 1)
	ruche = EnigmesPerimetre._entier(d.get("ruche"), 0, 0, RUCHES.size() - 1)
	lieu.ambiance.dites = EnigmesPerimetre._connus(d.get("annonces"), AmbiancePerimetre.ANNONCES.keys())
	montrer()
