extends Node3D
## Scène principale : choisit VR ou écran, construit le décor du chapitre en cours (la chambre 17
## ou l'aile abandonnée), gère l'introduction, la reprise de sauvegarde, la fin du chapitre,
## le passage d'un chapitre à l'autre et les modes de test.
## L'édition « écran » (export avec la fonction personnalisée "ecran") ne lance jamais la VR.

## Chapitre 1 : la chambre 17 (null dans l'aile abandonnée).
var chambre: Chambre
## Chapitre 2 : l'aile abandonnée (null dans la chambre 17).
var aile: Aile
## Chapitre 3 : les archives interdites (null ailleurs).
var archives: Archives
## Chapitre 4 : le sous-sol (null ailleurs).
var sous_sol: SousSol
## Chapitre 5 : le laboratoire L-04 (v39, null ailleurs).
var laboratoire: Laboratoire
## Chapitre 6 : la sortie de service (v46, null ailleurs).
var sortie: SortieService
## Chapitre 7 : la cour du silence (v52, null ailleurs).
var cour: CourSilence
## La visite du pavillon continue là où on l'avait laissée (v67).
var visite_reprise := false
## Chapitre 8 : le pavillon condamné, dans la campagne (v71) ou en visite d'essai (v66). Null ailleurs.
var pavillon: Pavillon
## Chapitre 9 : le centre de contrôle, dans la campagne (v76) ou en visite d'essai (v72). Null ailleurs.
var controle: CentreControle
## Chapitre 10 : au-delà du périmètre, dans la campagne (v80) ou en visite d'essai (v77). Null ailleurs.
var perimetre: Perimetre
## Chapitre dont le décor est construit : 1 à 4.
var chapitre_construit := 1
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
## Parcours de mesure (v37, --parcours) : durée de chaque étape en secondes.
var parcours := 0.0
var _intro_active := false
var _intro_t0 := 0.0
var _intro_etape := 0
## Fin de l'introduction de l'aile : un peu après la fin de la voix du haut-parleur.
var _intro_fin_aile := 20.0
var _intro_fin_archives := 20.0
var _intro_fin_sous_sol := 20.0
var _intro_fin_labo := 20.0
var _intro_fin_sortie := 20.0
var _intro_fin_cour := 20.0
var _intro_fin_pavillon := 20.0
var _intro_fin_controle := 20.0
var _intro_fin_perimetre := 20.0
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
		elif a == "--parcours" or a.begins_with("--parcours="):
			parcours = float(a.substr(11)) if a.begins_with("--parcours=") else Parcours.DUREE_ETAPE
			forcer_ecran = true
	var essai := Jeu.chapitre_essai(args)
	if mode_test or dossier_captures != "" or parcours > 0.0:
		essai = 0
	elif not Jeu.essai_prepare:
		# Une seule fois au lancement : la scène est rechargée à chaque changement de décor, et la
		# partie d'essai ne doit pas repartir de zéro quand on change de chapitre.
		Jeu.essai_prepare = true
		if Jeu.visite_demandee(args):
			Jeu.visite = true
			Jeu.visite_chapitre = Jeu.chapitre_visite(args)
		elif essai > 0:
			Jeu.preparer_essai(essai)
	chapitre_construit = Parcours.chapitre_du_parcours(args) if parcours > 0.0 else _chapitre_a_construire(args)
	if mode_test:
		var t: Node = load("res://scripts/tests.gd").new()
		add_child(t)
		return
	_initialiser_xr()
	if not OS.has_feature("android"):
		get_window().title = "ASILE - Le Protocole 17 (PC Écran)" if OS.has_feature("ecran") else "ASILE - Le Protocole 17 (PC VR)"
		if essai > 0:
			get_window().title += " - essai du chapitre %d" % chapitre_construit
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
	if parcours > 0.0:
		var pm := Parcours.new()
		pm.principal = self
		pm.duree = parcours
		add_child(pm)
		return
	# Fermer la fenêtre passe par quitter() : la partie est écrite, ou le joueur est prévenu (v25).
	get_tree().set_auto_accept_quit(false)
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
	# Quels effets sont allumés : Qualite.regler_effets (v63). Ici, seulement leur dosage.
	if not Jeu.mobile:
		e.ssao_radius = 0.8
		e.ssao_intensity = 2.0
		e.glow_intensity = 0.35
		e.glow_bloom = 0.04
		e.glow_hdr_threshold = 1.1
		if not Jeu.en_vr:
			# PC Écran : la lumière rebondit (SSIL) et les flaques du sol reflètent (SSR).
			e.ssil_radius = 3.0
			e.ssil_intensity = 0.9
			e.ssr_max_steps = 48
			e.ssr_fade_in = 0.15
			e.ssr_fade_out = 2.0
			e.ssr_depth_tolerance = 0.3
			e.volumetric_fog_density = 0.012
			e.volumetric_fog_albedo = Color(0.75, 0.82, 0.85)
			e.volumetric_fog_length = 10.0
			e.volumetric_fog_ambient_inject = 0.1
	env.environment = e
	add_child(env)
	Jeu.reglages_changes.connect(_appliquer_luminosite)
	_appliquer_luminosite()
	_qualite_forcee = Qualite.choix_forces(OS.get_cmdline_args() + OS.get_cmdline_user_args())
	Jeu.reglages_changes.connect(_appliquer_qualite)
	_appliquer_qualite()


var _qualite_forcee := {}


## Qualité de l'image (v63) : rien n'est refait quand un autre réglage change.
func _appliquer_qualite() -> void:
	var choix := Qualite.choisir(Jeu.reglages, _qualite_forcee)
	if choix != _qualite_en_place:
		_qualite_en_place = choix
		Qualite.appliquer(choix, env.environment, get_viewport(), xr, Jeu.en_vr, Jeu.mobile)


var _qualite_en_place := {}


## Renfort de lumière par chapitre (v45, retour de Tibo : sous-sol et laboratoire trop sombres) :
## [exposition, lumière ambiante], multipliés au réglage Luminosité. Les lampes ne changent pas.
const RENFORT_LUMIERE := {4: [1.5, 2.2], 5: [1.4, 2.0], 7: [1.0, 1.5], 8: [1.5, 2.2], 9: [1.5, 2.2], 10: [1.0, 1.5]}


func _appliquer_luminosite() -> void:
	var l := float(Jeu.reglages["luminosite"])
	var r: Array = RENFORT_LUMIERE.get(chapitre_construit, [1.0, 1.0])
	env.environment.tonemap_exposure = 1.05 * l * float(r[0])
	env.environment.ambient_light_energy = 0.42 * l * float(r[1])


# --- Construction ------------------------------------------------------------------------

## Quel décor construire ? Celui du chapitre en cours dans la sauvegarde. Les captures montrent
## la chambre 17, sauf avec « --chapitre=2 ».
func _chapitre_a_construire(args: PackedStringArray) -> int:
	# « --chapitre=N » ne sert qu'aux tests et aux captures (qui n'écrivent jamais dans la vraie
	# sauvegarde) : dans le jeu, le décor suit toujours la partie (v24).
	if mode_test or dossier_captures != "":
		for a in args:
			if a.begins_with("--chapitre="):
				return clampi(int(a.substr(11)), 1, Perimetre.CHAPITRE)
	if Jeu.visite and not mode_test:
		return Jeu.visite_chapitre
	# La scène vient d'être rechargée : la partie en mémoire dit où l'on est.
	if Jeu.demarrage_direct or Jeu.reprise_directe:
		return Jeu.chapitre
	if mode_test or dossier_captures != "":
		return 1
	var ex := Jeu.examiner_sauvegarde()
	if ex["statut"] == "ok" or ex["statut"] == "precedente":
		return Jeu.chapitre_de(ex["donnees"])
	return 1


