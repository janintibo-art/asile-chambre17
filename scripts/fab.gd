class_name Fab
extends RefCounted
## Fabrique : matériaux procéduraux, maillages et regroupement des maillages statiques
## (un seul appel de rendu par matériau pour tout le décor fixe).

static var bruit: NoiseTexture2D
static var _shader_usure: Shader
static var _cache_mat: Dictionary = {}

const VERT := Color("#66776C")
const IVOIRE := Color("#C3BBA5")
const METAL := Color("#606665")
const ROUILLE := Color("#754935")
const AMBRE := Color("#C79B57")
const NUIT := Color("#263C4D")


static func init() -> void:
	if bruit != null:
		return
	var fn := FastNoiseLite.new()
	fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn.frequency = 0.012
	fn.fractal_octaves = 5
	fn.seed = 17
	bruit = NoiseTexture2D.new()
	bruit.width = 512
	bruit.height = 512
	bruit.seamless = true
	bruit.generate_mipmaps = true
	bruit.noise = fn
	_shader_usure = load("res://shaders/usure.gdshader")


## Matériau usé paramétrable (mur, métal peint, bois, tissu...).
static func usure(cle: String, p: Dictionary) -> ShaderMaterial:
	if _cache_mat.has(cle):
		return _cache_mat[cle]
	init()
	var m := ShaderMaterial.new()
	m.shader = _shader_usure
	m.set_shader_parameter("bruit", bruit)
	for k in p:
		m.set_shader_parameter(k, p[k])
	_cache_mat[cle] = m
	return m


static func simple(cle: String, couleur: Color, rugosite := 0.8, metal := 0.0) -> StandardMaterial3D:
	if _cache_mat.has(cle):
		return _cache_mat[cle]
	var m := StandardMaterial3D.new()
	m.albedo_color = couleur
	m.roughness = rugosite
	m.metallic = metal
	_cache_mat[cle] = m
	return m


static func emissif(cle: String, couleur: Color, energie := 1.0) -> StandardMaterial3D:
	if _cache_mat.has(cle):
		return _cache_mat[cle]
	var m := StandardMaterial3D.new()
	m.albedo_color = couleur
	m.emission_enabled = true
	m.emission = couleur
	m.emission_energy_multiplier = energie
	_cache_mat[cle] = m
	return m


static func shader_mat(chemin: String) -> ShaderMaterial:
	init()
	var m := ShaderMaterial.new()
	m.shader = load(chemin)
	if m.shader.get_shader_uniform_list().any(func(u): return u["name"] == "bruit"):
		m.set_shader_parameter("bruit", bruit)
	return m


# Matériaux nommés de la chambre --------------------------------------------

static func m_mur() -> ShaderMaterial:
	return usure("mur", {"couleur": Color("#8a978c"), "couleur_bande": Color("#55655b"), "hauteur_bande": 1.15,
		"couleur_ecaille": Color("#b7b09c"), "ecaillage": 1.0, "seuil_ecaille": 0.67, "coulures": 0.7,
		"salete": 0.5, "echelle": 0.42, "rugosite": 0.88, "contraste": 0.16})

static func m_plafond() -> ShaderMaterial:
	return usure("plafond", {"couleur": Color("#a9ab9f"), "couleur_ecaille": Color("#cfccbf"), "ecaillage": 1.0,
		"seuil_ecaille": 0.69, "salete": 0.55, "echelle": 0.5, "rugosite": 0.92, "contraste": 0.12})

static func m_metal_peint() -> ShaderMaterial:
	return usure("metal_peint", {"couleur": Color("#bdb9aa"), "couleur_ecaille": Color("#6a6f6b"), "ecaillage": 1.0,
		"seuil_ecaille": 0.725, "rouille": 0.35, "salete": 0.3, "echelle": 2.0, "rugosite": 0.55, "metal": 0.15,
		"contraste": 0.1, "espace_local": true})

