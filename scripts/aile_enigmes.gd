class_name EnigmesAile
extends Node3D
## Les énigmes de l'aile abandonnée (v22), E09 à E16 :
##   E09  chambre 16 : la clé K21 dans le tiroir de la table de nuit ;
##   E10  poste : la clé ouvre le casier 2, où se trouve le badge SERVICE B (B21) ;
##   E11  sanitaires : la fiche donne triangle, cercle, carré ; chambre 18 : les trois molettes
##        de la boîte de maintenance, puis le loquet, donnent le badge MAINTENANCE (B22) ;
##   E12  le badge MAINTENANCE ouvre le local technique ;
##   E13  local technique : trois modules dans le tableau (cercle éclairage, triangle standard,
##        carré archives), puis MARCHE : le courant revient ;
##   E14  poste : le cordon C21 relie POSTE et ARCHIVES sur le standard, puis LIAISON ;
##   E15  le badge SERVICE B ouvre la grille des archives ;
##   E16  franchir le seuil des archives termine le chapitre (dans aile.gd).
## Deux pistes se mènent dans l'ordre que l'on veut : le badge de service (E09, E10) et le
## courant (E11 à E13). Rien ne se perd : une clé ou un module ne disparaît que lorsqu'il a servi.
## Les formes sont en relief et toujours nommées (rien ne dépend d'une couleur).
## Le tableau et ses modules sont imaginaires : aucun geste d'électricien réel.

const FORMES := ["triangle", "cercle", "carré"]
## Combinaison de la boîte (fiche des sanitaires) et position de départ des molettes.
const COMBINAISON := [0, 1, 2]
const CADRANS_DEPART := [1, 2, 0]
## Logements du tableau, de gauche à droite : forme, nom, module attendu.
const LOGEMENTS := [[1, "ÉCLAIRAGE", "M21"], [0, "STANDARD", "M22"], [2, "ARCHIVES", "M23"]]
## Prises du standard, de gauche à droite ; seules POSTE et ARCHIVES servent.
const PRISES := ["POSTE", "DIRECTION", "BLOC C", "ARCHIVES"]
const PRISES_UTILES := [0, 3]
const BADGES := ["B21", "B22"]
const MODULES := ["M21", "M22", "M23"]

const TITRE_N21 := "Bac de retour des clés"
const TEXTE_N21 := "Remettre les clés des casiers au poste après le service. Clé P : casier n°2. Ne pas la laisser dans la serrure."
const TITRE_N22 := "Note du casier 2"
const TEXTE_N22 := "Badge SERVICE B. Accès archives : présenter le badge après rétablissement du courant et validation de la liaison au standard."
const TITRE_N23 := "Fiche d'intervention (sanitaires)"
const TEXTE_N23 := "Boîte de maintenance temporairement entreposée chambre 18. Combinaison de la fermeture : TRIANGLE — CERCLE — CARRÉ. Remettre les molettes en place après intervention."
const TITRE_N24 := "Lecteur du local technique"
const TEXTE_N24 := "Accès maintenance. Batterie de secours active. Présenter le badge."
const TITRE_N25 := "Schéma du tableau (local technique)"
const TEXTE_N25 := "MODULES DU SECTEUR B. CERCLE : ÉCLAIRAGE / TRIANGLE : STANDARD / CARRÉ : ARCHIVES. Placer chaque module dans son logement repéré, puis valider MARCHE."
const TITRE_N26 := "Consigne du standard"
const TEXTE_N26 := "Après remise en service du secteur, relier POSTE et ARCHIVES par le cordon marqué C21. Appuyer sur LIAISON. Ne pas utiliser les prises hors service."
const ANNONCE_LIAISON := "Standard : « Liaison archives établie. Identification du personnel requise. »"

## Longueur du cordon C21 : un bout branché, l'autre ne s'éloigne pas plus (v29).
const LONGUEUR_CORDON := 2.5
const SEGMENTS_CORDON := 10
const DUREE_COURANT := 3.0
const DUREE_GRILLE := 3.0
## Accès au contenu d'un meuble selon l'angle réel de sa porte ou de son couvercle (v30) :
## dégagé à partir de 60°, de nouveau fermé en dessous de 50° (pas de clignotement entre les deux).
const ANGLE_DEGAGE := -60.0
const ANGLE_REFERME := -50.0
## Le cordon tiré trop loin ne se débranche que s'il le reste un instant (pas sur un sursaut du suivi).
const DUREE_ARRACHEMENT := 0.15

var aile: Aile
# E09
var tiroir_16: Bouton
var tiroir_16_bas: Bouton
var tiroir_16_ouvert := false
var tiroir_16_bas_ouvert := false
var _z_tiroir := 0.0
# E10
var portes_casiers: Array = []
var casier_ouvert := false
## La porte du casier 2 est assez ouverte pour y passer la main (v24).
var casier_degage := false
## État physique du casier déverrouillé, tel qu'il sera sauvegardé (v30) : la dernière position
## atteinte, ouverte ou fermée, jamais un angle intermédiaire.
var casier_ferme_main := false
var _casier_ferme := Transform3D.IDENTITY
var _angle_casier := 0.0
# E11
var fiche: Bouton
var boite: Node3D
var cadrans: Array = [1, 2, 0]
var molettes: Array = []
var loquet: Bouton
var couvercle: Bouton
var boite_ouverte := false
## Le couvercle de la boîte est assez relevé pour y passer la main (v24).
var boite_degagee := false
## Couvercle rabattu à la main après l'ouverture de la boîte (v30), sauvegardé.
var boite_fermee_main := false
var _couvercle_ferme := Transform3D.IDENTITY
var _angle_couvercle := 0.0
var _bases_molettes: Array = []
# E12
var lecteur_local: Bouton
var voyant_local: MeshInstance3D
# E13
var logements: Array = []
var modules_poses := [false, false, false]
var _modules_visuels: Array = []
var bouton_marche: Bouton
var voyant_tableau: MeshInstance3D
var courant := false
var _energies: Dictionary = {}
var _son_neon: AudioStreamPlayer3D
# E14
var prises: Array = []
var branchees := [false, false]
var _fiches: Array = []
var cable: Node3D
## Le cordon entre la prise branchée et le bout libre (dans la main ou posé), v29.
var cable_libre: Node3D
var _segments_cordon: Array = []
## Temps passé avec le cordon plus loin que sa longueur (v30).
var _trop_loin := 0.0
var bouton_liaison: Bouton
var voyant_standard: MeshInstance3D
var liaison := false
var _hp_standard: AudioStreamPlayer3D
# E15
var lecteur_grille: Bouton
var voyant_grille: MeshInstance3D
var grille_ouverte := false
var _dernier_refus := -10.0


func _init(a: Aile = null) -> void:
	aile = a


func construire() -> void:
	_tiroirs_chambre_16()
	_casiers()
	_fiche_sanitaires()
	_boite_maintenance()
	_lecteur_local()
	_tableau()
	_standard()
	_lecteur_grille()
	_gestes()
	aile.grille.fn_invite = func(_t): return "Grille des archives"
	aile.grille.sur_activer = func(_t):
		Sons.jouer("sfx_verrou", aile.grille.global_position, -6.0, 0.7)
		if Jeu.a("courant"):
			Jeu.dire("La grille des archives est fermée. Son lecteur de badge, à droite, attend une identification.", 3.5)
		else:
			Jeu.dire("La grille des archives est fermée, et son lecteur de badge est éteint.", 3.5)


# =========================================================================
# Aides de fabrication
# =========================================================================

## Forme en relief (0 triangle, 1 cercle, 2 carré), à plat dans le plan XY, face vers +Z.
static func symbole(parent: Node3D, forme: int, taille: float, pos: Vector3, mat: Material, epaisseur := 0.006) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	match forme:
		0:
			var p := PrismMesh.new()
			p.size = Vector3(taille, taille * 0.87, epaisseur)
			mi.mesh = p
		1:
			var c := CylinderMesh.new()
			c.top_radius = taille / 2
			c.bottom_radius = taille / 2
			c.height = epaisseur
			c.radial_segments = 20
			c.rings = 1
			mi.mesh = c
			mi.rotation_degrees = Vector3(90, 0, 0)
		_:
			var b := BoxMesh.new()
			b.size = Vector3(taille * 0.86, taille * 0.86, epaisseur)
			mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	mi.name = "Forme_" + FORMES[forme]
	parent.add_child(mi)
	return mi


func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3, centre := Vector3.ZERO) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	aile.add_child(b)
	b.forme_boite(taille, centre)
	return b


func _voyant(parent: Node3D, pos: Vector3, taille := Vector3(0.018, 0.018, 0.008)) -> MeshInstance3D:
	var v := Fab.boite(parent, taille, pos, _mat_voyant("eteint"))
	v.name = "Voyant"
	return v


static func _mat_voyant(etat: String) -> Material:
	match etat:
		"attente":
			return Fab.emissif("voyant_attente", Color("#d39a2c"), 1.8)
		"vert":
			return Fab.emissif("voyant_vert", Color("#4c9565"), 2.4)
	return Fab.emissif("voyant_lecteur_eteint", Color("#5a1512"), 0.6)


