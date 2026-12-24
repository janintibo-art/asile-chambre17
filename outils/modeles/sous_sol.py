# Fabrique les machines et le matériel du sous-sol (chapitre 4, v59) : chaudière, pompes sur socle,
# étagères de réserve chargées, pupitres de commande, panneau d'outils, mannequin d'entraînement,
# armoire métallique, servante d'atelier, extincteur, caisses en bois, banc d'attente, coffrets
# électriques et bidons.
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/sous_sol.py
# Résultat : modeles/sous_sol.glb. Outils, textures et matériaux communs : outils/modeles/cour.py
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

SORTIE = os.path.normpath(os.path.join(ICI, "..", "..", "modeles", "sous_sol.glb"))

# Planches des étagères de la réserve (comme SousSol._etagere) et leur profondeur.
PLANCHES = [0.1 + i * 0.62 for i in range(4)]
PROFONDEUR = 0.5


def tex_peinture(nom, base, graine, ecailles=0.5):
	"""Métal peint, écaillé et rouillé par endroits."""
	n = 256
	val = 0.85 + (fbm(n, graine) - 0.5) * 0.25
	rgb = teinte(base, val)
	rouille = np.clip((bruit(n, 20, graine + 1) - (1 - ecailles * 0.5)) * 4, 0, 1)[:, :, None]
	rgb = rgb * (1 - rouille) + np.array((0.36, 0.2, 0.1)) * rouille * (0.8 + (bruit(n, 6, graine + 2)[:, :, None] - 0.5))
	return image(nom, rgb)


def tex_caisse():
	"""Planches de caisse en bois clair, pochoir effacé."""
	n = 256
	yy, xx = np.mgrid[0:n, 0:n]
	val = 0.8 + (bruit(n, 64, 501) - 0.5) * 0.25 + 0.06 * np.sin(xx / n * 90 + bruit(n, 16, 502) * 6)
	rgb = teinte((0.58, 0.45, 0.3), val)
	rgb[(yy % 64) < 3] *= 0.55
	poch = (np.abs(xx - 128) < 60) & (np.abs(yy - 120) < 14) & (bruit(n, 8, 503) > 0.45)
	rgb[poch] = rgb[poch] * 0.4
	return image("caisse_bois", rgb)


def tex_isorel():
	"""Panneau perforé brun pour les outils."""
	n = 256
	yy, xx = np.mgrid[0:n, 0:n]
	val = 0.85 + (bruit(n, 48, 511) - 0.5) * 0.2
	rgb = teinte((0.46, 0.36, 0.24), val)
	trou = ((xx % 16) - 8) ** 2 + ((yy % 16) - 8) ** 2 < 5
	rgb[trou] = (0.08, 0.06, 0.05)
	return image("isorel", rgb)


def tex_avertissement():
	"""Étiquette jaune « danger électrique » d'un coffret."""
	n = 128
	yy, xx = np.mgrid[0:n, 0:n]
	rgb = np.ones((n, n, 3), dtype=np.float32) * np.array((0.82, 0.68, 0.18))
	tri = (yy > 20) & (yy < 108) & (np.abs(xx - 64) < (yy - 20) * 0.55)
	bord = tri & ~((yy > 30) & (yy < 100) & (np.abs(xx - 64) < (yy - 30) * 0.5))
	rgb[bord] = (0.08, 0.08, 0.08)
	eclair = (np.abs((xx - 64) + (yy - 70) * 0.4) < 5) & (yy > 45) & (yy < 95)
	rgb[eclair] = (0.08, 0.08, 0.08)
	return image("avertissement", rgb)


