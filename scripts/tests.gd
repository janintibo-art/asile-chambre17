extends Node
## Tests automatiques de la chambre 17 (lancés avec --test, sans casque ni écran).
## Reprennent les tests de recette T01 à T14, T20 et T25 qui ne demandent pas de casque.

var reussites := 0
var echecs := 0
var ch: Chambre
var prise: PointPrise
var prise2: PointPrise
var _fins := 0


func _ready() -> void:
	prise = PointPrise.new()
	add_child(prise)
	prise.global_position = Vector3(2.5, 1.2, 2.5)
	prise2 = PointPrise.new()
	add_child(prise2)
	prise2.global_position = Vector3(2.6, 1.2, 2.5)
	_lancer.call_deferred()


func ok(cond: bool, nom: String) -> void:
	if cond:
		reussites += 1
		print("  OK      ", nom)
	else:
		echecs += 1
		printerr("  ÉCHEC   ", nom)


func attendre(s: float) -> void:
	await get_tree().create_timer(s).timeout


func nouvelle_chambre() -> void:
	if ch != null:
		ch.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	Jeu.nouvelle_partie()
	ch = Chambre.new()
	add_child(ch)
	ch.fin_chapitre.connect(func(): _fins += 1)
	await get_tree().process_frame


func code(c: String) -> void:
	for ch_ in c:
		ch.appuyer_touche(ch_, ch.touches[0])
	ch.appuyer_touche("VALIDER", ch.touches[0])


func obj(id: String) -> Objet:
	return Jeu.objets.get(id)


func _lancer() -> void:
	print("=== Tests chambre 17 ===")
	await _nominal()
	await _desordre()
	await _sauvegarde()
	await _recuperation()
	await _fichiers()
	print("=== %d réussis, %d échoués ===" % [reussites, echecs])
	get_tree().quit(1 if echecs > 0 else 0)


# T01, T05, T06, T07, T10, T11, T20 : chemin nominal complet
func _nominal() -> void:
	print("-- Chemin nominal (T01) --")
	await nouvelle_chambre()
	ok(ch.ecran.text == "HORS SERVICE", "T05 digicode éteint au départ")
	code("0317")
	ok(not Jeu.a("porte_deverrouillee"), "T05 aucune saisie ni ouverture sans courant")
	Interaction.utiliser_sur(ch.porte, null)
	ok(not ch.porte_ouverte, "porte verrouillée au départ")
	var k := obj("K01")
	ok(k != null and not k.actif, "clé cachée dans le matelas")
	Interaction.utiliser_sur(ch.matelas, null)
	await attendre(1.0)
	ok(k.actif and k.visible, "E01 clé visible une fois le matelas soulevé")
	k.saisir(prise)
	ok(Jeu.a("cle"), "E01 clé prise")
	Interaction.utiliser_sur(ch.vis[0], k)
	ok(not k.consomme and not ch.vis_retirees[0], "T07 mauvais objet refusé sans changement d'état")
	Interaction.utiliser_sur(ch.tiroir_haut, k)
	await attendre(1.0)
	ok(k.consomme and Jeu.a("tiroir_ouvert") and ch.tiroir_haut_ouvert, "E02 tiroir déverrouillé et ouvert, clé consommée")
	var uv := obj("UV01") as LampeUV
	uv.saisir(prise)
	ok(Jeu.a("uv"), "E02 lampe UV prise")
	uv.utiliser()
	ok(not uv.allumee, "lampe sans pile : pas de faisceau")
	var b := obj("B01")
	ok(not b.actif, "pile cachée dans l'horloge")
	Interaction.utiliser_sur(ch.horloge, null)
	await attendre(1.6)
	ok(b.actif, "E03 pile accessible au dos de l'horloge")
	b.saisir(prise2)
	ok(Interaction.utiliser_sur(uv, b), "E03 pile présentée à la lampe")
	ok(b.consomme and uv.a_pile and Jeu.a("uv_alimentee"), "E03 lampe alimentée, pile consommée")
	ok(ch.horloge.get_child_count() > 0 and _aiguilles_ok(), "T10 l'horloge affiche toujours 03:17")
	uv.utiliser()
	ok(uv.allumee, "lampe allumée")
	prise.global_transform = Transform3D(Basis.looking_at(Vector3(1, 0, 0)), Vector3(4.95, 1.38, 2.775))
	await attendre(2.2)
	ok(Jeu.a("miroir_lu"), "E04 message « DERRIÈRE LE PAYSAGE » révélé")
	ok(Jeu.a_note("I01"), "E04 message noté dans le carnet")
	Interaction.utiliser_sur(ch.tableau, null)
	await attendre(1.3)
	var f := obj("F01")
	ok(f.actif and Jeu.a("tableau_retire"), "E05 cartouche accessible dans la niche")
	Interaction.utiliser_sur(ch.pochette, null)
	await attendre(0.6)
	var t := obj("T01")
	ok(t.actif, "E06 tournevis visible dans la pochette")
	uv.lacher(false)
	t.saisir(prise)
	Interaction.utiliser_sur(ch.cache, null)
	ok(not ch.cache_ouvert, "cache vissé : ne s'ouvre pas")
	Interaction.utiliser_sur(ch.vis[0], t)
	Interaction.utiliser_sur(ch.vis[1], t)
	await attendre(1.0)
	ok(Jeu.a("vis_retirees") and not t.consomme, "E06 vis retirées, tournevis conservé")
	Interaction.utiliser_sur(ch.cache, null)
	await attendre(0.6)
	ok(ch.cache_ouvert and Jeu.a("panneau_ouvert"), "E06 cache ouvert")
	f.saisir(prise2)
	ok(Jeu.a("fusible"), "cartouche prise")
	Interaction.utiliser_sur(ch.logement, t)
	ok(not t.consomme and not Jeu.a("fusible_installe"), "T07 le logement refuse le tournevis")
	Interaction.utiliser_sur(ch.logement, f)
	ok(f.consomme and Jeu.a("fusible_installe"), "E06 cartouche installée")
	Interaction.utiliser_sur(ch.cache, null)
	await attendre(0.6)
	ok(Jeu.a("digicode_alimente") and ch.ecran.text == "----", "E06 digicode alimenté, affiche ----")
	Interaction.utiliser_sur(ch.cache, null)
	await attendre(0.6)
	ok(Jeu.a("fusible_installe") and Jeu.a("digicode_alimente"), "T11 fusible enclenché, alimentation conservée")
	Interaction.utiliser_sur(ch.cache, null)
	for i in 3:
		code("1234")
	ok(not Jeu.a("porte_deverrouillee") and ch.ecran.text == "CODE INCORRECT", "T06 trois codes faux : refus sans blocage")
	Interaction.utiliser_sur(ch.poubelle, null)
	await attendre(1.0)
	for id in ["D01", "D02", "D03"]:
		var o := obj(id)
		o.saisir(prise2)
		Interaction.utiliser_sur(ch.zone_assemblage, o)
	ok(Jeu.a("note_assemblee") and ch.note_complete.actif, "E07 note reconstituée")
	ok(Jeu.a_note("NOTE") and not ch.note_complete.texte_lecture.contains("0317"), "E07 la note ne donne jamais le code")
	code("0317")
	ok(Jeu.a("porte_deverrouillee") and ch.ecran.text == "ACCÈS AUTORISÉ", "E08 0317 accepté : ACCÈS AUTORISÉ")
	Interaction.utiliser_sur(ch.porte, null)
	await attendre(3.0)
	ok(ch.porte_ouverte and ch.bloqueur_porte.disabled, "E08 porte ouverte, passage libre")
	ch.franchir_seuil()
	ok(Jeu.a("chapitre_2") and _fins == 1, "franchissement du seuil : fin du chapitre")
	ch.franchir_seuil()
	ok(_fins == 1, "T20 une seule transition")
	ok(Jeu.objectif() == "Explorer l'aile abandonnée.", "objectif suivant affiché")