func _construire() -> void:
	var depart := Chambre.DEPART
	var cap := PI
	haut_parleur = AudioStreamPlayer3D.new()
	haut_parleur.bus = "Voix"
	haut_parleur.unit_size = 8.0
	haut_parleur.max_distance = 30.0
	if chapitre_construit == Pavillon.CHAPITRE:
		pavillon = Pavillon.new()
		pavillon.name = "Pavillon"
		# Les images et les parcours ne touchent ni à la partie, ni à la visite.
		var en_jeu := not mode_test and dossier_captures == "" and parcours <= 0.0
		pavillon.campagne = en_jeu and not Jeu.visite
		add_child(pavillon)
		Jeu.niveau = pavillon
		pavillon.fin_visite.connect(_fin_visite)
		pavillon.fin_chapitre.connect(_fin_pavillon)
		if en_jeu:
			pavillon.lire_cap = _cap_joueur
		if en_jeu and Jeu.visite:
			pavillon.enigmes.persistant = true
			visite_reprise = pavillon.enigmes.reprendre()
		depart = pavillon.depart
		cap = pavillon.cap_depart
		add_child(haut_parleur)
		haut_parleur.position = Pavillon.HAUT_PARLEUR
	elif chapitre_construit == CentreControle.CHAPITRE:
		controle = CentreControle.new()
		controle.name = "CentreControle"
		# Les images et les parcours ne touchent ni à la partie, ni à la visite.
		var en_jeu := not mode_test and dossier_captures == "" and parcours <= 0.0
		controle.campagne = en_jeu and not Jeu.visite
		add_child(controle)
		Jeu.niveau = controle
		controle.fin_visite.connect(_fin_visite)
		controle.fin_chapitre.connect(_fin_controle)
		if en_jeu:
			controle.lire_cap = _cap_joueur
		if en_jeu and Jeu.visite:
			controle.enigmes.persistant = true
			visite_reprise = controle.enigmes.reprendre()
		depart = controle.depart
		cap = controle.cap_depart
		add_child(haut_parleur)
		haut_parleur.position = CentreControle.HAUT_PARLEUR
	elif chapitre_construit == Perimetre.CHAPITRE:
		perimetre = Perimetre.new()
		perimetre.name = "Perimetre"
		# Les images et les parcours ne touchent ni à la partie, ni à la visite.
		var en_jeu := not mode_test and dossier_captures == "" and parcours <= 0.0
		perimetre.campagne = en_jeu and not Jeu.visite
		add_child(perimetre)
		Jeu.niveau = perimetre
		perimetre.fin_visite.connect(_fin_visite)
		perimetre.fin_chapitre.connect(_fin_perimetre)
		if en_jeu:
			perimetre.lire_cap = _cap_joueur
		if en_jeu and Jeu.visite:
			perimetre.enigmes.persistant = true
			visite_reprise = perimetre.enigmes.reprendre()
		depart = perimetre.depart
		cap = perimetre.cap_depart
		add_child(haut_parleur)
		haut_parleur.position = Perimetre.HAUT_PARLEUR
		# Le seul WorldEnvironment passe à l'aube.
		if env != null:
			Perimetre.regler_environnement(env.environment, Jeu.mobile)
	elif chapitre_construit == 7:
		cour = CourSilence.new()
		cour.name = "CourSilence"
		add_child(cour)
		Jeu.niveau = cour
		cour.fin_chapitre.connect(_fin_cour)
		depart = CourSilence.DEPART
		cap = CourSilence.CAP_DEPART
		add_child(haut_parleur)
		haut_parleur.position = CourSilence.HAUT_PARLEUR
		# Le seul WorldEnvironment passe au jour gris de l'extérieur.
		if env != null:
			CourSilence.regler_environnement(env.environment, Jeu.mobile)
	elif chapitre_construit == 6:
		sortie = SortieService.new()
		sortie.name = "SortieService"
		add_child(sortie)
		Jeu.niveau = sortie
		sortie.fin_chapitre.connect(_fin_sortie)
		depart = SortieService.DEPART
		cap = SortieService.CAP_DEPART
		add_child(haut_parleur)
		haut_parleur.position = SortieService.HAUT_PARLEUR
	elif chapitre_construit == 5:
		laboratoire = Laboratoire.new()
		laboratoire.name = "Laboratoire"
		add_child(laboratoire)
		Jeu.niveau = laboratoire
		depart = Laboratoire.DEPART
		cap = Laboratoire.CAP_DEPART
		laboratoire.fin_chapitre.connect(_fin_laboratoire)
		add_child(haut_parleur)
		haut_parleur.position = Laboratoire.HAUT_PARLEUR
	elif chapitre_construit == 4:
		sous_sol = SousSol.new()
		sous_sol.name = "SousSol"
		add_child(sous_sol)
		Jeu.niveau = sous_sol
		depart = SousSol.DEPART
		cap = SousSol.CAP_DEPART
		sous_sol.fin_chapitre.connect(_fin_sous_sol)
		add_child(haut_parleur)
		haut_parleur.position = SousSol.HAUT_PARLEUR
	elif chapitre_construit == 3:
		archives = Archives.new()
		archives.name = "ArchivesInterdites"
		add_child(archives)
		Jeu.niveau = archives
		depart = Archives.DEPART
		cap = Archives.CAP_DEPART
		archives.fin_chapitre.connect(_fin_archives)
		add_child(haut_parleur)
		haut_parleur.position = Archives.HAUT_PARLEUR
	elif chapitre_construit == 2:
		aile = Aile.new()
		aile.name = "AileAbandonnee"
		add_child(aile)
		Jeu.niveau = aile
		depart = Aile.DEPART
		cap = Aile.CAP_DEPART
		aile.fin_chapitre.connect(_fin_aile)
		add_child(haut_parleur)
		haut_parleur.position = Aile.HAUT_PARLEUR
	else:
		chambre = Chambre.new()
		chambre.name = "Chambre17"
		add_child(chambre)
		Jeu.niveau = chambre
		chambre.fin_chapitre.connect(_fin_chapitre)
		add_child(haut_parleur)
		haut_parleur.position = Vector3(2.8, 2.5, 4.72)
	# Les lampes du décor viennent d'être posées : leurs ombres suivent la qualité choisie.
	if not _qualite_en_place.is_empty():
		Qualite.regler_ombres(self, _qualite_en_place["ombres"], Jeu.mobile)
	menu = Menu.new(self)
	if Jeu.en_vr:
		var jv := JoueurVR.new()
		jv.name = "JoueurVR"
		jv.position_depart = depart
		jv.cap_depart = cap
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
		jp.placer(depart, cap)
		var ipc := InterfacePC.new(jp, menu, self)
		jp.interface = ipc
		add_child(ipc)
		joueur = jp
		interface = ipc
	if sous_sol != null or laboratoire != null or sortie != null or cour != null:
		_brancher_combat()
	if chapitre_construit >= 2:
		# L'aile abandonnée, les archives et le sous-sol : ni alerte de fin de chambre, ni malaises.
		return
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
	Jeu.demarrage_direct = false
	if Jeu.visite:
		_lancer_visite()
		return
	if not Jeu.reprise_directe:
		Musique.accueil()
	if Jeu.reprise_directe:
		# Changement de chapitre : la partie en mémoire continue dans le décor tout juste construit.
		Jeu.reprise_directe = false
		_reprendre()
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
			var ch_d := Jeu.chapitre_de(d)
			if ch_d == 2:
				texte = "Une partie est en cours dans l'aile abandonnée (chapitre 2)."
			elif ch_d >= 3:
				texte = "Une partie est en cours : chapitre %d, %s." % [ch_d, Jeu.NOMS_CHAPITRE[ch_d]]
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


## tout : vrai pour une nouvelle partie (la campagne repart de zéro), faux pour recommencer
## seulement le chapitre en cours.
func _nouvelle_partie(tout := true) -> void:
	_engager_depart(Jeu.candidat_nouvelle_partie() if tout else Jeu.candidat_recommencer())


## Écrit la partie qui commence (le candidat), puis seulement la lance. Tant que l'écriture
## n'a pas réussi, rien n'est changé : ni la partie en cours, ni le décor, ni les fichiers (v25).
func _engager_depart(candidat: Dictionary, sans_ecrire := false) -> void:
	# Depuis l'accueil, le décor construit est neuf : il sert tel quel s'il est du bon chapitre.
	# En cours de partie, il est toujours reconstruit.
	var decor_neuf: bool = not Jeu.session_ouverte and Jeu.chapitre_de(candidat) == chapitre_construit
	if sans_ecrire:
		Jeu.appliquer_candidat(candidat, decor_neuf)
	elif not Jeu.engager(candidat, decor_neuf):
		_echec_depart(candidat)
		return
	interface.fermer_ecran()
	if not decor_neuf:
		# Une seule écriture : la scène rechargée reprend la partie neuve déjà en mémoire.
		_reconstruire()
		return
	Musique.chapitre(chapitre_construit)
	Jeu.chrono_actif = true
	_bloquer(false)
	if chapitre_construit == 10:
		_lancer_intro_perimetre()
	elif chapitre_construit == 9:
		_lancer_intro_controle()
	elif chapitre_construit == 8:
		_lancer_intro_pavillon()
	elif chapitre_construit == 7:
		_lancer_intro_cour()
	elif chapitre_construit == 6:
		_lancer_intro_sortie()
	elif chapitre_construit == 5:
		_lancer_intro_labo()
	elif chapitre_construit == 4:
		_lancer_intro_sous_sol()
	elif chapitre_construit == 3:
		_lancer_intro_archives()
	elif chapitre_construit == 2:
		_lancer_intro_aile()
	else:
		_lancer_intro()


