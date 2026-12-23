class_name Stabilisateur
extends Node
## O51, le stabilisateur de référence (v41, chapitre 5) : outil fictif, non balistique, tenu à
## une main. Une impulsion par appui volontaire (gâchette en VR, F ou clic sur la cible sur PC),
## jamais sur un simple mouvement ou un contact. Trois charges visibles ; RECHARGER sans coût en
## préparation et dans les deux refuges, jamais à découvert. Il ne décide pas de la fin d'une
## rencontre : un coup accepté passe par Rencontre.frapper (une seule fois), et la résolution par
## EnigmesLabo.
##
## Une impulsion n'est déchargée que si tout est bon : monde actif, outil tenu et main suivie,
## délai de 0,65 s écoulé, au moins une charge, joueur à découvert (pas depuis un refuge), une
## cible visée dans la bonne phase, à 4 m au plus, sans paroi entre l'outil et la cible ni entre
## la tête et la cible. Sinon rien n'est consommé et rien ne vibre.
##
## v49 : le même outil sert d'émetteur de service O61 au chapitre 6 (SortieService). Les réglages
## propres à chaque outil (identifiant, portée, délai, lieu de recharge, tir raté) sont des
## variables ; leurs valeurs par défaut sont celles d'O51, inchangées. Le niveau doit offrir
## objet(), position_joueur(), combat, chapitre_fini, nom_zone(p) et zone_protegee(p).

signal impulsion_acceptee(id: String)

const CHARGES_MAX := 3
const PORTEE := 4.0
const DELAI := 0.65
## Distance maximale entre le rayon de visée et le point de la cible (aide de visée raisonnable,
## jamais à travers une paroi).
const RAYON_VISEE := 0.55
## Durée d'affichage du faisceau (bref, non clignotant).
const DUREE_FAISCEAU := 0.15
const POSITION := Vector3(27.9, 0.935, 12.25)
const RECHARGE_PREPARATION := Vector3(31.4, 1.05, 12.24)

## Le niveau (Laboratoire ou SortieService).
var labo
var objet: Objet
## Réglages de l'outil (O51 par défaut).
var id_outil := "O51"
var drapeau := "s5_o51"
var nom_outil := "Stabilisateur de référence (O51)"
var nom_court := "stabilisateur"
var portee := PORTEE
var delai := DELAI
var position_outil := POSITION
var zones_recharge: Array = ["preparation"]
var texte_recharge := "Recharger dans la zone protégée."
var texte_protege := "Depuis le refuge, utilise le pupitre."
## O61 (dossier du chapitre 6) : une impulsion volontaire qui ne touche rien pendant une rencontre
## consomme sa charge ; hors rencontre, rien n'est consommé.
var rate_consomme := false
var rates := 0
## Point visé hors rencontre (cible de simulation) : une impulsion dessus est un exercice, sans
## charge ni événement de combat.
var cible_simulation := Vector3.INF
var exercices := 0
## Couleurs de l'outil.
var couleur_corps := Color("#c9b25a")
var couleur_anneau := Color("#bfe3e8")
## v54 : nombre de charges de l'outil (O71 : quatre ; O51 et O61 : trois, inchangés).
var charges_max := CHARGES_MAX
var charges := CHARGES_MAX
var impulsions := 0
var refus := 0
var dernier_refus := ""
## Les rencontres que l'outil peut viser (branché par RencontresLabo).
var fn_cibles: Callable
## Origine et direction de la visée : [origine, direction] (remplaçable par les tests).
var fn_visee: Callable
var _derniere := -10.0
var _faisceau: MeshInstance3D
var _fin_faisceau := -1.0
var _affichage: Label3D
var _dernier_message := -10.0
var _dernier_texte := ""
var boutons_recharge: Array = []


func _init(l = null) -> void:
	labo = l


