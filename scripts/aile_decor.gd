class_name DecorAile
extends RefCounted
## Accessoires de l'aile abandonnée faits avec Blender (v57) : main courante, réglettes éteintes,
## dalles de plafond tombées, fauteuil roulant, pied à perfusion, chariot de soins, rideau,
## cabines des sanitaires, tableau de garde, gravats, papiers, téléphone mural.
## Les modèles viennent de modeles/interieur.glb (outils/modeles/interieur.py). Rien de tout cela ne
## sert aux énigmes : les objets qu'on prend et les meubles des énigmes ne bougent pas. Chaque
## maillage porte la couche de son lieu, pour que seules les lampes de ce lieu l'éclairent.
## Collisions : de simples boîtes, seulement pour ce qui gêne vraiment le passage.

const MODELES := "res://modeles/interieur.glb"
## Au-delà, les petits détails ne sont plus dessinés (tout reste visible dans une même pièce).
const DISTANCE_PETITS := 9.0

var aile: Node3D
var racine: Node3D
var _maillages: Dictionary = {}


func _init(a: Node3D) -> void:
	aile = a


## Le maillage d'un modèle (null s'il manque : le jeu reste jouable, un avertissement).
func maillage(nom: String) -> Mesh:
	if _maillages.is_empty() and ResourceLoader.exists(MODELES):
		var sc: PackedScene = load(MODELES)
		var r := sc.instantiate()
		for n in r.find_children("*", "MeshInstance3D", true, false):
			_maillages[String(n.name)] = (n as MeshInstance3D).mesh
		r.free()
	if not _maillages.has(nom):
		push_warning("Modèle de l'aile absent : " + nom)
		ManifesteModeles.signaler(MODELES, nom)
		return null
	return _maillages[nom]


## Pose un modèle dans un lieu ; distance > 0 : n'est plus dessiné au-delà.
func poser(zone: String, nom: String, t: Transform3D, ombre := true, distance := 0.0) -> MeshInstance3D:
	var m := maillage(nom)
	if m == null:
		return null
	var mi := MeshInstance3D.new()
	mi.name = nom
	mi.set_meta("modele", nom)
	mi.set_meta("lieu", zone)
	mi.mesh = m
	mi.transform = t
	mi.layers = int(Aile.COUCHES[zone])
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if distance > 0.0:
		mi.visibility_range_end = distance
		mi.visibility_range_end_margin = 1.0
	racine.add_child(mi)
	return mi


func construire() -> void:
	racine = Node3D.new()
	racine.name = "Decor3D"
	aile.add_child(racine)
	_couloir()
	_poste()
	_chambre_16()
	_local_technique()
	_sanitaires()
	_chambre_18()


func _col(taille: Vector3, pos: Vector3, rot := Vector3.ZERO) -> void:
	Fab.collision(aile.monde, taille, pos, rot)


func _couloir() -> void:
	var h: float = Aile.H
	# Mains courantes entre les portes, des deux côtés (mur nord face au sud, mur sud face au nord).
	for x in [5.55, 10.8, 15.05]:
		poser("couloir", "MainCourante", Fab.t_pos(Vector3(x, 0, 6.0)))
	for x in [9.3, 13.2]:
		poser("couloir", "MainCourante", Fab.t_pos(Vector3(x, 0, 8.4), Vector3(0, 180, 0)))
	# Réglettes mortes entre les blocs de secours, une dalle manquante et celle qui est tombée.
	for x in [9.15, 14.65]:
		poser("couloir", "PlafonnierEteint", Fab.t_pos(Vector3(x, h, 7.2)), false)
	poser("couloir", "TrouPlafond", Fab.t_pos(Vector3(10.3, h, 6.95), Vector3(0, 20, 0)), false)
	poser("couloir", "DalleTombee", Fab.t_pos(Vector3(10.45, 0, 7.25), Vector3(0, 35, 0)), false)
	# Fauteuil roulant abandonné entre les deux chambres condamnées.
	poser("couloir", "FauteuilRoulant", Fab.t_pos(Vector3(16.35, 0, 7.95), Vector3(0, 105, 0)))
	_col(Vector3(0.75, 0.95, 0.7), Vector3(16.35, 0.475, 7.95), Vector3(0, 105, 0))
	# Gravats au pied des murs, papiers échappés d'un dossier, téléphone de service décroché.
	poser("couloir", "Gravats", Fab.t_pos(Vector3(6.3, 0, 6.4)), false, DISTANCE_PETITS)
	poser("couloir", "Gravats", Fab.t_pos(Vector3(12.6, 0, 8.0), Vector3(0, 180, 0)), false, DISTANCE_PETITS)
	poser("couloir", "Gravats", Fab.t_pos(Vector3(18.4, 0, 6.4)), false, DISTANCE_PETITS)
	poser("couloir", "PapiersSol", Fab.t_pos(Vector3(7.9, 0, 7.55), Vector3(0, 15, 0)), false, DISTANCE_PETITS)
	poser("couloir", "TelephoneMural", Fab.t_pos(Vector3(7.45, 1.45, 6.0)), false, DISTANCE_PETITS)


