class_name TestsPavillon
extends RefCounted
## Tests de la v66 : la maquette du pavillon condamné (chapitre 8), en visite hors de la campagne.
## Groupe « pavillon66 ».

const PAS := 0.25

var t: Node


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Pavillon condamné : maquette et visite (v66) --")
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	_plan()
	var p := await _neuf()
	await _portes(p)
	await _marche(p)
	await _seuil(p)
	await _oter(p)
	await _ordres()
	await _sauvegarde()
	Jeu.en_vr = vr_avant
	Jeu.niveau = niveau_avant if is_instance_valid(niveau_avant) else null
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


func _neuf() -> Pavillon:
	var p := Pavillon.new()
	t.add_child(p)
	Jeu.niveau = p
	await t._images_physiques(3)
	return p


func _oter(p: Pavillon) -> void:
	p.queue_free()
	await t.get_tree().process_frame


func _plan() -> void:
	t.ok(Pavillon.CHAPITRE == 8 and Jeu.visite_demandee(["--visite-pavillon"]) and Jeu.chapitre_essai(["--visite-pavillon"]) == 0 and not Jeu.visite_demandee(["--essai-chapitre=8"]),
		"PV01 la visite d'essai se demande à part ; « --essai-chapitre=8 » est le chapitre de la campagne (v71)")
	var sans_mur := []
	var segs := Pavillon.segments()
	for nom in Pavillon.PORTES:
		if Pavillon.PORTES[nom].has("condamnee"):
			continue
		var n := 0
		for s in segs:
			if Pavillon.porte_du_mur(s) == nom:
				n += 1
				var cotes := [s[4], s[5]]
				if not cotes.has(Pavillon.PORTES[nom]["de"]) or not cotes.has(Pavillon.PORTES[nom]["vers"]):
					n += 10
		if n != 1:
			sans_mur.append(nom)
	t.ok(sans_mur.is_empty(), "PV02 chaque porte est percée dans un seul mur, entre les deux lieux annoncés %s" % [sans_mur])
	# Meubles et postes : dans leur lieu, sans se chevaucher, jamais devant une porte.
	var genes := []
	var tout := []
	for m in Pavillon.MEUBLES:
		tout.append([m[0], m[3], Rect2(m[2] - Vector2(m[1].x, m[1].z) / 2, Vector2(m[1].x, m[1].z))])
	for id in Pavillon.BORNES:
		tout.append([Pavillon.BORNES[id]["zone"], id, Pavillon.emprise_borne(id)])
	for i in tout.size():
		if not Pavillon.interieur(tout[i][0]).grow(0.001).encloses(tout[i][2]):
			genes.append(tout[i][1] + " sort de sa pièce")
		for j in range(i + 1, tout.size()):
			if (tout[i][2] as Rect2).intersects(tout[j][2]):
				genes.append(tout[i][1] + " / " + tout[j][1])
		for nom in Pavillon.PORTES:
			var c: Vector3 = Pavillon.PORTES[nom]["centre"]
			if Rect2(c.x - 1.0, c.z - 1.0, 2.0, 2.0).intersects(tout[i][2]):
				genes.append(tout[i][1] + " devant " + nom)
	t.ok(genes.is_empty(), "PV03 meubles et postes dans leur pièce, séparés, et un mètre libre devant chaque porte %s" % [genes])


func _portes(p: Pavillon) -> void:
	p.pousser("nord")
	p.pousser("raccourci")
	p.pousser("bureau")
	var refus: bool = p._en_ouverture.is_empty() and not p.zone_accessible("reception")
	t.ok(refus and not p.valider("E62") and not p.valider("E63") and p.faits.is_empty() and p.manque(["E57"]) == Pavillon.MANQUE["E57"], "PV04 une porte ou une étape refusée ne change rien et dit ce qui manque")
	var bloc: CollisionShape3D = p.bloqueurs["entree"]
	p.pousser("entree")
	await t.attendre(0.3)
	var tot: bool = not bloc.disabled and not p.porte_ouverte("entree")
	await t.attendre(Pavillon.DUREE_PORTE + 0.2)
	t.ok(tot and bloc.disabled and p.porte_ouverte("entree") and p.zone_accessible("reception") and not p.zone_accessible("activites"), "PV05 la première porte s'ouvre à la main ; le passage n'est libre qu'une fois le vantail écarté")


