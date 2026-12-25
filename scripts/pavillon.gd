class_name Pavillon
extends Node3D
## Chapitre 8 : « Le pavillon condamné » (v66 : plan ; v67 : énigmes ; v68 : décor).
##
## Deux façons d'y être, avec le même décor et les mêmes énigmes (v71) :
##   la campagne (« campagne » vrai) : le chapitre 8 de la partie. Jeu est seul à garder les étapes,
##     les notes, les aides, les preuves, les bêtises, la durée et le rapport (pavillon_partie.gd) ;
##   la visite d'essai : hors de la partie, avec son fichier à part (EnigmesPavillon), par le menu
##     Partie ou --visite-pavillon. Rien ne passe de l'une à l'autre.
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
const MODELES := "res://modeles/pavillon.glb"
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

## Le poste de chaque énigme (pavillon_enigmes.gd). « si » : étapes nécessaires.
const BORNES := {
	"E57": {"zone": "reception", "pos": Vector3(151.5, 0, 12.4), "angle": -90.0, "largeur": 1.6, "titre": "LE PROGRAMME", "si": [],
		"consigne": "Mets chaque activité à son heure.", "fait": "Hier, aujourd'hui, demain : le même programme. Les deux ailes s'ouvrent, dans l'ordre que tu veux."},
	"E58": {"zone": "activites", "pos": Vector3(151.0, 0, 2.2), "angle": 0.0, "largeur": 1.2, "titre": "LA SÉANCE", "si": ["E57"],
		"consigne": "Remets les objets à leur place sur la table.", "fait": "La table est comme sur la photo. Dessous, une étiquette : « quatre objets, cinq invités ». La salle des souvenirs s'ouvre."},
	"E59": {"zone": "souvenirs", "pos": Vector3(161.0, 0, 1.4), "angle": 0.0, "largeur": 2.3, "titre": "L'ALBUM", "si": ["E58"],
		"consigne": "Marque, à droite, la seule ligne qui change l'histoire.", "fait": "Ils étaient cinq. La version officielle en a effacé un. La porte du salon s'ouvre."},
	"E60": {"zone": "atelier", "pos": Vector3(151.0, 0, 26.8), "angle": 180.0, "largeur": 1.8, "titre": "LA PRESSE", "si": ["E57"],
		"consigne": "Compose la phrase cachée dans les quatre affiches.", "fait": "PERSONNE N'EST JAMAIS PARTI. L'encre est celle de T-06. La salle d'observation s'ouvre."},
	"E61": {"zone": "observation", "pos": Vector3(161.0, 0, 27.6), "angle": 180.0, "largeur": 1.8, "titre": "LA PROJECTION", "si": ["E60"],
		"consigne": "remets les faits dans l'ordre.", "fait": "Un seul après-midi, coupé en deux. Entre-temps, une chaise a disparu. La porte du salon s'ouvre."},
	"E62": {"zone": "salon", "pos": Vector3(164.4, 0, 11.6), "angle": -90.0, "largeur": 1.9, "titre": "LE TABLEAU", "si": ["E59", "E61"],
		"consigne": "Place les conclusions des deux ailes.", "fait": "Tout se tient : quelqu'un manque, et quelqu'un le dit. Le bureau de validation s'ouvre."},
	"E63": {"zone": "bureau", "pos": Vector3(170.0, 0, 11.6), "angle": 0.0, "largeur": 1.8, "titre": "LA CERTIFICATION", "si": ["E62"],
		"consigne": "Réponds au système, puis confirme.", "fait": "Le sas de sortie s'ouvre."},
}
## Ce qui manque quand une borne ou une porte refuse.
const MANQUE := {
	"E57": "Commence par le programme, à la réception.",
	"E58": "Il manque la séance, dans la salle d'activités.",
	"E59": "Il manque la conclusion de l'aile nord (les souvenirs).",
	"E60": "Il manque la phrase des affiches, à l'atelier.",
	"E61": "Il manque la conclusion de l'aile sud (l'observation).",
	"E62": "Il manque le tableau du salon.",
	"E63": "Il manque la certification.",
}

