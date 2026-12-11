class_name Malaise
extends Node
## Les gags de la chambre vus par le joueur (v14) : nausée après le ragoût douteux,
## coup sur la tête par la grosse boîte de l'armoire (sonné 5 secondes).
## Sur écran, la vue se penche un peu. En VR, la vue ne bouge jamais (confort) :
## seulement un voile coloré, des étoiles, des sons étouffés et des vibrations.

const DUREE_SONNE := 5.0
const DUREE_NAUSEE := 2.6
const VERT := Color(0.22, 0.34, 0.05)
## Voile noir quand on est sonné : [opacité, part de la durée]. Les yeux papillonnent,
## de moins en moins (fondus lents, jamais d'éclair).
const PAPILLONS := [[0.85, 0.0], [0.35, 0.18], [0.7, 0.3], [0.25, 0.5], [0.5, 0.64], [0.0, 1.0]]

var joueur: Node
var interface: Node
## Bloque ou libère le joueur (principal._bloquer).
var bloquer: Callable
var sonne := false
var nauseeux := false
var _tween: Tween
var _tween_vue: Tween


func _init(j: Node = null, i: Node = null, b := Callable()) -> void:
	joueur = j
	interface = i
	bloquer = b
	name = "Malaise"


func occupe() -> bool:
	return sonne or nauseeux


# --- Le ragoût -----------------------------------------------------------------------------

func vomir() -> void:
	if occupe():
		return
	nauseeux = true
	_bloquer(true)
	Sons.jouer_ui("sfx_vomi", -3.0)
	Jeu.afficher_sous_titre("[Haut-le-cœur… Vous vomissez]", 3.0)
	_vibrer(0.6, 0.35)
	_arreter()
	_tween = create_tween()
	_tween.tween_method(_voile.bind(VERT), 0.0, 0.5, 0.5)
	_tween.tween_interval(0.9)
	_tween.tween_method(_voile.bind(VERT), 0.5, 0.0, 1.1)
	# Sur écran : on se penche en avant, puis on se redresse.
	_bouger_vue("rotation:x", -0.55, 0.45, DUREE_NAUSEE - 0.45)
	get_tree().create_timer(DUREE_NAUSEE).timeout.connect(_fin_nausee)


func _fin_nausee() -> void:
	if not nauseeux:
		return
	nauseeux = false
	_voile(0.0, Color.BLACK)
	_bloquer(false)
	Jeu.dire("Ce ragoût n'aurait jamais dû quitter les cuisines.", 3.5)


# --- La grosse boîte -------------------------------------------------------------------------

func sonner(duree := DUREE_SONNE) -> void:
	if sonne:
		return
	nauseeux = false
	sonne = true
	_bloquer(true)
	_vibrer(1.0, 0.25)
	Sons.jouer_ui("sfx_acouphene", -10.0, "Master")
	if Sons.has_method("etourdir"):
		Sons.etourdir(duree)
	if interface != null and interface.has_method("etoiles"):
		interface.etoiles(duree)
	Jeu.afficher_sous_titre("[BONG !]", 2.0)
	Jeu.dire("Vous êtes sonné… La boîte disait pourtant de ne pas tirer.", 4.0)
	_arreter()
	_tween = create_tween()
	if Jeu.reglages["sans_clignotement"]:
		_tween.tween_method(_voile.bind(Color.BLACK), 0.85, 0.0, duree)
	else:
		for k in range(1, PAPILLONS.size()):
			var a: Array = PAPILLONS[k - 1]
			var b: Array = PAPILLONS[k]
			_tween.tween_method(_voile.bind(Color.BLACK), a[0], b[0], (b[1] - a[1]) * duree).set_trans(Tween.TRANS_SINE)
	# Sur écran : la tête penche sur le côté, puis revient doucement.
	_bouger_vue("rotation:z", 0.16, 0.3, duree - 0.3)
	get_tree().create_timer(duree).timeout.connect(_fin_sonne)


func _fin_sonne() -> void:
	if not sonne:
		return
	sonne = false
	_voile(0.0, Color.BLACK)
	_bloquer(false)
	Jeu.dire("Ça va mieux. Enfin, presque.", 2.5)


# --- Outils ---------------------------------------------------------------------------------------

func _bloquer(oui: bool) -> void:
	# Jamais libérer le joueur si le chapitre s'est terminé entre-temps.
	if not oui and Jeu.a("chapitre_2"):
		return
	if bloquer.is_valid():
		bloquer.call(oui)


func _voile(v: float, couleur: Color) -> void:
	if interface != null and interface.has_method("regler_voile"):
		interface.regler_voile(v, couleur)


func _arreter() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if _tween_vue != null and _tween_vue.is_valid():
		_tween_vue.kill()


## Sur écran seulement : la caméra part de son angle actuel, va à +ecart, puis revient.
func _bouger_vue(propriete: String, ecart: float, aller: float, retour: float) -> void:
	if not (joueur is JoueurPC):
		return
	var cam: Camera3D = (joueur as JoueurPC).camera
	var depart := float(cam.get_indexed(propriete))
	_tween_vue = create_tween()
	_tween_vue.tween_property(cam, propriete, depart + ecart, aller).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_vue.tween_property(cam, propriete, depart, maxf(0.1, retour)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _vibrer(force: float, duree: float) -> void:
	if not (joueur is JoueurVR):
		Manette.vibrer(force, duree)
	if joueur is JoueurVR:
		for m in [(joueur as JoueurVR).main_g, (joueur as JoueurVR).main_d]:
			if m != null:
				(m as MainVR).vibrer(force, duree)
