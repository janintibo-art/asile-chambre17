class_name Archives
extends Node3D
## Chapitre 3 : les archives interdites (v26 : les lieux ; v27 : les énigmes E17 à E24, dans
## archives_enigmes.gd).
##
## Le joueur arrive dans le sas, juste derrière la grille que le chapitre 2 a ouverte. Un couloir
## part vers l'est ; trois pièces au nord (réception, salle des dossiers, administration) et trois
## au sud (salle audio, salle de consultation, vestibule du sous-sol, fermé par un lecteur de badge).
## Même repère que l'aile abandonnée : X vers l'est, Z vers le sud, en mètres. Les archives
## prolongent l'aile à l'est de sa grille (X = 19,69).
##
## Même contrat que Aile : destination_permise, dans_limites, dans_meuble_ferme, etat_pieces,
## restaurer_etat, signal fin_chapitre.

const E := 0.18
const H := 2.7
const H_PORTE := 2.15
const L_PORTE := 1.10
## Arrivée : dans le sas, face à l'est (vers le couloir des archives).
const DEPART := Vector3(20.6, 0.0, 7.2)
const CAP_DEPART := -PI / 2
const HAUT_PARLEUR := Vector3(22.6, 2.45, 7.2)
## Grille du chapitre 2, restée ouverte derrière le joueur ; le retour se fait par le menu.
const GRILLE := Vector3(19.69, 0, 7.2)
const ANNONCE := "Haut-parleur : « Recherche terminée. Trois dossiers correspondent à votre matricule. Veuillez procéder à une vérification manuelle. »"
const RETOUR := "RETOUR PAR LE MENU\nCHAPITRE 2"

## Intérieur de chaque lieu : rectangle (X, Z, largeur, profondeur).
const ZONES := {
	"sas": Rect2(19.78, 6.4, 1.82, 1.6),
	"couloir": Rect2(21.78, 6.0, 14.02, 2.4),
	"reception": Rect2(22.4, 1.5, 4.2, 4.32),
	"dossiers": Rect2(26.78, 1.5, 4.52, 4.32),
	"administration": Rect2(31.48, 1.5, 4.32, 4.32),
	"audio": Rect2(22.4, 8.58, 4.8, 4.22),
	"consultation": Rect2(27.38, 8.58, 4.42, 4.22),
	"vestibule": Rect2(31.98, 8.58, 3.82, 4.22),
}
## Couche de rendu de chaque lieu : sa lumière n'éclaire que lui.
const COUCHES := {
	"sas": 4, "couloir": 8, "reception": 16, "dossiers": 32, "administration": 64,
	"audio": 128, "consultation": 256, "vestibule": 512,
}
## Portes sur le couloir (angle 0 : la porte s'ouvre vers le nord, 180 : vers le sud).
const PORTES := {
	"reception": {"de": "couloir", "vers": "reception", "centre": Vector3(24.5, 0, 5.91), "angle": 0.0, "plaque": "RÉCEPTION", "etat": "ouverte"},
	"dossiers": {"de": "couloir", "vers": "dossiers", "centre": Vector3(29.0, 0, 5.91), "angle": 0.0, "plaque": "SALLE DES DOSSIERS", "etat": "ouverte"},
	"administration": {"de": "couloir", "vers": "administration", "centre": Vector3(33.6, 0, 5.91), "angle": 0.0, "plaque": "ADMINISTRATION", "etat": "ouverte"},
	"audio": {"de": "couloir", "vers": "audio", "centre": Vector3(24.8, 0, 8.49), "angle": 180.0, "plaque": "SALLE AUDIO", "etat": "ouverte"},
	"consultation": {"de": "couloir", "vers": "consultation", "centre": Vector3(29.6, 0, 8.49), "angle": 180.0, "plaque": "CONSULTATION", "etat": "ouverte"},
	"vestibule": {"de": "couloir", "vers": "vestibule", "centre": Vector3(33.8, 0, 8.49), "angle": 180.0, "plaque": "SERVICE — NIVEAU -1", "etat": "verrouillee"},
}
const ANGLE_OUVERT := 95.0
## Meubles et machines faits avec Blender (v58) : outils/modeles/archives.py ; quelques
## accessoires viennent de l'aile (outils/modeles/interieur.py).
const MODELES := "res://modeles/archives.glb"
const MODELES_INTERIEUR := "res://modeles/interieur.glb"

@warning_ignore("unused_signal")
signal fin_chapitre

## Pose des modèles Blender (v58).
var decor: DecorGlb
var lampes: Dictionary = {}
var monde: StaticBody3D
var objets_noeud: Node3D
var lumieres: Node3D
var lots: Dictionary = {}
var vantaux: Dictionary = {}
var bloqueurs: Dictionary = {}
## Le vestibule du sous-sol est fermé tant que le badge de service n'a pas ouvert sa porte.
var passage_vestibule := false
var chapitre_fini := false
var _sol: ShaderMaterial
## Les énigmes E17 à E24 (v27).
var enigmes: EnigmesArchives
## Preuves, gags et les deux états de la salle de consultation (v28).
var extras: ExtrasArchives
## Tout le vestibule : y entrer termine le chapitre.
var seuil_niveau: Area3D
## Repères des meubles qui servent aux énigmes.
var bureau_reception := Transform3D.IDENTITY
var meuble_reception := Transform3D.IDENTITY
var meuble_audio := Transform3D.IDENTITY
var ecran_catalogue: Label3D
## Centres des trois casiers de la salle des dossiers (R2, S4, T1), contre le mur nord.
const CASIERS_X := [27.7, 29.05, 30.4]
var table_comparaison := Vector3(29.04, 0, 4.35)
var armoire_admin := Transform3D.IDENTITY
var console := Vector3(27.72, 0, 10.6)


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
	decor = DecorGlb.new(self, COUCHES, [MODELES, MODELES_INTERIEUR])
	_sols_et_plafonds()
	_murs()
	for nom in PORTES:
		_porte(nom)
	_sas()
	_couloir()
	_reception()
	_dossiers()
	_administration()
	_audio()
	_consultation()
	_vestibule()
	_details()
	_seuil()
	Charte.poser_repere(self, _lot("couloir"), 3, Fab.t_pos(Vector3(23.0, 1.6, 8.4), Vector3(0, 180, 0)))
	_lumieres()
	enigmes = EnigmesArchives.new(self)
	enigmes.name = "Enigmes"
	add_child(enigmes)
	enigmes.construire()
	extras = ExtrasArchives.new(self)
	extras.name = "Extras"
	add_child(extras)
	extras.construire()
	for z in ZONES:
		(lots[z] as Fab.Lot).valider(self, "Decor_" + z, COUCHES[z])
	Sons.ambiance(self, "amb_ventilation", Vector3(28.8, 2.4, 7.2), -15.0, 5.0, "Ambiance")
	Sons.ambiance(self, "amb_neon", Vector3(24.0, 2.5, 7.2), -18.0, 6.0, "Ambiance")
	Sons.etouffer_couloir(false)
	Jeu.source_pieces = etat_pieces


