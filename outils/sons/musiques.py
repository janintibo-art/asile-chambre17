# Compose et enregistre les musiques du jeu (compositions originales, faites pour ASILE).
#
#   python3 -I outils/sons/musiques.py                 -> refait toutes les musiques dans audio/
#   python3 -I outils/sons/musiques.py mus_titre ...   -> seulement les musiques nommées
#
# Il faut numpy, scipy, ffmpeg, fluidsynth et la banque d'instruments FluidR3 (licence MIT, voir
# licences/AUTRES_LICENCES.txt). Les notes sont écrites ici ; la banque n'est pas livrée avec le jeu.
#
# Le motif du jeu est le « 3-1-7 » : troisième, première et septième notes de do mineur
# (mi bémol, do, si). On l'entend dans chaque morceau, et la menace compte 17 temps par mesure.

import os
import re
import struct
import subprocess
import sys
import tempfile
import warnings
import zlib
from multiprocessing import Pool

import numpy as np
from scipy import signal
from scipy.io import wavfile

warnings.filterwarnings("ignore", category=wavfile.WavFileWarning)
SR = 44100
ICI = os.path.dirname(os.path.abspath(__file__))
AUDIO = os.path.normpath(os.path.join(ICI, "..", "..", "audio"))
BANQUE = os.environ.get("BANQUE_SF2", "/usr/share/sounds/sf2/FluidR3_GM.sf2")
MUSIQUES = {}
rng = np.random.default_rng(17)

# Instruments (numéros General MIDI)
PIANO, CELESTA, BOITE, VIBRAPHONE, CLOCHES, ORGUE, ACCORDEON = 0, 8, 10, 11, 14, 19, 21
VIOLON, ALTO, VIOLONCELLE, CONTREBASSE, TREMOLO, PIZZ, TIMBALES = 40, 41, 42, 43, 44, 45, 47
CORDES, CORDES_LENTES, CHOEUR, VOIX_OH = 48, 49, 52, 53
TROMBONE, TUBA, COR, BASSON, CLARINETTE, VERRE = 57, 58, 60, 70, 71, 92

DO, RE, MIB, FA, SOL, LAB, SI = 60, 62, 63, 65, 67, 68, 71

# La berceuse : (note, temps) à trois temps. Elle commence par 3-1-7.
BERCEUSE = [(75, 2), (72, 1), (71, 3), (80, 2), (79, 1), (78, 3),
	(75, 2), (72, 1), (71, 2), (74, 1), (77, 2), (75, 1), (72, 3),
	(79, 2), (75, 1), (74, 3), (68, 1), (71, 1), (74, 1), (72, 3)]
# Son accompagnement, une basse et deux notes par mesure.
ACCORDS = [(48, 55, 63), (47, 55, 62), (41, 56, 60), (42, 57, 60), (48, 55, 63), (47, 53, 62),
	(41, 56, 60), (48, 55, 63), (51, 58, 67), (43, 59, 65), (41, 56, 62), (48, 55, 60)]


def musique(cible, boucle=False):
	"""cible : volume perçu voulu (LUFS). boucle : la fin se fond dans le début."""
	def deco(fn):
		MUSIQUES[fn.__name__] = (fn, cible, boucle)
		return fn
	return deco


# --- Des notes au son -------------------------------------------------------------------

def _var(n):
	r = [n & 0x7F]
	while n > 0x7F:
		n >>= 7
		r.insert(0, (n & 0x7F) | 0x80)
	return bytes(r)


