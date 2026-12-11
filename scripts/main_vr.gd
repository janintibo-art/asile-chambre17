class_name MainVR
extends XRController3D
## Une main en VR : rayon de visée, saisie (poignée), action (gâchette),
## aimantation des objets dans leur logement, appui direct du doigt sur le digicode.

const PORTEE := 3.5
const RAYON_PRISE := 0.10

var joueur: Node
var gauche := false
var prise: PointPrise
var tenu: Objet = null
var cible: Node = null
var point_impact := Vector3.ZERO
var rayon: MeshInstance3D
var point: MeshInstance3D
var etiquette: Label3D
var _mat_rayon: StandardMaterial3D
var _appui_doigt := AppuiDoigt.new()
var _survol: Node = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	gauche = tracker == &"left_hand"
	button_pressed.connect(_appui)
	button_released.connect(_relache)
	_modele()
	prise = PointPrise.new()
	prise.proprietaire = self
	prise.position = Vector3(0, -0.02, -0.07)
	add_child(prise)
	_mat_rayon = StandardMaterial3D.new()
	_mat_rayon.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_rayon.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_rayon.albedo_color = Color(1.0, 0.92, 0.75, 0.45)
	_mat_rayon.no_depth_test = false
	rayon = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.0025, 0.0025, 1.0)
	rayon.mesh = bm
	rayon.material_override = _mat_rayon
	rayon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rayon)
	point = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.007
	sm.height = 0.014
	sm.radial_segments = 8
	sm.rings = 4
	point.mesh = sm
	point.material_override = _mat_rayon
	point.top_level = true
	point.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(point)
	etiquette = Label3D.new()
	etiquette.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	etiquette.font_size = 30
	etiquette.pixel_size = 0.0007
	etiquette.outline_size = 10
	etiquette.outline_modulate = Color(0, 0, 0, 0.85)
	etiquette.no_depth_test = true
	etiquette.render_priority = 20
	etiquette.outline_render_priority = 19
	etiquette.top_level = true
	add_child(etiquette)
	Fab.couche(self, Fab.COUCHE_INTERFACE)


func _modele() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#3a3f44")
	m.roughness = 0.6
	var s := -1.0 if gauche else 1.0
	var racine := Node3D.new()
	racine.name = "Gant"
	racine.position = Vector3(0, -0.01, 0.05)
	add_child(racine)
	Fab.boite(racine, Vector3(0.075, 0.025, 0.09), Vector3(0, -0.01, 0.02), m)
	for i in 4:
		var lg := 0.07 if i > 0 else 0.075
		var x := (-0.027 + i * 0.018) * s
		var doigt := Fab.boite(racine, Vector3(0.016, 0.018, lg), Vector3(x, -0.008, -0.025 - lg / 2 + (0.0 if i == 0 else 0.015)), m)
		if i > 0:
			doigt.rotation_degrees = Vector3(-35, 0, 0)
			doigt.position.y -= 0.012
	Fab.boite(racine, Vector3(0.018, 0.018, 0.05), Vector3(0.045 * -s, -0.012, 0.0), m, Vector3(0, -30 * s, 0))
	Fab.boite(racine, Vector3(0.07, 0.03, 0.03), Vector3(0, -0.012, 0.08), Fab.simple("poignet", Color("#2a2d30"), 0.7))


func bout_du_doigt() -> Vector3:
	var s := -1.0 if gauche else 1.0
	return global_transform * Vector3(-0.027 * s, -0.018, -0.065)


## Le monde ne réagit pas aux gestes quand un menu, une lecture ou un écran est ouvert.
static func monde_libre(interface) -> bool:
	if Jeu.en_pause:
		return false
	if interface == null:
		return true
	return not (interface.menu_ouvert() or interface.lecture_ouverte() or interface.ecran_bloquant())


func peut_interagir_monde() -> bool:
	return monde_libre(joueur.interface if joueur != null else null)


func _physics_process(_delta: float) -> void:
	_viser()
	if not peut_interagir_monde():
		return
	if tenu != null:
		_aimanter()
	_poke()


func _viser() -> void:
	var depuis := global_position
	var dir := -global_basis.z
	var interface = joueur.interface
	var menu: bool = interface.menu_ouvert() or interface.lecture_ouverte() or interface.ecran_bloquant()
	var masque := Interaction.MASQUE_MONDE | Interaction.MASQUE_OBJETS | Interaction.MASQUE_INTERACTIFS
	if menu:
		masque = Interaction.MASQUE_UI
	var q := PhysicsRayQueryParameters3D.create(depuis, depuis + dir * PORTEE, masque)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	var nouvelle: Node = null
	if not r.is_empty():
		nouvelle = Interaction.cible_depuis(r.collider)
		point_impact = r.position
	if _survol != nouvelle:
		if _survol != null and is_instance_valid(_survol) and _survol.has_method("survol"):
			_survol.survol(false)
		_survol = nouvelle
		if _survol != null and _survol.has_method("survol"):
			_survol.survol(true)
			vibrer(0.15, 0.02)
	cible = nouvelle
	var texte := ""
	if cible != null and not menu:
		texte = Interaction.invite(cible, tenu)
	var visible_rayon := menu and cible != null or texte != ""
	rayon.visible = visible_rayon
	point.visible = visible_rayon
	if visible_rayon:
		var d := depuis.distance_to(point_impact)
		rayon.scale = Vector3(1, 1, d)
		rayon.position = Vector3(0, 0, -d / 2)
		point.global_position = point_impact
	etiquette.visible = texte != "" and Jeu.reglages["indications"]
	if etiquette.visible:
		etiquette.text = texte
		etiquette.global_position = point_impact + Vector3(0, 0.06, 0)


