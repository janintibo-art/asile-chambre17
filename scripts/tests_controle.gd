class_name TestsControle
extends RefCounted
## Tests des v72 et v73 : le plan et le décor du centre de contrôle (chapitre 9), en visite hors de la
## campagne. Les énigmes sont dans tests_controle_enigmes.gd.
## Groupe « controle72 ».

const PAS := 0.25

var t: Node


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Centre de contrôle : maquette et visite (v72) --")
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	_plan()
	var p := await _neuf()
	_decor(p)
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


func _neuf() -> CentreControle:
	var p := CentreControle.new()
	t.add_child(p)
	Jeu.niveau = p
	await t._images_physiques(3)
	return p


func _oter(p: CentreControle) -> void:
	p.queue_free()
	await t.get_tree().process_frame


func _plan() -> void:
	t.ok(CentreControle.CHAPITRE == 9 and Jeu.chapitre_visite(["--visite-controle"]) == 9 and Jeu.chapitre_visite(["--visite-pavillon"]) == 8 and Jeu.chapitre_visite([]) == 0 and not Jeu.visite_demandee(["--essai-chapitre=9"]),
		"CX01 le centre de contrôle se visite à part (« --visite-controle ») ; « --essai-chapitre=9 » est le chapitre de la campagne (v76)")
	var sans_mur := []
	var segs := CentreControle.segments()
	for nom in CentreControle.PORTES:
		if CentreControle.PORTES[nom].has("condamnee"):
			continue
		var n := 0
		for s in segs:
			if CentreControle.porte_du_mur(s) == nom:
				n += 1
				var cotes := [s[4], s[5]]
				if not cotes.has(CentreControle.PORTES[nom]["de"]) or not cotes.has(CentreControle.PORTES[nom]["vers"]):
					n += 10
		if n != 1:
			sans_mur.append(nom)
	t.ok(sans_mur.is_empty(), "CX02 chaque porte est percée dans un seul mur, entre les deux lieux annoncés %s" % [sans_mur])
	# Meubles et postes : dans leur lieu, sans se chevaucher, jamais devant une porte.
	var genes := []
	var tout := []
	for m in CentreControle.MEUBLES:
		tout.append([m[0], m[3], Rect2(m[2] - Vector2(m[1].x, m[1].z) / 2, Vector2(m[1].x, m[1].z))])
	for id in CentreControle.BORNES:
		tout.append([CentreControle.BORNES[id]["zone"], id, CentreControle.emprise_borne(id)])
	for i in tout.size():
		if not CentreControle.interieur(tout[i][0]).grow(0.001).encloses(tout[i][2]):
			genes.append(tout[i][1] + " sort de sa pièce")
		for j in range(i + 1, tout.size()):
			if (tout[i][2] as Rect2).intersects(tout[j][2]):
				genes.append(tout[i][1] + " / " + tout[j][1])
		for nom in CentreControle.PORTES:
			var c: Vector3 = CentreControle.PORTES[nom]["centre"]
			if Rect2(c.x - 1.0, c.z - 1.0, 2.0, 2.0).intersects(tout[i][2]):
				genes.append(tout[i][1] + " devant " + nom)
	t.ok(genes.is_empty(), "CX03 meubles et postes dans leur pièce, séparés, et un mètre libre devant chaque porte %s" % [genes])


func _portes(p: CentreControle) -> void:
	p.pousser("relais")
	p.pousser("raccourci")
	p.pousser("liaison")
	var refus: bool = p._en_ouverture.is_empty() and not p.zone_accessible("postes")
	t.ok(refus and not p.valider("E66") and not p.valider("E71") and p.faits.is_empty() and p.manque(["E65"]) == CentreControle.MANQUE["E65"], "CX04 une porte ou une étape refusée ne change rien et dit ce qui manque")
	var bloc: CollisionShape3D = p.bloqueurs["entree"]
	p.pousser("entree")
	await t.attendre(0.3)
	var tot: bool = not bloc.disabled and not p.porte_ouverte("entree")
	await t.attendre(CentreControle.DUREE_PORTE + 0.2)
	t.ok(tot and bloc.disabled and p.porte_ouverte("entree") and p.zone_accessible("postes") and not p.zone_accessible("relais"), "CX05 la première porte s'ouvre à la main ; le passage n'est libre qu'une fois le vantail écarté")


## Tout ce qu'une capsule de joueur atteint à pied depuis le départ (grille de 25 cm).
func _atteints(p: CentreControle) -> Dictionary:
	var vus := {}
	var debut := Vector2i(roundi(CentreControle.DEPART.x / PAS), roundi(CentreControle.DEPART.z / PAS))
	var file := [debut]
	vus[debut] = true
	while not file.is_empty():
		var c: Vector2i = file.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if vus.has(n):
				continue
			var pos := Vector3(n.x * PAS, 0, n.y * PAS)
			if not CentreControle.EMPRISE.grow(1.0).has_point(Vector2(pos.x, pos.z)) or not p.volume_libre(pos):
				continue
			vus[n] = true
			file.append(n)
	return vus


