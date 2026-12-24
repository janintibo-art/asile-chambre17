class_name SousSol
extends Node3D
## Chapitre 4 : le sous-sol, niveau -1 (v31 : les lieux ; v32 : les énigmes E25 à E32 et deux
## rencontres provisoires, dans sous_sol_enigmes.gd).
##
## Le joueur sort de l'ascenseur de service dans l'entrée, à l'ouest. Un couloir sûr part vers
## l'est ; il dessert la maintenance et la chaufferie au nord, la réserve et la salle des pompes
## au sud. La barrière de secteur (X = 16) ouvre sur le couloir du confinement : le confinement
## au nord (avec son refuge), le monte-charge au sud (avec son renfoncement protégé). Au bout,
## le sas du laboratoire (X = 22), fermé. La maintenance s'ouvre avec la clé K41, la barrière avec
## l'autorisation de secteur (E28), le sas avec l'autorisation L-04 (E32).
## Repère propre au sous-sol : X vers l'est, Z vers le sud, Y vers le haut, en mètres ;
## emprise 26 m × 13 m, plafond à 3 m, murs de 18 cm, portes de 1,20 m.
##
## Même contrat que Archives : destination_permise, dans_limites, dans_meuble_ferme,
## etat_pieces, pieces_valides, restaurer_etat, arreter_narration, franchir_seuil,
## signal fin_chapitre.

const E := 0.18
## Machines et matériel faits avec Blender (v59) : outils/modeles/sous_sol.py ; quelques
## accessoires viennent de l'aile (outils/modeles/interieur.py).
const MODELES := "res://modeles/sous_sol.glb"
const MODELES_INTERIEUR := "res://modeles/interieur.glb"
const H := 3.0
const H_PORTE := 2.15
const L_PORTE := 1.20
## Les modèles de porte et de cadre sont dessinés pour un passage de 1,10 m : on les élargit.
const L_MODELE := 1.10
## Départ : sur le palier de l'ascenseur, regard vers l'est (le couloir).
const DEPART := Vector3(2.0, 0.0, 6.0)
const CAP_DEPART := -PI / 2
const HAUT_PARLEUR := Vector3(2.0, 2.75, 4.4)
## Ascenseur de service, dans le mur ouest de l'entrée.
const ASCENSEUR := Vector3(0.0, 0.0, 6.0)
const ANNONCE := "Interphone : « Secteur de confinement. Personnel non autorisé… veuillez ne pas répondre aux voix provenant des cellules. »"
const RETOUR := "RETOUR PAR LE MENU\nCHAPITRE 3"
## Le refuge de contrôle, à l'intérieur du confinement (ouvert côté sud).
const REFUGE := Rect2(19.0, 0.5, 2.0, 1.5)
## Le renfoncement protégé du monte-charge, à droite en entrant (ouvert côté ouest).
const RENFONCEMENT := Rect2(20.5, 8.09, 1.41, 1.6)
## Règle unique de protection (v38, audit n°9 GA03) : on est protégé quand le corps (les pieds,
## pas la tête ni les mains) est sur le sol vert peint, c'est-à-dire dans le refuge ou le
## renfoncement, ou à moins de MARGE_OUVERTURE devant leur ouverture. La même règle décide des
## dégâts, des attaques, du changement de difficulté et des commandes (CALMER, contournement).
const MARGE_OUVERTURE := 0.35
## Points de reprise du sous-sol (v33), par identifiant : où l'on reprend une partie relue, et
## les étapes qui doivent être faites. Un point inconnu, pas encore débloqué ou encombré au
## moment de la reprise ramène à l'entrée. La position du joueur n'est jamais enregistrée.
##   s4_barriere : devant la barrière ouverte, avant la présence (couloir sûr) ;
##   s4_d41      : après la présence, avant le Gardien (couloir du confinement) ;
##   s4_gardien  : après le Gardien, devant le sas.
const ANCRES := {
	"sous_sol_entree": {"pos": Vector3(2.0, 0.0, 6.0), "cap": -PI / 2, "conditions": []},
	"s4_barriere": {"pos": Vector3(14.6, 0.0, 6.0), "cap": -PI / 2, "conditions": ["s4_confinement"]},
	"s4_d41": {"pos": Vector3(17.8, 0.0, 6.0), "cap": -PI / 2, "conditions": ["s4_d41_resolu"]},
	"s4_gardien": {"pos": Vector3(20.2, 0.0, 6.0), "cap": -PI / 2, "conditions": ["s4_g41_resolu"]},
}

## Intérieur de chaque lieu : rectangle (X, Z, largeur, profondeur), murs exclus.
const ZONES := {
	"entree": Rect2(0.09, 4.09, 3.82, 3.82),
	"couloir_sur": Rect2(4.09, 4.09, 11.82, 3.82),
	"couloir_confinement": Rect2(16.09, 4.09, 5.82, 3.82),
	"sas_labo": Rect2(22.09, 4.09, 3.82, 3.82),
	"maintenance": Rect2(4.09, 0.09, 5.82, 3.82),
	"chaufferie": Rect2(10.09, 0.09, 5.82, 3.82),
	"confinement": Rect2(16.09, 0.09, 5.82, 3.82),
	"reserve": Rect2(4.09, 8.09, 5.82, 4.82),
	"pompes": Rect2(10.09, 8.09, 5.82, 4.82),
	"monte_charge": Rect2(16.09, 8.09, 5.82, 4.82),
}
## Lieux sûrs (aucune rencontre n'y entrera, v32 et suivantes).
const ZONES_SURES := ["entree", "couloir_sur", "maintenance", "chaufferie", "reserve", "pompes"]
## Couche de rendu de chaque lieu : sa lumière n'éclaire que lui.
const COUCHES := {
	"entree": 4, "couloir_sur": 8, "couloir_confinement": 16, "sas_labo": 32, "maintenance": 64,
	"chaufferie": 128, "confinement": 256, "reserve": 512, "pompes": 1024, "monte_charge": 2048,
}
## Portes. angle 0 : s'ouvre vers le nord ; 180 : vers le sud ; -90 : vers l'est.
## « de » est le côté de la plaque. v32 : la maintenance, la barrière et le sas sont fermés au départ.
## charniere_ouest : le vantail se range à l'ouest (celui du monte-charge laisse libre le chemin
## du renfoncement protégé, à l'est de la porte).
const PORTES := {
	"secteur": {"de": "entree", "vers": "couloir_sur", "centre": Vector3(4.0, 0, 6.0), "angle": -90.0, "plaque": "SECTEUR TECHNIQUE", "etat": "ouverte"},
	"maintenance": {"de": "couloir_sur", "vers": "maintenance", "centre": Vector3(7.0, 0, 4.0), "angle": 0.0, "plaque": "MAINTENANCE", "etat": "verrouillee"},
	"chaufferie": {"de": "couloir_sur", "vers": "chaufferie", "centre": Vector3(13.0, 0, 4.0), "angle": 0.0, "plaque": "CHAUFFERIE", "etat": "ouverte"},
	"reserve": {"de": "couloir_sur", "vers": "reserve", "centre": Vector3(7.0, 0, 8.0), "angle": 180.0, "plaque": "RÉSERVE", "etat": "ouverte"},
	"pompes": {"de": "couloir_sur", "vers": "pompes", "centre": Vector3(13.0, 0, 8.0), "angle": 180.0, "plaque": "SALLE DES POMPES", "etat": "ouverte"},
	"barriere": {"de": "couloir_sur", "vers": "couloir_confinement", "centre": Vector3(16.0, 0, 6.0), "angle": -90.0, "plaque": "CONFINEMENT", "etat": "verrouillee"},
	"confinement": {"de": "couloir_confinement", "vers": "confinement", "centre": Vector3(19.0, 0, 4.0), "angle": 0.0, "plaque": "CONFINEMENT — CONTRÔLE", "etat": "ouverte"},
	"monte_charge": {"de": "couloir_confinement", "vers": "monte_charge", "centre": Vector3(19.0, 0, 8.0), "angle": 180.0, "plaque": "MONTE-CHARGE", "etat": "ouverte", "charniere_ouest": true},
	"sas": {"de": "couloir_confinement", "vers": "sas_labo", "centre": Vector3(22.0, 0, 6.0), "angle": -90.0, "plaque": "LABORATOIRE — SAS", "etat": "verrouillee"},
}
const ANGLE_OUVERT := 95.0
## Angle à partir duquel une porte qui s'ouvre laisse passer.
const ANGLE_PASSAGE := 80.0
const DUREE_PORTE := 2.0
## Ce que dit une porte fermée.
const MESSAGES_VERROU := {
	"maintenance": "Verrouillé. Une clé de service ouvre la maintenance.",
	"barriere": "La barrière du confinement attend une autorisation de secteur (pupitre de la chaufferie).",
	"sas": "Verrouillé. Le lecteur du sas attend l'autorisation L-04.",
}
const HAUT_PARLEUR_CONFINEMENT := Vector3(19.0, 2.75, 6.0)
const DUREE_ASCENSEUR := 1.6

