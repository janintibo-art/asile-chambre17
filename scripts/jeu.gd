extends Node
## État global de la partie : drapeaux d'énigmes, carnet, réglages, sauvegarde.

signal drapeaux_changes
signal message(texte: String, duree: float)
signal sous_titre(texte: String, duree: float)
signal carnet_change
signal reglages_changes
signal lecture(titre: String, texte: String)

const SCHEMA := 1
var CHEMIN_SAUVEGARDE := "user://sauvegarde.json"
var CHEMIN_TEMP := "user://sauvegarde.tmp"
var CHEMIN_PRECEDENTE := "user://sauvegarde.bak"
var CHEMIN_REGLAGES := "user://reglages.cfg"
const CODE := "0317"
const DELAI_AIDE := 180.0

var drapeaux: Dictionary = {}
var notes: Array = []
var preuves: Array = []
var intro_terminee := false
var point_controle := "chambre17"
var etats_objets: Dictionary = {}
var niveau_aide: Dictionary = {}
var dernier_progres := 0.0
var erreur_chargement := ""
var donnees_chargees: Dictionary = {}

var en_vr := false
var mobile := false
var en_pause := false
var demarrage_direct := false
var objets: Dictionary = {}
var acteur: Node = null

var reglages := {
	"deplacement": "continu",
	"vitesse": 1.6,
	"rotation": "crans",
	"angle_cran": 30.0,
	"vitesse_rotation": 90.0,
	"vignette": true,
	"assis": false,
	"sous_titres": true,
	"taille_texte": 1.0,
	"sans_clignotement": false,
	"luminosite": 1.0,
	"contraste_indices": false,
	"aides_immediates": false,
	"vol_general": 1.0,
	"vol_voix": 1.0,
	"vol_ambiance": 0.8,
	"vol_effets": 1.0,
	"indications": true,
	"sensibilite": 1.0,
	"plein_ecran": true,
}

var _sauvegarde_demandee := false
var _temps := 0.0


func _ready() -> void:
	mobile = OS.has_feature("android") or OS.has_feature("mobile")
	process_mode = Node.PROCESS_MODE_ALWAYS
	if "--test" in OS.get_cmdline_args() or "--test" in OS.get_cmdline_user_args():
		# Les tests n'écrasent jamais la vraie sauvegarde.
		CHEMIN_SAUVEGARDE = "user://test_sauvegarde.json"
		CHEMIN_TEMP = "user://test_sauvegarde.tmp"
		CHEMIN_PRECEDENTE = "user://test_sauvegarde.bak"
		CHEMIN_REGLAGES = "user://test_reglages.cfg"
		return
	charger_reglages()


func _process(delta: float) -> void:
	if not en_pause:
		_temps += delta
	if _sauvegarde_demandee:
		_sauvegarde_demandee = false
		sauvegarder()


func temps() -> float:
	return _temps


# --- Drapeaux -------------------------------------------------------------

func a(drapeau: String) -> bool:
	return drapeaux.get(drapeau, false)


func poser(drapeau: String) -> void:
	if a(drapeau):
		return
	drapeaux[drapeau] = true
	dernier_progres = _temps
	drapeaux_changes.emit()
	carnet_change.emit()
	demander_sauvegarde()


func demander_sauvegarde() -> void:
	_sauvegarde_demandee = true


# --- Carnet ---------------------------------------------------------------

func objectif() -> String:
	if a("chapitre_2"):
		return "Explorer l'aile abandonnée."
	return "Trouver comment sortir de la chambre."


func ajouter_note(id: String, titre: String, texte: String) -> void:
	for n in notes:
		if n["id"] == id:
			return
	notes.append({"id": id, "titre": titre, "texte": texte})
	if id in ["N01", "N02", "N03", "N04"] and not preuves.has(id):
		preuves.append(id)
	carnet_change.emit()
	demander_sauvegarde()


func a_note(id: String) -> bool:
	for n in notes:
		if n["id"] == id:
			return true
	return false


func dire(texte: String, duree := 2.5) -> void:
	message.emit(texte, duree)


func afficher_sous_titre(texte: String, duree: float) -> void:
	sous_titre.emit(texte, duree)


func lire(titre: String, texte: String) -> void:
	lecture.emit(titre, texte)


# --- Objets essentiels ----------------------------------------------------

func enregistrer_objet(objet: Node) -> void:
	objets[objet.id_objet] = objet


