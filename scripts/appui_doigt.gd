class_name AppuiDoigt
extends RefCounted
## Appui direct du doigt sur les touches du digicode, une main à la fois.
## Entrer dans une touche = un seul appui. La même touche ne se réarme que lorsque
## le doigt s'en éloigne vraiment : garder le doigt posé ne répète jamais le chiffre.

const DISTANCE_APPUI := 0.022
const DISTANCE_RELACHE := 0.034

var touche_tenue: Node3D = null


static func face(t: Node3D) -> Vector3:
	return t.global_transform * Vector3(0, 0, 0.006)


## Renvoie la touche à activer maintenant, ou null.
func mettre_a_jour(bout: Vector3, touches: Array) -> Node3D:
	var plus_proche: Node3D = null
	var d_min := DISTANCE_APPUI
	for t in touches:
		var n := t as Node3D
		if n == null or not is_instance_valid(n) or not n.is_visible_in_tree():
			continue
		var d := bout.distance_to(face(n))
		if d < d_min:
			d_min = d
			plus_proche = n
	if touche_tenue != null and not is_instance_valid(touche_tenue):
		touche_tenue = null
	if touche_tenue != null:
		if plus_proche == null or plus_proche == touche_tenue:
			if bout.distance_to(face(touche_tenue)) > DISTANCE_RELACHE:
				touche_tenue = null
			return null
	if plus_proche != null:
		touche_tenue = plus_proche
	return plus_proche


func oublier() -> void:
	touche_tenue = null
