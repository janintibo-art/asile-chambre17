extends SceneTree
## Résumé par lieu des mesures seconde par seconde (v50, recette L6-60 / L6-61) : lit un ou
## plusieurs fichiers mesures_<date>.csv écrits par le jeu (réglage « Mesures de performance »
## ou --mesures) et écrit, à côté du premier, zones_<nom>.csv au format du gabarit Mesures.csv
## du dossier du chapitre 6. Rien n'est inventé : une colonne sans donnée reste vide ou N/A.
##
##   godot --headless --path . -s outils/mesures/resume_zones.gd -- mesures_xxx.csv [autres.csv]
##         [--commit=abc1234] [--plateforme="Quest 3"] [--rendu="Mobile"] [--prefixe=sortie_]
##
## Lignes écartées : secondes « WARMUP_ », menu ouvert, lieu inconnu, et secondes où le casque
## affiche plus de deux fois sa fréquence (casque retiré : le jeu tourne à vide).
## Les centiles d'un lieu sont la moyenne, pondérée par les images, de ceux de chaque seconde
## (le fichier par seconde ne garde pas chaque image) : c'est écrit dans « Observations ».

const ENTETE := "Commit;Plateforme;Rendu;Résolution;Cible Hz;Zone;Scénario;Durée s;FPS moyen;Frame p95 ms;Frame p99 ms;CPU ms;GPU ms;Images perdues;Draw calls;Triangles;Mémoire Mo;Observations"


func _initialize() -> void:
	var fichiers: Array = []
	var commit := ""
	var plateforme := ""
	var rendu := ""
	var prefixe := "sortie_"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--commit="):
			commit = a.substr(9)
		elif a.begins_with("--plateforme="):
			plateforme = a.substr(13)
		elif a.begins_with("--rendu="):
			rendu = a.substr(8)
		elif a.begins_with("--prefixe="):
			prefixe = a.substr(10)
		elif not a.begins_with("--"):
			fichiers.append(a)
	if fichiers.is_empty():
		printerr("Donner au moins un fichier mesures_<date>.csv.")
		quit(2)
		return
	var lignes := resumer(fichiers, prefixe)
	if lignes.is_empty():
		printerr("Aucune seconde exploitable pour les lieux « %s… »." % prefixe)
		quit(1)
		return
	var sortie: String = (fichiers[0] as String).get_base_dir().path_join("zones_" + (fichiers[0] as String).get_file())
	var f := FileAccess.open(sortie, FileAccess.WRITE)
	if f == null:
		printerr("Impossible d'écrire " + sortie)
		quit(1)
		return
	f.store_buffer(PackedByteArray([0xEF, 0xBB, 0xBF]))
	f.store_line(ENTETE)
	for l in lignes:
		var d: Dictionary = l
		f.store_line(";".join(PackedStringArray([commit, plateforme if plateforme != "" else d["profil"], rendu, d["resolution"], d["cible"], d["zone"], d["scenario"],
			_n(d["duree"], 0), _n(d["fps"], 1), _n(d["p95"]), _n(d["p99"]), _n(d["cpu"]), d["gpu"], str(d["lentes"]), str(d["appels"]), str(d["primitives"]), _n(d["memoire"], 0), d["observations"]])))
	f.close()
	print("écrit : " + sortie)
	quit(0)


static func _n(v: float, decimales := 2) -> String:
	return String.num(v, decimales).replace(".", ",")


static func _f(t: String) -> float:
	return float(t.strip_edges().replace(",", ".")) if t.strip_edges() not in ["", "N/A"] else NAN


## Une ligne par lieu (dans l'ordre de première apparition), à partir des fichiers par seconde.
static func resumer(fichiers: Array, prefixe: String) -> Array:
	var zones := {}
	var ordre: Array = []
	for chemin in fichiers:
		var f := FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			continue
		var cols := Array(f.get_line().trim_prefix("\ufeff").split(";"))
		while not f.eof_reached():
			var t := f.get_line()
			if t.strip_edges() == "":
				continue
			var v := Array(t.split(";"))
			if v.size() < cols.size():
				continue
			var r := {}
			for i in cols.size():
				r[cols[i]] = v[i]
			var zone: String = r.get("zone", "")
			if not zone.begins_with(prefixe) or zone == prefixe or str(r.get("etape", "")).begins_with("WARMUP_") or r.get("menu", "non") == "oui":
				continue
			var hz := _f(r.get("xr_hz", ""))
			var fps := _f(r.get("fps", ""))
			if not is_nan(hz) and hz > 0.0 and not is_nan(fps) and fps > 2.0 * hz:
				continue
			var nom := zone.trim_prefix(prefixe)
			if not zones.has(nom):
				ordre.append(nom)
				zones[nom] = {"zone": nom, "profil": r.get("profil", ""), "resolution": r.get("resolution_oeil", ""), "hz": hz, "duree": 0.0, "images": 0.0, "p95": 0.0, "p99": 0.0,
					"cpu": 0.0, "n_cpu": 0, "gpu": 0.0, "n_gpu": 0, "lentes": 0, "appels": 0, "primitives": 0, "memoire": 0.0, "combat": false}
			var z: Dictionary = zones[nom]
			var n := _f(r.get("images", "0"))
			z["duree"] += _f(r.get("fenetre_s", "1"))
			z["images"] += n
			z["p95"] += _f(r.get("image_p95_ms", "0")) * n
			z["p99"] += _f(r.get("image_p99_ms", "0")) * n
			var cpu := _f(r.get("cpu_jeu_ms", ""))
			if not is_nan(cpu):
				z["cpu"] += cpu
				z["n_cpu"] += 1
			var gpu := _f(r.get("gpu_ms", ""))
			if not is_nan(gpu) and gpu > 0.0:
				z["gpu"] += gpu
				z["n_gpu"] += 1
			z["lentes"] += int(_f(r.get("images_lentes", "0")))
			z["appels"] = maxi(z["appels"], int(_f(r.get("appels_dessin", "0"))))
			z["primitives"] = maxi(z["primitives"], int(_f(r.get("primitives", "0"))))
			z["memoire"] = maxf(z["memoire"], _f(r.get("memoire_mo", "0")))
			z["combat"] = z["combat"] or str(r.get("etape", "")).contains("combat")
	var lignes: Array = []
	for nom in ordre:
		var z: Dictionary = zones[nom]
		var images: float = maxf(z["images"], 1.0)
		lignes.append({"zone": nom, "profil": z["profil"], "resolution": z["resolution"],
			"cible": "" if is_nan(z["hz"]) or z["hz"] <= 0.0 else str(roundi(z["hz"])),
			"scenario": "Combat" if z["combat"] else ("Atelier (rencontre possible)" if nom == "atelier" else "Exploration"),
			"duree": z["duree"], "fps": z["images"] / maxf(z["duree"], 0.001), "p95": z["p95"] / images, "p99": z["p99"] / images,
			"cpu": z["cpu"] / maxf(z["n_cpu"], 1), "gpu": "N/A" if z["n_gpu"] == 0 else _n(z["gpu"] / z["n_gpu"]),
			"lentes": z["lentes"], "appels": z["appels"], "primitives": z["primitives"], "memoire": z["memoire"],
			"observations": "%d s ; centiles = moyenne des secondes" % roundi(z["duree"])})
	return lignes
