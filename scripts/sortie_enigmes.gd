class_name EnigmesSortie
extends Node
## Chapitre 6 : les énigmes de la sortie de service (v47), E41 à E48, sans combat.
##
##   E41  les formalités : SORTIE au terminal du poste imprime T61 (et N61) ; T61 au lecteur du
##        faux hall ouvre la porte (le ticket est capturé).
##   E42  un monde trop parfait : RELEVER PHOTO à l'orientation (N62A) ; OBSERVER au panneau
##        d'entretien du hall montre deux vues fixes côte à côte, RELEVER BOUCLE (N62B). Ordre libre.
##   E43  la contradiction : au comparateur du poste, trois conclusions écrites ; « simulation
##        enregistrée » imprime C61 (une fois, N63) ; C61 au lecteur du contrôle ouvre la porte
##        (la carte reste en main).
##   E44  les coulisses : pupitre AVANT / APRÈS du contrôle ; RELEVER dans chaque phase, puis le
##        sélecteur sur COUR et VALIDER en AVANT stable (N64) : l'atelier s'ouvre, l'image du hall
##        s'éteint doucement.
##   E45  le Veilleur G-61 : depuis le sol vert du refuge, STATION puis VALIDER (il rejoint son
##        quai par un trajet vérifié) puis CONFIRMER ; ou ISOLER puis CONFIRMER (arrêt sur place).
##        Même méthode « maintenance » (N65) ; la liaison s'ouvre. v49 : il est mobile et peut
##        attaquer (sortie_rencontres.gd) ; trois impulsions de l'émetteur O61 le neutralisent
##        (méthode « combat »). Aucun outil n'est obligatoire.
##   E46  la voix de l'autre côté : APPELER à la liaison (V66 en sous-titre, N66) ; choisir
##        SIGNALER LE TÉMOIN ou TRANSMETTRE LA COPIE, CONFIRMER (N67T / N67C) ; L61 sort une fois.
##   E47  la vraie issue : L61 au lecteur du sas de la cour (N68) ; la carte reste en main.
##   E48  la fin de l'acte I : le corps dans le sas de la cour (SortieService.franchir_seuil).
##
## Chaque validation est atomique (drapeau, objet, porte, sauvegarde) ; la reprise remet tout en
## place sans son, sans voix ni animation. Aucune étape n'exige de se battre.

const TITRE_N61 := "Ticket de sortie T61"
const TEXTE_N61 := "« Session 17 : procédure de sortie approuvée. Destination : HALL DE RÉINTÉGRATION. »"
const TITRE_N62A := "Relevé : image de validation"
const TEXTE_N62A := "« Image de validation. Session P-17. 03:17. Date de capture antérieure à l'arrivée enregistrée. »"
const TITRE_N62B := "Relevé : boucle du vitrage"
const TEXTE_N62B := "« Deux vues successives : trame 0317, position de la goutte identique. Source : boucle de démonstration. »"
const TITRE_N63 := "Carte ACCÈS CONTRÔLE C61"
const TEXTE_N63 := "« La scène de sortie est issue d'un enregistrement. L'accès CONTRÔLE est autorisé. »"
const TITRE_N64A := "Relevé du contrôle (AVANT)"
const TEXTE_N64A := "« Plan des sorties, phase AVANT : COUR : SERVICE. La sortie passe par l'atelier. »"
const TITRE_N64B := "Relevé du contrôle (APRÈS)"
const TEXTE_N64B := "« Plan des sorties, phase APRÈS : PROJECTION : HALL. La sortie mène au hall. »"
const TITRE_N64 := "Dérivation vers la cour"
const TEXTE_N64 := "« AVANT : COUR — SERVICE. APRÈS : PROJECTION — HALL. Routage service sélectionné. »"
const V65 := "Veilleur G-61 : « Circulation réservée au personnel. Merci de présenter une autorisation que nous ne délivrons plus. »"
const TITRE_N65 := "Veilleur G-61 en maintenance"
const TEXTE_N65 := "« Circuit de surveillance hors service. Liaison T-06 accessible. »"
const TITRE_N66 := "Liaison T-06 (transcription)"
const TEXTE_N66 := "« Vous m'entendez ? Je suis au pavillon. La sortie que vous voyez est un décor. La vraie cour est derrière l'atelier. J'ai une copie du registre, mais elle ne prouve pas encore votre identité. Je peux recevoir un signal de secours ou transférer la copie en priorité. Choisissez. Je garderai l'autre canal disponible dès que possible. »"
const V66 := "T-06 : " + TEXTE_N66
const TITRE_N67T := "Priorité : le témoin"
const TEXTE_N67T := "« Signal de secours T-06 prioritaire. Copie en attente ; à récupérer dans le prochain secteur. »"
const TITRE_N67C := "Priorité : la copie"
const TEXTE_N67C := "« Copie prioritaire. Signal de secours T-06 en attente ; le témoin pourra être retrouvé. »"
const TITRE_N68 := "Accès COUR — SERVICE"
const TEXTE_N68 := "« Accès COUR — SERVICE. Le périmètre extérieur reste fermé. »"
const TITRE_N69 := "Note du sas de la cour"
const TEXTE_N69 := "« Ce n'était pas la sortie. C'était la fin de la première partie de leur expérience. »"
const V69 := "Haut-parleur : « Accès cour autorisé. Sortie du périmètre : autorisation manquante. »"
## Durée d'affichage de V66 en sous-titre (pas de voix enregistrée) : l'interphone du poste reste
## occupé pendant ce temps (GAG64).
const DUREE_V66 := 20.0

## E43 : les trois conclusions, écrites en clair ; la bonne découle de N62A et N62B.
const CONCLUSIONS := [["reel", "ÉVÉNEMENT\nRÉEL"], ["simulation", "SIMULATION\nENREGISTRÉE"], ["illisible", "DOCUMENT\nILLISIBLE"]]
const BONNE_CONCLUSION := "simulation"
## E45 : méthodes permises pour le Veilleur (« combat » : trois impulsions de l'émetteur O61, v49).
const METHODES_G61 := ["maintenance", "combat"]
## v51 (audit n°10, A10-05/06) : les seuls couples méthode / arrêt possibles. Maintenance : à quai
## (STATION) ou isolé sur place (ISOLER) ; combat : neutralisé à l'émetteur.
const ARRETS_G61 := {"maintenance": ["quai", "isole"], "combat": ["neutralise"]}
## E46 : les deux priorités, sans valeur tierce.
const CHOIX := ["temoin", "copie"]
const TEXTES_CHOIX := {
	"temoin": ["SIGNALER LE TÉMOIN", "Signal de secours prioritaire : les coordonnées du refuge de T-06 partent vers la cour. La copie attendra le prochain secteur."],
	"copie": ["TRANSMETTRE LA COPIE", "Copie du registre prioritaire : authentifiable dans le secteur 7. Le témoin attendra ; il pourra être retrouvé."],
}
## Le Veilleur : où il attend (à plus de 3 m de la porte de l'atelier), son quai, sa vitesse.
const POSITION_G61 := Vector3(64.6, 0.0, 10.9)
const QUAI_G61 := Vector3(64.7, 0.0, 11.8)
const VITESSE_G61 := 0.45
## Le chemin est encombré si le corps du joueur est à moins de cette distance du trajet restant.
const DEGAGEMENT_G61 := 0.75
## v51 (audit n°10, A10-04) : le chemin vers le quai n'est recalculé en entier que 8 fois par
## seconde au plus (ou dès qu'un point de passage est atteint) ; entre deux calculs, seul le pas
## réel est contrôlé. Le trajet avance aux images physiques.
const RECALCUL_G61 := 0.125
## Lumière du contrôle : chaude AVANT, froide APRÈS (jamais d'éclair).
const LUMIERE_AVANT := Color("#efd9a8")
const LUMIERE_APRES := Color("#d4dde6")

var sortie: SortieService
var phase_controle: PhaseLocale
# E41
var bouton_sortie: Bouton
var lecteurs: Dictionary = {}
var voyants: Dictionary = {}
# E42
var bouton_photo: Bouton
var bouton_observer: Bouton
var bouton_boucle: Bouton
var vues_montrees := false
var _vues: Array = []
var _cache_vues: Node3D
# E43
var boutons_conclusion: Dictionary = {}
# E44
var boutons_controle: Dictionary = {}
var selecteur_cour := false
# E45
var g61: Node3D
var _bandeau_g61: MeshInstance3D
var _etiquette_g61: Label3D
var _collision_g61: CollisionShape3D
var _corps_g61: StaticBody3D
## Volumes simples du Veilleur, cachés quand le modèle original est chargé (v49).
var _volumes_g61: Array = []
var boutons_atelier: Dictionary = {}
## veille, retour, quai, resolu
var etat_g61 := "veille"
var commande_g61 := ""
var arret_g61 := ""
var _dernier_encombre := -10.0
var _moteur := -1
## Point visé par le retour au quai et temps restant avant le prochain calcul complet (v51).
var _cible_retour := Vector3.INF
var _recalcul_dans := 0.0
# E46
var bouton_appeler: Bouton
var cartes: Dictionary = {}
var _marques_cartes: Dictionary = {}
var _statut_choix: Label3D
var selection_choix := ""
var choix := ""
var _v66_jusqu_a := -1.0
## Résolution des rencontres (pour le rapport).
var methodes := {}
var _dernier_refus := -10.0
## v51 (A10-05) : verrou de transaction (résolution du Veilleur, choix) et refus comptés (tests).
var _transaction_g61 := false
var _transaction_choix := false
var resolutions_refusees := 0
var choix_refuses := 0
var _dernier_texte_refus := ""


