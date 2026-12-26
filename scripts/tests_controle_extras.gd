class_name TestsControleExtras
extends RefCounted
## Tests de la v75 : preuves P91 à P94, gags, sons, annonces et musique du centre de contrôle.
## Groupe « controle75 ».

const FICHIER := "user://test_visite_controle_extras.json"
## D'où l'on atteint chaque chose facultative (au sol).
const PLACES := {
	"Preuve_P91": Vector3(199.9, 0, 7.5), "Preuve_P92": Vector3(196.7, 0, 11.9), "Preuve_P93": Vector3(201.8, 0, 10.4),
	"Preuve_P94": Vector3(216.0, 0, 12.9), "Cafe": Vector3(193.8, 0, 18.3), "Employe": Vector3(193.0, 0, 16.7),
	"Plante": Vector3(196.8, 0, 18.5), "Antenne": Vector3(225.9, 0, 18.0),
}
const GAGS := {"Cafe": "cafe", "Employe": "employe", "Plante": "temoin", "Antenne": "antenne"}

var t: Node
var messages: Array = []
var sous_titres: Array = []
var lus: Array = []


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Centre de contrôle : preuves, gags et sons (v75) --")
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	var chemin_avant := EnigmesControle.CHEMIN
	EnigmesControle.CHEMIN = FICHIER
	EnigmesControle.effacer()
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
	await _annonces()
	_musique()
	await _ecrans()
	Jeu.message.disconnect(_sur_message)
	Jeu.sous_titre.disconnect(_sur_sous_titre)
	Jeu.lecture.disconnect(_sur_lecture)
	EnigmesControle.effacer()
	EnigmesControle.CHEMIN = chemin_avant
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


func _neuf(persistant := false) -> CentreControle:
	var p := CentreControle.new()
	t.add_child(p)
	Jeu.niveau = p
	if persistant:
		p.enigmes.persistant = true
		p.enigmes.reprendre()
	await t._images_physiques(3)
	return p


func _oter(p: CentreControle) -> void:
	p.queue_free()
	await t.get_tree().process_frame


func _agir(p: CentreControle, bouton: String) -> void:
	p.extras._fin_gag = -10.0
	Interaction.utiliser_sur(p.extras.boutons[bouton], null)


func _noeuds(n: Node) -> int:
	var total := 1
	for c in n.get_children():
		total += _noeuds(c)
	return total


func _atteindre() -> void:
	var p := await _neuf()
	for id in EnigmesControle.ETAPES:
		p.valider(id)
	p.ouvrir_porte("entree", false)
	await t.attendre(CentreControle.DUREE_PORTE + 0.2)
	t.ok(p.faits.size() == 7 and p.porte_ouverte("sortie") and p.extras.preuves.is_empty() and p.extras.betises.is_empty(), "CS01 le chapitre se finit sans toucher à une seule chose facultative")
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
			if oeil.distance_to(cible) > 1.5:
				defauts.append("%s : loin (%.2f)" % [nom, oeil.distance_to(cible)])
	t.ok(p.extras.boutons.size() == PLACES.size() and defauts.is_empty(), "CS02 les huit choses facultatives s'atteignent et se visent, debout et assis %s" % [defauts])
	await _oter(p)


func _preuves() -> void:
	var bons := []
	for id in ExtrasControle.PREUVES:
		var p := await _neuf()
		var notes_partie := Jeu.notes.size()
		messages.clear()
		lus.clear()
		_agir(p, "Preuve_" + id)
		_agir(p, "Preuve_" + id)
		bons.append(p.extras.preuves == [id] and messages.size() == 1 and str(messages[0]).contains("1 sur 4") and lus.size() == 2 and lus[0][0] == ExtrasControle.PREUVES[id][0]
			and Jeu.notes.size() == notes_partie and p.faits.is_empty() and (p.extras._lues[id] as Node3D).visible)
		await _oter(p)
	t.ok(bons == [true, true, true, true], "CS03 chaque preuve se trouve seule, une fois, se relit, et ne touche ni la partie ni les énigmes %s" % [bons])


