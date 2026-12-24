class_name Qualite
extends RefCounted
## Profils de qualité de l'image (v63, audit de la v61, points A04 et A05).
## « qualite » est exactement l'image de la v62, et reste le réglage de départ sur les trois
## versions : un autre choix ne se fait qu'après des mesures. Seul le joueur change de profil, jamais
## le jeu tout seul. La luminosité ne fait pas partie des profils.
##
## Chaque réglage avancé vaut « profil » (suivre le profil) ou une valeur à lui : on peut donc
## comparer une seule chose à la fois. Pour les essais, sans rien écrire dans les réglages :
##   -- --qualite=equilibre [--msaa=2x] [--effets=moderes] [--ombres=reduites] [--echelle=85]

const PROFILS := {
	"confort": {"msaa": "2x", "effets": "reduits", "ombres": "reduites", "echelle": "85"},
	"equilibre": {"msaa": "2x", "effets": "moderes", "ombres": "completes", "echelle": "100"},
	"qualite": {"msaa": "4x", "effets": "complets", "ombres": "completes", "echelle": "100"},
}
## Réglage avancé : [clé dans Jeu.reglages, valeurs possibles].
const AVANCES := {
	"msaa": ["qualite_msaa", ["profil", "non", "2x", "4x"]],
	"effets": ["qualite_effets", ["profil", "reduits", "moderes", "complets"]],
	"ombres": ["qualite_ombres", ["profil", "reduites", "completes"]],
	"echelle": ["qualite_echelle", ["profil", "70", "85", "100"]],
}
const MSAA := {"non": Viewport.MSAA_DISABLED, "2x": Viewport.MSAA_2X, "4x": Viewport.MSAA_4X}
## Les lumières de ce groupe ne font de l'ombre qu'avec les ombres complètes, sur PC. Sans elles, on
## a les ombres de la version Quest.
const GROUPE_OMBRES := "ombre_facultative"

## Ce que l'image utilise en ce moment (vide tant que rien n'a été appliqué).
static var applique := {}


## Les choix demandés au lancement ; vide sans argument, une valeur inconnue est ignorée.
static func choix_forces(args: PackedStringArray) -> Dictionary:
	var r := {}
	for a in args:
		if a.begins_with("--qualite=") and PROFILS.has(a.substr(10)):
			r["profil"] = a.substr(10)
		for cle in AVANCES:
			var debut := "--%s=" % cle
			if a.begins_with(debut) and (AVANCES[cle][1] as Array).has(a.substr(debut.length())):
				r[cle] = a.substr(debut.length())
	return r


## Le profil et la valeur de chaque réglage : ceux du lancement, sinon ceux du joueur. Un profil
## demandé au lancement ne garde pas les réglages avancés du joueur.
static func choisir(reglages: Dictionary, forces: Dictionary) -> Dictionary:
	var profil := str(forces.get("profil", reglages.get("qualite", "qualite")))
	if not PROFILS.has(profil):
		profil = "qualite"
	var r := {"profil": profil}
	for cle in AVANCES:
		var v := "profil" if forces.has("profil") else str(reglages.get(AVANCES[cle][0], "profil"))
		v = str(forces.get(cle, v))
		r[cle] = PROFILS[profil][cle] if v == "profil" else v
	return r


## Règle l'environnement, la vue et les ombres. Rend vrai si quelque chose a changé.
static func appliquer(choix: Dictionary, e: Environment, vp: Viewport, xr: XRInterface, en_vr: bool, mobile: bool) -> bool:
	regler_effets(e, choix["effets"], en_vr, mobile)
	vp.msaa_3d = MSAA[choix["msaa"]]
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED if en_vr or mobile else Viewport.SCREEN_SPACE_AA_FXAA
	var echelle := float(choix["echelle"]) / 100.0
	if en_vr:
		# Le casque reçoit des images plus petites : pas d'étape de mise à l'échelle dans le jeu, qui
		# ferait perdre au Quest son affichage en une seule passe.
		if xr != null and not is_equal_approx(float(xr.get("render_target_size_multiplier")), echelle):
			xr.set("render_target_size_multiplier", echelle)
	else:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR if mobile or echelle >= 1.0 else Viewport.SCALING_3D_MODE_FSR
		vp.scaling_3d_scale = echelle
	if not mobile:
		vp.positional_shadow_atlas_size = 4096 if choix["ombres"] == "completes" else 2048
	regler_ombres(vp, choix["ombres"], mobile)
	var change := applique != choix
	applique = choix.duplicate()
	return change


## complets : l'image de la v62. moderes : sans les effets les plus lourds. reduits : aucun en VR,
## seulement la lueur des lampes sur écran. La version Quest n'en a jamais eu.
static func regler_effets(e: Environment, niveau: String, en_vr: bool, mobile: bool) -> void:
	var pc := not mobile
	var complets := niveau == "complets"
	e.glow_enabled = pc and (niveau != "reduits" or not en_vr)
	e.ssao_enabled = pc and (complets or (niveau == "moderes" and not en_vr))
	var lourds := pc and complets and not en_vr
	e.ssil_enabled = lourds
	e.ssr_enabled = lourds
	e.volumetric_fog_enabled = lourds


static func regler_ombres(racine: Node, niveau: String, mobile: bool) -> void:
	if not racine.is_inside_tree():
		return
	for l in racine.get_tree().get_nodes_in_group(GROUPE_OMBRES):
		(l as Light3D).shadow_enabled = niveau == "completes" and not mobile


## Une ligne pour les mesures : « equilibre (msaa 2x, effets moderes, ombres completes, echelle 100) ».
static func resume(choix: Dictionary) -> String:
	if choix.is_empty():
		return "N/A"
	return "%s (msaa %s, effets %s, ombres %s, echelle %s)" % [choix["profil"], choix["msaa"], choix["effets"], choix["ombres"], choix["echelle"]]