func _init(s: SortieService = null) -> void:
	sortie = s


func construire() -> void:
	phase_controle = PhaseLocale.new("PhaseControle")
	phase_controle.name = "PhaseControle"
	add_child(phase_controle)
	phase_controle.appliquee.connect(_montrer_phase_controle)
	_formalites()
	_lecteurs()
	_photo()
	_panneau_boucle()
	_comparateur()
	_pupitre_controle()
	_veilleur()
	_pupitre_atelier()
	_liaison()
	_montrer_phase_controle(false)
	_montrer_g61()


# =========================================================================
# Aides de fabrication (mêmes règles que le laboratoire)
# =========================================================================

func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3, centre := Vector3.ZERO) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	sortie.add_child(b)
	b.forme_boite(taille, centre)
	return b


func _piece(parent: Node3D, zone: String, taille: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := Fab.boite(parent, taille, pos, mat, rot)
	mi.layers = int(SortieService.COUCHES[zone]) | 1
	return mi


## Touche plate avec son nom écrit dessus, face vers +Z local (texte et forme, pas seulement une
## couleur).
func _touche(nom_noeud: String, texte: String, t: Transform3D, taille: Vector3, zone: String, couleur := Color("#cfc8b1"), police := 26) -> Bouton:
	var b := _bouton(nom_noeud, texte.replace("\n", " "), t, taille + Vector3(0.012, 0.012, 0.012))
	_piece(b, zone, taille, Vector3.ZERO, Fab.simple("touche_" + couleur.to_html(false), couleur, 0.5))
	Fab.texte(b, texte, Vector3(0, 0, taille.z / 2 + 0.001), police, 0.0007)
	return b


func _sur_pupitre(zone: String, x: float, y: float) -> Transform3D:
	var t: Transform3D = sortie.pupitres[zone]
	return t * Fab.t_pos(Vector3(0, 0.99, 0.06), Vector3(-70, 0, 0)) * Fab.t_pos(Vector3(x, y, 0.012))


func _voyant(pos: Vector3, zone: String, etat := "eteint") -> MeshInstance3D:
	var v := Fab.boite(sortie, Vector3(0.024, 0.024, 0.024), pos, EnigmesAile._mat_voyant(etat))
	v.layers = int(SortieService.COUCHES[zone]) | 1
	return v


func _refus(texte: String, son := "sfx_erreur") -> void:
	if Jeu.temps() - _dernier_refus < 1.5 and texte == _dernier_texte_refus:
		return
	_dernier_refus = Jeu.temps()
	_dernier_texte_refus = texte
	Sons.jouer_ui(son, -10.0)
	Jeu.dire(texte, 3.5)


func _rendre(o: Objet, ancre: Transform3D) -> void:
	if o == null:
		return
	o.consomme = false
	o.activer_objet(true)
	o.ancre_secours = ancre
	o.recuperer()


func _poser(o: Objet, t: Transform3D) -> void:
	o.global_transform = t
	o.linear_velocity = Vector3.ZERO
	o.angular_velocity = Vector3.ZERO


## Imprime un objet à sa place d'origine (une seule fois ; jamais s'il a déjà été pris).
func _imprimer(id: String, avec_son: bool) -> void:
	var o: Objet = Jeu.objets.get(id)
	if o == null or o.consomme or o.deplace or Jeu.a(Objet.DRAPEAUX_PRISE.get(id, "")):
		return
	o.activer_objet(true)
	_poser(o, o.ancre_secours)
	if avec_son:
		Sons.jouer("sfx_imprimante", o.global_position, -6.0)


func _badge(id: String, nom: String, texte: String, couleur: Color, pos: Vector3, rot := Vector3.ZERO) -> Objet:
	var o := sortie.objet(id, nom, Vector3(0.086, 0.004, 0.054), Fab.simple("badge_" + id, couleur, 0.5), pos, rot, null, true)
	o.mass = 0.02
	Fab.texte(o, texte, Vector3(0, 0.003, 0), 24, 0.0006, Vector3(-90, 0, 0), Color("#1d1d1b"))
	return o


func _joueur_au_refuge() -> bool:
	var p := sortie.position_joueur()
	return SortieService.abri().has_point(Vector2(p.x, p.z))


func _etiquette(nom: String, texte: String) -> void:
	var l: Label3D = sortie.etiquettes.get(nom)
	if l != null:
		l.text = texte


# =========================================================================
# E41 : les formalités (terminal SORTIE, ticket T61)
# =========================================================================

func _formalites() -> void:
	var z := "poste"
	var t := Fab.t_pos(Vector3(49.0, 0, 0.6))
	_piece(sortie, z, Vector3(0.22, 0.012, 0.16), t * Vector3(-0.34, 0.786, 0.15), Fab.simple("bac_imprimante", Color("#5c5a50"), 0.8))
	bouton_sortie = _touche("BoutonSortie", "SORTIE", t * Fab.t_pos(Vector3(0.34, 0.86, 0.2), Vector3(-60, 0, 0)), Vector3(0.18, 0.07, 0.02), z, Color("#cfe0c8"), 28)
	bouton_sortie.fn_invite = func(_t): return "Terminal de sortie : SORTIE"
	bouton_sortie.sur_activer = func(_t): demander_sortie(true)
	var t61 := sortie.objet("T61", "Ticket de sortie T61", Vector3(0.07, 0.003, 0.12), Fab.simple("papier_T61", Color("#efe6c6"), 0.9), t * Vector3(-0.34, 0.8, 0.15), Vector3(0, 6, 0), null, true)
	t61.mass = 0.03
	t61.est_papier = true
	t61.titre_lecture = TITRE_N61
	t61.texte_lecture = TEXTE_N61
	t61.note_id = "N61"
	Fab.texte(t61, "T61\nSORTIE", Vector3(0, 0.0025, 0), 20, 0.0005, Vector3(-90, 0, 0), Color("#22241f"))
	t61.activer_objet(false)


## SORTIE : un seul ticket, une seule fois ; ensuite le terminal le rappelle (L6-17).
func demander_sortie(avec_son: bool) -> void:
	if Jeu.a("s6_transfert"):
		if avec_son:
			Sons.jouer("sfx_touche", bouton_sortie.global_position, -8.0)
			Jeu.dire("Procédure déjà imprimée. Le ticket T61 est à présenter au lecteur du hall.", 3.5)
		return
	Jeu.poser("s6_transfert")
	_imprimer("T61", avec_son)
	Jeu.ajouter_note("N61", TITRE_N61, TEXTE_N61)
	_etiquette("terminal_poste", "PROCÉDURE DE SORTIE\nTICKET IMPRIMÉ")
	if avec_son:
		Sons.jouer("sfx_touche", bouton_sortie.global_position)
		Jeu.lire(TITRE_N61, TEXTE_N61)
		Jeu.sauvegarder()


# =========================================================================
# Lecteurs (E41 hall, E43 contrôle, E47 cour)
# =========================================================================

## porte → [objet attendu, drapeau d'ouverture, objet capturé ?]
const LECTEURS := {
	"hall": ["T61", "s6_hall", true],
	"controle": ["C61", "s6_controle", false],
	"cour": ["L61", "s6_l61_valide", false],
}
const MESSAGES_OUVERTURE := {
	"hall": "Formalités validées. Hall de réintégration accessible.",
	"controle": "Carte ACCÈS CONTRÔLE acceptée. Contrôle accessible. La carte reste en main.",
	"cour": "Accès COUR — SERVICE. Le périmètre extérieur reste fermé.",
}


func _lecteurs() -> void:
	for nom in LECTEURS:
		var porte: Dictionary = SortieService.PORTES[nom]
		var zone: String = porte["de"]
		var t := SortieService.repere_porte(nom) * Fab.t_pos(Vector3(0.85, 1.1, SortieService.E / 2 + 0.03))
		var attendu: String = LECTEURS[nom][0]
		var drapeau: String = LECTEURS[nom][1]
		var b := _bouton("Lecteur_" + nom, "Lecteur " + str(porte["plaque"]).to_lower(), t, Vector3(0.14, 0.22, 0.08))
		_piece(b, zone, Vector3(0.12, 0.2, 0.04), Vector3.ZERO, Fab.m_metal_brut())
		_piece(b, zone, Vector3(0.08, 0.012, 0.01), Vector3(0, -0.04, 0.022), Fab.m_noir())
		var v := _voyant(t * Vector3(0, 0.07, 0.025), zone)
		voyants[nom] = v
		b.add_to_group("reception")
		b.point_reception = Vector3(0, 0, 0.04)
		b.rayon_reception = 0.1
		b.fn_invite = func(tenu):
			if Jeu.a(drapeau):
				return "Lecteur (accès autorisé)"
			return ("Présenter : " + tenu.nom) if tenu != null and tenu.id_objet == attendu else "Lecteur de la porte"
		b.condition_recevoir = func(o): return o.id_objet == attendu and not Jeu.a(drapeau)
		b.sur_recevoir = func(o): presenter(nom, o, true)
		b.sur_activer = func(tenu):
			if Jeu.a(drapeau):
				Jeu.dire(MESSAGES_OUVERTURE[nom], 2.5)
			elif tenu != null and tenu.id_objet == attendu:
				presenter(nom, tenu, true)
			else:
				# Mauvais objet ou main vide : refus, rien n'est pris (L6-18, L6-23, L6-38).
				_refus(SortieService.MESSAGES_VERROU[nom])
		lecteurs[nom] = b


## Un objet au lecteur : la porte s'ouvre. T61 est capturé ; C61 et L61 restent en main. La cour
## demande aussi le choix de priorité confirmé.
func presenter(nom: String, o: Objet, avec_son: bool) -> void:
	var drapeau: String = LECTEURS[nom][1]
	if Jeu.a(drapeau) or o == null or o.id_objet != LECTEURS[nom][0]:
		return
	if nom == "cour" and not Jeu.a("s6_choix"):
		_refus(SortieService.MESSAGES_VERROU["cour"])
		return
	ouvrir(nom, avec_son)
	if bool(LECTEURS[nom][2]) and not o.consomme:
		o.consommer()


func ouvrir(nom: String, avec_animation: bool) -> void:
	Jeu.poser(LECTEURS[nom][1])
	(voyants[nom] as MeshInstance3D).material_override = EnigmesAile._mat_voyant("vert")
	sortie.ouvrir_porte(nom, avec_animation)
	if nom == "cour":
		Jeu.ajouter_note("N68", TITRE_N68, TEXTE_N68)
	if avec_animation:
		Sons.jouer("sfx_succes", (lecteurs[nom] as Node3D).global_position, -8.0)
		Jeu.dire(MESSAGES_OUVERTURE[nom], 3.5)
		Jeu.sauvegarder()


# =========================================================================
# E42 : la photographie de validation et la boucle du vitrage
# =========================================================================

func _photo() -> void:
	var z := "orientation"
	bouton_photo = _touche("RelevePhoto", "RELEVER\nPHOTO", Fab.t_pos(Vector3(57.5, 0.8, 1.68), Vector3(-60, 0, 0)), Vector3(0.2, 0.08, 0.02), z, Color("#e3d6b0"), 24)
	bouton_photo.fn_invite = func(_t): return "Relever l'image de validation"
	bouton_photo.sur_activer = func(_t): relever_photo()


func relever_photo() -> void:
	if not Jeu.a("s6_hall"):
		_refus(SortieService.MESSAGES_VERROU["hall"])
		return
	if Jeu.a("s6_photo"):
		Jeu.dire("Image déjà relevée : elle est dans le carnet.", 2.5)
		return
	noter_photo(true)


func noter_photo(avec_son: bool) -> void:
	Jeu.poser("s6_photo")
	Jeu.ajouter_note("N62A", TITRE_N62A, TEXTE_N62A)
	if avec_son:
		Sons.jouer("sfx_papier", bouton_photo.global_position, -6.0)
		Jeu.lire(TITRE_N62A, TEXTE_N62A)
		Jeu.sauvegarder()


## Panneau d'entretien du vitrage, au mur sud du hall : deux vues fixes côte à côte (même goutte,
## même trame), lisibles sans son ni couleur et sans attendre (L6-20).
func _panneau_boucle() -> void:
	var z := "hall"
	var t := Fab.t_pos(Vector3(70.2, 1.5, 7.9), Vector3(0, 180, 0))
	_piece(sortie, z, Vector3(0.98, 0.66, 0.03), t.origin, Fab.simple("panneau_entretien", Color("#b9b4a2"), 0.6, 0.2), Vector3(0, 180, 0))
	var titre := Fab.texte(sortie, "ENTRETIEN — VITRAGE", Vector3.ZERO, 30, 0.0009, Vector3.ZERO, Color("#22241f"))
	titre.transform = t * Fab.t_pos(Vector3(0, 0.27, 0.02))
	_cache_vues = Node3D.new()
	_cache_vues.name = "CacheVues"
	_cache_vues.transform = t
	sortie.add_child(_cache_vues)
	for k in 2:
		var x := -0.22 + k * 0.44
		_piece(_cache_vues, z, Vector3(0.38, 0.3, 0.005), Vector3(x, 0.02, 0.018), Fab.simple("ecran_eteint", Color("#2a2c2a"), 0.7))
		var vide := Fab.texte(_cache_vues, "— VUE %d —" % (k + 1), Vector3(x, 0.02, 0.022), 24, 0.0008, Vector3.ZERO, Color("#9a9a92"))
		vide.name = "Vide%d" % k
		var vue := Node3D.new()
		vue.name = "Vue%d" % (k + 1)
		vue.transform = t * Fab.t_pos(Vector3(x, 0.02, 0.02))
		sortie.add_child(vue)
		_piece(vue, z, Vector3(0.38, 0.3, 0.006), Vector3.ZERO, Fab.simple("vue_ciel", Color("#b9cfdf"), 0.9))
		_piece(vue, z, Vector3(0.38, 0.07, 0.007), Vector3(0, -0.115, 0.001), Fab.simple("vue_pelouse", Color("#8fae7a"), 0.9))
		# La goutte : au même endroit sur les deux vues (forme et repère, pas seulement une couleur).
		_piece(vue, z, Vector3(0.018, 0.034, 0.008), Vector3(0.07, 0.04, 0.003), Fab.simple("vue_goutte", Color("#33465a"), 0.4))
		var repere := Fab.texte(vue, "○", Vector3(0.07, 0.04, 0.006), 40, 0.0009, Vector3.ZERO, Color("#1d1d1b"))
		repere.name = "Repere"
		Fab.texte(vue, "TRAME 0317\n03:17:0%d" % (4 + k * 5), Vector3(0, -0.1, 0.006), 22, 0.0007, Vector3.ZERO, Color("#1d1d1b"))
		Fab.texte(vue, "VUE %d" % (k + 1), Vector3(-0.13, 0.12, 0.006), 20, 0.0007, Vector3.ZERO, Color("#1d1d1b"))
		vue.visible = false
		_vues.append(vue)
	bouton_observer = _touche("Observer", "OBSERVER", t * Fab.t_pos(Vector3(-0.2, -0.45, 0.03), Vector3(-20, 0, 0)), Vector3(0.2, 0.08, 0.02), z, Color("#cfe0c8"), 26)
	bouton_observer.fn_invite = func(_t): return "Observer le vitrage"
	bouton_observer.sur_activer = func(_t): observer(true)
	bouton_boucle = _touche("ReleveBoucle", "RELEVER\nBOUCLE", t * Fab.t_pos(Vector3(0.2, -0.45, 0.03), Vector3(-20, 0, 0)), Vector3(0.2, 0.08, 0.02), z, Color("#e3d6b0"), 24)
	bouton_boucle.fn_invite = func(_t): return "Relever la boucle"
	bouton_boucle.sur_activer = func(_t): relever_boucle()


func observer(avec_son: bool) -> void:
	if vues_montrees:
		if avec_son:
			Jeu.dire("Vue 1 et vue 2 : même trame 0317, la goutte au même endroit.", 3.5)
		return
	montrer_vues(true)
	if avec_son:
		Sons.jouer("sfx_clic", bouton_observer.global_position, -6.0)
		Jeu.dire("Deux vues du vitrage, à quelques secondes d'écart : même trame 0317, la goutte n'a pas bougé.", 4.5)
		Jeu.demander_sauvegarde()


func montrer_vues(oui: bool) -> void:
	vues_montrees = oui
	for v in _vues:
		(v as Node3D).visible = oui
	for k in 2:
		var vide := _cache_vues.get_node_or_null("Vide%d" % k) as Node3D
		if vide != null:
			vide.visible = not oui


func relever_boucle() -> void:
	if Jeu.a("s6_boucle"):
		Jeu.dire("Boucle déjà relevée : elle est dans le carnet.", 2.5)
		return
	if not vues_montrees:
		_refus("Observer d'abord les deux vues.")
		return
	noter_boucle(true)


func noter_boucle(avec_son: bool) -> void:
	Jeu.poser("s6_boucle")
	if not vues_montrees:
		montrer_vues(true)
	Jeu.ajouter_note("N62B", TITRE_N62B, TEXTE_N62B)
	if avec_son:
		Sons.jouer("sfx_papier", bouton_boucle.global_position, -6.0)
		Jeu.lire(TITRE_N62B, TEXTE_N62B)
		Jeu.sauvegarder()


# =========================================================================
# E43 : le comparateur (trois conclusions écrites ; erreur sans pénalité)
# =========================================================================

func _comparateur() -> void:
	var z := "poste"
	var t := Fab.t_pos(Vector3(53.3, 0, 1.6), Vector3(0, -90, 0))
	_piece(sortie, z, Vector3(0.22, 0.012, 0.16), t * Vector3(-0.36, 0.786, 0.15), Fab.simple("bac_imprimante", Color("#5c5a50"), 0.8))
	var fond := Node3D.new()
	fond.transform = t * Fab.t_pos(Vector3(0.36, 0.98, 0.19))
	sortie.add_child(fond)
	_piece(fond, z, Vector3(0.27, 0.36, 0.02), Vector3.ZERO, Fab.simple("clavier_fond", Color("#3f4541"), 0.7))
	for i in CONCLUSIONS.size():
		var id: String = CONCLUSIONS[i][0]
		var b := _touche("Conclusion_" + id, CONCLUSIONS[i][1], t * Fab.t_pos(Vector3(0.36, 1.1 - i * 0.115, 0.205)), Vector3(0.24, 0.09, 0.015), z, Color("#cfc8b1"), 24)
		b.fn_invite = func(_t): return "Conclure : " + str(CONCLUSIONS[i][1]).replace("\n", " ").to_lower()
		b.sur_activer = func(_t): conclure(id)
		boutons_conclusion[id] = b
	var c61 := _badge("C61", "Carte ACCÈS CONTRÔLE (C61)", "ACCÈS\nCONTRÔLE\nC61", Color("#a9c3d6"), t * Vector3(-0.36, 0.796, 0.15), Vector3(0, -10, 0))
	c61.activer_objet(false)


## Une conclusion choisie : il faut les deux relevés ; une erreur ne coûte rien (L6-21, L6-22).
func conclure(id: String) -> void:
	var b: Bouton = boutons_conclusion.get(id)
	if b != null:
		Sons.jouer("sfx_touche", b.global_position, -10.0)
	if Jeu.a("s6_contradiction"):
		Jeu.dire("Conclusion déjà enregistrée : simulation. La carte C61 est imprimée.", 3.0)
		return
	if not (Jeu.a("s6_photo") and Jeu.a("s6_boucle")):
		_refus("Deux observations nécessaires.")
		return
	if id != BONNE_CONCLUSION:
		_refus("Conclusion incompatible avec les relevés.")
		return
	valider_contradiction(true)


func valider_contradiction(avec_son: bool) -> void:
	Jeu.poser("s6_contradiction")
	_imprimer("C61", avec_son)
	Jeu.ajouter_note("N63", TITRE_N63, TEXTE_N63)
	_etiquette("comparateur", "COMPARATEUR\nSIMULATION\nENREGISTRÉE")
	if avec_son:
		Sons.jouer("sfx_succes", (boutons_conclusion[BONNE_CONCLUSION] as Node3D).global_position, -8.0)
		Jeu.lire(TITRE_N63, TEXTE_N63)
		Jeu.sauvegarder()


# =========================================================================
# E44 : le pupitre AVANT / APRÈS du contrôle, le sélecteur et la dérivation
# =========================================================================

func _pupitre_controle() -> void:
	var z := "controle"
	var defs := [["avant", "AVANT", Color("#e3c99a")], ["apres", "APRÈS", Color("#bcd0dc")], ["relever", "RELEVER", Color("#cfc8b1")],
		["selecteur", "SÉLECTEUR", Color("#d8cfb4")], ["valider", "VALIDER", Color("#cfe0c8")]]
	for i in defs.size():
		var b := _touche("Controle_" + str(defs[i][0]), defs[i][1], _sur_pupitre(z, -0.34 + i * 0.17, -0.1), Vector3(0.15, 0.07, 0.02), z, defs[i][2], 24)
		boutons_controle[defs[i][0]] = b
	(boutons_controle["avant"] as Bouton).sur_activer = func(_t): demander_phase(true)
	(boutons_controle["apres"] as Bouton).sur_activer = func(_t): demander_phase(false)
	(boutons_controle["relever"] as Bouton).sur_activer = func(_t): relever_controle()
	(boutons_controle["selecteur"] as Bouton).fn_invite = func(_t): return "Sélecteur : passer sur " + ("PROJECTION" if selecteur_cour else "COUR")
	(boutons_controle["selecteur"] as Bouton).sur_activer = func(_t): basculer_selecteur()
	(boutons_controle["valider"] as Bouton).sur_activer = func(_t): valider_routage()


func _commande_controle_permise() -> bool:
	if Jeu.a("s6_derivation"):
		Jeu.dire("Routage service déjà sélectionné. L'atelier est ouvert.", 3.0)
		return false
	return true


func demander_phase(avant: bool) -> void:
	if not _commande_controle_permise():
		return
	Sons.jouer("sfx_clic", (boutons_controle["avant"] as Node3D).global_position, -4.0, 1.2 if avant else 0.9)
	if phase_controle.demander(avant, true):
		Jeu.dire("Phase demandée : %s." % PhaseLocale.texte(avant), 2.0)
	Jeu.demander_sauvegarde()


func _montrer_phase_controle(avant: bool) -> void:
	var transition := phase_controle != null and phase_controle.en_transition()
	_etiquette("plan_titre_gauche", "PLAN DES SORTIES — %s" % PhaseLocale.texte(avant))
	_etiquette("plan_titre_droit", "ROUTAGE — %s" % PhaseLocale.texte(avant))
	_etiquette("plan_gauche", "COUR : SERVICE" if avant else "PROJECTION : HALL")
	_etiquette("plan_droit", "GALERIE → ATELIER → COUR" if avant else "GALERIE → HALL DE RÉINTÉGRATION")
	_montrer_pupitre_controle(transition)
	var liste: Array = sortie.lampes.get("controle", [])
	if not liste.is_empty():
		(liste[0] as OmniLight3D).light_color = LUMIERE_AVANT if avant else LUMIERE_APRES


func _montrer_pupitre_controle(_transition := false) -> void:
	if Jeu.a("s6_derivation"):
		_etiquette("pupitre_controle", "ROUTAGE SERVICE\nSÉLECTIONNÉ")
		return
	var avant := phase_controle.appliquee_avant
	_etiquette("pupitre_controle", "PHASE : %s\nSÉLECTEUR : %s" % [PhaseLocale.texte(avant), "COUR" if selecteur_cour else "PROJECTION"])


## RELEVER : seulement en phase stable ; une note par phase, jamais de doublon (L6-25).
func relever_controle() -> void:
	if not _commande_controle_permise():
		return
	if phase_controle.en_transition() or phase_controle.cible_avant != phase_controle.appliquee_avant:
		_refus("Attendez la stabilisation.")
		return
	var avant := phase_controle.appliquee_avant
	if Jeu.a("s6_avant" if avant else "s6_apres"):
		Jeu.dire("Phase %s déjà relevée." % PhaseLocale.texte(avant), 2.0)
		return
	noter_controle(avant, true)


func noter_controle(avant: bool, avec_son: bool) -> void:
	Jeu.poser("s6_avant" if avant else "s6_apres")
	if avant:
		Jeu.ajouter_note("N64A", TITRE_N64A, TEXTE_N64A)
	else:
		Jeu.ajouter_note("N64B", TITRE_N64B, TEXTE_N64B)
	if avec_son:
		Sons.jouer("sfx_papier", (boutons_controle["relever"] as Node3D).global_position, -6.0)
		Jeu.dire("Relevé %s enregistré." % PhaseLocale.texte(avant), 3.0)
		Jeu.sauvegarder()


func basculer_selecteur() -> void:
	if not _commande_controle_permise():
		return
	selecteur_cour = not selecteur_cour
	Sons.jouer("sfx_clic", (boutons_controle["selecteur"] as Node3D).global_position, -4.0)
	_montrer_pupitre_controle()
	Jeu.dire("Sélecteur : %s." % ("COUR" if selecteur_cour else "PROJECTION"), 2.0)
	Jeu.demander_sauvegarde()


## VALIDER : deux relevés, phase AVANT stable, sélecteur sur COUR (L6-26, L6-27). Erreur sans
## perte.
func valider_routage() -> void:
	if not _commande_controle_permise():
		return
	if not (Jeu.a("s6_avant") and Jeu.a("s6_apres")):
		_refus("Relevés AVANT et APRÈS requis.")
		return
	if phase_controle.en_transition() or phase_controle.cible_avant != phase_controle.appliquee_avant:
		_refus("Attendez la stabilisation.")
		return
	if not (phase_controle.stable(true) and selecteur_cour):
		_refus("Routage non disponible dans cette phase.")
		return
	valider_derivation(true)


## La dérivation : l'atelier s'ouvre, l'image du hall s'éteint doucement (le décor reste solide),
## reprise au contrôle.
func valider_derivation(avec_son: bool) -> void:
	Jeu.poser("s6_derivation")
	selecteur_cour = true
	Jeu.ajouter_note("N64", TITRE_N64, TEXTE_N64)
	sortie.ouvrir_porte("atelier", avec_son)
	sortie.regler_ciel(false, avec_son)
	_montrer_pupitre_controle()
	if avec_son:
		Jeu.point_controle = "sortie_controle"
		Sons.jouer("sfx_allumage", (boutons_controle["valider"] as Node3D).global_position, -6.0)
		Jeu.dire("Routage service sélectionné. L'atelier de projection s'ouvre.", 4.0)
		Jeu.sauvegarder()


# =========================================================================
# E45 : le Veilleur G-61 (provisoire : jamais hostile, résolu depuis le refuge)
# =========================================================================

## Volumes simples (secours si le modèle original manque, v49) : socle motorisé, corps étroit
## crème, tête oblongue, bandeau de lecture, marquage G-61. Avant vers -Z.
func _veilleur() -> void:
	var z := "atelier"
	g61 = Node3D.new()
	g61.name = "G61"
	sortie.add_child(g61)
	var coque := Fab.simple("g61_coque", Color("#d9cfb2"), 0.55, 0.15)
	var sombre := Fab.simple("g61_socle", Color("#3d4140"), 0.5, 0.4)
	var socle := Fab.cylindre(g61, 0.3, 0.24, Vector3(0, 0.12, 0), sombre, Vector3.ZERO, 16)
	socle.layers = int(SortieService.COUCHES[z]) | 1
	_volumes_g61 = [socle]
	_volumes_g61.append(_piece(g61, z, Vector3(0.44, 0.78, 0.32), Vector3(0, 0.66, 0), coque))
	_volumes_g61.append(_piece(g61, z, Vector3(0.5, 0.22, 0.3), Vector3(0, 1.22, 0), coque))
	_volumes_g61.append(_piece(g61, z, Vector3(0.08, 0.1, 0.08), Vector3(0, 1.06, 0), sombre))
	_bandeau_g61 = _piece(g61, z, Vector3(0.4, 0.05, 0.01), Vector3(0, 1.23, -0.155), Fab.emissif("g61_bandeau_veille", Color("#e0a040"), 1.2))
	_volumes_g61.append(Fab.texte(g61, "G-61", Vector3(0, 0.82, -0.165), 40, 0.001, Vector3(0, 180, 0), Color("#22241f")))
	_volumes_g61.append(Fab.texte(g61, "G-61", Vector3(0, 0.82, 0.165), 40, 0.001, Vector3.ZERO, Color("#22241f")))
	_etiquette_g61 = Fab.texte(g61, "EN MAINTENANCE", Vector3(0, 1.48, 0), 32, 0.001, Vector3.ZERO, Color("#2f5a3a"))
	_etiquette_g61.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_etiquette_g61.visible = false
	var corps := StaticBody3D.new()
	_corps_g61 = corps
	corps.name = "CorpsG61"
	corps.collision_layer = 1
	corps.collision_mask = 0
	g61.add_child(corps)
	_collision_g61 = CollisionShape3D.new()
	var cap := CylinderShape3D.new()
	cap.radius = 0.32
	cap.height = 1.4
	_collision_g61.shape = cap
	_collision_g61.position = Vector3(0, 0.7, 0)
	corps.add_child(_collision_g61)
	g61.position = POSITION_G61
	g61.rotation.y = 0.0


## Le modèle original est chargé : les volumes simples disparaissent ; le bandeau de lecture, son
## étiquette et la collision (séparée du rendu) restent. Le bandeau se place sur la tête du modèle.
func cacher_volumes_g61() -> void:
	for v in _volumes_g61:
		if is_instance_valid(v):
			(v as Node3D).visible = false
	_bandeau_g61.position = Vector3(0, 1.36, -0.2)
	_etiquette_g61.position = Vector3(0, 1.8, 0)


## La collision du Veilleur, que ses propres contrôles de trajet ne doivent pas compter.
func rids_g61() -> Array[RID]:
	var r: Array[RID] = []
	if _corps_g61 != null:
		r.append(_corps_g61.get_rid())
	return r


func _pupitre_atelier() -> void:
	var z := "atelier"
	var defs := [["station", "STATION", Color("#cfe0c8")], ["valider", "VALIDER", Color("#cfc8b1")], ["isoler", "ISOLER", Color("#e3c99a")], ["confirmer", "CONFIRMER", Color("#bcd0dc")]]
	for i in defs.size():
		var b := _touche("Atelier_" + str(defs[i][0]), defs[i][1], _sur_pupitre(z, -0.3 + i * 0.2, -0.1), Vector3(0.17, 0.07, 0.02), z, defs[i][2], 24)
		boutons_atelier[defs[i][0]] = b
	(boutons_atelier["station"] as Bouton).sur_activer = func(_t): choisir_commande("station")
	(boutons_atelier["isoler"] as Bouton).sur_activer = func(_t): choisir_commande("isoler")
	(boutons_atelier["valider"] as Bouton).sur_activer = func(_t): valider_station()
	(boutons_atelier["confirmer"] as Bouton).sur_activer = func(_t): confirmer_g61()


## Entrée dans l'atelier après la dérivation : un seul signal (V65), reprise au refuge (L6-30).
func entrer_atelier() -> void:
	if not Jeu.a("s6_derivation") or Jeu.a("s6_g61_vu") or Jeu.a("s6_g61_resolu"):
		return
	Jeu.poser("s6_g61_vu")
	Jeu.point_controle = "sortie_refuge"
	_montrer_g61()
	Sons.jouer("sfx_moteur_g41", g61.global_position + Vector3(0, 1.0, 0), -12.0, 1.2)
	Jeu.afficher_sous_titre(V65, 6.0)
	if sortie.rencontres != null:
		sortie.rencontres.activer()
	Jeu.sauvegarder()


func _commande_atelier_permise() -> bool:
	if Jeu.a("s6_g61_resolu"):
		Jeu.dire("Veilleur en maintenance.", 2.5)
		return false
	if not Jeu.a("s6_g61_vu"):
		_refus("Aucun signal du Veilleur.")
		return false
	# Le corps sur le sol vert (la tête seule ne suffit pas, L6-31).
	if not _joueur_au_refuge():
		_refus("Commandes accessibles depuis le sol vert.")
		return false
	return true


func choisir_commande(c: String) -> void:
	if not _commande_atelier_permise():
		return
	commande_g61 = c
	Sons.jouer("sfx_clic", (boutons_atelier[c] as Node3D).global_position, -4.0)
	_montrer_pupitre_atelier()
	if c == "station":
		Jeu.dire("Commande STATION choisie. VALIDER pour renvoyer le Veilleur à son quai.", 3.5)
	else:
		Jeu.dire("Isolement de l'atelier : CONFIRMER pour arrêter le Veilleur sur place.", 3.5)


func valider_station() -> void:
	if not _commande_atelier_permise():
		return
	if commande_g61 != "station":
		_refus("Choisir STATION, puis VALIDER.")
		return
	if etat_g61 == "retour":
		Jeu.dire("Déplacement vers la station.", 2.5)
		return
	if etat_g61 == "quai":
		Jeu.dire("Arrivé à quai. Confirmez.", 2.5)
		return
	etat_g61 = "retour"
	Sons.jouer("sfx_touche", (boutons_atelier["valider"] as Node3D).global_position)
	_montrer_pupitre_atelier()
	Jeu.dire("Déplacement vers la station.", 3.0)


func confirmer_g61() -> void:
	if not _commande_atelier_permise():
		return
	if commande_g61 == "isoler":
		resoudre_g61("maintenance", "isole", true)
	elif etat_g61 == "quai":
		resoudre_g61("maintenance", "quai", true)
	elif etat_g61 == "retour":
		_refus("Attendre l'arrivée à quai, ou ISOLER l'atelier.")
	else:
		_refus("Rien à confirmer : choisir STATION ou ISOLER.")


## Le trajet courant du Veilleur est-il encombré par le corps du joueur ? v51 (A10-04) : le
## segment réellement suivi (vers le point de passage visé), pas la ligne directe jusqu'au quai ;
## marge = dégagement du Veilleur (son rayon, celui du corps du joueur, et un peu d'air).
func chemin_encombre() -> bool:
	var p := sortie.position_joueur()
	var a := Vector2(g61.position.x, g61.position.z)
	var vise := _cible_retour if _cible_retour != Vector3.INF else QUAI_G61
	var b := Vector2(vise.x, vise.z)
	var q := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), a, b)
	return q.distance_to(Vector2(p.x, p.z)) < DEGAGEMENT_G61


