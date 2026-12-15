class_name EnigmesSousSol
extends Node3D
## Les énigmes du sous-sol (v32), E25 à E32 :
##   E25  entrée : la clé K41 dans le tiroir de service ; la serrure de la maintenance la garde ;
##   E26  maintenance (facultatif) : l'outil fictif O41 sur le banc, le mannequin ou « passer » ;
##   E27  le module losange M41 (maintenance) et le module cercle M42 (réserve) dans le pupitre
##        de la salle des pompes, puis MARCHE : le courant du secteur revient ;
##   E28  chaufferie : les trois roues sur LOSANGE, CERCLE, TRIANGLE, puis VALIDER : la barrière
##        du confinement s'ouvre ;
##   E29  la présence D41 apparaît quand on passe la barrière ; on la calme depuis le refuge
##        (fermer l'écran, puis CALMER) ;
##   E30  confinement : le boîtier de contrôle s'ouvre, l'autorisation A41 et le journal N43 ;
##   E31  monte-charge : le Gardien G41 s'éveille quand on y entre avec A41 ; on le contourne au
##        pupitre du renfoncement protégé (HEXAGONE puis ÉTOILE) ;
##   E32  A41 au lecteur du sas : la porte s'ouvre ; franchir le sas termine le chapitre
##        (dans sous_sol.gd).
## v34 : chaque rencontre devient une Rencontre (rencontre.gd) du combat fictif (combat.gd) ; elle
## se résout toujours sans se battre (CALMER, contournement) ou au bâton. Rien ne se perd : un module posé se
## reprend tant que MARCHE n'a pas réussi ; la clé ne sert qu'une fois ; A41 n'est jamais consommée.

const TITRE_N42 := "Plaque du pupitre de simulation"
const TEXTE_N42 := "« Validation secteur : LOSANGE — CERCLE — TRIANGLE. N'utiliser que le pupitre de simulation. »"
const TITRE_N43 := "Journal du boîtier de confinement"
const TEXTE_N43 := "« 03:17. Le sujet D-41 n'est pas un patient enregistré. Corps expérimental, mémoire de référence partielle. Autorisation L-04 transférée dans le boîtier de contrôle. »"
const TITRE_N44 := "Plaque du pupitre de contournement"
const TEXTE_N44 := "« Contournement du Gardien : HEXAGONE puis ÉTOILE. Le pupitre est dans la zone protégée. »"
const TITRE_N45 := "Note de sortie"
const TEXTE_N45 := "« J'ai demandé l'arrêt de la procédure. On m'a répondu que la mémoire d'un seul homme ne devait pas compromettre l'avenir du programme. »"
const V42 := "Haut-parleur : « Alimentation de secteur rétablie. Le confinement attend une autorisation de service. »"
const V43 := "Haut-parleur : « Présence expérimentale détectée. Refuge de contrôle disponible. Ne bloquez pas son accès. »"
const V44 := "Gardien : « Déplacement non autorisé. Présentez le formulaire de circulation… formulaire indisponible. »"
const V45 := "Haut-parleur : « Autorisation L-04 reconnue. Originaux transférés au laboratoire. Accès au Protocole 17. »"

## Les trois symboles des roues de la chaufferie, et la combinaison de la plaque.
const SYMBOLES := ["LOSANGE", "CERCLE", "TRIANGLE"]
const COMBINAISON := [0, 1, 2]
## Position des roues au début : jamais la bonne.
const ROUES_DEPART := [2, 2, 1]
## Les deux logements du pupitre des pompes : forme et module attendu.
const LOGEMENTS := [["LOSANGE", "M41"], ["CERCLE", "M42"]]
## Les commandes du pupitre de contournement, et la suite à faire.
const COMMANDES := [["CERCLE", Color("#a2322a")], ["HEXAGONE", Color("#3f6f9a")], ["ÉTOILE", Color("#c9a63a")], ["CARRÉ", Color("#4c8a5a")]]
const SUITE_BYPASS := ["HEXAGONE", "ÉTOILE"]
## Manières de résoudre une rencontre (sauvegardées dans « methodes »), par rencontre (v33).
const METHODES := ["calmer", "contournement", "combat"]
const METHODES_PAR := {"d41": ["calmer", "combat"], "g41": ["contournement", "combat"]}
## Ouverture du tiroir (m) et du boîtier (degrés) à partir de laquelle on peut y prendre l'objet.
const OUVERTURE_TIROIR := 0.34
const DEGAGE_TIROIR := 0.28
const ANGLE_BOITIER := -100.0
const DEGAGE_BOITIER := -70.0
## Délai entre le signal de la présence (grésillement, V43) et son apparition ; délai d'accueil
## du Gardien après son éveil, pendant lequel il ne menace rien (prérequis du combat, v34).
const DELAI_D41 := 1.5
const DELAI_G41 := 2.0
## Positions d'apparition possibles de la présence, dans le confinement, hors refuge. La première
## à plus de DISTANCE_D41 du joueur est prise ; sinon elle attend.
const POSITIONS_D41 := [Vector3(17.3, 0, 1.1), Vector3(16.8, 0, 3.3), Vector3(21.45, 0, 3.4)]
const DUREE_PORTE := 2.0
const DUREE_RETRAIT := 1.4
## Distance minimale entre la présence D41 et le joueur à son apparition.
const DISTANCE_D41 := 3.0
const POSITION_D41 := Vector3(17.3, 0, 1.1)
## Bande devant l'ouverture du refuge et du renfoncement (assis à l'ouverture). Depuis la v38, c'est
## la même que celle de la protection contre les dégâts : SousSol.abri() (sol vert peint).
const MARGE_COMMANDES := SousSol.MARGE_OUVERTURE
const POSITION_G41 := Vector3(17.6, 0, 11.3)

var sous_sol: SousSol

# E25
var tiroir: Bouton
var tiroir_ouvert := false
var _fond_tiroir: CollisionShape3D
var _tween_tiroir: Tween
var serrure: Bouton
# E26
var mannequin_bouton: Bouton
var bouton_passer: Bouton
## Comment l'entraînement a été validé : "", "mannequin" ou "passe".
var tutoriel := ""
# E27
var boutons_logements: Array = []
var logements: Array = ["", ""]
var _visuels_logements: Array = []
var bouton_marche: Bouton
var voyant_pompes: MeshInstance3D
# E28
var roues: Array = ROUES_DEPART.duplicate()
var boutons_roues: Array = []
var _textes_roues: Array = []
var bouton_valider: Bouton
var plaque_n42: Bouton
var voyant_chaufferie: MeshInstance3D
# E29
var d41: Node3D
## "attente", "annonce" (signal donné, apparition dans DELAI_D41), "active" ou "resolue".
var etat_d41 := "attente"
var _tween_d41: Tween
var _annonce_d41 := 0.0
var position_d41 := POSITION_D41
var ecran_refuge_ferme := false
var _ecran_refuge: Node3D
var _tween_ecran: Tween
var bouton_ecran: Bouton
## Ce que la touche ÉCRAN a demandé en dernier (la grille peut être encore en mouvement).
var _ecran_voulu_ferme := false
var bouton_calmer: Bouton
var _ecran_console: Label3D
# E30
var boitier: Bouton
var boitier_ouvert := false
var _porte_boitier: Node3D
var _tween_boitier: Tween
var _tablette_boitier: CollisionShape3D
# v36 : pas et souffle de la présence, moteurs et signal du Gardien (présentation seulement).
## Vitesse (m/s) pour laquelle l'animation « marche » a été faite : à cette vitesse, elle est
## jouée telle quelle ; plus lente ou plus rapide, elle suit (les pieds ne glissent pas).
const VITESSE_MARCHE := 0.9
const BORNES_MARCHE := Vector2(0.5, 1.6)
## Un pied pose le sol toutes les DEMI_CYCLE_MARCHE secondes d'animation (cycle de 1,2 s).
const DEMI_CYCLE_MARCHE := 0.6
## Sans modèle (volumes de secours) : un pas tous les PAS_SANS_MODELE mètres.
const PAS_SANS_MODELE := 0.55
const ECART_SOUFFLE := 3.6
var pas_d41 := 0
var souffles_d41 := 0
## Sons du Gardien joués (noms), dans l'ordre.
var sons_g41: Array = []
var _phase_pas := -1
var _distance_pas := 0.0
var _souffle_t := 0.0
var _jeton_souffle := 0
## Vitesse de la présence, lissée (m/s) : les images et les pas de physique ne tombent pas
## ensemble, une mesure image par image sauterait entre 0 et le double.
var vitesse_d41 := 0.0
const LISSAGE_VITESSE := 0.2
# E31
var g41: Node3D
var _oeil_g41: MeshInstance3D
var _charges_g41: Array = []
## "veille", "actif" ou "desactive".
var etat_g41 := "veille"
var _g41_depuis := 0.0
var plaque_n44: Bouton
var boutons_bypass: Array = []
var saisie_bypass: Array = []
# E32
var lecteur: Bouton
var voyant_lecteur: MeshInstance3D
var methodes := {}
## Les rencontres en cours (v34) : machines à états du combat fictif.
var rencontre_d41: Rencontre
var rencontre_g41: Rencontre
var _signal_d41: MeshInstance3D
## Les modèles animés (v35), ou null si le secours (volumes simples) est utilisé.
var modele_d41: ModeleAdversaire
var modele_g41: ModeleAdversaire
## Effets d'impact montrés (un par coup accepté) : pour les essais.
var effets_impact := 0
var _d41_avant := Vector3.ZERO
var _dernier_refus := -10.0
## Sons ponctuels des rencontres en cours : coupés quand elles se terminent ou à la fin.
var _sons_rencontres: Array = []
var _t := 0.0


func _init(s: SousSol = null) -> void:
	sous_sol = s


