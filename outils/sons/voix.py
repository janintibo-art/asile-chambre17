#!/usr/bin/env python3
"""Voix de l'interphone : synthèse puis passage dans un vieux haut-parleur de couloir.

Usage :
  python3 -I outils/sons/voix.py pico   [sortie.ogg]   voix Pico TTS (SVOX, Apache 2.0), paquet libttspico-utils
  python3 -I outils/sons/voix.py appels                réponses de l'interphone à la sonnette (v16) : audio/voix_appel_1.ogg à 3
  python3 -I outils/sons/voix.py alerte                annonce de la fin du chapitre (v19) : audio/voix_alerte.ogg
  python3 -I outils/sons/voix.py aile                  arrivée dans l'aile abandonnée (v21) : audio/voix_aile.ogg
  python3 -I outils/sons/voix.py liaison               le standard répond (v22) : audio/voix_liaison.ogg
  python3 -I outils/sons/voix.py archives              entrée dans les archives (v22) : audio/voix_archives.ogg
  python3 -I outils/sons/voix.py combine               le combiné du standard (v23) : audio/voix_combine.ogg
  python3 -I outils/sons/voix.py cassette              la cassette 03:17 (v23) : audio/voix_cassette.ogg
  python3 -I outils/sons/voix.py archives_intro        arrivée dans les archives (v28) : audio/voix_archives_intro.ogg
  python3 -I outils/sons/voix.py bande04               la bande 04, piste B (v28) : audio/voix_bande04.ogg
  python3 -I outils/sons/voix.py consultation          l'appareil de consultation (v28) : audio/voix_consultation.ogg
  python3 -I outils/sons/voix.py niveau                au seuil du niveau -1 (v28) : audio/voix_niveau_moins1.ogg
  python3 -I outils/sons/voix.py controle              les quatre phrases du centre de contrôle (v75) : audio/voix_controle_1.ogg à 4
  python3 -I outils/sons/voix.py perimetre             les quatre phrases du périmètre (v79) : audio/voix_perimetre_1.ogg à 4
  python3 -I outils/sons/voix.py pavillon              les trois annonces du pavillon (v69) : audio/voix_pavillon_1.ogg à 3
  python3 -I outils/sons/voix.py espeak [sortie.ogg]   voix eSpeak NG (sans MBROLA)
  python3 -I outils/sons/voix.py fichier.wav [sortie.ogg]  une voix déjà enregistrée (avec l'accord écrit de la personne)

Sortie par défaut : audio/voix_patient17.ogg (mono 44,1 kHz, Ogg Vorbis).
Il faut numpy, scipy et ffmpeg (comme sons.py). Texte : réplique V01 du dossier de la chambre 17.
"""
import os
import subprocess
import sys
import tempfile
import zlib

import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, iirpeak, lfilter, resample_poly, fftconvolve

SR = 44100
ICI = os.path.dirname(os.path.abspath(__file__))
PROJET = os.path.dirname(os.path.dirname(ICI))

PHRASES = [
    ("Patient numéro dix-sept.", 320),
    ("Veuillez rester dans votre chambre.", 260),
    ("Le personnel viendra vous chercher.", 480),
    ("Ne faites confiance à personne.", 400),
    ("Même pas à vos souvenirs.", 0),
]


# Réponses à la sonnette d'appel (v16), de plus en plus agacées.
APPELS = [
    [("Votre appel a bien été enregistré.", 350), ("Un membre du personnel passera vous voir dans environ", 700),
     ("quarante-sept ans.", 400), ("Merci de votre patience.", 0)],
    [("Vous avez déjà appelé.", 400), ("Votre position dans la file d'attente :", 500), ("dix-sept.", 0)],
    [("Ce bouton n'est pas un jouet.", 450), ("Le patient dix-sept est prié de cesser immédiatement.", 0)],
]


# Annonce de la fin du chapitre 1 (v19) : le patient est sorti de sa chambre, les issues se ferment.
ALERTE = [("Attention.", 450), ("Le patient numéro dix-sept a quitté sa chambre.", 500),
          ("Fermeture de toutes les issues.", 0)]


def synthese_pico(chemin, phrases=None):
    phrases = phrases or PHRASES
    morceaux = "".join("%s<break time='%dms'/> " % (p, b) if b else p for p, b in phrases)
    texte = "<speed level='93'><pitch level='94'>%s</pitch></speed>" % morceaux
    subprocess.run(["pico2wave", "-l", "fr-FR", "-w", chemin, texte], check=True)


def synthese_espeak(chemin):
    texte = " ".join(p for p, _ in PHRASES)
    subprocess.run(["espeak-ng", "-v", "fr", "-s", "140", "-p", "32", "-g", "5", "-w", chemin, texte], check=True)


