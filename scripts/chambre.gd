class_name Chambre
extends Node3D
## Construit la chambre 17 (plan coté V1) et porte toute la logique des énigmes E01 à E08.
## Repère : origine au coin intérieur nord-ouest, X vers l'est, Z vers le sud, Y vertical.

signal fin_chapitre
## Gags (v14) : le ragoût est mangé (nausée), la grosse boîte tombe sur la tête du joueur.
signal vomissement
signal coup_sur_la_tete

const L := 5.6
const P := 4.8
const H := 2.9
const E := 0.18
const DEPART := Vector3(1.95, 0.0, 2.0)

var monde: StaticBody3D
var lot: Fab.Lot
var objets_noeud: Node3D
var lumieres: Node3D

# Lumières
var neon_spot: SpotLight3D
var neon_fill: OmniLight3D
var neon_tube: MeshInstance3D
var chevet_lumiere: OmniLight3D
var chevet_ampoule: MeshInstance3D
var chevet_allumee := true
var fenetre_lumiere: SpotLight3D
var _energie_neon := 3.2
var _energie_appoint := 0.38
const COUCHE_COULOIR := 4
var lot_couloir: Fab.Lot
var _prochain_gresillement := 25.0
var _tween_neon: Tween = null
var _mat_abat_chevet: StandardMaterial3D
## Événements d'ambiance au hasard (orage, radiateur, couloir) ; coupés pendant les tests et les captures.
var evenements_auto := true
const ENERGIE_FENETRE := 2.2
var _prochain_orage := 20.0
var _prochain_cognement := 35.0
var _prochain_couloir := 55.0
var _tween_eclair: Tween = null
var _force_eclair := 0.0
var _mat_dehors: ShaderMaterial
var _z_tiroir_bas := 0.0

# Énigmes
var matelas: Bouton
var matelas_leve := false
var tiroir_haut: Bouton
var tiroir_haut_ouvert := false
var cle_dans_serrure: MeshInstance3D
var tiroir_bas: Bouton
var tiroir_bas_ouvert := false
var horloge: Bouton
var horloge_decrochee := false
var trappe_horloge: Node3D
var tableau: Bouton
var tableau_decroche := false
var pochette: Bouton
var pochette_ouverte := false
var rabat_pochette: MeshInstance3D
var _charniere_pochette: Node3D
var vis: Array = []
var vis_retirees := [false, false]
## Dévissage au poignet en VR : degrés déjà tournés pour chaque vis.
var progres_vis := [0.0, 0.0]
var cache: Bouton
var cache_ouvert := false
var logement: Bouton
var fusible_visuel: MeshInstance3D
var touches: Array = []
var saisie := ""
var ecran: Label3D
var voyant_digicode: MeshInstance3D
var _message_ecran_jusqua := 0.0
var porte: Bouton
var porte_ouverte := false
## Vrai quand le vantail est assez ouvert pour passer (v20) : le bloc invisible est retiré,
## le couloir devient une destination permise et le seuil peut être franchi.
var passage_libre := false
## Angle du vantail à partir duquel on peut passer (il s'ouvre jusqu'à 95°).
const ANGLE_PASSAGE := 80.0
## Durée de l'ouverture de la porte, en secondes (le passage se libère vers 1,9 s).
const DUREE_PORTE := 2.6
var bloqueur_porte: CollisionShape3D
var zone_assemblage: Bouton
var fragments_visuels: Dictionary = {}
var note_complete: Objet
var armoire_portes: Array = []
var armoire_ouverte := [false, false]
var poubelle: Bouton
var poubelle_fouillee := false
var radiateur: Bouton
var lampe_uv: LampeUV
## Carte I02, rangée avec la lampe dans le tiroir du haut.
var carte_lampe: Objet
var photo: Photo
var miroir_texte: Label3D
var miroir_centre := Vector3(L - 0.012, 1.375, 2.775)
var revelation := 0.0
var sortie: Area3D
var chapitre_fini := false
## Couloir et fin du chapitre (v19) : lumière rouge, sirène, sortie de secours au fond.
var lumiere_couloir: OmniLight3D
var enseigne_sortie: MeshInstance3D
var texte_sortie: Label3D
var issue_verrouillee := false
var alerte := false
var _t_alerte := 0.0
var _son_alarme: AudioStreamPlayer3D
var _tween_alarme: Tween
const ENERGIE_COULOIR := 0.7
const ENERGIE_ALERTE_FIXE := 1.7
## La lumière bat au rythme de la sirène (un coup toutes les 1,6 s).
const PERIODE_ALERTE := 1.6
const VOLUME_ALARME := -11.0
## Pendant l'annonce du haut-parleur, la sirène baisse pour laisser passer la voix.
const VOLUME_ALARME_VOIX := -19.0
const SORTIE_SECOURS := Vector3(2.8, 1.2, 8.45)
# Gags (v14)
## Où est la tête du joueur (Transform3D de sa caméra) ; non renseigné dans les tests sans joueur.
var tete: Callable
var repas: Objet
var ragout_visuel: MeshInstance3D
var repas_mange := false
var flaque: MeshInstance3D
var _mouches: AudioStreamPlayer3D
var carton_lourd: Bouton
var carton_tombe := false
## Où la grosse boîte finit au sol [x, z, angle], décidé dès qu'elle commence à tomber.
var _carton_final: Array = []
## Où la flaque arrive [x, z, angle], décidé dès la première bouchée.
var _flaque_prevue: Array = []
const CARTON_X := 5.01
const CARTON_Y := 2.09
const CARTON_Z := 1.1
## Au-delà de cette distance (à l'horizontale), la boîte tombe par terre au lieu de tomber sur la tête.
const PORTEE_CHUTE := 2.4
const DEMI_HAUTEUR_CARTON := 0.14
# Gags (v16) : sonnette d'appel, robinet du lavabo, poulet en caoutchouc
var sonnette: Bouton
var bouton_appel: MeshInstance3D
var voyant_appel: MeshInstance3D
## Nombre d'appels : 1 à 3 = une réponse de l'interphone chacun, 4 = sonnette cassée.
var appels := 0
var _hp_appel: AudioStreamPlayer3D
var _occupe_jusqua := 0.0
var robinets: Array = []
var robinet_ouvert := false
var robinet_utilise := 1
## La rouille n'est crachée qu'une fois : après, l'eau coule claire.
var eau_claire := false
var filet_eau: MeshInstance3D
var eclabous: MeshInstance3D
var _mat_eau: StandardMaterial3D
var _son_eau: AudioStreamPlayer3D
var _tween_eau: Tween
var _crachote := false
var poulet: Objet
var couics := 0
const HAUT_PARLEUR := Vector3(2.8, 2.5, 4.72)
const BEC_ROBINET := Vector3(5.38, 0.925, 2.775)
const EAU_ROUILLEE := Color(0.45, 0.25, 0.09, 0.92)
const EAU_CLAIRE := Color(0.78, 0.85, 0.9, 0.38)
const REPONSES_APPEL := [
	"Haut-parleur : « Votre appel a bien été enregistré. Un membre du personnel passera vous voir dans environ… quarante-sept ans. Merci de votre patience. »",
	"Haut-parleur : « Vous avez déjà appelé. Votre position dans la file d'attente : dix-sept. »",
	"Haut-parleur : « Ce bouton n'est pas un jouet. Le patient dix-sept est prié de cesser immédiatement. »",
]


func _ready() -> void:
	Jeu.objets.clear()
	Fab.init()
	add_to_group("chambre")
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
	lot = Fab.Lot.new()
	evenements_auto = not Jeu.mode_essai(OS.get_cmdline_user_args())

	_structure()
	_fenetre()
	_radiateur()
	_lit()
	_table_de_nuit()
	_armoire()
	_carton_lourd()
	_lavabo_miroir()
	_horloge()
	_tableau()
	_poubelle()
	_bureau()
	_repas()
	_sonnette()
	_robinets()
	_poulet()
	_porte_et_panneau()
	_couloir()
	_decor_mural()
	_lumieres()
	_ambiances()
	_gestes()
	_matieres()
	lot.valider(self, "Decor")
	Jeu.source_pieces = etat_pieces
	Jeu.reglages_changes.connect(_sur_reglages)


func _process(delta: float) -> void:
	_mettre_a_jour_miroir(delta)
	if _message_ecran_jusqua > 0.0 and Jeu.temps() > _message_ecran_jusqua:
		_message_ecran_jusqua = 0.0
		_rafraichir_ecran()
	_gresillement_neon(delta)
	_evenements(delta)
	_surveiller_carton()
	_surveiller_porte()
	_animer_eau()
	_animer_alerte(delta)


## Le joueur est-il dans le couloir ? Vérifié à chaque image physique, en plus de l'entrée dans
## la zone : une téléportation directe au fond du couloir déclenche aussi la fin (v20).
func _physics_process(_delta: float) -> void:
	if not chapitre_fini and passage_libre and sortie != null and sortie.has_overlapping_bodies():
		franchir_seuil()


# =========================================================================
# Structure
# =========================================================================

func _structure() -> void:
	var mur := Fab.m_mur()
	# Sol
	var sol := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(L + 2 * E, 0.1, P + 2 * E)
	sol.mesh = bm
	sol.position = Vector3(L / 2, -0.05, P / 2)
	var msol := Fab.shader_mat("res://shaders/sol.gdshader")
	sol.material_override = msol
	sol.name = "Sol"
	add_child(sol)
	Fab.collision(monde, Vector3(L + 2 * E, 0.1, P + 2 * E), Vector3(L / 2, -0.05, P / 2))
	# Plafond
	lot.boite(Vector3(L + 2 * E, 0.1, P + 2 * E), Fab.t_pos(Vector3(L / 2, H + 0.05, P / 2)), Fab.m_plafond())
	Fab.collision(monde, Vector3(L + 2 * E, 0.1, P + 2 * E), Vector3(L / 2, H + 0.05, P / 2))
	# Murs ouest et est
	# Mur ouest, percé derrière le tableau (niche : Z 2,97–3,23 ; Y 1,29–1,51 ; 12 cm de profondeur)
	_mur(Vector3(E, H, 2.97 + E), Vector3(-E / 2, H / 2, (2.97 - E) / 2), mur)
	_mur(Vector3(E, H, P + E - 3.23), Vector3(-E / 2, H / 2, (3.23 + P + E) / 2), mur)
	_mur(Vector3(E, 1.29, 0.26), Vector3(-E / 2, 0.645, 3.10), mur)
	_mur(Vector3(E, H - 1.51, 0.26), Vector3(-E / 2, (1.51 + H) / 2, 3.10), mur)
	_mur(Vector3(0.06, 0.22, 0.26), Vector3(-0.15, 1.40, 3.10), Fab.simple("niche", Color("#1d1e1b"), 0.9))
	# Mur est
	_mur(Vector3(E, H, P + 2 * E), Vector3(L + E / 2, H / 2, P / 2), mur)
	# Mur nord avec la fenêtre (X 2,10–3,80 ; allège 1,00 ; haut 2,55)
	_mur(Vector3(2.10 + E, H, E), Vector3((2.10 - E) / 2, H / 2, -E / 2), mur)
	_mur(Vector3(L - 3.80 + E, H, E), Vector3((3.80 + L + E) / 2, H / 2, -E / 2), mur)
	_mur(Vector3(1.70, 1.00, E), Vector3(2.95, 0.50, -E / 2), mur)
	_mur(Vector3(1.70, H - 2.55, E), Vector3(2.95, (2.55 + H) / 2, -E / 2), mur)
	# Mur sud avec la porte (X 2,25–3,35 ; haut 2,15)
	_mur(Vector3(2.25 + E, H, E), Vector3((2.25 - E) / 2, H / 2, P + E / 2), mur)
	_mur(Vector3(L - 3.35 + E, H, E), Vector3((3.35 + L + E) / 2, H / 2, P + E / 2), mur)
	_mur(Vector3(1.10, H - 2.15, E), Vector3(2.80, (2.15 + H) / 2, P + E / 2), mur)
	# Plinthes et tuyaux
	var metal := Fab.m_metal_vert()
	lot.cylindre(0.03, H, Fab.t_pos(Vector3(0.12, H / 2, 0.12)), metal)
	lot.cylindre(0.02, L - 0.3, Fab.t_pos(Vector3(L / 2, H - 0.18, 0.08), Vector3(0, 0, 90)), metal)
	# Huisserie de la porte (modèle 3D)
	lot.modele("CadrePorte")


func _mur(taille: Vector3, pos: Vector3, mat: Material) -> void:
	lot.boite(taille, Fab.t_pos(pos), mat)
	Fab.collision(monde, taille, pos)


func _fenetre() -> void:
	var x0 := 2.10
	var x1 := 3.80
	var y0 := 1.00
	var y1 := 2.55
	# Appui, châssis, crémone et grille : modèle 3D
	lot.modele("Fenetre")
	Fab.collision(monde, Vector3(x1 - x0 + 0.1, 0.04, 0.26), Vector3(2.95, y0 - 0.02, -0.06))
	# Vitre
	var vitre := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(x1 - x0, y1 - y0)
	vitre.mesh = q
	vitre.position = Vector3(2.95, (y0 + y1) / 2, -0.125)
	vitre.material_override = Fab.shader_mat("res://shaders/vitre.gdshader")
	vitre.name = "Vitre"
	vitre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(vitre)
	# Barreaux intérieurs (dans le modèle) : on ne passe pas la main au travers
	Fab.collision(monde, Vector3(x1 - x0, y1 - y0, 0.05), Vector3(2.95, (y0 + y1) / 2, -0.04))
	# Extérieur : pluie et bâtiments
	var dehors := MeshInstance3D.new()
	var q2 := QuadMesh.new()
	q2.size = Vector2(9.0, 5.0)
	dehors.mesh = q2
	dehors.position = Vector3(2.95, 1.9, -2.6)
	_mat_dehors = Fab.shader_mat("res://shaders/pluie.gdshader")
	dehors.material_override = _mat_dehors
	dehors.name = "Dehors"
	dehors.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dehors)
	Sons.ambiance(self, "amb_pluie", Vector3(2.95, 1.8, -0.4), -4.0, 3.0)
	Sons.ambiance(self, "amb_pluie_vitre", Vector3(2.95, 1.7, -0.12), -14.0, 1.2)


func _radiateur() -> void:
	radiateur = Bouton.new()
	radiateur.name = "Radiateur"
	radiateur.nom = "Examiner le radiateur"
	radiateur.position = Vector3(2.95, 0, 0.225)
	add_child(radiateur)
	# Radiateur en fonte (modèle 3D, fixe : il rejoint le décor) ; la gravure est sur sa tablette.
	lot.modele("Radiateur", radiateur.transform)
	var gravure := Fab.texte(radiateur, "CE QU'ON OUBLIE\nNE DISPARAÎT PAS", Vector3(0.3, 0.7515, 0.0), 24, 0.0007, Vector3(-90, 0, 0), Color(0.18, 0.16, 0.13, 0.85))
	gravure.name = "Gravure"
	radiateur.forme_boite(Vector3(1.6, 0.75, 0.25), Vector3(0, 0.375, 0))
	radiateur.sur_activer = func(_t): _lire_radiateur()


func _lire_radiateur() -> void:
	var t := "« CE QU'ON OUBLIE NE DISPARAÎT PAS. »\n\nDes lettres gravées à la pointe, sur le dessus du radiateur."
	Jeu.ajouter_note("N03", "Gravure du radiateur", t)
	Jeu.lire("Gravure du radiateur", t)


# =========================================================================
# Lit, oreiller, matelas (E01)
# =========================================================================

func _lit() -> void:
	var x0 := 0.30
	var x1 := 1.30
	var z0 := 0.60
	var z1 := 2.70
	lot.modele("Lit")
	Fab.collision(monde, Vector3(1.0, 0.455, 2.1), Vector3((x0 + x1) / 2, 0.2275, (z0 + z1) / 2))
	Fab.collision(monde, Vector3(1.0, 0.5, 0.06), Vector3((x0 + x1) / 2, 0.8, z0 + 0.03))

	# Matelas : charnière le long du bord ouest, on soulève le côté table de nuit (est).
	matelas = Bouton.new()
	matelas.name = "Matelas"
	matelas.nom = "Soulever le matelas"
	matelas.position = Vector3(0.35, 0.46, 1.655)
	add_child(matelas)
	var mm := Fab.instance_modele(matelas, "Matelas")
	mm.name = "Mousse"
	matelas.forme_boite(Vector3(0.9, 0.16, 1.95), Vector3(0.45, 0.08, 0))
	# couture usée (la légère bosse au-dessus fait partie du modèle) : l'indice visuel
	Fab.boite(matelas, Vector3(0.006, 0.11, 0.26), Vector3(0.902, 0.08, -0.62), Fab.simple("couture", Color("#5b5242"), 0.95))
	# couverture repliée sur le matelas (suit le matelas)
	Fab.instance_modele(matelas, "Couverture")
	matelas.sur_activer = func(_t): soulever_matelas(true)

	# Clé K01 dans la poche, cachée tant que le matelas n'est pas soulevé.
	var laiton := Fab.simple("laiton", Color("#c9a45a"), 0.35, 0.55)
	var cle := _objet("K01", "Clé du tiroir", Vector3(0.07, 0.008, 0.018), laiton, Vector3(1.05, 0.47, 1.03), Vector3(0, 25, 0), null, true)
	Fab.habiller(cle.get_node("Surface"), "Cle")
	Fab.boite(cle, Vector3(0.05, 0.002, 0.03), Vector3(-0.087, 0, 0.008), Fab.simple("etiquette", Color("#e3dcc5"), 0.9), Vector3(0, 15, 0))
	Fab.texte(cle, "17", Vector3(-0.087, 0.0015, 0.008), 40, 0.0005, Vector3(-90, 15, 0), Color("#7a2b22"))
	cle.ancre_secours = Fab.t_pos(Vector3(1.0, 0.68, 2.3))
	cle.activer_objet(false)

	# Oreiller (décor déplaçable) et lettre N01 dessous
	var oreiller := _objet("P03", "Oreiller", Vector3(0.55, 0.1, 0.35), Fab.m_tissu(), Vector3.ZERO, Vector3.ZERO, matelas)
	oreiller.position = Vector3(0.45, 0.21, -0.795)
	Fab.habiller(oreiller.get_node("Surface"), "Oreiller")
	oreiller.ancre_secours = Fab.t_pos(Vector3(0.8, 0.67, 0.86))
	oreiller.mass = 0.6
	var lettre := _papier("N01", "Lettre", Vector3(0.105, 0.002, 0.148), Vector3.ZERO, Vector3.ZERO,
		"Si tu lis ceci, c'est que tu as encore oublié. Ne cherche pas ton nom dans leurs dossiers. Cherche les choses qu'ils n'ont pas réussi à effacer. Tu as préparé cette sortie. Fais-toi confiance.", "Lettre sous l'oreiller", 20, matelas)
	lettre.position = Vector3(0.6, 0.1615, -0.705)
	lettre.rotation_degrees = Vector3(0, -12, 0)
	lettre.ancre_secours = Fab.t_pos(Vector3(0.95, 0.63, 0.95), Vector3(0, -12, 0))


