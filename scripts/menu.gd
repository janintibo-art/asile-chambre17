class_name Menu
extends RefCounted
## Contenu du carnet et des menus, commun à l'écran PC et aux panneaux VR.
## Chaque entrée : {"type": "titre" | "texte" | "bouton", "texte": String, "action": Callable}

const ONGLETS := [["carnet", "Carnet"], ["aides", "Aides"], ["confort", "Confort"], ["affichage", "Affichage et son"], ["partie", "Partie"]]

var principal: Node
var page := "carnet"
var _confirmer := false


func _init(p: Node) -> void:
	principal = p


func changer_page(nom: String) -> void:
	page = nom
	_confirmer = false


func onglets() -> Array:
	return ONGLETS


func entrees() -> Array:
	match page:
		"carnet":
			return _carnet()
		"aides":
			return _aides()
		"confort":
			return _confort()
		"affichage":
			return _affichage()
		"partie":
			return _partie()
	return []


func _titre(t: String) -> Dictionary:
	return {"type": "titre", "texte": t}


func _texte(t: String) -> Dictionary:
	return {"type": "texte", "texte": t}


func _bouton(t: String, action: Callable) -> Dictionary:
	return {"type": "bouton", "texte": t, "action": action}


# --- Carnet -----------------------------------------------------------------

func _carnet() -> Array:
	var r := []
	r.append(_titre("Objectif"))
	r.append(_texte(Jeu.objectif()))
	r.append(_titre("Objets essentiels"))
	var objets := []
	if Jeu.a("cle") and not Jeu.a("tiroir_ouvert"):
		objets.append("Petite clé")
	if Jeu.a("uv"):
		objets.append("Lampe UV" + (" (avec pile)" if Jeu.a("uv_alimentee") else " (sans pile)"))
	if Jeu.a("pile") and not Jeu.a("uv_alimentee"):
		objets.append("Pile AA")
	if Jeu.a("outil"):
		objets.append("Tournevis")
	if Jeu.a("fusible") and not Jeu.a("fusible_installe"):
		objets.append("Cartouche fusible")
	var n_frag := 0
	for id in ["d01", "d02", "d03"]:
		if Jeu.a(id):
			n_frag += 1
	if n_frag > 0 and not Jeu.a("note_assemblee"):
		objets.append("Fragments de note : %d / 3" % n_frag)
	r.append(_texte(", ".join(objets) if objets.size() > 0 else "Aucun pour l'instant."))
	r.append(_titre("Indices lus"))
	var aucun := true
	for n in Jeu.notes:
		var id: String = n["id"]
		if id in ["D01", "D02", "D03"] and Jeu.a("note_assemblee"):
			continue
		aucun = false
		var titre: String = n["titre"]
		var texte: String = n["texte"]
		r.append(_bouton("Relire : " + titre, func(): Jeu.lire(titre, texte)))
	if aucun:
		r.append(_texte("Rien pour l'instant."))
	if n_frag == 3 and not Jeu.a("note_assemblee"):
		r.append(_bouton("Assembler les fragments sur le bureau", func(): principal.assembler_fragments()))
	return r


# --- Aides -------------------------------------------------------------------

func _aides() -> Array:
	var r := []
	r.append(_titre("Aide graduée"))
	var etape := Jeu.etape_courante()
	if etape == "":
		r.append(_texte("Plus rien à résoudre dans cette chambre."))
		return r
	if Jeu.aide_disponible():
		var niveau: int = Jeu.niveau_aide.get(etape, 0)
		if niveau < 3:
			r.append(_bouton("Demander un indice (niveau %d sur 3)" % (niveau + 1), func():
				var t := Jeu.demander_aide()
				Jeu.dire(t, 4.0)))
	else:
		r.append(_texte("Une aide sera proposée après 3 minutes sans progrès (encore %d s).\nTu peux aussi activer « Aides immédiates » dans Affichage et son." % Jeu.secondes_avant_aide()))
	for t in Jeu.aides_vues():
		r.append(_texte("• " + t))
	return r


