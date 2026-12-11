# Fabrique les meubles et le décor de la chambre 17 en 3D (modèles faits par le projet, sans droits tiers).
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/meubles.py
# Résultat : modeles/meubles.glb, un objet par meuble, élément de décor, pièce mobile, petit objet à prendre (v13)
# ou élément des gags (v14 : repas douteux, flaque, grosse boîte).
#
# Les coordonnées sont écrites comme dans Godot (X vers l'est, Y vers le haut, Z vers le sud),
# en mètres, avec les mêmes cotes que scripts/chambre.gd :
#   - meubles fixes : coordonnées de la chambre (ajoutés tels quels au décor) ;
#   - pièces mobiles (matelas, tiroirs, portes, chaise...) et objets posés (radiateur, poubelle,
#     lampe, panneau...) : autour de leur point d'attache dans scripts/chambre.gd.
# Les noms de matériaux (metal_peint, bois...) sont remplacés dans Godot par les matériaux du jeu.

import math
import os

import bpy  # en premier : il rend bmesh et mathutils disponibles
import bmesh
from mathutils import Vector

ICI = os.path.dirname(os.path.abspath(__file__))
SORTIE = os.path.normpath(os.path.join(ICI, "..", "..", "modeles", "meubles.glb"))

COULEURS = {
	"metal_peint": (0.78, 0.76, 0.68), "metal_vert": (0.40, 0.47, 0.42), "metal_brut": (0.38, 0.40, 0.40),
	"chrome": (0.72, 0.74, 0.74), "bois": (0.45, 0.30, 0.18), "tissu": (0.70, 0.69, 0.64),
	"tissu_fonce": (0.25, 0.28, 0.33), "matelas": (0.75, 0.72, 0.62), "ceramique": (0.88, 0.87, 0.82),
	"noir": (0.05, 0.06, 0.06), "caoutchouc": (0.08, 0.08, 0.08), "blouse": (0.73, 0.72, 0.68),
	"judas": (0.11, 0.13, 0.15), "cadran": (0.87, 0.84, 0.76), "dos_horloge": (0.23, 0.20, 0.17),
	"mouvement": (0.11, 0.11, 0.12), "aiguille": (0.07, 0.07, 0.07), "carton": (0.35, 0.29, 0.23),
	"poubelle": (0.36, 0.42, 0.39), "abat": (0.34, 0.38, 0.31), "ampoule": (1.0, 0.81, 0.54),
	"socle": (0.23, 0.20, 0.15), "repere": (0.85, 0.29, 0.11), "cable_r": (0.48, 0.16, 0.13),
	"cable_n": (0.12, 0.16, 0.23), "fond_panneau": (0.08, 0.09, 0.08), "jaune": (0.79, 0.64, 0.15),
	"boitier": (0.16, 0.18, 0.17), "ecran_fond": (0.04, 0.07, 0.05), "touche": (0.56, 0.55, 0.50),
	"hp": (0.24, 0.25, 0.24), "plastique": (0.84, 0.82, 0.76),
	"pile_verte": (0.18, 0.42, 0.25), "pile_noire": (0.06, 0.06, 0.06), "pile_or": (0.78, 0.62, 0.25),
	"laiton": (0.79, 0.64, 0.35), "laiton_sombre": (0.45, 0.35, 0.18), "manche": (0.55, 0.16, 0.12),
	"fusible_corps": (0.87, 0.84, 0.75), "lampe_corps": (0.16, 0.18, 0.18), "lampe_tete": (0.23, 0.25, 0.26),
	"carton_clair": (0.54, 0.44, 0.30), "carton_fonce": (0.48, 0.38, 0.26), "carton_ombre": (0.25, 0.20, 0.14),
	"scotch": (0.72, 0.65, 0.47), "flacon": (0.29, 0.16, 0.07), "etiquette": (0.89, 0.86, 0.77),
	"bouchon": (0.91, 0.90, 0.85), "pages": (0.90, 0.87, 0.78), "livre1": (0.35, 0.16, 0.13),
	"livre2": (0.17, 0.24, 0.31), "carnet": (0.42, 0.40, 0.31), "email": (0.91, 0.89, 0.84),
	"email_bord": (0.12, 0.18, 0.29), "email_eclat": (0.10, 0.09, 0.08), "serviette": (0.81, 0.78, 0.71),
	"lisere": (0.55, 0.18, 0.16), "serviette_pli": (0.70, 0.67, 0.60), "papier": (0.88, 0.86, 0.80),
	"plateau": (0.31, 0.38, 0.44), "pain": (0.62, 0.45, 0.25), "pain_mie": (0.80, 0.72, 0.55),
	"mouche": (0.04, 0.04, 0.04), "aile": (0.35, 0.37, 0.38), "bol": (0.85, 0.80, 0.69), "bol_bord": (0.40, 0.50, 0.42),
	"ragout": (0.43, 0.42, 0.32), "ragout_morceau": (0.35, 0.27, 0.21), "ragout_vert": (0.44, 0.54, 0.23),
	"os": (0.85, 0.82, 0.72), "gras": (0.64, 0.60, 0.42), "vomi": (0.61, 0.54, 0.31), "vomi_morceau": (0.43, 0.35, 0.23),
	"carton_lourd": (0.49, 0.39, 0.27),
	"verre_orange": (1.0, 0.55, 0.15), "rouge_appel": (0.75, 0.08, 0.06), "jaune_poulet": (0.95, 0.80, 0.18),
	"orange_bec": (0.95, 0.45, 0.08),
}


# --- Outils géométriques (coordonnées Godot) ---------------------------------------------

def vers_blender(p):
	return Vector((p[0], -p[2], p[1]))


def tourner(p, rot):
	"""Rotation en degrés (X, Y, Z), dans l'ordre de Godot (YXZ)."""
	x, y, z = p
	rx, ry, rz = (math.radians(a) for a in rot)
	# Z
	x, y = x * math.cos(rz) - y * math.sin(rz), x * math.sin(rz) + y * math.cos(rz)
	# X
	y, z = y * math.cos(rx) - z * math.sin(rx), y * math.sin(rx) + z * math.cos(rx)
	# Y
	x, z = x * math.cos(ry) + z * math.sin(ry), -x * math.sin(ry) + z * math.cos(ry)
	return (x, y, z)


def placer(geo, centre=(0, 0, 0), rot=(0, 0, 0)):
	pos, faces = geo
	sortie = []
	for p in pos:
		q = tourner(p, rot) if any(rot) else p
		sortie.append((q[0] + centre[0], q[1] + centre[1], q[2] + centre[2]))
	return sortie, faces


def _coords_axe(h, r, pas, bande):
	i = h - r
	pts = []
	if r > 1e-6:
		for k in range(bande, 0, -1):
			pts.append(-i - r * math.tan(math.radians(45.0 * k / bande)))
	n = max(1, math.ceil(2 * i / pas)) if i > 1e-6 else 0
	for k in range(n + 1):
		pts.append(-i + 2 * i * k / n if n else -i)
	if r > 1e-6:
		for k in range(1, bande + 1):
			pts.append(i + r * math.tan(math.radians(45.0 * k / bande)))
	propres = []
	for p in pts:
		if not propres or abs(p - propres[-1]) > 1e-7:
			propres.append(p)
	return propres


def boite(taille, r=0.0, pas=10.0, bande=2, deformer=None):
	"""Boîte aux arêtes arrondies de rayon r, centrée sur l'origine. deformer(x, y, z) -> (x, y, z)."""
	h = [taille[0] / 2, taille[1] / 2, taille[2] / 2]
	r = min(r, *h)
	if r <= 0.003:
		bande = 1
	axes = [_coords_axe(h[k], r, pas, bande) for k in range(3)]
	index = {}
	pos = []
	faces = []

	def sommet(p):
		cle = (round(p[0], 7), round(p[1], 7), round(p[2], 7))
		if cle not in index:
			index[cle] = len(pos)
			pos.append(p)
		return index[cle]

	for a in range(3):
		u, w = [(1, 2), (0, 2), (0, 1)][a]
		for s in (-1, 1):
			cu, cw = axes[u], axes[w]
			for i in range(len(cu) - 1):
				for j in range(len(cw) - 1):
					coins = []
					for (di, dj) in ((0, 0), (1, 0), (1, 1), (0, 1)):
						p = [0.0, 0.0, 0.0]
						p[a] = s * h[a]
						p[u] = cu[i + di]
						p[w] = cw[j + dj]
						coins.append(p)
					e1 = [coins[1][k] - coins[0][k] for k in range(3)]
					e2 = [coins[2][k] - coins[0][k] for k in range(3)]
					n = [e1[1] * e2[2] - e1[2] * e2[1], e1[2] * e2[0] - e1[0] * e2[2], e1[0] * e2[1] - e1[1] * e2[0]]
					if n[a] * s < 0:
						coins.reverse()
					faces.append([sommet(tuple(c)) for c in coins])
	interieur = [hk - r for hk in h]
	sortie = []
	for p in pos:
		c = [max(-interieur[k], min(interieur[k], p[k])) for k in range(3)]
		d = [p[k] - c[k] for k in range(3)]
		lg = math.sqrt(sum(x * x for x in d))
		q = [c[k] + d[k] / lg * r for k in range(3)] if lg > 1e-9 and r > 1e-6 else list(p)
		if deformer:
			q = list(deformer(*q))
		sortie.append(tuple(q))
	return sortie, faces


def _arrondir(points, coude, echant=6):
	if len(points) < 3 or coude <= 0:
		return [Vector(p) for p in points]
	pts = [Vector(p) for p in points]
	sortie = [pts[0]]
	for i in range(1, len(pts) - 1):
		a, p, b = pts[i - 1], pts[i], pts[i + 1]
		d1 = (p - a)
		d2 = (b - p)
		l1, l2 = d1.length, d2.length
		d1.normalize()
		d2.normalize()
		angle = d1.angle(d2, 0.0)
		if angle < 1e-3:
			sortie.append(p)
			continue
		t = min(coude * math.tan(angle / 2), l1 * 0.49, l2 * 0.49)
		depart = p - d1 * t
		arrivee = p + d2 * t
		for k in range(echant + 1):
			s = k / echant
			sortie.append(depart * (1 - s) ** 2 + p * 2 * (1 - s) * s + arrivee * s * s)
	sortie.append(pts[-1])
	return sortie


def tube(points, r, cotes=12, coude=0.05, bouchons=True):
	chemin = _arrondir(points, coude)
	n = len(chemin)
	tangentes = []
	for i in range(n):
		if i == 0:
			t = chemin[1] - chemin[0]
		elif i == n - 1:
			t = chemin[-1] - chemin[-2]
		else:
			t = (chemin[i + 1] - chemin[i]) .normalized() + (chemin[i] - chemin[i - 1]).normalized()
		tangentes.append(t.normalized())
	ref = Vector((0, 1, 0)) if abs(tangentes[0].y) < 0.9 else Vector((1, 0, 0))
	normale = tangentes[0].cross(ref).normalized()
	pos = []
	faces = []
	for i in range(n):
		t = tangentes[i]
		if i > 0:
			normale = (normale - t * normale.dot(t)).normalized()
		bi = t.cross(normale)
		for k in range(cotes):
			ang = 2 * math.pi * k / cotes
			p = chemin[i] + (normale * math.cos(ang) + bi * math.sin(ang)) * r
			pos.append(tuple(p))
	for i in range(n - 1):
		for k in range(cotes):
			a = i * cotes + k
			b = i * cotes + (k + 1) % cotes
			faces.append([a, b, b + cotes, a + cotes])
	if bouchons:
		faces.append([k for k in range(cotes)])
		faces.append([(n - 1) * cotes + k for k in range(cotes)][::-1])
	# orientation : les faces doivent regarder vers l'extérieur
	c0 = Vector(pos[0])
	f = faces[0]
	e1 = Vector(pos[f[1]]) - Vector(pos[f[0]])
	e2 = Vector(pos[f[3]]) - Vector(pos[f[0]])
	if e1.cross(e2).dot(c0 - chemin[0]) < 0:
		faces = [list(reversed(f)) for f in faces]
	return pos, faces


def cylindre(r, h, cotes=16):
	return tube([(0, -h / 2, 0), (0, h / 2, 0)], r, cotes, 0)


