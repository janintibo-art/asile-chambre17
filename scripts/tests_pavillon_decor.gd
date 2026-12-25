class_name TestsPavillonDecor
extends RefCounted
## Tests de la v68 : le vrai décor du pavillon, ses mesures et son parcours. Groupe « pavillon68 ».
## Les fichiers, les tailles et les textes cachés sont vérifiés par le groupe « modeles ».

## Les petites choses collées sur un plateau (registre, tampons) dépassent la boîte solide d'autant.
const SUR_LE_PLATEAU := 0.09

var t: Node


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Pavillon condamné : décor et mesures (v68) --")
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	Jeu.nouvelle_partie()
	var p := await _neuf()
	var solides := p.monde.get_child_count()
	_meubles(p)
	_murs(p)
	_mesures(p)
	await _oter(p)
	await _secours(solides)
	Jeu.en_vr = vr_avant
	Jeu.niveau = niveau_avant if is_instance_valid(niveau_avant) else null
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


func _neuf(fichier := Pavillon.MODELES) -> Pavillon:
	var p := Pavillon.new()
	p.fichier_modeles = fichier
	t.add_child(p)
	Jeu.niveau = p
	await t._images_physiques(3)
	return p


func _oter(p: Pavillon) -> void:
	p.queue_free()
	await t.get_tree().process_frame


func _meubles(p: Pavillon) -> void:
	var defauts := []
	for m in Pavillon.MEUBLES:
		var taille: Vector3 = m[1] if absf(m[5]) != 90.0 else Vector3(m[1].z, m[1].y, m[1].x)
		var boite := AABB(Vector3(-taille.x / 2, 0, -taille.z / 2), taille + Vector3(0, SUR_LE_PLATEAU, 0)).grow(0.003)
		var maillage := p.decor.maillage(m[4])
		if maillage == null or not boite.encloses(maillage.get_aabb()):
			defauts.append("%s sort de sa boîte" % m[3])
		# La façade regarde la pièce : un pas devant elle, on est toujours dans le même lieu.
		var devant := Fab.t_pos(Vector3(m[2].x, 0, m[2].y), Vector3(0, m[5], 0)) * Vector3(0, 0, taille.z / 2 + 0.5)
		if m[3] != "PROJECTEUR" and Pavillon.nom_zone(devant) != m[0]:
			defauts.append("%s tourne le dos à la pièce" % m[3])
	t.ok(defauts.is_empty(), "PD01 chaque meuble tient dans la boîte solide de la maquette et regarde sa pièce %s" % [defauts])
	var dessus := func(nom: String) -> float: return p.decor.maillage(nom).get_aabb().end.y
	var postes := []
	for id in Pavillon.BORNES:
		var a := p.decor.maillage("PvPoste" + id).get_aabb()
		if absf(a.size.z - Pavillon.PROFONDEUR_POSTE) > 0.005 or a.size.x > float(Pavillon.BORNES[id]["largeur"]) + 0.06 or a.position.y < -0.001:
			postes.append(id)
	t.ok(absf(float(dessus.call("PvTableSeance")) - EnigmesPavillon.TABLE_SEANCE.y) < 0.002 and postes.is_empty(), "PD02 la table de la séance et les sept postes gardent les hauteurs et les largeurs des énigmes %s" % [postes])
	var gris := 0
	for x in p.find_children("*", "Label3D", true, false):
		gris += int((x as Label3D).billboard != BaseMaterial3D.BILLBOARD_DISABLED)
	t.ok(gris == 0, "PD03 plus aucun nom de maquette ne flotte au-dessus des meubles")


