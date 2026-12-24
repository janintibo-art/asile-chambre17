class_name Laboratoire
extends Node3D
## Chapitre 5 : le laboratoire L-04, « Le Protocole 17 » (v39 : les lieux ; v40 : énigmes E33 à
## E40 dans labo_enigmes.gd, preuves et gags dans labo_extras.gd ; v41 : combats R-51 et P-51).
##
## Le joueur arrive dans le sas L-04, reproduit tel qu'il était au bout du sous-sol : la porte du
## sous-sol est fermée derrière lui (retour par le menu), la porte blindée s'ouvre devant lui.
## Un couloir sûr part vers l'est ; il dessert l'accueil, la salle de référence et la salle des
## originaux au nord, la préparation, la chambre d'essai et le noyau au sud. Au bout, le sas de
## sortie et la porte de service, fermés dans ce chapitre.
## Repère : celui du sous-sol prolongé vers l'est (le sas garde ses coordonnées). X vers l'est,
## Z vers le sud, Y vers le haut, en mètres ; emprise X 22–48, Z 0–13, plafond à 3 m, murs de
## 18 cm, portes de 1,20 m, porte blindée de 1,60 m.
##
## Même contrat que SousSol : destination_permise, dans_limites, dans_meuble_ferme, etat_pieces,
## pieces_valides, restaurer_etat, arreter_narration, franchir_seuil, position_joueur,
## zone_sure, ancre_reprise, signal fin_chapitre.

const E := 0.18
## Meubles et appareils faits avec Blender (v60) : outils/modeles/labo.py.
const MODELES := "res://modeles/labo.glb"
const H := 3.0
const H_PORTE := 2.15
const L_PORTE := 1.20
const L_MODELE := 1.10
const L_BLINDEE := 1.6
const H_BLINDEE := 2.4
const DUREE_BLINDEE := 2.2
const DEPART := Vector3(24.0, 0.0, 6.0)
const CAP_DEPART := -PI / 2
const HAUT_PARLEUR := Vector3(24.0, 2.75, 4.4)
## Bord ouest du niveau (porte du sous-sol, condamnée de ce côté) et emprise.
const EMPRISE := Rect2(22.0, 0.0, 26.0, 13.0)

## Intérieur de chaque lieu : rectangle (X, Z, largeur, profondeur), murs exclus.
const ZONES := {
	"sas_entree": Rect2(22.09, 4.09, 3.82, 3.82),
	"couloir": Rect2(26.09, 4.09, 17.82, 3.82),
	"accueil": Rect2(26.09, 0.09, 5.82, 3.82),
	"reference": Rect2(32.09, 0.09, 5.82, 3.82),
	"originaux": Rect2(38.09, 0.09, 5.82, 3.82),
	"preparation": Rect2(26.09, 8.09, 5.82, 4.82),
	"essai": Rect2(32.09, 8.09, 5.82, 4.82),
	"noyau": Rect2(38.09, 8.09, 5.82, 4.82),
	"sas_sortie": Rect2(44.09, 4.09, 3.82, 3.82),
}
## Lieux où aucune rencontre n'entrera (v41) : tout sauf la chambre d'essai et le noyau, dont
## les refuges restent sûrs.
const ZONES_SURES := ["sas_entree", "couloir", "accueil", "reference", "originaux", "preparation", "sas_sortie"]
## Refuges : chambre d'essai (ouvert à l'est) et noyau (ouvert à l'ouest), du dossier.
const REFUGE_ESSAI := Rect2(32.45, 8.35, 1.9, 1.65)
const REFUGE_NOYAU := Rect2(42.0, 8.35, 1.55, 1.85)
## Même règle qu'au sous-sol (v38) : protégé quand le corps est sur le sol vert, refuge et bande
## de 35 cm devant son ouverture.
const MARGE_OUVERTURE := 0.35
## Couche de rendu de chaque lieu : sa lumière n'éclaire que lui.
const COUCHES := {
	"sas_entree": 4, "couloir": 8, "accueil": 16, "reference": 32, "originaux": 64,
	"preparation": 128, "essai": 256, "noyau": 512, "sas_sortie": 1024,
}
## Portes. angle 0 : s'ouvre vers le nord ; 180 : vers le sud ; -90 : vers l'est.
## Recette L5-13 : au départ, seules l'accueil et la préparation sont ouvertes ; référence,
## originaux, chambre d'essai et noyau attendent leur ticket, leur dossier ou leur badge (énigmes
## de la v40), la sortie attend L51. La porte du sous-sol et la porte de service restent
## condamnées dans ce chapitre.
const PORTES := {
	"accueil": {"de": "couloir", "vers": "accueil", "centre": Vector3(29.0, 0, 4.0), "angle": 0.0, "plaque": "ACCUEIL — TRANSFERTS", "etat": "ouverte"},
	"reference": {"de": "couloir", "vers": "reference", "centre": Vector3(35.0, 0, 4.0), "angle": 0.0, "plaque": "RÉFÉRENCE", "etat": "verrouillee"},
	"originaux": {"de": "couloir", "vers": "originaux", "centre": Vector3(41.0, 0, 4.0), "angle": 0.0, "plaque": "ORIGINAUX", "etat": "verrouillee"},
	"preparation": {"de": "couloir", "vers": "preparation", "centre": Vector3(29.0, 0, 8.0), "angle": 180.0, "plaque": "PRÉPARATION", "etat": "ouverte"},
	"essai": {"de": "couloir", "vers": "essai", "centre": Vector3(35.0, 0, 8.0), "angle": 180.0, "plaque": "CHAMBRE D'ESSAI", "etat": "verrouillee"},
	"noyau": {"de": "couloir", "vers": "noyau", "centre": Vector3(41.0, 0, 8.0), "angle": 180.0, "plaque": "NOYAU", "etat": "verrouillee"},
	"sortie": {"de": "couloir", "vers": "sas_sortie", "centre": Vector3(44.0, 0, 6.0), "angle": -90.0, "plaque": "SORTIE", "etat": "verrouillee"},
	"sous_sol": {"de": "sas_entree", "vers": "sas_entree", "centre": Vector3(22.0, 0, 6.0), "angle": 90.0, "plaque": "NIVEAU -1", "etat": "condamnee"},
	"service": {"de": "sas_sortie", "vers": "sas_sortie", "centre": Vector3(48.0, 0, 6.0), "angle": -90.0, "plaque": "SORTIE DE SERVICE", "etat": "condamnee"},
}
const ANGLE_OUVERT := 95.0
const ANGLE_PASSAGE := 80.0
const DUREE_PORTE := 2.0
const MESSAGES_VERROU := {
	"reference": "Ticket L-04 requis.",
	"originaux": "Dossier original requis.",
	"essai": "Badge ESSAI requis.",
	"noyau": "Badge NOYAU requis.",
	"sortie": "Autorisation de sortie L51 requise.",
	"sous_sol": "La porte du sous-sol s'est refermée derrière toi. Pour y revenir : menu Partie.",
	"service": "Condamnée. Quelque chose bloque cette porte de l'autre côté.",
}
## Points de reprise (x, z, cap) et ce qu'ils exigent (v40). Ceux des refuges sont dans le sol
## vert, à 30 cm au moins du pupitre ; ils ne servent qu'une fois la rencontre déclenchée.
const ANCRES := {
	"labo_entree": {"pos": Vector3(24.0, 0.0, 6.0), "cap": -PI / 2, "conditions": []},
	"labo_avant_r51": {"pos": Vector3(33.6, 0.0, 9.2), "cap": PI / 2, "conditions": ["s5_essai", "s5_r51_vu"]},
	"labo_apres_r51": {"pos": Vector3(33.6, 0.0, 9.2), "cap": PI / 2, "conditions": ["s5_r51_resolu"]},
	"labo_avant_p51": {"pos": Vector3(42.4, 0.0, 9.3), "cap": -PI / 2, "conditions": ["s5_noyau", "s5_p51_vu"]},
	"labo_apres_s1": {"pos": Vector3(42.4, 0.0, 9.3), "cap": -PI / 2, "conditions": ["s5_p51_s1"]},
	"labo_apres_p51": {"pos": Vector3(42.4, 0.0, 9.3), "cap": -PI / 2, "conditions": ["s5_p51_s2"]},
}
## Annonce du sas (V51), en sous-titre en v39.
const ANNONCE := "Voix du sas : « Matricule 17 reconnu. Vous êtes en retard pour votre propre expérience. »"

