class_name EnigmesLabo
extends Node
## Chapitre 5 : les énigmes du laboratoire L-04 (v40), E33 à E40.
##
##   E33  le transfert : CONSULTER au terminal de l'accueil imprime T51 (et N51) ; T51 au lecteur
##        de la référence ouvre la porte (le ticket est capturé).
##   E34  les références : plaques M51 (ONDE, tablette de la préparation) et M52 (ANNEAU, tiroir
##        de la référence) dans leurs logements, puis SYNC ; elles restent fixées.
##   E35  le souvenir impossible : la phase de la référence (AVANT / APRÈS) change la plaque ;
##        RELEVER dans chaque phase (N52A, N52B), puis 241 au comparateur imprime B51 (ESSAI).
##   E36  la Rémanence R-51 : depuis le refuge de la chambre d'essai, ISOLER en APRÈS, puis
##        STABILISER en AVANT ; ou (v41) deux impulsions du stabilisateur O51 en AVANT
##        (labo_rencontres.gd, stabilisateur.gd).
##   E37  les originaux : le coffre s'ouvre après R-51 ; D51 au lecteur de la salle des originaux
##        ouvre la porte (le dossier reste en main).
##   E38  l'enregistrement : D51 dans le terminal d'archives, LECTURE (V54, N54, N54B), puis
##        B52 (NOYAU) et N55.
##   E39  le Conservateur P-51 : depuis le refuge du noyau, séquence 1 en AVANT (ONDE, CERCLE),
##        séquence 2 en APRÈS (LOSANGE, ANNEAU) ; ou (v41) deux impulsions d'O51 par séquence,
##        dans sa phase ; méthodes mixtes permises. L51 sort à la console.
##   E40  la dernière porte : L51 au lecteur de la sortie ; le sas franchi termine le chapitre
##        (Laboratoire.franchir_seuil).
##
## Chaque validation est atomique (drapeau, objet, porte, sauvegarde) ; la reprise remet tout en
## place sans son, sans voix ni animation. Aucune étape n'exige de se battre.

const TITRE_N51 := "Ticket de transfert T51"
const TEXTE_N51 := "« TRANSFERT L-04. Référence : session 17. Les originaux ont été déposés dans le secteur d'essai. Consulter d'abord le poste de référence. »"
const V52 := "Pupitre : « Références synchronisées. Deux versions de la session sont disponibles. La version la plus récente n'est pas nécessairement la version correcte. »"
const TITRE_N52A := "Relevé de référence (AVANT)"
const TEXTE_N52A := "« Séquence de référence : ONDE → CERCLE → LOSANGE. Lire de gauche à droite. »"
const TITRE_N52B := "Relevé de référence (APRÈS)"
const TEXTE_N52B := "« Table des symboles : ONDE = 2 ; CERCLE = 4 ; LOSANGE = 1. Comparer avec le relevé de référence. »"
const V53 := "Haut-parleur : « Rémanence détectée. Refuge accessible. En cas de divergence, isoler la trace actuelle, puis stabiliser la référence. »"
const TITRE_N53 := "Dossier D51"
const TEXTE_N53 := "« Original de la session 17. Le contenu magnétique n'a pas été authentifié. Lecteur autorisé : salle des originaux. »"
const TITRE_N54 := "Enregistrement de la session 17 (transcription)"
const TEXTE_N54 := "« Ceci est un ordre de suspension. Les enregistrements se contredisent. Vous ne pouvez pas appeler cela une guérison si vous remplacez l'identité d'une personne. Conservez les originaux. Je signe cet ordre en qualité de responsable des recherches. Si quelqu'un vous demande d'effacer ma signature, gardez la copie. »"
const V54 := "Enregistrement : " + TEXTE_N54
const TITRE_N54B := "Carton d'authentification"
const TEXTE_N54B := "« SIGNATURE DE SESSION : P-17. ACCÈS DIRECTION. Correspondance vocale : non certifiée. Document à authentifier auprès d'une source indépendante. »"
const TITRE_N55 := "Commande de simulation du Conservateur"
const TEXTE_N55 := "« CONSERVATEUR — commande de simulation. Séquence 1, AVANT : ONDE puis CERCLE. Séquence 2, APRÈS : LOSANGE puis ANNEAU. Depuis le refuge. Aucune limite de temps. »"
const V55 := "Conservateur : « Conservation des références en cours. Les modifications non autorisées sont refusées. »"
const V55B := "Conservateur : « Référence primaire libérée. Référence secondaire encore protégée. »"
const V56 := "Conservateur : « Conservation interrompue. Copie de sortie autorisée. »"
const TITRE_N56 := "Note du seuil de sortie"
const TEXTE_N56 := "« La sortie de service est derrière cette porte. Je ne sais plus si c'est moi qui ai donné l'ordre de la condamner. »"
## Durée d'affichage de V54 en sous-titre (il n'y a pas encore de voix enregistrée) ; la
## transcription complète s'ouvre aussi en lecture et reste dans le carnet.
const DUREE_V54 := 18.0

## E34 : logement → (symbole, plaque attendue).
const LOGEMENTS := [["ONDE", "M51"], ["ANNEAU", "M52"]]
## E35 : le code déduit des deux relevés (ONDE=2, CERCLE=4, LOSANGE=1).
const CODE := "241"
## E39 : les deux séquences du Conservateur (phase, motifs).
const SEQUENCES := [[true, ["ONDE", "CERCLE"]], [false, ["LOSANGE", "ANNEAU"]]]
const MOTIFS := ["ONDE", "CERCLE", "LOSANGE", "ANNEAU"]
## Méthodes permises par rencontre (v41 ajoutera la voie de combat aux mêmes clés).
const METHODES_PAR := {"r51": ["stabilisation", "combat"], "p51_s1": ["pupitre", "combat"], "p51_s2": ["pupitre", "combat"]}
## Lumière de la référence : chaude AVANT, froide APRÈS (jamais d'éclair).
const LUMIERE_AVANT := Color("#efd9a8")
const LUMIERE_APRES := Color("#dfe4e8")
const POSITION_R51 := Vector3(35.4, 0, 11.0)
const CENTRE_NOYAU := Vector3(40.0, 0, 11.2)
const OUVERTURE_TIROIR := 0.3

var labo: Laboratoire
var phase_ref: PhaseLocale
var phase_essai: PhaseLocale
var phase_noyau: PhaseLocale
# E33
var bouton_consulter: Bouton
var lecteurs: Dictionary = {}
var voyants: Dictionary = {}
# E34
var boutons_logements: Array = []
var logements: Array = ["", ""]
var _visuels_logements: Array = []
var bouton_sync: Bouton
var tiroir_ref: Bouton
var tiroir_ouvert := false
var _fond_tiroir: CollisionShape3D
var _tiroir_ferme := Transform3D.IDENTITY
# E35
var bouton_avant_ref: Bouton
var bouton_apres_ref: Bouton
var bouton_relever: Bouton
var touches: Array = []
var saisie := ""
# E36
var r51: Node3D
var _r51_apres: Node3D
var _r51_avant: Node3D
var boutons_essai: Dictionary = {}
var coffre: Bouton
var coffre_ouvert := false
var _porte_coffre: Node3D
# E38
var fente: Bouton
var d51_insere := false
var _d51_visuel: Node3D
var bouton_lecture: Bouton
var _lecture_jusqu_a := -1.0
# E39
var boutons_noyau: Dictionary = {}
var saisie_p51: Array = []
var _anneaux: Array = []
## Résolution des rencontres (pour le rapport).
var methodes := {}
var _dernier_refus := -10.0
var _t := 0.0


func _init(l: Laboratoire = null) -> void:
	labo = l


func construire() -> void:
	phase_ref = _phase("PhaseReference")
	phase_essai = _phase("PhaseEssai")
	phase_noyau = _phase("PhaseNoyau")
	phase_ref.appliquee.connect(_montrer_phase_ref)
	phase_essai.appliquee.connect(_montrer_phase_essai)
	phase_noyau.appliquee.connect(_montrer_phase_noyau)
	_transfert()
	_plaques_et_logements()
	_tiroir_reference()
	_pupitre_reference()
	_comparateur()
	_lecteurs()
	_remanence()
	_coffre()
	_archives_magnetiques()
	_conservateur()
	_montrer_phase_ref(false)
	_montrer_phase_essai(false)
	_montrer_phase_noyau(false)


