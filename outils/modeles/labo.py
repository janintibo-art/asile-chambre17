# Fabrique les meubles et les appareils du laboratoire L-04 (chapitre 5, v60) : terminaux à écran
# vert sur leur meuble, rayonnage de bandes magnétiques, comptoir d'accueil, téléphone et lampe,
# armoire étroite, table de laboratoire, établi d'atelier, armoire de recharge, desserte, cages de
# mesure, conservateur P-51, bouteilles de gaz, et le pupitre du sous-sol (même modèle).
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/labo.py
# Résultat : modeles/labo.glb. Outils, textures et matériaux communs : outils/modeles/cour.py et
# outils/modeles/sous_sol.py (coordonnées de Godot, en mètres, chaque modèle autour de son point de
# pose ; les collisions restent dans les scripts du jeu et ne changent pas).

import math
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)

import bpy  # noqa: E402
import numpy as np  # noqa: E402

import cour  # noqa: E402
import sous_sol  # noqa: E402
from cour import Modele, materiau, image, bruit, fbm, teinte  # noqa: E402

SORTIE = os.path.normpath(os.path.join(ICI, "..", "..", "modeles", "labo.glb"))

PLANCHES = [0.1 + i * 0.62 for i in range(4)]


def tex_stratifie():
	"""Stratifié clair moucheté des plans de travail."""
	n = 256
	val = 0.92 + (bruit(n, 4, 601) - 0.5) * 0.12 + (fbm(n, 602) - 0.5) * 0.06
	return image("stratifie", teinte((0.82, 0.8, 0.74), val))


def tex_clavier():
	h, w = 64, 256
	yy, xx = np.mgrid[0:h, 0:w]
	rgb = np.ones((h, w, 3), dtype=np.float32) * np.array((0.42, 0.4, 0.35))
	touche = ((xx % 16) > 2) & ((yy % 16) > 2)
	rgb[touche] = (0.78, 0.76, 0.68)
	rgb[(yy > 48) & (xx > 64) & (xx < 192) & ((yy % 16) > 2)] = (0.78, 0.76, 0.68)
	return image("clavier", rgb)


def tex_bandes():
	"""Dos de boîtiers de bandes magnétiques : couleurs alternées, étiquettes."""
	h, w = 128, 512
	yy, xx = np.mgrid[0:h, 0:w]
	rgb = np.zeros((h, w, 3), dtype=np.float32)
	rng = np.random.default_rng(611)
	couleurs = [(0.2, 0.22, 0.25), (0.35, 0.36, 0.38), (0.15, 0.16, 0.17), (0.4, 0.33, 0.22), (0.22, 0.28, 0.33)]
	x = 0
	while x < w:
		lw = int(rng.integers(14, 22))
		c = couleurs[int(rng.integers(len(couleurs)))]
		rgb[:, x:x + lw] = c
		rgb[30:58, x + 3:x + lw - 3] = (0.86, 0.84, 0.76)
		rgb[40:44, x + 5:x + lw - 5] = (0.3, 0.3, 0.35)
		rgb[:, x + lw - 1:x + lw] = 0.05
		x += lw
	rgb *= (0.92 + (bruit(512, 32, 612)[:h, :w] - 0.5) * 0.15)[:, :, None]
	return image("dos_bandes", rgb)


def preparer():
	sous_sol.preparer()
	materiau("stratifie", tex_stratifie(), rugosite=0.4)
	materiau("clavier", tex_clavier(), rugosite=0.6)
	materiau("dos_bandes", tex_bandes(), rugosite=0.6)
	materiau("crt_creme", None, (0.74, 0.71, 0.61), rugosite=0.6)
	materiau("anthracite", cour.tex_metal("anthracite", (0.2, 0.21, 0.22), 621, 0.08), rugosite=0.45, metallique=0.6)
	materiau("blanc_labo", None, (0.82, 0.83, 0.8), rugosite=0.4, metallique=0.1)
	materiau("gaz_vert", None, (0.22, 0.42, 0.28), rugosite=0.35, metallique=0.3)
	materiau("gaz_gris", None, (0.45, 0.47, 0.48), rugosite=0.35, metallique=0.3)
	materiau("voyant_ambre", None, (0.6, 0.4, 0.1), rugosite=0.3, emission=(0.7, 0.45, 0.1), force=0.5)


