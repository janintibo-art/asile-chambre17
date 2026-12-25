# Fabrique le mobilier du centre de contrôle (chapitre 9, v73) : pupitres de régie, armoires à relais,
# cabines de voix, chambre noire, calendrier, mur d'écrans, émetteur et pylône.
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/controle.py
# Résultat : modeles/controle.glb. Outils et matériaux communs : outils/modeles/cour.py, labo.py et
# pavillon.py (coordonnées de Godot, en mètres). Chaque meuble tient dans la boîte solide que lui
# donne scripts/controle.gd (MEUBLES) : repère au sol, au centre, façade vers +Z.

import math
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)

import bpy  # noqa: E402
import numpy as np  # noqa: E402

import cour  # noqa: E402
import pavillon  # noqa: E402
from cour import Modele, materiau  # noqa: E402
from pavillon import rond, pieds  # noqa: E402

SORTIE = os.path.normpath(os.path.join(ICI, "..", "..", "modeles", "controle.glb"))


def preparer():
	pavillon.preparer()
	materiau("ct_petrole", cour.tex_metal("ct_petrole", (0.16, 0.27, 0.3), 901, 0.06), rugosite=0.5, metallique=0.2)
	materiau("ct_creme", cour.tex_metal("ct_creme", (0.78, 0.74, 0.63), 902, 0.06), rugosite=0.5, metallique=0.1)
	materiau("ct_relais", cour.tex_metal("ct_relais", (0.36, 0.42, 0.36), 903, 0.3), rugosite=0.55, metallique=0.4)
	materiau("ct_nuit", cour.tex_metal("ct_nuit", (0.13, 0.17, 0.27), 904, 0.05), rugosite=0.4, metallique=0.4)
	materiau("ct_feutre", pavillon.tex_tissu("ct_feutre", (0.42, 0.14, 0.13), 905), rugosite=1.0)
	materiau("ct_moutarde", pavillon.tex_tissu("ct_moutarde", (0.72, 0.5, 0.17), 906), rugosite=1.0)
	materiau("ct_vert", pavillon.tex_tissu("ct_vert", (0.13, 0.3, 0.22), 907), rugosite=1.0)
	materiau("ct_beton", cour.tex_pierre("ct_beton", (0.74, 0.73, 0.7), 908, 0.25), rugosite=0.95)
	materiau("ct_photo", None, (0.62, 0.6, 0.55), rugosite=0.35)
	materiau("ct_photo_sombre", None, (0.12, 0.11, 0.11), rugosite=0.35)
	materiau("ct_bain", None, (0.12, 0.05, 0.04), rugosite=0.05)
	materiau("ct_ambre", None, (0.9, 0.55, 0.12), rugosite=0.3, emission=(1.0, 0.55, 0.1), force=1.6)
	materiau("ct_rouge", None, (0.8, 0.1, 0.06), rugosite=0.3, emission=(1.0, 0.1, 0.05), force=1.6)
	materiau("ct_vif", None, (0.2, 0.8, 0.35), rugosite=0.3, emission=(0.2, 1.0, 0.4), force=1.2)
	materiau("ct_dalle", None, (0.95, 0.97, 1.0), rugosite=0.3, emission=(0.92, 0.96, 1.0), force=1.5)
	materiau("ct_ecran", None, (0.1, 0.2, 0.3), rugosite=0.12, emission=(0.12, 0.34, 0.6), force=0.9)
	materiau("ct_trace", None, (0.6, 0.85, 1.0), rugosite=0.3, emission=(0.5, 0.85, 1.0), force=1.4)


def voyants(m, x0, y, z, n, pas, rng, r=0.012):
	for i in range(n):
		mat = ("ct_ambre", "ct_vif", "ct_rouge", "noir_mat")[int(rng.choice(4, p=(0.35, 0.3, 0.1, 0.25)))]
		m.boite(mat, (x0 + i * pas, y, z), (r * 2, r * 2, 0.008))