func _phase(nom: String) -> PhaseLocale:
	var p := PhaseLocale.new(nom)
	p.name = nom
	add_child(p)
	return p


# =========================================================================
# Aides de fabrication
# =========================================================================

func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3, centre := Vector3.ZERO) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	labo.add_child(b)
	b.forme_boite(taille, centre)
	return b


func _piece(parent: Node3D, zone: String, taille: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := Fab.boite(parent, taille, pos, mat, rot)
	mi.layers = int(Laboratoire.COUCHES[zone]) | 1
	return mi


## Touche plate avec son nom écrit dessus, face vers +Z local (texte et forme, pas seulement
## une couleur).
func _touche(nom_noeud: String, texte: String, t: Transform3D, taille: Vector3, zone: String, couleur := Color("#cfc8b1"), police := 26) -> Bouton:
	var b := _bouton(nom_noeud, texte, t, taille + Vector3(0.012, 0.012, 0.012))
	_piece(b, zone, taille, Vector3.ZERO, Fab.simple("touche_" + couleur.to_html(false), couleur, 0.5))
	Fab.texte(b, texte, Vector3(0, 0, taille.z / 2 + 0.001), police, 0.0007)
	return b


## Repère sur le plateau incliné d'un pupitre du laboratoire (x vers la droite, y vers le haut du
## plateau, face vers le joueur).
func _sur_pupitre(zone: String, x: float, y: float) -> Transform3D:
	var t: Transform3D = labo.pupitres[zone]
	return t * Fab.t_pos(Vector3(0, 0.99, 0.06), Vector3(-70, 0, 0)) * Fab.t_pos(Vector3(x, y, 0.012))


func _voyant(pos: Vector3, zone: String, etat := "eteint") -> MeshInstance3D:
	var v := Fab.boite(labo, Vector3(0.024, 0.024, 0.024), pos, EnigmesAile._mat_voyant(etat))
	v.layers = int(Laboratoire.COUCHES[zone]) | 1
	return v


func _refus(texte: String, son := "sfx_erreur") -> void:
	if Jeu.temps() - _dernier_refus < 1.5 and texte == _dernier_texte_refus:
		return
	_dernier_refus = Jeu.temps()
	_dernier_texte_refus = texte
	Sons.jouer_ui(son, -10.0)
	Jeu.dire(texte, 3.5)

var _dernier_texte_refus := ""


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


## Imprime un objet dans un bac : il apparaît à sa place d'origine (une seule fois).
func _imprimer(id: String, avec_son: bool) -> void:
	var o: Objet = Jeu.objets.get(id)
	if o == null or o.consomme or o.deplace or Jeu.a(Objet.DRAPEAUX_PRISE.get(id, "")):
		return
	o.activer_objet(true)
	_poser(o, o.ancre_secours)
	if avec_son:
		Sons.jouer("sfx_imprimante", o.global_position, -6.0)


func _papier(id: String, nom: String, taille: Vector3, pos: Vector3, rot: Vector3, texte: String, titre: String, couleur := Color("#ece6d2")) -> Objet:
	var o := labo.objet(id, nom, taille, Fab.simple("papier_" + id, couleur, 0.9), pos, rot, null, true)
	o.mass = 0.03
	o.est_papier = true
	o.titre_lecture = titre
	o.texte_lecture = texte
	return o


func _badge(id: String, nom: String, texte: String, couleur: Color, pos: Vector3, rot := Vector3.ZERO) -> Objet:
	var o := labo.objet(id, nom, Vector3(0.086, 0.004, 0.054), Fab.simple("badge_" + id, couleur, 0.5), pos, rot, null, true)
	o.mass = 0.02
	Fab.texte(o, texte, Vector3(0, 0.003, 0), 26, 0.0006, Vector3(-90, 0, 0), Color("#1d1d1b"))
	return o


static func _repere_terminal(pos: Vector3, angle: float) -> Transform3D:
	return Fab.t_pos(pos, Vector3(0, angle, 0))


# =========================================================================
# E33 : le transfert
# =========================================================================

func _transfert() -> void:
	var z := "accueil"
	var t := _repere_terminal(Vector3(27.2, 0, 0.6), 0.0)
	_piece(labo, z, Vector3(0.22, 0.012, 0.16), t * Vector3(-0.34, 0.786, 0.15), Fab.simple("bac_imprimante", Color("#5c5a50"), 0.8))
	bouton_consulter = _touche("Consulter", "CONSULTER", t * Fab.t_pos(Vector3(0.34, 0.86, 0.2), Vector3(-60, 0, 0)), Vector3(0.18, 0.07, 0.02), z, Color("#cfe0c8"), 24)
	bouton_consulter.fn_invite = func(_t): return "Terminal de transfert : CONSULTER"
	bouton_consulter.sur_activer = func(_t): consulter(true)
	var t51 := _papier("T51", "Ticket de transfert T51", Vector3(0.07, 0.003, 0.12), t * Vector3(-0.34, 0.8, 0.15), Vector3(0, 6, 0), TEXTE_N51, TITRE_N51, Color("#e8e2c4"))
	t51.note_id = "N51"
	Fab.texte(t51, "T51\nTRANSFERT L-04", Vector3(0, 0.0025, 0), 20, 0.0005, Vector3(-90, 0, 0), Color("#22241f"))
	t51.activer_objet(false)


## CONSULTER : un seul ticket, une seule fois ; ensuite le terminal le rappelle.
func consulter(avec_son: bool) -> void:
	if Jeu.a("s5_transfert"):
		if avec_son:
			Sons.jouer("sfx_touche", bouton_consulter.global_position, -8.0)
			Jeu.dire("Transfert déjà imprimé. Le ticket T51 est à présenter au lecteur de la référence.", 3.5)
		return
	Jeu.poser("s5_transfert")
	_imprimer("T51", avec_son)
	Jeu.ajouter_note("N51", TITRE_N51, TEXTE_N51)
	labo.etiquettes["terminal_accueil"].text = "L-04 :\nTRANSFERT IMPRIMÉ"
	if avec_son:
		Sons.jouer("sfx_touche", bouton_consulter.global_position)
		Jeu.lire(TITRE_N51, TEXTE_N51)
		Jeu.demander_sauvegarde()


# =========================================================================
# Lecteurs des portes (E33 référence, E35 essai, E37 originaux, E38 noyau, E40 sortie)
# =========================================================================

## porte → [objet attendu, drapeau d'ouverture, objet capturé ?]
const LECTEURS := {
	"reference": ["T51", "s5_reference", true],
	"essai": ["B51", "s5_essai", false],
	"originaux": ["D51", "s5_originaux", false],
	"noyau": ["B52", "s5_noyau", false],
	"sortie": ["L51", "s5_l51_valide", false],
}
const MESSAGES_OUVERTURE := {
	"reference": "Référence accessible.",
	"essai": "Badge ESSAI accepté. Chambre d'essai accessible.",
	"originaux": "Lecteur autorisé. Salle des originaux accessible. Le dossier reste en main.",
	"noyau": "Badge NOYAU accepté. Noyau accessible.",
	"sortie": "Autorisation L51 acceptée. La sortie se dégage.",
}


func _lecteurs() -> void:
	for nom in LECTEURS:
		var porte: Dictionary = Laboratoire.PORTES[nom]
		var zone: String = porte["de"]
		var t := Laboratoire.repere_porte(nom) * Fab.t_pos(Vector3(0.85, 1.1, Laboratoire.E / 2 + 0.03))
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
			else:
				# Mauvais objet ou main vide : refus, rien n'est pris.
				_refus(Laboratoire.MESSAGES_VERROU[nom])
		lecteurs[nom] = b


## Un objet au lecteur : la porte s'ouvre. T51 est capturé ; les badges, D51 et L51 restent en
## main. La sortie demande aussi les deux séquences du Conservateur.
func presenter(nom: String, o: Objet, avec_son: bool) -> void:
	var drapeau: String = LECTEURS[nom][1]
	if Jeu.a(drapeau) or o == null or o.id_objet != LECTEURS[nom][0]:
		return
	if nom == "sortie" and not Jeu.a("s5_p51_s2"):
		_refus("Copie de sortie non autorisée.")
		return
	ouvrir(nom, avec_son)
	if bool(LECTEURS[nom][2]) and not o.consomme:
		o.consommer()


func ouvrir(nom: String, avec_animation: bool) -> void:
	Jeu.poser(LECTEURS[nom][1])
	(voyants[nom] as MeshInstance3D).material_override = EnigmesAile._mat_voyant("vert")
	labo.ouvrir_porte(nom, avec_animation)
	if nom == "sortie":
		var s := labo.get_node_or_null("SignalSortie") as MeshInstance3D
		if s != null:
			s.material_override = Fab.emissif("signal_vert", Color("#3f8a55"), 1.2)
	if avec_animation:
		Sons.jouer("sfx_succes", (lecteurs[nom] as Node3D).global_position, -8.0)
		Jeu.dire(MESSAGES_OUVERTURE[nom], 3.5)
		Jeu.demander_sauvegarde()


# =========================================================================
# E34 : les plaques M51 / M52 et la synchronisation
# =========================================================================

func _plaques_et_logements() -> void:
	var m51 := labo.objet("M51", "Plaque ONDE (M51)", Vector3(0.12, 0.02, 0.12), Fab.simple("plaque_onde", Color("#6f8a9a"), 0.5, 0.4), Vector3(26.5, 0.815, 9.35), Vector3(0, 15, 0), null, true)
	Fab.texte(m51, "~\nONDE", Vector3(0, 0.011, 0), 40, 0.0009, Vector3(-90, 0, 0), Color("#f2efe4"))
	var m52 := labo.objet("M52", "Plaque ANNEAU (M52)", Vector3(0.12, 0.02, 0.12), Fab.simple("plaque_anneau", Color("#9a7f5a"), 0.5, 0.4), Vector3(33.0, 0.585, 2.82), Vector3(0, -10, 0), null, true)
	Fab.texte(m52, "◎\nANNEAU", Vector3(0, 0.011, 0), 40, 0.0009, Vector3(-90, 0, 0), Color("#f2efe4"))
	m52.activer_objet(false)
	var z := "reference"
	for k in 2:
		var x := 34.3 + k * 1.4
		var t := Fab.t_pos(Vector3(x, 1.3, 0.17))
		var b := _bouton("Logement_" + str(LOGEMENTS[k][0]), "Logement " + str(LOGEMENTS[k][0]).to_lower(), t, Vector3(0.2, 0.2, 0.08))
		_piece(b, z, Vector3(0.16, 0.16, 0.01), Vector3.ZERO, Fab.m_noir())
		Fab.texte(b, "~" if k == 0 else "◎", Vector3(0, 0, 0.007), 90, 0.001, Vector3.ZERO, Color("#6b6f68"))
		var visuel := _piece(b, z, Vector3(0.12, 0.12, 0.02), Vector3(0, 0, 0.015), Fab.simple("plaque_onde" if k == 0 else "plaque_anneau", Color("#6f8a9a") if k == 0 else Color("#9a7f5a"), 0.5, 0.4))
		Fab.texte(visuel, str(LOGEMENTS[k][0]), Vector3(0, 0, 0.011), 26, 0.0008, Vector3.ZERO, Color("#f2efe4"))
		visuel.visible = false
		_visuels_logements.append(visuel)
		b.add_to_group("reception")
		b.point_reception = Vector3(0, 0, 0.05)
		b.rayon_reception = 0.11
		b.fn_invite = func(tenu):
			if Jeu.a("s5_sync"):
				return "Logement %s (synchronisé)" % str(LOGEMENTS[k][0]).to_lower()
			if logements[k] != "":
				return "Reprendre la plaque"
			if tenu != null and tenu.id_objet in ["M51", "M52"]:
				return "Placer la plaque"
			return "Logement %s (vide)" % str(LOGEMENTS[k][0]).to_lower()
		b.condition_recevoir = func(o): return o.id_objet in ["M51", "M52"] and logements[k] == "" and not Jeu.a("s5_sync")
		b.sur_recevoir = func(o): placer_plaque(k, o, true)
		b.sur_activer = func(tenu):
			if Jeu.a("s5_sync"):
				Jeu.dire("Les plaques sont fixées : références synchronisées.", 3.0)
			elif logements[k] != "":
				retirer_plaque(k)
			elif tenu != null and tenu.id_objet in ["M51", "M52"]:
				placer_plaque(k, tenu, true)
			else:
				Jeu.dire("Le logement attend la plaque %s." % LOGEMENTS[k][0], 3.0)
		boutons_logements.append(b)


## Une plaque dans un logement : la bonne s'emboîte (on peut la reprendre jusqu'à SYNC) ;
## l'autre est refusée et reste en main.
func placer_plaque(k: int, o: Objet, avec_son: bool) -> void:
	if logements[k] != "" or Jeu.a("s5_sync") or o == null:
		return
	var attendu: String = LOGEMENTS[k][1]
	if o.id_objet != attendu:
		_refus("Mauvais logement : celui-ci attend la plaque %s." % LOGEMENTS[k][0])
		return
	logements[k] = attendu
	if not o.consomme:
		o.consommer()
	(_visuels_logements[k] as Node3D).visible = true
	if avec_son:
		Sons.jouer("sfx_fixation", (boutons_logements[k] as Node3D).global_position)
		Jeu.dire("La plaque %s s'emboîte." % LOGEMENTS[k][0] + (" Il reste à appuyer sur SYNC." if logements[0] != "" and logements[1] != "" else ""), 3.0)
		Jeu.demander_sauvegarde()


func retirer_plaque(k: int) -> void:
	if logements[k] == "" or Jeu.a("s5_sync"):
		return
	var o: Objet = Jeu.objets.get(logements[k])
	logements[k] = ""
	(_visuels_logements[k] as Node3D).visible = false
	_rendre(o, Fab.t_pos(Vector3(34.3 + k * 1.4, 1.05, 0.7)))
	Jeu.dire("Plaque reprise.", 2.0)
	Jeu.demander_sauvegarde()


func _tiroir_reference() -> void:
	var z := "reference"
	_tiroir_ferme = Fab.t_pos(Vector3(33.0, 0.6, 2.985), Vector3(0, 180, 0))
	tiroir_ref = _bouton("TiroirReference", "Tiroir de référence", _tiroir_ferme, Vector3(0.62, 0.16, 0.04))
	_piece(tiroir_ref, z, Vector3(0.6, 0.15, 0.012), Vector3.ZERO, Fab.m_bois())
	_piece(tiroir_ref, z, Vector3(0.14, 0.025, 0.025), Vector3(0, 0, 0.018), Fab.m_metal_brut())
	_piece(tiroir_ref, z, Vector3(0.56, 0.012, 0.3), Vector3(0, -0.07, -0.15), Fab.m_bois())
	Fab.texte(tiroir_ref, "TIROIR DE RÉFÉRENCE", Vector3(0, 0.05, 0.007), 20, 0.0006, Vector3.ZERO, Color("#e9e2cf"))
	_fond_tiroir = Fab.collision(labo.monde, Vector3(0.56, 0.02, 0.3), Vector3(33.0, 0.565, 2.84))
	_fond_tiroir.disabled = true
	tiroir_ref.fn_invite = func(_t): return "Fermer le tiroir" if tiroir_ouvert else "Ouvrir le tiroir de référence"
	tiroir_ref.sur_activer = func(_t): ouvrir_tiroir(not tiroir_ouvert, true)


func ouvrir_tiroir(ouvert: bool, avec_animation: bool) -> void:
	tiroir_ouvert = ouvert
	var cible := _tiroir_ferme * Fab.t_pos(Vector3(0, 0, OUVERTURE_TIROIR if ouvert else 0.0))
	_fond_tiroir.set_deferred("disabled", not ouvert)
	if avec_animation:
		Sons.jouer("sfx_tiroir", tiroir_ref.global_position, -6.0)
		var tw := create_tween()
		tw.tween_property(tiroir_ref, "transform", cible, 0.4).set_trans(Tween.TRANS_SINE)
	else:
		tiroir_ref.transform = cible
	var m: Objet = Jeu.objets.get("M52")
	if m != null and not Jeu.a("s5_m52") and not m.consomme and not m.tenu:
		# M52 apparaît dans le tiroir ouvert ; tiroir refermé sans l'avoir prise, elle y reste.
		m.activer_objet(ouvert)
		if ouvert:
			_poser(m, m.ancre_secours)
	if avec_animation:
		Jeu.demander_sauvegarde()


func dans_meuble_ferme(p: Vector3) -> bool:
	# Rien ne se prend dans le tiroir fermé ni dans le coffre fermé.
	if not tiroir_ouvert and absf(p.x - 33.0) < 0.35 and p.z > 2.6 and p.z < 3.6 and p.y > 0.45 and p.y < 0.75:
		return true
	if not coffre_ouvert and absf(p.x - 34.8) < 0.45 and p.z > 12.2 and p.z < 12.9 and p.y < 0.7:
		return true
	return false


# =========================================================================
# E34 / E35 : le pupitre de la référence (phase, RELEVER, SYNC)
# =========================================================================

func _pupitre_reference() -> void:
	var z := "reference"
	bouton_avant_ref = _touche("RefAvant", "AVANT", _sur_pupitre(z, -0.32, -0.1), Vector3(0.16, 0.07, 0.02), z, Color("#e3c99a"))
	bouton_avant_ref.sur_activer = func(_t): demander_phase_ref(true)
	bouton_apres_ref = _touche("RefApres", "APRÈS", _sur_pupitre(z, -0.12, -0.1), Vector3(0.16, 0.07, 0.02), z, Color("#bcd0dc"))
	bouton_apres_ref.sur_activer = func(_t): demander_phase_ref(false)
	bouton_relever = _touche("Relever", "RELEVER", _sur_pupitre(z, 0.12, -0.1), Vector3(0.16, 0.07, 0.02), z)
	bouton_relever.sur_activer = func(_t): relever()
	bouton_sync = _touche("Sync", "SYNC", _sur_pupitre(z, 0.32, -0.1), Vector3(0.16, 0.07, 0.02), z, Color("#cfe0c8"))
	bouton_sync.sur_activer = func(_t): sync()


func sync() -> void:
	if Jeu.a("s5_sync"):
		Jeu.dire("Références déjà synchronisées.", 2.5)
		return
	for k in 2:
		if logements[k] == "":
			_refus("Il manque la plaque %s." % LOGEMENTS[k][0])
			return
	valider_sync(true)


## Les deux plaques sont fixées pour de bon ; le pupitre s'allume en phase APRÈS.
func valider_sync(avec_son: bool) -> void:
	Jeu.poser("s5_sync")
	logements = ["M51", "M52"]
	for k in 2:
		(_visuels_logements[k] as Node3D).visible = true
		var o: Objet = Jeu.objets.get(LOGEMENTS[k][1])
		if o != null and not o.consomme:
			o.consommer()
	_montrer_phase_ref(phase_ref.appliquee_avant)
	if avec_son:
		Sons.jouer("sfx_allumage", bouton_sync.global_position, -6.0)
		Jeu.afficher_sous_titre(V52, 6.0)
		Jeu.demander_sauvegarde()


func demander_phase_ref(avant: bool) -> void:
	if not Jeu.a("s5_sync"):
		_refus("Le pupitre attend ses deux références : place les plaques, puis SYNC.")
		return
	Sons.jouer("sfx_clic", bouton_relever.global_position, -4.0, 1.2 if avant else 0.9)
	if phase_ref.demander(avant, true):
		Jeu.dire("Phase demandée : %s." % PhaseLocale.texte(avant), 2.0)
	Jeu.demander_sauvegarde()


func _montrer_phase_ref(avant: bool) -> void:
	var l: Label3D = labo.etiquettes.get("plaque_reference")
	var p: Label3D = labo.etiquettes.get("pupitre_reference")
	if not Jeu.a("s5_sync"):
		if l != null:
			l.text = "— hors service —"
		if p != null:
			p.text = "RÉFÉRENCES\nNON SYNCHRONISÉES"
		return
	if l != null:
		l.text = "AVANT\n~ ONDE → ○ CERCLE → ◇ LOSANGE\n(de gauche à droite)" if avant else "APRÈS\n~ ONDE = 2\n○ CERCLE = 4\n◇ LOSANGE = 1"
	if p != null:
		p.text = "PHASE : %s" % PhaseLocale.texte(avant)
	var liste: Array = labo.lampes.get("reference", [])
	if not liste.is_empty():
		(liste[0] as OmniLight3D).light_color = LUMIERE_AVANT if avant else LUMIERE_APRES


## RELEVER : seulement la phase appliquée et stable ; une note par phase, jamais de doublon.
func relever() -> void:
	if not Jeu.a("s5_sync"):
		_refus("Rien à relever : les références ne sont pas synchronisées.")
		return
	if phase_ref.en_transition() or phase_ref.cible_avant != phase_ref.appliquee_avant:
		_refus("Attendre la fin du changement de phase.")
		return
	var avant := phase_ref.appliquee_avant
	var drapeau := "s5_releve_avant" if avant else "s5_releve_apres"
	if Jeu.a(drapeau):
		Jeu.dire("Déjà relevé.", 2.0)
		return
	noter_releve(avant, true)


func noter_releve(avant: bool, avec_son: bool) -> void:
	Jeu.poser("s5_releve_avant" if avant else "s5_releve_apres")
	if avant:
		Jeu.ajouter_note("N52A", TITRE_N52A, TEXTE_N52A)
	else:
		Jeu.ajouter_note("N52B", TITRE_N52B, TEXTE_N52B)
	if avec_son:
		Sons.jouer("sfx_papier", bouton_relever.global_position, -6.0)
		Jeu.dire("Relevé %s enregistré." % PhaseLocale.texte(avant), 3.0)
		Jeu.demander_sauvegarde()


# =========================================================================
# E35 : le comparateur (trois chiffres, EFFACER, OK ; aucune pénalité)
# =========================================================================

func _comparateur() -> void:
	var z := "reference"
	var t := _repere_terminal(Vector3(37.3, 0, 2.4), -90.0)
	_piece(labo, z, Vector3(0.22, 0.012, 0.16), t * Vector3(-0.36, 0.786, 0.15), Fab.simple("bac_imprimante", Color("#5c5a50"), 0.8))
	var fond := Node3D.new()
	fond.transform = t * Fab.t_pos(Vector3(0.37, 0.96, 0.19))
	labo.add_child(fond)
	_piece(fond, z, Vector3(0.21, 0.34, 0.02), Vector3.ZERO, Fab.simple("clavier_fond", Color("#3f4541"), 0.7))
	var etiquettes := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "EFF.", "0", "OK"]
	for i in etiquettes.size():
		var col := i % 3
		var ligne := i / 3
		var b := _touche("Comparateur_" + str(i), etiquettes[i], t * Fab.t_pos(Vector3(0.31 + col * 0.06, 1.08 - ligne * 0.075, 0.205)), Vector3(0.05, 0.05, 0.015), z, Color("#cfc8b1"), 30)
		var e: String = etiquettes[i]
		b.sur_activer = func(_t): taper(e)
		touches.append(b)
	var b51 := _badge("B51", "Badge ESSAI (B51)", "ESSAI\nB51", Color("#d6c27a"), t * Vector3(-0.36, 0.796, 0.15), Vector3(0, 80, 0))
	b51.activer_objet(false)


