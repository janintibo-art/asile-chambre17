class_name TestsCampagne
extends RefCounted
## Tests de la v64 (audit de la v61, A09 à A11) : la campagne entière du chapitre 1 au chapitre 10,
## sans combat ni outil facultatif, relue depuis le fichier après chaque étape ; la charte des
## secteurs ; la page Carnet ; la taille des inscriptions. Groupe « campagne64 ».

## Outils de combat et entraînement : la campagne doit se finir sans aucun d'eux.
const FACULTATIFS := ["s4_outil", "s4_tutoriel", "s5_o51", "s6_o61", "s7_o71"]
## Hauteur de ligne minimale d'une inscription (m) : décor lu à 60 cm, objet en main à 30 cm.
const LIGNE_DECOR := 0.012
const LIGNE_MAIN := 0.008
## Où se trouve la main, chapitre par chapitre : ce que le joueur lâche tombe là, dans le niveau.
const MAIN := [Vector3(2.5, 1.2, 2.5), Vector3(8.0, 1.0, 7.2), Vector3(23.0, 1.0, 7.2), Vector3(6.0, 1.0, 6.0),
	Vector3(29.0, 1.0, 6.0), Vector3(50.0, 1.0, 6.0), Vector3(74.0, 1.0, 10.5), Vector3(150.0, 1.0, 14.5), Vector3(186.0, 1.0, 14.5), Vector3(242.0, 1.0, 14.5)]

var t: Node
## Le corps du joueur, qui déclenche les zones.
var corps: CharacterBody3D
var _reprises := 0
var _ecarts := []


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Campagne entière sans combat, charte des secteurs, carnet (v64) --")
	var avant: Dictionary = Jeu.reglages.duplicate(true)
	var vr_avant: bool = Jeu.en_vr
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	Jeu.reglages["difficulte"] = "normal"
	await _campagne()
	await _charte()
	await _carnet()
	Jeu.en_vr = vr_avant
	Jeu.reglages = avant
	await _vider()
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


# --- La campagne (A11) --------------------------------------------------------------------------

func _campagne() -> void:
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.intro_terminee = true
	await _construire(1)
	await _chapitre_1()
	_fin(1, "CP01")
	await _suivant(2)
	await _chapitre_2()
	_fin(2, "CP02")
	await _suivant(3)
	await _chapitre_3()
	_fin(3, "CP03")
	await _suivant(4)
	await _chapitre_4()
	_fin(4, "CP04")
	await _suivant(5)
	await _chapitre_5()
	_fin(5, "CP05")
	await _suivant(6)
	await _chapitre_6()
	_fin(6, "CP06")
	await _suivant(7)
	await _chapitre_7()
	_fin(7, "CP07")
	await _suivant(8)
	await _chapitre_8()
	_fin(8, "CP11")
	await _suivant(9)
	await _chapitre_9()
	_fin(9, "CP12")
	await _suivant(10)
	await _chapitre_10()
	_fin(10, "CP13")
	t.ok(_ecarts.is_empty() and _reprises >= 40, "CP08 A11 %d reprises depuis le fichier, une après chaque étape : mêmes étapes faites, mêmes objets essentiels (%s)" % [_reprises, "aucun écart" if _ecarts.is_empty() else ", ".join(PackedStringArray(_ecarts))])
	# Le fichier final, relu par un jeu neuf, garde les dix chapitres finis.
	await _relire(10)
	var finis := 0
	for n in range(1, 11):
		var d: Dictionary = Jeu.drapeaux if n == Jeu.chapitre else Jeu.blocs[n]["flags"]
		if d.has(Jeu.REGISTRE[n]["fin"]):
			finis += 1
	t.ok(finis == 10 and Jeu.bilans_figes().size() == 10, "CP09 A11 partie finie puis relue : les dix chapitres sont terminés, avec leurs dix bilans")


