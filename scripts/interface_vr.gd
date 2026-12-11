class_name InterfaceVR
extends Node3D
## Interface en VR : carnet/menu sur un panneau flottant, lecture agrandie,
## sous-titres et messages attachés à la vue, fondu au noir, vignette de confort.

const LARGEUR := 0.8
const TAILLE_PIXEL := 0.0006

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
var _mat_vignette: ShaderMaterial
var _rafraichir_menu_a := 0.0
var _a_placer: Node3D = null
var _origine_menu := Vector3.ZERO
var _avant_menu := Vector3(0, 0, -1)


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
	if sous_titres.visible and t > _fin_sous_titre:
		sous_titres.visible = false
	if message.visible and t > _fin_message:
		message.visible = false
	var force := 0.0
	if Jeu.reglages["vignette"]:
		force = joueur.mouvement * 0.85
	_mat_vignette.set_shader_parameter("force", force)
	vignette.visible = force > 0.01
	if _a_placer != null and is_instance_valid(_a_placer) and joueur.est_place():
		_placer_devant(_a_placer, 0.8)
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
	_fin_sous_titre = Jeu.temps() + duree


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
		ouvrir_menu("carnet")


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
			_remplir_menu(), id == menu.page, 24)
		b.name = "Onglet_" + id
	y -= 0.075
	y = _poser_entrees(panneau, menu.entrees(), y, func(): _remplir_menu())
	_fond(panneau, y)
	panneau.global_position = _origine_menu + _avant_menu * distance_menu(-y + 0.06)


## Une page haute (beaucoup de réglages ou d'objets à rappeler, grand texte) recule
## un peu pour rester dans le champ de vision : environ 50° de haut au maximum.
static func distance_menu(hauteur: float) -> float:
	return clampf(hauteur * 1.07, 0.75, 1.4)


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
	return y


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


func _fond(parent: Node3D, y_bas: float) -> void:
	var h := -y_bas + 0.06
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
	f.position = Vector3(0, -h / 2 + 0.03 + 0.0275, -0.002)
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(f)
	# Centrer verticalement le contenu sur la hauteur des yeux
	for c in parent.get_children():
		(c as Node3D).position.y += h / 2 - 0.06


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

func ouvrir_lecture(titre: String, texte: String) -> void:
	fermer_lecture()
	lecture = Node3D.new()
	lecture.name = "Lecture"
	get_tree().current_scene.add_child(lecture)
	_placer_devant(lecture, 0.6)
	var y := _poser_entrees(lecture, [
		{"type": "titre", "texte": titre},
		{"type": "texte", "texte": texte},
		{"type": "bouton", "texte": "Fermer", "action": func(): fermer_lecture()},
	], 0.0, Callable())
	_fond(lecture, y)
	Sons.jouer_ui("sfx_papier", -10.0)


func fermer_lecture() -> void:
	if lecture != null:
		lecture.queue_free()
		lecture = null


# --- Écrans d'accueil et de fin -----------------------------------------------------

func ouvrir_ecran(titre: String, texte: String, boutons: Array, _avec_logo := false) -> void:
	fermer_ecran()
	fermer_menu()
	ecran = Node3D.new()
	ecran.name = "Ecran"
	get_tree().current_scene.add_child(ecran)
	_placer_devant(ecran, 0.8)
	var entrees := [{"type": "titre", "texte": titre}]
	if texte != "":
		entrees.append({"type": "texte", "texte": texte})
	for b in boutons:
		entrees.append({"type": "bouton", "texte": b[0], "action": b[1]})
	var y := _poser_entrees(ecran, entrees, 0.0, Callable())
	_fond(ecran, y)
	if not joueur.est_place():
		_a_placer = ecran


func fermer_ecran() -> void:
	if ecran != null:
		ecran.queue_free()
		ecran = null
