class_name Interactif
extends AnimatableBody3D
## Élément fixe ou articulé du décor : on le vise puis on l'active
## (gâchette en VR, E ou clic gauche sur PC). Il peut aussi recevoir un objet tenu.

const COUCHE := 4  # couche 3 : interactifs

@export var nom := ""
var accepte: Array = []
var point_reception := Vector3.ZERO
var rayon_reception := 0.10
var desactive := false
## Geste à la main en VR (tiroir, porte...), ou null.
var geste: Geste = null
## En VR, un objet tenu approché du logement s'y met tout seul (false : il faut un geste).
var aimant := true
## Viser cet élément peut revenir à viser un petit objet posé dessus ou dedans
## (la pile au dos de l'horloge) : la fonction rend cet objet, ou null.
var renvoi: Callable


func _init() -> void:
	sync_to_physics = false
	collision_layer = COUCHE
	collision_mask = 0


func invite(tenu: Objet) -> String:
	if tenu != null and peut_recevoir(tenu):
		return "Utiliser %s" % tenu.nom
	return nom


func peut_activer(_tenu: Objet) -> bool:
	return not desactive


func activer(_tenu: Objet) -> void:
	pass


func peut_recevoir(o: Objet) -> bool:
	return not desactive and o != null and accepte.has(o.id_objet)


func recevoir(_o: Objet) -> void:
	pass


func position_reception() -> Vector3:
	return global_transform * point_reception


## Ajoute une forme de collision boîte.
func forme_boite(taille: Vector3, pos := Vector3.ZERO) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = taille
	cs.shape = b
	cs.position = pos
	add_child(cs)
	return cs
