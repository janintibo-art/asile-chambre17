class_name Aile
extends Node3D
## Chapitre 2 : l'aile abandonnée (v21). Le joueur repart du couloir rouge où la chambre 17
## l'a laissé : la sortie de secours est condamnée, la porte de sa chambre s'est refermée, et
## une porte latérale vient de se déverrouiller dans le mur de droite. Derrière, un long couloir
## dessert le poste des infirmiers, les chambres 16 et 18, les sanitaires, le local technique
## (verrouillé) et, tout au bout, la grille des archives (fermée).
##
## Ce fichier construit les lieux : murs, sols, portes, plaques, lumière de secours et meubles.
## Les énigmes E09 à E16 (v22) sont dans aile_enigmes.gd. Les preuves et les gags arriveront
## dans la version suivante.
##
## Repère : celui de la chambre 17 (mètres, X vers l'est, Z vers le sud). Les pièces du nord sont
## décalées de 1,6 m vers l'est par rapport au plan de conception, pour ne pas recouvrir la
## chambre 17 qui se trouve juste au nord du couloir rouge.

const E := 0.18
const H := 2.7
## Hauteur des passages de porte, et largeur.
const H_PORTE := 2.15
const L_PORTE := 1.10
## Arrivée : dans le couloir rouge, face à la porte latérale (mur est).
const DEPART := Vector3(2.8, 0.0, 6.6)
const CAP_DEPART := -PI / 2
const HAUT_PARLEUR := Vector3(2.8, 2.45, 5.15)
const ANNONCE := "Haut-parleur : « Patient 17… Votre présence dans cette aile n'est pas autorisée. Veuillez regagner votre chambre. …Si vous vous souvenez encore de son emplacement. »"

## Intérieur de chaque lieu : rectangle (X, Z, largeur, profondeur).
const ZONES := {
	"couloir_rouge": Rect2(1.6, 4.98, 2.4, 3.62),
	"couloir": Rect2(4.18, 6.0, 15.42, 2.4),
	"poste": Rect2(6.0, 1.5, 4.91, 4.32),
	"chambre_16": Rect2(11.09, 1.5, 3.82, 4.32),
	"local_technique": Rect2(15.09, 1.5, 4.11, 4.32),
	"sanitaires": Rect2(5.0, 8.58, 4.31, 4.22),
	"chambre_18": Rect2(9.49, 8.58, 3.91, 4.22),
	"archives": Rect2(19.78, 6.4, 1.82, 1.6),
}
## Couche de rendu de chaque lieu : sa lumière n'éclaire que lui (rien ne passe à travers les
## murs), et chaque maillage du décor ne reçoit que quelques lumières (important sur le Quest).
const COUCHES := {
	"couloir_rouge": 4, "couloir": 8, "poste": 16, "chambre_16": 32, "local_technique": 64,
	"sanitaires": 128, "chambre_18": 256, "archives": 512,
}
## Portes : lieu de chaque côté, centre du passage, angle de l'ensemble (0 : la porte s'ouvre
## vers le nord, 180 : vers le sud, -90 : vers l'est), plaque, numéro peint, état de départ.
## etat : "ouverte", "fermee" (s'ouvre à la main), "verrouillee", "condamnee".
const PORTES := {
	"chambre_17": {"de": "couloir_rouge", "vers": "", "centre": Vector3(2.8, 0, 4.89), "angle": 0.0, "plaque": "CHAMBRE 17", "numero": "", "etat": "condamnee"},
	"laterale": {"de": "couloir_rouge", "vers": "couloir", "centre": Vector3(4.09, 0, 7.2), "angle": -90.0, "plaque": "AILE B", "numero": "", "etat": "fermee"},
	"poste": {"de": "couloir", "vers": "poste", "centre": Vector3(8.6, 0, 5.91), "angle": 0.0, "plaque": "POSTE DES INFIRMIERS", "numero": "", "etat": "ouverte"},
	"chambre_16": {"de": "couloir", "vers": "chambre_16", "centre": Vector3(13.0, 0, 5.91), "angle": 0.0, "plaque": "CHAMBRE 16", "numero": "16", "etat": "ouverte"},
	"local_technique": {"de": "couloir", "vers": "local_technique", "centre": Vector3(17.1, 0, 5.91), "angle": 0.0, "plaque": "LOCAL TECHNIQUE", "numero": "", "etat": "verrouillee"},
	"sanitaires": {"de": "couloir", "vers": "sanitaires", "centre": Vector3(7.2, 0, 8.49), "angle": 180.0, "plaque": "SANITAIRES", "numero": "", "etat": "ouverte"},
	"chambre_18": {"de": "couloir", "vers": "chambre_18", "centre": Vector3(11.4, 0, 8.49), "angle": 180.0, "plaque": "CHAMBRE 18", "numero": "18", "etat": "ouverte"},
	"chambre_19": {"de": "couloir", "vers": "", "centre": Vector3(15.05, 0, 8.49), "angle": 180.0, "plaque": "CHAMBRE 19", "numero": "19", "etat": "condamnee"},
	"chambre_20": {"de": "couloir", "vers": "", "centre": Vector3(17.75, 0, 8.49), "angle": 180.0, "plaque": "CHAMBRE 20", "numero": "20", "etat": "condamnee"},
}
## Grille des archives, au bout du couloir (mur est) : passage Z 6,65–7,75.
const GRILLE := Vector3(19.69, 0, 7.2)
## La porte latérale laisse passer une fois ouverte à 80° (sur 95°), comme celle de la chambre 17.
const ANGLE_OUVERT := 95.0
const ANGLE_PASSAGE := 80.0
const DUREE_PORTE := 2.2
const ENERGIE_ROUGE := 0.7

