class_name Pavillon
extends Node3D
## Chapitre 8 : « Le pavillon condamné » (v66 : maquette en volumes gris, visite seulement).
##
## Le chapitre n'est pas dans la campagne : ni drapeau, ni objet, ni sauvegarde (Jeu.CHAPITRES reste
## à 7 tant que les énigmes ne sont pas faites). Tout l'avancement de la visite est ici, dans
## « faits », et disparaît avec le décor. On y entre par le menu Partie ou --essai-chapitre=8.
##
## Plan : on arrive par le sas de la cour (reconstruit), puis la réception. Au nord, les activités et
## les souvenirs ; au sud, l'atelier des affiches et l'observation. Les deux branches se font dans
## n'importe quel ordre et se rejoignent au salon, puis le bureau de validation et le sas de sortie.
## Un raccourci relie la réception au salon quand les deux branches sont finies.
## Repère : celui de la cour prolongé vers l'est. X vers l'est, Z vers le sud, en mètres.
##
## Même contrat que les autres niveaux pour ce qui sert à la visite : destination_permise,
## dans_limites, dans_meuble_ferme, zone_sure, position_joueur, volume_libre, arreter_narration.

const CHAPITRE := 8
const E := 0.18
const H := 3.0
const H_PORTE := 2.15
const L_PORTE := 1.4
const L_MODELE := 1.10
const DEPART := Vector3(140.0, 0.0, 14.5)
const CAP_DEPART := -PI / 2
const HAUT_PARLEUR := Vector3(141.0, 2.75, 11.4)
const EMPRISE := Rect2(138.0, 0.0, 42.0, 29.0)

## Les neuf lieux (axes des murs). L'intérieur est ce rectangle rétréci d'une demi-épaisseur.
const ZONES := {
	"sas_cour": Rect2(138, 11, 6, 7),
	"reception": Rect2(144, 9, 12, 11),
	"activites": Rect2(146, 0, 10, 9),
	"souvenirs": Rect2(156, 0, 10, 9),
	"atelier": Rect2(146, 20, 10, 9),
	"observation": Rect2(156, 20, 10, 9),
	"salon": Rect2(156, 9, 10, 11),
	"bureau": Rect2(166, 10, 8, 9),
	"sas_sortie": Rect2(174, 11, 6, 7),
}
const NOMS := {
	"sas_cour": "le sas de la cour", "reception": "la réception", "activites": "la salle d'activités",
	"souvenirs": "la salle des souvenirs", "atelier": "l'atelier des affiches",
	"observation": "la salle d'observation", "salon": "le salon collectif",
	"bureau": "le bureau de validation", "sas_sortie": "le sas de sortie",
}
## Une couche de rendu par lieu : une lampe n'éclaire pas la pièce d'à côté à travers le mur.
const COUCHES := {"sas_cour": 4, "reception": 8, "activites": 16, "souvenirs": 32, "atelier": 64,
	"observation": 128, "salon": 256, "bureau": 512, "sas_sortie": 1024}

## Portes. angle 0 : s'ouvre vers le nord ; 180 : vers le sud ; -90 : vers l'est ; 90 : vers l'ouest.
## « si » : étapes à avoir faites ; vide : elle s'ouvre à la main. « condamnee » : devant un mur plein.
const PORTES := {
	"entree": {"de": "sas_cour", "vers": "reception", "centre": Vector3(144, 0, 14.5), "angle": -90.0, "plaque": "RÉCEPTION", "si": []},
	"nord": {"de": "reception", "vers": "activites", "centre": Vector3(149.5, 0, 9), "angle": 0.0, "plaque": "ACTIVITÉS", "si": ["E57"]},
	"sud": {"de": "reception", "vers": "atelier", "centre": Vector3(149.5, 0, 20), "angle": 180.0, "plaque": "ATELIER DES AFFICHES", "si": ["E57"]},
	"souvenirs": {"de": "activites", "vers": "souvenirs", "centre": Vector3(156, 0, 4.5), "angle": -90.0, "plaque": "SOUVENIRS", "si": ["E58"]},
	"observation": {"de": "atelier", "vers": "observation", "centre": Vector3(156, 0, 24.5), "angle": -90.0, "plaque": "OBSERVATION", "si": ["E60"]},
	"salon_nord": {"de": "souvenirs", "vers": "salon", "centre": Vector3(161, 0, 9), "angle": 180.0, "plaque": "SALON", "si": ["E59"]},
	"salon_sud": {"de": "observation", "vers": "salon", "centre": Vector3(161, 0, 20), "angle": 0.0, "plaque": "SALON", "si": ["E61"]},
	"raccourci": {"de": "reception", "vers": "salon", "centre": Vector3(156, 0, 14.5), "angle": -90.0, "plaque": "SALON — RACCOURCI", "si": ["E59", "E61"]},
	"bureau": {"de": "salon", "vers": "bureau", "centre": Vector3(166, 0, 14.5), "angle": -90.0, "plaque": "VALIDATION", "si": ["E62"]},
	"sortie": {"de": "bureau", "vers": "sas_sortie", "centre": Vector3(174, 0, 14.5), "angle": -90.0, "plaque": "SORTIE", "si": ["E63"]},
	"cour": {"de": "sas_cour", "vers": "", "centre": Vector3(138, 0, 14.5), "angle": 90.0, "plaque": "COUR", "condamnee": true},
	"suite": {"de": "sas_sortie", "vers": "", "centre": Vector3(180, 0, 14.5), "angle": -90.0, "plaque": "SUITE — À VENIR", "condamnee": true},
}

