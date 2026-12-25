class_name TestsPavillonExtras
extends RefCounted
## Tests de la v69 : preuves P81 à P84, gags, sons et annonces du pavillon, et les points B04 à B07
## de l'audit de la v67. Groupe « pavillon69 ».

const FICHIER := "user://test_visite_extras.json"
## D'où l'on atteint chaque chose facultative (au sol).
const PLACES := {
	"Preuve_P81": Vector3(155.45, 0, 11.95), "Preuve_P82": Vector3(147.4, 0, 1.6), "Preuve_P83": Vector3(158.55, 0, 2.2),
	"Preuve_P84": Vector3(162.75, 0, 27.4), "Distributeur": Vector3(145.0, 0, 11.9), "Memoire": Vector3(153.4, 0, 5.3),
	"Tampon": Vector3(168.0, 0, 16.7), "Plante": Vector3(146.2, 0, 10.4),
}
const GAGS := {"Distributeur": "felicitations", "Memoire": "table", "Tampon": "tampon", "Plante": "plante"}

var t: Node
var messages: Array = []
var sous_titres: Array = []
var lus: Array = []


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Pavillon condamné : preuves, gags et sons (v69) --")
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	var chemin_avant := EnigmesPavillon.CHEMIN
	EnigmesPavillon.CHEMIN = FICHIER
	EnigmesPavillon.effacer()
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
	await _facultatif()
	await _reprise()
	await _panne()
	await _coherence()
	await _sons()
	await _annonces()
	_musique()
	await _ecrans()
	Jeu.message.disconnect(_sur_message)
	Jeu.sous_titre.disconnect(_sur_sous_titre)
	Jeu.lecture.disconnect(_sur_lecture)
	EnigmesPavillon.effacer()
	EnigmesPavillon.CHEMIN = chemin_avant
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


func _neuf(persistant := false) -> Pavillon:
	var p := Pavillon.new()
	t.add_child(p)
	Jeu.niveau = p
	if persistant:
		p.enigmes.persistant = true
		p.enigmes.reprendre()
	await t._images_physiques(3)
	return p


func _oter(p: Pavillon) -> void:
	p.queue_free()
	await t.get_tree().process_frame


func _agir(p: Pavillon, bouton: String) -> void:
	p.extras._fin_gag = -10.0
	Interaction.utiliser_sur(p.extras.boutons[bouton], null)


func _tout_ouvrir(p: Pavillon) -> void:
	for id in EnigmesPavillon.ETAPES:
		p.valider(id)
	p.ouvrir_porte("entree", false)
	await t.attendre(Pavillon.DUREE_PORTE + 0.2)


func _noeuds(n: Node) -> int:
	var total := 1
	for c in n.get_children():
		total += _noeuds(c)
	return total


func _atteindre() -> void:
	var p := await _neuf()
	await _tout_ouvrir(p)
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
				defauts.append("%s (%.2f)" % [nom, yeux])
			if oeil.distance_to(cible) > 1.45:
				defauts.append("%s : loin (%.2f)" % [nom, oeil.distance_to(cible)])
	t.ok(p.extras.boutons.size() == PLACES.size() and defauts.is_empty(), "PX01 les huit choses facultatives s'atteignent et se visent, debout et assis %s" % [defauts])
	await _oter(p)


func _preuves() -> void:
	var bons := []
	for id in ExtrasPavillon.PREUVES:
		var p := await _neuf()
		var notes_partie := Jeu.notes.size()
		messages.clear()
		lus.clear()
		_agir(p, "Preuve_" + id)
		_agir(p, "Preuve_" + id)
		await t.attendre(0.55)
		bons.append(p.extras.preuves == [id] and messages.size() == 1 and str(messages[0]).contains("1 sur 4") and lus.size() == 2 and lus[0][0] == ExtrasPavillon.PREUVES[id][0]
			and Jeu.notes.size() == notes_partie and p.faits.is_empty() and (p.extras._lues[id] as Node3D).visible)
		if id == "P84":
			var tiroir: Vector3 = p.extras._tiroir.position
			bons.append(is_equal_approx(tiroir.x, ExtrasPavillon._place_tiroir(1.0).origin.x))
		await _oter(p)
	t.ok(bons == [true, true, true, true, true], "PX02 chaque preuve se trouve seule, une fois, se relit, et ne touche ni la partie ni les énigmes %s" % [bons])


