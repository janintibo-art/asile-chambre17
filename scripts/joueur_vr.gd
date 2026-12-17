class_name JoueurVR
extends XROrigin3D
## Joueur en VR (Quest 3 autonome ou PC VR) : déplacement continu ou téléportation,
## rotation par crans ou fluide, mode assis, collisions avec le décor.
## v42 : marche et rotation fluide sans à-coups (zone morte du stick progressive,
## démarrage et arrêt en douceur sur une fraction de seconde).

var camera: XRCamera3D
var main_g: MainVR
var main_d: MainVR
var corps: CharacterBody3D
var interface: Node
var decalage_hauteur := 0.0
var _cran_pret := true
var _place := false
var _images := 0
var _visee_teleport := false
var _cible_teleport := Vector3.ZERO
var _teleport_valide := false
var marqueur: MeshInstance3D
var _mat_ok: StandardMaterial3D
var _mat_ko: StandardMaterial3D
var mouvement := 0.0
## Zone morte des sticks : en dessous, rien ; au-dessus, la vitesse part de zéro (v42).
const ZONE_MORTE_MARCHE := 0.15
const ZONE_MORTE_ROTATION := 0.2
## Secteur du stick droit qui fait tourner : |x| ≥ |y| × rapport (v48).
## 0,47 ≈ jusqu'à 65° au-dessus ou au-dessous de l'horizontale ; 1,0 = 45°.
const RAPPORT_ROTATION_CONTINU := 0.47
const RAPPORT_ROTATION_TELEPORT := 1.0
## Temps pour atteindre la vitesse demandée, et pour s'arrêter (v42).
const TEMPS_DEMARRAGE := 0.18
const TEMPS_ARRET := 0.12
const TEMPS_ROTATION := 0.15
## Vitesse de marche et de rotation réellement appliquées, lissées (v42).
var vitesse_lisse := Vector3.ZERO
var rotation_lisse := 0.0
var position_depart := Vector3.ZERO
var cap_depart := PI
var _pas := 0.0
## false : le joueur ne peut plus se déplacer ni tourner au joystick (sonné, écran de fin).
var actif := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	camera = XRCamera3D.new()
	camera.near = 0.03
	camera.far = 60.0
	add_child(camera)
	main_g = MainVR.new()
	main_g.tracker = &"left_hand"
	main_g.pose = &"aim"
	main_g.joueur = self
	add_child(main_g)
	main_d = MainVR.new()
	main_d.tracker = &"right_hand"
	main_d.pose = &"aim"
	main_d.joueur = self
	add_child(main_d)
	corps = CharacterBody3D.new()
	corps.name = "Corps"
	corps.top_level = true
	corps.collision_layer = Interaction.MASQUE_JOUEUR
	# v51 : le corps réel du joueur (seuils de fin, A10-02).
	corps.add_to_group("corps_joueur")
	corps.collision_mask = Interaction.MASQUE_MONDE
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.2
	cap.height = 1.3
	cs.shape = cap
	cs.position.y = 0.75
	corps.add_child(cs)
	add_child(corps)
	marqueur = MeshInstance3D.new()
	var tore := TorusMesh.new()
	tore.inner_radius = 0.16
	tore.outer_radius = 0.2
	tore.rings = 24
	tore.ring_segments = 6
	marqueur.mesh = tore
	marqueur.top_level = true
	marqueur.visible = false
	_mat_ok = StandardMaterial3D.new()
	_mat_ok.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_ok.albedo_color = Color(0.75, 0.95, 1.0)
	_mat_ko = _mat_ok.duplicate()
	_mat_ko.albedo_color = Color(0.9, 0.3, 0.25)
	add_child(marqueur)
	marqueur.layers = Fab.COUCHE_INTERFACE


## Place le joueur pour que ses yeux soient à « pos » (au sol) et qu'il regarde vers « cap ».
## Distance maximale devant le visage où le bâton tenu protège (combat fictif, v34).
const PORTEE_DEFENSE := 0.6


## Combat fictif du sous-sol (v34) : le bâton de service tenu devant soi (moins de 60 cm
## devant le casque) protège ; en mode Assisté, le tenir suffit.
func defense_active() -> bool:
	for m in [main_g, main_d]:
		if m == null or m.tenu == null or m.tenu.id_objet != "O41":
			continue
		# Main non suivie (v38) : sa position ne veut rien dire, elle ne protège pas.
		if not m.suivi_present():
			continue
		if CombatManager.difficulte() == "assiste":
			return true
		if camera == null:
			continue
		var rel: Vector3 = camera.global_transform.affine_inverse() * m.tenu.global_position
		if rel.z < 0.0 and rel.length() <= PORTEE_DEFENSE:
			return true
	return false


