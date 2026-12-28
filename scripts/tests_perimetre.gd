class_name TestsPerimetre
extends RefCounted
## Tests de la v77 : « Au-delà du périmètre » (chapitre 10), plan et visite. Énigmes : tests_perimetre_enigmes.gd.
## Groupe « perimetre77 ».

const PAS := 0.25

var t: Node


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Au-delà du périmètre : plan, décor et visite (v77) --")
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	_plan()
	_decors()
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


func _neuf() -> Perimetre:
	var p := Perimetre.new()
	t.add_child(p)
	Jeu.niveau = p
	await t._images_physiques(3)
	return p


func _oter(p: Perimetre) -> void:
	p.queue_free()
	await t.get_tree().process_frame


func _plan() -> void:
	t.ok(Perimetre.CHAPITRE == 10 and Jeu.CHAPITRES == 10 and Jeu.chapitre_visite(["--visite-perimetre"]) == 10 and Jeu.chapitre_visite(["--visite-controle"]) == 9 and Jeu.chapitre_visite([]) == 0 and Jeu.chapitre_essai(["--essai-chapitre=10"]) == 10,
		"PX01 le chapitre 10 se visite à part (« --visite-perimetre ») ; la campagne l'a aussi, par « --essai-chapitre=10 » (v80)")
	var faux := []
	var segs := Perimetre.segments()
	for nom in Perimetre.PORTES:
		if Perimetre.PORTES[nom].has("condamnee"):
			continue
		var n := 0
		for s in segs:
			if Perimetre.porte_du_mur(s) == nom:
				n += 1
				var cotes := [s[4], s[5]]
				if not cotes.has(Perimetre.PORTES[nom]["de"]) or not cotes.has(Perimetre.PORTES[nom]["vers"]):
					n += 10
		if n != 1:
			faux.append(nom)
	# Chaque clôture annoncée sert vraiment, et rien d'autre que le sas et la façade n'est un mur.
	var servies := {}
	for s in segs:
		# La façade de l'asile, à l'ouest du quai.
		if s[3] and s[4] == "" and s[5] == "quai":
			faux.append_array([] if Perimetre.type_limite(s) == "mur" else ["façade"])
			continue
		var type := Perimetre.type_limite(s)
		if type == "mur" and s[4] != "sas" and s[5] != "sas":
			faux.append("mur entre %s et %s" % [s[4], s[5]])
		for cle in Perimetre.LIMITES:
			var c: PackedStringArray = str(cle).split("|")
			if (c[0] == s[4] and c[1] == s[5]) or (c[0] == s[5] and c[1] == s[4]):
				servies[cle] = true
				if type != Perimetre.LIMITES[cle]:
					faux.append(cle)
	for cle in Perimetre.LIMITES:
		if not servies.has(cle):
			faux.append(cle)
	t.ok(faux.is_empty(), "PX02 chaque passage est percé dans une seule limite, entre les deux lieux annoncés, et chaque clôture prévue est posée %s" % [faux])
	var genes := []
	var tout := []
	for m in Perimetre.MEUBLES:
		tout.append([m[0], m[3], Rect2(m[2] - Vector2(m[1].x, m[1].z) / 2, Vector2(m[1].x, m[1].z))])
	for a in Perimetre.ARBRES:
		tout.append([a[0], a[1], Rect2(a[2] - 0.2, a[3] - 0.2, 0.4, 0.4)])
	for id in Perimetre.BORNES:
		tout.append([Perimetre.BORNES[id]["zone"], id, Perimetre.emprise_borne(id)])
	for r in Perimetre.CREUX_SOLIDES:
		tout.append(["halte" if r.position.y > 20 else "etang", "creux", r])
	for i in tout.size():
		if not Perimetre.interieur(tout[i][0]).grow(0.02).encloses(tout[i][2]):
			genes.append("%s sort de %s" % [tout[i][1], tout[i][0]])
		for j in range(i + 1, tout.size()):
			if (tout[i][2] as Rect2).grow(-0.01).intersects(tout[j][2]) and not (tout[i][1] == "" and tout[j][1] == ""):
				genes.append(tout[i][1] + " / " + tout[j][1])
		for nom in Perimetre.PORTES:
			var c: Vector3 = Perimetre.PORTES[nom]["centre"]
			if Rect2(c.x - 1.0, c.z - 1.0, 2.0, 2.0).intersects(tout[i][2]):
				genes.append(str(tout[i][1]) + " devant " + nom)
	t.ok(genes.is_empty(), "PX03 meubles, arbres, postes et eau dans leur lieu, séparés, et un mètre libre devant chaque passage %s" % [genes])