def bobine(m, c, r, axe="z", ruban=0.7):
	"""Bobine de bande : joue métallique, ruban brun et moyeu. L'axe est z (murale) ou y (à plat)."""
	d = (0, 0, 1) if axe == "z" else (0, 1, 0)
	def p(k):
		return tuple(c[i] + d[i] * k for i in range(3))
	m.tube("pv_bois_fonce", p(0), p(0.014), r * ruban, r * ruban, cotes=20)
	m.tube("chrome", p(0), p(0.004), r, r, cotes=20)
	m.tube("ct_creme", p(0.012), p(0.022), r * 0.28, r * 0.28, cotes=12)
	for k in range(3):
		a = 2 * math.pi * k / 3
		u = (math.cos(a), math.sin(a), 0) if axe == "z" else (math.cos(a), 0, math.sin(a))
		m.tube("chrome", p(0.018), tuple(p(0.018)[i] + u[i] * r * 0.95 for i in range(3)), 0.01, 0.01, cotes=5)


# --- Salle des postes --------------------------------------------------------------------

def plan_postes():
	m = Modele("CtPlanPostes")
	m.boite("pv_bois_fonce", (0, 0.95, -0.02), (3.0, 1.9, 0.08))
	m.boite("ct_petrole", (0, 1.05, 0.022), (2.86, 1.5, 0.01))
	rng = np.random.default_rng(911)
	for j in range(6):
		y = 1.68 - j * 0.24
		m.boite("papier", (-1.18, y, 0.029), (0.4, 0.12, 0.004))
		m.boite("noir_mat", (-1.2, y, 0.032), (0.26, 0.012, 0.002))
		m.boite("laiton", (0.25, y - 0.07, 0.032), (2.3, 0.012, 0.01))
		for i in range(8):
			if rng.random() < 0.72:
				mat = ("pv_ocre", "ct_creme", "pv_rouge", "pv_bleu")[int(rng.integers(4))]
				m.tube(mat, (-0.78 + i * 0.29, y, 0.027), (-0.78 + i * 0.29, y, 0.046), 0.05, 0.05, cotes=14)
	m.boite("pv_bois", (0, 0.2, 0.02), (2.9, 0.06, 0.08))
	return m.construire()


def pupitre():
	"""Pupitre de régie 2,4 × 1,15 × 0,9 m : tablette, plan incliné à curseurs, trois écrans."""
	m = Modele("CtPupitre")
	rng = np.random.default_rng(912)
	for x in (-1.16, 0, 1.16):
		m.boite("pv_bois_fonce", (x, 0.38, -0.02), (0.06, 0.76, 0.8))
	m.boite("ct_petrole", (0, 0.4, -0.38), (2.3, 0.72, 0.03))
	m.boite("pv_bois", (0, 0.755, 0.25), (2.4, 0.035, 0.4))
	m.boite("ct_petrole", (0, 0.84, -0.12), (2.34, 0.03, 0.42), rot=(22, 0, 0))
	m.boite("ct_petrole", (0, 0.86, -0.36), (2.34, 0.2, 0.14))
	for i in range(24):
		x = -1.08 + i * 0.094
		dy = float(rng.uniform(-0.05, 0.05))
		m.boite("noir_mat", (x, 0.846 - 0.012, -0.06), (0.008, 0.012, 0.2), rot=(22, 0, 0))
		m.boite("ct_creme", (x, 0.858 - dy * 0.38, -0.06 + dy), (0.032, 0.02, 0.022), rot=(22, 0, 0))
		m.tube("chrome", (x, 0.91, -0.22), (x, 0.935, -0.212), 0.013, 0.011, cotes=8)
	for x in (-0.76, 0, 0.76):
		m.boite("ct_creme", (x, 1.02, -0.32), (0.5, 0.26, 0.2))
		m.boite("noir_mat", (x, 1.02, -0.218), (0.4, 0.2, 0.006))
		m.boite("ct_ecran", (x, 1.02, -0.213), (0.37, 0.17, 0.004))
		for k in range(5):
			m.boite("ct_trace", (x - 0.14 + k * 0.07, 1.02 + float(rng.uniform(-0.04, 0.04)), -0.2105), (0.055, 0.006, 0.002))
	voyants(m, -0.44, 0.93, -0.288, 4, 0.05, rng)
	voyants(m, 0.3, 0.93, -0.288, 4, 0.05, rng)
	return m.construire()


