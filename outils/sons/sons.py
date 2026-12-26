# Fabrique les sons du jeu (aucun enregistrement, aucun droit tiers) : tout est synthétisé ici.
#
#   python3 -I outils/sons/sons.py                 -> refait tous les sons dans audio/
#   python3 -I outils/sons/sons.py amb_pluie ...   -> seulement les sons nommés
#
# Il faut numpy, scipy et ffmpeg (sortie en Ogg Vorbis, mono, 44,1 kHz).
# Chaque son a son propre tirage aléatoire (graine tirée de son nom) : le refaire donne le même son.
# La voix de l'interphone (voix_patient17.ogg) n'est pas faite ici.

import os
import subprocess
import sys
import zlib

import numpy as np
from scipy import signal

SR = 44100
ICI = os.path.dirname(os.path.abspath(__file__))
AUDIO = os.path.normpath(os.path.join(ICI, "..", "..", "audio"))
SONS = {}
rng = np.random.default_rng(17)


def son(fn):
	SONS[fn.__name__] = fn
	return fn


# --- Outils ------------------------------------------------------------------------------

def t(d):
	return np.arange(int(d * SR)) / SR


def bruit(d):
	return rng.standard_normal(int(d * SR))


def rose(d):
	"""Bruit rose (plus doux que le bruit blanc)."""
	b = bruit(d)
	f = np.fft.rfft(b)
	k = np.arange(len(f))
	k[0] = 1
	return np.fft.irfft(f / np.sqrt(k), len(b))


def air(d, f1, f2):
	"""Un souffle entre deux fréquences, toujours de la même force (écart type 1)."""
	x = passe_bande(rose(d), f1, f2)
	return x / (np.std(x) + 1e-12)


def passe_bas(x, fc, ordre=2):
	b, a = signal.butter(ordre, fc / (SR / 2), "low")
	return signal.lfilter(b, a, x)


def passe_haut(x, fc, ordre=2):
	b, a = signal.butter(ordre, fc / (SR / 2), "high")
	return signal.lfilter(b, a, x)


def passe_bande(x, f1, f2, ordre=2):
	b, a = signal.butter(ordre, [f1 / (SR / 2), f2 / (SR / 2)], "band")
	return signal.lfilter(b, a, x)


def resonance(x, f, q):
	b, a = signal.iirpeak(f / (SR / 2), q)
	return signal.lfilter(b, a, x)


def enveloppe(n, att, rel):
	e = np.ones(n)
	a = int(att * SR)
	r = int(rel * SR)
	if a > 0:
		e[:a] = np.linspace(0, 1, a)
	if r > 0:
		e[-r:] *= np.exp(-np.linspace(0, 6, r))
	return e


def decroissance(n, tau):
	return np.exp(-np.arange(n) / (tau * SR))


def poser(dest, x, pos):
	i = int(pos * SR)
	if i >= len(dest):
		return
	n = min(len(x), len(dest) - i)
	dest[i:i + n] += x[:n]


def reverb(x, duree, humide, clarte=4000):
	"""Réverbération simple : convolution par un bruit qui décroît."""
	ir = passe_bas(bruit(duree), clarte)
	n = len(ir)
	ir *= np.exp(-np.linspace(0, 7, n))
	ir[0] = 0
	q = signal.fftconvolve(x, ir)[:len(x) + n]
	q = np.pad(q, (0, len(x) + n - len(q)))
	q /= np.max(np.abs(q)) + 1e-9
	sec = np.concatenate([x, np.zeros(n)]) / (np.max(np.abs(x)) + 1e-9)
	return sec * (1 - humide) + q * humide


def partiels(freqs, d, taus, amps=None):
	x = np.zeros(int(d * SR))
	tt = t(d)
	for i, f in enumerate(freqs):
		a = 1.0 if amps is None else amps[i]
		x += a * np.sin(2 * np.pi * f * tt + rng.uniform(0, 6.28)) * np.exp(-tt / taus[i])
	return x


def ecrire(nom, x, boucle=False):
	x = np.asarray(x, dtype=np.float64)
	if boucle:
		f = int(0.5 * SR)
		x[:f] = x[:f] * np.linspace(0, 1, f) + x[-f:] * np.linspace(1, 0, f)
		x = x[:-f]
	x = x / (np.max(np.abs(x)) + 1e-9) * 0.9
	brut = os.path.join(AUDIO, nom + ".raw")
	(x * 32767).astype(np.int16).tofile(brut)
	subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "1", "-i", brut,
		"-c:a", "libvorbis", "-q:a", "4", "-fflags", "+bitexact", "-map_metadata", "-1", os.path.join(AUDIO, nom + ".ogg")], check=True)
	os.remove(brut)


# --- Pluie et orage (v9) -------------------------------------------------------------------

@son
def amb_pluie():
	"""Pluie dehors : souffle, crépitement des gouttes, gouttière qui goutte."""
	d = 12.0
	n = int(d * SR)
	souffle = passe_bande(rose(d), 300, 7000) * (0.85 + 0.15 * np.sin(2 * np.pi * t(d) / 6.0))
	crepit = np.zeros(n)
	for _ in range(int(d * 260)):
		g = passe_haut(bruit(0.004), 1800) * np.exp(-np.arange(int(0.004 * SR)) / 40) * rng.lognormal(-1.2, 0.6)
		poser(crepit, g, rng.uniform(0, d))
	grave = passe_bas(bruit(d), 140) * 0.8
	gouttiere = np.zeros(n)
	p = 0.3
	while p < d - 0.3:
		dd = 0.07
		f0 = rng.uniform(900, 1300)
		goutte = np.sin(2 * np.pi * np.cumsum(f0 * (1 - 0.35 * t(dd) / dd)) / SR) * decroissance(int(dd * SR), 0.02)
		poser(gouttiere, goutte * rng.uniform(0.5, 1.0), p)
		p += rng.uniform(0.45, 1.1)
	x = souffle / np.std(souffle) * 0.30 + crepit / (np.std(crepit) + 1e-9) * 0.16 + grave / np.std(grave) * 0.12
	x += gouttiere * 0.25
	ecrire("amb_pluie", x, boucle=True)


@son
def amb_pluie_vitre():
	"""Pluie qui frappe la vitre, tout près : petits tics clairs et quelques grosses gouttes."""
	d = 9.0
	n = int(d * SR)
	x = passe_bande(rose(d), 2000, 9000) * 0.05
	for _ in range(int(d * 120)):
		tic = passe_haut(bruit(0.003), 3000) * np.exp(-np.arange(int(0.003 * SR)) / 25) * rng.lognormal(-1.0, 0.5)
		poser(x, tic * 0.4, rng.uniform(0, d))
	for _ in range(int(d * 4)):
		tap = partiels([rng.uniform(500, 900), rng.uniform(1800, 2600)], 0.05, [0.008, 0.004])
		poser(tap, passe_haut(bruit(0.05), 1500) * decroissance(int(0.05 * SR), 0.003), 0)
		poser(x, tap * rng.uniform(0.3, 0.7), rng.uniform(0, d))
	ecrire("amb_pluie_vitre", x, boucle=True)


def tonnerre(d, eclat):
	n = int(d * SR)
	tt = t(d)
	grond = passe_bas(bruit(d), 220, 3) + 0.35 * passe_bande(bruit(d), 200, 700)
	roule = np.zeros(n)
	p = 0.05 if eclat else 0.3
	while p < d * 0.7:
		largeur = rng.uniform(0.25, 0.8)
		roule += rng.uniform(0.4, 1.0) * np.exp(-((tt - p) / largeur) ** 2)
		p += rng.uniform(0.3, 0.9)
	queue = np.exp(-tt / (d * 0.35))
	x = grond * (roule + 0.25) * queue
	x /= np.max(np.abs(x))
	if eclat:
		e = np.zeros(n)
		for _ in range(6):
			k = passe_haut(bruit(0.12), 400) * decroissance(int(0.12 * SR), 0.02)
			poser(e, k * rng.uniform(0.4, 1.0), rng.uniform(0.0, 0.25))
		x = x * 0.8 + e / np.max(np.abs(e)) * 0.7
	else:
		x = passe_bas(x, 900)
	x *= enveloppe(n, 0.01 if eclat else 0.35, 1.5)
	return x