func soulever_matelas(avec_animation: bool) -> void:
	if matelas_leve:
		return
	matelas_leve = true
	matelas.desactive = true
	matelas.nom = ""
	var cle: Objet = Jeu.objets.get("K01")
	if avec_animation:
		Sons.jouer("sfx_tissu", matelas.global_position + Vector3(0.6, 0.2, -0.6))
		var tw := Geste.animation(matelas)
		tw.tween_property(matelas, "rotation_degrees:z", 28.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func():
			if cle and not cle.consomme and not Jeu.a("cle"):
				cle.activer_objet(true)
				Sons.jouer("sfx_cle", cle.global_position, -6.0))
	else:
		matelas.rotation_degrees.z = 28.0
		if cle and not Jeu.a("cle"):
			cle.activer_objet(true)
	Jeu.poser("matelas_souleve")


# =========================================================================
# Table de nuit et tiroirs (E02)
# =========================================================================

func _table_de_nuit() -> void:
	var c := Vector3(1.765, 0, 0.875)
	var w := 0.57
	var d := 0.55
	lot.modele("TableDeNuit")
	Fab.collision(monde, Vector3(w, 0.03, d), c + Vector3(0, 0.765, 0))
	Fab.collision(monde, Vector3(0.02, 0.70, d), c + Vector3(-w / 2 + 0.01, 0.40, 0))
	Fab.collision(monde, Vector3(0.02, 0.70, d), c + Vector3(w / 2 - 0.01, 0.40, 0))
	Fab.collision(monde, Vector3(w, 0.70, 0.02), c + Vector3(0, 0.40, -d / 2 + 0.01))
	Fab.collision(monde, Vector3(w, 0.07, d), c + Vector3(0, 0.035, 0))
	Fab.collision(monde, Vector3(w - 0.04, 0.02, d - 0.02), c + Vector3(0, 0.395, 0))

	tiroir_haut = _tiroir(Vector3(c.x, 0.655, c.z + d / 2), "Tiroir du haut")
	tiroir_haut.accepte = ["K01"]
	tiroir_haut.add_to_group("reception")
	tiroir_haut.point_reception = Vector3(0, 0, 0.02)
	Fab.cylindre(tiroir_haut, 0.012, 0.006, Vector3(0, 0.025, 0.013), Fab.simple("serrure", Color("#8c7a4a"), 0.3, 0.9), Vector3(90, 0, 0))
	Fab.boite(tiroir_haut, Vector3(0.003, 0.012, 0.004), Vector3(0, 0.025, 0.017), Fab.m_noir())
	cle_dans_serrure = Fab.boite(tiroir_haut, Vector3(0.012, 0.03, 0.05), Vector3(0, 0.025, 0.04), Fab.simple("laiton", Color("#b08d47"), 0.3, 0.9))
	cle_dans_serrure.visible = false
	tiroir_haut.fn_invite = func(t): return _invite_tiroir_haut(t)
	tiroir_haut.sur_activer = func(_t): _activer_tiroir_haut()
	tiroir_haut.sur_recevoir = func(o): _deverrouiller_tiroir(o, true)

	tiroir_bas = _tiroir(Vector3(c.x, 0.47, c.z + d / 2), "Tiroir du bas")
	_z_tiroir_bas = c.z + d / 2
	tiroir_bas.sur_activer = func(_t):
		tiroir_bas_ouvert = not tiroir_bas_ouvert
		_animer_tiroir(tiroir_bas, tiroir_bas_ouvert, _z_tiroir_bas)

	# Contenu du tiroir du haut : lampe UV et carte I02
	lampe_uv = LampeUV.new()
	lampe_uv.construire()
	lampe_uv.name = "LampeUV"
	lampe_uv.add_to_group("reception")
	tiroir_haut.add_child(lampe_uv)
	lampe_uv.position = Vector3(-0.08, -0.032, -0.22)
	lampe_uv.rotation_degrees = Vector3(0, 70, 0)
	lampe_uv.ancre_secours = Fab.t_pos(Vector3(1.70, 0.81, 0.98), Vector3(0, 70, 0))
	var carte := _papier("I02", "Carte de la lampe", Vector3(0.085, 0.002, 0.055), Vector3.ZERO, Vector3.ZERO,
		"LAMPE D'INSPECTION / UV / 1 PILE AA", "Carte dans le tiroir", 30, tiroir_haut)
	carte.position = Vector3(0.12, -0.054, -0.2)
	carte.rotation_degrees = Vector3(0, -8, 0)
	carte.ancre_secours = Fab.t_pos(Vector3(1.88, 0.785, 0.95))
	carte_lampe = carte
	# Tant que le tiroir est fermé à clé, on ne peut rien y prendre, même en passant la main
	# à travers le meuble en VR (v20).
	_contenu_tiroir_haut(false)
	# Tiroir du bas : objets sans utilité
	var boite := _objet("D09a", "Petite boîte en carton", Vector3(0.12, 0.06, 0.09), Fab.simple("carton", Color("#8a6f4d"), 0.95), Vector3.ZERO, Vector3.ZERO, tiroir_bas)
	boite.position = Vector3(-0.1, -0.025, -0.2)
	Fab.habiller(boite.get_node("Surface"), "BoitePetite")
	var flacon := _objet("D07a", "Flacon fermé", Vector3(0.05, 0.11, 0.05), Fab.simple("flacon", Color("#4a2a12"), 0.15, 0.0), Vector3.ZERO, Vector3.ZERO, tiroir_bas, false, "cyl")
	flacon.position = Vector3(0.12, -0.0, -0.25)
	_habiller_flacon(flacon)


func _tiroir(pos_face: Vector3, nom: String) -> Bouton:
	var t := Bouton.new()
	t.name = nom.replace(" ", "")
	t.nom = nom
	t.position = pos_face
	add_child(t)
	Fab.instance_modele(t, "Tiroir")
	t.forme_boite(Vector3(0.53, 0.15, 0.03), Vector3(0, 0, 0))
	t.forme_boite(Vector3(0.5, 0.01, 0.48), Vector3(0, -0.06, -0.24))
	t.forme_boite(Vector3(0.01, 0.09, 0.48), Vector3(-0.245, -0.02, -0.24))
	t.forme_boite(Vector3(0.01, 0.09, 0.48), Vector3(0.245, -0.02, -0.24))
	t.forme_boite(Vector3(0.5, 0.09, 0.01), Vector3(0, -0.02, -0.475))
	return t


func _animer_tiroir(t: Bouton, ouvert: bool, z_ferme: float) -> void:
	Sons.jouer("sfx_tiroir", t.global_position)
	var tw := Geste.animation(t)
	tw.tween_property(t, "position:z", z_ferme + (0.28 if ouvert else 0.0), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _invite_tiroir_haut(tenu: Objet) -> String:
	if not Jeu.a("tiroir_ouvert"):
		if tenu != null and tenu.id_objet == "K01":
			return "Insérer la clé"
		return "Tiroir du haut (verrouillé)"
	return "Fermer le tiroir" if tiroir_haut_ouvert else "Ouvrir le tiroir"


func _activer_tiroir_haut() -> void:
	if not Jeu.a("tiroir_ouvert"):
		Sons.jouer("sfx_clic", tiroir_haut.global_position, -3.0, 0.7)
		Jeu.dire("Le tiroir est verrouillé. Il y a une petite serrure.")
		return
	tiroir_haut_ouvert = not tiroir_haut_ouvert
	_animer_tiroir(tiroir_haut, tiroir_haut_ouvert, 0.875 + 0.275)


## La lampe et la carte du tiroir du haut : accessibles seulement une fois le tiroir déverrouillé.
## Un objet déjà sorti du tiroir (partie d'une version précédente) n'est pas touché.
func _contenu_tiroir_haut(accessible: bool) -> void:
	for o in [lampe_uv, carte_lampe]:
		if o == null or o.consomme or o.tenu or o.deplace:
			continue
		if o.actif != accessible:
			o.activer_objet(accessible)


## Ce point est-il dans un meuble fermé (tiroir poussé, armoire aux deux portes fermées) ?
## En VR, la main ne peut rien y prendre tant que le meuble n'est pas ouvert (v20).
func dans_meuble_ferme(p: Vector3) -> bool:
	for t in [tiroir_haut, tiroir_bas]:
		if t == null or (t as Node3D).position.z - _z_tiroir_bas > 0.06:
			continue
		var l: Vector3 = (t as Node3D).to_local(p)
		if absf(l.x) < 0.25 and l.y > -0.07 and l.y < 0.10 and l.z > -0.49 and l.z < 0.0:
			return true
	if armoire_portes.size() == 2 and absf((armoire_portes[0] as Node3D).rotation_degrees.y) < 20.0 and absf((armoire_portes[1] as Node3D).rotation_degrees.y) < 20.0:
		if p.x > 4.85 and p.x < 5.45 and p.z > 0.55 and p.z < 1.65 and p.y < 1.95:
			return true
	return false


func _deverrouiller_tiroir(o: Objet, avec_animation: bool) -> void:
	if o != null:
		o.consommer()
	tiroir_haut.accepte = []
	cle_dans_serrure.visible = true
	_contenu_tiroir_haut(true)
	Jeu.poser("tiroir_ouvert")
	if avec_animation:
		Sons.jouer("sfx_cle", tiroir_haut.global_position)
		tiroir_haut_ouvert = true
		get_tree().create_timer(0.35).timeout.connect(func(): _animer_tiroir(tiroir_haut, true, 0.875 + 0.275))
	else:
		tiroir_haut_ouvert = true
		tiroir_haut.position.z = 0.875 + 0.275 + 0.28


# =========================================================================
# Armoire et dossier médical (N02)
# =========================================================================

func _armoire() -> void:
	var x0 := 4.85
	var x1 := 5.45
	var z0 := 0.55
	var z1 := 1.65
	var h := 1.95
	var cx := (x0 + x1) / 2
	var cz := (z0 + z1) / 2
	lot.modele("Armoire")
	Fab.collision(monde, Vector3(0.02, h, z1 - z0), Vector3(x1 - 0.01, h / 2, cz))
	Fab.collision(monde, Vector3(x1 - x0, h, 0.02), Vector3(cx, h / 2, z0 + 0.01))
	Fab.collision(monde, Vector3(x1 - x0, h, 0.02), Vector3(cx, h / 2, z1 - 0.01))
	Fab.collision(monde, Vector3(x1 - x0, 0.02, z1 - z0), Vector3(cx, h - 0.01, cz))
	Fab.collision(monde, Vector3(x1 - x0, 0.08, z1 - z0), Vector3(cx, 0.04, cz))
	Fab.collision(monde, Vector3(x1 - x0 - 0.04, 0.02, z1 - z0 - 0.04), Vector3(cx + 0.01, 0.95, cz))
	# Blouse et veste suspendues (décor fixe)
	lot.modele("Vetements")
	# Portes : charnières aux bords nord et sud, ouverture vers l'ouest
	for i in 2:
		var p := Bouton.new()
		p.name = "PorteArmoire%d" % i
		p.nom = "Ouvrir l'armoire"
		var zh := z0 if i == 0 else z1
		p.position = Vector3(x0 - 0.01, 0, zh)
		add_child(p)
		var sens := 1.0 if i == 0 else -1.0
		Fab.instance_modele(p, "PorteArmoireNord" if i == 0 else "PorteArmoireSud")
		p.forme_boite(Vector3(0.02, h - 0.04, 0.545), Vector3(0, h / 2, sens * 0.2725))
		p.sur_activer = func(_t): _basculer_armoire(i)
		p.fn_invite = func(_t): return "Fermer l'armoire" if armoire_ouverte[i] else "Ouvrir l'armoire"
		armoire_portes.append(p)
	# Vêtements pliés et dossier médical sur l'étagère
	var plie := _objet("P09", "Vêtements pliés", Vector3(0.3, 0.08, 0.3), Fab.m_tissu(), Vector3(5.12, 1.0, 0.8))
	plie.mass = 0.5
	Fab.habiller(plie.get_node("Surface"), "LingePlie")
	var carton1 := _objet("D09b", "Boîte en carton", Vector3(0.3, 0.22, 0.28), Fab.simple("carton", Color("#8a6f4d"), 0.95), Vector3(5.15, 0.19, 0.85))
	carton1.mass = 1.0
	Fab.habiller(carton1.get_node("Surface"), "Carton1")
	Fab.texte(carton1, "ARCHIVES\nSERVICE 3", Vector3(-0.1506, 0.03, 0.0), 48, 0.0006, Vector3(0, -90, 0), Color(0.16, 0.13, 0.10, 0.85))
	var carton2 := _objet("D09c", "Boîte en carton", Vector3(0.25, 0.18, 0.3), Fab.simple("carton2", Color("#7a6043"), 0.95), Vector3(5.15, 0.17, 1.3))
	carton2.mass = 1.0
	Fab.habiller(carton2.get_node("Surface"), "Carton2")
	Fab.texte(carton2, "EFFETS\nPERSONNELS", Vector3(-0.1256, 0.02, 0.0), 48, 0.0006, Vector3(0, -90, 0), Color(0.16, 0.13, 0.10, 0.85))
	_habiller_flacon(_objet("D07b", "Flacon fermé", Vector3(0.05, 0.11, 0.05), Fab.simple("flacon", Color("#4a2a12"), 0.15), Vector3(5.1, 1.016, 1.48), Vector3.ZERO, null, false, "cyl"))
	var dossier := _papier("N02", "Dossier médical", Vector3(0.22, 0.012, 0.31), Vector3(5.13, 0.967, 1.2), Vector3(0, 80, 0),
		"ÉTABLISSEMENT — FICHE DE SUIVI INTERNE\nIdentifiant : P-17\nNom : [champ masqué]\nAdmission : [date illisible]\nObservation : « Le sujet reconnaît certains locaux sans pouvoir expliquer pourquoi. »\nMention : « Dossier transféré. Identité à vérifier. Ne pas corriger les divergences sans autorisation. »",
		"Dossier médical", 22)
	dossier.essentiel = false
	(dossier.get_node("Surface") as MeshInstance3D).material_override = Fab.simple("chemise", Color("#b79c6a"), 0.9)


func _basculer_armoire(i: int) -> void:
	armoire_ouverte[i] = not armoire_ouverte[i]
	var p: Bouton = armoire_portes[i]
	var angle := 0.0
	if armoire_ouverte[i]:
		angle = -105.0 if i == 0 else 105.0
	Sons.jouer("sfx_porte", p.global_position + Vector3(0, 1, 0), 0.0, 1.6)
	var tw := Geste.animation(p)
	tw.tween_property(p, "rotation_degrees:y", angle, 0.6).set_trans(Tween.TRANS_SINE)


# =========================================================================
# Lavabo, miroir (E04), pochette et tournevis (E06)
# =========================================================================

func _lavabo_miroir() -> void:
	var cz := 2.775
	lot.modele("Lavabo")
	Fab.collision(monde, Vector3(0.55, 0.19, 0.62), Vector3(5.23, 0.76, cz))
	Sons.ambiance(self, "sfx_goutte", Vector3(5.24, 0.86, cz), -14.0, 1.5, "Effets").autoplay = false
	# Miroir (bas 1,05 m), message UV I01
	var cadre := Fab.m_metal_brut()
	lot.boite(Vector3(0.02, 0.69, 0.59), Fab.t_pos(Vector3(L - 0.01, 1.375, cz)), cadre)
	var glace := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.55, 0.65)
	glace.mesh = q
	glace.position = Vector3(L - 0.023, 1.375, cz)
	glace.rotation_degrees = Vector3(0, -90, 0)
	var mg := StandardMaterial3D.new()
	mg.albedo_color = Color("#9aa3a3")
	mg.metallic = 1.0
	mg.roughness = 0.06
	glace.material_override = mg
	glace.name = "Miroir"
	add_child(glace)
	for f in [[Vector3(0.05, 0.1, 0.0008), 35.0, 0.3], [Vector3(-0.1, -0.05, 0.0008), -20.0, 0.25], [Vector3(-0.12, 0.18, 0.0008), 70.0, 0.18]]:
		var fis := Fab.boite(glace, Vector3(f[2], 0.0025, 0.0005), f[0], Fab.simple("fissure", Color(0.82, 0.88, 0.88), 0.3, 0.5), Vector3(0, 0, f[1]))
		fis.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Fab.collision(monde, Vector3(0.03, 0.69, 0.59), Vector3(L - 0.015, 1.375, cz))
	miroir_texte = Label3D.new()
	miroir_texte.text = "DERRIÈRE\nLE PAYSAGE"
	miroir_texte.font_size = 64
	miroir_texte.pixel_size = 0.0011
	miroir_texte.modulate = Color(0.85, 0.75, 1.0, 0.0)
	miroir_texte.outline_size = 0
	miroir_texte.shaded = false
	miroir_texte.position = Vector3(L - 0.026, 1.40, cz)
	miroir_texte.rotation_degrees = Vector3(0, -90, -4)
	miroir_texte.name = "MessageUV"
	add_child(miroir_texte)
	# Serviette (décor)
	var serviette := _objet("D08", "Serviette", Vector3(0.04, 0.32, 0.22), Fab.simple("serviette", Color("#cfc8b6"), 0.98), Vector3(5.53, 0.62, 3.2))
	serviette.mass = 0.2
	Fab.habiller(serviette.get_node("Surface"), "Serviette")
	# Pochette sous le lavabo
	pochette = Bouton.new()
	pochette.name = "Pochette"
	pochette.nom = "Ouvrir la pochette"
	pochette.position = Vector3(5.57, 0.42, cz - 0.12)
	add_child(pochette)
	Fab.boite(pochette, Vector3(0.05, 0.16, 0.23), Vector3(0, 0, 0), Fab.simple("toile", Color("#5c5a45"), 0.95))
	var charniere := Node3D.new()
	charniere.position = Vector3(-0.027, 0.08, 0)
	pochette.add_child(charniere)
	Fab.boite(charniere, Vector3(0.01, 0.09, 0.235), Vector3(-0.004, -0.045, 0), Fab.simple("toile2", Color("#4e4c3a"), 0.95))
	rabat_pochette = null
	_charniere_pochette = charniere
	pochette.forme_boite(Vector3(0.06, 0.18, 0.24))
	pochette.sur_activer = func(_t): ouvrir_pochette(true)
	var tournevis := _objet("T01", "Tournevis", Vector3(0.025, 0.025, 0.17), Fab.simple("manche", Color("#8c2a1e"), 0.5), Vector3(5.555, 0.50, cz - 0.17), Vector3(-90, 0, 0), null, true)
	Fab.habiller(tournevis.get_node("Surface"), "Tournevis")
	tournevis.ancre_secours = Fab.t_pos(Vector3(5.25, 0.88, 3.02), Vector3(0, 90, 0))
	tournevis.activer_objet(false)


