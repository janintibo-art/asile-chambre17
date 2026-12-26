class_name Menu
extends RefCounted
## Contenu du carnet et des menus, commun à l'écran PC et aux panneaux VR.
## Chaque entrée : {"type": "titre" | "texte" | "bouton", "texte": String, "action": Callable}
## ou {"type": "reglage", "texte": String, "moins": Callable, "plus": Callable} (boutons − et +).

const ONGLETS := [["carnet", "Carnet"], ["aides", "Aides"], ["confort", "Confort"], ["affichage", "Affichage et son"], ["partie", "Partie"]]

var principal: Node
var page := "carnet"
var _confirmer := false
## Confirmation avant de passer à l'autre chapitre (v21).
## Chapitre vers lequel on demande confirmation avant de partir (0 : aucun).
var _confirmer_chapitre := 0
## Carnet d'enquête global (v36) : 0 = tous les chapitres ouverts, sinon un seul.
var filtre_enquete := 0
## Page des indices affichée dans le casque (v64) : 0 = les plus récents.
const INDICES_PAR_PAGE := 6
var page_indices := 0
## Page du carnet d'enquête dans le casque (v64), en « lignes » d'un bouton.
const LIGNES_ENQUETE := 12.0
var page_enquete := 0


func _init(p: Node) -> void:
	principal = p


func changer_page(nom: String) -> void:
	page = nom
	page_indices = 0
	page_enquete = 0
	_confirmer = false
	_confirmer_chapitre = 0


func onglets() -> Array:
	return ONGLETS


## L'onglet à montrer actif : une sous-page garde celui d'où l'on vient (v36).
func onglet_actif() -> String:
	return {"enquete": "carnet", "mains": "confort", "qualite": "affichage"}.get(page, page)


func entrees() -> Array:
	# Pendant la visite du pavillon, aucune partie n'est ouverte : elle a son carnet et ses aides.
	if Jeu.visite and page in ["carnet", "aides", "partie", "enquete"]:
		if Jeu.niveau is Perimetre:
			return _perimetre_aides() if page == "aides" else (_visite_perimetre() if page == "partie" else _perimetre_carnet())
		if Jeu.niveau is CentreControle:
			return _controle_aides() if page == "aides" else (_visite_controle() if page == "partie" else _controle_carnet())
		return _visite_aides() if page == "aides" else (_visite() if page == "partie" else _visite_carnet())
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
		"mains":
			return _mains()
		"enquete":
			return _enquete()
		"qualite":
			return _qualite()
	return []


func _titre(t: String) -> Dictionary:
	return {"type": "titre", "texte": t}


func _texte(t: String) -> Dictionary:
	return {"type": "texte", "texte": t}


func _bouton(t: String, action: Callable) -> Dictionary:
	return {"type": "bouton", "texte": t, "action": action}


func _reglage(t: String, moins: Callable, plus: Callable) -> Dictionary:
	return {"type": "reglage", "texte": t, "moins": moins, "plus": plus}


# --- Carnet -----------------------------------------------------------------

