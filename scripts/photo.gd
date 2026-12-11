class_name Photo
extends Objet
## Photographie N04 : la chambre 17 « avant ». Première anomalie facultative :
## après la lecture du miroir, l'image change, mais jamais pendant qu'on la tient.

var recto: MeshInstance3D
var tex_a: Texture2D
var tex_b: Texture2D
var anomalie := false


func construire() -> void:
	id_objet = "N04"
	nom = "Photographie"
	titre_lecture = "Photographie"
	texte_lecture = "Au dos : « 17 — avant » et une date à moitié effacée.\nLa photo montre cette chambre, propre, éclairée, presque accueillante."
	note_id = "N04"
	est_papier = true
	mass = 0.05
	tex_a = _charger("res://textures/photo_avant.png", false)
	tex_b = _charger("res://textures/photo_avant_b.png", true)
	var cadre := Fab.boite(self, Vector3(0.15, 0.002, 0.10), Vector3.ZERO, Fab.simple("photo_bord", Color("#e6e0cf"), 0.7))
	cadre.name = "Bord"
	recto = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.136, 0.086)
	recto.mesh = q
	recto.rotation_degrees = Vector3(-90, 0, 0)
	recto.position = Vector3(0, 0.0012, 0)
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex_a
	m.roughness = 0.35
	recto.material_override = m
	add_child(recto)
	Fab.texte(self, "17 — avant\n12/0…/19…7", Vector3(0, -0.0012, 0), 28, 0.0006, Vector3(90, 0, 0), Color("#3a3226"))
	var cs := CollisionShape3D.new()
	var f := BoxShape3D.new()
	f.size = Vector3(0.15, 0.01, 0.10)
	cs.shape = f
	add_child(cs)


func _charger(chemin: String, variante: bool) -> Texture2D:
	if ResourceLoader.exists(chemin):
		return load(chemin)
	return ImageTexture.create_from_image(_image_procedurale(variante))


func _image_procedurale(variante: bool) -> Image:
	var w := 272
	var h := 172
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	var base := Color("#b8a27a") if not variante else Color("#c9b68c")
	for y in h:
		for x in w:
			var c := base.darkened(0.25 * float(y) / h)
			if y > h * 0.62:
				c = Color("#8b7a5a") if ((x / 17 + y / 11) % 2 == 0) else Color("#6e5f45")
			img.set_pixel(x, y, c)
	# fenêtre et lit
	img.fill_rect(Rect2i(110, 20, 52, 48), Color("#5d5240"))
	for i in 5:
		img.fill_rect(Rect2i(114 + i * 11, 20, 2, 48), Color("#2e271c"))
	img.fill_rect(Rect2i(20, 85, 80, 30), Color("#e4dcc4"))
	img.fill_rect(Rect2i(20, 80, 4, 40), Color("#3b3326"))
	# cadre : paysage d'un côté, rien de l'autre (le détail qui change)
	if variante:
		img.fill_rect(Rect2i(222, 40, 30, 22), Color("#4c4130"))
	else:
		img.fill_rect(Rect2i(222, 40, 30, 22), Color("#7c8a5c"))
	# grain
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	for i in 3000:
		var x := rng.randi_range(0, w - 1)
		var y := rng.randi_range(0, h - 1)
		img.set_pixel(x, y, img.get_pixel(x, y).darkened(rng.randf_range(0.0, 0.3)))
	return img


func quand_lache() -> void:
	# L'anomalie n'apparaît qu'une fois la photo reposée, après le message du miroir.
	if Jeu.a("miroir_lu") and not anomalie:
		get_tree().create_timer(2.0).timeout.connect(_changer)


func _changer() -> void:
	if tenu or anomalie:
		return
	anomalie = true
	(recto.material_override as StandardMaterial3D).albedo_texture = tex_b
	Jeu.poser("anomalie_photo")


func restaurer_anomalie() -> void:
	if Jeu.a("anomalie_photo"):
		anomalie = true
		(recto.material_override as StandardMaterial3D).albedo_texture = tex_b
