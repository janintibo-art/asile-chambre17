class_name TestsPerimetreEnigmes
extends RefCounted
## Tests de la v78 : les énigmes d'« Au-delà du périmètre » (E73 à E80), leurs aides, le carnet et la
## reprise de la visite. Groupe « perimetre78 ».

const FICHIER := "user://test_visite_perimetre.json"

var t: Node
var messages: Array = []


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Au-delà du périmètre : énigmes (v78) --")
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	var chemin_avant := EnigmesPerimetre.CHEMIN
	EnigmesPerimetre.CHEMIN = FICHIER
	EnigmesPerimetre.effacer()
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	Jeu.message.connect(_sur_message)
	_donnees()
	_solutions()
	var p := await _neuf()
	await _visibles(p)
	_registre(p)
	_balises(p)
	_eau(p)
	_wagons(p)
	_horloge(p)
	_pommiers(p)
	_longue_vue(p)
	await _barriere(p)
	await _oter(p)
	await _reprise()
	await _abime()
	await _menu()
	Jeu.message.disconnect(_sur_message)
	EnigmesPerimetre.effacer()
	EnigmesPerimetre.CHEMIN = chemin_avant
	Jeu.en_vr = vr_avant
	Jeu.niveau = niveau_avant if is_instance_valid(niveau_avant) else null
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


func _sur_message(texte: String, _duree: float) -> void:
	messages.append(texte)


func _dernier() -> String:
	return "" if messages.is_empty() else str(messages[-1])


func _neuf(persistant := false) -> Perimetre:
	var p := Perimetre.new()
	t.add_child(p)
	Jeu.niveau = p
	if persistant:
		p.enigmes.persistant = true
		p.enigmes.reprendre()
	await t._images_physiques(3)
	return p


func _oter(p: Perimetre) -> void:
	p.queue_free()
	await t.get_tree().process_frame


## L'action du joueur, comme la gâchette ou la touche E.
func _agir(e: EnigmesPerimetre, bouton: String, tenu: Objet = null) -> void:
	Interaction.utiliser_sur(e.boutons[bouton], tenu)


func _envoyer(e: EnigmesPerimetre, de: int, vers: int) -> void:
	_agir(e, "Voie_%d" % de)
	_agir(e, "Voie_%d" % vers)


## Résout une étape par les gestes du joueur seulement.
func _resoudre(e: EnigmesPerimetre, id: String) -> bool:
	match id:
		"E73":
			if e.sortie != EnigmesPerimetre.BONNE_SORTIE:
				_agir(e, "Sortie_%d" % EnigmesPerimetre.BONNE_SORTIE)
		"E74":
			_agir(e, "Effacer_E74")
			for n in EnigmesPerimetre.SENTIER:
				_agir(e, "Balise_%d" % n)
		"E75":
			for i in 5:
				if e.vannes[i] != [1, 0, 1, 1, 0][i]:
					_agir(e, "Vanne_%d" % i)
		"E76":
			_agir(e, "Remettre")
			for m in [[0, 1], [0, 2], [0, 1], [0, 3], [2, 3], [1, 3], [1, 3]]:
				_envoyer(e, m[0], m[1])
		"E77":
			while e.minutes < 380:
				_agir(e, "Plus10")
			while e.minutes != 389:
				_agir(e, "Plus1" if e.minutes < 389 else "Moins1")
		"E78":
			for c in EnigmesPerimetre.BONNES:
				if e.contenu.get(c, "") != EnigmesPerimetre.BONNES[c]:
					var ou = e.contenu.find_key(EnigmesPerimetre.BONNES[c])
					if ou != null:
						_agir(e, "Case_" + str(ou))
					_agir(e, "Case_" + c, e.pieces[EnigmesPerimetre.BONNES[c]])
		"E79":
			for i in 3:
				while e.cap != EnigmesPerimetre.REPERES[i][1]:
					_agir(e, "Tourner_d")
				if e.reperes[i] != e.cap:
					_agir(e, "Repere_%d" % i)
		"E80":
			_agir(e, "Effacer_E80")
			for a in EnigmesPerimetre.COUPURES:
				_agir(e, "Appareil_" + a)
	_agir(e, "Valider_" + id)
	return e.lieu.faits.has(id)