func ouvrir_pochette(avec_animation: bool) -> void:
	if pochette_ouverte:
		return
	pochette_ouverte = true
	pochette.desactive = true
	var t: Objet = Jeu.objets.get("T01")
	if t and not t.deplace:
		t.activer_objet(true)
	if avec_animation:
		Sons.jouer("sfx_tissu", pochette.global_position, -4.0, 1.3)
		var tw := create_tween()
		tw.tween_property(_charniere_pochette, "rotation_degrees:z", -120.0, 0.4)
	else:
		_charniere_pochette.rotation_degrees.z = -120.0
	Jeu.poser("pochette_ouverte")


func _mettre_a_jour_miroir(delta: float) -> void:
	var intensite := intensite_uv_miroir()
	if intensite > 0.25:
		revelation = min(1.0, revelation + delta / 1.2)
	var alpha: float = intensite * max(revelation, 0.25)
	var c := miroir_texte.modulate
	c.a = move_toward(c.a, alpha, delta * 3.0)
	miroir_texte.modulate = c
	miroir_texte.outline_size = 8 if Jeu.reglages["contraste_indices"] else 0
	if revelation >= 1.0 and not Jeu.a("miroir_lu"):
		Jeu.poser("miroir_lu")
		Jeu.ajouter_note("I01", "Message du miroir", "Sous la lumière UV, sur le miroir : « DERRIÈRE LE PAYSAGE ».")
		Jeu.dire("Un message apparaît sur le miroir : « DERRIÈRE LE PAYSAGE ».", 4.0)


# =========================================================================
# Horloge (E03)
# =========================================================================

## Force de la lumière UV sur le message du miroir (0 à 1) : même cône que le faisceau
## de la lampe, et rien si un objet ou un meuble se trouve entre la lampe et le miroir.
func intensite_uv_miroir() -> float:
	if lampe_uv == null or not lampe_uv.allumee:
		return 0.0
	var depart := lampe_uv.bout()
	var vers := miroir_centre - depart
	var d := vers.length()
	if d <= 0.15 or d >= 1.3:
		return 0.0
	var cone := LampeUV.ANGLE_FAISCEAU
	var angle := rad_to_deg(lampe_uv.direction().angle_to(vers))
	if angle >= cone:
		return 0.0
	if lampe_uv.is_inside_tree():
		var q := PhysicsRayQueryParameters3D.create(depart, miroir_centre - vers.normalized() * 0.03,
			Interaction.MASQUE_MONDE | Interaction.MASQUE_OBJETS | Interaction.MASQUE_INTERACTIFS)
		q.exclude = [lampe_uv.get_rid()]
		if not get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			return 0.0
	var i: float = clamp(1.0 - angle / cone, 0.0, 1.0) * clamp((1.3 - d) / 0.3, 0.0, 1.0)
	return clamp(i * 1.6, 0.0, 1.0)


func _horloge() -> void:
	horloge = Bouton.new()
	horloge.name = "Horloge"
	horloge.nom = "Décrocher l'horloge"
	horloge.position = Vector3(L - 0.06, 1.55, 2.00)
	horloge.rotation_degrees = Vector3(0, -90, 0)
	add_child(horloge)
	# Dans le repère de l'horloge : -Z... le cadran regarde vers +Z local (vers l'ouest dans la chambre).
	# Boîtier, cadran, graduations et dos : modèle 3D
	Fab.instance_modele(horloge, "Horloge")
	Fab.texte(horloge, "QUARTZ", Vector3(0, -0.026, -0.0505), 18, 0.0006, Vector3(0, 180, 0), Color("#8f8f88"))
	for h in 12:
		var a := deg_to_rad(h * 30.0)
		var num := 12 if h == 0 else h
		Fab.texte(horloge, str(num), Vector3(sin(a) * 0.115, cos(a) * 0.115, 0.028), 40, 0.0008, Vector3.ZERO, Color("#1a1814"))
	# Aiguilles figées à 03:17 : minute 102°, heure 98,5° depuis midi, sens horaire.
	_aiguille("AiguilleHeures", 98.5, 0.0305)
	_aiguille("AiguilleMinutes", 102.0, 0.0325)
	# Dos : trappe et pile
	trappe_horloge = Node3D.new()
	trappe_horloge.position = Vector3(0.035, 0.006, -0.0555)
	horloge.add_child(trappe_horloge)
	Fab.boite(trappe_horloge, Vector3(0.07, 0.03, 0.003), Vector3(-0.035, 0, 0), Fab.simple("trappe", Color("#2c2c2a"), 0.6))
	horloge.forme_boite(Vector3(0.32, 0.32, 0.06))
	horloge.sur_activer = func(_t): basculer_horloge()
	horloge.fn_invite = func(_t): return "Raccrocher l'horloge" if horloge_decrochee else "Décrocher l'horloge"
	# La pile est toute petite (1,6 cm) : horloge décrochée, viser n'importe où sur son dos
	# la prend, au lieu de raccrocher l'horloge par erreur.
	horloge.renvoi = func():
		var p: Objet = Jeu.objets.get("B01")
		if horloge_decrochee and p != null and p.get_parent() == horloge:
			return p
		return null
	var pile := _objet("B01", "Pile AA", Vector3(0.016, 0.06, 0.016), Fab.simple("pile", Color("#2d6b3f"), 0.4, 0.4), Vector3.ZERO, Vector3.ZERO, horloge, true, "cyl")
	pile.position = Vector3(0, 0.006, -0.045)
	pile.rotation_degrees = Vector3(0, 0, 90)
	Fab.habiller(pile.get_node("Surface"), "Pile")
	# Inscriptions le long de la pile (le texte court suivant son axe)
	# (tournées vers le dos de l'horloge, d'où on la voit)
	var sens_pile := Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1))
	Fab.texte(pile, "AA  1,5 V", Vector3.ZERO, 20, 0.0004, Vector3.ZERO, Color("#e8e4d6")).transform = Transform3D(sens_pile, Vector3(0, -0.011, -0.0083))
	Fab.texte(pile, "+", Vector3.ZERO, 28, 0.0004, Vector3.ZERO, Color("#c9a040")).transform = Transform3D(sens_pile, Vector3(0, 0.018, -0.0083))
	pile.ancre_secours = Fab.t_pos(Vector3(5.2, 0.88, 2.45), Vector3(0, 0, 90))
	pile.activer_objet(false)


func _aiguille(nom: String, angle: float, z: float) -> Node3D:
	return Fab.instance_modele(horloge, nom, Vector3(0, 0, z), Vector3(0, 0, -angle))


## Reprise : horloge décrochée sans son ni animation.
func placer_horloge_decrochee() -> void:
	if horloge_decrochee:
		return
	horloge_decrochee = true
	horloge.position = Vector3(L - 0.33, 1.35, horloge.position.z)
	horloge.rotation_degrees.y = 90.0
	trappe_horloge.rotation_degrees.y = -110.0
	var pile: Objet = Jeu.objets.get("B01")
	if pile and not pile.consomme and not pile.deplace:
		pile.activer_objet(true)


func basculer_horloge() -> void:
	horloge_decrochee = not horloge_decrochee
	Sons.jouer("sfx_cadre", horloge.global_position, -6.0, 1.4)
	var pile: Objet = Jeu.objets.get("B01")
	var tw := create_tween().set_parallel(true)
	if horloge_decrochee:
		tw.tween_property(horloge, "position:x", L - 0.33, 0.5).set_trans(Tween.TRANS_SINE)
		tw.tween_property(horloge, "position:y", 1.35, 0.5)
		tw.tween_property(horloge, "rotation_degrees:y", 90.0, 0.6).set_delay(0.2)
		tw.tween_property(trappe_horloge, "rotation_degrees:y", -110.0, 0.3).set_delay(0.8)
		tw.chain().tween_callback(func():
			Sons.jouer("sfx_trappe", horloge.global_position)
			if pile and not pile.consomme and not pile.deplace:
				pile.activer_objet(true))
	else:
		if pile and not pile.deplace and not pile.consomme:
			pile.activer_objet(false)
		tw.tween_property(trappe_horloge, "rotation_degrees:y", 0.0, 0.2)
		tw.tween_property(horloge, "rotation_degrees:y", -90.0, 0.5).set_delay(0.2)
		tw.tween_property(horloge, "position:x", L - 0.06, 0.5).set_delay(0.5)
		tw.tween_property(horloge, "position:y", 1.55, 0.5).set_delay(0.5)
	Jeu.poser("heure_observee")


# =========================================================================
# Tableau (E05) et cartouche fusible
# =========================================================================

func _tableau() -> void:
	tableau = Bouton.new()
	tableau.name = "Tableau"
	tableau.nom = "Décrocher le tableau"
	tableau.position = Vector3(0.025, 1.40, 3.10)
	tableau.rotation_degrees = Vector3(0, 90, 0)
	add_child(tableau)
	Fab.instance_modele(tableau, "Tableau")
	# Clou du mur, caché tant que le tableau est accroché
	lot.cylindre(0.0018, 0.018, Fab.t_pos(Vector3(0.009, 1.535, 3.10), Vector3(0, 0, 90)), Fab.m_metal_brut(), 6)
	lot.cylindre(0.004, 0.002, Fab.t_pos(Vector3(0.018, 1.535, 3.10), Vector3(0, 0, 90)), Fab.m_metal_brut(), 10)
	var toile := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.42, 0.32)
	toile.mesh = q
	toile.position = Vector3(0, 0, 0.016)
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = ImageTexture.create_from_image(_image_paysage())
	mt.roughness = 0.8
	toile.material_override = mt
	tableau.add_child(toile)
	tableau.forme_boite(Vector3(0.48, 0.38, 0.03))
	tableau.sur_activer = func(_t): decrocher_tableau(true)
	var fus := _objet("F01", "Cartouche fusible", Vector3(0.03, 0.08, 0.03), Fab.simple("fusible", Color("#c8b27a"), 0.4, 0.5), Vector3(-0.06, 1.331, 3.10), Vector3.ZERO, null, true, "cyl")
	Fab.habiller(fus.get_node("Surface"), "Fusible")
	Fab.texte(fus, "10 A", Vector3(0, 0, 0.0131), 24, 0.0004, Vector3(0, 0, 90), Color("#2a2318"))
	fus.ancre_secours = Fab.t_pos(Vector3(0.7, 0.81, 3.85))
	fus.activer_objet(false)


func _image_paysage() -> Image:
	var w := 168
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1717
	for y in h:
		for x in w:
			var t := float(y) / h
			var c := Color("#8fa3a6").lerp(Color("#d4c39a"), t * 1.4)
			var colline := 70 + 10 * sin(x * 0.05) + 6 * sin(x * 0.13 + 1.0)
			var colline2 := 88 + 8 * sin(x * 0.08 + 2.0)
			if y > colline:
				c = Color("#5c6d47")
			if y > colline2:
				c = Color("#46552f")
			if y > 108:
				c = Color("#6a6a52")
			c = c.darkened(rng.randf_range(0.0, 0.12))
			img.set_pixel(x, y, c)
	# arbre
	img.fill_rect(Rect2i(120, 52, 4, 30), Color("#3a2c1c"))
	for i in 160:
		var a := rng.randf() * TAU
		var r := rng.randf() * 13
		img.set_pixel(clampi(122 + int(cos(a) * r), 0, w - 1), clampi(48 + int(sin(a) * r * 0.8), 0, h - 1), Color("#2f3d22"))
	# usure et taches
	for i in 900:
		var x2 := rng.randi_range(0, w - 1)
		var y2 := rng.randi_range(0, h - 1)
		img.set_pixel(x2, y2, img.get_pixel(x2, y2).darkened(0.35))
	return img


func decrocher_tableau(avec_animation: bool) -> void:
	if tableau_decroche:
		return
	tableau_decroche = true
	tableau.desactive = true
	var fus: Objet = Jeu.objets.get("F01")
	if fus and not fus.deplace and not fus.consomme:
		fus.activer_objet(true)
	var fin_pos := Vector3(0.09, 0.19, 2.78)
	var fin_rot := Vector3(-12, 90, 0)
	if avec_animation:
		Sons.jouer("sfx_cadre", tableau.global_position)
		var tw := create_tween()
		tw.tween_property(tableau, "position", Vector3(0.18, 1.48, 3.10), 0.35).set_trans(Tween.TRANS_SINE)
		tw.tween_property(tableau, "position", fin_pos, 0.7).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(tableau, "rotation_degrees", fin_rot, 0.7)
		tw.tween_callback(func(): Sons.jouer("sfx_cadre", tableau.global_position, -4.0, 0.8))
	else:
		tableau.position = fin_pos
		tableau.rotation_degrees = fin_rot
	Jeu.poser("tableau_retire")


# =========================================================================
# Poubelle et fragments (E07), bureau, zone d'assemblage
# =========================================================================

func _poubelle() -> void:
	poubelle = Bouton.new()
	poubelle.name = "Poubelle"
	poubelle.nom = "Fouiller la poubelle"
	poubelle.position = Vector3(4.725, 0, 3.475)
	add_child(poubelle)
	# Corbeille en tôle (modèle 3D, fixe : elle rejoint le décor)
	lot.modele("Poubelle", poubelle.transform)
	poubelle.forme_boite(Vector3(0.32, 0.02, 0.32), Vector3(0, 0.01, 0))
	poubelle.forme_boite(Vector3(0.34, 0.42, 0.02), Vector3(0, 0.21, 0.165))
	poubelle.forme_boite(Vector3(0.34, 0.42, 0.02), Vector3(0, 0.21, -0.165))
	poubelle.forme_boite(Vector3(0.02, 0.42, 0.34), Vector3(0.165, 0.21, 0))
	poubelle.forme_boite(Vector3(0.02, 0.42, 0.34), Vector3(-0.165, 0.21, 0))
	poubelle.sur_activer = func(_t): fouiller_poubelle(true)
	poubelle.fn_invite = func(_t): return "" if poubelle_fouillee else "Fouiller la poubelle"
	var froisse := _objet("D04", "Papier froissé", Vector3(0.09, 0.08, 0.09), Fab.m_papier(), Vector3(4.73, 0.09, 3.47), Vector3(20, 30, 10), null, false, "boule")
	froisse.mass = 0.05
	Fab.habiller(froisse.get_node("Surface"), "PapierFroisse")
	var textes := {
		"D01": "SERVICE TECHNIQUE — ACCÈS CHAMBRE 17\nSuite à l'incident, le verrou de secours a été reconfiguré.",
		"D02": "Le code temporaire correspond à l'heure exacte de l'incident, telle qu'indiquée par l'horloge de la chambre.",
		"D03": "Format HHMM, quatre chiffres, sans séparateur. Ne pas modifier le réglage de l'horloge avant inspection.\n— Copie interne — à détruire.",
	}
	var i := 0
	for id in ["D01", "D02", "D03"]:
		var f := _papier(id, "Fragment de note", Vector3(0.12, 0.002, 0.09), Vector3(4.70 + i * 0.03, 0.025 + i * 0.012, 3.46 + (i - 1) * 0.04), Vector3(0, 40 * i - 30, 0), textes[id], "Fragment de note (%d/3)" % (i + 1), 20)
		f.essentiel = true
		f.ancre_secours = Fab.t_pos(Vector3(0.5 + i * 0.14, 0.775, 4.3))
		i += 1


func fouiller_poubelle(avec_animation: bool) -> void:
	if poubelle_fouillee:
		return
	poubelle_fouillee = true
	poubelle.desactive = true
	var ids := ["D04", "D01", "D02", "D03"]
	var cibles := [Vector3(4.42, 0.04, 3.2), Vector3(4.40, 0.0012, 3.55), Vector3(4.42, 0.0012, 3.72), Vector3(4.58, 0.0012, 3.85)]
	if avec_animation:
		Sons.jouer("sfx_papier", poubelle.global_position + Vector3(0, 0.4, 0))
	for k in ids.size():
		var o: Objet = Jeu.objets.get(ids[k])
		if o == null or o.deplace or o.consomme:
			continue
		var fin := Fab.t_pos(cibles[k], Vector3(0, 30 * k, 0))
		if avec_animation:
			var tw := create_tween()
			tw.tween_property(o, "global_transform", fin, 0.5 + 0.1 * k).set_trans(Tween.TRANS_SINE)
		else:
			o.teleporter(fin)
	Jeu.poser("poubelle_fouillee")


