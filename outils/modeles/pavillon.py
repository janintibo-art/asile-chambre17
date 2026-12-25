# Fabrique le décor du pavillon condamné (chapitre 8, v68) : un centre de réadaptation des années
# 1970, trop bien rangé. Meubles des neuf lieux, postes des sept énigmes, cadres, rideaux, tapis.
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/pavillon.py
# Résultat : modeles/pavillon.glb. Outils, textures et matériaux communs : outils/modeles/cour.py et
# labo.py (coordonnées de Godot, en mètres). Chaque meuble tient dans la boîte solide que lui donne
# scripts/pavillon.gd (MEUBLES) : repère au sol, au centre, façade vers +Z. Les cadres muraux ont
# leur repère au centre, contre le mur.

import math
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)

import bpy  # noqa: E402
import numpy as np  # noqa: E402

import cour  # noqa: E402
import labo  # noqa: E402
from cour import Modele, materiau, image, bruit, fbm, teinte  # noqa: E402

SORTIE = os.path.normpath(os.path.join(ICI, "..", "..", "modeles", "pavillon.glb"))

# Dessus des postes et largeur de chacun (scripts/pavillon.gd : H_POSTE, PROFONDEUR_POSTE, BORNES).
H = 0.86
P = 0.6
HAUT_PANNEAU = {"E57": 1.0, "E58": 1.0, "E59": 1.05, "E60": 1.0, "E62": 1.12, "E63": 1.15}


# =========================================================================
# Textures et matériaux
# =========================================================================

def tex_tissu(nom, base, graine):
	"""Tissu d'ameublement : trame fine et usure douce."""
	n = 256
	yy, xx = np.mgrid[0:n, 0:n]
	trame = 0.05 * np.sin(xx * math.pi / 2) * np.sin(yy * math.pi / 2)
	val = 0.9 + trame + (fbm(n, graine) - 0.5) * 0.22 + (bruit(n, 2, graine + 1) - 0.5) * 0.1
	return image(nom, teinte(base, val))


def tex_bois_droit(nom, base, graine):
	"""Bois à fil droit, discret : fibres longues (le long de U), quelques veines plus sombres."""
	n = 512
	rng = np.random.default_rng(graine)
	yy, xx = np.mgrid[0:n, 0:n]
	derive = (yy + 5.0 * np.sin(xx / n * 2 * math.pi + 1.0) + 2.0 * np.sin(xx / n * 4 * math.pi)) % n
	ligne = np.convolve(np.tile(rng.uniform(0, 1, n), 3), np.ones(3) / 3, "same")[n:2 * n]
	large = np.convolve(np.tile(rng.uniform(0, 1, n), 3), np.ones(33) / 33, "same")[n:2 * n]
	i = derive.astype(int) % n
	val = 0.92 + (ligne[i] - 0.5) * 0.13 + (large[i] - 0.5) * 0.7 + (fbm(n, graine + 3) - 0.5) * 0.08
	return image(nom, teinte(base, val))


def tex_portraits():
	"""Cinq portraits de groupe : quatre silhouettes, et une cinquième presque effacée."""
	h, w = 128, 640
	yy, xx = np.mgrid[0:h, 0:w]
	rgb = np.zeros((h, w, 3), dtype=np.float32)
	for k in range(5):
		x = (xx - k * 128) / 128
		y = yy / h
		ici = (x >= 0) & (x < 1)
		fond = np.array((0.72, 0.64, 0.5)) if k != 3 else np.array((0.82, 0.77, 0.66))
		corps = np.array((0.36, 0.3, 0.24)) if k != 3 else np.array((0.78, 0.72, 0.61))
		rgb[ici] = fond
		rgb[ici & (((x - 0.5) / 0.15) ** 2 + ((y - 0.62) / 0.19) ** 2 < 1)] = corps
		rgb[ici & (((x - 0.5) / 0.34) ** 2 + ((y - 0.08) / 0.36) ** 2 < 1)] = corps
	rgb *= (0.92 + 0.14 * (bruit(640, 5, 841)[:h, :w] - 0.5))[:, :, None]
	return image("portraits", rgb)


def tex_paysage():
	"""Le paysage peint des fausses fenêtres : ciel, collines, un arbre, un chemin. Trop paisible."""
	h, w = 256, 320
	yy, xx = np.mgrid[0:h, 0:w]
	y = yy / h
	x = xx / w
	rgb = np.zeros((h, w, 3), dtype=np.float32)
	haut = np.clip((y - 0.45) / 0.55, 0, 1)[:, :, None]
	rgb[:] = np.array((0.93, 0.86, 0.68)) * (1 - haut) + np.array((0.55, 0.72, 0.78)) * haut
	for base, amp, freq, ph, coul in ((0.52, 0.05, 5.0, 0.3, (0.55, 0.66, 0.6)), (0.42, 0.06, 7.5, 1.9, (0.48, 0.62, 0.42)), (0.3, 0.05, 4.2, 4.0, (0.42, 0.56, 0.32))):
		m = y < base + amp * np.sin(x * freq + ph)
		rgb[m] = coul
	chemin = (y < 0.32) & (np.abs(x - 0.42 - 0.18 * np.sin(y * 9)) < 0.015 + (0.32 - y) * 0.16)
	rgb[chemin] = (0.84, 0.76, 0.58)
	rgb[(np.abs(x - 0.76) < 0.011) & (y > 0.25) & (y < 0.5)] = (0.36, 0.27, 0.2)
	rgb[((x - 0.76) / 0.1) ** 2 + ((y - 0.58) / 0.15) ** 2 < 1] = (0.36, 0.5, 0.29)
	rgb[((x - 0.22) / 0.045) ** 2 + ((y - 0.82) / 0.056) ** 2 < 1] = (0.99, 0.94, 0.74)
	rgb *= 0.95 + 0.1 * bruit(320, 10, 811)[:h, :w, None]
	return image("paysage", rgb)


def tex_tapis():
	"""Tapis : bordures concentriques, couleurs passées."""
	n = 256
	yy, xx = np.mgrid[0:n, 0:n] / n
	d = np.minimum(np.minimum(xx, 1 - xx), np.minimum(yy, 1 - yy))
	rgb = np.zeros((n, n, 3), dtype=np.float32)
	rgb[:] = (0.62, 0.42, 0.37)
	for a, b, coul in ((0.0, 0.03, (0.4, 0.29, 0.25)), (0.05, 0.075, (0.8, 0.73, 0.6)), (0.12, 0.15, (0.38, 0.47, 0.48)), (0.3, 0.315, (0.8, 0.73, 0.6))):
		rgb[(d >= a) & (d < b)] = coul
	rgb *= (0.88 + (fbm(n, 821) - 0.5) * 0.3 + (bruit(n, 2, 822) - 0.5) * 0.16)[:, :, None]
	return image("tapis", rgb)