## Une borne par énigme à venir : un seul bouton, à l'endroit où l'énigme sera. « si » : étapes
## nécessaires. « futur » : ce que l'énigme demandera.
const BORNES := {
	"E57": {"zone": "reception", "pos": Vector3(151.5, 0, 12.4), "angle": -90.0, "titre": "PROGRAMME DU JOUR", "si": [],
		"futur": "Associer trois activités à leur support.", "fait": "Les deux ailes s'ouvrent : au nord et au sud, dans l'ordre que tu veux."},
	"E58": {"zone": "activites", "pos": Vector3(151.0, 0, 2.2), "angle": 0.0, "titre": "LA SÉANCE", "si": ["E57"],
		"futur": "Remettre les objets de la table à leur place.", "fait": "La salle des souvenirs s'ouvre."},
	"E59": {"zone": "souvenirs", "pos": Vector3(161.0, 0, 1.4), "angle": 0.0, "titre": "L'ALBUM", "si": ["E58"],
		"futur": "Comparer deux documents, trouver le changement.", "fait": "Première conclusion. La porte du salon s'ouvre au sud."},
	"E60": {"zone": "atelier", "pos": Vector3(151.0, 0, 26.8), "angle": 180.0, "titre": "LES MESSAGES", "si": ["E57"],
		"futur": "Composer un message sur la presse.", "fait": "La salle d'observation s'ouvre."},
	"E61": {"zone": "observation", "pos": Vector3(161.0, 0, 27.6), "angle": 180.0, "titre": "LA PROJECTION", "si": ["E60"],
		"futur": "Remettre deux scènes dans le bon ordre.", "fait": "Deuxième conclusion. La porte du salon s'ouvre au nord."},
	"E62": {"zone": "salon", "pos": Vector3(164.4, 0, 11.6), "angle": -90.0, "titre": "LE TABLEAU", "si": ["E59", "E61"],
		"futur": "Relier les conclusions des deux ailes.", "fait": "Le bureau de validation s'ouvre."},
	"E63": {"zone": "bureau", "pos": Vector3(170.0, 0, 11.6), "angle": 0.0, "titre": "LA CERTIFICATION", "si": ["E62"],
		"futur": "Contredire le rapport officiel, preuves en main.", "fait": "Le sas de sortie s'ouvre."},
}
## Ce qui manque quand une borne ou une porte refuse.
const MANQUE := {
	"E57": "Commence par le programme, à la réception.",
	"E58": "Il manque la séance, dans la salle d'activités.",
	"E59": "Il manque la conclusion de l'aile nord (les souvenirs).",
	"E60": "Il manque les messages, à l'atelier.",
	"E61": "Il manque la conclusion de l'aile sud (l'observation).",
	"E62": "Il manque le tableau du salon.",
	"E63": "Il manque la certification.",
}