func taper(touche: String) -> void:
	Sons.jouer("sfx_touche", (touches[0] as Node3D).global_position, -10.0)
	if touche == "EFF.":
		saisie = ""
	elif touche == "OK":
		comparer()
		return
	elif saisie.length() < 3:
		saisie += touche
	_montrer_saisie()


func _montrer_saisie() -> void:
	var l: Label3D = labo.etiquettes.get("comparateur")
	if l == null:
		return
	if Jeu.a("s5_b51_imprime"):
		l.text = "COMPARATEUR\nCORRESPONDANCE\nBADGE ESSAI IMPRIMÉ"
		return
	var c := ""
	for k in 3:
		c += (saisie[k] if k < saisie.length() else "_") + " "
	l.text = "COMPARATEUR\n" + c.strip_edges()


func comparer() -> void:
	if Jeu.a("s5_b51_imprime"):
		Jeu.dire("Correspondance déjà trouvée. Le badge ESSAI est imprimé.", 3.0)
		return
	if not (Jeu.a("s5_releve_avant") and Jeu.a("s5_releve_apres")):
		saisie = ""
		_montrer_saisie()
		_refus("Deux relevés requis.")
		return
	if saisie != CODE:
		saisie = ""
		_montrer_saisie()
		_refus("Séquence refusée. Réexaminer les deux relevés.")
		return
	imprimer_b51(true)