@warning_ignore("unused_signal")
signal fin_chapitre

## Pose des modèles Blender (v59).
var decor: DecorGlb
var lampes: Dictionary = {}
var monde: StaticBody3D
var objets_noeud: Node3D
var lumieres: Node3D
var lots: Dictionary = {}
var vantaux: Dictionary = {}
var bloqueurs: Dictionary = {}
## Le sas du laboratoire est franchissable (sa porte est assez ouverte).
var passage_labo := false
## Les énigmes E25 à E32 (v32).
var enigmes: EnigmesSousSol
## Preuves P41–P44 et bêtises facultatives (v44, audit n°9 GA10).
var extras: ExtrasSousSol
## Le combat fictif (v34) : santé, dégâts, difficulté. Créé avant les énigmes.
var combat: CombatManager
## Tout ce qui est après la barrière, et le monte-charge seul : ils déclenchent les rencontres.
var zone_secteur: Area3D
var zone_monte_charge: Area3D
## Le refuge et le renfoncement (avec la marge des commandes), et tout le niveau : ils savent
## où est le corps du joueur (v33).
var zone_refuge: Area3D
var zone_renfoncement: Area3D
var zone_niveau: Area3D
var etiquette_chaufferie: Label3D
var etiquette_bypass: Label3D
var chapitre_fini := false
var _sol: ShaderMaterial
## Tout le sas : y entrer, porte ouverte, termine le chapitre.
var seuil_labo: Area3D
## Les deux battants de l'ascenseur (ils glissent vers le nord et vers le sud).
var battants: Array = []
var ascenseur_ouvert := false
var _tween_ascenseur: Tween
## Repères des meubles qui serviront aux énigmes (v32).
var tiroir_service := Vector3(3.2, 0, 4.45)
var banc := Vector3(6.4, 0, 0.55)
var mannequin := Vector3(8.7, 0, 2.3)
var pupitre_chaufferie := Vector3(14.6, 0, 0.5)
var pupitre_pompes := Vector3(13.0, 0, 12.55)
## Ambiance sonore par zone (v36).
var ambiance: AmbianceSousSol
## Ceinture du bâton O41 (v37).
var ceinture: Ceinture
var boitier_confinement := Vector3(16.12, 1.35, 2.6)
var pupitre_bypass := Vector3(21.55, 0, 8.85)
var lecteur_sas := Vector3(21.89, 1.3, 7.05)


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
	_entree()
	_couloir_sur()
	_couloir_confinement()
	_maintenance()
	_chaufferie()
	_confinement()
	_reserve()
	_pompes()
	_monte_charge()
	_sas_labo()
	_details()
	_seuil()
	_zones_rencontres()
	Charte.poser_repere(self, _lot("entree"), 4, Fab.t_pos(Vector3(3.91, 1.6, 7.2), Vector3(0, -90, 0)))
	_lumieres()
	combat = CombatManager.new(self)
	combat.name = "Combat"
	add_child(combat)
	enigmes = EnigmesSousSol.new(self)
	enigmes.name = "Enigmes"
	add_child(enigmes)
	enigmes.construire()
	extras = ExtrasSousSol.new(self)
	extras.name = "Extras"
	add_child(extras)
	extras.construire()
	# Ceinture du bâton (v37).
	ceinture = Ceinture.new()
	add_child(ceinture)
	for z in ZONES:
		(lots[z] as Fab.Lot).valider(self, "Decor_" + z, COUCHES[z])
	# Ambiance par zone (v36) : boucles par salle, pompes avec le courant, coups de tuyau espacés.
	ambiance = AmbianceSousSol.new()
	ambiance.fn_joueur = position_joueur
	add_child(ambiance)
	Sons.etouffer_couloir(false)
	Jeu.source_pieces = etat_pieces


# =========================================================================
# Sols, plafonds, murs
# =========================================================================

## Secteur dont un lieu porte les couleurs (v64). Le sas du laboratoire est celui du chapitre 5 : mêmes murs, même sol.
static func secteur_de(zone: String) -> int:
	return 5 if zone == "sas_labo" else 4


func _sols_et_plafonds() -> void:
	_sol = Charte.sol(4)
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		_dalle(r, COUCHES[z], _sol if secteur_de(z) == 4 else Charte.sol(secteur_de(z)))
		var c := r.get_center()
		(lots[z] as Fab.Lot).boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, H + 0.05, c.y)), Fab.m_plafond())
		Fab.collision(monde, Vector3(r.size.x, 0.1, r.size.y), Vector3(c.x, H + 0.05, c.y))
	# Un seul sol solide sous tout le niveau.
	Fab.collision(monde, Vector3(26.6, 0.1, 13.6), Vector3(13.0, -0.05, 6.5))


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


static func _trou(centre: float, largeur := L_PORTE) -> Array:
	return [centre - largeur / 2, centre + largeur / 2]


func _murs() -> void:
	var a := -E / 2
	# Mur nord du couloir (Z = 4) et mur sud (Z = 8), de l'entrée au sas.
	_mur_x(4.0, a, 4.0, [], "", "entree")
	_mur_x(4.0, 4.0, 10.0, [_trou(7.0)], "maintenance", "couloir_sur")
	_mur_x(4.0, 10.0, 16.0, [_trou(13.0)], "chaufferie", "couloir_sur")
	_mur_x(4.0, 16.0, 22.0, [_trou(19.0)], "confinement", "couloir_confinement")
	_mur_x(4.0, 22.0, 26.0 + E / 2, [], "", "sas_labo")
	_mur_x(8.0, a, 4.0, [], "entree", "")
	_mur_x(8.0, 4.0, 10.0, [_trou(7.0)], "couloir_sur", "reserve")
	_mur_x(8.0, 10.0, 16.0, [_trou(13.0)], "couloir_sur", "pompes")
	_mur_x(8.0, 16.0, 22.0, [_trou(19.0)], "couloir_confinement", "monte_charge")
	_mur_x(8.0, 22.0, 26.0 + E / 2, [], "sas_labo", "")
	# Ouest : l'ascenseur dans le mur de l'entrée ; est : le fond du sas.
	_mur_z(0.0, 4.0, 8.0, [_trou(6.0, 1.3)], "", "entree")
	_mur_z(26.0, 4.0, 8.0, [], "sas_labo", "")
	# Cloisons nord-sud, avec les portes de secteur sur Z = 6.
	_mur_z(4.0, a, 4.0, [], "", "maintenance")
	_mur_z(4.0, 4.0, 8.0, [_trou(6.0)], "entree", "couloir_sur")
	_mur_z(4.0, 8.0, 13.0 + E / 2, [], "", "reserve")
	_mur_z(10.0, 0.0, 4.0, [], "maintenance", "chaufferie")
	_mur_z(10.0, 8.0, 13.0, [], "reserve", "pompes")
	_mur_z(16.0, 0.0, 4.0, [], "chaufferie", "confinement")
	_mur_z(16.0, 4.0, 8.0, [_trou(6.0)], "couloir_sur", "couloir_confinement")
	_mur_z(16.0, 8.0, 13.0, [], "pompes", "monte_charge")
	_mur_z(22.0, a, 4.0, [], "confinement", "")
	_mur_z(22.0, 4.0, 8.0, [_trou(6.0)], "couloir_confinement", "sas_labo")
	_mur_z(22.0, 8.0, 13.0 + E / 2, [], "monte_charge", "")
	# Murs du fond, au nord et au sud.
	_mur_x(0.0, 4.0, 10.0, [], "", "maintenance")
	_mur_x(0.0, 10.0, 16.0, [], "", "chaufferie")
	_mur_x(0.0, 16.0, 22.0, [], "", "confinement")
	_mur_x(13.0, 4.0, 10.0, [], "reserve", "")
	_mur_x(13.0, 10.0, 16.0, [], "pompes", "")
	_mur_x(13.0, 16.0, 22.0, [], "monte_charge", "")
	# Seuils : le sol continue sous chaque porte.
	for nom in PORTES:
		var p: Dictionary = PORTES[nom]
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

## Repère d'une porte : origine au centre du passage, au sol ; -Z local = côté où elle s'ouvre.
static func repere_porte(nom: String) -> Transform3D:
	var p: Dictionary = PORTES[nom]
	return Fab.t_pos(p["centre"], Vector3(0, float(p["angle"]), 0))