## Meubles gris : [lieu, taille, centre au sol (x, z), nom]. Tous solides.
const MEUBLES := [
	["sas_cour", Vector3(1.8, 0.45, 0.45), Vector2(141.0, 17.6), "BANC"],
	["reception", Vector3(0.7, 1.05, 3.2), Vector2(154.6, 11.2), "COMPTOIR"],
	["reception", Vector3(2.4, 1.9, 0.5), Vector2(146.0, 19.6), "CASIERS"],
	["reception", Vector3(2.0, 0.45, 0.5), Vector2(153.2, 19.5), "BANC"],
	["reception", Vector3(0.45, 1.1, 0.45), Vector2(145.4, 9.6), "PLANTE"],
	["reception", Vector3(0.45, 1.1, 0.45), Vector2(147.0, 9.6), "PLANTE"],
	["activites", Vector3(1.6, 0.75, 1.6), Vector2(148.4, 4.2), "TABLE DE JEUX"],
	["activites", Vector3(1.6, 0.75, 1.6), Vector2(153.4, 6.6), "TABLE DE JEUX"],
	["activites", Vector3(0.4, 1.8, 2.4), Vector2(146.4, 1.6), "ÉTAGÈRE"],
	["souvenirs", Vector3(0.45, 1.8, 3.0), Vector2(165.6, 4.0), "VITRINE"],
	["souvenirs", Vector3(1.6, 0.75, 0.8), Vector2(158.3, 1.3), "TABLE"],
	["souvenirs", Vector3(0.9, 0.8, 0.9), Vector2(158.0, 7.8), "FAUTEUIL"],
	["atelier", Vector3(1.8, 1.2, 1.0), Vector2(147.6, 24.6), "PRESSE"],
	["atelier", Vector3(2.4, 0.85, 0.8), Vector2(154.0, 28.3), "TABLE À DESSIN"],
	["atelier", Vector3(0.5, 1.6, 1.6), Vector2(146.45, 27.8), "MEUBLE À AFFICHES"],
	["observation", Vector3(3.6, 0.45, 0.5), Vector2(163.6, 23.2), "BANC"],
	["observation", Vector3(0.6, 1.3, 0.6), Vector2(158.0, 27.8), "PROJECTEUR"],
	["salon", Vector3(2.0, 0.75, 0.9), Vector2(158.2, 11.3), "CANAPÉ"],
	["salon", Vector3(2.0, 0.75, 0.9), Vector2(158.2, 18.4), "CANAPÉ"],
	["salon", Vector3(1.1, 0.4, 1.1), Vector2(163.9, 17.6), "TABLE BASSE"],
	["bureau", Vector3(1.8, 0.78, 0.9), Vector2(168.2, 17.6), "BUREAU"],
	["bureau", Vector3(0.45, 1.9, 1.6), Vector2(173.5, 11.4), "ARCHIVES"],
	["sas_sortie", Vector3(1.8, 0.45, 0.45), Vector2(177.0, 11.4), "BANC"],
]
## La vitre opaque de l'observation, plaquée au mur nord du côté de la salle.
const VITRE := Vector3(164.3, 1.55, 20.12)
const TAILLE_BORNE := Vector3(0.8, 0.96, 0.5)
## Fin de la visite : le corps entier dans le sas de sortie.
const ZONE_FINALE := Rect2(175.0, 11.3, 4.6, 6.4)
const MARGE_SEUIL := 0.25
const ANGLE_OUVERT := 95.0
const ANGLE_PASSAGE := 80.0
const DUREE_PORTE := 1.6

signal fin_visite

var monde: StaticBody3D
var objets_noeud: Node3D
var lumieres: Node3D
var lots: Dictionary = {}
var vantaux: Dictionary = {}
var bloqueurs: Dictionary = {}
var bornes: Dictionary = {}
var zone_niveau: Area3D
var chapitre_fini := false
## Étapes de la visite déjà faites (E57 à E63), dans l'ordre. Jamais écrit nulle part.
var faits: Array = []
## Lieux où le joueur est vraiment passé.
var visites: Dictionary = {}
var duree := 0.0
var _ouvertes: Dictionary = {}
var _en_ouverture: Dictionary = {}
var _voyants: Dictionary = {}
var _tweens: Array = []


func _ready() -> void:
	Jeu.objets.clear()
	Jeu.source_pieces = Callable()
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
	for s in segments():
		_mur(s)
	for nom in PORTES:
		_porte(nom)
	for m in MEUBLES:
		_meuble(m)
	for id in BORNES:
		_borne(id)
	_vitre()
	_eclairer()
	Charte.poser_repere(self, lots["sas_cour"], CHAPITRE, Fab.t_pos(Vector3(143.91, 1.6, 12.6), Vector3(0, -90, 0)))
	for z in lots:
		(lots[z] as Fab.Lot).valider(self, "Decor_" + z, COUCHES[z])
	zone_niveau = _zone_joueur("ZoneNiveau", EMPRISE)
	Sons.etouffer_couloir(false)
	Sons.ambiance(self, "amb_ventilation", Vector3(161.0, 2.8, 14.5), -22.0, 4.0)


