class_name SortieService
extends Node3D
## Chapitre 6 : « La dernière porte », la sortie de service (v46 : les lieux ; v47 : énigmes E41 à
## E48 dans sortie_enigmes.gd, preuves et bêtises dans sortie_extras.gd, Veilleur G-61 provisoire
## jamais hostile ; v48 : le Veilleur mobile et l'émetteur O61).
##
## Le joueur arrive dans le sas de sortie du laboratoire, reproduit tel qu'il était à la fin du
## chapitre 5 : la porte du laboratoire est fermée derrière lui (retour par le menu), la porte de
## service s'ouvre devant lui. Une galerie trop propre part vers l'est ; elle dessert le poste de
## sécurité, l'orientation et le contrôle au nord, le vestiaire, la liaison et l'atelier de
## projection au sud. Au bout, le faux hall de réintégration (aucune vraie issue) ; derrière
## l'atelier, le sas de la cour : la vraie issue, et la fin de l'acte I.
## Repère : celui du laboratoire prolongé vers l'est (le sas garde ses coordonnées). X vers l'est,
## Z vers le sud, Y vers le haut, en mètres ; emprise X 44–72, Z 0–13, plafond à 3 m, murs de
## 18 cm, portes de 1,20 m.
##
## Même contrat que Laboratoire : destination_permise, dans_limites, dans_meuble_ferme,
## etat_pieces, pieces_valides, restaurer_etat, arreter_narration, franchir_seuil,
## position_joueur, zone_sure, ancre_reprise, signal fin_chapitre.

const E := 0.18
const H := 3.0
const H_PORTE := 2.15
const L_PORTE := 1.20
const L_MODELE := 1.10
const DEPART := Vector3(46.0, 0.0, 6.0)
const CAP_DEPART := -PI / 2
const HAUT_PARLEUR := Vector3(46.0, 2.75, 4.4)
const EMPRISE := Rect2(44.0, 0.0, 28.0, 13.0)

## Intérieur de chaque lieu : rectangle (X, Z, largeur, profondeur), murs exclus (axes des murs du
## dossier décalés de 9 cm).
const ZONES := {
	"sas_labo": Rect2(44.09, 4.09, 3.82, 3.82),
	"galerie": Rect2(48.09, 4.09, 17.82, 3.82),
	"poste": Rect2(48.09, 0.09, 5.82, 3.82),
	"orientation": Rect2(54.09, 0.09, 5.82, 3.82),
	"controle": Rect2(60.09, 0.09, 5.82, 3.82),
	"vestiaire": Rect2(48.09, 8.09, 5.82, 4.82),
	"liaison": Rect2(54.09, 8.09, 5.82, 4.82),
	"atelier": Rect2(60.09, 8.09, 5.82, 4.82),
	"hall": Rect2(66.09, 4.09, 5.82, 3.82),
	"sas_cour": Rect2(66.09, 8.09, 5.82, 4.82),
}
## Lieux où aucune rencontre n'entrera (dossier) : tout sauf l'atelier, dont le refuge reste sûr.
const ZONES_SURES := ["sas_labo", "galerie", "poste", "orientation", "controle", "vestiaire", "liaison", "hall", "sas_cour"]
## Refuge de l'atelier, ouvert à l'est (dossier).
const REFUGE_ATELIER := Rect2(60.35, 8.35, 1.9, 1.8)
## Même règle qu'au sous-sol et au laboratoire : protégé quand le corps est sur le sol vert,
## refuge et bande de 35 cm devant son ouverture.
const MARGE_OUVERTURE := 0.35
## Meubles faits avec Blender (v61) : outils/modeles/sortie.py.
const MODELES := "res://modeles/sortie.glb"
## Socle (station) du Veilleur G-61, dans l'atelier (dossier ; le robot arrive en v48).
const SOCLE_G61 := Vector3(64.7, 0.0, 11.8)
## L'émetteur de service O61 (v49) : sur le socle de recharge du vestiaire ; sa recharge sur la
## face avant du socle et au pupitre du refuge de l'atelier ; la cible de simulation au mur sud.
const POSITION_O61 := Vector3(53.4, 1.045, 12.55)
const RECHARGE_VESTIAIRE := Vector3(53.4, 0.78, 12.36)
const CIBLE_SIMULATION := Vector3(51.2, 1.4, 12.85)
## Seuil de fin : le sas de la cour, à 60 cm au moins de sa porte (X = 66).
const SEUIL_COUR := Rect2(66.69, 8.09, 5.22, 4.82)
## v51 (audit n°10, A10-02) : contrat du seuil = le centre du corps réel du joueur à au moins
## cette marge à l'intérieur de SEUIL_COUR. 0,25 m = rayon de la plus grosse capsule du joueur
## (PC 0,25 ; VR 0,2) : la capsule entière est alors dans le sas, à 60 cm au moins de la porte.
const MARGE_SEUIL := 0.25
## Couche de rendu de chaque lieu : sa lumière n'éclaire que lui.
const COUCHES := {
	"sas_labo": 4, "galerie": 8, "poste": 16, "orientation": 32, "controle": 64,
	"vestiaire": 128, "liaison": 256, "atelier": 512, "hall": 1024, "sas_cour": 2048,
}
## Portes. angle 0 : s'ouvre vers le nord ; 180 : vers le sud ; -90 : vers l'est. La plaque est
## du côté « de ». Recette L6-12 : au départ, seuls le poste, l'orientation et le vestiaire sont
## ouverts (la galerie après l'arrivée) ; hall, contrôle, liaison, atelier et sas de la cour
## attendent leurs autorisations (énigmes de la v47). La porte du laboratoire et la porte
## extérieure restent condamnées dans ce chapitre.
const PORTES := {
	"service": {"de": "sas_labo", "vers": "galerie", "centre": Vector3(48.0, 0, 6.0), "angle": -90.0, "plaque": "SORTIE DE SERVICE", "etat": "verrouillee"},
	"poste": {"de": "galerie", "vers": "poste", "centre": Vector3(51.0, 0, 4.0), "angle": 0.0, "plaque": "POSTE DE SÉCURITÉ", "etat": "ouverte"},
	"orientation": {"de": "galerie", "vers": "orientation", "centre": Vector3(57.0, 0, 4.0), "angle": 0.0, "plaque": "ORIENTATION", "etat": "ouverte"},
	"controle": {"de": "galerie", "vers": "controle", "centre": Vector3(63.0, 0, 4.0), "angle": 0.0, "plaque": "CONTRÔLE", "etat": "verrouillee"},
	"vestiaire": {"de": "galerie", "vers": "vestiaire", "centre": Vector3(51.0, 0, 8.0), "angle": 180.0, "plaque": "VESTIAIRE", "etat": "ouverte"},
	"liaison": {"de": "galerie", "vers": "liaison", "centre": Vector3(57.0, 0, 8.0), "angle": 180.0, "plaque": "LIAISON", "etat": "verrouillee"},
	"atelier": {"de": "galerie", "vers": "atelier", "centre": Vector3(63.0, 0, 8.0), "angle": 180.0, "plaque": "ATELIER DE PROJECTION", "etat": "verrouillee"},
	"hall": {"de": "galerie", "vers": "hall", "centre": Vector3(66.0, 0, 6.0), "angle": -90.0, "plaque": "HALL DE RÉINTÉGRATION", "etat": "verrouillee"},
	"cour": {"de": "atelier", "vers": "sas_cour", "centre": Vector3(66.0, 0, 10.5), "angle": -90.0, "plaque": "COUR — SERVICE", "etat": "verrouillee"},
	"laboratoire": {"de": "sas_labo", "vers": "sas_labo", "centre": Vector3(44.0, 0, 6.0), "angle": 90.0, "plaque": "LABORATOIRE L-04", "etat": "condamnee"},
	"exterieur": {"de": "sas_cour", "vers": "sas_cour", "centre": Vector3(72.0, 0, 10.5), "angle": -90.0, "plaque": "SORTIE — PÉRIMÈTRE", "etat": "condamnee"},
}
## Par quelle porte, et depuis quel lieu, on entre dans chaque lieu.
const ACCES := {
	"galerie": ["service", "sas_labo"],
	"poste": ["poste", "galerie"], "orientation": ["orientation", "galerie"], "controle": ["controle", "galerie"],
	"vestiaire": ["vestiaire", "galerie"], "liaison": ["liaison", "galerie"], "atelier": ["atelier", "galerie"],
	"hall": ["hall", "galerie"], "sas_cour": ["cour", "atelier"],
}
const ANGLE_OUVERT := 95.0
const ANGLE_PASSAGE := 80.0
const DUREE_PORTE := 2.0
## Textes du dossier (02, messages d'état) quand il y en a un ; sinon une phrase dans le même ton.
const MESSAGES_VERROU := {
	"service": "Procédure de sortie en cours. Veuillez patienter.",
	"hall": "Formalités non validées. Consultez le poste.",
	"controle": "Carte ACCÈS CONTRÔLE requise.",
	"atelier": "Routage service non sélectionné. Accès atelier fermé.",
	"liaison": "Liaison coupée : circuit de surveillance actif.",
	"cour": "Autorisation cour requise.",
	"laboratoire": "La porte du laboratoire s'est refermée derrière toi. Pour y revenir : menu Partie.",
	"exterieur": "Périmètre fermé.",
}
## Points de reprise (x, z, cap) et ce qu'ils exigent (dossier, 03). v46 : seule l'entrée peut
## servir ; les autres attendent leurs étapes (v47, v48) et ramènent à l'entrée d'ici là. Cap :
## 0 regarde le nord, -PI/2 l'est, PI le sud.
const ANCRES := {
	"sortie_entree": {"pos": Vector3(46.0, 0.0, 6.0), "cap": -PI / 2, "conditions": []},
	"sortie_controle": {"pos": Vector3(63.0, 0.0, 2.4), "cap": 0.0, "conditions": ["s6_derivation"]},
	"sortie_refuge": {"pos": Vector3(61.3, 0.0, 9.25), "cap": -PI / 2, "conditions": ["s6_g61_vu"]},
	"sortie_apres_g61": {"pos": Vector3(63.0, 0.0, 6.0), "cap": -PI / 2, "conditions": ["s6_g61_resolu"]},
	"sortie_choix": {"pos": Vector3(57.0, 0.0, 6.0), "cap": PI, "conditions": ["s6_choix"]},
}
## Annonce de l'arrivée (V61), en sous-titre (pas encore de voix enregistrée).
const ANNONCE := "Haut-parleur : « Félicitations, patient 17. Votre procédure est terminée. Nous vous souhaitons une excellente réintégration dans le monde extérieur. »"

