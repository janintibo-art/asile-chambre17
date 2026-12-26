class_name TestsControleEnigmes
extends RefCounted
## Tests de la v74 : les énigmes du centre de contrôle (E65 à E72), leurs aides, le carnet et la
## reprise de la visite. Groupe « controle74 ».

const FICHIER := "user://test_visite_controle.json"

var t: Node
var messages: Array = []


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Centre de contrôle : énigmes (v74) --")
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	var chemin_avant := EnigmesControle.CHEMIN
	EnigmesControle.CHEMIN = FICHIER
	EnigmesControle.effacer()
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	Jeu.message.connect(_sur_message)
	_donnees()
	var p := await _neuf()
	_planning(p)
	_relais(p)
	_bandes(p)
	_traces(p)
	_calendrier(p)
	_conclusions(p)
	await _choix(p)
	await _oter(p)
	await _reprise()
	await _abime()
	await _menu()
	await _visibles()
	Jeu.message.disconnect(_sur_message)
	EnigmesControle.effacer()
	EnigmesControle.CHEMIN = chemin_avant
	Jeu.en_vr = vr_avant
	Jeu.niveau = niveau_avant if is_instance_valid(niveau_avant) else null
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


func _sur_message(texte: String, _duree: float) -> void:
	messages.append(texte)


func _dernier() -> String:
	return "" if messages.is_empty() else str(messages[-1])


func _neuf(persistant := false) -> CentreControle:
	var p := CentreControle.new()
	t.add_child(p)
	Jeu.niveau = p
	if persistant:
		p.enigmes.persistant = true
		p.enigmes.reprendre()
	await t._images_physiques(3)
	return p


func _oter(p: CentreControle) -> void:
	p.queue_free()
	await t.get_tree().process_frame


## L'action du joueur, comme la gâchette ou la touche E.
func _agir(e: EnigmesControle, bouton: String, tenu: Objet = null) -> void:
	Interaction.utiliser_sur(e.boutons[bouton], tenu)


func _poser(e: EnigmesControle, case_id: String, piece: String) -> void:
	var ou = e.contenu.find_key(piece)
	if ou == case_id:
		return
	if ou != null:
		_agir(e, "Case_" + str(ou))
	_agir(e, "Case_" + case_id, e.pieces[piece])


func _relier(e: EnigmesControle, l: int, p: int) -> void:
	_agir(e, "Ligne_%d" % l)
	_agir(e, "Prise_%d" % p)


## Résout une étape par les gestes du joueur seulement.
func _resoudre(e: EnigmesControle, id: String) -> bool:
	for c in EnigmesControle.CASES.get(id, {}):
		_poser(e, "%s_%s" % [id, c], "%s_%s" % [id, EnigmesControle.CASES[id][c]])
	match id:
		"E66":
			for i in 4:
				_relier(e, i, range(4).filter(func(p): return EnigmesControle._compatible(i, p))[0])
		"E68":
			if e.negatif[2] == 1:
				_agir(e, "Retourner")
			while e.negatif[0] != 0:
				_agir(e, "Gauche" if e.negatif[0] > 0 else "Droite")
			while e.negatif[1] != 0:
				_agir(e, "Bas" if e.negatif[1] > 0 else "Haut")
			if e.place != EnigmesControle.PLACE_EFFACEE:
				_agir(e, "Place_%d" % EnigmesControle.PLACE_EFFACEE)
		"E69":
			for i in 6:
				while e.natures[i] != EnigmesControle.DOCUMENTS[i][2]:
					_agir(e, "Nature_%d" % i)
		"E70":
			if e.gardee_c != EnigmesControle.BONNE_CONCLUSION:
				_agir(e, "Garder_%d" % EnigmesControle.BONNE_CONCLUSION)
		"E71":
			_agir(e, "Choix_1")
	_agir(e, "Valider_" + id)
	return e.centre.faits.has(id)


