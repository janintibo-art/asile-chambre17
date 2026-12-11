class_name LampeUV
extends Objet
## Lampe d'inspection UV : fonctionne avec la pile de l'horloge (B01).

## Le message du miroir n'apparaît que dans ce cône, le même que celui du faisceau visible.
const ANGLE_FAISCEAU := 24.0

var a_pile := false
var allumee := false
var faisceau: SpotLight3D
var lentille: MeshInstance3D
var voyant: MeshInstance3D
var _mat_lentille_off: Material
var _mat_lentille_on: Material


func construire() -> void:
	id_objet = "UV01"
	nom = "Lampe UV"
	essentiel = true
	accepte = ["B01"]
	point_reception = Vector3(0, 0, 0.04)
	mass = 0.4
	var corps := Fab.cylindre(self, 0.022, 0.16, Vector3(0, 0, 0.01), Fab.simple("lampe_corps", Color("#2a2d2f"), 0.5, 0.3), Vector3(90, 0, 0))
	corps.name = "Corps"
	var tete := Fab.cylindre(self, 0.032, 0.04, Vector3(0, 0, -0.085), Fab.simple("lampe_tete", Color("#3b3f42"), 0.35, 0.7), Vector3(90, 0, 0))
	tete.name = "Tete"
	_mat_lentille_off = Fab.simple("lentille_off", Color("#2b2140"), 0.2, 0.0)
	_mat_lentille_on = Fab.emissif("lentille_on", Color("#7b3cff"), 4.0)
	lentille = Fab.cylindre(self, 0.026, 0.004, Vector3(0, 0, -0.106), _mat_lentille_off, Vector3(90, 0, 0))
	voyant = Fab.boite(self, Vector3(0.008, 0.004, 0.012), Vector3(0, 0.022, 0.02), Fab.simple("voyant_off", Color("#333333")))
	Fab.texte(self, "UV", Vector3(0, 0.0225, 0.05), 24, 0.0008, Vector3(-90, 0, 0), Color("#c9c3b0"))
	var cs := CollisionShape3D.new()
	var forme := BoxShape3D.new()
	forme.size = Vector3(0.065, 0.065, 0.2)
	cs.shape = forme
	cs.position = Vector3(0, 0, -0.01)
	add_child(cs)
	faisceau = SpotLight3D.new()
	faisceau.light_color = Color("#8a4dff")
	faisceau.light_energy = 3.0
	faisceau.spot_range = 1.8
	faisceau.spot_angle = ANGLE_FAISCEAU
	faisceau.spot_attenuation = 1.2
	faisceau.shadow_enabled = false
	faisceau.position = Vector3(0, 0, -0.11)
	faisceau.visible = false
	add_child(faisceau)


func invite(tenu_main: Objet) -> String:
	if tenu_main != null and tenu_main != self and peut_recevoir(tenu_main):
		return "Mettre la pile dans la lampe"
	return "Prendre : Lampe UV"


func peut_recevoir(o: Objet) -> bool:
	return o != null and o.id_objet == "B01" and not a_pile


func recevoir(o: Objet) -> void:
	if not peut_recevoir(o):
		return
	o.consommer()
	installer_pile(true)


func installer_pile(avec_son: bool) -> void:
	a_pile = true
	Jeu.poser("uv_alimentee")
	if avec_son:
		Sons.jouer("sfx_pile", global_position)
		Jeu.dire("La pile s'enclenche dans la lampe.")


func a_usage() -> bool:
	return true


func utiliser() -> void:
	if not a_pile:
		Sons.jouer("sfx_clic", global_position, -4.0)
		Jeu.dire("Pile manquante")
		return
	allumer(not allumee)


func allumer(oui: bool) -> void:
	allumee = oui and a_pile
	faisceau.visible = allumee
	lentille.material_override = _mat_lentille_on if allumee else _mat_lentille_off
	voyant.material_override = Fab.emissif("voyant_on", Color("#f2f2f2"), 2.0) if allumee else Fab.simple("voyant_off", Color("#333333"))
	Sons.jouer("sfx_clic", global_position, -2.0, 1.3)


func direction() -> Vector3:
	return -global_transform.basis.z


func bout() -> Vector3:
	return global_transform * Vector3(0, 0, -0.11)
