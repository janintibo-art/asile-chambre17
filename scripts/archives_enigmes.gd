class_name EnigmesArchives
extends Node3D
## Les énigmes des archives interdites (v27), E17 à E24 :
##   E17  réception : le ticket T31 dans le bac de l'imprimante ;
##   E18  réception : le ticket dans le lecteur du catalogue, puis RECHERCHER : les casiers R2, S4
##        et T1 de la salle des dossiers sont libérés ;
##   E19  salle des dossiers : un dossier par casier (R-17, S-17, T-17) ;
##   E20  les trois dossiers sur les supports de la table, puis COMPARER : le rapport R31 sort ;
##   E21  salle audio : la cassette C31 dans le tiroir, le lecteur de bandes, LECTURE ;
##   E22  consultation : le rapport et la bande dans l'appareil, CONSULTER, sélecteur sur AVANT,
##        puis RELEVER : la trace TR31 sort (code 2406) ;
##   E23  administration : la trace dans le lecteur de l'armoire, le code, VALIDER : le badge B31 ;
##   E24  le badge ouvre la porte « SERVICE — NIVEAU -1 » ; franchir le seuil termine le chapitre
##        (dans archives.gd).
## Deux pistes se mènent dans l'ordre que l'on veut : les dossiers (E17 à E20) et la bande (E21).
## Rien ne se perd : un document posé sur un support ou glissé dans un lecteur se reprend tant que
## l'étape n'est pas validée. Aucun des trois noms n'est le bon : le jeu ne tranche jamais.

const DOSSIERS := ["D31", "D32", "D33"]
const COTES := ["R-17", "S-17", "T-17"]
const CASIERS := ["R2", "S4", "T1"]
const NOMS := ["Luc Varenne", "Émile Dervaux", "Simon Lestang"]
const DATES := ["12/02/1989", "08/11/1991", "24/06/1993"]
const CODE := "2406"

const TITRE_T31 := "Ticket de recherche"
const TEXTE_T31 := "RECHERCHE DU PATIENT 17. Recherche terminée. Trois dossiers correspondants. Trois identités différentes. Erreur : les trois dossiers présentent la même photographie. Vérification manuelle nécessaire. Insérer le ticket dans le catalogue."
const TITRE_N31 := "Résultat de recherche (catalogue)"
const TEXTE_N31 := "Casier R2 : dossier R-17. Casier S4 : dossier S-17. Casier T1 : dossier T-17. Présenter les trois dossiers sur la table de comparaison. Aucun dossier isolé ne constitue une référence."
const TITRE_R31 := "Rapport de comparaison"
const TEXTE_R31 := "Trois identités incompatibles ; portrait A17 et matricule identiques. Série L / cote 04. Identité non résolue. Insérer ce rapport et la bande 04 dans le lecteur de consultation."
const TITRE_N32 := "Bande 04, piste B (transcription)"
const TEXTE_N32 := "« La cote de contrôle est la série L, bande zéro quatre, piste B. Le registre a été corrigé après l'incident. Consulte la version de référence. Si les trois dossiers ont la même photo, ne choisis aucun nom. »"
const TITRE_N33 := "Plaque du registre (consultation)"
const PLAQUE_APRES := "L-04 / code effacé / consulter la référence"
const PLAQUE_AVANT := "L-04 / validation 2406 / armoire administrative"
const TITRE_TR31 := "Trace de consultation"
const TEXTE_TR31 := "Série L-04. Référence AVANT. Validation 2406. Présenter à l'armoire administrative, puis saisir le code."
const TITRE_N34 := "Note du vestibule"
const TEXTE_N34 := "« Si tu veux savoir qui tu es, ne crois aucun de ces trois dossiers. »"
const ANNONCE_CONSULTATION := "Appareil : « Référence retrouvée. Lecture de l'état antérieur disponible. »"

const DUREE_PHASE := 1.4
## Points de récupération sur le bureau de l'administration, à hauteur de main (v30) : la trace
## reprise au boîtier de l'armoire et le badge (avant : par terre).
const ANCRE_TRACE_REPRISE := Transform3D(Basis(), Vector3(33.5, 0.775, 3.3))
const ANCRE_BADGE := Transform3D(Basis(), Vector3(33.88, 0.775, 3.28))
## Pendant le passage d'un état à l'autre, la lampe descend jusqu'à cette énergie (pénombre,
## jamais le noir complet), les accessoires changent, puis la lumière remonte.
const PENOMBRE := 0.12
const DUREE_PORTE := 2.2
const ANGLE_PASSAGE := 80.0
## Lumière de la salle de consultation : froide APRÈS, chaude AVANT (jamais d'éclair).
const LUMIERE_APRES := Color("#9fb0c0")
const LUMIERE_AVANT := Color("#e3c99a")

var archives: Archives
# E18
var fente_catalogue: Bouton
var bouton_rechercher: Bouton
var ticket_insere := false
# E19
var portes_casiers: Array = []
var voyants_casiers: Array = []
var casiers_ouverts := [false, false, false]
var casiers_degages := [false, false, false]
# E20
var supports: Array = ["", "", ""]
var boutons_supports: Array = []
var _dossiers_poses: Array = []
var bouton_comparer: Bouton
var voyant_table: MeshInstance3D
# E21
var tiroir_audio: Bouton
var tiroir_audio_ouvert := false
var _tiroir_ferme := Transform3D.IDENTITY
var lecteur_bande: Bouton
var bouton_lecture: Bouton
var bouton_ejecter: Bouton
var cassette_au_lecteur := false
var _cassette_lecteur: Node3D
var _bobines: Array = []
var _lecture_jusqua := -1.0
## Haut-parleur du lecteur de bandes, et celui de l'appareil de consultation (v28).
var _hp_bande: AudioStreamPlayer3D
var _hp_console: AudioStreamPlayer3D
# E22
var logements: Array = []
var inseres := [false, false]
var _visuels_console: Array = []
var bouton_consulter: Bouton
var voyant_console: MeshInstance3D
var selecteur: Bouton
var _manette: Node3D
## Phase demandée au sélecteur (la dernière demande compte) ; c'est elle qui est sauvegardée.
var phase_avant := false
## Phase réellement montrée par la salle : plaque, accessoires, couleur (v30). Elle rejoint la
## phase demandée au creux de la transition ; RELEVER ne marche que sur AVANT appliqué.
var phase_appliquee_avant := false
var plaque: Bouton
var _texte_plaque: Label3D
var bouton_relever: Bouton
# E23
var lecteur_armoire: Bouton
var trace_inseree := false
var _trace_visuelle: Node3D
var ecran_armoire: Label3D
var voyant_armoire: MeshInstance3D
var touches: Array = []
var saisie := ""
var porte_armoire: Bouton
var armoire_degagee := false
var _message_jusqua := -1.0
# E24
var lecteur_porte: Bouton
var voyant_porte: MeshInstance3D
var _dernier_refus := -10.0


func _init(a: Archives = null) -> void:
	archives = a


func construire() -> void:
	_ticket_et_catalogue()
	_casiers()
	_table_de_comparaison()
	_salle_audio()
	_appareil_de_consultation()
	_registre()
	_armoire()
	_porte_du_vestibule()


# =========================================================================
# Aides de fabrication
# =========================================================================

func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3, centre := Vector3.ZERO) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	archives.add_child(b)
	b.forme_boite(taille, centre)
	return b


