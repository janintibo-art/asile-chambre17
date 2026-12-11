class_name Interaction
extends RefCounted
## Règles communes VR / PC : que vise-t-on, que propose-t-on, que se passe-t-il.

const MASQUE_MONDE := 1
const MASQUE_OBJETS := 2
const MASQUE_INTERACTIFS := 4
const MASQUE_JOUEUR := 8
const MASQUE_UI := 16


static func cible_depuis(collider: Object) -> Node:
	if collider is Interactif:
		var b: Interactif = collider
		if b.renvoi.is_valid():
			var o = b.renvoi.call()
			if o is Objet and (o as Objet).peut_etre_saisi():
				return o
		return b
	if collider is Objet:
		return collider
	return null


static func invite(cible: Node, tenu: Objet) -> String:
	if cible is Interactif:
		var b: Interactif = cible
		if b.desactive:
			return ""
		return b.invite(tenu)
	if cible is Objet:
		var o: Objet = cible
		if tenu != null and o != tenu and o.peut_recevoir(tenu):
			return o.invite(tenu)
		if o.peut_etre_saisi():
			return o.invite(null)
	return ""


## Applique l'action sur la cible. Renvoie true si quelque chose s'est passé.
static func utiliser_sur(cible: Node, tenu: Objet) -> bool:
	if cible is Interactif:
		var b: Interactif = cible
		if b.desactive:
			return false
		# Une main tient déjà la pièce : l'action à distance attend qu'elle la lâche.
		if b.geste != null and b.geste.tenue:
			return false
		if tenu != null and b.peut_recevoir(tenu):
			b.recevoir(tenu)
		else:
			b.activer(tenu)
		return true
	if cible is Objet and tenu != null and cible != tenu:
		var o: Objet = cible
		if o.peut_recevoir(tenu):
			o.recevoir(tenu)
			return true
	return false


static func peut_recevoir(cible: Node, tenu: Objet) -> bool:
	if tenu == null or cible == null or cible == tenu:
		return false
	if cible is Interactif or cible is Objet:
		return cible.peut_recevoir(tenu)
	return false