@warning_ignore("unused_signal")
signal fin_chapitre

## Pose des modèles Blender (v60).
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
## Porte blindée du sas : le vantail qui glisse, son bloc de collision, son état.
var blindee: Node3D
var bloc_blindee: CollisionShape3D
var blindee_ouverte := false
var _tween_blindee: Tween
var _sol: ShaderMaterial
var _en_ouverture := {}
var _ouvertes := {}
## Repères des pupitres et étiquettes du décor que les énigmes mettent à jour (v40).
var pupitres: Dictionary = {}
var etiquettes: Dictionary = {}
var enigmes: EnigmesLabo
var extras: ExtrasLabo
## v41 : le combat fictif (même moteur que le sous-sol), O51 et les rencontres R-51 / P-51.
var combat: CombatManager
var stabilisateur: Stabilisateur
## Ceinture du stabilisateur (v45) : la même que celle du bâton au sous-sol, pour O51.
var ceinture: Ceinture
var rencontres: RencontresLabo
var zone_essai: Area3D
var zone_noyau: Area3D
var seuil_sortie: Area3D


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
	_blindee()
	_sas_entree()
	_couloir()
	_accueil()
	_reference()
	_originaux()
	_preparation()
	_essai()
	_noyau()
	_sas_sortie()
	_details()
	Charte.poser_repere(self, _lot("sas_entree"), 5, Fab.t_pos(Vector3(25.91, 1.6, 7.4), Vector3(0, -90, 0)))
	_lumieres()
	zone_niveau = _zone_joueur("ZoneNiveau", EMPRISE)
	zone_essai = _zone_joueur("ZoneEssai", (ZONES["essai"] as Rect2).grow(-0.3))
	zone_noyau = _zone_joueur("ZoneNoyau", (ZONES["noyau"] as Rect2).grow(-0.3))
	# Fin du chapitre : le corps entier dans le sas de sortie (à 60 cm de la porte au moins).
	var r: Rect2 = ZONES["sas_sortie"]
	seuil_sortie = _zone_joueur("SeuilSortie", Rect2(r.position.x + 0.6, r.position.y, r.size.x - 0.6, r.size.y))
	seuil_sortie.body_entered.connect(func(_b): franchir_seuil())
	combat = CombatManager.new(self)
	combat.name = "Combat"
	add_child(combat)
	enigmes = EnigmesLabo.new(self)
	enigmes.name = "Enigmes"
	add_child(enigmes)
	enigmes.construire()
	extras = ExtrasLabo.new(self)
	extras.name = "Extras"
	add_child(extras)
	extras.construire()
	stabilisateur = Stabilisateur.new(self)
	stabilisateur.name = "Stabilisateur"
	add_child(stabilisateur)
	stabilisateur.construire()
	for z in ["essai", "noyau"]:
		stabilisateur.ajouter_recharge(enigmes._sur_pupitre(z, 0.0, -0.235), z)
	rencontres = RencontresLabo.new(self)
	rencontres.name = "Rencontres"
	add_child(rencontres)
	rencontres.construire()
	stabilisateur.fn_cibles = rencontres.cibles
	ceinture = Ceinture.new()
	ceinture.id_outil = "O51"
	ceinture.drapeau = "s5_o51"
	ceinture.nom_outil = "le stabilisateur"
	add_child(ceinture)
	zone_essai.body_entered.connect(func(_b): enigmes.entrer_essai())
	zone_noyau.body_entered.connect(func(_b): enigmes.entrer_noyau())
	for z in ZONES:
		(lots[z] as Fab.Lot).valider(self, "Decor_" + z, COUCHES[z])
	Sons.etouffer_couloir(false)
	Jeu.source_pieces = etat_pieces


