class_name CourSilence
extends Node3D
## Chapitre 7 : « La cour du silence », premier chapitre de l'acte II, en extérieur (v52 : les lieux,
## les passages et la campagne à sept chapitres ; énigmes E49–E56 en v53, rencontres D-71 et G-71 et
## l'outil O71 en v54, graphisme et mesures en v55).
##
## Le joueur reprend dans le sas de la cour du chapitre 6, reconstruit tel qu'il était (porte de
## l'atelier condamnée derrière lui, retour par le menu). La porte de service s'ouvre sur un porche,
## une allée d'arrivée, puis le parvis : au nord la serre et le kiosque de secours, au sud la
## maintenance et le relais de données, à l'est le jardin de surveillance (grille fermée), l'approche
## et le sas du pavillon condamné. Le portail principal reste condamné.
## Repère : celui de la sortie de service prolongé vers l'est (plan.json du dossier). X vers l'est,
## Z vers le sud, Y vers le haut, en mètres ; emprise X 66–144, Z -8–39 ; murs et clôtures de 18 cm
## centrés sur les limites du plan.
##
## Même contrat que SortieService : destination_permise, dans_limites, dans_meuble_ferme,
## etat_pieces, pieces_valides, restaurer_etat, arreter_narration, franchir_seuil, refus_fin,
## position_joueur, zone_sure, ancre_reprise, ancre_valide, volume_libre, signal fin_chapitre.

const E := 0.18
## Hauteur des bâtiments (sas, porche, serre, kiosque, maintenance, relais, sas du pavillon).
const H := 3.0
## Mur haut du périmètre et clôtures entre deux lieux extérieurs.
const H_MUR := 3.4
const H_CLOTURE := 2.4
const H_PORTE := 2.15
## Ouverture large d'un bâtiment (le porche) : linteau à 2,6 m.
const H_BAIE := 2.6
const L_PORTE := 1.4
const L_MODELE := 1.10
## Plus haut qu'un joueur debout n'atteint jamais (limites des objets).
const H_LIMITE := 4.0
const DEPART := Vector3(69.0, 0.0, 10.5)
const CAP_DEPART := -PI / 2
const HAUT_PARLEUR := Vector3(69.0, 2.75, 8.4)
## Emprise de tout le chapitre (sas compris), en axes du plan.
const EMPRISE := Rect2(66.0, -8.0, 78.0, 47.0)

## Les treize lieux du plan (axes des limites, [xmin, zmin] et taille). L'intérieur d'un lieu est ce
## rectangle rétréci d'une demi-épaisseur de mur (interieur()).
const ZONES := {
	"sas_labo": Rect2(66, 8, 6, 5),
	"porche": Rect2(72, 8, 4, 5),
	"allee_arrivee": Rect2(76, 4, 6, 13),
	"parvis": Rect2(82, 4, 28, 21),
	"allee_nord": Rect2(82, 0, 28, 4),
	"serre": Rect2(86, -8, 15, 8),
	"kiosque": Rect2(102, -8, 8, 8),
	"allee_sud": Rect2(82, 25, 28, 4),
	"maintenance": Rect2(84, 29, 14, 10),
	"relais": Rect2(99, 29, 11, 10),
	"jardin": Rect2(110, 4, 16, 21),
	"approche_pavillon": Rect2(126, 4, 12, 21),
	"sas_pavillon": Rect2(138, 11, 6, 7),
}
## Lieux couverts : murs de bâtiment et toit. Les autres sont à ciel ouvert.
const BATIMENTS := ["sas_labo", "porche", "serre", "kiosque", "maintenance", "relais", "sas_pavillon"]
## Seul le jardin de surveillance accueillera des rencontres (v54) ; son refuge reste sûr.
const ZONES_SURES := ["sas_labo", "porche", "allee_arrivee", "parvis", "allee_nord", "serre", "kiosque",
	"allee_sud", "maintenance", "relais", "approche_pavillon", "sas_pavillon"]
## Refuge du jardin (dossier) : ouvert à l'ouest (grille du parvis) et à l'est (vers le jardin).
const REFUGE := Rect2(110.09, 12.0, 4.41, 5.0)
const MARGE_OUVERTURE := 0.35
## Obstacles du jardin (solides).
const OBSTACLES := {"massif": Rect2(118, 12, 4, 5), "haie": Rect2(115, 5.5, 3, 1)}
## Fin du chapitre : le corps entier dans la zone finale du sas du pavillon.
const ZONE_FINALE := Rect2(139.0, 11.3, 4.6, 6.4)
## Contrat du seuil (comme au chapitre 6, A10-02) : centre du corps à cette marge dans la zone finale
## (rayon de la plus grosse capsule du joueur).
const MARGE_SEUIL := 0.25
## Repères du plan (dossier, points_xz), pour les énigmes et les rencontres à venir.
const POINTS := {
	"panneau_N71": Vector2(74.5, 10.5), "plan_N72": Vector2(86.5, 12), "coffret": Vector2(108, 12),
	"M71": Vector2(90, -5), "kiosque_A71": Vector2(105, -4), "M72": Vector2(89, 34), "O71": Vector2(93, 35),
	"relais_A72": Vector2(105, 34), "pupitre_refuge": Vector2(112, 13), "D71": Vector2(120, 8),
	"G71": Vector2(121, 21), "quai_G71": Vector2(124, 22.5), "pupitre_B71": Vector2(131, 12),
	"lecteur_B71": Vector2(137.3, 14.5), "seuil_fin": Vector2(141, 14.5),
}

## Passages entre les lieux (liaisons du plan). « par » : porte ou grille qui le ferme ("" : libre).
## Le passage est dans un mur le long de Z (« x ») ou le long de X (« z »).
const LIAISONS := [
	{"de": "sas_labo", "vers": "porche", "centre": Vector2(72, 10.5), "largeur": 1.4, "par": "service"},
	{"de": "porche", "vers": "allee_arrivee", "centre": Vector2(76, 10.5), "largeur": 4.0, "par": ""},
	{"de": "allee_arrivee", "vers": "parvis", "centre": Vector2(82, 10.5), "largeur": 4.0, "par": ""},
	{"de": "parvis", "vers": "allee_nord", "centre": Vector2(88, 4), "largeur": 3.0, "par": ""},
	{"de": "parvis", "vers": "allee_nord", "centre": Vector2(106, 4), "largeur": 2.4, "par": "raccourci_nord"},
	{"de": "allee_nord", "vers": "serre", "centre": Vector2(93.5, 0), "largeur": 1.4, "par": "serre"},
	{"de": "allee_nord", "vers": "kiosque", "centre": Vector2(106, 0), "largeur": 1.4, "par": "kiosque"},
	{"de": "parvis", "vers": "allee_sud", "centre": Vector2(88, 25), "largeur": 3.0, "par": ""},
	{"de": "parvis", "vers": "allee_sud", "centre": Vector2(106, 25), "largeur": 2.4, "par": "raccourci_sud"},
	{"de": "allee_sud", "vers": "maintenance", "centre": Vector2(91, 29), "largeur": 1.4, "par": "maintenance"},
	{"de": "allee_sud", "vers": "relais", "centre": Vector2(104.5, 29), "largeur": 1.4, "par": "relais"},
	{"de": "parvis", "vers": "jardin", "centre": Vector2(110, 14.5), "largeur": 2.4, "par": "jardin"},
	{"de": "jardin", "vers": "approche_pavillon", "centre": Vector2(126, 14.5), "largeur": 2.4, "par": "approche"},
	{"de": "approche_pavillon", "vers": "sas_pavillon", "centre": Vector2(138, 14.5), "largeur": 1.4, "par": "pavillon"},
]
## Portes à vantail. angle 0 : s'ouvre vers le nord ; 180 : vers le sud ; -90 : vers l'est ; 90 :
## vers l'ouest. La plaque est du côté « de ». « condamnee » : devant un mur plein, jamais ouverte.
const PORTES := {
	"service": {"de": "sas_labo", "vers": "porche", "centre": Vector3(72, 0, 10.5), "angle": -90.0, "plaque": "SORTIE — COUR DE SERVICE", "etat": "verrouillee"},
	"serre": {"de": "allee_nord", "vers": "serre", "centre": Vector3(93.5, 0, 0), "angle": 0.0, "plaque": "SERRE", "etat": "ouverte"},
	"kiosque": {"de": "allee_nord", "vers": "kiosque", "centre": Vector3(106, 0, 0), "angle": 0.0, "plaque": "KIOSQUE DE SECOURS", "etat": "ouverte"},
	"maintenance": {"de": "allee_sud", "vers": "maintenance", "centre": Vector3(91, 0, 29), "angle": 180.0, "plaque": "MAINTENANCE", "etat": "ouverte"},
	"relais": {"de": "allee_sud", "vers": "relais", "centre": Vector3(104.5, 0, 29), "angle": 180.0, "plaque": "RELAIS DE DONNÉES", "etat": "ouverte"},
	"pavillon": {"de": "approche_pavillon", "vers": "sas_pavillon", "centre": Vector3(138, 0, 14.5), "angle": -90.0, "plaque": "PAVILLON — SAS", "etat": "verrouillee"},
	"atelier": {"de": "sas_labo", "vers": "sas_labo", "centre": Vector3(66, 0, 10.5), "angle": 90.0, "plaque": "ATELIER — RETOUR PAR LE MENU", "etat": "condamnee"},
	"perimetre": {"de": "parvis", "vers": "parvis", "centre": Vector3(82, 0, 21), "angle": 90.0, "plaque": "PORTAIL PRINCIPAL", "etat": "condamnee"},
	"fond_pavillon": {"de": "sas_pavillon", "vers": "sas_pavillon", "centre": Vector3(144, 0, 14.5), "angle": -90.0, "plaque": "PAVILLON CONDAMNÉ", "etat": "condamnee"},
}
## Grilles coulissantes des clôtures (raccourcis des allées, jardin, approche) : fermées au départ.
## « axe » : "x" si la grille est dans un mur le long de Z (elle coulisse en Z), "z" sinon.
const GRILLES := {
	"raccourci_nord": {"de": "parvis", "vers": "allee_nord", "centre": Vector3(106, 0, 4), "axe": "z", "plaque": "RACCOURCI — KIOSQUE"},
	"raccourci_sud": {"de": "parvis", "vers": "allee_sud", "centre": Vector3(106, 0, 25), "axe": "z", "plaque": "RACCOURCI — RELAIS"},
	"jardin": {"de": "parvis", "vers": "jardin", "centre": Vector3(110, 0, 14.5), "axe": "x", "plaque": "JARDIN DE SURVEILLANCE"},
	"approche": {"de": "jardin", "vers": "approche_pavillon", "centre": Vector3(126, 0, 14.5), "axe": "x", "plaque": "APPROCHE DU PAVILLON"},
}
const L_GRILLE := 2.4
## Conditions d'ouverture de chaque passage fermé (dossier, 01 et 03). Rien ne les pose en v52 : les
## énigmes arrivent en v53. Le mode diagnostic (essais, captures) ouvre sans poser de drapeau.
const CONDITIONS := {
	"service": ["s7_sortie"],
	"raccourci_nord": ["s7_signal"],
	"raccourci_sud": ["s7_copie"],
	"jardin": ["s7_courant"],
	"approche": ["s7_d71_resolu", "s7_g71_resolu"],
	"pavillon": ["s7_b71_valide"],
}
const ANGLE_OUVERT := 95.0
const ANGLE_PASSAGE := 80.0
const DUREE_PORTE := 2.0
## Une grille libère le passage quand elle est ouverte à 80 %.
const PART_PASSAGE := 0.8
const MESSAGES_VERROU := {
	"service": "Porte de service verrouillée. Commande OUVRIR sur le pupitre.",
	"pavillon": "Accès pavillon : autorisation B71 requise.",
	"atelier": "La porte de l'atelier s'est refermée derrière toi. Pour y revenir : menu Partie.",
	"perimetre": "Portail principal condamné.",
	"fond_pavillon": "Pavillon condamné.",
	"raccourci_nord": "Raccourci fermé. Circuit du kiosque non transmis.",
	"raccourci_sud": "Raccourci fermé. Copie du relais non reçue.",
	"jardin": "Portail intérieur hors tension. Le coffret demande deux circuits.",
	"approche": "Approche fermée tant que l'entretien du jardin est en cours.",
}
## Points de reprise (x, z, cap) et ce qu'ils exigent (dossier, 03). Cap : 0 regarde le nord,
## -PI/2 l'est, PI le sud.
const ANCRES := {
	"cour_entree": {"pos": Vector3(69, 0, 10.5), "cap": -PI / 2, "conditions": []},
	"cour_parvis": {"pos": Vector3(88, 0, 14.5), "cap": -PI / 2, "conditions": ["s7_arrivee"]},
	"cour_nord": {"pos": Vector3(104, 0, 2), "cap": -PI / 2, "conditions": ["s7_signal"]},
	"cour_sud": {"pos": Vector3(104, 0, 27), "cap": -PI / 2, "conditions": ["s7_copie"]},
	"cour_refuge": {"pos": Vector3(112, 0, 14.5), "cap": -PI / 2, "conditions": ["s7_courant"]},
	"cour_apres_jardin": {"pos": Vector3(128, 0, 14.5), "cap": -PI / 2, "conditions": ["s7_d71_resolu", "s7_g71_resolu"]},
}

