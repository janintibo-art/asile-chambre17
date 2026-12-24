class_name DecorGlb
extends RefCounted
## Pose des modèles Blender (fichiers .glb de modeles/) dans un niveau découpé en lieux (v58,
## d'abord pour les archives). Chaque maillage porte la couche de rendu de son lieu, pour que seules
## les lampes de ce lieu l'éclairent. Rien de solide ici : les collisions restent des boîtes posées
## par le niveau.

## Au-delà, les petits détails ne sont plus dessinés.
const DISTANCE_PETITS := 9.0

var racine: Node3D
var couches: Dictionary
var fichiers: Array
var _maillages: Dictionary = {}
var _charge := false


func _init(parent: Node3D, couches_lieux: Dictionary, glb: Array) -> void:
	couches = couches_lieux
	fichiers = glb
	racine = Node3D.new()
	racine.name = "Decor3D"
	parent.add_child(racine)


func _charger() -> void:
	_charge = true
	for f in fichiers:
		if not ResourceLoader.exists(f):
			push_warning("Modèles absents : " + str(f))
			ManifesteModeles.signaler(str(f), "")
			continue
		var sc: PackedScene = load(f)
		var r := sc.instantiate()
		for n in r.find_children("*", "MeshInstance3D", true, false):
			# Le premier nom rencontré est gardé ; un doublon est signalé (v62), jamais ignoré en silence.
			if _maillages.has(String(n.name)):
				push_warning("Modèle en double : %s (%s)" % [n.name, f])
				ManifesteModeles.signaler_doublon(str(f), String(n.name))
			else:
				_maillages[String(n.name)] = (n as MeshInstance3D).mesh
		r.free()


## Le maillage d'un modèle, ou null s'il manque (le niveau garde alors son ancien décor).
func maillage(nom: String) -> Mesh:
	if not _charge:
		_charger()
	return _maillages.get(nom, null)


func a(nom: String) -> bool:
	return maillage(nom) != null


## Pose un modèle dans un lieu ; distance > 0 : n'est plus dessiné au-delà. null s'il manque.
func poser(zone: String, nom: String, t: Transform3D, ombre := true, distance := 0.0) -> MeshInstance3D:
	var m := maillage(nom)
	if m == null:
		push_warning("Modèle absent : " + nom)
		ManifesteModeles.signaler(", ".join(PackedStringArray(fichiers)), nom)
		return null
	var mi := MeshInstance3D.new()
	mi.name = nom
	mi.set_meta("modele", nom)
	mi.set_meta("lieu", zone)
	mi.mesh = m
	mi.transform = t
	mi.layers = int(couches[zone])
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if distance > 0.0:
		mi.visibility_range_end = distance
		mi.visibility_range_end_margin = 1.0
	racine.add_child(mi)
	return mi