func _echec_depart(candidat: Dictionary) -> void:
	var choix := [["Réessayer", func(): _engager_depart(candidat)]]
	var texte := "La partie neuve n'a pas pu être écrite. Rien n'a été changé : la partie en cours et sa sauvegarde sont intactes."
	if not Jeu.session_ouverte and Jeu.examiner_sauvegarde()["statut"] == "aucune":
		# Première partie et rien à perdre : on peut jouer, la sauvegarde sera retentée en jeu.
		texte = "La sauvegarde n'a pas pu être écrite. Tu peux jouer quand même : le jeu réessaiera de sauvegarder à chaque étape."
		choix.append(["Jouer sans sauvegarde pour l'instant", func(): _engager_depart(candidat, true)])
		choix.append(["Quitter", func(): quitter()])
	else:
		choix.append(["Annuler", func(): _revenir()])
	interface.ouvrir_ecran("Sauvegarde impossible", texte, choix)
	interface.regler_fondu(0.85)


## Ferme un écran d'erreur et revient là où l'on était : l'accueil, l'écran de fin ou le jeu.
func _revenir() -> void:
	if not Jeu.session_ouverte:
		_demarrer()
	elif _fin and chapitre_construit == 10 and Jeu.a("chapitre_11"):
		_ecran_fin_perimetre()
	elif _fin and chapitre_construit == 9 and Jeu.a("chapitre_10"):
		_ecran_fin_controle()
	elif _fin and chapitre_construit == 8 and Jeu.a("chapitre_9"):
		_ecran_fin_pavillon()
	elif _fin and chapitre_construit == 7 and Jeu.a("chapitre_8"):
		_ecran_fin_cour()
	elif _fin and chapitre_construit == 6 and Jeu.a("chapitre_7"):
		_ecran_fin_sortie()
	elif _fin and chapitre_construit == 5 and Jeu.a("chapitre_6"):
		_ecran_fin_laboratoire()
	elif _fin and chapitre_construit == 4 and Jeu.a("chapitre_5"):
		_ecran_fin_sous_sol()
	elif _fin and chapitre_construit == 3 and Jeu.a("chapitre_4"):
		_ecran_fin_archives()
	elif _fin and chapitre_construit == 2 and Jeu.a("chapitre_3"):
		_ecran_fin_aile()
	elif _fin and chapitre_construit == 1 and Jeu.a("chapitre_2"):
		_ecran_fin()
	else:
		interface.fermer_ecran()
		interface.regler_fondu(0.0)


func _continuer(d: Dictionary) -> void:
	Jeu.appliquer_donnees(d)
	if Jeu.chapitre != chapitre_construit:
		# La sauvegarde relue n'est pas dans le chapitre construit (copie précédente utilisée).
		_reconstruire()
		return
	_reprendre()


## Recharge la scène pour construire le décor du chapitre en cours ; la partie en mémoire continue.
func _reconstruire() -> void:
	# Aucun son ponctuel de l'ancien décor ne passe par-dessus le nouveau (v25).
	Sons.arreter_ponctuels()
	Musique.arreter(0.6)
	Jeu.en_pause = false
	Jeu.reprise_directe = true
	_recharger()


func _recharger() -> void:
	get_tree().reload_current_scene()


func _fermer_jeu() -> void:
	get_tree().quit()


## Place le joueur (en VR, avant que le casque soit suivi, change son point de départ).
func _placer_joueur(pos: Vector3, cap: float) -> void:
	if joueur is JoueurVR and not (joueur as JoueurVR).est_place():
		(joueur as JoueurVR).position_depart = pos
		(joueur as JoueurVR).cap_depart = cap
	elif joueur != null and joueur.has_method("placer"):
		joueur.placer(pos, cap)


## La partie en mémoire (Jeu) reprend dans le décor construit.
func _reprendre() -> void:
	interface.fermer_ecran()
	# Un chapitre déjà fini affiche son rapport juste après : rapport() prend alors le relais.
	Musique.chapitre(chapitre_construit)
	if chapitre_construit == 10:
		perimetre.restaurer_etat()
		_placer_joueur(perimetre.depart, perimetre.cap_depart)
		Jeu.chrono_actif = true
		_bloquer(false)
		if Jeu.a("chapitre_11"):
			_fin = true
			interface.regler_fondu(1.0)
			_ecran_fin_perimetre()
			return
		if Jeu.intro_terminee:
			interface.fondre(1.0, 0.0, 2.0)
			Jeu.dire(Jeu.objectif(), 5.0)
		else:
			_lancer_intro_perimetre()
		return
	if chapitre_construit == 9:
		controle.restaurer_etat()
		_placer_joueur(controle.depart, controle.cap_depart)
		Jeu.chrono_actif = true
		_bloquer(false)
		if Jeu.a("chapitre_10"):
			_fin = true
			interface.regler_fondu(1.0)
			_ecran_fin_controle()
			return
		if Jeu.intro_terminee:
			interface.fondre(1.0, 0.0, 2.0)
			Jeu.dire(Jeu.objectif(), 5.0)
		else:
			_lancer_intro_controle()
		return
	if chapitre_construit == 8:
		pavillon.restaurer_etat()
		_placer_joueur(pavillon.depart, pavillon.cap_depart)
		Jeu.chrono_actif = true
		_bloquer(false)
		if Jeu.a("chapitre_9"):
			_fin = true
			interface.regler_fondu(1.0)
			_ecran_fin_pavillon()
			return
		if Jeu.intro_terminee:
			interface.fondre(1.0, 0.0, 2.0)
			Jeu.dire(Jeu.objectif(), 5.0)
		else:
			_lancer_intro_pavillon()
		return
	if chapitre_construit == 7:
		cour.restaurer_etat()
		var ancre7: Array = cour.ancre_reprise(Jeu.point_controle)
		_placer_joueur(ancre7[0], ancre7[1])
		Jeu.chrono_actif = true
		_bloquer(false)
		if Jeu.a("chapitre_8"):
			_fin = true
			interface.regler_fondu(1.0)
			_ecran_fin_cour()
			return
		if Jeu.intro_terminee:
			interface.fondre(1.0, 0.0, 2.0)
			Jeu.dire(Jeu.objectif(), 5.0)
		else:
			_lancer_intro_cour()
		return
	if chapitre_construit == 6:
		sortie.restaurer_etat()
		var ancre6: Array = sortie.ancre_reprise(Jeu.point_controle)
		_placer_joueur(ancre6[0], ancre6[1])
		Jeu.chrono_actif = true
		_bloquer(false)
		if Jeu.a("chapitre_7"):
			_fin = true
			interface.regler_fondu(1.0)
			_ecran_fin_sortie()
			return
		if Jeu.intro_terminee:
			interface.fondre(1.0, 0.0, 2.0)
			Jeu.dire(Jeu.objectif(), 5.0)
		else:
			_lancer_intro_sortie()
		return
	if chapitre_construit == 5:
		laboratoire.restaurer_etat()
		var ancre5: Array = laboratoire.ancre_reprise(Jeu.point_controle)
		_placer_joueur(ancre5[0], ancre5[1])
		Jeu.chrono_actif = true
		_bloquer(false)
		if Jeu.a("chapitre_6"):
			_fin = true
			interface.regler_fondu(1.0)
			_ecran_fin_laboratoire()
			return
		if Jeu.intro_terminee:
			interface.fondre(1.0, 0.0, 2.0)
			Jeu.dire(Jeu.objectif(), 5.0)
		else:
			_lancer_intro_labo()
		return
	if chapitre_construit == 4:
		sous_sol.restaurer_etat()
		# v33 : reprise au dernier point de reprise débloqué (l'entrée sinon).
		var ancre: Array = sous_sol.ancre_reprise(Jeu.point_controle)
		_placer_joueur(ancre[0], ancre[1])
		Jeu.chrono_actif = true
		_bloquer(false)
		if Jeu.a("chapitre_5"):
			_fin = true
			interface.regler_fondu(1.0)
			_ecran_fin_sous_sol()
			return
		if Jeu.intro_terminee:
			interface.fondre(1.0, 0.0, 2.0)
			Jeu.dire(Jeu.objectif(), 4.0)
		else:
			_lancer_intro_sous_sol()
		return
	if chapitre_construit == 3:
		archives.restaurer_etat()
		Jeu.chrono_actif = true
		_bloquer(false)
		if Jeu.a("chapitre_4"):
			_fin = true
			interface.regler_fondu(1.0)
			_ecran_fin_archives()
			return
		if Jeu.intro_terminee:
			interface.fondre(1.0, 0.0, 2.0)
			Jeu.dire(Jeu.objectif(), 4.0)
		else:
			_lancer_intro_archives()
		return
	if chapitre_construit == 2:
		aile.restaurer_etat()
		Jeu.chrono_actif = true
		_bloquer(false)
		if Jeu.a("chapitre_3"):
			_fin = true
			interface.regler_fondu(1.0)
			_ecran_fin_aile()
			return
		if Jeu.intro_terminee:
			interface.fondre(1.0, 0.0, 2.0)
			Jeu.dire(Jeu.objectif(), 3.0)
		else:
			_lancer_intro_aile()
		return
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