## Textes du dossier (02).
const V71 := "T-06 : « Patient 17 ? Vous êtes enfin dehors. Ne franchissez surtout pas le portail principal. Retrouvez-moi au pavillon condamné. Et méfiez-vous des machines qui entretiennent encore les jardins. »"
const TEXTE_N71 := "Cour de service. Portail principal condamné. Accès au pavillon par le jardin de surveillance."
const TEXTE_N72 := "Nord : serre, kiosque de secours. Sud : maintenance, relais de données. Les deux circuits alimentent le portail intérieur."
const TEXTE_N79 := "« Vous avez fait plus que prévu. Ils vont s'en apercevoir. Je suis encore de l'autre côté. »"
const TITRE_N79 := "Fin"
## Version du room_state de la cour (dossier, 03).
const VERSION_PIECES := 1
## v54 : l'émetteur de jardin O71 (facultatif) sur l'établi de la maintenance, sa recharge à côté et
## une cible inerte d'exercice au mur sud ; recharge aussi au pupitre du refuge.
const POSITION_O71 := Vector3(93.9, 0.945, 35.5)
const RECHARGE_MAINTENANCE := Vector3(94.45, 1.0, 35.88)
const CIBLE_SIMULATION := Vector3(96.4, 1.45, 38.85)
## Couches de rendu par lieu (aucune à l'extérieur : tout est sur la couche 1).
const COUCHES := {}
## v55 : décor en 3D fait dans Blender (outils/modeles/cour.py) et ciel peint.
const MODELES_COUR := "res://modeles/cour.glb"
const CIEL_COUR := "res://textures/ciel_cour.png"
## Bâtiments dont les murs donnant sur la cour ont des fenêtres (la serre est vitrée, le porche
## ouvert, le sas du laboratoire n'a pas de vue).
const BATIMENTS_FENETRES := ["kiosque", "maintenance", "relais", "sas_pavillon"]
## Distance au-delà de laquelle les petits éléments de décor ne sont plus dessinés.
const DISTANCE_PETITS := 32.0

@warning_ignore("unused_signal")
signal fin_chapitre

var monde: StaticBody3D
var objets_noeud: Node3D
var lumieres: Node3D
var lots: Dictionary = {}
var vantaux: Dictionary = {}
var grilles: Dictionary = {}
var bloqueurs: Dictionary = {}
var zone_niveau: Area3D
var zone_porche: Area3D
var zone_finale: Area3D
var soleil: DirectionalLight3D
var chapitre_fini := false
## Mode diagnostic (essais, captures) : passages ouverts sans drapeau ; la fin y est impossible.
var diagnostic := false
var bouton_ouvrir: Bouton
var _en_ouverture := {}
var _ouvertes := {}
var _tweens: Array = []
var _sols: Dictionary = {}
## Murs construits (pour les tests) : [type, zone_a, zone_b, debut, fin, ligne, le_long_de_z].
var murs: Array = []
## v53 : énigmes E49–E56 et ce qui est facultatif (preuves, bêtises).
var enigmes: EnigmesCour
var extras: ExtrasCour
## Étiquettes d'état des pupitres (kiosque, relais, coffret, refuge, approche).
var etiquettes: Dictionary = {}
## v54 : combat fictif (moteur commun), émetteur O71, sa ceinture, les rencontres D-71 et G-71.
var combat: CombatManager
var emetteur: Stabilisateur
var ceinture: Ceinture
var rencontres: RencontresCour
## v55 : maillages de modeles/cour.glb par nom, et le nœud qui porte les modèles posés.
var _maillages: Dictionary = {}
var decor_3d: Node3D
## v56 (C7-78) : jusqu'à quand une voix (T-06, radio, gardiens) occupe le sous-titre (temps réel).
var _voix_jusqua := -INF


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
	decor_3d = Node3D.new()
	decor_3d.name = "Decor3D"
	add_child(decor_3d)
	for z in ZONES:
		lots[z] = Fab.Lot.new()
	lots["loin"] = Fab.Lot.new()
	_sols_et_toits()
	_limites()
	for nom in PORTES:
		_porte(nom)
	for nom in GRILLES:
		_grille(nom)
	_refuge()
	_sas_labo()
	_porche()
	_parvis()
	_allees()
	_batiments()
	_jardin()
	_lointain()
	_details()
	Charte.poser_repere(self, _lot("sas_labo"), 7, Fab.t_pos(Vector3(71.91, 1.6, 9.0), Vector3(0, -90, 0)))
	_lumieres()
	combat = CombatManager.new(self)
	combat.name = "Combat"
	add_child(combat)
	enigmes = EnigmesCour.new(self)
	enigmes.name = "Enigmes"
	add_child(enigmes)
	enigmes.construire()
	extras = ExtrasCour.new(self)
	extras.name = "Extras"
	add_child(extras)
	extras.construire()
	_outil_o71()
	zone_niveau = _zone_joueur("ZoneNiveau", EMPRISE)
	zone_porche = _zone_joueur("ZonePorche", interieur("porche").grow(-0.2))
	zone_porche.body_entered.connect(func(_b): arriver())
	zone_finale = _zone_joueur("ZoneFinale", ZONE_FINALE)
	zone_finale.body_entered.connect(func(_b): franchir_seuil())
	for z in lots:
		(lots[z] as Fab.Lot).valider(self, "Decor_" + str(z), 1)
	Sons.etouffer_couloir(false)
	Jeu.source_pieces = etat_pieces


## La fin et l'arrivée sont revérifiées à chaque image (porte qui finit de s'ouvrir, téléportation).
func _physics_process(_delta: float) -> void:
	if chapitre_fini:
		return
	if not Jeu.a("s7_arrivee") and Jeu.a("s7_sortie"):
		arriver()
	if Jeu.a("s7_b71_valide"):
		franchir_seuil()


# =========================================================================
# Ciel et environnement (un seul WorldEnvironment : celui de la scène principale)
# =========================================================================

## Jour gris d'extérieur (dossier, 05) : ciel nuageux irrégulier et lointain (panorama peint, v55),
## brume légère, ambiance du ciel.
static func regler_environnement(e: Environment, mobile: bool) -> void:
	var s := Sky.new()
	var tex: Texture2D = load(CIEL_COUR) if ResourceLoader.exists(CIEL_COUR) else null
	if tex != null:
		var pano := PanoramaSkyMaterial.new()
		pano.panorama = tex
		pano.energy_multiplier = 1.05
		s.sky_material = pano
	else:
		var ciel := ProceduralSkyMaterial.new()
		ciel.sky_top_color = Color("#7f8b94")
		ciel.sky_horizon_color = Color("#c2c6c4")
		ciel.ground_bottom_color = Color("#4d4f4a")
		ciel.ground_horizon_color = Color("#a9aba5")
		ciel.sky_curve = 0.12
		s.sky_material = ciel
	s.radiance_size = Sky.RADIANCE_SIZE_64 if mobile else Sky.RADIANCE_SIZE_128
	e.sky = s
	e.background_mode = Environment.BG_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_sky_contribution = 0.9
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.fog_enabled = true
	e.fog_light_color = Color("#c3c3bc")
	e.fog_density = 0.0045
	e.fog_sky_affect = 0.0
	# Même éteint : la qualité de l'image peut rallumer ce brouillard en cours de partie (v63).
	e.volumetric_fog_density = 0.004


# =========================================================================
# Sols, toits, limites
# =========================================================================

## Intérieur d'un lieu : son rectangle d'axes rétréci d'une demi-épaisseur de mur.
static func interieur(zone: String) -> Rect2:
	return (ZONES[zone] as Rect2).grow(-E / 2)


static func est_batiment(zone: String) -> bool:
	return BATIMENTS.has(zone)


## Sol de chaque lieu : pavés du parvis et des allées, terre du jardin, carrelage des bâtiments.
func _sol_de(zone: String) -> ShaderMaterial:
	var amb := "carrelage" if est_batiment(zone) else ("terre" if zone == "jardin" or zone == "approche_pavillon" else "paves")
	if not _sols.has(amb):
		var m := Fab.shader_mat("res://shaders/sol.gdshader")
		match amb:
			"paves":
				m.set_shader_parameter("clair", Color("#8f897c"))
				m.set_shader_parameter("sombre", Color("#7a756b"))
				m.set_shader_parameter("taille", 0.2)
				m.set_shader_parameter("rapport", 2.0)
				m.set_shader_parameter("decalage", 0.5)
				m.set_shader_parameter("damier_force", 0.35)
				m.set_shader_parameter("joint", Color("#4a4842"))
				m.set_shader_parameter("humidite", 0.45)
			"terre":
				m.set_shader_parameter("clair", Color("#5d6646"))
				m.set_shader_parameter("sombre", Color("#576043"))
				m.set_shader_parameter("taille", 0.5)
				m.set_shader_parameter("joint", Color("#566042"))
				m.set_shader_parameter("sale", Color("#4a4632"))
				m.set_shader_parameter("humidite", 0.3)
			_:
				m.set_shader_parameter("clair", Color("#a7a59a"))
				m.set_shader_parameter("sombre", Color("#6f716a"))
				m.set_shader_parameter("humidite", 0.6)
		_sols[amb] = m
	return _sols[amb]


static func mur_de(zone: String) -> Material:
	match zone:
		"serre":
			return verre_serre(true)
		"kiosque", "relais", "maintenance":
			return Fab.usure("mur_cour_local", {"couleur": Color("#a49e8e"), "couleur_bande": Color("#6b6d63"), "hauteur_bande": 1.1,
				"couleur_ecaille": Color("#b9b4a4"), "ecaillage": 1.0, "seuil_ecaille": 0.72, "coulures": 0.6, "salete": 0.5,
				"echelle": 0.5, "rugosite": 0.9, "contraste": 0.15})
		"":
			return facade()
	if est_batiment(zone):
		return SortieService.mur_de("sas_cour")
	return facade()


