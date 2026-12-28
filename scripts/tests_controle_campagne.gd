class_name TestsControleCampagne
extends RefCounted
## Tests de la v76 : le centre de contrôle devient le chapitre 9 de la partie. Registre, ouverture par
## la vraie fin du pavillon, une seule autorité de sauvegarde, rapport figé, visite d'essai à part.
## Groupe « controle76 ». La campagne entière est dans campagne64.

const VISITE := "user://test_visite_campagne9.json"

var t: Node
var gestes: TestsControleEnigmes


func _init(tests: Node) -> void:
	t = tests
	gestes = TestsControleEnigmes.new(tests)


func lancer() -> void:
	print("-- Centre de contrôle : chapitre 9 de la campagne (v76) --")
	var vr_avant: bool = Jeu.en_vr
	var visite_avant := EnigmesControle.CHEMIN
	EnigmesControle.CHEMIN = VISITE
	EnigmesControle.effacer()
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
	await _choix()
	await _fin()
	await _visite_a_part()
	_essai()
	EnigmesControle.effacer()
	EnigmesControle.CHEMIN = visite_avant
	Jeu.en_vr = vr_avant
	Jeu.niveau = null
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


# --- Outils -------------------------------------------------------------------------------------

## Le fichier d'une partie dont le pavillon est fini.
static func partie(ouvert := 9) -> Dictionary:
	var d := TestsPavillonCampagne.partie("temoin", ouvert)
	var f := {}
	for k in PartiePavillon.CHAINE_FIN:
		f[k] = true
	d["campagne"]["chapitre"] = 8
	d["campagne"]["pavillon"] = {"schema_version": Jeu.SCHEMA, "flags": f, "intro_finished": true, "bilan": {"duree": 900.0, "aides": 0, "preuves": 1, "betises": 0}}
	return d


func _ouvrir(d: Dictionary) -> void:
	Jeu.detacher_decor()
	Jeu.appliquer_donnees(d.duplicate(true))


## Le centre de la partie en mémoire, comme après un changement de chapitre ou « Continuer ».
func _construire() -> CentreControle:
	var p := CentreControle.new()
	p.campagne = true
	t.add_child(p)
	Jeu.niveau = p
	p.restaurer_etat()
	await t._images_physiques(3)
	return p


func _oter(p: CentreControle) -> void:
	p.queue_free()
	Jeu.detacher_decor()
	Jeu.niveau = null
	await t.get_tree().process_frame


## Écrit, détruit tout, relit le fichier et reconstruit.
func _reprendre(p: CentreControle) -> CentreControle:
	Jeu.sauvegarder()
	await _oter(p)
	Jeu.nouvelle_partie()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	return await _construire()


func _entrer() -> CentreControle:
	t._effacer_sauvegardes()
	_ouvrir(partie())
	Jeu.changer_chapitre(9)
	Jeu.intro_terminee = true
	return await _construire()


func _fichier() -> Dictionary:
	return Jeu.examiner_sauvegarde()["donnees"]


func _textes(menu: Menu, page: String) -> String:
	menu.changer_page(page)
	return "|".join(PackedStringArray(menu.entrees().map(func(e): return str(e["texte"]))))


# --- Le contrat du chapitre ---------------------------------------------------------------------

