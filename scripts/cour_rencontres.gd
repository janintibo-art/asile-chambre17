class_name RencontresCour
extends Node
## Les deux rencontres du jardin de surveillance (v54, chapitre 7) sur le moteur commun
## (CombatManager, Rencontre, ProfilEnnemi, ModeleAdversaire) : la Souche D-71 (boucle nord) et
## l'Entretien G-71 (boucle sud). Elles ne quittent jamais le jardin et n'entrent jamais au refuge.
##
## Orchestrateur (dossier, 04) : pour chaque rencontre DORMANT → SIGNAL → ACTIF → RÉSOLU.
## - Seule l'entrée physique du corps dans le jardin ou son refuge, après E53, déclenche le signal :
##   D-71 après 2 s, G-71 3 s plus tard ; jamais si le corps est à moins de 3 m du gardien hors du
##   refuge (le signal attend). Contour fixe au sol et « ANOMALIE — S'ÉLOIGNER » pour D-71, bandeau
##   et « ENTRETIEN — S'ÉLOIGNER » pour G-71 (EnigmesCour) ; jamais le son seul.
## - SIGNAL → ACTIF : 2 s au moins, corps à 3 m ou à l'abri ; G-71 au moins 3 s après D-71.
## - Au plus deux adversaires animés. Un seul coup préparé à la fois (jeton global de menace, rendu
##   à l'attaque, à l'annulation, à la résolution, à la pause). Le jeton ne bloque jamais le pupitre.
## - Assisté : G-71 reste dans sa ronde tant que D-71 menace. Exploration : les deux suivent leur
##   ronde lentement, sans poursuite ni coup ; arrêt si le passage est encombré (audit A10-03 : la
##   ronde ne dépend pas de la poursuite, et un point de ronde bloqué 2 s est sauté).
## - Ronde par points de passage ; approche du joueur seulement dans le jardin, hors refuge, à 4 m
##   au plus et avec une ligne libre. Chemin en cache, recalculé 4 fois par seconde au plus, avec un
##   budget de calculs partagé entre les deux adversaires.
## - Résolution : toujours EnigmesCour.resoudre (premier appel valide gagne, une seule fois).
##
## Rien n'est sauvegardé ici : à la reprise, une rencontre non résolue recommence au signal, le
## gardien à sa place ; une rencontre résolue reste immobile dans sa pose finale.

const ENCS := ["d71", "g71"]
const NOMS := {"d71": "D-71", "g71": "G-71"}
## Zones de chaque adversaire (X, Z) : le jardin à 50 cm de ses clôtures, boucle nord ou sud (elles
## se chevauchent d'un mètre : leurs corps se contrôlent l'un l'autre).
const ZONE_D71 := Rect2(110.6, 4.6, 14.8, 10.4)
const ZONE_G71 := Rect2(110.6, 14.0, 14.8, 10.4)
## Rondes du dossier (points de passage, pas de mouvement forcé).
const RONDES := {
	"d71": [Vector3(116, 0, 8), Vector3(120, 0, 8), Vector3(124, 0, 8), Vector3(120, 0, 10.5)],
	"g71": [Vector3(116, 0, 21), Vector3(121, 0, 21), Vector3(124, 0, 22.5), Vector3(121, 0, 23)],
}
const DELAI_INITIAL := 2.0
const DISTANCE_ACTIVATION := 3.0
const DELAI_D71 := 2.0
const DELAI_G71 := 3.0
## G-71 devient actif au plus tôt 3 s après D-71.
const DECALAGE_G71 := 3.0
## Distance à laquelle un adversaire quitte sa ronde vers un joueur à découvert.
const DISTANCE_POURSUITE := 4.0
## Recalcul du chemin : 4 fois par seconde au plus par adversaire, 8 calculs par seconde à deux.
const RECALCUL := 0.25
const BUDGET_CHEMINS := 8
## Rayons des corps (balayage de chaque pas) et hauteur visée par l'émetteur.
const RAYONS := {"d71": 0.4, "g71": 0.45}
const HAUTEURS_CIBLE := {"d71": 1.1, "g71": 0.8}
## Point de ronde bloqué plus longtemps : le suivant.
const ATTENTE_RONDE := 2.0
## Exploration : ronde lente.
const FACTEUR_EXPLORATION := 0.5
const MAX_SONS := 64