## Pièce visible d'un élément : éclairée seulement par la lampe de son lieu.
func _piece(parent: Node3D, zone: String, taille: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := Fab.boite(parent, taille, pos, mat, rot)
	mi.layers = int(Archives.COUCHES[zone])
	return mi


func _voyant(parent: Node3D, pos: Vector3, taille := Vector3(0.018, 0.018, 0.008)) -> MeshInstance3D:
	var v := Fab.boite(parent, taille, pos, EnigmesAile._mat_voyant("eteint"))
	v.name = "Voyant"
	return v


## Touche plate avec son nom écrit dessus, face vers +Z local.
func _touche(nom_noeud: String, texte: String, t: Transform3D, taille: Vector3, zone: String, police := 30) -> Bouton:
	var b := _bouton(nom_noeud, texte, t, taille + Vector3(0.012, 0.012, 0.012))
	_piece(b, zone, taille, Vector3.ZERO, Fab.simple("bouton_marche", Color("#cfc8b1"), 0.5))
	Fab.texte(b, texte, Vector3(0, 0, taille.z / 2 + 0.001), police, 0.0007)
	return b


func _refus(texte: String, son := "sfx_erreur") -> void:
	if Jeu.temps() - _dernier_refus < 1.5:
		return
	_dernier_refus = Jeu.temps()
	Sons.jouer_ui(son, -10.0)
	Jeu.dire(texte, 3.5)


## Un document repris d'un support ou d'un lecteur revient à portée de main, à l'endroit donné.
func _rendre(o: Objet, ancre: Transform3D) -> void:
	if o == null:
		return
	o.consomme = false
	o.activer_objet(true)
	o.ancre_secours = ancre
	o.recuperer()


func _kraft() -> Material:
	return Fab.simple("dossier_kraft", Color("#b99a63"), 0.9)


# =========================================================================
# E17, E18 : le ticket de l'imprimante et le catalogue
# =========================================================================

func _ticket_et_catalogue() -> void:
	var z := "reception"
	# Le bac de l'imprimante est solide : le ticket y repose.
	Fab.collision(archives.monde, Vector3(0.36, 0.015, 0.2), Vector3(23.1, 0.78, 2.08), Vector3(-12, 0, 0))
	var ticket := archives.papier("T31", "Ticket de recherche", Vector3(0.11, 0.002, 0.15), Vector3(23.1, 0.796, 2.08), Vector3(-12, 0, 0), TEXTE_T31, TITRE_T31, 16, null, true)
	ticket.ancre_secours = Fab.t_pos(Vector3(23.1, 0.796, 2.08), Vector3(-12, 0, 0))
	# Lecteur de tickets à droite de l'écran du catalogue.
	fente_catalogue = _bouton("FenteCatalogue", "Lecteur de tickets du catalogue", Fab.t_pos(Vector3(26.0, 0.78, 1.93)), Vector3(0.14, 0.09, 0.2))
	_piece(fente_catalogue, z, Vector3(0.12, 0.08, 0.18), Vector3.ZERO, Fab.materiau_nomme("boitier"))
	_piece(fente_catalogue, z, Vector3(0.09, 0.004, 0.012), Vector3(0, 0.041, 0.05), Fab.m_noir())
	Fab.texte(fente_catalogue, "TICKET", Vector3(0, 0.0415, -0.02), 22, 0.0007, Vector3(-90, 0, 0), Color("#e6e0cf"))
	fente_catalogue.add_to_group("reception")
	fente_catalogue.point_reception = Vector3(0, 0.05, 0.05)
	fente_catalogue.fn_invite = func(tenu):
		if ticket_insere or Jeu.a("a3_catalogue"):
			return "Lecteur de tickets : ticket inséré"
		if tenu != null and tenu.id_objet == "T31":
			return "Insérer le ticket dans le catalogue"
		return "Lecteur de tickets du catalogue (vide)"
	fente_catalogue.condition_recevoir = func(o): return o.id_objet == "T31" and not ticket_insere and not Jeu.a("a3_catalogue")
	fente_catalogue.sur_recevoir = func(o): inserer_ticket(o, true)
	fente_catalogue.sur_activer = func(_t):
		if ticket_insere or Jeu.a("a3_catalogue"):
			Jeu.dire("Le ticket est dans le lecteur du catalogue.", 3.0)
		else:
			Jeu.dire("Le catalogue attend un ticket de recherche.", 3.0)
	bouton_rechercher = _touche("BoutonRechercher", "RECHERCHER", Fab.t_pos(Vector3(25.42, 0.752, 1.95), Vector3(-90, 0, 0)), Vector3(0.16, 0.07, 0.02), z, 26)
	bouton_rechercher.sur_activer = func(_t): rechercher()
	_montrer_catalogue()


func _montrer_catalogue() -> void:
	var e := archives.ecran_catalogue
	if e == null:
		return
	if Jeu.a("a3_catalogue"):
		e.text = "R2 : R-17\nS4 : S-17\nT1 : T-17\nTABLE DE COMPARAISON"
		e.font_size = 22
	elif ticket_insere:
		e.text = "TICKET LU\nAPPUYER SUR\nRECHERCHER"
		e.font_size = 24
	else:
		e.text = "CATALOGUE\nINSÉRER UN TICKET"
		e.font_size = 26


## Le ticket glisse dans le lecteur du catalogue : il y reste.
func inserer_ticket(o: Objet, avec_son: bool) -> void:
	if ticket_insere or Jeu.a("a3_catalogue"):
		return
	ticket_insere = true
	var t: Objet = o if o != null else Jeu.objets.get("T31")
	if t != null and not t.consomme:
		t.consommer()
	_montrer_catalogue()
	if avec_son:
		Sons.jouer("sfx_papier", fente_catalogue.global_position)
		Jeu.dire("Le catalogue a lu le ticket. Il attend qu'on appuie sur RECHERCHER.", 3.5)
	Jeu.demander_sauvegarde()


func rechercher() -> void:
	if Jeu.a("a3_catalogue"):
		Jeu.ajouter_note("N31", TITRE_N31, TEXTE_N31)
		Jeu.lire(TITRE_N31, TEXTE_N31)
		return
	if not ticket_insere:
		Sons.jouer("sfx_erreur", bouton_rechercher.global_position, -8.0)
		Jeu.dire("Le catalogue ne cherche rien sans ticket.", 3.0)
		return
	valider_catalogue(true)


## La recherche aboutit : les trois casiers sont libérés, le résultat reste dans le carnet.
func valider_catalogue(avec_son: bool) -> void:
	ticket_insere = true
	Jeu.poser("a3_catalogue")
	Jeu.ajouter_note("N31", TITRE_N31, TEXTE_N31)
	_montrer_catalogue()
	for i in 3:
		if not casiers_ouverts[i]:
			(voyants_casiers[i] as MeshInstance3D).material_override = EnigmesAile._mat_voyant("attente")
	if avec_son:
		Sons.jouer("sfx_touche", bouton_rechercher.global_position)
		Sons.jouer("sfx_succes", archives.ecran_catalogue.global_position, -8.0)
		Jeu.lire(TITRE_N31, TEXTE_N31)


# =========================================================================
# E19 : les trois casiers de la salle des dossiers
# =========================================================================

func texte_dossier(i: int) -> String:
	return "Dossier %s. Matricule 17. Nom déclaré : %s. Admission : %s. Motif du transfert : [masqué]. Cachet : RECTIFICATION. Portrait A17." % [COTES[i], NOMS[i], DATES[i]]


func _casiers() -> void:
	var z := "dossiers"
	for i in 3:
		var x: float = Archives.CASIERS_X[i]
		var p := _bouton("Casier" + str(CASIERS[i]), "Casier " + str(CASIERS[i]), Fab.t_pos(Vector3(x - 0.33, 0, 2.02)), Vector3(0.66, 1.8, 0.02), Vector3(0.33, 0.98, 0))
		_piece(p, z, Vector3(0.66, 1.8, 0.015), Vector3(0.33, 0.98, 0), Fab.m_metal_peint())
		_piece(p, z, Vector3(0.03, 0.12, 0.03), Vector3(0.58, 1.0, 0.02), Fab.m_metal_brut())
		_piece(p, z, Vector3(0.2, 0.1, 0.006), Vector3(0.33, 1.6, 0.01), Fab.simple("etiquette_casier", Color("#d8d2bf"), 0.8))
		Fab.texte(p, str(CASIERS[i]), Vector3(0.33, 1.6, 0.0145), 56, 0.0011)
		voyants_casiers.append(_voyant(p, Vector3(0.58, 1.2, 0.011)))
		p.fn_invite = func(_t):
			if casiers_ouverts[i]:
				return "Casier %s (ouvert)" % CASIERS[i]
			return "Ouvrir le casier %s" % CASIERS[i] if Jeu.a("a3_catalogue") else "Casier %s (verrouillé)" % CASIERS[i]
		p.sur_activer = func(_t):
			if casiers_ouverts[i]:
				return
			if not Jeu.a("a3_catalogue"):
				Sons.jouer("sfx_verrou", p.global_position + Vector3(0.5, 1.0, 0), -8.0, 1.4)
				Jeu.dire("Le casier %s est verrouillé. Le catalogue de la réception n'a libéré aucun dossier." % CASIERS[i], 4.0)
				return
			ouvrir_casier(i, true)
		portes_casiers.append(p)
		# Le dossier, à plat sur la tablette du casier.
		var d := archives.papier(DOSSIERS[i], "Dossier " + str(COTES[i]), Vector3(0.24, 0.014, 0.32), Vector3(x, 1.008, 1.78), Vector3(0, 0, 0), texte_dossier(i), "Dossier " + str(COTES[i]), 16, null, true)
		(d.get_node("Surface") as MeshInstance3D).material_override = _kraft()
		Fab.boite(d, Vector3(0.1, 0.002, 0.05), Vector3(-0.05, 0.0075, 0.12), Fab.simple("etiquette", Color("#e3dcc5"), 0.9))
		Fab.texte(d, str(COTES[i]), Vector3(-0.05, 0.009, 0.12), 44, 0.0006, Vector3(-90, 0, 0), Color("#7a2b22"))
		(d.get_node("Texte") as Label3D).visible = false
		d.mass = 0.15
		# Point de récupération : à plat sur la table de comparaison, devant son support,
		# à hauteur de main (v30 ; avant, par terre devant le casier).
		d.ancre_secours = _ancre_support(i)
		d.activer_objet(false)


func ouvrir_casier(i: int, avec_animation: bool) -> void:
	if casiers_ouverts[i]:
		return
	casiers_ouverts[i] = true
	(voyants_casiers[i] as MeshInstance3D).material_override = EnigmesAile._mat_voyant("vert")
	var o: Objet = Jeu.objets.get(DOSSIERS[i])
	if o != null and not o.consomme and not o.deplace:
		o.activer_objet(true)
	var p: Bouton = portes_casiers[i]
	if not avec_animation:
		p.rotation_degrees.y = -100.0
		casiers_degages[i] = true
		return
	Sons.jouer("sfx_porte", p.global_position + Vector3(0.3, 1.0, 0), -2.0, 1.6)
	Geste.animation(p).tween_method(func(a: float):
		p.rotation_degrees.y = a
		if a <= -60.0:
			casiers_degages[i] = true, 0.0, -100.0, 0.7).set_trans(Tween.TRANS_SINE)
	Jeu.dire("Le casier %s s'ouvre." % CASIERS[i], 2.5)
	Jeu.demander_sauvegarde()


# =========================================================================
# E20 : la table de comparaison
# =========================================================================

func _repere_support(k: int) -> Transform3D:
	return Fab.t_pos(archives.table_comparaison + Vector3(-0.45 + k * 0.45, 0.85, -0.14), Vector3(28, 0, 0))


## Où revient un dossier repris d'un support : à plat sur la table, devant ce support.
func _ancre_support(k: int) -> Transform3D:
	return Fab.t_pos(archives.table_comparaison + Vector3(-0.45 + k * 0.45, 0.80, 0.12))


func _table_de_comparaison() -> void:
	var z := "dossiers"
	var p := archives.table_comparaison
	for k in 3:
		var s := _bouton("Support%d" % (k + 1), "Support %d" % (k + 1), _repere_support(k), Vector3(0.34, 0.04, 0.27), Vector3(0, 0.012, 0))
		_piece(s, z, Vector3(0.34, 0.012, 0.26), Vector3.ZERO, Fab.simple("support_dossier", Color("#3d4a44"), 0.7))
		_piece(s, z, Vector3(0.34, 0.03, 0.012), Vector3(0, 0.012, 0.13), Fab.simple("support_dossier", Color("#3d4a44"), 0.7))
		var pose := Node3D.new()
		pose.name = "DossierPose"
		s.add_child(pose)
		_piece(pose, z, Vector3(0.24, 0.014, 0.22), Vector3(0, 0.014, 0.0), _kraft())
		_piece(pose, z, Vector3(0.1, 0.002, 0.05), Vector3(-0.05, 0.022, 0.06), Fab.simple("etiquette", Color("#e3dcc5"), 0.9))
		Fab.texte(pose, "", Vector3(-0.05, 0.0235, 0.06), 44, 0.0006, Vector3(-90, 0, 0), Color("#7a2b22")).name = "Cote"
		pose.visible = false
		_dossiers_poses.append(pose)
		s.add_to_group("reception")
		s.point_reception = Vector3(0, 0.03, 0)
		s.rayon_reception = 0.14
		s.fn_invite = func(tenu):
			if supports[k] != "":
				var cote: String = COTES[DOSSIERS.find(supports[k])]
				return "Support %d : dossier %s" % [k + 1, cote] + ("" if Jeu.a("a3_comparaison") else " (reprendre)")
			if tenu != null and DOSSIERS.has(tenu.id_objet):
				return "Poser le dossier sur le support %d" % (k + 1)
			return "Support %d (vide)" % (k + 1)
		s.condition_recevoir = func(o): return supports[k] == "" and DOSSIERS.has(o.id_objet) and not Jeu.a("a3_comparaison")
		s.sur_recevoir = func(o): placer_dossier(k, o, true)
		s.sur_activer = func(_t): retirer_dossier(k)
		boutons_supports.append(s)
	bouton_comparer = _touche("BoutonComparer", "COMPARER", Fab.t_pos(p + Vector3(0.56, 0.797, 0.22), Vector3(-90, 0, 0)), Vector3(0.18, 0.07, 0.02), z, 28)
	voyant_table = _voyant(bouton_comparer, Vector3(0, 0.055, 0.0))
	bouton_comparer.sur_activer = func(_t): comparer()
	# Le rapport sortira ici, sur la table.
	var r := archives.papier("R31", "Rapport de comparaison", Vector3(0.15, 0.002, 0.21), p + Vector3(-0.55, 0.788, 0.2), Vector3(0, 6, 0), TEXTE_R31, TITRE_R31, 16, null, true)
	r.ancre_secours = Fab.t_pos(p + Vector3(-0.55, 0.79, 0.2), Vector3(0, 6, 0))
	r.activer_objet(false)


func _montrer_supports() -> void:
	for k in 3:
		var pose: Node3D = _dossiers_poses[k]
		pose.visible = supports[k] != ""
		if supports[k] != "":
			(pose.get_node("Cote") as Label3D).text = COTES[DOSSIERS.find(supports[k])]


## Un dossier sur un support : n'importe lequel, dans n'importe quel ordre.
func placer_dossier(k: int, o: Objet, avec_son: bool) -> void:
	if o == null or supports[k] != "" or Jeu.a("a3_comparaison") or not DOSSIERS.has(o.id_objet) or supports.has(o.id_objet):
		return
	supports[k] = o.id_objet
	if not o.consomme:
		o.consommer()
	_montrer_supports()
	if avec_son:
		Sons.jouer("sfx_papier", (boutons_supports[k] as Node3D).global_position)
		var reste := supports.count("")
		if reste == 0:
			Jeu.dire("Les trois dossiers sont sur la table. Il reste à appuyer sur COMPARER.", 3.5)
		else:
			Jeu.dire("Dossier %s posé. Supports encore vides : %d." % [COTES[DOSSIERS.find(o.id_objet)], reste], 3.0)
	Jeu.demander_sauvegarde()


## Tant que la comparaison n'est pas validée, on peut reprendre un dossier.
func retirer_dossier(k: int) -> void:
	if supports[k] == "":
		Jeu.dire("Support %d. Il est vide." % (k + 1), 2.5)
		return
	if Jeu.a("a3_comparaison"):
		Jeu.dire("La comparaison est faite : les dossiers restent sur la table.", 3.0)
		return
	var id: String = supports[k]
	supports[k] = ""
	_montrer_supports()
	Sons.jouer("sfx_papier", (boutons_supports[k] as Node3D).global_position, -4.0)
	_rendre(Jeu.objets.get(id), _ancre_support(k))
	Jeu.dire("Dossier %s repris." % COTES[DOSSIERS.find(id)], 2.5)
	Jeu.demander_sauvegarde()


func comparer() -> void:
	if Jeu.a("a3_comparaison"):
		Jeu.dire("La comparaison est déjà faite : le rapport est sorti sur la table.", 3.0)
		return
	var reste := supports.count("")
	if reste > 0:
		Sons.jouer("sfx_erreur", bouton_comparer.global_position, -8.0)
		Jeu.dire("Rien ne se passe. Supports encore vides : %d. Il faut les trois dossiers." % reste, 4.0)
		return
	valider_comparaison(true)


## Les trois dossiers sont comparés : ils restent sur la table, le rapport R31 sort.
func valider_comparaison(avec_son: bool) -> void:
	Jeu.poser("a3_comparaison")
	for k in 3:
		if supports[k] == "":
			for id in DOSSIERS:
				if not supports.has(id):
					supports[k] = id
					break
	for id in DOSSIERS:
		var d: Objet = Jeu.objets.get(id)
		if d != null and not d.consomme:
			d.consommer()
	_montrer_supports()
	voyant_table.material_override = EnigmesAile._mat_voyant("vert")
	var r: Objet = Jeu.objets.get("R31")
	if r != null and not r.consomme and not r.deplace:
		r.activer_objet(true)
	if avec_son:
		Sons.jouer("sfx_imprimante", archives.table_comparaison + Vector3(-0.55, 0.8, 0.2), -6.0)
		Jeu.dire("Même portrait, même matricule, trois noms. Un rapport de comparaison sort sur la table.", 4.5)


# =========================================================================
# E21 : salle audio, la cassette et le lecteur de bandes
# =========================================================================

func _salle_audio() -> void:
	var z := "audio"
	# Tiroir du meuble : la cassette y est rangée.
	_tiroir_ferme = archives.meuble_audio * Fab.t_pos(Vector3(1.765, 0.655, 1.15))
	tiroir_audio = Bouton.new()
	tiroir_audio.name = "TiroirAudio"
	tiroir_audio.nom = "Tiroir"
	tiroir_audio.transform = _tiroir_ferme
	archives.add_child(tiroir_audio)
	Fab.instance_modele(tiroir_audio, "Tiroir").layers = int(Archives.COUCHES[z])
	tiroir_audio.forme_boite(Vector3(0.53, 0.15, 0.03), Vector3(0, 0, 0))
	tiroir_audio.forme_boite(Vector3(0.5, 0.01, 0.48), Vector3(0, -0.06, -0.24))
	tiroir_audio.fn_invite = func(_t): return "Fermer le tiroir" if tiroir_audio_ouvert else "Ouvrir le tiroir"
	tiroir_audio.sur_activer = func(_t): ouvrir_tiroir_audio(not tiroir_audio_ouvert, true)
	var c := archives.objet("C31", "Cassette « bande 04 »", Vector3(0.1, 0.016, 0.064), Fab.simple("cassette", Color("#2b2d2b"), 0.5), Vector3(0.04, -0.045, -0.2), Vector3(0, 12, 0), tiroir_audio, true)
	Fab.boite(c, Vector3(0.08, 0.001, 0.03), Vector3(0, 0.0085, -0.008), Fab.simple("etiquette", Color("#e3dcc5"), 0.9))
	Fab.texte(c, "BANDE 04 — PISTE B\ncopie de contrôle", Vector3(0, 0.0095, -0.008), 16, 0.0005, Vector3(-90, 0, 0), Color("#7a2b22"))
	c.matiere = "plastique"
	c.mass = 0.08
	c.ancre_secours = Fab.t_pos(Vector3(26.4, 0.775, 10.45))
	c.activer_objet(false)
	# Le lecteur de bandes, sur le bureau : on pose la cassette dessus.
	lecteur_bande = _bouton("LecteurBande", "Lecteur de bandes", Fab.t_pos(Vector3(26.75, 0.885, 10.2)), Vector3(0.34, 0.03, 0.42))
	lecteur_bande.add_to_group("reception")
	lecteur_bande.point_reception = Vector3(0, 0.02, 0)
	lecteur_bande.rayon_reception = 0.14
	_cassette_lecteur = Node3D.new()
	_cassette_lecteur.name = "CassetteEnPlace"
	lecteur_bande.add_child(_cassette_lecteur)
	_piece(_cassette_lecteur, z, Vector3(0.064, 0.016, 0.1), Vector3(-0.1, 0.004, 0), Fab.simple("cassette", Color("#2b2d2b"), 0.5))
	_piece(_cassette_lecteur, z, Vector3(0.03, 0.001, 0.08), Vector3(-0.1, 0.0125, 0), Fab.simple("etiquette", Color("#e3dcc5"), 0.9))
	_cassette_lecteur.visible = false
	lecteur_bande.fn_invite = func(tenu):
		if cassette_au_lecteur:
			return "Lecteur de bandes : bande 04 en place"
		if tenu != null and tenu.id_objet == "C31":
			return "Mettre la cassette dans le lecteur"
		return "Lecteur de bandes (vide)"
	lecteur_bande.condition_recevoir = func(o): return o.id_objet == "C31" and not cassette_au_lecteur
	lecteur_bande.sur_recevoir = func(o): inserer_cassette(o, true)
	lecteur_bande.sur_activer = func(_t):
		if cassette_au_lecteur:
			Jeu.dire("La bande 04 est dans le lecteur. Touches LECTURE et ÉJECTER sur le côté.", 3.5)
		else:
			Jeu.dire("Lecteur de bandes. Il est vide.", 3.0)
	bouton_lecture = _touche("BoutonLecture", "LECTURE", Fab.t_pos(Vector3(26.572, 0.82, 10.09), Vector3(0, -90, 0)), Vector3(0.13, 0.06, 0.016), z, 24)
	bouton_lecture.sur_activer = func(_t): lecture()
	bouton_ejecter = _touche("BoutonEjecter", "ÉJECTER", Fab.t_pos(Vector3(26.572, 0.82, 10.31), Vector3(0, -90, 0)), Vector3(0.13, 0.06, 0.016), z, 24)
	bouton_ejecter.sur_activer = func(_t): ejecter_cassette()
	_contenu_tiroir(false)
	_hp_bande = _haut_parleur(Vector3(26.75, 0.95, 10.2), 3.0)
	_hp_console = _haut_parleur(archives.console + Vector3(0.1, 1.1, 0), 4.0)


func _haut_parleur(pos: Vector3, portee: float) -> AudioStreamPlayer3D:
	var hp := AudioStreamPlayer3D.new()
	hp.bus = "Voix"
	hp.unit_size = portee
	archives.add_child(hp)
	hp.position = pos
	return hp


func _contenu_tiroir(accessible: bool) -> void:
	var o: Objet = Jeu.objets.get("C31")
	if o != null and is_instance_valid(o) and not o.deplace and not o.consomme:
		o.activer_objet(accessible)


func ouvrir_tiroir_audio(ouvert: bool, avec_animation: bool) -> void:
	tiroir_audio_ouvert = ouvert
	if ouvert:
		_contenu_tiroir(true)
	var cible := _tiroir_ferme * Fab.t_pos(Vector3(0, 0, 0.28 if ouvert else 0.0))
	if not avec_animation:
		tiroir_audio.transform = cible
	else:
		Sons.jouer("sfx_tiroir", tiroir_audio.global_position)
		Geste.animation(tiroir_audio).tween_property(tiroir_audio, "transform", cible, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	Jeu.demander_sauvegarde()


func inserer_cassette(o: Objet, avec_son: bool) -> void:
	if cassette_au_lecteur:
		return
	cassette_au_lecteur = true
	var c: Objet = o if o != null else Jeu.objets.get("C31")
	if c != null and not c.consomme:
		c.consommer()
	_cassette_lecteur.visible = true
	if avec_son:
		Sons.jouer("sfx_fusible", lecteur_bande.global_position, -4.0)
		Jeu.dire("La bande 04 est en place. Appuie sur LECTURE.", 3.0)
	Jeu.demander_sauvegarde()


## La cassette ressort du lecteur et se pose sur le bureau : elle doit resservir ailleurs.
func ejecter_cassette() -> void:
	if not cassette_au_lecteur:
		Jeu.dire("Rien à éjecter : le lecteur de bandes est vide.", 2.5)
		return
	cassette_au_lecteur = false
	_cassette_lecteur.visible = false
	arreter_voix()
	Sons.jouer("sfx_clic", lecteur_bande.global_position, -2.0, 0.8)
	_rendre(Jeu.objets.get("C31"), Fab.t_pos(Vector3(26.4, 0.775, 10.45)))
	Jeu.dire("La cassette est éjectée : elle est sur le bureau.", 3.0)
	Jeu.demander_sauvegarde()


## Lecture de la bande : la transcription s'affiche tout de suite et reste dans le carnet.
## On peut la relancer autant de fois que l'on veut.
func lecture() -> void:
	if not cassette_au_lecteur:
		Sons.jouer("sfx_erreur", bouton_lecture.global_position, -8.0)
		Jeu.dire("Le lecteur tourne à vide : il n'y a pas de bande.", 3.0)
		return
	Sons.jouer("sfx_clic", bouton_lecture.global_position, -2.0)
	Jeu.poser("a3_bande_lue")
	Jeu.ajouter_note("N32", TITRE_N32, TEXTE_N32)
	if archives.chapitre_fini:
		# Pendant la scène de fin, la bande ne passe pas par-dessus l'annonce : le texte reste lisible.
		Jeu.lire(TITRE_N32, TEXTE_N32)
		return
	var duree := 12.0
	var flux := Sons.flux("voix_bande04")
	if flux != null:
		duree = flux.get_length()
		_hp_bande.stream = flux
		_hp_bande.play()
	else:
		Sons.jouer("sfx_gresillement", lecteur_bande.global_position, -10.0)
	_lecture_jusqua = Jeu.temps() + duree
	# Le texte est toujours affiché : la bande se comprend même sans le son.
	Jeu.afficher_sous_titre("Bande 04 : " + TEXTE_N32, duree)


## Plus de lecture en cours (cassette éjectée, fin du chapitre).
func arreter_voix() -> void:
	_lecture_jusqua = -1.0
	if _hp_bande != null:
		_hp_bande.stop()
	if _hp_console != null:
		_hp_console.stop()


# =========================================================================
# E22 : l'appareil de consultation, le sélecteur AVANT / APRÈS, le registre
# =========================================================================

## Repère du pupitre incliné : X descend vers le joueur, Y sort du pupitre, Z le long de l'appareil.
func _repere_pupitre() -> Transform3D:
	return Fab.t_pos(archives.console + Vector3(0.02, 1.0, 0), Vector3(0, 0, -14))


func _appareil_de_consultation() -> void:
	var z := "consultation"
	var rp := _repere_pupitre()
	var noms := ["rapport", "bande"]
	var ids := ["R31", "C31"]
	for k in 2:
		var dz := -0.4 + k * 0.4
		var l := _bouton("Logement" + str(noms[k]).capitalize(), "Logement " + str(noms[k]), rp * Fab.t_pos(Vector3(0.03, 0.03, dz)), Vector3(0.22, 0.04, 0.28))
		Fab.texte(l, str(noms[k]).to_upper(), Vector3(0.14, 0.0, 0), 20, 0.0008, Vector3(-90, 90, 0), Color("#d8d2bf"))
		var v := Node3D.new()
		v.name = "EnPlace"
		l.add_child(v)
		if k == 0:
			_piece(v, z, Vector3(0.15, 0.003, 0.21), Vector3(0, 0.0, 0), Fab.m_papier())
		else:
			_piece(v, z, Vector3(0.064, 0.016, 0.1), Vector3(0, 0.004, 0), Fab.simple("cassette", Color("#2b2d2b"), 0.5))
			_piece(v, z, Vector3(0.03, 0.001, 0.08), Vector3(0, 0.0125, 0), Fab.simple("etiquette", Color("#e3dcc5"), 0.9))
		v.visible = false
		_visuels_console.append(v)
		l.add_to_group("reception")
		l.point_reception = Vector3(0, 0.02, 0)
		l.rayon_reception = 0.13
		l.fn_invite = func(tenu):
			if inseres[k]:
				return "Logement %s : en place" % noms[k] + ("" if Jeu.a("a3_consultation") else " (reprendre)")
			if tenu != null and tenu.id_objet == ids[k]:
				return "Insérer dans le logement %s" % noms[k]
			return "Logement %s (vide)" % noms[k]
		l.condition_recevoir = func(o): return (o.id_objet == "R31" or o.id_objet == "C31") and not inseres[k] and not Jeu.a("a3_consultation")
		l.sur_recevoir = func(o):
			if o.id_objet != ids[k]:
				_refus("Ce logement attend %s." % ("le rapport de comparaison" if k == 0 else "la bande 04"))
				return
			if k == 1 and not Jeu.a("a3_bande_lue"):
				_refus("L'appareil refuse la bande : elle n'a pas encore été contrôlée au lecteur de la salle audio.")
				return
			inserer_console(k, o, true)
		l.sur_activer = func(_t): retirer_console(k)
		logements.append(l)
	bouton_consulter = _touche("BoutonConsulter", "CONSULTER", rp * Fab.t_pos(Vector3(0.05, 0.03, 0.25), Vector3(-90, 90, 0)), Vector3(0.14, 0.06, 0.016), z, 22)
	voyant_console = _voyant(bouton_consulter, Vector3(0, 0.05, 0.0))
	bouton_consulter.sur_activer = func(_t): consulter()
	# Sélecteur à deux crans : une manette qui bascule d'un côté ou de l'autre.
	selecteur = _bouton("Selecteur", "Sélecteur", rp * Fab.t_pos(Vector3(0.06, 0.03, 0.47)), Vector3(0.12, 0.09, 0.14), Vector3(0, 0.03, 0))
	_piece(selecteur, z, Vector3(0.1, 0.012, 0.12), Vector3.ZERO, Fab.m_metal_brut())
	_manette = Node3D.new()
	_manette.name = "Manette"
	selecteur.add_child(_manette)
	Fab.cylindre(_manette, 0.009, 0.07, Vector3(0, 0.035, 0), Fab.materiau_nomme("chrome"), Vector3.ZERO, 8).layers = int(Archives.COUCHES[z])
	Fab.cylindre(_manette, 0.016, 0.02, Vector3(0, 0.075, 0), Fab.m_noir(), Vector3.ZERO, 10).layers = int(Archives.COUCHES[z])
	_manette.rotation_degrees.x = -28.0
	selecteur.fn_invite = func(_t): return "Sélecteur : %s" % ("AVANT" if phase_avant else "APRÈS")
	selecteur.sur_activer = func(_t): basculer_phase()


func _registre() -> void:
	var z := "consultation"
	# La plaque du registre : son texte dépend de l'état de la salle.
	plaque = _bouton("PlaqueRegistre", "Lire la plaque du registre", Fab.t_pos(Vector3(29.6, 1.55, 12.775), Vector3(0, 180, 0)), Vector3(0.6, 0.26, 0.03))
	_texte_plaque = Fab.texte(plaque, "", Vector3(0, 0, -0.012), 40, 0.0011, Vector3.ZERO, Color("#22241f"))
	_texte_plaque.name = "Texte"
	plaque.sur_activer = func(_t):
		var av := phase_appliquee_avant
		Jeu.ajouter_note("N33_" + ("avant" if av else "apres"), TITRE_N33 + (", état AVANT" if av else ", état APRÈS"), texte_plaque())
		Jeu.lire(TITRE_N33, texte_plaque())
	# Bac de sortie à droite du lutrin, et la touche RELEVER au-dessus.
	var bac := Vector3(28.95, 1.1, 12.72)
	archives._bloc(z, Vector3(0.26, 0.012, 0.14), bac, Fab.m_metal_brut())
	bouton_relever = _touche("BoutonRelever", "RELEVER", Fab.t_pos(Vector3(28.95, 1.36, 12.785), Vector3(0, 180, 0)), Vector3(0.16, 0.07, 0.016), z, 26)
	bouton_relever.sur_activer = func(_t): relever()
	var t := archives.papier("TR31", "Trace de consultation", Vector3(0.11, 0.002, 0.13), bac + Vector3(0, 0.008, 0), Vector3(0, 180, 0), TEXTE_TR31, TITRE_TR31, 16, null, true)
	t.ancre_secours = Fab.t_pos(bac + Vector3(0, 0.008, 0), Vector3(0, 180, 0))
	t.activer_objet(false)
	_montrer_phase(false)


func texte_plaque() -> String:
	return PLAQUE_AVANT if phase_appliquee_avant else PLAQUE_APRES


## La salle est-elle encore en train de changer d'état ?
func phase_en_transition() -> bool:
	return phase_appliquee_avant != phase_avant or _transition_en_cours()


func _transition_en_cours() -> bool:
	var liste: Array = archives.lampes.get("consultation", [])
	return not liste.is_empty() and Geste.animation_en_cours(liste[0])


func _ancre_console(k: int) -> Transform3D:
	return _repere_pupitre() * Fab.t_pos(Vector3(0.19, 0.03, -0.4 + k * 0.4), Vector3(0, 90, 0))


func inserer_console(k: int, o: Objet, avec_son: bool) -> void:
	if inseres[k] or Jeu.a("a3_consultation"):
		return
	inseres[k] = true
	var d: Objet = o if o != null else Jeu.objets.get(["R31", "C31"][k])
	if d != null and not d.consomme:
		d.consommer()
	(_visuels_console[k] as Node3D).visible = true
	if avec_son:
		Sons.jouer("sfx_papier" if k == 0 else "sfx_fusible", (logements[k] as Node3D).global_position, -4.0)
		if inseres[0] and inseres[1]:
			Jeu.dire("Le rapport et la bande sont en place. Appuie sur CONSULTER.", 3.5)
		else:
			Jeu.dire("%s en place. Il manque %s." % ["Rapport" if k == 0 else "Bande 04", "la bande 04" if k == 0 else "le rapport de comparaison"], 3.5)
	Jeu.demander_sauvegarde()


func retirer_console(k: int) -> void:
	if not inseres[k]:
		Jeu.dire("Logement %s. Il est vide." % ["rapport", "bande"][k], 2.5)
		return
	if Jeu.a("a3_consultation"):
		Jeu.dire("La consultation est ouverte : l'appareil garde le rapport et la bande.", 3.0)
		return
	inseres[k] = false
	(_visuels_console[k] as Node3D).visible = false
	Sons.jouer("sfx_clic", (logements[k] as Node3D).global_position, -4.0, 0.8)
	_rendre(Jeu.objets.get(["R31", "C31"][k]), _ancre_console(k))
	Jeu.dire("%s repris." % ["Rapport", "Bande 04"][k], 2.5)
	Jeu.demander_sauvegarde()


func consulter() -> void:
	if Jeu.a("a3_consultation"):
		Jeu.dire("La consultation est ouverte. Le sélecteur choisit l'état de la salle : APRÈS ou AVANT.", 4.0)
		return
	if not (inseres[0] and inseres[1]):
		Sons.jouer("sfx_erreur", bouton_consulter.global_position, -8.0)
		var manque := []
		if not inseres[0]:
			manque.append("le rapport de comparaison")
		if not inseres[1]:
			manque.append("la bande 04")
		Jeu.dire("L'appareil ne démarre pas. Il manque %s." % " et ".join(PackedStringArray(manque)), 4.0)
		return
	valider_consultation(true)


## Le rapport et la bande sont lus : l'appareil les garde, le sélecteur répond.
func valider_consultation(avec_son: bool) -> void:
	inseres = [true, true]
	Jeu.poser("a3_consultation")
	for id in ["R31", "C31"]:
		var o: Objet = Jeu.objets.get(id)
		if o != null and not o.consomme:
			o.consommer()
	for v in _visuels_console:
		(v as Node3D).visible = true
	voyant_console.material_override = EnigmesAile._mat_voyant("vert")
	if avec_son:
		Sons.jouer("sfx_allumage", bouton_consulter.global_position, -6.0)
		var duree := 5.0
		var flux := Sons.flux("voix_consultation")
		if flux != null:
			duree = flux.get_length()
			_hp_console.stream = flux
			_hp_console.play()
		Jeu.afficher_sous_titre(ANNONCE_CONSULTATION, duree)


func basculer_phase() -> void:
	if not Jeu.a("a3_consultation"):
		Sons.jouer("sfx_clic", selecteur.global_position, -8.0, 0.6)
		Jeu.dire("Le sélecteur ne répond pas : l'appareil n'a encore rien à consulter.", 3.5)
		return
	regler_phase(not phase_avant, true)


## La salle passe d'un état à l'autre : mêmes murs, mêmes meubles, autre lumière, autre plaque.
## La transition est douce (jamais d'éclair) ; seule la phase atteinte est sauvegardée.
func regler_phase(avant: bool, avec_animation: bool) -> void:
	phase_avant = avant
	_montrer_phase(avec_animation)
	if avec_animation:
		Sons.jouer("sfx_clic", selecteur.global_position, -2.0, 1.2 if avant else 0.9)
		Jeu.dire("Sélecteur sur %s." % ("AVANT : la salle telle qu'elle était" if avant else "APRÈS : la salle d'aujourd'hui"), 3.5)
	Jeu.demander_sauvegarde()


func _montrer_phase(avec_animation: bool) -> void:
	# La manette du sélecteur suit la main tout de suite ; la salle suit au creux de la transition.
	_manette.rotation_degrees.x = 28.0 if phase_avant else -28.0
	var liste: Array = archives.lampes.get("consultation", [])
	var lampe: OmniLight3D = null if liste.is_empty() else liste[0]
	# Option « sans clignotement » : la salle change d'un coup, sans baisse de lumière (v30).
	if lampe == null or not avec_animation or Jeu.reglages.get("sans_clignotement", false):
		if lampe != null:
			Geste.arreter_animation(lampe)
		_appliquer_phase(phase_avant)
		return
	# Un seul décor à la fois : la lumière baisse, plaque, accessoires et couleur changent
	# ensemble dans la pénombre, puis la lumière remonte. Une nouvelle demande pendant la
	# transition la reprend depuis la lumière du moment, vers la dernière phase demandée.
	var tw := Geste.animation(lampe)
	tw.tween_property(lampe, "light_energy", PENOMBRE, DUREE_PHASE * 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func(): _appliquer_phase(phase_avant, false))
	tw.tween_property(lampe, "light_energy", 1.05 if phase_avant else 0.75, DUREE_PHASE * 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Tout ce qui montre la phase change en même temps : plaque, lumière, accessoires.
func _appliquer_phase(avant: bool, avec_energie := true) -> void:
	phase_appliquee_avant = avant
	_texte_plaque.text = "L-04\nvalidation 2406\narmoire administrative" if avant else "L-04\ncode effacé\nconsulter la référence"
	var liste: Array = archives.lampes.get("consultation", [])
	if not liste.is_empty():
		var lampe: OmniLight3D = liste[0]
		lampe.light_color = LUMIERE_AVANT if avant else LUMIERE_APRES
		if avec_energie:
			lampe.light_energy = 1.05 if avant else 0.75
	if archives.extras != null:
		archives.extras.montrer_phase(avant)


func relever() -> void:
	if Jeu.a("a3_trace"):
		Jeu.dire("La trace de consultation a déjà été éditée.", 3.0)
		return
	if not Jeu.a("a3_consultation"):
		Sons.jouer("sfx_erreur", bouton_relever.global_position, -8.0)
		Jeu.dire("Rien à relever : aucune consultation n'est ouverte.", 3.5)
		return
	if phase_avant and phase_en_transition():
		Sons.jouer("sfx_erreur", bouton_relever.global_position, -8.0)
		Jeu.dire("Pas encore : la salle change d'état. Attends que la lumière revienne.", 3.5)
		return
	if not phase_avant or not phase_appliquee_avant:
		Sons.jouer("sfx_erreur", bouton_relever.global_position, -8.0)
		Jeu.dire("Rien à relever : dans cet état, le code de la plaque est effacé.", 4.0)
		return
	editer_trace(true)


## La trace TR31 sort dans le bac, à droite du lutrin.
func editer_trace(avec_son: bool) -> void:
	Jeu.poser("a3_trace")
	Jeu.ajouter_note("N33_avant", TITRE_N33 + ", état AVANT", PLAQUE_AVANT)
	var t: Objet = Jeu.objets.get("TR31")
	if t != null and not t.consomme and not t.deplace:
		t.activer_objet(true)
	if avec_son:
		Sons.jouer("sfx_imprimante", bouton_relever.global_position, -6.0)
		Jeu.dire("Trace de consultation éditée. Elle sort dans le bac.", 3.5)


# =========================================================================
# E23 : l'armoire de l'administration
# =========================================================================

func _armoire() -> void:
	var z := "administration"
	var arm := archives.armoire_admin
	# Porte de gauche : elle s'ouvre avec la trace et le code.
	porte_armoire = Bouton.new()
	porte_armoire.name = "PorteArmoire"
	porte_armoire.nom = "Armoire à accès contrôlé"
	porte_armoire.transform = arm * Fab.t_pos(Vector3(4.84, 0, 0.55))
	archives.add_child(porte_armoire)
	Fab.instance_modele(porte_armoire, "PorteArmoireNord").layers = int(Archives.COUCHES[z])
	porte_armoire.forme_boite(Vector3(0.02, 1.91, 0.545), Vector3(0, 0.975, 0.2725))
	porte_armoire.fn_invite = func(_t): return "Armoire (ouverte)" if Jeu.a("a3_armoire") else "Armoire à accès contrôlé (verrouillée)"
	porte_armoire.sur_activer = func(_t):
		if Jeu.a("a3_armoire"):
			return
		Sons.jouer("sfx_verrou", porte_armoire.global_position + Vector3(0, 1.0, 0), -8.0, 1.4)
		Jeu.dire("L'armoire est verrouillée. Son boîtier, sur le mur, demande une trace de consultation et un code.", 4.0)
	var badge := archives.objet("B31", "Badge SERVICE / NIVEAU -1", Vector3(0.086, 0.004, 0.054), Fab.simple("badge_fond", Color("#d9d3bf"), 0.5), arm * Vector3(5.1, 0.966, 0.82), Vector3(0, 15, 0), null, true)
	Fab.boite(badge, Vector3(0.086, 0.0012, 0.014), Vector3(0, 0.0022, -0.02), Fab.simple("badge_bande_rouge", Color("#8d2f28"), 0.5))
	Fab.texte(badge, "SERVICE\nNIVEAU -1", Vector3(0, 0.0032, 0.006), 22, 0.0005, Vector3(-90, 0, 0), Color("#1e1d1a"))
	badge.matiere = "plastique"
	badge.hauteur_choc = 1.4
	badge.mass = 0.05
	badge.ancre_secours = ANCRE_BADGE
	badge.activer_objet(false)
	# Boîtier sur le mur ouest, à droite de l'armoire : lecteur de trace, écran, clavier.
	var b := Fab.t_pos(Vector3(31.5, 1.25, 3.5), Vector3(0, 90, 0))
	archives._lot(z).boite(Vector3(0.3, 0.46, 0.03), b * Fab.t_pos(Vector3(0, 0, 0.015)), Fab.materiau_nomme("boitier"))
	Fab.collision(archives.monde, Vector3(0.03, 0.46, 0.3), Vector3(31.505, 1.25, 3.5))
	lecteur_armoire = _bouton("LecteurTrace", "Lecteur de trace", b * Fab.t_pos(Vector3(0, 0.16, 0.035)), Vector3(0.2, 0.07, 0.03))
	_piece(lecteur_armoire, z, Vector3(0.18, 0.05, 0.01), Vector3.ZERO, Fab.m_noir())
	Fab.texte(lecteur_armoire, "TRACE", Vector3(0, 0.045, 0.0), 20, 0.0007, Vector3.ZERO, Color("#e6e0cf"))
	_trace_visuelle = _piece(lecteur_armoire, z, Vector3(0.11, 0.035, 0.004), Vector3(0, 0.0, 0.008), Fab.m_papier())
	_trace_visuelle.visible = false
	lecteur_armoire.add_to_group("reception")
	lecteur_armoire.point_reception = Vector3(0, 0, 0.02)
	lecteur_armoire.fn_invite = func(tenu):
		if trace_inseree:
			return "Lecteur de trace : trace en place" + ("" if Jeu.a("a3_armoire") else " (reprendre)")
		if tenu != null and tenu.id_objet == "TR31":
			return "Insérer la trace de consultation"
		return "Lecteur de trace (vide)"
	lecteur_armoire.condition_recevoir = func(o): return o.id_objet == "TR31" and not trace_inseree and not Jeu.a("a3_armoire")
	lecteur_armoire.sur_recevoir = func(o): inserer_trace(o, true)
	lecteur_armoire.sur_activer = func(_t): retirer_trace()
	ecran_armoire = Fab.texte(archives, "", Vector3.ZERO, 34, 0.0007, Vector3.ZERO, Color("#7fe0a0"))
	ecran_armoire.transform = b * Fab.t_pos(Vector3(0, 0.085, 0.032))
	ecran_armoire.name = "EcranArmoire"
	voyant_armoire = _voyant(lecteur_armoire, Vector3(0.12, 0, 0.0))
	var etiquettes := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "EFF.", "0", "OK"]
	var valeurs := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "EFFACER", "0", "VALIDER"]
	for k in 12:
		var col := k % 3
		@warning_ignore("integer_division")
		var lig := k / 3
		var t := Bouton.new()
		t.name = "ToucheArmoire_%s" % etiquettes[k]
		t.nom = "Touche " + str(valeurs[k])
		t.transform = b * Fab.t_pos(Vector3(-0.06 + col * 0.06, 0.02 - lig * 0.052, 0.036))
		archives.add_child(t)
		var coul := Color("#8f8c80")
		if k == 9:
			coul = Color("#9c5a3c")
		elif k == 11:
			coul = Color("#4f7a50")
		_piece(t, z, Vector3(0.048, 0.042, 0.01), Vector3.ZERO, Fab.simple("touche_armoire_%d" % (0 if k < 9 or k == 10 else k), coul, 0.5, 0.2))
		Fab.texte(t, etiquettes[k], Vector3(0, 0, 0.0056), 34 if k < 9 or k == 10 else 22, 0.0006, Vector3.ZERO, Color("#151515"))
		t.forme_boite(Vector3(0.05, 0.044, 0.014))
		t.touche_poke = true
		t.add_to_group("touches")
		var valeur: String = valeurs[k]
		t.sur_activer = func(_tn): appuyer_touche(valeur, t)
		touches.append(t)
	Fab.texte(archives, "EFFACER = EFF.   VALIDER = OK", Vector3.ZERO, 16, 0.0006, Vector3.ZERO, Color("#a8a495")).transform = b * Fab.t_pos(Vector3(0, -0.215, 0.032))
	_montrer_armoire()


func _montrer_armoire() -> void:
	if ecran_armoire == null:
		return
	if Jeu.a("a3_armoire"):
		ecran_armoire.text = "OUVERT"
		voyant_armoire.material_override = EnigmesAile._mat_voyant("vert")
	elif not trace_inseree:
		ecran_armoire.text = "TRACE ?"
		voyant_armoire.material_override = EnigmesAile._mat_voyant("eteint")
	else:
		ecran_armoire.text = saisie.rpad(4, "_")
		voyant_armoire.material_override = EnigmesAile._mat_voyant("attente")
	_trace_visuelle.visible = trace_inseree


func _process(_delta: float) -> void:
	if _message_jusqua > 0.0 and Jeu.temps() > _message_jusqua:
		_message_jusqua = -1.0
		_montrer_armoire()


func inserer_trace(o: Objet, avec_son: bool) -> void:
	if trace_inseree or Jeu.a("a3_armoire"):
		return
	trace_inseree = true
	saisie = ""
	var t: Objet = o if o != null else Jeu.objets.get("TR31")
	if t != null and not t.consomme:
		t.consommer()
	_montrer_armoire()
	if avec_son:
		Sons.jouer("sfx_papier", lecteur_armoire.global_position)
		Jeu.dire("Trace acceptée. Le boîtier attend le code de validation.", 3.5)
	Jeu.demander_sauvegarde()


func retirer_trace() -> void:
	if not trace_inseree:
		Jeu.dire("Le lecteur de trace est vide.", 2.5)
		return
	if Jeu.a("a3_armoire"):
		Jeu.dire("L'armoire est ouverte : le lecteur garde la trace.", 3.0)
		return
	trace_inseree = false
	saisie = ""
	_montrer_armoire()
	Sons.jouer("sfx_papier", lecteur_armoire.global_position, -4.0)
	_rendre(Jeu.objets.get("TR31"), ANCRE_TRACE_REPRISE)
	Jeu.dire("Trace reprise.", 2.5)
	Jeu.demander_sauvegarde()


## Clavier de l'armoire : quatre chiffres, EFFACER, VALIDER. Un mauvais code ne bloque rien.
func appuyer_touche(valeur: String, t: Bouton) -> void:
	if t != null:
		Sons.jouer("sfx_touche", t.global_position, -4.0)
	if Jeu.a("a3_armoire"):
		return
	if not trace_inseree:
		ecran_armoire.text = "TRACE ?"
		_refus("Le clavier ne répond pas : le boîtier demande d'abord la trace de consultation.", "sfx_clic")
		return
	match valeur:
		"EFFACER":
			saisie = ""
		"VALIDER":
			if saisie == CODE:
				ouvrir_armoire(true)
				return
			Sons.jouer("sfx_erreur", lecteur_armoire.global_position)
			saisie = ""
			ecran_armoire.text = "REFUSÉ"
			_message_jusqua = Jeu.temps() + 1.6
			return
		_:
			if saisie.length() < 4:
				saisie += valeur
	_montrer_armoire()


func ouvrir_armoire(avec_animation: bool) -> void:
	Jeu.poser("a3_armoire")
	trace_inseree = true
	saisie = ""
	var t: Objet = Jeu.objets.get("TR31")
	if t != null and not t.consomme:
		t.consommer()
	var b: Objet = Jeu.objets.get("B31")
	if b != null and not b.consomme and not b.deplace:
		b.activer_objet(true)
	_montrer_armoire()
	var ferme: Transform3D = archives.armoire_admin * Fab.t_pos(Vector3(4.84, 0, 0.55))
	if not avec_animation:
		porte_armoire.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, -105.0, 0))
		armoire_degagee = true
		return
	Sons.jouer("sfx_succes", lecteur_armoire.global_position, -8.0)
	Sons.jouer("sfx_porte", porte_armoire.global_position + Vector3(0, 1.0, 0), 0.0, 1.6)
	Geste.animation(porte_armoire).tween_method(func(a: float):
		porte_armoire.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, a, 0))
		if a <= -60.0:
			armoire_degagee = true, 0.0, -105.0, 0.7).set_trans(Tween.TRANS_SINE)
	Jeu.dire("Code accepté. L'armoire s'ouvre.", 3.0)