# =========================================================================
# Sols, plafonds, murs
# =========================================================================

## Secteur dont un lieu porte les couleurs (v64). Le sas est le seuil vu depuis l'aile : il garde ses murs verts (v21).
static func secteur_de(zone: String) -> int:
	return 2 if zone == "sas" else 3


func _sols_et_plafonds() -> void:
	_sol = Charte.sol(3)
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		_dalle(r, COUCHES[z], _sol if secteur_de(z) == 3 else Charte.sol(secteur_de(z)))
		var c := r.get_center()
		(lots[z] as Fab.Lot).boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, H + 0.05, c.y)), Fab.m_plafond())
		Fab.collision(monde, Vector3(r.size.x, 0.1, r.size.y), Vector3(c.x, H + 0.05, c.y))
	# Un seul sol solide sous toutes les archives.
	Fab.collision(monde, Vector3(16.8, 0.1, 12.0), Vector3(27.8, -0.05, 7.15))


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
		_pan(Vector3((t[0] + t[1]) / 2, (H_PORTE + H) / 2, zc), Vector3(t[1] - t[0], H - H_PORTE, E), false, nord, sud)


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
		_pan(Vector3(xc, (H_PORTE + H) / 2, (t[0] + t[1]) / 2), Vector3(E, H - H_PORTE, t[1] - t[0]), true, ouest, est)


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
		_lot(cote_a).boite(demi, Fab.t_pos(centre - decalage), Charte.mur(secteur_de(cote_a)))
	if cote_b != "":
		_lot(cote_b).boite(demi, Fab.t_pos(centre + decalage), Charte.mur(secteur_de(cote_b)))


static func _trou(centre: float) -> Array:
	return [centre - L_PORTE / 2, centre + L_PORTE / 2]


func _murs() -> void:
	# Sas : la grille à l'ouest (ouverte, mais on ne repasse pas), la porte vitrée à l'est.
	_mur_z(19.69, 6.22, 8.18, [_trou(7.2)], "", "sas")
	_mur_x(6.31, 19.6, 21.78, [], "", "sas")
	_mur_x(8.09, 19.6, 21.78, [], "sas", "")
	_mur_z(21.69, 5.82, 6.22, [], "", "couloir")
	_mur_z(21.69, 6.22, 8.18, [_trou(7.2)], "sas", "couloir")
	_mur_z(21.69, 8.18, 8.58, [], "", "couloir")
	# Couloir, mur nord
	_mur_x(5.91, 21.78, 22.31, [], "", "couloir")
	_mur_x(5.91, 22.31, 26.69, [_trou(24.5)], "reception", "couloir")
	_mur_x(5.91, 26.69, 31.39, [_trou(29.0)], "dossiers", "couloir")
	_mur_x(5.91, 31.39, 35.98, [_trou(33.6)], "administration", "couloir")
	# Couloir, mur sud
	_mur_x(8.49, 21.78, 22.31, [], "couloir", "")
	_mur_x(8.49, 22.31, 27.29, [_trou(24.8)], "couloir", "audio")
	_mur_x(8.49, 27.29, 31.89, [_trou(29.6)], "couloir", "consultation")
	_mur_x(8.49, 31.89, 35.98, [_trou(33.8)], "couloir", "vestibule")
	# Fond du couloir
	_mur_z(35.89, 5.82, 8.58, [], "couloir", "")
	# Pièces du nord
	_mur_x(1.41, 22.22, 26.69, [], "", "reception")
	_mur_x(1.41, 26.69, 31.39, [], "", "dossiers")
	_mur_x(1.41, 31.39, 35.98, [], "", "administration")
	_mur_z(22.31, 1.32, 5.82, [], "", "reception")
	_mur_z(26.69, 1.5, 5.82, [], "reception", "dossiers")
	_mur_z(31.39, 1.5, 5.82, [], "dossiers", "administration")
	_mur_z(35.89, 1.32, 5.82, [], "administration", "")
	# Pièces du sud
	_mur_z(22.31, 8.58, 12.98, [], "", "audio")
	_mur_z(27.29, 8.58, 12.8, [], "audio", "consultation")
	_mur_z(31.89, 8.58, 12.8, [], "consultation", "vestibule")
	_mur_z(35.89, 8.58, 12.98, [], "vestibule", "")
	_mur_x(12.89, 22.22, 27.29, [], "audio", "")
	_mur_x(12.89, 27.29, 31.89, [], "consultation", "")
	_mur_x(12.89, 31.89, 35.98, [], "vestibule", "")
	# Seuils : le carrelage continue sous chaque porte.
	for nom in PORTES:
		var p: Dictionary = PORTES[nom]
		var c: Vector3 = p["centre"]
		_dalle(Rect2(Vector2(c.x - L_PORTE / 2, c.z - E / 2), Vector2(L_PORTE, E)), COUCHES[p["de"]] | COUCHES[p["vers"]])
	_dalle(Rect2(21.69 - E / 2, 7.2 - L_PORTE / 2, E, L_PORTE), COUCHES["sas"] | COUCHES["couloir"])


# =========================================================================
# Portes
# =========================================================================

## Repère d'une porte : origine au centre du passage, au sol ; -Z local = côté où elle s'ouvre.
static func repere_porte(nom: String) -> Transform3D:
	var p: Dictionary = PORTES[nom]
	return Fab.t_pos(p["centre"], Vector3(0, float(p["angle"]), 0))


