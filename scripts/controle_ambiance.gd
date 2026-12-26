class_name AmbianceControle
extends Node
## Chapitre 9 : ce qui s'entend dans le centre de contrôle (v75). Chaque salle a sa machine.
##
## Même principe qu'au pavillon : un son ne traverse pas les murs du décor, il faut donc le baisser
## soi-même. Trois annonces au haut-parleur, une fois chacune, toujours sous-titrées, jamais
## par-dessus un message. Rien de tout cela n'est nécessaire à une énigme.

## [fichier, position, volume (dB), taille, lieux où on l'entend (vide : partout)]
const SOURCES := {
	"ventilation": ["amb_ventilation", Vector3(204.0, 2.8, 8.0), -22.0, 4.0, []],
	"relais": ["amb_relais", Vector3(186.5, 1.2, -0.2), -17.0, 2.5, ["relais"]],
	"bandes": ["amb_bande", Vector3(197.4, 1.0, 3.2), -26.0, 2.0, ["cabines"]],
	"cafe": ["amb_neon", Vector3(192.8, 1.4, 18.4), -24.0, 2.0, ["repos"]],
	"dalles": ["amb_neon", Vector3(210.0, 3.3, 4.0), -23.0, 3.0, ["incidents"]],
	"lecteur": ["amb_bande", Vector3(221.0, 0.9, 18.6), -31.0, 2.0, ["decision"]],
	"antenne": ["amb_onde", Vector3(226.0, 1.3, 19.0), -21.0, 3.0, ["liaison"]],
}
const VITESSE_FONDU := 1.6
## [lieux dont la première visite la déclenche, fichier, texte]
const ANNONCES := {
	"ecoute": [["relais"], "voix_controle_1", "Le personnel est prié de ne pas écouter ce qu'il entend."],
	"incident": [["incidents"], "voix_controle_2", "Aucun incident n'est à signaler. Merci de ne pas le signaler."],
	"bruit": [["liaison"], "voix_controle_3", "Ceci est un enregistrement. Toute réponse sera classée comme un bruit."],
}
## La réponse du micro de l'émetteur (gag de controle_extras.gd), autant de fois qu'on veut.
const ANTENNE := ["voix_controle_4", "Ici l'antenne. Personne ne parle. Merci de continuer."]
## Le temps de regarder la pièce avant que le haut-parleur ne parle.
const DELAI_ANNONCE := 5.0

var centre: CentreControle
var dites: Array = []
var _lecteurs: Dictionary = {}
var _gains: Dictionary = {}
var _attendues: Array = []
var _delai := 0.0
var _silence := 0.0
var _zone := ""
var _haut_parleur: AudioStreamPlayer3D


func _init(c: CentreControle) -> void:
	centre = c
	name = "Ambiance"


func construire() -> void:
	for id in SOURCES:
		var s: Array = SOURCES[id]
		var l := Sons.ambiance(centre, s[0], s[1], -80.0, s[3])
		l.name = "Son_" + id
		l.autoplay = false
		_lecteurs[id] = l
		_gains[id] = 0.0
	_haut_parleur = AudioStreamPlayer3D.new()
	_haut_parleur.name = "HautParleurControle"
	_haut_parleur.bus = "Voix"
	_haut_parleur.unit_size = 8.0
	_haut_parleur.max_distance = 30.0
	centre.add_child(_haut_parleur)


func _process(delta: float) -> void:
	_haut_parleur.stream_paused = Jeu.en_pause
	if not Jeu.en_pause:
		avancer(delta, CentreControle.nom_zone(centre.position_joueur()))


func avancer(delta: float, zone: String) -> void:
	_silence = maxf(0.0, _silence - delta)
	if zone != _zone:
		_zone = zone
		for a in ANNONCES:
			if (ANNONCES[a][0] as Array).has(zone) and not dites.has(a) and not _attendues.has(a):
				_attendues.append(a)
				_delai = maxf(_delai, DELAI_ANNONCE)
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
	var lieux: Array = SOURCES[id][4]
	return not centre.chapitre_fini and _silence <= 0.0 and (lieux.is_empty() or lieux.has(_zone))


## Personne ne parle, rien ne se lit : une annonce peut passer.
func calme() -> bool:
	return not centre.chapitre_fini and not Jeu.message_en_cours() and not voix_en_cours()


func voix_en_cours() -> bool:
	return _haut_parleur.playing


func annoncer(id: String) -> void:
	if dites.has(id):
		return
	dites.append(id)
	var c: Vector2 = (CentreControle.ZONES[ANNONCES[id][0][0]] as Rect2).get_center()
	if CentreControle.ZONES.has(_zone):
		c = (CentreControle.ZONES[_zone] as Rect2).get_center()
	parler(ANNONCES[id][1], ANNONCES[id][2], Vector3(c.x, 2.6, c.y))
	centre.enigmes.enregistrer()


func parler(fichier: String, texte: String, pos: Vector3) -> void:
	_haut_parleur.position = pos
	var flux := Sons.flux(fichier)
	if flux != null and _haut_parleur.is_inside_tree():
		_haut_parleur.stream = flux
		_haut_parleur.play()
	Jeu.afficher_sous_titre("Haut-parleur : « %s »" % texte, flux.get_length() if flux != null else 6.0)


func faire_silence(duree: float) -> void:
	_silence = duree
	Musique.faire_silence(duree)


func arreter() -> void:
	_attendues.clear()
	_haut_parleur.stop()
