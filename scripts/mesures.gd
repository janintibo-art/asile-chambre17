extends Node
## Mesures de performance pour le développement (aucune collecte en ligne, aucun identifiant).
## Activées par le réglage « Mesures de performance » ou l'argument --mesures.
## Une ligne par seconde dans un fichier CSV (séparateur ;) :
##   PC  : dossier « mesures » des données du jeu (%APPDATA%\Godot\app_userdata\Asile - Chambre 17\mesures)
##   Quest : /sdcard/Android/data/com.asile.chambre17/files/mesures (sinon dans les données internes)

## v20 : « fps » est le nombre d'images divisé par la durée réelle de la fenêtre (horloge
## monotone), les durées d'image sont des durées réelles, « N/A » veut dire « non mesuré »
## (ce n'est pas 0), et trois colonnes sont ajoutées à la fin : image_p99_ms, images_lentes
## (images de plus d'une fois et demie la période de l'écran ou du casque) et fenetre_s.
## Ces chiffres sont ceux du jeu : les images réellement montrées par le casque (reprojection)
## se lisent dans les outils du casque ou du logiciel VR.

const ENTETE := "heure;temps_s;profil;zone;etape;menu;images;fps;image_p50_ms;image_p95_ms;image_max_ms;cpu_jeu_ms;cpu_physique_ms;cpu_rendu_ms;gpu_ms;appels_dessin;primitives;objets_affiches;memoire_mo;video_mo;xr_hz;resolution_oeil;adaptateur;image_p99_ms;images_lentes;fenetre_s"

var actif := false
var force := false
var dossier := ""
var chemin := ""
var _fichier: FileAccess = null
var _debut := 0.0
## Horloge monotone (microsecondes) : début de la fenêtre en cours et image précédente.
var _t_fenetre := 0
var _t_image := 0
var _durees: Array = []
var _gpu: Array = []
var _cpu_rendu: Array = []
var _dernier := {}
var _mesure_viewport := false
## Étape écrite dans la colonne « etape » à la place de celle du jeu (parcours de mesure, v37).
var etape_forcee := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_args() + OS.get_cmdline_user_args()
	if "--test" in args:
		return
	force = "--mesures" in args or Array(args).any(func(a): return str(a).begins_with("--parcours"))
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
	_ecrire_conditions(chemin.get_basename() + "_conditions.txt")
	actif = true
	_debut = Time.get_ticks_msec() / 1000.0
	_t_image = 0
	_durees.clear()
	_gpu.clear()
	_cpu_rendu.clear()
	_mesure_viewport = false


## Fichier compagnon du CSV (v62) : à quelle version du jeu et à quels réglages il correspond.
func conditions() -> Array:
	var vp := get_viewport()
	return [
		"version;" + VersionJeu.numero(),
		"commit;" + VersionJeu.commit(),
		"date;" + Time.get_datetime_string_from_system(),
		"profil;" + _profil(),
		"chapitre;%d" % Jeu.chapitre,
		"moteur;Godot " + str(Engine.get_version_info().get("string", "N/A")),
		"rendu;" + str(RenderingServer.get_current_rendering_method()),
		"msaa_3d;" + str({Viewport.MSAA_DISABLED: "non", Viewport.MSAA_2X: "2x", Viewport.MSAA_4X: "4x", Viewport.MSAA_8X: "8x"}.get(vp.msaa_3d, "N/A")),
		"echelle_3d;" + _n(vp.scaling_3d_scale),
		"carte;" + RenderingServer.get_video_adapter_name().replace(";", ","),
	]


func _ecrire_conditions(ou: String) -> void:
	var f := FileAccess.open(ou, FileAccess.WRITE)
	if f == null:
		return
	for l in conditions():
		f.store_line(l)
	f.close()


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


func _process(_delta: float) -> void:
	if not actif:
		return
	var vp := get_viewport()
	if not _mesure_viewport:
		RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
		_mesure_viewport = true
	var maintenant := Time.get_ticks_usec()
	if not noter_image(maintenant):
		return
	_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid()))
	_cpu_rendu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp.get_viewport_rid()))
	if maintenant - _t_fenetre >= 1000000:
		_ecrire_ligne((maintenant - _t_fenetre) / 1000000.0)
		_t_fenetre = maintenant


## Note l'image qui vient de se finir à l'instant donné (µs). Durée réelle de chaque image (v20), pas
## le pas de temps que le moteur donne au jeu. false : première image d'une fenêtre neuve, elle sert
## seulement de point de départ (sa durée n'est pas connue).
func noter_image(maintenant: int) -> bool:
	if _t_image == 0:
		_t_image = maintenant
		_t_fenetre = maintenant
		return false
	_durees.append((maintenant - _t_image) / 1000.0)
	_t_image = maintenant
	return true


## Ferme la fenêtre en cours tout de suite (changement d'étape du parcours, v38) : ses images
## restent attribuées à l'étape qui finit (colonne fenetre_s : fenêtre incomplète, plus courte
## qu'une seconde), et la fenêtre suivante repart de zéro.
## v62 : la fenêtre s'arrête à sa dernière image finie, et l'image à cheval sur les deux étapes n'est
## comptée ni dans l'une ni dans l'autre (avant, elle était attribuée en entier à la nouvelle).
func couper_fenetre() -> void:
	if not actif or _t_image == 0:
		return
	if not _durees.is_empty():
		_ecrire_ligne((_t_image - _t_fenetre) / 1000000.0)
	_t_image = 0