# =========================================================================
# Sols, plafonds, murs (mêmes règles que le sous-sol)
# =========================================================================

func _sols_et_plafonds() -> void:
	_sol = Charte.sol(5)
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		_dalle(r, COUCHES[z])
		var c := r.get_center()
		(lots[z] as Fab.Lot).boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, H + 0.05, c.y)), Fab.m_plafond())
		Fab.collision(monde, Vector3(r.size.x, 0.1, r.size.y), Vector3(c.x, H + 0.05, c.y))
	Fab.collision(monde, Vector3(EMPRISE.size.x + 0.6, 0.1, EMPRISE.size.y + 0.6), Vector3(EMPRISE.get_center().x, -0.05, EMPRISE.get_center().y))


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


## Un trou : [début, fin] et, en option, la hauteur du passage (porte blindée).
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
	var mur := Charte.mur(5)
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


func _murs() -> void:
	var a := -E / 2
	var nord := ["accueil", "reference", "originaux"]
	var sud := ["preparation", "essai", "noyau"]
	# Le sas d'arrivée : nord, sud, la porte du sous-sol à l'ouest (condamnée, pleine), la porte
	# blindée à l'est.
	_mur_x(4.0, 22.0 - E / 2, 26.0, [], "", "sas_entree")
	_mur_x(8.0, 22.0 - E / 2, 26.0, [], "sas_entree", "")
	_mur_z(22.0, 4.0, 8.0, [], "", "sas_entree")
	_mur_z(26.0, a, 4.0, [], "", "accueil")
	_mur_z(26.0, 4.0, 8.0, [_trou(6.0, L_BLINDEE, H_BLINDEE)], "sas_entree", "couloir")
	_mur_z(26.0, 8.0, 13.0 + E / 2, [], "", "preparation")
	# Couloir : murs nord (Z = 4) et sud (Z = 8), une porte par salle.
	for i in 3:
		var x0 := 26.0 + i * 6.0
		_mur_x(4.0, x0, x0 + 6.0, [_trou(x0 + 3.0)], nord[i], "couloir")
		_mur_x(8.0, x0, x0 + 6.0, [_trou(x0 + 3.0)], "couloir", sud[i])
		# Fonds nord et sud.
		_mur_x(0.0, x0, x0 + 6.0, [], "", nord[i])
		_mur_x(13.0, x0, x0 + 6.0, [], sud[i], "")
	# Cloisons entre les salles : aucun passage latéral.
	_mur_z(32.0, a, 4.0, [], "accueil", "reference")
	_mur_z(38.0, a, 4.0, [], "reference", "originaux")
	_mur_z(44.0, a, 4.0, [], "originaux", "")
	_mur_z(32.0, 8.0, 13.0, [], "preparation", "essai")
	_mur_z(38.0, 8.0, 13.0, [], "essai", "noyau")
	_mur_z(44.0, 8.0, 13.0 + E / 2, [], "noyau", "")
	# Sas de sortie : porte de sortie à l'ouest (X = 44), porte de service à l'est (X = 48,
	# condamnée : mur plein derrière le vantail).
	_mur_z(44.0, 4.0, 8.0, [_trou(6.0)], "couloir", "sas_sortie")
	_mur_x(4.0, 44.0, 48.0 + E / 2, [], "", "sas_sortie")
	_mur_x(8.0, 44.0, 48.0 + E / 2, [], "sas_sortie", "")
	_mur_z(48.0, 4.0, 8.0, [], "sas_sortie", "")
	# Seuils : le sol continue sous chaque porte qui s'ouvre, et sous la porte blindée.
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
	_dalle(Rect2(26.0 - E / 2, 6.0 - L_BLINDEE / 2, E, L_BLINDEE), int(COUCHES["sas_entree"]) | int(COUCHES["couloir"]))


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
	_lot(p["de"]).boite(Vector3(0.95, 0.15, 0.012), repere * Fab.t_pos(Vector3(0, 2.45, E / 2 + 0.006)), Fab.simple("plaque_labo", Color("#cfd3cc"), 0.7))
	var plaque := Fab.texte(self, p["plaque"], Vector3.ZERO, 52, 0.0011, Vector3.ZERO, Color("#22241f"))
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
## se libère que lorsque le vantail est assez ouvert.
func ouvrir_porte(nom: String, avec_animation: bool) -> void:
	if not PORTES.has(nom) or PORTES[nom]["etat"] == "condamnee" or porte_ouverte(nom) or _en_ouverture.has(nom):
		return
	var p: Dictionary = PORTES[nom]
	var v: Bouton = vantaux[nom]
	var ferme := repere_porte(nom) * Fab.t_pos(Vector3(-L_PORTE / 2, 0, -0.12))
	var bloc: CollisionShape3D = bloqueurs[nom]
	if not avec_animation:
		v.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, ANGLE_OUVERT, 0))
		_liberer(nom, bloc, true)
		return
	_en_ouverture[nom] = true
	Sons.jouer("sfx_porte", (p["centre"] as Vector3) + Vector3(0, 1.0, 0), 2.0)
	create_tween().tween_method(func(ang: float):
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


## La porte blindée du sas (1,60 m × 2,40 m) : elle glisse vers le nord dans son logement.
func _blindee() -> void:
	blindee = Node3D.new()
	blindee.name = "PorteBlindee"
	add_child(blindee)
	var couches: int = int(COUCHES["sas_entree"]) | int(COUCHES["couloir"])
	var acier := Fab.simple("porte_blindee", Color("#6b716b"), 0.4, 0.6)
	for m in [Fab.boite(blindee, Vector3(0.12, H_BLINDEE, L_BLINDEE), Vector3(0, H_BLINDEE / 2, 0), acier),
			Fab.boite(blindee, Vector3(0.13, H_BLINDEE - 0.1, 0.02), Vector3(0, H_BLINDEE / 2, 0), Fab.m_noir())]:
		(m as MeshInstance3D).layers = couches
	for i in 4:
		var bande := Fab.boite(blindee, Vector3(0.125, 0.08, L_BLINDEE - 0.2), Vector3(0, 0.3 + i * 0.55, 0), Fab.simple("bande_jaune", Color("#b59a3a"), 0.8))
		bande.layers = couches
	bloc_blindee = Fab.collision(monde, Vector3(E, H_BLINDEE, L_BLINDEE), Vector3(26.0, H_BLINDEE / 2, 6.0))
	regler_blindee(false, false)


func _position_blindee(ouverte: bool) -> Vector3:
	return Vector3(26.0 - 0.15, 0.0, 6.0 - (L_BLINDEE + 0.05 if ouverte else 0.0))


## Ouvre ou ferme la porte blindée (anim : elle glisse ; le passage se libère à la fin).
func regler_blindee(ouverte: bool, anim: bool) -> void:
	if _tween_blindee != null and _tween_blindee.is_valid():
		_tween_blindee.kill()
	if not anim or not is_inside_tree():
		blindee.position = _position_blindee(ouverte)
		blindee_ouverte = ouverte
		bloc_blindee.disabled = ouverte
		return
	if not ouverte:
		bloc_blindee.disabled = false
		blindee_ouverte = false
	Sons.jouer("sfx_couloir_porte", Vector3(26.0, 1.2, 6.0), -6.0, 0.6)
	_tween_blindee = create_tween()
	_tween_blindee.tween_property(blindee, "position", _position_blindee(ouverte), DUREE_BLINDEE).set_trans(Tween.TRANS_SINE)
	if ouverte:
		_tween_blindee.tween_callback(func():
			blindee_ouverte = true
			bloc_blindee.set_deferred("disabled", true))


# =========================================================================
# Décor de chaque lieu (v39 : meubles en place, rien ne s'actionne encore)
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


## Pupitre incliné (commande fictive), hauteur de commande 0,96 m : rien ne s'actionne en v39.
## Hauteur du solide d'un pupitre : sous les touches posées sur le plateau (v50).
const HAUT_SOLIDE_PUPITRE := 0.9


func _pupitre(zone: String, pos: Vector3, angle: float, etiquette: String) -> Label3D:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0))
	pupitres[zone] = t
	var metal := Fab.simple("pupitre_gris", Color("#7b8077"), 0.6, 0.3)
	if decor.poser(zone, "Pupitre", t) == null:
		_lot(zone).boite(Vector3(0.9, 0.9, 0.5), t * Fab.t_pos(Vector3(0, 0.45, 0)), metal)
		_lot(zone).boite(Vector3(0.9, 0.04, 0.55), t * Fab.t_pos(Vector3(0, 0.96, 0.03), Vector3(20, 0, 0)), Fab.simple("pupitre_plateau", Color("#3f4541"), 0.7))
	# Le solide s'arrête sous le plateau incliné (v50) : à 1 m, il recouvrait les touches, que
	# la visée (souris, rayon de la manette) ne pouvait plus atteindre.
	Fab.collision(monde, Vector3(0.9, HAUT_SOLIDE_PUPITRE, 0.55), pos + Vector3(0, HAUT_SOLIDE_PUPITRE / 2, 0), Vector3(0, angle, 0))
	var l := _ecrit(etiquette, Vector3.ZERO, Vector3.ZERO, 36, 0.001, Color("#e9e2cf"))
	l.transform = t * Fab.t_pos(Vector3(0, 0.99, 0.06), Vector3(-70, 0, 0)) * Fab.t_pos(Vector3(0, 0.14, 0.004))
	etiquettes["pupitre_" + zone] = l
	return l


