class_name TestsPavillonContexte
extends RefCounted
## Tests de la v70 : les trois variantes du pavillon (neutre, témoin, copie) et le rapport figé.
## Groupe « pavillon70 ».

const FICHIER := "user://test_visite_contexte.json"
const RAPPORT := "user://test_rapport_pavillon.json"

var t: Node
var messages: Array = []
var lus: Array = []


func _init(tests: Node) -> void:
	t = tests


func lancer() -> void:
	print("-- Pavillon condamné : trois variantes et rapport (v70) --")
	var niveau_avant = Jeu.niveau
	var vr_avant: bool = Jeu.en_vr
	var visite_avant := EnigmesPavillon.CHEMIN
	var rapport_avant := RapportPavillon.CHEMIN
	EnigmesPavillon.CHEMIN = FICHIER
	RapportPavillon.CHEMIN = RAPPORT
	_effacer()
	if t.ch != null:
		t.ch.queue_free()
		t.ch = null
		await t.get_tree().process_frame
	Jeu.en_vr = false
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()
	Jeu.message.connect(_sur_message)
	Jeu.lecture.connect(_sur_lecture)
	_origine()
	await _memes_regles()
	await _mots()
	await _reprise()
	await _menu()
	await _fin()
	_relire()
	_avis()
	Jeu.message.disconnect(_sur_message)
	Jeu.lecture.disconnect(_sur_lecture)
	_effacer()
	EnigmesPavillon.CHEMIN = visite_avant
	RapportPavillon.CHEMIN = rapport_avant
	Jeu.en_vr = vr_avant
	Jeu.niveau = niveau_avant if is_instance_valid(niveau_avant) else null
	t._effacer_sauvegardes()
	Jeu.nouvelle_partie()


func _effacer() -> void:
	EnigmesPavillon.effacer()
	if FileAccess.file_exists(RAPPORT):
		DirAccess.remove_absolute(RAPPORT)


func _sur_message(texte: String, _duree: float) -> void:
	messages.append(texte)


func _sur_lecture(_titre: String, texte: String) -> void:
	lus.append(texte)


func _neuf(priorite := "neutre", persistant := false) -> Pavillon:
	var p := Pavillon.new()
	p.contexte = ContextePavillon.new(priorite)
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


## Le contexte de la campagne vient de l'instantané, jamais d'une valeur douteuse.
func _origine() -> void:
	var lu := func(d) -> String: return ContextePavillon.depuis_instantane(d).priorite
	var bons := [lu.call({"priorite": "temoin", "source": "chapitre6"}), lu.call({"priorite": "copie", "source": "chapitre6"})]
	var douteux := []
	for d in [null, 3, {}, {"priorite": "temoin"}, {"priorite": "temoin", "source": "migration"}, {"priorite": "autre", "source": "chapitre6"}, {"priorite": 1, "source": "chapitre6"}, {"priorite": "copie", "source": 4}]:
		douteux.append(lu.call(d))
	t.ok(bons == ["temoin", "copie"] and douteux.all(func(x): return x == "neutre"), "RP01 le choix vient de l'instantané de l'acte II ; absent ou douteux, il est neutre %s" % [douteux])
	var ecarts := []
	for table in [ContextePavillon.ENTREE, ContextePavillon.SORTIE, ContextePavillon.AFFICHES, ContextePavillon.TABLEAU, ContextePavillon.MARGE, ContextePavillon.NOMS]:
		if table.keys() != ContextePavillon.PRIORITES or table["temoin"] == table["copie"] or table["temoin"] == table["neutre"]:
			ecarts.append(table)
	t.ok(ecarts.is_empty(), "RP02 chaque phrase existe pour les trois variantes, et diffère")


## Mêmes objets, mêmes places, mêmes réponses, mêmes portes : on compare tout le pavillon.
func _memes_regles() -> void:
	var releves := []
	for prio in ContextePavillon.PRIORITES:
		var p := await _neuf(prio)
		var e := p.enigmes
		var r := {"noeuds": _noeuds(p), "solides": p.monde.get_child_count(), "boutons": e.boutons.keys(), "pieces": e.pieces.keys()}
		var places := []
		for b in e.boutons.values() + e.pieces.values():
			places.append((b as Node3D).position)
		r["places"] = places
		var suite := []
		for id in ["E57", "E60", "E61", "E58", "E59", "E62", "E63"]:
			var bon: bool = p.valider(id)
			suite.append([id, bon, p.objectif(), Pavillon.PORTES.keys().filter(func(n): return p._en_ouverture.has(n) or p.porte_ouverte(n))])
		r["suite"] = suite
		r["cases"] = e.contenu.duplicate()
		r["aides"] = EnigmesPavillon.AIDES.hash()
		releves.append(r)
		await _oter(p)
	t.ok(releves[0] == releves[1] and releves[0] == releves[2] and releves[0]["suite"].all(func(s): return s[1]), "RP03 B14 les trois variantes ont les mêmes objets, réponses, portes et objectifs")