## Règle l'outil pour l'émetteur de service O61 du chapitre 6 (v49).
func regler_o61(pos: Vector3) -> void:
	id_outil = "O61"
	drapeau = "s6_o61"
	nom_outil = "Émetteur de service (O61)"
	nom_court = "émetteur"
	portee = 7.0
	delai = 0.45
	position_outil = pos
	zones_recharge = ["vestiaire"]
	texte_recharge = "Recharger au vestiaire ou au refuge de l'atelier."
	texte_protege = "Depuis le refuge, utilise le pupitre (STATION ou ISOLER)."
	rate_consomme = true
	couleur_corps = Color("#d8d2c0")
	couleur_anneau = Color("#9fd8c4")


## Règle l'outil pour l'émetteur de jardin O71 du chapitre 7 (v54) : quatre charges, 0,6 s entre
## deux impulsions, portée 6 m ; recharge à la maintenance et au refuge du jardin.
func regler_o71(pos: Vector3) -> void:
	id_outil = "O71"
	drapeau = "s7_o71"
	nom_outil = "Émetteur de jardin (O71)"
	nom_court = "émetteur"
	portee = 6.0
	delai = 0.6
	charges_max = 4
	charges = 4
	position_outil = pos
	zones_recharge = ["maintenance"]
	texte_recharge = "Recharger à l'établi de la maintenance ou au refuge du jardin."
	texte_protege = "Depuis le refuge, utilise le pupitre (FEUILLE, STATION ou ISOLER)."
	rate_consomme = true
	couleur_corps = Color("#cfe3c4")
	couleur_anneau = Color("#a8e0b4")


func construire() -> void:
	var o: Objet = labo.objet(id_outil, nom_outil, Vector3(0.07, 0.09, 0.26), Fab.simple("outil_" + id_outil, couleur_corps, 0.5, 0.3), position_outil, Vector3(0, 80, 0), null, true)
	o.mass = 0.6
	# Silhouette de lecteur de codes industriel : poignée, tête, anneau diffus à l'avant.
	var poignee := MeshInstance3D.new()
	var bp := BoxMesh.new()
	bp.size = Vector3(0.05, 0.12, 0.06)
	poignee.mesh = bp
	poignee.material_override = Fab.m_noir()
	poignee.position = Vector3(0, -0.09, 0.06)
	poignee.rotation_degrees.x = -15.0
	o.add_child(poignee)
	# O51 : un anneau diffus ; O61 : trois anneaux lumineux (outil de diagnostic, dossier).
	var n_anneaux := 3 if id_outil == "O61" else 1
	if id_outil == "O71":
		_reperes_o71(o)
	for k in n_anneaux:
		var anneau := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.045 - k * 0.008
		cm.bottom_radius = cm.top_radius
		cm.height = 0.02 if n_anneaux == 1 else 0.012
		anneau.mesh = cm
		anneau.material_override = Fab.emissif("anneau_" + id_outil.to_lower(), couleur_anneau, 0.6)
		anneau.rotation_degrees.x = 90.0
		anneau.position = Vector3(0, 0, -0.135 + k * 0.028)
		o.add_child(anneau)
	_affichage = Fab.texte(o, "", Vector3(0, 0.047, 0.02), 26, 0.0006, Vector3(-90, 0, 0), Color("#1d1d1b"))
	o.sur_utiliser = func(): impulsion()
	o.indication_vr = "Gâchette : impulsion"
	objet = o
	_faisceau = MeshInstance3D.new()
	_faisceau.name = "Faisceau" + id_outil
	var fm := CylinderMesh.new()
	fm.top_radius = 0.012
	fm.bottom_radius = 0.012
	fm.height = 1.0
	_faisceau.mesh = fm
	_faisceau.material_override = Fab.emissif("faisceau_" + id_outil.to_lower(), Color("#d8f0f2"), 0.9)
	_faisceau.visible = false
	labo.add_child(_faisceau)
	# Recharge de la préparation (la batterie du décor) ; celles des refuges sont sur leurs pupitres.
	if id_outil == "O51":
		ajouter_recharge(Fab.t_pos(RECHARGE_PREPARATION, Vector3(0, 180, 0)), "preparation")
	_montrer()


