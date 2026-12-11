class_name PointPrise
extends Node3D
## Point où l'on tient un objet (main VR ou devant la caméra).

var proprietaire: Node


func relacher_objet(o: Objet) -> void:
	if proprietaire != null and proprietaire.has_method("relacher_objet"):
		proprietaire.relacher_objet(o)
