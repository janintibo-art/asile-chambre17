class_name TestsQualite
extends RefCounted
## Tests de la v63 (audit de la v61, A04 à A06) : profils de qualité et bilan des mesures.
## Groupe « qualite63 ».

const CLES := ["qualite", "qualite_msaa", "qualite_effets", "qualite_ombres", "qualite_echelle"]

var t: Node


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Qualité de l'image et bilan des mesures (v63) --")
	var avant: Dictionary = Jeu.reglages.duplicate(true)
	var vr_avant: bool = Jeu.en_vr
	var mobile_avant: bool = Jeu.mobile
	var applique_avant: Dictionary = Qualite.applique
	_choix()
	await _image()
	await _menu()
	_bilan()
	_fichiers()
	Jeu.en_vr = vr_avant
	Jeu.mobile = mobile_avant
	Jeu.reglages = avant
	Qualite.applique = applique_avant
	Jeu.sauver_reglages()
	Jeu.reglages_changes.emit()


func _choix() -> void:
	Jeu.qualite_par_defaut()
	var depart := Qualite.choisir(Jeu.reglages, {})
	t.ok(depart == {"profil": "qualite", "msaa": "4x", "effets": "complets", "ombres": "completes", "echelle": "100"}, "QU01 A05 réglage de départ : profil Qualité, l'image de la v62")
	var concorde := true
	for cle in Qualite.AVANCES:
		concorde = concorde and Jeu.CHOIX[Qualite.AVANCES[cle][0]] == Qualite.AVANCES[cle][1]
		for p in Qualite.PROFILS:
			concorde = concorde and (Qualite.AVANCES[cle][1] as Array).has(Qualite.PROFILS[p][cle])
	t.ok(concorde and Jeu.CHOIX["qualite"] == Qualite.PROFILS.keys() and Menu.NOMS_QUALITE.keys() == Jeu.CHOIX["qualite"], "QU02 A05 menus, réglages et profils connaissent les mêmes valeurs")
	Jeu.regler("qualite", "equilibre")
	Jeu.regler("qualite_msaa", "4x")
	var un_seul := Qualite.choisir(Jeu.reglages, {}) == {"profil": "equilibre", "msaa": "4x", "effets": "moderes", "ombres": "completes", "echelle": "100"}
	Jeu.reglages["qualite"] = "qualite"
	Jeu.reglages["qualite_msaa"] = "profil"
	Jeu.charger_reglages()
	var relu: bool = Jeu.reglages["qualite"] == "equilibre" and Jeu.reglages["qualite_msaa"] == "4x"
	var abime: bool = Jeu.reglage_sur("qualite", "ultra") == "qualite" and Jeu.reglage_sur("qualite_echelle", 85) == "profil"
	t.ok(un_seul and relu and abime, "QU03 A05 un réglage avancé change une seule chose ; profil et réglages gardés d'une partie à l'autre ; valeur inconnue : valeur de départ")
	var f := Qualite.choix_forces(PackedStringArray(["--ecran", "--qualite=confort", "--msaa=4x", "--echelle=12"]))
	var force := f == {"profil": "confort", "msaa": "4x"} and Qualite.choisir(Jeu.reglages, f) == {"profil": "confort", "msaa": "4x", "effets": "reduits", "ombres": "reduites", "echelle": "85"}
	t.ok(force and Jeu.reglages["qualite"] == "equilibre" and Qualite.choix_forces(PackedStringArray(["--ecran"])).is_empty(), "QU04 A04 qualité demandée au lancement : elle remplace celle du joueur sans la modifier, une valeur inconnue est ignorée")
	Jeu.qualite_par_defaut()
	t.ok(CLES.all(func(k): return Jeu.reglages[k] == ("qualite" if k == "qualite" else "profil")), "QU05 A05 « Revenir aux valeurs de départ » remet les cinq réglages")


func _effets(e: Environment) -> Array:
	return [e.ssao_enabled, e.glow_enabled, e.ssil_enabled, e.ssr_enabled, e.volumetric_fog_enabled]