## Terminal à écran cathodique vert, posé sur un meuble (le meuble est solide).
func _terminal(zone: String, pos: Vector3, angle: float, texte: String) -> Label3D:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0))
	if not _bloc_modele(zone, Vector3(1.0, 0.78, 0.6), pos + Vector3(0, 0.39, 0), Fab.simple("meuble_terminal", Color("#8a8574"), 0.8), "TerminalLabo", t, angle):
		_lot(zone).boite(Vector3(0.5, 0.42, 0.42), t * Fab.t_pos(Vector3(0, 1.0, -0.05)), Fab.simple("boitier_crt", Color("#c9c2a6"), 0.7))
	var m := t * Fab.t_pos(Vector3(0, 1.0, -0.05))
	Fab.collision(monde, Vector3(0.5, 0.42, 0.42), m.origin, Vector3(0, angle, 0))  # le moniteur (v62)
	_lot(zone).boite(Vector3(0.4, 0.3, 0.01), t * Fab.t_pos(Vector3(0, 1.02, 0.165)), Fab.emissif("ecran_crt_vert", Color("#123a22"), 0.8))
	var l := _ecrit(texte, Vector3.ZERO, Vector3.ZERO, 24, 0.0008, Color("#7fe0a0"))
	l.transform = t * Fab.t_pos(Vector3(0, 1.02, 0.172))
	return l


