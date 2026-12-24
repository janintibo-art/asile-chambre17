# Fabrique les accessoires des intérieurs abandonnés (v57, d'abord pour l'aile abandonnée du
# chapitre 2, réutilisables ensuite) : main courante, réglettes éteintes, trou de plafond et dalle
# tombée, fauteuil roulant, pied à perfusion, chariot de soins, rideau de séparation, cabines de
# sanitaires, tableau de garde, gravats, papiers au sol, téléphone mural.
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/interieur.py
# Résultat : modeles/interieur.glb. Les outils géométriques, les textures peintes et les matériaux
# viennent de outils/modeles/cour.py (mêmes conventions : coordonnées de Godot, en mètres, chaque
# modèle autour de son point de pose ; les collisions restent dans les scripts du jeu).

import math
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)

import bpy  # noqa: E402
import numpy as np  # noqa: E402

import cour  # noqa: E402
from cour import Modele, materiau, norm, cross, mul, add, image, bruit, fbm, teinte  # noqa: E402

SORTIE = os.path.normpath(os.path.join(ICI, "..", "..", "modeles", "interieur.glb"))


def tex_rideau():
	n = 256
	yy, xx = np.mgrid[0:n, 0:n]
	val = 0.9 + 0.06 * np.sin(xx / n * math.pi * 16) + (bruit(n, 32, 301) - 0.5) * 0.15
	tache = np.clip(bruit(n, 24, 303) - 0.62, 0, 1)[:, :, None] * 2
	rgb = teinte((0.55, 0.62, 0.6), val)
	rgb = rgb * (1 - tache * 0.5) + np.array((0.45, 0.4, 0.3)) * tache * 0.5
	return image("rideau", rgb)


def tex_gravats():
	n = 512
	rng = np.random.default_rng(311)
	rgba = np.zeros((n, n, 4), dtype=np.float32)
	for _ in range(420):
		cx, cy = rng.uniform(0, n, 2)
		r = rng.uniform(2, 9)
		k = int(r) + 1
		y0, y1 = int(max(0, cy - k)), int(min(n, cy + k))
		x0, x1 = int(max(0, cx - k)), int(min(n, cx + k))
		yy, xx = np.mgrid[y0:y1, x0:x1]
		ang = rng.uniform(0, math.pi)
		u = (xx - cx) * math.cos(ang) + (yy - cy) * math.sin(ang)
		v = -(xx - cx) * math.sin(ang) + (yy - cy) * math.cos(ang)
		dedans = (np.abs(u) + np.abs(v) * rng.uniform(1, 2)) < r
		if rng.random() < 0.55:
			col = np.array((0.72, 0.74, 0.66)) * rng.uniform(0.8, 1.05)  # écailles de peinture
		else:
			col = np.array((0.6, 0.58, 0.54)) * rng.uniform(0.6, 1.0)  # plâtre, poussière
		z = rgba[y0:y1, x0:x1]
		z[dedans, :3] = col
		z[dedans, 3] = 1
	plein = rgba[:, :, 3] > 0.5
	rgba[~plein, :3] = rgba[plein, :3].mean(axis=0)
	return image("gravats", rgba[:, :, :3], rgba[:, :, 3])