func _contrat() -> void:
	var r := Jeu.registre(9)
	var ordre := {}
	for c in PartieControle.ORDRE:
		ordre[c[0]] = c[1]
	var accord := true
	for id in EnigmesControle.ETAPES:
		var si: Array = (CentreControle.BORNES[id]["si"] as Array).map(PartieControle.drapeau)
		accord = accord and ordre.get(PartieControle.drapeau(id), []) == si and PartieControle.CHAINE_FIN.has(PartieControle.drapeau(id)) and (r["aides"][id] as Array).size() == 3
	accord = accord and Carnet.FAITS[9].map(func(f): return f[0]) == EnigmesControle.ETAPES.map(PartieControle.drapeau) and Carnet.LIEUX[9] == CentreControle.NOMS
	t.ok(r["cle"] == "controle" and r["fin"] == "chapitre_10" and r["preuves"] == DonneesControle.PREUVES.keys() and r["betises"].size() == 4 and (r["aides"]["E72"] as Array).size() == 3 and Menu.texte_chapitre(9, "recommencer", "?") == "Recommencer le centre de contrôle", "CI01 le chapitre 9 est dans le registre : bloc, fin, preuves, bêtises, aides, textes du menu")
	t.ok(accord and PartieControle.CHOIX.keys() == EnigmesControle.CHOIX.map(func(c): return c[0]), "CI02 l'ordre des étapes relu dans une sauvegarde est celui des énigmes ; chaque étape a ses trois aides et sa ligne au carnet")


# --- Les parties d'avant la v76 -----------------------------------------------------------------

func _anciennes_parties() -> void:
	t._effacer_sauvegardes()
	var v75 := partie(8)
	_ouvrir(v75)
	var ouvre: bool = Jeu.donnees_valides(v75) and Jeu.chapitre == 8 and Jeu.chapitre_ouvert == 9 and not Jeu.blocs.has(9)
	var ailleurs := partie(8)
	ailleurs["campagne"]["chapitre"] = 2
	_ouvrir(ailleurs)
	ouvre = ouvre and Jeu.chapitre == 2 and Jeu.chapitre_ouvert == 9
	var fermes := []
	for casse in [["chapitre_9"], PartiePavillon.CHAINE_FIN.filter(func(k): return k != "s8_e62"), PartiePavillon.CHAINE_FIN.filter(func(k): return k != "chapitre_9")]:
		var d := partie(8)
		var f := {}
		for k in casse:
			f[k] = true
		d["campagne"]["pavillon"]["flags"] = f
		_ouvrir(d)
		if Jeu.chapitre_ouvert != 8:
			fermes.append(casse)
	t.ok(ouvre and fermes.is_empty(), "CI03 partie d'avant la v76 : le pavillon vraiment fini ouvre le centre de contrôle, où que soit le joueur ; une fin isolée ou incomplète n'ouvre rien %s" % [fermes])


# --- Du pavillon au centre ----------------------------------------------------------------------

func _passage() -> void:
	t._effacer_sauvegardes()
	_ouvrir(partie())
	Jeu.sauvegarder()
	var avant := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	var pr = t._principal_essai(8)
	pr._fin = true
	pr._ecran_fin_pavillon()
	var propose: bool = pr.interface.noms().has(Fin.BOUTON_CONTROLE) and Fin.entrees_rapport()[2]["texte"] == Fin.SUITE_8
	var temp: String = Jeu.CHEMIN_TEMP
	Jeu.CHEMIN_TEMP = "user://dossier_absent/partie.tmp"
	pr.interface.boutons[1][1].call()
	propose = propose and pr.interface.titre == Fin.TITRE_CONTROLE
	pr.interface.boutons[0][1].call()
	var refuse: bool = Jeu.chapitre == 8 and pr.recharges == 0 and pr.interface.titre == "Sauvegarde impossible" and FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == avant
	pr.interface.boutons[1][1].call()
	refuse = refuse and pr.interface.titre == Fin.TITRE_8
	Jeu.CHEMIN_TEMP = temp
	pr._proposer_controle()
	pr.interface.boutons[0][1].call()
	var d := _fichier()
	t.ok(propose and refuse, "CI04 l'écran de fin du pavillon propose le centre de contrôle ; sans pouvoir écrire, on reste devant le rapport et le fichier ne change pas")
	t.ok(Jeu.chapitre == 9 and pr.recharges == 1 and Jeu.chapitre_de(d) == 9 and d["campagne"]["pavillon"]["flags"].has("chapitre_9") and int(d["campagne"]["pavillon"]["bilan"]["preuves"]) == 1, "CI05 passage réussi : la partie est écrite avant de changer de décor, avec le pavillon et son rapport")
	pr.queue_free()
	Jeu.reprise_directe = false


