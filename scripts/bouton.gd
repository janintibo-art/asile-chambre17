class_name Bouton
extends Interactif
## Interactif générique piloté par des fonctions : sert aux pièces articulées,
## aux touches du digicode et aux boutons des menus en VR.

var sur_activer: Callable
var sur_recevoir: Callable
var condition_recevoir: Callable
var fn_invite: Callable
var touche_poke := false
## Vis : appelé avec les degrés tournés au poignet avec l'outil.
var sur_rotation: Callable


func invite(tenu: Objet) -> String:
	if fn_invite.is_valid():
		return fn_invite.call(tenu)
	return super.invite(tenu)


func activer(tenu: Objet) -> void:
	if desactive:
		return
	if sur_activer.is_valid():
		sur_activer.call(tenu)


func peut_recevoir(o: Objet) -> bool:
	if desactive or o == null:
		return false
	if condition_recevoir.is_valid():
		return condition_recevoir.call(o)
	return accepte.has(o.id_objet)


func recevoir(o: Objet) -> void:
	if sur_recevoir.is_valid():
		sur_recevoir.call(o)