static func m_metal_vert() -> ShaderMaterial:
	return usure("metal_vert", {"couleur": Color("#7f8f83"), "couleur_ecaille": Color("#5b605d"), "ecaillage": 1.0,
		"seuil_ecaille": 0.71, "rouille": 0.4, "salete": 0.3, "echelle": 2.0, "rugosite": 0.5, "metal": 0.2,
		"contraste": 0.1, "espace_local": true})

static func m_metal_brut() -> ShaderMaterial:
	return usure("metal_brut", {"couleur": Color("#8a908e"), "rouille": 0.3, "salete": 0.25, "echelle": 3.0,
		"rugosite": 0.42, "metal": 0.6, "contraste": 0.12, "espace_local": true})

static func m_poubelle() -> ShaderMaterial:
	return usure("poubelle", {"couleur": Color("#5d6a64"), "couleur_ecaille": Color("#8d918b"), "ecaillage": 1.0,
		"seuil_ecaille": 0.68, "rouille": 0.45, "salete": 0.45, "echelle": 3.0, "rugosite": 0.6, "metal": 0.3,
		"contraste": 0.1, "espace_local": true})

static func m_bois() -> ShaderMaterial:
	return usure("bois", {"couleur": Color("#5c4030"), "couleur_ecaille": Color("#7d5d43"), "ecaillage": 0.7,
		"seuil_ecaille": 0.70, "salete": 0.2, "echelle": 1.6, "etirement": Vector3(0.22, 1.0, 7.0),
		"rugosite": 0.6, "contraste": 0.35, "espace_local": true})

static func m_tissu() -> ShaderMaterial:
	return usure("tissu", {"couleur": Color("#8b8d89"), "salete": 0.45, "echelle": 3.0, "rugosite": 0.95,
		"specularite": 0.2, "contraste": 0.15, "espace_local": true})

static func m_tissu_fonce() -> ShaderMaterial:
	return usure("tissu_fonce", {"couleur": Color("#55595a"), "salete": 0.35, "echelle": 3.0, "rugosite": 0.97,
		"specularite": 0.15, "contraste": 0.15, "espace_local": true})

static func m_matelas() -> ShaderMaterial:
	return usure("matelas", {"couleur": Color("#a9a590"), "salete": 0.6, "echelle": 2.5, "rugosite": 0.95,
		"couleur_sale": Color("#6e5f45"), "specularite": 0.2, "contraste": 0.12, "espace_local": true})

static func m_ceramique() -> ShaderMaterial:
	return usure("ceramique", {"couleur": Color("#dad6c8"), "salete": 0.4, "rouille": 0.15, "echelle": 3.0,
		"rugosite": 0.15, "specularite": 0.6, "contraste": 0.06})

static func m_papier() -> StandardMaterial3D:
	return simple("papier", Color("#d6ceb4"), 0.95)

static func m_noir() -> StandardMaterial3D:
	return simple("noir", Color("#0d0f10"), 0.9)


# Regroupement des maillages statiques ---------------------------------------

class Lot:
	var outils: Dictionary = {}

	func ajouter(maillage: Mesh, t: Transform3D, mat: Material, surface := 0) -> void:
		if not outils.has(mat):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			outils[mat] = st
		(outils[mat] as SurfaceTool).append_from(maillage, surface, t)

	## Ajoute au décor fixe un meuble de modeles/meubles.glb (chaque matériau rejoint son lot).
	func modele(nom: String, t := Transform3D.IDENTITY) -> void:
		var m := Fab.modele(nom)
		if m == null:
			push_warning("Modèle 3D absent : " + nom)
			ManifesteModeles.signaler(FICHIER_MODELES, nom)
			return
		for s in m.get_surface_count():
			ajouter(m, t, Fab.materiau_nomme(Fab.nom_surface(m, s)), s)

	func boite(taille: Vector3, t: Transform3D, mat: Material) -> void:
		var b := BoxMesh.new()
		b.size = taille
		ajouter(b, t, mat)

	func cylindre(rayon: float, hauteur: float, t: Transform3D, mat: Material, cotes := 12) -> void:
		var c := CylinderMesh.new()
		c.top_radius = rayon
		c.bottom_radius = rayon
		c.height = hauteur
		c.radial_segments = cotes
		c.rings = 1
		ajouter(c, t, mat)

	func valider(parent: Node3D, nom := "Lot", couches := 1) -> void:
		var i := 0
		for mat in outils:
			var st: SurfaceTool = outils[mat]
			var mi := MeshInstance3D.new()
			mi.name = "%s_%d" % [nom, i]
			mi.mesh = st.commit()
			mi.material_override = mat
			mi.layers = couches
			parent.add_child(mi)
			i += 1
		outils.clear()