func _porte(nom: String) -> void:
	var p: Dictionary = PORTES[nom]
	var repere := repere_porte(nom)
	var couches: int = int(COUCHES[p["de"]]) | int(COUCHES[p["vers"]])
	var etat: String = p["etat"]
	var cadre := Fab.Lot.new()
	cadre.modele("CadrePorte", repere * Fab.t_pos(Vector3(-2.8, 0, -4.89)))
	cadre.valider(self, "Cadre_" + nom, couches)
	var v := Bouton.new()
	v.name = "Porte_" + nom
	v.nom = "Porte"
	v.transform = repere * Fab.t_pos(Vector3(-L_PORTE / 2, 0, -0.12), Vector3(0, ANGLE_OUVERT if etat == "ouverte" else 0.0, 0))
	add_child(v)
	var maillage := Fab.instance_modele(v, "Porte")
	maillage.layers = couches
	if etat == "ouverte":
		v.forme_boite(Vector3(L_PORTE, 2.14, 0.05), Vector3(L_PORTE / 2, 1.07, 0))
	else:
		v.forme_boite(Vector3(L_PORTE, 2.14, 0.27), Vector3(L_PORTE / 2, 1.07, 0.11))
	vantaux[nom] = v
	# Le joueur ne heurte jamais un vantail : c'est ce bloc invisible qui ferme le passage.
	var bloc := Fab.collision(monde, Vector3(L_PORTE, H_PORTE, E), p["centre"] + Vector3(0, H_PORTE / 2, 0))
	bloc.disabled = etat == "ouverte"
	bloqueurs[nom] = bloc
	# Plaque au-dessus de la porte, côté couloir.
	_lot(p["de"]).boite(Vector3(0.78, 0.13, 0.012), repere * Fab.t_pos(Vector3(0, 2.42, E / 2 + 0.006)), Fab.simple("plaque_aile", Color("#b9b29b"), 0.7))
	var plaque := Fab.texte(self, p["plaque"], Vector3.ZERO, 56, 0.0011, Vector3.ZERO, Color("#22241f"))
	plaque.transform = repere * Fab.t_pos(Vector3(0, 2.42, E / 2 + 0.014))
	plaque.name = "Plaque_" + nom
	if etat == "ouverte":
		v.fn_invite = func(_t): return "Porte"
	else:
		v.fn_invite = func(_t): return "Porte" if passage_vestibule else "Porte verrouillée"
		v.sur_activer = func(_t):
			if passage_vestibule:
				return
			Sons.jouer("sfx_verrou", v.global_position + Vector3(0.9, 1.0, 0), -8.0, 1.3)
			Jeu.dire("Verrouillé. Le lecteur à côté de la porte attend un badge de service.", 3.5)


# =========================================================================
# Décor de chaque lieu (v26 : meubles en place, sans les énigmes)
# =========================================================================

func _meuble(zone: String, nom: String, ancre: Vector3, pos: Vector3, angle := 0.0) -> Transform3D:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0)) * Fab.t_pos(-ancre)
	_lot(zone).modele(nom, t)
	return t


func _collision_meuble(t: Transform3D, taille: Vector3, centre: Vector3) -> void:
	var cs := Fab.collision(monde, taille, Vector3.ZERO)
	cs.transform = t * Fab.t_pos(centre)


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


## Texte peint ou imprimé, visible seulement dans son lieu.
func _ecrit(texte: String, pos: Vector3, rot: Vector3, police := 40, pixel := 0.001, couleur := Color("#22241f")) -> Label3D:
	return Fab.texte(self, texte, pos, police, pixel, rot, couleur)


func _bureau(zone: String, pos: Vector3, angle: float) -> Transform3D:
	var t := _meuble(zone, "Bureau", Vector3(0.675, 0, 4.075), pos, angle)
	_collision_meuble(t, Vector3(0.95, 0.76, 0.85), Vector3(0.675, 0.38, 4.075))
	return t


func _chaise(zone: String, pos: Vector3, angle: float) -> void:
	var t := _meuble(zone, "Chaise", Vector3(0, -0.45, 0), pos, angle)
	_collision_meuble(t, Vector3(0.42, 0.45, 0.42), Vector3(0, -0.225, 0))


## Écran cathodique posé : boîtier, verre sombre, une ligne de texte verte.
func _ecran(zone: String, pos: Vector3, angle: float, texte: String) -> Label3D:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0))
	if decor.poser(zone, "EcranCRT", t) == null:
		_lot(zone).boite(Vector3(0.42, 0.34, 0.38), t * Fab.t_pos(Vector3(0, 0.17, 0)), Fab.simple("crt_boitier", Color("#a39d88"), 0.7))
	_lot(zone).boite(Vector3(0.32, 0.24, 0.01), t * Fab.t_pos(Vector3(0, 0.18, 0.191)), Fab.emissif("crt_verre", Color("#0e2a1c"), 0.5))
	var l := _ecrit(texte, Vector3.ZERO, Vector3.ZERO, 26, 0.0009, Color("#7fe0a0"))
	l.transform = t * Fab.t_pos(Vector3(0, 0.18, 0.198))
	Fab.collision(monde, Vector3(0.42, 0.34, 0.38), pos + Vector3(0, 0.17, 0), Vector3(0, angle, 0))
	return l


## Rayonnage métallique chargé de dossiers (blocs de décor, rien à prendre).
func _rayonnage(zone: String, centre: Vector3, longueur: float, le_long_de_z: bool) -> void:
	var metal := Fab.m_metal_vert()
	var p := 0.38
	var taille := Vector3(p, 2.0, longueur) if le_long_de_z else Vector3(longueur, 2.0, p)
	Fab.collision(monde, taille, centre + Vector3(0, 1.0, 0))
	# Modèle Blender, l'avant tourné vers le milieu du lieu (même encombrement que les boîtes).
	var milieu: Vector2 = (ZONES[zone] as Rect2).get_center()
	var angle := (90.0 if centre.x < milieu.x else -90.0) if le_long_de_z else (0.0 if centre.z < milieu.y else 180.0)
	if decor.poser(zone, "Rayonnage%03d" % roundi(longueur * 100), Fab.t_pos(centre, Vector3(0, angle, 0))) != null:
		return
	var couleurs := [Color("#8a7a5c"), Color("#6f6a58"), Color("#93866a"), Color("#5f6b63")]
	for i in 5:
		var y := 0.08 + i * 0.47
		var planche := Vector3(p, 0.025, longueur) if le_long_de_z else Vector3(longueur, 0.025, p)
		_lot(zone).boite(planche, Fab.t_pos(centre + Vector3(0, y, 0)), metal)
		if i == 4:
			continue
		# Des paquets de dossiers de hauteurs différentes, avec des vides.
		var n := int(longueur / 0.42)
		for k in n:
			if (k * 7 + i * 3) % 5 == 0:
				continue
			var d := -longueur / 2 + 0.24 + k * 0.42
			var h := 0.26 + 0.05 * ((k + i) % 3)
			var c: Color = couleurs[(k + i * 2) % couleurs.size()]
			var paquet := Vector3(p - 0.1, h, 0.34) if le_long_de_z else Vector3(0.34, h, p - 0.1)
			var ou := centre + (Vector3(0, y + 0.0125 + h / 2, d) if le_long_de_z else Vector3(d, y + 0.0125 + h / 2, 0))
			_lot(zone).boite(paquet, Fab.t_pos(ou), Fab.simple("dossiers_%s" % c.to_html(false), c, 0.9))
	for s in [-1.0, 1.0]:
		var montant := centre + (Vector3(0, 1.0, s * (longueur / 2 - 0.015)) if le_long_de_z else Vector3(s * (longueur / 2 - 0.015), 1.0, 0))
		_lot(zone).boite(Vector3(p, 2.0, 0.03) if le_long_de_z else Vector3(0.03, 2.0, p), Fab.t_pos(montant), metal)