@warning_ignore("unused_signal")
signal fin_chapitre

## Pose des modèles Blender (v61).
var decor: DecorGlb
var lampes: Dictionary = {}
var monde: StaticBody3D
var objets_noeud: Node3D
var lumieres: Node3D
var lots: Dictionary = {}
var vantaux: Dictionary = {}
var bloqueurs: Dictionary = {}
var zone_niveau: Area3D
var chapitre_fini := false
var _sol: ShaderMaterial
var _sols: Dictionary = {}
var _en_ouverture := {}
var _ouvertes := {}
var _tweens: Array = []
## Repères des pupitres et étiquettes du décor que les énigmes mettent à jour (v47).
var pupitres: Dictionary = {}
var etiquettes: Dictionary = {}
var enigmes: EnigmesSortie
var extras: ExtrasSortie
var zone_atelier: Area3D
var seuil_cour: Area3D
## Image du faux hall (ciel plat) : elle s'éteint doucement après la dérivation (E44).
var ciel_hall: MeshInstance3D
## v49 : combat fictif (même moteur qu'au sous-sol et au laboratoire), émetteur O61, sa ceinture,
## et la rencontre du Veilleur G-61.
var combat: CombatManager
var emetteur: Stabilisateur
var ceinture: Ceinture
var rencontres: RencontresSortie
var _mat_ciel: StandardMaterial3D
var _tween_ciel: Tween


func _ready() -> void:
	Jeu.objets.clear()
	Fab.init()
	add_to_group("niveau")
	monde = StaticBody3D.new()
	monde.name = "Monde"
	monde.collision_layer = 1
	monde.collision_mask = 0
	add_child(monde)
	objets_noeud = Node3D.new()
	objets_noeud.name = "Objets"
	objets_noeud.add_to_group("objets_monde")
	add_child(objets_noeud)
	lumieres = Node3D.new()
	lumieres.name = "Lumieres"
	add_child(lumieres)
	for z in ZONES:
		lots[z] = Fab.Lot.new()
	decor = DecorGlb.new(self, COUCHES, [MODELES])
	_sols_et_plafonds()
	_murs()
	for nom in PORTES:
		_porte(nom)
	_sas_labo()
	_galerie()
	_poste()
	_orientation()
	_controle()
	_vestiaire()
	_liaison()
	_atelier()
	_hall()
	_sas_cour()
	Charte.poser_repere(self, _lot("sas_labo"), 6, Fab.t_pos(Vector3(47.91, 1.6, 7.2), Vector3(0, -90, 0)))
	_lumieres()
	zone_niveau = _zone_joueur("ZoneNiveau", EMPRISE)
	zone_atelier = _zone_joueur("ZoneAtelier", (ZONES["atelier"] as Rect2).grow(-0.3))
	# Fin du chapitre : le corps entier dans le sas de la cour (à 60 cm de la porte au moins).
	seuil_cour = _zone_joueur("SeuilCour", SEUIL_COUR)
	seuil_cour.body_entered.connect(func(_b): franchir_seuil())
	combat = CombatManager.new(self)
	combat.name = "Combat"
	add_child(combat)
	enigmes = EnigmesSortie.new(self)
	enigmes.name = "Enigmes"
	add_child(enigmes)
	enigmes.construire()
	extras = ExtrasSortie.new(self)
	extras.name = "Extras"
	add_child(extras)
	extras.construire()
	emetteur = Stabilisateur.new(self)
	emetteur.name = "Emetteur"
	emetteur.regler_o61(POSITION_O61)
	add_child(emetteur)
	emetteur.construire()
	emetteur.cible_simulation = CIBLE_SIMULATION
	emetteur.ajouter_recharge(Fab.t_pos(RECHARGE_VESTIAIRE, Vector3(0, 180, 0)), "vestiaire")
	emetteur.ajouter_recharge(enigmes._sur_pupitre("atelier", 0.0, -0.235), "atelier")
	rencontres = RencontresSortie.new(self)
	rencontres.name = "Rencontres"
	add_child(rencontres)
	rencontres.construire()
	emetteur.fn_cibles = rencontres.cibles
	ceinture = Ceinture.new()
	ceinture.id_outil = "O61"
	ceinture.drapeau = "s6_o61"
	ceinture.nom_outil = "l'émetteur"
	add_child(ceinture)
	zone_atelier.body_entered.connect(func(_b): enigmes.entrer_atelier())
	for z in ZONES:
		(lots[z] as Fab.Lot).valider(self, "Decor_" + z, COUCHES[z])
	Sons.etouffer_couloir(false)
	Jeu.source_pieces = etat_pieces


# =========================================================================
# Sols, plafonds, murs (mêmes règles que le laboratoire)
# =========================================================================

## Direction artistique (dossier) : galerie et faux hall trop propres (crème, plinthe dorée, sol
## clair et sec), bureaux à peine usés, liaison chaude, atelier et sas de la cour bruts. Le sas
## reproduit garde les murs du laboratoire. Les matériaux sont partagés (un par ambiance).
const AMBIANCE_ZONE := {
	"galerie": "propre", "hall": "propre", "poste": "bureau", "orientation": "bureau", "controle": "bureau",
	"vestiaire": "bureau", "liaison": "doux", "atelier": "brut", "sas_cour": "brut",
}


static func mur_de(zone: String) -> Material:
	match AMBIANCE_ZONE.get(zone, ""):
		"propre":
			return Fab.usure("mur_sortie_propre", {"couleur": Color("#ddd3ba"), "couleur_bande": Color("#b49c68"), "hauteur_bande": 0.95,
				"couleur_ecaille": Color("#e6dfcc"), "ecaillage": 0.0, "coulures": 0.0, "salete": 0.06, "echelle": 0.42,
				"rugosite": 0.6, "contraste": 0.05})
		"bureau":
			return Fab.usure("mur_sortie_bureau", {"couleur": Color("#c9c2a8"), "couleur_bande": Color("#7d8a7a"), "hauteur_bande": 1.1,
				"couleur_ecaille": Color("#d8d2bf"), "ecaillage": 1.0, "seuil_ecaille": 0.74, "coulures": 0.2, "salete": 0.25,
				"echelle": 0.42, "rugosite": 0.8, "contraste": 0.1})
		"doux":
			return Fab.usure("mur_sortie_doux", {"couleur": Color("#cdb99a"), "couleur_bande": Color("#8a6f52"), "hauteur_bande": 1.0,
				"couleur_ecaille": Color("#dccbb0"), "ecaillage": 1.0, "seuil_ecaille": 0.76, "salete": 0.25, "echelle": 0.42,
				"rugosite": 0.85, "contraste": 0.1})
		"brut":
			return Fab.usure("mur_sortie_brut", {"couleur": Color("#7f817c"), "couleur_bande": Color("#5c5f5b"), "hauteur_bande": 1.2,
				"couleur_ecaille": Color("#9a9b94"), "ecaillage": 1.0, "seuil_ecaille": 0.7, "coulures": 0.8, "salete": 0.6,
				"echelle": 0.5, "rugosite": 0.92, "contraste": 0.18})
	return Charte.mur(5)


func _sol_de(zone: String) -> ShaderMaterial:
	var amb: String = AMBIANCE_ZONE.get(zone, "")
	if amb == "":
		# Le sas du laboratoire : le même sol que de l'autre côté (v64).
		if not _sols.has(amb):
			_sols[amb] = Charte.sol(5)
		return _sols[amb]
	if amb != "propre" and amb != "brut":
		return _sol
	if not _sols.has(amb):
		var m := Fab.shader_mat("res://shaders/sol.gdshader")
		if amb == "propre":
			m.set_shader_parameter("clair", Color("#e6dfcb"))
			m.set_shader_parameter("sombre", Color("#b8a888"))
			m.set_shader_parameter("joint", Color("#8f8570"))
			m.set_shader_parameter("humidite", 0.05)
		else:
			m.set_shader_parameter("clair", Color("#8d8f88"))
			m.set_shader_parameter("sombre", Color("#575b57"))
			m.set_shader_parameter("humidite", 0.7)
		_sols[amb] = m
	return _sols[amb]


func _sols_et_plafonds() -> void:
	_sol = Fab.shader_mat("res://shaders/sol.gdshader")
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		_dalle(r, COUCHES[z], _sol_de(z))
		var c := r.get_center()
		(lots[z] as Fab.Lot).boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, H + 0.05, c.y)), Fab.m_plafond())
		Fab.collision(monde, Vector3(r.size.x, 0.1, r.size.y), Vector3(c.x, H + 0.05, c.y))
	Fab.collision(monde, Vector3(EMPRISE.size.x + 0.6, 0.1, EMPRISE.size.y + 0.6), Vector3(EMPRISE.get_center().x, -0.05, EMPRISE.get_center().y))


func _dalle(r: Rect2, couche: int, mat: ShaderMaterial = null) -> void:
	var sol := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(r.size.x, 0.1, r.size.y)
	sol.mesh = bm
	var c := r.get_center()
	sol.position = Vector3(c.x, -0.05, c.y)
	sol.material_override = mat if mat != null else _sol
	sol.layers = couche
	sol.name = "Sol"
	add_child(sol)


func _lot(zone: String) -> Fab.Lot:
	return lots.get(zone) as Fab.Lot


static func _trou(centre: float, largeur := L_PORTE, hauteur := H_PORTE) -> Array:
	return [centre - largeur / 2, centre + largeur / 2, hauteur]


## Mur le long de X (il sépare le nord du sud), centré sur Z = zc, de x0 à x1.
func _mur_x(zc: float, x0: float, x1: float, trous: Array, nord: String, sud: String) -> void:
	var bords := [x0]
	for t in trous:
		bords.append(t[0])
		bords.append(t[1])
	bords.append(x1)
	for i in range(0, bords.size(), 2):
		_pan(Vector3((bords[i] + bords[i + 1]) / 2, H / 2, zc), Vector3(bords[i + 1] - bords[i], H, E), false, nord, sud)
	for t in trous:
		var hp: float = t[2]
		_pan(Vector3((t[0] + t[1]) / 2, (hp + H) / 2, zc), Vector3(t[1] - t[0], H - hp, E), false, nord, sud)


