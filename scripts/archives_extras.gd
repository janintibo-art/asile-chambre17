class_name ExtrasArchives
extends Node3D
## Les à-côtés des archives interdites (v28) : rien ici n'est nécessaire pour finir le chapitre.
##   Preuves : P31 registre de rectification (réception), P32 négatif et tirage du portrait A17
##             (salle des dossiers, il faut lire les deux), P33 note interne (administration),
##             P34 plan de transfert (salle audio).
##   Gags :    G31 photocopieur (administration), G32 machine à écrire (salle audio),
##             G33 chaise qui grince (administration), G34 tiroir de trombones (réception).
##   Décor :   les deux états de la salle de consultation, APRÈS (aujourd'hui) et AVANT (la
##             référence). Seuls des accessoires et la lumière changent : mêmes murs, mêmes
##             collisions. Le passage se fait dans la pénombre, sans éclair.
## Aucun texte ne nomme le directeur ni l'auteur de la bande.

const TITRE_P31 := "Registre de rectification"
const TEXTE_P31 := "Trois noms pour un seul matricule. Correction demandée sans signature. L'original ne doit plus être consultable en secteur B."
const TITRE_N35 := "Négatif (salle des dossiers)"
const TEXTE_N35 := "Portrait A17. Référence du négatif : N-17."
const TITRE_N36 := "Tirage (salle des dossiers)"
const TEXTE_N36 := "Portrait A17. Les dates ont été retouchées."
const TITRE_P32 := "Négatif et tirage du portrait A17"
const TEXTE_P32 := "Même négatif, plusieurs dates de tirage incompatibles."
const TITRE_P33 := "Note interne"
const TEXTE_P33 := "À compter de ce jour, les demandes d'identification du sujet 17 sont redirigées vers le niveau inférieur. Ne pas transmettre de nom par téléphone."
const TITRE_P34 := "Plan de transfert"
const TEXTE_P34 := "Archives → niveau -1. Dossiers originaux uniquement. Accès réservé."

const MAX_COPIES := 3
const MOTS := ["TOUT", "VA", "BIEN.", "TOUT", "VA", "BIEN.", "TOUT", "VA"]

var archives: Archives
var registre: Bouton
var negatif: Bouton
var tirage: Bouton
var note_interne: Bouton
var plan: Bouton
# Gags
var photocopieur: Bouton
var copies := 0
var _feuilles: Array = []
var _fin_copie := -10.0
var machine: Bouton
var mots := 0
var _texte_machine: Label3D
var chaise: Bouton
var _fin_chaise := -10.0
var tiroir_trombones: Bouton
var tiroir_trombones_ouvert := false
var _tiroir_ferme := Transform3D.IDENTITY
var _sons_gags: Array = []
# Salle de consultation
var _accessoires_apres: Array = []
var _accessoires_avant: Array = []
var _trotteuse: Node3D
var _t := 0.0


func _init(a: Archives = null) -> void:
	archives = a


func construire() -> void:
	_preuves()
	_photocopieur()
	_machine_a_ecrire()
	_chaise()
	_trombones()
	_consultation()
	if not Jeu.carnet_change.is_connected(_comparer_portraits):
		Jeu.carnet_change.connect(_comparer_portraits)


# =========================================================================
# Aides de fabrication
# =========================================================================

func _b(parent: Node3D, taille: Vector3, pos: Vector3, mat: Material, zone: String, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := Fab.boite(parent, taille, pos, mat, rot)
	mi.layers = int(Archives.COUCHES[zone])
	return mi


func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3, centre := Vector3.ZERO) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	archives.add_child(b)
	b.forme_boite(taille, centre)
	return b


## Son d'un gag : son jeton est gardé pour pouvoir le couper au moment de la fin.
func _son_gag(nom: String, position: Vector3, volume := 0.0, hauteur := 1.0) -> void:
	var j := Sons.jouer(nom, position, volume, hauteur)
	# On ne garde que les jetons des sons qui passent encore (v30) : rien ne s'accumule.
	_sons_gags = _sons_gags.filter(func(x): return Sons.en_cours(x))
	if j > 0:
		_sons_gags.append(j)


