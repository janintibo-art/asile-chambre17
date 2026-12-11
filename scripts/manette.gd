class_name Manette
extends RefCounted
## Manette sur la version PC Écran (v18) : boutons et sticks, avec zone morte.
## Disposition Xbox (sur PlayStation : A = croix, B = rond, X = carré, Y = triangle).
##   Stick gauche : marcher. Stick droit : regarder.
##   A ou gâchette droite : prendre / utiliser. X : utiliser l'objet tenu. Y : lire. B : lâcher.
##   LB maintenu + stick droit : tourner l'objet tenu.
##   Start : menu. Select (Back, Vue) : carnet. Dans les menus : croix ou stick pour choisir,
##   A pour valider, B pour fermer, LB / RB pour changer d'onglet.

const ZONE_MORTE := 0.2
## Vitesse du regard au stick droit poussé à fond, en radians par seconde (sensibilité normale).
const VITESSE_REGARD := 2.6
## Seuil de la gâchette droite pour compter un appui.
const SEUIL_GACHETTE := 0.6

const AIDE := "Stick gauche : marcher   •   Stick droit : regarder\nA ou RT : prendre / utiliser   •   X : utiliser l'objet tenu\nY : lire   •   B : lâcher   •   LB maintenu : tourner l'objet\nSelect : carnet   •   Start : menu"


## Valeur d'un axe, la plus forte des manettes branchées (la 0 comprise), sans zone morte.
static func axe(a: JoyAxis) -> float:
	var v := 0.0
	var appareils: Array = [0]
	for d in Input.get_connected_joypads():
		if not appareils.has(d):
			appareils.append(d)
	for d in appareils:
		var x := Input.get_joy_axis(d, a)
		if absf(x) > absf(v):
			v = x
	return v


## Stick (gauche ou droit) avec une zone morte ronde, remis à l'échelle de 0 à 1.
static func stick(droit: bool) -> Vector2:
	var v := Vector2(axe(JOY_AXIS_RIGHT_X if droit else JOY_AXIS_LEFT_X), axe(JOY_AXIS_RIGHT_Y if droit else JOY_AXIS_LEFT_Y))
	return zone_morte(v)


static func zone_morte(v: Vector2) -> Vector2:
	var l := v.length()
	if l < ZONE_MORTE:
		return Vector2.ZERO
	return v / l * minf((l - ZONE_MORTE) / (1.0 - ZONE_MORTE), 1.0)


## L'évènement vient-il de la manette (bouton, ou stick vraiment poussé) ?
static func vient_de_la_manette(e: InputEvent) -> bool:
	if e is InputEventJoypadButton:
		return true
	if e is InputEventJoypadMotion:
		return absf((e as InputEventJoypadMotion).axis_value) > 0.5
	return false


## L'évènement vient-il du clavier ou de la souris ?
static func vient_du_clavier(e: InputEvent) -> bool:
	if e is InputEventKey or e is InputEventMouseButton:
		return true
	if e is InputEventMouseMotion:
		return (e as InputEventMouseMotion).relative.length() > 4.0
	return false


## Petite vibration de toutes les manettes branchées (gags : nausée, coup sur la tête).
static func vibrer(force: float, duree: float) -> void:
	for d in Input.get_connected_joypads():
		Input.start_joy_vibration(d, clampf(force * 0.6, 0.0, 1.0), clampf(force, 0.0, 1.0), duree)