var cour: CourSilence
var enigmes: EnigmesCour
var combat: CombatManager
var rencontres: Dictionary = {}
var etats := {"d71": "DORMANT", "g71": "DORMANT"}
var modeles: Dictionary = {}
var ronde_i := {"d71": 0, "g71": 0}
## Rencontre qui tient le jeton de menace ("" : libre).
var jeton := ""
## Diagnostic (tests, mesures) : jetons accordés, refusés, plus grand nombre de préparations
## simultanées observé, calculs de chemin refusés faute de budget.
var jetons_pris := 0
var jetons_refuses := 0
var anticipations_max := 0
var budget_refuse := 0
var sons: Array = []
var sons_actifs: Array[int] = []
var _presence := 0.0
var _t_g71 := 0.0
var _signal_depuis := {"d71": -10.0, "g71": -10.0}
var _actif_depuis := {"d71": -INF, "g71": -INF}
var _bloque := {"d71": 0.0, "g71": 0.0}
## Le gardien suit-il sa ronde (pas de poursuite) ? Un point de ronde où il n'avance plus est sauté.
var _en_ronde := {"d71": true, "g71": true}
var _meilleure := {"d71": INF, "g71": INF}
## Rencontre déjà signalée dans une partie relue : son signal rejoue le son (sinon EnigmesCour l'a fait).
var _deja_vu := {"d71": false, "g71": false}
var _budget := BUDGET_CHEMINS
var _budget_t := 0.0
var _contour: MeshInstance3D
var _bande: MeshInstance3D
var _roues := -1
var _dernieres_pos := {"d71": Vector3.INF, "g71": Vector3.INF}
var _immobile := {"d71": 1.0, "g71": 1.0}


func _init(c: CourSilence = null) -> void:
	cour = c
	if c != null:
		enigmes = c.enigmes
		combat = c.combat


## Rectangles (X, Z) où aucun adversaire n'entre : le refuge et 60 cm autour, les décors du jardin
## (volumes pour toute la capsule), le tronc de l'arbre, la grille de l'approche.
static func interdits_jardin() -> Array[Rect2]:
	var r: Array[Rect2] = []
	r.append(CourSilence.REFUGE.grow(0.6))
	r.append((CourSilence.OBSTACLES["massif"] as Rect2).grow(0.5))
	r.append((CourSilence.OBSTACLES["haie"] as Rect2).grow(0.5))
	r.append(Rect2(122.9, 5.9, 1.2, 1.2))
	r.append(Rect2(124.9, 12.9, 1.2, 3.2))
	return r


func construire() -> void:
	# D-71 : contour fixe au sol (non clignotant), visible au signal et quand il prépare un coup.
	_contour = MeshInstance3D.new()
	_contour.name = "ContourD71"
	var tm := TorusMesh.new()
	tm.inner_radius = 0.62
	tm.outer_radius = 0.7
	tm.rings = 32
	tm.ring_segments = 6
	_contour.mesh = tm
	_contour.scale = Vector3(1, 0.15, 1)
	_contour.position = Vector3(0, 0.02, 0)
	_contour.material_override = Fab.emissif("contour_d71", Color("#e8e2c8"), 1.2)
	_contour.visible = false
	enigmes.d71.add_child(_contour)
	# G-71 : bandeau lumineux sur la tête.
	_bande = MeshInstance3D.new()
	_bande.name = "BandeG71"
	var bm := BoxMesh.new()
	bm.size = Vector3(0.36, 0.05, 0.24)
	_bande.mesh = bm
	_bande.material_override = Fab.emissif("bande_g71", Color("#f0b860"), 1.4)
	_bande.position = Vector3(0, 1.2, 0.08)
	_bande.visible = false
	enigmes.g71.add_child(_bande)
	for enc in ENCS:
		var m := ModeleAdversaire.creer(ModeleAdversaire.D71 if enc == "d71" else ModeleAdversaire.G71)
		if m != null:
			_noeud(enc).add_child(m)
			enigmes.cacher_volumes(enc)
			m.jouer("attente" if enc == "d71" else "veille")
			modeles[enc] = m
	if not modeles.has("g71"):
		_bande.position = Vector3(0, 1.52, -0.2)


