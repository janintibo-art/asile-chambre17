class_name TestsDecors
extends RefCounted
## Tests de la v62 (audit de la v61), à part de tests.gd qui est déjà très long. Lancés par ses
## groupes « modeles » (fichiers Blender, meubles, étiquettes) et « outils62 » (mesures, version).

const COUCHE_ESSAI := 1 << 20

var t: Node


func _init(tests: Node) -> void:
	t = tests


func _niveau(chapitre: int) -> Node3D:
	Jeu.nouvelle_partie()
	var n: Node3D
	match chapitre:
		1: n = Chambre.new()
		2: n = Aile.new()
		3: n = Archives.new()
		4: n = SousSol.new()
		5: n = Laboratoire.new()
		6: n = SortieService.new()
		7: n = CourSilence.new()
		8: n = Pavillon.new()
		9: n = CentreControle.new()
		10: n = Perimetre.new()
	t.add_child(n)
	Jeu.niveau = n
	await t.get_tree().process_frame
	for k in 2:
		await t.get_tree().physics_frame
	return n


func _fermer(n: Node) -> void:
	n.queue_free()
	Jeu.niveau = null
	for k in 2:
		await t.get_tree().process_frame


## Une boule de rayon r touche-t-elle un meuble solide ?
func _solide(n: Node3D, p: Vector3, r := 0.02) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var s := SphereShape3D.new()
	s.radius = r
	q.shape = s
	q.transform = Transform3D(Basis.IDENTITY, p)
	q.collision_mask = Interaction.MASQUE_MONDE
	return not n.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Le corps du joueur (rayon 0,25 m) tient-il debout ici ?
func _corps_libre(n: Node3D, p: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.25
	s.height = 1.6
	q.shape = s
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, 0.85, 0))
	q.collision_mask = Interaction.MASQUE_MONDE
	return n.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _zones(chapitre: int) -> Dictionary:
	match chapitre:
		2: return Aile.ZONES
		3: return Archives.ZONES
		4: return SousSol.ZONES
		5: return Laboratoire.ZONES
		6: return SortieService.ZONES
		8: return Pavillon.ZONES
		9: return CentreControle.ZONES
		10: return Perimetre.ZONES
	return {}


func _couches(chapitre: int) -> Dictionary:
	match chapitre:
		2: return Aile.COUCHES
		3: return Archives.COUCHES
		4: return SousSol.COUCHES
		5: return Laboratoire.COUCHES
		6: return SortieService.COUCHES
		8: return Pavillon.COUCHES
		9: return CentreControle.COUCHES
		10: return Perimetre.COUCHES
	return {}


## Textes du niveau cachés par un modèle Blender placé devant eux (rayon de 25 cm, neuf points).
func _textes_caches(n: Node3D) -> Array:
	var ecran := StaticBody3D.new()
	ecran.collision_layer = COUCHE_ESSAI
	ecran.collision_mask = 0
	t.add_child(ecran)
	for m in n.find_child("Decor3D", true, false).find_children("*", "MeshInstance3D", true, false):
		var cs := CollisionShape3D.new()
		cs.shape = (m as MeshInstance3D).mesh.create_trimesh_shape()
		cs.transform = (m as MeshInstance3D).global_transform
		ecran.add_child(cs)
	for k in 2:
		await t.get_tree().physics_frame
	var espace := n.get_world_3d().direct_space_state
	var r := []
	for x in n.find_children("*", "Label3D", true, false):
		var l := x as Label3D
		if not l.is_visible_in_tree() or l.text == "":
			continue
		var b := l.get_aabb()
		for k in 9:
			var p := Vector3(b.position.x + b.size.x * (0.1 + 0.4 * (k % 3)), b.position.y + b.size.y * (0.1 + 0.4 * int(k / 3.0)), 0)
			var q := PhysicsRayQueryParameters3D.create(l.global_transform * (p + Vector3(0, 0, 0.25)), l.global_transform * p, COUCHE_ESSAI)
			if not espace.intersect_ray(q).is_empty():
				r.append(l.text.left(30).replace("\n", " / "))
				break
	ecran.free()
	return r


