class_name ExtrasAile
extends Node3D
## Chapitre 2, « L'aile abandonnée » : ce qui n'est pas obligatoire (v23).
##
##   Preuves   P21 liste des lits (poste), P22 cassette 03:17 (chambre 18, à écouter sur le
##             magnétophone du poste une fois le courant revenu), P23 deux photographies de la
##             chambre 18 (cadre et enveloppe), P24 bon de transfert (local technique).
##   Gags      G21 tampon ABSENT, G22 distributeur de gobelets (trois au plus), G23 chasse d'eau,
##             G24 combiné du standard.
##   Décor     tasse de café encore fumante, valises, miroirs, affiche, toilettes.
##
## Rien ici ne bloque la progression : les énigmes (aile_enigmes.gd) ne dépendent d'aucun de
## ces éléments. Les preuves sont des notes du carnet (Jeu.PREUVES_AILE), les gags des bêtises
## (Jeu.BETISES_AILE) ; les deux sont comptés dans le rapport d'exploration.

const TITRE_P21 := "Liste des lits — Secteur B"
const TEXTE_P21 := "16 : transfert effectué. 18 : transfert effectué. 17 : transfert [barré à la main]. NE PAS DÉPLACER. Consigne exceptionnelle, direction."
const TITRE_P22 := "Cassette « 03:17 — B — copie privée »"
const TEXTE_P22 := "Une voix d'homme, fatiguée : « Les résultats ne correspondent pas aux dossiers. N'ouvrez pas les archives sans moi. S'ils vous demandent qui a enregistré ce message… dites que vous ne vous souvenez plus. »"
const SOUS_TITRE_P22 := "Cassette : « Les résultats ne correspondent pas aux dossiers. N'ouvrez pas les archives sans moi. S'ils vous demandent qui a enregistré ce message… dites que vous ne vous souvenez plus. »"
const TITRE_P23 := "Deux photographies de la chambre 18"
const TEXTE_P23 := "Même cadrage, même heure à l'horloge. Sur la première, marquée « avant », une chaise est devant la fenêtre. Sur la seconde, marquée « après ? », la chaise n'y est plus."
const TITRE_P24 := "Bon de transfert"
const TEXTE_P24 := "Secteur B → ARCHIVES. Transfert des dossiers uniquement. 17 : NE PAS TRANSFÉRER. Autorisation : [illisible]."
const TITRE_N27 := "Étiquette de la cassette"
const TEXTE_N27 := "« 03:17 — B — copie privée ». Il faudrait un magnétophone, et du courant, pour l'écouter."
const TITRE_N28 := "Photographie encadrée (chambre 18)"
const TEXTE_N28 := "La chambre 18. Une chaise est posée devant la fenêtre, l'horloge marque trois heures dix-sept. Au dos du cadre : « avant »."
const TITRE_N29 := "Photographie dans une enveloppe"
const TEXTE_N29 := "La chambre 18, même cadrage. L'horloge marque trois heures dix-sept. Il n'y a pas de chaise devant la fenêtre. Au dos : « après ? »."
const AFFICHE := "RÈGLEMENT DU SECTEUR B\n\n1. Les patients restent dans leur chambre.\n2. Les clés reviennent au poste.\n3. On ne parle pas des archives.\n4. Voir l'article 3."

const MAX_TAMPONS := 6
const MAX_GOBELETS := 3
const DUREE_CHASSE := 8.6
## Où tombent les marques du tampon sur la feuille (X, Z en mètres, angle en degrés).
const MARQUES := [[-0.04, -0.07, 12.0], [0.03, 0.0, -8.0], [-0.03, 0.07, 20.0], [0.05, -0.09, -15.0], [0.0, 0.11, 5.0], [0.04, 0.05, 30.0]]

var aile: Aile
var feuille: Bouton
var tampons := 0
var _marques: Array = []
var _dernier_tampon := -10.0
## Le tampon a-t-il été relevé depuis le dernier coup ? (v24 : le tenir posé ne tamponne pas en rafale)
var _tampon_releve := true
var _minuteur_chasse: Tween
var _sons_gags: Array = []
var magnetophone: Bouton
var _bobines: Array = []
var _lecteur: AudioStreamPlayer3D
var _fin_ecoute := -10.0
var cadre: Bouton
var bon: Bouton
var distributeur: Bouton
var gobelets: Array = []
var chasse: Bouton
var _fin_chasse := -10.0
var combine: Bouton
var _fin_combine := -10.0
var vapeur: Array = []
## Anomalie de la chambre 18 (v29) : après le retour du courant, la chaise change de place
## pendant que le joueur ne la voit pas. Facultatif, rien n'en dépend.
const CHAISE_AVANT := [Vector3(12.85, 0.45, 9.35), 250.0]
const CHAISE_APRES := [Vector3(10.2, 0.45, 9.6), 90.0]
const TITRE_N2A := "Chambre 18"
const TEXTE_N2A := "La chaise n'est plus à sa place. Elle est maintenant tournée vers la photographie. Tu n'as entendu personne entrer."
var chaise_18: Node3D
var _collision_chaise: CollisionShape3D
var _t := 0.0


func _init(a: Aile = null) -> void:
	aile = a


func construire() -> void:
	_poste()
	_chambre_16()
	_chambre_18()
	_sanitaires()
	_local_technique()
	if not Jeu.carnet_change.is_connected(_comparer_photos):
		Jeu.carnet_change.connect(_comparer_photos)


func _couche(zone: String) -> int:
	return int(Aile.COUCHES[zone]) | 1


