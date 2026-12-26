class_name TestsPavillonCampagne
extends RefCounted
## Tests de la v71 (audit de la v67, V71) : le pavillon condamné devient le chapitre 8 de la partie.
## Registre, ouverture par la vraie fin de la cour, une seule autorité de sauvegarde, choix de l'acte I,
## rapport figé, visite d'essai à part. Groupe « pavillon71 ». La campagne entière est dans campagne64.

const VISITE := "user://test_visite_campagne.json"

var t: Node
var gestes: TestsPavillonEnigmes


func _init(tests: Node) -> void:
	t = tests
	gestes = TestsPavillonEnigmes.new(tests)


func lancer() -> void:
	print("-- Pavillon condamné : chapitre 8 de la campagne (v71) --")
	var vr_avant: bool = Jeu.en_vr
	var visite_avant := EnigmesPavillon.CHEMIN
	EnigmesPavillon.CHEMIN = VISITE
	EnigmesPavillon.effacer()
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	_contrat()
	_anciennes_parties()
	_panne_au_passage()
	await _choix()
	await _une_seule_autorite()
	_fichiers_abimes()
	await _facultatif()
	await _aides()
	await _fin()
	await _visite_a_part()
	_essai()
	EnigmesPavillon.effacer()
	EnigmesPavillon.CHEMIN = visite_avant
	Jeu.en_vr = vr_avant
	Jeu.niveau = null
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


# --- Outils -------------------------------------------------------------------------------------

## Le fichier d'une partie dont la cour est finie, avec ce choix à l'entrée de l'acte II.
static func partie(choix := "temoin", ouvert := 8) -> Dictionary:
	var f := {}
	for k in Jeu.CHAINE_FIN_COUR:
		f[k] = true
	var c := {"chapitre": 7, "ouvert": ouvert, "cour": {"schema_version": Jeu.SCHEMA, "flags": f, "intro_finished": true,
		"room_state": {"version": CourSilence.VERSION_PIECES, "sockets": {"M71": true, "M72": true, "A71": true, "A72": true},
			"methodes": {"d71": "calmer", "g71": "maintenance"}, "g71_arret": "quai", "ordre_branches": ["nord", "sud"]}}}
	if choix != "":
		c["acte2"] = {"priorite": choix, "methode_g61": "maintenance" if choix != "neutre" else "", "source": "chapitre6"}
	return {"schema_version": Jeu.SCHEMA, "flags": {}, "campagne": c}


func _ouvrir(d: Dictionary) -> void:
	Jeu.detacher_decor()
	Jeu.appliquer_donnees(d.duplicate(true))


## Le pavillon de la partie en mémoire, comme après un changement de chapitre ou « Continuer ».
func _construire() -> Pavillon:
	var p := Pavillon.new()
	p.campagne = true
	t.add_child(p)
	Jeu.niveau = p
	p.restaurer_etat()
	await t._images_physiques(3)
	return p


func _oter(p: Pavillon) -> void:
	p.queue_free()
	Jeu.detacher_decor()
	Jeu.niveau = null
	await t.get_tree().process_frame


## Écrit, détruit tout, relit le fichier et reconstruit.
func _reprendre(p: Pavillon) -> Pavillon:
	Jeu.sauvegarder()
	await _oter(p)
	Jeu.nouvelle_partie()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	return await _construire()


func _entrer(choix := "temoin") -> Pavillon:
	t._effacer_sauvegardes()
	_ouvrir(partie(choix))
	Jeu.changer_chapitre(8)
	Jeu.intro_terminee = true
	return await _construire()


func _fichier() -> Dictionary:
	return Jeu.examiner_sauvegarde()["donnees"]


func _textes(menu: Menu, page: String) -> String:
	menu.changer_page(page)
	return "|".join(PackedStringArray(menu.entrees().map(func(e): return str(e["texte"]))))


# --- Le contrat du chapitre ---------------------------------------------------------------------