## Rayonnage de bandes magnétiques et de boîtes d'archives (décor, rien à prendre).
func _rayonnage(zone: String, centre: Vector3, longueur: float) -> void:
	var metal := Fab.m_metal_vert()
	var p := 0.45
	Fab.collision(monde, Vector3(longueur, 2.1, p), centre + Vector3(0, 1.05, 0))
	var milieu: Vector2 = (ZONES[zone] as Rect2).get_center()
	if decor.poser(zone, "RayonnageBandes%03d" % roundi(longueur * 100), Fab.t_pos(centre, Vector3(0, 0.0 if centre.z < milieu.y else 180.0, 0))) != null:
		return
	var couleurs := [Color("#5a5f66"), Color("#7a6a4e"), Color("#3c4046"), Color("#8a7f62")]
	for i in 4:
		var y := 0.1 + i * 0.62
		_lot(zone).boite(Vector3(longueur, 0.03, p), Fab.t_pos(centre + Vector3(0, y, 0)), metal)
		if i == 3:
			continue
		var n := int(longueur / 0.22)
		for k in n:
			if (k * 7 + i * 3) % 5 == 0:
				continue
			var c: Color = couleurs[(k + i) % couleurs.size()]
			var d := -longueur / 2 + 0.14 + k * 0.22
			_lot(zone).boite(Vector3(0.16, 0.3, p - 0.1), Fab.t_pos(centre + Vector3(d, y + 0.165, 0)), Fab.simple("bande_mag_%s" % c.to_html(false), c, 0.9))
	for s in [-1.0, 1.0]:
		_lot(zone).boite(Vector3(0.04, 2.1, p), Fab.t_pos(centre + Vector3(s * (longueur / 2 - 0.02), 1.05, 0)), metal)


## Refuge : deux joues, un toit, ouvert d'un côté ; le sol vert peint couvre exactement la surface
## protégée (refuge et bande devant l'ouverture), comme au sous-sol depuis la v38.
func _refuge(zone: String, r: Rect2, ouvert_a_l_est: bool) -> void:
	var paroi := Fab.simple("refuge_paroi", Color("#3e5a4c"), 0.7, 0.2)
	var x0: float = (ZONES[zone] as Rect2).position.x if ouvert_a_l_est else r.position.x
	var x1: float = r.end.x if ouvert_a_l_est else (ZONES[zone] as Rect2).end.x
	for zz in [r.position.y, r.end.y]:
		_bloc(zone, Vector3(x1 - x0, 2.2, 0.08), Vector3((x0 + x1) / 2, 1.1, zz), paroi)
	_lot(zone).boite(Vector3(x1 - x0, 0.06, r.size.y + 0.08), Fab.t_pos(Vector3((x0 + x1) / 2, 2.23, r.get_center().y)), paroi)
	var sol := abri_de(r, ouvert_a_l_est)
	_lot(zone).boite(Vector3(sol.size.x, 0.004, sol.size.y - 0.1), Fab.t_pos(Vector3(sol.get_center().x, 0.003, sol.get_center().y)), Fab.simple("refuge_sol", Color("#5f7f62"), 0.8))
	var bord := sol.end.x - 0.025 if ouvert_a_l_est else sol.position.x + 0.025
	_lot(zone).boite(Vector3(0.05, 0.006, sol.size.y - 0.1), Fab.t_pos(Vector3(bord, 0.004, sol.get_center().y)), Fab.simple("ligne_abri", Color("#cfe6c4"), 0.6))
	var face := r.end.x + 0.01 if ouvert_a_l_est else r.position.x - 0.01
	_ecrit("REFUGE", Vector3(face, 2.4, r.get_center().y), Vector3(0, 90 if ouvert_a_l_est else -90, 0), 40, 0.0011, Color("#2f5a3a"))


static func abri_de(r: Rect2, ouvert_a_l_est: bool) -> Rect2:
	if ouvert_a_l_est:
		return Rect2(r.position, r.size + Vector2(MARGE_OUVERTURE, 0))
	return Rect2(r.position - Vector2(MARGE_OUVERTURE, 0), r.size + Vector2(MARGE_OUVERTURE, 0))


func _sas_entree() -> void:
	var z := "sas_entree"
	_ecrit("LABORATOIRE L-04", Vector3(25.9 - 0.08, 2.6, 6.0), Vector3(0, -90, 0), 48, 0.0011, Color("#8d2f28"))
	for i in 5:
		_lot(z).boite(Vector3(0.08, 0.004, 0.2), Fab.t_pos(Vector3(25.4, 0.003, 5.2 + i * 0.4), Vector3(0, 30, 0)), Fab.simple("bande_jaune", Color("#b59a3a"), 0.8))
	_bandes(z, Vector3(22.6, 0, 6.0), 3.0, true)
	# Lecteur du sas, côté sous-sol, éteint : le retour se fait par le menu.
	_lot(z).boite(Vector3(0.05, 0.22, 0.16), Fab.t_pos(Vector3(22.12, 1.3, 7.05)), Fab.m_metal_brut())
	_ecrit("RETOUR PAR LE MENU\nCHAPITRE 4", Vector3(22.15, 1.75, 7.05), Vector3(0, 90, 0), 26, 0.0009, Color("#e9e2cf"))
	_ecrit("SAS L-04 — DÉCONTAMINATION TERMINÉE", Vector3(24.0, 2.55, 4.1), Vector3.ZERO, 30, 0.0009, Color("#22241f"))


func _couloir() -> void:
	var z := "couloir"
	# Panneaux de direction, à hauteur de lecture (1,35–1,65 m), sur les deux murs, entre la porte
	# blindée et les premières portes (X 26,35–28,05, la porte de l'accueil commence à 28,4).
	_lot(z).boite(Vector3(1.7, 0.5, 0.02), Fab.t_pos(Vector3(27.2, 1.5, 4.1)), Fab.simple("panneau_labo", Color("#e4e1d6"), 0.7))
	_ecrit("ACCUEIL ↑   RÉFÉRENCE →   ORIGINAUX →", Vector3(27.2, 1.55, 4.115), Vector3.ZERO, 26, 0.0008, Color("#22241f"))
	_ecrit("Consulter d'abord le poste de référence.", Vector3(27.2, 1.4, 4.115), Vector3.ZERO, 22, 0.0008, Color("#5a5f66"))
	_lot(z).boite(Vector3(1.7, 0.5, 0.02), Fab.t_pos(Vector3(27.2, 1.5, 7.9)), Fab.simple("panneau_labo", Color("#e4e1d6"), 0.7))
	_ecrit("PRÉPARATION ↓   CHAMBRE D'ESSAI →   NOYAU →", Vector3(27.2, 1.55, 7.885), Vector3(0, 180, 0), 26, 0.0008, Color("#22241f"))
	_ecrit("ZONE SÛRE — CIRCULATION", Vector3(43.85, 1.6, 4.75), Vector3(0, -90, 0), 30, 0.001, Color("#2f5a3a"))
	for i in 6:
		_lot(z).boite(Vector3(0.6, 0.004, 0.08), Fab.t_pos(Vector3(27.0 + i * 3.0, 0.003, 6.0)), Fab.simple("fleche_sol", Color("#9aa8a0"), 0.8))