## O71 (dossier) : modèle compact vert pâle, repères géométriques visibles (losange, triangle,
## bandes) et un seul anneau carré à l'avant.
func _reperes_o71(o: Objet) -> void:
	var sombre := Fab.simple("reperes_o71", Color("#2f4a38"), 0.6)
	# Trois bandes vers la poignée (l'affichage des charges reste lisible devant elles).
	for k in 3:
		Fab.boite(o, Vector3(0.074, 0.004, 0.008), Vector3(0, 0.046, 0.118 - k * 0.016), sombre)
	Fab.boite(o, Vector3(0.03, 0.03, 0.004), Vector3(0.037, 0.0, -0.06), sombre, Vector3(0, 90, 45))
	Fab.boite(o, Vector3(0.03, 0.03, 0.004), Vector3(-0.037, 0.0, -0.06), sombre, Vector3(0, 90, 45))
	var cadre := Fab.simple("cadre_o71", Color("#e6f0dc"), 0.5)
	for b in [[Vector3(0.09, 0.012, 0.012), Vector3(0, 0.04, -0.135)], [Vector3(0.09, 0.012, 0.012), Vector3(0, -0.04, -0.135)],
			[Vector3(0.012, 0.09, 0.012), Vector3(0.04, 0, -0.135)], [Vector3(0.012, 0.09, 0.012), Vector3(-0.04, 0, -0.135)]]:
		Fab.boite(o, b[0], b[1], cadre)


## Un bouton RECHARGER (préparation, pupitres des refuges).
func ajouter_recharge(t: Transform3D, zone: String) -> Bouton:
	var b := Bouton.new()
	b.name = "Recharger%s_%s" % [id_outil, zone]
	b.nom = "RECHARGER (%s)" % id_outil
	b.transform = t
	labo.add_child(b)
	b.forme_boite(Vector3(0.2, 0.08, 0.04))
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.2, 0.07, 0.02)
	mi.mesh = bm
	mi.material_override = Fab.simple("touche_recharge", Color("#cfe0c8"), 0.5)
	var couches = labo.get("COUCHES")
	mi.layers = (int(couches.get(zone, 1)) if couches is Dictionary else 1) | 1
	b.add_child(mi)
	Fab.texte(b, "RECHARGER " + id_outil, Vector3(0, 0, 0.012), 18, 0.0007, Vector3.ZERO, Color("#22241f"))
	b.fn_invite = func(_t): return "Recharger %s (%d / %d)" % [("l'" if nom_court.begins_with("é") else "le ") + nom_court, charges, charges_max]
	b.sur_activer = func(_t): recharger(true)
	boutons_recharge.append(b)
	return b


func decouvert() -> bool:
	return Jeu.a(drapeau) and objet != null and not objet.consomme


## Recharge sans coût, seulement à l'abri (préparation, refuges). Rend vrai si la charge a changé.
func recharger(avec_son: bool) -> bool:
	if not decouvert():
		_message("Aucun %s à recharger." % nom_court)
		return false
	if not lieu_de_recharge(labo.position_joueur()):
		_message(texte_recharge)
		return false
	if charges >= charges_max:
		_message("%s chargé : %d / %d." % [nom_court.capitalize(), charges, charges_max])
		return false
	charges = charges_max
	_montrer()
	if avec_son:
		Sons.jouer("sfx_allumage", objet.global_position, -10.0)
		Jeu.dire("%s rechargé : %d charges." % [nom_court.capitalize(), charges_max], 2.5)
	return true


## Recharge permise ici : lieu de recharge de l'outil, ou refuge (jamais à découvert).
func lieu_de_recharge(p: Vector3) -> bool:
	return zones_recharge.has(labo.nom_zone(p)) or labo.zone_protegee(p)