def anneaux(boucles, fermer_bas=True, fermer_haut=False):
	"""Relie des boucles de même taille (listes de points) par des quadrilatères."""
	pos = []
	faces = []
	m = len(boucles[0])
	for b in boucles:
		pos.extend(b)
	for i in range(len(boucles) - 1):
		for k in range(m):
			a = i * m + k
			b = i * m + (k + 1) % m
			faces.append([a, b, b + m, a + m])
	if fermer_haut:
		faces.append(list(range(m))[::-1])
	if fermer_bas:
		dernier = (len(boucles) - 1) * m
		faces.append([dernier + k for k in range(m)])
	return pos, faces


def superellipse(a, b, e, y, n=48, cx=0.0, cz=0.0):
	pts = []
	for k in range(n):
		t = 2 * math.pi * k / n
		c, s = math.cos(t), math.sin(t)
		x = a * math.copysign(abs(c) ** (2.0 / e), c)
		z = b * math.copysign(abs(s) ** (2.0 / e), s)
		pts.append((cx + x, y, cz + z))
	return pts


def tour(profil, cotes=24, ferme=False, cap_debut=False, cap_fin=False):
	"""Pièce tournée : le profil [(rayon, y)] tourne autour de l'axe Y."""
	pos = []
	for (r, y) in profil:
		for k in range(cotes):
			a = 2 * math.pi * k / cotes
			pos.append((r * math.cos(a), y, r * math.sin(a)))
	nb = len(profil)
	faces = []
	for i in range(nb if ferme else nb - 1):
		j = (i + 1) % nb
		for k in range(cotes):
			k2 = (k + 1) % cotes
			faces.append([i * cotes + k, i * cotes + k2, j * cotes + k2, j * cotes + k])
	if cap_debut:
		faces.append(list(range(cotes)))
	if cap_fin:
		faces.append([(nb - 1) * cotes + k for k in range(cotes)])
	return pos, faces


def rect(cx, cy, larg, haut):
	"""Contour d'un rectangle dans le plan XY, dans le sens horaire (pour cadre)."""
	return [(cx - larg / 2, cy - haut / 2), (cx - larg / 2, cy + haut / 2), (cx + larg / 2, cy + haut / 2), (cx + larg / 2, cy - haut / 2)]


def cadre(coins, profil, ferme=True):
	"""Moulure : le profil fermé [(u, z)] (u vers l'intérieur du contour) suit le contour [(x, y)]
	parcouru dans le sens horaire ; les angles sont coupés d'onglet."""
	n = len(coins)
	segs = n if ferme else n - 1
	normales = []
	for i in range(segs):
		a, b = coins[i], coins[(i + 1) % n]
		dx, dy = b[0] - a[0], b[1] - a[1]
		lg = math.hypot(dx, dy)
		normales.append((dy / lg, -dx / lg))
	pos = []
	m = len(profil)
	for i in range(n):
		if ferme or 0 < i < n - 1:
			n1, n2 = normales[(i - 1) % segs], normales[i % segs]
			d = 1.0 + n1[0] * n2[0] + n1[1] * n2[1]
			o = ((n1[0] + n2[0]) / d, (n1[1] + n2[1]) / d)
		else:
			o = normales[0] if i == 0 else normales[-1]
		for (u, w) in profil:
			pos.append((coins[i][0] + o[0] * u, coins[i][1] + o[1] * u, w))
	faces = []
	for i in range(n if ferme else n - 1):
		j = (i + 1) % n
		for k in range(m):
			k2 = (k + 1) % m
			faces.append([i * m + k, i * m + k2, j * m + k2, j * m + k])
	if not ferme:
		faces.append(list(range(m)))
		faces.append([(n - 1) * m + k for k in range(m)])
	return pos, faces


def plaque(points, ep):
	"""Polygone [(x, y)] découpé dans une tôle d'épaisseur ep (centrée sur z = 0)."""
	n = len(points)
	pos = [(x, y, ep / 2) for (x, y) in points] + [(x, y, -ep / 2) for (x, y) in points]
	faces = [list(range(n)), [n + k for k in range(n)][::-1]]
	for k in range(n):
		k2 = (k + 1) % n
		faces.append([k, n + k, n + k2, k2])
	return pos, faces


# --- Modèle Blender ----------------------------------------------------------------------

_materiaux = {}


def materiau(nom):
	if nom not in _materiaux:
		m = bpy.data.materials.new(nom)
		c = COULEURS.get(nom, (0.5, 0.5, 0.5))
		m.diffuse_color = (c[0], c[1], c[2], 1.0)
		_materiaux[nom] = m
	return _materiaux[nom]


class Modele:
	def __init__(self, nom):
		self.nom = nom
		self.bm = bmesh.new()
		self.mats = []

	def ajouter(self, geo, mat, centre=(0, 0, 0), rot=(0, 0, 0), lisse=True):
		pos, faces = placer(geo, centre, rot)
		if mat not in self.mats:
			self.mats.append(mat)
		idx = self.mats.index(mat)
		verts = [self.bm.verts.new(vers_blender(p)) for p in pos]
		for f in faces:
			try:
				face = self.bm.faces.new([verts[i] for i in f])
			except ValueError:
				continue
			face.material_index = idx
			face.smooth = lisse
		return self

	def finir(self, angle_vif=50.0):
		bm = self.bm
		bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
		limite = math.radians(angle_vif)
		for e in bm.edges:
			if len(e.link_faces) == 2:
				e.smooth = e.link_faces[0].normal.angle(e.link_faces[1].normal, 0.0) < limite
		maillage = bpy.data.meshes.new(self.nom)
		bm.to_mesh(maillage)
		bm.free()
		for m in self.mats:
			maillage.materials.append(materiau(m))
		obj = bpy.data.objects.new(self.nom, maillage)
		bpy.context.scene.collection.objects.link(obj)
		mod = obj.modifiers.new("Normales", "WEIGHTED_NORMAL")
		mod.keep_sharp = True
		mod.mode = "FACE_AREA"
		return obj


# --- Lit, matelas, couverture, oreiller ----------------------------------------------------

def lit():
	m = Modele("Lit")
	x0, x1, z0, z1 = 0.30, 1.30, 0.60, 2.70
	xa, xb = x0 + 0.03, x1 - 0.03
	zt, zp = z0 + 0.03, z1 - 0.03
	r = 0.022
	# tête de lit : un seul tube cintré, barre basse et barreaux
	m.ajouter(tube([(xa, 0.0, zt), (xa, 1.08, zt), (xb, 1.08, zt), (xb, 0.0, zt)], r, 14, 0.11), "metal_peint")
	m.ajouter(tube([(xa, 0.78, zt), (xb, 0.78, zt)], 0.018, 12, 0, False), "metal_peint")
	for i in range(6):
		x = x0 + 0.17 + i * 0.133
		m.ajouter(tube([(x, 0.78, zt), (x, 1.08, zt)], 0.011, 8, 0, False), "metal_peint")
	# pied de lit
	m.ajouter(tube([(xa, 0.0, zp), (xa, 0.84, zp), (xb, 0.84, zp), (xb, 0.0, zp)], r, 14, 0.09), "metal_peint")
	m.ajouter(tube([(xa, 0.62, zp), (xb, 0.62, zp)], 0.018, 12, 0, False), "metal_peint")
	for i in range(6):
		x = x0 + 0.17 + i * 0.133
		m.ajouter(tube([(x, 0.62, zp), (x, 0.84, zp)], 0.011, 8, 0, False), "metal_peint")
	# longerons en cornière et patins
	for x in (xa, xb):
		m.ajouter(boite((0.03, 0.05, zp - zt), 0.004), "metal_peint", (x, 0.42, (zt + zp) / 2))
		for z in (zt, zp):
			m.ajouter(cylindre(0.025, 0.03, 14), "caoutchouc", (x, 0.015, z))
	# sommier : cadre et sangles
	cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
	for x in (x0 + 0.06, x1 - 0.06):
		m.ajouter(boite((0.025, 0.02, 2.0), 0.003), "metal_brut", (x, 0.445, cz))
	for k in range(9):
		z = zt + 0.08 + k * (zp - zt - 0.16) / 8
		m.ajouter(boite((0.88, 0.006, 0.05), 0.002), "metal_brut", (cx, 0.447, z))
	return m.finir()


def matelas():
	m = Modele("Matelas")

	def forme(x, y, z):
		if y > 0.05:
			bosse = 0.018 * math.exp(-((x - 0.33) ** 2 + (z + 0.62) ** 2) / (0.09 ** 2))
			capiton = 0.0035 * (math.cos(2 * math.pi * x / 0.3) * math.cos(2 * math.pi * z / 0.3) - 1) / 2
			bord = min(1.0, (0.45 - abs(x)) / 0.06, (0.975 - abs(z)) / 0.06)
			y += bosse + capiton * max(0.0, bord)
		return x, y, z

	m.ajouter(boite((0.9, 0.16, 1.95), 0.035, 0.075, 3, forme), "matelas", (0.45, 0.08, 0.0))
	# passepoil le long des arêtes du dessus
	m.ajouter(tube([(0.0, 0.158, -0.94), (0.0, 0.158, 0.94)], 0.006, 6, 0, False), "matelas", (0.012, 0, 0))
	m.ajouter(tube([(0.0, 0.158, -0.94), (0.0, 0.158, 0.94)], 0.006, 6, 0, False), "matelas", (0.888, 0, 0))
	return m.finir()


def couverture():
	m = Modele("Couverture")
	axe = _arrondir([(-0.03, 0.06), (-0.012, 0.172), (0.12, 0.182), (0.86, 0.182), (0.928, 0.14), (0.936, -0.02), (0.942, -0.10)], 0.035, 5)
	ep = 0.011
	haut, bas = [], []
	for i, p in enumerate(axe):
		a = axe[max(i - 1, 0)]
		b = axe[min(i + 1, len(axe) - 1)]
		t = (Vector((b[0], b[1], 0)) - Vector((a[0], a[1], 0))).normalized()
		n = Vector((-t.y, t.x, 0))
		haut.append((p[0] + n.x * ep, p[1] + n.y * ep))
		bas.append((p[0] - n.x * ep, p[1] - n.y * ep))
	profil = haut + bas[::-1]
	boucles = []
	nz = 24
	for k in range(nz + 1):
		z = -0.195 + 1.15 * k / nz
		onde = 0.004 * math.sin(z * 11.0) + 0.003 * math.sin(z * 23.0 + 1.0)
		boucle = []
		for (x, y) in profil:
			if y > 0.12:
				boucle.append((x, y + onde, z))
			else:
				boucle.append((x + onde * 0.8, y, z))
		boucles.append(boucle)
	pos, faces = anneaux(boucles, False, False)
	n = len(profil)
	moitie = len(haut)
	# fermer les deux bouts par des bandes entre le dessus et le dessous
	for debut, sens in ((0, 1), (nz * n, -1)):
		for i in range(moitie - 1):
			a = debut + i
			b = debut + i + 1
			c = debut + n - 2 - i
			d = debut + n - 1 - i
			faces.append([a, b, c, d] if sens < 0 else [d, c, b, a])
	m.ajouter((pos, faces), "tissu_fonce")
	return m.finir()


def oreiller():
	m = Modele("Oreiller")

	def forme(x, y, z):
		u = max(abs(x) / 0.275, abs(z) / 0.175)
		y *= 1.0 - 0.62 * u ** 3
		if y > 0:
			y -= 0.012 * math.exp(-(x * x + z * z) / 0.02)
		return x, y, z

	m.ajouter(boite((0.55, 0.11, 0.35), 0.05, 0.05, 3, forme), "tissu")
	return m.finir()


# --- Table de nuit et tiroirs -------------------------------------------------------------

