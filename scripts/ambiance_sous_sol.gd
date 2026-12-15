class_name AmbianceSousSol
extends Node3D
## Ambiance sonore du sous-sol, par zone (v36). Quelques boucles posées dans leur salle
## (ventilation du couloir, robinet et pompes, néon et ronflement du confinement) et un seul
## lecteur, réutilisé, pour les coups de tuyau espacés. Les boucles trop loin du joueur sont
## mises en sourdine (plus rien à décoder) ; les pompes ne tournent qu'avec le courant.
## Rien ici ne touche aux énigmes ni aux rencontres.

## Au plus ce nombre de boucles en même temps dans le niveau (budget du Quest).
const MAX_SOURCES := 6
## [nom, position, volume (dB), taille, drapeau qui la met en marche ("" : toujours)]
const BOUCLES := [
	["amb_ventilation", Vector3(10.0, 2.8, 6.0), -14.0, 6.0, ""],
	["amb_robinet", Vector3(13.0, 0.5, 11.0), -20.0, 3.0, ""],
	["amb_neon", Vector3(19.0, 2.8, 6.0), -18.0, 5.0, ""],
	["amb_pompes", Vector3(12.2, 0.8, 11.6), -17.0, 4.0, "s4_courant"],
	["amb_confinement", Vector3(19.0, 1.6, 2.0), -19.0, 5.0, ""],
]
## Tuyaux au plafond où l'on entend parfois un coup (jamais deux à la fois).
const TUYAUX := [Vector3(7.0, 2.7, 6.0), Vector3(12.5, 2.7, 1.5), Vector3(13.0, 2.7, 10.5),
	Vector3(18.5, 2.7, 6.0), Vector3(6.5, 2.7, 10.5)]
## Écart entre deux coups de tuyau (secondes, tiré au hasard dans cette plage).
const ECART_TUYAUX := Vector2(9.0, 20.0)
## Au-delà, une boucle est mise en sourdine.
const DISTANCE_COUPURE := 16.0
const PERIODE_CONTROLE := 0.25

var boucles := {}
var tuyau: AudioStreamPlayer3D
## Coups de tuyau joués depuis l'arrivée (pour les tests).
var cliquetis := 0
var actif := true
## Position du joueur au sol (le niveau la donne) ; sans elle, rien n'est coupé.
var fn_joueur: Callable
var _t := 0.0
var _prochain := 0.0
var _controle := 0.0
var _hasard := RandomNumberGenerator.new()


func _ready() -> void:
	name = "Ambiance"
	_hasard.seed = 41
	for b in BOUCLES:
		if boucles.size() >= MAX_SOURCES:
			break
		var p := Sons.ambiance(self, b[0], b[1], b[2], b[3], "Ambiance")
		p.max_distance = DISTANCE_COUPURE + 2.0
		p.name = "Boucle_" + str(b[0])
		if b[4] != "" and not Jeu.a(b[4]):
			p.autoplay = false
			p.stop()
		boucles[b[0]] = p
	tuyau = AudioStreamPlayer3D.new()
	tuyau.name = "Tuyau"
	tuyau.bus = "Ambiance"
	tuyau.unit_size = 5.0
	tuyau.max_distance = DISTANCE_COUPURE
	add_child(tuyau)
	_prochain = _hasard.randf_range(ECART_TUYAUX.x * 0.5, ECART_TUYAUX.y * 0.5)
	Jeu.drapeaux_changes.connect(_sur_drapeaux)


func _exit_tree() -> void:
	if Jeu.drapeaux_changes.is_connected(_sur_drapeaux):
		Jeu.drapeaux_changes.disconnect(_sur_drapeaux)


## Un drapeau vient d'être posé : la boucle qu'il commande démarre (une seule fois).
func _sur_drapeaux() -> void:
	if not actif:
		return
	for b in BOUCLES:
		var p: AudioStreamPlayer3D = boucles.get(b[0])
		if p != null and b[4] != "" and Jeu.a(b[4]) and not p.playing and not p.stream_paused:
			p.play()


func _process(delta: float) -> void:
	if not actif:
		return
	_t += delta
	_controle += delta
	if _controle >= PERIODE_CONTROLE:
		_controle = 0.0
		_couper_lointaines()
	# Menu ouvert : le monde attend, aucun coup de tuyau n'est programmé pendant ce temps.
	if Jeu.en_pause:
		_prochain += delta
		return
	if _t >= _prochain:
		_prochain = _t + _hasard.randf_range(ECART_TUYAUX.x, ECART_TUYAUX.y)
		cogner()


## Un coup de tuyau, au tuyau le plus proche du joueur parmi deux tirés au hasard.
func cogner() -> void:
	var s := Sons.variantes("sfx_cliquetis_tuyau")
	var flux := Sons.flux(s[_hasard.randi() % s.size()])
	if flux == null:
		return
	var j := _joueur()
	var a: Vector3 = TUYAUX[_hasard.randi() % TUYAUX.size()]
	var b: Vector3 = TUYAUX[_hasard.randi() % TUYAUX.size()]
	tuyau.position = a if j == Vector3.INF or a.distance_to(j) <= b.distance_to(j) else b
	tuyau.stream = flux
	tuyau.volume_db = -16.0
	tuyau.pitch_scale = _hasard.randf_range(0.92, 1.06)
	tuyau.play()
	cliquetis += 1


func _joueur() -> Vector3:
	return fn_joueur.call() if fn_joueur.is_valid() else Vector3.INF


func _couper_lointaines() -> void:
	var j := _joueur()
	if j == Vector3.INF:
		return
	for nom in boucles:
		var p: AudioStreamPlayer3D = boucles[nom]
		var loin := Vector2(p.position.x, p.position.z).distance_to(Vector2(j.x, j.z)) > DISTANCE_COUPURE
		if p.stream_paused != loin:
			p.stream_paused = loin


## Boucles qui se font entendre en ce moment.
func boucles_actives() -> Array:
	var r := []
	for nom in boucles:
		var p: AudioStreamPlayer3D = boucles[nom]
		if p.playing and not p.stream_paused:
			r.append(nom)
	return r


## Fin du chapitre ou départ du niveau : tout se tait.
func arreter() -> void:
	actif = false
	set_process(false)
	for nom in boucles:
		(boucles[nom] as AudioStreamPlayer3D).stop()
	tuyau.stop()