## La fin du chapitre commence : les sons des gags se taisent.
func arreter_tout() -> void:
	for j in _sons_gags:
		Sons.arreter(j)
	_sons_gags = []


## Silhouette sans visage (tête et épaules) : le portrait A17 n'est celui de personne.
func _silhouette(parent: Node3D, zone: String, h: float, mat: Material, z: float) -> void:
	_b(parent, Vector3(h * 0.3, h * 0.36, 0.002), Vector3(0, h * 0.14, z), mat, zone)
	_b(parent, Vector3(h * 0.62, h * 0.3, 0.002), Vector3(0, -h * 0.2, z), mat, zone)


# =========================================================================
# Preuves P31 à P34
# =========================================================================

func _preuves() -> void:
	# P31 : le registre de rectification, sur le comptoir de la réception.
	registre = _bouton("RegistreRectification", "Lire le registre de rectification", Fab.t_pos(Vector3(24.5, 0.777, 3.6)), Vector3(0.32, 0.04, 0.24))
	_b(registre, Vector3(0.3, 0.03, 0.22), Vector3.ZERO, Fab.simple("registre_cuir", Color("#4a2f26"), 0.8), "reception")
	_b(registre, Vector3(0.2, 0.002, 0.07), Vector3(0, 0.016, 0), Fab.simple("etiquette", Color("#e3dcc5"), 0.9), "reception")
	Fab.texte(registre, "REGISTRE DE\nRECTIFICATION", Vector3(0, 0.0175, 0), 30, 0.0007, Vector3(-90, 0, 0), Color("#7a2b22"))
	registre.sur_activer = func(_t):
		Jeu.ajouter_note("P31", TITRE_P31, TEXTE_P31)
		Jeu.lire(TITRE_P31, TEXTE_P31)
	# P32 : le négatif, épinglé au rayonnage ouest de la salle des dossiers, et le tirage, en face.
	negatif = _bouton("NegatifA17", "Regarder le négatif", Fab.t_pos(Vector3(27.2, 1.3, 4.9), Vector3(0, 90, 0)), Vector3(0.18, 0.2, 0.03))
	_b(negatif, Vector3(0.13, 0.17, 0.004), Vector3.ZERO, Fab.simple("negatif", Color("#1c1a18"), 0.4), "dossiers")
	_silhouette(negatif, "dossiers", 0.15, Fab.simple("negatif_clair", Color("#c9c2ad"), 0.6), 0.003)
	Fab.texte(negatif, "N-17", Vector3(0, -0.068, 0.004), 22, 0.0006, Vector3.ZERO, Color("#c9c2ad"))
	negatif.sur_activer = func(_t):
		Jeu.ajouter_note("N35", TITRE_N35, TEXTE_N35)
		Jeu.lire(TITRE_N35, TEXTE_N35)
	tirage = _bouton("TirageA17", "Regarder le tirage", Fab.t_pos(Vector3(30.885, 1.3, 4.9), Vector3(0, -90, 0)), Vector3(0.18, 0.2, 0.03))
	_b(tirage, Vector3(0.13, 0.17, 0.004), Vector3.ZERO, Fab.simple("tirage", Color("#cfc7b2"), 0.7), "dossiers")
	_silhouette(tirage, "dossiers", 0.15, Fab.simple("tirage_sombre", Color("#3a362f"), 0.8), 0.003)
	Fab.texte(tirage, "A17", Vector3(0, -0.068, 0.004), 22, 0.0006, Vector3.ZERO, Color("#3a362f"))
	tirage.sur_activer = func(_t):
		Jeu.ajouter_note("N36", TITRE_N36, TEXTE_N36)
		Jeu.lire(TITRE_N36, TEXTE_N36)
	# P33 : la note interne, sur le bureau de l'administration.
	note_interne = _bouton("NoteInterne", "Lire la note interne", Fab.t_pos(Vector3(33.75, 0.765, 3.72), Vector3(0, -8, 0)), Vector3(0.17, 0.02, 0.23))
	_b(note_interne, Vector3(0.15, 0.002, 0.21), Vector3.ZERO, Fab.m_papier(), "administration")
	Fab.texte(note_interne, "NOTE INTERNE", Vector3(0, 0.0015, -0.07), 22, 0.0006, Vector3(-90, 0, 0), Color("#7a2b22"))
	Fab.texte(note_interne, "Les demandes d'identification\ndu sujet 17 sont redirigées\nvers le niveau inférieur.", Vector3(0, 0.0015, 0.02), 14, 0.0006, Vector3(-90, 0, 0))
	note_interne.sur_activer = func(_t):
		Jeu.ajouter_note("P33", TITRE_P33, TEXTE_P33)
		Jeu.lire(TITRE_P33, TEXTE_P33)
	# P34 : le plan de transfert, punaisé au mur ouest de la salle audio. Un schéma très simple :
	# deux cases et une flèche vers le bas, rien d'autre.
	plan = _bouton("PlanTransfert", "Lire le plan de transfert", Fab.t_pos(Vector3(22.415, 1.5, 11.6), Vector3(0, 90, 0)), Vector3(0.44, 0.32, 0.03))
	_b(plan, Vector3(0.42, 0.3, 0.004), Vector3.ZERO, Fab.m_papier(), "audio")
	Fab.texte(plan, "PLAN DE TRANSFERT", Vector3(0, 0.115, 0.003), 26, 0.0007)
	var encre := Fab.simple("encre_relief", Color("#23221e"), 0.6)
	_b(plan, Vector3(0.14, 0.06, 0.001), Vector3(-0.1, 0.03, 0.003), Fab.simple("case_plan", Color("#d8d2bf"), 0.9), "audio")
	_b(plan, Vector3(0.14, 0.06, 0.001), Vector3(0.1, -0.07, 0.003), Fab.simple("case_plan_rouge", Color("#c9a39b"), 0.9), "audio")
	_b(plan, Vector3(0.2, 0.004, 0.001), Vector3(0.0, 0.03, 0.0035), encre, "audio")
	_b(plan, Vector3(0.004, 0.07, 0.001), Vector3(0.1, -0.005, 0.0035), encre, "audio")
	Fab.texte(plan, "ARCHIVES", Vector3(-0.1, 0.03, 0.0045), 18, 0.0007)
	Fab.texte(plan, "NIVEAU -1", Vector3(0.1, -0.07, 0.0045), 18, 0.0007, Vector3.ZERO, Color("#7a2b22"))
	Fab.texte(plan, "Dossiers originaux uniquement. Accès réservé.", Vector3(0, -0.125, 0.003), 16, 0.0007)
	plan.sur_activer = func(_t):
		Jeu.ajouter_note("P34", TITRE_P34, TEXTE_P34)
		Jeu.lire(TITRE_P34, TEXTE_P34)


