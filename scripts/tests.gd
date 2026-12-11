extends Node
## Tests automatiques de la chambre 17 (lancés avec --test, sans casque ni écran).
## Reprennent les tests de recette T01 à T14, T20 et T25 qui ne demandent pas de casque,
## puis les défauts relevés par l'audit (A01 à A12) qui se reproduisent sans casque.
## Les nouvelles fonctions sont appelées dynamiquement : ces tests tournent aussi sur
## une version plus ancienne du jeu (ils y échouent au lieu d'empêcher la compilation).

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
	await _audit()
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
	# Angles réellement appliqués aux aiguilles (sens horaire depuis midi) : 03:17.
	var m: Node3D = ch.horloge.find_child("AiguilleMinutes", true, false)
	var h: Node3D = ch.horloge.find_child("AiguilleHeures", true, false)
	if m == null or h == null:
		return false
	return abs(-m.rotation_degrees.z - 102.0) <= 0.5 and abs(-h.rotation_degrees.z - 98.5) <= 0.5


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


# --- Défauts relevés par l'audit (A01 à A12) ---------------------------------------

class FausseInterface:
	extends RefCounted
	var menu := false
	var lecture := false
	var ecran := false
	func menu_ouvert() -> bool:
		return menu
	func lecture_ouverte() -> bool:
		return lecture
	func ecran_bloquant() -> bool:
		return ecran


func _audit() -> void:
	print("-- Audit : défauts corrigés (A01 à A12) --")
	await _audit_sortie()
	_audit_digicode()
	await _audit_objets()
	_audit_interfaces()
	_audit_fichiers()
	await _audit_reprise()
	_audit_aides()
	await _audit_uv()
	await _audit_neon()
	await _meubles_3d()
	await _lumiere_et_sons()


# Lumière et sons (v9) : orage, couloir étouffé, pas variés, lampe de chevet
func _lumiere_et_sons() -> void:
	print("-- Lumière et sons --")
	var manquants := []
	for nom in ["amb_pluie", "amb_pluie_vitre", "sfx_tonnerre_1", "sfx_tonnerre_2", "sfx_pas_2", "sfx_pas_3", "sfx_pas_4", "sfx_radiateur", "sfx_porte", "sfx_couloir_pas", "sfx_couloir_porte"]:
		if Sons.flux(nom) == null:
			manquants.append(nom)
	ok(manquants.is_empty(), "S01 les nouveaux sons sont chargés %s" % [manquants])
	ok(Sons.variantes("sfx_pas").size() == 4 and Sons.variantes("sfx_porte").size() == 1, "S02 quatre bruits de pas différents, tirés au hasard")
	await nouvelle_chambre()
	ok(not ch.evenements_auto, "S03 pas d'orage ni de bruit au hasard pendant les tests et les captures")
	ok(Sons.couloir_etouffe(), "S04 porte fermée : le couloir s'entend étouffé")
	ch.ouvrir_porte(false)
	ok(not Sons.couloir_etouffe(), "S05 porte ouverte : le couloir s'entend clairement")
	await nouvelle_chambre()
	ok(Sons.couloir_etouffe(), "S06 nouvelle partie : le couloir est de nouveau étouffé")
	Jeu.reglages["sans_clignotement"] = false
	ch.eclair(true)
	await attendre(0.05)
	var pendant: float = ch.fenetre_lumiere.light_energy
	await attendre(1.6)
	ok(pendant > Chambre.ENERGIE_FENETRE + 2.0 and is_equal_approx(ch.fenetre_lumiere.light_energy, Chambre.ENERGIE_FENETRE), "S07 éclair : la fenêtre s'illumine puis revient (%.1f)" % pendant)
	Jeu.reglages["sans_clignotement"] = true
	ch.eclair(true)
	await attendre(0.05)
	ok(is_equal_approx(ch.fenetre_lumiere.light_energy, Chambre.ENERGIE_FENETRE), "S08 mode sans clignotement : pas de flash, seulement le tonnerre")
	Jeu.reglages["sans_clignotement"] = false
	ok(ch.chevet_lumiere.shadow_enabled == (not Jeu.mobile) and ch.chevet_ampoule.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "S09 lampe de chevet : l'abat-jour fait de l'ombre, pas l'ampoule")
	ok(ch.get_node_or_null("Poussiere") != null or Jeu.mobile, "S10 poussière dans la lumière (PC)")