@son
def sfx_tonnerre_1():
	"""Tonnerre proche : un claquement puis un grondement qui roule."""
	ecrire("sfx_tonnerre_1", tonnerre(7.0, True))


@son
def sfx_tonnerre_2():
	"""Tonnerre lointain : seulement le grondement, plus sourd."""
	ecrire("sfx_tonnerre_2", tonnerre(8.0, False))


# --- Pas sur le carrelage (v9) -------------------------------------------------------------

def pas(talon_f, carreau_f, ecart):
	d = 0.32
	x = np.zeros(int(d * SR))
	choc = passe_bas(bruit(0.05), 260) * decroissance(int(0.05 * SR), 0.012)
	clic = passe_haut(bruit(0.008), 2500) * decroissance(int(0.008 * SR), 0.0015)
	carreau = partiels([carreau_f, carreau_f * 2.31], 0.06, [0.012, 0.006], [1.0, 0.4])
	talon = np.zeros(int(0.06 * SR))
	poser(talon, choc / np.max(np.abs(choc)), 0)
	poser(talon, clic / np.max(np.abs(clic)) * 0.55, 0)
	poser(talon, carreau / np.max(np.abs(carreau)) * 0.12, 0)
	talon = resonance(talon, talon_f, 4) * 0.5 + talon
	poser(x, talon, 0.005)
	pointe = passe_bande(bruit(0.06), 700, 3500) * decroissance(int(0.06 * SR), 0.01)
	poser(x, pointe / np.max(np.abs(pointe)) * 0.35, 0.005 + ecart)
	frotte = passe_bande(bruit(0.07), 1200, 5000) * enveloppe(int(0.07 * SR), 0.02, 0.04)
	poser(x, frotte / np.max(np.abs(frotte)) * 0.08, 0.02 + ecart)
	return x


@son
def sfx_pas():
	ecrire("sfx_pas", pas(180, 1150, 0.085))


@son
def sfx_pas_2():
	ecrire("sfx_pas_2", pas(150, 980, 0.095))


@son
def sfx_pas_3():
	ecrire("sfx_pas_3", pas(210, 1320, 0.075))


@son
def sfx_pas_4():
	ecrire("sfx_pas_4", pas(165, 1060, 0.105))


# --- Radiateur, porte, couloir (v9) --------------------------------------------------------

@son
def sfx_radiateur():
	"""La tuyauterie qui cogne quand l'eau chaude arrive."""
	d = 2.6
	x = np.zeros(int(d * SR))
	p = 0.02
	for k in range(rng.integers(3, 6)):
		coup = partiels([410, 1137, 2210, 3640, 5020], 0.7, [0.25, 0.12, 0.07, 0.04, 0.02], [1.0, 0.6, 0.35, 0.2, 0.1])
		poser(coup, passe_haut(bruit(0.01), 800) * decroissance(int(0.01 * SR), 0.002) * 2, 0)
		coup = coup * rng.uniform(0.92, 1.08)
		poser(x, coup * rng.uniform(0.5, 1.0), p)
		p += rng.uniform(0.22, 0.55)
	ecrire("sfx_radiateur", x)


@son
def sfx_porte():
	"""Lourde porte métallique : pêne qui claque, gonds qui grincent (2,6 s comme l'animation)."""
	d = 2.6
	n = int(d * SR)
	tt = t(d)
	# grincement : impulsions d'adhérence-glissement, fréquence qui hésite
	f = 150 + 60 * np.sin(2 * np.pi * 0.7 * tt) + 35 * passe_bas(bruit(d), 3) / 0.05
	f = np.clip(f, 90, 320)
	phase = np.cumsum(f / SR)
	impulsions = (np.diff(np.floor(phase), prepend=0) > 0).astype(float)
	grince = sum(resonance(impulsions, fr, q) * g for fr, q, g in ((760, 12, 1.0), (1830, 14, 0.7), (3150, 16, 0.4)))
	grince *= np.clip(np.sin(np.pi * tt / d) * 1.4, 0, 1) * (0.6 + 0.4 * np.abs(np.sin(2 * np.pi * 1.3 * tt)))
	pene = partiels([620, 1480, 2900], 0.25, [0.05, 0.03, 0.02])
	poser(pene, passe_haut(bruit(0.03), 1000) * decroissance(int(0.03 * SR), 0.005) * 3, 0)
	x = grince / np.max(np.abs(grince)) * 0.7
	poser(x, pene / np.max(np.abs(pene)) * 0.8, 0.0)
	x += passe_bas(bruit(d), 120) * 0.15 * enveloppe(n, 0.3, 1.0)
	ecrire("sfx_porte", x)


@son
def sfx_couloir_pas():
	"""Quelqu'un marche dans le couloir, s'approche puis s'éloigne (on l'entend à travers la porte)."""
	d = 7.0
	x = np.zeros(int(d * SR))
	p = 0.3
	k = 0
	while p < d - 1.4:
		pk = pas([180, 150, 210, 165][k % 4], [1150, 980, 1320, 1060][k % 4], 0.09)
		v = np.sin(np.pi * (p - 0.3) / (d - 1.7)) ** 1.5
		poser(x, pk * (0.15 + 0.85 * v), p)
		p += rng.uniform(0.52, 0.6)
		k += 1
	ecrire("sfx_couloir_pas", reverb(x, 1.2, 0.45, 3000))


@son
def sfx_couloir_porte():
	"""Une porte qui claque au loin, dans un autre couloir."""
	d = 0.6
	coup = passe_bas(bruit(d), 300, 3) * decroissance(int(d * SR), 0.06)
	coup += 0.4 * partiels([95, 240, 610], d, [0.15, 0.08, 0.05])
	verrou = partiels([1300, 2700], 0.15, [0.03, 0.02])
	x = np.zeros(int(1.2 * SR))
	poser(x, coup / np.max(np.abs(coup)), 0.0)
	poser(x, verrou / np.max(np.abs(verrou)) * 0.3, 0.09)
	ecrire("sfx_couloir_porte", passe_bas(reverb(x, 2.2, 0.6, 2000), 2500))


# --- Gags (v14) : repas douteux, grosse boîte sur la tête ------------------------------------

def _voix_rauque(d, f0, f1, formants, bruit_part=0.6):
	"""Son de gorge : impulsions glottiques (hauteur de f0 à f1) et souffle, passés dans des formants."""
	tt = t(d)
	f = f0 + (f1 - f0) * tt / d + 6 * passe_bas(bruit(d), 8) / 0.05
	phase = np.cumsum(f / SR)
	source = 2 * (phase % 1.0) - 1
	source = source * (1 - bruit_part) + bruit(d) * bruit_part
	x = np.zeros(len(tt))
	for (fr, q, g) in formants:
		x += resonance(source, fr, q) * g
	return x


