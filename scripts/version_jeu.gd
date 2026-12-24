class_name VersionJeu
extends RefCounted
## Quelle version du jeu est-ce ? (v62) Le numéro est écrit à la main dans project.godot
## (application/config/version) et repris dans export_presets.cfg ; le commit est écrit par la
## compilation GitHub juste avant l'export (application/config/commit, vide sur un poste local).


static func numero() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "?"))


## Les 7 premiers caractères du commit, ou « N/A » si le jeu n'a pas été compilé par GitHub.
static func commit() -> String:
	var c := str(ProjectSettings.get_setting("application/config/commit", "")).strip_edges()
	return c.left(7) if c != "" else "N/A"


static func texte() -> String:
	return "Version %s (%s)" % [numero(), "commit " + commit() if commit() != "N/A" else "version de travail"]
