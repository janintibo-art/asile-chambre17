class_name ModeleAdversaire
extends Node3D
## L'apparence animée d'un adversaire du sous-sol (v35) : le modèle GLB (squelette, maillage,
## animations nommées) fait par outils/modeles/adversaires.py. Il ne fait que montrer : les
## états, la portée et les dégâts restent dans Rencontre et CombatManager.
## Si le modèle manque ou est incomplet, creer() rend null et le décor garde les volumes
## simples des versions précédentes (secours).

const D41 := "res://modeles/d41.glb"
const G41 := "res://modeles/g41.glb"
## v49 : le Veilleur G-61 du chapitre 6.
const G61 := "res://modeles/g61.glb"
## v54 : la Souche D-71 et l'Entretien G-71 du chapitre 7.
const D71 := "res://modeles/d71.glb"
const G71 := "res://modeles/g71.glb"
const ANIMS := {
	D41: ["attente", "marche", "apparition", "anticipation", "attaque", "recuperation", "impact", "neutralise", "retrait"],
	G41: ["veille", "reveil", "balayage", "preparation", "attaque", "recuperation", "impact", "desactivation", "neutralise"],
	G61: ["veille", "deplacement", "retour", "signal", "anticipation", "attaque", "recuperation", "impact", "arret", "neutralise"],
	D71: ["attente", "deplacement", "signal", "anticipation", "attaque", "recuperation", "impact", "calme", "neutralise"],
	G71: ["veille", "deplacement", "retour", "signal", "anticipation", "attaque", "recuperation", "impact", "arret", "neutralise"],
}
const BOUCLES := ["attente", "marche", "veille", "balayage", "deplacement", "retour"]
## Animations qui restent sur leur dernière pose (pas de retour au repos).
const FIGEES := ["anticipation", "neutralise", "retrait", "desactivation", "preparation", "signal", "arret", "calme"]
const FONDU := 0.18

## Pour les essais : un chemin forcé (par exemple introuvable) remplace celui demandé.
static var chemin_force := ""

var chemin := ""
var lecteur: AnimationPlayer
var squelette: Skeleton3D
var courante := ""
## L'animation de fond (boucle ou pose figée) vers laquelle revient une animation brève.
var fond := ""
var historique: Array = []
## Animation à jouer quand l'animation brève en cours se termine (puis retour au fond).
var suivante := ""


## Le modèle prêt à l'emploi, ou null s'il ne peut pas servir (fichier absent, animation manquante).
static func creer(chemin_modele: String) -> ModeleAdversaire:
	var c := chemin_force if chemin_force != "" else chemin_modele
	if not ResourceLoader.exists(c):
		return null
	var scene = load(c)
	if not scene is PackedScene:
		return null
	var racine: Node = (scene as PackedScene).instantiate()
	var m := ModeleAdversaire.new()
	m.chemin = chemin_modele
	m.add_child(racine)
	m.lecteur = racine.find_children("*", "AnimationPlayer", true, false).front() if not racine.find_children("*", "AnimationPlayer", true, false).is_empty() else null
	m.squelette = racine.find_children("*", "Skeleton3D", true, false).front() if not racine.find_children("*", "Skeleton3D", true, false).is_empty() else null
	if m.lecteur == null or m.squelette == null:
		m.free()
		return null
	for n in ANIMS.get(chemin_modele, []):
		if not m.lecteur.has_animation(n):
			m.free()
			return null
	for n in BOUCLES:
		if m.lecteur.has_animation(n):
			m.lecteur.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	m.lecteur.animation_finished.connect(m._fini)
	m.name = "Modele"
	return m


## Les maillages du modèle prennent les couches de rendu de leur salle.
func regler_couches(couches: int) -> void:
	for mi in find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).layers = couches


## Joue une animation. duree > 0 : elle est accélérée ou ralentie pour durer ce temps.
## Une animation brève (impact, attaque...) revient ensuite à l'animation de fond.
func jouer(nom: String, duree := -1.0, puis := "") -> void:
	if lecteur == null or not lecteur.has_animation(nom):
		return
	var vitesse := 1.0
	var longueur := lecteur.get_animation(nom).length
	if duree > 0.0 and longueur > 0.0:
		vitesse = longueur / duree
	if BOUCLES.has(nom) or FIGEES.has(nom):
		fond = nom
	courante = nom
	suivante = puis
	_noter(nom)
	lecteur.play(nom, FONDU, vitesse)


## Historique borné (v49, recette L6-54 : journaux bornés).
const MAX_HISTORIQUE := 128


func _noter(nom: String) -> void:
	historique.append(nom)
	while historique.size() > MAX_HISTORIQUE:
		historique.pop_front()


## Vitesse de lecture en plus de celle de jouer() (v36 : la marche suit la vitesse réelle).
func regler_vitesse(f: float) -> void:
	if lecteur != null:
		lecteur.speed_scale = f


func vitesse() -> float:
	return lecteur.speed_scale if lecteur != null else 1.0


## Où en est l'animation en cours (secondes), pour caler les pas.
func position_animation() -> float:
	if lecteur == null or lecteur.current_animation == "":
		return 0.0
	return lecteur.current_animation_position


## Pose finale d'une animation, sans la jouer (relecture d'une partie : rien ne se rejoue).
func poser_fin(nom: String) -> void:
	if lecteur == null or not lecteur.has_animation(nom):
		return
	fond = nom
	courante = nom
	lecteur.play(nom)
	lecteur.seek(lecteur.get_animation(nom).length, true)
	lecteur.pause()


func _fini(nom: StringName) -> void:
	if String(nom) == courante and suivante != "":
		var s := suivante
		suivante = ""
		courante = s
		_noter(s)
		lecteur.play(s, FONDU)
		return
	if String(nom) == courante and not FIGEES.has(courante) and fond != "" and fond != courante:
		courante = fond
		lecteur.play(fond, FONDU)


## Fixe un nœud (signal, œil, voyant) à un os : il suit ses mouvements.
func attacher(noeud: Node3D, os: String) -> void:
	var i := squelette.find_bone(os)
	if i < 0:
		return
	var a := BoneAttachment3D.new()
	a.name = "Attache_" + os
	a.bone_name = os
	squelette.add_child(a)
	# t : place du nœud dans le repère du modèle (celui de son ancien parent, l'adversaire).
	var t := noeud.transform
	if noeud.get_parent() != null:
		noeud.get_parent().remove_child(noeud)
	a.add_child(noeud)
	var s := Transform3D.IDENTITY
	var n: Node = squelette
	while n != null and n != self:
		if n is Node3D:
			s = (n as Node3D).transform * s
		n = n.get_parent()
	noeud.transform = (s * squelette.get_bone_global_rest(i)).affine_inverse() * t


## Plus d'animation (fin, arrêt, adversaire caché) : rien ne tourne pour rien.
func arreter() -> void:
	if lecteur != null:
		lecteur.pause()


func nombre_triangles() -> int:
	var n := 0
	for mi in find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh
		if mesh == null:
			continue
		for s in mesh.get_surface_count():
			var idx = mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
			n += (idx.size() if idx != null else (mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return n
