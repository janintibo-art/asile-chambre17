class_name CombatManager
extends Node
## Le combat fictif du sous-sol (v34), propre à la scène du niveau : santé du joueur, dégâts
## reçus, difficulté, pause, défaite. Rien ici ne fait avancer une énigme : les rencontres se
## résolvent toujours par EnigmesSousSol.try_resolve, avec ou sans combat.
##
## Règles (dossier « Combat_VR », audit n°8) :
## - un dégât = un évènement à identifiant unique, compté une seule fois, borné ;
## - 0,8 s d'immunité après chaque coup reçu ; jamais de dégât en zone sûre, pendant une pause,
##   un menu, une lecture, un écran, ni après la fin du chapitre ; jamais en mode Exploration ;
## - au retour d'une pause, 1 s sans attaque ; la caméra et le corps ne bougent jamais ;
## - à 0 de santé : tout s'arrête, le joueur choisit de reprendre au dernier point sûr.

signal sante_changee(sante: float)
signal touche(degats: float, pare: bool)
signal defaite
## Un coup de bâton accepté sur un adversaire (v35) : la scène principale fait vibrer la main.
signal coup_porte(id: String)

const SANTE_MAX := 100.0
const IMMUNITE := 0.8
const GRACE_REPRISE := 1.0
const DEGATS_MAX := 50.0
const DIFFICULTES := ["exploration", "assiste", "normal", "difficile"]
const NOMS_DIFFICULTE := {"exploration": "exploration (aucune attaque)", "assiste": "assisté", "normal": "normal", "difficile": "difficile"}
## Anticipation minimale d'une attaque, quelle que soit la difficulté.
const ANTICIPATION_MIN := 0.8

var niveau: SousSol
var sante := SANTE_MAX
var vaincu := false
## Le monde est-il actif (pas de pause, menu, lecture ni écran) ? Branché par la scène principale.
var fn_actif: Callable
## Le joueur se protège-t-il avec l'outil ? Branché par la scène principale.
var fn_defense: Callable
var rencontres: Dictionary = {}
## En VR, l'outil doit ressortir de la cible entre deux coups ; sur PC, le clic suffit.
var vr := false
var degats_recus := 0
var coups_pares := 0
var _evenements: Dictionary = {}
var _derniere_touche := -10.0
var _t := 0.0
var _grace_jusqu_a := 0.0
var _etait_actif := true


func _init(n: SousSol = null) -> void:
	niveau = n


func _process(delta: float) -> void:
	_t += delta
	var actif := monde_actif()
	if actif and not _etait_actif:
		# Retour d'une pause : courte fenêtre sans attaque, entrées remises à zéro.
		_grace_jusqu_a = _t + GRACE_REPRISE
	_etait_actif = actif


func temps() -> float:
	return _t


static func difficulte() -> String:
	var d = Jeu.reglages.get("difficulte", "normal")
	return d if DIFFICULTES.has(d) else "normal"


## Les adversaires attaquent-ils ? Jamais en mode Exploration.
static func attaques_permises() -> bool:
	return difficulte() != "exploration"


static func facteur_degats() -> float:
	return {"assiste": 0.5, "difficile": 1.5}.get(difficulte(), 1.0)


static func anticipation_pour(p: ProfilEnnemi) -> float:
	var f: float = {"assiste": 2.0, "difficile": 0.85}.get(difficulte(), 1.0)
	return maxf(p.anticipation * f, ANTICIPATION_MIN)


func monde_actif() -> bool:
	if Jeu.en_pause:
		return false
	return fn_actif.call() if fn_actif.is_valid() else true


## Le combat peut-il se dérouler maintenant ?
func peut_agir() -> bool:
	return not vaincu and niveau != null and not niveau.chapitre_fini and monde_actif() and _t >= _grace_jusqu_a


## Un coup porté au joueur. Rend vrai s'il a été pris en compte (paré compris).
func recevoir(evt: Dictionary) -> bool:
	var id := str(evt.get("id", ""))
	if id == "" or _evenements.has(id):
		return false
	_evenements[id] = true
	if not peut_agir() or not attaques_permises():
		return false
	if SousSol.zone_sure(niveau.position_joueur()):
		return false
	if _t - _derniere_touche < IMMUNITE:
		return false
	var d := clampf(float(evt.get("degats", 0.0)) if typeof(evt.get("degats")) in [TYPE_FLOAT, TYPE_INT] else 0.0, 0.0, DEGATS_MAX)
	_derniere_touche = _t
	if fn_defense.is_valid() and fn_defense.call():
		coups_pares += 1
		touche.emit(0.0, true)
		Sons.jouer_ui("sfx_impact_chaise", -8.0)
		Jeu.dire("Paré avec le bâton.", 1.5)
		return true
	sante = maxf(0.0, sante - d)
	degats_recus += 1
	sante_changee.emit(sante)
	touche.emit(d, false)
	Sons.jouer_ui("sfx_impact_tissu", -6.0)
	if sante <= 0.0:
		vaincu = true
		arreter()
		defaite.emit()
	else:
		Jeu.dire("Touché. Santé : %d / %d" % [roundi(sante), roundi(SANTE_MAX)], 2.0)
	return true


## Tout s'arrête (fin, défaite, changement de niveau) : plus aucune attaque.
func arreter() -> void:
	for r in rencontres.values():
		if is_instance_valid(r):
			(r as Rencontre).arreter()


func rencontre_active() -> String:
	for id in rencontres:
		var r: Rencontre = rencontres[id]
		if is_instance_valid(r) and r.active():
			return id
	return ""
