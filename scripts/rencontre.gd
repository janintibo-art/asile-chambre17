class_name Rencontre
extends Node
## Une rencontre du sous-sol (v34) : la présence D-41 ou le Gardien G-41, pilotés par une petite
## machine à états. Prototype : volumes simples, valeurs à équilibrer au casque.
##
## États : APPROCHE (se place au plus près du joueur, dans sa zone permise), ANTICIPATION (signal
## visible avant l'attaque), RECUPERATION, NEUTRALISE, RETRAIT ; ARRET (fin, défaite, pause
## longue). L'IA réfléchit 12 fois par seconde, le mouvement est interpolé à chaque image.
## Jamais d'attaque si le joueur est en zone sûre, à travers un mur ou hors de portée ; vérifié
## au moment même du coup. La résolution passe toujours par fn_resoudre (une seule fois).

## v35 : la présentation (modèle animé, effet d'impact, vibration) suit ces signaux ; elle ne
## décide de rien. etat_change : nouvel état logique ; attaque_lancee : le coup part (validé ou
## non) ; touchee : un coup de bâton accepté (un seul signal par coup).
signal etat_change(etat: String)
signal attaque_lancee
signal touchee(point: Vector3, charges_restantes: int)

const FREQ_IA := 12.0
## Temps minimal entre deux coups du même outil, et retour obligatoire hors de la cible.
const DELAI_OUTIL := 0.45
const RETOUR_NEUTRE := 0.15
const RAYON_CIBLE := 0.4

var profil: ProfilEnnemi
var combat: CombatManager
## Le nœud visible (il se déplace) ; la cible à frapper le suit.
var corps: Node3D
var cible: Bouton
var charges := 3
var etat := "APPROCHE"
## Appelé avec la méthode « combat » quand la rencontre est neutralisée.
var fn_resoudre: Callable
## Signal visuel de l'anticipation (vrai : allumé).
var fn_signal: Callable
## Hauteur de la cible au-dessus du sol du corps.
var hauteur_cible := 1.1
var attaques := 0
## v41 : l'outil qui frappe (O41, le bâton, au contact ; O51, le stabilisateur, à distance par
## fn_outil). Avec un outil à distance, la cible ne reçoit rien : la gâchette appelle l'outil.
var id_outil := "O41"
var outil_a_distance := false
var fn_outil: Callable
## v41 : la rencontre peut-elle menacer maintenant (phase appliquée, délai de grâce) ? Sinon
## elle ne bouge pas, n'attaque pas, ne peut pas être frappée et toute préparation s'annule.
var fn_peut_menacer: Callable
## v49 : peut-on la viser même quand elle ne menace pas (G-61 qui rejoint son quai) ?
var fn_frappable: Callable
## v49 : où aller quand elle ne poursuit pas le joueur (ronde par points de passage) ; vide :
## toujours au plus près du joueur.
var fn_destination: Callable
## v49 : rayon du corps (0 : seul le rayon central est contrôlé, comme avant). Au-dessus de 0,
## chaque pas balaie un cylindre de ce rayon contre le décor et le joueur (destination occupée,
## obstacle mobile), sans se compter lui-même (exclure).
var rayon_corps := 0.0
var exclure: Array[RID] = []
## v54 (chapitre 7) : jeton global de menace. Appelé juste avant de préparer un coup ; faux : la
## rencontre ne prépare rien (une autre prépare déjà le sien). Vide : toujours permis (comme avant).
var fn_peut_anticiper: Callable
## v54 : le plus court chemin n'est recalculé qu'à cet intervalle au plus (0 : à chaque pensée, comme
## avant), et seulement si fn_budget (budget partagé entre adversaires) le permet.
var recalcul_min := 0.0
var fn_budget: Callable
var _recalcul_dans := 0.0
## v54 : facteur de vitesse (ronde lente en Exploration) ; 1 : vitesse du profil.
var facteur_vitesse := 1.0
var texte_cible := "Frapper avec le bâton"
var texte_sans_outil := "Adversaire (le bâton de service permet de se défendre)"
var message_sans_outil := "Sans le bâton, mieux vaut rejoindre la zone protégée."
var _minuteur := 0.0
var _accumule := 0.0
var _arme := true
var _dernier_coup := -10.0
var _destination := Vector3.ZERO
## Trajet (v38, audit n°9 GA02) : le prochain point vers lequel le corps avance (la destination
## elle-même, ou un point de passage autour du refuge). Chaque pas est contrôlé ; sans chemin sûr,
## l'adversaire attend sur place.
var _prochain := Vector3.ZERO
var en_attente := false
## Pas refusés (segment qui couperait une zone interdite ou une paroi) : diagnostic pour les essais.
var pas_refuses := 0
## v51 (audit n°10, A10-03/04) : diagnostic du trajet, lu par les tests et le parcours de mesure.
## Distance réellement parcourue (m), temps passé à rouler (s), requêtes physiques faites
## (rayons, balayages, chevauchements) et calculs complets de chemin (Dijkstra).
var distance_parcourue := 0.0
var temps_roulage := 0.0
var requetes_physiques := 0
var calculs_chemin := 0
## Forme du corps réutilisée pour chaque contrôle (v51 : plus de forme neuve à chaque pas).
var _forme_volume: CylinderShape3D
var _requete_volume: PhysicsShapeQueryParameters3D
## Hauteur des rayons de contrôle des parois (taille du modèle).
const HAUTEUR_CONTROLE := 0.9
## Écart des points de passage aux coins des zones interdites.
const ECART_COINS := 0.12