func _chapitre_1() -> void:
	t._essayer(_niveau().matelas)
	await t.attendre(1.0)
	_prendre("K01")
	await _etape("clé")
	t._essayer(_niveau().tiroir_haut, _prendre("K01"))
	await t.attendre(1.0)
	await _etape("tiroir")
	t._essayer(_niveau().tableau)
	await t.attendre(1.3)
	_prendre("F01")
	await _etape("cartouche")
	t._essayer(_niveau().pochette)
	await t.attendre(0.6)
	var outil := _prendre("T01")
	t._essayer(_niveau().vis[0], outil)
	t._essayer(_niveau().vis[1], outil)
	await t.attendre(1.0)
	t._essayer(_niveau().cache)
	await t.attendre(0.6)
	await _etape("panneau")
	t._essayer(_niveau().logement, _prendre("F01"))
	t._essayer(_niveau().cache)
	await t.attendre(0.6)
	await _etape("digicode")
	t._essayer(_niveau().poubelle)
	await t.attendre(1.0)
	for id in ["D01", "D02", "D03"]:
		t._essayer(_niveau().zone_assemblage, _prendre(id))
	await _etape("note")
	for c in ["0", "3", "1", "7", "VALIDER"]:
		_niveau().appuyer_touche(c, _niveau().touches[0])
	await _etape("code")
	t._essayer(_niveau().porte)
	await t.attendre(3.0)
	_niveau().franchir_seuil()


func _chapitre_2() -> void:
	(_niveau() as Aile).ouvrir_porte_laterale(false)
	await _etape("porte latérale")
	t._essayer(_niveau().enigmes.tiroir_16)
	await t.attendre(0.6)
	_prendre("K21")
	await _etape("E09")
	t._essayer(_niveau().enigmes.portes_casiers[0], _prendre("K21"))
	await t.attendre(0.9)
	_prendre("B21")
	await _etape("E10")
	t._essayer(_niveau().enigmes.fiche)
	for i in 3:
		while int(_niveau().enigmes.cadrans[i]) != int(EnigmesAile.COMBINAISON[i]):
			t._essayer(_niveau().enigmes.molettes[i])
	t._essayer(_niveau().enigmes.loquet)
	await t.attendre(0.8)
	_prendre("B22")
	await _etape("E11")
	t._essayer(_niveau().enigmes.lecteur_local, _prendre("B22"))
	await t.attendre(Aile.DUREE_PORTE + 0.4)
	await _etape("E12")
	for i in 3:
		t._essayer(_niveau().enigmes.logements[i], _prendre("M2%d" % (i + 1)))
	t._essayer(_niveau().enigmes.bouton_marche)
	await t.attendre(EnigmesAile.DUREE_COURANT + 0.3)
	await _etape("E13")
	t._essayer(_niveau().enigmes.prises[0], _prendre("C21"))
	t._essayer(_niveau().enigmes.prises[1], _prendre("C21"))
	t._essayer(_niveau().enigmes.bouton_liaison)
	await _etape("E14")
	t._essayer(_niveau().enigmes.lecteur_grille, _prendre("B21"))
	await t.attendre(EnigmesAile.DUREE_GRILLE + 0.5)
	await _etape("E15")
	await _marcher(Vector3(18.8, 0, 7.2), Vector3(2.0, 0, 0), 80)


func _chapitre_3() -> void:
	t._essayer(_niveau().enigmes.fente_catalogue, _prendre("T31"))
	t._essayer(_niveau().enigmes.bouton_rechercher)
	await _etape("E18")
	for i in 3:
		t._essayer(_niveau().enigmes.portes_casiers[i])
	await t.attendre(0.9)
	for id in ["D31", "D32", "D33"]:
		_prendre(id)
	await _etape("E19")
	for i in 3:
		t._essayer(_niveau().enigmes.boutons_supports[i], _prendre("D3%d" % (i + 1)))
	t._essayer(_niveau().enigmes.bouton_comparer)
	_prendre("R31")
	await _etape("E20")
	t._essayer(_niveau().enigmes.tiroir_audio)
	await t.attendre(0.6)
	t._essayer(_niveau().enigmes.lecteur_bande, _prendre("C31"))
	t._essayer(_niveau().enigmes.bouton_lecture)
	t._essayer(_niveau().enigmes.bouton_ejecter)
	await t._images_physiques(4)
	await _etape("E21")
	t._essayer(_niveau().enigmes.logements[0], _prendre("R31"))
	t._essayer(_niveau().enigmes.logements[1], _prendre("C31"))
	t._essayer(_niveau().enigmes.bouton_consulter)
	await _etape("E22")
	t._essayer(_niveau().enigmes.selecteur)
	await t.attendre(EnigmesArchives.DUREE_PHASE + 0.3)
	t._essayer(_niveau().enigmes.bouton_relever)
	_prendre("TR31")
	await _etape("E22b")
	t._essayer(_niveau().enigmes.lecteur_armoire, _prendre("TR31"))
	t._taper(_niveau().enigmes, ["2", "4", "0", "6", "VALIDER"])
	await t.attendre(0.9)
	_prendre("B31")
	await _etape("E23")
	t._essayer(_niveau().enigmes.lecteur_porte, _prendre("B31"))
	await t.attendre(EnigmesArchives.DUREE_PORTE + 0.4)
	await _etape("E24")
	await _marcher(Vector3(33.8, 0, 7.6), Vector3(0, 0, 2.0), 90)