## Le négatif et le tirage lus tous les deux : la preuve P32 s'écrit toute seule dans le carnet.
func _comparer_portraits() -> void:
	if Jeu.chapitre != 3 or Jeu.a_note("P32"):
		return
	if Jeu.a_note("N35") and Jeu.a_note("N36"):
		Jeu.ajouter_note("P32", TITRE_P32, TEXTE_P32)
		Jeu.dire("Un seul négatif, mais des tirages datés de plusieurs années différentes.", 4.5)


# =========================================================================
# Gags G31 à G34
# =========================================================================

func _photocopieur() -> void:
	var z := "administration"
	# Bac de sortie, côté pièce : les copies s'y empilent (trois au plus).
	archives._bloc(z, Vector3(0.24, 0.012, 0.32), Vector3(35.03, 0.5, 2.4), Fab.simple("bac_imprimante", Color("#5c5a50"), 0.8))
	photocopieur = _bouton("Photocopieur", "COPIER", Fab.t_pos(Vector3(35.142, 0.82, 2.66), Vector3(0, -90, 0)), Vector3(0.15, 0.08, 0.03))
	_b(photocopieur, Vector3(0.13, 0.06, 0.016), Vector3.ZERO, Fab.simple("bouton_marche", Color("#cfc8b1"), 0.5), z)
	Fab.texte(photocopieur, "COPIER", Vector3(0, 0, 0.009), 26, 0.0007)
	photocopieur.fn_invite = func(_t): return "Photocopieur : COPIER"
	photocopieur.sur_activer = func(_t): copier(true)
	for k in MAX_COPIES:
		var f := _b(archives, Vector3(0.2, 0.002, 0.28), Vector3(35.03, 0.508 + k * 0.003, 2.4), Fab.simple("copie_noire", Color("#121212"), 0.9), z, Vector3(0, 4.0 * k - 4.0, 0))
		f.name = "Copie%d" % (k + 1)
		f.visible = false
		_feuilles.append(f)


