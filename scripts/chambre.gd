class_name Chambre
extends Node3D
## Construit la chambre 17 (plan coté V1) et porte toute la logique des énigmes E01 à E08.
## Repère : origine au coin intérieur nord-ouest, X vers l'est, Z vers le sud, Y vertical.

signal fin_chapitre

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
var photo: Photo
var miroir_texte: Label3D
var miroir_centre := Vector3(L - 0.012, 1.375, 2.775)
var revelation := 0.0
var sortie: Area3D
var chapitre_fini := false


func _ready() -> void:
	Jeu.objets.clear()
	Fab.init()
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

	_structure()
	_fenetre()
	_radiateur()
	_lit()
	_table_de_nuit()
	_armoire()
	_lavabo_miroir()
	_horloge()
	_tableau()
	_poubelle()
	_bureau()
	_porte_et_panneau()
	_couloir()
	_decor_mural()
	_lumieres()
	_ambiances()
	lot.valider(self, "Decor")
	Jeu.source_pieces = etat_pieces
	Jeu.reglages_changes.connect(_sur_reglages)


func _process(delta: float) -> void:
	_mettre_a_jour_miroir(delta)
	if _message_ecran_jusqua > 0.0 and Jeu.temps() > _message_ecran_jusqua:
		_message_ecran_jusqua = 0.0
		_rafraichir_ecran()
	_gresillement_neon(delta)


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
	# Encadrement de porte
	var cadre := Fab.m_metal_peint()
	lot.boite(Vector3(0.06, 2.2, 0.24), Fab.t_pos(Vector3(2.22, 1.1, P + 0.06)), cadre)
	lot.boite(Vector3(0.06, 2.2, 0.24), Fab.t_pos(Vector3(3.38, 1.1, P + 0.06)), cadre)
	lot.boite(Vector3(1.22, 0.06, 0.24), Fab.t_pos(Vector3(2.80, 2.18, P + 0.06)), cadre)


func _mur(taille: Vector3, pos: Vector3, mat: Material) -> void:
	lot.boite(taille, Fab.t_pos(pos), mat)
	Fab.collision(monde, taille, pos)


func _fenetre() -> void:
	var cadre := Fab.m_metal_peint()
	var x0 := 2.10
	var x1 := 3.80
	var y0 := 1.00
	var y1 := 2.55
	# Allège intérieure
	lot.boite(Vector3(x1 - x0 + 0.1, 0.04, 0.26), Fab.t_pos(Vector3(2.95, y0 - 0.02, -0.06)), Fab.m_ceramique())
	Fab.collision(monde, Vector3(x1 - x0 + 0.1, 0.04, 0.26), Vector3(2.95, y0 - 0.02, -0.06))
	# Châssis
	lot.boite(Vector3(x1 - x0, 0.05, 0.06), Fab.t_pos(Vector3(2.95, y1 - 0.025, -0.12)), cadre)
	lot.boite(Vector3(0.05, y1 - y0, 0.06), Fab.t_pos(Vector3(x0 + 0.025, (y0 + y1) / 2, -0.12)), cadre)
	lot.boite(Vector3(0.05, y1 - y0, 0.06), Fab.t_pos(Vector3(x1 - 0.025, (y0 + y1) / 2, -0.12)), cadre)
	lot.boite(Vector3(0.04, y1 - y0, 0.05), Fab.t_pos(Vector3(2.95, (y0 + y1) / 2, -0.12)), cadre)
	for i in 3:
		lot.boite(Vector3(x1 - x0, 0.03, 0.05), Fab.t_pos(Vector3(2.95, y0 + 0.39 * (i + 1), -0.12)), cadre)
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
	# Barreaux intérieurs
	var barreau := Fab.m_metal_brut()
	var n := 13
	for i in n:
		var x := x0 + 0.08 + i * (x1 - x0 - 0.16) / (n - 1)
		lot.cylindre(0.011, y1 - y0, Fab.t_pos(Vector3(x, (y0 + y1) / 2, -0.035)), barreau, 8)
	lot.boite(Vector3(x1 - x0, 0.03, 0.02), Fab.t_pos(Vector3(2.95, y0 + 0.08, -0.035)), barreau)
	lot.boite(Vector3(x1 - x0, 0.03, 0.02), Fab.t_pos(Vector3(2.95, y1 - 0.08, -0.035)), barreau)
	Fab.collision(monde, Vector3(x1 - x0, y1 - y0, 0.05), Vector3(2.95, (y0 + y1) / 2, -0.04))
	# Extérieur : pluie et bâtiments
	var dehors := MeshInstance3D.new()
	var q2 := QuadMesh.new()
	q2.size = Vector2(9.0, 5.0)
	dehors.mesh = q2
	dehors.position = Vector3(2.95, 1.9, -2.6)
	dehors.material_override = Fab.shader_mat("res://shaders/pluie.gdshader")
	dehors.name = "Dehors"
	dehors.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dehors)
	Sons.ambiance(self, "amb_pluie", Vector3(2.95, 1.8, -0.4), -4.0, 3.0)