func objets_tenus_ou_consommes() -> Array:
	var r := []
	for id in objets:
		var o = objets[id]
		if is_instance_valid(o) and (o.consomme or o.tenu):
			r.append(id)
	return r


func recuperer_objets_perdus() -> int:
	var n := 0
	for id in objets:
		var o = objets[id]
		if not is_instance_valid(o):
			continue
		if o.essentiel and o.actif and not o.consomme and not o.tenu:
			if o.est_perdu(true):
				o.recuperer()
				n += 1
	if n > 0:
		dire("Objet replacé à son point de récupération.")
	else:
		dire("Aucun objet perdu.")
	return n


# --- Aides graduées -------------------------------------------------------

const AIDES := {
	"E01": ["Le lit.", "Examine la couture.", "Soulève le coin du matelas pour récupérer la clé."],
	"E02": ["La table de nuit.", "Essaie la serrure du tiroir supérieur.", "Insère la clé du matelas."],
	"E03": ["Un objet fonctionne avec une pile.", "Retourne l'horloge.", "Place sa pile dans la lampe UV."],
	"E04": ["Le lavabo et son miroir.", "Essaie une autre lumière.", "Allume la lampe UV devant le miroir."],
	"E05": ["Le paysage.", "Il est encadré.", "Décroche le tableau pour trouver la cartouche."],
	"E06": ["Sous le lavabo.", "Cherche un outil et examine le panneau de la porte.", "Ouvre le panneau avec l'outil, insère le fusible et referme."],
	"E07": ["Les papiers jetés.", "Assemble les trois fragments.", "Lis l'ordre de service pour connaître le format du code."],
	"E08": ["L'heure arrêtée.", "Quatre chiffres HHMM.", "Saisis 0317 puis VALIDER."],
}


func etape_courante() -> String:
	if a("porte_deverrouillee"):
		return ""
	if not a("tiroir_ouvert"):
		return "E02" if a("cle") else "E01"
	if not a("uv_alimentee"):
		return "E03"
	if not a("miroir_lu") and not a("tableau_retire"):
		return "E04"
	if not a("fusible"):
		return "E05"
	if not a("digicode_alimente"):
		return "E06"
	if not a("note_assemblee"):
		return "E07"
	return "E08"


func aide_disponible() -> bool:
	if reglages["aides_immediates"]:
		return true
	return _temps - dernier_progres >= DELAI_AIDE


func secondes_avant_aide() -> int:
	return int(max(0.0, DELAI_AIDE - (_temps - dernier_progres)))


func demander_aide() -> String:
	var e := etape_courante()
	if e == "":
		return "Plus rien à résoudre ici."
	var n: int = min(niveau_aide.get(e, 0), 2)
	var texte: String = AIDES[e][n]
	niveau_aide[e] = min(n + 1, 2)
	carnet_change.emit()
	return texte


func aides_vues() -> Array:
	var e := etape_courante()
	if e == "":
		return []
	var r := []
	for i in range(niveau_aide.get(e, 0)):
		r.append(AIDES[e][i])
	return r


# --- Réglages -------------------------------------------------------------

func regler(cle: String, valeur) -> void:
	reglages[cle] = valeur
	sauver_reglages()
	reglages_changes.emit()


func sauver_reglages() -> void:
	var cf := ConfigFile.new()
	for k in reglages:
		cf.set_value("reglages", k, reglages[k])
	cf.save(CHEMIN_REGLAGES)


func charger_reglages() -> void:
	var cf := ConfigFile.new()
	if cf.load(CHEMIN_REGLAGES) != OK:
		return
	for k in reglages:
		if cf.has_section_key("reglages", k):
			var v = cf.get_value("reglages", k)
			if typeof(v) == typeof(reglages[k]) or (typeof(reglages[k]) == TYPE_FLOAT and typeof(v) == TYPE_INT):
				reglages[k] = v


# --- Sauvegarde -----------------------------------------------------------