# =========================================================================
# E24 : la porte « SERVICE — NIVEAU -1 »
# =========================================================================

func _porte_du_vestibule() -> void:
	var r := Archives.repere_porte("vestibule")
	lecteur_porte = _bouton("LecteurVestibule", "Lecteur de badge du niveau -1", r * Fab.t_pos(Vector3(-0.82, 1.2, Archives.E / 2 + 0.015)), Vector3(0.13, 0.18, 0.05), Vector3(0, 0, 0.01))
	_piece(lecteur_porte, "couloir", Vector3(0.11, 0.16, 0.03), Vector3.ZERO, Fab.materiau_nomme("boitier"))
	_piece(lecteur_porte, "couloir", Vector3(0.07, 0.05, 0.004), Vector3(0, -0.03, 0.017), Fab.materiau_nomme("ecran_fond"))
	voyant_porte = _voyant(lecteur_porte, Vector3(0, 0.05, 0.017))
	voyant_porte.material_override = EnigmesAile._mat_voyant("attente")
	lecteur_porte.add_to_group("reception")
	lecteur_porte.point_reception = Vector3(0, 0, 0.03)
	lecteur_porte.rayon_reception = 0.09
	lecteur_porte.fn_invite = func(tenu): return "Présenter le badge" if tenu != null and tenu.id_objet == "B31" else "Lecteur de badge du niveau -1"
	lecteur_porte.sur_activer = func(_t):
		if Jeu.a("a3_porte"):
			Jeu.dire("Accès autorisé : la porte du niveau -1 est ouverte.", 3.0)
		else:
			Jeu.dire("« Accès réservé. Présenter un badge de service. »", 3.5)
	lecteur_porte.condition_recevoir = func(o): return o.id_objet == "B31" and not Jeu.a("a3_porte")
	lecteur_porte.sur_recevoir = func(_o): ouvrir_porte(true)