func _chapitre_4() -> void:
	t._essayer(_niveau().enigmes.tiroir)
	await t.attendre(0.6)
	await t._images_physiques(30)
	t._essayer(_niveau().enigmes.serrure, _prendre("K41"))
	await t.attendre(EnigmesSousSol.DUREE_PORTE + 0.3)
	await _etape("E25")
	t._essayer(_niveau().enigmes.boutons_logements[0], _prendre("M41"))
	t._essayer(_niveau().enigmes.boutons_logements[1], _prendre("M42"))
	t._essayer(_niveau().enigmes.bouton_marche)
	await _etape("E27")
	for i in 3:
		while int(_niveau().enigmes.roues[i]) != int(EnigmesSousSol.COMBINAISON[i]):
			t._essayer(_niveau().enigmes.boutons_roues[i])
	t._essayer(_niveau().enigmes.bouton_valider)
	await t.attendre(EnigmesSousSol.DUREE_PORTE + 0.3)
	await _etape("E28")
	await _marcher(Vector3(14.8, 0, 6.0), Vector3(2.0, 0, 0), 150)
	await t.attendre(1.8)
	await _placer(Vector3(20.0, 0, 1.2))
	t._essayer(_niveau().enigmes.bouton_ecran)
	await t.attendre(1.0)
	t._essayer(_niveau().enigmes.bouton_calmer)
	await t.attendre(EnigmesSousSol.DUREE_RETRAIT + 0.3)
	await _etape("E29")
	t._essayer(_niveau().enigmes.boitier)
	await t.attendre(0.8)
	_prendre("A41")
	await _etape("E30")
	await _marcher(Vector3(19.0, 0, 7.0), Vector3(0, 0, 2.0), 90)
	await _placer(Vector3(21.0, 0, 8.9))
	t._essayer(_niveau().enigmes.boutons_bypass[1])
	t._essayer(_niveau().enigmes.boutons_bypass[2])
	await _etape("E31")
	t._essayer(_niveau().enigmes.lecteur, _prendre("A41"))
	await t.attendre(EnigmesSousSol.DUREE_PORTE + 0.3)
	await _etape("E32")
	await _marcher(Vector3(21.0, 0, 6.0), Vector3(2.0, 0, 0), 120)


func _chapitre_5() -> void:
	for n in range(1, 14):
		if n == 11:
			# La reprise rend le joueur au point de départ : il retourne au refuge du noyau.
			t._placer_corps_labo(Vector3(42.7, 0, 9.3))
			await t._images_physiques(3)
		await t._etape_labo_v40(_niveau(), n)
		if n == 13:
			await t.attendre(Laboratoire.DUREE_PORTE + 0.3)
		# Une rencontre commencée se rejoue depuis son début : pas de reprise entre ses deux séquences.
		if n != 11:
			await _etape("E%d (étape %d)" % [33 + mini(n / 2, 7), n])
	t._placer_corps_labo(Vector3(46.0, 0, 6.0))
	await t._images_physiques(4)
	_niveau().franchir_seuil()
	_liberer_corps_du_niveau()