func imprimer_b51(avec_son: bool) -> void:
	Jeu.poser("s5_b51_imprime")
	saisie = ""
	_imprimer("B51", avec_son)
	_montrer_saisie()
	if avec_son:
		Sons.jouer("sfx_succes", (touches[0] as Node3D).global_position, -8.0)
		Jeu.dire("Correspondance trouvée. Badge ESSAI imprimé.", 3.5)
		Jeu.demander_sauvegarde()


# =========================================================================
# E36 : la Rémanence R-51 (voie pacifique ; le combat arrive en v41)
# =========================================================================

func _remanence() -> void:
	var z := "essai"
	r51 = Node3D.new()
	r51.name = "R51"
	r51.position = POSITION_R51
	labo.add_child(r51)
	# APRÈS : quelques bandes de bruit statique, discrètes, sans collision.
	_r51_apres = Node3D.new()
	r51.add_child(_r51_apres)
	var bruit := Fab.simple("r51_bruit", Color("#8f9a98"), 0.9)
	for i in 9:
		var h := 0.25 + float((i * 37) % 11) / 20.0
		_piece(_r51_apres, z, Vector3(0.03, h, 0.03), Vector3(-0.2 + float((i * 13) % 9) * 0.05, 0.5 + float((i * 7) % 10) * 0.1, float((i * 5) % 7) * 0.03 - 0.1), bruit)
	# AVANT : la trace matérialisée, opaque, sombre (tramée de bandes, aucun matériau transparent).
	_r51_avant = Node3D.new()
	r51.add_child(_r51_avant)
	var sombre := Fab.simple("r51_trace", Color("#2c3133"), 0.8)
	var clair := Fab.simple("r51_trame", Color("#5f6a68"), 0.9)
	_piece(_r51_avant, z, Vector3(0.42, 0.75, 0.26), Vector3(0, 1.1, 0), sombre)
	_piece(_r51_avant, z, Vector3(0.24, 0.26, 0.24), Vector3(0.03, 1.62, 0), sombre)
	for s in [-1.0, 1.0]:
		_piece(_r51_avant, z, Vector3(0.12, 0.7, 0.12), Vector3(s * 0.28, 1.0, 0.05), sombre, Vector3(0, 0, s * 8.0))
		_piece(_r51_avant, z, Vector3(0.14, 0.75, 0.14), Vector3(s * 0.11, 0.37, 0), sombre)
	for k in 6:
		_piece(_r51_avant, z, Vector3(0.44, 0.015, 0.28), Vector3(0, 0.82 + k * 0.1, 0), clair)
	r51.rotation_degrees.y = 90.0
	r51.visible = false
	var zt := "essai"
	boutons_essai["avant"] = _touche("EssaiAvant", "AVANT", _sur_pupitre(zt, -0.32, -0.1), Vector3(0.16, 0.07, 0.02), zt, Color("#e3c99a"))
	boutons_essai["avant"].sur_activer = func(_t): demander_phase_essai(true)
	boutons_essai["apres"] = _touche("EssaiApres", "APRÈS", _sur_pupitre(zt, -0.12, -0.1), Vector3(0.16, 0.07, 0.02), zt, Color("#bcd0dc"))
	boutons_essai["apres"].sur_activer = func(_t): demander_phase_essai(false)
	boutons_essai["isoler"] = _touche("Isoler", "ISOLER (APRÈS)", _sur_pupitre(zt, 0.12, -0.1), Vector3(0.2, 0.07, 0.02), zt, Color("#cfc8b1"), 20)
	boutons_essai["isoler"].sur_activer = func(_t): isoler()
	boutons_essai["stabiliser"] = _touche("Stabiliser", "STABILISER (AVANT)", _sur_pupitre(zt, 0.33, -0.1), Vector3(0.2, 0.07, 0.02), zt, Color("#cfe0c8"), 18)
	boutons_essai["stabiliser"].sur_activer = func(_t): stabiliser()


