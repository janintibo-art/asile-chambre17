class_name TestsPerimetreCampagne
extends RefCounted
## Tests de la v80 : « Au-delà du périmètre » devient le chapitre 10 de la partie. Registre, ouverture
## par la vraie fin du centre de contrôle, une seule autorité de sauvegarde, courrier du choix d'E71,
## rapport figé, visite d'essai à part. Groupe « perimetre80 ». La campagne entière est dans campagne64.

const VISITE := "user://test_visite_campagne10.json"

var t: Node
var gestes: TestsPerimetreEnigmes


func _init(tests: Node) -> void:
	t = tests
	gestes = TestsPerimetreEnigmes.new(tests)


func lancer() -> void:
	print("-- Au-delà du périmètre : chapitre 10 de la campagne (v80) --")
	var vr_avant: bool = Jeu.en_vr
	var visite_avant := EnigmesPerimetre.CHEMIN
	EnigmesPerimetre.CHEMIN = VISITE
	EnigmesPerimetre.effacer()
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	_contrat()
	_anciennes_parties()
	await _passage()
	await _une_seule_autorite()
	_fichiers_abimes()
	await _facultatif()
	await _aides()
	await _courrier()
	await _fin()
	await _visite_a_part()
	_essai()
	EnigmesPerimetre.effacer()
	EnigmesPerimetre.CHEMIN = visite_avant
	Jeu.en_vr = vr_avant
	Jeu.niveau = null
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


# --- Outils -------------------------------------------------------------------------------------

## Le fichier d'une partie dont le centre de contrôle est fini, avec le choix d'E71.
static func partie(ouvert := 10, choix := "transmettre") -> Dictionary:
	var d := TestsControleCampagne.partie(ouvert)
	var f := {}
	for k in PartieControle.CHAINE_FIN:
		f[k] = true
	d["campagne"]["chapitre"] = 9
	d["campagne"]["controle"] = {"schema_version": Jeu.SCHEMA, "flags": f, "intro_finished": true, "bilan": {"duree": 900.0, "aides": 0, "preuves": 1, "betises": 0, "choix": choix}}
	return d


func _ouvrir(d: Dictionary) -> void:
	Jeu.detacher_decor()
	Jeu.appliquer_donnees(d.duplicate(true))


## Le dehors de la partie en mémoire, comme après un changement de chapitre ou « Continuer ».
func _construire() -> Perimetre:
	var p := Perimetre.new()
	p.campagne = true
	t.add_child(p)
	Jeu.niveau = p
	p.restaurer_etat()
	await t._images_physiques(3)
	return p


func _oter(p: Perimetre) -> void:
	p.queue_free()
	Jeu.detacher_decor()
	Jeu.niveau = null
	await t.get_tree().process_frame


## Écrit, détruit tout, relit le fichier et reconstruit.
func _reprendre(p: Perimetre) -> Perimetre:
	Jeu.sauvegarder()
	await _oter(p)
	Jeu.nouvelle_partie()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	return await _construire()


func _entrer(choix := "transmettre") -> Perimetre:
	t._effacer_sauvegardes()
	_ouvrir(partie(10, choix))
	Jeu.changer_chapitre(10)
	Jeu.intro_terminee = true
	return await _construire()


func _fichier() -> Dictionary:
	return Jeu.examiner_sauvegarde()["donnees"]


func _textes(menu: Menu, page: String) -> String:
	menu.changer_page(page)
	return "|".join(PackedStringArray(menu.entrees().map(func(e): return str(e["texte"]))))


# --- Le contrat du chapitre ---------------------------------------------------------------------