## Les modèles (1,10 m) élargis au passage de 1,20 m, autour du centre de la porte.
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
	# Charnière de l'autre côté : le vantail est le même modèle, vu en miroir.
	var s := -1.0 if p.get("charniere_ouest", false) else 1.0
	v.transform = repere * Fab.t_pos(Vector3(-s * L_PORTE / 2, 0, -0.12), Vector3(0, s * ANGLE_OUVERT if etat == "ouverte" else 0.0, 0))
	add_child(v)
	var maillage := Fab.instance_modele(v, "Porte")
	maillage.layers = couches
	maillage.scale.x = s * L_PORTE / L_MODELE
	if etat == "ouverte":
		v.forme_boite(Vector3(L_PORTE, 2.14, 0.05), Vector3(s * L_PORTE / 2, 1.07, 0))
	else:
		v.forme_boite(Vector3(L_PORTE, 2.14, 0.27), Vector3(s * L_PORTE / 2, 1.07, 0.11))
	vantaux[nom] = v
	# Le joueur ne heurte jamais un vantail : c'est ce bloc invisible qui ferme le passage.
	var bloc := Fab.collision(monde, Vector3(L_PORTE, H_PORTE, E), p["centre"] + Vector3(0, H_PORTE / 2, 0), Vector3(0, float(p["angle"]), 0))
	bloc.disabled = etat == "ouverte"
	bloqueurs[nom] = bloc
	# Plaque au-dessus de la porte, côté « de ».
	_lot(p["de"]).boite(Vector3(0.95, 0.15, 0.012), repere * Fab.t_pos(Vector3(0, 2.45, E / 2 + 0.006)), Fab.simple("plaque_sous_sol", Color("#c9b98a"), 0.7))
	var plaque := Fab.texte(self, p["plaque"], Vector3.ZERO, 52, 0.0011, Vector3.ZERO, Color("#22241f"))
	plaque.transform = repere * Fab.t_pos(Vector3(0, 2.45, E / 2 + 0.014))
	plaque.name = "Plaque_" + nom
	if etat == "ouverte":
		v.fn_invite = func(_t): return "Porte"
	else:
		v.fn_invite = func(_t): return "Porte" if porte_ouverte(nom) else "Porte verrouillée"
		v.sur_activer = func(_t):
			if porte_ouverte(nom) or _en_ouverture.has(nom):
				return
			Sons.jouer("sfx_verrou", v.global_position, -8.0, 1.2)
			Jeu.dire(MESSAGES_VERROU.get(nom, "Verrouillé."), 3.5)


var _en_ouverture := {}


## Ouvre une porte fermée et la laisse ouverte. Le passage ne se libère que lorsque le vantail
## est assez ouvert : ni arrivée derrière, ni traversée pendant le mouvement.
func ouvrir_porte(nom: String, avec_animation: bool) -> void:
	if porte_ouverte(nom) or _en_ouverture.has(nom):
		return
	var p: Dictionary = PORTES[nom]
	var v: Bouton = vantaux[nom]
	var s := -1.0 if p.get("charniere_ouest", false) else 1.0
	var ferme := repere_porte(nom) * Fab.t_pos(Vector3(-s * L_PORTE / 2, 0, -0.12))
	var bloc: CollisionShape3D = bloqueurs[nom]
	if not avec_animation:
		v.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, s * ANGLE_OUVERT, 0))
		_liberer(nom, bloc, true)
		return
	_en_ouverture[nom] = true
	Sons.jouer("sfx_porte", (p["centre"] as Vector3) + Vector3(0, 1.0, 0), 2.0)
	create_tween().tween_method(func(a: float):
		v.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, s * a, 0))
		if a >= ANGLE_PASSAGE and _en_ouverture.has(nom):
			_en_ouverture.erase(nom)
			_liberer(nom, bloc, false), 0.0, ANGLE_OUVERT, DUREE_PORTE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _liberer(nom: String, bloc: CollisionShape3D, tout_de_suite: bool) -> void:
	_en_ouverture.erase(nom)
	if tout_de_suite:
		bloc.disabled = true
	else:
		bloc.set_deferred("disabled", true)
	_ouvertes[nom] = true
	if nom == "sas":
		passage_labo = true


var _ouvertes := {}


# =========================================================================
# Décor de chaque lieu (v31 : meubles en place, sans les énigmes)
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


## Conduite horizontale le long de X ou de Z (décor, hors de portée).
func _conduite(zone: String, debut: Vector3, longueur: float, le_long_de_z: bool, rayon := 0.06, couleur := Color("#5d6a62")) -> void:
	var rot := Vector3(90, 0, 0) if le_long_de_z else Vector3(0, 0, 90)
	var centre := debut + (Vector3(0, 0, longueur / 2) if le_long_de_z else Vector3(longueur / 2, 0, 0))
	_lot(zone).cylindre(rayon, longueur, Fab.t_pos(centre, rot), Fab.simple("conduite_" + couleur.to_html(false), couleur, 0.55, 0.4), 10)
	# Colliers tous les 1,5 m.
	var n := int(longueur / 1.5)
	for i in n + 1:
		var d := minf(i * 1.5 + 0.2, longueur - 0.1)
		var p := debut + (Vector3(0, 0, d) if le_long_de_z else Vector3(d, 0, 0))
		_lot(zone).boite(Vector3(0.03, rayon * 2.6, rayon * 2.6) if not le_long_de_z else Vector3(rayon * 2.6, rayon * 2.6, 0.03), Fab.t_pos(p), Fab.m_metal_brut())


## Bandes de sécurité jaunes et noires, posées au sol.
func _bandes(zone: String, centre: Vector3, longueur: float, le_long_de_z: bool) -> void:
	var n := int(longueur / 0.3)
	for i in n:
		var d := -longueur / 2 + 0.15 + i * 0.3
		var p := centre + (Vector3(0, 0.003, d) if le_long_de_z else Vector3(d, 0.003, 0))
		var c := Color("#b59a3a") if i % 2 == 0 else Color("#1d1d1b")
		_lot(zone).boite(Vector3(0.12, 0.004, 0.3) if le_long_de_z else Vector3(0.3, 0.004, 0.12), Fab.t_pos(p), Fab.simple("bande_%s" % c.to_html(false), c, 0.8))


## Pupitre incliné (commande fictive) : un socle, un plateau, un écran éteint ou une étiquette.
func _pupitre(zone: String, pos: Vector3, angle: float, etiquette: String) -> Label3D:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0))
	var metal := Fab.simple("pupitre_gris", Color("#7b8077"), 0.6, 0.3)
	if decor.poser(zone, "Pupitre", t) == null:
		_lot(zone).boite(Vector3(0.9, 0.9, 0.5), t * Fab.t_pos(Vector3(0, 0.45, 0)), metal)
		_lot(zone).boite(Vector3(0.9, 0.04, 0.55), t * Fab.t_pos(Vector3(0, 0.96, 0.03), Vector3(20, 0, 0)), Fab.simple("pupitre_plateau", Color("#3f4541"), 0.7))
	Fab.collision(monde, Vector3(0.9, 1.0, 0.55), pos + Vector3(0, 0.5, 0), Vector3(0, angle, 0))
	var l := _ecrit(etiquette, Vector3.ZERO, Vector3.ZERO, 36, 0.001, Color("#e9e2cf"))
	l.transform = t * Fab.t_pos(Vector3(0, 0.99, 0.06), Vector3(-70, 0, 0))
	return l