func _noeuds(n: Node) -> int:
	var total := 1
	for c in n.get_children():
		total += _noeuds(c)
	return total


func _mots() -> void:
	var defauts := []
	for prio in ContextePavillon.PRIORITES:
		var p := await _neuf(prio)
		var e := p.enigmes
		var espace: PhysicsDirectSpaceState3D = p.get_world_3d().direct_space_state
		var avant: Bouton = e.boutons["Lire_N93"]
		if avant.visible or avant.peut_activer(null) or avant.collision_layer != 0:
			defauts.append(prio + " : mot de sortie trop tôt")
		messages.clear()
		for id in EnigmesPavillon.ETAPES:
			p.valider(id)
		if ContextePavillon.TABLEAU[prio] != "" and not messages.any(func(m): return str(m).contains(ContextePavillon.TABLEAU[prio].strip_edges())):
			defauts.append(prio + " : tableau")
		p.ouvrir_porte("entree", false)
		await t.attendre(Pavillon.DUREE_PORTE + 0.2)
		lus.clear()
		for m in [["N92", Vector3(143.0, 0, 16.3)], ["N93", Vector3(173.0, 0, 16.3)]]:
			var b: Bouton = e.boutons["Lire_" + m[0]]
			if not p.volume_libre(m[1]) or not p.destination_permise(m[1]):
				defauts.append(m[0] + " : place")
			for yeux in [1.6, 1.15]:
				var oeil := Vector3(m[1].x, yeux, m[1].z)
				var q := PhysicsRayQueryParameters3D.create(oeil, oeil + (b.global_position - oeil) * 1.1, Interaction.MASQUE_MONDE | Interaction.MASQUE_INTERACTIFS)
				var r := espace.intersect_ray(q)
				if r.is_empty() or r["collider"] != b:
					defauts.append("%s caché (%.2f)" % [m[0], yeux])
			var l: Label3D = e._textes[m[0]]
			var taille := l.get_aabb().size
			if taille.x > 0.35 or taille.y > 0.48 or l.font_size * l.pixel_size < 0.012:
				defauts.append("%s %s déborde %s" % [prio, m[0], taille])
			Interaction.utiliser_sur(b, null)
		if lus != [ContextePavillon.ENTREE[prio], ContextePavillon.SORTIE[prio]] or not e.notes.has("N92") or not e.notes.has("N93"):
			defauts.append(prio + " : lecture")
		e.lire("C83")
		if not str(lus[-1]).ends_with(EnigmesPavillon.NOTES["C83"][1] + ContextePavillon.AFFICHES[prio]):
			defauts.append(prio + " : affiches")
		await _oter(p)
	t.ok(defauts.is_empty(), "RP04 les deux mots se lisent debout et assis, tiennent sur leur feuille, et T-06 parle selon le choix %s" % [defauts])


func _reprise() -> void:
	EnigmesPavillon.effacer()
	var p := await _neuf("neutre", true)
	p.valider("E57")
	p.enigmes.essayer_contexte("copie")
	var faits_gardes := p.faits.duplicate()
	await _oter(p)
	p = await _neuf("neutre", true)
	var gardee: bool = p.contexte.priorite == "copie" and p.faits == faits_gardes and (p.enigmes._textes["N92"] as Label3D).text == ContextePavillon.ENTREE["copie"]
	await _oter(p)
	p = await _neuf()
	p.enigmes.restaurer({"version": 1, "faits": ["E57"], "contexte": "chef", "notes": ["N93", "N92"]})
	var douteux: bool = p.contexte.priorite == "neutre" and p.enigmes.notes == ["N92"]
	t.ok(gardee and douteux, "RP05 la variante essayée est reprise avec la visite ; une valeur inconnue redevient neutre")
	await _oter(p)
	EnigmesPavillon.effacer()