## Arrivée dans l'aile abandonnée : le loquet de la porte latérale claque, puis le haut-parleur
## remarque la présence du patient 17.
func _lancer_intro_aile() -> void:
	_intro_active = true
	_intro_t0 = Jeu.temps()
	_intro_etape = 0
	interface.fondre(1.0, 0.0, 4.0)


## Arrivée dans les archives : l'image revient, une imprimante finit son travail à la réception.
func _lancer_intro_archives() -> void:
	_intro_active = true
	_intro_t0 = Jeu.temps()
	_intro_etape = 0
	interface.fondre(1.0, 0.0, 4.0)


## Arrivée au sous-sol : les portes de l'ascenseur s'ouvrent, puis l'interphone de l'entrée.
## Pas de déplacement forcé : le joueur est déjà sur le palier, l'image revient doucement.
func _lancer_intro_sous_sol() -> void:
	_intro_active = true
	_intro_t0 = Jeu.temps()
	_intro_etape = 0
	interface.fondre(1.0, 0.0, 4.0)
	if sous_sol != null:
		sous_sol.ouvrir_ascenseur(false)


## Arrivée au laboratoire (v39) : le joueur est dans le sas reproduit, la porte du sous-sol
## fermée derrière lui ; la porte blindée s'ouvre devant, puis la voix du sas (sous-titre).
func _lancer_intro_labo() -> void:
	_intro_active = true
	_intro_t0 = Jeu.temps()
	_intro_etape = 0
	interface.fondre(1.0, 0.0, 4.0)
	if laboratoire != null:
		laboratoire.regler_blindee(false, false)


func _intro_labo(t: float) -> void:
	match _intro_etape:
		0:
			if t > 2.0:
				if laboratoire != null:
					laboratoire.regler_blindee(true, true)
				_intro_etape = 1
		1:
			# V51, 0,8 s après le début de l'ouverture : sous-titre seul (pas encore de voix).
			if t > 2.8:
				Sons.jouer("sfx_gresillement", haut_parleur.global_position, -10.0)
				Jeu.afficher_sous_titre(Fin.INTRO_LABO, 6.0)
				_intro_fin_labo = t + 6.5
				_intro_etape = 2
		2:
			if t > _intro_fin_labo:
				Jeu.dire(Jeu.objectif(), 6.0)
				_intro_active = false
				Jeu.intro_terminee = true
				Jeu.demander_sauvegarde()


## Arrivée à la sortie de service (v46) : le joueur est dans le sas reproduit du laboratoire, la
## porte du laboratoire fermée derrière lui ; la porte de service s'ouvre devant (2 s, le passage
## se libère quand elle est assez ouverte, la caméra ne bouge pas), puis V61 en sous-titre.
func _lancer_intro_sortie() -> void:
	_intro_active = true
	_intro_t0 = Jeu.temps()
	_intro_etape = 0
	interface.fondre(1.0, 0.0, 4.0)


## Arrivée dans la cour (v52) : le joueur est dans le sas de la cour, tel qu'il l'a laissé à la fin
## du chapitre 6 ; la porte de l'atelier est condamnée derrière lui. Rien ne s'ouvre tout seul :
## la commande OUVRIR du pupitre ouvre la porte de service (E49). Aucun déplacement de caméra.
func _lancer_intro_cour() -> void:
	_intro_active = true
	_intro_t0 = Jeu.temps()
	_intro_etape = 0
	interface.fondre(1.0, 0.0, 3.0)


func _intro_cour(t: float) -> void:
	match _intro_etape:
		0:
			if t > 1.5:
				Sons.jouer("sfx_gresillement", haut_parleur.global_position, -14.0)
				Jeu.afficher_sous_titre(Fin.INTRO_COUR, 5.0)
				_intro_fin_cour = t + 5.5
				_intro_etape = 1
		1:
			if t > _intro_fin_cour:
				Jeu.dire(Jeu.objectif(), 6.0)
				_intro_active = false
				Jeu.intro_terminee = true
				Jeu.demander_sauvegarde()


## Arrivée au chapitre 10 (v80) : dans le dernier sas du centre de contrôle, la porte du dehors fermée.
func _lancer_intro_perimetre() -> void:
	_intro_active = true
	_intro_t0 = Jeu.temps()
	_intro_etape = 0
	interface.fondre(1.0, 0.0, 3.0)


func _intro_perimetre(t: float) -> void:
	match _intro_etape:
		0:
			if t > 1.5:
				Jeu.afficher_sous_titre(Fin.INTRO_CHAPITRE_10, 5.0)
				_intro_fin_perimetre = t + 5.5
				_intro_etape = 1
		1:
			if t > _intro_fin_perimetre:
				Jeu.dire(Jeu.objectif(), 6.0)
				_intro_active = false
				Jeu.intro_terminee = true
				Jeu.demander_sauvegarde()


## Arrivée au centre de contrôle (v76) : dans le sas du pavillon, tel qu'on l'a laissé.
func _lancer_intro_controle() -> void:
	_intro_active = true
	_intro_t0 = Jeu.temps()
	_intro_etape = 0
	interface.fondre(1.0, 0.0, 3.0)


func _intro_controle(t: float) -> void:
	match _intro_etape:
		0:
			if t > 1.5:
				Jeu.afficher_sous_titre(Fin.INTRO_CHAPITRE_9, 5.0)
				_intro_fin_controle = t + 5.5
				_intro_etape = 1
		1:
			if t > _intro_fin_controle:
				Jeu.dire(Jeu.objectif(), 6.0)
				_intro_active = false
				Jeu.intro_terminee = true
				Jeu.demander_sauvegarde()


## Arrivée au pavillon (v71) : dans le sas, tel qu'on l'a laissé à la fin de la cour. Rien ne s'ouvre
## tout seul, aucun déplacement de caméra.
func _lancer_intro_pavillon() -> void:
	_intro_active = true
	_intro_t0 = Jeu.temps()
	_intro_etape = 0
	interface.fondre(1.0, 0.0, 3.0)


func _intro_pavillon(t: float) -> void:
	match _intro_etape:
		0:
			if t > 1.5:
				Jeu.afficher_sous_titre(Fin.INTRO_PAVILLON, 5.0)
				_intro_fin_pavillon = t + 5.5
				_intro_etape = 1
		1:
			if t > _intro_fin_pavillon:
				Jeu.dire(Jeu.objectif(), 6.0)
				_intro_active = false
				Jeu.intro_terminee = true
				Jeu.demander_sauvegarde()


func _intro_sortie(t: float) -> void:
	match _intro_etape:
		0:
			if t > 2.0:
				if sortie != null:
					sortie.ouvrir_service(true)
				_intro_etape = 1
		1:
			if t > 2.8:
				Sons.jouer("sfx_gresillement", haut_parleur.global_position, -10.0)
				Jeu.afficher_sous_titre(Fin.INTRO_SORTIE, 7.0)
				_intro_fin_sortie = t + 7.5
				_intro_etape = 2
		2:
			if t > _intro_fin_sortie:
				Jeu.dire(Jeu.objectif(), 6.0)
				_intro_active = false
				Jeu.intro_terminee = true
				Jeu.demander_sauvegarde()


func _intro_sous_sol(t: float) -> void:
	match _intro_etape:
		0:
			if t > 2.5:
				if sous_sol != null:
					sous_sol.ouvrir_ascenseur(true)
				Jeu.afficher_sous_titre(Fin.INTRO_SOUS_SOL, 3.5)
				_intro_etape = 1
		1:
			if t > 7.0:
				# L'interphone de l'entrée (V41) : sous-titre seul en v31, la voix viendra en v34.
				Sons.jouer("sfx_gresillement", haut_parleur.global_position, -10.0)
				Jeu.afficher_sous_titre(SousSol.ANNONCE, 7.0)
				_intro_fin_sous_sol = t + 7.5
				_intro_etape = 2
		2:
			if t > _intro_fin_sous_sol:
				Jeu.dire(Jeu.objectif(), 5.0)
				_intro_active = false
				Jeu.intro_terminee = true
				Jeu.demander_sauvegarde()