## Façades et mur du périmètre : briques vieillies sur un soubassement de béton (v55 : appareil de
## briques dessiné par le shader, joints en relief, coulures et mousse).
static func facade() -> Material:
	var cle := "facade_cour_brique"
	if Fab._cache_mat.has(cle):
		return Fab._cache_mat[cle]
	Fab.init()
	var m := Fab.shader_mat("res://shaders/brique.gdshader")
	m.set_shader_parameter("bruit", Fab.bruit)
	Fab._cache_mat[cle] = m
	return m


## Vitrage de la serre : dépoli clair côté intérieur (le jour passe), reflet sombre côté allée.
static func verre_serre(dedans: bool) -> StandardMaterial3D:
	var cle := "serre_verre_dedans" if dedans else "serre_verre_dehors"
	if Fab._cache_mat.has(cle):
		return Fab._cache_mat[cle]
	var m := StandardMaterial3D.new()
	if dedans:
		m.albedo_color = Color("#b9c7c0")
		m.roughness = 0.4
		m.emission_enabled = true
		m.emission = Color("#a9b8b1")
		m.emission_energy_multiplier = 0.45
	else:
		m.albedo_color = Color("#5d6c6b")
		m.roughness = 0.1
		m.metallic = 0.35
	Fab._cache_mat[cle] = m
	return m


## Béton des corniches, soubassements, appuis et pilastres.
static func beton_cour() -> Material:
	return Fab.usure("beton_cour", {"couleur": Color("#8d8a82"), "salete": 0.6, "coulures": 0.5, "echelle": 0.6,
		"rugosite": 0.95, "contraste": 0.2})


## Grillage des clôtures : texture en damier ajouré (découpe alpha, sans transparence empilée),
## plaquée dans l'espace du monde.
static func grillage() -> StandardMaterial3D:
	var cle := "grillage_cour"
	if Fab._cache_mat.has(cle):
		return Fab._cache_mat[cle]
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for i in 32:
		for k in 3:
			img.set_pixel(i, k, Color("#3c403f"))
			img.set_pixel(k, i, Color("#3c403f"))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(6, 6, 6)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.metallic = 0.5
	m.roughness = 0.6
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	Fab._cache_mat[cle] = m
	return m


func _sols_et_toits() -> void:
	for z in ZONES:
		var r := interieur(z)
		_dalle(r, _sol_de(z))
		if est_batiment(z):
			var c := r.get_center()
			var toit: Material = Fab.simple("toit_serre", Color("#c9d4cf"), 0.3) if z == "serre" else Fab.m_plafond()
			_lot(z).boite(Vector3(r.size.x + E, 0.12, r.size.y + E), Fab.t_pos(Vector3(c.x, H + 0.06, c.y)), toit)
			Fab.collision(monde, Vector3(r.size.x + E, 0.12, r.size.y + E), Vector3(c.x, H + 0.06, c.y))
	# Un seul sol solide sous toute l'emprise.
	Fab.collision(monde, Vector3(EMPRISE.size.x + 0.6, 0.1, EMPRISE.size.y + 0.6), Vector3(EMPRISE.get_center().x, -0.05, EMPRISE.get_center().y))
	# Seuils : le sol continue sous chaque passage.
	for l in LIAISONS:
		var c: Vector2 = l["centre"]
		var w: float = l["largeur"]
		var mat := _sol_de(l["vers"] if est_batiment(l["vers"]) else l["de"])
		if _ligne_x(l):
			_dalle(Rect2(c.x - E / 2, c.y - w / 2, E, w), mat)
		else:
			_dalle(Rect2(c.x - w / 2, c.y - E / 2, w, E), mat)


func _dalle(r: Rect2, mat: Material) -> void:
	var sol := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(r.size.x, 0.1, r.size.y)
	sol.mesh = bm
	var c := r.get_center()
	sol.position = Vector3(c.x, -0.05, c.y)
	sol.material_override = mat
	sol.name = "Sol"
	add_child(sol)


func _lot(zone: String) -> Fab.Lot:
	return lots.get(zone if zone != "" else "loin") as Fab.Lot


## Vrai si le passage est dans un mur le long de Z (limite à X constant).
static func _ligne_x(l: Dictionary) -> bool:
	var c: Vector2 = l["centre"]
	for z in [l["de"], l["vers"]]:
		var r: Rect2 = ZONES[z]
		if is_equal_approx(r.position.x, c.x) or is_equal_approx(r.end.x, c.x):
			return true
	return false


## Le lieu dont le rectangle d'axes contient strictement ce point, sinon "".
static func zone_stricte(q: Vector2) -> String:
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		if q.x > r.position.x and q.x < r.end.x and q.y > r.position.y and q.y < r.end.y:
			return z
	return ""


## Toutes les limites des lieux, calculées depuis le plan : chaque bord est coupé aux coins des
## autres lieux, puis chaque morceau est classé d'après les lieux de part et d'autre. Une limite
## commune n'est construite qu'une fois (aucun mur en double). Renvoie des entrées
## [ligne, debut, fin, le_long_de_z, zone_a (ouest/nord), zone_b (est/sud)].
static func segments_limites() -> Array:
	var lignes := {}
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		for v in [r.position.y, r.end.y]:
			var k := "z%.2f" % v
			if not lignes.has(k):
				lignes[k] = [false, v, []]
			(lignes[k][2] as Array).append_array([r.position.x, r.end.x])
		for v in [r.position.x, r.end.x]:
			var k := "x%.2f" % v
			if not lignes.has(k):
				lignes[k] = [true, v, []]
			(lignes[k][2] as Array).append_array([r.position.y, r.end.y])
	var res := []
	for k in lignes:
		var le_long_de_z: bool = lignes[k][0]
		var v: float = lignes[k][1]
		var bornes: Array = lignes[k][2]
		bornes.sort()
		for i in bornes.size() - 1:
			var a: float = bornes[i]
			var b: float = bornes[i + 1]
			if b - a < 0.01:
				continue
			var m := (a + b) / 2
			var cote_a := zone_stricte(Vector2(v - 0.05, m) if le_long_de_z else Vector2(m, v - 0.05))
			var cote_b := zone_stricte(Vector2(v + 0.05, m) if le_long_de_z else Vector2(m, v + 0.05))
			if cote_a == cote_b:
				continue
			res.append([v, a, b, le_long_de_z, cote_a, cote_b])
	return res


## Type d'une limite : bâtiment (mur de 3 m) si un côté est couvert, mur du périmètre si un côté est
## dehors, clôture entre deux lieux extérieurs.
static func type_limite(cote_a: String, cote_b: String) -> String:
	if est_batiment(cote_a) or est_batiment(cote_b):
		return "batiment"
	if cote_a == "" or cote_b == "":
		return "perimetre"
	return "cloture"


static func hauteur_limite(t: String) -> float:
	return H if t == "batiment" else (H_MUR if t == "perimetre" else H_CLOTURE)


## Les ouvertures [début, fin, hauteur du linteau] d'une limite (passages du plan qui y sont).
static func ouvertures(ligne: float, debut: float, fin: float, le_long_de_z: bool) -> Array:
	var res := []
	for l in LIAISONS:
		var c: Vector2 = l["centre"]
		var sur := c.x if le_long_de_z else c.y
		var long := c.y if le_long_de_z else c.x
		if not is_equal_approx(sur, ligne) or _ligne_x(l) != le_long_de_z:
			continue
		if long <= debut or long >= fin:
			continue
		var w: float = l["largeur"]
		var hl := H_PORTE if w <= L_PORTE + 0.01 else H_BAIE
		res.append([long - w / 2, long + w / 2, hl])
	res.sort_custom(func(p, q): return p[0] < q[0])
	return res


func _limites() -> void:
	for s in segments_limites():
		var ligne: float = s[0]
		var le_long_de_z: bool = s[3]
		var t := type_limite(s[4], s[5])
		var h := hauteur_limite(t)
		# Les murs le long de Z débordent d'une demi-épaisseur aux deux bouts : les coins sont fermés.
		var debut: float = s[1] - (E / 2 if le_long_de_z else 0.0)
		var fin: float = s[2] + (E / 2 if le_long_de_z else 0.0)
		var trous := ouvertures(ligne, s[1], s[2], le_long_de_z)
		murs.append([t, s[4], s[5], debut, fin, ligne, le_long_de_z])
		var bords := [debut]
		for o in trous:
			bords.append(o[0])
			bords.append(o[1])
		bords.append(fin)
		for i in range(0, bords.size(), 2):
			_pan(t, ligne, bords[i], bords[i + 1], 0.0, h, le_long_de_z, s[4], s[5])
		for o in trous:
			if t != "cloture" and float(o[2]) < h:
				_pan(t, ligne, o[0], o[1], o[2], h, le_long_de_z, s[4], s[5])


## Un pan de limite plein, de « debut » à « fin » le long de la ligne, entre deux hauteurs : une
## collision, et un habillage par côté (mur) ou un grillage sur un socle (clôture).
func _pan(t: String, ligne: float, debut: float, fin: float, bas: float, haut: float, le_long_de_z: bool, cote_a: String, cote_b: String) -> void:
	var l := fin - debut
	if l <= 0.001 or haut - bas <= 0.001:
		return
	var m := (debut + fin) / 2
	var centre := Vector3(ligne, (bas + haut) / 2, m) if le_long_de_z else Vector3(m, (bas + haut) / 2, ligne)
	var taille := Vector3(E, haut - bas, l) if le_long_de_z else Vector3(l, haut - bas, E)
	Fab.collision(monde, taille, centre)
	if t == "cloture":
		var lot := _lot(cote_a)
		var socle := Vector3(E, 0.4, l) if le_long_de_z else Vector3(l, 0.4, E)
		lot.boite(socle, Fab.t_pos(Vector3(centre.x, 0.2, centre.z)), Fab.simple("socle_cloture", Color("#8e8c84"), 0.9))
		var panneau := Vector3(0.02, haut - 0.4, l) if le_long_de_z else Vector3(l, haut - 0.4, 0.02)
		lot.boite(panneau, Fab.t_pos(Vector3(centre.x, 0.4 + (haut - 0.4) / 2, centre.z)), grillage())
		var poteau := Fab.simple("poteau_cloture", Color("#2f3331"), 0.5, 0.6)
		var n := maxi(1, int(ceil(l / 2.5)))
		for i in n + 1:
			var d := debut + l * i / n
			var p := Vector3(ligne, haut / 2, d) if le_long_de_z else Vector3(d, haut / 2, ligne)
			lot.boite(Vector3(0.06, haut, 0.06), Fab.t_pos(p), poteau)
		var lisse := Vector3(0.05, 0.05, l) if le_long_de_z else Vector3(l, 0.05, 0.05)
		lot.boite(lisse, Fab.t_pos(Vector3(centre.x, haut - 0.03, centre.z)), poteau)
		return
	var demi := taille
	var decalage := Vector3.ZERO
	if le_long_de_z:
		demi.x = E / 2
		decalage.x = E / 4
	else:
		demi.z = E / 2
		decalage.z = E / 4
	var serre := cote_a == "serre" or cote_b == "serre"
	_lot(cote_a).boite(demi, Fab.t_pos(centre - decalage), verre_serre(cote_a == "serre") if serre else mur_de(cote_a))
	_lot(cote_b).boite(demi, Fab.t_pos(centre + decalage), verre_serre(cote_b == "serre") if serre else mur_de(cote_b))
	if bas == 0.0:
		_habiller_pan(t, ligne, debut, fin, haut, le_long_de_z, cote_a, cote_b, serre)
	if t == "perimetre" and bas == 0.0:
		# Chaperon du mur haut.
		var dessus := Vector3(E + 0.08, 0.08, l) if le_long_de_z else Vector3(l, 0.08, E + 0.08)
		_lot(cote_a if cote_a != "" else cote_b).boite(dessus, Fab.t_pos(Vector3(centre.x, haut + 0.04, centre.z)), Fab.simple("chaperon", Color("#7d7a72"), 0.9))