# --- Une seule autorité -------------------------------------------------------------------------

func _une_seule_autorite() -> void:
	# Une visite presque finie existe : la partie ne doit rien y prendre.
	var visite := '{"version":1,"faits":["E65","E66","E67","E68","E69"],"notes":["N94"],"choix":2}'
	var f := FileAccess.open(VISITE, FileAccess.WRITE)
	f.store_string(visite)
	f.close()
	var p := await _entrer()
	var vierge: bool = p.faits.is_empty() and Jeu.notes.is_empty() and not p.enigmes.persistant and Jeu.objectif() == CentreControle.OBJECTIFS["E65"]
	p.enigmes.lire("N94")
	gestes._resoudre(p.enigmes, "E65")
	gestes._relier(p.enigmes, 0, 3)
	gestes._resoudre(p.enigmes, "E66")
	gestes._poser(p.enigmes, "E67_1", "E67_C")
	Jeu.sauvegarder()
	var b: Dictionary = _fichier()["campagne"]["controle"]
	var piece: Dictionary = b["room_state"]
	var doubles := ["faits", "notes", "aides", "duree"].filter(func(k): return piece.has(k))
	doubles += ["preuves", "betises"].filter(func(k): return piece["extras"].has(k))
	t.ok(vierge and FileAccess.get_file_as_string(VISITE) == visite, "CI06 la visite d'essai n'est ni lue ni touchée par la campagne")
	t.ok(doubles.is_empty() and b["flags"] == {"s9_e65": true, "s9_e66": true} and b["essential_object_locations"].is_empty() and piece["cases"]["E67_1"] == "E67_C" and Jeu.a_note("N94"), "CI07 chaque chose n'est écrite qu'une fois : étapes, notes et bilan dans la partie, pièces posées dans l'état du décor %s" % [doubles])
	# Reprise au même endroit, le regard du même côté, dans une salle au-delà de 200 m aussi.
	var corps = t._corps_test(Vector3(198.0, 0, 5.0))
	p.lire_cap = func(): return 1.25
	await t._images_physiques(4)
	Jeu.sauvegarder()
	corps.queue_free()
	p = await _reprendre(p)
	var place := Vector2(p.depart.x, p.depart.z).distance_to(Vector2(198.0, 5.0)) < 0.05 and is_equal_approx(p.cap_depart, 1.25)
	place = place and p.enigmes.contenu.get("E67_1") == "E67_C" and p.porte_ouverte("cabines") and not p.porte_ouverte("repos")
	for id in ["E67", "E68"]:
		gestes._resoudre(p.enigmes, id)
	gestes._agir(p.enigmes, "Nature_2")
	corps = t._corps_test(Vector3(209.0, 0, 6.5))
	await t._images_physiques(4)
	Jeu.sauvegarder()
	corps.queue_free()
	p = await _reprendre(p)
	# Une seconde écriture avant que le corps ne soit suivi garde cet endroit.
	p = await _reprendre(p)
	t.ok(place and Vector2(p.depart.x, p.depart.z).distance_to(Vector2(209.0, 6.5)) < 0.05 and p.enigmes.natures[2] == 0 and p.faits == ["E65", "E66", "E67", "E68"] and p.porte_ouverte("incidents"), "CI08 reprise au même endroit et dans la même direction, jusqu'au bout du centre, avec les pièces posées et les bonnes portes")
	await _oter(p)
	EnigmesControle.effacer()


