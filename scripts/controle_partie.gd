class_name PartieControle
extends RefCounted
## Chapitre 9 : le centre de contrôle dans la partie (v76). Même partage que PartiePavillon : Jeu reste
## seul à lire et à écrire le fichier, et demande ici ce qui est propre à ce chapitre.
##
##   drapeaux            les étapes (s9_e65 à s9_e71) et la fin (chapitre_10)
##   notes, preuves, bêtises, aides, durée, rapport : comme dans les autres chapitres
##   room_state          ce que seul le décor sait (EnigmesControle.etat_decor) : jetons, bandes et
##                       preuves posés, fils, négatif, choix de l'histoire, endroit où l'on était
## Les pièces à placer ne sont pas dans les objets essentiels : une pièce qui traînait revient à sa
## place de départ.

const FIN := "chapitre_10"
const CHAINE_FIN := ["chapitre_10", "s9_e65", "s9_e66", "s9_e67", "s9_e68", "s9_e69", "s9_e70", "s9_e71"]
## Une étape sans celle d'avant est retirée, du début vers la fin (mêmes règles que CentreControle.BORNES).
const ORDRE := [["s9_e66", ["s9_e65"]], ["s9_e67", ["s9_e66"]], ["s9_e68", ["s9_e67"]], ["s9_e69", ["s9_e68"]],
	["s9_e70", ["s9_e69"]], ["s9_e71", ["s9_e70"]], ["chapitre_10", ["s9_e71"]]]
## Notes données par une étape. C94 n'est pas donnée : elle ne peut qu'être lue, après E71.
const NOTES_ETAPES := {"N99": "s9_e67", "C91": "s9_e68", "C92": "s9_e69", "C93": "s9_e70"}

const TITRE_BILAN := "Rapport de cohérence — Centre de contrôle"
const CONCLUSIONS := "Conclusions : ils étaient cinq, et le compte rendu a été changé à 17 h."
const AVIS_SANS := "Contrôle impossible : la personne contrôlée relit derrière nous."
const AVIS_PREUVES := "Dossier trop complet. Merci d'en perdre une partie."
const AVIS_BETISES := "A sympathisé avec le mobilier de service."
## Le choix d'E71 dans le rapport : [ce que tu as fait, mot ajouté dans la marge].
const CHOIX := {
	"garder": ["les faits gardés avec toi", "Dans la marge : « Une copie manque au classeur. Ne pas la chercher. T-06 »"],
	"transmettre": ["les faits transmis", "Dans la marge : « Réponse reçue de l'extérieur : cinq. T-06 »"],
	"voir": ["un rendez-vous demandé à T-06", "Dans la marge : « Rendez-vous accordé. Heure : non communiquée. T-06 »"],
}


static func drapeau(id: String) -> String:
	return "s9_" + id.to_lower()


static func faits() -> Array:
	return EnigmesControle.ETAPES.filter(func(id): return Jeu.a(drapeau(id)))


## Le choix d'E71 écrit dans cet état du décor. -1 : pas encore confirmé.
static func choix(pieces: Dictionary) -> int:
	return clampi(int(pieces.get("choix", 0)), 0, EnigmesControle.CHOIX.size() - 1) if Jeu.a("s9_e71") else -1


## L'état du décor avec ce que Jeu garde, au format que le centre sait relire.
static func etat_complet() -> Dictionary:
	var d: Dictionary = Jeu.etats_pieces.duplicate(true) if pieces_valides(Jeu.etats_pieces) else {}
	d["version"] = EnigmesControle.VERSION_ETAT
	d["faits"] = faits()
	for k in ["duree", "notes", "aides"]:
		d.erase(k)
	var x: Dictionary = d.get("extras", {})
	x["preuves"] = Jeu.preuves.duplicate()
	x["betises"] = Jeu.betises.duplicate()
	d["extras"] = x
	return d


# --- Ce qu'il reste à faire ---------------------------------------------------------------------

static func objectif() -> String:
	return "Le centre de contrôle est derrière toi : chapitre 10, au-delà du périmètre, par l'écran de fin ou le menu Partie." if Jeu.a(FIN) else reste_a_faire(faits())


static func reste_a_faire(deja: Array) -> String:
	for id in EnigmesControle.ETAPES:
		if not deja.has(id):
			return CentreControle.OBJECTIFS[id]
	return "Entrer dans le dernier sas."


static func etape() -> String:
	if Jeu.a(FIN):
		return ""
	var deja := faits()
	for id in EnigmesControle.ETAPES:
		if not deja.has(id):
			return id
	return "E72"


# --- Relecture d'une sauvegarde -----------------------------------------------------------------