func _contrat() -> void:
	var r := Jeu.registre(8)
	var ordre := {}
	for c in PartiePavillon.ORDRE:
		ordre[c[0]] = c[1]
	var accord := true
	for id in EnigmesPavillon.ETAPES:
		var si: Array = (Pavillon.BORNES[id]["si"] as Array).map(PartiePavillon.drapeau)
		accord = accord and ordre.get(PartiePavillon.drapeau(id), []) == si and (PartiePavillon.CHAINE_FIN).has(PartiePavillon.drapeau(id)) and (r["aides"][id] as Array).size() == 3
	accord = accord and Carnet.FAITS[8].map(func(f): return f[0]) == EnigmesPavillon.ETAPES.map(PartiePavillon.drapeau) and Carnet.LIEUX[8] == Pavillon.NOMS
	t.ok(r["cle"] == "pavillon" and r["fin"] == "chapitre_9" and r["preuves"] == DonneesPavillon.PREUVES.keys() and r["betises"].size() == 4 and r["aides"].has("E64") and Menu.texte_chapitre(8, "recommencer", "?") == "Recommencer le pavillon", "PI01 le chapitre 8 est dans le registre : bloc, fin, preuves, bêtises, aides, textes du menu")
	t.ok(accord, "PI02 l'ordre des étapes relu dans une sauvegarde est celui des énigmes ; chaque étape a ses trois aides et sa ligne au carnet")


# --- Les parties d'avant la v71 -----------------------------------------------------------------

func _anciennes_parties() -> void:
	t._effacer_sauvegardes()
	var v70 := partie("copie", 7)
	_ouvrir(v70)
	var ouvre: bool = Jeu.donnees_valides(v70) and Jeu.chapitre == 7 and Jeu.chapitre_ouvert == 8 and not Jeu.blocs.has(8) and Jeu.instantane_acte2["priorite"] == "copie"
	var fermes := []
	for casse in ["drapeau seul", "sans cartouche", "sans méthode", "étape manquante"]:
		var d := partie("copie", 7)
		var b: Dictionary = d["campagne"]["cour"]
		match casse:
			"drapeau seul":
				b["flags"] = {"chapitre_8": true}
			"sans cartouche":
				b["room_state"]["sockets"].erase("A71")
			"sans méthode":
				b["room_state"]["methodes"].erase("d71")
			"étape manquante":
				b["flags"].erase("s7_signal")
		_ouvrir(d)
		if Jeu.chapitre_ouvert != 7:
			fermes.append(casse)
	t.ok(ouvre and fermes.is_empty(), "PI03 partie d'avant la v71 : la cour vraiment finie ouvre le pavillon, sans rien inventer ; une fin isolée ou incomplète n'ouvre rien %s" % [fermes])
	# Un joueur revenu dans un chapitre plus ancien y reste, et le pavillon est ouvert.
	var ailleurs := partie("temoin", 7)
	ailleurs["campagne"]["chapitre"] = 1
	_ouvrir(ailleurs)
	t.ok(Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 8 and Jeu.priorite_origine() == "temoin", "PI04 la même partie reprise depuis un autre chapitre : le joueur y reste, le pavillon est ouvert")


# --- De la cour au pavillon ---------------------------------------------------------------------