## Le badge est accepté (il reste en main) : la porte du vestibule s'ouvre et reste ouverte.
func ouvrir_porte(avec_animation: bool) -> void:
	if Jeu.a("a3_porte") and archives.passage_vestibule:
		return
	Jeu.poser("a3_porte")
	voyant_porte.material_override = EnigmesAile._mat_voyant("vert")
	var v: Bouton = archives.vantaux["vestibule"]
	var bloc: CollisionShape3D = archives.bloqueurs["vestibule"]
	var ferme: Transform3D = Archives.repere_porte("vestibule") * Fab.t_pos(Vector3(-Archives.L_PORTE / 2, 0, -0.12))
	if not avec_animation:
		v.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, Archives.ANGLE_OUVERT, 0))
		archives.passage_vestibule = true
		bloc.set_deferred("disabled", true)
		return
	Sons.jouer("sfx_succes", lecteur_porte.global_position, -8.0)
	Sons.jouer("sfx_porte", v.global_position + Vector3(0.5, 1.0, 0), 4.0)
	create_tween().tween_method(func(a: float):
		v.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, a, 0))
		if a >= ANGLE_PASSAGE and not archives.passage_vestibule:
			archives.passage_vestibule = true
			bloc.set_deferred("disabled", true), 0.0, Archives.ANGLE_OUVERT, DUREE_PORTE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Jeu.dire("Badge accepté. La porte du niveau -1 s'ouvre.", 3.5)