## Petite boîte de décor attachée à un nœud, éclairée seulement par les lampes de son lieu.
func _b(parent: Node3D, taille: Vector3, pos: Vector3, mat: Material, zone: String, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := Fab.boite(parent, taille, pos, mat, rot)
	mi.layers = _couche(zone)
	return mi


func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3, centre := Vector3.ZERO) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	aile.add_child(b)
	b.forme_boite(taille, centre)
	return b


func _rouge() -> Material:
	return Fab.simple("encre_rouge", Color("#a63e36"), 0.7)


func _sombre() -> Material:
	return Fab.simple("decor_sombre", Color("#2b2925"), 0.6)


# =========================================================================
# Poste des infirmiers : tasse, liste des lits, tampon, magnétophone, combiné
# =========================================================================

func _poste() -> void:
	var lot: Fab.Lot = aile.lots["poste"]
	var haut := 0.76
	# --- Tasse de café : elle fume encore, dans une aile vide depuis des années. ---
	var tasse := Vector3(8.92, haut, 3.58)
	lot.cylindre(0.04, 0.09, Fab.t_pos(tasse + Vector3(0, 0.045, 0)), Fab.m_ceramique(), 16)
	lot.cylindre(0.034, 0.004, Fab.t_pos(tasse + Vector3(0, 0.089, 0)), Fab.simple("cafe", Color("#2a1a10"), 0.3), 16)
	lot.boite(Vector3(0.012, 0.05, 0.03), Fab.t_pos(tasse + Vector3(0, 0.05, 0.05)), Fab.m_ceramique())
	var mat_vapeur := StandardMaterial3D.new()
	mat_vapeur.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_vapeur.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_vapeur.albedo_color = Color(0.5, 0.54, 0.52, 0.05)
	for i in 3:
		var q := MeshInstance3D.new()
		# Une petite volute allongée, à peine visible.
		var qm := SphereMesh.new()
		qm.radius = 0.011
		qm.height = 0.05
		qm.radial_segments = 8
		qm.rings = 4
		q.mesh = qm
		q.material_override = mat_vapeur.duplicate()
		q.name = "Vapeur%d" % i
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Coupée de loin : on ne la dessine que quand on s'approche du bureau.
		q.visibility_range_end = 5.0
		q.position = tasse + Vector3(0, 0.12, 0)
		add_child(q)
		vapeur.append(q)
	var t_tasse := _bouton("TasseCafe", "Tasse de café", Fab.t_pos(tasse + Vector3(0, 0.05, 0)), Vector3(0.1, 0.11, 0.1))
	t_tasse.sur_activer = func(_t): Jeu.dire("La tasse est chaude. Personne n'a travaillé ici depuis des années.", 4.0)
	# --- P21 : la liste des lits, sous une pince à papier. ---
	var liste := aile.papier("P21", "Liste des lits", Vector3(0.148, 0.002, 0.21), Vector3(8.33, haut + 0.006, 3.05), Vector3(0, 96, 0), TEXTE_P21, TITRE_P21, 24)
	liste.ancre_secours = Fab.t_pos(Vector3(8.33, haut + 0.03, 3.05), Vector3(0, 96, 0))
	lot.boite(Vector3(0.23, 0.004, 0.17), Fab.t_pos(Vector3(8.33, haut + 0.002, 3.05), Vector3(0, 6, 0)), Fab.m_bois())
	lot.boite(Vector3(0.02, 0.012, 0.07), Fab.t_pos(Vector3(8.225, haut + 0.011, 3.06), Vector3(0, 6, 0)), Fab.m_metal_brut())
	# --- G21 : la feuille de service et le tampon ABSENT. ---
	feuille = _bouton("FeuilleService", "Feuille de service", Fab.t_pos(Vector3(8.38, haut + 0.002, 3.52), Vector3(0, -4, 0)), Vector3(0.21, 0.02, 0.297), Vector3(0, 0.008, 0))
	_b(feuille, Vector3(0.21, 0.002, 0.297), Vector3.ZERO, Fab.m_papier(), "poste")
	Fab.texte(feuille, "FEUILLE DE SERVICE — SECTEUR B", Vector3(0, 0.0015, -0.125), 22, 0.0005, Vector3(-90, 0, 0))
	Fab.texte(feuille, "Nuit du 3 au 4 :\n\n\n\n\n\n\n\n\nSignature :", Vector3(-0.03, 0.0015, 0.0), 18, 0.0005, Vector3(-90, 0, 0))
	for i in MAX_TAMPONS:
		var m: Array = MARQUES[i]
		var l := Fab.texte(feuille, "ABSENT", Vector3(m[0], 0.002 + i * 0.0002, m[1]), 54, 0.0005, Vector3(-90, m[2], 0), Color("#a63e36"))
		l.visible = false
		_marques.append(l)
	feuille.add_to_group("reception")
	feuille.point_reception = Vector3(0, 0.03, 0)
	feuille.rayon_reception = 0.09
	feuille.fn_invite = func(tenu): return "Tamponner la feuille de service" if tenu != null and tenu.id_objet == "T21" else "Feuille de service"
	feuille.condition_recevoir = func(o): return o.id_objet == "T21" and tampon_pret(o)
	feuille.sur_recevoir = func(_o): tamponner(true)
	feuille.sur_activer = func(_t):
		if tampons == 0:
			Jeu.dire("Feuille de service de la nuit du 3 au 4. Personne ne l'a remplie.", 3.5)
		else:
			Jeu.dire("Feuille de service : %d fois « ABSENT ». C'est assez exact." % tampons, 3.5)
	var tampon := aile.objet("T21", "Tampon", Vector3(0.045, 0.07, 0.045), Fab.m_bois(), Vector3(8.62, haut + 0.036, 3.66), Vector3.ZERO, null, false, true)
	Fab.boite(tampon, Vector3(0.06, 0.012, 0.03), Vector3(0, -0.034, 0), _rouge())
	tampon.matiere = "livre"
	tampon.hauteur_choc = 1.3
	tampon.mass = 0.15
	# Tampon encreur
	lot.boite(Vector3(0.09, 0.014, 0.06), Fab.t_pos(Vector3(8.62, haut + 0.007, 3.56)), Fab.m_metal_brut())
	lot.boite(Vector3(0.078, 0.004, 0.048), Fab.t_pos(Vector3(8.62, haut + 0.015, 3.56)), _rouge())
	# --- P22 : le magnétophone à cassette. ---
	magnetophone = _bouton("Magnetophone", "Magnétophone", Fab.t_pos(Vector3(8.78, haut, 2.98), Vector3(0, -80, 0)), Vector3(0.26, 0.08, 0.18), Vector3(0, 0.04, 0))
	_b(magnetophone, Vector3(0.26, 0.06, 0.18), Vector3(0, 0.03, 0), Fab.materiau_nomme("boitier"), "poste")
	_b(magnetophone, Vector3(0.15, 0.004, 0.09), Vector3(-0.03, 0.062, -0.02), Fab.simple("vitre_cassette", Color("#3a4743"), 0.2, 0.3), "poste")
	for dx in [-0.065, 0.005]:
		var bob := Fab.cylindre(magnetophone, 0.022, 0.006, Vector3(dx, 0.066, -0.02), Fab.simple("bobine", Color("#cfc8b1"), 0.5), Vector3.ZERO, 6)
		bob.layers = _couche("poste")
		_bobines.append(bob)
	for k in 4:
		_b(magnetophone, Vector3(0.028, 0.012, 0.03), Vector3(-0.09 + k * 0.036, 0.064, 0.065), Fab.simple("touche_magneto", Color("#b9b29b"), 0.6), "poste")
	_b(magnetophone, Vector3(0.05, 0.004, 0.11), Vector3(0.095, 0.061, 0.0), _sombre(), "poste")
	magnetophone.add_to_group("reception")
	magnetophone.point_reception = Vector3(-0.03, 0.08, -0.02)
	magnetophone.rayon_reception = 0.09
	magnetophone.fn_invite = func(tenu): return "Écouter la cassette" if tenu != null and tenu.id_objet == "C22" else "Magnétophone"
	magnetophone.condition_recevoir = func(o): return o.id_objet == "C22" and Jeu.temps() > _fin_ecoute
	magnetophone.sur_recevoir = func(_o): ecouter_cassette(true)
	magnetophone.sur_activer = func(_t):
		if Jeu.a_note("P22"):
			Jeu.lire(TITRE_P22, TEXTE_P22)
		elif not Jeu.a("courant"):
			Jeu.dire("Un magnétophone à cassette. Il est vide, et il n'y a pas de courant.", 3.5)
		else:
			Jeu.dire("Un magnétophone à cassette. Il est vide.", 3.0)
	_lecteur = AudioStreamPlayer3D.new()
	_lecteur.bus = "Voix"
	_lecteur.unit_size = 3.0
	magnetophone.add_child(_lecteur)
	_lecteur.position = Vector3(0, 0.08, 0)
	# --- G24 : le combiné du standard. ---
	var st := Fab.t_pos(Vector3(9.8, 1.3, 1.5))
	combine = _bouton("Combine", "Combiné du standard", st * Fab.t_pos(Vector3(0.42, -0.14, 0.085)), Vector3(0.07, 0.24, 0.07))
	_b(combine, Vector3(0.035, 0.2, 0.03), Vector3.ZERO, _sombre(), "poste")
	_b(combine, Vector3(0.05, 0.045, 0.045), Vector3(0, 0.09, 0.005), _sombre(), "poste")
	_b(combine, Vector3(0.05, 0.045, 0.045), Vector3(0, -0.09, 0.005), _sombre(), "poste")
	lot.boite(Vector3(0.08, 0.03, 0.03), st * Fab.t_pos(Vector3(0.42, -0.02, 0.075)), Fab.materiau_nomme("chrome"))
	combine.sur_activer = func(_t): decrocher(true)