func _gags() -> void:
	var bons := []
	for nom in GAGS:
		var p := await _neuf()
		var avant := _noeuds(p)
		for i in 8:
			p.ambiance._haut_parleur.stop()
			_agir(p, nom)
		await t.attendre(0.1)
		bons.append(p.extras.betises == [GAGS[nom]] and _noeuds(p) == avant and p.extras.cafes <= 3 and p.extras.mois <= 2 and p.faits.is_empty())
		await _oter(p)
	t.ok(bons == [true, true, true, true], "CS04 chaque gag marche seul, huit fois de suite, sans jamais créer d'objet %s" % [bons])
	var p := await _neuf()
	messages.clear()
	for i in 4:
		_agir(p, "Cafe")
	var cafe: bool = str(messages[1]).contains("sans café") and messages[3] == ExtrasControle.FIN_CAFE
	p.extras._fin_gag = Jeu.temps() + 5.0
	messages.clear()
	Interaction.utiliser_sur(p.extras.boutons["Employe"], null)
	var patient := messages.is_empty() and p.extras.mois == 0
	p.arreter_narration()
	var net: bool = (p.extras._boissons[2] as Node3D).visible and not (p.extras._boissons[0] as Node3D).visible
	_agir(p, "Plante")
	var avant_photo: bool = str(messages[-1]).contains("son pot")
	for id in EnigmesControle.ETAPES.slice(0, 4):
		p.valider(id)
	_agir(p, "Plante")
	t.ok(cafe and patient and net and avant_photo and str(messages[-1]).contains("place D"), "CS05 la machine à café s'épuise, une réponse à la fois ; la plante n'avoue qu'après la photo")
	await _oter(p)


func _reprise() -> void:
	EnigmesControle.effacer()
	var p := await _neuf(true)
	for id in EnigmesControle.ETAPES.slice(0, 3):
		p.valider(id)
	p.ouvrir_porte("entree", false)
	await t.attendre(CentreControle.DUREE_PORTE + 0.2)
	_agir(p, "Preuve_P92")
	_agir(p, "Cafe")
	_agir(p, "Cafe")
	_agir(p, "Employe")
	_agir(p, "Plante")
	p.ambiance.dites.append("ecoute")
	p.enigmes.enregistrer()
	await _oter(p)
	p = await _neuf(true)
	var x := p.extras
	t.ok(x.preuves == ["P92"] and x.betises == ["temoin"] and x.cafes == 2 and x.mois == 1 and p.ambiance.dites == ["ecoute"] and (x._boissons[1] as Node3D).visible and x._ecran.text.contains("SANS") and (x._lues["P92"] as Node3D).visible,
		"CS06 les preuves, les gags et les annonces se retrouvent à la reprise")
	await _oter(p)
	EnigmesControle.effacer()
	p = await _neuf()
	for d in [null, 7, {"preuves": ["P94", "P99", 3], "betises": "x", "cafes": 900, "mois": -4, "annonces": [null, "Z"]}]:
		p.extras.restaurer(d)
	t.ok(p.extras.preuves.is_empty() and p.extras.betises.is_empty() and p.extras.cafes == 3 and p.extras.mois == 0 and p.ambiance.dites.is_empty(), "CS07 extras abîmés : ignorés ; une preuve d'un lieu encore fermé n'est pas reprise")
	await _oter(p)


func _sons() -> void:
	var p := await _neuf()
	var a := p.ambiance
	a.set_process(false)
	var manque := []
	for id in AmbianceControle.SOURCES:
		if Sons.flux(AmbianceControle.SOURCES[id][0]) == null:
			manque.append(id)
	for s in ["sfx_cafe", AmbianceControle.ANTENNE[0]]:
		if Sons.flux(s) == null:
			manque.append(s)
	var entendus := {}
	for z in CentreControle.ZONES:
		a.avancer(2.0, z)
		entendus[z] = AmbianceControle.SOURCES.keys().filter(func(id): return a._gains[id] > 0.0)
	t.ok(manque.is_empty() and entendus["postes"] == ["ventilation"] and entendus["relais"] == ["ventilation", "relais"] and entendus["liaison"] == ["ventilation", "antenne"] and entendus["traces"] == ["ventilation"], "CS08 chaque machine ne s'entend que dans sa salle %s" % [manque])
	for id in ["E65", "E66", "E67"]:
		p.valider(id)
	a.avancer(1.0, "cabines")
	var muet: bool = AmbianceControle.SOURCES.keys().all(func(id): return a._gains[id] <= 0.0)
	a.avancer(6.0, "cabines")
	a.avancer(1.0, "cabines")
	t.ok(muet and a._gains["bandes"] > 0.0, "CS09 quand la bande recollée laisse partir la chaise, les machines se taisent, puis reprennent")
	await _oter(p)