func _physics_process(delta: float) -> void:
	if chapitre_fini:
		return
	if not Jeu.en_pause:
		duree += delta
	var c := corps_joueur()
	if c == null:
		return
	var z := nom_zone(c.global_position)
	if z != "":
		visites[z] = true
	if faits.has("E63") and porte_ouverte("sortie") and corps_au_seuil():
		chapitre_fini = true
		arreter_narration()
		fin_visite.emit()


# =========================================================================
# Sols, murs, portes
# =========================================================================

static func interieur(zone: String) -> Rect2:
	return (ZONES[zone] as Rect2).grow(-E / 2)


func _sols_et_plafonds() -> void:
	var sol := Charte.sol(CHAPITRE)
	for z in ZONES:
		# Chaque dalle va jusqu'aux axes des murs : le sol continue sous les portes.
		var r: Rect2 = ZONES[z]
		var c := r.get_center()
		var lot: Fab.Lot = lots[z]
		lot.boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, -0.05, c.y)), sol)
		lot.boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, H + 0.05, c.y)), Fab.m_plafond())
	var e := EMPRISE.get_center()
	Fab.collision(monde, Vector3(EMPRISE.size.x + 0.6, 0.1, EMPRISE.size.y + 0.6), Vector3(e.x, -0.05, e.y))
	Fab.collision(monde, Vector3(EMPRISE.size.x + 0.6, 0.1, EMPRISE.size.y + 0.6), Vector3(e.x, H + 0.05, e.y))


## Le lieu dont le rectangle contient strictement ce point, sinon "".
static func zone_stricte(q: Vector2) -> String:
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		if q.x > r.position.x and q.x < r.end.x and q.y > r.position.y and q.y < r.end.y:
			return z
	return ""


## Les murs, calculés depuis ZONES : une limite commune à deux lieux n'est construite qu'une fois.
## Entrées : [ligne, début, fin, le_long_de_z, lieu à l'ouest ou au nord, lieu à l'est ou au sud].
static func segments() -> Array:
	var lignes := {}
	for z in ZONES:
		var r: Rect2 = ZONES[z]
		for bord in [[true, r.position.x, r.position.y, r.end.y], [true, r.end.x, r.position.y, r.end.y],
				[false, r.position.y, r.position.x, r.end.x], [false, r.end.y, r.position.x, r.end.x]]:
			var cle := [bord[0], bord[1]]
			if not lignes.has(cle):
				lignes[cle] = []
			(lignes[cle] as Array).append_array([bord[2], bord[3]])
	var res := []
	for cle in lignes:
		var bornes_mur: Array = lignes[cle]
		bornes_mur.sort()
		for i in bornes_mur.size() - 1:
			var a: float = bornes_mur[i]
			var b: float = bornes_mur[i + 1]
			if b - a < 0.01:
				continue
			var v: float = cle[1]
			var m := (a + b) / 2
			var avant := zone_stricte(Vector2(v - 0.05, m) if cle[0] else Vector2(m, v - 0.05))
			var apres := zone_stricte(Vector2(v + 0.05, m) if cle[0] else Vector2(m, v + 0.05))
			if avant != apres:
				res.append([v, a, b, cle[0], avant, apres])
	return res


## La porte (non condamnée) percée dans ce mur, ou "".
static func porte_du_mur(s: Array) -> String:
	for nom in PORTES:
		var p: Dictionary = PORTES[nom]
		if p.has("condamnee"):
			continue
		var c: Vector3 = p["centre"]
		var le_long_de_z: bool = absf(float(p["angle"])) == 90.0
		if le_long_de_z != s[3] or not is_equal_approx(c.x if s[3] else c.z, s[0]):
			continue
		var d := c.z if s[3] else c.x
		if d > s[1] and d < s[2]:
			return nom
	return ""


func _mur(s: Array) -> void:
	# Les murs le long de Z débordent d'une demi-épaisseur : les coins sont fermés.
	var bout := E / 2 if s[3] else 0.0
	var debut: float = s[1] - bout
	var fin: float = s[2] + bout
	var nom := porte_du_mur(s)
	if nom == "":
		_pan(s, debut, fin, 0.0)
		return
	var c: Vector3 = PORTES[nom]["centre"]
	var d := c.z if s[3] else c.x
	_pan(s, debut, d - L_PORTE / 2, 0.0)
	_pan(s, d + L_PORTE / 2, fin, 0.0)
	_pan(s, d - L_PORTE / 2, d + L_PORTE / 2, H_PORTE)