## Un nouveau coup de tampon demande de l'avoir relevé de la feuille (14 cm), puis un court délai.
func tampon_pret(o: Objet) -> bool:
	if not _tampon_releve and o.global_position.distance_to(feuille.position_reception()) > 0.14:
		_tampon_releve = true
	return _tampon_releve and Jeu.temps() - _dernier_tampon > 0.6


## Fin du chapitre : la cassette, le combiné et la chasse d'eau se taisent.
func arreter_tout() -> void:
	if _lecteur != null:
		_lecteur.stop()
	_fin_ecoute = -10.0
	if _minuteur_chasse != null and _minuteur_chasse.is_valid():
		_minuteur_chasse.kill()
	# Les sons des gags encore en cours (chasse d'eau, tampon, distributeur) : coupés un par un,
	# sans toucher aux ambiances ni aux sons de la fin (v25).
	for j in _sons_gags:
		Sons.arreter(j)
	_sons_gags = []


## Son d'un gag : son jeton est gardé pour pouvoir le couper au moment de la fin.
func _son_gag(nom: String, position: Vector3, volume := 0.0, hauteur := 1.0) -> void:
	var j := Sons.jouer(nom, position, volume, hauteur)
	# On ne garde que les jetons des sons qui passent encore (v30) : rien ne s'accumule.
	_sons_gags = _sons_gags.filter(func(x): return Sons.en_cours(x))
	if j > 0:
		_sons_gags.append(j)