def preparer():
	labo.preparer()
	materiau("pv_bois", tex_bois_droit("pv_bois", (0.8, 0.62, 0.42), 801), rugosite=0.55)
	materiau("pv_bois_fonce", tex_bois_droit("pv_bois_fonce", (0.46, 0.31, 0.21), 802), rugosite=0.5)
	materiau("pv_ivoire", cour.tex_metal("pv_ivoire", (0.88, 0.83, 0.71), 803, 0.05), rugosite=0.5, metallique=0.05)
	materiau("pv_sauge", cour.tex_metal("pv_sauge", (0.6, 0.65, 0.53), 804, 0.06), rugosite=0.5, metallique=0.1)
	materiau("pv_metal", cour.tex_metal("pv_metal", (0.38, 0.39, 0.39), 805, 0.12), rugosite=0.45, metallique=0.5)
	materiau("pv_brique", tex_tissu("pv_brique", (0.69, 0.44, 0.38), 806), rugosite=0.95)
	materiau("pv_petrole", tex_tissu("pv_petrole", (0.37, 0.49, 0.51), 807), rugosite=0.95)
	materiau("pv_velours", tex_tissu("pv_velours", (0.5, 0.2, 0.18), 808), rugosite=1.0)
	materiau("pv_paysage", tex_paysage(), rugosite=0.7, emission=(0.9, 0.82, 0.62), force=0.06)
	materiau("pv_tapis", tex_tapis(), rugosite=1.0)
	materiau("pv_portraits", tex_portraits(), rugosite=0.6)
	materiau("pv_vert", None, (0.13, 0.27, 0.12), rugosite=0.4)
	materiau("pv_vert_clair", None, (0.22, 0.38, 0.16), rugosite=0.4)
	materiau("pv_pot", None, (0.5, 0.2, 0.12), rugosite=0.5)
	materiau("pv_verre", None, (0.09, 0.13, 0.13), rugosite=0.12, metallique=0.2)
	materiau("pv_trace", None, (0.33, 0.24, 0.16), rugosite=1.0)
	materiau("pv_trace_vide", None, (0.75, 0.62, 0.45), rugosite=1.0)
	materiau("pv_lampe", None, (0.9, 0.82, 0.62), rugosite=0.4, emission=(1.0, 0.84, 0.56), force=1.6)
	materiau("pv_ocre", None, (0.5, 0.31, 0.1), rugosite=0.7)
	materiau("pv_bleu", None, (0.12, 0.22, 0.3), rugosite=0.7)
	materiau("pv_rouge", None, (0.38, 0.1, 0.08), rugosite=0.7)


# =========================================================================
# Formes communes
# =========================================================================

def contour(lx, lz, r, pas=4):
	"""Rectangle aux coins ronds, dans le plan du sol."""
	r = max(0.001, min(r, lx / 2 - 0.001, lz / 2 - 0.001))
	pts = []
	for cx, cz, a0 in ((lx / 2 - r, lz / 2 - r, 0), (-lx / 2 + r, lz / 2 - r, 90), (-lx / 2 + r, -lz / 2 + r, 180), (lx / 2 - r, -lz / 2 + r, 270)):
		for k in range(pas + 1):
			a = math.radians(a0 + 90.0 * k / pas)
			pts.append((cx + r * math.cos(a), cz + r * math.sin(a)))
	return pts


def rond(m, mat, c, t, r, adouci=0.0, pas=4, echelle_uv=1.0):
	"""Bloc aux coins verticaux ronds ; « adouci » arrondit aussi l'arête du haut et du bas."""
	niveaux = [(-t[1] / 2, 0.0), (t[1] / 2, 0.0)]
	if adouci > 0:
		a = min(adouci, t[1] / 2 - 0.001)
		niveaux = [(-t[1] / 2, a), (-t[1] / 2 + a * 0.3, a * 0.3), (-t[1] / 2 + a, 0.0), (t[1] / 2 - a, 0.0), (t[1] / 2 - a * 0.3, a * 0.3), (t[1] / 2, a)]
	v = []
	for y, d in niveaux:
		v += [(c[0] + x, c[1] + y, c[2] + z) for x, z in contour(t[0] - 2 * d, t[2] - 2 * d, max(r - d, 0.004), pas)]
	n = 4 * (pas + 1)
	faces = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(len(niveaux) - 1) for i in range(n)]
	faces += [tuple(range(n)), tuple(range((len(niveaux) - 1) * n, len(niveaux) * n))]
	m.ajouter(mat, v, faces, centre=c, echelle_uv=echelle_uv)


def pieds(m, mat, lx, lz, haut, r=0.022, bas=0.014, cotes=8):
	for sx in (-1, 1):
		for sz in (-1, 1):
			m.prisme(mat, (sx * lx, 0, sz * lz), bas, r, 0.0, haut, cotes=cotes)


def tiroir(m, c, lx, ly, mat="pv_bois"):
	"""Façade de tiroir tournée vers +Z, avec sa poignée en coquille."""
	m.boite(mat, c, (lx, ly, 0.012))
	m.boite("laiton", (c[0], c[1] + 0.005, c[2] + 0.012), (min(0.11, lx * 0.4), 0.02, 0.014))


def livres(m, x0, x1, y, z, prof, rng, haut=(0.17, 0.25)):
	couleurs = ["pv_rouge", "pv_bleu", "pv_ocre", "classeur_bleu", "pv_vert", "papier", "classeur_rouge"]
	x = x0
	while x < x1 - 0.02:
		e = rng.uniform(0.02, 0.045)
		h = rng.uniform(*haut)
		m.boite(couleurs[int(rng.integers(len(couleurs)))], (x + e / 2, y + h / 2, z), (e * 0.92, h, prof * rng.uniform(0.8, 1.0)))
		x += e


# =========================================================================
# Meubles
# =========================================================================

def banc(nom, l, p, tissu):
	m = Modele(nom)
	rond(m, tissu, (0, 0.4, 0), (l, 0.1, p), 0.05, 0.03)
	m.boite("pv_bois", (0, 0.335, 0), (l - 0.06, 0.03, p - 0.05))
	n = 3 if l > 2.5 else 2
	for k in range(n):
		x = -l / 2 + 0.2 + k * (l - 0.4) / (n - 1)
		m.boite("pv_metal", (x, 0.17, 0), (0.04, 0.3, 0.04))
		m.boite("pv_metal", (x, 0.012, 0), (0.05, 0.024, p - 0.06))
	return m.construire()


