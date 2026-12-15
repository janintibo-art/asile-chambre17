class_name InterfaceVR
extends Node3D
## Interface en VR : carnet/menu sur un panneau flottant, lecture agrandie,
## sous-titres et messages attachés à la vue, fondu au noir, vignette de confort.

const LARGEUR := 0.8
const TAILLE_PIXEL := 0.0006
const ESPACE_PARAGRAPHE := 0.014

var joueur: JoueurVR
var menu: Menu
var principal: Node
var panneau: Node3D = null
var lecture: Node3D = null
var ecran: Node3D = null
var sous_titres: Label3D
var message: Label3D
var _fin_sous_titre := 0.0
var _fin_message := 0.0
var fondu: MeshInstance3D
var _mat_fondu: ShaderMaterial
var vignette: MeshInstance3D
## Voile des gags (nausée, coup sur la tête) : sous le fondu, les étoiles et les sous-titres.
var voile: MeshInstance3D
var _mat_voile: ShaderMaterial
var _mat_vignette: ShaderMaterial
var _rafraichir_menu_a := 0.0
var _a_placer: Node3D = null
var _origine_menu := Vector3.ZERO
var _avant_menu := Vector3(0, 0, -1)
## Distance de l'écran d'accueil ou de fin ouvert (il recule quand il est haut).
var _distance_ecran := 0.8


func _init(j: JoueurVR, m: Menu, p: Node) -> void:
	joueur = j
	menu = m
	principal = p


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cam := joueur.camera
	sous_titres = _label_vue(Vector3(0, -0.28, -1.2), 34)
	sous_titres.name = "SousTitres"
	cam.add_child(sous_titres)
	message = _label_vue(Vector3(0, -0.14, -1.2), 30)
	message.modulate = Color(1.0, 0.93, 0.78)
	message.name = "Message"
	cam.add_child(message)
	fondu = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.25
	sphere.height = 0.5
	sphere.radial_segments = 16
	sphere.rings = 8
	sphere.flip_faces = true
	fondu.mesh = sphere
	_mat_fondu = Fab.shader_mat("res://shaders/fondu.gdshader")
	_mat_fondu.render_priority = 40
	fondu.material_override = _mat_fondu
	fondu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.add_child(fondu)
	vignette = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.9, 0.9)
	vignette.mesh = q
	vignette.position = Vector3(0, 0, -0.2)
	_mat_vignette = Fab.shader_mat("res://shaders/vignette.gdshader")
	_mat_vignette.render_priority = 39
	vignette.material_override = _mat_vignette
	vignette.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.add_child(vignette)
	Jeu.sous_titre.connect(_sur_sous_titre)
	Jeu.message.connect(_sur_message)
	Jeu.lecture.connect(ouvrir_lecture)
	Jeu.reglages_changes.connect(_appliquer_reglages)
	Jeu.carnet_change.connect(func(): _rafraichir_menu_a = 0.0)
	_appliquer_reglages()
	regler_fondu(1.0)
	# Tout ce qui appartient à l'interface reste hors des reflets (couche 2).
	Fab.couche(self, Fab.COUCHE_INTERFACE)
	for n in [sous_titres, message, fondu, vignette]:
		Fab.couche(n, Fab.COUCHE_INTERFACE)
	get_tree().node_added.connect(_sur_noeud_ajoute)


func _sur_noeud_ajoute(n: Node) -> void:
	if n is VisualInstance3D and (is_ancestor_of(n) or joueur.camera.is_ancestor_of(n)):
		(n as VisualInstance3D).layers = Fab.COUCHE_INTERFACE


func _label_vue(pos: Vector3, taille: int) -> Label3D:
	var l := Label3D.new()
	l.position = pos
	l.font_size = taille
	l.pixel_size = 0.0011
	l.outline_size = 12
	l.outline_modulate = Color(0, 0, 0, 0.9)
	l.no_depth_test = true
	l.render_priority = 110
	l.outline_render_priority = 109
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.width = 1100
	l.visible = false
	return l


func _appliquer_reglages() -> void:
	var t := float(Jeu.reglages["taille_texte"])
	sous_titres.font_size = int(34 * t)
	message.font_size = int(30 * t)
	sous_titres.visible = sous_titres.visible and Jeu.reglages["sous_titres"]