## Mur le long de Z (il sépare l'ouest de l'est), centré sur X = xc, de z0 à z1.
func _mur_z(xc: float, z0: float, z1: float, trous: Array, ouest: String, est: String) -> void:
	var bords := [z0]
	for t in trous:
		bords.append(t[0])
		bords.append(t[1])
	bords.append(z1)
	for i in range(0, bords.size(), 2):
		_pan(Vector3(xc, H / 2, (bords[i] + bords[i + 1]) / 2), Vector3(E, H, bords[i + 1] - bords[i]), true, ouest, est)
	for t in trous:
		var hp: float = t[2]
		_pan(Vector3(xc, (hp + H) / 2, (t[0] + t[1]) / 2), Vector3(E, H - hp, t[1] - t[0]), true, ouest, est)


## Un pan de mur plein : une collision, et une demi-épaisseur visible par côté.
func _pan(centre: Vector3, taille: Vector3, le_long_de_z: bool, cote_a: String, cote_b: String) -> void:
	if taille.x <= 0.001 or taille.y <= 0.001 or taille.z <= 0.001:
		return
	Fab.collision(monde, taille, centre)
	var demi := taille
	var decalage := Vector3.ZERO
	if le_long_de_z:
		demi.x = E / 2
		decalage.x = E / 4
	else:
		demi.z = E / 2
		decalage.z = E / 4
	if cote_a != "":
		_lot(cote_a).boite(demi, Fab.t_pos(centre - decalage), mur_de(cote_a))
	if cote_b != "":
		_lot(cote_b).boite(demi, Fab.t_pos(centre + decalage), mur_de(cote_b))


func _murs() -> void:
	var a := -E / 2
	var b := 13.0 + E / 2
	var nord := ["poste", "orientation", "controle"]
	var sud := ["vestiaire", "liaison", "atelier"]
	# Le sas (reproduit du laboratoire) : nord, sud, la porte du laboratoire à l'ouest (condamnée,
	# mur plein), la porte de service à l'est.
	_mur_x(4.0, 44.0 - E / 2, 48.0, [], "", "sas_labo")
	_mur_x(8.0, 44.0 - E / 2, 48.0, [], "sas_labo", "")
	_mur_z(44.0, 4.0, 8.0, [], "", "sas_labo")
	_mur_z(48.0, a, 4.0, [], "", "poste")
	_mur_z(48.0, 4.0, 8.0, [_trou(6.0)], "sas_labo", "galerie")
	_mur_z(48.0, 8.0, b, [], "", "vestiaire")
	# Galerie : murs nord (Z = 4) et sud (Z = 8), une porte par salle.
	for i in 3:
		var x0 := 48.0 + i * 6.0
		_mur_x(4.0, x0, x0 + 6.0, [_trou(x0 + 3.0)], nord[i], "galerie")
		_mur_x(8.0, x0, x0 + 6.0, [_trou(x0 + 3.0)], "galerie", sud[i])
		_mur_x(0.0, x0, x0 + 6.0, [], "", nord[i])
		_mur_x(13.0, x0, x0 + 6.0, [], sud[i], "")
	# Cloisons entre les salles : aucun passage latéral.
	_mur_z(54.0, a, 4.0, [], "poste", "orientation")
	_mur_z(60.0, a, 4.0, [], "orientation", "controle")
	_mur_z(66.0, a, 4.0, [], "controle", "")
	_mur_z(54.0, 8.0, 13.0, [], "vestiaire", "liaison")
	_mur_z(60.0, 8.0, 13.0, [], "liaison", "atelier")
	# Bout de la galerie : le faux hall (porte X = 66, Z = 6) ; l'atelier donne sur le sas de la
	# cour (porte X = 66, Z = 10,5). Aucun passage entre le hall et la cour (mur plein Z = 8).
	_mur_z(66.0, 4.0, 8.0, [_trou(6.0)], "galerie", "hall")
	_mur_z(66.0, 8.0, b, [_trou(10.5)], "atelier", "sas_cour")
	_mur_x(4.0, 66.0, 72.0 + E / 2, [], "", "hall")
	_mur_x(8.0, 66.0, 72.0 + E / 2, [], "hall", "sas_cour")
	_mur_x(13.0, 66.0, 72.0 + E / 2, [], "sas_cour", "")
	# Le fond du hall est un mur plein décoré ; la porte extérieure (X = 72) est condamnée, mur
	# plein derrière elle (raccord du chapitre 7).
	_mur_z(72.0, 4.0, 8.0, [], "hall", "")
	_mur_z(72.0, 8.0, 13.0, [], "sas_cour", "")
	# Seuils : le sol continue sous chaque porte qui s'ouvre.
	for nom in PORTES:
		var p: Dictionary = PORTES[nom]
		if p["etat"] == "condamnee":
			continue
		var c: Vector3 = p["centre"]
		var couches: int = int(COUCHES[p["de"]]) | int(COUCHES[p["vers"]])
		if _porte_dans_mur_z(nom):
			_dalle(Rect2(c.x - E / 2, c.z - L_PORTE / 2, E, L_PORTE), couches)
		else:
			_dalle(Rect2(c.x - L_PORTE / 2, c.z - E / 2, L_PORTE, E), couches)


static func _porte_dans_mur_z(nom: String) -> bool:
	return absf(absf(float(PORTES[nom]["angle"])) - 90.0) < 1.0


# =========================================================================
# Portes
# =========================================================================

static func repere_porte(nom: String) -> Transform3D:
	var p: Dictionary = PORTES[nom]
	return Fab.t_pos(p["centre"], Vector3(0, float(p["angle"]), 0))


static func _elargir() -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3(L_PORTE / L_MODELE, 1, 1)), Vector3.ZERO)


func _porte(nom: String) -> void:
	var p: Dictionary = PORTES[nom]
	var repere := repere_porte(nom)
	var couches: int = int(COUCHES[p["de"]]) | int(COUCHES[p["vers"]])
	var etat: String = p["etat"]
	var cadre := Fab.Lot.new()
	cadre.modele("CadrePorte", repere * _elargir() * Fab.t_pos(Vector3(-2.8, 0, -4.89)))
	cadre.valider(self, "Cadre_" + nom, couches)
	var v := Bouton.new()
	v.name = "Porte_" + nom
	v.nom = "Porte"
	# Une porte condamnée est plaquée contre le mur plein, du côté du joueur (côté de la plaque).
	var dz := E / 2 + 0.04 if etat == "condamnee" else -0.12
	v.transform = repere * Fab.t_pos(Vector3(-L_PORTE / 2, 0, dz), Vector3(0, ANGLE_OUVERT if etat == "ouverte" else 0.0, 0))
	add_child(v)
	var maillage := Fab.instance_modele(v, "Porte")
	maillage.layers = couches
	maillage.scale.x = L_PORTE / L_MODELE
	if etat == "ouverte":
		v.forme_boite(Vector3(L_PORTE, 2.14, 0.05), Vector3(L_PORTE / 2, 1.07, 0))
	elif etat == "condamnee":
		v.forme_boite(Vector3(L_PORTE, 2.14, 0.12), Vector3(L_PORTE / 2, 1.07, 0.03))
	else:
		v.forme_boite(Vector3(L_PORTE, 2.14, 0.27), Vector3(L_PORTE / 2, 1.07, 0.11))
	vantaux[nom] = v
	# Le joueur ne heurte jamais un vantail : ce bloc invisible ferme le passage. Une porte
	# condamnée est devant un mur plein (aucun trou derrière elle).
	if etat != "condamnee":
		var bloc := Fab.collision(monde, Vector3(L_PORTE, H_PORTE, E), p["centre"] + Vector3(0, H_PORTE / 2, 0), Vector3(0, float(p["angle"]), 0))
		bloc.disabled = etat == "ouverte"
		bloqueurs[nom] = bloc
	_lot(p["de"]).boite(Vector3(0.95, 0.15, 0.012), repere * Fab.t_pos(Vector3(0, 2.45, E / 2 + 0.006)), Fab.simple("plaque_sortie", Color("#e6e2d4"), 0.7))
	var plaque := Fab.texte(self, p["plaque"], Vector3.ZERO, 46 if str(p["plaque"]).length() > 16 else 52, 0.0011, Vector3.ZERO, Color("#22241f"))
	plaque.transform = repere * Fab.t_pos(Vector3(0, 2.45, E / 2 + 0.014))
	plaque.name = "Plaque_" + nom
	if etat == "ouverte":
		v.fn_invite = func(_t): return "Porte"
	else:
		v.fn_invite = func(_t): return "Porte" if porte_ouverte(nom) else ("Porte condamnée" if etat == "condamnee" else "Porte verrouillée")
		v.sur_activer = func(_t):
			if porte_ouverte(nom) or _en_ouverture.has(nom):
				return
			Sons.jouer("sfx_verrou", v.global_position, -8.0, 1.2)
			Jeu.dire(MESSAGES_VERROU.get(nom, "Verrouillé."), 3.5)


## Ouvre une porte verrouillée (jamais une porte condamnée) et la laisse ouverte. Le passage ne
## se libère que lorsque le vantail est assez ouvert (dossier : collision jusqu'à ouverture
## suffisante, aucun déplacement de caméra).
func ouvrir_porte(nom: String, avec_animation: bool) -> void:
	if not PORTES.has(nom) or PORTES[nom]["etat"] == "condamnee" or porte_ouverte(nom) or _en_ouverture.has(nom):
		return
	var p: Dictionary = PORTES[nom]
	var v: Bouton = vantaux[nom]
	var ferme := repere_porte(nom) * Fab.t_pos(Vector3(-L_PORTE / 2, 0, -0.12))
	var bloc: CollisionShape3D = bloqueurs[nom]
	if not avec_animation or not is_inside_tree():
		v.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, ANGLE_OUVERT, 0))
		_liberer(nom, bloc, true)
		return
	_en_ouverture[nom] = true
	Sons.jouer("sfx_porte", (p["centre"] as Vector3) + Vector3(0, 1.0, 0), 2.0)
	var tw := create_tween()
	_tweens.append(tw)
	tw.tween_method(func(ang: float):
		v.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, ang, 0))
		if ang >= ANGLE_PASSAGE and _en_ouverture.has(nom):
			_liberer(nom, bloc, false), 0.0, ANGLE_OUVERT, DUREE_PORTE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _liberer(nom: String, bloc: CollisionShape3D, tout_de_suite: bool) -> void:
	_en_ouverture.erase(nom)
	if tout_de_suite:
		bloc.disabled = true
	else:
		bloc.set_deferred("disabled", true)
	_ouvertes[nom] = true