def table_de_nuit():
	m = Modele("TableDeNuit")
	c = (1.765, 0.0, 0.875)
	w, d = 0.57, 0.55

	def p(dx, y, dz):
		return (c[0] + dx, y, c[2] + dz)

	m.ajouter(boite((w + 0.01, 0.03, d + 0.01), 0.01), "metal_vert", p(0, 0.765, 0.003))
	m.ajouter(boite((0.02, 0.70, d), 0.006), "metal_vert", p(-w / 2 + 0.01, 0.40, 0))
	m.ajouter(boite((0.02, 0.70, d), 0.006), "metal_vert", p(w / 2 - 0.01, 0.40, 0))
	m.ajouter(boite((w, 0.70, 0.02), 0.004), "metal_vert", p(0, 0.40, -d / 2 + 0.01))
	m.ajouter(boite((w, 0.02, d), 0.005), "metal_vert", p(0, 0.06, 0))
	m.ajouter(boite((w - 0.04, 0.02, d - 0.02), 0.004), "metal_vert", p(0, 0.395, 0))
	m.ajouter(boite((w - 0.04, 0.04, 0.012), 0.003), "noir", p(0, 0.03, d / 2 - 0.03))
	# traverses de façade : cachent le jour au-dessus et entre les tiroirs
	m.ajouter(boite((w - 0.04, 0.022, 0.018), 0.003), "metal_vert", p(0, 0.739, d / 2 - 0.016))
	m.ajouter(boite((w - 0.04, 0.034, 0.018), 0.003), "metal_vert", p(0, 0.5625, d / 2 - 0.016))
	for sx in (-1, 1):
		for sz in (-1, 1):
			m.ajouter(cylindre(0.014, 0.05, 12), "caoutchouc", p(sx * (w / 2 - 0.03), 0.025, sz * (d / 2 - 0.03)))
	return m.finir()


def tiroir():
	m = Modele("Tiroir")
	m.ajouter(boite((0.53, 0.15, 0.02), 0.006), "metal_vert")
	m.ajouter(boite((0.36, 0.09, 0.004), 0.002), "metal_vert", (0, 0.0, 0.011))
	m.ajouter(boite((0.5, 0.01, 0.48), 0.002), "metal_brut", (0, -0.06, -0.24))
	m.ajouter(boite((0.01, 0.09, 0.48), 0.002), "metal_brut", (-0.245, -0.02, -0.24))
	m.ajouter(boite((0.01, 0.09, 0.48), 0.002), "metal_brut", (0.245, -0.02, -0.24))
	m.ajouter(boite((0.5, 0.09, 0.01), 0.002), "metal_brut", (0, -0.02, -0.475))
	m.ajouter(tube([(-0.06, -0.035, 0.01), (-0.06, -0.035, 0.034), (0.06, -0.035, 0.034), (0.06, -0.035, 0.01)], 0.006, 10, 0.012), "chrome")
	return m.finir()


# --- Armoire, portes, vêtements ------------------------------------------------------------

def armoire():
	m = Modele("Armoire")
	x0, x1, z0, z1, h = 4.85, 5.45, 0.55, 1.65, 1.95
	cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
	m.ajouter(boite((0.02, h, z1 - z0), 0.004), "metal_peint", (x1 - 0.01, h / 2, cz))
	m.ajouter(boite((x1 - x0, h, 0.02), 0.006), "metal_peint", (cx, h / 2, z0 + 0.01))
	m.ajouter(boite((x1 - x0, h, 0.02), 0.006), "metal_peint", (cx, h / 2, z1 - 0.01))
	m.ajouter(boite((x1 - x0 + 0.03, 0.03, z1 - z0 + 0.02), 0.01), "metal_peint", (cx - 0.015, h - 0.015, cz))
	m.ajouter(boite((x1 - x0, 0.08, z1 - z0), 0.005), "metal_peint", (cx, 0.04, cz))
	m.ajouter(boite((0.012, 0.06, z1 - z0 - 0.02), 0.003), "noir", (x0 + 0.004, 0.04, cz))
	m.ajouter(boite((x1 - x0 - 0.04, 0.02, z1 - z0 - 0.04), 0.004), "metal_peint", (cx + 0.01, 0.95, cz))
	m.ajouter(tube([(cx + 0.02, 1.80, z0 + 0.02), (cx + 0.02, 1.80, z1 - 0.02)], 0.01, 10, 0, False), "chrome")
	for z in (z0 + 0.02, z1 - 0.02):
		m.ajouter(cylindre(0.018, 0.008, 12), "chrome", (cx + 0.02, 1.80, z), (90, 0, 0))
	return m.finir()


def porte_armoire(nom, sens):
	m = Modele(nom)
	h = 1.95
	s = sens
	m.ajouter(boite((0.02, h - 0.04, 0.545), 0.006), "metal_peint", (0, h / 2, s * 0.2725))
	m.ajouter(boite((0.004, 1.40, 0.43), 0.002), "metal_peint", (-0.011, 0.92, s * 0.275))
	for k in range(4):
		m.ajouter(boite((0.006, 0.012, 0.30), 0.003), "noir", (-0.011, 1.60 + k * 0.03, s * 0.27))
		m.ajouter(boite((0.006, 0.012, 0.30), 0.003), "noir", (-0.011, 0.14 + k * 0.03, s * 0.27))
	m.ajouter(tube([(-0.008, 0.93, s * 0.5), (-0.032, 0.93, s * 0.5), (-0.032, 1.07, s * 0.5), (-0.008, 1.07, s * 0.5)], 0.0065, 10, 0.014), "chrome")
	return m.finir()


def vetements():
	m = Modele("Vetements")
	cx, cz = 5.15, 1.10

	def silhouette(hy, hz):
		def f(x, y, z):
			t = (y + hy) / (2 * hy)
			if y > hy * 0.55:
				y -= 0.075 * (abs(z) / hz) ** 1.3 * min(1.0, (y - hy * 0.55) / (hy * 0.45))
			z *= 1.0 - 0.07 * math.sin(math.pi * t) + 0.05 * (1.0 - t)
			x *= 1.0 - 0.45 * (abs(z) / hz) ** 2
			return x, y, z
		return f

	for (dx, dz, ep, haut, larg, mat, yc) in ((0.02, -0.16, 0.07, 0.66, 0.38, "blouse", 1.45), (0.03, 0.24, 0.06, 0.60, 0.32, "tissu", 1.48)):
		m.ajouter(boite((ep, haut, larg), 0.025, 0.05, 2, silhouette(haut / 2, larg / 2)), mat, (cx + dx, yc, cz + dz))
		for s in (-1, 1):
			m.ajouter(boite((0.045, haut * 0.72, 0.065), 0.02, 0.08, 2), mat, (cx + dx + 0.012, yc - haut * 0.12, cz + dz + s * (larg / 2 - 0.035)), (0, 0, 0))
		y = 1.765
		l = larg / 2 - 0.02
		m.ajouter(tube([(cx + dx, y - 0.03, cz + dz - l), (cx + dx, y + 0.01, cz + dz), (cx + dx, y - 0.03, cz + dz + l)], 0.004, 6, 0.03, False), "metal_brut")
		m.ajouter(tube([(cx + dx, y + 0.01, cz + dz), (cx + dx, 1.80, cz + dz)], 0.003, 6, 0, False), "metal_brut")
	return m.finir()


# --- Lavabo --------------------------------------------------------------------------------

def lavabo():
	m = Modele("Lavabo")
	cx, cz, yh = 5.23, 2.775, 0.85
	ext = [
		superellipse(0.265, 0.30, 7, yh, cx=cx, cz=cz),
		superellipse(0.275, 0.31, 7, yh - 0.012, cx=cx, cz=cz),
		superellipse(0.275, 0.31, 7, yh - 0.045, cx=cx, cz=cz),
		superellipse(0.262, 0.297, 7, yh - 0.058, cx=cx, cz=cz),
		superellipse(0.228, 0.252, 5, yh - 0.068, cx=cx, cz=cz),
		superellipse(0.215, 0.24, 5, yh - 0.19, cx=cx, cz=cz),
		superellipse(0.15, 0.17, 4, yh - 0.20, cx=cx, cz=cz),
	]
	pos, faces = anneaux(ext, fermer_bas=True)
	m.ajouter((pos, faces), "ceramique")
	# bord intérieur et cuvette
	interieur = [superellipse(0.265, 0.30, 7, yh, cx=cx, cz=cz)]
	for (f, y, e) in ((0.205, 0.0, 4.0), (0.195, -0.012, 3.6), (0.185, -0.035, 3.2), (0.165, -0.065, 2.8), (0.13, -0.09, 2.4), (0.085, -0.105, 2.2), (0.03, -0.112, 2.0)):
		interieur.append(superellipse(f, f * 1.12, e, yh + y, cx=cx + 0.01, cz=cz))
	pos, faces = anneaux(interieur, fermer_bas=False)
	faces = [list(reversed(f)) for f in faces]
	m.ajouter((pos, faces), "ceramique")
	m.ajouter(cylindre(0.03, 0.004, 16), "chrome", (cx + 0.01, yh - 0.112, cz))
	# robinetterie murale
	L = 5.6
	m.ajouter(boite((0.012, 0.05, 0.28), 0.005), "chrome", (L - 0.006, 0.95, cz))
	m.ajouter(tube([(L - 0.01, 0.99, cz), (5.42, 0.99, cz), (5.38, 0.93, cz)], 0.009, 12, 0.04), "chrome")
	for dz in (-0.1, 0.1):
		m.ajouter(tube([(L - 0.01, 0.95, cz + dz), (5.53, 0.95, cz + dz)], 0.012, 12, 0), "chrome")
	# (les croisillons sont un modèle à part depuis la v16 : ils tournent quand on ouvre l'eau)
	# siphon jusqu'au mur
	zs = cz + 0.05
	m.ajouter(tube([(cx, yh - 0.195, zs), (cx, 0.46, zs), (cx + 0.1, 0.46, zs), (cx + 0.1, 0.53, zs), (L - 0.005, 0.53, zs)], 0.017, 12, 0.045), "chrome")
	m.ajouter(cylindre(0.03, 0.01, 16), "chrome", (L - 0.005, 0.53, zs), (0, 0, 90))
	# patère du porte-serviette
	m.ajouter(tube([(L, 0.79, 3.2), (5.565, 0.79, 3.2), (5.555, 0.81, 3.2)], 0.006, 10, 0.012), "chrome")
	m.ajouter(cylindre(0.014, 0.006, 12), "chrome", (L - 0.003, 0.79, 3.2), (0, 0, 90))
	return m.finir(angle_vif=40.0)


# --- Bureau et chaise ----------------------------------------------------------------------

def bureau():
	m = Modele("Bureau")
	c = (0.675, 0.0, 4.075)

	def p(dx, y, dz):
		return (c[0] + dx, y, c[2] + dz)

	m.ajouter(boite((0.95, 0.035, 0.85), 0.008), "bois", p(0, 0.7425, 0))
	for sx in (-1, 1):
		for sz in (-1, 1):
			m.ajouter(boite((0.035, 0.725, 0.035), 0.006), "metal_vert", p(sx * 0.44, 0.3625, sz * 0.39))
			m.ajouter(boite((0.04, 0.012, 0.04), 0.004), "caoutchouc", p(sx * 0.44, 0.006, sz * 0.39))
	m.ajouter(boite((0.88, 0.08, 0.02), 0.004), "metal_vert", p(0, 0.68, -0.4))
	for sx in (-1, 1):
		m.ajouter(boite((0.02, 0.08, 0.76), 0.004), "metal_vert", p(sx * 0.44, 0.68, 0))
	m.ajouter(boite((0.02, 0.025, 0.76), 0.004), "metal_vert", p(0.44, 0.12, 0))
	m.ajouter(boite((0.02, 0.025, 0.76), 0.004), "metal_vert", p(-0.44, 0.12, 0))
	return m.finir()


def chaise():
	m = Modele("Chaise")
	r = 0.011
	for x in (-0.19, 0.19):
		m.ajouter(tube([(x, -0.45, -0.19), (x, -0.02, -0.19), (x, -0.02, 0.17)], r, 10, 0.05), "metal_brut")
		m.ajouter(tube([(x, -0.45, 0.19), (x, 0.0, 0.19), (x, 0.40, 0.225)], r, 10, 0.06), "metal_brut")
		for z in (-0.19, 0.19):
			m.ajouter(cylindre(0.013, 0.012, 10), "caoutchouc", (x, -0.444, z))
	m.ajouter(tube([(-0.19, -0.28, -0.19), (0.19, -0.28, -0.19)], 0.008, 8, 0, False), "metal_brut")
	m.ajouter(tube([(-0.19, -0.28, 0.19), (0.19, -0.28, 0.19)], 0.008, 8, 0, False), "metal_brut")

	def assise(x, y, z):
		if y > 0:
			y -= 0.006 * (1 - (x / 0.21) ** 2) * (1 - (z / 0.205) ** 2)
		return x, y, z

	m.ajouter(boite((0.42, 0.026, 0.41), 0.008, 0.06, 2, assise), "bois", (0, 0.007, 0))

	def dossier(x, y, z):
		return x, y, z + 0.03 * (x / 0.2) ** 2

	m.ajouter(boite((0.40, 0.16, 0.016), 0.006, 0.05, 2, dossier), "bois", (0, 0.31, 0.215), (-8, 0, 0))
	return m.finir()