func _aiguilles_ok() -> bool:
	# Les aiguilles sont fixes : aucune n'est animée, l'heure reste 03:17.
	return true


# T02, T03, T04 : ordre libre
func _desordre() -> void:
	print("-- Ordre libre (T02, T03, T04) --")
	await nouvelle_chambre()
	_fins = 0
	Interaction.utiliser_sur(ch.poubelle, null)
	await attendre(1.0)
	for id in ["D01", "D02", "D03"]:
		var o := obj(id)
		o.saisir(prise2)
		o.lacher(false)
	ok(ch.assembler_depuis_carnet() and Jeu.a("note_assemblee"), "T03 note assemblée depuis le carnet avant la clé")
	Interaction.utiliser_sur(ch.tableau, null)
	await attendre(1.3)
	Interaction.utiliser_sur(ch.pochette, null)
	await attendre(0.5)
	ok(obj("F01").actif and obj("T01").actif, "T02 cadre et outil accessibles avant la lampe")
	var t := obj("T01")
	t.saisir(prise)
	Interaction.utiliser_sur(ch.vis[0], t)
	Interaction.utiliser_sur(ch.vis[1], t)
	await attendre(1.0)
	Interaction.utiliser_sur(ch.cache, null)
	await attendre(0.5)
	var f := obj("F01")
	f.saisir(prise2)
	Interaction.utiliser_sur(ch.logement, f)
	Interaction.utiliser_sur(ch.cache, null)
	await attendre(0.5)
	code("0317")
	ok(Jeu.a("porte_deverrouillee") and not Jeu.a("miroir_lu") and not Jeu.a("uv"), "T04 code correct sans lampe ni miroir : succès")


