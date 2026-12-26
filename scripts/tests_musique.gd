class_name TestsMusique
extends RefCounted
## Tests de la v65 : les musiques (fichiers, réglage, enchaînement, silences, menace, voix).
## Groupe « musique65 ». Un second gestionnaire est avancé à la main : celui du jeu reste muet.

const COURTS := ["mus_frayeur", "mus_decouverte", "mus_defaite"]

var t: Node
var m: Node


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Musiques : fichiers, réglage, enchaînement, menace, voix (v65) --")
	var avant: Dictionary = Jeu.reglages.duplicate(true)
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	Jeu.reglages["difficulte"] = "normal"
	m = load("res://scripts/musique.gd").new()
	t.add_child(m)
	m.set_process(false)
	_fichiers()
	_reglage()
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.niveau = null
	_accueil()
	_chapitres()
	_silences()
	_voix()
	_decouvertes()
	_fins()
	await _menace()
	m.arreter(0.05)
	m.avancer(0.2)
	m._court.stop()
	m._court.stream = null
	m.queue_free()
	await t.get_tree().process_frame
	Jeu.en_vr = vr_avant
	Jeu.reglages = avant
	Sons.appliquer_volumes()
	Jeu.niveau = niveau_avant if is_instance_valid(niveau_avant) else null
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


func _fichiers() -> void:
	var manque := []
	var durees := {}
	for nom in m.MORCEAUX.values() + m.MENACES.values() + COURTS + ["mus_titre", "mus_rapport"]:
		var f = load("res://audio/%s.ogg" % nom) if ResourceLoader.exists("res://audio/%s.ogg" % nom) else null
		if not (f is AudioStreamOggVorbis):
			manque.append(nom)
		else:
			durees[nom] = f.get_length()
	t.ok(manque.is_empty() and m.MORCEAUX.keys() == range(1, CentreControle.CHAPITRE + 1), "MU01 chaque chapitre, visite du centre de contrôle comprise, a son morceau, et tous les fichiers existent %s" % [manque])
	var longs := true
	for nom in durees:
		longs = longs and (durees[nom] <= 12.0 if nom in COURTS else (durees[nom] >= 60.0 if not nom.begins_with("mus_menace") else true))
	# La boucle de menace tombe juste sur un nombre entier de mesures : elle se raccorde.
	var justes: bool = absf(durees.get("mus_menace", 0.0) - 16 * 1.93) < 0.01 and absf(durees.get("mus_menace_cour", 0.0) - 14 * 2.5) < 0.01
	t.ok(longs and justes, "MU02 au moins une minute par morceau, moments courts de 12 s au plus, menaces d'un nombre entier de mesures")


func _reglage() -> void:
	var bus := AudioServer.get_bus_index("Musique")
	Jeu.regler("vol_musique", 0.0)
	var coupe := AudioServer.get_bus_volume_db(bus)
	var effets := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Effets"))
	Jeu.regler("vol_musique", 1.0)
	var plein := AudioServer.get_bus_volume_db(bus)
	var menu := Menu.new(null)
	menu.changer_page("affichage")
	var ligne := false
	for e in menu.entrees():
		ligne = ligne or str(e.get("texte", "")).contains("Volume de la musique")
	t.ok(bus > 0 and coupe <= -79.0 and effets > -40.0 and is_zero_approx(plein) and ligne, "MU03 réglage « Volume de la musique » : à zéro elle est coupée, sans toucher aux autres sons")
	t.ok(not Musique.active and Musique.morceau() == "" and not m.active, "MU04 pendant les tests, les captures et les mesures, le jeu ne lance aucune musique")
	m.active = true
	t.ok(str(Menu.texte_credits()).contains("FluidR3"), "MU05 les crédits du jeu citent la banque d'instruments des musiques")