# =========================================================================
# Meubles fermés
# =========================================================================

## Ce point est-il enfermé dans un meuble encore fermé (casier, tiroir de la salle audio,
## armoire) ? Rien ne se prend à travers, ni à la main, ni au rayon, ni à la souris.
func dans_meuble_ferme(p: Vector3) -> bool:
	for i in 3:
		if not casiers_degages[i]:
			var x: float = Archives.CASIERS_X[i]
			if absf(p.x - x) < 0.34 and p.z > 1.5 and p.z < 2.02 and p.y < 1.9:
				return true
	if tiroir_audio != null:
		var ouverture: float = (_tiroir_ferme.affine_inverse() * tiroir_audio.transform.origin).z
		if ouverture <= 0.06:
			var l: Vector3 = tiroir_audio.to_local(p)
			if absf(l.x) < 0.25 and l.y > -0.07 and l.y < 0.10 and l.z > -0.49 and l.z < 0.0:
				return true
	if not armoire_degagee:
		var c: Vector3 = archives.armoire_admin.affine_inverse() * p
		if c.x > 4.85 and c.x < 5.45 and c.z > 0.55 and c.z < 1.1 and c.y < 1.95:
			return true
	return false


# =========================================================================
# Sauvegarde et reprise
# =========================================================================

## Ce que les drapeaux ne disent pas : ce qui est posé ou glissé quelque part sans être validé,
## les casiers et le tiroir ouverts, l'état choisi au sélecteur. Le code en cours de saisie
## n'est pas gardé : le clavier repart vide.
func etat_pieces() -> Dictionary:
	return {
		"ticket_insere": ticket_insere,
		"casiers": [bool(casiers_ouverts[0]), bool(casiers_ouverts[1]), bool(casiers_ouverts[2])],
		"supports": [str(supports[0]), str(supports[1]), str(supports[2])],
		"tiroir_audio": tiroir_audio_ouvert,
		"lecteur_audio": cassette_au_lecteur,
		"lecteur_rapport": bool(inseres[0]),
		"lecteur_bande": bool(inseres[1]),
		"phase": "AVANT" if phase_avant else "APRES",
		"trace_inseree": trace_inseree,
	}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	for cle in ["ticket_insere", "tiroir_audio", "lecteur_audio", "lecteur_rapport", "lecteur_bande", "trace_inseree"]:
		if d.has(cle) and typeof(d[cle]) != TYPE_BOOL:
			return false
	if d.has("casiers"):
		var c = d["casiers"]
		if typeof(c) != TYPE_ARRAY or c.size() != 3:
			return false
		for x in c:
			if typeof(x) != TYPE_BOOL:
				return false
	if d.has("supports"):
		var s = d["supports"]
		if typeof(s) != TYPE_ARRAY or s.size() != 3:
			return false
		var vus := []
		for x in s:
			if typeof(x) != TYPE_STRING:
				return false
			if x == "":
				continue
			if not DOSSIERS.has(x) or vus.has(x):
				return false
			vus.append(x)
	if d.has("phase") and (typeof(d["phase"]) != TYPE_STRING or not ["APRES", "AVANT"].has(d["phase"])):
		return false
	return true