func _carnet() -> Array:
	var r := []
	r.append(_titre("Objectif"))
	r.append(_texte(Jeu.objectif()))
	# Où l'on est (v64) : un repère en VR, où l'on tourne vite sur soi-même.
	var ici := Carnet.lieu()
	if ici != "":
		r.append(_texte("Tu es ici : %s." % ici))
	# Combat fictif (v34) : la santé, seulement dans le sous-sol.
	var cm := combat_courant()
	if cm != null:
		r.append(_titre("Santé"))
		r.append(_texte("%d / %d (difficulté : %s)" % [roundi(cm.sante), roundi(CombatManager.SANTE_MAX), CombatManager.NOMS_DIFFICULTE[CombatManager.difficulte()]]))
	r.append(_titre("Objets essentiels"))
	var objets := []
	if Jeu.chapitre == 2:
		# Aile abandonnée : ce que l'on a pris et qui n'a pas encore servi (les badges restent).
		if Jeu.a("k21") and not Jeu.a("casier_ouvert"):
			objets.append("Clé du casier 2")
		if Jeu.a("b21"):
			objets.append("Badge SERVICE B")
		if Jeu.a("b22"):
			objets.append("Badge MAINTENANCE")
		var modules := 0
		for k in 3:
			if Jeu.a("m2%d" % (k + 1)) and not Jeu.a("module_%d" % (k + 1)):
				modules += 1
		if modules > 0:
			objets.append("Modules du tableau à placer : %d" % modules)
		if Jeu.a("c21") and not Jeu.a("liaison"):
			objets.append("Cordon C21")
	if Jeu.chapitre == 4:
		# Sous-sol : la clé jusqu'à la serrure, l'outil d'entraînement, les modules jusqu'à
		# MARCHE ; l'autorisation L-04 n'est jamais consommée.
		if Jeu.a("s4_cle") and not Jeu.a("s4_maintenance"):
			objets.append("Clé de maintenance")
		if Jeu.a("s4_outil"):
			var ce := _ceinture()
			objets.append("Bâton de service" + (" (à la ceinture)" if ce != null and ce.range else ""))
		var modules := 0
		for id in ["s4_m41", "s4_m42"]:
			if Jeu.a(id) and not Jeu.a("s4_courant"):
				modules += 1
		if modules > 0:
			objets.append("Modules du pupitre des pompes : %d" % modules)
		if Jeu.a("s4_a41"):
			objets.append("Autorisation L-04")
	if Jeu.chapitre == 5 and Jeu.a("s5_o51"):
		# Laboratoire (v41) : le stabilisateur et ses charges (trois à chaque reprise).
		var n = Jeu.niveau
		var ch := Stabilisateur.CHARGES_MAX
		if is_instance_valid(n) and n is Laboratoire and (n as Laboratoire).stabilisateur != null:
			ch = (n as Laboratoire).stabilisateur.charges
		var ce5 := _ceinture()
		objets.append("Stabilisateur O51 : %d / %d charges" % [ch, Stabilisateur.CHARGES_MAX] + (" (à la ceinture)" if ce5 != null and ce5.range else ""))
	if Jeu.chapitre == 6 and Jeu.a("s6_o61"):
		# Sortie de service (v49) : l'émetteur et ses charges (trois à chaque reprise).
		var n6 = Jeu.niveau
		var ch6 := Stabilisateur.CHARGES_MAX
		if is_instance_valid(n6) and n6 is SortieService and (n6 as SortieService).emetteur != null:
			ch6 = (n6 as SortieService).emetteur.charges
		var ce6 := _ceinture()
		objets.append("Émetteur O61 : %d / %d charges" % [ch6, Stabilisateur.CHARGES_MAX] + (" (à la ceinture)" if ce6 != null and ce6.range else ""))
	if Jeu.chapitre == 7 and Jeu.a("s7_o71"):
		# Cour (v54) : l'émetteur de jardin et ses charges (quatre à chaque reprise).
		var n7 = Jeu.niveau
		var ch7 := 4
		if is_instance_valid(n7) and n7 is CourSilence and (n7 as CourSilence).emetteur != null:
			ch7 = (n7 as CourSilence).emetteur.charges
		var ce7 := _ceinture()
		objets.append("Émetteur O71 : %d / 4 charges" % ch7 + (" (à la ceinture)" if ce7 != null and ce7.range else ""))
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
	# Ceinture du sous-sol (v37) : la même chose qu'à la hanche, sans geste.
	var cei := _ceinture()
	var j = principal.get("joueur") if principal != null else null
	if cei != null and cei.disponible() and j != null:
		if cei.range:
			r.append(_bouton("Prendre %s à la ceinture" % cei.nom_outil, func(): cei.prendre_pour(j)))
		elif cei.porteur_du_baton(j) != null:
			r.append(_bouton("Ranger %s à la ceinture" % cei.nom_outil, func(): cei.ranger_depuis(j)))
	# Ce qui est déjà fait (v64) : utile en reprenant une partie. Jamais ce qui reste à trouver.
	var faits := Carnet.faits()
	if not faits.is_empty():
		r.append(_titre("Déjà fait"))
		var recents := faits.slice(-Carnet.FAITS_MONTRES)
		var debut := "" if recents.size() == faits.size() else "%d étapes avant, puis :\n" % (faits.size() - recents.size())
		r.append(_texte(debut + "\n".join(recents.map(func(f): return "• " + str(f)))))
	r.append(_titre("Indices lus"))
	var lus: Array = Jeu.notes.filter(func(n): return not (n["id"] in ["D01", "D02", "D03"] and Jeu.a("note_assemblee")))
	r.append_array(_paginer(lus.map(func(n): return _bouton("Relire : " + str(n["titre"]), func(): Jeu.lire(n["titre"], n["texte"]))),
		"Indices plus anciens", "Indices les plus récents"))
	if lus.is_empty():
		r.append(_texte("Rien pour l'instant."))
	if n_frag == 3 and not Jeu.a("note_assemblee"):
		r.append(_bouton("Assembler les fragments sur le bureau", func(): principal.assembler_fragments()))
	# Carnet d'enquête global (v36) : seulement quand un autre chapitre a déjà été ouvert.
	if Jeu.chapitre_ouvert > 1:
		r.append(_bouton("Carnet d'enquête (tous les chapitres)", func(): changer_page("enquete")))
	# Bêtises (v19) : la rubrique n'apparaît qu'à la première bêtise, pour garder la surprise.
	if not Jeu.betises.is_empty():
		r.append(_titre("Bêtises : %d sur %d" % [Jeu.betises.size(), Jeu.betises_de(Jeu.chapitre).size()]))
		var lignes := []
		for phrase in Jeu.betises_trouvees():
			lignes.append("• " + str(phrase))
		r.append(_texte("\n".join(lignes)))
	return r


## Dans le casque, une longue liste rendrait le panneau trop haut pour être lu sans lever la tête
## (v64) : les plus récents d'abord, par pages de INDICES_PAR_PAGE. À l'écran, la page défile déjà.
func _paginer(boutons: Array, suite: String, retour: String) -> Array:
	if not Jeu.en_vr or boutons.size() <= INDICES_PAR_PAGE:
		return boutons
	var pages := ceili(boutons.size() / float(INDICES_PAR_PAGE))
	page_indices = posmod(page_indices, pages)
	var fin := boutons.size() - page_indices * INDICES_PAR_PAGE
	var r := boutons.slice(maxi(0, fin - INDICES_PAR_PAGE), fin)
	var libelle := (suite if page_indices < pages - 1 else retour) + " (page %d sur %d)" % [page_indices + 1, pages]
	r.append(_bouton(libelle, func(): page_indices = (page_indices + 1) % pages))
	return r


