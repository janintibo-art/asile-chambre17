extends Node
## Prend des captures d'écran de la chambre (lancé avec --captures=<dossier>),
## ou de l'aile abandonnée (avec en plus --chapitre=2), des archives (--chapitre=3) ou du
## sous-sol (--chapitre=4), du laboratoire L-04 (--chapitre=5) ou de la sortie de service
## (--chapitre=6).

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
	if principal.aile != null:
		await _aile()
		get_tree().quit()
		return
	if principal.archives != null:
		await _archives()
		get_tree().quit()
		return
	if principal.laboratoire != null:
		await _laboratoire()
		get_tree().quit()
		return
	if principal.sortie != null:
		await _sortie()
		get_tree().quit()
		return
	if principal.perimetre != null:
		await _perimetre()
		get_tree().quit()
		return
	if principal.controle != null:
		await _controle()
		get_tree().quit()
		return
	if principal.pavillon != null:
		await _pavillon()
		get_tree().quit()
		return
	if principal.cour != null:
		await _cour()
		get_tree().quit()
		return
	if principal.sous_sol != null:
		await _sous_sol()
		get_tree().quit()
		return
	var ch: Chambre = principal.chambre
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	if OS.get_cmdline_user_args().has("--photos"):
		await _photos()
		get_tree().quit()
		return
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


# =========================================================================
# Photographie N04 (v20)
# =========================================================================

## Taille des deux images de la photographie (même format que le tirage : 136 × 86 mm).
const PHOTO_TAILLE := Vector2i(544, 344)


## Fabrique les deux images de la photographie « 17 — avant » à partir de la vraie chambre :
## rangée, repeinte, éclairée par le jour. La seconde image ne diffère que par la toile du
## tableau, devenue noire (le détail qui change après la lecture du miroir). Rien de ce qui sert
## aux énigmes n'est dans le cadre (ni horloge, ni digicode, ni objet à trouver).
##   godot --path . --xr-mode off -- --ecran --captures=textures --photos
## écrit textures/photo_avant.png et textures/photo_avant_b.png, que photo.gd charge.
func _photos() -> void:
	var ch: Chambre = principal.chambre
	var env: Environment = principal.env.environment
	# Plus rien ne bouge (néon, eau, poussière).
	ch.set_process(false)
	(ch.get_node("Poussiere") as Node3D).visible = false
	# Le jour : ciel clair derrière la fenêtre, soleil qui entre, pièce bien éclairée.
	var ciel := StandardMaterial3D.new()
	ciel.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ciel.albedo_color = Color("#e9eef0")
	(ch.get_node("Dehors") as MeshInstance3D).material_override = ciel
	(ch.get_node("Vitre") as Node3D).visible = false
	ch.fenetre_lumiere.light_color = Color("#fff0d0")
	ch.fenetre_lumiere.light_energy = 7.0
	ch.fenetre_lumiere.spot_angle = 42.0
	ch.fenetre_lumiere.spot_range = 9.0
	ch.neon_spot.light_energy = 1.6
	ch.neon_fill.light_energy = 0.9
	env.ambient_light_color = Color("#d8d2c2")
	env.ambient_light_energy = 0.85
	env.tonemap_exposure = 1.25
	# La chambre d'avant : peinture neuve (ni écailles, ni rouille, ni coulures), sol sec et propre.
	for m in Fab._cache_mat.values():
		if m is ShaderMaterial and (m as ShaderMaterial).shader == Fab._shader_usure:
			var sm := m as ShaderMaterial
			sm.set_shader_parameter("ecaillage", 0.0)
			sm.set_shader_parameter("rouille", 0.0)
			sm.set_shader_parameter("coulures", 0.0)
			sm.set_shader_parameter("salete", 0.06)
	var sol := (ch.get_node("Sol") as MeshInstance3D).material_override as ShaderMaterial
	sol.set_shader_parameter("humidite", 0.0)
	sol.set_shader_parameter("sale", Color(0.5, 0.48, 0.42))
	# Rangée : aucun objet qui traîne, pas de grosse boîte sur l'armoire.
	for o in ch.objets_noeud.get_children():
		(o as Node3D).visible = false
	ch.carton_lourd.visible = false
	# Vue depuis le lavabo : le tableau, le lit, la table de nuit, la fenêtre (le bureau et son
	# plateau restent hors du cadre, à gauche).
	vue(Vector3(4.6, 1.6, 3.2), Vector3(1.38, 0.95, 0.82), 55.0)
	var avant := await _image_photo()
	# Le détail qui change : la toile du tableau devient noire.
	var toile: MeshInstance3D = null
	for n in ch.tableau.get_children():
		if n is MeshInstance3D and (n as MeshInstance3D).mesh is QuadMesh:
			toile = n
	var noir := StandardMaterial3D.new()
	noir.albedo_color = Color("#0c0b0a")
	noir.roughness = 0.9
	toile.material_override = noir
	var apres_brut := await _image_photo()
	# Seule la zone de la toile est reprise de la seconde vue : tout le reste est identique.
	var demi := (toile.mesh as QuadMesh).size / 2.0
	var zone := Rect2(cam.unproject_position(toile.global_position), Vector2.ZERO)
	for coin in [Vector3(-demi.x, -demi.y, 0), Vector3(demi.x, -demi.y, 0), Vector3(-demi.x, demi.y, 0), Vector3(demi.x, demi.y, 0)]:
		zone = zone.expand(cam.unproject_position(toile.to_global(coin)))
	var zone_i := Rect2i(zone.grow(3.0)).intersection(Rect2i(Vector2i.ZERO, avant.get_size()))
	var apres := avant.duplicate() as Image
	apres.blit_rect(apres_brut, zone_i, zone_i.position)
	_tirage(avant).save_png(dossier.path_join("photo_avant.png"))
	_tirage(apres).save_png(dossier.path_join("photo_avant_b.png"))
	print("photographies écrites dans : ", dossier)


func _image_photo() -> Image:
	for i in 30:
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	return img


## Le tirage : recadrage au format de la photo, réduction, ton sépia un peu passé, coins
## assombris et grain (le même pour les deux images).
func _tirage(img: Image) -> Image:
	var h := img.get_height()
	var w := mini(img.get_width(), int(round(h * float(PHOTO_TAILLE.x) / PHOTO_TAILLE.y)))
	var r := img.get_region(Rect2i((img.get_width() - w) / 2, 0, w, h))
	r.resize(PHOTO_TAILLE.x, PHOTO_TAILLE.y, Image.INTERPOLATE_LANCZOS)
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	for y in PHOTO_TAILLE.y:
		for x in PHOTO_TAILLE.x:
			var c := r.get_pixel(x, y)
			var gris := c.r * 0.30 + c.g * 0.59 + c.b * 0.11
			var sepia := Color(gris * 1.04 + 0.05, gris * 0.95 + 0.04, gris * 0.78 + 0.03)
			c = c.lerp(sepia, 0.72)
			var d := Vector2((x + 0.5) / PHOTO_TAILLE.x - 0.5, (y + 0.5) / PHOTO_TAILLE.y - 0.5).length()
			c = c.darkened(clampf((d - 0.38) * 0.9, 0.0, 0.3))
			c = c.darkened(rng.randf_range(0.0, 0.07))
			r.set_pixel(x, y, Color(c.r, c.g, c.b))
	return r


## Visite de l'aile abandonnée (v21) : le couloir rouge, la porte latérale, le couloir principal
## et chaque pièce. Vue de dessus en dernier, plafonds retirés, pour vérifier le plan.
## Preuves, gags et décor facultatifs de l'aile (v23).
func _extras(a: Aile) -> void:
	var x: ExtrasAile = a.extras
	var n := 10
	vue(Vector3(8.0, 1.45, 4.3), Vector3(8.62, 0.78, 3.3), 55.0)
	await capturer("x01_bureau_du_poste", n)
	for i in 3:
		x.tamponner(false)
	vue(Vector3(8.2, 1.25, 3.95), Vector3(8.5, 0.76, 3.5), 50.0)
	await capturer("x02_feuille_tamponnee_et_tasse", n)
	vue(Vector3(8.45, 1.2, 3.35), Vector3(8.75, 0.78, 3.0), 50.0)
	await capturer("x03_liste_des_lits_et_magnetophone", n)
	vue(Vector3(10.0, 1.4, 2.5), Vector3(10.1, 1.2, 1.5), 55.0)
	await capturer("x04_combine_du_standard", n)
	vue(Vector3(12.4, 1.62, 4.6), Vector3(14.4, 0.8, 2.9))
	await capturer("x05_chambre_16_valise_et_affiche", n)
	vue(Vector3(11.6, 1.62, 10.3), Vector3(12.75, 0.65, 11.4), 60.0)
	await capturer("x06_chambre_18_valise_cassette_enveloppe", n)
	vue(Vector3(10.3, 1.5, 9.6), Vector3(9.49, 1.5, 9.6), 50.0)
	await capturer("x07_photographie_encadree", n)
	vue(Vector3(12.55, 1.1, 11.5), Vector3(12.77, 0.63, 11.77), 45.0)
	await capturer("x08_photographie_de_l_enveloppe", n)
	x.servir_gobelet(false)
	x.servir_gobelet(false)
	await get_tree().create_timer(2.0).timeout
	vue(Vector3(6.6, 1.62, 9.3), Vector3(9.2, 0.9, 10.6))
	await capturer("x09_sanitaires_miroirs_distributeur", n)
	vue(Vector3(7.3, 1.62, 10.6), Vector3(5.65, 0.5, 12.4))
	await capturer("x10_toilettes", n)
	a.enigmes.ouvrir_local(false)
	vue(Vector3(17.7, 1.45, 2.5), Vector3(17.86, 1.42, 1.5), 50.0)
	await capturer("x11_bon_de_transfert", n)


## Gestes à la main, cordon libre et chaise de la chambre 18 (v29). Tout est remis en place ensuite.
func _gestes(a: Aile) -> void:
	var e: EnigmesAile = a.enigmes
	var x: ExtrasAile = a.extras
	var n := 10
	vue(Vector3(11.3, 1.55, 10.4), Vector3(12.85, 0.5, 9.35), 60.0)
	await capturer("y01_chaise_de_la_chambre_18_avant", n)
	x.placer_chaise(true)
	vue(Vector3(11.5, 1.55, 10.6), Vector3(10.0, 0.9, 9.6), 60.0)
	await capturer("y02_chaise_de_la_chambre_18_apres", n)
	x.placer_chaise(false)
	e.tiroir_16.position.z = e._z_tiroir + 0.14
	vue(Vector3(12.95, 1.35, 2.95), Vector3(12.7, 0.6, 2.25), 55.0)
	await capturer("y03_tiroir_tire_a_moitie", n)
	e.tiroir_16.position.z = e._z_tiroir
	e._regler_couvercle(-40.0)
	(e.molettes[1] as Bouton).geste.sur_tourne.call(-25.0)
	vue(Vector3(11.75, 1.2, 11.75), Vector3(11.5, 0.9, 12.4), 50.0)
	await capturer("y04_couvercle_souleve_et_molette_tournee", n)
	e._regler_couvercle(0.0)
	(e.molettes[1] as Bouton).geste.sur_tourne.call(0.0)
	var c: Objet = Jeu.objets.get("C21")
	var place := c.global_transform
	e.brancher(0, null, false)
	c.global_position = Vector3(9.95, 1.15, 2.1)
	vue(Vector3(10.3, 1.5, 2.9), Vector3(9.7, 1.25, 1.6), 60.0)
	await capturer("y05_cordon_un_bout_branche", n)
	e.branchees[0] = false
	e._montrer_prises()
	c.global_transform = place
	await get_tree().process_frame


## Les énigmes de l'aile (v22), dans l'ordre du chemin le plus simple.
func _enigmes(a: Aile) -> void:
	var e: EnigmesAile = a.enigmes
	var n := 10
	e.ouvrir_tiroir_16(true, false)
	vue(Vector3(12.95, 1.35, 2.95), Vector3(12.7, 0.6, 2.25), 55.0)
	await capturer("e01_tiroir_de_la_chambre_16", n)
	vue(Vector3(8.3, 1.5, 2.75), Vector3(6.6, 1.05, 2.75))
	await capturer("e02_casiers_du_poste", n)
	e.ouvrir_casier(null, false)
	vue(Vector3(7.5, 1.35, 2.75), Vector3(6.3, 0.95, 2.9), 55.0)
	await capturer("e03_casier_2_ouvert", n)
	vue(Vector3(5.75, 1.5, 10.6), Vector3(5.0, 1.5, 10.6), 55.0)
	await capturer("e04_fiche_des_sanitaires", n)
	vue(Vector3(11.6, 1.25, 11.7), Vector3(11.5, 0.9, 12.4), 55.0)
	await capturer("e05_boite_de_maintenance", n)
	e.cadrans = EnigmesAile.COMBINAISON.duplicate()
	for i in 3:
		e._montrer_cadran(i)
	e.ouvrir_boite(false)
	vue(Vector3(11.6, 1.45, 11.9), Vector3(11.5, 0.85, 12.45), 55.0)
	await capturer("e06_boite_ouverte", n)
	vue(Vector3(17.5, 1.5, 7.0), Vector3(17.9, 1.3, 5.95), 55.0)
	await capturer("e07_lecteur_du_local_technique", n)
	e.ouvrir_local(false)
	vue(Vector3(16.6, 1.5, 4.2), Vector3(15.62, 0.8, 3.4), 55.0)
	await capturer("e08_modules_sur_l_etabli", n)
	e.placer_module(1, Jeu.objets.get("M22"), false)
	vue(Vector3(17.1, 1.45, 2.75), Vector3(17.1, 1.35, 1.5), 55.0)
	await capturer("e09_tableau_un_module", n)
	e.placer_module(0, Jeu.objets.get("M21"), false)
	e.placer_module(2, Jeu.objets.get("M23"), false)
	e.retablir_courant(false)
	await capturer("e10_tableau_sous_tension", n)
	vue(Vector3(9.8, 1.4, 2.8), Vector3(9.8, 1.2, 1.5), 55.0)
	await capturer("e11_standard", n)
	e.brancher(0, null, false)
	e.brancher(1, null, false)
	e.etablir_liaison(false)
	await capturer("e12_standard_liaison", n)
	vue(Vector3(4.6, 1.62, 7.2), Vector3(19.6, 1.3, 7.2))
	await capturer("e13_couloir_eclaire", n)
	vue(Vector3(18.5, 1.5, 6.9), Vector3(19.6, 1.25, 6.5), 55.0)
	await capturer("e14_lecteur_de_la_grille", n)
	e.ouvrir_grille(false)
	vue(Vector3(17.2, 1.62, 7.2), Vector3(19.7, 1.4, 7.2))
	await capturer("e15_grille_ouverte", n)
	# Fin du chapitre 2 : la vraie scène de fin (voix, fondu), puis l'écran du rapport.
	Jeu.duree_jeu = 1975.0
	a.franchir_seuil()
	await get_tree().create_timer(17.0).timeout
	principal.interface.visible = true
	await capturer("e16_fin_du_chapitre_2", n)