func _image() -> void:
	var e := Environment.new()
	var attendu := {
		"ecran": {"complets": [true, true, true, true, true], "moderes": [true, true, false, false, false], "reduits": [false, true, false, false, false]},
		"vr": {"complets": [true, true, false, false, false], "moderes": [false, true, false, false, false], "reduits": [false, false, false, false, false]},
	}
	var bon := true
	for niveau in ["reduits", "complets", "moderes"]:
		Qualite.regler_effets(e, niveau, false, false)
		bon = bon and _effets(e) == attendu["ecran"][niveau]
		Qualite.regler_effets(e, niveau, true, false)
		bon = bon and _effets(e) == attendu["vr"][niveau]
		Qualite.regler_effets(e, niveau, true, true)
		bon = bon and not _effets(e).has(true)
	t.ok(bon, "QU06 A05 effets de chaque niveau sur PC écran et PC VR ; jamais sur le Quest")
	var vp := SubViewport.new()
	t.add_child(vp)
	e.tonemap_exposure = 1.23
	e.ambient_light_energy = 0.61
	Jeu.en_vr = false
	Jeu.mobile = false
	Jeu.nouvelle_partie()
	var ch := Chambre.new()
	vp.add_child(ch)
	var cour := CourSilence.new()
	vp.add_child(cour)
	await t.get_tree().process_frame
	var ombres := func() -> Array: return [ch.neon_spot.shadow_enabled, ch.chevet_lumiere.shadow_enabled, ch.fenetre_lumiere.shadow_enabled, cour.soleil.shadow_enabled]
	var base: Array = ombres.call()
	Qualite.applique = {}
	var change := Qualite.appliquer(Qualite.choisir({"qualite": "confort"}, {}), e, vp, null, false, false)
	var confort: bool = vp.msaa_3d == Viewport.MSAA_2X and is_equal_approx(vp.scaling_3d_scale, 0.85) and vp.positional_shadow_atlas_size == 2048 and ombres.call() == [true, false, false, false]
	var pareil := not Qualite.appliquer(Qualite.choisir({"qualite": "confort"}, {}), e, vp, null, false, false)
	Qualite.appliquer(Qualite.choisir({}, {}), e, vp, null, false, false)
	var qualite: bool = vp.msaa_3d == Viewport.MSAA_4X and is_equal_approx(vp.scaling_3d_scale, 1.0) and vp.positional_shadow_atlas_size == 4096 and vp.screen_space_aa == Viewport.SCREEN_SPACE_AA_FXAA and ombres.call() == [true, true, true, true]
	t.ok(base == [true, true, true, true] and change and confort and pareil and qualite, "QU07 A05 Confort puis retour à Qualité en cours de partie : lissage, finesse et ombres suivent, l'ombre du néon reste toujours")
	t.ok(is_equal_approx(e.tonemap_exposure, 1.23) and is_equal_approx(e.ambient_light_energy, 0.61), "QU08 A05 aucun profil ne touche à la luminosité")
	Qualite.appliquer(Qualite.choisir({}, {}), e, vp, null, true, true)
	t.ok(ombres.call() == [true, false, false, false] and vp.positional_shadow_atlas_size == 4096 and vp.screen_space_aa == Viewport.SCREEN_SPACE_AA_DISABLED and vp.msaa_3d == Viewport.MSAA_4X, "QU09 A04 Quest : profil de départ comme en v62 (4x, une seule ombre)")
	vp.queue_free()
	Jeu.niveau = null
	for k in 2:
		await t.get_tree().process_frame
	Jeu.nouvelle_partie()


func _menu() -> void:
	var m := Menu.new(null)
	var textes := func() -> Array: return m.entrees().map(func(x): return str(x["texte"]))
	var toucher := func(debut: String) -> bool:
		for x in m.entrees():
			if x["type"] == "bouton" and str(x["texte"]).begins_with(debut):
				x["action"].call()
				return true
		return false
	Jeu.mobile = false
	Jeu.qualite_par_defaut()
	m.changer_page("affichage")
	var va: bool = toucher.call("Qualité de l'image : Qualité") and m.page == "qualite" and m.onglet_actif() == "affichage"
	var tour := []
	for k in 3:
		toucher.call("Profil : ")
		tour.append(Jeu.reglages["qualite"])
	var avances: bool = textes.call().has("Lissage des bords : selon le profil (4x)") and toucher.call("Lissage des bords") and Jeu.reglages["qualite_msaa"] == "non"
	var pc: bool = textes.call().any(func(x): return x.begins_with("Ombres")) and textes.call().any(func(x): return x.begins_with("Effets de lumière"))
	Jeu.mobile = true
	var quest: bool = not textes.call().any(func(x): return x.begins_with("Ombres") or x.begins_with("Effets de lumière"))
	Jeu.mobile = false
	var remis: bool = toucher.call("Revenir aux valeurs de départ") and Jeu.reglages["qualite_msaa"] == "profil"
	var retour: bool = toucher.call("Retour à l'affichage") and m.page == "affichage"
	t.ok(va and tour == ["confort", "equilibre", "qualite"] and avances and pc and quest and remis and retour, "QU10 A05 menu Affichage, « Qualité de l'image » : profils, réglages avancés, valeurs de départ, retour ; sur Quest, pas de bouton sans effet")
	await t.get_tree().process_frame