# =========================================================================
# Portes et grilles
# =========================================================================

static func repere_porte(nom: String) -> Transform3D:
	var p: Dictionary = PORTES[nom]
	return Fab.t_pos(p["centre"], Vector3(0, float(p["angle"]), 0))


static func _elargir() -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3(L_PORTE / L_MODELE, 1, 1)), Vector3.ZERO)


func _porte(nom: String) -> void:
	var p: Dictionary = PORTES[nom]
	var repere := repere_porte(nom)
	var etat: String = p["etat"]
	var cadre := Fab.Lot.new()
	cadre.modele("CadrePorte", repere * _elargir() * Fab.t_pos(Vector3(-2.8, 0, -4.89)))
	cadre.valider(self, "Cadre_" + nom, 1)
	var v := Bouton.new()
	v.name = "Porte_" + nom
	v.nom = "Porte"
	var dz := E / 2 + 0.04 if etat == "condamnee" else -0.12
	v.transform = repere * Fab.t_pos(Vector3(-L_PORTE / 2, 0, dz), Vector3(0, ANGLE_OUVERT if etat == "ouverte" else 0.0, 0))
	add_child(v)
	var maillage := Fab.instance_modele(v, "Porte")
	maillage.scale.x = L_PORTE / L_MODELE
	if etat == "ouverte":
		v.forme_boite(Vector3(L_PORTE, 2.14, 0.05), Vector3(L_PORTE / 2, 1.07, 0))
	elif etat == "condamnee":
		v.forme_boite(Vector3(L_PORTE, 2.14, 0.12), Vector3(L_PORTE / 2, 1.07, 0.03))
	else:
		v.forme_boite(Vector3(L_PORTE, 2.14, 0.27), Vector3(L_PORTE / 2, 1.07, 0.11))
	vantaux[nom] = v
	# Le joueur ne heurte jamais un vantail : ce bloc invisible ferme le passage. Une porte
	# condamnée est devant un mur plein.
	if etat != "condamnee":
		var bloc := Fab.collision(monde, Vector3(L_PORTE, H_PORTE, E), p["centre"] + Vector3(0, H_PORTE / 2, 0), Vector3(0, float(p["angle"]), 0))
		bloc.disabled = etat == "ouverte"
		bloqueurs[nom] = bloc
	_plaque(p["de"], repere, p["plaque"])
	if etat == "ouverte":
		v.fn_invite = func(_t): return "Porte"
	else:
		v.fn_invite = func(_t): return "Porte" if porte_ouverte(nom) else ("Porte condamnée" if etat == "condamnee" else "Porte verrouillée")
		v.sur_activer = func(_t):
			if porte_ouverte(nom) or _en_ouverture.has(nom):
				return
			Sons.jouer("sfx_verrou", v.global_position, -8.0, 1.2)
			Jeu.dire(MESSAGES_VERROU.get(nom, "Verrouillé."), 3.5)


func _plaque(zone: String, repere: Transform3D, texte: String) -> void:
	_lot(zone).boite(Vector3(1.3, 0.16, 0.012), repere * Fab.t_pos(Vector3(0, 2.45, E / 2 + 0.006)), Fab.simple("plaque_cour", Color("#e6e2d4"), 0.7))
	var plaque := Fab.texte(self, texte, Vector3.ZERO, 44 if texte.length() > 18 else 52, 0.0011, Vector3.ZERO, Color("#22241f"))
	plaque.transform = repere * Fab.t_pos(Vector3(0, 2.45, E / 2 + 0.014))
	plaque.name = "Plaque_" + texte.left(12)


## Repère d'une grille : son centre, X local le long de la clôture, Z local vers le lieu « vers ».
static func repere_grille(nom: String) -> Transform3D:
	var g: Dictionary = GRILLES[nom]
	var c: Vector3 = g["centre"]
	var de: Rect2 = ZONES[g["de"]]
	if g["axe"] == "x":
		# Clôture le long de Z : X local = Z du monde ; Z local vers l'est si « vers » est à l'est.
		var vers_est := de.get_center().x < c.x
		return Fab.t_pos(c, Vector3(0, 90.0 if not vers_est else -90.0, 0))
	var vers_nord := de.get_center().y > c.z
	return Fab.t_pos(c, Vector3(0, 180.0 if not vers_nord else 0.0, 0))


## Grille coulissante : un cadre de barreaux qui glisse le long de la clôture (côté « de »).
func _grille(nom: String) -> void:
	var g: Dictionary = GRILLES[nom]
	var repere := repere_grille(nom)
	var n := Bouton.new()
	n.name = "Grille_" + nom
	n.nom = "Grille"
	n.transform = repere
	add_child(n)
	var metal := Fab.simple("grille_cour", Color("#3a3f3d"), 0.5, 0.6)
	var mobile := Node3D.new()
	mobile.name = "Battant"
	n.add_child(mobile)
	var lot := Fab.Lot.new()
	for i in 13:
		var x := -L_GRILLE / 2 + 0.1 + i * (L_GRILLE - 0.2) / 12.0
		lot.boite(Vector3(0.035, 2.1, 0.035), Fab.t_pos(Vector3(x, 1.1, 0.14)), metal)
	for y in [0.12, 1.1, 2.12]:
		lot.boite(Vector3(L_GRILLE, 0.06, 0.05), Fab.t_pos(Vector3(0, y, 0.14)), metal)
	lot.boite(Vector3(0.6, 0.3, 0.02), Fab.t_pos(Vector3(0, 1.45, 0.17)), Fab.simple("plaque_cour", Color("#e6e2d4"), 0.7))
	lot.valider(mobile, "Barreaux", 1)
	var t := Fab.texte(mobile, "FERMÉ", Vector3(0, 1.45, 0.185), 48, 0.0011, Vector3.ZERO, Color("#8d2f28"))
	t.name = "Etat"
	n.forme_boite(Vector3(L_GRILLE, 2.2, 0.12), Vector3(0, 1.1, 0.14))
	grilles[nom] = n
	var c: Vector3 = g["centre"]
	var rot := Vector3(0, 90.0 if g["axe"] == "x" else 0.0, 0)
	var bloc := Fab.collision(monde, Vector3(L_GRILLE, H_CLOTURE, E), c + Vector3(0, H_CLOTURE / 2, 0), rot)
	bloqueurs[nom] = bloc
	_lot(g["de"]).boite(Vector3(1.6, 0.18, 0.02), repere * Fab.t_pos(Vector3(0, 2.6, 0.12)), Fab.simple("plaque_cour", Color("#e6e2d4"), 0.7))
	var p := Fab.texte(self, g["plaque"], Vector3.ZERO, 44, 0.0011, Vector3.ZERO, Color("#22241f"))
	p.transform = repere * Fab.t_pos(Vector3(0, 2.6, 0.135))
	n.fn_invite = func(_t): return "Grille" if porte_ouverte(nom) else "Grille fermée"
	n.sur_activer = func(_t):
		if porte_ouverte(nom) or _en_ouverture.has(nom):
			return
		Sons.jouer("sfx_verrou", n.global_position + Vector3(0, 1, 0), -8.0, 1.2)
		Jeu.dire(MESSAGES_VERROU.get(nom, "Fermé."), 3.5)


## Ouvre une porte verrouillée ou une grille (jamais une porte condamnée) et la laisse ouverte. Le
## passage ne se libère que lorsque le vantail est assez ouvert, ou la grille assez écartée.
func ouvrir_porte(nom: String, avec_animation: bool) -> void:
	if porte_ouverte(nom) or _en_ouverture.has(nom):
		return
	if GRILLES.has(nom):
		_ouvrir_grille(nom, avec_animation)
		return
	if not PORTES.has(nom) or PORTES[nom]["etat"] == "condamnee":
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


func _ouvrir_grille(nom: String, avec_animation: bool) -> void:
	var n: Bouton = grilles[nom]
	var battant := n.get_node("Battant") as Node3D
	var etat := battant.get_node("Etat") as Label3D
	etat.text = "OUVERT"
	etat.modulate = Color("#2f6a3e")
	var bloc: CollisionShape3D = bloqueurs[nom]
	# La forme de la grille suit le battant (on ne vise plus la grille ouverte au milieu du passage).
	var forme := n.get_child(n.get_child_count() - 1) as CollisionShape3D
	if not avec_animation or not is_inside_tree():
		battant.position = Vector3(L_GRILLE, 0, 0)
		if forme != null:
			forme.position.x = L_GRILLE
		_liberer(nom, bloc, true)
		return
	_en_ouverture[nom] = true
	Sons.jouer("sfx_porte", n.global_position + Vector3(0, 1.0, 0), 0.0, 0.7)
	var tw := create_tween()
	_tweens.append(tw)
	tw.tween_method(func(d: float):
		battant.position = Vector3(d, 0, 0)
		if forme != null:
			forme.position.x = d
		if d >= L_GRILLE * PART_PASSAGE and _en_ouverture.has(nom):
			_liberer(nom, bloc, false), 0.0, L_GRILLE, DUREE_PORTE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _liberer(nom: String, bloc: CollisionShape3D, tout_de_suite: bool) -> void:
	_en_ouverture.erase(nom)
	if tout_de_suite:
		bloc.disabled = true
	else:
		bloc.set_deferred("disabled", true)
	_ouvertes[nom] = true


## Ouvert : porte ouverte d'origine, ou porte/grille ouverte et dégagée (passage libéré).
func porte_ouverte(nom: String) -> bool:
	if _ouvertes.has(nom):
		return true
	return PORTES.has(nom) and PORTES[nom]["etat"] == "ouverte"


func en_ouverture(nom: String) -> bool:
	return _en_ouverture.has(nom)


## Un passage du plan est franchissable : libre, ou sa porte/grille est ouverte et dégagée.
func passage_libre(par: String) -> bool:
	return par == "" or porte_ouverte(par)


## Les drapeaux d'un passage fermé sont-ils tous posés ?
static func condition_remplie(nom: String) -> bool:
	for d in CONDITIONS.get(nom, []):
		if not Jeu.a(d):
			return false
	return true


## Ouvre les passages dont les conditions sont remplies (reprise : sans animation).
func mettre_a_jour_passages(anim: bool) -> void:
	for nom in CONDITIONS:
		if condition_remplie(nom):
			ouvrir_porte(nom, anim)


## Mode diagnostic (essais, captures, jamais dans une partie) : toutes les portes et grilles
## fermées s'ouvrent sans poser aucun drapeau ; la fin du chapitre devient impossible.
func ouvrir_tout_diagnostic() -> void:
	diagnostic = true
	for nom in CONDITIONS:
		ouvrir_porte(nom, false)


# =========================================================================
# E49 (v52) : la commande OUVRIR du sas ouvre la porte de service
# =========================================================================

## Pupitre incliné (commande fictive), plateau à 0,96 m ; solide sous les touches (v50).
func _pupitre(zone: String, pos: Vector3, angle: float, etiquette: String, cle := "") -> Transform3D:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0))
	_lot(zone).boite(Vector3(0.9, 0.9, 0.5), t * Fab.t_pos(Vector3(0, 0.45, 0)), Fab.simple("pupitre_creme", Color("#bdb59c"), 0.6, 0.2))
	_lot(zone).boite(Vector3(0.9, 0.04, 0.55), t * Fab.t_pos(Vector3(0, 0.96, 0.03), Vector3(20, 0, 0)), Fab.simple("pupitre_plateau", Color("#3f4541"), 0.7))
	Fab.collision(monde, Vector3(0.9, SortieService.HAUT_SOLIDE_PUPITRE, 0.55), pos + Vector3(0, SortieService.HAUT_SOLIDE_PUPITRE / 2, 0), Vector3(0, angle, 0))
	var l := Fab.texte(self, etiquette, Vector3.ZERO, 36, 0.001, Vector3.ZERO, Color("#e9e2cf"))
	l.transform = t * Fab.t_pos(Vector3(0, 0.99, 0.06), Vector3(-70, 0, 0)) * Fab.t_pos(Vector3(0, 0.17, 0.004))
	if cle != "":
		etiquettes[cle] = l
	return t * Fab.t_pos(Vector3(0, 0.99, 0.06), Vector3(-70, 0, 0))


