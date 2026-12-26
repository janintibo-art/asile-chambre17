class_name TestsPerimetreExtras
extends RefCounted
## Tests de la v79 : preuves P101 à P104, bêtises, sons, pas, annonces et musique d'« Au-delà du
## périmètre ». Groupe « perimetre79 ».

const FICHIER := "user://test_visite_perimetre_extras.json"
## D'où l'on atteint chaque chose facultative (au sol).
const PLACES := {
	"Preuve_P101": Vector3(253.4, 0, 9.4), "Preuve_P102": Vector3(254.3, 0, -4.4), "Preuve_P103": Vector3(277.1, 0, 27.3),
	"Preuve_P104": Vector3(294.0, 0, 18.1), "Caillou": Vector3(269.9, 0, 0.8), "Guichet": Vector3(272.3, 0, 25.0),
	"Ruche": Vector3(270.3, 0, 10.0), "Interphone": Vector3(306.0, 0, 12.3),
}
const GAGS := {"Caillou": "caillou", "Guichet": "guichet", "Ruche": "ruche", "Interphone": "interphone"}
## Largeur (m) que les textes ne doivent pas dépasser.
const LARGEURS := {"Preuve_P101": 0.41, "Preuve_P103": 0.41, "Preuve_P104": 0.36, "Preuve_P102": 0.29, "Ruche": 0.41, "Caillou": 0.35, "Interphone": 0.19}

var t: Node
var messages: Array = []
var sous_titres: Array = []
var lus: Array = []


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Au-delà du périmètre : preuves, bêtises et sons (v79) --")
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	var chemin_avant := EnigmesPerimetre.CHEMIN
	EnigmesPerimetre.CHEMIN = FICHIER
	EnigmesPerimetre.effacer()
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.message.connect(_sur_message)
	Jeu.sous_titre.connect(_sur_sous_titre)
	Jeu.lecture.connect(_sur_lecture)
	await _atteindre()
	await _preuves()
	await _gags()
	await _reprise()
	await _sons()
	await _pas()
	await _annonces()
	_musique()
	await _ecrans()
	Jeu.message.disconnect(_sur_message)
	Jeu.sous_titre.disconnect(_sur_sous_titre)
	Jeu.lecture.disconnect(_sur_lecture)
	EnigmesPerimetre.effacer()
	EnigmesPerimetre.CHEMIN = chemin_avant
	Jeu.en_vr = vr_avant
	Jeu.niveau = niveau_avant if is_instance_valid(niveau_avant) else null
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


func _sur_message(texte: String, _duree: float) -> void:
	messages.append(texte)


func _sur_sous_titre(texte: String, _duree: float) -> void:
	sous_titres.append(texte)


func _sur_lecture(titre: String, texte: String) -> void:
	lus.append([titre, texte])


func _neuf(persistant := false) -> Perimetre:
	var p := Perimetre.new()
	t.add_child(p)
	Jeu.niveau = p
	if persistant:
		p.enigmes.persistant = true
		p.enigmes.reprendre()
	await t._images_physiques(3)
	return p


func _oter(p: Perimetre) -> void:
	p.queue_free()
	await t.get_tree().process_frame


func _agir(p: Perimetre, bouton: String) -> void:
	p.extras._fin_gag = -10.0
	Interaction.utiliser_sur(p.extras.boutons[bouton], null)


func _noeuds(n: Node) -> int:
	var total := 1
	for c in n.get_children():
		total += _noeuds(c)
	return total


func _atteindre() -> void:
	var p := await _neuf()
	for id in EnigmesPerimetre.ETAPES:
		p.valider(id)
	p.ouvrir_porte("dehors", false)
	await t.attendre(Perimetre.DUREE_PORTE + 0.2)
	t.ok(p.faits.size() == 8 and p.porte_ouverte("route") and p.extras.preuves.is_empty() and p.extras.betises.is_empty(), "PS01 le chapitre se finit sans toucher à une seule chose facultative")
	await t._images_physiques(3)
	var espace: PhysicsDirectSpaceState3D = p.get_world_3d().direct_space_state
	var defauts := []
	for nom in p.extras.boutons:
		var b: Bouton = p.extras.boutons[nom]
		var place: Vector3 = PLACES[nom]
		if not p.volume_libre(place) or not p.destination_permise(place):
			defauts.append("%s : place" % nom)
		var cible: Vector3 = b.global_transform * (b.find_children("*", "CollisionShape3D", true, false)[0] as CollisionShape3D).position
		for yeux in [1.6, 1.15]:
			var oeil := Vector3(place.x, yeux, place.z)
			var q := PhysicsRayQueryParameters3D.create(oeil, oeil + (cible - oeil) * 1.1, Interaction.MASQUE_MONDE | Interaction.MASQUE_INTERACTIFS)
			var r := espace.intersect_ray(q)
			if r.is_empty() or r["collider"] != b:
				defauts.append("%s (%.2f) %s" % [nom, yeux, "" if r.is_empty() else str(r["collider"].name)])
			if oeil.distance_to(cible) > 1.6:
				defauts.append("%s : loin (%.2f)" % [nom, oeil.distance_to(cible)])
	t.ok(p.extras.boutons.size() == PLACES.size() and defauts.is_empty(), "PS02 les huit choses facultatives s'atteignent et se visent, debout et assis %s" % [defauts])
	await _oter(p)