def comptoir():
	"""Comptoir d'accueil 3,2 × 1,05 × 0,7 m, bouts ronds, façade à lames, plateau stratifié."""
	m = Modele("PvComptoir")
	rond(m, "pv_metal", (0, 0.05, 0), (3.06, 0.1, 0.56), 0.24, pas=6)
	rond(m, "pv_sauge", (0, 0.55, 0), (3.14, 0.9, 0.64), 0.28, pas=6)
	rond(m, "pv_bois", (0, 1.025, 0), (3.2, 0.05, 0.7), 0.3, 0.012, pas=6)
	rond(m, "laiton", (0, 0.93, 0), (3.155, 0.018, 0.655), 0.285, pas=6)
	for k in range(27):
		m.boite("pv_bois", (-1.24 + k * 2.48 / 26, 0.52, 0.318), (0.05, 0.74, 0.022))
	# Un registre, une sonnette et un porte-plaquettes, collés au plateau.
	m.boite("pv_rouge", (0.75, 1.06, -0.05), (0.4, 0.02, 0.28))
	m.boite("papier", (0.75, 1.072, -0.05), (0.38, 0.008, 0.26))
	m.prisme("laiton", (0.1, 0, 0.1), 0.045, 0.03, 1.05, 1.085, cotes=14)
	m.prisme("noir_mat", (0.1, 0, 0.1), 0.008, 0.006, 1.085, 1.1, cotes=8)
	return m.construire()


def casiers():
	"""Casiers 2,4 × 1,9 × 0,5 m : vingt portes identiques, parfaitement numérotées."""
	m = Modele("PvCasiers")
	m.boite("pv_metal", (0, 0.04, 0), (2.36, 0.08, 0.44))
	m.boite("pv_ivoire", (0, 0.98, -0.01), (2.4, 1.84, 0.46))
	for i in range(5):
		for j in range(4):
			x, y = -0.96 + i * 0.48, 0.32 + j * 0.44
			m.boite("pv_sauge" if (i + j) % 2 else "pv_ivoire", (x, y, 0.226), (0.45, 0.41, 0.014))
			m.boite("plaque_noire", (x, y + 0.13, 0.2345), (0.2, 0.012, 0.003))
			m.boite("plaque_noire", (x, y + 0.105, 0.2345), (0.2, 0.012, 0.003))
			m.boite("laiton", (x + 0.17, y - 0.03, 0.238), (0.018, 0.07, 0.014))
			m.boite("papier", (x, y - 0.1, 0.2345), (0.12, 0.05, 0.003))
	return m.construire()


def plante():
	"""Plante d'accueil, deux exemplaires strictement identiques : 0,45 × 1,1 × 0,45 m."""
	m = Modele("PvPlante")
	m.prisme("pv_pot", (0, 0, 0), 0.13, 0.17, 0.0, 0.34, cotes=18)
	m.prisme("pv_pot", (0, 0, 0), 0.185, 0.185, 0.32, 0.37, cotes=18)
	m.prisme("terre", (0, 0, 0), 0.15, 0.15, 0.36, 0.375, cotes=14)
	m.tube("pv_vert", (0, 0.36, 0), (0, 0.92, 0), 0.014, 0.008, cotes=6)
	for etage, (y, l, monte) in enumerate(((0.42, 0.24, 0.05), (0.52, 0.24, 0.09), (0.62, 0.23, 0.12), (0.72, 0.21, 0.14), (0.82, 0.17, 0.16), (0.9, 0.12, 0.19))):
		for k in range(8):
			a = 2 * math.pi * (k + 0.5 * (etage % 2)) / 8
			ca, sa = math.cos(a), math.sin(a)
			w = 0.062
			o = (0, y, 0)
			g = (ca * l * 0.5 - sa * w, y + monte, sa * l * 0.5 + ca * w)
			d = (ca * l * 0.5 + sa * w, y + monte, sa * l * 0.5 - ca * w)
			n = (ca * l * 0.5, y + monte - 0.02, sa * l * 0.5)
			b = (ca * l * 0.92, y + monte * 0.7, sa * l * 0.92)
			mat = "pv_vert_clair" if k % 2 else "pv_vert"
			m.ajouter(mat, [o, g, b, d, n], [(0, 1, 4), (4, 1, 2), (4, 2, 3), (0, 4, 3), (4, 1, 0), (2, 1, 4), (3, 2, 4), (3, 4, 0)])
	return m.construire()


def table(nom, lx, h, lz, plateau, dessous, r=0.06):
	m = Modele(nom)
	rond(m, plateau, (0, h - 0.0175, 0), (lx, 0.035, lz), r, 0.006)
	m.boite(dessous, (0, h - 0.08, lz / 2 - 0.08), (lx - 0.2, 0.09, 0.022))
	m.boite(dessous, (0, h - 0.08, -lz / 2 + 0.08), (lx - 0.2, 0.09, 0.022))
	m.boite(dessous, (lx / 2 - 0.08, h - 0.08, 0), (0.022, 0.09, lz - 0.2))
	m.boite(dessous, (-lx / 2 + 0.08, h - 0.08, 0), (0.022, 0.09, lz - 0.2))
	pieds(m, dessous, lx / 2 - 0.08, lz / 2 - 0.08, h - 0.03, 0.035, 0.02, 10)
	return m


def table_seance():
	return table("PvTableSeance", 1.6, 0.75, 1.6, "stratifie", "pv_bois", 0.14).construire()


def table_jeux():
	"""La même, avec une partie de dominos parfaitement alignée."""
	m = table("PvTableJeux", 1.6, 0.75, 1.6, "stratifie", "pv_bois", 0.14)
	for i in range(9):
		for j in range(3):
			m.boite("papier", (-0.4 + i * 0.1, 0.756, -0.12 + j * 0.12), (0.04, 0.012, 0.08))
			m.boite("noir_mat", (-0.4 + i * 0.1, 0.7625, -0.12 + j * 0.12), (0.034, 0.001, 0.003))
	return m.construire()


def etagere():
	"""Étagère de jeux 2,4 × 1,8 × 0,4 m : boîtes et livres rangés par taille."""
	m = Modele("PvEtagere")
	for x in (-1.185, -0.4, 0.4, 1.185):
		m.boite("pv_bois", (x, 0.9, 0), (0.03, 1.8, 0.38))
	for y in (0.06, 0.5, 0.93, 1.36, 1.785):
		m.boite("pv_bois", (0, y, 0), (2.36, 0.03, 0.38))
	m.boite("pv_bois", (0, 0.9, -0.185), (2.36, 1.76, 0.012))
	m.boite("pv_bois_fonce", (0, 0.025, 0.02), (2.3, 0.05, 0.3))
	rng = np.random.default_rng(831)
	boites = ["pv_rouge", "pv_bleu", "pv_ocre", "pv_vert"]
	for j, y in enumerate((0.075, 0.515, 0.945, 1.375)):
		for i, x in enumerate((-0.79, 0.0, 0.79)):
			if (i + j) % 2 == 0:
				for k in range(4):
					m.boite(boites[(k + i + j) % 4], (x, y + 0.035 + k * 0.066, 0), (0.42 - k * 0.03, 0.06, 0.28))
					m.boite("papier", (x, y + 0.035 + k * 0.066, 0.141), (0.18, 0.03, 0.002))
			else:
				livres(m, x - 0.33, x + 0.33, y, 0, 0.24, rng)
	return m.construire()