func _bilan() -> void:
	var b := BilanMesures.new()
	var d := []
	for k in 95:
		d.append(10.0)
	for k in 5:
		d.append(30.0)
	b.noter([7, "cour_hub", ""], d, [0.0, 4.0, 4.0, 8.0], 20.0, 5, 100, 5000, 300.0)
	b.noter([7, "cour_hub", ""], d, [], 15.0, 5, 90, 7000, 310.0)
	b.noter([7, "cour_serre", ""], [12.0], [], 1.0, 0, 1, 1, 1.0)
	var l: Array = b.lignes(["63", "abc1234", "Quest", "Godot", "qualite (msaa 4x; x)"], 72.0, "2064x2208")
	var e := BilanMesures.ENTETE.split(";")
	var v: PackedStringArray = l[0].split(";")
	var bon: bool = l.size() == 2 and v.size() == e.size() and l[1].split(";").size() == e.size()
	bon = bon and v[e.find("Durée s")] == "35" and v[e.find("p50 ms")] == "10,03" and v[e.find("p95 ms")] == "10,03" and v[e.find("p99 ms")] == "30,03" and v[e.find("GPU p50 ms")] == "4,03" and v[e.find("GPU p95 ms")] == "8,03" and v[e.find("Images lentes")] == "10" and v[e.find("Appels dessin")] == "100" and v[e.find("Primitives")] == "7000" and v[e.find("Résultat")] == "budget tenu"
	var w: PackedStringArray = l[1].split(";")
	t.ok(bon and w[e.find("GPU p95 ms")] == "N/A" and w[e.find("Résultat")].begins_with("trop court"), "QU11 A06 bilan par lieu : centiles sur toutes les images du lieu, GPU non mesuré « N/A », moins de 30 s « trop court »")
	var r := func(a, b2, c, d2) -> String: return BilanMesures.resultat(a, b2, c, d2)
	t.ok(r.call(40.0, 72.0, 14.0, 11.0) == "budget tenu" and r.call(40.0, 72.0, 14.0, 12.5) == "à surveiller" and r.call(40.0, 72.0, 14.0, 14.5) == "budget dépassé" and r.call(40.0, 90.0, 22.0, 9.0) == "budget dépassé" and r.call(40.0, 90.0, 11.2, -1.0) == "GPU non mesuré" and r.call(40.0, 0.0, 11.0, 5.0) == "fréquence inconnue", "QU12 A06 verdict : 15 % de marge GPU demandée, rien d'affirmé sans mesure GPU ni fréquence")


## Un vrai enregistrement : la qualité change au milieu, chaque fichier n'en contient qu'une.
func _fichiers() -> void:
	var m: Node = load("res://scripts/mesures.gd").new()
	t.add_child(m)
	m.set_process(false)
	Qualite.applique = Qualite.choisir({}, {})
	m._demarrer()
	var fichiers := [m.chemin]
	var vide := not FileAccess.file_exists(str(m.chemin).get_basename() + "_conditions.txt")
	Jeu.en_pause = false
	for k in 4:
		m.noter_image(1000000 + k * 10000)
	m.couper_fenetre()
	Qualite.applique = Qualite.choisir({"qualite": "equilibre"}, {})
	for k in 3:
		m.noter_image(2000000 + k * 10000)
	m.couper_fenetre()
	fichiers.append(m.chemin)
	m._arreter()
	m.free()
	var bon: bool = vide and fichiers[0] != fichiers[1]
	for k in 2:
		var c: String = fichiers[k]
		var profil: String = ["qualite (msaa 4x", "equilibre (msaa 2x"][k]
		var images: String = ["3", "2"][k]
		var lignes := FileAccess.get_file_as_string(c).strip_edges().split("\n")
		var bilan_ch := c.get_base_dir().path_join(c.get_file().replace("mesures_", "bilan_"))
		var bilan := FileAccess.get_file_as_string(bilan_ch)
		bon = bon and lignes.size() == 2 and lignes[1].split(";")[str(Mesures.ENTETE).split(";").find("images")] == images
		bon = bon and FileAccess.get_file_as_string(c.get_basename() + "_conditions.txt").contains("qualite;" + profil) and bilan.contains(profil) and bilan.strip_edges().split("\n").size() == 2
		for x in [c, c.get_basename() + "_conditions.txt", bilan_ch]:
			DirAccess.remove_absolute(x)
	t.ok(bon, "QU13 A04 la qualité change pendant l'enregistrement : un nouveau fichier commence, avec ses conditions et son bilan, sans mélange")