## Le joueur a franchi le seuil des archives : fin du chapitre 2.
signal fin_chapitre

## Accessoires faits avec Blender (v57) : modeles/interieur.glb.
var decor: DecorAile
## Énigmes E09 à E16 (v22).
var enigmes: EnigmesAile
## Preuves, gags et décor facultatifs (v23).
var extras: ExtrasAile
## Lampes de secours de chaque lieu (le courant revenu, elles éclairent davantage).
var lampes: Dictionary = {}
## Où sont posés les meubles qui servent aux énigmes (repère de leur modèle vers le monde).
var table_16 := Transform3D.IDENTITY
var table_18 := Transform3D.IDENTITY
var casiers := Transform3D.IDENTITY
## Vrai quand on peut entrer dans le local technique, et passer la grille des archives.
var passage_local := false
var passage_grille := false
var chapitre_fini := false
## Battant de la grille (il pivote autour de son montant nord) et zone qui détecte l'entrée aux archives.
var grille_pivot: Node3D
var seuil_archives: Area3D
var monde: StaticBody3D
var objets_noeud: Node3D
var lumieres: Node3D
## Un lot de décor fixe par lieu.
var lots: Dictionary = {}
## Vantaux (Bouton) et blocs invisibles qui ferment les passages, par nom de porte.
var vantaux: Dictionary = {}
var bloqueurs: Dictionary = {}
## Vrai quand on peut passer la porte latérale.
var passage_lateral := false
var porte_laterale_ouverte := false
var voyant_lateral: MeshInstance3D
var lumiere_laterale: OmniLight3D
var grille: Bouton
var _sol: ShaderMaterial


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
	_sols_et_plafonds()
	_murs()
	for nom in PORTES:
		_porte(nom)
	_sortie_de_secours()
	_grille()
	_meubles()
	Charte.poser_repere(self, _lot("couloir"), 2, Fab.t_pos(Vector3(5.7, 1.6, 8.4), Vector3(0, 180, 0)))
	_lumieres()
	decor = DecorAile.new(self)
	decor.construire()
	enigmes = EnigmesAile.new(self)
	enigmes.name = "Enigmes"
	add_child(enigmes)
	enigmes.construire()
	extras = ExtrasAile.new(self)
	extras.name = "Extras"
	add_child(extras)
	extras.construire()
	for z in ZONES:
		(lots[z] as Fab.Lot).valider(self, "Decor_" + z, COUCHES[z])
	Sons.ambiance(self, "amb_couloir", Vector3(2.8, 1.5, 7.0), -8.0, 3.0, "Couloir")
	Sons.ambiance(self, "amb_ventilation", Vector3(16.0, 2.4, 7.2), -14.0, 4.0, "Ambiance")
	Sons.etouffer_couloir(false)
	Jeu.source_pieces = etat_pieces


# =========================================================================
# Sols, plafonds, murs
# =========================================================================

func _sols_et_plafonds() -> void:
	_sol = Fab.shader_mat("res://shaders/sol.gdshader")
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		_dalle(r, COUCHES[z])
		var h := 2.6 if z == "couloir_rouge" else H
		var c := r.get_center()
		(lots[z] as Fab.Lot).boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, h + 0.05, c.y)), Fab.m_plafond())
		Fab.collision(monde, Vector3(r.size.x, 0.1, r.size.y), Vector3(c.x, h + 0.05, c.y))
	# Un seul sol solide sous toute l'aile (les murs ferment le reste).
	Fab.collision(monde, Vector3(21.0, 0.1, 12.6), Vector3(11.6, -0.05, 7.2))


## Morceau de carrelage visible, éclairé par la lumière de son lieu.
func _dalle(r: Rect2, couche: int) -> void:
	var sol := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(r.size.x, 0.1, r.size.y)
	sol.mesh = bm
	var c := r.get_center()
	sol.position = Vector3(c.x, -0.05, c.y)
	sol.material_override = _sol
	sol.layers = couche
	sol.name = "Sol"
	add_child(sol)


func _lot(zone: String) -> Fab.Lot:
	return lots.get(zone) as Fab.Lot


## Mur le long de X (il sépare le nord du sud), centré sur Z = zc, de x0 à x1.
## trous : passages [[xa, xb]] ; nord et sud : lieu de chaque côté ("" : rien à voir de ce côté).
## Chaque face appartient au lieu qu'elle regarde : sa lumière ne traverse pas le mur.
func _mur_x(zc: float, x0: float, x1: float, trous: Array, nord: String, sud: String, h := H) -> void:
	var bords := [x0]
	for t in trous:
		bords.append(t[0])
		bords.append(t[1])
	bords.append(x1)
	for i in range(0, bords.size(), 2):
		_pan(Vector3((bords[i] + bords[i + 1]) / 2, h / 2, zc), Vector3(bords[i + 1] - bords[i], h, E), false, nord, sud)
	for t in trous:
		_pan(Vector3((t[0] + t[1]) / 2, (H_PORTE + h) / 2, zc), Vector3(t[1] - t[0], h - H_PORTE, E), false, nord, sud)


## Mur le long de Z (il sépare l'ouest de l'est), centré sur X = xc, de z0 à z1.
func _mur_z(xc: float, z0: float, z1: float, trous: Array, ouest: String, est: String, h := H) -> void:
	var bords := [z0]
	for t in trous:
		bords.append(t[0])
		bords.append(t[1])
	bords.append(z1)
	for i in range(0, bords.size(), 2):
		_pan(Vector3(xc, h / 2, (bords[i] + bords[i + 1]) / 2), Vector3(E, h, bords[i + 1] - bords[i]), true, ouest, est)
	for t in trous:
		_pan(Vector3(xc, (H_PORTE + h) / 2, (t[0] + t[1]) / 2), Vector3(E, h - H_PORTE, t[1] - t[0]), true, ouest, est)


