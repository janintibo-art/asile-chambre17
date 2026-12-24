class_name ExtrasLabo
extends Node
## Chapitre 5 : ce qui est facultatif dans le laboratoire L-04 (v40). Rien de tout cela ne
## bloque ni ne débloque une énigme, ni ne déclenche de rencontre.
##
##   P51  registre des transferts (accueil)          G51  tampon CONFIDENTIEL (accueil), 4 marques
##   P52  photographie lue dans les deux phases       G52  distributeur d'étiquettes vide
##        de la référence                                  (préparation), 3 étiquettes au plus
##   P53  boîte d'étiquettes (préparation)            G53  TEST IMPRIMANTE (référence)
##   P54  bon du tiroir (originaux)                   G54  interphone de bureau (originaux), jamais
##                                                         pendant la lecture de V54

const TITRE_P51 := "Registre des transferts"
const TEXTE_P51 := "« Trois identités produites pour une seule session. Les noms ne doivent pas apparaître simultanément dans les écrans de consultation. »"
const TITRE_P52A := "Photographie de session (AVANT)"
const TEXTE_P52A := "Photographie de l'appareil d'essai. Horodatage 03:17. Session n° 17-A."
const TITRE_P52B := "Photographie de session (APRÈS)"
const TEXTE_P52B := "Photographie de l'appareil d'essai. Horodatage 03:17. Session n° 17-C."
const TITRE_P52 := "Deux photographies de la même session"
const TEXTE_P52 := "« Même appareil, même heure : 03:17. Le numéro de session diffère. »"
const TITRE_P53 := "Boîte d'étiquettes"
const TEXTE_P53 := "« ÉCHO R-51 — trace artificielle. Aucun transfert de patient. »"
const TITRE_P54 := "Bon de conservation"
const TEXTE_P54 := "« Demande de conservation externe refusée. Motif : risque de divulgation des divergences. »"
const MAX_TAMPONS := 4
const MAX_ETIQUETTES := 3
const INTERPHONE := "Interphone : « Pour toute question sur votre mémoire, merci de rappeler lorsque vous vous en souviendrez. »"

var labo: Laboratoire
var registre: Bouton
var photo: Bouton
var _legende_photo: Label3D
var boite_etiquettes: Bouton
var tiroir_bon: Bouton
var tiroir_bon_ouvert := false
var tampon: Bouton
var tampons := 0
var _marques: Array = []
var distributeur: Bouton
var etiquettes := 0
var _etiquettes: Array = []
var test_imprimante: Bouton
var interphone: Bouton
var _fin_gag := -10.0
var _sons_gags: Array = []


func _init(l: Laboratoire = null) -> void:
	labo = l


func construire() -> void:
	_registre()
	_photographie()
	_boite_etiquettes()
	_tiroir_bon()
	_tampon()
	_distributeur()
	_test_imprimante()
	_interphone()
	if labo.enigmes != null:
		labo.enigmes.phase_ref.appliquee.connect(func(_a): _montrer_photo())
	_montrer_photo()


func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	labo.add_child(b)
	b.forme_boite(taille)
	return b