func _process(delta: float) -> void:
	var t := Jeu.temps()
	# Les sous-titres suivent une voix qui ne s'arrête pas quand le carnet est ouvert :
	# ils s'effacent d'après le temps réel (v20). Les messages du jeu attendent, eux.
	if sous_titres.visible and Jeu.temps_reel() > _fin_sous_titre:
		sous_titres.visible = false
	if message.visible and t > _fin_message:
		message.visible = false
	var force := 0.0
	if Jeu.reglages["vignette"]:
		force = joueur.mouvement * 0.85
	_mat_vignette.set_shader_parameter("force", force)
	vignette.visible = force > 0.01
	if _a_placer != null and is_instance_valid(_a_placer) and joueur.est_place():
		_placer_devant(_a_placer, _distance_ecran)
		_a_placer = null
	if panneau != null and menu.page == "aides":
		_rafraichir_menu_a -= delta
		if _rafraichir_menu_a <= 0.0:
			_rafraichir_menu_a = 1.0
			_remplir_menu()


func _sur_sous_titre(texte: String, duree: float) -> void:
	if not Jeu.reglages["sous_titres"]:
		return
	sous_titres.text = texte
	sous_titres.visible = true
	_fin_sous_titre = Jeu.temps_reel() + duree


## Efface le sous-titre et le message en cours (à l'ouverture d'un écran d'accueil ou de fin).
func effacer_textes() -> void:
	sous_titres.visible = false
	message.visible = false


func _sur_message(texte: String, duree: float) -> void:
	message.text = texte
	message.visible = true
	_fin_message = Jeu.temps() + duree


# --- Fondus -------------------------------------------------------------------

func regler_fondu(v: float) -> void:
	_mat_fondu.set_shader_parameter("opacite", v)
	fondu.visible = v > 0.001


func fondre(de: float, vers: float, duree: float) -> void:
	var tw := create_tween()
	tw.tween_method(regler_fondu, de, vers, duree)


func clignement() -> void:
	var tw := create_tween()
	tw.tween_method(regler_fondu, 0.0, 1.0, 0.08)
	tw.tween_method(regler_fondu, 1.0, 0.0, 0.15)


func regler_voile(v: float, couleur := Color.BLACK) -> void:
	if voile == null:
		voile = MeshInstance3D.new()
		voile.name = "Voile"
		var sphere := SphereMesh.new()
		sphere.radius = 0.24
		sphere.height = 0.48
		sphere.radial_segments = 16
		sphere.rings = 8
		sphere.flip_faces = true
		voile.mesh = sphere
		_mat_voile = Fab.shader_mat("res://shaders/fondu.gdshader")
		_mat_voile.render_priority = 35
		voile.material_override = _mat_voile
		voile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		joueur.camera.add_child(voile)
		Fab.couche(voile, Fab.COUCHE_INTERFACE)
	_mat_voile.set_shader_parameter("opacite", v)
	_mat_voile.set_shader_parameter("teinte", couleur)
	voile.visible = v > 0.001


## Étoiles qui tournent devant les yeux (sonné par la boîte). Elles restent devant la vue,
## lentes et sans clignoter ; la vue elle-même ne bouge pas.
func etoiles(duree: float) -> void:
	var groupe := Node3D.new()
	groupe.name = "Etoiles"
	groupe.position = Vector3(0, 0.11, -0.6)
	joueur.camera.add_child(groupe)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.no_depth_test = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color("#ffd84a")
	mat.render_priority = 50
	var maillage := Fab.maillage_etoile(0.022, 0.0095)
	var liste: Array = []
	for k in 5:
		var e := MeshInstance3D.new()
		e.mesh = maillage
		e.material_override = mat
		e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		groupe.add_child(e)
		liste.append(e)
	Fab.couche(groupe, Fab.COUCHE_INTERFACE)
	var tw := groupe.create_tween()
	tw.tween_method(func(t: float): _placer_etoiles(mat, liste, t, duree), 0.0, duree, duree)
	tw.tween_callback(groupe.queue_free)


func _placer_etoiles(mat: StandardMaterial3D, liste: Array, t: float, duree: float) -> void:
	mat.albedo_color.a = clampf((duree - t) / 1.2, 0.0, 1.0) * clampf(t / 0.3, 0.0, 1.0)
	for k in liste.size():
		var a := t * TAU * 0.45 + k * TAU / liste.size()
		var e: MeshInstance3D = liste[k]
		e.position = Vector3(cos(a) * 0.17, 0.0, sin(a) * 0.06)
		e.rotation.z = t * 2.0 + k
		e.scale = Vector3.ONE * (0.75 + 0.25 * sin(a))


# --- Panneaux -------------------------------------------------------------------

func menu_ouvert() -> bool:
	return panneau != null


func lecture_ouverte() -> bool:
	return lecture != null