# --- Réglages ----------------------------------------------------------------

func _cycle(cle: String, valeurs: Array, libelles: Array, titre: String) -> Dictionary:
	var v = Jeu.reglages[cle]
	var i := 0
	for k in valeurs.size():
		var egal := false
		if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
			egal = is_equal_approx(float(valeurs[k]), float(v))
		else:
			egal = valeurs[k] == v
		if egal:
			i = k
	var suivant = valeurs[(i + 1) % valeurs.size()]
	return _bouton("%s : %s" % [titre, libelles[i]], func():
		Jeu.regler(cle, suivant)
		if cle == "assis":
			principal.recalibrer_hauteur())


func _oui_non(cle: String, titre: String) -> Dictionary:
	return _cycle(cle, [false, true], ["non", "oui"], titre)


func _confort() -> Array:
	var r := []
	r.append(_titre("Confort"))
	if not Jeu.en_vr:
		r.append(_texte("ZQSD ou WASD (ou les flèches) pour marcher, souris pour regarder. F11 : plein écran."))
		r.append(_cycle("sensibilite", [0.6, 1.0, 1.5, 2.0], ["basse", "normale", "haute", "très haute"], "Sensibilité de la souris"))
		r.append(_cycle("vitesse", [1.0, 1.6, 2.2], ["lent", "normal", "rapide"], "Vitesse de marche"))
		return r
	r.append(_cycle("deplacement", ["continu", "teleportation"], ["continu", "téléportation"], "Déplacement"))
	r.append(_cycle("vitesse", [1.0, 1.6, 2.2], ["lent", "normal", "rapide"], "Vitesse"))
	r.append(_cycle("rotation", ["crans", "fluide"], ["par crans", "fluide"], "Rotation"))
	r.append(_cycle("angle_cran", [15.0, 30.0, 45.0], ["15°", "30°", "45°"], "Angle des crans"))
	r.append(_cycle("vitesse_rotation", [60.0, 90.0, 140.0], ["lente", "normale", "rapide"], "Rotation fluide"))
	r.append(_oui_non("vignette", "Vignette pendant les déplacements"))
	r.append(_cycle("assis", [false, true], ["debout", "assis"], "Position"))
	r.append(_oui_non("indications", "Indications près du rayon (VR)"))
	return r


func _affichage() -> Array:
	var r := []
	r.append(_titre("Affichage et son"))
	if not Jeu.en_vr:
		r.append(_oui_non("plein_ecran", "Plein écran"))
	r.append(_oui_non("sous_titres", "Sous-titres"))
	r.append(_cycle("taille_texte", [1.0, 1.3, 1.6], ["normale", "grande", "très grande"], "Taille du texte"))
	r.append(_oui_non("sans_clignotement", "Mode sans clignotement"))
	r.append(_cycle("luminosite", [0.8, 1.0, 1.25, 1.5], ["sombre", "normale", "claire", "très claire"], "Luminosité"))
	r.append(_oui_non("contraste_indices", "Contraste renforcé des indices"))
	r.append(_oui_non("aides_immediates", "Aides immédiates"))
	var niveaux := [0.0, 0.25, 0.5, 0.75, 1.0]
	var lib := ["coupé", "25 %", "50 %", "75 %", "100 %"]
	r.append(_cycle("vol_general", niveaux, lib, "Volume général"))
	r.append(_cycle("vol_voix", niveaux, lib, "Volume des voix"))
	r.append(_cycle("vol_ambiance", niveaux, lib, "Volume de l'ambiance"))
	r.append(_cycle("vol_effets", niveaux, lib, "Volume des effets"))
	r.append(_oui_non("mesures", "Mesures de performance (fichier CSV)"))
	if Jeu.reglages["mesures"]:
		r.append(_texte(Mesures.resume()))
	return r


# --- Partie ------------------------------------------------------------------