func _donnees() -> void:
	var defauts := []
	for etape in EnigmesControle.ETAPES:
		if EnigmesControle.AIDES[etape].size() != 3 or not CentreControle.BORNES.has(etape):
			defauts.append(etape)
	for etape in EnigmesControle.CASES:
		var vues := {}
		for c in EnigmesControle.CASES[etape]:
			var id := "%s_%s" % [etape, EnigmesControle.CASES[etape][c]]
			vues[id] = true
			if not EnigmesControle.PIECES.has(id) or not EnigmesControle.NOMS_CASES.has("%s_%s" % [etape, c]):
				defauts.append(id)
		if vues.size() != EnigmesControle.CASES[etape].size():
			defauts.append(etape + " : pièce en double")
	t.ok(defauts.is_empty() and EnigmesControle.ETAPES == CentreControle.BORNES.keys(), "CE01 sept énigmes, chacune avec son poste, ses pièces et ses trois niveaux d'aide %s" % [defauts])
	var uniques := range(4).map(func(i): return range(4).filter(func(p): return EnigmesControle._compatible(i, p)))
	var prises := {}
	for u in uniques:
		if u.size() == 1:
			prises[u[0]] = true
	t.ok(prises.size() == 4, "CE02 E66 : les deux règles donnent une seule prise à chaque ligne, et chaque prise ne sert qu'une fois %s" % [uniques])
	# E67 : les formes suffisent à donner l'ordre, sans lire ni entendre.
	var ordre := []
	var fin := ""
	for i in 5:
		var suite := EnigmesControle.BANDES.keys().filter(func(b): return not ordre.has(b) and EnigmesControle.BANDES[b][0] == fin)
		if suite.size() == 1:
			ordre.append(suite[0])
			fin = EnigmesControle.BANDES[suite[0]][1]
	t.ok(ordre == EnigmesControle.CASES["E67"].values() and fin == "", "CE03 E67 : les formes aux deux bouts donnent un seul ordre, le bon %s" % [ordre])
	var parnature := [0, 0, 0]
	for d in EnigmesControle.DOCUMENTS:
		parnature[d[2]] += 1
	var tailles := {}
	for h in EnigmesControle.TAILLES:
		tailles[h] = true
	t.ok(parnature == [2, 2, 2] and tailles.size() == 5 and EnigmesControle.NEGATIF_DEPART[2] == 1, "CE04 E69 : deux documents de chaque nature ; E68 : cinq silhouettes différentes et un négatif qui commence à l'envers")


func _planning(p: CentreControle) -> void:
	var e := p.enigmes
	p.ouvrir_porte("entree", false)
	_agir(e, "Valider_E65")
	var vide: bool = _dernier().contains("4 places vides")
	_poser(e, "E65_1", "E65_VOIX")
	_poser(e, "E65_2", "E65_FILS")
	_poser(e, "E65_3", "E65_COPIE")
	_poser(e, "E65_4", "E65_REPONSES")
	_agir(e, "Valider_E65")
	var faux: bool = _dernier().contains("2 sur 4") and p.faits.is_empty() and e.contenu.size() == 4
	_agir(e, "Case_E65_1")
	var o: Objet = e.pieces["E65_VOIX"]
	var rendu: bool = not o.consomme and o.visible and o.global_position.distance_to(o.ancre_secours.origin) < 0.01
	_poser(e, "E65_1", "E67_A")
	var etranger: bool = not e.contenu.has("E65_1") and not (e.pieces["E67_A"] as Objet).consomme
	_poser(e, "E65_2", "E65_VOIX")
	var echange: bool = e.contenu["E65_2"] == "E65_VOIX" and not (e.pieces["E65_FILS"] as Objet).consomme
	t.ok(vide and faux and rendu and etranger and echange, "CE05 E65 : une erreur laisse tout en place et dit combien sont justes ; on reprend, on échange, une pièce d'ailleurs est refusée")
	var bon := _resoudre(e, "E65")
	_agir(e, "Case_E65_1")
	t.ok(bon and e.contenu.size() == 4 and p._en_ouverture.has("relais"), "CE06 E65 : le bon planning ouvre les relais et se fige")