@son
def sfx_vomi():
	"""On avale le ragoût, deux haut-le-cœur, puis ça tombe par terre (éclaboussure, bulles)."""
	d = 3.0
	x = np.zeros(int(d * SR))
	# Gloups : deux petites déglutitions graves
	for (p, f) in ((0.0, 260), (0.22, 210)):
		g = t(0.11)
		gl = np.sin(2 * np.pi * np.cumsum(np.linspace(f, f * 0.45, len(g))) / SR) * decroissance(len(g), 0.035)
		gl += passe_bas(bruit(0.11), 600) * 0.3 * decroissance(len(g), 0.02)
		poser(x, gl * 0.5, p)
	# Haut-le-cœur : « heurk », puis le grand « bleuargh »
	h1 = _voix_rauque(0.32, 150, 95, ((480, 6, 1.0), (1250, 8, 0.6), (2600, 10, 0.25)), 0.7)
	h1 *= enveloppe(len(h1), 0.04, 0.12)
	poser(x, h1 / np.max(np.abs(h1)) * 0.55, 0.72)
	h2a = _voix_rauque(0.5, 135, 80, ((450, 5, 1.0), (1150, 7, 0.6), (2500, 9, 0.2)), 0.6)
	h2b = _voix_rauque(0.5, 135, 80, ((720, 5, 1.0), (1100, 7, 0.7), (2450, 9, 0.25)), 0.6)
	k = np.linspace(0, 1, len(h2a))
	h2 = (h2a * (1 - k) + h2b * k) * enveloppe(len(h2a), 0.05, 0.2)
	poser(x, h2 / np.max(np.abs(h2)) * 0.85, 1.1)
	# Éclaboussure au sol : souffle mouillé, gouttes et bulles
	n = int(0.9 * SR)
	splash = passe_bande(bruit(0.9), 250, 3200) * decroissance(n, 0.12)
	splash += passe_bas(bruit(0.9), 180) * 2.0 * decroissance(n, 0.05)
	for _ in range(26):
		b = t(0.025)
		fb = rng.uniform(350, 1500)
		bulle = np.sin(2 * np.pi * np.cumsum(np.linspace(fb, fb * 1.9, len(b))) / SR) * decroissance(len(b), 0.008)
		poser(splash, bulle * rng.uniform(0.2, 0.6), rng.uniform(0.02, 0.8) ** 1.6)
	poser(x, splash / np.max(np.abs(splash)) * 0.9, 1.5)
	# Petit crachat pour finir
	cr = passe_bande(bruit(0.12), 1200, 5000) * enveloppe(int(0.12 * SR), 0.01, 0.06)
	poser(x, cr / np.max(np.abs(cr)) * 0.3, 2.65)
	ecrire("sfx_vomi", reverb(x, 0.5, 0.12, 3500))


@son
def sfx_acouphene():
	"""Le sifflement d'oreille quand on est sonné (5 s), qui s'éteint doucement."""
	d = 5.5
	tt = t(d)
	n = len(tt)
	x = np.sin(2 * np.pi * 3900 * tt) + 0.6 * np.sin(2 * np.pi * 4030 * tt)
	x += 0.25 * passe_bande(bruit(d), 3500, 4500) / 0.2
	x *= enveloppe(n, 0.03, 0.0) * np.exp(-tt / 2.2)
	ecrire("sfx_acouphene", x)


@son
def sfx_bong():
	"""La grosse boîte sur la tête : choc sourd, un objet en métal dedans qui sonne, papiers secoués."""
	d = 1.6
	n = int(d * SR)
	x = np.zeros(n)
	choc = passe_bas(bruit(0.4), 260, 3) * decroissance(int(0.4 * SR), 0.06) * 3.0
	choc += np.sin(2 * np.pi * 82 * t(0.4)) * decroissance(int(0.4 * SR), 0.09) * 1.5
	poser(x, choc, 0.0)
	bong = partiels([196, 523, 893, 1310, 2120], 1.5, [0.9, 0.5, 0.35, 0.22, 0.12], [1.0, 0.55, 0.32, 0.18, 0.08])
	poser(x, bong * 0.55, 0.006)
	papiers = passe_bande(bruit(0.35), 2000, 7000) * enveloppe(int(0.35 * SR), 0.01, 0.2)
	poser(x, papiers * 0.25, 0.03)
	ecrire("sfx_bong", reverb(x, 0.7, 0.15, 4000))


@son
def sfx_carton_sol():
	"""La boîte pleine d'archives tombe par terre."""
	d = 0.9
	x = np.zeros(int(d * SR))
	coup = passe_bas(bruit(0.35), 220, 3) * decroissance(int(0.35 * SR), 0.05) * 3.0
	coup += np.sin(2 * np.pi * 64 * t(0.35)) * decroissance(int(0.35 * SR), 0.08) * 1.4
	claque = passe_bande(bruit(0.05), 400, 1600) * decroissance(int(0.05 * SR), 0.01)
	poser(x, coup, 0.0)
	poser(x, claque * 1.2, 0.0)
	for _ in range(7):
		c = partiels([rng.uniform(900, 2500)], 0.06, [0.012]) + passe_haut(bruit(0.06), 1500) * decroissance(int(0.06 * SR), 0.005)
		poser(x, c * rng.uniform(0.08, 0.2), rng.uniform(0.02, 0.25))
	ecrire("sfx_carton_sol", reverb(x, 0.6, 0.2, 3000))


@son
def amb_mouches():
	"""Deux mouches qui tournent au-dessus du plateau, se posent, repartent (boucle de 8 s)."""
	d = 8.5
	tt = t(d)
	n = len(tt)
	x = np.zeros(n)
	for k in range(2):
		f = 205 + 25 * k + 30 * passe_bas(bruit(d), 1.5) / 0.03
		phase = np.cumsum(np.clip(f, 150, 280) / SR)
		aile = sum(np.sin(2 * np.pi * h * phase) / h ** 0.7 for h in range(1, 12))
		aile = passe_bande(aile, 250, 3500)
		# Elle s'approche, s'éloigne, se pose (silence) puis repart
		vol = 0.6 + 0.4 * np.sin(2 * np.pi * (0.23 + 0.11 * k) * tt + k * 2.0)
		pose = np.ones(n)
		debut = int(rng.uniform(1.5, 5.5) * SR)
		lg = int(rng.uniform(0.8, 1.6) * SR)
		pose[debut:debut + lg] = 0.0
		pose = passe_bas(pose, 6)
		x += aile * vol * np.clip(pose, 0, 1) * (1.0 if k == 0 else 0.7)
	ecrire("amb_mouches", x, boucle=True)


# --- Chocs des objets (v15) : un bruit par matière, trois variantes chacune ---------------------
# Joués par scripts/objet.gd quand un objet tombe ou cogne (volume selon la vitesse du choc).

def _carrelage(d=0.12):
	"""Le petit « toc » du carrelage sous l'objet."""
	n = int(d * SR)
	return passe_bas(bruit(d), 350, 2) * decroissance(n, 0.012) + np.sin(2 * np.pi * rng.uniform(140, 220) * t(d)) * decroissance(n, 0.02) * 0.4


def _clic(d=0.01, fc=3000):
	return passe_haut(bruit(d), fc) * decroissance(int(d * SR), 0.0015)


def _impact_metal():
	d = 0.5
	x = partiels(sorted(rng.uniform(1500, 6500, 5)), d, rng.uniform(0.03, 0.14, 5), [1.0, 0.7, 0.5, 0.35, 0.2])
	poser(x, _clic(0.012, 2500) * 1.5, 0)
	poser(x, _carrelage() * 0.6, 0)
	if rng.uniform() < 0.6:
		rebond = partiels(sorted(rng.uniform(1500, 6500, 4)), 0.3, rng.uniform(0.02, 0.08, 4)) * 0.35
		poser(x, rebond, rng.uniform(0.08, 0.16))
	return x


def _impact_verre():
	d = 0.6
	x = partiels(sorted(rng.uniform(1800, 5200, 4)), d, rng.uniform(0.08, 0.25, 4), [1.0, 0.6, 0.45, 0.3])
	x += partiels([rng.uniform(420, 650)], d, [0.025]) * 1.2
	poser(x, _clic(0.008, 3500), 0)
	poser(x, _carrelage() * 0.4, 0)
	return x


def _impact_carton():
	d = 0.35
	n = int(d * SR)
	x = passe_bas(bruit(d), rng.uniform(260, 380), 3) * decroissance(n, 0.035) * 2.2
	x += passe_bande(bruit(d), 300, 1300) * decroissance(n, 0.012)
	for _ in range(rng.integers(2, 5)):
		poser(x, _clic(0.01, 1200) * rng.uniform(0.1, 0.25), rng.uniform(0.01, 0.12))
	return x


def _impact_livre():
	d = 0.3
	n = int(d * SR)
	x = passe_bande(bruit(d), 200, 2600) * decroissance(n, 0.02) * 1.6
	x += np.sin(2 * np.pi * rng.uniform(100, 150) * t(d)) * decroissance(n, 0.04) * 0.8
	x += passe_haut(bruit(d), 3000) * decroissance(n, 0.006) * 0.5
	return x


def _impact_papier():
	d = 0.25
	n = int(d * SR)
	return passe_bande(bruit(d), 1500, 6000) * enveloppe(n, 0.004, 0.18) * decroissance(n, 0.05)