def fauteuil():
	m = Modele("CtFauteuil")
	for k in range(5):
		a = 2 * math.pi * k / 5 + 0.3
		m.tube("chrome", (0, 0.09, 0), (math.cos(a) * 0.29, 0.045, math.sin(a) * 0.29), 0.016, 0.012, cotes=6)
		m.boite("caoutchouc", (math.cos(a) * 0.29, 0.025, math.sin(a) * 0.29), (0.04, 0.05, 0.04))
	m.tube("chrome", (0, 0.08, 0), (0, 0.42, 0), 0.025, 0.025, cotes=10)
	rond(m, "ct_moutarde", (0, 0.47, 0.02), (0.54, 0.1, 0.5), 0.1, 0.035)
	m.boite("ct_moutarde", (0, 0.78, -0.24), (0.5, 0.42, 0.07), rot=(-8, 0, 0))
	for s in (-1, 1):
		m.boite("noir_mat", (s * 0.29, 0.66, 0.02), (0.05, 0.03, 0.32))
		m.tube("chrome", (s * 0.29, 0.66, -0.06), (s * 0.24, 0.46, 0.0), 0.011, 0.011, cotes=6)
	return m.construire()


def casier_jetons():
	m = Modele("CtCasierJetons")
	m.boite("pv_bois_fonce", (0, 0.8, -0.02), (2.4, 1.6, 0.44))
	for j in range(6):
		for i in range(10):
			x, y = -1.06 + i * 0.2355, 0.24 + j * 0.235
			m.boite("pv_bois", (x, y, 0.205), (0.215, 0.215, 0.014))
			m.boite("papier", (x, y + 0.05, 0.213), (0.1, 0.04, 0.004))
			m.tube("laiton", (x, y - 0.04, 0.21), (x, y - 0.04, 0.232), 0.014, 0.014, cotes=8)
	return m.construire()


# --- Salle des relais ----------------------------------------------------------------------

def armoire_relais():
	m = Modele("CtArmoireRelais")
	rng = np.random.default_rng(921)
	m.boite("ct_relais", (0, 1.0, -0.28), (1.2, 2.0, 0.03))
	for s in (-1, 1):
		m.boite("ct_relais", (s * 0.58, 1.0, 0), (0.04, 2.0, 0.58))
	m.boite("ct_relais", (0, 1.97, 0), (1.2, 0.06, 0.58))
	m.boite("ct_relais", (0, 0.06, 0), (1.2, 0.12, 0.58))
	for j in range(7):
		y = 0.32 + j * 0.235
		m.boite("noir_mat", (0, y - 0.085, 0.1), (1.12, 0.02, 0.24))
		for i in range(11):
			x = -0.5 + i * 0.1
			m.boite("ct_creme" if (i + j) % 4 else "cuivre", (x, y, 0.1), (0.07, 0.14, 0.18))
			m.boite("cuivre", (x, y + 0.02, 0.193), (0.03, 0.05, 0.008))
		voyants(m, -0.5, y + 0.095, 0.2, 11, 0.1, rng, 0.008)
	for i in range(7):
		x = -0.42 + i * 0.14
		m.tube(("pv_rouge", "pv_bleu", "pv_ocre", "noir_mat")[i % 4], (x, 0.12, 0.24), (x + 0.05, 1.9, 0.24), 0.009, 0.009, cotes=5, bouts=False)
	return m.construire()


def table_brassage():
	"""Table de brassage 2,0 × 1,2 × 0,9 m : un tableau de prises et ses cordons."""
	m = Modele("CtTableBrassage")
	rng = np.random.default_rng(922)
	m.boite("ct_relais", (0, 0.4, -0.1), (1.96, 0.8, 0.62))
	m.boite("pv_bois_fonce", (0, 0.815, 0), (2.0, 0.035, 0.9))
	m.boite("ct_relais", (0, 1.0, -0.28), (1.9, 0.36, 0.12))
	for j in range(4):
		for i in range(22):
			m.tube("laiton" if j % 2 else "chrome", (-0.87 + i * 0.083, 0.88 + j * 0.08, -0.221), (-0.87 + i * 0.083, 0.88 + j * 0.08, -0.21), 0.016, 0.016, cotes=8)
	coul = ("pv_rouge", "pv_bleu", "pv_ocre", "ct_creme")
	for k in range(9):
		x0, x1 = (-0.87 + int(rng.integers(22)) * 0.083 for _ in range(2))
		y0 = 0.88 + int(rng.integers(4)) * 0.08
		p = [(x0, y0, -0.21), (x0, y0 - 0.02, -0.13), ((x0 + x1) / 2, 0.845, 0.02 + k * 0.02), (x1, 0.93, -0.13), (x1, 0.96, -0.21)]
		for a, b in zip(p, p[1:]):
			m.tube(coul[k % 4], a, b, 0.008, 0.008, cotes=5, bouts=False)
	return m.construire()