func _chapitre_6() -> void:
	for n in range(1, 14):
		await t._etape_sortie_v47(_niveau(), n, "copie")
		if n < 13:
			await _etape("sortie, étape %d" % n)
	_liberer_corps_du_niveau()


func _chapitre_7() -> void:
	_niveau().bouton_ouvrir.sur_activer.call(null)
	await t.attendre(CourSilence.DUREE_PORTE + 0.3)
	await _placer(Vector3(74.0, 0, 10.5))
	for k in 60:
		await t._images_physiques(1)
		if Jeu.a("s7_arrivee"):
			break
	await _etape("E49")
	(_niveau().enigmes.boutons["PlanN72"] as Bouton).sur_activer.call(null)
	await _etape("E50")
	t._essayer(_niveau().enigmes.boutons_logements["M71"], _prendre("M71"))
	while _niveau().enigmes.selecteurs["kiosque"] != "T-06":
		(_niveau().enigmes.boutons["Selecteur_kiosque"] as Bouton).sur_activer.call(null)
	_niveau().enigmes.transmettre(true)
	_prendre("A71")
	await _etape("E51")
	t._essayer(_niveau().enigmes.boutons_logements["M72"], _prendre("M72"))
	while _niveau().enigmes.selecteurs["relais"] != "L-04":
		(_niveau().enigmes.boutons["Selecteur_relais"] as Bouton).sur_activer.call(null)
	_niveau().enigmes.copier(true)
	_prendre("A72")
	await _etape("E52")
	t._essayer(_niveau().enigmes.boutons_logements["A71"], _prendre("A71"))
	t._essayer(_niveau().enigmes.boutons_logements["A72"], _prendre("A72"))
	_niveau().enigmes.marche(true)
	await t.attendre(CourSilence.DUREE_PORTE + 0.3)
	await _etape("E53")
	await _placer(Vector3(112.0, 0, 14.5))
	await t.attendre(EnigmesCour.DELAI_D71 + EnigmesCour.DELAI_G71 + 1.0)
	(_niveau().enigmes.boutons["Refuge_Feuille"] as Bouton).sur_activer.call(null)
	(_niveau().enigmes.boutons["Refuge_Calmer"] as Bouton).sur_activer.call(null)
	(_niveau().enigmes.boutons["Refuge_Station"] as Bouton).sur_activer.call(null)
	(_niveau().enigmes.boutons["Refuge_Valider"] as Bouton).sur_activer.call(null)
	# Le robot roule jusqu'à son quai, puis on confirme.
	for k in 400:
		_niveau().enigmes.avancer_g71(0.25)
		(_niveau().enigmes.boutons["Refuge_Confirmer"] as Bouton).sur_activer.call(null)
		if Jeu.a("s7_g71_resolu"):
			break
	await t.attendre(CourSilence.DUREE_PORTE + 0.3)
	await _etape("E54")
	_niveau().enigmes.demander_acces(true)
	t._essayer(_niveau().enigmes.boutons["Lecteur_pavillon"], _prendre("B71"))
	await t.attendre(CourSilence.DUREE_PORTE + 0.3)
	await _etape("E55")
	await _placer(Vector3(141.0, 0, 14.5))
	_niveau().franchir_seuil()


## Le pavillon (v71) : l'aile sud d'abord, et une reprise au milieu de la certification.
func _chapitre_8() -> void:
	var gestes := TestsPavillonEnigmes.new(t)
	for id in ["E57", "E60", "E61", "E58", "E59", "E62"]:
		gestes._resoudre(_niveau().enigmes, id)
		await t.attendre(Pavillon.DUREE_PORTE + 0.2)
		await _etape(id)
	for i in EnigmesPavillon.TOURS.size():
		gestes._agir(_niveau().enigmes, "Choix_%d" % EnigmesPavillon.TOURS[i]["preuve"])
		await _etape("E63, réponse %d choisie" % (i + 1))
		gestes._agir(_niveau().enigmes, "Valider_E63")
		await t.attendre(Pavillon.DUREE_PORTE + 0.2 if i == 2 else 0.0)
		await _etape("E63, réponse %d" % (i + 1))
	await _placer(Vector3(177.0, 0, 14.5))


