class_name Ceinture
extends Node3D
## Ceinture du sous-sol (v37, conseils V36) : un seul emplacement, pour le bâton de service O41.
## Ranger : en VR, lâcher le bâton près de la hanche ; partout, « Ranger le bâton » dans le carnet.
## Retirer : en VR, saisir à la hanche ; partout, « Prendre le bâton » dans le carnet.
## Le bâton rangé n'a ni collision ni détection de coup, ne valide aucune énigme et ne se
## rappelle pas : c'est toujours le même objet (aucune copie), simplement mis de côté.
## La sauvegarde garde seulement l'identifiant (Jeu.equipement), jamais une position à la hanche.

const ID := "O41"
## Le bâton doit avoir été découvert (pris en main une fois).
const DRAPEAU := "s4_outil"
## v45 : la même ceinture sert au laboratoire pour le stabilisateur O51 (Laboratoire la règle).
var id_outil := ID
var drapeau := DRAPEAU
var nom_outil := "le bâton"
## Distance main – hanche pour ranger ou retirer en VR.
const RAYON := 0.2
## Hanche : sous les yeux, sur le côté, un peu en avant.
const SOUS_LES_YEUX := 0.62
const ECART_COTE := 0.2
const AVANT := 0.04
## La hauteur suit la tête lentement : se pencher ne déplace pas la ceinture d'un coup.
const LISSAGE_HAUTEUR := 1.2
## Orientation (v44, audit n°9 GA08) : la ceinture suit le corps, pas le regard. Tourner la tête
## de moins de ZONE_MORTE_LACET ne la déplace pas ; au-delà, elle reste à cette limite ; et elle
## rattrape lentement le regard (LISSAGE_LACET) quand on regarde longtemps du même côté.
## Le calcul se fait dans l'espace du joueur : tourner au stick (crans ou fluide) fait tourner
## la ceinture avec lui, tout de suite.
const ZONE_MORTE_LACET := deg_to_rad(35.0)
const LISSAGE_LACET := 2.0

## Le bâton est-il rangé ?
var range := false
## Ce qui a été fait, pour les essais : "range", "retire", "refus" ; seulement les MAX_HISTORIQUE
## derniers (v38, audit n°9 GA07), et un compteur par sorte pour toute la scène.
const MAX_HISTORIQUE := 64
var historique: Array = []
var compteurs := {"range": 0, "retire": 0, "refus": 0}
var visuel: Node3D
var _etui: MeshInstance3D
var _baton: MeshInstance3D
var _hauteur := -1.0
## Lacet de la ceinture dans l'espace du joueur (NAN : pas encore placé, ou à recaler).
var _cap := NAN


func _ready() -> void:
	name = "Ceinture"
	visuel = Node3D.new()
	visuel.name = "Visuel"
	add_child(visuel)
	# Visuel seulement (aucune collision, aucun identifiant d'objet) : un étui, et le bâton quand
	# il y est. Montré en VR seulement, où l'on voit sa hanche.
	_etui = MeshInstance3D.new()
	var e := BoxMesh.new()
	e.size = Vector3(0.06, 0.12, 0.05)
	_etui.mesh = e
	_etui.material_override = Fab.simple("etui_ceinture", Color("#2b2723"), 0.8, 0.0)
	_etui.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visuel.add_child(_etui)
	_baton = MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.05, 0.6, 0.05)
	_baton.mesh = b
	_baton.position = Vector3(0, -0.12, 0)
	_baton.rotation_degrees = Vector3(12, 0, 0)
	_baton.material_override = Fab.simple("baton_service", Color("#3c4a52"), 0.5, 0.4)
	_baton.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visuel.add_child(_baton)
	_montrer()


## Le bâton de la partie (le seul), ou null.
func baton() -> Objet:
	var o = Jeu.objets.get(id_outil)
	return o if o != null and is_instance_valid(o) else null


func _noter(quoi: String) -> void:
	historique.append(quoi)
	if historique.size() > MAX_HISTORIQUE:
		historique.pop_front()
	compteurs[quoi] = int(compteurs.get(quoi, 0)) + 1


## La ceinture sert-elle ici ? Seulement une fois le bâton découvert.
func disponible() -> bool:
	var o := baton()
	return o != null and Jeu.a(drapeau) and not o.consomme


func peut_ranger(o: Objet) -> bool:
	return o != null and o == baton() and disponible() and not range and o.tenu


## Range le bâton tenu (porteur : la main ou le joueur PC qui le tient, ou null).
func ranger(o: Objet) -> bool:
	if not peut_ranger(o):
		_noter("refus")
		return false
	var porteur := o.porteur
	if porteur != null and is_instance_valid(porteur) and porteur.has_method("relacher_objet"):
		porteur.relacher_objet(o)
	_mettre_de_cote(o)
	_noter("range")
	Sons.jouer("sfx_clic", global_position, -12.0, 0.8)
	Jeu.demander_sauvegarde()
	return true


## Sort le bâton de la ceinture vers ce porteur (une prise de main VR ou du joueur PC).
## Rend le bâton, ou null si rien n'est rangé.
func retirer(prise: Node3D) -> Objet:
	var o := baton()
	if not range or o == null or prise == null:
		_noter("refus")
		return null
	range = false
	o.range_ceinture = false
	o.visible = true
	o.global_transform = prise.global_transform
	o.saisir(prise, false)
	_ecrire_equipement()
	_montrer()
	_noter("retire")
	Jeu.demander_sauvegarde()
	return o