def _impact_tissu():
	d = 0.3
	n = int(d * SR)
	x = passe_bas(bruit(d), 420, 2) * enveloppe(n, 0.006, 0.2) * decroissance(n, 0.05)
	x += passe_bande(bruit(d), 800, 3000) * decroissance(n, 0.02) * 0.15
	return x


def _impact_plastique():
	d = 0.3
	x = partiels(sorted(rng.uniform(700, 2200, 3)), d, rng.uniform(0.015, 0.05, 3), [1.0, 0.6, 0.4])
	poser(x, _clic(0.008, 2000) * 1.2, 0)
	poser(x, _carrelage() * 0.5, 0)
	return x


def _impact_chaise():
	d = 0.9
	x = np.zeros(int(d * SR))
	p = 0.0
	for k in range(rng.integers(2, 4)):
		coup = partiels(sorted(rng.uniform(280, 1600, 5)), 0.6, rng.uniform(0.06, 0.22, 5), [1.0, 0.8, 0.6, 0.4, 0.25])
		poser(coup, passe_bas(bruit(0.2), 200, 3) * decroissance(int(0.2 * SR), 0.03) * 2.5, 0)
		poser(x, coup * (1.0 if k == 0 else rng.uniform(0.3, 0.6)), p)
		p += rng.uniform(0.06, 0.16)
	return x


MATIERES = {"metal": _impact_metal, "verre": _impact_verre, "carton": _impact_carton, "livre": _impact_livre,
	"papier": _impact_papier, "tissu": _impact_tissu, "plastique": _impact_plastique, "chaise": _impact_chaise}


def _enregistrer_impacts():
	for matiere, fabrique in MATIERES.items():
		for k in (1, 2, 3):
			nom = "sfx_impact_%s" % matiere + ("" if k == 1 else "_%d" % k)

			def faire(nom=nom, fabrique=fabrique):
				ecrire(nom, reverb(fabrique(), 0.25, 0.08, 5000))

			faire.__name__ = nom
			SONS[nom] = faire


_enregistrer_impacts()


# --- Gags (v16) : sonnette d'appel, robinet, poulet en caoutchouc -----------------------------

@son
def sfx_sonnette():
	"""Carillon électronique de la sonnette d'appel (ding-dong)."""
	d = 1.8
	x = np.zeros(int(d * SR))
	for (p, f) in ((0.0, 659.3), (0.42, 523.3)):
		note = partiels([f, f * 2, f * 3.01], 1.3, [0.5, 0.25, 0.12], [1.0, 0.35, 0.12])
		poser(x, note, p)
	ecrire("sfx_sonnette", reverb(x, 0.6, 0.15, 5000))


@son
def sfx_sonnette_cassee():
	"""La sonnette grésille, une étincelle, puis plus rien."""
	d = 1.0
	tt = t(d)
	n = len(tt)
	buzz = np.sign(np.sin(2 * np.pi * 100 * tt)) * 0.5 + passe_bande(bruit(d), 2000, 8000) * 0.4
	buzz = passe_bas(buzz, 3500) * enveloppe(n, 0.01, 0.0) * (tt < 0.55) * (0.6 + 0.4 * (np.sin(2 * np.pi * 13 * tt) > 0))
	x = buzz
	for p in (0.12, 0.3, 0.52):
		poser(x, _clic(0.02, 2500) * 2.0, p)
	poser(x, partiels([180, 410], 0.4, [0.08, 0.05]) * 0.6, 0.55)
	ecrire("sfx_sonnette_cassee", x)


@son
def sfx_tuyaux():
	"""Les tuyaux toussent avant que l'eau arrive : coups, gargouillis, crachats d'air."""
	d = 2.4
	x = np.zeros(int(d * SR))
	p = 0.0
	for _ in range(4):
		coup = partiels([330, 880, 1720], 0.4, [0.12, 0.06, 0.03], [1.0, 0.5, 0.2])
		poser(x, coup * rng.uniform(0.4, 0.8), p)
		p += rng.uniform(0.12, 0.3)
	for _ in range(30):
		b = t(0.04)
		fb = rng.uniform(150, 600)
		bulle = np.sin(2 * np.pi * np.cumsum(np.linspace(fb, fb * 2.2, len(b))) / SR) * decroissance(len(b), 0.012)
		poser(x, bulle * rng.uniform(0.2, 0.5), rng.uniform(0.3, 1.6))
	for q in (0.9, 1.3, 1.6, 1.85, 2.05):
		souffle = passe_bande(bruit(0.15), 600, 5000) * enveloppe(int(0.15 * SR), 0.005, 0.08)
		poser(x, souffle * rng.uniform(0.5, 1.0), q)
	ecrire("sfx_tuyaux", reverb(x, 0.4, 0.15, 3500))


@son
def amb_robinet():
	"""L'eau du robinet qui coule dans le lavabo (boucle)."""
	d = 6.5
	n = int(d * SR)
	x = passe_bande(bruit(d), 500, 7000) * (0.8 + 0.2 * passe_bas(bruit(d), 6) / 0.04)
	for _ in range(220):
		b = t(0.02)
		fb = rng.uniform(700, 3000)
		bulle = np.sin(2 * np.pi * np.cumsum(np.linspace(fb, fb * 1.6, len(b))) / SR) * decroissance(len(b), 0.005)
		poser(x, bulle * rng.uniform(0.3, 1.2), rng.uniform(0, d - 0.03))
	x += passe_bas(bruit(d), 250) * 0.6
	ecrire("amb_robinet", x, boucle=True)


def _impact_couic():
	"""Couic du poulet en caoutchouc : l'air passe dans le sifflet en caoutchouc."""
	d = rng.uniform(0.3, 0.45)
	tt = t(d)
	n = len(tt)
	f0 = rng.uniform(800, 1000)
	f = f0 + 500 * np.sin(np.pi * tt / d) * (1 - tt / d) + 40 * np.sin(2 * np.pi * 28 * tt)
	phase = np.cumsum(f / SR)
	source = 2 * (phase % 1.0) - 1
	x = resonance(source, 1300, 4) + 0.7 * resonance(source, 2700, 6) + 0.4 * resonance(source, 4200, 8)
	x += passe_bande(bruit(d), 2000, 7000) * 0.25
	return x * enveloppe(n, 0.02, d * 0.4)


MATIERES["couic"] = _impact_couic
_enregistrer_impacts()


# --- Fin du chapitre (v19) : sirène du couloir, verrous de la sortie de secours ---------------

# Même rythme que la lumière rouge du couloir (Chambre.PERIODE_ALERTE).
PERIODE_ALARME = 1.6


@son
def amb_alarme():
	"""Sirène d'alerte du couloir : un vieux klaxon électrique, un coup toutes les 1,6 s (boucle)."""
	coups = 4
	n1 = int(round(PERIODE_ALARME * SR))
	phase = np.arange(n1) / SR
	# Le klaxon monte en régime en un instant, tient, puis retombe en ronflant.
	f = 392.0 * (1.0 - 0.07 * np.exp(-phase / 0.06)) * (1.0 - 0.06 * np.clip((phase - 0.8) / 0.3, 0, 1))
	ph = 2 * np.pi * np.cumsum(f) / SR
	x = sum(np.sin(k * ph) / k for k in range(1, 9)) + 0.3 * np.sin(1.5 * ph) + 0.25 * np.sin(0.5 * ph)
	env = np.clip(phase / 0.05, 0, 1) * np.clip((1.05 - phase) / 0.22, 0, 1)
	x = x * env * (1.0 + 0.18 * np.sin(2 * np.pi * 23 * phase))
	# Le même coup répété : l'écho d'un coup déborde sur le suivant, et la boucle se referme sans couture.
	x = passe_bande(np.tile(x, coups + 3), 240, 2600)
	x = reverb(x, 1.4, 0.35, 2500)[:len(x)]
	debut = n1 * 2
	ecrire("amb_alarme", x[debut: debut + n1 * coups + int(0.5 * SR)], boucle=True)