func _contrat() -> void:
	var r := Jeu.registre(10)
	var ordre := {}
	for c in PartiePerimetre.ORDRE:
		ordre[c[0]] = c[1]
	var accord := true
	for id in EnigmesPerimetre.ETAPES:
		var si: Array = (Perimetre.BORNES[id]["si"] as Array).map(PartiePerimetre.drapeau)
		accord = accord and ordre.get(PartiePerimetre.drapeau(id), []) == si and PartiePerimetre.CHAINE_FIN.has(PartiePerimetre.drapeau(id)) and (r["aides"][id] as Array).size() == 3
	accord = accord and Carnet.FAITS[10].map(func(f): return f[0]) == EnigmesPerimetre.ETAPES.map(PartiePerimetre.drapeau) and Carnet.LIEUX[10] == Perimetre.NOMS
	t.ok(r["cle"] == "perimetre" and r["fin"] == "chapitre_11" and r["preuves"] == DonneesPerimetre.PREUVES.keys() and r["betises"].size() == 4 and (r["aides"]["E81"] as Array).size() == 3 and Menu.texte_chapitre(10, "recommencer", "?") == "Recommencer le chapitre 10", "PI01 le chapitre 10 est dans le registre : bloc, fin, preuves, bêtises, aides, textes du menu")
	t.ok(accord and DonneesPerimetre.COURRIER.keys() == EnigmesControle.CHOIX.map(func(c): return c[0]), "PI02 l'ordre des étapes relu dans une sauvegarde est celui des énigmes ; chaque étape a ses trois aides et sa ligne au carnet ; une lettre pour chaque choix d'E71")


# --- Les parties d'avant la v80 -----------------------------------------------------------------

func _anciennes_parties() -> void:
	t._effacer_sauvegardes()
	var v79 := partie(9)
	_ouvrir(v79)
	var ouvre: bool = Jeu.donnees_valides(v79) and Jeu.chapitre == 9 and Jeu.chapitre_ouvert == 10 and not Jeu.blocs.has(10)
	var ailleurs := partie(9)
	ailleurs["campagne"]["chapitre"] = 2
	_ouvrir(ailleurs)
	ouvre = ouvre and Jeu.chapitre == 2 and Jeu.chapitre_ouvert == 10
	var fermes := []
	for casse in [["chapitre_10"], PartieControle.CHAINE_FIN.filter(func(k): return k != "s9_e68"), PartieControle.CHAINE_FIN.filter(func(k): return k != "chapitre_10")]:
		var d := partie(9)
		var f := {}
		for k in casse:
			f[k] = true
		d["campagne"]["controle"]["flags"] = f
		_ouvrir(d)
		if Jeu.chapitre_ouvert != 9:
			fermes.append(casse)
	t.ok(ouvre and fermes.is_empty(), "PI03 partie d'avant la v80 : le centre de contrôle vraiment fini ouvre le chapitre 10, où que soit le joueur ; une fin isolée ou incomplète n'ouvre rien %s" % [fermes])


# --- Du centre au dehors -------------------------------------------------------------------------

func _passage() -> void:
	t._effacer_sauvegardes()
	_ouvrir(partie())
	Jeu.sauvegarder()
	var avant := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	var pr = t._principal_essai(9)
	pr._fin = true
	pr._ecran_fin_controle()
	var propose: bool = pr.interface.noms().has(Fin.BOUTON_PERIMETRE) and Fin.entrees_rapport()[2]["texte"] == Fin.SUITE_9
	var temp: String = Jeu.CHEMIN_TEMP
	Jeu.CHEMIN_TEMP = "user://dossier_absent/partie.tmp"
	pr.interface.boutons[1][1].call()
	propose = propose and pr.interface.titre == Fin.TITRE_PERIMETRE
	pr.interface.boutons[0][1].call()
	var refuse: bool = Jeu.chapitre == 9 and pr.recharges == 0 and pr.interface.titre == "Sauvegarde impossible" and FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == avant
	pr.interface.boutons[1][1].call()
	refuse = refuse and pr.interface.titre == Fin.TITRE_9
	Jeu.CHEMIN_TEMP = temp
	pr._proposer_perimetre()
	pr.interface.boutons[0][1].call()
	var d := _fichier()
	t.ok(propose and refuse, "PI04 l'écran de fin du centre de contrôle propose le chapitre 10 ; sans pouvoir écrire, on reste devant le rapport et le fichier ne change pas")
	t.ok(Jeu.chapitre == 10 and pr.recharges == 1 and Jeu.chapitre_de(d) == 10 and d["campagne"]["controle"]["flags"].has("chapitre_10") and int(d["campagne"]["controle"]["bilan"]["preuves"]) == 1, "PI05 passage réussi : la partie est écrite avant de changer de décor, avec le centre et son rapport")
	pr.queue_free()
	Jeu.reprise_directe = false


