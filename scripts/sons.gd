extends Node
## Bus audio, ambiances en boucle et sons ponctuels spatialisés.

const BUS := ["Voix", "Ambiance", "Effets", "Couloir"]
## Le couloir s'entend étouffé tant que la porte de la chambre est fermée (filtre passe-bas).
const COUPURE_FERMEE := 650.0
const COUPURE_OUVERTE := 18000.0
var _cache: Dictionary = {}
var _variantes: Dictionary = {}
var _filtre_couloir: AudioEffectLowPassFilter
var _tween_couloir: Tween
var _pool: Array[AudioStreamPlayer3D] = []
var _pool2d: Array[AudioStreamPlayer] = []
var _etouffe: Array = []
var _tween_etourdi: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for nom in BUS:
		if AudioServer.get_bus_index(nom) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, nom)
			AudioServer.set_bus_send(i, "Master")
	var voix := AudioServer.get_bus_index("Voix")
	var filtre := AudioEffectBandPassFilter.new()
	filtre.cutoff_hz = 1600
	AudioServer.add_bus_effect(voix, filtre)
	var amb := AudioServer.get_bus_index("Ambiance")
	var rev := AudioEffectReverb.new()
	rev.room_size = 0.35
	rev.damping = 0.6
	rev.wet = 0.12
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Effets"), rev)
	var couloir := AudioServer.get_bus_index("Couloir")
	AudioServer.set_bus_send(couloir, "Ambiance")
	_filtre_couloir = AudioEffectLowPassFilter.new()
	_filtre_couloir.cutoff_hz = COUPURE_FERMEE
	AudioServer.add_bus_effect(couloir, _filtre_couloir)
	for i in 12:
		var p := AudioStreamPlayer3D.new()
		p.bus = "Effets"
		p.unit_size = 3.0
		p.max_distance = 20.0
		add_child(p)
		_pool.append(p)
	for i in 4:
		var p2 := AudioStreamPlayer.new()
		p2.bus = "Effets"
		add_child(p2)
		_pool2d.append(p2)
	Jeu.reglages_changes.connect(appliquer_volumes)
	appliquer_volumes()
	if amb == -1:
		push_warning("bus ambiance absent")


func appliquer_volumes() -> void:
	var r := Jeu.reglages
	AudioServer.set_bus_volume_db(0, linear_to_db(max(0.0001, r["vol_general"])))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Voix"), linear_to_db(max(0.0001, r["vol_voix"])))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Ambiance"), linear_to_db(max(0.0001, r["vol_ambiance"])))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Effets"), linear_to_db(max(0.0001, r["vol_effets"])))


func flux(nom: String, boucle := false) -> AudioStream:
	var cle := nom + ("_b" if boucle else "")
	if _cache.has(cle):
		return _cache[cle]
	var chemin := "res://audio/%s.ogg" % nom
	if not ResourceLoader.exists(chemin):
		return null
	var s: AudioStream = load(chemin)
	if boucle and s is AudioStreamOggVorbis:
		s = s.duplicate()
		(s as AudioStreamOggVorbis).loop = true
	_cache[cle] = s
	return s


## Les variantes d'un son (sfx_pas, sfx_pas_2, sfx_pas_3...) : jouer() en tire une au hasard.
func variantes(nom: String) -> Array:
	if not _variantes.has(nom):
		var liste := [nom]
		var k := 2
		while ResourceLoader.exists("res://audio/%s_%d.ogg" % [nom, k]):
			liste.append("%s_%d" % [nom, k])
			k += 1
		_variantes[nom] = liste
	return _variantes[nom]


## Son ponctuel à une position du monde.
func jouer(nom: String, position: Vector3, volume_db := 0.0, hauteur := 1.0, bus := "Effets") -> void:
	var liste := variantes(nom)
	var s := flux(liste[randi() % liste.size()])
	if s == null:
		return
	var p: AudioStreamPlayer3D = null
	for c in _pool:
		if not c.playing:
			p = c
			break
	if p == null:
		p = _pool[0]
	p.stream = s
	p.bus = bus
	p.global_position = position
	p.volume_db = volume_db
	p.pitch_scale = hauteur * randf_range(0.96, 1.04)
	p.play()


## Coupe tous les sons ponctuels et vide le cache (fin des tests : rien ne reste en mémoire).
func arreter_tout() -> void:
	for c in _pool:
		c.stop()
		c.stream = null
	for c in _pool2d:
		c.stop()
		c.stream = null
	_cache.clear()


## Son non spatialisé (interface, ou ce qui se passe dans la tête du joueur).
func jouer_ui(nom: String, volume_db := -6.0, bus := "Effets") -> void:
	var s := flux(nom)
	if s == null:
		return
	for c in _pool2d:
		if not c.playing:
			c.stream = s
			c.volume_db = volume_db
			c.bus = bus
			c.play()
			return


## Sonné (v14) : la pièce et les bruits s'entendent étouffés, puis reviennent peu à peu.
func etourdir(duree: float) -> void:
	if _etouffe.is_empty():
		for nom in ["Ambiance", "Effets"]:
			var f := AudioEffectLowPassFilter.new()
			f.cutoff_hz = COUPURE_OUVERTE
			AudioServer.add_bus_effect(AudioServer.get_bus_index(nom), f)
			_etouffe.append(f)
	if _tween_etourdi != null and _tween_etourdi.is_valid():
		_tween_etourdi.kill()
	_regler_etouffe(2.6)
	_tween_etourdi = create_tween()
	_tween_etourdi.tween_interval(duree * 0.3)
	_tween_etourdi.tween_method(_regler_etouffe, 2.6, log(COUPURE_OUVERTE) / log(10.0), duree * 0.7).set_trans(Tween.TRANS_SINE)


func _regler_etouffe(log_hz: float) -> void:
	for f in _etouffe:
		(f as AudioEffectLowPassFilter).cutoff_hz = pow(10.0, log_hz)


func etourdi() -> bool:
	return not _etouffe.is_empty() and (_etouffe[0] as AudioEffectLowPassFilter).cutoff_hz < 2000.0


## Crée une ambiance en boucle attachée à un nœud.
func ambiance(parent: Node3D, nom: String, position: Vector3, volume_db := 0.0, taille := 4.0, bus := "Ambiance") -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = flux(nom, true)
	p.bus = bus
	p.volume_db = volume_db
	p.unit_size = taille
	p.max_distance = 30.0
	p.autoplay = true
	parent.add_child(p)
	p.position = position
	return p


## Porte fermée : le couloir est étouffé ; porte ouverte : il s'entend clairement.
func etouffer_couloir(etouffe: bool, duree := 0.0) -> void:
	if _tween_couloir != null and _tween_couloir.is_valid():
		_tween_couloir.kill()
	var cible := COUPURE_FERMEE if etouffe else COUPURE_OUVERTE
	if duree <= 0.0:
		_filtre_couloir.cutoff_hz = cible
		return
	_tween_couloir = create_tween()
	_tween_couloir.tween_method(func(v: float): _filtre_couloir.cutoff_hz = pow(10.0, v),
		log(_filtre_couloir.cutoff_hz) / log(10.0), log(cible) / log(10.0), duree)


func couloir_etouffe() -> bool:
	return _filtre_couloir.cutoff_hz < 2000.0