## Une impulsion volontaire. Rend « ok » si un coup a été accepté, sinon la raison du refus
## (rien n'est consommé).
func impulsion() -> String:
	var r := _impulsion()
	if r != "ok":
		refus += 1
		dernier_refus = r
	return r


func _impulsion() -> String:
	if objet == null or labo.chapitre_fini or labo.combat == null or not labo.combat.peut_agir():
		return "inactif"
	if not objet.tenu:
		return "non_tenu"
	if not _suivi_ok():
		return "suivi"
	var t: float = labo.combat.temps()
	if t - _derniere < delai:
		return "delai"
	if charges <= 0:
		_message("Aucune charge. " + texte_recharge)
		return "charges"
	var j: Vector3 = labo.position_joueur()
	if labo.zone_protegee(j):
		_message(texte_protege)
		return "protege"
	var visee := _visee()
	var depuis: Vector3 = visee[0]
	var dir: Vector3 = (visee[1] as Vector3).normalized()
	var espace: PhysicsDirectSpaceState3D = labo.get_world_3d().direct_space_state
	var tete: Vector3 = labo.position_joueur() + Vector3(0, 1.5, 0)
	var cam: Camera3D = labo.get_viewport().get_camera_3d() if labo.is_inside_tree() else null
	if cam != null and labo.nom_zone(cam.global_position) != "":
		tete = cam.global_position
	var r := _cible_visee(depuis, dir)
	if r == null:
		# O61 : pendant une rencontre, un tir volontaire qui ne vise rien est un raté (une charge).
		if rate_consomme and _rencontre_en_cours():
			return _rate(t, depuis, depuis + dir * portee)
		if cible_simulation != Vector3.INF and _vise_point(depuis, dir, cible_simulation) and depuis.distance_to(cible_simulation) <= portee and Interaction.chemin_libre(espace, depuis, cible_simulation):
			exercices += 1
			_derniere = t
			_montrer_faisceau(depuis, cible_simulation)
			Sons.jouer("sfx_allumage", cible_simulation, -14.0, 1.4)
			_message("Cible de simulation touchée. Exercice : aucune charge utilisée.")
			return "exercice"
		return "aucune_cible"
	if not r.peut_etre_vise():
		_message("Hors phase.")
		return "hors_phase"
	var p := r.cible.position_reception()
	if depuis.distance_to(p) > portee:
		_message("Cible hors portée.")
		return "hors_portee" if not rate_consomme else _rate(t, depuis, depuis + dir * portee, "hors_portee")
	if not Interaction.chemin_libre(espace, depuis, p) or not Interaction.chemin_libre(espace, tete, p):
		_message("Pas de ligne libre vers la cible.")
		return "obstacle" if not rate_consomme else _rate(t, depuis, depuis + dir * minf(portee, depuis.distance_to(p)), "obstacle")
	if not r.peut_etre_frappe():
		return "refus"
	if not r.frapper(objet):
		return "refus"
	charges -= 1
	_derniere = t
	impulsions += 1
	_montrer()
	_montrer_faisceau(depuis, p)
	impulsion_acceptee.emit(r.profil.id)
	return "ok"


## Une rencontre agit-elle (cible présente) ? Hors rencontre, aucun tir n'est consommé.
func _rencontre_en_cours() -> bool:
	if not fn_cibles.is_valid():
		return false
	for r in fn_cibles.call():
		if r != null and is_instance_valid(r) and (r as Rencontre).active() and (r as Rencontre).peut_etre_vise():
			return true
	return false


## Un raté (O61) : la charge part, aucun coup ni événement de combat. Rend la raison donnée.
func _rate(t: float, a: Vector3, b: Vector3, raison := "rate") -> String:
	charges -= 1
	rates += 1
	_derniere = t
	_montrer()
	_montrer_faisceau(a, b)
	if raison == "rate":
		_message("Impulsion perdue : rien de visé. Encore %d." % charges)
	return raison


