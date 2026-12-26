class_name Charte
extends RefCounted
## Charte des secteurs (v64, audit de la v61, A09) : chaque chapitre a ses couleurs de murs et de
## sol, et un repère à l'entrée. Un repère = une couleur, un dessin et un mot : il se reconnaît
## aussi en noir et blanc. Les dessins ne reprennent aucune forme des énigmes (triangle, cercle,
## carré, losange, hexagone, étoile, onde, anneau, feuille, spirale).
## Les sas communs à deux chapitres gardent les mêmes murs et le même sol des deux côtés.

## Un repère par secteur : fond de la plaque, mot, taille de police.
const REPERES := {
	2: {"mot": "AILE B", "fond": Color("#2f5d4a"), "police": 60},
	3: {"mot": "ARCHIVES", "fond": Color("#5b3f24"), "police": 56},
	4: {"mot": "SOUS-SOL", "fond": Color("#8a5a14"), "police": 56},
	5: {"mot": "LABORATOIRE", "fond": Color("#1f6470"), "police": 46},
	6: {"mot": "SORTIE", "fond": Color("#6d5a2c"), "police": 60},
	7: {"mot": "COUR", "fond": Color("#a8481c"), "police": 60},
	8: {"mot": "PAVILLON", "fond": Color("#7a3f5c"), "police": 54},
	9: {"mot": "CONTRÔLE", "fond": Color("#3a4a7c"), "police": 54},
	10: {"mot": "PÉRIMÈTRE", "fond": Color("#8a4619"), "police": 50},
}
const CLAIR := Color("#efe9d6")
const TAILLE_REPERE := Vector2(0.50, 0.60)


## Murs du secteur. Les chapitres 1 et 2 gardent les murs verts d'origine ; les chapitres 6 et 7
## ont déjà les leurs (SortieService.mur_de, CourSilence).
static func mur(secteur: int) -> ShaderMaterial:
	match secteur:
		3:
			# Papier ocre, soubassement de bois brun.
			return Fab.usure("mur_archives", {"couleur": Color("#b39a6c"), "couleur_bande": Color("#6b4c31"), "hauteur_bande": 0.95,
				"couleur_ecaille": Color("#cdb98f"), "ecaillage": 1.0, "seuil_ecaille": 0.71, "coulures": 0.35, "salete": 0.4,
				"echelle": 0.42, "rugosite": 0.9, "contraste": 0.14})
		4:
			# Béton gris, bas de mur couleur rouille.
			return Fab.usure("mur_sous_sol", {"couleur": Color("#8f918c"), "couleur_bande": Color("#77543d"), "hauteur_bande": 0.75,
				"couleur_ecaille": Color("#a5a69f"), "ecaillage": 1.0, "seuil_ecaille": 0.7, "coulures": 0.8, "salete": 0.45,
				"echelle": 0.5, "rugosite": 0.93, "contraste": 0.16})
		5:
			# Blanc cassé propre, bas de mur gris inox.
			return Fab.usure("mur_labo", {"couleur": Color("#c3c6bd"), "couleur_bande": Color("#7f8d90"), "hauteur_bande": 1.15,
				"couleur_ecaille": Color("#d2d3ca"), "ecaillage": 1.0, "seuil_ecaille": 0.78, "coulures": 0.1, "salete": 0.18,
				"echelle": 0.42, "rugosite": 0.62, "contraste": 0.07})
		8:
			# Ivoire chaud, bas de mur beige ocre : trop accueillant.
			return Fab.usure("mur_pavillon", {"couleur": Color("#d8cbb7"), "couleur_bande": Color("#a88c62"), "hauteur_bande": 0.9,
				"couleur_ecaille": Color("#d9c9ba"), "ecaillage": 1.0, "seuil_ecaille": 0.8, "coulures": 0.12, "salete": 0.2,
				"echelle": 0.42, "rugosite": 0.85, "contraste": 0.08})
		9:
			# Gris bleuté mat, bas de mur bleu nuit : les coulisses, faites pour ne pas être vues.
			return Fab.usure("mur_controle", {"couleur": Color("#aeb5bf"), "couleur_bande": Color("#434e68"), "hauteur_bande": 1.05,
				"couleur_ecaille": Color("#c0c5cc"), "ecaillage": 1.0, "seuil_ecaille": 0.77, "coulures": 0.15, "salete": 0.25,
				"echelle": 0.42, "rugosite": 0.9, "contraste": 0.08})
		10:
			# Le béton clair du dernier sas, touché par le jour : plus de bande, plus rien à cacher.
			return Fab.usure("mur_perimetre", {"couleur": Color("#dcd6cb"), "couleur_bande": Color("#d2cabc"), "hauteur_bande": 0.12,
				"couleur_ecaille": Color("#e4dfd5"), "ecaillage": 1.0, "seuil_ecaille": 0.8, "coulures": 0.2, "salete": 0.15,
				"echelle": 0.42, "rugosite": 0.95, "contraste": 0.06})
	return Fab.m_mur()