func _montrer_copies() -> void:
	for k in MAX_COPIES:
		(_feuilles[k] as Node3D).visible = k < copies


## G31 : la machine fait beaucoup de bruit et sort une feuille entièrement noire.
func copier(avec_son: bool) -> void:
	if archives.chapitre_fini or Jeu.temps() < _fin_copie:
		return
	_fin_copie = Jeu.temps() + 3.0
	Jeu.noter_betise("photocopie")
	if copies >= MAX_COPIES:
		if avec_son:
			_son_gag("sfx_erreur", photocopieur.global_position, -8.0)
			Jeu.dire("Le photocopieur clignote : plus d'encre. Il a tout mis sur les trois premières feuilles.", 4.0)
		return
	copies += 1
	_montrer_copies()
	if avec_son:
		_son_gag("sfx_imprimante", photocopieur.global_position, -4.0, 1.15)
		Jeu.dire("Le photocopieur sort une feuille entièrement noire. La copie est conforme à l'original : il n'y avait rien sur la vitre.", 5.0)
	Jeu.demander_sauvegarde()


func _machine_a_ecrire() -> void:
	machine = _bouton("MachineAEcrire", "Machine à écrire", Fab.t_pos(Vector3(24.5, 0.83, 12.4)), Vector3(0.38, 0.14, 0.34))
	machine.fn_invite = func(_t): return "Taper à la machine"
	machine.sur_activer = func(_t): taper(true)
	_texte_machine = Fab.texte(archives, "", Vector3(24.5, 0.99, 12.546), 26, 0.0007, Vector3(12, 180, 0))
	_texte_machine.name = "TexteMachine"
	_texte_machine.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texte_machine.width = 0.2 / 0.0007


func _montrer_machine() -> void:
	_texte_machine.text = " ".join(PackedStringArray(MOTS.slice(0, mots)))


## G32 : quoi que l'on tape, la machine écrit la même chose.
func taper(avec_son: bool) -> void:
	if archives.chapitre_fini:
		return
	Jeu.noter_betise("machine")
	if mots >= MOTS.size():
		if avec_son:
			_son_gag("sfx_clic", machine.global_position, -6.0, 0.7)
			Jeu.dire("Le ruban est sec. La feuille dit déjà tout ce que la machine avait à dire.", 4.0)
		return
	mots += 1
	_montrer_machine()
	if avec_son:
		_son_gag("sfx_touche", machine.global_position, 0.0, 0.8)
		if mots == 3:
			Jeu.dire("Tu n'as pas tapé ça. La machine, si.", 3.5)
	Jeu.demander_sauvegarde()