## Avance du Veilleur vers son quai. v49 : par les points de passage de la rencontre, chaque pas
## vérifié (zone, refuge et portes, parois, volume du corps, joueur) ; sans chemin, il attend.
## Jamais pendant un menu, une pause ou une lecture.
## v51 (A10-04) : appelé aux images physiques ; le plus court chemin est recalculé au plus
## 8 fois par seconde (RECALCUL_G61) ou quand le point visé est atteint ; chaque pas réel reste
## contrôlé (segment, parois, volume du corps, joueur). Requêtes bornées : un pas = au plus un
## rayon et trois requêtes de volume.
func avancer_g61(delta: float) -> void:
	if etat_g61 != "retour":
		_cible_retour = Vector3.INF
		_recalcul_dans = 0.0
		return
	if sortie.combat != null and not sortie.combat.monde_actif():
		return
	var r: Rencontre = sortie.rencontres.g61 if sortie.rencontres != null and sortie.rencontres.g61 != null and is_instance_valid(sortie.rencontres.g61) else null
	_recalcul_dans -= delta
	if _cible_retour == Vector3.INF or _recalcul_dans <= 0.0 or g61.position.distance_to(_cible_retour) < 0.01:
		_cible_retour = r.prochain_point(g61.position, QUAI_G61) if r != null else QUAI_G61
		_recalcul_dans = RECALCUL_G61
	var cible := _cible_retour
	if chemin_encombre() or (r != null and r.en_attente):
		_encombre()
		return
	var d := cible - g61.position
	d.y = 0.0
	var pas := VITESSE_G61 * delta
	if r != null and d.length() > 0.001 and not r.segment_permis(g61.position, g61.position + d.normalized() * minf(pas, d.length())):
		# Le pas réel est refusé (obstacle arrivé depuis le dernier calcul) : nouveau calcul au
		# prochain pas, attente sur place.
		_recalcul_dans = 0.0
		_encombre()
		return
	if r != null and d.length() > 0.001:
		r.distance_parcourue += minf(pas, d.length())
		r.temps_roulage += delta
	if d.length() <= pas and cible.distance_to(QUAI_G61) > 0.01:
		g61.position = cible
		_recalcul_dans = 0.0
		return
	if d.length() <= pas:
		g61.position = cible
		etat_g61 = "quai"
		_cible_retour = Vector3.INF
		_montrer_pupitre_atelier()
		Sons.jouer("sfx_fixation", g61.global_position + Vector3(0, 0.3, 0), -6.0)
		Jeu.dire("Arrivé à quai. Confirmez.", 4.0)
		return
	g61.position += d.normalized() * pas
	g61.rotation.y = lerp_angle(g61.rotation.y, atan2(-d.x, -d.z), clampf(delta * 4.0, 0.0, 1.0))
	if sortie.rencontres == null and (_moteur < 0 or not Sons.en_cours(_moteur)):
		_moteur = Sons.jouer("sfx_moteur_g41", g61.global_position + Vector3(0, 0.4, 0), -16.0, 1.3)


