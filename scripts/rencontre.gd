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
var _minuteur := 0.0
var _accumule := 0.0
var _arme := true
var _dernier_coup := -10.0
var _destination := Vector3.ZERO


func _init(p: ProfilEnnemi = null, c: CombatManager = null, noeud: Node3D = null) -> void:
	profil = p
	combat = c
	corps = noeud
	if p != null:
		charges = p.charges
		name = p.id


func _ready() -> void:
	_destination = corps.position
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
		return "Frapper avec le bâton" if tenu != null and tenu.id_objet == "O41" else "Adversaire (le bâton de service permet de se défendre)"
	cible.condition_recevoir = func(o): return o.id_objet == "O41" and peut_etre_frappe()
	cible.sur_recevoir = func(o): frapper(o)
	cible.sur_activer = func(_t):
		if active():
			Jeu.dire("Sans le bâton, mieux vaut rejoindre la zone protégée.", 3.0)
	combat.rencontres[profil.id] = self


func active() -> bool:
	return etat in ["APPROCHE", "ANTICIPATION", "RECUPERATION"]


func peut_etre_frappe() -> bool:
	return active() and _arme and combat.temps() - _dernier_coup >= DELAI_OUTIL and combat.peut_agir()


func _physics_process(delta: float) -> void:
	if not active():
		return
	# L'outil doit ressortir de la cible avant de pouvoir frapper de nouveau (pas d'oscillation).
	var o: Objet = Jeu.objets.get("O41")
	if not _arme and (not combat.vr or o == null or not o.tenu or o.global_position.distance_to(cible.position_reception()) > RAYON_CIBLE + RETOUR_NEUTRE):
		_arme = true
	# Menu ouvert ou monde arrêté : la présence ne bouge plus (v36).
	if profil.vitesse > 0.0 and combat.monde_actif():
		corps.position = corps.position.move_toward(_destination, profil.vitesse * delta)
	_accumule += delta
	if _accumule >= 1.0 / FREQ_IA:
		_penser(_accumule)
		_accumule = 0.0


## Le joueur est-il à découvert : hors zone sûre, attaques permises ?
func _joueur_expose(j: Vector3) -> bool:
	return CombatManager.attaques_permises() and not SousSol.zone_sure(j)


func _a_portee(j: Vector3, marge := 0.0) -> bool:
	var c := corps.global_position
	if Vector2(c.x, c.z).distance_to(Vector2(j.x, j.z)) > profil.portee + marge:
		return false
	var espace := corps.get_world_3d().direct_space_state
	return Interaction.chemin_libre(espace, c + Vector3(0, 1.2, 0), j + Vector3(0, 1.2, 0))


func _penser(dt: float) -> void:
	if not combat.peut_agir():
		if etat == "ANTICIPATION":
			_annuler_anticipation()
		return
	var j := combat.niveau.position_joueur()
	_destination = point_permis(j)
	_regarder(j)
	match etat:
		"APPROCHE":
			if _joueur_expose(j) and _a_portee(j):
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
	if _joueur_expose(j) and _a_portee(j, 0.2):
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