## Un coup de tampon sur la feuille. Le premier est noté comme bêtise ; les suivants sont libres.
func tamponner(avec_son: bool) -> void:
	if aile.chapitre_fini:
		return
	_dernier_tampon = Jeu.temps()
	_tampon_releve = false
	if tampons >= MAX_TAMPONS:
		if avec_son:
			Jeu.dire("Il n'y a plus de place sur la feuille : tout le monde est absent.", 3.5)
		return
	(_marques[tampons] as Node3D).visible = true
	tampons += 1
	if avec_son:
		_son_gag("sfx_tampon", feuille.global_position, -2.0)
		if Jeu.noter_betise("tampon"):
			Jeu.dire("Excellent. Même le papier est absent.", 3.5)
	Jeu.demander_sauvegarde()


## La cassette est écoutée (elle reste en main). Sans courant, le magnétophone ne tourne pas.
func ecouter_cassette(avec_son: bool) -> void:
	if not Jeu.a("courant"):
		aile.enigmes._refus("Le magnétophone ne tourne pas : le secteur B est sans courant.")
		return
	if aile.chapitre_fini:
		# Pendant la scène de fin, la bande ne passe pas par-dessus l'annonce : le texte reste lisible.
		Jeu.ajouter_note("P22", TITRE_P22, TEXTE_P22)
		Jeu.lire(TITRE_P22, TEXTE_P22)
		return
	var duree := 14.0
	var flux := Sons.flux("voix_cassette")
	if flux != null:
		duree = flux.get_length()
	_fin_ecoute = Jeu.temps() + duree
	if avec_son:
		Sons.jouer("sfx_clic", magnetophone.global_position, -4.0, 0.8)
		if flux != null:
			_lecteur.stream = flux
			_lecteur.play()
		# Le texte est toujours affiché : la preuve se lit même sans le son.
		Jeu.afficher_sous_titre(SOUS_TITRE_P22, duree)
	Jeu.ajouter_note("P22", TITRE_P22, TEXTE_P22)


## Le combiné du standard. Hors liaison : une voix lasse, une seule fois à la fois.
func decrocher(avec_son: bool) -> void:
	var en: EnigmesAile = aile.enigmes
	if aile.chapitre_fini:
		return
	# Depuis la v25, le combiné répond aussi après la liaison (dès que la voix de la liaison a
	# fini) : la bêtise ne peut plus être manquée pour de bon.
	if Jeu.temps() < _fin_combine or (en._hp_standard != null and en._hp_standard.playing):
		return
	var duree := 5.0
	var flux := Sons.flux("voix_combine")
	if flux != null:
		duree = flux.get_length()
	_fin_combine = Jeu.temps() + duree + 1.0
	Jeu.noter_betise("combine")
	if not avec_son:
		return
	Sons.jouer("sfx_clic", combine.global_position, -6.0, 0.7)
	if flux != null and en._hp_standard != null:
		en._hp_standard.stream = flux
		en._hp_standard.play()
	Jeu.afficher_sous_titre("Combiné : « Service fermé pour cause de service fermé. »", duree)


# =========================================================================
# Chambres
# =========================================================================

## Valise ouverte (fond creux et couvercle relevé). t : centre du fond, au niveau du support.
func _valise(zone: String, t: Transform3D) -> void:
	var lot: Fab.Lot = aile.lots[zone]
	var cuir := Fab.simple("valise", Color("#5b4632"), 0.75)
	var doublure := Fab.simple("valise_doublure", Color("#7d6f57"), 0.9)
	var parois := [
		[Vector3(0.6, 0.012, 0.4), Vector3(0, 0.006, 0)],
		[Vector3(0.6, 0.14, 0.012), Vector3(0, 0.07, 0.194)],
		[Vector3(0.6, 0.14, 0.012), Vector3(0, 0.07, -0.194)],
		[Vector3(0.012, 0.14, 0.4), Vector3(0.294, 0.07, 0)],
		[Vector3(0.012, 0.14, 0.4), Vector3(-0.294, 0.07, 0)],
	]
	for p in parois:
		lot.boite(p[0], t * Fab.t_pos(p[1]), cuir)
		var cs := Fab.collision(aile.monde, p[0], Vector3.ZERO)
		cs.transform = t * Fab.t_pos(p[1])
	lot.boite(Vector3(0.57, 0.004, 0.37), t * Fab.t_pos(Vector3(0, 0.014, 0)), doublure)
	# Couvercle relevé, appuyé un peu en arrière.
	var couv := t * Fab.t_pos(Vector3(0, 0.14, -0.2), Vector3(-100, 0, 0))
	lot.boite(Vector3(0.6, 0.03, 0.4), couv * Fab.t_pos(Vector3(0, 0.015, -0.2)), cuir)
	var cc := Fab.collision(aile.monde, Vector3(0.6, 0.03, 0.4), Vector3.ZERO)
	cc.transform = couv * Fab.t_pos(Vector3(0, 0.015, -0.2))
	lot.boite(Vector3(0.12, 0.02, 0.02), t * Fab.t_pos(Vector3(0, 0.08, 0.21)), Fab.m_metal_brut())


func _chambre_16() -> void:
	var lot: Fab.Lot = aile.lots["chambre_16"]
	# Une valise ouverte et vide, par terre : quelqu'un est parti sans elle.
	_valise("chambre_16", Fab.t_pos(Vector3(14.1, 0, 2.3), Vector3(0, -70, 0)))
	lot.boite(Vector3(0.3, 0.03, 0.22), Fab.t_pos(Vector3(13.55, 0.015, 2.75), Vector3(0, 25, 0)), Fab.m_tissu())
	# Affiche du règlement, mur est.
	var r: Rect2 = Aile.ZONES["chambre_16"]
	var x := r.end.x
	lot.boite(Vector3(0.004, 0.6, 0.42), Fab.t_pos(Vector3(x - 0.002, 1.55, 3.9)), Fab.m_papier())
	var l := Fab.texte(aile, AFFICHE, Vector3(x - 0.006, 1.55, 3.9), 30, 0.0009, Vector3(0, -90, 0))
	l.name = "Affiche_reglement"