def chaises():
	"""Deux chaises d'activité contre le mur : 1,15 × 0,85 × 0,5 m, dossiers côté mur (-Z)."""
	m = Modele("PvChaises")
	for x in (-0.33, 0.33):
		rond(m, "pv_brique", (x, 0.44, 0.02), (0.44, 0.05, 0.42), 0.06, 0.018)
		m.boite("pv_brique", (x, 0.71, -0.2), (0.42, 0.24, 0.03), rot=(-6, 0, 0))
		for sx in (-1, 1):
			m.tube("chrome", (x + sx * 0.19, 0, 0.2), (x + sx * 0.18, 0.42, 0.17), 0.011, 0.011, cotes=7)
			m.tube("chrome", (x + sx * 0.19, 0, -0.21), (x + sx * 0.18, 0.44, -0.17), 0.011, 0.011, cotes=7)
			m.tube("chrome", (x + sx * 0.18, 0.44, -0.17), (x + sx * 0.18, 0.84, -0.225), 0.011, 0.011, cotes=7)
	return m.construire()


def vitrine():
	"""Vitrine aux souvenirs 3,0 × 1,8 × 0,45 m : socle à portes, verre sombre, objets étiquetés."""
	m = Modele("PvVitrine")
	m.boite("pv_bois_fonce", (0, 0.3, 0), (3.0, 0.6, 0.43))
	for k in range(4):
		m.boite("pv_bois_fonce", (-1.11 + k * 0.74, 0.31, 0.219), (0.7, 0.5, 0.012))
		m.boite("laiton", (-1.11 + k * 0.74 + 0.28, 0.33, 0.222), (0.02, 0.07, 0.005))
	m.boite("pv_verre", (0, 1.2, -0.2), (2.94, 1.16, 0.02))
	m.boite("pv_bois_fonce", (0, 1.785, 0), (3.0, 0.03, 0.44))
	for x in (-1.485, -0.5, 0.5, 1.485):
		m.boite("pv_bois_fonce", (x, 1.19, 0.19), (0.03, 1.18, 0.03))
	for x in (-1.485, 1.485):
		m.boite("pv_bois_fonce", (x, 1.19, 0), (0.03, 1.18, 0.4))
	for y in (0.99, 1.4):
		m.boite("pv_bois", (0, y, -0.02), (2.94, 0.02, 0.34))
	# Objets tous identiques sauf un, absent : son étiquette est restée.
	for j, y in enumerate((0.6, 1.0, 1.41)):
		for i in range(8):
			x = -1.29 + i * 0.369
			m.boite("papier", (x, y + 0.02, 0.13), (0.09, 0.035, 0.004), rot=(-20, 0, 0))
			if (i, j) == (4, 1):
				continue
			if j == 0:
				m.prisme("cadran", (x, 0, 0), 0.03, 0.045, y, y + 0.1, cotes=14)
			elif j == 1:
				m.boite("laiton", (x, y + 0.1, -0.02), (0.15, 0.19, 0.015), rot=(-8, 0, 0))
				m.boite("papier", (x, y + 0.1, -0.01), (0.12, 0.16, 0.012), rot=(-8, 0, 0))
			else:
				m.prisme("pv_ocre", (x, 0, 0), 0.02, 0.05, y, y + 0.05, cotes=12)
				m.boule("pv_ocre", (x, y + 0.11, 0), (0.05, 0.06, 0.05), subdiv=2)
	return m.construire()


def fauteuil():
	"""Fauteuil fatigué 0,9 × 0,8 × 0,9 m."""
	m = Modele("PvFauteuil")
	pieds(m, "pv_bois_fonce", 0.36, 0.36, 0.12, 0.025, 0.018)
	rond(m, "pv_petrole", (0, 0.22, 0), (0.86, 0.22, 0.86), 0.08, 0.03)
	rond(m, "pv_petrole", (0, 0.4, 0.08), (0.58, 0.16, 0.66), 0.08, 0.05)
	rond(m, "pv_petrole", (0, 0.53, -0.34), (0.78, 0.54, 0.2), 0.08, 0.06)
	for s in (-1, 1):
		rond(m, "pv_petrole", (s * 0.37, 0.42, 0.02), (0.16, 0.34, 0.84), 0.06, 0.05)
		rond(m, "pv_bois", (s * 0.37, 0.598, 0.12), (0.1, 0.02, 0.5), 0.04)
	return m.construire()


def presse():
	"""Presse à affiches 1,8 × 1,2 × 1,0 m : bâti de fonte, plateau, cylindre, volant."""
	m = Modele("PvPresse")
	for s in (-1, 1):
		m.boite("fonte", (s * 0.6, 0.35, 0), (0.09, 0.7, 0.84))
		m.boite("fonte", (s * 0.6, 0.03, 0), (0.2, 0.06, 0.98))
		m.boite("fonte", (s * 0.6, 0.88, 0), (0.09, 0.42, 0.34))
		m.tube("laiton", (s * 0.6 - 0.05, 0.92, 0), (s * 0.6 + 0.05, 0.92, 0), 0.07, 0.07, cotes=16)
	m.boite("fonte", (0, 0.2, 0), (1.2, 0.08, 0.1))
	m.boite("pv_metal", (0, 0.7, 0), (1.1, 0.06, 0.98))
	m.boite("papier", (0.0, 0.734, 0.2), (0.8, 0.006, 0.52))
	m.boite("pv_bleu", (0.0, 0.738, 0.28), (0.5, 0.002, 0.06), rot=(0, 3, 0))
	m.tube("caoutchouc", (-0.55, 0.9, 0), (0.55, 0.9, 0), 0.15, 0.15, cotes=24)
	m.tube("chrome", (-0.6, 1.08, 0), (0.6, 1.08, 0), 0.03, 0.03, cotes=10)
	m.boite("fonte", (0, 1.14, 0), (1.3, 0.08, 0.2))
	# Volant à droite, poignée.
	for k in range(20):
		a, b = 2 * math.pi * k / 20, 2 * math.pi * (k + 1) / 20
		m.tube("fonte", (0.8, 0.8 + math.sin(a) * 0.36, math.cos(a) * 0.36), (0.8, 0.8 + math.sin(b) * 0.36, math.cos(b) * 0.36), 0.022, 0.022, cotes=6)
	for k in range(5):
		a = 2 * math.pi * k / 5
		m.tube("fonte", (0.8, 0.8, 0), (0.8, 0.8 + math.sin(a) * 0.35, math.cos(a) * 0.35), 0.016, 0.013, cotes=6)
	m.tube("chrome", (0.64, 0.8, 0), (0.86, 0.8, 0), 0.035, 0.035, cotes=12)
	m.tube("pv_bois", (0.8, 1.1, 0.18), (0.9, 1.1, 0.18), 0.018, 0.018, cotes=8)
	# Boîtes d'encre sur la tablette de gauche.
	m.boite("pv_bois", (-0.77, 0.68, 0), (0.26, 0.03, 0.7))
	for k, mat in enumerate(("pv_rouge", "pv_bleu", "pv_ocre")):
		m.prisme(mat, (-0.77, 0, -0.22 + k * 0.22), 0.06, 0.06, 0.695, 0.8, cotes=14)
		m.prisme("chrome", (-0.77, 0, -0.22 + k * 0.22), 0.063, 0.063, 0.8, 0.812, cotes=14)
	return m.construire()