## Étagère métallique chargée de caisses (décor, rien à prendre).
func _etagere(zone: String, centre: Vector3, longueur: float, le_long_de_z: bool) -> void:
	var metal := Fab.m_metal_vert()
	var p := 0.5
	var taille := Vector3(p, 2.1, longueur) if le_long_de_z else Vector3(longueur, 2.1, p)
	Fab.collision(monde, taille, centre + Vector3(0, 1.05, 0))
	# Modèle Blender, l'avant tourné vers le milieu du lieu (même encombrement que les boîtes).
	var milieu: Vector2 = (ZONES[zone] as Rect2).get_center()
	var angle := (90.0 if centre.x < milieu.x else -90.0) if le_long_de_z else (0.0 if centre.z < milieu.y else 180.0)
	if decor.poser(zone, "Etagere%03d" % roundi(longueur * 100), Fab.t_pos(centre, Vector3(0, angle, 0))) != null:
		return
	var couleurs := [Color("#7a6a4e"), Color("#5f6b63"), Color("#8a7f62"), Color("#6b5d4a")]
	for i in 4:
		var y := 0.1 + i * 0.62
		_lot(zone).boite(Vector3(p, 0.03, longueur) if le_long_de_z else Vector3(longueur, 0.03, p), Fab.t_pos(centre + Vector3(0, y, 0)), metal)
		if i == 3:
			continue
		var n := int(longueur / 0.55)
		for k in n:
			if (k * 5 + i * 3) % 4 == 0:
				continue
			var d := -longueur / 2 + 0.3 + k * 0.55
			var h := 0.3 + 0.08 * ((k + i) % 3)
			var c: Color = couleurs[(k + i) % couleurs.size()]
			var caisse := Vector3(p - 0.08, h, 0.45) if le_long_de_z else Vector3(0.45, h, p - 0.08)
			var ou := centre + (Vector3(0, y + 0.015 + h / 2, d) if le_long_de_z else Vector3(d, y + 0.015 + h / 2, 0))
			_lot(zone).boite(caisse, Fab.t_pos(ou), Fab.simple("caisse_%s" % c.to_html(false), c, 0.9))
	for s in [-1.0, 1.0]:
		var montant := centre + (Vector3(0, 1.05, s * (longueur / 2 - 0.02)) if le_long_de_z else Vector3(s * (longueur / 2 - 0.02), 1.05, 0))
		_lot(zone).boite(Vector3(p, 2.1, 0.04) if le_long_de_z else Vector3(0.04, 2.1, p), Fab.t_pos(montant), metal)


func _entree() -> void:
	var z := "entree"
	var metal := Fab.m_metal_brut()
	# Ascenseur de service : cabine sombre derrière deux battants qui glissent.
	var cabine := Fab.simple("cabine", Color("#3a3d39"), 0.7, 0.3)
	_lot(z).boite(Vector3(0.05, 2.3, 1.4), Fab.t_pos(Vector3(-1.4, 1.15, 6.0)), cabine)
	_lot(z).boite(Vector3(1.4, 2.3, 0.05), Fab.t_pos(Vector3(-0.7, 1.15, 5.3)), cabine)
	_lot(z).boite(Vector3(1.4, 2.3, 0.05), Fab.t_pos(Vector3(-0.7, 1.15, 6.7)), cabine)
	_lot(z).boite(Vector3(1.4, 0.05, 1.4), Fab.t_pos(Vector3(-0.7, 2.3, 6.0)), cabine)
	_lot(z).boite(Vector3(1.4, 0.02, 1.4), Fab.t_pos(Vector3(-0.7, 0.01, 6.0)), Fab.simple("cabine_sol", Color("#262824"), 0.9))
	for k in 2:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.04, H_PORTE, 0.65)
		b.mesh = bm
		b.material_override = Fab.simple("battant_ascenseur", Color("#8d918a"), 0.4, 0.6)
		b.layers = COUCHES[z]
		b.name = "Battant_%d" % k
		add_child(b)
		battants.append(b)
	regler_ascenseur(false, false)
	# On ne repasse pas dans la cabine : le retour se fait par le menu.
	bloqueurs["ascenseur"] = Fab.collision(monde, Vector3(E, H_PORTE, 1.3), Vector3(0.0, H_PORTE / 2, 6.0))
	_lot(z).boite(Vector3(0.03, 0.2, 1.5), Fab.t_pos(Vector3(0.1, H_PORTE + 0.1, 6.0)), metal)
	for dz in [-0.7, 0.7]:
		_lot(z).boite(Vector3(0.04, H_PORTE + 0.2, 0.1), Fab.t_pos(Vector3(0.1, (H_PORTE + 0.2) / 2, 6.0 + dz)), metal)
	# Une veilleuse dans la cabine : on voit qu'elle est vide quand les portes sont ouvertes.
	_lampe(z, Vector3(-0.7, 2.1, 6.0), Color("#c9c2a0"), 0.35, 2.0)
	_lot(z).boite(Vector3(0.03, 0.18, 0.12), Fab.t_pos(Vector3(0.11, 1.2, 4.95)), Fab.simple("boutons_ascenseur", Color("#b9b29b"), 0.6))
	_ecrit("-1", Vector3(0.122, 1.24, 4.95), Vector3(0, 90, 0), 40, 0.001, Color("#b8403a")).name = "Etage"
	_lot(z).boite(Vector3(0.012, 0.3, 0.9), Fab.t_pos(Vector3(0.096, 2.6, 6.0)), Fab.simple("ecriteau", Color("#d8d2bf"), 0.8))
	_ecrit(RETOUR, Vector3(0.105, 2.6, 6.0), Vector3(0, 90, 0), 40, 0.0014, Color("#8d2f28")).name = "EcriteauRetour"
	var retour := Bouton.new()
	retour.name = "AscenseurRetour"
	retour.nom = "Ascenseur"
	retour.position = Vector3(0.12, H_PORTE / 2, 6.0)
	add_child(retour)
	retour.forme_boite(Vector3(0.12, H_PORTE, 1.3))
	retour.fn_invite = func(_t): return "Remonter aux archives"
	retour.sur_activer = func(_t): Jeu.dire("Pour remonter aux archives : menu, onglet « Partie ».", 4.0)
	# Interphone (V41) et panneau du niveau.
	_lot(z).boite(Vector3(0.2, 0.28, 0.06), Fab.t_pos(Vector3(1.2, 1.5, 4.12)), Fab.simple("interphone", Color("#9a9585"), 0.6))
	_lot(z).boite(Vector3(0.12, 0.08, 0.01), Fab.t_pos(Vector3(1.2, 1.56, 4.155)), Fab.m_noir())
	_ecrit("NIVEAU -1\nSECTEUR DE CONFINEMENT", Vector3(2.0, 2.3, 4.1), Vector3.ZERO, 64, 0.0016, Color("#2a2c27"))
	# Tiroir de service bas, contre le mur nord (E25 en v32).
	_bloc(z, Vector3(0.9, 0.8, 0.5), tiroir_service + Vector3(0, 0.4, 0), Fab.m_metal_vert())
	# (La façade du tiroir et sa poignée sont celles du tiroir mobile, dans sous_sol_enigmes.gd.)
	_ecrit("SERVICE", tiroir_service + Vector3(0, 0.45, 0.256), Vector3.ZERO, 30, 0.0009)
	# Banc d'attente et ligne au sol vers le couloir.
	_bloc_modele(z, Vector3(1.2, 0.45, 0.4), Vector3(2.2, 0.225, 7.7), Fab.m_bois(), "BancAttente", Fab.t_pos(Vector3(2.2, 0, 7.7)))
	_lot(z).boite(Vector3(2.6, 0.004, 0.08), Fab.t_pos(Vector3(2.7, 0.003, 6.6)), Fab.simple("ligne_verte", Color("#6f8f6a"), 0.8))


func _couloir_sur() -> void:
	var z := "couloir_sur"
	_conduite(z, Vector3(4.1, H - 0.25, 4.35), 11.8, false, 0.08, Color("#5d6a62"))
	_conduite(z, Vector3(4.1, H - 0.45, 4.3), 11.8, false, 0.04, Color("#7a5a3a"))
	_conduite(z, Vector3(4.1, H - 0.2, 7.65), 11.8, false, 0.06, Color("#6a6f74"))
	# Ligne verte au sol : la zone sûre.
	_lot(z).boite(Vector3(11.8, 0.004, 0.08), Fab.t_pos(Vector3(10.0, 0.003, 6.6)), Fab.simple("ligne_verte", Color("#6f8f6a"), 0.8))
	# Panneaux de direction suspendus.
	for d in [[6.0, "← MAINTENANCE   RÉSERVE →"], [12.0, "← CHAUFFERIE   POMPES →"]]:
		_lot(z).boite(Vector3(0.02, 0.26, 1.6), Fab.t_pos(Vector3(d[0], 2.55, 6.0)), Fab.simple("panneau_vert", Color("#2f4a3e"), 0.8))
		_ecrit(d[1], Vector3(d[0] - 0.011, 2.55, 6.0), Vector3(0, -90, 0), 60, 0.0012, Color("#d8d2bf"))
	# Avant la barrière : bandes et panneau.
	_bandes(z, Vector3(15.5, 0, 6.0), 1.8, true)
	_ecrit("ZONE SÛRE\njusqu'ici", Vector3(15.88, 1.6, 4.9), Vector3(0, -90, 0), 36, 0.001, Color("#2f5a3a"))
	# Un chariot de maintenance et un extincteur.
	_bloc_modele(z, Vector3(0.8, 0.85, 0.45), Vector3(10.0, 0.425, 7.6), Fab.m_metal_brut(), "Servante", Fab.t_pos(Vector3(10.0, 0, 7.6), Vector3(0, 180, 0)))
	if decor.poser(z, "Extincteur", Fab.t_pos(Vector3(9.0, 0, 4.25))) == null:
		_lot(z).cylindre(0.08, 0.5, Fab.t_pos(Vector3(9.0, 0.25, 4.25)), Fab.simple("extincteur", Color("#a2322a"), 0.5), 12)


