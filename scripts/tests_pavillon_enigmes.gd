class_name TestsPavillonEnigmes
extends RefCounted
## Tests de la v67 : les énigmes du pavillon condamné (E57 à E64), leurs aides et la reprise de la
## visite. Groupe « pavillon67 ».

const FICHIER := "user://test_visite_pavillon.json"

var t: Node
var messages: Array = []


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Pavillon condamné : énigmes (v67) --")
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	var chemin_avant := EnigmesPavillon.CHEMIN
	EnigmesPavillon.CHEMIN = FICHIER
	EnigmesPavillon.effacer()
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	Jeu.message.connect(_sur_message)
	_donnees()
	var p := await _neuf()
	await _accueil(p)
	_seance(p)
	_album(p)
	_presse(p)
	await _projection(p)
	_tableau(p)
	await _certification(p)
	await _oter(p)
	await _perdus()
	await _reprise()
	await _abime()
	await _menu()
	await _visibles()
	Jeu.message.disconnect(_sur_message)
	EnigmesPavillon.effacer()
	EnigmesPavillon.CHEMIN = chemin_avant
	Jeu.en_vr = vr_avant
	Jeu.niveau = niveau_avant if is_instance_valid(niveau_avant) else null
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


func _sur_message(texte: String, _duree: float) -> void:
	messages.append(texte)


func _dernier() -> String:
	return "" if messages.is_empty() else str(messages[-1])


func _neuf(persistant := false) -> Pavillon:
	var p := Pavillon.new()
	t.add_child(p)
	Jeu.niveau = p
	if persistant:
		p.enigmes.persistant = true
		p.enigmes.reprendre()
	await t._images_physiques(3)
	return p


func _oter(p: Pavillon) -> void:
	p.queue_free()
	await t.get_tree().process_frame


## L'action du joueur, comme la gâchette ou la touche E.
func _agir(e: EnigmesPavillon, bouton: String, tenu: Objet = null) -> void:
	Interaction.utiliser_sur(e.boutons[bouton], tenu)


func _poser(e: EnigmesPavillon, case_id: String, piece: String) -> void:
	# On ne tient qu'une pièce libre : celle qui est déjà dans une case se reprend d'abord.
	var ou = e.contenu.find_key(piece)
	if ou == case_id:
		return
	if ou != null:
		_agir(e, "Case_" + str(ou))
	_agir(e, "Case_" + case_id, e.pieces[piece])


## Résout une étape par les gestes du joueur seulement.
func _resoudre(e: EnigmesPavillon, id: String) -> bool:
	if EnigmesPavillon.CASES.has(id):
		for c in EnigmesPavillon.CASES[id]:
			_poser(e, "%s_%s" % [id, c], "%s_%s" % [id, EnigmesPavillon.CASES[id][c]])
		_agir(e, "Valider_" + id)
	elif id == "E59":
		_agir(e, "Ligne_%d" % EnigmesPavillon.BONNE_LIGNE)
		_agir(e, "Valider_E59")
	elif id == "E61":
		for i in 4:
			while e.ordre[i] != i:
				_agir(e, "Fait_%d" % i)
		_agir(e, "Valider_E61")
	else:
		for tour in EnigmesPavillon.TOURS:
			_agir(e, "Choix_%d" % tour["preuve"])
			_agir(e, "Valider_E63")
	return e.pavillon.faits.has(id)


func _permutations(l: Array) -> Array:
	if l.size() < 2:
		return [l]
	var r := []
	for i in l.size():
		var reste := l.duplicate()
		reste.remove_at(i)
		for q in _permutations(reste):
			r.append([l[i]] + q)
	return r