func _init(p: ProfilEnnemi = null, c: CombatManager = null, noeud: Node3D = null) -> void:
	profil = p
	combat = c
	corps = noeud
	if p != null:
		charges = p.charges
		name = p.id


func _ready() -> void:
	_destination = corps.position
	_prochain = corps.position
	cible = Bouton.new()
	cible.name = "Cible"
	cible.nom = "Adversaire"
	corps.add_child(cible)
	cible.forme_boite(Vector3(0.6, 1.6, 0.6), Vector3(0, 0.9, 0))
	cible.add_to_group("reception")
	cible.point_reception = Vector3(0, hauteur_cible, 0)
	cible.rayon_reception = RAYON_CIBLE
	cible.fn_invite = func(tenu):
		if not active():
			return ""
		return texte_cible if tenu != null and tenu.id_objet == id_outil else texte_sans_outil
	cible.condition_recevoir = func(o): return not outil_a_distance and o.id_objet == id_outil and peut_etre_frappe()
	cible.sur_recevoir = func(o): frapper(o)
	cible.sur_activer = func(t):
		if not active():
			return
		if outil_a_distance and t != null and t.id_objet == id_outil and fn_outil.is_valid():
			fn_outil.call()
		else:
			Jeu.dire(message_sans_outil, 3.0)
	combat.rencontres[profil.id] = self


func active() -> bool:
	return etat in ["APPROCHE", "ANTICIPATION", "RECUPERATION"]


func peut_etre_frappe() -> bool:
	return active() and peut_etre_vise() and _arme and combat.temps() - _dernier_coup >= DELAI_OUTIL and combat.peut_agir()


## La rencontre est-elle dans l'état où elle agit (v41 : phase et délai de grâce) ?
func menace() -> bool:
	return not fn_peut_menacer.is_valid() or bool(fn_peut_menacer.call())


## Peut-elle recevoir un coup (elle menace, ou v49 : elle reste une cible sans menacer) ?
func peut_etre_vise() -> bool:
	return menace() or (fn_frappable.is_valid() and bool(fn_frappable.call()))


func _physics_process(delta: float) -> void:
	if not active():
		return
	# L'outil doit ressortir de la cible avant de pouvoir frapper de nouveau (pas d'oscillation).
	var o: Objet = Jeu.objets.get(id_outil)
	if not _arme and (not combat.vr or o == null or not o.tenu or o.global_position.distance_to(cible.position_reception()) > RAYON_CIBLE + RETOUR_NEUTRE):
		_arme = true
	# Menu ouvert, monde arrêté ou pause de reprise : la présence ne bouge plus (v36, v38).
	# v51 (A10-03) : en Exploration, un profil à ronde passive circule sans jamais poursuivre ni
	# attaquer (sa destination ne vise jamais le joueur, _penser ne prépare aucun coup).
	if profil.vitesse > 0.0 and combat.peut_agir() and menace() and (profil.poursuit_en_exploration or profil.ronde_en_exploration or CombatManager.attaques_permises()):
		_avancer(delta)
	_accumule += delta
	if _accumule >= 1.0 / FREQ_IA:
		_penser(_accumule)
		_accumule = 0.0