def preparer():
	cour.preparer_materiaux()
	materiau("chaudiere", tex_peinture("chaudiere", (0.44, 0.28, 0.22), 521, 0.7), rugosite=0.6, metallique=0.3)
	materiau("pompe_bleue", tex_peinture("pompe_bleue", (0.25, 0.37, 0.45), 522, 0.4), rugosite=0.45, metallique=0.4)
	materiau("moteur_vert", tex_peinture("moteur_vert", (0.3, 0.38, 0.32), 523, 0.3), rugosite=0.5, metallique=0.4)
	materiau("pupitre", tex_peinture("pupitre", (0.48, 0.5, 0.47), 524, 0.25), rugosite=0.6, metallique=0.3)
	materiau("armoire_grise", tex_peinture("armoire_grise", (0.36, 0.42, 0.38), 525, 0.3), rugosite=0.55, metallique=0.3)
	materiau("servante_rouge", tex_peinture("servante_rouge", (0.55, 0.14, 0.1), 526, 0.25), rugosite=0.5, metallique=0.3)
	materiau("extincteur", None, (0.62, 0.12, 0.1), rugosite=0.35, metallique=0.2)
	materiau("caisse_bois", tex_caisse(), rugosite=0.9)
	materiau("isorel", tex_isorel(), rugosite=0.9)
	materiau("avertissement", tex_avertissement(), rugosite=0.6)
	materiau("chrome", None, (0.7, 0.72, 0.72), rugosite=0.3, metallique=0.9)
	materiau("laiton", None, (0.66, 0.52, 0.26), rugosite=0.35, metallique=0.9)
	materiau("toile_mannequin", cour.tex_pierre("toile_mannequin", (0.62, 0.57, 0.45), 527, 0.2), rugosite=1.0)
	materiau("cadran", None, (0.88, 0.85, 0.77), rugosite=0.4)
	materiau("plaque_noire", None, (0.12, 0.13, 0.12), rugosite=0.6)
	materiau("bidon_vert", None, (0.24, 0.33, 0.22), rugosite=0.6, metallique=0.2)
	materiau("bidon_rouge", None, (0.48, 0.13, 0.1), rugosite=0.6, metallique=0.2)
	materiau("voyant_rouge", None, (0.5, 0.08, 0.06), rugosite=0.3, emission=(0.6, 0.05, 0.03), force=0.6)
	materiau("voyant_vert", None, (0.1, 0.4, 0.15), rugosite=0.3)


def _bride(m, mat, a, b, r):
	m.tube(mat, a, b, r, r, cotes=12)


def _manometre(m, c, normale_z=1, r=0.07):
	m.tube("laiton", (c[0], c[1], c[2]), (c[0], c[1], c[2] + normale_z * 0.03), r, r, cotes=12)
	m.tube("cadran", (c[0], c[1], c[2] + normale_z * 0.031), (c[0], c[1], c[2] + normale_z * 0.032), r * 0.85, r * 0.85, cotes=12)
	m.boite("noir_mat", (c[0] + r * 0.25, c[1] + r * 0.15, c[2] + normale_z * 0.034), (r * 0.6, 0.006, 0.002), rot=(0, 0, 35))


def chaudiere():
	"""Chaudière debout, rayon 0,75 m, 2,2 m de haut (repère au sol, au centre ; porte du brûleur
	vers +Z), conduit de fumée jusqu'au plafond (3 m), trois départs vers +Z (comme l'ancienne)."""
	m = Modele("Chaudiere")
	m.prisme("beton", (0, 0, 0), 0.82, 0.82, 0.0, 0.12, cotes=20)
	m.prisme("chaudiere", (0, 0, 0), 0.75, 0.75, 0.12, 2.05, cotes=24)
	m.prisme("chaudiere", (0, 0, 0), 0.75, 0.3, 2.05, 2.25, cotes=24)
	for y in (0.35, 1.05, 1.75):
		m.prisme("metal_gris", (0, 0, 0), 0.765, 0.765, y, y + 0.05, cotes=24)
	m.tube("metal_gris", (0, 2.2, 0), (0, 3.0, 0), 0.12, 0.12, cotes=12, bouts=False)
	m.tube("metal_gris", (0, 2.6, 0), (0, 2.64, 0), 0.15, 0.15, cotes=12)
	# Porte du brûleur et regard.
	m.boite("plaque_noire", (0, 0.5, 0.74), (0.46, 0.4, 0.06))
	m.boite("chaudiere", (0, 0.5, 0.775), (0.42, 0.36, 0.02))
	m.tube("chrome", (0.15, 0.5, 0.79), (0.15, 0.5, 0.83), 0.015, 0.015, cotes=6)
	m.tube("voyant_rouge", (-0.1, 0.55, 0.786), (-0.1, 0.55, 0.79), 0.03, 0.03, cotes=10)
	m.boite("plaque_noire", (0, 1.4, 0.75), (0.3, 0.12, 0.02))
	_manometre(m, (0.3, 1.45, 0.68), 1, 0.08)
	_manometre(m, (-0.32, 1.45, 0.67), 1, 0.06)
	# Trois départs vers l'avant, chacun avec sa vanne.
	for i in range(3):
		y = 1.0 + i * 0.4
		m.tube("metal_gris", (0.4, y, 0.6), (0.4, y, 1.25), 0.09, 0.09, cotes=10)
		_bride(m, "metal_gris", (0.4, y, 0.95), (0.4, y, 0.98), 0.13)
		m.tube("laiton", (0.4, y + 0.09, 1.1), (0.4, y + 0.2, 1.1), 0.015, 0.015, cotes=5)
		m.tube("servante_rouge", (0.32, y + 0.2, 1.1), (0.48, y + 0.2, 1.1), 0.06, 0.06, cotes=10)
	return m.construire()