func _poste() -> void:
	var h: float = Aile.H
	# Tableau de garde sur le mur est, chariot de soins oublié, réglette morte.
	poser("poste", "TableauGarde", Fab.t_pos(Vector3(10.9, 1.5, 3.4), Vector3(0, -90, 0)))
	poser("poste", "ChariotSoins", Fab.t_pos(Vector3(10.45, 0, 5.15), Vector3(0, -80, 0)))
	_col(Vector3(0.64, 0.95, 0.49), Vector3(10.45, 0.475, 5.15), Vector3(0, -80, 0))
	poser("poste", "PlafonnierEteint", Fab.t_pos(Vector3(7.2, h, 4.5)), false)
	poser("poste", "PapiersSol", Fab.t_pos(Vector3(7.5, 0, 3.6), Vector3(0, 70, 0)), false, DISTANCE_PETITS)


func _chambre_16() -> void:
	var h: float = Aile.H
	# Pied à perfusion au pied du lit, rideau de séparation à moitié tiré derrière lui, plafond
	# éventré près de la porte. Le passage de la porte à la table de nuit (x > 12,5) reste libre.
	poser("chambre_16", "PiedPerfusion", Fab.t_pos(Vector3(11.6, 0, 4.3), Vector3(0, 30, 0)))
	_col(Vector3(0.12, 1.9, 0.12), Vector3(11.6, 0.95, 4.3))
	poser("chambre_16", "Rideau", Fab.t_pos(Vector3(11.95, h, 4.75)))
	poser("chambre_16", "TrouPlafond", Fab.t_pos(Vector3(14.1, h, 4.6)), false)
	poser("chambre_16", "Gravats", Fab.t_pos(Vector3(14.5, 0, 4.8), Vector3(0, -90, 0)), false, DISTANCE_PETITS)


func _local_technique() -> void:
	# Le tableau électrique (mur nord) et l'établi (mur ouest) restent dégagés.
	poser("local_technique", "Gravats", Fab.t_pos(Vector3(18.5, 0, 5.42), Vector3(0, 180, 0)), false, DISTANCE_PETITS)
	poser("local_technique", "PlafonnierEteint", Fab.t_pos(Vector3(18.2, Aile.H, 4.0), Vector3(0, 90, 0)), false)
	poser("local_technique", "TrouPlafond", Fab.t_pos(Vector3(18.55, Aile.H, 2.6), Vector3(0, -15, 0)), false)
	poser("local_technique", "DalleTombee", Fab.t_pos(Vector3(18.45, 0, 2.75), Vector3(0, 70, 0)), false)
	poser("local_technique", "PapiersSol", Fab.t_pos(Vector3(16.6, 0, 4.6), Vector3(0, 300, 0)), false, DISTANCE_PETITS)


func _sanitaires() -> void:
	# Deux cabines au fond, contre le mur ouest ; la première entoure les toilettes du jeu.
	var r: Rect2 = Aile.ZONES["sanitaires"]
	var o := Vector3(r.position.x, 0, r.end.y)
	poser("sanitaires", "Cabines", Fab.t_pos(o))
	for x in [1.3, 2.6]:
		_col(Vector3(0.04, 1.7, 1.35), o + Vector3(x, 1.0, -0.675))
	for x in [0.225, 1.525]:
		_col(Vector3(0.45, 1.7, 0.04), o + Vector3(x, 1.0, -1.35))
	# Portes entrouvertes (v62) : on les traversait. Mêmes angles et mêmes charnières que le modèle
	# (cabines() dans outils/modeles/interieur.py) ; la première cabine reste ouverte.
	for p in [[0.45, 75.0], [1.75, 25.0]]:
		var sens := Basis(Vector3.UP, deg_to_rad(p[1])) * Vector3(0.41, 0, 0)
		_col(Vector3(0.82, 1.7, 0.03), o + Vector3(p[0], 1.0, -1.35) + sens, Vector3(0, p[1], 0))
	_col(Vector3(0.4, 0.43, 0.5), o + Vector3(1.95, 0.215, -0.45))
	_col(Vector3(0.42, 0.8, 0.18), o + Vector3(1.95, 0.4, -0.1))
	poser("sanitaires", "PlafonnierEteint", Fab.t_pos(Vector3(6.0, Aile.H, 10.0), Vector3(0, 90, 0)), false)
	poser("sanitaires", "PapiersSol", Fab.t_pos(Vector3(6.4, 0, 10.0), Vector3(0, 200, 0)), false, DISTANCE_PETITS)


func _chambre_18() -> void:
	# La chambre de la chaise qui bouge reste dégagée : une réglette morte, des feuilles au sol.
	poser("chambre_18", "PlafonnierEteint", Fab.t_pos(Vector3(10.4, Aile.H, 9.6)), false)
	poser("chambre_18", "PapiersSol", Fab.t_pos(Vector3(10.95, 0, 10.2), Vector3(0, 120, 0)), false, DISTANCE_PETITS)
