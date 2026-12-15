class_name Parcours
extends Node
## Parcours de mesure du sous-sol (v37), toujours le même, sans casque :
##   Godot --path . -- --ecran --parcours          (étapes de 20 s, environ 5 minutes)
##   Godot --path . -- --ecran --parcours=5        (étapes de 5 s, pour vérifier qu'il marche)
## La caméra passe par des points fixes, comme pour les captures ; le jeu se joue tout seul
## (difficulté « exploration » : aucune attaque, la présence marche quand même). Les mesures
## sont écrites par Mesures (une ligne par seconde, colonne « etape » = l'étape du parcours) et
## un résumé par étape est écrit à côté : resume_parcours_<date>.csv.
## Rien n'est écrit dans la vraie sauvegarde ni dans les vrais réglages (fichiers test_).
## Ce sont les images du jeu ; les images montrées par un casque se lisent dans ses outils.

const DUREE_ETAPE := 20.0
const ENTETE := "etape;duree_s;images;fps;image_p50_ms;image_p95_ms;image_p99_ms;image_max_ms;images_lentes;seuil_lente_ms;appels_dessin_max;primitives_max;memoire_mo_fin;video_mo_fin;adaptateur"

var principal: Node
var duree := DUREE_ETAPE
var cam: Camera3D
var etape := ""
## [étape, durées d'image (ms), appels max, primitives max, durée]
var resultats: Array = []
var _durees: Array = []
var _appels := 0
var _primitives := 0
var _t_image := 0


func _ready() -> void:
	_lancer.call_deferred()