# Meubles en 3D (modeles/meubles.glb) : tous présents, branchés sur les bonnes pièces mobiles
func _meubles_3d() -> void:
	print("-- Meubles en 3D --")
	var noms: Array = Fab.NOMS_MODELES
	var manquants := []
	var triangles := 0
	for nom in noms:
		var m: Mesh = Fab.modele(nom)
		if m == null or m.get_surface_count() == 0:
			manquants.append(nom)
			continue
		for s in m.get_surface_count():
			triangles += m.surface_get_array_index_len(s) / 3
	ok(noms.size() == 33 and manquants.is_empty(), "M01 les 33 modèles 3D sont chargés %s" % [manquants])
	ok(triangles > 10000 and triangles < 90000, "M02 poids raisonnable pour le Quest (%d triangles)" % triangles)
	await nouvelle_chambre()
	var mousse := ch.matelas.get_node_or_null("Mousse") as MeshInstance3D
	ok(mousse != null and mousse.mesh == Fab.modele("Matelas"), "M03 le matelas utilise le modèle 3D (il se soulève avec lui)")
	ok(ch.tiroir_haut.get_node_or_null("Tiroir") != null and ch.tiroir_bas.get_node_or_null("Tiroir") != null, "M04 les deux tiroirs utilisent le modèle 3D")
	ok(ch.armoire_portes[0].get_node_or_null("PorteArmoireNord") != null and ch.armoire_portes[1].get_node_or_null("PorteArmoireSud") != null, "M05 les portes de l'armoire utilisent le modèle 3D")
	var chaise: Node = Jeu.objets.get("P19")
	ok(chaise != null and (chaise.get_node("Surface") as MeshInstance3D).mesh == Fab.modele("Chaise"), "M06 la chaise utilise le modèle 3D")
	ok(ch.porte.get_node_or_null("Porte") != null and ch.horloge.get_node_or_null("Horloge") != null and ch.tableau.get_node_or_null("Tableau") != null, "M07 porte, horloge et tableau en 3D (le modèle bouge avec eux)")
	var aiguille := ch.horloge.find_child("AiguilleMinutes", true, false) as MeshInstance3D
	ok(aiguille != null and aiguille.mesh == Fab.modele("AiguilleMinutes") and _aiguilles_ok(), "M08 aiguilles en 3D, toujours figées sur 03:17")
	ok(ch.cache.get_node_or_null("Cache") != null and ch.logement.get_node_or_null("Logement") != null and ch.vis.all(func(v): return v.get_node_or_null("Vis") != null), "M09 cache, vis et logement du fusible en 3D")
	ok(ch.touches.size() == 12 and ch.touches.all(func(t): return t.get_node_or_null("Touche") != null), "M10 les 12 touches du digicode en 3D")
	ok(ch.chevet_ampoule.mesh == Fab.modele("Ampoule") and ch.chevet_ampoule.get_parent().get_node_or_null("AbatJour") != null, "M11 lampe de chevet : ampoule et abat-jour en 3D")


# A01 : pas de sortie ni de téléportation dans le couloir tant que la porte est fermée
func _audit_sortie() -> void:
	await nouvelle_chambre()
	_fins = 0
	var dans_couloir := Vector3(2.8, 0.0, 6.5)
	ok(ch.call("destination_permise", Vector3(2.0, 0.0, 2.0)) == true, "A01 téléportation permise dans la chambre")
	ok(ch.call("destination_permise", dans_couloir) == false, "A01 téléportation refusée dans le couloir, porte fermée")
	ok(ch.call("destination_permise", Vector3(2.8, 0.0, 4.75)) == false, "A01 téléportation refusée sur le seuil, porte fermée")
	Jeu.poser("porte_deverrouillee")
	ch.franchir_seuil()
	ok(_fins == 0 and not Jeu.a("chapitre_2"), "A01 porte déverrouillée mais fermée : pas de fin du chapitre")
	Interaction.utiliser_sur(ch.porte, null)
	await attendre(0.2)
	ok(ch.call("destination_permise", dans_couloir) == true, "A01 couloir accessible une fois la porte ouverte")
	ch.franchir_seuil()
	ch.franchir_seuil()
	ok(_fins == 1, "A01 seuil franchi : fin déclenchée une seule fois")