## Remet les énigmes dans l'état de la partie relue (sans animation ni son). Un état incohérent
## est ramené à l'état cohérent juste avant : rien n'est jamais perdu ni en double.
func restaurer_etat() -> void:
	for id in Jeu.etats_objets:
		if Jeu.objets.has(id):
			(Jeu.objets[id] as Objet).restaurer(Jeu.etats_objets[id])
	var pieces: Dictionary = Jeu.etats_pieces
	# E17, E18
	ticket_insere = (bool(pieces.get("ticket_insere", false)) and Jeu.a("a3_ticket")) or Jeu.a("a3_catalogue")
	if Jeu.a("a3_catalogue"):
		valider_catalogue(false)
	_montrer_catalogue()
	# E19
	var ouverts: Array = pieces.get("casiers", [false, false, false])
	for i in 3:
		var pris: bool = Jeu.a("a3_d3%d" % (i + 1))
		if Jeu.a("a3_catalogue") and (bool(ouverts[i]) or pris or Jeu.a("a3_comparaison")):
			ouvrir_casier(i, false)
	# E20
	supports = ["", "", ""]
	var s: Array = pieces.get("supports", ["", "", ""])
	for k in 3:
		var id := str(s[k])
		if DOSSIERS.has(id) and not supports.has(id) and Jeu.a("a3_catalogue"):
			supports[k] = id
	if Jeu.a("a3_comparaison"):
		valider_comparaison(false)
	_montrer_supports()
	# E21
	if pieces.get("tiroir_audio", false):
		ouvrir_tiroir_audio(true, false)
	elif Jeu.a("a3_cassette"):
		_contenu_tiroir(true)
	# E22
	inseres = [bool(pieces.get("lecteur_rapport", false)) and Jeu.a("a3_comparaison"), bool(pieces.get("lecteur_bande", false)) and Jeu.a("a3_bande_lue")]
	# La cassette n'est dans le lecteur de la salle audio que si elle a été prise (v30).
	cassette_au_lecteur = bool(pieces.get("lecteur_audio", false)) and Jeu.a("a3_cassette") and not inseres[1] and not Jeu.a("a3_consultation")
	_cassette_lecteur.visible = cassette_au_lecteur
	if Jeu.a("a3_consultation"):
		valider_consultation(false)
	for k in 2:
		(_visuels_console[k] as Node3D).visible = inseres[k]
	phase_avant = Jeu.a("a3_consultation") and str(pieces.get("phase", "APRES")) == "AVANT"
	_montrer_phase(false)
	if Jeu.a("a3_trace"):
		editer_trace(false)
	# E23
	trace_inseree = (bool(pieces.get("trace_inseree", false)) and Jeu.a("a3_trace")) or Jeu.a("a3_armoire")
	if Jeu.a("a3_armoire"):
		ouvrir_armoire(false)
	_montrer_armoire()
	# E24
	if Jeu.a("a3_porte"):
		ouvrir_porte(false)
	_reparer_objets()