func sauvegarder() -> bool:
	var objets_sauves := {}
	for id in objets:
		var o = objets[id]
		if not is_instance_valid(o) or not o.essentiel:
			continue
		objets_sauves[id] = o.etat_sauvegarde()
	var donnees := {
		"schema_version": SCHEMA,
		"flags": drapeaux,
		"essential_object_locations": objets_sauves,
		"optional_evidence": preuves,
		"notes": notes,
		"intro_finished": intro_terminee,
		"checkpoint": point_controle,
		"aides": niveau_aide,
	}
	var texte := JSON.stringify(donnees, "\t")
	var f := FileAccess.open(CHEMIN_TEMP, FileAccess.WRITE)
	if f == null:
		push_warning("Sauvegarde impossible : %s" % FileAccess.get_open_error())
		return false
	f.store_string(texte)
	f.flush()
	f.close()
	# Remplacement en deux temps : l'ancienne sauvegarde devient la copie précédente.
	if FileAccess.file_exists(CHEMIN_SAUVEGARDE):
		if _lire_fichier(CHEMIN_SAUVEGARDE).has("_erreur"):
			# Un fichier abîmé ne remplace jamais une bonne copie précédente :
			# il est mis de côté (jamais effacé).
			var abime := CHEMIN_SAUVEGARDE.replace(".json", "_abimee.json")
			if FileAccess.file_exists(abime):
				DirAccess.remove_absolute(abime)
			DirAccess.rename_absolute(CHEMIN_SAUVEGARDE, abime)
		else:
			if FileAccess.file_exists(CHEMIN_PRECEDENTE):
				DirAccess.remove_absolute(CHEMIN_PRECEDENTE)
			DirAccess.rename_absolute(CHEMIN_SAUVEGARDE, CHEMIN_PRECEDENTE)
	return DirAccess.rename_absolute(CHEMIN_TEMP, CHEMIN_SAUVEGARDE) == OK


func _lire_fichier(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		return {}
	var f := FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return {"_erreur": true}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		return {"_erreur": true}
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY or int(d.get("schema_version", -1)) != SCHEMA or typeof(d.get("flags")) != TYPE_DICTIONARY:
		return {"_erreur": true}
	return d


func sauvegarde_existe() -> bool:
	var d := _lire_fichier(CHEMIN_SAUVEGARDE)
	if d.is_empty() or d.has("_erreur"):
		var b := _lire_fichier(CHEMIN_PRECEDENTE)
		return not b.is_empty()
	return true


## Examine la sauvegarde sans rien appliquer.
## Renvoie {"statut": "ok" | "precedente" | "aucune" | "illisible", "donnees": {...}}
func examiner_sauvegarde() -> Dictionary:
	var d := _lire_fichier(CHEMIN_SAUVEGARDE)
	if not d.is_empty() and not d.has("_erreur"):
		return {"statut": "ok", "donnees": d}
	var b := _lire_fichier(CHEMIN_PRECEDENTE)
	var principale_existe := FileAccess.file_exists(CHEMIN_SAUVEGARDE)
	if not b.is_empty() and not b.has("_erreur"):
		return {"statut": "precedente", "donnees": b}
	if principale_existe or FileAccess.file_exists(CHEMIN_PRECEDENTE):
		return {"statut": "illisible", "donnees": {}}
	return {"statut": "aucune", "donnees": {}}


## Charge la sauvegarde. Renvoie "ok", "precedente", "aucune" ou "illisible".
func charger() -> String:
	erreur_chargement = ""
	var d := _lire_fichier(CHEMIN_SAUVEGARDE)
	var resultat := "ok"
	if d.is_empty() and not FileAccess.file_exists(CHEMIN_SAUVEGARDE):
		var b0 := _lire_fichier(CHEMIN_PRECEDENTE)
		if b0.is_empty() or b0.has("_erreur"):
			return "aucune"
		d = b0
		resultat = "precedente"
	elif d.has("_erreur"):
		var b := _lire_fichier(CHEMIN_PRECEDENTE)
		if b.is_empty() or b.has("_erreur"):
			erreur_chargement = "La sauvegarde est illisible et aucune copie précédente n'est valide."
			return "illisible"
		d = b
		resultat = "precedente"
	appliquer_donnees(d)
	return resultat


func appliquer_donnees(d: Dictionary) -> void:
	drapeaux = {}
	for k in d.get("flags", {}):
		drapeaux[str(k)] = bool(d["flags"][k])
	notes = d.get("notes", [])
	preuves = d.get("optional_evidence", [])
	intro_terminee = bool(d.get("intro_finished", false))
	point_controle = str(d.get("checkpoint", "chambre17"))
	etats_objets = d.get("essential_object_locations", {})
	niveau_aide = d.get("aides", {})
	dernier_progres = _temps
	donnees_chargees = d


func nouvelle_partie() -> void:
	drapeaux = {}
	notes = []
	preuves = []
	intro_terminee = false
	point_controle = "chambre17"
	etats_objets = {}
	niveau_aide = {}
	dernier_progres = _temps
	donnees_chargees = {}
