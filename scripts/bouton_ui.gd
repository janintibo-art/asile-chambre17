class_name BoutonUI
extends Bouton
## Bouton des panneaux VR : visé par le rayon, activé à la gâchette.

var _fond: MeshInstance3D
var _mat: StandardMaterial3D
var _actif := false
var _etiquette: Label3D


func construire(texte: String, taille: Vector2, police: int, actif: bool) -> void:
	collision_layer = Interaction.MASQUE_UI
	add_to_group("ui")
	_actif = actif
	nom = texte
	_fond = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = taille
	_fond.mesh = q
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.no_depth_test = true
	_mat.render_priority = 51
	_fond.material_override = _mat
	_fond.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_fond)
	_etiquette = Label3D.new()
	_etiquette.text = texte
	_etiquette.font_size = police
	_etiquette.pixel_size = 0.0006
	_etiquette.no_depth_test = true
	_etiquette.render_priority = 53
	_etiquette.position = Vector3(0, 0, 0.001)
	_etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_etiquette.width = (taille.x - 0.02) / 0.0006
	add_child(_etiquette)
	forme_boite(Vector3(taille.x, taille.y, 0.01))
	survol(false)


func survol(oui: bool) -> void:
	if _mat == null:
		return
	if oui:
		_mat.albedo_color = Color(0.85, 0.72, 0.45, 0.95)
		_etiquette.modulate = Color(0.08, 0.07, 0.05)
	elif _actif:
		_mat.albedo_color = Color(0.45, 0.52, 0.48, 0.95)
		_etiquette.modulate = Color(1, 1, 1)
	else:
		_mat.albedo_color = Color(0.2, 0.24, 0.23, 0.95)
		_etiquette.modulate = Color(0.92, 0.92, 0.9)


func invite(_t: Objet) -> String:
	return ""