func _sas() -> void:
	var metal := Fab.m_metal_brut()
	# La grille du chapitre 2, restée ouverte contre le mur nord du sas.
	var lot := Fab.Lot.new()
	for i in 11:
		lot.cylindre(0.011, H_PORTE - 0.06, Fab.t_pos(Vector3(0.05 + i * 0.1, (H_PORTE - 0.06) / 2 + 0.03, 0)), metal, 8)
	for y in [0.06, 1.05, H_PORTE - 0.05]:
		lot.boite(Vector3(L_PORTE, 0.05, 0.035), Fab.t_pos(Vector3(L_PORTE / 2, y, 0)), metal)
	var pivot := Node3D.new()
	pivot.name = "GrilleOuverte"
	pivot.position = Vector3(GRILLE.x + E / 2 + 0.02, 0, GRILLE.z - L_PORTE / 2 + 0.03)
	pivot.rotation_degrees.y = 4.0
	add_child(pivot)
	lot.valider(pivot, "Grille", COUCHES["sas"])
	# On ne repasse pas la grille : une chaîne, un écriteau, et le noir derrière.
	bloqueurs["grille"] = Fab.collision(monde, Vector3(E, H_PORTE, L_PORTE), Vector3(GRILLE.x, H_PORTE / 2, GRILLE.z))
	_lot("sas").boite(Vector3(0.02, H_PORTE, L_PORTE + 0.4), Fab.t_pos(Vector3(GRILLE.x - 0.3, H_PORTE / 2, GRILLE.z)), Fab.m_noir())
	_lot("sas").boite(Vector3(0.015, 0.03, L_PORTE), Fab.t_pos(Vector3(GRILLE.x + 0.02, 0.95, GRILLE.z)), Fab.simple("chaine", Color("#8d2f28"), 0.6))
	_lot("sas").boite(Vector3(0.012, 0.2, 0.46), Fab.t_pos(Vector3(GRILLE.x + 0.03, 1.12, GRILLE.z)), Fab.simple("ecriteau", Color("#d8d2bf"), 0.8))
	_ecrit(RETOUR, Vector3(GRILLE.x + 0.04, 1.12, GRILLE.z), Vector3(0, 90, 0), 30, 0.0011, Color("#8d2f28")).name = "EcriteauRetour"
	var retour := Bouton.new()
	retour.name = "GrilleRetour"
	retour.nom = "Grille des archives"
	retour.position = Vector3(GRILLE.x + 0.05, H_PORTE / 2, GRILLE.z)
	add_child(retour)
	retour.forme_boite(Vector3(0.12, H_PORTE, L_PORTE))
	retour.fn_invite = func(_t): return "Retour vers l'aile abandonnée"
	retour.sur_activer = func(_t): Jeu.dire("Pour revenir dans l'aile abandonnée : menu, onglet « Partie ».", 4.0)
	# Porte vitrée du sas, ouverte : son cadre, et le vantail de verre rabattu dans le couloir.
	var cadre := Fab.Lot.new()
	cadre.modele("CadrePorte", Fab.t_pos(Vector3(21.69, 0, 7.2), Vector3(0, -90, 0)) * Fab.t_pos(Vector3(-2.8, 0, -4.89)))
	cadre.valider(self, "Cadre_sas", COUCHES["sas"] | COUCHES["couloir"])
	var verre := StandardMaterial3D.new()
	verre.albedo_color = Color(0.62, 0.75, 0.72, 0.22)
	verre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	verre.roughness = 0.15
	var vitre := Fab.boite(self, Vector3(L_PORTE - 0.06, 2.05, 0.02), Vector3(21.84 + (L_PORTE - 0.06) / 2, 1.06, 6.6), verre)
	vitre.name = "PorteVitree"
	vitre.layers = COUCHES["couloir"]
	_lot("couloir").boite(Vector3(L_PORTE, 0.05, 0.04), Fab.t_pos(Vector3(21.84 + L_PORTE / 2, 2.1, 6.6)), metal)
	_lot("couloir").boite(Vector3(L_PORTE, 0.05, 0.04), Fab.t_pos(Vector3(21.84 + L_PORTE / 2, 0.03, 6.6)), metal)
	Fab.collision(monde, Vector3(L_PORTE, 2.1, 0.04), Vector3(21.84 + L_PORTE / 2, 1.05, 6.6))
	_ecrit("ARCHIVES\nSECTEUR B", Vector3(21.69 - E / 2 - 0.006, 2.42, 7.2), Vector3(0, -90, 0), 48, 0.0011).name = "Plaque_archives"