func _donnees() -> void:
	var defauts := []
	for id in EnigmesPerimetre.ETAPES:
		if EnigmesPerimetre.AIDES[id].size() != 3 or not Perimetre.BORNES.has(id) or not Perimetre.OBJECTIFS.has(id):
			defauts.append(id)
	for id in EnigmesPerimetre.NOTES:
		if str(EnigmesPerimetre.NOTES[id][1]).length() < 30 or DonneesControle.NOTES.has(id):
			defauts.append(id)
	# Les marques et les étiquettes tombent sur de vrais arbres.
	for n in EnigmesPerimetre.BALISES:
		var q: Vector2 = EnigmesPerimetre.BALISES[n]
		if not Perimetre.ARBRES.any(func(a): return a[1] == "PeBouleau" and is_equal_approx(a[2], q.x) and is_equal_approx(a[3], q.y)):
			defauts.append("bouleau %d" % n)
	for q in EnigmesPerimetre.POMMIERS:
		if not Perimetre.ARBRES.any(func(a): return a[1] == "PePommier" and is_equal_approx(a[2], q.x) and is_equal_approx(a[3], q.y)):
			defauts.append("pommier %s" % q)
	t.ok(defauts.is_empty() and EnigmesPerimetre.ETAPES == Perimetre.BORNES.keys(), "PE01 huit énigmes, chacune avec son poste, son objectif et trois aides ; notes lisibles, marques sur de vrais arbres %s" % [defauts])