## Meubles : [lieu, boîte solide, centre au sol (x, z), nom, modèle, angle]. Le modèle (façade vers
## +Z avant de tourner) tient dans la boîte. S'il manquait, la boîte grise et le nom reviendraient.
const MEUBLES := [
	["sas_cour", Vector3(1.8, 0.45, 0.45), Vector2(141.0, 17.6), "BANC", "PvBancSas", 180.0],
	["reception", Vector3(0.7, 1.05, 3.2), Vector2(154.6, 11.2), "COMPTOIR", "PvComptoir", -90.0],
	["reception", Vector3(2.4, 1.9, 0.5), Vector2(146.0, 19.6), "CASIERS", "PvCasiers", 180.0],
	["reception", Vector3(2.0, 0.45, 0.5), Vector2(153.2, 19.5), "BANC", "PvBancReception", 180.0],
	["reception", Vector3(0.45, 1.1, 0.45), Vector2(145.4, 9.6), "PLANTE", "PvPlante", 0.0],
	["reception", Vector3(0.45, 1.1, 0.45), Vector2(147.0, 9.6), "PLANTE", "PvPlante", 0.0],
	["activites", Vector3(1.6, 0.75, 1.6), Vector2(148.4, 4.2), "TABLE DE LA SÉANCE", "PvTableSeance", 0.0],
	["activites", Vector3(1.6, 0.75, 1.6), Vector2(153.4, 6.6), "TABLE DE JEUX", "PvTableJeux", 0.0],
	["activites", Vector3(0.4, 1.8, 2.4), Vector2(146.4, 1.6), "ÉTAGÈRE", "PvEtagere", 90.0],
	# Quatre chaises rangées au mur, et la place vide de la cinquième entre les deux paires.
	["activites", Vector3(1.15, 0.85, 0.5), Vector2(152.05, 8.62), "CHAISES", "PvChaises", 180.0],
	["activites", Vector3(1.15, 0.85, 0.5), Vector2(154.55, 8.62), "CHAISES", "PvChaises", 180.0],
	["souvenirs", Vector3(0.45, 1.8, 3.0), Vector2(165.6, 4.0), "VITRINE", "PvVitrine", -90.0],
	["souvenirs", Vector3(1.6, 0.75, 0.8), Vector2(158.3, 1.3), "TABLE", "PvTableSouvenirs", 0.0],
	["souvenirs", Vector3(0.9, 0.8, 0.9), Vector2(158.0, 7.8), "FAUTEUIL", "PvFauteuil", 180.0],
	["atelier", Vector3(1.8, 1.2, 1.0), Vector2(147.6, 24.6), "PRESSE", "PvPresse", 0.0],
	["atelier", Vector3(2.4, 0.85, 0.8), Vector2(154.0, 28.3), "TABLE À DESSIN", "PvTableDessin", 180.0],
	["atelier", Vector3(0.5, 1.6, 1.6), Vector2(146.45, 27.8), "MEUBLE À AFFICHES", "PvMeubleAffiches", 90.0],
	["observation", Vector3(3.6, 0.45, 0.5), Vector2(163.6, 23.2), "BANC", "PvBancCinema", 0.0],
	["observation", Vector3(0.6, 1.3, 0.6), Vector2(158.0, 27.8), "PROJECTEUR", "PvProjecteur", -90.0],
	["salon", Vector3(2.0, 0.75, 0.9), Vector2(158.2, 11.3), "CANAPÉ", "PvCanape", 0.0],
	["salon", Vector3(2.0, 0.75, 0.9), Vector2(158.2, 18.4), "CANAPÉ", "PvCanape", 180.0],
	["salon", Vector3(1.1, 0.4, 1.1), Vector2(163.9, 17.6), "TABLE BASSE", "PvTableBasse", 0.0],
	["bureau", Vector3(1.8, 0.78, 0.9), Vector2(168.2, 17.6), "BUREAU", "PvBureau", 180.0],
	["bureau", Vector3(0.45, 1.9, 1.6), Vector2(173.5, 11.4), "ARCHIVES", "PvArchives", -90.0],
	["sas_sortie", Vector3(1.8, 0.45, 0.45), Vector2(177.0, 11.4), "BANC", "PvBancSas", 0.0],
]
## Décor plat, posé contre un mur ou au sol, sans rien de solide : [lieu, modèle, position, angle].
const HABILLAGE := [
	["reception", "PvCadreProgramme", Vector3(152.6, 1.6, 9.1), 0.0],
	["activites", "PvCadrePhoto", Vector3(148.4, 1.6, 0.1), 0.0],
	["atelier", "PvCadreAffiche", Vector3(147.4, 1.6, 20.1), 0.0],
	["atelier", "PvCadreAffiche", Vector3(152.0, 1.6, 20.1), 0.0],
	["atelier", "PvCadreAffiche", Vector3(154.2, 1.6, 20.1), 0.0],
	["atelier", "PvCadreAffiche", Vector3(155.9, 1.6, 22.2), -90.0],
	["observation", "PvCadreVitre", Vector3(164.3, 1.55, 20.1), 0.0],
	["observation", "PvRideau", Vector3(159.3, 0, 28.9), 180.0],
	["observation", "PvRideau", Vector3(162.7, 0, 28.9), 180.0],
	["reception", "PvFausseFenetre", Vector3(153.2, 1.65, 19.9), 180.0],
	["activites", "PvFausseFenetre", Vector3(155.9, 1.65, 7.3), -90.0],
	["salon", "PvFausseFenetre", Vector3(158.2, 1.65, 9.1), 0.0],
	["salon", "PvFausseFenetre", Vector3(158.2, 1.65, 19.9), 180.0],
	["salon", "PvTapisSalon", Vector3(160.6, 0, 14.6), 0.0],
	["souvenirs", "PvTapisSouvenirs", Vector3(161.4, 0, 5.2), 0.0],
	["souvenirs", "PvPortraits", Vector3(158.2, 1.75, 8.9), 180.0],
	["reception", "PvAffichage", Vector3(144.1, 1.6, 17.2), 90.0],
	["bureau", "PvAffichage", Vector3(166.1, 1.6, 12.0), 90.0],
	["reception", "PvHorloge", Vector3(155.9, 2.25, 12.4), -90.0],
	["activites", "PvHorloge", Vector3(152.6, 2.3, 8.9), 180.0],
	["salon", "PvHorloge", Vector3(163.9, 2.3, 9.1), 0.0],
	["atelier", "PvHorloge", Vector3(153.4, 2.3, 28.9), 180.0],
	["sas_cour", "PvTapisSas", Vector3(141.6, 0, 14.5), 0.0],
	["activites", "PvTraces", Vector3(148.4, 0, 4.2), 0.0],
]
## Les phrases aux murs : [lieu, texte, position, angle]. Elles ne servent à aucune énigme.
const SLOGANS := [
	["sas_cour", "CENTRE DE RÉADAPTATION\nVous allez déjà mieux.", Vector3(141.0, 1.75, 11.1), 0.0],
	["activites", "Ici, tout le monde participe.", Vector3(146.1, 2.35, 4.6), 90.0],
	["souvenirs", "Vos meilleurs souvenirs,\nclassés par nos soins.", Vector3(163.6, 1.9, 8.9), 180.0],
	["salon", "FAITES COMME CHEZ VOUS.\nLes horaires sont affichés.", Vector3(163.9, 1.75, 19.9), 180.0],
	["bureau", "TOUTE RÉPONSE EST LIBRE.\nLes autres seront corrigées.", Vector3(171.3, 1.75, 18.9), 180.0],
	["sas_sortie", "SORTIE AUTORISÉE\nMotif de l'autorisation : aucun.", Vector3(177.0, 1.75, 17.9), 180.0],
]
## La vitre opaque de l'observation, plaquée au mur nord du côté de la salle.
const VITRE := Vector3(164.3, 1.55, 20.12)
const H_POSTE := 0.86
const PROFONDEUR_POSTE := 0.6
## Fin de la visite : le corps entier dans le sas de sortie.
const ZONE_FINALE := Rect2(175.0, 11.3, 4.6, 6.4)
const MARGE_SEUIL := 0.25
const ANGLE_OUVERT := 95.0
const ANGLE_PASSAGE := 80.0
const DUREE_PORTE := 1.6