func ecran_bloquant() -> bool:
	return ecran != null


func basculer_menu() -> void:
	if ecran != null:
		return
	if panneau != null:
		fermer_menu()
	else:
		# Pendant le réglage des mains, on ferme pour essayer puis on revient au même endroit.
		ouvrir_menu("mains" if menu.page == "mains" else "carnet")


func ouvrir_menu(page: String) -> void:
	fermer_lecture()
	menu.changer_page(page)
	if panneau == null:
		panneau = Node3D.new()
		panneau.name = "PanneauMenu"
		get_tree().current_scene.add_child(panneau)
		_placer_devant(panneau, 0.75)
		_avant_menu = -panneau.global_basis.z
		_origine_menu = panneau.global_position - _avant_menu * 0.75
	Jeu.en_pause = true
	_remplir_menu()
	Sons.jouer_ui("sfx_papier", -12.0)


func fermer_menu() -> void:
	if panneau != null:
		panneau.queue_free()
		panneau = null
	Jeu.en_pause = false


func _remplir_menu() -> void:
	if panneau == null:
		return
	_vider(panneau)
	var y := 0.0
	var ongl := menu.onglets()
	var w := LARGEUR / ongl.size()
	for i in ongl.size():
		var id: String = ongl[i][0]
		var b := _bouton(panneau, ongl[i][1], Vector3(-LARGEUR / 2 + w * (i + 0.5), y, 0), Vector2(w - 0.008, 0.055), func():
			menu.changer_page(id)
			_remplir_menu(), id == menu.onglet_actif(), 24)
		b.name = "Onglet_" + id
	y -= 0.075
	y = _poser_entrees(panneau, menu.entrees(), y, func(): _remplir_menu())
	_fond(panneau, y)
	panneau.global_position = _origine_menu + _avant_menu * distance_menu(-y + 0.06)
	if lecture != null:
		_menu_derriere(false)


## Une page haute (beaucoup de réglages ou d'objets à rappeler, grand texte) recule
## un peu pour rester dans le champ de vision : environ 50° de haut au maximum.
static func distance_menu(hauteur: float) -> float:
	return clampf(hauteur * 1.07, 0.75, 1.4)


## Même règle pour les écrans d'accueil et de fin (v20) : à 0,8 m d'habitude, plus loin quand
## l'écran est haut (rapport de sortie en très grand texte).
static func distance_ecran(hauteur: float) -> float:
	return maxf(0.8, distance_menu(hauteur))


func _poser_entrees(parent: Node3D, entrees: Array, y: float, apres: Callable) -> float:
	var t := float(Jeu.reglages["taille_texte"])
	for e in entrees:
		match e["type"]:
			"titre":
				y -= 0.012
				var l := _texte(parent, e["texte"], Vector3(-LARGEUR / 2, y, 0.001), int(34 * t), Color(0.95, 0.85, 0.6))
				y -= _hauteur_texte(e["texte"], int(34 * t)) + 0.006
				l.name = "Titre"
			"texte":
				# « espace » : paragraphe détaché de ce qui le précède (écran de fin).
				if e.get("espace", false):
					y -= ESPACE_PARAGRAPHE
				_texte(parent, e["texte"], Vector3(-LARGEUR / 2, y, 0.001), int(26 * t), Color(0.9, 0.9, 0.88))
				y -= _hauteur_texte(e["texte"], int(26 * t)) + 0.008
			"bouton":
				var action: Callable = e["action"]
				var h: float = 0.05 * max(1.0, t * 0.9)
				_bouton(parent, e["texte"], Vector3(0, y - h / 2, 0), Vector2(LARGEUR, h), func():
					action.call()
					if apres.is_valid():
						apres.call(), false, int(26 * t))
				y -= h + 0.008
			"reglage":
				y = _ligne_reglage(parent, e, y, t, apres)
	return y


## Réglage avec deux boutons : libellé à gauche, − et + à droite.
func _ligne_reglage(parent: Node3D, e: Dictionary, y: float, t: float, apres: Callable) -> float:
	var h: float = 0.05 * max(1.0, t * 0.9)
	var lb := 0.085
	var l := _texte(parent, e["texte"], Vector3(-LARGEUR / 2, y - h / 2, 0.001), int(26 * t), Color(0.9, 0.9, 0.88))
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.width = (LARGEUR - 2 * lb - 0.02) / TAILLE_PIXEL
	l.name = "Reglage"
	for k in 2:
		var action: Callable = e["moins"] if k == 0 else e["plus"]
		var b := _bouton(parent, "−" if k == 0 else "+", Vector3(LARGEUR / 2 - lb * (1.5 - k), y - h / 2, 0), Vector2(lb - 0.008, h), func():
			action.call()
			if apres.is_valid():
				apres.call(), false, int(34 * t))
		b.name = "Moins" if k == 0 else "Plus"
	return y - h - 0.008