# --- Une seule autorité -------------------------------------------------------------------------

func _une_seule_autorite() -> void:
	# Une visite presque finie existe : la partie ne doit rien y prendre.
	var visite := '{"version":1,"faits":["E73","E74","E75","E76","E77"],"notes":["N101"],"sortie":3}'
	var f := FileAccess.open(VISITE, FileAccess.WRITE)
	f.store_string(visite)
	f.close()
	var p := await _entrer()
	var vierge: bool = p.faits.is_empty() and Jeu.notes.is_empty() and not p.enigmes.persistant and Jeu.objectif() == Perimetre.reste_a_faire([])
	p.enigmes.lire("N101")
	gestes._resoudre(p.enigmes, "E73")
	var deux: bool = Jeu.objectif() == Perimetre.reste_a_faire(["E73"])
	gestes._resoudre(p.enigmes, "E76")
	gestes._agir(p.enigmes, "Vanne_1")
	gestes._agir(p.enigmes, "Balise_4")
	Jeu.sauvegarder()
	var b: Dictionary = _fichier()["campagne"]["perimetre"]
	var piece: Dictionary = b["room_state"]
	var doubles := ["faits", "notes", "aides", "duree"].filter(func(k): return piece.has(k))
	doubles += ["preuves", "betises"].filter(func(k): return piece["extras"].has(k))
	t.ok(vierge and FileAccess.get_file_as_string(VISITE) == visite, "PI06 la visite d'essai n'est ni lue ni touchée par la campagne")
	t.ok(deux and doubles.is_empty() and b["flags"] == {"s10_e73": true, "s10_e76": true} and b["essential_object_locations"].is_empty() and piece["chemin"] == [4.0] and Jeu.a_note("N101"), "PI07 chaque chose n'est écrite qu'une fois : étapes, notes et bilan dans la partie, le reste dans l'état du décor %s" % [doubles])
	var vannes: Array = p.enigmes.vannes.duplicate()
	# Reprise au même endroit, le regard du même côté, à la halte puis au bout de la route.
	var corps = t._corps_test(Vector3(280.0, 0, 26.0))
	p.lire_cap = func(): return 1.25
	await t._images_physiques(4)
	Jeu.sauvegarder()
	corps.queue_free()
	p = await _reprendre(p)
	var place := Vector2(p.depart.x, p.depart.z).distance_to(Vector2(280.0, 26.0)) < 0.05 and is_equal_approx(p.cap_depart, 1.25)
	place = place and p.enigmes.vannes == vannes and p.enigmes.chemin == [4] and p.enigmes.voies[3].size() + p.enigmes.voies[1].size() + p.enigmes.voies[2].size() == 4
	for id in ["E77", "E74", "E75", "E78", "E79", "E80"]:
		gestes._resoudre(p.enigmes, id)
	corps = t._corps_test(Vector3(317.0, 0, 14.5))
	await t._images_physiques(4)
	Jeu.sauvegarder()
	corps.queue_free()
	p = await _reprendre(p)
	# Une seconde écriture avant que le corps ne soit suivi garde cet endroit.
	p = await _reprendre(p)
	t.ok(place and Vector2(p.depart.x, p.depart.z).distance_to(Vector2(317.0, 14.5)) < 0.05 and p.faits.size() == 8 and p.porte_ouverte("route") and Jeu.donnees_valides(_fichier()), "PI08 reprise au même endroit et dans la même direction, jusqu'à la route, avec les vannes, les wagons et les bonnes portes %s %s" % [p.depart, p.faits])
	await _oter(p)
	EnigmesPerimetre.effacer()