## Chaque énigme n'a qu'une réponse, et tout ce qu'il faut pour la trouver est dans le décor.
func _solutions() -> void:
	var lignes := range(EnigmesPerimetre.SORTIES.size()).filter(func(i):
		var s: Array = EnigmesPerimetre.SORTIES[i]
		return EnigmesPerimetre.BOTTES_VIDES.has(s[2]) and EnigmesPerimetre.LANTERNES_VIDES.has(s[3]) and not EnigmesPerimetre.EXPLIQUEES.has(s[2]) and not EnigmesPerimetre.EXPLIQUEES.has(s[3]))
	var niveaux := {}
	for m in 32:
		var n := EnigmesPerimetre.NIVEAU_PLEIN
		for i in 5:
			n += int(m >> i & 1) * int(EnigmesPerimetre.VANNES[i][1])
		niveaux[n] = niveaux.get(n, 0) + 1
	var bas: int = niveaux.keys().min()
	var haut: int = niveaux.keys().max()
	t.ok(lignes == [EnigmesPerimetre.BONNE_SORTIE] and niveaux[EnigmesPerimetre.NIVEAU_VOULU] == 1 and bas >= 0 and haut < 130, "PE02 E73 : une seule sortie sans ses bottes ni sa lanterne ; E75 : une seule façon d'atteindre le trait rouge, sans déborder ni vider l'étang %s" % [[bas, haut]])
	# E74 : du bois, chaque flèche montre l'arbre suivant et aucun autre arbre marqué ne la gêne.
	var flous := []
	for i in EnigmesPerimetre.SENTIER.size() - 1:
		var a: Vector2 = EnigmesPerimetre.BALISES[EnigmesPerimetre.SENTIER[i]]
		var b: Vector2 = EnigmesPerimetre.BALISES[EnigmesPerimetre.SENTIER[i + 1]]
		var vers := Fab.t_pos(Vector3.ZERO, Vector3(0, EnigmesPerimetre.angle_fleche(b - a), 0)) * Vector3.RIGHT
		if Vector2(vers.x, vers.z).distance_to((b - a).normalized()) > 0.001:
			flous.append(EnigmesPerimetre.SENTIER[i])
		for n in EnigmesPerimetre.BALISES:
			var c: Vector2 = EnigmesPerimetre.BALISES[n] - a
			if EnigmesPerimetre.BALISES[n] in [a, b]:
				continue
			if absf(rad_to_deg((b - a).angle_to(c))) < 15.0 and c.length() < (b - a).length() * 1.6:
				flous.append("%d vers %d" % [EnigmesPerimetre.SENTIER[i], n])
	t.ok(flous.is_empty(), "PE03 E74 : chaque flèche montre bien le bouleau suivant, et lui seul %s" % [flous])
	# E76 : tous les rangements possibles, en un parcours complet.
	var vus := {}
	var file := [[EnigmesPerimetre.DEPART_WAGONS.duplicate(), [], [], []]]
	var arrivees := {}
	while not file.is_empty():
		var v: Array = file.pop_back()
		if vus.has(str(v)):
			continue
		vus[str(v)] = true
		if (v[3] as Array).size() == 4:
			arrivees[str(v[3])] = true
		for de in 3:
			for a in [1, 2, 3]:
				if a == de or (v[de] as Array).is_empty() or (a < 3 and (v[a] as Array).size() >= EnigmesPerimetre.PLACES_GARAGE):
					continue
				var w: Array = v.duplicate(true)
				(w[a] as Array).append((w[de] as Array).pop_back())
				file.append(w)
	var ordres := []
	var noms: Array = EnigmesPerimetre.WAGONS.keys()
	for a in noms:
		for b in noms:
			for c in noms:
				for d in noms:
					var o := [a, b, c, d]
					if {a: 1, b: 1, c: 1, d: 1}.size() == 4 and o[0] == "LAIT" and o[3] == "VIDE" and o.find("COURRIER") < o.find("CHARBON"):
						ordres.append(o)
	t.ok(ordres == [EnigmesPerimetre.ARRIVEE] and arrivees.has(str(EnigmesPerimetre.ARRIVEE)) and arrivees.size() > 3, "PE04 E76 : les trois règles ne laissent qu'un ordre, et les deux garages suffisent pour l'obtenir (%d ordres possibles)" % arrivees.size())
	# E78 : l'arbre le plus proche de chaque indice est le bon.
	var ruches := Vector2(269.4, 9.4)
	var indices := {0: ruches, 1: Vector2(285.2, 11.0), 2: Vector2(281, 21), 3: Vector2(Perimetre.BORNES["E78"]["pos"].x, Perimetre.BORNES["E78"]["pos"].z)}
	var ambigus := []
	for k in indices:
		var d := EnigmesPerimetre.POMMIERS.map(func(q): return q.distance_to(indices[k]))
		var tri := d.duplicate()
		tri.sort()
		if d[k] != tri[0] or tri[1] - tri[0] < 1.2:
			ambigus.append("%d : %s" % [k + 1, d])
	t.ok(ambigus.is_empty(), "PE05 E78 : chaque étiquette désigne l'arbre le plus proche de son indice, sans hésitation %s" % [ambigus])
	# E79 : les directions notées sont celles où sont vraiment les choses.
	var ecarts := []
	for c in EnigmesPerimetre.VISEES:
		var v: Vector3 = EnigmesPerimetre.VISEES[c][0] - EnigmesPerimetre.OEIL
		if absf(rad_to_deg(Vector2(v.x, v.z).angle_to(Vector2(EnigmesPerimetre.direction(c).x, EnigmesPerimetre.direction(c).z)))) > 15.0:
			ecarts.append(c)
	# E80 : un seul ordre respecte les cinq surveillances.
	var suite := []
	for i in 5:
		var libres := EnigmesPerimetre.GARDIENS.keys().filter(func(a): return not suite.has(a) and (EnigmesPerimetre.GARDIENS[a] == "" or suite.has(EnigmesPerimetre.GARDIENS[a])))
		if libres.size() == 1:
			suite.append(libres[0])
	t.ok(ecarts.is_empty() and suite == EnigmesPerimetre.COUPURES and EnigmesPerimetre.HEURE_CAR == 6 * 60 + 12, "PE06 E79 : les trois directions sont les vraies ; E80 : un seul ordre possible %s" % [ecarts])