func porte_ouverte(nom: String) -> bool:
	if _ouvertes.has(nom):
		return true
	return PORTES.has(nom) and PORTES[nom]["etat"] == "ouverte"


## La porte de service s'ouvre (arrivée) : avec l'animation de 2 s, ou tout de suite à la reprise.
func ouvrir_service(anim: bool) -> void:
	ouvrir_porte("service", anim)


# =========================================================================
# Décor de chaque lieu (v46 : meubles en place, rien ne s'actionne encore)
# =========================================================================

func _ecrit(texte: String, pos: Vector3, rot: Vector3, police := 40, pixel := 0.001, couleur := Color("#22241f")) -> Label3D:
	return Fab.texte(self, texte, pos, police, pixel, rot, couleur)


## Meuble simple fait d'une boîte : visible et solide.
func _bloc(zone: String, taille: Vector3, centre: Vector3, mat: Material, angle := 0.0) -> void:
	_lot(zone).boite(taille, Fab.t_pos(centre, Vector3(0, angle, 0)), mat)
	Fab.collision(monde, taille, centre, Vector3(0, angle, 0))


## Comme _bloc, mais habillé d'un modèle Blender quand il existe (repère t du modèle) ; sinon
## l'ancienne boîte. La collision est la même dans les deux cas.
func _bloc_modele(zone: String, taille: Vector3, centre: Vector3, mat: Material, nom: String, t: Transform3D, angle := 0.0) -> bool:
	Fab.collision(monde, taille, centre, Vector3(0, angle, 0))
	if decor.poser(zone, nom, t) != null:
		return true
	_lot(zone).boite(taille, Fab.t_pos(centre, Vector3(0, angle, 0)), mat)
	return false


func _bandes(zone: String, centre: Vector3, longueur: float, le_long_de_z: bool) -> void:
	var n := int(longueur / 0.3)
	for i in n:
		var d := -longueur / 2 + 0.15 + i * 0.3
		var p := centre + (Vector3(0, 0.003, d) if le_long_de_z else Vector3(d, 0.003, 0))
		var c := Color("#b59a3a") if i % 2 == 0 else Color("#1d1d1b")
		_lot(zone).boite(Vector3(0.12, 0.004, 0.3) if le_long_de_z else Vector3(0.3, 0.004, 0.12), Fab.t_pos(p), Fab.simple("bande_%s" % c.to_html(false), c, 0.8))


## Pupitre incliné (commande fictive), plateau à 0,96 m : accessible assis (dossier 0,85–1,15 m).
## Hauteur du solide d'un pupitre : sous les touches posées sur le plateau (v50).
const HAUT_SOLIDE_PUPITRE := 0.9


func _pupitre(zone: String, pos: Vector3, angle: float, etiquette: String) -> Label3D:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0))
	pupitres[zone] = t
	var metal := Fab.simple("pupitre_creme", Color("#bdb59c"), 0.6, 0.2)
	if decor.poser(zone, "PupitreCreme", t) == null:
		_lot(zone).boite(Vector3(0.9, 0.9, 0.5), t * Fab.t_pos(Vector3(0, 0.45, 0)), metal)
		_lot(zone).boite(Vector3(0.9, 0.04, 0.55), t * Fab.t_pos(Vector3(0, 0.96, 0.03), Vector3(20, 0, 0)), Fab.simple("pupitre_plateau", Color("#3f4541"), 0.7))
	# Le solide s'arrête sous le plateau incliné (v50) : à 1 m, il recouvrait les touches, que
	# la visée (souris, rayon de la manette) ne pouvait plus atteindre.
	Fab.collision(monde, Vector3(0.9, HAUT_SOLIDE_PUPITRE, 0.55), pos + Vector3(0, HAUT_SOLIDE_PUPITRE / 2, 0), Vector3(0, angle, 0))
	var l := _ecrit(etiquette, Vector3.ZERO, Vector3.ZERO, 36, 0.001, Color("#e9e2cf"))
	l.transform = t * Fab.t_pos(Vector3(0, 0.99, 0.06), Vector3(-70, 0, 0)) * Fab.t_pos(Vector3(0, 0.14, 0.004))
	etiquettes["pupitre_" + zone] = l
	return l


## Terminal à écran cathodique, posé sur un meuble (le meuble est solide).
func _terminal(zone: String, pos: Vector3, angle: float, texte: String, ecran := Color("#123a22"), encre := Color("#7fe0a0")) -> Label3D:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0))
	if not _bloc_modele(zone, Vector3(1.0, 0.78, 0.6), pos + Vector3(0, 0.39, 0), Fab.simple("meuble_terminal_clair", Color("#a49c84"), 0.8), "TerminalLabo", t, angle):
		_lot(zone).boite(Vector3(0.5, 0.42, 0.42), t * Fab.t_pos(Vector3(0, 1.0, -0.05)), Fab.simple("boitier_crt", Color("#c9c2a6"), 0.7))
	var m := t * Fab.t_pos(Vector3(0, 1.0, -0.05))
	Fab.collision(monde, Vector3(0.5, 0.42, 0.42), m.origin, Vector3(0, angle, 0))  # le moniteur (v62)
	_lot(zone).boite(Vector3(0.4, 0.3, 0.01), t * Fab.t_pos(Vector3(0, 1.02, 0.165)), Fab.emissif("ecran_crt_" + ecran.to_html(false), ecran, 0.8))
	var l := _ecrit(texte, Vector3.ZERO, Vector3.ZERO, 24, 0.0008, encre)
	l.transform = t * Fab.t_pos(Vector3(0, 1.02, 0.172))
	return l


## Affiche murale : un cadre, un fond, un titre et une ligne. normale : direction vers laquelle elle
## regarde (angle Y du texte).
func _affiche(zone: String, pos: Vector3, angle: float, fond: Color, titre: String, ligne: String, encre := Color("#22241f")) -> void:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0))
	_lot(zone).boite(Vector3(0.84, 1.14, 0.02), t, Fab.simple("cadre_affiche", Color("#8a7d5e"), 0.6, 0.3))
	_lot(zone).boite(Vector3(0.76, 1.06, 0.01), t * Fab.t_pos(Vector3(0, 0, 0.012)), Fab.simple("affiche_" + fond.to_html(false), fond, 0.9))
	var l1 := _ecrit(titre, Vector3.ZERO, Vector3.ZERO, 64, 0.0011, encre)
	l1.transform = t * Fab.t_pos(Vector3(0, 0.25, 0.02))
	l1.width = 640
	l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var l2 := _ecrit(ligne, Vector3.ZERO, Vector3.ZERO, 32, 0.0011, encre)
	l2.transform = t * Fab.t_pos(Vector3(0, -0.28, 0.02))
	l2.width = 640
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## Plante artificielle : pot et feuillage figé (aucun mouvement).
func _plante(zone: String, pos: Vector3) -> void:
	if _bloc_modele(zone, Vector3(0.36, 0.45, 0.36), pos + Vector3(0, 0.225, 0), Fab.simple("pot_blanc", Color("#e9e5d8"), 0.5), "PlanteArtificielle", Fab.t_pos(pos, Vector3(0, fmod(pos.x * 37.0, 360.0), 0))):
		return
	var vert := Fab.simple("feuillage_plastique", Color("#5e8a4e"), 0.45)
	for i in 5:
		var a := i * 72.0
		var d := Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a))) * 0.1
		_lot(zone).cylindre(0.09, 0.55 + 0.06 * (i % 2), Fab.t_pos(pos + d + Vector3(0, 0.72, 0), Vector3(12 * cos(deg_to_rad(a)), 0, 12 * sin(deg_to_rad(a)))), vert, 6)


## Banc (galerie, vestiaire).
func _banc(zone: String, centre: Vector3, longueur: float, le_long_de_z: bool, mat: Material, nom := "") -> void:
	var taille := Vector3(0.4, 0.45, longueur) if le_long_de_z else Vector3(longueur, 0.45, 0.4)
	if nom == "":
		_bloc(zone, taille, centre + Vector3(0, 0.225, 0), mat)
	else:
		_bloc_modele(zone, taille, centre + Vector3(0, 0.225, 0), mat, nom, Fab.t_pos(centre, Vector3(0, 90.0 if le_long_de_z else 0.0, 0)))


## Refuge : deux joues, un toit, ouvert d'un côté ; le sol vert peint couvre exactement la surface
## protégée (refuge et bande devant l'ouverture), comme au laboratoire.
func _refuge(zone: String, r: Rect2, ouvert_a_l_est: bool) -> void:
	var paroi := Fab.simple("refuge_paroi", Color("#3e5a4c"), 0.7, 0.2)
	var x0: float = (ZONES[zone] as Rect2).position.x if ouvert_a_l_est else r.position.x
	var x1: float = r.end.x if ouvert_a_l_est else (ZONES[zone] as Rect2).end.x
	for zz in [r.position.y, r.end.y]:
		_bloc(zone, Vector3(x1 - x0, 2.2, 0.08), Vector3((x0 + x1) / 2, 1.1, zz), paroi)
	_lot(zone).boite(Vector3(x1 - x0, 0.06, r.size.y + 0.08), Fab.t_pos(Vector3((x0 + x1) / 2, 2.23, r.get_center().y)), paroi)
	var sol := abri_de(r, ouvert_a_l_est)
	_lot(zone).boite(Vector3(sol.size.x, 0.004, sol.size.y - 0.1), Fab.t_pos(Vector3(sol.get_center().x, 0.003, sol.get_center().y)), Fab.simple("refuge_sol", Color("#5f7f62"), 0.8))
	# Motif en plus de la couleur (dossier : sol vert + motif + texte).
	for i in int(sol.size.x / 0.4):
		_lot(zone).boite(Vector3(0.06, 0.005, sol.size.y - 0.3), Fab.t_pos(Vector3(sol.position.x + 0.2 + i * 0.4, 0.0035, sol.get_center().y), Vector3(0, 35, 0)), Fab.simple("refuge_motif", Color("#87a487"), 0.8))
	var bord := sol.end.x - 0.025 if ouvert_a_l_est else sol.position.x + 0.025
	_lot(zone).boite(Vector3(0.05, 0.006, sol.size.y - 0.1), Fab.t_pos(Vector3(bord, 0.004, sol.get_center().y)), Fab.simple("ligne_abri", Color("#cfe6c4"), 0.6))
	var face := r.end.x + 0.01 if ouvert_a_l_est else r.position.x - 0.01
	_ecrit("REFUGE", Vector3(face, 2.4, r.get_center().y), Vector3(0, 90 if ouvert_a_l_est else -90, 0), 40, 0.0011, Color("#2f5a3a"))