func _fichiers_abimes() -> void:
	var base := partie()
	base["campagne"]["chapitre"] = 10
	var bloc: Dictionary = Jeu.bloc_depart(10)
	bloc["room_state"] = {"version": 1, "visites": ["quai"], "pos": [242.0, 14.0], "cap": null, "sortie": -1, "chemin": [4], "vannes": [0, 0, 0, 0, 0], "voies": [["lait"], [], [], []],
		"minutes": 372, "cases": {}, "longue_vue": 0, "reperes": [-1, -1, -1], "ordre": [], "courrier": "voir", "extras": {"cailloux": 1, "guichet": 0, "ruche": 0, "annonces": []}}
	base["campagne"]["perimetre"] = bloc
	var acceptes := []
	for casse in [["version", 9], ["pos", [1]], ["pos", ["a", 2]], ["cases", {"E78_1": 3}], ["vannes", [1, 2]], ["voies", [[], []]], ["voies", [[1], [], [], []]], ["chemin", ["x"]], ["reperes", [1]], ["minutes", "D"], ["ordre", [3]],
			["visites", "quai"], ["extras", [1]], ["extras", {"cailloux": "x"}], ["courrier", 2], ["cap", INF]]:
		var d := base.duplicate(true)
		d["campagne"]["perimetre"]["room_state"][casse[0]] = casse[1]
		if Jeu.donnees_valides(d):
			acceptes.append(casse)
	t.ok(Jeu.donnees_valides(base) and acceptes.is_empty(), "PI09 un état du dehors abîmé est refusé, et la copie précédente servira %s" % [acceptes])
	# Des étapes qui se contredisent : il manque E75 et E77.
	bloc["flags"] = {"chapitre_11": true, "s10_e73": true, "s10_e74": true, "s10_e76": true, "s10_e78": true, "s10_e79": true, "s10_e80": true}
	bloc["notes"] = ["C101", "C106", "N101", "N101", "P101", "C107"].map(func(id): return {"id": id, "titre": "x", "texte": "x"})
	bloc["optional_evidence"] = ["P101", "P102", "P99"]
	bloc["bilan"] = {"duree": 10.0, "aides": 0, "preuves": 0, "betises": 0}
	_ouvrir(base)
	var ids := Jeu.notes.map(func(n): return n["id"])
	t.ok(PartiePerimetre.faits() == ["E73", "E74", "E76"] and not Jeu.a("chapitre_11") and Jeu.bilan_fige.is_empty() and ids == ["C101", "N101", "P101", "C107", "C102"] and Jeu.preuves == ["P101"]
		and Jeu.notes[1]["texte"] == DonneesPerimetre.NOTES["N101"][1] and Jeu.notes[3]["texte"] == DonneesPerimetre.COURRIER["voir"][0], "PI10 étapes contradictoires : l'état prudent est gardé, les notes suivent les étapes, jamais deux fois %s" % [ids])


# --- Ce qui est facultatif ----------------------------------------------------------------------

func _facultatif() -> void:
	var p := await _entrer()
	p.extras.trouver("P101")
	p.extras._betise("ruche")
	p = await _reprendre(p)
	var garde: bool = Jeu.preuves == ["P101"] and Jeu.a_note("P101") and Jeu.betises == ["ruche"] and p.extras.preuves == ["P101"] and p.extras.betises == ["ruche"]
	var menu := Menu.new(null)
	var carnet := _textes(menu, "carnet")
	var enquete := _textes(menu, "enquete")
	t.ok(garde and carnet.contains("Relire : " + DonneesPerimetre.PREUVES["P101"][0]) and carnet.contains("Bêtises : 1 sur 4") and carnet.contains(Perimetre.reste_a_faire([])) and enquete.contains("Preuve : " + DonneesPerimetre.PREUVES["P101"][0]), "PI11 une preuve et une bêtise du dehors vont dans la partie, son carnet et le carnet d'enquête, reprise comprise %s" % [carnet])
	var partie_menu := _textes(menu, "partie")
	t.ok(partie_menu.contains("Recommencer le chapitre 10") and partie_menu.contains("Revenir au centre de contrôle (chapitre 9)") and partie_menu.contains("Visite d'essai du périmètre") and not partie_menu.contains("Revenir à ma partie"), "PI12 dans la campagne, le menu Partie est celui des autres chapitres %s" % [partie_menu])
	await _oter(p)