signal fin_visite
signal fin_chapitre

var monde: StaticBody3D
var decor: DecorGlb
## Fichier des modèles (les tests en donnent un faux pour vérifier le décor de secours).
var fichier_modeles := MODELES
var objets_noeud: Node3D
var lumieres: Node3D
var lots: Dictionary = {}
var vantaux: Dictionary = {}
var bloqueurs: Dictionary = {}
var zone_niveau: Area3D
var chapitre_fini := false
## Vrai dans la campagne ; à choisir avant l'ajout à la scène.
var campagne := false
## Étapes déjà faites (E57 à E63), dans l'ordre.
var faits: Array = []
## Lieux où le joueur est vraiment passé.
var visites: Dictionary = {}
var duree := 0.0
var enigmes: EnigmesPavillon
var ambiance: AmbiancePavillon
var extras: ExtrasPavillon
## Le choix de l'acte I, à fournir avant l'ajout à la scène. Neutre par défaut (pavillon_contexte.gd).
var contexte := ContextePavillon.new()
## Le rapport de sortie, vide jusqu'au passage du sas ; ensuite il ne change plus (v70).
var rapport: Dictionary = {}
## Donne la direction du regard du joueur (principal.gd) ; vide dans les tests.
var lire_cap := Callable()
## Où la visite reprend (le sas, ou l'endroit où on l'avait laissée) et vers où l'on regarde.
var depart := DEPART
var cap_depart := CAP_DEPART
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
	decor = DecorGlb.new(self, COUCHES, [fichier_modeles])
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
		_poste(id)
	enigmes = EnigmesPavillon.new(self)
	add_child(enigmes)
	enigmes.construire()
	ambiance = AmbiancePavillon.new(self)
	add_child(ambiance)
	ambiance.construire()
	extras = ExtrasPavillon.new(self)
	add_child(extras)
	extras.construire()
	_vitre()
	_habiller()
	_eclairer()
	Charte.poser_repere(self, lots["sas_cour"], CHAPITRE, Fab.t_pos(Vector3(143.91, 1.6, 12.6), Vector3(0, -90, 0)))
	for z in lots:
		(lots[z] as Fab.Lot).valider(self, "Decor_" + z, COUCHES[z])
	zone_niveau = _zone_joueur("ZoneNiveau", EMPRISE)
	if campagne:
		Jeu.source_pieces = enigmes.etat_decor
	Sons.etouffer_couloir(false)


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
		franchir_seuil()


