class_name RencontresSortie
extends Node
## La rencontre du chapitre 6 (v49) : le Veilleur G-61, gardien mobile mais prévisible, sur le
## moteur commun (CombatManager, Rencontre, ProfilEnnemi). Il ne quitte jamais l'atelier.
##
## Machine d'états (dossier, 04) : DORMANT (avant l'atelier) → SIGNAL (bandeau, son, 2 s au
## moins, et seulement quand le joueur est à 3 m ou plus ; sinon il attend) → ACTIF : ronde par
## points de passage, poursuite à 3 m d'un joueur à découvert, puis ANTICIPATION / ACTION /
## RÉCUPÉRATION (Rencontre). Branche du refuge, menée par EnigmesSortie : STATION / VALIDER le
## renvoie au quai (trajet vérifié, jamais d'attaque pendant le retour), CONFIRMER ; ISOLER /
## CONFIRMER l'arrête sur place. Trois impulsions de l'émetteur O61 le neutralisent, aussi
## pendant le retour. La première résolution gagne, une seule fois (EnigmesSortie.resoudre_g61).
##
## Rien de tout cela n'est sauvegardé : à la reprise, une rencontre non résolue recommence au
## signal, le Veilleur à sa place.

const DELAI_INITIAL := 2.0
const DISTANCE_ACTIVATION := 3.0
## Distance à laquelle il quitte sa ronde pour s'approcher d'un joueur à découvert.
const DISTANCE_POURSUITE := 3.0
## Ronde (aller-retour, toujours la même) : sa place, le fond est, sa place, le côté ouest.
const RONDE := [Vector3(64.6, 0, 10.9), Vector3(64.8, 0, 9.0), Vector3(64.6, 0, 10.9), Vector3(62.4, 0, 11.1)]
const RAYON_CORPS := 0.34
const MAX_SONS := 64

var sortie: SortieService
var enigmes: EnigmesSortie
var combat: CombatManager
var g61: Rencontre
## DORMANT, SIGNAL, ACTIF, RESOLU
var etat := "DORMANT"
var ronde_i := 0
var modele: ModeleAdversaire
var sons: Array = []
## v51 (audit n°10, A10-07) : jetons des sons ponctuels réellement lancés par la rencontre et
## encore en cours (signal, moteur d'attaque). Coupés à la résolution et à l'arrêt ; un jeton
## terminé est oublié (Sons peut recycler son lecteur : on ne coupe jamais le son d'un autre).
var sons_actifs: Array[int] = []
var _signal_depuis := -10.0
var _signal: MeshInstance3D
var _texte: Label3D
var _roues := -1
var _derniere_pos := Vector3.INF
var _immobile := 1.0


func _init(s: SortieService = null) -> void:
	sortie = s
	if s != null:
		enigmes = s.enigmes
		combat = s.combat


## Les rectangles (X, Z) où le Veilleur n'entre jamais : le refuge et ses abords (60 cm), la
## porte de l'atelier, celle de la cour, le projecteur.
static func interdits_g61() -> Array[Rect2]:
	var r: Array[Rect2] = []
	r.append(SortieService.abri().grow(0.6))
	r.append(Rect2(62.1, 7.9, 1.8, 1.5))
	r.append(Rect2(64.95, 9.6, 1.2, 1.8))
	r.append(Rect2(61.7, 12.1, 1.0, 0.7).grow(0.45))
	return r


func construire() -> void:
	var z := "atelier"
	# Signal de préparation : une bande claire au-dessus de la tête et un texte (jamais le son seul).
	_signal = MeshInstance3D.new()
	_signal.name = "SignalG61"
	var bm := BoxMesh.new()
	bm.size = Vector3(0.56, 0.06, 0.4)
	_signal.mesh = bm
	_signal.material_override = Fab.emissif("signal_g61", Color("#f0b860"), 1.4)
	_signal.position = Vector3(0, 1.62, 0)
	_signal.layers = int(SortieService.COUCHES[z]) | 1
	_signal.visible = false
	enigmes.g61.add_child(_signal)
	_texte = Fab.texte(enigmes.g61, "", Vector3(0, 2.05, 0), 30, 0.001, Vector3.ZERO, Color("#f0b860"))
	_texte.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	# Le modèle original (outils/modeles/adversaires.py) ; sans lui, les volumes simples restent.
	modele = ModeleAdversaire.creer(ModeleAdversaire.G61)
	if modele != null:
		enigmes.g61.add_child(modele)
		modele.regler_couches(int(SortieService.COUCHES[z]) | 1)
		enigmes.cacher_volumes_g61()
		modele.jouer("veille")