## Les documents suivent les étapes franchies : ni perdus, ni en double.
func _reparer_objets() -> void:
	var utilises := {
		"T31": ticket_insere,
		"D31": supports.has("D31"), "D32": supports.has("D32"), "D33": supports.has("D33"),
		"R31": bool(inseres[0]),
		"C31": cassette_au_lecteur or bool(inseres[1]),
		"TR31": trace_inseree,
		# Le badge sert sans disparaître.
		"B31": false,
	}
	# Ce qui n'existe pas encore : le rapport avant la comparaison, la trace avant RELEVER,
	# le badge avant l'ouverture de l'armoire.
	var existe := {"R31": Jeu.a("a3_comparaison"), "TR31": Jeu.a("a3_trace"), "B31": Jeu.a("a3_armoire")}
	# Un dossier n'existe pour le joueur qu'une fois son casier ouvert (v30 : un fichier abîmé
	# ne le fait pas apparaître avant le catalogue).
	for i in 3:
		existe[DOSSIERS[i]] = Jeu.a("a3_catalogue") and (bool(casiers_ouverts[i]) or supports.has(DOSSIERS[i]))
	for id in utilises:
		var o: Objet = Jeu.objets.get(id)
		if o == null:
			continue
		if utilises[id]:
			if not o.consomme:
				o.consommer()
		elif o.consomme:
			_rendre(o, o.ancre_secours)
		if existe.has(id) and not existe[id] and not o.consomme:
			o.activer_objet(false)
	# Un objet déjà pris en main reste accessible, où qu'il ait été laissé.
	for id in utilises:
		var o2: Objet = Jeu.objets.get(id)
		if o2 != null and Objet.DRAPEAUX_PRISE.has(id) and Jeu.a(Objet.DRAPEAUX_PRISE[id]) and not o2.consomme and not o2.actif:
			o2.activer_objet(true)