## Un pan de mur plein : une collision, et un habillage de chaque côté.
func _pan(s: Array, debut: float, fin: float, bas: float) -> void:
	var l := fin - debut
	var h := H - bas
	var m := (debut + fin) / 2
	var centre := Vector3(s[0], bas + h / 2, m) if s[3] else Vector3(m, bas + h / 2, s[0])
	Fab.collision(monde, Vector3(E, h, l) if s[3] else Vector3(l, h, E), centre)
	var demi := Vector3(E / 2, h, l) if s[3] else Vector3(l, h, E / 2)
	var ecart := Vector3(E / 4, 0, 0) if s[3] else Vector3(0, 0, E / 4)
	for cote in [[s[4], -1.0], [s[5], 1.0]]:
		if cote[0] != "":
			(lots[cote[0]] as Fab.Lot).boite(demi, Fab.t_pos(centre + ecart * float(cote[1])), Charte.mur(CHAPITRE))


static func repere_porte(nom: String) -> Transform3D:
	var p: Dictionary = PORTES[nom]
	return Fab.t_pos(p["centre"], Vector3(0, float(p["angle"]), 0))


func _porte(nom: String) -> void:
	var p: Dictionary = PORTES[nom]
	var condamnee: bool = p.has("condamnee")
	var repere := repere_porte(nom)
	var elargir := Transform3D(Basis.from_scale(Vector3(L_PORTE / L_MODELE, 1, 1)), Vector3.ZERO)
	var cadre := Fab.Lot.new()
	cadre.modele("CadrePorte", repere * elargir * Fab.t_pos(Vector3(-2.8, 0, -4.89)))
	cadre.valider(self, "Cadre_" + nom, 1)
	var v := Bouton.new()
	v.name = "Porte_" + nom
	v.nom = "Porte"
	v.transform = repere * Fab.t_pos(Vector3(-L_PORTE / 2, 0, E / 2 + 0.04 if condamnee else -0.12))
	add_child(v)
	Fab.instance_modele(v, "Porte").scale.x = L_PORTE / L_MODELE
	v.forme_boite(Vector3(L_PORTE, 2.14, 0.12 if condamnee else 0.27), Vector3(L_PORTE / 2, 1.07, 0.03 if condamnee else 0.11))
	vantaux[nom] = v
	_plaque(p["de"], repere, p["plaque"])
	if condamnee:
		v.fn_invite = func(_t): return "Porte condamnée"
		v.sur_activer = func(_t): _refuser(v, "Cette porte ne s'ouvre pas pendant la visite.")
		return
	# Côté opposé : le nom du lieu d'où l'on vient, pour savoir revenir.
	_plaque(p["vers"], repere * Fab.t_pos(Vector3.ZERO, Vector3(0, 180, 0)), PLAQUES_RETOUR.get(p["de"], ""))
	bloqueurs[nom] = Fab.collision(monde, Vector3(L_PORTE, H_PORTE, E), p["centre"] + Vector3(0, H_PORTE / 2, 0), Vector3(0, float(p["angle"]), 0))
	v.fn_invite = func(_t): return "Porte" if porte_ouverte(nom) else ("Ouvrir" if manque(p["si"]) == "" else "Porte verrouillée")
	v.sur_activer = func(_t): pousser(nom)


const PLAQUES_RETOUR := {"sas_cour": "COUR", "reception": "RÉCEPTION", "activites": "ACTIVITÉS", "souvenirs": "SOUVENIRS",
	"atelier": "ATELIER DES AFFICHES", "observation": "OBSERVATION", "salon": "SALON", "bureau": "VALIDATION"}


func _plaque(zone: String, repere: Transform3D, texte: String) -> void:
	(lots[zone] as Fab.Lot).boite(Vector3(1.3, 0.16, 0.012), repere * Fab.t_pos(Vector3(0, 2.45, E / 2 + 0.006)), Fab.simple("plaque_pavillon", Color("#e9e4d6"), 0.7))
	var l := Fab.texte(self, texte, Vector3.ZERO, 44 if texte.length() > 16 else 54, 0.0011, Vector3.ZERO, Color("#22241f"))
	l.transform = repere * Fab.t_pos(Vector3(0, 2.45, E / 2 + 0.014))