## La fin (E64), une seule fois : le rapport est figé avant le fondu.
func franchir_seuil() -> void:
	if chapitre_fini or not faits.has("E63"):
		return
	chapitre_fini = true
	arreter_narration()
	if campagne:
		Jeu.figer_bilan()
		Jeu.poser(PartiePavillon.FIN)
		Jeu.sauvegarder()
		fin_chapitre.emit()
		return
	rapport = RapportPavillon.calculer(self)
	fin_visite.emit()


## Campagne : le pavillon tel que la partie relue le décrit, sans son ni animation.
func restaurer_etat() -> void:
	contexte = PartiePavillon.contexte()
	enigmes.restaurer(PartiePavillon.etat_complet())
	if Jeu.a(PartiePavillon.FIN):
		chapitre_fini = true
		Jeu.figer_bilan()


# =========================================================================
# Sols, murs, portes
# =========================================================================

static func interieur(zone: String) -> Rect2:
	return (ZONES[zone] as Rect2).grow(-E / 2)


func _sols_et_plafonds() -> void:
	for z in ZONES:
		var sol := sol_de(z)
		# Chaque dalle va jusqu'aux axes des murs : le sol continue sous les portes.
		var r: Rect2 = ZONES[z]
		var c := r.get_center()
		var lot: Fab.Lot = lots[z]
		lot.boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, -0.05, c.y)), sol)
		lot.boite(Vector3(r.size.x, 0.1, r.size.y), Fab.t_pos(Vector3(c.x, H + 0.05, c.y)), _plafond())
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
	# Les murs le long de Z débordent d'une demi-épaisseur : les coins sont fermés. À 4 mm près, pour
	# que leur bout ne perce pas dans la pièce d'à côté.
	var bout := E / 2 - 0.004 if s[3] else 0.0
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


static func _plafond() -> ShaderMaterial:
	return Fab.usure("plafond_pavillon", {"couleur": Color("#cfc8b6"), "couleur_ecaille": Color("#dcd6c8"), "ecaillage": 1.0,
		"seuil_ecaille": 0.8, "salete": 0.25, "echelle": 0.5, "rugosite": 0.92, "contraste": 0.06})