func _panne_au_passage() -> void:
	t._effacer_sauvegardes()
	_ouvrir(partie())
	Jeu.sauvegarder()
	var avant := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	var pr = t._principal_essai(7)
	pr._fin = true
	var temp: String = Jeu.CHEMIN_TEMP
	Jeu.CHEMIN_TEMP = "user://dossier_absent/partie.tmp"
	pr._proposer_pavillon()
	pr.interface.boutons[0][1].call()
	var refuse: bool = Jeu.chapitre == 7 and pr.recharges == 0 and pr.interface.titre == "Sauvegarde impossible" and FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == avant
	pr.interface.boutons[1][1].call()
	var revenu: bool = pr.interface.titre == Fin.TITRE_7
	Jeu.CHEMIN_TEMP = temp
	pr._proposer_pavillon()
	pr.interface.boutons[0][1].call()
	var d := _fichier()
	var passe: bool = Jeu.chapitre == 8 and pr.recharges == 1 and Jeu.chapitre_de(d) == 8 and d["campagne"]["acte2"]["priorite"] == "temoin" and d["campagne"]["cour"]["flags"].has("chapitre_8")
	pr.queue_free()
	Jeu.reprise_directe = false
	t.ok(refuse and revenu, "PI05 passage au pavillon sans pouvoir écrire : on reste dans la cour, devant son rapport, et le fichier ne change pas")
	t.ok(passe, "PI06 passage réussi : la partie est écrite avant de changer de décor, avec la cour et le choix de l'acte I")


# --- Le choix de l'acte I -----------------------------------------------------------------------

func _choix() -> void:
	var ecarts := []
	for choix in ["temoin", "copie", "neutre", ""]:
		var p := await _entrer(choix)
		var voulu: String = choix if choix != "" else "neutre"
		p.enigmes.lire("N92")
		gestes._resoudre(p.enigmes, "E57")
		gestes._resoudre(p.enigmes, "E60")
		p = await _reprendre(p)
		var textes := {}
		for n in Jeu.notes:
			textes[n["id"]] = n["texte"]
		if p.contexte.priorite != voulu or textes.get("N92") != ContextePavillon.ENTREE[voulu] or not str(textes.get("C83")).ends_with(ContextePavillon.AFFICHES[voulu]):
			ecarts.append(choix)
		await _oter(p)
	t.ok(ecarts.is_empty(), "PI07 témoin, copie, neutre ou aucun choix gardé : le pavillon et son carnet suivent l'instantané de l'acte II, reprise comprise %s" % [ecarts])
	# Le chapitre 6 rejoué ensuite avec l'autre choix ne change rien ici.
	var p := await _entrer("temoin")
	Jeu.blocs[6] = Jeu.bloc_depart(6)
	Jeu.blocs[6]["flags"] = {"s6_transfert": true}
	Jeu.blocs[6]["room_state"] = {"choix": "copie"}
	t.ok(PartiePavillon.contexte().priorite == "temoin", "PI08 rejouer le chapitre 6 autrement ne change pas ce que le pavillon sait")
	await _oter(p)


# --- Une seule autorité -------------------------------------------------------------------------

func _une_seule_autorite() -> void:
	# Une visite presque finie existe : la partie ne doit rien y prendre.
	var visite := '{"version":1,"faits":["E57","E58","E59","E60","E61","E62"],"notes":["N81"],"contexte":"copie"}'
	var f := FileAccess.open(VISITE, FileAccess.WRITE)
	f.store_string(visite)
	f.close()
	var p := await _entrer()
	var vierge: bool = p.faits.is_empty() and Jeu.notes.is_empty() and p.contexte.priorite == "temoin" and not p.enigmes.persistant
	p.enigmes.lire("N81")
	gestes._resoudre(p.enigmes, "E57")
	gestes._poser(p.enigmes, "E58_1", "E58_TASSE")
	Jeu.sauvegarder()
	var b: Dictionary = _fichier()["campagne"]["pavillon"]
	var piece: Dictionary = b["room_state"]
	var doubles := ["faits", "notes", "aides", "duree", "contexte"].filter(func(k): return piece.has(k))
	doubles += ["preuves", "betises"].filter(func(k): return piece["extras"].has(k))
	t.ok(vierge and FileAccess.get_file_as_string(VISITE) == visite, "PI09 la visite d'essai n'est ni lue ni touchée par la campagne")
	t.ok(doubles.is_empty() and b["flags"] == {"s8_e57": true} and b["essential_object_locations"].is_empty() and piece["cases"]["E58_1"] == "E58_TASSE" and Jeu.a_note("N81"), "PI10 chaque chose n'est écrite qu'une fois : étapes, notes et bilan dans la partie, pièces posées dans l'état du décor %s" % [doubles])
	# Reprise au même endroit, le regard du même côté.
	var corps = t._corps_test(Vector3(149.5, 0, 7.0))
	p.lire_cap = func(): return 1.25
	await t._images_physiques(4)
	Jeu.sauvegarder()
	corps.queue_free()
	p = await _reprendre(p)
	var place := Vector2(p.depart.x, p.depart.z).distance_to(Vector2(149.5, 7.0)) < 0.05 and is_equal_approx(p.cap_depart, 1.25)
	# Une seconde écriture avant que le corps ne soit suivi garde cet endroit.
	p = await _reprendre(p)
	place = place and Vector2(p.depart.x, p.depart.z).distance_to(Vector2(149.5, 7.0)) < 0.05 and is_equal_approx(p.cap_depart, 1.25)
	t.ok(place and p.enigmes.contenu.get("E58_1") == "E58_TASSE" and p.porte_ouverte("nord") and p.porte_ouverte("sud") and not p.porte_ouverte("souvenirs"), "PI11 reprise au même endroit et dans la même direction, avec les pièces posées et les bonnes portes")
	await _oter(p)
	EnigmesPavillon.effacer()


