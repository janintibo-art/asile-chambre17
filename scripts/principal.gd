extends Node3D
## Scène principale : choisit VR ou écran, construit la chambre, gère l'introduction,
## la reprise de sauvegarde, la fin du chapitre et les modes de test.
## L'édition « écran » (export avec la fonction personnalisée "ecran") ne lance jamais la VR.

var chambre: Chambre
var joueur: Node3D
var interface: Node
var menu: Menu
var xr: OpenXRInterface
var env: WorldEnvironment
var haut_parleur: AudioStreamPlayer3D
var malaise: Malaise
var fin: Fin

var forcer_ecran := false
var mode_test := false
var dossier_captures := ""
var captures_max := 99
var _intro_active := false
var _intro_t0 := 0.0
var _intro_etape := 0
var _fin := false


func _ready() -> void:
	var args := OS.get_cmdline_args() + OS.get_cmdline_user_args()
	if OS.has_feature("ecran"):
		forcer_ecran = true
	for a in args:
		if a == "--ecran":
			forcer_ecran = true
		elif a == "--test":
			mode_test = true
		elif a.begins_with("--captures="):
			dossier_captures = a.substr(11)
			forcer_ecran = true
		elif a.begins_with("--captures-max="):
			captures_max = int(a.substr(15))
	if mode_test:
		var t: Node = load("res://scripts/tests.gd").new()
		add_child(t)
		return
	_initialiser_xr()
	if not OS.has_feature("android"):
		get_window().title = "ASILE - Le Protocole 17 (PC Écran)" if OS.has_feature("ecran") else "ASILE - Le Protocole 17 (PC VR)"
	if not Jeu.en_vr:
		_preparer_fenetre()
	_environnement()
	_construire()
	if dossier_captures != "":
		var c: Node = load("res://scripts/captures.gd").new()
		c.set("principal", self)
		c.set("dossier", dossier_captures)
		c.set("limite", captures_max)
		add_child(c)
		return
	_demarrer()


# --- XR ------------------------------------------------------------------------------

func _initialiser_xr() -> void:
	if forcer_ecran:
		return
	xr = XRServer.find_interface("OpenXR") as OpenXRInterface
	if xr == null:
		return
	if not xr.is_initialized():
		return
	Jeu.en_vr = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	get_viewport().use_xr = true
	xr.session_begun.connect(_session_commencee)
	xr.pose_recentered.connect(func(): recentrer())


func _session_commencee() -> void:
	var cible := 72.0 if Jeu.mobile else 90.0
	var dispo: Array = xr.get_available_display_refresh_rates()
	if dispo.size() > 0:
		var meilleur := 0.0
		for f in dispo:
			if abs(float(f) - cible) < abs(meilleur - cible):
				meilleur = float(f)
		if meilleur > 0.0:
			xr.display_refresh_rate = meilleur
	var freq: float = xr.display_refresh_rate
	if freq > 0.0:
		Engine.physics_ticks_per_second = int(round(freq))
		Engine.max_physics_steps_per_frame = 4


# --- Fenêtre sur écran -----------------------------------------------------------------

func _preparer_fenetre() -> void:
	# L'interface garde ses proportions quelle que soit la taille de l'écran.
	var w := get_window()
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	w.content_scale_size = Vector2i(1600, 900)
	if dossier_captures != "":
		return
	Jeu.reglages_changes.connect(_appliquer_plein_ecran)
	_appliquer_plein_ecran()


func _appliquer_plein_ecran() -> void:
	var voulu: bool = Jeu.reglages["plein_ecran"]
	var mode := DisplayServer.window_get_mode()
	var actuel := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if voulu == actuel:
		return
	if voulu:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


# --- Environnement et qualité ------------------------------------------------------------

func _environnement() -> void:
	env = WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.01, 0.012, 0.016)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#353c3a")
	e.ambient_light_energy = 0.42
	e.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_white = 6.0
	var pc := not Jeu.mobile
	if pc:
		e.ssao_enabled = true
		e.ssao_radius = 0.8
		e.ssao_intensity = 2.0
		e.glow_enabled = true
		e.glow_intensity = 0.35
		e.glow_bloom = 0.04
		e.glow_hdr_threshold = 1.1
		if not Jeu.en_vr:
			# PC Écran : la lumière rebondit (SSIL) et les flaques du sol reflètent (SSR).
			e.ssil_enabled = true
			e.ssil_radius = 3.0
			e.ssil_intensity = 0.9
			e.ssr_enabled = true
			e.ssr_max_steps = 48
			e.ssr_fade_in = 0.15
			e.ssr_fade_out = 2.0
			e.ssr_depth_tolerance = 0.3
			e.volumetric_fog_enabled = true
			e.volumetric_fog_density = 0.012
			e.volumetric_fog_albedo = Color(0.75, 0.82, 0.85)
			e.volumetric_fog_length = 10.0
			e.volumetric_fog_ambient_inject = 0.1
	env.environment = e
	add_child(env)
	Jeu.reglages_changes.connect(_appliquer_luminosite)
	_appliquer_luminosite()
	var vp := get_viewport()
	vp.msaa_3d = Viewport.MSAA_4X
	if pc and not Jeu.en_vr:
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA


func _appliquer_luminosite() -> void:
	var l := float(Jeu.reglages["luminosite"])
	env.environment.tonemap_exposure = 1.05 * l
	env.environment.ambient_light_energy = 0.42 * l


# --- Construction ------------------------------------------------------------------------

func _construire() -> void:
	chambre = Chambre.new()
	chambre.name = "Chambre17"
	add_child(chambre)
	chambre.fin_chapitre.connect(_fin_chapitre)
	haut_parleur = AudioStreamPlayer3D.new()
	haut_parleur.bus = "Voix"
	haut_parleur.unit_size = 8.0
	haut_parleur.max_distance = 30.0
	add_child(haut_parleur)
	haut_parleur.position = Vector3(2.8, 2.5, 4.72)
	menu = Menu.new(self)
	if Jeu.en_vr:
		var jv := JoueurVR.new()
		jv.name = "JoueurVR"
		jv.position_depart = Chambre.DEPART
		jv.cap_depart = PI
		add_child(jv)
		var ivr := InterfaceVR.new(jv, menu, self)
		jv.interface = ivr
		add_child(ivr)
		joueur = jv
		interface = ivr
	else:
		var jp := JoueurPC.new()
		jp.name = "JoueurPC"
		add_child(jp)
		jp.placer(Chambre.DEPART, PI)
		var ipc := InterfacePC.new(jp, menu, self)
		jp.interface = ipc
		add_child(ipc)
		joueur = jp
		interface = ipc
	# Fin du chapitre (v19) : alerte dans le couloir, verrouillage des issues, puis rapport de sortie.
	fin = Fin.new(chambre, interface, _bloquer, haut_parleur, joueur)
	add_child(fin)
	fin.rapport.connect(_ecran_fin)
	# Gags (v14) : la chambre sait où est la tête du joueur ; le malaise s'occupe de ce qu'il ressent.
	malaise = Malaise.new(joueur, interface, _bloquer_gag)
	add_child(malaise)
	chambre.tete = func() -> Transform3D: return joueur.camera.global_transform
	chambre.vomissement.connect(malaise.vomir)
	chambre.coup_sur_la_tete.connect(malaise.sonner.bind(Malaise.DUREE_SONNE))


func _demarrer() -> void:
	# Le temps de jeu ne compte pas sur l'écran d'accueil.
	Jeu.chrono_actif = false
	interface.regler_fondu(1.0)
	_bloquer(true)
	if Jeu.demarrage_direct:
		Jeu.demarrage_direct = false
		_nouvelle_partie()
		return
	var ex := Jeu.examiner_sauvegarde()
	match ex["statut"]:
		"aucune":
			if Jeu.en_vr:
				_nouvelle_partie()
			else:
				interface.ouvrir_ecran("",
					"Chapitre 1 : la chambre 17. Tu te réveilles enfermé, sans souvenirs. Trouve comment sortir.",
					[["Nouvelle partie", func(): _nouvelle_partie()], ["Quitter", func(): quitter()]], true)
				interface.regler_fondu(0.85)
		"illisible":
			interface.ouvrir_ecran("Sauvegarde illisible",
				"La sauvegarde est endommagée et aucune copie précédente n'est valide. Rien n'a été effacé.",
				[["Nouvelle partie (remplace la sauvegarde)", func(): _nouvelle_partie()], ["Quitter", func(): quitter()]])
			interface.regler_fondu(0.85)
		_:
			var d: Dictionary = ex["donnees"]
			var texte := "Une partie est en cours."
			if ex["statut"] == "precedente":
				texte = "La dernière sauvegarde était incomplète : la copie précédente sera utilisée."
			interface.ouvrir_ecran("ASILE — Le Protocole 17" if Jeu.en_vr else "", texte,
				[["Continuer", func(): _continuer(d)], ["Nouvelle partie", func(): _confirmer_nouvelle(d)], ["Quitter", func(): quitter()]], true)
			interface.regler_fondu(0.85)


func _confirmer_nouvelle(d: Dictionary) -> void:
	interface.ouvrir_ecran("Nouvelle partie ?", "La partie en cours sera remplacée.",
		[["Oui, recommencer", func(): _nouvelle_partie()], ["Non, continuer la partie", func(): _continuer(d)]])