## Le corps entre dans la chambre d'essai : la trace apparaît (une fois), en APRÈS.
func entrer_essai() -> void:
	if not Jeu.a("s5_essai") or Jeu.a("s5_r51_vu") or Jeu.a("s5_r51_resolu"):
		return
	Jeu.poser("s5_r51_vu")
	Jeu.point_controle = "labo_avant_r51"
	_montrer_r51()
	if labo.rencontres != null:
		labo.rencontres.activer_r51()
	Sons.jouer("sfx_gresillement", POSITION_R51 + Vector3(0, 1.2, 0), -12.0)
	Jeu.afficher_sous_titre(V53, 6.0)
	Jeu.demander_sauvegarde()


func _joueur_au_refuge(zone: String) -> bool:
	return labo.abri(zone).has_point(Vector2(labo.position_joueur().x, labo.position_joueur().z))


func _commande_essai_permise() -> bool:
	if Jeu.a("s5_r51_resolu"):
		Jeu.dire("Trace stabilisée.", 2.5)
		return false
	if not Jeu.a("s5_r51_vu"):
		_refus("Aucune trace à traiter.")
		return false
	if not _joueur_au_refuge("essai"):
		_refus("Depuis le refuge uniquement.")
		return false
	return true


func demander_phase_essai(avant: bool) -> void:
	if not _commande_essai_permise():
		return
	Sons.jouer("sfx_clic", (boutons_essai["avant"] as Node3D).global_position, -4.0, 1.2 if avant else 0.9)
	if phase_essai.demander(avant, true):
		Jeu.dire("Phase demandée : %s." % PhaseLocale.texte(avant), 2.0)
	Jeu.demander_sauvegarde()


func isoler() -> void:
	if not _commande_essai_permise():
		return
	if Jeu.a("s5_r51_isole"):
		Jeu.dire("Trace actuelle déjà isolée. Passer en AVANT pour stabiliser.", 3.0)
		return
	if not phase_essai.stable(false):
		_refus("Attendre la phase appliquée." if phase_essai.en_transition() else "ISOLER se fait en phase APRÈS.")
		return
	Jeu.poser("s5_r51_isole")
	Sons.jouer("sfx_touche", (boutons_essai["isoler"] as Node3D).global_position)
	Jeu.dire("Trace actuelle isolée. Stabiliser maintenant la référence, en phase AVANT.", 3.5)
	_montrer_phase_essai(phase_essai.appliquee_avant)
	Jeu.demander_sauvegarde()


func stabiliser() -> void:
	if not _commande_essai_permise():
		return
	if not Jeu.a("s5_r51_isole"):
		_refus("Isoler d'abord.")
		return
	if not phase_essai.stable(true):
		_refus("Attendre la phase appliquée." if phase_essai.en_transition() else "STABILISER se fait en phase AVANT.")
		return
	resoudre_r51("stabilisation", true)


## La trace est stabilisée (une seule fois ; la méthode est figée) : elle se dissipe, le coffre
## se déverrouille, la reprise se fait au refuge.
func resoudre_r51(methode: String, avec_son: bool) -> void:
	if Jeu.a("s5_r51_resolu"):
		return
	Jeu.poser("s5_r51_resolu")
	methodes["r51"] = methode
	Jeu.point_controle = "labo_apres_r51"
	if labo.rencontres != null:
		labo.rencontres.r51_resolue()
	_montrer_r51()
	_montrer_coffre()
	if avec_son:
		Sons.jouer("sfx_succes", (boutons_essai["stabiliser"] as Node3D).global_position, -8.0)
		Jeu.dire("Trace stabilisée. Le coffre de la session 17 se déverrouille.", 4.0)
		Jeu.sauvegarder()


func _montrer_r51() -> void:
	var present := Jeu.a("s5_r51_vu") and not Jeu.a("s5_r51_resolu")
	r51.visible = present
	_r51_apres.visible = present and not phase_essai.appliquee_avant
	_r51_avant.visible = present and phase_essai.appliquee_avant