# --- Carnet d'enquête global (v36) -------------------------------------------

## Lecture seule : relire une note n'agit jamais sur un niveau, seul le chapitre en cours a un
## objectif et des aides.
func _enquete() -> Array:
	var r := []
	var chapitres: Array = Jeu.chapitres_decouverts()
	if filtre_enquete != 0 and not chapitres.has(filtre_enquete):
		filtre_enquete = 0
	r.append(_titre("Carnet d'enquête"))
	r.append(_bouton("Afficher : " + _nom_filtre(filtre_enquete), func(): _filtre_suivant()))
	var entrees := Jeu.carnet_global(filtre_enquete)
	var blocs := []
	var ch_vu := 0
	for e in entrees:
		var ch: int = e["chapitre"]
		if ch != ch_vu:
			ch_vu = ch
			blocs.append(_titre("Chapitre %d : %s" % [ch, Jeu.NOMS_CHAPITRE[ch]]))
		var titre: String = e["titre"]
		var texte: String = e["texte"]
		blocs.append(_bouton(("Preuve : " if e["preuve"] else "Relire : ") + titre, func(): Jeu.lire(titre, texte)))
	if entrees.is_empty():
		blocs.append(_texte("Rien pour l'instant."))
	var bilans := Jeu.bilans_figes()
	if filtre_enquete != 0:
		bilans = bilans.filter(func(b): return b["chapitre"] == filtre_enquete)
	if not bilans.is_empty():
		blocs.append(_titre("Bilans des chapitres terminés"))
		for b in bilans:
			blocs.append(_texte(str(b["titre"]) + "\n" + "\n".join(PackedStringArray(b["lignes"]))))
	r.append_array(_page_enquete(blocs))
	r.append(_bouton("Retour au carnet", func(): changer_page("carnet")))
	return r


## Le carnet complet peut compter une centaine d'entrées et sept bilans : dans le casque, il se lit
## par pages d'une hauteur raisonnable (v64). À l'écran, la page défile déjà.
func _page_enquete(blocs: Array) -> Array:
	if not Jeu.en_vr:
		return blocs
	var pages := [[]]
	var poids := 0.0
	for b in blocs:
		var p: float = 1.0 if b["type"] != "texte" else 0.5 * str(b["texte"]).split("\n").size()
		# Un titre ne reste pas seul en bas d'une page.
		if poids + p > LIGNES_ENQUETE or (b["type"] == "titre" and poids + p + 1.0 > LIGNES_ENQUETE):
			pages.append([])
			poids = 0.0
		(pages[-1] as Array).append(b)
		poids += p
	page_enquete = posmod(page_enquete, pages.size())
	var r: Array = (pages[page_enquete] as Array).duplicate()
	if pages.size() > 1:
		var suivante := (page_enquete + 1) % pages.size()
		r.append(_bouton("Page suivante (page %d sur %d)" % [page_enquete + 1, pages.size()], func(): page_enquete = suivante))
	return r


func _nom_filtre(f: int) -> String:
	if f == 0:
		return "tous les chapitres découverts"
	return "chapitre %d, %s" % [f, Jeu.NOMS_CHAPITRE[f]]


func _filtre_suivant() -> void:
	var choix := [0] + Jeu.chapitres_decouverts()
	var i := choix.find(filtre_enquete)
	filtre_enquete = choix[(i + 1) % choix.size()]
	page_enquete = 0


# --- Aides -------------------------------------------------------------------

func _aides() -> Array:
	var r := []
	r.append(_titre("Aide graduée"))
	var etape := Jeu.etape_courante()
	if etape == "":
		r.append(_texte(texte_chapitre(Jeu.chapitre, "rien", "Plus rien à résoudre ici.")))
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

## Valeurs proposées par les boutons à choix ; Jeu.BORNES en reprend le minimum et le maximum.
const VALEURS := {
	"sensibilite": [0.6, 1.0, 1.5, 2.0],
	"vitesse": [1.0, 1.6, 2.2],
	"angle_cran": [15.0, 30.0, 45.0],
	"vitesse_rotation": [60.0, 90.0, 140.0],
	"taille_texte": [1.0, 1.3, 1.6],
	"luminosite": [0.8, 1.0, 1.25, 1.5],
	"volume": [0.0, 0.25, 0.5, 0.75, 1.0],
	"vibrations": [1.0, 0.5, 0.0],
	"ceinture_hauteur": [0.0, 0.08, 0.16, -0.16, -0.08],
}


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


func _ceinture() -> Ceinture:
	return MainVR.ceinture()


## Le combat du sous-sol en cours, ou null (autres chapitres, écrans d'accueil).
func combat_courant() -> CombatManager:
	var n = Jeu.niveau
	if is_instance_valid(n) and n is SousSol and (n as SousSol).combat != null:
		return (n as SousSol).combat
	if is_instance_valid(n) and n is Laboratoire and (n as Laboratoire).combat != null:
		return (n as Laboratoire).combat
	if is_instance_valid(n) and n is SortieService and (n as SortieService).combat != null:
		return (n as SortieService).combat
	if is_instance_valid(n) and n is CourSilence and (n as CourSilence).combat != null:
		return (n as CourSilence).combat
	return null


const LIBELLES_DIFFICULTE := ["exploration (aucune attaque)", "assisté", "normal", "difficile"]


