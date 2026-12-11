class_name Devissage
extends RefCounted
## Dévissage au poignet, pour une main : la pointe du tournevis tenu entre dans la tête
## d'une vis, puis chaque rotation du poignet dans le sens inverse des aiguilles d'une
## montre (vu de face) fait tourner la vis. L'autre sens ne fait rien, comme un cliquet :
## on revient en arrière et on recommence sans lâcher l'outil. Le sens peut être inversé
## dans les réglages des mains.

## Pointe du tournevis, dans le repère de l'outil (le manche suit l'axe Z).
const POINTE_TOURNEVIS := Vector3(0, 0, -0.16)
## Distance entre la pointe et la tête de la vis pour engager l'outil.
const PRISE := 0.035
## L'outil doit pointer vers la vis à 40° près.
const ANGLE_MAX := 40.0
## Un saut plus grand d'une image à l'autre (suivi perdu) est ignoré.
const PAS_MAX := 35.0
## Rotation nécessaire pour libérer une vis.
const TOUR := 360.0

var vis: Node3D = null
var _ref := Vector3.ZERO


static func tete(v: Node3D) -> Vector3:
	return v.global_transform * Vector3(0, 0, 0.008)


static func normale(v: Node3D) -> Vector3:
	return v.global_basis.z.normalized()


## outil : transformation globale du tournevis tenu. candidates : vis encore en place.
## Renvoie la vis engagée (ou null), les degrés tournés dans le sens du dévissage
## et si l'outil vient juste d'entrer dans la vis.
func mettre_a_jour(outil: Transform3D, candidates: Array) -> Dictionary:
	var res := {"vis": null, "degres": 0.0, "nouvelle": false}
	var pointe := outil * POINTE_TOURNEVIS
	var axe := -outil.basis.z.normalized()
	var meilleure: Node3D = null
	var dmin := PRISE
	for c in candidates:
		var n := c as Node3D
		if n == null or not is_instance_valid(n) or not n.is_visible_in_tree():
			continue
		if n is Interactif and (n as Interactif).desactive:
			continue
		var d := pointe.distance_to(tete(n))
		if d < dmin and rad_to_deg(axe.angle_to(-normale(n))) < ANGLE_MAX:
			dmin = d
			meilleure = n
	if meilleure == null:
		vis = null
		return res
	var nrm := normale(meilleure)
	var cote := outil.basis.x
	var r := (cote - nrm * cote.dot(nrm))
	if r.length() < 0.1:
		return res
	r = r.normalized()
	res.vis = meilleure
	if meilleure != vis:
		vis = meilleure
		_ref = r
		res.nouvelle = true
		return res
	var deg := rad_to_deg(_ref.signed_angle_to(r, nrm))
	_ref = r
	# Réglage « Sens pour dévisser » : si le geste semble à l'envers au casque.
	if Jeu.reglages["devissage_inverse"]:
		deg = -deg
	if absf(deg) <= PAS_MAX:
		res.degres = maxf(deg, 0.0)
	return res


func oublier() -> void:
	vis = null