static func abri_de(r: Rect2, ouvert_a_l_est: bool) -> Rect2:
	if ouvert_a_l_est:
		return Rect2(r.position, r.size + Vector2(MARGE_OUVERTURE, 0))
	return Rect2(r.position - Vector2(MARGE_OUVERTURE, 0), r.size + Vector2(MARGE_OUVERTURE, 0))


## Le sas reproduit du laboratoire : bandes au sol, signal (vert une fois la porte ouverte),
## panneau « SORTIE DE SERVICE — ACCÈS RESTREINT », lecteur L51 éteint côté laboratoire.
func _sas_labo() -> void:
	var z := "sas_labo"
	_bandes(z, Vector3(46.0, 0, 6.0), 3.4, true)
	_lot(z).boite(Vector3(0.05, 0.22, 0.16), Fab.t_pos(Vector3(44.12, 1.3, 7.05)), Fab.m_metal_brut())
	_ecrit("RETOUR PAR LE MENU\nCHAPITRE 5", Vector3(44.15, 1.75, 7.05), Vector3(0, 90, 0), 26, 0.0009, Color("#e9e2cf"))
	_lot(z).boite(Vector3(0.12, 0.12, 0.02), Fab.t_pos(Vector3(46.0, 2.6, 4.11)), Fab.emissif("signal_vert", Color("#3f8f55"), 1.1))
	_ecrit("SORTIE DE SERVICE — ACCÈS RESTREINT", Vector3(46.0, 2.35, 4.11), Vector3.ZERO, 36, 0.001, Color("#22241f"))
	_ecrit("SAS L-04 / SERVICE", Vector3(46.0, 2.35, 7.89), Vector3(0, 180, 0), 36, 0.001, Color("#22241f"))


## Galerie trop propre : affiches optimistes vieillottes, bancs, plantes, flèches vers le hall.
func _galerie() -> void:
	var z := "galerie"
	var creme := Fab.simple("banc_creme", Color("#d6cbb0"), 0.6)
	_banc(z, Vector3(54.2, 0, 7.6), 1.6, false, creme, "BancGalerie")
	_banc(z, Vector3(60.0, 0, 7.6), 1.6, false, creme, "BancGalerie")
	_plante(z, Vector3(48.5, 0, 4.5))
	_plante(z, Vector3(65.5, 0, 7.5))
	_plante(z, Vector3(59.8, 0, 4.4))
	# Affiches sur le mur nord, entre les portes (le mur est à Z = 4, côté galerie Z 4,09).
	_affiche(z, Vector3(54.0, 1.55, 4.11), 0.0, Color("#f2e2b8"), "VOTRE AVENIR COMMENCE ICI", "Réintégration garantie dans les délais réglementaires.")
	_affiche(z, Vector3(60.0, 1.55, 4.11), 0.0, Color("#cfe2df"), "MERCI D'AVOIR PARTICIPÉ", "Le personnel vous remercie pour votre coopération exemplaire.")
	_affiche(z, Vector3(65.3, 1.55, 4.11), 0.0, Color("#f0d0bc"), "100 % DE SORTIES RÉUSSIES", "Chiffres de l'établissement, période en cours.")
	_affiche(z, Vector3(55.0, 1.6, 7.89), 180.0, Color("#dfe7c8"), "DEHORS, IL FAIT BEAU", "Prévision officielle du service des sorties.")
	# Panneau de direction, puis flèches au sol vers le hall.
	_lot(z).boite(Vector3(1.6, 0.5, 0.02), Fab.t_pos(Vector3(49.3, 1.55, 7.9)), Fab.simple("panneau_sortie", Color("#f3efe2"), 0.7))
	_ecrit("HALL DE RÉINTÉGRATION →", Vector3(49.3, 1.62, 7.885), Vector3(0, 180, 0), 44, 0.001, Color("#22241f"))
	_ecrit("Formalités au poste de sécurité.", Vector3(49.3, 1.44, 7.885), Vector3(0, 180, 0), 30, 0.001, Color("#5a5f66"))
	_ecrit("ZONE SÛRE — CIRCULATION", Vector3(65.85, 2.55, 7.1), Vector3(0, -90, 0), 26, 0.001, Color("#2f5a3a"))
	for i in 6:
		_lot(z).boite(Vector3(0.6, 0.004, 0.08), Fab.t_pos(Vector3(49.5 + i * 3.0, 0.003, 6.0)), Fab.simple("fleche_sol_doree", Color("#c9b27a"), 0.8))
	# Plinthe dorée : la galerie se veut accueillante.
	for zz in [4.1, 7.9]:
		_lot(z).boite(Vector3(17.8, 0.12, 0.015), Fab.t_pos(Vector3(57.0, 0.06, zz)), Fab.simple("plinthe_doree", Color("#a8915a"), 0.5, 0.4))


## Poste de sécurité : terminal SORTIE, comparateur, registre des sorties, interphone automatique.
func _poste() -> void:
	var z := "poste"
	_bloc_modele(z, Vector3(2.6, 1.0, 0.6), Vector3(51.0, 0.5, 2.3), Fab.m_bois(), "ComptoirPoste", Fab.t_pos(Vector3(51.0, 0, 2.3)))
	etiquettes["terminal_poste"] = _terminal(z, Vector3(49.0, 0, 0.6), 0.0, "PROCÉDURE DE SORTIE\n[ SORTIE ]")
	etiquettes["comparateur"] = _terminal(z, Vector3(53.3, 0, 1.6), -90.0, "COMPARATEUR\nCHOISIR UNE\nCONCLUSION")
	_lot(z).boite(Vector3(0.36, 0.05, 0.26), Fab.t_pos(Vector3(50.3, 1.025, 2.25), Vector3(0, 6, 0)), Fab.simple("registre_vert", Color("#3f5a45"), 0.8))
	_ecrit("REGISTRE DES SORTIES", Vector3(50.3, 1.06, 2.25), Vector3(-90, 6, 0), 20, 0.0007, Color("#e9e2cf"))
	_lot(z).boite(Vector3(0.2, 0.3, 0.08), Fab.t_pos(Vector3(52.0, 1.25, 2.0)), Fab.simple("interphone_creme", Color("#d8cfb4"), 0.6))
	_lot(z).boite(Vector3(0.12, 0.12, 0.01), Fab.t_pos(Vector3(52.0, 1.3, 2.045)), Fab.simple("grille_hp", Color("#3a3a33"), 0.8))
	_ecrit("INTERPHONE", Vector3(52.0, 1.12, 2.045), Vector3.ZERO, 18, 0.0007, Color("#22241f"))
	# Moniteurs de surveillance au mur nord : des vues trop calmes.
	for k in 3:
		var x := 49.6 + k * 1.2
		if decor.poser(z, "MoniteurMural", Fab.t_pos(Vector3(x, 2.15, 0.15)), false) == null:
			_lot(z).boite(Vector3(0.9, 0.62, 0.1), Fab.t_pos(Vector3(x, 2.15, 0.15)), Fab.simple("moniteur_noir", Color("#26282a"), 0.6))
		_lot(z).boite(Vector3(0.8, 0.52, 0.01), Fab.t_pos(Vector3(x, 2.15, 0.205)), Fab.emissif("ecran_surveillance", Color("#3a4a45"), 0.6))
		_ecrit(["GALERIE", "HALL", "COUR — SIGNAL PERDU"][k], Vector3(x, 1.95, 0.215), Vector3.ZERO, 18, 0.0008, Color("#cfe6c4"))
	_ecrit("POSTE DE SÉCURITÉ — SORTIES", Vector3(51.0, 2.65, 0.12), Vector3.ZERO, 44, 0.0011, Color("#22241f"))


## Orientation : bureau, photographie de validation, présentoir de brochures, distributeur de
## badges VISITEUR.
func _orientation() -> void:
	var z := "orientation"
	_bloc_modele(z, Vector3(1.6, 0.75, 0.8), Vector3(57.0, 0.375, 1.4), Fab.m_bois(), "BureauDirection", Fab.t_pos(Vector3(57.0, 0, 1.4)))
	_lot(z).boite(Vector3(1.2, 0.85, 0.03), Fab.t_pos(Vector3(57.0, 1.75, 0.12)), Fab.simple("cadre_photo_or", Color("#9c8450"), 0.5, 0.4))
	_lot(z).boite(Vector3(1.08, 0.72, 0.01), Fab.t_pos(Vector3(57.0, 1.75, 0.14)), Fab.simple("photo_validation", Color("#a9b8b2"), 0.9))
	# Silhouette de dos devant une porte de sortie, sur la photographie.
	_lot(z).boite(Vector3(0.26, 0.4, 0.005), Fab.t_pos(Vector3(56.8, 1.62, 0.148)), Fab.simple("silhouette_photo", Color("#4a4f52"), 0.9))
	_lot(z).boite(Vector3(0.36, 0.5, 0.004), Fab.t_pos(Vector3(57.25, 1.72, 0.146)), Fab.simple("porte_photo", Color("#e8e4d6"), 0.9))
	_ecrit("IMAGE DE VALIDATION — 03:17", Vector3(57.0, 1.3, 0.15), Vector3.ZERO, 20, 0.0008, Color("#22241f"))
	_bloc_modele(z, Vector3(0.5, 1.4, 0.35), Vector3(59.55, 0.7, 2.2), Fab.simple("presentoir", Color("#c9c2a6"), 0.7), "Presentoir", Fab.t_pos(Vector3(59.55, 0, 2.2), Vector3(0, -90, 0)))
	for k in 3:
		_lot(z).boite(Vector3(0.02, 0.28, 0.2), Fab.t_pos(Vector3(59.29, 0.55 + k * 0.33, 2.2), Vector3(0, 0, -10)), Fab.simple("brochure_" + str(k), [Color("#e6c58a"), Color("#a7c7d6"), Color("#d6a7a7")][k], 0.9))
	_ecrit("BROCHURES", Vector3(59.28, 1.5, 2.2), Vector3(0, -90, 0), 20, 0.0008, Color("#22241f"))
	_bloc(z, Vector3(0.45, 1.5, 0.35), Vector3(54.45, 0.75, 1.0), Fab.simple("distributeur_badges", Color("#7a8a8a"), 0.5, 0.3))
	_ecrit("BADGES VISITEUR", Vector3(54.68, 1.6, 1.0), Vector3(0, 90, 0), 22, 0.0008, Color("#e9e2cf"))
	_ecrit("ORIENTATION ET RÉINTÉGRATION", Vector3(57.0, 2.65, 0.12), Vector3.ZERO, 44, 0.0011, Color("#22241f"))