## Demande de Tibo (v73) : aucun lieu ne ressemble au précédent, dès la première visite.
func _decors() -> void:
	var pareils := []
	var zones: Array = Perimetre.ZONES.keys()
	for i in zones.size():
		for j in range(i + 1, zones.size()):
			var a: Dictionary = Perimetre.SOLS[zones[i]]
			var b: Dictionary = Perimetre.SOLS[zones[j]]
			if a.keys() == b.keys():
				var ca: Color = a.values()[0][0]
				var cb: Color = b.values()[0][0]
				if Vector3(ca.r - cb.r, ca.g - cb.g, ca.b - cb.b).length() < 0.06:
					pareils.append("%s / %s" % [zones[i], zones[j]])
	var modeles := {}
	for m in Perimetre.MEUBLES:
		if m[3] != "" and m[3] != "Banc":
			modeles[m[0]] = modeles.get(m[0], []) + [m[3]]
	for a in Perimetre.ARBRES:
		modeles[a[0]] = modeles.get(a[0], []) + [a[1]]
	for h in Perimetre.HABILLAGE:
		modeles[h[0]] = modeles.get(h[0], []) + [h[1]]
	for z in zones:
		var propres := (modeles.get(z, []) as Array).filter(func(n): return zones.all(func(y): return y == z or not (modeles.get(y, []) as Array).has(n)))
		if propres.is_empty():
			pareils.append(z + " n'a rien à lui")
	t.ok(pareils.is_empty(), "PX04 chaque lieu a son sol et au moins un objet que les autres n'ont pas %s" % [pareils])
	var relief_haut := 0.0
	var bosse := 0.0
	for x in range(110, 580, 10):
		for z in range(-200, 240, 10):
			var h := Perimetre.relief(x, z)
			relief_haut = maxf(relief_haut, h)
			if Perimetre.EMPRISE.grow(8.0).has_point(Vector2(x, z)):
				bosse = maxf(bosse, absf(h + 0.05))
	t.ok(relief_haut > 12.0 and bosse < 0.001 and Perimetre.relief(366, 92) < -3.0, "PX05 le relief n'est que du décor : à plat autour du chapitre, des collines, et une vallée pour les villages")
	var r := Perimetre.decouper(Rect2(0, 0, 10, 10), [Rect2(2, 3, 4, 5)])
	var aire := 0.0
	for q in r:
		aire += q.size.x * q.size.y
	t.ok(is_equal_approx(aire, 80.0) and not r.any(func(q): return q.intersects(Rect2(2, 3, 4, 5).grow(-0.01))) and Perimetre.decouper(Rect2(0, 0, 2, 2), []).size() == 1, "PX06 un sol percé garde tout ce qui n'est pas un trou")


func _portes(p: Perimetre) -> void:
	for nom in ["quai", "bois", "raccourci", "route"]:
		p.pousser(nom)
	var refus: bool = p._en_ouverture.is_empty() and not p.zone_accessible("quai")
	t.ok(refus and not p.valider("E74") and not p.valider("E80") and p.faits.is_empty() and p.manque_porte("quai") == Perimetre.MANQUE["E73"] and p.manque_porte("raccourci") != "", "PX07 un passage ou une étape refusés ne changent rien et disent ce qui manque")
	var bloc: CollisionShape3D = p.bloqueurs["dehors"]
	p.pousser("dehors")
	await t.attendre(0.3)
	var tot: bool = not bloc.disabled and not p.porte_ouverte("dehors")
	await t.attendre(Perimetre.DUREE_PORTE + 0.2)
	t.ok(tot and bloc.disabled and p.zone_accessible("quai") and not p.zone_accessible("carrefour"), "PX08 la porte du sas s'ouvre à la main ; le passage n'est libre qu'une fois le vantail écarté")


