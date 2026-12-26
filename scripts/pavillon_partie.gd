class_name PartiePavillon
extends RefCounted
## Chapitre 8 : le pavillon dans la partie (v71, audit de la v67, B10 et V71). Jeu reste seul à lire
## et à écrire le fichier ; il demande ici ce qui est propre à ce chapitre, au lieu de grossir encore.
##
## Qui garde quoi, une seule fois chacun :
##   drapeaux            les étapes (s8_e57 à s8_e63) et la fin (chapitre_9)
##   notes, preuves, bêtises, aides, durée, rapport : comme dans les autres chapitres
##   room_state          ce que seul le décor sait (EnigmesPavillon.etat_decor) : pièces posées,
##                       réglages, étape de la certification, endroit où l'on était
##   campagne.acte2      le choix de l'acte I, figé à l'entrée de la cour : le pavillon le lit, jamais
##                       le chapitre 6 tel qu'il est maintenant
## Les pièces à placer ne sont pas dans les objets essentiels : leur case dit où elles sont, et une
## pièce qui traînait revient à sa place de départ.

const FIN := "chapitre_9"
const CHAINE_FIN := ["chapitre_9", "s8_e57", "s8_e58", "s8_e59", "s8_e60", "s8_e61", "s8_e62", "s8_e63"]
## Une étape sans ses prérequis est retirée, du début vers la fin (mêmes règles que Pavillon.BORNES).
const ORDRE := [["s8_e58", ["s8_e57"]], ["s8_e59", ["s8_e58"]], ["s8_e60", ["s8_e57"]], ["s8_e61", ["s8_e60"]],
	["s8_e62", ["s8_e59", "s8_e61"]], ["s8_e63", ["s8_e62"]], ["chapitre_9", ["s8_e63"]]]
## Notes données par une étape. N93 n'est pas donnée : elle ne peut qu'être lue, après E63.
const NOTES_ETAPES := {"C81": "s8_e59", "C82": "s8_e61", "C83": "s8_e60"}


static func drapeau(id: String) -> String:
	return "s8_" + id.to_lower()


static func faits() -> Array:
	return EnigmesPavillon.ETAPES.filter(func(id): return Jeu.a(drapeau(id)))


## Le choix de l'acte I, vu du pavillon.
static func contexte() -> ContextePavillon:
	return ContextePavillon.depuis_instantane(Jeu.instantane_acte2)


## L'état du décor avec ce que Jeu garde, au format que le pavillon sait relire.
static func etat_complet() -> Dictionary:
	var d: Dictionary = Jeu.etats_pieces.duplicate(true) if pieces_valides(Jeu.etats_pieces) else {}
	d["version"] = EnigmesPavillon.VERSION_ETAT
	d["faits"] = faits()
	d["contexte"] = contexte().priorite
	for k in ["duree", "notes", "aides"]:
		d.erase(k)
	var x: Dictionary = d.get("extras", {})
	x["preuves"] = Jeu.preuves.duplicate()
	x["betises"] = Jeu.betises.duplicate()
	d["extras"] = x
	return d


# --- Ce qu'il reste à faire ---------------------------------------------------------------------

static func objectif() -> String:
	return "Le pavillon est derrière toi : chapitre 9, le centre de contrôle, par l'écran de fin ou le menu Partie." if Jeu.a(FIN) else reste_a_faire(faits())


static func reste_a_faire(faits: Array) -> String:
	if not faits.has("E57"):
		return "Entrer dans la réception et remettre chaque activité à son heure."
	var reste := []
	if not faits.has("E59"):
		reste.append("l'aile nord (activités, puis souvenirs)")
	if not faits.has("E61"):
		reste.append("l'aile sud (atelier, puis observation)")
	if not reste.is_empty():
		return "Visiter " + " et ".join(reste) + (", dans l'ordre que tu veux." if reste.size() == 2 else ".")
	if not faits.has("E62"):
		return "Rejoindre le salon et relier les conclusions au tableau."
	if not faits.has("E63"):
		return "Passer au bureau de validation et répondre au système."
	return "Entrer dans le sas de sortie."


## L'étape à aider : celle du lieu où l'on est si elle est possible, sinon la première à faire.
static func etape() -> String:
	if Jeu.a(FIN):
		return ""
	if Jeu.a("s8_e63"):
		return "E64"
	var n = Jeu.niveau
	if is_instance_valid(n) and n is Pavillon and (n as Pavillon).campagne:
		return (n as Pavillon).enigmes.etape_courante()
	var deja := faits()
	for id in EnigmesPavillon.ETAPES:
		if not deja.has(id) and (Pavillon.BORNES[id]["si"] as Array).all(func(x): return deja.has(x)):
			return id
	return ""