func _bloquer(oui: bool) -> void:
	if joueur is JoueurPC:
		(joueur as JoueurPC).actif = not oui
	elif joueur is JoueurVR:
		(joueur as JoueurVR).actif = not oui


## Les gags arrêtent puis libèrent le joueur, sauf si la fin du chapitre l'a arrêté entre-temps.
func _bloquer_gag(oui: bool) -> void:
	if not oui and fin != null and fin.joueur_arrete():
		return
	_bloquer(oui)


func _nouvelle_partie() -> void:
	interface.fermer_ecran()
	Jeu.nouvelle_partie()
	Jeu.sauvegarder()
	Jeu.chrono_actif = true
	_bloquer(false)
	_lancer_intro()


func _continuer(d: Dictionary) -> void:
	interface.fermer_ecran()
	Jeu.appliquer_donnees(d)
	chambre.restaurer_etat()
	Jeu.chrono_actif = true
	_bloquer(false)
	if Jeu.a("chapitre_2"):
		_fin = true
		chambre.chapitre_fini = true
		fin.terminer()
		interface.regler_fondu(1.0)
		_ecran_fin()
		return
	interface.fondre(1.0, 0.0, 2.0)
	if not Jeu.intro_terminee:
		_lancer_intro()
	else:
		Jeu.dire(Jeu.objectif(), 3.0)


# --- Introduction (0–30 s) --------------------------------------------------------------------

func _lancer_intro() -> void:
	_intro_active = true
	_intro_t0 = Jeu.temps()
	_intro_etape = 0
	interface.fondre(1.0, 0.0, 7.0)


func _process(_delta: float) -> void:
	if not _intro_active:
		return
	var t := Jeu.temps() - _intro_t0
	match _intro_etape:
		0:
			if t > 9.0:
				Sons.jouer("sfx_carillon", haut_parleur.global_position, -6.0)
				_intro_etape = 1
		1:
			if t > 10.6:
				Sons.jouer("sfx_gresillement", haut_parleur.global_position, -10.0)
				haut_parleur.stream = Sons.flux("voix_patient17")
				haut_parleur.play()
				Jeu.afficher_sous_titre("Haut-parleur : « Patient numéro 17, veuillez rester dans votre chambre. Le personnel viendra vous chercher. Ne faites confiance à personne. Même pas à vos souvenirs. »", 13.5)
				_intro_etape = 2
		2:
			if t > 25.0:
				Sons.jouer("sfx_choc", Vector3(2.8, 1.2, 6.8), -3.0)
				Jeu.afficher_sous_titre("[Un choc métallique dans le couloir]", 3.0)
				chambre.coupure_neon()
				_intro_etape = 3
		3:
			if t > 30.0:
				_intro_active = false
				Jeu.intro_terminee = true
				Jeu.demander_sauvegarde()


# --- Fin du chapitre ----------------------------------------------------------------------------

## Le joueur a passé le seuil : la scène de fin commence (alerte, verrouillage, fondu au noir).
func _fin_chapitre() -> void:
	if _fin:
		return
	_fin = true
	# Sortie très rapide, avant la fin de l'introduction : elle s'arrête là, pour que sa voix
	# et ses sous-titres ne passent pas par-dessus l'annonce de l'alerte (v20).
	if _intro_active:
		_intro_active = false
		Jeu.intro_terminee = true
		if haut_parleur != null:
			haut_parleur.stop()
	fin.lancer()


## Écran « Chapitre 1 terminé » avec le rapport de sortie (durée, aides, preuves, bêtises).
func _ecran_fin() -> void:
	_bloquer(true)
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE, Fin.TEXTE,
		[["Rejouer la chambre 17", func(): recommencer()], ["Quitter", func(): quitter()]], false, Fin.entrees_rapport())
	# Le décor revient dans la pénombre derrière le rapport (comme sur l'écran d'accueil).
	interface.fondre(1.0, 0.82, 2.0)


# --- Actions des menus ---------------------------------------------------------------------------

func fermer_menu() -> void:
	interface.fermer_menu()


func assembler_fragments() -> void:
	if chambre.assembler_depuis_carnet():
		Jeu.dire("Les fragments sont assemblés sur le bureau.", 3.0)


func recentrer() -> void:
	if joueur is JoueurVR:
		(joueur as JoueurVR).recentrer()


func recalibrer_hauteur() -> void:
	if joueur is JoueurVR:
		(joueur as JoueurVR).recalibrer_hauteur()


func recommencer() -> void:
	Jeu.nouvelle_partie()
	Jeu.sauvegarder()
	Jeu.en_pause = false
	Jeu.demarrage_direct = true
	get_tree().reload_current_scene()


func quitter() -> void:
	Jeu.sauvegarder()
	get_tree().quit()
