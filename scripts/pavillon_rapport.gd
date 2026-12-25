class_name RapportPavillon
extends RefCounted
## Chapitre 8 : le rapport de sortie du pavillon (v70).
##
## Calculé une seule fois, au passage du sas (E64), avant le fondu : ce qui se passe ensuite n'y
## change rien. Il a son propre fichier : effacer ou recommencer la visite ne l'efface pas.

const TITRE := "Rapport de réadaptation — Pavillon condamné"
const CONCLUSIONS := "Conclusions : ils étaient cinq, et personne n'est jamais parti."
const AVIS_SANS := "Réadaptation refusée : autonomie inattendue."
const AVIS_PREUVES := "Dossier irrecevable : trop de pièces concordantes."
const AVIS_BETISES := "A perturbé des meubles administrativement conformes."

## Le dernier rapport. Les tests en changent.
static var CHEMIN := "user://rapport_pavillon.json"


static func calculer(p: Pavillon) -> Dictionary:
	var aides := 0
	for id in p.enigmes.aides:
		aides += clampi(int(p.enigmes.aides[id]), 0, 3)
	return {
		"duree": p.duree,
		"etapes": p.faits.size(),
		"seuil": p.chapitre_fini,
		"aides": aides,
		"preuves": p.extras.preuves.size(),
		"betises": p.extras.betises.size(),
		"lieux": p.visites.size(),
		"priorite": p.contexte.priorite,
	}


static func avis(b: Dictionary) -> String:
	var r := []
	if b["preuves"] > 0:
		r.append(AVIS_PREUVES)
	if b["betises"] > 0:
		r.append(AVIS_BETISES)
	return AVIS_SANS if r.is_empty() else " ".join(PackedStringArray(r))


static func lignes(b: Dictionary) -> Array:
	return [
		"Durée : " + Jeu.texte_duree(b["duree"]),
		"Étapes : %d sur %d%s" % [b["etapes"], EnigmesPavillon.ETAPES.size(), ", puis le sas de sortie" if b["seuil"] else ""],
		"Lieux visités : %d sur %d" % [b["lieux"], Pavillon.ZONES.size()],
		"Aides demandées : " + (str(b["aides"]) if b["aides"] > 0 else "aucune"),
		"Preuves facultatives : %d sur %d" % [b["preuves"], ExtrasPavillon.PREUVES.size()],
		"Bêtises : %d sur %d" % [b["betises"], ExtrasPavillon.BETISES.size()],
		CONCLUSIONS,
		"Choix de l'acte I : %s" % ContextePavillon.NOMS[b["priorite"]],
		"Avis du système : « %s »" % avis(b),
		ContextePavillon.MARGE[b["priorite"]],
	]


static func texte(b: Dictionary) -> String:
	return "\n".join(PackedStringArray(lignes(b)))


## Un rapport relu : chaque valeur dans ses bornes, ou un dictionnaire vide s'il est inutilisable.
static func propre(d) -> Dictionary:
	if not d is Dictionary or not d.get("seuil") is bool or not d["seuil"]:
		return {}
	var p = d.get("priorite")
	return {
		"duree": clampf(EnigmesPavillon._nombre(d.get("duree"), 0.0), 0.0, 360000.0),
		"etapes": EnigmesPavillon.ETAPES.size(),
		"seuil": true,
		"aides": clampi(int(EnigmesPavillon._nombre(d.get("aides"), 0)), 0, 3 * EnigmesPavillon.ETAPES.size()),
		"preuves": clampi(int(EnigmesPavillon._nombre(d.get("preuves"), 0)), 0, ExtrasPavillon.PREUVES.size()),
		"betises": clampi(int(EnigmesPavillon._nombre(d.get("betises"), 0)), 0, ExtrasPavillon.BETISES.size()),
		"lieux": clampi(int(EnigmesPavillon._nombre(d.get("lieux"), 0)), 0, Pavillon.ZONES.size()),
		"priorite": p if p is String and ContextePavillon.PRIORITES.has(p) else "neutre",
	}


static func ecrire(b: Dictionary) -> bool:
	var temp := CHEMIN + ".tmp"
	var f := FileAccess.open(temp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(b))
	f.flush()
	var bon := f.get_error() == OK
	f.close()
	return bon and DirAccess.rename_absolute(temp, CHEMIN) == OK


## Le dernier rapport écrit, vide s'il n'y en a pas.
static func dernier() -> Dictionary:
	if not FileAccess.file_exists(CHEMIN):
		return {}
	var j := JSON.new()
	return propre(j.data) if j.parse(FileAccess.get_file_as_string(CHEMIN)) == OK else {}