@son
def sfx_verrou_issue():
	"""Les verrous de la sortie de secours tombent : gros choc de métal, pênes qui claquent, écho du couloir."""
	x = np.zeros(int(1.2 * SR))
	coup = passe_bas(bruit(0.5), 220, 3) * decroissance(int(0.5 * SR), 0.07)
	coup = coup / np.max(np.abs(coup)) + 0.6 * partiels([62, 148, 310, 520], 0.5, [0.22, 0.12, 0.07, 0.04], [1.0, 0.7, 0.4, 0.25])
	poser(x, coup, 0.0)
	for (p, g) in ((0.07, 0.5), (0.17, 0.35)):
		clac = partiels([1150, 2300, 3400], 0.2, [0.035, 0.02, 0.012], [1.0, 0.6, 0.3])
		clac += passe_haut(bruit(0.2), 2500) * decroissance(int(0.2 * SR), 0.008) * 0.6
		poser(x, clac / np.max(np.abs(clac)) * g, p)
	# L'électro-aimant ronfle un instant puis se coupe.
	tt = t(0.35)
	poser(x, 0.22 * np.sign(np.sin(2 * np.pi * 100 * tt)) * decroissance(len(tt), 0.09), 0.02)
	ecrire("sfx_verrou_issue", reverb(passe_bas(x, 6000), 1.8, 0.4, 2600))


# --- Aile abandonnée (v23) ------------------------------------------------------------------

@son
def sfx_imprimante():
	"""Une vieille imprimante à aiguilles se met en route derrière la grille : moteur, puis lignes frappées."""
	d = 4.2
	x = np.zeros(int(d * SR))
	tt = t(d)
	moteur = 0.10 * np.sign(np.sin(2 * np.pi * 96 * tt)) * np.minimum(1.0, tt / 0.5)
	x += passe_bas(moteur, 900)
	p = 0.7
	for ligne in range(5):
		duree = rng.uniform(0.38, 0.55)
		n = int(duree * SR)
		frappe = np.zeros(n)
		pas = int(SR / rng.uniform(150, 175))
		for i in range(0, n - 200, pas):
			if rng.random() < 0.8:
				frappe[i:i + 120] += passe_haut(rng.standard_normal(120), 1800) * np.exp(-np.arange(120) / 25.0)
		poser(x, resonance(frappe, 2300, 3) * 0.5 + frappe * 0.25, p)
		p += duree
		# Retour du chariot et avance du papier.
		retour = passe_bande(bruit(0.16), 500, 2500) * enveloppe(int(0.16 * SR), 0.01, 0.1)
		poser(x, retour * 0.35, p)
		p += 0.2
	x *= enveloppe(len(x), 0.02, 0.5)
	ecrire("sfx_imprimante", reverb(passe_bas(x, 5000), 0.7, 0.3, 2400))


@son
def sfx_chasse():
	"""Une chasse d'eau bien trop solennelle, puis une seule goutte."""
	d = 7.0
	x = np.zeros(int(d * SR))
	# Le levier.
	poser(x, partiels([420, 950, 1900], 0.25, [0.06, 0.03, 0.02], [1.0, 0.5, 0.3]) * 0.5, 0.0)
	# La trombe : un grondement qui enfle, tourne et s'en va par le fond.
	n = int(4.2 * SR)
	tr = np.linspace(0, 1, n)
	forme = np.minimum(1.0, tr / 0.08) * (1 - tr) ** 1.3
	eau = passe_bande(bruit(4.2), 180, 5200) * forme
	grave = passe_bas(bruit(4.2), 140, 3) * forme * 5.0
	tourbillon = 1.0 + 0.35 * np.sin(2 * np.pi * np.cumsum(np.linspace(2.5, 9.0, n)) / SR)
	poser(x, (eau + grave) * tourbillon, 0.15)
	# Dernier gargouillis.
	for _ in range(14):
		b = t(0.05)
		fb = rng.uniform(120, 420)
		bulle = np.sin(2 * np.pi * np.cumsum(np.linspace(fb, fb * 2.0, len(b))) / SR) * decroissance(len(b), 0.015)
		poser(x, bulle * rng.uniform(0.3, 0.7), rng.uniform(3.6, 4.6))
	x = x / (np.max(np.abs(x)) + 1e-9)
	# Le silence, puis la goutte solitaire.
	g = t(0.09)
	goutte = np.sin(2 * np.pi * np.cumsum(np.linspace(1500, 780, len(g))) / SR) * decroissance(len(g), 0.02)
	poser(x, goutte * 0.5, 6.1)
	ecrire("sfx_chasse", reverb(x, 1.6, 0.35, 3000))


@son
def sfx_tampon():
	"""Un coup de tampon bien appuyé sur une feuille."""
	x = np.zeros(int(0.35 * SR))
	coup = passe_bas(bruit(0.2), 320, 3) * decroissance(int(0.2 * SR), 0.03)
	poser(x, coup / np.max(np.abs(coup)), 0.0)
	poser(x, partiels([180, 410], 0.2, [0.05, 0.03], [0.6, 0.3]), 0.0)
	poser(x, passe_haut(bruit(0.05), 2500) * decroissance(int(0.05 * SR), 0.006) * 0.25, 0.004)
	ecrire("sfx_tampon", x)


@son
def sfx_distributeur():
	"""Le vieux distributeur de gobelets : ressort, raclement, et le gobelet qui tombe de travers."""
	x = np.zeros(int(0.9 * SR))
	tt = t(0.3)
	ressort = np.sin(2 * np.pi * np.cumsum(np.linspace(260, 720, len(tt))) / SR) * decroissance(len(tt), 0.11)
	ressort *= 1 + 0.5 * np.sin(2 * np.pi * 38 * tt)
	poser(x, ressort * 0.6, 0.0)
	racle = passe_bande(bruit(0.22), 900, 4200) * enveloppe(int(0.22 * SR), 0.02, 0.12)
	poser(x, racle * 0.4, 0.16)
	poc = partiels([520, 1340], 0.15, [0.03, 0.015], [1.0, 0.4])
	poser(x, poc * 0.7, 0.42)
	ecrire("sfx_distributeur", x)


# --- Sous-sol : D-41, Gardien G-41 et ambiance par zone (v36) ------------------------------

def _pas_nu(f_choc, traine):
	"""Pied nu sur le béton : un choc sourd, la plante qui claque à peine, puis le pied qui traîne."""
	d = 0.5
	x = np.zeros(int(d * SR))
	choc = passe_bas(bruit(0.08), f_choc, 3) * decroissance(int(0.08 * SR), 0.018)
	poser(x, choc / np.max(np.abs(choc)), 0.0)
	plat = passe_bande(bruit(0.03), 900, 3200) * decroissance(int(0.03 * SR), 0.005)
	poser(x, plat / np.max(np.abs(plat)) * 0.18, 0.004)
	n = int(traine * SR)
	frotte = passe_bande(bruit(traine), 500, 2600) * enveloppe(n, traine * 0.3, traine * 0.6)
	poser(x, frotte / np.max(np.abs(frotte)) * 0.22, 0.06)
	return reverb(x, 0.35, 0.18, 2500)


@son
def sfx_pas_d41():
	ecrire("sfx_pas_d41", _pas_nu(170, 0.22))


@son
def sfx_pas_d41_2():
	ecrire("sfx_pas_d41_2", _pas_nu(140, 0.3))


@son
def sfx_pas_d41_3():
	ecrire("sfx_pas_d41_3", _pas_nu(200, 0.18))


@son
def sfx_souffle_d41():
	"""Une respiration lente et rauque, discrète : inspiration, court arrêt, expiration qui accroche."""
	d = 2.6
	x = np.zeros(int(d * SR))
	for debut, duree, f1, f2, force in ((0.0, 0.85, 700, 2600, 0.55), (1.05, 1.25, 350, 1800, 1.0)):
		n = int(duree * SR)
		b = rose(duree)
		b = resonance(b, 520 if force < 1 else 380, 3) * 0.6 + passe_bande(b, f1, f2) * 0.6
		env = np.sin(np.linspace(0, np.pi, n)) ** 1.6
		# La gorge accroche : un léger grain irrégulier sur l'expiration.
		if force >= 1:
			env *= 1 + 0.35 * (passe_bas(bruit(duree), 30) / 0.05).clip(-1, 1)
		poser(x, b / (np.max(np.abs(b)) + 1e-9) * env * force, debut)
	ecrire("sfx_souffle_d41", reverb(passe_bas(x, 3500), 0.4, 0.15, 2500))


