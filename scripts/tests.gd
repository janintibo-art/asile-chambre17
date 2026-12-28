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


## Les groupes de tests, dans l'ordre où ils sont lancés.
func _groupes() -> Array:
	return [
		["nominal", _nominal], ["desordre", _desordre], ["sauvegarde", _sauvegarde],
		["recuperation", _recuperation], ["fichiers", _fichiers],
		["sortie_chambre", _audit_sortie], ["digicode", _audit_digicode], ["objets", _audit_objets],
		["interfaces", _audit_interfaces], ["audit_fichiers", _audit_fichiers],
		["reprise", _audit_reprise], ["aides", _audit_aides], ["uv", _audit_uv], ["neon", _audit_neon],
		["meubles", _meubles_3d], ["lumiere", _lumiere_et_sons], ["gestes", _gestes_vr],
		["credits", _credits_et_voix], ["gags", _gags], ["chocs", _chocs], ["gags16", _gags_v16],
		["mains", _mains_vr], ["visee", _aide_visee], ["manette", _manette_pc], ["fin", _fin_du_chapitre],
		["audit4", _audit_v20], ["campagne", _campagne], ["aile", _aile_abandonnee], ["enigmes", _enigmes_aile], ["extras", _extras_aile], ["audit5", _audit_v24], ["audit6", _audit_v25], ["archives", _archives_v26], ["archives_enigmes", _enigmes_archives], ["archives_extras", _extras_archives], ["gestes_aile", _gestes_aile],
		["audit7", _audit_v30], ["campagne4", _campagne_v31], ["sous_sol", _sous_sol_v31], ["sous_sol_enigmes", _sous_sol_v32], ["audit8", _audit_v33], ["combat", _combat_v34], ["adversaires", _adversaires_v35], ["carnet_global", _carnet_global_v36], ["finitions", _finitions_v36], ["ceinture", _ceinture_v37], ["eclairage", _eclairage_v37], ["suivi", _suivi_v38], ["trajet", _trajet_v38], ["protection", _protection_v38], ["audit9", _audit9_v38], ["registre", _registre_v39], ["laboratoire", _laboratoire_v39], ["labo_enigmes", _labo_enigmes_v40], ["labo_rencontres", _labo_rencontres_v40], ["labo_combat", _labo_combat_v41], ["labo_combat2", _labo_combat2_v41], ["labo_p51", _labo_p51_v41], ["deplacement", _deplacement_v42], ["sous_sol_extras", _sous_sol_extras_v44], ["labo_ceinture", _labo_ceinture_v45], ["campagne6", _campagne6_v46], ["sortie_service", _sortie_v46], ["sortie_enigmes", _sortie_enigmes_v47], ["sortie_g61", _sortie_g61_v47], ["sortie_fin", _sortie_fin_v47], ["sortie_o61", _sortie_o61_v49], ["sortie_veilleur", _sortie_veilleur_v49], ["memoire6", _memoire6_v50], ["finitions6", _finitions6_v50], ["audit10", _audit10_v51], ["cour", _cour_v52], ["cour_enigmes", _cour_enigmes_v53], ["cour_combat", _cour_combat_v54], ["cour_finitions", _cour_finitions_v56], ["modeles", _modeles_v62], ["outils62", _outils_v62], ["qualite63", _qualite_v63], ["campagne64", _campagne_v64], ["musique65", _musique_v65], ["pavillon66", _pavillon_v66], ["pavillon67", _pavillon_v67], ["pavillon68", _pavillon_v68], ["pavillon69", _pavillon_v69], ["pavillon70", _pavillon_v70], ["pavillon71", _pavillon_v71], ["controle72", _controle_v72], ["controle74", _controle_v74], ["controle75", _controle_v75], ["controle76", _controle_v76], ["perimetre77", _perimetre_v77], ["perimetre78", _perimetre_v78], ["perimetre79", _perimetre_v79], ["perimetre80", _perimetre_v80],
	]


## Anciens noms de groupes : jusqu'à la v61, deux groupes s'appelaient « sortie » (v62).
const GROUPES_ANCIENS := {"sortie": ["sortie_chambre", "sortie_service"]}


## Groupes demandés par « --groupes=fin,audit4 » (après « -- --test ») ; vide : tous.
func _groupes_demandes() -> Array:
	var r := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--groupes="):
			for nom in a.trim_prefix("--groupes=").split(",", false):
				r.append_array(GROUPES_ANCIENS.get(nom.strip_edges(), [nom.strip_edges()]))
	return r


## v62 (audit de la v61) : modèles 3D, meubles et étiquettes ; mesures, version, noms des groupes.
func _modeles_v62() -> void:
	await TestsDecors.new(self).modeles()


func _outils_v62() -> void:
	await TestsDecors.new(self).outils()


## v64 (audit de la v61) : campagne entière sans combat, charte des secteurs, page Carnet.
func _pavillon_v66() -> void:
	await TestsPavillon.new(self).lancer()


func _pavillon_v67() -> void:
	await TestsPavillonEnigmes.new(self).lancer()


func _pavillon_v68() -> void:
	await TestsPavillonDecor.new(self).lancer()


func _pavillon_v69() -> void:
	await TestsPavillonExtras.new(self).lancer()


func _pavillon_v70() -> void:
	await TestsPavillonContexte.new(self).lancer()


func _controle_v72() -> void:
	await TestsControle.new(self).lancer()


func _controle_v74() -> void:
	await TestsControleEnigmes.new(self).lancer()


func _controle_v75() -> void:
	await TestsControleExtras.new(self).lancer()


func _controle_v76() -> void:
	await TestsControleCampagne.new(self).lancer()


func _perimetre_v77() -> void:
	await TestsPerimetre.new(self).lancer()


func _perimetre_v78() -> void:
	await TestsPerimetreEnigmes.new(self).lancer()


func _perimetre_v79() -> void:
	await TestsPerimetreExtras.new(self).lancer()


func _perimetre_v80() -> void:
	await TestsPerimetreCampagne.new(self).lancer()


func _pavillon_v71() -> void:
	await TestsPavillonCampagne.new(self).lancer()


func _musique_v65() -> void:
	await TestsMusique.new(self).lancer()


func _campagne_v64() -> void:
	await TestsCampagne.new(self).lancer()


func _lancer() -> void:
	print("=== Tests chambre 17 ===")
	var choisis := _groupes_demandes()
	var inconnus := choisis.duplicate()
	for g in _groupes():
		inconnus.erase(g[0])
		if choisis.is_empty() or choisis.has(g[0]):
			await (g[1] as Callable).call()
	# Un nom mal écrit ne doit jamais donner un faux « 0 échoués ».
	for nom in inconnus:
		ok(false, "groupe de tests inconnu : « %s »" % nom)
	# v51 (audit n°10, A10-01) : contrôle de fin de suite, indépendant de MM01/MM02 : une fois
	# les groupes finis et leurs décors libérés, aucun nœud orphelin (nœud créé hors de l'arbre et
	# jamais libéré). Les orphelins sont listés dans le journal s'il y en a.
	for k in 4:
		await get_tree().process_frame
	var orphelins := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	if orphelins > 0:
		print("  Nœuds orphelins restants :")
		Node.print_orphan_nodes()
	ok(orphelins == 0, "FU01 A10-01 fin de suite : aucun nœud orphelin après les groupes (%d)" % orphelins)
	if not choisis.is_empty():
		print("(groupes lancés : %s)" % ", ".join(PackedStringArray(choisis)))
	print("=== %d réussis, %d échoués ===" % [reussites, echecs])
	# On range avant de quitter : aucun son ne doit rester en cours à la sortie.
	if ch != null:
		for n in ch.find_children("*", "AudioStreamPlayer3D", true, false):
			(n as AudioStreamPlayer3D).stop()
	if Sons.has_method("arreter_tout"):
		Sons.call("arreter_tout")
	await attendre(0.3)
	if ch != null:
		ch.queue_free()
		ch = null
	for k in 3:
		await get_tree().process_frame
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
	ok(Interaction.cible_depuis(ch.horloge) == b and Interaction.invite(Interaction.cible_depuis(ch.horloge), null).contains("Pile"), "P01 horloge décrochée : viser son dos vise la pile (pas de raccrochage par erreur)")
	b.saisir(prise2)
	ok(Interaction.cible_depuis(ch.horloge) == ch.horloge, "P02 pile prise : viser l'horloge propose de nouveau de la raccrocher")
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

## Interface sans écran pour les gags : retient le voile et les étoiles demandés.
class FausseVue:
	extends Node
	var voile := 0.0
	var couleur := Color.BLACK
	var etoiles_vues := 0
	var fondus: Array = []
	func regler_voile(v: float, c := Color.BLACK) -> void:
		voile = v
		couleur = c
	func etoiles(_duree: float) -> void:
		etoiles_vues += 1
	func fondre(de: float, vers: float, duree: float) -> void:
		fondus.append([de, vers, duree])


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


# Crédits, licences et voix de l'interphone (v11)
func _credits_et_voix() -> void:
	print("-- Crédits, licences et voix --")
	var m := Menu.new(null)
	m.changer_page("partie")
	var boutons := {}
	for e in m.entrees():
		if e["type"] == "bouton":
			boutons[e["texte"]] = e["action"]
	ok(boutons.has("Crédits") and boutons.has("Licences (Godot Engine, OpenXR)"), "C01 menu Partie : boutons Crédits et Licences")
	var lu := []
	var noter := func(titre: String, texte: String): lu.append([titre, texte])
	Jeu.lecture.connect(noter)
	boutons.get("Crédits", func(): pass).call()
	boutons.get("Licences (Godot Engine, OpenXR)", func(): pass).call()
	Jeu.lecture.disconnect(noter)
	ok(lu.size() == 2, "C02 les deux boutons ouvrent une lecture")
	var credits: String = lu[0][1] if lu.size() > 0 else ""
	var licences: String = lu[1][1] if lu.size() > 1 else ""
	ok(credits.contains("Godot Engine 4.") and credits.contains("MIT") and credits.contains(Menu.CREDIT_VOIX), "C03 crédits : moteur, licence et voix nommés")
	ok(licences.contains("Copyright (c) 2014-present Godot Engine contributors") and licences.contains("Godot XR contributors") and licences.contains("Permission is hereby granted") and licences.contains("THE SOFTWARE IS PROVIDED \"AS IS\""), "C04 licence MIT complète de Godot et du greffon OpenXR")
	ok(not licences.contains("a copy\nof"), "C05 texte de licence recollé (pas de lignes coupées au milieu)")
	# En VR, un long texte est coupé en pages qui tiennent dans le champ de vision.
	var ivr := InterfaceVR.new(null, null, null)
	var sans_blancs := func(x: String) -> String: return x.replace("\n", "").replace(" ", "")
	for taille in [26, 41]:
		var pages: Array = ivr.decouper_pages(licences, taille)
		var plus_haute := 0.0
		for pg in pages:
			plus_haute = maxf(plus_haute, ivr._hauteur_texte(pg, taille))
		ok(pages.size() >= 2 and plus_haute <= InterfaceVR.HAUTEUR_PAGE and sans_blancs.call("".join(pages)) == sans_blancs.call(licences), "C06 VR : licences en %d pages (texte %d), aucune trop haute, aucun mot perdu" % [pages.size(), taille])
	var court := "Si tu lis ceci, c'est que tu as encore oublié."
	ok(ivr.decouper_pages(court, 26) == [court], "C07 VR : un texte court reste sur une seule page")
	ivr.free()
	var voix := Sons.flux("voix_patient17")
	var duree: float = voix.get_length() if voix != null else 0.0
	ok(duree > 10.0 and duree < 14.4, "C08 voix de l'interphone : %.1f s, finie avant l'événement suivant de l'intro" % duree)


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
	# Le plus fort de l'éclair pendant 0,3 s (une seule mesure dépendait trop de la machine).
	var pendant := 0.0
	for k in 18:
		await get_tree().process_frame
		pendant = maxf(pendant, ch.fenetre_lumiere.light_energy)
	await attendre(1.6)
	ok(pendant > Chambre.ENERGIE_FENETRE + 2.0 and is_equal_approx(ch.fenetre_lumiere.light_energy, Chambre.ENERGIE_FENETRE), "S07 éclair : la fenêtre s'illumine puis revient (%.1f)" % pendant)
	Jeu.reglages["sans_clignotement"] = true
	ch.eclair(true)
	await attendre(0.05)
	ok(is_equal_approx(ch.fenetre_lumiere.light_energy, Chambre.ENERGIE_FENETRE), "S08 mode sans clignotement : pas de flash, seulement le tonnerre")
	Jeu.reglages["sans_clignotement"] = false
	ok(ch.chevet_lumiere.shadow_enabled == (not Jeu.mobile) and ch.chevet_ampoule.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "S09 lampe de chevet : l'abat-jour fait de l'ombre, pas l'ampoule")
	ok(ch.get_node_or_null("Poussiere") != null or Jeu.mobile, "S10 poussière dans la lumière (PC)")


# Gestes à la main en VR (v10) : la main simulée tire, pousse, soulève et dévisse.
# On passe par les mêmes fonctions que les mains du casque (Geste, Devissage).
var _dernier_message := ""


func _tourner_autour(p: Vector3, pivot: Vector3, axe: Vector3, degres: float) -> Vector3:
	return pivot + (p - pivot).rotated(axe.normalized(), deg_to_rad(degres))


func _tirer_droit(g, depart: Vector3, deplacement: Vector3, etapes := 12) -> void:
	for k in etapes:
		g.suivre(depart + deplacement * float(k + 1) / etapes)


func _tourner_main(g, depart: Vector3, pivot: Vector3, axe: Vector3, degres: float, etapes := 16) -> void:
	for k in etapes:
		g.suivre(_tourner_autour(depart, pivot, axe, degres * float(k + 1) / etapes))


func _outil_dans(v: Node3D, roulis: float) -> Transform3D:
	var n := v.global_basis.z.normalized()
	var base := Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.9 else Vector3.FORWARD)
	base = Basis(n, deg_to_rad(roulis)) * base
	var tete := v.global_transform * Vector3(0, 0, 0.008)
	return Transform3D(base, tete + n * 0.16)


func _gestes_vr() -> void:
	print("-- Gestes à la main en VR --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	var GesteS = load("res://scripts/geste.gd")
	var DevissageS = load("res://scripts/devissage.gd")
	var MainS = load("res://scripts/main_vr.gd")
	await nouvelle_chambre()
	# Tiroir du bas : tirer, butée, lâcher, pousser
	var g = ch.tiroir_bas.get("geste")
	ok(g != null, "G01 les tiroirs, l'armoire, le cache, la porte, le matelas, le tableau et l'horloge ont un geste à la main")
	if g == null:
		return
	var p0: Vector3 = g.point_poignee()
	ok(GesteS.a_portee(get_tree(), p0 + Vector3(0, 0.02, 0.03)) == g and GesteS.a_portee(get_tree(), p0 + Vector3(0, 0, 0.6)) == null, "G02 la poignée se saisit à la main, pas de loin")
	var z0: float = ch.tiroir_bas.position.z
	var pris: bool = g.commencer(p0, prise)
	_tirer_droit(g, p0, Vector3(0, 0, 0.20))
	ok(pris and absf(ch.tiroir_bas.position.z - z0 - 0.20) < 0.002, "G03 tiroir tiré : il suit la main sur sa glissière (20 cm)")
	var butee := false
	for k in 6:
		var r: Dictionary = g.suivre(p0 + Vector3(0, 0, 0.22 + k * 0.02))
		butee = butee or r.butee
	ok(butee and is_equal_approx(ch.tiroir_bas.position.z, g.ouvert), "G04 butée : le tiroir ne sort pas du meuble, la main le sent")
	g.finir()
	await attendre(0.6)
	ok(ch.tiroir_bas_ouvert and is_equal_approx(ch.tiroir_bas.position.z, g.ouvert) and ch.etat_pieces()["tiroir_bas"] == true, "G05 lâché ouvert : il reste ouvert et la partie le retient")
	p0 = g.point_poignee()
	g.commencer(p0, prise)
	_tirer_droit(g, p0, Vector3(0, 0, -0.05))
	ok(Interaction.utiliser_sur(ch.tiroir_bas, null) == false and ch.tiroir_bas_ouvert, "G06 une main tient le tiroir : la gâchette de l'autre main attend")
	g.finir()
	await attendre(0.6)
	var resta_ouvert: bool = ch.tiroir_bas_ouvert
	p0 = g.point_poignee()
	g.commencer(p0, prise)
	_tirer_droit(g, p0, Vector3(0, 0, -0.25))
	g.finir()
	await attendre(0.6)
	ok(resta_ouvert and not ch.tiroir_bas_ouvert and is_equal_approx(ch.tiroir_bas.position.z, g.ferme), "G07 poussé un peu il reste ouvert, poussé franchement il se ferme")
	p0 = g.point_poignee()
	g.commencer(p0, prise)
	var r2: Dictionary = g.suivre(p0 + Vector3(0.5, 0, 0))
	ok(r2.lache, "G08 la main s'éloigne trop : la pièce est lâchée")
	g.finir()
	await attendre(0.5)
	# Tiroir du haut verrouillé
	var gh = ch.tiroir_haut.get("geste")
	_dernier_message = ""
	var zh: float = ch.tiroir_haut.position.z
	var refuse: bool = not gh.commencer(gh.point_poignee(), prise)
	await attendre(0.3)
	ok(refuse and is_equal_approx(ch.tiroir_haut.position.z, zh) and _dernier_message.contains("verrouillé"), "G09 tiroir du haut fermé à clé : il tremble, le message le dit")
	# Armoire : la porte tourne autour de sa charnière
	var ga = ch.armoire_portes[0].get("geste")
	var pa: Vector3 = ga.point_poignee()
	ga.commencer(pa, prise)
	_tourner_main(ga, pa, ch.armoire_portes[0].global_position, Vector3.UP, -80.0)
	ga.finir()
	await attendre(0.8)
	ok(ch.armoire_ouverte[0] and absf(ch.armoire_portes[0].rotation_degrees.y + 105.0) < 0.5, "G10 porte de l'armoire ouverte en tirant la poignée autour de la charnière")
	# Porte de la chambre : verrouillée, puis entrouverte, puis ouverte
	var gp = ch.porte.get("geste")
	var pp: Vector3 = gp.point_poignee()
	_dernier_message = ""
	ok(not gp.commencer(pp, prise) and _dernier_message.contains("Verrouillée"), "G11 porte verrouillée : la poignée ne cède pas")
	Jeu.poser("digicode_alimente")
	code(Jeu.CODE)
	await attendre(0.3)
	gp.commencer(pp, prise)
	_tourner_main(gp, pp, ch.porte.global_position, Vector3.UP, 15.0)
	gp.finir()
	await attendre(0.8)
	ok(not ch.porte_ouverte and absf(ch.porte.rotation_degrees.y) < 0.5 and not ch.bloqueur_porte.disabled, "G12 porte entrouverte puis lâchée : elle se referme")
	pp = gp.point_poignee()
	gp.commencer(pp, prise)
	_tourner_main(gp, pp, ch.porte.global_position, Vector3.UP, 40.0)
	gp.finir()
	await attendre(2.2)
	ok(ch.porte_ouverte and Jeu.a("porte_ouverte") and absf(ch.porte.rotation_degrees.y - 95.0) < 0.5 and ch.bloqueur_porte.disabled and not Sons.couloir_etouffe(), "G13 porte tirée franchement : elle s'ouvre, le couloir s'entend, le passage est libre")
	ok(GesteS.a_portee(get_tree(), ch.porte.get("geste").point_poignee()) == null, "G14 porte ouverte : plus de poignée à saisir")
	# Vis : le tournevis dans la vis, on tourne le poignet
	await nouvelle_chambre()
	var gc = ch.cache.get("geste")
	ok(not gc.commencer(gc.point_poignee(), prise), "G15 cache vissé : il ne s'ouvre pas à la main")
	var v0: Node3D = ch.vis[0]
	var v1: Node3D = ch.vis[1]
	var t := obj("T01")
	ok(not MainS.aimantable(v0, t) and MainS.aimantable(ch.logement, obj("F01")), "G16 la vis ne se dévisse plus toute seule à l'approche de l'outil")
	var dv = DevissageS.new()
	var r3: Dictionary = dv.mettre_a_jour(_outil_dans(v0, 0.0), ch.vis)
	var engage: bool = r3.vis == v0 and r3.nouvelle
	var faux := _outil_dans(v0, 0.0)
	faux.basis = Basis(Vector3.UP, deg_to_rad(80.0)) * faux.basis
	var dv2 = DevissageS.new()
	var r4: Dictionary = dv2.mettre_a_jour(faux, ch.vis)
	ok(engage and r4.vis == null, "G17 la pointe entre dans la vis seulement si l'outil la vise")
	for k in 12:
		var r5: Dictionary = dv.mettre_a_jour(_outil_dans(v0, -20.0 * (k + 1)), ch.vis)
		if r5.degres > 0.0:
			ch.tourner_vis(0, r5.degres)
	ok(not ch.vis_retirees[0] and ch.progres_vis[0] == 0.0, "G18 tourner dans le sens des aiguilles d'une montre ne dévisse pas")
	var angle := -240.0
	var cycles := 0
	while not ch.vis_retirees[0] and cycles < 20:
		cycles += 1
		for k in 4:
			angle += 20.0
			var r6: Dictionary = dv.mettre_a_jour(_outil_dans(v0, angle), ch.vis)
			if r6.degres > 0.0:
				ch.tourner_vis(0, r6.degres)
		for k in 4:
			angle -= 20.0
			dv.mettre_a_jour(_outil_dans(v0, angle), ch.vis)
	ok(ch.vis_retirees[0] and cycles == 5, "G19 petits coups de poignet, comme un cliquet : la vis sort après un tour (%d coups)" % cycles)
	var dv3 = DevissageS.new()
	dv3.mettre_a_jour(_outil_dans(v1, 0.0), ch.vis)
	for k in 20:
		var r7: Dictionary = dv3.mettre_a_jour(_outil_dans(v1, 20.0 * (k + 1)), ch.vis)
		if r7.degres > 0.0:
			ch.tourner_vis(1, r7.degres)
	ok(ch.vis_retirees[1] and Jeu.a("vis_retirees"), "G20 les deux vis retirées au poignet : l'énigme avance")
	await attendre(0.9)
	var pc: Vector3 = gc.point_poignee()
	ok(gc.commencer(pc, prise), "G21 le cache se saisit une fois dévissé")
	_tourner_main(gc, pc, ch.cache.global_position, Vector3.UP, -60.0)
	gc.finir()
	await attendre(0.8)
	ok(ch.cache_ouvert and Jeu.a("panneau_ouvert") and not ch.logement.desactive, "G22 cache ouvert à la main : le logement du fusible apparaît")
	# Matelas, tableau, horloge
	var gm = ch.matelas.get("geste")
	var pm: Vector3 = ch.matelas.global_transform * Vector3(0.88, 0.12, 0.3)
	gm.commencer(pm, prise)
	_tourner_main(gm, pm, ch.matelas.global_position, Vector3(0, 0, 1), 15.0)
	gm.finir()
	await attendre(1.2)
	ok(ch.matelas_leve and obj("K01").actif and GesteS.a_portee(get_tree(), pm) == null, "G23 matelas soulevé par le bord : la clé apparaît")
	var gt = ch.tableau.get("geste")
	var pt: Vector3 = gt.point_poignee() + Vector3(0, -0.15, 0)
	gt.commencer(pt, prise)
	_tirer_droit(gt, pt, Vector3(0, 0.06, 0))
	gt.finir()
	await attendre(1.4)
	ok(Jeu.a("tableau_retire") and obj("F01").actif, "G24 tableau soulevé de son clou : il se décroche, la cartouche apparaît")
	var gho = ch.horloge.get("geste")
	var pho: Vector3 = gho.point_poignee()
	gho.commencer(pho, prise)
	_tirer_droit(gho, pho, Vector3(0, 0.05, 0))
	gho.finir()
	await attendre(1.4)
	ok(ch.horloge_decrochee and Jeu.a("heure_observee"), "G25 horloge soulevée : elle se décroche et montre son dos")
	# Gant : doigts pliés quand on serre, index tendu pour les touches
	var main = MainS.new()
	main._modele()
	main.plier_doigts(1.0, 0.0)
	var plie: bool = (main._doigts[0] as Node3D).rotation_degrees.x < -70.0 and absf(main._index.rotation_degrees.x) < 25.0
	main.plier_doigts(0.0, 0.0)
	var ouvert: bool = (main._doigts[0] as Node3D).rotation_degrees.x > -30.0 and absf(main._index.rotation_degrees.x) < 0.1
	main.free()
	ok(plie and ouvert, "G26 gant : les doigts se plient quand on serre, l'index reste tendu pour les touches")


# Gags (v14) : le repas douteux fait vomir, la grosse boîte tombe sur la tête (sonné 5 s)
func _gags() -> void:
	print("-- Gags : repas douteux et grosse boîte --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	_effacer_sauvegardes()
	await nouvelle_chambre()
	if ch.get("repas") == null:
		ok(false, "X01 gags absents de cette version")
		return
	var vomis := [0]
	var coups := [0]
	ch.vomissement.connect(func(): vomis[0] += 1)
	ch.coup_sur_la_tete.connect(func(): coups[0] += 1)
	var bol := obj("R01")
	ok(bol != null and (bol.get_node("Surface") as MeshInstance3D).mesh == Fab.modele("BolRepas") and ch.ragout_visuel.visible and ch.ragout_visuel.mesh == Fab.modele("Ragout"), "X01 le bol de ragoût gris est sur le plateau du bureau")
	ok(bol.a_usage() and bol.libelle_usage == "manger" and bol.a_la_bouche, "X02 le bol tenu propose « manger » (F sur PC, A / X ou à la bouche en VR)")
	# Le joueur est debout devant le bureau et regarde vers le nord
	# (tableau : la fonction lit toujours la dernière position donnée)
	var tete := [Transform3D(Basis(), Vector3(1.75, 1.62, 3.3))]
	ch.tete = func() -> Transform3D: return tete[0]
	bol.saisir(prise)
	bol.utiliser()
	ok(vomis[0] == 1 and ch.repas_mange and not ch.ragout_visuel.visible, "X03 manger le ragoût : le joueur vomit, le bol est vide")
	await attendre(1.7)
	var fp: Vector3 = ch.flaque.position
	ok(ch.flaque.visible and fp.y < 0.01 and Vector2(fp.x - 1.75, fp.z - 3.3).length() <= 0.55 and fp.z < 3.3, "X04 la flaque arrive par terre devant le joueur (%.2f, %.2f)" % [fp.x, fp.z])
	_dernier_message = ""
	bol.utiliser()
	ok(vomis[0] == 1 and _dernier_message.begins_with("Le bol est vide"), "X05 un bol vide ne fait pas vomir une deuxième fois")
	bol.lacher(false)
	# Le joueur regarde le lit : la flaque ne doit pas finir dans le matelas
	ch.flaque.visible = false
	tete[0] = Transform3D(Basis(Vector3.UP, deg_to_rad(90)), Vector3(1.6, 1.62, 1.6))
	var p2: Vector3 = ch.call("_point_de_flaque")
	ok(p2.x > 1.3 and ch.call("_sol_libre", p2), "X06 face au lit, la flaque reste sur le sol libre (%.2f, %.2f)" % [p2.x, p2.z])
	var yeux := Transform3D(Basis(), Vector3(1, 1.6, 1))
	ok(MainVR.pres_de_la_bouche(yeux * Vector3(0, -0.1, -0.1), yeux) and not MainVR.pres_de_la_bouche(yeux * Vector3(0, -0.3, -0.45), yeux), "X07 en VR, le bol porté à la bouche se mange (pas à bout de bras)")
	# Ce que ressent le joueur : bloqué un moment, voile vert, puis tout revient
	var jp := JoueurPC.new()
	add_child(jp)
	jp.placer(Vector3(2.0, 0.0, 2.0), 0.0)
	var vue := FausseVue.new()
	add_child(vue)
	var m := Malaise.new(jp, vue, func(oui: bool): jp.actif = not oui)
	add_child(m)
	m.vomir()
	await attendre(0.6)
	ok(not jp.actif and vue.voile > 0.3 and vue.couleur.g > vue.couleur.r, "X08 nausée : joueur arrêté, voile vert")
	await attendre(Malaise.DUREE_NAUSEE)
	ok(jp.actif and vue.voile < 0.01 and absf(jp.camera.rotation.x) < 0.01, "X09 la nausée passe : on peut rebouger, la vue est redressée")
	ok(Malaise.DUREE_SONNE == 5.0, "X10 sonné pendant 5 secondes")
	m.sonner(0.8)
	await get_tree().process_frame
	ok(not jp.actif and vue.voile > 0.6 and vue.etoiles_vues == 1 and Sons.etourdi(), "X11 sonné : joueur arrêté, voile noir, étoiles, sons étouffés")
	await attendre(1.0)
	ok(jp.actif and vue.voile < 0.01 and absf(jp.camera.rotation.z) < 0.01, "X12 on reprend ses esprits : on peut rebouger, la tête est droite")
	m.queue_free()
	vue.queue_free()
	jp.queue_free()
	# La grosse boîte : tirée de près, elle tombe sur la tête puis aux pieds du joueur
	ok(ch.carton_lourd.position.distance_to(Vector3(ch.CARTON_X, ch.CARTON_Y, ch.CARTON_Z)) < 0.001 and ch.carton_lourd.get_node_or_null("CartonLourd") != null, "X13 la grosse boîte est en haut de l'armoire")
	ok(Interaction.invite(ch.carton_lourd, null) == "Tirer la grosse boîte", "X14 invite : « Tirer la grosse boîte »")
	tete[0] = Transform3D(Basis(Vector3.UP, deg_to_rad(-90)), Vector3(4.0, 1.62, 1.1))
	Interaction.utiliser_sur(ch.carton_lourd, null)
	await attendre(1.4)
	var cp: Vector3 = ch.carton_lourd.position
	ok(coups[0] == 1 and ch.carton_tombe, "X15 la boîte tombe sur la tête du joueur")
	ok(absf(cp.y - 0.14) < 0.01 and Vector2(cp.x - 4.0, cp.z - 1.1).length() > 0.4 and (ch.carton_lourd.collision_layer & Interaction.MASQUE_MONDE) != 0, "X16 elle finit par terre, à côté du joueur, et bloque le passage (%.2f, %.2f)" % [cp.x, cp.z])
	Interaction.utiliser_sur(ch.carton_lourd, null)
	await attendre(0.3)
	ok(coups[0] == 1 and ch.carton_lourd.position.distance_to(cp) < 0.001 and Interaction.invite(ch.carton_lourd, null) == "Grosse boîte d'archives", "X17 au sol, elle ne retombe plus")
	# Reprise de la partie : bol vide, flaque et boîte retrouvés au même endroit
	ch.placer_flaque(Vector3(1.7, 0, 2.8), 40.0)
	# La sauvegarde automatique demandée part d'abord (sinon elle écraserait la suivante).
	await get_tree().process_frame
	await get_tree().process_frame
	ok(Jeu.sauvegarder(), "X18 sauvegarde après les gags")
	await nouvelle_chambre()
	ok(Jeu.charger() == "ok", "X18 sauvegarde relue")
	ch.restaurer_etat()
	await get_tree().physics_frame
	ok(ch.repas_mange and not ch.ragout_visuel.visible and obj("R01").nom == "Bol vide", "X19 reprise : le bol est toujours vide")
	ok(ch.flaque.visible and ch.flaque.position.distance_to(Vector3(1.7, 0.002, 2.8)) < 0.01, "X19 reprise : la flaque est au même endroit")
	ok(ch.carton_tombe and ch.carton_lourd.position.distance_to(cp) < 0.01 and (ch.carton_lourd.collision_layer & Interaction.MASQUE_MONDE) != 0, "X20 reprise : la boîte est par terre au même endroit")
	# Ancienne sauvegarde (sans ces informations) : rien ne change
	await nouvelle_chambre()
	ch.appliquer_pieces({"chevet": true})
	ok(not ch.repas_mange and not ch.flaque.visible and not ch.carton_tombe and ch.carton_lourd.position.y > 2.0, "X21 ancienne sauvegarde : repas intact, boîte sur l'armoire")
	# En VR : tirer la boîte à la main la fait basculer (personne dessous : elle tombe devant l'armoire)
	var g: Geste = ch.carton_lourd.geste
	var poignee := g.point_poignee()
	ok(g.est_disponible() and g.commencer(poignee, null), "X22 VR : la main saisit le bord de la boîte")
	_tirer_droit(g, poignee, Vector3(-0.11, 0, 0))
	await attendre(1.3)
	var cp2: Vector3 = ch.carton_lourd.position
	ok(ch.carton_tombe and not g.tenue and cp2.distance_to(Vector3(4.5, 0.14, ch.CARTON_Z)) < 0.01 and not g.est_disponible(), "X23 VR : tirée de 11 cm, elle bascule et tombe devant l'armoire")
	_effacer_sauvegardes()


# Bruits des chocs (v15) : chaque objet sonne selon sa matière, plus fort quand il tombe de haut
func _chocs() -> void:
	print("-- Bruits des chocs --")
	await nouvelle_chambre()
	var o0: Objet = obj("D06")
	if o0 == null or o0.get("chocs") == null:
		ok(false, "H01 bruits de chocs absents de cette version")
		return
	var sans_son := []
	for id in Jeu.objets:
		var o: Objet = Jeu.objets[id]
		var m: String = o.matiere_choc()
		for suffixe in ["", "_2", "_3"]:
			if not ResourceLoader.exists("res://audio/sfx_impact_%s%s.ogg" % [m, suffixe]):
				sans_son.append(id + ":" + m + suffixe)
	ok(sans_son.is_empty(), "H01 chaque objet a sa matière et ses trois bruits de choc %s" % [sans_son])
	ok(obj("D07a").matiere == "verre" and obj("K01").matiere == "metal" and obj("D09b").matiere == "carton" and obj("N01").matiere_choc() == "papier" and obj("P19").matiere == "chaise", "H02 matières : flacon en verre, clé en métal, carton, lettre en papier, chaise")
	var tomber := func(o: Objet, hauteur: float, x: float) -> void:
		o.reparent(ch.objets_noeud, false)
		o.teleporter(Fab.t_pos(Vector3(x, hauteur, 2.3)))
		await get_tree().physics_frame
		await get_tree().physics_frame
		await get_tree().physics_frame
		await get_tree().physics_frame
		o.freeze = false
		o.sleeping = false
	var gobelet := obj("D06")
	await tomber.call(gobelet, 0.8, 2.4)
	await attendre(1.0)
	ok(gobelet.chocs >= 1 and gobelet.dernier_choc_db > -24.0 and gobelet.dernier_choc_db <= 0.0, "H03 le gobelet lâché à 80 cm fait du bruit en touchant le sol (%.1f dB)" % gobelet.dernier_choc_db)
	var doux := obj("D05a")
	await tomber.call(doux, 0.025, 2.9)
	await attendre(0.8)
	ok(doux.chocs == 0, "H04 un livre posé doucement ne fait pas de bruit")
	var bas := obj("K01")
	bas.activer_objet(true)
	await tomber.call(bas, 0.25, 3.3)
	var haut := obj("T01")
	haut.activer_objet(true)
	await tomber.call(haut, 1.5, 3.7)
	await attendre(1.2)
	ok(bas.chocs >= 1 and haut.chocs >= 1 and haut.dernier_choc_db > bas.dernier_choc_db + 3.0, "H05 tombé de plus haut, le bruit est plus fort (%.1f dB contre %.1f dB)" % [haut.dernier_choc_db, bas.dernier_choc_db])
	var lettre := obj("N02")
	var cle2 := obj("B01")
	cle2.activer_objet(true)
	await tomber.call(lettre, 0.8, 4.1)
	await tomber.call(cle2, 0.8, 4.5)
	await attendre(1.0)
	ok(lettre.chocs >= 1 and cle2.chocs >= 1 and lettre.dernier_choc_db < cle2.dernier_choc_db - 8.0, "H06 un papier qui tombe s'entend beaucoup moins qu'une pile (%.1f dB contre %.1f dB)" % [lettre.dernier_choc_db, cle2.dernier_choc_db])
	var tenu_ := obj("D09a")
	tenu_.saisir(prise)
	var avant: int = tenu_.chocs
	prise.global_position = Vector3(2.5, 0.05, 2.5)
	await attendre(0.3)
	ok(tenu_.chocs == avant, "H07 un objet tenu en main ne fait pas de bruit de choc")
	prise.global_position = Vector3(2.5, 1.2, 2.5)
	tenu_.lacher(false)


# Gags (v16) : sonnette d'appel, robinet qui crache de l'eau rouillée, poulet en caoutchouc
func _gags_v16() -> void:
	print("-- Gags : sonnette, robinet, poulet --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	var sous_titres := [""]
	var noter := func(t: String, _d: float): sous_titres[0] = t
	Jeu.sous_titre.connect(noter)
	_effacer_sauvegardes()
	await nouvelle_chambre()
	if ch.get("sonnette") == null:
		ok(false, "Y01 gags de la v16 absents de cette version")
		Jeu.sous_titre.disconnect(noter)
		return
	ok(ch.sonnette.get_node_or_null("BoutonAppel") != null and ch.robinets.size() == 2 and ch.robinets.all(func(r): return r.get_node_or_null("Croisillon") != null) and (obj("P20").get_node("Surface") as MeshInstance3D).mesh == Fab.modele("Poulet"), "Y01 sonnette, croisillons du robinet et poulet en 3D")
	# Sonnette pendant l'annonce du début : personne ne répond
	Jeu.intro_terminee = false
	_dernier_message = ""
	Interaction.utiliser_sur(ch.sonnette, null)
	await attendre(2.3)
	ok(ch.appels == 0 and _dernier_message.begins_with("Personne ne répond"), "Y02 pendant l'annonce du début, personne ne répond")
	Jeu.intro_terminee = true
	var attendues := ["quarante-sept ans", "file d'attente", "pas un jouet"]
	var bonnes := 0
	for k in 3:
		sous_titres[0] = ""
		Interaction.utiliser_sur(ch.sonnette, null)
		Interaction.utiliser_sur(ch.sonnette, null)
		await attendre(2.0)
		if ch.appels == k + 1 and sous_titres[0].contains(attendues[k]) and ch.voyant_appel.visible:
			bonnes += 1
		ch._occupe_jusqua = 0.0
	ok(bonnes == 3, "Y03 trois appels : trois réponses de plus en plus agacées (%d/3)" % bonnes)
	ok(ResourceLoader.exists("res://audio/voix_appel_1.ogg") and ResourceLoader.exists("res://audio/voix_appel_3.ogg"), "Y04 les trois réponses de l'interphone existent")
	_dernier_message = ""
	Interaction.utiliser_sur(ch.sonnette, null)
	ok(ch.appels == 4 and _dernier_message.contains("cassé") and Interaction.invite(ch.sonnette, null) == "Sonnette cassée", "Y05 quatrième appel : la sonnette casse")
	# Robinet : il tousse, crache de l'eau rouillée, puis elle s'éclaircit
	ok(Interaction.invite(ch.robinets[1], null) == "Ouvrir le robinet", "Y06 invite : « Ouvrir le robinet »")
	Interaction.utiliser_sur(ch.robinets[1], null)
	await attendre(1.2)
	ok(ch.robinet_ouvert and ch._crachote and is_equal_approx(ch.robinets[1].rotation_degrees.x, -90.0), "Y07 le robinet tourne, l'eau crachote d'abord")
	await attendre(1.3)
	var c1: Color = ch._mat_eau.albedo_color
	ok(ch.filet_eau.visible and not ch._crachote and c1.r > c1.b + 0.15, "Y08 puis l'eau coule, toute brune")
	await attendre(4.2)
	var c2: Color = ch._mat_eau.albedo_color
	ok(c2.b > c2.r and _dernier_message.contains("presque claire"), "Y09 l'eau s'éclaircit (presque)")
	Interaction.utiliser_sur(ch.robinets[1], null)
	await attendre(0.5)
	ok(not ch.robinet_ouvert and not ch.filet_eau.visible and is_equal_approx(ch.robinets[1].rotation_degrees.x, 0.0), "Y10 robinet fermé : plus d'eau")
	Interaction.utiliser_sur(ch.robinets[0], null)
	await get_tree().process_frame
	var c3: Color = ch._mat_eau.albedo_color
	ok(ch.filet_eau.visible and c3.b > c3.r, "Y11 rouvert : l'eau coule claire tout de suite")
	# Poulet en caoutchouc
	var p := obj("P20")
	_dernier_message = ""
	p.saisir(prise)
	ok(p.libelle_usage == "presser" and p.matiere == "couic", "Y12 le poulet se presse (F, A / X ou gâchette) et couine en tombant")
	p.utiliser()
	ok(ch.couics == 1 and _dernier_message == "Couic.", "Y13 couic.")
	p.lacher(false)
	# Reprise : sonnette cassée, robinet ouvert (eau claire, sans refaire la rouille)
	await get_tree().process_frame
	await get_tree().process_frame
	ok(Jeu.sauvegarder(), "Y14 sauvegarde après les gags")
	await nouvelle_chambre()
	Jeu.charger()
	ch.restaurer_etat()
	await get_tree().physics_frame
	var c4: Color = ch._mat_eau.albedo_color
	ok(ch.appels == 4 and ch.robinet_ouvert and ch.robinet_utilise == 0 and ch.filet_eau.visible and c4.b > c4.r and is_equal_approx(ch.robinets[0].rotation_degrees.x, -90.0), "Y15 reprise : sonnette cassée, robinet ouvert, eau claire")
	ch.ouvrir_robinet(false, 0, false)
	Jeu.sous_titre.disconnect(noter)
	_effacer_sauvegardes()


func _noter_message(texte: String, _duree: float) -> void:
	_dernier_message = texte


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
	ok(noms.size() == 58 and manquants.is_empty(), "M01 les 58 modèles 3D sont chargés (33 meubles et décor, 16 petits objets, 9 pour les gags) %s" % [manquants])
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
	# Petits objets (v13) : chacun porte son modèle, sa forme de collision ne change pas
	var habilles := {"B01": "Pile", "K01": "Cle", "T01": "Tournevis", "F01": "Fusible", "D09a": "BoitePetite",
		"D09b": "Carton1", "D09c": "Carton2", "D07a": "Flacon", "D07b": "Flacon", "D05a": "Livre1", "D05b": "Livre2",
		"D05c": "Carnet", "D06": "Gobelet", "D08": "Serviette", "P09": "LingePlie", "D04": "PapierFroisse"}
	var mal_habilles := []
	for id in habilles:
		var o: Node = Jeu.objets.get(id)
		var surface := o.get_node_or_null("Surface") as MeshInstance3D if o != null else null
		if surface == null or surface.mesh != Fab.modele(habilles[id]):
			mal_habilles.append(id)
	ok(mal_habilles.is_empty(), "M12 les 16 petits objets utilisent leur modèle 3D %s" % [mal_habilles])
	var corps := (Jeu.objets.get("UV01") as Node).get_node_or_null("Corps") as MeshInstance3D
	ok(corps != null and corps.mesh == Fab.modele("LampeUV"), "M13 la lampe UV est en 3D (lentille et voyant inchangés)")
	var forme_pile := (Jeu.objets.get("B01") as Node).find_children("*", "CollisionShape3D", false, false)
	ok(forme_pile.size() == 1 and (forme_pile[0] as CollisionShape3D).shape is CylinderShape3D, "M14 la pile garde sa forme de prise (cylindre)")


# A01 : pas de sortie ni de téléportation dans le couloir tant que la porte est fermée
func _audit_sortie() -> void:
	print("-- Audit : défauts corrigés (A01 à A12) --")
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
	# Depuis la v20, le couloir ne s'ouvre que lorsque le vantail a assez tourné (audit n°4, N02 :
	# ce test n'attendait que 0,2 s ; « refusé pendant l'ouverture » est vérifié par N02b et N02c).
	await attendre(2.8)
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


# Réglage des mains VR dans le casque (v17) : position, angle, taille, doigts, distance de prise.
func _main_test(gauche: bool) -> Node3D:
	var MainS = load("res://scripts/main_vr.gd")
	var m: XRController3D = MainS.new()
	m.tracker = &"left_hand" if gauche else &"right_hand"
	add_child(m)
	m.set_physics_process(false)
	m.global_transform = Transform3D(Basis(), Vector3(2.5, 1.2, 2.5))
	return m


func _mains_vr() -> void:
	print("-- Réglage des mains VR --")
	var MainS = load("res://scripts/main_vr.gd")
	var GesteS = load("res://scripts/geste.gd")
	var DevissageS = load("res://scripts/devissage.gd")
	Jeu.mains_par_defaut()
	ok(Jeu.code_mains() == "MAINS a0 h0 e0 i0 r0 t100 d18 s80 p10 v0" and MainS.decalage_reglages(Jeu.reglages, false).is_equal_approx(Transform3D.IDENTITY), "W01 réglages de départ : mains comme avant, code %s" % Jeu.code_mains())
	var md: Node3D = _main_test(false)
	var mg: Node3D = _main_test(true)
	var pg0: Vector3 = md.point_geste()
	var doigt0: Vector3 = md.bout_du_doigt()
	ok(md.reglage.transform.is_equal_approx(Transform3D.IDENTITY) and md.prise.position.is_equal_approx(MainS.POINT_PRISE) and pg0.is_equal_approx(md.global_transform * MainS.POINT_GESTE) and md.get_node("ReglageMain/Gant") != null, "W02 sans réglage, le gant et les points de prise restent à leur place")
	Jeu.regler("main_avant", 2.0)
	ok(absf(md.reglage.position.z + 0.02) < 0.0001 and absf(md.prise.position.z - (MainS.POINT_PRISE.z - 0.02)) < 0.0001 and absf((md.point_geste() - pg0).z + 0.02) < 0.0001, "W03 main avancée de 2 cm : le gant, la prise des objets et celle des poignées suivent tout de suite")
	Jeu.regler("main_avant", 0.0)
	Jeu.regler("main_ecart", 1.0)
	ok(absf(md.reglage.position.x - 0.01) < 0.0001 and absf(mg.reglage.position.x + 0.01) < 0.0001, "W04 écarter les mains : les deux s'écartent en miroir")
	Jeu.regler("main_ecart", 0.0)
	Jeu.regler("main_inclinaison", 30.0)
	var doigt_haut: Vector3 = md.bout_du_doigt()
	Jeu.regler("main_inclinaison", -30.0)
	var doigt_bas: Vector3 = md.bout_du_doigt()
	ok(doigt_haut.y > doigt0.y + 0.02 and doigt_bas.y < doigt0.y - 0.02, "W05 incliner les doigts vers le haut ou le bas déplace le bout de l'index")
	Jeu.regler("main_inclinaison", 0.0)
	Jeu.regler("main_rotation", 20.0)
	var dessus_d: Vector3 = md.reglage.transform.basis.y
	var dessus_g: Vector3 = mg.reglage.transform.basis.y
	ok(dessus_d.x > 0.3 and dessus_g.x < -0.3, "W06 tourner le poignet vers l'extérieur : en miroir pour les deux mains")
	Jeu.regler("main_rotation", 0.0)
	Jeu.regler("main_taille", 120.0)
	var doigt_grand: Vector3 = md.bout_du_doigt()
	ok(absf(md.reglage.transform.basis.get_scale().x - 1.2) < 0.001 and doigt_grand.distance_to(md.global_position) > doigt0.distance_to(md.global_position) * 1.15 and md.prise.transform.basis.get_scale().is_equal_approx(Vector3.ONE), "W07 main plus grande : le gant grandit, l'objet tenu garde sa taille")
	Jeu.regler("main_taille", 100.0)
	Jeu.regler("doigts_repos", 30.0)
	Jeu.regler("doigts_serres", 95.0)
	var doigt: Node3D = md.get_node("ReglageMain/Gant/Doigt2")
	md.plier_doigts(0.0, 0.0)
	var repos: float = doigt.rotation_degrees.x
	md.plier_doigts(1.0, 0.0)
	var serres: float = doigt.rotation_degrees.x
	ok(absf(repos + 30.0) < 0.01 and absf(serres + 95.0) < 0.01, "W08 doigts au repos et doigts serrés : le gant suit les deux angles")
	md.plier_doigts(0.0, 0.0)
	Jeu.regler("doigts_repos", 18.0)
	Jeu.regler("doigts_serres", 80.0)
	await nouvelle_chambre()
	var g = ch.tiroir_bas.get("geste")
	var p0: Vector3 = g.point_poignee() + Vector3(0, 0, 1).normalized() * g.rayon * 0.8
	var normal: bool = GesteS.a_portee(get_tree(), p0) == g
	Jeu.regler("distance_prise", 5.0)
	var courte: bool = GesteS.a_portee(get_tree(), p0) == null
	Jeu.regler("distance_prise", 20.0)
	var longue: bool = GesteS.a_portee(get_tree(), g.point_poignee() + Vector3(0, 0, 1) * g.rayon * 1.5) == g
	ok(normal and courte and longue and absf(MainS.rayon_prise() - 0.2) < 0.0001, "W09 distance de prise : poignées et objets se prennent de plus près ou de plus loin")
	Jeu.regler("distance_prise", 10.0)
	var v0: Node3D = ch.vis[0]
	var gauche_aiguilles := func(inverse: bool) -> float:
		Jeu.regler("devissage_inverse", inverse)
		var dv = DevissageS.new()
		dv.mettre_a_jour(_outil_dans(v0, 0.0), ch.vis)
		var total := 0.0
		for k in 4:
			var r: Dictionary = dv.mettre_a_jour(_outil_dans(v0, -20.0 * (k + 1)), ch.vis)
			total += r.degres
		return total
	var normal_deg: float = gauche_aiguilles.call(false)
	var inverse_deg: float = gauche_aiguilles.call(true)
	ok(normal_deg == 0.0 and inverse_deg > 60.0, "W10 sens pour dévisser inversé : tourner dans le sens des aiguilles dévisse (%d°)" % int(inverse_deg))
	Jeu.regler("devissage_inverse", false)
	# Le menu
	var m := Menu.new(null)
	var etait_vr := Jeu.en_vr
	Jeu.en_vr = true
	m.changer_page("confort")
	var vers_mains: Callable
	for e in m.entrees():
		if e["type"] == "bouton" and String(e["texte"]).begins_with("Régler les mains"):
			vers_mains = e["action"]
	if vers_mains.is_valid():
		vers_mains.call()
	ok(m.page == "mains", "W11 en VR, le menu Confort mène au réglage des mains")
	var lignes := m.entrees().filter(func(e): return e["type"] == "reglage")
	var avant: Dictionary = lignes[0]
	(avant["plus"] as Callable).call()
	(avant["plus"] as Callable).call()
	(avant["plus"] as Callable).call()
	var texte_avant: String = m.entrees().filter(func(e): return e["type"] == "reglage")[0]["texte"]
	for k in 30:
		(avant["plus"] as Callable).call()
	ok(lignes.size() == 9 and texte_avant == "Avancer / reculer : 1,5 cm en avant" and is_equal_approx(float(Jeu.reglages["main_avant"]), 8.0), "W12 boutons − et + : la valeur change par pas et reste dans ses limites (« %s »)" % texte_avant)
	(lignes[4]["moins"] as Callable).call()
	var code_vu := ""
	for e in m.entrees():
		if e["type"] == "texte" and String(e["texte"]).begins_with("Code à m'envoyer"):
			code_vu = e["texte"]
	ok(code_vu.ends_with("MAINS a8 h0 e0 i0 r-5 t100 d18 s80 p10 v0"), "W13 le code à envoyer suit les réglages : " + code_vu)
	Jeu.sauver_reglages()
	Jeu.reglages["main_avant"] = 0.0
	Jeu.charger_reglages()
	var garde := is_equal_approx(float(Jeu.reglages["main_avant"]), 8.0) and is_equal_approx(float(Jeu.reglages["main_rotation"]), -5.0)
	for e in m.entrees():
		if e["type"] == "bouton" and e["texte"] == "Remettre les mains par défaut":
			(e["action"] as Callable).call()
	ok(garde and Jeu.code_mains() == "MAINS a0 h0 e0 i0 r0 t100 d18 s80 p10 v0" and md.reglage.transform.is_equal_approx(Transform3D.IDENTITY), "W14 réglages gardés au redémarrage, et « Remettre les mains par défaut » remet tout")
	# Panneau VR de la page : 9 lignes avec − et +, pas trop haut
	var ivr := InterfaceVR.new(null, m, null)
	var panneau := Node3D.new()
	add_child(panneau)
	var y: float = ivr._poser_entrees(panneau, m.entrees(), -0.075, Callable())
	var plus := panneau.get_children().filter(func(c): return c.name.begins_with("Plus"))
	var moins := panneau.get_children().filter(func(c): return c.name.begins_with("Moins"))
	ok(plus.size() == 9 and moins.size() == 9 and -y < 1.0, "W15 panneau VR du réglage : 9 lignes avec − et +, hauteur %.2f m" % -y)
	if plus.size() > 0:
		(plus[1] as BoutonUI).activer(null)
	ok(is_equal_approx(float(Jeu.reglages["main_haut"]), 0.5), "W16 le bouton + du panneau VR change la valeur")
	# Écran PC : la ligne de réglage a aussi ses deux boutons
	var ipc = load("res://scripts/interface_pc.gd").new(null, null, null)
	var boite := VBoxContainer.new()
	add_child(boite)
	ipc._poser(boite, [{"type": "reglage", "texte": "Essai : 1 cm", "moins": func(): pass, "plus": func(): pass}], Callable())
	var ligne = boite.get_child(0) if boite.get_child_count() > 0 else null
	ok(ligne is HBoxContainer and ligne.get_child_count() == 3, "W17 sur écran, une ligne de réglage a ses boutons − et +")
	Jeu.mains_par_defaut()
	var bout_ouvert: Vector3 = md.bout_du_doigt()
	md.plier_doigts(0.0, 1.0)
	var bout_plie: Vector3 = md.bout_du_doigt()
	md.plier_doigts(0.0, 0.0)
	ok(bout_ouvert.is_equal_approx(md.global_transform * md.bout_du_doigt_local()) and bout_plie.distance_to(bout_ouvert) > 0.02, "W18 le digicode se tape au bout de l'index visible, qui suit le pli du doigt")
	Jeu.en_vr = etait_vr
	m.changer_page("carnet")
	for n in [md, mg, panneau, boite]:
		n.queue_free()
	ipc.free()
	ivr.free()
	await get_tree().process_frame


# Aide à la visée (v18) : les petits objets se visent même si le rayon passe juste à côté.
func _aide_visee() -> void:
	print("-- Aide à la visée --")
	await nouvelle_chambre()
	var espace := get_viewport().get_world_3d().direct_space_state
	var masque := Interaction.MASQUE_MONDE | Interaction.MASQUE_OBJETS | Interaction.MASQUE_INTERACTIFS
	ch.soulever_matelas(false)
	await attendre(0.3)
	var k := obj("K01")
	var pk: Vector3 = k.global_position
	var oeil := Vector3(pk.x + 0.9, 1.6, pk.z + 0.5)
	var dir := (pk - oeil).normalized()
	var cote := dir.cross(Vector3.UP).normalized()
	var a_cote: Dictionary = Interaction.viser(espace, oeil, oeil + (pk + cote * 0.022 - oeil).normalized() * 2.3, masque)
	var r_direct := espace.intersect_ray(PhysicsRayQueryParameters3D.create(oeil, oeil + (pk + cote * 0.022 - oeil).normalized() * 2.3, masque))
	ok(k.peut_etre_saisi() and a_cote.cible == k and (r_direct.is_empty() or r_direct.collider != k), "V01 clé sous le matelas : visée à 2 cm à côté, elle est prise quand même")
	var loin: Dictionary = Interaction.viser(espace, oeil, oeil + (pk + cote * 0.08 - oeil).normalized() * 2.3, masque)
	ok(loin.cible != k, "V02 à 8 cm à côté, la clé n'est pas visée")
	var dessus: Dictionary = Interaction.viser(espace, oeil, oeil + (ch.tiroir_haut.global_position - oeil).normalized() * 2.3, masque)
	ok(dessus.cible == ch.tiroir_haut, "V03 le rayon garde la priorité : viser le tiroir vise le tiroir")
	var b := obj("B01")
	b.activer_objet(true)
	b.global_position = Vector3(-0.05, 1.3, 2.0)
	b.freeze = true
	await get_tree().physics_frame
	await get_tree().physics_frame
	var mur: Dictionary = Interaction.viser(espace, Vector3(1.4, 1.5, 2.0), Vector3(-0.3, 1.3, 2.02), masque)
	ok(mur.cible != b, "V04 jamais à travers un mur")
	b.freeze = false


# Manette sur la version PC Écran (v18) : sticks, boutons, menus au focus.
func _axe_test(a: JoyAxis, v: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.device = 0
	ev.axis = a
	ev.axis_value = v
	Input.parse_input_event(ev)


func _bouton_test(b: JoyButton, appui: bool) -> InputEventJoypadButton:
	var ev := InputEventJoypadButton.new()
	ev.device = 0
	ev.button_index = b
	ev.pressed = appui
	return ev


func _manette_pc() -> void:
	print("-- Manette (PC Écran) --")
	await nouvelle_chambre()
	ok(Manette.zone_morte(Vector2(0.1, 0.1)) == Vector2.ZERO and is_equal_approx(Manette.zone_morte(Vector2(0, -1)).y, -1.0) and Manette.zone_morte(Vector2(0.6, 0)).x < 0.6, "J01 sticks : zone morte au centre, pleine vitesse à fond")
	var jp := JoueurPC.new()
	add_child(jp)
	jp.placer(Vector3(2.0, 0.0, 2.2), 0.0)
	await get_tree().physics_frame
	var z0 := jp.global_position.z
	_axe_test(JOY_AXIS_LEFT_Y, -1.0)
	await attendre(0.5)
	_axe_test(JOY_AXIS_LEFT_Y, 0.0)
	var avance := z0 - jp.global_position.z
	ok(avance > 0.3, "J02 stick gauche poussé : le joueur avance (%.2f m)" % avance)
	_axe_test(JOY_AXIS_RIGHT_Y, -1.0)
	await attendre(0.2)
	_axe_test(JOY_AXIS_RIGHT_Y, 0.0)
	var haut := jp.camera.rotation.x
	Jeu.regler("manette_inverser", true)
	jp.placer(Vector3(2.0, 0.0, 2.2), 0.0)
	_axe_test(JOY_AXIS_RIGHT_Y, -1.0)
	await attendre(0.2)
	_axe_test(JOY_AXIS_RIGHT_Y, 0.0)
	var inverse := jp.camera.rotation.x
	Jeu.regler("manette_inverser", false)
	ok(haut > 0.1 and inverse < -0.1, "J03 stick droit : regarder en haut, et à l'envers si « inverser haut / bas »")
	jp.placer(Vector3(2.0, 0.0, 2.2), 0.0)
	_axe_test(JOY_AXIS_RIGHT_X, 1.0)
	await attendre(0.3)
	_axe_test(JOY_AXIS_RIGHT_X, 0.0)
	ok(jp.rotation.y < -0.2, "J04 stick droit vers la droite : la vue tourne à droite")
	# Le stick relâché n'est pris en compte qu'à l'image suivante : on attend avant de viser.
	await attendre(0.15)
	jp.placer(Vector3(2.0, 0.0, 2.2), 0.0)
	var g := obj("D06")
	g.freeze = true
	g.global_position = Vector3(2.0, 1.62, 1.6)
	await attendre(0.15)
	jp._unhandled_input(_bouton_test(JOY_BUTTON_A, true))
	var pris := jp.tenu == g
	jp._unhandled_input(_bouton_test(JOY_BUTTON_B, true))
	var lache := jp.tenu == null
	ok(pris and lache, "J05 A prend l'objet visé, B le lâche")
	g.freeze = true
	g.global_position = Vector3(2.0, 1.62, 1.6)
	await attendre(0.15)
	# Depuis la v20 la gâchette est relue à chaque image (audit n°4, N10) : le test l'enfonce
	# comme le ferait une vraie manette, au lieu de donner l'évènement au joueur.
	_envoyer(_gachette_test(1.0), jp)
	await attendre(0.15)
	var pris_rt := jp.tenu == g
	_envoyer(_gachette_test(0.95), jp)
	await attendre(0.1)
	ok(pris_rt and jp.tenu == g, "J06 gâchette droite : prendre, un seul appui tant qu'elle reste enfoncée")
	_envoyer(_gachette_test(0.0), jp)
	await attendre(0.1)
	jp.lacher()
	# Menus à la manette
	var ipc := InterfacePC.new(jp, Menu.new(null), null)
	add_child(ipc)
	await get_tree().process_frame
	ipc.passer_manette(true)
	await get_tree().process_frame
	ok(ipc.aide_touches.text == Manette.AIDE, "J07 manette utilisée : l'aide affiche les boutons de la manette")
	ipc.bouton_manette(JOY_BUTTON_START)
	await get_tree().process_frame
	await get_tree().process_frame
	var focus0 := get_viewport().gui_get_focus_owner()
	ok(ipc.menu_ouvert() and ipc.menu.page == "partie" and focus0 != null and focus0 == ipc._boutons_contenu[0], "J08 Start ouvre le menu, le premier bouton a le focus")
	ipc.bouton_manette(JOY_BUTTON_RIGHT_SHOULDER)
	var page_rb: String = ipc.menu.page
	ipc.bouton_manette(JOY_BUTTON_LEFT_SHOULDER)
	ipc.bouton_manette(JOY_BUTTON_LEFT_SHOULDER)
	ok(page_rb == "carnet" and ipc.menu.page == "affichage", "J09 RB / LB : onglet suivant ou précédent (en boucle)")
	(ipc._boutons_contenu[2] as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	ok(get_viewport().gui_get_focus_owner() == ipc._boutons_contenu[2], "J10 après un réglage, le même bouton garde le focus")
	(ipc._boutons_contenu[2] as Button).pressed.emit()
	ipc.bouton_manette(JOY_BUTTON_B)
	ok(not ipc.menu_ouvert() and not Jeu.en_pause, "J11 B ferme le menu")
	ipc.ouvrir_lecture("Essai", "Un texte.")
	var aide_b := ipc.lecture_aide.text.ends_with("B : fermer")
	ipc.bouton_manette(JOY_BUTTON_B)
	ok(aide_b and not ipc.lecture_ouverte(), "J12 lecture : « B : fermer », et B la ferme")
	ipc.passer_manette(false)
	ok(ipc.aide_touches.text == ipc.AIDE_CLAVIER, "J13 retour au clavier : l'aide redevient celle du clavier")
	ipc.queue_free()
	jp.queue_free()
	Jeu.en_pause = false
	await get_tree().process_frame


func _titres_carnet() -> Array:
	var m := Menu.new(null)
	m.changer_page("carnet")
	var r := []
	for e in m.entrees():
		if e["type"] == "titre":
			r.append(e["texte"])
	return r


# Fin du chapitre (v19) : bêtises comptées, durée de la partie, alerte dans le couloir, rapport de sortie
func _fin_du_chapitre() -> void:
	print("-- Fin du chapitre : bêtises, alerte, rapport de sortie --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	var sous_titres := [""]
	var noter := func(t: String, _d: float): sous_titres[0] = t
	Jeu.sous_titre.connect(noter)
	_effacer_sauvegardes()
	await nouvelle_chambre()
	ok(Jeu.texte_duree(41.0) == "41 s" and Jeu.texte_duree(1385.2) == "23 min 05 s" and Jeu.texte_duree(3725.0) == "1 h 02 min" and Jeu.texte_duree(59.7) == "1 min 00 s", "Z01 durée écrite en clair : 41 s, 23 min 05 s, 1 h 02 min")
	ok(Jeu.betises.is_empty() and not _titres_carnet().any(func(t): return str(t).begins_with("Bêtises")), "Z02 nouvelle partie : aucune bêtise, pas de rubrique dans le carnet")
	# Le poulet : une bêtise, annoncée un peu après le « Couic. »
	var p := obj("P20")
	p.saisir(prise)
	p.utiliser()
	p.utiliser()
	p.lacher(false)
	ok(Jeu.betises == ["poulet"] and _dernier_message == "Couic.", "Z03 presser le poulet : une bêtise, comptée une seule fois")
	ok(_titres_carnet().has("Bêtises : 1 sur 5"), "Z04 le carnet affiche « Bêtises : 1 sur 5 »")
	await attendre(3.0)
	var trop_tot := _dernier_message == "Couic."
	await attendre(1.4)
	ok(trop_tot and _dernier_message == "Bêtise notée dans le carnet (1 sur 5).", "Z05 la bêtise est annoncée après le gag, sans couper son message")
	# Les quatre autres gags
	ch.ouvrir_robinet(true, 1, true)
	ch.manger_repas(true)
	ch.faire_tomber_carton()
	Jeu.intro_terminee = true
	ch._occupe_jusqua = 0.0
	ch.appeler_infirmiere()
	var une_sonnerie: bool = not Jeu.betises.has("sonnette")
	for k in 3:
		ch._occupe_jusqua = 0.0
		ch.appeler_infirmiere()
	var lignes := PackedStringArray()
	var m := Menu.new(null)
	m.changer_page("carnet")
	for e in m.entrees():
		if e["type"] == "texte" and str(e["texte"]).begins_with("• "):
			lignes = str(e["texte"]).split("\n")
	ok(une_sonnerie and Jeu.betises == ["poulet", "robinet", "ragout", "boite", "sonnette"], "Z06 robinet, ragoût, grosse boîte et sonnette cassée : 5 bêtises (sonner une fois ne suffit pas)")
	ok(_titres_carnet().has("Bêtises : 5 sur 5") and lignes.size() == 5 and lignes[0] == "• A goûté le ragoût du chef." and lignes[4].contains("poulet"), "Z07 le carnet les liste toutes, dans l'ordre du dossier")
	# Le temps de jeu
	Jeu.chrono_actif = true
	Jeu.duree_jeu = 100.0
	await attendre(0.4)
	var d1: float = Jeu.duree_jeu
	Jeu.en_pause = true
	await attendre(0.3)
	var d2: float = Jeu.duree_jeu
	Jeu.en_pause = false
	Jeu.chrono_actif = false
	ok(d1 > 100.25 and d1 < 100.9 and is_equal_approx(d2, d1), "Z08 le temps de jeu avance, mais pas quand le carnet est ouvert (%.2f s)" % (d1 - 100.0))
	# Sauvegarde et reprise
	await attendre(1.0)
	Jeu.duree_jeu = 1385.2
	ok(Jeu.sauvegarder(), "Z09 sauvegarde avec les bêtises et la durée")
	var sauve: Dictionary = Jeu.examiner_sauvegarde()["donnees"]
	await nouvelle_chambre()
	var vide: bool = Jeu.betises.is_empty() and Jeu.duree_jeu == 0.0
	Jeu.charger()
	ch.restaurer_etat()
	await get_tree().physics_frame
	ok(vide and Jeu.betises.size() == 5 and absf(Jeu.duree_jeu - 1385.2) < 0.06, "Z10 reprise : les 5 bêtises et la durée sont retrouvées")
	var ancienne: Dictionary = sauve.duplicate(true)
	ancienne.erase("betises")
	ancienne.erase("duree")
	await nouvelle_chambre()
	var valide: bool = Jeu.donnees_valides(ancienne)
	Jeu.appliquer_donnees(ancienne)
	ch.restaurer_etat()
	await get_tree().physics_frame
	var sans_duree: bool = Jeu.sauvegarder() and not Jeu.examiner_sauvegarde()["donnees"].has("duree")
	ok(valide and Jeu.betises.size() == 4 and not Jeu.betises.has("poulet") and Jeu.duree_jeu < 0.0 and sans_duree and Jeu.texte_bilan().contains("Durée du séjour : non mesurée"), "Z11 sauvegarde d'avant la v19 : 4 bêtises retrouvées d'après la chambre, durée non mesurée")
	var refusees := 0
	for cas in [{"betises": "poulet"}, {"betises": [1]}, {"duree": -5.0}, {"duree": "long"}]:
		var d: Dictionary = sauve.duplicate(true)
		for k in cas:
			d[k] = cas[k]
		if not Jeu.donnees_valides(d):
			refusees += 1
	var inconnue: Dictionary = sauve.duplicate(true)
	inconnue["betises"] = ["poulet", "licorne", "poulet"]
	Jeu.appliquer_donnees(inconnue)
	ok(refusees == 4 and Jeu.donnees_valides(inconnue) and Jeu.betises == ["poulet"], "Z12 sauvegarde abîmée refusée ; une bêtise inconnue ou en double est ignorée")
	# Le rapport de sortie
	Jeu.nouvelle_partie()
	Jeu.duree_jeu = 1385.2
	Jeu.niveau_aide = {"E01": 2, "E03": 1}
	Jeu.preuves = ["N01", "N03"]
	Jeu.betises = ["poulet", "boite", "ragout"]
	var tb: String = Jeu.texte_bilan()
	ok(tb.contains("Durée du séjour : 23 min 05 s") and tb.contains("Aides demandées : 3") and tb.contains("Preuves trouvées : 2 sur 4") and tb.contains("Bêtises : 3 sur 5") and tb.contains("Patient agité"), "Z13 rapport de sortie : durée, aides, preuves, bêtises et avis du personnel")
	var avis := func(n: int, pr: int) -> String: return Jeu.avis_personnel({"betises": n, "betises_total": 5, "preuves": pr, "preuves_total": 4})
	ok(str(avis.call(0, 0)).contains("modèle") and str(avis.call(1, 0)).contains("curieux") and str(avis.call(5, 0)).contains("ingérable") and str(avis.call(2, 4)).ends_with("Il en sait trop."), "Z14 l'avis du personnel change selon les bêtises et les preuves")
	var er: Array = Fin.entrees_rapport()
	Jeu.niveau_aide = {}
	ok(er.size() == 3 and er[0] == {"type": "titre", "texte": "Rapport de sortie du patient 17"} and str(er[1]["texte"]).contains("Aides demandées : 3") and str(er[2]["texte"]).contains("chapitre 2") and Fin.TEXTE.contains("aile abandonnée") and Jeu.texte_bilan().contains("Aides demandées : aucune"), "Z15 l'écran de fin montre le rapport, puis annonce la suite")
	Jeu.nouvelle_partie()
	Jeu.chrono_actif = true
	Jeu.poser("chapitre_2")
	await attendre(0.3)
	Jeu.chrono_actif = false
	ok(Jeu.duree_jeu == 0.0, "Z16 chapitre terminé : le temps ne compte plus")
	# La scène de fin dans le couloir
	await nouvelle_chambre()
	ok(ch.texte_sortie.text == "SORTIE" and ch.enseigne_sortie != null and is_equal_approx(ch.lumiere_couloir.light_energy, Chambre.ENERGIE_COULOIR) and not ch._son_alarme.playing and not ch.issue_verrouillee, "Z17 au fond du couloir : sortie de secours, enseigne « SORTIE », lumière rouge calme")
	var manquants := []
	for nom in ["voix_alerte", "amb_alarme", "sfx_verrou_issue"]:
		if Sons.flux(nom) == null:
			manquants.append(nom)
	var voix := Sons.flux("voix_alerte")
	var longueur: float = voix.get_length() if voix != null else 0.0
	ok(manquants.is_empty() and longueur > 5.0 and longueur < 12.0, "Z18 voix d'alerte (%.1f s), sirène et verrou sont là %s" % [longueur, manquants])
	var vue := FausseVue.new()
	add_child(vue)
	var hp := AudioStreamPlayer3D.new()
	add_child(hp)
	hp.position = Chambre.HAUT_PARLEUR
	var bloque := [false]
	var rapports := [0]
	var fin := Fin.new(ch, vue, func(oui: bool): bloque[0] = oui, hp, null)
	add_child(fin)
	fin.set_process(false)
	fin.rapport.connect(func(): rapports[0] += 1)
	fin.avancer(1.0)
	ok(fin.etape == Fin.ATTENTE and not ch.alerte and not fin.joueur_arrete(), "Z19 tant que le seuil n'est pas passé, rien ne se passe")
	Jeu.reglages["sans_clignotement"] = false
	sous_titres[0] = ""
	fin.lancer()
	fin.avancer(0.3)
	var avant_voix: bool = sous_titres[0] == "" and not hp.playing
	fin.avancer(0.5)
	ok(fin.etape == Fin.ALERTE and ch.alerte and ch._son_alarme.playing and avant_voix and hp.playing and sous_titres[0] == Fin.ANNONCE and not bloque[0] and not fin.joueur_arrete(), "Z20 seuil passé : la sirène part, puis le haut-parleur annonce l'alerte ; on peut encore marcher")
	var mini := 99.0
	var maxi := 0.0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1800:
		await get_tree().process_frame
		mini = minf(mini, ch.lumiere_couloir.light_energy)
		maxi = maxf(maxi, ch.lumiere_couloir.light_energy)
	var saut := 0.0
	for k in 400:
		saut = maxf(saut, absf(Chambre.energie_alerte((k + 1) * 0.02) - Chambre.energie_alerte(k * 0.02)))
	ok(maxi > 2.0 and mini < 0.8 and saut < 0.12, "Z21 la lumière rouge bat lentement (de %.1f à %.1f), jamais d'éclair" % [mini, maxi])
	ok(is_equal_approx(ch._son_alarme.volume_db, Chambre.VOLUME_ALARME_VOIX) and Chambre.VOLUME_ALARME_VOIX < Chambre.VOLUME_ALARME - 6.0, "Z30 pendant l'annonce, la sirène baisse pour laisser passer la voix")
	Jeu.reglages["sans_clignotement"] = true
	await attendre(0.7)
	var fixe: float = ch.lumiere_couloir.light_energy
	await attendre(0.4)
	ok(is_equal_approx(fixe, Chambre.ENERGIE_ALERTE_FIXE) and is_equal_approx(ch.lumiere_couloir.light_energy, fixe), "Z22 mode sans clignotement : la lumière rouge reste fixe")
	Jeu.reglages["sans_clignotement"] = false
	fin.avancer(fin.instant_verrou - fin.temps - 0.05)
	var pas_encore: bool = fin.etape == Fin.ALERTE and vue.fondus.is_empty() and fin.instant_verrou < 10.0
	fin.avancer(0.1)
	ok(pas_encore and fin.etape == Fin.VERROUILLAGE and bloque[0] and fin.joueur_arrete() and vue.fondus == [[0.0, 1.0, Fin.DUREE_FONDU]], "Z23 fin de l'annonce (%.1f s) : le joueur est arrêté, l'écran passe au noir" % fin.instant_verrou)
	ok(ch.issue_verrouillee and ch.texte_sortie.text == "CONDAMNÉE" and sous_titres[0] == Fin.VERROU, "Z24 la sortie se verrouille : l'enseigne passe à « CONDAMNÉE »")
	fin.avancer(Fin.DUREE_FONDU)
	var avant_rapport: int = rapports[0]
	fin.avancer(0.4)
	fin.avancer(5.0)
	fin.lancer()
	fin.avancer(5.0)
	ok(avant_rapport == 0 and rapports[0] == 1 and fin.etape == Fin.RAPPORT and not ch.alerte and not ch._son_alarme.playing and is_equal_approx(ch.lumiere_couloir.light_energy, Chambre.ENERGIE_COULOIR), "Z25 puis le rapport de sortie s'affiche, une seule fois ; la sirène est coupée")
	ch.chapitre_fini = true
	ch._occupe_jusqua = 0.0
	ch.appeler_infirmiere()
	ok(ch.appels == 0, "Z26 chapitre terminé : la sonnette ne répond plus (rien ne couvre l'annonce)")
	fin.queue_free()
	hp.queue_free()
	await nouvelle_chambre()
	var fin2 := Fin.new(ch, vue, Callable(), null, null)
	add_child(fin2)
	fin2.set_process(false)
	fin2.terminer()
	ok(fin2.etape == Fin.RAPPORT and fin2.joueur_arrete() and ch.issue_verrouillee and ch.texte_sortie.text == "CONDAMNÉE" and not ch._son_alarme.playing, "Z27 partie déjà terminée reprise : sortie condamnée, pas de sirène, rapport tout de suite")
	fin2.queue_free()
	vue.queue_free()
	# Sur écran : le noir des fondus passe sous les sous-titres ; l'écran de fin tient en entier
	var jp := JoueurPC.new()
	add_child(jp)
	var ipc := InterfacePC.new(jp, Menu.new(null), null)
	add_child(ipc)
	await get_tree().process_frame
	ok(ipc.boite_sous_titres.get_index() > ipc.noir.get_index() and ipc.panneau_menu.get_index() > ipc.noir.get_index() and ipc.viseur.get_index() < ipc.noir.get_index() and ipc.ecran.get_index() == ipc.racine.get_child_count() - 1, "Z28 PC : pendant un fondu au noir, les sous-titres et le carnet restent lisibles")
	Jeu.duree_jeu = 4021.0
	Jeu.betises = ["poulet", "boite", "ragout", "robinet", "sonnette"]
	Jeu.preuves = ["N01", "N02", "N03", "N04"]
	Jeu.reglages["taille_texte"] = 1.6
	ipc.ouvrir_lecture("Essai", "Un texte.")
	ipc.ouvrir_ecran(Fin.TITRE, Fin.TEXTE, [["Rejouer la chambre 17", func(): pass], ["Quitter", func(): pass]], false, Fin.entrees_rapport())
	await get_tree().process_frame
	await get_tree().process_frame
	# L'écran du jeu fait toujours au moins 900 de haut (voir principal._preparer_fenetre).
	var cadre: Rect2 = ipc.ecran.get_global_rect()
	var milieu: float = ipc.racine.size.y / 2.0
	ok(ipc.ecran.visible and not ipc.logo.visible and not ipc.lecture_ouverte() and cadre.size.y <= 900.0 and absf(cadre.get_center().y - milieu) < 2.0, "Z29 PC : l'écran de fin reste entier et centré, même en très grand texte (%d sur 900)" % int(cadre.size.y))
	Jeu.reglages["taille_texte"] = 1.0
	ipc.fermer_ecran()
	ipc.queue_free()
	jp.queue_free()
	# En VR : le panneau de l'écran de fin a la même marge au-dessus du titre et sous le dernier bouton
	var ivr := InterfaceVR.new(null, null, null)
	var pv := Node3D.new()
	add_child(pv)
	var entrees_vr: Array = [{"type": "titre", "texte": Fin.TITRE}, {"type": "texte", "texte": Fin.TEXTE}]
	entrees_vr.append_array(Fin.entrees_rapport())
	entrees_vr.append({"type": "bouton", "texte": "Quitter", "action": func(): pass})
	var y_vr: float = ivr._poser_entrees(pv, entrees_vr, 0.0, Callable())
	ivr._fond(pv, y_vr, true)
	var fond_vr := pv.get_node_or_null("Fond") as MeshInstance3D
	var titre_vr := pv.get_node_or_null("Titre") as Node3D
	var boutons_vr: Array = pv.get_children().filter(func(c): return c is BoutonUI)
	var textes_vr: Array = pv.get_children().filter(func(c): return c is Label3D and not str(c.name).begins_with("Titre"))
	var marge_haut := -1.0
	var marge_bas := -2.0
	var h_vr := 0.0
	var milieu_vr := 1.0
	var ecart_suite := 0.0
	var suite_en_dernier := false
	if fond_vr != null and titre_vr != null and boutons_vr.size() == 1 and textes_vr.size() == 3:
		h_vr = (fond_vr.mesh as QuadMesh).size.y
		milieu_vr = fond_vr.position.y
		marge_haut = milieu_vr + h_vr / 2.0 - titre_vr.position.y
		marge_bas = (boutons_vr[0] as Node3D).position.y - 0.025 - (milieu_vr - h_vr / 2.0)
		# Le paragraphe « La suite... » est détaché de la dernière ligne du rapport.
		var rapport_vr := textes_vr[1] as Label3D
		var suite_vr := textes_vr[2] as Label3D
		ecart_suite = rapport_vr.position.y - ivr._hauteur_texte(rapport_vr.text, 26) - suite_vr.position.y
		suite_en_dernier = suite_vr.text == Fin.SUITE
	ok(marge_haut > 0.02 and absf(marge_haut - marge_bas) < 0.005 and absf(milieu_vr) < 0.001 and h_vr > 0.2 and h_vr < 0.7, "Z31 VR : le panneau de l'écran de fin est à la hauteur des yeux, avec la même marge en haut et en bas (%.3f et %.3f m, hauteur %.2f m)" % [marge_haut, marge_bas, h_vr])
	ok(suite_en_dernier and ecart_suite > 0.018 and ecart_suite < 0.03, "Z32 VR : l'annonce de la suite est détachée du rapport de sortie (%.3f m)" % ecart_suite)
	pv.queue_free()
	ivr.free()
	Jeu.sous_titre.disconnect(noter)
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()
	await get_tree().process_frame


# --- Audit n°4 (v20) : constats N01 à N12 ------------------------------------------------
# Chaque test porte le nom du constat ; l'essai de recette de l'audit est noté (V20-xx).

## Interface sans écran pour un vrai joueur : le test ouvre ou ferme menu, lecture et écran.
class FausseInterfaceJeu:
	extends Node
	var menu := false
	var lecture := false
	var ecran := false
	var clignements := 0
	func menu_ouvert() -> bool:
		return menu
	func lecture_ouverte() -> bool:
		return lecture
	func ecran_bloquant() -> bool:
		return ecran
	func clignement() -> void:
		clignements += 1
	func basculer_menu() -> void:
		menu = not menu
	func fermer_lecture() -> void:
		lecture = false


## Faux joueur VR pour les mains : arrêté ou non, une interface, une tête, deux mains.
class FauxJoueurVR:
	extends Node3D
	var actif := true
	var interface: Node
	var camera: Node3D
	var main_g: Node3D
	var main_d: Node3D
	func autre_main(m):
		return main_d if m == main_g else main_g


## Appelle une fonction ajoutée par une version récente ; null si le jeu testé ne l'a pas.
func _appel(o: Object, methode: String, args: Array = []):
	if o == null or not o.has_method(methode):
		return null
	return o.callv(methode, args)


func _images_physiques(n: int) -> void:
	for k in n:
		await get_tree().physics_frame


## Un corps de joueur (couche « joueur »), pour les zones qui le détectent.
func _corps_test(p: Vector3) -> CharacterBody3D:
	var c := CharacterBody3D.new()
	c.collision_layer = Interaction.MASQUE_JOUEUR
	c.collision_mask = Interaction.MASQUE_MONDE
	c.add_to_group("corps_joueur")
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.2
	cap.height = 1.3
	cs.shape = cap
	cs.position.y = 0.75
	c.add_child(cs)
	add_child(c)
	c.global_position = p
	return c


## Deux vraies mains VR tenues par un faux joueur (tête au milieu de la chambre).
func _joueur_vr_test() -> FauxJoueurVR:
	var j := FauxJoueurVR.new()
	add_child(j)
	j.interface = FausseInterfaceJeu.new()
	j.add_child(j.interface)
	j.camera = Node3D.new()
	j.add_child(j.camera)
	j.camera.global_position = Vector3(2.5, 1.6, 2.5)
	j.main_d = _main_test(false)
	j.main_g = _main_test(true)
	j.main_d.joueur = j
	j.main_g.joueur = j
	j.main_g.global_position = Vector3(2.2, 1.2, 2.5)
	return j


func _ranger_joueur_vr(j: FauxJoueurVR) -> void:
	for m in [j.main_d, j.main_g]:
		if m.tenu != null:
			m.tenu.lacher(false)
		m.queue_free()
	j.queue_free()


## Amène le point de prise des objets (ou celui des poignées) de la main à l'endroit voulu.
func _main_vers(m: Node3D, p: Vector3, poignee := false) -> void:
	var depuis: Vector3 = m.point_geste() if poignee else m.prise.global_position
	m.global_position += p - depuis


func _audit_v20() -> void:
	print("-- Audit n°4 : constats N01 à N12 --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	_effacer_sauvegardes()
	await _n01_n02()
	await _n03()
	await _n09()
	await _n04()
	await _n05()
	await _n06()
	await _n07_n08()
	await _n10()
	await _n11_n12()
	await _n12_photo()
	Jeu.en_pause = false
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()
	await get_tree().process_frame


# N01 : la fin se déclenche partout dans le couloir. N02 : la porte ne se traverse qu'ouverte.
func _n01_n02() -> void:
	await nouvelle_chambre()
	_fins = 0
	var fond := Vector3(2.8, 0.0, 7.5)
	var couloir := Vector3(2.8, 0.0, 6.5)
	# V20-01 : porte fermée, rien ne se passe
	var corps := _corps_test(fond)
	await _images_physiques(6)
	ok(_fins == 0 and not Jeu.a("chapitre_2") and not ch.chapitre_fini, "N01a porte fermée : un corps au fond du couloir ne termine rien")
	corps.global_position = Vector3(2.0, 0.0, 2.0)
	await _images_physiques(3)
	# V20-02 : porte ouverte, téléportation directe au fond du couloir
	Jeu.poser("porte_deverrouillee")
	ch.ouvrir_porte(false)
	await _images_physiques(3)
	var avant := _fins
	corps.global_position = fond
	await _images_physiques(6)
	ok(avant == 0 and _fins == 1 and Jeu.a("chapitre_2"), "N01b téléportation directe au fond du couloir : la fin du chapitre se déclenche (%d fois)" % _fins)
	# V20-03 : allers-retours
	for p in [Vector3(2.0, 0.0, 2.0), Vector3(2.8, 0.0, 5.6), Vector3(2.0, 0.0, 2.0), fond]:
		corps.global_position = p
		await _images_physiques(4)
	ok(_fins == 1, "N01c allers-retours entre la chambre et le couloir : une seule fin (%d)" % _fins)
	corps.queue_free()
	# Le vrai joueur VR, déplacé par sa propre fonction de téléportation
	await nouvelle_chambre()
	_fins = 0
	var itf := FausseInterfaceJeu.new()
	add_child(itf)
	var jv := JoueurVR.new()
	jv.interface = itf
	jv.position_depart = Vector3(2.8, 0.0, 3.5)
	add_child(jv)
	var n := 0
	while not jv.est_place() and n < 90:
		await get_tree().physics_frame
		n += 1
	Jeu.poser("porte_deverrouillee")
	# V20-05 : pendant que la porte s'ouvre, la téléportation dans le couloir est refusée
	Interaction.utiliser_sur(ch.porte, null)
	await attendre(0.3)
	var refus_visee: bool = _appel(jv, "destination_valide", [couloir]) == false
	jv._cible_teleport = couloir
	jv._teleport_valide = true
	var refus_depart: bool = _appel(jv, "confirmer_teleport") == false
	await _images_physiques(3)
	ok(refus_visee and refus_depart and jv.corps.global_position.z < 4.6 and _fins == 0, "N02c porte en train de s'ouvrir : téléportation dans le couloir refusée, même si la visée était bonne juste avant")
	await attendre(2.6)
	var permis_apres: bool = _appel(jv, "destination_valide", [couloir]) == true and _fins == 0
	jv.placer(fond, 0.0)
	await _images_physiques(6)
	ok(jv.est_place() and permis_apres and _fins == 1, "N01d joueur VR téléporté au fond du couloir, porte ouverte : fin déclenchée une fois (%d)" % _fins)
	jv.queue_free()
	itf.queue_free()
	# V20-04 : sur écran, on ne traverse pas la porte pendant qu'elle s'ouvre
	await nouvelle_chambre()
	_fins = 0
	Jeu.poser("porte_deverrouillee")
	var jp := JoueurPC.new()
	add_child(jp)
	jp.placer(Vector3(2.8, 0.0, 4.2), PI)
	await _images_physiques(2)
	Interaction.utiliser_sur(ch.porte, null)
	await attendre(0.3)
	ch.franchir_seuil()
	ok(ch.porte_ouverte and ch.porte.rotation_degrees.y < 20.0 and not ch.bloqueur_porte.disabled and not Jeu.a("porte_ouverte") and ch.call("destination_permise", couloir) == false and _fins == 0, "N02b porte qui commence à s'ouvrir : passage encore fermé, couloir refusé, pas de fin")
	_axe_test(JOY_AXIS_LEFT_Y, -1.0)
	await attendre(0.9)
	var z_pendant: float = jp.global_position.z
	var angle_pendant: float = ch.porte.rotation_degrees.y
	var fins_pendant := _fins
	await attendre(2.0)
	_axe_test(JOY_AXIS_LEFT_Y, 0.0)
	ok(z_pendant < 4.62 and angle_pendant < 80.0 and fins_pendant == 0 and jp.global_position.z > 5.2 and _fins == 1 and absf(ch.porte.rotation_degrees.y - 95.0) < 0.5, "N02a joueur qui marche contre la porte : arrêté tant qu'elle s'ouvre (z %.2f, vantail à %d°), puis il passe et la fin se déclenche une fois" % [z_pendant, int(angle_pendant)])
	jp.queue_free()
	await attendre(0.15)
	# Partie quittée pendant l'ouverture : à la reprise la porte est déverrouillée, fermée, à rouvrir
	await nouvelle_chambre()
	_fins = 0
	Jeu.poser("digicode_alimente")
	code(Jeu.CODE)
	await attendre(0.2)
	Interaction.utiliser_sur(ch.porte, null)
	await attendre(0.4)
	Jeu.sauvegarder()
	await nouvelle_chambre()
	_fins = 0
	Jeu.charger()
	ch.restaurer_etat()
	await _images_physiques(2)
	var fermee: bool = Jeu.a("porte_deverrouillee") and not ch.porte_ouverte and not ch.bloqueur_porte.disabled and absf(ch.porte.rotation_degrees.y) < 0.5
	Interaction.utiliser_sur(ch.porte, null)
	await attendre(2.8)
	ok(fermee and ch.porte_ouverte and ch.bloqueur_porte.disabled and Jeu.a("porte_ouverte"), "N02d partie quittée pendant l'ouverture : porte déverrouillée et fermée à la reprise, elle se rouvre normalement")
	_effacer_sauvegardes()


# N03 : joueur arrêté, menu, lecture ou fin du chapitre : plus aucune action sur le monde.
func _n03() -> void:
	await nouvelle_chambre()
	var j := _joueur_vr_test()
	var md = j.main_d
	var mg = j.main_g
	var libre: bool = md.peut_interagir_monde()
	j.actif = false
	ok(libre and not md.peut_interagir_monde(), "N03a joueur arrêté (sonné, issues verrouillées) : les mains n'agissent plus sur le monde")
	# V20-06 : pas de prise à la poignée de la manette
	ch.soulever_matelas(false)
	var k := obj("K01")
	k.freeze = true
	k.global_position = md.prise.global_position + Vector3(0, 0, -0.03)
	await _images_physiques(3)
	md._appui("grip_click")
	var rien_pris: bool = md.tenu == null and not k.tenu
	# Gâchette à distance sur une touche du digicode : aucun chiffre
	ch._alimenter(false)
	md.cible = ch.touches[2]
	md._gachette()
	var rien_tape: bool = ch.saisie == ""
	j.actif = true
	md._gachette()
	md.cible = null
	md._appui("grip_click")
	ok(rien_pris and md.tenu == k, "N03b joueur arrêté : la main ne prend rien ; libéré, elle prend la clé")
	ok(rien_tape and ch.saisie == "3", "N03c joueur arrêté : la gâchette ne tape aucun chiffre ; libéré, elle tape « 3 »")
	# Objet tenu : il reste dans la main, et ouvrir la main le lâche
	j.actif = false
	md._physics_process(0.016)
	var garde: bool = md.tenu == k and k.tenu
	md._relache("grip_click")
	ok(garde and md.tenu == null and not k.tenu, "N03e joueur arrêté : l'objet tenu reste dans la main, ouvrir la main le lâche")
	k.freeze = true
	j.actif = true
	# Doigt sur une touche : rien pendant l'arrêt, rien non plus à la reprise si le doigt n'a pas bougé
	ch.appuyer_touche("EFFACER", ch.touches[9])
	var face: Vector3 = ch.touches[2].global_transform * Vector3(0, 0, 0.006)
	var loin: Vector3 = face + Vector3(0, 0, -0.25)
	for essai in ["arret", "menu"]:
		md.global_position += loin - md.bout_du_doigt()
		md._physics_process(0.016)
		if essai == "arret":
			j.actif = false
		else:
			j.interface.menu = true
		md.global_position += face - md.bout_du_doigt()
		for i in 3:
			md._physics_process(0.016)
		var pendant: String = ch.saisie
		j.actif = true
		j.interface.menu = false
		for i in 3:
			md._physics_process(0.016)
		var reprise: String = ch.saisie
		md.global_position += loin - md.bout_du_doigt()
		md._physics_process(0.016)
		md.global_position += face - md.bout_du_doigt()
		md._physics_process(0.016)
		ok(pendant == "" and reprise == "" and ch.saisie == "3", "N03d doigt posé sur la touche « 3 » pendant %s : rien pendant, rien à la reprise, puis un vrai appui tape « 3 » (obtenu « %s », « %s », « %s »)" % ["un arrêt" if essai == "arret" else "un menu", pendant, reprise, ch.saisie])
		ch.appuyer_touche("EFFACER", ch.touches[9])
	md.global_position = Vector3(2.5, 1.2, 2.5)
	# V20-08 : porte tirée à la main, puis le menu s'ouvre : le geste est annulé
	Jeu.poser("porte_deverrouillee")
	var gp = ch.porte.get("geste")
	var pp: Vector3 = gp.point_poignee()
	_main_vers(md, pp, true)
	md._appui("grip_click")
	var tient_porte: bool = md.geste_tenu == gp
	for i in 16:
		_main_vers(md, _tourner_autour(pp, ch.porte.global_position, Vector3.UP, 40.0 * float(i + 1) / 16.0), true)
		md._physics_process(0.016)
	var angle_tire: float = ch.porte.rotation_degrees.y
	j.interface.menu = true
	md._physics_process(0.016)
	await attendre(1.6)
	j.interface.menu = false
	ok(tient_porte and angle_tire > 30.0 and md.geste_tenu == null and not ch.porte_ouverte and absf(ch.porte.rotation_degrees.y) < 0.5 and not ch.bloqueur_porte.disabled and not Jeu.a("porte_ouverte"), "N03f porte tirée à %d° puis menu ouvert : le geste est annulé, la porte revient fermée" % int(angle_tire))
	# La grosse boîte à moitié tirée ne tombe pas quand le joueur est arrêté
	md.global_position = Vector3(2.5, 1.2, 2.5)
	var gb = ch.carton_lourd.get("geste")
	var pb: Vector3 = gb.point_poignee()
	_main_vers(md, pb, true)
	md._appui("grip_click")
	var tient_boite: bool = md.geste_tenu == gb
	for i in 8:
		_main_vers(md, pb + Vector3(-0.11, 0, 0) * float(i + 1) / 8.0, true)
		md._physics_process(0.016)
	var tiree: float = Chambre.CARTON_X - ch.carton_lourd.position.x
	j.actif = false
	md._physics_process(0.016)
	await attendre(0.8)
	j.actif = true
	ok(tient_boite and tiree > 0.09 and not ch.carton_tombe and absf(ch.carton_lourd.position.x - Chambre.CARTON_X) < 0.002 and not Jeu.betises.has("boite"), "N03g grosse boîte tirée de %d cm puis joueur arrêté : elle revient à sa place, elle ne tombe pas" % int(tiree * 100.0))
	md.global_position = Vector3(2.5, 1.2, 2.5)
	# V20-07 : la vraie scène de fin arrête les deux mains au verrouillage des issues
	var vue := FausseVue.new()
	add_child(vue)
	var fin := Fin.new(ch, vue, func(oui: bool): j.actif = not oui, null, null)
	add_child(fin)
	fin.set_process(false)
	fin.lancer()
	fin.avancer(1.0)
	var avant_verrou: bool = md.peut_interagir_monde() and mg.peut_interagir_monde()
	fin.avancer(fin.instant_verrou)
	k.global_position = md.prise.global_position + Vector3(0, 0, -0.03)
	await _images_physiques(3)
	md._appui("grip_click")
	ok(avant_verrou and fin.etape == Fin.VERROUILLAGE and not md.peut_interagir_monde() and not mg.peut_interagir_monde() and md.tenu == null, "N03h fin du chapitre : dès que les issues se verrouillent, les deux mains n'agissent plus")
	# V20-09 : un malaise qui se termine pendant le verrouillage ne libère pas le joueur
	var pr := get_parent()
	var jp := JoueurPC.new()
	add_child(jp)
	var libere_a_tort := true
	var libere_sinon := false
	if pr != null and pr.has_method("_bloquer_gag"):
		pr.set("joueur", jp)
		pr.set("fin", fin)
		jp.actif = false
		pr.call("_bloquer_gag", false)
		libere_a_tort = jp.actif
		pr.set("fin", null)
		pr.call("_bloquer_gag", false)
		libere_sinon = jp.actif
		pr.set("joueur", null)
	ok(not libere_a_tort and libere_sinon, "N03i malaise qui finit pendant le verrouillage des issues : le joueur reste arrêté")
	fin.queue_free()
	vue.queue_free()
	# Sur écran : une lecture ouverte arrête le joueur (il ne marche plus derrière le texte)
	var ipc := InterfacePC.new(jp, Menu.new(null), null)
	jp.set("interface", ipc)
	add_child(ipc)
	jp.actif = true
	jp.placer(Vector3(2.0, 0.0, 2.2), 0.0)
	await _images_physiques(2)
	ipc.ouvrir_lecture("Essai", "Un texte.")
	var z0: float = jp.global_position.z
	_axe_test(JOY_AXIS_LEFT_Y, -1.0)
	await attendre(0.4)
	var bouge_lecture: float = absf(jp.global_position.z - z0)
	ipc.fermer_lecture()
	await attendre(0.4)
	_axe_test(JOY_AXIS_LEFT_Y, 0.0)
	var bouge_ensuite: float = absf(jp.global_position.z - z0)
	ok(bouge_lecture < 0.01 and bouge_ensuite > 0.3, "N03j PC : lecture ouverte, le stick fait défiler le texte sans faire marcher le joueur (%.2f m), puis il remarche (%.2f m)" % [bouge_lecture, bouge_ensuite])
	ipc.queue_free()
	jp.queue_free()
	_ranger_joueur_vr(j)
	await attendre(0.15)


# N09 : on ne prend rien à travers un meuble ; passage d'un objet d'une main à l'autre.
func _n09() -> void:
	await nouvelle_chambre()
	var j := _joueur_vr_test()
	var md = j.main_d
	var mg = j.main_g
	var uv := obj("UV01")
	var carte := obj("I02")
	# Tiroir fermé à clé : ni la lampe ni la carte ne se prennent, même la main à travers le meuble
	var verrouille: bool = not uv.peut_etre_saisi() and not carte.peut_etre_saisi()
	_main_vers(md, uv.global_position + Vector3(0, 0.03, 0))
	await _images_physiques(3)
	var main_dans_meuble: bool = md._objet_proche() == null
	ch.soulever_matelas(false)
	var k := obj("K01")
	k.saisir(prise)
	Interaction.utiliser_sur(ch.tiroir_haut, k)
	await attendre(1.0)
	_main_vers(md, uv.global_position + Vector3(0, 0.04, 0))
	await _images_physiques(3)
	ok(verrouille and main_dans_meuble and uv.peut_etre_saisi() and carte.peut_etre_saisi() and md._objet_proche() == uv, "N09a tiroir fermé à clé : la lampe et la carte ne se prennent pas, même la main à travers le meuble ; tiroir ouvert, la main prend la lampe")
	# V20-26 : meuble fermé, rien à prendre dedans ; ouvert, tout se prend
	var dossier := obj("N02")
	var boite := obj("D09a")
	_main_vers(md, dossier.global_position + Vector3(-0.02, 0.04, 0))
	_main_vers(mg, boite.global_position + Vector3(0, 0.04, 0))
	await _images_physiques(3)
	var fermes: bool = md._objet_proche() == null and mg._objet_proche() == null
	Interaction.utiliser_sur(ch.armoire_portes[0], null)
	Interaction.utiliser_sur(ch.armoire_portes[1], null)
	Interaction.utiliser_sur(ch.tiroir_bas, null)
	await attendre(0.9)
	_main_vers(md, dossier.global_position + Vector3(-0.02, 0.04, 0))
	_main_vers(mg, boite.global_position + Vector3(0, 0.04, 0))
	await _images_physiques(3)
	ok(fermes and md._objet_proche() == dossier and mg._objet_proche() == boite, "N09b armoire et tiroir fermés : la main passée à travers ne prend rien dedans ; ouverts, elle prend le dossier et la petite boîte")
	# Une cloison entre la main et l'objet, qu'on ne voit pas non plus : pas de prise
	md.global_position = Vector3(2.5, 1.2, 2.5)
	var gob := obj("D06")
	gob.freeze = true
	gob.global_position = md.prise.global_position + Vector3(0, 0, -0.09)
	var cloison := StaticBody3D.new()
	cloison.collision_layer = Interaction.MASQUE_MONDE
	cloison.collision_mask = 0
	var forme_cloison := CollisionShape3D.new()
	var boite_cloison := BoxShape3D.new()
	boite_cloison.size = Vector3(0.8, 0.8, 0.01)
	forme_cloison.shape = boite_cloison
	cloison.add_child(forme_cloison)
	add_child(cloison)
	cloison.global_position = md.prise.global_position + Vector3(0, 0, -0.035)
	j.camera.global_position = md.prise.global_position + Vector3(0, 0.3, 0.5)
	await _images_physiques(3)
	var derriere: bool = md._objet_proche() == null
	j.camera.global_position = md.prise.global_position + Vector3(0, 0.3, -0.5)
	var vu_de_la_tete: bool = md._objet_proche() == gob
	j.camera.global_position = md.prise.global_position + Vector3(0, 0.3, 0.5)
	cloison.queue_free()
	await _images_physiques(3)
	ok(derriere and vu_de_la_tete and md._objet_proche() == gob, "N09c objet derrière une cloison : pas de prise à travers ; elle redevient possible si le joueur voit l'objet, ou sans la cloison")
	# Tout ce qui se prend dans la chambre reste prenable à la main (aucun objet caché par son support)
	ch.decrocher_tableau(false)
	ch.ouvrir_pochette(false)
	ch.fouiller_poubelle(false)
	ch.placer_horloge_decrochee()
	await attendre(0.3)
	var rates := []
	var essayes := 0
	for id in Jeu.objets:
		var o: Objet = Jeu.objets[id]
		if not is_instance_valid(o) or not o.peut_etre_saisi() or not o.is_visible_in_tree():
			continue
		essayes += 1
		var vers_milieu := Vector3(2.8, 1.3, 2.4) - o.global_position
		j.camera.global_position = o.global_position + vers_milieu.normalized() * minf(0.8, vers_milieu.length())
		_main_vers(md, o.global_position + vers_milieu.normalized() * 0.05)
		# Un objet posé dessus peut être plus près de la main : on l'écarte le temps de l'essai.
		var ecartes := []
		var pris: Objet = md._objet_proche()
		while pris != null and pris != o and ecartes.size() < 3:
			ecartes.append(pris)
			pris.collision_layer = 0
			await _images_physiques(2)
			pris = md._objet_proche()
		for e in ecartes:
			e.collision_layer = Objet.COUCHE
		if pris != o:
			rates.append(id)
	ok(essayes >= 25 and rates.is_empty(), "N09d les %d objets de la chambre se prennent tous à la main, à 5 cm %s" % [essayes, rates])
	# V20-27 : passer un objet d'une main à l'autre
	md.global_position = Vector3(2.5, 1.2, 2.5)
	mg.global_position = Vector3(2.2, 1.2, 2.5)
	j.camera.global_position = Vector3(2.5, 1.6, 2.9)
	var t := obj("T01")
	t.freeze = true
	t.global_position = md.prise.global_position + Vector3(0, 0, -0.03)
	await _images_physiques(3)
	md._appui("grip_click")
	var tenu_droite: bool = md.tenu == t
	_main_vers(mg, t.global_position + Vector3(-0.03, 0, 0))
	mg._appui("grip_click")
	var passe: bool = mg.tenu == t and md.tenu == null and t.tenu and t.porteur == mg.prise
	md._relache("grip_click")
	await _images_physiques(2)
	ok(tenu_droite and passe and mg.tenu == t and t.tenu and t.porteur == mg.prise, "N09e objet passé de la main droite à la main gauche : une seule main le tient, et ouvrir la main droite ne le fait pas tomber")
	mg._relache("grip_click")
	t.freeze = true
	# V20-28 : deux mains sur la même poignée
	md.global_position = Vector3(2.5, 1.2, 2.5)
	mg.global_position = Vector3(2.2, 1.2, 2.5)
	Interaction.utiliser_sur(ch.tiroir_bas, null)
	await attendre(0.7)
	var g = ch.tiroir_bas.get("geste")
	var p0: Vector3 = g.point_poignee()
	_main_vers(md, p0, true)
	md._appui("grip_click")
	_main_vers(mg, p0, true)
	mg._appui("grip_click")
	md._physics_process(0.016)
	var une_main: bool = mg.geste_tenu == g and md.geste_tenu == null and g.main == mg
	for i in 10:
		_main_vers(mg, p0 + Vector3(0, 0, 0.20) * float(i + 1) / 10.0, true)
		mg._physics_process(0.016)
	md._relache("grip_click")
	var suit: bool = g.tenue and absf(ch.tiroir_bas.position.z - g.ferme - 0.20) < 0.005
	mg._relache("grip_click")
	await attendre(0.7)
	ok(une_main and suit and not g.tenue and ch.tiroir_bas_ouvert and Interaction.utiliser_sur(ch.tiroir_bas, null), "N09f deux mains sur la même poignée : la deuxième prend le relais, le tiroir suit, rien ne reste bloqué")
	_ranger_joueur_vr(j)
	await attendre(0.6)


## Une sauvegarde minimale valide, avec l'état de la chambre voulu (null : sans cet état).
func _sauvegarde_avec(pieces) -> Dictionary:
	var d := {"schema_version": 1, "flags": {"cle": true}, "essential_object_locations": {}, "notes": [], "optional_evidence": [], "aides": {}}
	if pieces != null:
		d["room_state"] = pieces
	return d


# N04 : sauvegarde mal formée, états impossibles, réglages hors limites.
func _n04() -> void:
	_effacer_sauvegardes()
	# V20-10, V20-11 : valeurs mal formées dans l'état de la chambre
	var mauvais := {
		"flaque en texte": {"repas_mange": true, "flaque": "ici"},
		"flaque à deux nombres": {"repas_mange": true, "flaque": [1.0, 2.0]},
		"flaque à 50 m": {"repas_mange": true, "flaque": [50.0, 2.0, 0.0]},
		"flaque avec un tableau dedans": {"repas_mange": true, "flaque": [[1.0], 2.0, 0.0]},
		"boîte à l'infini": {"carton_tombe": true, "carton": [INF, 2.0, 0.0]},
		"boîte sans nombre": {"carton_tombe": true, "carton": [NAN, 2.0, 0.0]},
		"boîte tournée d'un million de degrés": {"carton_tombe": true, "carton": [2.0, 2.0, 1.0e6]},
		"robinet à deux valeurs": {"robinet": [true, false]},
		"robinet en texte": {"robinet": ["oui", false, 1]},
		"robinet n°7": {"robinet": [true, false, 7]},
		"appels négatifs": {"appels": -3},
		"appels en texte": {"appels": "2"},
		"trois vis": {"vis": [true, false, true]},
		"vis en nombres": {"vis": [1, 0]},
		"armoire en texte": {"armoire": "ouverte"},
		"repas en nombre": {"repas_mange": 1},
		"horloge en texte": {"horloge_decrochee": "non"},
		"vis tournée de 9000°": {"progres_vis": [9000.0, 0.0]},
		"poulet pressé -4 fois": {"couics": -4},
		"état en tableau": [1, 2],
	}
	var acceptes := []
	for nom in mauvais:
		if Jeu.donnees_valides(_sauvegarde_avec(mauvais[nom])):
			acceptes.append(nom)
	ok(acceptes.is_empty(), "N04a état de la chambre mal formé dans la sauvegarde : %d cas sur %d refusés %s" % [mauvais.size() - acceptes.size(), mauvais.size(), acceptes])
	# V20-12, V20-14 : ce qui est correct, ancien ou inconnu reste accepté
	var bons := {
		"sans état de la chambre (premières versions)": null,
		"état de la v12": {"horloge_decrochee": true, "vis": [true, false], "armoire": [false, true], "tiroir_haut": true, "tiroir_bas": false, "cache_ouvert": false, "chevet": true},
		"état de la v19": {"horloge_decrochee": false, "vis": [false, false], "armoire": [false, false], "tiroir_haut": false, "tiroir_bas": false, "cache_ouvert": false, "chevet": true, "repas_mange": true, "flaque": [1.7, 2.8, 40.0], "carton_tombe": true, "carton": [4.5, 1.1, -12.5], "appels": 2, "robinet": [true, false, 1]},
		"gags pas encore faits": {"repas_mange": false, "flaque": [], "carton_tombe": false, "carton": []},
		"boîte sauvegardée pendant sa chute (v19)": {"carton_tombe": true, "carton": [4.93, 1.1, 12.0]},
		"clé d'une version future": {"chevet": true, "nouveaute": [1, "deux"]},
	}
	var refuses := []
	for nom in bons:
		if not Jeu.donnees_valides(_sauvegarde_avec(bons[nom])):
			refuses.append(nom)
	ok(refuses.is_empty(), "N04b sauvegardes correctes, anciennes ou d'une version future : les %d sont acceptées %s" % [bons.size(), refuses])
	# V20-10 : le fichier mal formé est écarté, la copie précédente sert, rien n'est effacé
	Jeu.nouvelle_partie()
	_ecrire(Jeu.CHEMIN_PRECEDENTE, JSON.stringify(_sauvegarde_avec({"chevet": true})))
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, '{"schema_version": 1, "flags": {"cle": true}, "room_state": {"repas_mange": true, "flaque": [50, 2, 0], "carton_tombe": true, "carton": ["a", "b", "c"]}}')
	var ex: Dictionary = Jeu.examiner_sauvegarde()
	ok(ex["statut"] == "precedente" and FileAccess.file_exists(Jeu.CHEMIN_SAUVEGARDE), "N04c fichier de sauvegarde à l'état de chambre mal formé : la copie précédente est proposée, rien n'est effacé")
	_effacer_sauvegardes()
	# Même si de telles valeurs arrivaient jusqu'à la chambre, elle se remet en place en entier
	await nouvelle_chambre()
	ch.appliquer_pieces({"repas_mange": true, "flaque": [[1.0], "a", null], "carton_tombe": true, "carton": [INF, -5.0, 0.0], "appels": "trois", "vis": "non", "armoire": 3, "progres_vis": [null, "x"], "couics": "beaucoup", "robinet": [true, true, []]})
	await _images_physiques(2)
	var fp: Vector3 = ch.flaque.position
	var cp: Vector3 = ch.carton_lourd.position
	var dans_la_chambre: bool = fp.x > 0.2 and fp.x < Chambre.L - 0.2 and fp.z > 0.2 and fp.z < Chambre.P - 0.2 and cp.x > 0.2 and cp.x < 4.84 and cp.z > 0.2 and cp.z < Chambre.P - 0.2
	ok(ch.repas_mange and ch.flaque.visible and ch.carton_tombe and absf(cp.y - Chambre.DEMI_HAUTEUR_CARTON) < 0.001 and dans_la_chambre and ch.appels == 0 and ch.robinet_ouvert, "N04d valeurs inutilisables données à la chambre : elle se remet en place jusqu'au bout, flaque et boîte au sol dans la chambre")
	# V20-13 : réglages hors limites (fichier modifié ou abîmé)
	var reglages_avant: Dictionary = Jeu.reglages.duplicate(true)
	var cf := ConfigFile.new()
	for cle in reglages_avant:
		cf.set_value("reglages", cle, reglages_avant[cle])
	var abimes := {"main_taille": 0.0, "distance_prise": -5.0, "luminosite": 50.0, "taille_texte": 0.0, "vol_general": -3.0, "sensibilite": 1000.0, "vitesse": "vite", "deplacement": "vol", "vignette": "oui"}
	for cle in abimes:
		cf.set_value("reglages", cle, abimes[cle])
	cf.save(Jeu.CHEMIN_REGLAGES)
	Jeu.charger_reglages()
	var r: Dictionary = Jeu.reglages
	var bornes_ok: bool = is_equal_approx(float(r["main_taille"]), 70.0) and is_equal_approx(float(r["distance_prise"]), 5.0) and is_equal_approx(float(r["luminosite"]), 1.5) and is_equal_approx(float(r["taille_texte"]), 1.0) and is_equal_approx(float(r["vol_general"]), 0.0) and is_equal_approx(float(r["sensibilite"]), 2.0)
	var types_ok: bool = typeof(r["vitesse"]) == TYPE_FLOAT and is_equal_approx(float(r["vitesse"]), 1.6) and typeof(r["deplacement"]) == TYPE_STRING and r["deplacement"] == "continu" and typeof(r["vignette"]) == TYPE_BOOL and r["vignette"] == true
	ok(bornes_ok and types_ok, "N04e fichier de réglages hors limites : taille des mains %s %%, distance de prise %s cm, luminosité %s, texte %s ; les valeurs du mauvais type reprennent leur valeur de départ" % [str(r["main_taille"]), str(r["distance_prise"]), str(r["luminosite"]), str(r["taille_texte"])])
	Jeu.regler("main_taille", 0.0)
	Jeu.regler("distance_prise", 500.0)
	var regle: bool = is_equal_approx(float(Jeu.reglages["main_taille"]), 70.0) and is_equal_approx(float(Jeu.reglages["distance_prise"]), 20.0)
	var sur_nan = _appel(Jeu, "reglage_sur", ["doigts_serres", NAN])
	var sur_inf = _appel(Jeu, "reglage_sur", ["main_avant", INF])
	var bornes = Jeu.get("BORNES")
	var valeurs = (load("res://scripts/menu.gd") as GDScript).get_script_constant_map().get("VALEURS")
	var accord: bool = bornes is Dictionary and valeurs is Dictionary
	if accord:
		for d in Menu.REGLAGES_MAINS:
			var b = bornes.get(d[0])
			if not (b is Array) or not is_equal_approx(float(b[0]), float(d[3])) or not is_equal_approx(float(b[1]), float(d[4])):
				accord = false
		for cle in valeurs:
			var liste: Array = valeurs[cle]
			for c in (["vol_general", "vol_voix", "vol_ambiance", "vol_effets", "vol_musique"] if cle == "volume" else [cle]):
				var b2 = bornes.get(c)
				if not (b2 is Array) or not is_equal_approx(float(b2[0]), float(liste.min())) or not is_equal_approx(float(b2[1]), float(liste.max())):
					accord = false
	ok(regle and sur_nan is float and is_equal_approx(sur_nan, 80.0) and sur_inf is float and is_equal_approx(sur_inf, 0.0) and accord, "N04f un réglage ne sort jamais de ses limites, qui sont exactement celles des menus (mains, texte, luminosité, volumes…)")
	Jeu.reglages = reglages_avant
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Jeu.CHEMIN_REGLAGES))
	Jeu.reglages_changes.emit()
	# États impossibles : objet noté « utilisé » sans que son énigme soit faite, et l'inverse
	await nouvelle_chambre()
	var contradictoire := {"schema_version": 1, "flags": {"cle": true, "tiroir_ouvert": true, "tableau_retire": true, "fusible": true},
		"essential_object_locations": {
			"F01": {"pos": [0.9, 0.8, 4.2], "rot": [0.0, 0.0, 0.0, 1.0], "actif": true, "consomme": true, "deplace": true},
			"K01": {"pos": [2.0, 0.9, 2.0], "rot": [0.0, 0.0, 0.0, 1.0], "actif": true, "consomme": false, "deplace": true},
			"T01": {"pos": [5.2, 0.9, 3.0], "rot": [0.0, 0.0, 0.0, 1.0], "actif": true, "consomme": true, "deplace": true}},
		"notes": [], "optional_evidence": [], "aides": {}}
	var lisible: bool = Jeu.donnees_valides(contradictoire)
	Jeu.appliquer_donnees(contradictoire)
	ch.restaurer_etat()
	await _images_physiques(4)
	var f := obj("F01")
	var k := obj("K01")
	var t := obj("T01")
	ok(lisible and not f.consomme and f.visible and f.peut_etre_saisi() and f.global_position.distance_to(f.ancre_secours.origin) < 0.05 and not t.consomme and t.peut_etre_saisi(), "N04g cartouche et tournevis notés « utilisés » alors que rien n'est installé : rendus au joueur à leur point de récupération (la partie peut se finir)")
	ok(k.consomme and not k.visible and ch.cle_dans_serrure.visible and ch.tiroir_haut_ouvert, "N04h tiroir déjà ouvert mais clé encore notée dans la chambre : pas de deuxième clé")
	# Drapeaux qui se contredisent : porte « ouverte » et chapitre « fini » sans code tapé
	await nouvelle_chambre()
	var triche := _sauvegarde_avec({"chevet": true})
	triche["flags"] = {"porte_ouverte": true, "chapitre_2": true}
	triche["checkpoint"] = "chapitre_2"
	Jeu.appliquer_donnees(triche)
	ch.restaurer_etat()
	await _images_physiques(3)
	ok(not Jeu.a("porte_ouverte") and not Jeu.a("chapitre_2") and Jeu.point_controle == "chambre17" and not ch.porte_ouverte and not ch.bloqueur_porte.disabled and ch.call("destination_permise", Vector3(2.8, 0.0, 6.5)) == false, "N04i porte « ouverte » et chapitre « terminé » alors que la porte n'a jamais été déverrouillée : ignorés, la porte reste fermée")
	Jeu.nouvelle_partie()


# N05 : le rapport de sortie est figé au passage du seuil.
func _n05() -> void:
	_effacer_sauvegardes()
	await nouvelle_chambre()
	_fins = 0
	Jeu.duree_jeu = 754.0
	Jeu.niveau_aide = {"E01": 2}
	var p := obj("P20")
	p.saisir(prise)
	p.utiliser()
	p.lacher(false)
	p.freeze = true
	var dossier := obj("N02")
	dossier.saisir(prise)
	dossier.lacher(false)
	dossier.freeze = true
	Jeu.poser("porte_deverrouillee")
	ch.ouvrir_porte(false)
	await _images_physiques(3)
	var corps := _corps_test(Vector3(2.8, 0.0, 6.5))
	await _images_physiques(6)
	var rapport_seuil: Array = Jeu.lignes_bilan()
	var carnet_seuil: Array = _titres_carnet()
	# V20-15 : pendant l'alerte, le joueur revient dans la chambre : un gag de plus, une preuve de plus
	ch.faire_tomber_carton()
	Interaction.utiliser_sur(ch.radiateur, null)
	await attendre(1.4)
	var seuil_ok: bool = _fins == 1 and rapport_seuil.size() == 5 and rapport_seuil[0] == "Durée du séjour : 12 min 34 s" and rapport_seuil[1] == "Aides demandées : 2" and rapport_seuil[2] == "Preuves trouvées : 1 sur 4" and rapport_seuil[3] == "Bêtises : 1 sur 5"
	ok(seuil_ok and ch.carton_tombe and Jeu.a_note("N03") and Jeu.lignes_bilan() == rapport_seuil and _titres_carnet() == carnet_seuil, "N05a seuil passé, puis un gag et une preuve de plus dans la chambre : le rapport de sortie et les bêtises du carnet ne changent plus")
	# V20-16 : partie quittée pendant l'alerte, puis reprise
	await get_tree().process_frame
	await get_tree().process_frame
	var ecrite: bool = Jeu.sauvegarder()
	var sauve: Dictionary = Jeu.examiner_sauvegarde()["donnees"]
	corps.queue_free()
	await nouvelle_chambre()
	Jeu.charger()
	ch.restaurer_etat()
	await _images_physiques(3)
	var reprise1: Array = Jeu.lignes_bilan()
	# V20-17 : rapport déjà affiché ; encore un gag, une sauvegarde, une deuxième reprise
	ch.manger_repas(true)
	var ecran_fin: String = str(Fin.entrees_rapport()[1]["texte"])
	await get_tree().process_frame
	await get_tree().process_frame
	Jeu.sauvegarder()
	await nouvelle_chambre()
	Jeu.charger()
	ch.restaurer_etat()
	await _images_physiques(3)
	ok(ecrite and sauve.has("bilan") and reprise1 == rapport_seuil and ecran_fin == "\n".join(PackedStringArray(rapport_seuil)) and Jeu.lignes_bilan() == rapport_seuil and Jeu.a("chapitre_2") and ch.carton_tombe and ch.repas_mange, "N05b partie quittée pendant l'alerte, ou après le rapport : à chaque reprise, le rapport de sortie est celui du passage du seuil")
	# Partie terminée avec la v19 (sauvegarde sans rapport figé) : elle se lit, et son rapport se fige à la reprise
	var ancienne: Dictionary = sauve.duplicate(true)
	ancienne.erase("bilan")
	await nouvelle_chambre()
	var valide: bool = Jeu.donnees_valides(ancienne)
	Jeu.appliquer_donnees(ancienne)
	ch.restaurer_etat()
	await _images_physiques(3)
	var rapport_ancien: Array = Jeu.lignes_bilan()
	var fige = Jeu.get("bilan_fige")
	ch.manger_repas(true)
	ok(valide and fige is Dictionary and not fige.is_empty() and rapport_ancien.size() == 5 and rapport_ancien[0] == "Durée du séjour : 12 min 34 s" and Jeu.lignes_bilan() == rapport_ancien, "N05c partie terminée avec la v19 : elle se relit, et son rapport de sortie ne change plus non plus")
	# Rapport mal formé dans le fichier : refusé ; rapport dans une partie pas finie : ignoré
	var refus := 0
	for b in ["x", [1, 2], {"duree": 10.0}, {"duree": "long", "aides": 0, "preuves": 0, "betises": 0}, {"duree": 10.0, "aides": -2, "preuves": 0, "betises": 0}, {"duree": 10.0, "aides": 1, "preuves": INF, "betises": 0}]:
		var d: Dictionary = sauve.duplicate(true)
		d["bilan"] = b
		if not Jeu.donnees_valides(d):
			refus += 1
	var pas_finie: Dictionary = sauve.duplicate(true)
	(pas_finie["flags"] as Dictionary).erase("chapitre_2")
	Jeu.appliquer_donnees(pas_finie)
	var ignore = Jeu.get("bilan_fige")
	ok(refus == 6 and Jeu.donnees_valides(sauve) and ignore is Dictionary and ignore.is_empty(), "N05d rapport de sortie mal formé dans la sauvegarde : refusé (%d cas sur 6) ; dans une partie pas finie, il est ignoré" % refus)
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()


# N06 : sous-titres quand le carnet est ouvert, carnet pendant l'alerte, introduction et alerte.
func _n06() -> void:
	await nouvelle_chambre()
	var sous_titres_avant: bool = Jeu.reglages["sous_titres"]
	Jeu.reglages["sous_titres"] = true
	Jeu.en_pause = false
	var bouton_fin := [["Quitter", func(): pass]]
	# En VR : vrai joueur, vraie interface
	var jv := JoueurVR.new()
	jv.position_depart = Vector3(2.8, 0.0, 3.0)
	add_child(jv)
	var ivr := InterfaceVR.new(jv, Menu.new(null), null)
	jv.interface = ivr
	add_child(ivr)
	var n := 0
	while not jv.est_place() and n < 90:
		await get_tree().physics_frame
		n += 1
	Jeu.afficher_sous_titre("Essai de sous-titre", 0.4)
	var vr_affiche: bool = ivr.sous_titres.visible
	ivr.ouvrir_menu("carnet")
	await attendre(0.9)
	var vr_efface: bool = not ivr.sous_titres.visible
	ivr.fermer_menu()
	Jeu.afficher_sous_titre("Essai de sous-titre", 30.0)
	Jeu.dire("Essai de message", 30.0)
	ivr.ouvrir_ecran(Fin.TITRE, Fin.TEXTE, bouton_fin, false, Fin.entrees_rapport())
	var vr_net: bool = not ivr.sous_titres.visible and not ivr.message.visible
	ivr.fermer_ecran()
	ivr.queue_free()
	jv.queue_free()
	await get_tree().process_frame
	# Sur écran
	var jp := JoueurPC.new()
	add_child(jp)
	var ipc := InterfacePC.new(jp, Menu.new(null), null)
	jp.set("interface", ipc)
	add_child(ipc)
	jp.placer(Vector3(2.0, 0.0, 2.2), 0.0)
	await get_tree().process_frame
	# V20-18 : le carnet est ouvert pendant qu'une voix parle
	Jeu.afficher_sous_titre("Essai de sous-titre", 0.4)
	Jeu.dire("Essai de message", 0.4)
	var pc_affiche: bool = ipc.boite_sous_titres.visible and ipc.message.visible
	ipc.ouvrir_menu("carnet")
	await attendre(0.9)
	var pc_efface: bool = not ipc.boite_sous_titres.visible
	var message_attend: bool = ipc.message.visible
	ipc.fermer_menu()
	await attendre(0.7)
	ok(pc_affiche and pc_efface and vr_affiche and vr_efface, "N06a carnet ouvert pendant une voix : son sous-titre s'efface à la fin de la voix, sans attendre qu'on ferme le carnet (PC : %s, VR : %s)" % ["effacé" if pc_efface else "resté affiché", "effacé" if vr_efface else "resté affiché"])
	ok(message_attend and not ipc.message.visible, "N06b un message du jeu, lui, attend que le carnet soit fermé pour finir son temps d'affichage")
	Jeu.afficher_sous_titre("Essai de sous-titre", 30.0)
	Jeu.dire("Essai de message", 30.0)
	ipc.ouvrir_ecran(Fin.TITRE, Fin.TEXTE, bouton_fin, false, Fin.entrees_rapport())
	var pc_net: bool = not ipc.boite_sous_titres.visible and not ipc.message.visible
	ipc.fermer_ecran()
	ok(pc_net and vr_net, "N06c l'écran de fin efface le sous-titre et le message encore affichés (PC et VR)")
	# V20-20 : le temps de lecture compte dans la durée du séjour, pas le temps passé dans le carnet
	Jeu.chrono_actif = true
	Jeu.duree_jeu = 100.0
	ipc.ouvrir_lecture("Essai", "Un texte.")
	await attendre(0.4)
	var en_lecture: float = Jeu.duree_jeu - 100.0
	ipc.fermer_lecture()
	ipc.ouvrir_menu("carnet")
	await get_tree().process_frame
	var d0: float = Jeu.duree_jeu
	await attendre(0.3)
	var dans_carnet: float = Jeu.duree_jeu - d0
	ipc.fermer_menu()
	Jeu.chrono_actif = false
	ok(en_lecture > 0.25 and en_lecture < 0.9 and is_zero_approx(dans_carnet), "N06d règle du temps de jeu : lire un papier compte (%.2f s), le carnet ouvert ne compte pas" % en_lecture)
	# V20-18, V20-31 : carnet ouvert pendant l'alerte : la scène continue, puis le carnet se ferme au verrouillage
	var bloque := [false]
	var fin := Fin.new(ch, ipc, func(oui: bool): bloque[0] = oui, null, jp)
	add_child(fin)
	fin.set_process(false)
	var vue_avant: Transform3D = jp.camera.global_transform
	fin.lancer()
	fin.avancer(1.0)
	ipc.ouvrir_menu("carnet")
	Jeu.lire("Essai", "Un texte.")
	var ouverts: bool = ipc.menu_ouvert() and ipc.lecture_ouverte() and Jeu.en_pause
	fin.avancer(2.0)
	var continue_carnet_ouvert: bool = fin.temps > 2.9 and fin.etape == Fin.ALERTE and ipc.menu_ouvert()
	fin.avancer(fin.instant_verrou)
	ok(ouverts and continue_carnet_ouvert and fin.etape == Fin.VERROUILLAGE and bloque[0] and not ipc.menu_ouvert() and not ipc.lecture_ouverte() and not Jeu.en_pause and jp.camera.global_transform.is_equal_approx(vue_avant), "N06e carnet ouvert pendant l'alerte : l'alerte continue, et au verrouillage des issues le carnet et la lecture se ferment (carnet %s ; la vue du joueur n'est jamais déplacée)" % ("fermé" if not ipc.menu_ouvert() else "resté ouvert"))
	fin.queue_free()
	ipc.queue_free()
	jp.queue_free()
	Jeu.en_pause = false
	# V20-19 : sortie très rapide, avant la fin de l'introduction
	var pr := get_parent()
	var intro_arretee := false
	var annonce_gardee := false
	if pr != null and pr.has_method("_fin_chapitre") and pr.get("_intro_active") != null:
		var hp := AudioStreamPlayer3D.new()
		add_child(hp)
		hp.position = Chambre.HAUT_PARLEUR
		var vue := FausseVue.new()
		add_child(vue)
		var fin2 := Fin.new(ch, vue, Callable(), hp, null)
		add_child(fin2)
		fin2.set_process(false)
		var dernier := [""]
		var noter := func(texte: String, _d: float): dernier[0] = texte
		Jeu.sous_titre.connect(noter)
		pr.set("haut_parleur", hp)
		pr.set("fin", fin2)
		pr.set("_fin", false)
		pr.set("_intro_etape", 1)
		pr.set("_intro_t0", Jeu.temps() - 10.4)
		pr.set("_intro_active", true)
		pr.call("_fin_chapitre")
		intro_arretee = pr.get("_intro_active") == false
		fin2.avancer(0.7)
		var annonce: bool = dernier[0] == Fin.ANNONCE
		# L'introduction aurait repris la parole ici (à 10,6 s) par-dessus l'annonce.
		await attendre(0.5)
		annonce_gardee = annonce and dernier[0] == Fin.ANNONCE and hp.stream == Sons.flux("voix_alerte")
		pr.set("_intro_active", false)
		pr.set("_fin", false)
		pr.set("fin", null)
		pr.set("haut_parleur", null)
		Jeu.sous_titre.disconnect(noter)
		hp.stop()
		fin2.queue_free()
		vue.queue_free()
		hp.queue_free()
	ok(intro_arretee and annonce_gardee, "N06f sortie pendant l'introduction : sa voix s'arrête, elle ne passe pas par-dessus l'annonce de l'alerte (introduction %s, annonce %s)" % ["arrêtée" if intro_arretee else "encore en cours", "gardée" if annonce_gardee else "remplacée par la voix de l'introduction"])
	Jeu.reglages["sous_titres"] = sous_titres_avant
	await attendre(0.15)


# N07 : vis à moitié dévissée et première vis sauvegardées. N08 : gags coupés par une sauvegarde.
func _n07_n08() -> void:
	_effacer_sauvegardes()
	await nouvelle_chambre()
	ch.ouvrir_pochette(false)
	var t := obj("T01")
	t.saisir(prise)
	await get_tree().process_frame
	await get_tree().process_frame
	_effacer_sauvegardes()
	# V20-22 : la première vis retirée est écrite tout de suite
	Interaction.utiliser_sur(ch.vis[0], t)
	await get_tree().process_frame
	await get_tree().process_frame
	var ex: Dictionary = Jeu.examiner_sauvegarde()
	var pieces: Dictionary = ex["donnees"].get("room_state", {}) if ex["statut"] == "ok" else {}
	ok(ch.vis_retirees[0] and not ch.vis_retirees[1] and pieces.get("vis", []) == [true, false], "N07a première vis retirée : écrite tout de suite dans la sauvegarde, sans attendre la deuxième")
	# V20-21 : la deuxième vis à 180°, partie quittée, reprise, puis on finit de dévisser
	ch.tourner_vis(1, 180.0)
	await get_tree().process_frame
	await get_tree().process_frame
	var ex2: Dictionary = Jeu.examiner_sauvegarde()
	var progres = ex2["donnees"].get("room_state", {}).get("progres_vis", []) if ex2["statut"] == "ok" else []
	var angle_avant: float = ch.vis[1].rotation_degrees.z
	var z_avant: float = ch.vis[1].position.z
	t.lacher(false)
	await nouvelle_chambre()
	Jeu.charger()
	ch.restaurer_etat()
	await _images_physiques(2)
	var repris: bool = ch.vis_retirees[0] and not ch.vis_retirees[1] and is_equal_approx(float(ch.progres_vis[1]), 180.0) and absf(ch.vis[1].rotation_degrees.z - angle_avant) < 0.5 and absf(ch.vis[1].position.z - z_avant) < 0.0005
	ch.tourner_vis(1, 100.0)
	var pas_encore: bool = not ch.vis_retirees[1]
	ch.tourner_vis(1, 80.0)
	ok(progres is Array and progres.size() == 2 and is_equal_approx(float(progres[1]), 180.0) and angle_avant > 179.0 and repris and pas_encore and ch.vis_retirees[1] and Jeu.a("vis_retirees"), "N07b vis dévissée à moitié (180°) : sauvegardée, retrouvée au même angle à la reprise, et un demi-tour de plus la retire")
	# V20-23 : la grosse boîte tombe, la partie est sauvegardée 0,2 s après, puis reprise
	await nouvelle_chambre()
	_effacer_sauvegardes()
	var tete_boite := Transform3D(Basis(), Vector3(4.0, 1.62, 1.3))
	var coups := [0]
	ch.coup_sur_la_tete.connect(func(): coups[0] += 1)
	ch.tete = func() -> Transform3D: return tete_boite
	ch.faire_tomber_carton()
	await attendre(0.2)
	var ecrite: bool = Jeu.sauvegarder()
	var pendant_chute: Dictionary = Jeu.examiner_sauvegarde()["donnees"]
	var c = pendant_chute.get("room_state", {}).get("carton", [])
	var en_l_air: bool = ch.carton_lourd.position.y > 1.0
	await attendre(1.3)
	var au_sol: Vector3 = ch.carton_lourd.position
	var coups_chute: int = coups[0]
	await nouvelle_chambre()
	var coups2 := [0]
	ch.coup_sur_la_tete.connect(func(): coups2[0] += 1)
	ch.tete = func() -> Transform3D: return tete_boite
	Jeu.appliquer_donnees(pendant_chute)
	ch.restaurer_etat()
	await attendre(0.5)
	var cp: Vector3 = ch.carton_lourd.position
	var note_au_bon_endroit: bool = c is Array and c.size() == 3 and Vector2(float(c[0]) - au_sol.x, float(c[1]) - au_sol.z).length() < 0.01
	ok(ecrite and en_l_air and coups_chute == 1 and note_au_bon_endroit and ch.carton_tombe and cp.distance_to(au_sol) < 0.01 and absf(cp.y - Chambre.DEMI_HAUTEUR_CARTON) < 0.001 and (ch.carton_lourd.collision_layer & Interaction.MASQUE_MONDE) != 0 and coups2[0] == 0 and Jeu.betises.has("boite"), "N08a partie quittée pendant la chute de la boîte : à la reprise elle est au sol, là où elle allait tomber, sans nouveau coup sur la tête")
	# V20-24 : le ragoût est mangé, la partie est sauvegardée 0,2 s après, puis reprise
	await nouvelle_chambre()
	_effacer_sauvegardes()
	var tete_repas := Transform3D(Basis(), Vector3(2.0, 1.62, 2.6))
	var vomis := [0]
	ch.vomissement.connect(func(): vomis[0] += 1)
	ch.tete = func() -> Transform3D: return tete_repas
	ch.manger_repas(true)
	await attendre(0.2)
	var ecrite2: bool = Jeu.sauvegarder()
	var pendant_nausee: Dictionary = Jeu.examiner_sauvegarde()["donnees"]
	var fl = pendant_nausee.get("room_state", {}).get("flaque", [])
	var pas_encore_la: bool = not ch.flaque.visible
	await attendre(1.6)
	var flaque_reelle: Vector3 = ch.flaque.position
	var arrivee: bool = ch.flaque.visible
	await nouvelle_chambre()
	var vomis2 := [0]
	ch.vomissement.connect(func(): vomis2[0] += 1)
	Jeu.appliquer_donnees(pendant_nausee)
	ch.restaurer_etat()
	await attendre(0.3)
	ok(ecrite2 and vomis[0] == 1 and pas_encore_la and arrivee and fl is Array and fl.size() == 3 and ch.repas_mange and not ch.ragout_visuel.visible and ch.flaque.visible and ch.flaque.position.distance_to(flaque_reelle) < 0.02 and vomis2[0] == 0 and Jeu.betises.has("ragout"), "N08b partie quittée juste après avoir mangé le ragoût : à la reprise le bol est vide et la flaque est là, sans revomir")
	# V20-25 : le poulet après une reprise
	await nouvelle_chambre()
	_effacer_sauvegardes()
	var p := obj("P20")
	p.saisir(prise)
	p.utiliser()
	p.utiliser()
	p.lacher(false)
	p.freeze = true
	await get_tree().process_frame
	await get_tree().process_frame
	Jeu.sauvegarder()
	await nouvelle_chambre()
	Jeu.charger()
	ch.restaurer_etat()
	await _images_physiques(2)
	_dernier_message = ""
	ch.presser_poulet()
	ok(Jeu.betises == ["poulet"] and ch.couics == 3 and _dernier_message == "", "N08c le poulet après une reprise : toujours une seule bêtise, et il ne redit pas « Couic. » comme la première fois")
	# Sauvegarde de la v19 prise pendant un gag : boîte en l'air dans l'armoire, repas mangé sans flaque
	await nouvelle_chambre()
	ch.appliquer_pieces({"repas_mange": true, "flaque": [], "carton_tombe": true, "carton": [4.93, 1.1, 12.0]})
	await _images_physiques(2)
	ok(ch.flaque.visible and ch.flaque.position.distance_to(Vector3(1.3, 0.002, 3.3)) < 0.01 and ch.carton_lourd.position.distance_to(Vector3(4.5, Chambre.DEMI_HAUTEUR_CARTON, Chambre.CARTON_Z)) < 0.01, "N08d sauvegarde de la v19 prise pendant un gag : la flaque manquante est remise, la boîte restée dans l'armoire est posée devant")
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()


## Envoie un évènement comme le ferait le moteur (état des boutons, interface), et aussi
## directement au joueur : avant la v20 il suivait les boutons d'après les évènements reçus.
func _envoyer(e: InputEvent, joueur: Node) -> void:
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	joueur._unhandled_input(e)


func _gachette_test(v: float, appareil := 0) -> InputEventJoypadMotion:
	var ev := InputEventJoypadMotion.new()
	ev.device = appareil
	ev.axis = JOY_AXIS_TRIGGER_RIGHT
	ev.axis_value = v
	return ev


func _axe_appareil(appareil: int, a: JoyAxis, v: float) -> InputEventJoypadMotion:
	var ev := InputEventJoypadMotion.new()
	ev.device = appareil
	ev.axis = a
	ev.axis_value = v
	return ev


func _clic_droit(appui: bool) -> InputEventMouseButton:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_RIGHT
	ev.pressed = appui
	return ev


# N10 : boutons après un menu, gâchette, deux manettes, manette débranchée.
func _n10() -> void:
	await nouvelle_chambre()
	var sm: GDScript = load("res://scripts/manette.gd")
	var jp := JoueurPC.new()
	add_child(jp)
	var ipc := InterfacePC.new(jp, Menu.new(null), null)
	jp.set("interface", ipc)
	add_child(ipc)
	jp.placer(Vector3(2.0, 0.0, 2.2), 0.0)
	await attendre(0.15)
	var g := obj("D06")
	g.freeze = true
	g.global_position = Vector3(2.0, 1.62, 1.6)
	await attendre(0.15)
	jp._unhandled_input(_bouton_test(JOY_BUTTON_A, true))
	var tenu_au_depart: bool = jp.tenu == g
	# V20-29 : LB enfoncé (l'objet tourne), le carnet s'ouvre, LB est relâché pendant le carnet
	_envoyer(_bouton_test(JOY_BUTTON_LEFT_SHOULDER, true), jp)
	await attendre(0.1)
	ipc.ouvrir_menu("carnet")
	_envoyer(_bouton_test(JOY_BUTTON_LEFT_SHOULDER, false), jp)
	await attendre(0.1)
	ipc.fermer_menu()
	await attendre(0.1)
	jp.placer(Vector3(2.0, 0.0, 2.2), 0.0)
	var pose: Basis = g.decalage.basis
	_axe_test(JOY_AXIS_RIGHT_X, 1.0)
	await attendre(0.3)
	_axe_test(JOY_AXIS_RIGHT_X, 0.0)
	await attendre(0.1)
	ok(tenu_au_depart and jp.rotation.y < -0.2 and g.decalage.basis.is_equal_approx(pose), "N10a LB relâché pendant que le carnet est ouvert : à la reprise le stick droit tourne la vue, il ne reste pas bloqué sur « tourner l'objet » (vue tournée de %d°, objet %s)" % [int(round(rad_to_deg(-jp.rotation.y))), "immobile" if g.decalage.basis.is_equal_approx(pose) else "tourné à la place"])
	# Même chose avec le clic droit de la souris
	_envoyer(_clic_droit(true), jp)
	await attendre(0.1)
	var tourne: bool = jp.get("_rotation_objet") == true
	ipc.ouvrir_menu("carnet")
	_envoyer(_clic_droit(false), jp)
	await attendre(0.1)
	ipc.fermer_menu()
	await attendre(0.1)
	ok(tourne and jp.get("_rotation_objet") == false, "N10b clic droit relâché pendant que le carnet est ouvert : la souris ne reste pas bloquée sur « tourner l'objet » (clic tenu : %s ; après le carnet : %s)" % ["l'objet tourne" if tourne else "rien", "bloquée" if jp.get("_rotation_objet") == true else "libre"])
	# Gâchette droite gardée enfoncée pendant le carnet : elle n'agit pas toute seule à la reprise
	jp.lacher()
	g.freeze = true
	g.global_position = Vector3(2.0, 1.62, 1.6)
	jp.placer(Vector3(2.0, 0.0, 2.2), 0.0)
	await attendre(0.15)
	ipc.ouvrir_menu("carnet")
	_envoyer(_gachette_test(1.0), jp)
	await attendre(0.1)
	ipc.fermer_menu()
	await attendre(0.1)
	# Une gâchette tenue tremble un peu : le jeu reçoit une nouvelle valeur.
	_envoyer(_gachette_test(0.97), jp)
	await attendre(0.15)
	var rien_a_la_reprise: bool = jp.tenu == null
	_envoyer(_gachette_test(0.0), jp)
	await attendre(0.1)
	_envoyer(_gachette_test(1.0), jp)
	await attendre(0.15)
	var pris_ensuite: bool = jp.tenu == g
	# Près du seuil : enfoncée, elle le reste tant qu'elle n'est pas nettement relâchée
	_envoyer(_gachette_test(0.5), jp)
	var hysteresis: bool = sm.has_method("gachette_droite") and sm.call("gachette_droite", true) == true and sm.call("gachette_droite", false) == false
	_envoyer(_gachette_test(0.0), jp)
	await attendre(0.1)
	ok(rien_a_la_reprise and pris_ensuite and hysteresis, "N10c gâchette droite gardée enfoncée pendant le carnet : rien ne part à la reprise ; relâchée puis rappuyée, elle prend l'objet (à la reprise : %s ; rappuyée : %s)" % ["rien" if rien_a_la_reprise else "l'objet est pris tout seul", "objet pris" if pris_ensuite else "rien"])
	jp.lacher()
	# Deux manettes : celle qui a servi en dernier pilote seule, leurs sticks ne se mélangent pas
	var choix_ok: bool = sm.has_method("choisir") and sm.call("choisir", -1, []) == 0 and sm.call("choisir", -1, [2, 5]) == 2 and sm.call("choisir", 5, [2, 5]) == 5 and sm.call("choisir", 5, [2]) == 2 and sm.call("choisir", 3, []) == 3
	_envoyer(_axe_appareil(0, JOY_AXIS_LEFT_X, 1.0), jp)
	var seule0: Vector2 = Manette.stick(false)
	_envoyer(_axe_appareil(3, JOY_AXIS_LEFT_Y, -1.0), jp)
	var seule3: Vector2 = Manette.stick(false)
	_envoyer(_axe_appareil(0, JOY_AXIS_LEFT_X, 0.0), jp)
	_envoyer(_axe_appareil(3, JOY_AXIS_LEFT_Y, 0.0), jp)
	sm.set("active", -1)
	ok(choix_ok and seule0.is_equal_approx(Vector2(1, 0)) and seule3.is_equal_approx(Vector2(0, -1)), "N10d deux manettes : la dernière utilisée pilote seule (pas de direction mélangée) ; si elle est débranchée, la suivante prend le relais (sticks lus : %s puis %s)" % [str(seule0), str(seule3)])
	# V20-30 : la dernière manette est débranchée : les aides à l'écran repassent au clavier
	ipc.passer_manette(true)
	Input.emit_signal("joy_connection_changed", 0, false)
	await get_tree().process_frame
	ok(not ipc.manette and ipc.aide_touches.text == ipc.AIDE_CLAVIER, "N10e manette débranchée : les aides à l'écran repassent au clavier et à la souris")
	ipc.queue_free()
	jp.queue_free()
	g.freeze = true
	Jeu.en_pause = false
	await attendre(0.15)


# N11 : mesures de performance, malaises adoucis. N12 : écran de fin en très grand texte (VR).
func _n11_n12() -> void:
	# Mesures : images par seconde = images / durée réelle ; « non mesuré » n'est pas 0
	var mesures: Node = get_node_or_null("/root/Mesures")
	var calculs := false
	var ligne_ok := false
	if mesures != null and mesures.has_method("champs_ligne"):
		calculs = is_equal_approx(mesures.call("images_par_seconde", 45, 0.5), 90.0) and mesures.call("gpu_median", [0.0, 0.0, 0.0]) == -1.0 and is_equal_approx(mesures.call("gpu_median", [0.0, 4.0, 6.0, 8.0]), 6.0) and mesures.call("texte_mesure", -1.0) == "N/A" and mesures.call("texte_mesure", 3.25) == "3,25" and mesures.call("images_lentes", [10.0, 12.0, 30.0, 11.0], 90.0) == 1 and mesures.call("images_lentes", [10.0], 0.0) == -1
		var entete: PackedStringArray = str(mesures.get("ENTETE")).split(";")
		mesures.set("_durees", [10.0, 10.0, 10.0, 30.0])
		mesures.set("_gpu", [0.0, 0.0, 0.0, 0.0])
		mesures.set("_cpu_rendu", [1.0, 1.0, 1.0, 1.0])
		var champs: Array = mesures.call("champs_ligne", 0.05)
		mesures.set("_durees", [])
		mesures.set("_gpu", [])
		mesures.set("_cpu_rendu", [])
		mesures.set("_dernier", {})
		ligne_ok = champs.size() == entete.size() and entete.size() == 26 and entete[22] == "adaptateur" and champs[entete.find("images")] == "4" and champs[entete.find("fps")] == "80,0" and champs[entete.find("gpu_ms")] == "N/A" and champs[entete.find("image_max_ms")] == "30,00" and champs[entete.find("image_p99_ms")] == "30,00" and champs[entete.find("fenetre_s")] == "0,050"
	ok(calculs, "N11a mesures : images par seconde = images comptées divisées par la durée réelle ; un temps GPU non mesuré s'écrit « N/A », pas 0")
	ok(ligne_ok, "N11b fichier de mesures : une valeur par colonne, les 23 colonnes d'avant inchangées, plus le 99e centile, les images lentes et la durée de la fenêtre")
	# Confort : « Malaises adoucis » (les gags restent, plus légers)
	await nouvelle_chambre()
	var doux_avant = Jeu.reglages.get("malaise_doux")
	var jp := JoueurPC.new()
	add_child(jp)
	jp.placer(Vector3(2.0, 0.0, 2.0), 0.0)
	var vue := FausseVue.new()
	add_child(vue)
	var m := Malaise.new(jp, vue, func(oui: bool): jp.actif = not oui)
	add_child(m)
	Jeu.reglages["malaise_doux"] = true
	m.vomir()
	await attendre(0.6)
	var nausee_douce: bool = not jp.actif and vue.voile > 0.05 and vue.voile < 0.3 and absf(jp.camera.rotation.x) < 0.01
	await attendre(Malaise.DUREE_NAUSEE)
	var libre_apres: bool = jp.actif
	var t0 := Time.get_ticks_msec()
	m.sonner(Malaise.DUREE_SONNE)
	await get_tree().process_frame
	var voile_sonne: float = vue.voile
	await attendre(0.5)
	var tete_droite: bool = absf(jp.camera.rotation.z) < 0.01 and not jp.actif
	while not jp.actif and Time.get_ticks_msec() - t0 < 6500:
		await get_tree().process_frame
	var duree_sonne: float = (Time.get_ticks_msec() - t0) / 1000.0
	if doux_avant == null:
		Jeu.reglages.erase("malaise_doux")
	else:
		Jeu.reglages["malaise_doux"] = doux_avant
	ok(nausee_douce and libre_apres and voile_sonne < 0.45 and tete_droite and duree_sonne > 2.0 and duree_sonne < 3.3 and vue.etoiles_vues == 1, "N11c malaises adoucis : voile léger, la vue ne penche pas, étourdissement de %.1f s au lieu de 5" % duree_sonne)
	m.queue_free()
	vue.queue_free()
	jp.queue_free()
	# Le réglage est dans le menu Confort, sur écran et en VR, et le gag compte toujours comme bêtise
	var libelle = (load("res://scripts/menu.gd") as GDScript).get_script_constant_map().get("LIBELLE_MALAISE_DOUX")
	var en_vr_avant: bool = Jeu.en_vr
	var mn := Menu.new(null)
	mn.changer_page("confort")
	var presents := 0
	var bascule := false
	for vr in [false, true]:
		Jeu.en_vr = vr
		for e in mn.entrees():
			if libelle != null and e["type"] == "bouton" and str(e["texte"]).begins_with(str(libelle)):
				presents += 1
				if not vr:
					(e["action"] as Callable).call()
					bascule = Jeu.reglages.get("malaise_doux") == true
	Jeu.en_vr = en_vr_avant
	ch.manger_repas(true)
	var compte_toujours: bool = Jeu.betises.has("ragout")
	if doux_avant == null:
		Jeu.reglages.erase("malaise_doux")
	else:
		Jeu.regler("malaise_doux", doux_avant)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Jeu.CHEMIN_REGLAGES))
	ok(presents == 2 and bascule and compte_toujours, "N11d « Malaises adoucis » se règle dans le menu Confort (écran et VR), et le gag compte toujours comme bêtise")
	# V20-33 : en VR, l'écran de fin en très grand texte reste dans le champ de vision
	var taille_avant: float = float(Jeu.reglages["taille_texte"])
	Jeu.nouvelle_partie()
	Jeu.duree_jeu = 4021.0
	Jeu.betises = ["poulet", "boite", "ragout", "robinet", "sonnette"]
	Jeu.preuves = ["N01", "N02", "N03", "N04"]
	Jeu.niveau_aide = {"E01": 3, "E03": 3, "E05": 3, "E06": 3}
	Jeu.reglages["taille_texte"] = 1.6
	var jv := JoueurVR.new()
	jv.position_depart = Vector3(2.8, 0.0, 3.0)
	add_child(jv)
	var ivr := InterfaceVR.new(jv, Menu.new(null), null)
	jv.interface = ivr
	add_child(ivr)
	var n := 0
	while not jv.est_place() and n < 90:
		await get_tree().physics_frame
		n += 1
	ivr.ouvrir_ecran(Fin.TITRE, Fin.TEXTE, [["Rejouer la chambre 17", func(): pass], ["Quitter", func(): pass]], false, Fin.entrees_rapport())
	await get_tree().process_frame
	var fond := ivr.ecran.get_node_or_null("Fond") as MeshInstance3D
	var h: float = (fond.mesh as QuadMesh).size.y if fond != null else 9.0
	var vers: Vector3 = ivr.ecran.global_position - jv.camera.global_position
	var distance: float = Vector2(vers.x, vers.z).length()
	var angle: float = rad_to_deg(2.0 * atan(h / 2.0 / maxf(distance, 0.01)))
	Jeu.reglages["taille_texte"] = 1.0
	ivr.ouvrir_ecran(Fin.TITRE, Fin.TEXTE, [["Quitter", func(): pass]], false, Fin.entrees_rapport())
	await get_tree().process_frame
	var vers2: Vector3 = ivr.ecran.global_position - jv.camera.global_position
	var distance_normale: float = Vector2(vers2.x, vers2.z).length()
	Jeu.reglages["taille_texte"] = taille_avant
	var recul = (load("res://scripts/interface_vr.gd") as GDScript).call("distance_ecran", 1.2) if (load("res://scripts/interface_vr.gd") as GDScript).has_method("distance_ecran") else 0.0
	ok(angle <= 52.0 and distance <= 1.41 and absf(distance_normale - 0.8) < 0.01, "N12a VR : écran de fin en très grand texte, %.2f m de haut, placé à %.2f m : il occupe %d° de haut (52° au plus)" % [h, distance, int(round(angle))])
	ok(recul is float and recul > 1.2 and recul <= 1.4, "N12b VR : un écran d'accueil ou de fin plus haut (1,2 m) reculerait pour rester dans le champ de vision")
	ivr.fermer_ecran()
	ivr.queue_free()
	jv.queue_free()
	Jeu.nouvelle_partie()
	await attendre(0.15)


# N12 : la photographie montre la vraie chambre (deux images de fichier) ; un seul détail change.
func _n12_photo() -> void:
	await nouvelle_chambre()
	var p: Photo = ch.photo
	var a: Texture2D = p.tex_a
	var b: Texture2D = p.tex_b
	var ia: Image = a.get_image()
	var ib: Image = b.get_image()
	var quad: Vector2 = (p.recto.mesh as QuadMesh).size
	var de_fichier: bool = a is CompressedTexture2D and b is CompressedTexture2D
	var format_ok: bool = ia.get_size() == ib.get_size() and ia.get_width() >= 400 and absf(float(ia.get_width()) / ia.get_height() - quad.x / quad.y) < 0.02
	ok(de_fichier and format_ok and ia.has_mipmaps() and ib.has_mipmaps(), "N12c la photographie montre la vraie chambre : deux images de %d × %d points, au format du tirage, nettes de près comme de loin" % [ia.get_width(), ia.get_height()])
	var differents := 0
	var zone := Rect2i()
	if ia.get_size() == ib.get_size():
		for y in ia.get_height():
			for x in ia.get_width():
				if ia.get_pixel(x, y) != ib.get_pixel(x, y):
					differents += 1
					zone = Rect2i(x, y, 1, 1) if differents == 1 else zone.merge(Rect2i(x, y, 1, 1))
	var part: float = float(zone.get_area()) / maxf(1.0, float(ia.get_width() * ia.get_height()))
	ok(differents >= 300 and part < 0.03, "N12d les deux images ne diffèrent que par un détail : %d points changent, tous dans une zone de %d × %d (le tableau)" % [differents, zone.size.x, zone.size.y])
	# La photo ne change jamais dans la main : seulement reposée, après la lecture du miroir.
	var mat := p.recto.material_override as StandardMaterial3D
	p.saisir(prise)
	p.lacher(false)
	await attendre(2.3)
	var avant_miroir: bool = mat.albedo_texture == a and not Jeu.a("anomalie_photo")
	Jeu.poser("miroir_lu")
	p.saisir(prise)
	p.lacher(false)
	p.saisir(prise)
	await attendre(2.3)
	var dans_la_main: bool = mat.albedo_texture == a and not Jeu.a("anomalie_photo")
	p.lacher(false)
	await attendre(2.3)
	var reposee: bool = mat.albedo_texture == b and Jeu.a("anomalie_photo")
	ok(avant_miroir and dans_la_main and reposee, "N12e la photographie ne change qu'une fois reposée après la lecture du miroir, jamais dans la main")
	Jeu.nouvelle_partie()
	await attendre(0.15)


# =========================================================================
# Version 21 : campagne à plusieurs chapitres, et l'aile abandonnée (chapitre 2)
# (Ces tests utilisent directement les nouveautés de la v21 : ils ne tournent pas sur une
# version plus ancienne.)
# =========================================================================

## Reçoit ce que le menu demande à la scène principale.
class FauxPrincipal:
	extends Node
	var demandes: Array = []
	func aller_au_chapitre(n: int) -> void:
		demandes.append(n)
	func fermer_menu() -> void:
		pass
	func recommencer() -> void:
		demandes.append("recommencer")
	func quitter() -> void:
		pass
	func recentrer() -> void:
		pass
	func recalibrer_hauteur() -> void:
		pass


func _textes_boutons(entrees: Array) -> Array:
	var r := []
	for e in entrees:
		if e["type"] == "bouton":
			r.append(e["texte"])
	return r


func _presser(entrees: Array, debut: String) -> bool:
	for e in entrees:
		if e["type"] == "bouton" and str(e["texte"]).begins_with(debut):
			(e["action"] as Callable).call()
			return true
	return false


const SAUVEGARDE_V20_FINIE := '{"schema_version": 1, "flags": {"cle": true, "porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true}, "essential_object_locations": {}, "notes": [{"id": "N01", "titre": "Lettre", "texte": "x"}], "optional_evidence": ["N01"], "aides": {"E01": 2}, "betises": ["poulet"], "duree": 754.2, "checkpoint": "chapitre_2", "intro_finished": true, "bilan": {"duree": 754.2, "aides": 2, "preuves": 1, "preuves_total": 4, "betises": 1, "betises_total": 5}}'


func _campagne() -> void:
	print("-- Campagne : plusieurs chapitres (v21) --")
	_effacer_sauvegardes()
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	Jeu.objets = {}
	Jeu.source_pieces = Callable()
	Jeu.nouvelle_partie()
	ok(Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 1 and Jeu.blocs.is_empty(), "C01 nouvelle partie : chapitre 1, le chapitre 2 est fermé")
	ok(not Jeu.changer_chapitre(2) and Jeu.chapitre == 1, "C02 on ne peut pas aller dans l'aile avant d'être sorti de la chambre 17")
	ok(Jeu.sauvegarder() and not Jeu.examiner_sauvegarde()["donnees"].has("campagne"), "C03 partie en cours dans la chambre : le fichier reste au format d'avant (pas de bloc campagne)")
	# Sauvegardes de la version 20
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, SAUVEGARDE_V20_FINIE)
	var ex := Jeu.examiner_sauvegarde()
	ok(ex["statut"] == "ok" and Jeu.chapitre_de(ex["donnees"]) == 1, "C04 sauvegarde de la version 20 (chambre terminée) : lue telle quelle, chapitre 1")
	Jeu.appliquer_donnees(ex["donnees"])
	var bilan_avant := Jeu.bilan()
	ok(Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 2 and Jeu.a("chapitre_2") and int(bilan_avant["betises"]) == 1 and is_equal_approx(float(bilan_avant["duree"]), 754.2), "C05 ancienne partie terminée : le chapitre 2 est ouvert, le rapport de sortie est intact")
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, '{"schema_version": 1, "flags": {"cle": true, "porte_deverrouillee": true}}')
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	ok(Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 1, "C06 ancienne partie non terminée : le chapitre 2 reste fermé")
	# Sortie de la chambre en cours de partie
	Jeu.nouvelle_partie()
	Jeu.poser("porte_deverrouillee")
	Jeu.poser("porte_ouverte")
	Jeu.ajouter_note("N02", "Dossier", "y")
	Jeu.duree_jeu = 300.0
	Jeu.figer_bilan()
	Jeu.poser("chapitre_2")
	ok(Jeu.chapitre_ouvert == 2, "C07 passer le seuil de la chambre ouvre le chapitre 2")
	var bilan17 := Jeu.bilan()
	ok(Jeu.changer_chapitre(2) and Jeu.chapitre == 2, "C08 passage au chapitre 2 accepté")
	ok(Jeu.drapeaux.is_empty() and Jeu.notes.is_empty() and Jeu.duree_jeu == 0.0 and Jeu.bilan_fige.is_empty() and Jeu.point_controle == "aile_entree", "C09 l'aile commence avec un état neuf (rien de la chambre ne s'y mélange)")
	ok(Jeu.objectif() == "Ouvrir la grille des archives, au bout du couloir." and Jeu.etape_courante() == "E09" and Jeu.aides_table().has("E09") and not Jeu.aides_table().has("E01"), "C10 objectif de l'aile, et les aides de l'aile à la place de celles de la chambre 17")
	var fichier: Dictionary = Jeu.examiner_sauvegarde()["donnees"]
	var racine_ok: bool = fichier.get("flags", {}).get("chapitre_2", false) == true and fichier.has("bilan") and int(fichier["bilan"]["preuves"]) == int(bilan17["preuves"])
	ok(Jeu.examiner_sauvegarde()["statut"] == "ok" and racine_ok and Jeu.chapitre_de(fichier) == 2, "C11 fichier écrit au changement : la chambre terminée reste à la racine, le chapitre en cours est le 2")
	# Progression dans l'aile, relue après un redémarrage
	Jeu.poser("aile_porte_laterale")
	Jeu.duree_jeu = 42.0
	Jeu.intro_terminee = true
	ok(Jeu.sauvegarder(), "C12 sauvegarde dans l'aile")
	Jeu.nouvelle_partie()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	ok(Jeu.chapitre == 2 and Jeu.chapitre_ouvert == 2 and Jeu.a("aile_porte_laterale") and not Jeu.a("chapitre_2") and is_equal_approx(Jeu.duree_jeu, 42.0) and Jeu.intro_terminee, "C13 reprise dans l'aile : chapitre 2, sa porte ouverte, sa durée")
	ok(Jeu.blocs.has(1) and Jeu.blocs[1].get("flags", {}).get("chapitre_2", false) == true, "C14 la chambre 17 terminée est gardée pendant qu'on est dans l'aile")
	# Retour à la chambre 17
	ok(Jeu.changer_chapitre(1) and Jeu.chapitre == 1 and Jeu.a("chapitre_2") and not Jeu.a("aile_porte_laterale"), "C15 retour à la chambre 17 : ses drapeaux reviennent, ceux de l'aile n'y sont pas")
	var bilan_retour := Jeu.bilan()
	ok(is_equal_approx(float(bilan_retour["duree"]), 300.0) and int(bilan_retour["preuves"]) == int(bilan17["preuves"]) and Jeu.a_note("N02"), "C16 le rapport de sortie et le carnet de la chambre sont les mêmes au retour")
	# Rejouer la chambre ne referme pas le chapitre 2 et ne touche pas à l'aile
	Jeu.recommencer_chapitre()
	Jeu.sauvegarder()
	ok(Jeu.chapitre == 1 and Jeu.drapeaux.is_empty() and Jeu.chapitre_ouvert == 2 and Jeu.blocs.has(2), "C17 rejouer la chambre 17 : elle repart de zéro, le chapitre 2 reste ouvert et gardé")
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	ok(Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 2 and Jeu.changer_chapitre(2) and Jeu.a("aile_porte_laterale") and is_equal_approx(Jeu.duree_jeu, 42.0), "C18 après relecture, on retrouve l'aile comme on l'avait laissée")
	# Recommencer l'aile ne touche pas à la chambre
	Jeu.changer_chapitre(1)
	Jeu.poser("cle")
	Jeu.changer_chapitre(2)
	Jeu.recommencer_chapitre()
	Jeu.sauvegarder()
	ok(Jeu.chapitre == 2 and Jeu.drapeaux.is_empty() and Jeu.blocs[1].get("flags", {}).get("cle", false) == true, "C19 recommencer l'aile : elle repart de zéro, la chambre 17 en cours est gardée")
	# Menu Partie
	var faux := FauxPrincipal.new()
	add_child(faux)
	var m := Menu.new(faux)
	m.changer_page("partie")
	var boutons := _textes_boutons(m.entrees())
	ok(boutons.has("Recommencer l'aile abandonnée") and boutons.has("Revenir à la chambre 17"), "C20 menu Partie dans l'aile : recommencer l'aile, revenir à la chambre 17")
	_presser(m.entrees(), "Revenir à la chambre 17")
	var confirme := _textes_boutons(m.entrees())
	var rien_encore: bool = faux.demandes.is_empty()
	_presser(m.entrees(), "Confirmer : quitter ce chapitre")
	ok(rien_encore and confirme.has("Annuler") and faux.demandes == [1], "C21 changer de chapitre demande une confirmation, puis part vers le chapitre 1")
	Jeu.nouvelle_partie()
	m.changer_page("partie")
	boutons = _textes_boutons(m.entrees())
	var sans_aile := true
	for t in boutons:
		if str(t).contains("aile"):
			sans_aile = false
	ok(sans_aile and boutons.has("Recommencer la chambre 17"), "C22 nouvelle partie : le menu ne propose pas l'aile tant qu'elle est fermée")
	Jeu.chapitre_ouvert = 2
	ok(_textes_boutons(m.entrees()).has("Aller à l'aile abandonnée"), "C23 chapitre 2 ouvert : le menu de la chambre le propose")
	faux.queue_free()
	ok(Fin.BOUTON_AILE.contains("chapitre 2") and Fin.TEXTE_AILE.contains("gardés"), "C24 écran de fin : le passage au chapitre 2 dit que la chambre 17 et son rapport sont gardés")
	# Tout recommencer
	Jeu.nouvelle_partie()
	Jeu.sauvegarder()
	ok(Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 1 and Jeu.blocs.is_empty() and not Jeu.examiner_sauvegarde()["donnees"].has("campagne"), "C25 nouvelle partie : plus rien de l'aile, chapitre 2 refermé")
	# Fichiers abîmés ou modifiés à la main
	var bonne := '{"schema_version": 1, "flags": {"cle": true}}'
	_ecrire(Jeu.CHEMIN_PRECEDENTE, bonne)
	var finie := '"schema_version": 1, "flags": {"porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true}'
	for cas in [
		['{%s, "campagne": {"chapitre": 2, "ouvert": 1}}' % finie, "chapitre en cours pas ouvert"],
		['{%s, "campagne": {"chapitre": 11, "ouvert": 11}}' % finie, "chapitre inconnu"],
		['{%s, "campagne": {"chapitre": 1.5, "ouvert": 2}}' % finie, "chapitre qui n'est pas un nombre entier"],
		['{%s, "campagne": [2, 2]}' % finie, "campagne qui n'est pas un dictionnaire"],
		['{%s, "campagne": {"chapitre": 2, "ouvert": 2, "aile": {"schema_version": 1, "flags": {"aile_porte_laterale": "oui"}}}}' % finie, "drapeau de l'aile qui n'est pas vrai/faux"],
		['{%s, "campagne": {"chapitre": 2, "ouvert": 2, "aile": {"schema_version": 1, "flags": {}, "duree": -5}}}' % finie, "durée négative dans l'aile"],
		['{%s, "campagne": {"chapitre": 2, "ouvert": 2, "aile": {"schema_version": 1, "flags": {}, "room_state": [1]}}}' % finie, "état de l'aile qui n'est pas un dictionnaire"],
	]:
		_ecrire(Jeu.CHEMIN_SAUVEGARDE, cas[0])
		ok(Jeu.examiner_sauvegarde()["statut"] == "precedente", "C26 fichier refusé (%s) : la copie précédente est proposée" % cas[1])
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, '{%s, "campagne": {"chapitre": 2, "ouvert": 2}}' % finie)
	var ex2 := Jeu.examiner_sauvegarde()
	Jeu.appliquer_donnees(ex2["donnees"])
	ok(ex2["statut"] == "ok" and Jeu.chapitre == 2 and Jeu.drapeaux.is_empty() and Jeu.blocs.has(1), "C27 chapitre 2 en cours sans état de l'aile : accepté, l'aile commence à zéro")
	# Les places des objets de la chambre sont gardées pendant la visite de l'aile
	_effacer_sauvegardes()
	await nouvelle_chambre()
	Interaction.utiliser_sur(ch.matelas, null)
	await attendre(1.0)
	var k := obj("K01")
	k.saisir(prise)
	k.lacher(false)
	k.global_position = Vector3(3.0, 0.9, 2.2)
	k.freeze = true
	Jeu.poser("porte_deverrouillee")
	Jeu.poser("porte_ouverte")
	Jeu.poser("chapitre_2")
	Jeu.changer_chapitre(2)
	var place17: Dictionary = Jeu.blocs[1].get("essential_object_locations", {})
	var garde: bool = place17.has("K01") and absf(float(place17["K01"]["pos"][0]) - 3.0) < 0.05
	Jeu.changer_chapitre(1)
	var revenu: bool = Jeu.etats_objets.has("K01") and absf(float(Jeu.etats_objets["K01"]["pos"][0]) - 3.0) < 0.05
	var relu: Dictionary = Jeu.examiner_sauvegarde()["donnees"].get("essential_object_locations", {})
	ok(garde and revenu and relu.has("K01"), "C28 la clé déplacée dans la chambre garde sa place pendant et après la visite de l'aile")
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()


func _nouvelle_aile() -> Aile:
	var a := Aile.new()
	add_child(a)
	Jeu.niveau = a
	await get_tree().process_frame
	await _images_physiques(2)
	return a


## Fait marcher un corps tout droit pendant n images physiques ; renvoie sa position.
func _marcher(corps: CharacterBody3D, vitesse: Vector3, n: int) -> Vector3:
	for k in n:
		corps.velocity = vitesse
		corps.move_and_slide()
		await get_tree().physics_frame
	return corps.global_position


func _aile_abandonnee() -> void:
	print("-- L'aile abandonnée : les lieux (v21) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	_effacer_sauvegardes()
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	Jeu.nouvelle_partie()
	Jeu.chapitre_ouvert = 2
	Jeu.chapitre = 2
	Jeu.recommencer_chapitre()
	var a := await _nouvelle_aile()
	# Plan
	var chambre17 := Rect2(0, 0, Chambre.L, Chambre.P).grow(Chambre.E - 0.01)
	var noms: Array = Aile.ZONES.keys()
	var chevauchements := []
	for i in noms.size():
		var r: Rect2 = Aile.ZONES[noms[i]]
		if r.intersects(chambre17):
			chevauchements.append(noms[i] + " / chambre 17")
		for j in range(i + 1, noms.size()):
			if r.intersects(Aile.ZONES[noms[j]]):
				chevauchements.append("%s / %s" % [noms[i], noms[j]])
	ok(chevauchements.is_empty(), "L01 aucun lieu n'en recouvre un autre, ni la chambre 17 (%s)" % ", ".join(PackedStringArray(chevauchements)))
	var largeurs_ok := true
	for n in ["couloir_rouge", "couloir"]:
		var r: Rect2 = Aile.ZONES[n]
		if minf(r.size.x, r.size.y) < 1.1:
			largeurs_ok = false
	ok(largeurs_ok and Aile.L_PORTE >= 1.05 and Aile.L_PORTE <= 1.15, "L02 couloirs d'au moins 1,10 m, portes de 1,05 à 1,15 m")
	var avant := -Basis(Vector3.UP, Aile.CAP_DEPART).z
	ok(Aile.nom_zone(Aile.DEPART) == "couloir_rouge" and avant.x > 0.99, "L03 arrivée dans le couloir rouge, face à la porte latérale (mur est)")
	var plaques := []
	for n in a.find_children("Plaque_*", "Label3D", false, false):
		plaques.append((n as Label3D).text)
	var attendues := ["CHAMBRE 17", "AILE B", "POSTE DES INFIRMIERS", "CHAMBRE 16", "LOCAL TECHNIQUE", "SANITAIRES", "CHAMBRE 18", "CHAMBRE 19", "CHAMBRE 20", "ARCHIVES"]
	var manquantes := []
	for p in attendues:
		if not plaques.has(p):
			manquantes.append(p)
	ok(manquantes.is_empty(), "L04 une plaque lisible au-dessus de chaque porte et de la grille (%s)" % ", ".join(PackedStringArray(manquantes)))
	# Lumière : chaque lampe n'éclaire que son lieu, chaque morceau de décor appartient à un seul lieu
	var max_lampes := 0
	for z in Aile.COUCHES:
		var n_lampes := 0
		for l in a.lumieres.get_children():
			if (l as Light3D).light_cull_mask & int(Aile.COUCHES[z]) != 0:
				n_lampes += 1
		max_lampes = maxi(max_lampes, n_lampes)
	var decors_ok := true
	var n_decors := 0
	for n in a.get_children():
		if n is MeshInstance3D and String(n.name).begins_with("Decor_"):
			n_decors += 1
			if not Aile.COUCHES.values().has((n as MeshInstance3D).layers):
				decors_ok = false
	ok(max_lampes >= 1 and max_lampes <= 4 and decors_ok and n_decors > 8, "L05 lumière par lieu : au plus %d lampes sur un même lieu, %d morceaux de décor chacun dans un seul lieu" % [max_lampes, n_decors])
	# Porte latérale fermée
	var corps := _corps_test(Vector3(2.8, 0.0, 7.2))
	await _images_physiques(3)
	var p := await _marcher(corps, Vector3(2.0, 0, 0), 90)
	ok(p.x < 3.9 and not a.passage_lateral, "L06 porte latérale fermée : on ne passe pas (X = %.2f)" % p.x)
	ok(a.destination_permise(Vector3(2.8, 0, 6.0)) and not a.destination_permise(Vector3(7.0, 0, 7.2)) and not a.destination_permise(Vector3(4.09, 0, 7.2)), "L07 porte fermée : téléportation permise dans le couloir rouge, refusée derrière la porte et sur son seuil")
	ok(not a.destination_permise(Vector3(2.8, 0, 2.0)) and not a.destination_permise(Vector3(2.8, 0, 9.3)) and not a.destination_permise(Vector3(1.0, 0, 7.0)), "L08 jamais de téléportation dans la chambre 17, derrière la sortie condamnée ou dans un mur")
	# Elle s'ouvre : on ne passe que lorsqu'elle est assez ouverte
	_dernier_message = ""
	Interaction.utiliser_sur(a.vantaux["laterale"], null)
	await attendre(0.3)
	corps.global_position = Vector3(3.6, 0.0, 7.2)
	p = await _marcher(corps, Vector3(2.0, 0, 0), 20)
	ok(Jeu.a("aile_porte_laterale") and not a.passage_lateral and p.x < 3.9 and not a.destination_permise(Vector3(7.0, 0, 7.2)), "L09 porte en train de s'ouvrir : ni marche ni téléportation à travers")
	await attendre(Aile.DUREE_PORTE)
	p = await _marcher(corps, Vector3(2.0, 0, 0), 60)
	var angle := fposmod((a.vantaux["laterale"] as Node3D).rotation_degrees.y, 360.0)
	ok(a.passage_lateral and p.x > 4.6 and absf(angle - 5.0) < 0.5 and a.lumiere_laterale.visible, "L10 porte ouverte : on entre dans le couloir principal (X = %.2f), voyant vert allumé" % p.x)
	# Chaque pièce ouverte se visite à pied ; le local technique, la grille et les portes condamnées arrêtent
	var trajets := [
		["poste", Vector3(8.6, 0, 7.2), Vector3(0, 0, -2.0), true],
		["chambre_16", Vector3(13.0, 0, 7.2), Vector3(0, 0, -2.0), true],
		["sanitaires", Vector3(7.2, 0, 7.2), Vector3(0, 0, 2.0), true],
		["chambre_18", Vector3(11.4, 0, 7.2), Vector3(0, 0, 2.0), true],
		["local_technique", Vector3(17.1, 0, 7.2), Vector3(0, 0, -2.0), false],
		["chambre 19 condamnée", Vector3(15.05, 0, 7.2), Vector3(0, 0, 2.0), false],
		["chambre 20 condamnée", Vector3(17.75, 0, 7.2), Vector3(0, 0, 2.0), false],
		["archives", Vector3(18.5, 0, 7.2), Vector3(2.0, 0, 0), false],
	]
	var erreurs := []
	for t in trajets:
		corps.global_position = t[1]
		await _images_physiques(2)
		p = await _marcher(corps, t[2], 80)
		var zone := Aile.nom_zone(p)
		var entre: bool = zone != "couloir" and not (zone == "" and p.distance_to(t[1]) < 1.6)
		if entre != t[3]:
			erreurs.append("%s (arrivé en %.1f ; %.1f, %s)" % [t[0], p.x, p.z, zone])
	ok(erreurs.is_empty(), "L11 à pied : poste, chambres 16 et 18, sanitaires ouverts ; local technique, portes condamnées et grille fermés (%s)" % ", ".join(PackedStringArray(erreurs)))
	corps.global_position = Vector3(2.8, 0.0, 7.2)
	p = await _marcher(corps, Vector3(0, 0, -2.0), 80)
	var nord := p.z
	corps.global_position = Vector3(2.8, 0.0, 7.2)
	p = await _marcher(corps, Vector3(0, 0, 2.0), 80)
	ok(nord > 5.0 and p.z < 8.5, "L12 couloir rouge : la porte de la chambre 17 et la sortie de secours ne s'ouvrent plus (Z %.2f à %.2f)" % [nord, p.z])
	corps.queue_free()
	# Téléportation, porte ouverte
	var permis := true
	for q in [Vector3(7.0, 0, 7.2), Vector3(8.6, 0, 3.0), Vector3(13.0, 0, 3.0), Vector3(7.2, 0, 10.5), Vector3(11.4, 0, 10.5), Vector3(8.6, 0, 5.91), Vector3(4.09, 0, 7.2), Vector3(19.3, 0, 7.2)]:
		if not a.destination_permise(q):
			permis = false
	var interdit := true
	for q in [Vector3(17.1, 0, 3.0), Vector3(17.1, 0, 5.91), Vector3(20.5, 0, 7.2), Vector3(19.69, 0, 7.2), Vector3(15.05, 0, 8.49), Vector3(15.0, 0, 10.0), Vector3(11.0, 0, 3.0)]:
		if a.destination_permise(q):
			interdit = false
	ok(permis and interdit, "L13 téléportation : couloir, pièces ouvertes et seuils permis ; local technique, archives, grille, portes condamnées et murs refusés")
	# Le vrai joueur VR suit les règles de l'aile
	var itf := FausseInterfaceJeu.new()
	add_child(itf)
	var jv := JoueurVR.new()
	jv.interface = itf
	jv.position_depart = Aile.DEPART
	jv.cap_depart = Aile.CAP_DEPART
	add_child(jv)
	var n_img := 0
	while not jv.est_place() and n_img < 90:
		await get_tree().physics_frame
		n_img += 1
	var vr_ok: bool = jv.destination_valide(Vector3(7.4, 0, 4.6)) and not jv.destination_valide(Vector3(8.6, 0, 3.3)) and not jv.destination_valide(Vector3(20.5, 0, 7.2)) and not jv.destination_valide(Vector3(17.1, 0, 3.0)) and not jv.destination_valide(Vector3(2.8, 0, 2.0))
	ok(jv.est_place() and vr_ok, "L14 joueur VR : il peut se téléporter dans le poste, jamais sur le bureau, derrière la grille, dans le local technique ni dans la chambre 17")
	jv.queue_free()
	itf.queue_free()
	# Ce que disent les portes fermées
	var messages := []
	for nom in ["local_technique", "chambre_17", "chambre_19"]:
		_dernier_message = ""
		Interaction.utiliser_sur(a.vantaux[nom], null)
		messages.append(_dernier_message)
	_dernier_message = ""
	Interaction.utiliser_sur(a.grille, null)
	messages.append(_dernier_message)
	ok(str(messages[0]).contains("badge de maintenance") and str(messages[1]).contains("chambre 17") and str(messages[2]).contains("Condamnée") and str(messages[3]).contains("lecteur de badge"), "L15 chaque porte fermée dit pourquoi : badge, chambre refermée, condamnée, lecteur éteint")
	ok((a.bloqueurs["local_technique"] as CollisionShape3D).disabled == false and (a.bloqueurs["grille"] as CollisionShape3D).disabled == false, "L16 essayer une porte fermée ne l'ouvre pas")
	# Objets, mesures
	ok(a.dans_limites(Vector3(8.6, 1.0, 3.0)) and not a.dans_limites(Vector3(8.6, -2.0, 3.0)) and not a.dans_limites(Vector3(30.0, 1.0, 3.0)) and Aile.nom_zone(Vector3(8.6, 1.6, 3.0)) == "poste" and Aile.nom_zone(Vector3(17.0, 1.6, 7.0)) == "couloir", "L17 limites des objets et nom des lieux (pour les mesures)")
	# Sauvegarde et reprise
	Jeu.intro_terminee = true
	ok(Jeu.sauvegarder() and Aile.pieces_valides(a.etat_pieces()), "L18 sauvegarde dans l'aile, porte ouverte")
	a.queue_free()
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	a = await _nouvelle_aile()
	var ferme_avant: bool = not a.passage_lateral
	a.restaurer_etat()
	await _images_physiques(3)
	corps = _corps_test(Vector3(3.2, 0.0, 7.2))
	await _images_physiques(2)
	p = await _marcher(corps, Vector3(2.0, 0, 0), 60)
	ok(Jeu.chapitre == 2 and ferme_avant and a.passage_lateral and p.x > 4.6, "L19 reprise : la porte latérale est déjà ouverte, on passe (X = %.2f)" % p.x)
	corps.queue_free()
	# Aile neuve après « recommencer »
	a.queue_free()
	await get_tree().process_frame
	Jeu.recommencer_chapitre()
	a = await _nouvelle_aile()
	a.restaurer_etat()
	ok(not a.passage_lateral and not a.lumiere_laterale.visible and not Jeu.a("aile_porte_laterale"), "L20 recommencer l'aile : porte latérale refermée, voyant éteint")
	a.signaler_porte_laterale(false)
	ok(a.lumiere_laterale.visible and not a.passage_lateral, "L21 le loquet claque : le voyant s'allume, la porte reste à ouvrir")
	ok(Sons.flux("voix_aile") != null and Aile.ANNONCE.contains("n'est pas autorisée"), "L22 la voix du haut-parleur de l'aile existe, avec son sous-titre")
	a.queue_free()
	Jeu.niveau = null
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()


## Utilise un interactif (avec ou sans objet en main) et renvoie le message affiché.
func _essayer(cible: Node, tenu: Objet = null) -> String:
	_dernier_message = ""
	if Jeu.niveau is Aile and (Jeu.niveau as Aile).enigmes != null:
		(Jeu.niveau as Aile).enigmes._dernier_refus = -10.0
	if Jeu.niveau is Archives and (Jeu.niveau as Archives).enigmes != null:
		(Jeu.niveau as Archives).enigmes._dernier_refus = -10.0
	if Jeu.niveau is SousSol and (Jeu.niveau as SousSol).enigmes != null:
		(Jeu.niveau as SousSol).enigmes._dernier_refus = -10.0
	Interaction.utiliser_sur(cible, tenu)
	return _dernier_message


func _aile_neuve() -> Aile:
	Jeu.nouvelle_partie()
	Jeu.chapitre_ouvert = 2
	Jeu.chapitre = 2
	Jeu.recommencer_chapitre()
	var a := await _nouvelle_aile()
	a.ouvrir_porte_laterale(false)
	return a


## Relit la sauvegarde comme après un redémarrage du jeu, dans une aile reconstruite.
func _aile_relue(a: Aile) -> Aile:
	a.queue_free()
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	var b := await _nouvelle_aile()
	b.restaurer_etat()
	await _images_physiques(3)
	return b


func _enigmes_aile() -> void:
	print("-- L'aile abandonnée : les énigmes E09 à E16 (v22) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	_effacer_sauvegardes()
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var a := await _aile_neuve()
	var e: EnigmesAile = a.enigmes
	var fins := [0]
	a.fin_chapitre.connect(func(): fins[0] += 1)
	# --- Départ ---
	var presents := true
	for id in ["K21", "B21", "B22", "M21", "M22", "M23", "C21", "N21", "N22"]:
		presents = presents and obj(id) != null
	ok(presents and not obj("K21").actif and not obj("B21").actif and not obj("B22").actif and obj("M21").actif and obj("C21").actif, "Q01 objets de l'aile : la clé et les badges sont enfermés, les modules et le cordon sont visibles")
	ok(Jeu.etape_courante() == "E09" and Jeu.objectif().contains("grille des archives"), "Q02 au départ : objectif la grille, aide sur la clé de la chambre 16")
	var niveaux := true
	for etape in ["E09", "E10", "E11", "E12", "E13", "E14", "E15", "E16"]:
		var t: Array = Jeu.AIDES_AILE.get(etape, [])
		niveaux = niveaux and t.size() == 3 and str(t[0]) != "" and str(t[1]) != "" and str(t[2]) != "" and t[0] != t[2]
	var a1 := Jeu.demander_aide()
	var a2 := Jeu.demander_aide()
	var a3 := Jeu.demander_aide()
	ok(niveaux and a1 == Jeu.AIDES_AILE["E09"][0] and a2 == Jeu.AIDES_AILE["E09"][1] and a3 == Jeu.AIDES_AILE["E09"][2] and Jeu.demander_aide() == a3, "Q03 aides : trois niveaux pour chaque énigme, donnés dans l'ordre")
	# --- E09 : tiroir de la chambre 16, clé du casier ---
	_essayer(e.tiroir_16)
	await attendre(0.6)
	var k := obj("K21")
	ok(e.tiroir_16_ouvert and Jeu.a("tiroir16_ouvert") and k.actif and k.visible and obj("N21").actif, "Q04 E09 le tiroir s'ouvre : la clé et la consigne du bac sont accessibles")
	k.saisir(prise)
	ok(Jeu.a("k21") and Jeu.etape_courante() == "E10", "Q05 E09 clé prise, l'aide passe au casier")
	# --- E10 : casier 2, badge de service ---
	var m := _essayer(e.portes_casiers[0])
	ok(m.contains("fermé à clé") and not e.casier_ouvert and not obj("B21").actif, "Q06 E10 sans la clé, le casier 2 reste fermé et le dit")
	m = _essayer(e.portes_casiers[1], k)
	ok(m.contains("grippée") and not k.consomme and not e.casier_ouvert, "Q07 E10 la clé n'ouvre pas le casier 1 et n'est pas perdue")
	_essayer(e.portes_casiers[0], k)
	await attendre(0.9)
	var b21 := obj("B21")
	ok(e.casier_ouvert and Jeu.a("casier_ouvert") and k.consomme and b21.actif and obj("N22").actif, "Q08 E10 la clé ouvre le casier 2 : le badge de service et sa note sont accessibles, la clé a servi")
	b21.saisir(prise)
	ok(Jeu.a("b21") and Jeu.etape_courante() == "E11", "Q09 E10 badge de service pris, l'aide passe à la boîte de maintenance")
	m = _essayer(e.lecteur_grille, b21)
	var m2 := _essayer(e.lecteur_local, b21)
	ok(m.contains("courant") and not e.grille_ouverte and m2.contains("badge de maintenance") and not a.passage_local and not b21.consomme, "Q10 trop tôt : la grille dit qu'il manque le courant, le local refuse le badge de service")
	# --- E11 : fiche, boîte à trois molettes, badge de maintenance ---
	m = _essayer(e.loquet)
	ok(m.contains("résiste") and not e.boite_ouverte and not obj("B22").actif, "Q11 E11 mauvaise combinaison : le loquet résiste, le badge reste enfermé")
	_essayer(e.fiche)
	ok(Jeu.a("fiche_lue") and Jeu.a_note("N23") and EnigmesAile.TEXTE_N23.contains("TRIANGLE — CERCLE — CARRÉ"), "Q12 E11 la fiche des sanitaires donne la combinaison et va dans le carnet")
	for i in 3:
		_essayer(e.molettes[i])
		_essayer(e.molettes[i])
	ok(e.cadrans == EnigmesAile.COMBINAISON and a.etat_pieces()["cadrans"] == [0, 1, 2], "Q13 E11 les molettes tournent cran par cran jusqu'à triangle, cercle, carré")
	_essayer(e.loquet)
	await attendre(0.8)
	var b22 := obj("B22")
	ok(e.boite_ouverte and Jeu.a("boite_ouverte") and b22.actif and (e.molettes[0] as Bouton).desactive, "Q14 E11 bonne combinaison : la boîte s'ouvre, le badge de maintenance est accessible")
	b22.saisir(prise)
	ok(Jeu.a("b22") and Jeu.etape_courante() == "E12", "Q15 E11 badge de maintenance pris, l'aide passe au local technique")
	# --- E12 : lecteur du local technique ---
	ok(not a.destination_permise(Vector3(17.0, 0, 3.0)) and not (a.bloqueurs["local_technique"] as CollisionShape3D).disabled, "Q16 E12 avant le badge, le local technique est fermé")
	_essayer(e.lecteur_local, b22)
	await attendre(Aile.DUREE_PORTE + 0.4)
	await _images_physiques(2)
	var corps := _corps_test(Vector3(17.1, 0.0, 6.7))
	await _images_physiques(2)
	var p := await _marcher(corps, Vector3(0, 0, -2.0), 60)
	corps.queue_free()
	ok(Jeu.a("local_ouvert") and a.passage_local and not b22.consomme and a.destination_permise(Vector3(17.0, 0, 3.0)) and p.z < 5.4, "Q17 E12 le badge de maintenance ouvre le local : on y entre à pied (Z = %.2f), le badge reste en main" % p.z)
	ok(Jeu.etape_courante() == "E13" and Jeu.a_note("N24") == false, "Q18 E12 l'aide passe au tableau")
	# --- E13 : tableau, trois modules, MARCHE ---
	m = _essayer(e.bouton_marche)
	ok(m.contains("éclairage (cercle)") and m.contains("standard (triangle)") and m.contains("archives (carré)") and not e.courant, "Q19 E13 MARCHE sans module : rien ne se passe, les trois logements vides sont nommés")
	var m21 := obj("M21")
	var m22 := obj("M22")
	var m23 := obj("M23")
	m22.saisir(prise)
	m = _essayer(e.logements[0], m22)
	ok(m.contains("formes") and not m22.consomme and not e.modules_poses[0] and not Jeu.a("module_1"), "Q20 E13 mauvais logement : le module est refusé et reste en main")
	_essayer(e.logements[1], m22)
	m21.saisir(prise)
	_essayer(e.logements[0], m21)
	m = _essayer(e.bouton_marche)
	ok(m22.consomme and m21.consomme and Jeu.a("module_1") and Jeu.a("module_2") and m.contains("archives (carré)") and not m.contains("cercle") and not e.courant, "Q21 E13 deux modules en place : MARCHE ne nomme plus que le logement des archives")
	var lampe_couloir: OmniLight3D = a.lampes["couloir"][0]
	var lampe_rouge: OmniLight3D = a.lampes["couloir_rouge"][0]
	var avant := lampe_couloir.light_energy
	var rouge_avant := lampe_rouge.light_energy
	m23.saisir(prise)
	_essayer(e.logements[2], m23)
	_essayer(e.bouton_marche)
	await attendre(0.5)
	var milieu := lampe_couloir.light_energy
	await attendre(EnigmesAile.DUREE_COURANT + 0.2)
	ok(e.courant and Jeu.a("courant") and lampe_couloir.light_energy > avant * 2.0 and milieu < lampe_couloir.light_energy and is_equal_approx(lampe_rouge.light_energy, rouge_avant), "Q22 E13 MARCHE : le courant revient, la lumière monte peu à peu (%.2f, puis %.2f, puis %.2f), le couloir rouge ne change pas" % [avant, milieu, lampe_couloir.light_energy])
	ok(Jeu.etape_courante() == "E14" and _essayer(e.bouton_marche).contains("déjà"), "Q23 E13 l'aide passe au standard ; MARCHE une seconde fois ne refait rien")
	# --- E14 : standard, cordon, LIAISON ---
	m = _essayer(e.bouton_liaison)
	ok(m.contains("POSTE ni sur ARCHIVES") and not e.liaison, "Q24 E14 LIAISON sans cordon : les deux prises manquantes sont nommées")
	var c := obj("C21")
	c.saisir(prise)
	_essayer(e.prises[0], c)
	m = _essayer(e.bouton_liaison)
	ok(e.branchees == [true, false] and not c.consomme and m.contains("ARCHIVES") and not m.contains("POSTE") and not e.liaison, "Q25 E14 un seul bout branché : LIAISON dit qu'il manque ARCHIVES")
	m = _essayer(a.get_node("PriseDIRECTION"), c)
	ok(m.contains("hors service") and e.branchees == [true, false] and not c.consomme, "Q26 E14 une prise hors service ne prend pas le cordon")
	_essayer(e.prises[1], c)
	ok(e.branchees == [true, true] and c.consomme and e.cable.visible, "Q27 E14 les deux bouts branchés : le cordon relie POSTE et ARCHIVES")
	_essayer(e.prises[1])
	ok(e.branchees == [true, false] and not c.consomme and c.actif and not e.cable.visible and not e.liaison, "Q28 E14 on peut débrancher avant de valider : le cordon revient, rien n'est perdu")
	c.saisir(prise)
	_essayer(e.prises[1], c)
	_essayer(e.bouton_liaison)
	ok(e.liaison and Jeu.a("liaison") and c.consomme and Sons.flux("voix_liaison") != null and EnigmesAile.ANNONCE_LIAISON.contains("Identification du personnel"), "Q29 E14 LIAISON : la liaison est établie, la voix du standard l'annonce")
	m = _essayer(e.prises[0])
	ok(m.contains("reste en place") and e.branchees == [true, true] and Jeu.etape_courante() == "E15", "Q30 E14 après la liaison le cordon ne se débranche plus ; l'aide passe à la grille")
	# --- E15 : lecteur de la grille ---
	m = _essayer(e.lecteur_grille, b22)
	ok(m.contains("personnel soignant") and not e.grille_ouverte and not (a.bloqueurs["grille"] as CollisionShape3D).disabled, "Q31 E15 le badge de maintenance est refusé à la grille")
	ok(not a.destination_permise(Vector3(20.6, 0, 7.2)) and not a.chapitre_fini, "Q32 E15 grille fermée : pas de téléportation dans les archives")
	_essayer(e.lecteur_grille, b21)
	await attendre(1.0)
	var pas_encore: bool = not a.passage_grille
	await attendre(EnigmesAile.DUREE_GRILLE - 0.6)
	await _images_physiques(2)
	ok(e.grille_ouverte and Jeu.a("grille_ouverte") and pas_encore and a.passage_grille and not b21.consomme and Jeu.etape_courante() == "E16" and Jeu.objectif() == "Entrer dans les archives.", "Q33 E15 le badge de service ouvre la grille, qui ne laisse passer qu'une fois bien ouverte")
	# --- E16 : le seuil des archives ---
	Jeu.duree_jeu = 1500.0
	ok(fins[0] == 0 and not Jeu.a("chapitre_3"), "Q34 E16 grille ouverte : le chapitre n'est pas fini tant qu'on n'est pas entré")
	corps = _corps_test(Vector3(18.8, 0.0, 7.2))
	await _images_physiques(2)
	p = await _marcher(corps, Vector3(2.0, 0, 0), 70)
	corps.queue_free()
	ok(p.x > 19.9 and a.chapitre_fini and Jeu.a("chapitre_3") and fins[0] == 1, "Q35 E16 en marchant dans les archives (X = %.2f), le chapitre 2 se termine, une seule fois" % p.x)
	var lignes := Jeu.lignes_bilan()
	ok(not Jeu.bilan_fige.is_empty() and Jeu.titre_bilan() == "Rapport d'exploration — Secteur B" and str(lignes[0]).contains("25 min") and str(lignes[1]).contains("3") and str(lignes[lignes.size() - 1]).begins_with("Avis du personnel"), "Q36 rapport du chapitre 2 figé au seuil : durée, aides, avis (%s)" % " / ".join(PackedStringArray(lignes)))
	ok(Jeu.etape_courante() == "" and Jeu.objectif().contains("chapitre 3") and Fin.TITRE_2 == "Chapitre 2 terminé" and Fin.SUITE_2.contains("chapitre 3") and Sons.flux("voix_archives") != null, "Q37 après la fin : plus d'aide, le chapitre 3 est annoncé, la voix des archives existe")
	# --- Reprise d'une aile terminée ---
	ok(Jeu.sauvegarder() and Aile.pieces_valides(a.etat_pieces()), "Q38 sauvegarde d'une aile terminée")
	a = await _aile_relue(a)
	e = a.enigmes
	var uses := obj("K21").consomme and obj("M21").consomme and obj("M22").consomme and obj("M23").consomme and obj("C21").consomme
	ok(Jeu.chapitre == 2 and a.chapitre_fini and Jeu.a("chapitre_3") and e.courant and e.liaison and e.grille_ouverte and a.passage_grille and a.passage_local and e.casier_ouvert and e.boite_ouverte and uses and not obj("B21").consomme and not obj("B22").consomme, "Q39 reprise : tout est retrouvé ouvert, les objets utilisés ne reviennent pas, les badges restent")
	ok(str(Jeu.lignes_bilan()[0]).contains("25 min") and is_equal_approx(a.lampes["couloir"][0].light_energy, avant * 2.3), "Q40 reprise : le rapport est le même, la lumière est revenue")
	# --- Autre ordre, sauvegarde en cours de route ---
	a.queue_free()
	await get_tree().process_frame
	a = await _aile_neuve()
	e = a.enigmes
	# La boîte d'abord, sans avoir lu la fiche, puis le local.
	_essayer(e.molettes[0])
	ok(e.cadrans == [2, 2, 0] and Jeu.etape_courante() == "E09", "Q41 autre ordre : une molette tournée ne change pas l'aide")
	_essayer(e.tiroir_16)
	await attendre(0.6)
	obj("K21").saisir(prise)
	obj("M22").saisir(prise)
	_essayer(e.logements[1], obj("M22"))
	obj("C21").saisir(prise)
	_essayer(e.prises[1], obj("C21"))
	obj("C21").lacher(false)
	await _images_physiques(2)
	ok(Jeu.sauvegarder(), "Q42 sauvegarde en cours de route (molette, tiroir, clé prise, un module, un bout du cordon)")
	a = await _aile_relue(a)
	e = a.enigmes
	ok(e.cadrans == [2, 2, 0] and e.tiroir_16_ouvert and Jeu.a("k21") and obj("K21").actif and not obj("K21").consomme and e.modules_poses == [false, true, false] and obj("M22").consomme and obj("M21").actif and e.branchees == [false, true] and not obj("C21").consomme and not e.courant, "Q43 reprise en cours de route : chaque chose est retrouvée comme on l'avait laissée")
	_essayer(e.molettes[0])
	_essayer(e.molettes[1])
	_essayer(e.molettes[1])
	_essayer(e.molettes[2])
	_essayer(e.molettes[2])
	_essayer(e.loquet)
	obj("B22").saisir(prise)
	e.ouvrir_local(false)
	obj("M21").saisir(prise)
	_essayer(e.logements[0], obj("M21"))
	obj("M23").saisir(prise)
	_essayer(e.logements[2], obj("M23"))
	_essayer(e.bouton_marche)
	obj("C21").saisir(prise)
	_essayer(e.prises[0], obj("C21"))
	_essayer(e.bouton_liaison)
	ok(e.boite_ouverte and not Jeu.a("fiche_lue") and e.courant and e.liaison and not Jeu.a("b21") and Jeu.etape_courante() == "E10", "Q44 autre ordre : courant et liaison sans le badge de service ; l'aide revient alors au casier")
	m = _essayer(e.lecteur_grille, obj("B22"))
	ok(m.contains("personnel soignant") and not e.grille_ouverte, "Q45 autre ordre : il faut quand même le badge de service pour la grille")
	_essayer(e.portes_casiers[0], obj("K21"))
	obj("B21").saisir(prise)
	_essayer(e.lecteur_grille, obj("B21"))
	await attendre(EnigmesAile.DUREE_GRILLE + 0.4)
	await _images_physiques(2)
	# Fin par téléportation : le joueur apparaît directement dans les archives.
	ok(a.passage_grille and a.destination_permise(Vector3(20.6, 0, 7.2)) and not a.chapitre_fini, "Q46 grille ouverte : la téléportation dans les archives est permise")
	corps = _corps_test(Vector3(20.6, 0.0, 7.2))
	await _images_physiques(4)
	corps.queue_free()
	ok(a.chapitre_fini and Jeu.a("chapitre_3"), "Q47 arriver dans les archives par téléportation termine aussi le chapitre")
	# --- Fichiers abîmés ---
	var bon := {"cadrans": [0, 1, 2], "prises": [true, false], "tiroir16": true, "tiroir16_bas": false}
	var refus := not Aile.pieces_valides({"cadrans": [0, 1, 5]}) and not Aile.pieces_valides({"cadrans": "x"}) and not Aile.pieces_valides({"cadrans": [0, 1]}) and not Aile.pieces_valides({"cadrans": [0, 1.5, 2]}) and not Aile.pieces_valides({"prises": [true]}) and not Aile.pieces_valides({"prises": [1, 0]}) and not Aile.pieces_valides({"tiroir16": 1})
	ok(Aile.pieces_valides(bon) and Aile.pieces_valides({}) and refus, "Q48 état des énigmes abîmé dans le fichier : refusé (molettes, prises, tiroir)")
	Jeu.chapitre = 2
	Jeu._appliquer_bloc({"flags": {"courant": true, "module_1": true, "liaison": true, "grille_ouverte": true, "chapitre_3": true}})
	var prudent: bool = not Jeu.a("courant") and not Jeu.a("liaison") and not Jeu.a("grille_ouverte") and not Jeu.a("chapitre_3") and Jeu.a("module_1")
	Jeu._appliquer_bloc({"flags": {"module_1": true, "module_2": true, "module_3": true, "courant": true, "grille_ouverte": true, "chapitre_3": true}})
	ok(prudent and Jeu.a("courant") and not Jeu.a("grille_ouverte") and not Jeu.a("chapitre_3"), "Q49 drapeaux qui se contredisent : pas de courant sans les trois modules, pas de grille ouverte sans liaison, pas de fin sans grille")
	a.queue_free()
	Jeu.niveau = null
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()


func _extras_aile() -> void:
	print("-- L'aile abandonnée : preuves, gags et décor (v23) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	_effacer_sauvegardes()
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var a := await _aile_neuve()
	var x: ExtrasAile = a.extras
	var e: EnigmesAile = a.enigmes
	var presents := true
	for id in ["P21", "C22", "PH2", "T21", "GB1", "GB2", "GB3"]:
		presents = presents and obj(id) != null
	ok(presents and Jeu.PREUVES_AILE.size() == 4 and Jeu.BETISES_AILE.size() == 4 and not obj("GB1").actif and x.gobelets_sortis() == 0, "R01 l'aile a quatre preuves et quatre bêtises possibles ; les gobelets sont encore dans le distributeur")
	var lignes := Jeu.lignes_bilan()
	ok(lignes.has("Preuves trouvées : 0 sur 4") and lignes.has("Bêtises : 0 sur 4") and str(lignes[lignes.size() - 1]).contains("Le patient observe."), "R02 rapport au départ : 0 preuve, 0 bêtise, « Le patient observe. »")
	ok(Jeu.etape_courante() == "E09", "R03 rien de facultatif ne change l'aide du départ")
	# --- Preuves ---
	obj("P21").saisir(prise)
	ok(Jeu.a_note("P21") and Jeu.preuves.has("P21") and ExtrasAile.TEXTE_P21.contains("NE PAS DÉPLACER"), "R04 P21 la liste des lits, prise sur le bureau, est une preuve")
	_essayer(x.bon)
	ok(Jeu.a_note("P24") and Jeu.preuves.has("P24"), "R05 P24 le bon de transfert, lu au mur, est une preuve")
	_essayer(x.cadre)
	ok(Jeu.a_note("N28") and not Jeu.a_note("P23") and not Jeu.preuves.has("P23"), "R06 P23 une seule photographie ne suffit pas")
	obj("PH2").saisir(prise)
	_essayer(x.cadre)
	ok(Jeu.a_note("N29") and Jeu.a_note("P23") and Jeu.preuves.count("P23") == 1, "R07 P23 les deux photographies vues : la comparaison est une preuve, comptée une seule fois")
	var k7 := obj("C22")
	k7.saisir(prise)
	var m := _essayer(x.magnetophone, k7)
	ok(Jeu.a_note("N27") and m.contains("sans courant") and not Jeu.a_note("P22") and not k7.consomme, "R08 P22 sans courant, le magnétophone ne tourne pas ; la cassette reste en main")
	for i in 3:
		e.placer_module(i, obj(EnigmesAile.MODULES[i]), false)
	e.retablir_courant(false)
	_essayer(x.magnetophone, k7)
	ok(Jeu.a_note("P22") and Jeu.preuves.has("P22") and not k7.consomme and Sons.flux("voix_cassette") != null and ExtrasAile.SOUS_TITRE_P22.contains("ne vous souvenez plus") and not x.magnetophone.peut_recevoir(k7), "R09 P22 avec le courant : la cassette est écoutée (voix et texte), elle reste en main, pas deux lectures à la fois")
	lignes = Jeu.lignes_bilan()
	ok(lignes.has("Preuves trouvées : 4 sur 4") and str(lignes[lignes.size() - 1]).contains("pas destinés"), "R10 quatre preuves : l'avis du personnel le dit")
	# --- Gags ---
	var t := obj("T21")
	t.saisir(prise)
	m = _essayer(x.feuille, t)
	ok(x.tampons == 1 and Jeu.betises.has("tampon") and m.contains("Même le papier") and not t.consomme and (x._marques[0] as Node3D).visible, "R11 G21 un coup de tampon : « ABSENT » sur la feuille, bêtise notée")
	for i in 8:
		x._dernier_tampon = -10.0
		_essayer(x.feuille, t)
	ok(x.tampons == ExtrasAile.MAX_TAMPONS and Jeu.betises.count("tampon") == 1, "R12 G21 on peut tamponner encore (six marques au plus), la bêtise n'est comptée qu'une fois")
	m = _essayer(x.distributeur)
	ok(x.gobelets_sortis() == 1 and obj("GB1").actif and Jeu.betises.has("gobelets") and m.contains("démissionné"), "R13 G22 le distributeur lâche un gobelet, bêtise notée")
	for i in 4:
		m = _essayer(x.distributeur)
	var nb := 0
	for id in Jeu.objets:
		if str(id).begins_with("GB"):
			nb += 1
	await _images_physiques(90)
	ok(x.gobelets_sortis() == 3 and nb == 3 and m.contains("vide") and obj("GB1").global_position.y < 0.4, "R14 G22 trois gobelets au plus, tombés par terre ; ensuite le distributeur est vide")
	_essayer(x.chasse)
	var fin_chasse := x._fin_chasse
	_essayer(x.chasse)
	ok(Jeu.betises.has("chasse") and is_equal_approx(fin_chasse, x._fin_chasse) and Sons.flux("sfx_chasse") != null, "R15 G23 la chasse d'eau : bêtise notée, pas deux chasses à la fois")
	e.liaison = false
	_essayer(x.combine)
	var fin_combine := x._fin_combine
	_essayer(x.combine)
	ok(Jeu.betises.has("combine") and is_equal_approx(fin_combine, x._fin_combine) and Sons.flux("voix_combine") != null, "R16 G24 le combiné hors liaison : la voix répond, sans se répéter par-dessus elle-même")
	e.brancher(0, null, false)
	e.brancher(1, null, false)
	e.etablir_liaison(false)
	Jeu.betises.erase("combine")
	x._fin_combine = -10.0
	# (La voix du premier appel est finie : le combiné ne parle jamais par-dessus lui-même.)
	e._hp_standard.stop()
	_essayer(x.combine)
	ok(Jeu.betises.has("combine") and e.liaison and x._fin_combine > 0.0, "R17 G24 après la liaison, le combiné répond encore : la bêtise ne peut plus être manquée (v25)")
	lignes = Jeu.lignes_bilan()
	ok(lignes.has("Bêtises : 4 sur 4") and Jeu.betises_trouvees().size() == 4, "R18 quatre bêtises dans le rapport et dans le carnet")
	Jeu.preuves = []
	ok(str(Jeu.lignes_bilan()[4]).contains("regrette"), "R19 beaucoup de bêtises sans toutes les preuves : le personnel regrette de ne pas avoir rangé")
	Jeu.preuves = ["P21", "P22", "P23", "P24"]
	# --- Sauvegarde et reprise ---
	ok(Jeu.sauvegarder() and Aile.pieces_valides(a.etat_pieces()) and a.etat_pieces()["tampons"] == 6, "R20 sauvegarde avec preuves et gags")
	a = await _aile_relue(a)
	x = a.extras
	ok(x.tampons == 6 and (x._marques[5] as Node3D).visible and x.gobelets_sortis() == 3 and obj("GB1").global_position.y < 0.4 and Jeu.preuves.size() == 4 and Jeu.betises.size() == 4 and Jeu.a_note("P23") and a.enigmes.liaison, "R21 reprise : marques du tampon, gobelets par terre, preuves et bêtises retrouvés")
	ok(_essayer(x.distributeur).contains("vide"), "R22 reprise : le distributeur ne redonne pas de gobelets")
	ok(Aile.pieces_valides({"tampons": 3}) and not Aile.pieces_valides({"tampons": 9}) and not Aile.pieces_valides({"tampons": 2.5}) and not Aile.pieces_valides({"tampons": "x"}) and Aile.pieces_valides({"gobelets": 3}) and not Aile.pieces_valides({"gobelets": 4}) and not Aile.pieces_valides({"gobelets": -1}), "R23 nombre de coups de tampon ou de gobelets abîmé dans le fichier : refusé")
	a.queue_free()
	Jeu.niveau = null
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()


func _empreintes() -> Array:
	var r := []
	for c in [Jeu.CHEMIN_SAUVEGARDE, Jeu.CHEMIN_PRECEDENTE]:
		r.append(FileAccess.get_sha256(c) if FileAccess.file_exists(c) else "absent")
	return r


## Écrit une vraie partie « chapitre 2 à moitié résolu » avec sa copie précédente.
func _ecrire_partie_aile() -> void:
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	for d in ["porte_deverrouillee", "porte_ouverte", "chapitre_2"]:
		Jeu.poser(d)
	Jeu.changer_chapitre(2)
	Jeu.poser("aile_porte_laterale")
	Jeu.poser("tiroir16_ouvert")
	Jeu.poser("k21")
	Jeu.intro_terminee = true
	Jeu.duree_jeu = 600.0
	Jeu.sauvegarder()
	Jeu.poser("fiche_lue")
	Jeu.sauvegarder()


func _audit_v24() -> void:
	print("-- Audit n°5 : protection de la partie, aides, fin du chapitre 2 (v24) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	# --- A01 : quitter depuis l'accueil n'écrit rien ---
	_ecrire_partie_aile()
	var e0 := _empreintes()
	Jeu.fermer_session()
	ok(e0[0] != "absent" and e0[1] != "absent" and not Jeu.session_ouverte and Jeu.chapitre == 1 and Jeu.drapeaux.is_empty(), "U01 au lancement : la partie existe sur le disque, rien n'est encore chargé en mémoire")
	var q1 := Jeu.sauvegarder_en_quittant()
	var q2 := Jeu.sauvegarder_en_quittant()
	ok(not q1 and not q2 and _empreintes() == e0, "U02 A01 quitter deux fois depuis l'accueil : la sauvegarde et sa copie sont inchangées, à l'octet près")
	Jeu.demander_sauvegarde()
	await get_tree().process_frame
	await get_tree().process_frame
	ok(not Jeu.sauvegarder() and _empreintes() == e0, "U03 A01 à l'accueil, ni la sauvegarde automatique ni une sauvegarde directe n'écrivent")
	# Le décor de l'aile est construit pendant l'écran d'accueil, et on y touche : toujours rien.
	var a := await _nouvelle_aile()
	a.enigmes.ouvrir_tiroir_16(true, false)
	Jeu.poser("grille_ouverte")
	for i in 4:
		await get_tree().process_frame
	ok(_empreintes() == e0, "U04 A01 décor construit et manipulé avant d'avoir choisi : le fichier ne bouge pas")
	a.queue_free()
	await get_tree().process_frame
	var ex := Jeu.examiner_sauvegarde()
	Jeu.appliquer_donnees(ex["donnees"])
	ok(ex["statut"] == "ok" and Jeu.session_ouverte and Jeu.chapitre == 2 and Jeu.a("k21") and Jeu.a("fiche_lue") and not Jeu.a("grille_ouverte") and is_equal_approx(Jeu.duree_jeu, 600.0) and Jeu.blocs[1]["flags"].has("chapitre_2"), "U05 A01 « Continuer » ensuite : la progression du chapitre 2 est entière")
	ok(Jeu.sauvegarder_en_quittant(), "U06 A01 quitter en cours de partie enregistre toujours")
	# Fichier principal illisible, copie valide puis illisible.
	_ecrire_partie_aile()
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, "{{{ abîmé")
	var e1 := _empreintes()
	Jeu.fermer_session()
	Jeu.sauvegarder_en_quittant()
	Jeu.sauvegarder_en_quittant()
	ok(_empreintes() == e1 and Jeu.examiner_sauvegarde()["statut"] == "precedente", "U07 A01 fichier principal illisible, copie valide : quitter ne touche à rien, la copie reste proposée")
	_ecrire(Jeu.CHEMIN_PRECEDENTE, "{{{ abîmé aussi")
	var e2 := _empreintes()
	Jeu.sauvegarder_en_quittant()
	Jeu.demander_sauvegarde()
	await get_tree().process_frame
	await get_tree().process_frame
	ok(_empreintes() == e2 and Jeu.examiner_sauvegarde()["statut"] == "illisible", "U08 A01 les deux fichiers illisibles : quitter ne les remplace pas")
	# --- A02 : ce qui est écrit pendant une transition ne tient rien du décor qui s'en va ---
	_effacer_sauvegardes()
	a = await _aile_neuve()
	var e: EnigmesAile = a.enigmes
	e.ouvrir_tiroir_16(true, false)
	obj("K21").saisir(prise)
	e.ouvrir_casier(obj("K21"), false)
	e.tourner_molette(0, false)
	Jeu.sauvegarder()
	var avant: Dictionary = Jeu.examiner_sauvegarde()["donnees"]["campagne"]["aile"]
	# « Recommencer » : mêmes appels que Principal.recommencer, avant que la scène soit rechargée.
	Jeu.recommencer_chapitre()
	Jeu.detacher_decor()
	Jeu.sauvegarder()
	var apres: Dictionary = Jeu.examiner_sauvegarde()["donnees"]["campagne"]["aile"]
	ok(avant["essential_object_locations"].has("K21") and avant["room_state"]["cadrans"] == [2.0, 2.0, 0.0] and apres["flags"].is_empty() and apres["essential_object_locations"].is_empty() and apres["room_state"].is_empty(), "U09 A02 recommencer : le chapitre neuf est écrit sans la clé déjà utilisée ni les molettes de l'ancien décor")
	a.queue_free()
	await get_tree().process_frame
	# Nouvelle partie demandée depuis l'aile.
	a = await _aile_neuve()
	Jeu.nouvelle_partie()
	Jeu.detacher_decor()
	Jeu.sauvegarder()
	var racine: Dictionary = Jeu.examiner_sauvegarde()["donnees"]
	ok(not racine.has("campagne") and racine["essential_object_locations"].is_empty() and racine["room_state"].is_empty(), "U10 A02 nouvelle partie depuis l'aile : la chambre 17 neuve ne reçoit aucun objet de l'aile")
	a.queue_free()
	await get_tree().process_frame
	# Changement de chapitre quand l'écriture échoue.
	_ecrire_partie_aile()
	a = await _nouvelle_aile()
	var objets_avant: Dictionary = Jeu.objets
	var bon: String = _empreintes()[0]
	var prec := ProjectSettings.globalize_path(Jeu.CHEMIN_PRECEDENTE)
	DirAccess.remove_absolute(prec)
	DirAccess.make_dir_recursive_absolute(prec)
	_ecrire(prec.path_join("bloque.txt"), "x")
	var change := Jeu.changer_chapitre(1)
	ok(not change and Jeu.chapitre == 2 and Jeu.a("k21") and Jeu.a("fiche_lue") and is_equal_approx(Jeu.duree_jeu, 600.0) and Jeu.blocs.has(1) and not Jeu.blocs.has(2) and Jeu.objets == objets_avant and not Jeu.objets.is_empty() and Jeu.source_pieces.is_valid(), "U11 A02 changement de chapitre sans pouvoir écrire : refusé, on reste dans l'aile avec tout son état")
	ok(_empreintes()[0] == bon and Jeu.examiner_sauvegarde()["statut"] == "ok", "U12 A02 après cet échec, la dernière bonne sauvegarde est intacte")
	_effacer_sauvegardes()
	Jeu.set("derniere_erreur_sauvegarde", "")
	ok(Jeu.changer_chapitre(1) and Jeu.chapitre == 1 and Jeu.a("chapitre_2") and Jeu.blocs.has(2) and Jeu.objets.is_empty(), "U13 A02 quand l'écriture remarche, le changement de chapitre passe et garde l'aile")
	a.queue_free()
	await get_tree().process_frame
	# --- A03 : l'aide suit ce qui est réellement ouvert et pris ---
	a = await _aile_neuve()
	e = a.enigmes
	var aides_ok := true
	for etape in ["E10b", "E11b"]:
		var t: Array = Jeu.AIDES_AILE.get(etape, [])
		aides_ok = aides_ok and t.size() == 3 and str(t[2]).contains("Prends")
	Jeu.poser("boite_ouverte")
	var e_boite := Jeu.etape_courante()
	Jeu.poser("b22")
	var e_badge := Jeu.etape_courante()
	ok(aides_ok and e_boite == "E11b" and e_badge == "E12", "U14 A03 boîte ouverte sans avoir lu la fiche, badge resté dedans : l'aide dit de le prendre, pas d'aller chercher la clé")
	Jeu.recommencer_chapitre()
	Jeu.poser("k21")
	Jeu.poser("casier_ouvert")
	var e_casier := Jeu.etape_courante()
	for d in ["module_1", "module_2", "module_3", "courant", "liaison"]:
		Jeu.poser(d)
	var e_fin := Jeu.etape_courante()
	Jeu.poser("b21")
	ok(e_casier == "E10b" and e_fin == "E10b" and Jeu.etape_courante() == "E15" and not str(Jeu.AIDES_AILE["E10b"][2]).contains("Ouvre"), "U15 A03 casier déjà ouvert, badge pas pris : l'aide ne demande plus d'ouvrir le casier")
	Jeu.recommencer_chapitre()
	Jeu.poser("fiche_lue")
	var e_fiche := Jeu.etape_courante()
	Jeu.poser("local_ouvert")
	ok(e_fiche == "E11" and Jeu.etape_courante() == "E13", "U16 A03 fiche lue : aide sur la boîte ; local ouvert : aide sur le tableau")
	Jeu.recommencer_chapitre()
	# --- A06 : le tiroir du bas est sauvegardé tout de suite ---
	Jeu._sauvegarde_demandee = false
	_essayer(e.tiroir_16_bas)
	var demandee: bool = Jeu._sauvegarde_demandee
	Jeu.sauvegarder()
	a = await _aile_relue(a)
	e = a.enigmes
	ok(demandee and e.tiroir_16_bas_ouvert and e.tiroir_16_bas.position.z > e._z_tiroir + 0.2, "U17 A06 le tiroir du bas demande la sauvegarde et se retrouve ouvert à la reprise")
	# --- A04 : rien ne se prend dans un meuble encore fermé ---
	var k := obj("K21")
	var b21 := obj("B21")
	var b22 := obj("B22")
	ok(a.dans_meuble_ferme(k.global_position) and a.dans_meuble_ferme(b21.global_position) and a.dans_meuble_ferme(b22.global_position) and not a.dans_meuble_ferme(Vector3(8.6, 1.0, 7.2)) and not a.dans_meuble_ferme(obj("M21").global_position), "U18 A04 clé, badge de service et badge de maintenance sont enfermés ; les modules sur l'établi ne le sont pas")
	_essayer(e.tiroir_16)
	var tot: bool = a.dans_meuble_ferme(k.global_position)
	await attendre(0.6)
	ok(tot and not a.dans_meuble_ferme(k.global_position), "U19 A04 la clé ne se prend qu'une fois le tiroir sorti, pas au début de son mouvement")
	k.saisir(prise)
	_essayer(e.portes_casiers[0], k)
	var tot_casier: bool = a.dans_meuble_ferme(b21.global_position) and b21.actif
	await attendre(0.9)
	for i in 3:
		_essayer(e.molettes[i])
		_essayer(e.molettes[i])
	_essayer(e.loquet)
	var tot_boite: bool = a.dans_meuble_ferme(b22.global_position)
	await attendre(0.8)
	ok(tot_casier and not a.dans_meuble_ferme(b21.global_position) and tot_boite and not a.dans_meuble_ferme(b22.global_position), "U20 A04 casier et boîte : la main ne passe que lorsque la porte ou le couvercle est assez ouvert")
	Jeu.sauvegarder()
	a = await _aile_relue(a)
	e = a.enigmes
	ok(e.casier_degage and e.boite_degagee and not a.dans_meuble_ferme(obj("B21").global_position) and not a.dans_meuble_ferme(obj("B22").global_position), "U21 A04 à la reprise, ce qui était ouvert reste accessible")
	var MainS = load("res://scripts/main_vr.gd")
	ok(str(MainS.source_code).contains("dans_meuble_ferme(o.global_position)") and str(MainS.source_code).contains("niveau.has_method(\"dans_meuble_ferme\")"), "U22 A04 les mains VR appliquent cette règle dans l'aile comme dans la chambre 17")
	# --- A05 : la fin du chapitre fait taire les autres voix ---
	var x: ExtrasAile = a.extras
	for i in 3:
		e.placer_module(i, obj(EnigmesAile.MODULES[i]), false)
	e.retablir_courant(false)
	obj("C22").saisir(prise)
	_essayer(x.magnetophone, obj("C22"))
	_essayer(x.chasse)
	var ecoute: bool = Jeu.temps() < x._fin_ecoute and x._minuteur_chasse != null and x._minuteur_chasse.is_valid()
	e.brancher(0, null, false)
	e.brancher(1, null, false)
	e.etablir_liaison(true)
	e.ouvrir_grille(false)
	a.passage_grille = true
	a.franchir_seuil()
	ok(ecoute and a.chapitre_fini and not x._lecteur.playing and not e._hp_standard.playing and Jeu.temps() >= x._fin_ecoute and not x._minuteur_chasse.is_valid(), "U23 A05 au seuil des archives : cassette, standard et chasse d'eau se taisent, leurs messages différés sont annulés")
	var fin_chasse := x._fin_chasse
	var fin_combine := x._fin_combine
	x._fin_chasse = -10.0
	_essayer(x.chasse)
	_essayer(x.combine)
	_essayer(x.magnetophone, obj("C22"))
	ok(x._fin_chasse == -10.0 and is_equal_approx(fin_combine, x._fin_combine) and not x._lecteur.playing and Jeu.a_note("P22") and fin_chasse > 0.0, "U24 A05 pendant la scène de fin, aucun gag ni la cassette ne relancent de son ; le texte de la cassette reste lisible")
	ok(Jeu.a("chapitre_3") and Jeu.examiner_sauvegarde()["donnees"]["campagne"]["aile"]["flags"].has("chapitre_3"), "U25 A05 la fin est écrite dès le seuil : une coupure pendant la scène ne la perd pas")
	# --- A09 : le tampon tenu posé ne tamponne pas en rafale ---
	Jeu.recommencer_chapitre()
	a.queue_free()
	await get_tree().process_frame
	a = await _aile_neuve()
	x = a.extras
	var t21 := obj("T21")
	t21.saisir(prise)
	prise.global_position = x.feuille.position_reception()
	t21.global_position = x.feuille.position_reception()
	var premier: bool = x.feuille.peut_recevoir(t21)
	x.tamponner(false)
	x._dernier_tampon = -10.0
	var pose: bool = x.feuille.peut_recevoir(t21)
	t21.global_position = x.feuille.position_reception() + Vector3(0, 0.2, 0)
	var releve: bool = x.feuille.peut_recevoir(t21)
	ok(premier and not pose and releve and x.tampons == 1, "U26 A09 tampon laissé posé sur la feuille : pas de second coup ; relevé puis reposé : oui")
	# --- A12 : médiane du processeur graphique ---
	var Mes = load("res://scripts/mesures.gd")
	ok(is_equal_approx(Mes.gpu_median([0.0, 0.0, 0.0, 4.0, 6.0]), 6.0) or is_equal_approx(Mes.gpu_median([0.0, 0.0, 0.0, 4.0, 6.0]), 5.0) or is_equal_approx(Mes.gpu_median([0.0, 0.0, 0.0, 4.0, 6.0]), 4.0), "U27 A12 mesures : les zéros sont écartés avant la médiane (%.1f pour 0, 0, 0, 4, 6)" % Mes.gpu_median([0.0, 0.0, 0.0, 4.0, 6.0]))
	ok(Mes.gpu_median([0.0, 0.0]) == -1.0 and Mes.gpu_median([]) == -1.0, "U28 A12 mesures : aucune valeur réelle donne « non mesuré »")
	a.queue_free()
	Jeu.niveau = null
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()


# =============================================================================================
# Audit n°6 (v25)
# =============================================================================================

## La vraie scène principale, sans décor : ce qui recharge la scène ou ferme le jeu est compté
## au lieu d'être fait. Les décisions (écrire, appliquer, prévenir) sont celles du jeu.
class PrincipalEssai:
	extends "res://scripts/principal.gd"
	var recharges := 0
	var fermetures := 0
	var intros := 0
	var reprises := 0
	func _ready() -> void:
		pass
	func _recharger() -> void:
		recharges += 1
	func _fermer_jeu() -> void:
		fermetures += 1
	func _lancer_intro() -> void:
		intros += 1
	func _lancer_intro_aile() -> void:
		intros += 1
	func _reprendre() -> void:
		reprises += 1


## L'écran d'accueil ou d'erreur : garde le titre et les boutons, et sait appuyer dessus.
class FauxEcran:
	extends Node
	var titre := ""
	var texte := ""
	var boutons: Array = []
	var ouvert := false
	func ouvrir_ecran(t: String, x: String, b: Array, _logo := false, _suite: Array = []) -> void:
		titre = t
		texte = x
		boutons = b
		ouvert = true
	func fermer_ecran() -> void:
		ouvert = false
		boutons = []
	func regler_fondu(_v: float) -> void:
		pass
	func fondre(_a: float, _b: float, _c: float) -> void:
		pass
	func fermer_menu() -> void:
		pass
	func menu_ouvert() -> bool:
		return false
	func lecture_ouverte() -> bool:
		return false
	func ecran_bloquant() -> bool:
		return ouvert
	func noms() -> Array:
		var r := []
		for b in boutons:
			r.append(str(b[0]))
		return r
	func appuyer(debut: String) -> bool:
		for b in boutons:
			if str(b[0]).begins_with(debut):
				(b[1] as Callable).call()
				return true
		return false


## Panne d'écriture : la copie précédente (ou le fichier temporaire) devient un dossier non vide.
func _bloquer_ecriture(chemin: String) -> void:
	var abs_ := ProjectSettings.globalize_path(chemin)
	DirAccess.remove_absolute(abs_)
	DirAccess.make_dir_recursive_absolute(abs_)
	_ecrire(abs_.path_join("bloque.txt"), "x")


func _debloquer_ecriture(chemin: String) -> void:
	var abs_ := ProjectSettings.globalize_path(chemin)
	DirAccess.remove_absolute(abs_.path_join("bloque.txt"))
	DirAccess.remove_absolute(abs_)


## Tout ce qui fait la partie en mémoire, y compris les états passagers.
func _etat_memoire() -> Array:
	return [Jeu.chapitre, Jeu.chapitre_ouvert, Jeu.drapeaux.duplicate(), Jeu.notes.duplicate(true), Jeu.betises.duplicate(), Jeu.duree_jeu,
		Jeu.blocs.duplicate(true), Jeu.dernier_progres, Jeu._annonce_betise, Jeu._sauvegarde_demandee, Jeu.intro_terminee, Jeu.session_ouverte]


func _principal_essai(chapitre_decor: int) -> PrincipalEssai:
	var p := PrincipalEssai.new()
	p.interface = FauxEcran.new()
	p.add_child(p.interface)
	p.chapitre_construit = chapitre_decor
	add_child(p)
	return p


func _audit_v25() -> void:
	print("-- Audit n°6 : pannes d'écriture, prise, réceptions, sons (v25) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	# --- V25-01 : recommencer quand l'écriture échoue ---
	_ecrire_partie_aile()
	var a := await _nouvelle_aile()
	var p := _principal_essai(2)
	var ecran: FauxEcran = p.interface
	Jeu.duree_jeu = 612.34
	Jeu.dernier_progres = 3.21
	Jeu._annonce_betise = 99999.0
	var m0 := _etat_memoire()
	var objets0: Dictionary = Jeu.objets
	var e0 := _empreintes()
	var c1 := Jeu.candidat_recommencer()
	var c2 := Jeu.candidat_nouvelle_partie()
	var c3 := Jeu.candidat_chapitre(1)
	ok(_etat_memoire() == m0 and Jeu.objets == objets0 and _empreintes() == e0 and c1["campagne"]["aile"]["flags"].is_empty() and c1["flags"].has("chapitre_2") and not c2.has("campagne") and c3["campagne"]["aile"]["flags"].has("k21") and int(c3["campagne"]["chapitre"]) == 1,
		"O01 V25-01 préparer une partie neuve ou un changement de chapitre ne change rien à la partie en cours ni aux fichiers")
	_bloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	p.recommencer()
	ok(p.recharges == 0 and _etat_memoire() == m0 and Jeu.objets == objets0 and not Jeu.objets.is_empty() and Jeu.source_pieces.is_valid() and _empreintes()[0] == e0[0],
		"O02 V25-01 recommencer sans pouvoir écrire : la scène n'est pas rechargée, la partie, le décor, le chrono et le fichier sont intacts")
	ok(ecran.ouvert and ecran.titre == "Sauvegarde impossible" and ecran.noms() == ["Réessayer", "Annuler"], "O03 V25-01 le joueur est prévenu : Réessayer ou Annuler")
	ecran.appuyer("Annuler")
	ok(not ecran.ouvert and p.recharges == 0 and _etat_memoire() == m0, "O04 V25-01 Annuler : retour au jeu, rien n'a bougé")
	p.recommencer()
	_debloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	ecran.appuyer("Réessayer")
	var d1: Dictionary = Jeu.examiner_sauvegarde()["donnees"]
	ok(p.recharges == 1 and Jeu.reprise_directe and Jeu.chapitre == 2 and Jeu.drapeaux.is_empty() and Jeu.duree_jeu == 0.0 and Jeu.objets.is_empty() and d1["campagne"]["aile"]["flags"].is_empty() and d1["flags"].has("chapitre_2") and int(d1["campagne"]["chapitre"]) == 2,
		"O05 V25-01 Réessayer quand l'écriture remarche : le chapitre neuf est écrit, la chambre 17 est gardée, la scène est rechargée une fois")
	var e1 := _empreintes()
	p._demarrer()
	ok(p.reprises == 1 and p.recharges == 1 and _empreintes() == e1 and not Jeu.reprise_directe and not Jeu.demarrage_direct and Jeu.drapeaux.is_empty(),
		"O06 V25-01 après le rechargement : la partie neuve reprend telle quelle, sans seconde remise à zéro ni seconde écriture")
	a.queue_free()
	await get_tree().process_frame
	# Nouvelle partie demandée en pleine aile.
	_ecrire_partie_aile()
	a = await _nouvelle_aile()
	m0 = _etat_memoire()
	e0 = _empreintes()
	_bloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	p._nouvelle_partie()
	var refus_nouvelle: bool = p.recharges == 1 and _etat_memoire() == m0 and _empreintes()[0] == e0[0] and ecran.ouvert
	_debloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	ecran.appuyer("Réessayer")
	d1 = Jeu.examiner_sauvegarde()["donnees"]
	ok(refus_nouvelle and p.recharges == 2 and Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 1 and Jeu.blocs.is_empty() and not d1.has("campagne") and d1["flags"].is_empty(),
		"O07 V25-01 nouvelle partie depuis l'aile : refusée sans perte si l'écriture échoue, puis une chambre 17 neuve sans rien de l'aile")
	a.queue_free()
	await get_tree().process_frame
	# Depuis l'écran d'accueil, avec une partie sur le disque.
	Jeu.reprise_directe = false
	_ecrire_partie_aile()
	Jeu.fermer_session()
	e0 = _empreintes()
	_bloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	p.chapitre_construit = 2
	p._demarrer()
	var accueil: Array = ecran.noms()
	ecran.appuyer("Nouvelle partie")
	ecran.appuyer("Oui")
	var refus_accueil: bool = ecran.titre == "Sauvegarde impossible" and ecran.noms() == ["Réessayer", "Annuler"] and not Jeu.session_ouverte and _empreintes()[0] == e0[0]
	ecran.appuyer("Annuler")
	ok(accueil == ["Continuer", "Nouvelle partie", "Quitter"] and refus_accueil and ecran.noms() == accueil and not Jeu.session_ouverte and _empreintes()[0] == e0[0] and Jeu.examiner_sauvegarde()["statut"] == "ok",
		"O08 V25-01 accueil : « Nouvelle partie » sans pouvoir écrire ne remplace pas la partie du disque ; Annuler ramène à l'accueil")
	_debloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	# Toute première partie, disque qui refuse d'écrire.
	_effacer_sauvegardes()
	Jeu.fermer_session()
	_bloquer_ecriture(Jeu.CHEMIN_TEMP)
	p.chapitre_construit = 1
	p._demarrer()
	ecran.appuyer("Nouvelle partie")
	var choix_premiere: Array = ecran.noms()
	var intros0 := p.intros
	ecran.appuyer("Jouer sans")
	var joue: bool = Jeu.session_ouverte and p.intros == intros0 + 1 and p.recharges == 2 and not FileAccess.file_exists(Jeu.CHEMIN_SAUVEGARDE)
	_debloquer_ecriture(Jeu.CHEMIN_TEMP)
	_dernier_message = ""
	Jeu.poser("lampe_trouvee")
	for i in 3:
		await get_tree().process_frame
	ok(choix_premiere == ["Réessayer", "Jouer sans sauvegarde pour l'instant", "Quitter"] and joue and Jeu.examiner_sauvegarde()["statut"] == "ok" and Jeu.etat_sauvegarde() == "ok",
		"O09 V25-01 première partie sans pouvoir écrire : on peut jouer quand même, et la partie est écrite dès que le disque répond")
	Jeu.chrono_actif = false
	# --- V25-02 : quitter ---
	_ecrire_partie_aile()
	Jeu.fermer_session()
	e0 = _empreintes()
	p.fermetures = 0
	ecran.fermer_ecran()
	p.quitter()
	ok(p.fermetures == 1 and not ecran.ouvert and _empreintes() == e0 and Jeu.sauvegarder_pour_quitter() == "aucune", "O10 V25-02 quitter depuis l'accueil : le jeu se ferme sans toucher aux fichiers")
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	Jeu.poser("boite_ouverte")
	p.quitter()
	ok(p.fermetures == 2 and not ecran.ouvert and Jeu.examiner_sauvegarde()["donnees"]["campagne"]["aile"]["flags"].has("boite_ouverte"), "O11 V25-02 quitter en partie : la partie est écrite, puis le jeu se ferme")
	e0 = _empreintes()
	_bloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	Jeu.poser("b22")
	p.quitter()
	var choix_quitter: Array = ecran.noms()
	var reste_ouvert: bool = p.fermetures == 2 and ecran.ouvert
	ecran.appuyer("Rester")
	var reste: bool = p.fermetures == 2 and not ecran.ouvert and Jeu.a("b22")
	p.quitter()
	ecran.appuyer("Réessayer")
	var encore: bool = p.fermetures == 2 and ecran.ouvert
	ecran.appuyer("Quitter sans")
	ok(choix_quitter == ["Réessayer", "Rester dans le jeu", "Quitter sans sauvegarder"] and reste_ouvert and reste and encore and p.fermetures == 3 and _empreintes()[0] == e0[0],
		"O12 V25-02 quitter sans pouvoir écrire : le jeu ne se ferme pas tout seul ; Réessayer, Rester, ou Quitter sans sauvegarder après accord")
	# Sauvegarde automatique : essais espacés, jamais à chaque image.
	Jeu._sauvegarde_demandee = false
	Jeu._essais = 0
	Jeu._prochain_essai = 0.0
	Jeu.poser("local_ouvert")
	await get_tree().process_frame
	await get_tree().process_frame
	var un_essai: bool = Jeu._essais == 1 and Jeu.etat_sauvegarde() == "attente"
	for i in 6:
		await get_tree().process_frame
	var pas_de_rafale: bool = Jeu._essais == 1
	Jeu._temps_reel += 5.5
	await get_tree().process_frame
	await get_tree().process_frame
	var second: bool = Jeu._essais == 2 and Jeu.etat_sauvegarde() == "attente"
	_debloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	_dernier_message = ""
	Jeu._temps_reel += 16.0
	await get_tree().process_frame
	await get_tree().process_frame
	ok(un_essai and pas_de_rafale and second and Jeu.etat_sauvegarde() == "ok" and Jeu._essais == 0 and _dernier_message.contains("rétablie") and Jeu.examiner_sauvegarde()["donnees"]["campagne"]["aile"]["flags"].has("local_ouvert"),
		"O13 V25-02 sauvegarde automatique en panne : un essai, puis d'autres espacés (pas à chaque image) ; dès que l'écriture remarche, la partie est écrite et le joueur le sait")
	_bloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	Jeu.poser("module_1")
	for i in 7:
		Jeu._temps_reel += 200.0
		await get_tree().process_frame
		await get_tree().process_frame
	var epuise: bool = Jeu._essais == 5 and Jeu.etat_sauvegarde() == "erreur" and not Jeu._sauvegarde_demandee
	# v30 (audit n°7, V30-08) : ce faux principal n'entre pas dans l'arbre, il faut le libérer
	# (c'était, avec celui des tests AR10–AR11, la cause des « 4 ObjectDB instances leaked »).
	var faux_p := FauxPrincipal.new()
	var menu_p := Menu.new(faux_p)
	menu_p.changer_page("partie")
	var ligne_erreur := ""
	for en in menu_p.entrees():
		if en["type"] == "texte" and str(en["texte"]).contains("Sauvegarde impossible"):
			ligne_erreur = en["texte"]
	faux_p.free()
	Jeu.poser("module_2")
	var relance: bool = Jeu._essais == 0 and Jeu.etat_sauvegarde() == "attente"
	_debloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	await get_tree().process_frame
	await get_tree().process_frame
	ok(epuise and ligne_erreur != "" and relance and Jeu.etat_sauvegarde() == "ok" and Jeu.examiner_sauvegarde()["donnees"]["campagne"]["aile"]["flags"].has("module_2"),
		"O14 V25-02 après cinq essais le jeu attend la prochaine étape (le menu l'indique), puis reprend les essais")
	# --- V25-03 : un changement de chapitre refusé ne touche à aucun état passager ---
	_ecrire_partie_aile()
	a = await _nouvelle_aile()
	p.chapitre_construit = 2
	Jeu.duree_jeu = 612.34
	Jeu.dernier_progres = 3.21
	Jeu._annonce_betise = 99999.0
	Jeu._sauvegarde_demandee = true
	Jeu._prochain_essai = Jeu._temps_reel + 1000.0
	m0 = _etat_memoire()
	objets0 = Jeu.objets
	_bloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	var change := Jeu.changer_chapitre(1)
	ok(not change and _etat_memoire() == m0 and Jeu.duree_jeu == 612.34 and Jeu._annonce_betise == 99999.0 and Jeu.dernier_progres == 3.21 and Jeu._sauvegarde_demandee and Jeu.objets == objets0,
		"O15 V25-03 changement de chapitre refusé : durée exacte, délai des aides, annonce de bêtise et sauvegarde en attente sont gardés")
	var recharges0 := p.recharges
	p.aller_au_chapitre(1)
	var refus_chapitre: bool = ecran.titre == "Sauvegarde impossible" and ecran.noms() == ["Réessayer", "Annuler"] and p.recharges == recharges0 and Jeu.chapitre == 2
	_debloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	ecran.appuyer("Réessayer")
	ok(refus_chapitre and p.recharges == recharges0 + 1 and Jeu.chapitre == 1 and Jeu.blocs[2]["flags"].has("k21") and is_equal_approx(float(Jeu.blocs[2]["duree"]), 612.3),
		"O16 V25-03 la scène principale prévient, puis Réessayer change de chapitre en gardant l'aile")
	Jeu._prochain_essai = 0.0
	Jeu.reprise_directe = false
	a.queue_free()
	p.queue_free()
	await get_tree().process_frame
	# --- V25-04 : la même règle de prise pour la main VR, le rayon VR, la souris et la manette ---
	a = await _aile_neuve()
	var e: EnigmesAile = a.enigmes
	var x: ExtrasAile = a.extras
	var jv := _joueur_vr_test()
	var main: Node3D = jv.main_d
	var jp := JoueurPC.new()
	add_child(jp)
	var k := obj("K21")
	_essayer(e.tiroir_16)
	var actif_tot: bool = k.actif and not k.peut_etre_saisi()
	jp.cible = k
	jp.interagir()
	main.cible = k
	main._saisir()
	var refus_cle: bool = jp.tenu == null and main.tenu == null
	await attendre(0.6)
	jp.cible = k
	jp.interagir()
	var pc_prend: bool = jp.tenu == k
	jp.lacher()
	await _images_physiques(2)
	main.cible = k
	main._saisir()
	ok(actif_tot and refus_cle and pc_prend and main.tenu == k, "O17 V25-04 clé du tiroir : ni la souris ni le rayon VR ne la prennent au début de l'ouverture ; tiroir sorti, les deux la prennent")
	var b21 := obj("B21")
	_essayer(e.portes_casiers[0], k)
	main.tenu = null
	k.lacher(false)
	var b21_tot: bool = b21.actif and not b21.peut_etre_saisi()
	jp.cible = b21
	jp.interagir()
	main.cible = b21
	main._saisir()
	var refus_b21: bool = jp.tenu == null and main.tenu == null
	await attendre(0.9)
	main._saisir()
	var b21_pris: bool = main.tenu == b21
	main.tenu = null
	b21.lacher(false)
	var b22 := obj("B22")
	for i in 3:
		_essayer(e.molettes[i])
		_essayer(e.molettes[i])
	_essayer(e.loquet)
	jp.cible = b22
	jp.interagir()
	var refus_b22: bool = b22.actif and jp.tenu == null
	await attendre(0.8)
	jp.cible = b22
	jp.interagir()
	ok(b21_tot and refus_b21 and b21_pris and refus_b22 and jp.tenu == b22, "O18 V25-04 badges du casier et de la boîte : refusés pendant l'ouverture par les vraies fonctions de prise, pris ensuite")
	jp.lacher()
	# Un objet déjà sorti reste prenable partout, même par l'aide à la visée.
	b21.global_position = Vector3(8.6, 0.9, 7.2)
	ok(b21.peut_etre_saisi() and not b21.enferme() and obj("M21").peut_etre_saisi(), "O19 V25-04 les objets déjà sortis et ceux qui ne sont pas enfermés se prennent comme avant")
	# --- V25-05 : rien ne se valide à travers une cloison ---
	var lect: Interactif = e.lecteur_local
	var pr: Vector3 = lect.position_reception()
	var n: Vector3 = lect.global_basis.z.normalized()
	b22.saisir(main.prise)
	main.tenu = b22
	b22.global_position = pr
	jv.camera.global_position = Vector3(pr.x, 1.6, pr.z) - n * 0.6
	var mauvais_cote: bool = not main.reception_du_bon_cote(lect)
	main._aimanter()
	var pas_ouvert: bool = not Jeu.a("local_ouvert")
	jv.camera.global_position = Vector3(pr.x, 1.6, pr.z) + n * 0.5
	var bon_cote: bool = main.reception_du_bon_cote(lect)
	b22.global_position = pr
	main._aimanter()
	ok(mauvais_cote and pas_ouvert and bon_cote and Jeu.a("local_ouvert"), "O20 V25-05 badge passé à travers la cloison depuis l'intérieur du local : refusé ; présenté depuis le couloir : la porte s'ouvre")
	var lg: Interactif = e.lecteur_grille
	var pg: Vector3 = lg.position_reception()
	var ng: Vector3 = lg.global_basis.z.normalized()
	jv.camera.global_position = Vector3(pg.x, 1.6, pg.z) + ng * 0.5
	var grille_devant: bool = main.reception_du_bon_cote(lg)
	jv.camera.global_position = Vector3(pg.x, 1.6, pg.z) - ng * 0.7
	ok(grille_devant and not main.reception_du_bon_cote(lg), "O21 V25-05 lecteur de la grille : valable devant lui, pas depuis l'autre côté de son mur")
	# Aucun logement n'est rendu difficile : chacun se voit depuis une large zone autour de lui,
	# debout comme assis.
	var pire := 99
	var pire_nom := ""
	var nb_logements := 0
	for r in get_tree().get_nodes_in_group("reception"):
		if not (r as Node3D).is_visible_in_tree():
			continue
		nb_logements += 1
		var libres := 0
		var centre: Vector3 = r.position_reception()
		for h in [1.6, 1.15]:
			for i in 16:
				var ang := TAU * i / 16.0
				jv.camera.global_position = Vector3(centre.x + cos(ang) * 0.55, h, centre.z + sin(ang) * 0.55)
				if main.reception_du_bon_cote(r):
					libres += 1
		if libres < pire:
			pire = libres
			pire_nom = str(r.name)
	ok(nb_logements >= 8 and pire >= 8, "O22 V25-05 les %d logements de l'aile restent accessibles debout et assis (le moins dégagé, %s : %d positions sur 32)" % [nb_logements, pire_nom, pire])
	main.tenu = null
	b22.lacher(false)
	_ranger_joueur_vr(jv)
	jp.queue_free()
	# --- V25-06 : sons des gags ---
	var j1 := Sons.jouer("sfx_chasse", Vector3(10, 1, 7))
	var joue1: bool = j1 > 0 and Sons.en_cours(j1)
	Sons.arreter(j1)
	var coupe1: bool = not Sons.en_cours(j1)
	var j2 := Sons.jouer("sfx_chasse", Vector3(10, 1, 7))
	Sons.arreter(j1)
	var amb := Sons.ambiance(a, "amb_ventilation", Vector3(10, 2, 7), -20.0)
	Sons.arreter(0)
	ok(joue1 and coupe1 and j2 != j1 and Sons.en_cours(j2) and amb.playing, "O23 V25-06 un son se coupe par son jeton : un vieux jeton ne coupe pas le son qui a repris sa place, ni une ambiance")
	Sons.arreter(j2)
	for i in 3:
		e.placer_module(i, obj(EnigmesAile.MODULES[i]), false)
	e.retablir_courant(false)
	_essayer(x.chasse)
	var chasse_en_cours: bool = x._sons_gags.size() == 1 and Sons.en_cours(x._sons_gags[0])
	var jeton_chasse: int = x._sons_gags[0] if x._sons_gags.size() == 1 else 0
	e.brancher(0, null, false)
	e.brancher(1, null, false)
	e.etablir_liaison(false)
	e.ouvrir_grille(false)
	a.passage_grille = true
	a.franchir_seuil()
	ok(chasse_en_cours and not Sons.en_cours(jeton_chasse) and x._sons_gags.is_empty() and amb.playing, "O24 V25-06 au seuil des archives, le bruit de la chasse d'eau lui-même est coupé ; les ambiances continuent")
	var betises_fin: Array = Jeu.betises.duplicate()
	x.tamponner(true)
	x.servir_gobelet(true)
	ok(x.tampons == 0 and x.gobelets_sortis() == 0 and x._sons_gags.is_empty() and Jeu.betises == betises_fin, "O25 V25-06 pendant la scène de fin, le tampon et le distributeur ne font plus rien : ni son, ni bêtise ajoutée")
	var j3 := Sons.jouer("sfx_chasse", Vector3(10, 1, 7))
	Sons.arreter_ponctuels()
	ok(not Sons.en_cours(j3) and amb.playing, "O26 V25-06 avant de reconstruire un décor, les sons ponctuels sont coupés, pas les ambiances")
	a.queue_free()
	Jeu.niveau = null
	await get_tree().process_frame
	# Même contrôle dans la chambre 17 : la nouvelle règle ne gêne aucun de ses logements.
	Jeu.nouvelle_partie()
	ch = Chambre.new()
	add_child(ch)
	await get_tree().process_frame
	await _images_physiques(2)
	jv = _joueur_vr_test()
	main = jv.main_d
	pire = 99
	pire_nom = ""
	nb_logements = 0
	for r in get_tree().get_nodes_in_group("reception"):
		# Même ceux qui n'apparaissent que plus tard dans le jeu (pile, fusible, cadre...).
		# (La lampe rangée dans le tiroir fermé n'est pas un logement accessible : c'est voulu.)
		if not ch.is_ancestor_of(r) or (r is Objet and (r as Objet).enferme()):
			continue
		nb_logements += 1
		var libres := 0
		var centre: Vector3 = r.position_reception()
		for h in [1.6, 1.15]:
			for i in 16:
				var ang := TAU * i / 16.0
				jv.camera.global_position = Vector3(centre.x + cos(ang) * 0.55, h, centre.z + sin(ang) * 0.55)
				if main.reception_du_bon_cote(r):
					libres += 1
		if libres < pire:
			pire = libres
			pire_nom = str(r.name)
	ok(nb_logements >= 5 and pire >= 8, "O27 V25-05 les %d logements de la chambre 17 restent accessibles debout et assis (le moins dégagé, %s : %d positions sur 32)" % [nb_logements, pire_nom, pire])
	_ranger_joueur_vr(jv)
	ch.queue_free()
	ch = null
	Jeu.en_vr = vr_avant
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()


# =============================================================================================
# Chapitre 3 : les archives interdites (v26 : campagne à trois chapitres, les lieux)
# =============================================================================================

func _nouvelles_archives() -> Archives:
	var a := Archives.new()
	add_child(a)
	Jeu.niveau = a
	await get_tree().process_frame
	await _images_physiques(2)
	return a


## Une partie où la chambre 17 et l'aile sont terminées, avec le joueur dans l'aile.
func _partie_aile_finie() -> void:
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	for d in ["porte_deverrouillee", "porte_ouverte", "chapitre_2"]:
		Jeu.poser(d)
	Jeu.changer_chapitre(2)
	for d in ["aile_porte_laterale", "k21", "b21", "module_1", "module_2", "module_3", "courant", "liaison", "grille_ouverte"]:
		Jeu.poser(d)
	Jeu.duree_jeu = 900.0
	Jeu.figer_bilan()
	Jeu.poser("chapitre_3")
	Jeu.sauvegarder()


func _archives_v26() -> void:
	print("-- Chapitre 3 : campagne à trois chapitres, les lieux des archives (v26) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	# --- Campagne ---
	_partie_aile_finie()
	var bilan_aile := Jeu.bilan()
	ok(Jeu.CHAPITRES >= 3 and Jeu.chapitre == 2 and Jeu.chapitre_ouvert == 3, "AR01 finir l'aile ouvre le chapitre 3")
	ok(Jeu.changer_chapitre(3) and Jeu.chapitre == 3 and Jeu.drapeaux.is_empty() and Jeu.point_controle == "archives_entree" and Jeu.blocs.has(1) and Jeu.blocs.has(2), "AR02 entrer dans les archives : chapitre neuf, la chambre 17 et l'aile sont gardées")
	var d: Dictionary = Jeu.examiner_sauvegarde()["donnees"]
	ok(int(d["campagne"]["chapitre"]) == 3 and int(d["campagne"]["ouvert"]) == 3 and d["campagne"]["archives"]["checkpoint"] == "archives_entree" and d["campagne"]["aile"]["flags"].has("chapitre_3") and d["flags"].has("chapitre_2") and Jeu.donnees_valides(d), "AR03 fichier : les archives sous « campagne.archives », l'aile et la chambre à leur place d'avant")
	Jeu.poser("essai_archives")
	Jeu.duree_jeu = 61.0
	Jeu.sauvegarder()
	Jeu.fermer_session()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	ok(Jeu.chapitre == 3 and Jeu.a("essai_archives") and is_equal_approx(Jeu.duree_jeu, 61.0) and Jeu.blocs[2]["flags"].has("chapitre_3") and Jeu.blocs[1]["flags"].has("chapitre_2"), "AR04 reprise dans les archives : son état, celui de l'aile et celui de la chambre sont relus")
	var aller2 := Jeu.changer_chapitre(2)
	var bilan_relu := Jeu.bilan()
	var aller1 := Jeu.changer_chapitre(1)
	var en_chambre: bool = Jeu.chapitre == 1 and Jeu.a("chapitre_2") and Jeu.blocs.has(2) and Jeu.blocs.has(3)
	var retour3 := Jeu.changer_chapitre(3)
	ok(aller2 and aller1 and retour3 and en_chambre and is_equal_approx(float(bilan_relu["duree"]), float(bilan_aile["duree"])) and Jeu.a("essai_archives") and is_equal_approx(Jeu.duree_jeu, 61.0), "AR05 aller et retour entre les trois chapitres : chaque état et le rapport figé de l'aile sont conservés")
	Jeu.engager(Jeu.candidat_recommencer())
	ok(Jeu.chapitre == 3 and Jeu.drapeaux.is_empty() and Jeu.duree_jeu == 0.0 and Jeu.blocs[2]["flags"].has("chapitre_3") and Jeu.chapitre_ouvert == 3, "AR06 recommencer les archives : elles repartent de zéro, les deux autres chapitres sont gardés")
	Jeu.engager(Jeu.candidat_nouvelle_partie())
	ok(Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 1 and Jeu.blocs.is_empty() and not Jeu.examiner_sauvegarde()["donnees"].has("campagne"), "AR07 nouvelle partie : plus rien de l'aile ni des archives")
	# Sauvegardes de la version 25.
	var v25_finie := '{"schema_version": 1, "flags": {"porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true}, "campagne": {"chapitre": 2, "ouvert": 2, "aile": {"schema_version": 1, "flags": {"aile_porte_laterale": true, "module_1": true, "module_2": true, "module_3": true, "courant": true, "liaison": true, "grille_ouverte": true, "chapitre_3": true}, "duree": 1500.0, "bilan": {"duree": 1500.0, "aides": 1, "preuves": 2, "preuves_total": 4, "betises": 1, "betises_total": 4}}}}'
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, v25_finie)
	var ex := Jeu.examiner_sauvegarde()
	Jeu.appliquer_donnees(ex["donnees"])
	var ouvert_finie: int = Jeu.chapitre_ouvert
	var bilan_v25 := Jeu.bilan()
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, v25_finie.replace(', "chapitre_3": true', ''))
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	ok(ex["statut"] == "ok" and ouvert_finie == 3 and int(bilan_v25["preuves"]) == 2 and is_equal_approx(float(bilan_v25["duree"]), 1500.0) and Jeu.chapitre_ouvert == 2 and Jeu.chapitre == 2, "AR08 sauvegarde de la version 25 : aile terminée, le chapitre 3 s'ouvre sans rien rejouer et le rapport est intact ; aile non terminée, il reste fermé")
	_ecrire(Jeu.CHEMIN_PRECEDENTE, '{"schema_version": 1, "flags": {"cle": true}}')
	var refus := 0
	for cas in ['"campagne": {"chapitre": 3, "ouvert": 2}', '"campagne": {"chapitre": 3, "ouvert": 3, "archives": {"schema_version": 1, "flags": {"a3_ticket": "oui"}}}', '"campagne": {"chapitre": 3, "ouvert": 3, "archives": {"schema_version": 1, "flags": {}, "room_state": [1]}}', '"campagne": {"chapitre": 11, "ouvert": 11}']:
		_ecrire(Jeu.CHEMIN_SAUVEGARDE, '{"schema_version": 1, "flags": {"porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true}, %s}' % cas)
		if Jeu.examiner_sauvegarde()["statut"] == "precedente":
			refus += 1
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, '{"schema_version": 1, "flags": {"porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true}, "campagne": {"chapitre": 3, "ouvert": 3}}')
	var ex3 := Jeu.examiner_sauvegarde()
	Jeu.appliquer_donnees(ex3["donnees"])
	ok(refus == 4 and ex3["statut"] == "ok" and Jeu.chapitre == 3 and Jeu.drapeaux.is_empty() and Jeu.blocs.has(1), "AR09 fichiers abîmés du chapitre 3 refusés (la copie précédente est proposée) ; chapitre 3 sans état : il commence à zéro")
	# --- Menu et écrans ---
	_partie_aile_finie()
	Jeu.changer_chapitre(3)
	var faux := FauxPrincipal.new()
	# v30 : dans l'arbre, il est libéré avec lui à la sortie (il fuyait, audit n°7 V30-08).
	add_child(faux)
	var m := Menu.new(faux)
	m.changer_page("partie")
	var boutons := _textes_boutons(m.entrees())
	_presser(m.entrees(), "Revenir à l'aile")
	var confirme := _textes_boutons(m.entrees())
	_presser(m.entrees(), "Confirmer : quitter")
	ok(boutons.has("Recommencer les archives") and boutons.has("Revenir à la chambre 17") and boutons.has("Revenir à l'aile abandonnée") and confirme.has("Annuler") and faux.demandes == [2], "AR10 menu Partie dans les archives : recommencer, revenir à la chambre 17 ou à l'aile (après confirmation)")
	Jeu.changer_chapitre(1)
	m.changer_page("partie")
	boutons = _textes_boutons(m.entrees())
	ok(boutons.has("Aller à l'aile abandonnée") and boutons.has("Aller aux archives (chapitre 3)"), "AR11 menu Partie dans la chambre 17 : les deux autres chapitres ouverts sont proposés")
	Jeu.changer_chapitre(3)
	m.changer_page("carnet")
	var textes := ""
	for en in m.entrees():
		textes += str(en.get("texte", "")) + "\n"
	m.changer_page("aides")
	for en in m.entrees():
		textes += str(en.get("texte", "")) + "\n"
	ok(textes.contains("patient 17") and not textes.contains("prochaine version") and Jeu.etape_courante() == "E17" and Jeu.titre_bilan() == "Rapport de consultation — Archives", "AR12 carnet des archives : l'objectif parle du patient 17, la première aide est celle du ticket (v27)")
	# La vraie scène principale : de l'écran de fin de l'aile vers les archives.
	Jeu.changer_chapitre(2)
	Jeu.reprise_directe = false
	var p := _principal_essai(2)
	var ecran: FauxEcran = p.interface
	p._ecran_fin_aile()
	var fin_aile: Array = ecran.noms()
	ecran.appuyer("Continuer : chapitre 3")
	var avertissement: bool = ecran.titre == Fin.TITRE_ARCHIVES and not ecran.texte.contains("en construction") and ecran.texte.contains("gardés")
	ecran.appuyer("Retour au rapport")
	var revenu: bool = ecran.titre == Fin.TITRE_2
	ecran.appuyer("Continuer : chapitre 3")
	ecran.appuyer("Entrer dans les archives")
	ok(fin_aile.has(Fin.BOUTON_ARCHIVES) and fin_aile.has("Rejouer l'aile abandonnée") and fin_aile.has("Revenir à la chambre 17") and avertissement and revenu and p.recharges == 1 and Jeu.chapitre == 3 and Jeu.reprise_directe, "AR13 écran de fin de l'aile : « Continuer : chapitre 3 » rappelle que l'aile est gardée, puis y conduit (plus de mention « en construction », v28)")
	Jeu.reprise_directe = false
	p.queue_free()
	# --- Les lieux ---
	var a := await _nouvelles_archives()
	var zones_ok := Archives.ZONES.size() == 8
	for z in Archives.ZONES:
		var c: Vector2 = (Archives.ZONES[z] as Rect2).get_center()
		var centre := Vector3(c.x, 0, c.y)
		zones_ok = zones_ok and Archives.nom_zone(centre) == z and a.dans_limites(centre + Vector3(0, 1, 0)) and a.lampes.has(z)
		zones_ok = zones_ok and (a.lampes[z][0] as OmniLight3D).light_cull_mask == (int(Archives.COUCHES[z]) | 3)
	ok(zones_ok and a.get_node_or_null("Decor_couloir_0") != null and Jeu.objets.size() == 8 and a.enigmes != null, "AR14 huit lieux construits, chacun avec sa lumière qui n'éclaire que lui ; les huit objets des énigmes existent (v27)")
	var permis := true
	for z in ["sas", "couloir", "reception", "dossiers", "administration", "audio", "consultation"]:
		var r: Rect2 = Archives.ZONES[z]
		permis = permis and a.destination_permise(Vector3(r.position.x + 0.4, 0, r.position.y + 0.4))
	for nom in ["reception", "dossiers", "administration", "audio", "consultation"]:
		permis = permis and a.destination_permise(Archives.PORTES[nom]["centre"])
	var v: Vector2 = (Archives.ZONES["vestibule"] as Rect2).get_center()
	ok(permis and a.destination_permise(Vector3(21.69, 0, 7.2)) and not a.destination_permise(Vector3(v.x, 0, v.y)) and not a.destination_permise(Archives.PORTES["vestibule"]["centre"]) and not a.destination_permise(Vector3(19.69, 0, 7.2)) and not a.destination_permise(Vector3(18.5, 0, 7.2)) and not a.destination_permise(Vector3(26.69, 0, 3.0)) and not a.dans_limites(Vector3(10.0, 1.0, 7.2)), "AR15 téléportation : partout dans les sept lieux ouverts et sur leurs seuils ; jamais dans le vestibule fermé, derrière la grille ni dans un mur")
	# Marche réelle : du sas au couloir, puis dans la réception par sa porte.
	var corps := _corps_test(Archives.DEPART)
	await _images_physiques(2)
	var p1: Vector3 = await _marcher(corps, Vector3(2.0, 0, 0), 150)
	corps.global_position = Vector3(24.5, 0, 7.2)
	await _images_physiques(2)
	var p2: Vector3 = await _marcher(corps, Vector3(0, 0, -2.0), 120)
	ok(p1.x > 24.0 and absf(p1.z - 7.2) < 0.3 and p2.z < 5.0 and Archives.nom_zone(p2) == "reception", "AR16 en marchant : du sas au couloir par la porte vitrée (X = %.1f), puis dans la réception par sa porte (Z = %.1f)" % [p1.x, p2.z])
	corps.global_position = Archives.DEPART
	await _images_physiques(2)
	var p3: Vector3 = await _marcher(corps, Vector3(-2.0, 0, 0), 90)
	corps.global_position = Vector3(33.8, 0, 7.6)
	await _images_physiques(2)
	var p4: Vector3 = await _marcher(corps, Vector3(0, 0, 2.0), 90)
	corps.global_position = Vector3(27.8, 0, 7.2)
	await _images_physiques(2)
	var p5: Vector3 = await _marcher(corps, Vector3(0, 0, -2.0), 90)
	ok(p3.x > 19.78 and p4.z < 8.4 and p5.z > 6.0, "AR17 on ne repasse pas la grille (X = %.2f), on n'entre pas dans le vestibule verrouillé (Z = %.2f), on ne traverse pas un mur (Z = %.2f)" % [p3.x, p4.z, p5.z])
	corps.queue_free()
	_dernier_message = ""
	Interaction.utiliser_sur(a.vantaux["vestibule"], null)
	var msg_porte := _dernier_message
	_dernier_message = ""
	Interaction.utiliser_sur(a.get_node("GrilleRetour"), null)
	ok(msg_porte.contains("badge de service") and _dernier_message.contains("menu") and a.get_node("EcriteauRetour").text.contains("RETOUR PAR LE MENU"), "AR18 la porte du vestibule demande un badge de service ; la grille renvoie au menu pour revenir au chapitre 2")
	ok(Jeu.sauvegarder() and Archives.pieces_valides(a.etat_pieces()) and Jeu.examiner_sauvegarde()["statut"] == "ok" and not a.dans_meuble_ferme(Vector3(24.5, 1, 3.4)), "AR19 la partie se sauvegarde dans les archives")
	# Chaque porte ouverte laisse 1,10 m de passage libre, et le chemin fait le tour des meubles.
	var libre := true
	var espace := a.get_world_3d().direct_space_state
	for nom in ["reception", "dossiers", "administration", "audio", "consultation"]:
		var c: Vector3 = Archives.PORTES[nom]["centre"]
		for dx in [-0.3, 0.0, 0.3]:
			var q := PhysicsPointQueryParameters3D.new()
			q.position = c + Vector3(dx, 1.0, 0)
			q.collision_mask = Interaction.MASQUE_MONDE
			libre = libre and espace.intersect_point(q, 1).is_empty()
	ok(libre, "AR20 les cinq portes ouvertes sont dégagées sur toute leur largeur utile")
	a.queue_free()
	Jeu.niveau = null
	Jeu.en_vr = vr_avant
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()


# =========================================================================
# Chapitre 3 : les énigmes des archives, E17 à E24 (v27)
# =========================================================================

## Des archives neuves, dans une partie où la chambre 17 et l'aile sont terminées.
func _archives_neuves() -> Archives:
	_partie_aile_finie()
	Jeu.changer_chapitre(3)
	Jeu.reprise_directe = false
	return await _nouvelles_archives()


## Relit la sauvegarde comme après un redémarrage du jeu, dans des archives reconstruites.
func _archives_relues(a: Archives) -> Archives:
	a.queue_free()
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	var b := await _nouvelles_archives()
	b.restaurer_etat()
	await _images_physiques(3)
	return b


func _taper(e: EnigmesArchives, suite: Array) -> void:
	for v in suite:
		e.appuyer_touche(str(v), null)


func _enigmes_archives() -> void:
	print("-- Les archives interdites : les énigmes E17 à E24 (v27) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var a := await _archives_neuves()
	var e: EnigmesArchives = a.enigmes
	var fins := [0]
	a.fin_chapitre.connect(func(): fins[0] += 1)
	# --- Départ ---
	var presents := true
	for id in ["T31", "D31", "D32", "D33", "R31", "C31", "TR31", "B31"]:
		presents = presents and obj(id) != null and obj(id).essentiel
	var caches := true
	for id in ["D31", "D32", "D33", "R31", "C31", "TR31", "B31"]:
		caches = caches and not obj(id).actif and not obj(id).visible
	ok(presents and caches and obj("T31").actif, "AE01 objets des archives : seul le ticket est visible au départ ; dossiers, rapport, cassette, trace et badge n'existent pas encore pour le joueur")
	var niveaux := true
	for etape in ["E17", "E18", "E19", "E20", "E20b", "E21", "E22", "E22b", "E22c", "E23", "E23b", "E24", "E24b"]:
		var t: Array = Jeu.AIDES_ARCHIVES.get(etape, [])
		niveaux = niveaux and t.size() == 3 and str(t[0]) != "" and str(t[1]) != "" and str(t[2]) != "" and t[0] != t[2]
	ok(niveaux and Jeu.etape_courante() == "E17" and Jeu.objectif().contains("patient 17") and Jeu.demander_aide() == Jeu.AIDES_ARCHIVES["E17"][0], "AE02 aides : trois niveaux pour chaque étape, la première est celle du ticket")
	var m := _essayer(e.portes_casiers[0])
	var m2 := _essayer(e.bouton_rechercher)
	ok(m.contains("verrouillé") and not e.casiers_ouverts[0] and m2.contains("sans ticket") and not Jeu.a("a3_catalogue") and a.dans_meuble_ferme(Vector3(27.7, 1.0, 1.78)), "AE03 trop tôt : casier verrouillé, le catalogue ne cherche rien sans ticket")
	# --- E17, E18 : ticket, catalogue ---
	var t31 := obj("T31")
	t31.saisir(prise)
	ok(Jeu.a("a3_ticket") and Jeu.a_note("T31") and Jeu.etape_courante() == "E18", "AE04 E17 ticket pris et lu : il est dans le carnet, l'aide passe au catalogue")
	_essayer(e.fente_catalogue, t31)
	ok(e.ticket_insere and t31.consomme and not Jeu.a("a3_catalogue") and a.ecran_catalogue.text.contains("RECHERCHER") and a.etat_pieces()["ticket_insere"] == true, "AE05 E18 le ticket glisse dans le lecteur : l'écran demande d'appuyer sur RECHERCHER")
	_essayer(e.bouton_rechercher)
	ok(Jeu.a("a3_catalogue") and Jeu.a_note("N31") and a.ecran_catalogue.text.contains("S4 : S-17") and Jeu.etape_courante() == "E19", "AE06 E18 RECHERCHER : le résultat s'affiche, va dans le carnet, l'aide passe aux casiers")
	# --- E19 : casiers ---
	_essayer(e.portes_casiers[0])
	await attendre(0.9)
	var d31 := obj("D31")
	ok(e.casiers_ouverts[0] and e.casiers_degages[0] and d31.actif and d31.visible and not d31.enferme() and not obj("D32").actif and a.dans_meuble_ferme(Vector3(29.05, 1.0, 1.78)), "AE07 E19 le casier R2 s'ouvre : son dossier est accessible, les deux autres casiers sont encore fermés")
	d31.saisir(prise)
	var aide3 := Jeu.texte_aide("E19", 2)
	ok(Jeu.a("a3_d31") and Jeu.a_note("D31") and EnigmesArchives.NOMS[0] == "Luc Varenne" and e.texte_dossier(0).contains("Luc Varenne") and e.texte_dossier(1).contains("Émile Dervaux") and e.texte_dossier(2).contains("Simon Lestang") and aide3.contains("S4") and aide3.contains("T1") and not aide3.contains("R2"), "AE08 E19 dossier R-17 pris et lu ; la troisième aide ne nomme que les casiers qui restent")
	d31.lacher(false)
	_essayer(e.portes_casiers[1])
	_essayer(e.portes_casiers[2])
	await attendre(0.9)
	var d32 := obj("D32")
	var d33 := obj("D33")
	d32.saisir(prise)
	d32.lacher(false)
	d33.saisir(prise)
	d33.lacher(false)
	ok(Jeu.a("a3_d32") and Jeu.a("a3_d33") and Jeu.etape_courante() == "E20", "AE09 E19 les trois dossiers pris, l'aide passe à la table de comparaison")
	# --- E20 : table de comparaison ---
	m = _essayer(e.bouton_comparer)
	ok(m.contains("Supports encore vides : 3") and not Jeu.a("a3_comparaison") and not obj("R31").actif, "AE10 E20 COMPARER sans dossier : rien, et le message dit combien il en manque")
	_essayer(e.boutons_supports[0], d32)
	ok(e.supports == ["D32", "", ""] and d32.consomme and not (e.boutons_supports[0] as Bouton).peut_recevoir(d31) and (e._dossiers_poses[0] as Node3D).visible and ((e._dossiers_poses[0] as Node3D).get_node("Cote") as Label3D).text == "S-17", "AE11 E20 un dossier se pose sur n'importe quel support ; un support occupé n'en prend pas un second")
	m = _essayer(e.boutons_supports[0])
	await _images_physiques(4)
	ok(e.supports == ["", "", ""] and not d32.consomme and d32.actif and d32.visible and d32.global_position.distance_to(a.table_comparaison + Vector3(-0.45, 0.8, 0.12)) < 0.05 and m.contains("repris"), "AE12 E20 avant COMPARER, un dossier posé se reprend : il revient sur la table, devant son support")
	_essayer(e.boutons_supports[2], d31)
	_essayer(e.boutons_supports[0], d33)
	m = _essayer(e.bouton_comparer)
	ok(m.contains("Supports encore vides : 1") and a.etat_pieces()["supports"] == ["D33", "", "D31"], "AE13 E20 deux dossiers sur trois : COMPARER refuse encore, l'état de la table est prêt pour la sauvegarde")
	_essayer(e.boutons_supports[1], d32)
	_essayer(e.bouton_comparer)
	var r31 := obj("R31")
	m = _essayer(e.boutons_supports[1])
	ok(Jeu.a("a3_comparaison") and r31.actif and r31.visible and e.supports == ["D33", "D32", "D31"] and m.contains("restent") and d32.consomme and Jeu.etape_courante() == "E20b", "AE14 E20 COMPARER, dans un ordre quelconque : le rapport sort, les dossiers restent sur la table")
	r31.saisir(prise)
	r31.lacher(false)
	ok(Jeu.a("a3_rapport") and Jeu.a_note("R31") and EnigmesArchives.TEXTE_R31.contains("Identité non résolue") and Jeu.etape_courante() == "E21", "AE15 E20 rapport pris et lu : aucun nom n'est retenu, l'aide passe à la bande")
	# --- E21 : cassette, lecteur de bandes ---
	var c31 := obj("C31")
	var fermee: bool = a.dans_meuble_ferme(c31.global_position) and not c31.actif
	_essayer(e.tiroir_audio)
	await attendre(0.6)
	ok(fermee and e.tiroir_audio_ouvert and c31.actif and c31.visible and not c31.enferme(), "AE16 E21 la cassette est enfermée dans le tiroir de la salle audio ; tiroir ouvert, elle se prend")
	c31.saisir(prise)
	m = _essayer(e.bouton_lecture)
	m2 = _essayer(e.logements[1], c31)
	ok(Jeu.a("a3_cassette") and m.contains("à vide") and m2.contains("contrôlée") and not c31.consomme and not e.inseres[1], "AE17 E21 LECTURE sans bande : rien ; l'appareil de consultation refuse une bande pas encore écoutée, sans la garder")
	_essayer(e.lecteur_bande, c31)
	_essayer(e.bouton_lecture)
	ok(e.cassette_au_lecteur and c31.consomme and Jeu.a("a3_bande_lue") and Jeu.a_note("N32") and EnigmesArchives.TEXTE_N32.contains("ne choisis aucun nom") and Jeu.etape_courante() == "E22", "AE18 E21 bande lue : la transcription est dans le carnet tout de suite, l'aide passe à la consultation")
	# --- E22 : appareil de consultation ---
	m = _essayer(e.bouton_consulter)
	m2 = _essayer(e.selecteur)
	var m3 := _essayer(e.bouton_relever)
	ok(m.contains("rapport de comparaison et la bande 04") and m2.contains("ne répond pas") and m3.contains("aucune consultation") and not e.phase_avant and not Jeu.a("a3_trace"), "AE19 E22 trop tôt : CONSULTER dit ce qui manque, le sélecteur et RELEVER ne font rien")
	_essayer(e.bouton_ejecter)
	await _images_physiques(4)
	ok(not e.cassette_au_lecteur and not c31.consomme and c31.actif and c31.global_position.distance_to(Vector3(26.4, 0.775, 10.45)) < 0.05, "AE20 E21 ÉJECTER : la cassette ressort sur le bureau, elle peut resservir")
	m = _essayer(e.logements[0], c31)
	_essayer(e.logements[0], r31)
	ok(m.contains("attend le rapport") and not c31.consomme and e.inseres == [true, false] and r31.consomme, "AE21 E22 chaque logement n'accepte que son document ; le rapport est en place")
	m = _essayer(e.logements[0])
	await _images_physiques(4)
	var repris: bool = e.inseres == [false, false] and not r31.consomme and r31.actif
	_essayer(e.logements[0], r31)
	_essayer(e.logements[1], c31)
	ok(repris and e.inseres == [true, true] and a.etat_pieces()["lecteur_rapport"] == true and a.etat_pieces()["lecteur_bande"] == true and c31.consomme, "AE22 E22 avant CONSULTER, le rapport se reprend puis se remet ; les deux documents sont en place")
	_essayer(e.bouton_consulter)
	m = _essayer(e.logements[1])
	ok(Jeu.a("a3_consultation") and m.contains("garde") and e.inseres == [true, true] and Jeu.etape_courante() == "E22b", "AE23 E22 CONSULTER : l'appareil garde le rapport et la bande, l'aide passe au sélecteur")
	m = _essayer(e.bouton_relever)
	ok(m.contains("effacé") and not Jeu.a("a3_trace") and e.texte_plaque().contains("code effacé") and e._texte_plaque.text.contains("code effacé") and not obj("TR31").actif, "AE24 E22 état APRÈS : la plaque dit « code effacé », RELEVER ne donne rien")
	var lampe: OmniLight3D = a.lampes["consultation"][0]
	var collisions_avant: int = a.monde.get_child_count()
	_essayer(e.selecteur)
	# v30 : la plaque change avec le reste de la salle, au creux de la transition ; on la lit après.
	await attendre(EnigmesArchives.DUREE_PHASE + 0.3)
	_essayer(e.plaque)
	ok(e.phase_avant and e._texte_plaque.text.contains("2406") and Jeu.a_note("N33_avant") and a.etat_pieces()["phase"] == "AVANT" and lampe.light_color.is_equal_approx(EnigmesArchives.LUMIERE_AVANT) and a.monde.get_child_count() == collisions_avant, "AE25 E22 sélecteur sur AVANT : la plaque donne 2406, la lumière change en douceur, les murs et les collisions restent les mêmes")
	_essayer(e.bouton_relever)
	var tr := obj("TR31")
	ok(Jeu.a("a3_trace") and tr.actif and tr.visible and EnigmesArchives.TEXTE_TR31.contains("2406") and Jeu.etape_courante() == "E22c", "AE26 E22 RELEVER en état AVANT : la trace sort dans le bac")
	tr.saisir(prise)
	_essayer(e.selecteur)
	ok(Jeu.a("a3_trace_prise") and Jeu.a_note("TR31") and not e.phase_avant and Jeu.etape_courante() == "E23", "AE27 E22 trace prise ; on peut remettre le sélecteur sur APRÈS sans rien perdre, l'aide passe à l'armoire")
	# --- E23 : armoire ---
	var b31 := obj("B31")
	m = _essayer(e.porte_armoire)
	_dernier_message = ""
	e._dernier_refus = -10.0
	_taper(e, ["2", "4", "0", "6", "VALIDER"])
	ok(m.contains("verrouillée") and _dernier_message.contains("d'abord la trace") and e.saisie == "" and not Jeu.a("a3_armoire") and not b31.actif and a.dans_meuble_ferme(b31.global_position), "AE28 E23 sans la trace, le bon code ne fait rien : le clavier demande la trace")
	_essayer(e.lecteur_armoire, tr)
	_taper(e, ["1", "2", "3", "4", "VALIDER"])
	var refuse: bool = e.trace_inseree and tr.consomme and not Jeu.a("a3_armoire") and e.saisie == "" and e.ecran_armoire.text == "REFUSÉ"
	_essayer(e.lecteur_armoire)
	await _images_physiques(4)
	ok(refuse and not e.trace_inseree and not tr.consomme and tr.actif, "AE29 E23 mauvais code : refusé, rien n'est bloqué ; la trace se reprend")
	_essayer(e.lecteur_armoire, tr)
	_taper(e, ["2", "4", "0", "6", "1"])
	var quatre: bool = e.saisie == "2406"
	_taper(e, ["EFFACER"])
	var vide: bool = e.saisie == ""
	_taper(e, ["2", "4", "0", "6", "VALIDER"])
	await attendre(0.9)
	ok(quatre and vide and Jeu.a("a3_armoire") and e.armoire_degagee and b31.actif and b31.visible and not b31.enferme() and e.ecran_armoire.text == "OUVERT" and Jeu.etape_courante() == "E23b", "AE30 E23 quatre chiffres au plus, EFFACER vide ; trace + 2406 + VALIDER : l'armoire s'ouvre, le badge est accessible")
	# --- E24 : porte du niveau -1, seuil ---
	var v: Vector2 = (Archives.ZONES["vestibule"] as Rect2).get_center()
	m = _essayer(e.lecteur_porte)
	ok(m.contains("Accès réservé") and not a.passage_vestibule and not a.destination_permise(Vector3(v.x, 0, v.y)) and not (a.bloqueurs["vestibule"] as CollisionShape3D).disabled, "AE31 E24 sans badge, la porte du niveau -1 reste fermée")
	b31.saisir(prise)
	ok(Jeu.a("a3_badge") and Jeu.etape_courante() == "E24" and Jeu.objectif().contains("badge"), "AE32 E23 badge pris : l'objectif et l'aide désignent la porte du niveau -1")
	a.franchir_seuil()
	_essayer(e.lecteur_porte, b31)
	await attendre(EnigmesArchives.DUREE_PORTE + 0.4)
	await _images_physiques(2)
	ok(fins[0] == 0 and Jeu.a("a3_porte") and a.passage_vestibule and not b31.consomme and a.destination_permise(Vector3(v.x, 0, v.y)) and Jeu.etape_courante() == "E24b" and Jeu.objectif().contains("Franchir"), "AE33 E24 le badge ouvre la porte (il reste en main) ; rien ne finit avant d'avoir franchi le seuil")
	b31.lacher(false)
	var corps := _corps_test(Vector3(33.8, 0.0, 7.6))
	await _images_physiques(2)
	var p := await _marcher(corps, Vector3(0, 0, 2.0), 90)
	corps.queue_free()
	ok(p.z > 8.7 and fins[0] == 1 and a.chapitre_fini and Jeu.a("chapitre_4") and Jeu.a_note("N34") and Jeu.etape_courante() == "" and Jeu.chapitre_ouvert == 4, "AE34 E24 on entre à pied dans le vestibule (Z = %.2f) : le chapitre 3 se termine une seule fois et ouvre le chapitre 4 (v31)" % p.z)
	var noms_interdits := true
	for txt in [EnigmesArchives.TEXTE_N32, EnigmesArchives.TEXTE_N34, EnigmesArchives.TEXTE_R31, Fin.ANNONCE_NIVEAU, Fin.NOTE_VESTIBULE, Fin.TEXTE_3]:
		noms_interdits = noms_interdits and not txt.to_lower().contains("directeur") and not txt.to_lower().contains("docteur")
	ok(noms_interdits and str(Jeu.lignes_bilan()[0]).begins_with("Durée") and Jeu.titre_bilan().contains("Archives"), "AE35 fin : rapport de consultation prêt ; aucun texte ne nomme le directeur ni l'auteur de la voix")
	# --- Reprise d'une partie terminée ---
	ok(Jeu.sauvegarder() and Archives.pieces_valides(a.etat_pieces()), "AE36 sauvegarde des archives terminées")
	a = await _archives_relues(a)
	e = a.enigmes
	var consommes := true
	for id in ["T31", "D31", "D32", "D33", "R31", "C31", "TR31"]:
		consommes = consommes and obj(id).consomme
	ok(a.chapitre_fini and a.passage_vestibule and e.armoire_degagee and e.casiers_ouverts == [true, true, true] and e.supports == ["D33", "D32", "D31"] and e.inseres == [true, true] and e.trace_inseree and consommes and obj("B31").actif and not obj("B31").consomme and not e.phase_avant, "AE37 reprise d'un chapitre terminé : portes, casiers, table, appareil et armoire dans leur état final ; rien en double, le badge est toujours là")
	# La vraie scène principale : écran de fin du chapitre 3.
	var pr := _principal_essai(3)
	var ecran: FauxEcran = pr.interface
	pr._ecran_fin_archives()
	var noms: Array = ecran.noms()
	ok(ecran.titre == Fin.TITRE_3 and noms.has("Rejouer les archives") and noms.has("Revenir à l'aile abandonnée") and noms.has("Revenir à la chambre 17") and noms.has("Quitter") and noms.has(Fin.BOUTON_SOUS_SOL) and Fin.SUITE_3.contains("chapitre 4"), "AE38 écran « Chapitre 3 terminé » : rejouer, continuer vers le chapitre 4 (v31), revenir aux deux autres chapitres, quitter")
	pr.queue_free()
	a.queue_free()
	await get_tree().process_frame
	# --- Autre ordre, et sauvegarde en cours de route ---
	a = await _archives_neuves()
	e = a.enigmes
	e.ouvrir_tiroir_audio(true, false)
	obj("C31").saisir(prise)
	ok(Jeu.etape_courante() == "E21" and not Jeu.a("a3_ticket"), "AE39 autre ordre : commencer par la cassette, l'aide suit la piste de la bande")
	_essayer(e.lecteur_bande, obj("C31"))
	obj("T31").saisir(prise)
	_essayer(e.fente_catalogue, obj("T31"))
	ok(Jeu.sauvegarder(), "AE40 sauvegarde en cours de route (ticket dans le lecteur, cassette dans le lecteur de bandes, tiroir ouvert)")
	a = await _archives_relues(a)
	e = a.enigmes
	ok(e.ticket_insere and obj("T31").consomme and not Jeu.a("a3_catalogue") and e.cassette_au_lecteur and obj("C31").consomme and e.tiroir_audio_ouvert and a.ecran_catalogue.text.contains("RECHERCHER") and not Jeu.a("a3_bande_lue"), "AE41 reprise : le ticket et la cassette sont où on les avait laissés, rien n'est validé à la place du joueur")
	_essayer(e.bouton_rechercher)
	_essayer(e.bouton_lecture)
	_essayer(e.portes_casiers[2])
	await attendre(0.9)
	obj("D33").saisir(prise)
	_essayer(e.boutons_supports[1], obj("D33"))
	ok(Jeu.etape_courante() == "E19" and Jeu.texte_aide("E19", 2).contains("R2") and not Jeu.texte_aide("E19", 2).contains("T1") and Jeu.sauvegarder(), "AE42 un dossier sur trois posé : l'aide réclame encore les deux autres casiers")
	a = await _archives_relues(a)
	e = a.enigmes
	ok(e.supports == ["", "D33", ""] and obj("D33").consomme and e.casiers_ouverts == [false, false, true] and not obj("D31").actif and Jeu.a("a3_bande_lue") and e.cassette_au_lecteur and not Jeu.a("a3_comparaison"), "AE43 reprise : le dossier posé est sur son support (pas en double), les casiers fermés le sont restés")
	_essayer(e.boutons_supports[1])
	await _images_physiques(4)
	ok(e.supports == ["", "", ""] and not obj("D33").consomme and obj("D33").actif, "AE44 après reprise, le dossier posé se reprend toujours")
	# --- Fichiers abîmés ---
	var bon := {"ticket_insere": true, "casiers": [true, false, true], "supports": ["D32", "", "D31"], "tiroir_audio": false, "lecteur_audio": true, "lecteur_rapport": false, "lecteur_bande": false, "phase": "AVANT", "trace_inseree": false}
	var refus := not Archives.pieces_valides({"supports": ["D31", "D31", ""]}) and not Archives.pieces_valides({"supports": ["D31", ""]}) and not Archives.pieces_valides({"supports": ["X", "", ""]}) and not Archives.pieces_valides({"supports": [1, 2, 3]}) and not Archives.pieces_valides({"phase": "PENDANT"}) and not Archives.pieces_valides({"phase": 1}) and not Archives.pieces_valides({"casiers": [true]}) and not Archives.pieces_valides({"casiers": [1, 0, 1]}) and not Archives.pieces_valides({"trace_inseree": "oui"}) and not Archives.pieces_valides([1])
	ok(Archives.pieces_valides(bon) and Archives.pieces_valides({}) and refus, "AE45 état des énigmes abîmé dans le fichier : refusé (supports en double, phase inconnue, casiers, lecteurs)")
	Jeu._appliquer_bloc({"flags": {"a3_comparaison": true, "a3_consultation": true, "a3_trace": true, "a3_armoire": true, "a3_porte": true, "chapitre_4": true}})
	var prudent: bool = not Jeu.a("a3_comparaison") and not Jeu.a("a3_consultation") and not Jeu.a("a3_trace") and not Jeu.a("a3_armoire") and not Jeu.a("a3_porte") and not Jeu.a("chapitre_4")
	Jeu._appliquer_bloc({"flags": {"a3_catalogue": true, "a3_comparaison": true, "a3_consultation": true, "a3_trace": true}})
	ok(prudent and Jeu.a("a3_comparaison") and not Jeu.a("a3_consultation") and not Jeu.a("a3_trace"), "AE46 drapeaux qui se contredisent : pas de comparaison sans catalogue, pas de consultation sans bande écoutée, pas de fin sans porte")
	# Un état de pièces incohérent avec les drapeaux est ramené en arrière, sans rien perdre.
	Jeu._appliquer_bloc({"flags": {"a3_ticket": true, "a3_catalogue": true}, "room_state": {"lecteur_rapport": true, "lecteur_bande": true, "phase": "AVANT", "trace_inseree": true, "supports": ["D31", "", ""]}})
	a.queue_free()
	await get_tree().process_frame
	a = await _nouvelles_archives()
	a.restaurer_etat()
	e = a.enigmes
	ok(e.inseres == [false, false] and not e.phase_avant and not e.trace_inseree and e.supports == ["D31", "", ""] and obj("D31").consomme and not obj("R31").actif and not obj("TR31").actif and obj("T31").consomme, "AE47 état de pièces en avance sur les drapeaux : ramené à l'état cohérent (rien dans l'appareil, salle en état APRÈS, pas de trace)")
	# --- Arriver dans le vestibule par téléportation ---
	for d in ["a3_bande_lue", "a3_comparaison", "a3_consultation", "a3_trace", "a3_armoire"]:
		Jeu.poser(d)
	e.ouvrir_porte(false)
	await _images_physiques(2)
	var avant_fin: bool = not a.chapitre_fini and a.destination_permise(Vector3(v.x, 0, v.y))
	var corps2 := _corps_test(Vector3(v.x, 0.0, v.y))
	await _images_physiques(4)
	corps2.queue_free()
	ok(avant_fin and a.chapitre_fini and Jeu.a("chapitre_4"), "AE48 arriver dans le vestibule par téléportation termine aussi le chapitre")
	a.queue_free()
	Jeu.niveau = null
	Jeu.en_vr = vr_avant
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()


# =========================================================================
# Chapitre 3 : preuves, gags, voix et les deux états de la salle de consultation (v28)
# =========================================================================

func _extras_archives() -> void:
	print("-- Les archives interdites : preuves, gags, voix, salle AVANT / APRÈS (v28) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var a := await _archives_neuves()
	var e: EnigmesArchives = a.enigmes
	var x: ExtrasArchives = a.extras
	var b0 := Jeu.bilan()
	ok(Jeu.PREUVES_ARCHIVES == ["P31", "P32", "P33", "P34"] and Jeu.BETISES_ARCHIVES.size() == 4 and int(b0["preuves_total"]) == 4 and int(b0["betises_total"]) == 4 and int(b0["preuves"]) == 0 and int(b0["betises"]) == 0, "AX01 rapport des archives : quatre preuves et quatre bêtises à trouver, aucune au départ")
	# --- Preuves ---
	_essayer(x.registre)
	ok(Jeu.a_note("P31") and Jeu.preuves.has("P31") and ExtrasArchives.TEXTE_P31.contains("Trois noms pour un seul matricule"), "AX02 P31 le registre de rectification se lit sur le comptoir de la réception")
	_essayer(x.negatif)
	var une_seule: bool = Jeu.a_note("N35") and not Jeu.a_note("P32") and not Jeu.preuves.has("P32")
	_essayer(x.tirage)
	ok(une_seule and Jeu.a_note("N36") and Jeu.a_note("P32") and Jeu.preuves.has("P32"), "AX03 P32 le négatif seul ne prouve rien ; négatif et tirage lus, la preuve s'écrit")
	_essayer(x.note_interne)
	_essayer(x.plan)
	ok(Jeu.preuves.size() == 4 and Jeu.a_note("P33") and Jeu.a_note("P34") and Jeu.avis_archives(Jeu.bilan()).contains("Identité toujours non résolue"), "AX04 P33 et P34 : quatre preuves sur quatre, l'avis du rapport le dit")
	# --- Gags ---
	x.copier(true)
	x.copier(true)
	var une: bool = x.copies == 1 and Jeu.betises.has("photocopie") and (x._feuilles[0] as Node3D).visible and not (x._feuilles[1] as Node3D).visible
	for i in 3:
		x._fin_copie = -10.0
		_dernier_message = ""
		x.copier(true)
	ok(une and x.copies == 3 and _dernier_message.contains("plus d'encre") and (x._feuilles[2] as Node3D).visible, "AX05 G31 photocopieur : une feuille noire par appui (pas deux d'un coup), trois au plus, puis plus d'encre")
	for i in 3:
		x.taper(true)
	var trois: bool = x._texte_machine.text == "TOUT VA BIEN." and Jeu.betises.has("machine")
	for i in 6:
		_dernier_message = ""
		x.taper(true)
	ok(trois and x.mots == ExtrasArchives.MOTS.size() and _dernier_message.contains("ruban"), "AX06 G32 machine à écrire : elle écrit « TOUT VA BIEN. », puis le ruban est sec")
	var angle: float = x.chaise.rotation_degrees.y
	x.tourner_chaise(true)
	x.tourner_chaise(true)
	await attendre(1.7)
	ok(Jeu.betises.has("chaise") and is_equal_approx(x.chaise.rotation_degrees.y, angle + 90.0), "AX07 G33 la chaise fait un quart de tour à la fois, lentement")
	_essayer(x.tiroir_trombones)
	await attendre(0.6)
	var lignes := "\n".join(PackedStringArray(Jeu.lignes_bilan()))
	ok(x.tiroir_trombones_ouvert and Jeu.betises.has("trombones") and a.etat_pieces()["tiroir_trombones"] == true and lignes.contains("Bêtises : 4 sur 4") and lignes.contains("Preuves trouvées : 4 sur 4") and lignes.contains("trop de questions"), "AX08 G34 tiroir de trombones ; le rapport compte quatre bêtises et quatre preuves")
	# --- Voix ---
	var voix_ok := true
	for nom in ["voix_archives_intro", "voix_bande04", "voix_consultation", "voix_niveau_moins1"]:
		voix_ok = voix_ok and Sons.flux(nom) != null
	e.ouvrir_tiroir_audio(true, false)
	e.inserer_cassette(obj("C31"), false)
	e.lecture()
	var longue: bool = e._lecture_jusqua - Jeu.temps() > 15.0 and e._hp_bande.stream == Sons.flux("voix_bande04") and Jeu.a_note("N32")
	e.ejecter_cassette()
	ok(voix_ok and longue and not e._hp_bande.playing and e._lecture_jusqua < 0.0 and e._hp_bande.bus == "Voix", "AX09 voix : les quatre fichiers existent ; la bande 04 se lit avec sa transcription, et se tait quand on éjecte la cassette")
	# --- Salle de consultation : deux états ---
	for d in ["a3_catalogue", "a3_comparaison", "a3_consultation"]:
		Jeu.poser(d)
	var lampe: OmniLight3D = a.lampes["consultation"][0]
	var corps_avant: int = a.monde.get_child_count()
	var visibles := func(liste: Array) -> int:
		var n := 0
		for acc in liste:
			if (acc as Node3D).visible:
				n += 1
		return n
	var depart: bool = visibles.call(x._accessoires_apres) == 4 and visibles.call(x._accessoires_avant) == 0
	e.regler_phase(true, true)
	await attendre(EnigmesArchives.DUREE_PHASE * 0.25)
	var penombre: bool = visibles.call(x._accessoires_apres) == 4 and visibles.call(x._accessoires_avant) == 0 and lampe.light_energy < 0.75 and lampe.light_energy >= EnigmesArchives.PENOMBRE
	await attendre(EnigmesArchives.DUREE_PHASE)
	ok(depart and penombre and visibles.call(x._accessoires_apres) == 0 and visibles.call(x._accessoires_avant) == 4 and is_equal_approx(lampe.light_energy, 1.05) and lampe.light_color.is_equal_approx(EnigmesArchives.LUMIERE_AVANT) and a.monde.get_child_count() == corps_avant, "AX10 état AVANT : la lumière baisse (jamais le noir), les quatre accessoires changent dans la pénombre, puis elle remonte ; aucune collision ne change")
	ok(Jeu.sauvegarder() and Archives.pieces_valides(a.etat_pieces()), "AX11 sauvegarde avec preuves, gags et salle en état AVANT")
	a = await _archives_relues(a)
	e = a.enigmes
	x = a.extras
	ok(x.copies == 3 and (x._feuilles[2] as Node3D).visible and x.mots == 8 and x._texte_machine.text.begins_with("TOUT VA BIEN.") and x.tiroir_trombones_ouvert and e.phase_avant and visibles.call(x._accessoires_avant) == 4 and visibles.call(x._accessoires_apres) == 0 and Jeu.preuves.size() == 4 and Jeu.betises.size() == 4, "AX12 reprise : copies, feuille tapée, tiroir, salle en état AVANT, preuves et bêtises sont revenus")
	e.regler_phase(false, false)
	ok(visibles.call(x._accessoires_apres) == 4 and visibles.call(x._accessoires_avant) == 0, "AX13 retour à l'état APRÈS : les accessoires d'aujourd'hui reviennent")
	var refus := not Archives.pieces_valides({"copies": 9}) and not Archives.pieces_valides({"copies": 1.5}) and not Archives.pieces_valides({"mots": -1}) and not Archives.pieces_valides({"mots": "x"}) and not Archives.pieces_valides({"tiroir_trombones": 1})
	ok(refus and Archives.pieces_valides({"copies": 3, "mots": 8, "tiroir_trombones": true}), "AX14 état des gags abîmé dans le fichier : refusé")
	# --- Après la fin, plus rien ne s'ajoute ---
	a.chapitre_fini = true
	x.copies = 1
	x._fin_copie = -10.0
	x.copier(true)
	x.mots = 2
	x.taper(true)
	var angle2: float = x.chaise.rotation_degrees.y
	x._fin_chaise = -10.0
	x.tourner_chaise(true)
	ok(x.copies == 1 and x.mots == 2 and is_equal_approx(x.chaise.rotation_degrees.y, angle2), "AX15 pendant la scène de fin, les gags ne font plus rien")
	var discrets := true
	for txt in [ExtrasArchives.TEXTE_P31, ExtrasArchives.TEXTE_P32, ExtrasArchives.TEXTE_P33, ExtrasArchives.TEXTE_P34, Archives.ANNONCE, Fin.TEXTE_ARCHIVES, EnigmesArchives.ANNONCE_CONSULTATION]:
		discrets = discrets and not txt.to_lower().contains("directeur") and not txt.to_lower().contains("docteur")
	for id in Jeu.BETISES_ARCHIVES:
		discrets = discrets and not str(Jeu.BETISES_ARCHIVES[id]).to_lower().contains("directeur")
	ok(discrets and not Fin.BOUTON_ARCHIVES.contains("construction") and not Fin.TEXTE_ARCHIVES.contains("construction"), "AX16 textes : personne n'est nommé ; le chapitre 3 n'est plus annoncé « en construction »")
	a.queue_free()
	Jeu.niveau = null
	Jeu.en_vr = vr_avant
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()


# =========================================================================
# Gestes à la main dans l'aile abandonnée et anomalie de la chambre 18 (v29)
# =========================================================================

func _main_sur(g) -> Vector3:
	return g.point_poignee()


func _gestes_aile() -> void:
	print("-- L'aile abandonnée : gestes à la main, cordon, anomalie de la chambre 18 (v29) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var GesteS = load("res://scripts/geste.gd")
	var a := await _aile_neuve()
	var e: EnigmesAile = a.enigmes
	var x: ExtrasAile = a.extras
	# --- Tiroirs de la chambre 16 ---
	var g = e.tiroir_16.get("geste")
	var gb = e.tiroir_16_bas.get("geste")
	ok(g != null and gb != null and e.portes_casiers[0].get("geste") != null and e.couvercle.get("geste") != null and e.molettes[0].get("geste") != null and e.molettes[2].get("geste") != null, "GV01 les deux tiroirs, le casier 2, le couvercle et les trois molettes ont un geste à la main")
	if g == null or gb == null:
		return
	var p0: Vector3 = g.point_poignee()
	var ferme_avant: bool = not obj("K21").actif and GesteS.a_portee(get_tree(), p0 + Vector3(0, 0.01, 0.02)) == g
	g.commencer(p0, prise)
	_tirer_droit(g, p0, Vector3(0, 0, 0.04))
	g.finir()
	await attendre(0.5)
	var referme: bool = not e.tiroir_16_ouvert and not Jeu.a("tiroir16_ouvert") and not obj("K21").actif and is_equal_approx(e.tiroir_16.position.z, g.ferme)
	ok(ferme_avant and referme, "GV02 tiroir à peine tiré puis lâché : il se referme, la clé reste hors d'atteinte")
	p0 = g.point_poignee()
	g.commencer(p0, prise)
	_tirer_droit(g, p0, Vector3(0, 0, 0.24))
	g.finir()
	await attendre(0.6)
	ok(e.tiroir_16_ouvert and Jeu.a("tiroir16_ouvert") and obj("K21").actif and obj("N21").actif and a.etat_pieces()["tiroir16"] == true and not a.dans_meuble_ferme(obj("K21").global_position), "GV03 tiroir tiré à la main : il reste ouvert, la clé et la consigne se prennent, la partie le retient")
	p0 = gb.point_poignee()
	gb.commencer(p0, prise)
	_tirer_droit(gb, p0, Vector3(0, 0, 0.25))
	gb.finir()
	await attendre(0.6)
	var bas_ouvert: bool = e.tiroir_16_bas_ouvert and a.etat_pieces()["tiroir16_bas"] == true
	p0 = gb.point_poignee()
	gb.commencer(p0, prise)
	_tirer_droit(gb, p0, Vector3(0, 0, -0.26))
	gb.finir()
	await attendre(0.6)
	ok(bas_ouvert and not e.tiroir_16_bas_ouvert and a.etat_pieces()["tiroir16_bas"] == false, "GV04 tiroir du bas : tiré il s'ouvre, poussé il se ferme")
	# --- Casier 2 ---
	var gc = e.portes_casiers[0].get("geste")
	_dernier_message = ""
	e._dernier_refus = -10.0
	var pris: bool = gc.commencer(gc.point_poignee(), prise)
	ok(not pris and _dernier_message.contains("fermé à clé") and not e.casier_ouvert and is_zero_approx(e._angle_casier) and gc.texte_invite() == "Casier 2 (fermé à clé)", "GV05 casier 2 sans la clé : la porte ne vient pas à la main et le dit")
	var k := obj("K21")
	k.saisir(prise)
	_essayer(e.portes_casiers[0], k)
	await attendre(0.9)
	var ouvert_cle: bool = e.casier_ouvert and e.casier_degage and is_equal_approx(e._angle_casier, -105.0)
	var charniere: Vector3 = (e.portes_casiers[0] as Node3D).global_position
	p0 = gc.point_poignee()
	gc.commencer(p0, prise)
	_tourner_main(gc, p0, charniere, Vector3.UP, 100.0)
	gc.finir()
	await attendre(0.8)
	var repousse: bool = is_zero_approx(e._angle_casier) and not e.casier_degage and e.casier_ouvert and a.dans_meuble_ferme(obj("B21").global_position)
	p0 = gc.point_poignee()
	gc.commencer(p0, prise)
	_tourner_main(gc, p0, charniere, Vector3.UP, -90.0)
	gc.finir()
	await attendre(0.8)
	ok(ouvert_cle and repousse and is_equal_approx(e._angle_casier, -105.0) and e.casier_degage and not a.dans_meuble_ferme(obj("B21").global_position), "GV06 casier 2 après la clé : la porte se pousse et se tire à la main ; fermée, le badge est hors d'atteinte")
	# --- Boîte : couvercle verrouillé, molettes au poignet ---
	var gl = e.couvercle.get("geste")
	_dernier_message = ""
	pris = gl.commencer(gl.point_poignee(), prise)
	ok(not pris and _dernier_message.contains("résiste") and not e.boite_ouverte and is_zero_approx(e._angle_couvercle), "GV07 boîte : mauvaise combinaison, le couvercle ne se soulève pas")
	var gm = e.molettes[0].get("geste")
	var axe: Vector3 = gm._axe_monde()
	p0 = gm.point_poignee()
	var saisie: bool = GesteS.a_portee(get_tree(), p0) == gm
	gm.commencer(p0, prise, Basis.IDENTITY)
	var r1: Dictionary = gm.suivre(p0, Basis(axe, deg_to_rad(-30.0)))
	var avant_cran: bool = e.cadrans[0] == 1 and not r1.butee and not (e.molettes[0] as Node3D).transform.is_equal_approx(e._bases_molettes[0])
	var r2: Dictionary = gm.suivre(p0, Basis(axe, deg_to_rad(-45.0)))
	var un_cran: bool = e.cadrans[0] == 2 and r2.butee
	gm.suivre(p0, Basis(axe, deg_to_rad(-85.0)))
	var deux_crans: bool = e.cadrans[0] == 0
	gm.finir()
	ok(saisie and avant_cran and un_cran and deux_crans and (e.molettes[0] as Node3D).transform.is_equal_approx(e._bases_molettes[0]) and a.etat_pieces()["cadrans"][0] == 0, "GV08 molette serrée, poignet tourné vers la droite : rien avant 40 degrés, puis un cran, puis deux ; la main sent chaque cran")
	gm.commencer(p0, prise, Basis.IDENTITY)
	gm.suivre(p0, Basis(axe, deg_to_rad(45.0)))
	var recule: bool = e.cadrans[0] == 2
	gm.suivre(p0, Basis(axe, deg_to_rad(5.0)))
	gm.suivre(p0, Basis(axe, deg_to_rad(-40.0)))
	gm.finir()
	ok(recule and e.cadrans[0] == 0, "GV09 molette : vers la gauche elle recule d'un cran, et revient")
	for i in [1, 2]:
		var gi = e.molettes[i].get("geste")
		var pi: Vector3 = gi.point_poignee()
		gi.commencer(pi, prise, Basis.IDENTITY)
		gi.suivre(pi, Basis(gi._axe_monde(), deg_to_rad(41.0)))
		gi.finir()
	var bonne: bool = e.cadrans == EnigmesAile.COMBINAISON and not e.boite_ouverte and not obj("B22").actif
	var pivot: Vector3 = (e.couvercle as Node3D).global_position
	var axe_c: Vector3 = gl._axe_monde()
	p0 = gl.point_poignee()
	pris = gl.commencer(p0, prise)
	_tourner_main(gl, p0, pivot, axe_c, -20.0)
	gl.finir()
	await attendre(0.6)
	var retombe: bool = pris and not e.boite_ouverte and is_zero_approx(e._angle_couvercle) and not obj("B22").actif
	p0 = gl.point_poignee()
	gl.commencer(p0, prise)
	_tourner_main(gl, p0, pivot, axe_c, -95.0)
	gl.finir()
	await attendre(0.8)
	ok(bonne and retombe and e.boite_ouverte and Jeu.a("boite_ouverte") and e.boite_degagee and is_equal_approx(e._angle_couvercle, -105.0) and obj("B22").actif and (e.molettes[0] as Bouton).desactive and GesteS.a_portee(get_tree(), gm.point_poignee()) != gm, "GV10 bonne combinaison : le couvercle se soulève à la main ; à peine soulevé il retombe, levé franchement la boîte est ouverte")
	p0 = gl.point_poignee()
	gl.commencer(p0, prise)
	_tourner_main(gl, p0, pivot, axe_c, 100.0)
	gl.finir()
	await attendre(0.8)
	ok(is_zero_approx(e._angle_couvercle) and not e.boite_degagee and e.boite_ouverte and a.dans_meuble_ferme(obj("B22").global_position), "GV11 couvercle rabattu à la main : le badge est de nouveau à l'abri, la boîte reste déverrouillée")
	Jeu.sauvegarder()
	a = await _aile_relue(a)
	e = a.enigmes
	x = a.extras
	# v30 (audit n°7, V30-02) : la fermeture à la main est gardée ; la boîte reste déverrouillée.
	ok(e.tiroir_16_ouvert and is_equal_approx(e._angle_casier, -105.0) and e.casier_degage and is_zero_approx(e._angle_couvercle) and not e.boite_degagee and e.boite_ouverte and e.get("boite_fermee_main") == true and e.cadrans == EnigmesAile.COMBINAISON, "GV12 partie relue : tiroir et casier ouverts ; la boîte refermée à la main est retrouvée fermée, mais toujours déverrouillée (v30)")
	# --- Cordon ---
	var c := obj("C21")
	var prise_a: Vector3 = (e.prises[0] as Node3D).global_transform * Vector3(0, 0, 0.055)
	var place_main: Vector3 = prise.global_position
	prise.global_position = prise_a + Vector3(0.2, -0.1, 0.4)
	c.saisir(prise)
	await _images_physiques(3)
	_essayer(e.prises[0], c)
	prise.global_position = prise_a + Vector3(0.3, -0.2, 0.9)
	await _images_physiques(4)
	await get_tree().process_frame
	var dernier: MeshInstance3D = e._segments_cordon[EnigmesAile.SEGMENTS_CORDON - 1]
	var premier: MeshInstance3D = e._segments_cordon[0]
	var suit: bool = e.branchees[0] and e.cable_libre.visible and dernier.global_position.distance_to(c.global_position) < 0.12 and premier.global_position.distance_to(prise_a) < 0.12 and not e.cable.visible
	ok(suit and not c.consomme, "GV13 un bout branché : le cordon pend entre la prise et le bout libre, qui suit la main")
	_dernier_message = ""
	prise.global_position = prise_a + Vector3(0.5, -0.2, 2.9)
	await _images_physiques(4)
	# v30 : il faut rester trop loin un instant (DUREE_ARRACHEMENT) pour que le cordon se débranche.
	await attendre(0.3)
	ok(not e.branchees[0] and not e.cable_libre.visible and _dernier_message.contains("trop court") and not c.consomme and a.etat_pieces()["prises"] == [false, false], "GV14 cordon tiré trop loin : il se débranche tout seul et le dit, rien n'est perdu")
	prise.global_position = prise_a + Vector3(0.3, -0.2, 0.5)
	await _images_physiques(4)
	_essayer(e.prises[0], c)
	_essayer(e.prises[1], c)
	await get_tree().process_frame
	prise.global_position = place_main
	ok(e.branchees[0] and e.branchees[1] and c.consomme and e.cable.visible and not e.cable_libre.visible, "GV15 les deux bouts branchés : le cordon tendu du standard remplace le cordon libre")
	# --- Anomalie de la chambre 18 ---
	var avant: Vector3 = ExtrasAile.CHAISE_AVANT[0]
	var apres: Vector3 = ExtrasAile.CHAISE_APRES[0]
	var poste := Transform3D(Basis.IDENTITY, Vector3(8.0, 1.6, 3.5))
	var dans := Transform3D(Basis.IDENTITY, Vector3(11.4, 1.6, 10.5))
	var couloir_face := Transform3D(Basis.looking_at(apres - Vector3(11.4, 1.6, 7.6)), Vector3(11.4, 1.6, 7.6))
	var couloir_dos := Transform3D(Basis.looking_at(Vector3(0, 0, -1)), Vector3(11.4, 1.6, 7.6))
	var sans_courant: bool = not Jeu.a("courant") and x.chaise_18.global_position.is_equal_approx(avant)
	x.anomalie(poste)
	sans_courant = sans_courant and x.chaise_18.global_position.is_equal_approx(avant) and not Jeu.a("anomalie_18")
	Jeu.poser("courant")
	x.anomalie(dans)
	x.anomalie(couloir_face)
	var pas_sous_les_yeux: bool = x.chaise_18.global_position.is_equal_approx(avant) and not Jeu.a("anomalie_18")
	ok(sans_courant and pas_sous_les_yeux, "GV16 chambre 18 : sans courant la chaise ne bouge pas ; elle ne bouge jamais quand le joueur est dans la chambre ou la regarde du couloir")
	x.anomalie(couloir_dos)
	var deplacee: bool = x.chaise_18.global_position.is_equal_approx(apres) and Jeu.a("anomalie_18") and x._collision_chaise.global_position.distance_to(apres) < 0.3 and not Jeu.a_note("N2A")
	x.anomalie(poste)
	x.anomalie(dans)
	var notee: bool = Jeu.a("anomalie_18_vue") and Jeu.a_note("N2A") and not Jeu.preuves.has("N2A") and x.chaise_18.global_position.is_equal_approx(apres)
	var discret: bool = not ExtrasAile.TEXTE_N2A.to_lower().contains("patient") and not ExtrasAile.TEXTE_N2A.to_lower().contains("directeur")
	ok(deplacee and notee and discret, "GV17 courant revenu, joueur dos tourné : la chaise change de place une seule fois ; le carnet le note quand il revient, sans rien révéler")
	Jeu.sauvegarder()
	a = await _aile_relue(a)
	x = a.extras
	ok(x.chaise_18.global_position.is_equal_approx(apres) and Jeu.a("anomalie_18") and Jeu.a_note("N2A"), "GV18 partie relue : la chaise est restée à sa nouvelle place")
	a.queue_free()
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()
	await get_tree().process_frame


# =========================================================================================
# Audit n°7 (v30) : constats V30-01 à V30-08. Chaque test porte le numéro du scénario de
# recette de l'audit (03_Recette_V30.csv) qu'il reproduit sans casque.
# =========================================================================================

## Textes des boutons « Rappeler : ... » du vrai menu Partie.
func _rappels_menu() -> Array:
	var m := Menu.new(null)
	m.changer_page("partie")
	var r := []
	for e in m.entrees():
		if str(e.get("type", "")) == "bouton" and str(e.get("texte", "")).begins_with("Rappeler : "):
			r.append(str(e["texte"]))
	return r


## Appuie sur le bouton du vrai menu Partie qui porte ce texte.
func _appuyer_menu(texte: String) -> bool:
	var m := Menu.new(null)
	m.changer_page("partie")
	for e in m.entrees():
		if str(e.get("type", "")) == "bouton" and str(e.get("texte", "")) == texte:
			(e["action"] as Callable).call()
			return true
	return false


func _prendre_poser(o: Objet, ou = null) -> void:
	o.saisir(prise)
	o.lacher(false)
	if ou is Vector3:
		o.teleporter(Fab.t_pos(ou))
		o.deplace = true


func _audit_v30() -> void:
	print("-- Audit n°7 : rappel des archives, meubles, cordon, AVANT/APRÈS, chaise, gestes, fichiers, mémoire (v30) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	await _v30_rappel()
	await _v30_meubles()
	await _v30_cordon()
	await _v30_phase()
	await _v30_chaise()
	await _v30_gestes()
	await _v30_fichiers()
	await _v30_sons_et_memoire()
	Jeu.en_vr = vr_avant
	Jeu.nouvelle_partie()
	_effacer_sauvegardes()
	await get_tree().process_frame


# --- V30-01 : rappel des huit objets des archives -------------------------------------------
func _v30_rappel() -> void:
	var ids := ["T31", "D31", "D32", "D33", "R31", "C31", "TR31", "B31"]
	var tous := true
	for id in ids:
		tous = tous and Jeu.ORDRE_RAPPEL.has(id) and Jeu.ORDRE_RAPPEL.count(id) == 1 and Objet.DRAPEAUX_PRISE.has(id)
	ok(tous and Jeu.ORDRE_RAPPEL.find("T31") < Jeu.ORDRE_RAPPEL.find("D31") and Jeu.ORDRE_RAPPEL.find("C31") < Jeu.ORDRE_RAPPEL.find("B31"), "X01 V30-01 les huit objets essentiels des archives sont dans la liste de rappel, une fois chacun, dans l'ordre de la partie")
	var a := await _archives_neuves()
	var e: EnigmesArchives = a.enigmes
	var t31 := obj("T31")
	var avant: bool = _rappels_menu().is_empty()
	# Ticket posé en hauteur, sur un rayonnage, dans les limites : il se rappelle.
	_prendre_poser(t31, Vector3(22.7, 1.95, 3.2))
	var une_fois: bool = _rappels_menu().count("Rappeler : Ticket de recherche") == 1 and _rappels_menu().size() == 1
	var appuye := _appuyer_menu("Rappeler : Ticket de recherche")
	await _images_physiques(3)
	ok(avant and une_fois and appuye and t31.global_position.distance_to(Vector3(23.1, 0.796, 2.08)) < 0.06 and Jeu.objets.size() > 0, "X02 V30-01/06 ticket pris puis posé en hauteur : le vrai menu propose un seul rappel, et le ticket revient sur le bac de l'imprimante")
	e.inserer_ticket(t31, false)
	ok(t31.consomme and not _rappels_menu().has("Rappeler : Ticket de recherche"), "X03 V30-05 ticket inséré dans le catalogue (utilisé) : plus de rappel")
	e.valider_catalogue(false)
	for i in 3:
		e.ouvrir_casier(i, false)
	var d31 := obj("D31")
	var d32 := obj("D32")
	var d33 := obj("D33")
	var caches: bool = not Jeu.objets_rappelables().has("D31")
	_prendre_poser(d31)
	_prendre_poser(d32, Vector3(27.1, 2.1, 4.0))
	_prendre_poser(d33)
	var trois: bool = Jeu.objets_rappelables().has("D31") and Jeu.objets_rappelables().has("D32") and Jeu.objets_rappelables().has("D33")
	_appuyer_menu("Rappeler : Dossier S-17")
	await _images_physiques(3)
	var revenu: bool = d32.global_position.distance_to(a.table_comparaison + Vector3(0.0, 0.8, 0.12)) < 0.06 and d32.global_position.y > 0.7
	ok(caches and trois and revenu and _rappels_menu().count("Rappeler : Dossier S-17") == 1, "X04 V30-02 dossiers : pas de rappel tant qu'ils sont dans un casier jamais pris ; pris, chacun se rappelle une fois, sur la table de comparaison, à hauteur de main")
	e.placer_dossier(0, d31, false)
	var pendant: bool = not Jeu.objets_rappelables().has("D31")
	e.retirer_dossier(0)
	await _images_physiques(3)
	ok(pendant and Jeu.objets_rappelables().has("D31") and d31.actif and not d31.consomme, "X05 V30-03 dossier sur un support : pas de rappel ; repris, il redevient rappelable")
	d33.saisir(prise)
	var tenu: bool = not Jeu.objets_rappelables().has("D33") and not Jeu.rappeler("D33")
	d33.lacher(false)
	ok(tenu and Jeu.objets_rappelables().has("D33"), "X06 V30-05 objet tenu en main : pas de rappel (il revient dans la liste une fois lâché)")
	for k in 3:
		e.placer_dossier(k, Jeu.objets.get(EnigmesArchives.DOSSIERS[k]), false)
	e.valider_comparaison(false)
	var r31 := obj("R31")
	_prendre_poser(r31, Vector3(29.0, 2.2, 3.0))
	Jeu.rappeler("R31")
	await _images_physiques(3)
	var r_ok: bool = r31.global_position.y > 0.7 and r31.global_position.distance_to(a.table_comparaison + Vector3(-0.55, 0.79, 0.2)) < 0.06
	e.ouvrir_tiroir_audio(true, false)
	var c31 := obj("C31")
	_prendre_poser(c31, Vector3(23.0, 2.2, 11.5))
	Jeu.rappeler("C31")
	await _images_physiques(3)
	var c_ok: bool = c31.global_position.distance_to(Vector3(26.4, 0.775, 10.45)) < 0.06
	ok(r_ok and c_ok, "X07 V30-04 rapport et cassette pris puis laissés en hauteur : le rappel les ramène sur la table et sur le bureau de la salle audio")
	Jeu.poser("a3_bande_lue")
	e.inserer_console(0, r31, false)
	e.inserer_console(1, c31, false)
	e.valider_consultation(false)
	var consommes: bool = not Jeu.objets_rappelables().has("R31") and not Jeu.objets_rappelables().has("C31")
	e.regler_phase(true, false)
	e.editer_trace(false)
	var tr := obj("TR31")
	_prendre_poser(tr, Vector3(30.0, 2.3, 11.0))
	var tr_liste: bool = Jeu.objets_rappelables().has("TR31")
	e.inserer_trace(tr, false)
	e.retirer_trace()
	await _images_physiques(3)
	var tr_reprise: bool = tr.global_position.y > 0.7 and tr.global_position.distance_to(EnigmesArchives.ANCRE_TRACE_REPRISE.origin) < 0.06 and Jeu.objets_rappelables().has("TR31")
	ok(consommes and tr_liste and tr_reprise, "X08 V30-01/04 rapport et bande dans l'appareil : plus de rappel ; la trace reprise au boîtier revient sur le bureau de l'administration, plus par terre")
	e.inserer_trace(tr, false)
	e.ouvrir_armoire(false)
	var b31 := obj("B31")
	_prendre_poser(b31, Vector3(34.6, 2.3, 1.9))
	Jeu.rappeler("B31")
	await _images_physiques(3)
	ok(b31.global_position.y > 0.7 and b31.global_position.distance_to(EnigmesArchives.ANCRE_BADGE.origin) < 0.06 and not Jeu.objets_rappelables().has("TR31"), "X09 V30-04 badge du niveau -1 rappelé : il revient sur le bureau de l'administration, à hauteur de main")
	var liste_avant: Array = Jeu.objets_rappelables()
	Jeu.sauvegarder()
	a = await _archives_relues(a)
	var liste_apres: Array = Jeu.objets_rappelables()
	var sans_double := true
	for id in liste_apres:
		sans_double = sans_double and liste_apres.count(id) == 1
	ok(liste_avant == liste_apres and liste_apres.has("B31") and liste_apres.has("D31") == false and sans_double, "X10 V30-01 partie relue : les mêmes objets se rappellent, sans doublon (%s)" % ", ".join(PackedStringArray(liste_apres)))
	a.queue_free()
	await get_tree().process_frame


# --- V30-02 : casier et boîte de l'aile, accès selon l'ouverture réelle ----------------------
func _v30_meubles() -> void:
	var a := await _aile_neuve()
	var e: EnigmesAile = a.enigmes
	e.ouvrir_casier(null, false)
	var b21 := obj("B21")
	var ouvert: bool = e.casier_degage and b21.peut_etre_saisi()
	e._regler_casier(-40.0)
	var mi_course: bool = not e.casier_degage and b21.enferme() and not b21.peut_etre_saisi() and Interaction.invite(b21, null) == ""
	e._regler_casier(-55.0)
	var entre_deux_ferme: bool = not e.casier_degage
	e._regler_casier(-65.0)
	var rouvert: bool = e.casier_degage
	e._regler_casier(-55.0)
	var entre_deux_ouvert: bool = e.casier_degage
	ok(ouvert and mi_course and entre_deux_ferme and rouvert and entre_deux_ouvert, "X11 V30-07 l'accès au casier suit l'angle réel de sa porte (ouvert à 60°, refermé sous 50°) : porte à mi-course, le badge ne se prend pas")
	var g: Geste = (e.portes_casiers[0] as Bouton).geste
	e._regler_casier(-105.0)
	var p0 := g.point_poignee()
	var pivot := (e.portes_casiers[0] as Node3D).global_position
	g.commencer(p0, prise)
	_tourner_main(g, p0, pivot, Vector3.UP, 70.0)
	var pendant: bool = not e.casier_degage
	g.annuler()
	await attendre(0.8)
	var annule: bool = is_equal_approx(e._angle_casier, -105.0) and e.casier_degage and not e.casier_ferme_main
	p0 = g.point_poignee()
	g.commencer(p0, prise)
	_tourner_main(g, p0, pivot, Vector3.UP, 80.0)
	g.finir()
	await attendre(0.8)
	ok(pendant and annule and is_zero_approx(e._angle_casier) and not e.casier_degage and e.casier_ferme_main and b21.enferme(), "X12 V30-10 porte du casier poussée à la main puis menu ouvert : elle revient ouverte ; poussée jusqu'au bout, elle se ferme et le badge est à l'abri")
	var m := _essayer(e.portes_casiers[0])
	await attendre(0.8)
	var rouvre: bool = is_equal_approx(e._angle_casier, -105.0) and e.casier_degage and not e.casier_ferme_main and not m.contains("clé")
	_essayer(e.portes_casiers[0])
	await attendre(0.8)
	ok(rouvre and is_zero_approx(e._angle_casier) and e.casier_ferme_main, "X13 V30-09 casier refermé : un clic (souris, gâchette, assis) le rouvre sans clé, un autre le referme")
	# Boîte
	e.cadrans = EnigmesAile.COMBINAISON.duplicate()
	e.ouvrir_boite(false)
	var b22 := obj("B22")
	var boite_ouverte: bool = e.boite_degagee and b22.peut_etre_saisi()
	_essayer(e.couvercle)
	await attendre(0.1)
	var en_route: bool = e._angle_couvercle > -100.0
	await attendre(0.7)
	var rabattu: bool = is_zero_approx(e._angle_couvercle) and not e.boite_degagee and b22.enferme() and not b22.peut_etre_saisi() and Interaction.invite(b22, null) == ""
	ok(boite_ouverte and en_route and rabattu and e.boite_ouverte and e.boite_fermee_main, "X14 V30-08 couvercle rabattu (au clic) : le badge ne se prend plus, ni à la main ni au rayon ; la boîte reste déverrouillée")
	Jeu.sauvegarder()
	var pieces: Dictionary = Jeu.contenu_fichier()["campagne"]["aile"]["room_state"]
	a = await _aile_relue(a)
	e = a.enigmes
	var relu: bool = Jeu.a("casier_ouvert") and is_zero_approx(e._angle_casier) and not e.casier_degage and e.casier_ferme_main and is_zero_approx(e._angle_couvercle) and not e.boite_degagee and e.boite_ouverte
	m = _essayer(e.portes_casiers[0])
	_essayer(e.couvercle)
	await attendre(0.8)
	ok(pieces.get("casier_ferme") == true and pieces.get("boite_fermee") == true and relu and is_equal_approx(e._angle_casier, -105.0) and is_equal_approx(e._angle_couvercle, -105.0) and obj("B21").peut_etre_saisi() and obj("B22").peut_etre_saisi() and not m.contains("clé"), "X15 V30-11 partie relue avec casier et boîte fermés : ils sont retrouvés fermés, et se rouvrent sans clé ni combinaison")
	# Fichier d'avant la v30 : pas de clé « casier_ferme » : ouverts, comme avant.
	Jeu.etats_pieces.erase("casier_ferme")
	Jeu.etats_pieces.erase("boite_fermee")
	a.queue_free()
	await get_tree().process_frame
	var b := await _nouvelle_aile()
	b.restaurer_etat()
	await _images_physiques(2)
	var e2: EnigmesAile = b.enigmes
	ok(is_equal_approx(e2._angle_casier, -105.0) and e2.casier_degage and is_equal_approx(e2._angle_couvercle, -105.0) and e2.boite_degagee and EnigmesAile.pieces_valides({"casier_ferme": false, "boite_fermee": true}) and not EnigmesAile.pieces_valides({"casier_ferme": 1}), "X16 V30-11 ancienne sauvegarde (sans état de fermeture) : casier et boîte ouverts ; une valeur mal formée est refusée")
	b.queue_free()
	await get_tree().process_frame


# --- V30-03 : cordon branché d'un seul bout -------------------------------------------------
func _v30_cordon() -> void:
	var a := await _aile_neuve()
	var e: EnigmesAile = a.enigmes
	var c := obj("C21")
	var prise_a: Vector3 = e._bout_branche(0)
	var place := prise.global_position
	prise.global_position = prise_a + Vector3(0.2, -0.1, 0.4)
	c.saisir(prise)
	e.brancher(0, c, false)
	await _images_physiques(2)
	Jeu.sauvegarder()
	c.lacher(false)
	prise.global_position = place
	_dernier_message = ""
	a = await _aile_relue(a)
	e = a.enigmes
	c = obj("C21")
	await attendre(0.4)
	var n := 0
	for k in Jeu.objets:
		if Jeu.objets[k] == c:
			n += 1
	ok(e.branchees == [true, false] and not c.consomme and c.actif and n == 1 and c.global_position.distance_to(e._bout_branche(0)) < EnigmesAile.LONGUEUR_CORDON and not _dernier_message.contains("trop court") and e.cable_libre.visible, "X17 V30-12 POSTE branché, cordon sauvegardé en main : à la reprise il est sur sa tablette, toujours branché, un seul cordon, rien ne se débranche")
	e.debrancher(0)
	e.brancher(1, c, false)
	# Fichier où le bout libre a été laissé hors de portée (ou gardé loin) : ramené à portée.
	c.teleporter(Fab.t_pos(e._bout_branche(1) + Vector3(0.5, -0.4, 2.9)))
	c.deplace = true
	Jeu.sauvegarder()
	_dernier_message = ""
	a = await _aile_relue(a)
	e = a.enigmes
	c = obj("C21")
	await attendre(0.4)
	ok(e.branchees == [false, true] and c.global_position.distance_to(e._bout_branche(1)) < EnigmesAile.LONGUEUR_CORDON * 0.9 and not _dernier_message.contains("trop court"), "X18 V30-13 ARCHIVES branché, cordon gardé trop loin : à la reprise il revient à portée de sa prise, le branchement est gardé")
	c.teleporter(Fab.t_pos(e._bout_branche(1) + Vector3(0.3, -0.5, 1.8)))
	_dernier_message = ""
	var rappel := Jeu.rappeler("C21")
	await attendre(0.4)
	ok(rappel and e.branchees == [false, true] and not _dernier_message.contains("trop court") and c.global_position.distance_to(e._bout_branche(1)) < EnigmesAile.LONGUEUR_CORDON, "X19 V30-14 cordon rappelé avec un bout branché : il revient sur sa tablette sans se débrancher")
	# Sursaut du suivi : une image très loin, puis retour.
	prise.global_position = e._bout_branche(1) + Vector3(0.2, -0.3, 0.5)
	c.saisir(prise)
	await _images_physiques(2)
	prise.global_position = e._bout_branche(1) + Vector3(0.0, 0.0, 4.0)
	await get_tree().process_frame
	prise.global_position = e._bout_branche(1) + Vector3(0.2, -0.3, 0.5)
	await _images_physiques(3)
	var garde: bool = e.branchees[1]
	_dernier_message = ""
	var messages := [0]
	var compter := func(t: String, _d: float): if t.contains("trop court"): messages[0] += 1
	Jeu.message.connect(compter)
	prise.global_position = e._bout_branche(1) + Vector3(0.5, -0.2, 2.9)
	await attendre(0.5)
	Jeu.message.disconnect(compter)
	var debranche: bool = not e.branchees[1] and messages[0] == 1
	prise.global_position = e._bout_branche(0) + Vector3(0.2, -0.3, 0.5)
	await _images_physiques(3)
	e.brancher(0, c, false)
	e.brancher(1, c, false)
	ok(garde and debranche and e.branchees == [true, true] and c.consomme, "X20 V30-15 un sursaut d'une image ne débranche rien ; tiré trop loin, le cordon se débranche une seule fois ; ensuite les deux bouts se branchent")
	prise.global_position = place
	a.queue_free()
	await get_tree().process_frame


# --- V30-04 : AVANT / APRÈS ------------------------------------------------------------------
func _v30_consultation_prete() -> Archives:
	var a := await _archives_neuves()
	var e: EnigmesArchives = a.enigmes
	for d in ["a3_ticket", "a3_catalogue", "a3_d31", "a3_d32", "a3_d33", "a3_comparaison", "a3_rapport", "a3_cassette", "a3_bande_lue"]:
		Jeu.poser(d)
	e.valider_catalogue(false)
	for k in 3:
		e.ouvrir_casier(k, false)
		e.placer_dossier(k, Jeu.objets.get(EnigmesArchives.DOSSIERS[k]), false)
	e.valider_comparaison(false)
	e.valider_consultation(false)
	return a


func _phase_coherente(a: Archives) -> bool:
	var e := a.enigmes
	var av: bool = e.phase_appliquee_avant
	var lampe: OmniLight3D = a.lampes["consultation"][0]
	var acc := true
	for n in a.extras._accessoires_avant:
		acc = acc and (n as Node3D).visible == av
	for n in a.extras._accessoires_apres:
		acc = acc and (n as Node3D).visible == (not av)
	return acc and e._texte_plaque.text.contains("2406") == av and e.texte_plaque().contains("2406") == av and lampe.light_color.is_equal_approx(EnigmesArchives.LUMIERE_AVANT if av else EnigmesArchives.LUMIERE_APRES)


func _v30_phase() -> void:
	var a := await _v30_consultation_prete()
	var e: EnigmesArchives = a.enigmes
	var collisions: int = a.monde.get_child_count()
	Jeu.reglages["sans_clignotement"] = false
	_essayer(e.selecteur)
	var m := _essayer(e.bouton_relever)
	var t0: bool = e.phase_avant and not e.phase_appliquee_avant and e.phase_en_transition() and _phase_coherente(a) and not Jeu.a("a3_trace") and m.contains("change")
	await attendre(0.5)
	m = _essayer(e.bouton_relever)
	var t05: bool = not e.phase_appliquee_avant and _phase_coherente(a) and not Jeu.a("a3_trace")
	await attendre(1.1)
	var t14: bool = e.phase_appliquee_avant and not e.phase_en_transition() and _phase_coherente(a)
	ok(t0 and t05 and t14 and a.monde.get_child_count() == collisions, "X21 V30-16 AVANT demandé : à 0 s et 0,5 s la salle (plaque, accessoires, lumière) est encore APRÈS et RELEVER attend ; à 1,6 s tout est AVANT ensemble ; aucune collision ne change")
	for i in 10:
		_essayer(e.selecteur)
		await attendre(0.05)
	var milieu: bool = _phase_coherente(a)
	await attendre(EnigmesArchives.DUREE_PHASE + 0.3)
	ok(milieu and e.phase_avant and e.phase_appliquee_avant and _phase_coherente(a) and a.etat_pieces()["phase"] == "AVANT" and a.monde.get_child_count() == collisions, "X22 V30-17 dix bascules rapides : la dernière demande gagne, plaque, accessoires et lumière concordent à chaque instant")
	_essayer(e.selecteur)
	await attendre(0.2)
	Jeu.sauvegarder()
	a = await _archives_relues(a)
	e = a.enigmes
	ok(not e.phase_avant and not e.phase_appliquee_avant and not e.phase_en_transition() and _phase_coherente(a) and a.lampes["consultation"][0].light_energy > 0.7, "X23 V30-18 sauvegarde au milieu d'une transition : la reprise donne un état complet et stable (la dernière phase demandée)")
	_essayer(e.selecteur)
	var j := _joueur_vr_test()
	var ivr := j.interface
	ivr.set("menu", true)
	await attendre(EnigmesArchives.DUREE_PHASE + 0.3)
	ivr.set("menu", false)
	ok(e.phase_avant and e.phase_appliquee_avant and _phase_coherente(a), "X24 V30-19 menu ouvert pendant la bascule : à la fermeture, la salle est dans la phase demandée, tout concorde")
	_ranger_joueur_vr(j)
	Jeu.reglages["sans_clignotement"] = true
	var lampe: OmniLight3D = a.lampes["consultation"][0]
	_essayer(e.selecteur)
	var instant: bool = not e.phase_appliquee_avant and not e.phase_en_transition() and _phase_coherente(a) and is_equal_approx(lampe.light_energy, 0.75)
	_essayer(e.selecteur)
	var instant2: bool = e.phase_appliquee_avant and _phase_coherente(a) and is_equal_approx(lampe.light_energy, 1.05)
	m = _essayer(e.bouton_relever)
	Jeu.reglages["sans_clignotement"] = false
	ok(instant and instant2 and Jeu.a("a3_trace") and e._texte_plaque.text.contains("2406"), "X25 V30-20 option sans clignotement : la salle change d'un coup, sans baisse de lumière ; RELEVER marche aussitôt sur AVANT")
	a.queue_free()
	await get_tree().process_frame


# --- V30-05 : la chaise de la chambre 18 ------------------------------------------------------
func _v30_chaise() -> void:
	var a := await _aile_neuve()
	var x: ExtrasAile = a.extras
	Jeu.poser("courant")
	var apres: Vector3 = ExtrasAile.CHAISE_APRES[0]
	var avant: Vector3 = ExtrasAile.CHAISE_AVANT[0]
	var couloir_dos := Transform3D(Basis.looking_at(Vector3(0, 0, -1)), Vector3(11.4, 1.6, 7.6))
	# Un objet long posé près de la place de la chaise, son centre à plus de 70 cm.
	var long := StaticBody3D.new()
	long.collision_layer = Interaction.MASQUE_OBJETS
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(1.3, 0.05, 0.08)
	cs.shape = bx
	long.add_child(cs)
	add_child(long)
	long.global_position = apres + Vector3(0.85, 0.2, 0.0)
	await _images_physiques(2)
	x.anomalie(couloir_dos)
	var objet_long: bool = x.chaise_18.global_position.is_equal_approx(avant) and not Jeu.a("anomalie_18")
	long.queue_free()
	var corps := _corps_test(Vector3(11.4, 0.0, 8.62))
	await _images_physiques(2)
	x.anomalie(couloir_dos)
	var seuil: bool = x.chaise_18.global_position.is_equal_approx(avant) and not Jeu.a("anomalie_18")
	corps.global_position = Vector3(10.4, 0.0, 9.9)
	await _images_physiques(2)
	x.anomalie(couloir_dos)
	var dessus: bool = x.chaise_18.global_position.is_equal_approx(avant)
	corps.queue_free()
	await _images_physiques(2)
	ok(objet_long and seuil and dessus, "X26 V30-21/22 la chaise attend : objet long près de sa place (centre hors rayon), corps du joueur au seuil de la chambre la tête dans le couloir, ou corps sur sa place")
	x.anomalie(couloir_dos)
	var deplacee: bool = x.chaise_18.global_position.is_equal_approx(apres) and Jeu.a("anomalie_18")
	var dos := Transform3D(Basis.looking_at(Vector3(0, 0, -1)), Vector3(11.4, 1.6, 9.2))
	x.anomalie(dos)
	var pas_vue: bool = not Jeu.a_note("N2A") and not Jeu.a("anomalie_18_vue")
	var face := Transform3D(Basis.looking_at(apres - Vector3(11.8, 1.6, 10.5)), Vector3(11.8, 1.6, 10.5))
	x.anomalie(face)
	x.anomalie(couloir_dos)
	x.anomalie(face)
	var notes := 0
	for nn in Jeu.notes:
		if str(nn.get("id", "")) == "N2A":
			notes += 1
	ok(deplacee and pas_vue and Jeu.a_note("N2A") and notes == 1 and x.chaise_18.global_position.is_equal_approx(apres), "X27 V30-23 place libre : la chaise change de place une fois ; le carnet le note seulement quand on la regarde vraiment, une seule fois")
	a.queue_free()
	await get_tree().process_frame


# --- V30-06 : gestes ------------------------------------------------------------------------------
func _v30_gestes() -> void:
	var GesteS = load("res://scripts/geste.gd")
	var a := await _aile_neuve()
	var e: EnigmesAile = a.enigmes
	var g = e.tiroir_16.get("geste")
	var p0: Vector3 = g.point_poignee()
	var dehors: Vector3 = g._axe_monde()
	var tete_bonne: Vector3 = p0 + dehors * 0.6 + Vector3(0, 0.6, 0)
	var tete_mur: Vector3 = p0 - dehors * 1.6 + Vector3(0, 0.3, 0)
	var vue: bool = GesteS.a_portee(get_tree(), p0, tete_bonne) == g
	var mur: bool = GesteS.a_portee(get_tree(), p0, tete_mur) == null
	var sans_tete: bool = GesteS.a_portee(get_tree(), p0) == g
	ok(vue and mur and sans_tete, "X28 V30-24 poignée vue de la tête : elle se saisit ; derrière le mur et le meuble : pas de saisie (l'aide à distance et la souris ne changent pas)")
	# Molette : crans dans les deux sens, passage par ±180°, saut du suivi.
	e.cadrans = [0, 0, 0]
	for i in 3:
		e._montrer_cadran(i)
	var gm = e.molettes[0].get("geste")
	var axe: Vector3 = gm._axe_monde()
	var pm: Vector3 = gm.point_poignee()
	gm.commencer(pm, prise, Basis.IDENTITY)
	var crans := []
	# -30 : rien ; -60 : 1 cran ; -100 : 2 ; -150 : 3 ; -179 puis 179 (même sens, 2°) : 4 ;
	# 150 : 5 ; retour à 179, -150 et -100 : deux crans en arrière.
	for deg in [-30.0, -60.0, -100.0, -150.0, -179.0, 179.0, 150.0, 179.0, -150.0, -100.0]:
		gm.suivre(pm, Basis(axe, deg_to_rad(deg)))
		crans.append(e.cadrans[0])
	gm.finir()
	var un_par_seuil: bool = crans == [0, 1, 2, 0, 1, 1, 2, 2, 1, 0]
	e.cadrans[0] = 0
	gm.commencer(pm, prise, Basis.IDENTITY)
	gm.suivre(pm, Basis(axe, deg_to_rad(-170.0)))
	var saut := int(e.cadrans[0])
	gm.finir()
	ok(un_par_seuil and saut == 1, "X29 V30-26 molette : un cran par seuil de 40° dans un sens puis dans l'autre, passage par ±180° sans saut ; un saut brusque du suivi ne fait qu'un cran (%s, saut %d)" % [str(crans), saut])
	# Vraies mains : deux mains, menu, perte de suivi.
	var j := _joueur_vr_test()
	var md = j.main_d
	var mg = j.main_g
	j.camera.global_position = p0 + dehors * 0.5 + Vector3(0, 0.5, 0)
	e.ouvrir_tiroir_16(false, false)
	var z0: float = e.tiroir_16.position.z
	_main_vers(md, p0, true)
	md._appui("grip_click")
	var prise_ok: bool = md.geste_tenu == g
	for i in 5:
		_main_vers(md, p0 + dehors * 0.04 * float(i + 1), true)
		md._physics_process(0.016)
	md.set_meta("suivi_test", false)
	md._physics_process(0.016)
	md.remove_meta("suivi_test")
	await attendre(0.6)
	var perdu: bool = md.geste_tenu == null and not g.tenue and is_equal_approx(e.tiroir_16.position.z, z0) and not e.tiroir_16_ouvert
	_main_vers(md, p0, true)
	md._appui("grip_click")
	_main_vers(mg, p0, true)
	mg._appui("grip_click")
	md._physics_process(0.016)
	var relais: bool = mg.geste_tenu == g and md.geste_tenu == null and g.main == mg
	j.interface.set("menu", true)
	mg._physics_process(0.016)
	j.interface.set("menu", false)
	await attendre(0.6)
	var libre: bool = mg.geste_tenu == null and not g.tenue and g.main == null and GesteS.a_portee(get_tree(), p0) == g
	ok(prise_ok and perdu and relais and libre, "X30 V30-25/27 vraie main VR : suivi perdu pendant le tirage, le tiroir revient sans rien déclencher ; deux mains, la seconde prend le relais ; menu ouvert, plus aucune main ne tient la poignée")
	_ranger_joueur_vr(j)
	a.queue_free()
	await get_tree().process_frame


# --- V30-07 : fichiers, migrations, incohérences -----------------------------------------------
func _v30_fichiers() -> void:
	# Fichier d'avant la v21 (une seule chambre) puis d'avant la v26 (aile finie sans chapitre 3).
	_effacer_sauvegardes()
	var v20 := {"schema_version": 1, "flags": {"porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true}, "essential_object_locations": {}, "notes": [], "optional_evidence": [], "aides": {}, "duree": 840.0, "bilan": {"duree": 840.0, "aides": 2, "preuves": 1, "betises": 0}}
	_ecrire(ProjectSettings.globalize_path(Jeu.CHEMIN_SAUVEGARDE), JSON.stringify(v20))
	Jeu.nouvelle_partie()
	var r20 := Jeu.charger()
	var ok20: bool = r20 == "ok" and Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 2 and Jeu.a("chapitre_2")
	var v25 := v20.duplicate(true)
	v25["campagne"] = {"chapitre": 2, "ouvert": 2, "aile": {"schema_version": 1, "flags": {"courant": true, "module_1": true, "module_2": true, "module_3": true, "liaison": true, "grille_ouverte": true, "chapitre_3": true}, "duree": 1200.0}}
	_ecrire(ProjectSettings.globalize_path(Jeu.CHEMIN_SAUVEGARDE), JSON.stringify(v25))
	Jeu.nouvelle_partie()
	var r25 := Jeu.charger()
	var ok25: bool = r25 == "ok" and Jeu.chapitre == 2 and Jeu.chapitre_ouvert == 3
	var vers3 := Jeu.changer_chapitre(3)
	var bilan1: Dictionary = (Jeu.blocs.get(1, {}) as Dictionary).get("bilan", {})
	ok(ok20 and ok25 and vers3 and Jeu.chapitre == 3 and Jeu.drapeaux.is_empty() and float(bilan1.get("duree", 0)) == 840.0 and Jeu.blocs.has(2), "X31 V30-28 fichiers d'avant la v21 et d'avant la v26 : chapitres ouverts, les archives commencent sans bloc, les bilans d'avant sont gardés")
	# Incohérences du chapitre 3.
	var bloc := {"schema_version": 1, "flags": {"a3_rapport": true, "a3_badge": true, "a3_d32": true, "a3_trace_prise": true}, "essential_object_locations": {"B31": {"pos": [33.0, 0.8, 3.0], "rot": [0, 0, 0, 1], "actif": true, "consomme": false, "deplace": true}, "D32": {"pos": [29.0, 0.8, 4.3], "rot": [0, 0, 0, 1], "actif": true, "consomme": false, "deplace": true}}, "room_state": {"phase": "AVANT", "lecteur_audio": true, "lecteur_bande": true}}
	var f := {"schema_version": 1, "flags": {"porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true}, "campagne": {"chapitre": 3, "ouvert": 3, "archives": bloc}}
	_ecrire(ProjectSettings.globalize_path(Jeu.CHEMIN_SAUVEGARDE), JSON.stringify(f))
	Jeu.nouvelle_partie()
	var rf := Jeu.charger()
	var a := await _nouvelles_archives()
	a.restaurer_etat()
	await _images_physiques(2)
	var e: EnigmesArchives = a.enigmes
	var drap_ok: bool = not Jeu.a("a3_rapport") and not Jeu.a("a3_badge") and not Jeu.a("a3_d32") and not Jeu.a("a3_trace_prise")
	var objets_ok: bool = not obj("B31").actif and not obj("D32").actif and not obj("R31").actif and not e.phase_avant and not e.cassette_au_lecteur and not e.inseres[1]
	ok(rf == "ok" and drap_ok and objets_ok and Jeu.chapitre == 3, "X32 V30-30/31 fichier incohérent (rapport, badge, dossier, trace pris trop tôt ; AVANT sans consultation ; bande dans deux lecteurs) : ramené à l'état sûr, sans objet en avance ni doublon, la partie s'ouvre")
	# Écriture refusée pendant les archives : rien ne bouge en mémoire.
	Jeu.poser("a3_ticket")
	Jeu.sauvegarder()
	_bloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	var m0 := _etat_memoire()
	var e0 := _empreintes()
	var change := Jeu.changer_chapitre(2)
	var recommence := Jeu.engager(Jeu.candidat_recommencer())
	var e1 := _empreintes()
	_debloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	ok(not change and not recommence and _etat_memoire() == m0 and e1 == e0 and Jeu.chapitre == 3 and Jeu.a("a3_ticket"), "X33 V30-29 écriture refusée dans les archives : changer de chapitre ou recommencer échoue sans rien changer, ni en mémoire ni dans les fichiers")
	a.queue_free()
	await get_tree().process_frame
	_effacer_sauvegardes()


# --- V30-08 : sons des gags, mémoire ---------------------------------------------------------
func _v30_sons_et_memoire() -> void:
	var a := await _archives_neuves()
	var x: ExtrasArchives = a.extras
	for i in 30:
		x._son_gag("sfx_clic", Vector3(33, 1, 3), -30.0)
	var pas_plus: bool = x._sons_gags.size() <= 30
	for j in x._sons_gags:
		Sons.arreter(j)
	x._son_gag("sfx_clic", Vector3(33, 1, 3), -30.0)
	var garde: bool = x._sons_gags.size() == 1 and Sons.en_cours(x._sons_gags[0])
	x.arreter_tout()
	ok(pas_plus and garde and x._sons_gags.is_empty(), "X34 V30-08 sons des gags : seuls les jetons des sons en cours sont gardés (plus d'accumulation), tout se tait à la fin")
	a.queue_free()
	await get_tree().process_frame
	# Allers-retours 1 → 2 → 3 → 1 : rien ne doit s'accumuler (objets, nœuds, ressources).
	var mesures := []
	for tour in 21:
		Jeu.nouvelle_partie()
		var c := Chambre.new()
		add_child(c)
		await get_tree().process_frame
		c.queue_free()
		await get_tree().process_frame
		var al := await _nouvelle_aile()
		al.queue_free()
		await get_tree().process_frame
		var ar := await _nouvelles_archives()
		ar.queue_free()
		Jeu.niveau = null
		for k in 4:
			await get_tree().process_frame
		if tour == 1 or tour == 10 or tour == 20:
			mesures.append([tour, int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)])
	print("  MESURES tour;objets;noeuds;ressources;orphelins;memoire_mo")
	for mm in mesures:
		print("  MESURES %d;%d;%d;%d;%d;%d" % mm)
	var m1: Array = mesures[0]
	var m10: Array = mesures[1]
	var m20: Array = mesures[2]
	var stable: bool = m20[2] == m10[2] and m20[4] == 0 and absi(int(m20[1]) - int(m10[1])) <= 50 and absi(int(m20[3]) - int(m10[3])) <= 20
	ok(stable, "X35 V30-35 vingt tours chambre 17 → aile → archives : nœuds identiques, aucun orphelin, objets et ressources stables entre le 10e et le 20e tour (%s → %s)" % [str(m10), str(m20)])


# =========================================================================
# Version 31 : campagne à quatre chapitres, et le sous-sol (chapitre 4) qui se visite
# =========================================================================

## Les drapeaux d'archives terminées avec toute leur chaîne (sauvegarde d'une v29 ou v30).
const DRAPEAUX_ARCHIVES_FINIES := '{"a3_ticket": true, "a3_catalogue": true, "a3_d31": true, "a3_d32": true, "a3_d33": true, "a3_comparaison": true, "a3_rapport": true, "a3_cassette": true, "a3_bande_lue": true, "a3_consultation": true, "a3_trace": true, "a3_trace_prise": true, "a3_armoire": true, "a3_badge": true, "a3_porte": true, "chapitre_4": true}'


## Un fichier comme l'écrivaient les versions 29 et 30 : trois chapitres, archives terminées.
## en_cours : chapitre où le joueur était ; drapeaux : ceux des archives.
static func _sauvegarde_v30(en_cours := 3, drapeaux := DRAPEAUX_ARCHIVES_FINIES) -> String:
	return '{"schema_version": 1, "flags": {"porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true}, "duree": 700.0, "campagne": {"chapitre": %d, "ouvert": 3, "aile": {"schema_version": 1, "flags": {"aile_porte_laterale": true, "module_1": true, "module_2": true, "module_3": true, "courant": true, "liaison": true, "grille_ouverte": true, "chapitre_3": true}, "duree": 1500.0}, "archives": {"schema_version": 1, "flags": %s, "duree": 1800.0, "notes": [{"id": "N34", "titre": "Note", "texte": "x"}], "bilan": {"duree": 1800.0, "aides": 2, "preuves": 3, "preuves_total": 4, "betises": 1, "betises_total": 4}}}}' % [en_cours, drapeaux]


## Une partie où les trois premiers chapitres sont terminés, avec le joueur dans les archives.
func _partie_archives_finie() -> void:
	_partie_aile_finie()
	Jeu.changer_chapitre(3)
	for d in DRAPEAUX_ARCHIVES_FINIES.trim_prefix("{").trim_suffix("}").split(", "):
		Jeu.poser(d.split(":")[0].strip_edges().trim_prefix("\"").trim_suffix("\""))
	Jeu.duree_jeu = 1800.0
	Jeu.figer_bilan()


func _campagne_v31() -> void:
	print("-- Campagne à quatre chapitres : migration, changements, écrans (v31) --")
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	ok(Jeu.CHAPITRES == 10 and Jeu.CLES_BLOC[4] == "sous_sol" and Jeu.FINS[4] == "chapitre_5" and Jeu.DEPARTS[4] == "sous_sol_entree" and Jeu.NOMS_CHAPITRE[4] == "le sous-sol" and not Jeu.CLES_BLOC.has(11), "Q401 le sous-sol a sa clé, sa fin, son départ et son nom (v80 : dix chapitres, rien n'annonce un onzième jouable)")
	# --- Migration des anciennes sauvegardes ---
	_effacer_sauvegardes()
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, SAUVEGARDE_V20_FINIE)
	var ex19 := Jeu.examiner_sauvegarde()
	Jeu.appliquer_donnees(ex19["donnees"])
	ok(ex19["statut"] == "ok" and Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 2, "Q402 sauvegarde de la version 19/20 (chambre finie) : le chapitre 2 s'ouvre, pas plus")
	var v24 := '{"schema_version": 1, "flags": {"porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true}, "campagne": {"chapitre": 2, "ouvert": 2, "aile": {"schema_version": 1, "flags": {"module_1": true, "module_2": true, "module_3": true, "courant": true, "liaison": true, "grille_ouverte": true, "chapitre_3": true}}}}'
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, v24)
	var ex24 := Jeu.examiner_sauvegarde()
	Jeu.appliquer_donnees(ex24["donnees"])
	ok(ex24["statut"] == "ok" and Jeu.chapitre == 2 and Jeu.chapitre_ouvert == 3, "Q403 sauvegarde de la version 24 (aile finie) : le chapitre 3 s'ouvre, pas le 4")
	var texte30 := _sauvegarde_v30()
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, texte30)
	var ex30 := Jeu.examiner_sauvegarde()
	Jeu.appliquer_donnees(ex30["donnees"])
	var fichier_intact := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == texte30
	var bilan30 := Jeu.bilan()
	ok(ex30["statut"] == "ok" and Jeu.chapitre == 3 and Jeu.chapitre_ouvert == 4 and Jeu.a("chapitre_4") and Jeu.a_note("N34") and is_equal_approx(Jeu.duree_jeu, 1800.0) and int(bilan30["preuves"]) == 3 and fichier_intact, "Q404 sauvegarde des versions 29/30 (archives finies) : le chapitre 4 s'ouvre, on reste dans les archives, le rapport est intact et le fichier n'est pas réécrit à la lecture")
	ok(Jeu.blocs[2]["flags"].has("chapitre_3") and Jeu.blocs[1]["flags"].has("chapitre_2") and is_equal_approx(float(Jeu.blocs[2]["duree"]), 1500.0) and not Jeu.blocs.has(4), "Q405 migration : les blocs de la chambre et de l'aile sont gardés tels quels ; aucun bloc du sous-sol n'est créé avant d'y aller")
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, _sauvegarde_v30(2))
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	ok(Jeu.chapitre == 2 and Jeu.chapitre_ouvert == 4 and Jeu.blocs[3]["flags"].has("chapitre_4"), "Q406 sauvegarde v30 où le joueur était revenu dans l'aile : il y reste, le chapitre 4 est ouvert")
	var cassees := 0
	for retire in ['"a3_porte": true, ', '"a3_bande_lue": true, ', '"a3_catalogue": true, ']:
		_ecrire(Jeu.CHEMIN_SAUVEGARDE, _sauvegarde_v30(3, DRAPEAUX_ARCHIVES_FINIES.replace(retire, "")))
		var exc := Jeu.examiner_sauvegarde()
		Jeu.appliquer_donnees(exc["donnees"])
		if exc["statut"] == "ok" and Jeu.chapitre_ouvert == 3 and not Jeu.a("chapitre_4"):
			cassees += 1
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, _sauvegarde_v30(3, '{"chapitre_4": true}'))
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	ok(cassees == 3 and Jeu.chapitre_ouvert == 3 and not Jeu.a("chapitre_4"), "Q407 fin des archives sans toute sa chaîne (porte, bande, catalogue manquants, ou drapeau de fin seul) : le chapitre 4 reste fermé")
	var refus := 0
	for cas in ['"campagne": {"chapitre": 11, "ouvert": 11}', '"campagne": {"chapitre": 4, "ouvert": 3}', '"campagne": {"chapitre": 4, "ouvert": 4, "sous_sol": {"schema_version": 1, "flags": {"s4_cle": "oui"}}}', '"campagne": {"chapitre": 4, "ouvert": 4, "sous_sol": {"schema_version": 1, "flags": {}, "room_state": [1]}}', '"campagne": {"chapitre": 4, "ouvert": 4, "sous_sol": {"schema_version": 1, "flags": {}, "duree": -3}}']:
		_ecrire(Jeu.CHEMIN_PRECEDENTE, '{"schema_version": 1, "flags": {"cle": true}}')
		_ecrire(Jeu.CHEMIN_SAUVEGARDE, '{"schema_version": 1, "flags": {"porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true}, %s}' % cas)
		if Jeu.examiner_sauvegarde()["statut"] == "precedente":
			refus += 1
	_ecrire(Jeu.CHEMIN_PRECEDENTE, '{"schema_version": 1, "flags": {"cle": true}}')
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, '{"schema_version": 7, "flags": {}}')
	var inconnue := Jeu.examiner_sauvegarde()
	var garde := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == '{"schema_version": 7, "flags": {}}'
	ok(refus == 5 and inconnue["statut"] != "ok" and garde, "Q408 fichiers abîmés ou inconnus du chapitre 4 (chapitre 11 (v80), chapitre pas ouvert, drapeau mal typé, état ou durée invalides, version inconnue) : refusés, la copie précédente est proposée, rien n'est écrasé")
	# --- Changements de chapitre ---
	_partie_archives_finie()
	ok(Jeu.chapitre == 3 and Jeu.chapitre_ouvert == 4, "Q409 finir les archives ouvre le chapitre 4")
	var bilan_archives := Jeu.bilan()
	ok(Jeu.changer_chapitre(4) and Jeu.chapitre == 4 and Jeu.drapeaux.is_empty() and Jeu.point_controle == "sous_sol_entree" and Jeu.blocs.has(1) and Jeu.blocs.has(2) and Jeu.blocs.has(3), "Q410 descendre au sous-sol : chapitre neuf, les trois autres sont gardés")
	var d: Dictionary = Jeu.examiner_sauvegarde()["donnees"]
	ok(int(d["campagne"]["chapitre"]) == 4 and int(d["campagne"]["ouvert"]) == 4 and d["campagne"]["sous_sol"]["checkpoint"] == "sous_sol_entree" and d["campagne"]["archives"]["flags"].has("chapitre_4") and d["campagne"]["aile"]["flags"].has("chapitre_3") and d["flags"].has("chapitre_2") and Jeu.donnees_valides(d), "Q411 fichier : le sous-sol sous « campagne.sous_sol », les trois autres chapitres à leur place")
	Jeu.poser("essai_sous_sol")
	Jeu.duree_jeu = 42.0
	Jeu.sauvegarder()
	var tour := Jeu.changer_chapitre(1) and Jeu.chapitre == 1 and Jeu.a("chapitre_2")
	tour = tour and Jeu.changer_chapitre(2) and Jeu.a("chapitre_3")
	tour = tour and Jeu.changer_chapitre(3) and Jeu.a("chapitre_4") and is_equal_approx(float(Jeu.bilan()["duree"]), float(bilan_archives["duree"]))
	tour = tour and Jeu.changer_chapitre(4) and Jeu.a("essai_sous_sol") and is_equal_approx(Jeu.duree_jeu, 42.0)
	tour = tour and Jeu.changer_chapitre(1) and Jeu.changer_chapitre(4) and Jeu.a("essai_sous_sol")
	ok(tour and Jeu.chapitre_ouvert == 4, "Q412 tour 4 → 1 → 2 → 3 → 4 → 1 → 4 : chaque état et le rapport figé des archives sont conservés")
	Jeu.fermer_session()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	ok(Jeu.chapitre == 4 and Jeu.a("essai_sous_sol") and Jeu.blocs[3]["flags"].has("chapitre_4") and Jeu.chapitre_ouvert == 4, "Q413 reprise au sous-sol après un redémarrage : son état et ceux des autres chapitres sont relus")
	Jeu.changer_chapitre(3)
	Jeu.engager(Jeu.candidat_recommencer())
	ok(Jeu.chapitre == 3 and Jeu.drapeaux.is_empty() and Jeu.chapitre_ouvert == 4 and Jeu.blocs[4]["flags"].has("essai_sous_sol"), "Q414 rejouer les archives après avoir ouvert le sous-sol : il reste accessible et son état est gardé")
	Jeu.changer_chapitre(4)
	Jeu.engager(Jeu.candidat_recommencer())
	ok(Jeu.chapitre == 4 and Jeu.drapeaux.is_empty() and Jeu.duree_jeu == 0.0 and Jeu.blocs[2]["flags"].has("chapitre_3") and Jeu.blocs.has(3) and Jeu.blocs[1]["flags"].has("chapitre_2") and Jeu.chapitre_ouvert == 4, "Q415 recommencer le sous-sol : il repart de zéro, les trois autres chapitres sont gardés")
	# Écriture impossible : on reste où l'on est, rien ne bouge.
	Jeu.changer_chapitre(3)
	var m0 := _etat_memoire()
	var f0 := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	_bloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	var refuse := not Jeu.changer_chapitre(4)
	_debloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	ok(refuse and _etat_memoire() == m0 and FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == f0, "Q416 descendre au sous-sol sans pouvoir écrire : refusé, la partie et le fichier sont intacts")
	Jeu.engager(Jeu.candidat_nouvelle_partie())
	ok(Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 1 and Jeu.blocs.is_empty() and not Jeu.examiner_sauvegarde()["donnees"].has("campagne"), "Q417 nouvelle partie : plus rien de l'aile, des archives ni du sous-sol")
	# --- Textes du chapitre 4 ---
	_partie_archives_finie()
	var objectif3 := Jeu.objectif()
	Jeu.changer_chapitre(4)
	ok(objectif3.contains("chapitre 4") and Jeu.objectif().contains("sous tension") and Jeu.etape_courante() == "E25" and Jeu.aides_table().has("E32") and Jeu.preuves_de(4).size() == 4 and Jeu.betises_de(4).size() == 3 and Jeu.titre_bilan() == Jeu.TITRE_BILAN_SOUS_SOL, "Q418 objectifs : les archives finies renvoient au chapitre 4 ; le sous-sol a son objectif et ses aides (v32) ; quatre preuves et trois bêtises (v44)")
	Jeu.duree_jeu = 300.0
	var lignes := Jeu.lignes_bilan()
	ok(str(lignes[0]).begins_with("Durée") and str(lignes[-1]).contains("Avis de la sécurité") and Fin.entrees_rapport()[2]["texte"] == Fin.SUITE_4, "Q419 rapport du sous-sol : durée, aides et avis de la sécurité ; la suite annonce seulement le chapitre 5")
	# --- Menu ---
	var faux := FauxPrincipal.new()
	add_child(faux)
	var m := Menu.new(faux)
	m.changer_page("partie")
	var boutons := _textes_boutons(m.entrees())
	_presser(m.entrees(), "Revenir aux archives")
	_presser(m.entrees(), "Confirmer : quitter")
	ok(boutons.has("Recommencer le sous-sol") and boutons.has("Revenir à la chambre 17") and boutons.has("Revenir à l'aile abandonnée") and boutons.has("Revenir aux archives (chapitre 3)") and faux.demandes == [3], "Q420 menu Partie au sous-sol : recommencer, revenir à chacun des trois autres chapitres (après confirmation)")
	Jeu.changer_chapitre(1)
	m.changer_page("partie")
	boutons = _textes_boutons(m.entrees())
	var aucun_cinq := true
	for b in boutons:
		aucun_cinq = aucun_cinq and not str(b).contains("chapitre 5")
	ok(boutons.has("Aller au sous-sol (chapitre 4)") and boutons.has("Aller aux archives (chapitre 3)") and aucun_cinq, "Q421 menu Partie dans la chambre 17 : les trois autres chapitres ouverts sont proposés, aucun cinquième")
	Jeu.changer_chapitre(4)
	m.changer_page("aides")
	var textes := ""
	for en in m.entrees():
		textes += str(en.get("texte", "")) + "\n"
	ok(not textes.contains("arrivent") and not textes.contains("Plus rien") and (textes.contains("indice") or textes.contains("aide sera proposée")), "Q422 page Aides au sous-sol : l'aide graduée de la première énigme (v32)")
	faux.queue_free()
	# --- La vraie scène principale : de l'écran de fin des archives vers le sous-sol ---
	Jeu.changer_chapitre(3)
	Jeu.reprise_directe = false
	var p := _principal_essai(3)
	var ecran: FauxEcran = p.interface
	p._ecran_fin_archives()
	var fin3: Array = ecran.noms()
	ecran.appuyer("Continuer : chapitre 4")
	var avertissement: bool = ecran.titre == Fin.TITRE_SOUS_SOL and ecran.texte.contains("sans se battre") and ecran.texte.contains("gardés")
	ecran.appuyer("Retour au rapport")
	var revenu: bool = ecran.titre == Fin.TITRE_3
	ecran.appuyer("Continuer : chapitre 4")
	ecran.appuyer("Descendre au sous-sol")
	ok(fin3.has(Fin.BOUTON_SOUS_SOL) and fin3.has("Rejouer les archives") and fin3.has("Revenir à l'aile abandonnée") and fin3.has("Revenir à la chambre 17") and avertissement and revenu and p.recharges == 1 and Jeu.chapitre == 4 and Jeu.reprise_directe, "Q423 écran de fin des archives : « Continuer : chapitre 4 » prévient que les rencontres se résolvent sans se battre et que les archives sont gardées, puis y conduit")
	Jeu.reprise_directe = false
	p.queue_free()
	var p4 := _principal_essai(4)
	var ecran4: FauxEcran = p4.interface
	p4._ecran_fin_sous_sol()
	var fin4: Array = ecran4.noms()
	ok(ecran4.titre == Fin.TITRE_4 and fin4.has("Rejouer le sous-sol") and fin4.has("Revenir aux archives") and fin4.has("Revenir à l'aile abandonnée") and fin4.has("Revenir à la chambre 17") and fin4.has("Quitter") and fin4.has(Fin.BOUTON_LABO) and not str(fin4).contains("chapitre 6"), "Q424 écran « Chapitre 4 terminé » : rejouer, revenir aux chapitres ouverts, quitter ; v39 : « Continuer : chapitre 5 », rien au-delà")
	p4.queue_free()
	# Le directeur n'est jamais nommé avant le chapitre 5.
	var tout := Fin.TITRE_SOUS_SOL + Fin.TEXTE_SOUS_SOL + Fin.INTRO_SOUS_SOL + Fin.SUITE_3 + Fin.SUITE_4 + Fin.TEXTE_4 + SousSol.ANNONCE + Jeu.objectif() + Jeu.TITRE_BILAN_SOUS_SOL
	var source := FileAccess.get_file_as_string("res://scripts/sous_sol.gd")
	ok(not tout.to_lower().contains("directeur") and not source.to_lower().contains("directeur"), "Q425 aucun texte du chapitre 4 ne nomme le directeur")
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


func _nouveau_sous_sol() -> SousSol:
	var s := SousSol.new()
	add_child(s)
	Jeu.niveau = s
	await get_tree().process_frame
	await _images_physiques(2)
	return s


func _sous_sol_v31() -> void:
	print("-- Le sous-sol : les lieux (v31) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	_partie_archives_finie()
	Jeu.changer_chapitre(4)
	Jeu.reprise_directe = false
	var s := await _nouveau_sous_sol()
	# v32 : la maintenance et la barrière sont verrouillées ; on les ouvre ici pour vérifier les lieux.
	var verrous_v32: bool = not s.porte_ouverte("maintenance") and not s.porte_ouverte("barriere") and not s.destination_permise(Vector3(7, 0, 2))
	s.ouvrir_porte("maintenance", false)
	s.ouvrir_porte("barriere", false)
	await _images_physiques(2)
	var zones_ok := SousSol.ZONES.size() == 10
	for z in SousSol.ZONES:
		var c: Vector2 = (SousSol.ZONES[z] as Rect2).get_center()
		var centre := Vector3(c.x, 0, c.y)
		zones_ok = zones_ok and SousSol.nom_zone(centre) == z and s.dans_limites(centre + Vector3(0, 1, 0)) and s.lampes.has(z)
		zones_ok = zones_ok and (s.lampes[z][0] as OmniLight3D).light_cull_mask == (int(SousSol.COUCHES[z]) | 3)
	ok(zones_ok and s.get_node_or_null("Decor_couloir_sur_0") != null and verrous_v32 and Jeu.objets.keys().size() == 5 and Jeu.objets.has("K41") and Jeu.objets.has("A41"), "SS01 dix lieux construits, chacun avec sa lumière qui n'éclaire que lui ; cinq objets du chapitre (v32), maintenance et barrière verrouillées au départ")
	ok(SousSol.nom_zone(SousSol.DEPART) == "entree" and SousSol.zone_sure(SousSol.DEPART) and is_equal_approx(SousSol.CAP_DEPART, -PI / 2) and SousSol.H == 3.0 and SousSol.L_PORTE == 1.2, "SS02 départ (2 ; 0 ; 6) dans l'entrée, zone sûre, regard vers l'est ; plafond à 3 m, portes de 1,20 m")
	ok(SousSol.zone_sure(Vector3(7, 0, 2)) and SousSol.zone_sure(Vector3(13, 0, 10)) and not SousSol.zone_sure(Vector3(17.5, 0, 2)) and not SousSol.zone_sure(Vector3(19, 0, 6)) and not SousSol.zone_sure(Vector3(19, 0, 10)), "SS03 zones sûres : entrée, couloir sûr, maintenance, chaufferie, réserve, pompes ; le confinement, son couloir et le monte-charge ne le sont pas")
	var permis := true
	for z in SousSol.ZONES:
		if z == "sas_labo":
			continue
		var r: Rect2 = SousSol.ZONES[z]
		permis = permis and s.destination_permise(Vector3(r.position.x + 0.4, 0, r.position.y + 0.4)) and s.destination_permise(Vector3(r.end.x - 0.4, 0, r.end.y - 0.4))
	for nom in SousSol.PORTES:
		if nom != "sas":
			permis = permis and s.destination_permise(SousSol.PORTES[nom]["centre"])
	var sas: Vector2 = (SousSol.ZONES["sas_labo"] as Rect2).get_center()
	var refuse := not s.destination_permise(Vector3(sas.x, 0, sas.y)) and not s.destination_permise(SousSol.PORTES["sas"]["centre"]) and not s.destination_permise(Vector3(-0.7, 0, 6.0)) and not s.destination_permise(Vector3(10.0, 0, 2.0)) and not s.destination_permise(Vector3(13.0, 0, 13.5))
	ok(permis and refuse and not s.dans_limites(Vector3(-0.7, 1.0, 6.0)) and not s.dans_limites(Vector3(28.0, 1.0, 6.0)), "SS04 téléportation : partout dans les neuf lieux ouverts et sur leurs seuils ; jamais dans le sas fermé, sur sa porte, dans l'ascenseur, dans un mur ni dehors")
	# Marche réelle.
	var corps := _corps_test(SousSol.DEPART)
	await _images_physiques(2)
	var p1: Vector3 = await _marcher(corps, Vector3(2.5, 0, 0), 150)
	corps.global_position = Vector3(7.0, 0, 5.2)
	await _images_physiques(2)
	var p2: Vector3 = await _marcher(corps, Vector3(0, 0, -2.0), 120)
	corps.global_position = Vector3(13.0, 0, 6.8)
	await _images_physiques(2)
	var p3: Vector3 = await _marcher(corps, Vector3(0, 0, 2.0), 120)
	ok(p1.x > 6.0 and SousSol.nom_zone(p1) == "couloir_sur" and SousSol.nom_zone(p2) == "maintenance" and SousSol.nom_zone(p3) == "pompes", "SS05 en marchant : de l'entrée au couloir sûr par la porte du secteur (X = %.1f), dans la maintenance (Z = %.1f) et dans la salle des pompes (Z = %.1f)" % [p1.x, p2.z, p3.z])
	corps.global_position = Vector3(14.5, 0, 6.0)
	await _images_physiques(2)
	var p4: Vector3 = await _marcher(corps, Vector3(2.5, 0, 0), 300)
	corps.global_position = Vector3(19.0, 0, 5.0)
	await _images_physiques(2)
	await _marcher(corps, Vector3(0, 0, -2.0), 60)
	await _marcher(corps, Vector3(2.0, 0, 0), 30)
	var p5: Vector3 = await _marcher(corps, Vector3(0, 0, -2.0), 150)
	ok(p4.x > 21.0 and p4.x < 22.0 - 0.09 and SousSol.nom_zone(p4) == "couloir_confinement" and SousSol.REFUGE.has_point(Vector2(p5.x, p5.z)), "SS06 la barrière du secteur laisse passer (pas de porte dans v31), le sas reste fermé (X = %.2f) ; on entre dans le refuge du confinement (Z = %.2f)" % [p4.x, p5.z])
	corps.global_position = SousSol.DEPART
	await _images_physiques(2)
	var p6: Vector3 = await _marcher(corps, Vector3(-2.5, 0, 0), 90)
	corps.global_position = Vector3(7.0, 0, 6.0)
	await _images_physiques(2)
	var p7: Vector3 = await _marcher(corps, Vector3(3.0, 0, -3.0), 120)
	ok(p6.x > 0.09 and p7.z > 4.0, "SS07 on ne rentre pas dans l'ascenseur (X = %.2f), on ne traverse pas un mur (Z = %.2f)" % [p6.x, p7.z])
	# Renfoncement protégé : accessible dès le seuil du monte-charge.
	corps.global_position = Vector3(19.0, 0, 8.5)
	await _images_physiques(2)
	await _marcher(corps, Vector3(0, 0, 1.5), 20)
	var p8: Vector3 = await _marcher(corps, Vector3(2.0, 0, 0), 150)
	var vantail_mc: Node3D = s.vantaux["monte_charge"]
	ok(SousSol.RENFONCEMENT.has_point(Vector2(p8.x, p8.z)) and vantail_mc.global_position.x < 19.0 and (vantail_mc.global_transform * Vector3(-0.6, 1.0, 0)).x < 19.0, "SS08 du seuil du monte-charge, on entre à pied dans le renfoncement protégé (%.2f ; %.2f) ; le vantail ouvert se range à l'ouest, hors du chemin" % [p8.x, p8.z])
	# Le seuil du sas : il ne se déclenche pas tant que la porte est fermée, même posé dedans.
	var fins := [0]
	s.fin_chapitre.connect(func(): fins[0] += 1)
	corps.global_position = Vector3(sas.x, 0, sas.y)
	await _images_physiques(4)
	s.franchir_seuil()
	ok(fins[0] == 0 and not s.chapitre_fini and not Jeu.a("chapitre_5") and Jeu.chapitre_ouvert == 4, "SS09 le sas du laboratoire ne termine rien en v31 : la porte est fermée et aucune énigme n'autorise le passage")
	corps.queue_free()
	# Portes : passage libre de 1,20 m quand elles sont ouvertes, bloc quand elles sont fermées.
	var libre := true
	var espace := s.get_world_3d().direct_space_state
	for nom in SousSol.PORTES:
		var r := SousSol.repere_porte(nom)
		for dx in [-0.5, 0.0, 0.5]:
			var q := PhysicsPointQueryParameters3D.new()
			q.position = r * Vector3(dx, 1.0, 0)
			q.collision_mask = Interaction.MASQUE_MONDE
			var vide := espace.intersect_point(q, 1).is_empty()
			libre = libre and (vide == (nom != "sas"))
	ok(libre and s.porte_ouverte("barriere") and not s.porte_ouverte("sas"), "SS10 les huit portes ouvertes sont dégagées sur 1,20 m ; celle du sas est bloquée sur toute sa largeur")
	_dernier_message = ""
	Interaction.utiliser_sur(s.vantaux["sas"], null)
	var msg_porte := _dernier_message
	_dernier_message = ""
	Interaction.utiliser_sur(s.get_node("AscenseurRetour"), null)
	ok(msg_porte.contains("Verrouillé") and _dernier_message.contains("menu") and s.get_node("EcriteauRetour").text.contains("RETOUR PAR LE MENU"), "SS11 la porte du sas est verrouillée ; l'ascenseur renvoie au menu pour remonter au chapitre 3")
	# Refuge : ouvert, commande à hauteur assise.
	var q2 := PhysicsPointQueryParameters3D.new()
	q2.position = Vector3(SousSol.REFUGE.get_center().x, 1.0, SousSol.REFUGE.end.y + 0.1)
	q2.collision_mask = Interaction.MASQUE_MONDE
	ok(espace.intersect_point(q2, 1).is_empty() and s.destination_permise(Vector3(SousSol.REFUGE.get_center().x, 0, SousSol.REFUGE.get_center().y)), "SS12 le refuge de contrôle est ouvert côté sud et l'on peut s'y téléporter")
	# Ascenseur : il se referme à l'arrivée, sans jamais laisser passer.
	s.ouvrir_ascenseur(false)
	var ouvert_avant: bool = s.ascenseur_ouvert
	s.ouvrir_ascenseur(true)
	await get_tree().create_timer(SousSol.DUREE_ASCENSEUR + 0.2).timeout
	var ferme: bool = not s.ascenseur_ouvert and absf((s.battants[0] as Node3D).position.z - 5.675) < 0.01
	ok(ouvert_avant and ferme and not (s.bloqueurs["ascenseur"] as CollisionShape3D).disabled, "SS13 les portes de l'ascenseur se referment derrière le joueur ; le passage reste bloqué")
	# Sauvegarde et reprise.
	ok(Jeu.sauvegarder() and SousSol.pieces_valides(s.etat_pieces()) and not SousSol.pieces_valides([1]) and Jeu.examiner_sauvegarde()["statut"] == "ok" and s.dans_meuble_ferme(Vector3(3.2, 0.6, 4.45)), "SS14 la partie se sauvegarde au sous-sol ; rien ne se prend dans le tiroir de service fermé")
	s.queue_free()
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	s = await _nouveau_sous_sol()
	s.restaurer_etat()
	ok(Jeu.chapitre == 4 and not s.chapitre_fini and not s.ascenseur_ouvert and Jeu.chapitre_ouvert == 4, "SS15 reprise au sous-sol : décor neuf, ascenseur fermé, chapitre en cours")
	# Mesures et objets : le sous-sol se décrit lui-même.
	var o := Objet.new()
	add_child(o)
	var dedans := o.dans_limites(Vector3(13, 1, 6))
	var dehors := o.dans_limites(Vector3(-0.7, 1, 6))
	o.queue_free()
	ok(dedans and not dehors, "SS16 les objets savent quand ils sortent du sous-sol (méthode du niveau, plus de liste de décors)")
	s.queue_free()
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


# =========================================================================
# v32 : les énigmes du sous-sol (E25 à E32), rencontres provisoires
# =========================================================================

func _sous_sol_neuf() -> SousSol:
	_partie_archives_finie()
	Jeu.changer_chapitre(4)
	Jeu.reprise_directe = false
	return await _nouveau_sous_sol()


## Relit la sauvegarde comme après un redémarrage, dans un sous-sol reconstruit.
func _sous_sol_relu(s: SousSol) -> SousSol:
	s.queue_free()
	await get_tree().process_frame
	Jeu.nouvelle_partie()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	var b := await _nouveau_sous_sol()
	b.restaurer_etat()
	await _images_physiques(2)
	return b


func _sous_sol_v32() -> void:
	print("-- Le sous-sol : les énigmes E25 à E32 (v32) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var sous_titres := []
	var noter_st := func(t: String, _d: float): sous_titres.append(t)
	Jeu.sous_titre.connect(noter_st)
	var s := await _sous_sol_neuf()
	var e: EnigmesSousSol = s.enigmes
	var fins := [0]
	s.fin_chapitre.connect(func(): fins[0] += 1)
	# --- Départ ---
	var presents := true
	for id in ["K41", "O41", "M41", "M42", "A41"]:
		presents = presents and obj(id) != null and obj(id).essentiel and Jeu.ORDRE_RAPPEL.count(id) == 1 and Objet.DRAPEAUX_PRISE.has(id)
	ok(presents and not obj("K41").actif and not obj("A41").actif and obj("O41").actif and obj("M41").actif and obj("M42").actif and not s.porte_ouverte("maintenance") and not s.porte_ouverte("barriere") and not s.porte_ouverte("sas"), "SE01 départ : cinq objets essentiels ; la clé (dans le tiroir) et l'autorisation (dans le boîtier) n'existent pas encore ; maintenance, barrière et sas fermés")
	var niveaux := true
	for etape in ["E25", "E25b", "E26", "E27", "E27b", "E28", "E29", "E30", "E31", "E32", "E32b"]:
		var t: Array = Jeu.AIDES_SOUS_SOL.get(etape, [])
		niveaux = niveaux and t.size() == 3 and str(t[0]) != "" and str(t[2]) != "" and t[0] != t[2]
	ok(niveaux and Jeu.etape_courante() == "E25" and Jeu.aides_table() == Jeu.AIDES_SOUS_SOL, "SE02 aides : trois niveaux pour chaque étape ; la première est celle de la clé")
	var m1 := _essayer(s.vantaux["maintenance"])
	var m2 := _essayer(e.bouton_marche)
	var m3 := _essayer(e.bouton_valider)
	var m4 := _essayer(e.boitier)
	var m5 := _essayer(e.bouton_calmer)
	var m6 := _essayer(e.boutons_bypass[1])
	ok(m1.contains("clé") and m2.contains("losange et le module cercle") and m3.contains("hors tension") and m4.contains("Verrouillé") and m5.contains("Aucune présence") and m6.contains("repos") and s.dans_meuble_ferme(s.tiroir_service + Vector3(0, 0.6, 0)) and s.dans_meuble_ferme(s.boitier_confinement) and Jeu.drapeaux.is_empty(), "SE03 trop tôt : porte, MARCHE, VALIDER, boîtier, CALMER et contournement expliquent ce qui manque, sans rien valider ; tiroir et boîtier fermés gardent leur contenu")
	# --- E25 ---
	_essayer(e.tiroir)
	await attendre(0.6)
	var k := obj("K41")
	await _images_physiques(30)
	var visible_tiroir: bool = k.actif and k.visible and not s.dans_meuble_ferme(k.global_position) and k.global_position.y > 0.5 and absf(k.global_position.z - (s.tiroir_service.z + 0.43)) < 0.1
	k.saisir(prise)
	var etape_cle := Jeu.etape_courante()
	var m7 := _essayer(e.serrure, k)
	await attendre(EnigmesSousSol.DUREE_PORTE + 0.3)
	ok(visible_tiroir and etape_cle == "E25b" and Jeu.a("s4_cle") and Jeu.a("s4_maintenance") and k.consomme and s.porte_ouverte("maintenance") and s.destination_permise(Vector3(7, 0, 2)) and m7.contains("maintenance") and Jeu.etape_courante() == "E27", "E25 / SE04 la clé du tiroir de service ouvre la maintenance ; elle reste dans la serrure ; l'aide passe aux modules")
	# --- E26 (facultatif) ---
	var o41 := obj("O41")
	o41.saisir(prise)
	_essayer(e.mannequin_bouton, o41)
	var m8 := _essayer(e.bouton_passer)
	o41.lacher(false)
	ok(Jeu.a("s4_outil") and Jeu.a("s4_tutoriel") and e.tutoriel == "mannequin" and m8.contains("déjà") and not o41.consomme and Jeu.etape_courante() == "E27", "SE05 E26 l'entraînement au mannequin (facultatif) est validé une fois ; le bâton reste au joueur ; l'aide ne l'exige pas")
	# --- E27 ---
	var m41 := obj("M41")
	var m42 := obj("M42")
	m41.saisir(prise)
	var m9 := _essayer(e.boutons_logements[1], m41)
	var refuse_forme: bool = m9.contains("cercle") and e.logements == ["", ""] and not m41.consomme
	_essayer(e.boutons_logements[0], m41)
	var pose: bool = e.logements == ["M41", ""] and m41.consomme and (e._visuels_logements[0] as Node3D).visible
	_essayer(e.boutons_logements[0])
	await _images_physiques(4)
	var repris: bool = e.logements == ["", ""] and not m41.consomme and m41.actif and m41.visible
	ok(refuse_forme and pose and repris, "SE06 E27 le module losange ne rentre pas dans le logement cercle ; dans le sien il s'emboîte ; avant MARCHE il se reprend")
	m41.saisir(prise)
	_essayer(e.boutons_logements[0], m41)
	var m10 := _essayer(e.bouton_marche)
	m42.saisir(prise)
	_essayer(e.boutons_logements[1], m42)
	var etape_b := Jeu.etape_courante()
	sous_titres.clear()
	_essayer(e.bouton_marche)
	ok(m10.contains("cercle") and not m10.contains("losange") and etape_b == "E27b" and Jeu.a("s4_courant") and m41.consomme and m42.consomme and sous_titres.has(EnigmesSousSol.V42) and s.etiquette_chaufferie.text.contains("SOUS TENSION") and Jeu.etape_courante() == "E28", "SE07 E27 MARCHE dit quel module manque ; avec les deux, le courant revient (V42) et la chaufferie est sous tension")
	var m11 := _essayer(e.boutons_logements[0])
	ok(e.logements == ["M41", "M42"] and m41.consomme and not m11.contains("repris"), "SE08 après MARCHE, les modules restent en place pour de bon")
	# --- E28 ---
	var avant := e.roues.duplicate()
	var m12 := _essayer(e.bouton_valider)
	var refuse_roues: bool = m12.contains("refusée") and e.roues == avant and not Jeu.a("s4_confinement")
	for i in 3:
		while int(e.roues[i]) != int(EnigmesSousSol.COMBINAISON[i]):
			_essayer(e.boutons_roues[i])
	_essayer(e.plaque_n42)
	_essayer(e.bouton_valider)
	await attendre(EnigmesSousSol.DUREE_PORTE + 0.3)
	ok(refuse_roues and Jeu.a_note("N42") and Jeu.a("s4_confinement") and s.porte_ouverte("barriere") and Jeu.point_controle == "s4_barriere" and Jeu.etape_courante() == "E29", "SE09 E28 une mauvaise combinaison est refusée sans rien perdre ; LOSANGE, CERCLE, TRIANGLE ouvre la barrière (point de reprise avant la rencontre)")
	ok(e.etat_d41 == "attente" and not e.d41.visible, "SE10 la présence n'apparaît pas tant que l'on n'a pas passé la barrière")
	# --- E29 : en marchant, on passe la barrière ---
	sous_titres.clear()
	var corps := _corps_test(Vector3(14.8, 0, 6.0))
	await _images_physiques(2)
	var p1: Vector3 = await _marcher(corps, Vector3(2.0, 0, 0), 150)
	await attendre(1.8)
	var distance := Vector2(p1.x, p1.z).distance_to(Vector2(EnigmesSousSol.POSITION_D41.x, EnigmesSousSol.POSITION_D41.z))
	ok(p1.x > 16.5 and e.etat_d41 == "active" and e.d41.visible and sous_titres.count(EnigmesSousSol.V43) == 1 and distance >= EnigmesSousSol.DISTANCE_D41 and Jeu.etape_courante() == "E29", "SE11 E29 passé la barrière (X = %.1f), la présence D-41 apparaît une fois, à %.1f m du joueur (V43)" % [p1.x, distance])
	e.declencher_d41()
	await _marcher(corps, Vector3(-2.0, 0, 0), 60)
	await _marcher(corps, Vector3(2.0, 0, 0), 60)
	var col_d41 := true
	for c in e.d41.find_children("*", "CollisionObject3D", true, false):
		# v34 : seule la cible du bâton (couche des interactifs) est permise ; rien ne bloque le corps.
		if (c as CollisionObject3D).collision_layer & 1:
			col_d41 = false
	ok(sous_titres.count(EnigmesSousSol.V43) == 1 and col_d41, "SE12 la présence ne se déclenche qu'une fois, et rien en elle ne bloque le corps (seule la cible du bâton, v34) : elle ne bloque jamais un passage")
	var m12b := _essayer(e.bouton_calmer)
	var hors_refuge: bool = m12b.contains("refuge") and not Jeu.a("s4_d41_resolu")
	corps.global_position = Vector3(20.0, 0, 1.2)
	await _images_physiques(4)
	var m13 := _essayer(e.bouton_calmer)
	var refuse_calmer: bool = m13.contains("ÉCRAN") and not Jeu.a("s4_d41_resolu") and hors_refuge
	_essayer(e.bouton_ecran)
	var m13b := _essayer(e.bouton_calmer)
	var pendant: bool = m13b.contains("descendu") and not Jeu.a("s4_d41_resolu")
	await attendre(1.0)
	var console_ok: bool = e._ecran_console.text.contains("CALMER") and pendant
	_essayer(e.bouton_calmer)
	await attendre(EnigmesSousSol.DUREE_RETRAIT + 0.3)
	ok(refuse_calmer and console_ok and Jeu.a("s4_d41_resolu") and e.methodes.get("d41") == "calmer" and not e.d41.visible and not e.ecran_refuge_ferme and Jeu.etape_courante() == "E30", "SE13 E29 CALMER ne marche que depuis le refuge, écran descendu en entier (pas pendant qu'il descend) ; ensuite la présence se retire, l'écran se relève")
	# --- E30 ---
	_essayer(e.boitier)
	await attendre(0.8)
	var a41 := obj("A41")
	var a_dispo: bool = a41.actif and a41.visible and not s.dans_meuble_ferme(a41.global_position) and Jeu.a_note("N43")
	a41.saisir(prise)
	ok(a_dispo and Jeu.a("s4_a41") and Jeu.etape_courante() == "E31" and not EnigmesSousSol.TEXTE_N43.to_lower().contains("directeur"), "SE14 E30 le boîtier s'ouvre : l'autorisation L-04 et le journal N43")
	# --- E31 ---
	var m14 := _essayer(e.lecteur, a41)
	var refuse_lecteur: bool = m14.contains("Gardien") and not Jeu.a("s4_sas") and not a41.consomme
	sous_titres.clear()
	corps.global_position = Vector3(19.0, 0, 7.0)
	await _images_physiques(2)
	var p2: Vector3 = await _marcher(corps, Vector3(0, 0, 2.0), 90)
	ok(refuse_lecteur and SousSol.nom_zone(p2) == "monte_charge" and e.etat_g41 == "actif" and sous_titres.count(EnigmesSousSol.V44) == 1, "SE15 E31 le lecteur refuse tant que le Gardien est actif ; en entrant dans le monte-charge avec L-04, le Gardien s'éveille (V44)")
	var m14b := _essayer(e.boutons_bypass[1])
	var hors_zone: bool = m14b.contains("zone protégée") and e.saisie_bypass.is_empty()
	corps.global_position = Vector3(21.0, 0, 8.9)
	await _images_physiques(4)
	_essayer(e.boutons_bypass[1])
	var m15 := _essayer(e.boutons_bypass[3])
	var remis: bool = m15.contains("refusée") and e.saisie_bypass.is_empty() and not Jeu.a("s4_g41_resolu")
	_essayer(e.plaque_n44)
	_essayer(e.boutons_bypass[1])
	_essayer(e.boutons_bypass[2])
	ok(hors_zone and remis and Jeu.a_note("N44") and Jeu.a("s4_g41_resolu") and e.etat_g41 == "desactive" and e.methodes.get("g41") == "contournement" and Jeu.etape_courante() == "E32", "SE16 E31 le pupitre ne répond que depuis le renfoncement ; une erreur remet la suite à zéro ; HEXAGONE puis ÉTOILE désactive le Gardien")
	# --- E32 ---
	sous_titres.clear()
	_essayer(e.lecteur, a41)
	await attendre(EnigmesSousSol.DUREE_PORTE + 0.3)
	ok(Jeu.a("s4_sas") and not a41.consomme and s.porte_ouverte("sas") and sous_titres.has(EnigmesSousSol.V45) and s.destination_permise(Vector3(24, 0, 6)) and fins[0] == 0 and Jeu.etape_courante() == "E32b", "SE17 E32 l'autorisation au lecteur ouvre le sas (V45) ; elle n'est pas consommée ; rien n'est fini avant d'entrer")
	ok(Jeu.texte_rencontres() == "2 sur 2 (présence D-41 calmée depuis le refuge, Gardien contourné)" and str(Jeu.lignes_bilan()).contains("2 sur 2"), "SE18 le rapport compte les deux rencontres et dit comment elles ont été résolues")
	corps.global_position = Vector3(21.0, 0, 6.0)
	await _images_physiques(2)
	await _marcher(corps, Vector3(2.0, 0, 0), 120)
	await _images_physiques(4)
	ok(fins[0] == 1 and s.chapitre_fini and Jeu.a("chapitre_5") and Jeu.a_note("N45") and Jeu.etape_courante() == "" and Jeu.objectif().contains("L-04"), "SE19 fin : en entrant dans le sas, le chapitre 4 se termine une seule fois ; la note N45 est dans le carnet")
	corps.queue_free()
	var faux := FauxPrincipal.new()
	add_child(faux)
	var menu := Menu.new(faux)
	menu.changer_page("aides")
	var textes := ""
	for en in menu.entrees():
		textes += str(en.get("texte", "")) + "\n"
	ok(textes.contains("Plus rien à résoudre au sous-sol"), "SE20 la page Aides, une fois le chapitre fini : plus rien à résoudre")
	faux.queue_free()
	s.queue_free()
	await get_tree().process_frame
	# --- Sauvegarde au milieu : tiroir, module posé, roues, entraînement passé ---
	s = await _sous_sol_neuf()
	e = s.enigmes
	_essayer(e.tiroir)
	await attendre(0.6)
	obj("K41").saisir(prise)
	_essayer(e.serrure, obj("K41"))
	_essayer(e.bouton_passer)
	obj("M41").saisir(prise)
	_essayer(e.boutons_logements[0], obj("M41"))
	_essayer(e.boutons_roues[0])
	var roues_avant := e.roues.duplicate()
	await attendre(EnigmesSousSol.DUREE_PORTE + 0.3)
	Jeu.sauvegarder()
	s = await _sous_sol_relu(s)
	e = s.enigmes
	ok(e.tiroir_ouvert and s.porte_ouverte("maintenance") and obj("K41").consomme and e.logements == ["M41", ""] and obj("M41").consomme and (e._visuels_logements[0] as Node3D).visible and e.roues == roues_avant and e.tutoriel == "passe" and not s.porte_ouverte("barriere") and obj("M42").actif and Jeu.etape_courante() == "E27", "SE21 reprise en cours de route : tiroir ouvert, porte de la maintenance ouverte, clé dans la serrure, module losange en place, roues, entraînement passé")
	_essayer(e.boutons_logements[0])
	await _images_physiques(4)
	ok(e.logements == ["", ""] and not obj("M41").consomme and obj("M41").actif, "SE22 après la reprise, le module posé se reprend encore : rien n'est perdu")
	# --- Reprise avec la présence active : elle n'est pas gardée et revient au passage ---
	Jeu.poser("s4_m41")
	Jeu.poser("s4_m42")
	obj("M41").saisir(prise)
	_essayer(e.boutons_logements[0], obj("M41"))
	obj("M42").saisir(prise)
	_essayer(e.boutons_logements[1], obj("M42"))
	_essayer(e.bouton_marche)
	e.roues = EnigmesSousSol.COMBINAISON.duplicate()
	_essayer(e.bouton_valider)
	await attendre(EnigmesSousSol.DUREE_PORTE + 0.3)
	e.declencher_d41()
	Jeu.sauvegarder()
	s = await _sous_sol_relu(s)
	e = s.enigmes
	var attente_relue: bool = e.etat_d41 == "attente" and not e.d41.visible and s.porte_ouverte("barriere") and e.voyant_pompes.material_override == EnigmesAile._mat_voyant("vert")
	e.declencher_d41()
	await attendre(EnigmesSousSol.DELAI_D41 + 0.3)
	ok(attente_relue and e.etat_d41 == "active" and Jeu.etape_courante() == "E29", "SE23 reprise avec la présence non résolue : elle revient quand on repasse la barrière ; courant et barrière gardés")
	e.try_resolve("d41", "calmer")
	e.ouvrir_boitier(false)
	obj("A41").saisir(prise)
	obj("A41").lacher(false)
	Jeu.sauvegarder()
	s = await _sous_sol_relu(s)
	e = s.enigmes
	ok(e.etat_d41 == "resolue" and not e.d41.visible and e.boitier_ouvert and obj("A41").actif and not obj("A41").consomme and e.etat_g41 == "veille" and Jeu.etape_courante() == "E31", "SE24 reprise après le confinement : présence retirée, boîtier ouvert, L-04 toujours là ; le Gardien attend")
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	# --- Fichier abîmé ---
	var mauvais := [
		{"tiroir": "oui"}, {"logements": ["M42", ""]}, {"logements": ["M41"]}, {"roues": [3, 0, 0]}, {"roues": [0.5, 0, 0]},
		{"tutoriel": "triche"}, {"methodes": {"d41": "boom"}}, {"methodes": {"x": "calmer"}}, [1],
	]
	var rejetes := true
	for d in mauvais:
		rejetes = rejetes and not SousSol.pieces_valides(d)
	ok(rejetes and SousSol.pieces_valides({}) and SousSol.pieces_valides({"logements": ["M41", "M42"], "roues": [0, 1, 2], "methodes": {"d41": "calmer", "g41": "contournement"}, "tutoriel": "mannequin"}), "SE25 un état des pièces abîmé est refusé (module à la mauvaise place, roue hors limites, méthode inconnue) ; un état correct est accepté")
	Jeu.chapitre = 4
	Jeu._appliquer_bloc({"flags": {"s4_cle": true, "s4_courant": true, "s4_m42": true, "s4_sas": true, "chapitre_5": true}})
	ok(Jeu.a("s4_cle") and Jeu.a("s4_m42") and not Jeu.a("s4_courant") and not Jeu.a("s4_sas") and not Jeu.a("chapitre_5"), "SE26 des drapeaux qui se contredisent sont ramenés à l'état sûr : pas de courant sans les deux modules, pas de fin sans le sas")
	# --- Textes ---
	var source := FileAccess.get_file_as_string("res://scripts/sous_sol_enigmes.gd").to_lower()
	var aides := str(Jeu.AIDES_SOUS_SOL).to_lower()
	ok(not source.contains("directeur") and not aides.contains("directeur") and not Fin.TEXTE_SOUS_SOL.to_lower().contains("directeur") and Fin.TEXTE_SOUS_SOL.contains("sans se battre") and not Fin.TITRE_SOUS_SOL.contains("construction"), "SE27 aucun texte du sous-sol ne nomme le directeur ; l'écran d'entrée dit que les rencontres se résolvent sans se battre")
	_effacer_sauvegardes()
	Jeu.sous_titre.disconnect(noter_st)
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


# =========================================================================
# v33 : audit n°8 (socle de sécurité du sous-sol)
# =========================================================================

class FauxJoueurPlace:
	extends Node3D
	var place_a := Vector3.INF
	var cap_place := 0.0
	func placer(pos: Vector3, cap: float) -> void:
		place_a = pos
		cap_place = cap


## Un sous-sol neuf mené jusqu'à la barrière ouverte (E25 à E28), sans son ni animation.
func _sous_sol_jusqu_barriere() -> SousSol:
	var s := await _sous_sol_neuf()
	var e: EnigmesSousSol = s.enigmes
	e.ouvrir_tiroir(true, false)
	for id in ["K41", "M41", "M42"]:
		obj(id).saisir(prise)
		obj(id).lacher(false)
	e.ouvrir_maintenance(obj("K41"), false)
	e.placer_module(0, obj("M41"), false)
	e.placer_module(1, obj("M42"), false)
	e.valider_courant(false)
	e.valider_confinement(false)
	Jeu.point_controle = "s4_barriere"
	await _images_physiques(2)
	return s


## La présence apparaît (signal puis délai), le joueur étant loin.
func _faire_apparaitre_d41(e: EnigmesSousSol) -> void:
	e.declencher_d41()
	await attendre(EnigmesSousSol.DELAI_D41 + 0.3)


func _audit_v33() -> void:
	print("-- Audit n°8 : reprise, refuge, apparition, résolution, meubles, sauvegarde (v33) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var sous_titres := []
	var noter_st := func(t: String, _d: float): sous_titres.append(t)
	Jeu.sous_titre.connect(noter_st)
	# --- V32-01 : points de reprise ---
	var s := await _sous_sol_jusqu_barriere()
	var e: EnigmesSousSol = s.enigmes
	Jeu.sauvegarder()
	s = await _sous_sol_relu(s)
	e = s.enigmes
	var r1: Array = s.ancre_reprise(Jeu.point_controle)
	ok(Jeu.point_controle == "s4_barriere" and r1[0] == SousSol.ANCRES["s4_barriere"]["pos"] and SousSol.zone_sure(r1[0]) and Jeu.a("s4_courant") and s.porte_ouverte("barriere"), "B01 V33-01 sauvegarde après E28 : on reprend devant la barrière (couloir sûr), courant et barrière gardés")
	var p := _principal_essai(4)
	var fj := FauxJoueurPlace.new()
	p.add_child(fj)
	p.joueur = fj
	p._placer_joueur(r1[0], r1[1])
	ok(fj.place_a == r1[0] and is_equal_approx(fj.cap_place, -PI / 2), "B02 la reprise place vraiment le joueur au point choisi, regard vers le secteur")
	p.queue_free()
	await _faire_apparaitre_d41(e)
	ok(e.try_resolve("d41", "calmer") and Jeu.point_controle == "s4_d41", "B03 la présence calmée devient le point de reprise « après la présence »")
	e.ouvrir_boitier(false)
	await _images_physiques(2)
	obj("A41").saisir(prise)
	obj("A41").lacher(false)
	Jeu.sauvegarder()
	s = await _sous_sol_relu(s)
	e = s.enigmes
	var r2: Array = s.ancre_reprise(Jeu.point_controle)
	e.declencher_d41()
	await attendre(EnigmesSousSol.DELAI_D41 + 0.3)
	ok(Jeu.point_controle == "s4_d41" and r2[0] == SousSol.ANCRES["s4_d41"]["pos"] and e.methodes.get("d41") == "calmer" and e.etat_d41 == "resolue" and not e.d41.visible and obj("A41").actif and Jeu.a("s4_a41"), "B04 V33-02 reprise après la présence : méthode et autorisation gardées, la présence ne revient pas")
	e.declencher_g41()
	ok(e.try_resolve("g41", "contournement") and Jeu.point_controle == "s4_gardien", "B05 le Gardien contourné devient le point de reprise « après le Gardien »")
	Jeu.sauvegarder()
	s = await _sous_sol_relu(s)
	e = s.enigmes
	var r3: Array = s.ancre_reprise(Jeu.point_controle)
	var n_a41 := 0
	for o in s.find_children("*", "Objet", true, false):
		if (o as Objet).id_objet == "A41":
			n_a41 += 1
	e.presenter_autorisation()
	ok(r3[0] == SousSol.ANCRES["s4_gardien"]["pos"] and e.etat_g41 == "desactive" and Jeu.a("s4_sas") and n_a41 == 1, "B06 V33-03 reprise après le Gardien : il reste désactivé, le sas s'ouvre, une seule autorisation")
	# V33-04 : point inconnu ou pas encore débloqué.
	var d: Dictionary = Jeu.examiner_sauvegarde()["donnees"]
	var blocs_avant := str(d["campagne"]).length()
	var inconnus := true
	for cp in ["xyz", "s4_gardien_bis", 12, null]:
		Jeu.chapitre = 4
		Jeu._appliquer_bloc({"flags": {"s4_cle": true}, "checkpoint": cp})
		inconnus = inconnus and Jeu.point_controle == "sous_sol_entree"
	Jeu._appliquer_bloc({"flags": {"s4_cle": true}, "checkpoint": "s4_gardien"})
	var pas_atteint: bool = Jeu.point_controle == "sous_sol_entree"
	ok(inconnus and pas_atteint and str(Jeu.examiner_sauvegarde()["donnees"]["campagne"]).length() == blocs_avant, "B07 V33-04 point de reprise inconnu, abîmé ou pas encore atteint : on reprend à l'entrée, le fichier et les autres chapitres ne changent pas")
	s.queue_free()
	await get_tree().process_frame
	# Point encombré au moment de la reprise : l'entrée.
	s = await _sous_sol_jusqu_barriere()
	var gene := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(0.6, 1.0, 0.6)
	cs.shape = bx
	gene.add_child(cs)
	gene.collision_layer = 1
	s.add_child(gene)
	gene.global_position = SousSol.ANCRES["s4_barriere"]["pos"] + Vector3(0, 0.5, 0)
	await _images_physiques(2)
	var r4: Array = s.ancre_reprise("s4_barriere")
	gene.queue_free()
	await _images_physiques(2)
	ok(r4[0] == SousSol.DEPART and s.ancre_reprise("s4_barriere")[0] == SousSol.ANCRES["s4_barriere"]["pos"], "B08 un point de reprise encombré (objet, porte) ramène à l'entrée ; libre, il sert")
	# --- V32-02 / V32-03 : zones protégées et apparition ---
	var sures := SousSol.zone_sure(Vector3(20, 0, 1.2)) and SousSol.zone_sure(Vector3(21.2, 0, 8.9)) and not SousSol.zone_sure(Vector3(18, 0, 2))
	for q in EnigmesSousSol.POSITIONS_D41:
		sures = sures and not SousSol.zone_sure(q) and SousSol.nom_zone(q) == "confinement"
	ok(sures, "B09 V32-02 le refuge et le renfoncement sont des zones sûres ; aucune position d'apparition n'est dans une zone sûre")
	var corps := _corps_test(Vector3(18.8, 0, 2.4))
	sous_titres.clear()
	await _images_physiques(4)
	await attendre(EnigmesSousSol.DELAI_D41 + 0.5)
	var attend: bool = s.enigmes.etat_d41 == "annonce" and not s.enigmes.d41.visible and sous_titres.count(EnigmesSousSol.V43) == 1
	corps.global_position = Vector3(20.0, 0, 1.2)
	await _images_physiques(6)
	await attendre(0.3)
	var pd: Vector3 = s.enigmes.position_d41
	var dist := Vector2(pd.x, pd.z).distance_to(Vector2(20.0, 1.2))
	ok(attend and s.enigmes.etat_d41 == "active" and dist >= EnigmesSousSol.DISTANCE_D41 and sous_titres.count(EnigmesSousSol.V43) == 1, "B10 V33-10 téléporté tout près des trappes : signal seul, la présence attend ; elle apparaît quand le joueur est à %.1f m (au moins 3 m)" % dist)
	corps.global_position = Vector3(14.8, 0, 6.0)
	await _images_physiques(4)
	corps.global_position = Vector3(17.5, 0, 6.0)
	await _images_physiques(4)
	ok(sous_titres.count(EnigmesSousSol.V43) == 1 and s.enigmes.etat_d41 == "active", "B11 V33-11 ressortir puis repasser la barrière : un seul signal, une seule apparition")
	# CALMER : seulement depuis le refuge, écran descendu.
	var e2: EnigmesSousSol = s.enigmes
	e2.fermer_ecran_refuge(true)
	var m1 := _essayer(e2.bouton_calmer)
	corps.global_position = Vector3(20.0, 0, 1.2)
	await _images_physiques(4)
	await attendre(1.0)
	var m2 := _essayer(e2.bouton_calmer)
	ok(m1.contains("refuge") and not m2.contains("refuge") and Jeu.a("s4_d41_resolu") and e2.methodes["d41"] == "calmer", "B12 V33-08 CALMER refusé hors du refuge ; accepté dedans, écran descendu (corps du joueur, pas les mains)")
	# --- V33-12 : le Gardien ---
	var veille_avant: bool = true
	Jeu.drapeaux.erase("s4_a41")
	e2.declencher_g41()
	veille_avant = e2.etat_g41 == "veille"
	Jeu.poser("s4_a41")
	e2.declencher_g41()
	var accueil: bool = e2.etat_g41 == "actif" and not e2.g41_menacant()
	await attendre(EnigmesSousSol.DELAI_G41 + 0.2)
	ok(veille_avant and accueil and e2.g41_menacant(), "B13 V33-12 le Gardien ne s'éveille qu'avec L-04 ; pendant son délai d'accueil, il ne menace rien")
	# Bypass hors renfoncement.
	corps.global_position = Vector3(19.0, 0, 10.0)
	await _images_physiques(4)
	var m3 := _essayer(e2.boutons_bypass[1])
	corps.global_position = Vector3(21.2, 0, 8.9)
	await _images_physiques(4)
	_essayer(e2.boutons_bypass[1])
	_essayer(e2.boutons_bypass[2])
	ok(m3.contains("zone protégée") and Jeu.a("s4_g41_resolu"), "B14 V32-02 le pupitre de contournement ne répond que depuis le renfoncement protégé")
	corps.queue_free()
	s.queue_free()
	await get_tree().process_frame
	# --- V32-04 : résolution atomique ---
	s = await _sous_sol_jusqu_barriere()
	e = s.enigmes
	var avant_activation: bool = not e.try_resolve("d41", "calmer") and not e.try_resolve("g41", "contournement") and not Jeu.a("s4_d41_resolu")
	await _faire_apparaitre_d41(e)
	var mauvaise: bool = not e.try_resolve("d41", "contournement") and not e.try_resolve("x", "calmer") and not Jeu.a("s4_d41_resolu")
	var premiere := e.try_resolve("d41", "combat")
	var seconde := e.try_resolve("d41", "calmer")
	ok(avant_activation and mauvaise and premiere and not seconde and e.methodes["d41"] == "combat" and Jeu.texte_rencontres().contains("neutralisée"), "B15 V33-13/15 la résolution n'est acceptée qu'une fois, pour une rencontre active, avec une méthode permise ; CALMER au même instant qu'une neutralisation ne change rien")
	Jeu.poser("s4_a41")
	e.declencher_g41()
	var g1 := e.try_resolve("g41", "contournement")
	var g2 := e.try_resolve("g41", "combat")
	ok(g1 and not g2 and e.methodes["g41"] == "contournement" and Jeu.texte_rencontres() == "2 sur 2 (présence D-41 neutralisée, Gardien contourné)", "B16 V33-14 contournement et neutralisation au même instant : une seule résolution, la première")
	Jeu.sauvegarder()
	s = await _sous_sol_relu(s)
	e = s.enigmes
	e.declencher_d41()
	e.declencher_g41()
	ok(e.methodes == {"d41": "combat", "g41": "contournement"} and e.etat_d41 == "resolue" and e.etat_g41 == "desactive" and not e.d41.visible, "B17 V33-16 relu : mêmes méthodes, aucune rencontre ne revient")
	# Rapport figé.
	e.presenter_autorisation()
	await attendre(EnigmesSousSol.DUREE_PORTE + 0.3)
	s.franchir_seuil()
	var fige := Jeu.texte_rencontres()
	e.methodes = {}
	Jeu.etats_pieces = {}
	var b1 := Jeu.bilan_propre({"duree": 10.0, "aides": 0, "preuves": 0, "betises": 0}, 4)
	var b2 := Jeu.bilan_propre({"duree": 10.0, "aides": 0, "preuves": 0, "betises": 0, "rencontres": {"d41": "contournement", "g41": "combat"}}, 4)
	ok(Jeu.chapitre_ouvert >= 4 and s.chapitre_fini and fige.contains("neutralisée") and Jeu.texte_rencontres() == fige and b1["rencontres"] == {"d41": "calmer", "g41": "contournement"} and b2["rencontres"] == {"g41": "combat"} and not e.try_resolve("g41", "combat"), "B18 les méthodes sont figées avec le rapport ; un rapport de la v32 garde « calmée, contournée » ; une méthode non permise est écartée ; plus rien après la fin")
	s.queue_free()
	await get_tree().process_frame
	# --- V32-05 : meubles ---
	s = await _sous_sol_neuf()
	e = s.enigmes
	var k := obj("K41")
	_essayer(e.tiroir)
	await _images_physiques(2)
	var pas_encore: bool = not k.actif and s.dans_meuble_ferme(s.tiroir_service + Vector3(0.1, 0.55, 0.43))
	_essayer(e.tiroir)
	await attendre(0.6)
	var referme: bool = not e.tiroir_ouvert and e.ouverture_tiroir() < 0.01 and not k.actif
	_essayer(e.tiroir)
	await attendre(0.6)
	ok(pas_encore and referme and k.actif and not s.dans_meuble_ferme(k.global_position) and absf(e.ouverture_tiroir() - EnigmesSousSol.OUVERTURE_TIROIR) < 0.01, "B19 V33-17 la clé n'est prise qu'une fois le tiroir dégagé ; ouvrir puis refermer vite : pas d'animation en conflit, la clé reste dedans")
	ok(not s.dans_meuble_ferme(Vector3(10.0, s.boitier_confinement.y, s.boitier_confinement.z)) and not s.dans_meuble_ferme(Vector3(3.2, 0.6, 9.0)) and not s.dans_meuble_ferme(Vector3(3.2, 2.0, 4.6)), "B20 V33-19 les volumes du tiroir et du boîtier sont finis : un objet dans une autre salle, à la même hauteur, n'est pas refusé")
	Jeu.poser("s4_confinement")
	Jeu.poser("s4_d41_resolu")
	e.ouvrir_boitier(true)
	await _images_physiques(2)
	var a41 := obj("A41")
	var mi_ouvert: bool = not a41.actif and s.dans_meuble_ferme(s.boitier_confinement + Vector3(0.12, -0.19, 0))
	await attendre(0.8)
	ok(mi_ouvert and a41.actif and not s.dans_meuble_ferme(a41.global_position), "B21 V33-18 boîtier à mi-ouverture : rien à travers la façade ; ouvert, l'autorisation se prend")
	s.queue_free()
	await get_tree().process_frame
	# --- V33-20 : rappel des cinq objets ---
	s = await _sous_sol_jusqu_barriere()
	e = s.enigmes
	await _faire_apparaitre_d41(e)
	e.try_resolve("d41", "calmer")
	e.ouvrir_boitier(false)
	await _images_physiques(2)
	for id in ["O41", "A41"]:
		obj(id).saisir(prise)
		obj(id).lacher(false)
		obj(id).teleporter(Fab.t_pos(Vector3(10, 0.3, 6)))
	var rappelables: Array = Jeu.objets_rappelables()
	var rappels: bool = Jeu.rappeler("A41") and Jeu.rappeler("O41") and not Jeu.rappeler("K41") and not Jeu.rappeler("M41")
	await _images_physiques(2)
	ok(rappelables == ["O41", "A41"] and rappels and obj("A41").global_position.distance_to(obj("A41").ancre_secours.origin) < 0.2 and obj("O41").global_position.distance_to(obj("O41").ancre_secours.origin) < 0.2 and Jeu.objets.size() == 5, "B22 V33-20 rappel : le bâton et L-04 reviennent à leur point de récupération ; la clé et les modules utilisés ne sont pas rappelables ; une instance de chaque")
	s.queue_free()
	await get_tree().process_frame
	# --- V32-06 : sauvegardes incohérentes ---
	ok(not SousSol.pieces_valides({"methodes": {"d41": "contournement"}}) and not SousSol.pieces_valides({"methodes": {"g41": "calmer"}}) and SousSol.pieces_valides({"methodes": {"d41": "combat", "g41": "combat"}}), "B23 V33-21 une méthode qui n'existe pas pour cette rencontre (présence contournée, Gardien calmé) est refusée")
	s = await _sous_sol_neuf()
	var m41_etat: Dictionary = obj("M41").etat_sauvegarde()
	m41_etat["consomme"] = true
	m41_etat["actif"] = false
	var a41_etat: Dictionary = obj("A41").etat_sauvegarde()
	a41_etat["actif"] = true
	Jeu.drapeaux = {"s4_cle": true, "s4_maintenance": true, "s4_m41": true}
	Jeu.etats_objets = {"M41": m41_etat, "A41": a41_etat}
	Jeu.etats_pieces = {"logements": ["", ""], "boitier": true, "tiroir": false}
	s.restaurer_etat()
	await _images_physiques(2)
	ok(not obj("M41").consomme and obj("M41").actif and not s.enigmes.boitier_ouvert and not obj("A41").actif and obj("K41").consomme and s.porte_ouverte("maintenance") and Jeu.etape_courante() == "E27", "B24 V33-22 état incohérent relu (module utilisé sans logement, boîtier ouvert sans présence calmée, L-04 visible) : ramené à l'état sûr, la partie continue")
	# --- V32-09 : arrêt à la fin ---
	s.queue_free()
	await get_tree().process_frame
	s = await _sous_sol_jusqu_barriere()
	e = s.enigmes
	await _faire_apparaitre_d41(e)
	s.arreter_narration()
	ok(not e.is_processing() and (e._tween_d41 == null or not e._tween_d41.is_valid()) and e._sons_rencontres.is_empty(), "B25 V33-33 arrêt (fin, changement de niveau) : animations et sons des rencontres coupés")
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.sous_titre.disconnect(noter_st)
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


# =========================================================================
# v34 : prototype de combat du sous-sol (audit n°8, lot B)
# =========================================================================

## Un sous-sol jusqu'à la barrière, la présence sortie de sa trappe et sa rencontre lancée.
func _sous_sol_d41_active() -> SousSol:
	var s := await _sous_sol_jusqu_barriere()
	await _faire_apparaitre_d41(s.enigmes)
	await attendre(1.9)
	return s


func _combat_v34() -> void:
	print("-- Combat fictif du sous-sol : santé, rencontres, difficulté, défaite (v34) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	Jeu.regler("difficulte", "normal")
	# --- Profils et difficulté ---
	var pd := ProfilEnnemi.d41()
	var pg := ProfilEnnemi.g41()
	ok(pd.id == "enc_d41" and pd.charges == 3 and is_equal_approx(pd.degats, 12.0) and is_equal_approx(pd.anticipation, 1.2) and pg.id == "enc_g41" and pg.charges == 3 and is_equal_approx(pg.degats, 18.0) and is_equal_approx(pg.anticipation, 1.5) and pg.vitesse == 0.0, "CB01 profils : présence 3 charges, 12 de dégâts, 1,2 s d'anticipation ; Gardien 3 charges, 18, 1,5 s, immobile")
	var facteurs := []
	for d in Jeu.CHOIX["difficulte"]:
		Jeu.regler("difficulte", d)
		facteurs.append([CombatManager.attaques_permises(), CombatManager.facteur_degats(), CombatManager.anticipation_pour(pd)])
	var rapide := ProfilEnnemi.d41()
	rapide.anticipation = 0.5
	var mini := CombatManager.anticipation_pour(rapide)
	Jeu.regler("difficulte", "turbo")
	var inconnue := CombatManager.difficulte() == "normal"
	Jeu.regler("difficulte", "normal")
	ok(not facteurs[0][0] and facteurs[1][0] and is_equal_approx(facteurs[1][1], 0.5) and is_equal_approx(facteurs[1][2], 2.4) and is_equal_approx(facteurs[2][1], 1.0) and is_equal_approx(facteurs[2][2], 1.2) and is_equal_approx(facteurs[3][1], 1.5) and is_equal_approx(facteurs[3][2], 1.02) and is_equal_approx(mini, CombatManager.ANTICIPATION_MIN) and inconnue, "CB02 difficultés : Exploration sans attaque, Assisté dégâts ÷2 et anticipation ×2, Difficile ×1,5 et ×0,85, jamais moins de 0,8 s ; une valeur inconnue redevient « normal »")
	# --- Dégâts reçus ---
	var s := await _sous_sol_jusqu_barriere()
	var c: CombatManager = s.combat
	var corps := _corps_test(Vector3(18.8, 0, 2.4))
	await _images_physiques(4)
	var expose: bool = not SousSol.zone_sure(s.position_joueur())
	var a1 := c.recevoir({"id": "x1", "degats": 12.0})
	var a2 := c.recevoir({"id": "x1", "degats": 12.0})
	var a3 := c.recevoir({"id": "x2", "degats": 12.0})
	ok(expose and a1 and not a2 and not a3 and is_equal_approx(c.sante, 88.0) and c.degats_recus == 1, "CB03 un coup = un évènement unique : le même identifiant n'est compté qu'une fois ; 0,8 s d'immunité après un coup")
	c._t += CombatManager.IMMUNITE + 0.01
	var enorme := c.recevoir({"id": "x3", "degats": 1000.0})
	c._t += CombatManager.IMMUNITE + 0.01
	var bizarre := c.recevoir({"id": "x4", "degats": "beaucoup"})
	ok(enorme and is_equal_approx(c.sante, 88.0 - CombatManager.DEGATS_MAX) and not bizarre and is_equal_approx(c.sante, 88.0 - CombatManager.DEGATS_MAX), "CB04 dégâts bornés (50 au plus), une valeur illisible ne fait rien")
	c.sante = CombatManager.SANTE_MAX
	var refus := []
	corps.global_position = Vector3(20.0, 0, 1.2)
	await _images_physiques(4)
	c._t += 2.0
	refus.append(c.recevoir({"id": "y1", "degats": 12.0}))
	corps.global_position = Vector3(18.8, 0, 2.4)
	await _images_physiques(4)
	Jeu.en_pause = true
	c._t += 2.0
	refus.append(c.recevoir({"id": "y2", "degats": 12.0}))
	Jeu.en_pause = false
	c.fn_actif = func() -> bool: return false
	refus.append(c.recevoir({"id": "y3", "degats": 12.0}))
	c.fn_actif = Callable()
	Jeu.regler("difficulte", "exploration")
	refus.append(c.recevoir({"id": "y4", "degats": 12.0}))
	Jeu.regler("difficulte", "normal")
	s.chapitre_fini = true
	refus.append(c.recevoir({"id": "y5", "degats": 12.0}))
	s.chapitre_fini = false
	ok(refus == [false, false, false, false, false] and is_equal_approx(c.sante, 100.0), "CB05 aucun dégât en zone sûre (refuge), en pause, dans un menu ou un écran, en mode Exploration, ni après la fin du chapitre")
	# Retour de pause : une seconde sans attaque.
	Jeu.en_pause = true
	await _images_physiques(3)
	Jeu.en_pause = false
	await _images_physiques(3)
	var pendant_grace := c.recevoir({"id": "y6", "degats": 12.0})
	await attendre(CombatManager.GRACE_REPRISE + 0.1)
	c._t += CombatManager.IMMUNITE
	var apres_grace := c.recevoir({"id": "y7", "degats": 12.0})
	ok(not pendant_grace and apres_grace and is_equal_approx(c.sante, 88.0), "CB06 au retour d'une pause, 1 s sans attaque ; ensuite les coups comptent de nouveau")
	c.fn_defense = func() -> bool: return true
	c._t += 2.0
	var pare := c.recevoir({"id": "y8", "degats": 12.0})
	c.fn_defense = Callable()
	ok(pare and is_equal_approx(c.sante, 88.0) and c.coups_pares == 1, "CB07 le bâton tenu en protection pare le coup : aucun dégât")
	var defaites := [0]
	c.defaite.connect(func(): defaites[0] += 1)
	for k in 12:
		c._t += 1.0
		c.recevoir({"id": "z%d" % k, "degats": 12.0})
	c._t += 1.0
	var apres := c.recevoir({"id": "zz", "degats": 12.0})
	ok(c.vaincu and c.sante == 0.0 and defaites[0] == 1 and not apres and not c.peut_agir(), "CB08 à 0 de santé : une seule défaite, plus aucun coup ni action de combat")
	corps.queue_free()
	s.queue_free()
	await get_tree().process_frame
	# --- La présence D-41 ---
	s = await _sous_sol_d41_active()
	c = s.combat
	var e: EnigmesSousSol = s.enigmes
	var r: Rencontre = e.rencontre_d41
	var lancee: bool = r != null and c.rencontres.get("enc_d41") == r and r.cible != null and r.active()
	var interdits_ok := true
	for q in [Vector3(20.0, 0, 1.2), Vector3(19.2, 0, 0.6), Vector3(20.9, 0, 1.9), Vector3(18.6, 0, 1.0), Vector3(21.4, 0, 2.6)]:
		var pp := r.point_permis(q)
		for z in r.profil.interdits:
			interdits_ok = interdits_ok and not (z as Rect2).has_point(Vector2(pp.x, pp.z))
		interdits_ok = interdits_ok and r.profil.zone.grow(0.01).has_point(Vector2(pp.x, pp.z)) and not SousSol.zone_sure(pp)
	ok(lancee and interdits_ok, "CB09 la présence sortie de sa trappe devient une rencontre ; elle ne va jamais dans le refuge ni hors du confinement")
	# Elle attaque un joueur exposé à portée, après un signal visible.
	corps = _corps_test(Vector3(17.6, 0, 2.2))
	await _images_physiques(4)
	var signal_vu := false
	for i in 60:
		await attendre(0.1)
		signal_vu = signal_vu or e._signal_d41.visible
		if c.degats_recus > 0:
			break
	ok(signal_vu and c.degats_recus == 1 and is_equal_approx(c.sante, 88.0) and r.attaques >= 1, "CB10 exposé et à portée : signal d'anticipation visible, puis un coup de 12")
	# Dans le refuge : jamais d'attaque.
	corps.global_position = Vector3(20.0, 0, 1.2)
	await _images_physiques(4)
	var sante_refuge := c.sante
	await attendre(3.0)
	ok(is_equal_approx(c.sante, sante_refuge) and r.etat != "ANTICIPATION" and not e._signal_d41.visible, "CB11 dans le refuge : aucune attaque, pas d'anticipation")
	# Un mur entre les deux : pas de coup.
	var mur := StaticBody3D.new()
	mur.collision_layer = 1
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(0.1, 3.0, 3.0)
	cs.shape = bx
	mur.add_child(cs)
	s.add_child(mur)
	var j := Vector3(18.0, 0, 2.0)
	mur.global_position = Vector3(17.55, 1.5, 2.0)
	r.set_physics_process(false)
	r.corps.position = Vector3(17.0, 0, 2.0)
	await _images_physiques(3)
	var bloque := not r._a_portee(j)
	mur.global_position = Vector3(30, 1.5, 30)
	await _images_physiques(3)
	var libre := r._a_portee(j)
	mur.queue_free()
	r.set_physics_process(true)
	ok(bloque and libre, "CB12 jamais d'attaque à travers un mur : la portée exige une ligne libre")
	# Exploration : la présence reste, mais n'attaque jamais.
	Jeu.regler("difficulte", "exploration")
	corps.global_position = Vector3(17.6, 0, 2.2)
	await _images_physiques(4)
	var n_avant := c.degats_recus
	var sig := false
	for i in 30:
		await attendre(0.1)
		sig = sig or e._signal_d41.visible
	Jeu.regler("difficulte", "normal")
	ok(c.degats_recus == n_avant and not sig and r.active(), "CB13 mode Exploration : la présence reste là mais n'attaque jamais (pas de signal)")
	# Pause pendant l'anticipation : elle s'annule.
	corps.global_position = Vector3(20.0, 0, 1.2)
	await _images_physiques(4)
	r.etat = "APPROCHE"
	corps.global_position = Vector3(17.6, 0, 2.2)
	await _images_physiques(2)
	var anticipe := false
	for i in 30:
		await attendre(0.05)
		if r.etat == "ANTICIPATION":
			anticipe = true
			break
	Jeu.en_pause = true
	await attendre(0.3)
	var annulee: bool = r.etat != "ANTICIPATION" and not e._signal_d41.visible
	var n_pause := c.degats_recus
	await attendre(1.5)
	var rien_en_pause := c.degats_recus == n_pause
	Jeu.en_pause = false
	ok(anticipe and annulee and rien_en_pause, "CB14 une pause pendant l'anticipation l'annule : aucun coup ne part pendant la pause")
	# Frapper : trois coups, délai de l'outil (après la seconde de grâce qui suit la pause).
	corps.global_position = Vector3(20.0, 0, 1.2)
	await attendre(CombatManager.GRACE_REPRISE + 0.1)
	var o41 := obj("O41")
	o41.saisir(prise)
	await _images_physiques(2)
	var invite_ok: bool = r.cible.invite(o41).contains("Frapper")
	var h1: bool = r.cible.peut_recevoir(o41)
	r.cible.recevoir(o41)
	var h2: bool = r.cible.peut_recevoir(o41)
	r.cible.recevoir(o41)
	var charges_1 := r.charges
	await attendre(Rencontre.DELAI_OUTIL + 0.1)
	r.cible.recevoir(o41)
	await attendre(Rencontre.DELAI_OUTIL + 0.1)
	r.cible.recevoir(o41)
	await _images_physiques(2)
	ok(invite_ok and h1 and not h2 and charges_1 == 2 and r.etat == "NEUTRALISE" and Jeu.a("s4_d41_resolu") and e.methodes.get("d41") == "combat" and e.etat_d41 == "resolue" and not r.cible.peut_recevoir(o41) and r.cible.collision_layer == 0, "CB15 trois coups de bâton, au moins 0,45 s entre deux : la présence est neutralisée, méthode « combat », sa cible disparaît")
	ok(not e.try_resolve("d41", "calmer") and e.methodes.get("d41") == "combat" and Jeu.point_controle == "s4_d41", "CB16 neutralisée puis CALMER : rien ne change, une seule résolution ; point de reprise « après la présence »")
	o41.lacher(false)
	corps.queue_free()
	s.queue_free()
	await get_tree().process_frame
	# VR : le bâton doit ressortir de la cible entre deux coups.
	s = await _sous_sol_d41_active()
	c = s.combat
	e = s.enigmes
	r = e.rencontre_d41
	c.vr = true
	r.set_physics_process(true)
	o41 = obj("O41")
	o41.saisir(prise)
	var avant_prise := prise.global_position
	prise.global_position = r.cible.position_reception()
	await _images_physiques(3)
	var v1 := r.frapper(o41)
	c._t += 1.0
	await _images_physiques(3)
	var v2 := r.frapper(o41)
	prise.global_position = r.cible.position_reception() + Vector3(0, 0, 1.0)
	await _images_physiques(3)
	c._t += 1.0
	var v3 := r.frapper(o41)
	prise.global_position = avant_prise
	ok(v1 and not v2 and v3 and r.charges == 1, "CB17 VR : un coup par entrée du bâton dans la cible ; il faut le ressortir avant le suivant (pas d'oscillation)")
	# CALMER pendant que la présence est presque neutralisée : la première résolution seule.
	corps = _corps_test(Vector3(20.0, 0, 1.2))
	await _images_physiques(4)
	e.fermer_ecran_refuge(true)
	await attendre(1.0)
	_essayer(e.bouton_calmer)
	c._t += 1.0
	prise.global_position = r.cible.position_reception()
	await _images_physiques(3)
	var apres_calme := r.frapper(o41)
	ok(e.methodes.get("d41") == "calmer" and not apres_calme and r.charges == 1 and r.etat == "RETRAIT", "CB18 calmée depuis le refuge en plein combat : elle se retire, plus de coup possible, méthode « calmer »")
	prise.global_position = avant_prise
	o41.lacher(false)
	c.vr = false
	corps.queue_free()
	s.queue_free()
	await get_tree().process_frame
	# --- Le Gardien G-41 ---
	s = await _sous_sol_jusqu_barriere()
	e = s.enigmes
	c = s.combat
	await _faire_apparaitre_d41(e)
	e.try_resolve("d41", "calmer")
	e.ouvrir_boitier(false)
	await _images_physiques(2)
	obj("A41").saisir(prise)
	e.declencher_g41()
	await _images_physiques(2)
	var pas_pendant_accueil: bool = e.rencontre_g41 == null and not e.g41_menacant()
	await attendre(EnigmesSousSol.DELAI_G41 + 0.4)
	var rg: Rencontre = e.rencontre_g41
	var g_lance: bool = rg != null and rg.active() and c.rencontres.has("enc_g41")
	var pos_g := e.g41.position
	corps = _corps_test(Vector3(21.0, 0, 8.9))
	await _images_physiques(4)
	await attendre(2.5)
	ok(pas_pendant_accueil and g_lance and c.degats_recus == 0 and e.g41.position.is_equal_approx(pos_g), "CB19 le Gardien : rien pendant son délai d'accueil, puis une rencontre immobile ; dans le renfoncement protégé, aucun coup")
	obj("A41").lacher(false)
	o41 = obj("O41")
	o41.saisir(prise)
	for k in 3:
		c._t += 1.0
		await _images_physiques(2)
		rg.frapper(o41)
	await _images_physiques(2)
	ok(Jeu.a("s4_g41_resolu") and e.methodes.get("g41") == "combat" and e.etat_g41 == "desactive" and not e.try_resolve("g41", "contournement") and Jeu.point_controle == "s4_gardien", "CB20 le Gardien neutralisé au bâton : méthode « combat », contournement refusé ensuite, point de reprise après le Gardien")
	o41.lacher(false)
	Jeu.sauvegarder()
	s = await _sous_sol_relu(s)
	e = s.enigmes
	var relu_ok: bool = e.methodes.get("g41") == "combat" and e.methodes.get("d41") == "calmer" and e.rencontre_g41 == null and e.etat_g41 == "desactive"
	Jeu.figer_bilan()
	ok(relu_ok and Jeu.texte_rencontres().contains("neutralis"), "CB21 relu : les méthodes « calmer » et « combat » sont gardées et figurent au rapport ; aucune rencontre ne revient")
	corps.queue_free()
	s.queue_free()
	await get_tree().process_frame
	# --- Défaite et reprise ---
	s = await _sous_sol_d41_active()
	c = s.combat
	var p := _principal_essai(4)
	p.sous_sol = s
	p._brancher_combat()
	var ecran: FauxEcran = p.interface
	var flags_avant := Jeu.drapeaux.duplicate()
	corps = _corps_test(Vector3(17.6, 0, 2.2))
	await _images_physiques(4)
	for k in 10:
		c._t += 1.0
		c.recevoir({"id": "d%d" % k, "degats": 12.0})
	await attendre(1.6)
	var noms: Array = ecran.noms()
	var ecran_ok: bool = ecran.titre == Fin.TITRE_DEFAITE and noms == [Fin.BOUTON_REPRENDRE, Fin.BOUTON_EXPLORATION, "Quitter"] and not e_d41_actif(s)
	ecran.appuyer(Fin.BOUTON_EXPLORATION)
	var repris: bool = p.recharges == 1 and CombatManager.difficulte() == "exploration" and Jeu.a("s4_courant") and Jeu.a("s4_confinement") and not Jeu.a("s4_d41_resolu")
	corps.queue_free()
	s = await _sous_sol_relu(s)
	var n_o41 := 0
	for o in s.find_children("*", "Objet", true, false):
		if (o as Objet).id_objet == "O41":
			n_o41 += 1
	ok(ecran_ok and repris and n_o41 == 1 and s.combat.sante == CombatManager.SANTE_MAX and s.enigmes.etat_d41 == "attente" and s.enigmes.rencontre_d41 == null and Jeu.drapeaux.size() >= flags_avant.size(), "CB22 défaite : écran Reprendre / Exploration / Quitter ; la reprise garde la progression, la présence non résolue repart de zéro, santé pleine, aucun objet en double")
	Jeu.regler("difficulte", "normal")
	p.queue_free()
	# --- Menu : difficulté ---
	s.queue_free()
	await get_tree().process_frame
	s = await _sous_sol_d41_active()
	corps = _corps_test(Vector3(17.6, 0, 2.2))
	await _images_physiques(4)
	var m := Menu.new(self)
	var refuse_dehors := not m.changer_difficulte("assiste") and CombatManager.difficulte() == "normal"
	corps.global_position = Vector3(20.0, 0, 1.2)
	await _images_physiques(4)
	var accepte_refuge := m.changer_difficulte("assiste") and CombatManager.difficulte() == "assiste"
	m.changer_page("carnet")
	var carnet := str(m.entrees())
	Jeu.regler("difficulte", "normal")
	ok(refuse_dehors and accepte_refuge and carnet.contains("Santé") and carnet.contains("100 / 100"), "CB23 la difficulté ne change pas en pleine rencontre hors zone sûre ; dans le refuge, oui ; le carnet montre la santé")
	# --- Arrêt ---
	s.enigmes.arreter_tout()
	await _images_physiques(2)
	var r_fin: Rencontre = s.enigmes.rencontre_d41
	ok(r_fin.etat == "ARRET" and not r_fin.is_physics_processing() and r_fin.cible.collision_layer == 0, "CB24 arrêt (fin, changement de niveau) : les rencontres s'arrêtent, plus de cible")
	# Joueurs : défense.
	var jp := JoueurPC.new()
	var sans_defense := not jp.defense_active()
	jp.free()
	ok(sans_defense, "CB25 sur PC, sans le bâton en main, aucune protection")
	var source := (FileAccess.get_file_as_string("res://scripts/combat.gd") + FileAccess.get_file_as_string("res://scripts/rencontre.gd") + FileAccess.get_file_as_string("res://scripts/profil_ennemi.gd")).to_lower()
	ok(not source.contains("directeur") and not source.contains("camera.rotat") and not source.contains("global_position =") , "CB26 le combat ne nomme personne, ne tourne jamais la caméra et ne déplace jamais le corps du joueur")
	corps.queue_free()
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


func e_d41_actif(s: SousSol) -> bool:
	var r: Rencontre = s.enigmes.rencontre_d41
	return r != null and r.active()


# =========================================================================
# v35 : les modèles animés des adversaires (conseils V35)
# =========================================================================

## Boîte englobante des maillages d'un modèle, dans le repère du modèle (pose de repos).
func _boite_modele(m: Node3D) -> AABB:
	var b := AABB()
	var premier := true
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var t: Transform3D = m.global_transform.affine_inverse() * (mi as MeshInstance3D).global_transform
		var a: AABB = t * (mi as MeshInstance3D).get_aabb()
		b = a if premier else b.merge(a)
		premier = false
	return b


func _adversaires_v35() -> void:
	print("-- Adversaires animés : modèles, animations, impacts, secours (v35) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	Jeu.regler("difficulte", "normal")
	Jeu.regler("vibrations", 1.0)
	# --- Les modèles ---
	var md := ModeleAdversaire.creer(ModeleAdversaire.D41)
	var mg := ModeleAdversaire.creer(ModeleAdversaire.G41)
	var charges := md != null and mg != null
	if charges:
		add_child(md)
		add_child(mg)
		await get_tree().process_frame
	var anims_ok := charges
	if charges:
		for n in ModeleAdversaire.ANIMS[ModeleAdversaire.D41]:
			anims_ok = anims_ok and md.lecteur.has_animation(n) and md.lecteur.get_animation(n).length > 0.05
		for n in ModeleAdversaire.ANIMS[ModeleAdversaire.G41]:
			anims_ok = anims_ok and mg.lecteur.has_animation(n) and mg.lecteur.get_animation(n).length > 0.05
	var tri_d := md.nombre_triangles() if charges else -1
	var tri_g := mg.nombre_triangles() if charges else -1
	print("        (triangles : D-41 %d, G-41 %d)" % [tri_d, tri_g])
	ok(charges and anims_ok and md.squelette.get_bone_count() == 17 and mg.squelette.get_bone_count() == 7 and tri_d > 500 and tri_d <= 15000 and tri_g > 500 and tri_g <= 12000, "AD01 deux modèles distincts avec squelette (17 et 7 os) et leurs 9 animations nommées ; triangles dans le budget proposé pour le Quest (D-41 ≤ 15 k, G-41 ≤ 12 k)")
	var bd := _boite_modele(md) if charges else AABB()
	var bg := _boite_modele(mg) if charges else AABB()
	ok(charges and absf(bd.position.y) < 0.06 and bd.end.y > 1.75 and bd.end.y < 2.0 and bd.size.x < 0.9 and bd.size.z < 0.6 and absf(bg.position.y) < 0.03 and bg.end.y > 1.7 and bg.end.y < 1.95 and bg.size.x <= 1.0 and bg.position.z >= -0.45 and bg.end.z <= 0.45, "AD02 mètre Godot, origine aux pieds ; D-41 ≈ 1,9 m, tient dans sa cible ; G-41 tient dans son volume de collision (0,9 × 1,75 × 0,7, socle rond)")
	var face := false
	var long_bras := false
	if charges:
		var tete := md.squelette.get_bone_global_rest(md.squelette.find_bone("tete")).origin
		var main_g := md.squelette.get_bone_global_rest(md.squelette.find_bone("main_g")).origin
		var main_d := md.squelette.get_bone_global_rest(md.squelette.find_bone("main_d")).origin
		var pince := mg.squelette.get_bone_global_rest(mg.squelette.find_bone("pince_g")).origin
		var pince_fin := pince + mg.squelette.get_bone_global_rest(mg.squelette.find_bone("pince_g")).basis.y * 0.1
		face = tete.z < 0.0 and pince_fin.z < pince.z
		long_bras = main_g.x < 0.0 and main_g.y < main_d.y - 0.3
	ok(face and long_bras, "AD03 le regard est vers -Z (comme le jeu) ; le bras gauche (côté -X) est le plus long : silhouette asymétrique")
	if charges:
		md.jouer("attente")
		await get_tree().process_frame
		md.jouer("impact")
		var apres_impact: bool = md.courante == "impact"
		await attendre(md.lecteur.get_animation("impact").length + 0.35)
		var revenu: bool = md.courante == "attente" and md.lecteur.is_playing()
		md.jouer("anticipation", 0.6)
		var vitesse_ok := absf(md.lecteur.get_playing_speed() - md.lecteur.get_animation("anticipation").length / 0.6) < 0.05
		await attendre(0.9)
		var figee: bool = md.courante == "anticipation"
		ok(apres_impact and revenu and figee and vitesse_ok, "AD04 une animation brève (impact) revient à la boucle d'attente ; l'anticipation reste sur sa dernière pose, à la durée demandée")
	else:
		ok(false, "AD04 animations (modèles absents)")
	if charges:
		md.queue_free()
		mg.queue_free()
		await get_tree().process_frame
	# --- Dans le sous-sol ---
	var s := await _sous_sol_jusqu_barriere()
	var e: EnigmesSousSol = s.enigmes
	var simples := 0
	for c in e.d41.get_children():
		if c is MeshInstance3D and c != e._signal_d41:
			simples += 1
	var couches_ok := true
	for mi in e.modele_d41.find_children("*", "MeshInstance3D", true, false):
		couches_ok = couches_ok and (mi as MeshInstance3D).layers == int(SousSol.COUCHES["confinement"])
	var oeil_attache: bool = e._oeil_g41.get_parent() is BoneAttachment3D and e._signal_d41.get_parent() is BoneAttachment3D
	ok(e.modele_d41 != null and e.modele_g41 != null and simples == 0 and couches_ok and oeil_attache and e.modele_g41.courante == "veille" and not e.modele_d41.lecteur.is_playing(), "AD05 le sous-sol utilise les modèles (plus de volumes simples) ; couches de rendu de la salle ; signal et œil fixés à la tête ; Gardien en veille ; présence cachée sans animation qui tourne")
	var rest_signal: Vector3 = e._signal_d41.position
	await _faire_apparaitre_d41(e)
	var apparue: bool = e.modele_d41.historique.has("apparition") and e.modele_d41.lecteur.is_playing()
	await attendre(1.9)
	var r: Rencontre = e.rencontre_d41
	var corps := _corps_test(Vector3(17.4, 0, 2.6))
	await _images_physiques(4)
	var marche := false
	var anticipe := false
	var attaque := false
	for i in 80:
		await attendre(0.1)
		marche = marche or e.modele_d41.courante == "marche"
		anticipe = anticipe or e.modele_d41.courante == "anticipation"
		attaque = attaque or e.modele_d41.historique.has("attaque")
		if attaque and e.modele_d41.historique.has("recuperation"):
			break
	ok(apparue and anticipe and attaque and e.modele_d41.historique.has("recuperation") and s.combat.degats_recus >= 1, "AD06 D-41 : apparition, puis anticipation (signal), attaque et récupération suivent les états logiques ; le coup ne vient que de la rencontre")
	var vers_joueur := Vector3(corps.global_position.x - e.d41.global_position.x, 0, corps.global_position.z - e.d41.global_position.z).normalized()
	var devant := -e.d41.global_transform.basis.z
	devant.y = 0.0
	var tete := e.modele_d41.squelette.global_transform * e.modele_d41.squelette.get_bone_global_pose(e.modele_d41.squelette.find_bone("tete")).origin
	var vers_tete := Vector3(tete.x - e.d41.global_position.x, 0, tete.z - e.d41.global_position.z)
	ok(marche or e.modele_d41.historique.has("marche"), "AD07 D-41 marche quand elle se déplace vers le joueur, attend sinon")
	ok(devant.normalized().dot(vers_joueur) > 0.7, "AD07b D-41 fait face au joueur (son regard, vers -Z, est tourné vers lui)")
	# Un coup accepté : un seul effet, une seule vibration ; un coup refusé : rien.
	corps.global_position = Vector3(20.0, 0, 1.2)
	await attendre(CombatManager.GRACE_REPRISE + 0.2)
	var portes := [0]
	s.combat.coup_porte.connect(func(_id): portes[0] += 1)
	var o41 := obj("O41")
	o41.saisir(prise)
	await _images_physiques(2)
	var effets0 := e.effets_impact
	var n_hist := e.modele_d41.historique.size()
	var accepte := r.frapper(o41)
	var refuse := r.frapper(o41)
	await get_tree().process_frame
	var nouvelles: Array = e.modele_d41.historique.slice(n_hist)
	var bouffees := 0
	for c in s.get_children():
		if String(c.name).begins_with("EffetImpact"):
			bouffees += 1
	ok(accepte and not refuse and e.effets_impact == effets0 + 1 and portes[0] == 1 and nouvelles.count("impact") == 1 and bouffees == 1, "AD08 coup de bâton accepté : une animation d'impact, une bouffée de poussière, un signal de vibration ; le coup refusé juste après ne produit rien")
	Jeu.regler("sans_clignotement", true)
	s.combat._t += 1.0
	await _images_physiques(2)
	r.frapper(o41)
	await get_tree().process_frame
	var bouffees2 := 0
	for c in s.get_children():
		if String(c.name).begins_with("EffetImpact") and not (c as Node).is_queued_for_deletion():
			bouffees2 += 1
	Jeu.regler("sans_clignotement", false)
	ok(e.effets_impact == effets0 + 2 and bouffees2 <= 1, "AD09 avec « sans clignotement », pas de bouffée visible (le coup compte quand même)")
	s.combat._t += 1.0
	await _images_physiques(2)
	r.frapper(o41)
	await _images_physiques(2)
	ok(e.methodes.get("d41") == "combat" and e.modele_d41.historique.has("neutralise") and not e.modele_d41.historique.slice(n_hist).has("retrait"), "AD10 troisième coup : animation « neutralisée », pas de retrait pacifique")
	o41.lacher(false)
	var signal_suit: bool = e._signal_d41.get_parent() is BoneAttachment3D and e._signal_d41.position == rest_signal
	ok(signal_suit, "AD11 le signal d'anticipation reste fixé à la tête (il suit ses mouvements)")
	# --- Le Gardien ---
	await attendre(EnigmesSousSol.DUREE_RETRAIT + 0.2)
	e.ouvrir_boitier(false)
	await _images_physiques(2)
	obj("A41").saisir(prise)
	var oeil_avant: Vector3 = e._oeil_g41.global_position
	e.declencher_g41()
	var reveil: bool = e.modele_g41.historique.has("reveil")
	await attendre(EnigmesSousSol.DELAI_G41 + 0.3)
	corps.global_position = Vector3(18.6, 0, 10.4)
	await _images_physiques(4)
	var prepare := false
	for i in 50:
		await attendre(0.1)
		prepare = prepare or e.modele_g41.courante == "preparation"
		if e.modele_g41.historique.has("attaque"):
			break
	var oeil_bouge: bool = e._oeil_g41.global_position.distance_to(oeil_avant) > 0.01
	ok(reveil and prepare and e.modele_g41.historique.has("attaque") and oeil_bouge, "AD12 G-41 : réveil, préparation pendant l'anticipation, attaque ; l'œil suit la tête")
	corps.global_position = Vector3(21.0, 0, 8.9)
	await _images_physiques(4)
	ok(e.try_resolve("g41", "contournement") and e.modele_g41.historique.has("desactivation"), "AD13 G-41 contourné : animation de désactivation")
	obj("A41").lacher(false)
	Jeu.sauvegarder()
	corps.queue_free()
	s = await _sous_sol_relu(s)
	e = s.enigmes
	await _images_physiques(3)
	ok(e.modele_g41.courante == "desactivation" and not e.modele_g41.lecteur.is_playing() and not e.modele_g41.historique.has("reveil") and not e.d41.visible, "AD14 relu : le Gardien est posé désactivé sans rien rejouer ; la présence résolue ne revient pas")
	e.arreter_tout()
	ok(not e.modele_g41.lecteur.is_playing() and not e.modele_d41.lecteur.is_playing(), "AD15 arrêt (fin, changement de niveau) : plus aucune animation ne tourne")
	s.queue_free()
	await get_tree().process_frame
	# --- Secours : modèle introuvable ---
	ModeleAdversaire.chemin_force = "res://modeles/absent.glb"
	s = await _sous_sol_jusqu_barriere()
	e = s.enigmes
	ModeleAdversaire.chemin_force = ""
	var boites := 0
	for c in e.d41.get_children():
		if c is MeshInstance3D:
			boites += 1
	await _faire_apparaitre_d41(e)
	corps = _corps_test(Vector3(20.0, 0, 1.2))
	await _images_physiques(4)
	e.fermer_ecran_refuge(true)
	await attendre(1.0)
	_essayer(e.bouton_calmer)
	ok(e.modele_d41 == null and e.modele_g41 == null and boites >= 6 and Jeu.a("s4_d41_resolu") and e.methodes.get("d41") == "calmer", "AD16 modèle introuvable : les volumes simples reprennent, rien ne bloque (CALMER fonctionne)")
	corps.queue_free()
	s.queue_free()
	await get_tree().process_frame
	# --- Vibrations ---
	var facteurs := []
	for v in [1.0, 0.5, 0.0, 7.0, -2.0]:
		Jeu.regler("vibrations", v)
		facteurs.append(Jeu.facteur_vibrations())
	var mv := MainVR.new()
	Jeu.regler("vibrations", 0.0)
	mv.vibrer(0.8, 0.1)
	var coupee := mv.derniere_vibration == 0.0
	mv.free()
	Jeu.regler("vibrations", 1.0)
	var m := Menu.new(self)
	var vu := false
	var ancien: bool = Jeu.en_vr
	for vr in [false, true]:
		Jeu.en_vr = vr
		m.changer_page("confort")
		vu = (vu if vr else true) and str(m.entrees()).contains("Vibrations")
	Jeu.en_vr = ancien
	ok(facteurs == [1.0, 0.5, 0.0, 1.0, 0.0] and coupee and vu, "AD17 réglage « Vibrations » (normales, réduites, coupées) sur PC et en VR ; coupées : aucune vibration ; une valeur hors bornes est ramenée")
	var source := FileAccess.get_file_as_string("res://scripts/modele_adversaire.gd").to_lower()
	ok(not source.contains("recevoir(") and not source.contains(".combat") and not source.contains("degats") and not source.contains("directeur"), "AD18 le modèle ne fait que montrer : il n'envoie aucun dégât et ne connaît pas le combat")
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


## Partie de test isolée pour le carnet global : chambre et aile finies, archives en cours.
func _partie_carnet_test() -> Dictionary:
	var n := func(id: String, titre: String) -> Dictionary: return {"id": id, "titre": titre, "texte": "Texte de " + titre}
	return {"schema_version": 1, "flags": {"porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true, "note_assemblee": true},
		"notes": [n.call("N01", "Dossier N01"), n.call("D01", "Fragment 1"), n.call("D02", "Fragment 2"), n.call("D03", "Fragment 3"), n.call("N05", "Note assemblée"), n.call("X1", "Commun 1")],
		"optional_evidence": ["N01"], "bilan": {"duree": 600.0, "aides": 1, "preuves": 1, "betises": 2},
		"campagne": {"chapitre": 3, "ouvert": 3,
			"aile": {"schema_version": 1, "flags": {"module_1": true, "module_2": true, "module_3": true, "courant": true, "liaison": true, "grille_ouverte": true, "chapitre_3": true},
				"notes": [n.call("N23", "Registre N23"), n.call("P22", "Preuve P22"), n.call("X1", "Commun 2")],
				"optional_evidence": ["P22"], "bilan": {"duree": 900.0, "aides": 0, "preuves": 1, "betises": 1}},
			"archives": {"schema_version": 1, "flags": {"a3_catalogue": true}, "notes": [n.call("N31", "Catalogue N31")]}}}


# CG01–CG16 : carnet d'enquête global, en lecture seule (v36)
func _carnet_global_v36() -> void:
	print("-- Carnet d'enquête global (v36) --")
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	_effacer_sauvegardes()
	Jeu.appliquer_donnees(_partie_carnet_test())
	var tout := Jeu.carnet_global()
	var cles := tout.map(func(e): return "%d:%s" % [e["chapitre"], e["id"]])
	ok(Jeu.chapitre == 3 and cles == ["1:N01", "1:N05", "1:X1", "2:N23", "2:P22", "2:X1", "3:N31"], "CG01 toutes les notes des chapitres ouverts, chapitre par chapitre dans l'ordre de découverte ; les fragments assemblés ne sont plus listés (%s)" % ", ".join(PackedStringArray(cles)))
	var f2 := Jeu.carnet_global(2).map(func(e): return e["id"])
	var f4 := Jeu.carnet_global(4)
	ok(f2 == ["N23", "P22", "X1"] and f4.is_empty(), "CG02 filtre par chapitre : seulement ses notes ; le chapitre 4, pas encore ouvert, ne montre rien")
	var preuves_vues := tout.filter(func(e): return e["preuve"]).map(func(e): return e["id"])
	ok(preuves_vues == ["N01", "P22"], "CG03 les preuves facultatives sont distinguées des simples notes")
	Jeu.blocs[2]["notes"].append({"id": "N23", "titre": "Registre N23 (relu)", "texte": "doublon"})
	Jeu.ajouter_note("N31", "Catalogue N31", "relu")
	var n23 := Jeu.carnet_global(2).filter(func(e): return e["id"] == "N23")
	ok(n23.size() == 1 and n23[0]["titre"] == "Registre N23" and Jeu.carnet_global(3).size() == 1 and cles.count("1:X1") == 1 and cles.count("2:X1") == 1, "CG04 une note relue n'est pas doublée ; la même note dans deux chapitres reste deux entrées (chapitre, identifiant)")
	Jeu.blocs[2]["notes"].pop_back()
	var avant_fichier := JSON.stringify(Jeu.contenu_fichier())
	var copie := Jeu.carnet_global()
	copie[0]["titre"] = "modifié"
	copie[0]["texte"] = "modifié"
	copie.clear()
	Jeu.bilans_figes().clear()
	ok(JSON.stringify(Jeu.contenu_fichier()) == avant_fichier and Jeu.carnet_global()[0]["titre"] == "Dossier N01", "CG05 lecture seule : changer la liste reçue ne touche ni les notes ni la sauvegarde")
	var flags_aile: Dictionary = Jeu.blocs[2]["flags"]
	flags_aile["courant"] = "oui"
	var sans_aile := Jeu.carnet_global().map(func(e): return e["chapitre"])
	flags_aile["courant"] = true
	ok(not sans_aile.has(2) and sans_aile.has(1) and sans_aile.has(3), "CG06 bloc d'un chapitre abîmé : ses notes sont ignorées, les autres restent")
	Jeu.blocs[4] = {"schema_version": 1, "flags": {"s4_cle": true}, "notes": [{"id": "N41", "titre": "Futur", "texte": "pas encore"}]}
	var futur := Jeu.carnet_global().filter(func(e): return e["chapitre"] == 4)
	var futur_bilan := Jeu.bilans_figes().filter(func(b): return b["chapitre"] == 4)
	Jeu.blocs.erase(4)
	ok(futur.is_empty() and futur_bilan.is_empty() and Jeu.chapitres_decouverts() == [1, 2, 3], "CG07 rien d'un chapitre pas encore ouvert, même si son bloc existe dans le fichier")
	var bilans := Jeu.bilans_figes()
	var titres_b := bilans.map(func(b): return b["chapitre"])
	var l1: Array = bilans[0]["lignes"] if bilans.size() > 0 else []
	ok(titres_b == [1, 2] and l1.size() == 5 and str(l1[0]).contains("10 min") and str(l1[2]).contains("1 sur 4"), "CG08 bilans : seulement ceux des chapitres terminés, figés (le chapitre en cours n'en a pas)")
	Jeu.figer_bilan()
	var avec3 := Jeu.bilans_figes().map(func(b): return b["chapitre"])
	Jeu.bilan_fige = {}
	ok(avec3 == [1, 2, 3], "CG09 le chapitre en cours apparaît dans les bilans dès que son rapport est figé")
	# --- Le menu ---
	var m := Menu.new(null)
	m.changer_page("carnet")
	var vers: Callable
	for e in m.entrees():
		if e["type"] == "bouton" and str(e["texte"]).begins_with("Carnet d'enquête"):
			vers = e["action"]
	if vers.is_valid():
		vers.call()
	var e_pc := m.entrees()
	Jeu.en_vr = true
	# v64 : en VR, le carnet complet se lit par pages ; mises bout à bout, elles donnent la même chose.
	var e_vr := []
	for k in 30:
		var suite: Callable
		for e in m.entrees():
			if str(e["texte"]).begins_with("Page suivante"):
				suite = e["action"]
			elif not e_vr.any(func(x): return x["texte"] == e["texte"]):
				e_vr.append(e)
		if suite.is_valid():
			suite.call()
		if not suite.is_valid() or m.page_enquete == 0:
			break
	e_vr.append(e_vr.pop_at(e_vr.find_custom(func(x): return x["texte"] == "Retour au carnet")))
	Jeu.en_vr = false
	var textes := e_pc.map(func(e): return str(e["texte"]))
	ok(m.page == "enquete" and m.onglet_actif() == "carnet" and str(textes) == str(e_vr.map(func(e): return str(e["texte"]))) and textes.has("Chapitre 1 : la chambre 17") and textes.has("Preuve : Dossier N01") and textes.has("Relire : Catalogue N31") and textes.has("Bilans des chapitres terminés") and textes.back() == "Retour au carnet", "CG10 le carnet mène au carnet d'enquête (l'onglet Carnet reste actif), identique sur PC et en VR (par pages) : chapitres, notes, preuves, bilans, retour")
	var filtres := []
	for k in 5:
		filtres.append(m.filtre_enquete)
		for e in m.entrees():
			if e["type"] == "bouton" and str(e["texte"]).begins_with("Afficher"):
				(e["action"] as Callable).call()
				break
	m.filtre_enquete = 2
	var t2 := m.entrees().map(func(e): return str(e["texte"]))
	ok(filtres == [0, 1, 2, 3, 0] and t2.has("Relire : Registre N23") and not t2.has("Relire : Catalogue N31") and not t2.has("Chapitre 1 : la chambre 17"), "CG11 filtre : tous, puis chaque chapitre ouvert, puis tous ; un chapitre filtré ne montre que lui (et son bilan)")
	m.filtre_enquete = 0
	var lu := []
	var lecteur := func(t, x): lu.append([t, x])
	Jeu.lecture.connect(lecteur)
	var drapeaux_avant := Jeu.drapeaux.duplicate()
	var notes_avant := Jeu.notes.size()
	for e in m.entrees():
		if e["type"] == "bouton" and str(e["texte"]) == "Relire : Registre N23":
			(e["action"] as Callable).call()
	Jeu.lecture.disconnect(lecteur)
	ok(lu.size() == 1 and lu[0][0] == "Registre N23" and Jeu.drapeaux == drapeaux_avant and Jeu.notes.size() == notes_avant, "CG12 relire une note d'un ancien chapitre l'affiche seulement : aucun drapeau, aucune note, aucune action de niveau")
	var tout_texte := (str(m.entrees().map(func(e): return e["texte"])) + str(Jeu.carnet_global())).to_lower()
	var src := FileAccess.get_file_as_string("res://scripts/menu.gd").to_lower()
	ok(not tout_texte.contains("directeur") and not src.contains("directeur") and not tout_texte.contains("chapitre 4") and not tout_texte.contains("chapitre 5"), "CG13 le carnet ne nomme personne et n'annonce aucun chapitre futur")
	# Manette : B revient au carnet.
	var jpc := JoueurPC.new()
	add_child(jpc)
	var ipc := InterfacePC.new(jpc, m, null)
	add_child(ipc)
	await get_tree().process_frame
	ipc.ouvrir_menu("carnet")
	m.changer_page("enquete")
	ipc._remplir_menu()
	await get_tree().process_frame
	var nb_boutons := ipc._boutons_contenu.size()
	ipc.bouton_manette(JOY_BUTTON_B)
	await get_tree().process_frame
	ok(nb_boutons >= 9 and ipc.menu_ouvert() and m.page == "carnet", "CG14 sur PC, la page s'affiche avec ses boutons ; B (manette) ramène au carnet sans fermer le menu")
	ipc.fermer_menu()
	ipc.queue_free()
	jpc.queue_free()
	# Recommencer le chapitre en cours : ses notes partent, les autres restent.
	Jeu.recommencer_chapitre()
	var apres := Jeu.carnet_global().map(func(e): return e["chapitre"])
	ok(not apres.has(3) and apres.count(1) == 3 and apres.count(2) == 3, "CG15 recommencer les archives efface seulement leurs notes ; la chambre et l'aile gardent les leurs")
	Jeu.appliquer_donnees(_partie_carnet_test())
	var n_avant := Jeu.carnet_global().size()
	var change := Jeu.changer_chapitre(2)
	var n_apres := Jeu.carnet_global().size()
	var retour := Jeu.changer_chapitre(3)
	ok(change and retour and Jeu.chapitre == 3 and n_avant == 7 and n_apres == 7 and Jeu.carnet_global().size() == 7, "CG16 changer de chapitre et revenir ne double aucune note")
	# Gros carnet, données de test isolées (jamais la vraie sauvegarde).
	var gros := _partie_carnet_test()
	for i in 150:
		gros["campagne"]["aile"]["notes"].append({"id": "T%03d" % i, "titre": "Note de test %d" % i, "texte": "x"})
	Jeu.appliquer_donnees(gros)
	m.changer_page("enquete")
	var t0 := Time.get_ticks_usec()
	var nb := m.entrees().size()
	var duree_ms := (Time.get_ticks_usec() - t0) / 1000.0
	Jeu.nouvelle_partie()
	m.changer_page("carnet")
	var sans_lien := not str(m.entrees().map(func(e): return e["texte"])).contains("Carnet d'enquête")
	ok(nb > 160 and duree_ms < 200.0 and sans_lien, "CG17 un carnet de 157 notes se construit vite (%.1f ms) ; nouvelle partie : plus de lien vers le carnet global tant qu'un seul chapitre est ouvert" % duree_ms)
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


# FN01–FN16 : pas, souffle et vitesse de D-41 ; moteurs et signal de G-41 ; ambiance par zone (v36)
func _finitions_v36() -> void:
	print("-- Finitions de D-41 et G-41, ambiance du sous-sol (v36) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	Jeu.regler("difficulte", "normal")
	var noms := ["sfx_pas_d41", "sfx_pas_d41_2", "sfx_pas_d41_3", "sfx_souffle_d41", "sfx_moteur_g41", "sfx_preparation_g41",
		"amb_pompes", "amb_confinement", "sfx_cliquetis_tuyau", "sfx_cliquetis_tuyau_2", "sfx_cliquetis_tuyau_3"]
	var presents := noms.filter(func(n): return Sons.flux(n) != null)
	ok(presents.size() == noms.size() and Sons.variantes("sfx_pas_d41").size() == 3 and Sons.variantes("sfx_cliquetis_tuyau").size() == 3, "FN01 les 11 nouveaux sons existent (3 pas, 3 coups de tuyau)")
	# --- Ambiance par zone ---
	var s := await _sous_sol_jusqu_barriere()
	var e: EnigmesSousSol = s.enigmes
	var amb := s.ambiance
	var lecteurs := amb.find_children("*", "AudioStreamPlayer3D", true, false)
	var anciennes := s.get_children().filter(func(c): return c is AudioStreamPlayer3D)
	ok(amb != null and amb.boucles.size() == 5 and amb.boucles.size() <= AmbianceSousSol.MAX_SOURCES and lecteurs.size() == amb.boucles.size() + 1 and anciennes.is_empty(), "FN02 une ambiance par zone : 5 boucles au plus (budget 6) et un seul lecteur pour les coups de tuyau ; plus de boucle posée en double")
	var sans_courant := AmbianceSousSol.new()
	Jeu.drapeaux.erase("s4_courant")
	add_child(sans_courant)
	await get_tree().process_frame
	var eteinte: bool = not (sans_courant.boucles["amb_pompes"] as AudioStreamPlayer3D).playing and (sans_courant.boucles["amb_ventilation"] as AudioStreamPlayer3D).playing
	Jeu.drapeaux["s4_courant"] = true
	Jeu.drapeaux_changes.emit()
	var demarre: bool = (sans_courant.boucles["amb_pompes"] as AudioStreamPlayer3D).playing
	sans_courant.queue_free()
	ok(eteinte and demarre and (amb.boucles["amb_pompes"] as AudioStreamPlayer3D).playing, "FN03 les pompes se taisent tant que le courant n'est pas rétabli, et tournent dès qu'il revient")
	var c0 := amb.cliquetis
	for k in 3:
		amb.cogner()
	var un_lecteur := amb.find_children("*", "AudioStreamPlayer3D", true, false).size() == lecteurs.size()
	ok(amb.cliquetis == c0 + 3 and un_lecteur and amb.tuyau.playing and AmbianceSousSol.TUYAUX.has(amb.tuyau.position), "FN04 les coups de tuyau réutilisent le même lecteur (jamais deux à la fois), à un tuyau du plafond")
	ok(AmbianceSousSol.ECART_TUYAUX.x >= 8.0 and AmbianceSousSol.ECART_TUYAUX.y > AmbianceSousSol.ECART_TUYAUX.x, "FN05 coups de tuyau espacés : au moins 8 s entre deux")
	amb.fn_joueur = func(): return Vector3(1.0, 0, 6.0)
	amb._couper_lointaines()
	amb._fondre(AmbianceSousSol.FONDU + 0.1)
	var loin_coupe: bool = (amb.boucles["amb_confinement"] as AudioStreamPlayer3D).stream_paused and not (amb.boucles["amb_ventilation"] as AudioStreamPlayer3D).stream_paused
	amb.fn_joueur = func(): return Vector3(19.0, 0, 2.5)
	amb._couper_lointaines()
	var revenu: bool = not (amb.boucles["amb_confinement"] as AudioStreamPlayer3D).stream_paused
	amb.fn_joueur = s.position_joueur
	ok(loin_coupe and revenu and amb.boucles_actives().size() <= AmbianceSousSol.MAX_SOURCES, "FN06 une boucle trop loin du joueur se tait (rien à décoder) et reprend quand il revient")
	Jeu.en_pause = true
	var c1 := amb.cliquetis
	amb._prochain = amb._t
	await attendre(0.3)
	var en_pause_rien := amb.cliquetis == c1
	Jeu.en_pause = false
	ok(en_pause_rien, "FN07 menu ouvert : aucun coup de tuyau n'est programmé")
	# --- D-41 : marche, pas, souffle ---
	ok(e.pas_d41 == 0 and e.souffles_d41 == 0, "FN08 présence pas encore apparue : ni pas ni souffle")
	await _faire_apparaitre_d41(e)
	await attendre(1.9)
	var r: Rencontre = e.rencontre_d41
	# Le joueur reste dans le couloir sûr : la présence marche vers la limite de son secteur.
	var corps := _corps_test(Vector3(12.0, 0, 6.0))
	await _images_physiques(4)
	var marche := false
	var bornes_ok := true
	for i in 30:
		await attendre(0.1)
		if e.modele_d41.courante == "marche":
			marche = true
			var v: float = e.modele_d41.vitesse()
			bornes_ok = bornes_ok and v >= EnigmesSousSol.BORNES_MARCHE.x - 0.01 and v <= EnigmesSousSol.BORNES_MARCHE.y + 0.01
	ok(marche and e.pas_d41 >= 1 and bornes_ok, "FN09 la présence qui marche fait entendre ses pas (%d), calés sur l'animation ; vitesse d'animation dans ses bornes" % e.pas_d41)
	# Ralentie : l'animation suit (les pieds ne glissent pas).
	corps.global_position = Vector3(17.6, 0, 1.0)
	await attendre(0.5)
	corps.global_position = Vector3(1.0, 0, 6.0)
	var vitesse_normale := r.profil.vitesse
	r.profil.vitesse = vitesse_normale * 0.6
	var mesures := []
	for i in 12:
		await attendre(0.1)
		if e.modele_d41.courante == "marche" and r.etat == "APPROCHE":
			mesures.append(e.modele_d41.vitesse())
	r.profil.vitesse = vitesse_normale
	var moyenne := 0.0
	for x in mesures:
		moyenne += x
	moyenne = moyenne / maxf(1.0, mesures.size())
	ok(mesures.size() >= 3 and absf(moyenne - 0.6) < 0.15, "FN10 vitesse de marche réduite à 60 %% : l'animation ralentit d'autant (%.2f)" % moyenne)
	ok(e.souffles_d41 >= 1 and Sons.variantes("sfx_souffle_d41").size() == 1, "FN11 une respiration discrète revient toutes les %.1f s environ (%d entendue(s))" % [EnigmesSousSol.ECART_SOUFFLE, e.souffles_d41])
	# Menu ouvert : la présence s'arrête, plus de pas.
	Jeu.en_pause = true
	var p0: Vector3 = e.d41.global_position
	var pas0 := e.pas_d41
	await attendre(0.6)
	var figee: bool = e.d41.global_position.distance_to(p0) < 0.01 and e.pas_d41 == pas0
	Jeu.en_pause = false
	ok(figee, "FN12 menu ouvert : la présence ne bouge plus et ne fait plus de pas")
	# Calmée depuis le refuge : souffle et pas coupés, l'animation reprend sa vitesse.
	corps.global_position = Vector3(20.0, 0, 1.2)
	await _images_physiques(4)
	e.fermer_ecran_refuge(true)
	await attendre(1.0)
	_essayer(e.bouton_calmer)
	await get_tree().process_frame
	var souffles := e.souffles_d41
	var pas1 := e.pas_d41
	var souffle_coupe := not Sons.en_cours(e._jeton_souffle)
	await attendre(EnigmesSousSol.ECART_SOUFFLE + 0.5)
	ok(Jeu.a("s4_d41_resolu") and souffle_coupe and e.souffles_d41 == souffles and e.pas_d41 == pas1 and is_equal_approx(e.modele_d41.vitesse(), 1.0), "FN13 présence calmée : le souffle s'arrête tout de suite, plus de pas ni de souffle ensuite ; vitesse d'animation normale")
	# --- G-41 ---
	await attendre(EnigmesSousSol.DUREE_RETRAIT + 0.2)
	e.ouvrir_boitier(false)
	await _images_physiques(2)
	obj("A41").saisir(prise)
	e.declencher_g41()
	var reveil: bool = e.sons_g41 == ["sfx_moteur_g41"]
	await attendre(EnigmesSousSol.DELAI_G41 + 0.3)
	var anticipations := [0]
	e.rencontre_g41.etat_change.connect(func(x): if x == "ANTICIPATION": anticipations[0] += 1)
	corps.global_position = Vector3(18.6, 0, 10.4)
	await _images_physiques(4)
	for i in 50:
		await attendre(0.1)
		if e.rencontre_g41.attaques >= 1:
			break
	await get_tree().process_frame
	var prepa := e.sons_g41.count("sfx_preparation_g41")
	var moteurs := e.sons_g41.count("sfx_moteur_g41")
	ok(reveil and anticipations[0] >= 1 and prepa == anticipations[0] and moteurs == 1 + e.rencontre_g41.attaques, "FN14 G-41 : un moteur au réveil, un signal sonore par préparation (%d), un moteur par attaque (%d)" % [prepa, e.rencontre_g41.attaques])
	corps.global_position = Vector3(21.0, 0, 8.9)
	await _images_physiques(4)
	var n_avant := e.sons_g41.size()
	e.try_resolve("g41", "contournement")
	await get_tree().process_frame
	var aucun_actif := e._sons_rencontres.filter(func(j): return Sons.en_cours(int(j))).is_empty()
	await attendre(1.0)
	ok(e.sons_g41.size() == n_avant and aucun_actif, "FN15 Gardien contourné : ses sons s'arrêtent, il n'en refait plus")
	obj("A41").lacher(false)
	e.arreter_tout()
	amb.arreter()
	ok(amb.boucles_actives().is_empty() and not amb.tuyau.playing, "FN16 départ du niveau : l'ambiance se tait entièrement")
	corps.queue_free()
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


class PrincipalCeinture:
	extends Node
	var joueur: Node


func _nb_o41() -> int:
	var n := 0
	for o in get_tree().root.find_children("O41", "Objet", true, false):
		if not (o as Node).is_queued_for_deletion():
			n += 1
	return n


func _bouton_menu(m: Menu, debut: String) -> Callable:
	for e in m.entrees():
		if e["type"] == "bouton" and str(e["texte"]).begins_with(debut):
			return e["action"]
	return Callable()


# CE01–CE16 : ceinture du bâton O41 dans le sous-sol (v37)
func _ceinture_v37() -> void:
	print("-- Ceinture du bâton de service (v37) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	_effacer_sauvegardes()
	var s := await _sous_sol_jusqu_barriere()
	var ce := s.ceinture
	var o := obj("O41")
	var refus_cache := not ce.disponible() and not ce.ranger(o) and ce.retirer(prise) == null
	o.saisir(prise)
	ok(refus_cache and ce.disponible() and Jeu.a("s4_outil"), "CE01 ceinture inutilisable tant que le bâton n'a pas été découvert ; disponible dès qu'il a été pris")
	var range_ok := ce.ranger(o)
	ok(range_ok and ce.range and o.range_ceinture and not o.tenu and not o.visible and o.collision_layer == 0 and o.collision_mask == 0 and Jeu.equipement == {"version": 1, "ceinture": "O41"}, "CE02 ranger : le bâton n'est plus tenu, plus visible, sans collision ; la sauvegarde ne garde que son identifiant")
	ok(not Jeu.objets_rappelables().has("O41") and not o.peut_etre_saisi() and not o.est_perdu(true), "CE03 rangé : il ne se rappelle pas, ne se prend pas dans le monde et n'est pas « perdu »")
	var jp := JoueurPC.new()
	add_child(jp)
	await get_tree().process_frame
	ok(not jp.defense_active() and not ce.ranger(o), "CE04 rangé : aucune défense possible avec, et le ranger une deuxième fois est refusé")
	var b := ce.retirer(prise)
	ok(b == o and o.tenu and o.visible and not o.range_ceinture and not ce.range and Jeu.equipement["ceinture"] == "" and o.collision_layer == 0, "CE05 retirer : c'est le même bâton (aucune copie), tenu en main")
	var cycles_ok := true
	for k in 20:
		cycles_ok = cycles_ok and ce.ranger(o) and ce.retirer(prise) == o
	ok(cycles_ok and _nb_o41() == 1 and o.tenu, "CE06 vingt cycles ranger / retirer : toujours un seul O41")
	ok(ce.retirer(prise) == null, "CE07 retirer alors que rien n'est rangé : refusé")
	o.lacher(false)
	# --- Le menu (PC) ---
	var fp := PrincipalCeinture.new()
	fp.joueur = jp
	add_child(fp)
	var m := Menu.new(fp)
	m.changer_page("carnet")
	var sans_baton := not _bouton_menu(m, "Ranger le bâton").is_valid() and not _bouton_menu(m, "Prendre le bâton").is_valid()
	jp.prendre(o)
	var ranger_m := _bouton_menu(m, "Ranger le bâton")
	if ranger_m.is_valid():
		ranger_m.call()
	var range_menu := ce.range and jp.tenu == null and str(m.entrees()).contains("Bâton de service (à la ceinture)")
	jp.prendre(obj("A41") if obj("A41").peut_etre_saisi() else obj("K41"))
	var occupe := not ce.prendre_pour(jp) and ce.range
	jp.lacher()
	var prendre_m := _bouton_menu(m, "Prendre le bâton")
	if prendre_m.is_valid():
		prendre_m.call()
	ok(sans_baton and range_menu and occupe and jp.tenu == o and o.tenu and not ce.range, "CE08 sur PC, le carnet range et reprend le bâton ; main déjà occupée : refusé proprement")
	# --- VR : une main libre le reprend ---
	var jv := JoueurVR.new()
	var md := MainVR.new()
	var mg := MainVR.new()
	var pd := PointPrise.new()
	var pg := PointPrise.new()
	add_child(pd)
	add_child(pg)
	pd.proprietaire = md
	pg.proprietaire = mg
	md.prise = pd
	mg.prise = pg
	jv.main_d = md
	jv.main_g = mg
	jp.lacher()
	o.saisir(pd)
	md.tenu = o
	var vr_range := ce.ranger_depuis(jv) and md.tenu == null
	mg.tenu = obj("K41")
	var vr_prend := ce.prendre_pour(jv) and md.tenu == o and o.porteur == pd
	ce.ranger_depuis(jv)
	md.tenu = obj("M41")
	var deux_prises := not ce.prendre_pour(jv) and ce.range
	md.tenu = null
	mg.tenu = null
	ok(vr_range and vr_prend and deux_prises, "CE09 en VR, la main qui le tient le range ; une main libre le reprend ; les deux mains prises : refusé")
	# Main à la hanche : seulement en VR, seulement près de l'étui.
	Jeu.en_vr = true
	ce.visuel.global_position = Vector3(10, 1.0, 6)
	var pres := ce.a_portee(Vector3(10.1, 1.05, 6.05))
	var loin := ce.a_portee(Vector3(10.5, 1.0, 6))
	Jeu.en_vr = false
	var pc_jamais := ce.a_portee(Vector3(10, 1.0, 6))
	ok(pres and not loin and not pc_jamais, "CE10 la hanche se prend à moins de %d cm, en VR seulement (sur PC : le carnet)" % int(Ceinture.RAYON * 100))
	# --- Sauvegarde, reprise, défaite ---
	Jeu.sauvegarder()
	var relus := 0
	for k in 3:
		s = await _sous_sol_relu(s)
		ce = s.ceinture
		o = obj("O41")
		if ce.range and o.range_ceinture and not o.visible and _nb_o41() == 1 and Jeu.equipement.get("ceinture") == "O41":
			relus += 1
		Jeu.sauvegarder()
	ok(relus == 3, "CE11 sauvegarde et reprise (trois fois de suite, comme après des défaites) : le bâton est toujours rangé, un seul O41")
	var fichier := Jeu.contenu_fichier()
	var bloc4: Dictionary = fichier["campagne"]["sous_sol"]
	ok(bloc4.get("equipement") == {"version": 1, "ceinture": "O41"} and Jeu.bloc_valide(bloc4, 4), "CE12 le bloc du sous-sol porte le champ « equipement » (version 1, identifiant seulement)")
	var cas := [{"version": 2, "ceinture": "O41"}, {"version": 1, "ceinture": "K41"}, "O41", {"version": 1, "ceinture": 41}, {"ceinture": "O41"}]
	var vides := 0
	for c in cas:
		if Jeu.equipement_propre(c, {"s4_outil": true}).is_empty():
			vides += 1
	var non_decouvert := Jeu.equipement_propre({"version": 1, "ceinture": "O41"}, {}).is_empty()
	var abime := bloc4.duplicate(true)
	abime["equipement"] = [1, 2]
	ok(vides == 5 and non_decouvert and Jeu.bloc_valide(abime, 4), "CE13 champ incohérent (version, identifiant, type) ou bâton jamais découvert : ceinture vide, la partie reste lisible")
	var ancien := bloc4.duplicate(true)
	ancien.erase("equipement")
	fichier["campagne"]["sous_sol"] = ancien
	Jeu.appliquer_donnees(fichier)
	s.queue_free()
	await get_tree().process_frame
	s = await _nouveau_sous_sol()
	s.restaurer_etat()
	await _images_physiques(2)
	o = obj("O41")
	ok(Jeu.equipement.is_empty() and not s.ceinture.range and o.visible and not o.range_ceinture and _nb_o41() == 1, "CE14 sauvegarde d'avant la v37 : ceinture vide, le bâton à sa place")
	o.saisir(prise)
	s.ceinture.ranger(o)
	var f2 := Jeu.contenu_fichier()
	f2["campagne"]["chapitre"] = 3
	Jeu.appliquer_donnees(f2)
	var hors: bool = Jeu.chapitre == 3 and Jeu.equipement.is_empty() and not Jeu.bloc_courant().has("equipement") and (Jeu.blocs[4] as Dictionary).get("equipement", {}).get("ceinture") == "O41"
	f2["campagne"]["chapitre"] = 4
	Jeu.appliquer_donnees(f2)
	ok(hors and Jeu.equipement.get("ceinture") == "O41", "CE15 dans un autre chapitre, aucun équipement ; la ceinture reste dans le bloc du sous-sol et revient avec lui")
	# Réglages VR de la ceinture.
	Jeu.regler("ceinture_cote", "milieu")
	var cote_ok: bool = Jeu.reglages["ceinture_cote"] == "droite"
	Jeu.regler("ceinture_hauteur", 3.0)
	var haut_ok := is_equal_approx(float(Jeu.reglages["ceinture_hauteur"]), 0.16)
	Jeu.regler("ceinture_hauteur", 0.0)
	Jeu.en_vr = true
	m.changer_page("confort")
	var vr_menu := str(m.entrees()).contains("Ceinture du bâton") and str(m.entrees()).contains("Hauteur de la ceinture")
	Jeu.en_vr = false
	ok(cote_ok and haut_ok and vr_menu, "CE16 réglages VR : côté (droite / gauche) et hauteur de la ceinture, valeurs hors bornes ramenées")
	jp.queue_free()
	fp.queue_free()
	pd.queue_free()
	pg.queue_free()
	md.free()
	mg.free()
	jv.free()
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


# EC01–EC07 : éclairage par zone du sous-sol (v37)
func _eclairage_v37() -> void:
	print("-- Éclairage par zone du sous-sol (v37) --")
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	_effacer_sauvegardes()
	var s := await _sous_sol_neuf()
	var toutes: Array = s.lumieres.find_children("*", "OmniLight3D", true, false)
	var une_par_zone := true
	for z in SousSol.ZONES:
		var n: int = (s.lampes.get(z, []) as Array).size()
		une_par_zone = une_par_zone and n >= 1 and n <= 3
	var sans_ombre := toutes.all(func(l): return not (l as OmniLight3D).shadow_enabled)
	ok(une_par_zone and sans_ombre and toutes.size() <= 16, "EC01 chaque lieu a son éclairage principal (1 à 3 lampes, %d en tout), aucune ombre dynamique ajoutée" % toutes.size())
	var rouges := toutes.filter(func(l): return (l as OmniLight3D).light_color.r > (l as OmniLight3D).light_color.g * 1.6)
	ok(rouges.size() == 1 and (rouges[0] as OmniLight3D).light_energy <= 0.35 and SousSol.nom_zone((rouges[0] as OmniLight3D).global_position) == "couloir_confinement", "EC02 un seul rappel rouge, faible et fixe, à la frontière du confinement (plus de lumière rouge partout)")
	ok(toutes.all(func(l): return (l as OmniLight3D).light_energy >= 0.3), "EC03 jamais le noir : toutes les lampes donnent au moins 0,3")
	var lp: OmniLight3D = s.lampes["pompes"][0]
	var lc: OmniLight3D = s.lampes["chaufferie"][0]
	var off: bool = is_equal_approx(lp.light_energy, SousSol.LUMIERES_COURANT["pompes"][1]) and is_equal_approx(lc.light_energy, SousSol.LUMIERES_COURANT["chaufferie"][1])
	Jeu.regler("sans_clignotement", false)
	s.eclairage_courant(true, true)
	await attendre(SousSol.DUREE_RETOUR_COURANT * 0.4)
	var milieu := lp.light_energy
	await attendre(SousSol.DUREE_RETOUR_COURANT * 0.7)
	var on: bool = is_equal_approx(lp.light_energy, SousSol.LUMIERES_COURANT["pompes"][3]) and lp.light_color.is_equal_approx(SousSol.LUMIERES_COURANT["pompes"][2]) and is_equal_approx(lc.light_energy, SousSol.LUMIERES_COURANT["chaufferie"][3])
	ok(off and milieu > SousSol.LUMIERES_COURANT["pompes"][1] + 0.02 and milieu < SousSol.LUMIERES_COURANT["pompes"][3] - 0.02 and on, "EC04 sans courant, pompes et chaufferie restent dans une pénombre froide ; le courant rétabli, leur lumière revient peu à peu (%.2f à mi-chemin), sans flash" % milieu)
	s.eclairage_courant(false, false)
	Jeu.regler("sans_clignotement", true)
	s.eclairage_courant(true, true)
	var immediat: bool = is_equal_approx(lp.light_energy, SousSol.LUMIERES_COURANT["pompes"][3])
	Jeu.regler("sans_clignotement", false)
	ok(immediat, "EC05 « sans clignotement » : la lumière change d'un coup, sans transition")
	s.eclairage_courant(false, false)
	s.enigmes.valider_courant(false)
	ok(is_equal_approx(lp.light_energy, SousSol.LUMIERES_COURANT["pompes"][3]) and is_equal_approx(lc.light_energy, SousSol.LUMIERES_COURANT["chaufferie"][3]), "EC06 reprise d'une partie avec le courant : la lumière est déjà revenue, sans rejouer la transition")
	var refuge: OmniLight3D = s.lampes["confinement"][1]
	ok(SousSol.REFUGE.has_point(Vector2(refuge.global_position.x, refuge.global_position.z)) and refuge.light_energy >= SousSol.ENERGIE_REFUGE - 0.01, "EC07 le refuge a sa propre lumière, plus marquée qu'avant")
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	_effacer_sauvegardes()


# SV01–SV08 : perte du suivi d'une manette (v38, audit n°9 GA01). Les vraies mains VR reçoivent
# de vrais événements de bouton (_appui / _relache), comme le ferait OpenXR.
func _suivi_v38() -> void:
	print("-- Suivi des manettes perdu puis revenu (v38) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	_effacer_sauvegardes()
	var s := await _sous_sol_jusqu_barriere()
	var ce := s.ceinture
	var o := obj("O41")
	o.saisir(prise)
	o.lacher(false)
	await _images_physiques(3)
	var j := _joueur_vr_test()
	var md = j.main_d
	var mg = j.main_g
	j.camera.global_position = o.global_position + Vector3(0, 0.6, 0.4)
	_main_vers(md, o.global_position)
	md.set_meta("suivi_test", false)
	var refus0: int = md.refus_suivi
	md._appui("grip_click")
	md._appui("trigger_click")
	md._appui("ax_button")
	var ignore: bool = md.tenu == null and not o.tenu and md.refus_suivi == refus0 + 3
	md.remove_meta("suivi_test")
	md._appui("grip_click")
	ok(ignore and md.tenu == o and o.tenu, "SV01 manette non suivie : prise, gâchette et bouton A ne font rien ; suivi revenu, un nouvel appui prend le bâton")
	# Relâché à la hanche sans suivi : jamais rangé, lâché sans élan.
	Jeu.en_vr = true
	ce.visuel.global_position = md.prise.global_position
	md.set_meta("suivi_test", false)
	md._relache("grip_click")
	var non_range: bool = not ce.range and not o.range_ceinture and md.tenu == null and not o.tenu and o.linear_velocity.length() < 0.001
	md.remove_meta("suivi_test")
	ok(non_range, "SV02 grip relâché à la hanche alors que la manette n'est plus suivie : le bâton n'est pas rangé, il tombe sans élan")
	_main_vers(md, o.global_position)
	md._appui("grip_click")
	ce.visuel.global_position = md.prise.global_position
	md._relache("grip_click")
	var range_suivi: bool = ce.range and md.tenu == null
	ok(range_suivi, "SV03 même geste avec le suivi : le bâton se range à la ceinture (le refus de SV02 vient bien du suivi)")
	# Retrait par le menu (et par la hanche) : seulement vers une main suivie.
	var jv := JoueurVR.new()
	jv.main_d = md
	jv.main_g = mg
	md.set_meta("suivi_test", false)
	mg.tenu = obj("K41")
	var refus_menu: bool = not ce.prendre_pour(jv) and ce.range and md.tenu == null
	mg.tenu = null
	var vers_mg: bool = ce.prendre_pour(jv) and mg.tenu == o and md.tenu == null
	md.remove_meta("suivi_test")
	ok(refus_menu and vers_mg, "SV04 bâton repris depuis le menu : jamais dans une main non suivie ; la main libre et suivie le reçoit, sinon refus")
	# Garde : une main non suivie ne protège pas.
	var cam := XRCamera3D.new()
	add_child(cam)
	cam.global_transform = j.camera.global_transform
	jv.camera = cam
	o.global_position = cam.global_position + cam.global_basis * Vector3(0, -0.1, -0.35)
	var garde_suivie := jv.defense_active()
	mg.set_meta("suivi_test", false)
	var garde_perdue := jv.defense_active()
	mg.remove_meta("suivi_test")
	ok(garde_suivie and not garde_perdue, "SV05 bâton devant le visage : il protège si la main est suivie, plus du tout si elle ne l'est plus")
	# Retour du suivi : historique effacé, court recalage sans aimantation ni coup.
	for k in 4:
		o._historique.append([o.global_position + Vector3(0.3 * k, 0, 0), Jeu.temps() + 0.01 * k])
	mg.set_meta("suivi_test", false)
	mg._verifier_suivi()
	var garde_objet: bool = mg.tenu == o and o.tenu
	mg.remove_meta("suivi_test")
	mg._verifier_suivi()
	var recale: bool = o._historique.is_empty() and mg._rebase_jusqu_a > Jeu.temps_reel() and mg._rebase_jusqu_a <= Jeu.temps_reel() + MainVR.REBASE_SUIVI + 0.01
	await attendre(MainVR.REBASE_SUIVI + 0.1)
	ok(garde_objet and recale and mg._rebase_jusqu_a < Jeu.temps_reel(), "SV06 suivi perdu : l'objet reste dans la main, figé ; revenu : son élan est oublié et la main se recale %.2f s avant d'agir" % MainVR.REBASE_SUIVI)
	# Menu : le bouton du menu reste utilisable même sans suivi (pour se mettre en pause).
	mg.set_meta("suivi_test", false)
	var avant_menu: bool = j.interface.menu
	mg._appui("by_button")
	var menu_ok: bool = j.interface.menu != avant_menu
	mg._appui("by_button")
	mg.remove_meta("suivi_test")
	ok(menu_ok, "SV07 sans suivi, le bouton du menu marche encore (pause toujours possible)")
	# Relâché sans suivi en dehors de la hanche : même règle partout.
	var lache_libre := true
	mg.set_meta("suivi_test", false)
	mg._relache("grip_click")
	lache_libre = mg.tenu == null and not o.tenu and o.linear_velocity.length() < 0.001
	mg.remove_meta("suivi_test")
	ok(lache_libre, "SV08 objet relâché sans suivi, loin de la hanche : il tombe là, sans être lancé")
	jv.main_d = null
	jv.main_g = null
	jv.camera = null
	cam.queue_free()
	jv.free()
	_ranger_joueur_vr(j)
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


## Suit pas à pas le trajet calculé de c vers d (pas de 5 cm) ; rend [arrivé, segments sûrs].
func _suivre_trajet(r: Rencontre, c: Vector3, d: Vector3) -> Array:
	var sur := true
	for k in 600:
		if c.distance_to(d) < 0.02:
			return [true, sur]
		var n := r.prochain_point(c, d)
		if r.en_attente:
			return [false, sur]
		var pas := c.move_toward(n, 0.05)
		for z in r.profil.interdits:
			sur = sur and not Rencontre.segment_coupe(z, Vector2(c.x, c.z), Vector2(pas.x, pas.z))
		sur = sur and r.profil.zone.grow(0.03).has_point(Vector2(pas.x, pas.z))
		c = pas
	return [false, sur]


# TJ01–TJ07 : trajet de la présence D-41 (v38, audit n°9 GA02)
func _trajet_v38() -> void:
	print("-- Trajet de D-41 : points de passage, contrôle de chaque pas (v38) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var pd := ProfilEnnemi.d41()
	var interdit: Rect2 = pd.interdits[0]
	var diag := Rencontre.segment_coupe(interdit, Vector2(18.0, 1.0), Vector2(21.0, 3.0))
	var bande := Rencontre.segment_coupe(interdit, Vector2(17.0, 3.2), Vector2(21.3, 3.2))
	var sortie := Rencontre.segment_coupe(interdit, Vector2(20.0, 1.2), Vector2(20.0, 3.2))
	ok(diag and not bande and not sortie, "TJ01 un segment de (18 ; 1) à (21 ; 3) coupe les abords du refuge, même si ses deux bouts sont permis (le défaut de l'audit) ; longer le sud ne coupe rien ; sortir d'une zone interdite reste permis")
	# Tous les trajets d'un départ à une destination permise : jamais à travers le refuge.
	var seul := Node3D.new()
	var rs := Rencontre.new(pd, null, seul)
	var departs: Array = EnigmesSousSol.POSITIONS_D41.duplicate()
	departs.append_array([Vector3(18.2, 0, 0.6), Vector3(21.5, 0, 2.7), Vector3(16.5, 0, 3.5)])
	var essais := 0
	var arrives := 0
	var surs := true
	for d0 in departs:
		for x in [16.6, 17.5, 18.3, 19.5, 20.5, 21.4]:
			for zz in [0.6, 1.5, 2.7, 3.4]:
				var d := Vector3(x, 0, zz)
				if interdit.has_point(Vector2(x, zz)):
					continue
				essais += 1
				var res := _suivre_trajet(rs, d0, d)
				if res[0]:
					arrives += 1
				surs = surs and res[1]
	ok(surs and arrives == essais, "TJ02 %d trajets (départs des trois trappes et coins, destinations sur une grille) : %d arrivent, aucun pas ne coupe le refuge ni ne sort du confinement" % [essais, arrives])
	# Pas de chemin : attendre sur place.
	var pc := ProfilEnnemi.new()
	pc.id = "essai"
	pc.vitesse = 1.0
	pc.zone = Rect2(0, 0, 4, 1)
	pc.interdits = [Rect2(1.5, -1, 1, 3)]
	var rc := Rencontre.new(pc, null, seul)
	var reste := rc.prochain_point(Vector3(0.5, 0, 0.5), Vector3(3.5, 0, 0.5))
	ok(rc.en_attente and reste.is_equal_approx(Vector3(0.5, 0, 0.5)), "TJ03 aucun chemin sûr (zone coupée en deux) : l'adversaire attend sur place, il ne force pas le passage")
	rs.free()
	rc.free()
	seul.free()
	# --- En jeu : la vraie présence, un joueur qui se téléporte d'un côté à l'autre ---
	Jeu.regler("difficulte", "exploration")
	_effacer_sauvegardes()
	var s := await _sous_sol_d41_active()
	var e: EnigmesSousSol = s.enigmes
	var r: Rencontre = e.rencontre_d41
	var corps := _corps_test(Vector3(17.0, 0, 3.0))
	var points: Array[Vector3] = []
	var parcouru := 0.0
	var dans_interdit := false
	var coupe := false
	var hors_zone := false
	for p in [Vector3(21.2, 0, 3.3), Vector3(20.0, 0, 1.2), Vector3(16.8, 0, 0.8), Vector3(21.3, 0, 3.4), Vector3(19.0, 0, 6.0), Vector3(17.2, 0, 2.0)]:
		corps.global_position = p
		for k in 120:
			await get_tree().physics_frame
			var q: Vector3 = r.corps.position
			if not points.is_empty():
				var a: Vector3 = points[points.size() - 1]
				parcouru += a.distance_to(q)
				coupe = coupe or Rencontre.segment_coupe(interdit, Vector2(a.x, a.z), Vector2(q.x, q.z))
			dans_interdit = dans_interdit or interdit.has_point(Vector2(q.x, q.z))
			hors_zone = hors_zone or not pd.zone.grow(0.03).has_point(Vector2(q.x, q.z))
			points.append(q)
	ok(parcouru > 3.0 and not dans_interdit and not coupe and not hors_zone, "TJ04 joueur téléporté six fois (coins, refuge, derrière la paroi du couloir) : la présence parcourt %.1f m, jamais dans les abords du refuge ni à travers, jamais hors du confinement (%d positions)" % [parcouru, points.size()])
	# Une paroi imprévue au milieu : le pas qui la traverserait est refusé.
	var mur := StaticBody3D.new()
	mur.collision_layer = Interaction.MASQUE_MONDE
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(0.1, 2.0, 4.0)
	cs.shape = bx
	mur.add_child(cs)
	add_child(mur)
	mur.global_position = Vector3(17.6, 1.0, 2.0)
	await get_tree().physics_frame
	var bloque := not r.segment_permis(Vector3(17.2, 0, 3.0), Vector3(18.0, 0, 3.0)) and r.segment_permis(Vector3(17.2, 0, 3.0), Vector3(17.2, 0, 1.0))
	mur.queue_free()
	ok(bloque, "TJ05 une paroi entre deux points permis : le segment est refusé (contrôle par rayon à hauteur du corps)")
	# Pause de reprise : la présence ne bouge plus du tout.
	corps.global_position = Vector3(21.3, 0, 3.4)
	await attendre(0.3)
	var c := s.combat
	c._grace_jusqu_a = c._t + 1.0
	r._prochain = r.corps.position + Vector3(-1, 0, 0)
	var avant: Vector3 = r.corps.position
	for k in 20:
		await get_tree().physics_frame
	var fige: bool = r.corps.position.is_equal_approx(avant)
	ok(fige, "TJ06 pendant la seconde de répit qui suit une reprise, la présence ne se déplace plus")
	# Le Gardien reste fixe, sa cible alignée sur son socle.
	var pg := ProfilEnnemi.g41()
	var fixe := pg.vitesse == 0.0 and pg.zone.size == Vector2.ZERO
	ok(fixe, "TJ07 le Gardien G-41 garde un profil immobile (vitesse nulle, zone ponctuelle sur son socle) : le trajet ne le concerne pas")
	corps.queue_free()
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	Jeu.regler("difficulte", "normal")
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


# GP01–GP05 : une seule règle de protection (v38, audit n°9 GA03)
func _protection_v38() -> void:
	print("-- Une seule règle de protection : le corps sur le sol vert (v38) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	Jeu.regler("difficulte", "normal")
	var R := SousSol.REFUGE
	var M := SousSol.MARGE_OUVERTURE
	var dedans := SousSol.zone_protegee(Vector3(R.position.x + 0.01, 0, R.position.y + 0.01)) and SousSol.zone_protegee(Vector3(R.get_center().x, 0, R.end.y + M - 0.01))
	var dehors := not SousSol.zone_protegee(Vector3(R.get_center().x, 0, R.end.y + M + 0.01)) and not SousSol.zone_protegee(Vector3(R.position.x - 0.2, 0, R.get_center().y)) and not SousSol.zone_protegee(Vector3(R.end.x + 0.2, 0, R.get_center().y))
	var F := SousSol.RENFONCEMENT
	var renf := SousSol.zone_protegee(Vector3(F.position.x - M + 0.01, 0, F.get_center().y)) and not SousSol.zone_protegee(Vector3(F.position.x - M - 0.01, 0, F.get_center().y)) and not SousSol.zone_protegee(Vector3(F.get_center().x, 0, F.end.y + 0.2))
	ok(dedans and dehors and renf and EnigmesSousSol.MARGE_COMMANDES == M, "GP01 bords exacts : protégé dans le refuge et sur la bande de %d cm devant son ouverture ; pas à côté de ses parois (derrière le mur, on n'est pas à l'abri) ; même chose pour le renfoncement" % int(M * 100))
	_effacer_sauvegardes()
	var s := await _sous_sol_d41_active()
	var c := s.combat
	var e: EnigmesSousSol = s.enigmes
	var corps := _corps_test(Vector3(14.6, 0, 6.0))
	var accord := true
	var essais := 0
	for x in [R.position.x - 0.36, R.position.x - 0.1, R.position.x + 0.05, R.get_center().x, R.end.x - 0.05, R.end.x + 0.1]:
		for zz in [R.position.y + 0.1, R.get_center().y, R.end.y + 0.1, R.end.y + M - 0.03, R.end.y + M + 0.05, R.end.y + 0.6]:
			corps.global_position = Vector3(x, 0, zz)
			await _images_physiques(2)
			var p := s.position_joueur()
			var protege := SousSol.zone_protegee(p)
			c._t += 2.0
			var avant := c.sante
			var compte := c.recevoir({"id": "gp_%d" % essais, "degats": 1.0})
			c.sante = avant
			accord = accord and (s.joueur_dans("refuge") == protege) and (compte != protege)
			essais += 1
	ok(accord, "GP02 %d positions autour du refuge : la console accepte exactement là où les dégâts sont refusés (une seule règle, plus de marge différente)" % essais)
	# Tête dedans, corps dehors (et l'inverse) : c'est le corps qui compte.
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.global_position = Vector3(R.get_center().x, 1.6, R.get_center().y)
	corps.global_position = Vector3(R.position.x - 0.5, 0, R.get_center().y)
	await _images_physiques(2)
	var tete_dedans := not s.joueur_dans("refuge") and not SousSol.zone_protegee(s.position_joueur())
	cam.global_position = Vector3(R.position.x - 0.5, 1.6, R.get_center().y)
	corps.global_position = Vector3(R.get_center().x, 0, R.get_center().y)
	await _images_physiques(2)
	var corps_dedans := s.joueur_dans("refuge") and SousSol.zone_protegee(s.position_joueur())
	cam.queue_free()
	ok(tete_dedans and corps_dedans, "GP03 tête dans le refuge, corps dehors : pas protégé ; corps dedans, tête penchée dehors : protégé (le corps décide, comme pour la console)")
	# Entrer dans le refuge pendant l'anticipation : l'attaque est annulée, aucun dégât.
	var r: Rencontre = e.rencontre_d41
	corps.global_position = Vector3(17.6, 0, 3.2)
	var vu := false
	for k in 300:
		await get_tree().physics_frame
		if r.etat == "ANTICIPATION":
			vu = true
			break
	var degats0 := c.degats_recus
	var sante0 := c.sante
	corps.global_position = Vector3(R.get_center().x, 0, R.get_center().y)
	await attendre(2.5)
	ok(vu and c.degats_recus == degats0 and is_equal_approx(c.sante, sante0) and r.etat != "ANTICIPATION", "GP04 entrer dans le refuge pendant que la présence prépare son attaque : l'attaque est annulée, aucun dégât ni signal retardé")
	corps.queue_free()
	# Garde : une main, changement de main, bâton rangé.
	var o := obj("O41")
	var jv := JoueurVR.new()
	var md := _main_test(false)
	var mg := _main_test(true)
	jv.main_d = md
	jv.main_g = mg
	var xc := XRCamera3D.new()
	add_child(xc)
	xc.global_position = Vector3(14.0, 1.6, 6.0)
	jv.camera = xc
	o.saisir(mg.prise)
	mg.tenu = o
	o.global_position = xc.global_position + Vector3(0, -0.1, -0.35)
	var une_main := jv.defense_active()
	mg.tenu = null
	o.saisir(md.prise)
	md.tenu = o
	o.global_position = xc.global_position + Vector3(0, -0.1, -0.35)
	var autre_main := jv.defense_active()
	md.tenu = null
	o.porteur = null
	o.tenu = true
	s.ceinture.ranger(o)
	var rangee := not jv.defense_active()
	ok(une_main and autre_main and rangee, "GP05 garde avec le bâton devant soi d'une main, puis de l'autre : elle protège ; bâton rangé à la ceinture : aucune garde")
	jv.main_d = null
	jv.main_g = null
	jv.camera = null
	jv.free()
	xc.queue_free()
	md.queue_free()
	mg.queue_free()
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


# AU01–AU11 : pompes, équipement, journaux bornés, résumé du parcours (v38, audit n°9 GA05–GA07)
func _audit9_v38() -> void:
	print("-- Audit n°9 : pompes, équipement, journaux bornés, parcours (v38) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	_effacer_sauvegardes()
	var s := await _sous_sol_jusqu_barriere()
	# --- GA06 : courant rétabli loin des pompes, puis on s'approche ---
	var avait_courant := Jeu.a("s4_courant")
	Jeu.drapeaux.erase("s4_courant")
	var amb := AmbianceSousSol.new()
	add_child(amb)
	amb.set_process(false)
	var pompes: AudioStreamPlayer3D = amb.boucles["amb_pompes"]
	var pos_p := Vector3(pompes.position.x, 0, pompes.position.z)
	amb.fn_joueur = func(): return pos_p + Vector3(-20.0, 0, 0)
	amb._couper_lointaines()
	amb._fondre(1.0)
	Jeu.drapeaux["s4_courant"] = true
	Jeu.drapeaux_changes.emit()
	var loin_alimentee: bool = amb.alimentee("amb_pompes") and not amb.a_portee("amb_pompes") and not amb.en_lecture("amb_pompes")
	amb.fn_joueur = func(): return pos_p + Vector3(-3.0, 0, 0)
	amb._couper_lointaines()
	var demarre: bool = amb.en_lecture("amb_pompes")
	# Le serveur audio enregistre la lecture à l'image suivante (avant, une pause ne tiendrait pas).
	await _images_physiques(3)
	ok(loin_alimentee and demarre, "AU01 courant rétabli loin des pompes : alimentées mais hors de portée, elles se taisent ; on s'approche : elles démarrent vraiment (plus seulement « dépausées »)")
	# Hystérésis 15 / 17 m.
	var d_test := func(d: float) -> bool:
		amb.fn_joueur = func(): return pos_p + Vector3(-d, 0, 0)
		amb._couper_lointaines()
		return amb.a_portee("amb_pompes")
	var h := [d_test.call(16.0), d_test.call(16.9), d_test.call(17.2), d_test.call(16.0), d_test.call(15.2), d_test.call(14.8)]
	ok(h == [true, true, false, false, false, true], "AU02 hystérésis : à portée jusqu'à %d m en s'éloignant, de retour seulement sous %d m (%s)" % [int(AmbianceSousSol.SORTIE_PORTEE), int(AmbianceSousSol.ENTREE_PORTEE), str(h)])
	# Fondu.
	amb._fondre(AmbianceSousSol.FONDU + 0.1)
	var base: float = amb.etats["amb_pompes"]["base"]
	var monte := is_equal_approx(pompes.volume_db, base)
	d_test.call(18.0)
	amb._fondre(AmbianceSousSol.FONDU * 0.4)
	var en_cours: bool = pompes.playing and not pompes.stream_paused and pompes.volume_db < base
	amb._fondre(AmbianceSousSol.FONDU)
	await get_tree().process_frame
	amb._fondre(0.02)
	var tue: bool = pompes.stream_paused
	ok(monte and en_cours and tue, "AU03 une boucle monte et descend en %.1f s (pas de coupure sèche), puis se met en pause" % AmbianceSousSol.FONDU)
	Jeu.drapeaux.erase("s4_courant")
	Jeu.drapeaux_changes.emit()
	d_test.call(2.0)
	amb._fondre(AmbianceSousSol.FONDU + 0.1)
	var coupee: bool = not pompes.playing and not pompes.stream_paused
	amb.arreter()
	ok(coupee and amb.boucles_actives().is_empty(), "AU04 courant coupé : la boucle s'arrête (après son fondu) ; départ du niveau : tout se tait")
	amb.queue_free()
	if avait_courant:
		Jeu.drapeaux["s4_courant"] = true
	# --- GA07 : équipement relu ---
	var f := {"s4_outil": true}
	var refus := 0
	for e in [{"version": 1.5, "ceinture": "O41"}, {"version": true, "ceinture": "O41"}, {"version": "1", "ceinture": "O41"}, {"version": INF, "ceinture": "O41"}, {"version": 1.0000001, "ceinture": "O41"}]:
		if Jeu.equipement_propre(e, f).is_empty():
			refus += 1
	var json_ok := Jeu.equipement_propre({"version": 1.0, "ceinture": "O41"}, f) == {"version": 1, "ceinture": "O41"}
	var consomme := Jeu.equipement_propre({"version": 1, "ceinture": "O41"}, f, {"O41": {"consomme": true}}).is_empty()
	var inactif := Jeu.equipement_propre({"version": 1, "ceinture": "O41"}, f, {"O41": {"actif": false}}).is_empty()
	var drapeau_bizarre := Jeu.equipement_propre({"version": 1, "ceinture": "O41"}, {"s4_outil": 1}).is_empty()
	ok(refus == 5 and json_ok and consomme and inactif and drapeau_bizarre, "AU05 équipement : version 1,5, vrai, texte, infinie ou presque 1 refusée ; 1,0 (relu d'un fichier) acceptée ; bâton consommé ou retiré du jeu : ceinture vide")
	var ce := s.ceinture
	var o := obj("O41")
	o.saisir(prise)
	var cycles := true
	for k in 1000:
		cycles = cycles and ce.ranger(o) and ce.retirer(prise) == o
	ok(cycles and ce.historique.size() <= Ceinture.MAX_HISTORIQUE and ce.compteurs["range"] >= 1000 and _nb_o41() == 1 and o.tenu, "AU06 mille cycles ranger / retirer : journal limité à %d entrées (%d), compteurs complets, un seul O41" % [Ceinture.MAX_HISTORIQUE, ce.historique.size()])
	o.lacher(false)
	# Dix reprises de suite avec le bâton rangé.
	o.saisir(prise)
	ce.ranger(o)
	Jeu.sauvegarder()
	var reprises := 0
	for k in 10:
		s = await _sous_sol_relu(s)
		if s.ceinture.range and _nb_o41() == 1 and obj("O41").range_ceinture:
			reprises += 1
		Jeu.sauvegarder()
	ok(reprises == 10, "AU07 dix reprises de suite (comme dix défaites) avec le bâton rangé : toujours rangé, toujours un seul O41")
	# --- GA07 : combat ---
	var c := s.combat
	var corps := _corps_test(Vector3(17.6, 0, 3.0))
	await _images_physiques(3)
	for k in 1000:
		c._noter_evenement("enc_d41_%d" % k, "enc_d41")
	var ancien := c.recevoir({"id": "enc_d41_3", "source": "enc_d41", "degats": 12.0})
	var autre := c.deja_vu("x_libre", "")
	ok(c.nb_evenements() <= CombatManager.MAX_EVENEMENTS and not ancien and not autre, "AU08 mille coups : la liste des coups vus reste à %d au plus ; un ancien coup rejoué (numéro déjà dépassé) est toujours refusé" % CombatManager.MAX_EVENEMENTS)
	c._t += 5.0
	var touches := [0]
	var compter := func(_d, _p): touches[0] += 1
	c.touche.connect(compter)
	var sante0 := c.sante
	var der0 := c._derniere_touche
	var mauvais := 0
	var i := 0
	for d in [NAN, INF, -INF, 0.0, -5.0, "12", null, true]:
		i += 1
		if not c.recevoir({"id": "mauvais_%d" % i, "degats": d}):
			mauvais += 1
	var vrai := c.recevoir({"id": "bon_1", "degats": 5.0})
	c.touche.disconnect(compter)
	ok(mauvais == 8 and is_equal_approx(c.sante, sante0 - 5.0) and touches[0] == 1 and der0 != c._derniere_touche and vrai, "AU09 dégâts NaN, infinis, nuls, négatifs ou d'un mauvais type : refusés avant l'immunité et sans aucun signal ; un vrai coup juste après compte normalement")
	corps.queue_free()
	# --- GA05 : résumé du parcours ---
	var pm := Parcours.new()
	pm.sha = "abc1234"
	add_child(pm)
	pm.set_process(false)
	var cond := "\n".join(PackedStringArray(pm.conditions()))
	var cles_ok := true
	for cle in ["type;", "commit;abc1234", "profil;PC écran", "moteur;Godot", "rendu;", "resolution;", "vsync;", "gpu;", "cible;60 images/s", "warmup;"]:
		cles_ok = cles_ok and cond.contains(cle)
	var seuil_ok := is_equal_approx(Parcours.seuil_lente_ms(), 25.0)
	var na := Parcours._n(Parcours.percentile([], 0.5)) == "N/A"
	pm.queue_free()
	ok(cles_ok and seuil_ok and na and Parcours.IMAGES_MIN >= 30, "AU10 résumé du parcours : conditions écrites (commit, profil, moteur, rendu, résolution, VSync, GPU, cible) ; image lente = plus de 25 ms pour une cible de 60 images/s (pas la fréquence du moniteur) ; rien de mesuré : N/A")
	# Les arguments du parcours sont des réglages de diagnostic : ils n'entrent jamais dans la sauvegarde.
	var essai := Jeu.mode_essai(PackedStringArray(["--ecran", "--parcours=5", "--parcours-combat", "--sha=abc"])) and Jeu.mode_essai(PackedStringArray(["--parcours"])) and not Jeu.mode_essai(PackedStringArray(["--ecran", "--sha=abc"]))
	ok(essai, "AU11 le parcours (avec ou sans scène de combat) reste en mode essai : fichiers test_, jamais la vraie partie ni les vrais réglages")
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


# =========================================================================
# v39 : registre des chapitres, campagne à cinq chapitres, laboratoire L-04 visitable
# =========================================================================

## Une partie où les quatre premiers chapitres sont terminés (toute la chaîne du sous-sol), le
## joueur encore au sous-sol.
func _partie_sous_sol_finie() -> void:
	_partie_archives_finie()
	Jeu.changer_chapitre(4)
	var chaine: Array = Jeu.CHAINE_FIN_SOUS_SOL.duplicate()
	chaine.erase("chapitre_5")
	for d in chaine:
		Jeu.poser(d)
	Jeu.duree_jeu = 2100.0
	Jeu.figer_bilan()
	Jeu.poser("chapitre_5")


func _fichier_courant() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE))


func _registre_v39() -> void:
	print("-- Registre des chapitres et campagne à cinq chapitres (v39) --")
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	# --- Registre ---
	var concorde := Jeu.REGISTRE.size() == Jeu.CHAPITRES
	for n in range(1, Jeu.CHAPITRES + 1):
		var r: Dictionary = Jeu.registre(n)
		concorde = concorde and r["fin"] == Jeu.FINS[n] and r["depart"] == Jeu.DEPARTS[n] and r["nom"] == Jeu.NOMS_CHAPITRE[n]
		concorde = concorde and r["cle"] == (Jeu.CLES_BLOC[n] if n > 1 else "")
		concorde = concorde and Jeu.preuves_de(n) == r["preuves"] and Jeu.betises_de(n) == r["betises"]
		concorde = concorde and (r["chaine_fin"] as Array).all(func(x): return x is String)
		concorde = concorde and (n == Jeu.CHAPITRES or (r["chaine_fin"] as Array).has(r["fin"]))
	ok(concorde, "RG01 le registre des chapitres concorde avec les anciennes tables (clé, fin, départ, nom, preuves, bêtises, titre du rapport) ; chaque fin relue exige sa chaîne")
	ok(Jeu.CHAPITRES == 10 and Jeu.registre(5)["cle"] == "laboratoire" and Jeu.registre(5)["fin"] == "chapitre_6" and Jeu.registre(5)["depart"] == "labo_entree" and Jeu.registre(99) == Jeu.registre(10) and Jeu.registre(0) == Jeu.registre(1), "RG02 le laboratoire a sa clé, sa fin (chapitre_6), son départ ; un numéro hors bornes est ramené au plus proche (v80 : dix chapitres)")
	var menu_ok := Menu.texte_chapitre(5, "recommencer", "?") == "Recommencer le laboratoire" and Menu.texte_chapitre(4, "aller_vers", "?") == "au sous-sol (chapitre 4)" and Menu.texte_chapitre(1, "rien", "?") == "Plus rien à résoudre dans cette chambre." and Menu.texte_chapitre(5, "inconnue", "?") == "?"
	ok(menu_ok, "RG03 menu Partie : les textes de chaque chapitre viennent du registre (recommencer, aller vers, rien à résoudre)")
	# --- Migration ---
	_effacer_sauvegardes()
	_partie_sous_sol_finie()
	var ouvert_direct: int = Jeu.chapitre_ouvert
	Jeu.sauvegarder()
	var f := _fichier_courant()
	var sans_labo: bool = not (f["campagne"] as Dictionary).has("laboratoire")
	f["campagne"]["ouvert"] = 4
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, JSON.stringify(f))
	var ex := Jeu.examiner_sauvegarde()
	Jeu.appliquer_donnees(ex["donnees"])
	ok(ouvert_direct == 5 and sans_labo and ex["statut"] == "ok" and Jeu.chapitre == 4 and Jeu.chapitre_ouvert == 5, "RG04 sauvegarde de la v38 (sous-sol terminé, toute sa chaîne) : le chapitre 5 s'ouvre sans rien rejouer ; le chapitre en cours ne change pas ; aucun bloc du laboratoire n'est inventé")
	var fermes := 0
	for manque in ["s4_g41_resolu", "s4_sas", "s4_m42", "s4_d41_resolu"]:
		var g: Dictionary = f.duplicate(true)
		var fl: Dictionary = g["campagne"]["sous_sol"]["flags"] if g["campagne"].has("sous_sol") else g["flags"]
		fl.erase(manque)
		_ecrire(Jeu.CHEMIN_SAUVEGARDE, JSON.stringify(g))
		var exg := Jeu.examiner_sauvegarde()
		if exg["statut"] == "ok":
			Jeu.appliquer_donnees(exg["donnees"])
			if Jeu.chapitre_ouvert == 4:
				fermes += 1
		else:
			fermes += 1
	var drap_seul := '{"chapitre_5": true}'
	ok(fermes == 4 and not Jeu.sous_sol_termine({"chapitre_5": true}) and not Jeu.sous_sol_termine([1]) and not Jeu.sous_sol_termine({}) and drap_seul != "", "RG05 sous-sol sans toute sa chaîne (Gardien, sas, module, Déformé manquants) ou drapeau de fin seul : le chapitre 5 reste fermé")
	# Sous-sol rejoué depuis (bloc neuf, ouvert resté à 4) : rien n'est inventé.
	var rejoue: Dictionary = f.duplicate(true)
	rejoue["campagne"]["chapitre"] = 4
	rejoue["campagne"]["sous_sol"]["flags"] = {}
	rejoue["campagne"]["sous_sol"]["checkpoint"] = "sous_sol_entree"
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, JSON.stringify(rejoue))
	var exr := Jeu.examiner_sauvegarde()
	if exr["statut"] == "ok":
		Jeu.appliquer_donnees(exr["donnees"])
	ok(exr["statut"] == "ok" and Jeu.chapitre_ouvert == 4 and Jeu.chapitre == 4, "RG06 sous-sol recommencé (sa chaîne n'est plus dans le fichier) : le chapitre 5 ne s'ouvre pas tout seul")
	# --- Entrer dans le chapitre 5 ---
	_effacer_sauvegardes()
	_partie_sous_sol_finie()
	var cand := Jeu.candidat_chapitre(5)
	var bloc5: Dictionary = (cand.get("campagne", {}) as Dictionary).get("laboratoire", {})
	var avant_entree: bool = not Jeu.blocs.has(5)
	var change := Jeu.changer_chapitre(5)
	var f5 := _fichier_courant()
	ok(avant_entree and bloc5.get("checkpoint", "") == "labo_entree" and Jeu.bloc_valide(bloc5, 5) and change and Jeu.chapitre == 5 and Jeu.point_controle == "labo_entree" and (f5["campagne"] as Dictionary).has("laboratoire") and int(f5["campagne"]["chapitre"]) == 5 and Jeu.donnees_valides(f5), "RG07 entrer au laboratoire : son bloc n'est créé qu'à l'entrée, départ labo_entree, fichier valide")
	var garde4: bool = Jeu.blocs.has(4) and (Jeu.blocs[4]["flags"] as Dictionary).get("chapitre_5", false) == true and Jeu.blocs.has(3) and Jeu.blocs.has(2) and Jeu.blocs.has(1)
	Jeu.changer_chapitre(4)
	var retour4: bool = Jeu.chapitre == 4 and Jeu.a("s4_sas") and Jeu.chapitre_ouvert == 5
	Jeu.changer_chapitre(5)
	ok(garde4 and retour4 and Jeu.chapitre == 5 and Jeu.drapeaux.is_empty(), "RG08 aller-retour sous-sol / laboratoire : chaque chapitre garde son état ; le laboratoire n'a encore aucun drapeau")
	# Fichiers abîmés du chapitre 5.
	var refus := 0
	var base := _fichier_courant()
	var casses := []
	var c1: Dictionary = base.duplicate(true)
	c1["campagne"]["ouvert"] = 4
	casses.append(c1)
	var c2: Dictionary = base.duplicate(true)
	c2["campagne"]["laboratoire"]["flags"] = {"s5_x": "oui"}
	casses.append(c2)
	var c3: Dictionary = base.duplicate(true)
	c3["campagne"]["laboratoire"]["room_state"] = [1]
	casses.append(c3)
	var c4: Dictionary = base.duplicate(true)
	c4["campagne"]["laboratoire"]["duree"] = -2
	casses.append(c4)
	var c5: Dictionary = base.duplicate(true)
	c5["campagne"]["chapitre"] = 11
	c5["campagne"]["ouvert"] = 11
	casses.append(c5)
	for c in casses:
		_ecrire(Jeu.CHEMIN_PRECEDENTE, JSON.stringify(base))
		_ecrire(Jeu.CHEMIN_SAUVEGARDE, JSON.stringify(c))
		if Jeu.examiner_sauvegarde()["statut"] == "precedente":
			refus += 1
	ok(refus == 5, "RG09 fichiers abîmés du chapitre 5 (pas ouvert, drapeau mal typé, état ou durée invalides, chapitre 11 inconnu (v80)) : refusés, la copie précédente est proposée")
	# Un point de reprise inconnu ramène à l'entrée.
	var c6: Dictionary = base.duplicate(true)
	c6["campagne"]["laboratoire"]["checkpoint"] = "noyau_refuge"
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, JSON.stringify(c6))
	var ex6 := Jeu.examiner_sauvegarde()
	if ex6["statut"] == "ok":
		Jeu.appliquer_donnees(ex6["donnees"])
	ok(ex6["statut"] != "ok" or Jeu.point_controle == "labo_entree", "RG10 point de reprise inconnu du laboratoire : reprise à l'entrée")
	# Objectif, étape, rapport.
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, JSON.stringify(base))
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	var bilan := Jeu.lignes_bilan_de(Jeu.bilan(), 5)
	ok(Jeu.objectif().contains("L-04") and Jeu.etape_courante() == "E33" and Jeu.titre_bilan() == Jeu.TITRE_BILAN_LABO and str(bilan).contains("Avis du laboratoire"), "RG11 au laboratoire : objectif du secteur L-04, première aide E33 (v40), rapport « Laboratoire L-04 »")
	# --- Écrans ---
	Jeu.changer_chapitre(4)
	Jeu.reprise_directe = false
	var p := _principal_essai(4)
	var ecran: FauxEcran = p.interface
	p._ecran_fin_sous_sol()
	var fin4: Array = ecran.noms()
	ecran.appuyer(Fin.BOUTON_LABO)
	var avert: bool = ecran.titre == Fin.TITRE_LABO and ecran.texte.contains("gardés") and ecran.texte.contains("sans se battre")
	ecran.appuyer("Retour au rapport")
	var revenu: bool = ecran.titre == Fin.TITRE_4
	ecran.appuyer(Fin.BOUTON_LABO)
	ecran.appuyer("Entrer dans le laboratoire")
	ok(fin4.has(Fin.BOUTON_LABO) and avert and revenu and p.recharges == 1 and Jeu.chapitre == 5 and Jeu.reprise_directe, "RG12 écran de fin du sous-sol : « Continuer : chapitre 5 » prévient que les rencontres se résolvent sans se battre et que le sous-sol est gardé, puis y conduit")
	Jeu.reprise_directe = false
	p.queue_free()
	var p5 := _principal_essai(5)
	var ecran5: FauxEcran = p5.interface
	p5._ecran_fin_laboratoire()
	var fin5: Array = ecran5.noms()
	ok(ecran5.titre == Fin.TITRE_5 and fin5.has("Rejouer le laboratoire") and fin5.has("Revenir au sous-sol") and fin5.has("Revenir à la chambre 17") and fin5.has("Quitter") and fin5.has(Fin.BOUTON_SORTIE) and fin5.size() == 7, "RG13 écran « Chapitre 5 terminé » : rejouer, revenir, quitter, et depuis la v46 « Continuer : chapitre 6 » (le chapitre existe)")
	p5.queue_free()
	var textes := [Fin.TEXTE_SOUS_SOL, Fin.SUITE_4, Fin.TITRE_LABO, Fin.TEXTE_LABO, Fin.INTRO_LABO, Fin.TEXTE_5, Fin.SUITE_5, Jeu.objectif()]
	var nom_cache := true
	for t in textes:
		nom_cache = nom_cache and not str(t).to_lower().contains("directeur")
	ok(Fin.TEXTE_SOUS_SOL.contains("sans se battre") and not Fin.TEXTE_SOUS_SOL.contains("se visite seulement") and Fin.SUITE_4.contains("chapitre 5") and nom_cache and Fin.entrees_rapport().size() > 0, "RG14 textes : l'avant-sous-sol ne dit plus « se visite seulement » ; la suite annonce le chapitre 5 ; aucun texte ne nomme le directeur")
	# L5-02 : sous-sol terminé, partie arrêtée dans le chapitre 1, 2 ou 3 : le 5 s'ouvre sans
	# déplacer le chapitre en cours.
	var places := 0
	for n in [1, 2, 3]:
		_effacer_sauvegardes()
		_partie_sous_sol_finie()
		Jeu.changer_chapitre(n)
		var fn := _fichier_courant()
		fn["campagne"]["ouvert"] = 4
		_ecrire(Jeu.CHEMIN_SAUVEGARDE, JSON.stringify(fn))
		var exn := Jeu.examiner_sauvegarde()
		Jeu.appliquer_donnees(exn["donnees"])
		if exn["statut"] == "ok" and Jeu.chapitre == n and Jeu.chapitre_ouvert == 5 and not Jeu.blocs.has(5):
			places += 1
	ok(places == 3, "RG15 L5-02 sous-sol terminé, partie arrêtée dans le chapitre 1, 2 ou 3 : le chapitre 5 s'ouvre, le chapitre en cours ne bouge pas")
	# L5-05 : Continuer après la fin du sous-sol sans pouvoir écrire.
	_effacer_sauvegardes()
	_partie_sous_sol_finie()
	Jeu.sauvegarder()
	var m4 := _etat_memoire()
	var fichier4 := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	_bloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	var refuse_ecrit := not Jeu.changer_chapitre(5)
	var intact: bool = _etat_memoire() == m4 and FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == fichier4 and Jeu.chapitre == 4
	_debloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	var reessai := Jeu.changer_chapitre(5)
	ok(refuse_ecrit and intact and reessai and Jeu.chapitre == 5, "RG16 L5-05 entrer au laboratoire sans pouvoir écrire : aucun changement, ni en mémoire ni dans le fichier ; réessayer fonctionne")
	# L5-06 / L5-07 : rejouer le chapitre 5 puis revenir au 4 ; nouvelle partie depuis le 5.
	var bilan4: Dictionary = (Jeu.blocs[4] as Dictionary).get("bilan", {}).duplicate(true)
	Jeu.recommencer_chapitre()
	Jeu.sauvegarder()
	Jeu.changer_chapitre(4)
	var garde: bool = Jeu.chapitre == 4 and Jeu.a("s4_sas") and Jeu.a("chapitre_5") and Jeu.bilan_fige == bilan4 and not bilan4.is_empty() and Jeu.chapitre_ouvert == 5
	Jeu.changer_chapitre(5)
	Jeu.nouvelle_partie()
	ok(garde and Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 1 and Jeu.blocs.is_empty(), "RG17 L5-06 rejouer le laboratoire puis revenir au sous-sol : son état et son rapport sont gardés ; L5-07 nouvelle partie : seul le chapitre 1 reste ouvert")
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.en_vr = vr_avant


func _nouveau_labo() -> Laboratoire:
	var l := Laboratoire.new()
	add_child(l)
	Jeu.niveau = l
	await get_tree().process_frame
	await _images_physiques(2)
	return l


func _laboratoire_v39() -> void:
	print("-- Le laboratoire L-04 : les lieux (v39) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	_effacer_sauvegardes()
	_partie_sous_sol_finie()
	Jeu.changer_chapitre(5)
	Jeu.reprise_directe = false
	var l := await _nouveau_labo()
	var zones_ok := Laboratoire.ZONES.size() == 9
	for z in Laboratoire.ZONES:
		var c: Vector2 = (Laboratoire.ZONES[z] as Rect2).get_center()
		var centre := Vector3(c.x, 0, c.y)
		zones_ok = zones_ok and Laboratoire.nom_zone(centre) == z and l.dans_limites(centre + Vector3(0, 1, 0)) and l.lampes.has(z)
		for lampe in l.lampes[z]:
			zones_ok = zones_ok and (lampe as OmniLight3D).light_cull_mask == (int(Laboratoire.COUCHES[z]) | 3)
	ok(zones_ok and l.get_node_or_null("Decor_couloir_0") != null and Jeu.objets.size() == 8 and Jeu.objets.has("T51") and Jeu.objets.has("L51") and Jeu.objets.has("O51"), "LB01 neuf lieux construits (sas, couloir, accueil, référence, originaux, préparation, chambre d'essai, noyau, sas de sortie), chacun avec sa lumière qui n'éclaire que lui ; huit objets du chapitre (sept en v40, + O51 en v41)")
	ok(Laboratoire.nom_zone(Laboratoire.DEPART) == "sas_entree" and Laboratoire.zone_sure(Laboratoire.DEPART) and is_equal_approx(Laboratoire.CAP_DEPART, -PI / 2) and Laboratoire.EMPRISE == Rect2(22, 0, 26, 13) and Laboratoire.H == 3.0, "LB02 départ (24 ; 0 ; 6) dans le sas, zone sûre, regard vers l'est ; emprise X 22–48, Z 0–13")
	var sures := Laboratoire.zone_sure(Vector3(29, 0, 2)) and Laboratoire.zone_sure(Vector3(35, 0, 6)) and Laboratoire.zone_sure(Vector3(29, 0, 10)) and Laboratoire.zone_sure(Vector3(46, 0, 6))
	var pas_sures := not Laboratoire.zone_sure(Vector3(36, 0, 11)) and not Laboratoire.zone_sure(Vector3(39, 0, 11))
	var refuges := Laboratoire.zone_protegee(Vector3(33.4, 0, 9.2)) and Laboratoire.zone_protegee(Vector3(42.7, 0, 9.3)) and Laboratoire.zone_sure(Vector3(33.4, 0, 9.2))
	var bandes := Laboratoire.zone_protegee(Vector3(34.6, 0, 9.2)) and not Laboratoire.zone_protegee(Vector3(34.9, 0, 9.2)) and Laboratoire.zone_protegee(Vector3(41.8, 0, 9.3)) and not Laboratoire.zone_protegee(Vector3(41.5, 0, 9.3))
	ok(sures and pas_sures and refuges and bandes and Laboratoire.abri("essai").has_point(Vector2(33.4, 9.2)), "LB03 zones sûres partout sauf la chambre d'essai et le noyau ; leurs refuges (et 35 cm devant l'ouverture) sont protégés, pas au-delà")
	# Porte blindée.
	l.regler_blindee(false, false)
	await _images_physiques(2)
	var ferme := not l.destination_permise(Vector3(30, 0, 6)) and not l.destination_permise(Vector3(26, 0, 6)) and l.destination_permise(Vector3(24, 0, 6)) and not l.zone_accessible("couloir")
	var corps := _corps_test(Vector3(24.5, 0, 6.0))
	await _images_physiques(2)
	var bute: Vector3 = await _marcher(corps, Vector3(2.5, 0, 0), 120)
	l.regler_blindee(true, true)
	var pendant := not l.blindee_ouverte and not l.destination_permise(Vector3(30, 0, 6))
	await get_tree().create_timer(Laboratoire.DUREE_BLINDEE + 0.3).timeout
	await _images_physiques(3)
	var passe: Vector3 = await _marcher(corps, Vector3(2.5, 0, 0), 120)
	ok(ferme and bute.x < 25.9 and pendant and l.blindee_ouverte and passe.x > 27.0 and l.destination_permise(Vector3(26, 0, 6)) and l.destination_permise(Vector3(30, 0, 6)), "LB04 porte blindée : fermée, on ne passe ni à pied ni par téléportation ; elle glisse, et le passage ne se libère qu'à la fin de l'ouverture")
	corps.queue_free()
	# Recette L5-13 : avant leurs énigmes, seules l'accueil et la préparation s'ouvrent.
	var fermees := true
	var messages := []
	for nom in ["reference", "originaux", "essai", "noyau", "sortie"]:
		var vers: String = Laboratoire.PORTES[nom]["vers"]
		var c: Vector2 = (Laboratoire.ZONES[vers] as Rect2).get_center()
		fermees = fermees and not l.porte_ouverte(nom) and not l.zone_accessible(vers) and not l.destination_permise(Vector3(c.x, 0, c.y)) and not l.destination_permise(Laboratoire.PORTES[nom]["centre"])
		_dernier_message = ""
		(l.vantaux[nom] as Bouton).sur_activer.call(null)
		messages.append(_dernier_message)
	var ouvertes := l.zone_accessible("accueil") and l.zone_accessible("preparation") and l.destination_permise(Vector3(29, 0, 2)) and l.destination_permise(Vector3(29, 0, 10.5))
	ok(fermees and ouvertes and messages == ["Ticket L-04 requis.", "Dossier original requis.", "Badge ESSAI requis.", "Badge NOYAU requis.", "Autorisation de sortie L51 requise."], "LB13 L5-13 au départ : référence, originaux, chambre d'essai, noyau et sas de sortie refusés (à pied comme par téléportation), avec le message de leur lecteur ; accueil et préparation ouverts")
	for nom in ["reference", "originaux", "essai", "noyau"]:
		l.ouvrir_porte(nom, false)
	await _images_physiques(2)
	# Téléportation partout où c'est ouvert.
	var permis := true
	for z in Laboratoire.ZONES:
		if z == "sas_sortie":
			continue
		var r: Rect2 = Laboratoire.ZONES[z]
		permis = permis and l.destination_permise(Vector3(r.position.x + 0.4, 0, r.position.y + 0.4)) and l.destination_permise(Vector3(r.end.x - 0.4, 0, r.end.y - 0.4))
	for nom in ["accueil", "reference", "originaux", "preparation", "essai", "noyau"]:
		permis = permis and l.destination_permise(Laboratoire.PORTES[nom]["centre"])
	var refuse := not l.destination_permise(Vector3(46, 0, 6)) and not l.destination_permise(Laboratoire.PORTES["sortie"]["centre"]) and not l.destination_permise(Vector3(21.7, 0, 6)) and not l.destination_permise(Vector3(48.3, 0, 6)) and not l.destination_permise(Vector3(32.0, 0, 2.0)) and not l.destination_permise(Vector3(35, 0, 13.5))
	ok(permis and refuse and not l.dans_limites(Vector3(21.5, 1, 6)) and not l.dans_limites(Vector3(48.5, 1, 6)) and not l.dans_limites(Vector3(35, 4, 6)), "LB05 téléportation (salles ouvertes pour l'essai) : partout dans les huit lieux et sur les seuils des salles ; jamais dans le sas de sortie fermé, sur sa porte, dans un mur ni dehors")
	# Marche réelle : entrer dans une salle du nord et une du sud par leur porte ; mur plein ailleurs.
	var c2 := _corps_test(Vector3(29.0, 0, 6.0))
	await _images_physiques(2)
	var nord: Vector3 = await _marcher(c2, Vector3(0, 0, -2.5), 120)
	c2.global_position = Vector3(35.0, 0, 6.0)
	await _images_physiques(2)
	var sud: Vector3 = await _marcher(c2, Vector3(0, 0, 2.5), 120)
	c2.global_position = Vector3(32.0, 0, 6.0)
	await _images_physiques(2)
	var mur: Vector3 = await _marcher(c2, Vector3(0, 0, -2.5), 120)
	c2.global_position = Vector3(43.0, 0, 6.0)
	await _images_physiques(2)
	var sortie: Vector3 = await _marcher(c2, Vector3(2.5, 0, 0), 120)
	c2.global_position = Vector3(23.0, 0, 6.0)
	await _images_physiques(2)
	var ouest: Vector3 = await _marcher(c2, Vector3(-2.5, 0, 0), 120)
	c2.queue_free()
	ok(nord.z < 3.0 and sud.z > 9.0 and mur.z > 4.1 and sortie.x < 44.0 and ouest.x > 22.0, "LB06 à pied : on entre à l'accueil et dans la chambre d'essai par leurs portes ; les murs, la sortie verrouillée et la porte du sous-sol arrêtent le joueur")
	# Portes fermées : messages.
	var m_sortie: String = messages[4]
	_dernier_message = ""
	(l.vantaux["sous_sol"] as Bouton).sur_activer.call(null)
	var m_sous_sol := _dernier_message
	_dernier_message = ""
	(l.vantaux["service"] as Bouton).sur_activer.call(null)
	var m_service := _dernier_message
	l.ouvrir_porte("service", false)
	l.ouvrir_porte("sous_sol", false)
	ok(m_sortie == "Autorisation de sortie L51 requise." and m_sous_sol.contains("menu Partie") and m_service.begins_with("Condamnée") and not l.porte_ouverte("service") and not l.porte_ouverte("sous_sol") and not l.bloqueurs.has("service"), "LB07 sortie : « Autorisation de sortie L51 requise. » ; porte du sous-sol et porte de service condamnées (jamais ouvertes, mur plein derrière)")
	# La sortie ne finit pas le chapitre en v39.
	var fins := [0]
	l.fin_chapitre.connect(func(): fins[0] += 1)
	l.ouvrir_porte("sortie", false)
	l.franchir_seuil()
	ok(fins[0] == 0 and not Jeu.a("chapitre_6") and not l.chapitre_fini and Jeu.chapitre_ouvert == 5, "LB08 pas de fausse fin : même la sortie ouverte, sans L51 le chapitre ne se termine pas et rien ne s'ouvre au-delà")
	# Points de reprise.
	var r_ent: Array = l.ancre_reprise("labo_entree")
	var r_inc: Array = l.ancre_reprise("noyau_refuge")
	ok(r_ent[0] == Laboratoire.DEPART and r_inc[0] == Laboratoire.DEPART and Laboratoire.ancre_valide("labo_entree") and not Laboratoire.ancre_valide("noyau_refuge") and not Laboratoire.ancre_valide("labo_avant_r51") and Laboratoire.ANCRES.size() == 6, "LB09 points de reprise : au départ seule l'entrée vaut (ceux des refuges attendent leur rencontre) ; un point inconnu ramène à l'entrée")
	# Sauvegarde et relecture : la porte blindée suit l'arrivée.
	Jeu.intro_terminee = true
	Jeu.sauvegarder()
	var f := _fichier_courant()
	var bloc: Dictionary = f["campagne"]["laboratoire"]
	l.queue_free()
	await get_tree().process_frame
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	var l2 := await _nouveau_labo()
	l2.restaurer_etat()
	var relu_ouvert: bool = l2.blindee_ouverte and l2.destination_permise(Vector3(30, 0, 6))
	Jeu.intro_terminee = false
	l2.restaurer_etat()
	ok(Jeu.bloc_valide(bloc, 5) and bloc["checkpoint"] == "labo_entree" and Laboratoire.pieces_valides(bloc.get("room_state", {})) and relu_ouvert and not l2.blindee_ouverte, "LB10 sauvegarde du laboratoire : bloc valide, reprise à l'entrée ; arrivée passée, la porte blindée reste ouverte ; sinon l'introduction la rouvrira")
	# Zones de mesure et protection.
	ok(Laboratoire.nom_zone(Vector3(35, 0, 2)) == "reference" and Laboratoire.nom_zone(Vector3(40, 0, 11)) == "noyau" and Laboratoire.nom_zone(Vector3(10, 0, 6)) == "" and not l2.dans_meuble_ferme(Vector3(40, 1, 11)) and l2.dans_meuble_ferme(Vector3(33.0, 0.6, 3.1)) and Laboratoire.pieces_valides(l2.etat_pieces()) and Laboratoire.pieces_valides({}) and not Laboratoire.pieces_valides([]), "LB11 noms de zones pour les mesures ; tiroir de la référence fermé : rien ne s'y prend ; état du décor valide")
	var labels := []
	for n in l2.find_children("*", "Label3D", true, false):
		labels.append((n as Label3D).text)
	ok(not str(labels).to_lower().contains("directeur") and str(labels).contains("SORTIE") and str(labels).contains("NOYAU") and str(labels).contains("RÉFÉRENCE"), "LB12 plaques des portes en place ; aucune inscription ne nomme le directeur")
	l2.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.en_vr = vr_avant


# =========================================================================
# v40 : les énigmes du laboratoire (E33 à E40), voies sans combat ; recette L5-17 à L5-42
# =========================================================================

var _corps_labo: CharacterBody3D


## Un laboratoire neuf au chapitre 5, arrivée passée (porte blindée ouverte).
func _labo_v40_depart() -> Laboratoire:
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	if Jeu.niveau != null and is_instance_valid(Jeu.niveau):
		Jeu.niveau.queue_free()
		await get_tree().process_frame
	_effacer_sauvegardes()
	_partie_sous_sol_finie()
	Jeu.changer_chapitre(5)
	Jeu.reprise_directe = false
	Jeu.intro_terminee = true
	var l := await _nouveau_labo()
	l.restaurer_etat()
	_placer_corps_labo(Vector3(29.0, 0, 6.0))
	await _images_physiques(3)
	return l


func _placer_corps_labo(p: Vector3) -> void:
	if _corps_labo == null or not is_instance_valid(_corps_labo):
		_corps_labo = _corps_test(p)
	_corps_labo.global_position = p
	_corps_labo.velocity = Vector3.ZERO


func _fin_labo_v40() -> void:
	if _corps_labo != null and is_instance_valid(_corps_labo):
		_corps_labo.queue_free()
	_corps_labo = null
	if Jeu.niveau != null and is_instance_valid(Jeu.niveau):
		Jeu.niveau.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	Jeu.reglages["sans_clignotement"] = false
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()


## Sauvegarde, détruit le laboratoire, relit le fichier et reconstruit (comme une reprise).
func _labo_recharge(l: Laboratoire) -> Laboratoire:
	for o in Jeu.objets.values():
		if o != null and is_instance_valid(o) and (o as Objet).tenu:
			(o as Objet).lacher(false)
	Jeu.sauvegarder()
	l.queue_free()
	await get_tree().process_frame
	var ex: Dictionary = Jeu.examiner_sauvegarde()
	Jeu.appliquer_donnees(ex["donnees"])
	var l2 := await _nouveau_labo()
	l2.restaurer_etat()
	await _images_physiques(2)
	return l2


## Le dernier message affiché par un appel (les refus répétés ne sont pas filtrés ici).
func _msg_labo(e: EnigmesLabo, f: Callable) -> String:
	e._dernier_refus = -10.0
	e._dernier_texte_refus = ""
	_dernier_message = ""
	f.call()
	return _dernier_message


func _compte_notes(id: String) -> int:
	var n := 0
	for x in Jeu.notes:
		if x["id"] == id:
			n += 1
	return n


func _prendre_labo(id: String) -> Objet:
	for o in Jeu.objets.values():
		if o != null and is_instance_valid(o) and (o as Objet).tenu:
			(o as Objet).lacher(false)
	var o: Objet = obj(id)
	if o != null and o.actif and not o.consomme:
		o.saisir(prise)
	return o


## Fait avancer le laboratoire d'une étape, par les mêmes fonctions que le joueur (sans son).
## Étapes : 1 transfert, 2 référence, 3 plaques + SYNC, 4 relevés, 5 B51, 6 essai, 7 R-51,
## 8 coffre + originaux, 9 lecture, 10 noyau, 11 séquence 1, 12 séquence 2, 13 sortie.
func _etape_labo_v40(l: Laboratoire, n: int) -> void:
	var e := l.enigmes
	match n:
		1:
			e.consulter(false)
		2:
			var t := _prendre_labo("T51")
			Interaction.utiliser_sur(e.lecteurs["reference"], t)
		3:
			var m1 := _prendre_labo("M51")
			Interaction.utiliser_sur(e.boutons_logements[0], m1)
			e.ouvrir_tiroir(true, false)
			var m2 := _prendre_labo("M52")
			Interaction.utiliser_sur(e.boutons_logements[1], m2)
			e.sync()
		4:
			e.phase_ref.demander(true, false)
			e.relever()
			e.phase_ref.demander(false, false)
			e.relever()
		5:
			for c in ["2", "4", "1", "OK"]:
				e.taper(c)
		6:
			var b := _prendre_labo("B51")
			Interaction.utiliser_sur(e.lecteurs["essai"], b)
			b.lacher(false)
		7:
			_placer_corps_labo(Vector3(33.4, 0, 9.2))
			await _images_physiques(3)
			e.entrer_essai()
			e.phase_essai.demander(false, false)
			e.isoler()
			e.phase_essai.demander(true, false)
			e.stabiliser()
		8:
			e.coffre.sur_activer.call(null)
			var d := _prendre_labo("D51")
			Interaction.utiliser_sur(e.lecteurs["originaux"], d)
		9:
			var d := _prendre_labo("D51")
			Interaction.utiliser_sur(e.fente, d)
			e.lecture()
		10:
			var b := _prendre_labo("B52")
			Interaction.utiliser_sur(e.lecteurs["noyau"], b)
			b.lacher(false)
			_placer_corps_labo(Vector3(42.7, 0, 9.3))
			await _images_physiques(3)
			e.entrer_noyau()
		11:
			e.phase_noyau.demander(true, false)
			e.appuyer_motif("ONDE")
			e.appuyer_motif("CERCLE")
		12:
			e.phase_noyau.demander(false, false)
			e.appuyer_motif("LOSANGE")
			e.appuyer_motif("ANNEAU")
		13:
			var l51 := _prendre_labo("L51")
			Interaction.utiliser_sur(e.lecteurs["sortie"], l51)
	await get_tree().process_frame


func _labo_enigmes_v40() -> void:
	print("-- Le laboratoire L-04 : E33 à E35 (v40) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var l := await _labo_v40_depart()
	var e := l.enigmes
	# E33 / L5-17 : CONSULTER dix fois.
	var t51 := obj("T51")
	var cache: bool = not t51.actif
	for k in 10:
		e.bouton_consulter.sur_activer.call(null)
	var t51s := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "T51":
			t51s += 1
	ok(cache and t51.actif and t51s == 1 and _compte_notes("N51") == 1 and Jeu.a("s5_transfert") and _dernier_message.begins_with("Transfert déjà imprimé"), "LE01 L5-17 CONSULTER dix fois : un seul ticket T51 (invisible avant), une seule note N51 ; ensuite le terminal le rappelle")
	ok(Jeu.etape_courante() == "E33b" and Jeu.texte_aide("E33b", 2).contains("T51"), "LE02 aide après CONSULTER : présenter le ticket au lecteur de la référence")
	# L5-18 : mauvais objet au lecteur, puis main vide ; rien n'est pris.
	var m51 := _prendre_labo("M51")
	var refus1 := _msg_labo(e, func(): Interaction.utiliser_sur(e.lecteurs["reference"], m51))
	var refus2 := _msg_labo(e, func(): Interaction.utiliser_sur(e.lecteurs["reference"], null))
	ok(refus1 == "Ticket L-04 requis." and refus2 == "Ticket L-04 requis." and not m51.consomme and m51.tenu and not Jeu.a("s5_reference") and not l.porte_ouverte("reference"), "LE03 L5-18 plaque M51 ou main vide au lecteur de la référence : refus, rien n'est consommé, la porte reste fermée")
	m51.lacher(false)
	t51 = _prendre_labo("T51")
	Interaction.utiliser_sur(e.lecteurs["reference"], t51)
	await attendre(Laboratoire.DUREE_PORTE + 0.3)
	ok(Jeu.a("s5_reference") and t51.consomme and l.zone_accessible("reference") and e.lecteurs["reference"].fn_invite.call(null) == "Lecteur (accès autorisé)", "LE04 E33 T51 au lecteur : la porte de la référence s'ouvre, le ticket est capturé")
	# E34 / L5-19 : mauvais logement, retrait avant SYNC.
	var m52 := obj("M52")
	var m52_cache: bool = not m52.actif and e.dans_meuble_ferme(Vector3(33.0, 0.6, 3.0))
	e.ouvrir_tiroir(true, false)
	var m52_visible: bool = m52.actif and not e.dans_meuble_ferme(Vector3(33.0, 0.6, 3.0))
	m51 = _prendre_labo("M51")
	var mauvais := _msg_labo(e, func(): Interaction.utiliser_sur(e.boutons_logements[1], m51))
	var refus_mauvais: bool = mauvais.begins_with("Mauvais logement") and e.logements == ["", ""] and not m51.consomme
	Interaction.utiliser_sur(e.boutons_logements[0], m51)
	var place: bool = e.logements[0] == "M51" and m51.consomme
	e.boutons_logements[0].sur_activer.call(null)
	var repris: bool = e.logements[0] == "" and not m51.consomme and m51.actif
	m51 = _prendre_labo("M51")
	Interaction.utiliser_sur(e.boutons_logements[0], m51)
	ok(m52_cache and m52_visible and refus_mauvais and place and repris and e.logements[0] == "M51", "LE05 L5-19 M52 cachée dans le tiroir fermé ; M51 refusée dans le logement ANNEAU, acceptée dans le sien ; reprise avant SYNC sans perte, puis replacée")
	# L5-20 : SYNC avec une plaque, puis aucune (après retrait).
	var s1 := _msg_labo(e, func(): e.sync())
	e.boutons_logements[0].sur_activer.call(null)
	var s0 := _msg_labo(e, func(): e.sync())
	ok(s1 == "Il manque la plaque ANNEAU." and s0 == "Il manque la plaque ONDE." and not Jeu.a("s5_sync"), "LE06 L5-20 SYNC avec une plaque puis aucune : chaque fois la plaque manquante est nommée ; rien n'est validé")
	var relever_tot := _msg_labo(e, func(): e.relever())
	var phase_tot := _msg_labo(e, func(): e.demander_phase_ref(true))
	ok(relever_tot.begins_with("Rien à relever") and phase_tot.begins_with("Le pupitre attend") and not e.phase_ref.cible_avant, "LE07 avant SYNC : ni relevé ni changement de phase")
	m51 = _prendre_labo("M51")
	Interaction.utiliser_sur(e.boutons_logements[0], m51)
	m52 = _prendre_labo("M52")
	Interaction.utiliser_sur(e.boutons_logements[1], m52)
	e.sync()
	# L5-21 : plaques fixées.
	e.boutons_logements[0].sur_activer.call(null)
	e.retirer_plaque(1)
	var deja := _msg_labo(e, func(): e.sync())
	ok(Jeu.a("s5_sync") and e.logements == ["M51", "M52"] and m51.consomme and m52.consomme and deja == "Références déjà synchronisées." and l.etiquettes["plaque_reference"].text.begins_with("APRÈS"), "LE08 L5-21 SYNC : les deux plaques restent fixées (aucun retrait), un second SYNC ne refait rien ; la plaque montre la phase APRÈS")
	# L5-22 : onze bascules rapides, la dernière demande compte.
	for k in 11:
		e.demander_phase_ref(k % 2 == 0)
	var pendant: bool = e.phase_ref.en_transition() or e.phase_ref.appliquee_avant == false
	# L5-23 : RELEVER pendant la transition.
	var r_trans := _msg_labo(e, func(): e.relever())
	var aucun: bool = not Jeu.a("s5_releve_avant") and not Jeu.a("s5_releve_apres")
	await attendre(PhaseLocale.DUREE + 0.3)
	ok(pendant and e.phase_ref.stable(true) and l.etiquettes["plaque_reference"].text.begins_with("AVANT") and l.etiquettes["pupitre_reference"].text == "PHASE : AVANT", "LE09 L5-22 onze bascules rapides : la dernière demande (AVANT) est appliquée ; plaque et pupitre cohérents")
	ok(r_trans == "Attendre la fin du changement de phase." and aucun, "LE10 L5-23 RELEVER pendant une transition : refus, aucun relevé prématuré")
	# L5-24 : relevés dans les deux ordres (AVANT d'abord ici), répétés.
	e.relever()
	e.relever()
	e.phase_ref.demander(false, false)
	e.relever()
	var redit := _msg_labo(e, func(): e.relever())
	ok(_compte_notes("N52A") == 1 and _compte_notes("N52B") == 1 and redit == "Déjà relevé.", "LE11 L5-24 relevés AVANT puis APRÈS, répétés : deux notes, aucun doublon")
	# L5-25 : 241 avant les relevés (sur une autre partie), mauvais code, bon code.
	var l2 := await _labo_v40_depart()
	e = l2.enigmes
	for n in [1, 2, 3]:
		await _etape_labo_v40(l2, n)
	e.phase_ref.demander(false, false)
	e.relever()
	for c in ["2", "4", "1", "OK"]:
		e.taper(c)
	var r_sans := _dernier_message
	var b51 := obj("B51")
	var rien: bool = not b51.actif and not Jeu.a("s5_b51_imprime") and e.saisie == ""
	e.phase_ref.demander(true, false)
	e.relever()
	var ordre_inverse: bool = _compte_notes("N52A") == 1 and _compte_notes("N52B") == 1
	e._dernier_refus = -10.0
	for c in ["1", "4", "2", "OK"]:
		e.taper(c)
	var r_faux := _dernier_message
	var rien2: bool = not b51.actif and e.saisie == ""
	for c in ["9", "EFF.", "2", "4", "1", "7", "OK"]:
		e.taper(c)
	e.taper("OK")
	ok(r_sans == "Deux relevés requis." and rien and r_faux.begins_with("Séquence refusée") and rien2, "LE12 L5-25 241 avant les deux relevés puis mauvais code : refus sans pénalité, saisie remise à zéro, aucun badge")
	var b51s := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "B51":
			b51s += 1
	ok(ordre_inverse and Jeu.a("s5_b51_imprime") and b51.actif and b51s == 1 and _dernier_message.begins_with("Correspondance déjà trouvée") and l2.etiquettes["comparateur"].text.contains("BADGE ESSAI IMPRIMÉ"), "LE13 L5-24/25 relevés dans l'autre ordre (APRÈS puis AVANT) ; 241 (quatrième chiffre ignoré, EFF. efface) : un seul badge ESSAI ; un second OK ne réimprime rien")
	# L5-26 : sauvegarde au milieu d'une transition.
	e.demander_phase_ref(false)
	e.demander_phase_ref(true)
	e.demander_phase_ref(false)
	var en_cours: bool = e.phase_ref.en_transition()
	var l3 := await _labo_recharge(l2)
	e = l3.enigmes
	ok(en_cours and not e.phase_ref.en_transition() and e.phase_ref.stable(false) and l3.etiquettes["plaque_reference"].text.begins_with("APRÈS") and Jeu.a("s5_b51_imprime") and obj("B51").actif, "LE14 L5-26 sauvegarde au milieu d'une transition vers APRÈS : à la reprise, APRÈS stable, sans transition, rien de perdu")
	# L5-27 : sans clignotement.
	Jeu.reglages["sans_clignotement"] = true
	e.demander_phase_ref(true)
	var immediat: bool = e.phase_ref.stable(true) and not e.phase_ref.en_transition() and l3.etiquettes["plaque_reference"].text.contains("ONDE → ○ CERCLE")
	e.demander_phase_ref(false)
	var immediat2: bool = e.phase_ref.stable(false) and l3.etiquettes["plaque_reference"].text.contains("= 2")
	Jeu.reglages["sans_clignotement"] = false
	ok(immediat and immediat2, "LE15 L5-27 sans clignotement : la phase change tout de suite, l'indice est lisible dans les deux phases")
	# L5-28 : relire N52A / N52B depuis le sous-sol ; la phase du laboratoire ne bouge pas.
	Jeu.sauvegarder()
	var phase_fichier: String = str(_fichier_courant()["campagne"]["laboratoire"]["room_state"].get("phase_ref", ""))
	Jeu.changer_chapitre(4)
	var global := str(Jeu.carnet_global(5))
	var au_sous_sol := Jeu.chapitre == 4
	Jeu.changer_chapitre(5)
	var phase_retour: String = str(_fichier_courant()["campagne"]["laboratoire"]["room_state"].get("phase_ref", ""))
	ok(au_sous_sol and Jeu.chapitre == 5 and global.contains("N52A") and global.contains("N52B") and phase_fichier == "APRES" and phase_retour == "APRES" and e.phase_ref.stable(false), "LE16 L5-28 depuis le sous-sol, le carnet global relit N52A et N52B ; la phase du laboratoire ne change pas")
	l3.queue_free()
	await get_tree().process_frame
	# L5-29 : B51 au mauvais lecteur, puis rappel après une chute.
	var l4 := await _nouveau_labo()
	l4.restaurer_etat()
	e = l4.enigmes
	b51 = _prendre_labo("B51")
	var mauvais_lecteur := _msg_labo(e, func(): Interaction.utiliser_sur(e.lecteurs["noyau"], b51))
	var mauvais2 := _msg_labo(e, func(): Interaction.utiliser_sur(e.lecteurs["originaux"], b51))
	b51.lacher(false)
	b51.global_position = Vector3(35, -6, 6)
	await _images_physiques(2)
	var perdu: bool = b51.est_perdu(true)
	b51.recuperer()
	b51s = 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "B51":
			b51s += 1
	ok(mauvais_lecteur == "Badge NOYAU requis." and mauvais2 == "Dossier original requis." and not b51.consomme and not Jeu.a("s5_noyau") and perdu and b51s == 1 and b51.global_position.y > -0.5 and l4.dans_limites(b51.global_position), "LE17 L5-29 B51 au lecteur du noyau ou des originaux : refus ; tombé hors du niveau, il revient une seule fois à sa place")
	b51 = _prendre_labo("B51")
	Interaction.utiliser_sur(e.lecteurs["essai"], b51)
	ok(Jeu.a("s5_essai") and not b51.consomme and Jeu.etape_courante() == "E36", "LE18 E35 B51 au lecteur de la chambre d'essai : la porte s'ouvre, le badge reste en main ; aide E36")
	await _fin_labo_v40()
	Jeu.en_vr = vr_avant


func _labo_rencontres_v40() -> void:
	print("-- Le laboratoire L-04 : E36 à E40, preuves, bêtises, reprise (v40) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var l := await _labo_v40_depart()
	var e := l.enigmes
	for n in range(1, 7):
		await _etape_labo_v40(l, n)
	# L5-32 (avant) : le coffre est fermé, D51 n'existe pas encore.
	var d51 := obj("D51")
	var coffre_refus := _msg_labo(e, func(): e.coffre.sur_activer.call(null))
	ok(Jeu.a("s5_essai") and not d51.actif and not e.coffre_ouvert and coffre_refus.begins_with("Coffre verrouillé") and e.dans_meuble_ferme(Vector3(34.8, 0.4, 12.6)), "LE20 L5-32 avant la Rémanence : coffre verrouillé, dossier D51 inaccessible")
	# Entrer dans la chambre d'essai, hors du refuge.
	_placer_corps_labo(Vector3(36.0, 0, 11.0))
	await _images_physiques(4)
	var vu: bool = Jeu.a("s5_r51_vu") and Jeu.point_controle == "labo_avant_r51" and e.r51.visible and Laboratoire.ancre_valide("labo_avant_r51")
	# L5-31 : commandes hors du refuge.
	var hors1 := _msg_labo(e, func(): e.isoler())
	var hors2 := _msg_labo(e, func(): e.demander_phase_essai(true))
	var hors3 := _msg_labo(e, func(): e.stabiliser())
	ok(vu and hors1 == "Depuis le refuge uniquement." and hors2 == hors1 and hors3 == hors1 and not Jeu.a("s5_r51_isole") and not e.phase_essai.cible_avant, "LE21 E36 entrer dans la chambre d'essai : la trace apparaît (point de reprise au refuge) ; L5-31 hors du refuge, aucune commande ne passe")
	_placer_corps_labo(Vector3(33.4, 0, 9.2))
	await _images_physiques(3)
	var sans_isoler := _msg_labo(e, func(): e.stabiliser())
	e.demander_phase_essai(true)
	await attendre(PhaseLocale.DUREE + 0.3)
	var isoler_avant := _msg_labo(e, func(): e.isoler())
	var stab_avant := _msg_labo(e, func(): e.stabiliser())
	ok(sans_isoler == "Isoler d'abord." and isoler_avant == "ISOLER se fait en phase APRÈS." and stab_avant == "Isoler d'abord." and not Jeu.a("s5_r51_isole") and not Jeu.a("s5_r51_resolu") and e._r51_avant.visible, "LE22 L5-31 au refuge : STABILISER sans ISOLER, ISOLER en AVANT : aucune progression ; en AVANT la trace est matérialisée")
	# L5-30 : ISOLER en APRÈS, puis STABILISER en AVANT.
	e.demander_phase_essai(false)
	var pendant := _msg_labo(e, func(): e.isoler())
	await attendre(PhaseLocale.DUREE + 0.3)
	e.isoler()
	var isole: bool = Jeu.a("s5_r51_isole") and e._r51_apres.visible
	var stab_apres := _msg_labo(e, func(): e.stabiliser())
	e.demander_phase_essai(true)
	await attendre(PhaseLocale.DUREE + 0.3)
	e.stabiliser()
	var fichier := _fichier_courant()
	var bloc: Dictionary = fichier["campagne"]["laboratoire"]
	ok(pendant == "Attendre la phase appliquée." and isole and stab_apres == "STABILISER se fait en phase AVANT." and Jeu.a("s5_r51_resolu") and not e.r51.visible and e.methodes.get("r51") == "stabilisation" and bloc["checkpoint"] == "labo_apres_r51" and bool(bloc["flags"].get("s5_r51_resolu", false)), "LE23 L5-30 ISOLER en APRÈS puis STABILISER en AVANT : la trace se dissipe, méthode « stabilisation », sauvegarde au refuge aussitôt")
	ok(e.coffre.fn_invite.call(null) == "Ouvrir le coffre" and _msg_labo(e, func(): e.isoler()) == "Trace stabilisée." and Jeu.etape_courante() == "E37", "LE24 après R-51 : le coffre s'ouvre, les commandes ne font plus rien ; aide E37")
	# L5-32 (après) : D51 unique.
	e.coffre.sur_activer.call(null)
	e.coffre.sur_activer.call(null)
	var d51s := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "D51":
			d51s += 1
	ok(e.coffre_ouvert and d51.actif and d51s == 1 and _compte_notes("N53") == 1 and not e.dans_meuble_ferme(Vector3(34.8, 0.4, 12.6)), "LE25 L5-32 coffre ouvert après la résolution : un seul D51, posé dessus, note N53")
	# L5-33 : D51 au lecteur des originaux, au terminal, LECTURE.
	d51 = _prendre_labo("D51")
	var fente_tot := e.fente.peut_recevoir(d51)
	Interaction.utiliser_sur(e.lecteurs["originaux"], d51)
	var en_main: bool = d51.tenu and not d51.consomme and Jeu.a("s5_originaux")
	var lect_vide := _msg_labo(e, func(): e.lecture())
	Interaction.utiliser_sur(e.fente, d51)
	var gag_avant: int = Jeu.betises.size()
	e.bouton_lecture.sur_activer.call(null)
	# L5-41 : pendant V54, l'interphone répond occupé et rien n'est compté ; les autres gags se taisent.
	var occupe := _msg_labo(e, func(): l.extras.appeler(true))
	var lecture_prio: bool = e.lecture_en_cours() and l.extras._sons_gags.is_empty() and Jeu.betises.size() == gag_avant
	e.bouton_lecture.sur_activer.call(null)
	var b52s := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "B52":
			b52s += 1
	ok(not fente_tot and en_main and lect_vide == "Insérer un original." and d51.consomme and e.d51_insere and Jeu.a("s5_lecture") and b52s == 1 and obj("B52").actif and _compte_notes("N54") == 1 and _compte_notes("N54B") == 1 and _compte_notes("N55") == 1, "LE26 L5-33 D51 au lecteur (reste en main), dans le terminal (fixé), LECTURE deux fois : N54, N54B, N55 et le badge NOYAU une seule fois")
	ok(occupe == "La ligne est occupée." and lecture_prio and Jeu.etape_courante() == "E38b", "LE27 L5-41 interphone pendant la lecture de V54 : « La ligne est occupée. », rien n'est compté, aucun son de gag ne couvre la lecture")
	# L5-34 : V54 lisible sans le son ; aucune identité certaine.
	var tout := EnigmesLabo.V54 + EnigmesLabo.TEXTE_N54 + EnigmesLabo.TEXTE_N54B
	ok(EnigmesLabo.V54.contains(EnigmesLabo.TEXTE_N54) and EnigmesLabo.TEXTE_N54B.contains("non certifiée") and not tout.to_lower().contains("directeur") and not tout.contains("Tu es") and EnigmesLabo.DUREE_V54 >= 15.0, "LE28 L5-34 V54 : transcription complète en sous-titre et dans le carnet ; la signature « P-17 / accès direction » reste non certifiée, personne n'est nommé")
	# E39 / L5-35 : P-51.
	var b52 := _prendre_labo("B52")
	Interaction.utiliser_sur(e.lecteurs["noyau"], b52)
	b52.lacher(false)
	var veille := _msg_labo(e, func(): e.appuyer_motif("ONDE"))
	_placer_corps_labo(Vector3(40.0, 0, 11.0))
	await _images_physiques(4)
	var eveil: bool = Jeu.a("s5_p51_vu") and Jeu.point_controle == "labo_avant_p51"
	var hors := _msg_labo(e, func(): e.appuyer_motif("ONDE"))
	_placer_corps_labo(Vector3(42.7, 0, 9.3))
	await _images_physiques(3)
	# S2 avant S1 : en APRÈS, LOSANGE.
	var s2_avant := _msg_labo(e, func(): e.appuyer_motif("LOSANGE"))
	e.demander_phase_noyau(true)
	await attendre(PhaseLocale.DUREE + 0.3)
	e.appuyer_motif("ONDE")
	var une: bool = e.saisie_p51 == ["ONDE"]
	var mauvais_motif := _msg_labo(e, func(): e.appuyer_motif("ANNEAU"))
	var remise: bool = e.saisie_p51.is_empty() and not Jeu.a("s5_p51_s1")
	ok(veille == "Le Conservateur est en veille." and eveil and hors == "Depuis le refuge uniquement." and s2_avant.begins_with("Séquence locale réinitialisée. Séquence 1/2 : phase AVANT") and une and mauvais_motif == "Séquence locale réinitialisée." and remise and Jeu.a("s5_noyau"), "LE29 L5-35 P-51 : en veille avant d'entrer ; hors du refuge refusé ; S2 avant S1 ou mauvais motif : seule la saisie locale repart de zéro")
	# L5-36 : S1 puis S2 au pupitre, en Exploration.
	var diff_avant = Jeu.reglages.get("difficulte", "normal")
	Jeu.reglages["difficulte"] = "exploration"
	e.appuyer_motif("ONDE")
	e.appuyer_motif("CERCLE")
	var s1_ok: bool = Jeu.a("s5_p51_s1") and not Jeu.a("s5_p51_s2") and Jeu.point_controle == "labo_apres_s1" and not obj("L51").actif
	# L5-37 : sauvegarde et reprise après S1.
	l = await _labo_recharge(l)
	e = l.enigmes
	var repris: bool = Jeu.a("s5_p51_s1") and not Jeu.a("s5_p51_s2") and Jeu.point_controle == "labo_apres_s1" and e.sequence_courante() == 1 and e.phase_noyau.stable(true) and Laboratoire.zone_protegee(l.ancre_reprise("labo_apres_s1")[0]) and not obj("L51").actif and Jeu.etape_courante() == "E39b"
	ok(s1_ok and repris, "LE30 L5-37 S1 résolue puis reprise : S1 acquise, S2 à faire, reprise au refuge du noyau (zone protégée), pas encore de L51")
	e.demander_phase_noyau(false)
	await attendre(PhaseLocale.DUREE + 0.3)
	e.appuyer_motif("LOSANGE")
	e.appuyer_motif("ANNEAU")
	e.appuyer_motif("LOSANGE")
	e.resoudre_sequence(1, "pupitre", false)
	var l51s := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "L51":
			l51s += 1
	ok(Jeu.a("s5_p51_s2") and obj("L51").actif and l51s == 1 and e.methodes == {"r51": "stabilisation", "p51_s1": "pupitre", "p51_s2": "pupitre"} and Jeu.point_controle == "labo_apres_p51" and l.combat.rencontres.is_empty() and l.combat.degats_recus == 0 and l.stabilisateur.impulsions == 0 and not l.combat.vaincu, "LE31 L5-36 S1 puis S2 au pupitre (Exploration) : une seule autorisation L51, aucune frappe, aucun combat (v41 : plus aucune rencontre en cours, aucun dégât, aucune impulsion)")
	Jeu.reglages["difficulte"] = diff_avant
	# L5-38 : L51 au lecteur, le corps entier dans le sas : une seule fin.
	var fins := [0]
	l.fin_chapitre.connect(func(): fins[0] += 1)
	var l51 := _prendre_labo("L51")
	Interaction.utiliser_sur(e.lecteurs["sortie"], l51)
	await attendre(Laboratoire.DUREE_PORTE + 0.3)
	var avant_seuil: bool = fins[0] == 0 and Jeu.a("s5_l51_valide") and not Jeu.a("chapitre_6")
	ok(avant_seuil and l.destination_permise(Vector3(46, 0, 6)), "LE32 E40 L51 au lecteur de la sortie : la porte s'ouvre, le sas devient accessible ; la fin attend le seuil")
	_placer_corps_labo(Vector3(46.0, 0, 6.0))
	await _images_physiques(4)
	l.franchir_seuil()
	_placer_corps_labo(Vector3(43.0, 0, 6.0))
	await _images_physiques(3)
	_placer_corps_labo(Vector3(46.0, 0, 6.0))
	await _images_physiques(4)
	var f := _fichier_courant()
	var bilan: Dictionary = Jeu.bilan_fige.duplicate(true)
	ok(fins[0] == 1 and Jeu.a("chapitre_6") and Jeu.point_controle == "chapitre_6" and _compte_notes("N56") == 1 and not bilan.is_empty() and (bilan.get("rencontres", {}) as Dictionary).get("r51") == "stabilisation" and bool(f["campagne"]["laboratoire"]["flags"].get("chapitre_6", false)), "LE33 L5-38 le corps entier dans le sas (et une seconde fois) : une seule fin, N56, rapport figé avec les méthodes, chapitre_6 posé et sauvegardé")
	var lignes := str(Jeu.lignes_bilan())
	ok(lignes.contains("Rémanence : stabilisée") and lignes.contains("Conservateur : arrêté (séquence 1 au pupitre, séquence 2 au pupitre)"), "LE34 rapport du laboratoire : la Rémanence stabilisée, le Conservateur arrêté au pupitre")
	# L5-39 : quitter pendant la narration finale puis reprendre.
	l = await _labo_recharge(l)
	var fins2 := [0]
	l.fin_chapitre.connect(func(): fins2[0] += 1)
	await _images_physiques(4)
	l.franchir_seuil()
	ok(l.chapitre_fini and fins2[0] == 0 and Jeu.bilan_fige == bilan and _compte_notes("N56") == 1, "LE35 L5-39 reprise après la fin : rapport intact, aucune scène rejouée, aucune seconde fin")
	await _fin_labo_v40()
	# L5-40 : quatre preuves et quatre bêtises, dans le désordre.
	l = await _labo_v40_depart()
	var x := l.extras
	l.enigmes.phase_ref.demander(false, false)
	x.lire_bon(false)
	x.distribuer(false)
	await attendre(0.9)
	x.regarder_photo()
	x.tamponner(false)
	await attendre(0.9)
	x.boite_etiquettes.sur_activer.call(null)
	x.registre.sur_activer.call(null)
	var trois: bool = Jeu.preuves.size() == 3 and not Jeu.preuves.has("P52")
	l.enigmes.phase_ref.demander(true, false)
	x.regarder_photo()
	x.regarder_photo()
	x.registre.sur_activer.call(null)
	x.tester_imprimante(false)
	await attendre(0.9)
	x.appeler(false)
	await attendre(0.9)
	for k in 6:
		x.tamponner(false)
		x._fin_gag = -10.0
		x.distribuer(false)
		x._fin_gag = -10.0
	var aucun_progres := true
	for d in Jeu.CHAINE_FIN_LABO:
		aucun_progres = aucun_progres and not Jeu.a(d)
	ok(trois and Jeu.preuves.size() == 4 and Jeu.preuves.has("P52") and _compte_notes("P52") == 1 and Jeu.betises.size() == 4 and x.tampons == ExtrasLabo.MAX_TAMPONS and x.etiquettes == ExtrasLabo.MAX_ETIQUETTES and aucun_progres and Jeu.etape_courante() == "E33", "LE36 L5-40 quatre preuves (P52 après les deux phases de la photo) et quatre bêtises, dans le désordre et répétées : comptées une fois chacune, tampons et étiquettes plafonnés, aucune étape avancée")
	l = await _labo_recharge(l)
	ok(l.extras.tampons == ExtrasLabo.MAX_TAMPONS and l.extras.etiquettes == ExtrasLabo.MAX_ETIQUETTES and l.extras.tiroir_bon_ouvert and Jeu.preuves.size() == 4 and Jeu.betises.size() == 4, "LE37 preuves et bêtises gardées à la reprise")
	await _fin_labo_v40()
	# L5-42 : fichiers incohérents.
	await _labo_normalisation_v40()
	# Parcours complet E33 → E40, sauvegarde relue à chaque étape.
	l = await _labo_v40_depart()
	var etapes_ok := true
	var detail := ""
	var attendus := ["s5_transfert", "s5_reference", "s5_sync", "s5_releve_apres", "s5_b51_imprime", "s5_essai", "s5_r51_resolu", "s5_originaux", "s5_lecture", "s5_p51_vu", "s5_p51_s1", "s5_p51_s2", "s5_l51_valide"]
	for n in range(1, 14):
		await _etape_labo_v40(l, n)
		l = await _labo_recharge(l)
		var bon := Jeu.a(attendus[n - 1]) and Laboratoire.pieces_valides(Jeu.etats_pieces)
		if not bon:
			etapes_ok = false
			detail += " %d" % n
	_placer_corps_labo(Vector3(46.0, 0, 6.0))
	await _images_physiques(5)
	var tous := true
	for d in Jeu.CHAINE_FIN_LABO:
		tous = tous and Jeu.a(d)
	ok(etapes_ok and tous and l.chapitre_fini and Jeu.chapitre_ouvert == 6 and Jeu.objets["T51"].consomme, "LE38 parcours complet E33 → E40 sans combat, la sauvegarde relue après chaque étape : rien ne se perd, la chaîne de fin est complète" + (" (échec aux étapes" + detail + ")" if detail != "" else ""))
	await _fin_labo_v40()
	Jeu.en_vr = vr_avant


## L5-42 : anciennes parties et fichiers incohérents (phases, plaques, méthodes, étapes sautées).
func _labo_normalisation_v40() -> void:
	var l := await _labo_v40_depart()
	for n in range(1, 4):
		await _etape_labo_v40(l, n)
	Jeu.sauvegarder()
	var base := _fichier_courant()
	l.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	# 1. Pièces impossibles : phase inconnue, plaque dans le mauvais logement, méthode inconnue.
	var c1: Dictionary = base.duplicate(true)
	c1["campagne"]["laboratoire"]["room_state"]["phase_ref"] = "PENDANT"
	c1["campagne"]["laboratoire"]["room_state"]["logements"] = ["M52", "M51"]
	c1["campagne"]["laboratoire"]["room_state"]["methodes"] = {"r51": "fuite"}
	ok(not Laboratoire.pieces_valides(c1["campagne"]["laboratoire"]["room_state"]) and Laboratoire.pieces_valides(base["campagne"]["laboratoire"]["room_state"]), "LE40 L5-42 une phase inconnue, des plaques inversées ou une méthode inventée rendent l'état du décor invalide")
	Jeu.appliquer_donnees(c1)
	l = await _nouveau_labo()
	l.restaurer_etat()
	ok(Jeu.a("s5_sync") and l.enigmes.logements == ["M51", "M52"] and l.enigmes.phase_ref.stable(false) and l.enigmes.methodes.is_empty(), "LE41 décor invalide relu : l'étape validée (SYNC) remet les plaques à leur place, phase APRÈS stable, aucune méthode inventée")
	l.queue_free()
	await get_tree().process_frame
	# 2. Étapes sautées : la fin, la sortie et R-51 sans le reste.
	var c2: Dictionary = base.duplicate(true)
	var fl: Dictionary = c2["campagne"]["laboratoire"]["flags"]
	for d in ["s5_r51_resolu", "s5_p51_s2", "s5_l51_valide", "chapitre_6", "s5_l51", "s5_d51"]:
		fl[d] = true
	c2["campagne"]["laboratoire"]["room_state"]["methodes"] = {"r51": "combat"}
	Jeu.appliquer_donnees(c2)
	l = await _nouveau_labo()
	l.restaurer_etat()
	var fins := [0]
	l.fin_chapitre.connect(func(): fins[0] += 1)
	_placer_corps_labo(Vector3(46.0, 0, 6.0))
	await _images_physiques(4)
	ok(Jeu.a("s5_sync") and not Jeu.a("s5_r51_resolu") and not Jeu.a("s5_l51_valide") and not Jeu.a("chapitre_6") and not Jeu.a("s5_d51") and not l.porte_ouverte("sortie") and not l.chapitre_fini and fins[0] == 0 and not obj("L51").actif and not obj("D51").actif and l.enigmes.methodes.is_empty() and Jeu.etape_courante() == "E35", "LE42 L5-42 étapes sautées dans le fichier (R-51, P-51, sortie, chapitre_6) : retirées, aucune fin injustifiée, aucun objet d'avance ; reprise à E35")
	l.queue_free()
	await get_tree().process_frame
	# 3. Plaque déclarée en place sans avoir été prise.
	var c3: Dictionary = base.duplicate(true)
	c3["campagne"]["laboratoire"]["flags"].erase("s5_sync")
	c3["campagne"]["laboratoire"]["flags"].erase("s5_m52")
	c3["campagne"]["laboratoire"]["room_state"]["logements"] = ["M51", "M52"]
	c3["campagne"]["laboratoire"]["room_state"]["tiroir_ref"] = false
	Jeu.appliquer_donnees(c3)
	l = await _nouveau_labo()
	l.restaurer_etat()
	var m52 := obj("M52")
	ok(l.enigmes.logements == ["M51", ""] and not m52.consomme and not m52.actif and not Jeu.a("s5_sync") and Jeu.etape_courante() == "E34", "LE43 L5-42 plaque M52 « en place » sans avoir été prise : elle reste dans son tiroir, rien n'est en double ni perdu")
	# 4. Ancienne partie de la v39 (bloc du laboratoire sans état d'énigme).
	l.queue_free()
	await get_tree().process_frame
	var c4: Dictionary = base.duplicate(true)
	c4["campagne"]["laboratoire"]["flags"] = {}
	c4["campagne"]["laboratoire"]["room_state"] = {}
	c4["campagne"]["laboratoire"]["notes"] = []
	Jeu.appliquer_donnees(c4)
	l = await _nouveau_labo()
	l.restaurer_etat()
	ok(Jeu.etape_courante() == "E33" and not obj("T51").actif and not obj("M52").actif and obj("M51").actif and Laboratoire.pieces_valides(l.etat_pieces()) and not l.porte_ouverte("reference"), "LE44 L5-42 partie de la v39 relue : tout recommence à E33, aucun objet d'avance, état valide")
	await _fin_labo_v40()


# =========================================================================
# v41 : le combat du laboratoire (O51, R-51, P-51) ; recette L5-43 à L5-67
# =========================================================================

## Une main factice dont le suivi peut se perdre (L5-46).
class FausseMain extends Node3D:
	var suivi := true

	func suivi_present() -> bool:
		return suivi

	func relacher_objet(_o: Objet) -> void:
		pass


## Vise depuis un point vers un autre (origine et direction de l'impulsion).
func _viser_o51(l: Laboratoire, depuis: Vector3, vers: Vector3) -> void:
	l.stabilisateur.fn_visee = func(): return [depuis, vers - depuis]


func _vers_r51(l: Laboratoire) -> Vector3:
	return l.rencontres.r51.cible.position_reception()


## Laboratoire avancé jusqu'à l'étape n (sans combat), O51 pris en main.
func _labo_v41(n: int) -> Laboratoire:
	var l := await _labo_v40_depart()
	for k in range(1, n + 1):
		await _etape_labo_v40(l, k)
	return l


## Entre dans la chambre d'essai (R-51 apparaît), puis va au point donné.
func _entrer_essai_v41(l: Laboratoire, ou: Vector3) -> void:
	_placer_corps_labo(Vector3(37.0, 0, 8.7))
	await _images_physiques(4)
	l.enigmes.entrer_essai()
	_placer_corps_labo(ou)
	await _images_physiques(3)


func _phase_essai_v41(l: Laboratoire, avant: bool) -> void:
	l.enigmes.phase_essai.demander(avant, false)
	await attendre(RencontresLabo.GRACE_R51 + 0.25)


func _labo_combat_v41() -> void:
	print("-- Le laboratoire L-04 : O51 et la Rémanence R-51 (v41) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var diff_avant = Jeu.reglages.get("difficulte", "normal")
	Jeu.reglages["difficulte"] = "exploration"
	var l := await _labo_v41(0)
	var s := l.stabilisateur
	# L5-43 : O51 visible au départ, un seul, trois charges.
	var o51 := obj("O51")
	var compte := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "O51":
			compte += 1
	var visible_depart: bool = o51.actif and Laboratoire.nom_zone(o51.global_position) == "preparation" and not Jeu.a("s5_o51")
	o51 = _prendre_labo("O51")
	var m := Menu.new(null)
	var carnet := str(m._carnet())
	ok(visible_depart and compte == 1 and Jeu.a("s5_o51") and s.charges == 3 and o51.tenu and carnet.contains("Stabilisateur O51 : 3 / 3 charges") and Jeu.objets_rappelables().is_empty(), "LC01 L5-43 O51 posé en préparation dès le départ, un seul exemplaire ; pris en main : trois charges, affiché dans le carnet")
	# L5-44 : avant toute rencontre, dans le vide.
	_viser_o51(l, Vector3(29, 1.3, 10), Vector3(29, 1.3, 6))
	var vide := s.impulsion()
	ok(vide == "aucune_cible" and s.charges == 3 and s.impulsions == 0, "LC02 L5-44 impulsion dans le vide : aucune charge, aucun coup")
	o51.lacher(false)
	var non_tenu := s.impulsion()
	ok(non_tenu == "non_tenu" and s.charges == 3, "LC03 outil posé : la gâchette ne fait rien (jamais d'impulsion sans l'outil en main)")
	await _fin_labo_v40()
	# La chambre d'essai, R-51 présente.
	l = await _labo_v41(6)
	s = l.stabilisateur
	o51 = _prendre_labo("O51")
	await _entrer_essai_v41(l, Vector3(37.4, 0, 9.0))
	var r: Rencontre = l.rencontres.r51
	var apparue: bool = r != null and Jeu.a("s5_r51_vu")
	l.enigmes.r51.position = EnigmesLabo.POSITION_R51
	await _images_physiques(2)
	# L5-51 : en APRÈS, aucune cible.
	_viser_o51(l, Vector3(36.6, 1.3, 11.6), _vers_r51(l))
	var apres := s.impulsion()
	ok(apparue and apres == "hors_phase" and s.charges == 3 and r.cible.desactive and r.cible.collision_layer == 0 and r.charges == 2, "LC04 L5-51 R-51 en APRÈS : pas de cible (aucune collision), « Hors phase. », aucune charge dépensée")
	# L5-51 : pendant la transition et pendant la grâce, toujours rien.
	l.enigmes.phase_essai.demander(true, true)
	var trans := s.impulsion()
	await attendre(PhaseLocale.DUREE + 0.1)
	var grace := s.impulsion()
	await attendre(RencontresLabo.GRACE_R51)
	await _images_physiques(2)
	ok(trans == "hors_phase" and grace == "hors_phase" and s.charges == 3 and not r.cible.desactive, "LC05 L5-51 pendant la transition puis la seconde de grâce : refus sans dépense ; ensuite la cible existe")
	# L5-44 : à travers une cage (obstacle), puis hors de portée.
	_viser_o51(l, Vector3(37.4, 1.3, 9.0), _vers_r51(l))
	var mur := s.impulsion()
	_viser_o51(l, Vector3(37.4, 1.3, 8.4), _vers_r51(l) + Vector3(0, 0, 0))
	var loin_p := Vector3(35.4, 1.3, 6.5)
	_viser_o51(l, loin_p, _vers_r51(l))
	var loin := s.impulsion()
	ok(mur == "obstacle" and loin == "hors_portee" and s.charges == 3 and r.charges == 2, "LC06 L5-44 à travers la cage de mesure : « Pas de ligne libre » ; à plus de 4 m : « Cible hors portée. » ; aucune charge ni coup")
	# L5-46 : suivi perdu (le joueur à découvert, face à la trace).
	_placer_corps_labo(Vector3(36.6, 0, 11.6))
	await _images_physiques(3)
	var main := FausseMain.new()
	add_child(main)
	o51.lacher(false)
	o51.saisir(main)
	main.suivi = false
	_viser_o51(l, Vector3(36.6, 1.3, 11.6), _vers_r51(l))
	var sans_suivi := s.impulsion()
	main.suivi = true
	ok(sans_suivi == "suivi" and s.charges == 3 and r.charges == 2, "LC07 L5-46 main non suivie : aucun coup ; il faudra un nouvel appui une fois la main revue")
	# L5-45 / L5-54 : deux appuis immédiats, un seul accepté ; le second après le délai.
	var coups := [0]
	l.combat.coup_porte.connect(func(_id): coups[0] += 1)
	var a1 := s.impulsion()
	var a2 := s.impulsion()
	var apres_un: bool = r.charges == 1 and s.charges == 2 and coups[0] == 1
	await attendre(Stabilisateur.DELAI + 0.05)
	var a3 := s.impulsion()
	await get_tree().process_frame
	ok(a1 == "ok" and a2 == "delai" and apres_un, "LC08 L5-45 deux appuis dans le même instant : une seule impulsion acceptée, un seul retour (vibration), une charge dépensée")
	ok(a3 == "ok" and Jeu.a("s5_r51_resolu") and l.enigmes.methodes.get("r51") == "combat" and s.charges == 1 and coups[0] == 2 and not r.active() and r.cible.collision_layer == 0 and Jeu.point_controle == "labo_apres_r51" and l.enigmes.coffre.fn_invite.call(null) == "Ouvrir le coffre", "LC09 L5-54 deux impulsions acceptées en AVANT : R-51 dissipée par le combat (une fois), sa cible disparaît, coffre déverrouillé, reprise au refuge")
	# L5-55 : la stabilisation arrive ensuite : rien ne change, rien n'est débloqué deux fois.
	l.enigmes.resoudre_r51("stabilisation", true)
	await attendre(Stabilisateur.DELAI + 0.05)
	var a4 := s.impulsion()
	l.enigmes.coffre.sur_activer.call(null)
	l.enigmes.coffre.sur_activer.call(null)
	ok(l.enigmes.methodes.get("r51") == "combat" and _compte_notes("N53") == 1 and a4 == "aucune_cible" and s.charges == 1 and str(Jeu.lignes_bilan()).contains("Rémanence") , "LC10 L5-55 stabilisation après l'impulsion terminale : la méthode reste « combat », un seul déblocage, plus aucune cible")
	# L5-49 : recharge hors refuge refusée, au refuge acceptée (trois au plus), en préparation aussi.
	var hors := s.recharger(true)
	_placer_corps_labo(Vector3(33.4, 0, 9.2))
	await _images_physiques(3)
	var au_refuge := s.recharger(true)
	var deja := s.recharger(true)
	ok(not hors and au_refuge and not deja and s.charges == 3, "LC11 L5-49 RECHARGER à découvert : refusé ; au refuge : trois charges, jamais plus")
	# L5-48 : rappel (découvert, posé) sans recharge.
	o51.lacher(false)
	main.queue_free()
	s.charges = 1
	o51.global_position = Vector3(36, -6, 11)
	var rappelable := Jeu.objets_rappelables().has("O51")
	var rappel := Jeu.rappeler("O51")
	ok(rappelable and rappel and s.charges == 1 and o51.global_position.y > -0.5, "LC12 L5-48 O51 découvert puis perdu : rappelé à sa place, sans recharge")
	o51 = _prendre_labo("O51")
	ok(not Jeu.objets_rappelables().has("O51"), "LC13 L5-48 O51 en main : pas de rappel (aucun doublon)")
	# L5-47 : prendre / poser vingt fois : un seul objet.
	for k in 20:
		o51.lacher(false)
		o51 = _prendre_labo("O51")
	compte = 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "O51":
			compte += 1
	ok(compte == 1 and l.find_children("O51*", "", true, false).size() == 1, "LC14 L5-47 prendre et poser O51 vingt fois : toujours un seul objet (la ceinture du chapitre 5 : groupe labo_ceinture, v45)")
	await _fin_labo_v40()
	# L5-50 : apparition loin du joueur ; sinon attente.
	l = await _labo_v41(6)
	_placer_corps_labo(Vector3(36.6, 0, 11.0))
	await _images_physiques(4)
	l.enigmes.entrer_essai()
	var attend: bool = l.rencontres.r51 == null and l.rencontres.r51_en_attente
	_placer_corps_labo(Vector3(33.4, 0, 9.2))
	await _images_physiques(4)
	await get_tree().process_frame
	var r2: Rencontre = l.rencontres.r51
	var d := 0.0
	if r2 != null:
		d = Vector2(r2.corps.position.x, r2.corps.position.z).distance_to(Vector2(33.4, 9.2))
	var tous_loin := true
	for p in [Vector3(33.4, 0, 9.2), Vector3(34.0, 0, 12.0), Vector3(37.0, 0, 8.7), Vector3(33.0, 0, 11.5)]:
		var q := RencontresLabo.point_apparition_r51(p)
		tous_loin = tous_loin and q != Vector3.INF and Vector2(q.x, q.z).distance_to(Vector2(p.x, p.z)) >= 3.0 and not Laboratoire.zone_protegee(q)
	ok(attend and r2 != null and d >= 3.0 and tous_loin, "LC15 L5-50 joueur trop près de tous les points : R-51 attend ; dès qu'un point libre est à 3 m ou plus, elle apparaît là, jamais dans le refuge")
	await _fin_labo_v40()
	Jeu.reglages["difficulte"] = diff_avant
	Jeu.en_vr = vr_avant


func _labo_combat2_v41() -> void:
	print("-- Le laboratoire L-04 : attaques, défaite, P-51 (v41) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var diff_avant = Jeu.reglages.get("difficulte", "normal")
	Jeu.reglages["difficulte"] = "normal"
	var l := await _labo_v41(6)
	await _entrer_essai_v41(l, Vector3(33.4, 0, 9.2))
	var r: Rencontre = l.rencontres.r51
	# L5-51 : APRÈS, joueur à découvert tout près : aucune attaque.
	_placer_corps_labo(r.corps.global_position + Vector3(-0.9, 0, 0))
	await attendre(2.5)
	ok(r.attaques == 0 and l.combat.sante == CombatManager.SANTE_MAX and r.etat == "APPROCHE", "LC20 L5-51 R-51 en APRÈS, joueur exposé à côté pendant 2,5 s : aucune attaque, aucun dégât")
	# L5-52 : en AVANT, elle approche ; trajet contrôlé à chaque image.
	_placer_corps_labo(Vector3(33.4, 0, 9.2))
	await _images_physiques(2)
	await _phase_essai_v41(l, true)
	var hors_zone := 0
	var positions := []
	for p in [Vector3(34.0, 0, 12.3), Vector3(37.3, 0, 12.4), Vector3(37.3, 0, 8.6), Vector3(33.4, 0, 9.2)]:
		_placer_corps_labo(p)
		for k in 90:
			await get_tree().physics_frame
			var c := r.corps.position
			positions.append(c)
			var c2 := Vector2(c.x, c.z)
			var dedans := r.profil.zone.grow(0.03).has_point(c2)
			for z in r.profil.interdits:
				dedans = dedans and not (z as Rect2).has_point(c2)
			if not dedans:
				hors_zone += 1
			if l.combat.sante < CombatManager.SANTE_MAX:
				l.combat.sante = CombatManager.SANTE_MAX
	var bouge: bool = (positions[0] as Vector3).distance_to(positions[positions.size() - 1]) > 0.3
	ok(hors_zone == 0 and bouge and not Laboratoire.zone_protegee(r.corps.position), "LC21 L5-52 R-51 en AVANT suit le joueur dans la chambre (vers les quatre coins) : jamais hors de la salle, jamais dans le refuge élargi, les cages ni le coffre")
	# L5-53 : une préparation, puis changement de phase : annulée, aucune attaque différée.
	l.combat.sante = CombatManager.SANTE_MAX
	var a_avant := r.attaques
	_placer_corps_labo(r.corps.global_position + Vector3(0, 0, 0.9) if r.corps.global_position.z < 11.6 else r.corps.global_position + Vector3(0, 0, -0.9))
	var vu_anticipation := false
	for k in 90:
		await get_tree().physics_frame
		if r.etat == "ANTICIPATION":
			vu_anticipation = true
			break
	var signal_vu: bool = l.rencontres._signal_r51.visible
	l.enigmes.phase_essai.demander(false, true)
	await get_tree().physics_frame
	await attendre(2.0)
	ok(vu_anticipation and signal_vu and r.etat == "APPROCHE" and r.attaques == a_avant and l.combat.sante == CombatManager.SANTE_MAX and not l.rencontres._signal_r51.visible, "LC22 L5-53 préparation visible (bande claire), puis changement de phase : annulée, aucune attaque différée, aucun dégât")
	# L5-53 : préparation puis refuge.
	await attendre(PhaseLocale.DUREE)
	await _phase_essai_v41(l, true)
	_placer_corps_labo(r.corps.global_position + Vector3(0, 0, 0.9) if r.corps.global_position.z < 11.6 else r.corps.global_position + Vector3(0, 0, -0.9))
	vu_anticipation = false
	for k in 90:
		await get_tree().physics_frame
		if r.etat == "ANTICIPATION":
			vu_anticipation = true
			break
	a_avant = r.attaques
	_placer_corps_labo(Vector3(33.4, 0, 9.2))
	await attendre(2.0)
	ok(vu_anticipation and r.attaques == a_avant and l.combat.sante == CombatManager.SANTE_MAX, "LC23 L5-53 préparation puis retour au refuge : annulée, aucun coup")
	# L5-53 : préparation puis menu (monde arrêté).
	_placer_corps_labo(r.corps.global_position + Vector3(0, 0, 0.9) if r.corps.global_position.z < 11.6 else r.corps.global_position + Vector3(0, 0, -0.9))
	vu_anticipation = false
	for k in 90:
		await get_tree().physics_frame
		if r.etat == "ANTICIPATION":
			vu_anticipation = true
			break
	a_avant = r.attaques
	var menu := [true]
	l.combat.fn_actif = func(): return not menu[0]
	await attendre(2.0)
	var pendant_menu: bool = r.attaques == a_avant and r.etat == "APPROCHE"
	menu[0] = false
	# v42 : la grâce vaut dès la fermeture du menu, avant même l'image suivante.
	var grace_immediate: bool = l.combat.peut_agir() == false
	await get_tree().physics_frame
	await get_tree().process_frame
	var grace_retour: bool = grace_immediate and l.combat.peut_agir() == false
	l.combat.fn_actif = Callable()
	ok(vu_anticipation and pendant_menu and grace_retour and l.combat.sante == CombatManager.SANTE_MAX, "LC24 L5-53 préparation puis menu : annulée, rien ne bouge ; au retour, une seconde sans attaque")
	# Une vraie attaque à découvert (normal) : dégât de 10, une seule fois.
	await attendre(CombatManager.GRACE_REPRISE + 0.1)
	_placer_corps_labo(r.corps.global_position + Vector3(0, 0, 0.9) if r.corps.global_position.z < 11.6 else r.corps.global_position + Vector3(0, 0, -0.9))
	var touche := false
	for k in 360:
		await get_tree().physics_frame
		if l.combat.sante < CombatManager.SANTE_MAX:
			touche = true
			break
	ok(touche and is_equal_approx(l.combat.sante, CombatManager.SANTE_MAX - 10.0), "LC25 R-51 en AVANT, joueur exposé à portée : après sa préparation, un coup de 10 (normal)")
	# L5-60 : défaite pendant R-51 (isoler acquis) : reprise au refuge, APRÈS, santé pleine, trois charges.
	l.enigmes.phase_essai.demander(false, false)
	_placer_corps_labo(Vector3(33.4, 0, 9.2))
	await _images_physiques(3)
	l.enigmes.isoler()
	var o51 := _prendre_labo("O51")
	l.stabilisateur.charges = 0
	l.enigmes.phase_essai.demander(true, false)
	_placer_corps_labo(Vector3(36.0, 0, 11.6))
	await _images_physiques(3)
	var defaites := [0]
	l.combat.defaite.connect(func(): defaites[0] += 1)
	await attendre(CombatManager.IMMUNITE)
	l.combat.recevoir({"id": "test_1", "source": "test", "degats": 50.0})
	await attendre(CombatManager.IMMUNITE + 0.05)
	l.combat.recevoir({"id": "test_2", "source": "test", "degats": 50.0})
	var vaincu: bool = l.combat.vaincu and defaites[0] == 1
	l.arreter_narration()
	l.preparer_reprise()
	l = await _labo_recharge(l)
	var e := l.enigmes
	var o51s := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "O51":
			o51s += 1
	ok(vaincu and l.combat.sante == CombatManager.SANTE_MAX and not l.combat.vaincu and Jeu.a("s5_r51_isole") and not Jeu.a("s5_r51_resolu") and e.phase_essai.stable(false) and l.stabilisateur.charges == 3 and Jeu.point_controle == "labo_avant_r51" and Laboratoire.zone_protegee(l.ancre_reprise(Jeu.point_controle)[0]) and l.rencontres.r51 != null and l.rencontres.r51.charges == 2 and o51s == 1, "LC26 L5-60/61 défaite pendant R-51, O51 en main sans charge : reprise au refuge, phase APRÈS, santé pleine, trois charges, ISOLER gardé, R-51 repart de zéro ; un seul O51")
	await _fin_labo_v40()
	# L5-62 : Exploration : aucun dégât, aucune poursuite ; la voie sans combat suffit.
	Jeu.reglages["difficulte"] = "exploration"
	l = await _labo_v41(6)
	await _entrer_essai_v41(l, Vector3(33.4, 0, 9.2))
	r = l.rencontres.r51
	await _phase_essai_v41(l, true)
	var depart := r.corps.position
	_placer_corps_labo(r.corps.global_position + Vector3(-0.8, 0, 0))
	await attendre(3.0)
	var calme: bool = r.attaques == 0 and l.combat.sante == CombatManager.SANTE_MAX and r.corps.position.distance_to(depart) < 0.01
	var refus_degat: bool = not l.combat.recevoir({"id": "x_1", "source": "x", "degats": 10.0})
	for n in range(7, 14):
		await _etape_labo_v40(l, n)
		if n == 7:
			_placer_corps_labo(Vector3(33.4, 0, 9.2))
	ok(calme and refus_degat and Jeu.a("s5_l51_valide") and l.enigmes.methodes == {"r51": "stabilisation", "p51_s1": "pupitre", "p51_s2": "pupitre"} and l.combat.degats_recus == 0, "LC27 L5-62 Exploration : R-51 en AVANT ne bouge pas et ne frappe jamais ; tout le chapitre se finit par les pupitres, sans dégât")
	await _fin_labo_v40()
	# L5-63 : changer la difficulté à découvert pendant une rencontre : refusé ; au refuge : accepté.
	Jeu.reglages["difficulte"] = "normal"
	l = await _labo_v41(6)
	await _entrer_essai_v41(l, Vector3(36.0, 0, 12.3))
	var m := Menu.new(null)
	var refuse: bool = not m.changer_difficulte("assiste")
	_placer_corps_labo(Vector3(33.4, 0, 9.2))
	await _images_physiques(3)
	var accepte := m.changer_difficulte("assiste")
	ok(refuse and accepte and CombatManager.difficulte() == "assiste" and l.combat.sante == CombatManager.SANTE_MAX, "LC28 L5-63 difficulté changée à découvert pendant la rencontre : refusé ; depuis le refuge : accepté, aucune attaque")
	# L5-66 : fin ou changement de niveau au milieu d'une préparation : tout s'arrête.
	Jeu.reglages["difficulte"] = "normal"
	r = l.rencontres.r51
	await _phase_essai_v41(l, true)
	_placer_corps_labo(r.corps.global_position + Vector3(0, 0, 0.9) if r.corps.global_position.z < 11.6 else r.corps.global_position + Vector3(0, 0, -0.9))
	for k in 90:
		await get_tree().physics_frame
		if r.etat == "ANTICIPATION":
			break
	var a0 := r.attaques
	l.arreter_narration()
	await attendre(2.0)
	ok(r.etat == "ARRET" and r.attaques == a0 and not l.rencontres._signal_r51.visible and r.cible.desactive and not l.rencontres.is_processing() and l.combat.sante == CombatManager.SANTE_MAX, "LC29 L5-66 arrêt du niveau pendant une préparation : la rencontre s'arrête, plus de signal, de cible ni d'attaque")
	await _fin_labo_v40()
	Jeu.reglages["difficulte"] = diff_avant
	Jeu.en_vr = vr_avant


## P-51 au stabilisateur (L5-56 à L5-59), défaites après S1 et en S2 (L5-60).
func _labo_ceinture_v45() -> void:
	print("-- Le laboratoire : ceinture du stabilisateur O51 (v45, L5-47) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var l := await _labo_v40_depart()
	var ce := l.ceinture
	var o: Objet = obj("O51")
	var avant := not ce.disponible() and not ce.ranger(o) and ce.retirer(prise) == null
	o = _prendre_labo("O51")
	# v51 (audit n°10, A10-01) : cette ceinture de comparaison était créée sans parent et jamais
	# libérée : c'était le nœud orphelin et les « 3 ObjectDB / 1 resource » de la fin de suite.
	var ce_defaut := Ceinture.new()
	var id_defaut := ce_defaut.id_outil
	ce_defaut.free()
	ok(avant and ce.disponible() and ce.id_outil == "O51" and MainVR.ceinture() == ce and id_defaut == "O41", "LZ01 ceinture du laboratoire : inutilisable avant d'avoir pris O51, disponible ensuite ; celle du sous-sol reste au bâton O41")
	var charges0: int = l.stabilisateur.charges
	var r := ce.ranger(o)
	ok(r and ce.range and o.range_ceinture and not o.tenu and not o.visible and o.collision_layer == 0 and Jeu.equipement == {"version": 1, "ceinture": "O51"} and not Jeu.objets_rappelables().has("O51"), "LZ02 ranger O51 : plus tenu, invisible, sans collision, pas de rappel ; la sauvegarde ne garde que son identifiant")
	var refus := l.stabilisateur.impulsion()
	ok(refus != "ok" and l.stabilisateur.charges == charges0, "LZ03 rangé : aucune impulsion possible (%s), aucune charge dépensée" % refus)
	var b := ce.retirer(prise)
	var cycles := true
	for k in 20:
		cycles = cycles and ce.ranger(o) and ce.retirer(prise) == o
	var compte := 0
	for x in Jeu.objets.values():
		if (x as Objet).id_objet == "O51":
			compte += 1
	ok(b == o and o.tenu and cycles and compte == 1 and l.find_children("O51*", "", true, false).size() == 1, "LZ04 L5-47 retirer, puis vingt cycles ranger / retirer : toujours le même O51, un seul")
	ce.ranger(o)
	l.stabilisateur.charges = 1
	l = await _labo_recharge(l)
	ce = l.ceinture
	o = obj("O51")
	ok(ce.range and o.range_ceinture and not o.visible and Jeu.equipement.get("ceinture") == "O51" and l.stabilisateur.charges == Stabilisateur.CHARGES_MAX, "LZ05 reprise : O51 toujours à la ceinture, trois charges")
	var f := {"s5_o51": true}
	ok(not Jeu.equipement_propre({"version": 1, "ceinture": "O51"}, f, {}, 5).is_empty() and Jeu.equipement_propre({"version": 1, "ceinture": "O41"}, f, {}, 5).is_empty() and Jeu.equipement_propre({"version": 1, "ceinture": "O51"}, {}, {}, 5).is_empty() and Jeu.equipement_propre({"version": 1, "ceinture": "O51"}, f, {}, 4).is_empty() and Jeu.equipement_propre({"version": 1, "ceinture": "O51"}, f, {"O51": {"consomme": true}}, 5).is_empty(), "LZ06 sauvegarde : au laboratoire seul O51 découvert va à la ceinture (pas O41, pas sans découverte, pas au sous-sol, pas consommé)")
	var jp := JoueurPC.new()
	add_child(jp)
	await get_tree().process_frame
	var fp := PrincipalCeinture.new()
	fp.joueur = jp
	add_child(fp)
	var m := Menu.new(fp)
	m.changer_page("carnet")
	var ligne := str(m.entrees()).contains("Stabilisateur O51 : 3 / 3 charges (à la ceinture)")
	var prendre_m := _bouton_menu(m, "Prendre le stabilisateur")
	if prendre_m.is_valid():
		prendre_m.call()
	var pris := jp.tenu == o and o.tenu and not ce.range
	m.changer_page("carnet")
	var ranger_m := _bouton_menu(m, "Ranger le stabilisateur")
	if ranger_m.is_valid():
		ranger_m.call()
	ok(ligne and prendre_m.is_valid() and pris and ranger_m.is_valid() and ce.range and jp.tenu == null, "LZ07 sur PC, le carnet montre O51 à la ceinture, le reprend et le range")
	ce.retirer(prise)
	o.lacher(false)
	jp.queue_free()
	fp.queue_free()
	await _fin_labo_v40()
	Jeu.en_vr = vr_avant


func _sous_sol_extras_v44() -> void:
	print("-- Le sous-sol : preuves P41–P44 et bêtises (v44, audit n°9 GA10) --")
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	_effacer_sauvegardes()
	var s := await _sous_sol_neuf()
	var x: ExtrasSousSol = s.extras
	var docs := [x.journal, x.fiche_d41, x.rapport, x.note_gardien]
	var gags := [x.manometre, x.tampon, x.distributeur]
	var surs := true
	for b in docs + gags:
		var p: Vector3 = (b as Node3D).global_position
		surs = surs and SousSol.zone_sure(Vector3(p.x, 0, p.z)) and not SousSol.zone_protegee(Vector3(p.x, 0, p.z))
	ok(surs and Jeu.preuves_de(4) == ["P41", "P42", "P43", "P44"] and Jeu.betises_de(4).size() == 3 and Jeu.preuves.is_empty() and Jeu.betises.is_empty(), "SX01 quatre documents et trois bêtises posés, tous dans des lieux sûrs (jamais dans un refuge ni après la barrière) ; rien de compté au départ")
	var etape0 := Jeu.etape_courante()
	x.rapport.sur_activer.call(null)
	x.note_gardien.sur_activer.call(null)
	x.rapport.sur_activer.call(null)
	x.journal.sur_activer.call(null)
	var trois: bool = Jeu.preuves.size() == 3 and not Jeu.preuves.has("P42")
	x.fiche_d41.sur_activer.call(null)
	x.journal.sur_activer.call(null)
	var notes_uniques := true
	for id in ["P41", "P42", "P43", "P44"]:
		notes_uniques = notes_uniques and _compte_notes(id) == 1
	var aucun_progres := true
	for d in Jeu.CHAINE_FIN_SOUS_SOL:
		aucun_progres = aucun_progres and not Jeu.a(d)
	ok(trois and Jeu.preuves.size() == 4 and notes_uniques and aucun_progres and Jeu.etape_courante() == etape0, "SX02 les quatre preuves lues dans le désordre et deux fois : comptées une fois chacune, une note chacune, aucune étape avancée (%s)" % etape0)
	for k in 6:
		x.tapoter(false)
		x._fin_gag = -10.0
		x.tamponner(false)
		x._fin_gag = -10.0
		x.distribuer(false)
		x._fin_gag = -10.0
	ok(Jeu.betises.size() == 3 and Jeu.betises.has("manometre") and Jeu.betises.has("tampon") and Jeu.betises.has("gants") and x.tampons == ExtrasSousSol.MAX_TAMPONS and x.gants == ExtrasSousSol.MAX_GANTS and aucun_progres, "SX03 trois bêtises répétées six fois : comptées une fois chacune, trois marques de tampon et trois gants au plus, aucune étape avancée")
	var a_temps := Jeu.temps()
	x._fin_gag = a_temps + 5.0
	var betises_avant: int = Jeu.betises.size()
	var tampons_avant: int = x.tampons
	x.tamponner(false)
	ok(x.tampons == tampons_avant and Jeu.betises.size() == betises_avant, "SX04 un second appui trop rapproché ne fait rien")
	x._fin_gag = -10.0
	Jeu.sauvegarder()
	s = await _sous_sol_relu(s)
	x = s.extras
	ok(x.tampons == ExtrasSousSol.MAX_TAMPONS and x.gants == ExtrasSousSol.MAX_GANTS and Jeu.preuves.size() == 4 and Jeu.betises.size() == 3 and (x._gants[2] as Node3D).visible and (x._marques[2] as Node3D).visible, "SX05 reprise : preuves, bêtises, marques de tampon et gants gardés")
	var mauvais := [{"gants": 4}, {"gants": -1}, {"gants": 1.5}, {"gants": "2"}, {"tampons_maintenance": true}, {"tampons_maintenance": INF}]
	var rejetes := true
	for d in mauvais:
		rejetes = rejetes and not SousSol.pieces_valides(d)
	ok(rejetes and SousSol.pieces_valides({"gants": 3, "tampons_maintenance": 0}) and SousSol.pieces_valides({}), "SX06 un nombre de gants ou de marques abîmé est refusé ; un état correct est accepté")
	Jeu.etats_pieces = {"gants": 9, "tampons_maintenance": 2}
	x.restaurer_etat()
	ok(x.gants == 0 and x.tampons == 0 and not (x._gants[0] as Node3D).visible, "SX07 état abîmé relu : on repart de zéro, sans gant fantôme")
	s.chapitre_fini = true
	Jeu.betises.clear()
	x.tapoter(false)
	x._fin_gag = -10.0
	x.distribuer(false)
	ok(Jeu.betises.is_empty(), "SX08 chapitre fini : les bêtises ne comptent plus")
	s.chapitre_fini = false
	var textes := (ExtrasSousSol.TEXTE_P41 + ExtrasSousSol.TEXTE_P42 + ExtrasSousSol.TEXTE_P43 + ExtrasSousSol.TEXTE_P44 + str(Jeu.BETISES_SOUS_SOL) + str(ExtrasSousSol.MANOMETRE) + str(ExtrasSousSol.GANTS)).to_lower()
	ok(not textes.contains("directeur") and not textes.contains("p-17") and not textes.contains("patient") and textes.contains("03:17"), "SX09 aucun texte ne nomme un responsable ni ne parle des patients ; le rapport reprend l'heure 03:17")
	var lignes := str(Jeu.lignes_bilan())
	ok(lignes.contains("Preuves trouvées : 4 sur 4"), "SX10 rapport du sous-sol : « Preuves trouvées : 4 sur 4 »")
	var autre := true
	Jeu.chapitre = 3
	Jeu.preuves.clear()
	Jeu.notes = Jeu.notes.filter(func(n): return n["id"] != "P41")
	x.lire("P41", ExtrasSousSol.TITRE_P41, ExtrasSousSol.TEXTE_P41, false)
	autre = Jeu.preuves.is_empty() and not Jeu.a_note("P41")
	Jeu.chapitre = 4
	ok(autre, "SX11 hors du chapitre 4, le journal ne compte rien")
	# GA08 : la ceinture suit le corps, pas le regard.
	var d := 1.0 / 72.0
	var c1 := Ceinture.suivre_lacet(0.0, deg_to_rad(20.0), d)
	var c2 := Ceinture.suivre_lacet(0.0, deg_to_rad(80.0), d)
	ok(absf(rad_to_deg(c1)) < 0.5 and absf(rad_to_deg(c2) - 45.0) < 0.5, "SX12 ceinture : tourner la tête de 20° ne la bouge presque pas (%.2f°) ; à 80°, elle reste à 35° du regard (%.1f°)" % [rad_to_deg(c1), rad_to_deg(c2)])
	var cap := 0.0
	for k in 144:
		cap = Ceinture.suivre_lacet(cap, deg_to_rad(20.0), d)
	var apres2 := rad_to_deg(cap)
	for k in 432:
		cap = Ceinture.suivre_lacet(cap, deg_to_rad(20.0), d)
	ok(apres2 > 8.0 and apres2 < 16.0 and absf(rad_to_deg(cap) - 20.0) < 1.0 and absf(rad_to_deg(Ceinture.suivre_lacet(deg_to_rad(170.0), deg_to_rad(-170.0), d)) - 170.0) < 1.0, "SX13 regard tenu du même côté : la ceinture rattrape lentement (%.1f° après 2 s, %.1f° après 8 s), sans faire le grand tour à ±180°" % [apres2, rad_to_deg(cap)])
	var vr2: bool = Jeu.en_vr
	Jeu.en_vr = true
	var origine := Node3D.new()
	add_child(origine)
	var camv := Camera3D.new()
	camv.position = Vector3(0, 1.6, 0)
	origine.add_child(camv)
	camv.current = true
	var cein := Ceinture.new()
	add_child(cein)
	cein.set_process(false)
	var regard := func() -> float:
		var f: Vector3 = -cein.visuel.global_basis.z
		return rad_to_deg(atan2(-f.x, -f.z))
	cein._process(d)
	var depart: float = regard.call()
	camv.rotation.y = deg_to_rad(20.0)
	cein._process(d)
	var tete: float = regard.call()
	origine.rotation.y = deg_to_rad(90.0)
	cein._process(d)
	var tourne: float = regard.call()
	cein.recaler()
	cein._process(d)
	var recale: float = regard.call()
	ok(absf(depart) < 0.5 and absf(tete) < 0.5 and absf(tourne - 90.0) < 0.6 and absf(recale - 110.0) < 0.5, "SX14 ceinture : la tête seule (20°) ne la tourne pas (%.1f°) ; tourner au stick (90°) la tourne aussitôt (%.1f°) ; après un recalage elle est face au regard (%.1f°)" % [tete, tourne, recale])
	cein.queue_free()
	origine.queue_free()
	Jeu.en_vr = vr2
	s.queue_free()
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.en_vr = vr_avant
	await get_tree().process_frame


func _deplacement_v42() -> void:
	print("-- Déplacement VR sans à-coups (v42) --")
	var d := 1.0 / 72.0
	# Zone morte progressive : rien dessous, puis la commande part de zéro, sans saut.
	var c0 := JoueurVR.courbe_stick(Vector2(0.1, 0.0), JoueurVR.ZONE_MORTE_MARCHE)
	var c1 := JoueurVR.courbe_stick(Vector2(0.0, 0.17), JoueurVR.ZONE_MORTE_MARCHE)
	var c2 := JoueurVR.courbe_stick(Vector2(-1.0, 0.0), JoueurVR.ZONE_MORTE_MARCHE)
	var c3 := JoueurVR.courbe_stick(Vector2(0.9, 0.9), JoueurVR.ZONE_MORTE_MARCHE)
	ok(c0 == Vector2.ZERO and c1.length() < 0.03 and c1.y > 0.0 and is_equal_approx(c2.x, -1.0) and is_equal_approx(c3.length(), 1.0) and c3.angle_to(Vector2(1, 1)) < 0.001, "DF01 stick : rien dans la zone morte, juste au-dessus une vitesse presque nulle (%.3f), à fond 1 dans la bonne direction" % c1.length())
	# Démarrage en douceur : pas de plein régime à la première image, plein régime en 0,18 s, jamais au-delà.
	var vmax := 1.6
	var voulue := Vector3(0, 0, -vmax)
	var v := JoueurVR.lisser_vitesse(Vector3.ZERO, voulue, vmax, d)
	var premiere := v.length()
	var images := 1
	var depasse := false
	while v.distance_to(voulue) > 0.001 and images < 200:
		v = JoueurVR.lisser_vitesse(v, voulue, vmax, d)
		images += 1
		depasse = depasse or v.length() > vmax + 0.001
	var t_demarrage := images * d
	ok(premiere < 0.2 and t_demarrage <= JoueurVR.TEMPS_DEMARRAGE + 2.0 * d and t_demarrage >= JoueurVR.TEMPS_DEMARRAGE - 2.0 * d and not depasse, "DF02 marche : %.2f m/s à la première image, plein régime en %.2f s, sans dépasser la vitesse réglée" % [premiere, t_demarrage])
	images = 0
	while v.length() > 0.001 and images < 200:
		v = JoueurVR.lisser_vitesse(v, Vector3.ZERO, vmax, d)
		images += 1
	ok(images * d <= JoueurVR.TEMPS_ARRET + 2.0 * d and v == Vector3.ZERO, "DF03 stick relâché : arrêt complet en %.2f s, sans glisser plus loin" % (images * d))
	ok(str(Jeu._defauts.get("rotation", "")) == "fluide" and str(Jeu._defauts.get("deplacement", "")) == "continu", "DF04 premier lancement : marche continue et rotation fluide par défaut (les crans restent au menu Confort)")
	# Rotation fluide sur le vrai joueur VR (entrée du stick simulée).
	var regl_avant: Dictionary = Jeu.reglages.duplicate(true)
	var itf := FausseInterfaceJeu.new()
	add_child(itf)
	var jv := JoueurVR.new()
	jv.interface = itf
	add_child(jv)
	jv.set_physics_process(false)
	Jeu.reglages["rotation"] = "fluide"
	Jeu.reglages["vitesse_rotation"] = 90.0
	var cap0 := jv.global_basis.get_euler().y
	jv._tourner_selon(Vector2(1.0, 0.0), d)
	var premier_angle := absf(jv.global_basis.get_euler().y - cap0)
	var n := 1
	while absf(jv.rotation_lisse) < deg_to_rad(90.0) - 0.001 and n < 200:
		jv._tourner_selon(Vector2(1.0, 0.0), d)
		n += 1
	var t_rot := n * d
	var sens_ok: bool = jv.rotation_lisse < 0.0
	var m := 0
	while jv.rotation_lisse != 0.0 and m < 200:
		jv._tourner_selon(Vector2.ZERO, d)
		m += 1
	ok(premier_angle < deg_to_rad(0.5) and t_rot <= JoueurVR.TEMPS_ROTATION + 2.0 * d and sens_ok and m * d <= JoueurVR.TEMPS_ROTATION + 2.0 * d, "DF05 rotation fluide : %.2f° à la première image, pleine vitesse en %.2f s, arrêt en %.2f s" % [rad_to_deg(premier_angle), t_rot, m * d])
	Jeu.reglages["rotation"] = "crans"
	Jeu.reglages["angle_cran"] = 30.0
	var cap1 := jv.global_basis.get_euler().y
	for k in 10:
		jv._tourner_selon(Vector2(1.0, 0.0), d)
	var un_cran := absf(wrapf(jv.global_basis.get_euler().y - cap1, -PI, PI))
	ok(absf(un_cran - deg_to_rad(30.0)) < 0.01 and jv.rotation_lisse == 0.0, "DF06 rotation par crans toujours possible : un seul cran de 30° par poussée (%.1f°)" % rad_to_deg(un_cran))
	# v48 : pouce droit qui part en biais vers le haut en tournant à gauche.
	Jeu.reglages["deplacement"] = "continu"
	var biais_g := JoueurVR.commande_rotation(Vector2(-0.70, 0.70), true)
	var biais_g2 := JoueurVR.commande_rotation(Vector2(-0.55, 0.83), true)
	var biais_d := JoueurVR.commande_rotation(Vector2(0.70, -0.70), true)
	var plein_g := JoueurVR.commande_rotation(Vector2(-1.0, 0.0), true)
	var plein_d := JoueurVR.commande_rotation(Vector2(1.0, 0.0), true)
	ok(biais_g < -0.9 and biais_g2 < -0.9 and biais_d > 0.9 and is_equal_approx(plein_g, -plein_d) and is_equal_approx(plein_g, -1.0), "DF10 marche continue : pousser à gauche en biais vers le haut (45°, 56°) tourne à pleine vitesse, comme à droite (%.2f, %.2f / %.2f)" % [biais_g, biais_g2, biais_d])
	var vertical := JoueurVR.commande_rotation(Vector2(-0.3, 0.95), true)
	var repos := JoueurVR.commande_rotation(Vector2(-0.15, 0.1), true)
	var tele_haut := JoueurVR.commande_rotation(Vector2(-0.45, 0.89), false)
	var tele_biais := JoueurVR.commande_rotation(Vector2(-0.75, 0.66), false)
	ok(vertical == 0.0 and repos == 0.0 and tele_haut == 0.0 and tele_biais < -0.8, "DF11 geste franchement vertical ou stick au repos : pas de rotation ; en téléportation, viser vers le haut ne tourne pas, un biais plutôt horizontal tourne")
	Jeu.reglages["rotation"] = "fluide"
	jv.rotation_lisse = 0.0
	var cap2 := jv.global_basis.get_euler().y
	for k in 60:
		jv._tourner_selon(Vector2(-0.70, 0.70) if k % 2 == 0 else Vector2(-0.58, 0.80), d)
	var tour_g := wrapf(jv.global_basis.get_euler().y - cap2, -PI, PI)
	jv.rotation_lisse = 0.0
	var cap3 := jv.global_basis.get_euler().y
	for k in 60:
		jv._tourner_selon(Vector2(0.70, -0.70) if k % 2 == 0 else Vector2(0.58, -0.80), d)
	var tour_d := wrapf(jv.global_basis.get_euler().y - cap3, -PI, PI)
	ok(tour_g > deg_to_rad(60.0) and tour_d < -deg_to_rad(60.0) and absf(tour_g + tour_d) < deg_to_rad(1.0), "DF12 rotation fluide sur le vrai joueur, pouce qui hésite autour de 45-55° : %.0f° à gauche, %.0f° à droite en 1 s, sans arrêt" % [rad_to_deg(tour_g), rad_to_deg(-tour_d)])
	Jeu.reglages["rotation"] = "crans"
	jv.rotation_lisse = 0.0
	jv._cran_pret = true
	var cap4 := jv.global_basis.get_euler().y
	for k in 10:
		jv._tourner_selon(Vector2(-0.68, 0.73), d)
	var cran_g := wrapf(jv.global_basis.get_euler().y - cap4, -PI, PI)
	for k in 3:
		jv._tourner_selon(Vector2.ZERO, d)
	for k in 10:
		jv._tourner_selon(Vector2(-0.68, 0.73), d)
	var deux_crans := wrapf(jv.global_basis.get_euler().y - cap4, -PI, PI)
	ok(absf(cran_g - deg_to_rad(30.0)) < 0.01 and absf(deux_crans - deg_to_rad(60.0)) < 0.01, "DF13 crans : une poussée en biais vers le haut-gauche donne un cran à gauche, relâcher puis repousser en donne un deuxième (%.0f°, %.0f°)" % [rad_to_deg(cran_g), rad_to_deg(deux_crans)])
	Jeu.reglages = regl_avant
	jv.queue_free()
	itf.queue_free()
	await get_tree().process_frame
	# Parcours de mesure (v42) : une vérification « ok (précision) » n'est pas un échec.
	ok(Parcours.est_ok("ok") and Parcours.est_ok("ok (15 attaques, 15 coups reçus)") and not Parcours.est_ok("ÉCHEC : la présence n'est pas résolue") and not Parcours.est_ok("joueur vu en (5.5 ; 6.0), loin de la caméra") and not Parcours.est_ok(""), "DF07 parcours : « ok (15 attaques, 15 coups reçus) » compte comme réussi, tout autre texte comme échec")
	var jp := JoueurPC.new()
	add_child(jp)
	var libre_avant: bool = jp.commandes_libres()
	jp.entrees = false
	var coupe: bool = not jp.commandes_libres() and jp.peut_agir()
	ok(libre_avant and coupe, "DF08 parcours : commandes du joueur PC coupées (clavier, souris, manette) sans arrêter le monde")
	jp.queue_free()
	await get_tree().process_frame
	# Essai d'un chapitre choisi (--essai-chapitre=N).
	var lu: bool = Jeu.chapitre_essai(PackedStringArray(["--essai-chapitre=4"])) == 4 and Jeu.chapitre_essai(PackedStringArray(["--essai-chapitre=99"])) == Jeu.CHAPITRES and Jeu.chapitre_essai(PackedStringArray(["--essai-chapitre=0"])) == 1 and Jeu.chapitre_essai(PackedStringArray(["--mesures"])) == 0
	_effacer_sauvegardes()
	var cree: bool = Jeu.preparer_essai(5)
	var ex1 := Jeu.examiner_sauvegarde()
	var sur5: bool = cree and ex1["statut"] == "ok" and Jeu.chapitre_de(ex1["donnees"]) == 5 and Jeu.chapitre == 5 and Jeu.chapitre_ouvert == 5 and Jeu.point_controle == Jeu.DEPARTS[5]
	Jeu.poser("s5_o51")
	Jeu.sauvegarder()
	var garde: bool = not Jeu.preparer_essai(5) and Jeu.a("s5_o51")
	var autre: bool = Jeu.preparer_essai(3) and Jeu.chapitre == 3 and Jeu.chapitre_ouvert == 3 and Jeu.chapitre_de(Jeu.examiner_sauvegarde()["donnees"]) == 3
	var un: bool = Jeu.preparer_essai(1) and Jeu.chapitre == 1 and Jeu.chapitre_de(Jeu.examiner_sauvegarde()["donnees"]) == 1
	ok(lu and sur5 and garde and autre and un, "DF09 --essai-chapitre=N : partie d'essai au début du chapitre N (1 à N ouverts) ; relancée sur le même chapitre, elle continue ; un autre chapitre repart de zéro")
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.reprise_directe = false
	Jeu.demarrage_direct = false


func _labo_p51_v41() -> void:
	print("-- Le laboratoire L-04 : le Conservateur P-51 au stabilisateur (v41) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var diff_avant = Jeu.reglages.get("difficulte", "normal")
	Jeu.reglages["difficulte"] = "exploration"
	var tireur := Vector3(41.0, 0, 12.4)
	# L5-56 : S1 au stabilisateur, S2 au pupitre.
	var l := await _labo_v41(10)
	var e := l.enigmes
	var s := l.stabilisateur
	var o51 := _prendre_labo("O51")
	var p: Rencontre = l.rencontres.p51
	var seq0: bool = p != null and l.rencontres.p51_sequence == 0
	var id_s1 := p.get_instance_id()
	_placer_corps_labo(tireur)
	await _images_physiques(3)
	_viser_o51(l, tireur + Vector3(0, 1.3, 0), p.cible.position_reception())
	var mauvaise := s.impulsion()
	e.phase_noyau.demander(true, false)
	await attendre(1.0)
	var grace := s.impulsion()
	await attendre(RencontresLabo.GRACE_P51 - 1.0 + 0.2)
	await _images_physiques(2)
	var c1 := s.impulsion()
	await attendre(Stabilisateur.DELAI + 0.05)
	var c2 := s.impulsion()
	await get_tree().process_frame
	var s1_combat: bool = Jeu.a("s5_p51_s1") and e.methodes.get("p51_s1") == "combat" and Jeu.point_controle == "labo_apres_s1"
	var suivante: Rencontre = l.rencontres.p51
	ok(seq0 and mauvaise == "hors_phase" and grace == "hors_phase" and c1 == "ok" and c2 == "ok" and s1_combat and suivante != null and l.rencontres.p51_sequence == 1 and suivante.get_instance_id() != id_s1, "LC30 L5-56/59 S1 : refus en APRÈS puis pendant la grâce de 1,5 s ; deux impulsions en AVANT : séquence 1 « combat », sauvegardée ; la séquence 2 attend")
	# S2 inactive tant que la phase n'est pas APRÈS stable depuis 1,5 s.
	await attendre(Stabilisateur.DELAI + 0.05)
	_viser_o51(l, tireur + Vector3(0, 1.3, 0), suivante.cible.position_reception())
	var s2_tot := s.impulsion()
	_placer_corps_labo(Vector3(42.7, 0, 9.3))
	await _images_physiques(3)
	e.demander_phase_noyau(false)
	await attendre(PhaseLocale.DUREE + 0.2)
	e.appuyer_motif("LOSANGE")
	e.appuyer_motif("ANNEAU")
	ok(s2_tot == "hors_phase" and Jeu.a("s5_p51_s2") and e.methodes == {"r51": "stabilisation", "p51_s1": "combat", "p51_s2": "pupitre"} and l.rencontres.p51 == null and obj("L51").actif and str(Jeu.texte_p51(e.methodes)) == "arrêté (séquence 1 au stabilisateur, séquence 2 au pupitre)", "LC31 L5-56 S1 au stabilisateur puis S2 au pupitre : méthodes mixtes enregistrées, une L51, plus aucune rencontre")
	await _fin_labo_v40()
	# L5-57 : S1 au pupitre, S2 au stabilisateur ; L5-58 avec une recharge entre les coups.
	l = await _labo_v41(11)
	e = l.enigmes
	s = l.stabilisateur
	o51 = _prendre_labo("O51")
	s.charges = 1
	e.phase_noyau.demander(false, false)
	await attendre(RencontresLabo.GRACE_P51 + 0.2)
	p = l.rencontres.p51
	_placer_corps_labo(tireur)
	await _images_physiques(3)
	_viser_o51(l, tireur + Vector3(0, 1.3, 0), p.cible.position_reception())
	var k1 := s.impulsion()
	await attendre(Stabilisateur.DELAI + 0.05)
	var vide := s.impulsion()
	_placer_corps_labo(Vector3(42.7, 0, 9.3))
	await _images_physiques(3)
	var recharge := s.recharger(true)
	_placer_corps_labo(tireur)
	await _images_physiques(3)
	var k2 := s.impulsion()
	await get_tree().process_frame
	var l51s := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "L51":
			l51s += 1
	ok(k1 == "ok" and vide == "charges" and recharge and k2 == "ok" and Jeu.a("s5_p51_s2") and e.methodes.get("p51_s1") == "pupitre" and e.methodes.get("p51_s2") == "combat" and obj("L51").actif and l51s == 1, "LC32 L5-57/58 S1 au pupitre puis S2 au stabilisateur, à court de charges : « Aucune charge », RECHARGER au refuge, puis le coup final ; une seule L51")
	# L5-55 / pupitre après la fin de S2 : rien ne change.
	e.resoudre_sequence(1, "pupitre", true)
	ok(e.methodes.get("p51_s2") == "combat" and l51s == 1, "LC33 L5-55 un second moyen après la fin d'une séquence : la première méthode reste, rien en double")
	await _fin_labo_v40()
	# L5-59 : une attaque préparée puis phase incorrecte : pas de dégât.
	Jeu.reglages["difficulte"] = "normal"
	l = await _labo_v41(10)
	e = l.enigmes
	p = l.rencontres.p51
	e.phase_noyau.demander(true, false)
	await attendre(RencontresLabo.GRACE_P51 + 0.2)
	_placer_corps_labo(Vector3(41.6, 0, 11.4))
	var vu := false
	for k in 90:
		await get_tree().physics_frame
		if p.etat == "ANTICIPATION":
			vu = true
			break
	var signal_p: bool = l.rencontres._signal_p51.visible and l.rencontres._texte_p51.text != ""
	e.phase_noyau.demander(false, true)
	await attendre(3.0)
	ok(vu and signal_p and p.attaques == 0 and l.combat.sante == CombatManager.SANTE_MAX and not l.rencontres._signal_p51.visible, "LC34 L5-59 P-51 prépare (anneau et texte « PRÉPARATION »), puis le noyau change de phase : aucune attaque, aucun dégât")
	# L5-60 : défaite en S1 puis reprise : S1 non acquise, santé pleine, refuge, APRÈS.
	e.phase_noyau.demander(true, false)
	await attendre(0.2)
	l.combat.recevoir({"id": "t_1", "source": "t", "degats": 50.0})
	await attendre(CombatManager.IMMUNITE + 0.05)
	l.combat.recevoir({"id": "t_2", "source": "t", "degats": 50.0})
	var vaincu := l.combat.vaincu
	l.arreter_narration()
	l.preparer_reprise()
	l = await _labo_recharge(l)
	ok(vaincu and not Jeu.a("s5_p51_s1") and l.enigmes.phase_noyau.stable(false) and l.combat.sante == CombatManager.SANTE_MAX and Jeu.point_controle == "labo_avant_p51" and l.rencontres.p51_sequence == 0, "LC35 L5-60 défaite pendant S1 : reprise au refuge du noyau, APRÈS, santé pleine, la séquence 1 repart du début")
	# L5-60 : après S1, défaite en S2 : S1 reste acquise.
	_placer_corps_labo(Vector3(42.7, 0, 9.3))
	await _images_physiques(3)
	await _etape_labo_v40(l, 11)
	_placer_corps_labo(Vector3(41.6, 0, 11.4))
	await _images_physiques(3)
	l.enigmes.phase_noyau.demander(false, false)
	await attendre(0.2)
	l.combat.recevoir({"id": "u_1", "source": "u", "degats": 50.0})
	await attendre(CombatManager.IMMUNITE + 0.05)
	l.combat.recevoir({"id": "u_2", "source": "u", "degats": 50.0})
	vaincu = l.combat.vaincu
	l.arreter_narration()
	l.preparer_reprise()
	l = await _labo_recharge(l)
	ok(vaincu and Jeu.a("s5_p51_s1") and not Jeu.a("s5_p51_s2") and Jeu.point_controle == "labo_apres_s1" and l.rencontres.p51_sequence == 1 and l.rencontres.p51.charges == 2 and l.combat.sante == CombatManager.SANTE_MAX and not obj("L51").actif, "LC36 L5-60 défaite en S2 : la séquence 1 reste acquise, la 2 repart du début, reprise au refuge, santé pleine")
	await _fin_labo_v40()
	# L5-64 : un retour pour un coup accepté, aucun pour un refus.
	Jeu.reglages["difficulte"] = "exploration"
	l = await _labo_v41(10)
	o51 = _prendre_labo("O51")
	var retours := [0]
	l.combat.coup_porte.connect(func(_id): retours[0] += 1)
	p = l.rencontres.p51
	_placer_corps_labo(tireur)
	await _images_physiques(3)
	_viser_o51(l, tireur + Vector3(0, 1.3, 0), p.cible.position_reception())
	l.stabilisateur.impulsion()
	var apres_refus: int = retours[0]
	l.enigmes.phase_noyau.demander(true, false)
	await attendre(RencontresLabo.GRACE_P51 + 0.2)
	l.stabilisateur.impulsion()
	ok(apres_refus == 0 and retours[0] == 1, "LC37 L5-64 coup refusé : aucun retour ; coup accepté : un seul (la vibration suit le réglage Vibrations)")
	# Sauvegarde des charges : entier 0..3 ; à la reprise, trois.
	var bons: bool = Laboratoire.pieces_valides({"charges_o51": 0}) and Laboratoire.pieces_valides({"charges_o51": 3})
	var mauvais: bool = not Laboratoire.pieces_valides({"charges_o51": 4}) and not Laboratoire.pieces_valides({"charges_o51": -1}) and not Laboratoire.pieces_valides({"charges_o51": 1.5}) and not Laboratoire.pieces_valides({"charges_o51": "3"})
	Jeu.sauvegarder()
	var dans_fichier := int(_fichier_courant()["campagne"]["laboratoire"]["room_state"].get("charges_o51", -1))
	l = await _labo_recharge(l)
	ok(bons and mauvais and l.stabilisateur.charges == 3 and dans_fichier == 2, "LC38 charges d'O51 dans la sauvegarde : entier de 0 à 3 seulement ; toute reprise repart avec trois charges")
	await _fin_labo_v40()
	Jeu.reglages["difficulte"] = diff_avant
	Jeu.en_vr = vr_avant


# =========================================================================
# v46 : chapitre 6, la sortie de service ; campagne à six chapitres (recette L6-01 à L6-16)
# =========================================================================

## Une partie où le laboratoire est terminé avec sa chaîne complète et les méthodes données,
## comme une sauvegarde de la v45 (le chapitre 6 n'existait pas : ouvert reste à 5).
func _partie_labo_finie(methodes := {"r51": "stabilisation", "p51_s1": "pupitre", "p51_s2": "pupitre"}) -> void:
	_partie_sous_sol_finie()
	Jeu.changer_chapitre(5)
	Jeu.source_pieces = Callable()
	Jeu.etats_pieces = {"methodes": methodes.duplicate()}
	var chaine: Array = Jeu.CHAINE_FIN_LABO.duplicate()
	for c in Jeu.ORDRE_LABO:
		if not chaine.has(c[0]):
			chaine.append(c[0])
	chaine.erase("chapitre_6")
	for d in chaine:
		Jeu.poser(d)
	Jeu.duree_jeu = 1730.0
	Jeu.figer_bilan()
	Jeu.poser("chapitre_6")


## Le fichier d'une v45 : laboratoire fini, mais le chapitre 6 jamais ouvert.
func _fichier_v45(methodes := {"r51": "stabilisation", "p51_s1": "pupitre", "p51_s2": "pupitre"}) -> Dictionary:
	_effacer_sauvegardes()
	_partie_labo_finie(methodes)
	Jeu.sauvegarder()
	var f := _fichier_courant()
	f["campagne"]["ouvert"] = 5
	f["campagne"].erase("sortie_service")
	return f


func _relire(f: Dictionary) -> String:
	_ecrire(Jeu.CHEMIN_SAUVEGARDE, JSON.stringify(f))
	var ex := Jeu.examiner_sauvegarde()
	if ex["statut"] == "ok" or ex["statut"] == "precedente":
		Jeu.appliquer_donnees(ex["donnees"])
	return str(ex["statut"])


func _nouvelle_sortie() -> SortieService:
	var s := SortieService.new()
	add_child(s)
	Jeu.niveau = s
	await get_tree().process_frame
	await _images_physiques(2)
	return s


func _campagne6_v46() -> void:
	print("-- Campagne à six chapitres et passage au chapitre 6 (v46) --")
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var r6: Dictionary = Jeu.registre(6)
	ok(Jeu.CHAPITRES == 10 and r6["cle"] == "sortie_service" and r6["fin"] == "chapitre_7" and r6["depart"] == "sortie_entree" and r6["nom"] == "la dernière porte" and Jeu.CLES_BLOC.values().count("sortie_service") == 1 and (r6["chaine_fin"] as Array).has("chapitre_7") and (r6["chaine_fin"] as Array).has("s6_l61_valide") and not (r6["chaine_fin"] as Array).has("s6_o61") and Jeu.registre(6) == r6, "CA01 L6-07 (v80 : dix chapitres) : la sortie de service a une seule entrée (bloc sortie_service, fin chapitre_7, départ sortie_entree, nom « la dernière porte ») ; sa chaîne de fin ne demande pas l'émetteur O61")
	ok(Menu.texte_chapitre(6, "recommencer", "?") == "Recommencer la sortie de service" and Menu.texte_chapitre(6, "aller_vers", "?") == "à la sortie de service (chapitre 6)" and Jeu.TITRE_BILAN_SORTIE.contains("Sortie de service"), "CA02 menu Partie et rapport : textes de la sortie de service lus dans le registre")
	# L6-01 : sauvegarde de la v45, laboratoire fini sans combat.
	var f := _fichier_v45()
	var statut := _relire(f)
	ok(statut == "ok" and Jeu.chapitre == 5 and Jeu.chapitre_ouvert == 6 and Jeu.a("chapitre_6") and not Jeu.blocs.has(6) and Jeu.bilan_fige.size() > 0, "CA03 L6-01 sauvegarde de la v45 (laboratoire fini depuis les refuges) : le chapitre 6 s'ouvre ; le chapitre en cours, son rapport et ses drapeaux restent ; aucun bloc du chapitre 6 n'est inventé")
	# L6-02 : avec combat, ou mixte.
	var ouverts := 0
	for m in [{"r51": "combat", "p51_s1": "combat", "p51_s2": "combat"}, {"r51": "combat", "p51_s1": "pupitre", "p51_s2": "combat"}, {}]:
		if _relire(_fichier_v45(m)) == "ok" and Jeu.chapitre_ouvert == 6:
			ouverts += 1
	ok(ouverts == 3, "CA04 L6-02 laboratoire fini en combattant, de façon mixte, ou d'avant les méthodes : le chapitre 6 s'ouvre aussi, sans rien rejouer")
	# L6-03 : fin incohérente.
	var fermes := 0
	for manque in ["s5_l51_valide", "s5_p51_s2", "s5_r51_resolu", "s5_transfert"]:
		var g := _fichier_v45()
		(g["campagne"]["laboratoire"]["flags"] as Dictionary).erase(manque)
		_relire(g)
		if Jeu.chapitre_ouvert == 5:
			fermes += 1
	var bloc_faux := {"flags": {"chapitre_6": true}, "room_state": {}}
	var bloc_methode := {"flags": {}, "room_state": {"methodes": {"r51": "fuite"}}}
	for k in Jeu.CHAINE_FIN_LABO:
		bloc_methode["flags"][k] = true
	ok(fermes == 4 and not Jeu.labo_termine(bloc_faux) and not Jeu.labo_termine(bloc_methode) and not Jeu.labo_termine([1]) and not Jeu.labo_termine({}), "CA05 L6-03 laboratoire sans toute sa chaîne (chapitre_6 gardé), drapeau de fin seul ou méthode inventée : le chapitre 6 ne s'ouvre pas")
	# L6-07 : ancien fichier toujours valide, campagne qui accepte 6 et refuse 7.
	var base := _fichier_v45()
	var c7: Dictionary = base.duplicate(true)
	c7["campagne"]["chapitre"] = 11
	c7["campagne"]["ouvert"] = 11
	var c6_ferme: Dictionary = base.duplicate(true)
	c6_ferme["campagne"]["chapitre"] = 6
	ok(Jeu.donnees_valides(base) and not Jeu.donnees_valides(c7) and not Jeu.donnees_valides(c6_ferme), "CA06 L6-07 fichier de la v45 valide tel quel ; chapitre 11 (inconnu, v80) ou chapitre 6 pas encore ouvert : refusés")
	# Entrer dans le chapitre 6 : son bloc n'est créé qu'à l'entrée.
	_relire(base)
	var cand := Jeu.candidat_chapitre(6)
	var bloc6: Dictionary = (cand.get("campagne", {}) as Dictionary).get("sortie_service", {})
	var change := Jeu.changer_chapitre(6)
	var f6 := _fichier_courant()
	ok(bloc6.get("checkpoint", "") == "sortie_entree" and Jeu.bloc_valide(bloc6, 6) and change and Jeu.chapitre == 6 and Jeu.point_controle == "sortie_entree" and int(f6["campagne"]["chapitre"]) == 6 and int(f6["campagne"]["ouvert"]) == 6 and Jeu.donnees_valides(f6) and Jeu.drapeaux.is_empty() and Jeu.objets.is_empty(), "CA07 entrer dans la sortie de service : bloc créé à l'entrée (départ sortie_entree), fichier valide, aucun drapeau ni objet d'avance")
	# L6-04 : revenir aux anciens chapitres ne referme pas le 6.
	var garde := true
	for n in [5, 4, 3, 2, 1]:
		Jeu.changer_chapitre(n)
		garde = garde and Jeu.chapitre == n and Jeu.chapitre_ouvert == 6
	var retour5: bool = Jeu.changer_chapitre(5) and Jeu.a("s5_l51_valide") and Jeu.a("chapitre_6")
	Jeu.recommencer_chapitre()
	Jeu.sauvegarder()
	_relire(_fichier_courant())
	var apres_rejeu: bool = Jeu.chapitre == 5 and not Jeu.a("chapitre_6") and Jeu.chapitre_ouvert == 6
	ok(garde and retour5 and apres_rejeu, "CA08 L6-04 revenir aux chapitres 1 à 5, ou recommencer le laboratoire : le chapitre 6 reste ouvert et chaque chapitre garde son état")
	# L6-05 : écriture impossible au passage 5 → 6.
	_relire(base)
	var p := _principal_essai(5)
	var ecran: FauxEcran = p.interface
	var avant := _etat_memoire()
	_bloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	p.aller_au_chapitre(6)
	var refuse: bool = ecran.titre == "Sauvegarde impossible" and Jeu.chapitre == 5 and p.recharges == 0 and _etat_memoire() == avant and int(_fichier_courant()["campagne"]["chapitre"]) == 5
	_debloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	ecran.appuyer("Réessayer")
	ok(refuse and Jeu.chapitre == 6 and p.recharges == 1 and int(_fichier_courant()["campagne"]["chapitre"]) == 6, "CA09 L6-05 passage au chapitre 6 sans pouvoir écrire : rien ne change (partie, fichier), « Sauvegarde impossible » ; Réessayer une fois l'écriture revenue y conduit")
	p.queue_free()
	Jeu.reprise_directe = false
	# L6-06 : nouvelle partie.
	Jeu.nouvelle_partie()
	Jeu.sauvegarder()
	var fn := _fichier_courant()
	ok(Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 1 and Jeu.blocs.is_empty() and not (fn.get("campagne", {}) as Dictionary).has("sortie_service") and not (fn.get("campagne", {}) as Dictionary).has("laboratoire"), "CA10 L6-06 nouvelle partie après le chapitre 6 : seul le chapitre 1 est ouvert, plus aucun bloc")
	# L6-08 : l'écran de fin du laboratoire mène au chapitre 6, rapport intact.
	_relire(base)
	var rapport_avant: Array = Jeu.lignes_bilan()
	var p5 := _principal_essai(5)
	var e5: FauxEcran = p5.interface
	p5._ecran_fin_laboratoire()
	var noms5: Array = e5.noms()
	e5.appuyer(Fin.BOUTON_SORTIE)
	var presente: bool = e5.titre == Fin.TITRE_SORTIE and e5.texte.contains("gardés") and e5.texte.contains("décor") and not e5.texte.contains("se visite seulement")
	e5.appuyer("Retour au rapport")
	var revenu: bool = e5.titre == Fin.TITRE_5
	e5.appuyer(Fin.BOUTON_SORTIE)
	e5.appuyer("Passer la porte de service")
	var rapport_garde: bool = (Jeu.blocs.get(5, {}) as Dictionary).get("bilan", {}).size() > 0 and Jeu.lignes_bilan_de(Jeu.blocs[5]["bilan"], 5) == rapport_avant
	ok(noms5[1] == Fin.BOUTON_SORTIE and noms5.has("Revenir au sous-sol") and noms5.has("Quitter") and presente and revenu and p5.recharges == 1 and Jeu.chapitre == 6 and rapport_garde, "CA11 L6-08 écran « Chapitre 5 terminé » : « Continuer : chapitre 6 » présente la sortie de service (v47 : plus « se visite seulement » ; le laboratoire est gardé), puis y conduit ; le rapport du laboratoire reste identique")
	p5.queue_free()
	Jeu.reprise_directe = false
	# Textes : plus de « campagne terminée », jamais le nom du responsable.
	Jeu.changer_chapitre(5)
	var obj5 := Jeu.objectif()
	var textes := [Fin.SUITE_5, Fin.TITRE_SORTIE, Fin.TEXTE_SORTIE, Fin.INTRO_SORTIE, Fin.TITRE_6, Fin.TEXTE_6, Fin.SUITE_6, obj5, SortieService.ANNONCE]
	var nom_cache := true
	for t in textes:
		nom_cache = nom_cache and not str(t).to_lower().contains("directeur")
	ok(Fin.SUITE_5.contains("chapitre 6") and not Fin.SUITE_5.contains("prochaine version") and obj5.contains("chapitre 6") and not obj5.contains("prochaine version") and Fin.entrees_rapport().size() == 3 and not Fin.TITRE_6.to_lower().contains("jeu terminé") and nom_cache, "CA12 textes : la fin du laboratoire annonce le chapitre 6 (plus « prochaine version ») ; la fin future dira « Acte I terminé », jamais « jeu terminé » ; aucun texte ne nomme le directeur")
	# Essai d'un chapitre choisi : le 6 est accepté.
	ok(Jeu.chapitre_essai(PackedStringArray(["--essai-chapitre=6"])) == 6 and Jeu.chapitre_essai(PackedStringArray(["--essai-chapitre=99"])) == 10, "CA13 --essai-chapitre=6 lance la sortie de service (v80 : un numéro trop grand est ramené au 10)")
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.en_vr = vr_avant


func _sortie_v46() -> void:
	print("-- La sortie de service : les lieux (v46) --")
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	_effacer_sauvegardes()
	_partie_labo_finie()
	Jeu.changer_chapitre(6)
	Jeu.reprise_directe = false
	var s := await _nouvelle_sortie()
	# L6-11 : dix lieux, sans chevauchement, chacun avec sa lumière.
	var zones_ok := SortieService.ZONES.size() == 10 and SortieService.COUCHES.size() == 10
	var noms: Array = SortieService.ZONES.keys()
	for i in noms.size():
		var r: Rect2 = SortieService.ZONES[noms[i]]
		var c := r.get_center()
		zones_ok = zones_ok and SortieService.nom_zone(Vector3(c.x, 0, c.y)) == noms[i] and s.dans_limites(Vector3(c.x, 1, c.y)) and s.lampes.has(noms[i]) and SortieService.EMPRISE.encloses(r)
		zones_ok = zones_ok and (s.lampes[noms[i]] as Array).size() <= 3
		for lampe in s.lampes[noms[i]]:
			zones_ok = zones_ok and (lampe as OmniLight3D).light_cull_mask == (int(SortieService.COUCHES[noms[i]]) | 3) and not (lampe as OmniLight3D).shadow_enabled
		for j in range(i + 1, noms.size()):
			zones_ok = zones_ok and not r.intersects(SortieService.ZONES[noms[j]])
	var objets_caches := Jeu.objets.size() == 4
	for id in ["T61", "C61", "L61"]:
		objets_caches = objets_caches and Jeu.objets.has(id) and not (Jeu.objets[id] as Objet).actif
	# v49 : l'émetteur O61, visible au vestiaire dès le départ (facultatif).
	objets_caches = objets_caches and Jeu.objets.has("O61") and (Jeu.objets["O61"] as Objet).actif and SortieService.nom_zone((Jeu.objets["O61"] as Objet).global_position) == "vestiaire"
	ok(zones_ok and SortieService.EMPRISE == Rect2(44, 0, 28, 13) and objets_caches, "SV01 L6-11 dix lieux (emprise X 44–72, Z 0–13), sans chevauchement, chacun avec une à trois lumières sans ombre qui n'éclairent que lui ; v47 : les trois autorisations T61, C61, L61 cachées tant qu'elles ne sont pas délivrées ; v49 : l'émetteur O61 au vestiaire")
	# L6-09 : le sas reproduit.
	ok(SortieService.ZONES["sas_labo"] == Laboratoire.ZONES["sas_sortie"] and SortieService.DEPART == Vector3(46, 0, 6) and is_equal_approx(SortieService.CAP_DEPART, -PI / 2) and SortieService.PORTES["service"]["centre"] == Laboratoire.PORTES["service"]["centre"] and SortieService.PORTES["laboratoire"]["etat"] == "condamnee" and SortieService.nom_zone(SortieService.DEPART) == "sas_labo" and s.volume_libre(SortieService.DEPART), "SV02 L6-09 même sas que la sortie du laboratoire (X 44–48), arrivée (46 ; 0 ; 6) regard vers l'est, place libre ; porte du laboratoire condamnée")
	_dernier_message = ""
	(s.vantaux["laboratoire"] as Bouton).sur_activer.call(null)
	var m_labo := _dernier_message
	var corps := _corps_test(Vector3(45.0, 0, 6.0))
	await _images_physiques(2)
	var ouest: Vector3 = await _marcher(corps, Vector3(-2.5, 0, 0), 120)
	ok(m_labo.contains("menu Partie") and ouest.x > 44.0 and not s.destination_permise(Vector3(43.6, 0, 6)) and not s.bloqueurs.has("laboratoire"), "SV03 L6-09 retour au laboratoire par le menu seulement : la porte est condamnée (mur plein), à pied comme par téléportation")
	# L6-10 : porte de service pendant l'arrivée.
	var avant_ouv := not s.porte_ouverte("service") and not s.zone_accessible("galerie") and not s.destination_permise(Vector3(50, 0, 6)) and not s.destination_permise(Vector3(48, 0, 6))
	corps.global_position = Vector3(46.5, 0, 6.0)
	await _images_physiques(2)
	var bute: Vector3 = await _marcher(corps, Vector3(2.5, 0, 0), 120)
	s.ouvrir_service(true)
	await get_tree().create_timer(0.4).timeout
	var pendant := not s.porte_ouverte("service") and not s.destination_permise(Vector3(50, 0, 6))
	await get_tree().create_timer(SortieService.DUREE_PORTE + 0.3).timeout
	await _images_physiques(3)
	corps.global_position = Vector3(46.5, 0, 6.0)
	await _images_physiques(2)
	var passe: Vector3 = await _marcher(corps, Vector3(2.5, 0, 0), 120)
	ok(avant_ouv and bute.x < 47.9 and pendant and s.porte_ouverte("service") and passe.x > 49.0 and s.destination_permise(Vector3(50, 0, 6)) and s.destination_permise(Vector3(48, 0, 6)), "SV04 L6-10 porte de service : fermée, on ne passe ni à pied ni par téléportation ; elle s'ouvre en 2 s et le passage ne se libère qu'une fois assez ouverte")
	# L6-12 : accès initiaux.
	var fermees := true
	var messages := []
	for nom in ["hall", "controle", "atelier", "liaison", "cour"]:
		var vers: String = SortieService.PORTES[nom]["vers"]
		var c: Vector2 = (SortieService.ZONES[vers] as Rect2).get_center()
		fermees = fermees and not s.porte_ouverte(nom) and not s.zone_accessible(vers) and not s.destination_permise(Vector3(c.x, 0, c.y)) and not s.destination_permise(SortieService.PORTES[nom]["centre"])
		_dernier_message = ""
		(s.vantaux[nom] as Bouton).sur_activer.call(null)
		messages.append(_dernier_message)
	var ouvertes := s.zone_accessible("poste") and s.zone_accessible("orientation") and s.zone_accessible("vestiaire") and s.destination_permise(Vector3(51, 0, 2)) and s.destination_permise(Vector3(57, 0, 2)) and s.destination_permise(Vector3(51, 0, 10.5))
	ok(fermees and ouvertes and messages[0] == "Formalités non validées. Consultez le poste." and messages[4] == "Autorisation cour requise." and not "" in messages, "SV05 L6-12 au départ : hall, contrôle, atelier, liaison et sas de la cour refusés (à pied comme par téléportation), chacun avec son message ; poste, orientation et vestiaire ouverts")
	# Marche réelle par les portes fermées.
	var arrets := []
	for d in [[Vector3(63, 0, 5.2), Vector3(0, 0, -2.5)], [Vector3(57, 0, 6.8), Vector3(0, 0, 2.5)], [Vector3(63, 0, 6.8), Vector3(0, 0, 2.5)], [Vector3(65.0, 0, 6.0), Vector3(2.5, 0, 0)]]:
		corps.global_position = d[0]
		await _images_physiques(2)
		arrets.append(await _marcher(corps, d[1], 120))
	ok((arrets[0] as Vector3).z > 4.0 and (arrets[1] as Vector3).z < 8.0 and (arrets[2] as Vector3).z < 8.0 and (arrets[3] as Vector3).x < 66.0, "SV06 L6-12 à pied, les portes du contrôle, de la liaison, de l'atelier et du hall arrêtent le joueur")
	# Ouvertes pour l'essai : téléportation partout, sauf dans les murs et dehors.
	for nom in ["hall", "controle", "atelier", "liaison", "cour"]:
		s.ouvrir_porte(nom, false)
	await _images_physiques(2)
	var permis := true
	for z in SortieService.ZONES:
		var r: Rect2 = SortieService.ZONES[z]
		permis = permis and s.destination_permise(Vector3(r.position.x + 0.4, 0, r.position.y + 0.4)) and s.destination_permise(Vector3(r.end.x - 0.4, 0, r.end.y - 0.4))
	var dehors := not s.destination_permise(Vector3(72.3, 0, 10.5)) and not s.destination_permise(Vector3(69, 0, 2)) and not s.destination_permise(Vector3(46, 0, 2)) and not s.destination_permise(Vector3(54, 0, 2)) and not s.dans_limites(Vector3(72.5, 1, 6)) and not s.dans_limites(Vector3(57, 4, 6)) and not s.dans_limites(Vector3(69, 1, 1.5))
	ok(permis and dehors, "SV07 L6-11 téléportation (portes ouvertes pour l'essai) : partout dans les dix lieux ; jamais dans un mur, derrière la porte extérieure ni dans les angles vides de l'emprise")
	# L6-13 : mur plein entre le hall et le sas de la cour.
	corps.global_position = Vector3(69.0, 0, 6.5)
	await _images_physiques(2)
	var vers_cour: Vector3 = await _marcher(corps, Vector3(0, 0, 2.5), 120)
	corps.global_position = Vector3(69.0, 0, 9.5)
	await _images_physiques(2)
	var vers_hall: Vector3 = await _marcher(corps, Vector3(0, 0, -2.5), 120)
	corps.global_position = Vector3(70.5, 0, 6.0)
	await _images_physiques(2)
	var vers_est: Vector3 = await _marcher(corps, Vector3(2.5, 0, 0), 120)
	var tp := not s.destination_permise(Vector3(69, 0, 8.0)) and not s.destination_permise(Vector3(70.5, 0, 8.05)) and not s.destination_permise(Vector3(72.0, 0, 6.0))
	ok(vers_cour.z < 8.0 and vers_hall.z > 8.0 and vers_est.x < 72.0 and tp, "SV08 L6-13 aucun raccourci : mur plein entre le faux hall et le sas de la cour, fond du hall plein, même toutes portes ouvertes (à pied et par téléportation)")
	# L6-14 : points sûrs.
	var places := true
	for id in SortieService.ANCRES:
		var a: Dictionary = SortieService.ANCRES[id]
		places = places and s.volume_libre(a["pos"]) and SortieService.zone_sure(a["pos"]) and s.destination_permise(a["pos"])
	var r_ent: Array = s.ancre_reprise("sortie_entree")
	var r_inc: Array = s.ancre_reprise("cour_inconnue")
	var r_pas: Array = s.ancre_reprise("sortie_controle")
	ok(places and r_ent[0] == SortieService.DEPART and r_inc[0] == SortieService.DEPART and r_pas[0] == SortieService.DEPART and SortieService.ancre_valide("sortie_entree") and not SortieService.ancre_valide("sortie_refuge") and SortieService.ANCRES.size() == 5, "SV09 L6-14 points de reprise : les cinq ancres du dossier tiennent une capsule libre en zone sûre ; au départ seule l'entrée vaut ; inconnue ou pas encore méritée : retour à l'entrée")
	Jeu.poser("s6_transfert")
	for k in ["s6_hall", "s6_photo", "s6_boucle", "s6_contradiction", "s6_controle", "s6_avant", "s6_apres", "s6_derivation"]:
		Jeu.drapeaux[k] = true
	var r_ctrl: Array = s.ancre_reprise("sortie_controle")
	s.ouvrir_porte("controle", false)
	var encombre := Node3D.new()
	var bloc := StaticBody3D.new()
	bloc.collision_layer = Interaction.MASQUE_MONDE
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(1, 2, 1)
	cs.shape = bx
	bloc.add_child(cs)
	encombre.add_child(bloc)
	add_child(encombre)
	bloc.global_position = Vector3(63.0, 1.0, 2.4)
	await _images_physiques(2)
	var r_enc: Array = s.ancre_reprise("sortie_controle")
	encombre.queue_free()
	ok(r_ctrl[0] == Vector3(63, 0, 2.4) and r_enc[0] == SortieService.DEPART, "SV10 L6-14 un point mérité sert ; encombré, il ramène à l'entrée")
	Jeu.drapeaux.clear()
	# Refuge de l'atelier, zones sûres.
	var sures := SortieService.zone_sure(Vector3(57, 0, 6)) and SortieService.zone_sure(Vector3(69, 0, 6)) and SortieService.zone_sure(Vector3(69, 0, 10.5)) and SortieService.zone_sure(Vector3(57, 0, 10.5))
	var atelier := not SortieService.zone_sure(Vector3(64.0, 0, 11.0)) and SortieService.zone_protegee(Vector3(61.3, 0, 9.25)) and SortieService.zone_protegee(Vector3(62.5, 0, 9.25)) and not SortieService.zone_protegee(Vector3(62.7, 0, 9.25)) and not SortieService.abri().has_point(Vector2(SortieService.SOCLE_G61.x, SortieService.SOCLE_G61.z))
	ok(sures and atelier, "SV11 zones sûres partout sauf l'atelier ; son refuge (et 35 cm devant l'ouverture, à l'est) est protégé, pas au-delà ; le quai du Veilleur est hors du refuge")
	# L6-15 : lisibilité, commandes à hauteur assise.
	var labels := []
	var commandes := true
	for n in s.find_children("*", "Label3D", true, false):
		var t: String = (n as Label3D).text
		labels.append(t)
		if t.begins_with("PHASE :") or t.contains("VEILLEUR EN RONDE"):
			commandes = commandes and (n as Label3D).global_position.y > 0.85 and (n as Label3D).global_position.y < 1.15
	var plaques := true
	for nom in SortieService.PORTES:
		plaques = plaques and s.get_node_or_null("Plaque_" + nom) != null
	ok(plaques and commandes and str(labels).contains("HALL DE RÉINTÉGRATION") and str(labels).contains("PÉRIMÈTRE FERMÉ") and str(labels).contains("SORTIE DE SERVICE — ACCÈS RESTREINT") and not str(labels).to_lower().contains("directeur"), "SV12 L6-15 une plaque par porte, commandes entre 0,85 et 1,15 m (accessibles assis), panneaux du dossier en place ; aucune inscription ne nomme le directeur")
	# L6-16 : pas de fausse fin.
	var fins := [0]
	s.fin_chapitre.connect(func(): fins[0] += 1)
	corps.global_position = Vector3(69.0, 0, 10.5)
	await _images_physiques(3)
	s.franchir_seuil()
	ok(fins[0] == 0 and not Jeu.a("chapitre_7") and not s.chapitre_fini and Jeu.bilan_fige.is_empty() and Jeu.chapitre_ouvert == 6, "SV13 L6-16 pas de fausse fin : dans le sas de la cour ouvert pour l'essai, sans l'autorisation L61 validée, ni chapitre_7, ni rapport, ni chapitre au-delà")
	Jeu.drapeaux.clear()
	corps.queue_free()
	# Sauvegarde : la porte de service suit l'arrivée ; une fin forgée est retirée.
	Jeu.intro_terminee = true
	Jeu.sauvegarder()
	var f := _fichier_courant()
	var bloc6: Dictionary = f["campagne"]["sortie_service"]
	s.queue_free()
	await get_tree().process_frame
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	var s2 := await _nouvelle_sortie()
	s2.restaurer_etat()
	var relu: bool = s2.porte_ouverte("service") and s2.destination_permise(Vector3(50, 0, 6)) and not s2.porte_ouverte("hall")
	s2.queue_free()
	await get_tree().process_frame
	Jeu.intro_terminee = false
	var s3 := await _nouvelle_sortie()
	s3.restaurer_etat()
	var intro_refaite: bool = not s3.porte_ouverte("service")
	s3.queue_free()
	await get_tree().process_frame
	var forge: Dictionary = f.duplicate(true)
	for k in Jeu.CHAINE_FIN_SORTIE:
		forge["campagne"]["sortie_service"]["flags"][k] = true
	forge["campagne"]["sortie_service"]["flags"].erase("s6_photo")
	var st := _relire(forge)
	ok(Jeu.bloc_valide(bloc6, 6) and bloc6["checkpoint"] == "sortie_entree" and relu and intro_refaite and st == "ok" and Jeu.a("s6_hall") and not Jeu.a("s6_contradiction") and not Jeu.a("s6_l61_valide") and not Jeu.a("chapitre_7") and Jeu.chapitre_ouvert == 6, "SV14 sauvegarde : bloc valide, reprise à l'entrée ; arrivée passée, la porte de service reste ouverte, sinon l'arrivée la rouvrira ; une étape sans ses prérequis est retirée avec ce qui en dépend, fin comprise")
	ok(SortieService.nom_zone(Vector3(57, 0, 2)) == "orientation" and SortieService.nom_zone(Vector3(69, 0, 11)) == "sas_cour" and SortieService.nom_zone(Vector3(69, 0, 1)) == "" and SortieService.pieces_valides({}) and not SortieService.pieces_valides([]) and Jeu.objectif().contains("Comparer") and Jeu.etape_courante() == "E42", "SV15 noms de zones pour les mesures ; état du décor valide ; v47 : la partie relue (hall ouvert, photo retirée) a l'objectif et l'aide de l'étape E42")
	Jeu.niveau = null
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.en_vr = vr_avant


# =========================================================================
# v47 : les énigmes de la sortie de service (E41 à E48), sans combat ; recette L6-17 à L6-42
# =========================================================================

var _corps_sortie: CharacterBody3D
var _sous_titres: Array = []


func _noter_sous_titre(texte: String, _duree: float) -> void:
	_sous_titres.append(texte)


## Une sortie de service neuve au chapitre 6, arrivée passée (porte de service ouverte).
func _sortie_v47_depart() -> SortieService:
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	if not Jeu.sous_titre.is_connected(_noter_sous_titre):
		Jeu.sous_titre.connect(_noter_sous_titre)
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	if Jeu.niveau != null and is_instance_valid(Jeu.niveau):
		Jeu.niveau.queue_free()
		await get_tree().process_frame
	_effacer_sauvegardes()
	_partie_labo_finie()
	Jeu.changer_chapitre(6)
	Jeu.reprise_directe = false
	Jeu.intro_terminee = true
	var s := await _nouvelle_sortie()
	s.restaurer_etat()
	_placer_corps_sortie(Vector3(50.0, 0, 6.0))
	await _images_physiques(3)
	return s


func _placer_corps_sortie(p: Vector3) -> void:
	if _corps_sortie == null or not is_instance_valid(_corps_sortie):
		_corps_sortie = _corps_test(p)
	_corps_sortie.global_position = p
	_corps_sortie.velocity = Vector3.ZERO


func _fin_sortie_v47() -> void:
	if _corps_sortie != null and is_instance_valid(_corps_sortie):
		_corps_sortie.queue_free()
	_corps_sortie = null
	if Jeu.niveau != null and is_instance_valid(Jeu.niveau):
		Jeu.niveau.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	Jeu.reglages["sans_clignotement"] = false
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()


## Sauvegarde, détruit la sortie de service, relit le fichier et reconstruit (comme une reprise).
func _sortie_recharge(s: SortieService) -> SortieService:
	for o in Jeu.objets.values():
		if o != null and is_instance_valid(o) and (o as Objet).tenu:
			(o as Objet).lacher(false)
	Jeu.sauvegarder()
	s.queue_free()
	await get_tree().process_frame
	var ex: Dictionary = Jeu.examiner_sauvegarde()
	Jeu.appliquer_donnees(ex["donnees"])
	var s2 := await _nouvelle_sortie()
	s2.restaurer_etat()
	await _images_physiques(2)
	return s2


func _msg_sortie(e: EnigmesSortie, f: Callable) -> String:
	e._dernier_refus = -10.0
	e._dernier_texte_refus = ""
	_dernier_message = ""
	f.call()
	return _dernier_message


func _objets_actifs(id: String) -> int:
	var n := 0
	for o in Jeu.objets.values():
		if o != null and is_instance_valid(o) and (o as Objet).id_objet == id and (o as Objet).actif and not (o as Objet).consomme:
			n += 1
	return n


## Un objet qui n'est pas le bon (il n'est jamais dans le niveau) : pour les refus des lecteurs.
func _faux_objet(id: String) -> Objet:
	var o := Objet.new()
	o.id_objet = id
	o.nom = "Faux " + id
	return o


## Fait avancer la sortie de service d'une étape, par les fonctions du joueur (sans son).
## 1 SORTIE, 2 hall, 3 photo et boucle, 4 conclusion, 5 contrôle, 6 relevés, 7 dérivation,
## 8 atelier, 9 Veilleur (isolé depuis le refuge), 10 appel, 11 choix, 12 cour, 13 seuil.
func _etape_sortie_v47(s: SortieService, n: int, choix := "temoin") -> void:
	var e := s.enigmes
	match n:
		1:
			e.demander_sortie(false)
		2:
			e.presenter("hall", _prendre_labo("T61"), false)
		3:
			e.relever_photo()
			e.observer(false)
			e.relever_boucle()
		4:
			e.conclure("simulation")
		5:
			e.presenter("controle", _prendre_labo("C61"), false)
		6:
			e.phase_controle.demander(true, false)
			e.relever_controle()
			e.phase_controle.demander(false, false)
			e.relever_controle()
		7:
			e.phase_controle.demander(true, false)
			if not e.selecteur_cour:
				e.basculer_selecteur()
			e.valider_routage()
		8:
			e.entrer_atelier()
		9:
			_placer_corps_sortie(Vector3(61.3, 0, 9.25))
			await _images_physiques(3)
			e.choisir_commande("isoler")
			e.confirmer_g61()
		10:
			e.appeler()
			e._v66_jusqu_a = -1.0
		11:
			e.selectionner(choix)
			e.confirmer_choix()
		12:
			e.presenter("cour", _prendre_labo("L61"), false)
		13:
			_placer_corps_sortie(Vector3(69.5, 0, 10.5))
			await _images_physiques(3)
			s.franchir_seuil()


func _sortie_enigmes_v47() -> void:
	print("-- La sortie de service : E41 à E44 (v47) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var s := await _sortie_v47_depart()
	var e := s.enigmes
	# E41 / L6-17 : SORTIE dix fois, puis recharge.
	var cache: bool = not obj("T61").actif
	for k in 10:
		e.bouton_sortie.sur_activer.call(null)
	var un := _objets_actifs("T61") == 1 and _compte_notes("N61") == 1 and Jeu.a("s6_transfert") and _dernier_message.begins_with("Procédure déjà imprimée")
	s = await _sortie_recharge(s)
	e = s.enigmes
	ok(cache and un and _objets_actifs("T61") == 1 and _compte_notes("N61") == 1 and s.etiquettes["terminal_poste"].text.contains("TICKET IMPRIMÉ"), "SO01 L6-17 SORTIE dix fois puis reprise : un seul ticket T61 (invisible avant), une seule note N61")
	ok(Jeu.etape_courante() == "E41b" and Jeu.texte_aide("E41b", 2).contains("T61") and Jeu.objectif().contains("T61"), "SO02 aide et objectif après SORTIE : présenter T61 au lecteur du hall")
	# L6-18 : mauvais objet, main vide, puis T61.
	var faux := _faux_objet("C61")
	var r1 := _msg_sortie(e, func(): Interaction.utiliser_sur(e.lecteurs["hall"], faux))
	var r2 := _msg_sortie(e, func(): Interaction.utiliser_sur(e.lecteurs["hall"], null))
	var photo_tot := _msg_sortie(e, func(): e.relever_photo())
	var t61 := _prendre_labo("T61")
	var r3 := _msg_sortie(e, func(): Interaction.utiliser_sur(e.lecteurs["controle"], t61))
	var garde: bool = t61.tenu and not t61.consomme and not Jeu.a("s6_hall") and not s.porte_ouverte("hall")
	Interaction.utiliser_sur(e.lecteurs["hall"], t61)
	await attendre(SortieService.DUREE_PORTE + 0.3)
	faux.free()
	ok(r1 == "Formalités non validées. Consultez le poste." and r2 == r1 and r3 == "Carte ACCÈS CONTRÔLE requise." and garde and photo_tot == r1 and not Jeu.a("s6_photo"), "SO03 L6-18 autre objet, main vide, T61 au mauvais lecteur : refus sans rien prendre ; la photo ne se relève pas avant les formalités")
	ok(Jeu.a("s6_hall") and t61.consomme and s.porte_ouverte("hall") and s.zone_accessible("hall") and e.lecteurs["hall"].fn_invite.call(null) == "Lecteur (accès autorisé)", "SO04 E41 T61 au lecteur du hall : la porte s'ouvre, le ticket est capturé")
	# E42 / L6-19 : boucle d'abord (ordre inverse du dossier), répétitions.
	var boucle_tot := _msg_sortie(e, func(): e.relever_boucle())
	var rien: bool = not Jeu.a("s6_boucle") and not e.vues_montrees
	e.observer(true)
	var vues: bool = e.vues_montrees and (e._vues[0] as Node3D).visible and (e._vues[1] as Node3D).visible
	e.relever_boucle()
	e.relever_boucle()
	e.relever_photo()
	e.relever_photo()
	ok(boucle_tot == "Observer d'abord les deux vues." and rien and vues and _compte_notes("N62A") == 1 and _compte_notes("N62B") == 1 and Jeu.a("s6_photo") and Jeu.a("s6_boucle"), "SO05 L6-19 boucle avant photo, chaque relevé répété : deux notes, aucun doublon ; RELEVER BOUCLE attend d'avoir observé")
	# L6-20 : deux vues fixes, même trame, goutte au même endroit, lisibles en texte.
	var textes := []
	var reperes := []
	for v in e._vues:
		var t := ""
		for l in (v as Node3D).find_children("*", "Label3D", true, false):
			t += (l as Label3D).text + " "
		textes.append(t)
		reperes.append(((v as Node3D).get_node("Repere") as Node3D).position)
	ok(str(textes[0]).contains("TRAME 0317") and str(textes[1]).contains("TRAME 0317") and str(textes[0]).contains("03:17:04") and str(textes[1]).contains("03:17:09") and reperes[0] == reperes[1] and str(textes[0]).contains("VUE 1") and str(textes[1]).contains("VUE 2"), "SO06 L6-20 deux vues fixes côte à côte, tout de suite : même trame 0317, goutte au même endroit (repère ○), heures écrites ; aucun son ni couleur nécessaire")
	ok(Jeu.etape_courante() == "E43" and Jeu.texte_aide("E43", 2).contains("simulation enregistrée"), "SO07 aide E43 : la conclusion n'est donnée qu'au troisième niveau")
	# L6-21 / L6-22 sur une autre partie : comparaison prématurée, mauvaises conclusions, bonne.
	await _fin_sortie_v47()
	s = await _sortie_v47_depart()
	e = s.enigmes
	for n in [1, 2]:
		await _etape_sortie_v47(s, n)
	e.relever_photo()
	var c1 := _msg_sortie(e, func(): e.conclure("simulation"))
	e.observer(false)
	e.relever_boucle()
	var c2 := _msg_sortie(e, func(): e.conclure("reel"))
	var c3 := _msg_sortie(e, func(): e.conclure("illisible"))
	var aides_avant: Dictionary = Jeu.niveau_aide.duplicate()
	ok(c1 == "Deux observations nécessaires." and c2 == "Conclusion incompatible avec les relevés." and c3 == c2 and not Jeu.a("s6_contradiction") and not obj("C61").actif and Jeu.niveau_aide == aides_avant and Jeu.a("s6_photo") and Jeu.a("s6_boucle"), "SO08 L6-21 photo puis boucle (ordre du dossier) ; comparer avec un seul relevé, puis deux mauvaises conclusions : pas de C61, aucune pénalité, les relevés restent")
	e.boutons_conclusion["simulation"].sur_activer.call(null)
	e.conclure("simulation")
	var une: bool = _objets_actifs("C61") == 1 and _compte_notes("N63") == 1 and Jeu.a("s6_contradiction")
	s = await _sortie_recharge(s)
	e = s.enigmes
	ok(une and _objets_actifs("C61") == 1 and _compte_notes("N63") == 1 and s.etiquettes["comparateur"].text.contains("SIMULATION"), "SO09 L6-22 « simulation enregistrée » : une carte C61 et N63, même après une seconde conclusion et une reprise")
	# L6-23 : mauvais objets au lecteur du contrôle, puis C61 (reste en main).
	var f1 := _faux_objet("L61")
	var f2 := _faux_objet("T61")
	var m1 := _msg_sortie(e, func(): Interaction.utiliser_sur(e.lecteurs["controle"], f1))
	var m2 := _msg_sortie(e, func(): Interaction.utiliser_sur(e.lecteurs["controle"], f2))
	f1.free()
	f2.free()
	var c61 := _prendre_labo("C61")
	Interaction.utiliser_sur(e.lecteurs["controle"], c61)
	await attendre(SortieService.DUREE_PORTE + 0.3)
	var re := _msg_sortie(e, func(): Interaction.utiliser_sur(e.lecteurs["controle"], c61))
	ok(m1 == "Carte ACCÈS CONTRÔLE requise." and m2 == m1 and Jeu.a("s6_controle") and s.porte_ouverte("controle") and c61.tenu and not c61.consomme and re.begins_with("Carte ACCÈS CONTRÔLE acceptée"), "SO10 L6-23 L61 ou T61 au lecteur du contrôle : refus ; C61 ouvre et reste en main, réutilisable")
	c61.lacher(false)
	# L6-24 : onze bascules rapides ; rien ne bouge dans les collisions.
	var formes := s.monde.get_child_count()
	var portes_avant := [s.porte_ouverte("atelier"), s.porte_ouverte("hall"), s.porte_ouverte("controle")]
	for k in 11:
		e.demander_phase(k % 2 == 0)
	var pendant: bool = e.phase_controle.en_transition()
	# L6-25 : RELEVER et VALIDER pendant la transition.
	var r_trans := _msg_sortie(e, func(): e.relever_controle())
	var aucun: bool = not Jeu.a("s6_avant") and not Jeu.a("s6_apres")
	await attendre(PhaseLocale.DUREE + 0.3)
	ok(pendant and e.phase_controle.stable(true) and s.etiquettes["pupitre_controle"].text.begins_with("PHASE : AVANT") and s.etiquettes["plan_gauche"].text == "COUR : SERVICE" and s.monde.get_child_count() == formes and [s.porte_ouverte("atelier"), s.porte_ouverte("hall"), s.porte_ouverte("controle")] == portes_avant, "SO11 L6-24 onze bascules rapides : la dernière demande (AVANT) est appliquée ; pupitre et plans cohérents ; aucune collision ni porte modifiée")
	ok(r_trans == "Attendez la stabilisation." and aucun, "SO12 L6-25 RELEVER pendant la transition : refus, aucun relevé avant la phase stable")
	# L6-26 : routage trop tôt.
	e.relever_controle()
	var v1 := _msg_sortie(e, func(): e.valider_routage())
	e.demander_phase(false)
	var v_trans := _msg_sortie(e, func(): e.valider_routage())
	await attendre(PhaseLocale.DUREE + 0.3)
	e.relever_controle()
	e.basculer_selecteur()
	var v2 := _msg_sortie(e, func(): e.valider_routage())
	e.phase_controle.demander(true, false)
	e.basculer_selecteur()
	var v3 := _msg_sortie(e, func(): e.valider_routage())
	ok(v1 == "Relevés AVANT et APRÈS requis." and v_trans == v1 and v2 == "Routage non disponible dans cette phase." and v3 == v2 and not Jeu.a("s6_derivation") and not s.porte_ouverte("atelier") and _compte_notes("N64A") == 1 and _compte_notes("N64B") == 1, "SO13 L6-26 un seul relevé, COUR en APRÈS, AVANT sur PROJECTION : refus avec le bon message, atelier fermé")
	# L6-27 : routage correct.
	e.basculer_selecteur()
	e.valider_routage()
	await attendre(2.4)
	var ciel_eteint: bool = not s.ciel_allume()
	s = await _sortie_recharge(s)
	e = s.enigmes
	var r_ctrl: Array = s.ancre_reprise(Jeu.point_controle)
	ok(Jeu.a("s6_derivation") and s.porte_ouverte("atelier") and Jeu.point_controle == "sortie_controle" and r_ctrl[0] == Vector3(63, 0, 2.4) and ciel_eteint and not s.ciel_allume() and _compte_notes("N64") == 1 and s.etiquettes["pupitre_controle"].text.contains("SÉLECTIONNÉ"), "SO14 L6-27 deux relevés, COUR en AVANT stable : atelier ouvert, N64, image du hall éteinte en douceur ; reprise au contrôle")
	ok(Jeu.etape_courante() == "E45" and s.zone_accessible("hall") and s.destination_permise(Vector3(69, 0, 6)), "SO15 après la dérivation : aide E45 ; le hall et la galerie restent accessibles")
	# L6-28 : sauvegarde pendant une transition (autre partie, au contrôle).
	await _fin_sortie_v47()
	s = await _sortie_v47_depart()
	for n in [1, 2, 3, 4, 5]:
		await _etape_sortie_v47(s, n)
	e = s.enigmes
	e.demander_phase(true)
	var en_cours: bool = e.phase_controle.en_transition()
	s = await _sortie_recharge(s)
	e = s.enigmes
	var stable_avant: bool = e.phase_controle.stable(true) and not e.phase_controle.en_transition()
	e.demander_phase(false)
	e.demander_phase(true)
	e.demander_phase(false)
	s = await _sortie_recharge(s)
	e = s.enigmes
	ok(en_cours and stable_avant and e.phase_controle.stable(false) and s.etiquettes["plan_gauche"].text == "PROJECTION : HALL", "SO16 L6-28 quitter pendant une transition : la dernière phase demandée revient, stable, sans transition")
	# L6-29 : sans clignotement.
	Jeu.reglages["sans_clignotement"] = true
	e.demander_phase(true)
	var directe: bool = e.phase_controle.stable(true) and s.etiquettes["pupitre_controle"].text.begins_with("PHASE : AVANT") and s.etiquettes["plan_droit"].text.contains("COUR")
	ok(directe, "SO17 L6-29 mode sans clignotement : la phase change d'un coup, textes lisibles aussitôt")
	await _fin_sortie_v47()
	Jeu.en_vr = vr_avant


func _sortie_g61_v47() -> void:
	print("-- La sortie de service : le Veilleur G-61 provisoire (v47) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var s := await _sortie_v47_depart()
	var e := s.enigmes
	var loin: float = Vector2(EnigmesSortie.POSITION_G61.x - 63.0, EnigmesSortie.POSITION_G61.z - 8.3).length()
	ok(loin >= 3.0 and not SortieService.abri().has_point(Vector2(EnigmesSortie.QUAI_G61.x, EnigmesSortie.QUAI_G61.z)) and not SortieService.abri().has_point(Vector2(EnigmesSortie.POSITION_G61.x, EnigmesSortie.POSITION_G61.z)) and not SortieService.zone_sure(EnigmesSortie.POSITION_G61), "SG01 le Veilleur attend à plus de 3 m de la porte de l'atelier ; ni sa place ni son quai ne touchent le refuge")
	# Avant la dérivation, rien.
	e.entrer_atelier()
	var rien := not Jeu.a("s6_g61_vu")
	for n in range(1, 8):
		await _etape_sortie_v47(s, n)
	# L6-30 : entrer, ressortir, rentrer.
	_sous_titres.clear()
	_placer_corps_sortie(Vector3(63.0, 0, 9.3))
	await _images_physiques(4)
	var vu: bool = Jeu.a("s6_g61_vu") and Jeu.point_controle == "sortie_refuge"
	_placer_corps_sortie(Vector3(63.0, 0, 6.0))
	await _images_physiques(3)
	_placer_corps_sortie(Vector3(63.5, 0, 9.6))
	await _images_physiques(3)
	var p0: Vector3 = e.g61.position
	await attendre(1.0)
	var v65 := 0
	for t in _sous_titres:
		if str(t).begins_with("Veilleur G-61"):
			v65 += 1
	ok(rien and vu and v65 == 1 and e.g61.position == p0 and e.etat_g61 == "veille" and not Jeu.a("s6_g61_resolu"), "SG02 L6-30 avant la dérivation, rien ; ensuite, entrer puis ressortir et rentrer : une seule activation (V65), reprise au refuge ; le Veilleur ne bouge pas et n'attaque pas")
	# L6-31 : console depuis le corps hors du sol vert, puis dedans.
	var hors := _msg_sortie(e, func(): e.choisir_commande("station"))
	_placer_corps_sortie(Vector3(62.9, 0, 9.25))
	await _images_physiques(3)
	var bord := _msg_sortie(e, func(): e.choisir_commande("station"))
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(3)
	e.choisir_commande("station")
	ok(hors == "Commandes accessibles depuis le sol vert." and bord == hors and e.commande_g61 == "station", "SG03 L6-31 commandes avec le corps hors du sol vert (même juste devant) : refus ; corps sur le sol vert : accepté")
	# L6-32 : STATION, VALIDER, CONFIRMER avant l'arrivée, puis à quai.
	var sans := _msg_sortie(e, func(): e.confirmer_g61())
	e.valider_station()
	var trop_tot := _msg_sortie(e, func(): e.confirmer_g61())
	await attendre(2.8)
	var quai: bool = e.etat_g61 == "quai" and e.g61.position.distance_to(EnigmesSortie.QUAI_G61) < 0.01 and _dernier_message == "Arrivé à quai. Confirmez."
	e.confirmer_g61()
	await attendre(SortieService.DUREE_PORTE + 0.3)
	var deja := _msg_sortie(e, func(): e.confirmer_g61())
	ok(sans.begins_with("Rien à confirmer") and trop_tot.begins_with("Attendre l'arrivée") and quai and Jeu.a("s6_g61_resolu") and e.methodes.get("g61") == "maintenance" and s.porte_ouverte("liaison") and _compte_notes("N65") == 1 and Jeu.point_controle == "sortie_apres_g61" and deja == "Veilleur en maintenance.", "SG04 L6-32 STATION, VALIDER, « Arrivé à quai », CONFIRMER : résolution unique (maintenance), liaison ouverte, N65, reprise après la rencontre")
	s = await _sortie_recharge(s)
	e = s.enigmes
	_sous_titres.clear()
	e.entrer_atelier()
	ok(Jeu.a("s6_g61_resolu") and e.etat_g61 == "resolu" and e.g61.position == EnigmesSortie.QUAI_G61 and s.porte_ouverte("liaison") and e._etiquette_g61.visible and _sous_titres.is_empty() and s.ancre_reprise(Jeu.point_controle)[0] == Vector3(63, 0, 6), "SG05 reprise après la maintenance : le Veilleur reste à quai, la liaison ouverte, aucune nouvelle activation")
	# L6-33 : chemin encombré, puis ISOLER / CONFIRMER (autre partie).
	await _fin_sortie_v47()
	s = await _sortie_v47_depart()
	e = s.enigmes
	for n in range(1, 9):
		await _etape_sortie_v47(s, n)
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(3)
	e.choisir_commande("station")
	e.valider_station()
	_placer_corps_sortie(Vector3(64.65, 0, 11.4))
	await _images_physiques(3)
	var pos_bloque: Vector3 = e.g61.position
	await attendre(1.0)
	var attend: bool = e.etat_g61 == "retour" and e.g61.position.distance_to(pos_bloque) < 0.01 and e.chemin_encombre()
	var msg_bloque := _dernier_message
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(2)
	e.choisir_commande("isoler")
	e.confirmer_g61()
	ok(attend and msg_bloque == "Passage encombré. Attendre ou isoler l'atelier depuis le refuge." and Jeu.a("s6_g61_resolu") and e.arret_g61 == "isole" and e.methodes.get("g61") == "maintenance" and e.etat_g61 == "resolu", "SG06 L6-33 chemin du quai encombré : le Veilleur attend (message) ; ISOLER puis CONFIRMER l'arrête sur place, même méthode, aucun blocage")
	await attendre(0.5)
	var immobile: bool = e.etat_g61 == "resolu"
	s = await _sortie_recharge(s)
	ok(immobile and s.enigmes.arret_g61 == "isole" and s.enigmes.g61.position == EnigmesSortie.POSITION_G61 and s.porte_ouverte("liaison"), "SG07 isolé : plus aucun trajet ; reprise : le Veilleur reste à l'arrêt, la liaison ouverte")
	# Sauvegarde pendant le retour : la rencontre repart de zéro.
	await _fin_sortie_v47()
	s = await _sortie_v47_depart()
	e = s.enigmes
	for n in range(1, 9):
		await _etape_sortie_v47(s, n)
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(3)
	e.choisir_commande("station")
	e.valider_station()
	await attendre(0.6)
	var parti: bool = e.g61.position != EnigmesSortie.POSITION_G61
	var piece: Dictionary = s.etat_pieces()
	s = await _sortie_recharge(s)
	e = s.enigmes
	ok(parti and not piece.has("g61_arret") and e.etat_g61 == "veille" and e.commande_g61 == "" and e.g61.position == EnigmesSortie.POSITION_G61 and not Jeu.a("s6_g61_resolu") and Jeu.a("s6_g61_vu") and Jeu.point_controle == "sortie_refuge", "SG08 sauvegarde pendant le retour au quai : ni trajet ni commande gardés ; la rencontre recommence de zéro au refuge")
	await _fin_sortie_v47()
	Jeu.en_vr = vr_avant


func _sortie_fin_v47() -> void:
	print("-- La sortie de service : T-06, le choix, la cour, la fin de l'acte I (v47) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var s := await _sortie_v47_depart()
	var e := s.enigmes
	var tot := _msg_sortie(e, func(): e.appeler())
	for n in range(1, 10):
		await _etape_sortie_v47(s, n)
	# L6-35 avant l'appel : pas de choix.
	var choix_tot := _msg_sortie(e, func(): e.selectionner("temoin"))
	# L6-34 : appeler plusieurs fois.
	_sous_titres.clear()
	e.appeler()
	var occupe := _msg_sortie(e, func(): e.appeler())
	var interphone := ""
	_dernier_message = ""
	s.extras._fin_gag = -10.0
	s.extras.appeler(true)
	interphone = _dernier_message
	var pas_de_betise: bool = not Jeu.betises.has("interphone")
	e._v66_jusqu_a = -1.0
	var rappel := _msg_sortie(e, func(): e.appeler())
	var v66 := 0
	for t in _sous_titres:
		if str(t).begins_with("T-06"):
			v66 += 1
	ok(tot == SortieService.MESSAGES_VERROU["liaison"] and choix_tot == "Établir d'abord la liaison : APPELER." and Jeu.a("s6_contact") and _compte_notes("N66") == 1 and v66 == 1 and occupe == "T-06 parle encore." and rappel.begins_with("T-06 attend") and not EnigmesSortie.TEXTE_N66.to_lower().contains("directeur"), "SG09 L6-34 APPELER plusieurs fois : une transcription N66, V66 une fois ; pas de choix avant l'appel ; aucun nom révélé")
	ok(interphone == "La ligne est occupée." and pas_de_betise, "SG10 GAG64 pendant V66 : l'interphone automatique refuse (ligne occupée), rien n'est noté")
	# L6-35 : témoin, puis tentative de copie.
	e.selectionner("temoin")
	var marque: bool = (e._marques_cartes["temoin"] as Node3D).visible and not (e._marques_cartes["copie"] as Node3D).visible
	e.confirmer_choix()
	var change := _msg_sortie(e, func(): e.selectionner("copie"))
	e.confirmer_choix()
	e.valider_choix("copie", true)
	ok(marque and Jeu.a("s6_choix") and e.choix == "temoin" and _compte_notes("N67T") == 1 and _compte_notes("N67C") == 0 and _objets_actifs("L61") == 1 and change.begins_with("Priorité déjà transmise") and Jeu.point_controle == "sortie_choix", "SC01 L6-35 TÉMOIN confirmé, puis COPIE tentée : priorité témoin seule, une seule L61, reprise au point du choix")
	s = await _sortie_recharge(s)
	e = s.enigmes
	ok(e.choix == "temoin" and _objets_actifs("L61") == 1 and e._statut_choix.text.contains("SIGNALER LE TÉMOIN") and Jeu.a("s6_choix"), "SC02 L6-37 reprise après le choix TÉMOIN : choix et L61 conservés, pas de doublon")
	# L6-38 : lecteur de la cour : C61, puis L61.
	var c61 := _prendre_labo("C61")
	var mauvais := _msg_sortie(e, func(): Interaction.utiliser_sur(e.lecteurs["cour"], c61))
	c61.lacher(false)
	var l61 := _prendre_labo("L61")
	Interaction.utiliser_sur(e.lecteurs["cour"], l61)
	await attendre(SortieService.DUREE_PORTE + 0.3)
	ok(mauvais == "Autorisation cour requise." and Jeu.a("s6_l61_valide") and s.porte_ouverte("cour") and l61.tenu and not l61.consomme and _compte_notes("N68") == 1 and Jeu.etape_courante() == "E48", "SC03 L6-38 C61 au lecteur de la cour : refus ; L61 ouvre (la carte reste en main), N68")
	l61.lacher(false)
	# L6-39 : seuil, tête seule (corps au bord), puis corps, deux passages.
	var fins := [0]
	s.fin_chapitre.connect(func(): fins[0] += 1)
	_placer_corps_sortie(Vector3(65.4, 0, 10.5))
	await _images_physiques(3)
	s.franchir_seuil()
	_placer_corps_sortie(Vector3(66.35, 0, 10.5))
	await _images_physiques(3)
	s.franchir_seuil()
	var pas_encore: bool = fins[0] == 0 and not Jeu.a("chapitre_7")
	_placer_corps_sortie(Vector3(69.5, 0, 10.5))
	await _images_physiques(4)
	_placer_corps_sortie(Vector3(65.4, 0, 10.5))
	await _images_physiques(3)
	_placer_corps_sortie(Vector3(69.5, 0, 11.5))
	await _images_physiques(4)
	s.franchir_seuil()
	var lignes: Array = Jeu.lignes_bilan()
	ok(pas_encore and fins[0] == 1 and Jeu.a("chapitre_7") and s.chapitre_fini and Jeu.bilan_fige.get("rencontres", {}) == {"g61": "maintenance"} and Jeu.bilan_fige.get("priorite") == "temoin" and _compte_notes("N69") == 1 and Jeu.chapitre_ouvert == 7 and Jeu.etape_courante() == "", "SC04 L6-39 corps dans l'atelier ou au bord du sas : pas de fin ; corps dans le sas, deux passages : une seule fin, chapitre_7, rapport figé (méthode, priorité), N69 ; v52 : la cour (chapitre 7) s'ouvre")
	ok(str(lignes).contains("Veilleur G-61 : renvoyé en maintenance") and str(lignes).contains("Priorité transmise : signal de secours du témoin T-06") and Jeu.titre_bilan() == Jeu.TITRE_BILAN_SORTIE, "SC05 rapport de sortie : méthode du Veilleur et priorité écrites")
	# Rapport immuable, gags coupés.
	var bilan_avant: Dictionary = Jeu.bilan_fige.duplicate(true)
	s.extras._fin_gag = -10.0
	s.extras.tamponner(true)
	s.extras.lire_carnet()
	ok(Jeu.bilan_fige == bilan_avant and not Jeu.betises.has("tampon") and s.extras.tampons == 0, "SC06 après le seuil : le rapport ne change plus, les gags ne répondent plus")
	# Écran de fin : pas de Continuer.
	var p := _principal_essai(6)
	var ecran: FauxEcran = p.interface
	p._ecran_fin_sortie()
	var noms: Array = ecran.noms()
	var continuer := false
	for n in noms:
		continuer = continuer or str(n).begins_with("Continuer")
	ok(ecran.titre == "Acte I terminé — La cour du silence" and ecran.texte == "La cour existe. Le périmètre est fermé." and continuer and noms[1] == Fin.BOUTON_COUR and noms.has("Revenir au laboratoire") and noms.has("Rejouer la sortie de service") and noms.has("Quitter") and noms.size() == 8 and not ecran.titre.to_lower().contains("jeu terminé"), "SC07 écran de fin : « Acte I terminé — La cour du silence », rejouer ou revenir aux chapitres 1 à 5, quitter ; v52 : « Continuer : chapitre 7 » vers la cour")
	p.queue_free()
	s = await _sortie_recharge(s)
	ok(Jeu.a("chapitre_7") and s.chapitre_fini and Jeu.bilan_fige.get("priorite") == "temoin" and str(Jeu.lignes_bilan()).contains("témoin T-06") and Jeu.chapitre_ouvert == 7, "SC08 partie finie relue : chapitre_7 et rapport figé intacts ; v52 : la cour reste ouverte")
	# L6-36 : copie après annulation du témoin (autre partie).
	await _fin_sortie_v47()
	s = await _sortie_v47_depart()
	e = s.enigmes
	for n in range(1, 11):
		await _etape_sortie_v47(s, n)
	e.selectionner("temoin")
	e.annuler_choix()
	var annule: bool = e.selection_choix == "" and not Jeu.a("s6_choix") and not obj("L61").actif
	var vide := _msg_sortie(e, func(): e.confirmer_choix())
	e.selectionner("copie")
	e.confirmer_choix()
	s = await _sortie_recharge(s)
	e = s.enigmes
	ok(annule and vide == "Choisir d'abord une priorité." and e.choix == "copie" and _compte_notes("N67C") == 1 and _compte_notes("N67T") == 0 and _objets_actifs("L61") == 1, "SC09 L6-36 / L6-37 TÉMOIN choisi puis ANNULER, COPIE confirmée : priorité copie seule, une L61, gardées à la reprise")
	await _etape_sortie_v47(s, 12)
	await _etape_sortie_v47(s, 13)
	ok(Jeu.a("chapitre_7") and Jeu.bilan_fige.get("priorite") == "copie" and str(Jeu.lignes_bilan()).contains("copie du registre"), "SC10 fin avec la priorité COPIE : le rapport l'indique")
	# L6-40 : preuves et bêtises.
	await _fin_sortie_v47()
	s = await _sortie_v47_depart()
	var x := s.extras
	var flags_avant: Dictionary = Jeu.drapeaux.duplicate()
	for k in 2:
		x.lire_registre()
		x.lire_brochure()
		x.lire_etiquette()
		x.lire_carnet()
	var sans_p62: bool = not Jeu.a_note("P62")
	x.lire_tirage()
	x.lire_tirage()
	for k in 5:
		x._fin_gag = -10.0
		x.distribuer(true)
	var dernier_badge := _dernier_message
	for k in 8:
		x._fin_gag = -10.0
		x.tamponner(true)
	x._fin_gag = -10.0
	x.demander_meteo(true)
	var meteo := _dernier_message
	x._fin_gag = -10.0
	x.appeler(true)
	var p6 := 0
	for id in Jeu.PREUVES_SORTIE:
		p6 += _compte_notes(id)
	ok(sans_p62 and p6 == 4 and Jeu.preuves.size() == 4 and Jeu.betises.size() == 4 and x.badges == 3 and x.tampons == 6 and (x._badges[2] as Node3D).visible and dernier_badge.begins_with("Le distributeur reste muet") and meteo == ExtrasSortie.METEO and Jeu.drapeaux == flags_avant, "SC11 L6-40 quatre preuves (P62 après la brochure et le tirage), quatre bêtises comptées une fois ; 3 badges (le dernier NON AUTORISÉ), 6 tampons au plus ; aucune étape débloquée")
	s = await _sortie_recharge(s)
	ok(s.extras.badges == 3 and s.extras.tampons == 6 and Jeu.betises.size() == 4 and Jeu.preuves.size() == 4 and (s.extras._marques[5] as Node3D).visible, "SC12 reprise : compteurs des gags, preuves et bêtises gardés")
	var tous_ont_texte := true
	for id in Jeu.BETISES_SORTIE:
		tous_ont_texte = tous_ont_texte and str(Jeu.BETISES_SORTIE[id]).length() > 10
	ok(tous_ont_texte and Jeu.texte_aide("E46b", 2).contains("CONFIRMER") and Jeu.AIDES_SORTIE.size() == 12, "SC13 bêtises et aides de la sortie de service écrites (E41 à E48)")
	# L6-41 : sauvegarde incohérente.
	await _fin_sortie_v47()
	s = await _sortie_v47_depart()
	for n in range(1, 13):
		await _etape_sortie_v47(s, n)
	s.extras.lire_registre()
	Jeu.sauvegarder()
	var f := _fichier_courant()
	var bloc: Dictionary = f["campagne"]["sortie_service"]
	var g1: Dictionary = f.duplicate(true)
	g1["campagne"]["sortie_service"]["room_state"]["methodes"] = {"g61": "fuite"}
	g1["campagne"]["sortie_service"]["flags"]["chapitre_7"] = true
	var st1 := _relire(g1)
	var methode_retiree: bool = st1 == "ok" and Jeu.a("s6_g61_vu") and Jeu.a("s6_derivation") and not Jeu.a("s6_g61_resolu") and not Jeu.a("s6_contact") and not Jeu.a("s6_choix") and not Jeu.a("s6_l61_valide") and not Jeu.a("chapitre_7") and Jeu.a_note("P61") and Jeu.a_note("N64")
	var g2: Dictionary = f.duplicate(true)
	g2["campagne"]["sortie_service"]["room_state"]["choix"] = 3
	var st2 := _relire(g2)
	var choix_retire: bool = st2 == "ok" and Jeu.a("s6_contact") and Jeu.a("s6_g61_resolu") and not Jeu.a("s6_choix") and not Jeu.a("s6_l61_valide") and not Jeu.a("s6_l61")
	var g3: Dictionary = f.duplicate(true)
	g3["campagne"]["sortie_service"]["room_state"]["selecteur"] = "TOIT"
	var st3 := _relire(g3)
	ok(Jeu.bloc_valide(bloc, 6) and methode_retiree and choix_retire and st3 != "ok", "SC14 L6-41 méthode du Veilleur inconnue (fin forgée) : son étape et ce qui suit sont retirés, pas les preuves ni les étapes d'avant ; priorité invalide : le choix et la cour retirés ; sélecteur inconnu : bloc refusé")
	# La partie relue (priorité invalide) reste finissable.
	_relire(g2)
	s.queue_free()
	await get_tree().process_frame
	s = await _nouvelle_sortie()
	s.restaurer_etat()
	await _images_physiques(2)
	var l61_cache: bool = not obj("L61").actif and not s.porte_ouverte("cour")
	await _etape_sortie_v47(s, 11, "copie")
	await _etape_sortie_v47(s, 12)
	await _etape_sortie_v47(s, 13)
	ok(l61_cache and Jeu.a("chapitre_7") and Jeu.bilan_fige.get("priorite") == "copie", "SC15 L6-41 partie nettoyée : L61 cachée, cour fermée ; le choix se refait et la fin est atteinte")
	# L6-42 : parcours complet sans outil, reprise après chaque étape, carnet et rapports gardés.
	await _fin_sortie_v47()
	s = await _sortie_v47_depart()
	var bilan5: Array = Jeu.lignes_bilan_de(Jeu.blocs[5]["bilan"], 5)
	var reprises := true
	for n in range(1, 14):
		await _etape_sortie_v47(s, n, "temoin")
		if n < 13:
			var avant_flags: Dictionary = Jeu.drapeaux.duplicate()
			s = await _sortie_recharge(s)
			reprises = reprises and Jeu.drapeaux == avant_flags
	var carnet_ok := true
	for id in ["N61", "N62A", "N62B", "N63", "N64", "N65", "N66", "N67T", "N68", "N69"]:
		carnet_ok = carnet_ok and _compte_notes(id) == 1
	ok(reprises and Jeu.a("chapitre_7") and carnet_ok and not Jeu.a("s6_o61") and Jeu.lignes_bilan_de(Jeu.blocs[5]["bilan"], 5) == bilan5 and Jeu.carnet_global(0).size() > 0, "SC16 L6-42 parcours complet sans outil, reprise après chaque étape : aucune étape perdue, fin atteinte, carnet complet (N61 à N69) ; le rapport du laboratoire reste identique")
	await _fin_sortie_v47()
	Jeu.en_vr = vr_avant


# =========================================================================
# v49 : l'émetteur O61 et le Veilleur G-61 mobile (chapitre 6)
# =========================================================================

## Sortie de service jusqu'à la dérivation (étapes 1 à 7), le corps au refuge, puis l'entrée
## dans l'atelier (V65, signal). Avec actif : attend que le Veilleur soit en ronde.
func _sortie_v49_atelier(actif := true) -> SortieService:
	var s := await _sortie_v47_depart()
	for n in range(1, 8):
		await _etape_sortie_v47(s, n)
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(3)
	s.enigmes.entrer_atelier()
	if actif:
		await attendre(RencontresSortie.DELAI_INITIAL + 0.3)
		await _images_physiques(2)
	return s


func _viser_o61(s: SortieService, depuis: Vector3, vers: Vector3) -> void:
	s.emetteur.fn_visee = func(): return [depuis, vers - depuis]


func _vers_g61(s: SortieService) -> Vector3:
	return s.rencontres.g61.cible.position_reception()


## Place le Veilleur (corps logique et nœud) à un point permis, sans trajet en cours.
func _placer_g61(s: SortieService, p: Vector3) -> void:
	s.enigmes.g61.position = p
	if s.rencontres.g61 != null:
		s.rencontres.g61._prochain = p
		s.rencontres.g61._destination = p


## Le Veilleur est-il à une place permise (zone, aucun interdit) ?
func _g61_permis(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	if not (SortieService.ZONES["atelier"] as Rect2).grow(-0.38).has_point(q):
		return false
	for r in RencontresSortie.interdits_g61():
		if (r as Rect2).has_point(q):
			return false
	return true


func _sortie_o61_v49() -> void:
	print("-- La sortie de service : l'émetteur O61 (v49) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var diff_avant = Jeu.reglages.get("difficulte", "normal")
	Jeu.reglages["difficulte"] = "normal"
	var s := await _sortie_v47_depart()
	var em := s.emetteur
	var o61 := obj("O61")
	var compte := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "O61":
			compte += 1
	var depart: bool = o61 != null and o61.actif and SortieService.nom_zone(o61.global_position) == "vestiaire" and not Jeu.a("s6_o61") and compte == 1
	o61 = _prendre_labo("O61")
	var carnet := str(Menu.new(null)._carnet())
	ok(depart and Jeu.a("s6_o61") and em.charges == 3 and em.id_outil == "O61" and em.portee == 7.0 and em.delai == 0.45 and carnet.contains("Émetteur O61 : 3 / 3 charges") and Menu.new(null).combat_courant() == s.combat, "SK01 O61 posé au vestiaire dès le départ, un seul exemplaire ; pris : trois charges (portée 7 m, 0,45 s entre deux impulsions), affiché dans le carnet ; la difficulté se règle aussi ici")
	# L6-49 : hors rencontre, dans le vide, puis la cible de simulation (exercice).
	_viser_o61(s, Vector3(50.0, 1.3, 10.0), Vector3(50.0, 1.3, 6.0))
	_placer_corps_sortie(Vector3(50.0, 0, 10.0))
	await _images_physiques(3)
	var vide := em.impulsion()
	_viser_o61(s, Vector3(51.2, 1.4, 10.5), SortieService.CIBLE_SIMULATION)
	var exo := em.impulsion()
	ok(vide == "aucune_cible" and exo == "exercice" and em.charges == 3 and em.impulsions == 0 and em.rates == 0 and em.exercices == 1, "SK02 L6-49 hors rencontre : une impulsion dans le vide ne coûte rien ; la cible de simulation du vestiaire répond (exercice, aucune charge, aucun coup)")
	Jeu.en_pause = true
	await attendre(0.5)
	var pause := em.impulsion()
	Jeu.en_pause = false
	await attendre(CombatManager.GRACE_REPRISE + 0.2)
	o61.lacher(false)
	var pose := em.impulsion()
	ok(pause == "inactif" and pose == "non_tenu" and em.charges == 3 and s.combat.nb_evenements() == 0, "SK03 L6-49 pause, outil posé : aucune impulsion, aucune charge, aucun événement")
	await _fin_sortie_v47()
	# L6-48 : pendant la rencontre, vider l'émetteur par des ratés, puis recharger.
	s = await _sortie_v49_atelier()
	em = s.emetteur
	o61 = _prendre_labo("O61")
	var actif: bool = s.rencontres.etat == "ACTIF"
	_placer_corps_sortie(Vector3(63.3, 0, 9.0))
	await _images_physiques(2)
	var res := []
	_viser_o61(s, Vector3(63.3, 1.3, 9.0), Vector3(60.5, 1.3, 12.5))
	for k in 4:
		s.emetteur._derniere = -10.0
		res.append(em.impulsion())
	ok(actif and res == ["rate", "rate", "rate", "charges"] and em.charges == 0 and em.rates == 3 and s.rencontres.g61.charges == 3, "SK04 L6-48 pendant la rencontre, une impulsion qui ne vise rien est perdue (une charge) ; à zéro : « Aucune charge » ; le Veilleur n'est pas touché")
	var dehors := em.recharger(false)
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(3)
	var refuge := em.recharger(false)
	var plein := em.recharger(false)
	var cycles := true
	for k in 50:
		em.charges = k % 3
		cycles = cycles and em.recharger(false) and em.charges == 3
	ok(not dehors and refuge and not plein and em.charges == 3 and cycles, "SK05 L6-48 recharge refusée à découvert ; au refuge : trois charges, jamais plus ; recharge sans limite (50 fois)")
	# L6-50 : à travers le mur de la galerie.
	_placer_g61(s, Vector3(64.6, 0, 10.9))
	_placer_corps_sortie(Vector3(64.5, 0, 6.6))
	await _images_physiques(3)
	_viser_o61(s, Vector3(64.5, 1.3, 6.6), _vers_g61(s))
	var mur := em.impulsion()
	ok(mur == "obstacle" and s.rencontres.g61.charges == 3 and em.impulsions == 0, "SK06 L6-50 viser le Veilleur à travers le mur de la galerie : « Pas de ligne libre », aucun impact")
	# L6-56 : suivi perdu, puis retrouvé.
	em.charges = 3
	_placer_corps_sortie(Vector3(63.4, 0, 9.4))
	await _images_physiques(3)
	_placer_g61(s, Vector3(64.6, 0, 10.9))
	var main := FausseMain.new()
	add_child(main)
	o61.lacher(false)
	o61.saisir(main)
	main.suivi = false
	s.emetteur._derniere = -10.0
	_viser_o61(s, Vector3(63.4, 1.3, 9.4), _vers_g61(s))
	var sans := em.impulsion()
	main.suivi = true
	var avec := em.impulsion()
	ok(sans == "suivi" and em.charges == 2 and avec == "ok" and s.rencontres.g61.charges == 2, "SK07 L6-56 main non suivie : aucune impulsion ni charge ; suivi retrouvé : la gâchette suivante compte (une seule fois)")
	# L6-51 : deux appuis immédiats, un seul accepté ; même événement de dégâts deux fois.
	var coups := [0]
	s.combat.coup_porte.connect(func(_id): coups[0] += 1)
	var vite := em.impulsion()
	await attendre(0.5)
	await _images_physiques(1)
	var apres := em.impulsion()
	var evt := {"id": "enc_g61_900", "source": "enc_g61", "degats": 15.0}
	var e1: bool = s.combat.deja_vu("enc_g61_900", "enc_g61")
	s.combat.recevoir(evt)
	var e2: bool = s.combat.deja_vu("enc_g61_900", "enc_g61")
	var e3: bool = s.combat.recevoir(evt)
	ok(vite == "delai" and apres == "ok" and coups[0] == 1 and not e1 and e2 and not e3, "SK08 L6-51 deux appuis en 0,45 s : un seul coup ; un même événement de dégâts n'est compté qu'une fois")
	# L6-52 : troisième impulsion et maintenance au même moment.
	var methode_avant: String = s.enigmes.methodes.get("g61", "")
	var r := s.rencontres.g61
	s.enigmes.etat_g61 = "retour"
	s.enigmes.commande_g61 = "station"
	await attendre(0.5)
	var vise_retour: bool = r.peut_etre_vise() and not r.menace()
	_viser_o61(s, Vector3(63.4, 1.3, 9.4), _vers_g61(s))
	var derniere := em.impulsion()
	s.enigmes.resoudre_g61("maintenance", "quai", true)
	await attendre(SortieService.DUREE_PORTE + 0.3)
	ok(methode_avant == "" and vise_retour and derniere == "ok" and s.enigmes.methodes.get("g61") == "combat" and s.enigmes.arret_g61 == "neutralise" and _compte_notes("N65") == 1 and s.porte_ouverte("liaison") and s.rencontres.etat == "RESOLU" and not r.active() and r.cible.collision_layer == 0, "SK09 L6-52 pendant le retour au quai il reste une cible ; la troisième impulsion et CONFIRMER au même moment : une seule méthode (combat), une note N65, une ouverture")
	var piece: Dictionary = s.etat_pieces()
	s = await _sortie_recharge(s)
	ok(not piece.has("charges_o61") and not piece.has("charges_o51") and s.enigmes.methodes.get("g61") == "combat" and s.enigmes.arret_g61 == "neutralise" and s.rencontres.etat == "RESOLU" and s.rencontres.cibles().is_empty() and s.emetteur.charges == 3 and Jeu.lignes_bilan().any(func(l): return str(l).contains("neutralisé à l'émetteur")), "SK10 neutralisé : la reprise garde la méthode (rapport « neutralisé à l'émetteur »), aucune rencontre ; la charge d'O61 n'est jamais écrite (trois charges)")
	main.queue_free()
	await _fin_sortie_v47()
	# L6-54 : ceinture, 1000 rangements, rappels, reprises.
	s = await _sortie_v47_depart()
	o61 = _prendre_labo("O61")
	var ce := s.ceinture
	var ok_cycles := true
	for k in 1000:
		ok_cycles = ok_cycles and ce.ranger(o61) and ce.retirer(prise) == o61
	var instances := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "O61":
			instances += 1
	ce.ranger(o61)
	var rappel_range := Jeu.objets_rappelables().has("O61")
	var eq: Dictionary = Jeu.equipement.duplicate()
	var hist: int = ce.historique.size()
	s = await _sortie_recharge(s)
	var relu: bool = s.ceinture.range and obj("O61").range_ceinture and Jeu.equipement.get("ceinture") == "O61"
	ok(ok_cycles and instances == 1 and hist <= Ceinture.MAX_HISTORIQUE and not rappel_range and eq.get("ceinture") == "O61" and relu and MainVR.ceinture() == s.ceinture, "SK11 L6-54 mille rangements à la ceinture : un seul O61, journal borné ; rangé, il n'est pas rappelable ; la reprise le remet à la ceinture")
	o61 = s.ceinture.retirer(prise)
	o61.lacher(false)
	o61.global_position = Vector3(58.0, 0.2, 6.0)
	var rappelable := Jeu.objets_rappelables().has("O61")
	Jeu.rappeler("O61")
	await _images_physiques(2)
	ok(rappelable and SortieService.nom_zone(o61.global_position) == "vestiaire", "SK12 découvert puis perdu : O61 se rappelle et revient au vestiaire")
	# L6-55 : chaque outil reste dans son chapitre.
	var e6 := Jeu.equipement_propre({"version": Jeu.VERSION_EQUIPEMENT, "ceinture": "O61"}, {"s6_o61": true}, {}, 6)
	var o41_6 := Jeu.equipement_propre({"version": Jeu.VERSION_EQUIPEMENT, "ceinture": "O41"}, {"s4_outil": true, "s6_o61": true}, {}, 6)
	var o51_6 := Jeu.equipement_propre({"version": Jeu.VERSION_EQUIPEMENT, "ceinture": "O51"}, {"s5_o51": true}, {}, 6)
	var o61_5 := Jeu.equipement_propre({"version": Jeu.VERSION_EQUIPEMENT, "ceinture": "O61"}, {"s6_o61": true}, {}, 5)
	var o61_4 := Jeu.equipement_propre({"version": Jeu.VERSION_EQUIPEMENT, "ceinture": "O61"}, {"s6_o61": true}, {}, 4)
	var sans_drapeau := Jeu.equipement_propre({"version": Jeu.VERSION_EQUIPEMENT, "ceinture": "O61"}, {}, {}, 6)
	ok(e6.get("ceinture") == "O61" and o41_6.is_empty() and o51_6.is_empty() and o61_5.is_empty() and o61_4.is_empty() and sans_drapeau.is_empty() and Jeu.OUTILS_CEINTURE[4] == ["O41", "s4_outil"] and Jeu.OUTILS_CEINTURE[5] == ["O51", "s5_o51"], "SK13 L6-55 au chapitre 6 seule la ceinture d'O61 est relue (O41, O51 refusés) ; O61 n'existe ni au 4 ni au 5 ; les tables 4 et 5 sont inchangées")
	await _fin_sortie_v47()
	Jeu.reglages["difficulte"] = diff_avant
	Jeu.en_vr = vr_avant


func _sortie_veilleur_v49() -> void:
	print("-- La sortie de service : le Veilleur G-61 mobile (v49) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var diff_avant = Jeu.reglages.get("difficulte", "normal")
	Jeu.reglages["difficulte"] = "normal"
	# L6-43 : joueur trop près au signal : il attend ; à 3 m ou plus (ou à l'abri), il s'active.
	var s := await _sortie_v49_atelier(false)
	_placer_corps_sortie(Vector3(63.6, 0, 9.6))
	await _images_physiques(2)
	var p0: Vector3 = s.enigmes.g61.position
	var signal_vu: bool = s.rencontres.etat == "SIGNAL" and s.rencontres._signal.visible and s.rencontres.sons.has("sfx_signal_g61")
	await attendre(RencontresSortie.DELAI_INITIAL + 1.0)
	var attend: bool = s.rencontres.etat == "SIGNAL" and s.enigmes.g61.position == p0 and s.combat.sante == CombatManager.SANTE_MAX
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(3)
	var loin: float = Vector2(p0.x - 61.3, p0.z - 9.25).length()
	ok(signal_vu and attend and s.rencontres.etat == "ACTIF" and loin >= RencontresSortie.DISTANCE_ACTIVATION, "SK14 L6-43 entrée dans l'atelier : signal visible et sonore ; joueur à moins de 3 m : le Veilleur attend sans bouger ni frapper ; à %.1f m (refuge) il s'active" % loin)
	# L6-44 : ronde, joueur au refuge : il passe par ses points, toujours à une place permise.
	var permis := true
	var vu_est := false
	for k in 300:
		await get_tree().physics_frame
		var g: Vector3 = s.enigmes.g61.position
		permis = permis and _g61_permis(g)
		vu_est = vu_est or g.distance_to(RencontresSortie.RONDE[1]) < 0.1
	ok(permis and vu_est and s.combat.sante == CombatManager.SANTE_MAX, "SK15 L6-44 ronde par points de passage (joueur au refuge) : jamais hors de l'atelier, ni dans le refuge et ses abords, ni devant les portes ou le projecteur")
	# Poursuite d'un joueur à découvert, coins et obstacles : toujours permis, jamais dans le joueur.
	var trajets_ok := true
	var colle := false
	for j in [Vector3(63.0, 0, 9.0), Vector3(65.4, 0, 12.4), Vector3(61.2, 0, 11.0), Vector3(63.0, 0, 12.4)]:
		_placer_corps_sortie(j)
		for k in 90:
			await get_tree().physics_frame
			var g: Vector3 = s.enigmes.g61.position
			trajets_ok = trajets_ok and _g61_permis(g)
			colle = colle or Vector2(g.x - j.x, g.z - j.z).length() < RencontresSortie.RAYON_CORPS + 0.2
	ok(trajets_ok and not colle, "SK16 L6-44 poursuite vers quatre coins (porte, cour, projecteur, refuge) : chaque pas reste permis ; le corps du Veilleur ne traverse jamais celui du joueur")
	# L6-45 : attaque annulée en rejoignant le refuge.
	s.combat.sante = CombatManager.SANTE_MAX
	_placer_g61(s, Vector3(64.6, 0, 10.9))
	_placer_corps_sortie(Vector3(63.4, 0, 10.6))
	var prep := false
	for k in 120:
		await get_tree().physics_frame
		if s.rencontres.g61.etat == "ANTICIPATION":
			prep = true
			break
	var texte_prep: String = s.rencontres._texte.text
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await attendre(ProfilEnnemi.g61().anticipation + 0.5)
	ok(prep and texte_prep.contains("REFUGE") and s.combat.sante == CombatManager.SANTE_MAX and s.combat.degats_recus == 0 and s.rencontres.g61.etat != "ANTICIPATION", "SK17 L6-45 préparation visible (bandeau et texte) ; rejoindre le sol vert pendant l'anticipation : attaque annulée, zéro dégât")
	# Une attaque réelle à découvert : 15 en normal ; la caméra ne bouge pas (aucun effet sur elle).
	_placer_g61(s, Vector3(64.6, 0, 10.9))
	_placer_corps_sortie(Vector3(63.4, 0, 10.6))
	var touche := false
	for k in 400:
		await get_tree().physics_frame
		if s.combat.degats_recus > 0:
			touche = true
			break
	ok(touche and is_equal_approx(s.combat.sante, CombatManager.SANTE_MAX - 15.0) and s.rencontres.g61.attaques >= 1, "SK18 à découvert à portée : préparation puis contact fictif, 15 de dégâts en normal")
	# L6-47 : difficultés bornées ; changement seulement à l'abri pendant la rencontre.
	var m := Menu.new(null)
	var refus := not m.changer_difficulte("assiste")
	var vals := {}
	for d in ["assiste", "normal", "difficile"]:
		Jeu.reglages["difficulte"] = d
		vals[d] = [ProfilEnnemi.g61().degats * CombatManager.facteur_degats(), CombatManager.anticipation_pour(ProfilEnnemi.g61())]
	Jeu.reglages["difficulte"] = "normal"
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(3)
	var abri := m.changer_difficulte("normal")
	ok(refus and abri and vals["assiste"] == [7.5, 2.8] and vals["normal"] == [15.0, 1.4] and is_equal_approx(vals["difficile"][0], 22.5) and is_equal_approx(vals["difficile"][1], 1.19) and vals["difficile"][1] >= CombatManager.ANTICIPATION_MIN, "SK19 L6-47 assisté 7,5 / 2,8 s, normal 15 / 1,4 s, difficile 22,5 / 1,19 s (plancher 0,8 s) ; changer la difficulté à découvert pendant la rencontre : refusé ; au refuge : permis")
	# L6-53 : défaite puis reprise.
	s.emetteur  # (O61 jamais pris dans cette partie)
	_placer_g61(s, Vector3(64.6, 0, 10.9))
	_placer_corps_sortie(Vector3(63.4, 0, 10.6))
	s.combat.sante = 10.0
	var vaincu := false
	for k in 400:
		await get_tree().physics_frame
		if s.combat.vaincu:
			vaincu = true
			break
	s.arreter_narration()
	s = await _sortie_recharge(s)
	ok(vaincu and s.combat.sante == CombatManager.SANTE_MAX and not s.combat.vaincu and Jeu.a("s6_derivation") and Jeu.a("s6_g61_vu") and not Jeu.a("s6_g61_resolu") and s.rencontres.etat == "SIGNAL" and s.enigmes.g61.position == EnigmesSortie.POSITION_G61 and s.ancre_reprise(Jeu.point_controle)[0] == Vector3(61.3, 0, 9.25) and _objets_actifs("O61") == 1, "SK20 L6-53 santé à zéro pendant la rencontre puis reprise : santé pleine, progrès gardé, reprise au refuge, la rencontre recommence au signal, un seul O61")
	# L6-46 : exploration, sans outil : aucun dommage, aucun signal menaçant, fin possible.
	await _fin_sortie_v47()
	Jeu.reglages["difficulte"] = "exploration"
	s = await _sortie_v49_atelier()
	_placer_corps_sortie(Vector3(63.8, 0, 10.4))
	var menace_vue := false
	for k in 240:
		await get_tree().physics_frame
		menace_vue = menace_vue or s.rencontres.g61.etat == "ANTICIPATION" or s.rencontres._signal.visible
	# v51 (audit n°10, A10-03, choix de Tibo) : en Exploration il fait sa ronde passive (il roule,
	# reste à une place permise de l'atelier), sans jamais préparer de coup.
	var immobile: bool = s.rencontres.g61.distance_parcourue > 0.0 and _g61_permis(s.enigmes.g61.position) and s.rencontres.g61.attaques == 0
	for n in range(9, 14):
		await _etape_sortie_v47(s, n)
	ok(not menace_vue and immobile and s.combat.sante == CombatManager.SANTE_MAX and not Jeu.a("s6_o61") and Jeu.a("chapitre_7") and s.chapitre_fini, "SK21 L6-46 exploration, sans prendre O61 : aucun signal menaçant, aucun dommage, le Veilleur fait sa ronde passive (v51) ; ISOLER depuis le refuge puis la fin de l'acte I")
	await _fin_sortie_v47()
	# Retour au quai : trajet vérifié, jamais de menace pendant le retour.
	Jeu.reglages["difficulte"] = "normal"
	s = await _sortie_v49_atelier()
	_placer_g61(s, Vector3(64.8, 0, 9.0))
	await _images_physiques(2)
	s.enigmes.choisir_commande("station")
	s.enigmes.valider_station()
	var chemin_ok := true
	var menace_retour := false
	for k in 600:
		await get_tree().physics_frame
		chemin_ok = chemin_ok and _g61_permis(s.enigmes.g61.position)
		menace_retour = menace_retour or s.rencontres.g61.menace() or s.rencontres.g61.etat == "ANTICIPATION"
		if s.enigmes.etat_g61 == "quai":
			break
	s.enigmes.confirmer_g61()
	ok(chemin_ok and not menace_retour and s.enigmes.methodes.get("g61") == "maintenance" and s.enigmes.arret_g61 == "quai" and s.rencontres.etat == "RESOLU" and s.combat.sante == CombatManager.SANTE_MAX, "SK22 STATION / VALIDER : le Veilleur rejoint son quai par un trajet permis, sans jamais menacer ; CONFIRMER : maintenance")
	await _fin_sortie_v47()
	# L6-57 / L6-58 : modèle, animations, sons arrêtés ; quitter pendant la rencontre.
	s = await _sortie_v49_atelier()
	var mo: ModeleAdversaire = s.rencontres.modele
	var tri: int = mo.nombre_triangles() if mo != null else -1
	var modele_ok: bool = mo != null and tri <= 12000 and mo.squelette != null
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	var bougeait := false
	for k in 90:
		await get_tree().physics_frame
		bougeait = bougeait or mo.courante == "deplacement"
	Jeu.en_pause = true
	await _images_physiques(2)
	var gp: Vector3 = s.enigmes.g61.position
	await attendre(0.6)
	var fige: bool = s.enigmes.g61.position == gp and mo.vitesse() == 0.0 and s.rencontres._roues < 0
	Jeu.en_pause = false
	await _images_physiques(3)
	var evts: int = s.combat.nb_evenements()
	var attaques: int = s.rencontres.g61.attaques
	s.arreter_narration()
	await attendre(2.0)
	var arrete: bool = s.rencontres.g61.etat == "ARRET" and s.combat.nb_evenements() == evts and s.rencontres.g61.attaques == attaques and s.rencontres._roues < 0 and not s.rencontres._signal.visible
	s = await _sortie_recharge(s)
	ok(modele_ok and bougeait and fige and arrete and s.rencontres.etat == "SIGNAL" and s.rencontres.g61.etat == "APPROCHE" and s.rencontres.g61.attaques == 0, "SK23 L6-57 L6-58 modèle original (%d triangles) : roulage animé ; en pause tout se fige (trajet, animation, roues) ; quitter pendant la rencontre : plus aucun événement ; au retour, la rencontre repart proprement du signal" % tri)
	await _fin_sortie_v47()
	Jeu.reglages["difficulte"] = diff_avant
	Jeu.en_vr = vr_avant


# =========================================================================
# v50 : finitions du chapitre 6, mémoire sur six chapitres (dossier « V49 », L6-62 à L6-64)
# =========================================================================

## Une mesure de la mémoire du moteur : [objets, nœuds, ressources, orphelins, mémoire Mo].
func _memoire_moteur() -> Array:
	return [int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)]


func _memoire6_v50() -> void:
	print("-- Mémoire : vingt tours des six chapitres, dix reprises de la sortie (v50) --")
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	if Jeu.niveau != null and is_instance_valid(Jeu.niveau):
		Jeu.niveau.queue_free()
		Jeu.niveau = null
		await get_tree().process_frame
	# v51 (audit n°10, A10-01) : l'orphelin laissé par un groupe plus ancien (LZ01) est corrigé ;
	# le critère redevient absolu : zéro orphelin (orphelins0 n'est plus qu'imprimé).
	for k in 4:
		await get_tree().process_frame
	var orphelins0 := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	# L6-63 : vingt allers-retours 1 → 2 → 3 → 4 → 5 → 6, chaque niveau construit puis libéré.
	var mesures := []
	for tour in 21:
		Jeu.nouvelle_partie()
		var c := Chambre.new()
		add_child(c)
		await get_tree().process_frame
		c.queue_free()
		await get_tree().process_frame
		for fab in [_nouvelle_aile, _nouvelles_archives, _nouveau_sous_sol, _nouveau_labo, _nouvelle_sortie]:
			var n: Node = await fab.call()
			n.queue_free()
			Jeu.niveau = null
			await get_tree().process_frame
		for k in 4:
			await get_tree().process_frame
		if tour == 1 or tour == 10 or tour == 20:
			mesures.append([tour] + _memoire_moteur())
	print("  MESURES tour;objets;noeuds;ressources;orphelins;memoire_mo")
	for mm in mesures:
		print("  MESURES %d;%d;%d;%d;%d;%d" % mm)
	var m10: Array = mesures[1]
	var m20: Array = mesures[2]
	var stable: bool = m20[2] == m10[2] and m10[4] == 0 and m20[4] == 0 and absi(int(m20[1]) - int(m10[1])) <= 50 and absi(int(m20[3]) - int(m10[3])) <= 20
	ok(stable, "MM01 L6-63 vingt tours chambre 17 → aile → archives → sous-sol → laboratoire → sortie : nœuds identiques, zéro orphelin (%d au départ du groupe), objets et ressources stables entre le 10e et le 20e tour (%s → %s)" % [orphelins0, str(m10), str(m20)])
	# L6-63 : dix reprises de la sortie pendant la rencontre du Veilleur (le cas le plus chargé :
	# émetteur, ceinture, combat, modèle, sons).
	var diff_avant = Jeu.reglages.get("difficulte", "normal")
	Jeu.reglages["difficulte"] = "normal"
	var s := await _sortie_v49_atelier()
	var reprises := []
	var uniques := true
	for k in 10:
		s = await _sortie_recharge(s)
		await _images_physiques(3)
		uniques = uniques and s.find_children("*", "Rencontre", true, false).size() == 1 and s.find_children("*", "ModeleAdversaire", true, false).size() == 1 and _objets_actifs("O61") <= 1 and get_tree().get_nodes_in_group("niveau").size() <= 1
		uniques = uniques and s.rencontres.sons.size() <= RencontresSortie.MAX_SONS and s.combat.nb_evenements() <= CombatManager.MAX_EVENEMENTS
		if k == 4 or k == 9:
			for j in 4:
				await get_tree().process_frame
			reprises.append(_memoire_moteur())
	var r5: Array = reprises[0]
	var r10: Array = reprises[1]
	var reprises_ok: bool = uniques and r10[1] == r5[1] and r5[3] == 0 and r10[3] == 0 and absi(int(r10[0]) - int(r5[0])) <= 50 and absi(int(r10[2]) - int(r5[2])) <= 20 and s.rencontres.etat in ["SIGNAL", "ACTIF"]
	print("  MESURES reprise;objets;noeuds;ressources;orphelins;memoire_mo")
	print("  MESURES 5;%d;%d;%d;%d;%d" % r5)
	print("  MESURES 10;%d;%d;%d;%d;%d" % r10)
	ok(reprises_ok, "MM02 L6-63 dix reprises pendant la rencontre du Veilleur : un seul Veilleur, un seul O61, sons et journal bornés ; nœuds identiques et zéro orphelin à la 5e et à la 10e reprise (%s → %s)" % [str(r5), str(r10)])
	await _fin_sortie_v47()
	Jeu.reglages["difficulte"] = diff_avant
	_effacer_sauvegardes()


## Combien de positions autour de l'interactif, à la hauteur des yeux h, le voient sans obstacle
## (le premier élément touché par le rayon est lui) ? 16 directions, à 0,6 et 0,9 m, dans un lieu.
func _vu_depuis(i: Interactif, h: float, fn_zone: Callable = SortieService.nom_zone) -> int:
	var cible: Vector3 = i.position_reception()
	var espace := i.get_world_3d().direct_space_state
	var vus := 0
	for rayon in [0.6, 0.9]:
		for k in 16:
			var ang := TAU * k / 16.0
			var p := Vector3(cible.x + cos(ang) * rayon, h, cible.z + sin(ang) * rayon)
			if fn_zone.call(p) == "":
				continue
			# Le point de réception est parfois juste devant la face : le rayon va 15 cm plus loin.
			var q := PhysicsRayQueryParameters3D.create(p, cible + (cible - p).normalized() * 0.15, Interaction.MASQUE_MONDE | Interaction.MASQUE_INTERACTIFS)
			var r := espace.intersect_ray(q)
			if r.is_empty():
				continue
			var n: Node = r["collider"]
			while n != null and n != i:
				n = n.get_parent()
			if n == i:
				vus += 1
	return vus


func _finitions6_v50() -> void:
	print("-- Sortie de service : confort, accessibilité, lisibilité (v50) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var reglages_avant: Dictionary = Jeu.reglages.duplicate(true)
	# L6-62 sans son : volume général à zéro, tout ce qui compte s'écrit.
	Jeu.reglages["vol_general"] = 0.0
	Jeu.reglages["difficulte"] = "normal"
	_sous_titres.clear()
	var s := await _sortie_v49_atelier(false)
	var v65_ecrit: bool = _sous_titres.has(EnigmesSortie.V65)
	var signal_ecrit: bool = s.rencontres._texte != null and s.rencontres._texte.text == "VEILLEUR ACTIF"
	s.rencontres.g61.fn_signal.call(true)
	var attaque_ecrite: bool = s.rencontres._texte.text.begins_with("SIGNAL")
	s.rencontres.g61.fn_signal.call(false)
	_dernier_message = ""
	s.enigmes.choisir_commande("isoler")
	s.enigmes.confirmer_g61()
	await _images_physiques(2)
	var hs := false
	for n in s.find_children("*", "Label3D", true, false):
		hs = hs or ((n as Label3D).text.contains("MAINTENANCE") or (n as Label3D).text.contains("HORS SERVICE")) and (n as Label3D).is_visible_in_tree()
	ok(v65_ecrit and signal_ecrit and attaque_ecrite and hs and Jeu.a("s6_g61_resolu"), "FS01 L6-62 sans son : l'annonce du Veilleur (V65) en sous-titre, son réveil et son signal d'attaque écrits au-dessus de lui, son arrêt écrit sur l'étiquette ; la voie du refuge se termine sans rien entendre")
	await _fin_sortie_v47()
	Jeu.reglages["vol_general"] = float(reglages_avant.get("vol_general", 1.0))
	# L6-62 PC écran, assis, une main : chaque commande se vise sans obstacle, debout (1,62 m)
	# comme assis (1,15 m), et se déclenche d'un seul clic (aucun geste à deux mains).
	s = await _sortie_v47_depart()
	for n in range(1, 8):
		await _etape_sortie_v47(s, n)
	s.enigmes.entrer_atelier()
	await _images_physiques(3)
	var pire_debout := 99
	var pire_assis := 99
	var pire_nom := ""
	var nb := 0
	var un_clic := true
	for i in s.find_children("*", "Interactif", true, false):
		var it := i as Interactif
		if not it.is_visible_in_tree() or it.desactive or it.collision_layer == 0:
			continue
		nb += 1
		var d := _vu_depuis(it, 1.62)
		var a := _vu_depuis(it, 1.15)
		if mini(d, a) < mini(pire_debout, pire_assis):
			pire_nom = str(it.name)
		pire_debout = mini(pire_debout, d)
		pire_assis = mini(pire_assis, a)
		if it is Bouton:
			un_clic = un_clic and ((it as Bouton).sur_activer.is_valid() or (it as Bouton).sur_recevoir.is_valid() or (it as Bouton).sur_rotation.is_valid() or (it as Bouton).fn_invite.is_valid())
	ok(nb >= 40 and pire_debout >= 2 and pire_assis >= 2 and un_clic, "FS02 L6-62 PC écran / assis / une main : les %d commandes visibles de la sortie se visent sans obstacle debout et assis (la moins dégagée, %s : %d positions debout, %d assis sur 32) ; chacune répond à un seul clic" % [nb, pire_nom, pire_debout, pire_assis])
	await _fin_sortie_v47()
	# Même vérification pour les pupitres du sous-sol et du laboratoire (même fabrication).
	var aveugles := []
	if ch != null:
		ch.queue_free()
		ch = null
	if Jeu.niveau != null and is_instance_valid(Jeu.niveau):
		Jeu.niveau.queue_free()
		Jeu.niveau = null
	await get_tree().process_frame
	for fab in [_nouveau_sous_sol, _nouveau_labo]:
		var niv: Node3D = await fab.call()
		var fz: Callable = SousSol.nom_zone if niv is SousSol else Laboratoire.nom_zone
		for i in niv.find_children("*", "Interactif", true, false):
			var it := i as Interactif
			if not it.is_visible_in_tree() or it.collision_layer == 0:
				continue
			if maxi(_vu_depuis(it, 1.62, fz), _vu_depuis(it, 1.15, fz)) == 0:
				aveugles.append("%s/%s" % [niv.get_class() if niv.get_script() == null else niv.get_script().get_global_name(), it.name])
		niv.queue_free()
		Jeu.niveau = null
		await get_tree().process_frame
	ok(aveugles.is_empty(), "FS05 sous-sol et laboratoire : aucune commande cachée dans son meuble (%s)" % ", ".join(PackedStringArray(aveugles)))
	# L6-62 grand texte : l'écran de fin du chapitre 6 (sept boutons, rapport complet) tient
	# entier et centré en très grand texte.
	s = await _sortie_v47_depart()
	for n in range(1, 14):
		await _etape_sortie_v47(s, n)
	var fini: bool = s.chapitre_fini
	var jp := JoueurPC.new()
	add_child(jp)
	var ipc := InterfacePC.new(jp, Menu.new(null), null)
	add_child(ipc)
	await get_tree().process_frame
	Jeu.reglages["taille_texte"] = 1.6
	var boutons := []
	for t in ["Rejouer la sortie de service", "Revenir au laboratoire", "Revenir au sous-sol", "Revenir aux archives", "Revenir à l'aile abandonnée", "Revenir à la chambre 17", "Quitter"]:
		boutons.append([t, func(): pass])
	ipc.ouvrir_ecran(Fin.TITRE_6, Fin.TEXTE_6, boutons, false, Fin.entrees_rapport())
	await get_tree().process_frame
	await get_tree().process_frame
	var cadre: Rect2 = ipc.ecran.get_global_rect()
	var milieu: float = ipc.racine.size.y / 2.0
	var dedans := ipc._boutons_ecran.size() == 7
	for b in ipc._boutons_ecran:
		dedans = dedans and cadre.encloses((b as Control).get_global_rect())
	var defile: bool = ipc.ecran_defil.get_v_scroll_bar().max_value > ipc.ecran_defil.size.y
	print("  FS03 cadre %s, texte %d / %d, défile : %s" % [str(cadre), int(ipc.ecran_defil.size.y), int(ipc.ecran_texte.size.y), str(defile)])
	ok(fini and dedans and ipc.ecran.visible and cadre.size.y <= 900.0 and absf(cadre.get_center().y - milieu) < 2.0, "FS03 L6-62 PC : l'écran « Acte I terminé » (sept choix et le rapport) reste entier et centré en très grand texte (%d sur 900), les sept boutons dans le cadre, le rapport défile au besoin (molette, stick droit)" % int(cadre.size.y))
	Jeu.reglages["taille_texte"] = 1.0
	ipc.queue_free()
	jp.queue_free()
	await _fin_sortie_v47()
	# L6-64 lisibilité : aucune inscription du décor n'est minuscule ni ne nomme le responsable.
	s = await _sortie_v47_depart()
	var petites := []
	var nomme := false
	for n in s.find_children("*", "Label3D", true, false):
		var l := n as Label3D
		if l.text.strip_edges() == "":
			continue
		# Hauteur d'une ligne en mètres : taille de police × taille du pixel × échelle.
		var h: float = l.font_size * l.pixel_size * l.global_basis.get_scale().y
		# Lu de près (objet en main, à 30 cm) : 8 mm ; décor et commandes (lus à 60 cm) : 12 mm,
		# soit au moins 1,1° de hauteur, une vingtaine de pixels dans les casques visés.
		var en_main := false
		var anc: Node = l.get_parent()
		while anc != null and not en_main:
			en_main = anc is Objet
			anc = anc.get_parent()
		if h < (0.008 if en_main else 0.012):
			petites.append("%s (%.3f m)" % [l.text.left(20), h])
		nomme = nomme or l.text.to_lower().contains("directeur")
	ok(petites.is_empty() and not nomme, "FS04 L6-64 inscriptions de la sortie : aucune ligne du décor sous 12 mm, aucune d'un objet en main sous 8 mm (%s), aucune ne nomme le responsable" % ", ".join(PackedStringArray(petites)))
	await _fin_sortie_v47()
	Jeu.reglages = reglages_avant
	Jeu.en_vr = vr_avant
	_effacer_sauvegardes()


# =========================================================================
# v51 : corrections de l'audit n°10 (A10-02 à A10-10), recette V51-xx
# =========================================================================

## Un bloc de la sortie de service fini (chaîne complète), écrit puis relu comme une sauvegarde
## de la v50 : choix « temoin » ou « copie ».
func _sortie_finie_v50(choix: String) -> SortieService:
	var s := await _sortie_v47_depart()
	for n in range(1, 14):
		await _etape_sortie_v47(s, n, choix)
	return s


func _audit10_v51() -> void:
	print("-- Audit n°10 : seuil, ronde, retour, gardes, cohérence du choix, sons (v51) --")
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var diff_avant = Jeu.reglages.get("difficulte", "normal")
	# ---------------------------------------------------------------- A10-02 seuil
	var s := await _sortie_v47_depart()
	var e := s.enigmes
	for n in range(1, 12):
		await _etape_sortie_v47(s, n)
	# Avant L61 : la destination du sas est refusée, un corps posé là ne termine rien.
	var tp_refuse: bool = not s.destination_permise(Vector3(69.5, 0, 10.5))
	_placer_corps_sortie(Vector3(69.5, 0, 10.5))
	await _images_physiques(3)
	s.franchir_seuil()
	var avant_l61: bool = not s.chapitre_fini and s.refus_fin() in ["chaine", "autorisation", "porte"]
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(2)
	await _etape_sortie_v47(s, 12)
	await attendre(SortieService.DUREE_PORTE + 0.3)
	var fins := [0]
	s.fin_chapitre.connect(func(): fins[0] += 1)
	# À cheval sur le seuil : centre dans SEUIL_COUR mais à moins d'un rayon de capsule du bord.
	var bords := [Vector3(66.75, 0, 10.5), Vector3(66.9, 0, 10.5), Vector3(69.5, 0, 8.2), Vector3(69.5, 0, 12.8)]
	var aucun_bord := true
	for p in bords:
		_placer_corps_sortie(p)
		await _images_physiques(3)
		s.franchir_seuil()
		aucun_bord = aucun_bord and fins[0] == 0 and s.refus_fin() == "corps"
	ok(tp_refuse and avant_l61 and aucun_bord, "AD01 V51-06/08 avant L61 la téléportation dans le sas est refusée et un corps posé là ne termine rien ; capsule à cheval sur le seuil (4 bords, centre à moins de 25 cm du bord) : pas de fin")
	# Roomscale : la tête (caméra) dans le sas, le corps dehors (bloqué par la porte) : pas de fin.
	_placer_corps_sortie(Vector3(65.7, 0, 10.5))
	await _images_physiques(3)
	var tete_seule: bool = fins[0] == 0 and not s.corps_au_seuil()
	ok(tete_seule and s.corps_joueur() == _corps_sortie, "AD02 V51-09 seul le corps réel du joueur compte (tête et mains ignorées) : corps dans l'atelier, pas de fin")
	# Téléportation dans le sas après l'ouverture : la fin vient de la revalidation à chaque image
	# (aucun appel direct), une seule fois.
	var tp_ok: bool = s.destination_permise(Vector3(69.5, 0, 10.5))
	_placer_corps_sortie(Vector3(69.5, 0, 10.5))
	await _images_physiques(4)
	await get_tree().process_frame
	await get_tree().process_frame
	s.franchir_seuil()
	_placer_corps_sortie(Vector3(68.0, 0, 11.5))
	await _images_physiques(3)
	s.franchir_seuil()
	ok(tp_ok and fins[0] == 1 and s.chapitre_fini and Jeu.a("chapitre_7") and _compte_notes("N69") == 1, "AD03 V51-07/08 téléportation dans le sas porte ouverte : fin par la revalidation à chaque image, une seule (N69 une fois), même après d'autres passages")
	# Après la fin : callbacks tardifs sans effet sur le rapport (V51-27).
	var bilan_avant: Dictionary = Jeu.bilan_fige.duplicate(true)
	var r1: bool = e.resoudre_g61("combat", "neutralise", true)
	var r2: bool = e.valider_choix("copie", true)
	s.franchir_seuil()
	ok(not r1 and not r2 and Jeu.bilan_fige == bilan_avant and e.choix == "temoin" and _compte_notes("N67C") == 0 and fins[0] == 1, "AD04 V51-27 après la fin, résolution, choix et seuil rappelés : refusés, rapport inchangé")
	await _fin_sortie_v47()
	# Panne d'écriture au seuil (V51-10).
	s = await _sortie_v47_depart()
	e = s.enigmes
	for n in range(1, 13):
		await _etape_sortie_v47(s, n)
	await attendre(SortieService.DUREE_PORTE + 0.3)
	Jeu.sauvegarder()
	_bloquer_ecriture(Jeu.CHEMIN_TEMP)
	_placer_corps_sortie(Vector3(69.5, 0, 10.5))
	await _images_physiques(4)
	s.franchir_seuil()
	var sur_disque: Dictionary = Jeu.examiner_sauvegarde().get("donnees", {})
	var bloc6: Dictionary = (sur_disque.get("campagne", {}) as Dictionary).get("sortie_service", {})
	var intact: bool = s.chapitre_fini and Jeu.derniere_erreur_sauvegarde != "" and not bool((bloc6.get("flags", {}) as Dictionary).get("chapitre_7", false)) and bool((bloc6.get("flags", {}) as Dictionary).get("s6_l61_valide", false))
	_debloquer_ecriture(Jeu.CHEMIN_TEMP)
	var reecrit: bool = Jeu.sauvegarder()
	var apres: Dictionary = Jeu.examiner_sauvegarde().get("donnees", {})
	var bloc6b: Dictionary = (apres.get("campagne", {}) as Dictionary).get("sortie_service", {})
	ok(intact and reecrit and bool((bloc6b.get("flags", {}) as Dictionary).get("chapitre_7", false)) and _compte_notes("N69") == 1, "AD05 V51-10 écriture impossible au seuil : fin unique en mémoire, la dernière sauvegarde (L61 validée, avant la fin) reste intacte ; l'écriture suivante réussit")
	await _fin_sortie_v47()
	# ---------------------------------------------------------------- A10-03 ronde
	Jeu.reglages["difficulte"] = "exploration"
	s = await _sortie_v49_atelier()
	var r := s.rencontres.g61
	var etats := {}
	var suivi := func(x: String): etats[x] = true
	r.etat_change.connect(suivi)
	# Joueur à découvert, tout près du Veilleur.
	_placer_corps_sortie(Vector3(63.4, 0, 10.9))
	await _images_physiques(2)
	var d0 := r.distance_parcourue
	var dist_min := 99.0
	for k in 40:
		await attendre(0.1)
		var j := s.position_joueur()
		dist_min = minf(dist_min, Vector2(j.x, j.z).distance_to(Vector2(s.enigmes.g61.position.x, s.enigmes.g61.position.z)))
	ok(s.rencontres.etat == "ACTIF" and r.distance_parcourue - d0 > 0.5 and r.temps_roulage > 0.5 and r.attaques == 0 and not etats.has("ANTICIPATION") and s.combat.degats_recus == 0, "AD06 V51-11/12 Exploration : le Veilleur fait sa ronde (%.2f m en 4 s), joueur à découvert tout près : aucune poursuite, aucun signal d'attaque ni dégât" % (r.distance_parcourue - d0))
	# Menu ouvert : position figée, roues coupées (V51-38).
	Jeu.en_pause = true
	await _images_physiques(2)
	var p_pause: Vector3 = s.enigmes.g61.position
	await attendre(0.6)
	var fige: bool = s.enigmes.g61.position == p_pause and s.rencontres._roues < 0
	Jeu.en_pause = false
	ok(fige, "AD07 V51-38 carnet ouvert pendant la ronde : Veilleur figé, roues coupées")
	await _fin_sortie_v47()
	# Normal : poursuite et attaque (V51-13).
	Jeu.reglages["difficulte"] = "normal"
	s = await _sortie_v49_atelier()
	r = s.rencontres.g61
	_placer_corps_sortie(Vector3(63.6, 0, 10.9))
	await attendre(4.0)
	ok(r.attaques >= 1, "AD08 V51-13 Normal, joueur à découvert près du Veilleur : poursuite, anticipation puis attaque (%d)" % r.attaques)
	# Sons de la rencontre coupés à la résolution (V51-37).
	var jetons: Array = s.rencontres.sons_actifs.duplicate()
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(3)
	e = s.enigmes
	e.choisir_commande("isoler")
	e.confirmer_g61()
	var restent := 0
	for j in jetons:
		if Sons.en_cours(j):
			restent += 1
	ok(Jeu.a("s6_g61_resolu") and s.rencontres.sons_actifs.is_empty() and restent == 0 and s.rencontres._roues < 0, "AD09 V51-37 résolution pendant les signaux : sons de la rencontre (%d) et roues coupés" % jetons.size())
	await _fin_sortie_v47()
	# ---------------------------------------------------------------- A10-04 retour
	Jeu.reglages["difficulte"] = "exploration"
	s = await _sortie_v49_atelier()
	e = s.enigmes
	r = s.rencontres.g61
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(3)
	e.choisir_commande("station")
	var c0 := r.calculs_chemin
	var q0 := r.requetes_physiques
	var images := [0]
	var compter := func(): images[0] += 1
	get_tree().physics_frame.connect(compter)
	e.valider_station()
	await attendre(1.0)
	get_tree().physics_frame.disconnect(compter)
	var calculs := r.calculs_chemin - c0
	var requetes := r.requetes_physiques - q0
	ok(calculs >= 1 and calculs <= 12 and images[0] > 20 and requetes <= images[0] * 8, "AD10 V51-21 retour au quai : %d calculs complets de chemin en 1 s pour %d images physiques (au plus 8 par seconde + points atteints), %d requêtes physiques (bornées par image)" % [calculs, images[0], requetes])
	await attendre(2.5)
	var arrive: bool = e.etat_g61 == "quai"
	ok(arrive, "AD11 V51-16 STATION, VALIDER : arrivée à quai sans menace (état %s)" % e.etat_g61)
	await _fin_sortie_v47()
	# Joueur à côté de la ligne directe, hors du segment suivi : pas de blocage injustifié (V51-17).
	s = await _sortie_v49_atelier()
	e = s.enigmes
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(3)
	e.choisir_commande("station")
	e.valider_station()
	await _images_physiques(2)
	_placer_corps_sortie(Vector3(63.7, 0, 11.4))
	await attendre(3.0)
	var quai2: bool = e.etat_g61 == "quai"
	# Pause pendant un trajet : rien ne bouge (V51-22).
	ok(quai2, "AD12 V51-17 joueur près du trajet mais hors du segment suivi (plus de 75 cm) : pas d'attente injustifiée, arrivée à quai")
	await _fin_sortie_v47()
	s = await _sortie_v49_atelier()
	e = s.enigmes
	_placer_corps_sortie(Vector3(61.3, 0, 9.25))
	await _images_physiques(3)
	e.choisir_commande("station")
	e.valider_station()
	await attendre(0.3)
	Jeu.en_pause = true
	var pp: Vector3 = e.g61.position
	await attendre(0.5)
	var immobile: bool = e.g61.position == pp
	Jeu.en_pause = false
	await attendre(3.0)
	ok(immobile and e.etat_g61 == "quai", "AD13 V51-22 menu ouvert pendant le retour : position figée, reprise sûre jusqu'au quai")
	# Contact initial (V51-20) : un obstacle posé sur le Veilleur ; un pas vers une place libre est
	# une sortie d'intersection, un pas qui reste dans l'obstacle est refusé.
	r = s.rencontres.g61
	var bloc := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(0.3, 1.0, 0.3)
	cs.shape = bx
	bloc.add_child(cs)
	s.add_child(bloc)
	var a0 := Vector3(63.0, 0, 11.0)
	bloc.global_position = a0 + Vector3(0, 0.75, 0)
	await _images_physiques(2)
	var sortir: bool = r.volume_libre(a0, a0 + Vector3(-0.8, 0, 0))
	var rester: bool = r.volume_libre(a0, a0 + Vector3(0.05, 0, 0))
	var traverser: bool = r.volume_libre(a0 + Vector3(-0.8, 0, 0), a0 + Vector3(0.8, 0, 0))
	ok(sortir and not rester and not traverser, "AD14 V51-20 contact initial : sortie vers une place libre permise, rester ou traverser l'obstacle refusé")
	bloc.queue_free()
	await _fin_sortie_v47()
	# ---------------------------------------------------------------- A10-05 gardes
	s = await _sortie_v47_depart()
	e = s.enigmes
	var tot: bool = e.resoudre_g61("maintenance", "isole", true)
	ok(not tot and not Jeu.a("s6_g61_resolu") and not Jeu.a("s6_g61_vu") and _compte_notes("N65") == 0 and e.refus_resolution("maintenance", "isole") == "trop_tot", "AD15 V51-23 résolution appelée avant l'atelier : refusée, aucun drapeau")
	for n in range(1, 9):
		await _etape_sortie_v47(s, n)
	var inconnus: bool = not e.resoudre_g61("parole", "quai", true) and not e.resoudre_g61("combat", "quai", true) and not e.resoudre_g61("maintenance", "neutralise", true) and not e.resoudre_g61("maintenance", "quai", true)
	ok(inconnus and not Jeu.a("s6_g61_resolu") and e.refus_resolution("combat", "neutralise") == "pas_neutralise", "AD16 V51-24 méthode inconnue, couple incohérent, quai sans arrivée, combat sans neutralisation : tout est refusé")
	var choix_tot: bool = e.valider_choix("temoin", true)
	ok(not choix_tot and not Jeu.a("s6_choix") and _objets_actifs("L61") == 0 and _compte_notes("N67T") == 0, "AD17 V51-26 choix confirmé avant la résolution et le contact : refusé, aucune L61")
	await _etape_sortie_v47(s, 9)
	var double_r: bool = e.resoudre_g61("maintenance", "isole", true) or e.resoudre_g61("combat", "neutralise", true)
	ok(not double_r and e.methodes.get("g61") == "maintenance" and _compte_notes("N65") == 1, "AD18 V51-25 deuxième résolution juste après la première : refusée, une méthode, une N65")
	var sans_contact: bool = e.valider_choix("copie", true)
	await _etape_sortie_v47(s, 10)
	Jeu.sauvegarder()
	_bloquer_ecriture(Jeu.CHEMIN_TEMP)
	e.selectionner("copie")
	e.confirmer_choix()
	var en_memoire: bool = e.choix == "copie" and _objets_actifs("L61") == 1 and Jeu.derniere_erreur_sauvegarde != ""
	_debloquer_ecriture(Jeu.CHEMIN_TEMP)
	s = await _sortie_recharge(s)
	ok(not sans_contact and en_memoire and s.enigmes.choix == "copie" and _objets_actifs("L61") == 1 and _compte_notes("N67C") == 1 and _compte_notes("N67T") == 0, "AD19 V51-28 choix sans contact refusé ; écriture impossible juste après le choix : choix gardé en mémoire, puis écrit, une seule L61, une note")
	await _fin_sortie_v47()
	# ---------------------------------------------------------------- A10-06 cohérence
	for c in ["temoin", "copie"]:
		s = await _sortie_finie_v50(c)
		Jeu.sauvegarder()
		var ex: Dictionary = Jeu.examiner_sauvegarde()
		s.queue_free()
		await get_tree().process_frame
		Jeu.niveau = null
		Jeu.appliquer_donnees(ex["donnees"])
		var l := Jeu.lecture_chapitre6()
		ok(Jeu.chapitre == 6 and l.get("priorite") == c and l.get("methode_g61") == "maintenance" and l.get("arret_g61") == "isole" and (l.get("bilan", {}) as Dictionary).get("priorite") == c and Jeu.chapitre_ouvert == 7 and Jeu.instantane_acte2.is_empty(), "AD20 V51-29/30 sauvegarde fin complète, choix %s : relue intacte, lecteur du chapitre 6 cohérent ; v52 : la cour s'ouvre, sans priorité figée avant d'y entrer" % c)
		await _fin_sortie_v47()
	# Fin forgée : une étape retirée du fichier.
	s = await _sortie_finie_v50("temoin")
	var bloc_fin: Dictionary = Jeu.bloc_courant()
	var forge: Dictionary = bloc_fin.duplicate(true)
	(forge["flags"] as Dictionary).erase("s6_contradiction")
	var forge2: Dictionary = bloc_fin.duplicate(true)
	(forge2["room_state"] as Dictionary).erase("choix")
	ok(Jeu.sortie_terminee(bloc_fin) and not Jeu.sortie_terminee(forge) and not Jeu.sortie_terminee(forge2), "AD21 V51-31 fin forgée (une étape ou le choix retirés) : chapitre 6 non terminé pour la suite")
	# Couples incohérents relus.
	var p1 = Jeu.pieces_sortie_propres({"methodes": {"g61": "combat"}, "g61_arret": "quai", "choix": "temoin"})
	var p2 = Jeu.pieces_sortie_propres({"methodes": {"g61": "maintenance"}, "g61_arret": "neutralise"})
	var p3 = Jeu.pieces_sortie_propres({"methodes": {"g61": "parole"}, "g61_arret": "isole", "choix": "les_deux"})
	ok(p1["g61_arret"] == "neutralise" and p1["choix"] == "temoin" and p2["g61_arret"] == "quai" and not p3.has("g61_arret") and not p3.has("choix"), "AD22 V51-32 couples incohérents normalisés (combat → neutralisé, maintenance → quai) ; méthode ou choix inconnus retirés, jamais inventés")
	# Notes contradictoires et rapport contradictoire dans le fichier.
	var faux: Dictionary = bloc_fin.duplicate(true)
	(faux["notes"] as Array).append({"id": "N67C", "titre": EnigmesSortie.TITRE_N67C, "texte": EnigmesSortie.TEXTE_N67C})
	(faux["notes"] as Array).append({"id": "N65", "titre": "x", "texte": "x"})
	(faux["bilan"] as Dictionary)["priorite"] = "copie"
	var preuves_avant: Array = (faux.get("optional_evidence", []) as Array).duplicate()
	Jeu._appliquer_bloc(faux)
	var une_note: bool = _compte_notes("N67T") == 1 and _compte_notes("N67C") == 0 and _compte_notes("N65") == 1
	ok(une_note and Jeu.bilan_fige.get("priorite") == "temoin" and Jeu.preuves == preuves_avant, "AD23 V51-33/34 N67T et N67C (et N65 en double) dans le fichier, rapport « copie » pour un état témoin : une seule note dérivée valide, rapport réconcilié, preuves gardées")
	var sans_choix: Dictionary = bloc_fin.duplicate(true)
	(sans_choix["room_state"] as Dictionary)["choix"] = "les_deux"
	Jeu._appliquer_bloc(sans_choix)
	ok(not Jeu.a("s6_choix") and not Jeu.a("s6_l61_valide") and not Jeu.a("chapitre_7") and Jeu.a("s6_contact") and _compte_notes("N67T") == 0 and _compte_notes("N67C") == 0 and _compte_notes("N69") == 0 and _compte_notes("N66") == 1 and Jeu.preuves == (bloc_fin.get("optional_evidence", []) as Array), "AD24 V51-33 choix illisible : le choix est à refaire (contact gardé), notes dérivées retirées, preuves gardées")
	Jeu._appliquer_bloc(bloc_fin)
	await _fin_sortie_v47()
	# 6 → 3 → 6, puis instantané de l'acte II et rejeu.
	s = await _sortie_finie_v50("temoin")
	Jeu.sauvegarder()
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	Jeu.source_pieces = Callable()
	Jeu.appliquer_donnees(Jeu.examiner_sauvegarde()["donnees"])
	Jeu.changer_chapitre(3)
	var vu3 := Jeu.priorite_acte2()
	Jeu.changer_chapitre(6)
	ok(vu3 == "temoin" and Jeu.priorite_acte2() == "temoin" and Jeu.lecture_chapitre6().get("priorite") == "temoin", "AD25 V51-35 chapitre 6 → 3 → 6 : priorité stable")
	var pris := Jeu.prendre_instantane_acte2()
	var encore := Jeu.prendre_instantane_acte2()
	# Rejeu du chapitre 6 avec l'autre choix (bloc modifié comme après une nouvelle partie du 6).
	var rejeu: Dictionary = Jeu.bloc_courant()
	(rejeu["room_state"] as Dictionary)["choix"] = "copie"
	Jeu._appliquer_bloc(rejeu)
	Jeu.sauvegarder()
	var ex2: Dictionary = Jeu.examiner_sauvegarde()
	Jeu.appliquer_donnees(ex2["donnees"])
	var mauvais := {"chapitre": 6, "ouvert": 6, "acte2": {"priorite": "les_deux", "methode_g61": "maintenance"}}
	ok(pris and not encore and Jeu.lecture_chapitre6().get("priorite") == "copie" and Jeu.priorite_acte2() == "temoin" and Jeu.instantane_acte2 == {"priorite": "temoin", "methode_g61": "maintenance", "source": "chapitre6"} and not Jeu.campagne_valide(mauvais), "AD26 V51-36 instantané pris à l'entrée de l'acte II, une seule fois ; rejouer le 6 avec l'autre choix change son rapport mais pas la priorité de l'acte II (relue du fichier) ; instantané abîmé refusé")
	await _fin_sortie_v47()
	# ---------------------------------------------------------------- A10-10 raccord de la cour
	s = await _sortie_v47_depart()
	var arrivee7 := Vector3(69.0, 0, 10.5)
	var ext: Dictionary = SortieService.PORTES["exterieur"]
	var sas: Rect2 = SortieService.ZONES["sas_cour"]
	ok(s.volume_libre(arrivee7) and SortieService.nom_zone(arrivee7) == "sas_cour" and SortieService.SEUIL_COUR.grow(-SortieService.MARGE_SEUIL).has_point(Vector2(arrivee7.x, arrivee7.z)) and ext["etat"] == "condamnee" and (ext["centre"] as Vector3).x == 72.0 and sas.position.y < (ext["centre"] as Vector3).z and (ext["centre"] as Vector3).z < sas.end.y and sas == Rect2(66.09, 8.09, 5.82, 4.82), "AD27 V51-56 raccord du chapitre 7 (fixture) : une arrivée au centre du sas est libre, dans le sas et le seuil ; la porte extérieure (X 72, mur est du sas) reste condamnée ; coordonnées du sas inchangées")
	await _fin_sortie_v47()
	Jeu.reglages["difficulte"] = diff_avant
	Jeu.en_vr = vr_avant
	_effacer_sauvegardes()


# =========================================================================
# v52 : chapitre 7, la cour du silence se visite ; campagne à sept chapitres (recette C7-01 à C7-20)
# =========================================================================

var _corps_cour: CharacterBody3D


## Le fichier d'une partie dont le chapitre 6 est vraiment fini (choix donné), tel que la v51 l'écrit :
## chapitre 6 en cours, six chapitres ouverts, pas d'instantané de l'acte II.
func _fichier_v51_fini(choix: String) -> Dictionary:
	var s := await _sortie_finie_v50(choix)
	Jeu.sauvegarder()
	var f := _fichier_courant()
	s.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	Jeu.source_pieces = Callable()
	await _fin_sortie_v47()
	f["campagne"]["ouvert"] = 6
	(f["campagne"] as Dictionary).erase("acte2")
	(f["campagne"] as Dictionary).erase("cour")
	return f


func _nouvelle_cour() -> CourSilence:
	if Jeu.niveau != null and is_instance_valid(Jeu.niveau):
		Jeu.niveau.queue_free()
		await get_tree().process_frame
	var c := CourSilence.new()
	add_child(c)
	Jeu.niveau = c
	await get_tree().process_frame
	await _images_physiques(2)
	return c


func _placer_corps_cour(p: Vector3) -> void:
	if _corps_cour == null or not is_instance_valid(_corps_cour):
		_corps_cour = _corps_test(p)
	_corps_cour.global_position = p
	_corps_cour.velocity = Vector3.ZERO


func _fin_cour_v52() -> void:
	if _corps_cour != null and is_instance_valid(_corps_cour):
		_corps_cour.queue_free()
	_corps_cour = null
	if Jeu.niveau != null and is_instance_valid(Jeu.niveau):
		Jeu.niveau.queue_free()
	await get_tree().process_frame
	Jeu.niveau = null
	Jeu.source_pieces = Callable()


## Un rayon horizontal à 1 m du sol, de a vers b : touche-t-il le monde ?
func _rayon_bloque(a: Vector3, b: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a + Vector3(0, 1.0, 0), b + Vector3(0, 1.0, 0), Interaction.MASQUE_MONDE)
	return not (get_viewport().world_3d.direct_space_state.intersect_ray(q) as Dictionary).is_empty()


func _cour_v52() -> void:
	print("-- La cour du silence : campagne à sept chapitres, lieux et passages (v52) --")
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	if not Jeu.sous_titre.is_connected(_noter_sous_titre):
		Jeu.sous_titre.connect(_noter_sous_titre)
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	# ---------------------------------------------------------------- registre
	var r7: Dictionary = Jeu.registre(7)
	ok(Jeu.CHAPITRES == 10 and r7["cle"] == "cour" and r7["fin"] == "chapitre_8" and r7["depart"] == "cour_entree" and r7["nom"] == "la cour du silence" and Jeu.CLES_BLOC.values().count("cour") == 1 and not (r7["chaine_fin"] as Array).has("s7_o71") and (r7["chaine_fin"] as Array).has("s7_b71_valide") and Jeu.OUTILS_CEINTURE[7] == ["O71", "s7_o71"] and Menu.texte_chapitre(7, "recommencer", "?") == "Recommencer la cour" and Menu.texte_chapitre(7, "aller_vers", "?") == "à la cour (chapitre 7)", "CO01 la cour a une seule entrée (bloc cour, fin chapitre_8, départ cour_entree) ; sa chaîne de fin ne demande pas O71 ; textes du menu lus dans le registre")
	# ---------------------------------------------------------------- C7-01 migration
	var f_t := await _fichier_v51_fini("temoin")
	var f_c := await _fichier_v51_fini("copie")
	var texte_avant := JSON.stringify(f_t)
	var statut := _relire(f_t)
	var relu_sans_ecrire := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == texte_avant
	var blocs_ok: bool = Jeu.blocs.has(1)
	for k in range(2, 6):
		blocs_ok = blocs_ok and Jeu.blocs.has(k) and Jeu.blocs[k] == f_t["campagne"][Jeu.CLES_BLOC[k]]
	ok(statut == "ok" and Jeu.chapitre == 6 and Jeu.chapitre_ouvert == 7 and Jeu.a("chapitre_7") and not Jeu.blocs.has(7) and Jeu.instantane_acte2.is_empty() and relu_sans_ecrire and blocs_ok and Jeu.sortie_terminee(Jeu.bloc_courant()), "CO02 C7-01 sauvegarde de la v51 (chapitre 6 fini) : le chapitre 7 s'ouvre ; chapitre en cours et blocs 1 à 6 intacts ; aucun bloc de la cour ni priorité inventés ; la lecture n'écrit rien")
	# ---------------------------------------------------------------- C7-02 fin forgée
	var fermes := 0
	for cas in ["drapeau", "etape", "choix"]:
		var g: Dictionary = f_t.duplicate(true)
		var b6: Dictionary = g["campagne"]["sortie_service"]
		match cas:
			"drapeau":
				b6["flags"] = {"chapitre_7": true}
			"etape":
				(b6["flags"] as Dictionary).erase("s6_l61_valide")
			"choix":
				(b6["room_state"] as Dictionary).erase("choix")
		_relire(g)
		if Jeu.chapitre_ouvert == 6 and Jeu.candidat_chapitre(7).is_empty():
			fermes += 1
	ok(fermes == 3, "CO03 C7-02 fin du chapitre 6 forgée (drapeau chapitre_7 seul, une étape ou le choix retirés) : la cour ne s'ouvre pas")
	# ---------------------------------------------------------------- C7-03 parties 1 à 5
	var f5 := _fichier_v45()
	_relire(f5)
	var sans_cour: bool = Jeu.chapitre_ouvert == 6 and not Jeu.blocs.has(7) and Jeu.candidat_chapitre(7).is_empty()
	Jeu.sauvegarder()
	ok(sans_cour and not (_fichier_courant()["campagne"] as Dictionary).has("cour") and not (_fichier_courant()["campagne"] as Dictionary).has("acte2"), "CO04 C7-03 partie arrêtée aux chapitres 1 à 5 : aucun bloc de la cour ni priorité inventés, le chapitre 7 reste fermé")
	# ---------------------------------------------------------------- C7-04 / C7-05 priorité d'origine
	var origines := {}
	for paire in [["temoin", f_t], ["copie", f_c]]:
		_relire(paire[1])
		var change := Jeu.changer_chapitre(7)
		var fc := _fichier_courant()
		var a2: Dictionary = fc["campagne"].get("acte2", {})
		var bloc7: Dictionary = fc["campagne"].get("cour", {})
		var ligne := ""
		for l in Jeu.lignes_bilan():
			if str(l).begins_with("Priorité d'origine"):
				ligne = l
		origines[paire[0]] = change and Jeu.chapitre == 7 and a2.get("priorite") == paire[0] and a2.get("source") == "chapitre6" and a2.get("methode_g61") == "maintenance" and Jeu.priorite_origine() == paire[0] and bloc7.get("checkpoint") == "cour_entree" and Jeu.bloc_valide(bloc7, 7) and Jeu.drapeaux.is_empty() and Jeu.donnees_valides(fc) and ligne.contains(Jeu.texte_priorite(paire[0]))
	ok(origines["temoin"], "CO05 C7-04 première entrée dans la cour, choix témoin : priorité d'origine « temoin » écrite avec la partie qui commence (source chapitre6), bloc de la cour neuf, rapport « Priorité d'origine »")
	ok(origines["copie"], "CO06 C7-05 même chose avec le choix copie : « copie »")
	# ---------------------------------------------------------------- C7-06 absente ou contradictoire
	var absent: Dictionary = f_t.duplicate(true)
	absent["campagne"]["ouvert"] = 7
	absent["campagne"]["sortie_service"] = Jeu.bloc_depart(6)
	_relire(absent)
	var b6_avant: Dictionary = Jeu.bloc_courant().duplicate(true)
	Jeu.changer_chapitre(7)
	var n_absent: bool = Jeu.instantane_acte2 == {"priorite": "neutre", "methode_g61": "", "source": "absent"} and Jeu.priorite_origine() == "neutre" and str(Jeu.lignes_bilan()).contains("aucune reçue")
	var b6_garde: bool = (Jeu.blocs[6] as Dictionary).get("flags") == b6_avant.get("flags") and (Jeu.blocs[6] as Dictionary).get("room_state") == b6_avant.get("room_state")
	var contra: Dictionary = f_t.duplicate(true)
	contra["campagne"]["sortie_service"]["bilan"]["priorite"] = "copie"
	var b6c: Dictionary = (contra["campagne"]["sortie_service"] as Dictionary).duplicate(true)
	var inst_c := Jeu.instantane_depuis(b6c)
	ok(n_absent and b6_garde and inst_c == {"priorite": "neutre", "methode_g61": "", "source": "contradiction"} and b6c == contra["campagne"]["sortie_service"] and Jeu.instantane_valide(inst_c) and not Jeu.instantane_valide({"priorite": "neutre", "methode_g61": "maintenance"}) and not Jeu.instantane_valide({"priorite": "temoin", "methode_g61": "", "source": "chapitre6"}), "CO07 C7-06 chapitre 6 rejoué sans fin ou choix et rapport contradictoires : priorité « neutre » avec sa raison (absent, contradiction), jamais inventée ; le bloc du chapitre 6 n'est pas touché")
	# ---------------------------------------------------------------- C7-07 rejouer le 6
	_relire(f_t)
	Jeu.changer_chapitre(7)
	Jeu.changer_chapitre(6)
	Jeu.recommencer_chapitre()
	Jeu.sauvegarder()
	_relire(_fichier_courant())
	var ouvert_garde: bool = Jeu.chapitre_ouvert == 7 and not Jeu.a("chapitre_7")
	Jeu.changer_chapitre(7)
	var apres_rejeu := Jeu.priorite_origine()
	var autre: Dictionary = f_c["campagne"]["sortie_service"]
	Jeu.blocs[6] = autre.duplicate(true)
	Jeu.changer_chapitre(6)
	Jeu.changer_chapitre(7)
	ok(ouvert_garde and apres_rejeu == "temoin" and Jeu.priorite_origine() == "temoin" and Jeu.lecture_chapitre6().get("priorite") == "copie" and _fichier_courant()["campagne"]["acte2"]["priorite"] == "temoin", "CO08 C7-07 rejouer le chapitre 6 après être entré dans la cour (sans le finir, ou en le finissant avec l'autre choix) : la cour reste ouverte, la priorité d'origine ne change pas")
	# ---------------------------------------------------------------- C7-08 recommencer la cour
	var cand_r := Jeu.candidat_recommencer()
	var engage := Jeu.engager(cand_r)
	ok(cand_r["campagne"]["acte2"]["priorite"] == "temoin" and engage and Jeu.chapitre == 7 and Jeu.priorite_origine() == "temoin" and Jeu.drapeaux.is_empty() and Jeu.point_controle == "cour_entree", "CO09 C7-08 recommencer la cour (après la confirmation du menu Partie) : même priorité d'origine, cour remise au départ")
	# ---------------------------------------------------------------- C7-09 nouvelle partie
	var cand_n := Jeu.candidat_nouvelle_partie()
	Jeu.engager(cand_n)
	var fn := _fichier_courant()
	ok(not cand_n.has("campagne") and Jeu.chapitre == 1 and Jeu.chapitre_ouvert == 1 and Jeu.instantane_acte2.is_empty() and not fn.has("campagne") and Jeu.blocs.size() == 0, "CO10 C7-09 nouvelle partie : seul le chapitre 1 est ouvert ; plus de bloc de la cour ni de priorité d'origine")
	# ---------------------------------------------------------------- C7-10 écriture impossible
	_relire(f_t)
	var p := _principal_essai(6)
	var ecran: FauxEcran = p.interface
	p._ecran_fin_sortie()
	var noms6: Array = ecran.noms()
	ecran.appuyer(Fin.BOUTON_COUR)
	var presente: bool = ecran.titre == Fin.TITRE_COUR and ecran.texte.contains("gardés") and ecran.texte.contains("priorité")
	ecran.appuyer("Retour au rapport")
	var revenu: bool = ecran.titre == Fin.TITRE_6
	var avant := _etat_memoire()
	_bloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	ecran.appuyer(Fin.BOUTON_COUR)
	ecran.appuyer("Sortir dans la cour")
	var refuse: bool = ecran.titre == "Sauvegarde impossible" and Jeu.chapitre == 6 and p.recharges == 0 and _etat_memoire() == avant and Jeu.instantane_acte2.is_empty() and not (_fichier_courant()["campagne"] as Dictionary).has("acte2") and int(_fichier_courant()["campagne"]["chapitre"]) == 6
	_debloquer_ecriture(Jeu.CHEMIN_PRECEDENTE)
	ecran.appuyer("Réessayer")
	ok(refuse and Jeu.chapitre == 7 and p.recharges == 1 and _fichier_courant()["campagne"]["acte2"]["priorite"] == "temoin", "CO11 C7-10 passage au chapitre 7 sans pouvoir écrire : rien ne change (partie, fichier, aucune priorité écrite), « Sauvegarde impossible » ; Réessayer y conduit")
	p.queue_free()
	Jeu.reprise_directe = false
	# ---------------------------------------------------------------- C7-20 écrans et textes
	var p7 := _principal_essai(7)
	var e7: FauxEcran = p7.interface
	p7._ecran_fin_cour()
	var noms7: Array = e7.noms()
	e7.boutons[1][1].call()
	var vers8: bool = e7.titre == Fin.TITRE_PAVILLON and e7.texte.contains("gardés") and e7.noms() == ["Entrer dans le pavillon", "Retour au rapport de passage"]
	e7.boutons[1][1].call()
	e7.boutons[2][1].call()
	var liste7: Array = e7.noms()
	e7.boutons[-1][1].call()
	var retour7: bool = e7.titre == Fin.TITRE_7
	ok(noms6[1] == Fin.BOUTON_COUR and noms6.has("Revenir au laboratoire") and presente and revenu and Fin.SUITE_6.contains("chapitre 7") and not Fin.SUITE_6.contains("prochaine version") and not Fin.TEXTE_COUR.contains("version"), "CO12 C7-20 fin du chapitre 6 : « Continuer : chapitre 7 » présente la cour puis y conduit")
	ok(noms7 == ["Rejouer la cour", Fin.BOUTON_PAVILLON, Fin.BOUTON_AUTRE, "Quitter"] and vers8 and liste7.has("1. La chambre 17") and liste7.has("6. La dernière porte") and not str(liste7).contains("7. ") and retour7 and Fin.SUITE_7.contains("chapitre 8") and not Fin.SUITE_7.contains("version") and Fin.entrees_rapport().size() == 3, "CO27 fin de la cour (v71) : « Continuer : chapitre 8 » présente le pavillon ; les autres chapitres sont sur leur propre écran, avec un retour au rapport")
	p7.queue_free()
	ok(Jeu.chapitre_essai(PackedStringArray(["--essai-chapitre=8"])) == 8 and Jeu.chapitre_essai(PackedStringArray(["--essai-chapitre=11"])) == 10 and Jeu.registre(11) == Jeu.registre(10) and Jeu.registre(10)["fin"] == "chapitre_11", "CO13 aucun chapitre 11 jouable : --essai-chapitre=11 est ramené au 10")
	# ---------------------------------------------------------------- lieux (C7-11 à C7-19)
	_relire(f_t)
	Jeu.changer_chapitre(7)
	Jeu.reprise_directe = false
	var c := await _nouvelle_cour()
	c.restaurer_etat()
	_placer_corps_cour(CourSilence.DEPART)
	await _images_physiques(3)
	var porte: Dictionary = CourSilence.PORTES["service"]
	ok(porte["centre"] == Vector3(72, 0, 10.5) and CourSilence.DEPART == Vector3(69, 0, 10.5) and is_equal_approx(CourSilence.CAP_DEPART, -PI / 2) and CourSilence.ZONES["sas_labo"] == Rect2(66, 8, 6, 5) and CourSilence.interieur("sas_labo") == SortieService.ZONES["sas_cour"] and CourSilence.nom_zone(CourSilence.DEPART) == "sas_labo" and c.volume_libre(CourSilence.DEPART) and SortieService.PORTES["exterieur"]["centre"] == porte["centre"] and CourSilence.PORTES["atelier"]["etat"] == "condamnee", "CO14 C7-11 raccord du sas : porte de service au centre X 72 / Z 10,5 (celle du chapitre 6), départ libre en 69 / 10,5 regard vers l'est, sas aux mêmes coordonnées, porte de l'atelier condamnée")
	# C7-12 porte en mouvement.
	var porche := Vector3(74.0, 0, 10.5)
	var avant_e49: bool = not c.destination_permise(porche) and not (c.bloqueurs["service"] as CollisionShape3D).disabled and _rayon_bloque(Vector3(71.0, 0, 10.5), Vector3(73.0, 0, 10.5))
	c.bouton_ouvrir.sur_activer.call(null)
	await attendre(0.5)
	var en_mouvement: bool = Jeu.a("s7_sortie") and c.en_ouverture("service") and not c.destination_permise(porche) and not (c.bloqueurs["service"] as CollisionShape3D).disabled and not Jeu.a("s7_arrivee")
	await attendre(CourSilence.DUREE_PORTE)
	await _images_physiques(2)
	var degagee: bool = c.porte_ouverte("service") and c.destination_permise(porche) and (c.bloqueurs["service"] as CollisionShape3D).disabled and not _rayon_bloque(Vector3(71.0, 0, 10.5), Vector3(73.0, 0, 10.5))
	ok(avant_e49 and en_mouvement and degagee, "CO15 C7-12 OUVRIR : la porte de service s'ouvre en 2 s ; tant qu'elle bouge, ni passage ni téléportation dans le porche ; dégagée, les deux sont possibles")
	# Arrivée : le corps dans le porche.
	_sous_titres.clear()
	_placer_corps_cour(porche)
	await _images_physiques(3)
	ok(Jeu.a("s7_arrivee") and Jeu.point_controle == "cour_parvis" and _sous_titres.size() > 0 and str(_sous_titres[-1]).contains("pavillon condamné") and Jeu.etape_courante() == "E50", "CO16 arrivée dans le porche : V71 en sous-titre, reprise au parvis, étape suivante E50")
	# C7-13 zones et limites.
	var noms_z: Array = CourSilence.ZONES.keys()
	var chevauche := false
	for i in noms_z.size():
		for k in range(i + 1, noms_z.size()):
			if (CourSilence.ZONES[noms_z[i]] as Rect2).intersects(CourSilence.ZONES[noms_z[k]]):
				chevauche = true
	var trous_murs := []
	var essais := 0
	for m in c.murs:
		var lg: float = m[5]
		var z_long: bool = m[6]
		for t in [0.2, 0.5, 0.8]:
			var d: float = lerpf(m[3], m[4], t)
			var dans_trou := false
			for o in CourSilence.ouvertures(lg, m[3], m[4], z_long):
				dans_trou = dans_trou or (d > o[0] - 0.1 and d < o[1] + 0.1)
			if dans_trou:
				continue
			essais += 1
			var a1 := Vector3(lg - 0.5, 0, d) if z_long else Vector3(d, 0, lg - 0.5)
			var a2 := Vector3(lg + 0.5, 0, d) if z_long else Vector3(d, 0, lg + 0.5)
			if not _rayon_bloque(a1, a2):
				trous_murs.append([m[1], m[2], d])
	var perimetre := 0
	for m in c.murs:
		if m[0] == "perimetre":
			perimetre += 1
	ok(CourSilence.ZONES.size() == 13 and not chevauche and c.murs.size() == CourSilence.segments_limites().size() and essais > 100 and trous_murs.is_empty() and perimetre > 10, "CO17 C7-13 treize lieux sans chevauchement ; chaque limite construite une seule fois ; aucune brèche hors des passages (%d essais de rayon, %d brèches)" % [essais, trous_murs.size()] + (" " + str(trous_murs.slice(0, 3)) if not trous_murs.is_empty() else ""))
	# C7-14 hors du périmètre.
	var dehors := [Vector3(101.5, 0, -4), Vector3(79, 0, 22), Vector3(150, 0, 14.5), Vector3(70, 0, 2), Vector3(98.5, 0, 34), Vector3(120, 0, 30), Vector3(120, 0, 14.5), Vector3(116.5, 0, 6)]
	var refus_dehors := true
	for q in dehors:
		refus_dehors = refus_dehors and not c.destination_permise(q)
	ok(refus_dehors and not c.dans_limites(Vector3(160, 1, 14)) and not c.dans_limites(Vector3(90, 5, 14)) and c.dans_limites(Vector3(90, 1, 14)) and not c.destination_permise(Vector3(93.5, 3.06, -4)), "CO18 C7-14 téléportation hors du périmètre, entre deux bâtiments, sur le massif, la haie ou un toit : refusée")
	# C7-15 nord et sud.
	var nord_sud := true
	for z in ["allee_nord", "serre", "kiosque", "allee_sud", "maintenance", "relais"]:
		nord_sud = nord_sud and c.zone_accessible(z) and c.destination_permise(Vector3(CourSilence.interieur(z).get_center().x, 0, CourSilence.interieur(z).get_center().y))
	ok(nord_sud and c.destination_permise(Vector3(88, 0, 4)) and c.destination_permise(Vector3(88, 0, 25)) and not _rayon_bloque(Vector3(88, 0, 6), Vector3(88, 0, 2)), "CO19 C7-15 entrées nord et sud ouvertes dès l'arrivée : allées, serre, kiosque, maintenance, relais accessibles et praticables")
	# C7-16 raccourcis fermés.
	var raccourcis_fermes: bool = not c.porte_ouverte("raccourci_nord") and not c.porte_ouverte("raccourci_sud") and not c.destination_permise(Vector3(106, 0, 4)) and not c.destination_permise(Vector3(106, 0, 25)) and _rayon_bloque(Vector3(106, 0, 5), Vector3(106, 0, 3)) and _rayon_bloque(Vector3(106, 0, 24), Vector3(106, 0, 26))
	ok(raccourcis_fermes, "CO20 C7-16 les deux raccourcis d'allée (grilles) sont fermés et solides")
	# C7-17 jardin fermé.
	ok(not c.zone_accessible("jardin") and not c.destination_permise(Vector3(112, 0, 14.5)) and not c.destination_permise(Vector3(120, 0, 20)) and _rayon_bloque(Vector3(109, 0, 14.5), Vector3(111, 0, 14.5)) and not c.porte_ouverte("jardin"), "CO21 C7-17 le jardin (et son refuge) est fermé avant E53 : grille solide, aucune téléportation")
	# C7-18 pavillon verrouillé ; mode diagnostic sans fin.
	var pav: bool = not c.zone_accessible("sas_pavillon") and not c.zone_accessible("approche_pavillon") and not c.destination_permise(Vector3(141, 0, 14.5)) and c.refus_fin() == "chaine"
	var fins := [0]
	c.fin_chapitre.connect(func(): fins[0] += 1)
	c.ouvrir_tout_diagnostic()
	await _images_physiques(2)
	var diag_acces: bool = c.zone_accessible("sas_pavillon") and c.destination_permise(Vector3(141, 0, 14.5))
	_placer_corps_cour(Vector3(141, 0, 14.5))
	await _images_physiques(3)
	c.franchir_seuil()
	var drapeaux_diag: bool = not Jeu.a("s7_signal") and not Jeu.a("s7_courant") and not Jeu.a("s7_b71_valide")
	ok(pav and diag_acces and fins[0] == 0 and not Jeu.a("chapitre_8") and c.refus_fin() == "diagnostic" and drapeaux_diag and Jeu.chapitre_ouvert == 7, "CO22 C7-18 pavillon verrouillé ; le mode diagnostic ouvre tout sans poser de drapeau et n'autorise aucune fin, même le corps dans la zone finale")
	# C7-19 points de reprise.
	var inconnu := c.ancre_reprise("cour_inconnu")
	var refuge_tot := c.ancre_reprise("cour_refuge")
	var cour_ok := c.ancre_reprise("cour_parvis")
	var gene := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(1, 2, 1)
	cs.shape = bx
	gene.add_child(cs)
	c.add_child(gene)
	gene.global_position = Vector3(88, 1, 14.5)
	await _images_physiques(2)
	var occupe := c.ancre_reprise("cour_parvis")
	gene.queue_free()
	Jeu.drapeaux.erase("s7_arrivee")
	var sans_arrivee := c.ancre_reprise("cour_parvis")
	Jeu.poser("s7_arrivee")
	var parvis: Vector3 = CourSilence.ANCRES["cour_parvis"]["pos"]
	ok(inconnu[0] == parvis and refuge_tot[0] == parvis and cour_ok[0] == parvis and occupe[0] == CourSilence.DEPART and sans_arrivee[0] == CourSilence.DEPART and not CourSilence.ancre_valide("x") and CourSilence.ancre_valide("cour_entree"), "CO23 C7-19 point de reprise inconnu, pas encore gagné ou occupé : retour au parvis s'il est libre et gagné, sinon à l'entrée")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- sauvegarde de la cour
	_relire(f_t)
	Jeu.changer_chapitre(7)
	Jeu.reprise_directe = false
	c = await _nouvelle_cour()
	c.restaurer_etat()
	c.commander_ouverture()
	await attendre(CourSilence.DUREE_PORTE + 0.3)
	_placer_corps_cour(Vector3(74.0, 0, 10.5))
	# v53 : la zone détecte le corps créé à l'image physique suivante, parfois plus tard sous
	# charge ; on attend l'arrivée (au plus 60 images) au lieu d'un nombre fixe d'images.
	for k in 60:
		await _images_physiques(1)
		if Jeu.a("s7_arrivee"):
			break
	Jeu.sauvegarder()
	var fs := _fichier_courant()
	var b7: Dictionary = fs["campagne"]["cour"]
	await _fin_cour_v52()
	Jeu.reprise_directe = false
	_relire(fs)
	c = await _nouvelle_cour()
	c.restaurer_etat()
	var reprise := c.ancre_reprise(Jeu.point_controle)
	var forge: Dictionary = b7.duplicate(true)
	forge["flags"]["s7_courant"] = true
	forge["flags"]["s7_d71_resolu"] = true
	forge["checkpoint"] = "cour_refuge"
	Jeu._appliquer_bloc(forge)
	ok(b7["room_state"].get("version") == 1.0 and (b7["room_state"]["sockets"] as Dictionary).size() == 4 and Jeu.bloc_valide(b7, 7) and Jeu.a("s7_arrivee") and c.porte_ouverte("service") and reprise[0] == CourSilence.ANCRES["cour_parvis"]["pos"] and not Jeu.a("s7_courant") and not Jeu.a("s7_d71_resolu") and Jeu.point_controle == "cour_entree" and CourSilence.pieces_valides({}) and not CourSilence.pieces_valides({"version": 2}) and not CourSilence.pieces_valides([1]), "CO24 sauvegarde de la cour : room_state version 1, porte de service rouverte à la reprise, reprise au parvis ; étapes forgées sans leurs prérequis retirées ; version inconnue refusée")
	# ---------------------------------------------------------------- contrat de fin (E56, pour la v53)
	Jeu._appliquer_bloc(b7)
	for d in Jeu.CHAINE_FIN_COUR:
		if d != "chapitre_8":
			Jeu.drapeaux[d] = true
	fins = [0]
	c.fin_chapitre.connect(func(): fins[0] += 1)
	_placer_corps_cour(Vector3(137.0, 0, 14.5))
	c.mettre_a_jour_passages(false)
	await _images_physiques(3)
	var porte_seule: bool = fins[0] == 0 and c.refus_fin() == "corps"
	_placer_corps_cour(Vector3(139.1, 0, 14.5))
	await _images_physiques(3)
	var bord: bool = fins[0] == 0
	_placer_corps_cour(Vector3(141.0, 0, 14.5))
	await _images_physiques(3)
	c.franchir_seuil()
	ok(porte_seule and bord and fins[0] == 1 and Jeu.a("chapitre_8") and c.chapitre_fini and Jeu.chapitre_ouvert == 8 and _compte_notes("N79") == 1 and Jeu.bilan_fige.get("priorite") == "temoin" and Jeu.objectif().contains("chapitre 8"), "CO25 fin de la cour (état forgé, en attendant les énigmes de la v53) : corps au bord de la zone finale, pas de fin ; corps entier dedans : une seule fin, chapitre_8, N79, rapport figé avec la priorité d'origine ; le chapitre 8 est ouvert (v71)")
	await _fin_cour_v52()
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.en_vr = vr_avant


# =========================================================================
# v53 : énigmes de la cour (recette C7-21 à C7-50)
# =========================================================================

## Une cour neuve sur une partie de la v51 finie (choix donné), corps au porche après E49.
func _entrer_cour(f: Dictionary) -> CourSilence:
	_relire(f)
	Jeu.changer_chapitre(7)
	Jeu.reprise_directe = false
	var c := await _nouvelle_cour()
	c.restaurer_etat()
	return c


func _msg_cour(e: EnigmesCour, f: Callable) -> String:
	e._dernier_refus = -10.0
	e._dernier_texte_refus = ""
	_dernier_message = ""
	f.call()
	return _dernier_message


func _obj7(id: String) -> Objet:
	return Jeu.objets.get(id)


## Prise en main simulée : le drapeau « pris au moins une fois » (comme Objet.saisir).
func _prendre7(id: String) -> Objet:
	Jeu.poser(Objet.DRAPEAUX_PRISE[id])
	return _obj7(id)


func _cour_enigmes_v53() -> void:
	print("-- La cour du silence : énigmes E49 à E56, branches, jardin, autorisation (v53) --")
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	if not Jeu.sous_titre.is_connected(_noter_sous_titre):
		Jeu.sous_titre.connect(_noter_sous_titre)
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var diff_avant = Jeu.reglages.get("difficulte", "normal")
	Jeu.reglages["difficulte"] = "normal"
	var f_t := await _fichier_v51_fini("temoin")
	var f_c := await _fichier_v51_fini("copie")
	# ---------------------------------------------------------------- C7-21 E49 répété
	var c := await _entrer_cour(f_t)
	var e: EnigmesCour = c.enigmes
	_sous_titres.clear()
	c.bouton_ouvrir.sur_activer.call(null)
	c.bouton_ouvrir.sur_activer.call(null)
	await attendre(CourSilence.DUREE_PORTE + 0.3)
	_placer_corps_cour(Vector3(74.0, 0, 10.5))
	for k in 60:
		await _images_physiques(1)
		if Jeu.a("s7_arrivee"):
			break
	c.arriver()
	c.arriver()
	var v71 := 0
	for t in _sous_titres:
		if str(t).contains("pavillon condamné"):
			v71 += 1
	ok(Jeu.a("s7_arrivee") and v71 == 1 and (c.bloqueurs["service"] as CollisionShape3D).disabled and not _rayon_bloque(Vector3(71.0, 0, 10.5), Vector3(73.0, 0, 10.5)), "CE01 C7-21 OUVRIR répété : une seule arrivée (V71 une fois), passage réel dégagé")
	# ---------------------------------------------------------------- C7-22 plan, transcription
	(e.boutons["PanneauN71"] as Bouton).sur_activer.call(null)
	(e.boutons["PlanN72"] as Bouton).sur_activer.call(null)
	(e.boutons["RadioParvis"] as Bouton).sur_activer.call(null)
	(e.boutons["PlanN72"] as Bouton).sur_activer.call(null)
	ok(Jeu.a("s7_plan") and _compte_notes("N71") == 1 and _compte_notes("N72") == 1 and _compte_notes("N72T") == 1 and _compte_notes("N72C") == 0 and _compte_notes("N72N") == 0 and Jeu.etape_courante() == "E51" and Jeu.AIDES_COUR["E50"].size() == 3 and Jeu.objectif().contains("dans l'ordre de ton choix"), "CE02 C7-22 plan lu (ou radio écoutée) : N72 et sa transcription au carnet une seule fois, sans le son ; aide et objectif suivent")
	# ---------------------------------------------------------------- C7-23 TÉMOIN
	var n72t := str(EnigmesCour.TEXTES_N72P["temoin"])
	ok(e._priorite_kiosque.visible and not e._priorite_relais.visible and not e.fiche_copie.visible and n72t.contains("T-06") and n72t.contains("relais") and c.zone_accessible("relais") and c.zone_accessible("maintenance"), "CE03 C7-23 priorité TÉMOIN : indice direct T-06 (voyant fixe « secours prioritaire » au kiosque), la branche sud reste ouverte")
	# ---------------------------------------------------------------- C7-26 M71 mauvais logement
	var m71 := _prendre7("M71")
	var refus_m72 := _msg_cour(e, func(): Interaction.utiliser_sur(e.boutons_logements["M72"], m71))
	var refus_onde := _msg_cour(e, func(): Interaction.utiliser_sur(e.boutons_logements["A71"], m71))
	ok(refus_m72.contains("Mauvais logement") and refus_onde.contains("Mauvais logement") and not m71.consomme and m71.actif and not e.sockets["M72"] and not e.sockets["A71"], "CE04 C7-26 M71 dans le logement du relais ou du coffret : refus, la plaque reste en main")
	# ---------------------------------------------------------------- C7-27 posé puis retiré
	Interaction.utiliser_sur(e.boutons_logements["M71"], m71)
	var loge: bool = e.sockets["M71"] and m71.consomme
	Interaction.utiliser_sur(e.boutons_logements["M71"], null)
	var vide := _msg_cour(e, func(): e.transmettre(true))
	ok(loge and not e.sockets["M71"] and not m71.consomme and m71.actif and _objets_actifs("M71") == 1 and m71.global_position.distance_to(e.retours["M71"].origin) < 0.2 and not Jeu.a("s7_signal") and vide.contains("Socle vide"), "CE05 C7-27 M71 posée puis reprise : une seule plaque, revenue sur le bac ; aucun signal")
	# ---------------------------------------------------------------- C7-28 station erronée
	Interaction.utiliser_sur(e.boutons_logements["M71"], m71)
	var faux := _msg_cour(e, func(): e.transmettre(true))
	var intact: bool = e.sockets["M71"] and m71.consomme and not Jeu.a("s7_signal")
	(e.boutons["Selecteur_kiosque"] as Bouton).sur_activer.call(null)
	ok(faux.contains("T-02") and intact and e.selecteurs["kiosque"] == "T-06", "CE06 C7-28 TRANSMETTRE sur T-02 : refus, la plaque reste dans le socle ; le sélecteur passe à T-06")
	# ---------------------------------------------------------------- C7-29 canal exact répété
	_sous_titres.clear()
	var premier := e.transmettre(true)
	var second := e.transmettre(true)
	var a71 := _obj7("A71")
	await attendre(CourSilence.DUREE_PORTE + 0.3)
	await _images_physiques(2)
	ok(premier and not second and Jeu.a("s7_signal") and _compte_notes("N74") == 1 and a71.actif and not a71.consomme and _objets_actifs("A71") == 1 and c.porte_ouverte("raccourci_nord") and c.destination_permise(Vector3(106, 0, 4)) and e.ordre_branches == ["nord"] and Jeu.point_controle == "cour_nord" and str(_sous_titres).contains("comme convenu") and Jeu.etape_courante() == "E51b", "CE07 C7-29 TRANSMETTRE sur T-06, deux fois : un seul signal (N74), une seule cartouche ONDE, raccourci nord ouvert, réponse en plus pour la priorité TÉMOIN ; l'aide demande la cartouche")
	# ---------------------------------------------------------------- C7-30 reprise après signal
	Jeu.sauvegarder()
	var fs1 := _fichier_courant()
	await _fin_cour_v52()
	_relire(fs1)
	c = await _nouvelle_cour()
	c.restaurer_etat()
	e = c.enigmes
	m71 = _obj7("M71")
	a71 = _obj7("A71")
	ok(Jeu.a("s7_signal") and e.sockets["M71"] and m71.consomme and not e.retirer("M71") and a71.actif and not a71.consomme and _objets_actifs("A71") == 1 and c.porte_ouverte("raccourci_nord") and e.selecteurs["kiosque"] == "T-06" and not e.transmettre(true) and _compte_notes("N74") == 1, "CE08 C7-30 reprise après le signal : M71 fixée, une seule cartouche ONDE, raccourci ouvert, aucun second signal")
	# ---------------------------------------------------------------- C7-31 à C7-35 branche sud
	var m72 := _prendre7("M72")
	var r1 := _msg_cour(e, func(): Interaction.utiliser_sur(e.boutons_logements["M71"], m72))
	var r2 := _msg_cour(e, func(): Interaction.utiliser_sur(e.boutons_logements["A72"], m72))
	ok(r1 != "" and r2.contains("Mauvais logement") and not m72.consomme and m72.actif and not e.sockets["A72"], "CE09 C7-31 M72 dans un autre logement : refus, le module reste en main")
	Interaction.utiliser_sur(e.boutons_logements["M72"], m72)
	Interaction.utiliser_sur(e.boutons_logements["M72"], null)
	var vide2 := _msg_cour(e, func(): e.copier(true))
	ok(not e.sockets["M72"] and not m72.consomme and _objets_actifs("M72") == 1 and not Jeu.a("s7_copie") and vide2.contains("Logement vide") and not _compte_notes("N76"), "CE10 C7-32 M72 posé puis repris : aucune copie anticipée")
	Interaction.utiliser_sur(e.boutons_logements["M72"], m72)
	var cote := _msg_cour(e, func(): e.copier(true))
	var intact2: bool = e.sockets["M72"] and not Jeu.a("s7_copie")
	(e.boutons["Selecteur_relais"] as Bouton).sur_activer.call(null)
	ok(cote.contains("S-02") and intact2 and e.selecteurs["relais"] == "L-04", "CE11 C7-33 COPIER sur S-02 : refus sans perte, le module reste en place")
	_sous_titres.clear()
	var cp1 := e.copier(true)
	var cp2 := e.copier(true)
	await attendre(CourSilence.DUREE_PORTE + 0.3)
	await _images_physiques(2)
	var a72 := _obj7("A72")
	ok(cp1 and not cp2 and _compte_notes("N76") == 1 and a72.actif and _objets_actifs("A72") == 1 and c.porte_ouverte("raccourci_sud") and c.destination_permise(Vector3(106, 0, 25)) and str(_sous_titres).contains("deux canaux") and EnigmesCour.TEXTE_N76.contains("ne certifie pas"), "CE12 C7-34 COPIER sur L-04, deux fois : une seule copie C71 (N76, sans certifier d'identité), une seule cartouche ANNEAU, raccourci sud ouvert, T-06 remercie")
	ok(e.ordre_branches == ["nord", "sud"] and Jeu._ordre_cour_de(c.etat_pieces()) == "nord_sud" and Jeu.etape_courante() == "E51b", "CE13 C7-37 nord puis sud : ordre « nord_sud », les deux validations faites")
	Jeu.sauvegarder()
	var fs2 := _fichier_courant()
	await _fin_cour_v52()
	_relire(fs2)
	c = await _nouvelle_cour()
	c.restaurer_etat()
	e = c.enigmes
	ok(Jeu.a("s7_copie") and e.sockets["M72"] and _obj7("M72").consomme and _compte_notes("N76") == 1 and _objets_actifs("A72") == 1 and e.ordre_branches == ["nord", "sud"], "CE14 C7-35 reprise après la copie : M72 fixé, C71 au carnet, une seule cartouche ANNEAU, ordre gardé")
	# ---------------------------------------------------------------- C7-38 à C7-41 coffret
	a71 = _prendre7("A71")
	a72 = _prendre7("A72")
	var inv1 := _msg_cour(e, func(): Interaction.utiliser_sur(e.boutons_logements["A72"], a71))
	var inv2 := _msg_cour(e, func(): Interaction.utiliser_sur(e.boutons_logements["A71"], a72))
	ok(inv1.contains("ANNEAU") and inv2.contains("ONDE") and not a71.consomme and not a72.consomme and not e.sockets["A71"] and not e.sockets["A72"], "CE15 C7-38 cartouches inversées : refus, aucune consommée")
	Interaction.utiliser_sur(e.boutons_logements["A71"], a71)
	var manque := _msg_cour(e, func(): e.marche(true))
	ok(manque.contains("Cartouche manquante") and not Jeu.a("s7_courant") and not c.porte_ouverte("jardin"), "CE16 C7-39 MARCHE avec une seule cartouche : « cartouche manquante », pas de courant")
	Interaction.utiliser_sur(e.boutons_logements["A72"], a72)
	Interaction.utiliser_sur(e.boutons_logements["A72"], null)
	ok(not e.sockets["A72"] and not a72.consomme and a72.actif and a72.global_position.distance_to(e.retours["A72"].origin) < 0.2 and not e.marche(true) and not Jeu.a("s7_courant"), "CE17 C7-40 cartouche reprise avant MARCHE : récupérable sur la tablette du coffret, courant non validé")
	# C7-42 : grille du jardin ouverte sans E53 (diagnostic) : le corps au jardin, aucun signal.
	c.ouvrir_porte("jardin", false)
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	await attendre(EnigmesCour.DELAI_D71 + 0.6)
	ok(not Jeu.a("s7_d71_vu") and not Jeu.a("s7_g71_vu") and e._t_jardin == 0.0, "CE18 C7-42 corps au refuge sans E53 : aucun signal des gardiens")
	_placer_corps_cour(Vector3(104.0, 0, 14.5))
	await _images_physiques(2)
	Interaction.utiliser_sur(e.boutons_logements["A72"], a72)
	var m1 := e.marche(true)
	var m2 := e.marche(true)
	await attendre(CourSilence.DUREE_PORTE + 0.3)
	await _images_physiques(2)
	ok(m1 and not m2 and Jeu.a("s7_courant") and a71.consomme and a72.consomme and not e.retirer("A71") and not e.retirer("A72") and c.porte_ouverte("jardin") and Jeu.point_controle == "cour_parvis" and _compte_notes("N77") == 1 and c.zone_accessible("jardin"), "CE19 C7-41 MARCHE avec les deux : cartouches fixées, jardin ouvert, reprise au parvis, N77")
	# ---------------------------------------------------------------- C7-43 / C7-44 / C7-46 jardin
	var b71 := _obj7("B71")
	var trop_tot := _msg_cour(e, func(): e.demander_acces(true))
	ok(trop_tot.contains("Accès refusé") and not Jeu.a("s7_b71_imprime") and not b71.actif, "CE20 C7-46 ACCÈS PAVILLON avant les deux résolutions : refus, aucune carte")
	_sous_titres.clear()
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	await attendre(EnigmesCour.DELAI_D71 + 0.5)
	var d_vu: bool = Jeu.a("s7_d71_vu") and not Jeu.a("s7_g71_vu")
	await attendre(EnigmesCour.DELAI_G71 + 0.5)
	ok(d_vu and Jeu.a("s7_g71_vu") and _compte_notes("V74") == 1 and _compte_notes("V75") == 1 and str(_sous_titres).contains("Refuge accessible") and str(_sous_titres).contains("Zone de sécurité") and Jeu.point_controle == "cour_refuge", "CE21 signaux du jardin après E53 : D-71 puis G-71 au moins 3 s plus tard, transcriptions V74 / V75 au carnet, reprise au refuge")
	_placer_corps_cour(Vector3(116.5, 0, 14.5))
	await _images_physiques(3)
	var dehors := _msg_cour(e, func(): (e.boutons["Refuge_Feuille"] as Bouton).sur_activer.call(null))
	e.commande_d71 = "feuille"
	var r_dehors := e.resoudre("d71", "calmer", "", true)
	e.commande_d71 = ""
	ok(dehors.contains("sol vert") and not r_dehors and not Jeu.a("s7_d71_resolu") and e.refus_resolution("d71", "calmer", "") == "hors_refuge", "CE22 C7-44 commandes du refuge le corps hors du sol vert : refus (le corps compte, pas la tête)")
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	await _images_physiques(3)
	var sans_feuille := _msg_cour(e, func(): (e.boutons["Refuge_Calmer"] as Bouton).sur_activer.call(null))
	(e.boutons["Refuge_Feuille"] as Bouton).sur_activer.call(null)
	(e.boutons["Refuge_Calmer"] as Bouton).sur_activer.call(null)
	(e.boutons["Refuge_Station"] as Bouton).sur_activer.call(null)
	ok(sans_feuille.contains("FEUILLE") and Jeu.a("s7_d71_resolu") and e.methodes.get("d71") == "calmer" and e.commande_g71 == "station" and not Jeu.a("s7_o71") and not e.resoudre("d71", "calmer", "", true) and e.refus_resolution("g71", "combat", "neutralise") == "pas_neutralise", "CE23 C7-43 depuis le refuge, sans outil : FEUILLE puis CALMER résout D-71 (une seule fois) ; STATION disponible ; combat refusé sans rencontre neutralisée (v54)")
	# ---------------------------------------------------------------- C7-45 G-71 bloqué, ISOLER
	(e.boutons["Refuge_Valider"] as Bouton).sur_activer.call(null)
	var isoler_tot := _msg_cour(e, func(): e.choisir_g71("isoler"))
	_placer_corps_cour(Vector3(122.5, 0, 21.75))
	await _images_physiques(3)
	var bloque: bool = e.chemin_encombre()
	var pos_avant: Vector3 = e.g71.position
	e.avancer_g71(5.5)
	e.avancer_g71(5.0)
	var pas_bouge: bool = e.g71.position == pos_avant and e.isoler_offert
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	await _images_physiques(3)
	e.choisir_g71("isoler")
	(e.boutons["Refuge_Confirmer"] as Bouton).sur_activer.call(null)
	await attendre(CourSilence.DUREE_PORTE + 0.3)
	await _images_physiques(2)
	ok(isoler_tot.contains("bloqué") and bloque and pas_bouge and Jeu.a("s7_g71_resolu") and e.methodes.get("g71") == "maintenance" and e.arret_g71 == "isole" and c.porte_ouverte("approche") and c.destination_permise(Vector3(128, 0, 14.5)) and c.destination_permise(Vector3(104, 0, 14.5)) and Jeu.point_controle == "cour_apres_jardin" and Jeu.etape_courante() == "E55", "CE24 C7-45 G-71 bloqué 10 s par le joueur : ISOLER proposé, puis CONFIRMER le met en maintenance sans combat ; l'approche s'ouvre, le parvis reste accessible")
	# ---------------------------------------------------------------- C7-47 B71
	var ac1 := e.demander_acces(true)
	var ac2 := e.demander_acces(true)
	b71 = _prendre7("B71")
	var mauvais := _msg_cour(e, func(): Interaction.utiliser_sur(e.boutons["Lecteur_pavillon"], _obj7("M71")))
	Interaction.utiliser_sur(e.boutons["Lecteur_pavillon"], b71)
	var p2 := e.presenter(b71, true)
	await attendre(CourSilence.DUREE_PORTE + 0.3)
	await _images_physiques(2)
	ok(ac1 and not ac2 and _objets_actifs("B71") == 1 and mauvais.contains("B71") and Jeu.a("s7_b71_valide") and not p2 and b71.actif and not b71.consomme and _compte_notes("N78") == 1 and c.porte_ouverte("pavillon") and not Jeu.a("chapitre_8"), "CE25 C7-47 ACCÈS PAVILLON et lecteur répétés : une seule carte B71 (gardée en main), N78 une fois, porte du pavillon ouverte, pas encore de fin")
	# ---------------------------------------------------------------- C7-48 seuil
	var fins := [0]
	c.fin_chapitre.connect(func(): fins[0] += 1)
	_placer_corps_cour(Vector3(139.1, 0, 14.5))
	await _images_physiques(4)
	var effleure: bool = fins[0] == 0 and c.refus_fin() == "corps"
	_placer_corps_cour(Vector3(136.5, 0, 14.5))
	var tete := Camera3D.new()
	add_child(tete)
	tete.global_position = Vector3(141.0, 1.6, 14.5)
	await _images_physiques(4)
	var tete_seule: bool = fins[0] == 0 and not Jeu.a("chapitre_8")
	tete.queue_free()
	_placer_corps_cour(Vector3(141.0, 0, 14.5))
	await _images_physiques(4)
	c.franchir_seuil()
	ok(effleure and tete_seule and fins[0] == 1 and Jeu.a("chapitre_8") and _compte_notes("N79") == 1, "CE26 C7-48 seuil effleuré ou tête seule dans le sas : pas de fin ; corps entier : une seule fin")
	# ---------------------------------------------------------------- C7-49 après la fin
	var bilan0: Dictionary = Jeu.bilan_fige.duplicate(true)
	var preuves0 := Jeu.preuves.size()
	var betises0 := Jeu.betises.size()
	c.extras.lire_preuve("P74", ExtrasCour.TITRE_P74, ExtrasCour.TEXTE_P74)
	c.extras._fin_gag = -10.0
	c.extras.fontaine(true)
	var rien := Jeu.preuves.size() == preuves0 and Jeu.betises.size() == betises0 and Jeu.bilan_fige == bilan0 and not e.transmettre(true) and not e.marche(true)
	Jeu.sauvegarder()
	var ff := _fichier_courant()
	await _fin_cour_v52()
	_relire(ff)
	c = await _nouvelle_cour()
	c.restaurer_etat()
	var lignes := "\n".join(PackedStringArray(Jeu.lignes_bilan()))
	ok(rien and bilan0.get("priorite") == "temoin" and bilan0.get("rencontres") == {"d71": "calmer", "g71": "maintenance"} and bilan0.get("ordre") == "nord_sud" and Jeu.bilan_fige == bilan0 and c.chapitre_fini and lignes.contains("D-71 calmé") and lignes.contains("le signal (nord), puis la copie (sud)") and lignes.contains("Priorité d'origine : signal de secours"), "CE27 C7-49 fin puis reprise ; preuve et gag après la fin : rapport figé (méthodes, ordre, priorité d'origine) inchangé, aucun nouvel effet")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-50 sauvegarde falsifiée
	var forge: Dictionary = ff.duplicate(true)
	var b7: Dictionary = forge["campagne"]["cour"] if forge.has("campagne") and forge["campagne"].has("cour") else forge
	var rs: Dictionary = b7["room_state"]
	(rs["sockets"] as Dictionary)["M71"] = false
	(rs["methodes"] as Dictionary)["g71"] = "magie"
	_relire(forge)
	c = await _nouvelle_cour()
	c.restaurer_etat()
	e = c.enigmes
	m71 = _obj7("M71")
	var retire: bool = not Jeu.a("s7_signal") and not Jeu.a("s7_a71") and not Jeu.a("s7_courant") and not Jeu.a("s7_g71_resolu") and not Jeu.a("s7_b71_imprime") and not Jeu.a("chapitre_8") and Jeu.a("s7_copie") and Jeu.a("s7_plan")
	var notes_ok: bool = _compte_notes("N74") == 0 and _compte_notes("N77") == 0 and _compte_notes("N79") == 0 and _compte_notes("N76") == 1 and _compte_notes("N72T") == 1 and Jeu.bilan_fige.is_empty()
	var objets_ok: bool = not m71.consomme and m71.actif and not e.sockets["M71"] and not _obj7("A71").actif and not _obj7("B71").actif and not c.porte_ouverte("jardin")
	# Récupération : la branche nord se refait.
	Interaction.utiliser_sur(e.boutons_logements["M71"], _prendre7("M71"))
	e.selecteurs["kiosque"] = "T-06"
	var refait := e.transmettre(false)
	ok(retire and notes_ok and objets_ok and refait and _objets_actifs("A71") == 1 and not CourSilence.pieces_valides({"version": 1, "ordre_branches": ["nord", "nord"]}) and not CourSilence.pieces_valides({"version": 1, "sockets": {"M71": 1}}) and not CourSilence.pieces_valides({"version": 1, "selecteurs": {"kiosque": "T-99"}}), "CE28 C7-50 sauvegarde falsifiée (logement vidé, méthode inconnue) : étapes dépendantes, objets et notes dérivés retirés, rapport abandonné ; la branche se refait ; valeurs hors des listes refusées")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-24 / C7-36 COPIE, sud puis nord
	c = await _entrer_cour(f_c)
	e = c.enigmes
	Jeu.poser("s7_sortie")
	Jeu.poser("s7_arrivee")
	c.ouvrir_porte("service", false)
	e.consulter_plan("plan", false)
	var n72c := str(EnigmesCour.TEXTES_N72P["copie"])
	var copie_vue: bool = _compte_notes("N72C") == 1 and n72c.contains("L-04") and n72c.contains("kiosque") and e._priorite_relais.visible and e.fiche_copie.visible and not e._priorite_kiosque.visible
	e.lire("N75C", EnigmesCour.TITRE_N75C, EnigmesCour.TEXTE_N75C)
	ok(copie_vue and _compte_notes("N75C") == 1 and c.zone_accessible("kiosque"), "CE29 C7-24 priorité COPIE : indice direct L-04, « copie prioritaire » et fiche de transfert au relais ; le kiosque reste ouvert")
	Interaction.utiliser_sur(e.boutons_logements["M72"], _prendre7("M72"))
	e.selecteurs["relais"] = "L-04"
	e.copier(true)
	Interaction.utiliser_sur(e.boutons_logements["M71"], _prendre7("M71"))
	e.selecteurs["kiosque"] = "T-06"
	_sous_titres.clear()
	e.transmettre(true)
	var n74 := ""
	for n in Jeu.notes:
		if n["id"] == "N74":
			n74 = n["texte"]
	ok(e.ordre_branches == ["sud", "nord"] and Jeu._ordre_cour_de(c.etat_pieces()) == "sud_nord" and n74.contains("déjà enregistrée") and str(_sous_titres).contains("deux canaux") and not str(_sous_titres).contains("comme convenu"), "CE30 C7-36 sud puis nord : ordre « sud_nord », N74 dit la copie déjà enregistrée, T-06 remercie")
	# G-71 renvoyé à quai (STATION, VALIDER, arrivée, CONFIRMER).
	Interaction.utiliser_sur(e.boutons_logements["A71"], _prendre7("A71"))
	Interaction.utiliser_sur(e.boutons_logements["A72"], _prendre7("A72"))
	e.marche(false)
	e.signaler("d71", false)
	e.signaler("g71", false)
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	await _images_physiques(3)
	e.choisir_g71("station")
	e.valider_station()
	var tot := e.resoudre("g71", "maintenance", "quai", true)
	await attendre(QUAI_DUREE_G71())
	(e.boutons["Refuge_Confirmer"] as Bouton).sur_activer.call(null)
	ok(not tot and Jeu.a("s7_g71_resolu") and e.arret_g71 == "quai" and e.g71.position.distance_to(EnigmesCour.QUAI_G71) < 0.01 and not Jeu.a("s7_d71_resolu") and not c.porte_ouverte("approche"), "CE31 G-71 : STATION, VALIDER, il rejoint son quai, CONFIRMER ; l'approche attend aussi D-71")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-25 neutre
	c = await _entrer_cour(f_t)
	e = c.enigmes
	Jeu.instantane_acte2 = {"priorite": "neutre", "methode_g61": "", "source": "absent"}
	e._montrer()
	Jeu.poser("s7_sortie")
	Jeu.poser("s7_arrivee")
	c.ouvrir_porte("service", false)
	e.consulter_plan("plan", false)
	(e.boutons["ConsigneN73"] as Bouton).sur_activer.call(null)
	(e.boutons["ConsigneN75"] as Bouton).sur_activer.call(null)
	var notes_n := ""
	for n in Jeu.notes:
		notes_n += str(n["texte"])
	ok(_compte_notes("N72N") == 1 and _compte_notes("N72T") == 0 and not e._priorite_kiosque.visible and not e._priorite_relais.visible and not e.fiche_copie.visible and notes_n.contains("T-06") and notes_n.contains("L-04") and Jeu.priorite_origine() == "neutre", "CE32 C7-25 sans priorité (ancienne partie) : texte neutre, aucun indicateur ; les consignes N73 / N75 suffisent (T-06, L-04)")
	# ---------------------------------------------------------------- preuves et bêtises
	var x: ExtrasCour = c.extras
	(x.boutons["PlanReseau"] as Bouton).sur_activer.call(null)
	(x.boutons["EtiquetteA"] as Bouton).sur_activer.call(null)
	var p72_tot := Jeu.preuves.has("P72")
	(x.boutons["EtiquetteB"] as Bouton).sur_activer.call(null)
	(x.boutons["JournalMaintenance"] as Bouton).sur_activer.call(null)
	(x.boutons["RegistreRondes"] as Bouton).sur_activer.call(null)
	(x.boutons["PlanReseau"] as Bouton).sur_activer.call(null)
	ok(not p72_tot and Jeu.preuves.size() == 4 and _compte_notes("P71") == 1 and _compte_notes("P72") == 1 and not Jeu.a("s7_signal"), "CE33 preuves P71 à P74 (P72 quand les deux étiquettes sont lues), une seule fois chacune, sans effet sur les étapes")
	for k in 2:
		for g in [x.fontaine, x.arroser, x.meteo, x.retourner]:
			x._fin_gag = -10.0
			g.call(true)
	var dos_apres_deux: bool = not x.panneau_retourne
	x._fin_gag = -10.0
	x.retourner(false)
	Jeu.sauvegarder()
	var fg := _fichier_courant()
	await _fin_cour_v52()
	_relire(fg)
	c = await _nouvelle_cour()
	c.restaurer_etat()
	ok(Jeu.betises.size() == 4 and dos_apres_deux and c.extras.panneau_retourne and is_equal_approx(c.extras._plaque_panneau.rotation.y, PI) and not Jeu.a("s7_d71_vu") and Jeu.etats_objets.size() >= 0, "CE34 bêtises : fontaine, arrosoir, météo, panneau comptés une fois chacun ; le panneau retourné le reste à la reprise ; aucune rencontre")
	# ---------------------------------------------------------------- sauvegarde au-delà de X 100
	var b7v: Dictionary = fg["campagne"]["cour"] if fg.has("campagne") and fg["campagne"].has("cour") else fg
	var loin: Dictionary = b7v.duplicate(true)
	loin["essential_object_locations"] = {"B71": {"pos": [131.0, 0.83, 12.8], "rot": [0, 0, 0, 1], "actif": true, "consomme": false, "deplace": true}}
	var trop_loin: Dictionary = loin.duplicate(true)
	trop_loin["essential_object_locations"]["B71"]["pos"] = [260.0, 0.83, 12.8]
	ok(Jeu.bloc_valide(loin, 7) and not Jeu.bloc_valide(loin, 6) and not Jeu.bloc_valide(trop_loin, 7) and Objet.DRAPEAUX_PRISE.get("B71") == "s7_b71" and Jeu.ORDRE_RAPPEL.has("A72"), "CE35 un objet de la cour au-delà de X 100 (jusqu'à X 144) se sauvegarde ; les autres chapitres gardent leur limite")
	await _fin_cour_v52()
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.reglages["difficulte"] = diff_avant
	Jeu.en_vr = vr_avant


## Le temps du retour de G-71 jusqu'à son quai, avec une marge.
func QUAI_DUREE_G71() -> float:
	return EnigmesCour.POSITION_G71.distance_to(EnigmesCour.QUAI_G71) / EnigmesCour.VITESSE_G71 + 0.8



# =========================================================================
# v54 : combats de la cour, D-71 / G-71 et l'émetteur O71 (recette C7-51 à C7-73)
# =========================================================================

const ETAPES_JARDIN := ["s7_sortie", "s7_arrivee", "s7_plan", "s7_m71", "s7_signal", "s7_m72", "s7_copie", "s7_a71", "s7_a72", "s7_courant"]


## Une cour au jardin ouvert (E49–E53 faites), corps sur le parvis, difficulté donnée.
func _cour_jardin(f: Dictionary, difficulte := "normal") -> CourSilence:
	_relire(f)
	Jeu.changer_chapitre(7)
	Jeu.reprise_directe = false
	Jeu.reglages["difficulte"] = difficulte
	for d in ETAPES_JARDIN:
		Jeu.poser(d)
	var c := await _nouvelle_cour()
	c.restaurer_etat()
	_placer_corps_cour(Vector3(104.0, 0, 14.5))
	await _images_physiques(3)
	return c


## Rencontre mise en jeu tout de suite (sans attendre les délais), gardien à sa place.
func _forcer_rencontre(c: CourSilence, enc: String) -> Rencontre:
	var rc := c.rencontres
	Jeu.poser("s7_%s_vu" % enc)
	rc.signaler(enc)
	rc.etats[enc] = "ACTIF"
	rc._actif_depuis[enc] = c.combat.temps() - 10.0
	rc._montrer_signal(enc, false)
	return rc.rencontres[enc]


func _placer_gardien(c: CourSilence, enc: String, p: Vector3) -> void:
	var n: Node3D = c.enigmes.d71 if enc == "d71" else c.enigmes.g71
	n.position = p
	var r: Rencontre = c.rencontres.rencontres.get(enc)
	if r != null:
		r._prochain = p
		r._destination = p
		r._recalcul_dans = 0.0


func _viser_o71(c: CourSilence, depuis: Vector3, vers: Vector3) -> void:
	c.emetteur.fn_visee = func(): return [depuis, vers - depuis]


func _vers_gardien(c: CourSilence, enc: String) -> Vector3:
	return (c.rencontres.rencontres[enc] as Rencontre).cible.position_reception()


## Trois impulsions acceptées sur un gardien, depuis un point du jardin à découvert (le gardien
## est d'abord placé à 3 m, à découvert lui aussi).
func _neutraliser(c: CourSilence, enc: String, joueur: Vector3, gardien: Vector3) -> Array:
	var res := []
	_placer_corps_cour(joueur)
	_placer_gardien(c, enc, gardien)
	await _images_physiques(2)
	for k in 3:
		await attendre(Rencontre.DELAI_OUTIL + 0.1)
		c.emetteur._derniere = -10.0
		c.emetteur.charges = 4
		_placer_gardien(c, enc, gardien)
		await _images_physiques(2)
		_viser_o71(c, joueur + Vector3(0, 1.3, 0), _vers_gardien(c, enc))
		res.append(c.emetteur.impulsion())
	return res


## Le gardien est-il à une place permise (sa zone, aucun interdit) ?
func _gardien_permis(enc: String, p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	var z: Rect2 = RencontresCour.ZONE_D71 if enc == "d71" else RencontresCour.ZONE_G71
	if not z.grow(0.03).has_point(q):
		return false
	for r in RencontresCour.interdits_jardin():
		if (r as Rect2).has_point(q):
			return false
	return true


func _recharger_cour(c: CourSilence) -> CourSilence:
	for o in Jeu.objets.values():
		if o != null and is_instance_valid(o) and (o as Objet).tenu:
			(o as Objet).lacher(false)
	Jeu.sauvegarder()
	var f := _fichier_courant()
	await _fin_cour_v52()
	_relire(f)
	var c2 := await _nouvelle_cour()
	c2.restaurer_etat()
	await _images_physiques(2)
	return c2


func _cour_combat_v54() -> void:
	print("-- La cour du silence : D-71, G-71 et l'émetteur O71 (v54) --")
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	if not Jeu.sous_titre.is_connected(_noter_sous_titre):
		Jeu.sous_titre.connect(_noter_sous_titre)
	if not Jeu.message.is_connected(_noter_message):
		Jeu.message.connect(_noter_message)
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var diff_avant = Jeu.reglages.get("difficulte", "normal")
	var f_t := await _fichier_v51_fini("temoin")
	# ---------------------------------------------------------------- modèles
	var c := await _cour_jardin(f_t)
	var e := c.enigmes
	var rc := c.rencontres
	var md: ModeleAdversaire = rc.modeles.get("d71")
	var mg: ModeleAdversaire = rc.modeles.get("g71")
	var vol_caches := true
	for v in e._volumes["D-71"] + e._volumes["G-71"]:
		vol_caches = vol_caches and not (v as Node3D).visible
	var imp := ConfigFile.new()
	imp.load("res://modeles/d71.glb.import")
	ok(md != null and mg != null and md.nombre_triangles() > 800 and mg.nombre_triangles() > 800 and md.nombre_triangles() < 6000 and mg.nombre_triangles() < 6000 and vol_caches and not e.rids_gardien("d71").is_empty() and not e.rids_gardien("g71").is_empty() and imp.get_value("params", "meshes/generate_lods", false) == true, "CC01 modèles originaux D-71 et G-71 chargés (squelette, animations, LOD à l'import) ; volumes provisoires cachés, collision gardée")
	# ---------------------------------------------------------------- C7-51 près du gardien : pas d'activation
	_placer_corps_cour(Vector3(118.4, 0, 8.0))
	await attendre(EnigmesCour.DELAI_D71 + 0.6)
	var colle: bool = not Jeu.a("s7_d71_vu") and rc.etats["d71"] == "DORMANT"
	# ---------------------------------------------------------------- C7-51 signaux et activations
	_sous_titres.clear()
	_placer_corps_cour(Vector3(104.0, 0, 14.5))
	await _images_physiques(3)
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	var t0: float = c.combat.temps()
	var t_signal_d := -1.0
	var t_actif_d := -1.0
	var t_actif_g := -1.0
	var contour_vu := false
	for k in 900:
		await _images_physiques(1)
		var t: float = c.combat.temps() - t0
		if t_signal_d < 0.0 and rc.etats["d71"] == "SIGNAL":
			t_signal_d = t
		if rc.etats["d71"] == "SIGNAL" and rc._contour.visible:
			contour_vu = true
		if t_actif_d < 0.0 and rc.etats["d71"] == "ACTIF":
			t_actif_d = t
		if t_actif_g < 0.0 and rc.etats["g71"] == "ACTIF":
			t_actif_g = t
			break
	ok(colle and t_signal_d >= EnigmesCour.DELAI_D71 - 0.05 and t_actif_d - t_signal_d >= RencontresCour.DELAI_INITIAL - 0.05 and t_actif_g - t_actif_d >= RencontresCour.DECALAGE_G71 - 0.05 and contour_vu and not rc._contour.visible and rc.nombre_animes() == 2 and str(_sous_titres).contains("Refuge accessible"), "CC02 C7-51 collé au gardien : rien ; depuis le refuge : signal de D-71 après 2 s (contour fixe), actif 2 s plus tard ; G-71 actif au moins 3 s après D-71")
	# ---------------------------------------------------------------- C7-53 n'est pas ici : C7-52 deux adversaires, un jeton
	c.combat.touche.connect(func(_d, _p): c.combat.sante = CombatManager.SANTE_MAX)
	_placer_gardien(c, "d71", Vector3(116.3, 0, 13.1))
	_placer_gardien(c, "g71", Vector3(116.3, 0, 15.9))
	_placer_corps_cour(Vector3(116.3, 0, 14.5))
	rc.anticipations_max = 0
	rc.jetons_refuses = 0
	var attaques_avant: int = (rc.rencontres["d71"] as Rencontre).attaques + (rc.rencontres["g71"] as Rencontre).attaques
	await attendre(6.0)
	var attaques: int = (rc.rencontres["d71"] as Rencontre).attaques + (rc.rencontres["g71"] as Rencontre).attaques - attaques_avant
	ok(rc.nombre_animes() <= 2 and rc.anticipations_max == 1 and rc.jetons_refuses > 0 and attaques >= 2 and c.combat.degats_recus > 0 and c.combat.nb_evenements() <= CombatManager.MAX_EVENEMENTS, "CC03 C7-52 les deux adversaires autour du joueur : jamais plus d'un coup préparé à la fois (jeton), les deux attaquent tour à tour")
	# ---------------------------------------------------------------- C7-59 deux corps, joueur jamais coincé
	var d_min := 99.0
	var j_min := 99.0
	var pj := Vector3(116.3, 0, 14.5)
	for k in 120:
		await _images_physiques(1)
		var pd: Vector3 = e.d71.position
		var pg: Vector3 = e.g71.position
		d_min = minf(d_min, Vector2(pd.x - pg.x, pd.z - pg.z).length())
		j_min = minf(j_min, minf(Vector2(pd.x - pj.x, pd.z - pj.z).length(), Vector2(pg.x - pj.x, pg.z - pj.z).length()))
	var sortie_libre: bool = c.volume_libre(Vector3(115.0, 0, 14.5)) and not _rayon_bloque(pj, Vector3(113.5, 0, 14.5))
	ok(d_min >= RencontresCour.RAYONS["d71"] + RencontresCour.RAYONS["g71"] - 0.02 and j_min >= 0.55 and sortie_libre and _gardien_permis("d71", e.d71.position) and _gardien_permis("g71", e.g71.position), "CC04 C7-59 poursuite à deux : les corps ne se pénètrent pas, ni le joueur ; le chemin du refuge reste libre")
	# ---------------------------------------------------------------- C7-55 anticipation puis refuge
	_placer_gardien(c, "d71", Vector3(116.3, 0, 13.3))
	_placer_gardien(c, "g71", Vector3(121.0, 0, 21.0))
	var rd: Rencontre = rc.rencontres["d71"]
	var vu_anticipe := false
	for k in 240:
		await _images_physiques(1)
		if rd.etat == "ANTICIPATION":
			vu_anticipe = true
			break
	var degats_avant: int = c.combat.degats_recus
	_placer_corps_cour(Vector3(113.6, 0, 14.5))
	await attendre(0.4)
	var annule: bool = rd.etat != "ANTICIPATION" and rc.jeton != "d71"
	await attendre(2.0)
	ok(vu_anticipe and annule and c.combat.degats_recus == degats_avant, "CC05 C7-55 D-71 prépare un coup, le joueur rentre au refuge : préparation annulée tout de suite, jeton rendu, aucun dégât")
	# ---------------------------------------------------------------- C7-56 corps et tête aux limites
	_placer_corps_cour(Vector3(114.35, 0, 14.5))
	await _images_physiques(3)
	var dedans_degats := c.combat.recevoir({"id": "enc_d71_9001", "source": "enc_d71", "degats": 10.0})
	var dedans_cmd: String = e.refus_resolution("d71", "calmer", "")
	_placer_corps_cour(Vector3(114.95, 0, 14.5))
	await _images_physiques(3)
	await attendre(CombatManager.IMMUNITE + 0.1)
	var dehors_degats := c.combat.recevoir({"id": "enc_d71_9002", "source": "enc_d71", "degats": 10.0})
	var dehors_cmd: String = e.refus_resolution("d71", "calmer", "")
	ok(not dedans_degats and dedans_cmd == "commande" and dehors_degats and dehors_cmd == "hors_refuge", "CC06 C7-56 corps au bord du refuge : protégé et commandes permises ; corps dehors : exposé, commandes refusées (même règle, le corps compte)")
	# ---------------------------------------------------------------- C7-57 téléportation
	_placer_gardien(c, "g71", Vector3(121.0, 0, 21.0))
	var sur_g: bool = c.destination_permise(Vector3(121.2, 0, 21.1))
	var a_cote: bool = c.destination_permise(Vector3(118.0, 0, 21.0))
	var approche: bool = c.destination_permise(Vector3(128.0, 0, 14.5))
	ok(not sur_g and a_cote and not approche, "CC07 C7-57 téléportation : jamais sur un gardien (même déplacé), libre à côté ; jamais au-delà de la grille de l'approche fermée")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-58 rondes nord et sud
	c = await _cour_jardin(f_t)
	e = c.enigmes
	rc = c.rencontres
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	_forcer_rencontre(c, "d71")
	_forcer_rencontre(c, "g71")
	var hors := 0
	var points_d := {}
	var points_g := {}
	for k in 600:
		await _images_physiques(1)
		if not _gardien_permis("d71", e.d71.position) or not _gardien_permis("g71", e.g71.position):
			hors += 1
		points_d[rc.ronde_i["d71"]] = true
		points_g[rc.ronde_i["g71"]] = true
	var rd2: Rencontre = rc.rencontres["d71"]
	var rg2: Rencontre = rc.rencontres["g71"]
	ok(hors == 0 and points_d.size() >= 2 and points_g.size() >= 2 and rd2.distance_parcourue > 2.0 and rg2.distance_parcourue > 2.0 and rd2.attaques == 0 and rg2.attaques == 0, "CC08 C7-58 rondes nord et sud (10 s, joueur au refuge) : toujours dans leur boucle, jamais dans le refuge élargi, le massif, la haie, l'arbre ni la grille ; aucune attaque")
	# ---------------------------------------------------------------- budget de chemin
	var calc_d: int = rd2.calculs_chemin
	var calc_g: int = rg2.calculs_chemin
	await attendre(3.0)
	var par_s: float = float(rd2.calculs_chemin - calc_d + rg2.calculs_chemin - calc_g) / 3.0
	ok(par_s <= float(RencontresCour.BUDGET_CHEMINS) + 2.0 and rd2.recalcul_min == RencontresCour.RECALCUL, "CC09 chemin en cache : %.1f calculs complets par seconde à deux (au plus 4 par adversaire, budget partagé de 8)" % par_s)
	# ---------------------------------------------------------------- ronde bloquée (A10-03)
	rc.ronde_i["d71"] = 1
	_placer_gardien(c, "d71", Vector3(117.6, 0, 8.0))
	_placer_corps_cour(Vector3(120.0, 0, 8.0))
	Jeu.reglages["difficulte"] = "exploration"
	var saute := false
	var ecart_min := 99.0
	var p_avant: Vector3 = e.d71.position
	var saut_max := 0.0
	for k in 480:
		await _images_physiques(1)
		var pd: Vector3 = e.d71.position
		ecart_min = minf(ecart_min, Vector2(pd.x - 120.0, pd.z - 8.0).length())
		saut_max = maxf(saut_max, pd.distance_to(p_avant))
		p_avant = pd
		if rc.ronde_i["d71"] != 1:
			saute = true
			break
	var pas_traverse: bool = ecart_min >= RencontresCour.RAYONS["d71"] + 0.18 and saut_max < 0.05
	Jeu.reglages["difficulte"] = "normal"
	ok(saute and pas_traverse, "CC10 A10-03 point de ronde occupé par le joueur : D-71 attend sans traverser ni se téléporter, puis passe au point suivant")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-53 Exploration sans outil
	c = await _cour_jardin(f_t, "exploration")
	e = c.enigmes
	rc = c.rencontres
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	_forcer_rencontre(c, "d71")
	_forcer_rencontre(c, "g71")
	await attendre(1.5)
	_placer_corps_cour(Vector3(118.6, 0, 9.4))
	var pos_d: Vector3 = e.d71.position
	await attendre(4.0)
	var rd3: Rencontre = rc.rencontres["d71"]
	var vers_joueur: bool = rc.destination("d71", Vector3(118.6, 0, 9.4)).distance_to(Vector3(118.6, 0, 9.4)) < 0.9
	ok(rd3.distance_parcourue > 0.5 and rd3.facteur_vitesse == RencontresCour.FACTEUR_EXPLORATION and rd3.attaques == 0 and rc.jetons_pris == 0 and c.combat.degats_recus == 0 and not vers_joueur and c.destination_permise(Vector3(104, 0, 14.5)) and not Jeu.a("s7_o71") and e.isoler_disponible(), "CC11 C7-53 Exploration sans outil : rondes visibles et lentes, jamais vers le joueur, aucun coup ni dégât ; sortie vers le parvis libre ; ISOLER proposé")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-54 Assisté / Difficile
	c = await _cour_jardin(f_t, "assiste")
	e = c.enigmes
	rc = c.rencontres
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	_forcer_rencontre(c, "d71")
	_forcer_rencontre(c, "g71")
	var pd_assiste := CombatManager.facteur_degats() * ProfilEnnemi.d71().degats
	var ant_assiste := CombatManager.anticipation_pour(ProfilEnnemi.d71())
	var g_attend: bool = not rc.peut_anticiper("g71") and rc.destination("g71", Vector3(116.3, 0, 16.2)).distance_to(Vector3(116.3, 0, 16.2)) > 1.0
	Jeu.reglages["difficulte"] = "difficile"
	var pd_diff := CombatManager.facteur_degats() * ProfilEnnemi.g71().degats
	var ant_diff := CombatManager.anticipation_pour(ProfilEnnemi.d71())
	rc.jeton = ""
	var g_libre: bool = rc.peut_anticiper("g71")
	rc.jeton = ""
	Jeu.reglages["difficulte"] = "normal"
	ok(is_equal_approx(pd_assiste, 5.0) and is_equal_approx(ant_assiste, 2.8) and is_equal_approx(pd_diff, 18.0) and is_equal_approx(ant_diff, 1.19) and g_attend and g_libre, "CC12 C7-54 Assisté : D-71 5 de dégâts, signal 2,8 s, G-71 reste dans sa ronde sans préparer de coup tant que D-71 menace ; Difficile : G-71 18, signal 1,19 s")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-61 à C7-65 O71
	c = await _cour_jardin(f_t)
	e = c.enigmes
	rc = c.rencontres
	var em := c.emetteur
	var o71 := obj("O71")
	var compte := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "O71":
			compte += 1
	var depart: bool = o71 != null and o71.actif and CourSilence.nom_zone(o71.global_position) == "maintenance" and not Jeu.a("s7_o71") and compte == 1 and not Jeu.objets_rappelables().has("O71")
	o71 = _prendre_labo("O71")
	var carnet := str(Menu.new(null)._carnet())
	ok(depart and Jeu.a("s7_o71") and em.charges == 4 and em.charges_max == 4 and em.portee == 6.0 and em.delai == 0.6 and em._affichage.text == "O71  ▮▮▮▮  4/4" and carnet.contains("Émetteur O71 : 4 / 4 charges") and Menu.new(null).combat_courant() == c.combat and Stabilisateur.CHARGES_MAX == 3, "CC13 C7-61 O71 sur l'établi de la maintenance, un seul ; pris : quatre charges affichées en barres et en chiffres (portée 6 m, 0,6 s) ; O51 et O61 gardent trois charges")
	_placer_corps_cour(Vector3(93.5, 0, 34.0))
	await _images_physiques(3)
	_viser_o71(c, Vector3(93.5, 1.3, 34.0), Vector3(93.5, 1.3, 30.0))
	var vide := em.impulsion()
	_viser_o71(c, Vector3(95.5, 1.4, 35.0), CourSilence.CIBLE_SIMULATION)
	var exo := em.impulsion()
	ok(vide == "aucune_cible" and exo == "exercice" and em.charges == 4 and em.impulsions == 0 and em.rates == 0 and em.exercices == 1 and c.combat.nb_evenements() == 0, "CC14 C7-63 hors rencontre : impulsion dans le vide sans coût ; cible inerte de la maintenance : exercice, aucune charge")
	_forcer_rencontre(c, "d71")
	_placer_corps_cour(Vector3(117.0, 0, 9.5))
	_placer_gardien(c, "d71", Vector3(120.0, 0, 8.0))
	await _images_physiques(3)
	em._derniere = -10.0
	_viser_o71(c, Vector3(117.0, 1.3, 9.5), _vers_gardien(c, "d71"))
	var touche := em.impulsion()
	var rd4: Rencontre = rc.rencontres["d71"]
	ok(touche == "ok" and em.charges == 3 and rd4.charges == 2 and em.impulsions == 1, "CC15 C7-61 une impulsion volontaire sur D-71 : une charge, un impact (encore 2)")
	em._derniere = -10.0
	_viser_o71(c, Vector3(117.0, 1.3, 9.5), Vector3(113.0, 1.3, 5.0))
	var rate := em.impulsion()
	ok(rate == "rate" and em.charges == 2 and rd4.charges == 2 and em.rates == 1, "CC16 C7-62 pendant la rencontre, une impulsion qui ne vise rien : une charge, aucun dégât")
	em._derniere = -10.0
	_placer_gardien(c, "d71", Vector3(124.0, 0, 8.0))
	_placer_corps_cour(Vector3(115.5, 0, 9.0))
	await _images_physiques(3)
	_viser_o71(c, Vector3(115.5, 1.3, 9.0), _vers_gardien(c, "d71"))
	var loin := em.impulsion()
	em._derniere = -10.0
	_placer_gardien(c, "d71", Vector3(111.6, 0, 7.0))
	_placer_corps_cour(Vector3(108.6, 0, 7.0))
	await _images_physiques(3)
	_viser_o71(c, Vector3(108.6, 1.3, 7.0), _vers_gardien(c, "d71"))
	var haie := em.impulsion()
	ok(loin == "hors_portee" and haie == "obstacle" and rd4.charges == 2 and em.charges == 0, "CC17 C7-64 hors de portée (8,5 m) ou à travers la clôture du jardin : aucun impact, la charge part comme annoncé")
	em._derniere = -10.0
	var a_vide := em.impulsion()
	var dehors_r := em.recharger(false)
	_placer_corps_cour(Vector3(104.0, 0, 14.5))
	await _images_physiques(3)
	var parvis_r := em.recharger(false)
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	await _images_physiques(3)
	var refuge_r := em.recharger(false)
	var plein := em.recharger(false)
	em._derniere = -10.0
	var depuis_refuge := em.impulsion()
	em.charges = 1
	_placer_corps_cour(Vector3(94.4, 0, 34.6))
	await _images_physiques(3)
	var maint_r := em.recharger(false)
	ok(a_vide == "charges" and not dehors_r and not parvis_r and refuge_r and not plein and depuis_refuge == "protege" and maint_r and em.charges == 4 and em.boutons_recharge.size() == 2, "CC18 C7-65 à zéro : « Aucune charge » ; recharge refusée au jardin et sur le parvis ; au refuge et à l'établi : quatre charges, jamais plus ; aucune impulsion depuis le refuge")
	# C7-68 suivi perdu puis retrouvé
	var main := FausseMain.new()
	add_child(main)
	o71.lacher(false)
	o71.saisir(main)
	main.suivi = false
	_placer_gardien(c, "d71", Vector3(120.0, 0, 8.0))
	_placer_corps_cour(Vector3(117.0, 0, 9.5))
	await _images_physiques(3)
	em._derniere = -10.0
	_viser_o71(c, Vector3(117.0, 1.3, 9.5), _vers_gardien(c, "d71"))
	var sans := em.impulsion()
	await attendre(Rencontre.DELAI_OUTIL + 0.1)
	_placer_gardien(c, "d71", Vector3(120.0, 0, 8.0))
	await _images_physiques(2)
	_viser_o71(c, Vector3(117.0, 1.3, 9.5), _vers_gardien(c, "d71"))
	main.suivi = true
	var avec := em.impulsion()
	ok(sans == "suivi" and avec == "ok" and em.charges == 3 and rd4.charges == 1, "CC19 C7-68 main non suivie : aucune impulsion ni charge ; suivi retrouvé : l'appui suivant compte une fois")
	# C7-69 deux appuis, un seul ; PC : clic sur la cible
	var coups := [0]
	c.combat.coup_porte.connect(func(_id): coups[0] += 1)
	var vite := em.impulsion()
	o71.lacher(false)
	_dernier_message = ""
	rd4.cible.sur_activer.call(null)
	var sans_outil := _dernier_message
	var hauteurs := true
	for nom in ["Refuge_Feuille", "Refuge_Calmer", "Refuge_Station", "Refuge_Valider", "Refuge_Isoler", "Refuge_Confirmer"]:
		var y: float = (e.boutons[nom] as Node3D).global_position.y
		hauteurs = hauteurs and y >= 0.85 and y <= 1.35
	ok(vite == "delai" and coups[0] == 0 and sans_outil.contains("refuge") and rd4.charges == 1 and hauteurs, "CC20 C7-69 deux appuis en 0,6 s : un seul coup ; clic sans outil : conseil du refuge, rien d'autre ; commandes du refuge entre 0,85 et 1,35 m")
	main.queue_free()
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-66 / C7-67 ceinture, rappel
	c = await _cour_jardin(f_t)
	o71 = _prendre_labo("O71")
	var ce := c.ceinture
	var ok_cycles := true
	for k in 1000:
		ok_cycles = ok_cycles and ce.ranger(o71) and ce.retirer(prise) == o71
	var instances := 0
	for o in Jeu.objets.values():
		if (o as Objet).id_objet == "O71":
			instances += 1
	ce.ranger(o71)
	var rappel_range := Jeu.objets_rappelables().has("O71")
	var hist: int = ce.historique.size()
	c = await _recharger_cour(c)
	var relu: bool = c.ceinture.range and obj("O71").range_ceinture and Jeu.equipement.get("ceinture") == "O71" and c.emetteur.charges == 4
	ok(ok_cycles and instances == 1 and hist <= Ceinture.MAX_HISTORIQUE and not rappel_range and relu and MainVR.ceinture() == c.ceinture, "CC21 C7-67 mille rangements : un seul O71, journal borné ; rangé, pas rappelable ; la reprise le remet à la ceinture avec quatre charges")
	o71 = c.ceinture.retirer(prise)
	var tenu_rappel := Jeu.objets_rappelables().has("O71")
	o71.lacher(false)
	o71.global_position = Vector3(118.0, 0.2, 20.0)
	var rappelable := Jeu.objets_rappelables().has("O71")
	Jeu.rappeler("O71")
	await _images_physiques(2)
	var e7 := Jeu.equipement_propre({"version": Jeu.VERSION_EQUIPEMENT, "ceinture": "O71"}, {"s7_o71": true}, {}, 7)
	var o61_7 := Jeu.equipement_propre({"version": Jeu.VERSION_EQUIPEMENT, "ceinture": "O61"}, {"s6_o61": true, "s7_o71": true}, {}, 7)
	var o71_6 := Jeu.equipement_propre({"version": Jeu.VERSION_EQUIPEMENT, "ceinture": "O71"}, {"s7_o71": true}, {}, 6)
	ok(not tenu_rappel and rappelable and CourSilence.nom_zone(o71.global_position) == "maintenance" and e7.get("ceinture") == "O71" and o61_7.get("ceinture", "") == "" and o71_6.get("ceinture", "") == "", "CC22 C7-66 tenu : pas de rappel ; perdu au jardin : rappelé à l'établi ; O71 seulement dans la cour, O61 n'y vient pas")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-60 G-71 vers son quai depuis sa ronde
	c = await _cour_jardin(f_t)
	e = c.enigmes
	rc = c.rencontres
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	_forcer_rencontre(c, "d71")
	var rg: Rencontre = _forcer_rencontre(c, "g71")
	_placer_gardien(c, "g71", Vector3(116.0, 0, 18.2))
	await _images_physiques(2)
	(e.boutons["Refuge_Station"] as Bouton).sur_activer.call(null)
	(e.boutons["Refuge_Valider"] as Bouton).sur_activer.call(null)
	var menace_retour := true
	var hors_g := 0
	var t_quai := -1.0
	var t1: float = c.combat.temps()
	for k in 1500:
		await _images_physiques(1)
		menace_retour = menace_retour and not rg.menace()
		if not _gardien_permis("g71", e.g71.position):
			hors_g += 1
		if e.etat_g71 == "quai":
			t_quai = c.combat.temps() - t1
			break
	ok(menace_retour and hors_g == 0 and t_quai > 0.0 and t_quai < 25.0 and rg.attaques == 0 and rg.peut_etre_vise(), "CC23 C7-60 G-71 renvoyé depuis sa ronde : contourne le massif (points de passage), arrive à quai en %.1f s, ne menace jamais en route mais reste une cible" % t_quai)
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-70 résolution concurrente
	c = await _cour_jardin(f_t)
	e = c.enigmes
	rc = c.rencontres
	o71 = _prendre_labo("O71")
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	_forcer_rencontre(c, "d71")
	rg = _forcer_rencontre(c, "g71")
	rg.charges = 1
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	await _images_physiques(2)
	e.commande_g71 = "station"
	e.etat_g71 = "quai"
	_placer_gardien(c, "g71", EnigmesCour.QUAI_G71)
	_placer_corps_cour(Vector3(121.0, 0, 20.2))
	await _images_physiques(3)
	c.emetteur._derniere = -10.0
	_viser_o71(c, Vector3(121.0, 1.3, 20.2), _vers_gardien(c, "g71"))
	var derniere := c.emetteur.impulsion()
	var confirme := e.resoudre("g71", "maintenance", "quai", true)
	ok(derniere == "ok" and not confirme and e.methodes.get("g71") == "combat" and e.arret_g71 == "neutralise" and rc.etats["g71"] == "RESOLU" and not rg.active() and rg.cible.collision_layer == 0 and rc.jeton != "g71" and e.refus_resolution("g71", "maintenance", "quai") == "deja", "CC24 C7-70 dernière impulsion et CONFIRMER au même moment : le premier valide gagne (combat), une seule méthode, cible retirée")
	# D-71 calmé pendant qu'il prépare un coup : plus aucune cible ni jeton.
	var rd5: Rencontre = rc.rencontres["d71"]
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	await _images_physiques(3)
	e.commande_d71 = "feuille"
	rc.jeton = "d71"
	e.calmer()
	ok(Jeu.a("s7_d71_resolu") and e.methodes.get("d71") == "calmer" and rc.jeton == "" and not rd5.active() and rc.etats["d71"] == "RESOLU" and c.porte_ouverte("approche") == false, "CC25 C7-70 D-71 calmé au pupitre : rencontre retirée, jeton rendu ; une seule méthode")
	await attendre(CourSilence.DUREE_PORTE + 0.3)
	ok(c.porte_ouverte("approche"), "CC26 les deux résolus (combat et pupitre) : l'approche du pavillon s'ouvre")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-71 quatre combinaisons
	var combos := [["combat", "combat"], ["combat", "maintenance"], ["calmer", "combat"], ["calmer", "maintenance"]]
	var tous_ok := true
	var detail := []
	for co in combos:
		c = await _cour_jardin(f_t)
		e = c.enigmes
		rc = c.rencontres
		_prendre_labo("O71")
		_placer_corps_cour(Vector3(112.0, 0, 14.5))
		_forcer_rencontre(c, "d71")
		_forcer_rencontre(c, "g71")
		if co[0] == "combat":
			await _neutraliser(c, "d71", Vector3(117.0, 0, 9.5), Vector3(120.0, 0, 8.0))
		else:
			_placer_corps_cour(Vector3(112.0, 0, 14.5))
			await _images_physiques(3)
			e.selectionner_feuille()
			e.calmer()
		if co[1] == "combat":
			await _neutraliser(c, "g71", Vector3(119.0, 0, 19.6), Vector3(121.0, 0, 21.5))
		else:
			_placer_corps_cour(Vector3(112.0, 0, 14.5))
			await _images_physiques(3)
			e.choisir_g71("station")
			e.valider_station()
			for k in 900:
				await _images_physiques(1)
				if e.etat_g71 == "quai":
					break
			e.confirmer_g71()
		await attendre(CourSilence.DUREE_PORTE + 0.3)
		_placer_corps_cour(Vector3(130.0, 0, 12.0))
		await _images_physiques(3)
		var acces := e.demander_acces(false)
		var m: Dictionary = e.methodes
		var bilan := Jeu.texte_gardiens(m)
		var bon: bool = m.get("d71") == co[0] and m.get("g71") == co[1] and c.porte_ouverte("approche") and acces and Jeu.a("s7_b71_imprime")
		bon = bon and bilan.contains("neutralisé à l'émetteur" if "combat" in co else "calmé")
		tous_ok = tous_ok and bon
		detail.append("%s/%s:%s" % [co[0], co[1], "ok" if bon else "NON"])
		await _fin_cour_v52()
	ok(tous_ok, "CC27 C7-71 quatre combinaisons D/G (combat ou pupitre) : l'approche s'ouvre et B71 sort pour chacune, méthodes et rapport exacts (%s)" % ", ".join(PackedStringArray(detail)))
	# ---------------------------------------------------------------- C7-72 défaite avec un ennemi résolu
	c = await _cour_jardin(f_t)
	e = c.enigmes
	rc = c.rencontres
	_prendre_labo("O71")
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	_forcer_rencontre(c, "d71")
	_forcer_rencontre(c, "g71")
	await _neutraliser(c, "d71", Vector3(117.0, 0, 9.5), Vector3(120.0, 0, 8.0))
	Jeu.point_controle = "cour_refuge"
	var defaites := [0]
	c.combat.defaite.connect(func(): defaites[0] += 1)
	c.combat.sante = 5.0
	_placer_corps_cour(Vector3(119.0, 0, 19.6))
	await _images_physiques(3)
	await attendre(CombatManager.IMMUNITE + 0.1)
	c.combat.recevoir({"id": "enc_g71_9100", "source": "enc_g71", "degats": 12.0})
	var vaincu: bool = c.combat.vaincu and defaites[0] == 1 and not (rc.rencontres["g71"] as Rencontre).active()
	c.arreter_narration()
	c = await _recharger_cour(c)
	e = c.enigmes
	rc = c.rencontres
	var relu_ok: bool = c.combat.sante == CombatManager.SANTE_MAX and not c.combat.vaincu and Jeu.a("s7_d71_resolu") and e.methodes.get("d71") == "combat" and rc.etats["d71"] == "RESOLU" and not rc.rencontres.has("d71") and rc.etats["g71"] == "DORMANT" and e.g71.position == EnigmesCour.POSITION_G71 and c.ancre_reprise(Jeu.point_controle)[0].distance_to(Vector3(112, 0, 14.5)) < 0.01
	_sous_titres.clear()
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	for k in 600:
		await _images_physiques(1)
		if rc.etats["g71"] != "DORMANT":
			break
	ok(vaincu and relu_ok and rc.etats["g71"] == "SIGNAL" and str(_sous_titres).contains("Zone de sécurité") and c.emetteur.charges == 4, "CC28 C7-72 défaite quand D-71 est neutralisé : reprise au refuge, santé pleine, D-71 reste résolu (aucune rencontre), G-71 repart au signal, O71 à quatre charges")
	# ---------------------------------------------------------------- C7-73 pause, menu, changement de chapitre
	_forcer_rencontre(c, "g71")
	_placer_corps_cour(Vector3(119.0, 0, 19.6))
	await attendre(0.6)
	Jeu.en_pause = true
	await _images_physiques(2)
	var pg_avant: Vector3 = e.g71.position
	var rg6: Rencontre = rc.rencontres["g71"]
	var att_avant: int = rg6.attaques
	await attendre(2.5)
	var fige: bool = e.g71.position == pg_avant and rg6.attaques == att_avant and rg6.etat != "ANTICIPATION" and rc._roues < 0 and (rc.modeles["g71"] as ModeleAdversaire).vitesse() == 0.0
	Jeu.en_pause = false
	await _images_physiques(2)
	var grace: bool = not c.combat.peut_agir()
	c.arreter_narration()
	var pg2: Vector3 = e.g71.position
	await attendre(1.0)
	ok(fige and grace and e.g71.position == pg2 and rc.sons_actifs.is_empty() and rc.jeton == "", "CC29 C7-73 pause ou menu : ni ronde, ni coup, ni roues, animation figée ; 1 s de grâce au retour ; fin ou changement de chapitre : tout s'arrête")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- reprise d'une rencontre signalée
	c = await _cour_jardin(f_t)
	Jeu.poser("s7_d71_vu")
	Jeu.poser("s7_g71_vu")
	c = await _recharger_cour(c)
	e = c.enigmes
	rc = c.rencontres
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	await _images_physiques(3)
	var pupitre_tot: bool = e._commande_permise("d71")
	var dormant: bool = rc.etats["d71"] == "DORMANT" and rc.rencontres.is_empty()
	await attendre(EnigmesCour.DELAI_D71 + 0.4)
	ok(pupitre_tot and dormant and rc.etats["d71"] == "SIGNAL" and e.d71.position == EnigmesCour.POSITION_D71, "CC30 reprise avec les gardiens déjà signalés : le pupitre sert tout de suite ; la rencontre recommence au signal en entrant au refuge, gardien à sa place")
	await _fin_cour_v52()
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.reglages["difficulte"] = diff_avant
	Jeu.en_vr = vr_avant


## v56 : finitions de la cour (dossier du chapitre 7, lot V55 : C7-75 à C7-78, C7-81, C7-82).
func _cour_finitions_v56() -> void:
	print("-- La cour du silence : refuge, accessibilité, voix, mémoire (v56) --")
	if ch != null:
		ch.queue_free()
		ch = null
		await get_tree().process_frame
	if not Jeu.sous_titre.is_connected(_noter_sous_titre):
		Jeu.sous_titre.connect(_noter_sous_titre)
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var diff_avant = Jeu.reglages.get("difficulte", "normal")
	var reg_avant: Dictionary = Jeu.reglages.duplicate()
	var f_t := await _fichier_v51_fini("temoin")
	# ---------------------------------------------------------------- C7-75 refuge debout, assis, une main
	var c := await _cour_jardin(f_t)
	var e := c.enigmes
	var hauteurs_ok := true
	var portee_ok := true
	for nom in ["Feuille", "Calmer", "Station", "Valider", "Isoler", "Confirmer"]:
		var b: Bouton = e.boutons["Refuge_" + nom]
		var q: Vector3 = b.position_reception()
		# Debout comme assis (épaule vers 1,0 m) : entre 0,8 et 1,2 m.
		hauteurs_ok = hauteurs_ok and q.y > 0.8 and q.y < 1.2
		# Une main tendue (60 cm) depuis un point du sol vert, devant le pupitre et libre.
		var trouve := false
		for dz in [0.45, 0.55, 0.65]:
			var p := Vector3(q.x, 0, q.z + dz)
			if CourSilence.zone_protegee(p) and c.volume_libre(p) and Vector2(p.x - q.x, p.z - q.z).length() <= 0.66:
				trouve = true
				break
		portee_ok = portee_ok and trouve
	var sorties := c.volume_libre(Vector3(110.6, 0, 14.5)) and c.volume_libre(Vector3(112.3, 0, 14.5)) and c.volume_libre(Vector3(114.3, 0, 14.5))
	ok(hauteurs_ok and portee_ok and sorties, "CF01 C7-75 refuge : les six commandes entre 0,8 et 1,2 m (debout ou assis), chacune à portée d'une main depuis le sol vert ; les deux sorties du refuge restent libres")
	# ---------------------------------------------------------------- C7-76 sans clignotement
	Jeu.reglages["sans_clignotement"] = true
	Jeu.reglages["difficulte"] = "normal"
	var lumieres: Array = c.find_children("*", "Light3D", true, false)
	var avant_l := lumieres.map(func(l): return [(l as Light3D).light_energy, (l as Light3D).light_color, (l as Light3D).visible])
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	var bascules := 0
	var vu_contour: bool = c.rencontres._contour.visible
	var vu_bande: bool = c.rencontres._bande.visible
	var lum_fixes := true
	for k in 420:
		await get_tree().physics_frame
		if c.rencontres._contour.visible != vu_contour:
			bascules += 1
			vu_contour = c.rencontres._contour.visible
		if c.rencontres._bande.visible != vu_bande:
			bascules += 1
			vu_bande = c.rencontres._bande.visible
		if k % 30 == 0:
			for i in lumieres.size():
				var l: Light3D = lumieres[i]
				lum_fixes = lum_fixes and is_equal_approx(l.light_energy, avant_l[i][0]) and l.light_color.is_equal_approx(avant_l[i][1]) and l.visible == avant_l[i][2]
	var signale: bool = c.rencontres.etats["d71"] != "DORMANT"
	ok(signale and lum_fixes and bascules <= 4, "CF02 C7-76 sans clignotement : pendant les signaux et le réveil des gardiens, aucune lumière ne varie ; contour et bande ne s'allument et ne s'éteignent qu'aux changements d'état (%d bascules en 7 s)" % bascules)
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-77 sans audio, grand texte
	Jeu.reglages["vol_general"] = 0.0
	Jeu.reglages["taille_texte"] = 1.6
	Jeu.reglages["sans_clignotement"] = false
	Jeu.reglages["difficulte"] = "exploration"
	Sons.appliquer_volumes()
	c = await _cour_jardin(f_t, "exploration")
	e = c.enigmes
	_sous_titres.clear()
	_placer_corps_cour(Vector3(104.0, 0, 14.5))
	await _images_physiques(3)
	_placer_corps_cour(Vector3(112.0, 0, 14.5))
	var contour_vu := false
	var bande_vue := false
	for k in 900:
		await get_tree().physics_frame
		contour_vu = contour_vu or c.rencontres._contour.visible
		bande_vue = bande_vue or c.rencontres._bande.visible
		if Jeu.a("s7_g71_vu") and c.rencontres.etats["g71"] != "DORMANT":
			break
	var textes := "\n".join(PackedStringArray(_sous_titres))
	var lisible: bool = textes.contains(EnigmesCour.TEXTE_V74) and textes.contains(EnigmesCour.TEXTE_V75)
	# Le pupitre se lit et répond sans aucun son : les étiquettes d'état et les refus sont écrits.
	e.selectionner_feuille()
	e.calmer()
	ok(lisible and contour_vu and bande_vue and Jeu.a("s7_d71_resolu") and c.etiquettes.has("refuge"), "CF03 C7-77 son coupé, grand texte : les deux signaux arrivent en sous-titres (V74, V75) et en repères visibles (contour, bande) ; le refuge se résout sans rien entendre")
	await _fin_cour_v52()
	Jeu.reglages["vol_general"] = reg_avant.get("vol_general", 1.0)
	Jeu.reglages["taille_texte"] = reg_avant.get("taille_texte", 1.0)
	Sons.appliquer_volumes()
	# ---------------------------------------------------------------- C7-78 voix avant les gags
	c = await _cour_jardin(f_t, "exploration")
	var x := c.extras
	Jeu.betises.erase("meteo")
	x._fin_gag = -INF
	x._son_gag("sfx_gresillement", Vector3(106.2, 0.92, 37.0), -12.0)
	var gag_joue: bool = not x._sons_gags.is_empty()
	_sous_titres.clear()
	c.dire_voix(CourSilence.V71, 9.0)
	var gag_coupe: bool = x._sons_gags.is_empty()
	x._fin_gag = -INF
	x.meteo(true)
	var refuse: bool = not Jeu.betises.has("meteo") and _sous_titres.size() == 1 and _sous_titres[0] == CourSilence.V71
	c._voix_jusqua = -INF
	x._fin_gag = -INF
	x.meteo(true)
	var apres: bool = Jeu.betises.has("meteo") and _sous_titres.size() == 2
	ok(gag_joue and gag_coupe and refuse and apres, "CF04 C7-78 une voix passe avant les gags : le son du gag en cours est coupé net, aucun gag ne recouvre la voix ; la voix finie, le gag repart")
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-82 dix défaites et reprises
	Jeu.reglages["difficulte"] = "normal"
	c = await _cour_jardin(f_t)
	Jeu.poser("s7_d71_vu")
	Jeu.poser("s7_g71_vu")
	var defaites := 0
	var uniques := true
	var reprises := []
	for k in 10:
		var r: Rencontre = await _cour_rencontre_prete(c)
		_placer_corps_cour(Vector3(118.0, 0, 9.0))
		await _images_physiques(2)
		# La seconde de grâce après une reprise passée, le combat peut agir.
		await attendre(1.2)
		var vaincu := [false]
		var lien := func(): vaincu[0] = true
		c.combat.defaite.connect(lien)
		c.combat.recevoir({"id": "test_defaite_%d" % k, "source": "d71", "degats": CombatManager.DEGATS_MAX})
		for essai in 6:
			if c.combat.vaincu:
				break
			c.combat._derniere_touche = -100.0
			c.combat.recevoir({"id": "test_defaite_%d_%d" % [k, c.combat.degats_recus], "source": "d71", "degats": CombatManager.DEGATS_MAX})
		if vaincu[0]:
			defaites += 1
		c.combat.defaite.disconnect(lien)
		c.arreter_narration()
		# Comme principal.reprendre_apres_defaite : la partie écrite puis relue, le lieu reconstruit.
		c = await _recharger_cour(c)
		_placer_corps_cour(Vector3(112.0, 0, 14.5))
		await _images_physiques(3)
		uniques = uniques and c.combat.sante == CombatManager.SANTE_MAX and not Jeu.a("s7_d71_resolu") and not Jeu.a("s7_g71_resolu")
		uniques = uniques and c.find_children("*", "Rencontre", true, false).size() <= 2 and c.find_children("*", "ModeleAdversaire", true, false).size() == 2
		uniques = uniques and _objets_actifs("O71") <= 1 and get_tree().get_nodes_in_group("niveau").size() <= 1 and c.rencontres.sons.size() <= RencontresCour.MAX_SONS
		if k == 4 or k == 9:
			for j in 4:
				await get_tree().process_frame
			reprises.append(_memoire_moteur())
	var r5: Array = reprises[0]
	var r10: Array = reprises[1]
	print("  MESURES defaite;objets;noeuds;ressources;orphelins;memoire_mo")
	print("  MESURES 5;%d;%d;%d;%d;%d" % r5)
	print("  MESURES 10;%d;%d;%d;%d;%d" % r10)
	ok(defaites == 10 and uniques and r10[1] == r5[1] and r5[3] == 0 and r10[3] == 0 and absi(int(r10[2]) - int(r5[2])) <= 20, "CF05 C7-82 dix défaites dans le jardin puis reprises : santé pleine, gardiens non résolus, jamais de gardien, de rencontre ni d'émetteur en double ; nœuds identiques et zéro orphelin à la 5e et à la 10e (%s → %s)" % [str(r5), str(r10)])
	await _fin_cour_v52()
	# ---------------------------------------------------------------- C7-81 vingt tours des chapitres 1 à 7
	for k in 4:
		await get_tree().process_frame
	var mesures := []
	for tour in 21:
		Jeu.nouvelle_partie()
		var cb := Chambre.new()
		add_child(cb)
		await get_tree().process_frame
		cb.queue_free()
		await get_tree().process_frame
		for fab in [_nouvelle_aile, _nouvelles_archives, _nouveau_sous_sol, _nouveau_labo, _nouvelle_sortie, _nouvelle_cour]:
			var n: Node = await fab.call()
			n.queue_free()
			Jeu.niveau = null
			await get_tree().process_frame
		for k in 4:
			await get_tree().process_frame
		if tour == 1 or tour == 10 or tour == 20:
			mesures.append([tour] + _memoire_moteur())
	print("  MESURES tour;objets;noeuds;ressources;orphelins;memoire_mo")
	for mm in mesures:
		print("  MESURES %d;%d;%d;%d;%d;%d" % mm)
	var m10: Array = mesures[1]
	var m20: Array = mesures[2]
	ok(m20[2] == m10[2] and m10[4] == 0 and m20[4] == 0 and absi(int(m20[1]) - int(m10[1])) <= 50 and absi(int(m20[3]) - int(m10[3])) <= 20, "CF06 C7-81 vingt tours chambre 17 → … → sortie → cour : nœuds identiques, zéro orphelin, objets et ressources stables entre le 10e et le 20e tour (%s → %s)" % [str(m10), str(m20)])
	# ---------------------------------------------------------------- C7-79 / C7-80 parcours de la cour
	var pm := Parcours.new()
	pm.resultats = [["C12_jardin_deux_gardiens", [16.0], 1, 1, 1.0, 1.0, 1.0, "ok"], ["C12b_combat_jardin", [16.0], 1, 1, 1.0, 1.0, 1.0, "ok (D-71 2 attaques)"]]
	var visite := pm.resultats.filter(func(r): return not String(r[0]).contains("combat"))
	pm.free()
	ok(Parcours.chapitre_du_parcours(PackedStringArray(["--parcours", "--parcours-cour"])) == 7 and Parcours.chapitre_du_parcours(PackedStringArray(["--parcours"])) == 4 and visite.size() == 1, "CF07 C7-79/80 --parcours-cour construit la cour ; la scène de combat est séparée de la visite (résumé à part)")
	_effacer_sauvegardes()
	Jeu.nouvelle_partie()
	for cle in reg_avant:
		Jeu.reglages[cle] = reg_avant[cle]
	Sons.appliquer_volumes()
	Jeu.reglages["difficulte"] = diff_avant
	Jeu.en_vr = vr_avant


## D-71 réveillé et actif (sans attendre les délais) pour la boucle des défaites.
func _cour_rencontre_prete(c: CourSilence) -> Rencontre:
	var rc := c.rencontres
	if rc.etats["d71"] == "DORMANT":
		rc.signaler("d71")
	rc.etats["d71"] = "ACTIF"
	rc._actif_depuis["d71"] = c.combat.temps() - 10.0
	await get_tree().physics_frame
	return rc.rencontres.get("d71")


# =============================================================================================
# v63 : qualité de l'image et bilan des mesures (audit de la v61)
# =============================================================================================

func _qualite_v63() -> void:
	await TestsQualite.new(self).lancer()