# A02 : doigt posé 2 s sur une touche = un seul chiffre ; retirer puis retoucher = un deuxième
func _audit_digicode() -> void:
	var script_appui = load("res://scripts/appui_doigt.gd")
	if script_appui == null:
		ok(false, "A02 doigt posé 2 s sur « 3 » : un seul « 3 »")
		ok(false, "A02 retirer puis retoucher : « 33 »")
		ok(false, "A02 glisser vers la touche voisine : elle s'active")
		return
	var appui = script_appui.new()
	var t3 := Node3D.new()
	var t6 := Node3D.new()
	add_child(t3)
	add_child(t6)
	t3.global_position = Vector3(3.0, 1.2, 4.5)
	t6.global_position = Vector3(3.0, 1.175, 4.5)
	var touches := [t3, t6]
	var face3: Vector3 = t3.global_transform * Vector3(0, 0, 0.006)
	var face6: Vector3 = t6.global_transform * Vector3(0, 0, 0.006)
	var saisie := ""
	for i in 144:
		var t = appui.mettre_a_jour(face3, touches)
		if t != null:
			saisie += "3" if t == t3 else "6"
	ok(saisie == "3", "A02 doigt posé 2 s sur « 3 » : un seul « 3 » (obtenu « %s »)" % saisie)
	appui.mettre_a_jour(face3 + Vector3(0, 0, 0.05), touches)
	if appui.mettre_a_jour(face3, touches) == t3:
		saisie += "3"
	ok(saisie == "33", "A02 retirer puis retoucher : « 33 »")
	var t = appui.mettre_a_jour(face6, touches)
	ok(t == t6, "A02 glisser vers la touche voisine : elle s'active")
	t3.queue_free()
	t6.queue_free()


# A03 : limites du couloir et rappel de chaque objet essentiel
func _audit_objets() -> void:
	await nouvelle_chambre()
	Interaction.utiliser_sur(ch.matelas, null)
	await attendre(1.0)
	var k := obj("K01")
	ok(not k.dans_limites(Vector3(2.8, 5.0, 6.0)), "A03 objet au-dessus du plafond du couloir : hors limites")
	k.saisir(prise)
	k.lacher(false)
	k.global_position = Vector3(0.9, 2.05, 4.3)
	k.freeze = true
	await get_tree().physics_frame
	ok(not k.est_perdu(true), "A03 clé coincée en hauteur sur l'armoire : pas détectée comme perdue")
	var rappelables = Jeu.call("objets_rappelables")
	ok(rappelables is Array and rappelables.has("K01"), "A03 la clé peut être rappelée depuis le menu")
	Jeu.call("rappeler", "K01")
	await get_tree().physics_frame
	ok(k.global_position.distance_to(k.ancre_secours.origin) < 0.05, "A03 rappel : clé replacée à son point de récupération")
	var r2 = Jeu.call("objets_rappelables")
	ok(r2 is Array and not r2.has("UV01") and not r2.has("B01"), "A03 objets pas encore trouvés : pas de rappel")
	k.saisir(prise)
	var r3 = Jeu.call("objets_rappelables")
	ok(r3 is Array and not r3.has("K01"), "A03 objet tenu : pas de rappel")
	k.lacher(false)


# A04 : aucun geste sur le monde pendant un menu, une lecture ou un écran
func _audit_interfaces() -> void:
	var script_main = load("res://scripts/main_vr.gd")
	var i := FausseInterface.new()
	var libre = script_main.call("monde_libre", i)
	ok(libre == true, "A04 aucun panneau ouvert : gestes permis")
	i.lecture = true
	ok(script_main.call("monde_libre", i) == false, "A04 lecture ouverte : saisie et appui bloqués")
	i.lecture = false
	i.ecran = true
	ok(script_main.call("monde_libre", i) == false, "A04 écran de fin ouvert : saisie et appui bloqués")
	i.ecran = false
	i.menu = true
	ok(script_main.call("monde_libre", i) == false, "A04 carnet ouvert : saisie et appui bloqués")


func _ecrire(chemin: String, texte: String) -> void:
	var f := FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(texte)
	f.close()


func _effacer_sauvegardes() -> void:
	for c in [Jeu.CHEMIN_SAUVEGARDE, Jeu.CHEMIN_PRECEDENTE, Jeu.CHEMIN_TEMP]:
		var abs_ := ProjectSettings.globalize_path(c)
		if DirAccess.dir_exists_absolute(abs_):
			DirAccess.remove_absolute(abs_.path_join("bloque.txt"))
		DirAccess.remove_absolute(abs_)