def terminal():
	"""Terminal sur meuble 1,0 × 0,78 × 0,6 m (repère au sol, au centre ; opérateur vers +Z). Écran
	cathodique dont la façade est à z = 0,16 (le jeu pose le verre et le texte devant) ; clavier au
	milieu, les coins avant du plateau restent libres pour les touches et le bac du jeu."""
	m = Modele("TerminalLabo")
	m.boite("stratifie", (0, 0.765, 0), (1.02, 0.03, 0.62))
	m.boite("blanc_labo", (-0.32, 0.38, 0.0), (0.34, 0.75, 0.56))
	for k in range(3):
		y = 0.15 + k * 0.22
		m.boite("blanc_labo", (-0.32, y, 0.285), (0.32, 0.2, 0.012))
		m.boite("chrome", (-0.32, y + 0.06, 0.296), (0.12, 0.015, 0.012))
	m.boite("blanc_labo", (0.47, 0.38, 0.0), (0.04, 0.75, 0.56))
	m.boite("blanc_labo", (0.08, 0.6, -0.27), (0.76, 0.3, 0.02))
	# Écran : coque arrière effilée, façade, cadre sombre autour du verre.
	m.boite("crt_creme", (0, 1.0, 0.115), (0.5, 0.42, 0.09))
	m.boite("crt_creme", (0, 1.0, -0.03), (0.44, 0.36, 0.2))
	m.boite("crt_creme", (0, 0.99, -0.17), (0.32, 0.26, 0.1))
	m.boite("noir_mat", (0, 1.02, 0.158), (0.42, 0.32, 0.006))
	m.boite("crt_creme", (0, 0.795, 0.0), (0.3, 0.03, 0.3))
	m.tube("voyant_vert", (0.2, 0.83, 0.161), (0.2, 0.83, 0.165), 0.008, 0.008, cotes=6)
	# Clavier.
	m.boite("crt_creme", (0, 0.793, 0.22), (0.4, 0.026, 0.15), rot=(6, 0, 0))
	m.carte("clavier", (0, 0.807, 0.22), (0.18, 0, 0), (0, 0.007, 0.065), normale=(0, 0.99, 0.1))
	m.tube("noir_mat", (0, 0.8, 0.145), (0, 0.79, 0.05), 0.004, 0.004, cotes=4, bouts=False)
	return m.construire()


def rayonnage_bandes(longueur):
	"""Rayonnage de bandes magnétiques 'longueur' × 2,1 × 0,45 m (repère au sol, au centre ; avant
	vers +Z) : planches aux hauteurs du jeu, rangées de boîtiers, bobines à plat, boîtes d'archives."""
	m = Modele("RayonnageBandes%03d" % round(longueur * 100))
	rng = np.random.default_rng(631)
	L, p = longueur, 0.45
	n_m = int(L / 1.3)
	for k in range(n_m + 1):
		x = -L / 2 + 0.02 + k * (L - 0.04) / n_m
		for sz in (-1, 1):
			m.boite("anthracite", (x, 1.05, sz * (p / 2 - 0.02)), (0.04, 2.1, 0.04))
	for y in PLANCHES:
		m.boite("blanc_labo", (0, y, 0), (L, 0.03, p))
	for y in PLANCHES[:3]:
		base = y + 0.015
		x = -L / 2 + 0.06
		while x < L / 2 - 0.3:
			r = rng.random()
			if r < 0.55:
				lw = min(rng.uniform(0.6, 1.2), L / 2 - 0.06 - x)
				u0 = rng.uniform(0, 0.5)
				m.boite("anthracite", (x + lw / 2, base + 0.15, -0.02), (lw, 0.3, 0.33))
				m.carte("dos_bandes", (x + lw / 2, base + 0.15, 0.151), (lw / 2, 0, 0), (0, 0.15, 0), uv=((u0, 0), (u0 + lw / 1.2 * 0.5, 0), (u0 + lw / 1.2 * 0.5, 1), (u0, 1)), normale=(0, 0, 1))
				x += lw + 0.04
			elif r < 0.75:
				for k in range(int(rng.integers(2, 4))):
					m.tube("anthracite", (x + 0.15, base + k * 0.03, 0), (x + 0.15, base + k * 0.03 + 0.025, 0), 0.14, 0.14, cotes=16)
					m.tube("dos_bandes", (x + 0.15, base + k * 0.03 + 0.025, 0), (x + 0.15, base + k * 0.03 + 0.027, 0), 0.05, 0.05, cotes=10)
				x += 0.32
			elif r < 0.92:
				for k in range(int(rng.integers(1, 3))):
					m.boite("carton", (x + 0.17, base + 0.13, 0), (0.32, 0.26, 0.36), rot=(0, rng.uniform(-4, 4), 0))
					m.carte("etiquette_carton" if False else "papier", (x + 0.17, base + 0.15, 0.181), (0.08, 0, 0), (0, 0.04, 0), normale=(0, 0, 1))
					x += 0.35
			else:
				x += 0.25
	return m.construire()


