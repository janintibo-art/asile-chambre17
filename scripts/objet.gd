class_name Objet
extends RigidBody3D
## Objet que l'on peut saisir, déplacer, lâcher, et parfois utiliser ou lire.

const COUCHE := 2
const LIMITES_MIN := Vector3(-0.4, -0.3, -0.4)
const LIMITES_MAX := Vector3(6.0, 3.2, 5.2)
const LIMITES_COULOIR_MIN := Vector3(1.6, -0.3, 4.6)
const LIMITES_COULOIR_MAX := Vector3(4.0, 3.2, 8.5)
## En dessous de cette vitesse (m/s), un contact ne fait pas de bruit (objet posé, qui glisse).
const VITESSE_CHOC := 0.45
## Les matières douces s'entendent moins.
const VOLUME_MATIERE := {"papier": -12.0, "tissu": -8.0, "carton": -2.0, "chaise": 2.0}
const DRAPEAUX_PRISE := {"K01": "cle", "UV01": "uv", "B01": "pile", "F01": "fusible", "T01": "outil", "D01": "d01", "D02": "d02", "D03": "d03",
	# Aile abandonnée (v22) : clé du casier, badges, modules du tableau, cordon du standard
	"K21": "k21", "B21": "b21", "B22": "b22", "M21": "m21", "M22": "m22", "M23": "m23", "C21": "c21",
	# Archives interdites (v27) : ticket, dossiers, rapport, cassette, trace, badge du niveau -1
	"T31": "a3_ticket", "D31": "a3_d31", "D32": "a3_d32", "D33": "a3_d33", "R31": "a3_rapport",
	"C31": "a3_cassette", "TR31": "a3_trace_prise", "B31": "a3_badge",
	# Sous-sol (v32) : clé de la maintenance, bâton de service, modules du pupitre, autorisation L-04
	"K41": "s4_cle", "O41": "s4_outil", "M41": "s4_m41", "M42": "s4_m42", "A41": "s4_a41",
	# Laboratoire (v40) : ticket, plaques, badges, dossier original, autorisation de sortie
	"T51": "s5_t51", "M51": "s5_m51", "M52": "s5_m52", "B51": "s5_b51", "D51": "s5_d51", "B52": "s5_b52", "L51": "s5_l51", "O51": "s5_o51",
	"O61": "s6_o61",
	"O71": "s7_o71",
	# Sortie de service (v47) : ticket de sortie, carte du contrôle, autorisation de la cour
	"T61": "s6_t61", "C61": "s6_c61", "L61": "s6_l61",
	# Cour du silence (v53) : plaque FEUILLE, module SPIRALE, cartouches ONDE / ANNEAU, autorisation B71
	"M71": "s7_m71", "M72": "s7_m72", "A71": "s7_a71", "A72": "s7_a72", "B71": "s7_b71"}

@export var id_objet := ""
@export var nom := ""
var essentiel := false
var actif := true
var consomme := false
var tenu := false
var deplace := false
## Rangé à la ceinture du sous-sol (v37) : ni visible, ni collision, ni rappel.
var range_ceinture := false
var porteur: Node3D = null
var decalage := Transform3D.IDENTITY
var ancre_secours := Transform3D.IDENTITY
var titre_lecture := ""
var texte_lecture := ""
var note_id := ""
var est_papier := false
var accepte: Array = []
var point_reception := Vector3.ZERO
var rayon_reception := 0.10
var parent_origine: Node = null
## Action propre donnée par la chambre (manger le ragoût) : F sur PC, A / X ou gâchette en VR.
var sur_utiliser: Callable
## Nom de cette action dans les aides à l'écran (« manger »), vide s'il n'y en a plus.
var libelle_usage := ""
## Indication montrée en VR au-dessus de l'objet tenu.
var indication_vr := ""
## En VR, porter l'objet à la bouche fait aussi son action (le bol de ragoût).
var a_la_bouche := false
## Bruit des chocs (v15) : matière (metal, verre, carton, livre, papier, tissu, plastique, chaise)
## et hauteur du son (les petits objets sonnent plus aigu).
var matiere := ""
var hauteur_choc := 1.0
## Nombre de bruits de choc joués et volume du dernier (pour les tests).
var chocs := 0
var dernier_choc_db := -80.0
var _vitesse_prec := Vector3.ZERO
var _prochain_choc := 0.0
var _historique: Array = []
var _minuteur := 0.0
var _reappliquer := 0
var _cible_tp := Transform3D.IDENTITY


func _init() -> void:
	collision_layer = COUCHE
	collision_mask = 1 | 2 | 4
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	continuous_cd = true
	can_sleep = true
	mass = 0.3
	contact_monitor = true
	max_contacts_reported = 4