func _mettre_de_cote(o: Objet) -> void:
	o.tenu = false
	o.porteur = null
	o.range_ceinture = true
	o.freeze = true
	o.linear_velocity = Vector3.ZERO
	o.angular_velocity = Vector3.ZERO
	o.collision_layer = 0
	o.collision_mask = 0
	o.visible = false
	# Hors de toute zone de jeu, à l'abri : ni coup, ni énigme, ni récupération.
	o.global_transform = o.ancre_secours
	range = true
	_ecrire_equipement()
	_montrer()


func _ecrire_equipement() -> void:
	Jeu.equipement = {"version": Jeu.VERSION_EQUIPEMENT, "ceinture": id_outil if range else ""}


## Partie relue : la ceinture reprend ce que dit la sauvegarde, sans son ni sauvegarde.
func restaurer() -> void:
	var o := baton()
	if str(Jeu.equipement.get("ceinture", "")) == id_outil and o != null and Jeu.a(drapeau) and not o.consomme:
		_mettre_de_cote(o)
	else:
		range = false
		Jeu.equipement = {}
	_montrer()


func _montrer() -> void:
	if visuel == null:
		return
	visuel.visible = Jeu.en_vr and disponible()
	_baton.visible = range


## Où est la hanche (VR) : sous la tête, du côté choisi, tournée comme le regard à plat.
func position_hanche() -> Vector3:
	return visuel.global_position


func _process(delta: float) -> void:
	if not Jeu.en_vr:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var avant := _avant_stabilise(cam, delta)
	var droite := avant.cross(Vector3.UP).normalized()
	var cote := -1.0 if Jeu.reglages.get("ceinture_cote", "droite") == "gauche" else 1.0
	var y := cam.global_position.y
	_hauteur = y if _hauteur < 0.0 else lerpf(_hauteur, y, 1.0 - exp(-delta / LISSAGE_HAUTEUR))
	var p := Vector3(cam.global_position.x, 0, cam.global_position.z) + droite * ECART_COTE * cote + avant * AVANT
	p.y = maxf(0.35, _hauteur - SOUS_LES_YEUX + float(Jeu.reglages.get("ceinture_hauteur", 0.0)))
	visuel.global_transform = Transform3D(Basis.looking_at(avant, Vector3.UP), p)
	visuel.visible = disponible()


## Où regarde le corps, à plat : le regard, avec zone morte et lissage du lacet (v44).
func _avant_stabilise(cam: Node3D, delta: float) -> Vector3:
	var origine := cam.get_parent() as Node3D
	var b_local: Basis = cam.basis if origine != null else cam.global_basis
	var a := -b_local.z
	a.y = 0.0
	if a.length() < 0.01:
		a = Vector3.FORWARD
	var cible := atan2(-a.x, -a.z)
	_cap = cible if is_nan(_cap) else suivre_lacet(_cap, cible, delta)
	var local := Vector3(-sin(_cap), 0.0, -cos(_cap))
	if origine == null:
		return local
	var monde := origine.global_basis * local
	monde.y = 0.0
	return monde.normalized() if monde.length() > 0.01 else Vector3.FORWARD


## Le lacet du corps suit celui de la tête : rien sous la zone morte, une limite au-delà, et un
## lent rattrapage.
static func suivre_lacet(cap: float, cible: float, delta: float) -> float:
	var ecart := wrapf(cible - cap, -PI, PI)
	if absf(ecart) > ZONE_MORTE_LACET:
		cap = cible - signf(ecart) * ZONE_MORTE_LACET
	return lerp_angle(cap, cible, 1.0 - exp(-maxf(delta, 0.0) / LISSAGE_LACET))


## Après une téléportation ou un recentrage : la ceinture se replace face au regard.
func recaler() -> void:
	_cap = NAN
	_hauteur = -1.0


## La main est-elle assez près de la hanche ?
func a_portee(p: Vector3) -> bool:
	return Jeu.en_vr and disponible() and p.distance_to(position_hanche()) <= RAYON


# --- Sans geste (menu du carnet, PC et VR) ------------------------------------------------

## La main ou le joueur qui tient le bâton, ou null.
func porteur_du_baton(j) -> Node:
	var o := baton()
	if o == null or j == null:
		return null
	if j is JoueurVR:
		for m in [(j as JoueurVR).main_d, (j as JoueurVR).main_g]:
			if m != null and m.tenu == o:
				return m
		return null
	return j if j.get("tenu") == o else null


func ranger_depuis(j) -> bool:
	if porteur_du_baton(j) == null:
		Jeu.dire("Prends d'abord %s en main." % nom_outil, 3.0)
		_noter("refus")
		return false
	return ranger(baton())


func prendre_pour(j) -> bool:
	if not range or j == null:
		_noter("refus")
		return false
	if j is JoueurVR:
		var libre: MainVR = null
		for m in [(j as JoueurVR).main_d, (j as JoueurVR).main_g]:
			# Une main libre et suivie (v38) ; sans suivi, elle ne reçoit rien.
			if m != null and m.tenu == null and m.geste_tenu == null and m.suivi_present():
				libre = m
				break
		if libre == null:
			Jeu.dire("Aucune main libre et visible pour prendre %s." % nom_outil, 3.0)
			_noter("refus")
			return false
		var o := retirer(libre.prise)
		libre.tenu = o
		o.decalage = libre._pose(o)
		return true
	if j.get("tenu") != null:
		Jeu.dire("Tu tiens déjà quelque chose : pose-le d'abord.", 3.0)
		_noter("refus")
		return false
	var b := retirer(j.prise)
	j.tenu = b
	b.decalage = j._pose_tenue(b)
	return true
