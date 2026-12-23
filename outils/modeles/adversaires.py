# Fabrique les deux adversaires du sous-sol (v35) : la présence D-41 « le Déformé » et le
# Gardien G-41, chacun avec un squelette, un maillage peint (textures faites ici) et ses
# animations nommées. Modèles faits par le projet, sans droits tiers.
#
# Lancer avec le module Blender pour Python (bpy 5.3) :
#   python3 -I outils/modeles/adversaires.py
# Résultat : modeles/d41.glb et modeles/g41.glb ; v49 : modeles/g61.glb (python3 -I
# outils/modeles/adversaires.py g61 pour ne refaire que lui) ; v54 : modeles/d71.glb et
# modeles/g71.glb (python3 -I outils/modeles/adversaires.py d71 g71).
#
# Conventions (vérifiées par les tests du groupe « adversaires ») :
#   - mètre Godot, origine aux pieds (D-41) ou sous le socle (G-41) ;
#   - le regard est vers -Z dans Godot (vers +Y dans Blender) ;
#   - D-41 : os bassin, colonne, poitrine, cou, tete, epaule/bras/avant_bras/main _g et _d,
#     cuisse/jambe _g et _d ; le bras gauche (côté -X) est long, le droit court ;
#   - G-41 : os socle, torse (tourne sur lui-même), tete, bras/pince _g et _d ;
#   - animations : D-41 attente, marche, apparition, anticipation, attaque, recuperation,
#     impact, neutralise, retrait ; G-41 veille, reveil, balayage, preparation, attaque,
#     recuperation, impact, desactivation, neutralise.
# Les animations ne font que montrer : les dégâts et les états restent dans scripts/rencontre.gd.

import math
import os

import bpy  # en premier : il rend bmesh et mathutils disponibles
import bmesh
import numpy as np
from mathutils import Euler, Matrix, Quaternion, Vector

ICI = os.path.dirname(os.path.abspath(__file__))
MODELES = os.path.normpath(os.path.join(ICI, "..", "..", "modeles"))
IPS = 24  # images par seconde des animations


# --- Scène ---------------------------------------------------------------------------------

def vider():
	bpy.ops.wm.read_factory_settings(use_empty=True)
	bpy.context.scene.render.fps = IPS


# --- Textures peintes (numpy) ----------------------------------------------------------------