func placer(pos: Vector3, cap: float) -> void:
	var cl := camera.transform
	var avant := -cl.basis.z
	var phi := atan2(-avant.x, -avant.z)
	var psi := cap - phi
	var b := Basis(Vector3.UP, psi)
	var o := pos - b * Vector3(cl.origin.x, 0, cl.origin.z)
	o.y = decalage_hauteur
	global_transform = Transform3D(b, o)
	var cam := camera.global_position
	corps.global_position = Vector3(cam.x, 0.0, cam.z)
	corps.velocity = Vector3.ZERO
	# La ceinture se replace face au regard (téléportation, recentrage, reprise ; v44).
	var n = Jeu.niveau
	if n != null and is_instance_valid(n) and n.get("ceinture") is Ceinture:
		(n.get("ceinture") as Ceinture).recaler()


func est_place() -> bool:
	return _place


func cap_actuel() -> float:
	var avant := -camera.global_basis.z
	return atan2(-avant.x, -avant.z)


func recalibrer_hauteur() -> void:
	if Jeu.reglages["assis"]:
		decalage_hauteur = clamp(1.62 - camera.position.y, 0.0, 0.9)
	else:
		decalage_hauteur = 0.0
	position.y = decalage_hauteur


func recentrer() -> void:
	var pos := camera.global_position
	var cap := cap_actuel()
	XRServer.center_on_hmd(XRServer.RESET_BUT_KEEP_TILT, true)
	placer(Vector3(pos.x, 0, pos.z), cap)


func _physics_process(delta: float) -> void:
	# Attendre que le casque soit suivi pour placer le joueur au point de départ.
	if not _place:
		_images += 1
		if camera.transform.origin != Vector3.ZERO or _images > 30:
			_place = true
			recalibrer_hauteur()
			placer(position_depart, cap_depart)
		return
	var bloque: bool = not actif or Jeu.en_pause or interface.ecran_bloquant() or interface.menu_ouvert() or interface.lecture_ouverte()
	if bloque:
		annuler_visee()
	var gauche := main_g.get_vector2("primary")
	var droite := main_d.get_vector2("primary")
	mouvement = move_toward(mouvement, 0.0, delta * 3.0)
	var desire := Vector3.ZERO
	var continu: bool = Jeu.reglages["deplacement"] == "continu"
	if not bloque:
		_tourner_selon(droite, delta)
		if continu:
			var g := courbe_stick(gauche, ZONE_MORTE_MARCHE)
			if g != Vector2.ZERO:
				var b := camera.global_basis
				var avant := -b.z
				avant.y = 0
				avant = avant.normalized()
				var cote := b.x
				cote.y = 0
				cote = cote.normalized()
				desire = (avant * g.y + cote * g.x).limit_length(1.0) * float(Jeu.reglages["vitesse"])
		else:
			_teleportation(droite)
	else:
		rotation_lisse = 0.0
	if bloque or not continu:
		vitesse_lisse = Vector3.ZERO
	else:
		vitesse_lisse = lisser_vitesse(vitesse_lisse, desire, float(Jeu.reglages["vitesse"]), delta)
	if vitesse_lisse.length() > 0.05:
		mouvement = 1.0
	_deplacer_corps(vitesse_lisse, delta)
	if vitesse_lisse.length() > 0.1:
		_pas += delta * vitesse_lisse.length()
		if _pas > 0.8:
			_pas = 0.0
			Sons.jouer("sfx_pas", corps.global_position, -22.0, randf_range(0.85, 1.1))


func _tourner_selon(droite: Vector2, delta: float) -> void:
	var angle := 0.0
	var continu: bool = Jeu.reglages["deplacement"] == "continu"
	var commande := commande_rotation(droite, continu)
	if Jeu.reglages["rotation"] == "crans":
		if absf(commande) > 0.6 and _cran_pret:
			angle = -signf(commande) * deg_to_rad(float(Jeu.reglages["angle_cran"]))
			_cran_pret = false
		elif droite.length() < 0.3:
			_cran_pret = true
	else:
		var vmax := deg_to_rad(float(Jeu.reglages["vitesse_rotation"]))
		var cible := -commande * vmax
		rotation_lisse = move_toward(rotation_lisse, cible, vmax / TEMPS_ROTATION * delta)
		angle = rotation_lisse * delta
		if abs(rotation_lisse) > 0.01:
			mouvement = 1.0
	if angle != 0.0:
		var cam := camera.global_position
		var t := global_transform
		t.origin -= cam
		t = t.rotated(Vector3.UP, angle)
		t.origin += cam
		global_transform = t