## Difficulté du combat (v34) : se change seulement hors rencontre, ou à l'abri en zone sûre.
func _difficulte() -> Dictionary:
	var choix: Array = Jeu.CHOIX["difficulte"]
	var i := maxi(0, choix.find(CombatManager.difficulte()))
	var suivant: String = choix[(i + 1) % choix.size()]
	return _bouton("Difficulté des rencontres (sous-sol, laboratoire, sortie de service, cour) : %s" % LIBELLES_DIFFICULTE[i], func(): changer_difficulte(suivant))


## Rend vrai si la difficulté a changé.
func changer_difficulte(valeur: String) -> bool:
	var cm := combat_courant()
	if cm != null and cm.rencontre_active() != "" and not cm.niveau.zone_sure(cm.niveau.position_joueur()):
		Jeu.dire("Rejoins une zone sûre pour changer la difficulté.", 3.0)
		return false
	Jeu.regler("difficulte", valeur)
	return true


func _oui_non(cle: String, titre: String) -> Dictionary:
	return _cycle(cle, [false, true], ["non", "oui"], titre)


## Confort (v20) : les gags restent, mais le malaise est plus léger (voile clair, pas de vue
## qui penche sur écran, vibrations faibles, étourdissement plus court).
const LIBELLE_MALAISE_DOUX := "Malaises adoucis (gags plus légers)"


func _confort() -> Array:
	var r := []
	r.append(_titre("Confort"))
	if not Jeu.en_vr:
		r.append(_texte("ZQSD ou WASD (ou les flèches) pour marcher, souris pour regarder. F11 : plein écran."))
		r.append(_texte("Manette : stick gauche pour marcher, stick droit pour regarder, A ou RT : prendre / utiliser, X : utiliser l'objet tenu, Y : lire, B : lâcher, LB maintenu : tourner l'objet, Select : carnet, Start : menu. Sur PlayStation : A = croix, B = rond, X = carré, Y = triangle."))
		r.append(_cycle("sensibilite", VALEURS["sensibilite"], ["basse", "normale", "haute", "très haute"], "Sensibilité de la souris et de la manette"))
		r.append(_oui_non("manette_inverser", "Manette : inverser haut / bas"))
		r.append(_cycle("vitesse", VALEURS["vitesse"], ["lent", "normal", "rapide"], "Vitesse de marche"))
		r.append(_oui_non("malaise_doux", LIBELLE_MALAISE_DOUX))
		r.append(_texte("Sous-sol : avec le bâton de service en main, clic sur un adversaire pour le frapper, C (ou RB) maintenu pour se protéger."))
		r.append(_texte("Laboratoire : avec le stabilisateur O51 en main, F (ou X) ou clic sur l'adversaire pour une impulsion ; trois charges, RECHARGER en préparation ou dans un refuge (trois charges à chaque reprise)."))
		r.append(_texte("Sortie de service : l'émetteur O61 (vestiaire, facultatif) s'utilise de même ; pendant la rencontre, une impulsion qui ne vise rien coûte une charge. RECHARGER au vestiaire ou au refuge de l'atelier."))
		r.append(_texte("Cour : l'émetteur O71 (établi de la maintenance, facultatif) a quatre charges ; mêmes règles, portée 6 m. RECHARGER à l'établi ou au refuge du jardin (quatre charges à chaque reprise)."))
		r.append(_cycle("vibrations", VALEURS["vibrations"], ["normales", "réduites", "coupées"], "Vibrations de la manette"))
		r.append(_difficulte())
		return r
	r.append(_cycle("deplacement", Jeu.CHOIX["deplacement"], ["continu", "téléportation"], "Déplacement"))
	r.append(_cycle("vitesse", VALEURS["vitesse"], ["lent", "normal", "rapide"], "Vitesse"))
	r.append(_cycle("rotation", Jeu.CHOIX["rotation"], ["par crans", "fluide"], "Rotation"))
	r.append(_cycle("angle_cran", VALEURS["angle_cran"], ["15°", "30°", "45°"], "Angle des crans"))
	r.append(_cycle("vitesse_rotation", VALEURS["vitesse_rotation"], ["lente", "normale", "rapide"], "Rotation fluide"))
	r.append(_oui_non("vignette", "Vignette pendant les déplacements"))
	r.append(_oui_non("malaise_doux", LIBELLE_MALAISE_DOUX))
	r.append(_cycle("assis", [false, true], ["debout", "assis"], "Position"))
	r.append(_oui_non("indications", "Indications près du rayon (VR)"))
	r.append(_cycle("vibrations", VALEURS["vibrations"], ["normales", "réduites", "coupées"], "Vibrations des manettes"))
	r.append(_difficulte())
	# Ceinture du bâton, au sous-sol (v37).
	r.append(_cycle("ceinture_cote", Jeu.CHOIX["ceinture_cote"], ["à droite", "à gauche"], "Ceinture du bâton (sous-sol)"))
	r.append(_cycle("ceinture_hauteur", VALEURS["ceinture_hauteur"], ["normale", "un peu plus haut", "plus haut", "plus bas", "un peu plus bas"], "Hauteur de la ceinture"))
	r.append(_bouton("Régler les mains (position, taille, doigts)", func(): changer_page("mains")))
	return r