## Tout ce qu'une capsule de joueur atteint à pied depuis le départ (grille de 25 cm).
func _atteints(p: Pavillon) -> Dictionary:
	var vus := {}
	var debut := Vector2i(roundi(Pavillon.DEPART.x / PAS), roundi(Pavillon.DEPART.z / PAS))
	var file := [debut]
	vus[debut] = true
	while not file.is_empty():
		var c: Vector2i = file.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if vus.has(n):
				continue
			var pos := Vector3(n.x * PAS, 0, n.y * PAS)
			if not Pavillon.EMPRISE.grow(1.0).has_point(Vector2(pos.x, pos.z)) or not p.volume_libre(pos):
				continue
			vus[n] = true
			file.append(n)
	return vus


func _marche(p: Pavillon) -> void:
	var avant := {}
	for c in _atteints(p):
		avant[Pavillon.nom_zone(Vector3(c.x * PAS, 0, c.y * PAS))] = true
	t.ok(avant.keys().size() == 2 and avant.has("sas_cour") and avant.has("reception"), "PV06 à pied, les murs et les portes fermées ne laissent passer nulle part %s" % [avant.keys()])
	for nom in p.bloqueurs:
		p.ouvrir_porte(nom, false)
	await t._images_physiques(2)
	var vus := _atteints(p)
	var lieux := {}
	var ecarts := 0
	for c in vus:
		var pos := Vector3(c.x * PAS, 0, c.y * PAS)
		lieux[Pavillon.nom_zone(pos)] = true
		if not p.dans_limites(pos):
			ecarts += 1
	var bornes_loin := []
	for id in Pavillon.BORNES:
		var b: Dictionary = Pavillon.BORNES[id]
		var devant: Vector3 = Fab.t_pos(b["pos"], Vector3(0, float(b["angle"]), 0)) * Vector3(0, 0, 0.75)
		if not vus.has(Vector2i(roundi(devant.x / PAS), roundi(devant.z / PAS))) or not p.destination_permise(devant):
			bornes_loin.append(id)
	t.ok(lieux.size() == Pavillon.ZONES.size() and not lieux.has("") and ecarts == 0 and bornes_loin.is_empty(), "PV07 portes ouvertes : les neuf lieux et le devant de chaque poste sont atteints, sans jamais sortir du bâtiment %s" % [bornes_loin])
	# Téléportation : ce qui est permis est libre pour le corps du joueur.
	var faux := 0
	for x in range(int(138 / 0.5), int(180 / 0.5)):
		for z in range(0, int(29 / 0.5)):
			var pos := Vector3(x * 0.5, 0, z * 0.5)
			if p.destination_permise(pos) and Pavillon.nom_zone(pos) == "":
				faux += 1
	var meuble: Vector2 = Pavillon.MEUBLES[1][2]
	t.ok(faux == 0 and not p.destination_permise(Vector3(meuble.x, 0, meuble.y)) and p.destination_permise(Vector3(156, 0, 14.5)) and not p.destination_permise(Vector3(156, 0, 12.0)), "PV08 téléportation : jamais dehors, ni dans un meuble, ni dans un mur ; permise sur le seuil d'une porte ouverte")


func _seuil(p: Pavillon) -> void:
	var fins := [0]
	p.fin_visite.connect(func(): fins[0] += 1)
	var corps = t._corps_test(Vector3(177.0, 0, 14.5))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(4)
	var tot: int = fins[0]
	for id in ["E57", "E58", "E59", "E60", "E61", "E62", "E63"]:
		p.valider(id)
	corps.global_position = Vector3(174.6, 0, 14.5)
	await t._images_physiques(4)
	var bord: int = fins[0]
	corps.global_position = Vector3(177.0, 0, 14.5)
	await t._images_physiques(8)
	t.ok(tot == 0 and bord == 0 and fins[0] == 1 and p.chapitre_fini and p.visites.has("sas_sortie"), "PV09 la visite finit une seule fois, le corps entier dans le sas de sortie, après la certification")
	corps.queue_free()


