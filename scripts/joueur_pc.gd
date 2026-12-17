class_name JoueurPC
extends CharacterBody3D
## Joueur sur écran : souris pour regarder, ZQSD/WASD pour marcher (touches physiques),
## E ou clic gauche pour prendre/utiliser, F pour utiliser l'objet tenu, R pour lire,
## G pour lâcher, clic droit maintenu pour tourner l'objet tenu.
## Manette aussi (v18) : voir manette.gd.

const PORTEE := 2.3
const HAUTEUR_YEUX := 1.62

var camera: Camera3D
var prise: PointPrise
var tenu: Objet = null
var cible: Node = null
var actif := true
## false : clavier, souris et manette ignorés, le monde continue (parcours de mesure, v42).
var entrees := true
## L'interface à l'écran (donnée par la scène principale) : un menu, une lecture ou un écran
## ouvert arrête le joueur (v20).
var interface: Node = null
var _tangage := 0.0
var _rotation_objet := false
var _pas := 0.0
## LB maintenu : le stick droit tourne l'objet tenu.
var _rotation_manette := false
var _gachette_appuyee := false


func _ready() -> void:
	collision_layer = Interaction.MASQUE_JOUEUR
	# v51 : le corps réel du joueur (seuils de fin, A10-02).
	add_to_group("corps_joueur")
	collision_mask = Interaction.MASQUE_MONDE
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.25
	cap.height = 1.7
	cs.shape = cap
	cs.position.y = 0.85
	add_child(cs)
	camera = Camera3D.new()
	camera.position.y = HAUTEUR_YEUX
	camera.fov = 72.0
	camera.near = 0.03
	camera.far = 60.0
	add_child(camera)
	camera.current = true
	prise = PointPrise.new()
	prise.proprietaire = self
	prise.position = Vector3(0.16, -0.13, -0.42)
	camera.add_child(prise)
	floor_max_angle = deg_to_rad(50)


## Combat fictif du sous-sol (v34) : le bâton de service en main, C ou RB maintenu pour se
## protéger ; en mode Assisté, tenir le bâton suffit.
func defense_active() -> bool:
	if tenu == null or tenu.id_objet != "O41":
		return false
	if CombatManager.difficulte() == "assiste":
		return true
	return Input.is_physical_key_pressed(KEY_C) or Manette.bouton(JOY_BUTTON_RIGHT_SHOULDER)


func placer(pos: Vector3, cap: float) -> void:
	global_position = pos
	rotation = Vector3(0, cap, 0)
	_tangage = 0.0
	camera.rotation = Vector3.ZERO


## Les commandes du joueur (clavier, souris, manette) comptent-elles ? (v42)
func commandes_libres() -> bool:
	return entrees and peut_agir()


## Le joueur peut-il marcher, regarder et agir ? Même règle que les mains en VR.
func peut_agir() -> bool:
	return Interaction.monde_actif(self, interface)


func _unhandled_input(e: InputEvent) -> void:
	if not commandes_libres():
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var m := e as InputEventMouseMotion
		if _rotation_objet and tenu != null:
			var b := tenu.decalage.basis
			b = Basis(Vector3.UP, m.screen_relative.x * 0.01) * b
			b = Basis(Vector3.RIGHT, m.screen_relative.y * 0.01) * b
			tenu.decalage.basis = b.orthonormalized()
		else:
			var s := 0.0022 * float(Jeu.reglages["sensibilite"])
			rotate_y(-m.screen_relative.x * s)
			_tangage = clamp(_tangage - m.screen_relative.y * s, -1.45, 1.45)
			camera.rotation.x = _tangage
	elif e is InputEventMouseButton:
		var b2 := e as InputEventMouseButton
		if b2.button_index == MOUSE_BUTTON_LEFT and b2.pressed:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				return
			interagir()
	elif e is InputEventKey and e.pressed and not e.echo:
		match (e as InputEventKey).physical_keycode:
			KEY_E:
				interagir()
			KEY_F:
				utiliser_tenu()
			KEY_G:
				lacher()
			KEY_R:
				lire_tenu()
	elif e is InputEventJoypadButton:
		var jb := e as InputEventJoypadButton
		if jb.pressed:
			match jb.button_index:
				JOY_BUTTON_A:
					interagir()
				JOY_BUTTON_X:
					utiliser_tenu()
				JOY_BUTTON_Y:
					lire_tenu()
				JOY_BUTTON_B:
					lacher()


## Boutons maintenus (clic droit, LB) et gâchette droite : leur état est relu à chaque image (v20)
## au lieu d'être déduit des évènements, que le joueur ne reçoit pas pendant un menu. Un bouton
## relâché pendant le menu n'est donc jamais « resté enfoncé » à la reprise, et une gâchette
## gardée enfoncée pendant le menu n'agit pas quand on revient au jeu.
func _suivre_boutons() -> void:
	var libre := commandes_libres()
	_rotation_objet = libre and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	_rotation_manette = libre and Manette.bouton(JOY_BUTTON_LEFT_SHOULDER)
	var appuyee := Manette.gachette_droite(_gachette_appuyee)
	if appuyee and not _gachette_appuyee and libre:
		interagir()
	_gachette_appuyee = appuyee