func _preuves() -> void:
	var p := await _neuf()
	var bons := []
	var notes_partie := Jeu.notes.size()
	for id in ExtrasPerimetre.PREUVES:
		p.extras.preuves.clear()
		p.extras.montrer()
		messages.clear()
		lus.clear()
		_agir(p, "Preuve_" + id)
		_agir(p, "Preuve_" + id)
		bons.append(p.extras.preuves == [id] and messages.size() == 1 and str(messages[0]).contains("1 sur 4") and lus.size() == 2 and lus[0][0] == ExtrasPerimetre.PREUVES[id][0]
			and Jeu.notes.size() == notes_partie and p.faits.is_empty() and p.enigmes.notes.is_empty() and (p.extras._lues[id] as Node3D).visible)
	t.ok(bons == [true, true, true, true], "PS03 chaque preuve se trouve seule, une fois, se relit, et ne touche ni la partie ni les énigmes %s" % [bons])
	await _oter(p)


func _gags() -> void:
	var p := await _neuf()
	var bons := []
	for nom in GAGS:
		p.extras.betises.clear()
		var avant := _noeuds(p)
		for i in 9:
			p.ambiance._haut_parleur.stop()
			_agir(p, nom)
		await t.attendre(0.1)
		bons.append(p.extras.betises == [GAGS[nom]] and _noeuds(p) == avant and p.extras.cailloux <= 3 and p.extras.guichet <= 3 and p.extras.ruche <= 2 and p.faits.is_empty())
	t.ok(bons == [true, true, true, true], "PS04 chaque bêtise marche seule, neuf fois de suite, sans jamais créer d'objet %s" % [bons])
	await _oter(p)
	p = await _neuf()
	var x := p.extras
	messages.clear()
	_agir(p, "Caillou")
	await t.attendre(0.5)
	var vole: bool = (x._pierres[0] as Node3D).global_position.distance_to(ExtrasPerimetre.PLATEAU) > 0.8
	Interaction.utiliser_sur(x.boutons["Caillou"], null)
	var patient := x.cailloux == 1 and messages.size() == 1
	await t.attendre(0.8)
	var coule: bool = not (x._pierres[0] as Node3D).visible and x._rond.visible
	_agir(p, "Caillou")
	_agir(p, "Caillou")
	var pas_encore: bool = x.betises == ["caillou"]
	await t.attendre(3.4)
	var revenu: bool = (x._pierres[2] as Node3D).visible and (x._pierres[2] as Node3D).position.is_equal_approx(ExtrasPerimetre._place_pierre(2)) and not (x._pierres[1] as Node3D).visible and not x._rond.visible
	_agir(p, "Caillou")
	t.ok(vole and patient and coule and pas_encore and revenu and messages[-1] == ExtrasPerimetre.FIN_CAILLOU, "PS05 le caillou vole, coule, et le troisième revient à sa place ; un seul lancer à la fois %s" % [[vole, patient, coule, pas_encore, revenu]])
	x.cailloux = 0
	_agir(p, "Caillou")
	await t.attendre(0.3)
	p.arreter_narration()
	t.ok(not (x._pierres[0] as Node3D).visible and (x._pierres[1] as Node3D).visible and not x._rond.visible, "PS06 un arrêt en plein vol range tout")
	await _oter(p)