# --- Porte de la chambre et son cadre ------------------------------------------------------

def porte():
	"""Porte métallique, repère de la charnière (X 2,25 ; Z 4,77) ; côté chambre = -Z."""
	m = Modele("Porte")
	m.ajouter(boite((1.10, 2.14, 0.05), 0.008), "metal_vert", (0.55, 1.07, 0))
	for s in (-1, 1):
		z = s * 0.025
		# hublot armé dans un encadrement saillant
		bord = [(0.0, 0.0), (0.0, s * 0.006), (0.006, s * 0.010), (0.024, s * 0.010), (0.030, s * 0.006), (0.030, 0.0)]
		m.ajouter(cadre(rect(0.55, 1.62, 0.34, 0.24), bord), "metal_brut", (0, 0, z))
		m.ajouter(boite((0.282, 0.182, 0.001)), "judas", (0.55, 1.62, s * 0.0258))
		for k in range(-5, 6):
			m.ajouter(boite((0.0012, 0.18, 0.0004)), "metal_brut", (0.55 + k * 0.025, 1.62, s * 0.0266))
		for k in range(-3, 4):
			m.ajouter(boite((0.28, 0.0012, 0.0004)), "metal_brut", (0.55, 1.62 + k * 0.025, s * 0.0266))
		# plaque de propreté vissée
		m.ajouter(boite((1.0, 0.25, 0.002), 0.001), "metal_brut", (0.55, 0.16, s * 0.026))
		for dx in (-0.48, 0.48):
			for dy in (-0.105, 0.105):
				m.ajouter(cylindre(0.004, 0.002, 8), "metal_brut", (0.55 + dx, 0.16 + dy, s * 0.0275), (90, 0, 0))
		# béquille, rosace et entrée de clé
		m.ajouter(cylindre(0.026, 0.008, 20), "chrome", (0.97, 1.05, s * 0.029), (90, 0, 0))
		m.ajouter(tube([(0.97, 1.05, s * 0.03), (0.97, 1.05, s * 0.068), (0.83, 1.05, s * 0.072)], 0.0095, 12, 0.025), "chrome")
		m.ajouter(boite((0.032, 0.075, 0.004), 0.0015), "chrome", (0.97, 0.94, s * 0.027))
		m.ajouter(boite((0.006, 0.016, 0.001)), "noir", (0.97, 0.935, s * 0.0293))
	# paumelles côté chambre (la porte s'ouvre vers l'intérieur)
	for y in (0.28, 1.07, 1.86):
		m.ajouter(cylindre(0.011, 0.12, 14), "metal_brut", (0.0, y, -0.031))
		m.ajouter(boite((0.05, 0.11, 0.003), 0.001), "metal_brut", (0.03, y, -0.0265))
		for dy in (-0.064, 0.064):
			m.ajouter(cylindre(0.006, 0.008, 10), "metal_brut", (0.0, y + dy, -0.031))
	return m.finir()


def cadre_porte():
	"""Huisserie en acier : chambranle côté chambre, feuillure (butée) et chambranle côté couloir."""
	m = Modele("CadrePorte")
	coins = [(2.173, 0.0), (2.173, 2.227), (3.427, 2.227), (3.427, 0.0)]
	profil = [(0.0, 4.80), (0.0, 4.748), (0.008, 4.740), (0.069, 4.740), (0.077, 4.748), (0.077, 4.797),
		(0.095, 4.797), (0.095, 4.83), (0.077, 4.83), (0.077, 4.995), (0.004, 4.995), (0.0, 4.99)]
	m.ajouter(cadre(coins, profil, False), "metal_peint")
	return m.finir()


# --- Fenêtre, radiateur ---------------------------------------------------------------------

def fenetre():
	m = Modele("Fenetre")
	x0, x1, y0, y1 = 2.10, 3.80, 1.00, 2.55
	cx = (x0 + x1) / 2
	m.ajouter(boite((x1 - x0 + 0.1, 0.04, 0.26), 0.012), "ceramique", (cx, y0 - 0.02, -0.06))
	# dormant et parclose (la vitre est à Z -0,125)
	profil = [(0.0, -0.152), (0.0, -0.088), (0.03, -0.088), (0.036, -0.094), (0.036, -0.112), (0.05, -0.116),
		(0.052, -0.121), (0.052, -0.129), (0.046, -0.135), (0.046, -0.152)]
	m.ajouter(cadre(rect(cx, (y0 + y1) / 2, x1 - x0, y1 - y0), profil), "metal_peint")
	m.ajouter(boite((0.045, y1 - y0 - 0.06, 0.055), 0.006), "metal_peint", (cx, (y0 + y1) / 2, -0.12))
	for i in range(3):
		m.ajouter(boite((x1 - x0 - 0.06, 0.032, 0.05), 0.005), "metal_peint", (cx, y0 + 0.39 * (i + 1), -0.12))
	# poignée de la crémone, condamnée derrière les barreaux
	m.ajouter(boite((0.03, 0.09, 0.008), 0.003), "chrome", (cx, 1.60, -0.0885))
	m.ajouter(tube([(cx, 1.625, -0.085), (cx, 1.625, -0.07), (cx, 1.50, -0.068)], 0.007, 10, 0.015), "chrome")
	# grille : barreaux ronds traversant trois fers plats rivetés
	n = 13
	xs = [x0 + 0.08 + i * (x1 - x0 - 0.16) / (n - 1) for i in range(n)]
	for x in xs:
		m.ajouter(tube([(x, y0, -0.035), (x, y1, -0.035)], 0.011, 10, 0, False), "metal_brut")
	for y in (y0 + 0.08, (y0 + y1) / 2, y1 - 0.08):
		m.ajouter(boite((x1 - x0 + 0.06, 0.035, 0.008), 0.002), "metal_brut", (cx, y, -0.035))
		for x in xs:
			m.ajouter(cylindre(0.006, 0.004, 8), "metal_brut", (x, y, -0.0405), (90, 0, 0))
	return m.finir()


def radiateur():
	"""Radiateur en fonte à colonnes ; repère : milieu du pied, contre le mur nord à 22,5 cm."""
	m = Modele("Radiateur")
	yb, yh = 0.155, 0.704
	for i in range(16):
		x = -0.75 + i * 0.1
		for z in (-0.055, 0.0, 0.055):
			m.ajouter(tube([(x, yb, z), (x, yh, z)], 0.016, 8, 0, False), "metal_peint")
		for y in (yb, yh):
			m.ajouter(boite((0.07, 0.07, 0.17), 0.022, 10, 1), "metal_peint", (x, y, 0))
	for y in (yb, yh):
		m.ajouter(tube([(-0.8, y, 0), (0.8, y, 0)], 0.022, 12, 0), "metal_peint")
	m.ajouter(cylindre(0.03, 0.02, 6), "metal_peint", (-0.81, yb, 0), (0, 0, 90))
	m.ajouter(cylindre(0.03, 0.02, 6), "metal_peint", (0.81, yh, 0), (0, 0, 90))
	m.ajouter(cylindre(0.004, 0.012, 8), "metal_brut", (0.825, yh, 0), (0, 0, 90))
	# robinet thermostatique et tuyau d'arrivée
	m.ajouter(tube([(-0.92, 0.0, 0.0), (-0.92, yh, 0.0), (-0.80, yh, 0.0)], 0.011, 10, 0.04), "metal_peint")
	m.ajouter(cylindre(0.016, 0.06, 12), "metal_brut", (-0.835, yh, 0), (0, 0, 90))
	m.ajouter(cylindre(0.024, 0.06, 16), "plastique", (-0.85, yh, 0.045), (90, 0, 0))
	m.ajouter(cylindre(0.025, 0.006, 12), "metal_brut", (-0.92, 0.003, 0))
	# retour : coude vers le sol
	m.ajouter(tube([(0.80, yb, 0), (0.92, yb, 0), (0.92, 0.0, 0)], 0.011, 10, 0.04), "metal_peint")
	m.ajouter(cylindre(0.016, 0.04, 12), "metal_brut", (0.845, yb, 0), (0, 0, 90))
	m.ajouter(cylindre(0.025, 0.006, 12), "metal_brut", (0.92, 0.003, 0))
	# pieds, consoles murales et tablette (la gravure est sur la tablette, dessus à Y 0,751)
	for x in (-0.65, 0.65):
		m.ajouter(tube([(x, 0.0, 0), (x, 0.12, 0)], 0.016, 10, 0, False), "metal_peint")
		m.ajouter(cylindre(0.026, 0.008, 12), "metal_peint", (x, 0.004, 0))
	for x in (-0.45, 0.45):
		m.ajouter(tube([(x, 0.66, -0.225), (x, 0.66, -0.03)], 0.007, 8, 0), "metal_brut")
		m.ajouter(cylindre(0.02, 0.006, 12), "metal_brut", (x, 0.66, -0.222), (90, 0, 0))
	for x in (-0.6, 0.6):
		m.ajouter(boite((0.004, 0.05, 0.12), 0.001), "metal_peint", (x, 0.714, -0.165))
	m.ajouter(boite((1.66, 0.012, 0.322), 0.004), "metal_peint", (0, 0.745, -0.061))
	return m.finir()


# --- Poubelle, lampe de chevet --------------------------------------------------------------

def poubelle():
	"""Corbeille en tôle à bord roulé ; repère : centre du fond."""
	m = Modele("Poubelle")
	def r(y):
		return 0.142 + 0.021 * (y - 0.03) / 0.395
	profil = [(0.135, 0.0), (0.140, 0.004), (0.143, 0.012), (0.141, 0.022), (r(0.03), 0.03),
		(r(0.118), 0.118), (r(0.13) + 0.003, 0.13), (r(0.142), 0.142),
		(r(0.308), 0.308), (r(0.32) + 0.003, 0.32), (r(0.332), 0.332),
		(0.163, 0.425), (0.168, 0.429), (0.170, 0.436), (0.167, 0.443), (0.162, 0.444), (0.159, 0.44),
		(0.158, 0.43), (0.138, 0.03), (0.136, 0.016), (0.13, 0.012)]
	m.ajouter(tour(profil, 32, cap_debut=True, cap_fin=True), "poubelle")
	return m.finir(angle_vif=40.0)


def lampe_chevet():
	"""Pied, tige, douille et fil de la lampe ; repère : dessus de la table de nuit."""
	m = Modele("LampeChevet")
	pied = [(0.072, 0.0), (0.075, 0.003), (0.0745, 0.010), (0.068, 0.016), (0.05, 0.024), (0.028, 0.031), (0.016, 0.036), (0.011, 0.042)]
	m.ajouter(tour(pied, 32, cap_debut=True, cap_fin=True), "metal_brut")
	m.ajouter(tube([(0, 0.04, 0), (0, 0.255, 0)], 0.008, 12, 0, False), "metal_brut")
	for y in (0.046, 0.25):
		m.ajouter(cylindre(0.011, 0.008, 14), "metal_brut", (0, y, 0))
	douille = [(0.010, 0.25), (0.017, 0.255), (0.018, 0.262), (0.018, 0.287), (0.016, 0.29)]
	m.ajouter(tour(douille, 16, cap_debut=True, cap_fin=True), "noir")
	for k in range(3):
		a = 2 * math.pi * k / 3 + 0.5
		c, s = math.cos(a), math.sin(a)
		m.ajouter(tube([(0.016 * c, 0.284, 0.016 * s), (0.049 * c, 0.386, 0.049 * s)], 0.0015, 4, 0), "metal_brut")
	m.ajouter(cylindre(0.006, 0.012, 10), "noir", (0.0, 0.032, 0.036))
	m.ajouter(tube([(0, 0.006, -0.068), (0, 0.004, -0.10), (0.04, 0.004, -0.14), (0.04, 0.004, -0.165),
		(0.04, -0.06, -0.168), (0.04, -0.45, -0.17)], 0.0035, 6, 0.02), "noir")
	return m.finir()