func _accueil() -> void:
	var z := "accueil"
	# Comptoir, terminal de transfert, téléphone, paperasse, lampe crème.
	_bloc_modele(z, Vector3(3.0, 1.0, 0.6), Vector3(28.6, 0.5, 2.0), Fab.m_bois(), "ComptoirLabo", Fab.t_pos(Vector3(28.6, 0, 2.0)))
	etiquettes["terminal_accueil"] = _terminal(z, Vector3(27.2, 0, 0.6), 0.0, "L-04 :\nTRANSFERT EN ATTENTE")
	if decor.poser(z, "TelephoneBureau", Fab.t_pos(Vector3(29.4, 1.0, 2.0), Vector3(0, 180, 0))) == null:
		_lot(z).boite(Vector3(0.22, 0.08, 0.18), Fab.t_pos(Vector3(29.4, 1.04, 2.0)), Fab.simple("telephone", Color("#2a2c27"), 0.6))
	for i in 4:
		_lot(z).boite(Vector3(0.3, 0.012, 0.21), Fab.t_pos(Vector3(27.8 + i * 0.35, 1.006 + i * 0.002, 1.95), Vector3(0, 8 * i - 10, 0)), Fab.m_papier())
	if decor.poser(z, "PiedLampe", Fab.t_pos(Vector3(30.2, 1.0, 2.05))) == null:
		_lot(z).cylindre(0.12, 0.05, Fab.t_pos(Vector3(30.2, 1.03, 2.05)), Fab.simple("pied_lampe", Color("#3a3a33"), 0.6), 10)
	_lot(z).cylindre(0.16, 0.2, Fab.t_pos(Vector3(30.2, 1.35, 2.05)), Fab.emissif("abat_jour_creme", Color("#e8dcb5"), 0.9), 12)
	_bloc_modele(z, Vector3(0.5, 1.9, 0.4), Vector3(31.55, 0.95, 0.4), Fab.m_metal_vert(), "ArmoireEtroite", Fab.t_pos(Vector3(31.55, 0, 0.4)))
	_ecrit("REGISTRE DES TRANSFERTS", Vector3(29.0, 1.6, 0.12), Vector3.ZERO, 30, 0.0009, Color("#22241f"))


func _reference() -> void:
	var z := "reference"
	# Pupitre de phase au centre, deux logements au mur nord, comparateur à l'est.
	_pupitre(z, Vector3(35.0, 0, 1.9), 180.0, "RÉFÉRENCES\nNON SYNCHRONISÉES")
	var plaque := Fab.simple("logement", Color("#3f4541"), 0.6, 0.3)
	for k in 2:
		var x := 34.3 + k * 1.4
		_lot(z).boite(Vector3(0.36, 0.5, 0.06), Fab.t_pos(Vector3(x, 1.3, 0.12)), plaque)
		_ecrit(["ONDE — M51", "ANNEAU — M52"][k], Vector3(x, 1.65, 0.16), Vector3.ZERO, 32, 0.0011, Color("#22241f"))
	_lot(z).boite(Vector3(1.6, 0.9, 0.02), Fab.t_pos(Vector3(35.0, 2.2, 0.11)), Fab.simple("plaque_reference", Color("#d8d4c6"), 0.7))
	_ecrit("PLAQUE DE RÉFÉRENCE", Vector3(35.0, 2.56, 0.125), Vector3.ZERO, 36, 0.0012, Color("#22241f"))
	etiquettes["plaque_reference"] = _ecrit("", Vector3(35.0, 2.13, 0.125), Vector3.ZERO, 48, 0.0016, Color("#22241f"))
	etiquettes["comparateur"] = _terminal(z, Vector3(37.3, 0, 2.4), -90.0, "COMPARATEUR\n_ _ _")
	# Bureau de la référence : son tiroir (plaque M52) est dans labo_enigmes.gd.
	_bloc(z, Vector3(1.2, 0.75, 0.6), Vector3(33.0, 0.375, 3.3), Fab.m_bois())


func _originaux() -> void:
	var z := "originaux"
	_rayonnage(z, Vector3(41.0, 0, 0.4), 5.2)
	etiquettes["terminal_originaux"] = _terminal(z, Vector3(39.0, 0, 3.0), 90.0, "ARCHIVES MAGNÉTIQUES\nINSÉRER UN ORIGINAL")
	_bloc(z, Vector3(0.6, 0.75, 1.2), Vector3(43.4, 0.375, 2.6), Fab.m_bois())
	_ecrit("CONSERVATION DES ORIGINAUX", Vector3(41.0, 2.55, 0.66), Vector3.ZERO, 30, 0.0009, Color("#22241f"))