func _intro_archives(t: float) -> void:
	match _intro_etape:
		0:
			if t > 3.0:
				Sons.jouer("sfx_imprimante", Vector3(23.1, 0.9, 1.8), -2.0)
				Jeu.afficher_sous_titre(Fin.INTRO_ARCHIVES, 4.0)
				_intro_etape = 1
		1:
			if t > 7.5:
				# L'annonce du haut-parleur (v28) : facultative, elle ne bloque rien.
				var duree := 7.0
				var flux := Sons.flux("voix_archives_intro")
				if flux != null:
					haut_parleur.stream = flux
					haut_parleur.play()
					duree = flux.get_length()
				Jeu.afficher_sous_titre(Archives.ANNONCE, duree)
				_intro_fin_archives = t + duree + 0.5
				_intro_etape = 2
		2:
			if t > _intro_fin_archives:
				Jeu.dire(Jeu.objectif(), 5.0)
				_intro_active = false
				Jeu.intro_terminee = true
				Jeu.demander_sauvegarde()


func _intro_aile(t: float) -> void:
	match _intro_etape:
		0:
			if t > 3.5:
				aile.signaler_porte_laterale()
				Jeu.afficher_sous_titre("[Un loquet claque dans le mur de droite]", 3.0)
				_intro_etape = 1
		1:
			if t > 8.0:
				Sons.jouer("sfx_gresillement", haut_parleur.global_position, -10.0)
				var flux := Sons.flux("voix_aile")
				var duree := 11.0
				if flux != null:
					haut_parleur.stream = flux
					haut_parleur.play()
					duree = flux.get_length() + 0.5
				Jeu.afficher_sous_titre(Aile.ANNONCE, duree)
				_intro_fin_aile = t + duree + 0.5
				_intro_etape = 2
		2:
			if t > _intro_fin_aile:
				_intro_active = false
				Jeu.intro_terminee = true
				Jeu.demander_sauvegarde()


func _process(_delta: float) -> void:
	if not _intro_active:
		return
	var t := Jeu.temps() - _intro_t0
	if chapitre_construit == 10:
		_intro_perimetre(t)
		return
	if chapitre_construit == 9:
		_intro_controle(t)
		return
	if chapitre_construit == 8:
		_intro_pavillon(t)
		return
	if chapitre_construit == 7:
		_intro_cour(t)
		return
	if chapitre_construit == 6:
		_intro_sortie(t)
		return
	if chapitre_construit == 5:
		_intro_labo(t)
		return
	if chapitre_construit == 4:
		_intro_sous_sol(t)
		return
	if chapitre_construit == 3:
		_intro_archives(t)
		return
	if chapitre_construit == 2:
		_intro_aile(t)
		return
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
	Musique.arreter(3.0)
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
	Musique.rapport()
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE, Fin.TEXTE,
		[["Rejouer la chambre 17", func(): recommencer()], [Fin.BOUTON_AILE, func(): _proposer_aile()], ["Quitter", func(): quitter()]], false, Fin.entrees_rapport())
	# Le décor revient dans la pénombre derrière le rapport (comme sur l'écran d'accueil).
	interface.fondre(1.0, 0.82, 2.0)


## Fin du chapitre 2 : le joueur est entré dans les archives. La voix annonce la recherche du
## dossier, une imprimante démarre, puis l'image fond au noir et le rapport d'exploration s'affiche.
func _fin_aile() -> void:
	if _fin:
		return
	_fin = true
	Musique.arreter(3.0)
	if _intro_active:
		_intro_active = false
		Jeu.intro_terminee = true
	haut_parleur.stop()
	haut_parleur.position = Vector3(Aile.GRILLE.x + 1.0, 2.45, Aile.GRILLE.z)
	var duree := 6.0
	var flux := Sons.flux("voix_archives")
	if flux != null:
		duree = flux.get_length()
	var tw := create_tween()
	tw.tween_interval(0.8)
	tw.tween_callback(func():
		if flux != null:
			haut_parleur.stream = flux
			haut_parleur.play()
		Jeu.afficher_sous_titre(Fin.ANNONCE_ARCHIVES, duree))
	tw.tween_interval(duree + 0.4)
	tw.tween_callback(func():
		Sons.jouer("sfx_imprimante", Vector3(Aile.GRILLE.x + 1.6, 1.0, Aile.GRILLE.z), -4.0)
		Jeu.afficher_sous_titre(Fin.IMPRIMANTE, 4.5))
	tw.tween_interval(4.2)
	tw.tween_callback(func():
		_bloquer(true)
		interface.fondre(0.0, 1.0, Fin.DUREE_FONDU))
	tw.tween_interval(Fin.DUREE_FONDU + 0.3)
	tw.tween_callback(_ecran_fin_aile)


## Écran « Chapitre 2 terminé » avec le rapport d'exploration du secteur B.
func _ecran_fin_aile() -> void:
	_bloquer(true)
	Musique.rapport()
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE_2, Fin.TEXTE_2,
		[["Rejouer l'aile abandonnée", func(): recommencer()], [Fin.BOUTON_ARCHIVES, func(): _proposer_archives()], ["Revenir à la chambre 17", func(): aller_au_chapitre(1)], ["Quitter", func(): quitter()]], false, Fin.entrees_rapport())
	interface.fondre(1.0, 0.82, 2.0)


## Fin du chapitre 3 : le joueur est entré dans le vestibule du niveau -1. Une annonce, la note
## laissée sur la porte du fond, puis l'image fond au noir et le rapport de consultation s'affiche.
func _fin_archives() -> void:
	if _fin:
		return
	_fin = true
	Musique.arreter(3.0)
	if _intro_active:
		_intro_active = false
		Jeu.intro_terminee = true
	haut_parleur.stop()
	haut_parleur.position = Vector3(33.9, 2.45, 10.7)
	var duree := 6.0
	var flux := Sons.flux("voix_niveau_moins1")
	if flux != null:
		duree = flux.get_length()
	var tw := create_tween()
	tw.tween_interval(0.8)
	tw.tween_callback(func():
		if flux != null:
			haut_parleur.stream = flux
			haut_parleur.play()
		Jeu.afficher_sous_titre(Fin.ANNONCE_NIVEAU, duree))
	tw.tween_interval(duree + 0.4)
	tw.tween_callback(func(): Jeu.afficher_sous_titre(Fin.NOTE_VESTIBULE, 6.0))
	tw.tween_interval(6.2)
	tw.tween_callback(func():
		_bloquer(true)
		interface.fondre(0.0, 1.0, Fin.DUREE_FONDU))
	tw.tween_interval(Fin.DUREE_FONDU + 0.3)
	tw.tween_callback(_ecran_fin_archives)


## Écran « Chapitre 3 terminé » avec le rapport de consultation des archives.
func _ecran_fin_archives() -> void:
	_bloquer(true)
	Musique.rapport()
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE_3, Fin.TEXTE_3,
		[["Rejouer les archives", func(): recommencer()], [Fin.BOUTON_SOUS_SOL, func(): _proposer_sous_sol()], ["Revenir à l'aile abandonnée", func(): aller_au_chapitre(2)], ["Revenir à la chambre 17", func(): aller_au_chapitre(1)], ["Quitter", func(): quitter()]], false, Fin.entrees_rapport())
	interface.fondre(1.0, 0.82, 2.0)


## Fin du chapitre 4 : le joueur a franchi le sas du laboratoire (pas encore possible en v31 :
## la porte du sas reste fermée tant que les énigmes n'existent pas).
func _fin_sous_sol() -> void:
	if _fin:
		return
	_fin = true
	Musique.arreter(3.0)
	if _intro_active:
		_intro_active = false
		Jeu.intro_terminee = true
	haut_parleur.stop()
	var tw := create_tween()
	tw.tween_interval(0.8)
	# La note trouvée dans le sas (N45), en sous-titre, avant le fondu.
	tw.tween_callback(func(): Jeu.afficher_sous_titre(EnigmesSousSol.TEXTE_N45, 6.0))
	tw.tween_interval(6.2)
	tw.tween_callback(func():
		_bloquer(true)
		interface.fondre(0.0, 1.0, Fin.DUREE_FONDU))
	tw.tween_interval(Fin.DUREE_FONDU + 0.3)
	tw.tween_callback(_ecran_fin_sous_sol)


