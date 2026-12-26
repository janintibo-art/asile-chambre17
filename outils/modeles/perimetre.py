# Fabrique le décor « Au-delà du périmètre » (chapitre 10, v77) : bouleaux, sapins, roseaux,
# passerelle, barque, wagon, halte, pommiers, ruches, longue-vue, poste de garde, barrière, abribus,
# village au loin ; et le ciel d'aube.
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/perimetre.py
# Résultat : modeles/perimetre.glb et textures/ciel_aube.png. Outils et matériaux communs :
# outils/modeles/cour.py et pavillon.py (coordonnées de Godot, en mètres). Chaque meuble tient dans
# la boîte solide que lui donne scripts/perimetre.gd (MEUBLES) : repère au sol, au centre, façade
# vers +Z. modeles/perimetre.glb.import garde « generate_lods=false » : Godot ferait disparaître les
# cartes posées deux fois (feuilles, herbes) en les simplifiant. Les clôtures sont des morceaux de 2 m le long de X.

import math
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)

import bpy  # noqa: E402
import numpy as np  # noqa: E402

import cour  # noqa: E402
import pavillon  # noqa: E402
from cour import Modele, materiau, add, sub, mul, cross, norm  # noqa: E402

SORTIE = os.path.normpath(os.path.join(ICI, "..", "..", "modeles", "perimetre.glb"))
CIEL = os.path.normpath(os.path.join(ICI, "..", "..", "textures", "ciel_aube.png"))


# =========================================================================
# Textures et matériaux
# =========================================================================

def tex_bouleau():
	"""Écorce blanche, traits noirs couchés, bas des plaques un peu rose."""
	n = 512
	rng = np.random.default_rng(1001)
	val = 0.92 + (cour.fbm(n, 1002) - 0.5) * 0.25
	rgb = cour.teinte((0.86, 0.83, 0.77), val)
	rose = np.clip(cour.bruit(n, 60, 1003) - 0.55, 0, 1)[:, :, None]
	rgb = rgb * (1 - rose) + np.array((0.72, 0.55, 0.45)) * rose
	for _ in range(150):
		x, y = rng.integers(0, n), rng.integers(0, n)
		l, e = int(rng.uniform(12, 70)), int(rng.uniform(1, 5))
		xs = (x + np.arange(l)) % n
		for k in range(-e, e + 1):
			garde = np.abs(np.linspace(-1, 1, l)) < math.sqrt(max(0.0, 1 - (k / (e + 0.5)) ** 2))
			rgb[(y + k) % n, xs[garde]] = (0.13, 0.12, 0.12)
	return cour.image("pe_bouleau", rgb)


def tex_sapin():
	"""Une branche de sapin : axe en travers de l'image, aiguilles des deux côtés."""
	n = 512
	rng = np.random.default_rng(1010)
	rgba = np.zeros((n, n, 4), dtype=np.float32)
	def trait(x0, y0, x1, y1, col, e):
		k = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
		xs, ys = np.linspace(x0, x1, k).astype(int), np.linspace(y0, y1, k).astype(int)
		for dx in range(e):
			for dy in range(e):
				x, y = np.clip(xs + dx, 0, n - 1), np.clip(ys + dy, 0, n - 1)
				rgba[y, x] = (*col, 1)
	def rameau(x0, y0, x1, y1, haut):
		trait(x0, y0, x1, y1, (0.2, 0.15, 0.1), 4)
		for t in np.linspace(0.02, 1.0, int(math.dist((x0, y0), (x1, y1)) / 2.6)):
			x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
			a = math.atan2(y1 - y0, x1 - x0)
			for s in (-1, 1):
				ang = a + s * rng.uniform(0.7, 1.1)
				l = haut * rng.uniform(0.75, 1.1) * (1.05 - 0.5 * t)
				c = np.array((0.15, 0.25, 0.16)) * rng.uniform(0.7, 1.35)
				trait(x, y, x + math.cos(ang) * l, y + math.sin(ang) * l, tuple(c), 3)
	rameau(6, n / 2, n - 12, n / 2, 40)
	for i in range(9):
		x = 50 + i * 46
		l = 190 * (1 - (i / 10) ** 1.4)
		for s in (-1, 1):
			rameau(x, n / 2, x + l * 0.62, n / 2 + s * l, 26)
	return cour.image("pe_sapin", rgba[:, :, :3], rgba[:, :, 3])


def tex_brins(nom, graine, tons, nombre, epaisseur, courbure, haut=(0.5, 0.97)):
	"""Brins dressés (roseaux, fougères couchées, blé) sur fond transparent ; le bas est au bas."""
	n = 256
	rng = np.random.default_rng(graine)
	rgba = np.zeros((n, n, 4), dtype=np.float32)
	for _ in range(nombre):
		x0, h = rng.uniform(14, n - 14), rng.uniform(*haut) * n
		p = rng.uniform(-courbure, courbure)
		col = np.array(tons[rng.integers(len(tons))]) * rng.uniform(0.75, 1.2)
		for k in range(int(h)):
			t = k / h
			x = x0 + p * k * t
			w = max(1, int(epaisseur * (1 - t)))
			a, b = max(0, int(x - w)), min(n, int(x + w + 1))
			if b > a:
				rgba[k, a:b, :3] = col * (0.6 + 0.4 * t)
				rgba[k, a:b, 3] = 1
	return cour.image(nom, rgba[:, :, :3], rgba[:, :, 3])