## Le centre de contrôle (v76), avec une reprise au milieu de la conversation et une autre avant de
## confirmer le choix.
func _chapitre_9() -> void:
	var gestes := TestsControleEnigmes.new(t)
	for id in EnigmesControle.ETAPES:
		if id == "E67":
			gestes._poser(_niveau().enigmes, "E67_3", "E67_A")
			await _etape("E67, une bande posée")
		if id == "E71":
			gestes._agir(_niveau().enigmes, "Choix_2")
			await _etape("E71, choix pas confirmé")
			gestes._agir(_niveau().enigmes, "Valider_E71")
		else:
			gestes._resoudre(_niveau().enigmes, id)
		await t.attendre(CentreControle.DUREE_PORTE + 0.2)
		await _etape(id)
	await _placer(Vector3(233.0, 0, 14.5))


## Au-delà du périmètre (v80), par la voie ferrée d'abord, avec une reprise au milieu des wagons et une
## autre avec l'eau à mi-hauteur.
func _chapitre_10() -> void:
	var gestes := TestsPerimetreEnigmes.new(t)
	for id in ["E73", "E76", "E77", "E74", "E75", "E78", "E79", "E80"]:
		if id == "E76":
			gestes._envoyer(_niveau().enigmes, 0, 1)
			await _etape("E76, un wagon déplacé")
		if id == "E75":
			gestes._agir(_niveau().enigmes, "Vanne_1")
			await _etape("E75, une vanne ouverte")
		gestes._resoudre(_niveau().enigmes, id)
		await t.attendre(Perimetre.DUREE_PORTE + 0.2)
		await _etape(id)
	await _placer(Vector3(324.8, 0, 14.5))


## Bilan d'un chapitre : terminé, aucun outil facultatif, aucune rencontre finie par un combat.
func _fin(n: int, code: String) -> void:
	var sans := FACULTATIFS.all(func(f): return not Jeu.a(f))
	var combats := []
	var m = _niveau().enigmes.get("methodes") if n >= 4 else {}
	for k in (m if typeof(m) == TYPE_DICTIONARY else {}):
		if str(m[k]) in ["combat", "neutralisation", "neutralise", "outil"]:
			combats.append(k)
	if not Jeu.a(Jeu.REGISTRE[n]["fin"]):
		print("  %s étape %s, faites : %s" % [code, Jeu.etape_courante(), str(_cles(Jeu.drapeaux))])
	var ouvert := mini(n + 1, Jeu.CHAPITRES)
	t.ok(Jeu.a(Jeu.REGISTRE[n]["fin"]) and Jeu.chapitre_ouvert == ouvert and sans and combats.is_empty() and Jeu.etape_courante() == "", "%s A11 chapitre %d fini par les seules étapes obligatoires, sans outil ni combat%s" % [code, n, "" if m == null or (m as Dictionary).is_empty() else " (rencontres : %s)" % str(m)])


## Après une étape : écrire, tout détruire, relire le fichier, reconstruire ; rien ne doit changer.
func _etape(nom: String) -> void:
	_lacher_tout()
	await t._images_physiques(2)
	var drapeaux := _cles(Jeu.drapeaux)
	var objets := _essentiels()
	await _relire(Jeu.chapitre)
	_reprises += 1
	var apres := _cles(Jeu.drapeaux)
	if apres != drapeaux:
		var perdus := drapeaux.filter(func(d): return not apres.has(d))
		var gagnes := apres.filter(func(d): return not drapeaux.has(d))
		_ecarts.append("chapitre %d, %s : étapes perdues %s, ajoutées %s" % [Jeu.chapitre, nom, str(perdus), str(gagnes)])
	var o2 := _essentiels()
	for id in objets:
		if o2.get(id, "") != objets[id]:
			_ecarts.append("chapitre %d, %s : %s « %s » devient « %s »" % [Jeu.chapitre, nom, id, objets[id], o2.get(id, "absent")])


