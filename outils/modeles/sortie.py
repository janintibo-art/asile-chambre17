# Fabrique les meubles de la sortie de service (chapitre 6, v61), un lieu « trop propre » :
# pupitres crème, terminaux, plantes artificielles, bancs et banquette, comptoirs, moniteurs de
# surveillance, bureau d'orientation, présentoir, projecteurs, casiers du vestiaire, table et
# chaise de la liaison.
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/sortie.py
# Résultat : modeles/sortie.glb. Outils, textures et matériaux communs : outils/modeles/cour.py,
# sous_sol.py et labo.py (coordonnées de Godot, en mètres, chaque modèle autour de son point de
# pose ; les collisions restent dans les scripts du jeu et ne changent pas).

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

SORTIE = os.path.normpath(os.path.join(ICI, "..", "..", "modeles", "sortie.glb"))


def tex_skai(nom, base, graine):
	"""Simili-cuir capitonné des banquettes."""
	n = 256
	yy, xx = np.mgrid[0:n, 0:n]
	val = 0.9 + (bruit(n, 8, graine) - 0.5) * 0.1
	pli = (np.abs(((xx + yy) % 64) - 32) < 1.5) | (np.abs(((xx - yy) % 64) - 32) < 1.5)
	val = np.where(pli, val * 0.82, val)
	return image(nom, teinte(base, val))


def preparer():
	labo.preparer()
	materiau("creme", None, (0.74, 0.71, 0.61), rugosite=0.55)
	materiau("skai_creme", tex_skai("skai_creme", (0.84, 0.79, 0.67), 701), rugosite=0.5)
	materiau("skai_blanc", tex_skai("skai_blanc", (0.93, 0.92, 0.88), 702), rugosite=0.45)
	materiau("chene_clair", cour.tex_bois("chene_clair", (0.62, 0.48, 0.32), 703, lames=False), rugosite=0.55)
	materiau("feuille_plastique", None, (0.3, 0.48, 0.26), rugosite=0.35)
	materiau("pot_blanc", None, (0.91, 0.9, 0.85), rugosite=0.3)
	materiau("tissu_bleu", cour.tex_pierre("tissu_bleu", (0.3, 0.34, 0.42), 704, 0.1), rugosite=1.0)
	materiau("casier_vert", cour.tex_metal("casier_vert", (0.52, 0.6, 0.55), 705, 0.08), rugosite=0.5, metallique=0.3)


def pupitre_creme():
	"""Pupitre de commande crème (mêmes cotes que celui du sous-sol)."""
	m = Modele("PupitreCreme")
	m.boite("creme", (0, 0.47, -0.01), (0.86, 0.86, 0.48))
	m.boite("plaque_noire", (0, 0.03, 0), (0.82, 0.06, 0.44))
	for s in (-1, 1):
		m.boite("creme", (s * 0.44, 0.5, 0.0), (0.03, 1.0, 0.52))
	m.boite("plaque_noire", (0, 0.96, 0.03), (0.86, 0.04, 0.55), rot=(20, 0, 0))
	m.boite("creme", (0, 0.955, 0.03), (0.9, 0.03, 0.57), rot=(20, 0, 0))
	m.boite("creme", (0, 0.45, 0.235), (0.7, 0.6, 0.012))
	m.tube("chrome", (0.28, 0.5, 0.24), (0.28, 0.5, 0.27), 0.015, 0.015, cotes=6)
	return m.construire()


def plante():
	"""Plante artificielle : pot blanc 0,36 × 0,45 m et longues feuilles figées."""
	m = Modele("PlanteArtificielle")
	m.prisme("pot_blanc", (0, 0, 0), 0.15, 0.18, 0.0, 0.45, cotes=14)
	m.prisme("terre", (0, 0, 0), 0.16, 0.16, 0.42, 0.43, cotes=14)
	rng = np.random.default_rng(711)
	for k in range(18):
		a = k * 2 * math.pi / 18 + rng.uniform(-0.2, 0.2)
		pente = rng.uniform(35, 75)
		l = rng.uniform(0.35, 0.6)
		d = (math.cos(a) * math.cos(math.radians(pente)), math.sin(math.radians(pente)), math.sin(a) * math.cos(math.radians(pente)))
		base = (math.cos(a) * 0.03, 0.44, math.sin(a) * 0.03)
		tip = (base[0] + d[0] * l, base[1] + d[1] * l - l * 0.15, base[2] + d[2] * l)
		mid = (base[0] + d[0] * l * 0.45, base[1] + d[1] * l * 0.45 + 0.02, base[2] + d[2] * l * 0.45)
		w = 0.075
		perp = (-math.sin(a) * w, 0, math.cos(a) * w)
		g = (mid[0] - perp[0], mid[1], mid[2] - perp[2])
		dr = (mid[0] + perp[0], mid[1], mid[2] + perp[2])
		uv = [(0.5, 0), (0, 0.5), (0.5, 1), (1, 0.5)]
		m.ajouter("feuille_plastique", [base, g, tip, dr], [(0, 1, 2, 3), (3, 2, 1, 0)], [uv, list(reversed(uv))])
	m.tube("feuille_plastique", (0, 0.42, 0), (0, 0.95, 0), 0.012, 0.008, cotes=5)
	return m.construire()