## Un pan de mur plein : une collision, et une demi-épaisseur visible par côté.
func _pan(centre: Vector3, taille: Vector3, le_long_de_z: bool, cote_a: String, cote_b: String) -> void:
	if taille.x <= 0.001 or taille.y <= 0.001 or taille.z <= 0.001:
		return
	Fab.collision(monde, taille, centre)
	var mur := Fab.m_mur()
	var demi := taille
	var decalage := Vector3.ZERO
	if le_long_de_z:
		demi.x = E / 2
		decalage.x = E / 4
	else:
		demi.z = E / 2
		decalage.z = E / 4
	if cote_a != "":
		_lot(cote_a).boite(demi, Fab.t_pos(centre - decalage), mur)
	if cote_b != "":
		_lot(cote_b).boite(demi, Fab.t_pos(centre + decalage), mur)


static func _trou(centre: float) -> Array:
	return [centre - L_PORTE / 2, centre + L_PORTE / 2]


func _murs() -> void:
	# Couloir rouge (celui de la fin du chapitre 1)
	_mur_x(4.89, 1.42, 4.18, [_trou(2.8)], "", "couloir_rouge")
	_mur_z(1.51, 4.8, 8.78, [], "", "couloir_rouge")
	_mur_x(8.69, 1.42, 4.18, [], "couloir_rouge", "")
	_mur_z(4.09, 4.8, 6.0, [], "couloir_rouge", "")
	_mur_z(4.09, 6.0, 8.4, [_trou(7.2)], "couloir_rouge", "couloir")
	_mur_z(4.09, 8.4, 8.78, [], "couloir_rouge", "")
	# Couloir principal, mur nord
	_mur_x(5.91, 4.18, 6.0, [], "", "couloir")
	_mur_x(5.91, 6.0, 11.0, [_trou(8.6)], "poste", "couloir")
	_mur_x(5.91, 11.0, 15.0, [_trou(13.0)], "chambre_16", "couloir")
	_mur_x(5.91, 15.0, 19.38, [_trou(17.1)], "local_technique", "couloir")
	_mur_x(5.91, 19.38, 19.78, [], "", "couloir")
	# Couloir principal, mur sud
	_mur_x(8.49, 4.18, 4.91, [], "couloir", "")
	_mur_x(8.49, 4.91, 9.4, [_trou(7.2)], "couloir", "sanitaires")
	_mur_x(8.49, 9.4, 13.49, [_trou(11.4)], "couloir", "chambre_18")
	_mur_x(8.49, 13.49, 19.78, [_trou(15.05), _trou(17.75)], "couloir", "")
	# Fond du couloir : la grille des archives, et le sas sombre derrière elle
	_mur_z(19.69, 5.82, 8.58, [_trou(7.2)], "couloir", "archives")
	_mur_x(6.31, 19.78, 21.78, [], "", "archives")
	_mur_x(8.09, 19.78, 21.78, [], "archives", "")
	_mur_z(21.69, 6.22, 8.18, [], "archives", "")
	# Pièces du nord : poste des infirmiers, chambre 16, local technique
	_mur_x(1.41, 5.82, 11.0, [], "", "poste")
	_mur_x(1.41, 11.0, 15.0, [], "", "chambre_16")
	_mur_x(1.41, 15.0, 19.38, [], "", "local_technique")
	_mur_z(5.91, 1.32, 5.82, [], "", "poste")
	_mur_z(11.0, 1.5, 5.82, [], "poste", "chambre_16")
	_mur_z(15.0, 1.5, 5.82, [], "chambre_16", "local_technique")
	_mur_z(19.29, 1.32, 5.82, [], "local_technique", "")
	# Pièces du sud : sanitaires, chambre 18
	_mur_z(4.91, 8.58, 12.98, [], "", "sanitaires")
	_mur_z(9.4, 8.58, 12.8, [], "sanitaires", "chambre_18")
	_mur_z(13.49, 8.58, 12.98, [], "chambre_18", "")
	_mur_x(12.89, 4.82, 9.4, [], "sanitaires", "")
	_mur_x(12.89, 9.4, 13.58, [], "chambre_18", "")
	# Seuils : le carrelage continue sous chaque porte ouverte ou à ouvrir.
	for nom in PORTES:
		var p: Dictionary = PORTES[nom]
		if p["vers"] == "":
			continue
		var c: Vector3 = p["centre"]
		var le_long_de_z: bool = absf(float(p["angle"])) == 90.0
		var t := Vector2(E, L_PORTE) if le_long_de_z else Vector2(L_PORTE, E)
		_dalle(Rect2(Vector2(c.x, c.z) - t / 2, t), COUCHES[p["de"]] | COUCHES[p["vers"]])
	_dalle(Rect2(GRILLE.x - E / 2, GRILLE.z - L_PORTE / 2, E, L_PORTE), COUCHES["couloir"] | COUCHES["archives"])
	# Plinthe technique : une gaine court sous le plafond du couloir principal (côté sud).
	_lot("couloir").boite(Vector3(15.3, 0.07, 0.1), Fab.t_pos(Vector3(11.9, H - 0.12, 8.33)), Fab.m_metal_vert())
	_lot("couloir").cylindre(0.025, 15.3, Fab.t_pos(Vector3(11.9, H - 0.2, 6.1), Vector3(0, 0, 90)), Fab.m_metal_brut())


# =========================================================================
# Portes
# =========================================================================

## Repère d'une porte : origine au centre du passage, au sol ; -Z local = côté où elle s'ouvre.
static func repere_porte(nom: String) -> Transform3D:
	var p: Dictionary = PORTES[nom]
	return Fab.t_pos(p["centre"], Vector3(0, float(p["angle"]), 0))


