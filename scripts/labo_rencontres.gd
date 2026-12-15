class_name RencontresLabo
extends Node
## Les rencontres du laboratoire (v41, chapitre 5) : la Rémanence R-51 et les deux séquences du
## Conservateur P-51, sur le même moteur que le sous-sol (CombatManager, Rencontre, ProfilEnnemi).
## Une seule rencontre active à la fois. Les voies sans combat de la v40 (ISOLER / STABILISER,
## motifs au pupitre) restent entières : la première résolution gagne, une seule fois, par
## EnigmesLabo.resoudre_r51 / resoudre_sequence.
##
## Phases : R-51 n'existe pour les coups (cible, approche, attaque) qu'en AVANT stable ; P-51 S1
## en AVANT, S2 en APRÈS. Pendant une transition, dans la mauvaise phase ou pendant le délai de
## grâce qui suit une phase stable (1 s pour R-51, 1,5 s pour P-51), aucune attaque, aucune
## impulsion acceptée, toute préparation s'annule.

const GRACE_R51 := 1.0
const GRACE_P51 := 1.5
## Points où la Rémanence peut apparaître (à 3 m au moins du joueur, hors refuge) ; sans point
## libre, elle attend.
const POINTS_R51 := [Vector3(35.4, 0, 11.0), Vector3(37.4, 0, 11.0), Vector3(37.4, 0, 8.8), Vector3(35.4, 0, 12.4)]
const DISTANCE_APPARITION := 3.0

var labo: Laboratoire
var enigmes: EnigmesLabo
var combat: CombatManager
var r51: Rencontre
var p51: Rencontre
var p51_sequence := -1
var r51_en_attente := false
var p51_corps: Node3D
var _stable_depuis := {"essai": -10.0, "noyau": -10.0}
var _signal_r51: MeshInstance3D
var _signal_p51: MeshInstance3D
var _texte_p51: Label3D


func _init(l: Laboratoire = null) -> void:
	labo = l
	if l != null:
		enigmes = l.enigmes
		combat = l.combat


func construire() -> void:
	enigmes.phase_essai.appliquee.connect(func(_a): _stable_depuis["essai"] = combat.temps())
	enigmes.phase_noyau.appliquee.connect(func(_a): _stable_depuis["noyau"] = combat.temps())
	# Signal de préparation de R-51 : une bande claire sur la trace (jamais le son seul).
	_signal_r51 = MeshInstance3D.new()
	_signal_r51.name = "PreparationR51"
	var bm := BoxMesh.new()
	bm.size = Vector3(0.5, 0.08, 0.32)
	_signal_r51.mesh = bm
	_signal_r51.material_override = Fab.emissif("preparation_r51", Color("#f0b860"), 1.4)
	_signal_r51.position = Vector3(0, 1.45, 0)
	_signal_r51.visible = false
	enigmes.r51.add_child(_signal_r51)
	# Le Conservateur : un repère fixe (la machine ne bouge pas), son signal et son texte.
	p51_corps = Node3D.new()
	p51_corps.name = "P51"
	p51_corps.position = EnigmesLabo.CENTRE_NOYAU
	labo.add_child(p51_corps)
	_signal_p51 = MeshInstance3D.new()
	_signal_p51.name = "PreparationP51"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.95
	cm.bottom_radius = 0.95
	cm.height = 0.06
	_signal_p51.mesh = cm
	_signal_p51.material_override = Fab.emissif("preparation_p51", Color("#f0b860"), 1.4)
	_signal_p51.position = Vector3(0, 0.33, 0)
	_signal_p51.visible = false
	p51_corps.add_child(_signal_p51)
	_texte_p51 = Fab.texte(labo, "", EnigmesLabo.CENTRE_NOYAU + Vector3(0, 2.75, -1.0), 34, 0.0011, Vector3(0, 0, 0), Color("#f0b860"))


# =========================================================================
# R-51
# =========================================================================

## La Rémanence entre en jeu (l'entrée dans la chambre, ou une reprise avant sa résolution).
func activer_r51() -> void:
	if r51 != null or not Jeu.a("s5_r51_vu") or Jeu.a("s5_r51_resolu"):
		return
	var p := point_apparition_r51(labo.position_joueur())
	if p == Vector3.INF:
		r51_en_attente = true
		return
	r51_en_attente = false
	enigmes.r51.position = p
	r51 = Rencontre.new(ProfilEnnemi.r51(), combat, enigmes.r51)
	_regler_outil(r51, "Rémanence R-51")
	r51.hauteur_cible = 1.1
	r51.fn_peut_menacer = menace_r51
	r51.fn_signal = func(oui: bool):
		_signal_r51.visible = oui
		if oui:
			Sons.jouer("sfx_gresillement", enigmes.r51.global_position + Vector3(0, 1.2, 0), -6.0, 1.4)
	r51.fn_resoudre = func(_m): enigmes.resoudre_r51("combat", true)
	add_child(r51)
	r51.regler_cible(false)


## Le point d'apparition le plus éloigné du joueur, à 3 m au moins et hors refuge ; INF s'il n'y
## en a aucun (la trace attend).
static func point_apparition_r51(j: Vector3) -> Vector3:
	var meilleur := Vector3.INF
	var d_max := DISTANCE_APPARITION
	for p in POINTS_R51:
		var d := Vector2(p.x, p.z).distance_to(Vector2(j.x, j.z))
		if d >= d_max and not Laboratoire.zone_protegee(p):
			d_max = d
			meilleur = p
	return meilleur