def jouer(programme, notes, duree, nuances=(), glisse=(), accord=0.0):
	"""Rend une piste stéréo. notes : (début, durée, hauteur, force) en secondes ; nuances :
	(temps, 0..1), reliées en ligne droite ; glisse : (temps, demi-tons) ; accord : demi-tons."""
	ev = []
	for d, l, h, f in notes:
		v = int(np.clip(f, 1, 127))
		ev.append((d, 2, bytes([0x90, int(h), v])))
		ev.append((d + l, 1, bytes([0x80, int(h), 0])))
	courbe = list(glisse) or [(0.0, 0.0)]
	pas = np.arange(0, duree, 0.02) if len(courbe) > 1 else [0.0]
	for x, y in zip(pas, np.interp(pas, *zip(*courbe))):
		b = int(np.clip(8192 + (y + accord) / 12.0 * 8192, 0, 16383))
		ev.append((x, 0, bytes([0xE0, b & 0x7F, b >> 7])))
	if len(nuances):
		pas = np.arange(0, duree, 0.03)
		for x, y in zip(pas, np.interp(pas, *zip(*nuances))):
			ev.append((x, 0, bytes([0xB0, 11, int(np.clip(y * 127, 0, 127))])))
	ev.sort(key=lambda e: (e[0], e[1]))
	corps = b"\x00\xFF\x51\x03\x07\xA1\x20" + b"\x00" + bytes([0xC0, programme])
	for c, v in ((101, 0), (100, 0), (6, 12), (38, 0), (7, 110)):
		corps += b"\x00" + bytes([0xB0, c, v])
	avant = 0
	for x, _, octets in ev:
		k = int(round(max(x, 0.0) * 960))
		corps += _var(k - avant) + octets
		avant = k
	corps += _var(max(0, int(duree * 960) - avant)) + b"\xFF\x2F\x00"
	midi = b"MThd" + struct.pack(">IHHH", 6, 0, 1, 480) + b"MTrk" + struct.pack(">I", len(corps)) + corps
	with tempfile.TemporaryDirectory() as d:
		m, w = os.path.join(d, "p.mid"), os.path.join(d, "p.wav")
		with open(m, "wb") as f:
			f.write(midi)
		subprocess.run(["fluidsynth", "-ni", "-q", "-g", "0.6", "-R", "0", "-C", "0", "-r", str(SR),
			"-T", "wav", "-O", "float", "-F", w, BANQUE, m], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
		x = wavfile.read(w)[1].astype(np.float64)
	n = int(duree * SR)
	return np.pad(x, ((0, max(0, n - len(x))), (0, 0)))[:n]


def ligne(melodie, debut, temps, force=80, transpose=0, lie=1.0, hasard=0.0):
	"""Une mélodie (note, temps) devient une liste de notes ; note None : silence."""
	r, x = [], debut
	for h, l in melodie:
		if h is not None:
			r.append((x + rng.uniform(0, hasard), l * temps * lie, h + transpose, force * rng.uniform(0.88, 1.0)))
		x += l * temps
	return r


# --- Traitements ------------------------------------------------------------------------

def filtre(x, genre, fc, ordre=2):
	return signal.sosfilt(signal.butter(ordre, fc, genre, fs=SR, output="sos"), x, axis=0)


def salle(x, duree=4.0, humide=0.5, sombre=3500.0):
	"""Réverbération : un bruit qui s'éteint, différent à gauche et à droite."""
	n = int(duree * SR)
	t = np.arange(n) / SR
	ri = rng.standard_normal((n, 2)) * np.exp(-6.9 * t / duree)[:, None]
	ri[:int(0.018 * SR)] = 0
	ri = filtre(filtre(ri, "low", sombre), "high", 90)
	ri /= np.sqrt((ri ** 2).sum(axis=0))
	return x * (1 - humide * 0.5) + signal.fftconvolve(x, ri, axes=0)[:len(x)] * humide


def bande(x, pleurage=0.004, vitesse=0.6, scintillement=0.0006):
	"""Vieille bande magnétique : la hauteur ondule lentement et tremble."""
	n = len(x)
	t = np.arange(n) / SR
	dec = pleurage * np.sin(2 * np.pi * vitesse * t + 1.3) / vitesse / 6 * SR
	dec += pleurage * np.sin(2 * np.pi * vitesse * 0.37 * t) / vitesse / 2.5 * SR
	dec += scintillement * np.sin(2 * np.pi * 7.3 * t) / 7.3 * SR
	i = np.clip(np.arange(n) + dec, 0, n - 1)
	return np.stack([np.interp(i, np.arange(n), x[:, c]) for c in (0, 1)], axis=1)


def ralentir(x, debut, fin_vitesse):
	"""La bande s'arrête : à partir de `debut` (s), la vitesse descend jusqu'à fin_vitesse."""
	n = len(x)
	v = np.interp(np.arange(n) / SR, [0, debut, n / SR], [1, 1, fin_vitesse])
	i = np.cumsum(v)
	return np.stack([np.interp(i, np.arange(n), x[:, c], right=0) for c in (0, 1)], axis=1)


def envers(x):
	return x[::-1].copy()


def place(x, p):
	"""Place une piste entre la gauche (-1) et la droite (1)."""
	m = x.mean(axis=1)
	a = (p + 1) * np.pi / 4
	return np.stack([m * np.cos(a), m * np.sin(a)], axis=1) * 1.2 + x * 0.15


def courbe(duree, points):
	return np.interp(np.arange(int(duree * SR)) / SR, *zip(*points))[:, None]


def grave(duree, f, battement=0.07, force=0.2):
	"""Une basse très profonde, deux sons presque pareils qui battent lentement."""
	t = np.arange(int(duree * SR)) / SR
	x = np.stack([np.sin(2 * np.pi * f * t) + 0.6 * np.sin(2 * np.pi * (f + battement) * t),
		np.sin(2 * np.pi * f * t + 0.4) + 0.6 * np.sin(2 * np.pi * (f - battement) * t)], axis=1)
	# Un peu d'harmoniques, pour qu'on l'entende aussi sur les petits haut-parleurs du casque.
	return (np.tanh(1.8 * x) * 0.6 + 0.25 * np.stack([np.sin(4 * np.pi * f * 1.003 * t)] * 2, axis=1)) * force * 0.5


def souffle(duree, bas, haut, lenteur=6.0):
	"""De l'air qui passe : un bruit filtré qui enfle et retombe."""
	n = int(duree * SR)
	x = filtre(rng.standard_normal((n, 2)), "band", [bas, haut])
	k = int(duree / lenteur) + 3
	pts = np.linspace(0, duree, k)
	return x * np.stack([np.interp(np.arange(n) / SR, pts, rng.uniform(0.1, 1.0, k)) for _ in (0, 1)], axis=1)


def verre(duree, notes, attaque=2.5):
	"""Verres frottés : sons presque purs, trop propres. notes : (début, durée, fréquence, force)."""
	n = int(duree * SR)
	x = np.zeros((n, 2))
	for d, l, f, g in notes:
		k = int(min(l, duree - d) * SR)
		t = np.arange(k) / SR
		env = np.minimum(1, t / attaque) * np.minimum(1, (t[-1] - t) / attaque)
		vib = 0.0025 * np.sin(2 * np.pi * 4.6 * t) / 4.6 * f * 2 * np.pi
		s = np.sin(2 * np.pi * f * t + vib) + 0.12 * np.sin(2 * np.pi * f * 2.756 * t)
		s2 = np.sin(2 * np.pi * (f + 0.8) * t) + 0.12 * np.sin(2 * np.pi * f * 2.76 * t)
		i = int(d * SR)
		x[i:i + k] += np.stack([s, s2], axis=1) * (env ** 2 * g)[:, None]
	return x


def coeur(duree, instants, force=0.7):
	n = int(duree * SR)
	x = np.zeros(n)
	t = np.arange(int(0.45 * SR)) / SR
	for d in instants:
		for ecart, g in ((0.0, 1.0), (0.27, 0.7)):
			c = np.sin(2 * np.pi * (46 * t + 9 * (1 - np.exp(-t * 30)))) * np.exp(-t * 13) * g
			i = int((d + ecart) * SR)
			if i + len(c) < n:
				x[i:i + len(c)] += c
	x = np.tanh(x * 2) * 0.5
	return np.stack([x, x], axis=1) * force


def grappe(base, combien, d, l, f):
	"""Une grappe de demi-tons serrés (le grincement des films d'horreur)."""
	return [(d + rng.uniform(0, 0.12), l, base + k, f) for k in range(combien)]


# --- Les morceaux -----------------------------------------------------------------------

@musique(-20)
def mus_titre():
	"""Accueil : la berceuse à la boîte à musique, puis les cordes et le chœur la rattrapent."""
	D, T = 84.0, 0.62
	debut = 5.0
	fin = debut + 36 * T
	boite = jouer(BOITE, ligne(BERCEUSE, debut, T, 92, 0, 1.6, 0.03), D)
	accomp = [n for i, a in enumerate(ACCORDS) for n in ligne([(a[0] + 12, 1), (a[1] + 12, 1), (a[2] + 12, 1)], debut + i * 3 * T, T, 52, 0, 1.5, 0.02)]
	boite = bande(boite + jouer(BOITE, accomp, D) * 0.7, 0.006, 0.5)
	# Deuxième tour : plus grave, joué par le violon, la boîte se dérègle et ralentit.
	d2, T2 = fin + 2.5, 0.86
	violon = jouer(VIOLON, ligne(BERCEUSE, d2, T2, 74, 0, 1.02), D, [(0, .5), (d2, .35), (d2 + 14, .8), (d2 + 30, 1), (D, .3)], accord=-0.12)
	boite2 = jouer(BOITE, ligne(BERCEUSE, d2 + 0.09, T2, 62, 0, 1.4, 0.06), D, accord=-0.5)
	basses = [(d2 + i * 3 * T2, 3 * T2 + 0.3, h, 70) for i, a in enumerate(ACCORDS) for h in (a[0] - 12, a[0])]
	cordes = jouer(CORDES_LENTES, basses + [(d2 + i * 3 * T2, 3 * T2 + 0.4, h, 48) for i, a in enumerate(ACCORDS) for h in a[1:]], D, [(0, .3), (d2, .3), (d2 + 25, .9), (D, .4)])
	choeur = jouer(CHOEUR, [(1, 11, 48, 60), (1, 11, 55, 50), (12, 10, 47, 60), (12, 10, 54, 50)] + [(d2 + i * 3 * T2, 3 * T2 + 0.3, a[2], 60) for i, a in enumerate(ACCORDS)], D, [(0, 0), (6, .6), (20, .25), (d2 + 8, .3), (d2 + 28, 1), (D, .5)])
	trem = jouer(TREMOLO, grappe(83, 5, D - 16, 11, 60), D, [(0, 0), (D - 16, 0), (D - 6, .9), (D - 5, 0), (D, 0)])
	x = boite * 1.1 + boite2 * courbe(D, [(0, 1), (d2 + 15, 1), (d2 + 29, 0.3)]) * 0.7 + violon * 0.75 + cordes * 0.9 + choeur * 0.8 + trem * 0.5
	return salle(x, 5.0, 0.55) + grave(D, 32.7, 0.09, 0.09) * courbe(D, [(0, 0), (8, 1), (D - 8, 1), (D, 0)])


@musique(-22)
def mus_chambre():
	"""Chapitre 1 : un piano désaccordé, quelques notes, et quelqu'un qui fredonne derrière le mur."""
	D = 100.0
	motif = [(4, 5, 75, 58), (5.6, 5, 72, 52), (7.6, 8, 71, 60), (7.7, 8, 48, 46),
		(17, 5, 75, 56), (18.5, 5, 72, 50), (20.5, 5, 71, 54), (22.4, 8, 66, 62), (22.5, 8, 41, 50),
		(33, 4, 80, 54), (34.1, 4, 79, 50), (35.8, 8, 78, 58), (36, 8, 42, 52), (36, 8, 48, 40),
		(48, 5, 63, 60), (49.7, 5, 60, 56), (51.9, 9, 59, 66), (52, 9, 35, 60), (52, 9, 36, 48),
		(70, 5, 75, 50), (71.7, 5, 72, 46), (74, 9, 71, 52), (74.2, 9, 47, 44), (84, 9, 87, 40), (85.8, 9, 84, 36), (88, 9, 83, 44)]
	droit = jouer(PIANO, motif, D)
	faux = jouer(PIANO, motif, D, accord=-0.38)
	piano = filtre(bande(droit * 0.8 + faux * 0.55, 0.005, 0.35), "low", 3200)
	fredonne = ligne(BERCEUSE[:12], 54, 0.95, 60, -12, 1.05)
	voix = jouer(VOIX_OH, fredonne, D, [(0, 0), (54, .3), (62, .75), (76, .7), (83, 0), (D, 0)], accord=-0.2)
	voix = salle(filtre(voix, "band", [250, 1500]), 3.0, 0.8, 1800)
	aigu = jouer(CORDES, [(12, 16, 95, 38), (13, 15, 96, 34), (60, 22, 94, 40), (64, 18, 95, 38)], D, [(0, 0), (12, 0), (24, .55), (29, 0), (60, 0), (78, .7), (83, 0), (D, 0)])
	contre = jouer(CONTREBASSE, [(24, 12, 29, 60), (40, 11, 30, 60), (52, 14, 28, 66), (74, 15, 29, 60)], D, [(0, .5), (24, .2), (30, .8), (36, .1), (40, .2), (46, .8), (51, .1), (60, .9), (67, .1), (74, .2), (82, .8), (90, 0)])
	x = piano * 1.3 + voix * 0.55 + aigu * 0.35 + contre * 0.7
	return salle(x, 4.5, 0.55, 2600) + grave(D, 34.6, 0.06, 0.05) * courbe(D, [(0, 0), (10, 1), (90, 1), (D, 0)])


@musique(-21)
def mus_aile():
	"""Chapitre 2 : un violoncelle traîne, une valse d'enfants revient par morceaux et à l'envers."""
	D = 104.0
	cello = jouer(VIOLONCELLE, [(3, 6, 39, 74), (9, 5, 36, 72), (14, 10, 35, 80), (28, 6, 44, 74), (34, 5, 43, 72), (39, 10, 42, 82),
		(56, 5, 51, 78), (61, 5, 48, 76), (66, 11, 47, 86), (80, 6, 39, 74), (86, 12, 35, 78)], D,
		[(0, .3), (6, .9), (9, .5), (12, .9), (14, .5), (19, 1), (24, .1), (28, .4), (38, .9), (43, 1), (49, .1), (56, .5), (70, 1), (77, .1), (80, .5), (90, .9), (98, 0)],
		[(0, 0), (8.2, 0), (9, -0.35), (9.8, 0), (13.2, 0), (14, 0.3), (16, 0), (43, 0), (49, -1.2), (52, 0), (70, 0), (77, -2.0), (79, 0), (90, 0), (98, -1.5)])
	double = jouer(ALTO, [(16, 8, 54, 56), (41, 8, 61, 56), (68, 9, 66, 62), (88, 9, 54, 54)], D, [(0, .2), (16, 0), (21, .8), (24, 0), (41, 0), (46, .8), (49, 0), (68, 0), (74, 1), (77, 0), (88, 0), (93, .7), (97, 0), (D, 0)], accord=0.18)
	T = 0.5
	valse = [n for i, a in enumerate(ACCORDS[:8]) for n in [(i * 3 * T, .3, a[0] + 12, 60), (i * 3 * T + T, .2, a[1] + 12, 46), (i * 3 * T + 2 * T, .2, a[2] + 12, 46)]]
	d = 16.0
	manege = jouer(CELESTA, ligne(BERCEUSE[:13], 0.5, T, 84, 0, 1.3), d) + jouer(PIZZ, [(a + 0.5, b, c, f) for a, b, c, f in valse], d) * 0.6
	manege = filtre(bande(manege, 0.02, 0.7), "band", [350, 3400])
	x = cello * 1.0 + double * 0.55
	loin = np.zeros_like(x)
	for quand, son, g in ((23.0, manege, 0.55), (46.0, envers(manege), 0.75), (74.0, ralentir(manege, 4.0, 0.35), 0.9)):
		i = int(quand * SR)
		loin[i:i + len(son)] += son * g
	enfants = jouer(VOIX_OH, [(50, 6, 75, 60), (56, 5, 72, 56), (61, 9, 71, 64), (50.2, 6, 76, 40), (61.3, 9, 72, 44)], D, [(0, 0), (50, 0), (54, .8), (60, .6), (66, .9), (71, 0), (D, 0)])
	return salle(x, 4.5, 0.5, 3000) + salle(loin, 6.0, 0.85, 2200) * 0.8 + salle(enfants, 6.0, 0.8, 3000) * 0.45


@musique(-21)
def mus_archives():
	"""Chapitre 3 : des cordes pincées qui comptent, un basson, et des bandes qui se souviennent mal."""
	D, T = 102.0, 0.75
	pas = []
	suite = [48, None, 51, None, 47, 48, None]
	for k in range(int(88 / T)):
		h = suite[k % 7]
		if h is not None and not (44 < k < 52 or 88 < k < 98):
			pas.append((3 + k * T, 0.3, h - (12 if k % 14 == 0 else 0), 66 if k % 7 == 0 else 50))
	pizz = jouer(PIZZ, pas, D)
	basson = jouer(BASSON, ligne([(51, 2), (48, 2), (47, 5), (None, 3), (56, 2), (55, 2), (54, 6)], 14, T, 70) + ligne([(51, 2), (48, 2), (47, 4), (50, 2), (53, 2), (52, 7)], 56, T, 74), D, accord=-0.1)
	clar = jouer(CLARINETTE, ligne([(63, 2), (60, 2), (59, 6)], 32, T, 58) + ligne([(63, 2), (60, 2), (59, 8)], 57.5, T, 62) + [(80, 9, 54, 56), (82, 8, 53, 56)], D, accord=0.12)
	b = 13.0
	souvenir = jouer(PIANO, ligne(BERCEUSE[:9], 0.3, 0.55, 80, 0, 1.4), b) + jouer(CORDES, [(0.2, 6, 60, 40), (0.2, 6, 63, 40), (6, 6, 59, 40), (6, 6, 62, 40)], b)
	souvenir = filtre(bande(souvenir, 0.03, 0.9, 0.003), "band", [400, 2600]) * 1.4
	x = pizz * 1.0 + basson * 0.8 + clar * 0.55
	mem = np.zeros_like(x)
	for quand, son, g in ((38.0, envers(souvenir), 0.8), (68.0, ralentir(souvenir, 3.0, 0.3), 0.9), (84.0, envers(ralentir(souvenir, 2.0, 0.5)), 0.6)):
		i = int(quand * SR)
		mem[i:i + len(son)] += son * g
	# Les cordes ne jouent que des demi-tons serrés, très doucement, et montent sans arriver.
	nappe = jouer(TREMOLO, grappe(66, 5, 36, 16, 50) + grappe(71, 6, 72, 22, 54), D, [(0, 0), (36, 0), (49, .75), (51, 0), (72, 0), (92, .95), (93.5, 0), (D, 0)], [(0, 0), (36, 0), (51, 1.2), (60, 0), (72, 0), (93, 3)])
	return salle(x, 2.6, 0.45, 3500) + salle(mem, 5.0, 0.7, 2500) * 0.8 + salle(nappe, 4.0, 0.6) * 0.5 + grave(D, 36.7, 0.05, 0.04) * courbe(D, [(0, 0), (30, 1), (92, 1), (D, 0)])


@musique(-20)
def mus_sous_sol():
	"""Chapitre 4 : un cœur, des cuivres sous la terre, une cloche qu'on a noyée."""
	D = 108.0
	cuivres = jouer(TUBA, [(6, 8, 27, 80), (16, 8, 24, 80), (26, 12, 23, 90), (52, 8, 27, 84), (62, 8, 24, 84), (72, 14, 23, 96)], D,
		[(0, 0), (6, 0), (11, .8), (14, 0), (16, 0), (21, .8), (24, 0), (26, 0), (34, 1), (38, 0), (52, 0), (57, .8), (60, 0), (62, 0), (67, .9), (70, 0), (72, 0), (81, 1), (86, 0), (D, 0)])
	tromb = jouer(TROMBONE, [(28, 10, 35, 70), (28, 10, 36, 66), (74, 12, 35, 84), (74, 12, 36, 80), (74, 12, 42, 76)], D, [(0, 0), (28, 0), (36, .8), (38, 0), (74, 0), (84, 1), (86, 0), (D, 0)], [(0, 0), (28, 0), (38, -1), (50, 0), (74, 0), (86, 1.5)])
	n = 14.0
	cloche = jouer(CLOCHES, [(0.2, 12, 63, 90)], n), jouer(CLOCHES, [(0.2, 12, 60, 90)], n), jouer(CLOCHES, [(0.2, 12, 59, 96)], n)
	eau = np.zeros((int(D * SR), 2))
	for quand, k in ((40, 0), (44.5, 1), (49, 2), (88, 0), (91.5, 1), (95, 2)):
		grosse = signal.resample_poly(cloche[k], 5, 2, axis=0)  # plus lente, plus grave
		i = int(quand * SR)
		grosse = grosse[:len(eau) - i]
		eau[i:i + len(grosse)] += grosse
	eau = filtre(bande(eau, 0.012, 0.8), "low", 1100) * courbe(D, [(0, 1), (99, 1), (D, 0)])
	bat = [4 + k * 1.55 for k in range(16)] + [52 + k * 1.3 for k in range(12)] + [68 + k * 0.92 for k in range(19)]
	racle = jouer(CONTREBASSE, grappe(28, 4, 60, 25, 70), D, [(0, 0), (60, 0), (82, .8), (85, 0), (D, 0)])
	racle += jouer(TREMOLO, grappe(78, 7, 70, 15.6, 70), D, [(0, 0), (70, 0), (85, .8), (85.8, 0), (D, 0)], [(0, 0), (70, -4), (85.6, 2)]) * 0.6
	air = souffle(D, 90, 420, 7.0) * 0.05 * courbe(D, [(0, 0), (8, 1), (98, 1), (D, 0)])
	x = cuivres * 1.1 + tromb * 0.6 + racle * 0.7 + eau * 1.5
	return salle(x, 6.0, 0.55, 1800) + coeur(D, bat, 0.42) + salle(air, 4.0, 0.5, 900) + grave(D, 29.1, 0.11, 0.08) * courbe(D, [(0, 0), (6, 1), (86, 1), (90, .3), (D, 0)])


@musique(-22)
def mus_labo():
	"""Chapitre 5 : trop propre. Des verres frottés, un vibraphone sans émotion, un orgue très haut."""
	D = 104.0
	hz = lambda m: 440.0 * 2 ** ((m - 69) / 12.0)
	v = []
	for d, l, m, g in ((2, 14, 75, .10), (9, 14, 72, .10), (17, 18, 71, .12), (24, 12, 71.6, .08), (38, 14, 80, .08), (44, 14, 79, .08), (50, 16, 78, .10),
			(53, 14, 78.45, .08), (68, 13, 87, .055), (73, 13, 84, .055), (78, 18, 83, .07), (81, 15, 83.35, .06), (40, 30, 59, .10), (72, 26, 58.8, .11), (72, 26, 60, .08)):
		v.append((d, l, hz(m), g))
	vitres = verre(D, v)
	serie = [75, 72, 71, 78, 80, 74, 77, 73, 70, 76, 79, 81]  # les douze notes, sans préférence
	vib = jouer(VIBRAPHONE, [(20 + k * 1.7, 1.5, serie[k % 12], 46) for k in range(12)] + [(56 + k * 1.7, 1.5, serie[-1 - k % 12], 48) for k in range(12)] + [(86, 5, 75, 50), (87.7, 5, 72, 46), (89.4, 7, 71, 52)], D)
	orgue = jouer(ORGUE, [(60, 24, 84, 40), (63, 21, 85, 40), (66, 18, 91, 40)], D, [(0, 0), (60, 0), (80, .5), (84, 0), (D, 0)])
	choeur = jouer(CHOEUR, [(30, 14, 59, 50), (30, 14, 60, 50), (76, 18, 47, 60), (76, 18, 54, 56), (76, 18, 59, 56), (76, 18, 60, 56)], D, [(0, 0), (30, 0), (38, .6), (43, 0), (76, 0), (87, .9), (94, 0), (D, 0)])
	pouls = np.zeros((int(D * SR), 2))
	t = np.arange(int(0.5 * SR)) / SR
	for k in range(38):
		i = int((10 + k * 2.2) * SR)
		pouls[i:i + len(t)] += (np.sin(2 * np.pi * 61.7 * t) * np.sin(np.pi * t / 0.5) ** 2)[:, None] * 0.16
	return salle(vitres * 0.4 + vib * 1.5 + orgue * 0.5 + choeur * 1.0, 6.5, 0.6, 5500) + pouls


@musique(-21)
def mus_sortie():
	"""Chapitre 6 : la musique d'accueil de la clinique. Souriante. Puis elle ne l'est plus."""
	T = 0.42
	d = 48.0
	joli = [(76, 2), (72, 1), (71, 2), (72, 1), (69, 2), (67, 1), (67, 3), (74, 2), (71, 1), (69, 2), (71, 1), (72, 2), (76, 1), (79, 3),
		(76, 2), (72, 1), (71, 2), (72, 1), (81, 2), (79, 1), (77, 3), (76, 1), (77, 1), (74, 1), (71, 2), (74, 1), (72, 6)]
	acc = [(48, 64, 67), (48, 64, 69), (41, 60, 65), (43, 59, 65), (43, 59, 65), (43, 59, 65), (48, 64, 67), (48, 64, 67),
		(48, 64, 67), (48, 64, 69), (41, 60, 65), (41, 60, 65), (43, 59, 65), (43, 59, 65), (48, 64, 67), (48, 64, 67)]
	mel, basse, contretemps = [], [], []
	for tour in range(2):
		o = 1.0 + tour * 48 * T
		mel += ligne(joli, o, T, 78, 0, 0.95, 0.01)
		for i, (a, b, c) in enumerate(acc):
			x = o + i * 3 * T
			basse.append((x, .3, a, 66))
			contretemps += [(x + k * T, .16, h, 42) for k in (1, 2) for h in (b, c)]
	accueil = jouer(VIBRAPHONE, mel, d) + jouer(CLARINETTE, [n for n in mel if n[0] > 21], d) * 0.45 + jouer(PIZZ, basse, d) * 0.9 + jouer(ACCORDEON, contretemps, d) * 0.22
	# Le haut-parleur : la bande commence à se tordre, puis s'enfonce.
	accueil = np.pad(accueil, ((0, int(22 * SR)), (0, 0)))
	n = len(accueil)
	t = np.arange(n) / SR
	v = np.interp(t, [0, 20, 26, 28, 36, 50, 62, 70], [1, 1, .97, 1.0, .92, .72, .42, .2])
	v = v * (1 + np.interp(t, [0, 18, 40, 70], [.001, .003, .025, .05]) * np.sin(2 * np.pi * 0.55 * t))
	i = np.cumsum(v)
	accueil = np.stack([np.interp(i, np.arange(n), accueil[:, c], right=0) for c in (0, 1)], axis=1)
	accueil = filtre(accueil, "band", [320, 4200]) * np.interp(t, [0, 1, 50, 68, 70], [0, 1, 1, .4, 0])[:, None]
	D = 104.0
	x = np.zeros((int(D * SR), 2))
	x[:n] += accueil * 1.2
	cordes = jouer(CORDES_LENTES, [(30, 10, 47, 60), (30, 10, 48, 50), (40, 12, 42, 64), (40, 12, 47, 54), (52, 12, 35, 74), (52, 12, 41, 64), (52, 12, 48, 60), (66, 9, 39, 74), (75, 7, 36, 74), (82, 16, 35, 80), (82, 16, 47, 60), (82, 16, 54, 60)], D, [(0, 0), (30, 0), (48, .6), (60, 1), (66, .7), (90, .9), (98, 0), (D, 0)])
	boite = bande(jouer(BOITE, ligne(BERCEUSE[:6], 69, 0.95, 70, 0, 1.4, 0.04), D, accord=-0.3), 0.012, 0.6)
	rire = jouer(TREMOLO, grappe(80, 6, 54, 11, 60), D, [(0, 0), (54, 0), (64, .8), (65, 0), (D, 0)], [(0, 0), (54, 2), (65, -5)])
	return salle(x, 1.6, 0.35, 3500) + salle(cordes * 0.9 + boite * 0.8 + rire * 0.4, 5.0, 0.55, 3000)


@musique(-21)
def mus_cour():
	"""Chapitre 7 : un violon seul dans le vent, un chœur trop loin pour être rassurant, le glas."""
	D = 112.0
	T = 1.15
	violon = jouer(VIOLON, ligne([(75, 2), (72, 1), (71, 4), (None, 2), (80, 2), (79, 1), (78, 5)], 12, T, 72, 0, 1.03) + ligne([(63, 2), (60, 1), (59, 4), (None, 1), (75, 2), (74, 1), (80, 3), (83, 6)], 62, T, 78, 0, 1.03), D,
		[(0, .3), (14, .6), (20, .8), (25, .3), (28, .7), (34, .9), (39, 0), (62, .4), (70, .9), (76, .5), (84, 1), (93, 0), (D, 0)],
		[(0, 0), (15.2, 0), (15.6, .25), (16.2, 0), (33, 0), (39, -.7), (45, 0), (86, 0), (93, -1.5)], -0.06)
	glas = jouer(CLOCHES, [(3, 12, 48, 70), (24, 12, 48, 64), (45, 12, 47, 72), (59, 12, 48, 66), (80, 12, 47, 74), (94, 14, 48, 60)], D)
	glas = salle(filtre(glas, "low", 1800), 7.0, 0.85, 1500)
	choeur = jouer(CHOEUR, [(38, 9, 51, 60), (38, 9, 58, 54), (47, 8, 48, 60), (47, 8, 56, 54), (55, 9, 47, 66), (55, 9, 54, 58), (55, 9, 62, 54), (78, 18, 47, 70), (78, 18, 48, 62), (78, 18, 59, 62), (78, 18, 66, 58)], D,
		[(0, 0), (38, 0), (46, .7), (54, .6), (60, .9), (64, 0), (78, 0), (91, 1), (96, 0), (D, 0)])
	bas = jouer(CONTREBASSE, [(20, 18, 24, 66), (55, 12, 23, 70), (78, 18, 23, 74)], D, [(0, 0), (20, 0), (30, .8), (38, 0), (55, 0), (62, .8), (67, 0), (78, 0), (90, 1), (96, 0), (D, 0)])
	vent = souffle(D, 260, 900, 5.0) * 0.045 * courbe(D, [(0, 0), (8, 1), (100, 1), (D, 0)])
	return salle(violon * 1.7 + bas * 0.6, 5.0, 0.6, 3200) + salle(choeur, 8.0, 0.85, 1900) * 0.5 + glas * 1.1 + vent * 1.3


@musique(-24)
def mus_pavillon():
	"""Chapitre 8 : une valse d'accueil trop gentille, au piano feutré. Chaque phrase compte cinq
	notes ; à la reprise, la cinquième manque et personne ne le remarque. La boîte à musique, elle,
	s'en souvient une seule fois, de loin."""
	D, T = 84.0, 0.74
	phrases = [(75, 79, 82, 80, 79), (72, 75, 79, 77, 75), (74, 77, 80, 79, 77), (70, 74, 79, 77, 75)]
	rythme = (1, 1, 2, 1, 4)
	basses = [(51, 58, 67), (48, 55, 63), (53, 60, 68), (46, 56, 62)]
	notes, gauche = [], []
	for tour, debut in enumerate((3.0, 34.0)):
		for i, ph in enumerate(phrases):
			x = debut + i * 9 * T
			for k, (h, l) in enumerate(zip(ph, rythme)):
				if tour == 0 or k < 4:
					# La reprise tombe exactement sur le temps : elle a été recopiée au propre.
					flou = rng.uniform(0, 0.05) if tour == 0 else 0.0
					notes.append((x + flou, l * T * 1.5, h, 56 - 3 * tour + (4 if k == 2 else 0)))
				x += l * T
			for mesure in range(2):
				b = debut + (i * 9 + mesure * 3) * T
				gauche += [(b, 2.6 * T, basses[i][0], 40), (b + T, 1.6 * T, basses[i][1], 30), (b + 2 * T, 1.6 * T, basses[i][2], 28)]
	# La dernière phrase hésite, puis s'arrête sur une note qui n'appartient pas à la valse.
	notes += [(64.0, 3, 75, 46), (65.2, 3, 79, 44), (66.6, 6, 82, 46), (70.6, 9, 78, 34)]
	gauche += [(64.0, 6, 51, 34), (70.6, 10, 47, 34)]
	piano = filtre(jouer(PIANO, notes + gauche, D), "low", 1900)
	boite = jouer(BOITE, [(34.0 + (i * 9 + 5) * T + 0.12, 3, phrases[i][4] + 12, 44) for i in (2,)] + [(76.0, 5, 91, 34)], D, accord=-0.3)
	fond = jouer(CORDES_LENTES, [(34, 14, 63, 34), (47, 14, 60, 34), (64, 14, 59, 36), (64, 14, 66, 30)], D, [(0, 0), (36, .25), (58, .3), (68, .5), (80, 0), (D, 0)])
	return salle(bande(piano, 0.0035, 0.45) + boite * 0.8 + fond * 0.4, 3.0, 0.45, 2600)


@musique(-24)
def mus_controle():
	"""Chapitre 9 : une station qui émet dans le vide. Cinq bips par appel ; dès le milieu du morceau
	il n'en reste que quatre, et le silence du cinquième dure exactement sa place. Tout à la fin, le
	cinquième répond, seul, de très loin."""
	D, T = 92.0, 0.62
	bips, basse = [], []
	for k in range(13):
		x = 4.0 + k * 10 * T
		for j in range(5 if k < 6 else 4):
			bips.append((x + j * T, 0.16, 83, 74 - 4 * j))
		basse.append((x, 9 * T, (36, 36, 32, 31, 36, 29)[k % 6], 74))
	poste = filtre(jouer(VIBRAPHONE, bips, D) + jouer(VERRE, [(a, .3, h, f - 26) for a, _, h, f in bips], D) * 0.4, "low", 2600)
	# 3-1-7 au vibraphone, comme entendu au téléphone ; l'orgue répond juste à côté.
	appel = []
	for x in (16.4, 41.2, 66.0):
		appel += [(x, 3, 75, 62), (x + 4 * T, 3, 72, 58), (x + 8 * T, 7, 71, 66)]
	voix = filtre(filtre(jouer(VIBRAPHONE, appel, D, glisse=[(0, 0), (40, 0), (60, -.35), (D, -.5)]), "high", 420), "low", 2300)
	orgue = jouer(ORGUE, [(22, 13, 47, 44), (22, 13, 54, 40), (47, 14, 48, 46), (47, 14, 54, 44), (47, 14, 59, 40), (70, 14, 47, 48), (70, 14, 48, 40), (70, 14, 53, 44)], D,
		[(0, 0), (22, 0), (28, .5), (35, .1), (47, 0), (54, .7), (61, .1), (70, 0), (78, .9), (84, .1), (D, 0)])
	cordes = jouer(TREMOLO, grappe(66, 6, 50, 14, 60) + grappe(71, 7, 71, 13, 66), D, [(0, 0), (50, 0), (62, .5), (64, 0), (71, 0), (82, .7), (84.5, 0), (D, 0)])
	respire = [p for x, l, _, _ in basse for p in ((x, .1), (x + l * .45, .9), (x + l * .97, .05))]
	contre = salle(jouer(CONTREBASSE, basse, D, [(0, 0)] + respire + [(D, 0)]), 4.0, 0.4, 900)
	fin = jouer(VIBRAPHONE, [(87.0, 4, 83, 40)], D)
	onde = souffle(D, 700, 2400, 3.0) * 0.03 * courbe(D, [(0, 0), (4, 1), (82, 1), (85, .15), (D, 0)])
	return salle(poste * 1.25, 2.2, 0.35, 3000) + salle(bande(voix, 0.005, 0.7), 5.0, 0.65, 2400) + salle(orgue * 0.45 + cordes * 0.4, 7.0, 0.8, 1700) + contre * 0.42 + salle(fin, 8.0, 0.9, 1600) * 0.8 + onde


@musique(-24)
def mus_perimetre():
	"""Chapitre 10 : l'aube, dehors. Pour la première fois le motif 3-1-7 se termine : le si monte au do,
	et la berceuse passe en majeur. Une cloche de village compte six coups ; tout à la fin,
	le même motif revient de très loin, du côté de l'asile, et lui ne se termine toujours pas."""
	D, T = 104.0, 0.86
	# Des accords ouverts, sans tierce d'abord, puis mi bémol majeur : la lumière monte.
	nappes = [(2, 15, (36, 43, 55)), (16, 14, (39, 46, 58, 65)), (29, 14, (32, 44, 51, 60)), (42, 14, (39, 51, 58, 67)),
		(55, 14, (34, 46, 53, 62)), (68, 14, (32, 44, 51, 63, 68)), (81, 17, (39, 46, 55, 63, 70))]
	cordes = jouer(CORDES_LENTES, [(x, l, h, 52) for x, l, hs in nappes for h in hs], D,
		[(0, .15), (10, .4), (29, .5), (55, .75), (70, .95), (82, .6), (95, .15), (D, 0)])
	# Le motif, à la clarinette, puis au cor : mi bémol, do, si... do.
	appel = []
	for x in (9.0, 32.0, 57.0):
		appel += ligne([(75, 1.5), (72, 1), (71, 2), (72, 3.5)], x, T, 66, -12 if x > 50 else 0, 1.02, 0.03)
	clar = jouer(CLARINETTE, [n for n in appel if n[0] < 50], D)
	cor = jouer(COR, [n for n in appel if n[0] > 50], D)
	# La berceuse en majeur, au piano, à peine jouée : mi bémol majeur au lieu de do mineur.
	majeur = {75: 79, 72: 75, 71: 74, 80: 80, 79: 79, 78: 77, 74: 77, 77: 80, 68: 72}
	air = ligne([(majeur[h], l) for h, l in BERCEUSE[:13]], 42.4, T, 50, 0, 1.6, 0.04)
	piano = jouer(PIANO, air + [(x + k * T * 1.5, 4, h, 34) for x, _, hs in nappes[3:6] for k, h in enumerate((hs[0] + 12, hs[1], hs[2]))], D)
	# Des oiseaux qui n'en sont pas : trois notes de célesta, jamais au même endroit.
	oiseaux = []
	for x in (14.2, 22.6, 27.9, 38.5, 52.1, 64.3, 73.8, 79.6):
		oiseaux += [(x + k * 0.13, 0.5, 87 + d, 40 - 4 * k) for k, d in enumerate(((0, 3, 0), (7, 5, 3), (3, 0, 7))[int(x) % 3])]
	celesta = jouer(CELESTA, oiseaux, D)
	# Six coups au village ; à la fin, du côté de l'asile, trois coups faux.
	cloche = jouer(CLOCHES, [(18 + k * 2.4, 4, 63, 44) for k in range(6)], D)
	fausse = jouer(CLOCHES, [(83 + k * 2.4, 4, 59, 34) for k in range(3)], D, accord=-0.4)
	loin = filtre(jouer(BOITE, ligne([(75, 1.5), (72, 1), (71, 6)], 90.5, T * 1.25, 58, 12), D, accord=-0.35), "low", 2600)
	bas = grave(D, 41.2, 0.06) * courbe(D, [(0, 0), (4, .5), (30, .25), (55, .1), (80, .15), (90, .9), (99, .5), (D, 0)])
	air_libre = souffle(D, 260, 1500, 7.0) * 0.022 * courbe(D, [(0, 0), (3, 1), (95, 1), (D, 0)])
	return salle(cordes * 0.62, 6.0, 0.6, 3000) + salle(clar * 0.85 + cor * 0.7, 5.0, 0.6, 3200) + salle(piano, 3.5, 0.45, 3600) \
		+ salle(place(celesta, 0.5) * 0.7, 5.0, 0.7, 5000) + salle(place(cloche, 0.6) * 0.35 + place(fausse, -0.7) * 0.4, 7.0, 0.85, 1500) \
		+ salle(place(bande(loin, 0.006, 0.7), -0.6), 7.0, 0.85, 2200) * 0.9 + bas * 0.5 + air_libre


def _menace(D, mesure, bars, aigu, cloche=False):
	"""La menace : 17 petits temps par mesure (4+4+4+5), on ne peut jamais marcher dessus."""
	q = mesure / 17
	graves, coups, cuivre = [], [], []
	for b in range(bars):
		x = b * mesure
		base = [36, 36, 39, 35][(b // 2) % 4]
		for k in range(17):
			fort = k in (0, 4, 8, 12, 16)
			if b < 2 and not fort:
				continue
			graves.append((x + k * q, q * 0.75, base + (1 if k in (3, 11) else 0) + (12 if k == 16 else 0), 112 if fort else 72))
		coups += [(x + k * q, 0.5, 36 if k else 31, f) for k, f in ((0, 118), (4, 70), (8, 84), (12, 70), (14, 80), (16, 100)) if b >= 2 or k == 0]
	for i, h in enumerate((39, 36, 35, 35)):
		l = bars * mesure / 4
		cuivre += [(i * l, l * 0.94, h, 92), (i * l, l * 0.94, h - 12, 90)] + ([(i * l, l * 0.94, h + 6, 84)] if i == 3 else [])
	m4 = bars * mesure / 4
	x = jouer(CONTREBASSE, graves, D) * 0.9 + jouer(VIOLONCELLE, [(a, b, c + 12, f) for a, b, c, f in graves], D) * 0.6 + jouer(TIMBALES, coups, D) * 0.95
	x += jouer(TROMBONE, cuivre, D, [p for i in range(4) for p in ((i * m4, .15), (i * m4 + m4 * .85, .55 + .12 * i), (i * m4 + m4 * .97, .1))] + [(D, 0)]) * 0.55
	haut = grappe(aigu, 6, m4, m4 * 0.95, 70) + grappe(aigu + 3, 7, 2 * m4, 1.95 * m4, 80)
	x += jouer(TREMOLO, haut, D, [(0, 0), (m4, .1), (1.9 * m4, .7), (2 * m4, .2), (3.8 * m4, 1), (3.95 * m4, 0), (D, 0)], [(0, 0), (2 * m4, 0), (3.95 * m4, 3), (4 * m4, 0)]) * 0.55
	if cloche:
		x += jouer(CLOCHES, [(b * mesure, 4, (51, 48, 47, 47)[(b // 2) % 4], 78) for b in range(0, bars, 2)], D) * 0.45
	return x


@musique(-17, True)
def mus_menace():
	"""Rencontres des chapitres 4 à 6."""
	mesure, bars = 1.93, 16
	return bars * mesure, salle(_menace(bars * mesure + 5, mesure, bars, 74), 2.6, 0.35, 3500)


@musique(-17, True)
def mus_menace_cour():
	"""Rencontres de la cour : plus lente, plus lourde, avec le glas."""
	mesure, bars = 2.5, 14
	return bars * mesure, salle(_menace(bars * mesure + 6, mesure, bars, 71, True), 5.0, 0.45, 2800)


@musique(-21)
def mus_rapport():
	"""Fin de chapitre : la berceuse au piano. Elle est presque consolante, sauf la dernière note."""
	D, T = 64.0, 1.0
	piano = jouer(PIANO, ligne(BERCEUSE, 2, T, 62, 0, 1.5, 0.05), D)
	gauche = [n for i, a in enumerate(ACCORDS) for n in ligne([(a[0], 1), (a[1], 1), (a[2], 1)], 2 + i * 3 * T, T, 42, 0, 2.6 / 1.3, 0.04)]
	piano = filtre(piano + jouer(PIANO, gauche, D) * 0.8, "low", 4200)
	cordes = jouer(CORDES_LENTES, [(2 + i * 3 * T, 3 * T + .3, h, 46) for i, a in enumerate(ACCORDS) for h in (a[0], a[2])] + [(38, 16, 36, 60), (38, 16, 48, 50)], D, [(0, 0), (12, .1), (30, .7), (40, .6), (55, 0), (D, 0)])
	fin = jouer(PIANO, [(42, 6, 75, 50), (43.6, 6, 72, 46), (46, 12, 71, 54), (46, 12, 35, 60), (46.1, 12, 36, 50)], D)
	return salle(bande(piano + fin, 0.002, 0.4) + cordes * 0.6, 4.0, 0.5, 3800)


# --- Les courts moments -----------------------------------------------------------------

@musique(-15)
def mus_frayeur():
	"""Un adversaire surgit : les cordes hurlent en tombant, le piano claque dans le grave."""
	D = 6.0
	cri = jouer(CORDES, grappe(86, 9, 0.02, 2.6, 127), D, [(0, 1), (1.2, .8), (2.8, 0), (D, 0)], [(0, 0), (.25, 1), (2.8, -7)])
	cri += jouer(TREMOLO, grappe(79, 8, 0.02, 3.2, 124), D, [(0, 1), (3.2, 0), (D, 0)], [(0, 0), (3.2, -4)])
	bas = jouer(PIANO, [(0.0, 5, h, 124) for h in (24, 25, 26, 30, 31)], D) + jouer(TIMBALES, [(0, 2, 31, 127), (.09, 2, 30, 110)], D)
	return salle(cri * 0.95 + bas * 0.8, 4.0, 0.45, 4500)


@musique(-23)
def mus_decouverte():
	"""Une étape importante est franchie : 3-1-7 au célesta. Une bonne nouvelle, sans doute."""
	D = 7.0
	x = jouer(CELESTA, [(0.05, 2, 75, 74), (.42, 2, 72, 68), (.86, 4, 71, 78), (.9, 4, 83, 40)], D)
	x += jouer(CORDES_LENTES, [(0.2, 4.5, 47, 60), (0.2, 4.5, 54, 50)], D, [(0, 0), (1.6, .6), (4.7, 0), (D, 0)]) * 0.6
	return salle(bande(x, 0.004, 0.8), 4.0, 0.6, 4000)


@musique(-18)
def mus_defaite():
	"""Le joueur tombe : tout glisse vers le bas."""
	D = 11.0
	x = jouer(CORDES_LENTES, grappe(47, 7, 0, 7, 100), D, [(0, .8), (2, 1), (7, 0), (D, 0)], [(0, 0), (7, -11)])
	x += jouer(CHOEUR, [(0, 7, h, 90) for h in (59, 60, 66)], D, [(0, .4), (2.5, .9), (7, 0), (D, 0)], [(0, 0), (7, -9)]) * 0.7
	x += jouer(BOITE, [(4.6, 2, 75, 70), (5.6, 2, 72, 62), (7.0, 3, 71, 60)], D, accord=-0.5) * 0.9
	return salle(x, 5.0, 0.55, 2800) + coeur(D, [0.2, 1.4, 2.9, 4.8], 0.5)


# --- Enregistrement ---------------------------------------------------------------------

def volume_percu(x):
	brut = np.clip(x, -1, 1).astype(np.float32)
	p = subprocess.run(["ffmpeg", "-hide_banner", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-",
		"-af", "ebur128", "-f", "null", "-"], input=brut.tobytes(), capture_output=True)
	return float(re.findall(rb"I:\s+(-?[\d.]+) LUFS", p.stderr)[-1])


def enregistrer(nom):
	global rng
	rng = np.random.default_rng(zlib.crc32(nom.encode()))
	fn, cible, boucle = MUSIQUES[nom]
	x = fn()
	if boucle:
		# La résonance de la fin est reportée sur le début : le raccord ne s'entend pas.
		duree, x = x
		n = int(round(duree * SR))
		queue = x[n:]
		x = x[:n].copy()
		x[:len(queue)] += queue
	else:
		n = len(x)
		x = x * courbe(n / SR, [(0, 1), (n / SR - min(3.0, n / SR / 4), 1), (n / SR, 0)])[:n]
	if not boucle:
		x = filtre(x, "high", 24)
	x *= 0.25 / np.abs(x).max()
	x *= 10 ** ((cible - volume_percu(x)) / 20)
	# Les sommets sont arrondis au-dessus de 0,6, jamais coupés ; rien ne dépasse 0,85.
	a = np.abs(x)
	x = np.where(a > 0.6, np.sign(x) * (0.6 + 0.25 * np.tanh((a - 0.6) / 0.25)), x)
	chemin = os.path.join(AUDIO, nom + ".ogg")
	subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-",
		"-map_metadata", "-1", "-fflags", "+bitexact", "-c:a", "libvorbis", "-q:a", "3", chemin], input=x.astype(np.float32).tobytes(), check=True)
	return "%-18s %6.1f s  %6.1f LUFS  sommet %.2f  %5d ko" % (nom, len(x) / SR, volume_percu(x), np.abs(x).max(), os.path.getsize(chemin) // 1024)


if __name__ == "__main__":
	noms = sys.argv[1:] or list(MUSIQUES)
	with Pool(4) as p:
		for ligne_ecrite in p.imap(enregistrer, noms, 1):
			print(ligne_ecrite, flush=True)