func _couloir() -> void:
	var c := _lot("couloir")
	# Gaine technique sous le plafond et tube le long du mur nord.
	c.boite(Vector3(13.9, 0.07, 0.1), Fab.t_pos(Vector3(28.8, H - 0.12, 8.33)), Fab.m_metal_vert())
	c.cylindre(0.025, 13.9, Fab.t_pos(Vector3(28.8, H - 0.2, 6.1), Vector3(0, 0, 90)), Fab.m_metal_brut())
	# Panneaux de classement suspendus.
	for d in [[23.3, "A — F  ↑"], [27.9, "G — M  ↑"], [32.4, "N — Z  ↑"]]:
		c.boite(Vector3(0.02, 0.24, 0.9), Fab.t_pos(Vector3(d[0], 2.3, 7.2)), Fab.simple("panneau_classement", Color("#2f4a3e"), 0.8))
		_ecrit(d[1], Vector3(d[0] - 0.011, 2.3, 7.2), Vector3(0, -90, 0), 60, 0.0012, Color("#d8d2bf"))
	# Un chariot de dossiers abandonné contre le mur sud.
	var metal := Fab.m_metal_brut()
	if decor.poser("couloir", "ChariotDossiers", Fab.t_pos(Vector3(27.2, 0, 8.12), Vector3(0, 180, 0))) == null:
		c.boite(Vector3(0.9, 0.03, 0.45), Fab.t_pos(Vector3(27.2, 0.75, 8.12)), metal)
		c.boite(Vector3(0.9, 0.03, 0.45), Fab.t_pos(Vector3(27.2, 0.25, 8.12)), metal)
		for dx in [-0.43, 0.43]:
			for dz in [-0.2, 0.2]:
				c.cylindre(0.012, 0.85, Fab.t_pos(Vector3(27.2 + dx, 0.45, 8.12 + dz)), metal, 8)
		c.boite(Vector3(0.5, 0.2, 0.3), Fab.t_pos(Vector3(27.05, 0.865, 8.12), Vector3(0, 8, 0)), Fab.simple("dossiers_8a7a5c", Color("#8a7a5c"), 0.9))
		c.boite(Vector3(0.34, 0.12, 0.3), Fab.t_pos(Vector3(27.35, 0.325, 8.1), Vector3(0, -6, 0)), Fab.simple("dossiers_6f6a58", Color("#6f6a58"), 0.9))
	Fab.collision(monde, Vector3(0.9, 0.9, 0.45), Vector3(27.2, 0.45, 8.12))
	# Le lecteur de badge du vestibule est fabriqué avec les énigmes (E24).
	var r := repere_porte("vestibule")
	var t := _ecrit("ACCÈS RÉSERVÉ\nBadge de service", Vector3.ZERO, Vector3.ZERO, 22, 0.0008)
	t.transform = r * Fab.t_pos(Vector3(-0.82, 1.4, E / 2 + 0.004))


func _reception() -> void:
	var z := "reception"
	# Comptoir d'accueil face à la porte, chaise derrière.
	bureau_reception = _bureau(z, Vector3(24.5, 0, 3.4), 90.0)
	_chaise(z, Vector3(24.4, 0, 2.6), 185.0)
	# Imprimante sur son meuble, contre le mur nord (son bac recevra le ticket).
	_bloc_modele(z, Vector3(0.7, 0.7, 0.5), Vector3(23.1, 0.35, 1.8), Fab.m_metal_vert(), "MeubleImprimante", Fab.t_pos(Vector3(23.1, 0, 1.8)))
	_bloc_modele(z, Vector3(0.5, 0.24, 0.4), Vector3(23.1, 0.82, 1.8), Fab.simple("imprimante", Color("#a39d88"), 0.7), "Imprimante", Fab.t_pos(Vector3(23.1, 0.7, 1.8)))
	_lot(z).boite(Vector3(0.36, 0.015, 0.2), Fab.t_pos(Vector3(23.1, 0.78, 2.08), Vector3(-12, 0, 0)), Fab.simple("bac_imprimante", Color("#5c5a50"), 0.8))
	_ecrit("IMPRIMANTE — RECHERCHES", Vector3(23.1, 1.25, 1.512), Vector3.ZERO, 30, 0.001)
	# Terminal du catalogue.
	_bloc_modele(z, Vector3(0.8, 0.74, 0.5), Vector3(25.7, 0.37, 1.8), Fab.m_metal_vert(), "MeubleCatalogue", Fab.t_pos(Vector3(25.7, 0, 1.8)))
	ecran_catalogue = _ecran(z, Vector3(25.7, 0.74, 1.76), 0.0, "CATALOGUE\nINSÉRER UN TICKET")
	_ecrit("CATALOGUE DES ARCHIVES", Vector3(25.7, 1.45, 1.512), Vector3.ZERO, 30, 0.001)
	# Petit meuble à tiroirs contre le mur est.
	var tn := _meuble(z, "TableDeNuit", Vector3(1.765, 0, 0.875), Vector3(26.28, 0, 4.3), -90.0)
	meuble_reception = tn
	_collision_meuble(tn, Vector3(0.57, 0.78, 0.55), Vector3(1.765, 0.39, 0.875))
	_rayonnage(z, Vector3(22.62, 0, 3.6), 2.6, true)


func _dossiers() -> void:
	var z := "dossiers"
	# Trois casiers contre le mur nord : des caissons creux, leurs portes sont faites avec les
	# énigmes (E19).
	for x in CASIERS_X:
		var metal := Fab.m_metal_vert()
		for piece in [
			[Vector3(0.7, 1.9, 0.02), Vector3(x, 0.95, 1.52)],
			[Vector3(0.02, 1.9, 0.5), Vector3(x - 0.34, 0.95, 1.76)],
			[Vector3(0.02, 1.9, 0.5), Vector3(x + 0.34, 0.95, 1.76)],
			[Vector3(0.7, 0.02, 0.5), Vector3(x, 1.89, 1.76)],
			[Vector3(0.7, 0.1, 0.5), Vector3(x, 0.05, 1.76)],
			[Vector3(0.66, 0.02, 0.46), Vector3(x, 0.99, 1.76)],
		]:
			_bloc(z, piece[0], piece[1], metal)
	# Rayonnages le long des murs ouest et est.
	_rayonnage(z, Vector3(27.0, 0, 4.0), 2.8, true)
	_rayonnage(z, Vector3(31.08, 0, 4.0), 2.8, true)
	# Table de comparaison au milieu : trois supports inclinés.
	var p := table_comparaison
	if _bloc_modele(z, Vector3(1.5, 0.05, 0.7), p + Vector3(0, 0.76, 0), Fab.m_bois(), "TableComparaison", Fab.t_pos(p)):
		pass
	else:
		for dx in [-0.68, 0.68]:
			for dz in [-0.28, 0.28]:
				_lot(z).boite(Vector3(0.05, 0.74, 0.05), Fab.t_pos(p + Vector3(dx, 0.37, dz)), Fab.m_metal_brut())
	Fab.collision(monde, Vector3(1.5, 0.74, 0.7), p + Vector3(0, 0.37, 0))
	_ecrit("TABLE DE COMPARAISON", p + Vector3(0, 0.79, 0.25), Vector3(-90, 0, 0), 26, 0.001, Color("#d8d2bf"))