func _fichiers_abimes() -> void:
	var base := partie()
	base["campagne"]["chapitre"] = 8
	var bloc: Dictionary = Jeu.bloc_depart(8)
	bloc["room_state"] = {"version": 1, "visites": ["reception"], "pos": [150.0, 14.0], "cap": null, "cases": {}, "marque": -1, "ordre": [-1, -1, -1, -1], "tour": 0, "choix": -1, "extras": {"tickets": 1, "marques": 0, "annonces": []}}
	base["campagne"]["pavillon"] = bloc
	var refuses := []
	for casse in [["version", 9], ["pos", [1]], ["pos", ["a", 2]], ["cases", {"E57_9H": 3}], ["ordre", [1, 2]], ["tour", "deux"], ["visites", "reception"], ["extras", [1]], ["cap", INF]]:
		var d := base.duplicate(true)
		d["campagne"]["pavillon"]["room_state"][casse[0]] = casse[1]
		if Jeu.donnees_valides(d):
			refuses.append(casse)
	t.ok(Jeu.donnees_valides(base) and refuses.is_empty(), "PI12 un état du pavillon abîmé est refusé, et la copie précédente servira %s" % [refuses])
	# Des étapes qui se contredisent.
	bloc["flags"] = {"chapitre_9": true, "s8_e57": true, "s8_e58": true, "s8_e59": true, "s8_e60": true, "s8_e62": true, "s8_e63": true}
	bloc["notes"] = [{"id": "C82", "titre": "x", "texte": "x"}, {"id": "N93", "titre": "x", "texte": "x"}, {"id": "N81", "titre": "x", "texte": "x"}, {"id": "N81", "titre": "x", "texte": "x"}, {"id": "P81", "titre": "x", "texte": "x"}]
	bloc["optional_evidence"] = ["P81", "P82", "P99"]
	bloc["bilan"] = {"duree": 10.0, "aides": 0, "preuves": 0, "betises": 0}
	_ouvrir(base)
	var ids := Jeu.notes.map(func(n): return n["id"])
	t.ok(PartiePavillon.faits() == ["E57", "E58", "E59", "E60"] and not Jeu.a("chapitre_9") and Jeu.bilan_fige.is_empty() and ids == ["N81", "P81", "C81", "C83"] and Jeu.preuves == ["P81"] and Jeu.notes[0]["texte"] == DonneesPavillon.NOTES["N81"][1], "PI13 étapes contradictoires : l'état prudent est gardé, les notes suivent les étapes, jamais deux fois %s" % [ids])


# --- Ce qui est facultatif ----------------------------------------------------------------------