def banc(nom, longueur, mat):
	"""Banc rembourré de 'longueur' m le long de X, 0,45 × 0,4 m (repère au sol, au centre) :
	assise capitonnée, pieds chromés."""
	m = Modele(nom)
	m.boite(mat, (0, 0.38, 0), (longueur, 0.12, 0.4))
	m.boite("noir_mat", (0, 0.31, 0), (longueur - 0.06, 0.03, 0.34))
	for sx in (-1, 1):
		x = sx * (longueur / 2 - 0.12)
		m.tube("chrome", (x, 0.0, -0.14), (x, 0.31, -0.14), 0.014, 0.014, cotes=6)
		m.tube("chrome", (x, 0.0, 0.14), (x, 0.31, 0.14), 0.014, 0.014, cotes=6)
		m.tube("chrome", (x, 0.02, -0.15), (x, 0.02, 0.15), 0.012, 0.012, cotes=6)
	return m.construire()


def banc_vestiaire():
	"""Banc de vestiaire 2,0 m le long de X, 0,45 × 0,4 m : lattes de bois sur cadre vert."""
	m = Modele("BancVestiaire")
	for k in range(4):
		m.boite("chene_clair", (0, 0.43, -0.15 + k * 0.1), (2.0, 0.03, 0.08))
	for x in (-0.85, 0.0, 0.85):
		m.boite("casier_vert", (x, 0.2, 0), (0.05, 0.4, 0.36))
		m.boite("casier_vert", (x, 0.01, 0), (0.08, 0.02, 0.4))
	m.boite("casier_vert", (0, 0.1, 0), (1.8, 0.03, 0.03))
	return m.construire()


def comptoir_poste():
	"""Comptoir du poste de sécurité 2,6 × 1,0 × 0,6 m (repère au sol, au centre ; visiteurs vers
	+Z), plateau à 1 m pile, bandeau doré."""
	m = Modele("ComptoirPoste")
	m.boite("creme", (0, 0.5, 0), (2.56, 0.96, 0.56))
	m.boite("noir_mat", (0, 0.04, 0), (2.5, 0.08, 0.5))
	m.boite("chene_clair", (0, 0.985, 0.02), (2.64, 0.03, 0.66))
	m.boite("laiton", (0, 0.75, 0.285), (2.56, 0.03, 0.01))
	for k in range(4):
		m.boite("creme", (-0.96 + k * 0.64, 0.4, 0.285), (0.6, 0.6, 0.012))
	return m.construire()


def moniteur():
	"""Moniteur de surveillance mural 0,9 × 0,62 × 0,1 m (repère au centre ; écran vers +Z, façade à
	z = 0,05) : coque, cadre, potence ; l'image est posée par le jeu."""
	m = Modele("MoniteurMural")
	m.boite("noir_mat", (0, 0, 0.03), (0.9, 0.62, 0.04))
	m.boite("plaque_noire", (0, 0, -0.02), (0.78, 0.5, 0.08))
	m.boite("noir_mat", (0, 0, -0.07), (0.5, 0.32, 0.06))
	m.boite("metal_gris", (0, 0.36, -0.03), (0.3, 0.1, 0.02))
	m.boite("voyant_vert", (0.38, -0.27, 0.051), (0.012, 0.012, 0.003))
	return m.construire()