## Petite photographie dessinée (plan XY, face vers +Z) : le mur, la fenêtre, l'horloge, et
## la chaise devant la fenêtre si elle y est.
func _photo(parent: Node3D, avec_chaise: bool, zone: String) -> void:
	var sepia := Fab.simple("photo_mur", Color("#8d8468"), 0.9)
	var clair := Fab.simple("photo_clair", Color("#d6cfae"), 0.9)
	var sol := Fab.simple("photo_sol", Color("#5e573f"), 0.9)
	var noir := Fab.simple("photo_noir", Color("#2e281c"), 0.9)
	_b(parent, Vector3(0.16, 0.11, 0.001), Vector3(0, 0, 0.0005), sepia, zone)
	_b(parent, Vector3(0.16, 0.03, 0.001), Vector3(0, -0.04, 0.001), sol, zone)
	_b(parent, Vector3(0.05, 0.055, 0.001), Vector3(-0.02, 0.012, 0.001), clair, zone)
	_b(parent, Vector3(0.002, 0.055, 0.001), Vector3(-0.02, 0.012, 0.0015), noir, zone)
	_b(parent, Vector3(0.05, 0.002, 0.001), Vector3(-0.02, 0.012, 0.0015), noir, zone)
	# Horloge : trois heures dix-sept.
	var h := Fab.cylindre(parent, 0.009, 0.001, Vector3(0.05, 0.035, 0.001), clair, Vector3(90, 0, 0), 12)
	h.layers = _couche(zone)
	_b(parent, Vector3(0.006, 0.0012, 0.001), Vector3(0.053, 0.035, 0.002), noir, zone)
	_b(parent, Vector3(0.0012, 0.008, 0.001), Vector3(0.0505, 0.0315, 0.002), noir, zone, Vector3(0, 0, -12))
	if avec_chaise:
		_b(parent, Vector3(0.022, 0.003, 0.001), Vector3(-0.02, -0.03, 0.002), noir, zone)
		_b(parent, Vector3(0.003, 0.034, 0.001), Vector3(-0.0295, -0.016, 0.002), noir, zone)
		_b(parent, Vector3(0.022, 0.003, 0.001), Vector3(-0.02, -0.004, 0.002), noir, zone)
		_b(parent, Vector3(0.003, 0.02, 0.001), Vector3(-0.0295, -0.04, 0.002), noir, zone)
		_b(parent, Vector3(0.003, 0.02, 0.001), Vector3(-0.0105, -0.04, 0.002), noir, zone)


func _chambre_18() -> void:
	var lot: Fab.Lot = aile.lots["chambre_18"]
	# Valise ouverte sur le lit fait au carré ; la cassette est dedans.
	var v := Fab.t_pos(Vector3(12.75, 0.62, 11.1), Vector3(0, 90, 0))
	_valise("chambre_18", v)
	var k7 := aile.objet("C22", "Cassette", Vector3(0.1, 0.012, 0.064), _sombre(), v * Vector3(0.08, 0.024, 0.03), Vector3(0, 70, 0))
	Fab.boite(k7, Vector3(0.08, 0.001, 0.03), Vector3(0, 0.0065, -0.008), Fab.simple("etiquette", Color("#e3dcc5"), 0.9))
	Fab.texte(k7, "03:17 — B\ncopie privée", Vector3(0, 0.0075, -0.008), 22, 0.0005, Vector3(-90, 0, 0), Color("#7a2b22"))
	k7.note_id = "N27"
	k7.titre_lecture = TITRE_N27
	k7.texte_lecture = TEXTE_N27
	k7.matiere = "plastique"
	k7.hauteur_choc = 1.5
	k7.mass = 0.05
	k7.ancre_secours = Fab.t_pos(Vector3(12.75, 0.66, 11.75))
	lot.boite(Vector3(0.3, 0.02, 0.22), v * Fab.t_pos(Vector3(-0.1, 0.026, -0.05)), Fab.m_tissu_fonce())
	# P23 (1) : la photographie encadrée, mur ouest.
	var r: Rect2 = Aile.ZONES["chambre_18"]
	cadre = _bouton("CadrePhoto", "Regarder la photographie", Fab.t_pos(Vector3(r.position.x + 0.006, 1.5, 9.6), Vector3(0, 90, 0)), Vector3(0.24, 0.19, 0.03), Vector3(0, 0, 0.01))
	_b(cadre, Vector3(0.22, 0.17, 0.012), Vector3.ZERO, Fab.m_bois(), "chambre_18")
	var image := Node3D.new()
	image.position = Vector3(0, 0, 0.0065)
	cadre.add_child(image)
	_photo(image, true, "chambre_18")
	cadre.sur_activer = func(_t):
		Jeu.ajouter_note("N28", TITRE_N28, TEXTE_N28)
		Jeu.lire(TITRE_N28, TEXTE_N28)
	# P23 (2) : la même chambre, sans la chaise, dans une enveloppe posée sur le lit.
	lot.boite(Vector3(0.23, 0.003, 0.165), Fab.t_pos(Vector3(12.75, 0.622, 11.78), Vector3(0, 12, 0)), Fab.simple("enveloppe", Color("#c9b98f"), 0.9))
	var photo := aile.objet("PH2", "Photographie", Vector3(0.16, 0.003, 0.11), Fab.m_papier(), Vector3(12.77, 0.627, 11.77), Vector3(0, 20, 0))
	var dessus := Node3D.new()
	dessus.rotation_degrees = Vector3(-90, 0, 0)
	dessus.position = Vector3(0, 0.0016, 0)
	photo.add_child(dessus)
	_photo(dessus, false, "chambre_18")
	photo.est_papier = true
	photo.mass = 0.02
	photo.note_id = "N29"
	photo.titre_lecture = TITRE_N29
	photo.texte_lecture = TEXTE_N29
	photo.ancre_secours = Fab.t_pos(Vector3(12.77, 0.66, 11.77))
	# La chaise (v29) : devant le mur nord-est au départ, comme sur la photographie « avant ».
	chaise_18 = Node3D.new()
	chaise_18.name = "Chaise18"
	aile.add_child(chaise_18)
	Fab.instance_modele(chaise_18, "Chaise").layers = _couche("chambre_18")
	_collision_chaise = Fab.collision(aile.monde, Vector3(0.42, 0.45, 0.42), Vector3.ZERO)
	placer_chaise(false)
	# Un livre sur la table de nuit, à côté de la boîte.
	lot.boite(Vector3(0.13, 0.03, 0.19), Fab.t_pos(Vector3(9.9, 1.965, 11.3), Vector3(0, 20, 0)), Fab.simple("livre_18", Color("#3e4d5c"), 0.8))