func _facultatif() -> void:
	var p := await _entrer()
	p.extras.trouver("P81")
	p.extras._fin_gag = -10.0
	p.extras.prendre_ticket()
	p = await _reprendre(p)
	var garde: bool = Jeu.preuves == ["P81"] and Jeu.a_note("P81") and Jeu.betises == ["felicitations"] and p.extras.preuves == ["P81"] and p.extras.betises == ["felicitations"] and p.extras.tickets == 1
	var menu := Menu.new(null)
	var carnet := _textes(menu, "carnet")
	var enquete := _textes(menu, "enquete")
	t.ok(garde and carnet.contains("Relire : Registre du programme") and carnet.contains("Bêtises : 1 sur 4") and carnet.contains("remettre chaque activité") and enquete.contains("Preuve : Registre du programme"), "PI14 une preuve et une bêtise du pavillon vont dans la partie, son carnet et le carnet d'enquête, reprise comprise")
	var partie_menu := _textes(menu, "partie")
	t.ok(partie_menu.contains("Recommencer le pavillon") and partie_menu.contains("Revenir à la cour (chapitre 7)") and partie_menu.contains("Visite d'essai du pavillon") and not partie_menu.contains("Essayer une variante"), "PI15 dans la campagne, le menu Partie est celui des autres chapitres")
	await _oter(p)


func _aides() -> void:
	var p := await _entrer()
	var reglage = Jeu.reglages["aides_immediates"]
	Jeu.reglages["aides_immediates"] = false
	var menu := Menu.new(null)
	var attend := _textes(menu, "aides").contains("après 3 minutes") and Jeu.etape_courante() == "E57"
	Jeu.reglages["aides_immediates"] = true
	var une := Jeu.demander_aide() == DonneesPavillon.AIDES["E57"][0] and Jeu.niveau_aide == {"E57": 1}
	for id in EnigmesPavillon.ETAPES:
		gestes._resoudre(p.enigmes, id)
	var seuil := Jeu.etape_courante() == "E64" and Jeu.demander_aide() == DonneesPavillon.AIDES["E64"][0] and Jeu.objectif().contains("sas de sortie")
	p = await _reprendre(p)
	t.ok(attend and une and seuil and Jeu.niveau_aide == {"E57": 1, "E64": 1}, "PI16 les aides suivent la même règle que dans les autres chapitres, jusqu'au sas de sortie")
	Jeu.reglages["aides_immediates"] = reglage
	await _oter(p)


# --- La fin et le rapport -----------------------------------------------------------------------