func modeles() -> void:
	print("-- Modèles Blender : fichiers, noms, places, meubles solides, étiquettes (v62) --")
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	var vr_avant: bool = Jeu.en_vr
	Jeu.en_vr = false
	var liste := []
	var total := 0
	for f in ManifesteModeles.FICHIERS:
		liste.append_array(ManifesteModeles.defauts(f))
		total += (ManifesteModeles.FICHIERS[f] as Dictionary).size()
	for f in DirAccess.get_files_at(ManifesteModeles.DOSSIER):
		if f.ends_with(".glb") and not ManifesteModeles.FICHIERS.has(f):
			liste.append(f + " : fichier absent de la liste")
	t.ok(liste.is_empty() and total > 150, "MD01 A01 les %d modèles de %d fichiers sont là, sans doublon, à la bonne taille, avec leurs matériaux %s" % [total, ManifesteModeles.FICHIERS.size(), str(liste)])
	# Le contrôle voit bien une panne : fichier absent, nom absent, nom présent dans deux fichiers.
	ManifesteModeles.oublier()
	var essai := Node3D.new()
	t.add_child(essai)
	var d := DecorGlb.new(essai, {"ici": 1}, ["res://modeles/labo.glb", "res://modeles/sous_sol.glb", "res://modeles/rien.glb"])
	var absent := d.poser("ici", "ModeleQuiNExistePas", Transform3D.IDENTITY)
	var vu := absent == null and ManifesteModeles.manquants.size() == 2 and ManifesteModeles.doublons == [["res://modeles/sous_sol.glb", "Pupitre"]]
	vu = vu and ManifesteModeles.defauts("rien.glb").size() == 1
	essai.free()
	ManifesteModeles.oublier()
	t.ok(vu, "MD02 A01 un fichier absent, un nom absent (ancien décor gardé) et un nom en double sont signalés")
	var mal_places := []
	var caches := []
	var poses := 0
	var meubles_ok := {}
	for c in range(1, 11):
		var n := await _niveau(c)
		if c == 1:
			await _fermer(n)
			continue
		var zones := _zones(c)
		var couches := _couches(c)
		for x in n.find_child("Decor3D", true, false).find_children("*", "MeshInstance3D", true, false):
			var m := x as MeshInstance3D
			poses += 1
			if not zones.is_empty():
				var lieu := str(m.get_meta("lieu", ""))
				var centre := m.global_transform * m.mesh.get_aabb().get_center()
				if not zones.has(lieu) or not (zones[lieu] as Rect2).grow(0.15).has_point(Vector2(centre.x, centre.z)) or m.layers != int(couches[lieu]):
					mal_places.append("ch. %d %s (%s)" % [c, m.get_meta("modele", "?"), lieu])
		for texte in await _textes_caches(n):
			caches.append("ch. %d « %s »" % [c, texte])
		_meubles(c, n, meubles_ok)
		await _fermer(n)
	t.ok(ManifesteModeles.manquants.is_empty() and ManifesteModeles.doublons.is_empty(), "MD03 A01 les dix décors se construisent sans un seul modèle manquant ni nom en double %s %s" % [str(ManifesteModeles.manquants), str(ManifesteModeles.doublons)])
	t.ok(mal_places.is_empty() and poses > 200, "MD04 A01 %d modèles posés : chacun dans son lieu, éclairé par les lampes de ce lieu %s" % [poses, str(mal_places)])
	t.ok(caches.is_empty(), "MD05 A03 aucun texte des chapitres 2 à 10 n'est caché derrière un modèle %s" % str(caches))
	t.ok(meubles_ok.get("cabines", false), "MD06 A03 sanitaires : on ne traverse plus les portes entrouvertes ; on entre toujours dans la première cabine")
	t.ok(meubles_ok.get("chaudiere", false), "MD07 A03 chaufferie : les départs de la chaudière sont solides, le passage devant reste libre")
	t.ok(meubles_ok.get("terminaux5", false) and meubles_ok.get("terminaux6", false), "MD08 A03 laboratoire et sortie : les moniteurs des terminaux sont solides, leur écran reste visible devant")
	t.ok(meubles_ok.get("chaise", false), "MD09 A03 liaison : le dossier de la chaise est solide")
	t.ok(meubles_ok.get("projecteur", false), "MD10 A03 orientation : l'étiquette du projecteur (P63) et son papier sont devant le socle, à portée du rayon")
	t.ok(meubles_ok.get("cour", false), "MD11 A03 cour : la radio du kiosque tient entière sur le comptoir ; radio et moniteur du relais solides")
	Jeu.nouvelle_partie()
	Jeu.en_vr = vr_avant