## État de chaque objet essentiel : « utilisé », « caché » ou « à prendre » (dans un lieu du niveau).
func _essentiels() -> Dictionary:
	var r := {}
	for id in Jeu.objets:
		var o: Objet = Jeu.objets[id]
		if o == null or not is_instance_valid(o) or not o.essentiel:
			continue
		if o.consomme:
			r[id] = "utilisé"
		elif not o.actif:
			r[id] = "caché"
		elif Carnet.nom_lieu(Jeu.chapitre, o.global_position) == "" or o.global_position.y < -0.05:
			r[id] = "perdu en %s" % str(o.global_position)
			_ecarts.append("chapitre %d : %s hors du niveau" % [Jeu.chapitre, id])
		else:
			r[id] = "à prendre"
	return r


func _cles(d: Dictionary) -> Array:
	var r := []
	for k in d:
		if d[k]:
			r.append(k)
	r.sort()
	return r


func _suivant(n: int) -> void:
	await _relire(n - 1)
	t.ok(Jeu.changer_chapitre(n), "CP10 A11 passage au chapitre %d après une relecture du fichier" % n)
	Jeu.reprise_directe = false
	Jeu.intro_terminee = true
	await _construire(n)


func _relire(n: int) -> void:
	_lacher_tout()
	Jeu.sauvegarder()
	await _vider()
	Jeu.nouvelle_partie()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	await _construire(n)


func _construire(n: int) -> void:
	await _vider()
	var niveau: Node3D = [Chambre, Aile, Archives, SousSol, Laboratoire, SortieService, CourSilence, Pavillon, CentreControle, Perimetre][n - 1].new()
	if n >= 8:
		niveau.campagne = true
	t.add_child(niveau)
	Jeu.niveau = niveau
	t.prise.global_position = MAIN[n - 1]
	await t.get_tree().process_frame
	await t._images_physiques(2)
	niveau.restaurer_etat()
	await t._images_physiques(3)


func _vider() -> void:
	_liberer_corps_du_niveau()
	if corps != null and is_instance_valid(corps):
		corps.queue_free()
	corps = null
	if Jeu.niveau != null and is_instance_valid(Jeu.niveau):
		Jeu.niveau.queue_free()
	await t.get_tree().process_frame
	await t.get_tree().process_frame
	Jeu.niveau = null
	Jeu.source_pieces = Callable()


## Les fonctions d'étape des chapitres 5 et 6 posent leur propre corps.
func _liberer_corps_du_niveau() -> void:
	for nom in ["_corps_labo", "_corps_sortie"]:
		var c = t.get(nom)
		if c != null and is_instance_valid(c):
			(c as Node).queue_free()
		t.set(nom, null)


func _niveau() -> Node3D:
	return Jeu.niveau


func _placer(p: Vector3) -> void:
	if corps == null or not is_instance_valid(corps):
		corps = t._corps_test(p)
	corps.global_position = p
	corps.velocity = Vector3.ZERO
	await t._images_physiques(4)


func _marcher(depart: Vector3, vitesse: Vector3, n: int) -> void:
	await _placer(depart)
	await t._marcher(corps, vitesse, n)
	await t._images_physiques(4)


func _lacher_tout() -> void:
	for o in Jeu.objets.values():
		if o != null and is_instance_valid(o) and (o as Objet).tenu:
			(o as Objet).lacher(false)


func _prendre(id: String) -> Objet:
	_lacher_tout()
	var o: Objet = Jeu.objets.get(id)
	if o == null or not o.actif or o.consomme:
		_ecarts.append("chapitre %d : %s introuvable au moment de le prendre" % [Jeu.chapitre, id])
		return o
	o.saisir(t.prise)
	return o


# --- Charte des secteurs et inscriptions (A09, A10) ---------------------------------------------