func construire() -> void:
	_tiroir_de_service()
	_serrure_maintenance()
	_entrainement()
	_modules_et_pompes()
	_roues_chaufferie()
	_presence_d41()
	_refuge()
	_boitier_confinement()
	_gardien()
	_contournement()
	_lecteur_sas()


# =========================================================================
# Aides de fabrication
# =========================================================================

func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3, centre := Vector3.ZERO) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	sous_sol.add_child(b)
	b.forme_boite(taille, centre)
	return b


func _piece(parent: Node3D, zone: String, taille: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := Fab.boite(parent, taille, pos, mat, rot)
	mi.layers = int(SousSol.COUCHES[zone])
	return mi


func _voyant(parent: Node3D, pos: Vector3, etat := "eteint") -> MeshInstance3D:
	var v := Fab.boite(parent, Vector3(0.022, 0.022, 0.008), pos, EnigmesAile._mat_voyant(etat))
	v.name = "Voyant"
	return v


## Touche plate avec son nom écrit dessus, face vers +Z local.
func _touche(nom_noeud: String, texte: String, t: Transform3D, taille: Vector3, zone: String, couleur := Color("#cfc8b1"), police := 28) -> Bouton:
	var b := _bouton(nom_noeud, texte, t, taille + Vector3(0.012, 0.012, 0.012))
	_piece(b, zone, taille, Vector3.ZERO, Fab.simple("touche_" + couleur.to_html(false), couleur, 0.5))
	Fab.texte(b, texte, Vector3(0, 0, taille.z / 2 + 0.001), police, 0.0007)
	return b


func _refus(texte: String, son := "sfx_erreur") -> void:
	if Jeu.temps() - _dernier_refus < 1.5:
		return
	_dernier_refus = Jeu.temps()
	Sons.jouer_ui(son, -10.0)
	Jeu.dire(texte, 3.5)


func _rendre(o: Objet, ancre: Transform3D) -> void:
	if o == null:
		return
	o.consomme = false
	o.activer_objet(true)
	o.ancre_secours = ancre
	o.recuperer()


func _plaque(nom_noeud: String, t: Transform3D, zone: String, texte: String, titre: String, note: String, largeur := 0.6) -> Bouton:
	var b := _bouton(nom_noeud, titre, t, Vector3(largeur, 0.16, 0.03))
	_piece(b, zone, Vector3(largeur, 0.15, 0.008), Vector3.ZERO, Fab.simple("plaque_sous_sol", Color("#c9b98a"), 0.7))
	var l := Fab.texte(b, texte, Vector3(0, 0, 0.006), 22, 0.0008, Vector3.ZERO, Color("#22241f"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.width = (largeur - 0.04) / 0.0008
	b.fn_invite = func(_t): return "Lire : " + titre
	b.sur_activer = func(_t):
		Jeu.ajouter_note(note, titre, texte)
		Jeu.lire(titre, texte)
	return b


# =========================================================================
# E25 : le tiroir de service et la serrure de la maintenance
# =========================================================================

func _tiroir_de_service() -> void:
	var z := "entree"
	var base := sous_sol.tiroir_service
	tiroir = _bouton("TiroirService", "Tiroir de service", Fab.t_pos(base + Vector3(0, 0.62, 0.262)), Vector3(0.82, 0.24, 0.04))
	_piece(tiroir, z, Vector3(0.8, 0.22, 0.012), Vector3.ZERO, Fab.m_metal_peint())
	_piece(tiroir, z, Vector3(0.16, 0.03, 0.03), Vector3(0, 0, 0.02), Fab.m_metal_brut())
	# Le fond et les côtés, qui sortent avec la façade.
	_piece(tiroir, z, Vector3(0.74, 0.012, 0.34), Vector3(0, -0.09, -0.17), Fab.m_metal_brut())
	for dx in [-0.37, 0.37]:
		_piece(tiroir, z, Vector3(0.012, 0.14, 0.34), Vector3(dx, -0.03, -0.17), Fab.m_metal_brut())
	_fond_tiroir = Fab.collision(sous_sol.monde, Vector3(0.74, 0.02, 0.3), base + Vector3(0, 0.53, 0.43))
	_fond_tiroir.disabled = true
	tiroir.fn_invite = func(_t): return "Refermer le tiroir de service" if tiroir_ouvert else "Ouvrir le tiroir de service"
	tiroir.sur_activer = func(_t): ouvrir_tiroir(not tiroir_ouvert, true)
	var k := sous_sol.objet("K41", "Clé de maintenance", Vector3(0.07, 0.008, 0.025), Fab.simple("cle_laiton", Color("#b8973e"), 0.35, 0.8), base + Vector3(0.1, 0.55, 0.43), Vector3(0, 25, 0), null, true)
	k.mass = 0.05
	# Point de récupération : sur le dessus du meuble, à hauteur de main.
	k.ancre_secours = Fab.t_pos(base + Vector3(-0.25, 0.81, 0.0))
	k.activer_objet(false)


## v33 : la clé n'apparaît (et le fond du tiroir ne porte) qu'une fois le tiroir assez sorti ;
## dès qu'il se referme, la clé non prise y reste. Un nouveau clic remplace l'animation en cours.
func ouvrir_tiroir(ouvert: bool, avec_animation: bool) -> void:
	tiroir_ouvert = ouvert
	if _tween_tiroir != null and _tween_tiroir.is_valid():
		_tween_tiroir.kill()
	var cible := _repere_tiroir_ferme() * Fab.t_pos(Vector3(0, 0, OUVERTURE_TIROIR if ouvert else 0.0))
	if not ouvert:
		_fermer_contenu_tiroir()
	if not avec_animation:
		tiroir.transform = cible
		if ouvert:
			_tiroir_degage()
		return
	Sons.jouer("sfx_tiroir", tiroir.global_position)
	_tween_tiroir = create_tween()
	_tween_tiroir.tween_property(tiroir, "transform", cible, 0.4).set_trans(Tween.TRANS_SINE)
	if ouvert:
		_tween_tiroir.tween_callback(_tiroir_degage)
		if not Jeu.a("s4_cle"):
			Jeu.dire("Une clé est rangée au fond du tiroir.", 3.0)
	Jeu.demander_sauvegarde()


func _repere_tiroir_ferme() -> Transform3D:
	return Fab.t_pos(sous_sol.tiroir_service + Vector3(0, 0.62, 0.262))


## Ouverture réelle du tiroir (m), d'après la position de sa façade.
func ouverture_tiroir() -> float:
	return tiroir.position.z - _repere_tiroir_ferme().origin.z


func _tiroir_degage() -> void:
	if not tiroir_ouvert:
		return
	_fond_tiroir.set_deferred("disabled", false)
	var k: Objet = Jeu.objets.get("K41")
	if k != null and not Jeu.a("s4_cle") and not k.consomme and not k.actif:
		k.activer_objet(true)
		_poser(k, Fab.t_pos(sous_sol.tiroir_service + Vector3(0.1, 0.55, 0.43), Vector3(0, 25, 0)))


func _fermer_contenu_tiroir() -> void:
	_fond_tiroir.set_deferred("disabled", true)
	var k: Objet = Jeu.objets.get("K41")
	if k != null and not Jeu.a("s4_cle") and k.actif and not k.tenu:
		# Le tiroir se referme sur la clé qu'on n'a pas prise : elle y reste.
		k.activer_objet(false)


func _poser(o: Objet, t: Transform3D) -> void:
	o.global_transform = t
	o.linear_velocity = Vector3.ZERO
	o.angular_velocity = Vector3.ZERO


func _serrure_maintenance() -> void:
	var r := SousSol.repere_porte("maintenance")
	serrure = _bouton("SerrureMaintenance", "Serrure de la maintenance", r * Fab.t_pos(Vector3(0.82, 1.1, SousSol.E / 2 + 0.02)), Vector3(0.12, 0.18, 0.06))
	_piece(serrure, "couloir_sur", Vector3(0.09, 0.15, 0.02), Vector3.ZERO, Fab.m_metal_brut())
	_piece(serrure, "couloir_sur", Vector3(0.02, 0.04, 0.006), Vector3(0, 0.02, 0.012), Fab.m_noir())
	serrure.add_to_group("reception")
	serrure.point_reception = Vector3(0, 0, 0.03)
	serrure.rayon_reception = 0.09
	serrure.fn_invite = func(tenu):
		if Jeu.a("s4_maintenance"):
			return "Serrure de la maintenance (ouverte)"
		return "Ouvrir avec la clé" if tenu != null and tenu.id_objet == "K41" else "Serrure de la maintenance"
	serrure.condition_recevoir = func(o): return o.id_objet == "K41" and not Jeu.a("s4_maintenance")
	serrure.sur_recevoir = func(o): ouvrir_maintenance(o, true)
	serrure.sur_activer = func(_t):
		if not Jeu.a("s4_maintenance"):
			Jeu.dire(SousSol.MESSAGES_VERROU["maintenance"], 3.5)


## La clé tourne dans la serrure : elle y reste (consommée), la porte s'ouvre.
func ouvrir_maintenance(o: Objet, avec_animation: bool) -> void:
	Jeu.poser("s4_maintenance")
	var k: Objet = o if o != null else Jeu.objets.get("K41")
	if k != null and not k.consomme:
		k.consommer()
	if avec_animation:
		Sons.jouer("sfx_cle", serrure.global_position)
		Jeu.dire("La clé tourne. La porte de la maintenance s'ouvre.", 3.0)
	sous_sol.ouvrir_porte("maintenance", avec_animation)
	Jeu.demander_sauvegarde()


# =========================================================================
# E26 : l'entraînement (facultatif)
# =========================================================================

func _entrainement() -> void:
	var z := "maintenance"
	var o := sous_sol.objet("O41", "Bâton de service", Vector3(0.05, 0.05, 0.6), Fab.simple("baton_service", Color("#3c4a52"), 0.5, 0.4), sous_sol.banc + Vector3(-0.6, 0.93, 0.05), Vector3(0, 80, 0), null, true)
	o.mass = 0.5
	o.ancre_secours = Fab.t_pos(sous_sol.banc + Vector3(-0.6, 0.93, 0.05), Vector3(0, 80, 0))
	Fab.boite(o, Vector3(0.06, 0.06, 0.14), Vector3(0, 0, 0.23), Fab.simple("poignee_noire", Color("#1d1d1b"), 0.8))
	var m := sous_sol.mannequin
	mannequin_bouton = _bouton("Mannequin", "Mannequin d'entraînement", Fab.t_pos(m + Vector3(0, 1.3, 0)), Vector3(0.48, 0.9, 0.48))
	mannequin_bouton.add_to_group("reception")
	mannequin_bouton.point_reception = Vector3(0, 0.1, 0.25)
	mannequin_bouton.rayon_reception = 0.3
	mannequin_bouton.fn_invite = func(tenu):
		if tenu != null and tenu.id_objet == "O41":
			return "Toucher le mannequin avec le bâton"
		return "Mannequin d'entraînement" + (" (entraînement fait)" if tutoriel != "" else "")
	mannequin_bouton.condition_recevoir = func(ob): return ob.id_objet == "O41"
	mannequin_bouton.sur_recevoir = func(_ob): valider_tutoriel("mannequin", true)
	mannequin_bouton.sur_activer = func(_t):
		if tutoriel == "":
			Jeu.dire("Prends le bâton de service sur le banc et touche le mannequin. Tu peux aussi passer l'entraînement.", 4.0)
		else:
			Jeu.dire("Le mannequin a déjà servi. Il ne s'en plaint pas.", 3.0)
	bouton_passer = _touche("PasserEntrainement", "PASSER L'ENTRAÎNEMENT", Fab.t_pos(sous_sol.banc + Vector3(0.75, 1.3, -0.315)), Vector3(0.3, 0.08, 0.02), z, Color("#cfc8b1"), 22)
	bouton_passer.sur_activer = func(_t): valider_tutoriel("passe", true)


## L'entraînement est fait (au mannequin) ou passé : rien d'autre ne change, aucune sanction.
func valider_tutoriel(comment: String, avec_son: bool) -> void:
	if tutoriel != "" and Jeu.a("s4_tutoriel"):
		if avec_son:
			Jeu.dire("L'entraînement est déjà validé.", 2.5)
		return
	tutoriel = comment
	Jeu.poser("s4_tutoriel")
	if avec_son:
		if comment == "mannequin":
			Sons.jouer("sfx_impact_tissu", sous_sol.mannequin + Vector3(0, 1.3, 0))
			Jeu.dire("Entraînement validé. Ici, aucune rencontre n'exige de se battre.", 3.5)
		else:
			Sons.jouer("sfx_touche", bouton_passer.global_position)
			Jeu.dire("Entraînement passé. Tu pourras toujours revenir au mannequin.", 3.5)
	Jeu.demander_sauvegarde()


# =========================================================================
# E27 : les modules du pupitre des pompes
# =========================================================================

func _modules_et_pompes() -> void:
	var m41 := sous_sol.objet("M41", "Module losange", Vector3(0.1, 0.06, 0.1), Fab.simple("module_losange", Color("#8a6f3a"), 0.6, 0.3), sous_sol.banc + Vector3(0.5, 0.93, 0.05), Vector3(0, 45, 0), null, true)
	m41.ancre_secours = Fab.t_pos(sous_sol.banc + Vector3(0.5, 0.93, 0.05), Vector3(0, 45, 0))
	Fab.texte(m41, "◇", Vector3(0, 0.031, 0), 60, 0.001, Vector3(-90, 0, 0), Color("#e9e2cf"))
	var m42 := sous_sol.objet("M42", "Module cercle", Vector3(0.1, 0.06, 0.1), Fab.simple("module_cercle", Color("#3f6f9a"), 0.6, 0.3), Vector3(6.1, 0.94, 9.4), Vector3(0, -8, 0), null, true)
	m42.ancre_secours = Fab.t_pos(Vector3(6.1, 0.94, 9.4), Vector3(0, -8, 0))
	Fab.texte(m42, "○", Vector3(0, 0.031, 0), 60, 0.001, Vector3(-90, 0, 0), Color("#e9e2cf"))
	var z := "pompes"
	# Panneau au mur sud, au-dessus du pupitre : deux logements, le bouton MARCHE, un voyant.
	var t := Fab.t_pos(sous_sol.pupitre_pompes + Vector3(0, 1.45, 0.34), Vector3(0, 180, 0))
	var panneau := Node3D.new()
	panneau.name = "PanneauPompes"
	panneau.transform = t
	sous_sol.add_child(panneau)
	_piece(panneau, z, Vector3(0.9, 0.5, 0.03), Vector3(0, 0, -0.02), Fab.simple("pupitre_gris", Color("#7b8077"), 0.6, 0.3))
	for k in 2:
		var x := -0.25 + k * 0.3
		var b := _bouton("Logement_" + str(LOGEMENTS[k][0]), "Logement " + str(LOGEMENTS[k][0]).to_lower(), t * Fab.t_pos(Vector3(x, 0.05, 0.02)), Vector3(0.14, 0.14, 0.06))
		_piece(b, z, Vector3(0.12, 0.12, 0.01), Vector3.ZERO, Fab.m_noir())
		Fab.texte(b, str(LOGEMENTS[k][0]), Vector3(0, -0.1, 0.008), 22, 0.0008, Vector3.ZERO, Color("#e9e2cf"))
		Fab.texte(b, "◇" if k == 0 else "○", Vector3(0, 0, 0.007), 90, 0.001, Vector3.ZERO, Color("#6b6f68"))
		var visuel := _piece(b, z, Vector3(0.1, 0.1, 0.06), Vector3(0, 0, 0.03), Fab.simple("module_losange" if k == 0 else "module_cercle", Color("#8a6f3a") if k == 0 else Color("#3f6f9a"), 0.6, 0.3))
		visuel.visible = false
		_visuels_logements.append(visuel)
		b.add_to_group("reception")
		b.point_reception = Vector3(0, 0, 0.05)
		b.rayon_reception = 0.1
		b.fn_invite = func(tenu):
			if Jeu.a("s4_courant"):
				return "Logement %s (en service)" % str(LOGEMENTS[k][0]).to_lower()
			if logements[k] != "":
				return "Reprendre le module"
			if tenu != null and tenu.id_objet in ["M41", "M42"]:
				return "Placer le module"
			return "Logement %s (vide)" % str(LOGEMENTS[k][0]).to_lower()
		b.condition_recevoir = func(o): return o.id_objet in ["M41", "M42"] and logements[k] == "" and not Jeu.a("s4_courant")
		b.sur_recevoir = func(o): placer_module(k, o, true)
		b.sur_activer = func(_t):
			if logements[k] != "" and not Jeu.a("s4_courant"):
				retirer_module(k)
			elif logements[k] == "":
				Jeu.dire("Le logement attend un module de forme %s." % str(LOGEMENTS[k][0]).to_lower(), 3.0)
		boutons_logements.append(b)
	bouton_marche = _touche("BoutonMarche", "MARCHE", t * Fab.t_pos(Vector3(0.3, 0.05, 0.01)), Vector3(0.14, 0.08, 0.02), z, Color("#cfc8b1"), 30)
	bouton_marche.sur_activer = func(_t): marche()
	voyant_pompes = _voyant(panneau, Vector3(0.3, 0.17, 0.0))


## Un module dans un logement : le bon s'emboîte (il reste visible, on peut le reprendre jusqu'à
## MARCHE) ; l'autre est refusé, avec sa forme.
func placer_module(k: int, o: Objet, avec_son: bool) -> void:
	if logements[k] != "" or Jeu.a("s4_courant"):
		return
	var attendu: String = LOGEMENTS[k][1]
	if o.id_objet != attendu:
		_refus("Ce module ne rentre pas : le logement est en forme de %s." % str(LOGEMENTS[k][0]).to_lower())
		return
	logements[k] = attendu
	if not o.consomme:
		o.consommer()
	(_visuels_logements[k] as Node3D).visible = true
	if avec_son:
		Sons.jouer("sfx_fixation", (boutons_logements[k] as Node3D).global_position)
		Jeu.dire("Le module s'emboîte." + (" Il ne reste qu'à appuyer sur MARCHE." if logements[0] != "" and logements[1] != "" else ""), 3.0)
	Jeu.demander_sauvegarde()


func retirer_module(k: int) -> void:
	if logements[k] == "" or Jeu.a("s4_courant"):
		return
	var o: Objet = Jeu.objets.get(logements[k])
	logements[k] = ""
	(_visuels_logements[k] as Node3D).visible = false
	_rendre(o, Fab.t_pos(sous_sol.pupitre_pompes + Vector3(-0.2 + k * 0.4, 1.05, -0.1)))
	Jeu.dire("Module repris.", 2.0)
	Jeu.demander_sauvegarde()


func marche() -> void:
	if Jeu.a("s4_courant"):
		Jeu.dire("Les pompes tournent : le secteur est alimenté.", 3.0)
		return
	if logements[0] == "" or logements[1] == "":
		var manque := []
		for k in 2:
			if logements[k] == "":
				manque.append(str(LOGEMENTS[k][0]).to_lower())
		_refus("Le pupitre attend encore le module %s." % " et le module ".join(PackedStringArray(manque)))
		return
	valider_courant(true)


## Le courant du secteur revient : les modules sont consommés pour de bon.
func valider_courant(avec_son: bool) -> void:
	Jeu.poser("s4_courant")
	logements = ["M41", "M42"]
	for k in 2:
		(_visuels_logements[k] as Node3D).visible = true
		var o: Objet = Jeu.objets.get(LOGEMENTS[k][1])
		if o != null and not o.consomme:
			o.consommer()
	voyant_pompes.material_override = EnigmesAile._mat_voyant("vert")
	voyant_chaufferie.material_override = EnigmesAile._mat_voyant("attente")
	if sous_sol.etiquette_chaufferie != null:
		sous_sol.etiquette_chaufferie.text = "PUPITRE DE SIMULATION\nSOUS TENSION"
	# v37 : la lumière de la chaufferie et des pompes revient avec le courant.
	sous_sol.eclairage_courant(true, avec_son)
	if avec_son:
		Sons.jouer("sfx_touche", bouton_marche.global_position)
		Sons.jouer("sfx_allumage", sous_sol.pupitre_pompes + Vector3(0, 1.5, 0), -4.0)
		Sons.jouer("sfx_tuyaux", Vector3(13.0, 2.6, 10.2), -6.0)
		Jeu.afficher_sous_titre(V42, 5.0)
		Jeu.demander_sauvegarde()


# =========================================================================
# E28 : les roues de la chaufferie
# =========================================================================

func _roues_chaufferie() -> void:
	var z := "chaufferie"
	var t := Fab.t_pos(Vector3(sous_sol.pupitre_chaufferie.x, 1.5, 0.1))
	var panneau := Node3D.new()
	panneau.name = "PanneauChaufferie"
	panneau.transform = t
	sous_sol.add_child(panneau)
	_piece(panneau, z, Vector3(1.0, 0.42, 0.03), Vector3(0, 0, 0.0), Fab.simple("pupitre_gris", Color("#7b8077"), 0.6, 0.3))
	for i in 3:
		var x := -0.33 + i * 0.22
		var b := _bouton("Roue_%d" % i, "Roue %d" % (i + 1), t * Fab.t_pos(Vector3(x, 0.02, 0.05)), Vector3(0.18, 0.18, 0.08))
		_piece(b, z, Vector3(0.16, 0.16, 0.04), Vector3.ZERO, Fab.m_metal_brut())
		var l := Fab.texte(b, "", Vector3(0, 0, 0.022), 26, 0.0008, Vector3.ZERO, Color("#e9e2cf"))
		l.name = "Symbole"
		_textes_roues.append(l)
		b.fn_invite = func(_t): return "Tourner la roue %d (%s)" % [i + 1, str(SYMBOLES[int(roues[i])]).to_lower()]
		b.sur_activer = func(_t): tourner_roue(i)
		boutons_roues.append(b)
	bouton_valider = _touche("BoutonValider", "VALIDER", t * Fab.t_pos(Vector3(0.38, 0.02, 0.03)), Vector3(0.14, 0.08, 0.02), z, Color("#cfc8b1"), 28)
	bouton_valider.sur_activer = func(_t): valider_roues()
	voyant_chaufferie = _voyant(panneau, Vector3(0.38, 0.13, 0.02))
	plaque_n42 = _plaque("PlaqueN42", Fab.t_pos(Vector3(sous_sol.pupitre_chaufferie.x, 1.95, 0.11)), z, "Validation secteur : LOSANGE — CERCLE — TRIANGLE.\nN'utiliser que le pupitre de simulation.", TITRE_N42, "N42", 0.9)
	_montrer_roues()


func _montrer_roues() -> void:
	for i in 3:
		(_textes_roues[i] as Label3D).text = str(SYMBOLES[int(roues[i])])


func tourner_roue(i: int) -> void:
	if Jeu.a("s4_confinement"):
		Jeu.dire("L'autorisation de secteur est déjà donnée.", 2.5)
		return
	roues[i] = (int(roues[i]) + 1) % SYMBOLES.size()
	_montrer_roues()
	Sons.jouer("sfx_clic", (boutons_roues[i] as Node3D).global_position, -6.0)
	Jeu.demander_sauvegarde()


func valider_roues() -> void:
	if Jeu.a("s4_confinement"):
		Jeu.dire("La barrière du confinement est ouverte.", 2.5)
		return
	if not Jeu.a("s4_courant"):
		_refus("Le pupitre est hors tension. Le courant du secteur se rétablit à la salle des pompes.")
		return
	if roues != COMBINAISON:
		# Retour immédiat, rien ne se perd : les roues restent où elles sont.
		_refus("Combinaison refusée. La plaque au-dessus du pupitre donne l'ordre des symboles.")
		return
	valider_confinement(true)


## Autorisation de secteur : la barrière du confinement s'ouvre (le passage se libère quand le
## vantail est assez ouvert, dans sous_sol.gd).
func valider_confinement(avec_animation: bool) -> void:
	Jeu.poser("s4_confinement")
	roues = COMBINAISON.duplicate()
	_montrer_roues()
	voyant_chaufferie.material_override = EnigmesAile._mat_voyant("vert")
	sous_sol.ouvrir_porte("barriere", avec_animation)
	if avec_animation:
		Sons.jouer("sfx_succes", bouton_valider.global_position, -8.0)
		Jeu.dire("Autorisation de secteur accordée. La barrière du confinement s'ouvre.", 3.5)
		# Point de reprise avant la première rencontre.
		Jeu.point_controle = "s4_barriere"
		Jeu.demander_sauvegarde()


# =========================================================================
# E29 : la présence D41 et le refuge
# =========================================================================

## Silhouette artificielle asymétrique, sans visage. Elle n'a pas de collision : elle ne
## bloque jamais un passage.
func _presence_d41() -> void:
	d41 = Node3D.new()
	d41.name = "PresenceD41"
	d41.position = POSITION_D41
	sous_sol.add_child(d41)
	var z := "confinement"
	# v35 : le modèle animé ; les volumes simples ne servent que s'il ne peut pas être chargé.
	modele_d41 = ModeleAdversaire.creer(ModeleAdversaire.D41)
	if modele_d41 != null:
		d41.add_child(modele_d41)
		modele_d41.regler_couches(int(SousSol.COUCHES[z]))
		modele_d41.jouer("attente")
		_signal_d41 = _piece(d41, z, Vector3(0.3, 0.04, 0.3), Vector3(0.06, 1.98, 0), Fab.emissif("signal_d41", Color("#e8a33a"), 2.2))
		modele_d41.attacher(_signal_d41, "tete")
		modele_d41.arreter()
	else:
		_presence_d41_simple(z)
	_signal_d41.visible = false
	for i in POSITIONS_D41.size():
		var trappe := Fab.boite(sous_sol, Vector3(0.9 if i == 0 else 0.6, 0.01, 0.9 if i == 0 else 0.6), POSITIONS_D41[i] + Vector3(0, 0.006, 0), Fab.simple("trappe", Color("#3a3d39"), 0.6, 0.4))
		trappe.layers = SousSol.COUCHES[z]
		trappe.name = "TrappeD41" if i == 0 else "TrappeD41_%d" % i
	d41.visible = false


## Secours (modèle absent) : la silhouette en volumes simples des versions 32 à 34.
func _presence_d41_simple(z: String) -> void:
	var combinaison := Fab.simple("combinaison_d41", Color("#6f7a70"), 0.7)
	var peau := Fab.simple("surface_d41", Color("#b8b2a2"), 0.9)
	_piece(d41, z, Vector3(0.42, 0.9, 0.28), Vector3(0, 1.05, 0), combinaison, Vector3(0, 0, 6))
	_piece(d41, z, Vector3(0.18, 0.8, 0.18), Vector3(-0.1, 0.4, 0), combinaison)
	_piece(d41, z, Vector3(0.16, 0.7, 0.16), Vector3(0.13, 0.36, 0.02), combinaison, Vector3(0, 0, -4))
	# Un bras long, l'autre court : rien d'humain dans les proportions.
	_piece(d41, z, Vector3(0.1, 0.95, 0.1), Vector3(-0.3, 0.95, 0.05), combinaison, Vector3(0, 0, -12))
	_piece(d41, z, Vector3(0.1, 0.45, 0.1), Vector3(0.28, 1.25, 0.0), combinaison, Vector3(0, 0, 30))
	_piece(d41, z, Vector3(0.24, 0.3, 0.24), Vector3(0.06, 1.68, 0), peau, Vector3(0, 0, 14))
	# Signal d'attaque (v34) : une lueur ambrée au-dessus de la tête, sans clignotement.
	_signal_d41 = _piece(d41, z, Vector3(0.3, 0.04, 0.3), Vector3(0.06, 1.95, 0), Fab.emissif("signal_d41", Color("#e8a33a"), 2.2))


## Le joueur vient de passer la barrière : d'abord un signal (grésillement, V43), puis la
## présence apparaît une seule fois, à plus de DISTANCE_D41 du joueur (v33). Tant qu'aucune
## position ne convient (téléportation tout près, par exemple), elle attend.
func declencher_d41() -> void:
	if etat_d41 != "attente" or not Jeu.a("s4_confinement") or Jeu.a("s4_d41_resolu") or sous_sol.chapitre_fini:
		return
	etat_d41 = "annonce"
	_annonce_d41 = _t
	_sons_rencontres.append(Sons.jouer("sfx_gresillement", sous_sol.HAUT_PARLEUR_CONFINEMENT, -10.0))
	Jeu.afficher_sous_titre(V43, 6.0)
	_montrer_refuge()


## Première position d'apparition à distance sûre du joueur ; Vector3.INF si aucune.
static func position_sure_d41(joueur: Vector3) -> Vector3:
	for p in POSITIONS_D41:
		if Vector2(p.x, p.z).distance_to(Vector2(joueur.x, joueur.z)) >= DISTANCE_D41:
			return p
	return Vector3.INF


func _lancer_rencontre_d41() -> void:
	if etat_d41 != "active" or rencontre_d41 != null or sous_sol.combat == null:
		return
	rencontre_d41 = Rencontre.new(ProfilEnnemi.d41(), sous_sol.combat, d41)
	rencontre_d41.fn_resoudre = func(m: String): try_resolve("d41", m)
	rencontre_d41.fn_signal = func(oui: bool): _signal_d41.visible = oui
	_brancher_presentation(rencontre_d41, modele_d41)
	sous_sol.add_child(rencontre_d41)


func _lancer_rencontre_g41() -> void:
	if etat_g41 != "actif" or rencontre_g41 != null or sous_sol.combat == null:
		return
	rencontre_g41 = Rencontre.new(ProfilEnnemi.g41(), sous_sol.combat, g41)
	rencontre_g41.hauteur_cible = 1.3
	rencontre_g41.fn_resoudre = func(m: String): try_resolve("g41", m)
	rencontre_g41.fn_signal = func(oui: bool):
		_oeil_g41.material_override = Fab.emissif("oeil_attaque", Color("#e0582c"), 3.2) if oui else Fab.emissif("oeil_actif", Color("#e8b33a"), 2.6)
	_brancher_presentation(rencontre_g41, modele_g41)
	sous_sol.add_child(rencontre_g41)


## v35 : le modèle suit les états logiques de la rencontre (il ne décide de rien) ; chaque coup
## de bâton accepté donne un seul effet visuel (le son et la vibration partent de la rencontre).
func _brancher_presentation(r: Rencontre, m: ModeleAdversaire) -> void:
	r.touchee.connect(_animer_touche.bind(m))
	r.etat_change.connect(_sons_etat.bind(r))
	r.attaque_lancee.connect(_sons_attaque.bind(r))
	if m == null:
		return
	r.etat_change.connect(_animer_etat.bind(r, m))
	r.attaque_lancee.connect(_animer_attaque.bind(r, m))


func _animer_touche(point: Vector3, restantes: int, m: ModeleAdversaire) -> void:
	_effet_impact(point)
	if m != null and restantes > 0:
		m.jouer("impact")


func _animer_etat(e: String, r: Rencontre, m: ModeleAdversaire) -> void:
	var gardien := r.profil.id == "enc_g41"
	if e == "ANTICIPATION":
		m.jouer("preparation" if gardien else "anticipation", CombatManager.anticipation_pour(r.profil))
	elif e == "APPROCHE":
		m.jouer("balayage" if gardien else "attente")
	elif e == "RECUPERATION":
		# Après une attaque ou un coup reçu pendant l'anticipation : retour vers l'attente.
		m.fond = "balayage" if gardien else "attente"
		if m.courante == "anticipation" or m.courante == "preparation":
			m.jouer("recuperation")
	elif e == "NEUTRALISE":
		m.jouer("neutralise")


## v36 : le Gardien se prépare (un relais, deux notes) et se remet en place ; un son par
## état logique, jamais deux pour le même. La présence n'a que ses pas et son souffle.
func _sons_etat(e: String, r: Rencontre) -> void:
	if r.profil.id != "enc_g41":
		return
	if e == "ANTICIPATION":
		_son_g41("sfx_preparation_g41", -8.0)


func _sons_attaque(r: Rencontre) -> void:
	if r.profil.id == "enc_g41":
		_son_g41("sfx_moteur_g41", -4.0, 1.15)


func _son_g41(nom: String, volume: float, hauteur := 1.0) -> void:
	sons_g41.append(nom)
	_sons_rencontres.append(Sons.jouer(nom, POSITION_G41 + Vector3(0, 1.4, 0), volume, hauteur))


## Un pas de la présence, au sol sous elle.
func _pas_d41() -> void:
	pas_d41 += 1
	_sons_rencontres.append(Sons.jouer("sfx_pas_d41", d41.global_position + Vector3(0, 0.05, 0), -12.0))


## Les pas suivent l'animation de marche (deux par cycle) ; sans modèle, la distance parcourue.
func _compter_pas(distance: float) -> void:
	if modele_d41 != null:
		if modele_d41.courante != "marche":
			_phase_pas = -1
			return
		var ph := floori(modele_d41.position_animation() / DEMI_CYCLE_MARCHE)
		if ph != _phase_pas:
			if _phase_pas >= 0:
				_pas_d41()
			_phase_pas = ph
		return
	_distance_pas += distance
	if _distance_pas >= PAS_SANS_MODELE:
		_distance_pas = fmod(_distance_pas, PAS_SANS_MODELE)
		_pas_d41()


## Une respiration lente et discrète tant que la présence est là (jamais deux à la fois).
func _souffler(delta: float) -> void:
	if etat_d41 != "active" or d41 == null or not d41.visible or Jeu.a("s4_d41_resolu") or sous_sol.chapitre_fini:
		_souffle_t = 0.0
		return
	_souffle_t += delta
	if _souffle_t < ECART_SOUFFLE:
		return
	_souffle_t = 0.0
	_sons_rencontres = _sons_rencontres.filter(func(j): return Sons.en_cours(int(j)))
	if Sons.en_cours(_jeton_souffle):
		return
	_jeton_souffle = Sons.jouer("sfx_souffle_d41", d41.global_position + Vector3(0, 1.6, 0), -20.0)
	_sons_rencontres.append(_jeton_souffle)
	souffles_d41 += 1


func _animer_attaque(r: Rencontre, m: ModeleAdversaire) -> void:
	m.fond = "balayage" if r.profil.id == "enc_g41" else "attente"
	m.jouer("attaque", -1.0, "recuperation")


## Une petite bouffée de poussière là où le bâton a touché : sombre, brève, sans éclair ;
## rien si les effets lumineux sont réduits (réglage « sans clignotement »).
func _effet_impact(point: Vector3) -> void:
	effets_impact += 1
	if Jeu.reglages.get("sans_clignotement", false):
		return
	var mi := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 0.06
	sp.height = 0.12
	sp.radial_segments = 8
	sp.rings = 4
	mi.mesh = sp
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.55, 0.53, 0.48, 0.55)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.name = "EffetImpact"
	sous_sol.add_child(mi)
	mi.global_position = point
	var tw := mi.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * 2.6, 0.28)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.28)
	tw.chain().tween_callback(mi.queue_free)