func _radiateur() -> void:
	radiateur = Bouton.new()
	radiateur.name = "Radiateur"
	radiateur.nom = "Examiner le radiateur"
	radiateur.position = Vector3(2.95, 0, 0.225)
	add_child(radiateur)
	var m := Fab.m_metal_peint()
	for i in 16:
		var x := -0.75 + i * 0.1
		Fab.boite(radiateur, Vector3(0.06, 0.58, 0.18), Vector3(x, 0.43, 0), m)
	Fab.cylindre(radiateur, 0.025, 1.6, Vector3(0, 0.72, 0), m, Vector3(0, 0, 90))
	Fab.cylindre(radiateur, 0.025, 1.6, Vector3(0, 0.14, 0), m, Vector3(0, 0, 90))
	Fab.cylindre(radiateur, 0.02, 0.14, Vector3(-0.8, 0.07, 0), m)
	Fab.cylindre(radiateur, 0.02, 0.14, Vector3(0.8, 0.07, 0), m)
	Fab.boite(radiateur, Vector3(0.42, 0.006, 0.14), Vector3(0.3, 0.748, 0.0), m)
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
	var m := Fab.m_metal_peint()
	var x0 := 0.30
	var x1 := 1.30
	var z0 := 0.60
	var z1 := 2.70
	for x in [x0 + 0.03, x1 - 0.03]:
		for z in [z0 + 0.03, z1 - 0.03]:
			lot.cylindre(0.022, 0.46, Fab.t_pos(Vector3(x, 0.23, z)), m, 10)
		lot.cylindre(0.02, z1 - z0, Fab.t_pos(Vector3(x, 0.42, (z0 + z1) / 2), Vector3(90, 0, 0)), m, 10)
	# tête de lit (nord) et pied (sud)
	for x in [x0 + 0.03, x1 - 0.03]:
		lot.cylindre(0.022, 1.08, Fab.t_pos(Vector3(x, 0.54, z0 + 0.03)), m, 10)
		lot.cylindre(0.022, 0.86, Fab.t_pos(Vector3(x, 0.43, z1 - 0.03)), m, 10)
	for y in [0.78, 1.04]:
		lot.cylindre(0.018, x1 - x0, Fab.t_pos(Vector3((x0 + x1) / 2, y, z0 + 0.03), Vector3(0, 0, 90)), m, 10)
	lot.cylindre(0.018, x1 - x0, Fab.t_pos(Vector3((x0 + x1) / 2, 0.82, z1 - 0.03), Vector3(0, 0, 90)), m, 10)
	for i in 6:
		var x := x0 + 0.17 + i * 0.133
		lot.cylindre(0.011, 0.26, Fab.t_pos(Vector3(x, 0.91, z0 + 0.03)), m, 8)
		lot.cylindre(0.011, 0.2, Fab.t_pos(Vector3(x, 0.72, z1 - 0.03)), m, 8)
	# sommier
	lot.boite(Vector3(0.94, 0.025, 2.04), Fab.t_pos(Vector3((x0 + x1) / 2, 0.445, (z0 + z1) / 2)), Fab.m_metal_brut())
	Fab.collision(monde, Vector3(1.0, 0.455, 2.1), Vector3((x0 + x1) / 2, 0.2275, (z0 + z1) / 2))
	Fab.collision(monde, Vector3(1.0, 0.5, 0.06), Vector3((x0 + x1) / 2, 0.8, z0 + 0.03))

	# Matelas : charnière le long du bord ouest, on soulève le côté table de nuit (est).
	matelas = Bouton.new()
	matelas.name = "Matelas"
	matelas.nom = "Soulever le matelas"
	matelas.position = Vector3(0.35, 0.46, 1.655)
	add_child(matelas)
	var mm := Fab.boite(matelas, Vector3(0.9, 0.16, 1.95), Vector3(0.45, 0.08, 0), Fab.m_matelas())
	mm.name = "Mousse"
	matelas.forme_boite(Vector3(0.9, 0.16, 1.95), Vector3(0.45, 0.08, 0))
	# couture usée et légère bosse : l'indice visuel
	Fab.boite(matelas, Vector3(0.006, 0.12, 0.26), Vector3(0.902, 0.08, -0.62), Fab.simple("couture", Color("#5b5242"), 0.95))
	Fab.boite(matelas, Vector3(0.2, 0.025, 0.24), Vector3(0.78, 0.165, -0.62), Fab.m_matelas())
	# couverture repliée sur le matelas (suit le matelas)
	Fab.boite(matelas, Vector3(0.96, 0.05, 1.15), Vector3(0.45, 0.185, 0.38), Fab.m_tissu_fonce(), Vector3(0, 0, 0))
	Fab.boite(matelas, Vector3(0.05, 0.3, 1.15), Vector3(0.94, 0.05, 0.38), Fab.m_tissu_fonce())
	matelas.sur_activer = func(_t): soulever_matelas(true)

	# Clé K01 dans la poche, cachée tant que le matelas n'est pas soulevé.
	var laiton := Fab.simple("laiton", Color("#c9a45a"), 0.35, 0.55)
	var cle := _objet("K01", "Clé du tiroir", Vector3(0.07, 0.008, 0.018), laiton, Vector3(1.05, 0.47, 1.03), Vector3(0, 25, 0), null, true)
	Fab.cylindre(cle, 0.016, 0.006, Vector3(-0.045, 0, 0), laiton, Vector3.ZERO, 14)
	Fab.boite(cle, Vector3(0.012, 0.008, 0.012), Vector3(0.03, 0, 0.012), laiton)
	Fab.boite(cle, Vector3(0.05, 0.002, 0.03), Vector3(-0.09, 0, 0.01), Fab.simple("etiquette", Color("#e3dcc5"), 0.9), Vector3(0, 15, 0))
	Fab.texte(cle, "17", Vector3(-0.09, 0.0015, 0.01), 40, 0.0005, Vector3(-90, 15, 0), Color("#7a2b22"))
	cle.ancre_secours = Fab.t_pos(Vector3(1.0, 0.68, 2.3))
	cle.activer_objet(false)

	# Oreiller (décor déplaçable) et lettre N01 dessous
	var oreiller := _objet("P03", "Oreiller", Vector3(0.55, 0.1, 0.35), Fab.m_tissu(), Vector3.ZERO, Vector3.ZERO, matelas)
	oreiller.position = Vector3(0.45, 0.21, -0.795)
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
		var tw := create_tween()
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
	var m := Fab.m_metal_vert()
	var c := Vector3(1.765, 0, 0.875)
	var w := 0.57
	var d := 0.55
	lot.boite(Vector3(w, 0.03, d), Fab.t_pos(c + Vector3(0, 0.765, 0)), m)
	lot.boite(Vector3(0.02, 0.70, d), Fab.t_pos(c + Vector3(-w / 2 + 0.01, 0.40, 0)), m)
	lot.boite(Vector3(0.02, 0.70, d), Fab.t_pos(c + Vector3(w / 2 - 0.01, 0.40, 0)), m)
	lot.boite(Vector3(w, 0.70, 0.02), Fab.t_pos(c + Vector3(0, 0.40, -d / 2 + 0.01)), m)
	lot.boite(Vector3(w, 0.02, d), Fab.t_pos(c + Vector3(0, 0.06, 0)), m)
	lot.boite(Vector3(w - 0.04, 0.02, d - 0.02), Fab.t_pos(c + Vector3(0, 0.395, 0)), m)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			lot.cylindre(0.012, 0.05, Fab.t_pos(c + Vector3(sx * (w / 2 - 0.03), 0.025, sz * (d / 2 - 0.03))), Fab.m_metal_brut(), 8)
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
	# Tiroir du bas : objets sans utilité
	var boite := _objet("D09a", "Petite boîte en carton", Vector3(0.12, 0.06, 0.09), Fab.simple("carton", Color("#8a6f4d"), 0.95), Vector3.ZERO, Vector3.ZERO, tiroir_bas)
	boite.position = Vector3(-0.1, -0.025, -0.2)
	var flacon := _objet("D07a", "Flacon fermé", Vector3(0.05, 0.11, 0.05), Fab.simple("flacon", Color("#4a2a12"), 0.15, 0.0), Vector3.ZERO, Vector3.ZERO, tiroir_bas, false, "cyl")
	flacon.position = Vector3(0.12, -0.0, -0.25)