func _reprise() -> void:
	EnigmesPerimetre.effacer()
	var p := await _neuf(true)
	for id in ["E73", "E74"]:
		p.valider(id)
	p.ouvrir_porte("dehors", false)
	await t.attendre(Perimetre.DUREE_PORTE + 0.2)
	_agir(p, "Preuve_P102")
	_agir(p, "Caillou")
	_agir(p, "Guichet")
	_agir(p, "Ruche")
	p.ambiance.dites.append("dehors")
	p.enigmes.enregistrer()
	await _oter(p)
	p = await _neuf(true)
	var x := p.extras
	t.ok(x.preuves == ["P102"] and x.betises == ["ruche"] and x.cailloux == 1 and x.guichet == 1 and x.ruche == 1 and p.ambiance.dites == ["dehors"] and x._pancarte.text == "FERMÉ" and not (x._pierres[0] as Node3D).visible and (x._lues["P102"] as Node3D).visible,
		"PS07 les preuves, les bêtises et les annonces se retrouvent à la reprise")
	# Une visite commencée en v78 n'a pas encore de partie « extras ».
	var d: Dictionary = p.enigmes.etat()
	d.erase("extras")
	await _oter(p)
	p = await _neuf()
	t.ok(p.enigmes.restaurer(d) and p.faits == ["E73", "E74"] and p.extras.preuves.is_empty(), "PS08 une visite commencée avant la v79 continue")
	await _oter(p)
	EnigmesPerimetre.effacer()
	p = await _neuf()
	for d2 in [null, 7, {"preuves": ["P104", "P99", 3], "betises": "x", "cailloux": 900, "guichet": -4, "ruche": "a", "annonces": [null, "Z"]}]:
		p.extras.restaurer(d2)
	t.ok(p.extras.preuves.is_empty() and p.extras.betises.is_empty() and p.extras.cailloux == 3 and p.extras.guichet == 0 and p.extras.ruche == 0 and p.ambiance.dites.is_empty(), "PS09 extras abîmés : ignorés ; une preuve d'un lieu encore fermé n'est pas reprise")
	await _oter(p)


func _sons() -> void:
	var p := await _neuf()
	var a := p.ambiance
	a.set_process(false)
	var manque := []
	for id in AmbiancePerimetre.SOURCES:
		if Sons.flux(AmbiancePerimetre.SOURCES[id][0]) == null:
			manque.append(id)
	for s in ["sfx_plouf", "sfx_abeilles", "sfx_sonnette", "sfx_gresillement", "sfx_choc", "sfx_tissu"]:
		if Sons.flux(s) == null:
			manque.append(s)
	var entendus := {}
	for z in Perimetre.ZONES:
		a.avancer(4.0, z)
		entendus[z] = AmbiancePerimetre.SOURCES.keys().filter(func(id): return a._gains[id] > 0.0)
	var propres: bool = Perimetre.ZONES.keys().all(func(z): return z == "sas" or (entendus[z].has("aube") and entendus[z].size() >= 2))
	t.ok(manque.is_empty() and propres and entendus["sas"] == ["ventilation"] and entendus["halte"] == ["aube", "rails", "horloge"] and entendus["barriere"] == ["aube", "vallee", "projecteur", "grillons"], "PS10 dedans, la ventilation seule ; dehors, l'aube partout et un bruit propre à chaque lieu %s" % [manque])
	a.avancer(4.0, "barriere")
	for id in EnigmesPerimetre.ETAPES:
		p.valider(id)
	a.avancer(2.0, "barriere")
	var muet: bool = AmbiancePerimetre.SOURCES.keys().all(func(id): return a._gains[id] <= 0.0)
	a.avancer(4.0, "barriere")
	a.avancer(2.0, "barriere")
	t.ok(muet and a._gains["aube"] > 0.0 and a._gains["projecteur"] <= 0.0, "PS11 la barrière levée, tout se tait un instant ; l'aube revient, le projecteur coupé non")
	await _oter(p)


## Le bruit des pas : chaque sol le sien, et les autres chapitres gardent le leur.
func _pas() -> void:
	var p := await _neuf()
	var attendus := {Vector3(233, 0, 14): "sfx_pas", Vector3(242, 0, 15): "sfx_pas", Vector3(252, 0, 14): "sfx_pas_gravier", Vector3(256, 0, 0): "sfx_pas_feuilles",
		Vector3(269.5, 0, 4): "sfx_pas_herbe", Vector3(274, 0, -4): "sfx_pas_bois", Vector3(256, 0, 26): "sfx_pas_gravier", Vector3(278, 0, 26): "sfx_pas",
		Vector3(279, 0, 14): "sfx_pas_herbe", Vector3(295, 0, 14): "sfx_pas_bois", Vector3(308, 0, 14): "sfx_pas", Vector3(319, 0, 14): "sfx_pas", Vector3(325, 0, 18): "sfx_pas_herbe"}
	var faux := []
	for q in attendus:
		if Perimetre.son_de_pas(q) != attendus[q]:
			faux.append([q, Perimetre.son_de_pas(q)])
	var variantes: bool = ["herbe", "feuilles", "gravier", "bois"].all(func(g): return Sons.variantes("sfx_pas_" + g).size() == 3)
	var habituel: bool = Sons.variantes("sfx_pas").size() == 4
	await _oter(p)
	Jeu.niveau = null
	Sons.pas(Vector3.ZERO)
	t.ok(faux.is_empty() and variantes and habituel, "PS12 gravier, feuilles, herbe et planches ont chacun leur bruit de pas %s" % [faux])


