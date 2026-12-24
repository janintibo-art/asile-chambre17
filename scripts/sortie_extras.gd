class_name ExtrasSortie
extends Node
## Chapitre 6 : ce qui est facultatif à la sortie de service (v47). Rien de tout cela ne bloque
## ni ne débloque une énigme, ni ne déclenche de rencontre.
##
##   P61  registre des sorties (poste)                 GAG61  badges VISITEUR (orientation), 3 au
##   P62  brochure et tirage du décor, lus tous les           plus, le dernier « NON AUTORISÉ »
##        deux (orientation)                           GAG62  bouton météo (faux hall)
##   P63  étiquette du projecteur (contrôle)           GAG63  tampon « SORTI » (vestiaire), 6 marques
##   P64  carnet de la liaison                         GAG64  interphone automatique (poste), jamais
##                                                            pendant l'appel de T-06

const TITRE_P61 := "Registre des sorties"
const TEXTE_P61 := "« 17 sorties déclarées à la même seconde. »"
const TITRE_BROCHURE := "Brochure « Votre nouvelle vie »"
const TEXTE_BROCHURE := "En couverture, un ciel bleu uniforme au-dessus d'une pelouse. Au dos : « Visuel commun aux établissements du réseau. »"
const TITRE_TIRAGE := "Tirage « décor extérieur n° 4 »"
const TEXTE_TIRAGE := "Le même ciel, la même pelouse. Tampon : « Validé pour les sites 02, 04, 11 et 17. »"
const TITRE_P62 := "Un ciel pour plusieurs établissements"
const TEXTE_P62 := "« Le même ciel est utilisé pour plusieurs établissements. »"
const TITRE_P63 := "Étiquette du projecteur"
const TEXTE_P63 := "« Générateur de scène — sortie rassurante, modèle 04. »"
const TITRE_P64 := "Message hors procédure"
const TEXTE_P64 := "« L'ordre de suspension a été copié sur un support indépendant. Authenticité à vérifier. »"
const MAX_BADGES := 3
const MAX_TAMPONS := 6
const METEO := "Beau temps indisponible. Merci de renouveler votre demande."
const INTERPHONE := "Interphone : « Pour quitter l'établissement, veuillez patienter jusqu'à votre départ. »"

var sortie: SortieService
var registre: Bouton
var brochure: Bouton
var tirage: Bouton
var etiquette_projecteur: Bouton
var carnet: Bouton
var distributeur: Bouton
var badges := 0
var _badges: Array = []
var meteo: Bouton
var _ecran_meteo: Label3D
var tampon: Bouton
var tampons := 0
var _marques: Array = []
var interphone: Bouton
var _fin_gag := -10.0
var _sons_gags: Array = []


func _init(s: SortieService = null) -> void:
	sortie = s


func construire() -> void:
	_registre()
	_brochure_et_tirage()
	_etiquette_projecteur()
	_carnet()
	_distributeur()
	_meteo()
	_tampon()
	_interphone()


func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	sortie.add_child(b)
	b.forme_boite(taille)
	return b