func _ordres() -> void:
	var res := []
	for ordre in [["E58", "E59", "E60", "E61"], ["E60", "E61", "E58", "E59"], ["E58", "E60", "E61", "E59"]]:
		var p := await _neuf()
		p.ouvrir_porte("entree", false)
		var bon: bool = p.valider("E57")
		for i in 4:
			bon = bon and not p.porte_ouverte("raccourci") and not p._en_ouverture.has("raccourci") and not p.valider("E62")
			bon = p.valider(ordre[i]) and bon
		var annonce: bool = p.objectif().contains("salon")
		await t.attendre(Pavillon.DUREE_PORTE + 0.2)
		bon = bon and annonce and p.porte_ouverte("raccourci") and p.valider("E62") and p.valider("E63") and not p.valider("E63")
		res.append(bon)
		await _oter(p)
	t.ok(res == [true, true, true], "PV10 les deux ailes se font dans n'importe quel ordre ; raccourci et salon seulement après les deux %s" % [res])


func _sauvegarde() -> void:
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.poser("cle")
	Jeu.sauvegarder()
	var lance := Jeu.commencer_visite()
	var avant := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	var p := await _neuf()
	for id in ["E57", "E58", "E59"]:
		p.valider(id)
	Jeu.demander_sauvegarde()
	var quitte := Jeu.sauvegarder_pour_quitter()
	await t.attendre(0.3)
	var pendant := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	var menu := Menu.new(null)
	var libelles := []
	for page in ["partie", "carnet", "aides"]:
		menu.changer_page(page)
		var l := []
		for e in menu.entrees():
			l.append(str(e["texte"]))
		libelles.append("|".join(l))
	var bon_menu: bool = libelles[0].contains("Revenir à ma partie") and libelles[0].contains("Recommencer la visite") and not libelles[0].contains("chapitre") and libelles[1].contains("Relire : Conclusion de l'aile nord") and libelles[2].contains("Demander un indice (niveau 1 sur 3)")
	menu.changer_page("affichage")
	bon_menu = bon_menu and menu.entrees().size() > 8
	await _oter(p)
	Jeu.finir_visite()
	var ex := Jeu.examiner_sauvegarde()
	t.ok(lance and avant != "" and pendant == avant and quitte == "aucune" and not Jeu.visite and ex["statut"] == "ok" and Jeu.chapitre_de(ex["donnees"]) == 1 and ex["donnees"]["flags"].has("cle"),
		"PV11 la partie est écrite avant la visite, puis plus rien ne touche à son fichier ; elle se retrouve intacte")
	t.ok(bon_menu, "PV12 menu de la visite : retour à la partie, carnet et aides de la visite, réglages ; rien qui touche à la campagne")
	Jeu.appliquer_donnees(ex["donnees"])
	menu.changer_page("partie")
	var propose := false
	for e in menu.entrees():
		propose = propose or str(e["texte"]).begins_with("Visite d'essai du pavillon")
	var temp: String = Jeu.CHEMIN_SAUVEGARDE
	var temp2: String = Jeu.CHEMIN_TEMP
	Jeu.CHEMIN_TEMP = "user://dossier_absent/partie.tmp"
	var refuse: bool = not Jeu.commencer_visite()
	Jeu.CHEMIN_TEMP = temp2
	t.ok(propose and refuse and not Jeu.visite and Jeu.session_ouverte and Jeu.a("cle") and temp == Jeu.CHEMIN_SAUVEGARDE, "PV13 si la partie ne peut pas être écrite, la visite ne commence pas et la partie reste ouverte")