func _montrer_phase_essai(avant: bool) -> void:
	if r51 != null:
		_montrer_r51()
	var p: Label3D = labo.etiquettes.get("pupitre_essai")
	if p == null:
		return
	if Jeu.a("s5_r51_resolu"):
		p.text = "TRACE STABILISÉE"
	elif not Jeu.a("s5_r51_vu"):
		p.text = "TRACE : AUCUNE"
	else:
		p.text = "PHASE : %s\n%s" % [PhaseLocale.texte(avant), ("AVANT — trace matérialisée" if avant else "APRÈS — trace inactive") + ("\nTRACE ISOLÉE" if Jeu.a("s5_r51_isole") else "")]


# =========================================================================
# E37 : le coffre et D51
# =========================================================================

func _coffre() -> void:
	var z := "essai"
	var t := Fab.t_pos(Vector3(34.8, 0.3, 12.335), Vector3(0, 180, 0))
	coffre = _bouton("Coffre", "Coffre de la session 17", t, Vector3(0.72, 0.5, 0.06))
	_porte_coffre = Node3D.new()
	_porte_coffre.position = Vector3(0.36, 0, 0)
	coffre.add_child(_porte_coffre)
	_piece(_porte_coffre, z, Vector3(0.7, 0.5, 0.03), Vector3(-0.36, 0, 0), Fab.simple("porte_coffre", Color("#4c5751"), 0.4, 0.6))
	_piece(_porte_coffre, z, Vector3(0.1, 0.1, 0.03), Vector3(-0.6, 0, 0.025), Fab.m_metal_brut())
	var voyant := _voyant(t * Vector3(-0.25, 0.18, 0.03), z)
	voyant.name = "VoyantCoffre"
	voyants["coffre"] = voyant
	coffre.fn_invite = func(_t):
		if coffre_ouvert:
			return "Coffre ouvert"
		return "Ouvrir le coffre" if Jeu.a("s5_r51_resolu") else "Coffre verrouillé"
	coffre.sur_activer = func(_t):
		if coffre_ouvert:
			return
		if not Jeu.a("s5_r51_resolu"):
			_refus("Coffre verrouillé. Une trace est active dans la chambre.")
			return
		ouvrir_coffre(true)
	var d51 := labo.objet("D51", "Dossier magnétique D51", Vector3(0.24, 0.03, 0.17), Fab.simple("dossier_d51", Color("#4a6a86"), 0.6, 0.2), Vector3(34.8, 0.63, 12.6), Vector3(0, 90, 0), null, true)
	Fab.texte(d51, "D51\nORIGINAL — SESSION 17", Vector3(0, 0.016, 0), 22, 0.0006, Vector3(-90, 90, 0), Color("#e9e2cf"))
	d51.mass = 0.3
	d51.activer_objet(false)


func _montrer_coffre() -> void:
	(voyants["coffre"] as MeshInstance3D).material_override = EnigmesAile._mat_voyant("vert" if Jeu.a("s5_r51_resolu") else "eteint")


func ouvrir_coffre(avec_animation: bool) -> void:
	coffre_ouvert = true
	if avec_animation:
		Sons.jouer("sfx_verrou", coffre.global_position, -4.0)
		create_tween().tween_property(_porte_coffre, "rotation_degrees:y", 100.0, 0.8).set_trans(Tween.TRANS_SINE)
	else:
		_porte_coffre.rotation_degrees.y = 100.0
	_imprimer("D51", false)
	Jeu.ajouter_note("N53", TITRE_N53, TEXTE_N53)
	if avec_animation:
		Jeu.dire("Le coffre s'ouvre. Le dossier D51 est posé dessus.", 3.5)
		Jeu.demander_sauvegarde()


# =========================================================================
# E38 : le terminal d'archives (D51, LECTURE, B52, N55)
# =========================================================================

func _archives_magnetiques() -> void:
	var z := "originaux"
	var t := _repere_terminal(Vector3(39.0, 0, 3.0), 90.0)
	fente = _bouton("FenteArchives", "Fente du terminal d'archives", t * Fab.t_pos(Vector3(0.36, 0.84, 0.18)), Vector3(0.26, 0.08, 0.12))
	_piece(fente, z, Vector3(0.26, 0.06, 0.1), Vector3.ZERO, Fab.simple("fente", Color("#3f4541"), 0.7))
	_piece(fente, z, Vector3(0.2, 0.01, 0.02), Vector3(0, 0.031, 0), Fab.m_noir())
	_d51_visuel = _piece(fente, z, Vector3(0.18, 0.02, 0.1), Vector3(0, 0.045, 0.0), Fab.simple("dossier_d51", Color("#4a6a86"), 0.6, 0.2))
	_d51_visuel.visible = false
	fente.add_to_group("reception")
	fente.point_reception = Vector3(0, 0.05, 0)
	fente.rayon_reception = 0.14
	fente.fn_invite = func(tenu):
		if d51_insere:
			return "Terminal d'archives (D51 inséré)"
		return "Insérer le dossier D51" if tenu != null and tenu.id_objet == "D51" else "Fente du terminal d'archives"
	fente.condition_recevoir = func(o): return o.id_objet == "D51" and not d51_insere and Jeu.a("s5_originaux")
	fente.sur_recevoir = func(o): inserer_d51(o, true)
	fente.sur_activer = func(tenu):
		if d51_insere:
			Jeu.dire("Le dossier D51 est dans le terminal. Appuyer sur LECTURE.", 3.0)
		elif tenu != null and tenu.id_objet == "D51":
			inserer_d51(tenu, true)
		else:
			_refus("Insérer un original.")
	bouton_lecture = _touche("Lecture", "LECTURE", t * Fab.t_pos(Vector3(-0.36, 0.86, 0.2), Vector3(-60, 0, 0)), Vector3(0.18, 0.07, 0.02), z, Color("#cfe0c8"), 24)
	bouton_lecture.sur_activer = func(_t): lecture()
	_piece(labo, z, Vector3(0.22, 0.012, 0.16), t * Vector3(-0.36, 0.786, -0.08), Fab.simple("bac_imprimante", Color("#5c5a50"), 0.8))
	var b52 := _badge("B52", "Badge NOYAU (B52)", "NOYAU\nB52", Color("#8fb4c2"), t * Vector3(-0.36, 0.796, -0.08), Vector3(0, 10, 0))
	b52.activer_objet(false)


## D51 dans le terminal : il y reste pour la lecture (aucune copie physique).
func inserer_d51(o: Objet, avec_son: bool) -> void:
	if d51_insere:
		return
	d51_insere = true
	var d: Objet = o if o != null else Jeu.objets.get("D51")
	if d != null and not d.consomme:
		d.consommer()
	_d51_visuel.visible = true
	labo.etiquettes["terminal_originaux"].text = "ARCHIVES MAGNÉTIQUES\nORIGINAL D51 INSÉRÉ\nLECTURE"
	if avec_son:
		Sons.jouer("sfx_fixation", fente.global_position)
		Jeu.dire("Le dossier D51 entre dans le terminal. Appuyer sur LECTURE.", 3.0)
		Jeu.demander_sauvegarde()


func lecture() -> void:
	if not d51_insere:
		_refus("Insérer un original.")
		return
	if Jeu.a("s5_lecture"):
		# Déjà lu : la transcription reste dans le carnet ; pas de second badge.
		Jeu.lire(TITRE_N54, TEXTE_N54)
		return
	lire_original(true)


## V54 une seule fois, avec sa transcription complète (lisible sans le son) ; le carton N54B,
## la commande N55 et le badge NOYAU sortent ensuite.
func lire_original(avec_son: bool) -> void:
	Jeu.poser("s5_lecture")
	Jeu.ajouter_note("N54", TITRE_N54, TEXTE_N54)
	Jeu.ajouter_note("N54B", TITRE_N54B, TEXTE_N54B)
	Jeu.ajouter_note("N55", TITRE_N55, TEXTE_N55)
	_imprimer("B52", avec_son)
	labo.etiquettes["terminal_originaux"].text = "ARCHIVES MAGNÉTIQUES\nLECTURE TERMINÉE\nBADGE NOYAU IMPRIMÉ"
	if avec_son:
		# La lecture passe avant tout : les gags se taisent pendant V54.
		_lecture_jusqu_a = Jeu.temps() + DUREE_V54
		if labo.extras != null:
			labo.extras.couper_sons()
		Sons.jouer("sfx_gresillement", bouton_lecture.global_position, -12.0)
		Jeu.afficher_sous_titre(V54, DUREE_V54)
		Jeu.lire(TITRE_N54, TEXTE_N54)
		Jeu.demander_sauvegarde()