def abat_jour():
	m = Modele("AbatJour")
	profil = [(0.112, 0.266), (0.1145, 0.2705), (0.051, 0.3915), (0.0485, 0.3935), (0.046, 0.3905), (0.1065, 0.2705), (0.108, 0.2665)]
	m.ajouter(tour(profil, 32, ferme=True), "abat")
	return m.finir()


def ampoule():
	m = Modele("Ampoule")
	profil = [(0.011, 0.288), (0.016, 0.296), (0.026, 0.312), (0.029, 0.325), (0.027, 0.338), (0.019, 0.348), (0.008, 0.353)]
	m.ajouter(tour(profil, 20, cap_debut=True, cap_fin=True), "ampoule")
	return m.finir(angle_vif=70.0)


# --- Horloge et aiguilles -------------------------------------------------------------------

def horloge():
	"""Repère : centre de l'horloge, cadran tourné vers +Z."""
	m = Modele("Horloge")
	face = (90, 0, 0)  # l'axe des pièces tournées (Y) devient l'axe du cadran (Z)
	boitier = [(0.150, -0.0255), (0.157, -0.0245), (0.1615, -0.018), (0.163, -0.005), (0.163, 0.022), (0.1615, 0.034),
		(0.157, 0.0405), (0.151, 0.0425), (0.1465, 0.041), (0.1452, 0.036), (0.1452, 0.021), (0.13, 0.021), (0.13, -0.0255)]
	m.ajouter(tour(boitier, 48, ferme=True), "metal_brut", rot=face)
	m.ajouter(cylindre(0.1455, 0.0055, 48), "cadran", (0, 0, 0.02375), face)
	m.ajouter(cylindre(0.152, 0.003, 48), "dos_horloge", (0, 0, -0.027), face)
	m.ajouter(boite((0.07, 0.07, 0.022), 0.003), "mouvement", (0, 0, -0.039))
	for k in range(60):
		a = math.radians(k * 6)
		if k % 5 == 0:
			taille, r = (0.0045, 0.011, 0.0012), 0.137
		else:
			taille, r = (0.0018, 0.006, 0.0008), 0.138
		m.ajouter(boite(taille), "noir", (math.sin(a) * r, math.cos(a) * r, 0.0265 + taille[2] / 2), (0, 0, -k * 6))
	m.ajouter(cylindre(0.008, 0.008, 16), "noir", (0, 0, 0.0345), face)
	m.ajouter(tube([(-0.012, 0.115, -0.028), (0, 0.128, -0.031), (0.012, 0.115, -0.028)], 0.0025, 6, 0.01), "metal_brut")
	return m.finir(angle_vif=40.0)


AIGUILLE_HEURES = [(-0.005, -0.016), (0.005, -0.016), (0.0045, 0.0), (0.004, 0.045), (0.0085, 0.057), (0.0, 0.075),
	(-0.0085, 0.057), (-0.004, 0.045), (-0.0045, 0.0)]
AIGUILLE_MINUTES = [(-0.0035, -0.022), (0.0035, -0.022), (0.003, 0.0), (0.0022, 0.10), (0.0, 0.118), (-0.0022, 0.10), (-0.003, 0.0)]


def aiguille(nom, forme, moyeu):
	"""Aiguille plate pointant vers +Y ; repère : axe de l'horloge."""
	m = Modele(nom)
	m.ajouter(plaque(forme, 0.0015), "aiguille")
	m.ajouter(cylindre(moyeu, 0.0015, 16), "aiguille", (0, 0, 0), (90, 0, 0))
	return m.finir(angle_vif=30.0)


# --- Tableau --------------------------------------------------------------------------------

def tableau():
	"""Cadre mouluré autour de la toile (la toile peinte reste dans le jeu, à Z 0,016)."""
	m = Modele("Tableau")
	profil = [(0.0, -0.015), (0.0, 0.008), (0.003, 0.0135), (0.008, 0.0165), (0.013, 0.016), (0.017, 0.012),
		(0.021, 0.0125), (0.025, 0.0175), (0.028, 0.0185), (0.0305, 0.017), (0.031, 0.014), (0.031, -0.006),
		(0.024, -0.006), (0.024, -0.015)]
	m.ajouter(cadre(rect(0, 0, 0.48, 0.38), profil), "bois")
	m.ajouter(boite((0.44, 0.34, 0.004)), "carton", (0, 0, -0.013))
	m.ajouter(tube([(-0.16, 0.09, -0.017), (0.0, 0.135, -0.018), (0.16, 0.09, -0.017)], 0.0012, 4, 0.02), "metal_brut")
	for x in (-0.16, 0.16):
		m.ajouter(cylindre(0.004, 0.006, 8), "metal_brut", (x, 0.09, -0.017), (90, 0, 0))
	return m.finir(angle_vif=45.0)


# --- Panneau électrique, cache, vis, logement du fusible, digicode -------------------------

def panneau():
	"""Boîtier du panneau ; repère : centre du fond, ouverture vers +Z (vers la chambre)."""
	m = Modele("Panneau")
	m.ajouter(boite((0.26, 0.32, 0.012), 0.003), "metal_brut", (0, 0, 0.006))
	bord = [(0.0, 0.0), (0.0, 0.066), (0.004, 0.07), (0.016, 0.07), (0.02, 0.066), (0.02, 0.012), (0.012, 0.004)]
	m.ajouter(cadre(rect(0, 0, 0.26, 0.32), bord), "metal_brut")
	m.ajouter(boite((0.222, 0.282, 0.002)), "fond_panneau", (0, 0, 0.013))
	for y in (-0.085, 0.085):
		m.ajouter(cylindre(0.0045, 0.05, 10), "metal_brut", (-0.117, y, 0.074))
	# gaine vers le plafond et gaine vers le digicode (X +0,45 ici)
	m.ajouter(tube([(0.075, 0.16, 0.022), (0.075, 1.85, 0.022)], 0.011, 10, 0, False), "metal_peint")
	m.ajouter(cylindre(0.016, 0.02, 12), "noir", (0.075, 0.168, 0.022))
	for y in (0.6, 1.1, 1.6):
		m.ajouter(boite((0.03, 0.012, 0.03), 0.002), "metal_brut", (0.075, y, 0.016))
	m.ajouter(tube([(0.13, 0.09, 0.022), (0.362, 0.09, 0.022)], 0.008, 10, 0, False), "metal_peint")
	m.ajouter(cylindre(0.012, 0.016, 12), "noir", (0.138, 0.09, 0.022), (0, 0, 90))
	# câbles jusqu'au logement du fusible
	m.ajouter(tube([(0.075, 0.15, 0.024), (0.075, 0.10, 0.024), (0.02, 0.075, 0.024), (0.0, 0.052, 0.024)], 0.003, 8, 0.02), "cable_r")
	m.ajouter(tube([(0.12, 0.09, 0.019), (0.09, 0.09, 0.019), (0.06, -0.10, 0.019), (0.0, -0.075, 0.021)], 0.003, 8, 0.02), "cable_n")
	return m.finir()


def cache_panneau():
	"""Cache sur charnière ; repère : axe de la charnière (le cache s'étend vers +X)."""
	m = Modele("Cache")
	m.ajouter(boite((0.23, 0.29, 0.012), 0.003), "metal_peint", (0.115, 0, 0.006))
	bourrelet = [(0.0, 0.0), (0.0, 0.0012), (0.003, 0.0018), (0.006, 0.0012), (0.006, 0.0)]
	m.ajouter(cadre(rect(0.115, 0, 0.21, 0.27), bourrelet), "metal_peint", (0, 0, 0.012))
	for y in (-0.03, 0.03):
		m.ajouter(cylindre(0.0045, 0.05, 10), "metal_brut", (-0.002, y, 0.004))
	tri = lambda c: [(-c / 2, -c * 0.433), (0, c * 0.433), (c / 2, -c * 0.433)]
	m.ajouter(plaque(tri(0.056), 0.0004), "noir", (0.115, 0.098, 0.0122))
	m.ajouter(plaque(tri(0.046), 0.0004), "jaune", (0.115, 0.097, 0.0125))
	eclair = [(0.002, 0.011), (-0.005, -0.001), (0.0, -0.001), (-0.003, -0.013), (0.006, 0.002), (0.001, 0.002), (0.005, 0.011)]
	m.ajouter(plaque(eclair, 0.0004), "noir", (0.115, 0.093, 0.0128))
	return m.finir()


def vis():
	"""Vis cruciforme ; repère : centre de la tête, axe Z."""
	m = Modele("Vis")
	tete = [(0.0105, -0.004), (0.011, -0.002), (0.0105, 0.0005), (0.0085, 0.003), (0.005, 0.0042), (0.001, 0.0046)]
	m.ajouter(tour(tete, 20, cap_debut=True, cap_fin=True), "metal_brut", rot=(90, 0, 0))
	m.ajouter(tube([(0, 0, -0.004), (0, 0, -0.016)], 0.0035, 10, 0), "metal_brut")
	for a in (30, 120):
		m.ajouter(boite((0.012, 0.0022, 0.0016)), "noir", (0, 0, 0.0043), (0, 0, a))
	return m.finir(angle_vif=40.0)


def logement():
	m = Modele("Logement")
	m.ajouter(boite((0.05, 0.11, 0.012), 0.002), "socle")
	for y in (0.032, -0.032):
		m.ajouter(boite((0.036, 0.012, 0.0015), 0.0005), "chrome", (0, y, 0.0067))
		for sx in (-1, 1):
			m.ajouter(boite((0.0025, 0.012, 0.022), 0.0008), "chrome", (sx * 0.0165, y, 0.016))
	for y in (-0.048, 0.048):
		m.ajouter(cylindre(0.003, 0.002, 8), "metal_brut", (0, y, 0.006), (90, 0, 0))
	m.ajouter(boite((0.006, 0.04, 0.003)), "repere", (0.03, 0, 0.004))
	return m.finir()


def digicode():
	"""Boîtier du digicode ; repère : centre du fond, face vers +Z."""
	m = Modele("Digicode")
	m.ajouter(boite((0.18, 0.26, 0.035), 0.006), "boitier", (0, 0, 0.0175))
	lisere = [(0.0, 0.0), (0.0, 0.002), (0.002, 0.0035), (0.005, 0.0035), (0.006, 0.0)]
	m.ajouter(cadre(rect(0, 0.085, 0.148, 0.053), lisere), "noir", (0, 0, 0.035))
	m.ajouter(boite((0.14, 0.045, 0.002)), "ecran_fond", (0, 0.085, 0.036))
	m.ajouter(cadre(rect(0, -0.03, 0.152, 0.168), lisere), "noir", (0, 0, 0.035))
	for x in (-0.079, 0.079):
		for y in (-0.122, 0.122):
			m.ajouter(cylindre(0.0045, 0.002, 12), "metal_brut", (x, y, 0.0355), (90, 0, 0))
	m.ajouter(cylindre(0.009, 0.002, 16), "noir", (0.068, 0.118, 0.0355), (90, 0, 0))
	return m.finir()


def touche():
	m = Modele("Touche")
	m.ajouter(boite((0.036, 0.03, 0.01), 0.0032, 10, 2), "touche")
	return m.finir()


# --- Haut-parleur et réglette du néon -------------------------------------------------------

def haut_parleur():
	m = Modele("HautParleur")
	z = 4.8 - 0.04
	m.ajouter(boite((0.24, 0.24, 0.08), 0.008), "hp", (2.8, 2.55, z))
	for k in range(6):
		m.ajouter(boite((0.17, 0.009, 0.004), 0.002), "noir", (2.8, 2.48 + k * 0.028, z - 0.0415))
	for dx in (-0.1, 0.1):
		for dy in (-0.1, 0.1):
			m.ajouter(cylindre(0.005, 0.003, 10), "metal_brut", (2.8 + dx, 2.55 + dy, z - 0.041), (90, 0, 0))
	m.ajouter(tube([(2.88, 2.66, 4.78), (2.88, 2.9, 4.78)], 0.008, 10, 0, False), "metal_peint")
	return m.finir()


def reglette():
	m = Modele("Reglette")
	m.ajouter(boite((1.25, 0.06, 0.18), 0.01), "metal_peint", (2.8, 2.82, 2.4))
	for dz in (-0.086, 0.086):
		m.ajouter(boite((1.24, 0.014, 0.004), 0.0015), "metal_peint", (2.8, 2.786, 2.4 + dz))
	for x in (2.205, 3.395):
		m.ajouter(boite((0.025, 0.05, 0.04), 0.004), "plastique", (x, 2.775, 2.4))
	return m.finir()