## Contrôle : pupitre AVANT/APRÈS, plans au mur (dessin du lieu), projecteur et son étiquette.
func _controle() -> void:
	var z := "controle"
	# Le pupitre regarde le sud : on l'utilise face aux plans (mur nord).
	_pupitre(z, Vector3(63.0, 0, 1.2), 0.0, "PHASE : APRÈS\nSÉLECTEUR : PROJECTION")
	# Deux plans dessinés côte à côte, même géométrie : seules les annotations et la lumière
	# changent avec la phase (E44), jamais les murs.
	for k in 2:
		var x := 61.6 + k * 2.8
		_lot(z).boite(Vector3(1.3, 0.9, 0.02), Fab.t_pos(Vector3(x, 1.85, 0.11)), Fab.simple("plan_papier", Color("#e2dcc8"), 0.9))
		for l in 3:
			_lot(z).boite(Vector3(1.0, 0.012, 0.005), Fab.t_pos(Vector3(x, 1.6 + l * 0.22, 0.125)), Fab.simple("trait_plan", Color("#3f4f6a"), 0.9))
		_lot(z).boite(Vector3(0.012, 0.6, 0.005), Fab.t_pos(Vector3(x + 0.2, 1.85, 0.125)), Fab.simple("trait_plan", Color("#3f4f6a"), 0.9))
		etiquettes[["plan_titre_gauche", "plan_titre_droit"][k]] = _ecrit(["PLAN DES SORTIES — APRÈS", "ROUTAGE — APRÈS"][k], Vector3(x, 2.42, 0.125), Vector3.ZERO, 34, 0.0009, Color("#22241f"))
		var note := _ecrit(["PROJECTION : HALL", "GALERIE → HALL DE RÉINTÉGRATION"][k], Vector3(x, 1.52, 0.13), Vector3.ZERO, 48, 0.0011, Color("#8d2f28"))
		note.width = 1100
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		etiquettes[["plan_gauche", "plan_droit"][k]] = note
	if not _bloc_modele(z, Vector3(0.6, 1.1, 0.6), Vector3(65.4, 0.55, 3.2), Fab.simple("projecteur_socle", Color("#4a4d50"), 0.5, 0.4), "ProjecteurDiapo", Fab.t_pos(Vector3(65.4, 0, 3.2))):
		_lot(z).cylindre(0.14, 0.3, Fab.t_pos(Vector3(65.4, 1.25, 3.2), Vector3(90, 0, 0)), Fab.m_metal_brut(), 12)
	# Devant la porte du socle : le papier était caché derrière (z = 2,889) depuis le modèle v61.
	_lot(z).boite(Vector3(0.3, 0.1, 0.004), Fab.t_pos(Vector3(65.4, 0.85, 2.884)), Fab.m_papier())
	_ecrit("SCÈNE / PROJECTION", Vector3(63.0, 2.65, 0.12), Vector3.ZERO, 44, 0.0011, Color("#22241f"))


## Vestiaire : casiers, banc, socle de recharge et cible de simulation (v48), tampon « SORTI ».
func _vestiaire() -> void:
	var z := "vestiaire"
	var casier := Fab.m_metal_vert()
	var rangee := decor.poser(z, "Casiers", Fab.t_pos(Vector3(48.45, 0, 10.1), Vector3(0, 90, 0))) != null
	for k in 5:
		if rangee:
			Fab.collision(monde, Vector3(0.5, 1.9, 0.5), Vector3(48.45, 0.95, 9.0 + k * 0.55))
			continue
		_bloc(z, Vector3(0.5, 1.9, 0.5), Vector3(48.45, 0.95, 9.0 + k * 0.55), casier)
		_lot(z).boite(Vector3(0.01, 0.12, 0.3), Fab.t_pos(Vector3(48.71, 1.6, 9.0 + k * 0.55)), Fab.simple("fentes_casier", Color("#2a2c27"), 0.8))
	_banc(z, Vector3(50.0, 0, 10.2), 2.0, true, Fab.m_bois(), "BancVestiaire")
	_bloc(z, Vector3(0.7, 1.0, 0.45), Vector3(53.4, 0.5, 12.6), Fab.simple("socle_recharge", Color("#4f5a55"), 0.6, 0.3))
	_ecrit("RECHARGE", Vector3(53.4, 1.15, 12.36), Vector3(0, 180, 0), 26, 0.0009, Color("#e9e2cf"))
	_lot(z).boite(Vector3(0.6, 0.6, 0.04), Fab.t_pos(Vector3(51.2, 1.4, 12.88)), Fab.simple("cible_simulation", Color("#d9cfa8"), 0.8))
	_lot(z).cylindre(0.18, 0.01, Fab.t_pos(Vector3(51.2, 1.4, 12.855), Vector3(90, 0, 0)), Fab.simple("cible_centre", Color("#8d2f28"), 0.8), 16)
	_ecrit("CIBLE DE SIMULATION", Vector3(51.2, 1.8, 12.85), Vector3(0, 180, 0), 20, 0.0008, Color("#22241f"))
	_bloc_modele(z, Vector3(0.9, 0.9, 0.5), Vector3(52.7, 0.45, 8.5), Fab.simple("comptoir_vestiaire", Color("#b6ab90"), 0.8), "ComptoirVestiaire", Fab.t_pos(Vector3(52.7, 0, 8.5)))
	_lot(z).boite(Vector3(0.3, 0.005, 0.21), Fab.t_pos(Vector3(52.6, 0.903, 8.5)), Fab.m_papier())
	_ecrit("FORMULAIRE DE SORTIE", Vector3(52.6, 0.91, 8.5), Vector3(-90, 0, 0), 16, 0.0008, Color("#22241f"))
	_ecrit("VESTIAIRE — EFFETS PERSONNELS", Vector3(51.0, 2.65, 12.88), Vector3(0, 180, 0), 44, 0.0011, Color("#22241f"))


## Liaison : petite salle calme, interphone analogique, carnet, chaise, lumière douce.
func _liaison() -> void:
	var z := "liaison"
	_bloc_modele(z, Vector3(1.4, 0.75, 0.7), Vector3(57.0, 0.375, 12.4), Fab.m_bois(), "TableLiaison", Fab.t_pos(Vector3(57.0, 0, 12.4)))
	_bloc_modele(z, Vector3(0.45, 0.45, 0.45), Vector3(57.0, 0.225, 11.5), Fab.m_tissu_fonce(), "ChaiseTissu", Fab.t_pos(Vector3(57.0, 0, 11.5), Vector3(0, 180, 0)))
	Fab.collision(monde, Vector3(0.42, 0.48, 0.1), Vector3(57.0, 0.69, 11.29))  # le dossier (v62)
	_lot(z).boite(Vector3(0.36, 0.26, 0.2), Fab.t_pos(Vector3(57.0, 0.88, 12.5)), Fab.simple("interphone_analogique", Color("#6a5a46"), 0.6))
	_lot(z).cylindre(0.05, 0.01, Fab.t_pos(Vector3(56.9, 0.9, 12.395), Vector3(90, 0, 0)), Fab.simple("cadran", Color("#e6dcc2"), 0.6), 12)
	_lot(z).boite(Vector3(0.18, 0.02, 0.24), Fab.t_pos(Vector3(57.5, 0.76, 12.3), Vector3(0, -8, 0)), Fab.simple("carnet_temoin", Color("#7a4a3a"), 0.9))
	_lot(z).cylindre(0.1, 0.04, Fab.t_pos(Vector3(56.3, 0.77, 12.45)), Fab.simple("pied_lampe", Color("#3a3a33"), 0.6), 10)
	_lot(z).cylindre(0.14, 0.18, Fab.t_pos(Vector3(56.3, 1.05, 12.45)), Fab.emissif("abat_jour_doux", Color("#ead7b0"), 0.8), 12)
	_ecrit("LIAISON PAVILLON — T-06", Vector3(57.0, 2.65, 12.88), Vector3(0, 180, 0), 44, 0.0011, Color("#22241f"))