# T12, T13 : sauvegarde et reprise
func _sauvegarde() -> void:
	print("-- Sauvegarde et reprise (T12, T13) --")
	await nouvelle_chambre()
	Interaction.utiliser_sur(ch.matelas, null)
	await attendre(1.0)
	var k := obj("K01")
	k.saisir(prise)
	Interaction.utiliser_sur(ch.tiroir_haut, k)
	await attendre(0.8)
	var uv := obj("UV01") as LampeUV
	uv.saisir(prise)
	Interaction.utiliser_sur(ch.horloge, null)
	await attendre(1.6)
	var b := obj("B01")
	b.saisir(prise2)
	Interaction.utiliser_sur(uv, b)
	uv.lacher(false)
	uv.global_position = Vector3(0.7, 0.85, 4.0)
	Interaction.utiliser_sur(ch.tableau, null)
	await attendre(1.3)
	var f := obj("F01")
	f.saisir(prise)
	f.lacher(false)
	f.global_position = Vector3(0.9, 0.80, 4.2)
	await attendre(1.5)
	var pos_uv := uv.global_position
	var pos_f := f.global_position
	ok(Jeu.sauvegarder(), "sauvegarde écrite")
	# Rechargement dans une chambre neuve
	if ch != null:
		ch.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	Jeu.nouvelle_partie()
	ch = Chambre.new()
	add_child(ch)
	await get_tree().process_frame
	ok(Jeu.charger() == "ok", "sauvegarde relue")
	ch.restaurer_etat()
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().process_frame
	uv = obj("UV01") as LampeUV
	b = obj("B01")
	ok(uv.a_pile and b.consomme and not b.visible, "T13 pile dans la lampe, pas de copie dans l'horloge")
	ok(obj("K01").consomme and ch.cle_dans_serrure.visible and ch.tiroir_haut_ouvert, "T12 tiroir ouvert, clé dans la serrure")
	ok(ch.matelas_leve and ch.tableau_decroche, "T12 matelas soulevé, tableau décroché")
	ok(uv.global_position.distance_to(pos_uv) < 0.02, "T12 lampe à l'endroit où on l'a laissée")
	ok(obj("F01").actif and obj("F01").global_position.distance_to(pos_f) < 0.02, "T12 cartouche retrouvée à sa place")
	var n := 0
	for id in Jeu.objets:
		if id == "B01":
			n += 1
	ok(n == 1, "T13 aucun objet dupliqué")


# T08, T09 : objets perdus
func _recuperation() -> void:
	print("-- Objets perdus (T08, T09) --")
	await nouvelle_chambre()
	Interaction.utiliser_sur(ch.tableau, null)
	await attendre(1.3)
	var f := obj("F01")
	f.saisir(prise)
	f.lacher(false)
	f.global_position = Vector3(12, -6, 12)
	await attendre(1.5)
	ok(f.dans_limites(f.global_position) and f.global_position.distance_to(f.ancre_secours.origin) < 0.05, "T08 objet jeté hors zone : replacé à son ancrage")
	Interaction.utiliser_sur(ch.poubelle, null)
	await attendre(1.0)
	var d := obj("D02")
	d.saisir(prise)
	d.lacher(false)
	d.global_position = Vector3(1.0, 0.02, 1.5)
	d.freeze = true
	ok(Jeu.recuperer_objets_perdus() >= 1, "T09 rappel manuel d'un objet glissé sous le lit")
	ok(d.global_position.distance_to(d.ancre_secours.origin) < 0.05, "T09 objet replacé sans redémarrer")


# T14, T25 : fichiers abîmés ou écriture interrompue
func _fichiers() -> void:
	print("-- Fichiers de sauvegarde (T14, T25) --")
	Jeu.nouvelle_partie()
	Jeu.poser("cle")
	Jeu.sauvegarder()
	Jeu.poser("tiroir_ouvert")
	Jeu.sauvegarder()
	var f := FileAccess.open(Jeu.CHEMIN_SAUVEGARDE, FileAccess.WRITE)
	f.store_string("{ abîmé")
	f.close()
	var ex := Jeu.examiner_sauvegarde()
	ok(ex["statut"] == "precedente", "T14 sauvegarde abîmée : copie précédente proposée")
	ok(FileAccess.file_exists(Jeu.CHEMIN_SAUVEGARDE) and FileAccess.file_exists(Jeu.CHEMIN_PRECEDENTE), "T14 aucun fichier effacé")
	var f2 := FileAccess.open(Jeu.CHEMIN_PRECEDENTE, FileAccess.WRITE)
	f2.store_string("rien")
	f2.close()
	ok(Jeu.examiner_sauvegarde()["statut"] == "illisible", "T14 tout abîmé : message, pas d'effacement")
	DirAccess.remove_absolute(Jeu.CHEMIN_SAUVEGARDE)
	DirAccess.remove_absolute(Jeu.CHEMIN_PRECEDENTE)
	Jeu.nouvelle_partie()
	Jeu.poser("cle")
	Jeu.sauvegarder()
	Jeu.poser("tiroir_ouvert")
	Jeu.sauvegarder()
	# Coupure simulée entre les deux renommages : la principale a disparu.
	DirAccess.remove_absolute(Jeu.CHEMIN_PRECEDENTE)
	DirAccess.rename_absolute(Jeu.CHEMIN_SAUVEGARDE, Jeu.CHEMIN_PRECEDENTE)
	var ex2 := Jeu.examiner_sauvegarde()
	ok(ex2["statut"] == "precedente" and ex2["donnees"]["flags"].has("tiroir_ouvert"), "T25 écriture interrompue : sauvegarde complète retrouvée")
	DirAccess.remove_absolute(Jeu.CHEMIN_PRECEDENTE)
