# Fabrique les meubles et machines des archives interdites (chapitre 3, v58) : rayonnages chargés
# de boîtes d'archives et de classeurs, écran cathodique, imprimante à aiguilles et son meuble,
# meuble du catalogue, photocopieur, machine à écrire, chariot de dossiers, panneaux acoustiques,
# table de comparaison, lutrin, cartons au sol, armoire à dossiers et panneau de liège.
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/archives.py
# Résultat : modeles/archives.glb. Outils, textures et matériaux communs : outils/modeles/cour.py
# (coordonnées de Godot, en mètres, chaque modèle autour de son point de pose ; les collisions
# restent dans les scripts du jeu et ne changent pas).

import math
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)

import bpy  # noqa: E402
import numpy as np  # noqa: E402

import cour  # noqa: E402
from cour import Modele, materiau, image, bruit, fbm, teinte  # noqa: E402

SORTIE = os.path.normpath(os.path.join(ICI, "..", "..", "modeles", "archives.glb"))

# Hauteur des planches d'un rayonnage (comme Archives._rayonnage) et sa profondeur.
PLANCHES = [0.08 + i * 0.47 for i in range(5)]
PROFONDEUR = 0.38


def tex_etiquette():
	"""Face avant d'une boîte d'archives : carton, étiquette blanche écrite, trou de préhension."""
	h, w = 128, 256
	yy, xx = np.mgrid[0:h, 0:w]
	val = 0.85 + (bruit(256, 24, 401)[:h, :w] - 0.5) * 0.3
	rgb = teinte((0.55, 0.44, 0.3), val)
	lab = (xx > 40) & (xx < 216) & (yy > 22) & (yy < 82)
	rgb[lab] = np.array((0.9, 0.88, 0.8)) * (0.95 + (bruit(256, 16, 402)[:h, :w][lab, None] - 0.5) * 0.1)
	rng = np.random.default_rng(403)
	for k in range(3):
		y = 34 + k * 16
		l = int(rng.uniform(60, 150))
		rgb[y:y + 4, 54:54 + l] = (0.2, 0.22, 0.3)
	trou = ((xx - 128) / 34.0) ** 2 + ((yy - 104) / 8.0) ** 2 < 1
	rgb[trou] = (0.08, 0.07, 0.06)
	return image("etiquette_archive", rgb)


def tex_mousse():
	n = 256
	val = 0.75 + (fbm(n, 411) - 0.5) * 0.4
	return image("mousse_acoustique", teinte((0.17, 0.18, 0.19), val))