func _preparation() -> void:
	var z := "preparation"
	# Établi, batterie de recharge fictive, tablette ; silhouettes d'outillage au mur.
	_bloc_modele(z, Vector3(2.4, 0.9, 0.7), Vector3(28.0, 0.45, 12.45), Fab.simple("etabli", Color("#6b5d4a"), 0.85), "EtabliLabo", Fab.t_pos(Vector3(28.0, 0, 12.45)))
	_bloc_modele(z, Vector3(0.7, 1.2, 0.5), Vector3(31.4, 0.6, 12.5), Fab.simple("batterie_recharge", Color("#4f5a55"), 0.6, 0.3), "BatterieRecharge", Fab.t_pos(Vector3(31.4, 0, 12.5)))
	_ecrit("RECHARGE", Vector3(31.4, 1.35, 12.24), Vector3(0, 180, 0), 28, 0.0009, Color("#e9e2cf"))
	_lot(z).boite(Vector3(2.4, 1.0, 0.02), Fab.t_pos(Vector3(28.0, 1.7, 12.89)), Fab.simple("panneau_outils", Color("#c9c2a6"), 0.8))
	for i in 5:
		_lot(z).boite(Vector3(0.08, 0.5 - i * 0.05, 0.01), Fab.t_pos(Vector3(27.1 + i * 0.45, 1.7, 12.875)), Fab.simple("silhouette_outil", Color("#2a2c27"), 0.8))
	_bloc_modele(z, Vector3(0.5, 0.8, 1.4), Vector3(26.5, 0.4, 9.6), Fab.m_metal_vert(), "Desserte", Fab.t_pos(Vector3(26.5, 0, 9.6), Vector3(0, 90, 0)))
	_ecrit("TABLETTE", Vector3(26.76, 0.95, 9.6), Vector3(0, 90, 0), 24, 0.0008, Color("#22241f"))


func _essai() -> void:
	var z := "essai"
	_refuge(z, REFUGE_ESSAI, true)
	_pupitre(z, Vector3(32.75, 0, 9.2), 90.0, "TRACE : AUCUNE")
	# Cages de mesure vides (montants fins, rien de transparent superposé).
	var metal := Fab.m_metal_brut()
	for c in [Vector3(36.4, 0, 10.0), Vector3(36.4, 0, 12.0)]:
		if decor.poser(z, "CageMesure", Fab.t_pos(c)) == null:
			for dx in [-0.5, 0.5]:
				for dz in [-0.5, 0.5]:
					_lot(z).cylindre(0.02, 2.2, Fab.t_pos(c + Vector3(dx, 1.1, dz)), metal, 6)
			_lot(z).boite(Vector3(1.04, 0.04, 1.04), Fab.t_pos(c + Vector3(0, 2.2, 0)), metal)
		Fab.collision(monde, Vector3(1.0, 2.2, 1.0), c + Vector3(0, 1.1, 0))
	# Coffre du dossier D51 : sa caisse ; la porte et la serrure sont dans labo_enigmes.gd.
	_bloc(z, Vector3(0.8, 0.6, 0.5), Vector3(34.8, 0.3, 12.6), Fab.simple("coffre", Color("#5d6a62"), 0.5, 0.5))
	_ecrit("COFFRE — SESSION 17", Vector3(34.8, 0.75, 12.34), Vector3(0, 180, 0), 24, 0.0008, Color("#e9e2cf"))


func _noyau() -> void:
	var z := "noyau"
	_refuge(z, REFUGE_NOYAU, false)
	_pupitre(z, Vector3(43.25, 0, 9.3), -90.0, "CONSERVATEUR\nEN VEILLE")
	# L'appareil : métal anthracite, anneaux lumineux fixes (jamais de clignotement).
	var c := Vector3(40.0, 0, 11.2)
	if decor.poser(z, "Conservateur", Fab.t_pos(c, Vector3(0, 180, 0))) == null:
		_lot(z).cylindre(0.9, 0.3, Fab.t_pos(c + Vector3(0, 0.15, 0)), Fab.simple("socle_noyau", Color("#2e3133"), 0.5, 0.6), 20)
		_lot(z).cylindre(0.45, 2.3, Fab.t_pos(c + Vector3(0, 1.45, 0)), Fab.simple("colonne_noyau", Color("#3a3d40"), 0.45, 0.6), 16)
	# Les anneaux lumineux (fixes, jamais de clignotement) sont dans labo_enigmes.gd : ils changent
	# de forme et de couleur avec la phase du noyau.
	Fab.collision(monde, Vector3(1.8, 2.6, 1.8), c + Vector3(0, 1.3, 0))
	etiquettes["conservateur"] = _ecrit("CONSERVATEUR P-51 — EN VEILLE", Vector3(40.0, 2.75, 12.89), Vector3(0, 180, 0), 30, 0.0009, Color("#e9e2cf"))
	etiquettes["console_sortie"] = _terminal(z, Vector3(38.6, 0, 9.0), 90.0, "CONSOLE DE SORTIE\nCOPIE INDISPONIBLE")


func _sas_sortie() -> void:
	var z := "sas_sortie"
	_bandes(z, Vector3(46.0, 0, 6.0), 3.4, true)
	# Signal de porte : rouge, vert une fois L51 validée (le lecteur est dans labo_enigmes.gd).
	var signal_porte := Fab.boite(self, Vector3(0.12, 0.12, 0.02), Vector3(46.0, 2.6, 4.11), Fab.emissif("signal_rouge", Color("#8d2f28"), 1.2))
	signal_porte.layers = COUCHES[z]
	signal_porte.name = "SignalSortie"
	_ecrit("SORTIE DE SERVICE — ACCÈS RESTREINT", Vector3(46.0, 2.35, 4.11), Vector3.ZERO, 26, 0.0009, Color("#22241f"))


## Accessoires de plus (v60), dans un lieu sûr et loin des objets des énigmes.
func _details() -> void:
	if decor.poser("preparation", "BouteillesGaz", Fab.t_pos(Vector3(31.7, 0, 9.8), Vector3(0, -90, 0))) != null:
		Fab.collision(monde, Vector3(0.32, 1.55, 0.82), Vector3(31.7, 0.775, 9.8))


# =========================================================================
# Lumières : un éclairage principal par lieu, aucune ombre ajoutée, aucun clignotement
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


