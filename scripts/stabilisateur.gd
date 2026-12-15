class_name Stabilisateur
extends Node
## O51, le stabilisateur de référence (v41, chapitre 5) : outil fictif, non balistique, tenu à
## une main. Une impulsion par appui volontaire (gâchette en VR, F ou clic sur la cible sur PC),
## jamais sur un simple mouvement ou un contact. Trois charges visibles ; RECHARGER sans coût en
## préparation et dans les deux refuges, jamais à découvert. Il ne décide pas de la fin d'une
## rencontre : un coup accepté passe par Rencontre.frapper (une seule fois), et la résolution par
## EnigmesLabo.
##
## Une impulsion n'est déchargée que si tout est bon : monde actif, outil tenu et main suivie,
## délai de 0,65 s écoulé, au moins une charge, joueur à découvert (pas depuis un refuge), une
## cible visée dans la bonne phase, à 4 m au plus, sans paroi entre l'outil et la cible ni entre
## la tête et la cible. Sinon rien n'est consommé et rien ne vibre.

signal impulsion_acceptee(id: String)

const CHARGES_MAX := 3
const PORTEE := 4.0
const DELAI := 0.65
## Distance maximale entre le rayon de visée et le point de la cible (aide de visée raisonnable,
## jamais à travers une paroi).
const RAYON_VISEE := 0.55
## Durée d'affichage du faisceau (bref, non clignotant).
const DUREE_FAISCEAU := 0.15
const POSITION := Vector3(27.9, 0.935, 12.25)
const RECHARGE_PREPARATION := Vector3(31.4, 1.05, 12.24)

var labo: Laboratoire
var objet: Objet
var charges := CHARGES_MAX
var impulsions := 0
var refus := 0
var dernier_refus := ""
## Les rencontres que l'outil peut viser (branché par RencontresLabo).
var fn_cibles: Callable
## Origine et direction de la visée : [origine, direction] (remplaçable par les tests).
var fn_visee: Callable
var _derniere := -10.0
var _faisceau: MeshInstance3D
var _fin_faisceau := -1.0
var _affichage: Label3D
var _dernier_message := -10.0
var _dernier_texte := ""
var boutons_recharge: Array = []


func _init(l: Laboratoire = null) -> void:
	labo = l


func construire() -> void:
	var o := labo.objet("O51", "Stabilisateur de référence (O51)", Vector3(0.07, 0.09, 0.26), Fab.simple("stabilisateur", Color("#c9b25a"), 0.5, 0.3), POSITION, Vector3(0, 80, 0), null, true)
	o.mass = 0.6
	# Silhouette de lecteur de codes industriel : poignée, tête, anneau diffus à l'avant.
	var poignee := MeshInstance3D.new()
	var bp := BoxMesh.new()
	bp.size = Vector3(0.05, 0.12, 0.06)
	poignee.mesh = bp
	poignee.material_override = Fab.m_noir()
	poignee.position = Vector3(0, -0.09, 0.06)
	poignee.rotation_degrees.x = -15.0
	o.add_child(poignee)
	var anneau := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.045
	cm.bottom_radius = 0.045
	cm.height = 0.02
	anneau.mesh = cm
	anneau.material_override = Fab.emissif("anneau_o51", Color("#bfe3e8"), 0.6)
	anneau.rotation_degrees.x = 90.0
	anneau.position = Vector3(0, 0, -0.135)
	o.add_child(anneau)
	_affichage = Fab.texte(o, "", Vector3(0, 0.047, 0.02), 26, 0.0006, Vector3(-90, 0, 0), Color("#1d1d1b"))
	o.sur_utiliser = func(): impulsion()
	o.indication_vr = "Gâchette : impulsion"
	objet = o
	_faisceau = MeshInstance3D.new()
	_faisceau.name = "FaisceauO51"
	var fm := CylinderMesh.new()
	fm.top_radius = 0.012
	fm.bottom_radius = 0.012
	fm.height = 1.0
	_faisceau.mesh = fm
	_faisceau.material_override = Fab.emissif("faisceau_o51", Color("#d8f0f2"), 0.9)
	_faisceau.visible = false
	labo.add_child(_faisceau)
	# Recharge de la préparation (la batterie du décor) ; celles des refuges sont sur leurs pupitres.
	ajouter_recharge(Fab.t_pos(RECHARGE_PREPARATION, Vector3(0, 180, 0)), "preparation")
	_montrer()


