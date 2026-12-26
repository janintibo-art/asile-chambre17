extends Node
## Les musiques du jeu (v65). Autoload « Musique ». Compositions : outils/sons/musiques.py.
##
## Principal dit où l'on en est (accueil, chapitre, rapport, defaite, arreter) ; le reste est
## automatique : un morceau par chapitre, joué une fois puis suivi d'un vrai silence ; la menace
## quand un adversaire peut frapper le joueur ; tout baisse sous une voix ou un sous-titre, pour
## qu'aucun indice sonore ne soit couvert. Rien n'est sauvegardé, sauf le réglage vol_musique.
## Muet pendant les tests, les captures et les parcours de mesure (active = false).

const MORCEAUX := {1: "mus_chambre", 2: "mus_aile", 3: "mus_archives", 4: "mus_sous_sol",
	5: "mus_labo", 6: "mus_sortie", 7: "mus_cour", 8: "mus_pavillon", 9: "mus_controle", 10: "mus_perimetre"}
const MENACES := {4: "mus_menace", 5: "mus_menace", 6: "mus_menace", 7: "mus_menace_cour"}

const DB_ACCUEIL := -3.0
const DB_CALME := -4.0
const DB_MENACE := -6.0
const DB_RAPPORT := -4.0
const DB_FRAYEUR := -4.0
const DB_FRAYEUR_DOUCE := -12.0
const DB_DECOUVERTE := -3.0
const DB_DEFAITE := -4.0

## Attente avant le premier morceau d'un chapitre, puis silence entre deux passages (s).
const PREMIERE_ATTENTE := 6.0
const SILENCE_MIN := 35.0
const SILENCE_MAX := 75.0
## Après une rencontre, le calme revient, mais pas la musique : elle se fait attendre.
const SILENCE_APRES_MENACE := 22.0
## Distance à laquelle un adversaire actif fait entrer la musique de menace, et maintien (s) pour
## qu'elle ne s'arrête pas à chaque pas en arrière.
const PORTEE_MENACE := 10.0
const MAINTIEN_MENACE := 5.0
const ENTRE_FRAYEURS := 60.0
const ENTRE_DECOUVERTES := 20.0
## Baisse sous une voix ou un sous-titre, et pendant une pause (dB).
const BAISSE_VOIX := -13.0
const BAISSE_PAUSE := -9.0
const VITESSE_BAISSE := 30.0
const VITESSE_REMONTEE := 7.0

var active := true
## "", "accueil", "chapitre", "menace", "rapport" ou "defaite".
var etat := ""
var chapitre_courant := 0
var baisse := 0.0
## Trois lecteurs : celui qui joue, ceux qui finissent de s'éteindre.
var _pistes: Array[Dictionary] = []
var _court: AudioStreamPlayer
## Volume du moment court, et sa part encore audible (il s'éteint avec le reste, v69).
var _court_db := 0.0
var _court_gain := 1.0
var _court_fondu := 0.0
var _fond := -1
var _charges: Dictionary = {}
var _attente := 0.0
var _voix_encore := 0.0
var _menace_encore := 0.0
var _depuis_frayeur := 1000.0
var _depuis_decouverte := 1000.0
var _decouverte_dans := -1.0
var _faits := 0
var _bus_voix := -1


func _init() -> void:
	for a in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if a == "--test" or a.begins_with("--captures=") or a.begins_with("--parcours"):
			active = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 3:
		var p := AudioStreamPlayer.new()
		p.bus = "Musique"
		add_child(p)
		_pistes.append({"lecteur": p, "gain": 0.0, "cible": 0.0, "vitesse": 1.0, "db": 0.0})
	_court = AudioStreamPlayer.new()
	_court.bus = "Musique"
	add_child(_court)
	_bus_voix = AudioServer.get_bus_index("Voix")
	Jeu.sous_titre.connect(_sur_sous_titre)
	Jeu.drapeaux_changes.connect(_sur_progres)


func _process(delta: float) -> void:
	if active:
		avancer(delta)


# --- Ce que Principal demande --------------------------------------------------------------------

func accueil() -> void:
	if not active or etat == "accueil":
		return
	etat = "accueil"
	_lancer("mus_titre", DB_ACCUEIL, 1.5)