def tex_papiers():
	n = 512
	rng = np.random.default_rng(321)
	rgba = np.zeros((n, n, 4), dtype=np.float32)
	for case in range(4):
		ox, oy = (case % 2) * n // 2, (case // 2) * n // 2
		w, h = 200, 240
		x0, y0 = ox + 28, oy + 8
		base = np.array((0.86, 0.84, 0.76)) * rng.uniform(0.85, 1.0)
		rgba[y0:y0 + h, x0:x0 + w, :3] = base
		rgba[y0:y0 + h, x0:x0 + w, 3] = 1
		for k in range(14):
			y = y0 + 24 + k * 14
			l = int(rng.uniform(80, 170))
			rgba[y:y + 3, x0 + 16:x0 + 16 + l, :3] = (0.3, 0.3, 0.32)
		tache = (bruit(n // 2, 16, 330 + case) > 0.62)[:h, :w]
		zone = rgba[y0:y0 + h, x0:x0 + w, :3]
		zone[tache] *= 0.75
	plein = rgba[:, :, 3] > 0.5
	rgba[~plein, :3] = rgba[plein, :3].mean(axis=0)
	return image("papiers", rgba[:, :, :3], rgba[:, :, 3])


def tex_tableau():
	n = 512
	rng = np.random.default_rng(341)
	rgb = np.ones((n, n // 2 * 2, 3), dtype=np.float32) * np.array((0.88, 0.89, 0.86))
	rgb = rgb * (0.95 + (bruit(n, 64, 342) - 0.5)[:, :, None] * 0.1)
	# Grille du tableau de garde et inscriptions effacées au feutre.
	for k in range(1, 8):
		rgb[k * 64:k * 64 + 2, :, :] = (0.25, 0.3, 0.45)
	rgb[:, 120:122, :] = (0.25, 0.3, 0.45)
	for k in range(7):
		for _ in range(int(rng.integers(1, 4))):
			x = int(rng.uniform(135, 440))
			l = int(rng.uniform(30, 70))
			y = k * 64 + int(rng.uniform(18, 44))
			col = (0.2, 0.25, 0.6) if rng.random() < 0.6 else (0.6, 0.15, 0.12)
			rgb[y:y + 3, x:x + l, :] = np.array(col) * 0.5 + rgb[y:y + 3, x:x + l, :] * 0.5
	return image("tableau_garde", rgb)


def preparer():
	cour.preparer_materiaux()
	materiau("rideau", tex_rideau(), rugosite=0.9, deux_faces=True)
	materiau("gravats", tex_gravats(), rugosite=1.0, decoupe=True, deux_faces=True)
	materiau("papiers", tex_papiers(), rugosite=0.9, decoupe=True, deux_faces=True)
	materiau("tableau_garde", tex_tableau(), rugosite=0.3)
	materiau("diffuseur", None, (0.78, 0.8, 0.78), rugosite=0.4)
	materiau("tube_eteint", None, (0.7, 0.72, 0.7), rugosite=0.25)
	materiau("trou", None, (0.02, 0.02, 0.02), rugosite=1.0)
	materiau("dalle_plafond", cour.tex_pierre("dalle_plafond", (0.8, 0.79, 0.74), 351, 0.25), rugosite=0.95)
	materiau("chrome", None, (0.7, 0.72, 0.72), rugosite=0.3, metallique=0.9)
	materiau("faience", None, (0.86, 0.87, 0.84), rugosite=0.25)
	materiau("cloison", cour.tex_metal("cloison", (0.76, 0.72, 0.6), 352, 0.12), rugosite=0.5, metallique=0.2)


def main_courante():
	"""Main courante de couloir, 2 m le long de X (repère au mur, au sol ; face +Z) : tube de bois
	sur supports chromés, hauteur 0,9 m."""
	m = Modele("MainCourante")
	m.tube("bois_table", (-1.0, 0.9, 0.08), (1.0, 0.9, 0.08), 0.025, 0.025, cotes=8)
	for x in (-0.8, 0.0, 0.8):
		m.tube("chrome", (x, 0.86, 0.0), (x, 0.86, 0.07), 0.01, 0.01, cotes=5)
		m.prisme("chrome", (x, 0, 0.005), 0.03, 0.03, 0.83, 0.89, cotes=8)
	return m.construire()


def plafonnier_eteint():
	"""Réglette éteinte sous plafond (repère au plafond) : diffuseur fêlé pendant d'un côté."""
	m = Modele("PlafonnierEteint")
	m.boite("blanc_casse", (0, -0.04, 0), (1.25, 0.06, 0.2))
	m.tube("tube_eteint", (-0.58, -0.085, 0.04), (0.58, -0.085, 0.04), 0.014, 0.014, cotes=6)
	m.boite("diffuseur", (-0.1, -0.13, -0.02), (1.0, 0.01, 0.2), rot=(0, 0, 6))
	return m.construire()


def trou_plafond():
	"""Dalle de plafond manquante (repère au plafond) : trou noir aux bords cassés, câble pendant."""
	m = Modele("TrouPlafond")
	m.carte("trou", (0, -0.004, 0), (0.3, 0, 0), (0, 0, 0.3), normale=(0, -1, 0))
	rng = np.random.default_rng(361)
	for k in range(8):
		a = k / 8 * 2 * math.pi
		c = (math.cos(a) * 0.32, -0.008, math.sin(a) * 0.32)
		m.boite("dalle_plafond", c, (rng.uniform(0.08, 0.16), 0.012, rng.uniform(0.05, 0.1)), rot=(rng.uniform(-8, 8), math.degrees(a), 0))
	pts = [(0.05, 0, 0.02), (0.08, -0.25, 0.05), (0.04, -0.5, 0.1), (0.1, -0.68, 0.08)]
	for a, b in zip(pts, pts[1:]):
		m.tube("noir_mat", a, b, 0.008, 0.008, cotes=4, bouts=False)
	return m.construire()


def dalle_tombee():
	"""Dalle de plafond tombée et cassée en deux, avec débris (au sol)."""
	m = Modele("DalleTombee")
	m.boite("dalle_plafond", (-0.12, 0.03, 0.0), (0.34, 0.015, 0.58), rot=(0, 12, 8))
	m.boite("dalle_plafond", (0.22, 0.012, 0.05), (0.26, 0.015, 0.55), rot=(0, -6, 0))
	rng = np.random.default_rng(371)
	for _ in range(14):
		m.boite("dalle_plafond", (rng.uniform(-0.5, 0.5), 0.006, rng.uniform(-0.45, 0.45)), (rng.uniform(0.02, 0.06), 0.012, rng.uniform(0.02, 0.05)), rot=(0, rng.uniform(0, 90), 0))
	return m.construire()


def fauteuil_roulant():
	"""Fauteuil roulant d'hôpital (repère au sol, au centre ; l'avant vers +Z)."""
	m = Modele("FauteuilRoulant")
	for s in (-1, 1):
		x = 0.3 * s
		# Grande roue arrière : jante, pneu, quatre rayons.
		m.tube("caoutchouc", (x, 0.3, -0.12), (x + 0.03 * s, 0.3, -0.12), 0.3, 0.3, cotes=20, bouts=False)
		m.tube("chrome", (x + 0.035 * s, 0.3, -0.12), (x + 0.045 * s, 0.3, -0.12), 0.27, 0.27, cotes=20, bouts=False)
		for k in range(4):
			a = k * math.pi / 4
			m.tube("chrome", (x + 0.015 * s, 0.3 - math.sin(a) * 0.28, -0.12 - math.cos(a) * 0.28), (x + 0.015 * s, 0.3 + math.sin(a) * 0.28, -0.12 + math.cos(a) * 0.28), 0.004, 0.004, cotes=3, bouts=False)
		# Petite roue avant et sa fourche.
		m.tube("caoutchouc", (x * 0.85, 0.07, 0.3), (x * 0.85 + 0.03, 0.07, 0.3), 0.07, 0.07, cotes=10)
		m.tube("chrome", (x * 0.85, 0.07, 0.3), (x * 0.85, 0.45, 0.28), 0.012, 0.012, cotes=5)
		# Cadre, accoudoir, poignée, repose-pied.
		m.tube("chrome", (x * 0.85, 0.45, 0.28), (x * 0.85, 0.45, -0.18), 0.012, 0.012, cotes=5)
		m.tube("chrome", (x * 0.85, 0.45, -0.18), (x * 0.85, 0.95, -0.24), 0.012, 0.012, cotes=5)
		m.tube("caoutchouc", (x * 0.85, 0.95, -0.24), (x * 0.85, 0.97, -0.34), 0.016, 0.016, cotes=6)
		m.boite("caoutchouc", (x * 0.85, 0.66, 0.04), (0.05, 0.03, 0.34))
		m.tube("chrome", (x * 0.85, 0.45, 0.2), (x * 0.85, 0.66, 0.2), 0.01, 0.01, cotes=4)
		m.tube("chrome", (x * 0.85, 0.45, 0.28), (x * 0.7, 0.12, 0.42), 0.01, 0.01, cotes=4)
		m.boite("metal_gris", (x * 0.6, 0.11, 0.45), (0.17, 0.01, 0.12), rot=(10, 0, 0))
	m.boite("classeur_bleu", (0, 0.48, 0.05), (0.46, 0.03, 0.44))
	m.boite("classeur_bleu", (0, 0.7, -0.21), (0.46, 0.42, 0.02), rot=(-8, 0, 0))
	return m.construire()


def pied_perfusion():
	"""Pied à perfusion sur cinq roulettes, poche vide et tubulure."""
	m = Modele("PiedPerfusion")
	for k in range(5):
		a = k * 2 * math.pi / 5
		m.tube("chrome", (0, 0.08, 0), (math.cos(a) * 0.3, 0.05, math.sin(a) * 0.3), 0.012, 0.01, cotes=5)
		m.boule("caoutchouc", (math.cos(a) * 0.3, 0.025, math.sin(a) * 0.3), (0.025, 0.025, 0.025), subdiv=1)
	m.tube("chrome", (0, 0.05, 0), (0, 1.95, 0), 0.012, 0.012, cotes=6)
	for a in (0, math.pi):
		m.tube("chrome", (0, 1.9, 0), (math.cos(a) * 0.16, 1.98, math.sin(a) * 0.16), 0.006, 0.006, cotes=4)
	m.boite("verre_lanterne", (0.15, 1.8, 0), (0.1, 0.18, 0.03))
	m.tube("plastique_beige", (0.15, 1.7, 0), (0.12, 1.1, 0.04), 0.003, 0.003, cotes=3, bouts=False)
	return m.construire()


def chariot_soins():
	"""Chariot de soins 0,6 × 0,95 × 0,45 m (centre au sol) : caisson à tiroirs, plateau, roulettes,
	boîtes et flacon."""
	m = Modele("ChariotSoins")
	m.boite("blanc_casse", (0, 0.5, 0), (0.6, 0.76, 0.45))
	m.boite("plastique_beige", (0, 0.9, 0), (0.64, 0.03, 0.49))
	for k in range(4):
		y = 0.2 + k * 0.18
		m.boite("metal_vert", (0, y, 0.228), (0.56, 0.15, 0.01))
		m.boite("chrome", (0, y + 0.03, 0.238), (0.2, 0.015, 0.015))
	for x in (-0.25, 0.25):
		for z in (-0.18, 0.18):
			m.tube("chrome", (x, 0.12, z), (x, 0.06, z), 0.01, 0.01, cotes=4)
			m.boule("caoutchouc", (x, 0.04, z), (0.04, 0.04, 0.015), subdiv=1)
	m.boite("carton", (-0.15, 0.95, 0.05), (0.16, 0.07, 0.12), rot=(0, 10, 0))
	m.prisme("verre_lanterne", (0.15, 0, -0.08), 0.03, 0.03, 0.915, 1.03, cotes=8)
	m.prisme("noir_mat", (0.15, 0, -0.08), 0.015, 0.015, 1.03, 1.05, cotes=8)
	m.tube("chrome", (-0.3, 0.88, -0.24), (0.3, 0.88, -0.24), 0.01, 0.01, cotes=5)
	return m.construire()


def rideau():
	"""Rideau de séparation sur rail (rail de 1,8 m le long de X, repère au plafond) : à moitié tiré,
	plis en zigzag, bas à 0,35 m du sol (hauteur de plafond 2,7 m)."""
	m = Modele("Rideau")
	m.boite("chrome", (0, -0.03, 0), (1.8, 0.02, 0.03))
	plis = 14
	larg = 1.0
	v, faces, uvs = [], [], []
	for i in range(plis + 1):
		x = -0.9 + larg * i / plis
		z = 0.05 * (1 if i % 2 else -1)
		v.append((x, -0.06, z))
		v.append((x, -2.35, z * 1.4))
	for i in range(plis):
		a, b, c, d = 2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1
		faces.append((a, b, c, d))
		uvs.append([(i / plis, 1), ((i + 1) / plis, 1), ((i + 1) / plis, 0), (i / plis, 0)])
	m.ajouter("rideau", v, faces, uvs)
	for i in range(plis + 1):
		m.boite("chrome", (-0.9 + larg * i / plis, -0.045, 0), (0.02, 0.03, 0.02))
	return m.construire()


def cabines():
	"""Deux cabines de sanitaires de 1,3 × 1,35 m (repère au sol dans l'angle du fond, contre le mur
	ouest ; ouverture vers -Z). La première entoure les toilettes déjà posées par le jeu (cuvette à
	0,65 m du mur) : elle n'a pas de cuvette. La seconde a la sienne. Cloisons, panneaux fixes de
	façade, portes entrouvertes."""
	m = Modele("Cabines")
	h0, h1 = 0.15, 1.85
	for x in (1.3, 2.6):
		m.boite("cloison", (x, (h0 + h1) / 2, -0.675), (0.03, h1 - h0, 1.35))
		m.boite("chrome", (x, 0.075, -1.33), (0.03, 0.15, 0.03))
	m.boite("chrome", (1.3, h1 + 0.02, -1.35), (2.6, 0.03, 0.03))
	for k, ang in ((0, 75), (1, 25)):
		x0 = k * 1.3
		m.boite("cloison", (x0 + 0.225, (h0 + h1) / 2, -1.35), (0.45, h1 - h0, 0.025))
		a = math.radians(ang)
		c = (x0 + 0.45 + math.cos(a) * 0.41, (h0 + h1) / 2, -1.35 - math.sin(a) * 0.41)
		m.boite("cloison", c, (0.82, h1 - h0, 0.025), rot=(0, ang, 0))
		m.boite("chrome", (x0 + 0.45 + math.cos(a) * 0.76, 1.0, -1.35 - math.sin(a) * 0.76 - 0.02), (0.02, 0.12, 0.02), rot=(0, ang, 0))
	cx = 1.95
	m.prisme("faience", (cx, 0, -0.45), 0.14, 0.19, 0.0, 0.38, cotes=12)
	m.prisme("noir_mat", (cx, 0, -0.45), 0.15, 0.15, 0.38, 0.385, cotes=12)
	m.boite("faience", (cx, 0.6, -0.1), (0.42, 0.36, 0.18))
	m.boite("chrome", (cx + 0.12, 0.79, -0.1), (0.05, 0.015, 0.03))
	return m.construire()


def tableau_garde():
	"""Tableau blanc de garde 1,2 × 0,8 m (repère au dos, au centre ; face +Z) avec son auget."""
	m = Modele("TableauGarde")
	m.boite("metal_gris", (0, 0, 0.01), (1.24, 0.84, 0.02))
	m.carte("tableau_garde", (0, 0, 0.022), (0.6, 0, 0), (0, 0.4, 0), normale=(0, 0, 1))
	m.boite("metal_gris", (0, -0.43, 0.04), (1.0, 0.02, 0.06))
	m.tube("classeur_bleu", (-0.2, -0.41, 0.04), (-0.08, -0.41, 0.04), 0.008, 0.008, cotes=5)
	return m.construire()


def gravats():
	"""Écailles de peinture et plâtre tombés, 1,6 × 0,8 m le long d'un mur (côté -Z)."""
	m = Modele("Gravats")
	rng = np.random.default_rng(381)
	for _ in range(18):
		x = rng.uniform(-0.8, 0.8)
		z = -0.4 + abs(rng.normal(0, 0.25))
		t = rng.uniform(0.12, 0.25)
		r = rng.uniform(0, math.pi)
		m.carte("gravats", (x, 0.006 + rng.uniform(0, 0.006), z), (math.cos(r) * t, 0, math.sin(r) * t), (-math.sin(r) * t, 0, math.cos(r) * t),
			uv=((rng.uniform(0, 0.5),) * 2, (0.5 + rng.uniform(0, 0.5), rng.uniform(0, 0.5)), (0.5 + rng.uniform(0, 0.5),) * 2, (rng.uniform(0, 0.5), 0.5 + rng.uniform(0, 0.5))), normale=(0, 1, 0))
	return m.construire()


def papiers_sol():
	"""Feuilles éparpillées sur 1,2 × 1,2 m."""
	m = Modele("PapiersSol")
	rng = np.random.default_rng(391)
	for _ in range(9):
		c = (rng.uniform(-0.55, 0.55), 0.004 + rng.uniform(0, 0.006), rng.uniform(-0.55, 0.55))
		r = rng.uniform(0, 2 * math.pi)
		q = int(rng.integers(4))
		u0, v0 = (q % 2) * 0.5, (q // 2) * 0.5
		a = (math.cos(r) * 0.12, 0, math.sin(r) * 0.12)
		b = (-math.sin(r) * 0.15, rng.uniform(-0.01, 0.01), math.cos(r) * 0.15)
		m.carte("papiers", c, a, b, uv=((u0, v0), (u0 + 0.5, v0), (u0 + 0.5, v0 + 0.5), (u0, v0 + 0.5)), normale=(0, 1, 0))
	return m.construire()


def telephone_mural():
	"""Téléphone mural des années 80 (repère au dos ; face +Z), combiné décroché pendant au fil."""
	m = Modele("TelephoneMural")
	m.boite("plastique_beige", (0, 0, 0.03), (0.17, 0.24, 0.06))
	for i in range(12):
		m.boite("noir_mat", (-0.04 + (i % 3) * 0.04, 0.05 - (i // 3) * 0.03, 0.062), (0.025, 0.018, 0.006))
	m.boite("plastique_beige", (0.03, -0.55, 0.06), (0.05, 0.2, 0.05), rot=(0, 0, 12))
	pts = [(0.0, -0.11, 0.06), (0.02, -0.25, 0.08), (-0.01, -0.36, 0.07), (0.03, -0.45, 0.06)]
	for a, b in zip(pts, pts[1:]):
		m.tube("plastique_beige", a, b, 0.006, 0.006, cotes=4, bouts=False)
	return m.construire()


def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	preparer()
	main_courante()
	plafonnier_eteint()
	trou_plafond()
	dalle_tombee()
	fauteuil_roulant()
	pied_perfusion()
	chariot_soins()
	rideau()
	cabines()
	tableau_garde()
	gravats()
	papiers_sol()
	telephone_mural()
	cour.exporter(SORTIE)


if __name__ == "__main__":
	main()