func _gags() -> void:
	var bons := []
	for nom in GAGS:
		var p := await _neuf()
		var avant := _noeuds(p)
		for i in 8:
			_agir(p, nom)
		await t.attendre(0.1)
		bons.append(p.extras.betises == [GAGS[nom]] and _noeuds(p) == avant and p.extras.tickets <= 3 and p.extras.marques <= 3 and p.faits.is_empty())
		await _oter(p)
	t.ok(bons == [true, true, true, true], "PX03 chaque gag marche seul, huit fois de suite, sans jamais créer d'objet %s" % [bons])
	var p := await _neuf()
	messages.clear()
	for i in 4:
		_agir(p, "Tampon")
	var aveu: bool = str(messages[2]).contains("TAMPON NON CONFORME") and str(messages[3]).contains("numéro")
	p.extras._fin_gag = Jeu.temps() + 5.0
	messages.clear()
	Interaction.utiliser_sur(p.extras.boutons["Distributeur"], null)
	var patient := messages.is_empty() and p.extras.tickets == 0
	# Arrêt net : tout est tout de suite à sa place finale.
	_agir(p, "Distributeur")
	_agir(p, "Memoire")
	p.arreter_narration()
	var net: bool = p.extras._brevet.visible and p.extras._brevet.scale.is_equal_approx(Vector3.ONE) and p.extras._tampon.position.is_equal_approx(ExtrasPavillon.REPOS_TAMPON) and (p.extras._marques[2] as Node3D).visible
	t.ok(aveu and patient and net, "PX04 le tampon se dénonce à la troisième empreinte ; une réponse à la fois ; l'arrêt est immédiat")
	await _oter(p)


func _facultatif() -> void:
	var p := await _neuf()
	await _tout_ouvrir(p)
	t.ok(p.faits.size() == 7 and p.porte_ouverte("sortie") and p.extras.preuves.is_empty() and p.extras.betises.is_empty(), "PX05 le pavillon se finit sans toucher à une seule chose facultative")
	await _oter(p)


func _reprise() -> void:
	EnigmesPavillon.effacer()
	var p := await _neuf(true)
	p.ouvrir_porte("entree", false)
	_agir(p, "Preuve_P81")
	_agir(p, "Distributeur")
	_agir(p, "Distributeur")
	_agir(p, "Tampon")
	_agir(p, "Memoire")
	p.ambiance.dites.append("programme")
	p.visites = {"sas_cour": true, "reception": true}
	p.enigmes.enregistrer()
	await _oter(p)
	p = await _neuf(true)
	var x := p.extras
	var bon: bool = x.preuves == ["P81"] and x.betises == ["felicitations", "table"] and x.tickets == 2 and x.marques == 1 and p.ambiance.dites == ["programme"]
	bon = bon and (x._tickets[1] as Node3D).visible and not (x._tickets[2] as Node3D).visible and x._brevet.visible and (x._marques[0] as Node3D).visible
	t.ok(bon, "PX06 les preuves, les gags et les annonces se retrouvent à la reprise")
	await _oter(p)
	EnigmesPavillon.effacer()
	p = await _neuf()
	for d in [null, 7, {"preuves": ["P84", "P99", 3], "betises": "x", "tickets": 900, "marques": -4, "annonces": [null, "Z"]}]:
		p.extras.restaurer(d)
	t.ok(p.extras.preuves.is_empty() and p.extras.betises.is_empty() and p.extras.tickets == 3 and p.extras.marques == 0 and p.ambiance.dites.is_empty(), "PX07 extras abîmés : ignorés ; une preuve d'un lieu encore fermé n'est pas reprise")
	await _oter(p)


## B04 : le disque refuse l'écriture (un dossier porte le nom du fichier temporaire).
func _panne() -> void:
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.poser("cle")
	Jeu.sauvegarder()
	var partie := FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE)
	Jeu.commencer_visite()
	EnigmesPavillon.effacer()
	var p := await _neuf(true)
	var sain: bool = p.enigmes.gardee() and not p.enigmes.echec
	var avant := FileAccess.get_file_as_string(FICHIER)
	DirAccess.make_dir_absolute(FICHIER + ".tmp")
	messages.clear()
	var refus := [p.enigmes.enregistrer(), p.enigmes.enregistrer(), p.enigmes.gardee()]
	var prevenu := messages.size() == 1 and str(messages[0]).contains("n'a pas pu être enregistrée")
	var intact := FileAccess.get_file_as_string(FICHIER) == avant and FileAccess.get_file_as_string(Jeu.CHEMIN_SAUVEGARDE) == partie
	DirAccess.remove_absolute(FICHIER + ".tmp")
	var retour := p.enigmes.enregistrer() and not p.enigmes.echec and messages.size() == 2
	t.ok(sain and refus == [false, false, false] and prevenu and intact and retour and partie != "", "PX08 B04 écriture refusée : le joueur est prévenu une fois, rien n'est perdu, et cela repart tout seul")
	await _oter(p)
	EnigmesPavillon.effacer()
	Jeu.finir_visite()