func _commande_ouvrir(plateau: Transform3D) -> void:
	var b := Bouton.new()
	b.name = "Commande_OUVRIR"
	b.nom = "OUVRIR"
	b.transform = plateau * Fab.t_pos(Vector3(0, -0.04, 0.012))
	add_child(b)
	b.forme_boite(Vector3(0.2, 0.1, 0.04))
	Fab.boite(b, Vector3(0.18, 0.08, 0.02), Vector3.ZERO, Fab.simple("touche_ouvrir", Color("#cfc8b1"), 0.5))
	Fab.texte(b, "OUVRIR", Vector3(0, 0, 0.011), 30, 0.0007)
	b.fn_invite = func(_t): return "OUVRIR" if not Jeu.a("s7_sortie") else "Porte ouverte"
	b.sur_activer = func(_t): commander_ouverture()
	bouton_ouvrir = b


## E49 : la porte de service s'ouvre (2 s) ; le passage n'est libre qu'une fois le vantail dégagé.
func commander_ouverture() -> void:
	if Jeu.a("s7_sortie") or chapitre_fini:
		return
	Sons.jouer_ui("sfx_bip", -10.0)
	Jeu.poser("s7_sortie")
	ouvrir_porte("service", true)
	Jeu.dire("Porte de service : ouverture. Traverse quand elle est dégagée.", 3.5)


## Arrivée dans la cour (après E49) : le corps dans le porche, la porte franchie. V71 en sous-titre,
## reprise au parvis.
func arriver() -> void:
	if chapitre_fini or Jeu.a("s7_arrivee") or not Jeu.a("s7_sortie") or not porte_ouverte("service"):
		return
	var c := corps_joueur()
	if c == null or not interieur("porche").grow(-0.2).has_point(Vector2(c.global_position.x, c.global_position.z)):
		return
	Jeu.poser("s7_arrivee")
	Jeu.point_controle = "cour_parvis"
	dire_voix(V71, 9.0)
	Jeu.demander_sauvegarde()


# =========================================================================
# Décor de chaque lieu (v52 : provisoire et lisible ; rien d'autre ne s'actionne encore)
# =========================================================================

func _ecrit(texte: String, pos: Vector3, rot: Vector3, police := 40, pixel := 0.001, couleur := Color("#22241f")) -> Label3D:
	return Fab.texte(self, texte, pos, police, pixel, rot, couleur)


## Meuble ou élément de décor fait d'une boîte : visible et solide.
func _bloc(zone: String, taille: Vector3, centre: Vector3, mat: Material, angle := 0.0) -> void:
	_lot(zone).boite(taille, Fab.t_pos(centre, Vector3(0, angle, 0)), mat)
	Fab.collision(monde, taille, centre, Vector3(0, angle, 0))


## Panneau sur pied ou mural : fond, titre, texte (dossier : textes de décor ≥ 12 mm).
func _panneau(zone: String, pos: Vector3, angle: float, titre: String, texte: String, sur_pied: bool, fond := Color("#e9e4d2")) -> void:
	var t := Fab.t_pos(pos, Vector3(0, angle, 0))
	if sur_pied:
		Fab.collision(monde, Vector3(1.2, pos.y + 0.6, 0.12), Vector3(pos.x, (pos.y + 0.6) / 2, pos.z), Vector3(0, angle, 0))
	_lot(zone).boite(Vector3(1.24, 0.94, 0.04), t, Fab.simple("cadre_panneau", Color("#4e524d"), 0.6, 0.3))
	_lot(zone).boite(Vector3(1.16, 0.86, 0.01), t * Fab.t_pos(Vector3(0, 0, 0.022)), Fab.simple("panneau_" + fond.to_html(false), fond, 0.9))
	var l1 := _ecrit(titre, Vector3.ZERO, Vector3.ZERO, 56, 0.0011)
	l1.transform = t * Fab.t_pos(Vector3(0, 0.3, 0.03))
	var l2 := _ecrit(texte, Vector3.ZERO, Vector3.ZERO, 34, 0.0011)
	l2.transform = t * Fab.t_pos(Vector3(0, -0.08, 0.03))
	l2.width = 1000
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## Pieds d'un panneau sur pied (deux poteaux plantés).
func _pieds(zone: String, pos: Vector3, angle: float) -> void:
	var t := Fab.t_pos(Vector3(pos.x, 0, pos.z), Vector3(0, angle, 0))
	for dx in [-0.5, 0.5]:
		_lot(zone).boite(Vector3(0.06, pos.y, 0.06), t * Fab.t_pos(Vector3(dx, pos.y / 2, -0.04)), Fab.simple("poteau_cloture", Color("#2f3331"), 0.5, 0.6))


## Banc public (modèle 3D, v55) : le dossier est tourné vers la limite la plus proche du lieu ; la
## collision reste la boîte d'assise d'avant.
func _banc(zone: String, centre: Vector3, longueur: float, le_long_de_z: bool) -> void:
	var taille := Vector3(0.45, 0.45, longueur) if le_long_de_z else Vector3(longueur, 0.45, 0.45)
	Fab.collision(monde, taille, centre + Vector3(0, 0.225, 0))
	var r: Rect2 = ZONES[zone]
	var angle: float
	if le_long_de_z:
		angle = 90.0 if centre.x - r.position.x < r.end.x - centre.x else -90.0
	else:
		angle = 0.0 if centre.z - r.position.y < r.end.y - centre.z else 180.0
	var t := Fab.t_pos(centre, Vector3(0, angle, 0)) * Transform3D(Basis.from_scale(Vector3(longueur / 1.8, 1, 1)), Vector3.ZERO)
	_modele("Banc", t, true, DISTANCE_PETITS)


## Arbre (modèle 3D, v55) : tilleul, érable ou petit arbre selon sa place, tourné au hasard (toujours le
## même) ; la collision du tronc reste celle d'avant.
func _arbre(_zone: String, pos: Vector3, hauteur := 5.0) -> void:
	Fab.collision(monde, Vector3(0.36, hauteur * 0.55, 0.36), pos + Vector3(0, hauteur * 0.275, 0))
	var a := _alea(pos.x * 3.1 + pos.z * 7.7)
	var nom := "ArbreTilleul" if a < 0.4 else ("ArbreErable" if a < 0.8 else "ArbrePetit")
	var k := hauteur / (5.0 if nom == "ArbrePetit" else 6.0)
	_modele(nom, Transform3D(Basis(Vector3.UP, a * TAU).scaled(Vector3(k, k, k)), pos))
	_modele("Feuilles", Fab.t_pos(pos + Vector3(0.4, 0, 0.3), Vector3(0, a * 360.0 + 90.0, 0)), false, DISTANCE_PETITS)


## Le sas reproduit du chapitre 6 : bandes au sol, imposte grillagée, porte de l'atelier condamnée
## derrière le joueur ; le pupitre OUVRIR à droite de la porte de service.
func _sas_labo() -> void:
	var z := "sas_labo"
	for i in int(2.6 / 0.3):
		var c := Color("#b59a3a") if i % 2 == 0 else Color("#1d1d1b")
		_lot(z).boite(Vector3(0.12, 0.004, 0.3), Fab.t_pos(Vector3(71.2, 0.003, 10.5 - 1.3 + 0.15 + i * 0.3)), Fab.simple("bande_%s" % c.to_html(false), c, 0.8))
	_lot(z).boite(Vector3(0.02, 0.5, 1.6), Fab.t_pos(Vector3(71.89, 2.62, 12.0)), Fab.emissif("jour_gris", Color("#c9d3d6"), 0.9))
	_ecrit("COUR — SERVICE", Vector3(69.0, 2.65, 12.88), Vector3(0, 180, 0), 44, 0.0011)
	_ecrit("Retour vers l'atelier :\nmenu Partie", Vector3(66.12, 1.6, 12.0), Vector3(0, 90, 0), 30, 0.0009)
	var plateau := _pupitre(z, Vector3(71.0, 0, 12.35), 180.0, "PORTE DE SERVICE")
	_commande_ouvrir(plateau)


## Porche couvert : carrelage humide, panneau du périmètre (N71) au mur nord, bancs.
func _porche() -> void:
	var z := "porche"
	_panneau(z, Vector3(74.5, 1.6, 8.12), 0.0, "COUR DE SERVICE", TEXTE_N71, false, Color("#e6e2d4"))
	_banc(z, Vector3(74.0, 0, 12.6), 1.6, false)


## Parvis : fontaine sèche, bancs, plan de la cour (N72), coffret du portail intérieur, arbres.
func _parvis() -> void:
	var z := "parvis"
	var pierre := Fab.simple("fontaine_pierre", Color("#9a9384"), 0.95)
	# Fontaine sèche (bassin octogonal approché par des boîtes, vasque au centre).
	var fc := Vector3(97.0, 0, 14.5)
	# v55 : modèle 3D (margelle, fond sale, fût, vasque) ; collisions inchangées.
	for i in 8:
		var a := deg_to_rad(i * 45.0)
		var p := fc + Vector3(cos(a), 0, sin(a)) * 1.75
		Fab.collision(monde, Vector3(1.5, 0.5, 0.3), p + Vector3(0, 0.25, 0), Vector3(0, -i * 45.0 + 90.0, 0))
	Fab.collision(monde, Vector3(0.4, 1.1, 0.4), fc + Vector3(0, 0.55, 0))
	_modele("Fontaine", Fab.t_pos(fc))
	var _p := pierre
	_banc(z, Vector3(92.0, 0, 9.0), 2.0, false)
	_banc(z, Vector3(102.0, 0, 20.0), 2.0, false)
	_banc(z, Vector3(92.0, 0, 20.0), 2.0, false)
	for p in [Vector3(84.5, 0, 6.5), Vector3(84.5, 0, 22.5), Vector3(107.5, 0, 22.5), Vector3(102.0, 0, 7.0)]:
		_arbre(z, p, 5.5)
	# Plan de la cour (N72), sur pied, face à l'arrivée.
	var pn := Vector3(86.5, 1.4, 12.0)
	_pieds(z, pn, -90.0)
	_panneau(z, pn, -90.0, "PLAN DE LA COUR", TEXTE_N72, true, Color("#dfe4d6"))
	# Coffret du portail intérieur : face ouest vers le parvis, logements ONDE / ANNEAU et MARCHE
	# (cour_enigmes.gd, v53).
	_bloc(z, Vector3(0.4, 1.4, 0.9), Vector3(108.1, 0.7, 12.0), Fab.simple("coffret_cour", Color("#5f6b62"), 0.6, 0.4))
	# Le portail principal : condamné, devant le mur haut (aucune ville visitable).
	_ecrit("NE PAS FRANCHIR", Vector3(82.12, 2.9, 21.0), Vector3(0, 90, 0), 52, 0.0012, Color("#8d2f28"))