func _aides() -> void:
	var p := await _entrer()
	var reglage = Jeu.reglages["aides_immediates"]
	Jeu.reglages["aides_immediates"] = true
	var une := Jeu.etape_courante() == "E73" and Jeu.demander_aide() == DonneesPerimetre.AIDES["E73"][0] and Jeu.niveau_aide == {"E73": 1}
	# Deux chemins ouverts : l'aide parle du lieu où l'on est.
	gestes._resoudre(p.enigmes, "E73")
	var lieux := Jeu.etape_courante() == "E74"
	var corps = t._corps_test(Vector3(258.0, 0, 26.0))
	await t._images_physiques(4)
	lieux = lieux and Jeu.etape_courante() == "E76"
	corps.queue_free()
	for id in EnigmesPerimetre.ETAPES:
		gestes._resoudre(p.enigmes, id)
	var seuil := Jeu.etape_courante() == "E81" and Jeu.demander_aide() == DonneesPerimetre.AIDES["E81"][0] and Jeu.objectif().contains("abribus")
	p = await _reprendre(p)
	t.ok(une and lieux and seuil and Jeu.niveau_aide == {"E73": 1, "E81": 1}, "PI13 les aides suivent le lieu où l'on est, avec la même règle que dans les autres chapitres, jusqu'à l'abribus %s" % [[une, lieux, seuil, Jeu.niveau_aide]])
	Jeu.reglages["aides_immediates"] = reglage
	await _oter(p)


# --- Le courrier du choix d'E71 ----------------------------------------------------------------

func _courrier() -> void:
	var ecarts := []
	for id in DonneesPerimetre.COURRIER:
		var p := await _entrer(id)
		p.enigmes.boutons["Courrier"].activer(null)
		var texte: String = DonneesPerimetre.COURRIER[id][0]
		if p.enigmes.courrier != id or not Jeu.notes.any(func(n): return n["id"] == "C107" and n["texte"] == texte):
			ecarts.append(id)
		# Le centre de contrôle rejoué autrement ne change pas une lettre déjà reçue. « Continuer »
		# depuis l'accueil : le décor est construit, vierge, avant la relecture du fichier.
		Jeu.sauvegarder()
		await _oter(p)
		Jeu.nouvelle_partie()
		p = Perimetre.new()
		p.campagne = true
		t.add_child(p)
		Jeu.niveau = p
		Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
		Jeu.blocs[9]["bilan"]["choix"] = "voir" if id == "garder" else "garder"
		p.restaurer_etat()
		if p.enigmes.courrier != id or Jeu.notes.filter(func(n): return n["id"] == "C107").size() != 1:
			ecarts.append(id + " relu")
		for e in EnigmesPerimetre.ETAPES:
			gestes._resoudre(p.enigmes, e)
		p.franchir_seuil()
		if Jeu.bilan_fige.get("courrier") != id or not "|".join(PackedStringArray(Jeu.lignes_bilan())).contains(DonneesPerimetre.COURRIER[id][1]):
			ecarts.append(id + " rapport")
		await _oter(p)
	# Une partie d'essai qui commence dehors n'a pas de centre de contrôle derrière elle.
	Jeu.nouvelle_partie()
	var sans := await _construire()
	if sans.enigmes.boutons.has("Courrier") or sans.enigmes.courrier != "":
		ecarts.append("sans choix")
	await _oter(sans)
	t.ok(ecarts.is_empty(), "PI14 le choix fait au centre de contrôle change la lettre reçue dehors et la marge du rapport ; la lettre reçue ne change plus ensuite %s" % [ecarts])


# --- La fin et le rapport -----------------------------------------------------------------------