func _encombre() -> void:
	if Jeu.temps() - _dernier_encombre > 6.0:
		_dernier_encombre = Jeu.temps()
		Jeu.dire("Passage encombré. Attendre ou isoler l'atelier depuis le refuge.", 4.0)


## Couple méthode / arrêt du Veilleur cohérent (v51) ?
static func couple_g61_valide(methode: String, arret: String) -> bool:
	return ARRETS_G61.has(methode) and (ARRETS_G61[methode] as Array).has(arret)


## Pourquoi une résolution de jeu est refusée maintenant ("" : permise). v51 (audit n°10, A10-05) :
## la transition vérifie elle-même ses prérequis, sans compter sur l'appelant : couple connu,
## Veilleur rencontré et non résolu, chapitre en cours, contexte de la méthode (à quai pour
## STATION, commande ISOLER, rencontre neutralisée pour le combat), aucune autre résolution en cours.
func refus_resolution(methode: String, arret: String) -> String:
	if _transaction_g61:
		return "transaction"
	if Jeu.a("s6_g61_resolu"):
		return "deja"
	if sortie.chapitre_fini:
		return "fin"
	if not couple_g61_valide(methode, arret):
		return "couple"
	if not Jeu.a("s6_derivation") or not Jeu.a("s6_g61_vu"):
		return "trop_tot"
	match arret:
		"quai":
			if etat_g61 != "quai":
				return "pas_a_quai"
		"isole":
			if commande_g61 != "isoler":
				return "pas_isole"
		"neutralise":
			var r: Rencontre = sortie.rencontres.g61 if sortie.rencontres != null and sortie.rencontres.g61 != null and is_instance_valid(sortie.rencontres.g61) else null
			if r == null or r.charges > 0:
				return "pas_neutralise"
	return ""