## Allées : bancs et lampadaires éteints.
func _allees() -> void:
	_banc("allee_nord", Vector3(99.0, 0, 3.6), 1.8, false)
	_banc("allee_sud", Vector3(97.0, 0, 25.4), 1.8, false)
	_banc("allee_arrivee", Vector3(81.5, 0, 6.0), 1.6, true)
	for p in [Vector3(79.0, 0, 15.5), Vector3(95.0, 0, 0.6), Vector3(95.0, 0, 28.4)]:
		Fab.collision(monde, Vector3(0.12, 3.6, 0.12), p + Vector3(0, 1.8, 0))
		_modele("Lampadaire", Fab.t_pos(p, Vector3(0, _alea(p.x) * 90.0, 0)))


## Bâtiments de la cour : mobilier en 3D (v55 : tables de culture, comptoir et radio, étagère,
## établi, bureau du relais et son moniteur, armoires) sur les mêmes collisions ; étiquettes lisibles.
func _batiments() -> void:
	for x in [89.0, 93.0, 97.0]:
		for zz in [-5.0, -2.4]:
			Fab.collision(monde, Vector3(2.4, 0.85, 0.9), Vector3(x, 0.425, zz))
			_modele("TableSerre", Fab.t_pos(Vector3(x, 0, zz), Vector3(0, 180.0 if _alea(x + zz) < 0.5 else 0.0, 0)), true, DISTANCE_PETITS)
	_ecrit("SERRE", Vector3(93.5, 2.7, -7.9), Vector3.ZERO, 64, 0.0012)
	Fab.collision(monde, Vector3(2.0, 0.9, 0.7), Vector3(106.0, 0.45, -6.6))
	_modele("Comptoir", Fab.t_pos(Vector3(106.0, 0, -6.6)))
	Fab.collision(monde, Vector3(0.5, 0.3, 0.3), Vector3(105.3, 1.05, -6.6))  # la radio (v62)
	_modele("ArmoireSecours", Fab.t_pos(Vector3(103.2, 1.5, -7.91)), true, DISTANCE_PETITS)
	_ecrit("KIOSQUE DE SECOURS", Vector3(106.0, 2.4, -7.9), Vector3.ZERO, 52, 0.0011)
	Fab.collision(monde, Vector3(4.0, 2.0, 0.6), Vector3(89.0, 1.0, 38.5))
	_modele("Etagere", Fab.t_pos(Vector3(89.0, 0, 38.5)))
	Fab.collision(monde, Vector3(2.2, 0.9, 0.9), Vector3(94.5, 0.45, 35.5))
	_modele("Etabli", Fab.t_pos(Vector3(94.5, 0, 35.5)))
	Fab.collision(monde, Vector3(0.5, 1.3, 0.6), Vector3(84.45, 0.65, 38.45))
	_modele("ClasseurMetal", Fab.t_pos(Vector3(84.45, 0, 38.45), Vector3(0, 180, 0)), true, DISTANCE_PETITS)
	_ecrit("MAINTENANCE", Vector3(91.0, 2.6, 38.88), Vector3(0, 180, 0), 56, 0.0011)
	Fab.collision(monde, Vector3(3.0, 0.78, 0.8), Vector3(105.0, 0.39, 37.0))
	_modele("MeubleRelais", Fab.t_pos(Vector3(105.0, 0, 37.0), Vector3(0, 180, 0)))
	Fab.collision(monde, Vector3(0.46, 0.48, 0.54), Vector3(105.0, 1.02, 37.08))  # le moniteur (v62)
	for xx in [109.45, 108.9]:
		Fab.collision(monde, Vector3(0.5, 1.3, 0.6), Vector3(xx, 0.65, 38.45))
		_modele("ClasseurMetal", Fab.t_pos(Vector3(xx, 0, 38.45), Vector3(0, 180, 0)), true, DISTANCE_PETITS)
	_ecrit("RELAIS DE DONNÉES", Vector3(104.5, 2.6, 38.88), Vector3(0, 180, 0), 52, 0.0011)
	_ecrit("SAS DU PAVILLON", Vector3(141.0, 2.6, 11.12), Vector3.ZERO, 52, 0.0011)


## Le refuge du jardin : deux joues, un toit ; sol vert peint (motif et texte en plus de la couleur)
## sur la surface protégée : le refuge et 35 cm devant son ouverture est.
func _refuge() -> void:
	var z := "jardin"
	var r := REFUGE
	var paroi := Fab.usure("refuge_paroi_cour", {"couleur": Color("#3e5a4c"), "couleur_ecaille": Color("#7d8a80"), "ecaillage": 1.0,
		"seuil_ecaille": 0.7, "rouille": 0.5, "coulures": 0.6, "salete": 0.5, "echelle": 0.8, "rugosite": 0.6, "metal": 0.25})
	for zz in [r.position.y, r.end.y]:
		_bloc(z, Vector3(r.size.x, 2.4, 0.12), Vector3(r.get_center().x, 1.2, zz), paroi)
	# v55 : toit de tôle ondulée sur pannes (modèle 3D).
	_modele("ToitRefuge", Fab.t_pos(Vector3(r.get_center().x, 2.52, r.get_center().y)))
	var sol := abri()
	_lot(z).boite(Vector3(sol.size.x, 0.004, sol.size.y - 0.12), Fab.t_pos(Vector3(sol.get_center().x, 0.003, sol.get_center().y)), Fab.simple("refuge_sol", Color("#5f7f62"), 0.8))
	for i in int(sol.size.x / 0.4):
		_lot(z).boite(Vector3(0.06, 0.005, sol.size.y - 0.4), Fab.t_pos(Vector3(sol.position.x + 0.2 + i * 0.4, 0.0035, sol.get_center().y), Vector3(0, 35, 0)), Fab.simple("refuge_motif", Color("#87a487"), 0.8))
	_lot(z).boite(Vector3(0.05, 0.006, sol.size.y - 0.12), Fab.t_pos(Vector3(sol.end.x - 0.025, 0.004, sol.get_center().y)), Fab.simple("ligne_abri", Color("#cfe6c4"), 0.6))
	_ecrit("REFUGE", Vector3(r.end.x + 0.01, 2.85, r.get_center().y), Vector3(0, 90, 0), 44, 0.0011, Color("#2f5a3a"))


## Jardin de surveillance et approche : massif central, haie basse, allées de gravier ; le quai de
## G-71 peint au sol (les gardiens arrivent en v53–v54).
func _jardin() -> void:
	var z := "jardin"
	var o: Rect2 = OBSTACLES["massif"]
	# v55 : massif et haie en 3D sur les mêmes collisions.
	Fab.collision(monde, Vector3(o.size.x, 0.6, o.size.y), Vector3(o.get_center().x, 0.3, o.get_center().y))
	_modele("Massif", Fab.t_pos(Vector3(o.get_center().x, 0, o.get_center().y)))
	var h: Rect2 = OBSTACLES["haie"]
	Fab.collision(monde, Vector3(h.size.x, 0.9, h.size.y), Vector3(h.get_center().x, 0.45, h.get_center().y))
	_modele("Haie", Fab.t_pos(Vector3(h.get_center().x, 0, h.get_center().y)))
	var q: Vector2 = POINTS["quai_G71"]
	_lot(z).boite(Vector3(1.6, 0.004, 1.6), Fab.t_pos(Vector3(q.x, 0.004, q.y)), Fab.simple("quai_peint", Color("#b59a3a"), 0.8))
	_ecrit("QUAI D'ENTRETIEN", Vector3(q.x, 0.01, q.y + 1.0), Vector3(-90, 0, 0), 40, 0.0011, Color("#2a2820"))
	_arbre(z, Vector3(123.5, 0, 6.5), 6.0)
	_arbre("approche_pavillon", Vector3(130.0, 0, 21.0), 6.5)
	_arbre("approche_pavillon", Vector3(134.0, 0, 7.0), 5.5)


## Le lointain, sans collision (le mur haut et les bâtiments ferment déjà le périmètre) : le bâtiment
## d'où l'on sort, le pavillon sombre avec sa seule fenêtre chaude.
func _lointain() -> void:
	var beton := facade()
	var lot := _lot("")
	lot.boite(Vector3(16.0, 10.0, 18.0), Fab.t_pos(Vector3(68.0, 5.0, -1.0)), beton)
	lot.boite(Vector3(16.0, 10.0, 28.0), Fab.t_pos(Vector3(68.0, 5.0, 27.0)), beton)
	lot.boite(Vector3(6.0, 10.0, 4.0), Fab.t_pos(Vector3(79.0, 5.0, -6.0)), beton)
	# v55 : corniches des ailes, rangs de fenêtres sur les façades vues de la cour, pavillon en 3D.
	for c in [Vector3(68.0, 9.9, -1.0), Vector3(68.0, 9.9, 27.0)]:
		lot.boite(Vector3(16.4, 0.3, 18.4 if c.z < 10 else 28.4), Fab.t_pos(c), beton_cour())
	var fen: Array = []
	for y in [4.7, 7.7]:
		for zz in range(-8, 41, 3):
			if zz > 7 and zz < 14:
				continue
			fen.append(Fab.t_pos(Vector3(76.0, y, float(zz) + 0.5), Vector3(0, 90, 0)))
		for xx in [77.5, 80.5]:
			fen.append(Fab.t_pos(Vector3(xx, y, -4.0)))
	_modeles_multiples("FenetreHaute", fen)
	_modele("Pavillon", Fab.t_pos(Vector3(150.2, 0, 14.5)))
	# La seule fenêtre chaude, au deuxième étage (dossier, 05).
	lot.boite(Vector3(0.04, 1.4, 1.0), Fab.t_pos(Vector3(144.17, 7.2, 21.5)), Fab.emissif("fenetre_jaune", Color("#e8b85a"), 1.6))


## Lumières : le jour gris (une directionnelle, ombres sur PC seulement) ; une lampe par bâtiment.
func _lumieres() -> void:
	soleil = DirectionalLight3D.new()
	soleil.name = "JourGris"
	soleil.light_color = Color("#ece6da")
	soleil.light_energy = 1.0
	soleil.rotation_degrees = Vector3(-52.0, -35.0, 0.0)
	soleil.shadow_enabled = not Jeu.mobile
	soleil.add_to_group(Qualite.GROUPE_OMBRES)
	soleil.directional_shadow_max_distance = 45.0
	lumieres.add_child(soleil)
	_lampe(Vector3(69.0, 2.6, 10.5), Color("#dfe6ea"), 1.0, 5.0)
	_lampe(Vector3(74.0, 2.6, 10.5), Color("#cfd6dc"), 0.6, 4.5)
	_lampe(Vector3(93.5, 2.5, -4.0), Color("#dfe8dc"), 0.6, 8.0)
	_lampe(Vector3(106.0, 2.5, -4.0), Color("#b8c8dc"), 0.8, 6.0)
	_lampe(Vector3(91.0, 2.5, 34.0), Color("#e9e4d2"), 0.8, 7.0)
	_lampe(Vector3(104.5, 2.5, 34.0), Color("#dfe6ea"), 0.8, 7.0)
	_lampe(Vector3(141.0, 2.5, 14.5), Color("#f0d6a8"), 0.7, 5.0)