# Meubles en 3D (modeles/meubles.glb, fabriqués par outils/modeles/meubles.py) -----

const FICHIER_MODELES := "res://modeles/meubles.glb"
const NOMS_MODELES := ["Lit", "Matelas", "Couverture", "Oreiller", "TableDeNuit", "Tiroir", "Armoire",
	"PorteArmoireNord", "PorteArmoireSud", "Vetements", "Lavabo", "Bureau", "Chaise",
	"Porte", "CadrePorte", "Fenetre", "Radiateur", "Poubelle", "LampeChevet", "AbatJour", "Ampoule",
	"Horloge", "AiguilleHeures", "AiguilleMinutes", "Tableau", "Panneau", "Cache", "Vis", "Logement",
	"Digicode", "Touche", "HautParleur", "Reglette",
	# Petits objets à prendre (v13)
	"Pile", "Cle", "Tournevis", "Fusible", "LampeUV", "Carton1", "Carton2", "BoitePetite", "Flacon",
	"Livre1", "Livre2", "Carnet", "Gobelet", "Serviette", "LingePlie", "PapierFroisse",
	# Gags (v14)
	"PlateauRepas", "BolRepas", "Ragout", "Flaque", "CartonLourd",
	# Gags (v16)
	"Croisillon", "BoitierAppel", "BoutonAppel", "Poulet"]