# --- Petits objets à prendre (v13) -----------------------------------------------------------
# Repère : centre de l'objet dans scripts/chambre.gd (même centre que sa forme de collision).

def tour_cannele(profil, cotes, cannelures, profondeur, cap_debut=True, cap_fin=True):
	"""Pièce tournée autour de Y, au rayon creusé de cannelures (manche, molette)."""
	boucles = []
	for (r, y) in profil:
		b = []
		for k in range(cotes):
			a = 2 * math.pi * k / cotes
			rr = r * (1.0 - profondeur * max(0.0, math.cos(a * cannelures)) ** 6)
			b.append((rr * math.cos(a), y, rr * math.sin(a)))
		boucles.append(b)
	pos = []
	faces = []
	for b in boucles:
		pos.extend(b)
	for i in range(len(boucles) - 1):
		for k in range(cotes):
			k2 = (k + 1) % cotes
			faces.append([i * cotes + k, i * cotes + k2, (i + 1) * cotes + k2, (i + 1) * cotes + k])
	if cap_debut:
		faces.append(list(range(cotes)))
	if cap_fin:
		faces.append([(len(boucles) - 1) * cotes + k for k in range(cotes)])
	return pos, faces


def tore(R, r, cotes=24, section=8):
	"""Anneau couché dans le plan XZ (axe Y)."""
	prof = [(R + r * math.cos(2 * math.pi * k / section), r * math.sin(2 * math.pi * k / section)) for k in range(section)]
	return tour(prof, cotes, ferme=True)


def pile():
	"""Pile AA ; repère : centre, axe Y, borne + en haut."""
	m = Modele("Pile")
	r = 0.0079
	m.ajouter(tour([(r - 0.0013, -0.0285), (r - 0.0003, -0.0282), (r, -0.0272), (r, 0.0078)], 28, cap_debut=True), "pile_verte")
	m.ajouter(tour([(r, 0.0078), (r, 0.0268), (r - 0.0003, 0.0278), (r - 0.0013, 0.0281)], 28, cap_fin=True), "pile_noire")
	m.ajouter(tour([(r + 0.00012, 0.0074), (r + 0.00012, 0.0082)], 28), "pile_or")
	m.ajouter(cylindre(0.0058, 0.0008, 24), "chrome", (0, 0.0284, 0))
	m.ajouter(tour([(0.0027, 0.0287), (0.0027, 0.0297), (0.0022, 0.0302), (0.0008, 0.0303)], 16, cap_fin=True), "chrome")
	m.ajouter(cylindre(0.0062, 0.0006, 24), "chrome", (0, -0.0287, 0))
	return m.finir(angle_vif=35.0)


def cle():
	"""Clé de tiroir à plat ; repère : centre de la lame, la tête vers -X."""
	m = Modele("Cle")
	tete = [(0.0052, -0.0011), (0.0145, -0.0011), (0.0155, -0.0004), (0.0155, 0.0004), (0.0145, 0.0011), (0.0052, 0.0011)]
	m.ajouter(tour(tete, 32, ferme=True), "laiton", (-0.045, 0, 0))
	m.ajouter(boite((0.007, 0.0028, 0.013), 0.0009), "laiton", (-0.0285, 0, 0))
	lame = [(-0.026, -0.0036), (0.030, -0.0036), (0.0355, -0.0012), (0.0355, 0.0014), (0.0335, 0.0042),
		(0.0295, 0.0024), (0.0262, 0.0045), (0.0222, 0.0026), (0.019, 0.0046), (0.015, 0.003),
		(0.0115, 0.0046), (0.0075, 0.0029), (0.0042, 0.0046), (0.001, 0.0036), (-0.026, 0.0036)]
	m.ajouter(plaque(lame, 0.0022), "laiton", (0, 0, 0), (90, 0, 0), False)
	m.ajouter(boite((0.05, 0.0004, 0.0012)), "laiton_sombre", (0.004, 0.00112, -0.0008))
	m.ajouter(tore(0.009, 0.0008, 28, 8), "chrome", (-0.0545, 0, 0), (90, 0, 0))
	return m.finir(angle_vif=35.0)


def tournevis():
	"""Tournevis cruciforme ; repère : milieu du manche, la pointe vers -Z (à 16 cm)."""
	m = Modele("Tournevis")
	axe = (90, 0, 0)  # Y des pièces tournées -> Z
	manche = [(0.0062, -0.050), (0.0088, -0.048), (0.0102, -0.041), (0.0128, -0.030), (0.0138, -0.012),
		(0.0138, 0.042), (0.0131, 0.056), (0.0112, 0.0635), (0.007, 0.0665), (0.0025, 0.0672)]
	m.ajouter(tour_cannele(manche, 48, 6, 0.12), "manche", rot=axe)
	m.ajouter(tour([(0.0064, -0.0565), (0.0066, -0.0545), (0.0066, -0.0505), (0.0062, -0.0495)], 20, cap_debut=True, cap_fin=True), "chrome", rot=axe)
	m.ajouter(tube([(0, 0, -0.055), (0, 0, -0.1485)], 0.0032, 12, 0), "chrome")

	def effiler(x, y, z):
		t = min(1.0, max(0.0, (-0.1485 - z) / 0.0115))
		k = 1.0 - 0.78 * t
		return x * k, y * k, z

	for a in (45, 135):
		m.ajouter(boite((0.0064, 0.0016, 0.0115), 0.0003, 0.004, 1, effiler), "chrome", (0, 0, -0.15425), (0, 0, a))
	m.ajouter(tour([(0.0032, -0.1485), (0.0014, -0.159), (0.0004, -0.160)], 12, cap_fin=True), "chrome", rot=axe)
	m.ajouter(cylindre(0.0045, 0.0012, 16), "noir", (0, 0, 0.0676), axe)
	return m.finir(angle_vif=35.0)


def fusible():
	"""Cartouche fusible ; repère : centre, axe Y."""
	m = Modele("Fusible")
	m.ajouter(tour([(0.0128, -0.0235), (0.0128, 0.0235)], 28), "fusible_corps")
	capot = [(0.0128, 0.0225), (0.0141, 0.0232), (0.0144, 0.025), (0.0144, 0.0355), (0.0136, 0.0372), (0.0052, 0.0372)]
	for rot in ((0, 0, 0), (0, 0, 180)):
		m.ajouter(tour(capot, 28, cap_fin=True), "laiton", (0, 0, 0), rot)
		m.ajouter(tour([(0.0042, 0.0370), (0.0042, 0.0392), (0.0034, 0.0399)], 16, cap_fin=True), "laiton", (0, 0, 0), rot)
	m.ajouter(boite((0.0022, 0.03, 0.0075), 0.0007), "repere", (0.0128, 0, 0))
	return m.finir(angle_vif=35.0)


def lampe_uv():
	"""Lampe d'inspection UV ; repère : celui de LampeUV (axe Z, la lentille vers -Z)."""
	m = Modele("LampeUV")
	axe = (90, 0, 0)
	corps = [(0.006, 0.0945), (0.0185, 0.0945), (0.0222, 0.091), (0.0225, 0.086), (0.0222, 0.03), (0.0221, -0.052)]
	m.ajouter(tour(corps, 36, cap_debut=True), "lampe_corps", rot=axe)
	tete = [(0.0221, -0.052), (0.0245, -0.060), (0.0292, -0.069), (0.0318, -0.0745), (0.0326, -0.078),
		(0.0326, -0.1045), (0.0313, -0.1085), (0.0265, -0.1085), (0.0263, -0.1025)]
	m.ajouter(tour(tete, 36, cap_fin=True), "lampe_tete", rot=axe)
	m.ajouter(cylindre(0.0255, 0.0006, 32), "chrome", (0, 0, -0.1031), axe)
	m.ajouter(tour_cannele([(0.0229, 0.058), (0.0229, 0.086)], 48, 24, 0.05, False, False), "caoutchouc", rot=axe)
	m.ajouter(boite((0.011, 0.004, 0.016), 0.0017), "caoutchouc", (0, 0.0222, 0.036))
	m.ajouter(tore(0.0062, 0.0011, 16, 6), "metal_brut", (0, 0.0, 0.1), (0, 0, 90))
	return m.finir(angle_vif=35.0)


def _bombe(hx, hy, hz, creux):
	"""Dessus légèrement affaissé au milieu (carton, linge)."""
	def f(x, y, z):
		if y > 0:
			y -= creux * (1 - (x / hx) ** 2) * (1 - (z / hz) ** 2)
		return x, y, z
	return f


def carton(nom, taille, mat):
	"""Carton fermé, rabats au ruban adhésif ; repère : centre."""
	m = Modele(nom)
	hx, hy, hz = taille[0] / 2, taille[1] / 2, taille[2] / 2
	creux = 0.0025
	m.ajouter(boite(taille, 0.0035, 0.07, 2, _bombe(hx, hy, hz, creux)), mat)
	# Ruban adhésif sur la fente des rabats (le long de X), qui redescend sur les côtés
	m.ajouter(boite((taille[0] + 0.0016, 0.0007, 0.05), 0.0, 0.05, 1, _bombe(hx + 0.0008, 0.00035, 0.025, creux)), "scotch", (0, hy + 0.0002, 0))
	for s in (-1, 1):
		m.ajouter(boite((0.0007, 0.07, 0.05)), "scotch", (s * (hx + 0.00035), hy - 0.035, 0))
	# Arêtes des rabats
	for s in (-1, 1):
		m.ajouter(boite((taille[0] * 0.98, 0.0012, 0.0012)), "carton_ombre", (0, hy - 0.0004, s * (hz - 0.002)))
	return m.finir(angle_vif=40.0)


def boite_petite():
	"""Petite boîte en carton à couvercle (tiroir du bas) ; 12 x 6 x 9 cm."""
	m = Modele("BoitePetite")
	m.ajouter(boite((0.116, 0.056, 0.086), 0.002), "carton_clair", (0, -0.002, 0))
	m.ajouter(boite((0.12, 0.022, 0.09), 0.0025, 0.03, 2, _bombe(0.06, 0.011, 0.045, 0.001)), "carton_clair", (0, 0.019, 0))
	m.ajouter(boite((0.121, 0.0012, 0.091)), "carton_ombre", (0, 0.0085, 0))
	return m.finir(angle_vif=40.0)


def flacon():
	"""Flacon de pharmacie en verre brun, bouchon blanc ; repère : centre, 11 cm de haut."""
	m = Modele("Flacon")
	verre = [(0.0185, -0.055), (0.0232, -0.0545), (0.0245, -0.0515), (0.0245, 0.018), (0.0228, 0.027), (0.0165, 0.0335),
		(0.0112, 0.0365), (0.0106, 0.0405)]
	m.ajouter(tour(verre, 32, cap_debut=True, cap_fin=True), "flacon")
	m.ajouter(tour([(0.0247, -0.030), (0.0247, 0.012)], 32), "etiquette")
	bouchon = [(0.0126, 0.0385), (0.0131, 0.0395), (0.0131, 0.0538), (0.0122, 0.055), (0.004, 0.0552)]
	m.ajouter(tour_cannele(bouchon, 48, 24, 0.04, True, True), "bouchon")
	return m.finir(angle_vif=40.0)


def livre(nom, taille, couv):
	"""Livre relié à plat ; repère : centre, dos vers -X."""
	m = Modele(nom)
	w, h, d = taille
	ep = 0.0028
	m.ajouter(boite((w - 0.006, h - 2 * ep + 0.0004, d - 0.007), 0.0006), "pages", (0.0015, 0, 0))
	for s in (-1, 1):
		m.ajouter(boite((w - 0.002, ep, d), 0.0009), couv, (0.001, s * (h / 2 - ep / 2), 0))
	m.ajouter(boite((0.0045, h, d), 0.0019), couv, (-w / 2 + 0.00225, 0, 0))
	for z in (-d * 0.36, d * 0.36):
		m.ajouter(boite((0.005, h - 0.001, 0.003), 0.001), "pile_or", (-w / 2 + 0.0022, 0, z))
	return m.finir(angle_vif=40.0)