## Stick droit vers commande de rotation, de -1 (gauche) à 1 (droite) (v48).
## Le pouce droit pousse naturellement vers le haut en allant à gauche : avant la v48,
## dès que le stick dépassait 0,6 vers le haut ou le bas, la rotation s'arrêtait net,
## d'où « du mal à tourner à gauche par moments ». Désormais :
## - marche continue (le stick droit ne sert qu'à tourner) : tout geste vers la gauche
##   ou la droite tourne, sauf un geste franchement vertical (moins de 25° du haut ou du bas) ;
## - téléportation (haut = viser) : on tourne quand le geste est plus horizontal que vertical.
## La force vient de toute la poussée du stick, pas seulement de sa part horizontale.
static func commande_rotation(droite: Vector2, continu: bool) -> float:
	var l := droite.length()
	if l <= ZONE_MORTE_ROTATION:
		return 0.0
	var ax := absf(droite.x)
	var ay := absf(droite.y)
	var rapport := RAPPORT_ROTATION_CONTINU if continu else RAPPORT_ROTATION_TELEPORT
	if ax < ay * rapport:
		return 0.0
	return signf(droite.x) * minf((l - ZONE_MORTE_ROTATION) / (1.0 - ZONE_MORTE_ROTATION), 1.0)


## Stick vers commande : zéro dans la zone morte, puis de 0 à 1 sans saut au bord (v42).
static func courbe_stick(v: Vector2, morte: float) -> Vector2:
	var l := v.length()
	if l <= morte:
		return Vector2.ZERO
	return v / l * minf((l - morte) / (1.0 - morte), 1.0)


## Rapproche la vitesse appliquée de la vitesse voulue : plein régime en TEMPS_DEMARRAGE,
## arrêt en TEMPS_ARRET (v42).
static func lisser_vitesse(actuelle: Vector3, voulue: Vector3, vmax: float, delta: float) -> Vector3:
	var temps := TEMPS_DEMARRAGE if voulue.length() >= actuelle.length() else TEMPS_ARRET
	return actuelle.move_toward(voulue, maxf(vmax, 0.1) / temps * delta)


func _deplacer_corps(desire: Vector3, delta: float) -> void:
	var cam := camera.global_position
	var cible := Vector3(cam.x, 0.0, cam.z)
	corps.velocity = (cible - corps.global_position) / max(delta, 0.001) + desire
	corps.velocity.y = 0.0
	corps.move_and_slide()
	var ecart := corps.global_position - cible
	global_position.x += ecart.x
	global_position.z += ecart.z


func _teleportation(droite: Vector2) -> void:
	if droite.y > 0.6 and abs(droite.x) < 0.5:
		_visee_teleport = true
		_calculer_teleport()
	elif _visee_teleport and droite.length() < 0.3:
		_visee_teleport = false
		marqueur.visible = false
		confirmer_teleport()


## Le stick est relâché : la destination est vérifiée une dernière fois (v20), au cas où
## quelque chose aurait changé depuis la visée. Renvoie vrai si le joueur a été déplacé.
func confirmer_teleport() -> bool:
	var valide := _teleport_valide and destination_valide(_cible_teleport)
	_teleport_valide = false
	if not valide:
		return false
	interface.clignement()
	placer(_cible_teleport, cap_actuel())
	Sons.jouer("sfx_pas", _cible_teleport, -14.0)
	return true


## Peut-on se tenir debout en p ? Assez de place pour le corps, et un endroit permis
## (le couloir seulement une fois la porte assez ouverte).
func destination_valide(p: Vector3) -> bool:
	var forme := CapsuleShape3D.new()
	forme.radius = 0.2
	forme.height = 1.3
	var qs := PhysicsShapeQueryParameters3D.new()
	qs.shape = forme
	qs.transform = Transform3D(Basis(), p + Vector3(0, 0.75, 0))
	qs.collision_mask = Interaction.MASQUE_MONDE
	if not get_world_3d().direct_space_state.intersect_shape(qs, 1).is_empty():
		return false
	# Chaque décor dit où l'on a le droit d'arriver (jamais derrière une porte fermée).
	if is_instance_valid(Jeu.niveau) and Jeu.niveau.has_method("destination_permise"):
		return Jeu.niveau.destination_permise(p)
	return Chambre.destination_permise(p)


func annuler_visee() -> void:
	_visee_teleport = false
	_teleport_valide = false
	if marqueur != null:
		marqueur.visible = false


func _calculer_teleport() -> void:
	var espace := get_world_3d().direct_space_state
	var p := main_d.global_position
	var v := -main_d.global_basis.z * 6.0
	_teleport_valide = false
	marqueur.visible = false
	for i in 50:
		var suivant := p + v * 0.03
		v.y -= 9.8 * 0.03
		var q := PhysicsRayQueryParameters3D.create(p, suivant, Interaction.MASQUE_MONDE | Interaction.MASQUE_INTERACTIFS)
		var r := espace.intersect_ray(q)
		if not r.is_empty():
			marqueur.visible = true
			marqueur.global_position = r.position + Vector3(0, 0.01, 0)
			var sol: bool = r.normal.y > 0.7 and r.position.y < 0.1 and destination_valide(r.position)
			_teleport_valide = sol
			_cible_teleport = r.position
			marqueur.material_override = _mat_ok if sol else _mat_ko
			return
		p = suivant


func autre_main(m: MainVR) -> MainVR:
	return main_d if m == main_g else main_g