def touret():
	m = Modele("CtTouret")
	for s in (-1, 1):
		m.tube("planche", (s * 0.36, 0.44, 0), (s * 0.41, 0.44, 0), 0.44, 0.44, cotes=22)
		m.tube("fonte", (s * 0.41, 0.44, 0), (s * 0.425, 0.44, 0), 0.08, 0.08, cotes=10)
	for k in range(9):
		x = -0.32 + k * 0.08
		m.tube("caoutchouc", (x - 0.038, 0.44, 0), (x + 0.038, 0.44, 0), 0.33, 0.33, cotes=18)
	return m.construire()


# --- Cabines de voix ----------------------------------------------------------------------

def cabine():
	"""Cabine 1,9 × 2,2 × 1,9 m, fermée : bois, large vitre, feutre, micro et lampe rouge."""
	m = Modele("CtCabine")
	b = "pv_bois_fonce"
	m.boite(b, (0, 0.05, 0), (1.9, 0.1, 1.86))
	m.boite(b, (0, 2.14, 0), (1.9, 0.12, 1.86))
	m.boite("ct_feutre", (0, 1.1, -0.9), (1.86, 2.0, 0.06))
	for s in (-1, 1):
		m.boite("ct_feutre", (s * 0.91, 1.1, 0), (0.06, 2.0, 1.8))
		m.boite(b, (s * 0.9, 1.1, 0.88), (0.1, 2.0, 0.1))
	# Façade : une porte vitrée à gauche, une grande vitre à droite.
	m.boite(b, (0.28, 0.5, 0.88), (1.16, 0.84, 0.08))
	m.boite(b, (0.28, 1.95, 0.88), (1.16, 0.26, 0.08))
	m.boite(b, (-0.32, 1.1, 0.88), (0.06, 2.0, 0.09))
	m.boite(b, (-0.6, 0.55, 0.88), (0.5, 0.9, 0.05))
	m.boite(b, (-0.6, 2.0, 0.88), (0.5, 0.16, 0.05))
	for s in (-0.83, -0.37):
		m.boite(b, (s, 1.4, 0.88), (0.05, 1.1, 0.05))
	m.boite("laiton", (-0.4, 1.02, 0.915), (0.025, 0.14, 0.025))
	# Dedans : tablette, micro suspendu, casque, abat-jour.
	m.boite("pv_bois", (0.28, 0.95, 0.55), (1.1, 0.04, 0.5))
	m.tube("chrome", (0.3, 2.08, 0.4), (0.3, 1.55, 0.5), 0.01, 0.01, cotes=6)
	m.tube("noir_mat", (0.3, 1.56, 0.5), (0.3, 1.4, 0.52), 0.04, 0.035, cotes=12)
	m.boite("papier", (0.12, 0.975, 0.58), (0.21, 0.006, 0.28))
	m.boite("noir_mat", (0.66, 0.99, 0.55), (0.18, 0.05, 0.14))
	m.boite("ct_dalle", (0.28, 2.07, -0.1), (0.5, 0.02, 0.2))
	# « À l'antenne » : la lampe rouge au-dessus de la porte.
	m.boite("noir_mat", (-0.6, 2.0, 0.915), (0.36, 0.13, 0.03))
	m.boite("ct_rouge", (-0.6, 2.0, 0.933), (0.32, 0.09, 0.008))
	return m.construire()


def table_montage():
	"""Table de montage 2,2 × 1,0 × 0,9 m : deux magnétophones à bande."""
	m = Modele("CtTableMontage")
	rng = np.random.default_rng(931)
	m.boite("pv_bois_fonce", (0, 0.765, 0), (2.2, 0.04, 0.9))
	for s in (-1, 1):
		m.boite("pv_bois_fonce", (s * 0.98, 0.375, 0), (0.05, 0.75, 0.8))
	m.boite("pv_bois_fonce", (0, 0.6, -0.36), (1.92, 0.24, 0.03))
	for s in (-1, 1):
		c = s * 0.54
		m.boite("ct_creme", (c, 0.84, -0.03), (0.92, 0.11, 0.66))
		m.boite("noir_mat", (c, 0.898, -0.03), (0.88, 0.006, 0.62))
		for k in (-1, 1):
			bobine(m, (c + k * 0.22, 0.902, -0.1), 0.19, "y", 0.8 if k < 0 else 0.5)
		m.boite("chrome", (c, 0.915, 0.17), (0.18, 0.03, 0.07))
		voyants(m, c - 0.3, 0.86, 0.303, 7, 0.1, rng, 0.012)
	return m.construire()