func _donnees() -> void:
	var defauts := []
	for etape in EnigmesPavillon.ETAPES:
		if EnigmesPavillon.AIDES[etape].size() != 3 or not Pavillon.BORNES.has(etape):
			defauts.append(etape)
	for etape in EnigmesPavillon.CASES:
		for c in EnigmesPavillon.CASES[etape]:
			if not EnigmesPavillon.PIECES.has("%s_%s" % [etape, EnigmesPavillon.CASES[etape][c]]) or not EnigmesPavillon.NOMS_CASES.has("%s_%s" % [etape, c]):
				defauts.append("%s_%s" % [etape, c])
	for n in EnigmesPavillon.NOTES:
		if EnigmesPavillon.texte_note(n).length() < 20:
			defauts.append(n)
	t.ok(defauts.is_empty() and EnigmesPavillon.ETAPES == Pavillon.BORNES.keys(), "PE01 sept énigmes, chacune avec son poste, ses pièces, ses notes et ses trois niveaux d'aide %s" % [defauts])
	# E58 : aucun des deux indices ne suffit seul, les deux ensemble donnent une seule table.
	var photo := 0
	var feuille := 0
	var deux := []
	for q in _permutations(["TASSE", "RADIO", "LIVRE", "PELOTE"]):
		var i: int = q.find("TASSE")
		var a: bool = i == 2
		var b: bool = q[(i + 3) % 4] == "PELOTE" and q[(i + 1) % 4] == "RADIO"
		photo += int(a)
		feuille += int(b)
		if a and b:
			deux.append(q)
	t.ok(photo > 1 and feuille > 1 and deux.size() == 1 and deux[0] == EnigmesPavillon.CASES["E58"].values(), "PE02 E58 : la photo seule laisse %d tables possibles, la feuille seule %d, les deux une seule, la bonne" % [photo, feuille])
	var heures := EnigmesPavillon.FAITS.map(func(f): return f["heure"])
	var triees := heures.duplicate()
	triees.sort()
	var mots := []
	for a in EnigmesPavillon.AFFICHES:
		mots.append(a["mot"])
	var attendus := EnigmesPavillon.CASES["E60"].values().map(func(c): return EnigmesPavillon.PIECES["E60_" + c][0])
	t.ok(heures == triees and mots == attendus and EnigmesPavillon.LIGNES.filter(func(l): return l[2] == "").size() == 1, "PE03 les horloges donnent l'ordre de E61, les affiches celui de E60, et une seule ligne de E59 change le sens")


func _accueil(p: Pavillon) -> void:
	var e := p.enigmes
	p.ouvrir_porte("entree", false)
	_agir(e, "Valider_E57")
	var vide: bool = _dernier().contains("3 places vides")
	_poser(e, "E57_9H", "E57_JEU")
	_poser(e, "E57_11H", "E57_JARDIN")
	_poser(e, "E57_15H", "E57_CHANSON")
	_agir(e, "Valider_E57")
	var faux: bool = _dernier().contains("1 sur 3") and p.faits.is_empty() and e.contenu.size() == 3 and (e.pieces["E57_JEU"] as Objet).consomme
	# Reprendre : la pièce revient à son départ ; échanger : celle qui y était aussi.
	_agir(e, "Case_E57_15H")
	var chanson: Objet = e.pieces["E57_CHANSON"]
	var rendue: bool = not chanson.consomme and chanson.visible and chanson.global_position.distance_to(chanson.ancre_secours.origin) < 0.01
	_poser(e, "E57_9H", "E57_CHANSON")
	var jeu: Objet = e.pieces["E57_JEU"]
	var echange: bool = e.contenu["E57_9H"] == "E57_CHANSON" and not jeu.consomme and jeu.visible
	_poser(e, "E57_15H", "E58_TASSE")
	var etranger: bool = not e.contenu.has("E57_15H") and not (e.pieces["E58_TASSE"] as Objet).consomme
	t.ok(vide and faux and rendue and echange and etranger, "PE04 E57 : une erreur laisse tout en place et dit combien sont justes ; on reprend, on échange, une pièce d'un autre jeu est refusée")
	_poser(e, "E57_15H", "E57_JEU")
	_agir(e, "Valider_E57")
	await t.attendre(Pavillon.DUREE_PORTE + 0.2)
	_agir(e, "Case_E57_9H")
	t.ok(p.faits == ["E57"] and p.porte_ouverte("nord") and p.porte_ouverte("sud") and e.contenu.size() == 3 and not p.porte_ouverte("souvenirs"), "PE05 E57 : le bon programme ouvre les deux ailes et se fige")


func _seance(p: Pavillon) -> void:
	var e := p.enigmes
	# Une rotation de la bonne table respecte la feuille, pas la photo.
	for c in [["1", "PELOTE"], ["2", "TASSE"], ["3", "RADIO"], ["4", "LIVRE"]]:
		_poser(e, "E58_" + c[0], "E58_" + c[1])
	_agir(e, "Valider_E58")
	var faux: bool = _dernier().contains("Aucune pièce sur 4") and not p.faits.has("E58")
	(e.pieces["E58_LIVRE"] as Objet).rotation.y = 1.3
	t.ok(faux and _resoudre(e, "E58"), "PE06 E58 : l'ordre seul ne suffit pas ; la bonne table ouvre les souvenirs, quel que soit le sens des objets")