## Le joueur est-il à découvert : hors zone sûre, attaques permises ?
func _joueur_expose(j: Vector3) -> bool:
	if profil.zone_joueur.size != Vector2.ZERO and not profil.zone_joueur.has_point(Vector2(j.x, j.z)):
		return false
	return CombatManager.attaques_permises() and not combat.niveau.zone_sure(j)


func _a_portee(j: Vector3, marge := 0.0) -> bool:
	var c := corps.global_position
	if Vector2(c.x, c.z).distance_to(Vector2(j.x, j.z)) > profil.portee + marge:
		return false
	var espace := corps.get_world_3d().direct_space_state
	return Interaction.chemin_libre(espace, c + Vector3(0, 1.2, 0), j + Vector3(0, 1.2, 0))


func _penser(dt: float) -> void:
	if not combat.peut_agir() or not menace():
		if etat == "ANTICIPATION":
			_annuler_anticipation()
		return
	var j: Vector3 = combat.niveau.position_joueur()
	if fn_destination.is_valid():
		_destination = fn_destination.call(j)
	elif CombatManager.attaques_permises() or profil.poursuit_en_exploration:
		_destination = point_permis(j)
	else:
		# Ronde passive sans fonction de ronde : il reste où il est, jamais vers le joueur.
		_destination = corps.position
	if recalcul_min <= 0.0:
		_prochain = prochain_point(corps.position, _destination)
	else:
		# v54 : chemin en cache, recalculé au plus 1 / recalcul_min fois par seconde (budget partagé).
		_recalcul_dans -= dt
		if _recalcul_dans <= 0.0 and (not fn_budget.is_valid() or bool(fn_budget.call())):
			_prochain = prochain_point(corps.position, _destination)
			_recalcul_dans = recalcul_min
	_regarder(j)
	match etat:
		"APPROCHE":
			if _joueur_expose(j) and _a_portee(j) and (not fn_peut_anticiper.is_valid() or bool(fn_peut_anticiper.call())):
				_etat("ANTICIPATION")
				_minuteur = CombatManager.anticipation_pour(profil)
				if fn_signal.is_valid():
					fn_signal.call(true)
		"ANTICIPATION":
			if not _joueur_expose(j) or not _a_portee(j, 0.4):
				_annuler_anticipation()
				return
			_minuteur -= dt
			if _minuteur <= 0.0:
				_attaquer(j)
		"RECUPERATION":
			_minuteur -= dt
			if _minuteur <= 0.0:
				_etat("APPROCHE")


func _annuler_anticipation() -> void:
	_etat("APPROCHE")
	if fn_signal.is_valid():
		fn_signal.call(false)


func _attaquer(j: Vector3) -> void:
	_etat("RECUPERATION")
	_minuteur = profil.recuperation
	if fn_signal.is_valid():
		fn_signal.call(false)
	attaques += 1
	attaque_lancee.emit()
	# Vérifié au moment même du coup : à portée, rien entre les deux, joueur exposé.
	if menace() and _joueur_expose(j) and _a_portee(j, 0.2):
		combat.recevoir({"id": "%s_%d" % [profil.id, attaques], "source": profil.id, "degats": profil.degats * CombatManager.facteur_degats()})


func _regarder(j: Vector3) -> void:
	var d := j - corps.global_position
	if Vector2(d.x, d.z).length() > 0.05:
		corps.rotation.y = lerp_angle(corps.rotation.y, atan2(-d.x, -d.z), 0.35)


## Le point le plus proche du joueur où l'adversaire a le droit d'être : dans sa zone, jamais
## dans une zone interdite (refuge, renfoncement), ni collé au joueur.
func point_permis(j: Vector3) -> Vector3:
	var z := profil.zone
	if z.size == Vector2.ZERO:
		return corps.position
	var c := corps.position
	# S'arrêter à 0,8 m du joueur.
	var vers := Vector2(j.x - c.x, j.z - c.z)
	var cible_2d := Vector2(j.x, j.z) - vers.normalized() * 0.8 if vers.length() > 0.8 else Vector2(c.x, c.z)
	var p := Vector2(clampf(cible_2d.x, z.position.x, z.end.x), clampf(cible_2d.y, z.position.y, z.end.y))
	for r in profil.interdits:
		if (r as Rect2).has_point(p):
			p = _hors_de(r, p)
	return Vector3(p.x, c.y, p.y)


