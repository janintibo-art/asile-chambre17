class_name MainVR
extends XRController3D
## Une main en VR : rayon de visée, saisie (poignée), action (gâchette),
## aimantation des objets dans leur logement, appui direct du doigt sur le digicode,
## gestes à la main (tirer un tiroir, pousser une porte, dévisser au poignet).

const PORTEE := 3.5
## Distance de prise des objets par défaut (réglable : « Distance de prise »).
const RAYON_PRISE := 0.10
## Point de la main qui saisit les poignées : au creux des doigts repliés.
const POINT_GESTE := Vector3(0, -0.025, -0.035)
## Point où les objets sont tenus, devant la paume.
const POINT_PRISE := Vector3(0, -0.02, -0.07)
## Bout de l'index, au bout de sa deuxième phalange (longueur 7,5 cm : 0,23 + 0,52 / 2).
const BOUT_INDEX := 0.075 * (0.23 + 0.26)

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
## Pièce tenue à la main (tiroir, porte...), ou null.
var geste_tenu: Geste = null
var _devissage := Devissage.new()
var _degres_vibration := 0.0
## Force de la dernière vibration demandée, réglage appliqué (pour les essais).
var derniere_vibration := -1.0
var _poignee_proche: Geste = null
var _doigts: Array = []
var _phalanges: Array = []
var _pouce: Node3D
var _index: Node3D
## Suivi de la manette (v38, audit n°9 GA01) : perdu, la main ne déclenche plus rien ; revenu,
## elle attend REBASE_SUIVI secondes (position recalée) avant d'agir sur le monde.
const REBASE_SUIVI := 0.25
var suivi_avant := true
var _rebase_jusqu_a := 0.0
## Événements refusés faute de suivi (pour les essais).
var refus_suivi := 0
## Réglage des mains (v17) : déplace, tourne et agrandit le gant et ses points de prise.
var reglage: Node3D
var decalage := Transform3D.IDENTITY
## Points de prise montrés pendant le réglage : objets, poignées, bout de l'index.
var marques: Node3D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	gauche = tracker == &"left_hand"
	button_pressed.connect(_appui)
	button_released.connect(_relache)
	_modele()
	prise = PointPrise.new()
	prise.proprietaire = self
	prise.position = POINT_PRISE
	add_child(prise)
	_marques()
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
	Jeu.reglages_changes.connect(appliquer_reglages)
	appliquer_reglages()


func _modele() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#4a5157")
	m.roughness = 0.8
	var s := -1.0 if gauche else 1.0
	if reglage == null:
		reglage = Node3D.new()
		reglage.name = "ReglageMain"
		add_child(reglage)
	var racine := Node3D.new()
	racine.name = "Gant"
	racine.position = Vector3(0, -0.01, 0.05)
	reglage.add_child(racine)
	# Paume : capsule aplatie
	var paume := _capsule(racine, 0.042, 0.11, m)
	paume.name = "Paume"
	paume.position = Vector3(0, -0.01, 0.028)
	paume.rotation_degrees = Vector3(90, 0, 0)
	paume.scale = Vector3(1.0, 1.0, 0.38)
	# Doigts en deux phalanges, articulés : ils se plient quand on serre la poignée ou la gâchette.
	var longueurs := [0.075, 0.08, 0.075, 0.062]
	for i in 4:
		var lg: float = longueurs[i]
		var base := Node3D.new()
		base.name = "Doigt%d" % i
		base.position = Vector3((-0.027 + i * 0.018) * s, -0.008, -0.022)
		racine.add_child(base)
		var p1 := _capsule(base, 0.0085, lg * 0.58, m)
		p1.position = Vector3(0, 0, -lg * 0.27)
		p1.rotation_degrees = Vector3(90, 0, 0)
		var milieu := Node3D.new()
		milieu.name = "Phalange"
		milieu.position = Vector3(0, 0, -lg * 0.52)
		base.add_child(milieu)
		var p2 := _capsule(milieu, 0.008, lg * 0.52, m)
		p2.position = Vector3(0, 0, -lg * 0.23)
		p2.rotation_degrees = Vector3(90, 0, 0)
		if i == 0:
			_index = base
		else:
			_doigts.append(base)
		_phalanges.append(milieu)
	_pouce = Node3D.new()
	_pouce.name = "Pouce"
	_pouce.position = Vector3(0.036 * -s, -0.014, 0.038)
	racine.add_child(_pouce)
	var pc := _capsule(_pouce, 0.0095, 0.055, m)
	pc.position = Vector3(0, 0, -0.024)
	pc.rotation_degrees = Vector3(90, 0, 0)
	var poignet := Fab.simple("poignet", Color("#2a2d30"), 0.7)
	var manchette := _capsule(racine, 0.036, 0.075, poignet)
	manchette.position = Vector3(0, -0.012, 0.1)
	manchette.rotation_degrees = Vector3(90, 0, 0)
	manchette.scale = Vector3(1.0, 1.0, 0.75)
	plier_doigts(0.0, 0.0)