func _noeud(enc: String) -> Node3D:
	return enigmes.d71 if enc == "d71" else enigmes.g71


# =========================================================================
# Signal, activation
# =========================================================================

func _creer(enc: String) -> Rencontre:
	if rencontres.has(enc) and is_instance_valid(rencontres[enc]):
		return rencontres[enc]
	var r := Rencontre.new(ProfilEnnemi.d71() if enc == "d71" else ProfilEnnemi.g71(), combat, _noeud(enc))
	r.id_outil = "O71"
	r.outil_a_distance = true
	r.fn_outil = func(): cour.emetteur.impulsion()
	r.texte_cible = "Impulsion de l'émetteur (gâchette)"
	r.texte_sans_outil = "%s (l'émetteur O71 de la maintenance est facultatif ; le pupitre du refuge suffit)" % NOMS[enc]
	r.message_sans_outil = "Rejoins le refuge : son pupitre permet de tout résoudre sans se battre."
	r.hauteur_cible = HAUTEURS_CIBLE[enc]
	r.rayon_corps = RAYONS[enc]
	r.exclure = enigmes.rids_gardien(enc)
	r.recalcul_min = RECALCUL
	r.fn_budget = _prendre_budget
	r.fn_peut_menacer = func() -> bool: return menace(enc)
	r.fn_frappable = func() -> bool: return frappable(enc)
	r.fn_destination = func(j: Vector3) -> Vector3: return destination(enc, j)
	r.fn_peut_anticiper = func() -> bool: return peut_anticiper(enc)
	r.fn_signal = func(oui: bool): _montrer_signal(enc, oui)
	r.fn_resoudre = func(_m): enigmes.resoudre(enc, "combat", "neutralise" if enc == "g71" else "", true)
	r.etat_change.connect(func(e: String): _etat_change(enc, e))
	r.attaque_lancee.connect(func(): _animer_attaque(enc))
	r.touchee.connect(func(_p: Vector3, restantes: int): _animer_touche(enc, restantes))
	r.name = "Rencontre_" + enc
	add_child(r)
	r.regler_cible(false)
	rencontres[enc] = r
	return r


## La rencontre entre en jeu (corps dans le jardin ou au refuge, délais respectés).
func signaler(enc: String) -> void:
	if etats[enc] != "DORMANT" or Jeu.a("s7_%s_resolu" % enc) or not Jeu.a("s7_%s_vu" % enc):
		return
	etats[enc] = "SIGNAL"
	_signal_depuis[enc] = combat.temps()
	ronde_i[enc] = 0
	_creer(enc)
	_montrer_signal(enc, true)
	if modeles.has(enc):
		(modeles[enc] as ModeleAdversaire).jouer("signal")
	if _deja_vu[enc]:
		_son(enc, "sfx_signal_g61" if enc == "g71" else "sfx_souffle_d41", -10.0)
		Jeu.afficher_sous_titre("%s : %s" % [NOMS[enc], EnigmesCour.TEXTE_V75 if enc == "g71" else EnigmesCour.TEXTE_V74], 5.0)


## Le corps est-il dans le jardin ou au refuge ?
func _corps_au_jardin() -> Array:
	var c := cour.corps_joueur()
	if c == null:
		return [false, false, Vector3.ZERO]
	var p := Vector3(c.global_position.x, 0, c.global_position.z)
	var abrite := CourSilence.zone_protegee(p)
	return [abrite or CourSilence.nom_zone(p) == "jardin", abrite, p]


func _suivre_entree(delta: float) -> void:
	if not Jeu.a("s7_courant"):
		return
	var e := _corps_au_jardin()
	if not e[0]:
		# Hors du jardin et du refuge : la prochaine entrée recommence le délai.
		_presence = 0.0
		return
	var abrite: bool = e[1]
	var p: Vector3 = e[2]
	_presence += delta
	if etats["d71"] == "DORMANT" and Jeu.a("s7_d71_vu") and not Jeu.a("s7_d71_resolu"):
		if _presence >= DELAI_D71 and (abrite or p.distance_to(enigmes.d71.position) >= EnigmesCour.DISTANCE_SIGNAL):
			signaler("d71")
	if etats["g71"] == "DORMANT" and Jeu.a("s7_g71_vu") and not Jeu.a("s7_g71_resolu"):
		if etats["d71"] != "DORMANT" or Jeu.a("s7_d71_resolu"):
			_t_g71 += delta
		if _t_g71 >= DELAI_G71 and (abrite or p.distance_to(enigmes.g71.position) >= EnigmesCour.DISTANCE_SIGNAL):
			signaler("g71")