## Un pas vers le prochain point, seulement si le segment parcouru reste permis.
func _avancer(delta: float) -> void:
	var c := corps.position
	if c.distance_to(_prochain) < 0.01:
		if _prochain.distance_to(_destination) < 0.01:
			return
		# v54 : en attente (pas refusé, pas de chemin), le prochain calcul attend la pensée suivante.
		if recalcul_min > 0.0 and en_attente:
			return
		# Point de passage atteint : la suite du trajet.
		_prochain = prochain_point(c, _destination)
	var suivant := c.move_toward(_prochain, profil.vitesse * facteur_vitesse * delta)
	if suivant.is_equal_approx(c):
		return
	if segment_permis(c, suivant):
		distance_parcourue += c.distance_to(suivant)
		temps_roulage += delta
		corps.position = suivant
	else:
		pas_refuses += 1
		_prochain = c
		en_attente = true


## Le segment de a à b (positions du corps) est-il sûr : dans la zone, sans couper de zone
## interdite (refuge et abords), sans traverser de paroi ?
func segment_permis(a: Vector3, b: Vector3) -> bool:
	var a2 := Vector2(a.x, a.z)
	var b2 := Vector2(b.x, b.z)
	if not profil.zone.grow(0.02).has_point(b2):
		return false
	for r in profil.interdits:
		if segment_coupe(r, a2, b2):
			return false
	if corps == null or not corps.is_inside_tree():
		return true
	var base := (corps.get_parent() as Node3D).global_transform if corps.get_parent() is Node3D else Transform3D.IDENTITY
	var haut := Vector3(0, HAUTEUR_CONTROLE, 0)
	var espace := corps.get_world_3d().direct_space_state
	requetes_physiques += 1
	if not Interaction.chemin_libre(espace, base * (a + haut), base * (b + haut), 0.0):
		return false
	return rayon_corps <= 0.0 or volume_libre(base * a, base * b)


## v49 : le corps entier (cylindre de rayon_corps, de 0,15 m à 1,35 m) peut-il glisser de a à b
## sans toucher le décor ni le joueur ?
## v51 (audit n°10, A10-04) : un balayage ne voit pas toujours une forme déjà en contact au
## départ. La place d'arrivée est donc toujours contrôlée par chevauchement ; un corps déjà en
## contact au départ n'a le droit qu'à un pas qui le mène à une place libre (sortie
## d'intersection), jamais à traverser. La forme et la requête sont gardées d'un pas à l'autre.
func volume_libre(a: Vector3, b: Vector3) -> bool:
	if _forme_volume == null or not is_equal_approx(_forme_volume.radius, rayon_corps):
		_forme_volume = CylinderShape3D.new()
		_forme_volume.radius = rayon_corps
		_forme_volume.height = 1.2
		_requete_volume = PhysicsShapeQueryParameters3D.new()
		_requete_volume.shape = _forme_volume
		_requete_volume.collision_mask = Interaction.MASQUE_MONDE | Interaction.MASQUE_JOUEUR
	var q := _requete_volume
	q.exclude = exclure
	var espace := corps.get_world_3d().direct_space_state
	# Arrivée : une place libre, sinon rien.
	q.transform = Transform3D(Basis.IDENTITY, b + Vector3(0, 0.75, 0))
	q.motion = Vector3.ZERO
	requetes_physiques += 1
	if not espace.intersect_shape(q, 1).is_empty():
		return false
	# Départ déjà en contact : le pas vers une place libre est la sortie d'intersection.
	q.transform = Transform3D(Basis.IDENTITY, a + Vector3(0, 0.75, 0))
	requetes_physiques += 1
	if not espace.intersect_shape(q, 1).is_empty():
		return true
	# Départ et arrivée libres : rien ne doit se trouver entre les deux.
	q.motion = b - a
	requetes_physiques += 1
	var r := espace.cast_motion(q)
	return r.size() == 2 and r[0] >= 1.0


## Le segment entre-t-il dans le rectangle ? (Sortir d'un rectangle où l'on se trouve déjà est
## permis : un corps placé là par une ancienne version doit pouvoir en sortir.)
static func segment_coupe(r: Rect2, a: Vector2, b: Vector2) -> bool:
	if r.has_point(b):
		return true
	if r.has_point(a):
		return false
	var coins := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		if Geometry2D.segment_intersects_segment(a, b, coins[i], coins[(i + 1) % 4]) != null:
			return true
	return false