func _couches_porte(nom: String) -> int:
	var p: Dictionary = PORTES[nom]
	var c: int = COUCHES[p["de"]]
	if p["vers"] != "":
		c |= COUCHES[p["vers"]]
	return c


func _porte(nom: String) -> void:
	var p: Dictionary = PORTES[nom]
	var repere := repere_porte(nom)
	var couches := _couches_porte(nom)
	var etat: String = p["etat"]
	# Huisserie : le modèle est fait pour la porte de la chambre 17 (centre X 2,8 ; Z 4,89).
	var cadre := Fab.Lot.new()
	cadre.modele("CadrePorte", repere * Fab.t_pos(Vector3(-2.8, 0, -4.89)))
	cadre.valider(self, "Cadre_" + nom, couches)
	# Vantail : charnière à gauche quand on regarde vers le côté où il s'ouvre.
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
		# Porte fermée : la zone à viser dépasse du mur côté couloir, devant le bloc invisible.
		v.forme_boite(Vector3(L_PORTE, 2.14, 0.27), Vector3(L_PORTE / 2, 1.07, 0.11))
	vantaux[nom] = v
	# Le joueur ne heurte jamais un vantail : c'est ce bloc invisible qui ferme le passage.
	var bloc := Fab.collision(monde, Vector3(L_PORTE, H_PORTE, E), p["centre"] + Vector3(0, H_PORTE / 2, 0), Vector3(0, float(p["angle"]), 0))
	bloc.disabled = etat == "ouverte"
	bloqueurs[nom] = bloc
	# Plaque au-dessus de la porte et numéro peint, du côté d'où l'on arrive (+Z local).
	var face := repere * Fab.t_pos(Vector3(0, 2.42, E / 2 + 0.006))
	_lot(p["de"]).boite(Vector3(0.62, 0.13, 0.012), face, Fab.simple("plaque_aile", Color("#b9b29b"), 0.7))
	var plaque := Fab.texte(self, p["plaque"], Vector3.ZERO, 64, 0.0011, Vector3.ZERO, Color("#22241f"))
	plaque.transform = repere * Fab.t_pos(Vector3(0, 2.42, E / 2 + 0.014))
	plaque.name = "Plaque_" + nom
	if p["numero"] != "":
		Fab.texte(v, p["numero"], Vector3(0.55, 1.88, 0.027), 90, 0.0012, Vector3.ZERO, Color("#d8d2bf"))
	match etat:
		"ouverte":
			v.fn_invite = func(_t): return "Porte"
		"fermee":
			v.fn_invite = func(_t): return "Porte" if porte_laterale_ouverte else "Ouvrir la porte"
			v.sur_activer = func(_t): ouvrir_porte_laterale(true)
		"verrouillee":
			v.fn_invite = func(_t): return "Porte" if passage_local else "Porte verrouillée"
			v.sur_activer = func(_t):
				if passage_local:
					return
				Sons.jouer("sfx_verrou", v.global_position + Vector3(0.9, 1.0, 0), -8.0, 1.3)
				Jeu.dire("Verrouillé. Le lecteur à côté de la porte attend un badge de maintenance.", 3.5)
		"condamnee":
			if nom == "chambre_17":
				v.fn_invite = func(_t): return "Porte de la chambre 17"
				v.sur_activer = func(_t):
					Sons.jouer("sfx_verrou", v.global_position + Vector3(0.9, 1.0, 0), -8.0, 1.1)
					Jeu.dire("La porte de la chambre 17 s'est refermée derrière toi. Plus moyen de revenir en arrière.", 4.0)
			else:
				v.fn_invite = func(_t): return "Porte condamnée"
				v.sur_activer = func(_t): Jeu.dire("Condamnée. Personne n'est entré ici depuis longtemps.", 3.0)
				_planches(nom)


## Deux planches clouées en travers et un écriteau rouge : la porte ne s'ouvrira pas.
func _planches(nom: String) -> void:
	var p: Dictionary = PORTES[nom]
	var repere := repere_porte(nom)
	var lot := _lot(p["de"])
	lot.boite(Vector3(1.36, 0.14, 0.025), repere * Fab.t_pos(Vector3(0, 0.82, 0.118), Vector3(0, 0, 7)), Fab.m_bois())
	lot.boite(Vector3(1.36, 0.14, 0.025), repere * Fab.t_pos(Vector3(0, 1.38, 0.118), Vector3(0, 0, -5)), Fab.m_bois())
	# L'écriteau est vissé sur la planche du haut.
	lot.boite(Vector3(0.46, 0.11, 0.008), repere * Fab.t_pos(Vector3(0, 1.38, 0.135), Vector3(0, 0, -5)), Fab.simple("ecriteau_rouge", Color("#a63e36"), 0.7))
	var t := Fab.texte(self, "CONDAMNÉE", Vector3.ZERO, 56, 0.0011, Vector3.ZERO, Color("#efe8d6"))
	t.transform = repere * Fab.t_pos(Vector3(0, 1.38, 0.141), Vector3(0, 0, -5))


## Le loquet de la porte latérale vient de claquer : un voyant vert s'allume au-dessus d'elle.
func signaler_porte_laterale(avec_son := true) -> void:
	voyant_lateral.material_override = Fab.emissif("voyant_lateral_allume", Color("#4c9565"), 2.4)
	lumiere_laterale.visible = true
	if avec_son:
		Sons.jouer("sfx_verrou", Vector3(4.0, 1.1, 7.6), 0.0, 0.9)