def lire(chemin):
    sr, x = wavfile.read(chemin)
    x = x.astype(np.float64)
    if x.ndim > 1:
        x = x.mean(axis=1)
    x /= max(1e-9, np.max(np.abs(x)))
    g = np.gcd(sr, SR)
    return resample_poly(x, SR // g, sr // g)


def passe_bande(x, bas, haut, ordre=4):
    return sosfilt(butter(ordre, [bas, haut], btype="band", fs=SR, output="sos"), x)


def haut_parleur(voix, rng):
    """Petit haut-parleur à pavillon fatigué, dans un couloir carrelé, entendu à travers une porte."""
    v = passe_bande(voix, 320.0, 3600.0)
    b, a = iirpeak(1750.0, 2.2, fs=SR)
    v = v + 0.6 * lfilter(b, a, v)
    b, a = iirpeak(950.0, 3.0, fs=SR)
    v = v + 0.3 * lfilter(b, a, v)
    v /= np.max(np.abs(v))
    v = np.tanh(2.6 * v) / np.tanh(2.6)
    v = passe_bande(v, 280.0, 4200.0, 2)
    # Réverbération du couloir (carrelage) : bruit qui décroît en 1,3 s
    n = int(1.0 * SR)
    ir = rng.standard_normal(n) * np.exp(-np.linspace(0, 6.0, n))
    ir = passe_bande(ir, 400.0, 3000.0, 2)
    ir[0] = 0.0
    ir /= np.sqrt(np.sum(ir ** 2))
    r = fftconvolve(v, ir)
    r = np.concatenate([r, np.zeros(max(0, len(v) + n - len(r)))])[: len(v) + n]
    sec = np.concatenate([v, np.zeros(n)])
    return sec * 0.82 + r * 0.32


def gresillement(duree, rng, fort=0.12):
    n = int(duree * SR)
    s = passe_bande(rng.standard_normal(n), 900.0, 6000.0, 2) * fort
    for _ in range(int(duree * 22)):
        i = rng.integers(0, n - 40)
        s[i:i + 40] += rng.uniform(-0.5, 0.5) * np.exp(-np.arange(40) / 8.0)
    env = np.minimum(1.0, np.minimum(np.arange(n), n - np.arange(n)) / (0.04 * SR))
    return s * env


def assembler(voix, rng):
    hp = haut_parleur(voix, rng)
    avant = gresillement(0.45, rng)
    apres = gresillement(0.35, rng)
    clac = np.zeros(int(0.03 * SR))
    clac[:60] = np.hanning(60) * 0.7
    fond = np.concatenate([avant, clac, np.zeros(len(hp)), clac, apres])
    sortie = fond.copy()
    debut = len(avant) + len(clac)
    sortie[debut:debut + len(hp)] += hp
    # léger souffle et ronflement 50 Hz pendant que le micro est ouvert
    t = np.arange(len(hp)) / SR
    sortie[debut:debut + len(hp)] += 0.012 * np.sin(2 * np.pi * 50 * t) + 0.006 * passe_bande(rng.standard_normal(len(hp)), 1500, 5000, 2)
    return sortie / np.max(np.abs(sortie)) * 0.89


def ecrire(x, chemin):
    with tempfile.TemporaryDirectory() as d:
        w = os.path.join(d, "v.wav")
        wavfile.write(w, SR, (x * 32767).astype(np.int16))
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", w, "-c:a", "libvorbis", "-q:a", "5", "-ac", "1",
                        "-fflags", "+bitexact", "-map_metadata", "-1", chemin], check=True)


# Arrivée dans l'aile abandonnée (v21, réplique V21 du dossier du chapitre 2).
AILE = [("Patient dix-sept.", 600), ("Votre présence dans cette aile n'est pas autorisée.", 450),
        ("Veuillez regagner votre chambre.", 900), ("Si vous vous souvenez encore de son emplacement.", 0)]


# Le standard du poste, quand la liaison est établie (v22, réplique V22 du dossier).
LIAISON = [("Liaison archives établie.", 500), ("Identification du personnel requise.", 0)]

# Au seuil des archives (v22, réplique V23 du dossier).
ARCHIVES = [("Accès autorisé.", 700), ("Dossier du patient dix-sept.", 500), ("En cours de recherche.", 0)]


# Le combiné du standard, décroché sans liaison (v23, gag G24 du dossier).
COMBINE = [("Service fermé.", 350), ("Pour cause de service fermé.", 0)]

