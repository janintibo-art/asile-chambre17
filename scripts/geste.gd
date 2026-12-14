class_name Geste
extends RefCounted
## Geste à la main en VR sur une pièce articulée : tiroir ou cadre sur glissière,
## porte ou cache sur charnière. La main saisit la poignée, la pièce suit la main
## le long de son axe, puis finit sa course vers l'état le plus proche quand on lâche.
## La gâchette à distance garde son action habituelle (aide pour jouer assis).

enum Type { GLISSIERE, CHARNIERE }

const ELOIGNEMENT_MAX := 0.35
const PART_SON := 0.15

var piece: Node3D
var bouton: Interactif
var type := Type.GLISSIERE
var propriete := NodePath("position:z")
var ferme := 0.0
var ouvert := 0.0
## Glissière : direction de la propriété croissante ; charnière : axe de rotation.
## Exprimé dans le repère du parent de la pièce.
var axe_local := Vector3(0, 0, 1)
## Poignée, dans le repère de la pièce : un point, ou un segment si poignee_b est donné.
var poignee := Vector3.ZERO
var poignee_b = null
var rayon := 0.10
## Part de la course au-delà de laquelle la pièce finit ouverte quand on la lâche.
var seuil := 0.5
## Indications près de la poignée (fermée, ouverte, bloquée).
var invite_ouvrir := ""
var invite_fermer := ""
var invite_bloque := ""
## Le geste est-il proposé ? (false : rien à saisir, la main prend les objets proches)
var disponible: Callable
## La pièce est-elle bloquée ? (verrou, vis) : elle tremble et sur_bloque est appelé.
var verrouille: Callable
var sur_bloque: Callable
## Appelé quand la pièce arrive au bout, avec l'état final (true = ouverte).
var sur_fin: Callable
var son := ""
var son_db := 0.0
var son_hauteur := 1.0
var duree_max := 0.45

var tenue := false
var main: Object = null
var _v0 := 0.0
var _ancre := Vector3.ZERO
var _son_joue := false
var _etait_ouvert := false
var _en_butee := false


func _init(p: Node3D = null, t := Type.GLISSIERE) -> void:
	piece = p
	type = t
	if p is Interactif:
		bouton = p


## Ajoute le geste à une pièce interactive : les mains le trouvent par le groupe « gestes ».
static func sur(b: Interactif, t := Type.GLISSIERE) -> Geste:
	var g := Geste.new(b, t)
	b.geste = g
	b.add_to_group("gestes")
	return g


## Poignée libre la plus proche de p, à portée de main, ou null.
## La portée de chaque poignée suit le réglage « Distance de prise » (10 cm = normale).
static func a_portee(arbre: SceneTree, p: Vector3) -> Geste:
	var meilleur: Geste = null
	var dmin := INF
	var facteur := float(Jeu.reglages["distance_prise"]) / 10.0
	for n in arbre.get_nodes_in_group("gestes"):
		if not (n is Interactif):
			continue
		var g: Geste = (n as Interactif).geste
		if g == null or not g.est_disponible():
			continue
		var d := g.distance(p)
		if d < g.rayon * facteur and d < dmin:
			dmin = d
			meilleur = g
	return meilleur


func texte_invite() -> String:
	if est_verrouille():
		return invite_bloque
	return invite_fermer if progression() >= 0.5 else invite_ouvrir


func valeur() -> float:
	return float(piece.get_indexed(propriete))


func regler(v: float) -> void:
	piece.set_indexed(propriete, v)


## 0 = fermée, 1 = ouverte.
func progression() -> float:
	if is_equal_approx(ouvert, ferme):
		return 0.0
	return clampf((valeur() - ferme) / (ouvert - ferme), 0.0, 1.0)


func est_disponible() -> bool:
	if piece == null or not is_instance_valid(piece) or not piece.is_inside_tree() or not piece.is_visible_in_tree():
		return false
	if disponible.is_valid():
		return disponible.call()
	return bouton == null or not bouton.desactive


func est_verrouille() -> bool:
	return verrouille.is_valid() and verrouille.call()


func point_poignee() -> Vector3:
	return piece.global_transform * poignee


func distance(p: Vector3) -> float:
	var a := piece.global_transform * poignee
	if poignee_b == null:
		return p.distance_to(a)
	var b: Vector3 = piece.global_transform * (poignee_b as Vector3)
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _axe_monde() -> Vector3:
	var parent := piece.get_parent() as Node3D
	var base := parent.global_basis if parent != null else Basis()
	return (base * axe_local).normalized()


func _vecteur_charniere(p: Vector3) -> Vector3:
	var a := _axe_monde()
	var v := p - piece.global_position
	return v - a * v.dot(a)