## Images par seconde d'une fenêtre : le nombre d'images divisé par sa durée réelle.
static func images_par_seconde(images: int, duree_s: float) -> float:
	return float(images) / duree_s if duree_s > 0.0 else 0.0


## Temps GPU médian, ou -1 quand la carte ou le pilote ne le donne pas (que des zéros) :
## « non mesuré » n'est pas « 0 ms ».
static func gpu_median(valeurs: Array) -> float:
	# Seules les vraies mesures comptent : les zéros (valeur absente sur une image) sont écartés
	# avant de chercher la médiane (v24).
	var mesures := []
	for v in valeurs:
		if float(v) > 0.0:
			mesures.append(float(v))
	if mesures.is_empty():
		return -1.0
	return percentile(mesures, 0.5)


## Images nettement trop longues (plus d'une fois et demie la période de l'écran ou du casque) ;
## -1 si la fréquence n'est pas connue.
static func images_lentes(durees_ms: Array, hz: float) -> int:
	if hz <= 0.0:
		return -1
	var limite := 1500.0 / hz
	var n := 0
	for d in durees_ms:
		if float(d) > limite:
			n += 1
	return n


## Une valeur mesurée, ou « N/A » si elle ne l'a pas été (valeur négative).
static func texte_mesure(v: float, decimales := 2) -> String:
	return "N/A" if v < 0.0 else _n(v, decimales)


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
	if Jeu.niveau is Aile and is_instance_valid(Jeu.niveau):
		return Aile.nom_zone(cam.global_position)
	if Jeu.niveau is CourSilence and is_instance_valid(Jeu.niveau):
		return "cour_" + CourSilence.nom_zone(cam.global_position)
	if Jeu.niveau is SortieService and is_instance_valid(Jeu.niveau):
		return "sortie_" + SortieService.nom_zone(cam.global_position)
	if Jeu.niveau is Laboratoire and is_instance_valid(Jeu.niveau):
		return "labo_" + Laboratoire.nom_zone(cam.global_position)
	if Jeu.niveau is SousSol and is_instance_valid(Jeu.niveau):
		return "sous_sol_" + SousSol.nom_zone(cam.global_position)
	if Jeu.niveau is Archives and is_instance_valid(Jeu.niveau):
		return "archives_" + Archives.nom_zone(cam.global_position)
	return "couloir" if cam.global_position.z > 4.85 else "chambre"


func _ecrire_ligne(duree_fenetre: float) -> void:
	var champs := champs_ligne(duree_fenetre)
	if _fichier != null:
		_fichier.store_line(";".join(champs))
		_fichier.flush()
	_durees.clear()
	_gpu.clear()
	_cpu_rendu.clear()


## Les champs d'une ligne du CSV pour la fenêtre qui vient de finir (dans l'ordre de ENTETE).
func champs_ligne(duree_fenetre: float) -> Array:
	var images := _durees.size()
	var hz := 0.0
	var res := ""
	var xr := XRServer.find_interface("OpenXR")
	if Jeu.en_vr and xr != null and xr.is_initialized():
		hz = float(xr.get("display_refresh_rate"))
		var taille: Vector2 = xr.get_render_target_size()
		res = "%dx%d" % [int(taille.x), int(taille.y)]
	# Période attendue d'une image : celle du casque, sinon celle de l'écran si elle est connue.
	var hz_attendu := hz if hz > 0.0 else DisplayServer.screen_get_refresh_rate()
	var lentes := images_lentes(_durees, hz_attendu)
	_dernier = {
		"fps": images_par_seconde(images, duree_fenetre),
		"p50": percentile(_durees, 0.5),
		"p95": percentile(_durees, 0.95),
		"gpu": gpu_median(_gpu),
		"appels": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
	}
	return [
		Time.get_time_string_from_system(),
		_n(Time.get_ticks_msec() / 1000.0 - _debut, 1),
		_profil(),
		_zone(),
		etape_forcee if etape_forcee != "" else Jeu.etape_courante(),
		"oui" if Jeu.en_pause else "non",
		str(images),
		_n(_dernier["fps"], 1),
		_n(_dernier["p50"]),
		_n(_dernier["p95"]),
		_n(percentile(_durees, 1.0)),
		_n(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0),
		_n(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0),
		_n(percentile(_cpu_rendu, 0.5)),
		texte_mesure(_dernier["gpu"]),
		str(int(_dernier["appels"])),
		str(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))),
		str(int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))),
		_n(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 1),
		_n(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 1),
		_n(hz, 1),
		res,
		RenderingServer.get_video_adapter_name().replace(";", ","),
		_n(percentile(_durees, 0.99)),
		"N/A" if lentes < 0 else str(lentes),
		_n(duree_fenetre, 3),
	]


## Une ligne lisible pour les menus.
func resume() -> String:
	if not actif:
		return "Mesures arrêtées."
	if _dernier.is_empty():
		return "Mesures en cours. Fichier : " + chemin
	var gpu := "GPU %s ms" % _n(_dernier["gpu"], 1) if _dernier["gpu"] >= 0.0 else "GPU non mesuré"
	return "%d images/s, image %s ms (p95 %s ms), %s, %d appels de dessin.\nFichier : %s" % [
		int(round(_dernier["fps"])), _n(_dernier["p50"], 1), _n(_dernier["p95"], 1), gpu, int(_dernier["appels"]), chemin]


func _exit_tree() -> void:
	_arreter()