func _administration() -> void:
	var z := "administration"
	# Armoire à accès contrôlé contre le mur ouest (fermée).
	armoire_admin = _meuble(z, "Armoire", Vector3(5.15, 0, 1.1), Vector3(31.8, 0, 2.5), 180.0)
	# Une porte reste fermée ; l'autre s'ouvre avec la trace et le code (E23, archives_enigmes.gd).
	_lot(z).modele("PorteArmoireSud", armoire_admin * Fab.t_pos(Vector3(4.84, 0, 1.65)))
	_collision_meuble(armoire_admin, Vector3(0.02, 1.95, 1.1), Vector3(5.44, 0.975, 1.1))
	_collision_meuble(armoire_admin, Vector3(0.6, 1.95, 0.02), Vector3(5.15, 0.975, 0.56))
	_collision_meuble(armoire_admin, Vector3(0.6, 1.95, 0.02), Vector3(5.15, 0.975, 1.64))
	_collision_meuble(armoire_admin, Vector3(0.6, 0.02, 1.1), Vector3(5.15, 1.94, 1.1))
	_collision_meuble(armoire_admin, Vector3(0.6, 0.08, 1.1), Vector3(5.15, 0.04, 1.1))
	_collision_meuble(armoire_admin, Vector3(0.56, 0.02, 1.06), Vector3(5.16, 0.95, 1.1))
	_collision_meuble(armoire_admin, Vector3(0.6, 1.95, 0.55), Vector3(5.15, 0.975, 1.375))
	_lot(z).boite(Vector3(0.58, 1.86, 0.015), armoire_admin * Fab.t_pos(Vector3(5.15, 0.975, 1.1)), Fab.m_metal_peint())
	_ecrit("ACCÈS CONTRÔLÉ", Vector3(31.575, 2.15, 2.5), Vector3(0, 90, 0), 30, 0.001)
	# Bureau et chaise pivotante.
	_bureau(z, Vector3(33.7, 0, 3.5), 90.0)
	# La chaise pivotante est faite avec les gags (archives_extras.gd) ; ici, seulement son volume.
	Fab.collision(monde, Vector3(0.42, 0.45, 0.42), Vector3(33.6, 0.225, 2.7), Vector3(0, 170, 0))
	# Photocopieur contre le mur est.
	if not _bloc_modele(z, Vector3(0.6, 0.9, 0.8), Vector3(35.45, 0.45, 2.4), Fab.simple("photocopieur", Color("#a39d88"), 0.7), "Photocopieur", Fab.t_pos(Vector3(35.45, 0, 2.4), Vector3(0, -90, 0))):
		_lot(z).boite(Vector3(0.56, 0.04, 0.6), Fab.t_pos(Vector3(35.45, 0.92, 2.36)), Fab.simple("capot_photocopieur", Color("#6d6a5e"), 0.6))
	_lot(z).boite(Vector3(0.04, 0.02, 0.4), Fab.t_pos(Vector3(35.13, 0.5, 2.4)), Fab.simple("bac_imprimante", Color("#5c5a50"), 0.8))
	_ecrit("COPIES", Vector3(35.145, 0.75, 2.4), Vector3(0, -90, 0), 30, 0.001)
	_rayonnage(z, Vector3(33.6, 0, 1.72), 2.2, false)


func _audio() -> void:
	var z := "audio"
	# Meuble à tiroir contre le mur ouest (la cassette y sera rangée).
	var tn := _meuble(z, "TableDeNuit", Vector3(1.765, 0, 0.875), Vector3(22.72, 0, 10.0), 90.0)
	meuble_audio = tn
	_collision_meuble(tn, Vector3(0.57, 0.78, 0.55), Vector3(1.765, 0.39, 0.875))
	# Lecteur de bande sur un bureau contre le mur est.
	_bureau(z, Vector3(26.72, 0, 10.2), 0.0)
	_lot(z).boite(Vector3(0.34, 0.12, 0.42), Fab.t_pos(Vector3(26.75, 0.82, 10.2)), Fab.simple("lecteur_bande", Color("#3b3f3a"), 0.6))
	for dz in [-0.1, 0.1]:
		_lot(z).cylindre(0.07, 0.012, Fab.t_pos(Vector3(26.72, 0.886, 10.2 + dz)), Fab.m_metal_brut(), 16)
	_ecrit("ÉCOUTE DES BANDES", Vector3(27.195, 1.5, 10.2), Vector3(0, -90, 0), 30, 0.001)
	# Machine à écrire sur une table contre le mur sud.
	_bloc(z, Vector3(1.1, 0.05, 0.6), Vector3(24.5, 0.74, 12.42), Fab.m_bois())
	for dx in [-0.5, 0.5]:
		_lot(z).boite(Vector3(0.05, 0.72, 0.5), Fab.t_pos(Vector3(24.5 + dx, 0.36, 12.42)), Fab.m_bois())
	Fab.collision(monde, Vector3(1.1, 0.72, 0.6), Vector3(24.5, 0.36, 12.42))
	if decor.poser(z, "MachineAEcrire", Fab.t_pos(Vector3(24.5, 0.765, 12.42), Vector3(0, 180, 0))) == null:
		_lot(z).boite(Vector3(0.36, 0.1, 0.3), Fab.t_pos(Vector3(24.5, 0.815, 12.42)), Fab.simple("machine_a_ecrire", Color("#2c3a36"), 0.5))
		_lot(z).cylindre(0.03, 0.4, Fab.t_pos(Vector3(24.5, 0.9, 12.52), Vector3(0, 0, 90)), Fab.m_noir(), 10)
	_lot(z).boite(Vector3(0.22, 0.2, 0.004), Fab.t_pos(Vector3(24.5, 0.99, 12.55), Vector3(12, 0, 0)), Fab.m_papier())
	_chaise(z, Vector3(24.5, 0, 11.75), 0.0)
	# Panneaux d'isolation sur le mur nord, de part et d'autre de la porte.
	for x in [23.2, 26.3]:
		if decor.poser(z, "PanneauAcoustique", Fab.t_pos(Vector3(x, 1.4, 8.58))) == null:
			_lot(z).boite(Vector3(1.2, 1.4, 0.04), Fab.t_pos(Vector3(x, 1.4, 8.6)), Fab.m_tissu_fonce())


