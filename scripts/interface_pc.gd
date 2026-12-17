class_name InterfacePC
extends CanvasLayer
## Interface sur écran : viseur, invites, sous-titres, lecture agrandie, carnet et menus.

var joueur: JoueurPC
var menu: Menu
var principal: Node

var racine: Control
var viseur: Control
var invite: Label
var en_main: Label
var sous_titres: Label
var boite_sous_titres: PanelContainer
var message: Label
var lecture: PanelContainer
var lecture_titre: Label
var lecture_texte: Label
var lecture_defil: ScrollContainer
var lecture_aide: Label
var panneau_menu: PanelContainer
var onglets: HBoxContainer
var contenu: VBoxContainer
var ecran: PanelContainer
var ecran_contenu: VBoxContainer
## v50 : le texte de l'écran (titre, rapport) défile si le cadre dépasserait HAUT_MAX_ECRAN
## (très grand texte, long rapport) ; les boutons restent toujours visibles en dessous.
var ecran_defil: ScrollContainer
var ecran_texte: VBoxContainer
var ecran_boutons: Container
const HAUT_MAX_ECRAN := 880.0
var noir: ColorRect
## Voile des gags (nausée, coup sur la tête) : sous les sous-titres, qui restent lisibles.
var voile: ColorRect
var logo: TextureRect
var aide_touches: Label
var _fin_sous_titre := 0.0
var _fin_message := 0.0
var _rafraichir := 0.0


## Manette utilisée en dernier (v18) : aides et invites en boutons de manette,
## et dans les menus un bouton a toujours le focus (croix ou stick pour choisir, A pour valider).
var manette := false
var _boutons_contenu: Array = []
var _boutons_ecran: Array = []
var _index_focus := 0
const AIDE_CLAVIER := "ZQSD / WASD : marcher   •   E ou clic : prendre / utiliser\nF : utiliser l'objet tenu   •   R : lire   •   G : lâcher\nClic droit maintenu : tourner l'objet   •   Tab : carnet   •   Échap : menu\nF11 : plein écran"