func _charte() -> void:
	var murs := {}
	var contrastes := []
	for s in [2, 3, 4, 5, 8, 9]:
		var m := Charte.mur(s)
		var c: Color = m.get_shader_parameter("couleur")
		murs[c.to_html(false)] = true
		contrastes.append(absf(c.get_luminance() - (m.get_shader_parameter("couleur_bande") as Color).get_luminance()))
	t.ok(murs.size() == 6 and contrastes.all(func(x): return x > 0.12) and Charte.mur(1) == Fab.m_mur(), "CH01 A09 les secteurs 2 à 5, 8 et 9 ont chacun leur mur, et le bas de mur se voit aussi en noir et blanc ; la chambre 17 garde le sien")
	var mots := {}
	var lisibles := true
	for s in Charte.REPERES:
		mots[Charte.REPERES[s]["mot"]] = true
		lisibles = lisibles and _contraste(Charte.CLAIR, Charte.REPERES[s]["fond"]) >= 4.5
	t.ok(mots.size() == 9 and lisibles, "CH02 A09 un repère par secteur (chapitres 2 à 10) : un mot différent et un contraste d'au moins 4,5 pour 1")
	var poses := true
	var petites := []
	var debordent := []
	for n in range(1, 11):
		t._effacer_sauvegardes()
		Jeu.nouvelle_partie()
		Jeu.chapitre_ouvert = n
		Jeu.chapitre = n
		if n > 1:
			Jeu.recommencer_chapitre()
		await _construire(n)
		if n > 1:
			var r := _niveau().find_child("Repere_%d" % n, true, false) as Label3D
			poses = poses and r != null and not _derriere(r)
			if r == null or _derriere(r):
				print("  CH03 chapitre %d : repère absent ou caché" % n)
		for x in _niveau().find_children("*", "Label3D", true, false):
			var l := x as Label3D
			if l.text.strip_edges() == "" or not l.visible:
				continue
			var haut: float = l.font_size * l.pixel_size * l.global_basis.get_scale().y
			var anc: Node = l.get_parent()
			while anc != null and not anc is Objet:
				anc = anc.get_parent()
			# Un papier posé à plat se lit penché dessus, d'aussi près qu'un objet en main.
			var a_plat: bool = l.global_basis.z.normalized().y > 0.9
			if anc is Objet and l.name == "Texte" and (anc as Objet).est_papier:
				var feuille: AABB = ((anc as Objet).get_node("Surface") as MeshInstance3D).mesh.get_aabb()
				var bloc := l.get_aabb()
				if bloc.size.y > feuille.size.z + 0.001:
					debordent.append("ch. %d %s : %.0f mm sur %.0f" % [n, (anc as Objet).id_objet, bloc.size.y * 1000.0, feuille.size.z * 1000.0])
			if haut < (LIGNE_MAIN if anc is Objet or a_plat else LIGNE_DECOR) - 0.00001:
				petites.append("ch. %d « %s » %.1f mm" % [n, l.text.left(24).replace("\n", " "), haut * 1000.0])
	t.ok(poses, "CH03 A09 chaque secteur a son repère, visible à un mètre et demi, rien devant")
	t.ok(petites.is_empty(), "CH04 A10 aucune inscription trop petite en VR dans les dix chapitres : 12 mm au moins sur le décor, 8 mm sur ce qui se lit en main ou posé à plat (%s)" % ("aucune" if petites.is_empty() else ", ".join(PackedStringArray(petites))))
	t.ok(debordent.is_empty(), "CH06 A10 aucun texte ne déborde de sa feuille (%s)" % ("aucun" if debordent.is_empty() else ", ".join(PackedStringArray(debordent))))
	# Les sas communs : mêmes murs des deux côtés.
	t.ok(SousSol.secteur_de("sas_labo") == 5 and SousSol.secteur_de("pompes") == 4 and Archives.secteur_de("sas") == 2 and Archives.secteur_de("audio") == 3 and SortieService.mur_de("sas_labo") == Charte.mur(5), "CH05 A09 les sas communs à deux chapitres ont les mêmes murs des deux côtés")


## Quelque chose de solide entre le repère et un regard à 1,5 m, bien en face ?
func _derriere(l: Label3D) -> bool:
	var a := l.global_position + l.global_basis.z.normalized() * 0.03
	var b := l.global_position + l.global_basis.z.normalized() * 1.5
	var q := PhysicsRayQueryParameters3D.create(b, a, Interaction.MASQUE_MONDE)
	return not l.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


static func _contraste(a: Color, b: Color) -> float:
	var la := _luminance(a)
	var lb := _luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