def _bruit(n, echelle, graine):
	rng = np.random.default_rng(graine)
	petit = rng.random((n // echelle + 2, n // echelle + 2))
	# Agrandissement bilinéaire : un bruit doux, sans motif répété visible.
	x = np.linspace(0, petit.shape[0] - 1.001, n)
	i = x.astype(int)
	f = x - i
	l1 = petit[i][:, i] * (1 - f)[None, :] + petit[i][:, i + 1] * f[None, :]
	l2 = petit[i + 1][:, i] * (1 - f)[None, :] + petit[i + 1][:, i + 1] * f[None, :]
	return l1 * (1 - f)[:, None] + l2 * f[:, None]


def image(nom, rgb):
	n = rgb.shape[0]
	img = bpy.data.images.new(nom, n, n, alpha=False)
	rgba = np.ones((n, n, 4), dtype=np.float32)
	rgba[:, :, :3] = np.clip(rgb, 0, 1)
	img.pixels.foreach_set(rgba.ravel())
	img.pack()
	return img


def texture_tissu(nom, base, graine):
	n = 512
	b = np.array(base, dtype=np.float32)
	yy, xx = np.mgrid[0:n, 0:n]
	trame = 0.04 * (np.sin(xx * 1.6) * np.sin(yy * 1.6))
	usure = _bruit(n, 32, graine) - 0.5
	taches = np.clip(_bruit(n, 64, graine + 1) - 0.58, 0, 1) * 2.4
	salete = np.clip(_bruit(n, 12, graine + 5) - 0.55, 0, 1) * 1.6
	val = 1.0 + trame + usure * 0.3 - taches * 0.55 - salete * 0.3
	rgb = b[None, None, :] * val[:, :, None]
	# Coutures : lignes sombres piquées (vertical au raccord de l'axe, et deux horizontales).
	for c in (0, n // 2):
		rgb[:, c:c + 3] *= 0.55
		pique = (yy[:, c:c + 3] // 6) % 2 == 0
		rgb[:, c + 4:c + 6][pique[:, :2]] *= 0.75
	for r in (n // 5, 3 * n // 4):
		rgb[r:r + 3, :] *= 0.6
	return image(nom, rgb)


def texture_peau(nom, base, graine):
	n = 256
	b = np.array(base, dtype=np.float32)
	marbre = _bruit(n, 16, graine) - 0.5
	veines = np.clip(_bruit(n, 40, graine + 3) - 0.7, 0, 1) * 1.5
	meurtrissures = np.clip(_bruit(n, 24, graine + 7) - 0.6, 0, 1) * 2.0
	val = 1.0 + marbre * 0.25 - veines * 0.45 - meurtrissures * 0.3
	rgb = b[None, None, :] * val[:, :, None]
	rgb[:, :, 2] += veines * 0.06
	rgb[:, :, 0] += meurtrissures * 0.04
	return image(nom, rgb)


def texture_peinture(nom, base, metal, graine):
	# Peinture jaune délavée : éraflures où le métal apparaît, coulures de rouille.
	n = 512
	b = np.array(base, dtype=np.float32)
	m = np.array(metal, dtype=np.float32)
	usure = _bruit(n, 24, graine)
	eraflures = np.clip(_bruit(n, 6, graine + 1) - 0.78, 0, 1) * 6.0
	rouille = np.clip(_bruit(n, 48, graine + 2) - 0.66, 0, 1) * 2.5
	coulure = np.clip(np.sin(np.arange(n) * 0.09)[None, :] * 0.5 + _bruit(n, 8, graine + 4) - 0.95, 0, 1)
	rgb = b[None, None, :] * (0.88 + usure[:, :, None] * 0.18)
	e = np.clip(eraflures, 0, 1)[:, :, None]
	rgb = rgb * (1 - e) + m[None, None, :] * e
	rust = np.array((0.36, 0.2, 0.1), dtype=np.float32)
	r = np.clip(rouille + coulure * 0.6, 0, 0.8)[:, :, None]
	rgb = rgb * (1 - r) + rust[None, None, :] * r
	return image(nom, rgb)


def materiau(nom, img=None, couleur=(0.5, 0.5, 0.5), rugosite=0.8, metallique=0.0, emission=None):
	mat = bpy.data.materials.new(nom)
	mat.use_nodes = True
	bsdf = mat.node_tree.nodes.get("Principled BSDF")
	bsdf.inputs["Roughness"].default_value = rugosite
	bsdf.inputs["Metallic"].default_value = metallique
	if img is not None:
		tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
		tex.image = img
		mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
	else:
		bsdf.inputs["Base Color"].default_value = (*couleur, 1.0)
	if emission is not None:
		bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
		bsdf.inputs["Emission Strength"].default_value = 1.0
	return mat


# --- Formes (coordonnées Blender : X à droite, Y devant, Z en haut) ---------------------------

class Corps:
	"""Un maillage unique, chaque morceau entièrement lié à un os (pièces rigides)."""

	def __init__(self):
		self.bm = bmesh.new()
		self.uv = self.bm.loops.layers.uv.new("UVMap")
		self.os = self.bm.verts.layers.int.new("os")
		self.noms_os = []
		self.mats = []

	def _indice(self, liste, v):
		if v not in liste:
			liste.append(v)
		return liste.index(v)

	def ajouter(self, geo, os_nom, mat, lisse=True):
		"""geo : bmesh temporaire déjà placé. Il est copié dans le corps."""
		io = self._indice(self.noms_os, os_nom)
		im = self._indice(self.mats, mat)
		uv_src = geo.loops.layers.uv.active
		correspondance = {}
		for v in geo.verts:
			nv = self.bm.verts.new(v.co)
			nv[self.os] = io
			correspondance[v] = nv
		for f in geo.faces:
			try:
				nf = self.bm.faces.new([correspondance[v] for v in f.verts])
			except ValueError:
				continue
			nf.material_index = im
			nf.smooth = lisse
			for l_src, l_dst in zip(f.loops, nf.loops):
				if uv_src is not None:
					l_dst[self.uv].uv = l_src[uv_src].uv
		geo.free()

	def objet(self, nom, armature):
		me = bpy.data.meshes.new(nom)
		self.bm.to_mesh(me)
		ob = bpy.data.objects.new(nom, me)
		bpy.context.scene.collection.objects.link(ob)
		for m in self.mats:
			me.materials.append(m)
		groupes = [ob.vertex_groups.new(name=n) for n in self.noms_os]
		indices = {}
		for v in self.bm.verts:
			indices.setdefault(v[self.os], []).append(v.index)
		for io, idx in indices.items():
			groupes[io].add(idx, 1.0, "REPLACE")
		ob.parent = armature
		mod = ob.modifiers.new("Armature", "ARMATURE")
		mod.object = armature
		self.bm.free()
		return ob


def _aligner(geo, a, b):
	"""Place une forme créée le long de Z (de -h/2 à +h/2) entre les points a et b."""
	a, b = Vector(a), Vector(b)
	d = b - a
	rot = Vector((0, 0, 1)).rotation_difference(d.normalized()).to_matrix().to_4x4()
	m = Matrix.Translation((a + b) / 2) @ rot
	bmesh.ops.transform(geo, matrix=m, verts=geo.verts)


def membre(a, b, r1, r2, cotes=12):
	"""Tronc de cône de a (rayon r1) à b (rayon r2), avec UV cylindriques."""
	geo = bmesh.new()
	geo.loops.layers.uv.new("UVMap")
	h = (Vector(b) - Vector(a)).length
	bmesh.ops.create_cone(geo, cap_ends=True, cap_tris=False, segments=cotes, radius1=r1, radius2=r2, depth=h, calc_uvs=True)
	_aligner(geo, a, b)
	return geo


def ovoide(centre, rayons, segments=12, anneaux=8, deformer=None):
	geo = bmesh.new()
	geo.loops.layers.uv.new("UVMap")
	bmesh.ops.create_uvsphere(geo, u_segments=segments, v_segments=anneaux, radius=1.0, calc_uvs=True)
	for v in geo.verts:
		p = Vector((v.co.x * rayons[0], v.co.y * rayons[1], v.co.z * rayons[2]))
		if deformer:
			p = deformer(p)
		v.co = p + Vector(centre)
	return geo


def boite(centre, taille, biseau=0.0, rot=(0, 0, 0)):
	geo = bmesh.new()
	geo.loops.layers.uv.new("UVMap")
	bmesh.ops.create_cube(geo, size=1.0, calc_uvs=True)
	bmesh.ops.scale(geo, vec=Vector(taille), verts=geo.verts)
	if biseau > 0:
		bmesh.ops.bevel(geo, geom=list(geo.edges), offset=biseau, segments=2, affect="EDGES", profile=0.5)
	m = Matrix.Translation(Vector(centre)) @ Euler([math.radians(x) for x in rot]).to_matrix().to_4x4()
	bmesh.ops.transform(geo, matrix=m, verts=geo.verts)
	return geo


# --- Squelette et animations ----------------------------------------------------------------

def armature(nom, os_liste):
	"""os_liste : (nom, tête, queue, parent)."""
	data = bpy.data.armatures.new(nom)
	ob = bpy.data.objects.new(nom, data)
	bpy.context.scene.collection.objects.link(ob)
	bpy.context.view_layer.objects.active = ob
	bpy.ops.object.mode_set(mode="EDIT")
	for n, t, q, p in os_liste:
		eb = data.edit_bones.new(n)
		eb.head = Vector(t)
		eb.tail = Vector(q)
		eb.roll = 0.0
		if p:
			eb.parent = data.edit_bones[p]
			eb.use_connect = False
	bpy.ops.object.mode_set(mode="OBJECT")
	for pb in ob.pose.bones:
		pb.rotation_mode = "QUATERNION"
	return ob


def _quat_os(ob, os_nom, deg):
	"""Rotation (degrés, axes du squelette X droite, Y devant, Z haut) exprimée dans l'os."""
	rest = ob.data.bones[os_nom].matrix_local.to_quaternion()
	q = Euler([math.radians(x) for x in deg], "XYZ").to_quaternion()
	return rest.inverted() @ q @ rest


def animation(ob, nom, cles):
	"""cles : {temps (s): {os: (rx, ry, rz) ou {"r": (...), "t": (x, y, z)}}}.
	Chaque os animé reçoit une clé à chaque temps où il est cité ; les autres restent au repos."""
	act = bpy.data.actions.new(nom)
	act.use_fake_user = True
	ob.animation_data_create()
	ob.animation_data.action = act
	tous = set()
	for pose in cles.values():
		tous.update(pose.keys())
	for t in sorted(cles):
		image_n = round(t * IPS) + 1
		for n in tous:
			pb = ob.pose.bones[n]
			v = cles[t].get(n)
			if v is None:
				continue
			if isinstance(v, dict):
				r = v.get("r", (0, 0, 0))
				tr = v.get("t")
			else:
				r, tr = v, None
			pb.rotation_quaternion = _quat_os(ob, n, r)
			pb.keyframe_insert("rotation_quaternion", frame=image_n)
			if tr is not None:
				rest = ob.data.bones[n].matrix_local.to_quaternion()
				pb.location = rest.inverted() @ Vector(tr)
				pb.keyframe_insert("location", frame=image_n)
	# Une piste NLA par animation : l'export les retrouve toutes, chacune sous son nom.
	piste = ob.animation_data.nla_tracks.new()
	piste.name = nom
	piste.strips.new(nom, 1, act)
	ob.animation_data.action = None
	for pb in ob.pose.bones:
		pb.rotation_quaternion = Quaternion()
		pb.location = Vector()


def exporter(chemin):
	bpy.ops.object.select_all(action="SELECT")
	bpy.ops.export_scene.gltf(
		filepath=chemin, export_format="GLB", export_yup=True,
		export_normals=True, export_texcoords=True, export_tangents=False,
		export_materials="EXPORT", export_image_format="AUTO", export_cameras=False,
		export_animations=True, export_animation_mode="NLA_TRACKS", export_force_sampling=True,
		export_frame_step=1, export_nla_strips_merged_animation_name="", export_skins=True,
		export_def_bones=False, export_extras=False, export_vertex_color="NONE")
	total = 0
	for o in bpy.context.scene.objects:
		if o.type == "MESH":
			total += sum(len(p.vertices) - 2 for p in o.data.polygons)
	print("%s : %d triangles" % (os.path.basename(chemin), total))


# =========================================================================
# D-41, le Déformé
# =========================================================================

def d41():
	vider()
	os_ = [
		("bassin", (0, 0, 0.92), (0, 0, 1.08), None),
		("colonne", (0, 0, 1.08), (0, 0.02, 1.32), "bassin"),
		("poitrine", (0, 0.02, 1.32), (0, 0.03, 1.56), "colonne"),
		("cou", (0.02, 0.04, 1.56), (0.03, 0.05, 1.64), "poitrine"),
		("tete", (0.03, 0.05, 1.64), (0.04, 0.06, 1.9), "cou"),
		("epaule_g", (-0.04, 0.02, 1.52), (-0.22, 0.02, 1.5), "poitrine"),
		("bras_g", (-0.24, 0.02, 1.5), (-0.3, 0.03, 1.02), "epaule_g"),
		("avant_bras_g", (-0.3, 0.03, 1.02), (-0.33, 0.06, 0.56), "bras_g"),
		("main_g", (-0.33, 0.06, 0.56), (-0.34, 0.08, 0.36), "avant_bras_g"),
		("epaule_d", (0.04, 0.02, 1.5), (0.19, 0.02, 1.47), "poitrine"),
		("bras_d", (0.2, 0.02, 1.47), (0.24, 0.03, 1.2), "epaule_d"),
		("avant_bras_d", (0.24, 0.03, 1.2), (0.25, 0.05, 0.99), "bras_d"),
		("main_d", (0.25, 0.05, 0.99), (0.25, 0.06, 0.9), "avant_bras_d"),
		("cuisse_g", (-0.1, 0, 0.92), (-0.11, 0.01, 0.48), "bassin"),
		("jambe_g", (-0.11, 0.01, 0.48), (-0.11, -0.01, 0.05), "cuisse_g"),
		("cuisse_d", (0.11, 0, 0.92), (0.13, 0.02, 0.52), "bassin"),
		("jambe_d", (0.13, 0.02, 0.52), (0.15, 0.0, 0.08), "cuisse_d"),
	]
	arm = armature("D41_squelette", os_)
	tissu = materiau("combinaison_d41", texture_tissu("tissu_d41", (0.3, 0.35, 0.31), 41), rugosite=0.92)
	peau = materiau("surface_d41", texture_peau("peau_d41", (0.6, 0.58, 0.53), 42), rugosite=0.7)
	creux = materiau("creux_d41", couleur=(0.05, 0.05, 0.05), rugosite=0.5)
	sangle = materiau("sangle_d41", couleur=(0.09, 0.1, 0.09), rugosite=0.6)
	c = Corps()
	# Bassin et torse : un torse voûté, plus large d'un côté.
	c.ajouter(membre((0, 0, 0.88), (0, 0.01, 1.1), 0.15, 0.16, 10), "bassin", tissu)
	c.ajouter(membre((0, 0.01, 1.08), (0.0, 0.03, 1.34), 0.16, 0.19, 10), "colonne", tissu)
	c.ajouter(ovoide((0.02, 0.03, 1.44), (0.22, 0.15, 0.16), 12, 8,
		lambda p: Vector((p.x * (1.15 if p.x < 0 else 0.95), p.y - max(0, p.z) * 0.25, p.z))), "poitrine", tissu)
	# Ceinture et une sangle en travers (contention ancienne), col montant.
	c.ajouter(membre((0, 0, 0.98), (0, 0, 1.03), 0.165, 0.165, 12), "bassin", sangle)
	c.ajouter(membre((-0.17, 0.05, 1.52), (0.16, 0.06, 1.16), 0.025, 0.025, 6), "poitrine", sangle)
	c.ajouter(membre((0.02, 0.04, 1.55), (0.03, 0.05, 1.64), 0.085, 0.07, 10), "cou", tissu)
	# Tête : une forme lisse, sans visage, légèrement penchée et creusée d'un côté.
	c.ajouter(ovoide((0.04, 0.07, 1.76), (0.105, 0.12, 0.15), 14, 10,
		lambda p: Vector((p.x, p.y - (0.03 if p.x > 0.03 and p.y > 0 else 0.0), p.z + (0.02 if p.x < 0 else 0)))), "tete", peau, lisse=True)
	# Pas de visage : deux creux sombres, mal placés, à peine marqués.
	c.ajouter(ovoide((-0.0, 0.175, 1.79), (0.035, 0.012, 0.022), 8, 5), "tete", creux)
	c.ajouter(ovoide((0.075, 0.16, 1.77), (0.028, 0.012, 0.03), 8, 5), "tete", creux)
	c.ajouter(ovoide((0.03, 0.18, 1.69), (0.05, 0.01, 0.008), 8, 4), "tete", creux)
	# Bras gauche, trop long, aux doigts effilés.
	c.ajouter(ovoide((-0.22, 0.02, 1.5), (0.08, 0.08, 0.07), 8, 6), "epaule_g", tissu)
	c.ajouter(membre((-0.24, 0.02, 1.5), (-0.3, 0.03, 1.02), 0.06, 0.05, 8), "bras_g", tissu)
	# La manche est déchirée au coude : l'avant-bras, maigre et nu, est trop long.
	c.ajouter(membre((-0.3, 0.03, 1.02), (-0.305, 0.035, 0.94), 0.056, 0.05, 12), "avant_bras_g", tissu)
	c.ajouter(membre((-0.3, 0.03, 0.96), (-0.33, 0.06, 0.58), 0.036, 0.026, 10), "avant_bras_g", peau)
	c.ajouter(membre((-0.31, 0.06, 0.88), (-0.33, 0.08, 0.64), 0.012, 0.008, 6), "avant_bras_g", peau)
	c.ajouter(membre((-0.33, 0.06, 0.6), (-0.335, 0.065, 0.52), 0.035, 0.04, 8), "main_g", peau)
	for i, dx in enumerate((-0.025, 0.0, 0.025)):
		c.ajouter(membre((-0.335 + dx, 0.07, 0.53), (-0.345 + dx * 1.6, 0.09 + 0.01 * i, 0.33 + 0.02 * i), 0.011, 0.004, 5), "main_g", peau)
	# Bras droit, court et replié.
	c.ajouter(ovoide((0.19, 0.02, 1.47), (0.065, 0.065, 0.06), 8, 6), "epaule_d", tissu)
	c.ajouter(membre((0.2, 0.02, 1.47), (0.24, 0.03, 1.2), 0.055, 0.045, 8), "bras_d", tissu)
	c.ajouter(membre((0.24, 0.03, 1.2), (0.25, 0.05, 0.99), 0.045, 0.04, 8), "avant_bras_d", tissu)
	c.ajouter(ovoide((0.25, 0.055, 0.95), (0.04, 0.035, 0.05), 8, 6), "main_d", peau)
	# Un bracelet de contention arraché, sa sangle pend.
	c.ajouter(membre((0.25, 0.05, 1.02), (0.25, 0.05, 1.06), 0.05, 0.05, 12), "avant_bras_d", sangle)
	c.ajouter(boite((0.29, 0.05, 0.93), (0.012, 0.035, 0.18), 0.0, (0, 8, 0)), "avant_bras_d", sangle, lisse=False)
	# Jambes inégales ; pieds nus, plats.
	c.ajouter(membre((-0.1, 0, 0.92), (-0.11, 0.01, 0.48), 0.08, 0.06, 8), "cuisse_g", tissu)
	c.ajouter(membre((-0.11, 0.01, 0.48), (-0.11, -0.01, 0.06), 0.058, 0.045, 8), "jambe_g", tissu)
	c.ajouter(boite((-0.11, 0.06, 0.03), (0.09, 0.22, 0.05), 0.015), "jambe_g", peau, lisse=False)
	c.ajouter(membre((0.11, 0, 0.92), (0.13, 0.02, 0.52), 0.075, 0.055, 8), "cuisse_d", tissu)
	c.ajouter(membre((0.13, 0.02, 0.52), (0.15, 0.0, 0.09), 0.054, 0.042, 8), "jambe_d", tissu)
	c.ajouter(boite((0.15, 0.04, 0.035), (0.08, 0.2, 0.05), 0.015, (0, 0, -12)), "jambe_d", peau, lisse=False)
	c.objet("D41_corps", arm)

	# Animations. Axes : X droite, Y devant, Z haut. Sur un membre pendant, +X porte vers l'avant ;
	# sur le torse, -X penche vers l'avant.
	attente_a = {"bassin": (0, 6, 0), "colonne": (-14, 4, 0), "poitrine": (-12, -8, 6), "cou": (-10, 0, 0), "tete": (14, 26, -18), "epaule_g": (0, -10, 0),
		"bras_g": (6, 0, -6), "avant_bras_g": (12, 0, 0), "bras_d": (24, 0, 12), "avant_bras_d": (80, 0, 0), "main_d": (20, 0, 0), "cuisse_d": (8, 0, 0), "jambe_d": (-10, 0, 0)}
	attente_b = dict(attente_a, colonne=(-17, 6, 0), poitrine=(-14, -6, 2), tete=(4, 18, -8), bras_g=(-2, 0, -10), avant_bras_g=(18, 0, 0), avant_bras_d=(86, 0, 0))
	animation(arm, "attente", {0.0: attente_a, 1.1: attente_b, 1.5: dict(attente_b, tete=(22, 34, -30)), 2.4: attente_a})
	pas = {}
	for k, t in enumerate((0.0, 0.3, 0.6, 0.9, 1.2)):
		s = (1, 0, -1, 0, 1)[k]
		pas[t] = {
			"bassin": {"r": (0, 4 * s, 3 * s), "t": (0, 0, -0.03 if k % 2 else 0.0)},
			"colonne": (-10, 0, -4 * s), "poitrine": (-6, 0, 2 * s), "tete": (6, 0, -10 + 6 * s),
			"cuisse_g": (24 * s, 0, 0), "jambe_g": (-28 * max(0, -s), 0, 0),
			"cuisse_d": (-18 * s, 0, 0), "jambe_d": (-34 * max(0, s), 0, 0),
			"bras_g": (-14 * s, 0, -6), "avant_bras_g": (8, 0, 0), "bras_d": (14, 0, 8), "avant_bras_d": (44, 0, 0),
		}
	animation(arm, "marche", pas)
	animation(arm, "apparition", {
		0.0: {"bassin": {"r": (0, 0, 0), "t": (0, 0, -0.45)}, "colonne": (-55, 0, 10), "poitrine": (-30, 0, 0), "tete": (40, 0, -30),
			"cuisse_g": (95, 0, 0), "jambe_g": (-120, 0, 0), "cuisse_d": (90, 0, 0), "jambe_d": (-115, 0, 0), "bras_g": (30, 0, 20), "bras_d": (40, 0, -10)},
		0.9: {"bassin": {"r": (0, 0, 0), "t": (0, 0, -0.2)}, "colonne": (-30, 0, 4), "poitrine": (-16, 0, 0), "tete": (20, 0, -40),
			"cuisse_g": (50, 0, 0), "jambe_g": (-60, 0, 0), "cuisse_d": (45, 0, 0), "jambe_d": (-55, 0, 0), "bras_g": (10, 0, 6), "bras_d": (30, 0, 0)},
		1.6: {"bassin": {"r": (0, 0, 0), "t": (0, 0, 0)}, "colonne": (-6, 0, 0), "poitrine": (-4, 0, 3), "tete": (8, 0, -14),
			"cuisse_g": (0, 0, 0), "jambe_g": (0, 0, 0), "cuisse_d": (0, 0, 0), "jambe_d": (0, 0, 0), "bras_g": (4, 0, -3), "bras_d": (12, 0, 6)},
	})
	# Anticipation : le long bras se lève en arrière, le torse se tord, la tête se fige.
	animation(arm, "anticipation", {
		0.0: {"colonne": (-6, 0, 0), "poitrine": (-4, 0, 3), "tete": (8, 0, -14), "epaule_g": (0, 0, 0), "bras_g": (4, 0, -3), "avant_bras_g": (0, 0, 0), "cuisse_d": (0, 0, 0), "jambe_d": (0, 0, 0)},
		0.6: {"colonne": (-4, 0, 22), "poitrine": (4, 0, 18), "tete": (-4, 0, -20), "epaule_g": (0, 18, 0), "bras_g": (-70, 0, -40), "avant_bras_g": (-60, 0, 0), "cuisse_d": (14, 0, 0), "jambe_d": (-20, 0, 0)},
		1.2: {"colonne": (-2, 0, 28), "poitrine": (6, 0, 22), "tete": (-6, 0, -24), "epaule_g": (0, 22, 0), "bras_g": (-90, 0, -50), "avant_bras_g": (-75, 0, 0), "cuisse_d": (18, 0, 0), "jambe_d": (-24, 0, 0)},
	})
	animation(arm, "attaque", {
		0.0: {"colonne": (-2, 0, 28), "poitrine": (6, 0, 22), "tete": (-6, 0, -24), "epaule_g": (0, 22, 0), "bras_g": (-90, 0, -50), "avant_bras_g": (-75, 0, 0)},
		0.18: {"colonne": (-24, 0, -20), "poitrine": (-14, 0, -24), "tete": (10, 0, 10), "epaule_g": (0, -10, 0), "bras_g": (80, 0, 30), "avant_bras_g": (10, 0, 0)},
		0.5: {"colonne": (-20, 0, -14), "poitrine": (-10, 0, -16), "tete": (12, 0, 4), "epaule_g": (0, -6, 0), "bras_g": (50, 0, 20), "avant_bras_g": (20, 0, 0)},
	})
	animation(arm, "recuperation", {
		0.0: {"colonne": (-20, 0, -14), "poitrine": (-10, 0, -16), "tete": (12, 0, 4), "epaule_g": (0, -6, 0), "bras_g": (50, 0, 20), "avant_bras_g": (20, 0, 0)},
		1.0: {"colonne": (-6, 0, 0), "poitrine": (-4, 0, 3), "tete": (8, 0, -14), "epaule_g": (0, 0, 0), "bras_g": (4, 0, -3), "avant_bras_g": (0, 0, 0)},
	})
	animation(arm, "impact", {
		0.0: {"colonne": (-6, 0, 0), "poitrine": (-4, 0, 3), "tete": (8, 0, -14), "bras_g": (4, 0, -3)},
		0.08: {"colonne": (12, 0, -8), "poitrine": (10, 0, -6), "tete": (-18, 0, 12), "bras_g": (-20, 0, -20)},
		0.35: {"colonne": (-6, 0, 0), "poitrine": (-4, 0, 3), "tete": (8, 0, -14), "bras_g": (4, 0, -3)},
	})
	animation(arm, "neutralise", {
		0.0: {"bassin": {"r": (0, 0, 0), "t": (0, 0, 0)}, "colonne": (-6, 0, 0), "poitrine": (-4, 0, 3), "tete": (8, 0, -14), "cuisse_g": (0, 0, 0), "jambe_g": (0, 0, 0), "cuisse_d": (0, 0, 0), "jambe_d": (0, 0, 0), "bras_g": (4, 0, -3), "bras_d": (12, 0, 6)},
		0.5: {"bassin": {"r": (0, 0, 0), "t": (0, 0, -0.25)}, "colonne": (-30, 0, 14), "poitrine": (-20, 0, 10), "tete": (30, 0, -30), "cuisse_g": (60, 0, 0), "jambe_g": (-90, 0, 0), "cuisse_d": (40, 0, 0), "jambe_d": (-70, 0, 0), "bras_g": (10, 0, 30), "bras_d": (30, 0, 0)},
		1.5: {"bassin": {"r": (0, 0, 0), "t": (0, 0, -0.5)}, "colonne": (-45, 0, 20), "poitrine": (-30, 0, 14), "tete": (45, 0, -35), "cuisse_g": (95, 0, 0), "jambe_g": (-130, 0, 0), "cuisse_d": (90, 0, 0), "jambe_d": (-125, 0, 0), "bras_g": (0, 0, 45), "bras_d": (20, 0, -20)},
	})
	animation(arm, "retrait", {
		0.0: {"colonne": (-6, 0, 0), "poitrine": (-4, 0, 3), "tete": (8, 0, -14), "bras_g": (4, 0, -3), "bras_d": (12, 0, 6), "cuisse_g": (0, 0, 0), "cuisse_d": (0, 0, 0)},
		0.8: {"colonne": (-28, 0, 6), "poitrine": (-20, 0, 0), "tete": (30, 0, -10), "bras_g": (20, 0, 10), "bras_d": (40, 0, 0), "cuisse_g": (30, 0, 0), "cuisse_d": (25, 0, 0)},
		1.6: {"colonne": (-50, 0, 10), "poitrine": (-30, 0, 0), "tete": (40, 0, -20), "bras_g": (30, 0, 20), "bras_d": (50, 0, -10), "cuisse_g": (70, 0, 0), "cuisse_d": (65, 0, 0)},
	})
	exporter(os.path.join(MODELES, "d41.glb"))


# =========================================================================
# G-41, le Gardien
# =========================================================================

def g41():
	vider()
	os_ = [
		("socle", (0, 0, 0), (0, 0, 0.25), None),
		("torse", (0, 0, 0.25), (0, 0, 1.38), "socle"),
		("tete", (0, 0, 1.38), (0, 0, 1.75), "torse"),
		("bras_g", (-0.42, 0.0, 1.16), (-0.44, 0.06, 0.82), "torse"),
		("pince_g", (-0.44, 0.06, 0.82), (-0.44, 0.12, 0.56), "bras_g"),
		("bras_d", (0.42, 0.0, 1.16), (0.44, 0.06, 0.82), "torse"),
		("pince_d", (0.44, 0.06, 0.82), (0.44, 0.12, 0.56), "bras_d"),
	]
	arm = armature("G41_squelette", os_)
	jaune = materiau("gardien_jaune", texture_peinture("peinture_g41", (0.66, 0.58, 0.3), (0.45, 0.46, 0.45), 61), rugosite=0.6, metallique=0.2)
	metal = materiau("gardien_metal", couleur=(0.3, 0.31, 0.31), rugosite=0.45, metallique=0.8)
	noir = materiau("gardien_caoutchouc", couleur=(0.06, 0.06, 0.06), rugosite=0.85)
	orbite = materiau("gardien_orbite", couleur=(0.03, 0.03, 0.03), rugosite=0.4)
	c = Corps()
	# Socle fixe, rond (la machine pivote dessus sans qu'il paraisse bouger), boulonné au sol.
	c.ajouter(membre((0, 0, 0.0), (0, 0, 0.25), 0.4, 0.37, 24), "socle", metal)
	for k in range(8):
		a = k * math.pi / 4
		c.ajouter(membre((0.34 * math.cos(a), 0.34 * math.sin(a), 0.25), (0.34 * math.cos(a), 0.34 * math.sin(a), 0.275), 0.02, 0.02, 6), "socle", metal)
	c.ajouter(membre((0, 0, 0.25), (0, 0, 0.32), 0.24, 0.22, 16), "socle", noir)
	# Bande de danger jaune et noire autour du socle.
	for k in range(16):
		a = (k + 0.5) * math.pi / 8
		c.ajouter(boite((0.395 * math.cos(a), 0.395 * math.sin(a), 0.16), (0.02, 0.1, 0.07), 0.0, (0, 0, math.degrees(a))), "socle", noir if k % 2 else jaune, lisse=False)
	# Visière sombre au-dessus de l'orbite.
	c.ajouter(boite((0, 0.2, 1.69), (0.5, 0.09, 0.03), 0.01, (-20, 0, 0)), "tete", noir, lisse=False)
	# Corps : une armoire arrondie, plaque d'identification, grille de ventilation.
	c.ajouter(boite((0, 0, 0.82), (0.7, 0.55, 1.0), 0.06), "torse", jaune, lisse=False)
	c.ajouter(boite((0, 0.28, 1.1), (0.46, 0.02, 0.16), 0.008), "torse", metal, lisse=False)
	for i in range(5):
		c.ajouter(boite((0, 0.28, 0.55 + i * 0.05), (0.4, 0.015, 0.018)), "torse", noir, lisse=False)
	c.ajouter(boite((0, -0.28, 0.85), (0.36, 0.03, 0.5), 0.01), "torse", metal, lisse=False)
	# Cou à soufflet, tête rectangulaire avec une orbite profonde.
	for i in range(3):
		c.ajouter(membre((0, 0, 1.32 + i * 0.03), (0, 0, 1.35 + i * 0.03), 0.12 - i * 0.01, 0.1 - i * 0.01, 12), "tete", noir)
	c.ajouter(boite((0, 0, 1.55), (0.5, 0.45, 0.32), 0.04), "tete", jaune, lisse=False)
	c.ajouter(boite((0, 0.215, 1.57), (0.22, 0.03, 0.2), 0.01), "tete", orbite, lisse=False)
	c.ajouter(membre((0.17, 0.0, 1.71), (0.17, 0.0, 1.86), 0.008, 0.004, 5), "tete", metal)
	# Bras articulés : épaule ronde, vérin, pince à deux mâchoires.
	for cote, s in (("g", -1), ("d", 1)):
		c.ajouter(ovoide((0.4 * s, 0, 1.16), (0.07, 0.07, 0.07), 10, 6), "bras_" + cote, metal)
		c.ajouter(membre((0.42 * s, 0, 1.16), (0.44 * s, 0.06, 0.82), 0.05, 0.045, 10), "bras_" + cote, jaune)
		c.ajouter(membre((0.46 * s, -0.02, 1.1), (0.46 * s, 0.04, 0.88), 0.016, 0.016, 6), "bras_" + cote, metal)
		c.ajouter(membre((0.44 * s, 0.06, 0.82), (0.44 * s, 0.1, 0.66), 0.045, 0.04, 10), "pince_" + cote, metal)
		c.ajouter(boite((0.44 * s - 0.03, 0.13, 0.57), (0.03, 0.07, 0.2), 0.006, (12, 0, -8)), "pince_" + cote, noir, lisse=False)
		c.ajouter(boite((0.44 * s + 0.03, 0.13, 0.57), (0.03, 0.07, 0.2), 0.006, (12, 0, 8)), "pince_" + cote, noir, lisse=False)
	c.objet("G41_corps", arm)

	repos = {"torse": (0, 0, 0), "tete": (0, 0, 0), "bras_g": (0, 0, 0), "pince_g": (0, 0, 0), "bras_d": (0, 0, 0), "pince_d": (0, 0, 0)}
	affaisse = {"torse": (0, 0, 0), "tete": (-22, 0, 0), "bras_g": (-6, 0, 4), "pince_g": (0, 0, 0), "bras_d": (-6, 0, -4), "pince_d": (0, 0, 0)}
	animation(arm, "veille", {0.0: affaisse, 2.0: affaisse})
	animation(arm, "reveil", {
		0.0: affaisse,
		0.5: dict(affaisse, tete=(-26, 0, 0)),
		1.1: dict(repos, tete=(6, 0, 0), bras_g=(12, 0, 0), bras_d=(12, 0, 0)),
		1.5: repos,
	})
	animation(arm, "balayage", {
		0.0: dict(repos, tete=(0, 0, 0)),
		1.0: dict(repos, tete=(-4, 0, 28)),
		2.0: dict(repos, tete=(0, 0, 0)),
		3.0: dict(repos, tete=(-4, 0, -28)),
		4.0: dict(repos, tete=(0, 0, 0)),
	})
	arme = dict(repos, torse=(0, 0, 0), tete=(-8, 0, 0), bras_g=(70, 0, -20), pince_g=(40, 0, 0), bras_d=(70, 0, 20), pince_d=(40, 0, 0))
	animation(arm, "preparation", {0.0: repos, 0.7: dict(arme, bras_g=(55, 0, -15), bras_d=(55, 0, 15)), 1.5: arme})
	frappe = dict(repos, tete=(10, 0, 0), bras_g=(95, 0, 10), pince_g=(-10, 0, 0), bras_d=(95, 0, -10), pince_d=(-10, 0, 0))
	animation(arm, "attaque", {0.0: arme, 0.15: frappe, 0.45: dict(frappe, bras_g=(85, 0, 6), bras_d=(85, 0, -6))})
	animation(arm, "recuperation", {0.0: frappe, 1.0: repos})
	animation(arm, "impact", {0.0: repos, 0.06: dict(repos, torse=(0, 0, 6), tete=(14, 0, -10), bras_g=(-12, 0, 0), bras_d=(-8, 0, 0)), 0.3: repos})
	animation(arm, "desactivation", {0.0: repos, 0.6: dict(repos, tete=(-10, 0, 0)), 1.5: dict(affaisse, tete=(-30, 0, 0))})
	animation(arm, "neutralise", {
		0.0: repos,
		0.2: dict(repos, torse=(0, 0, 8), tete=(12, 0, 14)),
		0.4: dict(repos, torse=(0, 0, -6), tete=(-6, 0, -12)),
		1.5: dict(affaisse, torse=(0, 0, 10), tete=(-38, 0, 18), bras_g=(-10, 0, 18), bras_d=(-4, 0, -6)),
	})
	exporter(os.path.join(MODELES, "g41.glb"))


# =========================================================================
# G-61, le Veilleur (v49, chapitre 6)
# =========================================================================

def g61():
	"""Robot de surveillance rétro : socle motorisé à roues carénées, corps étroit, tête oblongue
	à bandeau de lecture, coque crème vieillie. 1,55 m de haut, 0,65 m de large, deux matériaux.
	Silhouette distincte du G-41 (fixe, jaune, à pinces) et du Conservateur (anneaux)."""
	vider()
	os_ = [
		("socle", (0, 0, 0), (0, 0, 0.28), None),
		("roues", (0, 0, 0.09), (0, 0.12, 0.09), "socle"),
		("corps", (0, 0, 0.28), (0, 0, 1.15), "socle"),
		("tete", (0, 0, 1.15), (0, 0, 1.55), "corps"),
		("sonde", (0, 0.16, 0.95), (0, 0.4, 0.95), "corps"),
	]
	arm = armature("G61_squelette", os_)
	creme = materiau("veilleur_coque", texture_peinture("peinture_g61", (0.84, 0.8, 0.68), (0.5, 0.5, 0.48), 161), rugosite=0.55, metallique=0.05)
	sombre = materiau("veilleur_sombre", couleur=(0.16, 0.17, 0.17), rugosite=0.5, metallique=0.5)
	c = Corps()
	# Socle motorisé : carénage arrondi, jupe sombre, quatre roues à moitié cachées.
	c.ajouter(boite((0, 0, 0.19), (0.62, 0.56, 0.18), 0.05), "socle", creme, lisse=False)
	c.ajouter(boite((0, 0, 0.08), (0.58, 0.52, 0.06), 0.015), "socle", sombre, lisse=False)
	for sx in (-1, 1):
		c.ajouter(boite((0.3 * sx, 0, 0.17), (0.04, 0.5, 0.1), 0.012), "socle", sombre, lisse=False)
	for sx in (-1, 1):
		for sy in (-1, 1):
			c.ajouter(membre((0.21 * sx - 0.03, 0.17 * sy, 0.09), (0.21 * sx + 0.03, 0.17 * sy, 0.09), 0.085, 0.085, 14), "roues", sombre)
	# Corps étroit, un peu plus large en haut ; panneau avant, grilles latérales, marquage.
	c.ajouter(membre((0, 0, 0.28), (0, 0, 0.36), 0.16, 0.15, 16), "corps", sombre)
	c.ajouter(boite((0, 0, 0.74), (0.4, 0.3, 0.76), 0.06), "corps", creme, lisse=False)
	c.ajouter(boite((0, 0.15, 0.78), (0.28, 0.02, 0.42), 0.01), "corps", sombre, lisse=False)
	for sx in (-1, 1):
		for i in range(4):
			c.ajouter(boite((0.205 * sx, 0, 0.55 + i * 0.07), (0.012, 0.2, 0.025)), "corps", sombre, lisse=False)
	c.ajouter(boite((0, -0.16, 0.8), (0.26, 0.03, 0.3), 0.01), "corps", sombre, lisse=False)
	# Épaulement arrondi et cou court.
	c.ajouter(ovoide((0, 0, 1.12), (0.22, 0.17, 0.05), 16, 6), "corps", creme)
	c.ajouter(membre((0, 0, 1.13), (0, 0, 1.22), 0.07, 0.06, 12), "tete", sombre)
	# Tête oblongue (plus large que haute) ; bandeau de lecture sombre sur l'avant ; antenne.
	c.ajouter(ovoide((0, 0, 1.37), (0.28, 0.19, 0.15), 18, 10), "tete", creme)
	c.ajouter(boite((0, 0.165, 1.37), (0.4, 0.05, 0.075), 0.015), "tete", sombre, lisse=False)
	c.ajouter(membre((0.14, -0.02, 1.49), (0.14, -0.02, 1.6), 0.008, 0.005, 6), "tete", sombre)
	# Sonde de lecture rentrée sous la tête (elle sort pour le signal et le contact fictif).
	c.ajouter(membre((0, 0.15, 0.95), (0, 0.3, 0.95), 0.035, 0.03, 12), "sonde", sombre)
	c.ajouter(membre((0, 0.3, 0.95), (0, 0.34, 0.95), 0.05, 0.05, 14), "sonde", creme)
	c.objet("G61_corps", arm)

	repos = {"socle": (0, 0, 0), "corps": (0, 0, 0), "tete": (0, 0, 0), "sonde": {"r": (0, 0, 0), "t": (0, 0, 0)}}
	def p(**k):
		d = dict(repos)
		d.update(k)
		return d
	def roule(nom, tete):
		cles = {}
		for i in range(5):
			cles[i * 0.25] = p(roues=(i * 90.0, 0, 0), tete=tete, corps=(2 if i % 2 else 0, 0, 0))
		animation(arm, nom, cles)
	animation(arm, "veille", {0.0: p(), 1.5: p(tete=(0, 0, 12)), 3.0: p(), 4.5: p(tete=(0, 0, -12)), 6.0: p()})
	roule("deplacement", (0, 0, 0))
	roule("retour", (-10, 0, 0))
	animation(arm, "signal", {0.0: p(), 0.4: p(tete=(8, 0, 0)), 0.8: p(tete=(6, 0, 0), sonde={"r": (0, 0, 0), "t": (0, 0.08, 0)})})
	arme = p(corps=(8, 0, 0), tete=(-10, 0, 0), sonde={"r": (0, 0, 0), "t": (0, 0.22, 0)})
	animation(arm, "anticipation", {0.0: p(), 0.6: p(corps=(5, 0, 0), sonde={"r": (0, 0, 0), "t": (0, 0.12, 0)}), 1.4: arme})
	frappe = p(corps=(12, 0, 0), tete=(-6, 0, 0), sonde={"r": (0, 0, 0), "t": (0, 0.4, 0)})
	animation(arm, "attaque", {0.0: arme, 0.15: frappe, 0.45: p(corps=(10, 0, 0), sonde={"r": (0, 0, 0), "t": (0, 0.3, 0)})})
	animation(arm, "recuperation", {0.0: frappe, 1.0: p()})
	animation(arm, "impact", {0.0: p(), 0.06: p(corps=(-9, 0, 4), tete=(10, 0, -8)), 0.3: p()})
	animation(arm, "arret", {0.0: p(), 0.6: p(tete=(-8, 0, 0)), 1.2: p(corps=(3, 0, 0), tete=(-24, 0, 0))})
	animation(arm, "neutralise", {
		0.0: p(),
		0.2: p(corps=(0, 0, 7), tete=(10, 0, 12)),
		0.4: p(corps=(0, 0, -5), tete=(-6, 0, -10)),
		1.4: p(corps=(5, 0, 6), tete=(-32, 0, 14)),
	})
	exporter(os.path.join(MODELES, "g61.glb"))


# =========================================================================
# D-71, la Souche (v54, chapitre 7)
# =========================================================================

def d71():
	"""Créature de référence artificielle : une souche de résine montée sur trois racines-pieds,
	tronc vrillé, deux branches inégales (la gauche longue et fourchue, la droite courte), un nœud
	en guise de tête cerclé d'une bague de mesure. Pas un patient : aucun vêtement, aucun visage.
	1,5 m de haut. Repères de mesure peints (bandes claires) pour une lecture sans couleur."""
	vider()
	os_ = [
		("base", (0, 0, 0.18), (0, 0, 0.42), None),
		("racine_a", (0, 0.06, 0.3), (0, 0.42, 0.02), "base"),
		("racine_b", (-0.06, -0.04, 0.3), (-0.36, -0.24, 0.02), "base"),
		("racine_c", (0.06, -0.04, 0.3), (0.36, -0.24, 0.02), "base"),
		("tronc", (0, 0, 0.42), (0.02, 0.02, 0.95), "base"),
		("buste", (0.02, 0.02, 0.95), (0.0, 0.04, 1.25), "tronc"),
		("tete", (0.0, 0.04, 1.25), (0.02, 0.07, 1.5), "buste"),
		("branche_g", (-0.12, 0.02, 1.12), (-0.46, 0.1, 1.0), "buste"),
		("rameau_g", (-0.46, 0.1, 1.0), (-0.66, 0.24, 0.72), "branche_g"),
		("branche_d", (0.12, 0.02, 1.08), (0.3, 0.08, 0.96), "buste"),
	]
	arm = armature("D71_squelette", os_)
	resine = materiau("resine_d71", texture_peau("resine_d71", (0.46, 0.38, 0.3), 71), rugosite=0.75)
	repere = materiau("repere_d71", couleur=(0.86, 0.84, 0.76), rugosite=0.6)
	metal = materiau("bague_d71", couleur=(0.3, 0.32, 0.31), rugosite=0.45, metallique=0.6)
	c = Corps()
	# Trois racines-pieds, épaisses au départ, effilées au sol, chacune terminée par un patin.
	for nom, bout in (("racine_a", (0, 0.42, 0.03)), ("racine_b", (-0.36, -0.24, 0.03)), ("racine_c", (0.36, -0.24, 0.03))):
		depart = Vector((0, 0, 0.3)) + Vector(bout).normalized() * 0.06
		milieu = (Vector(depart) + Vector(bout)) / 2 + Vector((0, 0, 0.08))
		c.ajouter(membre(tuple(depart), tuple(milieu), 0.09, 0.06, 10), nom, resine)
		c.ajouter(membre(tuple(milieu), bout, 0.06, 0.03, 10), nom, resine)
		c.ajouter(ovoide(bout, (0.06, 0.06, 0.025), 10, 5), nom, metal)
	# Socle des racines et tronc vrillé (deux segments décalés), bandes de mesure claires.
	c.ajouter(ovoide((0, 0, 0.3), (0.17, 0.16, 0.14), 12, 8), "base", resine)
	c.ajouter(membre((0, 0, 0.38), (0.03, 0.01, 0.7), 0.15, 0.12, 12), "tronc", resine)
	c.ajouter(membre((0.03, 0.01, 0.68), (0.02, 0.03, 0.98), 0.125, 0.14, 12), "tronc", resine)
	for z in (0.55, 0.8):
		c.ajouter(membre((0.02, 0.01, z), (0.02, 0.01, z + 0.03), 0.145, 0.145, 14), "tronc", repere)
	# Buste noueux, plus large à gauche ; une excroissance à droite.
	c.ajouter(ovoide((-0.02, 0.03, 1.1), (0.2, 0.15, 0.17), 12, 8,
		lambda p: Vector((p.x * (1.2 if p.x < 0 else 0.9), p.y, p.z))), "buste", resine)
	c.ajouter(ovoide((0.12, 0.08, 1.2), (0.06, 0.05, 0.07), 8, 6), "buste", resine)
	# Tête : un nœud oblong, penché, cerclé d'une bague de mesure ; une fente claire en guise d'œil.
	c.ajouter(membre((0.0, 0.04, 1.22), (0.01, 0.05, 1.3), 0.07, 0.06, 10), "tete", resine)
	c.ajouter(ovoide((0.02, 0.07, 1.39), (0.11, 0.1, 0.13), 12, 8,
		lambda p: Vector((p.x + p.z * 0.25, p.y, p.z))), "tete", resine)
	c.ajouter(membre((0.02, 0.07, 1.36), (0.02, 0.07, 1.385), 0.115, 0.115, 16), "tete", metal)
	c.ajouter(boite((0.03, 0.165, 1.42), (0.09, 0.012, 0.016), 0.004), "tete", repere, lisse=False)
	# Branche gauche, longue, fourchue au bout (trois brindilles).
	c.ajouter(membre((-0.12, 0.02, 1.12), (-0.46, 0.1, 1.0), 0.07, 0.05, 10), "branche_g", resine)
	c.ajouter(membre((-0.3, 0.06, 1.06), (-0.32, 0.08, 1.06 + 0.03), 0.075, 0.075, 12), "branche_g", repere)
	c.ajouter(membre((-0.46, 0.1, 1.0), (-0.66, 0.24, 0.72), 0.05, 0.03, 8), "rameau_g", resine)
	for dx, dz in ((-0.05, -0.04), (0.04, -0.06), (0.0, 0.05)):
		c.ajouter(membre((-0.64, 0.22, 0.75), (-0.74 + dx, 0.32, 0.6 + dz), 0.02, 0.006, 6), "rameau_g", resine)
	# Branche droite, courte, repliée, terminée par un moignon cerclé.
	c.ajouter(membre((0.12, 0.02, 1.08), (0.3, 0.08, 0.96), 0.06, 0.045, 10), "branche_d", resine)
	c.ajouter(ovoide((0.31, 0.085, 0.95), (0.05, 0.05, 0.05), 8, 6), "branche_d", metal)
	c.objet("D71_corps", arm)

	repos = {"base": {"r": (0, 0, 0), "t": (0, 0, 0)}, "tronc": (0, 0, 0), "buste": (0, 0, 0), "tete": (0, 0, 0),
		"branche_g": (0, 0, 0), "rameau_g": (0, 0, 0), "branche_d": (0, 0, 0),
		"racine_a": (0, 0, 0), "racine_b": (0, 0, 0), "racine_c": (0, 0, 0)}
	def p(**k):
		d = dict(repos)
		d.update(k)
		return d
	animation(arm, "attente", {0.0: p(), 1.4: p(tronc=(0, 4, 3), tete=(6, 0, 14), branche_g=(0, -6, 0)), 2.8: p(tronc=(0, -3, -2), tete=(-4, 0, -10), rameau_g=(6, 0, 0)), 4.2: p()})
	# Déplacement : les trois racines se lèvent tour à tour, le tronc tangue.
	pas = {}
	for k in range(7):
		t = k * 0.25
		leve = ("racine_a", "racine_b", "racine_c")[k % 3]
		d = p(base={"r": (0, 0, 4 * math.sin(k * 2.1)), "t": (0, 0, 0.02 * (k % 2))}, tronc=(4 * math.sin(k * 1.3), 3 * math.cos(k * 1.3), 0), tete=(0, 0, 6 * math.sin(k)))
		if k < 6:
			d[leve] = (-22, 0, 0)
		pas[t] = d
	animation(arm, "deplacement", pas)
	# Signal : la tête se redresse, les branches s'écartent et restent ouvertes (contour fixe au sol).
	animation(arm, "signal", {0.0: p(), 0.5: p(tete=(-14, 0, 0), branche_g=(0, -14, 10), branche_d=(0, 12, -8)), 1.0: p(tete=(-10, 0, 0), buste=(-6, 0, 0), branche_g=(0, -18, 12), branche_d=(0, 14, -10))})
	# Anticipation : la longue branche recule et se lève, le buste se tord, les racines s'ancrent.
	arme = p(buste=(0, 0, 26), tronc=(0, 0, 8), tete=(-6, 0, -18), branche_g=(0, -40, 50), rameau_g=(-30, 0, 0), racine_a=(10, 0, 0))
	animation(arm, "anticipation", {0.0: p(), 0.7: p(buste=(0, 0, 16), branche_g=(0, -24, 30), rameau_g=(-16, 0, 0)), 1.4: arme})
	frappe = p(buste=(-10, 0, -24), tronc=(-6, 0, -8), tete=(8, 0, 10), branche_g=(0, 20, -30), rameau_g=(20, 0, 0), racine_a=(10, 0, 0))
	animation(arm, "attaque", {0.0: arme, 0.16: frappe, 0.5: p(buste=(-6, 0, -16), branche_g=(0, 12, -20), rameau_g=(10, 0, 0))})
	animation(arm, "recuperation", {0.0: frappe, 1.2: p()})
	animation(arm, "impact", {0.0: p(), 0.07: p(tronc=(10, 0, -6), buste=(12, 0, -8), tete=(-14, 0, 10)), 0.35: p()})
	# Calmé : les branches retombent, la tête s'incline, la souche s'immobilise (pose figée).
	animation(arm, "calme", {0.0: p(), 0.8: p(tete=(20, 0, 8), branche_g=(0, 18, -30), rameau_g=(24, 0, 0), branche_d=(0, -10, 20)),
		1.6: p(base={"r": (0, 0, 0), "t": (0, 0, -0.04)}, buste=(10, 0, 0), tete=(30, 0, 12), branche_g=(0, 26, -40), rameau_g=(30, 0, 0), branche_d=(0, -14, 26))})
	# Neutralisé : la souche s'affaisse sur ses racines, branches au sol.
	animation(arm, "neutralise", {0.0: p(),
		0.3: p(tronc=(0, 0, 10), buste=(14, 0, 6), tete=(18, 0, -12)),
		1.5: p(base={"r": (0, 0, 0), "t": (0, 0, -0.14)}, racine_a=(18, 0, 0), racine_b=(18, 0, 0), racine_c=(18, 0, 0),
			tronc=(24, 0, 14), buste=(30, 0, 10), tete=(40, 0, -16), branche_g=(0, 30, -60), rameau_g=(40, 0, 0), branche_d=(0, -20, 40))})
	exporter(os.path.join(MODELES, "d71.glb"))


# =========================================================================
# G-71, l'Entretien (v54, chapitre 7)
# =========================================================================

def g71():
	"""Petit robot d'entretien des jardins à quatre roues : carter bas et usé (vert-jaune délavé,
	coins frottés), mât court portant une tête de capteurs, deux outils repliés sur le dos (sécateur
	et râteau) qui se déplient pour le signal et le contact fictif ; gyrophare éteint. 1,15 m."""
	vider()
	os_ = [
		("chassis", (0, 0, 0), (0, 0, 0.45), None),
		("roues", (0, 0, 0.13), (0, 0.12, 0.13), "chassis"),
		("mat", (0, -0.1, 0.45), (0, -0.1, 0.85), "chassis"),
		("tete", (0, -0.1, 0.85), (0, -0.1, 1.1), "mat"),
		("outil_g", (-0.18, -0.2, 0.5), (-0.18, 0.25, 0.5), "chassis"),
		("outil_d", (0.18, -0.2, 0.5), (0.18, 0.25, 0.5), "chassis"),
	]
	arm = armature("G71_squelette", os_)
	carter = materiau("carter_g71", texture_peinture("peinture_g71", (0.62, 0.66, 0.36), (0.45, 0.45, 0.42), 171), rugosite=0.6, metallique=0.1)
	sombre = materiau("g71_sombre", couleur=(0.13, 0.14, 0.13), rugosite=0.55, metallique=0.4)
	clair = materiau("g71_bandes", couleur=(0.88, 0.86, 0.8), rugosite=0.6)
	c = Corps()
	# Châssis bas, carter bombé, pare-chocs sombres avant et arrière, bandes claires de signalisation.
	c.ajouter(boite((0, 0, 0.3), (0.62, 0.82, 0.26), 0.06), "chassis", carter, lisse=False)
	c.ajouter(boite((0, 0, 0.17), (0.58, 0.78, 0.06), 0.015), "chassis", sombre, lisse=False)
	c.ajouter(ovoide((0, 0.02, 0.43), (0.28, 0.36, 0.06), 14, 6), "chassis", carter)
	for sy in (-1, 1):
		c.ajouter(boite((0, 0.43 * sy, 0.22), (0.56, 0.05, 0.1), 0.015), "chassis", sombre, lisse=False)
		c.ajouter(boite((0, 0.415 * sy, 0.32), (0.4, 0.012, 0.035)), "chassis", clair, lisse=False)
	# Quatre roues crantées.
	for sx in (-1, 1):
		for sy in (-1, 1):
			c.ajouter(membre((0.31 * sx - 0.04 * sx, 0.27 * sy, 0.13), (0.31 * sx + 0.04 * sx, 0.27 * sy, 0.13), 0.13, 0.13, 14), "roues", sombre)
			c.ajouter(membre((0.31 * sx + 0.04 * sx, 0.27 * sy, 0.13), (0.31 * sx + 0.05 * sx, 0.27 * sy, 0.13), 0.06, 0.06, 10), "roues", clair)
	# Mât et tête de capteurs (deux optiques et une visière), gyrophare éteint.
	c.ajouter(membre((0, -0.1, 0.45), (0, -0.1, 0.86), 0.045, 0.04, 10), "mat", sombre)
	c.ajouter(boite((0, -0.08, 0.95), (0.3, 0.18, 0.16), 0.04), "tete", carter, lisse=False)
	for sx in (-1, 1):
		c.ajouter(membre((0.075 * sx, 0.0, 0.96), (0.075 * sx, 0.04, 0.96), 0.035, 0.035, 12), "tete", sombre)
	c.ajouter(boite((0, 0.02, 1.03), (0.28, 0.03, 0.02), 0.005), "tete", clair, lisse=False)
	c.ajouter(membre((0, -0.12, 1.03), (0, -0.12, 1.1), 0.035, 0.03, 10), "tete", clair)
	# Outils repliés le long du carter : sécateur (gauche), râteau (droite).
	c.ajouter(membre((-0.18, -0.2, 0.5), (-0.18, 0.18, 0.5), 0.025, 0.02, 8), "outil_g", sombre)
	c.ajouter(boite((-0.2, 0.22, 0.5), (0.01, 0.1, 0.03), 0.0, (0, 0, 12)), "outil_g", clair, lisse=False)
	c.ajouter(boite((-0.16, 0.22, 0.5), (0.01, 0.1, 0.03), 0.0, (0, 0, -12)), "outil_g", clair, lisse=False)
	c.ajouter(membre((0.18, -0.2, 0.5), (0.18, 0.18, 0.5), 0.025, 0.02, 8), "outil_d", sombre)
	c.ajouter(boite((0.18, 0.2, 0.5), (0.14, 0.02, 0.02)), "outil_d", sombre, lisse=False)
	for i in range(5):
		c.ajouter(boite((0.12 + i * 0.03, 0.22, 0.48), (0.008, 0.008, 0.05)), "outil_d", clair, lisse=False)
	c.objet("G71_corps", arm)

	repos = {"chassis": (0, 0, 0), "mat": (0, 0, 0), "tete": (0, 0, 0), "outil_g": (0, 0, 0), "outil_d": (0, 0, 0)}
	def p(**k):
		d = dict(repos)
		d.update(k)
		return d
	def roule(nom, tete):
		cles = {}
		for i in range(5):
			cles[i * 0.25] = p(roues=(i * 90.0, 0, 0), tete=tete, chassis=(1.5 if i % 2 else 0, 0, 0))
		animation(arm, nom, cles)
	animation(arm, "veille", {0.0: p(), 1.5: p(tete=(0, 0, 18)), 3.0: p(), 4.5: p(tete=(0, 0, -18)), 6.0: p()})
	roule("deplacement", (0, 0, 0))
	roule("retour", (-8, 0, 0))
	deplie = p(outil_g=(16, 0, -10), outil_d=(16, 0, 10), tete=(6, 0, 0))
	animation(arm, "signal", {0.0: p(), 0.5: p(mat=(-6, 0, 0), tete=(10, 0, 0)), 1.0: deplie})
	arme = p(outil_g=(36, 0, -16), outil_d=(30, 0, 18), mat=(-8, 0, 0), tete=(-8, 0, 0), chassis=(-3, 0, 0))
	animation(arm, "anticipation", {0.0: p(), 0.8: deplie, 1.6: arme})
	frappe = p(outil_g=(-10, 0, -4), outil_d=(-14, 0, 6), mat=(8, 0, 0), tete=(4, 0, 0), chassis=(4, 0, 0))
	animation(arm, "attaque", {0.0: arme, 0.15: frappe, 0.5: p(outil_g=(0, 0, -6), outil_d=(0, 0, 8), mat=(4, 0, 0))})
	animation(arm, "recuperation", {0.0: frappe, 1.2: p()})
	animation(arm, "impact", {0.0: p(), 0.06: p(chassis=(-5, 0, 3), mat=(-10, 0, 6), tete=(12, 0, -10)), 0.3: p()})
	animation(arm, "arret", {0.0: p(), 0.6: p(tete=(-10, 0, 0)), 1.2: p(mat=(10, 0, 0), tete=(-28, 0, 0))})
	animation(arm, "neutralise", {0.0: p(), 0.2: p(mat=(0, 0, 9), tete=(10, 0, 14)), 0.45: p(mat=(0, 0, -7), tete=(-8, 0, -12)),
		1.4: p(chassis=(2, 0, 3), mat=(22, 0, 8), tete=(-36, 0, 16), outil_g=(-6, 0, -20), outil_d=(-6, 0, 24))})
	exporter(os.path.join(MODELES, "g71.glb"))


if __name__ == "__main__":
	import sys
	# python3 -I adversaires.py g61 : seulement les modèles nommés (les autres restent tels quels).
	FABRIQUES = {"d41": d41, "g41": g41, "g61": g61, "d71": d71, "g71": g71}
	for nom in (sys.argv[1:] or list(FABRIQUES)):
		FABRIQUES[nom]()