## Le joueur entre (ou revient) dans un chapitre. Les morceaux dont il aura besoin sont chargés
## maintenant, derrière le fondu, pour ne pas faire sauter l'image en pleine rencontre.
func chapitre(n: int) -> void:
	if not active:
		return
	etat = "chapitre"
	chapitre_courant = n
	_eteindre(2.0)
	_taire_court(2.0)
	_charges.clear()
	for nom in [MORCEAUX.get(n, ""), MENACES.get(n, ""), "mus_decouverte"] + (["mus_frayeur", "mus_defaite"] if MENACES.has(n) else []):
		_flux(nom)
	_attente = PREMIERE_ATTENTE
	_menace_encore = 0.0
	_voix_encore = 0.0
	_decouverte_dans = -1.0
	_faits = Carnet.faits().size()


func rapport() -> void:
	if not active or etat == "rapport":
		return
	etat = "rapport"
	_lancer("mus_rapport", DB_RAPPORT, 2.0)


func defaite() -> void:
	if not active:
		return
	etat = "defaite"
	_eteindre(0.5)
	_jouer_court("mus_defaite", DB_DEFAITE)


## La musique se tait (fin de chapitre, changement de décor).
func arreter(duree := 2.0) -> void:
	etat = ""
	_decouverte_dans = -1.0
	_eteindre(duree)
	_taire_court(duree)


## Un vrai silence, voulu par l'histoire : la musique s'éteint et se fait attendre.
func faire_silence(duree: float) -> void:
	if not active or etat != "chapitre":
		return
	_eteindre(0.8)
	_attente = maxf(_attente, duree + SILENCE_APRES_MENACE)


## Nom du morceau de fond qui joue, "" pendant un silence.
func morceau() -> String:
	if _fond < 0 or _pistes[_fond]["cible"] <= 0.0 or not (_pistes[_fond]["lecteur"] as AudioStreamPlayer).playing:
		return ""
	return _pistes[_fond]["nom"]


# --- Le déroulement ------------------------------------------------------------------------------

func avancer(delta: float) -> void:
	_depuis_frayeur += delta
	_depuis_decouverte += delta
	_suivre_voix(delta)
	match etat:
		"accueil":
			_repasser(delta, "mus_titre", DB_ACCUEIL, 5.0, 5.0)
		"rapport":
			_repasser(delta, "mus_rapport", DB_RAPPORT, 20.0, 30.0)
		"chapitre":
			if not Jeu.en_pause and adversaire_proche():
				_entrer_menace()
			elif (Jeu.intro_terminee or Jeu.visite) and not Jeu.en_pause:
				_repasser(delta, MORCEAUX.get(chapitre_courant, ""), DB_CALME, SILENCE_MIN, SILENCE_MAX)
				_annoncer_decouverte(delta)
		"menace":
			if adversaire_proche():
				_menace_encore = MAINTIEN_MENACE
			elif not Jeu.en_pause:
				_menace_encore -= delta
				if _menace_encore <= 0.0:
					etat = "chapitre"
					_eteindre(4.0)
					_attente = SILENCE_APRES_MENACE
	for p in _pistes:
		_regler(p, delta)
	_regler_court(delta)


## Un adversaire qui peut vraiment frapper est-il près du joueur ? Jamais en mode Exploration.
func adversaire_proche() -> bool:
	var niveau = Jeu.niveau
	if not is_instance_valid(niveau) or not CombatManager.attaques_permises():
		return false
	var c = niveau.get("combat")
	if not (c is CombatManager) or c.vaincu or niveau.chapitre_fini:
		return false
	for r in c.rencontres.values():
		if is_instance_valid(r) and r.active() and r.menace() and is_instance_valid(r.corps) and r.corps.is_inside_tree():
			if r.corps.global_position.distance_to(niveau.position_joueur()) <= PORTEE_MENACE:
				return true
	return false


func _entrer_menace() -> void:
	etat = "menace"
	_menace_encore = MAINTIEN_MENACE
	_decouverte_dans = -1.0
	if _depuis_frayeur >= ENTRE_FRAYEURS:
		_depuis_frayeur = 0.0
		_jouer_court("mus_frayeur", DB_FRAYEUR_DOUCE if Jeu.reglages.get("malaise_doux", false) else DB_FRAYEUR)
	_lancer(MENACES.get(chapitre_courant, "mus_menace"), DB_MENACE, 1.2, true)


## Joue le morceau ; à sa fin, attend un silence tiré au hasard puis le reprend.
func _repasser(delta: float, nom: String, db: float, silence_min: float, silence_max: float) -> void:
	if morceau() != "":
		return
	if _fond >= 0:
		# Le morceau vient de finir tout seul.
		_fond = -1
		_attente = maxf(_attente, randf_range(silence_min, silence_max))
	_attente -= delta
	if _attente <= 0.0 and nom != "":
		_lancer(nom, db, 0.5)