func _annonces() -> void:
	var p := await _neuf()
	var a := p.ambiance
	a.set_process(false)
	var fichiers := true
	for id in AmbianceControle.ANNONCES:
		var f := Sons.flux(AmbianceControle.ANNONCES[id][1])
		fichiers = fichiers and f != null and f.get_length() < 9.0
	sous_titres.clear()
	Jeu._fin_message = 0.0
	a.avancer(1.0, "relais")
	var attend := sous_titres.is_empty()
	Jeu.dire("Un message.", 60.0)
	a.avancer(10.0, "relais")
	var poli := sous_titres.is_empty()
	Jeu._fin_message = 0.0
	a.avancer(0.1, "relais")
	var dite: bool = sous_titres.size() == 1 and str(sous_titres[0]).contains("ne pas écouter") and a.dites == ["ecoute"] and a._haut_parleur.bus == "Voix"
	# Pendant l'annonce, un gag attend son tour ; le micro, lui, répond autant qu'on veut.
	var occupe: bool = a.voix_en_cours()
	_agir(p, "Antenne")
	var attendu: bool = not occupe or p.extras.betises.is_empty()
	a._haut_parleur.stop()
	a.avancer(10.0, "postes")
	a.avancer(10.0, "relais")
	var une_fois := sous_titres.size() == (1 if occupe else 2)
	_agir(p, "Antenne")
	t.ok(fichiers and attend and poli and dite and attendu and une_fois and str(sous_titres[-1]).contains("Personne ne parle"), "CS10 les annonces ont leur voix et leur sous-titre, attendent le calme et ne se répètent pas ; le micro répond")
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
	m.chapitre(9)
	m.avancer(m.PREMIERE_ATTENTE + 0.1)
	t.ok(m.morceau() == "mus_controle" and Sons.flux("mus_controle").get_length() > 60.0, "CS11 le morceau du centre de contrôle joue pendant la visite")
	Jeu.visite = false
	Jeu.intro_terminee = intro
	m.arreter(0.05)
	m.avancer(0.2)
	m.queue_free()


func _ecrans() -> void:
	var p := await _neuf()
	Jeu.visite = true
	_agir(p, "Preuve_P93")
	_agir(p, "Plante")
	var menu := Menu.new(null)
	menu.changer_page("carnet")
	var l := menu.entrees().map(func(x): return str(x["texte"]))
	Jeu.visite = false
	var fin := Fin.texte_controle({"duree": 61.0, "lieux": 10, "notes": 3, "aides": 0, "choix": 1, "preuves": 1, "betises": 1})
	t.ok(l.has("Preuves facultatives : 1 sur 4") and l.has("Relire : Papier pincé sur le séchoir") and l.has("Bêtises : 1 sur 4") and fin.contains("Preuves facultatives : 1 sur 4") and fin.contains("Bêtises : 1 sur 4"), "CS12 le carnet et le rapport de fin comptent les preuves et les bêtises")
	var debordent := []
	for x in p.extras.boutons.values():
		for y in (x as Node).find_children("*", "Label3D", true, false):
			if (y as Label3D).font_size * (y as Label3D).pixel_size < 0.019:
				debordent.append((y as Label3D).text.left(20))
	for i in ExtrasControle.EMPLOYES.size():
		p.extras.mois = i
		p.extras.montrer()
		for y in p.extras._employe:
			if (y as Label3D).get_aabb().size.x > 0.49:
				debordent.append((y as Label3D).text)
	for i in ExtrasControle.CAFES.size():
		p.extras.cafes = i + 1
		p.extras.montrer()
		if p.extras._ecran.get_aabb().size.x > 0.48 or p.extras._ecran.get_aabb().size.y > 0.12:
			debordent.append(p.extras._ecran.text)
	t.ok(debordent.is_empty(), "CS13 rien de trop petit, rien ne dépasse de son papier %s" % [debordent])
	await _oter(p)