## Les objets tenus s'insèrent tout seuls quand on les approche de leur logement.
func _aimanter() -> void:
	for n in get_tree().get_nodes_in_group("reception"):
		if n == tenu or not is_instance_valid(n) or not (n as Node3D).is_visible_in_tree():
			continue
		if not n.peut_recevoir(tenu):
			continue
		var d: float = tenu.global_position.distance_to(n.position_reception())
		if d < n.rayon_reception:
			var o := tenu
			n.recevoir(o)
			if o.consomme:
				tenu = null
			vibrer(0.6, 0.1)
			return


## Appui direct de l'index sur les touches du digicode : un seul chiffre par contact.
func _poke() -> void:
	var t := _appui_doigt.mettre_a_jour(bout_du_doigt(), get_tree().get_nodes_in_group("touches"))
	if t != null:
		(t as Bouton).activer(null)
		vibrer(0.4, 0.04)


func _appui(nom: String) -> void:
	match nom:
		"grip_click":
			if peut_interagir_monde():
				_saisir()
		"trigger_click":
			_gachette()
		"ax_button":
			if tenu != null and peut_interagir_monde():
				tenu.utiliser()
		"by_button", "menu_button":
			if gauche:
				joueur.interface.basculer_menu()


func _relache(nom: String) -> void:
	if nom == "grip_click" and tenu != null:
		var o := tenu
		tenu = null
		o.lacher(true)


func _saisir() -> void:
	if tenu != null:
		return
	var o := _objet_proche()
	if o == null and cible is Objet and (cible as Objet).peut_etre_saisi():
		o = cible
	if o == null and cible is Objet and (cible as Objet).tenu:
		o = cible
	if o != null:
		o.saisir(prise, false)
		o.decalage = _pose(o)
		tenu = o
		vibrer(0.5, 0.06)
		return
	# Poignée sur un élément du décor : on l'actionne (tiroir, porte, cadre...)
	if cible is Interactif:
		Interaction.utiliser_sur(cible, null)
		vibrer(0.3, 0.05)


func _pose(o: Objet) -> Transform3D:
	if o.est_papier:
		return Transform3D(Basis.from_euler(Vector3(deg_to_rad(55), 0, 0)), Vector3(0, 0.02, -0.06))
	return Transform3D(Basis(), Vector3.ZERO)


func _objet_proche() -> Objet:
	var forme := SphereShape3D.new()
	forme.radius = RAYON_PRISE
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = forme
	q.transform = Transform3D(Basis(), prise.global_position)
	q.collision_mask = Interaction.MASQUE_OBJETS
	var res := get_world_3d().direct_space_state.intersect_shape(q, 8)
	var meilleur: Objet = null
	var dmin := 1e9
	for r in res:
		var c = r.collider
		if c is Objet and (c as Objet).peut_etre_saisi():
			var d := (c as Objet).global_position.distance_to(prise.global_position)
			if d < dmin:
				dmin = d
				meilleur = c
	return meilleur


func _gachette() -> void:
	var interface = joueur.interface
	if interface.lecture_ouverte():
		if cible != null and cible.is_in_group("ui"):
			cible.activer(null)
		else:
			interface.fermer_lecture()
		return
	if interface.menu_ouvert() or interface.ecran_bloquant():
		if cible != null and cible.is_in_group("ui"):
			cible.activer(null)
			vibrer(0.3, 0.03)
		return
	if Jeu.en_pause:
		return
	if tenu != null and tenu.a_usage():
		if cible != null and Interaction.peut_recevoir(cible, tenu):
			_appliquer()
		else:
			tenu.utiliser()
		return
	if cible != null:
		_appliquer()


func _appliquer() -> void:
	var o := tenu
	if Interaction.utiliser_sur(cible, o):
		if o != null and (o.consomme or not o.tenu):
			tenu = null
		vibrer(0.4, 0.05)


func relacher_objet(o: Objet) -> void:
	if tenu == o:
		tenu = null


func vibrer(force: float, duree: float) -> void:
	trigger_haptic_pulse("haptic", 0.0, force, duree, 0.0)