## La porte latérale s'ouvre vers le couloir principal. On ne passe que lorsqu'elle est assez ouverte.
func ouvrir_porte_laterale(avec_animation: bool) -> void:
	if porte_laterale_ouverte:
		return
	porte_laterale_ouverte = true
	signaler_porte_laterale(false)
	Jeu.poser("aile_porte_laterale")
	var v: Bouton = vantaux["laterale"]
	var base := float(PORTES["laterale"]["angle"])
	if not avec_animation:
		v.rotation_degrees.y = base + ANGLE_OUVERT
		_liberer_passage_lateral()
		return
	Sons.jouer("sfx_porte", v.global_position + Vector3(0, 1.0, 0.5), 4.0)
	var tw := create_tween()
	tw.tween_method(func(a: float):
		v.rotation_degrees.y = base + a
		if a >= ANGLE_PASSAGE:
			_liberer_passage_lateral(), 0.0, ANGLE_OUVERT, DUREE_PORTE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _liberer_passage_lateral() -> void:
	if passage_lateral:
		return
	passage_lateral = true
	(bloqueurs["laterale"] as CollisionShape3D).set_deferred("disabled", true)


# =========================================================================
# Sortie de secours condamnée, grille des archives
# =========================================================================

## La sortie de secours du chapitre 1, telle que le joueur l'a laissée : verrouillée, enseigne rouge.
func _sortie_de_secours() -> void:
	var lot := _lot("couloir_rouge")
	var z := 8.6
	var cx := 2.8
	var h := 2.08
	var lv := 0.78
	var cadre := Fab.m_metal_brut()
	for cote in [-1.0, 1.0]:
		lot.boite(Vector3(0.09, h + 0.09, 0.1), Fab.t_pos(Vector3(cx + cote * (lv + 0.045), (h + 0.09) / 2, z - 0.05)), cadre)
	lot.boite(Vector3(2 * lv + 0.18, 0.09, 0.1), Fab.t_pos(Vector3(cx, h + 0.045, z - 0.05)), cadre)
	for cote in [-1.0, 1.0]:
		var x: float = cx + cote * (lv / 2 + 0.004)
		lot.boite(Vector3(lv - 0.008, h, 0.05), Fab.t_pos(Vector3(x, h / 2, z - 0.035)), Fab.m_metal_vert())
		lot.boite(Vector3(0.3, 0.46, 0.008), Fab.t_pos(Vector3(x, 1.55, z - 0.063)), cadre)
		lot.boite(Vector3(0.25, 0.41, 0.008), Fab.t_pos(Vector3(x, 1.55, z - 0.068)), Fab.materiau_nomme("judas"))
		lot.boite(Vector3(lv - 0.16, 0.05, 0.05), Fab.t_pos(Vector3(x, 1.02, z - 0.085)), Fab.simple("barre_issue", Color("#b9b7ae"), 0.45, 0.1))
		lot.boite(Vector3(lv - 0.008, 0.22, 0.006), Fab.t_pos(Vector3(x, 0.11, z - 0.062)), cadre)
	var enseigne := Fab.boite(self, Vector3(0.6, 0.18, 0.05), Vector3(cx, h + 0.25, z - 0.03), Fab.emissif("enseigne_condamnee", Color("#d92b1e"), 2.2))
	enseigne.name = "EnseigneSortie"
	enseigne.layers = COUCHES["couloir_rouge"]
	var t := Fab.texte(self, "CONDAMNÉE", Vector3(cx, h + 0.25, z - 0.058), 64, 0.0011, Vector3(0, 180, 0), Color("#f4fff5"))
	t.name = "TexteSortie"
	t.shaded = false
	var issue := Bouton.new()
	issue.name = "SortieDeSecours"
	issue.nom = "Sortie de secours condamnée"
	issue.position = Vector3(cx, 1.05, z - 0.06)
	add_child(issue)
	issue.forme_boite(Vector3(2 * lv, 2.1, 0.1))
	issue.sur_activer = func(_t):
		Sons.jouer("sfx_verrou", issue.global_position, -6.0, 0.8)
		Jeu.dire("Les barres ne bougent plus : la sortie est condamnée.", 3.0)


## Grille des archives : un battant de barreaux qui pivote autour de son montant nord. Elle ferme
## le fond du couloir ; le sas derrière elle reste dans le noir. Son lecteur de badge (à droite)
## est construit avec les énigmes.
func _grille() -> void:
	var metal := Fab.m_metal_brut()
	var x := GRILLE.x
	var z0 := GRILLE.z - L_PORTE / 2
	grille_pivot = Node3D.new()
	grille_pivot.name = "GrillePivot"
	grille_pivot.position = Vector3(x, 0, z0)
	add_child(grille_pivot)
	var lot := Fab.Lot.new()
	for i in 11:
		lot.cylindre(0.011, H_PORTE - 0.06, Fab.t_pos(Vector3(0, (H_PORTE - 0.06) / 2 + 0.03, 0.05 + i * 0.1)), metal, 8)
	for y in [0.06, 1.05, H_PORTE - 0.05]:
		lot.boite(Vector3(0.035, 0.05, L_PORTE), Fab.t_pos(Vector3(0, y, L_PORTE / 2)), metal)
	lot.boite(Vector3(0.06, 0.2, 0.14), Fab.t_pos(Vector3(0, 1.05, L_PORTE - 0.09)), Fab.m_metal_vert())
	lot.valider(grille_pivot, "Grille", COUCHES["couloir"] | COUCHES["archives"])
	var couloir := _lot("couloir")
	# Plaque au-dessus de la grille (mur est, face au couloir).
	couloir.boite(Vector3(0.012, 0.13, 0.62), Fab.t_pos(Vector3(x - E / 2 - 0.006, 2.42, GRILLE.z)), Fab.simple("plaque_aile", Color("#b9b29b"), 0.7))
	Fab.texte(self, "ARCHIVES", Vector3(x - E / 2 - 0.014, 2.42, GRILLE.z), 64, 0.0011, Vector3(0, -90, 0), Color("#22241f")).name = "Plaque_archives"
	grille = Bouton.new()
	grille.name = "GrilleArchives"
	grille.nom = "Grille des archives"
	grille.position = Vector3(x, H_PORTE / 2, GRILLE.z)
	add_child(grille)
	grille.forme_boite(Vector3(E + 0.06, H_PORTE, L_PORTE))
	# Rien ne passe : ni le joueur, ni un objet lancé.
	bloqueurs["grille"] = Fab.collision(monde, Vector3(E, H_PORTE, L_PORTE), Vector3(x, H_PORTE / 2, GRILLE.z))
	# Entrée aux archives : tout le sas derrière la grille (une téléportation au fond compte aussi).
	seuil_archives = Area3D.new()
	seuil_archives.name = "SeuilArchives"
	seuil_archives.collision_layer = 0
	seuil_archives.collision_mask = Interaction.MASQUE_JOUEUR
	seuil_archives.monitoring = true
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	var r: Rect2 = ZONES["archives"]
	b.size = Vector3(r.size.x - 0.15, 2.0, r.size.y)
	cs.shape = b
	seuil_archives.add_child(cs)
	seuil_archives.position = Vector3(r.get_center().x + 0.075, 1.0, r.get_center().y)
	add_child(seuil_archives)
	seuil_archives.body_entered.connect(func(_b): franchir_seuil())


## Vérifié à chaque image physique, en plus de l'entrée dans la zone (comme pour la chambre 17).
func _physics_process(_delta: float) -> void:
	if not chapitre_fini and passage_grille and seuil_archives != null and seuil_archives.has_overlapping_bodies():
		franchir_seuil()


## Fin du chapitre 2 : le joueur est entré dans les archives.
func franchir_seuil() -> void:
	if chapitre_fini or not passage_grille or not Jeu.a("grille_ouverte"):
		return
	chapitre_fini = true
	arreter_narration()
	Jeu.figer_bilan()
	Jeu.poser("chapitre_3")
	Jeu.point_controle = "chapitre_3"
	Jeu.sauvegarder()
	fin_chapitre.emit()


## Les mains VR ne prennent rien dans un meuble encore fermé.
func dans_meuble_ferme(p: Vector3) -> bool:
	return enigmes != null and enigmes.dans_meuble_ferme(p)


## Début de la fin du chapitre : les voix et les gags en cours se taisent, l'annonce des archives
## passe avant tout (v24).
func arreter_narration() -> void:
	if enigmes != null:
		enigmes.arreter_voix()
	if extras != null:
		extras.arreter_tout()


## Fabrique un objet à prendre (boîte ou cylindre), comme ceux de la chambre 17.
func objet(id: String, nom: String, taille: Vector3, mat: Material, pos: Vector3, rot := Vector3.ZERO, parent: Node3D = null, essentiel := false, cylindre := false) -> Objet:
	var o := Objet.new()
	o.id_objet = id
	o.nom = nom
	o.name = id
	o.essentiel = essentiel
	var mi := MeshInstance3D.new()
	mi.name = "Surface"
	var cs := CollisionShape3D.new()
	if cylindre:
		var c := CylinderMesh.new()
		c.top_radius = taille.x / 2
		c.bottom_radius = taille.x / 2
		c.height = taille.y
		c.radial_segments = 12
		c.rings = 1
		mi.mesh = c
		var sh := CylinderShape3D.new()
		sh.radius = taille.x / 2
		sh.height = taille.y
		cs.shape = sh
	else:
		var b := BoxMesh.new()
		b.size = taille
		mi.mesh = b
		var sb := BoxShape3D.new()
		sb.size = Vector3(maxf(taille.x, 0.01), maxf(taille.y, 0.01), maxf(taille.z, 0.01))
		cs.shape = sb
	mi.material_override = mat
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


## Feuille de papier à prendre et à lire (elle s'ajoute au carnet).
func papier(id: String, nom: String, taille: Vector3, pos: Vector3, rot: Vector3, texte: String, titre: String, police := 20, parent: Node3D = null) -> Objet:
	var o := objet(id, nom, taille, Fab.m_papier(), pos, rot, parent)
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


# =========================================================================
# Meubles (premier ameublement : lits, bureau du poste, lavabos)
# =========================================================================

## Pose un meuble de modeles/meubles.glb. Les modèles sont dessinés à leur place dans la
## chambre 17 : ancre est le point du modèle (dans ce repère) qui doit arriver en pos.
func _meuble(zone: String, nom: String, ancre: Vector3, pos: Vector3, angle := 0.0) -> Transform3D:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0)) * Fab.t_pos(-ancre)
	_lot(zone).modele(nom, t)
	return t


