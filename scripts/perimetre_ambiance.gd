class_name AmbiancePerimetre
extends Node
## Chapitre 10 : ce qui s'entend dehors (v79). L'aube suit le joueur, chaque lieu a son bruit à lui, et
## le haut-parleur de l'asile parle encore trois fois, de plus en plus loin.
##
## Même principe qu'au centre de contrôle : un son ne traverse pas les murs du décor, on le baisse
## soi-même. Les annonces sont sous-titrées, ne passent jamais par-dessus un message, et rien de tout
## cela n'est nécessaire à une énigme.

const TOUS := ["quai", "carrefour", "bois", "etang", "voie", "halte", "verger", "belvedere", "barriere", "route"]
## [fichier, position, volume (dB), taille, lieux où on l'entend]
const SOURCES := {
	"aube": ["amb_aube", Vector3(0, 5, 0), -16.0, 6.0, TOUS],
	"ventilation": ["amb_ventilation", Vector3(235.5, 2.6, 14.5), -20.0, 3.0, ["sas", "quai"]],
	"lampadaire": ["amb_neon", Vector3(246.4, 3.8, 20.0), -26.0, 2.0, ["quai"]],
	"feuilles": ["amb_feuilles", Vector3(258.0, 5.0, -3.0), -14.0, 6.0, ["bois", "carrefour", "etang"]],
	"etang": ["amb_etang", Vector3(274.5, 0.0, -2.0), -14.0, 4.0, ["etang", "bois", "verger"]],
	"rails": ["amb_rails", Vector3(256.0, 3.0, 31.0), -20.0, 4.0, ["voie", "halte", "carrefour"]],
	"horloge": ["amb_horloge", Vector3(282.0, 2.4, 29.4), -12.0, 2.0, ["halte"]],
	"ruches": ["amb_ruches", Vector3(269.4, 0.8, 9.3), -20.0, 2.0, ["verger"]],
	"vallee": ["amb_vallee", Vector3(296.0, 3.0, 20.5), -17.0, 6.0, ["belvedere", "barriere"]],
	"projecteur": ["amb_neon", Vector3(303.0, 4.8, 20.2), -20.0, 2.5, ["barriere"]],
	"grillons": ["amb_grillons", Vector3(322.0, 0.5, 18.5), -19.0, 4.0, ["route", "barriere"]],
}
const VITESSE_FONDU := 0.6
## [lieu dont la première visite la déclenche, fichier, texte, volume (dB) : l'asile s'éloigne]
const ANNONCES := {
	"dehors": ["carrefour", "voix_perimetre_1", "Le personnel est informé que le dehors est fermé. Merci de rentrer.", 0.0],
	"loin": ["verger", "voix_perimetre_2", "Si vous entendez cette annonce, vous n'êtes pas encore assez loin.", -3.0],
	"quitter": ["barriere", "voix_perimetre_3", "Vous quittez l'établissement. L'établissement ne vous quitte pas.", -6.0],
}
## L'interphone de la guérite (bêtise de perimetre_extras.gd), autant de fois qu'on veut.
const INTERPHONE := ["voix_perimetre_4", "Qui est là ? Non. Il n'y a personne, dehors."]
## D'où vient la voix, par rapport au joueur : de l'ouest, là où est l'asile.
const VERS_ASILE := Vector3(-10.0, 4.0, 0.0)
const DELAI_ANNONCE := 5.0

var lieu: Perimetre
var dites: Array = []
var _lecteurs: Dictionary = {}
var _gains: Dictionary = {}
var _attendues: Array = []
var _delai := 0.0
var _silence := 0.0
var _zone := ""
var _haut_parleur: AudioStreamPlayer3D


func _init(p: Perimetre) -> void:
	lieu = p
	name = "Ambiance"


func construire() -> void:
	for id in SOURCES:
		var s: Array = SOURCES[id]
		var l := Sons.ambiance(lieu, s[0], s[1], -80.0, s[3])
		l.name = "Son_" + id
		l.autoplay = false
		_lecteurs[id] = l
		_gains[id] = 0.0
	_haut_parleur = AudioStreamPlayer3D.new()
	_haut_parleur.name = "HautParleurPerimetre"
	_haut_parleur.bus = "Voix"
	_haut_parleur.unit_size = 8.0
	_haut_parleur.max_distance = 40.0
	lieu.add_child(_haut_parleur)


func _process(delta: float) -> void:
	_haut_parleur.stream_paused = Jeu.en_pause
	if not Jeu.en_pause:
		avancer(delta, Perimetre.nom_zone(lieu.position_joueur()))


func avancer(delta: float, zone: String) -> void:
	_silence = maxf(0.0, _silence - delta)
	if zone != "" and zone != _zone:
		_zone = zone
		for a in ANNONCES:
			if ANNONCES[a][0] == zone and not dites.has(a) and not _attendues.has(a):
				_attendues.append(a)
				_delai = maxf(_delai, DELAI_ANNONCE)
	# Le ciel n'est pas quelque part : il suit le joueur.
	(_lecteurs["aube"] as Node3D).position = lieu.position_joueur() + SOURCES["aube"][1]
	for id in SOURCES:
		_gains[id] = move_toward(_gains[id], 1.0 if audible(id) else 0.0, VITESSE_FONDU * delta)
		var l: AudioStreamPlayer3D = _lecteurs[id]
		if _gains[id] <= 0.0:
			if l.playing:
				l.stop()
			continue
		l.volume_db = float(SOURCES[id][2]) + linear_to_db(_gains[id])
		if not l.playing and l.is_inside_tree():
			l.play()
	if _attendues.is_empty():
		return
	_delai -= delta
	if _delai <= 0.0 and calme():
		annoncer(_attendues.pop_front())
		_delai = DELAI_ANNONCE


func audible(id: String) -> bool:
	if lieu.chapitre_fini or _silence > 0.0 or (id == "projecteur" and lieu.faits.has("E80")):
		return false
	return (SOURCES[id][4] as Array).has(_zone)


## Personne ne parle, rien ne se lit : une annonce peut passer.
func calme() -> bool:
	return not lieu.chapitre_fini and not Jeu.message_en_cours() and not voix_en_cours()


func voix_en_cours() -> bool:
	return _haut_parleur.playing


func annoncer(id: String) -> void:
	if dites.has(id):
		return
	dites.append(id)
	parler(ANNONCES[id][1], ANNONCES[id][2], lieu.position_joueur() + VERS_ASILE, "Haut-parleur, au loin", ANNONCES[id][3])
	lieu.enigmes.enregistrer()


func parler(fichier: String, texte: String, pos: Vector3, qui: String, volume := 0.0) -> void:
	_haut_parleur.position = pos
	_haut_parleur.volume_db = volume
	var flux := Sons.flux(fichier)
	if flux != null and _haut_parleur.is_inside_tree():
		_haut_parleur.stream = flux
		_haut_parleur.play()
	Jeu.afficher_sous_titre("%s : « %s »" % [qui, texte], flux.get_length() if flux != null else 6.0)


func faire_silence(duree: float) -> void:
	_silence = duree
	Musique.faire_silence(duree)


func arreter() -> void:
	_attendues.clear()
	_haut_parleur.stop()