func _fichiers_abimes() -> void:
	var base := partie()
	base["campagne"]["chapitre"] = 9
	var bloc: Dictionary = Jeu.bloc_depart(9)
	bloc["room_state"] = {"version": 1, "visites": ["postes"], "pos": [186.0, 14.0], "cap": null, "cases": {}, "fils": [-1, -1, -1, -1], "negatif": [3, -2, 1], "place": -1,
		"natures": [-1, -1, -1, -1, -1, -1], "gardee": -1, "choix": -1, "extras": {"cafes": 1, "mois": 0, "annonces": []}}
	base["campagne"]["controle"] = bloc
	var acceptes := []
	for casse in [["version", 9], ["pos", [1]], ["pos", ["a", 2]], ["cases", {"E65_1": 3}], ["fils", [1, 2]], ["negatif", "x"], ["natures", [1]], ["place", "D"], ["visites", "postes"], ["extras", [1]], ["cap", INF]]:
		var d := base.duplicate(true)
		d["campagne"]["controle"]["room_state"][casse[0]] = casse[1]
		if Jeu.donnees_valides(d):
			acceptes.append(casse)
	t.ok(Jeu.donnees_valides(base) and acceptes.is_empty(), "CI09 un état du centre abîmé est refusé, et la copie précédente servira %s" % [acceptes])
	# Des étapes qui se contredisent : il manque E68.
	bloc["flags"] = {"chapitre_10": true, "s9_e65": true, "s9_e66": true, "s9_e67": true, "s9_e69": true, "s9_e70": true, "s9_e71": true}
	bloc["notes"] = [{"id": "C91", "titre": "x", "texte": "x"}, {"id": "C94", "titre": "x", "texte": "x"}, {"id": "N94", "titre": "x", "texte": "x"}, {"id": "N94", "titre": "x", "texte": "x"}, {"id": "P91", "titre": "x", "texte": "x"}]
	bloc["optional_evidence"] = ["P91", "P92", "P99"]
	bloc["bilan"] = {"duree": 10.0, "aides": 0, "preuves": 0, "betises": 0}
	_ouvrir(base)
	var ids := Jeu.notes.map(func(n): return n["id"])
	t.ok(PartieControle.faits() == ["E65", "E66", "E67"] and not Jeu.a("chapitre_10") and Jeu.bilan_fige.is_empty() and ids == ["N94", "P91", "N99"] and Jeu.preuves == ["P91"] and Jeu.notes[0]["texte"] == DonneesControle.NOTES["N94"][1], "CI10 étapes contradictoires : l'état prudent est gardé, les notes suivent les étapes, jamais deux fois %s" % [ids])


# --- Ce qui est facultatif ----------------------------------------------------------------------

func _facultatif() -> void:
	var p := await _entrer()
	p.extras.trouver("P94")
	p.extras._fin_gag = -10.0
	p.extras.interroger()
	p.extras._fin_gag = -10.0
	p.extras.demander_cafe()
	p = await _reprendre(p)
	var garde: bool = Jeu.preuves == ["P94"] and Jeu.a_note("P94") and Jeu.betises == ["temoin"] and p.extras.preuves == ["P94"] and p.extras.betises == ["temoin"] and p.extras.cafes == 1
	var menu := Menu.new(null)
	var carnet := _textes(menu, "carnet")
	var enquete := _textes(menu, "enquete")
	t.ok(garde and carnet.contains("Relire : Brouillon de la version officielle") and carnet.contains("Bêtises : 1 sur 4") and carnet.contains(CentreControle.OBJECTIFS["E65"]) and enquete.contains("Preuve : Brouillon"), "CI11 une preuve et une bêtise du centre vont dans la partie, son carnet et le carnet d'enquête, reprise comprise")
	var partie_menu := _textes(menu, "partie")
	t.ok(partie_menu.contains("Recommencer le centre de contrôle") and partie_menu.contains("Revenir au pavillon (chapitre 8)") and partie_menu.contains("Visite d'essai du centre de contrôle") and not partie_menu.contains("Revenir à ma partie"), "CI12 dans la campagne, le menu Partie est celui des autres chapitres")
	await _oter(p)