@son
def sfx_moteur_g41():
	"""Un servomoteur fatigué : le moteur monte, les engrenages cliquettent, un petit arrêt sec."""
	d = 0.8
	tt = t(d)
	f = np.interp(tt, [0, 0.12, 0.6, 0.8], [180, 420, 470, 300])
	phase = 2 * np.pi * np.cumsum(f) / SR
	moteur = np.sign(np.sin(phase)) * 0.4 + np.sin(2 * phase) * 0.3
	moteur = passe_bas(moteur, 2200) * enveloppe(len(tt), 0.06, 0.15)
	x = moteur * 0.5
	dents = np.zeros(len(tt))
	for q in np.arange(0.05, 0.62, 0.035):
		poser(dents, passe_haut(bruit(0.004), 3000) * decroissance(int(0.004 * SR), 0.001), q + rng.uniform(0, 0.008))
	x += dents * 0.25
	stop = partiels([620, 1490], 0.15, [0.03, 0.015], [1.0, 0.4])
	poser(x, stop * 0.5, 0.63)
	ecrire("sfx_moteur_g41", reverb(x, 0.3, 0.12, 4000))


@son
def sfx_preparation_g41():
	"""Le Gardien se prépare : un relais claque puis deux notes qui montent, courtes et sourdes."""
	d = 0.7
	x = np.zeros(int(d * SR))
	poser(x, passe_haut(bruit(0.006), 2000) * decroissance(int(0.006 * SR), 0.0015) * 0.8, 0.0)
	for k, (debut, f) in enumerate(((0.06, 440.0), (0.26, 587.0))):
		n = int(0.16 * SR)
		tt = np.arange(n) / SR
		note = (np.sin(2 * np.pi * f * tt) + 0.3 * np.sin(2 * np.pi * 2 * f * tt)) * enveloppe(n, 0.01, 0.06)
		poser(x, note * (0.6 + 0.2 * k), debut)
	ecrire("sfx_preparation_g41", passe_bas(x, 2500))


@son
def amb_pompes():
	"""Salle des pompes remise en marche : bourdonnement du moteur et coup de piston régulier (boucle)."""
	# 6,4 s de boucle + 0,5 s de fondu (ecrire raccorde la fin sur le début) : un coup toutes les 1,6 s.
	d = 6.9
	tt = t(d)
	x = np.zeros(len(tt))
	for f, a in ((50, 1.0), (100, 0.6), (150, 0.25), (300, 0.08)):
		x += a * np.sin(2 * np.pi * f * tt + rng.uniform(0, 6.28))
	x *= 0.35
	x += passe_bas(rose(d), 400) * 0.6
	for q in np.arange(0.0, 6.4, 1.6):
		coup = passe_bas(bruit(0.3), 160, 3) * decroissance(int(0.3 * SR), 0.07)
		poser(x, coup / np.max(np.abs(coup)) * 0.7, q)
		eau = passe_bande(bruit(0.6), 300, 1500) * enveloppe(int(0.6 * SR), 0.15, 0.3)
		poser(x, eau / np.max(np.abs(eau)) * 0.2, q + 0.25)
	ecrire("amb_pompes", x, boucle=True)


@son
def amb_confinement():
	"""Confinement : un ronflement froid et lointain, à peine un sifflement électrique (boucle)."""
	d = 8.5
	tt = t(d)
	x = passe_bas(rose(d), 180) * 1.0
	x += 0.15 * np.sin(2 * np.pi * 60 * tt) + 0.05 * np.sin(2 * np.pi * 120 * tt)
	x += passe_bande(bruit(d), 5000, 7000) * 0.01
	x *= 1 + 0.25 * np.sin(2 * np.pi * tt / 4.0)
	ecrire("amb_confinement", x, boucle=True)


def _cliquetis(f, coups):
	"""Un tuyau qui se dilate au loin : quelques coups métalliques espacés, très réverbérés."""
	d = 1.6
	x = np.zeros(int(d * SR))
	p = 0.0
	for k in range(coups):
		coup = partiels([f, f * 2.71, f * 4.2], 0.6, [0.18, 0.08, 0.04], [1.0, 0.45, 0.2])
		poser(x, coup * (1.0 - 0.25 * k), p)
		p += rng.uniform(0.12, 0.28)
	return reverb(passe_bas(x, 3000), 1.0, 0.45, 2500)


@son
def sfx_cliquetis_tuyau():
	ecrire("sfx_cliquetis_tuyau", _cliquetis(240, 2))


@son
def sfx_cliquetis_tuyau_2():
	ecrire("sfx_cliquetis_tuyau_2", _cliquetis(310, 3))


@son
def sfx_cliquetis_tuyau_3():
	ecrire("sfx_cliquetis_tuyau_3", _cliquetis(195, 1))


# --- Le Veilleur G-61 (v49, chapitre 6) ----------------------------------------------------

@son
def sfx_signal_g61():
	"""Le Veilleur signale : trois bips courts et clairs qui descendent (pas une alarme)."""
	d = 0.75
	x = np.zeros(int(d * SR))
	for k, f in enumerate((1320.0, 1175.0, 988.0)):
		n = int(0.11 * SR)
		tt = np.arange(n) / SR
		bip = (np.sin(2 * np.pi * f * tt) + 0.2 * np.sin(2 * np.pi * 3 * f * tt)) * enveloppe(n, 0.005, 0.04)
		poser(x, bip * 0.7, 0.04 + k * 0.2)
	ecrire("sfx_signal_g61", reverb(passe_bas(x, 5000), 0.25, 0.15, 5000))


@son
def sfx_roues_g61():
	"""Roulage du Veilleur : petit moteur électrique régulier et roues caoutchoutées sur le béton."""
	d = 1.6
	tt = t(d)
	f = 210 + 6 * np.sin(2 * np.pi * 1.5 * tt)
	phase = 2 * np.pi * np.cumsum(f) / SR
	moteur = (np.sin(phase) * 0.5 + np.sin(2 * phase) * 0.25 + np.sign(np.sin(phase)) * 0.08)
	moteur = passe_bas(moteur, 1600) * 0.5
	sol = passe_bande(rose(d), 120, 900) * 0.6
	x = (moteur + sol) * enveloppe(len(tt), 0.08, 0.12)
	ecrire("sfx_roues_g61", x)


# --- Le pavillon condamné (v69, chapitre 8) : un calme trop propre ----------------------------

@son
def amb_papier():
	"""Une machine à papier derrière une cloison : un tour régulier, un galet, une feuille qui passe."""
	d = 12.5
	x = passe_bande(rose(d), 90, 420) * 0.22
	x += 0.05 * np.sin(2 * np.pi * 100 * t(d)) + 0.02 * np.sin(2 * np.pi * 200 * t(d))
	n = int(0.05 * SR)
	for k in range(24):
		clic = passe_bande(rng.standard_normal(n), 700, 2600) * np.exp(-np.arange(n) / (0.007 * SR))
		poser(x, clic * (0.5 if k % 2 else 0.8), 0.2 + k * 0.5)
	m = int(0.34 * SR)
	for k in range(6):
		feuille = passe_bande(rng.standard_normal(m), 1500, 5200) * np.hanning(m)
		poser(x, feuille * 0.22, 0.45 + k * 2.0)
	ecrire("amb_papier", passe_bas(x, 5000), True)


@son
def amb_projecteur():
	"""Projecteur de cinéma : moteur, souffle de la lampe, et la griffe qui tire la pellicule."""
	d = 8.5
	x = passe_bande(rose(d), 200, 2400) * 0.3
	x += 0.1 * np.sin(2 * np.pi * 100 * t(d)) + 0.05 * np.sin(2 * np.pi * 150 * t(d) + 0.6)
	n = int(0.022 * SR)
	for k in range(int(d * 16) - 1):
		coup = passe_bande(rng.standard_normal(n), 1100, 4200) * np.exp(-np.arange(n) / (0.0035 * SR))
		poser(x, coup * (0.62 if k % 2 else 0.5), k / 16.0)
	ecrire("amb_projecteur", passe_bas(x, 6000), True)