func joueur_assez_loin(enc: String) -> bool:
	var j := cour.position_joueur()
	var c := _noeud(enc).position
	return Vector2(j.x - c.x, j.z - c.z).length() >= DISTANCE_ACTIVATION or CourSilence.zone_sure(j)


func _activer_si_pret(enc: String) -> void:
	if etats[enc] != "SIGNAL" or not combat.peut_agir():
		return
	var t := combat.temps()
	if t - _signal_depuis[enc] < DELAI_INITIAL or not joueur_assez_loin(enc):
		return
	if enc == "g71" and etats["d71"] != "RESOLU" and not Jeu.a("s7_d71_resolu"):
		if etats["d71"] != "ACTIF" or t - _actif_depuis["d71"] < DECALAGE_G71:
			return
	etats[enc] = "ACTIF"
	_actif_depuis[enc] = t
	_montrer_signal(enc, false)
	if modeles.has(enc):
		(modeles[enc] as ModeleAdversaire).jouer("attente" if enc == "d71" else "veille")


# =========================================================================
# Règles appelées par Rencontre
# =========================================================================

## Actif, non résolu ; G-71 seulement dans sa ronde (pas pendant le retour au quai ni à quai).
func menace(enc: String) -> bool:
	if etats[enc] != "ACTIF" or Jeu.a("s7_%s_resolu" % enc):
		return false
	return enc == "d71" or enigmes.etat_g71 == "veille"


## Pendant le retour au quai (ou à quai), G-71 ne menace plus mais reste une cible.
func frappable(enc: String) -> bool:
	return enc == "g71" and etats[enc] == "ACTIF" and not Jeu.a("s7_g71_resolu") and enigmes.etat_g71 in ["retour", "quai"]


func d71_menace() -> bool:
	return menace("d71")


## Où aller : vers un joueur à découvert dans le jardin, à 4 m au plus, ligne libre ; sinon la ronde.
## Assisté : G-71 reste dans sa ronde tant que D-71 menace.
func destination(enc: String, j: Vector3) -> Vector3:
	var n := _noeud(enc)
	var c := n.position
	var r: Rencontre = rencontres.get(enc)
	var attend := enc == "g71" and CombatManager.difficulte() == "assiste" and d71_menace()
	if not attend and r != null and poursuite_possible(c, j):
		_en_ronde[enc] = false
		return r.point_permis(j)
	_en_ronde[enc] = true
	var ronde: Array = RONDES[enc]
	var p: Vector3 = ronde[ronde_i[enc]]
	if Vector2(p.x - c.x, p.z - c.z).length() < 0.05 or _bloque[enc] >= ATTENTE_RONDE:
		ronde_i[enc] = (ronde_i[enc] + 1) % ronde.size()
		_bloque[enc] = 0.0
		_meilleure[enc] = INF
		p = ronde[ronde_i[enc]]
	return Vector3(p.x, c.y, p.z)


func poursuite_possible(c: Vector3, j: Vector3) -> bool:
	if not CombatManager.attaques_permises() or CourSilence.nom_zone(j) != "jardin" or CourSilence.zone_sure(j):
		return false
	if Vector2(j.x - c.x, j.z - c.z).length() > DISTANCE_POURSUITE:
		return false
	if not cour.is_inside_tree():
		return true
	return Interaction.chemin_libre(cour.get_world_3d().direct_space_state, c + Vector3(0, 1.0, 0), j + Vector3(0, 1.0, 0))


## Jeton global de menace : une seule préparation de coup à la fois. Assisté : G-71 n'en prépare
## pas tant que D-71 menace.
func peut_anticiper(enc: String) -> bool:
	if jeton != "" and jeton != enc:
		var r: Rencontre = rencontres.get(jeton)
		if r != null and is_instance_valid(r) and r.etat == "ANTICIPATION":
			jetons_refuses += 1
			return false
		jeton = ""
	if enc == "g71" and CombatManager.difficulte() == "assiste" and d71_menace():
		jetons_refuses += 1
		return false
	jeton = enc
	jetons_pris += 1
	return true