func menace_r51() -> bool:
	return not Jeu.a("s5_r51_resolu") and enigmes.phase_essai.stable(true) and combat.temps() - float(_stable_depuis["essai"]) >= GRACE_R51


## R-51 résolue (stabilisation ou combat) : plus aucun mouvement, attaque, son ni cible.
func r51_resolue() -> void:
	_signal_r51.visible = false
	if r51 != null and is_instance_valid(r51):
		if r51.active():
			r51.retirer()
		r51.regler_cible(false)
	r51_en_attente = false


# =========================================================================
# P-51
# =========================================================================

## La séquence en cours du Conservateur entre en jeu (une seule à la fois ; la 2 après la 1).
func activer_p51() -> void:
	if not Jeu.a("s5_p51_vu") or Jeu.a("s5_p51_s2"):
		return
	var s := enigmes.sequence_courante()
	if p51 != null and is_instance_valid(p51) and p51_sequence == s:
		return
	_retirer_p51()
	p51_sequence = s
	p51 = Rencontre.new(ProfilEnnemi.p51(s), combat, p51_corps)
	_regler_outil(p51, "Conservateur P-51 (séquence %d/2)" % (s + 1))
	p51.hauteur_cible = 1.5
	p51.fn_peut_menacer = menace_p51
	p51.fn_signal = func(oui: bool):
		_signal_p51.visible = oui
		_texte_p51.text = "PRÉPARATION — QUITTER LA PORTÉE" if oui else ""
		if oui:
			Sons.jouer("sfx_allumage", EnigmesLabo.CENTRE_NOYAU + Vector3(0, 1.5, 0), -4.0, 0.7)
	var seq := s
	p51.fn_resoudre = func(_m): enigmes.resoudre_sequence(seq, "combat", true)
	add_child(p51)
	p51.regler_cible(false)


func menace_p51() -> bool:
	if p51_sequence < 0 or Jeu.a("s5_p51_s2") or (p51_sequence == 0 and Jeu.a("s5_p51_s1")):
		return false
	var avant: bool = EnigmesLabo.SEQUENCES[p51_sequence][0]
	return enigmes.phase_noyau.stable(avant) and combat.temps() - float(_stable_depuis["noyau"]) >= GRACE_P51


## Une séquence résolue (pupitre ou combat) : la rencontre s'arrête ; la suivante n'existe qu'à
## la séquence suivante, après sa propre phase stable et son délai de grâce.
func sequence_resolue(_s: int) -> void:
	_retirer_p51()
	if not Jeu.a("s5_p51_s2"):
		activer_p51()


func _retirer_p51() -> void:
	_signal_p51.visible = false
	_texte_p51.text = ""
	if p51 != null and is_instance_valid(p51):
		if p51.active():
			p51.retirer()
		p51.regler_cible(false)
		combat.rencontres.erase(p51.profil.id)
		if p51.cible != null and is_instance_valid(p51.cible):
			p51.cible.queue_free()
		p51.queue_free()
	p51 = null
	p51_sequence = -1


# =========================================================================
# Commun
# =========================================================================

func _regler_outil(r: Rencontre, nom: String) -> void:
	r.id_outil = "O51"
	r.outil_a_distance = true
	r.fn_outil = func(): labo.stabilisateur.impulsion()
	r.texte_cible = "Impulsion du stabilisateur (gâchette)"
	r.texte_sans_outil = nom + " (le stabilisateur O51 est en préparation ; le pupitre du refuge suffit)"
	r.message_sans_outil = "Rejoins le refuge : son pupitre permet de tout résoudre sans se battre."


func cibles() -> Array:
	var r := []
	for x in [r51, p51]:
		if x != null and is_instance_valid(x):
			r.append(x)
	return r


func _process(_delta: float) -> void:
	if r51_en_attente:
		activer_r51()
	# La cible n'existe que lorsque la rencontre agit (bonne phase stable, délai de grâce passé).
	if r51 != null and is_instance_valid(r51):
		r51.regler_cible(r51.menace())
	if p51 != null and is_instance_valid(p51):
		p51.regler_cible(p51.menace())


## Reprise : les rencontres non résolues repartent de leur début (aucun coup en attente).
func restaurer_etat() -> void:
	activer_r51()
	activer_p51()


## Avant d'écrire la reprise d'une défaite : les salles des rencontres non résolues repartent en
## APRÈS (R-51 inerte ; S2 attend sa grâce), sans rien perdre d'acquis.
func preparer_reprise() -> void:
	if Jeu.a("s5_r51_vu") and not Jeu.a("s5_r51_resolu"):
		enigmes.phase_essai.demander(false, false)
	if Jeu.a("s5_p51_vu") and not Jeu.a("s5_p51_s2"):
		enigmes.phase_noyau.demander(false, false)


func arreter_tout() -> void:
	set_process(false)
	if combat != null:
		combat.arreter()
	if _signal_r51 != null:
		_signal_r51.visible = false
	if _signal_p51 != null:
		_signal_p51.visible = false