## Écran « Chapitre 4 terminé » : rejouer, revenir aux chapitres ouverts, quitter.
func _ecran_fin_sous_sol() -> void:
	_bloquer(true)
	Musique.rapport()
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE_4, Fin.TEXTE_4,
		[["Rejouer le sous-sol", func(): recommencer()], [Fin.BOUTON_LABO, func(): _proposer_labo()], ["Revenir aux archives", func(): aller_au_chapitre(3)], ["Revenir à l'aile abandonnée", func(): aller_au_chapitre(2)], ["Revenir à la chambre 17", func(): aller_au_chapitre(1)], ["Quitter", func(): quitter()]], false, Fin.entrees_rapport())
	interface.fondre(1.0, 0.82, 2.0)


# --- Combat fictif du sous-sol (v34) ----------------------------------------------------

var _defaite := false


func _brancher_combat() -> void:
	# v41 : le laboratoire a le même combat fictif que le sous-sol.
	# v49 : la sortie de service aussi (le Veilleur G-61) ; v54 : la cour (D-71 et G-71).
	var c: CombatManager = sous_sol.combat if sous_sol != null else (laboratoire.combat if laboratoire != null else (sortie.combat if sortie != null else cour.combat))
	c.vr = Jeu.en_vr
	c.fn_actif = func() -> bool: return not _fin and not _defaite and Interaction.monde_actif(joueur, interface)
	c.fn_defense = func() -> bool: return joueur != null and joueur.has_method("defense_active") and joueur.defense_active()
	c.defaite.connect(_defaite_sous_sol)
	c.touche.connect(_retour_touche)
	c.coup_porte.connect(_retour_coup_porte)


## Un coup de bâton accepté (v35) : une vibration courte sur la main qui tient le bâton.
func _retour_coup_porte(_id: String) -> void:
	if joueur is JoueurVR:
		for m in [(joueur as JoueurVR).main_g, (joueur as JoueurVR).main_d]:
			if m != null and m.tenu != null and m.tenu.id_objet in ["O41", "O51", "O61", "O71"]:
				m.vibrer(0.7, 0.06)
				return
	else:
		Manette.vibrer(0.5, 0.08)


## Un coup reçu ou paré se sent : vibration (manette ou mains), jamais de caméra qui bouge.
func _retour_touche(_degats: float, pare: bool) -> void:
	var force := 0.25 if pare else 0.6
	if joueur is JoueurVR:
		for m in [(joueur as JoueurVR).main_g, (joueur as JoueurVR).main_d]:
			if m != null:
				m.vibrer(force, 0.12)
	else:
		Manette.vibrer(force, 0.15)


## Santé à zéro : tout s'arrête, fondu, puis le choix de reprendre (jamais de partie perdue).
func _defaite_sous_sol() -> void:
	if _fin or _defaite:
		return
	_defaite = true
	Musique.defaite()
	if sous_sol != null:
		sous_sol.arreter_narration()
	elif laboratoire != null:
		laboratoire.arreter_narration()
	elif sortie != null:
		sortie.arreter_narration()
	elif cour != null:
		cour.arreter_narration()
	_bloquer(true)
	interface.fermer_menu()
	interface.fondre(0.0, 1.0, 1.2)
	var tw := create_tween()
	tw.tween_interval(1.3)
	tw.tween_callback(_ecran_defaite)


func _ecran_defaite() -> void:
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE_DEFAITE, Fin.TEXTE_DEFAITE,
		[[Fin.BOUTON_REPRENDRE, func(): reprendre_apres_defaite(false)],
		[Fin.BOUTON_EXPLORATION, func(): reprendre_apres_defaite(true)],
		["Quitter", func(): quitter()]])


## Reprise après une défaite : la partie en mémoire (progression durable) est écrite si possible,
## puis le décor est reconstruit ; la rencontre non résolue repart de zéro, la santé est pleine.
func reprendre_apres_defaite(exploration: bool) -> void:
	if exploration:
		Jeu.regler("difficulte", "exploration")
	# v41 : au laboratoire, les salles des rencontres non résolues repartent en APRÈS.
	if laboratoire != null:
		laboratoire.preparer_reprise()
	var ecrit := Jeu.sauvegarder()
	Jeu.appliquer_donnees(Jeu.contenu_fichier())
	if not ecrit:
		Jeu.dire(Fin.TEXTE_DEFAITE_SANS_ECRITURE, 6.0)
	_reconstruire()


## Fin du chapitre 6, fin de l'acte I (v47) : V69 puis N69 en sous-titres, le fondu et le rapport.
## Aucune cinématique automatique, aucun déplacement de caméra.
func _fin_sortie() -> void:
	if _fin:
		return
	_fin = true
	Musique.arreter(3.0)
	if _intro_active:
		_intro_active = false
		Jeu.intro_terminee = true
	haut_parleur.stop()
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_callback(func():
		Sons.jouer("sfx_gresillement", haut_parleur.global_position, -12.0)
		Jeu.afficher_sous_titre(EnigmesSortie.V69, 4.5))
	tw.tween_interval(4.8)
	tw.tween_callback(func(): Jeu.afficher_sous_titre(EnigmesSortie.TEXTE_N69, 6.0))
	tw.tween_interval(6.2)
	tw.tween_callback(func():
		_bloquer(true)
		interface.fondre(0.0, 1.0, Fin.DUREE_FONDU))
	tw.tween_interval(Fin.DUREE_FONDU + 0.3)
	tw.tween_callback(_ecran_fin_sortie)


## Écran « Acte I terminé — La cour du silence » : rejouer, continuer vers la cour (v52), revenir
## aux chapitres ouverts, quitter.
func _ecran_fin_sortie() -> void:
	_bloquer(true)
	Musique.rapport()
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE_6, Fin.TEXTE_6,
		[["Rejouer la sortie de service", func(): recommencer()], [Fin.BOUTON_COUR, func(): _proposer_cour()], ["Revenir au laboratoire", func(): aller_au_chapitre(5)], ["Revenir au sous-sol", func(): aller_au_chapitre(4)], ["Revenir aux archives", func(): aller_au_chapitre(3)], ["Revenir à l'aile abandonnée", func(): aller_au_chapitre(2)], ["Revenir à la chambre 17", func(): aller_au_chapitre(1)], ["Quitter", func(): quitter()]], false, Fin.entrees_rapport())
	interface.fondre(1.0, 0.82, 2.0)


## Avant le chapitre 7 (v52) : la sortie de service et son rapport sont gardés ; la priorité choisie
## au chapitre 6 est figée à cette première entrée.
func _proposer_cour() -> void:
	interface.ouvrir_ecran(Fin.TITRE_COUR, Fin.TEXTE_COUR,
		[["Sortir dans la cour", func(): aller_au_chapitre(7)], ["Retour au rapport de sortie", func(): _ecran_fin_sortie()]])


## Fin du chapitre 7 (v52 : jamais atteinte sans les énigmes de la v53) : N79 en sous-titre, le
## fondu et le rapport.
func _fin_cour() -> void:
	if _fin:
		return
	_fin = true
	Musique.arreter(3.0)
	if _intro_active:
		_intro_active = false
		Jeu.intro_terminee = true
	haut_parleur.stop()
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_callback(func(): Jeu.afficher_sous_titre("T-06 : " + CourSilence.TEXTE_N79, 6.0))
	tw.tween_interval(6.2)
	tw.tween_callback(func():
		_bloquer(true)
		interface.fondre(0.0, 1.0, Fin.DUREE_FONDU))
	tw.tween_interval(Fin.DUREE_FONDU + 0.3)
	tw.tween_callback(_ecran_fin_cour)


## Écran « Chapitre 7 terminé » : rejouer, continuer vers le pavillon (v71), revenir aux chapitres
## ouverts, quitter.
func _ecran_fin_cour() -> void:
	_bloquer(true)
	Musique.rapport()
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE_7, Fin.TEXTE_7,
		[["Rejouer la cour", func(): recommencer()], [Fin.BOUTON_PAVILLON, func(): _proposer_pavillon()], [Fin.BOUTON_AUTRE, func(): _choisir_chapitre(_ecran_fin_cour)], ["Quitter", func(): quitter()]], false, Fin.entrees_rapport())
	interface.fondre(1.0, 0.82, 2.0)


## Avant le chapitre 8 (v71) : la cour et son rapport sont gardés. Le choix de l'acte I est déjà figé.
func _proposer_pavillon() -> void:
	interface.ouvrir_ecran(Fin.TITRE_PAVILLON, Fin.TEXTE_PAVILLON,
		[["Entrer dans le pavillon", func(): aller_au_chapitre(8)], ["Retour au rapport de passage", func(): _ecran_fin_cour()]])