def table_dessin():
	"""Table à dessin 2,4 × 0,85 × 0,8 m : règle, feuilles, crayons."""
	m = table("PvTableDessin", 2.4, 0.85, 0.8, "pv_bois", "pv_bois_fonce", 0.03)
	m.boite("pv_bois_fonce", (0, 0.3, -0.2), (2.2, 0.03, 0.3))
	for k in range(3):
		m.boite("papier", (-0.72 + k * 0.72, 0.853, 0.04), (0.56, 0.006, 0.42), rot=(0, (4, -2, 1)[k], 0))
	m.boite("pv_rouge", (-0.72, 0.857, -0.02), (0.44, 0.002, 0.07), rot=(0, 4, 0))
	m.boite("pv_bleu", (0.0, 0.857, 0.08), (0.36, 0.002, 0.1), rot=(0, -2, 0))
	m.boite("chrome", (0.72, 0.858, -0.06), (0.5, 0.004, 0.035), rot=(0, 8, 0))
	for k in range(4):
		m.tube("pv_bois", (-0.36, 0.375, -0.32 + k * 0.08), (0.7, 0.375, -0.32 + k * 0.08), 0.035, 0.035, cotes=10)
	return m.construire()


def meuble_affiches():
	"""Meuble à plans 1,6 × 1,6 × 0,5 m : tiroirs plats, rouleaux dans le casier du haut."""
	m = Modele("PvMeubleAffiches")
	m.boite("pv_metal", (0, 0.03, 0), (1.5, 0.06, 0.42))
	m.boite("pv_sauge", (0, 0.58, -0.01), (1.6, 1.04, 0.46))
	for k in range(8):
		y = 0.13 + k * 0.127
		m.boite("pv_ivoire", (0, y, 0.226), (1.52, 0.112, 0.012))
		for s in (-1, 1):
			m.boite("chrome", (s * 0.42, y + 0.01, 0.238), (0.12, 0.018, 0.012))
		m.boite("papier", (0, y + 0.01, 0.233), (0.14, 0.04, 0.002))
	for x in (-0.785, 0.785):
		m.boite("pv_sauge", (x, 1.34, -0.01), (0.03, 0.5, 0.46))
	m.boite("pv_sauge", (0, 1.585, -0.01), (1.6, 0.03, 0.46))
	m.boite("pv_metal", (0, 1.34, -0.22), (1.56, 0.5, 0.02))
	for j in range(3):
		for i in range(9 - j):
			r = 0.05
			m.tube("papier" if (i + j) % 4 else "pv_brique", (-0.62 + j * 0.075 + i * 0.155, 1.155 + j * 0.115, -0.2), (-0.62 + j * 0.075 + i * 0.155, 1.155 + j * 0.115, 0.2), r, r, cotes=12)
	return m.construire()


def projecteur():
	"""Projecteur de cinéma 0,6 × 1,3 × 0,6 m (objectif vers -Z) : pied à tiroir, corps, bobines."""
	m = Modele("PvProjecteur")
	m.boite("pv_metal", (0, 0.03, 0), (0.6, 0.06, 0.6))
	m.boite("pv_sauge", (0, 0.4, 0), (0.46, 0.7, 0.46))
	tiroir(m, (0, 0.55, 0.234), 0.4, 0.22, "pv_ivoire")
	tiroir(m, (0, 0.28, 0.234), 0.4, 0.26, "pv_ivoire")
	rond(m, "pv_metal", (0, 0.77, 0), (0.56, 0.04, 0.56), 0.05)
	rond(m, "pv_ivoire", (0, 0.9, 0.02), (0.26, 0.22, 0.4), 0.04, 0.02)
	m.tube("noir_mat", (0, 0.92, -0.16), (0, 0.92, -0.27), 0.05, 0.05, cotes=18)
	m.tube("chrome", (0, 0.92, -0.265), (0, 0.92, -0.29), 0.055, 0.055, cotes=18)
	m.tube("vitre_noire", (0, 0.92, -0.288), (0, 0.92, -0.293), 0.042, 0.042, cotes=18)
	for z, y in ((-0.12, 1.14), (0.14, 1.14)):
		m.boite("pv_metal", (0.05, 1.06, z), (0.03, 0.2, 0.03))
		for x in (0.075, 0.125):
			m.tube("chrome", (x, y, z), (x + 0.006, y, z), 0.125, 0.125, cotes=28)
		m.tube("noir_mat", (0.08, y, z), (0.126, y, z), 0.095, 0.095, cotes=24)
		m.tube("laiton", (0.06, y, z), (0.15, y, z), 0.02, 0.02, cotes=10)
	for k in range(5):
		m.boite("noir_mat", (-0.1305, 0.85 + k * 0.025, 0.06), (0.004, 0.01, 0.2))
	return m.construire()


def canape():
	"""Canapé 2,0 × 0,75 × 0,9 m."""
	m = Modele("PvCanape")
	pieds(m, "pv_bois_fonce", 0.88, 0.36, 0.12, 0.025, 0.018)
	rond(m, "pv_brique", (0, 0.21, 0), (1.96, 0.2, 0.86), 0.07, 0.03)
	for s in (-1, 1):
		rond(m, "pv_brique", (s * 0.42, 0.37, 0.09), (0.82, 0.16, 0.66), 0.07, 0.05)
		rond(m, "pv_brique", (s * 0.42, 0.57, -0.25), (0.82, 0.32, 0.18), 0.07, 0.06)
		rond(m, "pv_brique", (s * 0.92, 0.4, 0.0), (0.16, 0.34, 0.88), 0.06, 0.05)
	rond(m, "pv_brique", (0, 0.46, -0.38), (1.96, 0.56, 0.13), 0.05, 0.04)
	rond(m, "pv_petrole", (0.62, 0.53, 0.0), (0.36, 0.14, 0.34), 0.1, 0.06)
	return m.construire()


def table_basse():
	m = Modele("PvTableBasse")
	rond(m, "pv_bois", (0, 0.38, 0), (1.1, 0.04, 1.1), 0.3, 0.008, pas=8)
	rond(m, "pv_bois_fonce", (0, 0.16, 0), (0.7, 0.025, 0.7), 0.2, pas=6)
	pieds(m, "pv_bois_fonce", 0.38, 0.38, 0.36, 0.028, 0.018, 10)
	for k in range(3):
		m.boite(("pv_bleu", "papier", "pv_ocre")[k], (-0.12, 0.405 + k * 0.009, 0.1), (0.21, 0.008, 0.29), rot=(0, 1.5 * k, 0))
	for k in range(5):
		a = 2 * math.pi * k / 5 - math.pi / 2
		if k != 2:
			m.prisme("cadran", (math.cos(a) * 0.36, 0, math.sin(a) * 0.36), 0.045, 0.05, 0.4, 0.406, cotes=16)
	return m.construire()