## Sols : [clair, sombre, rapport longueur / largeur]. 1 : dalles de linoléum ; plus : parquet.
const SOLS := {
	"souvenirs": [Color("#a9805a"), Color("#94693f"), 5.0],
	"salon": [Color("#a9805a"), Color("#94693f"), 5.0],
	"bureau": [Color("#8d8872"), Color("#77725f"), 1.0],
	"observation": [Color("#8f9a98"), Color("#7b8785"), 1.0],
	"sas_sortie": [Color("#a7aca8"), Color("#8f9692"), 1.0],
}
var _sols: Dictionary = {}


func sol_de(zone: String) -> ShaderMaterial:
	var d: Array = SOLS.get(zone, [Color("#c3b699"), Color("#ad9c78"), 1.0])
	if not _sols.has(d):
		var m := Charte.sol(CHAPITRE)
		m.set_shader_parameter("clair", d[0])
		m.set_shader_parameter("sombre", d[1])
		# Trop propre : la saleté est à peine plus foncée que le sol, les joints se voient peu.
		m.set_shader_parameter("sale", (d[1] as Color).darkened(0.25))
		m.set_shader_parameter("joint", (d[1] as Color).darkened(0.45))
		if d[2] > 1.0:
			m.set_shader_parameter("taille", 0.14)
			m.set_shader_parameter("rapport", d[2])
			m.set_shader_parameter("decalage", 0.5)
			m.set_shader_parameter("damier_force", 0.0)
		else:
			m.set_shader_parameter("taille", 0.5)
		_sols[d] = m
	return _sols[d]


## Chaque lieu a sa nuance : [mur, bas de mur]. Les autres gardent les couleurs du secteur.
const NUANCES := {
	"activites": [Color("#d6cfb4"), Color("#8f9a7c")],
	"souvenirs": [Color("#d3bda9"), Color("#8c5a4c")],
	"atelier": [Color("#d2cbb8"), Color("#a98460")],
	"observation": [Color("#aab6b4"), Color("#52696c")],
	"bureau": [Color("#b7b29d"), Color("#5e6353")],
	"sas_sortie": [Color("#bcc3c0"), Color("#76827f")],
}


static func mur_de(zone: String) -> ShaderMaterial:
	if not NUANCES.has(zone):
		return Charte.mur(CHAPITRE)
	return Fab.usure("mur_pavillon_" + zone, {"couleur": NUANCES[zone][0], "couleur_bande": NUANCES[zone][1], "hauteur_bande": 0.9,
		"couleur_ecaille": (NUANCES[zone][0] as Color).lightened(0.12), "ecaillage": 1.0, "seuil_ecaille": 0.8, "coulures": 0.12, "salete": 0.2,
		"echelle": 0.42, "rugosite": 0.85, "contraste": 0.08})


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
			(lots[cote[0]] as Fab.Lot).boite(demi, Fab.t_pos(centre + ecart * float(cote[1])), mur_de(cote[0]))
			if bas == 0.0:
				# Plinthe et cimaise de bois : le haut du bas de mur, comme dans une salle à manger.
				var bois := Fab.simple("plinthe_pavillon", Color("#7d5f43"), 0.6)
				for m2 in [[0.05, 0.1, 0.012], [0.91, 0.045, 0.018]]:
					var ep: float = m2[2]
					var d := (E / 2 + ep / 2) * float(cote[1])
					var c2 := Vector3(centre.x, m2[0], centre.z) + (Vector3(d, 0, 0) if s[3] else Vector3(0, 0, d))
					(lots[cote[0]] as Fab.Lot).boite(Vector3(ep, m2[1], l) if s[3] else Vector3(l, m2[1], ep), Fab.t_pos(c2), bois)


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
		v.sur_activer = func(_t): refuser(v, "Cette porte ne s'ouvre plus.")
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
		refuser(vantaux[nom], raison)
		return
	ouvrir_porte(nom, true)


## La première étape qui manque dans cette liste, en clair ("" : rien ne manque).
func manque(etapes: Array) -> String:
	for id in etapes:
		if not faits.has(id):
			return MANQUE[id]
	return ""


func refuser(n: Node3D, texte: String) -> void:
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
# Meubles, postes, lumières
# =========================================================================

static func gris() -> StandardMaterial3D:
	return Fab.simple("maquette_gris", Color("#9a9a96"), 0.9)


