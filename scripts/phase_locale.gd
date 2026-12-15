class_name PhaseLocale
extends Node
## Phase locale AVANT / APRÈS d'une salle (v40, chapitre 5 ; réutilisable aux chapitres 10 et 12).
##
## Trois valeurs : la phase demandée (cible, la dernière demande compte, c'est elle qui est
## sauvegardée), la phase appliquée (ce que la salle montre vraiment) et la transition entre les
## deux. Une demande pendant une transition la prolonge vers la nouvelle cible ; une demande qui
## revient à la phase appliquée l'arrête. Avec « sans clignotement », à la reprise ou sans
## animation, la phase est appliquée tout de suite. Rien ne change dans les murs ni les
## collisions : seulement les textes, les couleurs et les formes que la salle branche sur le
## signal « appliquee ».

signal appliquee(avant: bool)

## Durée d'une transition (s) : la lumière baisse, la salle change, la lumière revient.
const DUREE := 1.2

var nom := ""
var cible_avant := false
var appliquee_avant := false
var _fin := -1.0


func _init(n := "") -> void:
	nom = n


func en_transition() -> bool:
	return _fin >= 0.0


## Avancement de la transition, de 0 à 1 (1 hors transition).
func avancement() -> float:
	if not en_transition():
		return 1.0
	return clampf(1.0 - (_fin - Jeu.temps()) / DUREE, 0.0, 1.0)


## Demande une phase. Renvoie vrai si quelque chose change.
func demander(avant: bool, avec_animation := true) -> bool:
	if avant == cible_avant and not en_transition():
		return false
	cible_avant = avant
	if not avec_animation or Jeu.reglages.get("sans_clignotement", false) or not is_inside_tree():
		_appliquer()
		return true
	if cible_avant == appliquee_avant:
		# Retour à la phase montrée : la transition s'arrête là.
		_fin = -1.0
		appliquee.emit(appliquee_avant)
		return true
	_fin = Jeu.temps() + DUREE
	return true


## Met la phase demandée tout de suite (reprise, tests, sans clignotement).
func terminer() -> void:
	if en_transition() or cible_avant != appliquee_avant:
		_appliquer()


func _appliquer() -> void:
	_fin = -1.0
	appliquee_avant = cible_avant
	appliquee.emit(appliquee_avant)


func _process(_delta: float) -> void:
	if en_transition() and Jeu.temps() >= _fin:
		_appliquer()


## La phase est stable et vaut « avant » (rien d'autre ne permet de valider une étape).
func stable(avant: bool) -> bool:
	return not en_transition() and appliquee_avant == avant and cible_avant == avant


static func texte(avant: bool) -> String:
	return "AVANT" if avant else "APRÈS"


static func cle(avant: bool) -> String:
	return "AVANT" if avant else "APRES"