def pompe():
	"""Pompe centrifuge et son moteur sur un socle en béton 0,9 × 0,3 × 1,6 m (repère au sol, au
	centre ; axe le long de Z), colonne de refoulement jusqu'au plafond (3 m)."""
	m = Modele("Pompe")
	m.boite("beton", (0, 0.15, 0), (0.9, 0.3, 1.6))
	m.boite("metal_gris", (0, 0.32, 0), (0.6, 0.04, 1.4))
	# Moteur à ailettes (côté -Z) et accouplement.
	m.tube("moteur_vert", (0, 0.65, -0.65), (0, 0.65, -0.05), 0.28, 0.28, cotes=16)
	for k in range(8):
		z = -0.6 + k * 0.07
		m.tube("moteur_vert", (0, 0.65, z), (0, 0.65, z + 0.02), 0.31, 0.31, cotes=16, bouts=False)
	m.boite("moteur_vert", (0, 0.42, -0.35), (0.5, 0.1, 0.5))
	m.boite("plaque_noire", (0.29, 0.75, -0.35), (0.02, 0.16, 0.22))
	m.tube("chrome", (0, 0.65, -0.05), (0, 0.65, 0.12), 0.06, 0.06, cotes=10)
	m.tube("servante_rouge", (0, 0.65, -0.02), (0, 0.65, 0.1), 0.1, 0.1, cotes=10, bouts=False)
	# Volute de la pompe.
	m.tube("pompe_bleue", (0, 0.68, 0.12), (0, 0.68, 0.45), 0.34, 0.34, cotes=18)
	m.boite("pompe_bleue", (0, 0.45, 0.28), (0.4, 0.2, 0.3))
	m.tube("pompe_bleue", (0, 0.68, 0.45), (0, 0.68, 0.7), 0.12, 0.12, cotes=12)
	_bride(m, "metal_gris", (0, 0.68, 0.66), (0, 0.68, 0.7), 0.17)
	# Refoulement : départ en haut de la volute, colonne verticale jusqu'au plafond.
	m.tube("pompe_bleue", (0, 1.0, 0.28), (0, 3.0, 0.28), 0.1, 0.1, cotes=12, bouts=False)
	for y in (1.05, 1.9):
		_bride(m, "metal_gris", (0, y, 0.28), (0, y + 0.04, 0.28), 0.15)
	m.tube("servante_rouge", (-0.18, 1.45, 0.28), (0.18, 1.45, 0.28), 0.07, 0.07, cotes=10)
	m.tube("laiton", (0, 1.45, 0.28), (0, 1.45, 0.4), 0.02, 0.02, cotes=6)
	_manometre(m, (0.0, 1.25, 0.39), 1, 0.06)
	return m.construire()


def _caisse(m, c, t, rot=0.0):
	m.boite("caisse_bois", c, t, rot=(0, rot, 0))
	# Liteaux d'angle.
	a = math.radians(rot)
	for sx in (-1, 1):
		for sz in (-1, 1):
			dx, dz = sx * (t[0] / 2), sz * (t[2] / 2)
			p = (c[0] + dx * math.cos(a) + dz * math.sin(a), c[1], c[2] - dx * math.sin(a) + dz * math.cos(a))
			m.boite("planche", p, (0.03, t[1] + 0.005, 0.03), rot=(0, rot, 0))


