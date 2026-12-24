class_name ExtrasSousSol
extends Node
## Chapitre 4 : ce qui est facultatif dans le sous-sol (v44, audit n°9 GA10). Rien de tout cela
## ne bloque ni ne débloque une énigme, ni ne déclenche de rencontre. Tout est dans des lieux sûrs.
##
##   P41  journal des transferts (réserve, mur nord)      G41  manomètre « très probablement
##   P42  fiche de comportement du D-41 (maintenance)           normal » (pompes, mur nord)
##   P43  rapport d'interruption 03:17 (chaufferie)       G42  tampon MAINTENANCE REPORTÉE
##   P44  note sur la limite du Gardien (couloir sûr,           (maintenance, établi), 3 marques
##        devant la barrière)                              G43  distributeur de gants (entrée),
##                                                              3 gants au plus
## Personne n'est nommé : les signatures restent illisibles ou absentes.

const TITRE_P41 := "Journal des transferts originaux"
const TEXTE_P41 := "« Originaux des dossiers 17 transférés au laboratoire L-04 à 03:17. Copies laissées aux archives : aucune. Visa : illisible. »"
const TITRE_P42 := "Fiche de comportement D-41"
const TEXTE_P42 := "« Sujet expérimental D-41 (présence). Attiré par le mouvement. Ne franchit jamais le sol peint en vert. Consigne : rester au refuge et attendre qu'il se calme. »"
const TITRE_P43 := "Rapport d'interruption 03:17"
const TEXTE_P43 := "« Coupure générale à 03:17. Pompes arrêtées, confinement sur batterie. Remise en service manuelle obligatoire depuis la salle des pompes. Cause : non renseignée. »"
const TITRE_P44 := "Note sur la limite du Gardien"
const TEXTE_P44 := "« G-41 reste fixé à son socle. Il ne voit pas le renfoncement peint en vert du monte-charge. Le contournement se fait depuis le pupitre. Ne jamais le provoquer. »"
const MAX_TAMPONS := 3
const MAX_GANTS := 3
const MANOMETRE := ["L'aiguille tremble, puis revient sur « TRÈS PROBABLEMENT NORMAL ».",
	"Le cadran a une seule graduation : « TRÈS PROBABLEMENT NORMAL ».",
	"Tapoter n'y change rien : tout est très probablement normal."]
const GANTS := ["Un gant à six doigts. Taille unique.", "Un gant gauche, « pour main droite ».",
	"Une moufle « de précision »."]
## Où sont posés les extras (pour les tests et les captures).
const POS_P41 := Vector3(8.8, 1.45, 8.13)
const POS_P42 := Vector3(5.3, 1.45, 3.87)
const POS_P43 := Vector3(15.3, 1.45, 3.87)
const POS_P44 := Vector3(15.2, 1.45, 4.13)
const POS_MANOMETRE := Vector3(10.6, 1.5, 8.14)
const POS_TAMPON := Vector3(7.4, 0.95, 0.5)
const POS_GANTS := Vector3(1.0, 1.3, 7.86)

var sous_sol: SousSol
var journal: Bouton
var fiche_d41: Bouton
var rapport: Bouton
var note_gardien: Bouton
var manometre: Bouton
var _aiguille: Node3D
var _manometre_n := 0
var tampon: Bouton
var tampons := 0
var _marques: Array = []
var distributeur: Bouton
var gants := 0
var _gants: Array = []
var _fin_gag := -10.0
var _sons_gags: Array = []


func _init(s: SousSol = null) -> void:
	sous_sol = s