func _tiroir(pos_face: Vector3, nom: String) -> Bouton:
	var t := Bouton.new()
	t.name = nom.replace(" ", "")
	t.nom = nom
	t.position = pos_face
	add_child(t)
	var m := Fab.m_metal_vert()
	Fab.boite(t, Vector3(0.53, 0.15, 0.02), Vector3(0, 0, 0.0), m)
	Fab.boite(t, Vector3(0.5, 0.01, 0.48), Vector3(0, -0.06, -0.24), Fab.m_metal_brut())
	Fab.boite(t, Vector3(0.01, 0.09, 0.48), Vector3(-0.245, -0.02, -0.24), Fab.m_metal_brut())
	Fab.boite(t, Vector3(0.01, 0.09, 0.48), Vector3(0.245, -0.02, -0.24), Fab.m_metal_brut())
	Fab.boite(t, Vector3(0.5, 0.09, 0.01), Vector3(0, -0.02, -0.475), Fab.m_metal_brut())
	Fab.cylindre(t, 0.008, 0.12, Vector3(0, -0.03, 0.025), Fab.m_metal_brut(), Vector3(0, 0, 90), 8)
	t.forme_boite(Vector3(0.53, 0.15, 0.03), Vector3(0, 0, 0))
	t.forme_boite(Vector3(0.5, 0.01, 0.48), Vector3(0, -0.06, -0.24))
	t.forme_boite(Vector3(0.01, 0.09, 0.48), Vector3(-0.245, -0.02, -0.24))
	t.forme_boite(Vector3(0.01, 0.09, 0.48), Vector3(0.245, -0.02, -0.24))
	t.forme_boite(Vector3(0.5, 0.09, 0.01), Vector3(0, -0.02, -0.475))
	return t


func _animer_tiroir(t: Bouton, ouvert: bool, z_ferme: float) -> void:
	Sons.jouer("sfx_tiroir", t.global_position)
	var tw := create_tween()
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