func _prendre_budget() -> bool:
	if _budget <= 0:
		budget_refuse += 1
		return false
	_budget -= 1
	return true


func _etat_change(enc: String, e: String) -> void:
	if e != "ANTICIPATION" and jeton == enc:
		jeton = ""
	var n := 0
	for k in rencontres:
		var r: Rencontre = rencontres[k]
		if is_instance_valid(r) and r.etat == "ANTICIPATION":
			n += 1
	anticipations_max = maxi(anticipations_max, n)
	_animer_etat(enc, e)


# =========================================================================
# Résolution, arrêt, reprise
# =========================================================================

## Résolu (pupitre ou combat) : plus aucun mouvement, coup, signal ni cible ; le jeton est rendu.
func resolu(enc: String, methode: String) -> void:
	etats[enc] = "RESOLU"
	if jeton == enc:
		jeton = ""
	_montrer_signal(enc, false)
	var r: Rencontre = rencontres.get(enc)
	if r != null and is_instance_valid(r):
		if r.active():
			r.retirer()
		else:
			r.arreter()
		r.regler_cible(false)
	if enc == "g71":
		_couper_roues()
	if modeles.has(enc):
		(modeles[enc] as ModeleAdversaire).jouer(_pose_finale(enc, methode))


static func _pose_finale(enc: String, methode: String) -> String:
	if methode == "combat":
		return "neutralise"
	return "calme" if enc == "d71" else "arret"


func arreter_tout() -> void:
	set_physics_process(false)
	jeton = ""
	couper_sons()
	for enc in ENCS:
		_montrer_signal(enc, false)
	for r in rencontres.values():
		if is_instance_valid(r):
			(r as Rencontre).arreter()
	for m in modeles.values():
		(m as ModeleAdversaire).regler_vitesse(0.0)


## Reprise (aucun son ni animation rejouée) : une rencontre non résolue repart en sommeil et
## recommence au signal à la prochaine entrée dans le jardin ; résolue, le gardien garde sa pose.
func restaurer_etat() -> void:
	jeton = ""
	couper_sons()
	_presence = 0.0
	_t_g71 = 0.0
	for enc in ENCS:
		var r: Rencontre = rencontres.get(enc)
		if r != null and is_instance_valid(r):
			combat.rencontres.erase(r.profil.id)
			r.arreter()
			r.queue_free()
		rencontres.erase(enc)
		_montrer_signal(enc, false)
		_bloque[enc] = 0.0
		_meilleure[enc] = INF
		ronde_i[enc] = 0
		_deja_vu[enc] = Jeu.a("s7_%s_vu" % enc)
		if Jeu.a("s7_%s_resolu" % enc):
			etats[enc] = "RESOLU"
			if modeles.has(enc):
				(modeles[enc] as ModeleAdversaire).poser_fin(_pose_finale(enc, str(enigmes.methodes.get(enc, ""))))
		else:
			etats[enc] = "DORMANT"
			if modeles.has(enc):
				(modeles[enc] as ModeleAdversaire).jouer("attente" if enc == "d71" else "veille")
	set_physics_process(true)


func cibles() -> Array:
	var r := []
	for enc in ENCS:
		if rencontres.has(enc) and is_instance_valid(rencontres[enc]):
			r.append(rencontres[enc])
	return r


func nombre_animes() -> int:
	var n := 0
	for enc in ENCS:
		if etats[enc] == "ACTIF":
			n += 1
	return n


# =========================================================================
# Chaque image physique
# =========================================================================