func _accueil() -> void:
	m.accueil()
	m.avancer(0.1)
	var debut: String = m.morceau()
	var lecteur: AudioStreamPlayer = m._pistes[m._fond]["lecteur"]
	var discret := lecteur.volume_db < -15.0
	for k in 20:
		m.avancer(0.1)
	var rang: int = m._fond
	m.accueil()
	t.ok(debut == "mus_titre" and discret and is_equal_approx(lecteur.volume_db, m.DB_ACCUEIL) and m._fond == rang and lecteur.bus == "Musique", "MU06 l'accueil monte en fondu et ne repart pas de zéro si on y revient")


func _chapitres() -> void:
	var ecarts := []
	for n in m.MORCEAUX:
		Jeu.chapitre = n
		Jeu.intro_terminee = false
		m.chapitre(n)
		for k in 40:
			m.avancer(0.5)
		var pendant_intro: String = m.morceau()
		Jeu.intro_terminee = true
		m.avancer(m.PREMIERE_ATTENTE - 0.5)
		var trop_tot: String = m.morceau()
		m.avancer(1.0)
		if pendant_intro != "" or trop_tot != "" or m.morceau() != m.MORCEAUX[n]:
			ecarts.append([n, pendant_intro, trop_tot, m.morceau()])
	Jeu.chapitre = 1
	t.ok(ecarts.is_empty(), "MU07 chapitres 1 à 7 : silence pendant l'introduction, puis le morceau du chapitre %s" % [ecarts])


func _silences() -> void:
	var durees := []
	for essai in 4:
		m.chapitre(1)
		m.avancer(m.PREMIERE_ATTENTE + 0.1)
		(m._pistes[m._fond]["lecteur"] as AudioStreamPlayer).stop()
		var attendu := 0.0
		m.avancer(0.0)
		while m.morceau() == "" and attendu < 200.0:
			m.avancer(0.5)
			attendu += 0.5
		durees.append(attendu)
	t.ok(durees.min() >= m.SILENCE_MIN and durees.max() <= m.SILENCE_MAX + 1.0, "MU08 après chaque passage, un vrai silence (35 à 75 s) avant la reprise %s" % [durees])


func _voix() -> void:
	m.chapitre(1)
	m.avancer(m.PREMIERE_ATTENTE + 0.1)
	for k in 20:
		m.avancer(0.1)
	var lecteur: AudioStreamPlayer = m._pistes[m._fond]["lecteur"]
	var normal := lecteur.volume_db
	Jeu.afficher_sous_titre("Haut-parleur : essai.", 4.0)
	for k in 10:
		m.avancer(0.1)
	var sous_voix := lecteur.volume_db
	for k in 60:
		m.avancer(0.1)
	var apres := lecteur.volume_db
	t.ok(is_equal_approx(sous_voix, normal + m.BAISSE_VOIX) and is_equal_approx(apres, normal), "MU09 la musique s'efface sous une voix ou un sous-titre, puis revient")
	Jeu.en_pause = true
	for k in 20:
		m.avancer(0.1)
	var pause := lecteur.volume_db
	Jeu.en_pause = false
	t.ok(is_equal_approx(pause, normal + m.BAISSE_PAUSE), "MU10 elle baisse aussi quand le menu est ouvert")


func _court() -> String:
	var s: AudioStream = m._court.stream
	return "" if s == null else s.resource_path.get_file().get_basename()


func _decouvertes() -> void:
	Jeu.nouvelle_partie()
	Jeu.intro_terminee = true
	Jeu.poser("cle")
	m.chapitre(1)
	m._court.stream = null
	m._depuis_decouverte = 1000.0
	Jeu.drapeaux_changes.emit()
	m.avancer(3.0)
	var au_chargement := _court()
	Jeu.poser("tiroir_ouvert")
	m.avancer(1.0)
	var trop_tot := _court()
	m.avancer(1.0)
	var jouee := _court()
	m._court.stream = null
	Jeu.poser("uv_alimentee")
	m.avancer(3.0)
	var trop_proche := _court()
	m.avancer(m.ENTRE_DECOUVERTES)
	Jeu.poser("miroir_lu")
	Jeu.afficher_sous_titre("Voix.", 6.0)
	m.avancer(3.0)
	var sous_voix := _court()
	m.avancer(4.0)
	m.avancer(0.1)
	t.ok(au_chargement == "" and trop_tot == "" and jouee == "mus_decouverte" and trop_proche == "" and sous_voix == "" and _court() == "mus_decouverte",
		"MU11 une étape franchie : trois notes, jamais à la reprise d'une partie, ni deux fois de suite, ni sur une voix")