## Collision d'un meuble, donnée dans le repère de la chambre 17 comme son modèle.
func _collision_meuble(t: Transform3D, taille: Vector3, centre: Vector3) -> void:
	var cs := Fab.collision(monde, taille, Vector3.ZERO)
	cs.transform = t * Fab.t_pos(centre)


func _lit(zone: String, pos: Vector3, angle: float) -> void:
	var t := _meuble(zone, "Lit", Vector3(0.8, 0, 1.65), pos, angle)
	_collision_meuble(t, Vector3(1.0, 0.455, 2.1), Vector3(0.8, 0.2275, 1.65))
	_collision_meuble(t, Vector3(1.0, 0.5, 0.06), Vector3(0.8, 0.8, 0.63))
	var matelas := t * Fab.t_pos(Vector3(0.35, 0.46, 1.655))
	_lot(zone).modele("Matelas", matelas)
	_lot(zone).modele("Oreiller", matelas * Fab.t_pos(Vector3(0.45, 0.21, -0.795)))
	_collision_meuble(t, Vector3(0.9, 0.16, 1.95), Vector3(0.8, 0.54, 1.655))


## Collisions creuses d'une table de nuit (dessus, côtés, fond, tablette), sans la façade :
## ses tiroirs doivent pouvoir sortir et être visés.
func _collisions_table_de_nuit(t: Transform3D) -> void:
	var c := Vector3(1.765, 0, 0.875)
	var w := 0.57
	var d := 0.55
	_collision_meuble(t, Vector3(w, 0.03, d), c + Vector3(0, 0.765, 0))
	_collision_meuble(t, Vector3(0.02, 0.70, d), c + Vector3(-w / 2 + 0.01, 0.40, 0))
	_collision_meuble(t, Vector3(0.02, 0.70, d), c + Vector3(w / 2 - 0.01, 0.40, 0))
	_collision_meuble(t, Vector3(w, 0.70, 0.02), c + Vector3(0, 0.40, -d / 2 + 0.01))
	_collision_meuble(t, Vector3(w, 0.07, d), c + Vector3(0, 0.035, 0))
	_collision_meuble(t, Vector3(w - 0.04, 0.02, d - 0.02), c + Vector3(0, 0.395, 0))


