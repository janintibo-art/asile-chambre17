extends Node
## Mesures de performance pour le développement (aucune collecte en ligne, aucun identifiant).
## Activées par le réglage « Mesures de performance » ou l'argument --mesures.
## Une ligne par seconde dans un fichier CSV (séparateur ;) :
##   PC  : dossier « mesures » des données du jeu (%APPDATA%\Godot\app_userdata\Asile - Chambre 17\mesures)
##   Quest : /sdcard/Android/data/com.asile.chambre17/files/mesures (sinon dans les données internes)

const ENTETE := "heure;temps_s;profil;zone;etape;menu;images;fps;image_p50_ms;image_p95_ms;image_max_ms;cpu_jeu_ms;cpu_physique_ms;cpu_rendu_ms;gpu_ms;appels_dessin;primitives;objets_affiches;memoire_mo;video_mo;xr_hz;resolution_oeil;adaptateur"

var actif := false
var force := false
var dossier := ""
var chemin := ""
var _fichier: FileAccess = null
var _debut := 0.0
var _cumul := 0.0
var _durees: Array = []
var _gpu: Array = []
var _cpu_rendu: Array = []
var _dernier := {}
var _mesure_viewport := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_args() + OS.get_cmdline_user_args()
	if "--test" in args:
		return
	force = "--mesures" in args
	Jeu.reglages_changes.connect(_appliquer)
	_appliquer()


func _appliquer() -> void:
	var voulu: bool = force or bool(Jeu.reglages.get("mesures", false))
	if voulu and not actif:
		_demarrer()
	elif not voulu and actif:
		_arreter()


func _demarrer() -> void:
	dossier = _dossier_mesures()
	var horodatage := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	chemin = dossier.path_join("mesures_%s.csv" % horodatage)
	_fichier = FileAccess.open(chemin, FileAccess.WRITE)
	if _fichier == null:
		push_warning("Mesures : impossible d'écrire %s" % chemin)
		return
	_fichier.store_line(ENTETE)
	_fichier.flush()
	actif = true
	_debut = Time.get_ticks_msec() / 1000.0
	_cumul = 0.0
	_durees.clear()
	_gpu.clear()
	_cpu_rendu.clear()
	_mesure_viewport = false


func _arreter() -> void:
	actif = false
	if _fichier != null:
		_fichier.close()
		_fichier = null


func _dossier_mesures() -> String:
	if OS.has_feature("android"):
		var externe := "/storage/emulated/0/Android/data/com.asile.chambre17/files/mesures"
		if DirAccess.make_dir_recursive_absolute(externe) == OK or DirAccess.dir_exists_absolute(externe):
			var essai := FileAccess.open(externe.path_join(".essai"), FileAccess.WRITE)
			if essai != null:
				essai.close()
				DirAccess.remove_absolute(externe.path_join(".essai"))
				return externe
	var interne := OS.get_user_data_dir().path_join("mesures")
	DirAccess.make_dir_recursive_absolute(interne)
	return interne


func _process(delta: float) -> void:
	if not actif:
		return
	var vp := get_viewport()
	if not _mesure_viewport:
		RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
		_mesure_viewport = true
	_durees.append(delta * 1000.0)
	_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid()))
	_cpu_rendu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp.get_viewport_rid()))
	_cumul += delta
	if _cumul >= 1.0:
		_cumul = 0.0
		_ecrire_ligne()


static func percentile(valeurs: Array, p: float) -> float:
	if valeurs.is_empty():
		return 0.0
	var tri := valeurs.duplicate()
	tri.sort()
	var i := int(clamp(round(p * (tri.size() - 1)), 0, tri.size() - 1))
	return float(tri[i])


static func _n(v: float, decimales := 2) -> String:
	return (("%." + str(decimales) + "f") % v).replace(".", ",")


func _profil() -> String:
	if OS.has_feature("android"):
		return "Quest"
	if Jeu.en_vr:
		return "PC VR"
	return "PC écran"


func _zone() -> String:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return ""
	return "couloir" if cam.global_position.z > 4.85 else "chambre"


func _ecrire_ligne() -> void:
	var images := _durees.size()
	var hz := 0.0
	var res := ""
	var xr := XRServer.find_interface("OpenXR")
	if Jeu.en_vr and xr != null and xr.is_initialized():
		hz = float(xr.get("display_refresh_rate"))
		var taille: Vector2 = xr.get_render_target_size()
		res = "%dx%d" % [int(taille.x), int(taille.y)]
	_dernier = {
		"fps": images,
		"p50": percentile(_durees, 0.5),
		"p95": percentile(_durees, 0.95),
		"gpu": percentile(_gpu, 0.5),
		"appels": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
	}
	var champs := [
		Time.get_time_string_from_system(),
		_n(Time.get_ticks_msec() / 1000.0 - _debut, 1),
		_profil(),
		_zone(),
		Jeu.etape_courante(),
		"oui" if Jeu.en_pause else "non",
		str(images),
		_n(Performance.get_monitor(Performance.TIME_FPS), 1),
		_n(_dernier["p50"]),
		_n(_dernier["p95"]),
		_n(percentile(_durees, 1.0)),
		_n(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0),
		_n(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0),
		_n(percentile(_cpu_rendu, 0.5)),
		_n(_dernier["gpu"]),
		str(int(_dernier["appels"])),
		str(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))),
		str(int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))),
		_n(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 1),
		_n(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 1),
		_n(hz, 1),
		res,
		RenderingServer.get_video_adapter_name().replace(";", ","),
	]
	_fichier.store_line(";".join(champs))
	_fichier.flush()
	_durees.clear()
	_gpu.clear()
	_cpu_rendu.clear()


## Une ligne lisible pour les menus.
func resume() -> String:
	if not actif:
		return "Mesures arrêtées."
	if _dernier.is_empty():
		return "Mesures en cours. Fichier : " + chemin
	return "%d images/s, image %s ms (p95 %s ms), GPU %s ms, %d appels de dessin.\nFichier : %s" % [
		int(_dernier["fps"]), _n(_dernier["p50"], 1), _n(_dernier["p95"], 1), _n(_dernier["gpu"], 1), int(_dernier["appels"]), chemin]


func _exit_tree() -> void:
	_arreter()
