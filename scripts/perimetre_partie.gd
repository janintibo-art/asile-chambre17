class_name PartiePerimetre
extends RefCounted
## Chapitre 10 : « Au-delà du périmètre » dans la partie (v80). Même partage que PartieControle : Jeu
## reste seul à lire et à écrire le fichier, et demande ici ce qui est propre à ce chapitre.
##
##   drapeaux            les étapes (s10_e73 à s10_e80) et la fin (chapitre_11)
##   notes, preuves, bêtises, aides, durée, rapport : comme dans les autres chapitres
##   room_state          ce que seul le décor sait (EnigmesPerimetre.etat_decor) : vannes, wagons,
##                       étiquettes, endroit où l'on était, et le courrier reçu en sortant
##
## Deux chemins se font dans l'ordre que l'on veut : le bois puis l'étang, la voie puis la halte.
## Le courrier dépend du choix d'E71 (chapitre 9). Il est lu une fois, à la première sortie, puis gardé
## ici : rejouer le centre de contrôle ne change pas ce qui a déjà été reçu.

const FIN := "chapitre_11"
const CHAINE_FIN := ["chapitre_11", "s10_e73", "s10_e74", "s10_e75", "s10_e76", "s10_e77", "s10_e78", "s10_e79", "s10_e80"]
## Une étape sans celles d'avant est retirée, du début vers la fin (mêmes règles que Perimetre.BORNES).
const ORDRE := [["s10_e74", ["s10_e73"]], ["s10_e75", ["s10_e74"]], ["s10_e76", ["s10_e73"]], ["s10_e77", ["s10_e76"]],
	["s10_e78", ["s10_e75", "s10_e77"]], ["s10_e79", ["s10_e78"]], ["s10_e80", ["s10_e79"]], ["chapitre_11", ["s10_e80"]]]
## Notes données par une étape ; la dernière se trouve sous le banc de l'abribus.
const NOTES_ETAPES := {"C101": "s10_e73", "C102": "s10_e74", "C103": "s10_e75", "C104": "s10_e77", "C105": "s10_e78", "C106": "chapitre_11"}
const COURRIER := DonneesPerimetre.COURRIER

const TITRE_BILAN := "Rapport de sortie — Au-delà du périmètre"
const CONCLUSIONS := "Conclusions : quelqu'un est sorti à 4 h 40. Le registre assure le contraire."
const AVIS_SANS := "Personne n'est sorti. La personne sortie est priée d'en tenir compte."
const AVIS_PREUVES := "Souvenirs de promenade trop précis. À laisser au vestiaire."
const AVIS_BETISES := "Se promène avec sérieux, sauf quand on la regarde."


static func drapeau(id: String) -> String:
	return "s10_" + id.to_lower()


static func faits() -> Array:
	return EnigmesPerimetre.ETAPES.filter(func(id): return Jeu.a(drapeau(id)))


## Le choix d'E71 confirmé au chapitre 9 de cette partie ("" : aucun).
static func choix_du_controle() -> String:
	var bloc = Jeu.blocs.get(9)
	if not bloc is Dictionary or not bloc.get("bilan") is Dictionary:
		return ""
	return courrier_propre(bloc["bilan"].get("choix", ""))


static func courrier_propre(c) -> String:
	return c if c is String and COURRIER.has(c) else ""


## Le courrier de cette sortie : celui déjà reçu, sinon celui que donne le chapitre 9.
static func courrier() -> String:
	var recu := courrier_propre(Jeu.etats_pieces.get("courrier", ""))
	return recu if recu != "" else choix_du_controle()


## L'état du décor avec ce que Jeu garde, au format que le chapitre sait relire.
static func etat_complet() -> Dictionary:
	var d: Dictionary = Jeu.etats_pieces.duplicate(true) if pieces_valides(Jeu.etats_pieces) else {}
	d["version"] = EnigmesPerimetre.VERSION_ETAT
	d["faits"] = faits()
	d["courrier"] = courrier()
	for k in ["duree", "notes", "aides"]:
		d.erase(k)
	var x: Dictionary = d.get("extras", {})
	x["preuves"] = Jeu.preuves.duplicate()
	x["betises"] = Jeu.betises.duplicate()
	d["extras"] = x
	return d


# --- Ce qu'il reste à faire ---------------------------------------------------------------------

static func objectif() -> String:
	return "Chapitre 10 terminé. La suite de l'acte II : à venir." if Jeu.a(FIN) else Perimetre.reste_a_faire(faits())


## L'étape dont l'aide parle : celle du lieu où l'on est, sinon la prochaine. E81 est l'abribus.
static func etape() -> String:
	if Jeu.a(FIN):
		return ""
	var possibles := Perimetre.possibles(faits())
	if possibles.is_empty():
		return "E81"
	var n = Jeu.niveau
	if is_instance_valid(n) and n is Perimetre and (n as Perimetre).is_inside_tree():
		var ici := Perimetre.nom_zone((n as Perimetre).position_joueur())
		for id in possibles:
			if Perimetre.BORNES[id]["zone"] == ici:
				return id
	return possibles[0]


# --- Relecture d'une sauvegarde -----------------------------------------------------------------