def tex_fougere():
	n = 256
	rng = np.random.default_rng(1021)
	rgba = np.zeros((n, n, 4), dtype=np.float32)
	for k in range(8, n - 6, 8):
		t = k / n
		l = n * 0.44 * math.sin(math.pi * min(1.0, t * 0.92 + 0.12)) ** 0.8
		col = np.array((0.42, 0.36, 0.16)) * (1 - t) + np.array((0.33, 0.4, 0.17)) * t
		for s in (-1, 1):
			for i in range(int(l)):
				x, y = int(n / 2 + s * i), int(k + i * 0.35)
				e = max(2, int(7 * (1 - i / l)))
				if 0 <= x < n and y + e < n:
					rgba[y:y + e, x, :3] = col * rng.uniform(0.8, 1.15)
					rgba[y:y + e, x, 3] = 1
	rgba[:n - 8, n // 2 - 2:n // 2 + 2] = (0.35, 0.25, 0.14, 1)
	return cour.image("pe_fougere", rgba[:, :, :3], rgba[:, :, 3])


def tex_tuiles():
	n = 512
	yy, xx = np.mgrid[0:n, 0:n]
	rang = yy // 32
	c = (xx + (rang % 2) * 16) // 32
	var = np.random.default_rng(1030).random((16, 17))[rang, c]
	val = 0.7 + var * 0.35 + (cour.bruit(n, 20, 1031) - 0.5) * 0.3
	val *= 0.7 + 0.3 * np.sin(((xx + (rang % 2) * 16) % 32) / 32 * math.pi)
	val[(yy % 32) < 4] *= 0.55
	return cour.image("pe_tuiles", cour.teinte((0.52, 0.27, 0.18), val))


def preparer():
	pavillon.preparer()
	or_ = [(0.78, 0.6, 0.2), (0.7, 0.5, 0.16), (0.62, 0.6, 0.24), (0.82, 0.66, 0.3), (0.5, 0.52, 0.22)]
	pommier = [(0.32, 0.42, 0.18), (0.4, 0.47, 0.2), (0.26, 0.35, 0.15), (0.55, 0.5, 0.2)]
	ronce = [(0.2, 0.25, 0.12), (0.3, 0.2, 0.13), (0.16, 0.2, 0.1), (0.36, 0.3, 0.14)]
	# Une seule face : chaque carte est posée deux fois (voir carte), avec la même normale. Avec une
	# carte à deux faces, Godot retourne la normale au dos et une herbe sur deux devient noire.
	alpha = dict(rugosite=0.9, decoupe=True)
	materiau("pe_bouleau", tex_bouleau(), rugosite=0.85)
	materiau("pe_or", cour.tex_feuillage("pe_or", 1005, or_, densite=210, rayon=0.46, taille=(8, 14)), **alpha)
	materiau("pe_pommier", cour.tex_feuillage("pe_pommier", 1006, pommier, densite=300), **alpha)
	materiau("pe_ronce", cour.tex_feuillage("pe_ronce", 1007, ronce, densite=300, rayon=0.48, taille=(9, 15)), **alpha)
	materiau("pe_sapin", tex_sapin(), **alpha)
	materiau("pe_sapin_loin", None, (0.12, 0.18, 0.14), rugosite=1.0)
	materiau("pe_roseau", tex_brins("pe_roseau", 1020, [(0.62, 0.52, 0.3), (0.5, 0.48, 0.25), (0.7, 0.6, 0.38)], 34, 5, 0.22), **alpha)
	materiau("pe_ble", tex_brins("pe_ble", 1022, [(0.5, 0.46, 0.26), (0.4, 0.44, 0.22), (0.6, 0.52, 0.3)], 46, 3, 0.4, (0.35, 0.8)), **alpha)
	materiau("pe_fougere", tex_fougere(), **alpha)
	materiau("pe_feuilles", bpy.data.images["feuilles_mortes"], **alpha)
	materiau("pe_massette", None, (0.24, 0.13, 0.07), rugosite=1.0)
	materiau("pe_tuiles", tex_tuiles(), rugosite=0.9)
	materiau("pe_platre", cour.tex_pierre("pe_platre", (0.82, 0.74, 0.58), 1032, 0.35), rugosite=0.95)
	materiau("pe_pierre", cour.tex_pierre("pe_pierre", (0.55, 0.52, 0.47), 1033, 0.9), rugosite=0.95)
	materiau("pe_beton", cour.tex_pierre("pe_beton", (0.62, 0.62, 0.6), 1034, 0.4), rugosite=0.95)
	materiau("pe_traverse", cour.tex_bois("pe_traverse", (0.27, 0.22, 0.18), 1035, lames=False), rugosite=0.95)
	materiau("pe_planche", cour.tex_bois("pe_planche", (0.52, 0.45, 0.36), 1036), rugosite=0.9)
	materiau("pe_blanc", cour.tex_metal("pe_blanc", (0.86, 0.85, 0.8), 1037, 0.12), rugosite=0.7)
	materiau("pe_vert", cour.tex_metal("pe_vert", (0.16, 0.34, 0.27), 1038, 0.2), rugosite=0.6)
	materiau("pe_rouille", cour.tex_metal("pe_rouille", (0.45, 0.25, 0.16), 1039, 0.9), rugosite=0.85, metallique=0.2)
	materiau("pe_wagon", cour.tex_bois("pe_wagon", (0.5, 0.2, 0.14), 1040), rugosite=0.9)
	materiau("pe_rouge", cour.tex_metal("pe_rouge", (0.72, 0.13, 0.09), 1041, 0.1), rugosite=0.5)
	materiau("pe_bleu", cour.tex_metal("pe_bleu", (0.16, 0.36, 0.56), 1042, 0.1), rugosite=0.5)
	materiau("pe_jaune", cour.tex_metal("pe_jaune", (0.88, 0.66, 0.14), 1043, 0.1), rugosite=0.5)
	materiau("pe_zinc", cour.tex_metal("pe_zinc", (0.55, 0.58, 0.6), 1044, 0.1), rugosite=0.4, metallique=0.6)
	materiau("pe_pomme", None, (0.75, 0.16, 0.08), rugosite=0.35)
	materiau("pe_vitre", None, (0.35, 0.45, 0.5), rugosite=0.08, metallique=0.5)
	materiau("pe_chaud", None, (1.0, 0.72, 0.35), rugosite=0.5, emission=(1.0, 0.62, 0.25), force=2.2)
	materiau("pe_chaud_loin", None, (1.0, 0.75, 0.4), rugosite=0.5, emission=(1.0, 0.66, 0.28), force=9.0)
	materiau("pe_froid", None, (0.85, 0.95, 1.0), rugosite=0.5, emission=(0.8, 0.93, 1.0), force=2.5)
	materiau("pe_papier", None, (0.9, 0.87, 0.77), rugosite=0.9)
	materiau("pe_noir", None, (0.05, 0.05, 0.055), rugosite=0.6)


# =========================================================================
# Végétation
# =========================================================================

def carte(m, mat, c, a, b, normale):
	"""Une carte visible des deux côtés, éclairée pareil des deux côtés."""
	m.carte(mat, c, a, b, normale=normale)
	m.carte(mat, c, mul(a, -1), b, uv=((1, 0), (0, 0), (0, 1), (1, 1)), normale=normale)


def carte_dressee(m, mat, x, z, l, h, a, y=0.0, penche=0.0):
	"""Carte verticale posée au sol, d'angle a, éclairée comme le sol (normale vers le haut)."""
	u = (math.cos(a) * l / 2, 0, math.sin(a) * l / 2)
	v = (-math.sin(a) * penche, h / 2, math.cos(a) * penche)
	carte(m, mat, add((x, y, z), v), u, v, (0, 1, 0))


def feuillage(m, mat, centre, rayons, n, rng, taille=0.6):
	for _ in range(n):
		d = norm((rng.normal(), rng.normal(), rng.normal()))
		c = tuple(centre[i] + d[i] * rayons[i] * rng.uniform(0.45, 1.0) for i in range(3))
		ref = norm(add(d, tuple(rng.uniform(-0.8, 0.8) for _ in range(3))))
		a = norm(cross(ref, (0, 1, 0) if abs(ref[1]) < 0.9 else (1, 0, 0)))
		b = cross(ref, a)
		t = taille * rng.uniform(0.75, 1.25)
		n_ = norm(add(sub(c, centre), (0, rayons[1] * 0.4, 0)))
		carte(m, mat, c, mul(a, t), mul(b, t), n_)


def bouleau(nom, graine, h):
	"""Bouleau élancé, feuilles dorées ; tronc de 11 cm de rayon au plus."""
	m = Modele(nom)
	rng = np.random.default_rng(graine)
	p, r, v0 = (0, -0.05, 0), 0.115, 0.0
	for k in range(6):
		q = (p[0] + rng.uniform(-0.09, 0.09), h * (k + 1) / 6, p[2] + rng.uniform(-0.09, 0.09))
		m.tube("pe_bouleau", p, q, r, r * 0.8, cotes=8, bouts=False, v_echelle=0.6, u_tours=1.0, depart_v=v0)
		v0 += 0.6 * h / 6
		p, r = q, r * 0.8
		if k >= 1:
			for _ in range(2):
				a = rng.uniform(0, 2 * math.pi)
				l = rng.uniform(0.7, 1.3) * (1.25 - k * 0.12)
				b = (p[0] + math.cos(a) * l, p[1] + l * 0.7, p[2] + math.sin(a) * l)
				m.tube("pe_bouleau", p, b, r * 0.5, 0.012, cotes=5, bouts=False)
				feuillage(m, "pe_or", (b[0], b[1] - 0.15, b[2]), (0.75, 0.8, 0.75), 9, rng, 0.5)
	feuillage(m, "pe_or", (p[0], p[1] - 0.2, p[2]), (0.7, 1.0, 0.7), 14, rng, 0.5)
	return m.construire()


def sapin():
	"""Sapin de 8 m : étages de branches qui retombent."""
	m = Modele("PeSapin")
	rng = np.random.default_rng(1050)
	m.tube("ecorce", (0, -0.05, 0), (0, 7.6, 0), 0.19, 0.03, cotes=8, bouts=False)
	# Un cœur sombre : de loin, quand les aiguilles sont trop fines, le sapin garde son volume.
	for y, r, h in ((1.3, 0.95, 2.6), (2.9, 0.75, 2.5), (4.5, 0.52, 2.3), (6.0, 0.3, 1.9)):
		m.prisme("pe_sapin_loin", (0, 0, 0), r, 0.02, y, y + h, cotes=7, angle0=y * 31)
	for k in range(15):
		y = 1.25 + k * 0.44
		l = 2.2 * (1 - k / 15.8)
		n = 8 if k < 10 else 6
		for i in range(n):
			a = 2 * math.pi * (i + 0.5 * (k % 2)) / n + rng.uniform(-0.2, 0.2)
			u = (math.cos(a), 0, math.sin(a))
			demi = (u[0] * l / 2, -l * 0.2, u[2] * l / 2)
			cote = (-u[2] * l * 0.45, 0, u[0] * l * 0.45)
			carte(m, "pe_sapin", (demi[0], y + demi[1], demi[2]), demi, cote, norm((u[0], 1.1, u[2])))
	return m.construire()


def sapin_loin():
	m = Modele("PeSapinLoin")
	m.prisme("pe_sapin_loin", (0, 0, 0), 0.2, 0.15, 0, 1.4, cotes=5)
	for y, r, h in ((1.0, 2.0, 3.2), (3.0, 1.5, 3.0), (5.0, 1.0, 3.2)):
		m.prisme("pe_sapin_loin", (0, 0, 0), r, 0.02, y, y + h, cotes=5, angle0=y * 20)
	return m.construire()


def pommes():
	"""Les pommes d'un pommier (à poser au même endroit que ArbrePetit) et celles tombées dessous."""
	m = Modele("PePommes")
	rng = np.random.default_rng(1060)
	for _ in range(34):
		d = norm((rng.normal(), rng.normal() * 0.7 - 0.25, rng.normal()))
		m.boule("pe_pomme", (d[0] * 1.45, 3.45 + d[1] * 1.35, d[2] * 1.45), (0.06, 0.055, 0.06), subdiv=1, normales_spheriques=True)
	for _ in range(12):
		a, r = rng.uniform(0, 6.28), rng.uniform(0.5, 1.7)
		m.boule("pe_pomme", (math.cos(a) * r, 0.045, math.sin(a) * r), (0.055, 0.05, 0.055), subdiv=1, normales_spheriques=True)
	return m.construire()


def touffes():
	for nom, mat, n, r, l, h, graine in (("PeRoseaux", "pe_roseau", 9, 0.55, 0.9, 1.7, 1), ("PeHautesHerbes", "pe_ble", 7, 0.5, 0.9, 0.62, 2)):
		m = Modele(nom)
		rng = np.random.default_rng(1070 + graine)
		for i in range(n):
			carte_dressee(m, mat, rng.uniform(-r, r), rng.uniform(-r, r) * 0.6, l, h * rng.uniform(0.8, 1.1), rng.uniform(0, math.pi), y=-0.04)
		if nom == "PeRoseaux":
			for i in range(5):
				x, z, y = rng.uniform(-r, r), rng.uniform(-r, r) * 0.6, rng.uniform(1.25, 1.65)
				m.tube("pe_massette", (x, 0, z), (x + 0.03, y, z), 0.005, 0.005, cotes=4, bouts=False)
				m.tube("pe_massette", (x + 0.03, y, z), (x + 0.035, y + 0.2, z), 0.022, 0.018, cotes=6)
		m.construire()
	m = Modele("PeFougere")
	rng = np.random.default_rng(1080)
	for i in range(9):
		a = 2 * math.pi * i / 9 + rng.uniform(-0.2, 0.2)
		u = (math.cos(a), 0, math.sin(a))
		l = rng.uniform(0.5, 0.7)
		# La fronde monte puis retombe : trois morceaux.
		pts = [(0, 0, 0), (l * 0.35, l * 0.55, 0), (l * 0.75, l * 0.72, 0), (l * 1.1, l * 0.5, 0)]
		for j in range(3):
			p, q = [(u[0] * k[0], k[1], u[2] * k[0]) for k in pts[j:j + 2]]
			w = (-u[2] * 0.2, 0, u[0] * 0.2)
			v0, v1 = j / 3, (j + 1) / 3
			carte_uv = ((0, v0), (1, v0), (1, v1), (0, v1))
			for s, uv in ((1, carte_uv), (-1, ((1, v0), (0, v0), (0, v1), (1, v1)))):
				m.carte("pe_fougere", mul(add(p, q), 0.5), mul(w, s), mul(sub(q, p), 0.5), uv=uv, normale=(0, 1, 0))
	m.construire()
	m = Modele("PeRonces")
	rng = np.random.default_rng(1081)
	m.boule("coeur_feuillage", (0, 0.35, 0), (0.85, 0.55, 0.45), subdiv=1, deformation=0.2, graine=3)
	feuillage(m, "pe_ronce", (0, 0.5, 0), (1.05, 0.62, 0.6), 34, rng, 0.36)
	m.construire()


def feuilles():
	"""Feuilles tombées sur 2,4 m, tournées vers le ciel."""
	m = Modele("PeFeuilles")
	rng = np.random.default_rng(1090)
	for _ in range(46):
		r, a = 1.2 * math.sqrt(rng.random()), rng.uniform(0, 2 * math.pi)
		t, b = rng.uniform(0.13, 0.22), rng.uniform(0, 2 * math.pi)
		q = int(rng.integers(4))
		u0, v0 = (q % 2) * 0.5, (q // 2) * 0.5
		m.carte("pe_feuilles", (math.cos(a) * r, 0.01 + rng.uniform(0, 0.012), math.sin(a) * r), (math.cos(b) * t, 0, math.sin(b) * t), (math.sin(b) * t, 0, -math.cos(b) * t),
			uv=((u0, v0), (u0 + 0.5, v0), (u0 + 0.5, v0 + 0.5), (u0, v0 + 0.5)), normale=(0, 1, 0))
	return m.construire()


def tronc_couche():
	"""Bouleau tombé, 3,2 m le long de X."""
	m = Modele("PeTroncCouche")
	m.tube("pe_bouleau", (-1.55, 0.2, 0.02), (1.55, 0.17, -0.04), 0.2, 0.15, cotes=10, v_echelle=0.6)
	m.tube("pe_bouleau", (0.5, 0.25, 0), (0.85, 0.72, 0.14), 0.05, 0.02, cotes=6)
	m.tube("pe_bouleau", (-0.5, 0.3, 0), (-0.25, 0.62, -0.18), 0.045, 0.02, cotes=6)
	for x, y in ((-0.9, 0.3), (0.1, 0.28), (0.2, 0.22)):
		m.prisme("pv_ocre", (x, 0, 0.17), 0.1, 0.12, y, y + 0.025, cotes=9)
	return m.construire()


def souche():
	m = Modele("PeSouche")
	m.prisme("ecorce", (0, 0, 0), 0.36, 0.27, 0, 0.44, cotes=11)
	m.prisme("pe_planche", (0, 0, 0), 0.25, 0.25, 0.44, 0.45, cotes=11)
	for i in range(5):
		a = i * 1.26
		m.tube("ecorce", (0, 0.15, 0), (math.cos(a) * 0.44, 0.0, math.sin(a) * 0.44), 0.11, 0.03, cotes=5, bouts=False)
	return m.construire()


# =========================================================================
# Clôtures (2 m le long de X) et portillons
# =========================================================================

def clotures():
	m = Modele("PeLisse")  # deux perches de bois et un poteau
	m.tube("ecorce", (-1.0, 0, 0), (-1.0, 1.15, 0), 0.07, 0.06, cotes=7)
	m.tube("pe_planche", (-1.02, 0.95, 0.03), (1.02, 0.92, -0.03), 0.045, 0.04, cotes=6)
	m.tube("pe_planche", (-1.02, 0.5, -0.03), (1.02, 0.53, 0.03), 0.045, 0.04, cotes=6)
	m.construire()
	m = Modele("PePalissade")  # planches blanches de gare
	for i in range(10):
		x = -0.9 + i * 0.2
		m.boite("pe_blanc", (x, 0.52, 0.02), (0.1, 0.96, 0.02))
		m.prisme("pe_blanc", (x, 0, 0.02), 0.05, 0.004, 1.0, 1.07, cotes=4, angle0=0)
	for y in (0.28, 0.8):
		m.boite("pe_blanc", (0, y, -0.01), (2.0, 0.07, 0.04))
	m.boite("pe_blanc", (-1.0, 0.56, -0.02), (0.1, 1.12, 0.1))
	m.construire()
	m = Modele("PeMuret")  # pierres sèches
	rng = np.random.default_rng(1100)
	for rang in range(4):
		x = -1.0
		while x < 0.98:
			l = min(rng.uniform(0.22, 0.45), 1.0 - x)
			if 1.0 - x - l < 0.12:
				l = 1.0 - x
			d = 0.17 - rang * 0.012 + rng.uniform(-0.015, 0.015)
			m.boite("pe_pierre", (x + l / 2, 0.12 + rang * 0.22, 0), (l - 0.015, 0.21, d * 2), rot=(0, rng.uniform(-2, 2), 0), echelle_uv=0.7)
			x += l
	for i in range(5):
		m.boite("pe_pierre", (-0.8 + i * 0.4, 0.94, 0), (0.37, 0.09, 0.4), rot=(0, rng.uniform(-3, 3), rng.uniform(-1.5, 1.5)), echelle_uv=0.7)
	m.construire()
	m = Modele("PeGardeCorps")  # belvédère : poteaux, main courante, câbles
	m.boite("pe_planche", (-1.0, 0.55, 0), (0.09, 1.1, 0.09))
	m.boite("pe_planche", (0, 1.12, 0), (2.0, 0.045, 0.14))
	for i in range(4):
		m.tube("chrome", (-1.0, 0.2 + i * 0.22, 0), (1.0, 0.2 + i * 0.22, 0), 0.006, 0.006, cotes=5, bouts=False)
	m.construire()
	m = Modele("PeGlissiere")  # bord de route
	m.boite("pe_zinc", (-0.95, 0.33, -0.05), (0.06, 0.66, 0.1))
	for y, dz in ((0.52, 0.03), (0.6, 0.06), (0.68, 0.03)):
		m.boite("pe_zinc", (0, y, dz), (2.0, 0.085, 0.012), rot=(0 if dz > 0.05 else (30 if y < 0.6 else -30), 0, 0))
	m.boite("pe_rouge", (-0.95, 0.6, 0.071), (0.08, 0.05, 0.008))
	m.construire()
	m = Modele("PePoteauBeton")  # clôture du périmètre : poteau penché en haut
	m.boite("pe_beton", (0, 1.4, 0), (0.12, 2.8, 0.12))
	m.boite("pe_beton", (0, 2.98, 0.13), (0.11, 0.5, 0.1), rot=(36, 0, 0))
	m.construire()


def portillons():
	"""Vantaux de 1,4 m : gonds à x = 0, le vantail part vers +X."""
	m = Modele("PePortillonBois")
	for i in range(8):
		m.boite("pe_blanc", (0.1 + i * 0.172, 0.62, 0.02), (0.12, 1.1 + 0.1 * math.sin(i / 7 * math.pi), 0.022))
	for y in (0.25, 0.95):
		m.boite("pe_blanc", (0.7, y, -0.01), (1.36, 0.09, 0.035))
	m.boite("pe_blanc", (0.7, 0.6, -0.012), (1.45, 0.08, 0.03), rot=(0, 0, 27))
	m.boite("noir_mat", (1.3, 0.95, 0.05), (0.14, 0.03, 0.03))
	m.construire()
	m = Modele("PePortillonRustique")
	for y in (0.2, 0.52, 0.84, 1.12):
		m.tube("pe_planche", (0.04, y, 0), (1.36, y, 0), 0.036, 0.034, cotes=7)
	m.tube("pe_planche", (0.06, 0.22, 0.04), (1.34, 1.1, 0.04), 0.03, 0.03, cotes=6)
	for x in (0.05, 1.35):
		m.tube("ecorce", (x, 0.08, 0), (x, 1.25, 0), 0.045, 0.042, cotes=7)
	m.construire()
	m = Modele("PePortillonFer")
	for x in (0.03, 1.37):
		m.boite("pe_vert", (x, 1.05, 0), (0.05, 2.0, 0.05))
	for y in (0.08, 1.0, 2.03):
		m.boite("pe_vert", (0.7, y, 0), (1.36, 0.05, 0.04))
	for i in range(9):
		m.tube("pe_vert", (0.17 + i * 0.133, 0.1, 0), (0.17 + i * 0.133, 2.0, 0), 0.011, 0.011, cotes=5, bouts=False)
	m.boite("noir_mat", (1.28, 1.02, 0.03), (0.16, 0.2, 0.05))
	m.construire()
	m = Modele("PeLisseBarriere")  # bras de la dernière barrière, 4,4 m vers +X, pivot à l'origine
	for i in range(8):
		m.boite("pe_rouge" if i % 2 == 0 else "pe_blanc", (0.28 + i * 0.55, 0, 0), (0.55, 0.12, 0.05))
	m.boite("pe_noir", (-0.35, 0, 0), (0.7, 0.2, 0.12))
	m.boite("pe_rouge", (4.4, 0, 0.035), (0.12, 0.12, 0.02))
	m.construire()


# =========================================================================
# Postes et mobilier
# =========================================================================

def borne():
	"""Poste d'étape : pupitre de bois et de zinc, 0,8 × 0,96 × 0,5 m."""
	m = Modele("PeBorne")
	for x in (-0.33, 0.33):
		m.boite("pe_planche", (x, 0.45, 0), (0.09, 0.9, 0.34))
	m.boite("pe_planche", (0, 0.3, 0), (0.62, 0.06, 0.28))
	m.boite("pe_planche", (0, 0.905, 0), (0.8, 0.05, 0.5))
	m.boite("pe_zinc", (0, 0.945, 0), (0.76, 0.03, 0.46))
	return m.construire()


def futs():
	"""Trois fûts : 1,4 × 0,9 × 0,7 m."""
	m = Modele("PeFuts")
	for x, z, mat in ((-0.4, 0.02, "pe_bleu"), (0.12, -0.05, "pe_rouille"), (0.42, 0.06, "pe_bleu")):
		if x == 0.42:
			continue
		for y0, y1 in ((0, 0.29), (0.31, 0.59), (0.61, 0.88)):
			m.prisme(mat, (x, 0, z), 0.28, 0.28, y0, y1, cotes=16)
		for y in (0.29, 0.59):
			m.prisme(mat, (x, 0, z), 0.295, 0.295, y, y + 0.02, cotes=16)
	m.prisme("pe_noir", (-0.4, 0, 0.12), 0.03, 0.03, 0.88, 0.9, cotes=8)
	m.boite("bois_table", (0.55, 0.06, 0), (0.24, 0.12, 0.6))
	return m.construire()


def rideau():
	"""Rideau de fer du quai, 3 × 2,8 m contre la façade (dos à -Z)."""
	m = Modele("PeRideauFer")
	for i in range(18):
		m.boite("pe_zinc", (0, 0.08 + i * 0.145, 0.03), (2.8, 0.11, 0.03), rot=(9, 0, 0))
	m.boite("pe_noir", (0, 1.3, 0.008), (2.8, 2.6, 0.012))
	for x in (-1.45, 1.45):
		m.boite("pe_jaune", (x, 1.35, 0.05), (0.1, 2.7, 0.1))
	m.boite("pe_vert", (0, 2.75, 0.13), (3.0, 0.3, 0.26))
	return m.construire()


def diable():
	"""Diable de manutention chargé de deux colis : 0,6 × 1,2 × 0,6 m."""
	m = Modele("PeDiable")
	for x in (-0.18, 0.18):
		m.tube("pe_rouge", (x, 0.12, -0.1), (x, 1.18, -0.26), 0.016, 0.016, cotes=6)
		m.tube("caoutchouc", (x * 1.35 - 0.02, 0.11, -0.12), (x * 1.35 + 0.02, 0.11, -0.12), 0.11, 0.11, cotes=14)
	for y in (0.35, 0.75, 1.1):
		m.boite("pe_rouge", (0, y, -0.13 - y * 0.12), (0.36, 0.03, 0.02))
	m.boite("pe_zinc", (0, 0.05, 0.08), (0.42, 0.015, 0.3))
	m.boite("carton", (0, 0.24, 0.07), (0.44, 0.36, 0.34))
	m.boite("carton", (0.02, 0.55, 0.04), (0.38, 0.26, 0.3), rot=(0, 6, 0))
	return m.construire()


def indicateur():
	"""Poteau à flèches du carrefour : 2,7 m de haut, quatre bras (le texte est posé par le jeu)."""
	m = Modele("PeIndicateur")
	m.tube("pe_planche", (0, 0, 0), (0, 2.75, 0), 0.075, 0.065, cotes=8)
	m.prisme("pe_planche", (0, 0, 0), 0.1, 0.01, 2.75, 2.88, cotes=8)
	m.prisme("pe_pierre", (0, 0, 0), 0.24, 0.2, 0, 0.16, cotes=7)
	return m.construire()


def fleche():
	"""Un bras de poteau : 1,1 m, pointe vers +X, épaisseur 3 cm, centré en hauteur."""
	m = Modele("PeFleche")
	v = [(0, -0.11, 0.0), (0.95, -0.11, 0.0), (1.1, 0, 0.0), (0.95, 0.11, 0.0), (0, 0.11, 0.0)]
	f = [(x, y, -0.015) for x, y, _ in v] + [(x, y, 0.015) for x, y, _ in v]
	faces = [(0, 1, 2, 3, 4), (5, 6, 7, 8, 9)] + [(i, (i + 1) % 5, 5 + (i + 1) % 5, 5 + i) for i in range(5)]
	m.ajouter("pe_blanc", f, faces, centre=(0.5, 0, 0))
	return m.construire()


def plan_bois():
	"""Panneau de plan sous un petit toit : 1,8 × 2,1 × 0,5 m."""
	m = Modele("PePlan")
	for x in (-0.78, 0.78):
		m.boite("pe_planche", (x, 0.95, -0.02), (0.1, 1.9, 0.1))
	m.boite("pe_planche", (0, 1.25, 0), (1.5, 1.05, 0.05))
	m.boite("pe_papier", (0, 1.25, 0.03), (1.36, 0.9, 0.006))
	for s in (-1, 1):
		m.boite("pe_tuiles", (0, 1.99, s * 0.12), (1.8, 0.03, 0.29), rot=(s * 32, 0, 0))
	return m.construire()


def passerelle():
	"""Morceau de passerelle, 2 m le long de X, 1,6 m de large : planches au niveau du sol (y = 0)."""
	m = Modele("PePasserelle")
	rng = np.random.default_rng(1120)
	for i in range(11):
		m.boite("pe_planche", (-0.91 + i * 0.182, -0.022, rng.uniform(-0.02, 0.02)), (0.165, 0.04, 1.6), rot=(0, rng.uniform(-0.8, 0.8), 0))
	for z in (-0.6, 0.6):
		m.boite("pe_traverse", (0, -0.1, z), (2.0, 0.12, 0.1))
		m.tube("ecorce", (-0.9, -0.6, z * 1.2), (-0.9, 0.95, z * 1.2), 0.05, 0.045, cotes=7)
	return m.construire()


def corde():
	"""Corde de passerelle : 2 m, un peu détendue, pour un seul côté (z = 0)."""
	m = Modele("PeCorde")
	n = 8
	pts = [(-1.0 + 2.0 * i / n, 0.86 - 0.12 * math.sin(math.pi * i / n), 0) for i in range(n + 1)]
	for a, b in zip(pts, pts[1:]):
		m.tube("carton", a, b, 0.014, 0.014, cotes=5, bouts=False)
	return m.construire()


def barque():
	"""Barque à demi pleine d'eau, 3 m le long de X."""
	m = Modele("PeBarque")
	n = 10
	def bord(t, y):
		l = math.sin(math.pi * (0.06 + 0.94 * t)) ** 0.55 * (0.62 if y > 0 else 0.36)
		return (-1.5 + 3.0 * t, y + (0.14 * (2 * t - 1) ** 2 if y > 0 else 0.0), l)
	for i in range(n):
		t0, t1 = i / n, (i + 1) / n
		for s in (-1, 1):
			b = [bord(t0, 0.0), bord(t1, 0.0), bord(t1, 0.42), bord(t0, 0.42)]
			b = [(p[0], p[1], p[2] * s) for p in b]
			m.ajouter("pe_vert", b, [(0, 1, 2, 3)], centre=(0, 0.2, 0))
			m.ajouter("pe_planche", [(p[0], p[1] + 0.001, p[2] - 0.025 * s) for p in b], [(0, 1, 2, 3)] if s < 0 else [(3, 2, 1, 0)])
			m.tube("pe_planche", b[3], b[2], 0.022, 0.022, cotes=5, bouts=False)
	m.boite("pe_planche", (0, 0.06, 0), (2.6, 0.02, 0.7))
	for x in (-0.6, 0.5):
		m.boite("pe_planche", (x, 0.3, 0), (0.24, 0.03, 1.1))
	m.tube("pe_planche", (-1.0, 0.44, 0.3), (1.0, 0.36, 0.1), 0.02, 0.02, cotes=6)
	m.boite("pe_planche", (1.15, 0.36, 0.09), (0.4, 0.02, 0.13))
	return m.construire()


def voie():
	"""Deux mètres de voie ferrée le long de X, écartement réel (1,44 m), rails rouillés."""
	m = Modele("PeVoie")
	for i in range(3):
		m.boite("pe_traverse", (-0.67 + i * 0.67, 0.045, 0), (0.24, 0.09, 2.4))
	for z in (-0.75, 0.75):
		m.boite("pe_rouille", (0, 0.1, z), (2.0, 0.02, 0.13))
		m.boite("pe_rouille", (0, 0.155, z), (2.0, 0.1, 0.02))
		m.boite("pe_zinc", (0, 0.215, z), (2.0, 0.03, 0.065))
	return m.construire()


def wagon():
	"""Wagon couvert abandonné : 5,6 × 3,3 × 2,6 m le long de X, porte entrouverte vers +Z."""
	m = Modele("PeWagon")
	m.boite("pe_rouille", (0, 0.86, 0), (5.5, 0.22, 2.4))
	rng = np.random.default_rng(1130)
	for z in (-1.2, 1.2):
		for k in range(8):
			y = 1.12 + k * 0.24
			if z > 0:
				m.boite("pe_wagon", (-1.8, y, z), (1.9, 0.225, 0.05), rot=(rng.uniform(-1, 1), 0, 0))
				m.boite("pe_wagon", (1.8, y, z), (1.9, 0.225, 0.05), rot=(rng.uniform(-1, 1), 0, 0))
			else:
				m.boite("pe_wagon", (0, y, z), (5.5, 0.225, 0.05))
		for x in (-2.7, -0.86, 0.86, 2.7):
			m.boite("pe_rouille", (x, 1.95, z * 1.03), (0.08, 1.95, 0.06))
	for x in (-2.72, 2.72):
		for k in range(8):
			m.boite("pe_wagon", (x, 1.12 + k * 0.24, 0), (0.05, 0.225, 2.35))
		m.boite("pe_rouille", (x * 1.01, 0.86, 0), (0.06, 0.26, 2.5))
		for z in (-0.85, 0.85):
			m.tube("pe_noir", (x, 0.9, z), (x + math.copysign(0.09, x), 0.9, z), 0.13, 0.17, cotes=12)
	m.boite("pe_noir", (0, 1.95, -0.2), (1.7, 1.9, 0.02))
	m.boite("pe_wagon", (0.62, 1.95, 1.27), (1.6, 1.9, 0.05))
	m.boite("pe_rouille", (0.62, 1.95, 1.3), (0.07, 1.9, 0.03))
	for z in (-1.21, 1.21):
		m.boite("pe_wagon", (0, 2.97, z), (5.5, 0.16, 0.06))
	m.boite("pe_rouille", (0, 2.95, 1.28), (3.4, 0.06, 0.05))
	n = 8
	for i in range(n):
		a0, a1 = math.pi * i / n, math.pi * (i + 1) / n
		p = [(-2.8, 3.0 + 0.32 * math.sin(a0), 1.3 * math.cos(a0)), (2.8, 3.0 + 0.32 * math.sin(a0), 1.3 * math.cos(a0)),
			(2.8, 3.0 + 0.32 * math.sin(a1), 1.3 * math.cos(a1)), (-2.8, 3.0 + 0.32 * math.sin(a1), 1.3 * math.cos(a1))]
		m.ajouter("pe_zinc", p, [(0, 1, 2, 3)], centre=(0, 2.6, 0))
	for x in (-2.75, 2.75):
		v = [(x, 3.0 + 0.32 * math.sin(math.pi * i / n), 1.3 * math.cos(math.pi * i / n)) for i in range(n + 1)]
		m.ajouter("pe_wagon", v, [tuple(range(n + 1))], centre=(0, 2.9, 0))
		m.boite("pe_wagon", (x * 0.99, 2.97, 0), (0.05, 0.16, 2.4))
	for x in (-1.7, 1.7):
		for z in (-0.75, 0.75):
			m.tube("pe_rouille", (x, 0.63, z - 0.05), (x, 0.63, z + 0.05), 0.42, 0.42, cotes=18)
			m.boite("pe_noir", (x, 0.7, z * 1.35), (0.5, 0.22, 0.1))
	return m.construire()


def heurtoir():
	"""Butoir de fin de voie, 0,9 × 1,3 × 2,2 m ; il arrête ce qui vient de -X."""
	m = Modele("PeHeurtoir")
	for z in (-0.75, 0.75):
		m.boite("pe_rouille", (-0.2, 0.6, z), (0.12, 1.2, 0.12))
		m.boite("pe_rouille", (0.1, 0.5, z), (0.1, 1.15, 0.1), rot=(0, 0, 32))
	m.boite("pe_traverse", (-0.32, 1.0, 0), (0.18, 0.32, 2.2))
	for i in range(4):
		m.boite("pe_rouge" if i % 2 else "pe_blanc", (-0.415, 1.0, -0.82 + i * 0.55), (0.012, 0.28, 0.5))
	return m.construire()


def aiguille():
	"""Levier d'aiguillage à contrepoids : 0,8 × 1,2 × 0,5 m."""
	m = Modele("PeAiguille")
	m.boite("pe_traverse", (0, 0.05, 0), (0.8, 0.1, 0.5))
	m.boite("pe_rouille", (0, 0.2, 0), (0.3, 0.2, 0.24))
	m.tube("pe_zinc", (0, 0.25, 0), (0.3, 1.15, 0), 0.02, 0.018, cotes=8)
	m.tube("pe_rouge", (0.25, 1.0, 0), (0.31, 1.18, 0), 0.03, 0.03, cotes=8)
	m.tube("pe_rouille", (0, 0.25, 0), (-0.28, 0.42, 0), 0.02, 0.02, cotes=6)
	m.tube("pe_jaune", (-0.28, 0.42, -0.06), (-0.28, 0.42, 0.06), 0.13, 0.13, cotes=14)
	return m.construire()


def signal():
	"""Sémaphore : mât de 4,6 m, aile rouge, échelle."""
	m = Modele("PeSignal")
	m.boite("pe_beton", (0, 0.1, 0), (0.6, 0.2, 0.6))
	m.tube("pe_blanc", (0, 0.2, 0), (0, 4.6, 0), 0.08, 0.055, cotes=9)
	m.boite("pe_rouge", (0.55, 4.2, 0.09), (1.1, 0.24, 0.025))
	m.boite("pe_blanc", (0.85, 4.2, 0.104), (0.12, 0.24, 0.006))
	m.boite("pe_noir", (-0.16, 4.15, 0.07), (0.16, 0.42, 0.1))
	m.tube("pe_chaud", (-0.16, 4.25, 0.12), (-0.16, 4.25, 0.135), 0.05, 0.05, cotes=12)
	for x in (-0.14, 0.14):
		m.tube("pe_zinc", (x, 0.2, -0.16), (x, 3.9, -0.16), 0.012, 0.012, cotes=5, bouts=False)
	for i in range(13):
		m.tube("pe_zinc", (-0.14, 0.45 + i * 0.27, -0.16), (0.14, 0.45 + i * 0.27, -0.16), 0.009, 0.009, cotes=4, bouts=False)
	return m.construire()


def halte():
	"""Bâtiment de la halte : 6 × 4,6 × 2,8 m, façade et auvent vers +Z."""
	m = Modele("PeHalte")
	m.boite("pe_pierre", (0, 0.25, 0), (6.0, 0.5, 2.8), echelle_uv=0.7)
	m.boite("pe_platre", (0, 1.65, 0), (5.9, 2.4, 2.7), echelle_uv=0.5)
	for x in (-2.97, 2.97):
		for i in range(6):
			m.boite("pe_pierre", (x, 0.7 + i * 0.4, 1.33), (0.12 if i % 2 else 0.2, 0.36, 0.1))
	for s in (-1, 1):
		m.boite("pe_tuiles", (0, 3.42, s * 0.82), (6.5, 0.07, 1.95), rot=(s * 32, 0, 0))
	for x in (-2.95, 2.95):
		m.ajouter("pe_platre", [(x, 2.85, -1.35), (x, 2.85, 1.35), (x, 3.72, 0)], [(0, 1, 2)], centre=(0, 3, 0))
	m.boite("pe_pierre", (1.7, 4.0, -0.4), (0.5, 1.0, 0.5))
	# Porte, guichet allumé, fenêtre aux volets verts.
	m.boite("pe_vert", (0, 1.27, 1.37), (1.0, 2.1, 0.05))
	m.boite("pe_vitre", (0, 1.85, 1.4), (0.7, 0.6, 0.01))
	m.boite("pe_planche", (0, 0.13, 1.42), (1.1, 0.06, 0.1))
	for x, mat in ((-1.8, "pe_chaud"), (1.8, "pe_vitre")):
		m.boite(mat, (x, 1.6, 1.36), (0.9, 1.0, 0.02))
		m.boite("pe_blanc", (x, 1.6, 1.375), (0.04, 1.0, 0.03))
		m.boite("pe_blanc", (x, 1.6, 1.375), (0.9, 0.04, 0.03))
		m.boite("pe_pierre", (x, 1.06, 1.41), (1.1, 0.07, 0.14))
		for s in (-1, 1):
			m.boite("pe_vert", (x + s * 0.7, 1.6, 1.38), (0.44, 1.02, 0.035))
	m.boite("pe_bleu", (0, 2.62, 1.38), (2.6, 0.34, 0.03))
	m.boite("pe_blanc", (0, 2.62, 1.398), (2.5, 0.26, 0.006))
	return m.construire()


def auvent():
	"""Auvent de quai : 5 × 3 × 2 m, deux poteaux de fonte, ouvert dessous."""
	m = Modele("PeAuvent")
	for x in (-1.9, 1.9):
		m.prisme("pe_vert", (x, 0, 0), 0.12, 0.09, 0, 0.35, cotes=8)
		m.prisme("pe_vert", (x, 0, 0), 0.055, 0.05, 0.35, 2.7, cotes=8)
		for s in (-1, 1):
			m.tube("pe_vert", (x, 2.2, 0), (x, 2.72, s * 0.7), 0.025, 0.02, cotes=6)
			m.tube("pe_vert", (x, 2.2, 0), (x + s * 0.6, 2.68, 0), 0.025, 0.02, cotes=6)
	m.boite("pe_vert", (0, 2.72, 0), (4.8, 0.1, 0.1))
	m.boite("pe_zinc", (0, 2.86, 0.48), (5.0, 0.04, 1.05), rot=(-8, 0, 0))
	m.boite("pe_zinc", (0, 2.86, -0.48), (5.0, 0.04, 1.05), rot=(8, 0, 0))
	for i in range(25):
		for z in (-1.0, 1.0):
			m.boite("pe_blanc", (-2.4 + i * 0.2, 2.88, z), (0.12, 0.24, 0.02))
	return m.construire()


def horloge():
	"""Horloge de quai arrêtée, deux faces, 2,9 m : les aiguilles disent 6 h 12."""
	m = Modele("PeHorloge")
	m.prisme("pe_vert", (0, 0, 0), 0.16, 0.12, 0, 0.3, cotes=8)
	m.prisme("pe_vert", (0, 0, 0), 0.06, 0.045, 0.3, 2.35, cotes=8)
	m.tube("pe_vert", (0, 2.62, -0.09), (0, 2.62, 0.09), 0.3, 0.3, cotes=24)
	for s in (-1, 1):
		m.tube("pe_papier", (0, 2.62, s * 0.09), (0, 2.62, s * 0.096), 0.26, 0.26, cotes=24)
		for i in range(12):
			a = math.pi * i / 6
			m.boite("pe_noir", (math.sin(a) * 0.225, 2.62 + math.cos(a) * 0.225, s * 0.098), (0.012, 0.04, 0.004), rot=(0, 0, -math.degrees(a)))
		for a, l, e in ((186, 0.13, 0.02), (72, 0.2, 0.014)):
			b = math.radians(a) * s
			m.boite("pe_noir", (math.sin(b) * l / 2, 2.62 + math.cos(b) * l / 2, s * 0.102), (e, l, 0.004), rot=(0, 0, -a * s))
	return m.construire()


def ruche():
	"""Ruche de bois peint sur pieds : 0,55 × 1,1 × 0,5 m."""
	m = Modele("PeRuche")
	pavillon.pieds(m, "pe_planche", 0.2, 0.17, 0.32, 0.03, 0.03, 6)
	for y, h, mat in ((0.36, 0.06, "pe_planche"), (0.54, 0.28, "pe_blanc"), (0.8, 0.22, "pe_jaune")):
		m.boite(mat, (0, y, 0), (0.5, h, 0.44))
	m.boite("pe_noir", (0, 0.42, 0.222), (0.24, 0.025, 0.006))
	m.boite("pe_planche", (0, 0.385, 0.25), (0.3, 0.02, 0.1))
	m.boite("pe_zinc", (0, 0.94, 0), (0.55, 0.05, 0.5))
	m.boite("pe_pierre", (0.05, 1.01, 0), (0.2, 0.09, 0.16))
	return m.construire()


def echelle_():
	"""Échelle double de cueillette et panier : 0,9 × 2,1 × 1,1 m."""
	m = Modele("PeEchelle")
	for s in (-1, 1):
		for x in (-0.3, 0.3):
			m.tube("pe_planche", (x * 1.25, 0, s * 0.5), (x * 0.8, 2.1, s * 0.03), 0.028, 0.024, cotes=6)
	for i in range(6):
		t = 0.13 + i * 0.145
		y, z, l = 2.1 * t, 0.5 + (0.03 - 0.5) * t, 0.72 - 0.25 * t
		m.tube("pe_planche", (-l / 2, y, z), (l / 2, y, z), 0.02, 0.02, cotes=6)
	return m.construire()


def cagettes():
	"""Cagettes de pommes : 1,1 × 0,6 × 0,5 m."""
	m = Modele("PeCagettes")
	rng = np.random.default_rng(1140)
	def une(x, y, z, a):
		for s in (-1, 1):
			for k in range(2):
				m.boite("bois_table", add(cour.rot_y((0, 0.07 + k * 0.11, s * 0.18), a), (x, y, z)), (0.5, 0.085, 0.014), rot=(0, a, 0))
				m.boite("bois_table", add(cour.rot_y((s * 0.25, 0.07 + k * 0.11, 0), a), (x, y, z)), (0.014, 0.085, 0.36), rot=(0, a, 0))
		m.boite("bois_table", (x, y + 0.02, z), (0.5, 0.02, 0.36), rot=(0, a, 0))
		for i in range(12):
			q = cour.rot_y((-0.19 + (i % 4) * 0.125, 0.19 + rng.uniform(-0.01, 0.02), -0.11 + (i // 4) * 0.11), a)
			m.boule("pe_pomme", add(q, (x, y, z)), (0.055, 0.05, 0.055), subdiv=1, normales_spheriques=True)
	une(-0.28, 0, 0.02, 4)
	une(0.27, 0, -0.02, -3)
	une(-0.02, 0.26, 0, 8)
	return m.construire()


def table_pique_nique():
	"""Table de pique-nique : 1,8 × 0,76 × 1,5 m."""
	m = Modele("PeTablePique")
	for i in range(5):
		m.boite("pe_planche", (0, 0.74, -0.3 + i * 0.15), (1.8, 0.04, 0.135))
	for z in (-0.62, 0.62):
		for i in range(2):
			m.boite("pe_planche", (0, 0.44, z - 0.07 + i * 0.14), (1.8, 0.04, 0.13))
	for x in (-0.6, 0.6):
		m.boite("pe_planche", (x, 0.4, 0), (0.05, 0.09, 1.45))
		for s in (-1, 1):
			m.boite("pe_planche", (x + 0.05, 0.37, s * 0.42), (0.05, 0.82, 0.09), rot=(s * 26, 0, 0))
	return m.construire()


def longue_vue():
	"""Longue-vue à pièces sur pied : 0,6 × 1,6 × 0,8 m, l'oculaire vers +Z."""
	m = Modele("PeLongueVue")
	m.prisme("pe_beton", (0, 0, 0), 0.28, 0.25, 0, 0.12, cotes=12)
	m.prisme("pe_vert", (0, 0, 0), 0.09, 0.07, 0.12, 1.15, cotes=12)
	m.boite("pe_vert", (0, 1.24, 0), (0.12, 0.2, 0.16))
	m.boule("pe_zinc", (0, 1.42, 0), (0.2, 0.15, 0.2), subdiv=2, normales_spheriques=True)
	for x in (-0.075, 0.075):
		m.tube("pe_zinc", (x, 1.42, -0.12), (x, 1.47, -0.38), 0.07, 0.075, cotes=14)
		m.tube("pe_vitre", (x, 1.471, -0.38), (x, 1.472, -0.386), 0.062, 0.062, cotes=14)
		m.tube("pe_noir", (x, 1.4, 0.14), (x, 1.385, 0.27), 0.035, 0.045, cotes=12)
	m.boite("pe_jaune", (0, 1.22, 0.085), (0.08, 0.1, 0.012))
	m.boite("pe_noir", (0, 1.24, 0.093), (0.03, 0.005, 0.004))
	return m.construire()


def orientation():
	"""Table d'orientation en pierre : 1,2 m de diamètre, plateau gravé."""
	m = Modele("PeOrientation")
	m.prisme("pe_pierre", (0, 0, 0), 0.4, 0.32, 0, 0.78, cotes=10)
	m.prisme("pe_pierre", (0, 0, 0), 0.6, 0.6, 0.78, 0.88, cotes=24)
	m.prisme("laiton", (0, 0, 0), 0.54, 0.54, 0.88, 0.886, cotes=24)
	for i in range(8):
		a = i * math.pi / 4
		l = 0.46 if i % 2 == 0 else 0.3
		m.boite("pe_noir", (math.cos(a) * l / 2, 0.888, math.sin(a) * l / 2), (l, 0.004, 0.012), rot=(0, -math.degrees(a), 0))
	return m.construire()


def poste_garde():
	"""Guérite : 2,4 × 2,8 × 2,2 m, vitrée, vide, une lampe froide dedans ; façade vers +Z."""
	m = Modele("PeGuerite")
	m.boite("pe_beton", (0, 0.06, 0), (2.4, 0.12, 2.2))
	m.boite("pe_blanc", (0, 0.6, 0), (2.2, 0.96, 2.0))
	m.boite("pe_rouge", (0, 0.95, 0), (2.22, 0.1, 2.02))
	for x in (-1.06, 1.06):
		for z in (-0.96, 0.96):
			m.boite("pe_blanc", (x, 1.75, z), (0.09, 1.4, 0.09))
	for x in (-0.36, 0.36):
		m.boite("pe_blanc", (x, 1.75, 0.97), (0.05, 1.4, 0.05))
	m.boite("pe_blanc", (0, 1.75, -0.97), (2.1, 1.4, 0.04))
	m.boite("pe_froid", (0, 2.41, 0), (1.2, 0.03, 0.16))
	m.boite("pe_zinc", (0, 2.52, 0), (2.4, 0.12, 2.2))
	m.boite("bois_table", (0, 1.1, 0.6), (1.9, 0.04, 0.5))
	m.boite("pe_noir", (-0.5, 1.2, 0.55), (0.26, 0.14, 0.2))
	m.boite("pe_papier", (0.3, 1.125, 0.62), (0.3, 0.01, 0.22), rot=(0, 12, 0))
	m.prisme("pe_blanc", (0.68, 0, 0.6), 0.035, 0.04, 1.12, 1.21, cotes=10)
	m.boite("pe_noir", (0.7, 1.62, -0.6), (0.44, 0.5, 0.06))
	m.boite("pe_noir", (0.7, 1.3, -0.4), (0.44, 0.06, 0.42))
	m.tube("pe_rouge", (0, 2.58, 0), (0, 2.8, 0), 0.07, 0.06, cotes=12)
	return m.construire()


def pied_barriere():
	"""Moteur de la barrière : 0,5 × 1,1 × 0,5 m."""
	m = Modele("PePiedBarriere")
	m.boite("pe_beton", (0, 0.05, 0), (0.5, 0.1, 0.5))
	m.boite("pe_jaune", (0, 0.55, 0), (0.34, 0.9, 0.34))
	m.boite("pe_noir", (0, 0.72, 0.172), (0.22, 0.1, 0.006))
	m.boite("pe_zinc", (0, 1.02, 0), (0.38, 0.05, 0.38))
	return m.construire()


def projecteur():
	"""Mât de projecteurs : 5 m, deux lampes froides vers +Z."""
	m = Modele("PeProjecteur")
	m.boite("pe_beton", (0, 0.15, 0), (0.5, 0.3, 0.5))
	m.prisme("pe_zinc", (0, 0, 0), 0.08, 0.05, 0.3, 5.0, cotes=9)
	m.boite("pe_zinc", (0, 4.9, 0.05), (1.1, 0.06, 0.06))
	for x in (-0.38, 0.38):
		m.boite("pe_noir", (x, 4.86, 0.18), (0.36, 0.28, 0.16), rot=(28, 0, 0))
		m.boite("pe_froid", (x, 4.82, 0.268), (0.3, 0.22, 0.01), rot=(28, 0, 0))
	return m.construire()


def plots():
	"""Deux blocs de béton de chicane : 1,8 × 0,8 × 0,6 m."""
	m = Modele("PeBloc")
	v = []
	for y, d in ((0, 0.3), (0.25, 0.28), (0.8, 0.12)):
		v += [(-0.9, y, -d), (0.9, y, -d), (0.9, y, d), (-0.9, y, d)]
	faces = [(0, 1, 2, 3), (8, 9, 10, 11)]
	for k in (0, 4):
		faces += [(k + i, k + (i + 1) % 4, k + 4 + (i + 1) % 4, k + 4 + i) for i in range(4)]
	m.ajouter("pe_beton", v, faces, centre=(0, 0.35, 0), echelle_uv=0.6)
	for i in range(3):
		m.boite("pe_jaune", (-0.6 + i * 0.6, 0.53, 0.207), (0.2, 0.34, 0.006), rot=(-16, 0, 0))
	return m.construire()


def abribus():
	"""Abribus de campagne : 3,4 × 2,5 × 1,7 m, ouvert vers +Z, banc dedans, plafonnier allumé."""
	m = Modele("PeAbribus")
	m.boite("pe_beton", (0, 1.2, -0.76), (3.3, 2.4, 0.1), echelle_uv=0.6)
	for x in (-1.6, 1.6):
		m.boite("pe_beton", (x, 1.2, -0.45), (0.1, 2.4, 0.7), echelle_uv=0.6)
		m.boite("pe_bleu", (x, 1.2, 0.35), (0.07, 2.4, 0.07))
		m.boite("pe_vitre", (x, 1.3, 0.1), (0.015, 1.5, 0.42))
	m.boite("pe_bleu", (0, 2.44, 0), (3.4, 0.12, 1.7))
	m.boite("pe_froid", (0, 2.37, -0.1), (1.4, 0.03, 0.12))
	m.boite("pe_planche", (0, 0.46, -0.48), (2.8, 0.05, 0.4))
	for x in (-1.0, 0, 1.0):
		m.boite("pe_beton", (x, 0.22, -0.5), (0.1, 0.44, 0.34))
	m.boite("pe_papier", (0.75, 1.5, -0.7), (0.7, 0.9, 0.012))
	m.boite("pe_blanc", (0.75, 1.5, -0.704), (0.78, 0.98, 0.012))
	m.boite("pe_jaune", (-0.75, 1.55, -0.7), (0.9, 0.62, 0.012))
	return m.construire()


def poteau_bus():
	m = Modele("PePoteauBus")
	m.prisme("pe_beton", (0, 0, 0), 0.2, 0.18, 0, 0.1, cotes=12)
	m.tube("pe_bleu", (0, 0.1, 0), (0, 2.5, 0), 0.032, 0.032, cotes=9)
	m.tube("pe_jaune", (0, 2.45, 0.03), (0, 2.45, 0.05), 0.24, 0.24, cotes=24)
	m.boite("pe_blanc", (0, 1.5, 0.045), (0.34, 0.5, 0.02))
	return m.construire()


def borne_km():
	m = Modele("PeBorneKm")
	m.boite("pe_blanc", (0, 0.24, 0), (0.42, 0.48, 0.24))
	m.tube("pe_jaune", (0, 0.48, -0.12), (0, 0.48, 0.12), 0.21, 0.21, cotes=18)
	return m.construire()


# =========================================================================
# Au loin
# =========================================================================

def maisons():
	"""Un hameau de six maisons aux fenêtres allumées (30 × 9 × 24 m), et le clocher."""
	m = Modele("PeHameau")
	rng = np.random.default_rng(1150)
	for i, (x, z, l, p, h, a) in enumerate(((-11, -6, 9, 7, 4.2, 10), (2, -8, 8, 6, 5.0, -8), (12, -2, 10, 7, 4.0, 25), (-9, 7, 8, 7, 5.4, -20), (3, 5, 9, 6, 4.4, 5), (13, 9, 7, 6, 4.8, -12))):
		m.boite("pe_platre", (x, h / 2 - 0.5, z), (l, h + 1.0, p), rot=(0, a, 0), echelle_uv=0.2)
		haut = p * 0.42
		pts = [(-l / 2 - 0.3, h, -p / 2 - 0.3), (l / 2 + 0.3, h, -p / 2 - 0.3), (l / 2 + 0.3, h, p / 2 + 0.3), (-l / 2 - 0.3, h, p / 2 + 0.3), (-l / 2, h + haut, 0), (l / 2, h + haut, 0)]
		pts = [add(cour.rot_y(q, a), (x, 0, z)) for q in pts]
		m.ajouter("pe_tuiles", pts, [(0, 1, 5, 4), (2, 3, 4, 5), (3, 0, 4), (1, 2, 5), (0, 1, 2, 3)], centre=(x, h + 0.5, z), echelle_uv=0.25)
		for k in range(3):
			for s in (-1, 1):
				if rng.random() < 0.62:
					q = add(cour.rot_y((-l / 2 + l * (k + 0.5) / 3, h * (0.35 if k % 2 else 0.62), s * (p / 2 + 0.03)), a), (x, 0, z))
					m.boite("pe_chaud_loin", q, (0.9, 1.1, 0.05), rot=(0, a, 0))
		for s in (-1, 1):
			q = add(cour.rot_y((s * (l / 2 + 0.03), h * 0.5, 0.8), a), (x, 0, z))
			m.boite("pe_chaud_loin", q, (0.05, 1.1, 0.9), rot=(0, a, 0))
	m.construire()
	m = Modele("PeClocher")
	m.boite("pe_pierre", (0, 6, 0), (4, 14, 4), echelle_uv=0.3)
	m.prisme("ardoise", (0, 0, 0), 3.1, 0.05, 13, 21, cotes=4, angle0=45)
	for s in (-1, 1):
		m.boite("pe_chaud_loin", (s * 2.02, 10.6, 0), (0.05, 2.0, 1.0))
		m.boite("pe_chaud_loin", (0, 10.6, s * 2.02), (1.0, 2.0, 0.05))
	m.boite("pe_platre", (9, 2.5, 0), (14, 7, 7), echelle_uv=0.2)
	pts = [(1.8, 6, -3.8), (16.3, 6, -3.8), (16.3, 6, 3.8), (1.8, 6, 3.8), (2, 9.6, 0), (16, 9.6, 0)]
	m.ajouter("ardoise", pts, [(0, 1, 5, 4), (2, 3, 4, 5), (3, 0, 4), (1, 2, 5), (0, 1, 2, 3)], centre=(9, 6.8, 0), echelle_uv=0.25)
	return m.construire()


def ciel():
	"""Ciel d'aube (panorama 2048 × 1024) : le soleil se lève à l'est (u = 0,25), nuit bleue et
	dernières étoiles à l'ouest, bandes de nuages roses éclairées par-dessous."""
	l, h = 2048, 1024
	nuage = cour.fbm(1024, 1201, ((200, 0.45), (70, 0.3), (26, 0.17), (9, 0.08)))
	yy, xx = np.mgrid[0:h, 0:l]
	az = (xx + 0.5) / l * 2 * math.pi
	el = (h / 2 - yy - 0.5) / (h / 2) * (math.pi / 2)
	est = 0.5 + 0.5 * np.cos(az - math.pi / 2)  # 1 vers le soleil, 0 à l'opposé
	t = np.clip(el / (math.pi / 2), 0, 1)
	def mel(a, b, k):
		return np.asarray(a) * (1 - k[:, :, None]) + np.asarray(b) * k[:, :, None]
	bas = mel((0.55, 0.5, 0.6), (1.0, 0.66, 0.38), est ** 1.6)
	milieu = mel((0.36, 0.42, 0.6), (0.93, 0.74, 0.62), est ** 1.8)
	haut = mel((0.17, 0.24, 0.42), (0.36, 0.5, 0.68), est)
	k1 = np.clip(t / 0.22, 0, 1) ** 0.8
	k2 = np.clip((t - 0.14) / 0.6, 0, 1) ** 0.8
	rgb = bas * (1 - k1[:, :, None]) + milieu * k1[:, :, None]
	rgb = rgb * (1 - k2[:, :, None]) + haut * k2[:, :, None]
	# Étoiles qui s'effacent, à l'ouest et en hauteur.
	rng = np.random.default_rng(1202)
	for _ in range(420):
		y, x = int(rng.uniform(40, 400)), int(rng.uniform(0, l))
		f = (1 - est[y, x]) ** 1.5 * rng.uniform(0.2, 0.8) * min(1.0, t[y, x] * 2.2)
		rgb[y, x] = np.clip(rgb[y, x] + f, 0, 1)
	# Nuages étirés en bandes, sur un plan vu en perspective.
	d = 1.0 / np.tan(np.clip(el, 0.03, None))
	u = 0.5 + np.sin(az) * d * 0.05
	v = 0.5 - np.cos(az) * d * 0.13
	c = cour._echantillon(nuage, u, v) + 0.25 * cour._echantillon(nuage, u * 3.1 + 0.3, v * 3.1)
	couv = np.clip((c - 0.6) * 3.4, 0, 1) * np.clip(el / 0.1, 0, 1)
	eclaire = mel((0.4, 0.4, 0.52), (1.0, 0.62, 0.45), est ** 1.3)
	sombre = mel((0.26, 0.29, 0.42), (0.68, 0.5, 0.52), est ** 1.3)
	ep = np.clip((c - 0.78) * 3.0, 0, 1)[:, :, None]
	rgb = rgb * (1 - couv[:, :, None] * 0.85) + (eclaire * (1 - ep) + sombre * ep) * couv[:, :, None] * 0.85
	# Halo et disque du soleil, à 6 degrés au-dessus de l'horizon.
	el_s = math.radians(6.0)
	cosang = np.sin(el) * math.sin(el_s) + np.cos(el) * math.cos(el_s) * np.cos(az - math.pi / 2)
	ang = np.degrees(np.arccos(np.clip(cosang, -1, 1)))
	halo = np.exp(-ang / 9.0)[:, :, None] * 0.75
	rgb = rgb * (1 - halo) + np.array((1.0, 0.85, 0.58)) * halo
	rgb = np.where((ang < 1.5)[:, :, None], np.array((1.0, 0.93, 0.68)), rgb)
	# Sous l'horizon : brume, puis terre sombre.
	f = np.clip(-el / 0.35, 0, 1)[:, :, None]
	rgb = np.where((el < 0)[:, :, None], bas * (1 - f) + np.array((0.2, 0.2, 0.19)) * f, rgb)
	img = bpy.data.images.new("ciel_aube", l, h, alpha=False)
	rgba = np.ones((h, l, 4), dtype=np.float32)
	rgba[:, :, :3] = np.clip(rgb, 0, 1)[::-1]
	img.pixels.foreach_set(rgba.ravel())
	img.filepath_raw = CIEL
	img.file_format = "PNG"
	img.save()
	bpy.data.images.remove(img)
	print("ciel_aube.png écrit")


def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	ciel()
	preparer()
	bouleau("PeBouleau", 1051, 7.0)
	bouleau("PeBouleauJeune", 1052, 4.6)
	for f in (sapin, sapin_loin, pommes, touffes, feuilles, tronc_couche, souche, clotures, portillons, borne, futs, rideau, diable,
			indicateur, fleche, plan_bois, passerelle, corde, barque, voie, wagon, heurtoir, aiguille, signal, halte, auvent,
			horloge, ruche, echelle_, cagettes, table_pique_nique, longue_vue, orientation, poste_garde, pied_barriere,
			projecteur, plots, abribus, poteau_bus, borne_km, maisons):
		f()
	cour.arbre("PePommier", 1061, 5.0, "pe_pommier", [
		((0.0, 3.4, 0.0), (1.6, 1.25, 1.6)), ((0.7, 3.0, 0.4), (1.0, 0.8, 1.0)), ((-0.6, 3.1, -0.5), (1.0, 0.8, 1.0))], tronc_h=0.4, nb_cartes=130)
	cour.exporter(SORTIE)


if __name__ == "__main__":
	main()