# La cassette « 03:17 — B — copie privée » (v23, preuve P22 du dossier).
CASSETTE = [("Les résultats ne correspondent pas aux dossiers.", 900), ("N'ouvrez pas les archives sans moi.", 1100),
            ("S'ils vous demandent qui a enregistré ce message.", 700), ("Dites que vous ne vous souvenez plus.", 0)]


# Chapitre 3 (v28), répliques du dossier « Les archives interdites ».
ARCHIVES_INTRO = [("Recherche terminée.", 600), ("Trois dossiers correspondent à votre matricule.", 500),
                  ("Veuillez procéder à une vérification manuelle.", 0)]
BANDE04 = [("La cote de contrôle est la série L, bande zéro quatre, piste B.", 800),
           ("Le registre a été corrigé après l'incident.", 700), ("Consulte la version de référence.", 900),
           ("Si les trois dossiers ont la même photo, ne choisis aucun nom.", 0)]
CONSULTATION = [("Référence retrouvée.", 500), ("Lecture de l'état antérieur disponible.", 0)]
NIVEAU = [("Accès au niveau inférieur autorisé.", 700), ("Les originaux ne sont pas conservés ici.", 0)]


# Chapitre 8 (v69) : trois annonces, trop polies, au haut-parleur du pavillon.
PAVILLON = [
    [("Toute modification du programme.", 350), ("Doit être programmée.", 0)],
    [("Nous vous remercions.", 450), ("D'avoir été spontanément conformes.", 0)],
    [("La version officielle sera actualisée.", 500), ("Lorsque le passé sera validé.", 0)],
]


# Chapitre 9 (v75) : trois annonces du centre de contrôle, et la réponse de l'antenne.
CONTROLE = [
    [("Le personnel est prié.", 350), ("De ne pas écouter ce qu'il entend.", 0)],
    [("Aucun incident n'est à signaler.", 500), ("Merci de ne pas le signaler.", 0)],
    [("Ceci est un enregistrement.", 500), ("Toute réponse sera classée comme un bruit.", 0)],
    [("Ici, l'antenne.", 400), ("Personne ne parle.", 600), ("Merci de continuer.", 0)],
]


# Chapitre 10 (v79) : trois annonces entendues de dehors, de plus en plus loin, et l'interphone de la guérite.
PERIMETRE = [
    [("Le personnel est informé que le dehors est fermé.", 500), ("Merci de rentrer.", 0)],
    [("Si vous entendez cette annonce.", 450), ("Vous n'êtes pas encore assez loin.", 0)],
    [("Vous quittez l'établissement.", 650), ("L'établissement ne vous quitte pas.", 0)],
    [("Qui est là ?", 900), ("Non.", 600), ("Il n'y a personne, dehors.", 0)],
]


def cassette(sortie, phrases=None, graine=b"voix_cassette"):
    """Une voix d'homme fatigué sur une vieille bande. Pico n'a qu'une voix de femme en français :
    elle est descendue d'une quarte et ralentie, puis passée dans un magnétophone usé
    (pleurage, souffle, bande étroite). Ce n'est donc pas la voix du haut-parleur."""
    rng = np.random.default_rng(zlib.crc32(graine))
    with tempfile.TemporaryDirectory() as d:
        brut = os.path.join(d, "brut.wav")
        grave = os.path.join(d, "grave.wav")
        synthese_pico(brut, phrases or CASSETTE)
        sr = 16000
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", brut, "-af",
                        "aresample=%d,asetrate=%d,aresample=%d,atempo=1.22" % (sr, int(sr * 0.74), sr), grave], check=True)
        voix = lire(grave)
    idx = np.where(np.abs(voix) > 0.02)[0]
    voix = voix[max(0, idx[0] - 400): idx[-1] + 2000]
    n = len(voix)
    tt = np.arange(n) / SR
    # Pleurage : la bande ne défile pas tout à fait régulièrement.
    retard = 0.0016 * np.sin(2 * np.pi * 0.7 * tt) + 0.0005 * np.sin(2 * np.pi * 6.3 * tt + 1.0)
    voix = np.interp(np.arange(n) + retard * SR, np.arange(n), voix)
    voix = passe_bande(voix, 180, 3400, 3)
    voix = np.tanh(voix * 2.2) / 2.2
    tete = int(0.9 * SR)
    queue = int(1.2 * SR)
    x = np.concatenate([np.zeros(tete), voix, np.zeros(queue)])
    souffle = passe_bande(rng.standard_normal(len(x)), 1500, 7000, 2)
    x = x / (np.max(np.abs(x)) + 1e-9) + souffle / np.max(np.abs(souffle)) * 0.035
    # La touche LECTURE au début, l'arrêt à la fin.
    for pos in (int(0.05 * SR), len(x) - int(0.35 * SR)):
        m = int(0.03 * SR)
        x[pos:pos + m] += rng.standard_normal(m) * np.exp(-np.arange(m) / (0.004 * SR)) * 0.5
    x = x / np.max(np.abs(x)) * 0.85
    ecrire(x, sortie)
    print("%s : %.1f s" % (sortie, len(x) / SR))