func _bureau() -> void:
	var c := Vector3(0.675, 0, 4.075)
	lot.modele("Bureau")
	Fab.collision(monde, Vector3(0.95, 0.035, 0.85), c + Vector3(0, 0.7425, 0))
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			Fab.collision(monde, Vector3(0.035, 0.725, 0.035), c + Vector3(sx * 0.44, 0.3625, sz * 0.39))
	# Zone d'assemblage des fragments
	zone_assemblage = Bouton.new()
	zone_assemblage.name = "ZoneAssemblage"
	zone_assemblage.nom = "Zone d'assemblage"
	zone_assemblage.position = Vector3(0.62, 0.762, 3.92)
	zone_assemblage.rotation_degrees = Vector3(0, 90, 0)
	add_child(zone_assemblage)
	Fab.boite(zone_assemblage, Vector3(0.40, 0.004, 0.30), Vector3.ZERO, Fab.simple("sous_main", Color("#2f3a33"), 0.9))
	for k in 3:
		Fab.boite(zone_assemblage, Vector3(0.125, 0.001, 0.003), Vector3(0, 0.0025, -0.09 + k * 0.09 - 0.045), Fab.simple("trait", Color("#8a8a72"), 0.9))
	Fab.texte(zone_assemblage, "Poser les fragments ici", Vector3(0, 0.0025, 0.135), 22, 0.0006, Vector3(-90, 0, 0), Color("#a9a58e"))
	zone_assemblage.forme_boite(Vector3(0.40, 0.01, 0.30))
	zone_assemblage.accepte = ["D01", "D02", "D03"]
	zone_assemblage.add_to_group("reception")
	zone_assemblage.point_reception = Vector3(0, 0.02, 0)
	zone_assemblage.rayon_reception = 0.2
	zone_assemblage.fn_invite = func(t): return "Poser le fragment" if (t != null and zone_assemblage.peut_recevoir(t)) else ("Note assemblée" if Jeu.a("note_assemblee") else "Zone d'assemblage")
	zone_assemblage.sur_recevoir = func(o): placer_fragment(o, true)
	zone_assemblage.sur_activer = func(_t):
		if note_complete != null and note_complete.actif:
			Jeu.lire(note_complete.titre_lecture, note_complete.texte_lecture)
		else:
			Jeu.dire("Les bords déchirés semblent complémentaires.")
	# Note assemblée (apparaît quand les trois fragments sont placés)
	note_complete = _papier("NOTE", "Ordre de service", Vector3(0.13, 0.002, 0.26), Vector3(0.62, 0.767, 3.92), Vector3(0, 90, 0),
		"SERVICE TECHNIQUE — ACCÈS CHAMBRE 17\n\nSuite à l'incident, le verrou de secours a été reconfiguré.\nLe code temporaire correspond à l'heure exacte de l'incident, telle qu'indiquée par l'horloge de la chambre.\nFormat HHMM, quatre chiffres, sans séparateur. Ne pas modifier le réglage de l'horloge avant inspection.\n\nCopie interne — à détruire.",
		"Ordre de service (reconstitué)", 18)
	note_complete.essentiel = true
	note_complete.ancre_secours = Fab.t_pos(Vector3(0.62, 0.767, 3.92), Vector3(0, 90, 0))
	note_complete.activer_objet(false)
	# Photographie N04, livres, carnet vierge, gobelet
	photo = Photo.new()
	photo.construire()
	photo.name = "Photo"
	objets_noeud.add_child(photo)
	photo.global_transform = Fab.t_pos(Vector3(0.98, 0.7612, 4.28), Vector3(0, 15, 0))
	photo.ancre_secours = photo.global_transform
	var livre1 := _objet("D05a", "Livre", Vector3(0.15, 0.035, 0.22), Fab.simple("livre1", Color("#5a2a22"), 0.8), Vector3(0.32, 0.778, 4.3), Vector3(0, 8, 0))
	livre1.mass = 0.4
	Fab.habiller(livre1.get_node("Surface"), "Livre1")
	Fab.texte(livre1, "TRAITÉ DE\nPSYCHIATRIE", Vector3(0.006, 0.0181, -0.03), 30, 0.0005, Vector3(-90, 0, 0), Color("#c9a040"))
	var livre2 := _objet("D05b", "Livre", Vector3(0.14, 0.03, 0.2), Fab.simple("livre2", Color("#2b3d4f"), 0.8), Vector3(0.33, 0.811, 4.3), Vector3(0, -6, 0))
	livre2.mass = 0.4
	Fab.habiller(livre2.get_node("Surface"), "Livre2")
	Fab.texte(livre2, "MÉMOIRE\nET OUBLI", Vector3(0.006, 0.0156, -0.03), 30, 0.0005, Vector3(-90, 0, 0), Color("#c9a040"))
	var carnet := _objet("D05c", "Carnet vierge", Vector3(0.1, 0.012, 0.15), Fab.simple("carnet", Color("#6b6650"), 0.85), Vector3(1.75, 0.786, 0.72), Vector3(0, 20, 0))
	carnet.mass = 0.1
	Fab.habiller(carnet.get_node("Surface"), "Carnet")
	var gobelet := _objet("D06", "Gobelet émaillé", Vector3(0.08, 0.09, 0.08), Fab.simple("email", Color("#e8e4d6"), 0.3), Vector3(1.95, 0.826, 0.78), Vector3.ZERO, null, false, "cyl")
	gobelet.mass = 0.15
	Fab.habiller(gobelet.get_node("Surface"), "Gobelet")
	var chaise := _objet("P19", "Chaise", Vector3(0.42, 0.04, 0.42), Fab.m_metal_peint(), Vector3(1.575, 0.45, 3.925), Vector3(0, 90, 0))
	chaise.mass = 4.0
	Fab.habiller(chaise.get_node("Surface"), "Chaise")
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(0.42, 0.45, 0.42)
	cs.shape = b
	cs.position = Vector3(0, -0.225, 0)
	chaise.add_child(cs)


func placer_fragment(o: Objet, avec_son: bool) -> void:
	if o == null or fragments_visuels.has(o.id_objet):
		return
	var k := ["D01", "D02", "D03"].find(o.id_objet)
	o.consommer()
	var v := MeshInstance3D.new()
	var q := BoxMesh.new()
	q.size = Vector3(0.125, 0.002, 0.088)
	v.mesh = q
	v.material_override = Fab.m_papier()
	v.position = Vector3(0, 0.004, -0.09 + k * 0.09)
	zone_assemblage.add_child(v)
	var lbl := Fab.texte(v, o.texte_lecture, Vector3(0, 0.0015, 0), 20, 0.00045, Vector3(-90, 0, 0))
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.width = 250
	fragments_visuels[o.id_objet] = v
	Jeu.poser("frag_" + o.id_objet.to_lower())
	if avec_son:
		Sons.jouer("sfx_papier", zone_assemblage.global_position)
	if fragments_visuels.size() == 3:
		_note_assemblee(avec_son)


func _note_assemblee(avec_son: bool) -> void:
	for id in fragments_visuels:
		(fragments_visuels[id] as Node3D).visible = false
	zone_assemblage.accepte = []
	if note_complete != null and not note_complete.deplace:
		note_complete.activer_objet(true)
	elif note_complete != null:
		note_complete.activer_objet(true)
	Jeu.poser("note_assemblee")
	Jeu.ajouter_note("NOTE", "Ordre de service (reconstitué)", note_complete.texte_lecture)
	if avec_son:
		Jeu.dire("Les trois fragments forment un ordre de service.", 3.0)


## Assemblage sans manipulation (accessibilité, une main) : depuis le carnet.
func assembler_depuis_carnet() -> bool:
	var ok := true
	for id in ["D01", "D02", "D03"]:
		if not Jeu.a("d" + id.substr(1)) and not fragments_visuels.has(id):
			ok = false
	if not ok:
		return false
	for id in ["D01", "D02", "D03"]:
		var o: Objet = Jeu.objets.get(id)
		if o and not o.consomme:
			placer_fragment(o, false)
	Sons.jouer_ui("sfx_papier")
	return true


# =========================================================================
# Porte, panneau (E06), digicode (E08)
# =========================================================================

func _porte_et_panneau() -> void:
	# Porte : charnière ouest (X 2,25), s'ouvre vers l'intérieur.
	porte = Bouton.new()
	porte.name = "Porte"
	porte.nom = "Porte"
	porte.position = Vector3(2.25, 0, P - 0.03)
	add_child(porte)
	# Vantail, hublot armé, béquilles, plaques et paumelles : modèle 3D
	Fab.instance_modele(porte, "Porte")
	Fab.texte(porte, "17", Vector3(0.55, 1.88, -0.027), 90, 0.0012, Vector3(0, 180, 0), Color("#d8d2bf"))
	porte.forme_boite(Vector3(1.10, 2.14, 0.05), Vector3(0.55, 1.07, 0))
	# Le joueur ne heurte pas les vantaux (ils ne doivent jamais le bloquer) :
	# c'est ce bloc invisible, retiré à l'ouverture, qui ferme le passage.
	bloqueur_porte = Fab.collision(monde, Vector3(1.10, 2.15, E), Vector3(2.80, 1.075, P + E / 2))
	porte.sur_activer = func(_t): _activer_porte()
	porte.fn_invite = func(_t): return "Ouvrir la porte" if Jeu.a("porte_deverrouillee") and not porte_ouverte else ("Porte" if porte_ouverte else "Porte verrouillée")

	# Panneau fictif du digicode : X 4,05, Y 1,05, mur sud
	var pan := Node3D.new()
	pan.name = "Panneau"
	pan.position = Vector3(4.05, 1.05, P)
	pan.rotation_degrees = Vector3(0, 180, 0)
	add_child(pan)
	# Boîtier, gaines (plafond et digicode) et câbles : modèle 3D, fixe
	lot.modele("Panneau", pan.transform)
	Fab.texte(pan, "ALIM. VERROU — SECOURS", Vector3(0, 0.15, 0.0705), 18, 0.0006, Vector3.ZERO, Color("#d8d2bf"))
	# Logement du fusible (visible quand le cache est ouvert)
	logement = Bouton.new()
	logement.name = "Logement"
	logement.nom = "Logement du fusible"
	logement.position = Vector3(0, -0.01, 0.018)
	pan.add_child(logement)
	Fab.instance_modele(logement, "Logement")
	fusible_visuel = Fab.cylindre(logement, 0.015, 0.08, Vector3(0, 0, 0.018), Fab.simple("fusible", Color("#c8b27a"), 0.4, 0.5), Vector3.ZERO, 10)
	fusible_visuel.visible = false
	logement.forme_boite(Vector3(0.06, 0.12, 0.03), Vector3(0, 0, 0.01))
	logement.accepte = ["F01"]
	logement.add_to_group("reception")
	logement.point_reception = Vector3(0, 0, 0.03)
	logement.rayon_reception = 0.12
	logement.desactive = true
	logement.fn_invite = func(t): return "Insérer la cartouche" if (t != null and t.id_objet == "F01") else ("Fusible en place" if Jeu.a("fusible_installe") else "Logement vide : une cartouche manque")
	logement.sur_recevoir = func(o): installer_fusible(o, true)
	logement.sur_activer = func(_t):
		if Jeu.a("fusible_installe"):
			Jeu.dire("La cartouche est enclenchée, elle ne bouge plus.")
		else:
			Jeu.dire("Un logement vide, de la forme d'une cartouche.")
	# Cache sur charnière (côté gauche vu de face)
	cache = Bouton.new()
	cache.name = "Cache"
	cache.nom = "Cache du panneau"
	cache.position = Vector3(-0.115, 0, 0.07)
	pan.add_child(cache)
	Fab.instance_modele(cache, "Cache")
	Fab.texte(cache, "DANGER", Vector3(0.115, 0.05, 0.0125), 40, 0.0007, Vector3.ZERO, Color("#8c1f17"))
	cache.forme_boite(Vector3(0.23, 0.29, 0.014), Vector3(0.115, 0, 0.007))
	cache.sur_activer = func(_t): _activer_cache()
	cache.fn_invite = func(t): return _invite_cache(t)
	# Deux vis captives
	for k in 2:
		var v := Bouton.new()
		v.name = "Vis%d" % k
		v.nom = "Vis"
		v.position = Vector3(0.115 + (k * 2 - 1) * 0.085, (k * 2 - 1) * -0.115, 0.016)
		cache.add_child(v)
		Fab.instance_modele(v, "Vis")
		v.forme_boite(Vector3(0.03, 0.03, 0.02))
		v.accepte = ["T01"]
		v.add_to_group("reception")
		v.point_reception = Vector3.ZERO
		v.rayon_reception = 0.07
		v.sur_recevoir = func(_o): retirer_vis(k, true)
		v.sur_activer = func(_t): Jeu.dire("Une vis cruciforme. Il faudrait un outil.")
		v.fn_invite = func(t): return _invite_vis(t)
		# En VR, la vis se dévisse au poignet (pointe dans la vis, on tourne) : pas d'aimant.
		v.aimant = false
		v.add_to_group("vis")
		v.sur_rotation = func(d): tourner_vis(k, d)
		vis.append(v)

	# Digicode : X 3,60, Y 1,20
	var dg := Node3D.new()
	dg.name = "Digicode"
	dg.position = Vector3(3.60, 1.20, P)
	dg.rotation_degrees = Vector3(0, 180, 0)
	add_child(dg)
	# Boîtier, écran et vis : modèle 3D, fixe
	lot.modele("Digicode", dg.transform)
	ecran = Label3D.new()
	ecran.font_size = 48
	ecran.pixel_size = 0.0006
	ecran.position = Vector3(0, 0.085, 0.038)
	ecran.shaded = false
	ecran.name = "Ecran"
	dg.add_child(ecran)
	voyant_digicode = Fab.cylindre(dg, 0.006, 0.006, Vector3(0.068, 0.118, 0.036), Fab.simple("led_off", Color("#202020")), Vector3(90, 0, 0), 10)
	var etiquettes := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "EFF.", "0", "OK"]
	for k in 12:
		var col := k % 3
		var lig := k / 3
		var t := Bouton.new()
		t.name = "Touche_%s" % etiquettes[k]
		t.nom = "Touche " + etiquettes[k]
		t.position = Vector3(-0.045 + col * 0.045, 0.03 - lig * 0.04, 0.04)
		dg.add_child(t)
		var coul := Color("#8f8c80")
		if k == 9:
			coul = Color("#9c5a3c")
		elif k == 11:
			coul = Color("#4f7a50")
		Fab.instance_modele(t, "Touche").material_override = Fab.simple("touche_%d" % k, coul, 0.5, 0.2)
		Fab.texte(t, etiquettes[k], Vector3(0, 0, 0.0055), 32 if k < 9 or k == 10 else 22, 0.0006, Vector3.ZERO, Color("#151515"))
		t.forme_boite(Vector3(0.038, 0.032, 0.012))
		t.touche_poke = true
		t.add_to_group("touches")
		var valeur: String = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "EFFACER", "0", "VALIDER"][k]
		t.sur_activer = func(_tn): appuyer_touche(valeur, t)
		touches.append(t)
	Fab.texte(dg, "EFFACER = EFF.   VALIDER = OK", Vector3(0, -0.118, 0.036), 18, 0.0005, Vector3.ZERO, Color("#a8a495"))
	_rafraichir_ecran()


func _invite_cache(t: Objet) -> String:
	if not (vis_retirees[0] and vis_retirees[1]):
		if t != null and t.id_objet == "T01":
			return "Viser une vis pour dévisser"
		return "Cache vissé"
	return "Fermer le cache" if cache_ouvert else "Ouvrir le cache"


func _activer_cache() -> void:
	if not (vis_retirees[0] and vis_retirees[1]):
		Jeu.dire("Le cache est tenu par deux vis.")
		return
	if not cache_ouvert:
		ouvrir_cache(true)
	else:
		fermer_cache(true)


func _invite_vis(t: Objet) -> String:
	if t == null or t.id_objet != "T01":
		return "Vis (il faut un outil)"
	return "Pointe dans la vis, tourner le poignet" if Jeu.en_vr else "Dévisser"


## Tournevis dans la vis, en VR : la vis tourne et sort peu à peu ; un tour complet la libère.
func tourner_vis(k: int, degres: float) -> void:
	if vis_retirees[k] or degres <= 0.0:
		return
	var avant: float = progres_vis[k]
	var apres := minf(avant + degres, Devissage.TOUR)
	progres_vis[k] = apres
	var v: Bouton = vis[k]
	Geste.arreter_animation(v)
	v.rotation_degrees.z = apres
	v.position.z = 0.016 + 0.006 * apres / Devissage.TOUR
	if int(avant / 90.0) != int(apres / 90.0):
		Sons.jouer("sfx_clic", v.global_position, -14.0, 1.7)
		# Chaque quart de tour est retenu : une partie quittée ici reprend la vis où elle en était.
		Jeu.demander_sauvegarde()
	if apres >= Devissage.TOUR:
		retirer_vis(k, true)


func retirer_vis(k: int, avec_animation: bool) -> void:
	if vis_retirees[k]:
		return
	vis_retirees[k] = true
	var v: Bouton = vis[k]
	v.desactive = true
	progres_vis[k] = Devissage.TOUR
	if avec_animation:
		Sons.jouer("sfx_fixation", v.global_position)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(v, "rotation_degrees:z", 720.0, 0.8)
		tw.tween_property(v, "position:z", 0.026, 0.8)
		# Une vis retirée est sauvegardée tout de suite, même si l'autre tient encore (v20).
		Jeu.demander_sauvegarde()
	else:
		v.position.z = 0.026
	if vis_retirees[0] and vis_retirees[1]:
		Jeu.poser("vis_retirees")
		if avec_animation:
			Jeu.dire("Les deux vis sont desserrées. Le cache peut s'ouvrir.")


func ouvrir_cache(avec_animation: bool) -> void:
	cache_ouvert = true
	logement.desactive = false
	if avec_animation:
		Sons.jouer("sfx_trappe", cache.global_position)
		Geste.animation(cache).tween_property(cache, "rotation_degrees:y", -115.0, 0.5).set_trans(Tween.TRANS_SINE)
	else:
		cache.rotation_degrees.y = -115.0
	Jeu.poser("panneau_ouvert")


