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
## Bilan par lieu (v63), écrit à côté du CSV : bilan_<date>.csv.
var bilan := BilanMesures.new()
var _qualite_du_fichier := ""
var _lignes := 0
## Secondes écrites entre deux mises à jour du bilan (le Quest peut fermer le jeu sans prévenir).
const PERIODE_BILAN := 60


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_args() + OS.get_cmdline_user_args()
	if "--test" in args:
		return
	force = "--mesures" in args or Array(args).any(func(a): return str(a).begins_with("--parcours"))
	Jeu.reglages_changes.connect(_appliquer)
	_appliquer()


func _appliquer() -> void:
	# Un réglage vient de changer : les images d'avant et d'après ne se mélangent pas (v63).
	couper_fenetre()
	var voulu: bool = force or bool(Jeu.reglages.get("mesures", false))
	if voulu and not actif:
		_demarrer()
	elif not voulu and actif:
		_arreter()


func _demarrer() -> void:
	dossier = _dossier_mesures()
	var horodatage := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	chemin = dossier.path_join("mesures_%s.csv" % horodatage)
	var suite := 1
	while FileAccess.file_exists(chemin):
		suite += 1
		chemin = dossier.path_join("mesures_%s_%d.csv" % [horodatage, suite])
	_fichier = FileAccess.open(chemin, FileAccess.WRITE)
	if _fichier == null:
		push_warning("Mesures : impossible d'écrire %s" % chemin)
		return
	_fichier.store_line(ENTETE)
	_fichier.flush()
	# Les conditions s'écrivent avec la première ligne : au lancement, ni le casque, ni le chapitre,
	# ni la qualité ne sont encore connus (v63).
	_qualite_du_fichier = ""
	_lignes = 0
	bilan.vider()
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
		"chapitre;%d" % chapitre_mesure(),
		"moteur;Godot " + str(Engine.get_version_info().get("string", "N/A")),
		"rendu;" + str(RenderingServer.get_current_rendering_method()),
		"qualite;" + Qualite.resume(Qualite.applique),
		"hz;" + (_n(_hz(), 1) if _hz() > 0.0 else "N/A"),
		"resolution;" + _resolution(),
		"msaa_3d;" + str({Viewport.MSAA_DISABLED: "non", Viewport.MSAA_2X: "2x", Viewport.MSAA_4X: "4x", Viewport.MSAA_8X: "8x"}.get(vp.msaa_3d, "N/A")),
		"echelle_3d;" + _n(_echelle()),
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
	if actif:
		_ecrire_bilan()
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


## Le chapitre du décor mesuré (v68) : pendant la visite d'essai du pavillon, aucune partie n'est ouverte et
## Jeu.chapitre vaut 1, alors qu'on se promène dans le chapitre 8.
static func chapitre_mesure() -> int:
	if is_instance_valid(Jeu.niveau) and Jeu.niveau is Perimetre:
		return Perimetre.CHAPITRE
	if is_instance_valid(Jeu.niveau) and Jeu.niveau is CentreControle:
		return CentreControle.CHAPITRE
	return Pavillon.CHAPITRE if is_instance_valid(Jeu.niveau) and Jeu.niveau is Pavillon else Jeu.chapitre


static func etape_mesure() -> String:
	if is_instance_valid(Jeu.niveau) and Jeu.niveau is Pavillon:
		return (Jeu.niveau as Pavillon).enigmes.etape_courante()
	if is_instance_valid(Jeu.niveau) and Jeu.niveau is Perimetre:
		return (Jeu.niveau as Perimetre).etape_courante()
	if is_instance_valid(Jeu.niveau) and Jeu.niveau is CentreControle:
		return (Jeu.niveau as CentreControle).etape_courante()
	return Jeu.etape_courante()