## Tout ce qu'une capsule de joueur atteint à pied depuis le départ (grille de 25 cm).
func _atteints(p: Perimetre) -> Dictionary:
	var vus := {}
	var debut := Vector2i(roundi(Perimetre.DEPART.x / PAS), roundi(Perimetre.DEPART.z / PAS))
	var file := [debut]
	vus[debut] = true
	while not file.is_empty():
		var c: Vector2i = file.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if vus.has(n):
				continue
			var pos := Vector3(n.x * PAS, 0, n.y * PAS)
			if not Perimetre.EMPRISE.grow(1.0).has_point(Vector2(pos.x, pos.z)) or not p.volume_libre(pos):
				continue
			vus[n] = true
			file.append(n)
	return vus


func _marche(p: Perimetre) -> void:
	var avant := {}
	for c in _atteints(p):
		avant[Perimetre.nom_zone(Vector3(c.x * PAS, 0, c.y * PAS))] = true
	t.ok(avant.keys().size() == 2 and avant.has("sas") and avant.has("quai"), "PX09 à pied, les clôtures et les portillons fermés ne laissent passer nulle part %s" % [avant.keys()])
	for nom in p.bloqueurs:
		p.ouvrir_porte(nom, false)
	await t._images_physiques(2)
	var vus := _atteints(p)
	var lieux := {}
	var ecarts := 0
	var mouilles := 0
	for c in vus:
		var pos := Vector3(c.x * PAS, 0, c.y * PAS)
		lieux[Perimetre.nom_zone(pos)] = true
		if not p.dans_limites(pos):
			ecarts += 1
		if Perimetre.CREUX_SOLIDES.any(func(r): return r.has_point(Vector2(pos.x, pos.z))):
			mouilles += 1
	var loin := []
	for id in Perimetre.BORNES:
		var devant := Perimetre.devant_borne(id)
		if not vus.has(Vector2i(roundi(devant.x / PAS), roundi(devant.z / PAS))) or not p.destination_permise(devant):
			loin.append(id)
	t.ok(lieux.size() == Perimetre.ZONES.size() and not lieux.has("") and ecarts == 0 and mouilles == 0 and loin.is_empty(), "PX10 passages ouverts : les onze lieux et le devant de chaque poste sont atteints, sans jamais sortir du domaine ni marcher sur l'eau %s" % [loin])
	# Téléportation : ce qui est permis est dans un lieu, sur un sol plat, et libre pour le corps.
	var faux := 0
	var serres := 0
	for x in range(460, 657):
		for z in range(-24, 71):
			var pos := Vector3(x * 0.5, 0, z * 0.5)
			if p.destination_permise(pos):
				if Perimetre.nom_zone(pos) == "" or Perimetre.CREUX_SOLIDES.any(func(r): return r.has_point(Vector2(pos.x, pos.z))):
					faux += 1
				var q := PhysicsRayQueryParameters3D.create(pos + Vector3(0, 0.3, 0), pos - Vector3(0, 0.5, 0), 1)
				var touche := p.get_world_3d().direct_space_state.intersect_ray(q)
				if touche.is_empty() or absf(touche["position"].y) > 0.01:
					serres += 1
	t.ok(faux == 0 and serres == 0 and p.destination_permise(Vector3(274, 0, -4)) and not p.destination_permise(Vector3(274, 0, 0)) and not p.destination_permise(Vector3(278, 0, 32.6)) and p.destination_permise(Vector3(314, 0, 13.5)) and not p.destination_permise(Vector3(314, 0, 10)),
		"PX11 téléportation : jamais dehors, ni dans l'eau, ni sur la voie, ni dans une clôture ; permise sur la passerelle et sous la barrière levée, toujours sur un sol plat")


func _seuil(p: Perimetre) -> void:
	var fins := [0]
	p.fin_visite.connect(func(): fins[0] += 1)
	var corps = t._corps_test(Vector3(324.8, 0, 14.5))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(4)
	var tot: int = fins[0]
	for id in Perimetre.BORNES:
		p.valider(id)
	corps.global_position = Vector3(319.0, 0, 14.5)
	await t._images_physiques(4)
	var bord: int = fins[0]
	corps.global_position = Vector3(324.8, 0, 14.5)
	await t._images_physiques(8)
	t.ok(tot == 0 and bord == 0 and fins[0] == 1 and p.chapitre_fini and p.visites.has("route"), "PX12 la visite finit une seule fois, le corps entier sous l'abribus, une fois la barrière levée")
	corps.queue_free()