func fermer_cache(avec_animation: bool) -> void:
	cache_ouvert = false
	logement.desactive = true
	if avec_animation:
		Sons.jouer("sfx_trappe", cache.global_position, 0.0, 0.8)
		Geste.animation(cache).tween_property(cache, "rotation_degrees:y", 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	else:
		cache.rotation_degrees.y = 0.0
	if Jeu.a("fusible_installe"):
		_alimenter(avec_animation)


func installer_fusible(o: Objet, avec_animation: bool) -> void:
	if o != null:
		o.consommer()
	fusible_visuel.visible = true
	logement.accepte = []
	Jeu.poser("fusible_installe")
	if avec_animation:
		Sons.jouer("sfx_fusible", logement.global_position)
		Jeu.dire("La cartouche s'enclenche. Reste à refermer le cache.")


func _alimenter(avec_animation: bool) -> void:
	if Jeu.a("digicode_alimente") and not avec_animation:
		_rafraichir_ecran()
		return
	Jeu.poser("digicode_alimente")
	saisie = ""
	_rafraichir_ecran()
	if avec_animation:
		Sons.jouer("sfx_allumage", ecran.global_position)
		Jeu.dire("Le digicode s'allume.")


func appuyer_touche(valeur: String, t: Bouton) -> void:
	# Petit enfoncement visuel
	var tw := create_tween()
	tw.tween_property(t, "position:z", 0.035, 0.05)
	tw.tween_property(t, "position:z", 0.04, 0.08)
	if not Jeu.a("digicode_alimente"):
		Sons.jouer("sfx_clic", t.global_position, -8.0, 0.6)
		return
	if Jeu.a("porte_deverrouillee"):
		Sons.jouer("sfx_touche", t.global_position, -6.0)
		return
	Sons.jouer("sfx_touche", t.global_position)
	match valeur:
		"EFFACER":
			saisie = ""
		"VALIDER":
			if saisie == Jeu.CODE:
				_deverrouiller_porte(true)
				return
			Sons.jouer("sfx_erreur", t.global_position)
			_message_ecran("CODE INCORRECT")
			saisie = ""
			return
		_:
			if saisie.length() < 4:
				saisie += valeur
	_rafraichir_ecran()


func _message_ecran(txt: String) -> void:
	ecran.text = txt
	ecran.font_size = 30
	_message_ecran_jusqua = Jeu.temps() + 1.6


func _rafraichir_ecran() -> void:
	if not Jeu.a("digicode_alimente"):
		ecran.text = "HORS SERVICE"
		ecran.font_size = 30
		ecran.modulate = Color(0.45, 0.5, 0.45)
		voyant_digicode.material_override = Fab.simple("led_off", Color("#202020"))
		return
	if Jeu.a("porte_deverrouillee"):
		ecran.text = "ACCÈS AUTORISÉ"
		ecran.font_size = 28
		ecran.modulate = Color(0.55, 1.0, 0.6)
		voyant_digicode.material_override = Fab.emissif("led_verte", Color("#3cff5a"), 3.0)
		return
	var s := saisie
	while s.length() < 4:
		s += "-"
	ecran.text = s
	ecran.font_size = 48
	ecran.modulate = Color(0.6, 1.0, 0.65)
	voyant_digicode.material_override = Fab.emissif("led_blanche", Color("#f4f4f4"), 2.5)


func _deverrouiller_porte(avec_animation: bool) -> void:
	Jeu.poser("porte_deverrouillee")
	_rafraichir_ecran()
	if avec_animation:
		Sons.jouer("sfx_succes", ecran.global_position)
		get_tree().create_timer(0.6).timeout.connect(func(): Sons.jouer("sfx_verrou", porte.global_position + Vector3(0.9, 1.0, 0)))
		Jeu.dire("Un déclic métallique. La porte est déverrouillée.", 3.0)


func _activer_porte() -> void:
	if not Jeu.a("porte_deverrouillee"):
		Sons.jouer("sfx_verrou", porte.global_position + Vector3(0.9, 1.0, 0), -8.0, 1.3)
		if Jeu.a("digicode_alimente"):
			Jeu.dire("Verrouillée. Le digicode attend un code.")
		else:
			Jeu.dire("Verrouillée. Le digicode est éteint.")
		return
	if porte_ouverte:
		return
	ouvrir_porte(true)


## Ouvre la porte. Avec animation, le passage ne se libère que lorsque le vantail a assez
## tourné (v20, voir _surveiller_porte) : on ne traverse plus une porte encore fermée à l'écran,
## et tant qu'elle n'est pas ouverte la partie ne retient que « porte déverrouillée ».
func ouvrir_porte(avec_animation: bool) -> void:
	porte_ouverte = true
	if avec_animation:
		Sons.jouer("sfx_porte", porte.global_position + Vector3(0.5, 1.0, 0), 6.0)
		Geste.animation(porte).tween_property(porte, "rotation_degrees:y", 95.0, DUREE_PORTE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		Sons.etouffer_couloir(false, 2.0)
	else:
		porte.rotation_degrees.y = 95.0
		Sons.etouffer_couloir(false)
		_liberer_passage()


## Le vantail est assez ouvert : le bloc invisible est retiré, le couloir est accessible.
func _liberer_passage() -> void:
	if passage_libre:
		return
	passage_libre = true
	porte_ouverte = true
	bloqueur_porte.set_deferred("disabled", true)
	Jeu.poser("porte_ouverte")


## Pendant que la porte s'ouvre : le passage se libère quand le vantail a assez tourné.
func _surveiller_porte() -> void:
	if not porte_ouverte or passage_libre:
		return
	if porte.rotation_degrees.y >= ANGLE_PASSAGE:
		_liberer_passage()
	elif not Geste.animation_en_cours(porte):
		# Ouverture interrompue : elle reprend d'où elle en est (jamais de porte coincée).
		var reste: float = clampf((95.0 - porte.rotation_degrees.y) / 95.0, 0.0, 1.0)
		Geste.animation(porte).tween_property(porte, "rotation_degrees:y", 95.0, maxf(0.2, DUREE_PORTE * reste)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


# =========================================================================
# Couloir et sortie
# =========================================================================

## Téléportation : partout dans la chambre, dans le couloir seulement une fois la porte ouverte.
static func destination_permise(p: Vector3) -> bool:
	if p.x > 0.15 and p.x < L - 0.15 and p.z > 0.15 and p.z < P - 0.15:
		return true
	if not Jeu.a("porte_ouverte"):
		return false
	return p.x > 1.65 and p.x < 3.95 and p.z >= P - 0.15 and p.z < 8.5


func _couloir() -> void:
	lot_couloir = Fab.Lot.new()
	var mur := Fab.m_mur()
	var z0 := P + E
	var z1 := 8.6
	var x0 := 1.6
	var x1 := 4.0
	var hc := 2.6
	var sol := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(x1 - x0, 0.1, z1 - z0)
	sol.mesh = bm
	sol.position = Vector3((x0 + x1) / 2, -0.05, (z0 + z1) / 2)
	sol.material_override = Fab.shader_mat("res://shaders/sol.gdshader")
	sol.layers = COUCHE_COULOIR
	add_child(sol)
	Fab.collision(monde, bm.size, sol.position)
	var murs := [
		[Vector3(x1 - x0, 0.1, z1 - z0), Vector3((x0 + x1) / 2, hc + 0.05, (z0 + z1) / 2), Fab.m_plafond()],
		[Vector3(0.15, hc, z1 - z0), Vector3(x0 - 0.075, hc / 2, (z0 + z1) / 2), mur],
		[Vector3(0.15, hc, z1 - z0), Vector3(x1 + 0.075, hc / 2, (z0 + z1) / 2), mur],
		[Vector3(x1 - x0, hc, 0.15), Vector3((x0 + x1) / 2, hc / 2, z1 + 0.075), mur],
	]
	for m in murs:
		lot_couloir.boite(m[0], Fab.t_pos(m[1]), m[2])
		Fab.collision(monde, m[0], m[1])
	# Lumière de secours rouge, faible, qui n'éclaire que le couloir (et son plafonnier)
	lumiere_couloir = OmniLight3D.new()
	lumiere_couloir.name = "LumiereCouloir"
	lumiere_couloir.light_color = Color("#b8403a")
	lumiere_couloir.light_energy = ENERGIE_COULOIR
	lumiere_couloir.omni_range = 3.6
	lumiere_couloir.light_cull_mask = COUCHE_COULOIR
	lumiere_couloir.position = Vector3(2.8, 2.3, 7.4)
	add_child(lumiere_couloir)
	lot_couloir.boite(Vector3(0.34, 0.05, 0.12), Fab.t_pos(Vector3(2.8, hc - 0.025, 7.4)), Fab.emissif("secours", Color("#c4463c"), 1.5))
	_sortie_de_secours(z1)
	lot_couloir.valider(self, "Couloir", COUCHE_COULOIR)
	_son_alarme = AudioStreamPlayer3D.new()
	_son_alarme.name = "Alarme"
	_son_alarme.bus = "Couloir"
	_son_alarme.stream = Sons.flux("amb_alarme", true)
	_son_alarme.volume_db = VOLUME_ALARME
	_son_alarme.unit_size = 5.0
	_son_alarme.max_distance = 30.0
	add_child(_son_alarme)
	_son_alarme.position = Vector3(2.8, 2.3, 8.3)
	Sons.ambiance(self, "amb_couloir", Vector3(2.8, 1.5, 7.0), -6.0, 3.0, "Couloir")
	Sons.etouffer_couloir(true)
	# Déclencheur de fin de chapitre : tout le couloir (v20), et plus seulement une bande
	# derrière la porte, qu'une téléportation au fond du couloir enjambait.
	sortie = Area3D.new()
	sortie.name = "Sortie"
	sortie.collision_layer = 0
	sortie.collision_mask = 8
	sortie.monitoring = true
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	var z_debut := 5.3
	b.size = Vector3(x1 - x0, 2.0, z1 - z_debut)
	cs.shape = b
	sortie.add_child(cs)
	sortie.position = Vector3((x0 + x1) / 2, 1.0, (z_debut + z1) / 2)
	add_child(sortie)
	sortie.body_entered.connect(func(_b): franchir_seuil())


func franchir_seuil() -> void:
	if chapitre_fini or not Jeu.a("porte_deverrouillee") or not passage_libre:
		return
	chapitre_fini = true
	# Le rapport de sortie est figé ici : ce qui se passe ensuite dans le couloir ne le change plus.
	Jeu.figer_bilan()
	Jeu.poser("chapitre_2")
	Jeu.point_controle = "chapitre_2"
	Jeu.sauvegarder()
	fin_chapitre.emit()


## La sortie au bout du couloir (v19) : porte double en métal, hublots grillagés, barres
## anti-panique et enseigne verte « SORTIE ». À la fin du chapitre elle se verrouille.
func _sortie_de_secours(z: float) -> void:
	var cx := SORTIE_SECOURS.x
	var h := 2.08
	var lv := 0.78
	var cadre := Fab.m_metal_brut()
	for cote in [-1.0, 1.0]:
		lot_couloir.boite(Vector3(0.09, h + 0.09, 0.1), Fab.t_pos(Vector3(cx + cote * (lv + 0.045), (h + 0.09) / 2, z - 0.05)), cadre)
	lot_couloir.boite(Vector3(2 * lv + 0.18, 0.09, 0.1), Fab.t_pos(Vector3(cx, h + 0.045, z - 0.05)), cadre)
	for cote in [-1.0, 1.0]:
		var x: float = cx + cote * (lv / 2 + 0.004)
		lot_couloir.boite(Vector3(lv - 0.008, h, 0.05), Fab.t_pos(Vector3(x, h / 2, z - 0.035)), Fab.m_metal_vert())
		# Hublot grillagé (noir : personne derrière), son cadre, la barre anti-panique, la plaque de pied
		lot_couloir.boite(Vector3(0.3, 0.46, 0.008), Fab.t_pos(Vector3(x, 1.55, z - 0.063)), cadre)
		lot_couloir.boite(Vector3(0.25, 0.41, 0.008), Fab.t_pos(Vector3(x, 1.55, z - 0.068)), Fab.materiau_nomme("judas"))
		lot_couloir.boite(Vector3(lv - 0.16, 0.05, 0.05), Fab.t_pos(Vector3(x, 1.02, z - 0.085)), Fab.simple("barre_issue", Color("#b9b7ae"), 0.45, 0.1))
		lot_couloir.boite(Vector3(lv - 0.008, 0.22, 0.006), Fab.t_pos(Vector3(x, 0.11, z - 0.062)), cadre)
	enseigne_sortie = Fab.boite(self, Vector3(0.6, 0.18, 0.05), Vector3(cx, h + 0.25, z - 0.03), Fab.emissif("enseigne_sortie", Color("#2fae5a"), 1.8))
	enseigne_sortie.name = "EnseigneSortie"
	enseigne_sortie.layers = COUCHE_COULOIR
	texte_sortie = Fab.texte(self, "SORTIE", Vector3(cx, h + 0.25, z - 0.058), 96, 0.0011, Vector3(0, 180, 0), Color("#f4fff5"))
	texte_sortie.name = "TexteSortie"
	texte_sortie.shaded = false


## Fin du chapitre (v19) : la sirène part et la lumière rouge du couloir bat lentement.
## Mode sans clignotement : la lumière monte une fois et reste fixe.
func alerte_couloir(oui: bool) -> void:
	alerte = oui
	_t_alerte = 0.0
	if _tween_alarme != null and _tween_alarme.is_valid():
		_tween_alarme.kill()
	if oui:
		# L'interphone se tait : l'annonce d'alerte passe avant tout.
		_hp_appel.stop()
		voyant_appel.visible = false
		_son_alarme.volume_db = VOLUME_ALARME
		_son_alarme.play()
	else:
		_son_alarme.stop()
		lumiere_couloir.light_energy = ENERGIE_COULOIR


## Battement lent et doux de la lumière d'alerte (jamais d'éclair), au plus fort pendant la sirène.
static func energie_alerte(t: float) -> float:
	var k := 0.5 - 0.5 * cos((t + 0.35) / PERIODE_ALERTE * TAU)
	return lerpf(ENERGIE_COULOIR, lerpf(0.45, 2.4, k), minf(1.0, t / 0.4))


func _animer_alerte(delta: float) -> void:
	if not alerte:
		return
	_t_alerte += delta
	if Jeu.reglages["sans_clignotement"]:
		lumiere_couloir.light_energy = minf(ENERGIE_ALERTE_FIXE, ENERGIE_COULOIR + _t_alerte * 2.0)
	else:
		lumiere_couloir.light_energy = energie_alerte(_t_alerte)


## Les issues se verrouillent : l'enseigne verte « SORTIE » passe au rouge « CONDAMNÉE ».
## avec_effet : bruit du verrou, et la sirène baisse pendant que l'écran passe au noir.
func verrouiller_issue(avec_effet := true) -> void:
	issue_verrouillee = true
	enseigne_sortie.material_override = Fab.emissif("enseigne_condamnee", Color("#d92b1e"), 2.2)
	texte_sortie.text = "CONDAMNÉE"
	texte_sortie.font_size = 64
	if not avec_effet:
		return
	Sons.jouer("sfx_verrou_issue", SORTIE_SECOURS, 2.0)
	if _son_alarme.playing:
		regler_alarme(-40.0, 2.5)


## Monte ou baisse la sirène en douceur.
func regler_alarme(volume_db: float, duree: float) -> void:
	if _tween_alarme != null and _tween_alarme.is_valid():
		_tween_alarme.kill()
	_tween_alarme = create_tween()
	_tween_alarme.tween_property(_son_alarme, "volume_db", volume_db, duree)


# =========================================================================
# Décor mural, lumières, ambiances
# =========================================================================

func _decor_mural() -> void:
	# Plaque « 17 »
	lot.boite(Vector3(0.18, 0.13, 0.01), Fab.t_pos(Vector3(1.85, 1.75, P - 0.005)), Fab.m_metal_brut())
	Fab.texte(self, "17", Vector3(1.85, 1.75, P - 0.011), 96, 0.0011, Vector3(0, 180, 0), Color("#1e1d1a"))
	# Haut-parleur au-dessus de la porte (modèle 3D)
	lot.modele("HautParleur")
	# Néon : réglette (modèle 3D), tiges et tube
	lot.modele("Reglette")
	lot.cylindre(0.006, 0.2, Fab.t_pos(Vector3(2.3, 2.82 + 0.1, 2.4)), Fab.m_metal_brut(), 6)
	lot.cylindre(0.006, 0.2, Fab.t_pos(Vector3(3.3, 2.82 + 0.1, 2.4)), Fab.m_metal_brut(), 6)
	neon_tube = Fab.cylindre(self, 0.016, 1.15, Vector3(2.8, 2.775, 2.4), Fab.emissif("neon", Color("#dff1ff"), 3.0), Vector3(0, 0, 90), 10)
	neon_tube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lot.boite(Vector3(L - 0.4, 0.05, 0.05), Fab.t_pos(Vector3(L / 2, H - 0.06, 4.55)), Fab.m_metal_vert())
	# Affiches anciennes (décor)
	var aff := Fab.simple("affiche", Color("#cfc5a6"), 0.95)
	lot.boite(Vector3(0.005, 0.42, 0.3), Fab.t_pos(Vector3(0.004, 1.55, 1.9), Vector3(0, 0, 2)), aff)
	Fab.texte(self, "RÈGLEMENT\nINTÉRIEUR\n\n1. Silence après 21 h\n2. Les visites sont\nsuspendues\n3. Signaler toute\nanomalie au personnel", Vector3(0.009, 1.55, 1.9), 24, 0.0008, Vector3(0, 90, 0))
	# Lampe de chevet (interrupteur)
	var lampe := Bouton.new()
	lampe.name = "LampeChevet"
	lampe.nom = "Lampe de chevet"
	lampe.position = Vector3(1.6, 0.78, 0.74)
	add_child(lampe)
	# Pied, tige, douille et fil : modèle 3D, fixe. L'abat-jour et l'ampoule changent d'aspect.
	lot.modele("LampeChevet", lampe.transform)
	var abat := Fab.instance_modele(lampe, "AbatJour")
	var mat_abat := StandardMaterial3D.new()
	mat_abat.albedo_color = Color("#56614f")
	mat_abat.roughness = 0.8
	mat_abat.emission_enabled = true
	mat_abat.emission = Color("#ffb66b")
	mat_abat.emission_energy_multiplier = 0.25
	abat.material_override = mat_abat
	_mat_abat_chevet = mat_abat
	chevet_ampoule = Fab.instance_modele(lampe, "Ampoule")
	chevet_ampoule.material_override = Fab.emissif("ampoule", Color("#ffcf8a"), 3.0)
	# La lumière est dans l'ampoule : l'ampoule ne fait pas d'ombre, l'abat-jour oui.
	chevet_ampoule.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lampe.forme_boite(Vector3(0.22, 0.42, 0.22), Vector3(0, 0.21, 0))
	lampe.sur_activer = func(_t):
		regler_chevet(not chevet_allumee)
		Sons.jouer("sfx_clic", lampe.global_position)
	lampe.fn_invite = func(_t): return "Éteindre la lampe de chevet" if chevet_allumee else "Allumer la lampe de chevet"


func _lumieres() -> void:
	var pc := not Jeu.mobile
	neon_spot = SpotLight3D.new()
	neon_spot.name = "Neon"
	neon_spot.light_color = Color("#e2ede8")
	neon_spot.light_energy = _energie_neon
	neon_spot.spot_range = 4.6
	neon_spot.spot_angle = 72.0
	neon_spot.spot_attenuation = 0.8
	neon_spot.shadow_enabled = true
	neon_spot.shadow_blur = 1.5
	neon_spot.light_volumetric_fog_energy = 0.6
	neon_spot.position = Vector3(2.8, 2.74, 2.4)
	neon_spot.rotation_degrees = Vector3(-90, 0, 0)
	lumieres.add_child(neon_spot)
	neon_fill = OmniLight3D.new()
	neon_fill.light_color = Color("#b4c1bb")
	neon_fill.light_energy = _energie_appoint
	neon_fill.omni_range = 5.5
	neon_fill.omni_attenuation = 1.4
	neon_fill.position = Vector3(2.8, 2.2, 2.4)
	lumieres.add_child(neon_fill)
	chevet_lumiere = OmniLight3D.new()
	chevet_lumiere.light_color = Color("#ffb470")
	chevet_lumiere.light_energy = 0.75
	chevet_lumiere.omni_range = 2.3
	chevet_lumiere.omni_attenuation = 1.6
	# Sur PC, l'abat-jour fait de l'ombre : cône de lumière sur la table et rond au plafond.
	chevet_lumiere.shadow_enabled = pc
	chevet_lumiere.add_to_group(Qualite.GROUPE_OMBRES)
	chevet_lumiere.shadow_opacity = 0.7  # le tissu de l'abat-jour laisse passer un peu de lumière
	chevet_lumiere.shadow_bias = 0.02
	chevet_lumiere.shadow_normal_bias = 0.6
	chevet_lumiere.position = Vector3(1.6, 1.08, 0.74)
	lumieres.add_child(chevet_lumiere)
	fenetre_lumiere = SpotLight3D.new()
	fenetre_lumiere.light_color = Color("#5b7fa8")
	fenetre_lumiere.light_energy = ENERGIE_FENETRE
	fenetre_lumiere.spot_range = 5.5
	fenetre_lumiere.spot_angle = 34.0
	fenetre_lumiere.shadow_enabled = pc
	fenetre_lumiere.add_to_group(Qualite.GROUPE_OMBRES)
	fenetre_lumiere.light_volumetric_fog_energy = 1.2
	fenetre_lumiere.position = Vector3(2.95, 2.9, -1.2)
	lumieres.add_child(fenetre_lumiere)
	fenetre_lumiere.look_at_from_position(fenetre_lumiere.position, Vector3(2.7, 0.0, 2.2), Vector3.UP)
	# Les lumières de la chambre n'éclairent pas le couloir (pas de fuite à travers les murs).
	for lum in [neon_spot, neon_fill, chevet_lumiere, fenetre_lumiere]:
		(lum as Light3D).light_cull_mask = 0xFFFFF & ~COUCHE_COULOIR
	# Sonde de réflexion (miroir, métal, sol mouillé) calculée une fois.
	# Boîte un peu plus grande que la pièce pour que le miroir, collé au mur, soit pleinement couvert.
	var sonde := ReflectionProbe.new()
	sonde.size = Vector3(L + 0.6, H + 0.4, P + 0.6)
	sonde.position = Vector3(L / 2, H / 2, P / 2)
	sonde.origin_offset = Vector3(0, 1.6 - H / 2, 0)
	sonde.blend_distance = 0.2
	sonde.box_projection = true
	sonde.interior = true
	sonde.cull_mask = 1 | COUCHE_COULOIR
	sonde.update_mode = ReflectionProbe.UPDATE_ONCE
	sonde.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	add_child(sonde)


func _ambiances() -> void:
	Sons.ambiance(self, "amb_ventilation", Vector3(2.8, 2.8, 4.5), -12.0, 3.0)
	Sons.ambiance(self, "amb_neon", Vector3(2.8, 2.78, 2.4), -20.0, 2.0)
	_poussiere()


## Poussière qui flotte dans la pièce (PC) : elle ne se voit que là où la lumière la touche.
func _poussiere() -> void:
	if Jeu.mobile:
		return
	var p := GPUParticles3D.new()
	p.name = "Poussiere"
	p.amount = 180
	p.lifetime = 16.0
	p.preprocess = 16.0
	p.position = Vector3(2.9, 1.35, 1.3)
	p.visibility_aabb = AABB(Vector3(-1.6, -1.4, -1.4), Vector3(3.2, 2.8, 2.8))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(1.3, 1.15, 1.2)
	pm.direction = Vector3(0.3, 0.2, 0.4)
	pm.spread = 180.0
	pm.initial_velocity_min = 0.004
	pm.initial_velocity_max = 0.018
	pm.gravity = Vector3(0, -0.002, 0)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.4
	pm.turbulence_noise_speed_random = 0.2
	pm.turbulence_influence_min = 0.02
	pm.turbulence_influence_max = 0.05
	pm.scale_min = 0.5
	pm.scale_max = 1.3
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.2, Color(1, 1, 1, 1))
	g.add_point(0.8, Color(1, 1, 1, 1))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	pm.color_ramp = gt
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.0035, 0.0035)
	var rond := Gradient.new()
	rond.set_color(0, Color(1, 1, 1, 1))
	rond.set_color(1, Color(1, 1, 1, 0))
	var tache := GradientTexture2D.new()
	tache.gradient = rond
	tache.width = 16
	tache.height = 16
	tache.fill = GradientTexture2D.FILL_RADIAL
	tache.fill_from = Vector2(0.5, 0.5)
	tache.fill_to = Vector2(1.0, 0.5)
	var m := StandardMaterial3D.new()
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tache
	m.albedo_color = Color(0.85, 0.85, 0.8, 0.35)
	m.roughness = 1.0
	q.material = m
	p.draw_pass_1 = q
	add_child(p)


## Orage, radiateur qui cogne, bruits dans le couloir : de temps en temps, au hasard.
func _evenements(delta: float) -> void:
	if not evenements_auto or chapitre_fini:
		return
	_prochain_orage -= delta
	_prochain_cognement -= delta
	_prochain_couloir -= delta
	if _prochain_orage <= 0.0:
		_prochain_orage = randf_range(40.0, 90.0)
		eclair(randf() < 0.35)
	if _prochain_cognement <= 0.0:
		_prochain_cognement = randf_range(50.0, 110.0)
		Sons.jouer("sfx_radiateur", Vector3(2.95, 0.45, 0.2), -9.0, randf_range(0.95, 1.05))
	if _prochain_couloir <= 0.0:
		_prochain_couloir = randf_range(60.0, 130.0)
		var nom := "sfx_couloir_pas" if randf() < 0.6 else "sfx_couloir_porte"
		Sons.jouer(nom, Vector3(2.8, 1.2, 7.6), -4.0, 1.0, "Couloir")


## Éclair au loin : un flash doux à la fenêtre, parfois un second plus faible (jamais plus
## de deux en une seconde), puis le tonnerre. En mode sans clignotement : le tonnerre seul.
func eclair(proche: bool) -> void:
	var delai := randf_range(0.5, 1.2) if proche else randf_range(1.6, 3.2)
	if not Jeu.reglages["sans_clignotement"]:
		_force_eclair = 6.0 if proche else 3.5
		if _tween_eclair != null and _tween_eclair.is_valid():
			_tween_eclair.kill()
		_tween_eclair = create_tween()
		_tween_eclair.tween_method(_regler_eclair, 0.0, 1.0, 0.05)
		_tween_eclair.tween_method(_regler_eclair, 1.0, 0.2, 0.25)
		if proche:
			_tween_eclair.tween_method(_regler_eclair, 0.2, 0.6, 0.06)
		_tween_eclair.tween_method(_regler_eclair, 0.6 if proche else 0.2, 0.0, 0.8)
	var nom := "sfx_tonnerre_1" if proche else "sfx_tonnerre_2"
	get_tree().create_timer(delai).timeout.connect(Sons.jouer.bind(nom, Vector3(2.95, 3.0, -5.0), 2.0 if proche else -2.0, 1.0, "Ambiance"))


func _regler_eclair(v: float) -> void:
	fenetre_lumiere.light_energy = ENERGIE_FENETRE + v * _force_eclair
	if _mat_dehors != null:
		_mat_dehors.set_shader_parameter("eclair", v)


## Variation lumineuse de l'introduction (désactivable).
func coupure_neon() -> void:
	if Jeu.reglages["sans_clignotement"]:
		return
	_arreter_effet_neon()
	_tween_neon = create_tween()
	_tween_neon.tween_property(neon_spot, "light_energy", 0.4, 0.6)
	_tween_neon.parallel().tween_property(neon_fill, "light_energy", 0.06, 0.6)
	_tween_neon.tween_interval(2.5)
	_tween_neon.tween_property(neon_spot, "light_energy", _energie_neon, 0.6)
	_tween_neon.parallel().tween_property(neon_fill, "light_energy", _energie_appoint, 0.6)


## Le néon baisse doucement de temps en temps, avec son grésillement.
## Jamais de variation rapide (aucun effet stroboscopique), et rien du tout en mode sans clignotement.
func _gresillement_neon(delta: float) -> void:
	if Jeu.reglages["sans_clignotement"]:
		return
	_prochain_gresillement -= delta
	if _prochain_gresillement > 0.0:
		return
	_prochain_gresillement = randf_range(25.0, 50.0)
	_arreter_effet_neon()
	_tween_neon = create_tween()
	_tween_neon.tween_property(neon_spot, "light_energy", _energie_neon * 0.75, 0.6).set_trans(Tween.TRANS_SINE)
	_tween_neon.tween_property(neon_spot, "light_energy", _energie_neon, 0.9).set_trans(Tween.TRANS_SINE)
	Sons.jouer("sfx_gresillement", neon_spot.global_position, -14.0)


func _arreter_effet_neon() -> void:
	if _tween_neon != null and _tween_neon.is_valid():
		_tween_neon.kill()
	_tween_neon = null


func _sur_reglages() -> void:
	if Jeu.reglages["sans_clignotement"] and _tween_neon != null:
		_arreter_effet_neon()
		neon_spot.light_energy = _energie_neon
		neon_fill.light_energy = _energie_appoint
	if Jeu.reglages["sans_clignotement"] and _tween_eclair != null and _tween_eclair.is_valid():
		_tween_eclair.kill()
		_regler_eclair(0.0)


# =========================================================================
# Fabrication d'objets
# =========================================================================

func _objet(id: String, nom: String, taille: Vector3, mat: Material, pos: Vector3, rot := Vector3.ZERO, parent: Node3D = null, essentiel := false, forme := "boite") -> Objet:
	var o := Objet.new()
	o.id_objet = id
	o.nom = nom
	o.name = id
	o.essentiel = essentiel
	var mi := MeshInstance3D.new()
	mi.name = "Surface"
	var cs := CollisionShape3D.new()
	if forme == "boule":
		var sp := SphereMesh.new()
		sp.radius = taille.x / 2
		sp.height = taille.y
		sp.radial_segments = 7
		sp.rings = 4
		mi.mesh = sp
		var ss := SphereShape3D.new()
		ss.radius = taille.x / 2
		cs.shape = ss
	elif forme == "cyl":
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
		sb.size = Vector3(max(taille.x, 0.01), max(taille.y, 0.01), max(taille.z, 0.01))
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
	return o


## Flacon de pharmacie en verre brun, étiquette tournée vers l'ouest (vers la chambre).
func _habiller_flacon(f: Objet) -> void:
	Fab.habiller(f.get_node("Surface"), "Flacon")
	Fab.texte(f, "P-17\n25 mg", Vector3(-0.0251, -0.009, 0), 20, 0.0004, Vector3(0, -90, 0), Color("#2a2318"))


func _papier(id: String, nom: String, taille: Vector3, pos: Vector3, rot: Vector3, texte: String, titre: String, police := 20, parent: Node3D = null) -> Objet:
	var o := _objet(id, nom, taille, Fab.m_papier(), pos, rot, parent)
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


## Bruit des chocs (v15) : matière de chaque objet et hauteur du son (petit objet = plus aigu).
## Les papiers (lettres, notes, fragments, photo) gardent la matière « papier » par défaut.
const MATIERES := {
	"K01": ["metal", 1.5], "B01": ["metal", 1.35], "F01": ["metal", 1.2], "T01": ["metal", 1.1],
	"UV01": ["metal", 0.85], "D06": ["metal", 0.9], "P19": ["chaise", 1.0],
	"D07a": ["verre", 1.0], "D07b": ["verre", 1.05],
	"D09a": ["carton", 1.3], "D09b": ["carton", 1.0], "D09c": ["carton", 1.05],
	"D05a": ["livre", 1.0], "D05b": ["livre", 1.05], "D05c": ["livre", 1.25],
	"P03": ["tissu", 0.9], "P09": ["tissu", 1.0], "D08": ["tissu", 1.1],
	"R01": ["plastique", 1.0], "D04": ["papier", 1.0], "P20": ["couic", 1.0],
}


func _matieres() -> void:
	for id in MATIERES:
		var o: Objet = Jeu.objets.get(id)
		if o != null:
			o.matiere = MATIERES[id][0]
			o.hauteur_choc = MATIERES[id][1]


# =========================================================================
# Gags (v14) : le repas douteux sur le bureau, la grosse boîte sur l'armoire.
# Ce que ressent le joueur (voile, étoiles, vue qui penche) est dans Malaise.
# =========================================================================

func _repas() -> void:
	# Plateau de cantine (fixe) : pain rassis, cuillère, serviette, et une mouche.
	var base := Fab.t_pos(Vector3(0.97, 0.7605, 3.88))
	lot.modele("PlateauRepas", base)
	Fab.collision(monde, Vector3(0.26, 0.018, 0.36), base.origin + Vector3(0, 0.009, 0))
	var carte := Fab.boite(self, Vector3(0.05, 0.0012, 0.075), base.origin + Vector3(0.093, 0.0068, -0.08), Fab.simple("etiquette", Color("#e3dcc5"), 0.9), Vector3(0, -6, 0))
	carte.name = "MenuDuJour"
	Fab.texte(carte, "MENU DU JOUR\nRagoût du chef\n(ne pas demander)", Vector3(0, 0.0008, 0), 18, 0.00028, Vector3(-90, 90, 0), Color("#3a3128"))
	# Le bol (objet à prendre) et son ragoût gris
	repas = _objet("R01", "Bol de ragoût douteux", Vector3(0.133, 0.055, 0.133), Fab.simple("bol", Color("#d8ccb0"), 0.4), base.origin + Vector3(0, 0.0325, -0.07), Vector3.ZERO, null, false, "cyl")
	repas.mass = 0.35
	Fab.habiller(repas.get_node("Surface"), "BolRepas")
	ragout_visuel = Fab.instance_modele(repas, "Ragout")
	repas.sur_utiliser = func(): manger_repas(true)
	repas.libelle_usage = "manger"
	repas.indication_vr = "Manger : porter à la bouche (ou A / X)"
	repas.a_la_bouche = true
	# La flaque, cachée jusqu'au drame
	flaque = Fab.instance_modele(self, "Flaque")
	flaque.visible = false
	# Des mouches tournent au-dessus du plateau (on ne les entend que de près)
	_mouches = Sons.ambiance(self, "amb_mouches", base.origin + Vector3(-0.03, 0.12, 0.05), -16.0, 0.45)


func manger_repas(avec_effet := true) -> void:
	if repas_mange:
		if avec_effet:
			Jeu.dire("Le bol est vide. Heureusement.")
		return
	repas_mange = true
	Jeu.noter_betise("ragout", 7.5 if avec_effet else -1.0)
	ragout_visuel.visible = false
	repas.nom = "Bol vide"
	repas.libelle_usage = ""
	repas.indication_vr = ""
	repas.a_la_bouche = false
	Jeu.demander_sauvegarde()
	if not avec_effet:
		return
	Sons.jouer("sfx_clic", repas.global_position, -14.0, 0.7)
	# L'endroit de la flaque est retenu dès maintenant (v20) : si la partie est quittée avant
	# qu'elle arrive, elle sera là à la reprise.
	var prevu := _point_de_flaque()
	var angle := randf_range(0.0, 360.0)
	_flaque_prevue = [prevu.x, prevu.z, angle]
	vomissement.emit()
	# La flaque arrive avec le bruit d'éclaboussure, devant le joueur.
	get_tree().create_timer(1.5).timeout.connect(func():
		if is_inside_tree():
			placer_flaque(_point_de_flaque(), angle))


## Endroit du sol devant le joueur (jamais dans un meuble : on se rapproche de ses pieds si besoin).
func _point_de_flaque() -> Vector3:
	if not tete.is_valid():
		return Vector3(1.3, 0.0, 3.3)
	var t: Transform3D = tete.call()
	var avant := -t.basis.z
	avant.y = 0.0
	avant = avant.normalized() if avant.length() > 0.01 else Vector3.FORWARD
	for d in [0.5, 0.38, 0.26, 0.15, 0.0]:
		var p: Vector3 = t.origin + avant * d
		p.x = clampf(p.x, 0.25, L - 0.25)
		p.z = clampf(p.z, 0.25, P - 0.25)
		# La flaque s'étale : il faut aussi du sol libre un peu plus loin.
		if _sol_libre(p) and _sol_libre(p + avant * 0.15):
			return Vector3(p.x, 0.0, p.z)
	return Vector3(clampf(t.origin.x, 0.25, L - 0.25), 0.0, clampf(t.origin.z, 0.25, P - 0.25))


## Rien de posé au sol à cet endroit (meuble, pièce mobile) ?
func _sol_libre(p: Vector3) -> bool:
	if not is_inside_tree():
		return true
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 1.6, p.z), Vector3(p.x, -0.1, p.z), Interaction.MASQUE_MONDE | Interaction.MASQUE_INTERACTIFS)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	return r.is_empty() or (r.position as Vector3).y < 0.05