func _meubles(c: int, n: Node3D, r: Dictionary) -> void:
	match c:
		2:
			var o := Vector3(5.0, 0, 12.8)
			# Milieu des deux portes, puis l'entrée de la première cabine et l'intérieur devant la cuvette.
			var p1 := o + Vector3(0.45 + cos(deg_to_rad(75.0)) * 0.41, 1.0, -1.35 - sin(deg_to_rad(75.0)) * 0.41)
			var p2 := o + Vector3(1.75 + cos(deg_to_rad(25.0)) * 0.41, 1.0, -1.35 - sin(deg_to_rad(25.0)) * 0.41)
			r["cabines"] = _solide(n, p1) and _solide(n, p2) and _corps_libre(n, o + Vector3(0.98, 0, -2.0)) and _corps_libre(n, o + Vector3(0.94, 0, -1.4)) and _corps_libre(n, o + Vector3(0.8, 0, -1.05))
		4:
			r["chaudiere"] = _solide(n, Vector3(11.9, 1.4, 2.45)) and _corps_libre(n, Vector3(11.9, 0, 2.9)) and _corps_libre(n, Vector3(12.8, 0, 1.6))
		5, 6:
			var bon := true
			var nb := 0
			for x in n.find_child("Decor3D", true, false).find_children("*", "MeshInstance3D", true, false):
				if x.get_meta("modele", "") == "TerminalLabo":
					nb += 1
					var tr := (x as Node3D).global_transform
					bon = bon and _solide(n, tr * Vector3(0, 1.0, -0.05)) and not _solide(n, tr * Vector3(0, 1.02, 0.2), 0.01)
			r["terminaux%d" % c] = bon and nb >= 2
			if c == 6:
				r["chaise"] = _solide(n, Vector3(57.0, 0.75, 11.29)) and _corps_libre(n, Vector3(57.0, 0, 10.9))
				var b: Bouton = (n as SortieService).extras.etiquette_projecteur
				# Le socle du modèle s'arrête à z = 2,889 : papier et texte doivent être plus au nord.
				r["projecteur"] = b.global_position.z + 0.003 < 2.886 and b.global_position.z > 2.87
		7:
			var haut := AABB()
			var premier := true
			var m := (n as CourSilence).maillage("Comptoir")
			for s in m.get_surface_count():
				for v in m.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
					if v.y > 0.95 and v.y < 1.25:
						haut = AABB(v, Vector3.ZERO) if premier else haut.expand(v)
						premier = false
			r["cour"] = not premier and haut.position.x > -1.03 and haut.end.x < 1.03 and _solide(n, Vector3(105.3, 1.1, -6.6)) and _solide(n, Vector3(105.0, 1.1, 37.0))


