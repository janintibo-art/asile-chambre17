class_name Parcours
extends Node
## Parcours de mesure du sous-sol (v37, revu en v38 pour l'audit n°9 GA04/GA05), sans casque :
##   Godot --path . -- --ecran --parcours          (étapes de 20 s, environ 5 minutes)
##   Godot --path . -- --ecran --parcours=5        (étapes de 5 s, pour vérifier qu'il marche)
##   ajouter --parcours-combat pour la scène de combat séparée, --sha=<commit> pour l'écrire.
##   v45 : --parcours-labo fait la même visite dans le laboratoire (chapitre 5, R-51 et P-51).
##   v50 : --parcours-sortie visite les 10 lieux de la sortie de service (chapitre 6, Veilleur G-61).
##   v56 : --parcours-cour visite les 13 lieux de la cour (chapitre 7), le jardin calme puis avec
##   D-71 et G-71 en ronde réelle ; avec --parcours-combat, la scène de combat du jardin est écrite
##   dans un résumé à part (resume_parcours_combat_…).
##   v68 : --parcours-pavillon visite les neuf lieux du pavillon (chapitre 8), avec les pièces de la
##   séance posées et la projection en marche puis en pause. Le fichier de la visite n'est pas touché.
## C'est un banc d'essai du RENDU sur PC écran (vues fixes), pas un banc d'essai de combat ni une
## partie jouée : ses chiffres ne se transposent pas à la VR. Le corps du joueur test est déplacé
## avec la caméra (l'IA, l'audio et les zones voient le même joueur que l'image) ; difficulté
## « exploration » (aucune attaque), sauf dans la scène de combat séparée.
## Chaque étape commence par une seconde WARMUP (lignes marquées, exclues du résumé) ; la mémoire
## est lue à la fin de chaque étape ; les étapes 08 à 11 vérifient que la rencontre est vraiment
## active et dans l'image, sinon la ligne le dit (colonne verification) et le parcours finit en
## échec (code de sortie 1). Rien n'est écrit dans la vraie sauvegarde ni dans les vrais réglages
## (fichiers test_). Les images montrées par un casque se lisent dans ses outils.

const DUREE_ETAPE := 20.0
const ENTETE := "etape;duree_s;images;fps;image_p50_ms;image_p95_ms;image_p99_ms;image_max_ms;images_lentes;seuil_lente_ms;appels_dessin_max;primitives_max;memoire_mo_fin;video_mo_fin;adaptateur;echantillons;verification"
## Cible explicite par profil (images par seconde visées) ; le seuil d'image lente vaut une fois
## et demie la période de la cible, et non celle du moniteur.
const CIBLES := {"PC écran": 60.0, "PC VR": 90.0, "Quest": 72.0}
## Moins d'images que cela dans une étape : ses centiles ne veulent pas dire grand-chose.
const IMAGES_MIN := 30

var principal: Node
var duree := DUREE_ETAPE
var combat_separe := false
var sha := VersionJeu.commit()
var cam: Camera3D
var etape := ""
## [étape, durées d'image (ms), appels max, primitives max, durée, mémoire Mo, vidéo Mo, vérification]
var resultats: Array = []
var echecs := 0
var chemin_resume := ""
var _durees: Array = []
var _appels := 0
var _primitives := 0
var _t_image := 0
var _verif: Callable


func _ready() -> void:
	if principal != null:
		_lancer.call_deferred()