func _couloir_confinement() -> void:
	var z := "couloir_confinement"
	_conduite(z, Vector3(16.1, H - 0.25, 4.35), 5.8, false, 0.08, Color("#5d6a62"))
	_conduite(z, Vector3(16.1, H - 0.3, 7.6), 5.8, false, 0.1, Color("#6a6f74"))
	_bandes(z, Vector3(16.5, 0, 6.0), 1.8, true)
	_bandes(z, Vector3(21.5, 0, 6.0), 1.8, true)
	_ecrit("PERSONNEL AUTORISÉ\nUNIQUEMENT", Vector3(16.12, 1.7, 7.2), Vector3(0, 90, 0), 36, 0.001, Color("#8d2f28"))
	# Lecteur du sas, à gauche de la porte (E32 en v32).
	_lot(z).boite(Vector3(0.04, 0.2, 0.14), Fab.t_pos(lecteur_sas), Fab.simple("lecteur_sas", Color("#3b3f3c"), 0.5))
	# Le lecteur lui-même (qui reçoit l'autorisation) est fabriqué avec les énigmes (E32).
	_ecrit("AUTORISATION L-04", lecteur_sas + Vector3(-0.025, -0.16, 0), Vector3(0, -90, 0), 24, 0.0008, Color("#2a2c27"))


func _maintenance() -> void:
	var z := "maintenance"
	# Banc de maintenance contre le mur nord, avec un panneau d'outils (O41 en v32).
	_bloc(z, Vector3(2.4, 0.9, 0.7), banc + Vector3(0, 0.45, 0), Fab.m_bois())
	if decor.poser(z, "PanneauOutils", Fab.t_pos(banc + Vector3(0, 1.6, -0.34))) == null:
		_lot(z).boite(Vector3(2.4, 1.0, 0.03), Fab.t_pos(banc + Vector3(0, 1.6, -0.34)), Fab.simple("panneau_outils", Color("#7b6d50"), 0.9))
		for i in 7:
			_lot(z).boite(Vector3(0.05, 0.3, 0.02), Fab.t_pos(banc + Vector3(-1.0 + i * 0.33, 1.6, -0.31), Vector3(0, 0, 15 * (i % 3 - 1))), Fab.m_metal_brut())
	_ecrit("N41 — Les outils de service sont rangés dans le banc de maintenance.\nZone d'entraînement autorisée.", banc + Vector3(0, 2.3, -0.32), Vector3.ZERO, 34, 0.001)
	# Mannequin d'entraînement : un buste sans visage sur un pied lesté.
	var toile := Fab.simple("mannequin", Color("#a69a7c"), 0.9)
	if decor.poser(z, "Mannequin", Fab.t_pos(mannequin, Vector3(0, 200, 0))) == null:
		_lot(z).cylindre(0.25, 0.08, Fab.t_pos(mannequin + Vector3(0, 0.04, 0)), Fab.m_metal_brut(), 16)
		_lot(z).cylindre(0.03, 0.9, Fab.t_pos(mannequin + Vector3(0, 0.5, 0)), Fab.m_metal_brut(), 8)
		_lot(z).cylindre(0.2, 0.7, Fab.t_pos(mannequin + Vector3(0, 1.3, 0)), toile, 14)
		_lot(z).cylindre(0.11, 0.24, Fab.t_pos(mannequin + Vector3(0, 1.8, 0)), toile, 12)
	Fab.collision(monde, Vector3(0.45, 1.95, 0.45), mannequin + Vector3(0, 0.975, 0))
	_bandes(z, mannequin + Vector3(0, 0, 0.9), 1.2, false)
	# Armoire et conduites.
	_bloc_modele(z, Vector3(0.5, 1.9, 0.9), Vector3(4.4, 0.95, 2.4), Fab.m_metal_vert(), "ArmoireMetal", Fab.t_pos(Vector3(4.4, 0, 2.4), Vector3(0, 90, 0)))
	_conduite(z, Vector3(4.1, H - 0.3, 0.3), 5.8, false, 0.07)


func _chaufferie() -> void:
	var z := "chaufferie"
	var metal := Fab.m_metal_brut()
	# Chaudière : grand cylindre debout, avec ses tuyaux vers le plafond.
	var corps := Fab.simple("chaudiere", Color("#6f4a3a"), 0.6, 0.3)
	Fab.collision(monde, Vector3(1.5, 2.2, 1.5), Vector3(11.5, 1.1, 1.3))
	# Les trois départs et leurs vannes dépassent vers l'avant à hauteur de buste (v62).
	Fab.collision(monde, Vector3(0.28, 1.1, 0.52), Vector3(11.9, 1.45, 2.3))
	if decor.poser(z, "Chaudiere", Fab.t_pos(Vector3(11.5, 0, 1.3))) == null:
		_lot(z).cylindre(0.75, 2.2, Fab.t_pos(Vector3(11.5, 1.1, 1.3)), corps, 20)
		_lot(z).cylindre(0.12, 0.8, Fab.t_pos(Vector3(11.5, 2.6, 1.3)), metal, 10)
		for i in 3:
			_lot(z).cylindre(0.09, 0.9, Fab.t_pos(Vector3(11.5, 1.0 + i * 0.4, 2.1), Vector3(90, 0, 0)), metal, 10)
	# Jauges au mur.
	for i in 3:
		var p := Vector3(12.9 + i * 0.45, 1.6, 0.11)
		_lot(z).cylindre(0.11, 0.04, Fab.t_pos(p, Vector3(90, 0, 0)), metal, 16)
		_lot(z).cylindre(0.09, 0.01, Fab.t_pos(p + Vector3(0, 0, 0.025), Vector3(90, 0, 0)), Fab.simple("cadran", Color("#e0d9c4"), 0.6), 16)
	# Pupitre de simulation (E28) : hors tension tant que le courant n'est pas revenu.
	etiquette_chaufferie = _pupitre(z, pupitre_chaufferie, 0.0, "PUPITRE DE SIMULATION\nHORS TENSION")
	_conduite(z, Vector3(10.1, H - 0.3, 3.6), 5.8, false, 0.1, Color("#7a5a3a"))