func _murs(p: Pavillon) -> void:
	var defauts := []
	for h in Pavillon.HABILLAGE:
		var maillage := p.decor.maillage(h[1])
		if maillage == null:
			defauts.append(str(h[1]))
			continue
		var a: AABB = Fab.t_pos(h[2], Vector3(0, h[3], 0)) * maillage.get_aabb()
		if not Pavillon.interieur(h[0]).grow(0.03).encloses(Rect2(a.position.x, a.position.z, a.size.x, a.size.z)):
			defauts.append("%s sort de %s" % [h[1], h[0]])
		# Rien de solide ici : au sol c'est plat, au mur c'est mince.
		if a.size.y > 0.01 and minf(a.size.x, a.size.z) > 0.14:
			defauts.append("%s dépasse trop du mur" % h[1])
		# Pas devant une porte.
		for nom in Pavillon.PORTES:
			var c: Vector3 = Pavillon.PORTES[nom]["centre"]
			if a.size.y > 0.01 and a.grow(0.02).intersects(AABB(c + Vector3(-0.2, 0, -0.2), Vector3(0.4, 2.1, 0.4)).grow(0.0).expand(c + (Vector3(0, 0, 0.7) if absf(float(Pavillon.PORTES[nom]["angle"])) == 90.0 else Vector3(0.7, 0, 0))).expand(c - (Vector3(0, 0, 0.7) if absf(float(Pavillon.PORTES[nom]["angle"])) == 90.0 else Vector3(0.7, 0, 0)))):
				defauts.append("%s devant la porte %s" % [h[1], nom])
	# Deux choses au mur ne se recouvrent pas.
	for i in Pavillon.HABILLAGE.size():
		var x: Array = Pavillon.HABILLAGE[i]
		for j in range(i + 1, Pavillon.HABILLAGE.size()):
			var y: Array = Pavillon.HABILLAGE[j]
			if x[0] == y[0] and (Fab.t_pos(x[2], Vector3(0, x[3], 0)) * p.decor.maillage(x[1]).get_aabb()).intersects(Fab.t_pos(y[2], Vector3(0, y[3], 0)) * p.decor.maillage(y[1]).get_aabb()):
				defauts.append("%s sur %s" % [x[1], y[1]])
	t.ok(defauts.is_empty(), "PD04 cadres, rideaux, horloges et tapis restent dans leur pièce, minces, sans se recouvrir ni gêner une porte %s" % [defauts])
	var murs := {}
	for z in Pavillon.ZONES:
		murs[Pavillon.mur_de(z)] = true
	t.ok(murs.size() >= 6, "PD05 les lieux n'ont pas tous les mêmes murs (%d nuances)" % murs.size())


func _mesures(p: Pavillon) -> void:
	Jeu.fermer_session()
	var m: Node = load("res://scripts/mesures.gd").new()
	t.add_child(m)
	var cond := "\n".join(PackedStringArray(m.conditions()))
	var ici := Mesures.chapitre_mesure()
	var etape := Mesures.etape_mesure()
	p.valider("E57")
	var apres := Mesures.etape_mesure()
	Jeu.niveau = null
	var ailleurs := Mesures.chapitre_mesure()
	Jeu.niveau = p
	m.free()
	t.ok(Jeu.chapitre == 1 and ici == 8 and cond.contains("chapitre;8") and etape == "E57" and apres == "E58" and ailleurs == 1, "PD06 B01 pendant la visite, les mesures disent chapitre 8 et la bonne énigme ; ailleurs, le chapitre de la partie")
	t.ok(Parcours.chapitre_du_parcours(PackedStringArray(["--parcours", "--parcours-pavillon"])) == 8 and not p.enigmes.persistant, "PD07 B02 --parcours-pavillon construit le pavillon, sans toucher au fichier de la visite")


## Sans le fichier des modèles, la maquette grise revient : mêmes solides, mêmes énigmes.
func _secours(solides: int) -> void:
	ManifesteModeles.oublier()
	var p := await _neuf("res://modeles/rien.glb")
	var noms := 0
	for x in p.find_children("*", "Label3D", true, false):
		noms += int((x as Label3D).billboard != BaseMaterial3D.BILLBOARD_DISABLED)
	t.ok(p.monde.get_child_count() == solides and noms == Pavillon.MEUBLES.size() and not ManifesteModeles.manquants.is_empty(), "PD08 modèles absents : la maquette revient, avec les mêmes murs et meubles solides, et c'est signalé")
	ManifesteModeles.oublier()
	await _oter(p)