func _aides() -> void:
	var p := await _entrer()
	var reglage = Jeu.reglages["aides_immediates"]
	Jeu.reglages["aides_immediates"] = true
	var une := Jeu.etape_courante() == "E65" and Jeu.demander_aide() == DonneesControle.AIDES["E65"][0] and Jeu.niveau_aide == {"E65": 1}
	for id in EnigmesControle.ETAPES:
		gestes._resoudre(p.enigmes, id)
	var seuil := Jeu.etape_courante() == "E72" and Jeu.demander_aide() == DonneesControle.AIDES["E72"][0] and Jeu.objectif().contains("dernier sas")
	p = await _reprendre(p)
	t.ok(une and seuil and Jeu.niveau_aide == {"E65": 1, "E72": 1}, "CI13 les aides suivent la même règle que dans les autres chapitres, jusqu'au dernier sas")
	Jeu.reglages["aides_immediates"] = reglage
	await _oter(p)


# --- Le choix de l'histoire ---------------------------------------------------------------------

func _choix() -> void:
	var ecarts := []
	for i in 3:
		var id: String = EnigmesControle.CHOIX[i][0]
		var p := await _entrer()
		for e in EnigmesControle.ETAPES.slice(0, 6):
			gestes._resoudre(p.enigmes, e)
		gestes._agir(p.enigmes, "Choix_%d" % i)
		# Pas encore confirmé : la partie ne retient rien.
		if PartieControle.choix(Jeu._pieces_vivantes()) != -1:
			ecarts.append(id + " trop tôt")
		gestes._agir(p.enigmes, "Valider_E71")
		p.enigmes.lire("C94")
		# « Continuer » depuis l'accueil : le décor est construit, vierge, avant la relecture du fichier.
		Jeu.sauvegarder()
		await _oter(p)
		Jeu.nouvelle_partie()
		p = CentreControle.new()
		p.campagne = true
		t.add_child(p)
		Jeu.niveau = p
		Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
		p.restaurer_etat()
		var mot := Jeu.notes.filter(func(n): return n["id"] == "C94")
		if p.enigmes.choix != i or mot.size() != 1 or mot[0]["texte"] != EnigmesControle.CHOIX[i][4]:
			ecarts.append(id)
		p.franchir_seuil()
		var lignes := "|".join(PackedStringArray(Jeu.lignes_bilan()))
		await _oter(p)
		Jeu.nouvelle_partie()
		_ouvrir(_fichier())
		if Jeu.bilan_fige.get("choix") != id or not lignes.contains(PartieControle.CHOIX[id][0]) or not lignes.contains(PartieControle.CHOIX[id][1]) or "|".join(PackedStringArray(Jeu.lignes_bilan())) != lignes:
			ecarts.append(id + " rapport")
	t.ok(ecarts.is_empty(), "CI14 garder, transmettre ou demander à voir T-06 : le choix confirmé est retenu, avec le mot du sas et la marge du rapport, reprise comprise %s" % [ecarts])


# --- La fin et le rapport -----------------------------------------------------------------------

