class_name ExtrasCour
extends Node
## Chapitre 7 : ce qui est facultatif dans la cour (v53). Rien de tout cela ne bloque ni ne
## débloque une énigme, ni ne déclenche de rencontre ; rien n'est consommé.
##
##   P71  plan du réseau extérieur (porche)            GAG71  fontaine sèche (parvis)
##   P72  deux étiquettes botaniques, lues toutes      GAG72  arrosoir vide (serre), un grincement
##        les deux (serre)                             GAG73  radio météo (relais)
##   P73  journal de maintenance (établi)              GAG74  panneau retournable (allée sud),
##   P74  registre des rondes (refuge)                        état gardé

const TITRE_P71 := "Plan du réseau extérieur"
const TEXTE_P71 := "« Réseau de sites 02, 04, 11 et 17 : une cour de service par site, le même plan pour chacune. Aucun nom de patient. »"
const TITRE_ETIQUETTE_A := "Étiquette botanique (table nord)"
const TEXTE_ETIQUETTE_A := "« Lierre commun. Planté pour le site 17. Arrosage : selon protocole. »"
const TITRE_ETIQUETTE_B := "Étiquette botanique (table sud)"
const TEXTE_ETIQUETTE_B := "« Lierre commun. Planté pour le site 04. Arrosage : selon protocole. »"
const TITRE_P72 := "La même serre ailleurs"
const TEXTE_P72 := "« Deux étiquettes, même plante, même date, deux sites : la serre a été plantée en série. »"
const TITRE_P73 := "Journal de maintenance"
const TEXTE_P73 := "« Pompe d'arrosage P-7 : arrêtée. Les machines d'entretien poursuivent leurs rondes ; personne n'a pensé à les prévenir. »"
const TITRE_P74 := "Registre des rondes"
const TEXTE_P74 := "« Rondes D-71 et G-71 : horaires inchangés depuis la fermeture. Dernier passage humain : non renseigné. »"
const FONTAINE := "Eau en cours de validation administrative."
const METEO := "Radio : « Météo locale sous réserve de conformité. »"
const PANNEAU_FACE := "NE PAS NOURRIR\nLES MACHINES"
const PANNEAU_DOS := "Elles ont déjà mangé\nle budget."
const POS_PANNEAU := Vector3(99.0, 0, 28.3)

var cour: CourSilence
var boutons: Dictionary = {}
var panneau_retourne := false
var _plaque_panneau: Node3D
var _fin_gag := -10.0
var _grince := false
var _sons_gags: Array = []
var _tween_panneau: Tween


func _init(c: CourSilence = null) -> void:
	cour = c


func construire() -> void:
	_preuves()
	_fontaine()
	_arrosoir()
	_meteo()
	_panneau()


func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	cour.add_child(b)
	b.forme_boite(taille)
	b.fn_invite = func(_t): return nom
	boutons[nom_noeud] = b
	return b


func _son_gag(nom: String, position: Vector3, volume := 0.0, hauteur := 1.0) -> void:
	if not cour.is_inside_tree():
		return
	var j := Sons.jouer(nom, position, volume, hauteur)
	_sons_gags = _sons_gags.filter(func(x): return Sons.en_cours(x))
	if j > 0:
		_sons_gags.append(j)


func couper_sons() -> void:
	for j in _sons_gags:
		Sons.arreter(j)
	_sons_gags = []


func arreter_tout() -> void:
	couper_sons()
	if _tween_panneau != null and _tween_panneau.is_valid():
		_tween_panneau.kill()


## Un gag : jamais après la fin, une réponse à la fois.
func _gag_permis() -> bool:
	# v56 (C7-78) : pendant une voix, aucun gag (ni son ni sous-titre par-dessus).
	if cour.chapitre_fini or Jeu.temps() < _fin_gag or cour.voix_en_cours():
		return false
	_fin_gag = Jeu.temps() + 0.8
	return true


# =========================================================================
# Preuves P71 à P74 (une seule entrée chacune)
# =========================================================================

func _feuille(parent: Node3D, taille: Vector2, texte: String) -> void:
	Fab.boite(parent, Vector3(taille.x, 0.003, taille.y), Vector3.ZERO, Fab.m_papier())
	Fab.texte(parent, texte, Vector3(0, 0.003, 0), 20, 0.0006, Vector3(-90, 0, 0), Color("#22241f"))