func _zone() -> String:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return ""
	if Jeu.niveau is Aile and is_instance_valid(Jeu.niveau):
		return Aile.nom_zone(cam.global_position)
	if Jeu.niveau is CourSilence and is_instance_valid(Jeu.niveau):
		return "cour_" + CourSilence.nom_zone(cam.global_position)
	if Jeu.niveau is Pavillon and is_instance_valid(Jeu.niveau):
		return "pavillon_" + Pavillon.nom_zone(cam.global_position)
	if Jeu.niveau is Perimetre and is_instance_valid(Jeu.niveau):
		return "perimetre_" + Perimetre.nom_zone(cam.global_position)
	if Jeu.niveau is CentreControle and is_instance_valid(Jeu.niveau):
		return "controle_" + CentreControle.nom_zone(cam.global_position)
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
	# Un fichier = une seule qualité d'image (v63) : quand elle change, on commence un autre fichier.
	var qualite := Qualite.resume(Qualite.applique)
	if _qualite_du_fichier != qualite and _fichier != null and chemin != "":
		if _qualite_du_fichier != "":
			_ecrire_bilan()
			_fichier.close()
			var d := [_durees.duplicate(), _gpu.duplicate(), _cpu_rendu.duplicate(), _t_image]
			_demarrer()
			_durees = d[0]
			_gpu = d[1]
			_cpu_rendu = d[2]
			_t_image = d[3]
		_qualite_du_fichier = qualite
		_ecrire_conditions(chemin.get_basename() + "_conditions.txt")
	var champs := champs_ligne(duree_fenetre)
	_noter_bilan(duree_fenetre)
	_lignes += 1
	if _lignes % PERIODE_BILAN == 0:
		_ecrire_bilan()
	if _fichier != null:
		_fichier.store_line(";".join(champs))
		_fichier.flush()
	_durees.clear()
	_gpu.clear()
	_cpu_rendu.clear()


## Fréquence du casque, sinon celle de l'écran si elle est connue.
func _hz() -> float:
	var xr := XRServer.find_interface("OpenXR")
	if Jeu.en_vr and xr != null and xr.is_initialized():
		return float(xr.get("display_refresh_rate"))
	# Un écran qui ne la donne pas répond -1, ou une valeur qui n'est pas un nombre.
	var hz := DisplayServer.screen_get_refresh_rate()
	return hz if is_finite(hz) else 0.0


func _resolution() -> String:
	var xr := XRServer.find_interface("OpenXR")
	var t := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2.ZERO
	if Jeu.en_vr and xr != null and xr.is_initialized():
		t = xr.get_render_target_size()
	elif is_inside_tree():
		t = Vector2(get_window().size)
	return "%dx%d" % [int(t.x), int(t.y)]


func _echelle() -> float:
	var xr := XRServer.find_interface("OpenXR")
	if Jeu.en_vr and xr != null:
		return float(xr.get("render_target_size_multiplier"))
	return get_viewport().scaling_3d_scale


## Ajoute la fenêtre qui finit au bilan par lieu. Menu ouvert et mise en route : non comptés.
func _noter_bilan(duree_s: float) -> void:
	if _durees.is_empty() or Jeu.en_pause or etape_forcee.begins_with("WARMUP_"):
		return
	var hz := _hz()
	# Casque retiré : le jeu tourne à vide, bien plus vite que le casque n'affiche.
	if Jeu.en_vr and hz > 0.0 and images_par_seconde(_durees.size(), duree_s) > 2.0 * hz:
		return
	bilan.noter([chapitre_mesure(), _zone(), etape_forcee], _durees, _gpu, duree_s, maxi(images_lentes(_durees, hz), 0),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)


func _ecrire_bilan() -> void:
	if chemin == "":
		return
	bilan.ecrire(chemin.get_base_dir().path_join(chemin.get_file().replace("mesures_", "bilan_")),
		[VersionJeu.numero(), VersionJeu.commit(), _profil(), "Godot " + str(Engine.get_version_info().get("string", "N/A")), _qualite_du_fichier], _hz(), _resolution())


func _notification(quoi: int) -> void:
	if quoi == NOTIFICATION_APPLICATION_PAUSED and actif:
		_ecrire_bilan()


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
		etape_forcee if etape_forcee != "" else etape_mesure(),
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