## La main sur une porte : elle s'ouvre si ses étapes sont faites, sinon elle dit ce qui manque.
func pousser(nom: String) -> void:
	if porte_ouverte(nom) or _en_ouverture.has(nom):
		return
	var raison := manque(PORTES[nom]["si"])
	if raison != "":
		_refuser(vantaux[nom], raison)
		return
	ouvrir_porte(nom, true)


## La première étape qui manque dans cette liste, en clair ("" : rien ne manque).
func manque(etapes: Array) -> String:
	for id in etapes:
		if not faits.has(id):
			return MANQUE[id]
	return ""


func _refuser(n: Node3D, texte: String) -> void:
	Sons.jouer("sfx_verrou", n.global_position + Vector3(0, 1, 0), -8.0, 1.2)
	Jeu.dire(texte, 4.0)


func ouvrir_porte(nom: String, avec_animation: bool) -> void:
	if not bloqueurs.has(nom) or porte_ouverte(nom) or _en_ouverture.has(nom):
		return
	var v: Bouton = vantaux[nom]
	var ferme := repere_porte(nom) * Fab.t_pos(Vector3(-L_PORTE / 2, 0, -0.12))
	if not avec_animation or not is_inside_tree():
		v.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, ANGLE_OUVERT, 0))
		(bloqueurs[nom] as CollisionShape3D).disabled = true
		_ouvertes[nom] = true
		return
	_en_ouverture[nom] = true
	Sons.jouer("sfx_porte", (PORTES[nom]["centre"] as Vector3) + Vector3(0, 1.0, 0), -2.0)
	var tw := create_tween()
	_tweens.append(tw)
	# Le passage ne se libère que lorsque le vantail est assez ouvert.
	tw.tween_method(func(ang: float):
		v.transform = ferme * Fab.t_pos(Vector3.ZERO, Vector3(0, ang, 0))
		if ang >= ANGLE_PASSAGE and _en_ouverture.has(nom):
			_en_ouverture.erase(nom)
			_ouvertes[nom] = true
			(bloqueurs[nom] as CollisionShape3D).set_deferred("disabled", true), 0.0, ANGLE_OUVERT, DUREE_PORTE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func porte_ouverte(nom: String) -> bool:
	return _ouvertes.has(nom)


# =========================================================================
# Meubles gris, bornes, lumières
# =========================================================================

static func gris() -> StandardMaterial3D:
	return Fab.simple("maquette_gris", Color("#9a9a96"), 0.9)


func _meuble(m: Array) -> void:
	var taille: Vector3 = m[1]
	var c: Vector2 = m[2]
	(lots[m[0]] as Fab.Lot).boite(taille, Fab.t_pos(Vector3(c.x, taille.y / 2, c.y)), gris())
	Fab.collision(monde, taille, Vector3(c.x, taille.y / 2, c.y))
	# Le nom flotte au-dessus et se tourne vers le joueur : la maquette se lit sans carnet.
	var l := Fab.texte(self, m[3], Vector3(c.x, taille.y + 0.14, c.y), 40, 0.0011, Vector3.ZERO, Color("#3a3a36"))
	l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y


func _borne(id: String) -> void:
	var b: Dictionary = BORNES[id]
	var t := Fab.t_pos(b["pos"], Vector3(0, float(b["angle"]), 0))
	var lot: Fab.Lot = lots[b["zone"]]
	lot.boite(TAILLE_BORNE, t * Fab.t_pos(Vector3(0, TAILLE_BORNE.y / 2, 0)), Fab.simple("borne_maquette", Color("#6f7c86"), 0.8))
	Fab.collision(monde, TAILLE_BORNE, b["pos"] + Vector3(0, TAILLE_BORNE.y / 2, 0), Vector3(0, float(b["angle"]), 0))
	# Panneau au-dessus de la borne : le numéro, le nom et ce que l'énigme demandera.
	lot.boite(Vector3(1.1, 0.62, 0.03), t * Fab.t_pos(Vector3(0, 1.62, -0.2)), Fab.simple("panneau_maquette", Color("#f0ecdf"), 0.8))
	lot.boite(Vector3(0.05, 0.4, 0.03), t * Fab.t_pos(Vector3(0, 1.15, -0.2)), gris())
	_texte_borne(t, "%s · %s" % [id, b["titre"]], Vector3(0, 1.80, -0.183), 52, 0.0011)
	_texte_borne(t, b["futur"], Vector3(0, 1.57, -0.183), 40, 0.0011, 940.0)
	var n := Bouton.new()
	n.name = "Borne_" + id
	n.nom = "Étape " + id
	n.transform = t * Fab.t_pos(Vector3(0, TAILLE_BORNE.y + 0.03, 0.08))
	add_child(n)
	n.forme_boite(Vector3(0.36, 0.1, 0.26))
	Fab.boite(n, Vector3(0.34, 0.06, 0.24), Vector3.ZERO, Fab.simple("touche_borne", Color("#d8cfae"), 0.6))
	Fab.texte(n, "VALIDER", Vector3(0, 0.032, 0), 44, 0.0011, Vector3(-90, 0, 0))
	n.fn_invite = func(_t): return "Étape déjà faite" if faits.has(id) else "Valider l'étape %s (essai)" % id
	n.sur_activer = func(_t): valider(id)
	bornes[id] = n
	var voyant := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.03
	s.height = 0.06
	s.radial_segments = 12
	s.rings = 6
	voyant.mesh = s
	voyant.transform = t * Fab.t_pos(Vector3(0.3, TAILLE_BORNE.y + 0.03, 0.08))
	voyant.material_override = Fab.emissif("voyant_attente", Color("#c9812a"), 1.2)
	add_child(voyant)
	_voyants[id] = voyant


func _texte_borne(t: Transform3D, texte: String, pos: Vector3, police: int, pixel: float, largeur := 0.0) -> void:
	var l := Fab.texte(self, texte, Vector3.ZERO, police, pixel, Vector3.ZERO, Color("#22241f"))
	l.transform = t * Fab.t_pos(pos)
	if largeur > 0.0:
		l.width = largeur
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


## Une étape de la visite. Refusée si une étape d'avant manque ; les portes qu'elle libère s'ouvrent.
func valider(id: String) -> bool:
	if chapitre_fini or faits.has(id) or not BORNES.has(id):
		return false
	var raison := manque(BORNES[id]["si"])
	if raison != "":
		_refuser(bornes[id], raison)
		return false
	faits.append(id)
	(_voyants[id] as MeshInstance3D).material_override = Fab.emissif("voyant_fait", Color("#4fa35a"), 1.4)
	Sons.jouer("sfx_succes", (bornes[id] as Node3D).global_position, -10.0)
	var texte: String = BORNES[id]["fait"]
	if faits.has("E59") and faits.has("E61") and (id == "E59" or id == "E61"):
		texte += " Les deux ailes sont finies : le raccourci de la réception s'ouvre aussi."
	Jeu.dire(texte, 6.0)
	for nom in PORTES:
		var si: Array = PORTES[nom].get("si", [])
		if si.has(id) and manque(si) == "":
			ouvrir_porte(nom, true)
	return true


## Ce qu'il reste à faire, pour le carnet de la visite.
func objectif() -> String:
	if chapitre_fini:
		return "Visite terminée."
	if not faits.has("E57"):
		return "Entrer dans la réception et valider le programme du jour."
	var reste := []
	if not faits.has("E59"):
		reste.append("l'aile nord (activités, puis souvenirs)")
	if not faits.has("E61"):
		reste.append("l'aile sud (atelier, puis observation)")
	if not reste.is_empty():
		return "Visiter " + " et ".join(reste) + (", dans l'ordre que tu veux." if reste.size() == 2 else ".")
	if not faits.has("E62"):
		return "Rejoindre le salon et relier les conclusions au tableau."
	if not faits.has("E63"):
		return "Passer au bureau de validation."
	return "Entrer dans le sas de sortie."


func _vitre() -> void:
	(lots["observation"] as Fab.Lot).boite(Vector3(2.8, 1.3, 0.05), Fab.t_pos(VITRE), Fab.simple("vitre_opaque", Color("#c9d3d4"), 0.25))
	var l := Fab.texte(self, "VITRE OPAQUE", VITRE + Vector3(0, 0, 0.03), 44, 0.0011, Vector3.ZERO, Color("#6b7576"))
	l.name = "Texte_vitre"


func _eclairer() -> void:
	for z in ZONES:
		var c := (ZONES[z] as Rect2).get_center()
		var petit: bool = z.begins_with("sas")
		var points := [c] if petit or z == "bureau" else [c + Vector2(-2.4, -1.6), c + Vector2(2.4, 1.6)]
		for q in points:
			(lots[z] as Fab.Lot).cylindre(0.22, 0.06, Fab.t_pos(Vector3(q.x, H - 0.03, q.y)), Fab.emissif("plafonnier_pavillon", Color("#fff0d2"), 1.4), 20)
			var l := OmniLight3D.new()
			l.name = "Lampe_" + z
			l.light_color = Color("#ffe9c6")
			l.light_energy = 1.0
			l.omni_range = 6.0 if petit else 7.0
			l.omni_attenuation = 1.1
			l.light_cull_mask = int(COUCHES[z]) | 3
			l.position = Vector3(q.x, H - 0.45, q.y)
			lumieres.add_child(l)


# =========================================================================
# Règles de déplacement
# =========================================================================

static func nom_zone(p: Vector3) -> String:
	for z in ZONES:
		if (ZONES[z] as Rect2).has_point(Vector2(p.x, p.z)):
			return z
	return ""


## Aucun adversaire dans le pavillon : tout y est sûr.
static func zone_sure(p: Vector3) -> bool:
	return nom_zone(p) != ""


func zone_accessible(zone: String, _vus := {}) -> bool:
	if zone == "sas_cour":
		return true
	if _vus.has(zone):
		return false
	_vus[zone] = true
	for nom in bloqueurs:
		if not porte_ouverte(nom):
			continue
		var p: Dictionary = PORTES[nom]
		if p["vers"] == zone and zone_accessible(p["de"], _vus):
			return true
		if p["de"] == zone and zone_accessible(p["vers"], _vus):
			return true
	return false


## Emprise au sol d'une borne (rectangle droit : les bornes sont tournées par quarts de tour).
static func emprise_borne(id: String) -> Rect2:
	var b: Dictionary = BORNES[id]
	var t := Vector2(TAILLE_BORNE.x, TAILLE_BORNE.z)
	if absf(float(b["angle"])) == 90.0:
		t = Vector2(t.y, t.x)
	return Rect2(Vector2(b["pos"].x, b["pos"].z) - t / 2, t)


static func emprises() -> Array:
	var r := []
	for m in MEUBLES:
		var t := Vector2(m[1].x, m[1].z)
		r.append(Rect2(m[2] - t / 2, t))
	for id in BORNES:
		r.append(emprise_borne(id))
	return r


## Destination de téléportation permise : au sol, dans un lieu accessible, à 15 cm des murs et des
## meubles, ou sur le seuil d'une porte ouverte.
func destination_permise(p: Vector3) -> bool:
	if p.y > 0.5 or p.y < -0.3:
		return false
	var q := Vector2(p.x, p.z)
	for r in emprises():
		if (r as Rect2).grow(0.15).has_point(q):
			return false
	for z in ZONES:
		if interieur(z).grow(-0.15).has_point(q):
			return zone_accessible(z)
	for nom in bloqueurs:
		var d := repere_porte(nom).affine_inverse() * Vector3(p.x, 0, p.z)
		if absf(d.x) < L_PORTE / 2 - 0.15 and absf(d.z) < E / 2 + 0.2:
			return porte_ouverte(nom) and zone_accessible(PORTES[nom]["de"])
	return false


func dans_limites(p: Vector3) -> bool:
	if p.y < -0.3 or p.y > H + 0.3:
		return false
	for z in ZONES:
		if (ZONES[z] as Rect2).grow(E).has_point(Vector2(p.x, p.z)):
			return true
	return false


func dans_meuble_ferme(_p: Vector3) -> bool:
	return false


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


func _zone_joueur(nom: String, r: Rect2) -> Area3D:
	var a := Area3D.new()
	a.name = nom
	a.collision_layer = 0
	a.collision_mask = Interaction.MASQUE_JOUEUR
	a.position = Vector3(r.get_center().x, 1.0, r.get_center().y)
	add_child(a)
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(r.size.x, 2.0, r.size.y)
	cs.shape = b
	a.add_child(cs)
	return a


## Le corps réel du joueur (groupe « corps_joueur »), jamais la tête ni les mains.
func corps_joueur() -> Node3D:
	if zone_niveau == null:
		return null
	for b in zone_niveau.get_overlapping_bodies():
		if (b as Node).is_in_group("corps_joueur"):
			return b as Node3D
	return null


func position_joueur() -> Vector3:
	var c := corps_joueur()
	return Vector3(c.global_position.x, 0, c.global_position.z) if c != null else DEPART


func corps_au_seuil() -> bool:
	var c := corps_joueur()
	return c != null and ZONE_FINALE.grow(-MARGE_SEUIL).has_point(Vector2(c.global_position.x, c.global_position.z))


func arreter_narration() -> void:
	for tw in _tweens:
		if (tw as Tween).is_valid():
			(tw as Tween).kill()
	_tweens.clear()