## Vrai pendant la lecture de V54 (les gags parlés attendent).
func lecture_en_cours() -> bool:
	return Jeu.temps() < _lecture_jusqu_a


# =========================================================================
# E39 : le Conservateur P-51 (pupitre du refuge du noyau ; le combat arrive en v41)
# =========================================================================

func _conservateur() -> void:
	var z := "noyau"
	for i in 3:
		var a := Fab.cylindre(labo, 0.62, 0.05, CENTRE_NOYAU + Vector3(0, 0.9 + i * 0.6, 0), Fab.emissif("anneau_noyau", Color("#6fa8b8"), 0.8), Vector3.ZERO, 24)
		a.layers = int(Laboratoire.COUCHES[z])
		a.name = "Anneau%d" % i
		_anneaux.append(a)
	boutons_noyau["avant"] = _touche("NoyauAvant", "AVANT", _sur_pupitre(z, -0.2, -0.02), Vector3(0.16, 0.06, 0.02), z, Color("#e3c99a"))
	boutons_noyau["avant"].sur_activer = func(_t): demander_phase_noyau(true)
	boutons_noyau["apres"] = _touche("NoyauApres", "APRÈS", _sur_pupitre(z, 0.2, -0.02), Vector3(0.16, 0.06, 0.02), z, Color("#bcd0dc"))
	boutons_noyau["apres"].sur_activer = func(_t): demander_phase_noyau(false)
	var formes := {"ONDE": "~", "CERCLE": "○", "LOSANGE": "◇", "ANNEAU": "◎"}
	for i in MOTIFS.size():
		var m: String = MOTIFS[i]
		var b := _touche("Motif_" + m, formes[m] + " " + m, _sur_pupitre(z, -0.33 + i * 0.22, -0.15), Vector3(0.19, 0.07, 0.02), z, Color("#cfc8b1"), 20)
		b.sur_activer = func(_t): appuyer_motif(m)
		boutons_noyau[m] = b
	var l51 := _papier("L51", "Autorisation de sortie L51", Vector3(0.1, 0.003, 0.07), Vector3(38.75, 0.795, 9.38), Vector3(0, 90, 0), "Autorisation de sortie L51. Copie de sortie autorisée.", "Autorisation de sortie L51", Color("#cfe0c8"))
	Fab.texte(l51, "L51\nSORTIE", Vector3(0, 0.0025, 0), 22, 0.0005, Vector3(-90, 90, 0), Color("#22241f"))
	l51.activer_objet(false)


## Le corps entre dans le noyau : le Conservateur s'éveille (une fois), en APRÈS.
func entrer_noyau() -> void:
	if not Jeu.a("s5_noyau") or Jeu.a("s5_p51_vu"):
		return
	Jeu.poser("s5_p51_vu")
	if not Jeu.a("s5_p51_s1"):
		Jeu.point_controle = "labo_avant_p51"
	_montrer_phase_noyau(phase_noyau.appliquee_avant)
	if labo.rencontres != null:
		labo.rencontres.activer_p51()
	Sons.jouer("sfx_allumage", CENTRE_NOYAU + Vector3(0, 1.5, 0), -8.0)
	Jeu.afficher_sous_titre(V55, 5.0)
	Jeu.demander_sauvegarde()


func sequence_courante() -> int:
	if Jeu.a("s5_p51_s2"):
		return 2
	return 1 if Jeu.a("s5_p51_s1") else 0


func _commande_noyau_permise() -> bool:
	if Jeu.a("s5_p51_s2"):
		Jeu.dire("Conservation interrompue. Copie L51 disponible.", 3.0)
		return false
	if not Jeu.a("s5_p51_vu"):
		_refus("Le Conservateur est en veille.")
		return false
	if not _joueur_au_refuge("noyau"):
		_refus("Depuis le refuge uniquement.")
		return false
	return true


func demander_phase_noyau(avant: bool) -> void:
	if not _commande_noyau_permise():
		return
	Sons.jouer("sfx_clic", (boutons_noyau["avant"] as Node3D).global_position, -4.0, 1.2 if avant else 0.9)
	if phase_noyau.demander(avant, true):
		saisie_p51 = []
		Jeu.dire("Phase demandée : %s." % PhaseLocale.texte(avant), 2.0)
	_montrer_phase_noyau(phase_noyau.appliquee_avant)
	Jeu.demander_sauvegarde()


## Une touche de motif : la séquence en cours avance si la phase appliquée et le motif sont les
## bons ; sinon seule la saisie locale repart de zéro (aucun chronomètre, aucune sanction).
func appuyer_motif(m: String) -> void:
	if not _commande_noyau_permise():
		return
	var s := sequence_courante()
	var attendu: Array = SEQUENCES[s][1]
	Sons.jouer("sfx_touche", (boutons_noyau[m] as Node3D).global_position, -8.0)
	if not phase_noyau.stable(bool(SEQUENCES[s][0])):
		saisie_p51 = []
		_montrer_phase_noyau(phase_noyau.appliquee_avant)
		_refus("Attendre la phase appliquée." if phase_noyau.en_transition() else "Séquence locale réinitialisée. Séquence %d/2 : phase %s." % [s + 1, PhaseLocale.texte(bool(SEQUENCES[s][0]))])
		return
	if m != attendu[saisie_p51.size()]:
		saisie_p51 = []
		_montrer_phase_noyau(phase_noyau.appliquee_avant)
		_refus("Séquence locale réinitialisée.")
		return
	saisie_p51.append(m)
	_montrer_phase_noyau(phase_noyau.appliquee_avant)
	if saisie_p51.size() == attendu.size():
		saisie_p51 = []
		resoudre_sequence(s, "pupitre", true)


## Une séquence résolue (une fois chacune ; la 2 n'existe pas avant la 1). Les deux : un seul
## arrêt du Conservateur et une seule copie L51 à la console.
func resoudre_sequence(s: int, methode: String, avec_son: bool) -> void:
	var drapeau := "s5_p51_s1" if s == 0 else "s5_p51_s2"
	if Jeu.a(drapeau) or (s == 1 and not Jeu.a("s5_p51_s1")):
		return
	Jeu.poser(drapeau)
	methodes["p51_s1" if s == 0 else "p51_s2"] = methode
	Jeu.point_controle = "labo_apres_s1" if s == 0 else "labo_apres_p51"
	saisie_p51 = []
	if labo.rencontres != null:
		labo.rencontres.sequence_resolue(s)
	if s == 1:
		_imprimer("L51", avec_son)
		labo.etiquettes["console_sortie"].text = "CONSOLE DE SORTIE\nCOPIE L51 DISPONIBLE"
	_montrer_phase_noyau(phase_noyau.appliquee_avant)
	if avec_son:
		Sons.jouer("sfx_succes", (boutons_noyau["avant"] as Node3D).global_position, -8.0)
		Jeu.afficher_sous_titre(V55B if s == 0 else V56, 5.0)
		if s == 1:
			Jeu.dire("Copie L51 disponible à la console de sortie.", 4.0)
		Jeu.sauvegarder()


func _montrer_phase_noyau(avant: bool) -> void:
	var s := sequence_courante()
	var arrete := s == 2
	for i in _anneaux.size():
		var a := _anneaux[i] as MeshInstance3D
		if arrete or not Jeu.a("s5_p51_vu"):
			a.material_override = Fab.simple("anneau_eteint", Color("#3a3d40"), 0.6, 0.4)
			a.rotation_degrees = Vector3.ZERO
		elif avant:
			# AVANT : anneaux ambrés, à plat.
			a.material_override = Fab.emissif("anneau_avant", Color("#d6a44e"), 0.9)
			a.rotation_degrees = Vector3.ZERO
		else:
			# APRÈS : anneaux bleus, inclinés (la forme change, pas seulement la couleur).
			a.material_override = Fab.emissif("anneau_apres", Color("#6fa8b8"), 0.8)
			a.rotation_degrees = Vector3(18.0 if i % 2 == 0 else -18.0, 0, 0)
	var l: Label3D = labo.etiquettes.get("conservateur")
	var p: Label3D = labo.etiquettes.get("pupitre_noyau")
	var texte := "CONSERVATEUR\nEN VEILLE"
	if arrete:
		texte = "CONSERVATION\nINTERROMPUE"
	elif Jeu.a("s5_p51_vu"):
		texte = "PHASE : %s\nSéquence %d/2 : %s" % [PhaseLocale.texte(avant), s + 1, " → ".join(PackedStringArray(saisie_p51)) if not saisie_p51.is_empty() else "—"]
	if p != null:
		p.text = texte
	if l != null:
		l.text = "CONSERVATEUR P-51 — " + ("ARRÊTÉ" if arrete else ("PHASE " + PhaseLocale.texte(avant) if Jeu.a("s5_p51_vu") else "EN VEILLE"))