func _deverrouiller_tiroir(o: Objet, avec_animation: bool) -> void:
	if o != null:
		o.consommer()
	tiroir_haut.accepte = []
	cle_dans_serrure.visible = true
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
	var m := Fab.m_metal_peint()
	var x0 := 4.85
	var x1 := 5.45
	var z0 := 0.55
	var z1 := 1.65
	var h := 1.95
	var cx := (x0 + x1) / 2
	var cz := (z0 + z1) / 2
	lot.boite(Vector3(0.02, h, z1 - z0), Fab.t_pos(Vector3(x1 - 0.01, h / 2, cz)), m)
	lot.boite(Vector3(x1 - x0, h, 0.02), Fab.t_pos(Vector3(cx, h / 2, z0 + 0.01)), m)
	lot.boite(Vector3(x1 - x0, h, 0.02), Fab.t_pos(Vector3(cx, h / 2, z1 - 0.01)), m)
	lot.boite(Vector3(x1 - x0, 0.02, z1 - z0), Fab.t_pos(Vector3(cx, h - 0.01, cz)), m)
	lot.boite(Vector3(x1 - x0, 0.08, z1 - z0), Fab.t_pos(Vector3(cx, 0.04, cz)), m)
	lot.boite(Vector3(x1 - x0 - 0.04, 0.02, z1 - z0 - 0.04), Fab.t_pos(Vector3(cx + 0.01, 0.95, cz)), m)
	lot.cylindre(0.01, z1 - z0 - 0.04, Fab.t_pos(Vector3(cx + 0.02, 1.80, cz), Vector3(90, 0, 0)), Fab.m_metal_brut(), 8)
	Fab.collision(monde, Vector3(0.02, h, z1 - z0), Vector3(x1 - 0.01, h / 2, cz))
	Fab.collision(monde, Vector3(x1 - x0, h, 0.02), Vector3(cx, h / 2, z0 + 0.01))
	Fab.collision(monde, Vector3(x1 - x0, h, 0.02), Vector3(cx, h / 2, z1 - 0.01))
	Fab.collision(monde, Vector3(x1 - x0, 0.02, z1 - z0), Vector3(cx, h - 0.01, cz))
	Fab.collision(monde, Vector3(x1 - x0, 0.08, z1 - z0), Vector3(cx, 0.04, cz))
	Fab.collision(monde, Vector3(x1 - x0 - 0.04, 0.02, z1 - z0 - 0.04), Vector3(cx + 0.01, 0.95, cz))
	# Blouse suspendue (décor fixe)
	lot.boite(Vector3(0.08, 0.66, 0.38), Fab.t_pos(Vector3(cx + 0.02, 1.45, cz - 0.16)), Fab.simple("blouse", Color("#b9b8ad"), 0.95))
	lot.boite(Vector3(0.012, 0.03, 0.3), Fab.t_pos(Vector3(cx + 0.02, 1.79, cz - 0.16)), Fab.m_metal_brut())
	lot.boite(Vector3(0.07, 0.6, 0.32), Fab.t_pos(Vector3(cx + 0.03, 1.48, cz + 0.24)), Fab.m_tissu())
	lot.boite(Vector3(0.012, 0.03, 0.26), Fab.t_pos(Vector3(cx + 0.03, 1.79, cz + 0.24)), Fab.m_metal_brut())
	# Portes : charnières aux bords nord et sud, ouverture vers l'ouest
	for i in 2:
		var p := Bouton.new()
		p.name = "PorteArmoire%d" % i
		p.nom = "Ouvrir l'armoire"
		var zh := z0 if i == 0 else z1
		p.position = Vector3(x0 - 0.01, 0, zh)
		add_child(p)
		var sens := 1.0 if i == 0 else -1.0
		Fab.boite(p, Vector3(0.02, h - 0.04, 0.545), Vector3(0, h / 2, sens * 0.2725), m)
		Fab.boite(p, Vector3(0.025, 0.14, 0.02), Vector3(-0.02, 1.0, sens * 0.5), Fab.m_metal_brut())
		for k in 3:
			Fab.boite(p, Vector3(0.005, 0.01, 0.3), Vector3(-0.011, 1.62 + k * 0.03, sens * 0.27), Fab.m_noir())
		p.forme_boite(Vector3(0.02, h - 0.04, 0.545), Vector3(0, h / 2, sens * 0.2725))
		p.sur_activer = func(_t): _basculer_armoire(i)
		p.fn_invite = func(_t): return "Fermer l'armoire" if armoire_ouverte[i] else "Ouvrir l'armoire"
		armoire_portes.append(p)
	# Vêtements pliés et dossier médical sur l'étagère
	var plie := _objet("P09", "Vêtements pliés", Vector3(0.3, 0.08, 0.3), Fab.m_tissu(), Vector3(5.12, 1.0, 0.8))
	plie.mass = 0.5
	_objet("D09b", "Boîte en carton", Vector3(0.3, 0.22, 0.28), Fab.simple("carton", Color("#8a6f4d"), 0.95), Vector3(5.15, 0.19, 0.85)).mass = 1.0
	_objet("D09c", "Boîte en carton", Vector3(0.25, 0.18, 0.3), Fab.simple("carton2", Color("#7a6043"), 0.95), Vector3(5.15, 0.17, 1.3)).mass = 1.0
	_objet("D07b", "Flacon fermé", Vector3(0.05, 0.11, 0.05), Fab.simple("flacon", Color("#4a2a12"), 0.15), Vector3(5.1, 1.016, 1.48), Vector3.ZERO, null, false, "cyl")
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
	Sons.jouer("sfx_porte", p.global_position + Vector3(0, 1, 0), -10.0, 1.6)
	var tw := create_tween()
	tw.tween_property(p, "rotation_degrees:y", angle, 0.6).set_trans(Tween.TRANS_SINE)


# =========================================================================
# Lavabo, miroir (E04), pochette et tournevis (E06)
# =========================================================================