func _relais(p: CentreControle) -> void:
	var e := p.enigmes
	_agir(e, "Prise_0")
	var sans: bool = _dernier().contains("Prends d'abord") and e.fils == [-1, -1, -1, -1]
	# Chaque ligne dans la prise qui lui ressemble : rien ne passe, rien n'est perdu.
	for i in 4:
		_relier(e, i, range(4).filter(func(q): return EnigmesControle.LIGNES[i][0] == EnigmesControle.PRISES[q][0] and EnigmesControle.LIGNES[i][1] == EnigmesControle.PRISES[q][1])[0])
	var places := e.fils.duplicate()
	_agir(e, "Valider_E66")
	var faux: bool = _dernier().contains("Aucune ligne") and e.fils == places and not places.has(-1)
	# Une prise déjà prise se libère, une ligne reprise se débranche.
	_relier(e, 0, places[1])
	var libre: bool = e.fils[0] == places[1] and e.fils[1] == -1
	_agir(e, "Valider_E66")
	libre = libre and _dernier().contains("1 ligne sans prise")
	t.ok(sans and faux and libre and _resoudre(e, "E66"), "CE07 E66 : relier au plus ressemblant ne passe pas ; une prise n'a qu'un fil, et les deux règles suffisent")


func _bandes(p: CentreControle) -> void:
	var e := p.enigmes
	for i in 5:
		_poser(e, "E67_%d" % (i + 1), "E67_" + "ABCDE"[i])
	_agir(e, "Valider_E67")
	var faux: bool = _dernier().contains("sur 5") and not p.faits.has("E67")
	t.ok(faux and _resoudre(e, "E67") and e.notes.has("N99") and e.texte_note("N99").count("Bande") == 5, "CE08 E67 : les cinq bandes se recollent, et la transcription complète reste au carnet")


func _traces(p: CentreControle) -> void:
	var e := p.enigmes
	_agir(e, "Place_3")
	_agir(e, "Valider_E68")
	var envers: bool = _dernier().contains("horloge") and not p.faits.has("E68")
	_agir(e, "Retourner")
	_agir(e, "Valider_E68")
	var decale: bool = _dernier().contains("croix")
	for i in 12:
		_agir(e, "Droite")
	var borne: bool = e.negatif[0] == EnigmesControle.LIMITE_NEGATIF
	while e.negatif[0] != 0:
		_agir(e, "Gauche")
	while e.negatif[1] != 0:
		_agir(e, "Haut")
	_agir(e, "Place_1")
	_agir(e, "Valider_E68")
	var mauvaise: bool = _dernier().contains("place B")
	# Aligné : le négatif est exactement devant le tirage.
	var ecart: Vector3 = (EnigmesControle.repere("E68").affine_inverse() * e._negatif.global_position) - EnigmesControle.IMAGE
	var juste: bool = absf(ecart.x) < 0.001 and absf(ecart.y - CentreControle.H_POSTE - 0.06) < 0.001
	t.ok(envers and decale and borne and mauvaise and juste and _resoudre(e, "E68") and e.notes.has("C91"), "CE09 E68 : le poste dit s'il faut retourner, glisser ou regarder ailleurs ; la bonne place suffit une fois les images superposées")


func _calendrier(p: CentreControle) -> void:
	var e := p.enigmes
	_agir(e, "Nature_0")
	_agir(e, "Valider_E69")
	var reste: bool = _dernier().contains("5 documents")
	for i in range(1, 6):
		_agir(e, "Nature_%d" % i)
	_agir(e, "Valider_E69")
	var faux: bool = _dernier().contains("2 documents sur 6") and not p.faits.has("E69")
	t.ok(reste and faux and _resoudre(e, "E69") and p._en_ouverture.has("raccourci"), "CE10 E69 : les documents se classent un par un, et le raccourci s'ouvre avec l'atelier")


func _conclusions(p: CentreControle) -> void:
	var e := p.enigmes
	for c in EnigmesControle.CASES["E70"]:
		_poser(e, "E70_" + c, "E70_" + EnigmesControle.CASES["E70"][c])
	_agir(e, "Valider_E70")
	var sans: bool = _dernier().contains("Choisis maintenant")
	_agir(e, "Garder_0")
	_agir(e, "Valider_E70")
	t.ok(sans and _dernier().contains("dit le contraire") and _resoudre(e, "E70") and e.notes.has("C93"), "CE11 E70 : une conclusion contredite est refusée ; rien de facultatif n'est demandé")