func _ready() -> void:
	if id_objet != "":
		Jeu.enregistrer_objet(self)
	parent_origine = get_parent()
	body_entered.connect(_sur_contact)


func matiere_choc() -> String:
	if matiere != "":
		return matiere
	return "papier" if est_papier else "plastique"


## L'objet touche quelque chose : un bruit selon sa matière et la vitesse qu'il avait juste avant.
func _sur_contact(_autre: Node) -> void:
	if tenu or freeze or not visible:
		return
	var v := _vitesse_prec.length()
	if v < VITESSE_CHOC or Jeu.temps() < _prochain_choc:
		return
	_prochain_choc = Jeu.temps() + 0.08
	# Plein volume vers 5,5 m/s (chute d'environ 1,5 m).
	var force := clampf((v - VITESSE_CHOC) / 5.0, 0.0, 1.0)
	var m := matiere_choc()
	var db := lerpf(-24.0, 0.0, sqrt(force)) + float(VOLUME_MATIERE.get(m, 0.0))
	chocs += 1
	dernier_choc_db = db
	Sons.jouer("sfx_impact_" + m, global_position, db, hauteur_choc)


func invite(tenu_main: Objet) -> String:
	if tenu_main != null and tenu_main != self and peut_recevoir(tenu_main):
		return "Mettre %s dans %s" % [tenu_main.nom, nom]
	return "Prendre : %s" % nom


func peut_recevoir(o: Objet) -> bool:
	return o != null and accepte.has(o.id_objet)


func recevoir(_o: Objet) -> void:
	pass


func position_reception() -> Vector3:
	return global_transform * point_reception


## La même règle pour toutes les façons de prendre (main VR de près, rayon VR, souris, manette) :
## un objet enfermé dans un meuble encore fermé ne se prend pas (v25).
func peut_etre_saisi() -> bool:
	return actif and not consomme and not tenu and not range_ceinture and not enferme()


## L'objet est-il dans un meuble encore fermé (tiroir, armoire, casier, boîte) ?
func enferme() -> bool:
	if not is_inside_tree():
		return false
	var n = Jeu.niveau
	if n != null and is_instance_valid(n) and n.has_method("dans_meuble_ferme") and n.dans_meuble_ferme(global_position):
		return true
	var c := get_tree().get_first_node_in_group("chambre")
	return c != null and c != n and c.has_method("dans_meuble_ferme") and c.dans_meuble_ferme(global_position)


## L'objet a-t-il une action propre (allumer, lire) ?
func a_usage() -> bool:
	return texte_lecture != "" or sur_utiliser.is_valid()


## Le porteur (main VR ou point devant la caméra) tient l'objet.
func saisir(nouveau_porteur: Node3D, garder_pose := false) -> void:
	if tenu:
		if porteur == nouveau_porteur:
			return
		# Passage d'une main à l'autre
		if porteur != null and is_instance_valid(porteur) and porteur.has_method("relacher_objet"):
			porteur.relacher_objet(self)
		tenu = false
	# Un objet tenu est forcément visible et utilisable.
	if not actif:
		activer_objet(true)
	tenu = true
	deplace = true
	porteur = nouveau_porteur
	_vers_monde()
	freeze = true
	collision_layer = 0
	collision_mask = 0
	if garder_pose:
		decalage = porteur.global_transform.affine_inverse() * global_transform
	else:
		decalage = Transform3D(Basis(), Vector3.ZERO)
	_historique.clear()
	if note_id != "" and texte_lecture != "":
		Jeu.ajouter_note(note_id, titre_lecture, texte_lecture)
	if DRAPEAUX_PRISE.has(id_objet):
		Jeu.poser(DRAPEAUX_PRISE[id_objet])
	quand_saisi()
	Sons.jouer("sfx_papier" if texte_lecture != "" else "sfx_clic", global_position, -10.0)


## La main vient d'être recalée (suivi revenu, v38) : plus d'élan calculé sur l'ancienne position.
func rebaser() -> void:
	_historique.clear()


func quand_saisi() -> void:
	pass


func lacher(avec_elan := true) -> void:
	if not tenu:
		return
	tenu = false
	porteur = null
	collision_layer = COUCHE
	collision_mask = 1 | 2 | 4
	freeze = false
	var v := Vector3.ZERO
	if avec_elan and _historique.size() >= 2:
		var a0: Array = _historique[0]
		var a1: Array = _historique[_historique.size() - 1]
		var dt: float = a1[1] - a0[1]
		if dt > 0.001:
			v = (a1[0] - a0[0]) / dt
	linear_velocity = v.limit_length(2.5)
	angular_velocity = Vector3.ZERO
	sleeping = false
	quand_lache()
	Jeu.demander_sauvegarde()


func quand_lache() -> void:
	pass