## L'état du décor : de bons types et des nombres raisonnables. Ce qui n'a pas de sens est ensuite
## écarté par EnigmesPerimetre.restaurer.
static func pieces_valides(d) -> bool:
	if not d is Dictionary:
		return false
	if (d as Dictionary).is_empty():
		return true
	if not _nombre(d.get("version")) or float(d["version"]) != float(EnigmesPerimetre.VERSION_ETAT):
		return false
	for k in ["sortie", "minutes", "longue_vue", "cap"]:
		if d.has(k) and not _nombre(d[k]) and not (k == "cap" and d[k] == null):
			return false
	for k in ["visites", "ordre"]:
		if not _textes(d.get(k, [])):
			return false
	var chemin = d.get("chemin", [])
	if not chemin is Array or not (chemin as Array).all(_nombre):
		return false
	var voies = d.get("voies", [[], [], [], []])
	if not voies is Array or (voies as Array).size() != EnigmesPerimetre.VOIES.size() or not (voies as Array).all(_textes):
		return false
	var cases = d.get("cases", {})
	if not cases is Dictionary or not _textes(cases.values()):
		return false
	var tailles := {"pos": 2, "vannes": 5, "reperes": 3}
	for k in tailles:
		if d.has(k) and (not d[k] is Array or (d[k] as Array).size() != tailles[k] or not (d[k] as Array).all(_nombre)):
			return false
	if not d.get("courrier", "") is String:
		return false
	var x = d.get("extras", {})
	if not x is Dictionary or not _textes(x.get("annonces", [])):
		return false
	return ["cailloux", "guichet", "ruche"].all(func(k): return not x.has(k) or _nombre(x[k]))


static func _nombre(v) -> bool:
	return (v is float or v is int) and is_finite(float(v)) and absf(float(v)) <= 1000.0


static func _textes(v) -> bool:
	return v is Array and (v as Array).all(func(s): return s is String)


## Étapes qui se contredisent : on garde l'état le plus prudent.
static func normaliser(drapeaux: Dictionary) -> void:
	for c in ORDRE:
		for avant in c[1]:
			if drapeaux.get(c[0], false) and not drapeaux.get(avant, false):
				drapeaux.erase(c[0])


## Après la relecture : les notes suivent les étapes et le courrier (jamais deux fois), une preuve a sa
## note. On lit ici ce que le fichier garde : le décor déjà construit (accueil) est encore vierge.
static func reconcilier() -> void:
	var garder := []
	var vues := {}
	for n in Jeu.notes:
		var id := str(n.get("id", ""))
		var note := _note(id)
		if vues.has(id) or note.is_empty() or (NOTES_ETAPES.has(id) and not Jeu.a(NOTES_ETAPES[id])):
			continue
		vues[id] = true
		garder.append(note)
	for id in NOTES_ETAPES:
		if Jeu.a(NOTES_ETAPES[id]) and not vues.has(id):
			garder.append(_note(id))
	Jeu.notes = garder
	Jeu.preuves = Jeu.preuves.filter(func(id): return DonneesPerimetre.PREUVES.has(id) and vues.has(id))


## La note telle que le jeu l'écrit, ou rien si elle n'existe pas dans cette partie.
static func _note(id: String) -> Dictionary:
	for source in [DonneesPerimetre.PREUVES, DonneesPerimetre.NOTES]:
		if source.has(id):
			return {"id": id, "titre": source[id][0], "texte": source[id][1]}
	var c := courrier()
	if id == DonneesPerimetre.ID_COURRIER and c != "":
		return {"id": id, "titre": DonneesPerimetre.TITRE_COURRIER, "texte": COURRIER[c][0]}
	return {}


# --- Les parties d'avant la v80 -----------------------------------------------------------------

## Vrai si un bloc du centre de contrôle montre le chapitre 9 vraiment fini : toute sa chaîne d'étapes.
static func controle_termine(bloc) -> bool:
	if not bloc is Dictionary or not (bloc as Dictionary).get("flags") is Dictionary:
		return false
	return PartieControle.CHAINE_FIN.all(func(k): return bloc["flags"].get(k, false) == true)


# --- Le rapport ---------------------------------------------------------------------------------

## Ce que le rapport du chapitre ajoute à celui des autres.
static func complement_bilan() -> Dictionary:
	var p := Jeu._pieces_vivantes()
	return {"lieux": (p.get("visites", []) as Array).size(), "courrier": courrier_propre(p.get("courrier", ""))}


static func complement_propre(b: Dictionary) -> Dictionary:
	return {"lieux": clampi(int(EnigmesPavillon._nombre(b.get("lieux"), 0)), 0, Perimetre.ZONES.size()),
		"courrier": courrier_propre(b.get("courrier", ""))}


static func avis(b: Dictionary) -> String:
	var r := PackedStringArray()
	if int(b.get("preuves", 0)) > 0:
		r.append(AVIS_PREUVES)
	if int(b.get("betises", 0)) > 0:
		r.append(AVIS_BETISES)
	return AVIS_SANS if r.is_empty() else " ".join(r)


static func lignes_bilan(b: Dictionary) -> Array:
	var c := complement_propre(b)
	var r := ["Lieux visités : %d sur %d" % [c["lieux"], Perimetre.ZONES.size()], CONCLUSIONS, "Avis du système : « %s »" % avis(b)]
	if c["courrier"] != "":
		r.append(COURRIER[c["courrier"]][1])
	return r