## Un refus (mauvais badge, mauvais module) : le message ne se répète pas à chaque image.
func _refus(texte: String, son := "sfx_erreur") -> void:
	if Jeu.temps() - _dernier_refus < 1.5:
		return
	_dernier_refus = Jeu.temps()
	Sons.jouer_ui(son, -10.0)
	Jeu.dire(texte, 3.5)


func _encre() -> Material:
	return Fab.simple("encre_relief", Color("#23221e"), 0.6)


# =========================================================================
# E09 : chambre 16, tiroir de la table de nuit, clé K21
# =========================================================================

func _tiroir(pos_face: Vector3, nom: String) -> Bouton:
	var t := Bouton.new()
	t.name = nom.replace(" ", "")
	t.nom = nom
	t.position = pos_face
	aile.add_child(t)
	var m := Fab.instance_modele(t, "Tiroir")
	m.layers = Aile.COUCHES["chambre_16"]
	t.forme_boite(Vector3(0.53, 0.15, 0.03), Vector3(0, 0, 0))
	t.forme_boite(Vector3(0.5, 0.01, 0.48), Vector3(0, -0.06, -0.24))
	t.forme_boite(Vector3(0.01, 0.09, 0.48), Vector3(-0.245, -0.02, -0.24))
	t.forme_boite(Vector3(0.01, 0.09, 0.48), Vector3(0.245, -0.02, -0.24))
	t.forme_boite(Vector3(0.5, 0.09, 0.01), Vector3(0, -0.02, -0.475))
	return t


func _tiroirs_chambre_16() -> void:
	var face: Vector3 = aile.table_16 * Vector3(1.765, 0.655, 1.15)
	_z_tiroir = face.z
	tiroir_16 = _tiroir(face, "Tiroir16Haut")
	tiroir_16.fn_invite = func(_t): return "Fermer le tiroir" if tiroir_16_ouvert else "Ouvrir le tiroir"
	tiroir_16.sur_activer = func(_t): ouvrir_tiroir_16(not tiroir_16_ouvert, true)
	tiroir_16_bas = _tiroir(aile.table_16 * Vector3(1.765, 0.47, 1.15), "Tiroir16Bas")
	tiroir_16_bas.fn_invite = func(_t): return "Fermer le tiroir" if tiroir_16_bas_ouvert else "Ouvrir le tiroir"
	tiroir_16_bas.sur_activer = func(_t):
		tiroir_16_bas_ouvert = not tiroir_16_bas_ouvert
		_animer_tiroir(tiroir_16_bas, tiroir_16_bas_ouvert, true)
		Jeu.demander_sauvegarde()
	# Bac de retour des clés, sa consigne (N21) et la clé du casier 2 (K21).
	var bac := Fab.boite(tiroir_16, Vector3(0.2, 0.012, 0.14), Vector3(0.1, -0.049, -0.2), Fab.m_metal_brut())
	bac.layers = Aile.COUCHES["chambre_16"] | 1
	var consigne := aile.papier("N21", "Consigne du bac", Vector3(0.105, 0.002, 0.148), Vector3(-0.12, -0.054, -0.22), Vector3(0, 8, 0), TEXTE_N21, TITRE_N21, 20, tiroir_16)
	consigne.ancre_secours = Fab.t_pos(aile.table_16 * Vector3(1.9, 0.785, 0.95))
	var laiton := Fab.simple("laiton", Color("#c9a45a"), 0.35, 0.55)
	var cle := aile.objet("K21", "Clé du casier 2", Vector3(0.07, 0.008, 0.018), laiton, Vector3(0.1, -0.038, -0.2), Vector3(0, -20, 0), tiroir_16, true)
	Fab.habiller(cle.get_node("Surface"), "Cle")
	Fab.boite(cle, Vector3(0.05, 0.002, 0.03), Vector3(-0.087, 0, 0.008), Fab.simple("etiquette", Color("#e3dcc5"), 0.9), Vector3(0, 15, 0))
	Fab.texte(cle, "P\nCASIER 2", Vector3(-0.087, 0.0015, 0.008), 26, 0.0005, Vector3(-90, 15, 0), Color("#7a2b22"))
	cle.matiere = "metal"
	cle.hauteur_choc = 1.5
	cle.ancre_secours = Fab.t_pos(aile.table_16 * Vector3(1.7, 0.80, 0.9))
	_contenu_tiroir_16(false)


## Tant que le tiroir n'a jamais été ouvert, on ne peut rien y prendre (même à travers le meuble en VR).
func _contenu_tiroir_16(accessible: bool) -> void:
	for id in ["N21", "K21"]:
		var o: Objet = Jeu.objets.get(id)
		if o != null and is_instance_valid(o) and not o.deplace and not o.consomme:
			o.activer_objet(accessible)


func _animer_tiroir(t: Bouton, ouvert: bool, avec_animation: bool) -> void:
	var z := _z_tiroir + (0.28 if ouvert else 0.0)
	if not avec_animation:
		t.position.z = z
		return
	Sons.jouer("sfx_tiroir", t.global_position)
	Geste.animation(t).tween_property(t, "position:z", z, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func ouvrir_tiroir_16(ouvert: bool, avec_animation: bool) -> void:
	tiroir_16_ouvert = ouvert
	if ouvert:
		Jeu.poser("tiroir16_ouvert")
		_contenu_tiroir_16(true)
	_animer_tiroir(tiroir_16, ouvert, avec_animation)
	Jeu.demander_sauvegarde()


# =========================================================================
# E10 : poste, casier 2, badge SERVICE B
# =========================================================================

func _casiers() -> void:
	var lot: Fab.Lot = aile.lots["poste"]
	# Cloison entre les deux casiers.
	lot.boite(Vector3(0.58, 1.86, 0.015), aile.casiers * Fab.t_pos(Vector3(5.15, 0.975, 1.1)), Fab.m_metal_peint())
	for i in 2:
		# i = 0 : casier 2 (au sud dans la pièce) ; i = 1 : casier 1.
		var sens := 1.0 if i == 0 else -1.0
		var p := Bouton.new()
		p.name = "Casier%d" % (2 - i)
		p.nom = "Casier %d" % (2 - i)
		p.transform = aile.casiers * Fab.t_pos(Vector3(4.84, 0, 0.55 if i == 0 else 1.65))
		aile.add_child(p)
		var m := Fab.instance_modele(p, "PorteArmoireNord" if i == 0 else "PorteArmoireSud")
		m.layers = Aile.COUCHES["poste"]
		p.forme_boite(Vector3(0.02, 1.91, 0.545), Vector3(0, 0.975, sens * 0.2725))
		Fab.boite(p, Vector3(0.004, 0.09, 0.09), Vector3(-0.013, 1.55, sens * 0.2725), Fab.simple("plaque_aile", Color("#b9b29b"), 0.7))
		Fab.texte(p, str(2 - i), Vector3(-0.0165, 1.55, sens * 0.2725), 110, 0.0007, Vector3(0, -90, 0), Color("#22241f"))
		# Serrure
		Fab.cylindre(p, 0.012, 0.006, Vector3(-0.013, 1.0, sens * 0.44), Fab.simple("serrure", Color("#8c7a4a"), 0.3, 0.9), Vector3(0, 0, 90))
		portes_casiers.append(p)
	var c2: Bouton = portes_casiers[0]
	c2.accepte = ["K21"]
	c2.add_to_group("reception")
	c2.point_reception = Vector3(-0.02, 1.0, 0.44)
	c2.fn_invite = func(t):
		if casier_ouvert:
			return "Fermer le casier 2" if not casier_ferme_main else "Ouvrir le casier 2"
		return "Ouvrir le casier 2 avec la clé" if t != null and t.id_objet == "K21" else "Casier 2 (fermé à clé)"
	c2.sur_activer = func(_t):
		if casier_ouvert:
			basculer_casier(casier_ferme_main)
			return
		Sons.jouer("sfx_verrou", c2.global_position + Vector3(0, 1.0, 0), -8.0, 1.4)
		Jeu.dire("Le casier 2 est fermé à clé.", 3.0)
	c2.condition_recevoir = func(o): return not casier_ouvert and o.id_objet == "K21"
	c2.sur_recevoir = func(o): ouvrir_casier(o, true)
	var c1: Bouton = portes_casiers[1]
	c1.fn_invite = func(_t): return "Casier 1 (fermé à clé)"
	c1.sur_activer = func(_t):
		Sons.jouer("sfx_verrou", c1.global_position + Vector3(0, 1.0, 0), -8.0, 1.4)
		Jeu.dire("Le casier 1 est fermé à clé, et sa serrure est grippée.", 3.0)
	# Dans le casier 2, sur la tablette : la note N22 et le badge SERVICE B.
	var note := aile.papier("N22", "Note du casier 2", Vector3(0.105, 0.002, 0.148), aile.casiers * Vector3(5.2, 0.962, 0.86), Vector3(0, 172, 0), TEXTE_N22, TITRE_N22, 20)
	note.ancre_secours = Fab.t_pos(Vector3(8.45, 0.79, 3.45))
	var badge := _badge("B21", "Badge SERVICE B", "SERVICE B", aile.casiers * Vector3(5.1, 0.966, 0.82), Vector3(0, 195, 0))
	badge.ancre_secours = Fab.t_pos(Vector3(8.75, 0.79, 3.45))
	for o in [note, badge]:
		(o as Objet).activer_objet(false)


## Carte de badge : fond ivoire, bande sombre, nom en toutes lettres.
func _badge(id: String, nom: String, texte: String, pos: Vector3, rot: Vector3) -> Objet:
	var b := aile.objet(id, nom, Vector3(0.086, 0.004, 0.054), Fab.simple("badge_fond", Color("#d9d3bf"), 0.5), pos, rot, null, true)
	Fab.boite(b, Vector3(0.086, 0.0012, 0.014), Vector3(0, 0.0022, -0.02), Fab.simple("badge_bande", Color("#3b4a42"), 0.5))
	Fab.texte(b, texte, Vector3(0, 0.0032, 0.006), 30, 0.0005, Vector3(-90, 0, 0), Color("#1e1d1a"))
	b.matiere = "plastique"
	b.hauteur_choc = 1.4
	b.mass = 0.05
	return b


func _regler_casier(a: float) -> void:
	_angle_casier = a
	(portes_casiers[0] as Bouton).transform = _casier_ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, a, 0))
	casier_degage = EnigmesAile.degage_selon_angle(a, casier_degage)