func outils() -> void:
	print("-- Mesures, version du jeu, noms des groupes de tests (v62) --")
	# A07 : trois images de 10 ms, une coupure 4 ms après la dernière, puis une image lente à cheval.
	var m: Node = load("res://scripts/mesures.gd").new()
	var chemin := "user://test_mesures_v62.csv"
	m._fichier = FileAccess.open(chemin, FileAccess.WRITE)
	m.actif = true
	m.etape_forcee = "AVANT"
	t.add_child(m)
	m.set_process(false)
	for k in 4:
		m.noter_image(1000000 + k * 10000)
	m.couper_fenetre()
	var vide: bool = m._durees.is_empty() and m._t_image == 0
	m.couper_fenetre()
	m.etape_forcee = "APRES"
	var depart: bool = not m.noter_image(1134000)
	m.noter_image(1144000)
	m.noter_image(1154000)
	m.couper_fenetre()
	m._fichier.close()
	m._fichier = null
	m.actif = false
	m.free()
	var lignes := FileAccess.get_file_as_string(chemin).strip_edges().split("\n")
	DirAccess.remove_absolute(chemin)
	var e: PackedStringArray = str(Mesures.ENTETE).split(";")
	var bon := lignes.size() == 2
	if bon:
		var a := lignes[0].split(";")
		var b := lignes[1].split(";")
		bon = a[e.find("etape")] == "AVANT" and a[e.find("images")] == "3" and a[e.find("fenetre_s")] == "0,030" and a[e.find("fps")] == "100,0"
		bon = bon and b[e.find("etape")] == "APRES" and b[e.find("images")] == "2" and b[e.find("fenetre_s")] == "0,020" and b[e.find("image_max_ms")] == "10,00" and b[e.find("fps")] == "100,0"
	t.ok(bon and vide and depart, "OU01 A07 coupure entre deux étapes : l'image à cheval (104 ms) n'est comptée ni avant ni après ; deux coupures de suite n'écrivent rien de plus")
	# A08 : version et commit.
	var cfg := ConfigFile.new()
	var lu := cfg.load("res://export_presets.cfg") == OK
	var num := VersionJeu.numero()
	var presets := 0
	for s in cfg.get_sections():
		if not s.ends_with(".options"):
			continue
		if cfg.has_section_key(s, "version/code"):
			presets += int(str(cfg.get_value(s, "version/code")) == num and cfg.get_value(s, "version/name") == "0." + num)
		elif cfg.has_section_key(s, "application/file_version"):
			presets += int(cfg.get_value(s, "application/file_version") == "0.%s.0.0" % num and cfg.get_value(s, "application/product_version") == "0.%s.0.0" % num)
	t.ok(lu and num.is_valid_int() and int(num) >= 62 and presets == 3, "OU02 A08 le numéro de version (%s) est le même dans le projet et dans les trois exports" % num)
	var avant = ProjectSettings.get_setting("application/config/commit", "")
	ProjectSettings.set_setting("application/config/commit", "0123456789abcdef")
	var avec := VersionJeu.texte() == "Version %s (commit 0123456)" % num
	var cond := "\n".join(PackedStringArray(Mesures.conditions()))
	avec = avec and cond.contains("version;" + num) and cond.contains("commit;0123456") and cond.contains("msaa_3d;")
	ProjectSettings.set_setting("application/config/commit", "")
	var sans := VersionJeu.texte() == "Version %s (version de travail)" % num and VersionJeu.commit() == "N/A"
	ProjectSettings.set_setting("application/config/commit", avant)
	t.ok(avec and sans, "OU03 A08 le menu et le fichier des conditions de mesure donnent la version et le commit (« version de travail » hors de GitHub)")
	# A12 : un nom de groupe = un seul groupe ; l'ancien nom « sortie » lance toujours les deux.
	var noms: Array = t._groupes().map(func(g): return g[0])
	var uniques := {}
	for x in noms:
		uniques[x] = true
	var anciens := true
	for ancien in t.GROUPES_ANCIENS:
		anciens = anciens and not noms.has(ancien) and t.GROUPES_ANCIENS[ancien].all(func(x): return noms.has(x))
	t.ok(uniques.size() == noms.size() and anciens, "OU04 A12 les %d groupes de tests ont chacun leur nom ; « sortie » reste compris" % noms.size())