def carnet():
	"""Carnet à couverture souple et élastique ; 10 x 1,2 x 15 cm."""
	m = Modele("Carnet")
	m.ajouter(boite((0.096, 0.0094, 0.144), 0.0006), "pages", (0.001, 0, 0))
	for s in (-1, 1):
		m.ajouter(boite((0.1, 0.0013, 0.15), 0.0005), "carnet", (0, s * 0.00535, 0))
	m.ajouter(boite((0.003, 0.012, 0.15), 0.0012), "carnet", (-0.0485, 0, 0))
	x = 0.036
	m.ajouter(boite((0.006, 0.0006, 0.151)), "noir", (x, 0.0063, 0))
	m.ajouter(boite((0.006, 0.0006, 0.151)), "noir", (x, -0.0063, 0))
	for s in (-1, 1):
		m.ajouter(boite((0.006, 0.0132, 0.0006)), "noir", (x, 0, s * 0.0756))
	return m.finir(angle_vif=40.0)


def gobelet():
	"""Gobelet émaillé, bord bleu, anse vers +X ; repère : centre, 9 cm de haut."""
	m = Modele("Gobelet")
	profil = [(0.030, -0.045), (0.0345, -0.0447), (0.0362, -0.0425), (0.0372, 0.043), (0.0352, 0.043), (0.0344, -0.0395),
		(0.0300, -0.0405)]
	m.ajouter(tour(profil, 32, cap_debut=True, cap_fin=True), "email")
	m.ajouter(tore(0.0362, 0.0015, 32, 6), "email_bord", (0, 0.0438, 0))
	m.ajouter(tour([(0.0349, -0.0452), (0.0349, -0.0438)], 32), "email_bord")
	m.ajouter(tube([(0.036, 0.029, 0), (0.051, 0.027, 0), (0.054, 0.004, 0), (0.049, -0.018, 0), (0.036, -0.022, 0)], 0.0036, 10, 0.012), "email")
	for (a, y, rr) in ((30, 0.01, 0.0035), (205, -0.02, 0.0025)):
		ang = math.radians(a)
		m.ajouter(cylindre(rr, 0.0006, 12), "email_eclat", (math.cos(ang) * 0.0371, y, math.sin(ang) * 0.0371), (0, -a, 90))
	return m.finir(angle_vif=40.0)


def serviette():
	"""Serviette pliée posée sur la tranche ; 4 x 32 x 22 cm, liseré rouge en bas."""
	m = Modele("Serviette")

	def molle(x, y, z):
		t = (y + 0.16) / 0.32
		x *= 1.0 + 0.10 * math.sin(math.pi * t) + 0.04 * math.sin(z * 40)
		return x, y, z

	m.ajouter(boite((0.04, 0.32, 0.22), 0.012, 0.04, 2, molle), "serviette")
	for s in (-1, 1):
		m.ajouter(boite((0.0012, 0.02, 0.214), 0.0004, 0.05, 1, molle), "lisere", (s * 0.0218, -0.1, 0))
	m.ajouter(boite((0.03, 0.002, 0.216), 0.001), "serviette_pli", (0, -0.159, 0))
	return m.finir(angle_vif=50.0)


def linge_plie():
	"""Trois vêtements pliés empilés ; 30 x 8 x 30 cm."""
	m = Modele("LingePlie")
	couches = ((-0.027, "tissu_fonce", 0.0, 0.004, -2.0), (0.0, "blouse", 0.004, -0.003, 3.0), (0.026, "tissu", -0.003, 0.002, -1.0))
	for (y, mat, dx, dz, a) in couches:
		def gonfle(x, yy, z):
			if yy > 0:
				yy += 0.003 * (1 - (x / 0.145) ** 2) * (1 - (z / 0.145) ** 2)
			return x, yy, z
		m.ajouter(boite((0.288, 0.024, 0.288), 0.009, 0.07, 2, gonfle), mat, (dx, y, dz), (0, a, 0))
		m.ajouter(boite((0.006, 0.026, 0.27), 0.003), mat, (dx - 0.142, y, dz), (0, a, 0))
	return m.finir(angle_vif=50.0)


def papier_froisse():
	"""Boule de papier froissé ; environ 9 cm."""
	import random
	m = Modele("PapierFroisse")
	bm = bmesh.new()
	bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1.0)
	alea = random.Random(17)
	pos = []
	for v in bm.verts:
		k = 1.0 + alea.uniform(-0.22, 0.16)
		p = v.co
		pos.append((p.x * 0.045 * k, p.z * 0.04 * k, -p.y * 0.045 * k))
	faces = [[v.index for v in f.verts] for f in bm.faces]
	bm.free()
	m.ajouter((pos, faces), "papier", lisse=False)
	return m.finir(angle_vif=20.0)


# --- Gags (v14) : repas douteux, flaque, grosse boîte sur l'armoire -------------------------

def _bosses(rayon, nb, graine, ecrase=0.6, subdiv=1):
	"""Petits morceaux irréguliers (icosphère bosselée, aplatie en hauteur)."""
	import random
	alea = random.Random(graine)
	bm = bmesh.new()
	bmesh.ops.create_icosphere(bm, subdivisions=subdiv, radius=1.0)
	base = [(v.co.x, v.co.z, -v.co.y) for v in bm.verts]
	faces = [[v.index for v in f.verts] for f in bm.faces]
	bm.free()
	morceaux = []
	for _ in range(nb):
		k = [1.0 + alea.uniform(-0.25, 0.2) for _ in base]
		r = rayon * alea.uniform(0.7, 1.15)
		pos = [(x * r * k[i], y * r * ecrase * k[i], z * r * k[i]) for i, (x, y, z) in enumerate(base)]
		morceaux.append((pos, faces))
	return morceaux


def _nappe(rayon_de, hauteur_de, anneaux_nb, cotes):
	"""Surface en disque (vue de dessus) : rayon_de(angle) donne le bord, hauteur_de(r, angle, bord) la hauteur."""
	pos = [(0.0, hauteur_de(0.0, 0.0, 1.0), 0.0)]
	for i in range(1, anneaux_nb + 1):
		for k in range(cotes):
			a = 2 * math.pi * k / cotes
			bord = rayon_de(a)
			r = bord * i / anneaux_nb
			pos.append((r * math.cos(a), hauteur_de(r, a, bord), r * math.sin(a)))
	faces = []
	for k in range(cotes):
		faces.append([0, 1 + (k + 1) % cotes, 1 + k])
	for i in range(anneaux_nb - 1):
		for k in range(cotes):
			k2 = (k + 1) % cotes
			a0 = 1 + i * cotes
			a1 = 1 + (i + 1) * cotes
			faces.append([a0 + k, a0 + k2, a1 + k2, a1 + k])
	return pos, faces


def plateau_repas():
	"""Plateau de cantine avec un petit pain rassis, une cuillère, une serviette en papier
	et une mouche posée sur le pain ; repère : centre du dessous du plateau (le bol est à part)."""
	m = Modele("PlateauRepas")
	a, b = 0.13, 0.18
	boucles = [superellipse(a - 0.012, b - 0.012, 5, 0.0), superellipse(a - 0.002, b - 0.002, 5, 0.014),
		superellipse(a, b, 5, 0.0172), superellipse(a - 0.0035, b - 0.0035, 5, 0.018),
		superellipse(a - 0.0075, b - 0.0075, 5, 0.0165), superellipse(a - 0.011, b - 0.011, 5, 0.005)]
	m.ajouter(anneaux(boucles, fermer_bas=True, fermer_haut=True), "plateau")
	# Petit pain rassis, une entaille sur le dessus
	profil = [(0.0, -0.0001), (0.024, 0.0), (0.031, 0.006), (0.032, 0.016), (0.027, 0.028), (0.016, 0.035), (0.0, 0.037)]

	def allonger(x, y, z):
		return x * 1.45, y, z * 0.95

	pos, faces = tour(profil, 28)
	pos = [allonger(*p) for p in pos]
	m.ajouter((pos, faces), "pain", (-0.045, 0.005, 0.095))
	m.ajouter(boite((0.05, 0.004, 0.007), 0.0015), "pain_mie", (-0.045, 0.0405, 0.095), (0, 0, 4))
	# Mouche sur le pain
	m.ajouter(boite((0.0065, 0.0032, 0.0036), 0.0015), "mouche", (-0.03, 0.0405, 0.104), (0, 30, 0))
	m.ajouter(boite((0.0028, 0.003, 0.003), 0.0012), "mouche", (-0.0262, 0.0408, 0.1062), (0, 30, 0))
	for s in (-1, 1):
		m.ajouter(boite((0.0055, 0.0004, 0.0026), 0.0), "aile", (-0.0322, 0.0425, 0.104 + s * 0.0028), (0, 30 + s * 25, 0), False)
	# Serviette en papier pliée, cuillère posée dessus
	m.ajouter(boite((0.075, 0.003, 0.125), 0.001), "papier", (0.068, 0.0065, 0.07), (0, 4, 0))
	m.ajouter(tube([(0.068, 0.0095, 0.01), (0.069, 0.0105, 0.07), (0.07, 0.0135, 0.115)], 0.0028, 8, 0.03), "metal_brut")
	cuilleron = [(0.0, -0.004), (0.010, -0.0032), (0.0155, -0.001), (0.017, 0.001), (0.0165, 0.0016), (0.0, 0.0002)]
	pos, faces = tour(cuilleron, 20, ferme=True)
	pos = [(x * 0.8, y, z * 1.25) for (x, y, z) in pos]
	m.ajouter((pos, faces), "metal_brut", (0.07, 0.013, 0.003))
	return m.finir(angle_vif=40.0)


def bol_repas():
	"""Bol de cantine en mélamine ; repère : centre (5,5 cm de haut), comme sa forme de collision."""
	m = Modele("BolRepas")
	profil = [(0.030, -0.0275), (0.036, -0.0275), (0.040, -0.022), (0.056, 0.0), (0.065, 0.022), (0.0665, 0.0265),
		(0.0655, 0.0278), (0.0636, 0.0274), (0.0618, 0.022), (0.053, 0.0), (0.038, -0.019), (0.030, -0.0215)]
	m.ajouter(tour(profil, 40, cap_debut=True, cap_fin=True), "bol")
	m.ajouter(tour([(0.0654, 0.0225), (0.0664, 0.0255)], 40), "bol_bord")
	# Restes collés au fond (cachés sous le ragoût tant qu'il est là)
	m.ajouter(_nappe(lambda a: 0.026 * (1 + 0.15 * math.sin(3 * a + 1.0)), lambda r, a, b: -0.0206 + 0.0004 * (1 - r / b), 2, 24), "ragout")
	return m.finir(angle_vif=40.0)


def ragout():
	"""Le ragoût gris dans le bol : nappe grasse, morceaux douteux, deux pois et un bout d'os."""
	import random
	m = Modele("Ragout")
	alea = random.Random(14)
	bosses = [(alea.uniform(0, 6.28), alea.uniform(0.0, 0.045), alea.uniform(0.0012, 0.0025)) for _ in range(9)]

	def hauteur(r, a, bord):
		h = 0.0095
		for (ab, rb, hb) in bosses:
			dx = r * math.cos(a) - rb * math.cos(ab)
			dz = r * math.sin(a) - rb * math.sin(ab)
			h += hb * math.exp(-(dx * dx + dz * dz) / 0.00012)
		return h - 0.002 * (r / 0.057) ** 4

	m.ajouter(_nappe(lambda a: 0.0572, hauteur, 6, 36), "ragout")
	for i, (pos, faces) in enumerate(_bosses(0.011, 6, 3, 0.6, 2)):
		ang = 2.4 * i + 0.3
		rr = 0.012 + 0.032 * ((i * 0.37) % 1.0)
		m.ajouter((pos, faces), "ragout_morceau", (rr * math.cos(ang), 0.0115, rr * math.sin(ang)), (0, i * 47, 0))
	for (x, z) in ((0.02, -0.018), (-0.026, 0.012)):
		m.ajouter(tour([(0.0, -0.0042), (0.0032, -0.0028), (0.0042, 0.0), (0.0032, 0.0028), (0.0, 0.0042)], 10), "ragout_vert", (x, 0.0118, z))
	# Un bout d'os qui dépasse, renflé aux deux bouts
	a_os, b_os = (0.008, 0.009, 0.03), (0.022, 0.024, 0.04)
	m.ajouter(tube([a_os, b_os], 0.0032, 8, 0), "os")
	for c in (a_os, b_os):
		m.ajouter(tour([(0.0, -0.0042), (0.0038, -0.0025), (0.0048, 0.0), (0.0038, 0.0025), (0.0, 0.0042)], 10), "os", c)
	for (x, z, r) in ((-0.03, -0.02, 0.006), (0.0, 0.035, 0.004), (0.035, -0.03, 0.005)):
		m.ajouter(cylindre(r, 0.0006, 14), "gras", (x, hauteur(math.hypot(x, z), math.atan2(z, x), 0.057) + 0.0003, z))
	return m.finir(angle_vif=60.0)