# --- Réglage des mains VR (v17) ---------------------------------------------------
# [clé, libellé, pas, minimum, maximum, unité, texte si négatif, texte si positif]
const REGLAGES_MAINS := [
	["main_avant", "Avancer / reculer", 0.5, -8.0, 8.0, "cm", "en arrière", "en avant"],
	["main_haut", "Monter / descendre", 0.5, -8.0, 8.0, "cm", "plus bas", "plus haut"],
	["main_ecart", "Écarter / rapprocher", 0.5, -5.0, 5.0, "cm", "vers l'intérieur", "vers l'extérieur"],
	["main_inclinaison", "Incliner les doigts", 5.0, -60.0, 60.0, "°", "vers le bas", "vers le haut"],
	["main_rotation", "Tourner le poignet", 5.0, -45.0, 45.0, "°", "vers l'intérieur", "vers l'extérieur"],
	["main_taille", "Taille de la main", 5.0, 70.0, 130.0, "%", "", ""],
	["doigts_repos", "Doigts au repos", 5.0, 0.0, 60.0, "°", "", ""],
	["doigts_serres", "Doigts serrés", 5.0, 40.0, 110.0, "°", "", ""],
	["distance_prise", "Distance de prise", 1.0, 5.0, 20.0, "cm", "", ""],
]


## Ajoute pas à un réglage numérique, sans sortir de ses limites.
static func pas_reglage(cle: String, sens: int) -> void:
	for d in REGLAGES_MAINS:
		if d[0] == cle:
			var v := clampf(snappedf(float(Jeu.reglages[cle]) + float(d[2]) * sens, 0.1), float(d[3]), float(d[4]))
			Jeu.regler(cle, v)
			return


static func libelle_reglage(d: Array) -> String:
	var v := float(Jeu.reglages[d[0]])
	var n := Jeu._nombre(absf(v) if d[6] != "" else v).replace(".", ",")
	var u: String = d[5]
	var t := "%s : %s%s%s" % [d[1], n, "" if u == "°" else " ", u]
	if d[6] != "":
		if v < -0.001:
			t += " " + d[6]
		elif v > 0.001:
			t += " " + d[7]
	return t


func _mains() -> Array:
	var r := []
	r.append(_titre("Réglage des mains"))
	r.append(_texte("Garde une main sous le panneau pour la voir changer. Ferme le menu pour essayer, il se rouvrira ici."))
	for d in REGLAGES_MAINS:
		var cle: String = d[0]
		r.append(_reglage(libelle_reglage(d), func(): pas_reglage(cle, -1), func(): pas_reglage(cle, 1)))
	r.append(_cycle("devissage_inverse", [false, true], ["inverse des aiguilles", "sens des aiguilles"], "Pour dévisser, tourner"))
	r.append(_oui_non("montrer_prise", "Montrer les points de prise"))
	if Jeu.reglages["montrer_prise"]:
		r.append(_texte("Jaune : objets. Vert : poignées. Bleu : bout de l'index (digicode)."))
	r.append(_texte("Code à m'envoyer : " + Jeu.code_mains()))
	r.append(_bouton("Remettre les mains par défaut", func(): Jeu.mains_par_defaut()))
	r.append(_bouton("Retour au confort", func(): changer_page("confort")))
	return r


func _affichage() -> Array:
	var r := []
	r.append(_titre("Affichage et son"))
	if not Jeu.en_vr:
		r.append(_oui_non("plein_ecran", "Plein écran"))
	r.append(_oui_non("sous_titres", "Sous-titres"))
	r.append(_cycle("taille_texte", VALEURS["taille_texte"], ["normale", "grande", "très grande"], "Taille du texte"))
	r.append(_oui_non("sans_clignotement", "Mode sans clignotement"))
	r.append(_cycle("luminosite", VALEURS["luminosite"], ["sombre", "normale", "claire", "très claire"], "Luminosité"))
	r.append(_bouton("Qualité de l'image : %s" % NOMS_QUALITE[Jeu.reglages["qualite"]], func(): changer_page("qualite")))
	r.append(_oui_non("contraste_indices", "Contraste renforcé des indices"))
	r.append(_oui_non("aides_immediates", "Aides immédiates"))
	var niveaux: Array = VALEURS["volume"]
	var lib := ["coupé", "25 %", "50 %", "75 %", "100 %"]
	r.append(_cycle("vol_general", niveaux, lib, "Volume général"))
	r.append(_cycle("vol_voix", niveaux, lib, "Volume des voix"))
	r.append(_cycle("vol_ambiance", niveaux, lib, "Volume de l'ambiance"))
	r.append(_cycle("vol_effets", niveaux, lib, "Volume des effets"))
	r.append(_cycle("vol_musique", niveaux, lib, "Volume de la musique"))
	r.append(_oui_non("mesures", "Mesures de performance (fichier CSV)"))
	if Jeu.reglages["mesures"]:
		r.append(_texte(Mesures.resume()))
	return r


# --- Qualité de l'image (v63) -------------------------------------------------------

const NOMS_QUALITE := {"confort": "Confort", "equilibre": "Équilibré", "qualite": "Qualité"}
const AIDE_QUALITE := {
	"confort": "Confort : l'image la plus légère, un peu moins fine. À essayer si le jeu saccade.",
	"equilibre": "Équilibré : image nette, bords un peu moins lisses, sans les effets les plus lourds.",
	"qualite": "Qualité : tous les effets de cette version (réglage de départ).",
}
const NOMS_VALEURS := {
	"non": "non", "2x": "2x", "4x": "4x", "reduits": "réduits", "moderes": "modérés", "complets": "complets",
	"reduites": "réduites", "completes": "complètes", "70": "70 %", "85": "85 %", "100": "100 %",
}