## Points de passage : les coins des zones interdites, un peu écartés, ramenés dans la zone.
func points_de_passage() -> Array[Vector3]:
	var res: Array[Vector3] = []
	var z := profil.zone.grow(-0.02)
	for r in profil.interdits:
		var g := (r as Rect2).grow(ECART_COINS)
		for q in [g.position, Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y)]:
			var p := Vector2(clampf(q.x, z.position.x, z.end.x), clampf(q.y, z.position.y, z.end.y))
			var libre := true
			for r2 in profil.interdits:
				libre = libre and not (r2 as Rect2).has_point(p)
			if libre:
				res.append(Vector3(p.x, corps.position.y if corps != null else 0.0, p.y))
	return res


## Le prochain point à viser pour aller de c à d : d lui-même si le segment est sûr, sinon le
## premier point d'un plus court chemin par les points de passage ; c (attendre) s'il n'y en a pas.
func prochain_point(c: Vector3, d: Vector3) -> Vector3:
	en_attente = false
	calculs_chemin += 1
	if c.distance_to(d) < 0.01 or segment_permis(c, d):
		return d
	var noeuds: Array[Vector3] = [c]
	noeuds.append_array(points_de_passage())
	noeuds.append(d)
	var n := noeuds.size()
	var dist: Array[float] = []
	var avant: Array[int] = []
	var fait: Array[bool] = []
	for i in n:
		dist.append(INF)
		avant.append(-1)
		fait.append(false)
	dist[0] = 0.0
	for _k in n:
		var u := -1
		for i in n:
			if not fait[i] and dist[i] < INF and (u < 0 or dist[i] < dist[u]):
				u = i
		if u < 0 or u == n - 1:
			break
		fait[u] = true
		for v in n:
			if fait[v] or v == u:
				continue
			var nd := dist[u] + noeuds[u].distance_to(noeuds[v])
			if nd < dist[v] and segment_permis(noeuds[u], noeuds[v]):
				dist[v] = nd
				avant[v] = u
	if avant[n - 1] < 0:
		en_attente = true
		return c
	var k := n - 1
	while avant[k] != 0:
		k = avant[k]
	return noeuds[k]


static func _hors_de(r: Rect2, p: Vector2) -> Vector2:
	var options := [
		Vector2(r.position.x - 0.05, p.y), Vector2(r.end.x + 0.05, p.y),
		Vector2(p.x, r.position.y - 0.05), Vector2(p.x, r.end.y + 0.05),
	]
	var meilleur: Vector2 = options[0]
	for o in options:
		if p.distance_to(o) < p.distance_to(meilleur):
			meilleur = o
	return meilleur


## Un coup de bâton (en VR : le bâton entre dans la cible ; sur PC : clic en visant, bâton en main).
func frapper(_o: Objet) -> bool:
	if not peut_etre_frappe():
		return false
	_arme = false
	_dernier_coup = combat.temps()
	charges -= 1
	# Un coup accepté : un son, un signal (effet visuel, vibration) ; jamais pour un coup refusé.
	Sons.jouer(profil.son_impact, cible.position_reception(), -2.0)
	touchee.emit(cible.position_reception(), charges)
	combat.coup_porte.emit(profil.id)
	if etat == "ANTICIPATION":
		# Un coup interrompt l'attaque qui se prépare.
		_etat("RECUPERATION")
		_minuteur = profil.recuperation
		if fn_signal.is_valid():
			fn_signal.call(false)
	if charges <= 0:
		_etat("NEUTRALISE")
		if fn_signal.is_valid():
			fn_signal.call(false)
		if fn_resoudre.is_valid():
			fn_resoudre.call("combat")
	else:
		Jeu.dire("Touché : encore %d." % charges, 1.5)
	return true


## La rencontre a été résolue autrement (CALMER, contournement) : elle se retire.
func retirer() -> void:
	if etat != "NEUTRALISE":
		_etat("RETRAIT")
	arreter()


func arreter() -> void:
	if etat in ["APPROCHE", "ANTICIPATION", "RECUPERATION"]:
		_etat("ARRET")
	set_physics_process(false)
	if fn_signal.is_valid():
		fn_signal.call(false)
	if cible != null and is_instance_valid(cible):
		cible.desactive = true
		cible.collision_layer = 0


func _etat(e: String) -> void:
	if etat == e:
		return
	etat = e
	etat_change.emit(e)


## La cible existe-t-elle pour les coups (v41 : retirée hors de la bonne phase) ?
func regler_cible(oui: bool) -> void:
	if cible == null or not is_instance_valid(cible):
		return
	var actif := oui and active()
	cible.desactive = not actif
	cible.collision_layer = Interactif.COUCHE if actif else 0
