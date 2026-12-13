extends Node
## Prend des captures d'écran de la chambre (lancé avec --captures=<dossier>).

var principal: Node
var dossier := ""
var cam: Camera3D


func _ready() -> void:
	_lancer.call_deferred()


func vue(depuis: Vector3, vers: Vector3, fov := 70.0) -> void:
	cam.global_position = depuis
	cam.look_at(vers, Vector3.UP)
	cam.fov = fov


var limite := 99
var _faites := 0


func capturer(nom: String, images := 25) -> void:
	if _faites >= limite:
		get_tree().quit()
		await get_tree().create_timer(10.0).timeout
		return
	_faites += 1
	for i in images:
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var chemin := dossier.path_join(nom + ".png")
	img.save_png(chemin)
	print("capture : ", chemin)


func _lancer() -> void:
	DirAccess.make_dir_recursive_absolute(dossier)
	Jeu.nouvelle_partie()
	var ch: Chambre = principal.chambre
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	vue(Vector3(1.95, 1.62, 2.0), Vector3(1.95, 1.3, 4.8))
	await capturer("01_depart_vers_la_porte", 40)
	vue(Vector3(4.2, 1.62, 3.9), Vector3(1.2, 0.85, 0.8))
	await capturer("02_lit_fenetre_table_de_nuit")
	vue(Vector3(2.4, 1.6, 2.9), Vector3(5.4, 1.15, 1.7))
	await capturer("03_armoire_horloge_lavabo")
	vue(Vector3(2.9, 1.55, 3.2), Vector3(3.5, 1.1, 4.8))
	await capturer("04_porte_digicode_panneau")
	vue(Vector3(2.3, 1.55, 2.4), Vector3(0.4, 0.95, 3.9))
	await capturer("05_bureau_tableau")
	vue(Vector3(4.85, 1.55, 2.0), Vector3(5.6, 1.55, 2.0), 55.0)
	await capturer("06_horloge_0317")
	# Progression : matelas, tiroir, lampe UV, miroir
	Interaction.utiliser_sur(ch.matelas, null)
	await get_tree().create_timer(1.0).timeout
	var k: Objet = Jeu.objets["K01"]
	var prise := PointPrise.new()
	add_child(prise)
	prise.global_position = Vector3(2.0, 1.0, 2.0)
	vue(Vector3(2.3, 1.45, 2.2), Vector3(1.2, 0.55, 1.1))
	await capturer("07_matelas_souleve_cle")
	k.saisir(prise)
	Interaction.utiliser_sur(ch.tiroir_haut, k)
	await get_tree().create_timer(1.0).timeout
	vue(Vector3(2.1, 1.35, 1.75), Vector3(1.75, 0.6, 1.2))
	await capturer("08_tiroir_ouvert_lampe_uv")
	var uv: LampeUV = Jeu.objets["UV01"]
	uv.saisir(prise)
	Interaction.utiliser_sur(ch.horloge, null)
	await get_tree().create_timer(1.6).timeout
	vue(Vector3(4.6, 1.5, 2.1), Vector3(5.5, 1.35, 2.0))
	await capturer("09_dos_horloge_pile")
	var b: Objet = Jeu.objets["B01"]
	var prise2 := PointPrise.new()
	add_child(prise2)
	b.saisir(prise2)
	Interaction.utiliser_sur(uv, b)
	uv.utiliser()
	prise.global_transform = Transform3D(Basis.looking_at(Vector3(1, 0.05, 0.05)), Vector3(4.95, 1.33, 2.72))
	vue(Vector3(4.35, 1.5, 3.25), Vector3(5.6, 1.38, 2.75), 60.0)
	await get_tree().create_timer(2.0).timeout
	await capturer("10_miroir_sous_uv", 10)
	uv.utiliser()
	# Tableau, panneau, fusible
	Interaction.utiliser_sur(ch.tableau, null)
	await get_tree().create_timer(1.3).timeout
	vue(Vector3(1.0, 1.5, 3.1), Vector3(0.0, 1.2, 3.1), 60.0)
	await capturer("11_niche_derriere_le_tableau")
	Interaction.utiliser_sur(ch.pochette, null)
	await get_tree().create_timer(0.6).timeout
	var t: Objet = Jeu.objets["T01"]
	uv.lacher(false)
	t.saisir(prise)
	Interaction.utiliser_sur(ch.vis[0], t)
	Interaction.utiliser_sur(ch.vis[1], t)
	await get_tree().create_timer(1.0).timeout
	Interaction.utiliser_sur(ch.cache, null)
	await get_tree().create_timer(0.7).timeout
	vue(Vector3(3.85, 1.3, 4.25), Vector3(4.05, 1.05, 4.8), 55.0)
	await capturer("12_panneau_ouvert")
	var f: Objet = Jeu.objets["F01"]
	f.saisir(prise2)
	Interaction.utiliser_sur(ch.logement, f)
	Interaction.utiliser_sur(ch.cache, null)
	await get_tree().create_timer(0.7).timeout
	vue(Vector3(3.55, 1.35, 4.35), Vector3(3.62, 1.18, 4.8), 50.0)
	await capturer("13_digicode_alimente")
	# Fragments et note
	Interaction.utiliser_sur(ch.poubelle, null)
	await get_tree().create_timer(1.0).timeout
	vue(Vector3(4.0, 1.4, 2.9), Vector3(4.5, 0.1, 3.6), 60.0)
	await capturer("14_poubelle_fouillee")
	for id in ["D01", "D02", "D03"]:
		var o: Objet = Jeu.objets[id]
		o.saisir(prise2)
		Interaction.utiliser_sur(ch.zone_assemblage, o)
	vue(Vector3(1.42, 1.32, 3.92), Vector3(0.66, 0.76, 3.92), 50.0)
	await capturer("15_note_assemblee")
	for c in "0317":
		ch.appuyer_touche(c, ch.touches[0])
	ch.appuyer_touche("VALIDER", ch.touches[0])
	Interaction.utiliser_sur(ch.porte, null)
	await get_tree().create_timer(3.0).timeout
	vue(Vector3(2.9, 1.6, 2.6), Vector3(2.8, 1.2, 7.0))
	await capturer("16_porte_ouverte_couloir")
	# Menu (carnet) et lecture
	cam.current = false
	ui.visible = true
	principal.joueur.placer(Vector3(2.8, 0, 3.0), PI)
	principal.joueur.get_node(".").set("actif", true)
	ui.ouvrir_menu("carnet")
	await capturer("17_carnet")
	ui.fermer_menu()
	Jeu.lire("Lettre sous l'oreiller", "Si tu lis ceci, c'est que tu as encore oublié. Ne cherche pas ton nom dans leurs dossiers. Cherche les choses qu'ils n'ont pas réussi à effacer. Tu as préparé cette sortie. Fais-toi confiance.")
	await capturer("18_lecture_agrandie")
	ui.fermer_lecture()
	ui.ouvrir_menu("partie")
	await capturer("19_menu_partie_rappel")
	ui.ouvrir_menu("affichage")
	await capturer("20_menu_affichage_mesures")
	ui.fermer_menu()
	# Fin du chapitre (v19) : alerte dans le couloir, sortie condamnée, puis rapport de sortie
	ui.visible = false
	cam.current = true
	ch.lumiere_couloir.light_energy = Chambre.energie_alerte(0.45)
	ch.verrouiller_issue(false)
	vue(Vector3(2.8, 1.6, 5.9), Vector3(2.8, 1.45, 8.6), 62.0)
	await capturer("21_alerte_sortie_condamnee")
	ch.lumiere_couloir.light_energy = Chambre.ENERGIE_COULOIR
	cam.current = false
	ui.visible = true
	# Le chapitre est noté terminé avant de placer le joueur dans le couloir :
	# passer le seuil ne relance pas l'alerte (sirène, annonce) par-dessus le rapport.
	ch.chapitre_fini = true
	principal.fin.terminer()
	principal.joueur.placer(Vector3(2.8, 0, 5.8), PI)
	Jeu.duree_jeu = 1385.0
	Jeu.niveau_aide = {"E03": 2}
	Jeu.preuves = ["N01", "N02", "N03"]
	Jeu.betises = ["ragout", "boite", "robinet", "poulet"]
	principal._ecran_fin()
	await get_tree().create_timer(2.6).timeout
	await capturer("22_ecran_de_fin_rapport")
	print("captures terminées")
	get_tree().quit()