func _qualite() -> Array:
	var r := []
	r.append(_titre("Qualité de l'image"))
	var profil: String = Jeu.reglages["qualite"]
	r.append(_cycle("qualite", Jeu.CHOIX["qualite"], NOMS_QUALITE.values(), "Profil"))
	r.append(_texte(AIDE_QUALITE[profil]))
	r.append(_titre("Réglages avancés"))
	r.append(_avance("msaa", "Lissage des bords"))
	# Le Quest n'a ni ces effets ni ces ombres : pas de bouton sans effet.
	if not Jeu.mobile:
		r.append(_avance("effets", "Effets de lumière"))
		r.append(_avance("ombres", "Ombres"))
	r.append(_avance("echelle", "Finesse de l'image"))
	r.append(_bouton("Revenir aux valeurs de départ", func(): Jeu.qualite_par_defaut()))
	r.append(_oui_non("mesures", "Mesures de performance (fichier CSV)"))
	if Jeu.reglages["mesures"]:
		r.append(_texte(Mesures.resume()))
	r.append(_bouton("Retour à l'affichage", func(): changer_page("affichage")))
	return r


func _avance(cle: String, titre: String) -> Dictionary:
	var valeurs: Array = Qualite.AVANCES[cle][1]
	var libelles := valeurs.map(func(v): return NOMS_VALEURS.get(v, ""))
	libelles[0] = "selon le profil (%s)" % NOMS_VALEURS[Qualite.PROFILS[Jeu.reglages["qualite"]][cle]]
	return _cycle(Qualite.AVANCES[cle][0], valeurs, libelles, titre)


# --- Partie ------------------------------------------------------------------

## Textes du menu Partie pour chaque chapitre : lus dans le registre des chapitres (v39).
static func texte_chapitre(ch: int, cle: String, defaut: String) -> String:
	if ch < 1 or ch > Jeu.CHAPITRES:
		return defaut
	return str(Jeu.registre(ch).get(cle, defaut))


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
		r.append(_bouton(texte_chapitre(Jeu.chapitre, "recommencer", "Recommencer ce chapitre"), func(): _confirmer = true))
	# Autres chapitres (v21, v26) : proposés seulement s'ils sont ouverts, et après confirmation.
	if _confirmer_chapitre != 0:
		var vers := _confirmer_chapitre
		r.append(_bouton("Confirmer : quitter ce chapitre ? (il est gardé)", func(): principal.aller_au_chapitre(vers)))
		r.append(_bouton("Annuler", func(): _confirmer_chapitre = 0))
	else:
		for autre in range(1, Jeu.chapitre_ouvert + 1):
			if autre == Jeu.chapitre:
				continue
			var texte: String = texte_chapitre(autre, "aller_vers", "au chapitre %d" % autre)
			r.append(_bouton(("Revenir " if autre < Jeu.chapitre else "Aller ") + texte, func(): _confirmer_chapitre = autre))
	r.append(_bouton("Visite d'essai du pavillon (à part de la partie)", func(): principal.visiter_pavillon()))
	r.append(_bouton("Visite d'essai du centre de contrôle (à part de la partie)", func(): principal.visiter_controle()))
	r.append(_bouton("Visiter « Au-delà du périmètre » (chapitre 10, en préparation)", func(): principal.visiter_perimetre()))
	r.append(_bouton("Quitter le jeu", func(): principal.quitter()))
	match Jeu.etat_sauvegarde():
		"attente":
			r.append(_texte("Sauvegarde en attente : le jeu va réessayer d'écrire la partie."))
		"erreur":
			r.append(_texte("Sauvegarde impossible pour le moment. La dernière sauvegarde réussie est gardée ; le jeu réessaiera à la prochaine étape."))
		_:
			r.append(_texte("La partie est sauvegardée automatiquement après chaque étape."))
	r.append(_titre("À propos"))
	r.append(_texte(VersionJeu.texte()))
	r.append(_bouton("Crédits", func(): Jeu.lire("Crédits", texte_credits())))
	r.append(_bouton("Licences (Godot Engine, OpenXR)", func(): Jeu.lire("Licences", texte_licences())))
	return r


# --- Visite du périmètre (v77, énigmes en v78) ------------------------------------------

func _visite_perimetre() -> Array:
	var n: Perimetre = Jeu.niveau
	var r := [_titre("Visite : au-delà du périmètre"), _texte(n.objectif())]
	var ici: String = Perimetre.NOMS.get(Perimetre.nom_zone(n.position_joueur()), "")
	if ici != "":
		r.append(_texte("Tu es ici : %s." % ici))
	r.append(_bouton("Reprendre", func(): principal.fermer_menu()))
	r.append(_bouton("Récupérer un objet perdu", func(): Jeu.recuperer_objets_perdus()))
	if Jeu.en_vr:
		r.append(_bouton("Recentrer la vue", func(): principal.recentrer()))
		r.append(_bouton("Recalibrer la hauteur", func(): principal.recalibrer_hauteur()))
	r.append(_bouton("Revenir à ma partie", func(): principal.quitter_visite()))
	if _confirmer:
		r.append(_bouton("Confirmer : reprendre la visite à zéro ?", func(): principal.recommencer_visite()))
		r.append(_bouton("Annuler", func(): _confirmer = false))
	else:
		r.append(_bouton("Recommencer la visite", func(): _confirmer = true))
	r.append(_bouton("Quitter le jeu", func(): principal.quitter()))
	r.append(_texte("La visite est gardée à part. Ta partie reste comme tu l'as laissée."))
	return r


