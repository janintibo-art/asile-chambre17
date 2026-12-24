# Fabrique le décor de la cour du chapitre 7 en 3D (modèles et textures faits par le projet,
# sans droits tiers) : arbres, bancs, lampadaires, fontaine, haie, massif, fenêtres, gouttières,
# lierre, feuilles mortes, herbes, pavillon, mobilier des bâtiments (serre, kiosque, maintenance,
# relais), toit du refuge, plafonniers (v55).
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/cour.py
# Résultat : modeles/cour.glb, un objet par modèle, ses matériaux et textures dedans.
#
# Coordonnées écrites comme dans Godot (X vers l'est, Y vers le haut, Z vers le sud), en mètres.
# Chaque modèle est construit autour de son point de pose (au sol, au centre) ; scripts/cour.gd le
# place. Les collisions restent dans cour.gd (boîtes simples), indépendantes des modèles.
# Feuillages, lierre, feuilles mortes et herbes : cartes à découpe alpha (pas de transparence
# empilée), normales tournées vers l'extérieur du houppier pour un éclairage doux.

import math
import os

import bpy  # en premier : il rend bmesh et mathutils disponibles
import bmesh
import numpy as np
from mathutils import Vector

ICI = os.path.dirname(os.path.abspath(__file__))
SORTIE = os.path.normpath(os.path.join(ICI, "..", "..", "modeles", "cour.glb"))


# =========================================================================
# Textures peintes (numpy)
# =========================================================================