func placer_chaise(apres: bool) -> void:
	var pose: Array = CHAISE_APRES if apres else CHAISE_AVANT
	chaise_18.transform = Fab.t_pos(pose[0], Vector3(0, pose[1], 0))
	_collision_chaise.transform = chaise_18.transform * Fab.t_pos(Vector3(0, -0.225, 0))


## Peut-on voir ce point depuis cette tête ? (devant soi, à peu près)
static func en_vue(tete: Transform3D, p: Vector3) -> bool:
	var d := p - tete.origin
	return d.length() < 1.5 or (-tete.basis.z).dot(d.normalized()) > 0.25


## Le courant est revenu, le joueur n'est pas dans la chambre et ne regarde ni la chaise ni
## l'endroit où elle va : elle change de place, une seule fois. Rien d'essentiel ne bouge.
## Facultatif : rien n'en dépend, et dans le doute (place occupée) le changement attend (v30).
func anomalie(tete: Transform3D) -> void:
	var zone := Aile.nom_zone(tete.origin)
	if Jeu.a("anomalie_18"):
		# Le carnet le note quand on voit vraiment la chaise, pas en entrant dos à elle (v30).
		if zone == "chambre_18" and not Jeu.a("anomalie_18_vue") and chaise_regardee(tete):
			Jeu.poser("anomalie_18_vue")
			Jeu.ajouter_note("N2A", TITRE_N2A, TEXTE_N2A)
		return
	if not Jeu.a("courant") or aile.chapitre_fini or zone == "chambre_18" or zone == "":
		return
	if zone == "couloir" and (en_vue(tete, CHAISE_AVANT[0]) or en_vue(tete, CHAISE_APRES[0])):
		return
	if not place_libre():
		return
	placer_chaise(true)
	Jeu.poser("anomalie_18")
	Jeu.demander_sauvegarde()


## Volume de la chaise à sa nouvelle place, un peu agrandi (v30).
const VOLUME_CHAISE := Vector3(0.62, 0.95, 0.62)
## Aucun joueur (corps, même au seuil) à moins de cette distance de la nouvelle place.
const MARGE_JOUEUR := 0.6


## La nouvelle place est-elle vraiment libre ? Requête physique sur le volume de la chaise :
## aucun objet (même long, dont le centre serait loin) ni le corps du joueur. Les centres des
## objets sont aussi vérifiés, pour ce qui n'aurait pas encore de collision.
func place_libre() -> bool:
	var p: Vector3 = CHAISE_APRES[0]
	for o in Jeu.objets.values():
		if is_instance_valid(o) and (o as Objet).actif and (o as Objet).global_position.distance_to(p) < 0.7:
			return false
	if chaise_18 == null or not chaise_18.is_inside_tree():
		return true
	var espace := chaise_18.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var forme := BoxShape3D.new()
	forme.size = VOLUME_CHAISE
	q.shape = forme
	q.transform = Fab.t_pos(p + Vector3(0, 0.03, 0), Vector3(0, CHAISE_APRES[1], 0))
	q.collision_mask = Interaction.MASQUE_OBJETS
	if not espace.intersect_shape(q, 1).is_empty():
		return false
	forme.size = VOLUME_CHAISE + Vector3(2, 2, 2) * MARGE_JOUEUR
	q.collision_mask = Interaction.MASQUE_JOUEUR
	if not espace.intersect_shape(q, 1).is_empty():
		return false
	# Le corps ne doit pas non plus être dans la chambre, même au seuil, la tête dans le couloir.
	var r: Rect2 = Aile.ZONES["chambre_18"]
	forme.size = Vector3(r.size.x, 2.0, r.size.y)
	q.transform = Transform3D(Basis(), Vector3(r.get_center().x, 1.0, r.get_center().y))
	return espace.intersect_shape(q, 1).is_empty()


## Dans la chambre 18, la chaise à sa nouvelle place est-elle devant les yeux du joueur ?
func chaise_regardee(tete: Transform3D) -> bool:
	var d: Vector3 = CHAISE_APRES[0] - tete.origin
	return d.length() < 5.0 and (-tete.basis.z).dot(d.normalized()) > 0.4


## Les deux photographies ont été vues : la comparaison devient une preuve (une seule).
func _comparer_photos() -> void:
	if Jeu.chapitre != 2 or Jeu.a_note("P23"):
		return
	if Jeu.a_note("N28") and Jeu.a_note("N29"):
		Jeu.ajouter_note("P23", TITRE_P23, TEXTE_P23)
		Jeu.dire("Les deux photographies ne racontent pas la même chose.", 4.0)