func _hauteur_texte(texte: String, taille: int) -> float:
	var car_par_ligne: float = max(10.0, (LARGEUR / TAILLE_PIXEL) / (taille * 0.52))
	var lignes := 0
	for morceau in texte.split("\n"):
		lignes += int(ceil(max(1.0, morceau.length()) / car_par_ligne))
	return lignes * taille * TAILLE_PIXEL * 1.3


func _texte(parent: Node3D, texte: String, pos: Vector3, taille: int, couleur: Color) -> Label3D:
	var l := Label3D.new()
	l.text = texte
	l.font_size = taille
	l.pixel_size = TAILLE_PIXEL
	l.modulate = couleur
	l.outline_size = 0
	l.no_depth_test = true
	l.render_priority = 52
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.width = LARGEUR / TAILLE_PIXEL
	l.position = pos
	parent.add_child(l)
	return l


func _bouton(parent: Node3D, texte: String, pos: Vector3, taille: Vector2, action: Callable, actif := false, police := 26) -> BoutonUI:
	var b := BoutonUI.new()
	b.construire(texte, taille, police, actif)
	b.sur_activer = func(_t):
		Sons.jouer_ui("sfx_clic", -8.0)
		action.call()
	parent.add_child(b)
	b.position = pos
	return b


## Fond sombre derrière le contenu, qui est ensuite centré à la hauteur des yeux.
## equilibre : même marge en haut et en bas (écrans d'accueil et de fin, qui n'ont pas
## la rangée d'onglets du menu au-dessus de leur titre).
func _fond(parent: Node3D, y_bas: float, equilibre := false) -> void:
	var haut := 0.02 if equilibre else 0.0575
	var bas := y_bas - (0.025 if equilibre else 0.0025)
	var h := haut - bas
	var f := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(LARGEUR + 0.06, h)
	f.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.05, 0.06, 0.06, 0.88)
	m.no_depth_test = true
	m.render_priority = 50
	f.material_override = m
	f.position = Vector3(0, (haut + bas) / 2, -0.002)
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.name = "Fond"
	parent.add_child(f)
	# Centrer verticalement le contenu sur la hauteur des yeux
	var decalage := -(haut + bas) / 2 if equilibre else h / 2 - 0.06
	for c in parent.get_children():
		(c as Node3D).position.y += decalage