## Les deux chemins se font dans l'ordre que l'on veut, et le raccourci s'ouvre après le premier.
func _ordres() -> void:
	var bon := true
	for ordre in [["E73", "E74", "E75", "E76", "E77", "E78", "E79", "E80"], ["E73", "E76", "E77", "E74", "E75", "E78", "E79", "E80"], ["E73", "E74", "E76", "E77", "E75", "E78", "E79", "E80"]]:
		var p := await _neuf()
		p.ouvrir_porte("dehors", false)
		for id in ordre:
			bon = bon and p.etapes_possibles().has(id) and p.objectif() != "" and p.zone_accessible(Perimetre.BORNES[id]["zone"])
			for autre in Perimetre.BORNES:
				if not p.etapes_possibles().has(autre):
					bon = bon and not p.valider(autre)
			bon = p.valider(id) and bon and not p.valider(id)
			# Le passage annoncé s'ouvre ; ici sans attendre l'animation.
			for nom in p._en_ouverture.keys():
				p._en_ouverture.erase(nom)
				p.arreter_narration()
				p.ouvrir_porte(nom, false)
			await t._images_physiques(1)
			var chemins := int(p.faits.has("E75")) + int(p.faits.has("E77"))
			bon = bon and p.porte_ouverte("raccourci") == (chemins > 0) and p.porte_ouverte("belvedere") == p.faits.has("E78")
			if chemins == 1:
				bon = bon and p.zone_accessible("verger") and not p.etapes_possibles().has("E78")
		bon = bon and p.etape_courante() == "" and p.objectif().contains("abribus") and p.zone_accessible("route")
		await _oter(p)
	t.ok(bon, "PX13 le bois ou la voie d'abord, au choix ; le premier chemin ouvre le verger et le raccourci, il faut les deux pour les pommiers")


func _sauvegarde() -> void:
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.poser("cle")
	Jeu.sauvegarder()
	var lance := Jeu.commencer_visite(Perimetre.CHAPITRE)
	var avant := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	var p := await _neuf()
	for id in ["E73", "E74"]:
		p.valider(id)
	Jeu.demander_sauvegarde()
	var quitte := Jeu.sauvegarder_pour_quitter()
	await t.attendre(0.3)
	var pendant := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	var menu := Menu.new(null)
	var bon_menu := true
	menu.changer_page("partie")
	var l := "|".join(menu.entrees().map(func(e): return str(e["texte"])))
	bon_menu = l.contains("Visite : au-delà du périmètre") and l.contains("Revenir à ma partie") and l.contains("Recommencer la visite") and l.contains(Perimetre.OBJECTIFS["E75"]) and l.contains(Perimetre.OBJECTIFS["E76"]) and not l.contains("chapitre")
	bon_menu = bon_menu and Mesures.chapitre_mesure() == 10 and Mesures.etape_mesure() == "E75"
	menu.changer_page("affichage")
	bon_menu = bon_menu and menu.entrees().size() > 8
	await _oter(p)
	Jeu.finir_visite()
	var ex := Jeu.examiner_sauvegarde()
	t.ok(lance and avant != "" and pendant == avant and quitte == "aucune" and not Jeu.visite and ex["statut"] == "ok" and Jeu.chapitre_de(ex["donnees"]) == 1 and ex["donnees"]["flags"].has("cle"),
		"PX14 la partie est écrite avant la visite, puis plus rien ne touche à son fichier ; elle se retrouve intacte")
	t.ok(bon_menu, "PX15 menu de la visite : objectif avec les deux chemins, retour à la partie, réglages ; rien qui touche à la campagne, et les mesures disent chapitre 10")
	Jeu.appliquer_donnees(ex["donnees"])
	menu.changer_page("partie")
	var propose := menu.entrees().any(func(e): return str(e["texte"]).begins_with("Visite d'essai du périmètre"))
	var e := Environment.new()
	Perimetre.regler_environnement(e, true)
	t.ok(propose and e.background_mode == Environment.BG_SKY and e.sky.sky_material is PanoramaSkyMaterial and Fin.texte_perimetre({"duree": 65.0, "lieux": 3, "notes": 2, "aides": 1, "preuves": 0, "betises": 0}).contains("1 min 05. Lieux vus : 3 sur 11"), "PX16 le menu de la partie propose la visite ; le ciel d'aube est là, et l'écran de fin compte les lieux vus")