# A05 : sauvegarde valide en apparence mais mal typée, fichiers abîmés, écriture interrompue
func _audit_fichiers() -> void:
	ok(Jeu.CHEMIN_SAUVEGARDE.contains("test_"), "A05 les tests écrivent dans une sauvegarde à part")
	var essai_captures = Jeu.call("mode_essai", PackedStringArray(["--captures=caps"])) if Jeu.has_method("mode_essai") else false
	var essai_jeu = Jeu.call("mode_essai", PackedStringArray(["--ecran"])) if Jeu.has_method("mode_essai") else true
	ok(essai_captures == true and essai_jeu == false, "A05 les captures n'écrasent pas la partie du joueur")
	var ivr: GDScript = load("res://scripts/interface_vr.gd")
	var proche = ivr.call("distance_menu", 0.6) if ivr.has_method("distance_menu") else 0.0
	var loin = ivr.call("distance_menu", 1.2) if ivr.has_method("distance_menu") else 0.0
	ok(is_equal_approx(proche, 0.75) and loin > 1.2 and atan(0.6 / loin) < deg_to_rad(26.0), "A04 menu VR haut : il recule pour rester dans le champ de vision")
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.poser("cle")
	Jeu.sauvegarder()
	var bonne := '{"schema_version": 1, "flags": {"cle": true}, "essential_object_locations": {}, "notes": [], "optional_evidence": [], "aides": {}}'
	_ecrire(Jeu.CHEMIN_PRECEDENTE, bonne)
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, '{"schema_version": 1, "flags": {"cle": true}, "essential_object_locations": [1, 2]}')
	ok(Jeu.examiner_sauvegarde()["statut"] == "precedente", "A05 objets en tableau au lieu d'un dictionnaire : refusé, copie précédente proposée")
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, '{"schema_version": 1, "flags": {}, "essential_object_locations": {"K01": {"pos": [1, 1, 1], "rot": [0, 0, 0, 0], "deplace": true}}}')
	ok(Jeu.examiner_sauvegarde()["statut"] == "precedente", "A05 rotation impossible (quaternion nul) : refusée")
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, '{"schema_version": 1, "flags": {"cle": "oui"}}')
	ok(Jeu.examiner_sauvegarde()["statut"] == "precedente", "A05 drapeau qui n'est pas vrai/faux : refusé")
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, '{"schema_version": 99, "flags": {}}')
	ok(Jeu.examiner_sauvegarde()["statut"] == "precedente", "A05 sauvegarde d'une version future : refusée")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Jeu.CHEMIN_SAUVEGARDE))
	_ecrire(Jeu.CHEMIN_PRECEDENTE, "{ abîmé")
	ok(not Jeu.sauvegarde_existe(), "A05 seule une copie abîmée : aucune sauvegarde disponible")
	# Écriture interrompue : la copie précédente ne peut pas être remplacée.
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.poser("cle")
	ok(Jeu.sauvegarder(), "A05 première sauvegarde écrite")
	var prec := ProjectSettings.globalize_path(Jeu.CHEMIN_PRECEDENTE)
	DirAccess.make_dir_recursive_absolute(prec)
	_ecrire(prec.path_join("bloque.txt"), "x")
	Jeu.poser("tiroir_ouvert")
	var reussie := Jeu.sauvegarder()
	var ex := Jeu.examiner_sauvegarde()
	ok(not reussie and str(Jeu.get("derniere_erreur_sauvegarde")) not in ["", "<null>"], "A05 échec d'écriture signalé")
	ok(ex["statut"] == "ok" and ex["donnees"]["flags"].has("cle"), "A05 la dernière bonne sauvegarde reste en place")
	_effacer_sauvegardes()
	Jeu.set("derniere_erreur_sauvegarde", "")
	_ecrire(Jeu.CHEMIN_TEMP, "reste d'une coupure")
	Jeu.nouvelle_partie()
	Jeu.poser("cle")
	ok(Jeu.sauvegarder() and Jeu.examiner_sauvegarde()["statut"] == "ok", "A05 fichier temporaire abandonné : nouvelle sauvegarde correcte")
	_effacer_sauvegardes()