func _marche(p: CentreControle) -> void:
	var avant := {}
	for c in _atteints(p):
		avant[CentreControle.nom_zone(Vector3(c.x * PAS, 0, c.y * PAS))] = true
	t.ok(avant.keys().size() == 2 and avant.has("sas_pavillon") and avant.has("postes"), "CX06 à pied, les murs et les portes fermées ne laissent passer nulle part %s" % [avant.keys()])
	for nom in p.bloqueurs:
		p.ouvrir_porte(nom, false)
	await t._images_physiques(2)
	var vus := _atteints(p)
	var lieux := {}
	var ecarts := 0
	for c in vus:
		var pos := Vector3(c.x * PAS, 0, c.y * PAS)
		lieux[CentreControle.nom_zone(pos)] = true
		if not p.dans_limites(pos):
			ecarts += 1
	var bornes_loin := []
	for id in CentreControle.BORNES:
		var b: Dictionary = CentreControle.BORNES[id]
		var devant: Vector3 = Fab.t_pos(b["pos"], Vector3(0, float(b["angle"]), 0)) * Vector3(0, 0, 0.75)
		if not vus.has(Vector2i(roundi(devant.x / PAS), roundi(devant.z / PAS))) or not p.destination_permise(devant):
			bornes_loin.append(id)
	t.ok(lieux.size() == CentreControle.ZONES.size() and not lieux.has("") and ecarts == 0 and bornes_loin.is_empty(), "CX07 portes ouvertes : les dix lieux et le devant de chaque poste sont atteints, sans jamais sortir du bâtiment %s" % [bornes_loin])
	# Téléportation : ce qui est permis est libre pour le corps du joueur.
	var faux := 0
	for x in range(int(174 / 0.5), int(236 / 0.5)):
		for z in range(-2, int(20 / 0.5)):
			var pos := Vector3(x * 0.5, 0, z * 0.5)
			if p.destination_permise(pos) and CentreControle.nom_zone(pos) == "":
				faux += 1
	var meuble: Vector2 = CentreControle.MEUBLES[2][2]
	t.ok(faux == 0 and not p.destination_permise(Vector3(meuble.x, 0, meuble.y)) and p.destination_permise(Vector3(192, 0, 14.5)) and not p.destination_permise(Vector3(192, 0, 2.5)), "CX08 téléportation : jamais dehors, ni dans un meuble, ni dans un mur ou une vitre ; permise sur le seuil d'une porte ouverte")


func _seuil(p: CentreControle) -> void:
	var fins := [0]
	p.fin_visite.connect(func(): fins[0] += 1)
	var corps = t._corps_test(Vector3(233.0, 0, 14.5))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(4)
	var tot: int = fins[0]
	for id in ["E65", "E66", "E67", "E68", "E69", "E70", "E71"]:
		p.valider(id)
	corps.global_position = Vector3(230.6, 0, 14.5)
	await t._images_physiques(4)
	var bord: int = fins[0]
	corps.global_position = Vector3(233.0, 0, 14.5)
	await t._images_physiques(8)
	t.ok(tot == 0 and bord == 0 and fins[0] == 1 and p.chapitre_fini and p.visites.has("sas_sortie"), "CX09 la visite finit une seule fois, le corps entier dans le dernier sas, après le choix")
	corps.queue_free()


## Un seul ordre, chaque étape ouvre ce qu'elle annonce, et la boucle ramène aux postes.
func _ordres() -> void:
	var p := await _neuf()
	p.ouvrir_porte("entree", false)
	var ids: Array = CentreControle.BORNES.keys()
	var bon := true
	for i in ids.size():
		bon = bon and p.etape_courante() == ids[i] and p.objectif() == CentreControle.OBJECTIFS[ids[i]]
		for plus_loin in ids.slice(i + 1):
			bon = bon and not p.valider(plus_loin)
		for nom in p.bloqueurs:
			var si: Array = CentreControle.PORTES[nom]["si"]
			if si == [ids[i]]:
				bon = bon and not p._en_ouverture.has(nom) and not p.porte_ouverte(nom)
		bon = p.valider(ids[i]) and bon and not p.valider(ids[i])
		await t.attendre(CentreControle.DUREE_PORTE + 0.2)
		bon = bon and p.zone_accessible(CentreControle.BORNES[ids[mini(i + 1, ids.size() - 1)]]["zone"])
		if ids[i] == "E67":
			bon = bon and p.porte_ouverte("repos") and p.porte_ouverte("boucle") and p.porte_ouverte("traces")
		if ids[i] == "E69":
			bon = bon and p.porte_ouverte("decision") and p.porte_ouverte("raccourci")
	t.ok(bon and p.etape_courante() == "" and p.objectif().contains("dernier sas"), "CX10 les sept étapes se suivent, chacune ouvre la suivante ; la salle de repos rouvre sur les postes et le raccourci arrive après les incidents")
	# Les vitres : on voit à travers, on ne passe pas.
	var libre := []
	for v in CentreControle.VITRES:
		var trou := false
		for s in CentreControle.segments():
			for o in CentreControle.ouvertures(s):
				trou = trou or (s[3] and is_equal_approx(s[0], v["x"]) and is_equal_approx(o[0], v["z"]) and o[2] > 0.0)
		if not trou or p.volume_libre(Vector3(v["x"], 0, v["z"])):
			libre.append(v["x"])
		var q := PhysicsRayQueryParameters3D.create(Vector3(v["x"] - 0.6, 1.5, v["z"]), Vector3(v["x"] + 0.6, 1.5, v["z"]), 1)
		if p.get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			libre.append("main")
	t.ok(libre.is_empty(), "CX14 les deux vitres d'observation sont percées dans leur mur, et rien ne les traverse, ni le corps ni la main %s" % [libre])
	await _oter(p)