func construire() -> void:
	journal = _document("JournalTransferts", "Lire le journal des transferts", "reserve", POS_P41, 0.0,
		"TRANSFERTS\nORIGINAUX", "P41", TITRE_P41, TEXTE_P41)
	fiche_d41 = _document("FicheD41", "Lire la fiche épinglée", "maintenance", POS_P42, 180.0,
		"FICHE D-41", "P42", TITRE_P42, TEXTE_P42)
	rapport = _document("RapportInterruption", "Lire le rapport d'interruption", "chaufferie", POS_P43, 180.0,
		"RAPPORT\n03:17", "P43", TITRE_P43, TEXTE_P43)
	note_gardien = _document("NoteGardien", "Lire la note affichée", "couloir_sur", POS_P44, 0.0,
		"NOTE\nG-41", "P44", TITRE_P44, TEXTE_P44)
	_manometre()
	_tampon()
	_distributeur()


func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	sous_sol.add_child(b)
	b.forme_boite(taille)
	return b


func _b(parent: Node3D, taille: Vector3, pos: Vector3, mat: Material, zone: String, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := Fab.boite(parent, taille, pos, mat, rot)
	mi.layers = int(SousSol.COUCHES[zone]) | 1
	return mi


func _t(parent: Node3D, texte: String, pos: Vector3, taille: int, zone: String, couleur := Color("#22241f"), rot := Vector3.ZERO) -> Label3D:
	var l := Fab.texte(parent, texte, pos, taille, 0.0007, rot, couleur)
	l.layers = int(SousSol.COUCHES[zone]) | 1
	return l


func _son_gag(nom: String, position: Vector3, volume := 0.0, hauteur := 1.0) -> void:
	var j := Sons.jouer(nom, position, volume, hauteur)
	_sons_gags = _sons_gags.filter(func(x): return Sons.en_cours(x))
	if j > 0:
		_sons_gags.append(j)


func arreter_tout() -> void:
	for j in _sons_gags:
		Sons.arreter(j)
	_sons_gags = []


# =========================================================================
# Preuves P41 à P44 : une feuille au mur, lue une fois pour la compter
# =========================================================================

func _document(nom_noeud: String, invite: String, zone: String, pos: Vector3, angle: float,
		en_tete: String, id: String, titre: String, texte: String) -> Bouton:
	var b := _bouton(nom_noeud, invite, Fab.t_pos(pos, Vector3(0, angle, 0)), Vector3(0.26, 0.34, 0.04))
	_b(b, Vector3(0.24, 0.32, 0.012), Vector3.ZERO, Fab.simple("porte_document", Color("#5a4a36"), 0.8), zone)
	_b(b, Vector3(0.21, 0.28, 0.003), Vector3(0, -0.01, 0.008), Fab.m_papier(), zone)
	_b(b, Vector3(0.08, 0.025, 0.01), Vector3(0, 0.145, 0.01), Fab.m_metal_brut(), zone)
	_t(b, en_tete, Vector3(0, 0.07, 0.011), 22, zone)
	for k in 5:
		_b(b, Vector3(0.15, 0.006, 0.001), Vector3(0, -0.02 - k * 0.03, 0.0102), Fab.simple("lignes_texte", Color("#6a665c"), 0.9), zone)
	b.sur_activer = func(_t2): lire(id, titre, texte, true)
	return b


func lire(id: String, titre: String, texte: String, avec_lecture: bool) -> void:
	if Jeu.chapitre != 4:
		return
	Jeu.ajouter_note(id, titre, texte)
	if avec_lecture:
		Jeu.lire(titre, texte)


# =========================================================================
# Bêtises G41 à G43
# =========================================================================

func _manometre() -> void:
	var z := "pompes"
	manometre = _bouton("Manometre", "Manomètre", Fab.t_pos(POS_MANOMETRE), Vector3(0.24, 0.24, 0.08))
	var cadran := Fab.cylindre(manometre, 0.1, 0.05, Vector3.ZERO, Fab.m_metal_brut(), Vector3(90, 0, 0), 20)
	cadran.layers = int(SousSol.COUCHES[z]) | 1
	var face := Fab.cylindre(manometre, 0.088, 0.004, Vector3(0, 0, 0.026), Fab.simple("cadran", Color("#e9e2cf"), 0.6), Vector3(90, 0, 0), 20)
	face.layers = int(SousSol.COUCHES[z]) | 1
	_t(manometre, "TRÈS PROBABLEMENT\nNORMAL", Vector3(0, -0.035, 0.03), 18, z, Color("#2f5a3a"))
	_aiguille = Node3D.new()
	_aiguille.position = Vector3(0, 0, 0.031)
	manometre.add_child(_aiguille)
	_b(_aiguille, Vector3(0.006, 0.07, 0.002), Vector3(0, 0.035, 0), Fab.simple("aiguille", Color("#8d2f28"), 0.5), z)
	_b(manometre, Vector3(0.03, 0.12, 0.03), Vector3(0, -0.16, -0.01), Fab.m_metal_brut(), z)
	manometre.fn_invite = func(_t2): return "Tapoter le manomètre"
	manometre.sur_activer = func(_t2): tapoter(true)


## G41 : l'aiguille tremble et revient toujours au même endroit.
func tapoter(avec_son: bool) -> void:
	if sous_sol.chapitre_fini or Jeu.temps() < _fin_gag:
		return
	_fin_gag = Jeu.temps() + 0.8
	Jeu.noter_betise("manometre")
	var texte: String = MANOMETRE[_manometre_n % MANOMETRE.size()]
	_manometre_n += 1
	if avec_son:
		_son_gag("sfx_cliquetis_tuyau", manometre.global_position, -10.0, 1.4)
		Jeu.dire(texte, 3.0)
		if not bool(Jeu.reglages.get("sans_clignotement", false)) and is_inside_tree():
			var tw := create_tween()
			tw.tween_property(_aiguille, "rotation:z", -0.5, 0.12)
			tw.tween_property(_aiguille, "rotation:z", 0.3, 0.15)
			tw.tween_property(_aiguille, "rotation:z", 0.0, 0.3)


func _tampon() -> void:
	var z := "maintenance"
	var feuille := _b(sous_sol, Vector3(0.21, 0.002, 0.28), POS_TAMPON + Vector3(-0.18, -0.048, 0.02), Fab.m_papier(), z, Vector3(0, 5, 0))
	feuille.name = "FeuilleIntervention"
	_t(feuille, "DEMANDE D'INTERVENTION\nPOMPES — URGENT", Vector3(0, 0.0015, -0.09), 16, z, Color("#22241f"), Vector3(-90, 0, 0))
	for k in MAX_TAMPONS:
		var l := _t(feuille, "MAINTENANCE\nREPORTÉE", Vector3(0.01 * k, 0.0016 + k * 0.0001, -0.01 + k * 0.045), 18, z, Color("#3a4f8d"), Vector3(-90, 10.0 * k - 12.0, 0))
		l.visible = false
		_marques.append(l)
	tampon = _bouton("TamponMaintenance", "Tampon MAINTENANCE REPORTÉE", Fab.t_pos(POS_TAMPON), Vector3(0.08, 0.1, 0.08))
	_b(tampon, Vector3(0.06, 0.04, 0.05), Vector3(0, -0.02, 0), Fab.simple("tampon_bois", Color("#6b4a2e"), 0.8), z)
	_b(tampon, Vector3(0.03, 0.05, 0.03), Vector3(0, 0.02, 0), Fab.simple("tampon_manche", Color("#2a2c27"), 0.6), z)
	tampon.fn_invite = func(_t2): return "Tamponner la demande d'intervention"
	tampon.sur_activer = func(_t2): tamponner(true)


## G42 : l'urgence est reportée, encore et encore (3 marques au plus).
func tamponner(avec_son: bool) -> void:
	if sous_sol.chapitre_fini or Jeu.temps() < _fin_gag:
		return
	_fin_gag = Jeu.temps() + 0.8
	Jeu.noter_betise("tampon")
	if tampons >= MAX_TAMPONS:
		if avec_son:
			Jeu.dire("La demande ne peut plus être reportée : il n'y a plus de place.", 3.5)
		return
	tampons += 1
	_montrer_tampons()
	if avec_son:
		_son_gag("sfx_tampon", tampon.global_position, -2.0)
		Jeu.dire("« MAINTENANCE REPORTÉE. » Une fois de plus.", 3.0)
	Jeu.demander_sauvegarde()


func _montrer_tampons() -> void:
	for k in MAX_TAMPONS:
		(_marques[k] as Node3D).visible = k < tampons


func _distributeur() -> void:
	var z := "entree"
	distributeur = _bouton("DistributeurGants", "Distributeur de gants", Fab.t_pos(POS_GANTS, Vector3(0, 180, 0)), Vector3(0.28, 0.22, 0.14))
	_b(distributeur, Vector3(0.26, 0.2, 0.12), Vector3.ZERO, Fab.simple("distributeur_gants", Color("#c9c2a6"), 0.6), z)
	_b(distributeur, Vector3(0.14, 0.02, 0.02), Vector3(0, -0.07, 0.062), Fab.m_noir(), z)
	_t(distributeur, "GANTS\nTAILLE UNIQUE", Vector3(0, 0.04, 0.061), 18, z)
	# Bac sous le distributeur : les gants sortis y restent.
	var bac := _b(sous_sol, Vector3(0.36, 0.06, 0.2), POS_GANTS + Vector3(0, -0.4, -0.08), Fab.m_metal_brut(), z)
	bac.name = "BacGants"
	var couleurs := [Color("#d8c27a"), Color("#7aa0c9"), Color("#c97a7a")]
	for k in MAX_GANTS:
		var g := _b(sous_sol, Vector3(0.09, 0.025, 0.14), POS_GANTS + Vector3(-0.1 + k * 0.1, -0.355 + k * 0.004, -0.08), Fab.simple("gant_%d" % k, couleurs[k], 0.9), z, Vector3(0, 20.0 * k - 20.0, 0))
		g.visible = false
		_gants.append(g)
	distributeur.fn_invite = func(_t2): return "Prendre une paire de gants"
	distributeur.sur_activer = func(_t2): distribuer(true)


## G43 : chaque gant est absurde à sa façon (3 au plus, ils restent dans le bac).
func distribuer(avec_son: bool) -> void:
	if sous_sol.chapitre_fini or Jeu.temps() < _fin_gag:
		return
	_fin_gag = Jeu.temps() + 0.8
	Jeu.noter_betise("gants")
	if gants >= MAX_GANTS:
		if avec_son:
			Jeu.dire("Le distributeur est vide. Ce n'était peut-être pas plus mal.", 3.5)
		return
	if avec_son:
		_son_gag("sfx_distributeur", distributeur.global_position, -4.0)
		Jeu.dire(GANTS[gants], 3.0)
	gants += 1
	_montrer_gants()
	Jeu.demander_sauvegarde()


func _montrer_gants() -> void:
	for k in MAX_GANTS:
		(_gants[k] as Node3D).visible = k < gants


# =========================================================================
# Sauvegarde
# =========================================================================

func etat_pieces() -> Dictionary:
	return {"tampons_maintenance": tampons, "gants": gants}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	for regle in [["tampons_maintenance", MAX_TAMPONS], ["gants", MAX_GANTS]]:
		if d.has(regle[0]):
			var x = d[regle[0]]
			if not Jeu._nombre_fini(x) or float(x) != floorf(float(x)) or int(x) < 0 or int(x) > int(regle[1]):
				return false
	return true


func restaurer_etat() -> void:
	var pieces: Dictionary = Jeu.etats_pieces if pieces_valides(Jeu.etats_pieces) else {}
	tampons = clampi(int(pieces.get("tampons_maintenance", 0)), 0, MAX_TAMPONS)
	_montrer_tampons()
	gants = clampi(int(pieces.get("gants", 0)), 0, MAX_GANTS)
	_montrer_gants()