# A06 : reprise des états intermédiaires (une vis, horloge décrochée, armoire, tiroir, lampe)
func _audit_reprise() -> void:
	_effacer_sauvegardes()
	await nouvelle_chambre()
	Interaction.utiliser_sur(ch.tableau, null)
	await attendre(1.3)
	Interaction.utiliser_sur(ch.pochette, null)
	await attendre(0.6)
	var t := obj("T01")
	t.saisir(prise)
	Interaction.utiliser_sur(ch.vis[0], t)
	await attendre(1.0)
	Interaction.utiliser_sur(ch.horloge, null)
	await attendre(1.6)
	Interaction.utiliser_sur(ch.armoire_portes[1], null)
	Interaction.utiliser_sur(ch.tiroir_bas, null)
	await attendre(0.8)
	var lampe_chevet_avant: bool = ch.chevet_allumee
	if ch.has_method("regler_chevet"):
		ch.call("regler_chevet", false)
	ok(Jeu.sauvegarder(), "A06 sauvegarde au milieu des étapes")
	var pos_horloge: Vector3 = ch.horloge.position
	await nouvelle_chambre()
	ok(Jeu.charger() == "ok", "A06 sauvegarde relue")
	ch.restaurer_etat()
	await get_tree().physics_frame
	ok(ch.vis_retirees[0] and not ch.vis_retirees[1], "A06 une seule vis retirée : état retrouvé")
	ok(ch.horloge_decrochee and ch.horloge.position.distance_to(pos_horloge) < 0.01, "A06 horloge décrochée : retrouvée décrochée")
	ok(obj("B01").actif and not obj("B01").consomme, "A06 pile visible au dos de l'horloge")
	ok(ch.armoire_ouverte[1] and ch.tiroir_bas_ouvert, "A06 porte d'armoire et tiroir du bas restés ouverts")
	ok(not ch.chevet_allumee and lampe_chevet_avant, "A06 lampe de chevet éteinte : retrouvée éteinte")
	ok(_aiguilles_ok(), "A07 aiguilles toujours à 03:17 après décrochage et reprise")
	Interaction.utiliser_sur(ch.horloge, null)
	await attendre(1.4)
	ok(not ch.horloge_decrochee and _aiguilles_ok(), "A07 horloge raccrochée : 03:17")
	_effacer_sauvegardes()


# A10 : la 3e aide reste dans l'historique ; l'aide suit la voie directe
func _audit_aides() -> void:
	Jeu.nouvelle_partie()
	var t1 := Jeu.demander_aide()
	var t2 := Jeu.demander_aide()
	var t3 := Jeu.demander_aide()
	ok(Jeu.aides_vues().size() == 3, "A10 les trois aides vues restent dans l'historique")
	ok(Jeu.demander_aide() == t3 and t1 != t2 and t2 != t3, "A10 après la 3e aide, la dernière est redonnée")
	Jeu.nouvelle_partie()
	Jeu.poser("tableau_retire")
	ok(Jeu.etape_courante() == "E05", "A10 voie directe commencée (tableau décroché) : l'aide parle de la cartouche, pas de la clé")


# A11 : même cône que le faisceau, rien à travers un obstacle
func _audit_uv() -> void:
	await nouvelle_chambre()
	var uv := obj("UV01") as LampeUV
	uv.saisir(prise)
	uv.a_pile = true
	uv.utiliser()
	var pos := Vector3(4.95, 1.38, 2.775)
	var a := deg_to_rad(28.0)
	prise.global_transform = Transform3D(Basis.looking_at(Vector3(cos(a), 0, sin(a))), pos)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await attendre(1.6)
	ok(not Jeu.a("miroir_lu"), "A11 lampe à 28° du miroir (hors du faisceau) : pas de message")
	var mur := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.04, 0.4, 0.4)
	cs.shape = bs
	mur.add_child(cs)
	add_child(mur)
	mur.global_position = Vector3(5.3, 1.38, 2.775)
	prise.global_transform = Transform3D(Basis.looking_at(Vector3(1, 0, 0)), pos)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await attendre(1.6)
	ok(not Jeu.a("miroir_lu"), "A11 objet entre la lampe et le miroir : pas de message")
	mur.queue_free()
	await get_tree().physics_frame
	await attendre(1.8)
	ok(Jeu.a("miroir_lu"), "A11 lampe bien visée sans obstacle : message révélé")
	uv.lacher(false)


# A12 : jamais de variation rapide de lumière ; le mode sans clignotement agit tout de suite
func _audit_neon() -> void:
	await nouvelle_chambre()
	Jeu.reglages["sans_clignotement"] = false
	var e0: float = ch.neon_spot.light_energy
	ch._prochain_gresillement = 0.0
	ch._gresillement_neon(0.01)
	var max_ecart := 0.0
	var avant := e0
	for i in 32:
		await attendre(0.05)
		var e: float = ch.neon_spot.light_energy
		max_ecart = max(max_ecart, abs(e - avant))
		avant = e
	ok(max_ecart < 0.1 * e0, "A12 grésillement du néon : variation lente (max %.0f %% en 0,05 s)" % (100.0 * max_ecart / e0))
	ch._prochain_gresillement = 0.0
	ch._gresillement_neon(0.01)
	await attendre(0.3)
	Jeu.regler("sans_clignotement", true)
	await get_tree().process_frame
	ok(is_equal_approx(ch.neon_spot.light_energy, e0), "A12 mode sans clignotement : lumière normale tout de suite")
	await attendre(1.0)
	ok(is_equal_approx(ch.neon_spot.light_energy, e0), "A12 et elle ne bouge plus ensuite")
	Jeu.regler("sans_clignotement", false)