func _lavabo_miroir() -> void:
	var cer := Fab.m_ceramique()
	var cz := 2.775
	lot.boite(Vector3(0.55, 0.05, 0.62), Fab.t_pos(Vector3(5.23, 0.825, cz)), cer)
	lot.boite(Vector3(0.45, 0.14, 0.5), Fab.t_pos(Vector3(5.24, 0.73, cz)), cer)
	lot.boite(Vector3(0.38, 0.005, 0.42), Fab.t_pos(Vector3(5.24, 0.852, cz)), Fab.simple("bac", Color("#8f8c80"), 0.2))
	lot.cylindre(0.02, 0.4, Fab.t_pos(Vector3(5.4, 0.47, cz)), Fab.m_metal_brut(), 10)
	lot.cylindre(0.012, 0.18, Fab.t_pos(Vector3(5.5, 0.95, cz)), Fab.m_metal_brut(), 10)
	lot.cylindre(0.01, 0.12, Fab.t_pos(Vector3(5.45, 1.02, cz), Vector3(0, 0, 70)), Fab.m_metal_brut(), 8)
	lot.cylindre(0.018, 0.03, Fab.t_pos(Vector3(5.52, 0.92, cz - 0.1)), Fab.m_metal_brut(), 8)
	lot.cylindre(0.018, 0.03, Fab.t_pos(Vector3(5.52, 0.92, cz + 0.1)), Fab.m_metal_brut(), 8)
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
	lot.boite(Vector3(0.05, 0.015, 0.015), Fab.t_pos(Vector3(5.575, 0.79, 3.2)), Fab.m_metal_brut())
	Fab.boite(serviette, Vector3(0.041, 0.02, 0.22), Vector3(0, -0.1, 0), Fab.simple("liseré", Color("#8c2f2a"), 0.9))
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
	Fab.cylindre(tournevis, 0.004, 0.08, Vector3(0, 0, -0.12), Fab.m_metal_brut(), Vector3(90, 0, 0), 6)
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
	Fab.cylindre(horloge, 0.16, 0.05, Vector3.ZERO, Fab.m_metal_brut(), Vector3(90, 0, 0), 28)
	Fab.cylindre(horloge, 0.145, 0.004, Vector3(0, 0, 0.0245), Fab.simple("cadran", Color("#ddd6c2"), 0.6), Vector3(90, 0, 0), 28)
	Fab.cylindre(horloge, 0.152, 0.003, Vector3(0, 0, -0.0265), Fab.simple("dos_horloge", Color("#3b342b"), 0.9), Vector3(90, 0, 0), 28)
	Fab.boite(horloge, Vector3(0.07, 0.07, 0.022), Vector3(0, 0, -0.039), Fab.simple("mouvement", Color("#1c1d1f"), 0.55))
	Fab.texte(horloge, "QUARTZ", Vector3(0, -0.026, -0.0505), 18, 0.0006, Vector3(0, 180, 0), Color("#8f8f88"))
	for h in 12:
		var a := deg_to_rad(h * 30.0)
		var num := 12 if h == 0 else h
		Fab.texte(horloge, str(num), Vector3(sin(a) * 0.115, cos(a) * 0.115, 0.028), 40, 0.0008, Vector3.ZERO, Color("#1a1814"))
	for m in 60:
		if m % 5 == 0:
			continue
		var a2 := deg_to_rad(m * 6.0)
		Fab.boite(horloge, Vector3(0.002, 0.008, 0.001), Vector3(sin(a2) * 0.135, cos(a2) * 0.135, 0.0275), Fab.m_noir(), Vector3(0, 0, -m * 6.0))
	# Aiguilles figées à 03:17 : minute 102°, heure 98,5° depuis midi, sens horaire.
	_aiguille(102.0, 0.12, 0.006, 0.031).name = "AiguilleMinutes"
	_aiguille(98.5, 0.075, 0.01, 0.033).name = "AiguilleHeures"
	Fab.cylindre(horloge, 0.008, 0.01, Vector3(0, 0, 0.034), Fab.m_noir(), Vector3(90, 0, 0), 10)
	# Dos : trappe et pile
	trappe_horloge = Node3D.new()
	trappe_horloge.position = Vector3(0.035, 0.006, -0.0555)
	horloge.add_child(trappe_horloge)
	Fab.boite(trappe_horloge, Vector3(0.07, 0.03, 0.003), Vector3(-0.035, 0, 0), Fab.simple("trappe", Color("#2c2c2a"), 0.6))
	horloge.forme_boite(Vector3(0.32, 0.32, 0.06))
	horloge.sur_activer = func(_t): basculer_horloge()
	horloge.fn_invite = func(_t): return "Raccrocher l'horloge" if horloge_decrochee else "Décrocher l'horloge"
	var pile := _objet("B01", "Pile AA", Vector3(0.016, 0.06, 0.016), Fab.simple("pile", Color("#2d6b3f"), 0.4, 0.4), Vector3.ZERO, Vector3.ZERO, horloge, true, "cyl")
	pile.position = Vector3(0, 0.006, -0.045)
	pile.rotation_degrees = Vector3(0, 0, 90)
	Fab.cylindre(pile, 0.0081, 0.012, Vector3(0, 0.026, 0), Fab.simple("pile_bout", Color("#bdbdbd"), 0.3, 0.9), Vector3.ZERO, 10)
	pile.ancre_secours = Fab.t_pos(Vector3(5.2, 0.88, 2.45), Vector3(0, 0, 90))
	pile.activer_objet(false)