func _fin() -> void:
	var p := await _entrer("copie")
	var fins := [0]
	p.fin_chapitre.connect(func(): fins[0] += 1)
	p.fin_visite.connect(func(): fins[0] += 100)
	p.franchir_seuil()
	for id in EnigmesPavillon.ETAPES:
		gestes._resoudre(p.enigmes, id)
	p.extras.trouver("P84")
	Jeu.duree_jeu = 1234.0
	await t.attendre(Pavillon.DUREE_PORTE + 0.3)
	var corps = t._corps_test(Vector3(175.05, 0, 14.5))
	await t._images_physiques(5)
	var bord: bool = fins[0] == 0 and not Jeu.a("chapitre_9")
	corps.global_position = Vector3(177.0, 0, 14.5)
	await t._images_physiques(6)
	corps.queue_free()
	var b := Jeu.bilan_fige.duplicate(true)
	t.ok(bord and fins[0] == 1 and Jeu.a("chapitre_9") and b.get("priorite") == "copie" and b.get("preuves") == 1 and not _fichier()["campagne"]["pavillon"]["bilan"].is_empty(), "PI17 la fin demande le corps entier dans le sas, une seule fois ; le rapport est figé et la partie écrite avant le fondu")
	var lignes := "|".join(PackedStringArray(Jeu.lignes_bilan()))
	var attendues := ["Preuves trouvées : 1 sur 4", RapportPavillon.AVIS_PREUVES, ContextePavillon.MARGE["copie"], RapportPavillon.CONCLUSIONS, "copie gardée"]
	# Après la fin : rien ne change plus le rapport, même en revenant plus tard par le menu.
	Jeu.noter_betise("table")
	Jeu.ajouter_note("P81", "x", "x")
	await _oter(p)
	Jeu.changer_chapitre(7)
	Jeu.changer_chapitre(8)
	p = await _construire()
	var meme: bool = Jeu.bilan_fige.hash() == b.hash() and p.chapitre_fini and Jeu.etape_courante() == ""
	p = await _reprendre(p)
	meme = meme and Jeu.lignes_bilan() == Array(lignes.split("|")) and Jeu.duree_jeu == 1234.0
	t.ok(meme and attendues.all(func(x): return lignes.contains(x)) and Jeu.bilans_figes().any(func(x): return x["chapitre"] == 8), "PI18 revenir par le menu ou relire le fichier garde le rapport à l'identique %s" % [lignes])
	var pr = t._principal_essai(8)
	pr.pavillon = p
	pr._ecran_fin_pavillon()
	var ecran: bool = pr.interface.titre == Fin.TITRE_8 and pr.interface.noms() == ["Rejouer le pavillon", Fin.BOUTON_CONTROLE, Fin.BOUTON_AUTRE, "Quitter"] and Fin.entrees_rapport()[2]["texte"] == Fin.SUITE_8
	pr.interface.boutons[2][1].call()
	ecran = ecran and pr.interface.noms().has("7. La cour du silence")
	pr.interface.boutons[-1][1].call()
	ecran = ecran and pr.interface.titre == Fin.TITRE_8
	t.ok(ecran, "PI19 écran de fin du chapitre 8 : rejouer, continuer vers le chapitre 9 (v76), revenir à un autre chapitre, quitter")
	pr.recommencer()
	var d := _fichier()
	t.ok(Jeu.drapeaux.is_empty() and Jeu.bilan_fige.is_empty() and Jeu.priorite_origine() == "copie" and d["campagne"]["cour"]["flags"].has("chapitre_8") and Jeu.chapitre == 8, "PI20 rejouer le pavillon ne remet à zéro que lui ; la cour et le choix de l'acte I restent")
	pr.queue_free()
	Jeu.reprise_directe = false
	await _oter(p)


# --- La visite reste à part ---------------------------------------------------------------------

func _visite_a_part() -> void:
	var p := await _entrer("temoin")
	gestes._resoudre(p.enigmes, "E57")
	Jeu.sauvegarder()
	var lance := Jeu.commencer_visite()
	var avant := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	p.queue_free()
	await t.get_tree().process_frame
	var v := Pavillon.new()
	t.add_child(v)
	Jeu.niveau = v
	v.enigmes.persistant = true
	await t._images_physiques(3)
	var neutre: bool = v.contexte.priorite == "neutre" and v.faits.is_empty()
	for id in ["E57", "E58"]:
		gestes._resoudre(v.enigmes, id)
	v.extras.trouver("P81")
	Jeu.sauvegarder()
	var intact := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == avant and FileAccess.file_exists(VISITE)
	v.queue_free()
	await t.get_tree().process_frame
	Jeu.finir_visite()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	t.ok(lance and neutre and intact and Jeu.chapitre == 8 and PartiePavillon.faits() == ["E57"] and Jeu.preuves.is_empty(), "PI21 une visite d'essai pendant le chapitre 8 part de zéro et laisse la partie telle quelle")
	EnigmesPavillon.effacer()


func _essai() -> void:
	t._effacer_sauvegardes()
	Jeu.fermer_session()
	var neuf := Jeu.preparer_essai(8)
	t.ok(neuf and Jeu.chapitre == 8 and Jeu.chapitre_ouvert == 8 and PartiePavillon.contexte().priorite == "neutre" and Jeu.changer_chapitre(7) and Jeu.changer_chapitre(8), "PI22 « --essai-chapitre=8 » : une partie d'essai au début du pavillon, sans choix inventé, et l'on peut changer de chapitre")