## B05 : états croisés impossibles dans le fichier.
func _coherence() -> void:
	var p := await _neuf()
	var e := p.enigmes
	# Une étape faite avec de mauvaises pièces : la bonne solution, et aucune pièce perdue.
	e.restaurer({"version": 1, "faits": ["E57", "E60"], "tour": 2, "choix": 3, "marque": 2, "cases": {"E57_9H": "E57_JEU", "E57_11H": "E57_CHANSON", "E62_VU": "E62_PAGE", "E58_1": "E58_TASSE", "E58_2": "E58_TASSE"}})
	var perdues := []
	for id in e.pieces:
		if (e.pieces[id] as Objet).consomme != (e.contenu.find_key(id) != null):
			perdues.append(id)
	var juste: bool = e.contenu.get("E57_9H") == "E57_CHANSON" and e.contenu.get("E57_15H") == "E57_JEU" and e.contenu.get("E58_1") == "E58_TASSE" and not e.contenu.has("E58_2") and not e.contenu.has("E62_VU")
	t.ok(perdues.is_empty() and juste and e.tour == 0 and e.choix == -1 and e.marque == -1, "PX09 B05 fichier contradictoire : solutions remises d'aplomb, aucune pièce ne disparaît, rien d'avance %s" % [perdues])
	await _oter(p)
	# Au milieu de la certification, avec un choix pas encore confirmé, et le regard gardé.
	EnigmesPavillon.effacer()
	p = await _neuf(true)
	e = p.enigmes
	for id in ["E57", "E58", "E59", "E60", "E61", "E62"]:
		p.valider(id)
	e.choisir(1)
	e.confirmer_choix()
	e.choisir(2)
	p.ouvrir_porte("entree", false)
	p.lire_cap = func(): return 1.25
	var corps = t._corps_test(Vector3(171.0, 0, 14.5))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(4)
	e.enregistrer()
	corps.queue_free()
	await _oter(p)
	p = await _neuf(true)
	var milieu: bool = p.enigmes.tour == 1 and p.enigmes.choix == 2 and is_equal_approx(p.cap_depart, 1.25) and p.depart.distance_to(Vector3(171.0, 0, 14.5)) < 0.05
	t.ok(milieu and p.enigmes.confirmer_choix() and p.enigmes.tour == 2, "PX10 reprise entre deux affirmations : le tour, le choix et la direction du regard sont gardés")
	await _oter(p)
	EnigmesPavillon.effacer()


func _sons() -> void:
	var p := await _neuf()
	var a := p.ambiance
	a.set_process(false)
	var manque := []
	for id in AmbiancePavillon.SOURCES:
		if Sons.flux(AmbiancePavillon.SOURCES[id][0]) == null:
			manque.append(id)
	var entendus := {}
	for z in Pavillon.ZONES:
		a.avancer(2.0, z)
		entendus[z] = AmbiancePavillon.SOURCES.keys().filter(func(id): return a._gains[id] > 0.0)
	t.ok(manque.is_empty() and entendus["salon"] == ["ventilation"] and entendus["atelier"] == ["ventilation", "papier_atelier"] and entendus["observation"] == ["ventilation"], "PX11 chaque machine ne s'entend que dans ses lieux %s" % [manque])
	p.valider("E57")
	p.valider("E60")
	p.enigmes.projeter(1)
	var chaise: bool = p.enigmes.image == 0 and a._silence > 0.0
	a.avancer(1.0, "observation")
	var muet: bool = AmbiancePavillon.SOURCES.keys().all(func(id): return a._gains[id] <= 0.0) and (p.enigmes._images[1] as Node3D).visible
	p.enigmes.projeter(0)
	a._silence = 0.0
	a.avancer(1.0, "observation")
	var tourne: bool = a._gains["projecteur"] > 0.0
	p.enigmes.basculer_pause()
	a.avancer(1.0, "observation")
	var arrete: bool = a._gains["projecteur"] <= 0.0 and a._gains["ventilation"] > 0.0
	p.enigmes.basculer_pause()
	a.avancer(1.0, "atelier")
	t.ok(chaise and muet and tourne and arrete and a._gains["projecteur"] <= 0.0, "PX12 B06 le projecteur tourne avec la scène, s'arrête en pause et hors de la pièce ; tout se tait quand la chaise part")
	await _oter(p)