func placer_flaque(p: Vector3, angle: float) -> void:
	flaque.position = Vector3(p.x, 0.002, p.z)
	flaque.rotation_degrees = Vector3(0, angle, 0)
	flaque.visible = true
	_flaque_prevue = [p.x, p.z, angle]
	# Les mouches ont trouvé mieux que le plateau.
	if _mouches != null:
		_mouches.position = flaque.position + Vector3(0, 0.15, 0)
	Jeu.demander_sauvegarde()


func _carton_lourd() -> void:
	carton_lourd = Bouton.new()
	carton_lourd.name = "CartonLourd"
	carton_lourd.nom = "Tirer la grosse boîte"
	carton_lourd.position = Vector3(CARTON_X, CARTON_Y, CARTON_Z)
	add_child(carton_lourd)
	Fab.instance_modele(carton_lourd, "CartonLourd")
	carton_lourd.forme_boite(Vector3(0.43, 0.28, 0.40))
	var rouge := Color(0.6, 0.16, 0.12, 0.92)
	Fab.texte(carton_lourd, "LOURD", Vector3(-0.2185, -0.015, 0.0), 64, 0.0011, Vector3(0, -90, 0), rouge)
	Fab.texte(carton_lourd, "NE PAS TIRER", Vector3(-0.2185, -0.075, 0.0), 40, 0.0008, Vector3(0, -90, 0), rouge)
	Fab.texte(carton_lourd, "ARCHIVES 1987", Vector3(-0.2175, 0.108, 0.0), 30, 0.0006, Vector3(0, -90, 0), Color(0.16, 0.13, 0.10, 0.85))
	carton_lourd.fn_invite = func(_t): return "Grosse boîte d'archives" if carton_tombe else "Tirer la grosse boîte"
	carton_lourd.sur_activer = func(_t):
		if carton_tombe:
			Jeu.dire("Des dossiers de 1987 et un vieil annuaire. Ça explique la bosse.")
		else:
			faire_tomber_carton()