## Les autres chapitres ouverts, sur leur propre écran (v71) : la liste était trop longue sous le rapport.
func _choisir_chapitre(retour: Callable) -> void:
	var choix := []
	for n in range(Jeu.chapitre_ouvert, 0, -1):
		if n != Jeu.chapitre:
			choix.append(["%d. %s" % [n, str(Jeu.NOMS_CHAPITRE[n]).left(1).to_upper() + str(Jeu.NOMS_CHAPITRE[n]).substr(1)], func(): aller_au_chapitre(n)])
	choix.append(["Retour au rapport", func(): retour.call()])
	interface.ouvrir_ecran(Fin.TITRE_AUTRE, Fin.TEXTE_AUTRE, choix)


## Fin du chapitre 8 (v71) : le rapport est déjà figé et la partie écrite ; un fondu, puis le rapport.
func _fin_pavillon() -> void:
	if _fin:
		return
	_fin = true
	Musique.arreter(2.0)
	if _intro_active:
		_intro_active = false
		Jeu.intro_terminee = true
	_bloquer(true)
	interface.fermer_menu()
	interface.fondre(0.0, 1.0, Fin.DUREE_FONDU)
	var tw := create_tween()
	tw.tween_interval(Fin.DUREE_FONDU + 0.3)
	tw.tween_callback(_ecran_fin_pavillon)


## Écran « Chapitre 8 terminé » : rejouer, continuer vers le centre de contrôle (v76), revenir, quitter.
func _ecran_fin_pavillon() -> void:
	_bloquer(true)
	Musique.rapport()
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE_8, Fin.TEXTE_8,
		[["Rejouer le pavillon", func(): recommencer()], [Fin.BOUTON_CONTROLE, func(): _proposer_controle()], [Fin.BOUTON_AUTRE, func(): _choisir_chapitre(_ecran_fin_pavillon)], ["Quitter", func(): quitter()]], false, Fin.entrees_rapport())
	interface.fondre(1.0, 0.82, 2.0)


## Avant le chapitre 9 (v76) : le pavillon et son rapport sont gardés.
func _proposer_controle() -> void:
	interface.ouvrir_ecran(Fin.TITRE_CONTROLE, Fin.TEXTE_CONTROLE,
		[["Entrer dans le centre de contrôle", func(): aller_au_chapitre(9)], ["Retour au rapport de réadaptation", func(): _ecran_fin_pavillon()]])


## Fin du chapitre 9 (v76) : le rapport est déjà figé et la partie écrite ; un fondu, puis le rapport.
func _fin_controle() -> void:
	if _fin:
		return
	_fin = true
	Musique.arreter(2.0)
	if _intro_active:
		_intro_active = false
		Jeu.intro_terminee = true
	_bloquer(true)
	interface.fermer_menu()
	interface.fondre(0.0, 1.0, Fin.DUREE_FONDU)
	var tw := create_tween()
	tw.tween_interval(Fin.DUREE_FONDU + 0.3)
	tw.tween_callback(_ecran_fin_controle)


## Écran « Chapitre 9 terminé » : rejouer, continuer dehors (v80), revenir, quitter.
func _ecran_fin_controle() -> void:
	_bloquer(true)
	Musique.rapport()
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE_9, Fin.TEXTE_9,
		[["Rejouer le centre de contrôle", func(): recommencer()], [Fin.BOUTON_PERIMETRE, func(): _proposer_perimetre()], [Fin.BOUTON_AUTRE, func(): _choisir_chapitre(_ecran_fin_controle)], ["Quitter", func(): quitter()]], false, Fin.entrees_rapport())
	interface.fondre(1.0, 0.82, 2.0)


## Avant le chapitre 10 (v80) : le centre de contrôle et son rapport sont gardés.
func _proposer_perimetre() -> void:
	interface.ouvrir_ecran(Fin.TITRE_PERIMETRE, Fin.TEXTE_PERIMETRE,
		[["Sortir", func(): aller_au_chapitre(10)], ["Retour au rapport de cohérence", func(): _ecran_fin_controle()]])


## Fin du chapitre 10 (v80) : le rapport est déjà figé et la partie écrite ; un fondu, puis le rapport.
func _fin_perimetre() -> void:
	if _fin:
		return
	_fin = true
	Musique.arreter(2.0)
	if _intro_active:
		_intro_active = false
		Jeu.intro_terminee = true
	_bloquer(true)
	interface.fermer_menu()
	interface.fondre(0.0, 1.0, Fin.DUREE_FONDU)
	var tw := create_tween()
	tw.tween_interval(Fin.DUREE_FONDU + 0.3)
	tw.tween_callback(_ecran_fin_perimetre)


## Écran « Chapitre 10 terminé ». Pas de « Continuer » : la suite n'existe pas encore.
func _ecran_fin_perimetre() -> void:
	_bloquer(true)
	Musique.rapport()
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE_10, Fin.TEXTE_10,
		[["Rejouer le chapitre 10", func(): recommencer()], [Fin.BOUTON_AUTRE, func(): _choisir_chapitre(_ecran_fin_perimetre)], ["Quitter", func(): quitter()]], false, Fin.entrees_rapport())
	interface.fondre(1.0, 0.82, 2.0)


## Avant le chapitre 6 (v46) : le laboratoire et son rapport sont gardés.
func _proposer_sortie() -> void:
	interface.ouvrir_ecran(Fin.TITRE_SORTIE, Fin.TEXTE_SORTIE,
		[["Passer la porte de service", func(): aller_au_chapitre(6)], ["Retour au rapport de session", func(): _ecran_fin_laboratoire()]])


## Avant le chapitre 5 (v39) : il se visite seulement ; le sous-sol et son rapport sont gardés.
func _proposer_labo() -> void:
	interface.ouvrir_ecran(Fin.TITRE_LABO, Fin.TEXTE_LABO,
		[["Entrer dans le laboratoire", func(): aller_au_chapitre(5)], ["Retour au rapport d'intervention", func(): _ecran_fin_sous_sol()]])


## Fin du chapitre 5 (v40) : la note du seuil (N56) en sous-titre, puis le fondu et le rapport.
func _fin_laboratoire() -> void:
	if _fin:
		return
	_fin = true
	Musique.arreter(3.0)
	if _intro_active:
		_intro_active = false
		Jeu.intro_terminee = true
	haut_parleur.stop()
	var tw := create_tween()
	tw.tween_interval(0.8)
	tw.tween_callback(func(): Jeu.afficher_sous_titre(EnigmesLabo.TEXTE_N56, 6.0))
	tw.tween_interval(6.2)
	tw.tween_callback(func():
		_bloquer(true)
		interface.fondre(0.0, 1.0, Fin.DUREE_FONDU))
	tw.tween_interval(Fin.DUREE_FONDU + 0.3)
	tw.tween_callback(_ecran_fin_laboratoire)


## Écran « Chapitre 5 terminé » : rejouer, continuer vers le chapitre 6 (v46), revenir aux
## chapitres ouverts, quitter.
func _ecran_fin_laboratoire() -> void:
	_bloquer(true)
	Musique.rapport()
	interface.regler_fondu(1.0)
	interface.ouvrir_ecran(Fin.TITRE_5, Fin.TEXTE_5,
		[["Rejouer le laboratoire", func(): recommencer()], [Fin.BOUTON_SORTIE, func(): _proposer_sortie()], ["Revenir au sous-sol", func(): aller_au_chapitre(4)], ["Revenir aux archives", func(): aller_au_chapitre(3)], ["Revenir à l'aile abandonnée", func(): aller_au_chapitre(2)], ["Revenir à la chambre 17", func(): aller_au_chapitre(1)], ["Quitter", func(): quitter()]], false, Fin.entrees_rapport())
	interface.fondre(1.0, 0.82, 2.0)


## Avant le chapitre 4 : il se visite seulement en v31 ; les archives sont gardées.
func _proposer_sous_sol() -> void:
	interface.ouvrir_ecran(Fin.TITRE_SOUS_SOL, Fin.TEXTE_SOUS_SOL,
		[["Descendre au sous-sol", func(): aller_au_chapitre(4)], ["Retour au rapport de consultation", func(): _ecran_fin_archives()]])


## Le chapitre 2 n'est pas fini : on y entre seulement après avoir lu cet avertissement.
func _proposer_aile() -> void:
	interface.ouvrir_ecran(Fin.TITRE_AILE, Fin.TEXTE_AILE,
		[["Visiter l'aile abandonnée", func(): aller_au_chapitre(2)], ["Retour au rapport de sortie", func(): _ecran_fin()]])