func _partie() -> Array:
	var r := []
	r.append(_titre("Partie"))
	r.append(_bouton("Reprendre", func(): principal.fermer_menu()))
	r.append(_bouton("Récupérer un objet perdu", func(): Jeu.recuperer_objets_perdus()))
	for id in Jeu.objets_rappelables():
		var o = Jeu.objets[id]
		r.append(_bouton("Rappeler : " + str(o.nom), func(): Jeu.rappeler(id)))
	if Jeu.en_vr:
		r.append(_bouton("Recentrer la vue", func(): principal.recentrer()))
		r.append(_bouton("Recalibrer la hauteur", func(): principal.recalibrer_hauteur()))
	if _confirmer:
		r.append(_bouton("Confirmer : tout recommencer ?", func(): principal.recommencer()))
		r.append(_bouton("Annuler", func(): _confirmer = false))
	else:
		r.append(_bouton("Recommencer la chambre 17", func(): _confirmer = true))
	r.append(_bouton("Quitter le jeu", func(): principal.quitter()))
	r.append(_texte("La partie est sauvegardée automatiquement après chaque étape."))
	r.append(_titre("À propos"))
	r.append(_bouton("Crédits", func(): Jeu.lire("Crédits", texte_credits())))
	r.append(_bouton("Licences (Godot Engine, OpenXR)", func(): Jeu.lire("Licences", texte_licences())))
	return r


# --- Crédits et licences -----------------------------------------------------------
# Textes complets fournis avec le jeu : CREDITS.txt, GODOT_COPYRIGHT.txt, AUTRES_LICENCES.txt
# (dossier licences du dépôt). Le texte de la voix change avec la voix choisie.

const CREDIT_VOIX := "Voix de l'interphone : synthèse SVOX Pico (licence Apache 2.0), passée dans un vieux haut-parleur."
const COPYRIGHT_VENDORS := "Copyright (c) 2022-present Godot XR contributors (see CONTRIBUTORS.md)."


static func texte_credits() -> String:
	var v: Dictionary = Engine.get_version_info()
	return "\n".join([
		"ASILE — Le Protocole 17. Chapitre 1 : la chambre 17.",
		"Un jeu gratuit de janintibo-art.",
		"",
		"Moteur : Godot Engine %d.%d.%d, licence MIT (godotengine.org)." % [v["major"], v["minor"], v["patch"]],
		"Réalité virtuelle : OpenXR et le greffon Godot OpenXR Vendors (licence MIT). Sur le Quest, chargeur OpenXR de Meta (licence Apache 2.0).",
		CREDIT_VOIX,
		"Modèles 3D, textures, sons et logo : fabriqués pour ce jeu.",
		"Polices du logo : Bebas Neue et Oswald (SIL Open Font License 1.1), Special Elite (licence Apache 2.0).",
		"",
		"Les textes complets des licences sont dans les fichiers CREDITS.txt, GODOT_COPYRIGHT.txt et AUTRES_LICENCES.txt fournis avec le jeu.",
	])


## Licence MIT de Godot Engine et du greffon OpenXR, à garder avec le jeu.
## Les lignes coupées du texte d'origine sont recollées pour bien remplir le panneau.
static func texte_licences() -> String:
	var t := "Godot Engine et le greffon Godot OpenXR Vendors sont distribués sous la licence MIT ci-dessous.\n\n"
	t += "Godot Engine :\n" + _deplier(Engine.get_license_text())
	t += "\n\nGodot OpenXR Vendors :\n" + COPYRIGHT_VENDORS + "\nMême licence MIT que ci-dessus."
	t += "\nLes autres composants du moteur et leurs licences sont listés dans GODOT_COPYRIGHT.txt."
	return t


static func _deplier(t: String) -> String:
	var paragraphes := []
	for p in t.strip_edges().split("\n\n"):
		var lignes := []
		for l in p.split("\n"):
			var x := l.strip_edges()
			if lignes.is_empty() or x.begins_with("Copyright"):
				lignes.append(x)
			else:
				lignes[-1] += " " + x
		paragraphes.append("\n".join(lignes))
	return "\n\n".join(paragraphes)