func _vider(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()


func _placer_devant(n: Node3D, distance: float) -> void:
	var cam := joueur.camera
	var avant := -cam.global_basis.z
	avant.y = 0
	if avant.length() < 0.01:
		avant = Vector3(0, 0, -1)
	avant = avant.normalized()
	var pos := cam.global_position + avant * distance + Vector3(0, -0.08, 0)
	n.global_position = pos
	n.look_at(pos + avant, Vector3.UP)


# --- Lecture agrandie ---------------------------------------------------------------

## Un long texte (licences, grand texte) est coupé en pages de cette hauteur au plus,
## pour que le panneau reste dans le champ de vision.
const HAUTEUR_PAGE := 0.27

var _pages: Array = []
var _page := 0
var _titre_lecture := ""
var _page_tournee_ms := 0


func ouvrir_lecture(titre: String, texte: String) -> void:
	_titre_lecture = titre
	_pages = decouper_pages(texte, int(26 * float(Jeu.reglages["taille_texte"])))
	_page = 0
	_afficher_page(false)
	Sons.jouer_ui("sfx_papier", -10.0)


func _afficher_page(garder_place: bool) -> void:
	var place := Transform3D()
	if garder_place and lecture != null:
		place = lecture.global_transform
	fermer_lecture()
	lecture = Node3D.new()
	lecture.name = "Lecture"
	get_tree().current_scene.add_child(lecture)
	if garder_place:
		lecture.global_transform = place
	else:
		_placer_devant(lecture, 0.6)
	var n := _pages.size()
	var entrees := [
		{"type": "titre", "texte": _titre_lecture + ("  (page %d sur %d)" % [_page + 1, n] if n > 1 else "")},
		{"type": "texte", "texte": _pages[_page]},
	]
	if n <= 1:
		entrees.append({"type": "bouton", "texte": "Fermer", "action": func(): fermer_lecture()})
	var y := _poser_entrees(lecture, entrees, 0.0, Callable())
	if n > 1:
		y = _boutons_pages(y)
	_fond(lecture, y)
	_menu_derriere(false)


## Une lecture ouverte depuis le menu (carnet, crédits) le cache : on ne voit qu'elle,
## et le rayon ne peut plus toucher les boutons du menu restés derrière.
func _menu_derriere(actif: bool) -> void:
	if panneau == null:
		return
	panneau.visible = actif
	for c in panneau.get_children():
		if c is BoutonUI:
			(c as BoutonUI).collision_layer = Interaction.MASQUE_UI if actif else 0


## Précédente, Fermer et Suivante sur une seule ligne, sous le texte.
func _boutons_pages(y: float) -> float:
	var t := float(Jeu.reglages["taille_texte"])
	var h: float = 0.05 * max(1.0, t * 0.9)
	var w := LARGEUR / 3.0
	var cases := [
		["Précédente", "PagePrecedente", _page > 0, func(): tourner_page(-1)],
		["Fermer", "Fermer", true, func(): fermer_lecture()],
		["Suivante", "PageSuivante", _page < _pages.size() - 1, func(): tourner_page(1)],
	]
	for i in cases.size():
		if cases[i][2]:
			var b := _bouton(lecture, cases[i][0], Vector3(-LARGEUR / 2 + w * (i + 0.5), y - h / 2, 0), Vector2(w - 0.008, h), cases[i][3], false, int(26 * t))
			b.name = cases[i][1]
	return y - h - 0.008


func tourner_page(sens: int) -> void:
	# Le doigt encore posé sur le bouton ne doit pas tourner plusieurs pages d'un coup.
	var maintenant := Time.get_ticks_msec()
	if maintenant - _page_tournee_ms < 400:
		return
	_page_tournee_ms = maintenant
	var p := clampi(_page + sens, 0, _pages.size() - 1)
	if p == _page or lecture == null:
		return
	_page = p
	_afficher_page(true)
	Sons.jouer_ui("sfx_papier", -14.0)


func decouper_pages(texte: String, taille: int) -> Array:
	var pages := []
	var page := ""
	for morceau in _morceaux(texte, taille):
		var essai: String = morceau if page == "" else page + "\n\n" + morceau
		if page != "" and _hauteur_texte(essai, taille) > HAUTEUR_PAGE:
			pages.append(page)
			page = morceau
		else:
			page = essai
	if page != "" or pages.is_empty():
		pages.append(page)
	return pages


## Les paragraphes du texte ; un paragraphe trop long pour une page est coupé entre deux mots.
func _morceaux(texte: String, taille: int) -> Array:
	var r := []
	for p in texte.split("\n\n"):
		if _hauteur_texte(p, taille) <= HAUTEUR_PAGE:
			r.append(p)
			continue
		var bout := ""
		for mot in p.split(" "):
			var essai: String = mot if bout == "" else bout + " " + mot
			if bout != "" and _hauteur_texte(essai, taille) > HAUTEUR_PAGE:
				r.append(bout)
				bout = mot
			else:
				bout = essai
		r.append(bout)
	return r


func fermer_lecture() -> void:
	if lecture != null:
		lecture.queue_free()
		lecture = null
	_menu_derriere(true)


# --- Écrans d'accueil et de fin -----------------------------------------------------

## suite : entrées en plus (titre, texte) placées entre le texte et les boutons.
func ouvrir_ecran(titre: String, texte: String, boutons: Array, _avec_logo := false, suite: Array = []) -> void:
	fermer_ecran()
	fermer_lecture()
	fermer_menu()
	effacer_textes()
	ecran = Node3D.new()
	ecran.name = "Ecran"
	get_tree().current_scene.add_child(ecran)
	var entrees := [{"type": "titre", "texte": titre}]
	if texte != "":
		entrees.append({"type": "texte", "texte": texte})
	entrees.append_array(suite)
	for b in boutons:
		entrees.append({"type": "bouton", "texte": b[0], "action": b[1]})
	var y := _poser_entrees(ecran, entrees, 0.0, Callable())
	_fond(ecran, y, true)
	# Hauteur du cadre (voir _fond) : un écran haut recule pour rester dans le champ de vision.
	_distance_ecran = distance_ecran(0.045 - y)
	_placer_devant(ecran, _distance_ecran)
	if not joueur.est_place():
		_a_placer = ecran


func fermer_ecran() -> void:
	if ecran != null:
		ecran.queue_free()
		ecran = null
