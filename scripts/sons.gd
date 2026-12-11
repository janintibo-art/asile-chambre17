extends Node
## Bus audio, ambiances en boucle et sons ponctuels spatialisés.

const BUS := ["Voix", "Ambiance", "Effets"]
var _cache: Dictionary = {}
var _pool: Array[AudioStreamPlayer3D] = []
var _pool2d: Array[AudioStreamPlayer] = []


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


## Son ponctuel à une position du monde.
func jouer(nom: String, position: Vector3, volume_db := 0.0, hauteur := 1.0) -> void:
	var s := flux(nom)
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
	p.global_position = position
	p.volume_db = volume_db
	p.pitch_scale = hauteur * randf_range(0.96, 1.04)
	p.play()


## Son non spatialisé (interface).
func jouer_ui(nom: String, volume_db := -6.0) -> void:
	var s := flux(nom)
	if s == null:
		return
	for c in _pool2d:
		if not c.playing:
			c.stream = s
			c.volume_db = volume_db
			c.play()
			return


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