func _init(j: JoueurPC, m: Menu, p: Node) -> void:
	joueur = j
	menu = m
	principal = p


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	# Une manette branchée au démarrage : aides de la manette tout de suite.
	_manette_au_demarrage.call_deferred()
	Input.joy_connection_changed.connect(_sur_manette_branchee)
	racine = Control.new()
	racine.set_anchors_preset(Control.PRESET_FULL_RECT)
	racine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	racine.theme = _theme()
	add_child(racine)

	viseur = ColorRect.new()
	viseur.color = Color(1, 1, 1, 0.75)
	viseur.size = Vector2(4, 4)
	viseur.set_anchors_preset(Control.PRESET_CENTER)
	viseur.position = -viseur.size / 2
	viseur.mouse_filter = Control.MOUSE_FILTER_IGNORE
	racine.add_child(viseur)

	invite = _label(22, HORIZONTAL_ALIGNMENT_CENTER)
	invite.set_anchors_preset(Control.PRESET_CENTER)
	invite.offset_left = -400
	invite.offset_right = 400
	invite.offset_top = 22
	invite.offset_bottom = 60
	racine.add_child(invite)

	en_main = _label(18, HORIZONTAL_ALIGNMENT_LEFT)
	en_main.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	en_main.offset_left = 24
	en_main.offset_top = -64
	en_main.offset_right = 900
	en_main.offset_bottom = -20
	racine.add_child(en_main)

	aide_touches = _label(15, HORIZONTAL_ALIGNMENT_RIGHT)
	aide_touches.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	aide_touches.offset_left = -520
	aide_touches.offset_right = -20
	aide_touches.offset_top = 16
	aide_touches.offset_bottom = 120
	aide_touches.modulate = Color(1, 1, 1, 0.55)
	aide_touches.text = AIDE_CLAVIER
	racine.add_child(aide_touches)

	boite_sous_titres = PanelContainer.new()
	boite_sous_titres.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	boite_sous_titres.offset_left = -560
	boite_sous_titres.offset_right = 560
	boite_sous_titres.offset_top = -170
	boite_sous_titres.offset_bottom = -90
	boite_sous_titres.add_theme_stylebox_override("panel", _style(Color(0, 0, 0, 0.6), 8))
	boite_sous_titres.mouse_filter = Control.MOUSE_FILTER_IGNORE
	racine.add_child(boite_sous_titres)
	sous_titres = _label(24, HORIZONTAL_ALIGNMENT_CENTER)
	sous_titres.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	boite_sous_titres.add_child(sous_titres)
	boite_sous_titres.visible = false

	message = _label(22, HORIZONTAL_ALIGNMENT_CENTER)
	message.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	message.offset_left = -600
	message.offset_right = 600
	message.offset_top = -240
	message.offset_bottom = -180
	message.modulate = Color(1.0, 0.93, 0.78)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.visible = false
	racine.add_child(message)

	lecture = PanelContainer.new()
	lecture.set_anchors_preset(Control.PRESET_CENTER)
	lecture.offset_left = -380
	lecture.offset_right = 380
	lecture.offset_top = -260
	lecture.offset_bottom = 260
	lecture.add_theme_stylebox_override("panel", _style(Color("#d8cfb5"), 4, 28))
	racine.add_child(lecture)
	var vl := VBoxContainer.new()
	vl.add_theme_constant_override("separation", 16)
	lecture.add_child(vl)
	lecture_titre = _label(26, HORIZONTAL_ALIGNMENT_LEFT)
	lecture_titre.modulate = Color("#2a2318")
	vl.add_child(lecture_titre)
	# Un long texte (licences, grand texte) défile à la molette au lieu de déborder.
	lecture_defil = ScrollContainer.new()
	lecture_defil.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lecture_defil.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vl.add_child(lecture_defil)
	lecture_texte = _label(22, HORIZONTAL_ALIGNMENT_LEFT)
	lecture_texte.modulate = Color("#1b1712")
	lecture_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lecture_texte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lecture_texte.custom_minimum_size = Vector2(680, 0)
	lecture_defil.add_child(lecture_texte)
	lecture_aide = _label(16, HORIZONTAL_ALIGNMENT_RIGHT)
	lecture_aide.text = "R, E ou Échap : fermer"
	lecture_aide.modulate = Color("#5a5040")
	vl.add_child(lecture_aide)
	lecture.visible = false

	panneau_menu = PanelContainer.new()
	panneau_menu.set_anchors_preset(Control.PRESET_CENTER)
	panneau_menu.offset_left = -470
	panneau_menu.offset_right = 470
	panneau_menu.offset_top = -330
	panneau_menu.offset_bottom = 330
	panneau_menu.add_theme_stylebox_override("panel", _style(Color(0.05, 0.065, 0.065, 0.94), 6, 22))
	racine.add_child(panneau_menu)
	var vm := VBoxContainer.new()
	vm.add_theme_constant_override("separation", 14)
	panneau_menu.add_child(vm)
	onglets = HBoxContainer.new()
	onglets.add_theme_constant_override("separation", 6)
	vm.add_child(onglets)
	var defil := ScrollContainer.new()
	defil.size_flags_vertical = Control.SIZE_EXPAND_FILL
	defil.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	defil.follow_focus = true
	vm.add_child(defil)
	contenu = VBoxContainer.new()
	contenu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	contenu.add_theme_constant_override("separation", 8)
	defil.add_child(contenu)
	panneau_menu.visible = false
	# La lecture ouverte depuis le menu (carnet, crédits) passe devant le panneau.
	racine.move_child(lecture, panneau_menu.get_index())

	ecran = PanelContainer.new()
	ecran.set_anchors_preset(Control.PRESET_CENTER)
	ecran.offset_left = -420
	ecran.offset_right = 420
	ecran.offset_top = -230
	ecran.offset_bottom = 230
	ecran.add_theme_stylebox_override("panel", _style(Color(0.04, 0.05, 0.05, 0.92), 6, 30))
	racine.add_child(ecran)
	ecran_contenu = VBoxContainer.new()
	ecran_contenu.add_theme_constant_override("separation", 14)
	ecran.add_child(ecran_contenu)
	ecran.visible = false

	noir = ColorRect.new()
	noir.color = Color(0, 0, 0, 1)
	noir.set_anchors_preset(Control.PRESET_FULL_RECT)
	noir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	racine.add_child(noir)
	# Le noir des fondus passe sous les sous-titres, les messages, le carnet et la lecture :
	# ils restent lisibles pendant un fondu (fin du chapitre), comme en VR.
	racine.move_child(noir, boite_sous_titres.get_index())

	logo = TextureRect.new()
	logo.texture = load("res://images/logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.set_anchors_preset(Control.PRESET_CENTER_TOP)
	logo.offset_left = -330
	logo.offset_right = 330
	logo.offset_top = 36
	logo.offset_bottom = 466
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo.visible = false
	racine.add_child(logo)
	racine.move_child(ecran, racine.get_child_count() - 1)

	Jeu.sous_titre.connect(_sur_sous_titre)
	Jeu.message.connect(_sur_message)
	Jeu.lecture.connect(ouvrir_lecture)
	Jeu.reglages_changes.connect(_appliquer_reglages)
	_appliquer_reglages()


func _theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 20
	var b := _style(Color(0.18, 0.22, 0.21, 0.95), 4, 10)
	t.set_stylebox("normal", "Button", b)
	t.set_stylebox("hover", "Button", _style(Color(0.78, 0.66, 0.42, 0.95), 4, 10))
	t.set_stylebox("pressed", "Button", _style(Color(0.6, 0.5, 0.3, 0.95), 4, 10))
	# Bouton choisi à la manette ou au clavier : un cadre doré bien visible.
	var f := _style(Color(0.78, 0.66, 0.42, 0.16), 4, 10)
	f.set_border_width_all(3)
	f.border_color = Color(0.95, 0.8, 0.45)
	t.set_stylebox("focus", "Button", f)
	t.set_color("font_hover_color", "Button", Color(0.08, 0.07, 0.05))
	t.set_color("font_color", "Button", Color(0.92, 0.92, 0.9))
	return t


func _style(c: Color, rayon := 6, marge := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(rayon)
	s.content_margin_left = marge
	s.content_margin_right = marge
	s.content_margin_top = marge * 0.6
	s.content_margin_bottom = marge * 0.6
	return s


func _label(taille: int, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", taille)
	l.horizontal_alignment = align
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 4 if align != HORIZONTAL_ALIGNMENT_LEFT or taille < 20 else 0)
	return l


func _appliquer_reglages() -> void:
	var t := float(Jeu.reglages["taille_texte"])
	sous_titres.add_theme_font_size_override("font_size", int(24 * t))
	message.add_theme_font_size_override("font_size", int(22 * t))
	lecture_texte.add_theme_font_size_override("font_size", int(22 * t))
	invite.add_theme_font_size_override("font_size", int(22 * t))
	if not Jeu.reglages["sous_titres"]:
		boite_sous_titres.visible = false


func _process(delta: float) -> void:
	var t := Jeu.temps()
	if ecran.visible and ecran_defil != null and is_instance_valid(ecran_defil):
		var sd := Manette.stick(true).y
		if sd != 0.0:
			ecran_defil.scroll_vertical += int(sd * 900.0 * delta)
	if lecture_ouverte():
		var v := Manette.stick(true).y
		var v2 := Manette.stick(false).y
		if absf(v2) > absf(v):
			v = v2
		if v != 0.0:
			lecture_defil.scroll_vertical += int(v * 900.0 * delta)
	# Les sous-titres suivent une voix qui ne s'arrête pas quand le carnet est ouvert :
	# ils s'effacent d'après le temps réel (v20). Les messages du jeu attendent, eux.
	if boite_sous_titres.visible and Jeu.temps_reel() > _fin_sous_titre:
		boite_sous_titres.visible = false
	if message.visible and t > _fin_message:
		message.visible = false
	var libre := not menu_ouvert() and not lecture_ouverte() and not ecran_bloquant()
	viseur.visible = libre
	aide_touches.visible = not ecran_bloquant()
	var inv := joueur.invite() if libre else ""
	invite.text = (("A : " if manette else "E : ") + inv) if inv != "" else ""
	var o := joueur.tenu
	if o != null and libre:
		var actions := []
		var f := "X : " if manette else "F : "
		if o is LampeUV:
			actions.append(f + ("éteindre" if (o as LampeUV).allumee else "allumer"))
		elif o.libelle_usage != "":
			actions.append(f + o.libelle_usage)
		if o.texte_lecture != "":
			actions.append("Y : lire" if manette else "R : lire")
		actions.append("B : lâcher" if manette else "G : lâcher")
		actions.append("LB + stick droit : tourner" if manette else "clic droit : tourner")
		en_main.text = "En main : %s   —   %s" % [o.nom, "   ".join(actions)]
	else:
		en_main.text = ""
	if menu_ouvert() and menu.page == "aides":
		_rafraichir -= delta
		if _rafraichir <= 0.0:
			_rafraichir = 1.0
			_remplir_menu()


## Repère si l'on joue au clavier et à la souris, ou à la manette (sans rien consommer).
func _input(e: InputEvent) -> void:
	Manette.noter(e)
	if not manette and Manette.vient_de_la_manette(e):
		passer_manette(true)
	elif manette and Manette.vient_du_clavier(e):
		passer_manette(false)


## Manette débranchée (v20) : s'il n'en reste aucune, les aides repassent au clavier.
func _sur_manette_branchee(_appareil: int, branchee: bool) -> void:
	if not branchee and manette and Input.get_connected_joypads().is_empty():
		passer_manette(false)


func _manette_au_demarrage() -> void:
	if Input.get_connected_joypads().size() > 0:
		passer_manette(true)


func passer_manette(oui: bool) -> void:
	manette = oui
	aide_touches.text = Manette.AIDE if oui else AIDE_CLAVIER
	if lecture_ouverte():
		lecture_aide.text = _aide_lecture(lecture_texte.text)
	if oui:
		_donner_focus()


## Le bouton choisi garde le focus quand le menu se reconstruit (après un réglage).
func _donner_focus() -> void:
	if not manette:
		return
	var b: Control = null
	if ecran_bloquant():
		if not _boutons_ecran.is_empty():
			b = _boutons_ecran[0]
	elif menu_ouvert() and not _boutons_contenu.is_empty():
		b = _boutons_contenu[clampi(_index_focus, 0, _boutons_contenu.size() - 1)]
	if b != null and is_instance_valid(b):
		b.grab_focus.call_deferred()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventJoypadButton and (e as InputEventJoypadButton).pressed:
		if _bouton_manette((e as InputEventJoypadButton).button_index):
			get_viewport().set_input_as_handled()
		return
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	var k := (e as InputEventKey).physical_keycode
	if k == KEY_F11:
		Jeu.regler("plein_ecran", not bool(Jeu.reglages["plein_ecran"]))
		get_viewport().set_input_as_handled()
		return
	if ecran_bloquant():
		return
	if lecture_ouverte() and (k == KEY_R or k == KEY_E or k == KEY_ESCAPE):
		fermer_lecture()
		get_viewport().set_input_as_handled()
		return
	match k:
		KEY_ESCAPE:
			if menu_ouvert():
				fermer_menu()
			else:
				ouvrir_menu("partie")
			get_viewport().set_input_as_handled()
		KEY_TAB:
			if menu_ouvert():
				fermer_menu()
			else:
				ouvrir_menu("carnet")
			get_viewport().set_input_as_handled()
		KEY_H:
			if not menu_ouvert():
				ouvrir_menu("aides")
				get_viewport().set_input_as_handled()


## Boutons de la manette pour les menus et la lecture. Renvoie true si le bouton a servi.
func bouton_manette(b: JoyButton) -> bool:
	return _bouton_manette(b)


func _bouton_manette(b: JoyButton) -> bool:
	if ecran_bloquant():
		return false
	if lecture_ouverte():
		if b in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_Y, JOY_BUTTON_START]:
			fermer_lecture()
			return true
		return false
	match b:
		JOY_BUTTON_START:
			if menu_ouvert():
				fermer_menu()
			else:
				ouvrir_menu("partie")
			return true
		JOY_BUTTON_BACK:
			if menu_ouvert():
				fermer_menu()
			else:
				ouvrir_menu("carnet")
			return true
		JOY_BUTTON_B:
			if menu_ouvert():
				if menu.page == "mains" or menu.page == "enquete":
					menu.changer_page("confort" if menu.page == "mains" else "carnet")
					_remplir_menu()
				else:
					fermer_menu()
				return true
		JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:
			if menu_ouvert():
				changer_onglet(1 if b == JOY_BUTTON_RIGHT_SHOULDER else -1)
				return true
	return false


## Onglet suivant (1) ou précédent (-1) du menu.
func changer_onglet(sens: int) -> void:
	var ids := []
	for o in menu.onglets():
		ids.append(o[0])
	var i: int = ids.find(menu.onglet_actif())
	if i < 0:
		i = 0
	menu.changer_page(ids[posmod(i + sens, ids.size())])
	_index_focus = 0
	_remplir_menu()
	Sons.jouer_ui("sfx_clic", -10.0)


func _sur_sous_titre(texte: String, duree: float) -> void:
	if not Jeu.reglages["sous_titres"]:
		return
	sous_titres.text = texte
	boite_sous_titres.visible = true
	_fin_sous_titre = Jeu.temps_reel() + duree


## Efface le sous-titre et le message en cours (à l'ouverture d'un écran d'accueil ou de fin).
func effacer_textes() -> void:
	boite_sous_titres.visible = false
	message.visible = false


func _sur_message(texte: String, duree: float) -> void:
	message.text = texte
	message.visible = true
	_fin_message = Jeu.temps() + duree


# --- Lecture --------------------------------------------------------------------

func ouvrir_lecture(titre: String, texte: String) -> void:
	lecture_titre.text = titre
	lecture_texte.text = texte
	lecture_defil.scroll_vertical = 0
	lecture_aide.text = _aide_lecture(texte)
	lecture.visible = true
	Sons.jouer_ui("sfx_papier", -10.0)


func _aide_lecture(texte: String) -> String:
	if manette:
		return ("Stick : faire défiler    " if texte.length() > 500 else "") + "B : fermer"
	return ("Molette : faire défiler    " if texte.length() > 500 else "") + "R, E ou Échap : fermer"


func fermer_lecture() -> void:
	lecture.visible = false


func lecture_ouverte() -> bool:
	return lecture.visible


# --- Menu -------------------------------------------------------------------------

func menu_ouvert() -> bool:
	return panneau_menu.visible


func ecran_bloquant() -> bool:
	return ecran.visible


func basculer_menu() -> void:
	if menu_ouvert():
		fermer_menu()
	else:
		ouvrir_menu("carnet")


func ouvrir_menu(page: String) -> void:
	fermer_lecture()
	menu.changer_page(page)
	panneau_menu.visible = true
	Jeu.en_pause = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_index_focus = 0
	_remplir_menu()
	Sons.jouer_ui("sfx_papier", -12.0)


func fermer_menu() -> void:
	panneau_menu.visible = false
	Jeu.en_pause = false
	if not ecran_bloquant():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _remplir_menu() -> void:
	for c in onglets.get_children():
		c.queue_free()
	for c in contenu.get_children():
		c.queue_free()
	for o in menu.onglets():
		var id: String = o[0]
		var b := Button.new()
		b.text = o[1]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if id == menu.onglet_actif():
			b.add_theme_stylebox_override("normal", _style(Color(0.45, 0.52, 0.48, 0.95), 4, 10))
		b.pressed.connect(func():
			menu.changer_page(id)
			_index_focus = 0
			_remplir_menu())
		onglets.add_child(b)
	_boutons_contenu = _poser(contenu, menu.entrees(), func(): _remplir_menu())
	_donner_focus()


## Pose les entrées ; renvoie les boutons dans l'ordre (pour le focus à la manette).
func _poser(parent: Container, entrees: Array, apres: Callable, largeur := 820) -> Array:
	var t := float(Jeu.reglages["taille_texte"])
	var boutons: Array = []
	for e in entrees:
		match e["type"]:
			"titre":
				var l := _label(int(24 * t), HORIZONTAL_ALIGNMENT_LEFT)
				l.text = e["texte"]
				l.modulate = Color(0.95, 0.85, 0.6)
				parent.add_child(l)
			"texte":
				var l2 := _label(int(19 * t), HORIZONTAL_ALIGNMENT_LEFT)
				l2.text = e["texte"]
				l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				l2.custom_minimum_size = Vector2(largeur, 0)
				parent.add_child(l2)
			"bouton":
				var b := Button.new()
				b.text = e["texte"]
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT
				b.add_theme_font_size_override("font_size", int(19 * t))
				var action: Callable = e["action"]
				var idx := boutons.size()
				b.pressed.connect(func():
					Sons.jouer_ui("sfx_clic", -8.0)
					_index_focus = idx
					action.call()
					if apres.is_valid():
						apres.call())
				parent.add_child(b)
				boutons.append(b)
			"reglage":
				var ligne := HBoxContainer.new()
				var l3 := _label(int(19 * t), HORIZONTAL_ALIGNMENT_LEFT)
				l3.text = e["texte"]
				l3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				ligne.add_child(l3)
				for k in 2:
					var bt := Button.new()
					bt.text = "−" if k == 0 else "+"
					bt.custom_minimum_size = Vector2(48, 0)
					bt.add_theme_font_size_override("font_size", int(19 * t))
					var act: Callable = e["moins"] if k == 0 else e["plus"]
					var idx2 := boutons.size()
					bt.pressed.connect(func():
						Sons.jouer_ui("sfx_clic", -8.0)
						_index_focus = idx2
						act.call()
						if apres.is_valid():
							apres.call())
					ligne.add_child(bt)
					boutons.append(bt)
				parent.add_child(ligne)
	return boutons


# --- Écrans d'accueil et de fin ----------------------------------------------------------

## suite : entrées en plus (titre, texte) placées entre le texte et les boutons.
func ouvrir_ecran(titre: String, texte: String, boutons: Array, avec_logo := false, suite: Array = []) -> void:
	fermer_lecture()
	fermer_menu()
	effacer_textes()
	for c in ecran_contenu.get_children():
		c.queue_free()
	logo.visible = avec_logo
	var largeur := 820
	if avec_logo:
		largeur = 560
		ecran.offset_left = -310
		ecran.offset_right = 310
		ecran.offset_top = 50
		ecran.offset_bottom = 60
	else:
		ecran.offset_left = -420
		ecran.offset_right = 420
		ecran.offset_top = -230
		ecran.offset_bottom = 230
	# Sans logo, un texte long (rapport de sortie) agrandit le cadre vers le haut et vers le bas.
	ecran.grow_vertical = Control.GROW_DIRECTION_END if avec_logo else Control.GROW_DIRECTION_BOTH
	var entrees := []
	if titre != "":
		entrees.append({"type": "titre", "texte": titre})
	if texte != "":
		entrees.append({"type": "texte", "texte": texte})
	entrees.append_array(suite)
	for b in boutons:
		entrees.append({"type": "bouton", "texte": b[0], "action": b[1]})
	# Texte d'un côté (il défile au besoin), boutons de l'autre ; plus de trois boutons : deux
	# colonnes (écrans de fin des derniers chapitres, v50).
	var textes := entrees.filter(func(e): return e["type"] != "bouton")
	var choix := entrees.filter(func(e): return e["type"] == "bouton")
	ecran_defil = ScrollContainer.new()
	ecran_defil.name = "Defilement"
	ecran_defil.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ecran_contenu.add_child(ecran_defil)
	ecran_texte = VBoxContainer.new()
	ecran_texte.add_theme_constant_override("separation", 14)
	ecran_texte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ecran_defil.add_child(ecran_texte)
	_poser(ecran_texte, textes, Callable(), largeur)
	if choix.size() > 3 and not avec_logo:
		var grille := GridContainer.new()
		grille.columns = 2
		grille.add_theme_constant_override("h_separation", 12)
		grille.add_theme_constant_override("v_separation", 10)
		ecran_boutons = grille
	else:
		var pile := VBoxContainer.new()
		pile.add_theme_constant_override("separation", 14)
		ecran_boutons = pile
	ecran_contenu.add_child(ecran_boutons)
	_boutons_ecran = _poser(ecran_boutons, choix, Callable(), largeur)
	if ecran_boutons is GridContainer:
		for b in _boutons_ecran:
			(b as Button).custom_minimum_size = Vector2((largeur - 12) / 2.0, 0)
			(b as Button).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ajuster_defilement()
	# Les textes à retour à la ligne ne connaissent leur hauteur qu'après la mise en page.
	ecran_texte.minimum_size_changed.connect(_ajuster_defilement)
	_ajuster_defilement.call_deferred()
	ecran.visible = true
	_donner_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Hauteur de la zone de texte : tout le texte s'il tient, sinon ce qui laisse le cadre sous
## HAUT_MAX_ECRAN (le reste défile : molette, glisser, stick droit de la manette).
func _ajuster_defilement() -> void:
	if ecran_defil == null or not is_instance_valid(ecran_defil):
		return
	var h_texte := ecran_texte.get_combined_minimum_size().y
	var h_boutons := ecran_boutons.get_combined_minimum_size().y
	# Marges du cadre (2 × 30) et séparation entre texte et boutons.
	var place := HAUT_MAX_ECRAN - h_boutons - 60.0 - 14.0
	ecran_defil.custom_minimum_size = Vector2(0, clampf(h_texte, 0.0, maxf(place, 120.0)))
	ecran_defil.scroll_vertical = 0


func fermer_ecran() -> void:
	ecran.visible = false
	logo.visible = false
	if not menu_ouvert():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# --- Fondus -------------------------------------------------------------------------------

func regler_fondu(v: float) -> void:
	noir.color.a = v
	noir.visible = v > 0.001


func fondre(de: float, vers: float, duree: float) -> void:
	var tw := create_tween()
	tw.tween_method(regler_fondu, de, vers, duree)


func clignement() -> void:
	pass


func regler_voile(v: float, couleur := Color.BLACK) -> void:
	if voile == null:
		voile = ColorRect.new()
		voile.set_anchors_preset(Control.PRESET_FULL_RECT)
		voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		racine.add_child(voile)
		racine.move_child(voile, boite_sous_titres.get_index())
	voile.color = Color(couleur.r, couleur.g, couleur.b, v)
	voile.visible = v > 0.001


## Étoiles qui tournent devant les yeux (sonné par la boîte), au-dessus du voile.
func etoiles(duree: float) -> void:
	var calque := Control.new()
	calque.name = "Etoiles"
	calque.set_anchors_preset(Control.PRESET_FULL_RECT)
	calque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	racine.add_child(calque)
	racine.move_child(calque, boite_sous_titres.get_index())
	var liste: Array = []
	for k in 5:
		var e := Polygon2D.new()
		e.polygon = Fab.points_etoile(26.0, 11.0)
		e.color = Color("#ffd84a")
		calque.add_child(e)
		liste.append(e)
	var tw := calque.create_tween()
	tw.tween_method(func(t: float): _placer_etoiles(calque, liste, t, duree), 0.0, duree, duree)
	tw.tween_callback(calque.queue_free)


func _placer_etoiles(calque: Control, liste: Array, t: float, duree: float) -> void:
	var centre := Vector2(calque.size.x / 2, calque.size.y * 0.3)
	var alpha := clampf((duree - t) / 1.2, 0.0, 1.0) * clampf(t / 0.3, 0.0, 1.0)
	for k in liste.size():
		var a := t * TAU * 0.55 + k * TAU / liste.size()
		var e: Polygon2D = liste[k]
		e.position = centre + Vector2(cos(a) * 190.0, sin(a) * 48.0)
		e.rotation = t * 2.0 + k
		var proche := 0.75 + 0.25 * sin(a)
		e.scale = Vector2.ONE * proche
		e.color.a = alpha * (0.55 + 0.45 * proche)