func _registre(p: Perimetre) -> void:
	var e := p.enigmes
	p.ouvrir_porte("dehors", false)
	_agir(e, "Valider_E73")
	var vide := _dernier().contains("Choisis d'abord")
	_agir(e, "Sortie_0")
	_agir(e, "Valider_E73")
	var bottes := _dernier() == "Les bottes 43 sont à leur place."
	_agir(e, "Sortie_1")
	_agir(e, "Valider_E73")
	var lanterne := _dernier() == "La lanterne 5 est à son crochet."
	_agir(e, "Sortie_3")
	_agir(e, "Valider_E73")
	var deux := _dernier().contains("sont à leur place") and p.faits.is_empty()
	_agir(e, "Valider_E80")
	var loin := _dernier() == Perimetre.MANQUE["E79"]
	t.ok(vide and bottes and lanterne and deux and loin and _resoudre(e, "E73") and e.notes.has("C101") and p._en_ouverture.has("quai") and p._en_ouverture.has("bois") and p._en_ouverture.has("voie"), "PE07 E73 : le registre dit pourquoi une ligne ne va pas ; la bonne ouvre le quai et les deux chemins")


func _balises(p: Perimetre) -> void:
	var e := p.enigmes
	_agir(e, "Balise_3")
	_agir(e, "Valider_E74")
	var depart := _dernier().contains("DÉPART")
	_agir(e, "Balise_3")
	for n in [4, 7, 5]:
		_agir(e, "Balise_%d" % n)
	_agir(e, "Balise_7")
	var double := _dernier().contains("déjà") and e.chemin == [4, 7, 5]
	_agir(e, "Valider_E74")
	var faux := _dernier().contains("Jusqu'au bouleau 7")
	_agir(e, "Balise_5")
	_agir(e, "Valider_E74")
	var court := _dernier().contains("continue après le bouleau 7") and e.chemin == [4, 7]
	t.ok(depart and double and faux and court and _resoudre(e, "E74") and e.notes.has("C102"), "PE08 E74 : le poste dit jusqu'où le chemin est juste, un arbre s'enlève en appuyant dessus")


func _eau(p: Perimetre) -> void:
	var e := p.enigmes
	var plein := p._eau.position.y
	_agir(e, "Vanne_3")
	var monte: bool = e.niveau() == 115 and p._eau.position.y > plein
	_agir(e, "Valider_E75")
	var haut := _dernier().contains("trop haute de 75")
	for i in 3:
		_agir(e, "Vanne_%d" % i)
	_agir(e, "Valider_E75")
	var bas := _dernier().contains("trop basse de 20")
	_agir(e, "Vanne_1")
	var barque := p._barque.position.y
	t.ok(monte and haut and bas and e.niveau() == 40 and p._eau.position.y < -0.6 and barque < -0.5 and _resoudre(e, "E75") and e.notes.has("C103") and p._en_ouverture.has("raccourci"), "PE09 E75 : l'eau suit les vannes, la barque suit l'eau, et le poste dit de combien il s'en faut")


func _wagons(p: Perimetre) -> void:
	var e := p.enigmes
	_agir(e, "Voie_1")
	var rien: bool = e.voie == -1 and _dernier().contains("pas de wagon")
	_agir(e, "Voie_0")
	_agir(e, "Voie_0")
	var repose: bool = e.voie == -1
	_envoyer(e, 0, 1)
	_envoyer(e, 0, 1)
	_envoyer(e, 0, 1)
	var plein: bool = _dernier().contains("plein") and e.voie == 0 and (e.voies[1] as Array).size() == 2
	_agir(e, "Voie_3")
	_agir(e, "Valider_E76")
	var tot := _dernier().contains("CHARBON est arrivé trop tôt")
	_agir(e, "Voie_3")
	var arrive := _dernier().contains("ne repart pas")
	_agir(e, "Remettre")
	var remis: bool = e.voies[0] == EnigmesPerimetre.DEPART_WAGONS and e.voies[3] == []
	_agir(e, "Valider_E76")
	var manque := _dernier().contains("4 wagons")
	t.ok(rien and repose and plein and tot and arrive and remis and manque and not e._feu.visible and _resoudre(e, "E76") and e._feu.visible, "PE10 E76 : garage plein, wagon arrivé trop tôt, tout s'explique et se remet en place ; le signal passe au vert à la fin")