func _preuves() -> void:
	# P71 : au mur sud du porche, face au nord.
	var t71 := Fab.t_pos(Vector3(74.5, 1.5, 12.87), Vector3(0, 180, 0))
	var b71 := _bouton("PlanReseau", "Lire le plan du réseau", t71, Vector3(0.62, 0.46, 0.05))
	Fab.boite(b71, Vector3(0.6, 0.44, 0.012), Vector3.ZERO, Fab.simple("plan_reseau", Color("#d9dccd"), 0.9))
	Fab.texte(b71, "RÉSEAU EXTÉRIEUR\n02 · 04 · 11 · 17", Vector3(0, 0, 0.008), 30, 0.0009, Vector3.ZERO, Color("#22241f"))
	b71.sur_activer = func(_t): lire_preuve("P71", TITRE_P71, TEXTE_P71)
	# P72 : deux étiquettes sur les tables de la serre.
	var ea := _bouton("EtiquetteA", "Lire l'étiquette botanique", Fab.t_pos(Vector3(92.4, 0.86, -5.0), Vector3(0, 20, 0)), Vector3(0.16, 0.05, 0.12))
	_feuille(ea, Vector2(0.12, 0.08), "LIERRE\nSITE 17")
	ea.sur_activer = func(_t): lire_etiquette(0)
	var eb := _bouton("EtiquetteB", "Lire l'étiquette botanique", Fab.t_pos(Vector3(93.6, 0.86, -2.4), Vector3(0, -15, 0)), Vector3(0.16, 0.05, 0.12))
	_feuille(eb, Vector2(0.12, 0.08), "LIERRE\nSITE 04")
	eb.sur_activer = func(_t): lire_etiquette(1)
	# P73 : journal sur l'établi de la maintenance.
	var j := _bouton("JournalMaintenance", "Lire le journal de maintenance", Fab.t_pos(Vector3(95.1, 0.91, 35.45), Vector3(0, 8, 0)), Vector3(0.26, 0.05, 0.34))
	_feuille(j, Vector2(0.21, 0.29), "JOURNAL\nPOMPE P-7")
	j.sur_activer = func(_t): lire_preuve("P73", TITRE_P73, TEXTE_P73)
	# P74 : registre au mur sud du refuge, face au nord (sur le sol vert).
	var t74 := Fab.t_pos(Vector3(113.2, 1.25, 16.93), Vector3(0, 180, 0))
	var r := _bouton("RegistreRondes", "Lire le registre des rondes", t74, Vector3(0.42, 0.5, 0.05))
	Fab.boite(r, Vector3(0.4, 0.48, 0.012), Vector3.ZERO, Fab.m_papier())
	Fab.texte(r, "REGISTRE\nDES RONDES\nD-71 · G-71", Vector3(0, 0, 0.008), 26, 0.0008, Vector3.ZERO, Color("#22241f"))
	r.sur_activer = func(_t): lire_preuve("P74", TITRE_P74, TEXTE_P74)


func lire_preuve(id: String, titre: String, texte: String) -> void:
	Jeu.ajouter_note(id, titre, texte)
	Jeu.lire(titre, texte)


## P72 s'écrit quand les deux étiquettes ont été lues (ordre libre).
func lire_etiquette(k: int) -> void:
	var id := "N7P_etiquette_a" if k == 0 else "N7P_etiquette_b"
	var titre := TITRE_ETIQUETTE_A if k == 0 else TITRE_ETIQUETTE_B
	var texte := TEXTE_ETIQUETTE_A if k == 0 else TEXTE_ETIQUETTE_B
	Jeu.ajouter_note(id, titre, texte)
	Jeu.lire(titre, texte)
	if Jeu.chapitre == 7 and not Jeu.a_note("P72") and Jeu.a_note("N7P_etiquette_a") and Jeu.a_note("N7P_etiquette_b"):
		Jeu.ajouter_note("P72", TITRE_P72, TEXTE_P72)
		Jeu.dire("Deux étiquettes identiques pour deux sites : la serre a été plantée en série.", 4.0)


# =========================================================================
# Bêtises GAG71 à GAG74 (comptées une seule fois chacune)
# =========================================================================

func _fontaine() -> void:
	var b := _bouton("Fontaine", "Boire à la fontaine", Fab.t_pos(Vector3(97.0, 1.25, 14.5)), Vector3(1.0, 0.4, 1.0))
	b.sur_activer = func(_t): fontaine(true)


func fontaine(avec_son: bool) -> void:
	if not _gag_permis():
		return
	Jeu.noter_betise("fontaine")
	if avec_son:
		_son_gag("sfx_cliquetis_tuyau", Vector3(97.0, 1.0, 14.5), -8.0)
		Jeu.dire(FONTAINE, 3.5)


func _arrosoir() -> void:
	var b := _bouton("Arrosoir", "Arroser les plantes", Fab.t_pos(Vector3(96.6, 0.98, -2.4), Vector3(0, 30, 0)), Vector3(0.36, 0.28, 0.2))
	var vert := Fab.simple("arrosoir", Color("#5e7d64"), 0.6, 0.3)
	Fab.cylindre(b, 0.09, 0.22, Vector3.ZERO, vert, Vector3.ZERO, 12)
	Fab.boite(b, Vector3(0.2, 0.025, 0.025), Vector3(0.15, 0.06, 0), vert, Vector3(0, 0, 30))
	Fab.boite(b, Vector3(0.02, 0.1, 0.02), Vector3(-0.1, 0.05, 0), vert)
	b.sur_activer = func(_t): arroser(true)