func _fins() -> void:
	m.chapitre(2)
	m.avancer(m.PREMIERE_ATTENTE + 0.1)
	m.arreter(3.0)
	for k in 40:
		m.avancer(0.1)
	var muet := true
	for p in m._pistes:
		muet = muet and not (p["lecteur"] as AudioStreamPlayer).playing
	m.avancer(100.0)
	var reste: String = m.morceau()
	m.rapport()
	m.avancer(0.1)
	var rapport: String = m.morceau()
	m.chapitre(4)
	m.defaite()
	m.avancer(1.0)
	t.ok(muet and reste == "" and rapport == "mus_rapport" and m.morceau() == "" and _court() == "mus_defaite", "MU12 fin de chapitre : silence, puis la musique du rapport ; défaite : tout s'arrête et tombe")


func _menace() -> void:
	var s: SousSol = await t._sous_sol_d41_active()
	Jeu.niveau = s
	Jeu.chapitre = 4
	Jeu.intro_terminee = true
	var r: Rencontre = s.enigmes.rencontre_d41
	var corps = t._corps_test(r.corps.global_position + Vector3(0, 0, 2.0))
	await t._images_physiques(2)
	m.chapitre(4)
	m._court.stream = null
	m._depuis_frayeur = 1000.0
	Jeu.reglages["difficulte"] = "exploration"
	m.avancer(0.1)
	var exploration: String = m.etat
	Jeu.reglages["difficulte"] = "normal"
	m.avancer(0.1)
	var pres: String = m.morceau()
	var cri := _court()
	var boucle: bool = (m._pistes[m._fond]["lecteur"].stream as AudioStreamOggVorbis).loop
	t.ok(exploration == "chapitre" and pres == "mus_menace" and cri == "mus_frayeur" and boucle, "MU13 un adversaire qui peut frapper est proche : cri de cordes et musique de menace ; jamais en mode Exploration")
	corps.global_position = r.corps.global_position + Vector3(0, 0, m.PORTEE_MENACE + 3.0)
	await t._images_physiques(2)
	m.avancer(m.MAINTIEN_MENACE - 1.0)
	var tient: String = m.morceau()
	m.avancer(1.5)
	var loin: String = m.etat
	for k in 20:
		m.avancer(1.0)
	var silence: String = m.morceau()
	m.avancer(3.0)
	var calme: String = m.morceau()
	m._court.stream = null
	corps.global_position = r.corps.global_position + Vector3(0, 0, 2.0)
	await t._images_physiques(2)
	m.avancer(0.1)
	t.ok(tient == "mus_menace" and loin == "chapitre" and silence == "" and calme == "mus_sous_sol" and m.morceau() == "mus_menace" and _court() == "", "MU14 on s'éloigne : la menace s'éteint, un silence, puis le calme ; elle revient sans refaire sursauter")
	m.chapitre(4)
	m._depuis_frayeur = 1000.0
	Jeu.reglages["malaise_doux"] = true
	m.avancer(0.1)
	var doux: float = m._court.volume_db
	s.enigmes._resoudre_d41("calmer", false)
	m.avancer(m.MAINTIEN_MENACE + 0.5)
	t.ok(is_equal_approx(doux, m.DB_FRAYEUR_DOUCE) and m.etat == "chapitre", "MU15 « Malaises adoucis » adoucit le cri ; rencontre résolue : la menace s'arrête")
	corps.queue_free()
	s.queue_free()
	await t.get_tree().process_frame