func _horloge(p: Perimetre) -> void:
	var e := p.enigmes
	_agir(e, "Plus10")
	for i in 2:
		_agir(e, "Plus1")
	_agir(e, "Valider_E77")
	var village: bool = e.minutes == 372 and _dernier().contains("l'heure du village")
	for i in 17:
		_agir(e, "Moins1")
	_agir(e, "Valider_E77")
	var retard := _dernier().contains("autre sens")
	var texte: String = (e._textes["Heure"] as Label3D).text
	t.ok(village and retard and texte == "5 h 55" and _resoudre(e, "E77") and (e._textes["Heure"] as Label3D).text == "6 h 29" and e.notes.has("C104"), "PE11 E77 : l'heure du village et l'erreur de sens ont leur réponse ; 6 h 29 est la bonne")


func _pommiers(p: Perimetre) -> void:
	var e := p.enigmes
	_agir(e, "Valider_E78")
	var vide := _dernier().contains("4 étiquettes")
	_agir(e, "Case_E78_5", e.pieces["E78_REINETTE"])
	_agir(e, "Case_E78_2", e.pieces["E78_CALVILLE"])
	_agir(e, "Case_E78_3", e.pieces["E78_COURTPENDU"])
	_agir(e, "Case_E78_4", e.pieces["E78_BOSKOOP"])
	_agir(e, "Valider_E78")
	var une := _dernier().begins_with("1 étiquette sur 4") and e.contenu.size() == 4
	_agir(e, "Case_E78_5")
	var o: Objet = e.pieces["E78_REINETTE"]
	var rendue: bool = not o.consomme and o.global_position.distance_to(o.ancre_secours.origin) < 0.01
	_agir(e, "Case_E78_3", o)
	var echange: bool = e.contenu["E78_3"] == "E78_REINETTE" and not (e.pieces["E78_COURTPENDU"] as Objet).consomme
	t.ok(vide and une and rendue and echange and _resoudre(e, "E78") and not e.contenu.has("E78_5") and e.notes.has("C105"), "PE12 E78 : une étiquette mal accrochée reste, se reprend ou s'échange ; le cinquième arbre finit sans étiquette")


func _longue_vue(p: Perimetre) -> void:
	var e := p.enigmes
	_agir(e, "Valider_E79")
	var vide := _dernier().contains("3 phrases")
	_agir(e, "Tourner_g")
	var tour: bool = e.cap == 11 and (e._textes["Cap"] as Label3D).text == "330°"
	for i in 3:
		_agir(e, "Repere_%d" % i)
	_agir(e, "Valider_E79")
	var faux := _dernier().contains("CE QUI SURVEILLE")
	var regarde := -e._camera.global_basis.z
	t.ok(vide and tour and faux and Vector2(regarde.x, regarde.z).angle_to(Vector2(EnigmesPerimetre.direction(11).x, EnigmesPerimetre.direction(11).z)) < 0.01 and _resoudre(e, "E79"), "PE13 E79 : l'oculaire regarde là où l'on tourne la longue-vue, et chaque phrase fausse est nommée")


func _barriere(p: Perimetre) -> void:
	var e := p.enigmes
	_agir(e, "Appareil_LAMPE")
	_agir(e, "Valider_E80")
	var tot := _dernier().contains("projecteur le surveille encore")
	_agir(e, "Appareil_LAMPE")
	_agir(e, "Appareil_PROJECTEUR")
	_agir(e, "Valider_E80")
	var court := _dernier().contains("4 appareils")
	var lampe := p.lumieres.get_node("Projecteur") as Light3D
	var allume := lampe.visible
	var bon := _resoudre(e, "E80")
	_agir(e, "Effacer_E80")
	await t.attendre(Perimetre.DUREE_PORTE + 0.2)
	var corps = t._corps_test(Vector3(324.8, 0, 14.5))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(8)
	corps.queue_free()
	var r := p.rapport
	t.ok(tot and court and allume and bon and not lampe.visible and e.ordre == EnigmesPerimetre.COUPURES and p.chapitre_fini and r["notes"] == e.notes.size() and e.notes.has("C106") and Fin.texte_perimetre(r).contains("pointure 41"),
		"PE14 E80 : un appareil encore surveillé est refusé, le projecteur s'éteint ; l'abribus finit la visite et fige le rapport")


