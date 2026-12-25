class_name AmbiancePavillon
extends Node
## Chapitre 8 : ce qui s'entend dans le pavillon (v69). Un calme trop propre.
##
## Chaque machine ne s'entend que dans ses lieux : un son ne traverse pas les murs du décor, il faut
## donc le baisser soi-même. Le projecteur ne tourne que pendant une scène, et s'arrête avec elle.
## Trois annonces au haut-parleur, une fois chacune, toujours sous-titrées, jamais par-dessus un
## message ou une projection. Au moment où l'on emporte la chaise, tout se tait.
## Rien de tout cela n'est nécessaire à une énigme.

## [fichier, position, volume (dB), taille, lieux où on l'entend (vide : partout)]
const SOURCES := {
	"ventilation": ["amb_ventilation", Vector3(161.0, 2.8, 14.5), -22.0, 4.0, []],
	"neon": ["amb_neon", Vector3(150.0, 2.8, 14.5), -27.0, 3.0, ["sas_cour", "reception", "bureau"]],
	"papier_atelier": ["amb_papier", Vector3(147.6, 1.0, 24.6), -15.0, 2.5, ["atelier"]],
	"papier_bureau": ["amb_papier", Vector3(173.4, 1.2, 11.4), -20.0, 2.0, ["bureau"]],
	"projecteur": ["amb_projecteur", Vector3(158.0, 1.2, 27.8), -10.0, 2.5, ["observation"]],
}
const VITESSE_FONDU := 1.6
## [lieux dont la première visite la déclenche, fichier, texte]
const ANNONCES := {
	"programme": [["activites", "atelier"], "voix_pavillon_1", "Toute modification du programme doit être programmée."],
	"conformes": [["souvenirs", "observation"], "voix_pavillon_2", "Nous vous remercions d'avoir été spontanément conformes."],
	"passe": [["salon"], "voix_pavillon_3", "La version officielle sera actualisée lorsque le passé sera validé."],
}
## Le temps de regarder la pièce avant que le haut-parleur ne parle.
const DELAI_ANNONCE := 5.0

var pavillon: Pavillon
var dites: Array = []
var _lecteurs: Dictionary = {}
var _gains: Dictionary = {}
var _attendues: Array = []
var _delai := 0.0
var _silence := 0.0
var _zone := ""
var _haut_parleur: AudioStreamPlayer3D


func _init(p: Pavillon) -> void:
	pavillon = p
	name = "Ambiance"


func construire() -> void:
	for id in SOURCES:
		var s: Array = SOURCES[id]
		var l := Sons.ambiance(pavillon, s[0], s[1], -80.0, s[3])
		l.name = "Son_" + id
		l.autoplay = false
		_lecteurs[id] = l
		_gains[id] = 0.0
	_haut_parleur = AudioStreamPlayer3D.new()
	_haut_parleur.name = "HautParleurPavillon"
	_haut_parleur.bus = "Voix"
	_haut_parleur.unit_size = 8.0
	_haut_parleur.max_distance = 30.0
	pavillon.add_child(_haut_parleur)


func _process(delta: float) -> void:
	_haut_parleur.stream_paused = Jeu.en_pause
	if not Jeu.en_pause:
		avancer(delta, Pavillon.nom_zone(pavillon.position_joueur()))


func avancer(delta: float, zone: String) -> void:
	_silence = maxf(0.0, _silence - delta)
	if zone != _zone:
		_zone = zone
		_entrer(zone)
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


## Cette machine doit-elle s'entendre maintenant ?
func audible(id: String) -> bool:
	if pavillon.chapitre_fini or _silence > 0.0:
		return false
	var lieux: Array = SOURCES[id][4]
	return (lieux.is_empty() or lieux.has(_zone)) and (id != "projecteur" or pavillon.enigmes.projection_en_cours())


func _entrer(zone: String) -> void:
	for a in ANNONCES:
		if (ANNONCES[a][0] as Array).has(zone) and not dites.has(a) and not _attendues.has(a):
			_attendues.append(a)
			_delai = maxf(_delai, DELAI_ANNONCE)


## Personne ne parle, rien ne se lit : une annonce peut passer.
func calme() -> bool:
	return not pavillon.chapitre_fini and not Jeu.message_en_cours() and not pavillon.enigmes.projection_en_cours() and not voix_en_cours()


func voix_en_cours() -> bool:
	return _haut_parleur.playing


func annoncer(id: String) -> void:
	if dites.has(id):
		return
	dites.append(id)
	var c: Vector2 = (Pavillon.ZONES.get(_zone, Pavillon.ZONES["reception"]) as Rect2).get_center()
	_haut_parleur.position = Vector3(c.x, 2.75, c.y)
	var flux := Sons.flux(ANNONCES[id][1])
	if flux != null and _haut_parleur.is_inside_tree():
		_haut_parleur.stream = flux
		_haut_parleur.play()
	Jeu.afficher_sous_titre("Haut-parleur : « %s »" % ANNONCES[id][2], flux.get_length() if flux != null else 6.0)
	pavillon.enigmes.enregistrer()


## La contradiction apparaît : les machines et la musique se taisent, l'image reste.
func faire_silence(duree: float) -> void:
	_silence = duree
	Musique.faire_silence(duree)


func arreter() -> void:
	_attendues.clear()
	_haut_parleur.stop()