def bureau_direction():
	"""Bureau d'orientation 1,6 × 0,75 × 0,8 m (repère au sol, au centre ; visiteurs vers +Z) :
	plateau de chêne à 0,75 m, voile de fond, caisson à tiroirs côté ouest."""
	m = Modele("BureauDirection")
	m.boite("chene_clair", (0, 0.735, 0), (1.6, 0.03, 0.8))
	m.boite("chene_clair", (-0.55, 0.36, 0), (0.46, 0.72, 0.74))
	for k in range(3):
		m.boite("chene_clair", (-0.55, 0.15 + k * 0.22, -0.375), (0.42, 0.2, 0.012))
		m.boite("laiton", (-0.55, 0.2 + k * 0.22, -0.385), (0.12, 0.012, 0.012))
	m.boite("chene_clair", (0.78, 0.36, 0), (0.04, 0.72, 0.74))
	m.boite("chene_clair", (0.12, 0.45, 0.35), (1.3, 0.5, 0.02))
	return m.construire()


def presentoir():
	"""Présentoir à brochures 0,35 (X) × 1,4 × 0,5 (Z) m (repère au sol, au centre ; poches vers
	+Z, façade à z = 0,25 ; les brochures sont posées par le jeu)."""
	m = Modele("Presentoir")
	m.boite("creme", (0, 0.7, -0.05), (0.35, 1.4, 0.4))
	m.boite("noir_mat", (0, 0.02, 0), (0.33, 0.04, 0.48))
	for k in range(3):
		y = 0.45 + k * 0.33
		m.boite("verre_lanterne", (0, y, 0.2), (0.31, 0.14, 0.008), rot=(-10, 0, 0))
		m.boite("creme", (0, y - 0.07, 0.19), (0.33, 0.02, 0.1))
	m.boite("laiton", (0, 1.41, -0.05), (0.37, 0.02, 0.42))
	return m.construire()


def projecteur_diapo():
	"""Projecteur sur socle 0,6 × 1,1 × 0,6 m (repère au sol, au centre ; objectif vers -Z à 1,25 m) :
	socle à portes, appareil, objectif, ventilation. L'étiquette est posée par le jeu sur la face
	-Z du socle."""
	m = Modele("ProjecteurDiapo")
	m.boite("anthracite", (0, 0.55, 0), (0.6, 1.1, 0.6))
	m.boite("anthracite", (0, 0.5, -0.305), (0.52, 0.9, 0.012))
	m.boite("crt_creme", (0, 1.22, 0.05), (0.42, 0.22, 0.46))
	m.tube("noir_mat", (0, 1.25, -0.18), (0, 1.25, -0.35), 0.1, 0.09, cotes=14)
	m.tube("vitre_noire", (0, 1.25, -0.351), (0, 1.25, -0.355), 0.075, 0.075, cotes=14)
	for k in range(6):
		m.boite("noir_mat", (0.212, 1.17 + k * 0.022, 0.1), (0.004, 0.01, 0.26))
	m.prisme("noir_mat", (0, 0, 0.16), 0.13, 0.13, 1.33, 1.36, cotes=16)
	return m.construire()


def projecteur_scene():
	"""Projecteur de scène sur caisse de transport 1,0 × 1,2 × 0,7 m (repère au sol, au centre ;
	faisceau vers -Z, lentille centrée à y = 1,0, z = -0,45)."""
	m = Modele("ProjecteurScene")
	m.boite("noir_mat", (0, 0.32, 0), (1.0, 0.64, 0.7))
	for sx in (-1, 1):
		for sz in (-1, 1):
			m.boite("chrome", (sx * 0.49, 0.32, sz * 0.34), (0.03, 0.66, 0.03))
	m.boite("chrome", (0, 0.645, 0), (1.02, 0.02, 0.72))
	for sx in (-1, 1):
		m.boite("anthracite", (sx * 0.28, 0.85, 0), (0.04, 0.4, 0.06))
	m.tube("anthracite", (0, 1.0, 0.3), (0, 1.0, -0.3), 0.24, 0.2, cotes=16)
	m.tube("anthracite", (0, 1.0, -0.3), (0, 1.0, -0.45), 0.2, 0.2, cotes=16, bouts=False)
	m.tube("vitre_noire", (0, 1.0, -0.4), (0, 1.0, -0.41), 0.18, 0.18, cotes=16)
	m.tube("anthracite", (-0.28, 1.0, 0), (0.28, 1.0, 0), 0.03, 0.03, cotes=8)
	for k in range(4):
		m.boite("noir_mat", (0, 1.1 + k * 0.03, 0.15), (0.3, 0.012, 0.2))
	return m.construire()