## Résolution unique et atomique : méthode figée, trajet annulé, liaison ouverte, reprise après
## la rencontre (L6-32, L6-33). v51 : transition de jeu gardée (refus_resolution) ; renvoie vrai
## si elle a eu lieu. Les mesures et les captures passent par poser_g61_resolu.
func resoudre_g61(methode: String, arret: String, avec_son: bool) -> bool:
	var refus := refus_resolution(methode, arret)
	if refus != "":
		resolutions_refusees += 1
		return false
	_appliquer_resolution(methode, arret, avec_son)
	return true


## Pour les parcours de mesure et les captures seulement (v51, A10-05) : pose le Veilleur résolu
## sans son ni sauvegarde, sans passer par le contexte de jeu. Couple vérifié, une seule fois.
func poser_g61_resolu(methode: String, arret: String) -> bool:
	if Jeu.a("s6_g61_resolu") or _transaction_g61 or not couple_g61_valide(methode, arret):
		return false
	_appliquer_resolution(methode, arret, false)
	return true


func _appliquer_resolution(methode: String, arret: String, avec_son: bool) -> void:
	_transaction_g61 = true
	Jeu.poser("s6_g61_vu")
	Jeu.poser("s6_g61_resolu")
	methodes["g61"] = methode
	arret_g61 = arret
	etat_g61 = "resolu"
	commande_g61 = ""
	_cible_retour = Vector3.INF
	if arret == "quai":
		g61.position = QUAI_G61
	if _moteur >= 0:
		Sons.arreter(_moteur)
		_moteur = -1
	if sortie.rencontres != null:
		sortie.rencontres.g61_resolu(methode)
	Jeu.ajouter_note("N65", TITRE_N65, TEXTE_N65)
	sortie.ouvrir_porte("liaison", avec_son)
	_montrer_g61()
	_transaction_g61 = false
	if avec_son:
		Jeu.point_controle = "sortie_apres_g61"
		Sons.jouer("sfx_succes", (boutons_atelier["confirmer"] as Node3D).global_position, -8.0)
		if methode == "combat":
			Jeu.dire("Veilleur hors service. Circuit de surveillance coupé : la liaison est ouverte.", 4.5)
		else:
			Jeu.dire("Veilleur en maintenance. Circuit de surveillance hors service : la liaison est ouverte.", 4.5)
		Jeu.sauvegarder()