# --- Relecture d'une sauvegarde -----------------------------------------------------------------

## L'état du décor : de bons types et des nombres raisonnables. Ce qui n'a pas de sens (une pièce dans
## la mauvaise case, une étape trop avancée) est ensuite écarté par EnigmesPavillon.restaurer.
static func pieces_valides(d) -> bool:
	if not d is Dictionary:
		return false
	if (d as Dictionary).is_empty():
		return true
	if not _nombre(d.get("version")) or float(d["version"]) != float(EnigmesPavillon.VERSION_ETAT):
		return false
	for k in ["marque", "tour", "choix", "cap"]:
		if d.has(k) and not _nombre(d[k]) and not (k == "cap" and d[k] == null):
			return false
	if not _textes(d.get("visites", [])):
		return false
	var cases = d.get("cases", {})
	if not cases is Dictionary or not _textes(cases.values()):
		return false
	for k in {"pos": 2, "ordre": 4}:
		if d.has(k) and (not d[k] is Array or (d[k] as Array).size() != {"pos": 2, "ordre": 4}[k] or not (d[k] as Array).all(_nombre)):
			return false
	var x = d.get("extras", {})
	if not x is Dictionary or not _textes(x.get("annonces", [])):
		return false
	return ["tickets", "marques"].all(func(k): return not x.has(k) or _nombre(x[k]))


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


## Après la relecture : les notes suivent les étapes et le choix de l'acte I (jamais deux fois), une
## preuve a sa note, et un rapport figé reprend ce choix.
static func reconcilier() -> void:
	var c := contexte()
	var garder := []
	var vues := {}
	for n in Jeu.notes:
		var id := str(n.get("id", ""))
		var sans_etape: bool = (NOTES_ETAPES.has(id) and not Jeu.a(NOTES_ETAPES[id])) or (id == "N93" and not Jeu.a("s8_e63"))
		if vues.has(id) or sans_etape or not (DonneesPavillon.NOTES.has(id) or DonneesPavillon.PREUVES.has(id)):
			continue
		vues[id] = true
		garder.append(_note(id, c))
	for id in NOTES_ETAPES:
		if Jeu.a(NOTES_ETAPES[id]) and not vues.has(id):
			garder.append(_note(id, c))
	Jeu.notes = garder
	Jeu.preuves = Jeu.preuves.filter(func(id): return DonneesPavillon.PREUVES.has(id) and vues.has(id))
	if not Jeu.bilan_fige.is_empty():
		Jeu.bilan_fige["priorite"] = c.priorite


static func _note(id: String, c: ContextePavillon) -> Dictionary:
	if DonneesPavillon.PREUVES.has(id):
		return {"id": id, "titre": DonneesPavillon.PREUVES[id][0], "texte": DonneesPavillon.PREUVES[id][1]}
	return {"id": id, "titre": DonneesPavillon.NOTES[id][0], "texte": EnigmesPavillon.texte_note(id, c)}


# --- Le rapport ---------------------------------------------------------------------------------

## Ce que le rapport du chapitre ajoute à celui des autres.
static func complement_bilan() -> Dictionary:
	var n = Jeu.niveau
	var lieux: int = (n as Pavillon).visites.size() if is_instance_valid(n) and n is Pavillon else (Jeu.etats_pieces.get("visites", []) as Array).size()
	return {"lieux": lieux, "priorite": contexte().priorite}


static func complement_propre(b: Dictionary) -> Dictionary:
	var p = b.get("priorite", "")
	return {"lieux": clampi(int(EnigmesPavillon._nombre(b.get("lieux"), 0)), 0, Pavillon.ZONES.size()),
		"priorite": p if p is String and ContextePavillon.PRIORITES.has(p) else "neutre"}


static func lignes_bilan(b: Dictionary) -> Array:
	var c := complement_propre(b)
	return ["Lieux visités : %d sur %d" % [c["lieux"], Pavillon.ZONES.size()],
		RapportPavillon.CONCLUSIONS,
		"Choix de l'acte I : %s" % ContextePavillon.NOMS[c["priorite"]],
		"Avis du système : « %s »" % RapportPavillon.avis(b),
		ContextePavillon.MARGE[c["priorite"]]]