# =========================================================================
# Activation
# =========================================================================

## Le Veilleur entre en jeu : entrée dans l'atelier (V65), ou reprise avant sa résolution.
func activer() -> void:
	if not Jeu.a("s6_g61_vu") or Jeu.a("s6_g61_resolu") or etat != "DORMANT":
		return
	etat = "SIGNAL"
	_signal_depuis = combat.temps()
	ronde_i = 0
	_creer_rencontre()
	_montrer_signal(true, "VEILLEUR ACTIF")
	_son("sfx_signal_g61", -8.0)
	if modele != null:
		modele.jouer("signal")


func _creer_rencontre() -> void:
	if g61 != null and is_instance_valid(g61):
		return
	g61 = Rencontre.new(ProfilEnnemi.g61(), combat, enigmes.g61)
	g61.id_outil = "O61"
	g61.outil_a_distance = true
	g61.fn_outil = func(): sortie.emetteur.impulsion()
	g61.texte_cible = "Impulsion de l'émetteur (gâchette)"
	g61.texte_sans_outil = "Veilleur G-61 (l'émetteur O61 est au vestiaire ; le pupitre du refuge suffit)"
	g61.message_sans_outil = "Rejoins le refuge : son pupitre permet de tout résoudre sans se battre."
	g61.hauteur_cible = 1.1
	g61.rayon_corps = RAYON_CORPS
	g61.exclure = enigmes.rids_g61()
	g61.fn_peut_menacer = menace
	g61.fn_frappable = frappable
	g61.fn_destination = destination
	g61.fn_signal = func(oui: bool):
		_montrer_signal(oui, "SIGNAL — S'ÉLOIGNER OU REJOINDRE LE REFUGE" if oui else "")
		if oui:
			_son("sfx_signal_g61", -4.0, 1.15)
	g61.fn_resoudre = func(_m): enigmes.resoudre_g61("combat", "neutralise", true)
	g61.etat_change.connect(_animer_etat)
	g61.attaque_lancee.connect(_animer_attaque)
	g61.touchee.connect(_animer_touche)
	add_child(g61)
	g61.regler_cible(false)


## Le Veilleur peut-il menacer : actif, en ronde (pas en retour au quai), non résolu.
func menace() -> bool:
	return etat == "ACTIF" and not Jeu.a("s6_g61_resolu") and enigmes.etat_g61 == "veille"


## Pendant le retour au quai, il ne menace plus mais reste une cible (dossier : les impulsions
## peuvent encore résoudre, sans double résolution).
func frappable() -> bool:
	return etat == "ACTIF" and not Jeu.a("s6_g61_resolu") and enigmes.etat_g61 in ["retour", "quai"]


## Où aller : vers un joueur à découvert à moins de 3 m, sinon le point suivant de la ronde.
func destination(j: Vector3) -> Vector3:
	var c := enigmes.g61.position
	var expose: bool = CombatManager.attaques_permises() and SortieService.nom_zone(j) == "atelier" and not SortieService.zone_protegee(j)
	if expose and Vector2(j.x - c.x, j.z - c.z).length() <= DISTANCE_POURSUITE:
		return g61.point_permis(j)
	var p: Vector3 = RONDE[ronde_i]
	if Vector2(p.x - c.x, p.z - c.z).length() < 0.05:
		ronde_i = (ronde_i + 1) % RONDE.size()
		p = RONDE[ronde_i]
	return Vector3(p.x, c.y, p.z)


## Le joueur est-il assez loin pour que le Veilleur s'active (ou à l'abri) ?
func joueur_assez_loin() -> bool:
	var j := sortie.position_joueur()
	var c := enigmes.g61.position
	return Vector2(j.x - c.x, j.z - c.z).length() >= DISTANCE_ACTIVATION or SortieService.zone_sure(j)


# =========================================================================
# Résolution, arrêt
# =========================================================================

## Résolu (maintenance ou combat) : plus aucun mouvement, attaque, signal ni cible.
func g61_resolu(methode: String) -> void:
	etat = "RESOLU"
	_montrer_signal(false, "")
	couper_sons()
	if g61 != null and is_instance_valid(g61):
		if g61.active():
			g61.retirer()
		g61.regler_cible(false)
	_couper_roues()
	if modele != null:
		modele.jouer("neutralise" if methode == "combat" else "arret")