## Sol du secteur : le même carrelage, d'une autre couleur.
static func sol(secteur: int) -> ShaderMaterial:
	var m := Fab.shader_mat("res://shaders/sol.gdshader")
	match secteur:
		3:
			m.set_shader_parameter("clair", Color("#a98f66"))
			m.set_shader_parameter("sombre", Color("#54402c"))
			m.set_shader_parameter("humidite", 0.2)
		4:
			m.set_shader_parameter("clair", Color("#8e908a"))
			m.set_shader_parameter("sombre", Color("#5f625e"))
			m.set_shader_parameter("humidite", 0.6)
		5:
			m.set_shader_parameter("clair", Color("#c6c9c1"))
			m.set_shader_parameter("sombre", Color("#8b9799"))
			m.set_shader_parameter("humidite", 0.15)
		8:
			m.set_shader_parameter("clair", Color("#b9976b"))
			m.set_shader_parameter("sombre", Color("#a5835a"))
			m.set_shader_parameter("humidite", 0.1)
		9:
			m.set_shader_parameter("clair", Color("#7f8894"))
			m.set_shader_parameter("sombre", Color("#6b7480"))
			m.set_shader_parameter("humidite", 0.1)
		10:
			m.set_shader_parameter("clair", Color("#d4d3cd"))
			m.set_shader_parameter("sombre", Color("#cbcac4"))
			m.set_shader_parameter("humidite", 0.05)
	return m


## Pose le repère du secteur : une plaque dans le lot du lieu, tournée vers +Z de « t ».
## Aucune collision : 3 cm d'épaisseur contre le mur.
static func poser_repere(parent: Node3D, lot: Fab.Lot, secteur: int, t: Transform3D) -> Label3D:
	var r: Dictionary = REPERES[secteur]
	var fond := Fab.simple("repere_fond_%d" % secteur, r["fond"], 0.6)
	var clair := Fab.simple("repere_clair", CLAIR, 0.7)
	var l := TAILLE_REPERE.x
	var h := TAILLE_REPERE.y
	lot.boite(Vector3(l + 0.03, h + 0.03, 0.012), t * Fab.t_pos(Vector3(0, 0, 0.006)), clair)
	lot.boite(Vector3(l, h, 0.006), t * Fab.t_pos(Vector3(0, 0, 0.015)), fond)
	_dessin(lot, secteur, t * Fab.t_pos(Vector3(0, 0.08, 0.018)), clair, fond)
	var mot := Fab.texte(parent, r["mot"], Vector3.ZERO, r["police"], 0.0014, Vector3.ZERO, CLAIR)
	mot.name = "Repere_%d" % secteur
	mot.transform = t * Fab.t_pos(Vector3(0, -0.215, 0.02))
	return mot