func _consultation() -> void:
	var z := "consultation"
	# Appareil de consultation contre le mur ouest : pupitre, deux logements, sélecteur.
	var p := console
	_bloc(z, Vector3(0.5, 0.95, 1.3), p + Vector3(0, 0.475, 0), Fab.m_metal_vert())
	_lot(z).boite(Vector3(0.46, 0.04, 1.26), Fab.t_pos(p + Vector3(0.02, 0.98, 0), Vector3(0, 0, -14)), Fab.simple("pupitre", Color("#3b3f3a"), 0.6))
	for dz in [-0.4, 0.0]:
		_lot(z).boite(Vector3(0.2, 0.012, 0.26), Fab.t_pos(p + Vector3(0.05, 1.005, dz), Vector3(0, 0, -14)), Fab.m_noir())
	_ecrit("CONSULTATION", Vector3(27.475, 1.75, p.z), Vector3(0, 90, 0), 44, 0.0011)
	_ecrit("reconstruction de référence", Vector3(27.475, 1.6, p.z), Vector3(0, 90, 0), 24, 0.001)
	_ecrit("APRÈS  |  AVANT", p + Vector3(0.17, 0.975, 0.42), Vector3(-76, 90, 0), 20, 0.0008, Color("#d8d2bf"))
	# Lutrin du registre contre le mur sud, et sa plaque.
	_bloc_modele(z, Vector3(0.7, 1.0, 0.4), Vector3(29.6, 0.5, 12.55), Fab.m_bois(), "Lutrin", Fab.t_pos(Vector3(29.6, 0, 12.55)))
	# Le registre, le portrait et les aiguilles de l'horloge changent avec l'état de la salle :
	# ils sont faits dans archives_extras.gd.
	_lot(z).boite(Vector3(0.58, 0.24, 0.01), Fab.t_pos(Vector3(29.6, 1.55, 12.795)), Fab.simple("plaque_aile", Color("#b9b29b"), 0.7))
	# Le texte de la plaque change avec l'état de la salle : il est fait avec les énigmes (E22).
	# Chaise vide, portrait abîmé et horloge arrêtée.
	_chaise(z, Vector3(30.6, 0, 10.4), 250.0)
	_lot(z).boite(Vector3(0.012, 0.6, 0.46), Fab.t_pos(Vector3(31.79, 1.6, 10.6)), Fab.m_bois())
	_lot(z).cylindre(0.16, 0.03, Fab.t_pos(Vector3(31.78, 2.05, 11.8), Vector3(0, 0, 90)), Fab.simple("horloge_archives", Color("#b9b29b"), 0.7), 20)


func _vestibule() -> void:
	var z := "vestibule"
	# Au fond : la porte du niveau -1, fermée.
	var r := Fab.t_pos(Vector3(33.8, 0, 12.89), Vector3(0, 0, 0))
	var cadre := Fab.Lot.new()
	cadre.modele("CadrePorte", r * Fab.t_pos(Vector3(-2.8, 0, -4.89)))
	cadre.modele("Porte", r * Fab.t_pos(Vector3(-L_PORTE / 2, 0, -0.12)))
	cadre.valider(self, "Porte_niveau_moins1", COUCHES[z])
	_lot(z).boite(Vector3(1.0, 0.16, 0.012), Fab.t_pos(Vector3(33.8, 2.42, 12.79)), Fab.simple("plaque_rouge", Color("#8d2f28"), 0.7))
	_ecrit("NIVEAU -1 — CONSERVATION", Vector3(33.8, 2.42, 12.782), Vector3(0, 180, 0), 44, 0.0011, Color("#e9e2cf"))
	_ecrit("SOUS-SOL\nACCÈS INTERDIT", Vector3(35.795, 1.6, 10.7), Vector3(0, -90, 0), 44, 0.0011, Color("#8d2f28"))
	# Bandes de sécurité au sol devant la porte.
	for i in 5:
		_lot(z).boite(Vector3(0.2, 0.004, 0.08), Fab.t_pos(Vector3(33.0 + i * 0.4, 0.003, 12.3), Vector3(0, 30, 0)), Fab.simple("bande_jaune", Color("#b59a3a"), 0.8))


## Accessoires de plus (v58), loin des objets des énigmes : cartons, armoire à dossiers,
## panneaux de liège, feuilles au sol.
func _details() -> void:
	# Couloir : cartons entre les portes des dossiers et de l'administration, armoire au fond.
	if decor.poser("couloir", "CartonsSol", Fab.t_pos(Vector3(31.3, 0, 6.42))) != null:
		Fab.collision(monde, Vector3(0.9, 0.78, 0.4), Vector3(31.3, 0.39, 6.42))
	if decor.poser("couloir", "ClasseurMetal", Fab.t_pos(Vector3(35.48, 0, 7.75), Vector3(0, -90, 0))) != null:
		Fab.collision(monde, Vector3(0.6, 1.3, 0.5), Vector3(35.48, 0.65, 7.75))
	decor.poser("couloir", "PapiersSol", Fab.t_pos(Vector3(25.6, 0, 7.0), Vector3(0, 40, 0)), false, DecorGlb.DISTANCE_PETITS)
	# Réception : panneau de liège sur le mur est, au-dessus du petit meuble.
	decor.poser("reception", "PanneauLiege", Fab.t_pos(Vector3(26.6, 1.55, 2.9), Vector3(0, -90, 0)), false)
	# Salle des dossiers : feuilles tombées près de la table.
	decor.poser("dossiers", "PapiersSol", Fab.t_pos(Vector3(28.0, 0, 5.25), Vector3(0, 110, 0)), false, DecorGlb.DISTANCE_PETITS)
	# Administration : armoire à dossiers et panneau de liège sur le mur est.
	if decor.poser("administration", "ClasseurMetal", Fab.t_pos(Vector3(35.48, 0, 4.7), Vector3(0, -90, 0))) != null:
		Fab.collision(monde, Vector3(0.6, 1.3, 0.5), Vector3(35.48, 0.65, 4.7))
	decor.poser("administration", "PanneauLiege", Fab.t_pos(Vector3(35.8, 1.7, 3.6), Vector3(0, -90, 0)), false)
	# Salle audio : cartons de bandes contre le mur est, sous le panneau.
	if decor.poser("audio", "CartonsSol", Fab.t_pos(Vector3(26.7, 0, 12.3), Vector3(0, -90, 0))) != null:
		Fab.collision(monde, Vector3(0.4, 0.78, 0.9), Vector3(26.7, 0.39, 12.3))


# =========================================================================
# Lumières
# =========================================================================