## La main saisit la poignée. Renvoie false si la pièce est bloquée (elle tremble).
func commencer(p: Vector3, par: Object = null) -> bool:
	if est_verrouille():
		_secouer()
		if sur_bloque.is_valid():
			sur_bloque.call()
		return false
	arreter_animation(piece)
	tenue = true
	main = par
	_v0 = valeur()
	_etait_ouvert = progression() >= 0.5
	_son_joue = false
	_en_butee = false
	if type == Type.GLISSIERE:
		_ancre = p
	else:
		_ancre = _vecteur_charniere(p)
	return true


## La main bouge : la pièce suit. Renvoie le déplacement fait (fraction de la course)
## et indique si la pièce vient d'arriver en butée, pour les vibrations.
func suivre(p: Vector3) -> Dictionary:
	var res := {"mouvement": 0.0, "butee": false, "lache": false}
	if not tenue:
		return res
	if distance(p) > ELOIGNEMENT_MAX:
		res.lache = true
		return res
	var cible := _v0
	if type == Type.GLISSIERE:
		cible = _v0 + (p - _ancre).dot(_axe_monde())
	else:
		var v := _vecteur_charniere(p)
		if v.length() < 0.05 or _ancre.length() < 0.05:
			return res
		cible = _v0 + rad_to_deg(_ancre.signed_angle_to(v, _axe_monde()))
	var bas := minf(ferme, ouvert)
	var haut := maxf(ferme, ouvert)
	var borne := clampf(cible, bas, haut)
	var avant := valeur()
	regler(borne)
	var course := absf(ouvert - ferme)
	res.mouvement = absf(borne - avant) / maxf(course, 1e-6)
	var butee := borne != cible
	res.butee = butee and not _en_butee and res.mouvement > 0.0
	_en_butee = butee
	if not _son_joue and son != "" and absf(borne - _v0) / maxf(course, 1e-6) > PART_SON:
		_son_joue = true
		Sons.jouer(son, piece.global_position, son_db, son_hauteur)
	return res


## La main lâche : la pièce finit sa course, puis sur_fin donne l'état final.
func finir() -> void:
	if not tenue:
		return
	tenue = false
	main = null
	var vers_ouvert := progression() >= seuil
	if not _son_joue and son != "" and vers_ouvert != _etait_ouvert:
		Sons.jouer(son, piece.global_position, son_db, son_hauteur)
	var but := ouvert if vers_ouvert else ferme
	var reste := absf(but - valeur()) / maxf(absf(ouvert - ferme), 1e-6)
	if reste < 0.001:
		regler(but)
		_terminer(vers_ouvert)
		return
	var tw := animation(piece)
	tw.tween_property(piece, propriete, but, 0.08 + duree_max * reste).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_terminer.bind(vers_ouvert))


## Le geste est interrompu (menu ouvert, joueur sonné, fin du chapitre) : la pièce revient à
## l'état qu'elle avait quand la main l'a prise. Rien n'est déclenché : une porte entrouverte
## ne s'ouvre pas, la grosse boîte à moitié tirée ne tombe pas (v20).
func annuler() -> void:
	if not tenue:
		return
	tenue = false
	main = null
	var but := ouvert if _etait_ouvert else ferme
	var reste := absf(but - valeur()) / maxf(absf(ouvert - ferme), 1e-6)
	if reste < 0.001:
		regler(but)
		_terminer(_etait_ouvert)
		return
	var tw := animation(piece)
	tw.tween_property(piece, propriete, but, 0.08 + duree_max * reste).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_terminer.bind(_etait_ouvert))


func _terminer(vers_ouvert: bool) -> void:
	# L'animation de fin est terminée : la suite (sons, énigme) peut lancer la sienne.
	if piece.has_meta("animation_geste"):
		piece.remove_meta("animation_geste")
	if sur_fin.is_valid():
		sur_fin.call(vers_ouvert)


func _secouer() -> void:
	var v := valeur()
	var amp := 0.004 if type == Type.GLISSIERE else 1.2
	if ouvert < ferme:
		amp = -amp
	var tw := animation(piece)
	tw.tween_property(piece, propriete, v + amp, 0.05)
	tw.tween_property(piece, propriete, v, 0.08)


## Une seule animation à la fois par pièce : la nouvelle remplace l'ancienne.
static func animation(n: Node) -> Tween:
	arreter_animation(n)
	var tw := n.create_tween()
	n.set_meta("animation_geste", tw)
	return tw


## Une animation lancée par animation(n) est-elle encore en train de jouer ?
static func animation_en_cours(n: Node) -> bool:
	if not n.has_meta("animation_geste"):
		return false
	var tw = n.get_meta("animation_geste")
	return tw is Tween and (tw as Tween).is_valid()


static func arreter_animation(n: Node) -> void:
	if n.has_meta("animation_geste"):
		var tw = n.get_meta("animation_geste")
		if tw is Tween and (tw as Tween).is_valid():
			(tw as Tween).kill()
		n.remove_meta("animation_geste")