# =========================================================================
# Image par image, arrêt, sauvegarde
# =========================================================================

func _process(delta: float) -> void:
	_t += delta
	# Le seuil de sortie : le corps peut déjà y être quand la porte finit de s'ouvrir.
	if Jeu.a("s5_l51_valide") and not labo.chapitre_fini and labo.seuil_sortie != null and labo.seuil_sortie.has_overlapping_bodies():
		labo.franchir_seuil()


func arreter_tout() -> void:
	set_process(false)
	_lecture_jusqu_a = -1.0


func etat_pieces() -> Dictionary:
	return {
		"logements": [str(logements[0]), str(logements[1])],
		"tiroir_ref": tiroir_ouvert,
		"coffre": coffre_ouvert,
		"d51_insere": d51_insere,
		# Seule la phase demandée est gardée : à la reprise, elle est appliquée d'un coup.
		"phase_ref": PhaseLocale.cle(phase_ref.cible_avant),
		"phase_essai": PhaseLocale.cle(phase_essai.cible_avant),
		"phase_noyau": PhaseLocale.cle(phase_noyau.cible_avant),
		"methodes": methodes.duplicate(),
	}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	for cle in ["tiroir_ref", "coffre", "d51_insere"]:
		if d.has(cle) and typeof(d[cle]) != TYPE_BOOL:
			return false
	if d.has("logements"):
		var l = d["logements"]
		if typeof(l) != TYPE_ARRAY or l.size() != 2:
			return false
		for k in 2:
			if typeof(l[k]) != TYPE_STRING or not (l[k] == "" or l[k] == LOGEMENTS[k][1]):
				return false
	for cle in ["phase_ref", "phase_essai", "phase_noyau"]:
		if d.has(cle) and (typeof(d[cle]) != TYPE_STRING or not ["AVANT", "APRES"].has(d[cle])):
			return false
	if d.has("methodes"):
		var m = d["methodes"]
		if typeof(m) != TYPE_DICTIONARY:
			return false
		for k in m:
			if not METHODES_PAR.has(k) or typeof(m[k]) != TYPE_STRING or not METHODES_PAR[k].has(m[k]):
				return false
	return true


## Remet les énigmes dans l'état de la partie relue, sans son, sans voix ni animation. Un état
## incohérent est ramené à l'état sûr le plus proche : rien n'est perdu ni en double, aucune
## porte ne s'ouvre sans son ticket ou son badge.
func restaurer_etat() -> void:
	for id in Jeu.etats_objets:
		if Jeu.objets.has(id):
			(Jeu.objets[id] as Objet).restaurer(Jeu.etats_objets[id])
	var pieces: Dictionary = Jeu.etats_pieces if pieces_valides(Jeu.etats_pieces) else {}
	# E33
	if Jeu.a("s5_transfert"):
		labo.etiquettes["terminal_accueil"].text = "L-04 :\nTRANSFERT IMPRIMÉ"
	if Jeu.a("s5_reference"):
		ouvrir("reference", false)
	# E34
	if bool(pieces.get("tiroir_ref", false)):
		ouvrir_tiroir(true, false)
	logements = ["", ""]
	var l: Array = pieces.get("logements", ["", ""])
	for k in 2:
		# Une plaque n'est dans son logement que si elle a été prise en main avant.
		if str(l[k]) == LOGEMENTS[k][1] and Jeu.a("s5_m5%d" % (k + 1)):
			logements[k] = str(l[k])
		(_visuels_logements[k] as Node3D).visible = logements[k] != ""
	if Jeu.a("s5_sync"):
		valider_sync(false)
	# E35 : phases relues stables (jamais une transition), seulement là où elles existent.
	phase_ref.demander(Jeu.a("s5_sync") and str(pieces.get("phase_ref", "APRES")) == "AVANT", false)
	_montrer_phase_ref(phase_ref.appliquee_avant)
	saisie = ""
	_montrer_saisie()
	# E36
	if Jeu.a("s5_essai"):
		ouvrir("essai", false)
	phase_essai.demander(Jeu.a("s5_r51_vu") and not Jeu.a("s5_r51_resolu") and str(pieces.get("phase_essai", "APRES")) == "AVANT", false)
	var m: Dictionary = pieces.get("methodes", {})
	methodes = {}
	if Jeu.a("s5_r51_resolu"):
		methodes["r51"] = str(m.get("r51", "stabilisation"))
	_montrer_r51()
	_montrer_phase_essai(phase_essai.appliquee_avant)
	_montrer_coffre()
	# E37
	if Jeu.a("s5_r51_resolu") and (bool(pieces.get("coffre", false)) or Jeu.a("s5_d51")):
		ouvrir_coffre(false)
	if Jeu.a("s5_originaux"):
		ouvrir("originaux", false)
	# E38
	if Jeu.a("s5_originaux") and (bool(pieces.get("d51_insere", false)) or Jeu.a("s5_lecture")):
		inserer_d51(null, false)
	if Jeu.a("s5_lecture"):
		lire_original(false)
	if Jeu.a("s5_noyau"):
		ouvrir("noyau", false)
	# E39
	saisie_p51 = []
	phase_noyau.demander(Jeu.a("s5_p51_vu") and not Jeu.a("s5_p51_s2") and str(pieces.get("phase_noyau", "APRES")) == "AVANT", false)
	if Jeu.a("s5_p51_s1"):
		methodes["p51_s1"] = str(m.get("p51_s1", "pupitre"))
	if Jeu.a("s5_p51_s2"):
		methodes["p51_s2"] = str(m.get("p51_s2", "pupitre"))
		labo.etiquettes["console_sortie"].text = "CONSOLE DE SORTIE\nCOPIE L51 DISPONIBLE"
	_montrer_phase_noyau(phase_noyau.appliquee_avant)
	# E40
	if Jeu.a("s5_l51_valide"):
		ouvrir("sortie", false)
	_reparer_objets()


## Les objets suivent les étapes franchies : ni perdus, ni en double, ni visibles trop tôt.
func _reparer_objets() -> void:
	# Consommés pour de bon : T51 (capturé au lecteur), M51 / M52 (dans leur logement), D51 (dans
	# le terminal). Les badges et L51 restent des objets à garder.
	var utilises := {
		"T51": Jeu.a("s5_reference"),
		"M51": logements[0] != "",
		"M52": logements[1] != "",
		"D51": d51_insere,
		"B51": false, "B52": false, "L51": false,
	}
	# Existence : chaque objet n'apparaît qu'une fois sa source débloquée.
	var existe := {
		"T51": Jeu.a("s5_transfert"),
		"M52": tiroir_ouvert or Jeu.a("s5_m52"),
		"B51": Jeu.a("s5_b51_imprime"),
		"D51": coffre_ouvert,
		"B52": Jeu.a("s5_lecture"),
		"L51": Jeu.a("s5_p51_s2"),
	}
	for id in utilises:
		var o: Objet = Jeu.objets.get(id)
		if o == null:
			continue
		if utilises[id]:
			if not o.consomme:
				o.consommer()
		elif o.consomme:
			_rendre(o, o.ancre_secours)
		if existe.has(id):
			if not existe[id] and not o.consomme:
				o.activer_objet(false)
			elif existe[id] and not o.consomme and not o.actif:
				o.activer_objet(true)


## Les manières dont les rencontres ont été résolues, pour le rapport.
func liste_methodes() -> Dictionary:
	return methodes.duplicate()