def bureau():
	"""Bureau de l'administration 1,8 × 0,78 × 0,9 m (visiteurs vers +Z)."""
	m = Modele("PvBureau")
	m.boite("pv_bois_fonce", (0, 0.76, 0), (1.8, 0.04, 0.9))
	m.boite("pv_vert", (0, 0.7825, 0.02), (1.1, 0.005, 0.56))
	for s in (-1, 1):
		m.boite("pv_metal", (s * 0.64, 0.38, 0), (0.46, 0.72, 0.82))
		for k in range(3):
			m.boite("pv_metal", (s * 0.64, 0.15 + k * 0.23, -0.415), (0.42, 0.21, 0.012))
			m.boite("chrome", (s * 0.64, 0.19 + k * 0.23, -0.427), (0.14, 0.014, 0.012))
	m.boite("pv_metal", (0, 0.46, 0.38), (0.84, 0.54, 0.02))
	# Trois piles de dossiers de même hauteur et deux tampons.
	for k in range(3):
		for j in range(5):
			m.boite(("pv_ocre", "papier")[j % 2], (-0.72 + k * 0.26, 0.79 + j * 0.011, -0.2), (0.22, 0.01, 0.3))
	for x in (0.5, 0.62):
		m.boite("noir_mat", (x, 0.79, -0.1), (0.07, 0.02, 0.04))
		m.tube("pv_bois", (x, 0.8, -0.1), (x, 0.86, -0.1), 0.01, 0.016, cotes=10)
	return m.construire()


def archives():
	"""Rayonnage d'archives 1,6 × 1,9 × 0,45 m : boîtes grises, une seule de travers."""
	m = Modele("PvArchives")
	for x in (-0.785, 0.0, 0.785):
		for z in (-0.2, 0.2):
			m.boite("pv_metal", (x, 0.95, z), (0.03, 1.9, 0.03))
	for y in (0.1, 0.55, 1.0, 1.45, 1.88):
		m.boite("pv_metal", (0, y, 0), (1.6, 0.03, 0.43))
	for j, y in enumerate((0.115, 0.565, 1.015, 1.465)):
		for i in range(12):
			x = -0.695 + i * 0.122 + (0.03 if i > 5 else 0.0)
			travers = (i, j) == (8, 2)
			m.boite("pv_ocre" if travers else "pv_ivoire", (x, y + 0.155, 0.02 if travers else 0.0), (0.108, 0.31, 0.34))
			m.boite("papier", (x, y + 0.2, 0.1915 if travers else 0.1715), (0.07, 0.1, 0.003))
	return m.construire()


# =========================================================================
# Postes des énigmes
# =========================================================================

def poste(etape, l, corps, plateau, facade):
	"""La table d'une énigme (dessus à 0,86 m) et le cadre de son panneau, avec sa lampe. Le panneau
	lui-même, écrit, est posé par le jeu."""
	m = Modele("PvPoste" + etape)
	m.boite("plaque_noire", (0, 0.04, 0), (l - 0.08, 0.08, P - 0.08))
	m.boite(corps, (0, 0.445, 0), (l - 0.03, 0.75, P - 0.03))
	m.boite(plateau, (0, H - 0.02, 0), (l, 0.04, P))
	zf = P / 2 - 0.012
	if facade == "tiroirs":
		n = max(2, round(l / 0.6))
		lt = (l - 0.1) / n
		for i in range(n):
			for j in range(2):
				tiroir(m, (-l / 2 + 0.05 + lt * (i + 0.5), 0.27 + j * 0.34, zf - 0.004), lt - 0.03, 0.31, corps)
	elif facade == "casse":
		n = 3
		lt = (l - 0.1) / n
		for i in range(n):
			for j in range(6):
				y = 0.15 + j * 0.112
				m.boite(plateau, (-l / 2 + 0.05 + lt * (i + 0.5), y, zf - 0.004), (lt - 0.02, 0.098, 0.012))
				m.boite("laiton", (-l / 2 + 0.05 + lt * (i + 0.5), y, zf + 0.004), (0.09, 0.03, 0.006))
	elif facade == "lames":
		n = int((l - 0.12) / 0.09)
		for i in range(n + 1):
			m.boite(plateau, (-(l - 0.14) / 2 + i * (l - 0.14) / n, 0.44, zf - 0.004), (0.05, 0.66, 0.012))
	elif facade == "tole":
		for i in range(2):
			m.boite(corps, (-l / 4 + i * l / 2, 0.45, zf - 0.004), (l / 2 - 0.06, 0.62, 0.012))
			for k in range(6):
				m.boite("noir_mat", (-l / 4 + i * l / 2, 0.22 + k * 0.03, zf + 0.003), (l / 2 - 0.3, 0.012, 0.003))
			m.boite("chrome", ((-1 if i == 0 else 1) * 0.07, 0.55, zf + 0.004), (0.02, 0.12, 0.012))
	if etape == "E61":
		# Console inclinée : les joues suivent le plan des touches.
		c, s = math.cos(math.radians(60)), math.sin(math.radians(60))
		y0, z0 = H + 0.13, 0.0
		for sx in (-1, 1):
			x = sx * (l / 2 - 0.0125)
			v = []
			for dx in (-0.0125, 0.0125):
				v += [(x + dx, H, 0.27), (x + dx, H + 0.012, 0.27), (x + dx, y0 + 0.285 * c + 0.012, z0 - 0.285 * s), (x + dx, H, z0 - 0.285 * s)]
			m.ajouter(corps, v, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], centre=(x, H + 0.1, -0.08))
		m.boite(corps, (0, H + 0.13, -0.258), (l, 0.26, 0.02))
		return m.construire()
	# Cadre du panneau : bas à 0,92 m, face écrite à z = -0,22.
	h = HAUT_PANNEAU[etape]
	bas = H + 0.06
	e = 0.03
	z = -0.245
	for sx in (-1, 1):
		m.boite(plateau, (sx * (l / 2 + e / 2 - 0.006), bas + h / 2, z), (e, h + 2 * e - 0.012, 0.07))
		m.boite(corps, (sx * (l / 2 - 0.06), H + 0.03, z), (0.06, 0.08, 0.04))
	m.boite(plateau, (0, bas + h + e / 2 - 0.006, z), (l, e, 0.07))
	m.boite(plateau, (0, bas - e / 2 + 0.006, z), (l, e, 0.07))
	# Réglette de lecture au-dessus.
	yh = bas + h + 0.07
	for sx in (-1, 1):
		m.tube("laiton", (sx * l * 0.25, bas + h, z), (sx * l * 0.25, yh, z + 0.09), 0.008, 0.008, cotes=6)
	m.boite("pv_metal", (0, yh + 0.012, z + 0.1), (l * 0.62, 0.02, 0.06))
	m.boite("pv_lampe", (0, yh - 0.003, z + 0.1), (l * 0.58, 0.012, 0.035))
	return m.construire()