## L'état du décor : de bons types et des nombres raisonnables. Ce qui n'a pas de sens est ensuite
## écarté par EnigmesControle.restaurer.
static func pieces_valides(d) -> bool:
	if not d is Dictionary:
		return false
	if (d as Dictionary).is_empty():
		return true
	if not _nombre(d.get("version")) or float(d["version"]) != float(EnigmesControle.VERSION_ETAT):
		return false
	for k in ["place", "gardee", "choix", "cap"]:
		if d.has(k) and not _nombre(d[k]) and not (k == "cap" and d[k] == null):
			return false
	if not _textes(d.get("visites", [])):
		return false
	var cases = d.get("cases", {})
	if not cases is Dictionary or not _textes(cases.values()):
		return false
	var tailles := {"pos": 2, "fils": 4, "negatif": 3, "natures": 6}
	for k in tailles:
		if d.has(k) and (not d[k] is Array or (d[k] as Array).size() != tailles[k] or not (d[k] as Array).all(_nombre)):
			return false
	var x = d.get("extras", {})
	if not x is Dictionary or not _textes(x.get("annonces", [])):
		return false
	return ["cafes", "mois"].all(func(k): return not x.has(k) or _nombre(x[k]))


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


## Après la relecture : les notes suivent les étapes et le choix (jamais deux fois), une preuve a sa
## note. On lit ici ce que le fichier garde : le décor déjà construit (accueil) est encore vierge.
static func reconcilier() -> void:
	var garder := []
	var vues := {}
	for n in Jeu.notes:
		var id := str(n.get("id", ""))
		var sans_etape: bool = (NOTES_ETAPES.has(id) and not Jeu.a(NOTES_ETAPES[id])) or (id == "C94" and not Jeu.a("s9_e71"))
		if vues.has(id) or sans_etape or not (DonneesControle.NOTES.has(id) or DonneesControle.PREUVES.has(id)):
			continue
		vues[id] = true
		garder.append(_note(id))
	for id in NOTES_ETAPES:
		if Jeu.a(NOTES_ETAPES[id]) and not vues.has(id):
			garder.append(_note(id))
	Jeu.notes = garder
	Jeu.preuves = Jeu.preuves.filter(func(id): return DonneesControle.PREUVES.has(id) and vues.has(id))
	# Un rapport figé garde son choix ; il n'est complété que s'il manque.
	if not Jeu.bilan_fige.is_empty() and Jeu.bilan_fige.get("choix", "") == "":
		Jeu.bilan_fige["choix"] = nom_choix(choix(Jeu.etats_pieces))


static func _note(id: String) -> Dictionary:
	if DonneesControle.PREUVES.has(id):
		return {"id": id, "titre": DonneesControle.PREUVES[id][0], "texte": DonneesControle.PREUVES[id][1]}
	return {"id": id, "titre": DonneesControle.NOTES[id][0], "texte": EnigmesControle.texte_de(id, choix(Jeu.etats_pieces))}


# --- Les parties d'avant la v76 -----------------------------------------------------------------

## Vrai si un bloc du pavillon montre le chapitre 8 vraiment fini : toute sa chaîne d'étapes.
static func pavillon_termine(bloc) -> bool:
	if not bloc is Dictionary or not (bloc as Dictionary).get("flags") is Dictionary:
		return false
	return PartiePavillon.CHAINE_FIN.all(func(k): return bloc["flags"].get(k, false) == true)


# --- Le rapport ---------------------------------------------------------------------------------

static func nom_choix(i: int) -> String:
	return str(EnigmesControle.CHOIX[i][0]) if i >= 0 else ""


## Ce que le rapport du chapitre ajoute à celui des autres.
static func complement_bilan() -> Dictionary:
	var p := Jeu._pieces_vivantes()
	return {"lieux": (p.get("visites", []) as Array).size(), "choix": nom_choix(choix(p))}


static func complement_propre(b: Dictionary) -> Dictionary:
	var c = b.get("choix", "")
	return {"lieux": clampi(int(EnigmesPavillon._nombre(b.get("lieux"), 0)), 0, CentreControle.ZONES.size()),
		"choix": c if c is String and CHOIX.has(c) else ""}


static func avis(b: Dictionary) -> String:
	var r := PackedStringArray()
	if int(b.get("preuves", 0)) > 0:
		r.append(AVIS_PREUVES)
	if int(b.get("betises", 0)) > 0:
		r.append(AVIS_BETISES)
	return AVIS_SANS if r.is_empty() else " ".join(r)


static func lignes_bilan(b: Dictionary) -> Array:
	var c := complement_propre(b)
	var r := ["Lieux visités : %d sur %d" % [c["lieux"], CentreControle.ZONES.size()], CONCLUSIONS]
	if c["choix"] != "":
		r.append("Ton choix : %s" % CHOIX[c["choix"]][0])
	r.append("Avis du système : « %s »" % avis(b))
	if c["choix"] != "":
		r.append(CHOIX[c["choix"]][1])
	return r