static func _vise_point(depuis: Vector3, dir: Vector3, p: Vector3) -> bool:
	var v := p - depuis
	var avance := v.dot(dir)
	return avance > 0.0 and (v - dir * avance).length() <= RAYON_VISEE


func _suivi_ok() -> bool:
	var p: Node = objet.porteur
	if p is PointPrise and (p as PointPrise).proprietaire != null:
		p = (p as PointPrise).proprietaire
	return p == null or not p.has_method("suivi_present") or bool(p.suivi_present())


## [origine, direction] : l'avant de l'outil en VR (la main qui le tient), le regard sur écran.
func _visee() -> Array:
	if fn_visee.is_valid():
		return fn_visee.call()
	var depuis := objet.global_position
	if Jeu.en_vr and objet.porteur is Node3D:
		return [depuis, -(objet.porteur as Node3D).global_transform.basis.z]
	var cam: Camera3D = labo.get_viewport().get_camera_3d() if labo.is_inside_tree() else null
	if cam != null:
		return [depuis, -cam.global_transform.basis.z]
	return [depuis, -objet.global_transform.basis.z]


## La rencontre active la mieux visée (le rayon passe à RAYON_VISEE au plus de sa cible).
func _cible_visee(depuis: Vector3, dir: Vector3) -> Rencontre:
	if not fn_cibles.is_valid():
		return null
	var meilleure: Rencontre = null
	var ecart := RAYON_VISEE
	for r in fn_cibles.call():
		if r == null or not is_instance_valid(r) or not (r as Rencontre).active():
			continue
		var p := (r as Rencontre).cible.position_reception()
		var v := p - depuis
		var avance := v.dot(dir)
		if avance <= 0.0:
			continue
		var d := (v - dir * avance).length()
		if d <= ecart:
			ecart = d
			meilleure = r
	return meilleure


func _montrer_faisceau(a: Vector3, b: Vector3) -> void:
	if Jeu.reglages.get("sans_clignotement", false):
		return
	var l := a.distance_to(b)
	if l < 0.05:
		return
	_faisceau.global_transform = Transform3D(Basis.looking_at(b - a, Vector3.UP if absf((b - a).normalized().y) < 0.99 else Vector3.RIGHT) * Basis(Vector3.RIGHT, -PI / 2), (a + b) / 2)
	_faisceau.scale = Vector3(1, l, 1)
	_faisceau.visible = true
	_fin_faisceau = Jeu.temps() + DUREE_FAISCEAU


func _process(_delta: float) -> void:
	if _faisceau != null and _faisceau.visible and Jeu.temps() >= _fin_faisceau:
		_faisceau.visible = false


func _montrer() -> void:
	if _affichage == null:
		return
	var barres := ""
	for k in charges_max:
		barres += "▮" if k < charges else "▯"
	_affichage.text = "%s  %s  %d/%d" % [id_outil, barres, charges, charges_max]


## Un message à la fois, jamais à chaque image.
func _message(texte: String) -> void:
	if Jeu.temps() - _dernier_message < 0.8 and texte == _dernier_texte:
		return
	_dernier_message = Jeu.temps()
	_dernier_texte = texte
	Jeu.dire(texte, 2.5)


func arreter_tout() -> void:
	if _faisceau != null:
		_faisceau.visible = false


## O51 garde ses charges dans l'état des pièces ; celles d'O61 sont transitoires (dossier du
## chapitre 6) : rien n'est écrit.
func etat_pieces() -> Dictionary:
	return {"charges_o51": charges} if id_outil == "O51" else {}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	if d.has("charges_o51"):
		var x = d["charges_o51"]
		if not Jeu._nombre_fini(x) or float(x) != floorf(float(x)) or int(x) < 0 or int(x) > CHARGES_MAX:
			return false
	return true


## À la reprise (toujours depuis un point sûr), l'outil repart avec toutes ses charges (trois, quatre
## pour O71) : la règle est affichée dans l'aide et sur l'outil.
func restaurer_etat() -> void:
	charges = charges_max
	_derniere = -10.0
	_montrer()