func _annonces() -> void:
	var p := await _neuf()
	var a := p.ambiance
	a.set_process(false)
	var fichiers := true
	for id in AmbiancePavillon.ANNONCES:
		var f := Sons.flux(AmbiancePavillon.ANNONCES[id][1])
		fichiers = fichiers and f != null and f.get_length() < 9.0
	sous_titres.clear()
	Jeu._fin_message = 0.0
	a.avancer(1.0, "atelier")
	var attend := sous_titres.is_empty()
	Jeu.dire("Un message.", 60.0)
	a.avancer(10.0, "atelier")
	var poli := sous_titres.is_empty()
	Jeu._fin_message = 0.0
	a.avancer(0.1, "atelier")
	var dite: bool = sous_titres.size() == 1 and str(sous_titres[0]).contains("doit être programmée") and a.dites == ["programme"] and a._haut_parleur.bus == "Voix"
	a._haut_parleur.stop()
	a.avancer(10.0, "activites")
	a.avancer(10.0, "reception")
	a.avancer(10.0, "atelier")
	t.ok(fichiers and attend and poli and dite and sous_titres.size() == 1, "PX13 les annonces ont leur voix et leur sous-titre, attendent le calme et ne se répètent pas")
	await _oter(p)


## B07, et la musique de la visite. Un second gestionnaire, avancé à la main.
func _musique() -> void:
	var m: Node = load("res://scripts/musique.gd").new()
	t.add_child(m)
	m.set_process(false)
	m.active = true
	m._jouer_court("mus_decouverte", m.DB_DECOUVERTE)
	m.avancer(0.1)
	var plein: float = m._court.volume_db
	Jeu.afficher_sous_titre("Haut-parleur : essai.", 4.0)
	for k in 10:
		m.avancer(0.1)
	var baisse: bool = is_equal_approx(m._court.volume_db, plein + m.BAISSE_VOIX)
	m.arreter(0.5)
	for k in 10:
		m.avancer(0.1)
	t.ok(baisse and m._court.stream == null, "PX14 B07 un motif déjà commencé baisse quand une voix arrive, et s'éteint avec le reste")
	Jeu.niveau = null
	Jeu.visite = true
	var intro: bool = Jeu.intro_terminee
	Jeu.intro_terminee = false
	m.chapitre(8)
	m.avancer(m.PREMIERE_ATTENTE + 0.1)
	var joue: String = m.morceau()
	m.faire_silence(5.0)
	for k in 20:
		m.avancer(1.0)
	var silence: String = m.morceau()
	for k in 10:
		m.avancer(1.0)
	t.ok(joue == "mus_pavillon" and silence == "" and m.morceau() == "mus_pavillon", "PX15 la valse du pavillon joue pendant la visite, se tait avec la chaise, puis revient")
	Jeu.visite = false
	Jeu.intro_terminee = intro
	m.arreter(0.05)
	m.avancer(0.2)
	m.queue_free()


func _ecrans() -> void:
	var p := await _neuf()
	Jeu.visite = true
	_agir(p, "Preuve_P83")
	_agir(p, "Plante")
	var menu := Menu.new(null)
	menu.changer_page("carnet")
	var l := menu.entrees().map(func(x): return str(x["texte"]))
	Jeu.visite = false
	var carnet: bool = l.has("Preuves facultatives : 1 sur 4") and l.has("Relire : Copie annotée") and l.has("Bêtises : 1 sur 4")
	var avec := Fin.texte_visite(60, 9, 9, 1, p.extras.betises)
	var sans := Fin.texte_visite(60, 9, 9)
	t.ok(carnet and avec.contains("1 sur 4") and avec.contains("administrativement conformes") and not sans.contains("administrativement"), "PX16 le carnet et l'écran de fin comptent les preuves et les bêtises de la visite")
	var debordent := []
	for x in p.extras.boutons.values():
		for y in (x as Node).find_children("*", "Label3D", true, false):
			if (y as Label3D).font_size * (y as Label3D).pixel_size < 0.012:
				debordent.append((y as Label3D).text.left(20))
	for i in ExtrasPavillon.TICKETS.size():
		var a: Vector3 = ((p.extras._tickets[i] as Node).find_children("*", "Label3D", true, false)[0] as Label3D).get_aabb().size
		if a.x > 0.148 or a.y > 0.11:
			debordent.append("ticket %d %s" % [i, a])
	for l3 in p.extras._marques:
		if (l3 as Label3D).get_aabb().size.x > 0.3:
			debordent.append("empreinte")
	t.ok(debordent.is_empty(), "PX17 rien de trop petit, rien ne dépasse de son papier %s" % [debordent])
	await _oter(p)