static func _luminance(c: Color) -> float:
	var l := c.srgb_to_linear()
	return 0.2126 * l.r + 0.7152 * l.g + 0.0722 * l.b


# --- La page Carnet (A10) -----------------------------------------------------------------------

func _carnet() -> void:
	var niveaux := {2: Aile.ZONES, 3: Archives.ZONES, 4: SousSol.ZONES, 5: Laboratoire.ZONES, 6: SortieService.ZONES, 7: CourSilence.ZONES, 8: Pavillon.ZONES, 9: CentreControle.ZONES, 10: Perimetre.ZONES}
	var nommes := true
	for n in niveaux:
		for z in niveaux[n]:
			var c: Vector2 = (niveaux[n][z] as Rect2).get_center()
			nommes = nommes and Carnet.nom_lieu(n, Vector3(c.x, 1.6, c.y)) == Carnet.LIEUX[n].get(z, "?")
	t.ok(nommes and Carnet.nom_lieu(1, Vector3(2, 1.6, 2)) == "la chambre 17" and Carnet.nom_lieu(3, Vector3(500, 0, 0)) == "", "CA01 A10 chaque lieu des dix chapitres a un nom en clair dans le carnet")
	Jeu.nouvelle_partie()
	var m := Menu.new(null)
	var vide := not _textes(m).has("Déjà fait")
	for d in ["cle", "tiroir_ouvert"]:
		Jeu.poser(d)
	var deux := _textes(m)
	for f in Carnet.FAITS[1]:
		Jeu.poser(f[0])
	var tout := "\n".join(PackedStringArray(_textes(m)))
	t.ok(vide and deux.has("Déjà fait") and "\n".join(PackedStringArray(deux)).contains("Tiroir de la table de nuit ouvert.") and not "\n".join(PackedStringArray(deux)).contains("Digicode") and tout.contains("4 étapes avant") and tout.contains("Porte de la chambre déverrouillée."), "CA02 A10 « Déjà fait » : rien au départ, seulement les étapes faites, les quatre dernières quand il y en a plus")
	# Rien n'est ajouté à la sauvegarde.
	var avant: Array = Jeu.donnees_sauvegarde().keys() if Jeu.has_method("donnees_sauvegarde") else []
	_textes(m)
	t.ok(avant == (Jeu.donnees_sauvegarde().keys() if Jeu.has_method("donnees_sauvegarde") else []), "CA03 A10 ouvrir le carnet ne change pas la sauvegarde")
	# Beaucoup d'indices : par pages dans le casque, tout d'un coup sur l'écran (la molette défile).
	Jeu.nouvelle_partie()
	for i in 13:
		Jeu.ajouter_note("X%02d" % i, "Indice %02d" % i, "Texte")
	Jeu.en_vr = true
	m = Menu.new(null)
	var vus := {}
	var tailles := []
	for k in 3:
		var n := 0
		for x in _textes(m):
			if str(x).begins_with("Relire : "):
				vus[x] = true
				n += 1
		tailles.append(n)
		_appuyer(m, "Indices plus anciens")
	var premier := _textes(m).has("Relire : Indice 12")
	Jeu.en_vr = false
	var ecran := _textes(Menu.new(null)).filter(func(x): return str(x).begins_with("Relire : ")).size()
	t.ok(vus.size() == 13 and tailles == [6, 6, 1] and premier and ecran == 13, "CA04 A10 treize indices : dans le casque six par page, les derniers d'abord, tous accessibles (%s) ; sur l'écran, la liste entière" % str(tailles))


func _textes(m: Menu) -> Array:
	return m.entrees().map(func(e): return e["texte"])


func _appuyer(m: Menu, debut: String) -> void:
	for e in m.entrees():
		if e["type"] == "bouton" and str(e["texte"]).begins_with(debut):
			(e["action"] as Callable).call()
			return
	# Dernière page : le bouton ramène aux plus récents.
	for e in m.entrees():
		if e["type"] == "bouton" and str(e["texte"]).begins_with("Indices les plus récents"):
			(e["action"] as Callable).call()
			return