func _sauvegarde() -> void:
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.poser("cle")
	Jeu.sauvegarder()
	var lance := Jeu.commencer_visite(CentreControle.CHAPITRE)
	var avant := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	var p := await _neuf()
	for id in ["E65", "E66", "E67"]:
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
	var bon_menu: bool = libelles[0].contains("Visite du centre de contrôle") and libelles[0].contains("Revenir à ma partie") and libelles[0].contains("Recommencer la visite") and libelles[0].contains(CentreControle.OBJECTIFS["E68"]) and libelles[1].contains(CentreControle.OBJECTIFS["E68"]) and libelles[1].contains("Relire : Transcription") and libelles[2].contains("les traces") and libelles[2].contains("niveau 1 sur 3")
	for l in libelles:
		bon_menu = bon_menu and not l.contains("chapitre")
	bon_menu = bon_menu and Mesures.chapitre_mesure() == 9 and Mesures.etape_mesure() == "E68"
	menu.changer_page("affichage")
	bon_menu = bon_menu and menu.entrees().size() > 8
	await _oter(p)
	Jeu.finir_visite()
	var ex := Jeu.examiner_sauvegarde()
	t.ok(lance and avant != "" and pendant == avant and quitte == "aucune" and not Jeu.visite and ex["statut"] == "ok" and Jeu.chapitre_de(ex["donnees"]) == 1 and ex["donnees"]["flags"].has("cle"),
		"CX11 la partie est écrite avant la visite, puis plus rien ne touche à son fichier ; elle se retrouve intacte")
	t.ok(bon_menu, "CX12 menu de la visite : objectif, retour à la partie, réglages ; rien qui touche à la campagne, et les mesures disent chapitre 9")
	Jeu.appliquer_donnees(ex["donnees"])
	menu.changer_page("partie")
	var propose := false
	for e in menu.entrees():
		propose = propose or str(e["texte"]).begins_with("Visite d'essai du centre de contrôle")
	var temp: String = Jeu.CHEMIN_SAUVEGARDE
	var temp2: String = Jeu.CHEMIN_TEMP
	Jeu.CHEMIN_TEMP = "user://dossier_absent/partie.tmp"
	var refuse: bool = not Jeu.commencer_visite(CentreControle.CHAPITRE)
	Jeu.CHEMIN_TEMP = temp2
	t.ok(propose and refuse and not Jeu.visite and Jeu.session_ouverte and Jeu.a("cle") and temp == Jeu.CHEMIN_SAUVEGARDE, "CX13 si la partie ne peut pas être écrite, la visite ne commence pas et la partie reste ouverte")


## v73 : chaque salle a son décor, les modèles tiennent dans leur boîte solide, tout reste lisible.
func _decor(p: CentreControle) -> void:
	var murs := {}
	var sols := {}
	var bas := []
	for z in CentreControle.ZONES:
		murs[p.mur_de(z)] = true
		var d: Dictionary = CentreControle.AMBIANCES[z]
		sols[(d["sol"][0] as Color).to_html()] = true
		if CentreControle.hauteur(z) < CentreControle.H_PORTE + 0.5:
			bas.append(z)
	t.ok(murs.size() == 10 and sols.size() == 10 and bas.is_empty(), "CX15 les dix lieux ont chacun leur mur et leur sol, et la plaque des portes tient sous chaque plafond %s" % [bas])
	var debords := []
	for m in CentreControle.MEUBLES:
		var maille := p.decor.maillage(m[4])
		if maille == null:
			debords.append(str(m[4]) + " absent")
			continue
		var boite: AABB = Transform3D(Basis(Vector3.UP, deg_to_rad(m[5])), Vector3.ZERO) * maille.get_aabb()
		var solide := AABB(Vector3(-m[1].x / 2, 0, -m[1].z / 2), m[1]).grow(0.03)
		if not solide.encloses(boite):
			debords.append("%s %s" % [m[4], boite])
	t.ok(debords.is_empty(), "CX16 chaque meuble tient dans sa boîte solide, à 3 cm près : on ne traverse rien %s" % [debords])
	var sombres := []
	for id in CentreControle.BORNES:
		var l := p.lumieres.get_node_or_null("Lampe_" + id) as OmniLight3D
		if l == null or l.light_color.get_luminance() < 0.8 or not (l.light_cull_mask & int(CentreControle.COUCHES[CentreControle.BORNES[id]["zone"]])):
			sombres.append(id)
	t.ok(sombres.is_empty(), "CX17 une lampe blanche éclaire chaque borne, même dans la chambre noire %s" % [sombres])