## Le contenu d'un meuble est-il accessible à cet angle ? Avec un écart entre l'ouverture et la
## fermeture : une porte arrêtée vers 55° garde l'état qu'elle avait (v30).
static func degage_selon_angle(a: float, avant: bool) -> bool:
	if a <= ANGLE_DEGAGE:
		return true
	if a > ANGLE_REFERME:
		return false
	return avant


## Après la clé, la porte du casier 2 s'ouvre et se ferme aussi au clic, à la gâchette, assis (v30).
func basculer_casier(ouvrir: bool, avec_animation := true) -> void:
	if not casier_ouvert:
		return
	var g: Geste = (portes_casiers[0] as Bouton).geste
	if g != null and g.tenue:
		return
	casier_ferme_main = not ouvrir
	var but := -105.0 if ouvrir else 0.0
	if not avec_animation:
		Geste.arreter_animation(portes_casiers[0])
		_regler_casier(but)
	else:
		Sons.jouer("sfx_porte", (portes_casiers[0] as Node3D).global_position + Vector3(0, 1.0, 0), -2.0, 1.6)
		Geste.animation(portes_casiers[0]).tween_method(_regler_casier, _angle_casier, but, 0.6).set_trans(Tween.TRANS_SINE)
	Jeu.demander_sauvegarde()


## La clé tourne dans la serrure : le casier 2 s'ouvre, la clé a servi.
func ouvrir_casier(cle: Objet, avec_animation: bool) -> void:
	if casier_ouvert:
		return
	casier_ouvert = true
	Jeu.poser("casier_ouvert")
	var k: Objet = cle if cle != null else Jeu.objets.get("K21")
	if k != null and not k.consomme:
		k.consommer()
	for id in ["N22", "B21"]:
		var o: Objet = Jeu.objets.get(id)
		if o != null and not o.consomme and not o.deplace:
			o.activer_objet(true)
	var p: Bouton = portes_casiers[0]
	casier_ferme_main = false
	if not avec_animation:
		_regler_casier(-105.0)
		return
	Sons.jouer("sfx_cle", p.global_position + Vector3(0, 1.0, 0))
	Sons.jouer("sfx_porte", p.global_position + Vector3(0, 1.0, 0), 0.0, 1.6)
	var tw := Geste.animation(p)
	tw.tween_method(_regler_casier, _angle_casier, -105.0, 0.7).set_trans(Tween.TRANS_SINE)
	Jeu.dire("Le casier 2 est ouvert.", 2.5)


# =========================================================================
# E11 : fiche des sanitaires, boîte de maintenance de la chambre 18, badge MAINTENANCE
# =========================================================================

func _fiche_sanitaires() -> void:
	fiche = _bouton("FicheSanitaires", "Lire la fiche d'intervention", Fab.t_pos(Vector3(5.006, 1.5, 10.6), Vector3(0, 90, 0)), Vector3(0.32, 0.42, 0.03))
	var couche: int = Aile.COUCHES["sanitaires"] | 1
	Fab.boite(fiche, Vector3(0.3, 0.4, 0.004), Vector3.ZERO, Fab.m_papier()).layers = couche
	# Punaise
	Fab.cylindre(fiche, 0.008, 0.008, Vector3(0, 0.185, 0.006), Fab.simple("punaise", Color("#a63e36"), 0.4), Vector3(90, 0, 0), 10)
	Fab.texte(fiche, "FICHE D'INTERVENTION", Vector3(0, 0.14, 0.004), 40, 0.00055)
	Fab.texte(fiche, "Boîte de maintenance entreposée\nchambre 18. Combinaison :", Vector3(0, 0.085, 0.004), 26, 0.00055)
	for i in 3:
		symbole(fiche, COMBINAISON[i], 0.06, Vector3(-0.09 + i * 0.09, 0.0, 0.005), _encre()).layers = couche
	Fab.texte(fiche, "TRIANGLE — CERCLE — CARRÉ", Vector3(0, -0.06, 0.004), 30, 0.00055)
	Fab.texte(fiche, "Remettre les molettes en place\naprès intervention.", Vector3(0, -0.125, 0.004), 24, 0.00055)
	fiche.sur_activer = func(_t):
		Jeu.poser("fiche_lue")
		Jeu.ajouter_note("N23", TITRE_N23, TEXTE_N23)
		Jeu.lire(TITRE_N23, TEXTE_N23)


func _boite_maintenance() -> void:
	# Posée sur la table de nuit, façade vers le nord (vers la porte).
	boite = Node3D.new()
	boite.name = "BoiteMaintenance"
	boite.transform = Transform3D(aile.table_18.basis, aile.table_18 * Vector3(1.765, 0.78, 0.875))
	aile.add_child(boite)
	var lot := Fab.Lot.new()
	var corps := Fab.m_metal_vert()
	var parois := [
		[Vector3(0.42, 0.012, 0.26), Vector3(0, 0.006, 0)],
		[Vector3(0.42, 0.22, 0.012), Vector3(0, 0.11, 0.124)],
		[Vector3(0.42, 0.22, 0.012), Vector3(0, 0.11, -0.124)],
		[Vector3(0.012, 0.22, 0.26), Vector3(0.204, 0.11, 0)],
		[Vector3(0.012, 0.22, 0.26), Vector3(-0.204, 0.11, 0)],
	]
	for p in parois:
		lot.boite(p[0], Fab.t_pos(p[1]), corps)
		var cs := Fab.collision(aile.monde, p[0], Vector3.ZERO)
		cs.transform = boite.transform * Fab.t_pos(p[1])
	# Poignées
	for cote in [-1.0, 1.0]:
		lot.boite(Vector3(0.012, 0.03, 0.1), Fab.t_pos(Vector3(cote * 0.216, 0.15, 0)), Fab.m_metal_brut())
	lot.valider(boite, "Boite", Aile.COUCHES["chambre_18"] | 1)
	# Trois molettes en façade : un clic les fait avancer d'un cran.
	# Molettes claires et mates : les formes sombres se lisent même dans la pénombre.
	var metal := Fab.simple("molette", Color("#cfc8b1"), 0.6)
	for i in 3:
		var m := _bouton("Molette%d" % (i + 1), "Molette %d" % (i + 1), boite.transform * Fab.t_pos(Vector3(-0.13 + i * 0.13, 0.115, 0.131)), Vector3(0.11, 0.11, 0.03), Vector3(0, 0, 0.012))
		var disque := Fab.cylindre(m, 0.05, 0.016, Vector3(0, 0, 0.008), metal, Vector3(90, 0, 0), 24)
		disque.name = "Disque"
		for f in 3:
			var s := symbole(m, f, 0.056, Vector3(0, 0, 0.019), _encre())
			s.visible = f == cadrans[i]
		m.fn_invite = func(_t): return "Molette %d : %s" % [i + 1, FORMES[cadrans[i]]]
		m.sur_activer = func(_t): tourner_molette(i, true)
		molettes.append(m)
	# Loquet au-dessus des molettes, couvercle articulé à l'arrière.
	loquet = _bouton("Loquet", "Tirer le loquet", boite.transform * Fab.t_pos(Vector3(0, 0.195, 0.137)), Vector3(0.09, 0.035, 0.03))
	Fab.boite(loquet, Vector3(0.07, 0.022, 0.014), Vector3.ZERO, Fab.simple("loquet_boite", Color("#b9b29b"), 0.45, 0.3))
	loquet.sur_activer = func(_t): tirer_loquet()
	couvercle = _bouton("Couvercle", "Boîte de maintenance", boite.transform * Fab.t_pos(Vector3(0, 0.22, -0.13)), Vector3(0.43, 0.014, 0.27), Vector3(0, 0.007, 0.135))
	Fab.boite(couvercle, Vector3(0.43, 0.012, 0.27), Vector3(0, 0.006, 0.135), corps)
	Fab.texte(couvercle, "MAINTENANCE", Vector3(0, 0.0125, 0.135), 44, 0.0007, Vector3(-90, 0, 0), Color("#e6e0cf"))
	couvercle.fn_invite = func(_t):
		if boite_ouverte:
			return "Soulever le couvercle" if boite_fermee_main else "Rabattre le couvercle"
		return "Boîte de maintenance (fermée)"
	couvercle.sur_activer = func(_t):
		if not boite_ouverte:
			Jeu.dire("Boîte de maintenance. Trois molettes et un loquet en façade.", 3.0)
			return
		basculer_couvercle(boite_fermee_main)
	var badge := _badge("B22", "Badge MAINTENANCE", "MAINTENANCE", boite.transform * Vector3(0, 0.016, 0), Vector3(0, boite.rotation_degrees.y + 10, 0))
	badge.ancre_secours = Fab.t_pos(boite.transform * Vector3(0.0, 0.01, 0.2), Vector3(0, boite.rotation_degrees.y, 0))
	badge.activer_objet(false)