static func _dessin(lot: Fab.Lot, secteur: int, t: Transform3D, clair: Material, fond: Material) -> void:
	match secteur:
		2:  # un lit
			_plat(lot, t, Vector2(0, -0.04), Vector2(0.32, 0.05), clair)
			_plat(lot, t, Vector2(-0.17, 0.0), Vector2(0.025, 0.22), clair)
			_plat(lot, t, Vector2(0.17, -0.045), Vector2(0.025, 0.13), clair)
			_plat(lot, t, Vector2(-0.105, 0.015), Vector2(0.08, 0.04), clair)
		3:  # une chemise à dossiers
			_plat(lot, t, Vector2(-0.09, 0.095), Vector2(0.13, 0.05), clair)
			_plat(lot, t, Vector2(0, -0.01), Vector2(0.32, 0.20), clair)
			_plat(lot, t, Vector2(0, 0.045), Vector2(0.26, 0.012), fond, 0.002)
			_plat(lot, t, Vector2(0, 0.01), Vector2(0.26, 0.012), fond, 0.002)
		4:  # un escalier qui descend
			for i in 4:
				_plat(lot, t, Vector2(-0.12 + i * 0.08, -0.11 + (0.24 - i * 0.055) / 2), Vector2(0.081, 0.24 - i * 0.055), clair)
		5:  # une fiole
			_plat(lot, t, Vector2(0, 0.12), Vector2(0.11, 0.022), clair)
			_plat(lot, t, Vector2(0, 0.075), Vector2(0.06, 0.09), clair)
			var p := PrismMesh.new()
			p.size = Vector3(0.28, 0.24, 0.004)
			lot.ajouter(p, t * Fab.t_pos(Vector3(0, -0.02, 0.002)), clair)
			_plat(lot, t, Vector2(0, -0.075), Vector2(0.15, 0.014), fond, 0.003)
		6:  # une porte entrouverte
			_plat(lot, t, Vector2(0, 0.0), Vector2(0.22, 0.28), clair)
			_plat(lot, t, Vector2(0, -0.012), Vector2(0.17, 0.256), fond, 0.002)
			_plat(lot, t, Vector2(-0.035, -0.012), Vector2(0.10, 0.256), clair, 0.004)
			_plat(lot, t, Vector2(0.0, -0.02), Vector2(0.014, 0.03), fond, 0.006)
		7:  # un sapin
			_plat(lot, t, Vector2(0, -0.125), Vector2(0.035, 0.07), clair)
			for i in 3:
				var p := PrismMesh.new()
				p.size = Vector3(0.28 - i * 0.06, 0.13, 0.004)
				lot.ajouter(p, t * Fab.t_pos(Vector3(0, -0.03 + i * 0.07, 0.002 + i * 0.001)), clair)
		8:  # une plante en pot, bien droite
			_plat(lot, t, Vector2(0, -0.11), Vector2(0.15, 0.09), clair)
			_plat(lot, t, Vector2(0, -0.055), Vector2(0.19, 0.025), clair)
			_plat(lot, t, Vector2(0, 0.045), Vector2(0.016, 0.18), clair)
			for i in 3:
				_plat(lot, t, Vector2(-0.055, 0.0 + i * 0.05), Vector2(0.10, 0.022), clair)
				_plat(lot, t, Vector2(0.055, 0.02 + i * 0.05), Vector2(0.10, 0.022), clair)
		9:  # trois curseurs d'un pupitre de son
			for i in 3:
				_plat(lot, t, Vector2(-0.11 + i * 0.11, 0.0), Vector2(0.018, 0.28), clair)
				_plat(lot, t, Vector2(-0.11 + i * 0.11, [0.06, -0.07, 0.01][i]), Vector2(0.08, 0.04), clair, 0.002)
		10:  # une route qui file vers l'horizon
			_plat(lot, t, Vector2(0, 0.055), Vector2(0.34, 0.016), clair)
			for s in [-1.0, 1.0]:
				lot.boite(Vector3(0.022, 0.21, 0.004), t * Fab.t_pos(Vector3(s * 0.075, -0.05, 0.002), Vector3(0, 0, s * 28.0)), clair)
			for i in 3:
				_plat(lot, t, Vector2(0, -0.12 + i * 0.065), Vector2(0.02 - i * 0.004, 0.035), clair)


static func _plat(lot: Fab.Lot, t: Transform3D, centre: Vector2, taille: Vector2, m: Material, avance := 0.0) -> void:
	lot.boite(Vector3(taille.x, taille.y, 0.004), t * Fab.t_pos(Vector3(centre.x, centre.y, 0.002 + avance)), m)