func _physics_process(delta: float) -> void:
	var dir := Vector2.ZERO
	if commandes_libres():
		if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			dir.y -= 1
		if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			dir.y += 1
		if Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			dir.x -= 1
		if Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			dir.x += 1
	# Stick gauche : on peut marcher doucement en le poussant à peine.
	var force := 1.0
	if dir == Vector2.ZERO and commandes_libres():
		dir = Manette.stick(false)
		force = minf(dir.length(), 1.0)
	var vitesse := float(Jeu.reglages["vitesse"]) * 1.15 * force
	var v := (transform.basis * Vector3(dir.x, 0, dir.y)).normalized() * vitesse
	velocity.x = v.x
	velocity.z = v.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= 9.8 * delta
	move_and_slide()
	if dir != Vector2.ZERO and is_on_floor():
		_pas += delta * vitesse
		if _pas > 0.75:
			_pas = 0.0
			Sons.jouer("sfx_pas", global_position, -22.0, randf_range(0.85, 1.1))
	_viser()


## Stick droit : regarder (ou tourner l'objet tenu avec LB maintenu).
func _process(delta: float) -> void:
	_suivre_boutons()
	if not peut_agir():
		return
	var r := Manette.stick(true)
	if r == Vector2.ZERO:
		return
	# Courbe douce : précis près du centre, rapide poussé à fond.
	var c := r * r.length()
	if _rotation_manette and tenu != null:
		var b := tenu.decalage.basis
		b = Basis(Vector3.UP, c.x * 2.5 * delta) * b
		b = Basis(Vector3.RIGHT, c.y * 2.5 * delta) * b
		tenu.decalage.basis = b.orthonormalized()
		return
	var s := Manette.VITESSE_REGARD * float(Jeu.reglages["sensibilite"]) * delta
	var sens_y := -1.0 if Jeu.reglages["manette_inverser"] else 1.0
	rotate_y(-c.x * s)
	_tangage = clamp(_tangage - c.y * s * sens_y, -1.45, 1.45)
	camera.rotation.x = _tangage


func _viser() -> void:
	var depuis := camera.global_position
	var vers := depuis - camera.global_basis.z * PORTEE
	var r := Interaction.viser(get_world_3d().direct_space_state, depuis, vers, Interaction.MASQUE_MONDE | Interaction.MASQUE_OBJETS | Interaction.MASQUE_INTERACTIFS, [get_rid()])
	cible = r.cible


func invite() -> String:
	if not peut_agir():
		return ""
	return Interaction.invite(cible, tenu)


func interagir() -> void:
	if not peut_agir() or cible == null:
		return
	if Interaction.utiliser_sur(cible, tenu):
		if tenu != null and (tenu.consomme or not tenu.tenu):
			tenu = null
		return
	if cible is Objet and (cible as Objet).peut_etre_saisi():
		if tenu != null:
			lacher()
		prendre(cible)


func prendre(o: Objet) -> void:
	o.saisir(prise, false)
	tenu = o
	o.decalage = _pose_tenue(o)


func _pose_tenue(o: Objet) -> Transform3D:
	if o.est_papier:
		# À plat face à la caméra, au centre de la vue : lisible directement.
		return Transform3D(Basis.from_euler(Vector3(deg_to_rad(90), 0, 0)), Vector3(-0.16, 0.11, 0.12))
	if o is LampeUV:
		# Légèrement orientée pour que le faisceau croise le viseur vers 1,5 m.
		return Transform3D(Basis.from_euler(Vector3(deg_to_rad(4.6), deg_to_rad(6.0), 0)), Vector3.ZERO)
	var taille := _taille(o)
	if taille > 0.3:
		return Transform3D(Basis(), Vector3(-0.16, -0.25, -taille * 0.9))
	return Transform3D(Basis(), Vector3.ZERO)


func _taille(o: Objet) -> float:
	var t := 0.0
	for c in o.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
			t = max(t, ((c as CollisionShape3D).shape as BoxShape3D).size.length())
	return t


func utiliser_tenu() -> void:
	if peut_agir() and tenu != null:
		tenu.utiliser()


func lire_tenu() -> void:
	if peut_agir() and tenu != null and tenu.texte_lecture != "":
		Jeu.lire(tenu.titre_lecture, tenu.texte_lecture)


## Lâche l'objet devant soi, sans élan, sans le faire entrer dans un mur.
func lacher() -> void:
	if tenu == null:
		return
	var o := tenu
	tenu = null
	var depuis := camera.global_position
	var vers := o.global_position
	var q := PhysicsRayQueryParameters3D.create(depuis, vers, Interaction.MASQUE_MONDE | Interaction.MASQUE_INTERACTIFS, [get_rid()])
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	if not r.is_empty():
		o.global_position = r.position + (depuis - r.position).normalized() * 0.12
	o.lacher(false)


func relacher_objet(o: Objet) -> void:
	if tenu == o:
		tenu = null