func _montrer_cadran(i: int) -> void:
	var m: Bouton = molettes[i]
	for f in 3:
		(m.get_node("Forme_" + FORMES[f]) as Node3D).visible = f == cadrans[i]


func tourner_molette(i: int, avec_son: bool, sens := 1) -> void:
	if boite_ouverte:
		return
	cadrans[i] = (int(cadrans[i]) + (1 if sens >= 0 else 2)) % 3
	_montrer_cadran(i)
	if avec_son:
		Sons.jouer("sfx_clic", (molettes[i] as Node3D).global_position, -4.0, 1.0 + 0.12 * int(cadrans[i]))
	# Chaque cran est sauvegardé.
	Jeu.demander_sauvegarde()


func tirer_loquet() -> void:
	if boite_ouverte:
		return
	if cadrans == COMBINAISON:
		ouvrir_boite(true)
		return
	Sons.jouer("sfx_verrou", loquet.global_position, -6.0, 1.5)
	Jeu.dire("Le loquet résiste : les molettes ne sont pas sur la bonne combinaison.", 3.5)


## La boîte n'est plus verrouillée : molettes et loquet ne servent plus, le badge peut être pris.
func _deverrouiller_boite() -> void:
	boite_ouverte = true
	Jeu.poser("boite_ouverte")
	loquet.desactive = true
	for m in molettes:
		(m as Bouton).desactive = true
	var b: Objet = Jeu.objets.get("B22")
	if b != null and not b.deplace:
		b.activer_objet(true)


func _regler_couvercle(a: float) -> void:
	_angle_couvercle = a
	couvercle.transform = _couvercle_ferme * Fab.t_pos(Vector3.ZERO, Vector3(a, 0, 0))
	boite_degagee = EnigmesAile.degage_selon_angle(a, boite_degagee)


## Boîte déjà ouverte : le couvercle se soulève et se rabat aussi au clic, à la gâchette (v30).
func basculer_couvercle(ouvrir: bool, avec_animation := true) -> void:
	if not boite_ouverte:
		return
	if couvercle.geste != null and couvercle.geste.tenue:
		return
	boite_fermee_main = not ouvrir
	var but := -105.0 if ouvrir else 0.0
	if not avec_animation:
		Geste.arreter_animation(couvercle)
		_regler_couvercle(but)
	else:
		Sons.jouer("sfx_trappe", couvercle.global_position)
		Geste.animation(couvercle).tween_method(_regler_couvercle, _angle_couvercle, but, 0.6).set_trans(Tween.TRANS_SINE)
	Jeu.demander_sauvegarde()


func ouvrir_boite(avec_animation: bool) -> void:
	if boite_ouverte:
		return
	_deverrouiller_boite()
	boite_fermee_main = false
	if not avec_animation:
		_regler_couvercle(-105.0)
		return
	Sons.jouer("sfx_trappe", couvercle.global_position)
	Geste.animation(couvercle).tween_method(_regler_couvercle, _angle_couvercle, -105.0, 0.6).set_trans(Tween.TRANS_SINE)
	Jeu.dire("Le loquet cède : la boîte s'ouvre.", 2.5)


# =========================================================================
# E12 : lecteur du local technique
# =========================================================================

## Boîtier de lecteur de badge : écran sombre, voyant. Renvoie [bouton, voyant].
func _lecteur(nom_noeud: String, nom: String, t: Transform3D, zone: String) -> Array:
	var l := _bouton(nom_noeud, nom, t, Vector3(0.13, 0.18, 0.05), Vector3(0, 0, 0.01))
	var couche: int = Aile.COUCHES[zone] | 1
	Fab.boite(l, Vector3(0.11, 0.16, 0.03), Vector3.ZERO, Fab.materiau_nomme("boitier")).layers = couche
	Fab.boite(l, Vector3(0.07, 0.05, 0.004), Vector3(0, -0.03, 0.017), Fab.materiau_nomme("ecran_fond")).layers = couche
	var v := _voyant(l, Vector3(0, 0.05, 0.017))
	# En VR, on approche simplement le badge du boîtier.
	l.add_to_group("reception")
	l.point_reception = Vector3(0, 0, 0.03)
	l.rayon_reception = 0.09
	l.condition_recevoir = func(o): return BADGES.has(o.id_objet)
	return [l, v]


func _lecteur_local() -> void:
	var repere := Aile.repere_porte("local_technique")
	var r := _lecteur("LecteurLocal", "Lecteur de badge du local technique", repere * Fab.t_pos(Vector3(0.82, 1.2, Aile.E / 2 + 0.015)), "couloir")
	lecteur_local = r[0]
	voyant_local = r[1]
	# Batterie autonome : il attend déjà un badge, même sans courant.
	voyant_local.material_override = _mat_voyant("attente")
	Fab.texte(aile, "ACCÈS MAINTENANCE\nBatterie de secours active\nPrésenter le badge", Vector3.ZERO, 22, 0.0008, Vector3.ZERO, Color("#22241f")).transform = repere * Fab.t_pos(Vector3(0.82, 1.4, Aile.E / 2 + 0.004))
	lecteur_local.fn_invite = func(t): return "Lecteur de badge" if t == null or not BADGES.has(t.id_objet) else "Présenter le badge"
	lecteur_local.sur_activer = func(_t):
		Jeu.ajouter_note("N24", TITRE_N24, TEXTE_N24)
		if Jeu.a("local_ouvert"):
			Jeu.dire("Le lecteur a déjà accepté le badge de maintenance.", 3.0)
		else:
			Jeu.dire("« Accès maintenance. Batterie de secours active. Présenter le badge. »", 4.0)
	lecteur_local.condition_recevoir = func(o): return BADGES.has(o.id_objet) and not Jeu.a("local_ouvert")
	lecteur_local.sur_recevoir = func(o):
		if Jeu.a("local_ouvert"):
			return
		if o.id_objet != "B22":
			_refus("Le lecteur refuse ce badge : il attend un badge de maintenance.")
			return
		ouvrir_local(true)