def casiers():
	"""Rangée de cinq casiers de vestiaire 0,5 × 1,9 × 0,5 m au pas de 0,55 m le long de X
	(repère au sol, au centre de la rangée ; portes vers +Z) : fentes d'aération, poignées,
	plaques numérotées, socle."""
	m = Modele("Casiers")
	for k in range(5):
		x = (k - 2) * 0.55
		m.boite("casier_vert", (x, 0.97, 0), (0.5, 1.86, 0.5))
		m.boite("noir_mat", (x, 0.04, 0), (0.48, 0.08, 0.48))
		m.boite("casier_vert", (x, 1.0, 0.255), (0.46, 1.72, 0.012))
		for f in range(4):
			m.boite("plaque_noire", (x, 1.56 + f * 0.03, 0.262), (0.3, 0.01, 0.003))
		m.boite("chrome", (x + 0.17, 1.0, 0.27), (0.02, 0.12, 0.02))
		m.boite("papier", (x, 1.82, 0.262), (0.12, 0.05, 0.002))
	for x in (-1.375, -0.825, -0.275, 0.275, 0.825, 1.375):
		m.boite("plaque_noire", (x, 0.97, 0.252), (0.015, 1.86, 0.012))
	m.boite("casier_vert", (0, 1.92, 0), (2.77, 0.04, 0.52))
	return m.construire()


def comptoir_vestiaire():
	"""Petit comptoir 0,9 × 0,9 × 0,5 m (repère au sol, au centre ; avant vers +Z), dessus à
	0,9 m pile."""
	m = Modele("ComptoirVestiaire")
	m.boite("creme", (0, 0.44, 0), (0.88, 0.86, 0.48))
	m.boite("chene_clair", (0, 0.885, 0), (0.92, 0.03, 0.52))
	m.boite("noir_mat", (0, 0.03, 0), (0.84, 0.06, 0.44))
	m.boite("creme", (0, 0.45, 0.245), (0.8, 0.6, 0.012))
	return m.construire()


def table_liaison():
	"""Table de la liaison 1,4 × 0,75 × 0,7 m (repère au sol, au centre) : plateau de chêne à 0,75 m,
	ceinture, pieds fuselés."""
	m = Modele("TableLiaison")
	m.boite("chene_clair", (0, 0.735, 0), (1.4, 0.03, 0.7))
	m.boite("chene_clair", (0, 0.67, 0.31), (1.24, 0.1, 0.02))
	m.boite("chene_clair", (0, 0.67, -0.31), (1.24, 0.1, 0.02))
	for sx in (-1, 1):
		m.boite("chene_clair", (sx * 0.63, 0.67, 0), (0.02, 0.1, 0.6))
		for sz in (-1, 1):
			m.prisme("chene_clair", (sx * 0.63, 0, sz * 0.29), 0.018, 0.028, 0.0, 0.72, cotes=8)
	return m.construire()


def chaise_tissu():
	"""Chaise rembourrée (repère au sol, au centre ; dossier côté +Z) : assise à 0,45 m."""
	m = Modele("ChaiseTissu")
	m.boite("tissu_bleu", (0, 0.42, 0), (0.44, 0.07, 0.44))
	m.boite("tissu_bleu", (0, 0.72, 0.2), (0.42, 0.42, 0.06), rot=(-6, 0, 0))
	for sx in (-1, 1):
		for sz in (-1, 1):
			m.tube("chrome", (sx * 0.19, 0, sz * 0.19), (sx * 0.19, 0.39, sz * 0.19), 0.012, 0.012, cotes=6)
		m.tube("chrome", (sx * 0.19, 0.39, 0.19), (sx * 0.19, 0.7, 0.23), 0.012, 0.012, cotes=6)
	return m.construire()


def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	preparer()
	pupitre_creme()
	labo.terminal()
	plante()
	banc("BancGalerie", 1.6, "skai_creme")
	banc("BanquetteHall", 1.6, "skai_blanc")
	banc_vestiaire()
	comptoir_poste()
	moniteur()
	bureau_direction()
	presentoir()
	projecteur_diapo()
	projecteur_scene()
	casiers()
	comptoir_vestiaire()
	table_liaison()
	chaise_tissu()
	cour.exporter(SORTIE)


if __name__ == "__main__":
	main()