func _reprise() -> void:
	EnigmesPerimetre.effacer()
	var p := await _neuf(true)
	var e := p.enigmes
	p.ouvrir_porte("dehors", false)
	for id in ["E73", "E76"]:
		_resoudre(e, id)
	await t.attendre(Perimetre.DUREE_PORTE + 0.2)
	_agir(e, "Balise_4")
	_agir(e, "Vanne_0")
	_agir(e, "Plus10")
	_agir(e, "Case_E78_4", e.pieces["E78_BOSKOOP"])
	_agir(e, "Tourner_d")
	_agir(e, "Repere_1")
	_agir(e, "Appareil_MOTEUR")
	e.lire("N105")
	var corps = t._corps_test(Vector3(279.0, 0, 26.0))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(4)
	# À la halte, l'aide parle de l'horloge, pas des balises de l'autre chemin.
	e.demander_aide()
	var ecrit := e.enregistrer()
	corps.queue_free()
	await _oter(p)
	var q := await _neuf(true)
	var f := q.enigmes
	t.ok(ecrit and q.faits == ["E73", "E76"] and q.porte_ouverte("halte") and q.porte_ouverte("bois") and not q.porte_ouverte("etang") and not q.porte_ouverte("raccourci") and f.sortie == 2 and f.chemin == [4] and f.vannes == [1, 0, 0, 0, 0] and f.voies[3] == EnigmesPerimetre.ARRIVEE and f.minutes == 370 and f.contenu == {"E78_4": "E78_BOSKOOP"} and f.cap == 1 and f.reperes == [-1, 1, -1] and f.ordre == ["MOTEUR"] and f.aides == {"E77": 1} and f.notes.has("N105") and q.depart.distance_to(Vector3(279.0, 0, 26.0)) < 0.1,
		"PE15 la visite reprend au même endroit, avec ses étapes, ses réglages, ses étiquettes, son carnet et ses aides ; l'aide suit le chemin où l'on est")
	for id in ["E74", "E75", "E77", "E78", "E79", "E80"]:
		_resoudre(f, id)
	var fini: bool = q.faits.size() == 8
	await _oter(q)
	var z := await _neuf(true)
	t.ok(fini and z.faits.size() == 8 and z.porte_ouverte("route") and z.porte_ouverte("raccourci") and z.etape_courante() == "" and z.enigmes.niveau() == 40, "PE16 une visite reprise va jusqu'au bout, et tout est retrouvé figé")
	await _oter(z)