func _album(p: Pavillon) -> void:
	var e := p.enigmes
	_agir(e, "Valider_E59")
	var bon: bool = _dernier().contains("Marque d'abord")
	for i in EnigmesPavillon.LIGNES.size():
		if i == EnigmesPavillon.BONNE_LIGNE:
			continue
		_agir(e, "Ligne_%d" % i)
		_agir(e, "Valider_E59")
		bon = bon and _dernier().begins_with(EnigmesPavillon.LIGNES[i][2]) and not p.faits.has("E59")
	_agir(e, "Ligne_0")
	_agir(e, "Ligne_0")
	bon = bon and e.marque == -1
	t.ok(bon and _resoudre(e, "E59") and e.notes.has("N84") and e.notes.has("N85") and e.notes.has("C81"), "PE07 E59 : chaque écart de forme est expliqué sans pénalité ; seul le nombre de présents conclut, et tout est au carnet")


func _presse(p: Pavillon) -> void:
	var e := p.enigmes
	for c in [["4", "PARTI"], ["2", "TOUT"], ["1", "PERSONNE"], ["3", "BIEN"]]:
		_poser(e, "E60_" + c[0], "E60_" + c[1])
	_agir(e, "Valider_E60")
	var faux: bool = _dernier().contains("2 sur 4") and e.contenu["E60_2"] == "E60_TOUT"
	_poser(e, "E60_3", "E60_JAMAIS")
	_poser(e, "E60_2", "E60_NEST")
	for i in 4:
		_agir(e, "Lire_N%d" % (86 + i))
	_agir(e, "Valider_E60")
	t.ok(faux and p.faits.has("E60") and e.notes.has("N86") and e.notes.has("N89") and e.notes.has("C83"), "PE08 E60 : les mots se posent dans n'importe quel ordre, les mots en trop se remplacent, les affiches vont au carnet")


func _projection(p: Pavillon) -> void:
	var e := p.enigmes
	_agir(e, "Pause")
	var rien: bool = not e.en_pause
	_agir(e, "Scene_0")
	var une: bool = (e._images[0] as Node3D).visible and not (e._images[2] as Node3D).visible
	_agir(e, "Pause")
	e._process(30.0)
	var arret: bool = e.en_pause and (e._images[0] as Node3D).visible
	_agir(e, "Pause")
	e._process(EnigmesPavillon.DUREE_IMAGE + 0.1)
	var deux: bool = not (e._images[0] as Node3D).visible and (e._images[2] as Node3D).visible
	e._process(30.0)
	e._process(30.0)
	var reste: bool = (e._images[2] as Node3D).visible
	_agir(e, "Scene_0")
	var revoir: bool = (e._images[0] as Node3D).visible
	_agir(e, "Scene_1")
	var vues := 0
	for n in e._images:
		vues += int((n as Node3D).visible)
	t.ok(rien and une and arret and deux and reste and revoir and vues == 1 and e.notes.has("N90") and e.notes.has("N91"), "PE09 E61 : les scènes se projettent, se mettent en pause et se revoient ; une seule image à la fois, tout est aussi écrit au carnet")
	_agir(e, "Valider_E61")
	var vide: bool = _dernier().contains("sans rien")
	for c in [[0, 0], [1, 2], [2, 1], [3, 3]]:
		while e.ordre[c[0]] != c[1]:
			_agir(e, "Fait_%d" % c[0])
	_agir(e, "Valider_E61")
	var faux: bool = _dernier().begins_with("2 faits sur 4") and not p.faits.has("E61")
	t.ok(vide and faux and _resoudre(e, "E61") and e.notes.has("C82"), "PE10 E61 : mettre une scène après l'autre est refusé ; mêlées selon l'horloge, elles concluent")
	await t.get_tree().process_frame


func _tableau(p: Pavillon) -> void:
	var e := p.enigmes
	for c in [["VU", "OFFICIELLE"], ["RECOPIE", "PAGE"], ["MOMENT", "PROJECTION"], ["DIT", "MESSAGE"]]:
		_poser(e, "E62_" + c[0], "E62_" + c[1])
	_agir(e, "Valider_E62")
	var faux: bool = _dernier().contains("2 sur 4") and not p.faits.has("E62")
	t.ok(faux and _resoudre(e, "E62"), "PE11 E62 : l'original et la copie ne sont pas interchangeables ; le tableau complet ouvre le bureau")