func _montrer_pupitre_atelier() -> void:
	if Jeu.a("s6_g61_resolu"):
		_etiquette("pupitre_atelier", "VEILLEUR G-61\nHORS SERVICE" if methodes.get("g61", "") == "combat" else "VEILLEUR G-61\nEN MAINTENANCE")
	elif not Jeu.a("s6_g61_vu"):
		_etiquette("pupitre_atelier", "STATION / ISOLER\nVEILLEUR EN RONDE")
	else:
		var e: String = {"veille": "EN VEILLE", "retour": "VERS LA STATION", "quai": "À QUAI : CONFIRMER"}.get(etat_g61, "")
		var c: String = {"station": "COMMANDE : STATION", "isoler": "COMMANDE : ISOLER"}.get(commande_g61, "CHOISIR UNE COMMANDE")
		_etiquette("pupitre_atelier", "G-61 : %s\n%s" % [e, c])


func _montrer_g61() -> void:
	var resolu := Jeu.a("s6_g61_resolu")
	_etiquette_g61.visible = resolu
	_etiquette_g61.text = "HORS SERVICE" if methodes.get("g61", "") == "combat" else "EN MAINTENANCE"
	_bandeau_g61.material_override = Fab.emissif("g61_bandeau_maintenance", Color("#6f8f78"), 0.6) if resolu else Fab.emissif("g61_bandeau_veille", Color("#e0a040"), 1.2)
	_montrer_pupitre_atelier()