def _bidon(m, c, mat, h=0.36):
	m.boite(mat, (c[0], c[1] + h / 2, c[2]), (0.17, h, 0.3))
	m.tube(mat, (c[0], c[1] + h, c[2] - 0.08), (c[0], c[1] + h + 0.05, c[2] - 0.08), 0.025, 0.025, cotes=6)
	m.boite(mat, (c[0], c[1] + h + 0.02, c[2] + 0.04), (0.03, 0.04, 0.14))


def etagere(longueur, graine):
	"""Étagère de réserve de 'longueur' m le long de X, 0,5 m de profondeur, 2,1 m de haut (repère au
	sol, au centre ; avant vers +Z) : caisses, cartons, bidons, rouleaux de câble, pots de peinture."""
	m = Modele("Etagere%03d" % round(longueur * 100))
	rng = np.random.default_rng(graine)
	L, p = longueur, PROFONDEUR
	for sx in (-1, 1):
		for sz in (-1, 1):
			m.boite("metal_vert", (sx * (L / 2 - 0.02), 1.05, sz * (p / 2 - 0.02)), (0.04, 2.1, 0.04))
	n_montants = int(L / 1.4)
	for k in range(1, n_montants + 1):
		x = -L / 2 + k * L / (n_montants + 1)
		for sz in (-1, 1):
			m.boite("metal_vert", (x, 1.05, sz * (p / 2 - 0.02)), (0.04, 2.1, 0.04))
	for y in PLANCHES:
		m.boite("metal_gris", (0, y, 0), (L, 0.03, p))
		m.boite("metal_vert", (0, y - 0.03, p / 2 - 0.02), (L, 0.05, 0.03))
	for y in PLANCHES[:3]:
		base = y + 0.015
		x = -L / 2 + 0.06
		while x < L / 2 - 0.2:
			r = rng.random()
			reste = L / 2 - 0.05 - x
			if r < 0.12:
				x += rng.uniform(0.2, 0.45)
			elif r < 0.45 and reste > 0.5:
				w, h = rng.uniform(0.4, 0.48), rng.uniform(0.3, 0.42)
				_caisse(m, (x + w / 2, base + h / 2, 0.0), (w, h, 0.42), rng.uniform(-4, 4))
				x += w + 0.03
			elif r < 0.65 and reste > 0.4:
				w, h = rng.uniform(0.32, 0.4), rng.uniform(0.22, 0.3)
				m.boite("carton", (x + w / 2, base + h / 2, 0.02), (w, h, 0.38), rot=(0, rng.uniform(-6, 6), 0))
				if rng.random() < 0.5 and h < 0.27:
					m.boite("carton", (x + w / 2, base + h + 0.1, 0.02), (w * 0.8, 0.2, 0.3), rot=(0, rng.uniform(-10, 10), 0))
				x += w + 0.04
			elif r < 0.8 and reste > 0.4:
				for k in range(int(rng.integers(1, 4))):
					if x + 0.2 > L / 2 - 0.05:
						break
					_bidon(m, (x + 0.09, base, 0.04), "bidon_vert" if rng.random() < 0.6 else "bidon_rouge")
					x += 0.2
			elif r < 0.9 and reste > 0.35:
				# Rouleau de câble posé à plat.
				m.tube("noir_mat", (x + 0.16, base, 0.0), (x + 0.16, base + 0.12, 0.0), 0.15, 0.15, cotes=14)
				m.tube("metal_gris", (x + 0.16, base + 0.12, 0.0), (x + 0.16, base + 0.125, 0.0), 0.06, 0.06, cotes=10)
				x += 0.36
			elif reste > 0.3:
				for k in range(int(rng.integers(2, 4))):
					if x + 0.14 > L / 2 - 0.05:
						break
					m.prisme("metal_gris", (x + 0.07, 0, 0.08), 0.065, 0.065, base, base + 0.17, cotes=10)
					m.prisme("noir_mat" if k % 2 else "metal_jaune", (x + 0.07, 0, 0.08), 0.066, 0.066, base + 0.06, base + 0.13, cotes=10)
					x += 0.14
			else:
				x += 0.15
	return m.construire()