# =========================================================================
# Sanitaires : miroirs, toilettes, distributeur de gobelets
# =========================================================================

func _sanitaires() -> void:
	var lot: Fab.Lot = aile.lots["sanitaires"]
	var r: Rect2 = Aile.ZONES["sanitaires"]
	var est := r.end.x
	var sud := r.end.y
	var miroir := Fab.simple("miroir_terni", Color("#93a09c"), 0.18, 1.0)
	for z in [9.8, 11.1]:
		lot.boite(Vector3(0.008, 0.6, 0.46), Fab.t_pos(Vector3(est - 0.004, 1.5, z)), miroir)
		lot.boite(Vector3(0.014, 0.64, 0.5), Fab.t_pos(Vector3(est - 0.002, 1.5, z)), Fab.m_metal_brut())
	# Toilettes, dans l'angle sud-ouest.
	var x := r.position.x + 0.65
	var cer := Fab.m_ceramique()
	lot.boite(Vector3(0.38, 0.4, 0.5), Fab.t_pos(Vector3(x, 0.2, sud - 0.5)), cer)
	lot.boite(Vector3(0.4, 0.03, 0.46), Fab.t_pos(Vector3(x, 0.415, sud - 0.5)), Fab.simple("abattant", Color("#d9d3bf"), 0.5))
	lot.boite(Vector3(0.44, 0.38, 0.2), Fab.t_pos(Vector3(x, 0.59, sud - 0.12)), cer)
	lot.boite(Vector3(0.46, 0.03, 0.22), Fab.t_pos(Vector3(x, 0.795, sud - 0.12)), cer)
	Fab.collision(aile.monde, Vector3(0.4, 0.43, 0.5), Vector3(x, 0.215, sud - 0.5))
	Fab.collision(aile.monde, Vector3(0.46, 0.81, 0.22), Vector3(x, 0.405, sud - 0.12))
	chasse = _bouton("ChasseDEau", "Tirer la chasse d'eau", Fab.t_pos(Vector3(x, 0.81, sud - 0.12)), Vector3(0.1, 0.04, 0.1), Vector3(0, 0.01, 0))
	var bouton := Fab.cylindre(chasse, 0.03, 0.02, Vector3(0, 0.01, 0), Fab.materiau_nomme("chrome"), Vector3.ZERO, 16)
	bouton.layers = _couche("sanitaires")
	chasse.sur_activer = func(_t): tirer_chasse(true)
	# Distributeur de gobelets, entre les deux lavabos.
	var d := Fab.t_pos(Vector3(est, 1.42, 10.45), Vector3(0, -90, 0))
	lot.boite(Vector3(0.2, 0.46, 0.13), d * Fab.t_pos(Vector3(0, 0, 0.065)), Fab.m_metal_peint())
	lot.cylindre(0.045, 0.16, d * Fab.t_pos(Vector3(0, -0.3, 0.07)), Fab.simple("tube_gobelets", Color("#cfd6d2"), 0.3), 14)
	Fab.collision(aile.monde, Vector3(0.2, 0.46, 0.13), d * Vector3(0, 0, 0.065))
	var plaque := Fab.texte(aile, "GOBELETS", Vector3.ZERO, 40, 0.0008, Vector3.ZERO, Color("#22241f"))
	plaque.transform = d * Fab.t_pos(Vector3(0, 0.15, 0.132))
	plaque.name = "Plaque_gobelets"
	distributeur = _bouton("Distributeur", "Distributeur de gobelets", d * Fab.t_pos(Vector3(0, -0.02, 0.14)), Vector3(0.2, 0.3, 0.04))
	_b(distributeur, Vector3(0.09, 0.03, 0.02), Vector3(0, -0.1, 0), Fab.materiau_nomme("chrome"), "sanitaires")
	distributeur.fn_invite = func(_t): return "Distributeur de gobelets" + (" (vide)" if gobelets_sortis() >= MAX_GOBELETS else "")
	distributeur.sur_activer = func(_t): servir_gobelet(true)
	var blanc := Fab.simple("gobelet_carton", Color("#e6e0cf"), 0.8)
	for i in MAX_GOBELETS:
		var g := aile.objet("GB%d" % (i + 1), "Gobelet", Vector3(0.07, 0.09, 0.07), blanc, d * Vector3(0, -0.36, 0.07), Vector3.ZERO, null, false, true)
		g.matiere = "plastique"
		g.hauteur_choc = 1.6
		g.mass = 0.02
		# Couché par terre devant le distributeur : c'est là qu'on le retrouve à la reprise.
		g.ancre_secours = Fab.t_pos(Vector3(est - 0.45 - i * 0.07, 0.04, 10.45 + (i - 1) * 0.16), Vector3(90, i * 50.0, 0))
		g.activer_objet(false)
		gobelets.append(g)


func gobelets_sortis() -> int:
	var n := 0
	for g in gobelets:
		if (g as Objet).actif or (g as Objet).deplace:
			n += 1
	return n


## Le distributeur lâche un gobelet de travers. Trois au plus : après, il est vide.
func servir_gobelet(avec_son: bool) -> void:
	if aile.chapitre_fini:
		return
	var n := gobelets_sortis()
	if n >= MAX_GOBELETS:
		if avec_son:
			_son_gag("sfx_verrou", distributeur.global_position, -10.0, 1.6)
			Jeu.dire("Le distributeur est vide.", 2.5)
		return
	var g: Objet = gobelets[n]
	g.activer_objet(true)
	g.deplace = true
	g.freeze = false
	g.sleeping = false
	# De travers : chacun part d'un côté différent.
	g.angular_velocity = Vector3(3.0 - n * 2.5, 0.0, 2.0 + n)
	g.linear_velocity = Vector3(-0.5, 0.2, (n - 1) * 0.35)
	if avec_son:
		_son_gag("sfx_distributeur", distributeur.global_position, -4.0)
	if Jeu.noter_betise("gobelets") and avec_son:
		Jeu.dire("La machine semble avoir démissionné.", 3.5)
	Jeu.demander_sauvegarde()