func _choix(p: CentreControle) -> void:
	var e := p.enigmes
	_agir(e, "Valider_E71")
	var sans: bool = _dernier().contains("pas de piège") and e.texte_note("C94") == ""
	_agir(e, "Choix_0")
	_agir(e, "Choix_2")
	var change: bool = e.choix == 2 and not p.faits.has("E71")
	_agir(e, "Valider_E71")
	_agir(e, "Choix_0")
	var fige: bool = e.choix == 2 and p.faits.has("E71") and (e._textes["Mot"] as Label3D).text.contains("ascenseur")
	await t.attendre(CentreControle.DUREE_PORTE + 0.2)
	var corps = t._corps_test(Vector3(233.0, 0, 14.5))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(8)
	var r := p.rapport.duplicate()
	e.demander_aide()
	corps.queue_free()
	var texte := Fin.texte_controle(r)
	t.ok(sans and change and fige and p.chapitre_fini and r == p.rapport and r["choix"] == 2 and texte.contains("voir T-06") and p.porte_ouverte("sortie"), "CE12 E71 et E72 : on change d'avis jusqu'à CONFIRMER, le dernier sas répond au choix et le rapport se fige")
	# Les trois choix ouvrent la même porte.
	var ouvrent := 0
	for i in 3:
		var q := await _neuf()
		for id in EnigmesControle.ETAPES.slice(0, 6):
			q.valider(id)
		_agir(q.enigmes, "Choix_%d" % i)
		_agir(q.enigmes, "Valider_E71")
		ouvrent += int(q._en_ouverture.has("sortie") and q.enigmes.texte_note("C94").ends_with("T-06"))
		await _oter(q)
	t.ok(ouvrent == 3, "CE13 les trois réponses ouvrent le dernier sas, chacune avec son mot")


func _reprise() -> void:
	EnigmesControle.effacer()
	var p := await _neuf(true)
	var e := p.enigmes
	p.ouvrir_porte("entree", false)
	for id in ["E65", "E66"]:
		_resoudre(e, id)
	await t.attendre(CentreControle.DUREE_PORTE + 0.2)
	_poser(e, "E67_2", "E67_A")
	e.negatif = [1, 0, 0]
	e.natures[3] = 2
	e.demander_aide()
	e.lire("N94")
	var corps = t._corps_test(Vector3(194.5, 0, 5.0))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(4)
	var ecrit := e.enregistrer()
	corps.queue_free()
	await _oter(p)
	var q := await _neuf(true)
	var f := q.enigmes
	t.ok(ecrit and q.faits == ["E65", "E66"] and q.porte_ouverte("cabines") and not q.porte_ouverte("repos") and f.contenu.get("E67_2", "") == "E67_A" and (f.pieces["E67_A"] as Objet).consomme and not (f.pieces["E67_B"] as Objet).consomme and f.negatif == [1, 0, 0] and f.natures[3] == 2 and f.aides == {"E67": 1} and f.notes.has("N94") and q.depart.distance_to(Vector3(194.5, 0, 5.0)) < 0.1,
		"CE14 la visite reprend au même endroit, avec ses étapes, ses pièces posées, ses réglages, son carnet et ses aides")
	for id in EnigmesControle.ETAPES.slice(2):
		_resoudre(f, id)
	var fini: bool = q.faits == EnigmesControle.ETAPES
	await _oter(q)
	var z := await _neuf(true)
	t.ok(fini and z.faits == EnigmesControle.ETAPES and z.porte_ouverte("sortie") and z.enigmes.choix == 1 and z.etape_courante() == "", "CE15 une visite reprise va jusqu'au bout, et une fois finie tout est retrouvé figé")
	await _oter(z)