## Atelier de projection : brut, projecteur, câbles (fictifs), panneaux de maintenance, refuge,
## socle du Veilleur, lecteur du sas de la cour.
func _atelier() -> void:
	var z := "atelier"
	_refuge(z, REFUGE_ATELIER, true)
	_pupitre(z, Vector3(60.6, 0, 9.25), 90.0, "STATION / ISOLER\nVEILLEUR EN RONDE")
	# Socle (station) du Veilleur : un quai rond au sol, rien de solide au-dessus.
	_lot(z).cylindre(0.55, 0.05, Fab.t_pos(SOCLE_G61 + Vector3(0, 0.025, 0)), Fab.simple("quai_robot", Color("#5d6a62"), 0.6, 0.4), 20)
	_bandes(z, SOCLE_G61 + Vector3(0, 0, -0.75), 1.2, false)
	_ecrit("QUAI G-61", SOCLE_G61 + Vector3(0, 0.06, -0.95), Vector3(-90, 180, 0), 28, 0.001, Color("#e9e2cf"))
	# Projecteur de scène et câbles au sol (décor, aucun obstacle haut).
	if not _bloc_modele(z, Vector3(1.0, 1.2, 0.7), Vector3(62.2, 0.6, 12.45), Fab.simple("projecteur_scene", Color("#3a3d40"), 0.45, 0.6), "ProjecteurScene", Fab.t_pos(Vector3(62.2, 0, 12.45))):
		_lot(z).cylindre(0.2, 0.35, Fab.t_pos(Vector3(62.2, 1.0, 12.0), Vector3(90, 0, 0)), Fab.m_metal_brut(), 14)
	var cable := Fab.simple("cable_noir", Color("#1d1d1b"), 0.8)
	for c in [[Vector3(62.2, 0.02, 11.5), 2.6, 15.0], [Vector3(63.6, 0.02, 12.2), 2.0, -70.0]]:
		_lot(z).cylindre(0.025, c[1], Fab.t_pos(c[0], Vector3(90, c[2], 0)), cable, 6)
	for k in 2:
		_lot(z).boite(Vector3(0.9, 1.1, 0.04), Fab.t_pos(Vector3(64.6 + k * 0.4 - 0.2, 1.55, 12.88)), Fab.simple("panneau_maintenance", Color("#8a8f86"), 0.6, 0.3))
	_ecrit("MAINTENANCE — NE PAS OUVRIR", Vector3(64.6, 2.2, 12.85), Vector3(0, 180, 0), 22, 0.0008, Color("#e9e2cf"))
	# Le lecteur du sas de la cour (E47) est dans sortie_enigmes.gd.
	_ecrit("ATELIER DE PROJECTION", Vector3(63.0, 2.65, 12.88), Vector3(0, 180, 0), 44, 0.0011, Color("#22241f"))


## Faux hall : lumineux, vitrage et ciel plat ; le fond est un mur plein décoré, aucune issue.
func _hall() -> void:
	var z := "hall"
	# Grand « vitrage » sur le mur est : ciel plat derrière des montants (une image fixe).
	# Le ciel a son propre matériau : il s'éteint doucement après la dérivation (E44).
	ciel_hall = Fab.boite(self, Vector3(0.02, 1.9, 3.0), Vector3(71.89, 1.45, 6.0), Fab.emissif("ciel_plat", Color("#a9c6dc"), 0.9))
	ciel_hall.name = "CielHall"
	ciel_hall.layers = int(COUCHES[z]) | 1
	_mat_ciel = (ciel_hall.material_override as StandardMaterial3D).duplicate()
	ciel_hall.material_override = _mat_ciel
	_lot(z).boite(Vector3(0.02, 0.55, 3.0), Fab.t_pos(Vector3(71.885, 0.7, 6.0)), Fab.emissif("pelouse_plate", Color("#7fa36a"), 0.6))
	var montant := Fab.simple("montant_vitrage", Color("#e8e6df"), 0.5, 0.3)
	for k in 4:
		_lot(z).boite(Vector3(0.06, 2.0, 0.06), Fab.t_pos(Vector3(71.86, 1.45, 4.5 + k * 1.0)), montant)
	for y in [0.45, 2.42]:
		_lot(z).boite(Vector3(0.06, 0.06, 3.1), Fab.t_pos(Vector3(71.86, y, 6.0)), montant)
	# Gouttes figées sur le vitrage (la boucle de la v47 s'appuiera dessus).
	var goutte := Fab.simple("goutte", Color("#dfeaf2"), 0.2)
	for k in 7:
		_lot(z).boite(Vector3(0.005, 0.07, 0.012), Fab.t_pos(Vector3(71.875, 1.0 + fmod(k * 0.37, 1.3), 4.8 + k * 0.33)), goutte)
	# Horloge arrêtée à 03:17 (ambiance), bouton météo (gag v47), banquettes, plantes.
	_lot(z).cylindre(0.22, 0.03, Fab.t_pos(Vector3(69.0, 2.45, 4.11), Vector3(90, 0, 0)), Fab.simple("cadran_horloge", Color("#f3efe2"), 0.5), 20)
	_ecrit("03:17", Vector3(69.0, 2.45, 4.13), Vector3.ZERO, 40, 0.0011, Color("#22241f"))
	_bloc(z, Vector3(0.35, 1.2, 0.3), Vector3(71.5, 0.6, 7.6), Fab.simple("borne_meteo", Color("#d8d0b8"), 0.6))
	_ecrit("MÉTÉO", Vector3(71.5, 1.3, 7.44), Vector3(0, 180, 0), 22, 0.0008, Color("#22241f"))
	_banc(z, Vector3(68.6, 0, 7.55), 1.6, false, Fab.simple("banquette_blanche", Color("#efece3"), 0.5), "BanquetteHall")
	_plante(z, Vector3(66.6, 0, 4.5))
	_plante(z, Vector3(71.4, 0, 4.5))
	_ecrit("HALL DE RÉINTÉGRATION", Vector3(69.0, 2.8, 4.11), Vector3.ZERO, 36, 0.0011, Color("#22241f"))
	_ecrit("Bienvenue dans le monde extérieur.", Vector3(69.0, 2.0, 4.11), Vector3.ZERO, 36, 0.001, Color("#5a5f66"))


## Sas de la cour : vraie lumière du jour par une imposte grillagée, porte extérieure condamnée
## (raccord du chapitre 7), panneau du périmètre.
func _sas_cour() -> void:
	var z := "sas_cour"
	_bandes(z, Vector3(71.2, 0, 10.5), 2.6, true)
	_lot(z).boite(Vector3(0.02, 0.5, 1.6), Fab.t_pos(Vector3(71.89, 2.55, 10.5)), Fab.emissif("jour_gris", Color("#c9d3d6"), 0.9))
	var grille := Fab.simple("grille_imposte", Color("#3a3d40"), 0.5, 0.5)
	for k in 7:
		_lot(z).boite(Vector3(0.03, 0.5, 0.02), Fab.t_pos(Vector3(71.87, 2.55, 9.8 + k * 0.233)), grille)
	_lot(z).boite(Vector3(0.02, 0.4, 0.9), Fab.t_pos(Vector3(71.89, 1.5, 12.2)), Fab.simple("panneau_perimetre", Color("#e6e2d4"), 0.7))
	_ecrit("PÉRIMÈTRE FERMÉ", Vector3(71.87, 1.55, 12.2), Vector3(0, -90, 0), 44, 0.0011, Color("#8d2f28"))
	_ecrit("COUR — SERVICE", Vector3(69.0, 2.65, 12.88), Vector3(0, 180, 0), 44, 0.0011, Color("#22241f"))


# =========================================================================
# Lumières : un à trois éclairages par lieu, aucune ombre ajoutée, aucun clignotement
# =========================================================================

func _lampe(zone: String, pos: Vector3, couleur: Color, energie: float, portee: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = couleur
	l.light_energy = energie
	l.omni_range = portee
	l.omni_attenuation = 1.3
	l.light_cull_mask = int(COUCHES[zone]) | 3
	l.position = pos
	l.name = "Lampe_" + zone
	lumieres.add_child(l)
	if not lampes.has(zone):
		lampes[zone] = []
	(lampes[zone] as Array).append(l)
	return l


func _neon(zone: String, pos: Vector3, couleur: Color, energie: float, portee: float) -> void:
	_lot(zone).boite(Vector3(0.9, 0.06, 0.14), Fab.t_pos(pos + Vector3(0, 0.22, 0)), Fab.emissif("neon_" + couleur.to_html(false), couleur, 1.5))
	_lampe(zone, pos, couleur, energie, portee)


## Direction artistique du dossier : galerie chaude et trop propre, hall très lumineux, atelier
## froid, liaison douce, sas de la cour en lumière du jour diffuse.
func _lumieres() -> void:
	_neon("sas_labo", Vector3(46.0, 2.7, 6.0), Color("#eef0f0"), 0.9, 4.5)
	for x in [51.0, 57.0, 63.0]:
		_neon("galerie", Vector3(x, 2.7, 6.0), Color("#f6deb0"), 1.0, 5.5)
	_neon("poste", Vector3(51.0, 2.7, 2.0), Color("#e4e4dc"), 0.95, 5.0)
	_lampe("orientation", Vector3(57.0, 2.5, 2.0), Color("#f3e0b6"), 1.0, 5.0)
	_neon("controle", Vector3(63.0, 2.7, 2.0), Color("#d4dde6"), 0.9, 5.0)
	_neon("vestiaire", Vector3(51.0, 2.7, 10.5), Color("#e9e4d2"), 0.95, 5.5)
	_lampe("liaison", Vector3(56.6, 2.0, 11.8), Color("#f0d6a8"), 0.85, 4.5)
	_neon("atelier", Vector3(63.6, 2.7, 11.0), Color("#b8c8dc"), 1.15, 6.0)
	_lampe("atelier", Vector3(61.4, 2.0, 9.25), Color("#7fae86"), 0.55, 2.6)
	_neon("hall", Vector3(68.0, 2.7, 6.0), Color("#fff4dc"), 1.25, 5.5)
	_lampe("hall", Vector3(71.0, 1.6, 6.0), Color("#cfe2f0"), 0.7, 3.5)
	_lampe("sas_cour", Vector3(70.5, 2.6, 10.5), Color("#dfe6ea"), 1.0, 5.0)


# =========================================================================
# Règles de déplacement, zones, sauvegarde
# =========================================================================

static func nom_zone(p: Vector3) -> String:
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E / 2).has_point(Vector2(p.x, p.z)):
			return z
	return ""


static func abri(_nom := "atelier") -> Rect2:
	return abri_de(REFUGE_ATELIER, true)


static func zone_protegee(p: Vector3) -> bool:
	return abri().has_point(Vector2(p.x, p.z))


static func zone_sure(p: Vector3) -> bool:
	return nom_zone(p) in ZONES_SURES or zone_protegee(p)


static func ancre_valide(id: String) -> bool:
	if not ANCRES.has(id):
		return false
	for d in ANCRES[id]["conditions"]:
		if not Jeu.a(d):
			return false
	return true