## Un bouton RECHARGER (préparation, pupitres des refuges).
func ajouter_recharge(t: Transform3D, zone: String) -> Bouton:
	var b := Bouton.new()
	b.name = "RechargerO51_" + zone
	b.nom = "RECHARGER (O51)"
	b.transform = t
	labo.add_child(b)
	b.forme_boite(Vector3(0.2, 0.08, 0.04))
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.2, 0.07, 0.02)
	mi.mesh = bm
	mi.material_override = Fab.simple("touche_recharge", Color("#cfe0c8"), 0.5)
	mi.layers = int(Laboratoire.COUCHES.get(zone, 1)) | 1
	b.add_child(mi)
	Fab.texte(b, "RECHARGER O51", Vector3(0, 0, 0.012), 18, 0.0006, Vector3.ZERO, Color("#22241f"))
	b.fn_invite = func(_t): return "Recharger le stabilisateur (%d / %d)" % [charges, CHARGES_MAX]
	b.sur_activer = func(_t): recharger(true)
	boutons_recharge.append(b)
	return b


func decouvert() -> bool:
	return Jeu.a("s5_o51") and objet != null and not objet.consomme


## Recharge sans coût, seulement à l'abri (préparation, refuges). Rend vrai si la charge a changé.
func recharger(avec_son: bool) -> bool:
	if not decouvert():
		_message("Aucun stabilisateur à recharger.")
		return false
	var p := labo.position_joueur()
	if Laboratoire.nom_zone(p) != "preparation" and not Laboratoire.zone_protegee(p):
		_message("Recharger dans la zone protégée.")
		return false
	if charges >= CHARGES_MAX:
		_message("Stabilisateur chargé : %d / %d." % [charges, CHARGES_MAX])
		return false
	charges = CHARGES_MAX
	_montrer()
	if avec_son:
		Sons.jouer("sfx_allumage", objet.global_position, -10.0)
		Jeu.dire("Stabilisateur rechargé : %d charges." % CHARGES_MAX, 2.5)
	return true


## Une impulsion volontaire. Rend « ok » si un coup a été accepté, sinon la raison du refus
## (rien n'est consommé).
func impulsion() -> String:
	var r := _impulsion()
	if r != "ok":
		refus += 1
		dernier_refus = r
	return r


func _impulsion() -> String:
	if objet == null or labo.chapitre_fini or labo.combat == null or not labo.combat.peut_agir():
		return "inactif"
	if not objet.tenu:
		return "non_tenu"
	if not _suivi_ok():
		return "suivi"
	var t := labo.combat.temps()
	if t - _derniere < DELAI:
		return "delai"
	if charges <= 0:
		_message("Aucune charge. Recharger dans la zone protégée.")
		return "charges"
	var j := labo.position_joueur()
	if Laboratoire.zone_protegee(j):
		_message("Depuis le refuge, utilise le pupitre.")
		return "protege"
	var visee := _visee()
	var depuis: Vector3 = visee[0]
	var dir: Vector3 = (visee[1] as Vector3).normalized()
	var r := _cible_visee(depuis, dir)
	if r == null:
		return "aucune_cible"
	if not r.menace():
		_message("Hors phase.")
		return "hors_phase"
	var p := r.cible.position_reception()
	if depuis.distance_to(p) > PORTEE:
		_message("Cible hors portée.")
		return "hors_portee"
	var espace := labo.get_world_3d().direct_space_state
	var tete := labo.position_joueur() + Vector3(0, 1.5, 0)
	var cam := labo.get_viewport().get_camera_3d() if labo.is_inside_tree() else null
	if cam != null and Laboratoire.nom_zone(cam.global_position) != "":
		tete = cam.global_position
	if not Interaction.chemin_libre(espace, depuis, p) or not Interaction.chemin_libre(espace, tete, p):
		_message("Pas de ligne libre vers la cible.")
		return "obstacle"
	if not r.peut_etre_frappe():
		return "refus"
	if not r.frapper(objet):
		return "refus"
	charges -= 1
	_derniere = t
	impulsions += 1
	_montrer()
	_montrer_faisceau(depuis, p)
	impulsion_acceptee.emit(r.profil.id)
	return "ok"