# --- Le centre de contrôle (v75, chapitre 9) : des machines qui parlent entre elles -----------

@son
def amb_relais():
	"""Une armoire à relais : bourdonnement du transformateur et petites rafales de contacts."""
	d = 12.5
	tt = t(d)
	x = 0.1 * np.sin(2 * np.pi * 100 * tt) + 0.05 * np.sin(2 * np.pi * 300 * tt + 0.4) + passe_bande(rose(d), 80, 500) * 0.12
	n = int(0.03 * SR)
	pos = 0.3
	while pos < d - 0.8:
		for k in range(int(rng.integers(1, 6))):
			coup = passe_bande(rng.standard_normal(n), 1300, 4800) * np.exp(-np.arange(n) / (0.003 * SR))
			poser(x, coup * rng.uniform(0.25, 0.7), pos + k * 0.075)
		pos += rng.uniform(0.35, 1.3)
	ecrire("amb_relais", passe_bas(x, 6000), True)


@son
def amb_bande():
	"""Un magnétophone qui tourne sur une bande vide : souffle, moteur, et la bobine un peu voilée."""
	d = 10.5
	tt = t(d)
	x = air(d, 900, 6000) * (0.1 + 0.02 * np.sin(2 * np.pi * 0.8 * tt))
	x += 0.07 * np.sin(2 * np.pi * 50 * tt) + 0.03 * np.sin(2 * np.pi * 150 * tt)
	m = int(0.16 * SR)
	for k in range(int(d * 0.8)):
		frotte = passe_bande(rng.standard_normal(m), 400, 1800) * np.hanning(m)
		poser(x, frotte * 0.16, 0.3 + k / 0.8)
	ecrire("amb_bande", x, True)


@son
def amb_onde():
	"""Un récepteur d'ondes courtes la nuit : souffle qui va et vient, sifflement qui glisse."""
	d = 16.5
	tt = t(d)
	lent = 0.6 + 0.4 * np.sin(2 * np.pi * tt / 8.0)
	x = air(d, 350, 2600) * 0.09 * lent
	f = 640 + 130 * np.sin(2 * np.pi * tt / 16.0) + 25 * np.sin(2 * np.pi * 0.31 * tt)
	x += np.sin(2 * np.pi * np.cumsum(f) / SR) * 0.045 * (1.3 - lent)
	for k in range(5):
		b = np.sin(2 * np.pi * 880 * t(0.09)) * np.hanning(int(0.09 * SR))
		poser(x, b * 0.11, 9.0 + k * 0.3)
	ecrire("amb_onde", passe_bas(x, 3200), True)


@son
def sfx_cafe():
	"""La machine à café : une pièce de moteur, un hoquet, le filet dans le gobelet."""
	d = 2.6
	tt = t(d)
	x = np.sign(np.sin(2 * np.pi * 62 * tt)) * 0.1 * ((tt > 0.1) & (tt < 0.9))
	x += passe_bande(rose(d), 300, 1500) * 0.4 * ((tt > 0.1) & (tt < 0.9))
	filet = passe_bande(bruit(d), 700, 3800) * 0.3 * np.clip((tt - 1.0) * 8, 0, 1) * np.clip((2.35 - tt) * 6, 0, 1)
	x += resonance(filet, 1400, 2.0) + filet * 0.3
	for pos in (0.02, 0.94, 2.4):
		m = int(0.06 * SR)
		poser(x, passe_bande(bruit(0.06), 200, 1400) * np.exp(-np.arange(m) / (0.012 * SR)) * 0.9, pos)
	ecrire("sfx_cafe", passe_bas(x, 6500))


# --- Au-delà du périmètre (v79, chapitre 10) : dehors, enfin, et les pas ne résonnent plus ----

def _oiseau(f, notes):
	"""Un petit sifflement par note : (début, durée, départ, arrivée) en fraction de f."""
	d = max(a + l for a, l, _, _ in notes) + 0.05
	x = np.zeros(int(d * SR))
	for a, l, f0, f1 in notes:
		n = int(l * SR)
		ph = 2 * np.pi * np.cumsum(np.linspace(f * f0, f * f1, n)) / SR
		poser(x, (np.sin(ph) + 0.12 * np.sin(2 * ph)) * np.hanning(n), a)
	return x


@son
def amb_aube():
	"""Le dehors au lever du jour : un air léger, une grive toute proche, deux merles plus loin."""
	d = 24.5
	tt = t(d)
	x = air(d, 180, 1400) * 0.022 * (0.7 + 0.3 * np.sin(2 * np.pi * tt / 12.0))
	grive = _oiseau(3300, [(0, 0.09, 1, 1.25), (0.13, 0.09, 1, 1.25), (0.26, 0.14, 1.3, 0.85)])
	merle = _oiseau(2150, [(0, 0.22, 1, 1.12), (0.27, 0.18, 1.2, 0.95), (0.5, 0.3, 0.9, 1.05), (0.84, 0.12, 1.5, 1.7)])
	pinson = _oiseau(4100, [(k * 0.085, 0.07, 1.1 - 0.05 * k, 0.95 - 0.05 * k) for k in range(7)])
	for cri, places, force in ((grive, (1.2, 2.1, 9.4, 17.3, 18.2), 0.3), (merle, (5.0, 13.1, 20.8), 0.2), (pinson, (7.2, 15.9), 0.12)):
		for p in places:
			poser(x, cri * force * rng.uniform(0.7, 1.0), p)
	ecrire("amb_aube", reverb(x, 1.2, 0.18, 4500)[:len(x)], True)


@son
def amb_feuilles():
	"""Le bois : les feuilles bougent par vagues, une branche craque, un pic frappe cinq coups."""
	d = 18.5
	tt = t(d)
	vagues = 0.45 + 0.35 * np.sin(2 * np.pi * tt / 9.0) + 0.2 * np.sin(2 * np.pi * tt / 3.6 + 1.0)
	x = air(d, 1400, 7000) * 0.2 * np.clip(vagues, 0.1, 1.0)
	n = int(0.05 * SR)
	for k in range(5):
		coup = passe_bande(rng.standard_normal(n), 600, 1900) * np.exp(-np.arange(n) / (0.006 * SR))
		poser(x, coup * 0.9, 6.2 + k * 0.075)
	for p in (2.4, 12.8, 13.0):
		poser(x, passe_bande(rng.standard_normal(n), 300, 2400) * np.exp(-np.arange(n) / (0.01 * SR)) * 0.45, p)
	ecrire("amb_feuilles", x, True)


@son
def amb_etang():
	"""L'étang : un clapot contre les planches, un filet d'eau, deux grenouilles qui ne sont pas d'accord."""
	d = 16.5
	x = air(d, 350, 1800) * 0.02
	for _ in range(42):
		dd = rng.uniform(0.05, 0.16)
		f0 = rng.uniform(260, 620)
		n = int(dd * SR)
		bulle = np.sin(2 * np.pi * np.cumsum(f0 * np.linspace(1, 1.5, n)) / SR) * np.hanning(n)
		poser(x, bulle * rng.uniform(0.08, 0.3), rng.uniform(0.2, d - 0.8))
	for p, f, k in ((3.0, 105, 5), (4.1, 82, 3), (10.2, 105, 6), (11.6, 82, 2)):
		n = int(0.11 * SR)
		for i in range(k):
			tt = np.arange(n) / SR
			coa = np.sign(np.sin(2 * np.pi * f * tt)) * np.hanning(n)
			poser(x, passe_bande(coa, 500, 1700) * 0.55, p + i * 0.15)
	ecrire("amb_etang", passe_bas(x, 5000), True)