func _vers_monde() -> void:
	var monde := get_tree().get_first_node_in_group("objets_monde")
	if monde != null and get_parent() != monde:
		reparent(monde, true)


func _physics_process(delta: float) -> void:
	if tenu and porteur != null and is_instance_valid(porteur):
		_reappliquer = 0
		global_transform = porteur.global_transform * decalage
		_historique.append([global_position, Jeu.temps()])
		if _historique.size() > 6:
			_historique.pop_front()
		return
	if _reappliquer > 0:
		# Le moteur physique peut resynchroniser un corps tout juste créé :
		# on réapplique la position voulue pendant quelques images.
		_reappliquer -= 1
		global_transform = _cible_tp
	# Vitesse juste avant l'étape physique : c'est elle qui fait le bruit si l'objet cogne.
	_vitesse_prec = Vector3.ZERO if freeze else linear_velocity
	_minuteur += delta
	if _minuteur > 1.0:
		_minuteur = 0.0
		if actif and not consomme and est_perdu(false):
			recuperer()
			if essentiel:
				Jeu.dire("Objet replacé à son point de récupération.")


func dans_limites(p: Vector3) -> bool:
	# Chaque décor après la chambre dit lui-même où s'arrêtent ses lieux (v31 : méthode générique).
	if is_instance_valid(Jeu.niveau) and Jeu.niveau.has_method("dans_limites"):
		return Jeu.niveau.dans_limites(p)
	var dans_chambre := p.x > LIMITES_MIN.x and p.x < LIMITES_MAX.x and p.y > LIMITES_MIN.y and p.y < LIMITES_MAX.y and p.z > LIMITES_MIN.z and p.z < LIMITES_MAX.z
	var dans_couloir := p.x > LIMITES_COULOIR_MIN.x and p.x < LIMITES_COULOIR_MAX.x and p.y > LIMITES_COULOIR_MIN.y and p.y < LIMITES_COULOIR_MAX.y and p.z > LIMITES_COULOIR_MIN.z and p.z < LIMITES_COULOIR_MAX.z
	return dans_chambre or dans_couloir


## strict : rappel manuel, on rapporte aussi les objets tombés au sol ou glissés sous un meuble.
func est_perdu(strict: bool) -> bool:
	if tenu or consomme or not actif or range_ceinture:
		return false
	var p := global_position
	if not dans_limites(p):
		return true
	if strict and deplace and p.y < 0.35:
		return true
	return false


## Déplace l'objet immobile à un endroit précis.
func teleporter(t: Transform3D) -> void:
	freeze = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = t
	_cible_tp = t
	_reappliquer = 3


func recuperer() -> void:
	if tenu or range_ceinture:
		return
	_vers_monde()
	teleporter(ancre_secours)
	# L'objet n'est plus à sa place d'origine : sa nouvelle position est sauvegardée.
	deplace = true
	Jeu.demander_sauvegarde()


## L'objet disparaît dans un logement (pile dans la lampe, fusible dans le panneau...).
func consommer() -> void:
	if tenu and porteur != null and porteur.has_method("relacher_objet"):
		porteur.relacher_objet(self)
	tenu = false
	porteur = null
	consomme = true
	freeze = true
	visible = false
	collision_layer = 0
	collision_mask = 0
	Jeu.demander_sauvegarde()


func activer_objet(oui: bool) -> void:
	actif = oui
	visible = oui and not consomme
	collision_layer = COUCHE if oui and not consomme else 0


## Action de la gâchette ou de la touche F avec l'objet en main.
func utiliser() -> void:
	if sur_utiliser.is_valid():
		sur_utiliser.call()
		return
	if texte_lecture != "":
		Jeu.lire(titre_lecture, texte_lecture)


func etat_sauvegarde() -> Dictionary:
	var t := global_transform if not (tenu or range_ceinture) else ancre_secours
	var q := t.basis.get_rotation_quaternion()
	return {
		"pos": [t.origin.x, t.origin.y, t.origin.z],
		"rot": [q.x, q.y, q.z, q.w],
		"actif": actif,
		"consomme": consomme,
		"deplace": deplace or tenu or range_ceinture,
	}


func restaurer(d: Dictionary) -> void:
	if d.get("consomme", false):
		consommer()
		return
	activer_objet(bool(d.get("actif", actif)))
	if d.get("deplace", false):
		var p: Array = d.get("pos", [])
		var r: Array = d.get("rot", [])
		if p.size() == 3 and r.size() == 4:
			_vers_monde()
			teleporter(Transform3D(Basis(Quaternion(r[0], r[1], r[2], r[3]).normalized()), Vector3(p[0], p[1], p[2])))
			deplace = true
			if not dans_limites(global_position):
				recuperer()