func _perimetre_carnet() -> Array:
	var n: Perimetre = Jeu.niveau
	var e := n.enigmes
	var r := [_titre("Carnet de la visite"), _texte(n.objectif()), _titre("Documents lus")]
	if e.notes.is_empty():
		r.append(_texte("Rien pour l'instant."))
	r.append_array(_paginer(e.notes.map(func(id): return _bouton("Relire : " + str(EnigmesPerimetre.NOTES[id][0]), func(): e.lire(id))),
		"Documents plus anciens", "Documents les plus récents"))
	var x := n.extras
	r.append(_titre("Preuves facultatives : %d sur %d" % [x.preuves.size(), ExtrasPerimetre.PREUVES.size()]))
	for id in x.preuves:
		r.append(_bouton("Relire : " + str(ExtrasPerimetre.PREUVES[id][0]), func(): x.lire(id)))
	r.append(_titre("Bêtises : %d sur %d" % [x.betises.size(), ExtrasPerimetre.BETISES.size()]))
	for id in x.betises:
		r.append(_texte("• " + str(ExtrasPerimetre.BETISES[id])))
	return r


func _perimetre_aides() -> Array:
	var e := (Jeu.niveau as Perimetre).enigmes
	var id := e.etape_aidee()
	return _page_aides(id, "" if id == "" else str(Perimetre.BORNES[id]["titre"]), e.aides, EnigmesPerimetre.AIDES, e.demander_aide)


# --- Visite du centre de contrôle (v72) -------------------------------------------------

func _visite_controle() -> Array:
	var c: CentreControle = Jeu.niveau
	var r := [_titre("Visite du centre de contrôle"), _texte(c.objectif())]
	var ici: String = CentreControle.NOMS.get(CentreControle.nom_zone(c.position_joueur()), "")
	if ici != "":
		r.append(_texte("Tu es ici : %s." % ici))
	r.append(_bouton("Reprendre", func(): principal.fermer_menu()))
	r.append(_bouton("Récupérer un objet perdu", func(): Jeu.recuperer_objets_perdus()))
	if Jeu.en_vr:
		r.append(_bouton("Recentrer la vue", func(): principal.recentrer()))
		r.append(_bouton("Recalibrer la hauteur", func(): principal.recalibrer_hauteur()))
	r.append(_bouton("Revenir à ma partie", func(): principal.quitter_visite()))
	if _confirmer:
		r.append(_bouton("Confirmer : reprendre la visite à zéro ?", func(): principal.recommencer_visite()))
		r.append(_bouton("Annuler", func(): _confirmer = false))
	else:
		r.append(_bouton("Recommencer la visite", func(): _confirmer = true))
	r.append(_bouton("Quitter le jeu", func(): principal.quitter()))
	r.append(_texte("La visite est gardée à part. Ta partie reste comme tu l'as laissée."))
	return r


func _controle_carnet() -> Array:
	var c: CentreControle = Jeu.niveau
	var e := c.enigmes
	var r := [_titre("Carnet de la visite"), _texte(c.objectif()), _titre("Documents lus")]
	if e.notes.is_empty():
		r.append(_texte("Rien pour l'instant."))
	r.append_array(_paginer(e.notes.map(func(id): return _bouton("Relire : " + str(EnigmesControle.NOTES[id][0]), func(): e.lire(id))),
		"Documents plus anciens", "Documents les plus récents"))
	var x := c.extras
	r.append(_titre("Preuves facultatives : %d sur %d" % [x.preuves.size(), ExtrasControle.PREUVES.size()]))
	for id in x.preuves:
		r.append(_bouton("Relire : " + str(ExtrasControle.PREUVES[id][0]), func(): x.lire(id)))
	r.append(_titre("Bêtises : %d sur %d" % [x.betises.size(), ExtrasControle.BETISES.size()]))
	for id in x.betises:
		r.append(_texte("• " + str(ExtrasControle.BETISES[id])))
	return r


func _controle_aides() -> Array:
	var c: CentreControle = Jeu.niveau
	var id := c.etape_courante()
	return _page_aides(id, "" if id == "" else str(CentreControle.BORNES[id]["titre"]), c.enigmes.aides, EnigmesControle.AIDES, c.enigmes.demander_aide)


## Page d'aide d'une visite : l'énigme en cours et ses trois niveaux.
func _page_aides(id: String, titre: String, donnees: Dictionary, textes: Dictionary, demander: Callable) -> Array:
	var r := [_titre("Aide graduée")]
	if id == "":
		r.append(_texte("Plus rien à résoudre ici."))
		return r
	r.append(_texte("Énigme : %s." % titre.to_lower()))
	var n: int = donnees.get(id, 0)
	if n < 3:
		r.append(_bouton("Demander un indice (niveau %d sur 3)" % (n + 1), func(): Jeu.dire(demander.call(), 6.0)))
	for i in n:
		r.append(_texte("• " + str(textes[id][i])))
	return r


