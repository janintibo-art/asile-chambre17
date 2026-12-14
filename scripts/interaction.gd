class_name Interaction
extends RefCounted
## Règles communes VR / PC : que vise-t-on, que propose-t-on, que se passe-t-il.

const MASQUE_MONDE := 1
const MASQUE_OBJETS := 2
const MASQUE_INTERACTIFS := 4
const MASQUE_JOUEUR := 8
const MASQUE_UI := 16


## Le monde réagit-il aux actions du joueur ? Non pendant un menu, une lecture ou un écran
## (accueil, fin du chapitre), ni quand le joueur est arrêté (sonné par la grosse boîte,
## issues verrouillées à la fin). Une seule règle pour les mains VR, le clavier, la souris
## et la manette (v20). joueur et interface peuvent être null (essais).
static func monde_actif(joueur, interface) -> bool:
	if Jeu.en_pause:
		return false
	if joueur != null and joueur.get("actif") == false:
		return false
	if interface == null:
		return true
	return not (interface.menu_ouvert() or interface.lecture_ouverte() or interface.ecran_bloquant())


## L'objet est-il visible depuis ce point ? Rien du décor (mur, meuble, porte, tiroir) entre les
## deux, à 4 cm près : un objet posé contre une paroi reste visible.
static func visible_depuis(espace: PhysicsDirectSpaceState3D, depuis: Vector3, o: Node3D, exclure: Array[RID] = []) -> bool:
	var p := o.global_position
	var q := PhysicsRayQueryParameters3D.create(depuis, p, MASQUE_MONDE | MASQUE_INTERACTIFS, exclure)
	var r := espace.intersect_ray(q)
	return r.is_empty() or depuis.distance_to(r.position) >= depuis.distance_to(p) - 0.04


## Y a-t-il un chemin sans mur ni cloison de depuis jusqu'au point p ? Ce qui contient le point
## lui-même (le support d'un lecteur, le fond d'un logement) ne compte pas (v25).
static func chemin_libre(espace: PhysicsDirectSpaceState3D, depuis: Vector3, p: Vector3, tolerance := 0.06) -> bool:
	var autour: Array[RID] = []
	var qp := PhysicsPointQueryParameters3D.new()
	qp.position = p
	qp.collision_mask = MASQUE_MONDE
	for h in espace.intersect_point(qp, 8):
		autour.append(h.rid)
	var r := espace.intersect_ray(PhysicsRayQueryParameters3D.create(depuis, p, MASQUE_MONDE, autour))
	return r.is_empty() or depuis.distance_to(r.position) >= depuis.distance_to(p) - tolerance


## Aide à la visée (v18) : si le rayon ne touche rien d'utile, un petit objet à prendre
## (clé, pile, fusible...) passant à moins de RAYON_AIDE du rayon est visé quand même.
const RAYON_AIDE := 0.03


## Ce que vise un rayon de depuis vers vers : {"cible": Node ou null, "position": Vector3}.
## Le rayon d'abord ; sinon l'aide à la visée, jamais à travers un mur ou un meuble.
static func viser(espace: PhysicsDirectSpaceState3D, depuis: Vector3, vers: Vector3, masque: int, exclure: Array[RID] = []) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(depuis, vers, masque, exclure)
	var r := espace.intersect_ray(q)
	var res := {"cible": null, "position": vers}
	if not r.is_empty():
		res.cible = cible_depuis(r.collider)
		res.position = r.position
	if res.cible != null or (masque & MASQUE_OBJETS) == 0:
		return res
	var o := objet_proche_du_rayon(espace, depuis, res.position, exclure)
	if o != null:
		res.cible = o
		res.position = o.global_position
	return res


## Petit objet à prendre le plus proche du segment depuis → jusqua, à moins de RAYON_AIDE,
## et visible d'ici (rien du décor entre l'œil et lui). Sinon null.
static func objet_proche_du_rayon(espace: PhysicsDirectSpaceState3D, depuis: Vector3, jusqua: Vector3, exclure: Array[RID] = []) -> Objet:
	var longueur := depuis.distance_to(jusqua)
	if longueur < 0.05:
		return null
	var dir := (jusqua - depuis) / longueur
	var forme := SphereShape3D.new()
	forme.radius = RAYON_AIDE
	var qs := PhysicsShapeQueryParameters3D.new()
	qs.shape = forme
	qs.transform = Transform3D(Basis(), depuis)
	qs.motion = dir * longueur
	qs.collision_mask = MASQUE_OBJETS
	qs.exclude = exclure
	var f := espace.cast_motion(qs)
	if f.size() < 2 or f[1] >= 1.0:
		return null
	qs.motion = Vector3.ZERO
	qs.transform = Transform3D(Basis(), depuis + dir * longueur * f[1])
	forme.radius = RAYON_AIDE + 0.004
	var meilleur: Objet = null
	var dmin := INF
	for h in espace.intersect_shape(qs, 8):
		var c = h.collider
		if not (c is Objet) or not (c as Objet).peut_etre_saisi():
			continue
		var o: Objet = c
		var p := o.global_position
		var t := clampf((p - depuis).dot(dir), 0.0, longueur + RAYON_AIDE)
		var d := (depuis + dir * t).distance_to(p)
		if d >= dmin:
			continue
		if not visible_depuis(espace, depuis, o, exclure):
			continue
		dmin = d
		meilleur = o
	return meilleur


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