func _lampe(zone: String, pos: Vector3, couleur: Color, energie: float, portee: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = couleur
	l.light_energy = energie
	l.omni_range = portee
	l.omni_attenuation = 1.3
	# Le lieu lui-même, plus les objets et les mains (couches 1 et 2).
	l.light_cull_mask = int(COUCHES[zone]) | 3
	l.position = pos
	l.name = "Lampe_" + zone
	lumieres.add_child(l)
	if not lampes.has(zone):
		lampes[zone] = []
	(lampes[zone] as Array).append(l)
	return l


## Tube au plafond : boîtier lumineux et sa lampe.
func _neon(zone: String, pos: Vector3, couleur: Color, energie: float, portee: float) -> void:
	_lot(zone).boite(Vector3(0.9, 0.05, 0.11), Fab.t_pos(pos + Vector3(0, 0.2, 0)), Fab.emissif("neon_" + couleur.to_html(false), couleur, 1.5))
	_lampe(zone, pos, couleur, energie, portee)


func _lumieres() -> void:
	_neon("sas", Vector3(20.7, 2.45, 7.2), Color("#b9c4b4"), 0.6, 3.2)
	for x in [24.0, 28.8, 33.6]:
		_neon("couloir", Vector3(x, 2.45, 7.2), Color("#c3ccb8"), 0.9, 5.6)
	_neon("reception", Vector3(24.5, 2.45, 3.6), Color("#d8c9a0"), 0.95, 4.8)
	_neon("dossiers", Vector3(29.04, 2.45, 3.6), Color("#b9c4b4"), 0.9, 4.8)
	_neon("administration", Vector3(33.6, 2.45, 3.6), Color("#d8c9a0"), 0.85, 4.8)
	_neon("audio", Vector3(24.8, 2.45, 10.7), Color("#a9b8c2"), 0.7, 4.8)
	# Salle de consultation, état APRÈS : lampe froide.
	_neon("consultation", Vector3(29.6, 2.45, 10.7), Color("#9fb0c0"), 0.75, 4.8)
	_neon("vestibule", Vector3(33.9, 2.45, 10.7), Color("#b8403a"), 0.55, 4.6)


# =========================================================================
# Règles de déplacement, zones, sauvegarde
# =========================================================================

## Nom du lieu où se trouve le point (ses murs compris jusqu'à leur milieu), ou "".
static func nom_zone(p: Vector3) -> String:
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E / 2).has_point(Vector2(p.x, p.z)):
			return z
	return ""


func zone_accessible(zone: String) -> bool:
	if zone == "vestibule":
		return passage_vestibule
	return ZONES.has(zone)


## Destination de téléportation permise : dans un lieu accessible, à 15 cm des murs, ou sur
## le seuil d'une porte ouverte. Jamais derrière la porte du vestibule tant qu'elle est fermée.
func destination_permise(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(-0.15).has_point(q):
			return zone_accessible(z)
	for nom in PORTES:
		var d: Dictionary = PORTES[nom]
		if not zone_accessible(d["vers"]):
			continue
		var c: Vector3 = d["centre"]
		if absf(p.x - c.x) < L_PORTE / 2 - 0.15 and absf(p.z - c.z) < E / 2 + 0.2:
			return true
	# Seuil de la porte vitrée du sas.
	return absf(p.z - 7.2) < L_PORTE / 2 - 0.15 and absf(p.x - 21.69) < E / 2 + 0.2


## Un objet est-il encore dans les archives (sinon il est rapporté à son point de récupération) ?
func dans_limites(p: Vector3) -> bool:
	if p.y < -0.3 or p.y > 3.2:
		return false
	var q := Vector2(p.x, p.z)
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E).has_point(q):
			return true
	return false


## Les mains VR ne prennent rien dans un meuble encore fermé (casiers, tiroir, armoire).
func dans_meuble_ferme(p: Vector3) -> bool:
	return enigmes != null and enigmes.dans_meuble_ferme(p)


## Début de la fin du chapitre : plus aucune voix ni lecture en cours.
func arreter_narration() -> void:
	if enigmes != null:
		enigmes.arreter_voix()
	if extras != null:
		extras.arreter_tout()


func etat_pieces() -> Dictionary:
	var d: Dictionary = enigmes.etat_pieces() if enigmes != null else {}
	if extras != null:
		d.merge(extras.etat_pieces())
	return d


static func pieces_valides(d) -> bool:
	return EnigmesArchives.pieces_valides(d) and ExtrasArchives.pieces_valides(d)


## Remet les archives dans l'état de la partie relue.
func restaurer_etat() -> void:
	enigmes.restaurer_etat()
	extras.restaurer_etat()
	if Jeu.a("chapitre_4"):
		chapitre_fini = true
		Jeu.figer_bilan()


# =========================================================================
# Fin du chapitre : le seuil du vestibule
# =========================================================================

func _seuil() -> void:
	seuil_niveau = Area3D.new()
	seuil_niveau.name = "SeuilNiveau"
	seuil_niveau.collision_layer = 0
	seuil_niveau.collision_mask = Interaction.MASQUE_JOUEUR
	seuil_niveau.monitoring = true
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	var r: Rect2 = ZONES["vestibule"]
	b.size = Vector3(r.size.x, 2.0, r.size.y - 0.15)
	cs.shape = b
	seuil_niveau.add_child(cs)
	seuil_niveau.position = Vector3(r.get_center().x, 1.0, r.get_center().y + 0.075)
	add_child(seuil_niveau)
	seuil_niveau.body_entered.connect(func(_b): franchir_seuil())


## Vérifié à chaque image physique, en plus de l'entrée dans la zone (comme dans l'aile).
func _physics_process(_delta: float) -> void:
	if not chapitre_fini and passage_vestibule and seuil_niveau != null and seuil_niveau.has_overlapping_bodies():
		franchir_seuil()


## Fin du chapitre 3 : le joueur est entré dans le vestibule du niveau -1.
func franchir_seuil() -> void:
	if chapitre_fini or not passage_vestibule or not Jeu.a("a3_porte"):
		return
	chapitre_fini = true
	arreter_narration()
	Jeu.ajouter_note("N34", EnigmesArchives.TITRE_N34, EnigmesArchives.TEXTE_N34)
	Jeu.figer_bilan()
	Jeu.poser("chapitre_4")
	Jeu.point_controle = "chapitre_4"
	Jeu.sauvegarder()
	fin_chapitre.emit()


# =========================================================================
# Objets à prendre (comme dans l'aile)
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


## Document à prendre et à lire (il s'ajoute au carnet).
func papier(id: String, nom: String, taille: Vector3, pos: Vector3, rot: Vector3, texte: String, titre: String, police := 20, parent: Node3D = null, essentiel := false) -> Objet:
	var o := objet(id, nom, taille, Fab.m_papier(), pos, rot, parent, essentiel)
	o.mass = 0.02
	o.est_papier = true
	o.titre_lecture = titre
	o.texte_lecture = texte
	o.note_id = id
	var l := Fab.texte(o, texte, Vector3(0, taille.y / 2 + 0.0008, 0), police, 0.00042, Vector3(-90, 0, 0))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.width = (taille.x - 0.012) / 0.00042
	l.name = "Texte"
	return o