# --- Visite du pavillon (v66) ----------------------------------------------------------

func _enigmes_visite() -> EnigmesPavillon:
	var p = Jeu.niveau
	return p.enigmes if is_instance_valid(p) and p is Pavillon else null


func _visite() -> Array:
	var r := [_titre("Visite du pavillon condamné")]
	var e := _enigmes_visite()
	if e != null:
		r.append(_texte(e.pavillon.objectif()))
	r.append(_bouton("Reprendre", func(): principal.fermer_menu()))
	r.append(_bouton("Récupérer un objet perdu", func(): Jeu.recuperer_objets_perdus()))
	if Jeu.en_vr:
		r.append(_bouton("Recentrer la vue", func(): principal.recentrer()))
		r.append(_bouton("Recalibrer la hauteur", func(): principal.recalibrer_hauteur()))
	r.append(_bouton("Revenir à ma partie", func(): principal.quitter_visite()))
	if e != null:
		r.append(_titre("Essayer une variante"))
		r.append(_texte("La visite ne lit pas le choix de ta partie. Ici, tu peux voir les trois : seules quelques phrases changent."))
		for p in ContextePavillon.PRIORITES:
			r.append(_bouton(("• " if e.pavillon.contexte.priorite == p else "") + "Acte I : " + str(ContextePavillon.NOMS[p]), func(): e.essayer_contexte(p)))
		var dernier := RapportPavillon.dernier()
		if not dernier.is_empty():
			r.append(_bouton("Relire le dernier rapport", func(): Jeu.lire(RapportPavillon.TITRE, RapportPavillon.texte(dernier))))
	if _confirmer:
		r.append(_bouton("Confirmer : reprendre la visite à zéro ?", func(): principal.recommencer_visite()))
		r.append(_bouton("Annuler", func(): _confirmer = false))
	else:
		r.append(_bouton("Recommencer la visite", func(): _confirmer = true))
	r.append(_bouton("Quitter le jeu", func(): principal.quitter()))
	r.append(_texte("La visite est gardée à part. Ta partie reste comme tu l'as laissée."))
	return r


func _visite_carnet() -> Array:
	var r := [_titre("Carnet de la visite")]
	var e := _enigmes_visite()
	if e == null:
		return r
	r.append(_texte(e.pavillon.objectif()))
	var ici: String = Pavillon.NOMS.get(Pavillon.nom_zone(e.pavillon.position_joueur()), "")
	if ici != "":
		r.append(_texte("Tu es ici : %s." % ici))
	r.append(_titre("Indices lus"))
	if e.notes.is_empty():
		r.append(_texte("Rien pour l'instant."))
	r.append_array(_paginer(e.notes.map(func(id): return _bouton("Relire : " + str(EnigmesPavillon.NOTES[id][0]), func(): e.lire(id))),
		"Indices plus anciens", "Indices les plus récents"))
	var x := e.pavillon.extras
	r.append(_titre("Preuves facultatives : %d sur %d" % [x.preuves.size(), ExtrasPavillon.PREUVES.size()]))
	for id in x.preuves:
		r.append(_bouton("Relire : " + str(ExtrasPavillon.PREUVES[id][0]), func(): x.lire(id)))
	r.append(_titre("Bêtises : %d sur %d" % [x.betises.size(), ExtrasPavillon.BETISES.size()]))
	for id in x.betises:
		r.append(_texte("• " + str(ExtrasPavillon.BETISES[id])))
	return r


## Les aides de la visite sont toujours ouvertes : ici, rien n'est noté dans un rapport.
func _visite_aides() -> Array:
	var e := _enigmes_visite()
	if e == null:
		return [_titre("Aide graduée")]
	var id := e.etape_courante()
	return _page_aides(id, "" if id == "" else str(Pavillon.BORNES[id]["titre"]), e.aides, EnigmesPavillon.AIDES, e.demander_aide)


# --- Crédits et licences -----------------------------------------------------------
# Textes complets fournis avec le jeu : CREDITS.txt, GODOT_COPYRIGHT.txt, AUTRES_LICENCES.txt
# (dossier licences du dépôt). Le texte de la voix change avec la voix choisie.

const CREDIT_VOIX := "Voix de l'interphone : synthèse SVOX Pico (licence Apache 2.0), passée dans un vieux haut-parleur."
const CREDIT_MUSIQUES := "Musiques : composées pour ce jeu, avec les instruments FluidR3 GM de Frank Wen (licence MIT)."
const COPYRIGHT_VENDORS := "Copyright (c) 2022-present Godot XR contributors (see CONTRIBUTORS.md)."


static func texte_credits() -> String:
	var v: Dictionary = Engine.get_version_info()
	return "\n".join([
		"ASILE — Le Protocole 17. Chapitre 1 : la chambre 17. Chapitre 2 : l'aile abandonnée.",
		"Un jeu gratuit de janintibo-art.",
		"",
		"Moteur : Godot Engine %d.%d.%d, licence MIT (godotengine.org)." % [v["major"], v["minor"], v["patch"]],
		"Réalité virtuelle : OpenXR et le greffon Godot OpenXR Vendors (licence MIT). Sur le Quest, chargeur OpenXR de Meta (licence Apache 2.0).",
		CREDIT_VOIX,
		CREDIT_MUSIQUES,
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