func _certification(p: Pavillon) -> void:
	var e := p.enigmes
	_agir(e, "Valider_E63")
	var rien: bool = _dernier().contains("Choisis d'abord")
	_agir(e, "Choix_0")
	_agir(e, "Valider_E63")
	var accord: bool = _dernier().contains("cohérence") and e.tour == 0
	_agir(e, "Choix_3")
	_agir(e, "Valider_E63")
	var autre: bool = _dernier().contains("autre preuve") and e.tour == 0
	_agir(e, "Choix_2")
	_agir(e, "Choix_1")
	var change: bool = e.choix == 1
	_agir(e, "Valider_E63")
	var un: bool = e.tour == 1 and e.choix == -1 and not p.faits.has("E63")
	for k in [2, 3]:
		_agir(e, "Choix_%d" % k)
		_agir(e, "Valider_E63")
	t.ok(rien and accord and autre and change and un and p.faits.size() == 7, "PE12 E63 : accepter ou se tromper ne coûte rien, le choix se change avant de confirmer, trois preuves suffisent")
	var fins := [0]
	p.fin_visite.connect(func(): fins[0] += 1)
	await t.attendre(Pavillon.DUREE_PORTE + 0.2)
	var corps = t._corps_test(Vector3(177.0, 0, 14.5))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(8)
	t.ok(fins[0] == 1 and p.porte_ouverte("sortie"), "PE13 E64 : après la certification, franchir le sas termine la visite")
	corps.queue_free()


func _perdus() -> void:
	var p := await _neuf()
	var e := p.enigmes
	var cartes := [e.pieces["E62_PAGE"], e.pieces["E62_PROJECTION"]]
	var cachees: bool = not cartes[0].visible and not cartes[1].visible
	for id in ["E57", "E58", "E59"]:
		p.valider(id)
	var nord: bool = cartes[0].visible and cartes[0].actif and not cartes[1].visible
	var o: Objet = e.pieces["E60_PARTI"]
	o.deplace = true
	o.teleporter(Fab.t_pos(Vector3(200, 0, 0)))
	await t._images_physiques(5)
	o._minuteur = 2.0
	await t._images_physiques(6)
	var seul: bool = o.global_position.distance_to(o.ancre_secours.origin) < 0.05
	o.deplace = true
	o.teleporter(Fab.t_pos(Vector3(148.0, 0.05, 22.0)))
	await t._images_physiques(5)
	Jeu.recuperer_objets_perdus()
	await t._images_physiques(5)
	t.ok(cachees and nord and seul and o.global_position.distance_to(o.ancre_secours.origin) < 0.05, "PE14 les cartes du salon arrivent avec leur aile ; une pièce sortie du décor revient seule, une pièce tombée revient depuis le menu")
	# Aucune pièce ne flotte ni ne s'enfonce : une fois lâchée, elle ne bouge presque pas.
	var bougent := []
	for id in e.pieces:
		var x: Objet = e.pieces[id]
		if not x.visible or x.consomme:
			continue
		x.collision_mask = 1 | 2 | 4
		x.freeze = false
	await t.attendre(0.8)
	for id in e.pieces:
		var x: Objet = e.pieces[id]
		if x.visible and not x.consomme and x.global_position.distance_to(x.ancre_secours.origin) > 0.03:
			bougent.append(id)
	t.ok(bougent.is_empty(), "PE15 chaque pièce est bien posée sur son meuble %s" % [bougent])
	await _oter(p)