def flaque():
	"""Flaque de vomi sur le sol (on y retrouve les pois) ; repère : centre, posée sur le sol (y = 0)."""
	import random
	m = Modele("Flaque")
	alea = random.Random(5)
	ph = [alea.uniform(0, 6.28) for _ in range(4)]

	def bord(a):
		return 0.17 * (1 + 0.20 * math.sin(3 * a + ph[0]) + 0.11 * math.sin(5 * a + ph[1]) + 0.05 * math.sin(9 * a + ph[2]))

	def hauteur(r, a, b):
		t = min(1.0, r / b)
		return 0.0012 + 0.0045 * (1 - t * t) ** 0.7 + 0.0007 * math.sin(7 * a + 13 * r + ph[3])

	m.ajouter(_nappe(bord, hauteur, 7, 48), "vomi")
	for i, (pos, faces) in enumerate(_bosses(0.012, 9, 8, 0.55)):
		ang = 2.1 * i + 0.4
		rr = 0.02 + 0.09 * ((i * 0.41) % 1.0)
		m.ajouter((pos, faces), "vomi_morceau", (rr * math.cos(ang), 0.004, rr * math.sin(ang)), (0, i * 33, 0))
	for (x, z) in ((0.05, 0.03), (-0.07, -0.02)):
		m.ajouter(tour([(0.0, -0.0042), (0.0032, -0.0028), (0.0042, 0.0), (0.0032, 0.0028), (0.0, 0.0042)], 10), "ragout_vert", (x, 0.0055, z))
	for k in range(5):
		a = alea.uniform(0, 6.28)
		d = bord(a) + alea.uniform(0.03, 0.08)
		r = alea.uniform(0.008, 0.018)
		m.ajouter(_nappe(lambda _a, r=r: r, lambda rr, _a, b: 0.0008 + 0.002 * (1 - min(1.0, rr / b) ** 2), 2, 16), "vomi",
			(d * math.cos(a), 0.0, d * math.sin(a)))
	return m.finir(angle_vif=70.0)


def carton_lourd():
	"""Gros carton d'archives, flancs gonflés par le poids, poignées découpées à l'ouest et à l'est ;
	repère : centre (42 x 28 x 40 cm)."""
	m = Modele("CartonLourd")
	hx, hy, hz = 0.21, 0.14, 0.20

	def gonfle(x, y, z):
		k = (1 - (y / hy) ** 2) * (1 - (z / hz) ** 2)
		x += math.copysign(0.006 * max(0.0, k), x)
		if y > 0:
			y -= 0.004 * (1 - (x / hx) ** 2) * (1 - (z / hz) ** 2)
		return x, y, z

	m.ajouter(boite((2 * hx, 2 * hy, 2 * hz), 0.004, 0.06, 2, gonfle), "carton_lourd")
	m.ajouter(boite((0.05, 0.0007, 2 * hz + 0.0016), 0.0, 0.05, 1, _bombe(0.025, 0.00035, hz + 0.0008, 0.004)), "scotch", (0, hy + 0.0002, 0))
	for s in (-1, 1):
		m.ajouter(boite((0.05, 0.07, 0.0007)), "scotch", (0, hy - 0.035, s * (hz + 0.00035)))
		m.ajouter(boite((2 * hx * 0.98, 0.0012, 0.0012)), "carton_ombre", (0, hy - 0.0004, s * 0.002))
	poignee = [(0.034 * math.cos(2 * math.pi * k / 20), 0.011 * math.sin(2 * math.pi * k / 20)) for k in range(20)]
	for s in (-1, 1):
		m.ajouter(plaque(poignee, 0.0012), "noir", (s * (hx + 0.0004), 0.07, 0), (0, 90, 0), False)
	return m.finir(angle_vif=40.0)


# --- Gags (v16) : sonnette d'appel, croisillons du robinet, poulet en caoutchouc ----------------

def croisillon():
	"""Croisillon de robinet ; repère : moyeu, axe X (la tige sort du mur vers -X)."""
	m = Modele("Croisillon")
	m.ajouter(tube([(0.0, -0.025, 0.0), (0.0, 0.025, 0.0)], 0.0045, 8, 0), "chrome")
	m.ajouter(tube([(0.0, 0.0, -0.025), (0.0, 0.0, 0.025)], 0.0045, 8, 0), "chrome")
	for (y, z) in ((-0.025, 0), (0.025, 0), (0, -0.025), (0, 0.025)):
		m.ajouter(tour([(0.0, -0.0055), (0.004, -0.004), (0.0055, 0.0), (0.004, 0.004), (0.0, 0.0055)], 10), "chrome", (0.0, y, z))
	m.ajouter(cylindre(0.008, 0.012, 14), "chrome", (0.0015, 0, 0), (0, 0, 90))
	return m.finir(angle_vif=40.0)


def boitier_appel():
	"""Boîtier d'appel au mur (repère : centre du dos, contre le mur ouest, face vers +X)."""
	m = Modele("BoitierAppel")
	m.ajouter(boite((0.03, 0.15, 0.10), 0.006), "plastique", (0.015, 0, 0))
	m.ajouter(cylindre(0.031, 0.006, 28), "boitier", (0.031, -0.015, 0), (0, 0, 90))
	m.ajouter(tour([(0.0, 0.0), (0.006, 0.0), (0.008, 0.003), (0.006, 0.006), (0.0, 0.007)], 16), "verre_orange", (0.03, 0.05, 0), (0, 0, -90))
	m.ajouter(boite((0.002, 0.018, 0.07), 0.0008), "etiquette", (0.031, -0.058, 0))
	# Le cordon qui descend vers le lit
	m.ajouter(tube([(0.02, -0.075, 0.03), (0.03, -0.16, 0.035), (0.05, -0.3, 0.05), (0.12, -0.45, 0.08)], 0.0035, 8, 0.04), "cable_n")
	return m.finir(angle_vif=40.0)


def bouton_appel():
	"""Gros bouton rouge du boîtier ; repère : base du bouton, face vers +X."""
	m = Modele("BoutonAppel")
	m.ajouter(tour([(0.0, 0.0), (0.022, 0.0), (0.023, 0.006), (0.021, 0.013), (0.014, 0.018), (0.0, 0.0195)], 28, cap_debut=True), "rouge_appel", (0, 0, 0), (0, 0, -90))
	return m.finir(angle_vif=40.0)


def poulet():
	"""Poulet en caoutchouc debout sur ses pattes ; repère : milieu du corps, le bec vers -X, environ 30 cm."""
	m = Modele("Poulet")
	ellipsoide = [(0.0, -1.0), (0.5, -0.87), (0.87, -0.5), (1.0, 0.0), (0.87, 0.5), (0.5, 0.87), (0.0, 1.0)]

	def couche(pos, sx, sy, sz):
		# pièce tournée autour de Y -> allongée le long de X
		return [(y * sx, x * sy, z * sz) for (x, y, z) in pos]

	# Corps fin et allongé, la queue relevée
	profil = [(0.0, -0.09), (0.015, -0.085), (0.024, -0.065), (0.029, -0.035), (0.03, 0.0), (0.027, 0.035), (0.02, 0.06), (0.012, 0.075), (0.0, 0.08)]
	pos, faces = tour(profil, 24)
	pos = [(y, x * 0.95 + 0.3 * max(0.0, y - 0.02), z * 0.85) for (x, y, z) in pos]
	m.ajouter((pos, faces), "jaune_poulet", (0.02, 0, 0))
	# Ailes collées au corps
	pos, faces = tour(ellipsoide, 16)
	for s_ in (-1, 1):
		m.ajouter((couche(pos, 0.045, 0.017, 0.007), faces), "jaune_poulet", (0.01, 0.006, s_ * 0.022), (0, s_ * 6, -8))
	# Long cou, tête
	m.ajouter(tube([(-0.055, 0.0, 0.0), (-0.1, 0.008, 0.0), (-0.14, 0.024, 0.001), (-0.165, 0.042, 0.002)], 0.0105, 12, 0.04), "jaune_poulet")
	m.ajouter((couche(pos, 0.019, 0.017, 0.016), faces), "jaune_poulet", (-0.172, 0.047, 0.002))
	# Bec ouvert (il crie), crête, barbillon
	for (a, dy) in ((8, 0.004), (-18, -0.002)):
		m.ajouter(tour([(0.006, 0.0), (0.004, 0.009), (0.0, 0.019)], 10, cap_debut=True), "orange_bec", (-0.187, 0.046 + dy, 0.002), (0, 0, 90 + a))
	crete = [(-0.018, 0.0), (-0.015, 0.011), (-0.009, 0.005), (-0.004, 0.015), (0.0, 0.006), (0.005, 0.014), (0.01, 0.005), (0.015, 0.009), (0.018, 0.0)]
	m.ajouter(plaque(crete, 0.005), "rouge_appel", (-0.17, 0.062, 0.002), (0, 0, 12))
	m.ajouter((couche(pos, 0.006, 0.009, 0.004), faces), "rouge_appel", (-0.183, 0.03, 0.002))
	# Yeux
	for s_ in (-1, 1):
		m.ajouter(cylindre(0.0038, 0.002, 12), "noir", (-0.176, 0.051, 0.002 + s_ * 0.0155), (90, 0, 0))
	# Pattes raides, orange
	for dz in (-0.012, 0.012):
		m.ajouter(tube([(0.015, -0.018, dz), (0.028, -0.055, dz * 1.4), (0.032, -0.075, dz * 1.6)], 0.0035, 8, 0.02), "orange_bec")
		for a in (-30, 0, 30):
			ang = math.radians(a)
			m.ajouter(tube([(0.032, -0.075, dz * 1.6), (0.032 - 0.02 * math.cos(ang), -0.077, dz * 1.6 + 0.02 * math.sin(ang))], 0.0026, 6, 0), "orange_bec")
	return m.finir(angle_vif=50.0)

# --- Fabrication ---------------------------------------------------------------------------

def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	for fabrique in (lit, matelas, couverture, oreiller, table_de_nuit, tiroir, armoire,
			lambda: porte_armoire("PorteArmoireNord", 1.0), lambda: porte_armoire("PorteArmoireSud", -1.0),
			vetements, lavabo, bureau, chaise,
			porte, cadre_porte, fenetre, radiateur, poubelle, lampe_chevet, abat_jour, ampoule, horloge,
			lambda: aiguille("AiguilleHeures", AIGUILLE_HEURES, 0.008),
			lambda: aiguille("AiguilleMinutes", AIGUILLE_MINUTES, 0.0065),
			tableau, panneau, cache_panneau, vis, logement, digicode, touche, haut_parleur, reglette,
			pile, cle, tournevis, fusible, lampe_uv,
			lambda: carton("Carton1", (0.3, 0.22, 0.28), "carton_clair"), lambda: carton("Carton2", (0.25, 0.18, 0.3), "carton_fonce"),
			boite_petite, flacon,
			lambda: livre("Livre1", (0.15, 0.035, 0.22), "livre1"), lambda: livre("Livre2", (0.14, 0.03, 0.2), "livre2"),
			carnet, gobelet, serviette, linge_plie, papier_froisse,
			plateau_repas, bol_repas, ragout, flaque, carton_lourd,
			croisillon, boitier_appel, bouton_appel, poulet):
		fabrique()
	os.makedirs(os.path.dirname(SORTIE), exist_ok=True)
	bpy.ops.export_scene.gltf(
		filepath=SORTIE, export_format="GLB", export_yup=True, export_apply=True,
		export_normals=True, export_texcoords=False, export_tangents=False,
		export_materials="EXPORT", export_cameras=False, export_animations=False,
		export_extras=False, export_vertex_color="NONE")
	total = 0
	for obj in bpy.context.scene.objects:
		n = sum(len(p.vertices) - 2 for p in obj.data.polygons)
		total += n
		print("%-18s %6d triangles" % (obj.name, n))
	print("total %d triangles -> %s" % (total, SORTIE))


if __name__ == "__main__":
	main()