## Matériaux unis des petites pièces : [couleur, rugosité, métal] (mêmes clés que dans chambre.gd).
const SIMPLES := {
	"chrome": [Color("#b4b8b7"), 0.25, 1.0], "caoutchouc": [Color("#1b1b1a"), 0.9, 0.0],
	"blouse": [Color("#b9b8ad"), 0.95, 0.0], "judas": [Color("#1c2126"), 0.2, 0.6],
	"cadran": [Color("#ddd6c2"), 0.6, 0.0], "dos_horloge": [Color("#3b342b"), 0.9, 0.0],
	"mouvement": [Color("#1c1d1f"), 0.55, 0.0], "aiguille": [Color("#121212"), 0.5, 0.0],
	"carton": [Color("#5a4b3a"), 0.95, 0.0], "socle": [Color("#3a3226"), 0.7, 0.0],
	"repere": [Color("#d84a1b"), 0.6, 0.0], "cable_r": [Color("#7a2a22"), 0.7, 0.0],
	"cable_n": [Color("#1f2a3a"), 0.7, 0.0], "fond_panneau": [Color("#141615"), 0.8, 0.0],
	"jaune": [Color("#c9a227"), 0.6, 0.0], "boitier": [Color("#2a2d2c"), 0.5, 0.4],
	"ecran_fond": [Color("#0b120d"), 0.3, 0.0], "touche": [Color("#8f8c80"), 0.5, 0.2],
	"hp": [Color("#3d403d"), 0.6, 0.3], "plastique": [Color("#d6d1c2"), 0.5, 0.0],
	"abat": [Color("#56614f"), 0.8, 0.0], "ampoule": [Color("#6b6355"), 0.4, 0.0],
	# Petits objets (v13)
	"pile_verte": [Color("#2d6b3f"), 0.45, 0.2], "pile_noire": [Color("#151515"), 0.4, 0.1],
	"pile_or": [Color("#c9a040"), 0.35, 0.8], "laiton": [Color("#c9a45a"), 0.35, 0.55],
	"laiton_sombre": [Color("#6e5528"), 0.5, 0.5], "manche": [Color("#8c2a1e"), 0.35, 0.0],
	"fusible_corps": [Color("#ddd5bf"), 0.6, 0.0], "lampe_corps": [Color("#2a2d2f"), 0.5, 0.3],
	"lampe_tete": [Color("#3b3f42"), 0.35, 0.7], "carton_clair": [Color("#8a6f4d"), 0.95, 0.0],
	"carton_fonce": [Color("#7a6043"), 0.95, 0.0], "carton_ombre": [Color("#3d3022"), 0.95, 0.0],
	"scotch": [Color("#b8a678"), 0.35, 0.0], "flacon": [Color("#4a2a12"), 0.12, 0.0],
	"etiquette": [Color("#e3dcc5"), 0.9, 0.0], "bouchon": [Color("#e9e5d8"), 0.5, 0.0],
	"pages": [Color("#e6dfc9"), 0.95, 0.0], "livre1": [Color("#5a2a22"), 0.8, 0.0],
	"livre2": [Color("#2b3d4f"), 0.8, 0.0], "carnet": [Color("#6b6650"), 0.85, 0.0],
	"email": [Color("#e8e4d6"), 0.3, 0.0], "email_bord": [Color("#1f2f4a"), 0.3, 0.0],
	"email_eclat": [Color("#1a1714"), 0.8, 0.0], "serviette": [Color("#cfc8b6"), 0.98, 0.0],
	"lisere": [Color("#8c2f2a"), 0.9, 0.0], "serviette_pli": [Color("#b3ac9b"), 0.98, 0.0],
	# Gags (v14) : le ragoût et la flaque brillent un peu (gras, mouillé)
	"plateau": [Color("#4f6170"), 0.45, 0.0], "pain": [Color("#a0733f"), 0.85, 0.0],
	"pain_mie": [Color("#cdb88c"), 0.95, 0.0], "mouche": [Color("#0b0b0b"), 0.35, 0.0],
	"aile": [Color("#5a5f62"), 0.2, 0.0], "bol": [Color("#d8ccb0"), 0.4, 0.0],
	"bol_bord": [Color("#66806b"), 0.4, 0.0], "ragout": [Color("#6e6b52"), 0.3, 0.0],
	"ragout_morceau": [Color("#5a4636"), 0.55, 0.0], "ragout_vert": [Color("#708a3b"), 0.35, 0.0],
	"os": [Color("#d9d0b8"), 0.6, 0.0], "gras": [Color("#a39a6a"), 0.12, 0.0],
	"vomi": [Color("#9c8a4e"), 0.12, 0.0], "vomi_morceau": [Color("#6e5a3a"), 0.3, 0.0],
	"carton_lourd": [Color("#7d6444"), 0.95, 0.0],
	# Gags (v16)
	"verre_orange": [Color("#ff8c26"), 0.2, 0.0], "rouge_appel": [Color("#c01510"), 0.35, 0.0],
	"jaune_poulet": [Color("#f2cc30"), 0.45, 0.0], "orange_bec": [Color("#f27314"), 0.45, 0.0],
}
static var _modeles: Dictionary = {}


static func modele(nom: String) -> Mesh:
	if _modeles.is_empty():
		var scene := load(FICHIER_MODELES) as PackedScene
		if scene != null:
			var racine := scene.instantiate()
			for n in racine.find_children("*", "MeshInstance3D", true, false):
				_modeles[String(n.name)] = (n as MeshInstance3D).mesh
			racine.free()
	return _modeles.get(nom)


static func nom_surface(m: Mesh, s: int) -> String:
	var mat := m.surface_get_material(s)
	return mat.resource_name if mat != null else ""


