# Fabrique les meubles de la chambre 17 en 3D (modèles faits par le projet, sans droits tiers).
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/meubles.py
# Résultat : modeles/meubles.glb, un objet par meuble ou par pièce mobile.
#
# Les coordonnées sont écrites comme dans Godot (X vers l'est, Y vers le haut, Z vers le sud),
# en mètres, avec les mêmes cotes que scripts/chambre.gd :
#   - meubles fixes : coordonnées de la chambre (ajoutés tels quels au décor) ;
#   - pièces mobiles (matelas, tiroirs, portes, chaise...) : autour de leur point d'attache.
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
		m.ajouter(tube([(5.528, 0.925, cz + dz), (5.528, 0.975, cz + dz)], 0.0045, 8, 0), "chrome")
		m.ajouter(tube([(5.528, 0.95, cz + dz - 0.025), (5.528, 0.95, cz + dz + 0.025)], 0.0045, 8, 0), "chrome")
		m.ajouter(cylindre(0.006, 0.004, 10), "noir" if dz < 0 else "chrome", (5.524, 0.95, cz + dz), (0, 0, 90))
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


# --- Fabrication ---------------------------------------------------------------------------

def main():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	for fabrique in (lit, matelas, couverture, oreiller, table_de_nuit, tiroir, armoire,
			lambda: porte_armoire("PorteArmoireNord", 1.0), lambda: porte_armoire("PorteArmoireSud", -1.0),
			vetements, lavabo, bureau, chaise):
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