def fabriquer(phrases, sortie, graine):
    rng = np.random.default_rng(zlib.crc32(graine.encode()))
    with tempfile.TemporaryDirectory() as d:
        brut = os.path.join(d, "brut.wav")
        synthese_pico(brut, phrases)
        voix = lire(brut)
    idx = np.where(np.abs(voix) > 0.02)[0]
    voix = voix[max(0, idx[0] - 400): idx[-1] + 2000]
    x = assembler(voix, rng)
    ecrire(x, sortie)
    print("%s : %.1f s" % (sortie, len(x) / SR))


def main():
    source = sys.argv[1] if len(sys.argv) > 1 else "pico"
    if source == "appels":
        for k, phrases in enumerate(APPELS, 1):
            fabriquer(phrases, os.path.join(PROJET, "audio", "voix_appel_%d.ogg" % k), "voix_appel_%d" % k)
        return
    if source == "pavillon":
        for k, phrases in enumerate(PAVILLON, 1):
            fabriquer(phrases, os.path.join(PROJET, "audio", "voix_pavillon_%d.ogg" % k), "voix_pavillon_%d" % k)
        return
    if source == "controle":
        for k, phrases in enumerate(CONTROLE, 1):
            fabriquer(phrases, os.path.join(PROJET, "audio", "voix_controle_%d.ogg" % k), "voix_controle_%d" % k)
        return
    if source == "perimetre":
        for k, phrases in enumerate(PERIMETRE, 1):
            fabriquer(phrases, os.path.join(PROJET, "audio", "voix_perimetre_%d.ogg" % k), "voix_perimetre_%d" % k)
        return
    if source == "alerte":
        fabriquer(ALERTE, os.path.join(PROJET, "audio", "voix_alerte.ogg"), "voix_alerte")
        return
    if source == "aile":
        fabriquer(AILE, os.path.join(PROJET, "audio", "voix_aile.ogg"), "voix_aile")
        return
    if source == "combine":
        fabriquer(COMBINE, os.path.join(PROJET, "audio", "voix_combine.ogg"), "voix_combine")
        return
    if source == "cassette":
        cassette(os.path.join(PROJET, "audio", "voix_cassette.ogg"))
        return
    if source == "archives_intro":
        fabriquer(ARCHIVES_INTRO, os.path.join(PROJET, "audio", "voix_archives_intro.ogg"), "voix_archives_intro")
        return
    if source == "bande04":
        # La même voix anonyme que la cassette 03:17 du chapitre 2 : ce n'est pas celle de l'interphone.
        cassette(os.path.join(PROJET, "audio", "voix_bande04.ogg"), BANDE04, b"voix_bande04")
        return
    if source == "consultation":
        fabriquer(CONSULTATION, os.path.join(PROJET, "audio", "voix_consultation.ogg"), "voix_consultation")
        return
    if source == "niveau":
        fabriquer(NIVEAU, os.path.join(PROJET, "audio", "voix_niveau_moins1.ogg"), "voix_niveau_moins1")
        return
    if source == "liaison":
        fabriquer(LIAISON, os.path.join(PROJET, "audio", "voix_liaison.ogg"), "voix_liaison")
        return
    if source == "archives":
        fabriquer(ARCHIVES, os.path.join(PROJET, "audio", "voix_archives.ogg"), "voix_archives")
        return
    sortie = sys.argv[2] if len(sys.argv) > 2 else os.path.join(PROJET, "audio", "voix_patient17.ogg")
    rng = np.random.default_rng(zlib.crc32(b"voix_patient17"))
    with tempfile.TemporaryDirectory() as d:
        brut = os.path.join(d, "brut.wav")
        if source == "pico":
            synthese_pico(brut)
        elif source == "espeak":
            synthese_espeak(brut)
        else:
            brut = source
        voix = lire(brut)
    # silences du début et de la fin retirés
    seuil = 0.02
    idx = np.where(np.abs(voix) > seuil)[0]
    voix = voix[max(0, idx[0] - 400): idx[-1] + 2000]
    x = assembler(voix, rng)
    ecrire(x, sortie)
    print("%s : %.1f s" % (sortie, len(x) / SR))


if __name__ == "__main__":
    main()