func _lampe(pos: Vector3, couleur: Color, energie: float, portee: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = couleur
	l.light_energy = energie
	l.omni_range = portee
	l.omni_attenuation = 1.3
	l.position = pos
	l.name = "Lampe"
	lumieres.add_child(l)
	return l


# =========================================================================
# Voix prioritaires (v56, C7-78)
# =========================================================================

## Une voix (T-06, radio, gardiens) : son sous-titre passe avant les gags, qui sont coupés net et
## refusés tant qu'elle dure (aucun recouvrement).
func dire_voix(texte: String, duree: float) -> void:
	_voix_jusqua = Jeu.temps_reel() + duree
	if extras != null and is_instance_valid(extras):
		extras.couper_sons()
	Jeu.afficher_sous_titre(texte, duree)


func voix_en_cours() -> bool:
	return Jeu.temps_reel() < _voix_jusqua


# =========================================================================
# Décor en 3D (v55) : modèles de modeles/cour.glb, fenêtres, corniches, gouttières, lierre
# =========================================================================

## Nombre pseudo-aléatoire entre 0 et 1, toujours le même pour une même valeur (décor stable).
static func _alea(v: float) -> float:
	var x := sin(v * 12.9898 + 78.233) * 43758.5453
	return x - floor(x)


## Le maillage d'un modèle de la cour (null s'il manque : le jeu reste jouable, un avertissement).
func maillage(nom: String) -> Mesh:
	if _maillages.is_empty() and ResourceLoader.exists(MODELES_COUR):
		var sc: PackedScene = load(MODELES_COUR)
		var racine := sc.instantiate()
		for n in racine.find_children("*", "MeshInstance3D", true, false):
			_maillages[String(n.name)] = (n as MeshInstance3D).mesh
		racine.free()
	if not _maillages.has(nom):
		push_warning("Modèle de la cour absent : " + nom)
		ManifesteModeles.signaler(MODELES_COUR, nom)
		return null
	return _maillages[nom]


## Pose un modèle (ses matériaux et ses niveaux de détail viennent du fichier). Les ombres portées
## restent réservées au PC (la directionnelle n'en a pas sur Quest). distance : au-delà, il n'est
## plus dessiné (0 : toujours).
func _modele(nom: String, t: Transform3D, ombre := true, distance := 0.0) -> MeshInstance3D:
	var m := maillage(nom)
	if m == null:
		return null
	var mi := MeshInstance3D.new()
	mi.name = nom
	mi.set_meta("modele", nom)
	mi.mesh = m
	mi.transform = t
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if distance > 0.0:
		mi.visibility_range_end = distance
		mi.visibility_range_end_margin = 2.0
	decor_3d.add_child(mi)
	return mi


## Pose plusieurs fois le même modèle en un seul dessin par matériau (fenêtres lointaines...).
func _modeles_multiples(nom: String, transforms: Array, ombre := false) -> MultiMeshInstance3D:
	var m := maillage(nom)
	if m == null or transforms.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i, transforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nom + "_lot"
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	decor_3d.add_child(mmi)
	return mmi


## Habillage d'un pan de limite posé au sol : montants de la serre, corniche et fenêtres des
## bâtiments côté cour, pilastres, lierre et herbes au pied du mur du périmètre. Rien de solide.
func _habiller_pan(t: String, ligne: float, debut: float, fin: float, haut: float, le_long_de_z: bool, cote_a: String, cote_b: String, serre: bool) -> void:
	var l := fin - debut
	if serre:
		var cadre := Fab.simple("cadre_serre", Color("#3d4a43"), 0.5, 0.5)
		var lot := _lot("serre")
		var n := maxi(1, int(round(l / 1.0)))
		for i in n + 1:
			var d := debut + l * i / n
			var p := Vector3(ligne, haut / 2, d) if le_long_de_z else Vector3(d, haut / 2, ligne)
			lot.boite(Vector3(E + 0.05, haut, 0.05) if le_long_de_z else Vector3(0.05, haut, E + 0.05), Fab.t_pos(p), cadre)
		for y in [0.9, 2.1, haut - 0.04]:
			var c := Vector3(ligne, y, (debut + fin) / 2) if le_long_de_z else Vector3((debut + fin) / 2, y, ligne)
			lot.boite(Vector3(E + 0.05, 0.05, l) if le_long_de_z else Vector3(l, 0.05, E + 0.05), Fab.t_pos(c), cadre)
		return
	var dehors := ""
	var signe := 0.0
	if cote_a != "" and not est_batiment(cote_a):
		dehors = cote_a
		signe = -1.0
	elif cote_b != "" and not est_batiment(cote_b):
		dehors = cote_b
		signe = 1.0
	if dehors == "":
		return
	var dir := Vector3(signe, 0, 0) if le_long_de_z else Vector3(0, 0, signe)
	var angle := (90.0 if signe > 0 else -90.0) if le_long_de_z else (0.0 if signe > 0 else 180.0)
	var m := (debut + fin) / 2
	var base := Vector3(ligne, 0, m) if le_long_de_z else Vector3(m, 0, ligne)
	var le_long := Vector3(0, 0, 1) if le_long_de_z else Vector3(1, 0, 0)
	var lot := _lot(dehors)
	if t == "batiment":
		var batiment := cote_b if signe < 0 else cote_a
		lot.boite(Vector3(0.07, 0.22, l) if le_long_de_z else Vector3(l, 0.22, 0.07), Fab.t_pos(base + dir * (E / 2 + 0.035) + Vector3(0, haut - 0.11, 0)), beton_cour())
		if batiment in BATIMENTS_FENETRES and l >= 2.2:
			var k := maxi(1, int(l / 3.0))
			for i in k:
				var d := debut + l * (i + 0.5) / k
				var p := Vector3(ligne, 0, d) if le_long_de_z else Vector3(d, 0, ligne)
				_modele("Fenetre", Fab.t_pos(p, Vector3(0, angle, 0)), false)
		return
	if t != "perimetre":
		return
	# Mur haut : pilastres tous les 4 m environ, lierre et herbes çà et là (toujours aux mêmes places).
	var n := int(l / 4.0)
	for i in range(1, n + 1):
		var d := debut + l * i / (n + 1)
		var p := Vector3(ligne, 0, d) if le_long_de_z else Vector3(d, 0, ligne)
		lot.boite(Vector3(0.07, haut, 0.36) if le_long_de_z else Vector3(0.36, haut, 0.07), Fab.t_pos(p + dir * (E / 2 + 0.035) + Vector3(0, haut / 2, 0)), facade())
	for i in n + 1:
		var d := debut + l * (i + 0.5) / (n + 1)
		var p := Vector3(ligne, 0, d) if le_long_de_z else Vector3(d, 0, ligne)
		var a := _alea(d * 1.7 + ligne * 0.31)
		if a < 0.3 and l > 3.0:
			_modele("Lierre", Fab.t_pos(p + dir * (E / 2), Vector3(0, angle, 0)), false, DISTANCE_PETITS + 8.0)
		elif a > 0.45:
			_modele("Herbes", Fab.t_pos(p + dir * (E / 2 + 0.25), Vector3(0, angle, 0)), false, DISTANCE_PETITS)
	var _x := le_long


## Petits détails posés une fois : gouttières aux angles des bâtiments vus de la cour, réglettes
## néon des bâtiments, feuilles mortes au pied des murs, jardinières et corbeilles du parvis.
func _details() -> void:
	for b in BATIMENTS:
		var r: Rect2 = ZONES[b]
		for c in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			var q := Vector2(c.x + (0.16 if c.x > r.get_center().x else -0.16), c.y + (0.16 if c.y > r.get_center().y else -0.16))
			var zq := zone_stricte(q)
			if zq != "" and not est_batiment(zq) and b != "serre":
				_modele("Gouttiere", Fab.t_pos(Vector3(q.x, 0, q.y), Vector3(0, rad_to_deg(atan2(q.x - c.x, q.y - c.y)), 0)), false, DISTANCE_PETITS)
	for p in [Vector3(106.0, H, -4.0), Vector3(91.0, H, 34.0), Vector3(104.5, H, 34.0), Vector3(141.0, H, 14.5)]:
		_modele("Plafonnier", Fab.t_pos(p), false)
	for f in [[83.6, 5.4, 0.0], [108.4, 5.5, 0.0], [83.6, 23.5, 180.0], [108.4, 23.4, 180.0], [84.5, 1.3, 0.0], [100.5, 1.2, 0.0],
			[85.5, 27.7, 180.0], [101.5, 27.8, 180.0], [77.3, 15.6, 180.0], [111.6, 5.4, 0.0], [124.5, 23.6, 180.0], [116.5, 23.6, 180.0],
			[127.6, 5.4, 0.0], [136.4, 23.6, 180.0], [96.0, 1.1, 0.0], [92.5, 27.9, 180.0]]:
		_modele("Feuilles", Fab.t_pos(Vector3(f[0], 0, f[1]), Vector3(0, f[2], 0)), false, DISTANCE_PETITS)
	for j in [Vector3(92.0, 0, 4.45), Vector3(101.0, 0, 4.45), Vector3(92.0, 0, 24.55), Vector3(101.0, 0, 24.55)]:
		Fab.collision(monde, Vector3(1.26, 0.52, 0.56), j + Vector3(0, 0.26, 0))
		_modele("Jardiniere", Fab.t_pos(j), true, DISTANCE_PETITS)
	# Intérieurs : panneaux d'affichage, tuyaux sous plafond, caisses.
	_modele("PanneauLiege", Fab.t_pos(Vector3(109.91, 1.55, -4.0), Vector3(0, -90, 0)), false, DISTANCE_PETITS)
	_modele("PanneauLiege", Fab.t_pos(Vector3(97.91, 1.55, 32.5), Vector3(0, -90, 0)), false, DISTANCE_PETITS)
	_modele("PanneauLiege", Fab.t_pos(Vector3(99.09, 1.55, 37.4), Vector3(0, 90, 0)), false, DISTANCE_PETITS)
	_modele("PanneauLiege", Fab.t_pos(Vector3(141.0, 1.55, 11.09)), false, DISTANCE_PETITS)
	for tp in [[Vector3(87.0, 2.65, 29.09), 0.0], [Vector3(95.0, 2.65, 29.09), 0.0], [Vector3(106.5, 2.65, 38.91), 180.0],
			[Vector3(102.5, 2.65, 38.91), 180.0], [Vector3(141.0, 2.65, 17.91), 180.0], [Vector3(106.0, 2.65, -7.91), 0.0]]:
		_modele("Tuyauterie", Fab.t_pos(tp[0], Vector3(0, tp[1], 0)), false, DISTANCE_PETITS)
	Fab.collision(monde, Vector3(0.8, 1.1, 0.8), Vector3(85.0, 0.55, 30.0))
	_modele("Caisses", Fab.t_pos(Vector3(85.0, 0, 30.0), Vector3(0, 12, 0)), true, DISTANCE_PETITS)
	# Herbes folles dans le jardin et sur l'approche, loin des chemins des gardiens.
	for hb in [[111.2, 5.2, 0.0], [113.5, 23.8, 0.0], [119.0, 18.2, 0.0], [119.5, 10.8, 0.0], [125.2, 9.0, 90.0], [125.2, 20.0, 90.0],
			[116.5, 7.6, 0.0], [128.0, 23.6, 0.0], [133.5, 5.0, 0.0], [137.2, 8.0, 90.0], [137.2, 21.0, 90.0], [123.0, 6.0, 30.0]]:
		_modele("Herbes", Fab.t_pos(Vector3(hb[0], 0, hb[1]), Vector3(0, hb[2], 0)), false, DISTANCE_PETITS)
	for c in [Vector3(93.5, 0, 8.6), Vector3(103.5, 0, 20.0)]:
		Fab.collision(monde, Vector3(0.4, 0.9, 0.4), c + Vector3(0, 0.45, 0.18))
		_modele("Corbeille", Fab.t_pos(c), true, DISTANCE_PETITS)


# =========================================================================
# Règles de déplacement, zones, sauvegarde
# =========================================================================

static func nom_zone(p: Vector3) -> String:
	for z in ZONES:
		if (ZONES[z] as Rect2).has_point(Vector2(p.x, p.z)):
			return z
	return ""


static func abri() -> Rect2:
	return Rect2(REFUGE.position, REFUGE.size + Vector2(MARGE_OUVERTURE, 0))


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


## Où reprendre : [position, cap]. Un point inconnu, pas encore gagné, inaccessible ou encombré
## ramène au parvis (s'il est gagné et libre), sinon à l'entrée (dossier, C7-19).
func ancre_reprise(id: String) -> Array:
	for essai in [id, "cour_parvis"]:
		if essai == "cour_entree" or not ancre_valide(essai):
			continue
		var a: Dictionary = ANCRES[essai]
		var pos: Vector3 = a["pos"]
		if destination_permise(pos) and volume_libre(pos) and zone_sure(pos):
			return [pos, float(a["cap"])]
	return [DEPART, CAP_DEPART]


## Une capsule de joueur (rayon 0,3 m, 1,7 m) tient ici sans toucher le décor.
func volume_libre(pos: Vector3) -> bool:
	if not is_inside_tree():
		return false
	var q := PhysicsShapeQueryParameters3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.3
	c.height = 1.7
	q.shape = c
	q.transform = Transform3D(Basis.IDENTITY, pos + Vector3(0, 0.9, 0))
	q.collision_mask = Interaction.MASQUE_MONDE
	return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func position_joueur() -> Vector3:
	var c := corps_joueur()
	if c != null:
		return Vector3(c.global_position.x, 0, c.global_position.z)
	if zone_niveau != null:
		for b in zone_niveau.get_overlapping_bodies():
			var g: Vector3 = (b as Node3D).global_position
			return Vector3(g.x, 0, g.z)
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		return Vector3(cam.global_position.x, 0, cam.global_position.z)
	return DEPART


## Les passages qui mènent à chaque lieu ([passage, lieu d'où l'on vient]) : un lieu est accessible
## si l'un d'eux est franchissable depuis un lieu accessible.
func zone_accessible(zone: String, _vus := {}) -> bool:
	if zone == "sas_labo":
		return true
	if _vus.has(zone):
		return false
	_vus[zone] = true
	for l in LIAISONS:
		var autre := ""
		if l["vers"] == zone:
			autre = l["de"]
		elif l["de"] == zone:
			autre = l["vers"]
		else:
			continue
		if passage_libre(l["par"]) and zone_accessible(autre, _vus):
			return true
	return false


## Destination de téléportation permise : au sol, dans un lieu accessible, à 15 cm des murs, hors
## des obstacles du jardin et des parois du refuge ; ou sur le seuil d'un passage franchissable.
func destination_permise(p: Vector3) -> bool:
	if p.y > 0.5 or p.y < -0.3:
		return false
	var q := Vector2(p.x, p.z)
	for o in OBSTACLES.values():
		if (o as Rect2).grow(0.15).has_point(q):
			return false
	if enigmes != null and enigmes.occupe(q):
		return false
	for zz in [REFUGE.position.y, REFUGE.end.y]:
		if Rect2(REFUGE.position.x - 0.15, zz - 0.21, REFUGE.size.x + 0.3, 0.42).has_point(q):
			return false
	for z in ZONES:
		if interieur(z).grow(-0.15).has_point(q):
			return zone_accessible(z)
	for l in LIAISONS:
		if not passage_libre(l["par"]) or not zone_accessible(l["de"]) or not zone_accessible(l["vers"]):
			continue
		var c: Vector2 = l["centre"]
		var w: float = l["largeur"]
		var le_long := absf(q.y - c.y) if _ligne_x(l) else absf(q.x - c.x)
		var travers := absf(q.x - c.x) if _ligne_x(l) else absf(q.y - c.y)
		if le_long < w / 2 - 0.15 and travers < E / 2 + 0.2:
			return true
	return false


func dans_limites(p: Vector3) -> bool:
	if p.y < -0.3 or p.y > H_LIMITE:
		return false
	var q := Vector2(p.x, p.z)
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E).has_point(q):
			return true
	return false