func _chaise() -> void:
	chaise = _bouton("ChaiseAdministration", "Chaise pivotante", Fab.t_pos(Vector3(33.6, 0.45, 2.7), Vector3(0, 170, 0)), Vector3(0.44, 0.9, 0.44), Vector3(0, 0, 0))
	Fab.instance_modele(chaise, "Chaise").layers = int(Archives.COUCHES["administration"])
	chaise.fn_invite = func(_t): return "Faire tourner la chaise"
	chaise.sur_activer = func(_t): tourner_chaise(true)


## G33 : la chaise fait un quart de tour en grinçant, lentement (rien ne tourne autour du joueur).
func tourner_chaise(avec_son: bool) -> void:
	if archives.chapitre_fini or Jeu.temps() < _fin_chaise:
		return
	_fin_chaise = Jeu.temps() + 1.6
	var premiere := Jeu.noter_betise("chaise")
	if not avec_son:
		chaise.rotation_degrees.y += 90.0
		return
	_son_gag("sfx_porte", chaise.global_position, -6.0, 2.3)
	Geste.animation(chaise).tween_property(chaise, "rotation_degrees:y", chaise.rotation_degrees.y + 90.0, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if premiere:
		Jeu.dire("La chaise grince si fort que tout l'étage doit être au courant.", 4.0)


func _trombones() -> void:
	var z := "reception"
	_tiroir_ferme = archives.meuble_reception * Fab.t_pos(Vector3(1.765, 0.655, 1.15))
	tiroir_trombones = Bouton.new()
	tiroir_trombones.name = "TiroirTrombones"
	tiroir_trombones.nom = "Tiroir"
	tiroir_trombones.transform = _tiroir_ferme
	archives.add_child(tiroir_trombones)
	Fab.instance_modele(tiroir_trombones, "Tiroir").layers = int(Archives.COUCHES[z])
	tiroir_trombones.forme_boite(Vector3(0.53, 0.15, 0.03), Vector3(0, 0, 0))
	tiroir_trombones.forme_boite(Vector3(0.5, 0.01, 0.48), Vector3(0, -0.06, -0.24))
	tiroir_trombones.fn_invite = func(_t): return "Fermer le tiroir" if tiroir_trombones_ouvert else "Ouvrir le tiroir"
	tiroir_trombones.sur_activer = func(_t): ouvrir_trombones(not tiroir_trombones_ouvert, true)
	# Un tas de trombones : des petits fils de métal en tous sens (un seul maillage).
	var lot := Fab.Lot.new()
	var metal := Fab.materiau_nomme("chrome")
	for k in 46:
		var x := -0.2 + 0.4 * fposmod(k * 0.6180339, 1.0)
		var zz := -0.42 + 0.36 * fposmod(k * 0.3819660, 1.0)
		var y := -0.05 + 0.012 * fposmod(k * 0.7548776, 1.0)
		lot.boite(Vector3(0.03, 0.0015, 0.008), Fab.t_pos(Vector3(x, y, zz), Vector3(0, k * 37.0, 6.0 * (k % 3) - 6.0)), metal)
	lot.valider(tiroir_trombones, "Trombones", int(Archives.COUCHES[z]))


## G34 : un tiroir plein de trombones, et rien d'autre.
func ouvrir_trombones(ouvert: bool, avec_son: bool) -> void:
	tiroir_trombones_ouvert = ouvert
	var cible := _tiroir_ferme * Fab.t_pos(Vector3(0, 0, 0.28 if ouvert else 0.0))
	if not avec_son:
		tiroir_trombones.transform = cible
	else:
		_son_gag("sfx_tiroir", tiroir_trombones.global_position)
		Geste.animation(tiroir_trombones).tween_property(tiroir_trombones, "transform", cible, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if ouvert and not archives.chapitre_fini and Jeu.noter_betise("trombones") and avec_son:
		_son_gag("sfx_cle", tiroir_trombones.global_position, -6.0, 1.6)
		Jeu.dire("Des centaines de trombones. Tous dépliés, un par un, par quelqu'un qui avait le temps.", 4.5)
	Jeu.demander_sauvegarde()


# =========================================================================
# Salle de consultation : les accessoires de l'état APRÈS et de l'état AVANT
# =========================================================================

func _accessoire(avant: bool, nom: String) -> Node3D:
	var n := Node3D.new()
	n.name = ("Avant_" if avant else "Apres_") + nom
	archives.add_child(n)
	(_accessoires_avant if avant else _accessoires_apres).append(n)
	return n


func _aiguille(parent: Node3D, longueur: float, largeur: float, degres: float, mat: Material) -> Node3D:
	var pivot := Node3D.new()
	parent.add_child(pivot)
	pivot.rotation_degrees.z = -degres
	_b(pivot, Vector3(largeur, longueur, 0.003), Vector3(0, longueur / 2 - 0.01, 0), mat, "consultation")
	return pivot


func _consultation() -> void:
	var z := "consultation"
	var noir := Fab.simple("encre_relief", Color("#23221e"), 0.6)
	# --- Portrait du mur est (cadre fixe, dans archives.gd) ---
	var toile := Fab.t_pos(Vector3(31.775, 1.6, 10.6), Vector3(0, -90, 0))
	var p0 := _accessoire(false, "Portrait")
	p0.transform = toile
	_b(p0, Vector3(0.36, 0.5, 0.004), Vector3.ZERO, Fab.simple("portrait_abime", Color("#4a463d"), 0.95), z)
	# Lacéré : trois entailles claires en travers.
	for k in 3:
		_b(p0, Vector3(0.3, 0.008, 0.002), Vector3(0.0, 0.12 - k * 0.1, 0.003), Fab.simple("toile_dechiree", Color("#8d8674"), 0.95), z, Vector3(0, 0, 24.0 - k * 9.0))
	var p1 := _accessoire(true, "Portrait")
	p1.transform = toile
	_b(p1, Vector3(0.36, 0.5, 0.004), Vector3.ZERO, Fab.simple("portrait_intact", Color("#b9ae93"), 0.85), z)
	_silhouette(p1, z, 0.42, Fab.simple("tirage_sombre", Color("#3a362f"), 0.8), 0.003)
	Fab.texte(p1, "A17", Vector3(0.13, -0.22, 0.004), 20, 0.0007, Vector3.ZERO, Color("#3a362f"))
	# --- Horloge du mur est (cadran fixe) : arrêtée et fêlée APRÈS, en marche AVANT ---
	var cadran := Fab.t_pos(Vector3(31.762, 2.05, 11.8), Vector3(0, -90, 0))
	var h0 := _accessoire(false, "Horloge")
	h0.transform = cadran
	_aiguille(h0, 0.08, 0.012, 98.5, noir)
	_aiguille(h0, 0.125, 0.008, 102.0, noir)
	_b(h0, Vector3(0.26, 0.004, 0.002), Vector3(0.01, 0.02, 0.002), Fab.simple("felure", Color("#6f6a5c"), 0.6), z, Vector3(0, 0, 38))
	var h1 := _accessoire(true, "Horloge")
	h1.transform = cadran
	_aiguille(h1, 0.08, 0.012, 95.0, noir)
	_aiguille(h1, 0.125, 0.008, 60.0, noir)
	_trotteuse = _aiguille(h1, 0.13, 0.004, 0.0, Fab.simple("trotteuse", Color("#8d2f28"), 0.6))
	_trotteuse.name = "Trotteuse"
	# --- Registre du lutrin : noirci APRÈS, ouvert et lisible AVANT ---
	var lutrin := Fab.t_pos(Vector3(29.6, 1.06, 12.52), Vector3(-18, 0, 0))
	var r0 := _accessoire(false, "Registre")
	r0.transform = lutrin
	_b(r0, Vector3(0.5, 0.03, 0.36), Vector3.ZERO, Fab.simple("registre_noirci", Color("#26221d"), 0.95), z)
	var r1 := _accessoire(true, "Registre")
	r1.transform = lutrin
	_b(r1, Vector3(0.5, 0.03, 0.36), Vector3.ZERO, Fab.simple("registre_cuir", Color("#4a2f26"), 0.8), z)
	_b(r1, Vector3(0.23, 0.004, 0.33), Vector3(-0.12, 0.016, 0), Fab.m_papier(), z)
	_b(r1, Vector3(0.23, 0.004, 0.33), Vector3(0.12, 0.016, 0), Fab.m_papier(), z)
	Fab.texte(r1, "REGISTRE L\ncote 04", Vector3(-0.12, 0.0185, 0), 26, 0.0007, Vector3(-90, 180, 0))
	Fab.texte(r1, "validation\n2406", Vector3(0.12, 0.0185, 0), 30, 0.0007, Vector3(-90, 180, 0), Color("#7a2b22"))
	# --- Mur ouest, au-dessus de l'appareil : un planning AVANT, sa trace plus claire APRÈS ---
	var mur := Fab.t_pos(Vector3(27.475, 1.45, 11.75), Vector3(0, 90, 0))
	var m0 := _accessoire(false, "Planning")
	m0.transform = mur
	_b(m0, Vector3(0.6, 0.44, 0.002), Vector3.ZERO, Fab.simple("trace_mur", Color("#a9b3a6"), 0.95), z)
	var m1 := _accessoire(true, "Planning")
	m1.transform = mur
	_b(m1, Vector3(0.6, 0.44, 0.004), Vector3.ZERO, Fab.m_papier(), z)
	Fab.texte(m1, "PLANNING DES CONSULTATIONS", Vector3(0, 0.17, 0.003), 24, 0.0008)
	for k in 4:
		_b(m1, Vector3(0.52, 0.003, 0.001), Vector3(0, 0.1 - k * 0.07, 0.003), noir, z)
	Fab.texte(m1, "17  —  L-04  —  référence", Vector3(0, 0.065, 0.003), 18, 0.0008, Vector3.ZERO, Color("#7a2b22"))
	montrer_phase(false)


## Montre les accessoires d'un état et cache ceux de l'autre (appelé dans la pénombre).
func montrer_phase(avant: bool) -> void:
	for n in _accessoires_apres:
		(n as Node3D).visible = not avant
	for n in _accessoires_avant:
		(n as Node3D).visible = avant


func _process(delta: float) -> void:
	# La trotteuse n'avance que dans l'état AVANT, par petits crans (une fois par seconde).
	if _trotteuse == null or not _trotteuse.is_visible_in_tree():
		return
	_t += delta
	_trotteuse.rotation_degrees.z = -6.0 * floorf(_t)


# =========================================================================
# Sauvegarde et reprise
# =========================================================================

func etat_pieces() -> Dictionary:
	return {"copies": copies, "mots": mots, "tiroir_trombones": tiroir_trombones_ouvert}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	for regle in [["copies", MAX_COPIES], ["mots", MOTS.size()]]:
		if d.has(regle[0]):
			var x = d[regle[0]]
			if not Jeu._nombre_fini(x) or float(x) != floorf(float(x)) or int(x) < 0 or int(x) > int(regle[1]):
				return false
	if d.has("tiroir_trombones") and typeof(d["tiroir_trombones"]) != TYPE_BOOL:
		return false
	return true


func restaurer_etat() -> void:
	var pieces: Dictionary = Jeu.etats_pieces
	copies = clampi(int(pieces.get("copies", 0)), 0, MAX_COPIES)
	_montrer_copies()
	mots = clampi(int(pieces.get("mots", 0)), 0, MOTS.size())
	_montrer_machine()
	if pieces.get("tiroir_trombones", false):
		tiroir_trombones_ouvert = true
		tiroir_trombones.transform = _tiroir_ferme * Fab.t_pos(Vector3(0, 0, 0.28))
	montrer_phase(archives.enigmes != null and archives.enigmes.phase_appliquee_avant)