## Le Veilleur regarde le joueur pendant son signal (ensuite, la rencontre le tourne elle-même).
func _suivre_du_regard(delta: float) -> void:
	if etat_g61 != "veille" or not Jeu.a("s6_g61_vu") or Jeu.a("s6_g61_resolu"):
		return
	if sortie.rencontres != null and sortie.rencontres.etat == "ACTIF":
		return
	var p := sortie.position_joueur()
	var d := p - g61.position
	if Vector2(d.x, d.z).length() < 0.2:
		return
	g61.rotation.y = lerp_angle(g61.rotation.y, atan2(-d.x, -d.z), clampf(delta * 1.5, 0.0, 1.0))


# =========================================================================
# E46 : l'appel de T-06 et le choix de priorité
# =========================================================================

func _liaison() -> void:
	var z := "liaison"
	bouton_appeler = _touche("Appeler", "APPELER", Fab.t_pos(Vector3(57.12, 0.83, 12.385), Vector3(-10, 180, 0)), Vector3(0.12, 0.05, 0.015), z, Color("#cfe0c8"), 24)
	bouton_appeler.fn_invite = func(_t): return "Appeler T-06"
	bouton_appeler.sur_activer = func(_t): appeler()
	# Panneau de priorité au mur ouest (face à l'est).
	var t := Fab.t_pos(Vector3(54.12, 1.1, 10.5), Vector3(0, 90, 0))
	_piece(sortie, z, Vector3(1.3, 0.78, 0.02), t.origin, Fab.simple("panneau_priorite", Color("#5a4a3a"), 0.7), Vector3(0, 90, 0))
	var titre := Fab.texte(sortie, "CANAL PRIORITAIRE — UN SEUL", Vector3.ZERO, 30, 0.0009, Vector3.ZERO, Color("#f2e9d6"))
	titre.transform = t * Fab.t_pos(Vector3(0, 0.33, 0.015))
	for i in CHOIX.size():
		var c: String = CHOIX[i]
		var x := -0.32 + i * 0.64
		var carte := _bouton("Carte_" + c, TEXTES_CHOIX[c][0], t * Fab.t_pos(Vector3(x, 0.08, 0.02)), Vector3(0.58, 0.34, 0.04))
		_piece(carte, z, Vector3(0.56, 0.32, 0.01), Vector3.ZERO, Fab.simple("carte_" + c, Color("#efe6cf") if i == 0 else Color("#dfe6e8"), 0.8))
		Fab.texte(carte, TEXTES_CHOIX[c][0], Vector3(0, 0.11, 0.007), 30, 0.0008, Vector3.ZERO, Color("#22241f"))
		var detail := Fab.texte(carte, TEXTES_CHOIX[c][1], Vector3(0, -0.03, 0.007), 20, 0.0007, Vector3.ZERO, Color("#3a3a33"))
		detail.width = 700
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var marque := Fab.texte(carte, "▶ CHOISI", Vector3(0, -0.135, 0.008), 26, 0.0008, Vector3.ZERO, Color("#2f5a3a"))
		marque.visible = false
		_marques_cartes[c] = marque
		carte.fn_invite = func(_t): return "Priorité : " + str(TEXTES_CHOIX[c][0]).to_lower()
		carte.sur_activer = func(_t): selectionner(c)
		cartes[c] = carte
	var confirmer := _touche("ConfirmerChoix", "CONFIRMER", t * Fab.t_pos(Vector3(-0.2, -0.27, 0.025)), Vector3(0.2, 0.07, 0.02), z, Color("#cfe0c8"), 24)
	confirmer.sur_activer = func(_t): confirmer_choix()
	cartes["confirmer"] = confirmer
	var annuler := _touche("AnnulerChoix", "ANNULER", t * Fab.t_pos(Vector3(0.2, -0.27, 0.025)), Vector3(0.2, 0.07, 0.02), z, Color("#d8cfb4"), 24)
	annuler.sur_activer = func(_t): annuler_choix()
	cartes["annuler"] = annuler
	_statut_choix = Fab.texte(sortie, "", Vector3.ZERO, 24, 0.0008, Vector3.ZERO, Color("#f2e9d6"))
	_statut_choix.transform = t * Fab.t_pos(Vector3(0, -0.2, 0.015)) * Fab.t_pos(Vector3(0, 0.12, 0))
	var l61 := _badge("L61", "Autorisation COUR (L61)", "COUR\nSERVICE\nL61", Color("#c9b27a"), Vector3(56.7, 0.755, 12.15), Vector3(0, 12, 0))
	l61.activer_objet(false)
	_montrer_choix()


func v66_en_cours() -> bool:
	return Jeu.temps() < _v66_jusqu_a


## APPELER : la transcription une seule fois (L6-34) ; la ligne est occupée pendant V66.
func appeler() -> void:
	if not Jeu.a("s6_g61_resolu"):
		_refus(SortieService.MESSAGES_VERROU["liaison"])
		return
	if v66_en_cours():
		Jeu.dire("T-06 parle encore.", 2.0)
		return
	if Jeu.a("s6_contact"):
		Sons.jouer("sfx_gresillement", bouton_appeler.global_position, -14.0)
		Jeu.dire("Liaison T-06 ouverte. La transcription est dans le carnet." if Jeu.a("s6_choix") else "T-06 attend votre choix de priorité : le panneau, au mur.", 3.5)
		return
	noter_contact(true)


func noter_contact(avec_son: bool) -> void:
	Jeu.poser("s6_contact")
	Jeu.ajouter_note("N66", TITRE_N66, TEXTE_N66)
	_montrer_choix()
	if avec_son:
		_v66_jusqu_a = Jeu.temps() + DUREE_V66
		if sortie.extras != null:
			sortie.extras.couper_sons()
		Sons.jouer("sfx_gresillement", bouton_appeler.global_position, -10.0)
		Jeu.afficher_sous_titre(V66, DUREE_V66)
		Jeu.sauvegarder()


func _choix_permis() -> bool:
	if Jeu.a("s6_choix"):
		Jeu.dire("Priorité déjà transmise : %s. Elle ne change plus." % TEXTES_CHOIX[choix][0].to_lower(), 3.5)
		return false
	if not Jeu.a("s6_contact"):
		_refus("Établir d'abord la liaison : APPELER.")
		return false
	return true


func selectionner(c: String) -> void:
	if not _choix_permis() or not CHOIX.has(c):
		return
	selection_choix = c
	Sons.jouer("sfx_clic", (cartes[c] as Node3D).global_position, -4.0)
	_montrer_choix()
	Jeu.dire(TEXTES_CHOIX[c][1] + " CONFIRMER ou ANNULER.", 5.0)


func annuler_choix() -> void:
	if not _choix_permis():
		return
	selection_choix = ""
	_montrer_choix()
	Jeu.dire("Aucune priorité choisie.", 2.0)


func confirmer_choix() -> void:
	if not _choix_permis():
		return
	if selection_choix == "":
		_refus("Choisir d'abord une priorité.")
		return
	valider_choix(selection_choix, true)


## Pourquoi un choix de priorité est refusé maintenant ("" : permis). v51 (A10-05) : choix connu,
## pas encore fait, Veilleur résolu, liaison T-06 établie, chapitre en cours, pas d'autre
## transaction en cours.
func refus_choix(c: String) -> String:
	if _transaction_choix:
		return "transaction"
	if Jeu.a("s6_choix"):
		return "deja"
	if sortie.chapitre_fini:
		return "fin"
	if not CHOIX.has(c):
		return "inconnu"
	if not Jeu.a("s6_g61_resolu"):
		return "trop_tot"
	if not Jeu.a("s6_contact"):
		return "sans_contact"
	return ""