func _confinement() -> void:
	var z := "confinement"
	var metal := Fab.m_metal_brut()
	# Vitre d'une cellule, au nord-ouest : sombre, rien derrière (pas de rencontre en v31).
	var verre := StandardMaterial3D.new()
	verre.albedo_color = Color(0.2, 0.26, 0.3, 0.55)
	verre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	verre.roughness = 0.1
	var vitre := Fab.boite(self, Vector3(1.6, 1.0, 0.02), Vector3(17.6, 1.5, 0.1), verre)
	vitre.layers = COUCHES[z]
	vitre.name = "VitreCellule"
	_lot(z).boite(Vector3(1.6, 1.0, 0.01), Fab.t_pos(Vector3(17.6, 1.5, 0.095)), Fab.m_noir())
	_lot(z).boite(Vector3(1.7, 0.06, 0.06), Fab.t_pos(Vector3(17.6, 2.03, 0.12)), metal)
	_lot(z).boite(Vector3(1.7, 0.06, 0.06), Fab.t_pos(Vector3(17.6, 0.97, 0.12)), metal)
	_ecrit("CELLULE 4", Vector3(17.6, 2.25, 0.1), Vector3.ZERO, 36, 0.001, Color("#e9e2cf"))
	# Refuge de contrôle : deux joues, un toit, ouvert au sud ; la commande est à portée assise.
	var paroi := Fab.simple("refuge_paroi", Color("#3e5a4c"), 0.7, 0.2)
	for x in [REFUGE.position.x, REFUGE.end.x]:
		_bloc(z, Vector3(0.08, 2.2, REFUGE.size.y + 0.4), Vector3(x, 1.1, (REFUGE.position.y + REFUGE.end.y) / 2 - 0.2), paroi)
	_lot(z).boite(Vector3(REFUGE.size.x + 0.08, 0.06, REFUGE.size.y + 0.4), Fab.t_pos(Vector3(REFUGE.get_center().x, 2.23, (REFUGE.position.y + REFUGE.end.y) / 2 - 0.2)), paroi)
	# Sol vert : exactement la surface où l'on est protégé (v38), bande devant l'ouverture comprise.
	var sol_r := abri("refuge")
	_lot(z).boite(Vector3(sol_r.size.x - 0.1, 0.004, sol_r.size.y), Fab.t_pos(Vector3(sol_r.get_center().x, 0.003, sol_r.get_center().y)), Fab.simple("refuge_sol", Color("#5f7f62"), 0.8))
	_lot(z).boite(Vector3(sol_r.size.x - 0.1, 0.006, 0.05), Fab.t_pos(Vector3(sol_r.get_center().x, 0.004, sol_r.end.y - 0.025)), Fab.simple("ligne_abri", Color("#cfe6c4"), 0.6))
	_lot(z).boite(Vector3(1.2, 0.18, 0.02), Fab.t_pos(Vector3(REFUGE.get_center().x, 2.4, REFUGE.end.y + 0.02)), Fab.simple("plaque_verte", Color("#2f5a3a"), 0.7))
	_ecrit("REFUGE DE CONTRÔLE", Vector3(REFUGE.get_center().x, 2.4, REFUGE.end.y + 0.032), Vector3.ZERO, 40, 0.0011, Color("#e9e2cf"))
	var console := Vector3(REFUGE.get_center().x, 0, REFUGE.position.y - 0.15)
	_bloc(z, Vector3(0.9, 0.72, 0.4), console + Vector3(0, 0.36, 0), Fab.simple("pupitre_gris", Color("#7b8077"), 0.6, 0.3))
	_lot(z).boite(Vector3(0.5, 0.3, 0.03), Fab.t_pos(console + Vector3(0, 0.95, -0.12), Vector3(-15, 0, 0)), Fab.emissif("ecran_eteint", Color("#0e1a16"), 0.3))
	_ecrit("HORS SERVICE", console + Vector3(0, 0.95, -0.1), Vector3(-15, 0, 0), 26, 0.0009, Color("#7fe0a0"))
	# Boîtier de contrôle au mur ouest (E30 en v32) : fermé.
	_lot(z).boite(Vector3(0.12, 0.5, 0.4), Fab.t_pos(boitier_confinement + Vector3(0.06, 0, 0)), Fab.m_metal_vert())
	_ecrit("BOÎTIER DE CONTRÔLE", boitier_confinement + Vector3(0.125, 0.33, 0), Vector3(0, 90, 0), 24, 0.0008, Color("#e9e2cf"))
	_bandes(z, Vector3(19.0, 0, 3.4), 1.8, false)


func _reserve() -> void:
	var z := "reserve"
	_etagere(z, Vector3(7.0, 0, 12.6), 5.4, false)
	_etagere(z, Vector3(4.45, 0, 10.0), 2.6, true)
	_etagere(z, Vector3(9.55, 0, 10.4), 3.2, true)
	# Caisses posées au sol.
	if decor.poser(z, "CaissesReserve", Fab.t_pos(Vector3(6.0, 0, 9.4))) != null:
		Fab.collision(monde, Vector3(0.6, 0.5, 0.6), Vector3(6.0, 0.25, 9.4), Vector3(0, 12, 0))
		Fab.collision(monde, Vector3(0.5, 0.4, 0.5), Vector3(6.1, 0.7, 9.4), Vector3(0, -8, 0))
	else:
		_bloc(z, Vector3(0.6, 0.5, 0.6), Vector3(6.0, 0.25, 9.4), Fab.simple("caisse_7a6a4e", Color("#7a6a4e"), 0.9), 12.0)
		_bloc(z, Vector3(0.5, 0.4, 0.5), Vector3(6.1, 0.7, 9.4), Fab.simple("caisse_8a7f62", Color("#8a7f62"), 0.9), -8.0)


func _pompes() -> void:
	var z := "pompes"
	var metal := Fab.m_metal_brut()
	var peinture := Fab.simple("pompe", Color("#3f5f74"), 0.5, 0.4)
	# Deux pompes couchées sur leur socle, de part et d'autre de la salle.
	for x in [11.2, 14.8]:
		if not _bloc_modele(z, Vector3(0.9, 0.3, 1.6), Vector3(x, 0.15, 10.2), Fab.simple("socle_beton", Color("#8a8780"), 0.95), "Pompe", Fab.t_pos(Vector3(x, 0, 10.2), Vector3(0, 0.0 if x < 13.0 else 180.0, 0))):
			_lot(z).cylindre(0.35, 1.3, Fab.t_pos(Vector3(x, 0.7, 10.2), Vector3(90, 0, 0)), peinture, 16)
			_lot(z).cylindre(0.1, 2.3, Fab.t_pos(Vector3(x, 1.85, 10.2)), metal, 10)
		Fab.collision(monde, Vector3(0.75, 0.75, 1.35), Vector3(x, 0.68, 10.2))
	_conduite(z, Vector3(10.1, H - 0.3, 10.2), 5.8, false, 0.12, Color("#3f5f74"))
	# Pupitre à deux logements (E27 en v32), contre le mur sud.
	_pupitre(z, pupitre_pompes, 180.0, "POMPES — SECTEUR\nMODULES AU MUR")
	# Une flaque sous la pompe de gauche (le robinet goutte).
	_lot(z).cylindre(0.4, 0.004, Fab.t_pos(Vector3(11.3, 0.003, 11.3)), Fab.simple("flaque", Color(0.15, 0.17, 0.18), 0.05, 0.0), 16)


func _monte_charge() -> void:
	var z := "monte_charge"
	var metal := Fab.m_metal_brut()
	# Cage du monte-charge contre le mur sud : grille repliée, bandes jaunes.
	var cage := Fab.simple("cage_jaune", Color("#a8964e"), 0.6, 0.3)
	_lot(z).boite(Vector3(3.0, 0.08, 0.08), Fab.t_pos(Vector3(18.5, 2.6, 12.4)), cage)
	for i in 13:
		_lot(z).cylindre(0.012, 2.5, Fab.t_pos(Vector3(17.05 + i * 0.24, 1.3, 12.4)), metal, 6)
	Fab.collision(monde, Vector3(3.0, 2.6, 0.1), Vector3(18.5, 1.3, 12.4))
	_lot(z).boite(Vector3(3.0, 0.02, 0.45), Fab.t_pos(Vector3(18.5, 0.01, 12.68)), Fab.simple("plateau_cage", Color("#3a3d39"), 0.8))
	_bandes(z, Vector3(18.5, 0, 12.0), 3.0, false)
	_ecrit("MONTE-CHARGE — CHARGE MAX. 2000 kg", Vector3(18.5, 2.8, 12.35), Vector3(0, 180, 0), 36, 0.001, Color("#2a2c27"))
	# Renfoncement protégé (E31 en v33) : une cloison basse, un panneau, un pupitre.
	var paroi := Fab.simple("refuge_paroi", Color("#3e5a4c"), 0.7, 0.2)
	_bloc(z, Vector3(RENFONCEMENT.size.x, 2.2, 0.1), Vector3(RENFONCEMENT.get_center().x, 1.1, RENFONCEMENT.end.y), paroi)
	_ecrit("ZONE PROTÉGÉE", Vector3(RENFONCEMENT.position.x + 0.3, 2.0, RENFONCEMENT.end.y - 0.06), Vector3(0, 180, 0), 32, 0.001, Color("#e9e2cf"))
	etiquette_bypass = _pupitre(z, pupitre_bypass, -90.0, "CONTOURNEMENT\nHORS SERVICE")
	var sol_f := abri("renfoncement")
	_lot(z).boite(Vector3(sol_f.size.x - 0.1, 0.004, sol_f.size.y - 0.1), Fab.t_pos(Vector3(sol_f.get_center().x + 0.05, 0.003, sol_f.get_center().y)), Fab.simple("refuge_sol", Color("#5f7f62"), 0.8))
	_lot(z).boite(Vector3(0.05, 0.006, sol_f.size.y - 0.1), Fab.t_pos(Vector3(sol_f.position.x + 0.025, 0.004, sol_f.get_center().y)), Fab.simple("ligne_abri", Color("#cfe6c4"), 0.6))


func _sas_labo() -> void:
	var z := "sas_labo"
	# Au fond : la porte blindée du laboratoire L-04, fermée.
	var r := Fab.t_pos(Vector3(26.0, 0, 6.0), Vector3(0, 90, 0))
	_lot(z).boite(Vector3(1.6, 2.4, 0.12), r * Fab.t_pos(Vector3(0, 1.2, 0.1)), Fab.simple("porte_blindee", Color("#6b716b"), 0.4, 0.6))
	_lot(z).boite(Vector3(0.02, 2.3, 0.13), r * Fab.t_pos(Vector3(0, 1.2, 0.105)), Fab.m_noir())
	_ecrit("LABORATOIRE L-04", Vector3(25.9 - 0.08, 2.6, 6.0), Vector3(0, -90, 0), 48, 0.0011, Color("#8d2f28"))
	for i in 5:
		_lot(z).boite(Vector3(0.08, 0.004, 0.2), Fab.t_pos(Vector3(25.4, 0.003, 5.2 + i * 0.4), Vector3(0, 30, 0)), Fab.simple("bande_jaune", Color("#b59a3a"), 0.8))


