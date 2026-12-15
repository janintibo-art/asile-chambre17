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

## Le niveau qui porte le combat (v41 : sous-sol ou laboratoire). Il fournit position_joueur(),
## zone_sure(p) et chapitre_fini.
var niveau: Node3D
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
## Identifiants des derniers coups (v38, audit n°9 GA07 : au plus MAX_EVENEMENTS, les plus anciens
## partent) ; pour les identifiants « source_numéro », le plus grand numéro déjà vu par source
## suffit à refuser un ancien coup rejoué.
const MAX_EVENEMENTS := 128
var _evenements: Dictionary = {}
var _ordre_evenements: Array = []
var _dernier_par_source: Dictionary = {}
var _derniere_touche := -10.0
var _t := 0.0
var _grace_jusqu_a := 0.0
var _etait_actif := true


func _init(n: Node3D = null) -> void:
	niveau = n


func _process(delta: float) -> void:
	_t += delta
	_suivre_pause()


## Retour d'une pause : courte fenêtre sans attaque. Vérifié à chaque image et aussi dans
## peut_agir() (v42), pour qu'une rencontre qui pense avant _process ne passe jamais à travers.
func _suivre_pause() -> bool:
	var actif := monde_actif()
	if actif and not _etait_actif:
		_grace_jusqu_a = _t + GRACE_REPRISE
	_etait_actif = actif
	return actif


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
	return not vaincu and niveau != null and not niveau.chapitre_fini and _suivre_pause() and _t >= _grace_jusqu_a


## Un coup porté au joueur. Rend vrai s'il a été pris en compte (paré compris).
func recevoir(evt: Dictionary) -> bool:
	var id := str(evt.get("id", ""))
	if id == "" or deja_vu(id, str(evt.get("source", ""))):
		return false
	_noter_evenement(id, str(evt.get("source", "")))
	# Dégâts illisibles, infinis, nuls ou négatifs : refusés avant l'immunité et tout signal (v38).
	var brut = evt.get("degats")
	if typeof(brut) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(float(brut)) or float(brut) <= 0.0:
		return false
	if not peut_agir() or not attaques_permises():
		return false
	if niveau.zone_sure(niveau.position_joueur()):
		return false
	if _t - _derniere_touche < IMMUNITE:
		return false
	var d := clampf(float(brut), 0.0, DEGATS_MAX)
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


func deja_vu(id: String, source: String) -> bool:
	if _evenements.has(id):
		return true
	var n := _numero(id, source)
	return n >= 0 and n <= int(_dernier_par_source.get(source, -1))


func _noter_evenement(id: String, source: String) -> void:
	_evenements[id] = true
	_ordre_evenements.append(id)
	while _ordre_evenements.size() > MAX_EVENEMENTS:
		_evenements.erase(_ordre_evenements.pop_front())
	var n := _numero(id, source)
	if n >= 0:
		_dernier_par_source[source] = maxi(n, int(_dernier_par_source.get(source, -1)))


## Le numéro d'un identifiant « source_numéro », ou -1.
static func _numero(id: String, source: String) -> int:
	if source == "" or not id.begins_with(source + "_"):
		return -1
	var reste := id.substr(source.length() + 1)
	return int(reste) if reste.is_valid_int() else -1


func nb_evenements() -> int:
	return _evenements.size()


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