def pupitre():
	"""Pupitre de commande 0,9 × 0,9 × 0,5 m (repère au sol, au centre ; opérateur vers +Z) :
	caisson, plateau incliné de 20° au même plan que l'ancien (le jeu y pose ses étiquettes),
	joues, plinthe, porte de visite."""
	m = Modele("Pupitre")
	m.boite("pupitre", (0, 0.47, -0.01), (0.86, 0.86, 0.48))
	m.boite("plaque_noire", (0, 0.03, 0), (0.82, 0.06, 0.44))
	for s in (-1, 1):
		m.boite("pupitre", (s * 0.44, 0.5, 0.0), (0.03, 1.0, 0.52))
	m.boite("plaque_noire", (0, 0.96, 0.03), (0.86, 0.04, 0.55), rot=(20, 0, 0))
	m.boite("pupitre", (0, 0.955, 0.03), (0.9, 0.03, 0.57), rot=(20, 0, 0))
	m.boite("pupitre", (0, 0.45, 0.235), (0.7, 0.6, 0.012))
	m.tube("chrome", (0.28, 0.5, 0.24), (0.28, 0.5, 0.27), 0.015, 0.015, cotes=6)
	m.boite("metal_gris", (-0.25, 0.75, 0.243), (0.16, 0.05, 0.004))
	return m.construire()


def panneau_outils():
	"""Panneau d'outils perforé 2,4 × 1,0 m (repère au milieu, au dos ; face +Z à 0,015) au-dessus du
	banc : cadre, clés, marteau, scie, tournevis, pince, rouleau de ruban. La zone du bouton du jeu
	(x 0,6 à 0,9, y -0,4 à -0,2) reste libre."""
	m = Modele("PanneauOutils")
	m.boite("isorel", (0, 0, 0), (2.4, 1.0, 0.03))
	for s in (-1, 1):
		m.boite("planche", (s * 1.19, 0, 0.01), (0.04, 1.02, 0.05))
		m.boite("planche", (0, s * 0.49, 0.01), (2.42, 0.04, 0.05))
	z = 0.025
	# Clés plates de tailles croissantes.
	for i in range(6):
		x = -1.0 + i * 0.07
		l = 0.16 + i * 0.025
		m.boite("chrome", (x, 0.12 - l / 2 + 0.1, z), (0.018, l, 0.008))
		m.boite("chrome", (x, 0.22, z), (0.04, 0.035, 0.008))
	# Marteau.
	m.boite("planche", (-0.45, 0.1, z), (0.035, 0.32, 0.03))
	m.boite("metal_gris", (-0.45, 0.27, z + 0.005), (0.13, 0.04, 0.04))
	# Scie.
	m.boite("chrome", (-0.1, 0.15, z - 0.005), (0.42, 0.11, 0.003), rot=(0, 0, 4))
	m.boite("servante_rouge", (0.14, 0.15, z), (0.1, 0.12, 0.025))
	# Tournevis.
	for i in range(5):
		x = 0.35 + i * 0.06
		m.tube("servante_rouge" if i % 2 else "metal_jaune", (x, 0.3, z), (x, 0.2, z), 0.014, 0.014, cotes=6)
		m.tube("chrome", (x, 0.2, z), (x, 0.06, z), 0.004, 0.004, cotes=4)
	# Pince et ruban.
	m.boite("servante_rouge", (0.8, 0.22, z), (0.03, 0.12, 0.02), rot=(0, 0, 10))
	m.boite("servante_rouge", (0.84, 0.22, z), (0.03, 0.12, 0.02), rot=(0, 0, -10))
	m.boite("metal_gris", (0.82, 0.07, z), (0.04, 0.1, 0.02))
	m.tube("noir_mat", (1.0, 0.18, z - 0.01), (1.0, 0.18, z + 0.03), 0.06, 0.06, cotes=12)
	# Crochets vides (outils manquants).
	for x in (-0.75, -0.7, 0.55):
		m.tube("chrome", (x, -0.05, 0.015), (x, -0.05, 0.06), 0.004, 0.004, cotes=4)
	return m.construire()