func _lumieres() -> void:
	_neon("sas_entree", Vector3(24.0, 2.7, 6.0), Color("#d9d6c8"), 0.9, 4.5)
	for x in [28.5, 34.5, 40.5]:
		_neon("couloir", Vector3(x, 2.7, 6.0), Color("#c8d6d9"), 0.8, 5.5)
	_lampe("accueil", Vector3(29.0, 2.5, 1.8), Color("#f0dfb8"), 1.0, 5.5)
	_neon("reference", Vector3(35.0, 2.7, 1.9), Color("#dfe4e8"), 0.95, 5.0)
	_lampe("originaux", Vector3(41.0, 2.4, 2.2), Color("#efe3c6"), 0.85, 5.0)
	_neon("preparation", Vector3(29.0, 2.7, 10.5), Color("#f2ead2"), 1.1, 6.0)
	_neon("essai", Vector3(35.8, 2.7, 10.6), Color("#c2cfe0"), 0.8, 5.5)
	_lampe("essai", Vector3(33.4, 2.0, 9.2), Color("#7fae86"), 0.55, 2.6)
	_lampe("noyau", Vector3(40.0, 2.6, 10.8), Color("#8fb4c2"), 0.9, 6.0)
	_lampe("noyau", Vector3(42.8, 2.0, 9.3), Color("#7fae86"), 0.55, 2.6)
	_neon("sas_sortie", Vector3(46.0, 2.7, 6.0), Color("#eef0f0"), 0.9, 4.5)


# =========================================================================
# Règles de déplacement, zones, sauvegarde
# =========================================================================

static func nom_zone(p: Vector3) -> String:
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E / 2).has_point(Vector2(p.x, p.z)):
			return z
	return ""


static func abri(nom: String) -> Rect2:
	return abri_de(REFUGE_ESSAI, true) if nom == "essai" else abri_de(REFUGE_NOYAU, false)


static func zone_protegee(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	return abri("essai").has_point(q) or abri("noyau").has_point(q)


static func zone_sure(p: Vector3) -> bool:
	return nom_zone(p) in ZONES_SURES or zone_protegee(p)


static func ancre_valide(id: String) -> bool:
	if not ANCRES.has(id):
		return false
	for d in ANCRES[id]["conditions"]:
		if not Jeu.a(d):
			return false
	return true


## Où reprendre : [position, cap]. L'entrée si le point n'est pas valide ou encombré.
func ancre_reprise(id: String) -> Array:
	if id == "labo_entree" or not ancre_valide(id):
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
		"sas_entree":
			return true
		"sas_sortie":
			return porte_ouverte("sortie")
	if not ZONES.has(zone):
		return false
	# Le couloir et les salles : derrière la porte blindée.
	if not blindee_ouverte:
		return false
	return zone == "couloir" or porte_ouverte(zone)


## Destination de téléportation permise : dans un lieu accessible, à 15 cm des murs, ou sur
## le seuil d'une porte ouverte (ou de la porte blindée ouverte).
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
	if blindee_ouverte and absf(p.x - 26.0) < E / 2 + 0.2 and absf(p.z - 6.0) < L_BLINDEE / 2 - 0.15:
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


## Les mains VR ne prennent rien dans le tiroir de la référence ni dans le coffre fermés.
func dans_meuble_ferme(p: Vector3) -> bool:
	return enigmes != null and enigmes.dans_meuble_ferme(p)


## Fin du chapitre ou changement de niveau : plus d'animation, de voix ni de gag.
func arreter_narration() -> void:
	if _tween_blindee != null and _tween_blindee.is_valid():
		_tween_blindee.kill()
	if enigmes != null:
		enigmes.arreter_tout()
	if extras != null:
		extras.arreter_tout()
	if rencontres != null:
		rencontres.arreter_tout()
	if stabilisateur != null:
		stabilisateur.arreter_tout()


func etat_pieces() -> Dictionary:
	var d: Dictionary = enigmes.etat_pieces() if enigmes != null else {}
	if extras != null:
		d.merge(extras.etat_pieces())
	if stabilisateur != null:
		d.merge(stabilisateur.etat_pieces())
	return d


static func pieces_valides(d) -> bool:
	return EnigmesLabo.pieces_valides(d) and ExtrasLabo.pieces_valides(d) and Stabilisateur.pieces_valides(d)


## Remet le laboratoire dans l'état de la partie relue, sans son ni animation. La porte blindée
## est ouverte une fois l'arrivée passée ; sinon l'introduction l'ouvre.
func restaurer_etat() -> void:
	regler_blindee(Jeu.intro_terminee, false)
	enigmes.restaurer_etat()
	extras.restaurer_etat()
	stabilisateur.restaurer_etat()
	rencontres.restaurer_etat()
	ceinture.restaurer()
	if Jeu.a("chapitre_6"):
		chapitre_fini = true
		Jeu.figer_bilan()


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


## Avant d'écrire la reprise d'une défaite (v41) : salles des rencontres non résolues en APRÈS.
func preparer_reprise() -> void:
	if rencontres != null:
		rencontres.preparer_reprise()


## Fin du chapitre 5 (E40) : le corps entier dans le sas de sortie, porte ouverte par L51. Une
## seule fois : N56, voix et gags arrêtés, rapport figé, chapitre_6, sauvegarde.
func franchir_seuil() -> void:
	if chapitre_fini or not porte_ouverte("sortie") or not Jeu.a("s5_l51_valide"):
		return
	chapitre_fini = true
	arreter_narration()
	Jeu.ajouter_note("N56", EnigmesLabo.TITRE_N56, EnigmesLabo.TEXTE_N56)
	Jeu.figer_bilan()
	Jeu.poser("chapitre_6")
	Jeu.point_controle = "chapitre_6"
	Jeu.sauvegarder()
	fin_chapitre.emit()


# =========================================================================
# Objets à prendre (comme au sous-sol)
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