func _fin() -> void:
	var p := await _entrer()
	var fins := [0]
	p.fin_chapitre.connect(func(): fins[0] += 1)
	p.fin_visite.connect(func(): fins[0] += 100)
	p.franchir_seuil()
	for id in EnigmesPerimetre.ETAPES:
		gestes._resoudre(p.enigmes, id)
	p.extras.trouver("P101")
	Jeu.duree_jeu = 1234.0
	await t.attendre(Perimetre.DUREE_PORTE + 0.3)
	var corps = t._corps_test(Vector3(Perimetre.ZONE_FINALE.position.x + 0.05, 0, 14.5))
	await t._images_physiques(5)
	var bord: bool = fins[0] == 0 and not Jeu.a("chapitre_11")
	corps.global_position = Vector3(324.8, 0, 14.5)
	await t._images_physiques(6)
	corps.queue_free()
	var b := Jeu.bilan_fige.duplicate(true)
	t.ok(bord and fins[0] == 1 and Jeu.a("chapitre_11") and Jeu.chapitre_ouvert == 10 and b.get("courrier") == "transmettre" and b.get("preuves") == 1 and not _fichier()["campagne"]["perimetre"]["bilan"].is_empty(), "PI15 la fin demande le corps entier sous l'abribus, une seule fois ; le rapport est figé et la partie écrite avant le fondu")
	var lignes := "|".join(PackedStringArray(Jeu.lignes_bilan()))
	var attendues := ["Preuves trouvées : 1 sur 4", PartiePerimetre.AVIS_PREUVES, PartiePerimetre.CONCLUSIONS, "Lieux visités : "]
	# Après la fin : rien ne change plus le rapport, même en revenant plus tard par le menu.
	Jeu.noter_betise("ruche")
	await _oter(p)
	Jeu.changer_chapitre(9)
	Jeu.changer_chapitre(10)
	p = await _construire()
	var meme: bool = Jeu.bilan_fige.hash() == b.hash() and p.chapitre_fini and Jeu.etape_courante() == ""
	p = await _reprendre(p)
	meme = meme and "|".join(PackedStringArray(Jeu.lignes_bilan())) == lignes and Jeu.duree_jeu == 1234.0
	t.ok(meme and attendues.all(func(x): return lignes.contains(x)) and Jeu.bilans_figes().any(func(x): return x["chapitre"] == 10), "PI16 revenir par le menu ou relire le fichier garde le rapport à l'identique %s" % [lignes])
	var pr = t._principal_essai(10)
	pr.perimetre = p
	pr._ecran_fin_perimetre()
	var ecran: bool = pr.interface.titre == Fin.TITRE_10 and pr.interface.noms() == ["Rejouer le chapitre 10", Fin.BOUTON_AUTRE, "Quitter"] and Fin.entrees_rapport()[2]["texte"] == Fin.SUITE_10
	pr.interface.boutons[1][1].call()
	ecran = ecran and pr.interface.noms().has("9. Le centre de contrôle")
	pr.interface.boutons[-1][1].call()
	ecran = ecran and pr.interface.titre == Fin.TITRE_10
	t.ok(ecran, "PI17 écran de fin du chapitre 10 : rejouer, revenir à un autre chapitre, quitter ; la suite est seulement annoncée")
	pr.recommencer()
	var d := _fichier()
	t.ok(Jeu.drapeaux.is_empty() and Jeu.bilan_fige.is_empty() and d["campagne"]["controle"]["flags"].has("chapitre_10") and Jeu.chapitre == 10, "PI18 rejouer le chapitre 10 ne remet à zéro que lui ; le centre de contrôle reste fini")
	pr.queue_free()
	Jeu.reprise_directe = false
	await _oter(p)


# --- La visite reste à part ---------------------------------------------------------------------

func _visite_a_part() -> void:
	var p := await _entrer()
	gestes._resoudre(p.enigmes, "E73")
	Jeu.sauvegarder()
	var lance := Jeu.commencer_visite(10)
	var avant := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	p.queue_free()
	await t.get_tree().process_frame
	var v := Perimetre.new()
	t.add_child(v)
	Jeu.niveau = v
	v.enigmes.persistant = true
	await t._images_physiques(3)
	var neuve: bool = v.faits.is_empty()
	for id in ["E73", "E74"]:
		gestes._resoudre(v.enigmes, id)
	v.extras.trouver("P101")
	Jeu.sauvegarder()
	var intact := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == avant and FileAccess.file_exists(VISITE)
	v.queue_free()
	await t.get_tree().process_frame
	Jeu.finir_visite()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	t.ok(lance and neuve and intact and Jeu.chapitre == 10 and PartiePerimetre.faits() == ["E73"] and Jeu.preuves.is_empty(), "PI19 une visite d'essai pendant le chapitre 10 part de zéro et laisse la partie telle quelle")
	EnigmesPerimetre.effacer()


func _essai() -> void:
	t._effacer_sauvegardes()
	Jeu.fermer_session()
	var neuf := Jeu.preparer_essai(10)
	t.ok(neuf and Jeu.chapitre == 10 and Jeu.chapitre_ouvert == 10 and Jeu.changer_chapitre(9) and Jeu.changer_chapitre(10), "PI20 « --essai-chapitre=10 » : une partie d'essai au début du chapitre 10, et l'on peut changer de chapitre")