def mannequin():
	"""Mannequin d'entraînement : pied lesté, mât, buste rembourré sans visage, sangles."""
	m = Modele("Mannequin")
	m.prisme("metal_gris", (0, 0, 0), 0.25, 0.22, 0.0, 0.08, cotes=16)
	m.tube("metal_gris", (0, 0.08, 0), (0, 0.95, 0), 0.03, 0.03, cotes=8)
	m.boule("toile_mannequin", (0, 1.3, 0), (0.21, 0.36, 0.17), subdiv=2)
	m.boule("toile_mannequin", (0, 1.81, 0), (0.1, 0.13, 0.1), subdiv=2)
	m.tube("toile_mannequin", (0, 1.62, 0), (0, 1.7, 0), 0.06, 0.05, cotes=8)
	for y in (1.12, 1.42):
		m.prisme("noir_mat", (0, 0, 0), 0.205, 0.205, y, y + 0.05, cotes=14)
	m.boite("plaque_noire", (0, 1.3, 0.165), (0.12, 0.12, 0.02))
	return m.construire()


def armoire_metal():
	"""Armoire métallique à deux portes 0,9 (X) × 1,9 × 0,5 (Z) m (repère au sol, au centre ; avant
	vers +Z), aérations, poignée, étiquette."""
	m = Modele("ArmoireMetal")
	m.boite("armoire_grise", (0, 0.95, 0), (0.9, 1.9, 0.5))
	for s in (-1, 1):
		m.boite("armoire_grise", (s * 0.222, 0.97, 0.255), (0.43, 1.78, 0.012))
		for k in range(5):
			m.boite("plaque_noire", (s * 0.222, 1.6 + k * 0.035, 0.262), (0.2, 0.012, 0.003))
	m.boite("chrome", (0.03, 1.0, 0.27), (0.02, 0.18, 0.02))
	m.boite("papier", (-0.22, 1.35, 0.262), (0.14, 0.08, 0.002))
	return m.construire()


def servante():
	"""Servante d'atelier 0,8 × 0,85 × 0,45 m (repère au sol, au centre) : tiroirs, poignée, outils
	et chiffon sur le dessus, roulettes."""
	m = Modele("Servante")
	m.boite("servante_rouge", (0, 0.47, 0), (0.76, 0.66, 0.43))
	m.boite("plaque_noire", (0, 0.815, 0), (0.8, 0.03, 0.45))
	for k in range(5):
		y = 0.2 + k * 0.12
		m.boite("servante_rouge", (0, y, 0.219), (0.72, 0.1, 0.008))
		m.boite("chrome", (0, y + 0.02, 0.228), (0.3, 0.015, 0.01))
	for x in (-0.33, 0.33):
		for z in (-0.17, 0.17):
			m.tube("caoutchouc", (x - 0.02, 0.05, z), (x + 0.02, 0.05, z), 0.05, 0.05, cotes=10)
	m.tube("chrome", (-0.4, 0.75, -0.18), (-0.4, 0.75, 0.18), 0.012, 0.012, cotes=6)
	m.boite("chrome", (-0.15, 0.84, 0.05), (0.22, 0.02, 0.03), rot=(0, 20, 0))
	m.boite("metal_gris", (0.1, 0.85, -0.05), (0.16, 0.04, 0.08))
	m.boite("tissu_chiffon" if False else "papier", (0.25, 0.835, 0.08), (0.18, 0.01, 0.14), rot=(0, -25, 0))
	return m.construire()


def extincteur():
	"""Extincteur sur son support mural (repère au sol, au centre ; mur vers -Z)."""
	m = Modele("Extincteur")
	m.prisme("extincteur", (0, 0, 0), 0.08, 0.08, 0.02, 0.46, cotes=14)
	m.prisme("extincteur", (0, 0, 0), 0.08, 0.035, 0.46, 0.5, cotes=14)
	m.tube("noir_mat", (0, 0.5, 0), (0, 0.55, 0), 0.02, 0.02, cotes=6)
	m.boite("noir_mat", (0.03, 0.56, 0), (0.1, 0.012, 0.03), rot=(0, 0, 15))
	m.tube("noir_mat", (0.02, 0.53, 0.0), (0.09, 0.4, 0.04), 0.008, 0.008, cotes=5)
	m.tube("noir_mat", (0.09, 0.4, 0.04), (0.08, 0.15, 0.08), 0.008, 0.008, cotes=5)
	m.boite("papier", (0, 0.28, 0.081), (0.08, 0.11, 0.002))
	m.boite("metal_gris", (0, 0.35, -0.1), (0.06, 0.25, 0.02))
	return m.construire()


