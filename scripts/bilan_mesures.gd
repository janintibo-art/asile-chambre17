class_name BilanMesures
extends RefCounted
## Bilan des mesures par lieu (v63, audit de la v61, points A04 à A06) : toutes les images d'un lieu
## ensemble, avec leurs vrais centiles, dans les colonnes de la grille de l'audit. Les durées sont
## rangées par pas de 0,05 ms : la mémoire ne grandit pas avec le temps de jeu.

const ENTETE := "Version;Commit;Plateforme;Moteur;Qualité;Chapitre;Zone;Scénario;Durée s;Hz réel;Résolution œil/écran;FPS moteur;p50 ms;p95 ms;p99 ms;GPU p50 ms;GPU p95 ms;GPU p99 ms;Images lentes;Appels dessin;Primitives;VRAM Mio;Reprojection runtime;Inconfort/observations;Résultat"
const PAS := 0.05
## Au-delà de 200 ms, tout va dans la dernière case.
const CASES := 4000
## L'audit demande au moins 30 s par lieu.
const DUREE_MIN := 30.0
## Marge demandée au processeur graphique : 15 % du temps d'une image.
const PART_GPU := 0.85
## Un casque ou la synchronisation verticale cale les images sur sa période, avec un léger
## tremblement : le p95 est donc jugé avec 10 % de tolérance.
const TOLERANCE := 1.1

var lieux := {}


func vider() -> void:
	lieux.clear()


## cle : [chapitre, zone, étape du parcours ou ""]. Les temps GPU nuls ne sont pas des mesures.
func noter(cle: Array, durees: Array, gpu: Array, duree_s: float, lentes: int, appels: int, primitives: int, video: float) -> void:
	if not lieux.has(cle):
		lieux[cle] = {"images": _cases(), "gpu": _cases(), "n": 0, "n_gpu": 0, "duree": 0.0, "lentes": 0, "appels": 0, "primitives": 0, "video": 0.0}
	var l: Dictionary = lieux[cle]
	for d in durees:
		l["images"][_case(float(d))] += 1
		l["n"] += 1
	for g in gpu:
		if float(g) > 0.0:
			l["gpu"][_case(float(g))] += 1
			l["n_gpu"] += 1
	l["duree"] += duree_s
	l["lentes"] += lentes
	l["appels"] = maxi(l["appels"], appels)
	l["primitives"] = maxi(l["primitives"], primitives)
	l["video"] = maxf(l["video"], video)


static func _cases() -> Array:
	var c := []
	c.resize(CASES)
	c.fill(0)
	return c


static func _case(ms: float) -> int:
	return clampi(int(ms / PAS), 0, CASES - 1)


## Le centile p (0 à 1), au milieu de sa case ; -1 sans aucune valeur.
static func centile(cases: Array, n: int, p: float) -> float:
	if n <= 0:
		return -1.0
	var rang := maxi(1, ceili(p * n))
	var vus := 0
	for i in cases.size():
		vus += cases[i]
		if vus >= rang:
			return (i + 0.5) * PAS
	return -1.0


## Le temps d'une image est-il tenu ? Cible de travail de l'audit, pas une preuve de confort : les
## images réellement montrées par le casque se lisent dans ses outils.
static func resultat(duree: float, hz: float, p95: float, gpu95: float) -> String:
	if duree < DUREE_MIN:
		return "trop court (moins de %d s)" % int(DUREE_MIN)
	if hz <= 0.0:
		return "fréquence inconnue"
	var budget := 1000.0 / hz
	if gpu95 > budget or p95 > 1.5 * budget:
		return "budget dépassé"
	if gpu95 < 0.0:
		return "GPU non mesuré"
	if gpu95 <= PART_GPU * budget and p95 <= TOLERANCE * budget:
		return "budget tenu"
	return "à surveiller"


## entete5 : version, commit, plateforme, moteur, qualité.
func lignes(entete5: Array, hz: float, resolution: String) -> Array:
	var r := []
	for cle in lieux:
		var l: Dictionary = lieux[cle]
		var v := []
		for p in [0.5, 0.95, 0.99]:
			v.append(centile(l["images"], l["n"], p))
		for p in [0.5, 0.95, 0.99]:
			v.append(centile(l["gpu"], l["n_gpu"], p))
		var champs := entete5.duplicate()
		champs.append_array([cle[0], cle[1], cle[2] if cle[2] != "" else "Jeu", _n(l["duree"], 0), _n(hz, 1) if hz > 0.0 else "N/A", resolution, _n(l["n"] / maxf(l["duree"], 0.001), 1)])
		champs.append_array(v.map(func(x): return _n(x)))
		champs.append_array([l["lentes"] if hz > 0.0 else "N/A", l["appels"], l["primitives"], _n(l["video"], 0), "à relever dans le casque" if str(entete5[2]) != "PC écran" else "", "", resultat(l["duree"], hz, v[1], v[4])])
		r.append(";".join(PackedStringArray(champs.map(func(x): return str(x).replace(";", ",")))))
	return r


func ecrire(chemin: String, entete5: Array, hz: float, resolution: String) -> void:
	if lieux.is_empty():
		return
	var f := FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		push_warning("Mesures : impossible d'écrire %s" % chemin)
		return
	# Marque d'ordre des octets : Excel lit alors bien les accents.
	f.store_buffer(PackedByteArray([0xEF, 0xBB, 0xBF]))
	f.store_line(ENTETE)
	for l in lignes(entete5, hz, resolution):
		f.store_line(l)
	f.close()


static func _n(v: float, decimales := 2) -> String:
	return "N/A" if v < 0.0 else String.num(v, decimales).pad_decimals(decimales).replace(".", ",")