## GAG72 : l'arrosoir grince une fois, sans une goutte (une seule mention au carnet).
func arroser(avec_son: bool) -> void:
	if not _gag_permis():
		return
	Jeu.noter_betise("arrosoir")
	if avec_son:
		if not _grince:
			_son_gag("sfx_porte", (boutons["Arrosoir"] as Node3D).global_position, -10.0, 1.8)
		_grince = true
		Jeu.dire("L'arrosoir grince. Pas une goutte.", 3.0)


func _meteo() -> void:
	var b := _bouton("RadioMeteo", "Demander la météo", Fab.t_pos(Vector3(106.2, 0.92, 37.0), Vector3(0, 180, 0)), Vector3(0.3, 0.2, 0.18))
	Fab.boite(b, Vector3(0.26, 0.16, 0.14), Vector3.ZERO, Fab.simple("radio_meteo", Color("#6b5e4b"), 0.6))
	Fab.texte(b, "MÉTÉO", Vector3(0, 0, 0.071), 24, 0.0008, Vector3.ZERO, Color("#e9e2cf"))
	b.sur_activer = func(_t): meteo(true)


func meteo(avec_son: bool) -> void:
	if not _gag_permis():
		return
	_fin_gag = Jeu.temps() + 4.0
	Jeu.noter_betise("meteo")
	if avec_son:
		_son_gag("sfx_gresillement", (boutons["RadioMeteo"] as Node3D).global_position, -12.0)
		Jeu.afficher_sous_titre(METEO, 4.0)


func _panneau() -> void:
	var z := "allee_sud"
	cour._bloc(z, Vector3(0.08, 1.2, 0.08), POS_PANNEAU + Vector3(0, 0.6, 0), Fab.simple("lampadaire", Color("#2f3331"), 0.5, 0.6))
	var b := _bouton("PanneauMachines", "Retourner le panneau", Fab.t_pos(POS_PANNEAU + Vector3(0, 1.45, 0), Vector3(0, 180, 0)), Vector3(0.74, 0.46, 0.1))
	_plaque_panneau = Node3D.new()
	_plaque_panneau.name = "Plaque"
	b.add_child(_plaque_panneau)
	Fab.boite(_plaque_panneau, Vector3(0.7, 0.42, 0.02), Vector3.ZERO, Fab.simple("panneau_machines", Color("#e6e2d4"), 0.8))
	Fab.texte(_plaque_panneau, PANNEAU_FACE, Vector3(0, 0, 0.012), 32, 0.0009, Vector3.ZERO, Color("#8d2f28"))
	Fab.texte(_plaque_panneau, PANNEAU_DOS, Vector3(0, 0, -0.012), 30, 0.0009, Vector3(0, 180, 0), Color("#22241f"))
	b.sur_activer = func(_t): retourner(true)


## GAG74 : le panneau se retourne (et revient) ; la bêtise compte la première fois qu'on lit le dos.
func retourner(avec_son: bool) -> void:
	if not _gag_permis():
		return
	panneau_retourne = not panneau_retourne
	if panneau_retourne:
		Jeu.noter_betise("panneau")
	var cible := PI if panneau_retourne else 0.0
	if avec_son and cour.is_inside_tree():
		_son_gag("sfx_cadre", _plaque_panneau.global_position, -8.0)
		if _tween_panneau != null and _tween_panneau.is_valid():
			_tween_panneau.kill()
		_tween_panneau = create_tween()
		_tween_panneau.tween_property(_plaque_panneau, "rotation:y", cible, 0.4).set_trans(Tween.TRANS_SINE)
		Jeu.dire("Au dos : « Elles ont déjà mangé le budget. »" if panneau_retourne else "« NE PAS NOURRIR LES MACHINES. »", 3.0)
	else:
		_plaque_panneau.rotation.y = cible
	Jeu.demander_sauvegarde()


# =========================================================================
# Sauvegarde
# =========================================================================

func etat_pieces() -> Dictionary:
	return {"panneau": panneau_retourne}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	return not d.has("panneau") or typeof(d["panneau"]) == TYPE_BOOL


func restaurer_etat() -> void:
	var pieces: Dictionary = Jeu.etats_pieces if typeof(Jeu.etats_pieces) == TYPE_DICTIONARY and pieces_valides(Jeu.etats_pieces) else {}
	panneau_retourne = bool(pieces.get("panneau", false))
	_plaque_panneau.rotation.y = PI if panneau_retourne else 0.0