## Accessoires de plus (v59), seulement dans les lieux sûrs et loin des objets des énigmes :
## coffrets électriques, bidons, gravats.
func _details() -> void:
	decor.poser("couloir_sur", "CoffretElectrique", Fab.t_pos(Vector3(11.0, 1.4, 4.09)), false)
	decor.poser("couloir_sur", "CoffretElectrique", Fab.t_pos(Vector3(14.5, 1.5, 7.91), Vector3(0, 180, 0)), false)
	decor.poser("couloir_sur", "Gravats", Fab.t_pos(Vector3(5.2, 0, 4.5)), false, DecorGlb.DISTANCE_PETITS)
	if decor.poser("maintenance", "Bidons", Fab.t_pos(Vector3(9.55, 0, 1.0), Vector3(0, -90, 0))) != null:
		Fab.collision(monde, Vector3(0.35, 0.45, 0.85), Vector3(9.6, 0.225, 1.05))
	decor.poser("chaufferie", "CoffretElectrique", Fab.t_pos(Vector3(10.09, 1.5, 3.0), Vector3(0, 90, 0)), false)


# =========================================================================
# Ascenseur
# =========================================================================

## Ouvre ou ferme les battants de l'ascenseur (anim : en glissant, avec un bruit de porte).
func regler_ascenseur(ouvert: bool, anim: bool) -> void:
	ascenseur_ouvert = ouvert
	if _tween_ascenseur != null and _tween_ascenseur.is_valid():
		_tween_ascenseur.kill()
	if battants.size() < 2:
		return
	var pos := [_position_battant(0, ouvert), _position_battant(1, ouvert)]
	if not anim or not is_inside_tree():
		for k in 2:
			(battants[k] as Node3D).position = pos[k]
		return
	Sons.jouer("sfx_couloir_porte", ASCENSEUR + Vector3(0.3, 1.2, 0), -10.0, 0.8)
	_tween_ascenseur = create_tween().set_parallel(true)
	for k in 2:
		_tween_ascenseur.tween_property(battants[k], "position", pos[k], DUREE_ASCENSEUR).set_trans(Tween.TRANS_SINE)


func _position_battant(k: int, ouvert: bool) -> Vector3:
	var s := -1.0 if k == 0 else 1.0
	var d := 0.95 if ouvert else 0.325
	return Vector3(0.04, H_PORTE / 2, 6.0 + s * d)


## L'intro du principal : les portes se referment derrière le joueur (ou s'ouvrent, si vrai).
func ouvrir_ascenseur(anim: bool) -> void:
	if anim:
		regler_ascenseur(false, true)
	else:
		regler_ascenseur(true, false)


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


## Applique grillagée au plafond : boîtier lumineux et sa lampe.
func _neon(zone: String, pos: Vector3, couleur: Color, energie: float, portee: float) -> void:
	_lot(zone).boite(Vector3(0.9, 0.06, 0.14), Fab.t_pos(pos + Vector3(0, 0.22, 0)), Fab.emissif("neon_" + couleur.to_html(false), couleur, 1.5))
	_lampe(zone, pos, couleur, energie, portee)


## Éclairage par zone (v37, conseils V36) : un éclairage principal par lieu, des détails statiques
## (marquages au sol), aucune ombre dynamique ajoutée, aucun clignotement.
##   entrée froide et métallique ; couloir sûr vert-gris régulier, marquage vers les portes ;
##   maintenance chaude (lumière de travail) ; chaufferie et pompes : pénombre froide sans courant,
##   puis leur lumière revient peu à peu avec le courant ; couloir du confinement froid, un seul
##   rappel rouge fixe à la frontière ; refuge éclairé ; monte-charge jaune industriel ;
##   sas blanc sale, calme.
const LUMIERES_COURANT := {
	# zone : [couleur sans courant, énergie, couleur avec courant, énergie]
	"chaufferie": [Color("#a8a49a"), 0.55, Color("#e0b070"), 0.9],
	"pompes": [Color("#8fa6b8"), 0.45, Color("#b8c9b0"), 0.9],
}
const ENERGIE_REFUGE := 0.55
const DUREE_RETOUR_COURANT := 2.5
var _tween_courant: Tween


func _lumieres() -> void:
	var vert := Color("#b8c9b0")
	_neon("entree", Vector3(2.0, 2.7, 6.0), Color("#b9c4cc"), 0.8, 4.2)
	for x in [6.0, 10.0, 14.0]:
		_neon("couloir_sur", Vector3(x, 2.7, 6.0), vert, 0.85, 5.0)
	_neon("maintenance", Vector3(7.0, 2.7, 2.0), Color("#e0b070"), 1.0, 5.2)
	for z in LUMIERES_COURANT:
		var c: Array = LUMIERES_COURANT[z]
		_neon(z, Vector3(13.0, 2.7, 2.2 if z == "chaufferie" else 10.5), c[0], c[1], 5.2)
	_neon("reserve", Vector3(7.0, 2.7, 10.5), vert, 0.8, 5.2)
	_neon("couloir_confinement", Vector3(19.0, 2.7, 6.0), Color("#a8b8c8"), 0.7, 5.0)
	# Rappel rouge fixe, seulement à la frontière du secteur (pas de rouge partout).
	_lampe("couloir_confinement", Vector3(16.6, 2.3, 6.0), Color("#b8403a"), 0.3, 1.8)
	_neon("confinement", Vector3(18.0, 2.7, 2.8), Color("#9fb0c0"), 0.7, 5.0)
	_lampe("confinement", Vector3(20.0, 2.0, 1.2), Color("#7fae86"), ENERGIE_REFUGE, 2.6)
	_neon("monte_charge", Vector3(18.5, 2.7, 10.5), Color("#d8c060"), 0.8, 5.6)
	_neon("sas_labo", Vector3(24.0, 2.7, 6.0), Color("#d8d4c4"), 0.6, 4.2)
	_marquages()


## Marquage au sol : bandes de service le long du couloir sûr, flèches vers la maintenance et la
## réserve, ligne jaune et noire à la frontière du confinement. Peinture seulement : aucune
## collision, rien à prendre.
func _marquages() -> void:
	var peinture := Fab.simple("marquage_sol", Color("#b9a24a"), 0.9, 0.0)
	var sombre := Fab.simple("marquage_sol_noir", Color("#26241f"), 0.9, 0.0)
	var c := _lot("couloir_sur")
	for z in [4.45, 7.55]:
		c.boite(Vector3(11.4, 0.004, 0.06), Fab.t_pos(Vector3(10.0, 0.003, z)), peinture)
	# Flèches (un chevron) devant la maintenance (nord) et la réserve (sud).
	for d in [[Vector3(7.0, 0.003, 4.9), 0.0], [Vector3(7.0, 0.003, 7.1), 180.0]]:
		for s in [-1.0, 1.0]:
			c.boite(Vector3(0.05, 0.004, 0.32), Fab.t_pos(d[0], Vector3(0, d[1] + 35.0 * s, 0)), peinture)
	var f := _lot("couloir_confinement")
	for k in 6:
		f.boite(Vector3(0.12, 0.004, 0.6), Fab.t_pos(Vector3(16.25, 0.003, 4.4 + 0.62 * k), Vector3(0, 30, 0)), peinture if k % 2 == 0 else sombre)


## Le courant change la lumière de la chaufferie et des pompes (v37). progressif : la lumière
## revient en douceur (jamais de flash) ; immédiat avec « sans clignotement » et à la reprise.
func eclairage_courant(oui: bool, progressif: bool) -> void:
	if _tween_courant != null and _tween_courant.is_valid():
		_tween_courant.kill()
	var doux: bool = progressif and not Jeu.reglages.get("sans_clignotement", false)
	if doux:
		_tween_courant = create_tween().set_parallel(true)
	for z in LUMIERES_COURANT:
		var c: Array = LUMIERES_COURANT[z]
		var couleur: Color = c[2] if oui else c[0]
		var energie: float = c[3] if oui else c[1]
		for l in lampes.get(z, []):
			if doux:
				_tween_courant.tween_property(l, "light_color", couleur, DUREE_RETOUR_COURANT)
				_tween_courant.tween_property(l, "light_energy", energie, DUREE_RETOUR_COURANT).set_trans(Tween.TRANS_SINE)
			else:
				(l as OmniLight3D).light_color = couleur
				(l as OmniLight3D).light_energy = energie