func _sur_progres() -> void:
	if not active or not etat in ["chapitre", "menace"]:
		return
	var n := Carnet.faits().size()
	if n > _faits and etat == "chapitre" and _depuis_decouverte >= ENTRE_DECOUVERTES:
		# Un peu après, pour laisser passer le bruit du mécanisme.
		_decouverte_dans = 1.8
	_faits = n


func _annoncer_decouverte(delta: float) -> void:
	if _decouverte_dans < 0.0:
		return
	_decouverte_dans -= delta
	# Jamais par-dessus une voix : on attend qu'elle finisse.
	if _decouverte_dans <= 0.0 and _voix_encore <= 0.0:
		_decouverte_dans = -1.0
		_depuis_decouverte = 0.0
		_jouer_court("mus_decouverte", DB_DECOUVERTE)
	elif _decouverte_dans < 0.0:
		_decouverte_dans = 0.0


# --- Laisser passer les voix ---------------------------------------------------------------------

func _sur_sous_titre(_texte: String, duree: float) -> void:
	_voix_encore = maxf(_voix_encore, duree)


func _suivre_voix(delta: float) -> void:
	_voix_encore = maxf(0.0, _voix_encore - delta)
	if _bus_voix >= 0 and maxf(AudioServer.get_bus_peak_volume_left_db(_bus_voix, 0), AudioServer.get_bus_peak_volume_right_db(_bus_voix, 0)) > -45.0:
		_voix_encore = maxf(_voix_encore, 0.6)
	var but := 0.0
	if Jeu.en_pause and etat in ["chapitre", "menace"]:
		but = BAISSE_PAUSE
	if _voix_encore > 0.0:
		but = BAISSE_VOIX
	baisse = move_toward(baisse, but, (VITESSE_BAISSE if but < baisse else VITESSE_REMONTEE) * delta)


# --- Les lecteurs --------------------------------------------------------------------------------

func _flux(nom: String, boucle := false) -> AudioStream:
	if nom == "":
		return null
	if not _charges.has(nom):
		var chemin := "res://audio/%s.ogg" % nom
		if not ResourceLoader.exists(chemin):
			return null
		_charges[nom] = load(chemin)
	if boucle and _charges[nom] is AudioStreamOggVorbis:
		(_charges[nom] as AudioStreamOggVorbis).loop = true
	return _charges[nom]


func _lancer(nom: String, db: float, fondu: float, boucle := false) -> void:
	var flux := _flux(nom, boucle)
	_eteindre(maxf(fondu, 1.0))
	if flux == null:
		return
	# Un lecteur libre, sinon celui qui s'entend le moins.
	var choix := 0
	for i in _pistes.size():
		if _pistes[i]["gain"] < _pistes[choix]["gain"]:
			choix = i
	var p: Dictionary = _pistes[choix]
	p.merge({"nom": nom, "gain": 0.0, "cible": 1.0, "vitesse": 1.0 / maxf(fondu, 0.05), "db": db}, true)
	var lecteur: AudioStreamPlayer = p["lecteur"]
	lecteur.stream = flux
	lecteur.volume_db = -80.0
	lecteur.play()
	_fond = choix


func _eteindre(duree: float) -> void:
	for p in _pistes:
		p["cible"] = 0.0
		p["vitesse"] = 1.0 / maxf(duree, 0.05)
	_fond = -1


func _regler(p: Dictionary, delta: float) -> void:
	var lecteur: AudioStreamPlayer = p["lecteur"]
	p["gain"] = move_toward(p["gain"], p["cible"], p["vitesse"] * delta)
	if p["gain"] <= 0.0 and p["cible"] <= 0.0:
		if lecteur.stream != null:
			lecteur.stop()
			lecteur.stream = null
		return
	lecteur.volume_db = linear_to_db(maxf(p["gain"], 0.0001)) + p["db"] + baisse


func _jouer_court(nom: String, db: float) -> void:
	var flux := _flux(nom)
	if flux == null:
		return
	_court.stream = flux
	_court_db = db
	_court_gain = 1.0
	_court_fondu = 0.0
	_court.volume_db = db + baisse
	_court.play()


func _taire_court(duree: float) -> void:
	_court_fondu = 1.0 / maxf(duree, 0.05)


## Le moment court baisse sous une voix comme les autres, même s'il avait déjà commencé (B07).
func _regler_court(delta: float) -> void:
	if _court.stream == null:
		return
	_court_gain = move_toward(_court_gain, 0.0, _court_fondu * delta)
	if _court_gain <= 0.0:
		_court.stop()
		_court.stream = null
		return
	_court.volume_db = _court_db + baisse + linear_to_db(_court_gain)