## Aucun meuble fermé ne cache d'objet dans ce chapitre.
func dans_meuble_ferme(_p: Vector3) -> bool:
	return false


## Fin du chapitre ou changement de niveau : plus d'animation ni de voix.
func arreter_narration() -> void:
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
	for tw in _tweens:
		if tw != null and (tw as Tween).is_valid():
			(tw as Tween).kill()
	_tweens.clear()


## État des lieux à écrire (dossier, 03 : room_state version 1) : logements, sélecteurs, ordre des
## branches, méthodes des gardiens (énigmes) et panneau retourné (extras). La priorité d'origine est
## écrite à part, une seule fois (campagne, « acte2 »).
func etat_pieces() -> Dictionary:
	var d := {"version": VERSION_PIECES}
	if enigmes != null:
		d.merge(enigmes.etat_pieces())
	if extras != null:
		d.merge(extras.etat_pieces())
	return d


## Un room_state de la cour relu : vide (chapitre commencé) ou version 1, chaque valeur vérifiée ;
## jamais une version inconnue.
static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	if (d as Dictionary).is_empty():
		return true
	var v = (d as Dictionary).get("version", null)
	if not ((typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT) and float(v) == float(VERSION_PIECES)):
		return false
	return EnigmesCour.pieces_valides(d) and ExtrasCour.pieces_valides(d)


## Remet la cour dans l'état de la partie relue, sans son ni animation.
func restaurer_etat() -> void:
	mettre_a_jour_passages(false)
	enigmes.restaurer_etat()
	extras.restaurer_etat()
	# Les charges d'O71 ne sont jamais gardées : quatre à chaque reprise (point sûr).
	emetteur.restaurer_etat()
	rencontres.restaurer_etat()
	ceinture.restaurer()
	if Jeu.a("chapitre_8"):
		chapitre_fini = true
		Jeu.figer_bilan()


func preparer_reprise() -> void:
	pass


## L'émetteur O71 (v54) : facultatif, sur l'établi de la maintenance (accessible dès le début) ;
## RECHARGER à l'établi et au pupitre du refuge ; cible inerte d'exercice ; ceinture ; rencontres.
func _outil_o71() -> void:
	emetteur = Stabilisateur.new(self)
	emetteur.name = "Emetteur"
	emetteur.regler_o71(POSITION_O71)
	add_child(emetteur)
	emetteur.construire()
	emetteur.cible_simulation = CIBLE_SIMULATION
	emetteur.ajouter_recharge(Fab.t_pos(RECHARGE_MAINTENANCE, Vector3(0, 180, 0)), "maintenance")
	emetteur.ajouter_recharge(EnigmesCour.sur(enigmes.plateau_refuge, 0.0, -0.22), "jardin")
	var z := "maintenance"
	# Socle de recharge (petit pupitre posé sur l'établi) et cible d'exercice peinte au mur sud.
	_lot(z).boite(Vector3(0.3, 0.1, 0.06), Fab.t_pos(RECHARGE_MAINTENANCE + Vector3(0, -0.06, 0.03)), Fab.simple("socle_recharge_o71", Color("#4a5a4c"), 0.6))
	_lot(z).boite(Vector3(0.6, 0.6, 0.02), Fab.t_pos(CIBLE_SIMULATION + Vector3(0, 0, 0.02)), Fab.simple("cible_simulation_cour", Color("#d9cfa8"), 0.8))
	_lot(z).cylindre(0.2, 0.01, Fab.t_pos(CIBLE_SIMULATION + Vector3(0, 0, 0.005), Vector3(90, 0, 0)), Fab.simple("cible_cercle_cour", Color("#5c6b4f"), 0.8), 24)
	_lot(z).cylindre(0.07, 0.012, Fab.t_pos(CIBLE_SIMULATION, Vector3(90, 0, 0)), Fab.simple("cible_centre_cour", Color("#d9cfa8"), 0.8), 16)
	_ecrit("EXERCICE O71 — SANS CHARGE", CIBLE_SIMULATION + Vector3(0, 0.42, 0.0), Vector3(0, 180, 0), 30, 0.001, Color("#2a2820"))
	rencontres = RencontresCour.new(self)
	rencontres.name = "Rencontres"
	add_child(rencontres)
	rencontres.construire()
	emetteur.fn_cibles = rencontres.cibles
	ceinture = Ceinture.new()
	ceinture.id_outil = "O71"
	ceinture.drapeau = "s7_o71"
	ceinture.nom_outil = "l'émetteur"
	add_child(ceinture)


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


## Le corps réel du joueur (groupe « corps_joueur »), jamais la tête ni les mains.
func corps_joueur() -> Node3D:
	if zone_niveau == null:
		return null
	for b in zone_niveau.get_overlapping_bodies():
		if (b as Node).is_in_group("corps_joueur"):
			return b as Node3D
	return null


## La capsule entière dans la zone finale : centre à MARGE_SEUIL au moins de ses bords.
func corps_au_seuil() -> bool:
	var c := corps_joueur()
	if c == null:
		return false
	var p := c.global_position
	return ZONE_FINALE.grow(-MARGE_SEUIL).has_point(Vector2(p.x, p.z))


## Pourquoi la fin ne peut pas avoir lieu maintenant ("" : elle peut). Même contrat qu'au chapitre 6 :
## chapitre en cours, pas de mode diagnostic, toute la chaîne E49–E55, porte du pavillon ouverte et
## dégagée, corps entier dans la zone finale.
func refus_fin() -> String:
	if chapitre_fini:
		return "deja"
	if diagnostic:
		return "diagnostic"
	for d in Jeu.CHAINE_FIN_COUR:
		if d != "chapitre_8" and not Jeu.a(d):
			return "chaine"
	if not porte_ouverte("pavillon") or _en_ouverture.has("pavillon") or not (bloqueurs["pavillon"] as CollisionShape3D).disabled:
		return "porte"
	if not corps_au_seuil():
		return "corps"
	return ""


## Fin du chapitre 7 (E56) : une seule fois ; N79, rapport figé (priorité d'origine), chapitre_8,
## sauvegarde. Le chapitre 8 n'existe pas encore : rien ne s'ouvre au-delà de la cour.
func franchir_seuil() -> void:
	if refus_fin() != "":
		return
	chapitre_fini = true
	arreter_narration()
	Jeu.ajouter_note("N79", TITRE_N79, TEXTE_N79)
	Jeu.figer_bilan()
	Jeu.poser("chapitre_8")
	Jeu.sauvegarder()
	fin_chapitre.emit()


func objet(id: String, nom: String, taille: Vector3, mat: Material, pos: Vector3, rot := Vector3.ZERO, _parent: Node3D = null, essentiel := false) -> Objet:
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
	objets_noeud.add_child(o)
	o.global_transform = Fab.t_pos(pos, rot)
	o.ancre_secours = o.global_transform
	return o