## La visite ne prétend jamais connaître la partie, même si celle-ci a un choix.
func _menu() -> void:
	Jeu.instantane_acte2 = {"priorite": "temoin", "methode_g61": "maintenance", "source": "chapitre6"}
	var p := await _neuf()
	var ignore: bool = p.contexte.priorite == "neutre"
	Jeu.visite = true
	var menu := Menu.new(null)
	menu.changer_page("partie")
	var textes := menu.entrees().map(func(x): return str(x["texte"]))
	var propose: bool = textes.has("• Acte I : sans choix connu") and textes.has("Acte I : témoin écouté") and textes.has("Acte I : copie gardée") and not textes.has("Relire le dernier rapport")
	for x in menu.entrees():
		if x["texte"] == "Acte I : témoin écouté":
			x["action"].call()
	var change: bool = p.contexte.priorite == "temoin" and menu.entrees().any(func(x): return x["texte"] == "• Acte I : témoin écouté")
	Jeu.visite = false
	t.ok(ignore and propose and change and Jeu.instantane_acte2["priorite"] == "temoin" and Jeu.instantane_acte2.size() == 3, "RP06 la visite est neutre, son menu essaie les trois variantes, et la partie n'est ni lue ni changée")
	Jeu.instantane_acte2 = {}
	await _oter(p)


func _fin() -> void:
	var p := await _neuf("copie")
	var emis := [0]
	p.fin_visite.connect(func(): emis[0] += 1)
	for id in EnigmesPavillon.ETAPES:
		p.valider(id)
	p.enigmes.aides = {"E57": 2, "E61": 3}
	p.extras.preuves = ["P81", "P84"]
	p.duree = 754.0
	await t.attendre(Pavillon.DUREE_PORTE + 0.2)
	var vide := p.rapport.is_empty()
	var corps = t._corps_test(Vector3(177.0, 0, 14.5))
	corps.add_to_group("corps_joueur")
	await t._images_physiques(5)
	var b := p.rapport.duplicate(true)
	var juste: bool = b.get("etapes") == 7 and b.get("seuil") == true and b.get("aides") == 5 and b.get("preuves") == 2 and b.get("betises") == 0 and b.get("priorite") == "copie" and absf(float(b.get("duree", 0)) - 754.0) < 5.0
	# Après le sas, plus rien ne change le rapport, et la fin ne se déclenche qu'une fois.
	p.enigmes.demander_aide()
	p.extras.trouver("P82")
	p.enigmes.essayer_contexte("temoin")
	await t._images_physiques(5)
	t.ok(vide and juste and p.rapport == b and emis[0] == 1, "RP07 B15 le rapport se fige au passage du sas, une seule fois, et plus rien ne le change %s" % [b])
	var ecran := Fin.entrees_visite(p.rapport)
	var texte := str(ecran[1]["texte"])
	t.ok(texte.contains("7 sur 7, puis le sas") and texte.contains("Aides demandées : 5") and texte.contains("copie gardée") and texte.contains(ContextePavillon.MARGE["copie"]) and texte.contains("ils étaient cinq"), "RP08 l'écran de fin montre le rapport figé, avec la phrase du bon choix")
	corps.queue_free()
	await _oter(p)
	RapportPavillon.ecrire(b)


func _relire() -> void:
	EnigmesPavillon.effacer()
	var b := RapportPavillon.dernier()
	var garde: bool = b.get("aides") == 5 and b.get("priorite") == "copie" and is_equal_approx(b.get("duree", 0.0), b["duree"])
	var refus := []
	for contenu in ["", "[", "[]", "{\"seuil\":false}", "{\"seuil\":1,\"duree\":3}"]:
		_poser(contenu)
		refus.append(RapportPavillon.dernier().is_empty())
	_poser("{\"seuil\":true,\"duree\":\"x\",\"aides\":900,\"preuves\":-3,\"betises\":88,\"lieux\":null,\"priorite\":[]}")
	var borne := RapportPavillon.dernier()
	var sain: bool = borne["aides"] == 21 and borne["preuves"] == 0 and borne["betises"] == 4 and borne["priorite"] == "neutre" and RapportPavillon.texte(borne).length() > 50
	t.ok(garde and refus.all(func(x): return x) and sain, "RP09 le dernier rapport survit à l'effacement de la visite ; un fichier abîmé est ignoré ou remis dans ses bornes %s" % [refus])


func _poser(contenu: String) -> void:
	var f := FileAccess.open(RAPPORT, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()


func _avis() -> void:
	var a := func(p: int, n: int) -> String: return RapportPavillon.avis({"preuves": p, "betises": n})
	t.ok(a.call(0, 0) == RapportPavillon.AVIS_SANS and a.call(1, 0) == RapportPavillon.AVIS_PREUVES and a.call(0, 2) == RapportPavillon.AVIS_BETISES and a.call(4, 4).contains(RapportPavillon.AVIS_PREUVES) and a.call(4, 4).contains(RapportPavillon.AVIS_BETISES), "RP10 l'avis du système change selon les preuves et les bêtises")