# =========================================================================
# Murs et sol
# =========================================================================

def cadre(nom, l, h, mat, e=0.05, p=0.035):
	"""Cadre mural autour d'un panneau de l × h m (repère au centre, contre le mur, vers +Z)."""
	m = Modele(nom)
	for sx in (-1, 1):
		m.boite(mat, (sx * (l / 2 + e / 2 - 0.004), 0, p / 2 - 0.01), (e, h + 2 * e - 0.008, p))
	for sy in (-1, 1):
		m.boite(mat, (0, sy * (h / 2 + e / 2 - 0.004), p / 2 - 0.01), (l, e, p))
	return m.construire()


def fausse_fenetre():
	"""Fenêtre peinte 1,5 × 1,2 m : elle donne sur un paysage qui n'existe pas."""
	m = Modele("PvFausseFenetre")
	m.carte("pv_paysage", (0, 0, 0.012), (0.7, 0, 0), (0, 0.55, 0))
	for sx in (-1, 1):
		m.boite("pv_ivoire", (sx * 0.72, 0, 0.03), (0.06, 1.2, 0.06))
	for sy in (-1, 1):
		m.boite("pv_ivoire", (0, sy * 0.57, 0.03), (1.4, 0.06, 0.06))
	m.boite("pv_ivoire", (0, 0, 0.022), (0.035, 1.1, 0.03))
	m.boite("pv_ivoire", (0, 0.12, 0.022), (1.4, 0.03, 0.028))
	m.boite("pv_bois", (0, -0.62, 0.06), (1.6, 0.035, 0.13))
	return m.construire()


def rideau(nom, l, h):
	"""Rideau de velours à plis, h m de haut (repère au sol, contre le mur)."""
	m = Modele(nom)
	n = 28
	v = []
	for y in (0.03, h):
		for i in range(n + 1):
			x = -l / 2 + l * i / n
			v.append((x, y, 0.075 + 0.035 * math.sin(i * math.pi / 2 + 0.6)))
	faces = [(i, i + 1, n + 1 + i + 1, n + 1 + i) for i in range(n)]
	m.ajouter("pv_velours", v, faces)
	m.tube("laiton", (-l / 2 - 0.05, h, 0.075), (l / 2 + 0.05, h, 0.075), 0.014, 0.014, cotes=8)
	return m.construire()


def tapis(nom, lx, lz):
	m = Modele(nom)
	m.boite("pv_tapis", (0, 0.003, 0), (lx, 0.006, lz))
	m.parts["pv_tapis"]["uv"][2] = [(0, 0), (0, 1), (1, 1), (1, 0)]
	return m.construire()


def traces():
	"""Cinq emplacements de chaise autour de la table de séance (marques au sol). La cinquième, au
	sud-est, est plus claire : on a déplacé quelque chose."""
	m = Modele("PvTraces")
	for a in (0, 90, 180, 270, 45):
		x, z = math.sin(math.radians(a)) * (1.12 if a != 45 else 1.42), math.cos(math.radians(a)) * (1.12 if a != 45 else 1.42)
		mat = "pv_trace_vide" if a == 45 else "pv_trace"
		for dx in (-0.18, 0.18):
			for dz in (-0.18, 0.18):
				m.prisme(mat, (x + dx, 0, z + dz), 0.022, 0.022, 0.0005, 0.002, cotes=10)
		if a == 45:
			for s in (-1, 1):
				m.boite(mat, (x + s * 0.2, 0.001, z), (0.014, 0.0015, 0.414))
				m.boite(mat, (x, 0.001, z + s * 0.2), (0.386, 0.0015, 0.014))
	return m.construire()


def portraits():
	"""Cinq cadres alignés, 2,3 × 0,5 m."""
	m = Modele("PvPortraits")
	for k in range(5):
		x = (k - 2) * 0.46
		m.boite("pv_bois_fonce", (x, 0, 0.006), (0.4, 0.5, 0.03))
		m.boite("papier", (x, 0, 0.0225), (0.36, 0.46, 0.004))
		m.carte("pv_portraits", (x, 0.02, 0.0255), (0.13, 0, 0), (0, 0.16, 0), uv=((k / 5 + 0.002, 0), ((k + 1) / 5 - 0.002, 0), ((k + 1) / 5 - 0.002, 1), (k / 5 + 0.002, 1)))
		m.boite("laiton", (x, -0.19, 0.0255), (0.12, 0.025, 0.003))
	return m.construire()


def horloge():
	"""Horloge murale arrêtée à 3 h 17, comme toutes les autres."""
	m = Modele("PvHorloge")
	m.tube("pv_bois_fonce", (0, 0, -0.01), (0, 0, 0.04), 0.19, 0.19, cotes=32)
	m.tube("cadran", (0, 0, 0.04), (0, 0, 0.043), 0.165, 0.165, cotes=32)
	for k in range(12):
		a = 2 * math.pi * k / 12
		l = 0.035 if k % 3 == 0 else 0.018
		m.boite("noir_mat", (math.sin(a) * 0.14, math.cos(a) * 0.14, 0.0445), (0.008, l, 0.002), rot=(0, 0, -math.degrees(a)))
	for deg, l, e in (((3 + 17 / 60) * 30, 0.085, 0.012), (17 * 6, 0.125, 0.008)):
		a = math.radians(deg)
		m.boite("noir_mat", (math.sin(a) * l / 2, math.cos(a) * l / 2, 0.047), (e, l, 0.002), rot=(0, 0, -deg))
	m.tube("laiton", (0, 0, 0.043), (0, 0, 0.052), 0.012, 0.012, cotes=12)
	return m.construire()


def affichage():
	"""Panneau de liège 1,4 × 0,9 m : des avis tous identiques, alignés au cordeau."""
	m = Modele("PvAffichage")
	m.boite("isorel", (0, 0, 0.004), (1.36, 0.86, 0.02))
	for sx in (-1, 1):
		m.boite("pv_bois", (sx * 0.685, 0, 0.008), (0.03, 0.9, 0.035))
	for sy in (-1, 1):
		m.boite("pv_bois", (0, sy * 0.435, 0.008), (1.34, 0.03, 0.035))
	for i in range(5):
		for j in range(2):
			x, y = -0.5 + i * 0.25, 0.2 - j * 0.4
			m.boite("papier", (x, y, 0.0155), (0.19, 0.27, 0.002))
			for k in range(6):
				m.boite("pv_metal", (x, y + 0.085 - k * 0.03, 0.017), (0.14 if k % 3 else 0.09, 0.008, 0.001))
			m.tube("pv_rouge", (x, y + 0.12, 0.016), (x, y + 0.12, 0.026), 0.009, 0.009, cotes=8)
	return m.construire()


# --- Les objets facultatifs (v69) -------------------------------------------------------------