func _suivi_ok() -> bool:
	var p: Node = objet.porteur
	if p is PointPrise and (p as PointPrise).proprietaire != null:
		p = (p as PointPrise).proprietaire
	return p == null or not p.has_method("suivi_present") or bool(p.suivi_present())


## [origine, direction] : l'avant de l'outil en VR (la main qui le tient), le regard sur écran.
func _visee() -> Array:
	if fn_visee.is_valid():
		return fn_visee.call()
	var depuis := objet.global_position
	if Jeu.en_vr and objet.porteur is Node3D:
		return [depuis, -(objet.porteur as Node3D).global_transform.basis.z]
	var cam := labo.get_viewport().get_camera_3d() if labo.is_inside_tree() else null
	if cam != null:
		return [depuis, -cam.global_transform.basis.z]
	return [depuis, -objet.global_transform.basis.z]


## La rencontre active la mieux visée (le rayon passe à RAYON_VISEE au plus de sa cible).
func _cible_visee(depuis: Vector3, dir: Vector3) -> Rencontre:
	if not fn_cibles.is_valid():
		return null
	var meilleure: Rencontre = null
	var ecart := RAYON_VISEE
	for r in fn_cibles.call():
		if r == null or not is_instance_valid(r) or not (r as Rencontre).active():
			continue
		var p := (r as Rencontre).cible.position_reception()
		var v := p - depuis
		var avance := v.dot(dir)
		if avance <= 0.0:
			continue
		var d := (v - dir * avance).length()
		if d <= ecart:
			ecart = d
			meilleure = r
	return meilleure


func _montrer_faisceau(a: Vector3, b: Vector3) -> void:
	if Jeu.reglages.get("sans_clignotement", false):
		return
	var l := a.distance_to(b)
	if l < 0.05:
		return
	_faisceau.global_transform = Transform3D(Basis.looking_at(b - a, Vector3.UP if absf((b - a).normalized().y) < 0.99 else Vector3.RIGHT) * Basis(Vector3.RIGHT, -PI / 2), (a + b) / 2)
	_faisceau.scale = Vector3(1, l, 1)
	_faisceau.visible = true
	_fin_faisceau = Jeu.temps() + DUREE_FAISCEAU


func _process(_delta: float) -> void:
	if _faisceau != null and _faisceau.visible and Jeu.temps() >= _fin_faisceau:
		_faisceau.visible = false


func _montrer() -> void:
	if _affichage == null:
		return
	var barres := ""
	for k in CHARGES_MAX:
		barres += "▮" if k < charges else "▯"
	_affichage.text = "O51  %s  %d/%d" % [barres, charges, CHARGES_MAX]


## Un message à la fois, jamais à chaque image.
func _message(texte: String) -> void:
	if Jeu.temps() - _dernier_message < 0.8 and texte == _dernier_texte:
		return
	_dernier_message = Jeu.temps()
	_dernier_texte = texte
	Jeu.dire(texte, 2.5)


func arreter_tout() -> void:
	if _faisceau != null:
		_faisceau.visible = false


func etat_pieces() -> Dictionary:
	return {"charges_o51": charges}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	if d.has("charges_o51"):
		var x = d["charges_o51"]
		if not Jeu._nombre_fini(x) or float(x) != floorf(float(x)) or int(x) < 0 or int(x) > CHARGES_MAX:
			return false
	return true


## À la reprise (toujours depuis un point sûr), l'outil repart avec ses trois charges : la règle
## est affichée dans l'aide et sur l'outil.
func restaurer_etat() -> void:
	charges = CHARGES_MAX
	_derniere = -10.0
	_montrer()