func _fin() -> void:
	var p := await _entrer()
	var fins := [0]
	p.fin_chapitre.connect(func(): fins[0] += 1)
	p.fin_visite.connect(func(): fins[0] += 100)
	p.franchir_seuil()
	for id in EnigmesControle.ETAPES:
		gestes._resoudre(p.enigmes, id)
	p.extras.trouver("P91")
	Jeu.duree_jeu = 1234.0
	await t.attendre(CentreControle.DUREE_PORTE + 0.3)
	var corps = t._corps_test(Vector3(230.05, 0, 14.5))
	await t._images_physiques(5)
	var bord: bool = fins[0] == 0 and not Jeu.a("chapitre_10")
	corps.global_position = Vector3(233.0, 0, 14.5)
	await t._images_physiques(6)
	corps.queue_free()
	var b := Jeu.bilan_fige.duplicate(true)
	t.ok(bord and fins[0] == 1 and Jeu.a("chapitre_10") and Jeu.chapitre_ouvert == 10 and b.get("choix") == "transmettre" and b.get("preuves") == 1 and not _fichier()["campagne"]["controle"]["bilan"].is_empty(), "CI15 la fin demande le corps entier dans le dernier sas, une seule fois ; le rapport est figé et la partie écrite avant le fondu")
	var lignes := "|".join(PackedStringArray(Jeu.lignes_bilan()))
	var attendues := ["Preuves trouvées : 1 sur 4", PartieControle.AVIS_PREUVES, PartieControle.CONCLUSIONS, "Lieux visités : "]
	# Après la fin : rien ne change plus le rapport, même en revenant plus tard par le menu.
	Jeu.noter_betise("cafe")
	await _oter(p)
	Jeu.changer_chapitre(8)
	Jeu.changer_chapitre(9)
	p = await _construire()
	var meme: bool = Jeu.bilan_fige.hash() == b.hash() and p.chapitre_fini and Jeu.etape_courante() == ""
	p = await _reprendre(p)
	meme = meme and "|".join(PackedStringArray(Jeu.lignes_bilan())) == lignes and Jeu.duree_jeu == 1234.0
	t.ok(meme and attendues.all(func(x): return lignes.contains(x)) and Jeu.bilans_figes().any(func(x): return x["chapitre"] == 9), "CI16 revenir par le menu ou relire le fichier garde le rapport à l'identique %s" % [lignes])
	var pr = t._principal_essai(9)
	pr.controle = p
	pr._ecran_fin_controle()
	var ecran: bool = pr.interface.titre == Fin.TITRE_9 and pr.interface.noms() == ["Rejouer le centre de contrôle", Fin.BOUTON_PERIMETRE, Fin.BOUTON_AUTRE, "Quitter"] and Fin.entrees_rapport()[2]["texte"] == Fin.SUITE_9
	pr.interface.boutons[2][1].call()
	ecran = ecran and pr.interface.noms().has("8. Le pavillon condamné")
	pr.interface.boutons[-1][1].call()
	ecran = ecran and pr.interface.titre == Fin.TITRE_9
	t.ok(ecran, "CI17 écran de fin du chapitre 9 : rejouer, continuer vers le chapitre 10 (v80), revenir à un autre chapitre, quitter")
	pr.recommencer()
	var d := _fichier()
	t.ok(Jeu.drapeaux.is_empty() and Jeu.bilan_fige.is_empty() and d["campagne"]["pavillon"]["flags"].has("chapitre_9") and Jeu.chapitre == 9, "CI18 rejouer le centre de contrôle ne remet à zéro que lui ; le pavillon reste fini")
	pr.queue_free()
	Jeu.reprise_directe = false
	await _oter(p)


# --- La visite reste à part ---------------------------------------------------------------------

func _visite_a_part() -> void:
	var p := await _entrer()
	gestes._resoudre(p.enigmes, "E65")
	Jeu.sauvegarder()
	var lance := Jeu.commencer_visite(9)
	var avant := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	p.queue_free()
	await t.get_tree().process_frame
	var v := CentreControle.new()
	t.add_child(v)
	Jeu.niveau = v
	v.enigmes.persistant = true
	await t._images_physiques(3)
	var neuve: bool = v.faits.is_empty()
	for id in ["E65", "E66"]:
		gestes._resoudre(v.enigmes, id)
	v.extras.trouver("P91")
	Jeu.sauvegarder()
	var intact := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == avant and FileAccess.file_exists(VISITE)
	v.queue_free()
	await t.get_tree().process_frame
	Jeu.finir_visite()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	t.ok(lance and neuve and intact and Jeu.chapitre == 9 and PartieControle.faits() == ["E65"] and Jeu.preuves.is_empty(), "CI19 une visite d'essai pendant le chapitre 9 part de zéro et laisse la partie telle quelle")
	EnigmesControle.effacer()


func _essai() -> void:
	t._effacer_sauvegardes()
	Jeu.fermer_session()
	var neuf := Jeu.preparer_essai(9)
	t.ok(neuf and Jeu.chapitre == 9 and Jeu.chapitre_ouvert == 9 and Jeu.changer_chapitre(8) and Jeu.changer_chapitre(9), "CI20 « --essai-chapitre=9 » : une partie d'essai au début du centre de contrôle, et l'on peut changer de chapitre")