func _meubles() -> void:
	# Chambre 16 : lit contre le mur ouest, table de nuit à côté.
	_lit("chambre_16", Vector3(11.75, 0, 2.75), 0.0)
	table_16 = _meuble("chambre_16", "TableDeNuit", Vector3(1.765, 0, 0.875), Vector3(12.7, 0, 1.8))
	_collisions_table_de_nuit(table_16)
	# Chambre 18 : lit contre le mur est (tête au sud), armoire fermée contre le mur ouest.
	_lit("chambre_18", Vector3(12.75, 0, 11.55), 180.0)
	var ar := _meuble("chambre_18", "Armoire", Vector3(5.15, 0, 1.1), Vector3(9.82, 0, 11.6), 180.0)
	for porte in ["PorteArmoireNord", "PorteArmoireSud"]:
		_lot("chambre_18").modele(porte, ar * Fab.t_pos(Vector3(4.84, 0, 0.55 if porte == "PorteArmoireNord" else 1.65)))
	_collision_meuble(ar, Vector3(0.62, 1.95, 1.1), Vector3(5.15, 0.975, 1.1))
	# Chambre 18 : une table de nuit contre le mur sud, où est posée la boîte de maintenance.
	table_18 = _meuble("chambre_18", "TableDeNuit", Vector3(1.765, 0, 0.875), Vector3(11.5, 0, 12.5), 180.0)
	_collision_meuble(table_18, Vector3(0.57, 0.78, 0.55), Vector3(1.765, 0.39, 0.875))
	# Poste des infirmiers : bureau face à la porte, chaise repoussée, armoire à dossiers.
	var bu := _meuble("poste", "Bureau", Vector3(0.675, 0, 4.075), Vector3(8.6, 0, 3.3), 90.0)
	_collision_meuble(bu, Vector3(0.95, 0.76, 0.85), Vector3(0.675, 0.38, 4.075))
	var ch := _meuble("poste", "Chaise", Vector3(0, -0.45, 0), Vector3(8.35, 0, 2.55), 200.0)
	_collision_meuble(ch, Vector3(0.42, 0.45, 0.42), Vector3(0, -0.225, 0))
	_lot("poste").modele("Gobelet", Fab.t_pos(Vector3(8.95, 0.805, 3.2), Vector3(0, 40, 0)))
	# Les casiers : une armoire à deux portes (celles-ci sont posées avec les énigmes). Collisions
	# creuses, comme l'armoire de la chambre 17 : on doit pouvoir prendre ce qu'il y a dedans.
	casiers = _meuble("poste", "Armoire", Vector3(5.15, 0, 1.1), Vector3(6.32, 0, 2.6), 180.0)
	_collision_meuble(casiers, Vector3(0.02, 1.95, 1.1), Vector3(5.44, 0.975, 1.1))
	_collision_meuble(casiers, Vector3(0.6, 1.95, 0.02), Vector3(5.15, 0.975, 0.56))
	_collision_meuble(casiers, Vector3(0.6, 1.95, 0.02), Vector3(5.15, 0.975, 1.64))
	_collision_meuble(casiers, Vector3(0.6, 0.02, 1.1), Vector3(5.15, 1.94, 1.1))
	_collision_meuble(casiers, Vector3(0.6, 0.08, 1.1), Vector3(5.15, 0.04, 1.1))
	_collision_meuble(casiers, Vector3(0.56, 0.02, 1.06), Vector3(5.16, 0.95, 1.1))
	# Local technique : un établi contre le mur ouest.
	var et := _meuble("local_technique", "Bureau", Vector3(0.675, 0, 4.075), Vector3(15.62, 0, 3.4))
	_collision_meuble(et, Vector3(0.95, 0.76, 0.85), Vector3(0.675, 0.38, 4.075))
	# Sanitaires : deux lavabos contre le mur est (comme celui de la chambre 17).
	for dz in [0.0, 1.3]:
		var la := _meuble("sanitaires", "Lavabo", Vector3(5.6, 0, 2.775), Vector3(9.31, 0, 9.8 + dz))
		_collision_meuble(la, Vector3(0.56, 0.9, 0.64), Vector3(5.3, 0.45, 2.775))


# =========================================================================
# Lumières (éclairage de secours : le courant n'est pas encore revenu)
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