func _physics_process(delta: float) -> void:
	if cour.chapitre_fini:
		return
	_budget_t += delta
	if _budget_t >= 1.0:
		_budget_t = 0.0
		_budget = BUDGET_CHEMINS
	var actif := combat.monde_actif()
	if actif:
		_suivre_entree(delta)
		for enc in ENCS:
			_activer_si_pret(enc)
	var lent := not CombatManager.attaques_permises()
	for enc in ENCS:
		var r: Rencontre = rencontres.get(enc)
		if r == null or not is_instance_valid(r):
			continue
		r.facteur_vitesse = FACTEUR_EXPLORATION if lent else 1.0
		r.regler_cible(r.active() and r.peut_etre_vise())
		# Ronde bloquée (audit A10-03) : sans se rapprocher de 5 cm de son point pendant 2 s, le
		# point suivant (jamais de traversée ni de téléportation).
		if menace(enc) and actif and _en_ronde[enc]:
			var p := _noeud(enc).position
			var vise: Vector3 = (RONDES[enc] as Array)[ronde_i[enc]]
			var d := Vector2(vise.x - p.x, vise.z - p.z).length()
			if d < _meilleure[enc] - 0.05:
				_meilleure[enc] = d
				_bloque[enc] = 0.0
			else:
				_bloque[enc] += delta
		elif not _en_ronde[enc]:
			_bloque[enc] = 0.0
			_meilleure[enc] = INF
	_presenter(delta, actif)


## Animations de déplacement et roues de G-71 tant qu'ils avancent ; tout se fige quand le monde
## s'arrête (menu, pause, lecture, défaite).
func _presenter(delta: float, actif: bool) -> void:
	for enc in ENCS:
		var p := _noeud(enc).position
		if _dernieres_pos[enc] != Vector3.INF and p.distance_to(_dernieres_pos[enc]) > 0.0005:
			_immobile[enc] = 0.0
		else:
			_immobile[enc] += delta
		_dernieres_pos[enc] = p
		var bouge: bool = _immobile[enc] < 0.3
		if modeles.has(enc):
			var m: ModeleAdversaire = modeles[enc]
			m.regler_vitesse(1.0 if actif else 0.0)
			var repos := "attente" if enc == "d71" else "veille"
			if bouge and etats[enc] != "RESOLU" and m.fond in [repos, ""]:
				m.jouer("retour" if enc == "g71" and enigmes.etat_g71 == "retour" else "deplacement")
			elif not bouge and m.courante in ["deplacement", "retour"]:
				m.jouer(repos)
		if enc == "g71":
			if bouge and actif and not Jeu.a("s7_g71_resolu"):
				if _roues < 0 or not Sons.en_cours(_roues):
					_roues = _son("g71", "sfx_roues_g61", -14.0)
			else:
				_couper_roues()


func _montrer_signal(enc: String, oui: bool) -> void:
	var v := oui and not Jeu.a("s7_%s_resolu" % enc)
	if enc == "d71" and _contour != null:
		_contour.visible = v
	elif enc == "g71" and _bande != null:
		_bande.visible = v


func _animer_etat(enc: String, e: String) -> void:
	if not modeles.has(enc):
		return
	var m: ModeleAdversaire = modeles[enc]
	var repos := "attente" if enc == "d71" else "veille"
	if e == "ANTICIPATION":
		var r: Rencontre = rencontres[enc]
		m.jouer("anticipation", CombatManager.anticipation_pour(r.profil))
	elif e in ["APPROCHE", "RECUPERATION"]:
		m.fond = repos
		if m.courante == "anticipation":
			m.jouer("recuperation")


func _animer_attaque(enc: String) -> void:
	_son(enc, "sfx_moteur_g41" if enc == "g71" else "sfx_souffle_d41", -4.0, 1.3 if enc == "g71" else 0.8)
	if modeles.has(enc):
		var m: ModeleAdversaire = modeles[enc]
		m.fond = "attente" if enc == "d71" else "veille"
		m.jouer("attaque", -1.0, "recuperation")


func _animer_touche(enc: String, restantes: int) -> void:
	if modeles.has(enc) and restantes > 0:
		(modeles[enc] as ModeleAdversaire).jouer("impact")


func _son(enc: String, nom: String, volume: float, hauteur := 1.0) -> int:
	sons.append(nom)
	while sons.size() > MAX_SONS:
		sons.pop_front()
	if not cour.is_inside_tree():
		return -1
	var j := Sons.jouer(nom, _noeud(enc).global_position + Vector3(0, 1.0, 0), volume, hauteur)
	_oublier_sons_finis()
	if j >= 0 and nom != "sfx_roues_g61":
		sons_actifs.append(j)
	return j


func _couper_roues() -> void:
	if _roues >= 0:
		Sons.arreter(_roues)
		_roues = -1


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