func _process(_delta: float) -> void:
	var maintenant := Time.get_ticks_usec()
	if etape != "" and _t_image != 0:
		_durees.append((maintenant - _t_image) / 1000.0)
		_appels = maxi(_appels, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		_primitives = maxi(_primitives, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	_t_image = maintenant


## La caméra et le corps du joueur test au même endroit (le corps au sol, sous la caméra).
func vue(depuis: Vector3, vers: Vector3) -> void:
	cam.global_position = depuis
	cam.look_at(vers, Vector3.UP)
	var j = principal.get("joueur")
	if j is Node3D and is_instance_valid(j):
		# Une touche ou un stick touché pendant la mesure ne déplace plus le joueur test (v42).
		if j.get("entrees") != null:
			j.set("entrees", false)
		var d := vers - depuis
		var cap := atan2(-d.x, -d.z)
		if j.has_method("placer"):
			j.placer(Vector3(depuis.x, 0.0, depuis.z), cap)
		else:
			(j as Node3D).global_position = Vector3(depuis.x, 0.0, depuis.z)
		if j is CharacterBody3D:
			(j as CharacterBody3D).velocity = Vector3.ZERO


## Une étape : la caméra et le corps en place, une seconde WARMUP, puis on mesure pendant
## « duree » secondes. verif : rend "ok" ou ce qui ne va pas, appelée à la fin de l'étape.
func mesurer(nom: String, depuis: Vector3, vers: Vector3, fois := 1.0, verif := Callable()) -> void:
	vue(depuis, vers)
	# Une seconde pour que l'image se pose (chargements, compilations) : marquée, pas comptée.
	etape = ""
	Mesures.couper_fenetre()
	Mesures.etape_forcee = "WARMUP_" + nom
	await _attendre_vrai(1.0)
	Mesures.couper_fenetre()
	etape = nom
	Mesures.etape_forcee = nom
	_durees = []
	_appels = 0
	_primitives = 0
	_t_image = 0
	var debut := Time.get_ticks_usec()
	await _attendre_vrai(duree * fois)
	var dt := (Time.get_ticks_usec() - debut) / 1000000.0
	etape = ""
	Mesures.couper_fenetre()
	var v := "ok"
	var lieu := _verifier_lieu(depuis)
	if lieu != "ok":
		v = lieu
	elif verif.is_valid():
		v = str(verif.call())
	# Une vérification réussie peut préciser ce qu'elle a vu : « ok (15 attaques, …) » (v42).
	if not est_ok(v):
		echecs += 1
		push_error("Parcours : étape %s non représentative : %s" % [nom, v])
	resultats.append([nom, _durees.duplicate(), _appels, _primitives, dt,
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, v])
	print("parcours : %s (%d images) : %s" % [nom, _durees.size(), v])


## « ok » seul ou suivi d'une précision entre parenthèses (v42).
## Quel chapitre construire pour le parcours demandé (v50).
static func chapitre_du_parcours(args: PackedStringArray) -> int:
	if args.has("--parcours-pavillon"):
		return Pavillon.CHAPITRE
	if args.has("--parcours-cour"):
		return 7
	if args.has("--parcours-sortie"):
		return 6
	if args.has("--parcours-labo"):
		return 5
	return 4


static func est_ok(v: String) -> bool:
	return v == "ok" or v.begins_with("ok (")


## Attend (temps réel, au plus max_s secondes) que la condition soit vraie.
func _attendre_que(cond: Callable, max_s: float) -> void:
	var fin := Time.get_ticks_usec() + int(max_s * 1000000.0)
	while not cond.call() and Time.get_ticks_usec() < fin:
		await get_tree().process_frame


## Le niveau voit-il le joueur là où est la caméra ?
func _verifier_lieu(depuis: Vector3) -> String:
	var a = principal.get("sous_sol")
	if a == null or not is_instance_valid(a):
		a = principal.get("laboratoire")
	if a == null or not is_instance_valid(a):
		a = principal.get("sortie")
	if a == null or not is_instance_valid(a):
		a = principal.get("cour")
	if a == null or not is_instance_valid(a):
		a = principal.get("pavillon")
	if a == null or not is_instance_valid(a):
		return "ok"
	var p: Vector3 = a.position_joueur()
	if Vector2(p.x, p.z).distance_to(Vector2(depuis.x, depuis.z)) > 0.5:
		return "joueur vu en (%.1f ; %.1f), loin de la caméra" % [p.x, p.z]
	return "ok"


## La rencontre est-elle active et dans l'image ?
func _dans_image(n: Node3D, hauteur := 1.0) -> bool:
	return n != null and is_instance_valid(n) and n.is_visible_in_tree() and cam.is_position_in_frustum(n.global_position + Vector3(0, hauteur, 0))


## Attend en temps réel (horloge du système), même si les images sont très lentes.
func _attendre_vrai(secondes: float) -> void:
	var fin := Time.get_ticks_usec() + int(secondes * 1000000.0)
	while Time.get_ticks_usec() < fin:
		await get_tree().process_frame


func _lancer() -> void:
	for arg in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if arg == "--parcours-combat":
			combat_separe = true
		elif arg.begins_with("--sha="):
			sha = arg.substr(6).strip_edges().left(40)
	if principal.get("pavillon") != null:
		await _lancer_pavillon()
		return
	if principal.get("cour") != null:
		await _lancer_cour()
		return
	if principal.get("sortie") != null:
		await _lancer_sortie()
		return
	if principal.get("laboratoire") != null:
		await _lancer_labo()
		return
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
	# La présence s'annonce puis apparaît (temps du jeu) : on attend qu'elle soit là avant de mesurer.
	vue(Vector3(19.0, 1.62, 5.6), Vector3(19.0, 1.0, 2.0))
	await _attendre_que(func() -> bool: return e.rencontre_d41 != null and e.rencontre_d41.active(), 90.0)
	await mesurer("08_d41_apparition_marche", Vector3(19.0, 1.62, 5.6), Vector3(19.0, 1.0, 2.0), 1.5, func() -> String:
		var r: Rencontre = e.rencontre_d41
		if r == null or not r.active():
			return "ÉCHEC : la présence D-41 n'est pas active (état %s)" % e.etat_d41
		if not _dans_image(e.d41):
			return "ÉCHEC : la présence D-41 n'est pas dans l'image"
		return "ok")
	if combat_separe:
		await _scene_combat()
	e.try_resolve("d41", "calmer")
	await mesurer("09_d41_retrait_refuge", Vector3(20.0, 1.62, 2.6), Vector3(19.0, 1.0, 0.6), 0.5, func() -> String:
		return "ok" if Jeu.a("s4_d41_resolu") else "ÉCHEC : la présence n'est pas résolue")
	# G-41 : réveil, puis contourné.
	e.ouvrir_boitier(false)
	Jeu.poser("s4_a41")
	e.declencher_g41()
	await _attendre_que(func() -> bool: return e.etat_g41 == "actif", 90.0)
	await mesurer("10_g41_eveil", Vector3(19.0, 1.62, 7.4), Vector3(18.6, 1.0, 12.6), 1.0, func() -> String:
		if e.etat_g41 != "actif":
			return "ÉCHEC : le Gardien G-41 n'est pas éveillé (état %s)" % e.etat_g41
		if not _dans_image(e.g41):
			return "ÉCHEC : le Gardien G-41 n'est pas dans l'image"
		return "ok")
	e.try_resolve("g41", "contournement")
	await mesurer("11_g41_desactive", Vector3(19.0, 1.62, 7.4), Vector3(18.6, 1.0, 12.6), 0.5, func() -> String:
		return "ok" if Jeu.a("s4_g41_resolu") else "ÉCHEC : le Gardien n'est pas contourné")
	await mesurer("12_sas", Vector3(20.6, 1.62, 6.0), Vector3(22.0, 1.3, 6.6), 0.5)
	# Le carnet ouvert par-dessus le décor.
	ui.visible = true
	ui.ouvrir_menu("carnet")
	await mesurer("13_carnet_ouvert", Vector3(4.6, 1.62, 6.0), Vector3(16.0, 1.3, 6.0), 0.5)
	ui.fermer_menu()
	Mesures.couper_fenetre()
	Mesures.etape_forcee = ""
	_ecrire_resume()
	get_tree().quit(1 if echecs > 0 or chemin_resume == "" else 0)


## Visite de mesure du laboratoire (v45, --parcours-labo) : mêmes règles que celle du sous-sol
## (corps déplacé avec la caméra, WARMUP, mémoire par étape, exploration sauf scène de combat).
func _lancer_labo() -> void:
	var a: Laboratoire = principal.laboratoire
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	Jeu.nouvelle_partie()
	Jeu.chapitre_ouvert = 5
	Jeu.chapitre = 5
	Jeu.recommencer_chapitre()
	Jeu.reglages["difficulte"] = "exploration"
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	var e := a.enigmes
	var r := a.rencontres
	await mesurer("L01_sas", Vector3(23.0, 1.62, 6.0), Vector3(27.0, 1.3, 6.0))
	a.regler_blindee(true, false)
	for nom in ["reference", "originaux", "essai", "noyau"]:
		e.ouvrir(nom, false)
	await mesurer("L02_couloir_sur", Vector3(27.0, 1.62, 6.0), Vector3(43.8, 1.3, 6.0))
	await mesurer("L03_accueil", Vector3(29.0, 1.62, 4.6), Vector3(29.0, 1.0, 0.6))
	await mesurer("L04_reference", Vector3(35.0, 1.62, 4.6), Vector3(35.0, 1.0, 0.6))
	await mesurer("L05_originaux", Vector3(41.0, 1.62, 4.6), Vector3(41.0, 1.0, 0.6))
	await mesurer("L06_preparation", Vector3(29.0, 1.62, 7.4), Vector3(29.0, 1.0, 12.6))
	# R-51 : la trace apparaît (joueur test au fond de la chambre d'essai), phase AVANT stable.
	Jeu.poser("s5_essai")
	Jeu.poser("s5_r51_vu")
	e._montrer_phase_essai(false)
	vue(Vector3(33.6, 1.62, 12.2), Vector3(35.6, 1.2, 10.6))
	r.activer_r51()
	e.phase_essai.demander(true, false)
	await _attendre_que(func() -> bool: return r.r51 != null and r.r51.active() and r.menace_r51(), 30.0)
	await mesurer("L07_essai_r51_avant", Vector3(33.6, 1.62, 12.2), Vector3(35.6, 1.2, 10.6), 1.0, func() -> String:
		if r.r51 == null or not r.r51.active():
			return "ÉCHEC : la Rémanence R-51 n'est pas active (en attente : %s)" % str(r.r51_en_attente)
		if not r.menace_r51():
			return "ÉCHEC : la phase AVANT n'est pas stable"
		if not _dans_image(e.r51):
			return "ÉCHEC : la Rémanence R-51 n'est pas dans l'image"
		return "ok")
	if combat_separe:
		await _scene_combat_labo()
	e.resoudre_r51("stabilisation", false)
	# P-51 : le Conservateur, séquence 1 en AVANT.
	Jeu.poser("s5_noyau")
	vue(Vector3(41.8, 1.62, 12.4), Vector3(40.0, 1.4, 11.2))
	e.entrer_noyau()
	e.phase_noyau.demander(true, false)
	await _attendre_que(func() -> bool: return r.p51 != null and r.p51.active() and r.menace_p51(), 30.0)
	await mesurer("L08_noyau_p51", Vector3(41.8, 1.62, 12.4), Vector3(40.0, 1.4, 11.2), 1.0, func() -> String:
		if r.p51 == null or not r.p51.active():
			return "ÉCHEC : le Conservateur P-51 n'est pas actif"
		if not r.menace_p51():
			return "ÉCHEC : la phase du noyau n'est pas stable"
		if not _dans_image(r.p51_corps):
			return "ÉCHEC : le Conservateur P-51 n'est pas dans l'image"
		return "ok")
	await mesurer("L09_sortie", Vector3(42.6, 1.62, 6.0), Vector3(44.2, 1.3, 6.0), 0.5)
	ui.visible = true
	ui.ouvrir_menu("carnet")
	await mesurer("L10_carnet_ouvert", Vector3(27.0, 1.62, 6.0), Vector3(43.8, 1.3, 6.0), 0.5)
	ui.fermer_menu()
	Mesures.couper_fenetre()
	Mesures.etape_forcee = ""
	_ecrire_resume()
	get_tree().quit(1 if echecs > 0 or chemin_resume == "" else 0)


## Scène de combat du laboratoire (--parcours-labo --parcours-combat) : R-51 en AVANT, difficulté
## « normal », joueur test à découvert à côté d'elle, sans stabilisateur ; santé remise à 100.
func _scene_combat_labo() -> void:
	var a: Laboratoire = principal.laboratoire
	var r := a.rencontres
	Jeu.reglages["difficulte"] = "normal"
	var vus := {}
	a.combat.touche.connect(func(_d, _p): a.combat.sante = CombatManager.SANTE_MAX)
	var suivi := func():
		if r.r51 != null:
			vus[r.r51.etat] = true
	get_tree().process_frame.connect(suivi)
	await mesurer("L07b_combat_r51", Vector3(34.6, 1.62, 11.4), Vector3(37.0, 1.1, 9.2), 2.0, func() -> String:
		if r.r51 == null:
			return "ÉCHEC : aucune Rémanence pour la scène de combat"
		if not vus.has("ANTICIPATION") or r.r51.attaques == 0:
			return "ÉCHEC : aucune attaque observée (états vus : %s)" % ",".join(PackedStringArray(vus.keys()))
		return "ok (%d attaques, %d coups reçus)" % [r.r51.attaques, a.combat.degats_recus]
	)
	get_tree().process_frame.disconnect(suivi)
	Jeu.reglages["difficulte"] = "exploration"


## Visite de mesure de la sortie de service (v50, --parcours-sortie, recette L6-60/L6-61) : les dix
## lieux du dossier (Mesures.csv), le faux hall avant et après la dérivation, le Veilleur G-61 actif
## puis rangé. Mêmes règles que les deux autres visites. Le seuil de la cour n'achève rien : la fin
## demande L61, jamais posée ici.
func _lancer_sortie() -> void:
	var a: SortieService = principal.sortie
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	Jeu.nouvelle_partie()
	Jeu.chapitre_ouvert = 6
	Jeu.chapitre = 6
	Jeu.recommencer_chapitre()
	Jeu.reglages["difficulte"] = "exploration"
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	var e := a.enigmes
	var r := a.rencontres
	await mesurer("S01_sas", Vector3(44.6, 1.62, 6.0), Vector3(48.0, 1.3, 6.0))
	a.ouvrir_service(false)
	for nom in ["controle", "liaison", "atelier", "hall", "cour"]:
		a.ouvrir_porte(nom, false)
	await mesurer("S02_galerie", Vector3(48.6, 1.62, 6.6), Vector3(65.8, 1.3, 5.6))
	await mesurer("S03_poste", Vector3(53.3, 1.62, 3.5), Vector3(49.6, 1.1, 0.8))
	await mesurer("S04_orientation", Vector3(58.9, 1.62, 3.5), Vector3(55.6, 1.3, 0.4))
	await mesurer("S05_controle", Vector3(63.0, 1.62, 3.6), Vector3(63.0, 1.2, 0.2))
	await mesurer("S06_vestiaire", Vector3(53.5, 1.62, 9.4), Vector3(49.4, 1.0, 12.2))
	await mesurer("S07_liaison", Vector3(57.0, 1.62, 8.6), Vector3(57.0, 0.9, 12.6))
	await mesurer("S08_hall_ciel", Vector3(66.8, 1.62, 6.0), Vector3(71.9, 1.4, 6.0))
	# Après la dérivation (E44) : le ciel du faux hall s'éteint, l'atelier est ouvert.
	Jeu.poser("s6_derivation")
	a.regler_ciel(false, false)
	await mesurer("S08b_hall_apres", Vector3(66.8, 1.62, 6.0), Vector3(71.9, 1.4, 6.0), 0.5)
	# G-61 : entrée dans l'atelier (V65), joueur test au refuge ; le Veilleur fait sa ronde.
	vue(Vector3(61.3, 1.62, 9.25), Vector3(64.6, 1.0, 10.9))
	# L'attente du réveil n'est pas une mesure : marquée comme telle dans le CSV par seconde.
	Mesures.couper_fenetre()
	Mesures.etape_forcee = "WARMUP_attente_g61"
	e.entrer_atelier()
	await _attendre_que(func() -> bool: return r.etat == "ACTIF" and r.g61 != null and r.g61.active(), 90.0)
	# v51 (audit n°10, A10-03) : S09 mesure une vraie ronde (Exploration : ronde passive, choix de
	# Tibo) ; distance, temps de roulage, pas refusés et attaques sont écrits dans le résumé.
	var d0: float = r.g61.distance_parcourue if r.g61 != null else 0.0
	var t0: float = r.g61.temps_roulage if r.g61 != null else 0.0
	var p0: int = r.g61.pas_refuses if r.g61 != null else 0
	var a0: int = r.g61.attaques if r.g61 != null else 0
	await mesurer("S09_atelier_g61", Vector3(61.3, 1.62, 9.25), Vector3(64.6, 1.0, 10.9), 1.5, func() -> String:
		if r.etat != "ACTIF" or r.g61 == null or not r.g61.active():
			return "ÉCHEC : le Veilleur G-61 n'est pas actif (état %s)" % r.etat
		if not _dans_image(e.g61):
			return "ÉCHEC : le Veilleur G-61 n'est pas dans l'image"
		var dist: float = r.g61.distance_parcourue - d0
		var detail := "ronde %.2f m en %.1f s de roulage, %d pas refusés, %d attaques, état %s" % [dist, r.g61.temps_roulage - t0, r.g61.pas_refuses - p0, r.g61.attaques - a0, r.g61.etat]
		if dist <= 0.0:
			return "ÉCHEC : aucune ronde observée (%s)" % detail
		if r.g61.attaques != a0:
			return "ÉCHEC : attaque en Exploration (%s)" % detail
		return "ok (%s)" % detail)
	if combat_separe:
		await _scene_combat_sortie()
	e.poser_g61_resolu("maintenance", "quai")
	await mesurer("S10_atelier_g61_range", Vector3(61.3, 1.62, 9.25), Vector3(64.7, 1.0, 11.8), 0.5, func() -> String:
		return "ok" if Jeu.a("s6_g61_resolu") and r.etat == "RESOLU" else "ÉCHEC : le Veilleur n'est pas rangé (état %s)" % r.etat)
	await mesurer("S11_sas_cour", Vector3(67.2, 1.62, 10.5), Vector3(71.9, 1.6, 11.0), 1.0, func() -> String:
		return "ÉCHEC : la fin s'est déclenchée" if a.chapitre_fini else "ok")
	ui.visible = true
	ui.ouvrir_menu("carnet")
	await mesurer("S12_carnet_ouvert", Vector3(48.6, 1.62, 6.6), Vector3(65.8, 1.3, 5.6), 0.5)
	ui.fermer_menu()
	Mesures.couper_fenetre()
	Mesures.etape_forcee = ""
	_ecrire_resume()
	get_tree().quit(1 if echecs > 0 or chemin_resume == "" else 0)


## Visite de mesure de la cour (v56, --parcours-cour, dossier du chapitre 7, C7-79) : les treize lieux
## (sas compris), le jardin calme, puis D-71 et G-71 réveillés par le vrai chemin (drapeaux d'arrivée
## au jardin, corps au refuge, délais du jeu) et vérifiés en ronde réelle en Exploration : distance
## parcourue par chacun, aucune attaque, au moins un dans l'image. Mêmes règles que les autres
## visites (corps avec la caméra, WARMUP, mémoire par étape). Fin jamais déclenchée.
func _lancer_cour() -> void:
	var a: CourSilence = principal.cour
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	Jeu.nouvelle_partie()
	Jeu.chapitre_ouvert = 7
	Jeu.chapitre = 7
	Jeu.recommencer_chapitre()
	Jeu.reglages["difficulte"] = "exploration"
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	cam.far = 400.0
	await get_tree().create_timer(1.0).timeout
	var rc := a.rencontres
	await mesurer("C01_sas", Vector3(66.7, 1.62, 10.5), Vector3(72.0, 1.3, 11.0))
	# Le chemin de la partie jusqu'au jardin (E49–E53), sans les gardiens vus : passages ouverts.
	for d in ["s7_sortie", "s7_arrivee", "s7_plan", "s7_m71", "s7_signal", "s7_m72", "s7_copie", "s7_a71", "s7_a72", "s7_courant"]:
		Jeu.poser(d)
	a.mettre_a_jour_passages(false)
	await mesurer("C02_porche", Vector3(74.5, 1.62, 12.4), Vector3(80.0, 1.4, 10.0))
	await mesurer("C03_allee_arrivee", Vector3(76.6, 1.62, 10.5), Vector3(90.0, 2.0, 12.0))
	await mesurer("C04_parvis", Vector3(84.0, 1.7, 16.0), Vector3(110.0, 1.6, 14.5))
	await mesurer("C05_allee_nord", Vector3(84.0, 1.62, 2.0), Vector3(110.0, 1.4, 2.0))
	await mesurer("C06_serre", Vector3(93.5, 1.62, -0.6), Vector3(93.5, 1.2, -7.0))
	await mesurer("C07_kiosque", Vector3(106.0, 1.62, -0.6), Vector3(106.0, 1.2, -7.0))
	await mesurer("C08_allee_sud", Vector3(84.0, 1.62, 27.0), Vector3(110.0, 1.4, 27.0))
	await mesurer("C09_maintenance", Vector3(91.0, 1.62, 29.6), Vector3(90.0, 1.2, 38.0))
	await mesurer("C10_relais", Vector3(104.5, 1.62, 29.6), Vector3(105.0, 1.2, 38.0))
	# Le jardin calme, vu du parvis par la grille ouverte (le corps n'y est pas encore entré).
	await mesurer("C11_jardin_calme", Vector3(108.6, 1.62, 14.5), Vector3(122.0, 1.0, 14.5), 1.0, func() -> String:
		return "ok" if rc.etats["d71"] == "DORMANT" and rc.etats["g71"] == "DORMANT" else "ÉCHEC : un gardien est déjà réveillé")
	# Le corps entre au refuge : le jeu voit les gardiens, les signale puis les active lui-même,
	# avec ses délais (rien n'est forcé).
	vue(Vector3(112.6, 1.62, 14.5), Vector3(121.0, 1.0, 14.5))
	Mesures.couper_fenetre()
	Mesures.etape_forcee = "WARMUP_attente_gardiens"
	await _attendre_que(func() -> bool: return rc.etats["d71"] == "ACTIF" and rc.etats["g71"] == "ACTIF", 90.0)
	var d0 := {}
	var a0 := {}
	for enc in RencontresCour.ENCS:
		var r: Rencontre = rc.rencontres.get(enc)
		d0[enc] = r.distance_parcourue if r != null else 0.0
		a0[enc] = r.attaques if r != null else 0
	await mesurer("C12_jardin_deux_gardiens", Vector3(112.6, 1.62, 14.5), Vector3(121.0, 1.0, 14.5), 1.5, func() -> String:
		var morceaux: Array = []
		var vus := 0
		for enc in RencontresCour.ENCS:
			var r: Rencontre = rc.rencontres.get(enc)
			if rc.etats[enc] != "ACTIF" or r == null:
				return "ÉCHEC : %s n'est pas actif (état %s)" % [RencontresCour.NOMS[enc], rc.etats[enc]]
			var dist: float = r.distance_parcourue - d0[enc]
			var n: Node3D = a.enigmes.d71 if enc == "d71" else a.enigmes.g71
			if _dans_image(n, 0.8):
				vus += 1
			morceaux.append("%s ronde %.2f m, %d attaques" % [RencontresCour.NOMS[enc], dist, r.attaques - a0[enc]])
			if dist <= 0.0:
				return "ÉCHEC : %s ne bouge pas (%s)" % [RencontresCour.NOMS[enc], ", ".join(PackedStringArray(morceaux))]
			if r.attaques != a0[enc]:
				return "ÉCHEC : attaque en Exploration (%s)" % ", ".join(PackedStringArray(morceaux))
		if vus == 0:
			return "ÉCHEC : aucun gardien dans l'image"
		return "ok (%s ; %d dans l'image)" % [", ".join(PackedStringArray(morceaux)), vus])
	if combat_separe:
		await _scene_combat_cour()
	# Les deux gardiens rangés (résolution posée directement : visite de rendu, pas une partie).
	a.enigmes._appliquer("d71", "calmer", "", false)
	a.enigmes._appliquer("g71", "maintenance", "isole", false)
	await mesurer("C13_jardin_resolu", Vector3(112.6, 1.62, 14.5), Vector3(121.0, 1.0, 14.5), 0.5, func() -> String:
		return "ok" if Jeu.a("s7_d71_resolu") and Jeu.a("s7_g71_resolu") else "ÉCHEC : les gardiens ne sont pas rangés")
	a.mettre_a_jour_passages(false)
	await mesurer("C14_approche_pavillon", Vector3(127.0, 1.62, 14.5), Vector3(150.0, 4.5, 15.0))
	await mesurer("C15_sas_pavillon", Vector3(138.8, 1.62, 14.5), Vector3(143.5, 1.4, 14.5), 1.0, func() -> String:
		return "ÉCHEC : la fin s'est déclenchée" if a.chapitre_fini else "ok")
	ui.visible = true
	ui.ouvrir_menu("carnet")
	await mesurer("C16_carnet_ouvert", Vector3(84.0, 1.7, 16.0), Vector3(110.0, 1.6, 14.5), 0.5)
	ui.fermer_menu()
	Mesures.couper_fenetre()
	Mesures.etape_forcee = ""
	_ecrire_resume()
	get_tree().quit(1 if echecs > 0 or chemin_resume == "" else 0)


## Visite de mesure du pavillon (v68, --parcours-pavillon) : les neuf lieux, toutes les portes
## ouvertes (le cas le plus lourd), l'album marqué, la projection en marche puis en pause. Les étapes
## ne sont pas validées : la fin ne peut pas se déclencher, et rien ne s'écrit (persistant faux).
func _lancer_pavillon() -> void:
	var a: Pavillon = principal.pavillon
	var e := a.enigmes
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	await mesurer("P01_sas_cour", Vector3(139.0, 1.62, 13.6), Vector3(146.0, 1.3, 14.6))
	for nom in a.bloqueurs:
		a.ouvrir_porte(nom, false)
	await mesurer("P02_reception", Vector3(145.0, 1.62, 17.6), Vector3(154.0, 1.2, 11.0))
	for c in [["E58_3", "E58_TASSE"], ["E58_1", "E58_PELOTE"]]:
		e.placer(c[0], e.pieces[c[1]], false)
	await mesurer("P03_activites_seance", Vector3(148.4, 1.62, 6.0), Vector3(148.4, 0.95, 3.2))
	e.marquer(1)
	await mesurer("P04_souvenirs_album", Vector3(158.4, 1.62, 5.6), Vector3(162.4, 1.2, 1.2))
	await mesurer("P05_atelier", Vector3(149.6, 1.62, 22.0), Vector3(151.6, 1.1, 28.0))
	e.projeter(0)
	await mesurer("P06_projection", Vector3(161.0, 1.62, 25.6), Vector3(161.0, 1.5, 28.8), 1.0, func() -> String:
		return "ok" if e.scene == 0 else "ÉCHEC : rien n'est projeté")
	e.projeter(1)
	e.basculer_pause()
	await mesurer("P07_projection_pause", Vector3(161.0, 1.62, 21.6), Vector3(161.0, 1.4, 28.8), 0.5, func() -> String:
		return "ok" if e.en_pause else "ÉCHEC : la projection n'est pas en pause")
	await mesurer("P08_salon", Vector3(157.0, 1.62, 15.6), Vector3(165.5, 1.2, 12.4))
	await mesurer("P09_salon_vers_reception", Vector3(165.0, 1.62, 16.0), Vector3(150.0, 1.2, 14.2))
	await mesurer("P10_bureau", Vector3(167.0, 1.62, 16.2), Vector3(172.0, 1.2, 11.4))
	await mesurer("P11_sas_sortie", Vector3(175.6, 1.62, 13.4), Vector3(180.0, 1.3, 15.0), 1.0, func() -> String:
		return "ÉCHEC : la fin s'est déclenchée" if a.chapitre_fini else "ok")
	ui.visible = true
	ui.ouvrir_menu("carnet")
	await mesurer("P12_carnet_ouvert", Vector3(145.0, 1.62, 17.6), Vector3(154.0, 1.2, 11.0), 0.5)
	ui.fermer_menu()
	Mesures.couper_fenetre()
	Mesures.etape_forcee = ""
	_ecrire_resume()
	get_tree().quit(1 if echecs > 0 or chemin_resume == "" else 0)


## Scène de combat du jardin (--parcours-cour --parcours-combat, C7-80) : difficulté « normal », le
## joueur test à découvert dans la zone de D-71, sans émetteur ; santé remise à 100 à chaque coup.
## On compte les préparations vues et les attaques de chacun ; résumé écrit à part.
func _scene_combat_cour() -> void:
	var a: CourSilence = principal.cour
	var rc := a.rencontres
	Jeu.reglages["difficulte"] = "normal"
	var vus := {}
	var a0 := {}
	for enc in RencontresCour.ENCS:
		var r: Rencontre = rc.rencontres.get(enc)
		a0[enc] = r.attaques if r != null else 0
	a.combat.touche.connect(func(_d, _p): a.combat.sante = CombatManager.SANTE_MAX)
	var suivi := func():
		for enc in RencontresCour.ENCS:
			var r: Rencontre = rc.rencontres.get(enc)
			if r != null and is_instance_valid(r):
				vus["%s:%s" % [enc, r.etat]] = true
	get_tree().process_frame.connect(suivi)
	var g: Vector3 = a.enigmes.d71.position
	var j := Vector3(clampf(g.x - 1.6, 115.0, 124.5), 1.62, clampf(g.z + 1.0, 5.2, 11.0))
	await mesurer("C12b_combat_jardin", j, g + Vector3(0, 1.0, 0), 2.0, func() -> String:
		var total := 0
		var detail: Array = []
		for enc in RencontresCour.ENCS:
			var r: Rencontre = rc.rencontres.get(enc)
			var n: int = (r.attaques - a0[enc]) if r != null else 0
			total += n
			detail.append("%s %d attaques" % [RencontresCour.NOMS[enc], n])
		if total == 0 or not (vus.has("d71:ANTICIPATION") or vus.has("g71:ANTICIPATION")):
			return "ÉCHEC : aucune attaque observée (états vus : %s)" % ",".join(PackedStringArray(vus.keys()))
		return "ok (%s, %d coups reçus)" % [", ".join(PackedStringArray(detail)), a.combat.degats_recus]
	)
	get_tree().process_frame.disconnect(suivi)
	Jeu.reglages["difficulte"] = "exploration"
	vue(Vector3(112.6, 1.62, 14.5), Vector3(121.0, 1.0, 14.5))


## Scène de combat de l'atelier (--parcours-sortie --parcours-combat) : G-61 en ronde, difficulté
## « normal », joueur test à découvert à côté de lui, sans émetteur ; santé remise à 100.
func _scene_combat_sortie() -> void:
	var a: SortieService = principal.sortie
	var r := a.rencontres
	Jeu.reglages["difficulte"] = "normal"
	var vus := {}
	a.combat.touche.connect(func(_d, _p): a.combat.sante = CombatManager.SANTE_MAX)
	var suivi := func():
		if r.g61 != null:
			vus[r.g61.etat] = true
	get_tree().process_frame.connect(suivi)
	var g: Vector3 = a.enigmes.g61.global_position
	var j := Vector3(clampf(g.x - 1.4, 62.6, 65.4), 1.62, clampf(g.z - 0.6, 8.6, 12.4))
	await mesurer("S09b_combat_g61", j, g + Vector3(0, 1.0, 0), 2.0, func() -> String:
		if r.g61 == null:
			return "ÉCHEC : aucun Veilleur pour la scène de combat"
		if not vus.has("ANTICIPATION") or r.g61.attaques == 0:
			return "ÉCHEC : aucune attaque observée (états vus : %s)" % ",".join(PackedStringArray(vus.keys()))
		return "ok (%d attaques, %d coups reçus)" % [r.g61.attaques, a.combat.degats_recus]
	)
	get_tree().process_frame.disconnect(suivi)
	Jeu.reglages["difficulte"] = "exploration"
	vue(Vector3(61.3, 1.62, 9.25), Vector3(64.6, 1.0, 10.9))


## Scène de combat séparée (--parcours-combat), juste après l'étape 08 : la présence D-41 active,
## difficulté « normal », le joueur test à découvert, sans bâton. On compte les anticipations et les coups ;
## la santé est remise à 100 après chaque coup (diagnostic : aucune défaite, rien d'enregistré).
func _scene_combat() -> void:
	var a: SousSol = principal.sous_sol
	var e := a.enigmes
	Jeu.reglages["difficulte"] = "normal"
	var vus := {}
	a.combat.touche.connect(func(_d, _p): a.combat.sante = CombatManager.SANTE_MAX)
	var suivi := func():
		var r: Rencontre = e.rencontre_d41
		if r != null:
			vus[r.etat] = true
	get_tree().process_frame.connect(suivi)
	await mesurer("08b_combat_d41", Vector3(17.6, 1.62, 3.2), Vector3(18.0, 1.0, 1.0), 2.0, func() -> String:
		var r: Rencontre = e.rencontre_d41
		if r == null:
			return "ÉCHEC : aucune présence pour la scène de combat"
		if not vus.has("ANTICIPATION") or r.attaques == 0:
			return "ÉCHEC : aucune attaque observée (états vus : %s)" % ",".join(PackedStringArray(vus.keys()))
		return "ok (%d attaques, %d coups reçus)" % [r.attaques, a.combat.degats_recus]
	)
	get_tree().process_frame.disconnect(suivi)
	Jeu.reglages["difficulte"] = "exploration"


## Nombre avec une virgule (tableur français) ; N/A si rien n'a été mesuré.
static func _n(v: float, decimales := 2) -> String:
	if v < 0.0:
		return "N/A"
	return (("%." + str(decimales) + "f") % v).replace(".", ",")


## Profil de rendu de cette partie.
static func profil() -> String:
	if OS.has_feature("android"):
		return "Quest"
	return "PC VR" if Jeu.en_vr else "PC écran"


static func cible_hz() -> float:
	return float(CIBLES.get(profil(), 60.0))


static func seuil_lente_ms() -> float:
	return 1500.0 / cible_hz()


## Les conditions de la mesure, en tête du résumé (une ligne « clé;valeur » chacune).
func conditions() -> Array:
	var v := Engine.get_version_info()
	var vs := {DisplayServer.VSYNC_DISABLED: "non", DisplayServer.VSYNC_ENABLED: "oui", DisplayServer.VSYNC_ADAPTIVE: "adaptative", DisplayServer.VSYNC_MAILBOX: "mailbox"}
	var taille := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2.ZERO
	var hz := DisplayServer.screen_get_refresh_rate()
	return [
		"type;banc d'essai du rendu (vues fixes), pas un banc d'essai de combat ni une partie jouée",
		"version;" + VersionJeu.numero(),
		"commit;" + sha,
		"profil;" + profil(),
		"moteur;Godot %s" % str(v.get("string", "N/A")),
		"rendu;" + str(RenderingServer.get_current_rendering_method()),
		"qualite;" + Qualite.resume(Qualite.applique),
		"resolution;%dx%d" % [int(taille.x), int(taille.y)],
		"vsync;" + str(vs.get(DisplayServer.window_get_vsync_mode(), "N/A")),
		"ecran_hz;" + (_n(hz, 1) if hz > 0.0 else "N/A"),
		"gpu;" + RenderingServer.get_video_adapter_name().replace(";", ",") + " (" + RenderingServer.get_video_adapter_vendor().replace(";", ",") + ")",
		"processeur;" + OS.get_processor_name().replace(";", ","),
		"cible;%s images/s (image lente : plus de %s ms)" % [_n(cible_hz(), 0), _n(seuil_lente_ms())],
		"duree_etape_s;" + _n(duree, 1),
		"warmup;1 s par étape, lignes WARMUP_ dans le fichier seconde par seconde, exclues ici",
		"avertissement;mesure PC écran : ne pas transposer à la VR ni comparer avec un rendu logiciel",
	]


static func percentile(v: Array, p: float) -> float:
	if v.is_empty():
		return -1.0
	var t := v.duplicate()
	t.sort()
	return float(t[clampi(int(ceil(p * t.size())) - 1, 0, t.size() - 1)])


func _ecrire_resume() -> void:
	# v56 (C7-80) : la scène de combat du jardin a son propre résumé, jamais mêlé à la visite.
	if principal != null and principal.get("cour") != null:
		var visite := resultats.filter(func(r): return not String(r[0]).contains("combat"))
		var combats := resultats.filter(func(r): return String(r[0]).contains("combat"))
		if not combats.is_empty():
			var tout := resultats
			resultats = combats
			_ecrire_un_resume("resume_parcours_combat_")
			var chemin_combat := chemin_resume
			resultats = visite
			_ecrire_un_resume("resume_parcours_")
			resultats = tout
			if chemin_combat == "":
				chemin_resume = ""
			return
	_ecrire_un_resume("resume_parcours_")


func _ecrire_un_resume(prefixe: String) -> void:
	chemin_resume = ""
	var dossier := Mesures.dossier if Mesures.dossier != "" else OS.get_user_data_dir().path_join("mesures")
	DirAccess.make_dir_recursive_absolute(dossier)
	var horodatage := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var chemin := dossier.path_join("%s%s.csv" % [prefixe, horodatage])
	var f := FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		push_warning("Parcours : impossible d'écrire " + chemin)
		return
	for ligne in conditions():
		f.store_line("# " + ligne)
	f.store_line(ENTETE)
	var seuil := seuil_lente_ms()
	for r in resultats:
		var d: Array = r[1]
		var lentes := d.filter(func(x): return x > seuil).size()
		var assez := d.size() >= IMAGES_MIN
		var vide := d.is_empty()
		var champs := [r[0], _n(r[4], 1), str(d.size()), "N/A" if vide else _n(d.size() / maxf(0.001, r[4]), 1),
			_n(percentile(d, 0.5)), _n(percentile(d, 0.95)), _n(percentile(d, 0.99)), _n(percentile(d, 1.0)),
			"N/A" if vide else str(lentes), _n(seuil), "N/A" if vide else str(r[2]), "N/A" if vide else str(r[3]),
			_n(r[5], 1), _n(r[6], 1) if r[6] > 0.0 else "N/A",
			RenderingServer.get_video_adapter_name().replace(";", ","),
			"oui" if assez else "trop peu (< %d)" % IMAGES_MIN, str(r[7]).replace(";", ",")]
		f.store_line(";".join(PackedStringArray(champs)))
	f.close()
	# Le fichier est-il vraiment là, complet ?
	var relu := FileAccess.get_file_as_string(chemin)
	if relu.count("\n") < resultats.size() + 1:
		push_error("Parcours : le résumé n'a pas été écrit en entier : " + chemin)
		return
	chemin_resume = chemin
	print("parcours terminé : ", chemin, " (", echecs, " étape(s) non représentative(s))")
	print("mesures seconde par seconde : ", Mesures.chemin)