func _abime() -> void:
	var bons := []
	for contenu in ["", "pas du json", "[]", JSON.stringify({"version": 99, "faits": ["E73"]})]:
		_ecrire(contenu)
		var p := await _neuf(true)
		bons.append(p.faits.is_empty() and p.depart == Perimetre.DEPART)
		await _oter(p)
	_ecrire(JSON.stringify({"version": 1, "faits": ["E75", "E73", 4, "E99", "E73"], "sortie": 40, "chemin": [4, 4, 99, "x", 7], "vannes": [1, 9, "x", null, -3], "voies": [["LAIT", "LAIT"], ["VIDE"], [], ["CHARBON"]],
		"minutes": 99999, "longue_vue": -4, "reperes": "non", "ordre": ["MOTEUR", 3, "MOTEUR"], "cases": {"E78_1": "E78_BOSKOOP", "E78_2": "E78_BOSKOOP", "Z": 3}, "notes": ["N101", 7, "Z"], "aides": {"E74": 50, "Q": 1}, "duree": "x", "pos": [320.0, 14.0], "visites": 7}))
	var p := await _neuf(true)
	var e := p.enigmes
	var limites: bool = e.sortie == 2 and e.chemin == [4, 7] and e.vannes == [1, 1, 0, 0, 0] and e.voies[0] == EnigmesPerimetre.DEPART_WAGONS and e.minutes == 719 and e.cap == 0 and e.reperes == [-1, -1, -1] and e.ordre == ["MOTEUR"]
	t.ok(not bons.has(false) and p.faits == ["E73"] and limites and e.contenu == {"E78_1": "E78_BOSKOOP"} and e.notes == ["N101", "C101"] and e.aides == {"E74": 3} and p.depart == Perimetre.DEPART,
		"PE17 un fichier abîmé ne casse rien : valeurs fausses ignorées, étape sans la précédente aussi, et on ne reprend jamais dans un lieu fermé %s" % [bons])
	e.minutes = 360
	for id in ["E74", "E75", "E76", "E77", "E78", "E79", "E80"]:
		_resoudre(e, id)
	var vrai := EnigmesPerimetre.CHEMIN
	EnigmesPerimetre.CHEMIN = "user://dossier_absent/visite.json"
	var refuse: bool = not e.enregistrer() and e.echec and not e.gardee()
	EnigmesPerimetre.CHEMIN = vrai
	t.ok(p.faits.size() == 8 and refuse and e.enregistrer() and not e.echec, "PE18 après une reprise abîmée tout reste faisable ; une écriture ratée est signalée, puis réussie")
	await _oter(p)
	EnigmesPerimetre.effacer()


func _ecrire(contenu: String) -> void:
	var f := FileAccess.open(FICHIER, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()


func _menu() -> void:
	var p := await _neuf()
	Jeu.visite = true
	var menu := Menu.new(null)
	menu.changer_page("aides")
	var avant := menu.entrees().size()
	p.enigmes.demander_aide()
	var un: String = "|".join(menu.entrees().map(func(x): return str(x["texte"])))
	for i in 3:
		p.enigmes.demander_aide()
	var trois := menu.entrees().size()
	for id in EnigmesPerimetre.NOTES:
		p.enigmes.lire(id)
	menu.changer_page("carnet")
	var carnet: String = "|".join(menu.entrees().map(func(x): return str(x["texte"])))
	Jeu.visite = false
	t.ok(avant == 3 and un.contains(EnigmesPerimetre.AIDES["E73"][0]) and un.contains("niveau 2 sur 3") and trois == 5 and carnet.contains("Relire : "), "PE19 menu de la visite : trois niveaux d'aide, et chaque document lu se relit au carnet")
	await _oter(p)


## Chaque bouton est à portée et rien ne le cache, depuis un endroit où le joueur tient debout.
func _visibles(p: Perimetre) -> void:
	var caches := []
	var bas := []
	for nom in p.enigmes.boutons:
		var b: Bouton = p.enigmes.boutons[nom]
		var c := b.global_position
		if c.y < 0.85 or c.y > 2.1:
			bas.append(nom)
		var devant := b.global_basis.z.normalized()
		var q := PhysicsRayQueryParameters3D.create(c + devant * 0.7, c, 0xFFFFFFFF)
		q.collide_with_areas = true
		var r := p.get_world_3d().direct_space_state.intersect_ray(q)
		if not r.is_empty() and r["collider"] != b and not b.is_ancestor_of(r["collider"]):
			caches.append("%s par %s" % [nom, r["collider"].name])
		if not [0.75, 0.95, 1.15].any(func(d): return p.volume_libre(Vector3(c.x, 0, c.z) + devant * d)):
			caches.append(nom + " : pas de place devant")
	var loin := []
	for id in p.enigmes.pieces:
		var o: Objet = p.enigmes.pieces[id]
		if o.global_position.distance_to(o.ancre_secours.origin) > 0.05:
			loin.append(id)
	t.ok(caches.is_empty() and bas.is_empty() and loin.is_empty(), "PE20 tout ce qui se touche est visible, à bonne hauteur, avec de la place devant ; les étiquettes restent sur le bureau %s %s %s" % [caches, bas, loin])