## Les à-côtés des archives (v28) : preuves, gags, et les deux états de la salle de consultation.
func _extras_archives(a: Archives) -> void:
	var x: ExtrasArchives = a.extras
	var e: EnigmesArchives = a.enigmes
	var n := 10
	vue(Vector3(24.5, 1.4, 4.6), Vector3(24.5, 0.8, 3.6), 55.0)
	await capturer("h01_registre_de_rectification", n)
	vue(Vector3(27.9, 1.4, 4.9), Vector3(27.2, 1.3, 4.9), 55.0)
	await capturer("h02_negatif", n)
	vue(Vector3(30.2, 1.4, 4.9), Vector3(30.9, 1.3, 4.9), 55.0)
	await capturer("h03_tirage", n)
	vue(Vector3(33.75, 1.35, 4.5), Vector3(33.75, 0.77, 3.72), 55.0)
	await capturer("h04_note_interne", n)
	vue(Vector3(23.3, 1.5, 11.6), Vector3(22.42, 1.5, 11.6), 55.0)
	await capturer("h05_plan_de_transfert", n)
	x.copier(false)
	x._fin_copie = -10.0
	x.copier(false)
	vue(Vector3(34.3, 1.4, 3.2), Vector3(35.1, 0.7, 2.45), 55.0)
	await capturer("h06_photocopieur", n)
	for i in 3:
		x.taper(false)
	vue(Vector3(24.5, 1.35, 11.7), Vector3(24.5, 0.92, 12.5), 55.0)
	await capturer("h07_machine_a_ecrire", n)
	x.ouvrir_trombones(true, false)
	vue(Vector3(25.3, 1.3, 3.7), Vector3(26.0, 0.6, 4.3), 55.0)
	await capturer("h08_tiroir_de_trombones", n)
	vue(Vector3(33.2, 1.5, 4.4), Vector3(33.6, 0.5, 2.7), 55.0)
	await capturer("h09_chaise_pivotante", n)
	vue(Vector3(29.4, 1.62, 10.4), Vector3(31.78, 1.8, 11.2))
	await capturer("h10_portrait_et_horloge_apres", n)
	vue(Vector3(29.6, 1.6, 11.5), Vector3(29.6, 1.05, 12.5), 55.0)
	await capturer("h11_registre_apres", n)
	vue(Vector3(29.2, 1.5, 11.75), Vector3(27.48, 1.45, 11.75), 55.0)
	await capturer("h12_mur_apres", n)
	e.regler_phase(true, false)
	await capturer("h13_planning_avant", n)
	vue(Vector3(29.6, 1.6, 11.5), Vector3(29.6, 1.05, 12.5), 55.0)
	await capturer("h14_registre_avant", n)
	vue(Vector3(29.4, 1.62, 10.4), Vector3(31.78, 1.8, 11.2))
	await capturer("h15_portrait_et_horloge_avant", n)
	e.regler_phase(false, false)


## Les énigmes des archives (v27), E17 à E24 : chaque étape dans son état, puis l'écran de fin.
func _enigmes_archives(a: Archives) -> void:
	var e: EnigmesArchives = a.enigmes
	var n := 10
	vue(Vector3(23.6, 1.3, 2.9), Vector3(23.1, 0.8, 2.05), 55.0)
	await capturer("g01_ticket_dans_le_bac", n)
	e.inserer_ticket(null, false)
	vue(Vector3(25.7, 1.35, 2.9), Vector3(25.7, 0.85, 1.85), 55.0)
	await capturer("g02_catalogue_ticket_lu", n)
	e.valider_catalogue(false)
	await capturer("g03_catalogue_resultat", n)
	vue(Vector3(29.05, 1.5, 3.7), Vector3(29.05, 1.1, 2.0))
	await capturer("g04_casiers_liberes", n)
	for i in 3:
		e.ouvrir_casier(i, false)
	await capturer("g05_casiers_ouverts", n)
	vue(Vector3(28.0, 1.4, 2.9), Vector3(27.7, 1.0, 1.8), 55.0)
	await capturer("g06_dossier_dans_son_casier", n)
	e.placer_dossier(0, Jeu.objets["D32"], false)
	e.placer_dossier(2, Jeu.objets["D31"], false)
	vue(Vector3(29.04, 1.5, 5.3), Vector3(29.04, 0.85, 4.3), 55.0)
	await capturer("g07_table_deux_dossiers", n)
	e.valider_comparaison(false)
	await capturer("g08_table_rapport_sorti", n)
	e.ouvrir_tiroir_audio(true, false)
	vue(Vector3(23.7, 1.3, 10.5), Vector3(23.0, 0.6, 10.0), 55.0)
	await capturer("g09_tiroir_de_la_salle_audio", n)
	e.inserer_cassette(null, false)
	vue(Vector3(26.0, 1.25, 10.2), Vector3(26.75, 0.85, 10.2), 55.0)
	await capturer("g10_lecteur_de_bandes", n)
	Jeu.poser("a3_bande_lue")
	e.cassette_au_lecteur = false
	e._cassette_lecteur.visible = false
	vue(Vector3(28.7, 1.55, 10.6), Vector3(27.75, 1.0, 10.6), 55.0)
	await capturer("g11_appareil_de_consultation_vide", n)
	e.inserer_console(0, null, false)
	e.inserer_console(1, null, false)
	e.valider_consultation(false)
	await capturer("g12_appareil_rapport_et_bande", n)
	vue(Vector3(31.2, 1.62, 9.2), Vector3(28.6, 1.0, 12.0))
	await capturer("g13_salle_etat_apres", n)
	vue(Vector3(29.4, 1.5, 11.6), Vector3(29.4, 1.4, 12.8), 55.0)
	await capturer("g14_plaque_etat_apres", n)
	e.regler_phase(true, false)
	e.editer_trace(false)
	await capturer("g15_plaque_etat_avant_et_trace", n)
	vue(Vector3(31.2, 1.62, 9.2), Vector3(28.6, 1.0, 12.0))
	await capturer("g16_salle_etat_avant", n)
	vue(Vector3(32.5, 1.4, 3.7), Vector3(31.5, 1.25, 3.45), 55.0)
	await capturer("g17_boitier_de_l_armoire", n)
	e.ouvrir_armoire(false)
	vue(Vector3(33.0, 1.4, 3.1), Vector3(31.9, 1.0, 2.78), 55.0)
	await capturer("g18_armoire_ouverte", n)
	e.ouvrir_porte(false)
	vue(Vector3(32.4, 1.62, 7.1), Vector3(33.8, 1.3, 9.6))
	await capturer("g19_porte_du_niveau_moins_1_ouverte", n)
	# Fin du chapitre 3 : la vraie scène de fin (annonce, note, fondu), puis l'écran du rapport.
	Jeu.duree_jeu = 2100.0
	a.franchir_seuil()
	await get_tree().create_timer(19.5).timeout
	principal.interface.visible = true
	await capturer("g20_fin_du_chapitre_3", n)