def caisses_reserve():
	"""Deux caisses en bois empilées (repère au sol, au centre de celle du bas), comme les blocs
	d'avant : 0,6 × 0,5 × 0,6 m tournée de 12°, et 0,5 × 0,4 × 0,5 m tournée de -8° posée dessus."""
	m = Modele("CaissesReserve")
	_caisse(m, (0, 0.25, 0), (0.6, 0.5, 0.6), 12)
	_caisse(m, (0.1, 0.7, 0), (0.5, 0.4, 0.5), -8)
	return m.construire()


def banc_attente():
	"""Banc d'attente métallique 1,2 × 0,45 × 0,4 m (repère au sol, au centre ; assis vers -Z) :
	trois sièges en tôle perforée sur poutre, pieds."""
	m = Modele("BancAttente")
	m.boite("metal_gris", (0, 0.3, 0), (1.2, 0.05, 0.06))
	for x in (-0.5, 0.5):
		m.boite("metal_gris", (x, 0.15, 0), (0.05, 0.3, 0.36))
		m.boite("metal_gris", (x, 0.01, 0), (0.08, 0.02, 0.38))
	for i in range(3):
		x = -0.4 + i * 0.4
		m.boite("moteur_vert", (x, 0.44, -0.02), (0.38, 0.025, 0.36), rot=(-3, 0, 0))
		m.boite("moteur_vert", (x, 0.66, 0.17), (0.38, 0.36, 0.02), rot=(-10, 0, 0))
		m.boite("metal_gris", (x, 0.37, 0.0), (0.04, 0.12, 0.04))
	return m.construire()


def coffret_electrique():
	"""Coffret électrique mural 0,5 × 0,7 × 0,2 m (repère au dos, au centre ; face +Z), étiquette
	de danger, voyants, câbles qui montent vers le plafond."""
	m = Modele("CoffretElectrique")
	m.boite("armoire_grise", (0, 0, 0.1), (0.5, 0.7, 0.2))
	m.boite("armoire_grise", (0, 0, 0.205), (0.46, 0.66, 0.01))
	m.carte("avertissement", (0, 0.18, 0.211), (0.06, 0, 0), (0, 0.06, 0), normale=(0, 0, 1))
	m.tube("voyant_rouge", (-0.12, -0.2, 0.21), (-0.12, -0.2, 0.22), 0.015, 0.015, cotes=8)
	m.tube("voyant_vert", (-0.06, -0.2, 0.21), (-0.06, -0.2, 0.22), 0.015, 0.015, cotes=8)
	m.boite("chrome", (0.18, 0, 0.215), (0.02, 0.1, 0.02))
	for x in (-0.1, 0.0, 0.1):
		m.tube("noir_mat", (x, 0.35, 0.1), (x, 1.2, 0.1), 0.012, 0.012, cotes=5, bouts=False)
	return m.construire()


def bidons():
	"""Trois bidons et un seau au sol (repère au sol, au centre ; contre un mur côté -Z)."""
	m = Modele("Bidons")
	_bidon(m, (-0.25, 0, -0.05), "bidon_vert", 0.4)
	_bidon(m, (-0.05, 0, -0.05), "bidon_rouge", 0.36)
	_bidon(m, (0.12, 0, -0.02), "bidon_vert", 0.4)
	m.prisme("metal_gris", (0.35, 0, 0.05), 0.11, 0.14, 0.0, 0.28, cotes=12)
	m.tube("metal_gris", (0.22, 0.3, 0.05), (0.48, 0.3, 0.05), 0.004, 0.004, cotes=4)
	return m.construire()


def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	preparer()
	chaudiere()
	pompe()
	etagere(5.4, 531)
	etagere(2.6, 532)
	etagere(3.2, 533)
	pupitre()
	panneau_outils()
	mannequin()
	armoire_metal()
	servante()
	extincteur()
	caisses_reserve()
	banc_attente()
	coffret_electrique()
	bidons()
	cour.exporter(SORTIE)


if __name__ == "__main__":
	main()