func _aiguille(angle: float, longueur: float, largeur: float, z: float) -> Node3D:
	var a := deg_to_rad(angle)
	var centre := Vector3(sin(a), cos(a), 0) * (longueur / 2 - 0.01)
	return Fab.boite(horloge, Vector3(largeur, longueur, 0.002), Vector3(centre.x, centre.y, z), Fab.simple("aiguille", Color("#121212"), 0.5), Vector3(0, 0, -angle))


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
	Fab.boite(tableau, Vector3(0.48, 0.38, 0.03), Vector3.ZERO, Fab.m_bois())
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
	Fab.cylindre(fus, 0.017, 0.012, Vector3(0, 0.03, 0), Fab.m_metal_brut(), Vector3.ZERO, 10)
	Fab.cylindre(fus, 0.017, 0.012, Vector3(0, -0.03, 0), Fab.m_metal_brut(), Vector3.ZERO, 10)
	Fab.boite(fus, Vector3(0.004, 0.03, 0.032), Vector3(0.015, 0, 0), Fab.simple("repere", Color("#d84a1b"), 0.6))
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
	var m := Fab.m_poubelle()
	var n := 14
	for i in n:
		var a := TAU * i / n
		Fab.boite(poubelle, Vector3(0.075, 0.44, 0.006), Vector3(cos(a) * 0.16, 0.22, sin(a) * 0.16), m, Vector3(0, -rad_to_deg(a) + 90, 0))
	Fab.cylindre(poubelle, 0.165, 0.012, Vector3(0, 0.44, 0), m, Vector3.ZERO, 20).scale = Vector3(1, 1, 1)
	Fab.cylindre(poubelle, 0.158, 0.01, Vector3(0, 0.005, 0), m, Vector3.ZERO, 20)
	poubelle.forme_boite(Vector3(0.32, 0.02, 0.32), Vector3(0, 0.01, 0))
	poubelle.forme_boite(Vector3(0.34, 0.42, 0.02), Vector3(0, 0.21, 0.165))
	poubelle.forme_boite(Vector3(0.34, 0.42, 0.02), Vector3(0, 0.21, -0.165))
	poubelle.forme_boite(Vector3(0.02, 0.42, 0.34), Vector3(0.165, 0.21, 0))
	poubelle.forme_boite(Vector3(0.02, 0.42, 0.34), Vector3(-0.165, 0.21, 0))
	poubelle.sur_activer = func(_t): fouiller_poubelle(true)
	poubelle.fn_invite = func(_t): return "" if poubelle_fouillee else "Fouiller la poubelle"
	var froisse := _objet("D04", "Papier froissé", Vector3(0.09, 0.08, 0.09), Fab.m_papier(), Vector3(4.73, 0.09, 3.47), Vector3(20, 30, 10), null, false, "boule")
	froisse.mass = 0.05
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
	var bois := Fab.m_bois()
	var m := Fab.m_metal_vert()
	var c := Vector3(0.675, 0, 4.075)
	lot.boite(Vector3(0.95, 0.035, 0.85), Fab.t_pos(c + Vector3(0, 0.7425, 0)), bois)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			lot.boite(Vector3(0.035, 0.725, 0.035), Fab.t_pos(c + Vector3(sx * 0.44, 0.3625, sz * 0.39)), m)
	lot.boite(Vector3(0.88, 0.08, 0.02), Fab.t_pos(c + Vector3(0, 0.68, -0.4)), m)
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
	_objet("D05a", "Livre", Vector3(0.15, 0.035, 0.22), Fab.simple("livre1", Color("#5a2a22"), 0.8), Vector3(0.32, 0.778, 4.3), Vector3(0, 8, 0)).mass = 0.4
	_objet("D05b", "Livre", Vector3(0.14, 0.03, 0.2), Fab.simple("livre2", Color("#2b3d4f"), 0.8), Vector3(0.33, 0.811, 4.3), Vector3(0, -6, 0)).mass = 0.4
	_objet("D05c", "Carnet vierge", Vector3(0.1, 0.012, 0.15), Fab.simple("carnet", Color("#6b6650"), 0.85), Vector3(1.75, 0.786, 0.72), Vector3(0, 20, 0)).mass = 0.1
	_objet("D06", "Gobelet émaillé", Vector3(0.08, 0.09, 0.08), Fab.simple("email", Color("#e8e4d6"), 0.3), Vector3(1.95, 0.826, 0.78), Vector3.ZERO, null, false, "cyl").mass = 0.15
	var chaise := _objet("P19", "Chaise", Vector3(0.42, 0.04, 0.42), Fab.m_metal_peint(), Vector3(1.575, 0.45, 3.925), Vector3(0, 90, 0))
	chaise.mass = 4.0
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			Fab.boite(chaise, Vector3(0.025, 0.45, 0.025), Vector3(sx * 0.19, -0.225, sz * 0.19), Fab.m_metal_brut())
	Fab.boite(chaise, Vector3(0.42, 0.35, 0.025), Vector3(0, 0.25, 0.2), Fab.m_metal_peint())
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
	var mp := Fab.m_metal_vert()
	Fab.boite(porte, Vector3(1.10, 2.14, 0.05), Vector3(0.55, 1.07, 0), mp)
	Fab.boite(porte, Vector3(0.3, 0.2, 0.01), Vector3(0.55, 1.62, -0.03), Fab.simple("judas", Color("#1c2126"), 0.2, 0.6))
	Fab.boite(porte, Vector3(0.9, 0.02, 0.015), Vector3(0.55, 0.3, -0.03), Fab.m_metal_brut())
	Fab.cylindre(porte, 0.012, 0.14, Vector3(0.98, 1.05, -0.06), Fab.m_metal_brut(), Vector3(0, 0, 90), 10)
	Fab.boite(porte, Vector3(0.012, 0.04, 0.04), Vector3(0.91, 1.05, -0.04), Fab.m_metal_brut())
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
	var mb := Fab.m_metal_brut()
	Fab.boite(pan, Vector3(0.26, 0.32, 0.01), Vector3(0, 0, 0.005), mb)
	Fab.boite(pan, Vector3(0.26, 0.02, 0.07), Vector3(0, 0.15, 0.035), mb)
	Fab.boite(pan, Vector3(0.26, 0.02, 0.07), Vector3(0, -0.15, 0.035), mb)
	Fab.boite(pan, Vector3(0.02, 0.28, 0.07), Vector3(-0.12, 0, 0.035), mb)
	Fab.boite(pan, Vector3(0.02, 0.28, 0.07), Vector3(0.12, 0, 0.035), mb)
	Fab.boite(pan, Vector3(0.22, 0.28, 0.002), Vector3(0, 0, 0.011), Fab.simple("fond_panneau", Color("#141615"), 0.8))
	Fab.texte(pan, "ALIM. VERROU — SECOURS", Vector3(0, 0.15, 0.0705), 18, 0.0006, Vector3.ZERO, Color("#d8d2bf"))
	# Câbles fictifs dans le boîtier
	Fab.boite(pan, Vector3(0.006, 0.1, 0.006), Vector3(-0.06, 0.06, 0.016), Fab.simple("cable_r", Color("#7a2a22"), 0.7))
	Fab.boite(pan, Vector3(0.006, 0.1, 0.006), Vector3(0.06, -0.06, 0.016), Fab.simple("cable_n", Color("#1f2a3a"), 0.7))
	# Logement du fusible (visible quand le cache est ouvert)
	logement = Bouton.new()
	logement.name = "Logement"
	logement.nom = "Logement du fusible"
	logement.position = Vector3(0, -0.01, 0.018)
	pan.add_child(logement)
	Fab.boite(logement, Vector3(0.05, 0.11, 0.012), Vector3.ZERO, Fab.simple("socle", Color("#3a3226"), 0.7))
	Fab.boite(logement, Vector3(0.006, 0.04, 0.003), Vector3(0.03, 0, 0.004), Fab.simple("repere", Color("#d84a1b"), 0.6))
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
	Fab.boite(cache, Vector3(0.23, 0.29, 0.012), Vector3(0.115, 0, 0.006), Fab.m_metal_peint())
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
		Fab.cylindre(v, 0.011, 0.008, Vector3.ZERO, Fab.m_metal_brut(), Vector3(90, 0, 0), 12)
		Fab.boite(v, Vector3(0.016, 0.002, 0.002), Vector3(0, 0, 0.0045), Fab.m_noir(), Vector3(0, 0, 30))
		v.forme_boite(Vector3(0.03, 0.03, 0.02))
		v.accepte = ["T01"]
		v.add_to_group("reception")
		v.point_reception = Vector3.ZERO
		v.rayon_reception = 0.07
		v.sur_recevoir = func(_o): retirer_vis(k, true)
		v.sur_activer = func(_t): Jeu.dire("Une vis cruciforme. Il faudrait un outil.")
		v.fn_invite = func(t): return "Dévisser" if (t != null and t.id_objet == "T01") else "Vis (il faut un outil)"
		vis.append(v)

	# Digicode : X 3,60, Y 1,20
	var dg := Node3D.new()
	dg.name = "Digicode"
	dg.position = Vector3(3.60, 1.20, P)
	dg.rotation_degrees = Vector3(0, 180, 0)
	add_child(dg)
	Fab.boite(dg, Vector3(0.18, 0.26, 0.035), Vector3(0, 0, 0.0175), Fab.simple("boitier", Color("#2a2d2c"), 0.5, 0.4))
	Fab.boite(dg, Vector3(0.14, 0.045, 0.002), Vector3(0, 0.085, 0.036), Fab.simple("ecran_fond", Color("#0b120d"), 0.3))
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
		Fab.boite(t, Vector3(0.036, 0.03, 0.01), Vector3.ZERO, Fab.simple("touche_%d" % k, coul, 0.5, 0.2))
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