func _capsule(parent: Node3D, rayon: float, hauteur: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CapsuleMesh.new()
	c.radius = rayon
	c.height = maxf(hauteur, rayon * 2.0 + 0.001)
	c.radial_segments = 10
	c.rings = 3
	mi.mesh = c
	mi.material_override = mat
	parent.add_child(mi)
	return mi


## Pose du gant : serrer (0 à 1) plie les trois doigts et le pouce, gachette (0 à 1) plie l'index.
## Main ouverte : l'index reste tendu pour appuyer sur les touches.
## Pliage des doigts réglable : « Doigts au repos » et « Doigts serrés ».
func plier_doigts(serrer: float, gachette: float) -> void:
	var s := -1.0 if gauche else 1.0
	var repos := float(Jeu.reglages["doigts_repos"])
	var serres := float(Jeu.reglages["doigts_serres"])
	for k in _doigts.size():
		var a := repos + (serres - repos) * serrer
		(_doigts[k] as Node3D).rotation_degrees = Vector3(-a, 0, 0)
		(_phalanges[k + 1] as Node3D).rotation_degrees = Vector3(-a * 1.1, 0, 0)
	if _index != null:
		var ai := 60.0 * gachette + 12.0 * serrer
		_index.rotation_degrees = Vector3(-ai, 0, 0)
		(_phalanges[0] as Node3D).rotation_degrees = Vector3(-ai * 1.1, 0, 0)
	if _pouce != null:
		_pouce.rotation_degrees = Vector3(-8.0 * serrer, (-32.0 - 28.0 * serrer) * s, 0)


func _pose_du_gant() -> void:
	var serrer := 1.0 if (tenu != null or geste_tenu != null) else get_float("grip")
	plier_doigts(clampf(serrer, 0.0, 1.0), clampf(get_float("trigger"), 0.0, 1.0))


func point_geste() -> Vector3:
	return global_transform * (decalage * POINT_GESTE)


## Bout de l'index tel qu'on le voit (v18) : il suit le pli du doigt, la taille et la position
## réglées. Le chiffre du digicode se tape quand ce bout touche la touche.
func bout_du_doigt() -> Vector3:
	if _phalanges.size() > 0 and (_phalanges[0] as Node3D).is_inside_tree():
		return (_phalanges[0] as Node3D).global_transform * Vector3(0, 0, -BOUT_INDEX)
	return global_transform * (decalage * bout_du_doigt_local())


## Bout de l'index, main ouverte, dans le repère de la manette (sans réglage).
func bout_du_doigt_local() -> Vector3:
	var s := -1.0 if gauche else 1.0
	return Vector3(-0.027 * s, -0.018, 0.028 - 0.075 * 0.52 - BOUT_INDEX)


## Distance de prise des objets, en mètres (réglage « Distance de prise »).
static func rayon_prise() -> float:
	return float(Jeu.reglages["distance_prise"]) * 0.01


## Décalage du gant d'après les réglages : avant, haut, écart (vers l'extérieur),
## inclinaison (bout des doigts vers le haut), rotation du poignet (dessus de la main
## vers l'extérieur) et taille. Les deux mains sont réglées en miroir.
static func decalage_reglages(r: Dictionary, main_gauche: bool) -> Transform3D:
	var s := -1.0 if main_gauche else 1.0
	var pos := Vector3(float(r["main_ecart"]) * 0.01 * s, float(r["main_haut"]) * 0.01, -float(r["main_avant"]) * 0.01)
	var b := Basis.from_euler(Vector3(deg_to_rad(float(r["main_inclinaison"])), 0.0, -deg_to_rad(float(r["main_rotation"])) * s))
	var k := float(r["main_taille"]) / 100.0
	return Transform3D(b.scaled(Vector3(k, k, k)), pos)


## Applique les réglages des mains : gant, point où l'on tient les objets, marques.
func appliquer_reglages() -> void:
	decalage = decalage_reglages(Jeu.reglages, gauche)
	if reglage != null:
		reglage.transform = decalage
	if prise != null:
		prise.transform = Transform3D(decalage.basis.orthonormalized(), decalage * POINT_PRISE)
	if marques != null:
		marques.visible = bool(Jeu.reglages["montrer_prise"])
		(marques.get_node("Objets") as Node3D).position = decalage * POINT_PRISE
		(marques.get_node("Poignees") as Node3D).position = decalage * POINT_GESTE
		_placer_marques()
	if _doigts.size() > 0:
		plier_doigts(0.0, 0.0)


func _placer_marques() -> void:
	if marques == null or not marques.visible or not marques.is_inside_tree():
		return
	(marques.get_node("Index") as Node3D).global_position = bout_du_doigt()


## Trois petites boules vues à travers le gant : jaune = objets, verte = poignées, bleue = index.
func _marques() -> void:
	marques = Node3D.new()
	marques.name = "MarquesPrise"
	marques.visible = false
	add_child(marques)
	for m in [["Objets", Color(1.0, 0.85, 0.2)], ["Poignees", Color(0.35, 1.0, 0.45)], ["Index", Color(0.35, 0.65, 1.0)]]:
		var mi := MeshInstance3D.new()
		mi.name = m[0]
		var sm := SphereMesh.new()
		sm.radius = 0.006
		sm.height = 0.012
		sm.radial_segments = 8
		sm.rings = 4
		mi.mesh = sm
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = m[1]
		mat.no_depth_test = true
		mat.render_priority = 30
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		marques.add_child(mi)


## Le monde ne réagit pas aux gestes quand un menu, une lecture ou un écran est ouvert.
static func monde_libre(interface) -> bool:
	return Interaction.monde_actif(null, interface)


## Ni quand le joueur est arrêté : sonné par la grosse boîte, ou issues verrouillées (v20).
func peut_interagir_monde() -> bool:
	if joueur == null:
		return Interaction.monde_actif(null, null)
	return Interaction.monde_actif(joueur, joueur.get("interface"))


func _physics_process(_delta: float) -> void:
	_viser()
	_pose_du_gant()
	_placer_marques()
	_verifier_suivi()
	if not peut_interagir_monde() or not suivi_present():
		_suspendre()
		return
	if Jeu.temps_reel() < _rebase_jusqu_a:
		return
	if geste_tenu != null:
		_suivre_geste()
	elif tenu != null:
		_aimanter()
		_devisser()
		_porter_a_la_bouche()
	_poke()
	_indiquer_poignee()
	_indiquer_objet_tenu()


func _viser() -> void:
	var depuis := global_position
	var dir := -global_basis.z
	var interface = joueur.interface
	var menu: bool = interface.menu_ouvert() or interface.lecture_ouverte() or interface.ecran_bloquant()
	var masque := Interaction.MASQUE_MONDE | Interaction.MASQUE_OBJETS | Interaction.MASQUE_INTERACTIFS
	if menu:
		masque = Interaction.MASQUE_UI
	var r := Interaction.viser(get_world_3d().direct_space_state, depuis, depuis + dir * PORTEE, masque)
	var nouvelle: Node = r.cible
	# Joueur arrêté sans menu (sonné, issues verrouillées) : la main ne vise rien, ne propose rien.
	if not menu and not peut_interagir_monde():
		nouvelle = null
	if nouvelle != null or not menu:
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
		if not aimantable(n, tenu):
			continue
		if not n.peut_recevoir(tenu):
			continue
		var d: float = tenu.global_position.distance_to(n.position_reception())
		if d < n.rayon_reception:
			# Pas à travers une cloison : le logement doit être du côté où se tient le joueur (v25).
			if not reception_du_bon_cote(n):
				continue
			var o := tenu
			n.recevoir(o)
			if o.consomme:
				tenu = null
			vibrer(0.6, 0.1)
			return


## Le logement est-il du même côté des murs que la tête du joueur ? Une main (ou l'objet tenu,
## qui n'a plus de collision) passée à travers une cloison ne valide rien de l'autre côté.
func reception_du_bon_cote(n: Node) -> bool:
	var tete = joueur.get("camera") if joueur != null else null
	if not (tete is Node3D) or not (tete as Node3D).is_inside_tree():
		return true
	return Interaction.chemin_libre(get_world_3d().direct_space_state, (tete as Node3D).global_position, n.position_reception())


## Ce logement prend-il tout seul l'objet tenu ? Les vis demandent un vrai geste.
static func aimantable(n: Node, o: Objet) -> bool:
	if n == o or not is_instance_valid(n) or not (n as Node3D).is_visible_in_tree():
		return false
	if n is Interactif and not (n as Interactif).aimant:
		return false
	return true


## Position de la tête, pour ne pas saisir une poignée à travers un mur (v30) ; null sans casque.
func position_tete():
	var tete = joueur.get("camera") if joueur != null else null
	if tete is Node3D and (tete as Node3D).is_inside_tree():
		return (tete as Node3D).global_position
	return null


## Suivi perdu : tout geste en cours s'annule ; l'objet tenu reste dans la main, figé (maintien sûr).
## Suivi revenu : l'historique de mouvement de l'objet est effacé (pas d'élan inventé) et la main
## attend un court instant avant d'agir (pas de coup ni d'aimantation sur le saut de position).
func _verifier_suivi() -> void:
	var s := suivi_present()
	if s == suivi_avant:
		return
	suivi_avant = s
	if not s:
		_suspendre()
		return
	if tenu != null:
		tenu.rebaser()
	_rebase_jusqu_a = Jeu.temps_reel() + REBASE_SUIVI


## Les commandes de cette main peuvent-elles agir sur le monde ? (Menus et lectures : voir _gachette.)
## Un nouvel appui après le retour du suivi est voulu (retour neutre) : il agit tout de suite ;
## seules les actions continues (aimantation, coup, doigt) attendent la fin du recalage.
func entree_monde_permise() -> bool:
	return suivi_present() and peut_interagir_monde()


## La manette est-elle suivie ? Sans suivi (manette cachée, hors champ), sa position ne veut
## rien dire : la pièce tenue revient comme elle était, rien n'est déclenché (v30).
func suivi_present() -> bool:
	if has_meta("suivi_test"):
		return bool(get_meta("suivi_test"))
	var xr := XRServer.primary_interface
	if xr == null or not xr.is_initialized() or not is_inside_tree():
		return true
	return get_has_tracking_data()


## La pièce suit la main ; vibrations légères pendant le mouvement, plus fortes en butée.
func _suivre_geste() -> void:
	if geste_tenu.main != self or not geste_tenu.tenue:
		geste_tenu = null
		return
	if not suivi_present():
		annuler_geste()
		return
	var r := geste_tenu.suivre(point_geste(), global_basis)
	if r.lache:
		lacher_geste()
		vibrer(0.3, 0.04)
		return
	if r.butee:
		vibrer(0.5, 0.05)
	elif r.mouvement > 0.004:
		vibrer(clampf(r.mouvement * 6.0, 0.05, 0.25), 0.02)


func lacher_geste() -> void:
	if geste_tenu != null and geste_tenu.main == self:
		geste_tenu.finir()
	geste_tenu = null


## Le geste est interrompu : la pièce revient comme elle était quand la main l'a prise.
func annuler_geste() -> void:
	if geste_tenu != null and geste_tenu.main == self:
		geste_tenu.annuler()
	geste_tenu = null


## Le monde ne répond plus (menu, lecture, écran, joueur sonné ou arrêté) : la pièce tenue
## revient à sa place sans rien déclencher, le tournevis oublie la vis, et un doigt resté posé
## sur une touche ne tapera rien à la reprise. L'objet tenu reste dans la main (v20).
func _suspendre() -> void:
	if geste_tenu != null:
		annuler_geste()
	_devissage.oublier()
	_poignee_proche = null
	if is_inside_tree():
		_appui_doigt.mettre_a_jour(bout_du_doigt(), get_tree().get_nodes_in_group("touches"))


## Tournevis en main : la pointe dans une vis, on tourne le poignet pour dévisser.
func _devisser() -> void:
	if tenu == null or tenu.id_objet != "T01":
		_devissage.oublier()
		return
	var r := _devissage.mettre_a_jour(tenu.global_transform, get_tree().get_nodes_in_group("vis"))
	if r.vis == null:
		return
	if r.nouvelle:
		vibrer(0.35, 0.04)
		_degres_vibration = 0.0
		return
	if r.degres > 0.0 and r.vis is Bouton and (r.vis as Bouton).sur_rotation.is_valid():
		(r.vis as Bouton).sur_rotation.call(r.degres)
		_degres_vibration += r.degres
		while _degres_vibration >= 30.0:
			_degres_vibration -= 30.0
			vibrer(0.25, 0.02)


## Le bol de ragoût porté à la bouche : on le mange (comme avec A / X).
func _porter_a_la_bouche() -> void:
	if tenu == null or not tenu.a_la_bouche or joueur == null or joueur.get("camera") == null:
		return
	if pres_de_la_bouche(tenu.global_position, (joueur.camera as Node3D).global_transform):
		tenu.utiliser()
		vibrer(0.5, 0.2)


## La bouche est un peu sous les yeux et devant eux.
static func pres_de_la_bouche(p: Vector3, tete: Transform3D) -> bool:
	return p.distance_to(tete * Vector3(0, -0.09, -0.07)) < 0.14


## Objet tenu qui a une action (le bol) : rappel de cette action au-dessus de lui.
func _indiquer_objet_tenu() -> void:
	if tenu == null or tenu.indication_vr == "" or etiquette.visible or not Jeu.reglages["indications"]:
		return
	etiquette.text = tenu.indication_vr
	etiquette.global_position = tenu.global_position + Vector3(0, 0.12, 0)
	etiquette.visible = true


## Main ouverte près d'une poignée : petite vibration et indication.
func _indiquer_poignee() -> void:
	var g: Geste = null
	if tenu == null and geste_tenu == null:
		g = Geste.a_portee(get_tree(), point_geste(), position_tete())
	if g != _poignee_proche and g != null:
		vibrer(0.12, 0.02)
	_poignee_proche = g
	if g == null or etiquette.visible or not Jeu.reglages["indications"]:
		return
	var texte := g.texte_invite()
	if texte == "":
		return
	etiquette.text = texte
	etiquette.global_position = g.point_poignee() + Vector3(0, 0.07, 0)
	etiquette.visible = true


## Appui direct de l'index sur les touches du digicode : un seul chiffre par contact.
func _poke() -> void:
	var t := _appui_doigt.mettre_a_jour(bout_du_doigt(), get_tree().get_nodes_in_group("touches"))
	if t != null:
		(t as Bouton).activer(null)
		vibrer(0.4, 0.04)


func _appui(nom: String) -> void:
	_verifier_suivi()
	# Sans suivi, un appui ne fait rien (sauf le menu) : il faudra rappuyer une fois la main revue.
	if not suivi_present() and nom != "by_button" and nom != "menu_button":
		refus_suivi += 1
		return
	# Un nouvel appui, la main revue : c'est le retour au neutre voulu, plus besoin d'attendre.
	if nom in ["grip_click", "trigger_click", "ax_button"]:
		_rebase_jusqu_a = 0.0
	match nom:
		"grip_click":
			if entree_monde_permise():
				_saisir()
		"trigger_click":
			_gachette()
		"ax_button":
			if tenu != null and entree_monde_permise():
				tenu.utiliser()
		"by_button", "menu_button":
			if gauche:
				joueur.interface.basculer_menu()


func _relache(nom: String) -> void:
	_verifier_suivi()
	if nom == "grip_click" and geste_tenu != null:
		lacher_geste()
		return
	if nom == "grip_click" and tenu != null:
		var o := tenu
		# Relâché sans suivi (v38) : l'objet tombe là où la main a été vue, sans élan, et ne se
		# range jamais à la ceinture (la position de la main n'est plus sûre).
		if not suivi_present():
			refus_suivi += 1
			tenu = null
			o.lacher(false)
			return
		# Lâché près de la hanche (sous-sol, v37) : le bâton se range à la ceinture.
		var ce := ceinture()
		if ce != null and entree_monde_permise() and ce.peut_ranger(o) and ce.a_portee(prise.global_position):
			if ce.ranger(o):
				vibrer(0.35, 0.05)
				return
		tenu = null
		o.lacher(true)


func _saisir() -> void:
	if tenu != null or geste_tenu != null:
		return
	# Main à la hanche, bâton rangé (sous-sol, v37) : on le reprend.
	var ce := ceinture()
	if ce != null and ce.range and ce.a_portee(prise.global_position):
		var b := ce.retirer(prise)
		if b != null:
			b.decalage = _pose(b)
			tenu = b
			vibrer(0.5, 0.06)
		return
	var o := _objet_proche()
	# L'objet que tient l'autre main, si elle est tout près : il passe d'une main à l'autre (v20).
	var passe := _objet_autre_main()
	if passe != null and (o == null or passe.global_position.distance_to(prise.global_position) < o.global_position.distance_to(prise.global_position)):
		o = passe
	# Une poignée plus proche que l'objet : on prend la pièce (tiroir, porte, cadre...).
	var p := point_geste()
	var g := Geste.a_portee(get_tree(), p, position_tete())
	if g != null and (o == null or g.distance(p) < o.global_position.distance_to(prise.global_position)):
		if g.commencer(p, self, global_basis):
			geste_tenu = g
			vibrer(0.4, 0.05)
		else:
			vibrer(0.7, 0.08)
		return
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
	forme.radius = rayon_prise()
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
			if d < dmin and _atteignable(c):
				dmin = d
				meilleur = c
	return meilleur


## La main peut-elle prendre cet objet ? Pas à travers un mur, une porte ou un tiroir fermé (v20) :
## il faut un chemin libre depuis la main, ou depuis les yeux du joueur (la main dépasse un peu
## derrière un rebord, mais on voit l'objet). Ce qui entoure l'objet lui-même (la niche, le dos
## de l'horloge où il est logé) ne le cache pas.
func _atteignable(o: Objet) -> bool:
	var chambre := get_tree().get_first_node_in_group("chambre")
	if chambre != null and chambre.has_method("dans_meuble_ferme") and chambre.dans_meuble_ferme(o.global_position):
		return false
	# Même règle dans les autres décors (aile v24 ; archives et sous-sol v31) : chacun dit quels
	# meubles sont encore fermés.
	var niveau = Jeu.niveau
	if is_instance_valid(niveau) and niveau != chambre and niveau.has_method("dans_meuble_ferme") and niveau.dans_meuble_ferme(o.global_position):
		return false
	var espace := get_world_3d().direct_space_state
	var autour: Array[RID] = []
	var qp := PhysicsPointQueryParameters3D.new()
	qp.position = o.global_position
	qp.collision_mask = Interaction.MASQUE_MONDE | Interaction.MASQUE_INTERACTIFS
	for h in espace.intersect_point(qp, 8):
		autour.append(h.rid)
	if Interaction.visible_depuis(espace, prise.global_position, o, autour):
		return true
	var tete = joueur.get("camera") if joueur != null else null
	return tete is Node3D and Interaction.visible_depuis(espace, (tete as Node3D).global_position, o, autour)


## L'objet tenu par l'autre main, si elle est à portée de celle-ci : on peut se le passer.
func _objet_autre_main() -> Objet:
	if joueur == null or not joueur.has_method("autre_main"):
		return null
	var autre = joueur.autre_main(self)
	if autre == null or autre == self or autre.tenu == null:
		return null
	var o: Objet = autre.tenu
	if o.global_position.distance_to(prise.global_position) < rayon_prise():
		return o
	return null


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
	if not entree_monde_permise():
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


## La ceinture du niveau chargé (sous-sol, laboratoire depuis la v45, sortie de service depuis
## la v49), ou null.
static func ceinture() -> Ceinture:
	var n = Jeu.niveau
	if is_instance_valid(n) and (n is SousSol or n is Laboratoire or n is SortieService or n is CourSilence):
		var c = n.get("ceinture")
		return c if c is Ceinture else null
	return null


func relacher_objet(o: Objet) -> void:
	if tenu == o:
		tenu = null


## Toutes les vibrations passent ici et suivent le réglage « Vibrations » (v35) ; rien si coupées.
func vibrer(force: float, duree: float) -> void:
	var f := force * Jeu.facteur_vibrations()
	derniere_vibration = f
	if f <= 0.0:
		return
	trigger_haptic_pulse("haptic", 0.0, f, duree, 0.0)