def tex_listing():
	"""Papier listing à bandes vertes et perforations."""
	n = 256
	yy, xx = np.mgrid[0:n, 0:n]
	rgb = np.ones((n, n, 3), dtype=np.float32) * np.array((0.9, 0.9, 0.84))
	bande = ((yy // 16) % 2 == 0)
	rgb[bande] = (0.78, 0.86, 0.76)
	perf = ((xx % 256 < 14) | (xx % 256 > 242)) & (((yy % 16) - 8) ** 2 + ((xx % 14) - 7) ** 2 < 12)
	rgb[perf] = (0.3, 0.3, 0.3)
	return image("listing", rgb)


def tex_touches():
	"""Clavier de machine à écrire vu de dessus : touches rondes cerclées de métal."""
	h, w = 64, 256
	yy, xx = np.mgrid[0:h, 0:w]
	rgb = np.ones((h, w, 3), dtype=np.float32) * np.array((0.1, 0.12, 0.11))
	for r in range(4):
		for c in range(12 - (r % 2)):
			cx = 12 + c * 20 + (r % 2) * 10
			cy = 8 + r * 16
			d = (xx - cx) ** 2 + (yy - cy) ** 2
			rgb[d < 36] = (0.75, 0.74, 0.68)
			rgb[d < 22] = (0.12, 0.12, 0.12)
			rgb[(d < 4)] = (0.85, 0.84, 0.78)
	return image("touches", rgb)


def preparer():
	cour.preparer_materiaux()
	materiau("etiquette_archive", tex_etiquette(), rugosite=0.9)
	materiau("mousse_acoustique", tex_mousse(), rugosite=1.0)
	materiau("listing", tex_listing(), rugosite=0.9)
	materiau("touches", tex_touches(), rugosite=0.5)
	materiau("chrome", None, (0.7, 0.72, 0.72), rugosite=0.3, metallique=0.9)
	materiau("noyer", cour.tex_bois("noyer", (0.36, 0.25, 0.16), 421, lames=False), rugosite=0.6)
	materiau("crt_beige", None, (0.64, 0.61, 0.53), rugosite=0.65)
	materiau("machine_verte", None, (0.17, 0.23, 0.21), rugosite=0.35, metallique=0.2)
	for nom, c in (("dos_vert", (0.24, 0.32, 0.26)), ("dos_gris", (0.4, 0.4, 0.37)), ("dos_ocre", (0.5, 0.4, 0.22)),
			("dos_bordeaux", (0.36, 0.14, 0.13)), ("dos_bleu", (0.17, 0.22, 0.33))):
		materiau(nom, None, c, rugosite=0.75)
	materiau("chemise", None, (0.72, 0.62, 0.42), rugosite=0.9)


DOS = ["dos_vert", "dos_gris", "dos_ocre", "dos_bordeaux", "dos_bleu"]


def _boite_archive(m, x, y, z, rng, larg=0.1, face=1):
	"""Boîte d'archives debout (dos large de 'larg' vers l'avant)."""
	h, p = 0.26, 0.3
	m.boite("carton", (x, y + h / 2, z), (larg, h, p))
	m.carte("etiquette_archive", (x, y + h / 2, z + face * (p / 2 + 0.001)), (face * larg / 2 * 0.98, 0, 0), (0, h / 2 * 0.98, 0), normale=(0, 0, face))


def rayonnage(longueur, graine):
	"""Rayonnage métallique de 'longueur' m le long de X, 0,38 m de profondeur, 2 m de haut (repère
	au sol, au centre ; l'avant vers +Z). Cinq planches aux hauteurs du jeu, montants en cornière,
	croisillons au dos, boîtes d'archives, classeurs debout et couchés, piles de chemises."""
	m = Modele("Rayonnage%03d" % round(longueur * 100))
	rng = np.random.default_rng(graine)
	L, p = longueur, PROFONDEUR
	for sx in (-1, 1):
		for sz in (-1, 1):
			x, z = sx * (L / 2 - 0.015), sz * (p / 2 - 0.015)
			m.boite("metal_vert", (x, 1.0, z), (0.03, 2.0, 0.006 if True else 0.03))
			m.boite("metal_vert", (x, 1.0, z - sz * 0.012), (0.006, 2.0, 0.03))
	for y in PLANCHES:
		m.boite("metal_vert", (0, y, 0), (L, 0.025, p))
		m.boite("metal_vert", (0, y - 0.025, p / 2 - 0.01), (L, 0.03, 0.02))
	# Croisillons au dos.
	diag = math.degrees(math.atan2(1.8, L))
	for s in (-1, 1):
		m.boite("metal_vert", (0, 1.0, -p / 2 + 0.004), (math.hypot(L, 1.8), 0.02, 0.004), rot=(0, 0, s * diag))
	for i, y in enumerate(PLANCHES[:4]):
		base = y + 0.0125
		x = -L / 2 + 0.05
		while x < L / 2 - 0.1:
			r = rng.random()
			reste = L / 2 - 0.04 - x
			if r < 0.12:
				x += rng.uniform(0.15, 0.35)  # un vide
			elif r < 0.5 and reste > 0.12:
				n = int(rng.integers(2, 5))
				for k in range(n):
					if x + 0.105 > L / 2 - 0.04:
						break
					_boite_archive(m, x + 0.05, base, 0.02, rng)
					x += 0.105
			elif r < 0.82 and reste > 0.08:
				n = int(rng.integers(3, 8))
				for k in range(n):
					w = rng.uniform(0.05, 0.08)
					if x + w > L / 2 - 0.04:
						break
					hh = rng.uniform(0.29, 0.32)
					mat = DOS[int(rng.integers(len(DOS)))]
					m.boite(mat, (x + w / 2, base + hh / 2, 0.03), (w - 0.004, hh, 0.28))
					m.boite("papier", (x + w / 2, base + hh * 0.7, 0.172), (w * 0.6, 0.06, 0.002))
					m.tube("noir_mat", (x + w / 2, base + hh * 0.25, 0.171), (x + w / 2, base + hh * 0.25, 0.174), 0.012, 0.012, cotes=6)
					x += w
				# Le dernier, penché contre les autres.
				if x + 0.12 < L / 2 - 0.04 and rng.random() < 0.6:
					hh = 0.3
					m.boite(DOS[int(rng.integers(len(DOS)))], (x + 0.07, base + 0.14, 0.03), (0.06, hh, 0.28), rot=(0, 0, -22))
					x += 0.16
			elif reste > 0.3:
				# Pile de chemises couchées.
				n = int(rng.integers(4, 10))
				for k in range(n):
					m.boite("chemise", (x + 0.15 + rng.uniform(-0.01, 0.01), base + 0.006 + k * 0.011, 0.02), (0.24, 0.01, 0.31), rot=(0, rng.uniform(-6, 6), 0))
				x += 0.32
			else:
				x += 0.1
	return m.construire()


def ecran_crt():
	"""Terminal à écran cathodique 0,42 × 0,34 × 0,38 m (repère au sol, au centre ; écran vers +Z,
	façade à z = 0,19). Le verre et le texte sont posés par le jeu."""
	m = Modele("EcranCRT")
	m.boite("crt_beige", (0, 0.18, 0.155), (0.42, 0.34, 0.07))
	m.boite("crt_beige", (0, 0.17, 0.03), (0.38, 0.3, 0.18))
	m.boite("crt_beige", (0, 0.16, -0.1), (0.3, 0.22, 0.12))
	m.boite("noir_mat", (0, 0.18, 0.188), (0.35, 0.27, 0.006))
	m.boite("crt_beige", (0, 0.012, 0.02), (0.3, 0.024, 0.28))
	for i in range(6):
		m.boite("noir_mat", (-0.12 + i * 0.048, 0.25, -0.16), (0.03, 0.004, 0.06), rot=(0, 0, 0))
	m.boite("noir_mat", (0.16, 0.03, 0.191), (0.03, 0.015, 0.004))
	m.boite("croix_verte", (0.12, 0.03, 0.191), (0.008, 0.008, 0.004))
	return m.construire()


def imprimante():
	"""Imprimante à aiguilles 0,5 × 0,24 × 0,4 m (repère en bas, au centre ; avant vers +Z) avec
	sa liasse de papier listing qui entre par l'arrière."""
	m = Modele("Imprimante")
	m.boite("crt_beige", (0, 0.07, 0), (0.5, 0.14, 0.4))
	m.boite("crt_beige", (0, 0.17, -0.06), (0.46, 0.07, 0.26), rot=(8, 0, 0))
	m.boite("vitre_noire", (0, 0.2, 0.06), (0.36, 0.005, 0.08), rot=(8, 0, 0))
	m.tube("noir_mat", (-0.26, 0.15, -0.02), (0.26, 0.15, -0.02), 0.02, 0.02, cotes=10)
	m.tube("crt_beige", (0.26, 0.15, -0.02), (0.29, 0.15, -0.02), 0.03, 0.03, cotes=10)
	m.boite("noir_mat", (0.17, 0.142, 0.17), (0.1, 0.004, 0.04))
	for i in range(3):
		m.boite("croix_verte" if i == 0 else "noir_mat", (0.13 + i * 0.03, 0.146, 0.17), (0.012, 0.006, 0.01))
	# Papier listing : la liasse entre, une feuille ressort au-dessus.
	m.boite("listing", (0, 0.21, -0.17), (0.38, 0.12, 0.004), rot=(-30, 0, 0))
	m.boite("listing", (0, 0.29, -0.06), (0.38, 0.16, 0.003), rot=(-75, 0, 0))
	return m.construire()


def meuble_bas(nom, larg, haut, prof):
	"""Meuble bas métallique à deux portes (repère au sol, au centre ; avant vers +Z)."""
	m = Modele(nom)
	m.boite("metal_vert", (0, haut / 2 + 0.03, 0), (larg, haut - 0.06, prof))
	m.boite("noir_mat", (0, 0.015, 0), (larg - 0.06, 0.03, prof - 0.06))
	for s in (-1, 1):
		m.boite("metal_vert", (s * larg / 4, haut / 2 + 0.03, prof / 2 + 0.006), (larg / 2 - 0.02, haut - 0.12, 0.012))
		m.boite("chrome", (s * 0.03, haut * 0.6, prof / 2 + 0.018), (0.012, 0.1, 0.014))
	m.boite("metal_vert", (0, haut - 0.01, 0), (larg + 0.01, 0.02, prof + 0.01))
	return m.construire()


def photocopieur():
	"""Photocopieur de bureau 0,8 (X) × 0,9 × 0,6 (Z) m (repère au sol, au centre ; avant vers +Z,
	façade à z = 0,3). Le bac de sortie, le bouton COPIER et les copies sont posés par le jeu."""
	m = Modele("Photocopieur")
	m.boite("crt_beige", (0, 0.24, 0), (0.78, 0.48, 0.58))
	for k in range(2):
		y = 0.12 + k * 0.2
		m.boite("crt_beige", (0, y, 0.292), (0.72, 0.17, 0.012))
		m.boite("noir_mat", (0, y + 0.05, 0.302), (0.22, 0.02, 0.012))
	m.boite("crt_beige", (0, 0.68, 0), (0.8, 0.4, 0.6))
	m.boite("vitre_noire", (0, 0.88, -0.02), (0.7, 0.004, 0.5))
	m.boite("noir_mat", (0, 0.04, 0), (0.76, 0.08, 0.56))
	# Pupitre de commande sur l'avant, à gauche du bouton COPIER du jeu (côté x > 0).
	m.boite("metal_gris", (-0.15, 0.82, 0.29), (0.4, 0.09, 0.03))
	for i in range(5):
		m.boite("noir_mat", (-0.3 + i * 0.06, 0.83, 0.307), (0.035, 0.025, 0.006))
	m.boite("ecran_crt", (-0.05, 0.84, 0.307), (0.08, 0.03, 0.004))
	return m.construire()


def machine_a_ecrire():
	"""Machine à écrire mécanique 0,4 × 0,14 × 0,34 m (repère en bas, au centre ; clavier vers +Z,
	rouleau à l'arrière). La feuille et le texte tapé sont posés par le jeu."""
	m = Modele("MachineAEcrire")
	m.boite("machine_verte", (0, 0.035, 0), (0.36, 0.07, 0.3))
	m.boite("machine_verte", (0, 0.07, 0.11), (0.34, 0.035, 0.1), rot=(-16, 0, 0))
	m.carte("touches", (0, 0.092, 0.118), (0.155, 0, 0), (0, 0.012, 0.04), normale=(0, 0.95, 0.3))
	m.boite("noir_mat", (0, 0.068, 0.165), (0.2, 0.012, 0.02))
	m.boite("machine_verte", (0, 0.095, -0.06), (0.3, 0.05, 0.14))
	m.boite("noir_mat", (0, 0.1, 0.005), (0.18, 0.04, 0.03))
	# Chariot et rouleau.
	m.boite("machine_verte", (0, 0.13, -0.1), (0.44, 0.03, 0.06))
	m.tube("noir_mat", (-0.21, 0.155, -0.1), (0.21, 0.155, -0.1), 0.026, 0.026, cotes=12)
	for s in (-1, 1):
		m.tube("chrome", (s * 0.21, 0.155, -0.1), (s * 0.24, 0.155, -0.1), 0.018, 0.018, cotes=8)
	m.tube("chrome", (-0.22, 0.17, -0.08), (-0.27, 0.2, -0.02), 0.005, 0.005, cotes=5)
	m.boite("chrome", (0, 0.16, -0.065), (0.3, 0.004, 0.01))
	return m.construire()


def chariot_dossiers():
	"""Chariot à dossiers 0,9 × 0,9 × 0,45 m (repère au sol, au centre) : deux plateaux, poignée,
	roulettes, dossiers et boîtes d'archives."""
	m = Modele("ChariotDossiers")
	for y in (0.25, 0.75):
		m.boite("metal_gris", (0, y, 0), (0.9, 0.025, 0.45))
		m.boite("metal_gris", (0, y + 0.03, 0.215), (0.9, 0.04, 0.012))
		m.boite("metal_gris", (0, y + 0.03, -0.215), (0.9, 0.04, 0.012))
	for x in (-0.43, 0.43):
		for z in (-0.2, 0.2):
			m.tube("chrome", (x, 0.08, z), (x, 0.9, z), 0.012, 0.012, cotes=6)
			m.tube("noir_mat", (x, 0.08, z), (x, 0.06, z), 0.012, 0.012, cotes=6)
			m.tube("caoutchouc", (x - 0.02, 0.04, z), (x + 0.02, 0.04, z), 0.04, 0.04, cotes=10)
	m.tube("chrome", (-0.43, 0.9, -0.2), (-0.43, 0.9, 0.2), 0.014, 0.014, cotes=6)
	rng = np.random.default_rng(431)
	for k in range(7):
		m.boite("chemise", (-0.18 + rng.uniform(-0.02, 0.02), 0.774 + k * 0.012, 0.0), (0.32, 0.011, 0.24), rot=(0, rng.uniform(-10, 10), 0))
	_boite_archive(m, 0.2, 0.7625, 0.0, rng, larg=0.3)
	for k in range(3):
		_boite_archive(m, -0.25 + k * 0.105, 0.2625, 0.0, rng)
	m.boite("chemise", (0.22, 0.27, 0.02), (0.3, 0.02, 0.3), rot=(0, 12, 0))
	return m.construire()


def panneau_acoustique():
	"""Panneau d'isolation 1,2 × 1,4 m (repère au dos, au centre ; face +Z) : cadre et mousse en
	pointes de diamant."""
	m = Modele("PanneauAcoustique")
	m.boite("noir_mat", (0, 0, 0.01), (1.2, 1.4, 0.02))
	nx, ny = 8, 9
	w, h = 1.14 / nx, 1.34 / ny
	v, faces, uvs = [], [], []
	for j in range(ny):
		for i in range(nx):
			x0, y0 = -0.57 + i * w, -0.67 + j * h
			b = len(v)
			v += [(x0, y0, 0.02), (x0 + w, y0, 0.02), (x0 + w, y0 + h, 0.02), (x0, y0 + h, 0.02), (x0 + w / 2, y0 + h / 2, 0.065)]
			for a, c in ((0, 1), (1, 2), (2, 3), (3, 0)):
				faces.append((b + a, b + c, b + 4))
				uvs.append([(i / nx, j / ny), ((i + 1) / nx, j / ny), ((i + 0.5) / nx, (j + 0.5) / ny)])
	m.ajouter("mousse_acoustique", v, faces, uvs)
	for s in (-1, 1):
		m.boite("metal_gris", (s * 0.6, 0, 0.03), (0.02, 1.4, 0.06))
		m.boite("metal_gris", (0, s * 0.7, 0.03), (1.22, 0.02, 0.06))
	return m.construire()


def table_comparaison():
	"""Table de comparaison 1,5 × 0,7 m, plateau à 0,785 m (repère au sol, au centre) : plateau de
	noyer, ceinture, pieds tournés, barre d'entretoise."""
	m = Modele("TableComparaison")
	m.boite("noyer", (0, 0.76, 0), (1.5, 0.05, 0.7))
	m.boite("noyer", (0, 0.69, 0.3), (1.32, 0.09, 0.02))
	m.boite("noyer", (0, 0.69, -0.3), (1.32, 0.09, 0.02))
	for dx in (-0.68, 0.68):
		m.boite("noyer", (dx, 0.69, 0), (0.02, 0.09, 0.58))
		for dz in (-0.28, 0.28):
			m.prisme("noyer", (dx, 0, dz), 0.022, 0.03, 0.0, 0.735, cotes=8, angle0=22.5)
	m.tube("noyer", (-0.68, 0.18, 0), (0.68, 0.18, 0), 0.015, 0.015, cotes=6)
	m.boite("chrome", (0, 0.645, 0.311), (0.1, 0.012, 0.012))
	return m.construire()


def lutrin():
	"""Meuble du registre 0,7 × 1,0 × 0,4 m (repère au sol, au centre ; avant vers -Z) : caisson à
	panneaux moulurés, corniche."""
	m = Modele("Lutrin")
	m.boite("noyer", (0, 0.49, 0), (0.66, 0.94, 0.38))
	m.boite("noyer", (0, 0.985, 0), (0.72, 0.03, 0.42))
	m.boite("noir_mat", (0, 0.02, 0), (0.62, 0.04, 0.34))
	for y in (0.3, 0.72):
		m.boite("noyer", (0, y, -0.195), (0.52, 0.32, 0.012))
		m.boite("noyer", (0, y, -0.2), (0.44, 0.24, 0.006))
	return m.construire()


def cartons_sol():
	"""Cartons d'archives empilés au sol, 0,9 × 0,8 × 0,45 m (repère au sol, au centre ; étiquettes
	vers +Z), un couvercle posé de travers."""
	m = Modele("CartonsSol")
	rng = np.random.default_rng(441)
	def carton(c, rot):
		m.boite("carton", (c[0], c[1] + 0.13, c[2]), (0.4, 0.26, 0.3), rot=(0, rot, 0))
		a = math.radians(rot)
		f = (c[0] + math.sin(a) * 0.151, c[1] + 0.13, c[2] + math.cos(a) * 0.151)
		m.carte("etiquette_archive", f, (math.cos(a) * 0.19, 0, -math.sin(a) * 0.19), (0, 0.12, 0), normale=(math.sin(a), 0, math.cos(a)))
	carton((-0.22, 0, 0.0), 3)
	carton((0.22, 0, 0.02), -5)
	carton((-0.2, 0.26, 0.01), 8)
	carton((0.25, 0.26, -0.02), -12)
	carton((0.0, 0.52, 0.0), 20)
	m.boite("carton", (0.32, 0.01, 0.32), (0.42, 0.02, 0.32), rot=(0, 35, 0))
	for k in range(5):
		m.boite("chemise", (-0.3 + rng.uniform(-0.05, 0.05), 0.006 + k * 0.004, 0.33), (0.24, 0.004, 0.31), rot=(0, rng.uniform(-30, 30), 0))
	return m.construire()


def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	preparer()
	rayonnage(2.2, 451)
	rayonnage(2.6, 452)
	rayonnage(2.8, 453)
	ecran_crt()
	imprimante()
	meuble_bas("MeubleImprimante", 0.7, 0.7, 0.5)
	meuble_bas("MeubleCatalogue", 0.8, 0.74, 0.5)
	photocopieur()
	machine_a_ecrire()
	chariot_dossiers()
	panneau_acoustique()
	table_comparaison()
	lutrin()
	cartons_sol()
	cour.classeur_metal()
	cour.panneau_liege()
	cour.exporter(SORTIE)


if __name__ == "__main__":
	main()