func _reprise() -> void:
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.poser("cle")
	Jeu.sauvegarder()
	Jeu.commencer_visite()
	var partie := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	var mauvais := []
	for sens in [["E57", "E58", "E59", "E60", "E61", "E62", "E63"], ["E57", "E60", "E61", "E58", "E59", "E62", "E63"]]:
		EnigmesPavillon.effacer()
		for i in sens.size():
			var p := await _neuf(true)
			if p.faits != sens.slice(0, i):
				mauvais.append("%s : %s" % [sens[i], p.faits])
			for nom in p.bloqueurs:
				var si: Array = Pavillon.PORTES[nom]["si"]
				if not si.is_empty() and p.porte_ouverte(nom) != (p.manque(si) == ""):
					mauvais.append("porte %s avant %s" % [nom, sens[i]])
			if not _resoudre(p.enigmes, sens[i]):
				mauvais.append(sens[i])
			await _oter(p)
	t.ok(mauvais.is_empty(), "PE16 la visite se reprend avant et après chaque énigme, dans les deux ordres, portes comprises %s" % [mauvais])
	# Au milieu d'une énigme : pièces posées, repères, aides, notes et position.
	EnigmesPavillon.effacer()
	var p := await _neuf(true)
	_resoudre(p.enigmes, "E57")
	_poser(p.enigmes, "E58_1", "E58_TASSE")
	_poser(p.enigmes, "E60_4", "E60_BIEN")
	_agir(p.enigmes, "Fait_2")
	_agir(p.enigmes, "Lire_N81")
	p.enigmes.demander_aide()
	p.ouvrir_porte("entree", false)
	var corps = t._corps_test(Vector3(153.0, 0, 4.0))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(4)
	p.enigmes.enregistrer()
	corps.queue_free()
	await _oter(p)
	var q := await _neuf(true)
	var e := q.enigmes
	t.ok(e.contenu["E58_1"] == "E58_TASSE" and e.contenu["E60_4"] == "E60_BIEN" and (e.pieces["E58_TASSE"] as Objet).consomme and not (e.pieces["E58_RADIO"] as Objet).consomme and e.ordre == [-1, -1, 2, -1] and e.notes.has("N81") and e.aides.size() == 1 and q.depart.distance_to(Vector3(153.0, 0, 4.0)) < 0.05 and q.porte_ouverte("entree"),
		"PE17 en pleine énigme : pièces posées, réglages, notes, aides et position sont retrouvés")
	t.ok(FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == partie and partie != "", "PE18 le fichier de la partie n'a pas changé d'un octet pendant toutes ces visites")
	# Position dans un meuble ou derrière une porte fermée.
	q.depart = Pavillon.DEPART
	q.choisir_reprise(Vector3(161.0, 0, 4.0))
	var ferme: bool = q.depart == Pavillon.DEPART
	q.choisir_reprise(Vector3(148.4, 0, 4.2))
	var devant: bool = Pavillon.place_libre(q.depart) and Pavillon.nom_zone(q.depart) == "activites" and q.volume_libre(q.depart)
	var serres := []
	for id in Pavillon.BORNES:
		var d: Vector3 = EnigmesPavillon.repere(id) * Vector3(0, 0, 0.95)
		if not Pavillon.place_libre(d) or not q.volume_libre(d):
			serres.append(id)
	t.ok(ferme and devant and serres.is_empty(), "PE19 la reprise ne met jamais le corps dans un meuble ni derrière une porte fermée %s" % [serres])
	await _oter(q)
	EnigmesPavillon.effacer()
	Jeu.finir_visite()


func _abime() -> void:
	var resultats := []
	for contenu in ["", "{", "[1,2]", "{\"version\":99,\"faits\":[\"E57\"]}",
			"{\"version\":1,\"faits\":[\"E63\",\"E62\",\"E59\",7,null],\"cases\":{\"E57_9H\":\"E57_JEU\",\"E57_11H\":\"E57_JEU\",\"E58_1\":\"E57_CHANSON\",\"X\":3,\"E62_VU\":\"E62_PAGE\"},\"ordre\":[9,-4,\"a\"],\"tour\":55,\"marque\":\"x\",\"notes\":[\"Z\",4],\"aides\":{\"E57\":88,\"Q\":1},\"duree\":-5,\"pos\":[\"a\",null],\"visites\":3}"]:
		var f := FileAccess.open(FICHIER, FileAccess.WRITE)
		f.store_string(contenu)
		f.close()
		var p := await _neuf(true)
		var e := p.enigmes
		var bon: bool = p.faits.is_empty() and p.depart == Pavillon.DEPART and e.notes.is_empty() and e.tour <= 2 and e.ordre == [-1, -1, -1, -1] and p.duree >= 0.0
		bon = bon and (e.contenu.is_empty() or e.contenu == {"E57_9H": "E57_JEU"}) and _resoudre(e, "E57")
		resultats.append(bon)
		await _oter(p)
	EnigmesPavillon.effacer()
	t.ok(resultats == [true, true, true, true, true], "PE20 un fichier de visite vide, coupé, d'une autre version ou truqué ne bloque rien %s" % [resultats])