## Le sous-sol (avec --chapitre=4, v31) : images s01 à s15, puis le plan vu de dessus.
func _sous_sol() -> void:
	var a: SousSol = principal.sous_sol
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	Jeu.chapitre_ouvert = 4
	Jeu.chapitre = 4
	Jeu.recommencer_chapitre()
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	if OS.get_cmdline_user_args().has("--extras"):
		await _sous_sol_extras(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--eclairage"):
		await _sous_sol_eclairage(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--carnet"):
		await _carnet_global(ui)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--adversaires"):
		await _sous_sol_adversaires(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--combat"):
		await _sous_sol_combat(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--enigmes"):
		await _sous_sol_enigmes(a)
		print("captures terminées")
		return
	# v32 : la maintenance et la barrière sont fermées au départ ; on les ouvre pour la visite.
	a.ouvrir_porte("maintenance", false)
	a.ouvrir_porte("barriere", false)
	vue(Vector3(2.0, 1.62, 6.0), Vector3(8.0, 1.4, 6.0))
	await capturer("s01_arrivee_regard_vers_l_est", 40)
	a.regler_ascenseur(true, false)
	vue(Vector3(3.4, 1.62, 6.6), Vector3(0.0, 1.1, 5.6))
	await capturer("s02_ascenseur_retour_par_le_menu")
	a.regler_ascenseur(false, false)
	vue(Vector3(3.6, 1.62, 7.4), Vector3(2.6, 0.9, 4.2))
	await capturer("s03_entree_tiroir_et_interphone")
	vue(Vector3(4.6, 1.62, 6.0), Vector3(16.0, 1.3, 6.0))
	await capturer("s04_couloir_sur")
	vue(Vector3(7.0, 1.62, 4.6), Vector3(7.0, 1.0, 0.6))
	await capturer("s05_maintenance")
	vue(Vector3(6.9, 1.62, 3.5), Vector3(9.0, 1.1, 1.6))
	await capturer("s06_maintenance_mannequin")
	vue(Vector3(14.6, 1.62, 3.5), Vector3(11.4, 1.1, 0.9))
	await capturer("s07_chaufferie")
	vue(Vector3(7.0, 1.62, 7.4), Vector3(7.2, 1.0, 12.4))
	await capturer("s08_reserve")
	vue(Vector3(13.0, 1.62, 7.4), Vector3(13.0, 0.9, 12.4))
	await capturer("s09_salle_des_pompes")
	vue(Vector3(14.6, 1.62, 6.0), Vector3(21.8, 1.3, 6.0))
	await capturer("s10_barriere_et_couloir_du_confinement")
	vue(Vector3(19.0, 1.62, 4.6), Vector3(19.4, 1.0, 0.8))
	await capturer("s11_confinement_et_refuge")
	vue(Vector3(20.0, 1.0, 2.3), Vector3(20.0, 0.8, 0.2))
	await capturer("s12_refuge_assis")
	vue(Vector3(19.0, 1.62, 7.4), Vector3(18.6, 1.0, 12.6))
	await capturer("s13_monte_charge")
	vue(Vector3(18.6, 1.62, 9.0), Vector3(21.6, 1.0, 8.8))
	await capturer("s14_renfoncement_protege")
	vue(Vector3(20.6, 1.62, 6.0), Vector3(22.0, 1.3, 6.6))
	await capturer("s15_sas_du_laboratoire_ferme")
	# Plan vu de dessus : plafonds cachés, lumière uniforme.
	for n in a.get_children():
		if n is MeshInstance3D and String(n.name).begins_with("Decor_") and (n as MeshInstance3D).material_override == Fab.m_plafond():
			(n as MeshInstance3D).visible = false
	var soleil := DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-90, 0, 0)
	soleil.light_energy = 1.2
	add_child(soleil)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 16.5
	cam.global_position = Vector3(13.0, 12.0, 6.5)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	await capturer("s16_plan_vu_de_dessus")
	for n in a.get_children():
		if n is MeshInstance3D:
			(n as MeshInstance3D).visible = true
	soleil.queue_free()
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	print("captures terminées")


## Les énigmes du sous-sol (v32, --chapitre=4 --enigmes) : t01 à t12, dans l'ordre de la partie.
## v44 : preuves P41–P44 et bêtises du sous-sol (x01 à x07).
func _sous_sol_extras(a: SousSol) -> void:
	var x: ExtrasSousSol = a.extras
	a.combat.fn_actif = func() -> bool: return false
	a.ouvrir_porte("maintenance", false)
	Jeu.poser("s4_courant")
	a.eclairage_courant(true, false)
	vue(Vector3(8.6, 1.6, 9.7), x.POS_P41)
	await capturer("x01_P41_journal_des_transferts_reserve", 40)
	vue(Vector3(5.6, 1.6, 2.3), x.POS_P42)
	await capturer("x02_P42_fiche_D41_maintenance")
	vue(Vector3(14.9, 1.6, 2.5), x.POS_P43)
	await capturer("x03_P43_rapport_03h17_chaufferie")
	vue(Vector3(14.2, 1.6, 5.7), x.POS_P44)
	await capturer("x04_P44_note_du_Gardien_couloir")
	x.tapoter(false)
	vue(Vector3(10.8, 1.55, 8.9), x.POS_MANOMETRE)
	await capturer("x05_manometre_tres_probablement_normal")
	x.tamponner(false)
	await get_tree().create_timer(1.0).timeout
	x.tamponner(false)
	vue(Vector3(7.6, 1.45, 1.3), x.POS_TAMPON + Vector3(-0.15, -0.05, 0))
	await capturer("x06_tampon_maintenance_reportee_deux_fois")
	for k in 3:
		await get_tree().create_timer(1.0).timeout
		x.distribuer(false)
	vue(Vector3(1.3, 1.5, 6.7), x.POS_GANTS + Vector3(0, -0.2, 0))
	await capturer("x07_distributeur_et_trois_gants")


func _sous_sol_enigmes(a: SousSol) -> void:
	var e: EnigmesSousSol = a.enigmes
	# v34 : les rencontres restent immobiles et n'attaquent pas pendant ces vues.
	a.combat.fn_actif = func() -> bool: return false
	e.ouvrir_tiroir(true, false)
	vue(Vector3(3.2, 1.5, 5.6), Vector3(3.2, 0.55, 4.8))
	await capturer("t01_tiroir_de_service_et_cle", 40)
	Jeu.poser("s4_cle")
	vue(Vector3(7.9, 1.6, 5.3), Vector3(7.5, 1.1, 4.0))
	await capturer("t02_serrure_de_la_maintenance")
	e.ouvrir_maintenance(null, false)
	vue(Vector3(7.4, 1.6, 2.6), Vector3(6.6, 0.9, 0.6))
	await capturer("t03_banc_baton_module_et_passer")
	vue(Vector3(7.0, 1.6, 3.4), Vector3(8.7, 1.1, 2.3))
	await capturer("t04_mannequin")
	vue(Vector3(7.0, 1.6, 9.0), Vector3(6.1, 0.9, 9.4))
	await capturer("t05_module_cercle_dans_la_reserve")
	Jeu.poser("s4_m41")
	Jeu.poser("s4_m42")
	e.placer_module(0, Jeu.objets["M41"], false)
	vue(Vector3(13.0, 1.6, 11.0), Vector3(13.0, 1.4, 12.9))
	await capturer("t06_pupitre_des_pompes_un_module_pose")
	e.placer_module(1, Jeu.objets["M42"], false)
	e.valider_courant(false)
	vue(Vector3(14.6, 1.6, 1.6), Vector3(14.6, 1.6, 0.1))
	await capturer("t07_roues_de_la_chaufferie_et_plaque")
	e.valider_confinement(false)
	e.declencher_d41()
	await get_tree().create_timer(EnigmesSousSol.DELAI_D41 + 2.0).timeout
	vue(Vector3(20.6, 1.62, 3.6), Vector3(17.3, 1.1, 1.1))
	await capturer("t08_presence_d41_apres_la_barriere")
	e.fermer_ecran_refuge(true)
	await get_tree().create_timer(1.0).timeout
	vue(Vector3(20.0, 1.05, 1.9), Vector3(20.0, 0.7, 0.3))
	await capturer("t09_refuge_ecran_ferme_console")
	e.try_resolve("d41", "calmer")
	await get_tree().create_timer(2.0).timeout
	e.ouvrir_boitier(false)
	vue(Vector3(17.4, 1.6, 2.9), Vector3(16.1, 1.2, 2.6))
	await capturer("t10_boitier_ouvert_autorisation_l04")
	Jeu.poser("s4_a41")
	(Jeu.objets["A41"] as Objet).activer_objet(false)
	e.declencher_g41()
	vue(Vector3(19.5, 1.62, 8.6), Vector3(17.6, 1.3, 11.3))
	await capturer("t11_gardien_actif")
	vue(Vector3(20.6, 1.5, 8.85), Vector3(21.9, 1.45, 8.85))
	await capturer("t12_pupitre_de_contournement")
	e.try_resolve("g41", "contournement")
	e.ouvrir_sas(false)
	vue(Vector3(19.6, 1.62, 6.6), Vector3(22.6, 1.2, 6.2))
	await capturer("t13_lecteur_et_sas_ouvert")


## Les modèles animés des adversaires (v35, --chapitre=4 --adversaires) : m01 à m10, poses
## tirées de leurs animations. Une lampe d'appoint éclaire le modèle (aperçu seulement).
func _sous_sol_adversaires(a: SousSol) -> void:
	var e: EnigmesSousSol = a.enigmes
	a.combat.fn_actif = func() -> bool: return false
	var appoint := OmniLight3D.new()
	appoint.omni_range = 4.0
	appoint.light_energy = 1.6
	add_child(appoint)
	var poses_d41 := [["m01_d41_attente", "attente", 0.6], ["m02_d41_marche", "marche", 0.3], ["m03_d41_apparition", "apparition", 0.5],
		["m04_d41_anticipation", "anticipation", 1.2], ["m05_d41_attaque", "attaque", 0.18], ["m06_d41_neutralisee", "neutralise", 1.5]]
	var d := e.d41
	d.visible = true
	d.position = Vector3(18.4, 0, 2.0)
	d.rotation.y = atan2(-(19.6 - 18.4), -(3.3 - 2.0))
	appoint.global_position = Vector3(19.4, 2.0, 3.0)
	var m: ModeleAdversaire = e.modele_d41
	for p in poses_d41:
		if m != null:
			m.lecteur.play(p[1])
			m.lecteur.seek(p[2], true)
			m.lecteur.pause()
		e._signal_d41.visible = p[1] == "anticipation"
		vue(Vector3(19.6, 1.35, 3.3), Vector3(18.4, 1.0, 2.0), 60.0)
		await capturer(p[0], 30)
	e._signal_d41.visible = false
	d.visible = false
	var g: ModeleAdversaire = e.modele_g41
	appoint.global_position = EnigmesSousSol.POSITION_G41 + Vector3(1.2, 2.0, -1.0)
	var poses_g41 := [["m07_g41_veille", "veille", 0.5], ["m08_g41_preparation", "preparation", 1.5], ["m09_g41_attaque", "attaque", 0.15], ["m10_g41_neutralise", "neutralise", 1.5]]
	var cible := EnigmesSousSol.POSITION_G41
	e.g41.rotation.y = 0.0
	for p in poses_g41:
		if g != null:
			g.lecteur.play(p[1])
			g.lecteur.seek(p[2], true)
			g.lecteur.pause()
		vue(cible + Vector3(1.3, 1.45, -1.9), cible + Vector3(0, 1.0, 0), 60.0)
		await capturer(p[0], 30)
	appoint.queue_free()


## Le combat fictif du sous-sol (v34, --chapitre=4 --combat) : c01 à c04.
func _sous_sol_combat(a: SousSol) -> void:
	var e: EnigmesSousSol = a.enigmes
	a.combat.fn_actif = func() -> bool: return false
	e.ouvrir_tiroir(true, false)
	Jeu.poser("s4_cle")
	e.ouvrir_maintenance(null, false)
	Jeu.poser("s4_m41")
	Jeu.poser("s4_m42")
	e.placer_module(0, Jeu.objets["M41"], false)
	e.placer_module(1, Jeu.objets["M42"], false)
	e.valider_courant(false)
	e.valider_confinement(false)
	e.declencher_d41()
	await get_tree().create_timer(EnigmesSousSol.DELAI_D41 + 2.2).timeout
	var r: Rencontre = e.rencontre_d41
	r.set_physics_process(false)
	r.corps.position = Vector3(18.0, 0, 2.0)
	r.corps.rotation.y = atan2(-(18.9 - 18.0), -(3.3 - 2.0))
	r.fn_signal.call(true)
	vue(Vector3(18.9, 1.62, 3.3), Vector3(18.0, 1.3, 2.0))
	await capturer("c01_presence_anticipation_signal_ambre", 40)
	r.fn_signal.call(false)
	# Le refuge s'ouvre au sud : la présence attend devant, sans y entrer.
	r.corps.position = Vector3(19.7, 0, 3.1)
	r.corps.rotation.y = atan2(-(20.0 - 19.7), -(0.9 - 3.1))
	vue(Vector3(20.0, 1.05, 0.9), Vector3(19.7, 1.0, 3.1))
	await capturer("c02_depuis_le_refuge_la_presence_reste_dehors")
	e.try_resolve("d41", "combat")
	await get_tree().create_timer(2.0).timeout
	e.ouvrir_boitier(false)
	Jeu.poser("s4_a41")
	(Jeu.objets["A41"] as Objet).activer_objet(false)
	e.declencher_g41()
	await get_tree().create_timer(EnigmesSousSol.DELAI_G41 + 0.5).timeout
	if e.rencontre_g41 != null:
		e.rencontre_g41.fn_signal.call(true)
	vue(Vector3(19.5, 1.62, 8.6), Vector3(17.6, 1.3, 11.3))
	await capturer("c03_gardien_prepare_une_attaque")
	principal.interface.visible = true
	principal.call("_ecran_defaite")
	await get_tree().create_timer(1.0).timeout
	await capturer("c04_ecran_de_defaite")


## Les archives interdites (avec --chapitre=3) : images v01 à v12, le plan vu de dessus, puis les
## énigmes g01 à g20 (--enigmes : les énigmes seules).
func _archives() -> void:
	var a: Archives = principal.archives
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	Jeu.chapitre_ouvert = 3
	Jeu.chapitre = 3
	Jeu.recommencer_chapitre()
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	if OS.get_cmdline_user_args().has("--enigmes"):
		await _enigmes_archives(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--extras"):
		await _extras_archives(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--audit7"):
		await _audit7_archives(a)
		print("captures terminées")
		return
	vue(Vector3(20.6, 1.62, 7.2), Vector3(24.0, 1.4, 7.2))
	await capturer("v01_arrivee_dans_le_sas", 40)
	vue(Vector3(21.3, 1.62, 7.5), Vector3(19.7, 1.1, 7.1))
	await capturer("v02_grille_retour_par_le_menu")
	vue(Vector3(22.2, 1.62, 7.2), Vector3(35.8, 1.3, 7.2))
	await capturer("v03_couloir_des_archives")
	vue(Vector3(24.5, 1.62, 5.5), Vector3(24.3, 0.9, 1.6))
	await capturer("v04_reception")
	vue(Vector3(26.2, 1.62, 3.2), Vector3(23.2, 0.8, 1.8))
	await capturer("v05_reception_imprimante")
	vue(Vector3(29.0, 1.62, 5.6), Vector3(29.0, 1.0, 1.6))
	await capturer("v06_salle_des_dossiers")
	vue(Vector3(30.4, 1.62, 5.4), Vector3(28.6, 0.8, 4.2))
	await capturer("v07_table_de_comparaison")
	vue(Vector3(34.6, 1.62, 5.4), Vector3(32.4, 1.0, 2.2))
	await capturer("v08_administration")
	vue(Vector3(24.8, 1.62, 9.0), Vector3(25.4, 0.8, 12.2))
	await capturer("v09_salle_audio")
	vue(Vector3(31.2, 1.62, 9.9), Vector3(28.0, 0.9, 11.4))
	await capturer("v10_consultation")
	vue(Vector3(32.0, 1.62, 7.0), Vector3(33.6, 1.4, 8.5))
	await capturer("v11_porte_du_vestibule")
	vue(Vector3(33.8, 1.62, 9.3), Vector3(33.8, 1.4, 12.9))
	await capturer("v12_vestibule_niveau_moins_1")
	# Plan vu de dessus : plafonds cachés, lumière uniforme.
	for n in a.get_children():
		if n is MeshInstance3D and String(n.name).begins_with("Decor_") and (n as MeshInstance3D).material_override == Fab.m_plafond():
			(n as MeshInstance3D).visible = false
	var soleil := DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-90, 0, 0)
	soleil.light_energy = 1.2
	add_child(soleil)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 12.5
	cam.global_position = Vector3(27.8, 12.0, 7.15)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	await capturer("v13_plan_vu_de_dessus")
	for n in a.get_children():
		if n is MeshInstance3D:
			(n as MeshInstance3D).visible = true
	soleil.queue_free()
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	await _extras_archives(a)
	await _enigmes_archives(a)
	print("captures terminées")


## Accessoires faits avec Blender (v57), vus de près : --chapitre=2 --decor.
func _decor_aile() -> void:
	vue(Vector3(18.6, 1.62, 7.2), Vector3(12.0, 1.0, 7.4))
	await capturer("d01_couloir_vers_l_entree", 40)
	vue(Vector3(12.2, 1.62, 6.6), Vector3(10.0, 0.6, 7.4))
	await capturer("d02_dalle_tombee")
	vue(Vector3(14.2, 1.5, 7.0), Vector3(16.5, 0.6, 8.0))
	await capturer("d03_fauteuil_roulant")
	vue(Vector3(8.0, 1.62, 3.0), Vector3(10.6, 1.0, 4.6))
	await capturer("d04_poste_tableau_chariot")
	vue(Vector3(14.3, 1.62, 2.3), Vector3(11.6, 1.2, 4.6))
	await capturer("d05_chambre_16_rideau")
	vue(Vector3(8.6, 1.62, 9.3), Vector3(6.0, 0.9, 12.0))
	await capturer("d06_sanitaires_cabines")
	vue(Vector3(11.4, 1.62, 9.0), Vector3(11.2, 0.4, 11.2))
	await capturer("d07_chambre_18")
	vue(Vector3(16.2, 1.62, 4.8), Vector3(18.5, 1.2, 4.0))
	await capturer("d08_local_technique")


func _aile() -> void:
	var a: Aile = principal.aile
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	Jeu.chapitre_ouvert = 2
	Jeu.chapitre = 2
	Jeu.recommencer_chapitre()
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	if OS.get_cmdline_user_args().has("--enigmes"):
		a.ouvrir_porte_laterale(false)
		await _enigmes(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--gestes"):
		a.ouvrir_porte_laterale(false)
		await _gestes(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--extras"):
		a.ouvrir_porte_laterale(false)
		await _extras(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--audit7"):
		a.ouvrir_porte_laterale(false)
		await _audit7_aile(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--decor"):
		a.ouvrir_porte_laterale(false)
		await _decor_aile()
		print("captures terminées")
		return
	vue(Vector3(2.8, 1.62, 6.6), Vector3(4.0, 1.4, 7.2))
	await capturer("a01_arrivee_porte_laterale", 40)
	vue(Vector3(2.8, 1.62, 7.6), Vector3(2.8, 1.3, 4.9))
	await capturer("a02_porte_de_la_chambre_17")
	vue(Vector3(2.8, 1.62, 5.6), Vector3(2.8, 1.5, 8.6))
	await capturer("a03_sortie_condamnee")
	a.signaler_porte_laterale(false)
	vue(Vector3(2.2, 1.62, 6.2), Vector3(4.0, 1.5, 7.2))
	await capturer("a04_voyant_vert")
	a.ouvrir_porte_laterale(true)
	await get_tree().create_timer(a.DUREE_PORTE + 0.4).timeout
	vue(Vector3(2.3, 1.62, 7.2), Vector3(6.0, 1.4, 7.2))
	await capturer("a05_porte_laterale_ouverte")
	vue(Vector3(4.6, 1.62, 7.2), Vector3(19.6, 1.3, 7.2))
	await capturer("a06_couloir_principal")
	vue(Vector3(8.6, 1.62, 7.9), Vector3(8.6, 1.2, 3.0))
	await capturer("a07_poste_des_infirmiers")
	vue(Vector3(10.4, 1.62, 5.3), Vector3(7.2, 0.9, 2.6))
	await capturer("a08_poste_bureau")
	vue(Vector3(14.4, 1.62, 5.2), Vector3(11.8, 0.7, 2.4))
	await capturer("a09_chambre_16")
	vue(Vector3(15.6, 1.62, 7.6), Vector3(17.3, 1.4, 5.9))
	await capturer("a10_local_technique_verrouille")
	vue(Vector3(5.6, 1.62, 9.2), Vector3(9.3, 0.9, 10.6))
	await capturer("a11_sanitaires")
	vue(Vector3(10.0, 1.62, 9.1), Vector3(12.6, 0.7, 11.8))
	await capturer("a12_chambre_18")
	vue(Vector3(15.4, 1.62, 6.6), Vector3(16.6, 1.4, 8.5))
	await capturer("a13_portes_condamnees")
	vue(Vector3(17.2, 1.62, 7.2), Vector3(19.7, 1.4, 7.2))
	await capturer("a14_grille_des_archives")
	await _extras(a)
	await _gestes(a)
	await _enigmes(a)
	# Plan vu de dessus : plafonds cachés, lumière uniforme.
	for n in a.get_children():
		if n is MeshInstance3D and String(n.name).begins_with("Decor_") and (n as MeshInstance3D).material_override == Fab.m_plafond():
			(n as MeshInstance3D).visible = false
	var soleil := DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-90, 0, 0)
	soleil.light_energy = 1.2
	add_child(soleil)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 13.5
	cam.global_position = Vector3(11.6, 12.0, 7.2)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	await capturer("a15_plan_vu_de_dessus")
	print("captures terminées")


## Audit n°7 (v30), avec --audit7 : la salle de consultation vue du même endroit avant, pendant
## et après la bascule ; les objets rappelés à hauteur de main (z01 à z06).
func _audit7_archives(a: Archives) -> void:
	var e: EnigmesArchives = a.enigmes
	var n := 10
	for d in ["a3_ticket", "a3_catalogue", "a3_d31", "a3_d32", "a3_d33", "a3_comparaison", "a3_rapport", "a3_cassette", "a3_bande_lue"]:
		Jeu.poser(d)
	e.valider_catalogue(false)
	for k in 3:
		e.ouvrir_casier(k, false)
	# Dossier S-17 rappelé : sur la table de comparaison, devant son support.
	var d32: Objet = Jeu.objets.get("D32")
	d32.recuperer()
	vue(Vector3(29.6, 1.5, 5.4), Vector3(29.0, 0.8, 4.4), 55.0)
	await capturer("z01_dossier_rappele_sur_la_table", n)
	for k in 3:
		e.placer_dossier(k, Jeu.objets.get(EnigmesArchives.DOSSIERS[k]), false)
	e.valider_comparaison(false)
	e.valider_consultation(false)
	vue(Vector3(31.2, 1.62, 9.2), Vector3(28.6, 1.0, 12.0))
	await capturer("z02_consultation_apres", n)
	e.basculer_phase()
	await get_tree().create_timer(EnigmesArchives.DUREE_PHASE * 0.4).timeout
	await capturer("z03_consultation_pendant_la_bascule", 1)
	await get_tree().create_timer(EnigmesArchives.DUREE_PHASE).timeout
	await capturer("z04_consultation_avant", n)
	e.editer_trace(false)
	Jeu.poser("a3_trace_prise")
	e.inserer_trace(null, false)
	e.retirer_trace()
	await get_tree().process_frame
	vue(Vector3(33.0, 1.5, 4.6), Vector3(33.7, 0.75, 3.3), 55.0)
	await capturer("z05_trace_reprise_sur_le_bureau", n)
	Jeu.poser("a3_armoire")
	e.ouvrir_armoire(false)
	var b31: Objet = Jeu.objets.get("B31")
	b31.recuperer()
	await get_tree().process_frame
	await capturer("z06_badge_rappele_sur_le_bureau", n)


## Audit n°7 (v30), avec --audit7 dans l'aile : casier et boîte refermés après ouverture (z07, z08).
func _audit7_aile(a: Aile) -> void:
	var e: EnigmesAile = a.enigmes
	var n := 10
	e.ouvrir_casier(null, false)
	e.basculer_casier(false, false)
	var porte: Transform3D = (e.portes_casiers[0] as Node3D).global_transform
	var dehors := -porte.basis.x.normalized()
	var cible := porte.origin + Vector3(0, 1.0, 0) + porte.basis.z * 0.3
	vue(cible + dehors * 1.5 + Vector3(0, 0.5, 0) + porte.basis.z * 0.4, cible, 60.0)
	await capturer("z07_casier_2_referme_deverrouille", n)
	e.cadrans = EnigmesAile.COMBINAISON.duplicate()
	for i in 3:
		e._montrer_cadran(i)
	e.ouvrir_boite(false)
	e.basculer_couvercle(false, false)
	vue(Vector3(11.75, 1.2, 11.75), Vector3(11.5, 0.9, 12.4), 50.0)
	await capturer("z08_couvercle_rabattu_boite_deverrouillee", n)


## Le carnet d'enquête global (v36, --chapitre=4 --carnet) : n01 à n03. Notes d'exemple (pas
## celles du jeu), rangées dans les blocs des chapitres comme une vraie partie.
func _carnet_global(ui: CanvasLayer) -> void:
	var note := func(id: String, titre: String) -> Dictionary: return {"id": id, "titre": titre, "texte": "Exemple pour l'aperçu."}
	Jeu.blocs[1] = {"schema_version": 1, "flags": {"porte_deverrouillee": true, "porte_ouverte": true, "chapitre_2": true},
		"notes": [note.call("N01", "Dossier d'admission (exemple)"), note.call("L01", "Lettre sous l'oreiller (exemple)")],
		"optional_evidence": ["N01"], "bilan": {"duree": 1420.0, "aides": 2, "preuves": 1, "betises": 3}}
	Jeu.blocs[2] = {"schema_version": 1, "flags": {"module_1": true, "module_2": true, "module_3": true, "courant": true, "liaison": true, "grille_ouverte": true, "chapitre_3": true},
		"notes": [note.call("N23", "Registre de l'aile (exemple)"), note.call("P22", "Preuve de l'aile (exemple)")],
		"optional_evidence": ["P22"], "bilan": {"duree": 1880.0, "aides": 0, "preuves": 1, "betises": 1}}
	var f3 := {}
	for k in Jeu.CHAINE_FIN_ARCHIVES:
		f3[k] = true
	Jeu.blocs[3] = {"schema_version": 1, "flags": f3, "notes": [note.call("N31", "Catalogue des archives (exemple)")],
		"bilan": {"duree": 2210.0, "aides": 1, "preuves": 0, "betises": 0}}
	Jeu.ajouter_note("N41", "Note du sous-sol (exemple)", "Exemple pour l'aperçu.")
	ui.visible = true
	ui.ouvrir_menu("carnet")
	ui.menu.changer_page("enquete")
	ui._remplir_menu()
	await capturer("n01_carnet_enquete_tous")
	ui.menu.filtre_enquete = 1
	ui._remplir_menu()
	await capturer("n02_carnet_enquete_chambre17")
	ui.menu.filtre_enquete = 3
	ui._remplir_menu()
	await capturer("n03_carnet_enquete_archives")
	ui.fermer_menu()


## Éclairage par zone (v37, --chapitre=4 --eclairage) : l1 à l12, toujours des mêmes points de
## vue, pour comparer avant / après ; courant coupé, puis rétabli (pompes et chaufferie).
func _sous_sol_eclairage(a: SousSol) -> void:
	a.ouvrir_porte("maintenance", false)
	a.ouvrir_porte("barriere", false)
	var vues := [
		["l01_entree", Vector3(3.6, 1.62, 7.4), Vector3(0.6, 1.2, 5.0)],
		["l02_couloir_sur", Vector3(4.6, 1.62, 6.0), Vector3(16.0, 1.3, 6.0)],
		["l03_maintenance", Vector3(6.9, 1.62, 3.5), Vector3(9.0, 1.1, 1.6)],
		["l04_chaufferie_sans_courant", Vector3(14.6, 1.62, 3.5), Vector3(11.4, 1.1, 0.9)],
		["l05_pompes_sans_courant", Vector3(13.0, 1.62, 7.4), Vector3(13.0, 0.9, 12.4)],
	]
	for v in vues:
		vue(v[1], v[2])
		await capturer(v[0])
	a.enigmes.valider_courant(false)
	await get_tree().create_timer(3.0).timeout
	var apres := [
		["l06_chaufferie_courant", Vector3(14.6, 1.62, 3.5), Vector3(11.4, 1.1, 0.9)],
		["l07_pompes_courant", Vector3(13.0, 1.62, 7.4), Vector3(13.0, 0.9, 12.4)],
		["l08_couloir_du_confinement", Vector3(14.6, 1.62, 6.0), Vector3(21.8, 1.3, 6.0)],
		["l09_confinement_et_refuge", Vector3(19.0, 1.62, 4.6), Vector3(19.4, 1.0, 0.8)],
		["l10_refuge_assis", Vector3(20.0, 1.0, 2.3), Vector3(20.0, 0.8, 0.2)],
		["l11_monte_charge", Vector3(19.0, 1.62, 7.4), Vector3(18.6, 1.0, 12.6)],
		["l12_sas_du_laboratoire", Vector3(20.6, 1.62, 6.0), Vector3(22.0, 1.3, 6.6)],
	]
	for v in apres:
		vue(v[1], v[2])
		await capturer(v[0])


## Le laboratoire L-04 (avec --chapitre=5, v39) : images k01 à k12 des neuf lieux, puis le plan
## vu de dessus. La porte blindée est ouverte comme après l'annonce du sas.
func _laboratoire() -> void:
	var a: Laboratoire = principal.laboratoire
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	Jeu.chapitre_ouvert = 5
	Jeu.chapitre = 5
	Jeu.recommencer_chapitre()
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	if OS.get_cmdline_user_args().has("--combat"):
		await _laboratoire_combat(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--enigmes"):
		await _laboratoire_enigmes(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--fin"):
		await _laboratoire_fin()
		print("captures terminées")
		return
	a.regler_blindee(false, false)
	vue(Vector3(23.0, 1.62, 6.0), Vector3(27.0, 1.3, 6.0))
	await capturer("k01_sas_porte_blindee_fermee", 40)
	a.regler_blindee(true, false)
	vue(Vector3(23.0, 1.62, 6.6), Vector3(30.0, 1.3, 6.0))
	await capturer("k02_sas_porte_blindee_ouverte")
	vue(Vector3(25.2, 1.62, 6.6), Vector3(22.2, 1.2, 5.6))
	await capturer("k03_sas_porte_du_sous_sol_condamnee")
	vue(Vector3(27.0, 1.62, 6.0), Vector3(43.8, 1.3, 6.0))
	await capturer("k04_couloir_sur_portes_fermees")
	# Les salles fermées (L5-13) sont ouvertes pour la visite des images.
	for nom in ["reference", "originaux", "essai", "noyau"]:
		a.ouvrir_porte(nom, false)
	vue(Vector3(29.0, 1.62, 4.6), Vector3(29.0, 1.0, 0.6))
	await capturer("k05_accueil_transferts")
	vue(Vector3(35.0, 1.62, 4.6), Vector3(35.0, 1.0, 0.6))
	await capturer("k06_salle_de_reference")
	vue(Vector3(41.0, 1.62, 4.6), Vector3(41.0, 1.0, 0.6))
	await capturer("k07_salle_des_originaux")
	vue(Vector3(29.0, 1.62, 7.4), Vector3(29.0, 1.0, 12.6))
	await capturer("k08_preparation")
	vue(Vector3(37.2, 1.62, 12.3), Vector3(33.4, 1.0, 9.2))
	await capturer("k09_chambre_d_essai_et_refuge")
	vue(Vector3(39.0, 1.62, 9.0), Vector3(42.6, 1.0, 10.0))
	await capturer("k10_noyau_et_refuge")
	vue(Vector3(42.6, 1.62, 6.0), Vector3(44.2, 1.3, 6.0))
	await capturer("k11_sortie_verrouillee_L51")
	# Le sas de sortie, vu à travers son mur : on ouvre la porte le temps de l'image seulement.
	a.ouvrir_porte("sortie", false)
	vue(Vector3(44.6, 1.62, 6.0), Vector3(47.9, 1.3, 6.0))
	await capturer("k12_sas_de_sortie_porte_de_service")
	# Plan vu de dessus : plafonds cachés, lumière uniforme.
	for n in a.get_children():
		if n is MeshInstance3D and String(n.name).begins_with("Decor_") and (n as MeshInstance3D).material_override == Fab.m_plafond():
			(n as MeshInstance3D).visible = false
	var soleil := DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-90, 0, 0)
	soleil.light_energy = 1.2
	add_child(soleil)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 15.0
	cam.global_position = Vector3(35.0, 12.0, 6.5)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	await capturer("k13_plan_vu_de_dessus")
	soleil.queue_free()
	print("captures terminées")


## Fin du chapitre 5 (v46, --chapitre=5 --fin) : g01 l'écran de fin avec le bouton Continuer vers
## le chapitre 6, g02 l'écran qui le présente (L6-08).
func _laboratoire_fin() -> void:
	var ui: CanvasLayer = principal.interface
	cam.current = false
	ui.visible = true
	for k in Jeu.CHAINE_FIN_LABO:
		Jeu.drapeaux[k] = true
	Jeu.duree_jeu = 1730.0
	Jeu.figer_bilan()
	principal._ecran_fin_laboratoire()
	await get_tree().create_timer(2.6).timeout
	await capturer("g01_fin_du_chapitre_5_continuer")
	principal._proposer_sortie()
	await get_tree().create_timer(0.5).timeout
	await capturer("g02_presentation_du_chapitre_6")


## La sortie de service (avec --chapitre=6, v46) : f01 à f14 des dix lieux, puis le plan vu de
## dessus. Les portes fermées (L6-12) sont d'abord montrées fermées, puis ouvertes le temps des
## images seulement.
func _sortie() -> void:
	var a: SortieService = principal.sortie
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	Jeu.chapitre_ouvert = 6
	Jeu.chapitre = 6
	Jeu.recommencer_chapitre()
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	if OS.get_cmdline_user_args().has("--enigmes"):
		await _sortie_enigmes(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--combat"):
		await _sortie_combat(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--finitions"):
		await _sortie_finitions(a)
		print("captures terminées")
		return
	vue(Vector3(44.6, 1.62, 6.6), Vector3(48.0, 1.3, 6.0))
	await capturer("f01_sas_porte_de_service_fermee", 40)
	a.ouvrir_service(false)
	vue(Vector3(44.6, 1.62, 6.0), Vector3(56.0, 1.3, 6.0))
	await capturer("f02_sas_porte_de_service_ouverte")
	vue(Vector3(47.4, 1.62, 6.6), Vector3(44.2, 1.2, 5.6))
	await capturer("f03_sas_porte_du_laboratoire_condamnee")
	vue(Vector3(48.6, 1.62, 6.6), Vector3(65.8, 1.3, 5.6))
	await capturer("f04_galerie_portes_fermees")
	vue(Vector3(53.3, 1.62, 3.5), Vector3(49.6, 1.1, 0.8))
	await capturer("f05_poste_de_securite")
	vue(Vector3(58.9, 1.62, 3.5), Vector3(55.6, 1.3, 0.4))
	await capturer("f06_orientation")
	vue(Vector3(53.5, 1.62, 9.4), Vector3(49.4, 1.0, 12.2))
	await capturer("f07_vestiaire")
	for nom in ["controle", "liaison", "atelier", "hall", "cour"]:
		a.ouvrir_porte(nom, false)
	vue(Vector3(63.0, 1.62, 4.6), Vector3(63.0, 1.2, 0.2))
	await capturer("f08_controle")
	vue(Vector3(57.0, 1.62, 7.4), Vector3(57.0, 0.9, 12.6))
	await capturer("f09_liaison")
	vue(Vector3(65.5, 1.62, 12.5), Vector3(61.2, 0.9, 9.3))
	await capturer("f10_atelier_refuge_et_quai")
	vue(Vector3(63.0, 1.62, 9.0), Vector3(66.0, 1.2, 10.5))
	await capturer("f11_atelier_porte_de_la_cour")
	vue(Vector3(66.6, 1.62, 6.0), Vector3(71.9, 1.4, 6.0))
	await capturer("f12_faux_hall_vitrage")
	vue(Vector3(71.2, 1.62, 7.4), Vector3(66.2, 1.4, 4.6))
	await capturer("f13_faux_hall_vers_la_galerie")
	vue(Vector3(66.6, 1.62, 10.5), Vector3(71.9, 1.6, 11.0))
	await capturer("f14_sas_de_la_cour_perimetre")
	for n in a.get_children():
		if n is MeshInstance3D and String(n.name).begins_with("Decor_") and (n as MeshInstance3D).material_override == Fab.m_plafond():
			(n as MeshInstance3D).visible = false
	var soleil := DirectionalLight3D.new()
	soleil.rotation_degrees = Vector3(-90, 0, 0)
	soleil.light_energy = 1.2
	add_child(soleil)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 16.5
	cam.global_position = Vector3(58.0, 12.0, 6.5)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	await capturer("f15_plan_vu_de_dessus")
	soleil.queue_free()
	print("captures terminées")


## Au-delà du périmètre (--chapitre=10) : r01 à r60, tous les passages ouverts.
func _perimetre() -> void:
	var a: Perimetre = principal.perimetre
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	for nom in a.bloqueurs:
		a.ouvrir_porte(nom, false)
	# Des énigmes en cours, comme on les voit en jouant.
	var e := a.enigmes
	e.sortie = 1
	e.chemin = [4, 7, 2]
	e.vannes = [1, 0, 1, 1, 0]
	e.voies = [["LAIT", "CHARBON"], ["VIDE"], ["COURRIER"], []]
	e.voie = 0
	e.minutes = 397
	e.cap = 5
	e.reperes = [9, -1, -1]
	e.ordre = ["PROJECTEUR", "LAMPE"]
	e.placer("E78_1", e.pieces["E78_REINETTE"], false)
	e._poser_courrier("transmettre")
	e._montrer()
	var vues := [
		["r01_sas_vers_dehors", Vector3(231.6, 1.62, 14.5), Vector3(240.0, 1.6, 14.5)],
		["r02_quai", Vector3(236.8, 1.62, 13.0), Vector3(246.0, 1.3, 16.0)],
		["r03_quai_facade", Vector3(247.2, 1.62, 11.0), Vector3(236.0, 3.4, 16.0)],
		["r04_carrefour", Vector3(249.0, 1.62, 15.5), Vector3(262.0, 1.6, 13.6)],
		["r05_plan", Vector3(251.6, 1.62, 11.0), Vector3(251.6, 1.4, 9.0)],
		["r06_bois_entree", Vector3(256.0, 1.62, 7.0), Vector3(256.0, 1.8, -8.0)],
		["r07_bois", Vector3(263.6, 1.62, -4.6), Vector3(252.0, 1.8, 0.0)],
		["r08_etang", Vector3(269.4, 1.62, -4.0), Vector3(280.0, 0.9, -3.6)],
		["r09_etang_plateforme", Vector3(278.2, 1.62, -3.0), Vector3(273.0, 0.2, 3.0)],
		["r10_etang_vers_le_verger", Vector3(278.0, 1.62, -1.0), Vector3(278.0, 1.5, 8.0)],
		["r11_voie", Vector3(255.6, 1.62, 22.4), Vector3(261.0, 1.0, 32.0)],
		["r12_wagon", Vector3(259.6, 1.62, 26.6), Vector3(253.0, 1.6, 31.0)],
		["r13_halte", Vector3(269.0, 1.62, 26.0), Vector3(280.0, 1.6, 26.6)],
		["r14_halte_batiment", Vector3(279.4, 1.62, 29.6), Vector3(273.0, 1.9, 23.0)],
		["r15_tranchee", Vector3(277.6, 1.62, 29.6), Vector3(290.0, -0.4, 33.0)],
		["r16_verger", Vector3(269.4, 1.62, 15.4), Vector3(282.0, 1.4, 13.0)],
		["r17_verger_ruches", Vector3(274.4, 1.62, 13.8), Vector3(268.8, 1.0, 9.0)],
		["r18_belvedere", Vector3(289.2, 1.62, 14.0), Vector3(301.0, 1.4, 16.0)],
		["r19_belvedere_village", Vector3(295.6, 1.62, 16.8), Vector3(312.0, 0.6, 44.0)],
		["r20_belvedere_asile", Vector3(300.6, 1.62, 13.4), Vector3(280.0, 3.4, 14.0)],
		["r21_barriere", Vector3(303.0, 1.62, 15.6), Vector3(314.0, 1.5, 12.8)],
		["r22_route", Vector3(315.0, 1.62, 16.4), Vector3(326.0, 1.4, 13.6)],
		["r23_abribus_dehors", Vector3(325.4, 1.62, 14.5), Vector3(314.0, 1.6, 14.0)],
		["r24_soleil", Vector3(320.0, 1.62, 18.0), Vector3(340.0, 2.6, 12.0)],
		["r33_bottes", Vector3(239.4, 1.6, 10.2), Vector3(239.4, 0.95, 8.4)],
		["r34_lanternes", Vector3(245.5, 1.6, 10.2), Vector3(245.5, 1.2, 8.4)],
		["r35_depart_des_balises", Vector3(258.2, 1.62, 2.6), Vector3(260.2, 1.7, 4.4)],
		["r36_balise_croix", Vector3(251.6, 1.62, 3.6), Vector3(250.4, 1.8, 5.2)],
		["r37_panneau_noye", Vector3(279.4, 1.62, -3.9), Vector3(281.9, -0.5, -3.9)],
		["r38_feuille_du_wagon", Vector3(253.6, 1.62, 28.2), Vector3(253.2, 1.6, 29.8)],
		["r39_feuille_du_heurtoir", Vector3(263.4, 1.62, 30.4), Vector3(265.2, 1.3, 31.0)],
		["r40_affiche_de_la_halte", Vector3(275.0, 1.62, 25.7), Vector3(274.9, 1.6, 24.0)],
		["r41_plaque_de_l_horloge", Vector3(282.0, 1.62, 27.7), Vector3(282.0, 1.8, 29.4)],
		["r42_pommier_etiquete", Vector3(273.4, 1.62, 13.0), Vector3(271.8, 1.2, 12.1)],
		["r43_cinquieme_pommier", Vector3(273.8, 1.62, 17.6), Vector3(272.5, 1.4, 18.5)],
		["r44_feuille_de_la_guerite", Vector3(304.9, 1.62, 12.8), Vector3(304.9, 1.6, 11.0)],
		["r45_plaque_du_projecteur", Vector3(303.4, 1.62, 18.4), Vector3(303.0, 1.5, 20.0)],
		["r46_sous_le_banc", Vector3(324.4, 1.5, 15.2), Vector3(326.2, 0.2, 15.5)],
		["r47_table_d_orientation", Vector3(294.4, 1.7, 17.9), Vector3(294.4, 0.8, 19.3)],
	]
	# Chaque poste, vu par le joueur debout devant.
	for id in EnigmesPerimetre.ETAPES:
		var r := EnigmesPerimetre.repere(id)
		vues.append(["r%d_poste_%s" % [int(id.right(2)) - 48, id], r * Vector3(0, 1.62, 1.1), r * Vector3(0, 1.42, -0.16)])
	var lv := EnigmesPerimetre.repere("E79")
	for c in [["r48_oculaire_ouest", 9], ["r49_oculaire_est", 3], ["r50_oculaire_village", 5]]:
		vues.append([c[0], lv * Vector3(-0.47, 1.5, 0.75), lv * Vector3(-0.47, 1.42, -0.16), c[1]])
	# Ce qui est facultatif (v79).
	vues.append_array([
		["r51_carte_corrigee", Vector3(253.7, 1.6, 9.5), Vector3(252.5, 1.25, 9.0)],
		["r52_boite_a_biscuits", Vector3(254.5, 1.55, -4.2), Vector3(254.0, 0.45, -5.4)],
		["r53_compte_des_billets", Vector3(277.2, 1.6, 27.1), Vector3(276.9, 1.4, 28.3)],
		["r54_cahier_du_belvedere", Vector3(294.0, 1.6, 18.2), Vector3(294.0, 0.9, 19.0)],
		["r55_cailloux", Vector3(269.7, 1.55, 0.9), Vector3(270.9, 0.8, 0.5)],
		["r56_guichet", Vector3(272.4, 1.6, 25.5), Vector3(272.2, 1.3, 24.0)],
		["r57_ruche", Vector3(270.3, 1.55, 10.5), Vector3(270.2, 0.75, 9.1)],
		["r58_interphone", Vector3(306.1, 1.6, 12.6), Vector3(305.94, 1.4, 11.3)],
		# Le courrier du quai (campagne, v80).
		["r59_courrier", Vector3(237.4, 1.6, 12.9), Vector3(236.13, 1.36, 12.5)],
		["r60_courrier_depuis_le_quai", Vector3(243.0, 1.62, 16.5), Vector3(236.2, 1.5, 13.4)],
	])
	for v in vues:
		vue(v[1], v[2], 75.0)
		if v.size() > 3:
			e.cap = v[3]
			e._montrer()
		await capturer(v[0], 12)
	print("captures terminées")


## Le centre de contrôle (--chapitre=9) : q01 à q35, toutes portes ouvertes.
func _controle() -> void:
	var a: CentreControle = principal.controle
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	for nom in a.bloqueurs:
		a.ouvrir_porte(nom, false)
	# Des énigmes en cours, comme on les voit en jouant.
	var e := a.enigmes
	for c in [["E65_1", "E65_FILS"], ["E65_2", "E65_VOIX"], ["E67_1", "E67_C"], ["E67_2", "E67_E"], ["E70_1", "E70_NEGATIF"]]:
		e.placer(c[0], e.pieces[c[1]], false)
	e.fils = [3, 0, -1, -1]
	e.ligne = 2
	e.negatif = [1, 1, 0]
	e.place = 1
	e.natures = [0, 1, 1, -1, -1, -1]
	e.gardee_c = 1
	e.choix = 1
	e._montrer()
	(e._textes["Mot"] as Label3D).text = e.texte_note("C94")
	var vues := [
		["q01_sas_vers_les_postes", Vector3(175.0, 1.62, 13.6), Vector3(182.0, 1.3, 14.6)],
		["q02_postes", Vector3(181.0, 1.62, 16.4), Vector3(190.0, 1.2, 12.0)],
		["q03_postes_planning", Vector3(183.0, 1.62, 14.4), Vector3(188.0, 1.3, 20.0)],
		["q04_relais", Vector3(189.6, 1.62, 7.6), Vector3(183.0, 1.1, 1.0)],
		["q05_vitre_vers_les_cabines", Vector3(189.6, 1.62, 1.6), Vector3(196.0, 1.4, 3.4)],
		["q06_cabines", Vector3(193.4, 1.62, 7.6), Vector3(201.0, 1.1, 0.0)],
		["q07_repos", Vector3(195.0, 1.62, 10.6), Vector3(195.0, 1.0, 19.0)],
		["q08_traces", Vector3(199.4, 1.62, 13.0), Vector3(207.0, 1.1, 15.0)],
		["q09_vitre_vers_la_decision", Vector3(207.4, 1.62, 11.6), Vector3(214.0, 1.4, 12.6)],
		["q10_incidents", Vector3(206.4, 1.62, 7.6), Vector3(212.0, 1.1, -0.6)],
		["q11_decision", Vector3(212.4, 1.62, 11.4), Vector3(218.0, 1.1, 18.6)],
		["q12_liaison", Vector3(223.4, 1.62, 16.0), Vector3(226.6, 1.2, 9.6)],
		["q13_dernier_sas", Vector3(232.4, 1.62, 13.0), Vector3(236.0, 1.3, 14.8)],
		["q15_plan_des_postes", Vector3(189.2, 1.55, 17.6), Vector3(189.4, 1.2, 19.8)],
		["q16_plaque_des_horloges", Vector3(184.6, 1.6, 11.0), Vector3(184.6, 1.6, 9.0)],
		["q17_regle_des_relais", Vector3(184.6, 1.6, 7.0), Vector3(183.6, 1.5, 9.0)],
		["q18_regle_sur_l_armoire", Vector3(186.5, 1.6, 1.4), Vector3(186.5, 1.4, -0.4)],
		["q19_documents", Vector3(210.0, 1.6, 2.7), Vector3(210.0, 1.0, 4.2)],
		["q20_mot_du_sas", Vector3(233.0, 1.6, 16.2), Vector3(233.0, 1.55, 18.0)],
	]
	# Chaque poste, vu par le joueur debout devant.
	for id in EnigmesControle.ETAPES:
		var r := EnigmesControle.repere(id)
		vues.append(["q%d_poste_%s" % [int(id.right(2)) - 44, id], r * Vector3(0, 1.62, 1.15), r * Vector3(0, 1.3, -0.24)])
	# Ce qui est facultatif (v75).
	a.extras.cafes = 2
	a.extras.montrer()
	vues.append_array([
		["q28_etiquette_de_bande", Vector3(199.8, 1.55, 7.3), Vector3(199.8, 1.15, 8.6)],
		["q29_crochet_vide", Vector3(196.3, 1.6, 11.9), Vector3(197.6, 1.35, 11.8)],
		["q30_papier_du_sechoir", Vector3(201.8, 1.5, 10.6), Vector3(201.7, 1.1, 9.4)],
		["q31_brouillon", Vector3(216.0, 1.6, 12.95), Vector3(216.0, 0.8, 13.8)],
		["q32_machine_a_cafe", Vector3(194.0, 1.5, 18.2), Vector3(192.6, 1.15, 18.4)],
		["q33_employe_du_mois", Vector3(193.4, 1.55, 16.6), Vector3(192.0, 1.5, 16.7)],
		["q34_plante", Vector3(196.5, 1.5, 17.9), Vector3(197.5, 0.7, 19.4)],
		["q35_micro", Vector3(225.8, 1.55, 17.9), Vector3(225.9, 1.0, 19.2)],
	])
	for v in vues:
		vue(v[1], v[2], 75.0)
		await capturer(v[0], 12)
	print("captures terminées")


## Le pavillon condamné (--chapitre=8) : p01 à p34, toutes portes ouvertes.
func _pavillon() -> void:
	var a: Pavillon = principal.pavillon
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	await get_tree().create_timer(1.0).timeout
	for nom in a.bloqueurs:
		a.ouvrir_porte(nom, false)
	# Des énigmes en cours, comme on les voit en jouant : quelques pièces posées, une scène projetée.
	var e := a.enigmes
	for c in [["E57_9H", "E57_CHANSON"], ["E58_3", "E58_TASSE"], ["E58_1", "E58_PELOTE"], ["E60_1", "E60_PERSONNE"], ["E62_VU", "E62_PAGE"]]:
		e.placer(c[0], e.pieces[c[1]], false)
	e.marque = 1
	e.ordre = [0, 2, -1, -1]
	e.choix = 1
	e.projeter(1)
	e.basculer_pause()
	for id in e.pieces:
		if not (e.pieces[id] as Objet).consomme:
			(e.pieces[id] as Objet).activer_objet(true)
	var vues := [
		["p01_reception", Vector3(145.0, 1.62, 17.6), Vector3(154.0, 1.2, 11.0)],
		["p02_programme_au_mur", Vector3(152.6, 1.62, 10.9), Vector3(152.6, 1.55, 9.1)],
		["p03_E57_programme", Vector3(150.2, 1.62, 12.4), Vector3(151.6, 1.2, 12.4)],
		["p04_activites", Vector3(147.0, 1.62, 8.2), Vector3(151.0, 1.0, 1.0)],
		["p05_E58_table_et_photo", Vector3(148.4, 1.75, 5.8), Vector3(148.4, 0.95, 3.2)],
		["p06_E58_feuille", Vector3(151.0, 1.62, 3.5), Vector3(151.0, 1.25, 2.0)],
		["p07_E59_album", Vector3(161.0, 1.62, 3.0), Vector3(161.0, 1.3, 1.2)],
		["p08_atelier_affiches", Vector3(150.0, 1.62, 25.6), Vector3(153.6, 1.4, 20.2)],
		["p09_E60_presse", Vector3(151.0, 1.62, 25.5), Vector3(151.0, 1.2, 27.0)],
		["p10_E61_projection", Vector3(161.0, 1.62, 25.9), Vector3(161.0, 1.5, 28.8)],
		["p11_E62_tableau", Vector3(163.0, 1.62, 11.6), Vector3(164.6, 1.2, 11.6)],
		["p12_E63_certification", Vector3(170.0, 1.62, 13.0), Vector3(170.0, 1.2, 11.4)],
		["p13_sas_cour", Vector3(143.2, 1.62, 16.6), Vector3(140.0, 1.2, 12.0)],
		["p14_reception_vers_les_casiers", Vector3(152.6, 1.62, 15.4), Vector3(146.4, 1.1, 19.0)],
		["p15_activites_chaises", Vector3(149.6, 1.62, 2.8), Vector3(153.8, 0.9, 8.0)],
		["p16_souvenirs_vitrine", Vector3(158.2, 1.62, 5.4), Vector3(165.4, 1.0, 4.0)],
		["p17_atelier_presse", Vector3(150.6, 1.62, 22.2), Vector3(147.0, 0.9, 26.4)],
		["p18_observation", Vector3(164.6, 1.62, 21.4), Vector3(159.6, 1.2, 28.6)],
		["p19_salon", Vector3(164.6, 1.62, 18.6), Vector3(157.6, 1.0, 12.6)],
		["p24_plante", Vector3(146.2, 1.55, 10.6), Vector3(146.2, 1.2, 9.1)],
		["p25_distributeur", Vector3(145.2, 1.6, 11.9), Vector3(144.1, 1.3, 11.9)],
		["p26_registre", Vector3(155.45, 1.62, 11.95), Vector3(154.6, 1.07, 11.95)],
		["p27_etagere", Vector3(147.5, 1.5, 1.6), Vector3(146.6, 1.25, 1.6)],
		["p28_memoire", Vector3(153.4, 1.5, 5.3), Vector3(153.4, 0.8, 6.3)],
		["p29_porte_documents", Vector3(158.55, 1.6, 2.1), Vector3(158.55, 0.75, 1.4)],
		["p30_tiroir", Vector3(162.7, 1.45, 27.4), Vector3(162.0, 0.6, 27.6)],
		["p31_tampon", Vector3(168.0, 1.6, 16.6), Vector3(168.0, 0.78, 17.45)],
		["p32_mot_entree", Vector3(143.1, 1.6, 16.3), Vector3(143.9, 1.45, 16.3)],
		["p33_mot_sortie", Vector3(172.7, 1.6, 16.0), Vector3(173.9, 1.45, 15.6)],
		["p20_bureau", Vector3(172.9, 1.62, 13.4), Vector3(167.8, 0.9, 17.6)],
		["p21_sas_sortie", Vector3(175.0, 1.62, 16.6), Vector3(179.0, 1.2, 12.0)],
		["p22_seance_assis", Vector3(148.4, 1.15, 5.8), Vector3(148.4, 0.9, 3.2)],
		["p23_projection_assis", Vector3(161.0, 1.15, 25.9), Vector3(161.0, 1.5, 28.8)],
	]
	for v in vues:
		if v[0] == "p24_plante":
			# Les extras tels qu'on les laisse : tiroir ouvert, tickets, empreintes, brevet.
			principal.pavillon.extras.restaurer({"preuves": ["P81", "P84"], "betises": ["felicitations", "table", "tampon", "plante"], "tickets": 3, "marques": 3})
		if v[0] == "p32_mot_entree":
			principal.pavillon.faits.append("E63")
			principal.pavillon.enigmes.essayer_contexte("temoin")
		vue(v[1], v[2], 75.0)
		await capturer(v[0], 12)
	# L'écran de fin et son rapport figé.
	principal.pavillon.duree = 1873.0
	principal.pavillon.rapport = RapportPavillon.calculer(principal.pavillon)
	principal.pavillon.rapport.merge({"etapes": 7, "seuil": true, "lieux": 9, "aides": 3}, true)
	ui.visible = true
	principal._ecran_fin_visite()
	await capturer("p34_rapport", 90)
	print("captures terminées")


## La cour du silence (v52, --chapitre=7) : k01 à k20, les treize lieux. Les passages fermés
## (grilles, pavillon) ne s'ouvrent qu'en mode diagnostic, après les vues de la partie réelle.
func _cour() -> void:
	var a: CourSilence = principal.cour
	var ui: CanvasLayer = principal.interface
	ui.regler_fondu(0.0)
	ui.visible = false
	Jeu.chapitre_ouvert = 7
	Jeu.chapitre = 7
	Jeu.recommencer_chapitre()
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.near = 0.02
	cam.far = 400.0
	await get_tree().create_timer(1.0).timeout
	if OS.get_cmdline_user_args().has("--enigmes"):
		await _cour_enigmes(a)
		print("captures terminées")
		return
	if OS.get_cmdline_user_args().has("--combat"):
		await _cour_combat(a)
		print("captures terminées")
		return
	vue(Vector3(66.7, 1.62, 10.5), Vector3(72.0, 1.3, 11.0))
	await capturer("k01_sas_depart_porte_fermee_pupitre", 40)
	a.ouvrir_porte("service", false)
	vue(Vector3(68.0, 1.62, 10.5), Vector3(80.0, 1.4, 10.5))
	await capturer("k02_sas_porte_ouverte_vers_la_cour")
	vue(Vector3(71.0, 1.62, 10.0), Vector3(66.0, 1.3, 10.5))
	await capturer("k03_sas_porte_atelier_condamnee")
	vue(Vector3(74.5, 1.62, 12.4), Vector3(74.5, 1.5, 8.1))
	await capturer("k04_porche_panneau_N71")
	vue(Vector3(76.6, 1.62, 10.5), Vector3(90.0, 2.0, 12.0))
	await capturer("k05_allee_arrivee_vers_le_parvis")
	vue(Vector3(83.5, 1.62, 13.5), Vector3(86.5, 1.4, 12.0))
	await capturer("k06_parvis_plan_N72")
	vue(Vector3(84.0, 1.7, 16.0), Vector3(110.0, 1.6, 14.5))
	await capturer("k07_parvis_fontaine_vers_le_jardin")
	vue(Vector3(103.5, 1.62, 13.0), Vector3(110.0, 1.2, 14.0))
	await capturer("k08_coffret_et_grille_du_jardin")
	vue(Vector3(85.0, 1.62, 18.0), Vector3(82.0, 1.4, 21.0))
	await capturer("k09_portail_principal_condamne")
	vue(Vector3(84.0, 1.62, 2.0), Vector3(110.0, 1.4, 2.0))
	await capturer("k10_allee_nord")
	vue(Vector3(93.5, 1.62, -0.6), Vector3(93.5, 1.2, -7.0))
	await capturer("k11_serre")
	vue(Vector3(106.0, 1.62, -0.6), Vector3(106.0, 1.2, -7.0))
	await capturer("k12_kiosque_de_secours")
	vue(Vector3(84.0, 1.62, 27.0), Vector3(110.0, 1.4, 27.0))
	await capturer("k13_allee_sud_raccourci_ferme")
	vue(Vector3(91.0, 1.62, 29.6), Vector3(90.0, 1.2, 38.0))
	await capturer("k14_maintenance")
	vue(Vector3(104.5, 1.62, 29.6), Vector3(105.0, 1.2, 38.0))
	await capturer("k15_relais_de_donnees")
	# Mode diagnostic : grilles et pavillon ouverts sans drapeau, la fin reste impossible.
	a.ouvrir_tout_diagnostic()
	vue(Vector3(111.0, 1.62, 14.5), Vector3(125.0, 1.2, 14.5))
	await capturer("k16_refuge_vers_le_jardin_diagnostic")
	vue(Vector3(124.5, 1.8, 24.0), Vector3(112.0, 1.0, 10.0))
	await capturer("k17_jardin_massif_quai_diagnostic")
	vue(Vector3(127.0, 1.62, 14.5), Vector3(150.0, 4.5, 15.0))
	await capturer("k18_approche_du_pavillon_diagnostic")
	vue(Vector3(138.8, 1.62, 14.5), Vector3(144.0, 1.4, 14.5))
	await capturer("k19_sas_du_pavillon_condamne_diagnostic")
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 50.0
	cam.global_position = Vector3(105.0, 40.0, 15.5)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	await capturer("k20_plan_vu_de_dessus")
	print("captures terminées")


## Les énigmes de la cour (v53, --chapitre=7 --enigmes) : j01 à j19, dans l'ordre de la partie,
## priorité d'origine TÉMOIN (puis COPIE pour j19). Chaque étape est posée sans son.
func _cour_enigmes(a: CourSilence) -> void:
	var e := a.enigmes
	var x := a.extras
	Jeu.instantane_acte2 = {"priorite": "temoin", "methode_g61": "maintenance", "source": "chapitre6"}
	Jeu.poser("s7_sortie")
	Jeu.poser("s7_arrivee")
	a.ouvrir_porte("service", false)
	e._montrer()
	vue(Vector3(84.4, 1.62, 13.2), Vector3(86.5, 1.2, 12.6))
	await capturer("j01_parvis_plan_N72_et_radio", 40)
	e.consulter_plan("plan", false)
	vue(Vector3(89.6, 1.45, -3.7), Vector3(89.8, 0.86, -5.0))
	await capturer("j02_serre_plaque_FEUILLE_M71")
	Jeu.poser("s7_m71")
	e.placer("M71", Jeu.objets["M71"], false)
	e.selecteurs["kiosque"] = "T-06"
	e._montrer()
	vue(Vector3(105.0, 1.5, -3.25), Vector3(105.3, 0.95, -4.2))
	await capturer("j03_kiosque_M71_logee_canal_T06_secours_prioritaire")
	vue(Vector3(103.7, 1.55, -4.2), Vector3(102.1, 1.45, -4.2))
	await capturer("j04_kiosque_consigne_N73")
	e.transmettre(false)
	vue(Vector3(105.2, 1.6, -3.0), Vector3(105.6, 0.85, -4.2))
	await capturer("j05_kiosque_signal_transmis_cartouche_ONDE")
	vue(Vector3(106.0, 1.62, 7.5), Vector3(106.0, 1.2, 1.0))
	await capturer("j06_raccourci_nord_ouvert")
	vue(Vector3(88.5, 1.45, 32.7), Vector3(88.5, 0.8, 34.0))
	await capturer("j07_maintenance_module_SPIRALE_M72")
	Jeu.poser("s7_m72")
	e.placer("M72", Jeu.objets["M72"], false)
	e.selecteurs["relais"] = "L-04"
	e._montrer()
	vue(Vector3(103.4, 1.5, 34.25), Vector3(103.2, 0.95, 35.2))
	await capturer("j08_relais_M72_loge_cote_L04")
	e.copier(false)
	vue(Vector3(101.0, 1.6, 33.8), Vector3(102.7, 0.85, 35.2))
	await capturer("j09_relais_copie_C71_cartouche_ANNEAU")
	Jeu.poser("s7_a71")
	Jeu.poser("s7_a72")
	e.placer("A71", Jeu.objets["A71"], false)
	e.placer("A72", Jeu.objets["A72"], false)
	vue(Vector3(106.7, 1.5, 12.0), Vector3(107.9, 0.95, 12.0))
	await capturer("j10_coffret_ONDE_ANNEAU_pret_MARCHE")
	e.marche(false)
	vue(Vector3(104.0, 1.62, 14.5), Vector3(115.0, 1.2, 14.5))
	await capturer("j11_jardin_ouvert_apres_MARCHE")
	e.signaler("d71", false)
	e.signaler("g71", false)
	vue(Vector3(113.2, 1.62, 13.9), Vector3(120.5, 1.0, 13.0))
	await capturer("j12_refuge_gardiens_signales")
	vue(Vector3(112.0, 1.55, 13.4), Vector3(112.0, 0.95, 12.4))
	await capturer("j13_refuge_pupitre_commandes")
	e.poser_resolu("d71", "calmer", "")
	e.poser_resolu("g71", "maintenance", "quai")
	vue(Vector3(117.5, 1.9, 18.5), Vector3(123.0, 0.8, 22.0))
	await capturer("j14_G71_a_quai_D71_calme")
	e.demander_acces(false)
	vue(Vector3(129.9, 1.5, 12.6), Vector3(131.0, 0.9, 12.5))
	await capturer("j15_approche_autorisation_B71")
	Jeu.poser("s7_b71")
	e.presenter(Jeu.objets["B71"], false)
	vue(Vector3(135.4, 1.62, 15.6), Vector3(138.0, 1.1, 15.2))
	await capturer("j16_lecteur_pavillon_porte_ouverte")
	x.retourner(false)
	vue(Vector3(99.0, 1.62, 26.4), Vector3(99.0, 1.45, 28.3))
	await capturer("j17_allee_sud_panneau_retourne")
	vue(Vector3(113.2, 1.62, 15.0), Vector3(113.2, 1.25, 16.9))
	await capturer("j18_refuge_registre_des_rondes_P74")
	Jeu.instantane_acte2 = {"priorite": "copie", "methode_g61": "maintenance", "source": "chapitre6"}
	e._montrer()
	vue(Vector3(103.6, 1.55, 33.9), Vector3(104.0, 0.85, 36.2))
	await capturer("j19_relais_priorite_COPIE_fiche_de_transfert")


## Les énigmes de la sortie de service (v47, --chapitre=6 --enigmes) : h01 à h17, dans l'ordre
## de la partie. Chaque étape est posée par les fonctions des énigmes, sans son.
func _sortie_enigmes(a: SortieService) -> void:
	var e := a.enigmes
	var x := a.extras
	a.ouvrir_service(false)
	e.demander_sortie(false)
	vue(Vector3(49.6, 1.55, 2.0), Vector3(49.0, 0.9, 0.6))
	await capturer("h01_poste_terminal_ticket_T61", 40)
	e.ouvrir("hall", false)
	vue(Vector3(63.6, 1.6, 7.0), Vector3(66.0, 1.15, 6.6))
	await capturer("h02_lecteur_du_hall_ouvert")
	e.noter_photo(false)
	vue(Vector3(57.3, 1.55, 3.0), Vector3(57.2, 1.25, 0.2))
	await capturer("h03_orientation_image_de_validation")
	e.montrer_vues(true)
	e.noter_boucle(false)
	vue(Vector3(70.2, 1.5, 6.5), Vector3(70.2, 1.3, 7.9))
	await capturer("h04_hall_deux_vues_de_la_boucle")
	e.valider_contradiction(false)
	vue(Vector3(52.0, 1.5, 1.6), Vector3(53.3, 0.95, 1.6))
	await capturer("h05_comparateur_simulation_C61")
	e.ouvrir("controle", false)
	vue(Vector3(63.0, 1.62, 3.4), Vector3(63.0, 1.35, 0.2))
	await capturer("h06_controle_phase_APRES")
	e.phase_controle.demander(true, false)
	e.basculer_selecteur()
	await capturer("h07_controle_phase_AVANT")
	vue(Vector3(63.0, 1.45, 2.05), Vector3(63.0, 0.95, 1.2))
	await capturer("h08_pupitre_du_controle")
	e.noter_controle(true, false)
	e.noter_controle(false, false)
	e.valider_derivation(false)
	vue(Vector3(66.6, 1.62, 6.0), Vector3(71.9, 1.4, 6.0))
	await capturer("h09_faux_hall_image_eteinte")
	Jeu.poser("s6_g61_vu")
	e._montrer_g61()
	vue(Vector3(61.4, 1.62, 9.25), Vector3(64.6, 1.0, 10.9))
	await capturer("h10_atelier_veilleur_depuis_le_refuge")
	e.commande_g61 = "station"
	e._montrer_pupitre_atelier()
	vue(Vector3(61.6, 1.45, 9.25), Vector3(60.6, 0.95, 9.25))
	await capturer("h11_pupitre_du_refuge")
	e.poser_g61_resolu("maintenance", "quai")
	vue(Vector3(62.4, 1.62, 9.6), Vector3(64.7, 1.0, 11.8))
	await capturer("h12_veilleur_a_quai_en_maintenance")
	e.noter_contact(false)
	e.selection_choix = "temoin"
	e._montrer_choix()
	vue(Vector3(57.6, 1.55, 10.5), Vector3(54.12, 1.1, 10.5))
	await capturer("h13_liaison_panneau_de_priorite")
	e.valider_choix("temoin", false)
	vue(Vector3(57.0, 1.45, 11.1), Vector3(57.0, 0.8, 12.4))
	await capturer("h14_liaison_L61_sur_le_bureau")
	e.ouvrir("cour", false)
	vue(Vector3(63.4, 1.62, 10.3), Vector3(70.0, 1.3, 10.6))
	await capturer("h15_porte_de_la_cour_ouverte")
	x.badges = ExtrasSortie.MAX_BADGES
	x._montrer_badges()
	vue(Vector3(55.6, 1.4, 1.5), Vector3(54.75, 0.9, 1.0))
	await capturer("h16_gag_badges_visiteur")
	x.tampons = ExtrasSortie.MAX_TAMPONS
	x._montrer_tampons()
	vue(Vector3(52.6, 1.45, 9.4), Vector3(52.65, 0.9, 8.5))
	await capturer("h17_gag_formulaire_SORTI")
	var ui: CanvasLayer = principal.interface
	cam.current = false
	ui.visible = true
	Jeu.duree_jeu = 1690.0
	Jeu.poser("chapitre_7")
	Jeu.figer_bilan()
	principal._ecran_fin_sortie()
	await get_tree().create_timer(2.6).timeout
	await capturer("h18_fin_de_l_acte_I")


## Le Veilleur regarde la caméra (son avant est -Z).
## Les dix lieux de la sortie de service, avant puis après la dérivation (v50, recette L6-64,
## --chapitre=6 --finitions) : p01 à p10 au départ (ciel du faux hall allumé, contrôle en APRÈS,
## Veilleur au socle), p11 à p20 après (ciel éteint, contrôle en AVANT, Veilleur rangé au quai).
## Images non retouchées, mêmes vues que le parcours de mesure.
const VUES_SORTIE := [
	["sas", Vector3(44.6, 1.62, 6.0), Vector3(48.0, 1.3, 6.0)],
	["galerie", Vector3(48.6, 1.62, 6.6), Vector3(65.8, 1.3, 5.6)],
	["poste", Vector3(53.3, 1.62, 3.5), Vector3(49.6, 1.1, 0.8)],
	["orientation", Vector3(58.9, 1.62, 3.5), Vector3(55.6, 1.3, 0.4)],
	["controle", Vector3(63.0, 1.62, 3.6), Vector3(63.0, 1.0, 0.6)],
	["vestiaire", Vector3(53.5, 1.62, 9.4), Vector3(49.4, 1.0, 12.2)],
	["liaison", Vector3(57.0, 1.62, 8.6), Vector3(57.0, 0.9, 12.6)],
	["atelier", Vector3(62.9, 1.62, 8.5), Vector3(64.9, 0.9, 11.6)],
	["hall", Vector3(66.8, 1.62, 6.0), Vector3(71.9, 1.4, 6.0)],
	["sas_cour", Vector3(67.2, 1.62, 10.5), Vector3(71.9, 1.6, 11.0)],
]


func _sortie_finitions(a: SortieService) -> void:
	var e := a.enigmes
	a.combat.fn_actif = func() -> bool: return false
	a.ouvrir_service(false)
	for nom in ["controle", "liaison", "atelier", "hall", "cour"]:
		a.ouvrir_porte(nom, false)
	# --vues=atelier,hall : seulement ces lieux (pour refaire une image).
	var seules: Array = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--vues="):
			seules = Array(arg.substr(7).split(","))
	for i in VUES_SORTIE.size():
		var v: Array = VUES_SORTIE[i]
		if not seules.is_empty() and not seules.has(v[0]):
			continue
		vue(v[1], v[2])
		await capturer("p%02d_%s_avant" % [i + 1, v[0]], 40)
	Jeu.poser("s6_derivation")
	a.regler_ciel(false, false)
	e.phase_controle.demander(true, false)
	e._montrer_phase_controle(true)
	e.poser_g61_resolu("maintenance", "quai")
	for i in VUES_SORTIE.size():
		var v: Array = VUES_SORTIE[i]
		if not seules.is_empty() and not seules.has(v[0]):
			continue
		vue(v[1], v[2])
		await capturer("p%02d_%s_apres" % [i + 11, v[0]])


func _tourner_vers_camera(n: Node3D) -> void:
	var d := cam.global_position - n.global_position
	n.rotation.y = atan2(-d.x, -d.z)


## Les gardiens du jardin et l'émetteur O71 (v54, --chapitre=7 --combat) : m01 à m14. Les états et
## les poses sont posés directement (monde arrêté), sans son.
func _cour_combat(a: CourSilence) -> void:
	var e := a.enigmes
	var rc := a.rencontres
	var em := a.emetteur
	a.combat.fn_actif = func() -> bool: return false
	Jeu.instantane_acte2 = {"priorite": "temoin", "methode_g61": "maintenance", "source": "chapitre6"}
	for d in ["s7_sortie", "s7_arrivee", "s7_plan", "s7_m71", "s7_signal", "s7_m72", "s7_copie", "s7_a71", "s7_a72", "s7_courant"]:
		Jeu.poser(d)
	a.restaurer_etat()
	vue(Vector3(93.6, 1.45, 34.2), Vector3(94.2, 0.9, 35.5))
	await capturer("m01_maintenance_etabli_O71_et_recharge", 40)
	em._montrer_faisceau(Vector3(95.6, 1.4, 36.6), CourSilence.CIBLE_SIMULATION)
	em._fin_faisceau = INF
	vue(Vector3(95.0, 1.6, 35.4), Vector3(96.4, 1.4, 38.85))
	await capturer("m02_cible_d_exercice_sans_charge")
	em._faisceau.visible = false
	vue(Vector3(93.82, 1.08, 35.42), Vector3(93.9, 0.95, 35.5), 35.0)
	await capturer("m03_O71_quatre_charges_barres_et_chiffres")
	Jeu.poser("s7_d71_vu")
	e._montrer()
	rc.signaler("d71")
	vue(Vector3(115.0, 1.62, 10.5), Vector3(120.0, 0.9, 8.0))
	_tourner_vers_camera(e.d71)
	if rc.modeles.has("d71"):
		(rc.modeles["d71"] as ModeleAdversaire).poser_fin("signal")
	await capturer("m04_D71_signal_contour_fixe_ANOMALIE")
	rc.etats["d71"] = "ACTIF"
	rc._montrer_signal("d71", false)
	if rc.modeles.has("d71"):
		(rc.modeles["d71"] as ModeleAdversaire).jouer("attente")
	vue(Vector3(118.4, 1.4, 9.2), Vector3(120.0, 0.95, 8.0))
	_tourner_vers_camera(e.d71)
	await capturer("m05_D71_la_Souche_de_face")
	vue(Vector3(121.6, 1.2, 9.6), Vector3(120.0, 0.85, 8.0))
	_tourner_vers_camera(e.d71)
	e.d71.rotation.y += 0.9
	await capturer("m06_D71_de_trois_quarts")
	if rc.modeles.has("d71"):
		(rc.modeles["d71"] as ModeleAdversaire).poser_fin("anticipation")
	rc._montrer_signal("d71", true)
	vue(Vector3(118.2, 1.62, 9.0), Vector3(120.0, 1.0, 8.0))
	_tourner_vers_camera(e.d71)
	await capturer("m07_D71_preparation_visible")
	rc._montrer_signal("d71", false)
	Jeu.poser("s7_g71_vu")
	e._montrer()
	rc.signaler("g71")
	if rc.modeles.has("g71"):
		(rc.modeles["g71"] as ModeleAdversaire).poser_fin("signal")
	vue(Vector3(118.6, 1.5, 19.6), Vector3(121.0, 0.7, 21.0))
	_tourner_vers_camera(e.g71)
	await capturer("m08_G71_signal_bandeau_ENTRETIEN")
	rc.etats["g71"] = "ACTIF"
	rc._montrer_signal("g71", false)
	if rc.modeles.has("g71"):
		(rc.modeles["g71"] as ModeleAdversaire).jouer("veille")
	vue(Vector3(122.4, 1.1, 19.9), Vector3(121.0, 0.55, 21.0))
	_tourner_vers_camera(e.g71)
	e.g71.rotation.y -= 0.7
	await capturer("m09_G71_l_Entretien_de_trois_quarts")
	if rc.modeles.has("g71"):
		(rc.modeles["g71"] as ModeleAdversaire).poser_fin("anticipation")
	rc._montrer_signal("g71", true)
	vue(Vector3(119.8, 1.62, 20.0), Vector3(121.0, 0.7, 21.0))
	_tourner_vers_camera(e.g71)
	await capturer("m10_G71_outils_deplies_preparation")
	rc._montrer_signal("g71", false)
	rc._creer("d71")
	em._montrer_faisceau(Vector3(117.0, 1.3, 9.6), (rc.rencontres["d71"] as Rencontre).cible.position_reception())
	em._fin_faisceau = INF
	vue(Vector3(116.2, 1.62, 10.2), Vector3(120.0, 1.0, 8.0))
	await capturer("m11_impulsion_O71_vers_D71")
	em._faisceau.visible = false
	vue(Vector3(112.6, 1.45, 14.0), Vector3(112.0, 0.95, 12.4))
	await capturer("m12_refuge_pupitre_RECHARGER_O71")
	vue(Vector3(113.5, 1.7, 14.5), Vector3(121.0, 0.6, 14.5), 80.0)
	await capturer("m13_jardin_depuis_le_refuge_deux_gardiens")
	e.poser_resolu("d71", "combat", "")
	e.poser_resolu("g71", "combat", "neutralise")
	if rc.modeles.has("d71"):
		(rc.modeles["d71"] as ModeleAdversaire).poser_fin("neutralise")
	if rc.modeles.has("g71"):
		(rc.modeles["g71"] as ModeleAdversaire).poser_fin("neutralise")
	vue(Vector3(117.6, 1.5, 10.2), Vector3(120.0, 0.4, 8.0))
	await capturer("m14_D71_neutralise")
	vue(Vector3(119.0, 1.4, 19.0), Vector3(121.0, 0.3, 21.0))
	await capturer("m15_G71_neutralise")


## L'émetteur O61 et le Veilleur G-61 (v49, --chapitre=6 --combat) : v01 à v09. Les états et
## les poses sont posés directement (monde arrêté), sans son.
func _sortie_combat(a: SortieService) -> void:
	var e := a.enigmes
	var r := a.rencontres
	var em := a.emetteur
	a.combat.fn_actif = func() -> bool: return false
	a.ouvrir_service(false)
	for nom in ["controle", "liaison", "atelier", "hall"]:
		a.ouvrir_porte(nom, false)
	vue(Vector3(52.6, 1.5, 11.4), Vector3(53.4, 1.0, 12.5))
	await capturer("v01_vestiaire_emetteur_O61_et_recharge", 40)
	em._montrer_faisceau(Vector3(51.2, 1.4, 10.6), SortieService.CIBLE_SIMULATION)
	em._fin_faisceau = INF
	vue(Vector3(52.4, 1.6, 9.6), Vector3(51.2, 1.3, 12.85))
	await capturer("v02_cible_de_simulation_exercice")
	em._faisceau.visible = false
	Jeu.poser("s6_derivation")
	Jeu.poser("s6_g61_vu")
	e._montrer_g61()
	r.activer()
	vue(Vector3(63.0, 1.62, 8.4), Vector3(64.6, 1.1, 10.9))
	await capturer("v03_atelier_signal_du_Veilleur")
	r.etat = "ACTIF"
	r._montrer_signal(false, "")
	if r.modele != null:
		r.modele.jouer("veille")
	vue(Vector3(64.4, 1.45, 9.2), Vector3(64.6, 1.0, 10.9))
	_tourner_vers_camera(e.g61)
	await capturer("v04_Veilleur_G61_de_face")
	if r.modele != null:
		r.modele.poser_fin("anticipation")
	r._montrer_signal(true, "SIGNAL — S'ÉLOIGNER OU REJOINDRE LE REFUGE")
	vue(Vector3(63.2, 1.62, 9.4), Vector3(64.6, 1.2, 10.9))
	_tourner_vers_camera(e.g61)
	await capturer("v05_Veilleur_preparation_visible")
	r._montrer_signal(false, "")
	if r.modele != null:
		r.modele.jouer("veille")
	em._montrer_faisceau(Vector3(63.1, 1.3, 9.0), r.g61.cible.position_reception())
	em._fin_faisceau = INF
	await capturer("v06_impulsion_O61_faisceau")
	em._faisceau.visible = false
	vue(Vector3(61.6, 1.45, 9.25), Vector3(60.6, 0.95, 9.25))
	await capturer("v07_pupitre_du_refuge_RECHARGER_O61")
	e.poser_g61_resolu("combat", "neutralise")
	if r.modele != null:
		r.modele.poser_fin("neutralise")
	vue(Vector3(63.2, 1.62, 9.4), Vector3(64.6, 1.0, 10.9))
	await capturer("v08_Veilleur_hors_service")
	vue(Vector3(65.5, 1.25, 12.4), Vector3(64.6, 0.9, 10.9))
	await capturer("v09_Veilleur_de_trois_quarts")


## Les énigmes du laboratoire (v40, --chapitre=5 --enigmes) : q01 à q15, dans l'ordre de la
## partie. Chaque étape est posée par les fonctions des énigmes, sans son.
func _laboratoire_enigmes(a: Laboratoire) -> void:
	var e := a.enigmes
	var x := a.extras
	a.regler_blindee(true, false)
	e.consulter(false)
	vue(Vector3(27.6, 1.6, 1.9), Vector3(27.2, 0.85, 0.6))
	await capturer("q01_accueil_terminal_T51_imprime", 40)
	e.ouvrir("reference", false)
	e.ouvrir_tiroir(true, false)
	e.valider_sync(false)
	vue(Vector3(35.0, 1.62, 3.5), Vector3(35.0, 1.15, 0.2))
	await capturer("q02_reference_plaques_synchronisees_APRES")
	e.phase_ref.demander(true, false)
	await capturer("q03_reference_phase_AVANT")
	e.noter_releve(true, false)
	e.noter_releve(false, false)
	e.imprimer_b51(false)
	vue(Vector3(36.2, 1.5, 2.6), Vector3(37.3, 0.9, 2.4))
	await capturer("q04_comparateur_badge_ESSAI")
	e.ouvrir("essai", false)
	Jeu.poser("s5_r51_vu")
	e._montrer_phase_essai(false)
	vue(Vector3(33.9, 1.62, 9.2), Vector3(35.4, 1.1, 11.0))
	await capturer("q05_essai_R51_APRES_depuis_le_refuge")
	e.phase_essai.demander(true, false)
	await capturer("q06_essai_R51_AVANT_trace_materialisee")
	vue(Vector3(33.7, 1.5, 9.2), Vector3(32.75, 0.9, 9.2))
	await capturer("q07_essai_pupitre_du_refuge")
	e.resoudre_r51("stabilisation", false)
	e.ouvrir_coffre(false)
	vue(Vector3(34.6, 1.5, 10.6), Vector3(34.8, 0.45, 12.5))
	await capturer("q08_coffre_ouvert_D51")
	e.ouvrir("originaux", false)
	e.inserer_d51(null, false)
	e.lire_original(false)
	vue(Vector3(40.1, 1.5, 3.2), Vector3(39.0, 0.9, 3.0))
	await capturer("q09_terminal_d_archives_B52")
	e.ouvrir("noyau", false)
	Jeu.poser("s5_p51_vu")
	e.phase_noyau.demander(true, false)
	vue(Vector3(42.7, 1.62, 9.3), Vector3(40.0, 1.5, 11.2))
	await capturer("q10_noyau_conservateur_AVANT")
	e.phase_noyau.demander(false, false)
	await capturer("q11_noyau_conservateur_APRES")
	vue(Vector3(42.5, 1.5, 9.3), Vector3(43.25, 0.9, 9.3))
	await capturer("q12_noyau_pupitre_du_refuge")
	e.resoudre_sequence(0, "pupitre", false)
	e.resoudre_sequence(1, "pupitre", false)
	vue(Vector3(39.6, 1.45, 9.9), Vector3(38.7, 0.85, 9.2))
	await capturer("q13_console_de_sortie_L51")
	e.ouvrir("sortie", false)
	vue(Vector3(42.6, 1.62, 6.0), Vector3(44.2, 1.3, 6.0))
	await capturer("q14_sortie_ouverte_signal_vert")
	x.tampons = ExtrasLabo.MAX_TAMPONS
	x._montrer_tampons()
	vue(Vector3(27.9, 1.5, 2.9), Vector3(27.5, 1.0, 2.1))
	await capturer("q15_gag_feuille_tamponnee")


## Le combat du laboratoire (v41, --chapitre=5 --combat) : w01 à w07. Modèles provisoires
## (volumes simples) ; les états sont posés directement, sans son.
func _laboratoire_combat(a: Laboratoire) -> void:
	var e := a.enigmes
	var r := a.rencontres
	var s := a.stabilisateur
	a.regler_blindee(true, false)
	for nom in ["reference", "essai", "noyau"]:
		e.ouvrir(nom, false)
	vue(Vector3(28.7, 1.45, 11.3), Vector3(28.0, 0.95, 12.3))
	await capturer("w01_preparation_stabilisateur_O51", 40)
	vue(Vector3(30.6, 1.5, 11.2), Vector3(31.4, 1.0, 12.3))
	await capturer("w02_preparation_recharge_O51")
	Jeu.poser("s5_r51_vu")
	e._montrer_phase_essai(false)
	r.activer_r51()
	e.r51.position = EnigmesLabo.POSITION_R51
	e.phase_essai.demander(true, false)
	r._signal_r51.visible = true
	vue(Vector3(33.6, 1.62, 12.2), Vector3(35.4, 1.2, 11.0))
	await capturer("w03_R51_AVANT_preparation_visible")
	s._montrer_faisceau(Vector3(33.9, 1.3, 12.0), r.r51.cible.position_reception())
	s._fin_faisceau = INF
	await capturer("w04_impulsion_O51_faisceau")
	s._faisceau.visible = false
	vue(Vector3(33.7, 1.5, 9.2), Vector3(32.75, 0.9, 9.2))
	await capturer("w05_pupitre_du_refuge_avec_RECHARGER")
	Jeu.poser("s5_p51_vu")
	r.activer_p51()
	e.phase_noyau.demander(true, false)
	r._signal_p51.visible = true
	r._texte_p51.text = "PRÉPARATION — QUITTER LA PORTÉE"
	vue(Vector3(41.8, 1.62, 12.4), Vector3(40.0, 1.4, 11.2))
	await capturer("w06_P51_sequence1_AVANT_preparation")
	r._signal_p51.visible = false
	r._texte_p51.text = ""
	e.resoudre_sequence(0, "combat", false)
	e.phase_noyau.demander(false, false)
	await capturer("w07_P51_sequence2_APRES")