func arreter_tout() -> void:
	set_process(false)
	_montrer_signal(false, "")
	couper_sons()
	_couper_roues()
	if g61 != null and is_instance_valid(g61):
		g61.arreter()
	if modele != null:
		modele.regler_vitesse(0.0)


## Reprise : une rencontre non résolue repart du signal, le Veilleur à sa place (EnigmesSortie l'y a
## déjà remis) ; résolue, il reste immobile.
func restaurer_etat() -> void:
	if Jeu.a("s6_g61_resolu"):
		etat = "RESOLU"
		if modele != null:
			modele.poser_fin("neutralise" if enigmes.methodes.get("g61", "") == "combat" else "arret")
		return
	etat = "DORMANT"
	activer()


func cibles() -> Array:
	return [g61] if g61 != null and is_instance_valid(g61) else []


# =========================================================================
# Chaque image
# =========================================================================

func _process(delta: float) -> void:
	if etat == "SIGNAL" and combat.peut_agir() and combat.temps() - _signal_depuis >= DELAI_INITIAL and joueur_assez_loin():
		etat = "ACTIF"
		_montrer_signal(false, "")
		if modele != null:
			modele.jouer("veille")
	if g61 != null and is_instance_valid(g61):
		g61.regler_cible(g61.active() and g61.peut_etre_vise())
	_presenter(delta)


## Animation de roulage et son des roues tant qu'il se déplace ; tout se fige quand le monde
## s'arrête (menu, pause, lecture).
func _presenter(delta: float) -> void:
	var p := enigmes.g61.position
	if _derniere_pos != Vector3.INF and p.distance_to(_derniere_pos) > 0.0005:
		_immobile = 0.0
	else:
		_immobile += delta
	_derniere_pos = p
	# Le trajet avance aux images physiques : immobile seulement après 0,3 s sans un pas.
	var bouge := _immobile < 0.3
	var actif := combat.monde_actif()
	if modele != null:
		modele.regler_vitesse(1.0 if actif else 0.0)
		if bouge and modele.fond in ["veille", ""] and etat != "RESOLU" and g61 != null and g61.etat == "APPROCHE":
			modele.jouer("retour" if enigmes.etat_g61 == "retour" else "deplacement")
		elif not bouge and modele.courante in ["deplacement", "retour"]:
			modele.jouer("veille")
	if bouge and actif and etat != "RESOLU":
		if _roues < 0 or not Sons.en_cours(_roues):
			_roues = _son("sfx_roues_g61", -14.0)
	elif not bouge or not actif:
		_couper_roues()


func _couper_roues() -> void:
	if _roues >= 0:
		Sons.arreter(_roues)
		_roues = -1


func _montrer_signal(oui: bool, texte: String) -> void:
	if _signal != null:
		_signal.visible = oui and not (Jeu.reglages.get("sans_clignotement", false) and texte == "")
	if _texte != null:
		_texte.text = texte if oui else ""


func _animer_etat(e: String) -> void:
	if modele == null:
		return
	if e == "ANTICIPATION":
		modele.jouer("anticipation", CombatManager.anticipation_pour(g61.profil))
	elif e == "APPROCHE":
		modele.fond = "veille"
		if modele.courante == "anticipation":
			modele.jouer("recuperation")
	elif e == "RECUPERATION":
		modele.fond = "veille"
		if modele.courante == "anticipation":
			modele.jouer("recuperation")


func _animer_attaque() -> void:
	_son("sfx_moteur_g41", -4.0, 1.3)
	if modele != null:
		modele.fond = "veille"
		modele.jouer("attaque", -1.0, "recuperation")


func _animer_touche(_point: Vector3, restantes: int) -> void:
	if modele != null and restantes > 0:
		modele.jouer("impact")


func _son(nom: String, volume: float, hauteur := 1.0) -> int:
	sons.append(nom)
	while sons.size() > MAX_SONS:
		sons.pop_front()
	var j := Sons.jouer(nom, enigmes.g61.global_position + Vector3(0, 1.0, 0), volume, hauteur)
	_oublier_sons_finis()
	if j >= 0 and nom != "sfx_roues_g61":
		sons_actifs.append(j)
	return j


## Les sons de la rencontre encore en cours, coupés (v51, A10-07).
func couper_sons() -> void:
	_couper_roues()
	for j in sons_actifs:
		if Sons.en_cours(j):
			Sons.arreter(j)
	sons_actifs.clear()


func _oublier_sons_finis() -> void:
	var garder: Array[int] = []
	for j in sons_actifs:
		if Sons.en_cours(j):
			garder.append(j)
	sons_actifs = garder