## Le choix confirmé : une seule fois, une seule autorisation L61, reprise au point du choix
## (L6-35 à L6-37). v51 : gardé par refus_choix ; renvoie vrai s'il a eu lieu. Si la sauvegarde
## échoue juste après, le choix reste fait en mémoire (une seule L61) et Jeu réessaie d'écrire ;
## le fichier précédent reste intact.
func valider_choix(c: String, avec_son: bool) -> bool:
	if refus_choix(c) != "":
		choix_refuses += 1
		return false
	_transaction_choix = true
	choix = c
	selection_choix = ""
	Jeu.poser("s6_choix")
	if c == "temoin":
		Jeu.ajouter_note("N67T", TITRE_N67T, TEXTE_N67T)
	else:
		Jeu.ajouter_note("N67C", TITRE_N67C, TEXTE_N67C)
	_imprimer("L61", avec_son)
	_montrer_choix()
	_transaction_choix = false
	if avec_son:
		Jeu.point_controle = "sortie_choix"
		Sons.jouer("sfx_succes", (cartes["confirmer"] as Node3D).global_position, -8.0)
		Jeu.lire(TITRE_N67T if c == "temoin" else TITRE_N67C, TEXTE_N67T if c == "temoin" else TEXTE_N67C)
		Jeu.dire("Autorisation COUR L61 délivrée, sur le bureau.", 4.0)
		Jeu.sauvegarder()
	return true


func _montrer_choix() -> void:
	for c in CHOIX:
		(_marques_cartes[c] as Node3D).visible = (choix == c) or (choix == "" and selection_choix == c)
		(_marques_cartes[c] as Label3D).text = "✔ TRANSMIS" if choix == c else "▶ CHOISI"
	if _statut_choix == null:
		return
	if choix != "":
		_statut_choix.text = "PRIORITÉ TRANSMISE : " + TEXTES_CHOIX[choix][0]
	elif not Jeu.a("s6_contact"):
		_statut_choix.text = "LIAISON NON ÉTABLIE"
	elif selection_choix != "":
		_statut_choix.text = "CONFIRMER OU ANNULER"
	else:
		_statut_choix.text = "CHOISIR UNE PRIORITÉ"


# =========================================================================
# Boucle, sauvegarde, reprise
# =========================================================================

## v51 (A10-04) : le trajet du Veilleur avance avec la physique (requêtes sur un monde à jour).
func _physics_process(delta: float) -> void:
	avancer_g61(delta)


func _process(delta: float) -> void:
	_suivre_du_regard(delta)
	# Entrée dans l'atelier : le corps peut déjà y être quand la dérivation est validée.
	if Jeu.a("s6_derivation") and not Jeu.a("s6_g61_vu") and sortie.zone_atelier != null and sortie.zone_atelier.has_overlapping_bodies():
		entrer_atelier()
	# Le seuil de la cour : le corps peut déjà y être quand la porte finit de s'ouvrir.
	# v51 : revalidé à chaque image (téléportation, roomscale), contrat complet dans refus_fin.
	if Jeu.a("s6_l61_valide") and not sortie.chapitre_fini and sortie.seuil_cour != null and sortie.seuil_cour.has_overlapping_bodies():
		sortie.franchir_seuil()


func arreter_tout() -> void:
	set_process(false)
	set_physics_process(false)
	if _moteur >= 0:
		Sons.arreter(_moteur)
		_moteur = -1
	_v66_jusqu_a = -1.0
	if etat_g61 == "retour":
		etat_g61 = "veille"


func etat_pieces() -> Dictionary:
	var d := {
		"vues": vues_montrees,
		# Seule la phase demandée est gardée : à la reprise, elle est appliquée d'un coup.
		"phase_controle": PhaseLocale.cle(phase_controle.cible_avant),
		"selecteur": "COUR" if selecteur_cour else "PROJECTION",
		"methodes": methodes.duplicate(),
	}
	if arret_g61 != "":
		d["g61_arret"] = arret_g61
	if choix != "":
		d["choix"] = choix
	return d


## Types et valeurs de l'état relu. La méthode du Veilleur et le choix de priorité ne rendent pas
## le bloc invalide : une valeur inconnue retire seulement leur étape et ce qui en dépend (Jeu,
## normalisation du chapitre 6, L6-41).
static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	if d.has("vues") and typeof(d["vues"]) != TYPE_BOOL:
		return false
	if d.has("phase_controle") and (typeof(d["phase_controle"]) != TYPE_STRING or not ["AVANT", "APRES"].has(d["phase_controle"])):
		return false
	if d.has("selecteur") and (typeof(d["selecteur"]) != TYPE_STRING or not ["COUR", "PROJECTION"].has(d["selecteur"])):
		return false
	if d.has("g61_arret") and (typeof(d["g61_arret"]) != TYPE_STRING or not ["quai", "isole", "neutralise"].has(d["g61_arret"])):
		return false
	if d.has("methodes") and typeof(d["methodes"]) != TYPE_DICTIONARY:
		return false
	return true


## Méthode du Veilleur relue, ou "" si elle est absente ou inconnue.
static func methode_relue(pieces) -> String:
	if typeof(pieces) != TYPE_DICTIONARY:
		return ""
	var m = (pieces as Dictionary).get("methodes", {})
	if typeof(m) != TYPE_DICTIONARY:
		return ""
	var x = (m as Dictionary).get("g61", "")
	return str(x) if typeof(x) == TYPE_STRING and METHODES_G61.has(x) else ""


## Choix de priorité relu, ou "" s'il est absent ou inconnu.
static func choix_relu(pieces) -> String:
	if typeof(pieces) != TYPE_DICTIONARY:
		return ""
	var x = (pieces as Dictionary).get("choix", "")
	return str(x) if typeof(x) == TYPE_STRING and CHOIX.has(x) else ""


## Remet les énigmes dans l'état de la partie relue, sans son, sans voix ni animation. Un état
## incohérent est ramené à l'état sûr le plus proche : rien n'est perdu ni en double, aucune
## porte ne s'ouvre sans son ticket, sa carte ou son autorisation.
func restaurer_etat() -> void:
	for id in Jeu.etats_objets:
		if Jeu.objets.has(id):
			(Jeu.objets[id] as Objet).restaurer(Jeu.etats_objets[id])
	var pieces: Dictionary = Jeu.etats_pieces if pieces_valides(Jeu.etats_pieces) else {}
	# E41
	if Jeu.a("s6_transfert"):
		_etiquette("terminal_poste", "PROCÉDURE DE SORTIE\nTICKET IMPRIMÉ")
	if Jeu.a("s6_hall"):
		ouvrir("hall", false)
	# E42
	montrer_vues(Jeu.a("s6_hall") and (bool(pieces.get("vues", false)) or Jeu.a("s6_boucle")))
	# E43
	if Jeu.a("s6_contradiction"):
		_etiquette("comparateur", "COMPARATEUR\nSIMULATION\nENREGISTRÉE")
	if Jeu.a("s6_controle"):
		ouvrir("controle", false)
	# E44 : phase relue stable (jamais une transition), sélecteur relu.
	selecteur_cour = Jeu.a("s6_derivation") or str(pieces.get("selecteur", "PROJECTION")) == "COUR"
	phase_controle.demander(Jeu.a("s6_controle") and str(pieces.get("phase_controle", "APRES")) == "AVANT", false)
	_montrer_phase_controle(phase_controle.appliquee_avant)
	if Jeu.a("s6_derivation"):
		valider_derivation(false)
	# E45 : une rencontre non résolue repart de zéro (Veilleur à sa place, aucune commande).
	methodes = {}
	commande_g61 = ""
	arret_g61 = ""
	etat_g61 = "veille"
	g61.position = POSITION_G61
	if Jeu.a("s6_g61_resolu"):
		methodes["g61"] = methode_relue(pieces) if methode_relue(pieces) != "" else "maintenance"
		arret_g61 = str(pieces.get("g61_arret", "quai"))
		etat_g61 = "resolu"
		g61.position = QUAI_G61 if arret_g61 == "quai" else POSITION_G61
		sortie.ouvrir_porte("liaison", false)
	_montrer_g61()
	# E46
	choix = ""
	selection_choix = ""
	if Jeu.a("s6_choix"):
		choix = choix_relu(pieces) if choix_relu(pieces) != "" else "temoin"
	_montrer_choix()
	# E47
	if Jeu.a("s6_l61_valide"):
		ouvrir("cour", false)
	_reparer_objets()


## Les objets suivent les étapes franchies : ni perdus, ni en double, ni visibles trop tôt.
func _reparer_objets() -> void:
	# T61 est capturé au lecteur du hall ; C61 et L61 sont des cartes à garder.
	var utilises := {"T61": Jeu.a("s6_hall"), "C61": false, "L61": false}
	var existe := {"T61": Jeu.a("s6_transfert"), "C61": Jeu.a("s6_contradiction"), "L61": Jeu.a("s6_choix")}
	for id in utilises:
		var o: Objet = Jeu.objets.get(id)
		if o == null:
			continue
		if utilises[id]:
			if not o.consomme:
				o.consommer()
		elif o.consomme:
			_rendre(o, o.ancre_secours)
		if not existe[id] and not o.consomme:
			o.activer_objet(false)
		elif existe[id] and not o.consomme and not o.actif:
			o.activer_objet(true)


func liste_methodes() -> Dictionary:
	return methodes.duplicate()