func _menu() -> void:
	Jeu.visite = true
	var p := await _neuf()
	var e := p.enigmes
	p.valider("E57")
	var premiere := e.etape_courante()
	p.ouvrir_porte("entree", false)
	var corps = t._corps_test(Vector3(152.0, 0, 23.0))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(4)
	var ici := e.etape_courante()
	var menu := Menu.new(null)
	menu.changer_page("aides")
	for i in 3:
		for x in menu.entrees():
			if str(x["texte"]).begins_with("Demander un indice"):
				x["action"].call()
				break
	var l := menu.entrees().map(func(x): return str(x["texte"]))
	var trois: bool = l.has("• " + EnigmesPavillon.AIDES["E60"][2]) and not "|".join(l).contains("Demander")
	menu.changer_page("partie")
	for x in menu.entrees():
		if x["texte"] == "Recommencer la visite":
			x["action"].call()
			break
	var confirme := "|".join(menu.entrees().map(func(x): return str(x["texte"]))).contains("Confirmer : reprendre la visite à zéro ?")
	t.ok(premiere == "E58" and ici == "E60" and trois and confirme, "PE21 les aides suivent l'énigme du lieu, sur trois niveaux ; recommencer demande une confirmation")
	corps.queue_free()
	await _oter(p)
	Jeu.visite = false


## Tout ce qui se vise est visible depuis la place du joueur, debout et assis ; tout se lit.
func _visibles() -> void:
	var p := await _neuf()
	var e := p.enigmes
	for id in p.enigmes.pieces:
		(e.pieces[id] as Objet).activer_objet(true)
	await t._images_physiques(3)
	var espace: PhysicsDirectSpaceState3D = p.get_world_3d().direct_space_state
	var caches := []
	for nom in e.boutons:
		var b: Bouton = e.boutons[nom]
		# Le mot de la sortie n'est pas encore glissé là (RP04 le vise).
		if b.desactive:
			continue
		var place: Vector3
		if (nom as String).begins_with("Case_E58"):
			var c: Vector3 = b.global_position - EnigmesPavillon.TABLE_SEANCE
			place = EnigmesPavillon.TABLE_SEANCE + Vector3(c.x, 0, c.z) * 2.1
		else:
			place = b.global_transform * Vector3(0, 0, 0)
			var avant: Vector3 = b.global_basis.z
			avant.y = 0
			place += avant.normalized() * 0.95
		for yeux in [1.6, 1.15]:
			var oeil := Vector3(place.x, yeux, place.z)
			var q := PhysicsRayQueryParameters3D.create(oeil, oeil + (b.global_position - oeil) * 1.1, Interaction.MASQUE_MONDE | Interaction.MASQUE_INTERACTIFS)
			var r := espace.intersect_ray(q)
			if r.is_empty() or r["collider"] != b:
				caches.append("%s (%.2f)" % [nom, yeux])
	t.ok(caches.is_empty(), "PE22 chaque touche, case, feuille et affiche se vise debout et assis, rien devant %s" % [caches])
	var petites := []
	var debordent := []
	for x in p.find_children("*", "Label3D", true, false):
		var l := x as Label3D
		var haut := l.font_size * l.pixel_size
		var en_main := false
		var n: Node = l.get_parent()
		while n != null:
			en_main = en_main or n is Objet or n.name == "Posee"
			n = n.get_parent()
		if haut < (0.008 if en_main else 0.012) - 0.00001:
			petites.append(l.text.left(20))
		if l.get_parent() is Bouton and l.name == "Texte":
			var boite: Vector3 = (((l.get_parent() as Bouton).find_children("*", "CollisionShape3D", true, false)[0] as CollisionShape3D).shape as BoxShape3D).size
			for texte in ([l.text] + (EnigmesPavillon.FAITS.map(func(f): return f["court"]) if (l.get_parent().name as String).begins_with("Fait_") else [])):
				l.text = texte
				var a := l.get_aabb().size
				if a.x > boite.x - 0.01 or a.y > boite.y + 0.012:
					debordent.append("%s %.2f sur %.2f, %.3f sur %.3f" % [texte.replace("\n", " "), a.x, boite.x, a.y, boite.y])
	t.ok(petites.is_empty() and debordent.is_empty(), "PE23 textes : 12 mm au moins sur le décor, 8 mm en main, et aucune touche ne déborde %s %s" % [petites, debordent])
	await _oter(p)