## Avant le chapitre 3 : un écran rappelle que les progrès de l'aile sont gardés (v26, v28).
func _proposer_archives() -> void:
	interface.ouvrir_ecran(Fin.TITRE_ARCHIVES, Fin.TEXTE_ARCHIVES,
		[["Entrer dans les archives", func(): aller_au_chapitre(3)], ["Retour au rapport d'exploration", func(): _ecran_fin_aile()]])


## Passe à un chapitre ouvert : l'état du chapitre quitté est gardé, puis le décor est reconstruit.
func aller_au_chapitre(n: int) -> void:
	if n == Jeu.chapitre or n < 1 or n > Jeu.chapitre_ouvert:
		return
	if Jeu.changer_chapitre(n):
		_reconstruire()
		return
	# L'écriture a échoué : on reste où l'on est, et on le dit.
	interface.ouvrir_ecran("Sauvegarde impossible",
		"Le changement de chapitre n'a pas pu être écrit. Rien n'est perdu : tu es toujours dans le même chapitre.",
		[["Réessayer", func(): aller_au_chapitre(n)], ["Annuler", func(): _revenir()]])
	interface.regler_fondu(0.85)


# --- Visites d'essai du pavillon (v66), du centre de contrôle (v72) et du périmètre (v77) --------------------------------------------------------------------

## Depuis le menu Partie : la partie est écrite et refermée, puis le pavillon est construit.
func visiter_pavillon() -> void:
	_visiter(Pavillon.CHAPITRE)


## Le chapitre 9 (v72), par le même chemin.
func visiter_controle() -> void:
	_visiter(CentreControle.CHAPITRE)


## Le chapitre 10 (v77), par le même chemin. La visite reprend où on l'avait laissée (v78).
func visiter_perimetre() -> void:
	_visiter(Perimetre.CHAPITRE)


## Les énigmes de la visite en cours, pavillon, centre de contrôle ou périmètre (null : pas de visite).
## Toutes savent persistant, gardee, enregistrer et effacer.
func _enigmes_visitees() -> Node:
	if not Jeu.visite:
		return null
	if perimetre != null:
		return perimetre.enigmes
	return controle.enigmes if controle != null else (pavillon.enigmes if pavillon != null else null)


func _visiter(n: int) -> void:
	if not Jeu.commencer_visite(n):
		interface.fermer_menu()
		interface.ouvrir_ecran("Sauvegarde impossible",
			"Ta partie n'a pas pu être écrite, la visite n'a pas commencé. Rien n'est perdu : tu es toujours au même endroit.",
			[["Réessayer", func(): _visiter(n)], ["Annuler", func(): _revenir()]])
		interface.regler_fondu(0.85)
		return
	_changer_visite()


## Quitte la visite : retour à l'accueil, qui propose de continuer la vraie partie.
func quitter_visite() -> void:
	var e = _enigmes_visitees()
	if e != null and not e.gardee():
		_visite_non_gardee(quitter_visite, _partir_de_la_visite, "Revenir à ma partie quand même")
		return
	_partir_de_la_visite()


## L'écriture de la visite a échoué au moment de partir : au joueur de choisir (v69).
func _visite_non_gardee(encore: Callable, partir: Callable, texte: String) -> void:
	interface.fermer_menu()
	interface.ouvrir_ecran("Visite non enregistrée",
		"La visite n'a pas pu être écrite. Si tu pars maintenant, ce que tu as fait dans la visite depuis le dernier enregistrement sera perdu. Ta partie, elle, n'est pas concernée.",
		[["Réessayer", func(): encore.call()], ["Rester dans la visite", func(): _revenir()], [texte, func(): partir.call()]])
	interface.regler_fondu(0.85)


func _cap_joueur() -> float:
	return (joueur as JoueurVR).cap_actuel() if joueur is JoueurVR else ((joueur as Node3D).rotation.y if joueur is Node3D else NAN)


func _partir_de_la_visite() -> void:
	Jeu.finir_visite()
	_changer_visite()


## La visite repart de zéro ; la partie n'est pas concernée.
func recommencer_visite() -> void:
	var e = _enigmes_visitees()
	if e != null:
		e.persistant = false
		e.effacer()
	_changer_visite()


func _changer_visite() -> void:
	Sons.arreter_ponctuels()
	Musique.arreter(0.6)
	Jeu.en_pause = false
	_recharger()


func _lancer_visite() -> void:
	Musique.chapitre(Perimetre.CHAPITRE if perimetre != null else (CentreControle.CHAPITRE if controle != null else Pavillon.CHAPITRE))
	interface.fermer_ecran()
	_bloquer(false)
	interface.fondre(1.0, 0.0, 2.0)
	if perimetre != null:
		Jeu.dire(Fin.REPRISE_PERIMETRE if visite_reprise else Fin.INTRO_PERIMETRE, 9.0)
		return
	if controle != null:
		Jeu.dire(Fin.REPRISE_CONTROLE if visite_reprise else Fin.INTRO_CONTROLE, 9.0)
		return
	Jeu.dire(Fin.REPRISE_VISITE if visite_reprise else Fin.INTRO_VISITE, 9.0)


func _fin_visite() -> void:
	if _fin:
		return
	_fin = true
	Musique.arreter(2.0)
	# Visite finie : la prochaine repart du début.
	if pavillon != null and pavillon.enigmes.persistant:
		RapportPavillon.ecrire(pavillon.rapport)
		EnigmesPavillon.effacer()
	if controle != null and controle.enigmes.persistant:
		EnigmesControle.effacer()
	if perimetre != null and perimetre.enigmes.persistant:
		EnigmesPerimetre.effacer()
	_bloquer(true)
	interface.fermer_menu()
	interface.fondre(0.0, 1.0, 1.2)
	var tw := create_tween()
	tw.tween_interval(1.4)
	tw.tween_callback(_ecran_fin_visite)


func _ecran_fin_visite() -> void:
	interface.regler_fondu(1.0)
	Musique.rapport()
	var texte := Fin.TEXTE_VISITE if controle == null else Fin.texte_controle(controle.rapport)
	if perimetre != null:
		texte = Fin.texte_perimetre(perimetre.rapport)
	var entrees := Fin.entrees_visite(pavillon.rapport) if pavillon != null else []
	interface.ouvrir_ecran(Fin.TITRE_VISITE, texte,
		[["Refaire la visite", func(): _changer_visite()], ["Revenir à ma partie", func(): quitter_visite()], ["Quitter le jeu", func(): quitter()]], false, entrees)
	interface.fondre(1.0, 0.82, 1.5)


# --- Actions des menus ---------------------------------------------------------------------------

func fermer_menu() -> void:
	interface.fermer_menu()


func assembler_fragments() -> void:
	if chambre != null and chambre.assembler_depuis_carnet():
		Jeu.dire("Les fragments sont assemblés sur le bureau.", 3.0)


func recentrer() -> void:
	if joueur is JoueurVR:
		(joueur as JoueurVR).recentrer()


func recalibrer_hauteur() -> void:
	if joueur is JoueurVR:
		(joueur as JoueurVR).recalibrer_hauteur()


## Recommence le chapitre en cours ; l'autre chapitre et la campagne sont gardés.
func recommencer() -> void:
	_nouvelle_partie(false)


## Quitter : sans partie ouverte (accueil), on quitte sans toucher aux fichiers. En partie,
## si la sauvegarde échoue, le jeu ne quitte pas en silence : c'est au joueur de choisir (v25).
func quitter() -> void:
	var e = _enigmes_visitees()
	if e != null and not e.gardee():
		_visite_non_gardee(quitter, _fermer_jeu, "Quitter quand même")
		return
	if Jeu.sauvegarder_pour_quitter() != "echec":
		_fermer_jeu()
		return
	interface.ouvrir_ecran("Sauvegarde impossible",
		"La partie n'a pas pu être sauvegardée. Si tu quittes maintenant, ce que tu as fait depuis la dernière sauvegarde réussie sera perdu.",
		[["Réessayer", func(): quitter()], ["Rester dans le jeu", func(): _revenir()], ["Quitter sans sauvegarder", func(): _fermer_jeu()]])
	interface.regler_fondu(0.85)


## Fermeture de la fenêtre : même chemin que « Quitter ». Application mise en veille (casque,
## Android) : on tente une écriture, sans rien promettre si le système coupe le jeu (v25).
func _notification(what: int) -> void:
	if mode_test or dossier_captures != "" or interface == null:
		return
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quitter()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		if pavillon != null:
			pavillon.enigmes.enregistrer()
		if controle != null:
			controle.enigmes.enregistrer()
		if perimetre != null:
			perimetre.enigmes.enregistrer()
		Jeu.sauvegarder_pour_quitter()