def etagere_bandes():
	m = Modele("CtEtagereBandes")
	rng = np.random.default_rng(932)
	for x in (-0.985, 0, 0.985):
		m.boite("pv_bois_fonce", (x, 0.9, 0), (0.03, 1.8, 0.43))
	for j in range(5):
		m.boite("pv_bois_fonce", (0, 0.05 + j * 0.433, 0), (1.96, 0.03, 0.43))
	m.boite("pv_bois_fonce", (0, 0.9, -0.21), (1.96, 1.74, 0.01))
	coul = ("pv_rouge", "pv_ocre", "ct_creme", "pv_bleu", "noir_mat")
	for j in range(4):
		for bloc in (-0.95, 0.04):
			x = bloc
			while x < bloc + 0.84:
				if rng.random() < 0.9:
					m.boite(coul[int(rng.integers(5))], (x + 0.02, 0.215 + j * 0.433, 0.03), (0.036, 0.29, 0.3))
					m.boite("papier", (x + 0.02, 0.25 + j * 0.433, 0.181), (0.024, 0.1, 0.003))
				x += 0.042
	return m.construire()


# --- Repos ------------------------------------------------------------------------------

def machine_cafe():
	m = Modele("CtMachineCafe")
	rond(m, "pv_ocre", (0, 0.85, -0.02), (0.7, 1.7, 0.62), 0.06, 0.02)
	m.boite("ct_creme", (0, 1.38, 0.295), (0.58, 0.42, 0.02))
	m.boite("ct_ambre", (0, 1.5, 0.307), (0.5, 0.12, 0.006))
	for k in range(6):
		m.boite("pv_bois_fonce" if k % 2 else "pv_rouge", (-0.2 + (k % 3) * 0.2, 1.36 - (k // 3) * 0.09, 0.309), (0.15, 0.05, 0.012))
	m.boite("noir_mat", (0, 0.86, 0.293), (0.4, 0.42, 0.01))
	m.boite("chrome", (0, 0.68, 0.31), (0.36, 0.02, 0.08))
	m.prisme("papier", (0.03, 0, 0.32), 0.026, 0.033, 0.69, 0.78, cotes=12)
	m.boite("chrome", (0.25, 1.12, 0.3), (0.05, 0.08, 0.012))
	return m.construire()


def vestiaire():
	m = Modele("CtVestiaire")
	m.boite("pv_bois", (0, 1.05, -0.19), (1.6, 1.7, 0.05))
	m.boite("pv_bois", (0, 1.87, -0.02), (1.6, 0.04, 0.4))
	m.boite("pv_bois_fonce", (0, 0.4, 0), (1.6, 0.05, 0.42))
	for s in (-1, 1):
		m.boite("pv_bois_fonce", (s * 0.77, 0.2, 0), (0.05, 0.4, 0.4))
	for i in range(5):
		x = -0.6 + i * 0.3
		m.tube("laiton", (x, 1.62, -0.165), (x, 1.64, -0.07), 0.012, 0.012, cotes=6)
	# Quatre blouses et un crochet vide.
	for i, mat in ((0, "papier"), (1, "ct_creme"), (2, "papier"), (4, "ct_moutarde")):
		x = -0.6 + i * 0.3
		m.boite(mat, (x, 1.18, -0.06), (0.23, 0.84, 0.09), rot=(2, 0, 0))
		m.boite(mat, (x, 1.52, -0.07), (0.27, 0.16, 0.11))
	return m.construire()


# --- Chambre noire -------------------------------------------------------------------------

def table_lumineuse():
	m = Modele("CtTableLumineuse")
	m.boite("noir_mat", (0, 0.08, 0), (1.8, 0.16, 0.8))
	m.boite("pv_metal", (0, 0.48, 0), (1.94, 0.64, 0.94))
	m.boite("noir_mat", (0, 0.815, 0), (2.0, 0.05, 1.0))
	m.boite("ct_dalle", (0, 0.838, 0), (1.8, 0.012, 0.8))
	rng = np.random.default_rng(941)
	for i in range(5):
		x = -0.7 + i * 0.34
		m.boite("ct_photo_sombre", (x, 0.846, float(rng.uniform(-0.15, 0.15))), (0.24, 0.003, 0.18), rot=(0, float(rng.uniform(-14, 14)), 0))
	m.tube("noir_mat", (0.55, 0.845, 0.25), (0.55, 0.848, 0.25), 0.05, 0.05, cotes=14)
	return m.construire()


def bacs():
	m = Modele("CtBacs")
	m.boite("pv_metal", (0, 0.4, 0), (2.36, 0.78, 0.74))
	m.boite("ct_creme", (0, 0.8, 0), (2.4, 0.04, 0.8))
	for i, mat in enumerate(("ct_creme", "pv_rouge", "pv_bleu")):
		x = -0.72 + i * 0.72
		m.boite("ct_bain", (x, 0.845, 0.04), (0.54, 0.03, 0.44))
		for s in (-1, 1):
			m.boite(mat, (x + s * 0.28, 0.855, 0.04), (0.02, 0.075, 0.48))
			m.boite(mat, (x, 0.855, 0.04 + s * 0.23), (0.58, 0.075, 0.02))
		m.boite("ct_photo", (x + 0.05, 0.8625, 0.03), (0.24, 0.002, 0.18), rot=(0, 12 * (i - 1), 0))
	return m.construire()


def negatifs():
	m = Modele("CtNegatifs")
	m.boite("pv_metal", (0, 0.75, -0.02), (2.4, 1.5, 0.44))
	for j in range(9):
		for i in range(6):
			x, y = -1.0 + i * 0.4, 0.16 + j * 0.155
			m.boite("noir_mat", (x, y, 0.206), (0.38, 0.138, 0.014))
			m.boite("papier", (x - 0.06, y + 0.01, 0.214), (0.13, 0.04, 0.003))
			m.boite("chrome", (x + 0.1, y + 0.01, 0.219), (0.07, 0.014, 0.014))
	return m.construire()


def sechoir():
	"""Séchoir 2,2 × 1,9 × 0,45 m : trois fils et des photos pincées ; il en manque une."""
	m = Modele("CtSechoir")
	rng = np.random.default_rng(942)
	for s in (-1, 1):
		m.boite("pv_metal", (s * 1.08, 0.95, 0), (0.035, 1.9, 0.035))
		m.boite("pv_metal", (s * 1.08, 0.02, 0), (0.035, 0.04, 0.44))
	m.boite("pv_metal", (0, 1.885, 0), (2.16, 0.03, 0.03))
	for j, y in enumerate((1.78, 1.22, 0.66)):
		m.tube("chrome", (-1.07, y, 0), (1.07, y, 0), 0.004, 0.004, cotes=4, bouts=False)
		for i in range(7):
			if (i, j) == (4, 1):
				continue
			x = -0.88 + i * 0.29
			h = 0.3 if rng.random() < 0.6 else 0.36
			m.boite("papier", (x, y - h / 2, 0), (0.23, h, 0.004), rot=(float(rng.uniform(-5, 5)), 0, 0))
			for s in (-1, 1):
				m.boite("ct_photo" if rng.random() < 0.4 else "ct_photo_sombre", (x, y - h / 2, s * 0.006), (0.19, h - 0.06, 0.004))
			m.boite("pv_bois", (x, y, 0), (0.014, 0.05, 0.02))
	return m.construire()


# --- Incidents --------------------------------------------------------------------------

def calendrier():
	m = Modele("CtCalendrier")
	rng = np.random.default_rng(951)
	m.boite("pv_metal", (0, 0.95, -0.02), (3.2, 1.9, 0.08))
	m.boite("papier", (0, 0.98, 0.022), (3.08, 1.7, 0.006))
	for i in range(13):
		m.boite("noir_mat", (-1.5 + i * 0.25, 0.93, 0.0265), (0.006, 1.5, 0.002))
	for j in range(8):
		m.boite("noir_mat", (0, 0.18 + j * 0.2143, 0.0265), (3.0, 0.006, 0.002))
	for j in range(7):
		for i in range(12):
			r = rng.random()
			if r < 0.45:
				mat = "pv_rouge" if r < 0.1 else ("pv_bleu" if r < 0.25 else "pv_ocre")
				m.boite(mat, (-1.375 + i * 0.25, 0.28 + j * 0.2143, 0.0275), (0.17, 0.1, 0.004), rot=(0, 0, float(rng.uniform(-4, 4))))
	m.boite("pv_vert", (0, 1.76, 0.0275), (3.0, 0.09, 0.004))
	return m.construire()


def table_tri():
	m = Modele("CtTableTri")
	rng = np.random.default_rng(952)
	m.boite("stratifie", (0, 0.745, 0), (2.2, 0.035, 1.1))
	pieds(m, "pv_metal", 1.0, 0.45, 0.73, 0.025, 0.018)
	m.boite("pv_metal", (0, 0.2, 0), (1.9, 0.02, 0.8))
	for i in range(3):
		for j in range(2):
			x, z = -0.7 + i * 0.7, -0.24 + j * 0.46
			m.boite(("pv_rouge", "pv_bleu", "pv_ocre")[i], (x, 0.767, z), (0.36, 0.01, 0.27))
			for k in range(int(rng.integers(1, 4))):
				m.boite("papier", (x, 0.776 + k * 0.007, z), (0.3, 0.005, 0.21), rot=(0, float(rng.uniform(-12, 12)), 0))
	for i in range(3):
		m.boite("carton", (-0.6 + i * 0.6, 0.35, 0), (0.42, 0.28, 0.36))
	return m.construire()


# --- Décision ----------------------------------------------------------------------------

def grande_table():
	m = Modele("CtGrandeTable")
	rond(m, "pv_bois_fonce", (0, 0.735, 0), (3.6, 0.045, 1.4), 0.6, 0.01, pas=8)
	rond(m, "ct_vert", (0, 0.7585, 0), (3.2, 0.003, 1.0), 0.45, pas=8)
	for s in (-1, 1):
		rond(m, "pv_bois_fonce", (s * 1.05, 0.36, 0), (0.24, 0.7, 0.7), 0.1)
		m.boite("laiton", (s * 1.05, 0.03, 0), (0.3, 0.05, 0.76))
	return m.construire()


def objets_table():
	"""Ce qui est posé sur la grande table : trois dossiers, une carafe, un cendrier (non solide)."""
	m = Modele("CtDossiersTable")
	for i, mat in enumerate(("pv_rouge", "pv_bleu", "pv_ocre")):
		x = -0.9 + i * 0.9
		m.boite(mat, (x, 0.012, 0.2), (0.34, 0.024, 0.25), rot=(0, (i - 1) * 5, 0))
		m.boite("papier", (x, 0.026, 0.2), (0.16, 0.003, 0.06), rot=(0, (i - 1) * 5, 0))
	m.prisme("pv_verre", (0.45, 0, -0.2), 0.05, 0.035, 0.0, 0.2, cotes=14)
	m.prisme("laiton", (-0.45, 0, -0.22), 0.07, 0.08, 0.0, 0.03, cotes=14)
	return m.construire()


def mur_ecrans():
	m = Modele("CtMurEcrans")
	rng = np.random.default_rng(961)
	m.boite("pv_bois_fonce", (0, 0.9, -0.05), (3.0, 1.8, 0.2))
	for i in range(4):
		for j in range(3):
			x, y = -1.08 + i * 0.72, 0.42 + j * 0.52
			m.boite("noir_mat", (x, y, 0.06), (0.66, 0.46, 0.04))
			if (i, j) == (2, 1):
				m.boite("pv_verre", (x, y, 0.083), (0.58, 0.38, 0.008))
				continue
			m.boite("ct_ecran", (x, y, 0.083), (0.58, 0.38, 0.008))
			for k in range(3):
				l = float(rng.uniform(0.15, 0.46))
				m.boite("ct_trace", (x - 0.25 + l / 2, y + 0.1 - k * 0.07, 0.088), (l, 0.008, 0.002))
	return m.construire()


def lecteur():
	m = Modele("CtLecteur")
	rng = np.random.default_rng(962)
	m.boite("ct_creme", (0, 0.6, -0.03), (0.8, 1.2, 0.72))
	m.boite("noir_mat", (0, 0.84, 0.334), (0.72, 0.6, 0.012))
	bobine(m, (-0.18, 0.92, 0.342), 0.16, "z", 0.85)
	bobine(m, (0.18, 0.92, 0.342), 0.16, "z", 0.45)
	voyants(m, -0.27, 0.62, 0.342, 7, 0.09, rng)
	for k in range(5):
		m.boite("pv_metal", (0, 0.16 + k * 0.06, 0.334), (0.6, 0.02, 0.01))
	return m.construire()


def suspension():
	"""Lampe basse au-dessus de la grande table. Repère au plafond."""
	m = Modele("CtSuspension")
	for s in (-1, 1):
		m.tube("laiton", (s * 0.9, 0, 0), (s * 0.9, -1.4, 0), 0.008, 0.008, cotes=6)
	m.boite("pv_vert", (0, -1.42, 0), (2.4, 0.05, 0.3))
	for s in (-1, 1):
		m.boite("pv_vert", (0, -1.5, s * 0.2), (2.4, 0.14, 0.02), rot=(-s * 32, 0, 0))
	m.boite("ct_dalle", (0, -1.455, 0), (2.3, 0.02, 0.24))
	return m.construire()


# --- Liaison et dernier sas ----------------------------------------------------------------

def emetteur():
	m = Modele("CtEmetteur")
	rng = np.random.default_rng(971)
	for i in range(3):
		x = -0.67 + i * 0.67
		m.boite("ct_nuit", (x, 0.95, -0.08), (0.65, 1.9, 0.6))
		for j in range(3):
			y = 1.68 - j * 0.3
			m.boite("noir_mat", (x, y, 0.225), (0.57, 0.26, 0.012))
			if (i + j) % 2:
				m.boite("ct_ecran", (x - 0.12, y, 0.233), (0.24, 0.17, 0.006))
				m.boite("ct_trace", (x - 0.12, y, 0.237), (0.2, 0.006, 0.002))
				m.tube("chrome", (x + 0.16, y, 0.23), (x + 0.16, y, 0.262), 0.045, 0.04, cotes=14)
			else:
				for k in range(3):
					m.tube("ct_creme", (x - 0.18 + k * 0.18, y + 0.03, 0.23), (x - 0.18 + k * 0.18, y + 0.03, 0.255), 0.035, 0.03, cotes=12)
				voyants(m, x - 0.2, y - 0.075, 0.233, 6, 0.08, rng, 0.01)
	m.boite("pv_metal", (0, 0.84, 0.24), (2.0, 0.035, 0.32))
	m.tube("noir_mat", (0.1, 0.857, 0.28), (0.1, 0.87, 0.28), 0.06, 0.05, cotes=12)
	m.tube("chrome", (0.1, 0.87, 0.28), (0.1, 1.05, 0.3), 0.008, 0.008, cotes=6)
	m.tube("noir_mat", (0.1, 1.05, 0.3), (0.1, 1.12, 0.33), 0.025, 0.028, cotes=10)
	return m.construire()


def pylone():
	"""Pylône d'antenne 0,8 × 4,6 × 0,8 m : il monte jusqu'au plafond de la liaison."""
	m = Modele("CtPylone")
	m.boite("ct_beton", (0, 0.1, 0), (0.8, 0.2, 0.8))
	def coin(k, y):
		r = 0.32 - 0.2 * y / 4.6
		return (r * (1 if k in (0, 3) else -1), y, r * (1 if k < 2 else -1))
	n = 8
	for k in range(4):
		m.tube("pv_rouge", coin(k, 0.2), coin(k, 4.6), 0.024, 0.018, cotes=6)
		for j in range(n):
			a, b = 0.2 + j * 0.55, 0.2 + (j + 1) * 0.55
			mat = "pv_rouge" if j % 2 else "ct_creme"
			m.tube(mat, coin(k, b), coin((k + 1) % 4, b), 0.011, 0.011, cotes=5, bouts=False)
			m.tube(mat, coin(k, a), coin((k + 1) % 4, b), 0.009, 0.009, cotes=5, bouts=False)
	m.boite("ct_rouge", (0, 2.4, 0), (0.09, 0.12, 0.09))
	m.tube("caoutchouc", (0.05, 0.2, 0), (0.02, 4.6, 0), 0.02, 0.02, cotes=6, bouts=False)
	return m.construire()


def banc_beton():
	m = Modele("CtBancBeton")
	m.boite("ct_beton", (0, 0.385, 0), (1.8, 0.13, 0.45))
	for s in (-1, 1):
		m.boite("ct_beton", (s * 0.6, 0.16, 0), (0.2, 0.32, 0.36))
	return m.construire()


def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	preparer()
	for f in (plan_postes, pupitre, fauteuil, casier_jetons, armoire_relais, table_brassage, touret, cabine, table_montage,
			etagere_bandes, machine_cafe, vestiaire, table_lumineuse, bacs, negatifs, sechoir, calendrier, table_tri,
			grande_table, objets_table, mur_ecrans, lecteur, suspension, emetteur, pylone, banc_beton):
		f()
	cour.exporter(SORTIE)


if __name__ == "__main__":
	main()