# =========================================================================
# Règles de déplacement, zones, sauvegarde
# =========================================================================

## Nom du lieu où se trouve le point (ses murs compris jusqu'à leur milieu), ou "".
static func nom_zone(p: Vector3) -> String:
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E / 2).has_point(Vector2(p.x, p.z)):
			return z
	return ""


## Zone sûre : les six lieux sûrs, plus le refuge et le renfoncement protégé (v33). Aucune
## rencontre n'y entre ni n'y fait de mal.
static func zone_sure(p: Vector3) -> bool:
	return nom_zone(p) in ZONES_SURES or zone_protegee(p)


static func zone_protegee(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	return abri("refuge").has_point(q) or abri("renfoncement").has_point(q)


## Le sol protégé : le refuge (ouvert au sud) ou le renfoncement (ouvert à l'ouest), avec la
## bande peinte devant l'ouverture.
static func abri(nom: String) -> Rect2:
	if nom == "refuge":
		return Rect2(REFUGE.position, REFUGE.size + Vector2(0, MARGE_OUVERTURE))
	return Rect2(RENFONCEMENT.position - Vector2(MARGE_OUVERTURE, 0), RENFONCEMENT.size + Vector2(MARGE_OUVERTURE, 0))


## Le point de reprise est-il connu et débloqué par la partie en mémoire ?
static func ancre_valide(id: String) -> bool:
	if not ANCRES.has(id):
		return false
	for d in ANCRES[id]["conditions"]:
		if not Jeu.a(d):
			return false
	return true


## Où reprendre : [position, cap]. L'entrée si le point n'est pas valide ou si un corps de
## 30 cm de rayon n'y tient pas (porte, objet, rencontre future).
func ancre_reprise(id: String) -> Array:
	if id == "sous_sol_entree" or not ancre_valide(id):
		return [DEPART, CAP_DEPART]
	var a: Dictionary = ANCRES[id]
	var pos: Vector3 = a["pos"]
	if not destination_permise(pos) or not _volume_libre(pos):
		return [DEPART, CAP_DEPART]
	return [pos, float(a["cap"])]


func _volume_libre(pos: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.3
	c.height = 1.7
	q.shape = c
	q.transform = Transform3D(Basis.IDENTITY, pos + Vector3(0, 0.9, 0))
	q.collision_mask = Interaction.MASQUE_MONDE
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Le joueur est-il protégé dans le refuge ou le renfoncement ? Même règle que les dégâts (v38) :
## la position du corps, sur le sol vert.
func joueur_dans(nom: String) -> bool:
	var p := position_joueur()
	return abri(nom).has_point(Vector2(p.x, p.z))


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


func zone_accessible(zone: String) -> bool:
	match zone:
		"sas_labo":
			return porte_ouverte("sas")
		"maintenance":
			return porte_ouverte("maintenance")
		"couloir_confinement", "confinement", "monte_charge":
			return porte_ouverte("barriere")
	return ZONES.has(zone)


## Destination de téléportation permise : dans un lieu accessible, à 15 cm des murs, ou sur
## le seuil d'une porte ouverte. Jamais derrière la porte du sas tant qu'elle est fermée.
func destination_permise(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(-0.15).has_point(q):
			return zone_accessible(z)
	for nom in PORTES:
		var d: Dictionary = PORTES[nom]
		if not zone_accessible(d["vers"]) or not porte_ouverte(nom):
			continue
		var local := repere_porte(nom).affine_inverse() * p
		if absf(local.x) < L_PORTE / 2 - 0.15 and absf(local.z) < E / 2 + 0.2:
			return true
	return false


## Le passage de la porte est-il libre ? (Ouverte au départ, ou ouverte jusqu'au passage.)
func porte_ouverte(nom: String) -> bool:
	if _ouvertes.has(nom):
		return true
	return PORTES.has(nom) and PORTES[nom]["etat"] == "ouverte"


## Un objet est-il encore dans le sous-sol (sinon il est rapporté à son point de récupération) ?
func dans_limites(p: Vector3) -> bool:
	if p.y < -0.3 or p.y > H + 0.2:
		return false
	var q := Vector2(p.x, p.z)
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E).has_point(q):
			return true
	return false


## Les mains VR ne prennent rien dans le tiroir de service ni dans le boîtier encore fermés.
func dans_meuble_ferme(p: Vector3) -> bool:
	return enigmes != null and enigmes.dans_meuble_ferme(p)


## Début de la fin du chapitre ou changement de niveau : plus aucune animation de rencontre.
func arreter_narration() -> void:
	if _tween_courant != null and _tween_courant.is_valid():
		_tween_courant.kill()
	if _tween_ascenseur != null and _tween_ascenseur.is_valid():
		_tween_ascenseur.kill()
	if enigmes != null:
		enigmes.arreter_tout()
	if extras != null:
		extras.arreter_tout()
	if combat != null:
		combat.arreter()


func etat_pieces() -> Dictionary:
	var d: Dictionary = enigmes.etat_pieces() if enigmes != null else {}
	if extras != null:
		d.merge(extras.etat_pieces())
	return d


static func pieces_valides(d) -> bool:
	return EnigmesSousSol.pieces_valides(d) and ExtrasSousSol.pieces_valides(d)


## Remet le sous-sol dans l'état de la partie relue.
func restaurer_etat() -> void:
	regler_ascenseur(false, false)
	enigmes.restaurer_etat()
	extras.restaurer_etat()
	ceinture.restaurer()
	if Jeu.a("chapitre_5"):
		chapitre_fini = true
		Jeu.figer_bilan()


# =========================================================================
# Fin du chapitre : le sas du laboratoire (fermé en v31)
# =========================================================================

func _seuil() -> void:
	seuil_labo = Area3D.new()
	seuil_labo.name = "SeuilLabo"
	seuil_labo.collision_layer = 0
	seuil_labo.collision_mask = Interaction.MASQUE_JOUEUR
	seuil_labo.monitoring = true
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	var r: Rect2 = ZONES["sas_labo"]
	b.size = Vector3(r.size.x - 0.15, 2.0, r.size.y)
	cs.shape = b
	seuil_labo.add_child(cs)
	seuil_labo.position = Vector3(r.get_center().x + 0.075, 1.0, r.get_center().y)
	add_child(seuil_labo)
	seuil_labo.body_entered.connect(func(_b): franchir_seuil())


## Deux zones qui détectent le corps du joueur : après la barrière (présence D41) et le
## monte-charge (Gardien G41).
func _zones_rencontres() -> void:
	zone_secteur = _zone_joueur("ZoneSecteur", Rect2(16.09, 0.09, 5.82, 12.82))
	zone_monte_charge = _zone_joueur("ZoneMonteCharge", ZONES["monte_charge"])
	zone_refuge = _zone_joueur("ZoneRefuge", abri("refuge"))
	zone_renfoncement = _zone_joueur("ZoneRenfoncement", abri("renfoncement"))
	zone_niveau = _zone_joueur("ZoneNiveau", Rect2(0, 0, 26, 13))
	zone_secteur.body_entered.connect(func(_b):
		if enigmes != null:
			enigmes.declencher_d41())
	zone_monte_charge.body_entered.connect(func(_b):
		if enigmes != null:
			enigmes.declencher_g41())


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


## Vérifié à chaque image physique, en plus de l'entrée dans les zones (téléportation, reprise
## d'une partie avec le joueur déjà dedans).
func _physics_process(_delta: float) -> void:
	if chapitre_fini:
		return
	if passage_labo and seuil_labo != null and seuil_labo.has_overlapping_bodies():
		franchir_seuil()
		return
	if enigmes == null:
		return
	if enigmes.etat_d41 == "attente" and zone_secteur.has_overlapping_bodies():
		enigmes.declencher_d41()
	if enigmes.etat_g41 == "veille" and zone_monte_charge.has_overlapping_bodies():
		enigmes.declencher_g41()


## Fin du chapitre 4 : le joueur est entré dans le sas, porte ouverte, avec l'autorisation
## reconnue (E32).
func franchir_seuil() -> void:
	if chapitre_fini or not passage_labo or not Jeu.a("s4_sas"):
		return
	chapitre_fini = true
	arreter_narration()
	Jeu.ajouter_note("N45", EnigmesSousSol.TITRE_N45, EnigmesSousSol.TEXTE_N45)
	Jeu.figer_bilan()
	Jeu.poser("chapitre_5")
	Jeu.point_controle = "chapitre_5"
	Jeu.sauvegarder()
	fin_chapitre.emit()


# =========================================================================
# Objets à prendre (comme dans les archives)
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