func _annonces() -> void:
	var p := await _neuf()
	var a := p.ambiance
	a.set_process(false)
	var fichiers := true
	for id in AmbiancePerimetre.ANNONCES:
		var f := Sons.flux(AmbiancePerimetre.ANNONCES[id][1])
		fichiers = fichiers and f != null and f.get_length() < 9.0
	sous_titres.clear()
	Jeu._fin_message = 0.0
	a.avancer(1.0, "carrefour")
	var attend := sous_titres.is_empty()
	Jeu.dire("Un message.", 60.0)
	a.avancer(10.0, "carrefour")
	var poli := sous_titres.is_empty()
	Jeu._fin_message = 0.0
	a.avancer(0.1, "carrefour")
	var dite: bool = sous_titres.size() == 1 and str(sous_titres[0]).contains("dehors est fermé") and a.dites == ["dehors"] and a._haut_parleur.bus == "Voix"
	var occupe: bool = a.voix_en_cours()
	_agir(p, "Interphone")
	var attendu: bool = not occupe or p.extras.betises.is_empty()
	a._haut_parleur.stop()
	a.avancer(10.0, "bois")
	a.avancer(10.0, "carrefour")
	var une_fois := sous_titres.size() == (1 if occupe else 2)
	_agir(p, "Interphone")
	t.ok(fichiers and attend and poli and dite and attendu and une_fois and str(sous_titres[-1]).begins_with("Interphone") and str(sous_titres[-1]).contains("personne, dehors"), "PS13 les annonces ont leur voix et leur sous-titre, attendent le calme et ne se répètent pas ; l'interphone répond")
	await _oter(p)


## La musique de la visite : un second gestionnaire, avancé à la main.
func _musique() -> void:
	var m: Node = load("res://scripts/musique.gd").new()
	t.add_child(m)
	m.set_process(false)
	m.active = true
	Jeu.niveau = null
	Jeu.visite = true
	var intro: bool = Jeu.intro_terminee
	Jeu.intro_terminee = false
	m.chapitre(Perimetre.CHAPITRE)
	m.avancer(m.PREMIERE_ATTENTE + 0.1)
	t.ok(m.morceau() == "mus_perimetre" and Sons.flux("mus_perimetre").get_length() > 60.0, "PS14 la musique de l'aube joue pendant la visite")
	Jeu.visite = false
	Jeu.intro_terminee = intro
	m.arreter(0.05)
	m.avancer(0.2)
	m.queue_free()


func _ecrans() -> void:
	var p := await _neuf()
	Jeu.visite = true
	_agir(p, "Preuve_P103")
	_agir(p, "Ruche")
	var menu := Menu.new(null)
	menu.changer_page("carnet")
	var l := menu.entrees().map(func(x): return str(x["texte"]))
	Jeu.visite = false
	var fin := Fin.texte_perimetre({"duree": 61.0, "lieux": 11, "notes": 3, "aides": 0, "preuves": 1, "betises": 1})
	t.ok(l.has("Preuves facultatives : 1 sur 4") and l.has("Relire : Compte des billets de la ligne 17") and l.has("Bêtises : 1 sur 4") and fin.contains("Preuves facultatives : 1 sur 4") and fin.contains("Bêtises : 1 sur 4") and not fin.contains("prochaine version"), "PS15 le carnet et le rapport de fin comptent les preuves et les bêtises")
	var defauts := []
	for x in p.extras.boutons.values():
		for y in (x as Node).find_children("*", "Label3D", true, false):
			if (y as Label3D).font_size * (y as Label3D).pixel_size < 0.019:
				defauts.append((y as Label3D).text.left(20))
	for nom in LARGEURS:
		for y in (p.extras.boutons[nom] as Node).find_children("*", "Label3D", true, false):
			if (y as Label3D).get_aabb().size.x > LARGEURS[nom]:
				defauts.append("%s : %s (%.2f)" % [nom, (y as Label3D).text.left(20), (y as Label3D).get_aabb().size.x])
	for i in ExtrasPerimetre.GUICHET.size():
		p.extras.guichet = i
		p.extras.montrer()
		if p.extras._pancarte.get_aabb().size.x > 0.54:
			defauts.append(p.extras._pancarte.text)
	t.ok(defauts.is_empty(), "PS16 rien de trop petit, rien ne dépasse de son papier %s" % [defauts])
	await _oter(p)