func _b(parent: Node3D, taille: Vector3, pos: Vector3, mat: Material, zone: String, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := Fab.boite(parent, taille, pos, mat, rot)
	mi.layers = int(Laboratoire.COUCHES[zone]) | 1
	return mi


func _son_gag(nom: String, position: Vector3, volume := 0.0, hauteur := 1.0) -> void:
	var j := Sons.jouer(nom, position, volume, hauteur)
	_sons_gags = _sons_gags.filter(func(x): return Sons.en_cours(x))
	if j > 0:
		_sons_gags.append(j)


## Les sons des gags se taisent (fin du chapitre, lecture de V54).
func couper_sons() -> void:
	for j in _sons_gags:
		Sons.arreter(j)
	_sons_gags = []


func arreter_tout() -> void:
	couper_sons()


func _lecture_prioritaire() -> bool:
	return labo.enigmes != null and labo.enigmes.lecture_en_cours()


# =========================================================================
# Preuves P51 à P54
# =========================================================================

func _registre() -> void:
	var z := "accueil"
	registre = _bouton("RegistreTransferts", "Lire le registre des transferts", Fab.t_pos(Vector3(29.0, 1.35, 0.15)), Vector3(0.42, 0.3, 0.05))
	_b(registre, Vector3(0.4, 0.28, 0.03), Vector3.ZERO, Fab.simple("registre_cuir", Color("#3c4a52"), 0.8), z)
	_b(registre, Vector3(0.3, 0.08, 0.004), Vector3(0, 0.05, 0.017), Fab.simple("etiquette", Color("#e3dcc5"), 0.9), z)
	Fab.texte(registre, "SESSIONS\nL-04", Vector3(0, 0.05, 0.02), 24, 0.0007, Vector3.ZERO, Color("#22241f"))
	registre.sur_activer = func(_t):
		Jeu.ajouter_note("P51", TITRE_P51, TEXTE_P51)
		Jeu.lire(TITRE_P51, TEXTE_P51)


func _photographie() -> void:
	var z := "reference"
	photo = _bouton("PhotoSession", "Regarder la photographie", Fab.t_pos(Vector3(32.12, 1.5, 1.6), Vector3(0, 90, 0)), Vector3(0.36, 0.3, 0.04))
	_b(photo, Vector3(0.34, 0.28, 0.02), Vector3.ZERO, Fab.simple("cadre_photo", Color("#2a2c27"), 0.6), z)
	_b(photo, Vector3(0.28, 0.2, 0.004), Vector3(0, 0.02, 0.012), Fab.simple("tirage_gris", Color("#9a9a8e"), 0.8), z)
	_b(photo, Vector3(0.08, 0.12, 0.002), Vector3(0, 0.02, 0.0155), Fab.simple("silhouette_appareil", Color("#3a3d40"), 0.8), z)
	_legende_photo = Fab.texte(photo, "", Vector3(0, -0.105, 0.013), 20, 0.0006, Vector3.ZERO, Color("#e9e2cf"))
	photo.sur_activer = func(_t): regarder_photo()


func _montrer_photo() -> void:
	var avant := labo.enigmes != null and labo.enigmes.phase_ref.appliquee_avant
	_legende_photo.text = "03:17 — SESSION 17-A" if avant else "03:17 — SESSION 17-C"


## La photographie lue dans chaque phase : la preuve s'écrit après les deux lectures.
func regarder_photo() -> void:
	var avant := labo.enigmes != null and labo.enigmes.phase_ref.stable(true)
	if labo.enigmes != null and labo.enigmes.phase_ref.en_transition():
		Jeu.dire("La lumière change : attendre la fin du changement de phase.", 3.0)
		return
	if avant:
		Jeu.ajouter_note("N5P_avant", TITRE_P52A, TEXTE_P52A)
		Jeu.lire(TITRE_P52A, TEXTE_P52A)
	else:
		Jeu.ajouter_note("N5P_apres", TITRE_P52B, TEXTE_P52B)
		Jeu.lire(TITRE_P52B, TEXTE_P52B)
	_comparer_photos()


func _comparer_photos() -> void:
	if Jeu.chapitre != 5 or Jeu.a_note("P52"):
		return
	if Jeu.a_note("N5P_avant") and Jeu.a_note("N5P_apres"):
		Jeu.ajouter_note("P52", TITRE_P52, TEXTE_P52)
		Jeu.dire("Même appareil, même heure. Pas le même numéro de session.", 4.0)


func _boite_etiquettes() -> void:
	var z := "preparation"
	boite_etiquettes = _bouton("BoiteEtiquettes", "Lire l'étiquette de la boîte", Fab.t_pos(Vector3(27.2, 0.96, 12.35)), Vector3(0.26, 0.14, 0.2))
	_b(boite_etiquettes, Vector3(0.24, 0.12, 0.18), Vector3.ZERO, Fab.simple("boite_carton", Color("#9a8460"), 0.9), z)
	_b(boite_etiquettes, Vector3(0.16, 0.05, 0.002), Vector3(0, 0.01, -0.091), Fab.simple("etiquette", Color("#e3dcc5"), 0.9), z)
	Fab.texte(boite_etiquettes, "ÉCHO R-51", Vector3(0, 0.01, -0.093), 20, 0.0006, Vector3(0, 180, 0), Color("#22241f"))
	boite_etiquettes.sur_activer = func(_t):
		Jeu.ajouter_note("P53", TITRE_P53, TEXTE_P53)
		Jeu.lire(TITRE_P53, TEXTE_P53)


func _tiroir_bon() -> void:
	var z := "originaux"
	tiroir_bon = _bouton("TiroirBon", "Tiroir du bureau", Fab.t_pos(Vector3(43.09, 0.6, 2.6), Vector3(0, -90, 0)), Vector3(0.5, 0.14, 0.04))
	_b(tiroir_bon, Vector3(0.48, 0.12, 0.012), Vector3.ZERO, Fab.m_bois(), z)
	_b(tiroir_bon, Vector3(0.12, 0.02, 0.02), Vector3(0, 0, 0.014), Fab.m_metal_brut(), z)
	tiroir_bon.fn_invite = func(_t): return "Lire le bon de conservation" if tiroir_bon_ouvert else "Ouvrir le tiroir du bureau"
	tiroir_bon.sur_activer = func(_t): lire_bon(true)


func lire_bon(avec_son: bool) -> void:
	if not tiroir_bon_ouvert:
		tiroir_bon_ouvert = true
		tiroir_bon.position.x -= 0.22
		if avec_son:
			Sons.jouer("sfx_tiroir", tiroir_bon.global_position, -6.0)
	Jeu.ajouter_note("P54", TITRE_P54, TEXTE_P54)
	if avec_son:
		Jeu.lire(TITRE_P54, TEXTE_P54)


# =========================================================================
# Gags G51 à G54
# =========================================================================

func _tampon() -> void:
	var z := "accueil"
	var feuille := _b(labo, Vector3(0.21, 0.002, 0.3), Vector3(27.45, 1.003, 2.12), Fab.m_papier(), z, Vector3(0, -6, 0))
	feuille.name = "FeuilleConfidentielle"
	Fab.texte(feuille, "CONFIDENTIEL", Vector3(0, 0.0015, -0.08), 26, 0.0007, Vector3(-90, 0, 0), Color("#8d2f28"))
	for k in MAX_TAMPONS:
		var l := Fab.texte(feuille, "CONFIDENTIEL", Vector3(0.01 * k, 0.0016 + k * 0.0001, -0.03 + k * 0.035), 24, 0.0007, Vector3(-90, 8.0 * k - 10.0, 0), Color("#8d2f28"))
		l.visible = false
		_marques.append(l)
	tampon = _bouton("Tampon", "Tampon CONFIDENTIEL", Fab.t_pos(Vector3(27.75, 1.05, 2.15)), Vector3(0.08, 0.1, 0.08))
	_b(tampon, Vector3(0.06, 0.04, 0.05), Vector3(0, -0.02, 0), Fab.simple("tampon_bois", Color("#6b4a2e"), 0.8), z)
	_b(tampon, Vector3(0.03, 0.05, 0.03), Vector3(0, 0.02, 0), Fab.simple("tampon_manche", Color("#2a2c27"), 0.6), z)
	tampon.fn_invite = func(_t): return "Tamponner la feuille"
	tampon.sur_activer = func(_t): tamponner(true)


## G51 : la feuille est déjà tamponnée ; on peut encore la rendre plus confidentielle.
func tamponner(avec_son: bool) -> void:
	if labo.chapitre_fini or Jeu.temps() < _fin_gag:
		return
	_fin_gag = Jeu.temps() + 0.8
	Jeu.noter_betise("tampon")
	if tampons >= MAX_TAMPONS:
		if avec_son:
			Jeu.dire("Il n'y a plus de place sur la feuille. Elle est au maximum de sa confidentialité.", 3.5)
		return
	tampons += 1
	_montrer_tampons()
	if avec_son:
		_son_gag("sfx_tampon", tampon.global_position, -2.0)
		Jeu.dire("Ce document est désormais deux fois plus confidentiel.", 3.5)
	Jeu.demander_sauvegarde()


func _montrer_tampons() -> void:
	for k in MAX_TAMPONS:
		(_marques[k] as Node3D).visible = k < tampons


func _distributeur() -> void:
	var z := "preparation"
	distributeur = _bouton("Distributeur", "Distributeur d'étiquettes", Fab.t_pos(Vector3(28.9, 1.0, 12.3)), Vector3(0.18, 0.14, 0.14))
	_b(distributeur, Vector3(0.16, 0.12, 0.12), Vector3.ZERO, Fab.simple("distributeur", Color("#c9c2a6"), 0.6), z)
	_b(distributeur, Vector3(0.1, 0.01, 0.02), Vector3(0, 0.02, -0.062), Fab.m_noir(), z)
	distributeur.fn_invite = func(_t): return "Distributeur d'étiquettes (vide)"
	distributeur.sur_activer = func(_t): distribuer(true)
	for k in MAX_ETIQUETTES:
		var e := _b(labo, Vector3(0.09, 0.002, 0.03), Vector3(28.6 - k * 0.12, 0.902 + k * 0.001, 12.15), Fab.simple("etiquette_blanche", Color("#f2efe4"), 0.9), z, Vector3(0, 12.0 * k - 8.0, 0))
		Fab.texte(e, "ÉTIQUETTE\nMANQUANTE", Vector3(0, 0.0015, 0), 18, 0.0005, Vector3(-90, 0, 0), Color("#22241f"))
		e.visible = false
		_etiquettes.append(e)


## G52 : le distributeur vide imprime l'étiquette de son propre manque (3 au plus, sans obstacle).
func distribuer(avec_son: bool) -> void:
	if labo.chapitre_fini or Jeu.temps() < _fin_gag:
		return
	_fin_gag = Jeu.temps() + 0.8
	Jeu.noter_betise("etiquette")
	if etiquettes >= MAX_ETIQUETTES:
		if avec_son:
			Jeu.dire("Le distributeur cliquette. Il a épuisé jusqu'à son manque d'étiquettes.", 3.5)
		return
	etiquettes += 1
	_montrer_etiquettes()
	if avec_son:
		_son_gag("sfx_distributeur", distributeur.global_position, -4.0)
		Jeu.dire("Une étiquette sort : « ÉTIQUETTE MANQUANTE ».", 3.0)
	Jeu.demander_sauvegarde()


func _montrer_etiquettes() -> void:
	for k in MAX_ETIQUETTES:
		(_etiquettes[k] as Node3D).visible = k < etiquettes


func _test_imprimante() -> void:
	var z := "reference"
	var t := Fab.t_pos(Vector3(37.3, 0, 2.4), Vector3(0, -90, 0))
	test_imprimante = _bouton("TestImprimante", "TEST IMPRIMANTE", t * Fab.t_pos(Vector3(-0.36, 0.84, 0.27), Vector3(-60, 0, 0)), Vector3(0.17, 0.06, 0.03))
	_b(test_imprimante, Vector3(0.15, 0.05, 0.015), Vector3.ZERO, Fab.simple("touche_test", Color("#b8b0a0"), 0.5), z)
	Fab.texte(test_imprimante, "TEST\nIMPRIMANTE", Vector3(0, 0, 0.009), 20, 0.0006)
	test_imprimante.sur_activer = func(_t): tester_imprimante(true)


## G53 : rien ne sort, surtout pas un ticket essentiel.
func tester_imprimante(avec_son: bool) -> void:
	if labo.chapitre_fini or Jeu.temps() < _fin_gag:
		return
	_fin_gag = Jeu.temps() + 0.8
	Jeu.noter_betise("imprimante")
	if avec_son:
		_son_gag("sfx_imprimante", test_imprimante.global_position, -8.0, 1.3)
		Jeu.dire("« Test réussi. Papier indisponible. »", 3.0)


func _interphone() -> void:
	var z := "originaux"
	interphone = _bouton("Interphone", "Interphone de bureau", Fab.t_pos(Vector3(38.12, 1.35, 1.4), Vector3(0, 90, 0)), Vector3(0.16, 0.22, 0.06))
	_b(interphone, Vector3(0.14, 0.2, 0.04), Vector3.ZERO, Fab.simple("interphone", Color("#c9c2a6"), 0.6), z)
	_b(interphone, Vector3(0.05, 0.03, 0.01), Vector3(0, -0.05, 0.022), Fab.simple("touche_appel", Color("#8d2f28"), 0.6), z)
	Fab.texte(interphone, "SERVICE\nMÉMOIRE", Vector3(0, 0.05, 0.021), 20, 0.0006, Vector3.ZERO, Color("#22241f"))
	interphone.fn_invite = func(_t): return "Appeler le service mémoire"
	interphone.sur_activer = func(_t): appeler(true)


## G54 : une voix à la fois ; pendant la lecture de V54, la ligne reste occupée (rien n'est noté).
func appeler(avec_son: bool) -> void:
	if labo.chapitre_fini or Jeu.temps() < _fin_gag:
		return
	if _lecture_prioritaire():
		if avec_son:
			Jeu.dire("La ligne est occupée.", 2.0)
		return
	_fin_gag = Jeu.temps() + 5.0
	Jeu.noter_betise("interphone")
	if avec_son:
		_son_gag("sfx_gresillement", interphone.global_position, -10.0)
		Jeu.afficher_sous_titre(INTERPHONE, 5.0)


# =========================================================================
# Sauvegarde
# =========================================================================

func etat_pieces() -> Dictionary:
	return {"tampons": tampons, "etiquettes": etiquettes, "tiroir_bon": tiroir_bon_ouvert}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	for regle in [["tampons", MAX_TAMPONS], ["etiquettes", MAX_ETIQUETTES]]:
		if d.has(regle[0]):
			var x = d[regle[0]]
			if not Jeu._nombre_fini(x) or float(x) != floorf(float(x)) or int(x) < 0 or int(x) > int(regle[1]):
				return false
	if d.has("tiroir_bon") and typeof(d["tiroir_bon"]) != TYPE_BOOL:
		return false
	return true


func restaurer_etat() -> void:
	var pieces: Dictionary = Jeu.etats_pieces if pieces_valides(Jeu.etats_pieces) else {}
	tampons = clampi(int(pieces.get("tampons", 0)), 0, MAX_TAMPONS)
	_montrer_tampons()
	etiquettes = clampi(int(pieces.get("etiquettes", 0)), 0, MAX_ETIQUETTES)
	_montrer_etiquettes()
	if bool(pieces.get("tiroir_bon", false)) and not tiroir_bon_ouvert:
		tiroir_bon_ouvert = true
		tiroir_bon.position.x -= 0.22
	_montrer_photo()