def distributeur():
	"""Distributeur mural de félicitations, 0,32 × 0,46 × 0,15 m. Dos au mur en Z = 0."""
	m = Modele("PvDistributeur")
	m.boite("pv_ivoire", (0, 0, 0.06), (0.32, 0.46, 0.12))
	m.boite("pv_rouge", (0, 0.17, 0.122), (0.28, 0.09, 0.006))
	m.boite("noir_mat", (0, 0.015, 0.121), (0.16, 0.014, 0.004))
	m.boite("chrome", (0, 0.032, 0.124), (0.19, 0.01, 0.01))
	m.tube("laiton", (0.115, -0.07, 0.12), (0.115, -0.07, 0.142), 0.024, 0.02, cotes=16)
	m.boite("pv_metal", (0, -0.2, 0.135), (0.24, 0.012, 0.09))
	m.boite("pv_metal", (0, -0.185, 0.178), (0.24, 0.04, 0.006))
	for s in (-1, 1):
		m.boite("pv_metal", (s * 0.118, -0.185, 0.135), (0.006, 0.04, 0.09))
	return m.construire()


def tampon():
	"""Le tampon du bureau : semelle, socle et poignée tournée. Posé en Y = 0."""
	m = Modele("PvTampon")
	m.boite("pv_rouge", (0, 0.004, 0), (0.15, 0.008, 0.05))
	m.boite("pv_bois_fonce", (0, 0.019, 0), (0.156, 0.022, 0.056))
	m.tube("pv_bois", (0, 0.03, 0), (0, 0.075, 0), 0.013, 0.011, cotes=14)
	m.tube("pv_bois", (0, 0.075, 0), (0, 0.11, 0), 0.022, 0.016, cotes=14)
	return m.construire()


def pancarte():
	"""Porte-bloc accroché au mur, 0,3 × 0,42 m, avec sa pince et son crayon au bout d'un fil."""
	m = Modele("PvPancarte")
	m.boite("pv_bois_fonce", (0, 0, 0.006), (0.3, 0.42, 0.012))
	m.boite("papier", (0, -0.012, 0.0135), (0.27, 0.37, 0.003))
	m.boite("chrome", (0, 0.192, 0.018), (0.12, 0.03, 0.014))
	m.tube("pv_ocre", (0.165, 0.1, 0.012), (0.165, -0.04, 0.012), 0.005, 0.005, cotes=8)
	m.tube("noir_mat", (0.13, 0.19, 0.014), (0.165, 0.1, 0.012), 0.0015, 0.0015, cotes=5)
	return m.construire()


def porte_documents():
	"""Porte-documents ouvert, à plat : 0,5 × 0,34 m, une feuille de chaque côté."""
	m = Modele("PvPorteDocuments")
	for s in (-1, 1):
		m.boite("pv_rouge", (s * 0.127, 0.004, 0), (0.246, 0.008, 0.34))
		m.boite("papier", (s * 0.127, 0.0095, 0), (0.21, 0.003, 0.297))
	m.tube("pv_rouge", (0, 0.006, -0.17), (0, 0.006, 0.17), 0.007, 0.007, cotes=10)
	return m.construire()


def tiroir_lateral():
	"""Tiroir 0,42 × 0,15 × 0,32 m : la façade en Z = 0, la caisse vers l'arrière."""
	m = Modele("PvTiroir")
	m.boite("pv_ivoire", (0, 0, 0.008), (0.42, 0.15, 0.016))
	m.boite("chrome", (0, 0.02, 0.026), (0.13, 0.014, 0.014))
	m.boite("pv_metal", (0, -0.062, -0.15), (0.38, 0.006, 0.3))
	for s in (-1, 1):
		m.boite("pv_metal", (s * 0.187, -0.02, -0.15), (0.006, 0.09, 0.3))
	m.boite("pv_metal", (0, -0.02, -0.297), (0.38, 0.09, 0.006))
	return m.construire()


def brevet():
	"""Petit brevet encadré, debout sur son chevalet : 0,26 × 0,19 m. Posé en Y = 0."""
	m = Modele("PvBrevet")
	m.boite("laiton", (0, 0.095, 0), (0.26, 0.19, 0.012))
	m.boite("papier", (0, 0.095, 0.0065), (0.23, 0.16, 0.003))
	m.boite("pv_bois_fonce", (0, 0.06, -0.035), (0.02, 0.13, 0.006), rot=(24, 0, 0))
	return m.construire()


def luminaire():
	"""Plafonnier rond (repère au plafond, au centre) : couronne de laiton ; la lumière est au jeu."""
	m = Modele("PvLuminaire")
	m.prisme("laiton", (0, 0, 0), 0.25, 0.27, -0.045, 0.0, cotes=28)
	m.prisme("pv_ivoire", (0, 0, 0), 0.3, 0.3, -0.012, 0.0, cotes=28)
	return m.construire()


def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	preparer()
	banc("PvBancSas", 1.8, 0.45, "pv_petrole")
	banc("PvBancReception", 2.0, 0.5, "pv_brique")
	banc("PvBancCinema", 3.6, 0.5, "pv_velours")
	comptoir()
	casiers()
	plante()
	table_seance()
	table_jeux()
	etagere()
	chaises()
	vitrine()
	table("PvTableSouvenirs", 1.6, 0.75, 0.8, "pv_bois_fonce", "pv_bois_fonce", 0.05).construire()
	fauteuil()
	presse()
	table_dessin()
	meuble_affiches()
	projecteur()
	canape()
	table_basse()
	bureau()
	archives()
	poste("E57", 1.6, "pv_sauge", "pv_bois", "lames")
	poste("E58", 1.2, "pv_bois", "pv_bois", "tiroirs")
	poste("E59", 2.3, "pv_bois_fonce", "pv_bois_fonce", "tiroirs")
	poste("E60", 1.8, "pv_bois_fonce", "pv_bois", "casse")
	poste("E61", 1.8, "pv_metal", "pv_metal", "tole")
	poste("E62", 1.9, "pv_bois", "pv_bois_fonce", "tiroirs")
	poste("E63", 1.8, "pv_metal", "pv_bois_fonce", "tole")
	cadre("PvCadreProgramme", 1.6, 1.1, "pv_bois")
	cadre("PvCadrePhoto", 1.0, 1.1, "pv_bois_fonce")
	cadre("PvCadreAffiche", 0.9, 1.1, "pv_metal", 0.025, 0.03)
	cadre("PvCadreVitre", 2.8, 1.3, "pv_metal", 0.07, 0.08)
	fausse_fenetre()
	rideau("PvRideau", 0.7, 2.75)
	tapis("PvTapisSalon", 3.2, 2.4)
	tapis("PvTapisSas", 2.2, 1.3)
	traces()
	luminaire()
	portraits()
	horloge()
	affichage()
	distributeur()
	tampon()
	pancarte()
	porte_documents()
	tiroir_lateral()
	brevet()
	tapis("PvTapisSouvenirs", 2.6, 1.8)
	cour.exporter(SORTIE)


if __name__ == "__main__":
	main()