## Après le signal : apparaître si une position sûre existe (vérifié à chaque image).
func _apparaitre_d41() -> void:
	var p := position_sure_d41(sous_sol.position_joueur())
	if p == Vector3.INF:
		return
	etat_d41 = "active"
	position_d41 = p
	d41.visible = true
	if modele_d41 != null:
		modele_d41.jouer("attente")
		modele_d41.jouer("apparition", 1.6)
	d41.position = p - Vector3(0, 1.9, 0)
	_tween_d41 = create_tween()
	_tween_d41.tween_property(d41, "position", p, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# Une fois sortie de sa trappe, la présence se déplace (combat fictif, v34).
	_tween_d41.tween_callback(_lancer_rencontre_d41)
	_sons_rencontres.append(Sons.jouer("sfx_trappe", p + Vector3(0, 0.3, 0), -4.0))
	_montrer_refuge()


func _refuge() -> void:
	var z := "confinement"
	var r := SousSol.REFUGE
	var console := Vector3(r.get_center().x, 0, r.position.y - 0.15)
	# L'écran : une grille qui descend devant l'ouverture. Elle ne bloque pas : on sort toujours.
	_ecran_refuge = Node3D.new()
	_ecran_refuge.name = "EcranRefuge"
	_ecran_refuge.position = Vector3(r.get_center().x, 2.15, r.end.y + 0.05)
	sous_sol.add_child(_ecran_refuge)
	var grille := Fab.simple("grille_refuge", Color("#8d918a"), 0.4, 0.6)
	for i in 9:
		_piece(_ecran_refuge, z, Vector3(0.015, 1.9, 0.015), Vector3(-0.88 + i * 0.22, -0.95, 0), grille)
	for y in [-0.05, -0.95, -1.85]:
		_piece(_ecran_refuge, z, Vector3(1.9, 0.03, 0.02), Vector3(0, y, 0), grille)
	_ecran_refuge.scale = Vector3(1, 0.02, 1)
	# Deux touches sur le pupitre, à portée assise, et un écran.
	_ecran_console = Fab.texte(sous_sol, "", console + Vector3(0, 0.95, -0.095), 26, 0.0009, Vector3(-15, 0, 0), Color("#7fe0a0"))
	_ecran_console.layers = SousSol.COUCHES[z]
	bouton_ecran = _touche("BoutonEcranRefuge", "ÉCRAN", Fab.t_pos(console + Vector3(-0.2, 0.735, 0.05), Vector3(-90, 0, 0)), Vector3(0.14, 0.07, 0.02), z, Color("#cfc8b1"), 30)
	bouton_ecran.sur_activer = func(_t):
		if not sous_sol.joueur_dans("refuge"):
			_refus("Entre dans le refuge (sur le sol vert) pour utiliser sa console.")
			return
		fermer_ecran_refuge(not _ecran_voulu_ferme)
	bouton_calmer = _touche("BoutonCalmer", "CALMER", Fab.t_pos(console + Vector3(0.2, 0.735, 0.05), Vector3(-90, 0, 0)), Vector3(0.14, 0.07, 0.02), z, Color("#7fae86"), 30)
	bouton_calmer.sur_activer = func(_t): calmer()
	_montrer_refuge()


func _montrer_refuge() -> void:
	if _ecran_console == null:
		return
	if Jeu.a("s4_d41_resolu"):
		_ecran_console.text = "PRÉSENCE RETIRÉE\nSECTEUR CALME"
	elif etat_d41 == "annonce":
		_ecran_console.text = "PRÉSENCE EN APPROCHE\nFERMER L'ÉCRAN"
	elif etat_d41 == "active":
		_ecran_console.text = "PRÉSENCE DÉTECTÉE\n" + ("APPUYER SUR CALMER" if ecran_refuge_ferme else "FERMER L'ÉCRAN")
	else:
		_ecran_console.text = "REFUGE DE CONTRÔLE\nEN ATTENTE"


## L'écran du refuge : il n'est « fermé » qu'une fois descendu en entier (v33). Jamais il
## n'empêche de sortir : c'est une grille visuelle, sans collision.
func fermer_ecran_refuge(ferme: bool) -> void:
	ecran_refuge_ferme = false
	if _tween_ecran != null and _tween_ecran.is_valid():
		_tween_ecran.kill()
	_tween_ecran = create_tween()
	_tween_ecran.tween_property(_ecran_refuge, "scale", Vector3(1, 1.0 if ferme else 0.02, 1), 0.8).set_trans(Tween.TRANS_SINE)
	if ferme:
		_tween_ecran.tween_callback(func():
			ecran_refuge_ferme = true
			_montrer_refuge())
	_ecran_voulu_ferme = ferme
	Sons.jouer("sfx_verrou_issue" if ferme else "sfx_couloir_porte", _ecran_refuge.global_position + Vector3(0, -1.0, 0), -10.0, 1.3)
	_montrer_refuge()


## CALMER : vérifié au moment de l'appui (v33) : présence apparue, joueur dans le refuge (ou à
## son ouverture), écran descendu en entier.
func calmer() -> void:
	if Jeu.a("s4_d41_resolu"):
		Jeu.dire("Le secteur est calme.", 2.5)
		return
	if etat_d41 != "active":
		Jeu.dire("Aucune présence détectée pour l'instant." if etat_d41 == "attente" else "La présence approche. Ferme l'écran et attends qu'elle apparaisse.", 3.0)
		return
	if not sous_sol.joueur_dans("refuge"):
		_refus("Entre dans le refuge (sur le sol vert) pour utiliser sa console.")
		return
	if not ecran_refuge_ferme:
		_refus("Ferme d'abord l'écran du refuge (touche ÉCRAN) et attends qu'il soit descendu.")
		return
	try_resolve("d41", "calmer")


## Résout une rencontre (v33) : le premier événement valide gagne, les suivants sont refusés.
## La méthode doit être permise pour cette rencontre, la rencontre active, le chapitre en cours.
## Sons, sauvegarde et récompense ne se produisent qu'une fois.
func try_resolve(id: String, methode: String) -> bool:
	if sous_sol.chapitre_fini or Jeu.chapitre != 4 or not METHODES_PAR.has(id) or not METHODES_PAR[id].has(methode):
		return false
	match id:
		"d41":
			if etat_d41 != "active" or Jeu.a("s4_d41_resolu"):
				return false
			_resoudre_d41(methode, true)
		"g41":
			if etat_g41 != "actif" or Jeu.a("s4_g41_resolu"):
				return false
			_resoudre_g41(methode, true)
	return true


## État relu d'une sauvegarde : la rencontre est déjà résolue. Ni son, ni message, ni sauvegarde.
func restore_resolved(id: String, methode: String) -> void:
	if not METHODES_PAR.has(id):
		return
	if not METHODES_PAR[id].has(methode):
		methode = METHODES_PAR[id][0]
	if id == "d41":
		_resoudre_d41(methode, false)
	else:
		_resoudre_g41(methode, false)


func _couper_sons_rencontres() -> void:
	for j in _sons_rencontres:
		Sons.arreter(int(j))
	_sons_rencontres = []


## La présence se retire derrière sa trappe ; l'écran du refuge se relève.
func _resoudre_d41(methode: String, avec_animation: bool) -> void:
	etat_d41 = "resolue"
	methodes["d41"] = methode
	Jeu.poser("s4_d41_resolu")
	if _tween_d41 != null and _tween_d41.is_valid():
		_tween_d41.kill()
	if rencontre_d41 != null:
		rencontre_d41.retirer()
	_signal_d41.visible = false
	# La trappe la plus proche de l'endroit où elle se trouve.
	position_d41 = Vector3(d41.position.x, 0, d41.position.z)
	_couper_sons_rencontres()
	if avec_animation:
		if modele_d41 != null and methode != "combat":
			modele_d41.jouer("retrait", DUREE_RETRAIT)
		Sons.jouer("sfx_touche", bouton_calmer.global_position)
		_sons_rencontres.append(Sons.jouer("sfx_trappe", position_d41 + Vector3(0, 0.3, 0), -4.0))
		_tween_d41 = create_tween()
		_tween_d41.tween_property(d41, "position", position_d41 - Vector3(0, 1.9, 0), DUREE_RETRAIT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_tween_d41.tween_callback(func():
			d41.visible = false
			if modele_d41 != null:
				modele_d41.arreter())
		Jeu.dire("La présence se retire. Le boîtier de contrôle se déverrouille." if methode == "calmer" else "La présence est neutralisée : elle s'effondre et se retire. Le boîtier de contrôle se déverrouille.", 4.0)
		if _ecran_voulu_ferme:
			fermer_ecran_refuge(false)
		Jeu.point_controle = "s4_d41"
		Jeu.demander_sauvegarde()
	else:
		d41.visible = false
		if modele_d41 != null:
			modele_d41.arreter()
		ecran_refuge_ferme = false
		_ecran_voulu_ferme = false
		if _tween_ecran != null and _tween_ecran.is_valid():
			_tween_ecran.kill()
		_ecran_refuge.scale = Vector3(1, 0.02, 1)
	_montrer_refuge()


# =========================================================================
# E30 : le boîtier de contrôle et l'autorisation A41
# =========================================================================

func _boitier_confinement() -> void:
	var z := "confinement"
	var p := sous_sol.boitier_confinement
	# La porte du boîtier, charnière au sud, s'ouvre vers l'est (dans la salle).
	_porte_boitier = Node3D.new()
	_porte_boitier.name = "PorteBoitier"
	_porte_boitier.position = p + Vector3(0.125, 0, 0.2)
	sous_sol.add_child(_porte_boitier)
	_piece(_porte_boitier, z, Vector3(0.012, 0.48, 0.4), Vector3(0, 0, -0.2), Fab.m_metal_peint())
	_piece(_porte_boitier, z, Vector3(0.02, 0.06, 0.02), Vector3(0.01, 0, -0.36), Fab.m_metal_brut())
	boitier = _bouton("BoitierControle", "Boîtier de contrôle", Fab.t_pos(p + Vector3(0.14, 0, 0)), Vector3(0.06, 0.5, 0.42))
	boitier.fn_invite = func(_t):
		if boitier_ouvert:
			return "Relire le journal du boîtier"
		return "Ouvrir le boîtier de contrôle" if Jeu.a("s4_d41_resolu") else "Boîtier de contrôle (verrouillé)"
	boitier.sur_activer = func(_t):
		if boitier_ouvert:
			Jeu.lire(TITRE_N43, TEXTE_N43)
		elif not Jeu.a("s4_d41_resolu"):
			Sons.jouer("sfx_verrou", boitier.global_position, -8.0, 1.4)
			Jeu.dire("Verrouillé tant qu'une présence peut être détectée dans le secteur.", 3.5)
		else:
			ouvrir_boitier(true)
	_tablette_boitier = Fab.collision(sous_sol.monde, Vector3(0.22, 0.015, 0.36), p + Vector3(0.11, -0.2, 0))
	_tablette_boitier.disabled = true
	_piece(sous_sol, z, Vector3(0.1, 0.012, 0.36), p + Vector3(0.05, -0.2, 0), Fab.m_metal_brut())
	var a := sous_sol.objet("A41", "Autorisation L-04", Vector3(0.09, 0.004, 0.06), Fab.simple("carte_l04", Color("#d8d2bf"), 0.7), p + Vector3(0.12, -0.19, 0.0), Vector3(0, 90, 0), null, true)
	a.mass = 0.02
	Fab.boite(a, Vector3(0.05, 0.001, 0.02), Vector3(0, 0.0025, 0.01), Fab.simple("bande_rouge_carte", Color("#8d2f28"), 0.7))
	Fab.texte(a, "L-04", Vector3(0, 0.0028, -0.012), 40, 0.0006, Vector3(-90, 0, 0), Color("#22241f"))
	# Point de récupération : la tablette du boîtier, ouvert à ce moment-là.
	a.ancre_secours = Fab.t_pos(p + Vector3(0.12, -0.19, 0.0), Vector3(0, 90, 0))
	a.activer_objet(false)


## v33 : l'autorisation n'apparaît (et la tablette ne porte) qu'une fois la porte assez ouverte.
func ouvrir_boitier(avec_animation: bool) -> void:
	if not Jeu.a("s4_d41_resolu") or boitier_ouvert:
		return
	boitier_ouvert = true
	Jeu.ajouter_note("N43", TITRE_N43, TEXTE_N43)
	if _tween_boitier != null and _tween_boitier.is_valid():
		_tween_boitier.kill()
	if not avec_animation:
		_porte_boitier.rotation_degrees.y = ANGLE_BOITIER
		_boitier_degage()
		return
	Sons.jouer("sfx_porte", boitier.global_position, -6.0, 1.8)
	_tween_boitier = create_tween()
	_tween_boitier.tween_property(_porte_boitier, "rotation_degrees:y", ANGLE_BOITIER, 0.6).set_trans(Tween.TRANS_SINE)
	_tween_boitier.tween_callback(_boitier_degage)
	Jeu.lire(TITRE_N43, TEXTE_N43)
	Jeu.demander_sauvegarde()


func _boitier_degage() -> void:
	_tablette_boitier.set_deferred("disabled", false)
	var a: Objet = Jeu.objets.get("A41")
	if a != null and not Jeu.a("s4_a41") and not a.actif and not a.consomme:
		a.activer_objet(true)
		_poser(a, a.ancre_secours)


# =========================================================================
# E31 : le Gardien et le pupitre de contournement
# =========================================================================

## Machine industrielle rétro : socle, corps, un œil lumineux, trois voyants de charge.
func _gardien() -> void:
	var z := "monte_charge"
	g41 = Node3D.new()
	g41.name = "GardienG41"
	g41.position = POSITION_G41
	sous_sol.add_child(g41)
	var jaune := Fab.simple("gardien_jaune", Color("#a8964e"), 0.5, 0.4)
	# v35 : le modèle animé (socle fixe) ; les volumes simples restent en secours.
	modele_g41 = ModeleAdversaire.creer(ModeleAdversaire.G41)
	if modele_g41 != null:
		g41.add_child(modele_g41)
		modele_g41.regler_couches(int(SousSol.COUCHES[z]))
	else:
		_piece(g41, z, Vector3(0.9, 0.25, 0.7), Vector3(0, 0.125, 0), Fab.m_metal_brut())
		_piece(g41, z, Vector3(0.7, 1.1, 0.55), Vector3(0, 0.8, 0), jaune)
		_piece(g41, z, Vector3(0.5, 0.35, 0.45), Vector3(0, 1.55, 0), jaune)
	_oeil_g41 = _piece(g41, z, Vector3(0.16, 0.16, 0.04), Vector3(0, 1.57, -0.24), Fab.emissif("oeil_veille", Color("#3a2a10"), 0.4))
	for i in 3:
		_charges_g41.append(_piece(g41, z, Vector3(0.08, 0.08, 0.02), Vector3(-0.18 + i * 0.18, 1.1, -0.285), Fab.emissif("charge_eteinte", Color("#2a2a26"), 0.2)))
	if modele_g41 != null:
		# L'œil suit la tête, les voyants de charge suivent le torse.
		modele_g41.attacher(_oeil_g41, "tete")
		for c in _charges_g41:
			modele_g41.attacher(c, "torse")
		modele_g41.jouer("veille")
	Fab.collision(sous_sol.monde, Vector3(0.9, 1.75, 0.7), POSITION_G41 + Vector3(0, 0.875, 0))
	var gag := _bouton("GardienG41Bouton", "Gardien", Fab.t_pos(POSITION_G41 + Vector3(0, 1.0, 0)), Vector3(0.92, 1.8, 0.72))
	gag.fn_invite = func(_t): return "Gardien" + (" (désactivé)" if etat_g41 == "desactive" else "")
	gag.sur_activer = func(_t):
		match etat_g41:
			"actif":
				Jeu.dire("Le Gardien te suit de son œil. Le pupitre de contournement est dans la zone protégée.", 4.0)
			"desactive":
				Jeu.dire("Désactivé. Il attend sans doute un formulaire.", 3.0)
			_:
				Jeu.dire("Une machine au repos. Son œil est éteint.", 3.0)


## On entre dans le monte-charge avec l'autorisation L-04 : le Gardien s'éveille (une fois).
func declencher_g41() -> void:
	if etat_g41 != "veille" or not Jeu.a("s4_a41") or Jeu.a("s4_g41_resolu") or sous_sol.chapitre_fini:
		return
	etat_g41 = "actif"
	_g41_depuis = _t
	_montrer_gardien()
	if modele_g41 != null:
		modele_g41.jouer("balayage")
		modele_g41.jouer("reveil")
	_sons_rencontres.append(Sons.jouer("sfx_allumage", POSITION_G41 + Vector3(0, 1.5, 0), -2.0, 0.8))
	_son_g41("sfx_moteur_g41", -8.0, 0.9)
	Jeu.afficher_sous_titre(V44, 6.0)


## Le Gardien menace-t-il ? Jamais pendant son délai d'accueil (prérequis du combat, v34).
func g41_menacant() -> bool:
	return etat_g41 == "actif" and _t - _g41_depuis >= DELAI_G41


func _montrer_gardien() -> void:
	match etat_g41:
		"actif":
			_oeil_g41.material_override = Fab.emissif("oeil_actif", Color("#e8b33a"), 2.6)
			for c in _charges_g41:
				(c as MeshInstance3D).material_override = Fab.emissif("charge_active", Color("#d39a2c"), 1.8)
		"desactive":
			_oeil_g41.material_override = Fab.emissif("oeil_eteint", Color("#202020"), 0.1)
			for c in _charges_g41:
				(c as MeshInstance3D).material_override = Fab.emissif("charge_eteinte", Color("#2a2a26"), 0.2)
			g41.rotation_degrees.y = 0.0
		_:
			_oeil_g41.material_override = Fab.emissif("oeil_veille", Color("#3a2a10"), 0.4)


func _contournement() -> void:
	var z := "monte_charge"
	# Panneau au mur est du renfoncement, au-dessus du pupitre, face à l'ouest.
	var t := Fab.t_pos(Vector3(21.89, 1.35, sous_sol.pupitre_bypass.z), Vector3(0, -90, 0))
	var panneau := Node3D.new()
	panneau.name = "PanneauContournement"
	panneau.transform = t
	sous_sol.add_child(panneau)
	_piece(panneau, z, Vector3(0.8, 0.3, 0.02), Vector3(0, 0, 0.0), Fab.simple("pupitre_gris", Color("#7b8077"), 0.6, 0.3))
	for i in COMMANDES.size():
		var nom: String = COMMANDES[i][0]
		var b := _touche("Commande_" + nom, nom, t * Fab.t_pos(Vector3(-0.27 + i * 0.18, 0.0, 0.02)), Vector3(0.15, 0.08, 0.02), z, COMMANDES[i][1], 22)
		b.sur_activer = func(_t): appuyer_bypass(nom)
		boutons_bypass.append(b)
	plaque_n44 = _plaque("PlaqueN44", Fab.t_pos(Vector3(21.89, 1.7, sous_sol.pupitre_bypass.z), Vector3(0, -90, 0)), z, "Contournement du Gardien : HEXAGONE puis ÉTOILE.\nLe pupitre est dans la zone protégée.", TITRE_N44, "N44", 0.75)
	if sous_sol.etiquette_bypass != null:
		sous_sol.etiquette_bypass.text = "CONTOURNEMENT\nDU GARDIEN"


## Une commande du pupitre de contournement. Pas de minuteur ; une erreur remet la suite à zéro.
func appuyer_bypass(nom: String) -> void:
	var i := -1
	for k in COMMANDES.size():
		if COMMANDES[k][0] == nom:
			i = k
	if i >= 0:
		Sons.jouer("sfx_touche", (boutons_bypass[i] as Node3D).global_position, -4.0)
	if Jeu.a("s4_g41_resolu"):
		Jeu.dire("Le Gardien est déjà désactivé.", 2.5)
		return
	if etat_g41 != "actif":
		Jeu.dire("Le Gardien est au repos : rien à contourner pour l'instant.", 3.0)
		return
	if not sous_sol.joueur_dans("renfoncement"):
		_refus("Le pupitre ne répond que depuis la zone protégée (sur le sol vert).")
		return
	saisie_bypass.append(nom)
	var n := saisie_bypass.size()
	if saisie_bypass[n - 1] != SUITE_BYPASS[n - 1]:
		saisie_bypass = []
		_refus("Séquence refusée. La plaque indique l'ordre des formes.")
		return
	if n < SUITE_BYPASS.size():
		Jeu.dire("%s accepté. Encore une commande." % nom.capitalize(), 2.5)
		return
	try_resolve("g41", "contournement")


func _resoudre_g41(methode: String, avec_son: bool) -> void:
	etat_g41 = "desactive"
	saisie_bypass = []
	methodes["g41"] = methode
	if rencontre_g41 != null:
		rencontre_g41.retirer()
	Jeu.poser("s4_g41_resolu")
	_couper_sons_rencontres()
	_montrer_gardien()
	if modele_g41 != null:
		# Relu : la pose finale, sans rien rejouer. En jeu : l'animation de la méthode.
		var anim := "desactivation" if methode == "contournement" else "neutralise"
		if avec_son:
			modele_g41.jouer(anim)
		else:
			modele_g41.poser_fin(anim)
	if avec_son:
		Sons.jouer("sfx_succes", POSITION_G41 + Vector3(0, 1.5, 0), -6.0)
		if methode == "combat":
			# Neutralisé : le moteur ralentit et s'arrête (une fois, après les sons coupés).
			sons_g41.append("sfx_moteur_g41")
			Sons.jouer("sfx_moteur_g41", POSITION_G41 + Vector3(0, 1.4, 0), -6.0, 0.7)
		Jeu.dire("Gardien désactivé. La voie du sas est autorisée." if methode == "contournement" else "Gardien neutralisé : il s'éteint. La voie du sas est autorisée.", 3.5)
		Jeu.point_controle = "s4_gardien"
		Jeu.demander_sauvegarde()


func _process(delta: float) -> void:
	_t += delta
	if etat_d41 == "annonce" and _t - _annonce_d41 >= DELAI_D41:
		_apparaitre_d41()
	if etat_g41 == "actif" and rencontre_g41 == null and g41_menacant():
		_lancer_rencontre_g41()
	if rencontre_g41 != null and etat_g41 == "actif":
		for i in _charges_g41.size():
			(_charges_g41[i] as MeshInstance3D).visible = i < rencontre_g41.charges
	# Le Gardien au repos d'accueil balaie la salle de son œil ; la présence ondule à peine.
	if etat_g41 == "actif" and g41 != null and rencontre_g41 == null:
		g41.rotation_degrees.y = sin(_t * 0.6) * 28.0
	if etat_d41 == "active" and d41 != null and d41.visible and rencontre_d41 == null:
		d41.rotation_degrees.y = sin(_t * 0.9) * 8.0
	# La présence marche quand elle se déplace, attend sinon (seulement en approche). v36 :
	# l'animation suit la vitesse réelle, et les pas tombent sur l'animation.
	if rencontre_d41 != null and rencontre_d41.etat == "APPROCHE" and delta > 0.0 and d41 != null:
		var dist := Vector2(d41.position.x - _d41_avant.x, d41.position.z - _d41_avant.z).length()
		vitesse_d41 = lerpf(vitesse_d41, dist / delta, 1.0 - exp(-delta / LISSAGE_VITESSE))
		var v := vitesse_d41
		if modele_d41 != null:
			var voulu := "marche" if v > 0.15 else "attente"
			if modele_d41.fond != voulu and modele_d41.courante in ["attente", "marche"]:
				modele_d41.jouer(voulu)
			modele_d41.regler_vitesse(clampf(v / VITESSE_MARCHE, BORNES_MARCHE.x, BORNES_MARCHE.y) if modele_d41.courante == "marche" else 1.0)
		if not Jeu.en_pause:
			_compter_pas(dist)
	else:
		vitesse_d41 = 0.0
		if modele_d41 != null and modele_d41.vitesse() != 1.0:
			modele_d41.regler_vitesse(1.0)
	_souffler(delta)
	if d41 != null:
		_d41_avant = d41.position


# =========================================================================
# E32 : le lecteur du sas
# =========================================================================

func _lecteur_sas() -> void:
	var z := "couloir_confinement"
	lecteur = _bouton("LecteurSas", "Lecteur du sas", Fab.t_pos(sous_sol.lecteur_sas, Vector3(0, -90, 0)), Vector3(0.14, 0.22, 0.08))
	voyant_lecteur = _voyant(sous_sol, sous_sol.lecteur_sas + Vector3(-0.03, 0.07, 0), "eteint")
	voyant_lecteur.layers = SousSol.COUCHES[z]
	lecteur.add_to_group("reception")
	lecteur.point_reception = Vector3(0, 0, 0.04)
	lecteur.rayon_reception = 0.1
	lecteur.fn_invite = func(tenu):
		if Jeu.a("s4_sas"):
			return "Lecteur du sas (accès autorisé)"
		return "Présenter l'autorisation L-04" if tenu != null and tenu.id_objet == "A41" else "Lecteur du sas"
	lecteur.condition_recevoir = func(o): return o.id_objet == "A41" and not Jeu.a("s4_sas")
	lecteur.sur_recevoir = func(_o): presenter_autorisation()
	lecteur.sur_activer = func(_t):
		if Jeu.a("s4_sas"):
			Jeu.dire("Accès autorisé : le sas est ouvert.", 2.5)
		else:
			Jeu.dire(SousSol.MESSAGES_VERROU["sas"], 3.5)


## A41 au lecteur : le système vérifie la rencontre du confinement et le Gardien. A41 reste en main.
func presenter_autorisation() -> void:
	if Jeu.a("s4_sas"):
		return
	if not Jeu.a("s4_d41_resolu"):
		_refus("« Présence active dans le confinement. Accès refusé. »")
		return
	if not Jeu.a("s4_g41_resolu"):
		_refus("« Gardien actif au monte-charge. Circulation non autorisée. »")
		return
	ouvrir_sas(true)


func ouvrir_sas(avec_animation: bool) -> void:
	Jeu.poser("s4_sas")
	voyant_lecteur.material_override = EnigmesAile._mat_voyant("vert")
	sous_sol.ouvrir_porte("sas", avec_animation)
	if avec_animation:
		Sons.jouer("sfx_succes", lecteur.global_position, -8.0)
		Jeu.afficher_sous_titre(V45, 5.5)
		Jeu.demander_sauvegarde()


# =========================================================================
# Meubles fermés, arrêt, sauvegarde
# =========================================================================

## Rien ne se prend dans le tiroir ni dans le boîtier tant qu'ils ne sont pas assez ouverts
## (v33 : ouverture réelle, volumes finis autour de chaque meuble).
func dans_meuble_ferme(p: Vector3) -> bool:
	var b := sous_sol.tiroir_service
	if ouverture_tiroir() < DEGAGE_TIROIR and absf(p.x - b.x) < 0.45 and p.z > b.z - 0.26 and p.z < b.z + 0.62 and p.y > 0.3 and p.y < 0.85:
		return true
	var c := sous_sol.boitier_confinement
	if _porte_boitier.rotation_degrees.y > DEGAGE_BOITIER and p.x > c.x - 0.08 and p.x < c.x + 0.25 and absf(p.z - c.z) < 0.22 and absf(p.y - c.y) < 0.3:
		return true
	return false


## Fin du chapitre ou changement de niveau : la présence et le Gardien s'arrêtent, leurs
## animations et leurs sons aussi (pas l'ambiance du niveau).
func arreter_tout() -> void:
	set_process(false)
	for m in [modele_d41, modele_g41]:
		if m != null:
			(m as ModeleAdversaire).arreter()
	if sous_sol.combat != null:
		sous_sol.combat.arreter()
	for tw in [_tween_d41, _tween_ecran]:
		if tw != null and (tw as Tween).is_valid():
			(tw as Tween).kill()
	_couper_sons_rencontres()


func etat_pieces() -> Dictionary:
	return {
		"tiroir": tiroir_ouvert,
		"logements": [str(logements[0]), str(logements[1])],
		"roues": [int(roues[0]), int(roues[1]), int(roues[2])],
		"boitier": boitier_ouvert,
		"tutoriel": tutoriel,
		"methodes": methodes.duplicate(),
	}


static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	for cle in ["tiroir", "boitier"]:
		if d.has(cle) and typeof(d[cle]) != TYPE_BOOL:
			return false
	if d.has("logements"):
		var l = d["logements"]
		if typeof(l) != TYPE_ARRAY or l.size() != 2:
			return false
		for k in 2:
			if typeof(l[k]) != TYPE_STRING or not (l[k] == "" or l[k] == LOGEMENTS[k][1]):
				return false
	if d.has("roues"):
		var r = d["roues"]
		if typeof(r) != TYPE_ARRAY or r.size() != 3:
			return false
		for x in r:
			if not (typeof(x) == TYPE_INT or typeof(x) == TYPE_FLOAT) or float(x) != floorf(float(x)) or int(x) < 0 or int(x) > 2:
				return false
	if d.has("tutoriel") and (typeof(d["tutoriel"]) != TYPE_STRING or not ["", "mannequin", "passe"].has(d["tutoriel"])):
		return false
	if d.has("methodes"):
		var m = d["methodes"]
		if typeof(m) != TYPE_DICTIONARY:
			return false
		for k in m:
			if not METHODES_PAR.has(k) or typeof(m[k]) != TYPE_STRING or not METHODES_PAR[k].has(m[k]):
				return false
	return true


## Remet les énigmes dans l'état de la partie relue, sans son ni animation. Un état incohérent
## est ramené à l'état sûr le plus proche : rien n'est perdu ni en double.
func restaurer_etat() -> void:
	for id in Jeu.etats_objets:
		if Jeu.objets.has(id):
			(Jeu.objets[id] as Objet).restaurer(Jeu.etats_objets[id])
	var pieces: Dictionary = Jeu.etats_pieces if pieces_valides(Jeu.etats_pieces) else {}
	# E25
	if bool(pieces.get("tiroir", false)) or Jeu.a("s4_cle"):
		ouvrir_tiroir(bool(pieces.get("tiroir", false)) or not Jeu.a("s4_maintenance"), false)
	if Jeu.a("s4_maintenance"):
		ouvrir_maintenance(null, false)
	# E26
	var tuto := str(pieces.get("tutoriel", ""))
	if Jeu.a("s4_tutoriel"):
		tutoriel = tuto if tuto != "" else "passe"
	# E27
	logements = ["", ""]
	var l: Array = pieces.get("logements", ["", ""])
	for k in 2:
		# Un module n'est dans son logement que s'il a été pris en main avant.
		if str(l[k]) == LOGEMENTS[k][1] and Jeu.a("s4_m4%d" % (k + 1)):
			logements[k] = str(l[k])
		(_visuels_logements[k] as Node3D).visible = logements[k] != ""
	if Jeu.a("s4_courant"):
		valider_courant(false)
	# E28
	var r: Array = pieces.get("roues", ROUES_DEPART)
	roues = [int(r[0]), int(r[1]), int(r[2])]
	if Jeu.a("s4_confinement"):
		valider_confinement(false)
	_montrer_roues()
	# E29 : une rencontre active n'est pas gardée ; elle revient quand on repasse la barrière.
	var m: Dictionary = pieces.get("methodes", {})
	methodes = {}
	if Jeu.a("s4_d41_resolu"):
		restore_resolved("d41", str(m.get("d41", "calmer")))
	# E30
	if Jeu.a("s4_d41_resolu") and (bool(pieces.get("boitier", false)) or Jeu.a("s4_a41")):
		ouvrir_boitier(false)
	# E31
	if Jeu.a("s4_g41_resolu"):
		restore_resolved("g41", str(m.get("g41", "contournement")))
	# E32
	if Jeu.a("s4_sas"):
		ouvrir_sas(false)
	_reparer_objets()
	_montrer_refuge()


## Les objets suivent les étapes franchies : ni perdus, ni en double, ni visibles trop tôt.
func _reparer_objets() -> void:
	var utilises := {
		"K41": Jeu.a("s4_maintenance"),
		"M41": logements[0] != "",
		"M42": logements[1] != "",
		"O41": false,
		"A41": false,
	}
	# K41 n'existe qu'une fois le tiroir ouvert ; M41 derrière la porte de la maintenance
	# (visible dès le départ, inaccessible tant qu'elle est fermée) ; A41 une fois le boîtier ouvert.
	var existe := {"K41": tiroir_ouvert or Jeu.a("s4_cle"), "A41": boitier_ouvert}
	for id in utilises:
		var o: Objet = Jeu.objets.get(id)
		if o == null:
			continue
		if utilises[id]:
			if not o.consomme:
				o.consommer()
		elif o.consomme:
			_rendre(o, o.ancre_secours)
		if existe.has(id) and not existe[id] and not o.consomme:
			o.activer_objet(false)
	for id in utilises:
		var o2: Objet = Jeu.objets.get(id)
		if o2 != null and Objet.DRAPEAUX_PRISE.has(id) and Jeu.a(Objet.DRAPEAUX_PRISE[id]) and not o2.consomme and not o2.actif:
			o2.activer_objet(true)


## Les manières dont les rencontres ont été résolues, pour le rapport.
func liste_methodes() -> Array:
	var r := []
	for k in ["d41", "g41"]:
		if methodes.has(k):
			r.append(methodes[k])
	return r