func _process(_delta: float) -> void:
	var maintenant := Time.get_ticks_usec()
	if etape != "" and _t_image != 0:
		_durees.append((maintenant - _t_image) / 1000.0)
		_appels = maxi(_appels, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		_primitives = maxi(_primitives, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	_t_image = maintenant


func vue(depuis: Vector3, vers: Vector3) -> void:
	cam.global_position = depuis
	cam.look_at(vers, Vector3.UP)


## Une étape : la caméra en place, puis on mesure pendant « duree » secondes.
func mesurer(nom: String, depuis: Vector3, vers: Vector3, fois := 1.0) -> void:
	vue(depuis, vers)
	# Une seconde pour que l'image se pose (chargements, compilations), pas comptée.
	etape = ""
	await _attendre_vrai(1.0)
	etape = nom
	Mesures.etape_forcee = nom
	_durees = []
	_appels = 0
	_primitives = 0
	var debut := Time.get_ticks_usec()
	await _attendre_vrai(duree * fois)
	resultats.append([nom, _durees.duplicate(), _appels, _primitives, (Time.get_ticks_usec() - debut) / 1000000.0])
	print("parcours : %s (%d images)" % [nom, _durees.size()])
	etape = ""


## Attend en temps réel (horloge du système), même si les images sont très lentes.
func _attendre_vrai(secondes: float) -> void:
	var fin := Time.get_ticks_usec() + int(secondes * 1000000.0)
	while Time.get_ticks_usec() < fin:
		await get_tree().process_frame


func _lancer() -> void:
	var a: SousSol = principal.sous_sol
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	Jeu.nouvelle_partie()
	Jeu.chapitre_ouvert = 4
	Jeu.chapitre = 4
	Jeu.recommencer_chapitre()
	Jeu.reglages["difficulte"] = "exploration"
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	var e := a.enigmes
	a.ouvrir_porte("maintenance", false)
	await mesurer("01_entree", Vector3(2.0, 1.62, 6.0), Vector3(8.0, 1.4, 6.0))
	await mesurer("02_couloir_sur", Vector3(4.6, 1.62, 6.0), Vector3(16.0, 1.3, 6.0))
	await mesurer("03_maintenance_mannequin", Vector3(6.9, 1.62, 3.5), Vector3(9.0, 1.1, 1.6))
	await mesurer("04_reserve", Vector3(7.0, 1.62, 7.4), Vector3(7.2, 1.0, 12.4))
	await mesurer("05_pompes_sans_courant", Vector3(13.0, 1.62, 7.4), Vector3(13.0, 0.9, 12.4))
	e.valider_courant(true)
	await mesurer("06_pompes_courant", Vector3(13.0, 1.62, 7.4), Vector3(13.0, 0.9, 12.4))
	await mesurer("07_chaufferie_courant", Vector3(14.6, 1.62, 3.5), Vector3(11.4, 1.1, 0.9))
	# D-41 : la présence apparaît et marche vers la caméra (aucune attaque en exploration).
	e.valider_confinement(false)
	a.ouvrir_porte("barriere", false)
	e.declencher_d41()
	await mesurer("08_d41_apparition_marche", Vector3(19.0, 1.62, 5.6), Vector3(19.0, 1.0, 2.0), 1.5)
	e.try_resolve("d41", "calmer")
	await mesurer("09_d41_retrait_refuge", Vector3(20.0, 1.62, 2.6), Vector3(19.0, 1.0, 0.6), 0.5)
	# G-41 : réveil, puis contourné.
	e.ouvrir_boitier(false)
	Jeu.poser("s4_a41")
	e.declencher_g41()
	await mesurer("10_g41_eveil", Vector3(19.0, 1.62, 7.4), Vector3(18.6, 1.0, 12.6))
	e.try_resolve("g41", "contournement")
	await mesurer("11_g41_desactive", Vector3(19.0, 1.62, 7.4), Vector3(18.6, 1.0, 12.6), 0.5)
	await mesurer("12_sas", Vector3(20.6, 1.62, 6.0), Vector3(22.0, 1.3, 6.6), 0.5)
	# Le carnet ouvert par-dessus le décor.
	ui.visible = true
	ui.ouvrir_menu("carnet")
	await mesurer("13_carnet_ouvert", Vector3(4.6, 1.62, 6.0), Vector3(16.0, 1.3, 6.0), 0.5)
	ui.fermer_menu()
	Mesures.etape_forcee = ""
	_ecrire_resume()
	get_tree().quit()


## Nombre avec une virgule (tableur français) ; N/A si rien n'a été mesuré.
static func _n(v: float, decimales := 2) -> String:
	if v < 0.0:
		return "N/A"
	return (("%." + str(decimales) + "f") % v).replace(".", ",")


static func percentile(v: Array, p: float) -> float:
	if v.is_empty():
		return -1.0
	var t := v.duplicate()
	t.sort()
	return float(t[clampi(int(ceil(p * t.size())) - 1, 0, t.size() - 1)])


func _ecrire_resume() -> void:
	var dossier := Mesures.dossier if Mesures.dossier != "" else OS.get_user_data_dir().path_join("mesures")
	DirAccess.make_dir_recursive_absolute(dossier)
	var horodatage := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var chemin := dossier.path_join("resume_parcours_%s.csv" % horodatage)
	var f := FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		push_warning("Parcours : impossible d'écrire " + chemin)
		return
	f.store_line(ENTETE)
	var hz := DisplayServer.screen_get_refresh_rate()
	var seuil := 1500.0 / hz if hz > 0.0 else -1.0
	for r in resultats:
		var d: Array = r[1]
		var lentes := -1 if seuil < 0.0 else d.filter(func(x): return x > seuil).size()
		var champs := [r[0], _n(r[4], 1), str(d.size()), _n(d.size() / maxf(0.001, r[4]), 1),
			_n(percentile(d, 0.5)), _n(percentile(d, 0.95)), _n(percentile(d, 0.99)), _n(percentile(d, 1.0)),
			"N/A" if lentes < 0 else str(lentes), "N/A" if seuil < 0.0 else _n(seuil), str(r[2]), str(r[3]),
			_n(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 1),
			_n(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 1),
			RenderingServer.get_video_adapter_name().replace(";", ",")]
		f.store_line(";".join(PackedStringArray(champs)))
	f.close()
	print("parcours terminé : ", chemin)
	print("mesures seconde par seconde : ", Mesures.chemin)