## Les modèles portent des noms de matériaux : on les remplace par les matériaux usés du jeu.
static func materiau_nomme(nom: String) -> Material:
	match nom:
		"metal_peint": return m_metal_peint()
		"metal_vert": return m_metal_vert()
		"metal_brut": return m_metal_brut()
		"bois": return m_bois()
		"tissu": return m_tissu()
		"tissu_fonce": return m_tissu_fonce()
		"matelas": return m_matelas()
		"ceramique": return m_ceramique()
		"poubelle": return m_poubelle()
		"papier": return m_papier()
	if SIMPLES.has(nom):
		var p: Array = SIMPLES[nom]
		return simple(nom, p[0], p[1], p[2])
	return m_noir()


## Pièce mobile (matelas, tiroir, porte...) : le modèle suit son nœud parent.
static func instance_modele(parent: Node3D, nom: String, pos := Vector3.ZERO, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nom
	habiller(mi, nom)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func habiller(mi: MeshInstance3D, nom: String) -> bool:
	var m := modele(nom)
	if m == null:
		push_warning("Modèle 3D absent : " + nom)
		ManifesteModeles.signaler(FICHIER_MODELES, nom)
		return false
	mi.mesh = m
	mi.material_override = null
	for s in m.get_surface_count():
		mi.set_surface_override_material(s, materiau_nomme(nom_surface(m, s)))
	return true


# Aides géométriques ---------------------------------------------------------

## Contour d'une étoile à cinq branches (pointe en haut), centré sur l'origine.
static func points_etoile(r_ext: float, r_int: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 10:
		var r := r_ext if k % 2 == 0 else r_int
		var a := -PI / 2 + k * PI / 5
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts


## Étoile plate (plan XY, face vers +Z) pour la 3D.
static func maillage_etoile(r_ext: float, r_int: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts := points_etoile(r_ext, r_int)
	for k in pts.size():
		var a := pts[k]
		var b := pts[(k + 1) % pts.size()]
		# Y vers le haut en 3D (le contour 2D a Y vers le bas)
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(Vector3(b.x, -b.y, 0))
		st.add_vertex(Vector3(a.x, -a.y, 0))
	return st.commit()


static func t_pos(p: Vector3, rot_deg := Vector3.ZERO) -> Transform3D:
	var b := Basis.from_euler(Vector3(deg_to_rad(rot_deg.x), deg_to_rad(rot_deg.y), deg_to_rad(rot_deg.z)))
	return Transform3D(b, p)


static func boite(parent: Node3D, taille: Vector3, pos: Vector3, mat: Material, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = taille
	mi.mesh = b
	mi.material_override = mat
	mi.transform = t_pos(pos, rot_deg)
	parent.add_child(mi)
	return mi


static func cylindre(parent: Node3D, rayon: float, hauteur: float, pos: Vector3, mat: Material, rot_deg := Vector3.ZERO, cotes := 16) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = rayon
	c.bottom_radius = rayon
	c.height = hauteur
	c.radial_segments = cotes
	c.rings = 1
	mi.mesh = c
	mi.material_override = mat
	mi.transform = t_pos(pos, rot_deg)
	parent.add_child(mi)
	return mi


static func texte(parent: Node3D, contenu: String, pos: Vector3, taille_police := 32, taille_pixel := 0.001, rot_deg := Vector3.ZERO, couleur := Color("#1b1712")) -> Label3D:
	var l := Label3D.new()
	l.text = contenu
	l.font_size = taille_police
	l.pixel_size = taille_pixel
	l.modulate = couleur
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.transform = t_pos(pos, rot_deg)
	parent.add_child(l)
	return l


## Couche visuelle 2 : interface et mains VR (exclues de la sonde de réflexion).
const COUCHE_INTERFACE := 2

static func couche(n: Node, valeur: int) -> void:
	if n is VisualInstance3D:
		(n as VisualInstance3D).layers = valeur
	for c in n.get_children():
		couche(c, valeur)


## Collision boîte statique.
static func collision(corps: CollisionObject3D, taille: Vector3, pos: Vector3, rot_deg := Vector3.ZERO) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = taille
	cs.shape = b
	cs.transform = t_pos(pos, rot_deg)
	corps.add_child(cs)
	return cs