@son
def amb_rails():
	"""La voie abandonnée : le vent chante dans les fils, le vieux wagon grince un peu."""
	d = 15.5
	tt = t(d)
	x = air(d, 150, 900) * 0.05
	for f, a, l in ((293, 0.05, 7.5), (440, 0.03, 5.0), (587.5, 0.02, 3.75)):
		x += a * np.sin(2 * np.pi * f * tt + 0.8 * np.sin(2 * np.pi * tt / l)) * (0.5 + 0.5 * np.sin(2 * np.pi * tt / l + f))
	for p, f in ((3.6, 410), (9.8, 350)):
		n = int(0.8 * SR)
		g = np.cumsum(f * (1 + 0.1 * np.sin(2 * np.pi * 1.3 * np.arange(n) / SR)) + rng.standard_normal(n) * 60) / SR
		x_g = passe_bande(np.sign(np.sin(2 * np.pi * g)), 500, 2600) * np.hanning(n)
		poser(x, x_g * 0.12, p)
	ecrire("amb_rails", passe_bas(x, 5000), True)


@son
def amb_horloge():
	"""L'horloge arrêtée : le mécanisme essaie, à chaque seconde, et retombe. Des tics, jamais de tac."""
	d = 12.5
	x = 0.02 * np.sin(2 * np.pi * 100 * t(d)) + air(d, 200, 900) * 0.008
	n = int(0.09 * SR)
	for k in range(12):
		tic = passe_bande(rng.standard_normal(n), 1500, 4200) * np.exp(-np.arange(n) / (0.004 * SR))
		tic += 0.5 * partiels([620, 1480], 0.09, [0.02, 0.01])[:n]
		poser(x, tic * (0.8 if k % 6 else 1.0), 0.15 + k)
		poser(x, tic * 0.18, 0.31 + k)
	ecrire("amb_horloge", x, True)


@son
def amb_ruches():
	"""Trois ruches qui se réveillent : beaucoup d'ailes, presque la même note."""
	d = 12.5
	tt = t(d)
	x = np.zeros(len(tt))
	for _ in range(26):
		f = rng.uniform(205, 255)
		vib = f + 5 * np.sin(2 * np.pi * rng.uniform(0.2, 0.9) * tt + rng.uniform(0, 6))
		ph = 2 * np.pi * np.cumsum(vib) / SR
		x += (np.sin(ph) + 0.5 * np.sin(2 * ph) + 0.25 * np.sin(3 * ph)) * (0.6 + 0.4 * np.sin(2 * np.pi * rng.uniform(0.05, 0.4) * tt + rng.uniform(0, 6)))
	x = passe_bas(x / np.std(x), 1800) * 0.3
	# Une abeille passe plus près.
	for p in (2.6, 8.1):
		n = int(1.3 * SR)
		f = np.linspace(262, 236, n)
		poser(x, np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * np.hanning(n) * 0.22, p)
	ecrire("amb_ruches", passe_bas(x, 2600), True)


@son
def amb_vallee():
	"""Le belvédère : un vent plus fort, et tout en bas un chien et une cloche, très loin."""
	d = 20.5
	tt = t(d)
	x = air(d, 120, 1100) * 0.16 * (0.6 + 0.3 * np.sin(2 * np.pi * tt / 10.0) + 0.1 * np.sin(2 * np.pi * tt / 2.9))
	cloche = partiels([392, 784, 933, 1176], 3.0, [1.2, 0.7, 0.5, 0.3], [1.0, 0.5, 0.35, 0.2])
	for p in (4.0, 6.4):
		poser(x, passe_bas(cloche, 1200) * 0.1, p)
	n = int(0.16 * SR)
	for p in (12.0, 12.4, 13.6):
		ouaf = np.sign(np.sin(2 * np.pi * np.cumsum(np.linspace(420, 260, n)) / SR)) * np.hanning(n)
		poser(x, passe_bande(ouaf, 400, 1100) * 0.18, p)
	ecrire("amb_vallee", x, True)


@son
def amb_grillons():
	"""Le bord de la route : des grillons qui n'ont pas vu l'heure, et un fil électrique qui chante."""
	d = 13.5
	tt = t(d)
	x = air(d, 250, 1300) * 0.03 + 0.02 * np.sin(2 * np.pi * 100 * tt)
	for f, pas, dec, force in ((4300, 0.62, 0.1, 0.16), (3900, 0.81, 0.35, 0.09)):
		p = dec
		while p < d - 0.7:
			for k in range(3):
				n = int(0.035 * SR)
				poser(x, np.sin(2 * np.pi * f * np.arange(n) / SR) * np.hanning(n) * force, p + k * 0.045)
			p += pas
	ecrire("amb_grillons", x, True)


@son
def sfx_plouf():
	"""Un caillou dans l'étang."""
	d = 1.1
	x = np.zeros(int(d * SR))
	n = int(0.3 * SR)
	poser(x, passe_bande(bruit(0.3), 500, 4200) * np.exp(-np.arange(n) / (0.05 * SR)) * 0.5, 0.0)
	for p, f in ((0.05, 240), (0.2, 420), (0.34, 560)):
		m = int(0.14 * SR)
		poser(x, np.sin(2 * np.pi * np.cumsum(np.linspace(f, f * 1.7, m)) / SR) * np.hanning(m) * 0.6, p)
	ecrire("sfx_plouf", reverb(x, 0.6, 0.15, 3000))


@son
def sfx_abeilles():
	"""Une ruche dérangée : le ton monte d'un coup, puis se calme."""
	d = 1.7
	tt = t(d)
	x = np.zeros(len(tt))
	for _ in range(14):
		f = rng.uniform(215, 260) * (1 + 0.38 * np.exp(-((tt - 0.45) / 0.35) ** 2))
		ph = 2 * np.pi * np.cumsum(f) / SR
		x += np.sin(ph) + 0.6 * np.sin(2 * ph) + 0.4 * np.sin(3 * ph)
	ecrire("sfx_abeilles", passe_bas(x, 3000) * enveloppe(len(tt), 0.08, 0.7))


def _pas_mou(nom, bas, haut, grains, sourd):
	"""Un pas dehors : le poids du corps, puis ce qui bouge sous la semelle."""
	d = 0.34
	x = np.zeros(int(d * SR))
	n = int(0.09 * SR)
	poser(x, passe_bas(rng.standard_normal(n), 170) * np.exp(-np.arange(n) / (0.022 * SR)) * sourd, 0.005)
	for _ in range(grains):
		m = int(rng.uniform(0.004, 0.02) * SR)
		grain = passe_bande(rng.standard_normal(m + 200), bas, haut)[:m] * np.exp(-np.arange(m) / (m / 4))
		poser(x, grain * rng.uniform(0.2, 0.8), min(0.27, abs(rng.normal(0.05, 0.055))))
	ecrire(nom, x * enveloppe(len(x), 0.002, 0.08))


def _pas_de(nom, bas, haut, grains, sourd):
	for k in range(3):
		_pas_mou(nom + ("" if k == 0 else "_%d" % (k + 1)), bas, haut, grains, sourd)


@son
def sfx_pas_herbe():
	_pas_de("sfx_pas_herbe", 1200, 5200, 26, 2.2)


@son
def sfx_pas_feuilles():
	_pas_de("sfx_pas_feuilles", 1800, 8000, 60, 0.9)


@son
def sfx_pas_gravier():
	_pas_de("sfx_pas_gravier", 700, 4800, 40, 1.4)


@son
def sfx_pas_bois():
	"""Une planche creuse, pas tout à fait clouée."""
	for k in range(3):
		x = partiels([118 + 9 * k, 236 + 14 * k, 402], 0.3, [0.05, 0.03, 0.02], [1.0, 0.6, 0.3])
		n = int(0.02 * SR)
		poser(x, passe_bande(rng.standard_normal(n), 400, 2600) * np.exp(-np.arange(n) / (0.003 * SR)) * 0.6, 0.0)
		ecrire("sfx_pas_bois" + ("" if k == 0 else "_%d" % (k + 1)), x)


def main():
	noms = sys.argv[1:] or list(SONS)
	inconnus = [n for n in noms if n not in SONS]
	if inconnus:
		sys.exit("Sons inconnus : %s (connus : %s)" % (", ".join(inconnus), ", ".join(SONS)))
	os.makedirs(AUDIO, exist_ok=True)
	for nom in noms:
		global rng
		rng = np.random.default_rng(zlib.crc32(nom.encode()))
		SONS[nom]()
		print("fait :", nom)


if __name__ == "__main__":
	main()