func _b(parent: Node3D, taille: Vector3, pos: Vector3, mat: Material, zone: String, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := Fab.boite(parent, taille, pos, mat, rot)
	mi.layers = int(SortieService.COUCHES[zone]) | 1
	return mi


func _son_gag(nom: String, position: Vector3, volume := 0.0, hauteur := 1.0) -> void:
	var j := Sons.jouer(nom, position, volume, hauteur)
	_sons_gags = _sons_gags.filter(func(x): return Sons.en_cours(x))
	if j > 0:
		_sons_gags.append(j)


## Les sons des gags se taisent (fin du chapitre, appel de T-06).
func couper_sons() -> void:
	for j in _sons_gags:
		Sons.arreter(j)
	_sons_gags = []


func arreter_tout() -> void:
	couper_sons()


func _appel_prioritaire() -> bool:
	return sortie.enigmes != null and sortie.enigmes.v66_en_cours()


# =========================================================================
# Preuves P61 à P64 (une seule entrée par preuve, rien ne conditionne la sortie)
# =========================================================================

func _registre() -> void:
	var z := "poste"
	registre = _bouton("RegistreSorties", "Lire le registre des sorties", Fab.t_pos(Vector3(50.3, 1.04, 2.25), Vector3(0, 6, 0)), Vector3(0.4, 0.08, 0.3))
	registre.sur_activer = func(_t): lire_registre()
	_b(registre, Vector3(0.3, 0.004, 0.2), Vector3(0, 0.002, 0), Fab.m_papier(), z)


func lire_registre() -> void:
	Jeu.ajouter_note("P61", TITRE_P61, TEXTE_P61)
	Jeu.lire(TITRE_P61, TEXTE_P61)


func _brochure_et_tirage() -> void:
	var z := "orientation"
	brochure = _bouton("Brochure", "Lire une brochure", Fab.t_pos(Vector3(59.27, 0.88, 2.2), Vector3(0, -90, 0)), Vector3(0.24, 0.34, 0.06))
	brochure.sur_activer = func(_t): lire_brochure()
	tirage = _bouton("TirageDecor", "Regarder le tirage", Fab.t_pos(Vector3(56.45, 0.76, 1.5), Vector3(0, -8, 0)), Vector3(0.26, 0.04, 0.2))
	_b(tirage, Vector3(0.22, 0.003, 0.16), Vector3.ZERO, Fab.simple("tirage_ciel", Color("#a9c6dc"), 0.9), z)
	_b(tirage, Vector3(0.22, 0.0035, 0.05), Vector3(0, 0.0005, 0.055), Fab.simple("tirage_pelouse", Color("#7fa36a"), 0.9), z)
	Fab.texte(tirage, "DÉCOR N° 4", Vector3(0, 0.003, -0.05), 22, 0.0006, Vector3(-90, 0, 0), Color("#22241f"))
	tirage.sur_activer = func(_t): lire_tirage()


func lire_brochure() -> void:
	Jeu.ajouter_note("N6P_brochure", TITRE_BROCHURE, TEXTE_BROCHURE)
	Jeu.lire(TITRE_BROCHURE, TEXTE_BROCHURE)
	_comparer_ciels()


func lire_tirage() -> void:
	Jeu.ajouter_note("N6P_tirage", TITRE_TIRAGE, TEXTE_TIRAGE)
	Jeu.lire(TITRE_TIRAGE, TEXTE_TIRAGE)
	_comparer_ciels()


## P62 s'écrit quand les deux tirages ont été lus (ordre libre).
func _comparer_ciels() -> void:
	if Jeu.chapitre != 6 or Jeu.a_note("P62"):
		return
	if Jeu.a_note("N6P_brochure") and Jeu.a_note("N6P_tirage"):
		Jeu.ajouter_note("P62", TITRE_P62, TEXTE_P62)
		Jeu.dire("La brochure et le tirage : le même ciel, pour plusieurs établissements.", 4.0)


func _etiquette_projecteur() -> void:
	etiquette_projecteur = _bouton("EtiquetteProjecteur", "Lire l'étiquette du projecteur", Fab.t_pos(Vector3(65.4, 0.85, 2.881), Vector3(0, 180, 0)), Vector3(0.32, 0.12, 0.04))
	etiquette_projecteur.sur_activer = func(_t): lire_etiquette()
	Fab.texte(etiquette_projecteur, "GÉNÉRATEUR DE SCÈNE\nMODÈLE 04", Vector3(0, 0, 0.004), 18, 0.0007, Vector3.ZERO, Color("#22241f"))


func lire_etiquette() -> void:
	Jeu.ajouter_note("P63", TITRE_P63, TEXTE_P63)
	Jeu.lire(TITRE_P63, TEXTE_P63)


func _carnet() -> void:
	carnet = _bouton("CarnetLiaison", "Lire le carnet", Fab.t_pos(Vector3(57.5, 0.77, 12.3), Vector3(0, -8, 0)), Vector3(0.22, 0.05, 0.28))
	carnet.sur_activer = func(_t): lire_carnet()


func lire_carnet() -> void:
	Jeu.ajouter_note("P64", TITRE_P64, TEXTE_P64)
	Jeu.lire(TITRE_P64, TEXTE_P64)


# =========================================================================
# Bêtises GAG61 à GAG64 (comptées une seule fois chacune)
# =========================================================================

func _distributeur() -> void:
	var z := "orientation"
	distributeur = _bouton("DistributeurBadges", "Demander un badge VISITEUR", Fab.t_pos(Vector3(54.7, 1.05, 1.0), Vector3(0, 90, 0)), Vector3(0.18, 0.1, 0.06))
	_b(distributeur, Vector3(0.14, 0.06, 0.02), Vector3.ZERO, Fab.simple("touche_badge", Color("#cfe0c8"), 0.5), z)
	Fab.texte(distributeur, "BADGE", Vector3(0, 0, 0.012), 22, 0.0007, Vector3.ZERO, Color("#22241f"))
	distributeur.sur_activer = func(_t): distribuer(true)
	_b(sortie, Vector3(0.18, 0.02, 0.3), Vector3(54.77, 0.86, 1.0), Fab.m_metal_brut(), z)
	for k in MAX_BADGES:
		var badge := _b(sortie, Vector3(0.086, 0.004, 0.054), Vector3(54.77, 0.873 + k * 0.005, 0.9 + k * 0.1), Fab.simple("badge_visiteur", Color("#e8e4d6"), 0.6), z, Vector3(0, 90 + 10.0 * k - 10.0, 0))
		Fab.texte(badge, "VISITEUR\nNON\nAUTORISÉ" if k == MAX_BADGES - 1 else "VISITEUR", Vector3(0, 0.003, 0), 18, 0.0007, Vector3(-90, 0, 0), Color("#8d2f28") if k == MAX_BADGES - 1 else Color("#22241f"))
		badge.visible = false
		_badges.append(badge)


## GAG61 : trois badges au plus ; le dernier n'autorise rien (aucun n'ouvre une porte).
func distribuer(avec_son: bool) -> void:
	if sortie.chapitre_fini or Jeu.temps() < _fin_gag:
		return
	_fin_gag = Jeu.temps() + 0.8
	Jeu.noter_betise("badges")
	if badges >= MAX_BADGES:
		if avec_son:
			Jeu.dire("Le distributeur reste muet. Les visiteurs non autorisés sont au complet.", 3.5)
		return
	badges += 1
	_montrer_badges()
	if avec_son:
		_son_gag("sfx_distributeur", distributeur.global_position, -4.0)
		Jeu.dire("Un badge sort : « VISITEUR NON AUTORISÉ »." if badges == MAX_BADGES else "Un badge sort : « VISITEUR ». Bienvenue chez vous.", 3.0)
	Jeu.demander_sauvegarde()


func _montrer_badges() -> void:
	for k in MAX_BADGES:
		(_badges[k] as Node3D).visible = k < badges


func _meteo() -> void:
	var z := "hall"
	meteo = _bouton("BoutonMeteo", "Demander la météo", Fab.t_pos(Vector3(71.5, 1.0, 7.43), Vector3(0, 180, 0)), Vector3(0.14, 0.1, 0.05))
	_b(meteo, Vector3(0.1, 0.06, 0.02), Vector3.ZERO, Fab.simple("touche_meteo", Color("#f2c45a"), 0.5), z)
	Fab.texte(meteo, "☀", Vector3(0, 0, 0.012), 40, 0.0008, Vector3.ZERO, Color("#22241f"))
	meteo.sur_activer = func(_t): demander_meteo(true)
	_ecran_meteo = Fab.texte(sortie, "PRÉVISION : BEAU", Vector3(71.5, 1.15, 7.44), 20, 0.0007, Vector3(0, 180, 0), Color("#22241f"))


## GAG62 : l'écran répond, sans aucune variation de lumière.
func demander_meteo(avec_son: bool) -> void:
	if sortie.chapitre_fini or Jeu.temps() < _fin_gag:
		return
	_fin_gag = Jeu.temps() + 0.8
	Jeu.noter_betise("meteo")
	_ecran_meteo.text = "BEAU TEMPS\nINDISPONIBLE"
	if avec_son:
		_son_gag("sfx_clic", meteo.global_position, -6.0)
		Jeu.dire(METEO, 3.5)


func _tampon() -> void:
	var z := "vestiaire"
	var feuille := Vector3(52.6, 0.906, 8.5)
	for k in MAX_TAMPONS:
		var l := Fab.texte(sortie, "SORTI", feuille + Vector3(-0.08 + (k % 3) * 0.08, 0.0005 + k * 0.0001, -0.05 + (k / 3) * 0.08), 26, 0.0007, Vector3(-90, 15.0 * (k % 2) - 8.0, 0), Color("#8d2f28"))
		l.visible = false
		_marques.append(l)
	tampon = _bouton("TamponSorti", "Tampon SORTI", Fab.t_pos(Vector3(52.95, 0.95, 8.45)), Vector3(0.08, 0.1, 0.08))
	_b(tampon, Vector3(0.06, 0.04, 0.05), Vector3(0, -0.02, 0), Fab.simple("tampon_bois", Color("#6b4a2e"), 0.8), z)
	_b(tampon, Vector3(0.03, 0.05, 0.03), Vector3(0, 0.02, 0), Fab.simple("tampon_manche", Color("#2a2c27"), 0.6), z)
	tampon.fn_invite = func(_t): return "Tamponner le formulaire de sortie"
	tampon.sur_activer = func(_t): tamponner(true)


## GAG63 : six marques au plus sur le formulaire factice.
func tamponner(avec_son: bool) -> void:
	if sortie.chapitre_fini or Jeu.temps() < _fin_gag:
		return
	_fin_gag = Jeu.temps() + 0.8
	Jeu.noter_betise("tampon")
	if tampons >= MAX_TAMPONS:
		if avec_son:
			Jeu.dire("Le formulaire est plein. Officiellement, tu es sorti six fois.", 3.5)
		return
	tampons += 1
	_montrer_tampons()
	if avec_son:
		_son_gag("sfx_tampon", tampon.global_position, -2.0)
		Jeu.dire("SORTI. Le formulaire est formel ; la porte, moins.", 3.0)
	Jeu.demander_sauvegarde()


func _montrer_tampons() -> void:
	for k in MAX_TAMPONS:
		(_marques[k] as Node3D).visible = k < tampons


func _interphone() -> void:
	interphone = _bouton("InterphonePoste", "Interphone automatique", Fab.t_pos(Vector3(52.0, 1.25, 2.06)), Vector3(0.22, 0.32, 0.05))
	interphone.fn_invite = func(_t): return "Appeler l'interphone automatique"
	interphone.sur_activer = func(_t): appeler(true)


## GAG64 : une réponse à la fois ; pendant l'appel de T-06, la ligne est occupée.
func appeler(avec_son: bool) -> void:
	if sortie.chapitre_fini or Jeu.temps() < _fin_gag:
		return
	if _appel_prioritaire():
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
	return {"badges": badges, "tampons": tampons}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	for regle in [["badges", MAX_BADGES], ["tampons", MAX_TAMPONS]]:
		if d.has(regle[0]):
			var x = d[regle[0]]
			if not Jeu._nombre_fini(x) or float(x) != floorf(float(x)) or int(x) < 0 or int(x) > int(regle[1]):
				return false
	return true


func restaurer_etat() -> void:
	var pieces: Dictionary = Jeu.etats_pieces if pieces_valides(Jeu.etats_pieces) else {}
	badges = clampi(int(pieces.get("badges", 0)), 0, MAX_BADGES)
	_montrer_badges()
	tampons = clampi(int(pieces.get("tampons", 0)), 0, MAX_TAMPONS)
	_montrer_tampons()