## En VR : la boîte tirée à la main bascule dès qu'elle dépasse du bord (sans attendre qu'on la lâche).
func _surveiller_carton() -> void:
	if carton_lourd == null or carton_tombe or carton_lourd.geste == null:
		return
	var g := carton_lourd.geste
	if g.tenue and g.progression() >= 0.6:
		if g.main != null and g.main.has_method("lacher_geste"):
			g.main.lacher_geste()
		else:
			g.finir()


func faire_tomber_carton() -> void:
	if carton_tombe:
		return
	carton_tombe = true
	Jeu.noter_betise("boite", 9.5)
	carton_lourd.desactive = true
	var depart := carton_lourd.position
	var sur_tete := false
	var tete_pos := Vector3.ZERO
	if tete.is_valid():
		tete_pos = (tete.call() as Transform3D).origin
		sur_tete = Vector2(tete_pos.x - depart.x, tete_pos.z - depart.z).length() < PORTEE_CHUTE
	var sol := _point_de_chute(tete_pos if sur_tete else Vector3.INF)
	var angle_final := randf_range(-30.0, 30.0)
	# L'endroit où elle finira est retenu dès maintenant (v20) : une partie quittée pendant
	# la chute retrouve la boîte au sol, jamais en l'air ni dans l'armoire.
	_carton_final = [sol.x, sol.z, angle_final]
	var tw := Geste.animation(carton_lourd)
	# Elle glisse et bascule par-dessus le bord de l'armoire...
	var bord := Vector3(4.86, CARTON_Y - 0.03, depart.z)
	tw.tween_property(carton_lourd, "position", bord, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(carton_lourd, "rotation_degrees:z", 28.0, 0.22).set_ease(Tween.EASE_IN)
	Sons.jouer("sfx_tiroir", depart, -6.0, 0.6)
	if sur_tete:
		# ... droit sur la tête du joueur, puis rebondit à ses pieds.
		var impact := tete_pos + Vector3(0, 0.22, 0)
		tw.tween_method(func(k: float): carton_lourd.position = _courbe(bord, impact, k), 0.0, 1.0, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(carton_lourd, "rotation_degrees", Vector3(10, angle_final * 0.5, 60), 0.38)
		tw.tween_callback(func():
			Sons.jouer("sfx_bong", impact, 4.0)
			coup_sur_la_tete.emit())
		tw.tween_method(func(k: float): carton_lourd.position = _courbe(impact, sol, k, 0.25), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(carton_lourd, "rotation_degrees", Vector3(0, angle_final, 0), 0.45)
	else:
		tw.tween_method(func(k: float): carton_lourd.position = _courbe(bord, sol, k), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(carton_lourd, "rotation_degrees", Vector3(0, angle_final, 0), 0.55)
	tw.tween_callback(func():
		Sons.jouer("sfx_carton_sol", sol, 0.0)
		poser_carton_au_sol(sol, angle_final)
		if not sur_tete:
			Jeu.dire("La boîte s'écrase au sol. Heureusement que vous n'étiez pas dessous."))
	Jeu.demander_sauvegarde()


## Arc de chute : part de a, monte un peu (hausse), retombe en b.
func _courbe(a: Vector3, b: Vector3, k: float, hausse := 0.08) -> Vector3:
	var p := a.lerp(b, k)
	p.y += hausse * 4.0 * k * (1.0 - k)
	return p


## Où la boîte finit au sol : aux pieds du joueur (côté armoire) s'il l'a reçue sur la tête,
## sinon devant l'armoire. Centre de la boîte, posée à plat.
func _point_de_chute(tete_pos: Vector3) -> Vector3:
	var devant_armoire := Vector3(4.5, DEMI_HAUTEUR_CARTON, CARTON_Z)
	if tete_pos == Vector3.INF:
		return devant_armoire
	var vers := Vector3(CARTON_X - tete_pos.x, 0, CARTON_Z - tete_pos.z)
	vers = vers.normalized() if vers.length() > 0.01 else Vector3.RIGHT
	var cote := Vector3(-vers.z, 0, vers.x)
	for decalage in [cote * 0.25, -cote * 0.25, Vector3.ZERO]:
		var p: Vector3 = tete_pos + vers * 0.55 + decalage
		p.x = clampf(p.x, 0.3, L - 0.3)
		p.z = clampf(p.z, 0.3, P - 0.3)
		if _sol_libre(p):
			return Vector3(p.x, DEMI_HAUTEUR_CARTON, p.z)
	return devant_armoire


## La boîte est au sol : on ne la traverse plus (elle bloque comme un meuble).
func poser_carton_au_sol(p: Vector3, angle: float) -> void:
	carton_tombe = true
	_carton_final = [p.x, p.z, angle]
	carton_lourd.position = Vector3(p.x, DEMI_HAUTEUR_CARTON, p.z)
	carton_lourd.rotation_degrees = Vector3(0, angle, 0)
	carton_lourd.collision_layer = Interactif.COUCHE | Interaction.MASQUE_MONDE
	carton_lourd.desactive = false
	Jeu.demander_sauvegarde()


# =========================================================================
# Gags (v16) : sonnette d'appel près du lit, robinet du lavabo, poulet en caoutchouc
# =========================================================================

func _sonnette() -> void:
	var base := Fab.t_pos(Vector3(0.0, 1.08, 0.95))
	lot.modele("BoitierAppel", base)
	sonnette = Bouton.new()
	sonnette.name = "SonnetteAppel"
	sonnette.position = base.origin + Vector3(0.034, -0.015, 0.0)
	add_child(sonnette)
	bouton_appel = Fab.instance_modele(sonnette, "BoutonAppel")
	sonnette.forme_boite(Vector3(0.04, 0.07, 0.07), Vector3(0.0, 0.0, 0.0))
	Fab.texte(self, "APPEL\nINFIRMIÈRE", base.origin + Vector3(0.0332, -0.058, 0.0), 22, 0.00032, Vector3(0, 90, 0), Color("#2a2520"))
	var sm := SphereMesh.new()
	sm.radius = 0.0075
	sm.height = 0.008
	voyant_appel = MeshInstance3D.new()
	voyant_appel.mesh = sm
	voyant_appel.material_override = Fab.emissif("voyant_appel", Color("#ffae3a"), 4.0)
	voyant_appel.position = base.origin + Vector3(0.031, 0.05, 0.0)
	voyant_appel.visible = false
	add_child(voyant_appel)
	sonnette.fn_invite = func(_t): return "Sonnette cassée" if appels >= 4 else "Appeler l'infirmière"
	sonnette.sur_activer = func(_t): appeler_infirmiere()
	_hp_appel = AudioStreamPlayer3D.new()
	_hp_appel.name = "HautParleurAppel"
	_hp_appel.bus = "Voix"
	_hp_appel.unit_size = 8.0
	_hp_appel.max_distance = 30.0
	add_child(_hp_appel)
	_hp_appel.position = HAUT_PARLEUR


func appeler_infirmiere() -> void:
	# Une sonnerie ou une réponse en cours : on attend la fin. Pendant l'alerte de la fin, plus personne n'écoute.
	if Jeu.temps() < _occupe_jusqua or chapitre_fini:
		Sons.jouer("sfx_clic", sonnette.global_position, -10.0)
		return
	_enfoncer_bouton()
	if appels >= 3:
		Sons.jouer("sfx_sonnette_cassee", sonnette.global_position, -4.0)
		Jeu.dire("Plus rien. Vous avez cassé la sonnette." if appels == 3 else "La sonnette est cassée.")
		appels = 4
		Jeu.noter_betise("sonnette", 4.0)
		Jeu.demander_sauvegarde()
		return
	Sons.jouer("sfx_sonnette", sonnette.global_position, -6.0)
	voyant_appel.visible = true
	_occupe_jusqua = Jeu.temps() + 2.2
	# Pendant l'annonce du début, personne ne répond (et ça ne compte pas).
	if not Jeu.intro_terminee:
		get_tree().create_timer(2.0).timeout.connect(func():
			voyant_appel.visible = false
			Jeu.dire("Personne ne répond… pour l'instant."))
		return
	var k := appels
	appels += 1
	Jeu.demander_sauvegarde()
	get_tree().create_timer(1.8).timeout.connect(func(): repondre_appel(k))


func repondre_appel(k: int) -> void:
	if not is_inside_tree() or chapitre_fini:
		return
	var flux := Sons.flux("voix_appel_%d" % (k + 1))
	var duree := 8.0
	if flux != null:
		_hp_appel.stream = flux
		_hp_appel.play()
		duree = flux.get_length()
	_occupe_jusqua = Jeu.temps() + duree
	Jeu.afficher_sous_titre(REPONSES_APPEL[k], duree + 0.5)
	get_tree().create_timer(duree).timeout.connect(func(): voyant_appel.visible = false)


func _enfoncer_bouton() -> void:
	var tw := Geste.animation(sonnette)
	tw.tween_property(bouton_appel, "position:x", -0.007, 0.06)
	tw.tween_property(bouton_appel, "position:x", 0.0, 0.12)


func _robinets() -> void:
	var cz := 2.775
	for i in 2:
		var r := Bouton.new()
		r.name = "Robinet%d" % i
		r.position = Vector3(5.528, 0.95, cz + (-0.1 if i == 0 else 0.1))
		add_child(r)
		Fab.instance_modele(r, "Croisillon")
		Fab.cylindre(r, 0.006, 0.004, Vector3(-0.0045, 0, 0), Fab.m_noir() if i == 0 else Fab.simple("chrome", Color("#b4b8b7"), 0.25, 1.0), Vector3(0, 0, 90), 10)
		r.forme_boite(Vector3(0.03, 0.065, 0.065))
		r.fn_invite = func(_t): return "Fermer le robinet" if robinet_ouvert else "Ouvrir le robinet"
		r.sur_activer = func(_t): ouvrir_robinet(not robinet_ouvert, i, true)
		robinets.append(r)
	# Le filet d'eau, du bec jusqu'au fond de la cuvette
	var haut := BEC_ROBINET.y
	var bas := 0.775
	var c := CylinderMesh.new()
	c.top_radius = 0.0045
	c.bottom_radius = 0.0055
	c.height = haut - bas
	c.radial_segments = 10
	c.rings = 1
	filet_eau = MeshInstance3D.new()
	filet_eau.name = "FiletEau"
	filet_eau.mesh = c
	_mat_eau = StandardMaterial3D.new()
	_mat_eau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_eau.roughness = 0.08
	_mat_eau.albedo_color = EAU_CLAIRE
	filet_eau.material_override = _mat_eau
	filet_eau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	filet_eau.position = Vector3(BEC_ROBINET.x, (haut + bas) / 2, BEC_ROBINET.z)
	filet_eau.visible = false
	add_child(filet_eau)
	# Petite éclaboussure là où l'eau touche la cuvette
	var sp := SphereMesh.new()
	sp.radius = 0.016
	sp.height = 0.008
	sp.radial_segments = 12
	sp.rings = 4
	eclabous = MeshInstance3D.new()
	eclabous.name = "Eclaboussure"
	eclabous.mesh = sp
	eclabous.material_override = _mat_eau
	eclabous.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eclabous.position = Vector3(0, bas - (haut + bas) / 2, 0)
	filet_eau.add_child(eclabous)
	_son_eau = AudioStreamPlayer3D.new()
	_son_eau.name = "Eau"
	_son_eau.bus = "Effets"
	_son_eau.stream = Sons.flux("amb_robinet", true)
	_son_eau.volume_db = -12.0
	_son_eau.unit_size = 1.5
	add_child(_son_eau)
	_son_eau.position = Vector3(BEC_ROBINET.x, 0.8, BEC_ROBINET.z)


## i : le croisillon tourné (0 = eau chaude à gauche, 1 = eau froide à droite).
func ouvrir_robinet(oui: bool, i := 1, avec_effet := true) -> void:
	if oui == robinet_ouvert:
		return
	robinet_ouvert = oui
	if oui:
		robinet_utilise = i
	var r: Node3D = robinets[robinet_utilise]
	if avec_effet:
		var tw := Geste.animation(r)
		tw.tween_property(r, "rotation_degrees:x", -90.0 if oui else 0.0, 0.35).set_trans(Tween.TRANS_SINE)
		Sons.jouer("sfx_clic", r.global_position, -12.0, 0.5)
	else:
		r.rotation_degrees.x = -90.0 if oui else 0.0
	if _tween_eau != null and _tween_eau.is_valid():
		_tween_eau.kill()
	_crachote = false
	Jeu.demander_sauvegarde()
	if not oui:
		filet_eau.visible = false
		_son_eau.stop()
		return
	if eau_claire or not avec_effet:
		eau_claire = true
		_couler(EAU_CLAIRE)
		return
	# Première fois : les tuyaux toussent, l'eau crache rouillée, puis s'éclaircit.
	eau_claire = true
	Jeu.noter_betise("robinet", 10.0)
	Sons.jouer("sfx_tuyaux", BEC_ROBINET + Vector3(0.15, 0.0, 0.0), -2.0)
	_tween_eau = create_tween()
	_tween_eau.tween_interval(0.8)
	_tween_eau.tween_callback(func():
		_mat_eau.albedo_color = EAU_ROUILLEE
		_crachote = true)
	_tween_eau.tween_interval(1.4)
	_tween_eau.tween_callback(func():
		_crachote = false
		_couler(EAU_ROUILLEE)
		Jeu.dire("L'eau sort toute brune…"))
	_tween_eau.tween_method(func(k: float): _mat_eau.albedo_color = EAU_ROUILLEE.lerp(EAU_CLAIRE, k), 0.0, 1.0, 4.0)
	_tween_eau.tween_callback(func(): Jeu.dire("… puis presque claire. Presque."))


func _couler(couleur: Color) -> void:
	_mat_eau.albedo_color = couleur
	filet_eau.visible = true
	if not _son_eau.playing:
		_son_eau.play()


## Le filet d'eau tremble un peu ; au début, il crachote par à-coups.
func _animer_eau() -> void:
	if not robinet_ouvert or filet_eau == null:
		return
	if _crachote:
		filet_eau.visible = randf() > 0.45
		var s := randf_range(0.6, 1.6)
		filet_eau.scale = Vector3(s, 1.0, s)
	elif filet_eau.visible:
		var s2 := randf_range(0.9, 1.1)
		filet_eau.scale = Vector3(s2, 1.0, s2)
		eclabous.scale = Vector3.ONE * randf_range(0.8, 1.25)


func _poulet() -> void:
	# Sur le radiateur, au chaud. Couché sur le flanc.
	poulet = _objet("P20", "Poulet en caoutchouc", Vector3(0.31, 0.16, 0.07), Fab.simple("jaune_poulet", Color("#f2cc30"), 0.45), Vector3(2.55, 0.786, 0.24), Vector3(90, 15, 0))
	poulet.mass = 0.15
	var surface := poulet.get_node("Surface") as MeshInstance3D
	Fab.habiller(surface, "Poulet")
	surface.position = Vector3(0.053, 0.0, 0.0)
	poulet.libelle_usage = "presser"
	poulet.indication_vr = "Presser : gâchette ou A / X"
	poulet.sur_utiliser = func(): presser_poulet()


func presser_poulet() -> void:
	couics += 1
	Sons.jouer("sfx_impact_couic", poulet.global_position, -2.0, randf_range(0.9, 1.15))
	if couics == 1:
		Jeu.dire("Couic.")
		Jeu.noter_betise("poulet", 4.0)
	elif couics == 10:
		Jeu.dire("Ça ne vous aidera pas à sortir. Mais ça fait du bien.")


# =========================================================================
# Gestes à la main en VR : tiroirs, armoire, cache, porte, matelas, tableau, horloge.
# La gâchette à distance garde l'action habituelle (aide pour jouer assis).
# =========================================================================

func _gestes() -> void:
	var z_tiroir := 0.875 + 0.275
	for t in [tiroir_haut, tiroir_bas]:
		var g := Geste.sur(t, Geste.Type.GLISSIERE)
		g.propriete = NodePath("position:z")
		g.ferme = z_tiroir
		g.ouvert = z_tiroir + 0.28
		g.axe_local = Vector3(0, 0, 1)
		g.poignee = Vector3(0, -0.035, 0.034)
		g.rayon = 0.09
		g.seuil = 0.4
		g.son = "sfx_tiroir"
		g.invite_ouvrir = "Tirer le tiroir"
		g.invite_fermer = "Pousser le tiroir"
	tiroir_haut.geste.verrouille = func(): return not Jeu.a("tiroir_ouvert")
	tiroir_haut.geste.sur_bloque = _activer_tiroir_haut
	tiroir_haut.geste.invite_bloque = "Tiroir verrouillé"
	tiroir_haut.geste.sur_fin = func(o):
		tiroir_haut_ouvert = o
		Jeu.demander_sauvegarde()
	tiroir_bas.geste.sur_fin = func(o):
		tiroir_bas_ouvert = o
		Jeu.demander_sauvegarde()

	for i in armoire_portes.size():
		var p: Bouton = armoire_portes[i]
		var g := Geste.sur(p, Geste.Type.CHARNIERE)
		g.propriete = NodePath("rotation_degrees:y")
		g.ferme = 0.0
		g.ouvert = -105.0 if i == 0 else 105.0
		g.axe_local = Vector3.UP
		g.poignee = Vector3(-0.032, 1.0, (1.0 if i == 0 else -1.0) * 0.5)
		g.rayon = 0.12
		g.seuil = 0.4
		g.duree_max = 0.6
		g.son = "sfx_porte"
		g.son_hauteur = 1.6
		g.invite_ouvrir = "Ouvrir l'armoire"
		g.invite_fermer = "Fermer l'armoire"
		g.sur_fin = func(o):
			armoire_ouverte[i] = o
			Jeu.demander_sauvegarde()

	var gc := Geste.sur(cache, Geste.Type.CHARNIERE)
	gc.propriete = NodePath("rotation_degrees:y")
	gc.ferme = 0.0
	gc.ouvert = -115.0
	gc.axe_local = Vector3.UP
	gc.poignee = Vector3(0.21, 0, 0.014)
	gc.rayon = 0.08
	gc.seuil = 0.4
	gc.invite_ouvrir = "Ouvrir le cache"
	gc.invite_fermer = "Refermer le cache"
	gc.invite_bloque = "Cache vissé"
	gc.verrouille = func(): return not (vis_retirees[0] and vis_retirees[1])
	gc.sur_bloque = func():
		Sons.jouer("sfx_clic", cache.global_position, -6.0, 0.6)
		Jeu.dire("Le cache est tenu par deux vis.")
	gc.sur_fin = func(o):
		if o and not cache_ouvert:
			ouvrir_cache(true)
		elif not o and cache_ouvert:
			fermer_cache(true)

	var gp := Geste.sur(porte, Geste.Type.CHARNIERE)
	gp.propriete = NodePath("rotation_degrees:y")
	gp.ferme = 0.0
	gp.ouvert = 95.0
	gp.axe_local = Vector3.UP
	gp.poignee = Vector3(0.90, 1.05, -0.07)
	gp.rayon = 0.12
	gp.seuil = 0.25
	gp.duree_max = 1.6
	gp.son = "sfx_porte"
	gp.son_db = 6.0
	gp.invite_ouvrir = "Tirer la porte"
	gp.invite_bloque = "Porte verrouillée"
	gp.disponible = func(): return not porte_ouverte
	gp.verrouille = func(): return not Jeu.a("porte_deverrouillee")
	gp.sur_bloque = _activer_porte
	gp.sur_fin = func(o):
		if o and not porte_ouverte:
			_porte_ouverte_a_la_main()

	var gm := Geste.sur(matelas, Geste.Type.CHARNIERE)
	gm.propriete = NodePath("rotation_degrees:z")
	gm.ferme = 0.0
	gm.ouvert = 28.0
	gm.axe_local = Vector3(0, 0, 1)
	gm.poignee = Vector3(0.88, 0.12, -0.9)
	gm.poignee_b = Vector3(0.88, 0.12, 0.9)
	gm.rayon = 0.14
	gm.seuil = 0.4
	gm.invite_ouvrir = "Soulever le matelas"
	gm.disponible = func(): return not matelas_leve
	gm.sur_fin = func(o):
		if o:
			soulever_matelas(true)

	var gt := Geste.sur(tableau, Geste.Type.GLISSIERE)
	gt.propriete = NodePath("position:y")
	gt.ferme = 1.40
	gt.ouvert = 1.47
	gt.axe_local = Vector3.UP
	gt.poignee = Vector3(0, 0, 0.02)
	gt.rayon = 0.28
	gt.seuil = 0.5
	gt.invite_ouvrir = "Soulever le cadre"
	gt.sur_fin = func(o):
		if o:
			decrocher_tableau(true)

	var gh := Geste.sur(horloge, Geste.Type.GLISSIERE)
	gh.propriete = NodePath("position:y")
	gh.ferme = 1.55
	gh.ouvert = 1.61
	gh.axe_local = Vector3.UP
	gh.poignee = Vector3(0, 0, 0.03)
	gh.rayon = 0.2
	gh.seuil = 0.5
	gh.invite_ouvrir = "Décrocher l'horloge"
	gh.disponible = func(): return not horloge_decrochee
	gh.sur_fin = func(o):
		if o and not horloge_decrochee:
			basculer_horloge()


	var gb := Geste.sur(carton_lourd, Geste.Type.GLISSIERE)
	gb.propriete = NodePath("position:x")
	gb.ferme = CARTON_X
	gb.ouvert = CARTON_X - 0.14
	gb.axe_local = Vector3(1, 0, 0)
	gb.poignee = Vector3(-0.215, 0.0, -0.15)
	gb.poignee_b = Vector3(-0.215, 0.0, 0.15)
	gb.rayon = 0.15
	gb.seuil = 0.5
	gb.invite_ouvrir = "Tirer la grosse boîte"
	gb.disponible = func(): return not carton_tombe
	gb.sur_fin = func(o):
		if o:
			faire_tomber_carton()


## Porte tirée à la main au-delà du premier quart : elle s'ouvre pour de bon.
func _porte_ouverte_a_la_main() -> void:
	porte.rotation_degrees.y = 95.0
	Sons.etouffer_couloir(false, 1.5)
	_liberer_passage()


# =========================================================================
# Restauration après chargement (sans animation, sans son)
# =========================================================================

func restaurer_etat() -> void:
	for id in Jeu.etats_objets:
		if Jeu.objets.has(id):
			(Jeu.objets[id] as Objet).restaurer(Jeu.etats_objets[id])
	_reparer_objets()
	if Jeu.a("matelas_souleve"):
		soulever_matelas(false)
	if Jeu.a("tiroir_ouvert"):
		_deverrouiller_tiroir(null, false)
	if Jeu.a("pochette_ouverte"):
		ouvrir_pochette(false)
	if Jeu.a("tableau_retire"):
		decrocher_tableau(false)
	if Jeu.a("poubelle_fouillee"):
		fouiller_poubelle(false)
	if Jeu.a("uv_alimentee"):
		lampe_uv.a_pile = true
	if Jeu.a("miroir_lu"):
		revelation = 1.0
	if Jeu.a("vis_retirees"):
		retirer_vis(0, false)
		retirer_vis(1, false)
	if Jeu.a("fusible_installe"):
		installer_fusible(null, false)
	if Jeu.a("digicode_alimente"):
		fermer_cache(false)
	elif Jeu.a("panneau_ouvert") and Jeu.a("vis_retirees"):
		ouvrir_cache(false)
	for id in ["D01", "D02", "D03"]:
		if Jeu.a("frag_" + id.to_lower()):
			var o: Objet = Jeu.objets.get(id)
			if o:
				o.consomme = false
				placer_fragment(o, false)
	photo.restaurer_anomalie()
	# Les objets trouvés (clé, pile, outil, fusible) restent accessibles.
	for id in ["K01", "B01", "T01", "F01"]:
		var o2: Objet = Jeu.objets.get(id)
		if o2 and o2.deplace and not o2.consomme:
			o2.activer_objet(true)
	if Jeu.a("porte_deverrouillee"):
		_rafraichir_ecran()
	if Jeu.a("porte_ouverte"):
		ouvrir_porte(false)
	appliquer_pieces(Jeu.etats_pieces)
	_rafraichir_ecran()
	# Partie terminée avant la version 20 : son rapport de sortie est figé maintenant.
	if Jeu.a("chapitre_2"):
		Jeu.figer_bilan()


## Objets utilisés par une énigme, et le drapeau posé au moment où ils l'ont été.
const OBJETS_UTILISES := {"K01": "tiroir_ouvert", "B01": "uv_alimentee", "F01": "fusible_installe", "D01": "frag_d01", "D02": "frag_d02", "D03": "frag_d03"}


## Sauvegarde qui se contredit (v20) : un objet déjà utilisé ne réapparaît pas en double, et un
## objet noté « utilisé » sans que son énigme soit faite est rendu au joueur, à son point de
## récupération (sinon la partie ne pourrait plus se finir).
func _reparer_objets() -> void:
	for id in OBJETS_UTILISES:
		var o: Objet = Jeu.objets.get(id)
		if o == null:
			continue
		var utilise: bool = Jeu.a(OBJETS_UTILISES[id])
		if utilise and not o.consomme:
			o.consommer()
		elif not utilise and o.consomme:
			_rendre_objet(o)
	# L'outil et la lampe servent plusieurs fois : ils ne disparaissent jamais.
	for id in ["T01", "UV01"]:
		var o2: Objet = Jeu.objets.get(id)
		if o2 != null and o2.consomme:
			_rendre_objet(o2)


func _rendre_objet(o: Objet) -> void:
	o.consomme = false
	o.activer_objet(true)
	o.recuperer()


## État des éléments que les drapeaux ne décrivent pas (sauvegardé avec la partie).
func etat_pieces() -> Dictionary:
	return {
		"horloge_decrochee": horloge_decrochee,
		"vis": [bool(vis_retirees[0]), bool(vis_retirees[1])],
		"armoire": [bool(armoire_ouverte[0]), bool(armoire_ouverte[1])],
		"tiroir_haut": tiroir_haut_ouvert,
		"tiroir_bas": tiroir_bas_ouvert,
		"cache_ouvert": cache_ouvert,
		"chevet": chevet_allumee,
		"repas_mange": repas_mange,
		# Flaque et boîte : l'endroit où elles finissent, même si la sauvegarde tombe pendant le gag.
		"flaque": _flaque_prevue.duplicate() if repas_mange else [],
		"carton_tombe": carton_tombe,
		"carton": _carton_final.duplicate() if carton_tombe else [],
		"appels": appels,
		"robinet": [robinet_ouvert, eau_claire, robinet_utilise],
		# Vis à moitié dévissées (v20), en degrés.
		"progres_vis": [snappedf(float(progres_vis[0]), 0.1), snappedf(float(progres_vis[1]), 0.1)],
		# Nombre de pressions sur le poulet (v20) : ses petites phrases ne se répètent pas à la reprise.
		"couics": couics,
	}


## Vérifie l'état sauvegardé des éléments de la chambre (v20) : types exacts, nombres finis,
## positions dans la chambre. Une clé absente (sauvegarde plus ancienne) ou inconnue
## (version plus récente) est acceptée. Faux : le fichier est refusé, la copie précédente sert.
static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	for cle in ["horloge_decrochee", "tiroir_haut", "tiroir_bas", "cache_ouvert", "chevet", "repas_mange", "carton_tombe"]:
		if d.has(cle) and typeof(d[cle]) != TYPE_BOOL:
			return false
	for cle in ["vis", "armoire"]:
		if d.has(cle):
			var paire = d[cle]
			if typeof(paire) != TYPE_ARRAY or paire.size() != 2 or typeof(paire[0]) != TYPE_BOOL or typeof(paire[1]) != TYPE_BOOL:
				return false
	for cle in ["flaque", "carton"]:
		if d.has(cle) and not _position_sol_valide(d[cle]):
			return false
	if d.has("appels") and (not Jeu._nombre_fini(d["appels"]) or float(d["appels"]) < 0.0 or float(d["appels"]) > 4.0):
		return false
	if d.has("robinet"):
		var rb = d["robinet"]
		if typeof(rb) != TYPE_ARRAY or rb.size() != 3 or typeof(rb[0]) != TYPE_BOOL or typeof(rb[1]) != TYPE_BOOL:
			return false
		if not Jeu._nombre_fini(rb[2]) or float(rb[2]) < 0.0 or float(rb[2]) > 1.0:
			return false
	if d.has("progres_vis"):
		var pv = d["progres_vis"]
		if typeof(pv) != TYPE_ARRAY or pv.size() != 2:
			return false
		for x in pv:
			if not Jeu._nombre_fini(x) or float(x) < 0.0 or float(x) > 360.0:
				return false
	if d.has("couics") and (not Jeu._nombre_fini(d["couics"]) or float(d["couics"]) < 0.0):
		return false
	return true


## [] (rien au sol) ou [x, z, angle] : des nombres finis, dans la chambre (à un mètre près :
## une valeur un peu trop loin est ramenée dans la chambre à la reprise), angle raisonnable.
static func _position_sol_valide(v) -> bool:
	if typeof(v) != TYPE_ARRAY:
		return false
	if v.is_empty():
		return true
	if v.size() != 3:
		return false
	for x in v:
		if not Jeu._nombre_fini(x):
			return false
	return float(v[0]) >= -1.0 and float(v[0]) <= L + 1.0 and float(v[1]) >= -1.0 and float(v[1]) <= P + 1.0 and absf(float(v[2])) <= 3600.0


## Un point du sol tiré d'une sauvegarde, ramené dans la chambre ; INF si la valeur est inutilisable.
static func _point_sol(v, marge: float) -> Vector3:
	if typeof(v) != TYPE_ARRAY or v.size() != 3 or not _position_sol_valide(v):
		return Vector3.INF
	return Vector3(clampf(float(v[0]), marge, L - marge), 0.0, clampf(float(v[1]), marge, P - marge))


## Reprise : remet ces éléments en place, sans son, sans animation et sans sauvegarde intermédiaire.
## Une sauvegarde plus ancienne sans ces informations garde le comportement d'avant.
## Les bêtises déjà faites (v19) sont retrouvées d'après l'état de la chambre.
func appliquer_pieces(d: Dictionary) -> void:
	if d.get("horloge_decrochee", false) == true:
		placer_horloge_decrochee()
	var v = d.get("vis", [])
	if typeof(v) == TYPE_ARRAY:
		for k in mini(v.size(), 2):
			if v[k] == true:
				retirer_vis(k, false)
	# Vis à moitié dévissée (v20) : elle reprend son angle et sa profondeur.
	var pv = d.get("progres_vis", [])
	if typeof(pv) == TYPE_ARRAY:
		for k in mini(pv.size(), 2):
			if vis_retirees[k] or not Jeu._nombre_fini(pv[k]):
				continue
			var degres := clampf(float(pv[k]), 0.0, Devissage.TOUR - 1.0)
			progres_vis[k] = degres
			(vis[k] as Node3D).rotation_degrees.z = degres
			(vis[k] as Node3D).position.z = 0.016 + 0.006 * degres / Devissage.TOUR
	var arm = d.get("armoire", [])
	if typeof(arm) == TYPE_ARRAY:
		for i in mini(arm.size(), armoire_portes.size()):
			if arm[i] == true and not armoire_ouverte[i]:
				armoire_ouverte[i] = true
				(armoire_portes[i] as Node3D).rotation_degrees.y = -105.0 if i == 0 else 105.0
	if d.get("tiroir_haut", true) == false and tiroir_haut_ouvert:
		tiroir_haut_ouvert = false
		tiroir_haut.position.z = 0.875 + 0.275
	if d.get("tiroir_bas", false) == true and not tiroir_bas_ouvert:
		tiroir_bas_ouvert = true
		tiroir_bas.position.z = _z_tiroir_bas + 0.28
	if d.get("cache_ouvert", false) == true and not cache_ouvert and vis_retirees[0] and vis_retirees[1] and not Jeu.a("digicode_alimente"):
		ouvrir_cache(false)
	if d.has("chevet") and typeof(d["chevet"]) == TYPE_BOOL:
		regler_chevet(d["chevet"])
	if d.get("repas_mange", false) == true:
		manger_repas(false)
		# Le malaise ne rejoue jamais ; la flaque est là, même si la partie avait été quittée
		# avant qu'elle arrive (v20 : sans position, elle est mise devant le bureau).
		var pf := _point_sol(d.get("flaque", []), 0.25)
		if pf == Vector3.INF:
			placer_flaque(Vector3(1.3, 0.0, 3.3), 0.0)
		else:
			placer_flaque(pf, float(d["flaque"][2]))
	if d.get("carton_tombe", false) == true:
		Jeu.noter_betise("boite", -1.0)
		# La boîte est au sol, jamais en l'air ni dans l'armoire (partie quittée pendant sa chute).
		var pc := _point_sol(d.get("carton", []), 0.3)
		if pc == Vector3.INF or (pc.x > 4.84 and pc.z > 0.5 and pc.z < 1.7):
			poser_carton_au_sol(Vector3(4.5, 0.0, CARTON_Z), 0.0)
		else:
			poser_carton_au_sol(pc, float(d["carton"][2]))
	var na = d.get("appels", 0)
	if Jeu._nombre_fini(na):
		appels = clampi(int(na), 0, 4)
		if appels >= 4:
			Jeu.noter_betise("sonnette", -1.0)
	var rb = d.get("robinet", [])
	if typeof(rb) == TYPE_ARRAY and rb.size() == 3:
		eau_claire = rb[1] == true
		if eau_claire:
			Jeu.noter_betise("robinet", -1.0)
		if rb[0] == true:
			ouvrir_robinet(true, clampi(int(rb[2]), 0, 1) if Jeu._nombre_fini(rb[2]) else 1, false)
	# Le poulet : le compte de ses pressions reprend (v20). Sauvegarde plus ancienne : s'il a
	# déjà couiné, il ne redit pas « Couic. » comme la première fois.
	var nc = d.get("couics", 0)
	couics = clampi(int(nc), 0, 1000000) if Jeu._nombre_fini(nc) else 0
	if couics == 0 and Jeu.betises.has("poulet"):
		couics = 1


func regler_chevet(allumee: bool) -> void:
	chevet_allumee = allumee
	chevet_lumiere.visible = allumee
	chevet_ampoule.material_override = Fab.emissif("ampoule", Color("#ffcf8a"), 3.0) if allumee else Fab.simple("ampoule_off", Color("#6b6355"), 0.4)
	_mat_abat_chevet.emission_enabled = allumee