## Le badge de maintenance est accepté (il reste en main) : la porte du local s'ouvre.
func ouvrir_local(avec_animation: bool) -> void:
	if Jeu.a("local_ouvert") and aile.passage_local:
		return
	Jeu.poser("local_ouvert")
	voyant_local.material_override = _mat_voyant("vert")
	var v: Bouton = aile.vantaux["local_technique"]
	var bloc: CollisionShape3D = aile.bloqueurs["local_technique"]
	if not avec_animation:
		v.rotation_degrees.y = Aile.ANGLE_OUVERT
		aile.passage_local = true
		bloc.set_deferred("disabled", true)
		return
	Sons.jouer("sfx_succes", lecteur_local.global_position, -8.0)
	Sons.jouer("sfx_porte", v.global_position + Vector3(0.5, 1.0, 0), 4.0)
	var tw := create_tween()
	tw.tween_method(func(a: float):
		v.rotation_degrees.y = a
		if a >= Aile.ANGLE_PASSAGE and not aile.passage_local:
			aile.passage_local = true
			bloc.set_deferred("disabled", true), 0.0, Aile.ANGLE_OUVERT, Aile.DUREE_PORTE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Jeu.dire("Badge de maintenance accepté.", 2.5)


# =========================================================================
# E13 : tableau du local technique, trois modules, MARCHE
# =========================================================================

func _tableau() -> void:
	var t := Fab.t_pos(Vector3(17.1, 1.35, 1.5))
	var lot: Fab.Lot = aile.lots["local_technique"]
	var couche: int = Aile.COUCHES["local_technique"] | 1
	lot.boite(Vector3(0.95, 0.8, 0.09), t * Fab.t_pos(Vector3(0, 0, 0.045)), Fab.m_metal_vert())
	Fab.collision(aile.monde, Vector3(0.95, 0.8, 0.09), t * Vector3(0, 0, 0.045))
	var schema := _bouton("SchemaTableau", "Lire le schéma du tableau", t * Fab.t_pos(Vector3(0, 0.31, 0.092)), Vector3(0.72, 0.13, 0.02))
	Fab.boite(schema, Vector3(0.7, 0.11, 0.004), Vector3.ZERO, Fab.simple("plaque_aile", Color("#b9b29b"), 0.7)).layers = couche
	Fab.texte(schema, "MODULES DU SECTEUR B", Vector3(0, 0.025, 0.004), 40, 0.0007)
	Fab.texte(schema, "Placer chaque module dans son logement repéré, puis valider MARCHE.", Vector3(0, -0.022, 0.004), 22, 0.0007)
	schema.sur_activer = func(_t):
		Jeu.ajouter_note("N25", TITRE_N25, TEXTE_N25)
		Jeu.lire(TITRE_N25, TEXTE_N25)
	for i in 3:
		var forme: int = LOGEMENTS[i][0]
		var x := -0.3 + i * 0.3
		var l := _bouton("Logement%d" % (i + 1), "Logement " + str(LOGEMENTS[i][1]), t * Fab.t_pos(Vector3(x, 0.02, 0.1)), Vector3(0.2, 0.3, 0.04))
		Fab.boite(l, Vector3(0.11, 0.07, 0.012), Vector3(0, -0.02, -0.006), Fab.materiau_nomme("fond_panneau")).layers = couche
		symbole(l, forme, 0.07, Vector3(0, 0.1, -0.004), _encre()).layers = couche
		Fab.texte(l, str(LOGEMENTS[i][1]), Vector3(0, -0.09, -0.008), 34, 0.0007, Vector3.ZERO, Color("#e6e0cf"))
		# Module en place (montré quand il est posé)
		var pose := Fab.boite(l, Vector3(0.1, 0.06, 0.05), Vector3(0, -0.02, 0.02), _mat_module())
		pose.name = "ModulePose"
		pose.layers = couche
		symbole(pose, forme, 0.04, Vector3(0, 0, 0.027), _encre(), 0.004)
		pose.visible = false
		_modules_visuels.append(pose)
		l.point_reception = Vector3(0, -0.02, 0.02)
		l.add_to_group("reception")
		l.fn_invite = func(tenu):
			if modules_poses[i]:
				return "Logement %s : module en place" % LOGEMENTS[i][1]
			if tenu != null and MODULES.has(tenu.id_objet):
				return "Placer le module dans le logement %s (%s)" % [LOGEMENTS[i][1], FORMES[forme]]
			return "Logement %s (%s) : vide" % [LOGEMENTS[i][1], FORMES[forme]]
		l.condition_recevoir = func(o): return not modules_poses[i] and MODULES.has(o.id_objet)
		l.sur_recevoir = func(o):
			if o.id_objet != LOGEMENTS[i][2]:
				_refus("Ce module n'entre pas dans ce logement : les formes ne correspondent pas.")
				return
			placer_module(i, o, true)
		l.sur_activer = func(_t):
			if not modules_poses[i]:
				Jeu.dire("Logement %s, repéré par un %s. Il est vide." % [LOGEMENTS[i][1], FORMES[forme]], 3.5)
		logements.append(l)
	bouton_marche = _bouton("BoutonMarche", "MARCHE", t * Fab.t_pos(Vector3(0, -0.27, 0.1)), Vector3(0.2, 0.09, 0.04))
	Fab.boite(bouton_marche, Vector3(0.18, 0.07, 0.02), Vector3(0, 0, -0.002), Fab.simple("bouton_marche", Color("#cfc8b1"), 0.5)).layers = couche
	Fab.texte(bouton_marche, "MARCHE", Vector3(0, 0, 0.009), 44, 0.0007)
	voyant_tableau = _voyant(bouton_marche, Vector3(0.14, 0, 0.0))
	bouton_marche.sur_activer = func(_t): appuyer_marche()
	# Les trois modules, dans un bac sur l'établi.
	aile.lots["local_technique"].boite(Vector3(0.4, 0.012, 0.2), Fab.t_pos(Vector3(15.62, 0.766, 3.4)), Fab.m_metal_brut())
	var ordre := ["M22", "M23", "M21"]
	for k in 3:
		var id: String = ordre[k]
		var i := MODULES.find(id)
		var m := aile.objet(id, "Module " + str(LOGEMENTS[i][1]).to_lower(), Vector3(0.1, 0.05, 0.06), _mat_module(), Vector3(15.49 + k * 0.13, 0.80, 3.4), Vector3(0, 90, 0), null, true)
		symbole(m, LOGEMENTS[i][0], 0.04, Vector3(0, 0.027, 0), _encre(), 0.004).rotation_degrees.x += -90.0
		Fab.texte(m, str(LOGEMENTS[i][1]), Vector3(0, 0, 0.031), 20, 0.0006, Vector3.ZERO, Color("#e6e0cf"))
		m.matiere = "plastique"
		m.mass = 0.2
	_son_neon = Sons.ambiance(aile, "amb_neon", Vector3(11.9, 2.5, 7.2), -16.0, 6.0, "Ambiance")
	_son_neon.autoplay = false
	_son_neon.stop()


static func _mat_module() -> Material:
	return Fab.simple("module_tableau", Color("#4d5852"), 0.55, 0.1)


## Le bon module dans le bon logement : il y reste.
func placer_module(i: int, o: Objet, avec_son: bool) -> void:
	if modules_poses[i]:
		return
	modules_poses[i] = true
	Jeu.poser("module_%d" % (i + 1))
	if o != null and not o.consomme:
		o.consommer()
	(_modules_visuels[i] as Node3D).visible = true
	if avec_son:
		Sons.jouer("sfx_fusible", (logements[i] as Node3D).global_position)
		Jeu.dire("Module %s en place." % str(LOGEMENTS[i][1]).to_lower(), 2.5)


## Noms des logements encore vides (« éclairage (cercle) »...).
func logements_vides() -> Array:
	var r := []
	for i in 3:
		if not modules_poses[i]:
			r.append("%s (%s)" % [str(LOGEMENTS[i][1]).to_lower(), FORMES[LOGEMENTS[i][0]]])
	return r


func appuyer_marche() -> void:
	if courant:
		Jeu.dire("Le secteur B est déjà sous tension.", 3.0)
		return
	var vides := logements_vides()
	if not vides.is_empty():
		Sons.jouer("sfx_erreur", bouton_marche.global_position, -8.0)
		Jeu.dire("Rien ne se passe. Logements vides : %s." % ", ".join(PackedStringArray(vides)), 4.5)
		return
	retablir_courant(true)


## Le courant revient dans le secteur : la lumière monte doucement (jamais d'éclair), le standard
## et le lecteur de la grille s'allument.
func retablir_courant(avec_animation: bool) -> void:
	if courant:
		return
	courant = true
	Jeu.poser("courant")
	voyant_tableau.material_override = _mat_voyant("vert")
	voyant_standard.material_override = _mat_voyant("attente")
	if not grille_ouverte:
		voyant_grille.material_override = _mat_voyant("attente")
	var cibles := []
	for zone in aile.lampes:
		if zone == "couloir_rouge":
			continue
		for l in aile.lampes[zone]:
			var lampe: OmniLight3D = l
			if not _energies.has(lampe):
				_energies[lampe] = lampe.light_energy
			cibles.append([lampe, float(_energies[lampe]) * 2.3, lampe.light_color.lerp(Color("#f3e3c4") if zone == "poste" else Color("#e2ede8"), 0.6)])
	if not avec_animation:
		for c in cibles:
			(c[0] as OmniLight3D).light_energy = c[1]
			(c[0] as OmniLight3D).light_color = c[2]
		if _son_neon != null and not Jeu.mode_essai(OS.get_cmdline_user_args()):
			_son_neon.play()
		return
	Sons.jouer("sfx_allumage", bouton_marche.global_position, 0.0)
	var tw := create_tween().set_parallel(true)
	for c in cibles:
		tw.tween_property(c[0], "light_energy", c[1], DUREE_COURANT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(c[0], "light_color", c[2], DUREE_COURANT)
	if _son_neon != null:
		_son_neon.play()
	Jeu.dire("Le courant revient dans le secteur B.", 3.5)
	Jeu.afficher_sous_titre("[Un bourdonnement monte dans les murs, la lumière revient peu à peu]", 4.0)


# =========================================================================
# E14 : standard du poste, cordon C21, LIAISON
# =========================================================================

func _standard() -> void:
	var t := Fab.t_pos(Vector3(9.8, 1.3, 1.5))
	var lot: Fab.Lot = aile.lots["poste"]
	var couche: int = Aile.COUCHES["poste"] | 1
	lot.boite(Vector3(1.1, 0.62, 0.06), t * Fab.t_pos(Vector3(0, 0, 0.03)), Fab.m_bois())
	Fab.collision(aile.monde, Vector3(1.1, 0.62, 0.06), t * Vector3(0, 0, 0.03))
	lot.boite(Vector3(1.0, 0.3, 0.008), t * Fab.t_pos(Vector3(0, 0.12, 0.064)), Fab.simple("facade_standard", Color("#2c2f2d"), 0.6, 0.2))
	Fab.texte(aile, "STANDARD — SECTEUR B", Vector3.ZERO, 40, 0.0008, Vector3.ZERO, Color("#e6e0cf")).transform = t * Fab.t_pos(Vector3(0, 0.245, 0.069))
	for j in PRISES.size():
		var utile := PRISES_UTILES.has(j)
		var x := -0.42 + j * 0.28
		var p := _bouton("Prise" + str(PRISES[j]).replace(" ", ""), "Prise " + str(PRISES[j]), t * Fab.t_pos(Vector3(x, 0.14, 0.07)), Vector3(0.14, 0.14, 0.04), Vector3(0, 0, 0.01))
		Fab.cylindre(p, 0.03, 0.012, Vector3(0, 0, 0.002), Fab.materiau_nomme("chrome"), Vector3(90, 0, 0), 20).layers = couche
		Fab.cylindre(p, 0.016, 0.014, Vector3(0, 0, 0.003), Fab.m_noir(), Vector3(90, 0, 0), 16).layers = couche
		Fab.texte(p, str(PRISES[j]), Vector3(0, -0.06, 0.0), 30, 0.0007, Vector3.ZERO, Color("#e6e0cf"))
		if not utile:
			# Hors service : un ruban en travers et l'inscription.
			Fab.boite(p, Vector3(0.1, 0.018, 0.003), Vector3(0, 0, 0.011), Fab.simple("ruban_hs", Color("#b9b29b"), 0.8), Vector3(0, 0, 35)).layers = couche
			Fab.texte(p, "HORS SERVICE", Vector3(0, -0.09, 0.0), 20, 0.0007, Vector3.ZERO, Color("#e6e0cf"))
			p.fn_invite = func(_t): return "Prise %s (hors service)" % PRISES[j]
			p.sur_activer = func(_t): Jeu.dire("Prise %s : hors service." % PRISES[j], 2.5)
			continue
		var k := PRISES_UTILES.find(j)
		var fiche_m := Fab.cylindre(p, 0.013, 0.05, Vector3(0, 0, 0.03), Fab.materiau_nomme("caoutchouc"), Vector3(90, 0, 0), 12)
		fiche_m.name = "Fiche"
		fiche_m.layers = couche
		fiche_m.visible = false
		_fiches.append(fiche_m)
		p.point_reception = Vector3(0, 0, 0.02)
		p.rayon_reception = 0.07
		p.add_to_group("reception")
		p.fn_invite = func(tenu):
			if branchees[k]:
				return "Prise %s : cordon branché" % PRISES[j] + ("" if liaison else " (débrancher)")
			if tenu != null and tenu.id_objet == "C21":
				return "Brancher le cordon sur %s" % PRISES[j]
			return "Prise %s" % PRISES[j]
		p.condition_recevoir = func(o): return o.id_objet == "C21" and not branchees[k] and not liaison
		p.sur_recevoir = func(o): brancher(k, o, true)
		p.sur_activer = func(_t): debrancher(k)
		prises.append(p)
	bouton_liaison = _bouton("BoutonLiaison", "LIAISON", t * Fab.t_pos(Vector3(0, -0.12, 0.07)), Vector3(0.2, 0.09, 0.04))
	Fab.boite(bouton_liaison, Vector3(0.18, 0.07, 0.02), Vector3(0, 0, -0.002), Fab.simple("bouton_marche", Color("#cfc8b1"), 0.5)).layers = couche
	Fab.texte(bouton_liaison, "LIAISON", Vector3(0, 0, 0.009), 44, 0.0007)
	voyant_standard = _voyant(bouton_liaison, Vector3(0.14, 0, 0.0))
	bouton_liaison.sur_activer = func(_t): appuyer_liaison()
	var consigne := _bouton("ConsigneStandard", "Lire la consigne du standard", t * Fab.t_pos(Vector3(-0.32, -0.15, 0.063)), Vector3(0.36, 0.2, 0.02))
	Fab.boite(consigne, Vector3(0.34, 0.18, 0.004), Vector3.ZERO, Fab.m_papier()).layers = couche
	Fab.texte(consigne, "CONSIGNE\nAprès remise en service du secteur,\nrelier POSTE et ARCHIVES par le\ncordon marqué C21.\nAppuyer sur LIAISON.", Vector3(0, 0, 0.004), 22, 0.0007)
	consigne.sur_activer = func(_t):
		Jeu.ajouter_note("N26", TITRE_N26, TEXTE_N26)
		Jeu.lire(TITRE_N26, TEXTE_N26)
	# Tablette sous le standard, où le cordon est posé.
	lot.boite(Vector3(0.5, 0.02, 0.16), t * Fab.t_pos(Vector3(0.28, -0.36, 0.08)), Fab.m_bois())
	Fab.collision(aile.monde, Vector3(0.5, 0.02, 0.16), t * Vector3(0.28, -0.36, 0.08))
	var cordon := aile.objet("C21", "Cordon C21", Vector3(0.13, 0.03, 0.13), Fab.materiau_nomme("caoutchouc"), t * Vector3(0.28, -0.333, 0.08), Vector3.ZERO, null, true, true)
	Fab.cylindre(cordon, 0.012, 0.05, Vector3(0.075, 0.0, 0.03), Fab.materiau_nomme("chrome"), Vector3(90, 0, 0), 10)
	Fab.cylindre(cordon, 0.012, 0.05, Vector3(-0.075, 0.0, 0.03), Fab.materiau_nomme("chrome"), Vector3(90, 0, 0), 10)
	Fab.boite(cordon, Vector3(0.05, 0.002, 0.03), Vector3(0, 0.016, 0), Fab.simple("etiquette", Color("#e3dcc5"), 0.9))
	Fab.texte(cordon, "C21", Vector3(0, 0.0175, 0), 40, 0.0005, Vector3(-90, 0, 0), Color("#7a2b22"))
	cordon.matiere = "plastique"
	# Le câble tendu entre POSTE et ARCHIVES, montré quand les deux bouts sont branchés.
	cable = Node3D.new()
	cable.name = "Cable"
	cable.transform = t
	aile.add_child(cable)
	var lot_cable := Fab.Lot.new()
	var a := Vector3(-0.42, 0.14, 0.125)
	var b := Vector3(0.42, 0.14, 0.125)
	var precedent := a
	for s in range(1, 13):
		var u := s / 12.0
		var pt := a.lerp(b, u) + Vector3(0, -0.2 * sin(u * PI), 0.03 * sin(u * PI))
		var milieu := (precedent + pt) / 2
		var tr := Transform3D(Basis.looking_at(pt - precedent, Vector3(0, 0, 1)), milieu) * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
		lot_cable.cylindre(0.006, precedent.distance_to(pt) + 0.004, tr, Fab.materiau_nomme("caoutchouc"), 6)
		precedent = pt
	lot_cable.valider(cable, "Cable", couche)
	cable.visible = false
	cable_libre = Node3D.new()
	cable_libre.name = "CordonLibre"
	aile.add_child(cable_libre)
	for s in SEGMENTS_CORDON:
		var seg := Fab.cylindre(cable_libre, 0.006, 1.0, Vector3.ZERO, Fab.materiau_nomme("caoutchouc"), Vector3.ZERO, 6)
		seg.layers = couche
		_segments_cordon.append(seg)
	cable_libre.visible = false
	_hp_standard = AudioStreamPlayer3D.new()
	_hp_standard.bus = "Voix"
	_hp_standard.unit_size = 4.0
	aile.add_child(_hp_standard)
	_hp_standard.position = t * Vector3(0, 0.2, 0.2)


func _montrer_prises() -> void:
	for k in 2:
		(_fiches[k] as Node3D).visible = branchees[k]
	cable.visible = branchees[0] and branchees[1]


## Un bout du cordon dans une prise. Les deux bouts branchés, le cordon est en place.
func brancher(k: int, cordon: Objet, avec_son: bool) -> void:
	if branchees[k] or liaison:
		return
	branchees[k] = true
	var c: Objet = cordon if cordon != null else Jeu.objets.get("C21")
	if branchees[0] and branchees[1] and c != null and not c.consomme:
		c.consommer()
	_montrer_prises()
	if avec_son:
		Sons.jouer("sfx_cle", (prises[k] as Node3D).global_position, -4.0, 0.8)
		if branchees[0] and branchees[1]:
			Jeu.dire("Le cordon relie POSTE et ARCHIVES.", 3.0)
		else:
			Jeu.dire("Un bout du cordon est branché sur %s. L'autre bout est encore libre." % PRISES[PRISES_UTILES[k]], 3.5)
	Jeu.demander_sauvegarde()


## Tant que la liaison n'est pas validée, on peut débrancher : le cordon revient sur sa tablette.
func debrancher(k: int) -> void:
	if not branchees[k]:
		Jeu.dire("Prise %s. Rien n'y est branché." % PRISES[PRISES_UTILES[k]], 2.5)
		return
	if liaison:
		Jeu.dire("La liaison est établie : le cordon reste en place.", 3.0)
		return
	var etaient_deux: bool = branchees[0] and branchees[1]
	branchees[k] = false
	_montrer_prises()
	Sons.jouer("sfx_cle", (prises[k] as Node3D).global_position, -6.0, 1.1)
	var c: Objet = Jeu.objets.get("C21")
	if etaient_deux and c != null and c.consomme:
		_rendre(c)
	Jeu.dire("Cordon débranché de %s." % PRISES[PRISES_UTILES[k]], 2.5)
	Jeu.demander_sauvegarde()


## Un seul bout branché : le cordon pend entre la prise et le bout libre, qui suit la main (v29).
## Tiré plus loin que sa longueur, il se débranche tout seul.
func _process(delta: float) -> void:
	if cable_libre == null:
		return
	var c: Objet = Jeu.objets.get("C21")
	if liaison or branchees[0] == branchees[1] or c == null or not is_instance_valid(c) or c.consomme or not c.actif:
		cable_libre.visible = false
		_trop_loin = 0.0
		return
	var k := 0 if branchees[0] else 1
	var a := _bout_branche(k)
	var b := c.global_position
	var d := a.distance_to(b)
	if d > LONGUEUR_CORDON:
		# Un sursaut du suivi de la main (une image) ne débranche rien : il faut que le cordon
		# reste trop tendu un instant (v30).
		_trop_loin += delta
		if _trop_loin >= DUREE_ARRACHEMENT:
			_arracher(k)
			return
		d = LONGUEUR_CORDON
		b = a + (b - a).normalized() * LONGUEUR_CORDON
	else:
		_trop_loin = 0.0
	cable_libre.visible = true
	var creux := 0.03 + 0.3 * (1.0 - d / LONGUEUR_CORDON)
	var precedent := a
	for s in SEGMENTS_CORDON:
		var u := (s + 1) / float(SEGMENTS_CORDON)
		var pt := a.lerp(b, u) + Vector3(0, -creux * sin(u * PI), 0)
		var dir := pt - precedent
		var seg: MeshInstance3D = _segments_cordon[s]
		if dir.length() < 0.001:
			seg.visible = false
		else:
			seg.visible = true
			var haut := Vector3.UP if absf(dir.normalized().y) < 0.95 else Vector3.RIGHT
			var base := Basis.looking_at(dir, haut) * Basis(Vector3.RIGHT, PI / 2)
			seg.global_transform = Transform3D(base * Basis.from_scale(Vector3(1, dir.length() + 0.004, 1)), (precedent + pt) / 2)
		precedent = pt


func _bout_branche(k: int) -> Vector3:
	return (prises[k] as Node3D).global_transform * Vector3(0, 0, 0.055)


## Un seul bout branché, le cordon libre doit pouvoir atteindre sa prise : relu de la
## sauvegarde (objet tenu gardé à son point de récupération) ou rappelé, il revient sur sa
## tablette, sous le standard, s'il est trop loin. Le branchement est gardé (v30).
func garder_cordon_a_portee() -> bool:
	var c: Objet = Jeu.objets.get("C21")
	if liaison or branchees[0] == branchees[1] or c == null or c.consomme or c.tenu or not c.actif:
		return false
	var k := 0 if branchees[0] else 1
	if c.global_position.distance_to(_bout_branche(k)) <= LONGUEUR_CORDON * 0.9:
		return false
	c.recuperer()
	return true


## Le cordon a été tiré trop loin : le bout branché sort de sa prise.
func _arracher(k: int) -> void:
	_trop_loin = 0.0
	branchees[k] = false
	_montrer_prises()
	cable_libre.visible = false
	Sons.jouer("sfx_cle", (prises[k] as Node3D).global_position, -6.0, 1.1)
	Jeu.dire("Le cordon est trop court pour aller plus loin : il s'est débranché de %s." % PRISES[PRISES_UTILES[k]], 4.0)
	Jeu.demander_sauvegarde()


func _rendre(o: Objet) -> void:
	o.consomme = false
	o.activer_objet(true)
	o.recuperer()


func appuyer_liaison() -> void:
	if liaison:
		Jeu.dire("La liaison avec les archives est déjà établie.", 3.0)
		return
	if not courant:
		Sons.jouer("sfx_erreur", bouton_liaison.global_position, -10.0)
		Jeu.dire("Rien ne se passe : le standard n'est pas alimenté.", 3.5)
		return
	if not (branchees[0] and branchees[1]):
		Sons.jouer("sfx_erreur", bouton_liaison.global_position, -8.0)
		var manque := []
		for k in 2:
			if not branchees[k]:
				manque.append(PRISES[PRISES_UTILES[k]])
		Jeu.dire("Pas de liaison : le cordon n'est pas branché sur %s." % " ni sur ".join(PackedStringArray(manque)), 4.0)
		return
	etablir_liaison(true)


func etablir_liaison(avec_son: bool) -> void:
	if liaison:
		return
	liaison = true
	branchees = [true, true]
	Jeu.poser("liaison")
	var c: Objet = Jeu.objets.get("C21")
	if c != null and not c.consomme:
		c.consommer()
	_montrer_prises()
	voyant_standard.material_override = _mat_voyant("vert")
	if not avec_son:
		return
	Sons.jouer("sfx_succes", bouton_liaison.global_position, -6.0)
	var flux := Sons.flux("voix_liaison")
	var duree := 5.0
	if flux != null:
		_hp_standard.stream = flux
		_hp_standard.play()
		duree = flux.get_length() + 0.5
	Jeu.afficher_sous_titre(ANNONCE_LIAISON, duree)


# =========================================================================
# E15 : lecteur de la grille des archives
# =========================================================================

func _lecteur_grille() -> void:
	var t := Fab.t_pos(Vector3(Aile.GRILLE.x - Aile.E / 2 - 0.015, 1.2, Aile.GRILLE.z - 0.82), Vector3(0, -90, 0))
	var r := _lecteur("LecteurGrille", "Lecteur de badge des archives", t, "couloir")
	lecteur_grille = r[0]
	voyant_grille = r[1]
	lecteur_grille.fn_invite = func(tenu): return "Lecteur de badge des archives" if tenu == null or not BADGES.has(tenu.id_objet) else "Présenter le badge"
	lecteur_grille.sur_activer = func(_t): Jeu.dire(_etat_lecteur_grille(), 4.0)
	lecteur_grille.condition_recevoir = func(o): return BADGES.has(o.id_objet) and not grille_ouverte
	lecteur_grille.sur_recevoir = func(o):
		if grille_ouverte:
			return
		if not courant or not liaison:
			_refus(_etat_lecteur_grille())
			return
		if o.id_objet != "B21":
			_refus("Le lecteur refuse ce badge : les archives demandent un badge du personnel soignant.")
			return
		ouvrir_grille(true)


## Ce qui manque encore, dit précisément.
func _etat_lecteur_grille() -> String:
	if grille_ouverte:
		return "Accès autorisé : la grille est ouverte."
	if not courant:
		return "Le lecteur de la grille est éteint : le courant du secteur B n'est pas rétabli."
	if not liaison:
		return "Le lecteur est allumé, mais il affiche « liaison absente » : le standard du poste n'a pas établi la liaison avec les archives."
	return "Le lecteur attend l'identification du personnel : présente un badge de service."


func ouvrir_grille(avec_animation: bool) -> void:
	if grille_ouverte:
		return
	grille_ouverte = true
	Jeu.poser("grille_ouverte")
	voyant_grille.material_override = _mat_voyant("vert")
	aile.grille.desactive = true
	aile.grille.collision_layer = 0
	var bloc: CollisionShape3D = aile.bloqueurs["grille"]
	if not avec_animation:
		aile.grille_pivot.rotation_degrees.y = 90.0
		aile.passage_grille = true
		bloc.set_deferred("disabled", true)
		return
	Sons.jouer("sfx_succes", lecteur_grille.global_position, -8.0)
	Sons.jouer("sfx_verrou_issue", aile.grille.global_position, -4.0, 1.2)
	var tw := create_tween()
	tw.tween_method(func(a: float):
		aile.grille_pivot.rotation_degrees.y = a
		if a >= 75.0 and not aile.passage_grille:
			aile.passage_grille = true
			bloc.set_deferred("disabled", true), 0.0, 90.0, DUREE_GRILLE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Jeu.dire("Badge accepté. La grille des archives s'ouvre.", 3.5)


## Ce point est-il enfermé dans un meuble encore fermé (tiroir de la chambre 16, casier 2, boîte
## de maintenance) ? Les mains VR ne prennent rien à travers (v24, comme dans la chambre 17).
# =========================================================================
# Gestes à la main en VR (v29) : tiroirs, casier, couvercle, molettes
# =========================================================================

## Les clics et la gâchette à distance gardent leur action (aide pour jouer assis ou à l'écran).
func _gestes() -> void:
	for t in [tiroir_16, tiroir_16_bas]:
		var g := Geste.sur(t, Geste.Type.GLISSIERE)
		g.propriete = NodePath("position:z")
		g.ferme = _z_tiroir
		g.ouvert = _z_tiroir + 0.28
		g.axe_local = Vector3(0, 0, 1)
		g.poignee = Vector3(0, -0.035, 0.034)
		g.rayon = 0.09
		g.seuil = 0.4
		g.son = "sfx_tiroir"
		g.invite_ouvrir = "Tirer le tiroir"
		g.invite_fermer = "Pousser le tiroir"
	tiroir_16.geste.sur_fin = func(o):
		tiroir_16_ouvert = o
		if o:
			Jeu.poser("tiroir16_ouvert")
			_contenu_tiroir_16(true)
		Jeu.demander_sauvegarde()
	tiroir_16_bas.geste.sur_fin = func(o):
		tiroir_16_bas_ouvert = o
		Jeu.demander_sauvegarde()

	# Casier 2 : fermé à clé tant que la clé n'a pas servi ; ensuite la porte se pousse et se tire.
	var c2: Bouton = portes_casiers[0]
	_casier_ferme = c2.transform
	var gc := Geste.sur(c2, Geste.Type.CHARNIERE)
	gc.lire = func(): return _angle_casier
	gc.ecrire = _regler_casier
	gc.ferme = 0.0
	gc.ouvert = -105.0
	gc.axe_local = Vector3.UP
	gc.poignee = Vector3(-0.03, 1.0, 0.47)
	gc.rayon = 0.12
	gc.seuil = 0.4
	gc.duree_max = 0.6
	gc.son = "sfx_porte"
	gc.son_hauteur = 1.6
	gc.invite_ouvrir = "Ouvrir le casier 2"
	gc.invite_fermer = "Fermer le casier 2"
	gc.invite_bloque = "Casier 2 (fermé à clé)"
	gc.disponible = func(): return true
	gc.verrouille = func(): return not casier_ouvert
	gc.sur_bloque = func(): c2.sur_activer.call(null)
	# L'accès suit l'angle (_regler_casier) ; ici, seulement l'état atteint, pour la sauvegarde.
	gc.sur_fin = func(o):
		casier_ferme_main = not o
		Jeu.demander_sauvegarde()

	# Couvercle de la boîte : il se soulève à la main quand les trois molettes sont bonnes.
	_couvercle_ferme = couvercle.transform
	var gb := Geste.sur(couvercle, Geste.Type.CHARNIERE)
	gb.lire = func(): return _angle_couvercle
	gb.ecrire = _regler_couvercle
	gb.ferme = 0.0
	gb.ouvert = -105.0
	gb.axe_local = (_couvercle_ferme.basis * Vector3.RIGHT).normalized()
	gb.poignee = Vector3(0, 0.007, 0.27)
	gb.rayon = 0.09
	gb.seuil = 0.4
	gb.son = "sfx_trappe"
	gb.invite_ouvrir = "Soulever le couvercle"
	gb.invite_fermer = "Rabattre le couvercle"
	gb.invite_bloque = "Couvercle verrouillé"
	gb.disponible = func(): return true
	gb.verrouille = func(): return not boite_ouverte and cadrans != COMBINAISON
	gb.sur_bloque = tirer_loquet
	gb.sur_fin = func(o):
		if o and not boite_ouverte:
			_deverrouiller_boite()
			Jeu.dire("La boîte s'ouvre.", 2.5)
		if boite_ouverte:
			boite_fermee_main = not o
		Jeu.demander_sauvegarde()

	# Molettes : on les serre et on tourne le poignet, un cran tous les 40 degrés, dans les deux sens.
	for i in molettes.size():
		var m: Bouton = molettes[i]
		_bases_molettes.append(m.transform)
		var gm := Geste.sur(m, Geste.Type.CRANS)
		gm.axe_local = (m.transform.basis * Vector3(0, 0, 1)).normalized()
		gm.poignee = Vector3(0, 0, 0.02)
		gm.rayon = 0.06
		gm.pas = 40.0
		gm.invite_ouvrir = "Tourner la molette"
		gm.sur_cran = func(sens): tourner_molette(i, true, sens)
		gm.sur_tourne = func(angle: float):
			m.transform = (_bases_molettes[i] as Transform3D) * Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(angle)), Vector3.ZERO)


func dans_meuble_ferme(p: Vector3) -> bool:
	if tiroir_16 != null and tiroir_16.position.z - _z_tiroir <= 0.06:
		var l: Vector3 = tiroir_16.to_local(p)
		if absf(l.x) < 0.25 and l.y > -0.07 and l.y < 0.10 and l.z > -0.49 and l.z < 0.0:
			return true
	if not casier_degage:
		var c: Vector3 = aile.casiers.affine_inverse() * p
		if c.x > 4.85 and c.x < 5.45 and c.z > 0.55 and c.z < 1.1 and c.y < 1.95:
			return true
	if not boite_degagee and boite != null:
		var b: Vector3 = boite.to_local(p)
		if absf(b.x) < 0.2 and b.y > 0.0 and b.y < 0.22 and absf(b.z) < 0.125:
			return true
	return false


## La fin du chapitre commence : plus aucune voix du standard par-dessus l'annonce des archives (v24).
func arreter_voix() -> void:
	if _hp_standard != null:
		_hp_standard.stop()


# =========================================================================
# Sauvegarde et reprise
# =========================================================================

## Ce que les drapeaux ne disent pas : molettes, prises du standard, tiroirs ouverts.
func etat_pieces() -> Dictionary:
	return {
		"cadrans": [int(cadrans[0]), int(cadrans[1]), int(cadrans[2])],
		"prises": [bool(branchees[0]), bool(branchees[1])],
		"tiroir16": tiroir_16_ouvert,
		"tiroir16_bas": tiroir_16_bas_ouvert,
		# v30 : casier et boîte refermés à la main après leur ouverture (absent = ouverts).
		"casier_ferme": casier_ferme_main,
		"boite_fermee": boite_fermee_main,
	}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	if d.has("cadrans"):
		var c = d["cadrans"]
		if typeof(c) != TYPE_ARRAY or c.size() != 3:
			return false
		for x in c:
			if not Jeu._nombre_fini(x) or float(x) != floorf(float(x)) or int(x) < 0 or int(x) > 2:
				return false
	if d.has("prises"):
		var p = d["prises"]
		if typeof(p) != TYPE_ARRAY or p.size() != 2 or typeof(p[0]) != TYPE_BOOL or typeof(p[1]) != TYPE_BOOL:
			return false
	for cle in ["tiroir16", "tiroir16_bas", "casier_ferme", "boite_fermee"]:
		if d.has(cle) and typeof(d[cle]) != TYPE_BOOL:
			return false
	return true


## Remet les énigmes dans l'état de la partie relue (sans animation ni son).
func restaurer_etat() -> void:
	for id in Jeu.etats_objets:
		if Jeu.objets.has(id):
			(Jeu.objets[id] as Objet).restaurer(Jeu.etats_objets[id])
	var pieces: Dictionary = Jeu.etats_pieces
	if pieces.has("cadrans"):
		for i in 3:
			cadrans[i] = clampi(int(pieces["cadrans"][i]), 0, 2)
			_montrer_cadran(i)
	if Jeu.a("tiroir16_ouvert"):
		_contenu_tiroir_16(true)
	if pieces.get("tiroir16", false):
		tiroir_16_ouvert = true
		_animer_tiroir(tiroir_16, true, false)
	if pieces.get("tiroir16_bas", false):
		tiroir_16_bas_ouvert = true
		_animer_tiroir(tiroir_16_bas, true, false)
	# Déverrouillés une fois, casier et boîte le restent ; refermés à la main, ils sont retrouvés
	# fermés et se rouvrent sans clé ni combinaison (v30). Fichier d'avant la v30 : ouverts.
	if Jeu.a("casier_ouvert"):
		ouvrir_casier(null, false)
		if bool(pieces.get("casier_ferme", false)):
			basculer_casier(false, false)
	if Jeu.a("boite_ouverte"):
		cadrans = COMBINAISON.duplicate()
		for i in 3:
			_montrer_cadran(i)
		ouvrir_boite(false)
		if bool(pieces.get("boite_fermee", false)):
			basculer_couvercle(false, false)
	if Jeu.a("local_ouvert"):
		ouvrir_local(false)
	for i in 3:
		if Jeu.a("module_%d" % (i + 1)):
			placer_module(i, Jeu.objets.get(MODULES[i]), false)
	if Jeu.a("courant"):
		retablir_courant(false)
	if Jeu.a("liaison"):
		etablir_liaison(false)
	elif pieces.has("prises"):
		branchees = [bool(pieces["prises"][0]), bool(pieces["prises"][1])]
		_montrer_prises()
	if Jeu.a("grille_ouverte"):
		ouvrir_grille(false)
	_reparer_objets()
	garder_cordon_a_portee()


## Les objets essentiels suivent les étapes franchies : ni perdus, ni en double.
func _reparer_objets() -> void:
	var utilises := {
		"K21": Jeu.a("casier_ouvert"),
		"M21": Jeu.a("module_1"), "M22": Jeu.a("module_2"), "M23": Jeu.a("module_3"),
		"C21": Jeu.a("liaison") or (branchees[0] and branchees[1]),
		# Les badges servent sans disparaître.
		"B21": false, "B22": false,
	}
	for id in utilises:
		var o: Objet = Jeu.objets.get(id)
		if o == null:
			continue
		if utilises[id] and not o.consomme:
			o.consommer()
		elif not utilises[id] and o.consomme:
			_rendre(o)
	# Un objet déjà pris en main reste accessible, où qu'il ait été laissé.
	for id in Objet.DRAPEAUX_PRISE:
		var o2: Objet = Jeu.objets.get(id)
		if o2 != null and Jeu.a(Objet.DRAPEAUX_PRISE[id]) and not o2.consomme and not o2.actif:
			o2.activer_objet(true)