def bruit(n, echelle, graine):
	"""Bruit doux raccordable (agrandissement bilinéaire d'une grille aléatoire répétée)."""
	rng = np.random.default_rng(graine)
	k = max(2, n // echelle)
	petit = rng.random((k, k))
	x = np.arange(n) * k / n
	i = x.astype(int)
	f = x - i
	f = f * f * (3 - 2 * f)
	j = (i + 1) % k
	l1 = petit[i][:, i] * (1 - f)[None, :] + petit[i][:, j] * f[None, :]
	l2 = petit[j][:, i] * (1 - f)[None, :] + petit[j][:, j] * f[None, :]
	return l1 * (1 - f)[:, None] + l2 * f[:, None]


def fbm(n, graine, octaves=((64, 0.5), (24, 0.3), (8, 0.2))):
	return sum(bruit(n, e, graine + i * 7) * p for i, (e, p) in enumerate(octaves))


def image(nom, rgb, alpha=None):
	n = rgb.shape[0]
	img = bpy.data.images.new(nom, rgb.shape[1], n, alpha=alpha is not None)
	rgba = np.ones((n, rgb.shape[1], 4), dtype=np.float32)
	rgba[:, :, :3] = np.clip(rgb, 0, 1)
	if alpha is not None:
		rgba[:, :, 3] = np.clip(alpha, 0, 1)
		# Les pixels transparents prennent la couleur moyenne des feuilles : sans cela, les niveaux de
		# mipmap mélangent du noir et les bords des cartes paraissent sombres au loin.
		plein = rgba[:, :, 3] > 0.5
		if plein.any():
			rgba[~plein, :3] = rgba[plein, :3].mean(axis=0)
	img.pixels.foreach_set(rgba.ravel())
	img.pack()
	return img


def teinte(base, val):
	return np.array(base, dtype=np.float32)[None, None, :] * val[:, :, None]


def tex_ecorce():
	n = 512
	yy, xx = np.mgrid[0:n, 0:n]
	# Sillons verticaux irréguliers.
	ond = bruit(n, 16, 3)
	sillon = np.abs(np.sin((xx / n * 22 + ond * 4.0) * math.pi))
	sillon = np.clip(sillon * 1.4 - 0.3, 0, 1)
	taches = fbm(n, 11)
	mousse = np.clip(bruit(n, 48, 19) - 0.6, 0, 1) * 2.5
	val = 0.55 + 0.45 * sillon + (taches - 0.5) * 0.3
	rgb = teinte((0.36, 0.31, 0.26), val)
	m = np.clip(mousse, 0, 0.8)[:, :, None]
	rgb = rgb * (1 - m) + np.array((0.32, 0.36, 0.2))[None, None, :] * m * val[:, :, None]
	return image("ecorce", rgb)


def _feuille(rgba, cx, cy, l, w, angle, couleur, rng):
	n = rgba.shape[0]
	r = int(l) + 2
	x0, x1 = max(0, int(cx) - r), min(n, int(cx) + r)
	y0, y1 = max(0, int(cy) - r), min(n, int(cy) + r)
	if x1 <= x0 or y1 <= y0:
		return
	yy, xx = np.mgrid[y0:y1, x0:x1]
	dx, dy = xx - cx, yy - cy
	c, s = math.cos(angle), math.sin(angle)
	u = dx * c + dy * s
	v = -dx * s + dy * c
	# Feuille en amande : plus large près de la base, pointe au bout.
	t = np.clip((u / l + 1) / 2, 0, 1)
	largeur = w * np.sin(np.clip(t, 0.0, 1.0) * math.pi) ** 0.8
	dedans = (np.abs(u) <= l) & (np.abs(v) <= largeur)
	ombre = 0.75 + 0.25 * (1 - np.abs(v) / np.maximum(largeur, 1e-3))
	nervure = np.where(np.abs(v) < 0.8, 0.8, 1.0)
	col = np.array(couleur)[None, None, :] * (ombre * nervure)[:, :, None]
	zone = rgba[y0:y1, x0:x1]
	zone[dedans, :3] = col[dedans]
	zone[dedans, 3] = 1.0


def tex_feuillage(nom, graine, verts, densite=330, rayon=0.42, taille=(9, 18)):
	"""Touffe de feuilles sur fond transparent, plus dense au centre (bords déchiquetés)."""
	n = 512
	rng = np.random.default_rng(graine)
	rgba = np.zeros((n, n, 4), dtype=np.float32)
	# Rameaux.
	for _ in range(7):
		a = rng.uniform(0, 2 * math.pi)
		for k in range(int(n * rayon)):
			x = n / 2 + math.cos(a) * k
			y = n / 2 + math.sin(a) * k
			if 0 <= x < n and 0 <= y < n:
				rgba[int(y), int(x)] = (0.25, 0.2, 0.15, 1)
	for _ in range(densite):
		d = abs(rng.normal(0, rayon * n * 0.55))
		a = rng.uniform(0, 2 * math.pi)
		cx, cy = n / 2 + math.cos(a) * d, n / 2 + math.sin(a) * d
		base = np.array(verts[rng.integers(len(verts))]) * rng.uniform(0.8, 1.15)
		lum = 1.0 - min(1.0, d / (rayon * n)) * 0.25
		_feuille(rgba, cx, cy, rng.uniform(*taille), rng.uniform(4, 7), rng.uniform(0, 2 * math.pi), tuple(base * lum), rng)
	return image(nom, rgba[:, :, :3], rgba[:, :, 3])


def tex_feuilles_mortes():
	n = 512
	rng = np.random.default_rng(77)
	rgba = np.zeros((n, n, 4), dtype=np.float32)
	tons = [(0.55, 0.35, 0.16), (0.45, 0.28, 0.14), (0.62, 0.47, 0.2), (0.38, 0.27, 0.17), (0.5, 0.42, 0.25)]
	# Quatre cases : chaque carte au sol prend une case (rotation et taille variables dans Godot).
	for case in range(4):
		ox, oy = (case % 2) * n // 2, (case // 2) * n // 2
		for _ in range(26):
			cx = ox + rng.uniform(20, n / 2 - 20)
			cy = oy + rng.uniform(20, n / 2 - 20)
			_feuille(rgba, cx, cy, rng.uniform(10, 17), rng.uniform(6, 9), rng.uniform(0, 2 * math.pi), tons[rng.integers(5)], rng)
	return image("feuilles_mortes", rgba[:, :, :3], rgba[:, :, 3])


def tex_herbe():
	n = 256
	rng = np.random.default_rng(91)
	rgba = np.zeros((n, n, 4), dtype=np.float32)
	for _ in range(90):
		x0 = rng.uniform(10, n - 10)
		h = rng.uniform(0.45, 0.95) * n
		pente = rng.uniform(-0.35, 0.35)
		col = np.array((0.36, 0.42, 0.22)) * rng.uniform(0.7, 1.2)
		if rng.random() < 0.35:
			col = np.array((0.55, 0.5, 0.32)) * rng.uniform(0.8, 1.1)
		for k in range(int(h)):
			t = k / h
			x = x0 + pente * k + pente * k * t
			w = max(1, int(3 * (1 - t)))
			y = n - 1 - k
			for dx in range(-w, w + 1):
				xi = int(x + dx)
				if 0 <= xi < n:
					rgba[y, xi, :3] = col * (0.7 + 0.3 * t)
					rgba[y, xi, 3] = 1
	return image("herbe", rgba[:, :, :3], rgba[:, :, 3])


def tex_pierre(nom, base, graine, taches=0.6):
	n = 512
	f = fbm(n, graine)
	grain = bruit(n, 2, graine + 1)
	mousse = np.clip(bruit(n, 40, graine + 5) - 0.58, 0, 1) * 2.4 * taches
	coul = np.clip(bruit(n, 20, graine + 9) - 0.55, 0, 1) * 2.0 * taches
	val = 0.86 + (f - 0.5) * 0.35 + (grain - 0.5) * 0.12 - coul * 0.35
	rgb = teinte(base, val)
	m = np.clip(mousse, 0, 0.7)[:, :, None]
	rgb = rgb * (1 - m) + np.array((0.3, 0.34, 0.2))[None, None, :] * m
	return image(nom, rgb)


def tex_bois(nom, base, graine, lames=True):
	n = 512
	yy, xx = np.mgrid[0:n, 0:n]
	ond = bruit(n, 32, graine)
	veine = 0.5 + 0.5 * np.sin(yy / n * 90 + ond * 9 + np.sin(xx / n * 6.0) * 2)
	use = fbm(n, graine + 3)
	val = 0.75 + 0.18 * veine + (use - 0.5) * 0.4
	gris = np.clip(use - 0.45, 0, 1) * 1.2
	rgb = teinte(base, val)
	rgb = rgb * (1 - gris[:, :, None]) + np.array((0.45, 0.43, 0.4))[None, None, :] * gris[:, :, None] * val[:, :, None]
	if lames:
		rgb[(yy % 128) < 3] *= 0.45
	return image(nom, rgb)


def tex_metal(nom, base, graine, rouille=0.5):
	n = 512
	use = fbm(n, graine)
	ecl = np.clip(bruit(n, 6, graine + 1) - 0.8, 0, 1) * 5
	r = np.clip(bruit(n, 40, graine + 2) - 0.6, 0, 1) * 2.5 * rouille
	coul = np.clip(np.sin(np.arange(n) * 0.11)[None, :] * 0.5 + bruit(n, 6, graine + 4) - 1.0, 0, 1) * rouille
	rgb = teinte(base, 0.9 + (use - 0.5) * 0.25)
	e = np.clip(ecl, 0, 1)[:, :, None]
	rgb = rgb * (1 - e) + np.array((0.42, 0.42, 0.4))[None, None, :] * e
	rr = np.clip(r + coul, 0, 0.85)[:, :, None]
	rgb = rgb * (1 - rr) + np.array((0.38, 0.2, 0.1))[None, None, :] * rr
	return image(nom, rgb)


def tex_verre_arme():
	n = 256
	yy, xx = np.mgrid[0:n, 0:n]
	val = 0.9 + (bruit(n, 32, 5) - 0.5) * 0.25 + (yy / n) * 0.1
	fil = ((xx % 32) < 1) | ((yy % 32) < 1)
	rgb = teinte((0.7, 0.75, 0.74), val)
	rgb[fil] *= 0.55
	sale = np.clip(bruit(n, 16, 9) - 0.5, 0, 1)[:, :, None]
	rgb = rgb * (1 - sale * 0.5) + np.array((0.4, 0.38, 0.3)) * sale * 0.5
	return image("verre_arme", rgb)


def tex_vitre_ext():
	n = 256
	yy, xx = np.mgrid[0:n, 0:n]
	# Reflet de ciel : clair en haut, sombre en bas, quelques traînées.
	val = 0.25 + 0.55 * (1 - yy / n) ** 2 + (bruit(n, 64, 4) - 0.5) * 0.15
	trainee = np.clip(np.sin((xx + yy * 0.6) / n * 9) - 0.85, 0, 1) * 2
	rgb = teinte((0.55, 0.62, 0.66), val + trainee * 0.3)
	return image("vitre_ext", rgb)


def tex_enduit_sombre():
	n = 512
	f = fbm(n, 31)
	coul = np.clip(np.sin(np.arange(n) * 0.05)[None, :] * 0.4 + bruit(n, 8, 33) - 0.85, 0, 1)
	val = 0.8 + (f - 0.5) * 0.4 - coul * 0.4
	return image("enduit_pavillon", teinte((0.27, 0.26, 0.25), val))


def tex_ardoise():
	n = 512
	yy, xx = np.mgrid[0:n, 0:n]
	rang = yy // 32
	dec = (rang % 2) * 24
	case = ((xx + dec) // 48)
	rng = np.random.default_rng(5)
	var = rng.random((32, 32))[rang % 32, case % 32]
	val = 0.75 + var * 0.3 + (bruit(n, 16, 6) - 0.5) * 0.2
	val[(yy % 32) < 2] *= 0.5
	val[((xx + dec) % 48) < 1] *= 0.7
	return image("ardoise", teinte((0.24, 0.25, 0.27), val))


def tex_carton():
	n = 256
	val = 0.85 + (fbm(n, 61) - 0.5) * 0.35
	rgb = teinte((0.52, 0.41, 0.27), val)
	rgb[(np.mgrid[0:n, 0:n][0] % 128) < 6] = (0.62, 0.55, 0.4)
	return image("carton_cour", rgb)


def tex_terre():
	n = 256
	f = fbm(n, 71, ((32, 0.5), (8, 0.3), (2, 0.2)))
	return image("terre_massif", teinte((0.3, 0.25, 0.19), 0.7 + f * 0.5))


def tex_beige():
	if "plastique_beige" in bpy.data.images:
		return bpy.data.images["plastique_beige"]
	n = 256
	val = 0.92 + (fbm(n, 81) - 0.5) * 0.16
	return image("plastique_beige", teinte((0.78, 0.74, 0.62), val))


def tex_tole():
	n = 512
	yy, xx = np.mgrid[0:n, 0:n]
	ond = 0.75 + 0.25 * np.cos(xx / n * 2 * math.pi * 8)
	use = fbm(n, 91)
	r = np.clip(bruit(n, 24, 92) - 0.55, 0, 1) * 2.2
	coul = np.clip(bruit(n, 4, 93) - 0.75, 0, 1) * 2
	rgb = teinte((0.5, 0.53, 0.5), ond * (0.85 + use * 0.3))
	rr = np.clip(r + coul * 0.5, 0, 0.9)[:, :, None]
	rgb = rgb * (1 - rr) + np.array((0.4, 0.22, 0.12)) * rr * ond[:, :, None]
	return image("tole", rgb)


def tex_terre_cuite():
	n = 256
	val = 0.85 + (fbm(n, 101) - 0.5) * 0.35
	calc = np.clip(bruit(n, 16, 103) - 0.6, 0, 1)[:, :, None] * 2
	rgb = teinte((0.62, 0.34, 0.22), val)
	rgb = rgb * (1 - calc * 0.6) + np.array((0.8, 0.78, 0.7)) * calc * 0.6
	return image("terre_cuite", rgb)


# =========================================================================
# Matériaux
# =========================================================================

MATS = {}


def materiau(nom, img=None, couleur=(0.5, 0.5, 0.5), rugosite=0.8, metallique=0.0, emission=None, force=1.0,
		decoupe=False, deux_faces=False):
	if nom in MATS:
		return MATS[nom]
	mat = bpy.data.materials.new(nom)
	mat.use_nodes = True
	nt = mat.node_tree
	bsdf = nt.nodes.get("Principled BSDF")
	bsdf.inputs["Roughness"].default_value = rugosite
	bsdf.inputs["Metallic"].default_value = metallique
	if img is not None:
		tex = nt.nodes.new("ShaderNodeTexImage")
		tex.image = img
		nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
		if decoupe:
			# Découpe alpha (glTF « MASK ») : l'exportateur reconnaît le nœud Arrondi.
			arr = nt.nodes.new("ShaderNodeMath")
			arr.operation = "ROUND"
			nt.links.new(tex.outputs["Alpha"], arr.inputs[0])
			nt.links.new(arr.outputs[0], bsdf.inputs["Alpha"])
	else:
		bsdf.inputs["Base Color"].default_value = (*couleur, 1.0)
	if emission is not None:
		bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
		bsdf.inputs["Emission Strength"].default_value = force
	mat.use_backface_culling = not deux_faces
	MATS[nom] = mat
	return mat


def preparer_materiaux():
	verts_tilleul = [(0.27, 0.36, 0.17), (0.33, 0.42, 0.2), (0.22, 0.3, 0.15), (0.38, 0.44, 0.22), (0.42, 0.4, 0.2)]
	verts_erable = [(0.32, 0.38, 0.18), (0.45, 0.42, 0.18), (0.52, 0.38, 0.17), (0.28, 0.34, 0.16), (0.5, 0.46, 0.22)]
	verts_lierre = [(0.12, 0.2, 0.1), (0.16, 0.25, 0.12), (0.1, 0.16, 0.09), (0.2, 0.28, 0.14)]
	verts_haie = [(0.17, 0.26, 0.12), (0.21, 0.3, 0.14), (0.14, 0.22, 0.11), (0.25, 0.32, 0.15)]
	materiau("ecorce", tex_ecorce(), rugosite=0.95)
	materiau("feuillage_a", tex_feuillage("feuillage_a", 1, verts_tilleul), rugosite=0.85, decoupe=True, deux_faces=True)
	materiau("feuillage_b", tex_feuillage("feuillage_b", 2, verts_erable), rugosite=0.85, decoupe=True, deux_faces=True)
	materiau("feuillage_haie", tex_feuillage("feuillage_haie", 3, verts_haie, densite=420, rayon=0.48, taille=(6, 11)), rugosite=0.9, decoupe=True, deux_faces=True)
	materiau("lierre", tex_feuillage("lierre", 4, verts_lierre, densite=170, rayon=0.45, taille=(12, 20)), rugosite=0.6, decoupe=True, deux_faces=True)
	materiau("feuilles_mortes", tex_feuilles_mortes(), rugosite=0.9, decoupe=True, deux_faces=True)
	materiau("herbe", tex_herbe(), rugosite=0.9, decoupe=True, deux_faces=True)
	materiau("coeur_feuillage", None, (0.12, 0.16, 0.08), rugosite=1.0)
	materiau("pierre", tex_pierre("pierre", (0.62, 0.58, 0.52), 41), rugosite=0.92)
	materiau("pierre_claire", tex_pierre("pierre_claire", (0.7, 0.67, 0.6), 43, 0.3), rugosite=0.9)
	materiau("beton", tex_pierre("beton", (0.56, 0.55, 0.52), 45, 0.4), rugosite=0.95)
	materiau("fonte", tex_metal("fonte", (0.13, 0.17, 0.15), 51, 0.3), rugosite=0.55, metallique=0.6)
	materiau("bois_banc", tex_bois("bois_banc", (0.5, 0.38, 0.25), 52), rugosite=0.85)
	materiau("bois_table", tex_bois("bois_table", (0.48, 0.36, 0.24), 53, lames=False), rugosite=0.8)
	materiau("metal_vert", tex_metal("metal_vert", (0.3, 0.38, 0.33), 54), rugosite=0.6, metallique=0.3)
	materiau("metal_gris", tex_metal("metal_gris", (0.42, 0.44, 0.43), 55, 0.35), rugosite=0.55, metallique=0.5)
	materiau("metal_jaune", tex_metal("metal_jaune", (0.62, 0.52, 0.2), 56, 0.4), rugosite=0.6, metallique=0.2)
	materiau("verre_arme", tex_verre_arme(), rugosite=0.35, emission=(0.62, 0.66, 0.66), force=0.35)
	materiau("vitre_ext", tex_vitre_ext(), rugosite=0.12, metallique=0.4)
	materiau("verre_lanterne", None, (0.62, 0.62, 0.55), rugosite=0.2, metallique=0.1)
	materiau("enduit_pavillon", tex_enduit_sombre(), rugosite=0.95)
	materiau("ardoise", tex_ardoise(), rugosite=0.7)
	materiau("vitre_noire", None, (0.04, 0.045, 0.05), rugosite=0.15, metallique=0.3)
	materiau("planche", tex_bois("planche", (0.36, 0.3, 0.24), 57), rugosite=0.9)
	materiau("carton", tex_carton(), rugosite=0.95)
	materiau("terre", tex_terre(), rugosite=1.0)
	materiau("plastique_beige", tex_beige(), rugosite=0.6)
	materiau("ecran_crt", None, (0.05, 0.09, 0.07), rugosite=0.1, emission=(0.12, 0.3, 0.18), force=0.6)
	materiau("noir_mat", None, (0.05, 0.05, 0.05), rugosite=0.8)
	materiau("tole", tex_tole(), rugosite=0.6, metallique=0.4)
	materiau("terre_cuite", tex_terre_cuite(), rugosite=0.9)
	materiau("plante_morte", None, (0.33, 0.28, 0.18), rugosite=1.0)
	materiau("papier", None, (0.85, 0.83, 0.76), rugosite=0.9)
	materiau("classeur_bleu", None, (0.18, 0.24, 0.36), rugosite=0.7)
	materiau("classeur_rouge", None, (0.45, 0.14, 0.12), rugosite=0.7)
	materiau("croix_verte", None, (0.1, 0.5, 0.25), rugosite=0.5)
	materiau("blanc_casse", tex_beige(), rugosite=0.5)
	materiau("neon", None, (0.95, 0.97, 0.95), rugosite=0.3, emission=(0.9, 0.95, 0.92), force=2.0)
	materiau("cuivre", None, (0.55, 0.32, 0.18), rugosite=0.5, metallique=0.8)
	materiau("caoutchouc", None, (0.07, 0.07, 0.07), rugosite=0.9)


# =========================================================================
# Géométrie (coordonnées Godot)
# =========================================================================

def vers_blender(p):
	return Vector((p[0], -p[2], p[1]))


def rot_y(p, deg):
	a = math.radians(deg)
	c, s = math.cos(a), math.sin(a)
	return (p[0] * c + p[2] * s, p[1], -p[0] * s + p[2] * c)


def rot_x(p, deg):
	a = math.radians(deg)
	c, s = math.cos(a), math.sin(a)
	return (p[0], p[1] * c - p[2] * s, p[1] * s + p[2] * c)


def rot_z(p, deg):
	a = math.radians(deg)
	c, s = math.cos(a), math.sin(a)
	return (p[0] * c - p[1] * s, p[0] * s + p[1] * c, p[2])


def norm(v):
	l = math.sqrt(sum(c * c for c in v)) or 1.0
	return tuple(c / l for c in v)


def sub(a, b):
	return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def add(a, b):
	return (a[0] + b[0], a[1] + b[1], a[2] + b[2])


def mul(a, k):
	return (a[0] * k, a[1] * k, a[2] * k)


def cross(a, b):
	return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def dot(a, b):
	return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


class Modele:
	"""Un modèle = des morceaux par matériau : sommets, faces, UV par coin (ou projection boîte),
	normales par sommet facultatives."""

	def __init__(self, nom):
		self.nom = nom
		self.parts = {}

	def _p(self, mat):
		if mat not in self.parts:
			self.parts[mat] = {"v": [], "f": [], "uv": [], "n": []}
		return self.parts[mat]

	def ajouter(self, mat, verts, faces, uvs=None, normales=None, echelle_uv=1.0, centre=None):
		p = self._p(mat)
		base = len(p["v"])
		p["v"].extend(verts)
		if normales is None:
			p["n"].extend([None] * len(verts))
		else:
			p["n"].extend(normales)
		for k, f in enumerate(faces):
			f = list(f)
			if centre is not None:
				a, b, c = verts[f[0]], verts[f[1]], verts[f[2]]
				nf = cross(sub(b, a), sub(c, a))
				m = mul(tuple(sum(verts[i][j] for i in f) for j in range(3)), 1.0 / len(f))
				if dot(nf, sub(m, centre)) < 0:
					f.reverse()
			p["f"].append([base + i for i in f])
			if uvs is not None:
				uv = uvs[k]
				if centre is not None and f != list(faces[k]):
					uv = list(reversed(uv))
				p["uv"].append(uv)
			else:
				p["uv"].append(("boite", echelle_uv))

	def boite(self, mat, c, t, rot=(0, 0, 0), echelle_uv=1.0):
		hx, hy, hz = t[0] / 2, t[1] / 2, t[2] / 2
		v = []
		for i in range(8):
			p = ((hx if i & 1 else -hx), (hy if i & 2 else -hy), (hz if i & 4 else -hz))
			if rot[0]:
				p = rot_x(p, rot[0])
			if rot[2]:
				p = rot_z(p, rot[2])
			if rot[1]:
				p = rot_y(p, rot[1])
			v.append(add(p, c))
		faces = [(1, 3, 7, 5), (0, 4, 6, 2), (2, 6, 7, 3), (0, 1, 5, 4), (4, 5, 7, 6), (0, 2, 3, 1)]
		self.ajouter(mat, v, faces, echelle_uv=echelle_uv, centre=c)

	def tube(self, mat, a, b, r1, r2, cotes=8, bouts=True, v_echelle=1.0, u_tours=1.0, depart_v=0.0):
		"""Tronc de cône de a à b (UV explicites : u autour, v le long, en mètres)."""
		axe = norm(sub(b, a))
		ref = (0, 0, 1) if abs(axe[2]) < 0.9 else (1, 0, 0)
		u = norm(cross(axe, ref))
		w = cross(axe, u)
		v = []
		for r, p in ((r1, a), (r2, b)):
			for i in range(cotes):
				t = 2 * math.pi * i / cotes
				v.append(add(p, add(mul(u, math.cos(t) * r), mul(w, math.sin(t) * r))))
		long = math.dist(a, b)
		faces, uvs = [], []
		for i in range(cotes):
			j = (i + 1) % cotes
			faces.append((i, j, cotes + j, cotes + i))
			u0, u1 = i / cotes * u_tours, (i + 1) / cotes * u_tours
			uvs.append([(u0, depart_v), (u1, depart_v), (u1, depart_v + long * v_echelle), (u0, depart_v + long * v_echelle)])
		if bouts:
			faces.append(tuple(range(cotes)))
			uvs.append([(0.5 + 0.5 * math.cos(2 * math.pi * i / cotes) * 0.2, 0.5 + 0.5 * math.sin(2 * math.pi * i / cotes) * 0.2) for i in range(cotes)])
			faces.append(tuple(range(cotes, 2 * cotes)))
			uvs.append([(0.5 + 0.5 * math.cos(2 * math.pi * i / cotes) * 0.2, 0.5 + 0.5 * math.sin(2 * math.pi * i / cotes) * 0.2) for i in range(cotes)])
		self.ajouter(mat, v, faces, uvs, centre=mul(add(a, b), 0.5))

	def prisme(self, mat, centre, rayon_bas, rayon_haut, bas, haut, cotes=8, angle0=0.0, echelle_uv=1.0):
		"""Prisme vertical régulier (rayons au sommet du polygone)."""
		v = []
		for r, y in ((rayon_bas, bas), (rayon_haut, haut)):
			for i in range(cotes):
				t = math.radians(angle0) + 2 * math.pi * i / cotes
				v.append((centre[0] + math.cos(t) * r, y, centre[2] + math.sin(t) * r))
		faces = [(i, (i + 1) % cotes, cotes + (i + 1) % cotes, cotes + i) for i in range(cotes)]
		faces += [tuple(range(cotes)), tuple(range(cotes, 2 * cotes))]
		self.ajouter(mat, v, faces, echelle_uv=echelle_uv, centre=(centre[0], (bas + haut) / 2, centre[2]))

	def carte(self, mat, c, a, b, uv=((0, 0), (1, 0), (1, 1), (0, 1)), normale=None):
		"""Quadrilatère de centre c et de demi-axes a, b (UV données)."""
		v = [sub(sub(c, a), b), sub(add(c, a), b), add(add(c, a), b), add(sub(c, a), b)]
		n = [normale] * 4 if normale is not None else None
		if n is not None and not isinstance(normale[0], (int, float)):
			n = list(normale)
		self.ajouter(mat, v, [(0, 1, 2, 3)], [list(uv)], normales=n)

	def boule(self, mat, c, rayons, subdiv=2, deformation=0.0, graine=0, echelle_uv=1.0, normales_spheriques=False):
		bm = bmesh.new()
		bmesh.ops.create_icosphere(bm, subdivisions=subdiv, radius=1.0)
		rng = np.random.default_rng(graine)
		ph = rng.uniform(0, 6.28, 6)
		v = []
		nn = []
		for vert in bm.verts:
			x, y, z = vert.co.x, vert.co.z, -vert.co.y
			d = 1.0 + deformation * (math.sin(x * 3.1 + ph[0]) * math.sin(y * 2.7 + ph[1]) * math.sin(z * 3.3 + ph[2])
				+ 0.5 * math.sin(x * 7.0 + ph[3]) * math.sin(z * 6.0 + ph[4]))
			v.append((c[0] + x * rayons[0] * d, c[1] + y * rayons[1] * d, c[2] + z * rayons[2] * d))
			nn.append(norm((x, y, z)))
		faces = []
		for f in bm.faces:
			faces.append([vt.index for vt in f.verts][::-1] if False else [vt.index for vt in f.verts])
		bm.free()
		# create_icosphere donne des faces vers l'extérieur dans le repère Blender ; la conversion de
		# repère vers Godot est une rotation, l'orientation reste juste.
		self.ajouter(mat, v, faces, normales=nn if normales_spheriques else None, echelle_uv=echelle_uv)

	def construire(self):
		me = bpy.data.meshes.new(self.nom)
		verts, faces, mats, coins_uv, coins_n = [], [], [], [], []
		liste_mats = list(self.parts.keys())
		for mi, mat in enumerate(liste_mats):
			p = self.parts[mat]
			base = len(verts)
			verts.extend(p["v"])
			for f, uv in zip(p["f"], p["uv"]):
				faces.append([base + i for i in f])
				mats.append(mi)
				if isinstance(uv, tuple) and uv and uv[0] == "boite":
					e = uv[1]
					pts = [p["v"][i - 0] for i in f]
					a, b, c = pts[0], pts[1], pts[2]
					nf = cross(sub(b, a), sub(c, a))
					ax = max(range(3), key=lambda k: abs(nf[k]))
					if ax == 0:
						coins_uv.append([(q[2] * e, q[1] * e) for q in pts])
					elif ax == 1:
						coins_uv.append([(q[0] * e, q[2] * e) for q in pts])
					else:
						coins_uv.append([(q[0] * e, q[1] * e) for q in pts])
				else:
					coins_uv.append(uv)
				coins_n.append([p["n"][i] for i in f])
		me.from_pydata([vers_blender(v) for v in verts], [], faces)
		uvl = me.uv_layers.new(name="UVMap")
		k = 0
		for poly, uvs in zip(me.polygons, coins_uv):
			for li, uv in zip(poly.loop_indices, uvs):
				uvl.data[li].uv = (uv[0], uv[1])
		for poly, mi in zip(me.polygons, mats):
			poly.material_index = mi
		for mat in liste_mats:
			me.materials.append(MATS[mat])
		# Normales : celles données (feuillages), sinon lisses pour les tubes, plates ailleurs.
		if any(n is not None for ns in coins_n for n in ns):
			loop_n = [None] * len(me.loops)
			for poly, ns in zip(me.polygons, coins_n):
				for li, n in zip(poly.loop_indices, ns):
					loop_n[li] = tuple(vers_blender(n)) if n is not None else tuple(poly.normal)
			me.normals_split_custom_set(loop_n)
		me.validate(clean_customdata=False)
		me.update()
		ob = bpy.data.objects.new(self.nom, me)
		bpy.context.scene.collection.objects.link(ob)
		tri = sum(len(p.vertices) - 2 for p in me.polygons)
		print("  %-20s %6d triangles" % (self.nom, tri))
		return ob


# =========================================================================
# Arbres
# =========================================================================

def _branche(m, a, direction, longueur, r, niveaux, rng, bouts):
	"""Branche courbe en trois segments ; renvoie les bouts (pour poser le feuillage)."""
	p = a
	d = norm(direction)
	seg = longueur / 3
	v0 = 0.0
	for k in range(3):
		d = norm(add(d, (rng.uniform(-0.25, 0.25), rng.uniform(-0.05, 0.2), rng.uniform(-0.25, 0.25))))
		q = add(p, mul(d, seg))
		r2 = r * 0.78
		m.tube("ecorce", p, q, r, r2, cotes=6 if r > 0.05 else 4, bouts=False, v_echelle=1.2, depart_v=v0)
		v0 += seg * 1.2
		p, r = q, r2
		if niveaux > 0 and k >= 1:
			lat = norm(add(cross(d, (0, 1, 0)), (0, 0.4, 0)))
			if rng.random() < 0.5:
				lat = mul(lat, -1)
			_branche(m, p, add(lat, mul(d, 0.6)), longueur * 0.5, r * 0.7, niveaux - 1, rng, bouts)
	bouts.append(p)


def arbre(nom, graine, hauteur, mat_feuilles, lobes, tronc_h=0.5, nb_cartes=230):
	m = Modele(nom)
	rng = np.random.default_rng(graine)
	ht = hauteur * tronc_h
	# Tronc légèrement penché, collet évasé.
	pts = [(0, 0, 0)]
	for k in range(1, 5):
		pts.append((rng.uniform(-0.06, 0.06) * k, ht * k / 4, rng.uniform(-0.06, 0.06) * k))
	rayons = [0.26, 0.19, 0.17, 0.155, 0.14]
	v0 = 0.0
	for k in range(4):
		m.tube("ecorce", pts[k], pts[k + 1], rayons[k], rayons[k + 1], cotes=9, bouts=(k == 0), v_echelle=1.0, depart_v=v0)
		v0 += math.dist(pts[k], pts[k + 1])
	# Racines visibles.
	for i in range(5):
		a = 2 * math.pi * i / 5 + rng.uniform(-0.3, 0.3)
		m.tube("ecorce", (0, 0.18, 0), (math.cos(a) * 0.55, -0.02, math.sin(a) * 0.55), 0.1, 0.03, cotes=5, bouts=False)
	haut = pts[-1]
	bouts = []
	for i, (lc, lr) in enumerate(lobes):
		dirn = sub(lc, haut)
		_branche(m, haut, dirn, math.dist(haut, lc) * 0.95, 0.11, 1, rng, bouts)
	# Feuillage : un cœur sombre par lobe (volume), puis des cartes tournées vers l'extérieur.
	total_vol = sum(r[0] * r[1] * r[2] for _, r in lobes)
	for (lc, lr) in lobes:
		m.boule("coeur_feuillage", lc, (lr[0] * 0.72, lr[1] * 0.72, lr[2] * 0.72), subdiv=1, deformation=0.15, graine=graine)
	for (lc, lr) in lobes:
		n = int(nb_cartes * lr[0] * lr[1] * lr[2] / total_vol) + 6
		for _ in range(n):
			# Point près de la surface du lobe.
			d = norm((rng.normal(), rng.normal() * 0.8 + 0.25, rng.normal()))
			s = rng.uniform(0.62, 1.0)
			c = (lc[0] + d[0] * lr[0] * s, lc[1] + d[1] * lr[1] * s, lc[2] + d[2] * lr[2] * s)
			t = rng.uniform(0.75, 1.25) * (0.55 + 0.25 * max(lr))
			# Carte à peu près face à l'extérieur, tournée au hasard.
			ref = norm(add(d, (rng.uniform(-0.6, 0.6), rng.uniform(-0.6, 0.6), rng.uniform(-0.6, 0.6))))
			a = norm(cross(ref, (0, 1, 0) if abs(ref[1]) < 0.9 else (1, 0, 0)))
			b = cross(ref, a)
			ang = rng.uniform(0, 2 * math.pi)
			a2 = add(mul(a, math.cos(ang)), mul(b, math.sin(ang)))
			b2 = add(mul(a, -math.sin(ang)), mul(b, math.cos(ang)))
			coins = [sub(sub(c, mul(a2, t)), mul(b2, t)), sub(add(c, mul(a2, t)), mul(b2, t)), add(add(c, mul(a2, t)), mul(b2, t)), add(sub(c, mul(a2, t)), mul(b2, t))]
			ns = [norm(add(sub(q, lc), (0, lr[1] * 0.3, 0))) for q in coins]
			m.carte(mat_feuilles, c, mul(a2, t), mul(b2, t), normale=ns)
	return m.construire()


def arbres():
	# Tilleul arrondi (6 m), érable plus étalé (6 m), petit arbre (5 m) ; Godot les met à l'échelle.
	arbre("ArbreTilleul", 7, 6.0, "feuillage_a", [
		((0.0, 4.3, 0.0), (1.9, 1.6, 1.9)), ((0.9, 3.6, 0.5), (1.3, 1.1, 1.3)),
		((-0.8, 3.7, -0.6), (1.3, 1.1, 1.2)), ((0.2, 5.3, -0.2), (1.2, 0.9, 1.2))])
	arbre("ArbreErable", 13, 6.0, "feuillage_b", [
		((0.0, 4.0, 0.0), (2.2, 1.3, 2.0)), ((1.4, 3.6, -0.6), (1.2, 1.0, 1.2)),
		((-1.3, 3.8, 0.7), (1.3, 1.0, 1.2)), ((0.3, 4.9, 0.4), (1.3, 0.8, 1.3))], tronc_h=0.48)
	arbre("ArbrePetit", 21, 5.0, "feuillage_a", [
		((0.0, 3.6, 0.0), (1.4, 1.3, 1.4)), ((0.5, 4.3, 0.3), (0.9, 0.8, 0.9))], tronc_h=0.55, nb_cartes=150)


# =========================================================================
# Mobilier extérieur
# =========================================================================

def banc():
	"""Banc public 1,8 m le long de X : pieds en fonte, lattes de bois ; dossier côté -Z."""
	m = Modele("Banc")
	for x in (-0.78, 0.0, 0.78):
		ep = 0.05
		# Flanc en fonte : pied avant, pied arrière, longeron d'assise, montant du dossier, accoudoir.
		m.boite("fonte", (x, 0.21, 0.17), (ep, 0.42, 0.05), rot=(-8, 0, 0))
		m.boite("fonte", (x, 0.21, -0.17), (ep, 0.42, 0.05), rot=(10, 0, 0))
		m.boite("fonte", (x, 0.42, 0.0), (ep, 0.05, 0.46))
		m.boite("fonte", (x, 0.66, -0.22), (ep, 0.5, 0.05), rot=(-14, 0, 0))
		if x != 0.0:
			m.boite("fonte", (x, 0.64, 0.02), (ep, 0.04, 0.44))
			m.boite("fonte", (x, 0.53, 0.2), (ep, 0.2, 0.04))
		m.boite("fonte", (x, 0.015, 0.17), (0.09, 0.03, 0.09))
		m.boite("fonte", (x, 0.015, -0.17), (0.09, 0.03, 0.09))
	for i in range(5):
		z = 0.19 - i * 0.085
		m.boite("bois_banc", (0, 0.46, z), (1.8, 0.03, 0.07), echelle_uv=1.0)
	for i in range(3):
		y = 0.58 + i * 0.12
		z = -0.2 - (y - 0.45) * 0.25
		m.boite("bois_banc", (0, y, z), (1.8, 0.09, 0.028), rot=(-14, 0, 0))
	return m.construire()


def lampadaire():
	m = Modele("Lampadaire")
	m.prisme("fonte", (0, 0, 0), 0.17, 0.15, 0.0, 0.08, cotes=8, angle0=22.5)
	m.prisme("fonte", (0, 0, 0), 0.11, 0.08, 0.08, 0.5, cotes=10)
	m.prisme("fonte", (0, 0, 0), 0.06, 0.045, 0.5, 3.15, cotes=10)
	m.prisme("fonte", (0, 0, 0), 0.07, 0.07, 1.2, 1.26, cotes=10)
	m.prisme("fonte", (0, 0, 0), 0.06, 0.09, 3.15, 3.25, cotes=8)
	# Lanterne : socle, quatre vitres ternes, montants, toit pointu.
	m.prisme("fonte", (0, 0, 0), 0.13, 0.13, 3.25, 3.29, cotes=4, angle0=45)
	m.prisme("verre_lanterne", (0, 0, 0), 0.12, 0.17, 3.29, 3.62, cotes=4, angle0=45)
	for i in range(4):
		a = math.radians(45 + 90 * i)
		m.tube("fonte", (math.cos(a) * 0.125, 3.29, math.sin(a) * 0.125), (math.cos(a) * 0.175, 3.62, math.sin(a) * 0.175), 0.012, 0.012, cotes=4, bouts=False)
	m.prisme("fonte", (0, 0, 0), 0.2, 0.2, 3.62, 3.66, cotes=4, angle0=45)
	m.prisme("fonte", (0, 0, 0), 0.2, 0.02, 3.66, 3.85, cotes=4, angle0=45)
	m.prisme("fonte", (0, 0, 0), 0.025, 0.0, 3.85, 3.95, cotes=6)
	return m.construire()


def fontaine():
	"""Fontaine sèche : bassin octogonal (sommet à 1,9 m du centre), margelle, fond sale, fût,
	vasque et fleuron. Centre au sol."""
	m = Modele("Fontaine")
	a0 = 22.5
	k = 1 / math.cos(math.radians(22.5))  # apothème → rayon du sommet
	m.prisme("pierre", (0, 0, 0), 1.92 * k, 1.9 * k, 0.0, 0.46, cotes=8, angle0=a0)
	m.prisme("pierre_claire", (0, 0, 0), 1.98 * k, 1.98 * k, 0.46, 0.54, cotes=8, angle0=a0)
	# Intérieur du bassin (faces tournées vers le centre) : un prisme plus petit, retourné à la main.
	ri = 1.58 * k
	v = []
	for y in (0.06, 0.55):
		for i in range(8):
			t = math.radians(a0) + 2 * math.pi * i / 8
			v.append((math.cos(t) * ri, y, math.sin(t) * ri))
	faces = [((i + 1) % 8, i, 8 + i, 8 + (i + 1) % 8) for i in range(8)]
	m.ajouter("pierre", v, faces)
	# Fond : terre, feuilles et traces d'eau.
	m.prisme("terre", (0, 0, 0), ri, ri, 0.0, 0.07, cotes=8, angle0=a0)
	rng = np.random.default_rng(5)
	for _ in range(26):
		ang = rng.uniform(0, 2 * math.pi)
		d = rng.uniform(0.3, 1.45)
		c = (math.cos(ang) * d, 0.075 + rng.uniform(0, 0.01), math.sin(ang) * d)
		t = rng.uniform(0.12, 0.22)
		r = rng.uniform(0, 2 * math.pi)
		a = (math.cos(r) * t, 0, math.sin(r) * t)
		b = (-math.sin(r) * t, 0, math.cos(r) * t)
		q = int(rng.integers(4))
		u0, v0 = (q % 2) * 0.5, (q // 2) * 0.5
		m.carte("feuilles_mortes", c, a, b, uv=((u0, v0), (u0 + 0.5, v0), (u0 + 0.5, v0 + 0.5), (u0, v0 + 0.5)), normale=(0, 1, 0))
	# Fût, vasque, fleuron.
	m.prisme("pierre", (0, 0, 0), 0.32 * k, 0.3 * k, 0.07, 0.25, cotes=8, angle0=a0)
	m.prisme("pierre_claire", (0, 0, 0), 0.2, 0.16, 0.25, 1.0, cotes=12)
	m.prisme("pierre", (0, 0, 0), 0.16, 0.3, 1.0, 1.1, cotes=12)
	m.prisme("pierre_claire", (0, 0, 0), 0.3, 0.58, 1.1, 1.26, cotes=16)
	m.prisme("pierre", (0, 0, 0), 0.6, 0.6, 1.26, 1.3, cotes=16)
	m.prisme("terre", (0, 0, 0), 0.5, 0.5, 1.24, 1.305, cotes=16)
	m.prisme("pierre_claire", (0, 0, 0), 0.08, 0.05, 1.3, 1.5, cotes=8)
	m.boule("pierre_claire", (0, 1.56, 0), (0.08, 0.1, 0.08), subdiv=1)
	return m.construire()


def haie():
	"""Haie taillée 3 × 0,9 × 1 m (centre au sol) : volume bosselé et touffes en bordure."""
	m = Modele("Haie")
	m.boule("coeur_feuillage", (0, 0.45, 0), (1.5, 0.47, 0.52), subdiv=3, deformation=0.04, graine=3)
	rng = np.random.default_rng(31)
	for _ in range(110):
		x = rng.uniform(-1.45, 1.45)
		cote = rng.integers(3)
		if cote == 0:
			c = (x, rng.uniform(0.15, 0.85), 0.5 * (1 if rng.random() < 0.5 else -1))
			d = (0, 0, 1 if c[2] > 0 else -1)
		elif cote == 1:
			c = (x, 0.9 + rng.uniform(-0.04, 0.03), rng.uniform(-0.45, 0.45))
			d = (0, 1, 0)
		else:
			sx = 1 if rng.random() < 0.5 else -1
			c = (1.48 * sx, rng.uniform(0.15, 0.85), rng.uniform(-0.45, 0.45))
			d = (sx, 0, 0)
		t = rng.uniform(0.22, 0.32)
		ref = norm(add(d, (rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5))))
		a = norm(cross(ref, (0, 1, 0) if abs(ref[1]) < 0.9 else (1, 0, 0)))
		b = cross(ref, a)
		m.carte("feuillage_haie", c, mul(a, t), mul(b, t), normale=norm(add(d, (0, 0.3, 0))))
	return m.construire()


def massif():
	"""Massif 4 × 5 m (centre au sol) : bordure de pierre de 0,6 m, terre, arbustes et tiges sèches."""
	m = Modele("Massif")
	sx, sz = 2.0, 2.5
	e = 0.22
	for c, t in (((0, 0.28, -sz + e / 2), (2 * sx, 0.56, e)), ((0, 0.28, sz - e / 2), (2 * sx, 0.56, e)),
			((-sx + e / 2, 0.28, 0), (e, 0.56, 2 * sz - 2 * e)), ((sx - e / 2, 0.28, 0), (e, 0.56, 2 * sz - 2 * e))):
		m.boite("pierre", c, t)
	for c, t in (((0, 0.58, -sz + e / 2), (2 * sx + 0.04, 0.05, e + 0.06)), ((0, 0.58, sz - e / 2), (2 * sx + 0.04, 0.05, e + 0.06)),
			((-sx + e / 2, 0.58, 0), (e + 0.06, 0.05, 2 * sz - 2 * e)), ((sx - e / 2, 0.58, 0), (e + 0.06, 0.05, 2 * sz - 2 * e))):
		m.boite("pierre_claire", c, t)
	m.boite("terre", (0, 0.27, 0), (2 * sx - 2 * e, 0.5, 2 * sz - 2 * e), echelle_uv=0.7)
	rng = np.random.default_rng(41)
	for i, (x, z, r) in enumerate([(-0.9, -1.4, 0.6), (0.8, -1.1, 0.7), (-0.6, 0.4, 0.75), (0.9, 0.9, 0.55), (-0.2, 1.6, 0.5), (0.2, -0.3, 0.5)]):
		h = r * 0.85
		m.boule("coeur_feuillage", (x, 0.52 + h * 0.6, z), (r * 0.8, h * 0.7, r * 0.8), subdiv=1, deformation=0.12, graine=i)
		for _ in range(16):
			d = norm((rng.normal(), abs(rng.normal()) + 0.3, rng.normal()))
			c = (x + d[0] * r * 0.85, 0.52 + h * 0.6 + d[1] * h * 0.75, z + d[2] * r * 0.85)
			t = rng.uniform(0.22, 0.34)
			a = norm(cross(d, (0, 1, 0) if abs(d[1]) < 0.9 else (1, 0, 0)))
			b = cross(d, a)
			m.carte("feuillage_haie", c, mul(a, t), mul(b, t), normale=d)
	# Tiges sèches de fleurs d'été jamais coupées.
	for _ in range(30):
		x, z = rng.uniform(-1.6, 1.6), rng.uniform(-2.1, 2.1)
		h = rng.uniform(0.25, 0.6)
		m.tube("plante_morte", (x, 0.52, z), (x + rng.uniform(-0.1, 0.1), 0.52 + h, z + rng.uniform(-0.1, 0.1)), 0.008, 0.004, cotes=3, bouts=False)
	return m.construire()


def jardiniere():
	"""Bac en béton 1,2 × 0,5 × 0,5 avec un arbuste sec."""
	m = Modele("Jardiniere")
	m.boite("beton", (0, 0.24, 0), (1.2, 0.48, 0.5))
	m.boite("beton", (0, 0.5, 0), (1.26, 0.04, 0.56))
	m.boite("terre", (0, 0.5, 0), (1.1, 0.045, 0.4))
	rng = np.random.default_rng(3)
	for _ in range(14):
		a = (rng.uniform(-0.3, 0.3), 0.52, rng.uniform(-0.1, 0.1))
		b = (a[0] + rng.uniform(-0.3, 0.3), 0.52 + rng.uniform(0.3, 0.7), a[2] + rng.uniform(-0.2, 0.2))
		m.tube("plante_morte", a, b, 0.012, 0.004, cotes=3, bouts=False)
	m.boule("coeur_feuillage", (0, 0.68, 0), (0.35, 0.18, 0.17), subdiv=1, deformation=0.2, graine=4)
	return m.construire()


def corbeille():
	m = Modele("Corbeille")
	m.tube("fonte", (0, 0, 0), (0, 0.9, 0), 0.03, 0.03, cotes=6)
	m.prisme("metal_vert", (0, 0, 0.18), 0.17, 0.19, 0.42, 0.86, cotes=10)
	m.prisme("noir_mat", (0, 0, 0.18), 0.16, 0.16, 0.85, 0.865, cotes=10)
	m.boite("fonte", (0, 0.8, 0.04), (0.1, 0.05, 0.12))
	return m.construire()


def tapis_feuilles():
	"""Feuilles mortes sur 2,4 × 2,4 m, plus denses vers -Z (pied de mur)."""
	m = Modele("Feuilles")
	rng = np.random.default_rng(12)
	for _ in range(70):
		x = rng.uniform(-1.2, 1.2)
		z = -1.2 + abs(rng.normal(0, 0.8))
		if z > 1.2:
			continue
		t = rng.uniform(0.16, 0.26)
		r = rng.uniform(0, 2 * math.pi)
		incl = rng.uniform(-0.15, 0.15)
		a = (math.cos(r) * t, incl * t, math.sin(r) * t)
		b = (-math.sin(r) * t, -incl * t, math.cos(r) * t)
		q = int(rng.integers(4))
		u0, v0 = (q % 2) * 0.5, (q // 2) * 0.5
		m.carte("feuilles_mortes", (x, 0.012 + rng.uniform(0, 0.012), z), a, b, uv=((u0, v0), (u0 + 0.5, v0), (u0 + 0.5, v0 + 0.5), (u0, v0 + 0.5)), normale=(0, 1, 0))
	return m.construire()


def touffes():
	"""Herbes folles en touffes (cartes croisées) sur une bande de 3 × 0,5 m le long de X."""
	m = Modele("Herbes")
	rng = np.random.default_rng(17)
	for _ in range(14):
		x, z = rng.uniform(-1.4, 1.4), rng.uniform(-0.2, 0.2)
		h = rng.uniform(0.22, 0.45)
		for k in range(2):
			a = rng.uniform(0, math.pi) + k * math.pi / 2
			ax = (math.cos(a) * h * 0.6, 0, math.sin(a) * h * 0.6)
			m.carte("herbe", (x, h / 2, z), ax, (0, h / 2, 0), normale=(0, 1, 0))
	return m.construire()


def lierre():
	"""Lierre plaqué sur un mur : 2,4 m de large, 3 m de haut, face +Z (dos au mur en z = 0)."""
	m = Modele("Lierre")
	rng = np.random.default_rng(23)
	tiges = []
	for _ in range(5):
		x = rng.uniform(-0.8, 0.8)
		p = (x, 0.0, 0.015)
		pts = [p]
		for k in range(10):
			p = (p[0] + rng.uniform(-0.18, 0.18), p[1] + rng.uniform(0.18, 0.32), 0.015)
			pts.append(p)
		tiges.append(pts)
		for a, b in zip(pts, pts[1:]):
			m.tube("plante_morte", a, b, 0.012, 0.01, cotes=3, bouts=False)
	for pts in tiges:
		for p in pts[1:]:
			for _ in range(5):
				c = (p[0] + rng.uniform(-0.35, 0.35), p[1] + rng.uniform(-0.2, 0.2), 0.03 + rng.uniform(0, 0.06))
				if c[1] > 3.0 or abs(c[0]) > 1.2:
					continue
				t = rng.uniform(0.22, 0.34)
				r = rng.uniform(0, 2 * math.pi)
				a = (math.cos(r) * t, math.sin(r) * t, rng.uniform(-0.05, 0.05))
				b = (-math.sin(r) * t, math.cos(r) * t, rng.uniform(-0.05, 0.05))
				m.carte("lierre", c, a, b, normale=(0, 0.3, 0.95))
	return m.construire()


# =========================================================================
# Bâtiments : fenêtres, gouttières, pavillon, toit du refuge, plafonnier
# =========================================================================

def fenetre():
	"""Fenêtre de bâtiment de la cour, dans un mur de 18 cm (plan du mur en z = 0, extérieur +Z) :
	verre armé dépoli côté intérieur (jour gris), vitre sombre côté cour, cadre métallique des deux
	côtés, appui en béton dehors. Ouverture 1,2 × 1,2 m, appui à 1,05 m (repère au sol)."""
	m = Modele("Fenetre")
	l, b0, h0 = 1.2, 1.05, 2.25
	for s in (1, -1):
		z = 0.09 * s
		ep = 0.025 * s
		m.carte("vitre_ext" if s > 0 else "verre_arme", (0, (b0 + h0) / 2, z + 0.003 * s), (l / 2 * s, 0, 0), (0, (h0 - b0) / 2, 0),
			uv=((0, 0), (1, 0), (1, 1), (0, 1)), normale=(0, 0, s))
		for c, t in (((0, h0 + 0.03, z + ep / 2), (l + 0.12, 0.06, abs(ep))), ((0, b0 - 0.03, z + ep / 2), (l + 0.12, 0.06, abs(ep))),
				((-l / 2 - 0.03, (b0 + h0) / 2, z + ep / 2), (0.06, h0 - b0 + 0.12, abs(ep))), ((l / 2 + 0.03, (b0 + h0) / 2, z + ep / 2), (0.06, h0 - b0 + 0.12, abs(ep))),
				((0, (b0 + h0) / 2, z + ep / 2), (0.04, h0 - b0, abs(ep))), ((0, b0 + 0.75, z + ep / 2), (l, 0.035, abs(ep)))):
			m.boite("metal_gris", c, t)
	m.boite("beton", (0, b0 - 0.09, 0.14), (l + 0.24, 0.06, 0.12))
	m.boite("beton", (0, h0 + 0.1, 0.11), (l + 0.24, 0.12, 0.05))
	return m.construire()


def fenetre_haute():
	"""Fenêtre des bâtiments lointains (façade pleine) : vitre sombre, croisillons, appui ; 1,3 × 1,6 m,
	centre au repère, façade en z = 0, extérieur +Z."""
	m = Modele("FenetreHaute")
	l, h = 1.3, 1.6
	m.carte("vitre_ext", (0, 0, 0.01), (l / 2, 0, 0), (0, h / 2, 0), normale=(0, 0, 1))
	for c, t in (((0, h / 2 + 0.04, 0.03), (l + 0.1, 0.08, 0.06)), ((0, -h / 2 - 0.04, 0.03), (l + 0.1, 0.08, 0.06)),
			((-l / 2 - 0.04, 0, 0.03), (0.08, h + 0.16, 0.06)), ((l / 2 + 0.04, 0, 0.03), (0.08, h + 0.16, 0.06)),
			((0, 0, 0.025), (0.05, h, 0.04)), ((0, h * 0.18, 0.025), (l, 0.04, 0.04))):
		m.boite("metal_gris", c, t)
	m.boite("beton", (0, -h / 2 - 0.12, 0.08), (l + 0.25, 0.08, 0.16))
	m.boite("beton", (0, h / 2 + 0.14, 0.05), (l + 0.3, 0.14, 0.1))
	return m.construire()


def gouttiere():
	"""Descente d'eau pluviale de 3 m (centre au sol), collier tous les mètres, dauphin en bas."""
	m = Modele("Gouttiere")
	m.tube("metal_gris", (0, 0.35, 0), (0, 3.0, 0), 0.045, 0.045, cotes=8, bouts=False)
	m.tube("fonte", (0, 0.0, 0), (0, 0.38, 0), 0.06, 0.055, cotes=8)
	m.tube("fonte", (0, 0.0, 0), (0, 0.06, 0.12), 0.055, 0.05, cotes=8)
	for y in (1.0, 2.0, 2.9):
		m.prisme("metal_gris", (0, 0, 0), 0.06, 0.06, y, y + 0.035, cotes=8)
	m.prisme("metal_gris", (0, 0, 0), 0.09, 0.05, 2.95, 3.1, cotes=8)
	return m.construire()


def pavillon():
	"""Le pavillon condamné, vu de loin : 12 × 9 × 26 m (centre au sol), façade ouest en x = -6.
	Enduit sombre, trois rangs de fenêtres (planches sur certaines), corniche, toit d'ardoise à
	quatre pans, cheminées. La fenêtre chaude reste dans cour.gd (matériau émissif du jeu)."""
	m = Modele("Pavillon")
	sx, sz, h = 6.0, 13.0, 9.0
	m.boite("enduit_pavillon", (0, h / 2, 0), (2 * sx, h, 2 * sz), echelle_uv=0.25)
	m.boite("beton", (0, 0.4, 0), (2 * sx + 0.08, 0.8, 2 * sz + 0.08), echelle_uv=0.5)
	m.boite("beton", (0, 3.05, 0), (2 * sx + 0.1, 0.18, 2 * sz + 0.1))
	m.boite("beton", (0, h - 0.15, 0), (2 * sx + 0.5, 0.3, 2 * sz + 0.5))
	# Toit à quatre pans.
	y0, y1 = h, h + 3.4
	v = [(-sx - 0.25, y0, -sz - 0.25), (sx + 0.25, y0, -sz - 0.25), (sx + 0.25, y0, sz + 0.25), (-sx - 0.25, y0, sz + 0.25),
		(0, y1, -sz + sx), (0, y1, sz - sx)]
	faces = [(0, 1, 4), (1, 2, 5, 4), (2, 3, 5), (3, 0, 4, 5)]
	m.ajouter("ardoise", v, faces, echelle_uv=0.35, centre=(0, y0 + 0.5, 0))
	for z in (-7.0, 6.0):
		m.boite("pierre", (1.5, y1 - 0.3, z), (0.8, 2.4, 0.6))
		m.boite("beton", (1.5, y1 + 0.95, z), (0.95, 0.12, 0.75))
	rng = np.random.default_rng(9)
	# Fenêtres de la façade ouest (x = -sx) et des pignons nord et sud.
	for etage, yc in enumerate((1.9, 4.6, 7.2)):
		for z in (-10.5, -7.5, -4.5, 1.0, 4.0, 7.0, 10.5):
			if etage == 0 and abs(z) < 5:
				continue
			cache = rng.random() < 0.35
			x = -sx - 0.01
			m.boite("vitre_noire", (x, yc, z), (0.04, 1.4, 1.0))
			m.boite("beton", (x - 0.06, yc - 0.78, z), (0.14, 0.08, 1.2))
			m.boite("metal_gris", (x - 0.02, yc, z), (0.05, 1.4, 0.05))
			if cache:
				for k in range(4):
					m.boite("planche", (x - 0.05, yc - 0.5 + k * 0.33, z), (0.03, 0.18, 1.15), rot=(rng.uniform(-6, 6), 0, 0))
		for x in (-3.0, 0.0, 3.0):
			for sgn in (-1, 1):
				zf = (sz + 0.01) * sgn
				m.boite("vitre_noire", (x, yc, zf), (1.0, 1.4, 0.04))
				m.boite("beton", (x, yc - 0.78, zf + 0.06 * sgn), (1.2, 0.08, 0.14))
	return m.construire()


def toit_refuge():
	"""Toit du refuge en tôle ondulée sur pannes (4,41 × 5,12 m, centre au repère), légère pente vers
	l'ouest, avec chéneau."""
	m = Modele("ToitRefuge")
	lx, lz = 4.6, 5.3
	n = 24
	ondes = []
	for i in range(n + 1):
		z = -lz / 2 + lz * i / n
		ondes.append(z)
	pente = 0.12
	v, faces, uvs = [], [], []
	for i in range(n * 2 + 1):
		z = -lz / 2 + lz * i / (n * 2)
		y = 0.03 * (1 if i % 2 else -1)
		v.append((-lx / 2, y - pente / 2, z))
		v.append((lx / 2, y + pente / 2, z))
	for i in range(n * 2):
		a, b, c, d = 2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2
		faces.append((a, d, c, b))
		uvs.append([(0, i / (n * 2)), (0, (i + 1) / (n * 2)), (1, (i + 1) / (n * 2)), (1, i / (n * 2))])
	m.ajouter("tole", v, faces, uvs)
	# Dessous (même tôle, retournée).
	m.ajouter("tole", v, [tuple(reversed(f)) for f in faces], [list(reversed(u)) for u in uvs])
	for z in (-2.3, 0.0, 2.3):
		m.boite("metal_vert", (0, -0.08, z), (lx - 0.1, 0.1, 0.08), rot=(0, 0, math.degrees(math.atan(pente / lx))))
	m.boite("metal_gris", (-lx / 2 - 0.05, -0.12, 0), (0.1, 0.08, lz))
	return m.construire()


def plafonnier():
	"""Réglette néon de 1,2 m sous plafond (repère au plafond)."""
	m = Modele("Plafonnier")
	m.boite("blanc_casse", (0, -0.04, 0), (1.25, 0.06, 0.16))
	m.tube("neon", (-0.58, -0.09, 0.035), (0.58, -0.09, 0.035), 0.016, 0.016, cotes=6)
	m.tube("neon", (-0.58, -0.09, -0.035), (0.58, -0.09, -0.035), 0.016, 0.016, cotes=6)
	m.boite("metal_gris", (0, -0.1, 0), (1.22, 0.01, 0.18))
	return m.construire()


# =========================================================================
# Mobilier des bâtiments
# =========================================================================

def pot(m, c, r, plante, rng):
	m.prisme("terre_cuite", c, r * 0.75, r, c[1], c[1] + r * 1.4, cotes=8)
	m.prisme("terre", c, r * 0.92, r * 0.92, c[1] + r * 1.2, c[1] + r * 1.32, cotes=8)
	if plante == "seche":
		for _ in range(5):
			a = (c[0] + rng.uniform(-0.03, 0.03), c[1] + r * 1.3, c[2] + rng.uniform(-0.03, 0.03))
			m.tube("plante_morte", a, (a[0] + rng.uniform(-0.12, 0.12), a[1] + rng.uniform(0.15, 0.35), a[2] + rng.uniform(-0.12, 0.12)), 0.006, 0.003, cotes=3, bouts=False)
	elif plante == "verte":
		for _ in range(4):
			cc = (c[0] + rng.uniform(-0.05, 0.05), c[1] + r * 1.4 + rng.uniform(0.05, 0.15), c[2] + rng.uniform(-0.05, 0.05))
			t = rng.uniform(0.09, 0.14)
			ang = rng.uniform(0, math.pi)
			m.carte("feuillage_haie", cc, (math.cos(ang) * t, 0, math.sin(ang) * t), (0, t, 0), normale=(0, 1, 0))


def table_serre():
	"""Table de culture 2,4 × 0,85 × 0,9 m (centre au sol) : plateau de lattes, pieds métalliques,
	pots de terre cuite, arrosoir."""
	m = Modele("TableSerre")
	for i in range(6):
		m.boite("bois_table", (0, 0.83, -0.375 + i * 0.15), (2.4, 0.04, 0.13))
	for x in (-1.1, 1.1):
		for z in (-0.38, 0.38):
			m.boite("metal_vert", (x, 0.41, z), (0.05, 0.82, 0.05))
		m.boite("metal_vert", (x, 0.2, 0), (0.04, 0.04, 0.8))
	m.boite("metal_vert", (0, 0.2, 0.38), (2.2, 0.04, 0.04))
	m.boite("bois_table", (0, 0.22, 0), (2.2, 0.025, 0.7))
	rng = np.random.default_rng(61)
	# Pots le long des deux bords : le milieu du plateau reste libre (plaque M71, étiquettes).
	for i in range(14):
		x = -1.05 + (i % 7) * 0.35 + rng.uniform(-0.05, 0.05)
		z = (0.27 if i < 7 else -0.27) + rng.uniform(-0.04, 0.04)
		pot(m, (x, 0.85, z), rng.uniform(0.06, 0.085), "seche" if rng.random() < 0.6 else "verte", rng)
	for i in range(4):
		pot(m, (-0.8 + i * 0.4, 0.235, rng.uniform(-0.2, 0.2)), 0.07, "", rng)
	return m.construire()


def comptoir():
	"""Comptoir du kiosque 2 × 0,9 × 0,7 m : caisson peint, plateau stratifié, radio d'époque, classeur."""
	m = Modele("Comptoir")
	m.boite("metal_vert", (0, 0.44, 0), (2.0, 0.88, 0.66))
	m.boite("plastique_beige", (0, 0.89, 0), (2.06, 0.03, 0.72))
	m.boite("noir_mat", (0, 0.05, 0.31), (1.96, 0.1, 0.05))
	for x in (-0.5, 0.5):
		m.boite("metal_gris", (x, 0.6, 0.335), (0.3, 0.02, 0.01))
	# Radio (là où cour.gd posait une boîte : x -1, au-dessus du plateau).
	r = (-1.0 + 1.0, 0.0, 0.0)
	rx = -1.0
	m.boite("plastique_beige", (rx, 1.05, 0), (0.5, 0.3, 0.3))
	m.boite("noir_mat", (rx - 0.08, 1.05, 0.152), (0.26, 0.2, 0.01))
	for i in range(2):
		m.prisme("noir_mat", (rx + 0.12 + i * 0.08, 0, 0.16), 0.025, 0.025, 1.0, 1.0 + 0.001, cotes=10)
		m.tube("noir_mat", (rx + 0.12 + i * 0.08, 1.0, 0.15), (rx + 0.12 + i * 0.08, 1.0, 0.18), 0.025, 0.022, cotes=10)
	m.tube("metal_gris", (rx + 0.2, 1.2, -0.1), (rx + 0.35, 1.65, -0.15), 0.006, 0.004, cotes=4)
	m.boite("classeur_bleu", (0.4, 0.92, -0.05), (0.32, 0.04, 0.25), rot=(0, 12, 0))
	m.boite("papier", (0.75, 0.912, 0.05), (0.21, 0.004, 0.3), rot=(0, -8, 0))
	return m.construire()


def armoire_secours():
	"""Armoire murale de premiers secours 0,6 × 0,7 × 0,2 m (repère au dos, au centre), croix verte."""
	m = Modele("ArmoireSecours")
	m.boite("blanc_casse", (0, 0, 0.1), (0.6, 0.7, 0.2))
	m.boite("croix_verte", (0, 0.05, 0.203), (0.08, 0.26, 0.01))
	m.boite("croix_verte", (0, 0.05, 0.203), (0.26, 0.08, 0.01))
	m.boite("metal_gris", (0.24, -0.1, 0.21), (0.02, 0.1, 0.02))
	return m.construire()


def etagere():
	"""Étagère métallique de maintenance 4 × 2 × 0,6 m : montants, quatre tablettes, cartons, bidons,
	rouleau de câble."""
	m = Modele("Etagere")
	for x in (-1.98, -0.66, 0.66, 1.98):
		for z in (-0.28, 0.28):
			m.boite("metal_gris", (x, 1.0, z), (0.04, 2.0, 0.04))
	for y in (0.1, 0.65, 1.2, 1.75):
		m.boite("metal_gris", (0, y, 0), (4.0, 0.03, 0.6))
	rng = np.random.default_rng(71)
	for y in (0.115, 0.665, 1.215, 1.765):
		x = -1.9
		while x < 1.8:
			w = rng.uniform(0.3, 0.6)
			kind = rng.random()
			if kind < 0.45:
				h = rng.uniform(0.2, 0.4)
				m.boite("carton", (x + w / 2, y + h / 2, rng.uniform(-0.05, 0.05)), (w, h, rng.uniform(0.35, 0.5)), rot=(0, rng.uniform(-6, 6), 0))
			elif kind < 0.7:
				for k in range(int(w / 0.18)):
					m.prisme("metal_jaune" if rng.random() < 0.5 else "metal_vert", (x + 0.09 + k * 0.18, 0, rng.uniform(-0.1, 0.1)), 0.075, 0.075, y, y + 0.24, cotes=10)
			elif kind < 0.82:
				m.tube("caoutchouc", (x + w / 2, y + 0.15, -0.15), (x + w / 2, y + 0.15, 0.15), 0.15, 0.15, cotes=12)
			x += w + rng.uniform(0.03, 0.15)
	return m.construire()


def etabli():
	"""Établi 2,2 × 0,9 × 0,9 m (plateau à 0,9 m : l'émetteur O71 y est posé) : plateau épais, pieds,
	étau, caisse à outils, chiffon, outils."""
	m = Modele("Etabli")
	m.boite("bois_table", (0, 0.86, 0), (2.2, 0.08, 0.9))
	for x in (-1.0, 1.0):
		for z in (-0.38, 0.38):
			m.boite("metal_gris", (x, 0.41, z), (0.06, 0.82, 0.06))
		m.boite("metal_gris", (x, 0.15, 0), (0.05, 0.05, 0.8))
	m.boite("planche", (0, 0.16, 0), (2.0, 0.03, 0.78))
	# Étau (côté ouest, loin de l'émetteur posé à x = -0.6).
	m.boite("metal_vert", (-0.95, 0.95, 0.32), (0.18, 0.1, 0.16))
	m.boite("metal_vert", (-0.95, 1.0, 0.42), (0.18, 0.12, 0.04))
	m.tube("metal_gris", (-0.95, 0.98, 0.44), (-0.95, 0.98, 0.6), 0.012, 0.012, cotes=5)
	# Caisse à outils (bout est) et outils le long du bord nord : l'émetteur (x -0,6), sa recharge
	# (x -0,05, z 0,38) et le journal (x 0,6) restent dégagés.
	m.boite("metal_jaune", (0.92, 1.0, 0.3), (0.32, 0.2, 0.2))
	m.boite("noir_mat", (0.92, 1.115, 0.3), (0.2, 0.03, 0.03))
	m.boite("metal_gris", (0.25, 0.905, -0.36), (0.25, 0.01, 0.03), rot=(0, 10, 0))
	m.boite("caoutchouc", (0.07, 0.91, -0.37), (0.1, 0.02, 0.035), rot=(0, 10, 0))
	m.boite("bois_table", (-0.25, 0.91, -0.35), (0.12, 0.025, 0.03), rot=(0, -20, 0))
	m.boite("metal_gris", (-0.33, 0.915, -0.33), (0.08, 0.035, 0.05), rot=(0, -20, 0))
	# Bidons sous l'établi.
	for x in (-0.6, -0.35, 0.5):
		m.prisme("metal_vert", (x, 0, -0.1), 0.1, 0.1, 0.175, 0.45, cotes=10)
	return m.construire()


def meuble_relais():
	"""Bureau du relais 3 × 0,78 × 0,8 m : plateau, caisson à tiroirs, moniteur cathodique beige
	(repère cour.gd : écran au centre), clavier, dossiers et classeurs."""
	m = Modele("MeubleRelais")
	m.boite("plastique_beige", (0, 0.76, 0), (3.0, 0.04, 0.8))
	m.boite("metal_gris", (-1.15, 0.37, 0), (0.6, 0.74, 0.74))
	for k in range(3):
		m.boite("plastique_beige", (-1.15, 0.15 + k * 0.23, 0.375), (0.55, 0.2, 0.01))
		m.boite("noir_mat", (-1.15, 0.22 + k * 0.23, 0.385), (0.15, 0.02, 0.02))
	for z in (-0.36, 0.36):
		m.boite("metal_gris", (1.45, 0.37, z), (0.05, 0.74, 0.05))
	m.boite("metal_gris", (0.4, 0.5, -0.38), (2.0, 0.4, 0.02))
	# Moniteur (cour.gd le posait en (0, 1.0, 0) du meuble).
	m.boite("plastique_beige", (0, 0.81, 0), (0.3, 0.06, 0.25))
	m.boite("plastique_beige", (0, 1.06, 0.0), (0.46, 0.4, 0.38))
	m.boite("plastique_beige", (0, 1.04, -0.25), (0.34, 0.3, 0.2))
	m.boite("ecran_crt", (0, 1.07, 0.195), (0.36, 0.28, 0.01))
	m.boite("plastique_beige", (0, 0.795, 0.3), (0.46, 0.03, 0.17), rot=(4, 0, 0))
	rng = np.random.default_rng(81)
	for i in range(7):
		m.boite("classeur_bleu" if i % 3 else "classeur_rouge", (0.9 + i * 0.07, 0.93, -0.25), (0.06, 0.3, 0.26), rot=(0, 0, rng.uniform(-3, 3)))
	# Pile de papiers près de l'écran (la fiche de transfert et la radio sont posées par le jeu).
	for k in range(4):
		m.boite("papier", (-0.55 + rng.uniform(-0.03, 0.03), 0.785 + k * 0.012, 0.15), (0.22, 0.01, 0.3), rot=(0, rng.uniform(-10, 10), 0))
	return m.construire()


def classeur_metal():
	"""Armoire à dossiers métallique 0,5 × 1,3 × 0,6 m (centre au sol)."""
	m = Modele("ClasseurMetal")
	m.boite("metal_gris", (0, 0.65, 0), (0.5, 1.3, 0.6))
	for k in range(4):
		y = 0.18 + k * 0.31
		m.boite("metal_gris", (0, y, 0.305), (0.46, 0.28, 0.01))
		m.boite("noir_mat", (0, y + 0.08, 0.315), (0.12, 0.02, 0.02))
		m.boite("papier", (0, y + 0.03, 0.312), (0.07, 0.04, 0.005))
	return m.construire()


def panneau_liege():
	"""Panneau d'affichage en liège 0,9 × 0,6 m (repère au dos, au centre ; face +Z), notes punaisées."""
	m = Modele("PanneauLiege")
	m.boite("bois_table", (0, 0, 0.012), (0.92, 0.62, 0.024))
	m.boite("carton", (0, 0, 0.026), (0.84, 0.54, 0.006))
	rng = np.random.default_rng(111)
	for i in range(7):
		c = (rng.uniform(-0.32, 0.32), rng.uniform(-0.18, 0.18), 0.031 + i * 0.0006)
		m.boite("papier", c, (rng.uniform(0.12, 0.2), rng.uniform(0.15, 0.22), 0.002), rot=(0, 0, rng.uniform(-8, 8)))
		m.boite("classeur_rouge", (c[0], c[1] + 0.08, 0.036), (0.012, 0.012, 0.008))
	return m.construire()


def tuyauterie():
	"""Deux tuyaux le long d'un mur sur 3 m (repère au mur, à la hauteur des tuyaux ; face +Z), colliers,
	une vanne à volant rouge."""
	m = Modele("Tuyauterie")
	for k, (y, r, mat) in enumerate(((0.0, 0.05, "metal_gris"), (-0.16, 0.035, "cuivre"))):
		m.tube(mat, (-1.5, y, 0.09 + k * 0.01), (1.5, y, 0.09 + k * 0.01), r, r, cotes=8, bouts=False)
	for x in (-1.2, -0.2, 0.8):
		m.boite("metal_gris", (x, -0.08, 0.05), (0.04, 0.3, 0.1))
	m.tube("metal_gris", (0.3, 0.0, 0.09), (0.3, 0.0, 0.2), 0.02, 0.02, cotes=6)
	m.tube("classeur_rouge", (0.3, 0.0, 0.2), (0.3, 0.0, 0.22), 0.08, 0.08, cotes=10)
	return m.construire()


def caisses():
	"""Caisses de bois empilées (0,8 × 1,1 × 0,8 m, centre au sol)."""
	m = Modele("Caisses")
	for c, t, r in (((0, 0.25, 0), (0.8, 0.5, 0.6), 0), ((0.05, 0.72, 0.02), (0.6, 0.44, 0.5), 8), ((-0.1, 1.05, -0.02), (0.4, 0.22, 0.35), -5)):
		m.boite("planche", c, t, rot=(0, r, 0))
		for dy in (-t[1] / 2 + 0.03, t[1] / 2 - 0.03):
			m.boite("bois_table", (c[0], c[1] + dy, c[2]), (t[0] + 0.01, 0.05, t[2] + 0.01), rot=(0, r, 0))
	return m.construire()


# =========================================================================

def exporter(chemin):
	bpy.ops.object.select_all(action="SELECT")
	bpy.ops.export_scene.gltf(
		filepath=chemin, export_format="GLB", export_yup=True,
		export_normals=True, export_texcoords=True, export_tangents=False,
		export_materials="EXPORT", export_image_format="AUTO", export_cameras=False,
		export_animations=False, export_skins=False, export_extras=False, export_vertex_color="NONE")
	total = 0
	for o in bpy.context.scene.objects:
		if o.type == "MESH":
			total += sum(len(p.vertices) - 2 for p in o.data.polygons)
	print("%s : %d triangles en tout, %.1f Mo" % (os.path.basename(chemin), total, os.path.getsize(chemin) / 1e6))


def _echantillon(t, u, v):
	n = t.shape[0]
	x = (u % 1.0) * n
	y = (v % 1.0) * n
	i = x.astype(int)
	j = y.astype(int)
	fx, fy = x - i, y - j
	i1, j1 = (i + 1) % n, (j + 1) % n
	i, j = i % n, j % n
	return (t[j, i] * (1 - fx) + t[j, i1] * fx) * (1 - fy) + (t[j1, i] * (1 - fx) + t[j1, i1] * fx) * fy


def ciel():
	"""Ciel gris irrégulier (panorama 2048 × 1024) : nuages sur un plan vu en perspective, plus serrés
	vers l'horizon, éclaircies rares ; sol neutre sous l'horizon. Écrit textures/ciel_cour.png."""
	l, h = 2048, 1024
	nuage = fbm(1024, 201, ((256, 0.45), (96, 0.3), (32, 0.17), (10, 0.08)))
	detail = fbm(1024, 211, ((64, 0.6), (16, 0.4)))
	yy, xx = np.mgrid[0:h, 0:l]
	az = xx / l * 2 * math.pi
	el = (h / 2 - yy - 0.5) / (h / 2) * (math.pi / 2)
	ciel_haut = np.array((0.52, 0.56, 0.6))
	ciel_bas = np.array((0.8, 0.8, 0.77))
	t = np.clip(el / (math.pi / 2), 0, 1) ** 0.55
	rgb = ciel_bas[None, None, :] * (1 - t[:, :, None]) + ciel_haut[None, None, :] * t[:, :, None]
	d = 1.0 / np.tan(np.clip(el, 0.035, None))
	u = 0.5 + np.cos(az) * d * 0.09
	v = 0.5 + np.sin(az) * d * 0.09
	c = _echantillon(nuage, u, v)
	c2 = _echantillon(detail, u * 3.0, v * 3.0)
	couverture = np.clip((c + c2 * 0.25 - 0.42) * 3.2, 0, 1)
	ombre = np.clip((c - 0.55) * 3.0, 0, 1)
	clair = np.array((0.86, 0.86, 0.84))
	fonce = np.array((0.55, 0.57, 0.59))
	col_nuage = clair[None, None, :] * (1 - ombre[:, :, None]) + fonce[None, None, :] * ombre[:, :, None]
	fondu = np.clip(el / 0.12, 0, 1)[:, :, None]
	k = couverture[:, :, None] * fondu
	rgb = rgb * (1 - k) + col_nuage * k
	# Brume vers l'horizon.
	brume = np.exp(-np.clip(el, 0, None) * 9.0)[:, :, None]
	rgb = rgb * (1 - brume * 0.6) + ciel_bas[None, None, :] * brume * 0.6
	# Sous l'horizon : sol neutre, assombri vers le bas.
	sous = el < 0
	sol = np.array((0.42, 0.42, 0.39))
	f = np.clip(-el / 0.4, 0, 1)[:, :, None]
	rgb_sol = ciel_bas[None, None, :] * (1 - f) + sol[None, None, :] * f
	rgb = np.where(sous[:, :, None], rgb_sol, rgb)
	img = bpy.data.images.new("ciel_cour", l, h, alpha=False)
	rgba = np.ones((h, l, 4), dtype=np.float32)
	rgba[:, :, :3] = np.clip(rgb, 0, 1)[::-1]
	img.pixels.foreach_set(rgba.ravel())
	chemin = os.path.normpath(os.path.join(ICI, "..", "..", "textures", "ciel_cour.png"))
	img.filepath_raw = chemin
	img.file_format = "PNG"
	img.save()
	bpy.data.images.remove(img)
	print("ciel_cour.png écrit")


def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	ciel()
	preparer_materiaux()
	arbres()
	banc()
	lampadaire()
	fontaine()
	haie()
	massif()
	jardiniere()
	corbeille()
	tapis_feuilles()
	touffes()
	lierre()
	fenetre()
	fenetre_haute()
	gouttiere()
	pavillon()
	toit_refuge()
	plafonnier()
	table_serre()
	comptoir()
	armoire_secours()
	etagere()
	etabli()
	meuble_relais()
	classeur_metal()
	panneau_liege()
	tuyauterie()
	caisses()
	exporter(SORTIE)


if __name__ == "__main__":
	main()
