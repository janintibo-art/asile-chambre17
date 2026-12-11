extends SceneTree
## Écrit licences/GODOT_COPYRIGHT.txt : licence MIT de Godot Engine, liste des
## composants tiers du moteur et textes de leurs licences, tirés du moteur lui-même.
## À relancer quand on change de version de Godot :
##   godot --headless --path . --script res://outils/licences/extraire.gd
## Autre fichier de sortie : ajouter -- <chemin> à la fin.

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var sortie := args[0] if args.size() > 0 else ProjectSettings.globalize_path("res://licences/GODOT_COPYRIGHT.txt")
	var t := "Godot Engine %s : licence et composants tiers\n" % Engine.get_version_info()["string"]
	t += "=".repeat(60) + "\n\n" + Engine.get_license_text() + "\n\n"
	t += "Composants tiers inclus dans le moteur\n" + "-".repeat(60) + "\n\n"
	for c in Engine.get_copyright_info():
		t += "%s\n" % c["name"]
		for p in c["parts"]:
			for cr in p["copyright"]:
				t += "  Copyright %s\n" % cr
			t += "  Licence : %s\n" % p["license"]
		t += "\n"
	t += "\nTextes des licences\n" + "-".repeat(60) + "\n\n"
	var infos: Dictionary = Engine.get_license_info()
	for nom in infos:
		t += "%s\n\n%s\n\n" % [nom, infos[nom]]
	# Fichier lu sous Windows : BOM UTF-8 et fins de ligne CRLF.
	t = t.strip_edges() + "\n"
	t = t.replace("\r\n", "\n").replace("\n", "\r\n")
	var f := FileAccess.open(sortie, FileAccess.WRITE)
	if f == null:
		printerr("impossible d'écrire : ", sortie)
		quit(1)
		return
	f.store_buffer(PackedByteArray([0xEF, 0xBB, 0xBF]))
	f.store_string(t)
	f.close()
	print("écrit : ", sortie, " (", t.length(), " caractères)")
	quit()