func _meuble(m: Array) -> void:
	var taille: Vector3 = m[1]
	var c: Vector2 = m[2]
	Fab.collision(monde, taille, Vector3(c.x, taille.y / 2, c.y))
	if decor.poser(m[0], m[4], Fab.t_pos(Vector3(c.x, 0, c.y), Vector3(0, m[5], 0))) != null:
		return
	(lots[m[0]] as Fab.Lot).boite(taille, Fab.t_pos(Vector3(c.x, taille.y / 2, c.y)), gris())
	var l := Fab.texte(self, m[3], Vector3(c.x, taille.y + 0.14, c.y), 40, 0.0011, Vector3.ZERO, Color("#3a3a36"))
	l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y


## Le meuble d'une énigme : une table et son voyant. Le reste est posé par EnigmesPavillon.
func _poste(id: String) -> void:
	var b: Dictionary = BORNES[id]
	var t := Fab.t_pos(b["pos"], Vector3(0, float(b["angle"]), 0))
	var taille := Vector3(b["largeur"], H_POSTE, PROFONDEUR_POSTE)
	var lot: Fab.Lot = lots[b["zone"]]
	if decor.poser(b["zone"], "PvPoste" + id, t) == null:
		lot.boite(taille - Vector3(0, 0.03, 0), t * Fab.t_pos(Vector3(0, (H_POSTE - 0.03) / 2, 0)), Fab.simple("borne_maquette", Color("#6f7c86"), 0.8))
		lot.boite(Vector3(taille.x, 0.03, taille.z), t * Fab.t_pos(Vector3(0, H_POSTE - 0.015, 0)), Fab.simple("dessus_poste", Color("#a79c86"), 0.8))
	Fab.collision(monde, taille, b["pos"] + Vector3(0, H_POSTE / 2, 0), Vector3(0, float(b["angle"]), 0))
	var voyant := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.025
	s.height = 0.05
	s.radial_segments = 12
	s.rings = 6
	voyant.mesh = s
	voyant.transform = t * Fab.t_pos(Vector3(taille.x / 2 - 0.05, H_POSTE - 0.08, PROFONDEUR_POSTE / 2))
	add_child(voyant)
	_voyants[id] = voyant
	_voyant(id)


func _voyant(id: String) -> void:
	var fait: bool = faits.has(id)
	(_voyants[id] as MeshInstance3D).material_override = Fab.emissif("voyant_fait", Color("#4fa35a"), 1.4) if fait else Fab.emissif("voyant_attente", Color("#c9812a"), 1.2)


## Une étape résolue. Refusée si une étape d'avant manque ; les portes qu'elle libère s'ouvrent.
func valider(id: String) -> bool:
	if chapitre_fini or faits.has(id) or not BORNES.has(id):
		return false
	var touche: Node3D = enigmes.boutons["Valider_" + id]
	var raison := manque(BORNES[id]["si"])
	if raison != "":
		refuser(touche, raison)
		return false
	faits.append(id)
	if campagne:
		Jeu.poser(PartiePavillon.drapeau(id))
	_voyant(id)
	enigmes.figer(id)
	Sons.jouer("sfx_succes", touche.global_position, -10.0)
	var texte: String = BORNES[id]["fait"]
	if id == "E62":
		texte += ContextePavillon.TABLEAU[contexte.priorite]
	if faits.has("E59") and faits.has("E61") and (id == "E59" or id == "E61"):
		texte += " Le raccourci de la réception aussi."
	Jeu.dire(texte, 8.0)
	for nom in PORTES:
		var si: Array = PORTES[nom].get("si", [])
		if si.has(id) and manque(si) == "":
			ouvrir_porte(nom, true)
	enigmes.enregistrer()
	return true


## Reprise de la visite : voyants et portes comme on les avait laissés, sans son ni animation.
func remettre_en_etat() -> void:
	for id in BORNES:
		_voyant(id)
	for nom in bloqueurs:
		var si: Array = PORTES[nom]["si"]
		if (si.is_empty() and (visites.size() > 1 or not faits.is_empty())) or (not si.is_empty() and manque(si) == ""):
			ouvrir_porte(nom, false)


