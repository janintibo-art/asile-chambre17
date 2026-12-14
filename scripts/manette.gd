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
## Il faut la relâcher nettement (sous ce seuil) avant qu'un nouvel appui compte (v20).
const SEUIL_RELACHE := 0.4

## Manette utilisée en dernier (v20), -1 tant qu'aucune n'a servi. Une seule manette pilote le
## jeu à la fois : deux manettes branchées ne mélangent plus leurs sticks.
static var active := -1

const AIDE := "Stick gauche : marcher   •   Stick droit : regarder\nA ou RT : prendre / utiliser   •   X : utiliser l'objet tenu\nY : lire   •   B : lâcher   •   LB maintenu : tourner l'objet\nSelect : carnet   •   Start : menu"


## Retient la manette qui vient de servir (un bouton, ou un stick vraiment poussé).
static func noter(e: InputEvent) -> void:
	if vient_de_la_manette(e):
		active = e.device


## La manette qui pilote le jeu parmi celles qui sont branchées : la dernière utilisée si elle
## l'est encore, sinon la première branchée (débrancher la manette active passe à la suivante).
## Aucune manette branchée : la dernière utilisée, ou la manette 0.
static func choisir(derniere: int, branchees: Array) -> int:
	if branchees.is_empty():
		return maxi(derniere, 0)
	if derniere < 0 or not branchees.has(derniere):
		return int(branchees[0])
	return derniere


static func appareil() -> int:
	return choisir(active, Input.get_connected_joypads())


## Valeur d'un axe de la manette active, sans zone morte.
static func axe(a: JoyAxis) -> float:
	return Input.get_joy_axis(appareil(), a)


## Bouton de la manette active enfoncé ?
static func bouton(b: JoyButton) -> bool:
	return Input.is_joy_button_pressed(appareil(), b)


## Gâchette droite enfoncée ? « etait » est son état à l'image d'avant : une gâchette enfoncée
## le reste tant qu'elle n'est pas nettement relâchée (pas d'appui en double près du seuil).
static func gachette_droite(etait: bool) -> bool:
	return axe(JOY_AXIS_TRIGGER_RIGHT) > (SEUIL_RELACHE if etait else SEUIL_GACHETTE)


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
## Suit le réglage « Vibrations » (v35) : rien si elles sont coupées.
static func vibrer(force: float, duree: float) -> void:
	var f := force * Jeu.facteur_vibrations()
	if f <= 0.0:
		return
	for d in Input.get_connected_joypads():
		Input.start_joy_vibration(d, clampf(f * 0.6, 0.0, 1.0), clampf(f, 0.0, 1.0), duree)