func retirer_vis(k: int, avec_animation: bool) -> void:
	if vis_retirees[k]:
		return
	vis_retirees[k] = true
	var v: Bouton = vis[k]
	v.desactive = true
	if avec_animation:
		Sons.jouer("sfx_fixation", v.global_position)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(v, "rotation_degrees:z", 720.0, 0.8)
		tw.tween_property(v, "position:z", 0.026, 0.8)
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
		create_tween().tween_property(cache, "rotation_degrees:y", -115.0, 0.5).set_trans(Tween.TRANS_SINE)
	else:
		cache.rotation_degrees.y = -115.0
	Jeu.poser("panneau_ouvert")


func fermer_cache(avec_animation: bool) -> void:
	cache_ouvert = false
	logement.desactive = true
	if avec_animation:
		Sons.jouer("sfx_trappe", cache.global_position, 0.0, 0.8)
		create_tween().tween_property(cache, "rotation_degrees:y", 0.0, 0.4).set_trans(Tween.TRANS_SINE)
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


func ouvrir_porte(avec_animation: bool) -> void:
	porte_ouverte = true
	bloqueur_porte.set_deferred("disabled", true)
	if avec_animation:
		Sons.jouer("sfx_porte", porte.global_position + Vector3(0.5, 1.0, 0))
		create_tween().tween_property(porte, "rotation_degrees:y", 95.0, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		porte.rotation_degrees.y = 95.0
	Jeu.poser("porte_ouverte")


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
	# Lumière de secours rouge, faible, qui n'éclaire que le couloir
	var l := OmniLight3D.new()
	l.light_color = Color("#b8403a")
	l.light_energy = 0.7
	l.omni_range = 3.6
	l.light_cull_mask = COUCHE_COULOIR
	l.position = Vector3(2.8, 2.3, 7.4)
	add_child(l)
	lot_couloir.boite(Vector3(0.2, 0.08, 0.06), Fab.t_pos(Vector3(2.8, 2.45, z1 - 0.04)), Fab.emissif("secours", Color("#c4463c"), 1.5))
	lot_couloir.valider(self, "Couloir", COUCHE_COULOIR)
	Sons.ambiance(self, "amb_couloir", Vector3(2.8, 1.5, 7.0), -6.0, 3.0)
	# Déclencheur de fin de chapitre
	sortie = Area3D.new()
	sortie.name = "Sortie"
	sortie.collision_layer = 0
	sortie.collision_mask = 8
	sortie.monitoring = true
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(x1 - x0, 2.0, 0.6)
	cs.shape = b
	sortie.add_child(cs)
	sortie.position = Vector3((x0 + x1) / 2, 1.0, 5.6)
	add_child(sortie)
	sortie.body_entered.connect(func(_b): franchir_seuil())


func franchir_seuil() -> void:
	if chapitre_fini or not Jeu.a("porte_deverrouillee") or not porte_ouverte:
		return
	chapitre_fini = true
	Jeu.poser("chapitre_2")
	Jeu.point_controle = "chapitre_2"
	Jeu.sauvegarder()
	fin_chapitre.emit()


# =========================================================================
# Décor mural, lumières, ambiances
# =========================================================================

func _decor_mural() -> void:
	# Plaque « 17 »
	lot.boite(Vector3(0.18, 0.13, 0.01), Fab.t_pos(Vector3(1.85, 1.75, P - 0.005)), Fab.m_metal_brut())
	Fab.texte(self, "17", Vector3(1.85, 1.75, P - 0.011), 96, 0.0011, Vector3(0, 180, 0), Color("#1e1d1a"))
	# Haut-parleur au-dessus de la porte
	lot.boite(Vector3(0.24, 0.24, 0.08), Fab.t_pos(Vector3(2.8, 2.55, P - 0.04)), Fab.simple("hp", Color("#3d403d"), 0.6, 0.3))
	for k in 6:
		lot.boite(Vector3(0.18, 0.01, 0.005), Fab.t_pos(Vector3(2.8, 2.48 + k * 0.028, P - 0.083)), Fab.m_noir())
	# Néon et conduits
	lot.boite(Vector3(1.25, 0.06, 0.18), Fab.t_pos(Vector3(2.8, 2.82, 2.4)), Fab.m_metal_peint())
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
	Fab.cylindre(lampe, 0.07, 0.02, Vector3(0, 0.01, 0), Fab.m_metal_brut(), Vector3.ZERO, 16)
	Fab.cylindre(lampe, 0.008, 0.3, Vector3(0, 0.16, 0), Fab.m_metal_brut(), Vector3.ZERO, 8)
	var abat := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.05
	cone.bottom_radius = 0.11
	cone.height = 0.12
	cone.radial_segments = 16
	abat.mesh = cone
	abat.position = Vector3(0, 0.33, 0)
	var mat_abat := StandardMaterial3D.new()
	mat_abat.albedo_color = Color("#56614f")
	mat_abat.roughness = 0.8
	mat_abat.emission_enabled = true
	mat_abat.emission = Color("#ffb66b")
	mat_abat.emission_energy_multiplier = 0.25
	abat.material_override = mat_abat
	_mat_abat_chevet = mat_abat
	lampe.add_child(abat)
	chevet_ampoule = Fab.cylindre(lampe, 0.03, 0.04, Vector3(0, 0.29, 0), Fab.emissif("ampoule", Color("#ffcf8a"), 3.0), Vector3.ZERO, 10)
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
	chevet_lumiere.shadow_enabled = false
	chevet_lumiere.position = Vector3(1.6, 1.08, 0.74)
	lumieres.add_child(chevet_lumiere)
	fenetre_lumiere = SpotLight3D.new()
	fenetre_lumiere.light_color = Color("#5b7fa8")
	fenetre_lumiere.light_energy = 2.2
	fenetre_lumiere.spot_range = 5.5
	fenetre_lumiere.spot_angle = 34.0
	fenetre_lumiere.shadow_enabled = pc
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


# =========================================================================
# Restauration après chargement (sans animation, sans son)
# =========================================================================

func restaurer_etat() -> void:
	for id in Jeu.etats_objets:
		if Jeu.objets.has(id):
			(Jeu.objets[id] as Objet).restaurer(Jeu.etats_objets[id])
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
	}


## Reprise : remet ces éléments en place, sans son, sans animation et sans sauvegarde intermédiaire.
## Une sauvegarde plus ancienne sans ces informations garde le comportement d'avant.
func appliquer_pieces(d: Dictionary) -> void:
	if d.get("horloge_decrochee", false) == true:
		placer_horloge_decrochee()
	var v = d.get("vis", [])
	if typeof(v) == TYPE_ARRAY:
		for k in mini(v.size(), 2):
			if v[k] == true:
				retirer_vis(k, false)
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


func regler_chevet(allumee: bool) -> void:
	chevet_allumee = allumee
	chevet_lumiere.visible = allumee
	chevet_ampoule.material_override = Fab.emissif("ampoule", Color("#ffcf8a"), 3.0) if allumee else Fab.simple("ampoule_off", Color("#6b6355"), 0.4)
	_mat_abat_chevet.emission_enabled = allumee