## Où reprendre : [position, cap]. L'entrée si le point n'est pas valide, pas accessible ou
## encombré (dossier L6-14).
func ancre_reprise(id: String) -> Array:
	if id == "sortie_entree" or not ancre_valide(id):
		return [DEPART, CAP_DEPART]
	var a: Dictionary = ANCRES[id]
	var pos: Vector3 = a["pos"]
	if not destination_permise(pos) or not volume_libre(pos):
		return [DEPART, CAP_DEPART]
	return [pos, float(a["cap"])]


## Une capsule de joueur (rayon 0,3 m, 1,7 m) tient ici sans toucher le décor.
func volume_libre(pos: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.3
	c.height = 1.7
	q.shape = c
	q.transform = Transform3D(Basis.IDENTITY, pos + Vector3(0, 0.9, 0))
	q.collision_mask = Interaction.MASQUE_MONDE
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Position du corps du joueur (au sol), sinon de la caméra ; le départ à défaut.
func position_joueur() -> Vector3:
	if zone_niveau != null:
		for b in zone_niveau.get_overlapping_bodies():
			var g: Vector3 = (b as Node3D).global_position
			return Vector3(g.x, 0, g.z)
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		return Vector3(cam.global_position.x, 0, cam.global_position.z)
	return DEPART


## Un lieu est accessible si sa porte est ouverte et le lieu d'où l'on vient l'est aussi.
func zone_accessible(zone: String) -> bool:
	if zone == "sas_labo":
		return true
	if not ACCES.has(zone):
		return false
	var a: Array = ACCES[zone]
	return porte_ouverte(a[0]) and zone_accessible(a[1])


## Destination de téléportation permise : dans un lieu accessible, à 15 cm des murs, ou sur
## le seuil d'une porte ouverte.
func destination_permise(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(-0.15).has_point(q):
			return zone_accessible(z)
	for nom in PORTES:
		var d: Dictionary = PORTES[nom]
		if d["etat"] == "condamnee" or not zone_accessible(d["vers"]) or not porte_ouverte(nom):
			continue
		var local := repere_porte(nom).affine_inverse() * p
		if absf(local.x) < L_PORTE / 2 - 0.15 and absf(local.z) < E / 2 + 0.2:
			return true
	return false


func dans_limites(p: Vector3) -> bool:
	if p.y < -0.3 or p.y > H + 0.2:
		return false
	var q := Vector2(p.x, p.z)
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E).has_point(q):
			return true
	return false


## Aucun meuble fermé ne cache d'objet dans ce chapitre.
func dans_meuble_ferme(_p: Vector3) -> bool:
	return false


## Fin du chapitre ou changement de niveau : plus d'animation, de voix, de trajet ni de gag.
func arreter_narration() -> void:
	for tw in _tweens:
		if tw != null and (tw as Tween).is_valid():
			(tw as Tween).kill()
	_tweens.clear()
	if _tween_ciel != null and _tween_ciel.is_valid():
		_tween_ciel.kill()
	if enigmes != null:
		enigmes.arreter_tout()
	if extras != null:
		extras.arreter_tout()
	if rencontres != null:
		rencontres.arreter_tout()
	if emetteur != null:
		emetteur.arreter_tout()
	if combat != null:
		combat.arreter()


func etat_pieces() -> Dictionary:
	var d: Dictionary = enigmes.etat_pieces() if enigmes != null else {}
	if extras != null:
		d.merge(extras.etat_pieces())
	return d


static func pieces_valides(d) -> bool:
	return EnigmesSortie.pieces_valides(d) and ExtrasSortie.pieces_valides(d)


## Remet la sortie de service dans l'état de la partie relue, sans son ni animation. La porte de
## service est ouverte une fois l'arrivée passée ; sinon l'introduction l'ouvre.
func restaurer_etat() -> void:
	if Jeu.intro_terminee:
		ouvrir_porte("service", false)
	regler_ciel(not Jeu.a("s6_derivation"), false)
	enigmes.restaurer_etat()
	extras.restaurer_etat()
	# La charge de l'émetteur n'est jamais gardée : trois charges à chaque reprise (point sûr).
	emetteur.restaurer_etat()
	rencontres.restaurer_etat()
	ceinture.restaurer()
	if Jeu.a("chapitre_7"):
		chapitre_fini = true
		Jeu.figer_bilan()


## Avant d'écrire la reprise d'une défaite : rien à préparer (la rencontre recommence au signal).
func preparer_reprise() -> void:
	pass


## L'image du faux hall : allumée, ou éteinte en douceur (2 s, aucun clignotement). Le vitrage
## reste solide ; seule la lumière de l'image change.
func regler_ciel(allume: bool, anim: bool) -> void:
	if _mat_ciel == null:
		return
	var cible := 0.9 if allume else 0.08
	var couleur := Color("#a9c6dc") if allume else Color("#4a5560")
	if _tween_ciel != null and _tween_ciel.is_valid():
		_tween_ciel.kill()
	if not anim or not is_inside_tree() or Jeu.reglages.get("sans_clignotement", false):
		_mat_ciel.emission_energy_multiplier = cible
		_mat_ciel.albedo_color = couleur
		return
	_tween_ciel = create_tween().set_parallel(true)
	_tween_ciel.tween_property(_mat_ciel, "emission_energy_multiplier", cible, 2.0).set_trans(Tween.TRANS_SINE)
	_tween_ciel.tween_property(_mat_ciel, "albedo_color", couleur, 2.0).set_trans(Tween.TRANS_SINE)


func ciel_allume() -> bool:
	return _mat_ciel != null and _mat_ciel.emission_energy_multiplier > 0.5


func _zone_joueur(nom: String, r: Rect2) -> Area3D:
	var a := Area3D.new()
	a.name = nom
	a.collision_layer = 0
	a.collision_mask = Interaction.MASQUE_JOUEUR
	a.monitoring = true
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(r.size.x, 2.0, r.size.y)
	cs.shape = b
	a.add_child(cs)
	a.position = Vector3(r.get_center().x, 1.0, r.get_center().y)
	add_child(a)
	return a


## Le corps réel du joueur dans ce niveau (v51, A10-02) : le corps physique marqué
## « corps_joueur » (JoueurPC, corps de JoueurVR, corps des tests), jamais la tête ni les mains.
func corps_joueur() -> Node3D:
	if zone_niveau == null:
		return null
	for b in zone_niveau.get_overlapping_bodies():
		if (b as Node).is_in_group("corps_joueur"):
			return b as Node3D
	return null


## Le corps du joueur est-il entièrement dans le sas de la cour ? v51 (A10-02) : son centre au sol
## dans SEUIL_COUR rétréci de MARGE_SEUIL, donc toute la capsule ; un chevauchement partiel, la
## tête ou les mains en avance ne suffisent pas (L6-39).
func corps_au_seuil() -> bool:
	var c := corps_joueur()
	if c == null:
		return false
	var p := c.global_position
	return SEUIL_COUR.grow(-MARGE_SEUIL).has_point(Vector2(p.x, p.z))


## Pourquoi la fin ne peut pas avoir lieu maintenant ("" : elle peut). v51 (A10-02) : contrat
## commun de la transition de fin : chapitre en cours, chaîne E41–E47 franchie, choix de priorité
## valide, autorisation L61, porte de la cour physiquement ouverte (vantail assez ouvert, passage
## libéré), corps entier dans le sas.
func refus_fin() -> String:
	if chapitre_fini:
		return "deja"
	for d in Jeu.CHAINE_FIN_SORTIE:
		if d != "chapitre_7" and not Jeu.a(d):
			return "chaine"
	if enigmes == null or not EnigmesSortie.CHOIX.has(enigmes.choix):
		return "choix"
	if not Jeu.a("s6_l61_valide"):
		return "autorisation"
	if not porte_ouverte("cour") or _en_ouverture.has("cour") or not (bloqueurs["cour"] as CollisionShape3D).disabled:
		return "porte"
	if not corps_au_seuil():
		return "corps"
	return ""


## Fin du chapitre 6, fin de l'acte I (E48) : le corps entier dans le sas de la cour, porte ouverte
## par L61. Une seule fois : N69, rencontre, voix et gags arrêtés, rapport figé (méthode du
## Veilleur et priorité comprises), chapitre_7, sauvegarde. v51 : contrat refus_fin ; appelée à
## l'entrée dans la zone et revérifiée à chaque image (téléportation, porte qui finit de s'ouvrir).
## Si l'écriture échoue, la fin reste unique en mémoire, la dernière sauvegarde valide reste
## intacte et Jeu réessaie d'écrire ; relancée, la partie reprend avant le seuil (L61 gardée).
func franchir_seuil() -> void:
	if refus_fin() != "":
		return
	chapitre_fini = true
	arreter_narration()
	Jeu.ajouter_note("N69", EnigmesSortie.TITRE_N69, EnigmesSortie.TEXTE_N69)
	Jeu.figer_bilan()
	Jeu.poser("chapitre_7")
	Jeu.point_controle = "chapitre_7"
	Jeu.sauvegarder()
	fin_chapitre.emit()


# =========================================================================
# Objets à prendre (comme au laboratoire)
# =========================================================================

func objet(id: String, nom: String, taille: Vector3, mat: Material, pos: Vector3, rot := Vector3.ZERO, parent: Node3D = null, essentiel := false) -> Objet:
	var o := Objet.new()
	o.id_objet = id
	o.nom = nom
	o.name = id
	o.essentiel = essentiel
	var mi := MeshInstance3D.new()
	mi.name = "Surface"
	var bm := BoxMesh.new()
	bm.size = taille
	mi.mesh = bm
	mi.material_override = mat
	var cs := CollisionShape3D.new()
	var sb := BoxShape3D.new()
	sb.size = Vector3(maxf(taille.x, 0.01), maxf(taille.y, 0.01), maxf(taille.z, 0.01))
	cs.shape = sb
	o.add_child(mi)
	o.add_child(cs)
	if parent == null:
		objets_noeud.add_child(o)
		o.global_transform = Fab.t_pos(pos, rot)
		o.ancre_secours = o.global_transform
	else:
		parent.add_child(o)
		o.position = pos
		o.rotation_degrees = rot
	return o