func _abime() -> void:
	var bons := []
	for contenu in ["", "pas du json", "[]", JSON.stringify({"version": 99, "faits": ["E65"]})]:
		var f := FileAccess.open(FICHIER, FileAccess.WRITE)
		f.store_string(contenu)
		f.close()
		var p := await _neuf(true)
		bons.append(p.faits.is_empty() and p.depart == CentreControle.DEPART)
		await _oter(p)
	var g := FileAccess.open(FICHIER, FileAccess.WRITE)
	g.store_string(JSON.stringify({"version": 1, "faits": ["E67", "E65", 4, "E99"], "fils": [2, 2, 9, "x"], "negatif": [99, null, 7], "place": 12, "natures": "non", "choix": 40,
		"gardee": {}, "cases": {"E65_1": "E70_BANDE", "E67_1": "E67_A", "E67_2": "E67_A", "Z": 3}, "notes": ["C94", "N94", 3], "aides": {"E66": 50, "Q": 1}, "duree": "x", "pos": [226.0, 14.0], "visites": 7}))
	g.close()
	var p := await _neuf(true)
	var e := p.enigmes
	var limites: bool = e.fils == [2, -1, 3, -1] and e.negatif == [4, -2, 1] and e.place == 4 and e.natures == [-1, -1, -1, -1, -1, -1] and e.gardee_c == -1
	t.ok(not bons.has(false) and p.faits == ["E65"] and limites and e.contenu["E65_1"] == "E65_FILS" and e.contenu["E67_1"] == "E67_A" and not e.contenu.has("E67_2") and e.notes == ["N94"] and e.aides == {"E66": 3} and p.depart == CentreControle.DEPART,
		"CE16 un fichier abîmé ne casse rien : les valeurs fausses sont ignorées, une étape sans la précédente aussi, et on ne reprend jamais dans un lieu fermé %s" % [bons])
	for id in EnigmesControle.ETAPES.slice(1):
		_resoudre(e, id)
	var vrai := EnigmesControle.CHEMIN
	EnigmesControle.CHEMIN = "user://dossier_absent/visite.json"
	var refuse: bool = not e.enregistrer() and e.echec and not e.gardee()
	EnigmesControle.CHEMIN = vrai
	t.ok(p.faits == EnigmesControle.ETAPES and refuse and e.enregistrer() and not e.echec, "CE17 après une reprise abîmée tout reste faisable ; une écriture ratée est signalée, puis réussie")
	await _oter(p)
	EnigmesControle.effacer()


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
	var trois := menu.entrees()
	var lu := []
	for id in EnigmesControle.NOTES:
		p.enigmes.lire(id)
		if id != "C94" and p.enigmes.texte_note(id).length() < 20:
			lu.append(id)
	menu.changer_page("carnet")
	var carnet: String = "|".join(menu.entrees().map(func(x): return str(x["texte"])))
	Jeu.visite = false
	t.ok(avant == 3 and un.contains(EnigmesControle.AIDES["E65"][0]) and un.contains("niveau 2 sur 3") and trois.size() == 5 and lu.is_empty() and carnet.contains("Relire : "), "CE18 menu de la visite : trois niveaux d'aide, et chaque document lu se relit au carnet %s" % [lu])
	await _oter(p)


## Chaque bouton est à portée et rien ne le cache, depuis la place du joueur.
func _visibles() -> void:
	var p := await _neuf()
	var caches := []
	var bas := []
	for nom in p.enigmes.boutons:
		var b: Bouton = p.enigmes.boutons[nom]
		var c := b.global_position
		if c.y < 0.85 or c.y > 2.1:
			bas.append(nom)
		var oeil := c + b.global_basis.z.normalized() * 0.7
		var q := PhysicsRayQueryParameters3D.create(oeil, c, 0xFFFFFFFF)
		q.collide_with_areas = true
		var r := p.get_world_3d().direct_space_state.intersect_ray(q)
		if not r.is_empty() and r["collider"] != b and not b.is_ancestor_of(r["collider"]):
			caches.append("%s par %s" % [nom, r["collider"].name])
	var trop_loin := []
	for id in p.enigmes.pieces:
		var o: Objet = p.enigmes.pieces[id]
		if o.global_position.distance_to(o.ancre_secours.origin) > 0.05:
			trop_loin.append(id)
	t.ok(caches.is_empty() and bas.is_empty() and trop_loin.is_empty(), "CE19 tout ce qui se touche est visible et à bonne hauteur, et les pièces restent posées sur leur table %s %s %s" % [caches, bas, trop_loin])
	await _oter(p)