## Une chasse d'eau bien trop solennelle, puis une goutte. Pas deux à la fois.
func tirer_chasse(avec_son: bool) -> void:
	if Jeu.temps() < _fin_chasse or aile.chapitre_fini:
		return
	_fin_chasse = Jeu.temps() + DUREE_CHASSE
	Jeu.noter_betise("chasse")
	if not avec_son:
		return
	# « Malaises adoucis » : le même gag, moins fort.
	var volume := -9.0 if Jeu.reglages.get("malaise_doux", false) else 0.0
	_son_gag("sfx_chasse", chasse.global_position, volume)
	Jeu.afficher_sous_titre("[Une chasse d'eau solennelle… puis une seule goutte]", 6.5)
	_minuteur_chasse = create_tween()
	_minuteur_chasse.tween_interval(6.6)
	_minuteur_chasse.tween_callback(func(): Jeu.dire("Au moins, quelque chose fonctionne encore.", 3.5))


# =========================================================================
# Local technique : P24, le bon de transfert
# =========================================================================

func _local_technique() -> void:
	bon = _bouton("BonTransfert", "Lire le bon de transfert", Fab.t_pos(Vector3(17.86, 1.42, 1.506)), Vector3(0.2, 0.27, 0.03), Vector3(0, 0, 0.008))
	_b(bon, Vector3(0.18, 0.25, 0.003), Vector3.ZERO, Fab.m_papier(), "local_technique")
	_b(bon, Vector3(0.06, 0.025, 0.012), Vector3(0, 0.125, 0.006), Fab.m_metal_brut(), "local_technique")
	Fab.texte(bon, "BON DE TRANSFERT", Vector3(0, 0.085, 0.003), 30, 0.00055)
	Fab.texte(bon, "Secteur B → ARCHIVES\nTransfert des dossiers\nuniquement.", Vector3(0, 0.03, 0.003), 24, 0.00055)
	Fab.texte(bon, "17 : NE PAS TRANSFÉRER", Vector3(0, -0.035, 0.003), 28, 0.00055, Vector3(0, 0, 4), Color("#a63e36"))
	Fab.texte(bon, "Autorisation : ~~~~~~", Vector3(0, -0.09, 0.003), 22, 0.00055)
	var cachet := Fab.cylindre(bon, 0.028, 0.001, Vector3(0.045, -0.085, 0.002), Fab.simple("cachet", Color("#8a5a55"), 0.9), Vector3(90, 0, 0), 20)
	cachet.layers = _couche("local_technique")
	bon.sur_activer = func(_t):
		Jeu.ajouter_note("P24", TITRE_P24, TEXTE_P24)
		Jeu.lire(TITRE_P24, TEXTE_P24)


# =========================================================================
# Animation légère, sauvegarde
# =========================================================================

func _process(delta: float) -> void:
	_t += delta
	# Vapeur de la tasse : trois volutes qui montent et s'effacent. Rien n'est calculé quand le
	# joueur est loin du bureau (elle n'est de toute façon pas dessinée à plus de 5 m), v24.
	var cam := get_viewport().get_camera_3d()
	var pres := cam == null or cam.global_position.distance_to(Vector3(8.92, 0.9, 3.58)) < 6.0
	if cam != null and chaise_18 != null:
		anomalie(cam.global_transform)
	for i in (vapeur.size() if pres else 0):
		var q: MeshInstance3D = vapeur[i]
		var u := fposmod(_t * 0.22 + i / 3.0, 1.0)
		q.position = Vector3(8.92 + 0.012 * sin(_t * 0.9 + i * 2.1), 0.76 + 0.11 + u * 0.16, 3.58 + 0.01 * cos(_t * 0.7 + i))
		q.scale = Vector3.ONE * (0.7 + u * 1.3)
		(q.material_override as StandardMaterial3D).albedo_color.a = 0.07 * sin(u * PI)
	# Les bobines tournent pendant l'écoute.
	if Jeu.temps() < _fin_ecoute:
		for b in _bobines:
			(b as Node3D).rotate_y(-delta * 2.5)


func etat_pieces() -> Dictionary:
	return {"tampons": tampons, "gobelets": gobelets_sortis()}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	if d.has("tampons"):
		var n = d["tampons"]
		if not Jeu._nombre_fini(n) or float(n) != floorf(float(n)) or int(n) < 0 or int(n) > MAX_TAMPONS:
			return false
	if d.has("gobelets"):
		var g = d["gobelets"]
		if not Jeu._nombre_fini(g) or float(g) != floorf(float(g)) or int(g) < 0 or int(g) > MAX_GOBELETS:
			return false
	return true


## Après les énigmes (qui remettent déjà chaque objet à sa place sauvegardée).
func restaurer_etat() -> void:
	placer_chaise(Jeu.a("anomalie_18"))
	var n := clampi(int(Jeu.etats_pieces.get("tampons", 0)), 0, MAX_TAMPONS)
	tampons = n
	for i in MAX_TAMPONS:
		(_marques[i] as Node3D).visible = i < n
	# Les gobelets déjà tombés sont retrouvés par terre (leur place exacte n'est pas gardée).
	var sortis := clampi(int(Jeu.etats_pieces.get("gobelets", 0)), 0, MAX_GOBELETS)
	for i in sortis:
		var g: Objet = gobelets[i]
		if not g.actif:
			g.activer_objet(true)
			g.deplace = true
			g.teleporter(g.ancre_secours)