## Reprend à cette position si un corps y tient dans un lieu ouvert, sinon devant l'énigme du lieu.
func choisir_reprise(p: Vector3, cap := NAN) -> void:
	var zone := nom_zone(p)
	if zone == "" or not zone_accessible(zone):
		return
	var devant := DEPART
	for id in BORNES:
		if BORNES[id]["zone"] == zone:
			devant = Fab.t_pos(BORNES[id]["pos"], Vector3(0, float(BORNES[id]["angle"]), 0)) * Vector3(0, 0, 0.95)
			var vers: Vector3 = BORNES[id]["pos"] - (p if place_libre(p) else devant)
			cap_depart = atan2(-vers.x, -vers.z)
	depart = p if place_libre(p) else devant
	# Le regard d'avant ne vaut que si l'on reprend au même endroit.
	if place_libre(p) and is_finite(cap):
		cap_depart = wrapf(cap, -PI, PI)


## Assez de place pour le corps du joueur, d'après le plan seul (la physique n'est pas encore prête).
static func place_libre(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	for r in emprises():
		if (r as Rect2).grow(0.35).has_point(q):
			return false
	var zone := nom_zone(p)
	return zone != "" and interieur(zone).grow(-0.35).has_point(q)


## Ce qu'il reste à faire, pour le carnet de la visite.
func objectif() -> String:
	return "Visite terminée." if chapitre_fini else PartiePavillon.reste_a_faire(faits)


func _vitre() -> void:
	(lots["observation"] as Fab.Lot).boite(Vector3(2.8, 1.3, 0.05), Fab.t_pos(VITRE), Fab.simple("vitre_opaque", Color("#c9d3d4"), 0.25))
	var l := Fab.texte(self, "VITRE OPAQUE", VITRE + Vector3(0, 0, 0.03), 44, 0.0011, Vector3.ZERO, Color("#6b7576"))
	l.name = "Texte_vitre"


func _habiller() -> void:
	for h in HABILLAGE:
		decor.poser(h[0], h[1], Fab.t_pos(h[2], Vector3(0, h[3], 0)), false)
	for g in SLOGANS:
		var t := Fab.t_pos(g[2], Vector3(0, g[3], 0))
		var l := Fab.texte(self, g[1], Vector3.ZERO, 110, 0.0016, Vector3.ZERO, Color("#3f2e22"))
		l.name = "Slogan_" + str(g[0])
		l.transform = t


func _eclairer() -> void:
	for z in ZONES:
		var c := (ZONES[z] as Rect2).get_center()
		var petit: bool = z.begins_with("sas")
		var points := [c] if petit or z == "bureau" else [c + Vector2(-2.4, -1.6), c + Vector2(2.4, 1.6)]
		for q in points:
			(lots[z] as Fab.Lot).cylindre(0.22, 0.06, Fab.t_pos(Vector3(q.x, H - 0.055, q.y)), Fab.emissif("plafonnier_pavillon", Color("#fff0d2"), 1.4), 20)
			decor.poser(z, "PvLuminaire", Fab.t_pos(Vector3(q.x, H, q.y)), false)
			var l := OmniLight3D.new()
			l.name = "Lampe_" + z
			l.light_color = Color("#ffe9c6")
			l.light_energy = 1.25
			l.omni_range = 6.0 if petit else 7.0
			l.omni_attenuation = 1.1
			l.light_cull_mask = int(COUCHES[z]) | 3
			l.position = Vector3(q.x, H - 0.45, q.y)
			lumieres.add_child(l)
	# Une petite lampe par poste, et une pour le programme au mur, sans ombre : ce qui se lit est
	# toujours éclairé.
	for id in BORNES:
		var b: Dictionary = BORNES[id]
		var t := Fab.t_pos(b["pos"], Vector3(0, float(b["angle"]), 0))
		_lampe_lecture("Lampe_" + id, t * Vector3(0, 2.5, 1.0), COUCHES[b["zone"]])
	_lampe_lecture("Lampe_programme", Vector3(152.6, 2.5, 10.3), COUCHES["reception"])


func _lampe_lecture(nom: String, pos: Vector3, couche: int) -> void:
	var l := OmniLight3D.new()
	l.name = nom
	l.light_color = Color("#ffe9c6")
	l.light_energy = 0.55
	l.omni_range = 3.4
	l.light_cull_mask = couche | 3
	l.position = pos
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


## Emprise au sol d'un poste (rectangle droit : les postes sont tournés par quarts de tour).
static func emprise_borne(id: String) -> Rect2:
	var b: Dictionary = BORNES[id]
	var t := Vector2(b["largeur"], PROFONDEUR_POSTE)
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
	ambiance.arreter()
	extras.arreter()