def comptoir():
	"""Comptoir d'accueil 3,0 × 1,0 × 0,6 m (repère au sol, au centre ; visiteurs vers +Z) : caisson
	stratifié, bandeau en relief, plateau débordant à 1 m pile, plinthe noire."""
	m = Modele("ComptoirLabo")
	m.boite("blanc_labo", (0, 0.5, 0), (2.96, 0.96, 0.56))
	m.boite("noir_mat", (0, 0.04, 0.0), (2.9, 0.08, 0.5))
	m.boite("stratifie", (0, 0.985, 0.02), (3.04, 0.03, 0.66))
	m.boite("anthracite", (0, 0.62, 0.285), (2.96, 0.08, 0.02))
	for k in range(5):
		m.boite("blanc_labo", (-1.2 + k * 0.6, 0.35, 0.285), (0.56, 0.4, 0.012))
	return m.construire()


def telephone_bureau():
	"""Téléphone de bureau à touches 0,22 × 0,08 × 0,18 m (repère en bas, au centre)."""
	m = Modele("TelephoneBureau")
	m.boite("noir_mat", (0, 0.025, 0), (0.22, 0.05, 0.18))
	m.boite("noir_mat", (0, 0.05, 0.02), (0.2, 0.03, 0.12), rot=(-12, 0, 0))
	for i in range(12):
		m.boite("crt_creme", (-0.03 + (i % 3) * 0.03, 0.068 - (i // 3) * 0.004, 0.06 - (i // 3) * 0.022), (0.022, 0.006, 0.016), rot=(-12, 0, 0))
	m.boite("noir_mat", (0, 0.075, -0.05), (0.21, 0.04, 0.05))
	for s in (-1, 1):
		m.boite("noir_mat", (s * 0.085, 0.09, -0.05), (0.045, 0.04, 0.06))
	m.boite("voyant_rouge", (0.08, 0.051, 0.075), (0.012, 0.004, 0.008))
	return m.construire()


def pied_lampe():
	"""Pied de lampe de bureau (l'abat-jour lumineux est posé par le jeu, centré à 0,32 m)."""
	m = Modele("PiedLampe")
	m.prisme("anthracite", (0, 0, 0), 0.12, 0.1, 0.0, 0.03, cotes=14)
	m.tube("laiton", (0, 0.03, 0), (0, 0.22, 0), 0.012, 0.012, cotes=8)
	m.tube("laiton", (0, 0.22, 0), (0, 0.24, 0), 0.03, 0.02, cotes=8)
	return m.construire()


def armoire_etroite():
	"""Armoire métallique étroite 0,5 × 1,9 × 0,4 m (repère au sol, au centre ; porte vers +Z)."""
	m = Modele("ArmoireEtroite")
	m.boite("armoire_grise", (0, 0.95, 0), (0.5, 1.9, 0.4))
	m.boite("armoire_grise", (0, 0.97, 0.205), (0.46, 1.8, 0.012))
	for k in range(5):
		m.boite("plaque_noire", (0, 1.62 + k * 0.035, 0.212), (0.24, 0.012, 0.003))
	m.boite("chrome", (0.17, 1.0, 0.22), (0.02, 0.16, 0.02))
	m.boite("papier", (0, 1.35, 0.212), (0.14, 0.08, 0.002))
	return m.construire()


def table_labo():
	"""Table de laboratoire 1,2 (X) × 0,75 × 0,6 (Z) m (repère au sol, au centre) : plateau
	stratifié, piètement d'acier, barre basse ; une boîte et un classeur dessus."""
	m = Modele("TableLabo")
	m.boite("stratifie", (0, 0.735, 0), (1.2, 0.03, 0.6))
	for sx in (-1, 1):
		for sz in (-1, 1):
			m.boite("anthracite", (sx * 0.56, 0.36, sz * 0.26), (0.04, 0.72, 0.04))
		m.boite("anthracite", (sx * 0.56, 0.12, 0), (0.04, 0.04, 0.52))
	m.boite("anthracite", (0, 0.12, 0), (1.08, 0.03, 0.03))
	m.boite("anthracite", (0, 0.7, 0.26), (1.08, 0.04, 0.02))
	return m.construire()


def etabli():
	"""Établi d'atelier 2,4 × 0,9 × 0,7 m (repère au sol, au centre ; avant vers -Z) : plateau en
	bois épais, caisson à tiroirs, étagère basse, étau."""
	m = Modele("EtabliLabo")
	m.boite("bois_table", (0, 0.875, 0), (2.42, 0.05, 0.72))
	for sx in (-1, 1):
		m.boite("anthracite", (sx * 1.15, 0.42, 0), (0.06, 0.85, 0.66))
	m.boite("anthracite", (0, 0.15, 0), (2.3, 0.03, 0.62))
	m.boite("anthracite", (0.75, 0.5, 0), (0.7, 0.7, 0.64))
	for k in range(4):
		y = 0.24 + k * 0.16
		m.boite("blanc_labo", (0.75, y, -0.325), (0.66, 0.14, 0.012))
		m.boite("chrome", (0.75, y + 0.03, -0.335), (0.22, 0.015, 0.012))
	m.boite("carton", (-0.6, 0.29, 0), (0.5, 0.25, 0.4), rot=(0, 6, 0))
	# Étau au bout gauche.
	m.boite("anthracite", (-1.1, 0.95, -0.3), (0.16, 0.1, 0.12))
	m.tube("chrome", (-1.1, 0.95, -0.36), (-1.1, 0.95, -0.46), 0.01, 0.01, cotes=6)
	m.tube("chrome", (-1.16, 0.95, -0.46), (-1.04, 0.95, -0.46), 0.008, 0.008, cotes=6)
	return m.construire()


def batterie_recharge():
	"""Armoire de recharge 0,7 × 1,2 × 0,5 m (repère au sol, au centre ; façade vers -Z) : six
	logements avec voyants ambre fixes, grille d'aération, câble."""
	m = Modele("BatterieRecharge")
	m.boite("armoire_grise", (0, 0.6, 0), (0.7, 1.2, 0.5))
	for k in range(6):
		x = -0.18 + (k % 2) * 0.36
		y = 0.35 + (k // 2) * 0.25
		m.boite("plaque_noire", (x, y, -0.25), (0.28, 0.18, 0.012))
		m.boite("voyant_ambre", (x + 0.1, y + 0.06, -0.257), (0.02, 0.012, 0.004))
	for k in range(6):
		m.boite("plaque_noire", (0, 0.08 + k * 0.025, -0.252), (0.5, 0.01, 0.004))
	m.tube("noir_mat", (0.3, 1.2, 0.2), (0.3, 1.6, 0.24), 0.012, 0.012, cotes=5, bouts=False)
	return m.construire()


def desserte():
	"""Desserte métallique 1,4 (X) × 0,8 × 0,5 (Z) m (repère au sol, au centre ; portes vers +Z),
	dessus en stratifié."""
	m = Modele("Desserte")
	m.boite("armoire_grise", (0, 0.39, 0), (1.38, 0.78, 0.48))
	m.boite("stratifie", (0, 0.785, 0), (1.42, 0.03, 0.52))
	for k in range(3):
		m.boite("armoire_grise", (-0.46 + k * 0.46, 0.4, 0.245), (0.44, 0.66, 0.012))
		m.boite("chrome", (-0.46 + k * 0.46 + 0.16, 0.5, 0.257), (0.015, 0.1, 0.012))
	return m.construire()


def cage_mesure():
	"""Cage de mesure 1,0 × 2,2 × 1,0 m (repère au sol, au centre) : montants fins, plateau de sol,
	ceinture de capteurs, toit ; rien de transparent."""
	m = Modele("CageMesure")
	m.boite("anthracite", (0, 0.02, 0), (1.04, 0.04, 1.04))
	for sx in (-1, 1):
		for sz in (-1, 1):
			m.tube("chrome", (sx * 0.5, 0.04, sz * 0.5), (sx * 0.5, 2.2, sz * 0.5), 0.02, 0.02, cotes=6, bouts=False)
	for y in (1.1, 2.18):
		for s in (-1, 1):
			m.boite("anthracite", (0, y, s * 0.5), (1.04, 0.04, 0.04))
			m.boite("anthracite", (s * 0.5, y, 0), (0.04, 0.04, 1.04))
	for sx in (-1, 1):
		for sz in (-1, 1):
			m.boite("plaque_noire", (sx * 0.47, 1.4, sz * 0.47), (0.06, 0.1, 0.06))
			m.boite("voyant_vert", (sx * 0.47, 1.43, sz * 0.5 + sz * 0.001), (0.015, 0.015, 0.004))
	m.prisme("plaque_noire", (0, 0, 0), 0.12, 0.12, 0.04, 0.06, cotes=12)
	m.tube("noir_mat", (0.5, 2.2, 0.5), (0.5, 3.0, 0.5), 0.015, 0.015, cotes=5, bouts=False)
	return m.construire()


def conservateur():
	"""Conservateur P-51 (repère au sol, au centre) : socle anthracite de 0,9 m de rayon, colonne de
	0,45 m (les anneaux lumineux du jeu passent autour, à 0,62 m), panneaux de service, conduits
	vers le plafond."""
	m = Modele("Conservateur")
	m.prisme("anthracite", (0, 0, 0), 0.9, 0.86, 0.0, 0.26, cotes=24)
	m.prisme("plaque_noire", (0, 0, 0), 0.8, 0.8, 0.26, 0.3, cotes=24)
	m.prisme("anthracite", (0, 0, 0), 0.45, 0.45, 0.3, 2.6, cotes=16)
	for y in (0.6, 1.2, 1.8, 2.4):
		m.prisme("chrome", (0, 0, 0), 0.47, 0.47, y, y + 0.03, cotes=16)
	for k in range(4):
		a = k * math.pi / 2 + math.pi / 4
		c = (math.cos(a) * 0.45, 0, math.sin(a) * 0.45)
		m.boite("plaque_noire", (c[0], 1.5, c[2]), (0.06, 1.6, 0.06), rot=(0, -math.degrees(a), 0))
	m.prisme("anthracite", (0, 0, 0), 0.5, 0.3, 2.6, 2.8, cotes=16)
	for k in range(3):
		a = k * 2 * math.pi / 3
		m.tube("anthracite", (math.cos(a) * 0.2, 2.8, math.sin(a) * 0.2), (math.cos(a) * 0.25, 3.0, math.sin(a) * 0.25), 0.05, 0.05, cotes=8, bouts=False)
	m.boite("plaque_noire", (0, 0.16, 0.86), (0.4, 0.12, 0.02))
	return m.construire()


def bouteilles_gaz():
	"""Trois bouteilles de gaz dans leur râtelier mural (repère au sol, au centre ; mur côté -Z)."""
	m = Modele("BouteillesGaz")
	for i, mat in enumerate(("gaz_vert", "gaz_gris", "gaz_vert")):
		x = -0.25 + i * 0.25
		m.prisme(mat, (x, 0, 0.02), 0.11, 0.11, 0.02, 1.35, cotes=14)
		m.prisme(mat, (x, 0, 0.02), 0.11, 0.04, 1.35, 1.45, cotes=14)
		m.tube("laiton", (x, 1.45, 0.02), (x, 1.53, 0.02), 0.02, 0.02, cotes=6)
		m.tube("laiton", (x, 1.5, 0.02), (x + 0.06, 1.5, 0.02), 0.01, 0.01, cotes=5)
	for y in (0.6, 1.1):
		m.boite("anthracite", (0, y, 0.14), (0.8, 0.03, 0.02))
		m.boite("anthracite", (0, y, -0.1), (0.8, 0.06, 0.02))
	for s in (-1, 1):
		m.boite("anthracite", (s * 0.4, 0.85, 0.02), (0.02, 0.6, 0.26))
	return m.construire()


def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	preparer()
	sous_sol.pupitre()
	terminal()
	rayonnage_bandes(5.2)
	comptoir()
	telephone_bureau()
	pied_lampe()
	armoire_etroite()
	table_labo()
	etabli()
	batterie_recharge()
	desserte()
	cage_mesure()
	conservateur()
	bouteilles_gaz()
	cour.exporter(SORTIE)


if __name__ == "__main__":
	main()