## Bloc de secours au plafond : petit boîtier lumineux et sa lampe.
func _bloc_secours(zone: String, pos: Vector3, couleur: Color, energie: float, portee: float) -> void:
	_lot(zone).boite(Vector3(0.3, 0.05, 0.11), Fab.t_pos(pos + Vector3(0, 0.2, 0)), Fab.emissif("secours_" + couleur.to_html(false), couleur, 1.4))
	_lampe(zone, pos, couleur, energie, portee)


func _lumieres() -> void:
	# Couloir rouge : la lumière de secours du chapitre 1.
	_lot("couloir_rouge").boite(Vector3(0.34, 0.05, 0.12), Fab.t_pos(Vector3(2.8, 2.575, 7.4)), Fab.emissif("secours", Color("#c4463c"), 1.5))
	_lampe("couloir_rouge", Vector3(2.8, 2.3, 7.4), Color("#b8403a"), ENERGIE_ROUGE, 3.6)
	# Voyant au-dessus de la porte latérale, éteint tant que le loquet n'a pas claqué.
	voyant_lateral = Fab.boite(self, Vector3(0.02, 0.05, 0.16), Vector3(3.985, 2.27, 7.2), Fab.emissif("voyant_lateral_eteint", Color("#1c2a22"), 0.2))
	voyant_lateral.name = "VoyantLateral"
	voyant_lateral.layers = COUCHES["couloir_rouge"]
	lumiere_laterale = _lampe("couloir_rouge", Vector3(3.7, 2.1, 7.2), Color("#4c9565"), 0.55, 2.4)
	lumiere_laterale.name = "LumiereLaterale"
	lumiere_laterale.visible = false
	# Couloir principal : trois blocs de secours pâles, de loin en loin.
	for x in [6.4, 11.9, 17.4]:
		_bloc_secours("couloir", Vector3(x, 2.45, 7.2), Color("#b9c4b4"), 0.75, 5.2)
	# Une lampe par pièce, faible : assez pour voir où l'on met les pieds.
	_bloc_secours("poste", Vector3(8.45, 2.45, 3.6), Color("#d8c9a0"), 0.8, 4.6)
	_bloc_secours("chambre_16", Vector3(13.0, 2.45, 3.6), Color("#9fb0aa"), 0.6, 4.4)
	_bloc_secours("local_technique", Vector3(17.1, 2.45, 3.6), Color("#9fb0aa"), 0.5, 4.4)
	_bloc_secours("sanitaires", Vector3(7.15, 2.45, 10.7), Color("#a9c2b2"), 0.65, 4.4)
	_bloc_secours("chambre_18", Vector3(11.45, 2.45, 10.7), Color("#9fb0aa"), 0.6, 4.4)


# =========================================================================
# Règles de déplacement, zones, sauvegarde
# =========================================================================

## Nom du lieu où se trouve le point (ses murs compris jusqu'à leur milieu), ou "".
static func nom_zone(p: Vector3) -> String:
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E / 2).has_point(Vector2(p.x, p.z)):
			return z
	return ""


## Le joueur a-t-il le droit d'être dans ce lieu, vu les portes ouvertes ?
func zone_accessible(zone: String) -> bool:
	match zone:
		"couloir_rouge":
			return true
		"couloir", "poste", "chambre_16", "sanitaires", "chambre_18":
			return passage_lateral
		"local_technique":
			return passage_lateral and passage_local
		"archives":
			return passage_lateral and passage_grille
	return false


## Destination de téléportation permise : dans un lieu accessible, à 15 cm des murs, ou sur
## le seuil d'une porte ouverte. Jamais derrière une porte fermée ni derrière la grille.
func destination_permise(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(-0.15).has_point(q):
			return zone_accessible(z)
	for nom in PORTES:
		var d: Dictionary = PORTES[nom]
		if d["vers"] == "" or not zone_accessible(d["vers"]):
			continue
		var l := repere_porte(nom).affine_inverse() * Vector3(p.x, 0, p.z)
		if absf(l.x) < L_PORTE / 2 - 0.15 and absf(l.z) < E / 2 + 0.2:
			return true
	# Seuil de la grille, une fois ouverte.
	if zone_accessible("archives") and absf(p.z - GRILLE.z) < L_PORTE / 2 - 0.15 and absf(p.x - GRILLE.x) < E / 2 + 0.2:
		return true
	return false


## Un objet est-il encore dans l'aile (sinon il est rapporté à son point de récupération) ?
func dans_limites(p: Vector3) -> bool:
	if p.y < -0.3 or p.y > 3.2:
		return false
	var q := Vector2(p.x, p.z)
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E).has_point(q):
			return true
	return false


## État des éléments de l'aile pour la sauvegarde. Les étapes franchies sont des drapeaux
## (« aile_porte_laterale », « courant »...) ; ici, ce que les drapeaux ne disent pas :
## la position des molettes de la boîte et les prises du standard.
func etat_pieces() -> Dictionary:
	var d: Dictionary = enigmes.etat_pieces() if enigmes != null else {}
	if extras != null:
		d.merge(extras.etat_pieces())
	return d


static func pieces_valides(d) -> bool:
	return EnigmesAile.pieces_valides(d) and ExtrasAile.pieces_valides(d)


## Remet l'aile dans l'état de la partie relue.
func restaurer_etat() -> void:
	if Jeu.intro_terminee or Jeu.a("aile_porte_laterale"):
		signaler_porte_laterale(false)
	if Jeu.a("aile_porte_laterale"):
		ouvrir_porte_laterale(false)
	enigmes.restaurer_etat()
	extras.restaurer_etat()
	if Jeu.a("chapitre_3"):
		chapitre_fini = true
		Jeu.figer_bilan()
