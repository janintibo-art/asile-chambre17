class_name ProfilEnnemi
extends Resource
## Réglages d'un adversaire fictif du sous-sol (v34). Valeurs de prototype, tirées du dossier
## « Combat_VR » : à équilibrer au casque, ce ne sont pas des mesures.

@export var id := ""
## Coups à porter avec l'outil pour le neutraliser.
@export var charges := 3
## Dégâts d'une attaque en difficulté normale (santé du joueur : 100).
@export var degats := 12.0
## Durée du signal avant l'attaque, en secondes (difficulté normale).
@export var anticipation := 1.2
## Temps de repos après une attaque.
@export var recuperation := 1.4
## Distance à laquelle une attaque peut toucher.
@export var portee := 1.4
## Vitesse de déplacement (0 : immobile).
@export var vitesse := 0.9
## Rectangle (X, Z) où il a le droit d'aller, et ceux qu'il ne touche jamais.
@export var zone := Rect2()
@export var interdits: Array[Rect2] = []
## Rectangle (X, Z) où doit se trouver le joueur pour être attaqué (v41) ; vide : partout.
@export var zone_joueur := Rect2()
## En mode Exploration, s'approche-t-il quand même du joueur (v41 : R-51 non) ?
@export var poursuit_en_exploration := true
## v51 (audit n°10, A10-03) : en mode Exploration, fait-il quand même sa ronde (sans jamais
## poursuivre, préparer un coup ni faire de dégâts) ? Choix de Tibo pour G-61 : oui.
@export var ronde_en_exploration := false
## Son d'un coup de bâton accepté (v35) : tissu pour la présence, métal pour le Gardien.
@export var son_impact := "sfx_impact_tissu"


static func d41() -> ProfilEnnemi:
	var p := ProfilEnnemi.new()
	p.id = "enc_d41"
	p.charges = 3
	p.degats = 12.0
	p.anticipation = 1.2
	p.recuperation = 1.4
	p.portee = 1.4
	p.vitesse = 0.9
	# Le confinement, sans le refuge (ni ses abords immédiats).
	p.zone = Rect2(16.45, 0.45, 5.1, 3.1)
	p.interdits = [SousSol.REFUGE.grow(0.6)]
	return p


static func g41() -> ProfilEnnemi:
	var p := ProfilEnnemi.new()
	p.id = "enc_g41"
	p.charges = 3
	p.degats = 18.0
	p.anticipation = 1.5
	p.recuperation = 1.6
	p.portee = 1.7
	# Machine fixe : elle pivote mais ne se déplace pas (pas de collision fantôme).
	p.vitesse = 0.0
	p.zone = Rect2(EnigmesSousSol.POSITION_G41.x, EnigmesSousSol.POSITION_G41.z, 0, 0)
	p.interdits = [SousSol.RENFONCEMENT.grow(0.3)]
	p.son_impact = "sfx_impact_metal"
	return p


## La Rémanence R-51 (v41, chapitre 5) : valeurs de prototype du dossier, à équilibrer au casque.
static func r51() -> ProfilEnnemi:
	var p := ProfilEnnemi.new()
	p.id = "enc_r51"
	p.charges = 2
	p.degats = 10.0
	p.anticipation = 1.4
	p.recuperation = 1.8
	p.portee = 1.3
	p.vitesse = 0.7
	# La chambre d'essai, à 30 cm des murs ; jamais le refuge élargi ni le coffre.
	p.zone = (Laboratoire.ZONES["essai"] as Rect2).grow(-0.3)
	p.interdits = [Laboratoire.abri("essai").grow(0.6), Rect2(34.35, 12.2, 0.9, 0.75)]
	p.zone_joueur = Laboratoire.ZONES["essai"]
	p.poursuit_en_exploration = false
	# Les deux cages de mesure (et leurs abords).
	for c in [Vector2(36.4, 10.0), Vector2(36.4, 12.0)]:
		p.interdits.append(Rect2(c - Vector2(0.8, 0.8), Vector2(1.6, 1.6)))
	p.son_impact = "sfx_gresillement"
	return p


## Le Conservateur P-51 (v41) : machine fixe, une rencontre par séquence (S1 en AVANT, S2 en
## APRÈS).
static func p51(sequence: int) -> ProfilEnnemi:
	var p := ProfilEnnemi.new()
	p.id = "enc_p51_s%d" % (sequence + 1)
	p.charges = 2
	p.degats = 14.0 if sequence == 0 else 18.0
	p.anticipation = 1.6 if sequence == 0 else 1.9
	p.recuperation = 2.0 if sequence == 0 else 2.4
	p.portee = 2.3 if sequence == 0 else 2.6
	p.vitesse = 0.0
	p.zone = Rect2(EnigmesLabo.CENTRE_NOYAU.x, EnigmesLabo.CENTRE_NOYAU.z, 0, 0)
	p.zone_joueur = Laboratoire.ZONES["noyau"]
	p.son_impact = "sfx_impact_metal"
	return p


## Le Veilleur G-61 (v49, chapitre 6) : gardien mobile mais prévisible, dans l'atelier seulement.
## Valeurs de prototype du dossier (04), à équilibrer au casque : 0,8 m/s, signal 1,4 s, 15 de
## dégâts, repos 1,5 s, portée 1,6 m ; trois impulsions de l'émetteur O61.
static func g61() -> ProfilEnnemi:
	var p := ProfilEnnemi.new()
	p.id = "enc_g61"
	p.charges = 3
	p.degats = 15.0
	p.anticipation = 1.4
	p.recuperation = 1.5
	p.portee = 1.6
	p.vitesse = 0.8
	p.zone = (SortieService.ZONES["atelier"] as Rect2).grow(-0.4)
	p.interdits = RencontresSortie.interdits_g61()
	p.zone_joueur = SortieService.ZONES["atelier"]
	# Exploration : ronde passive (choix de Tibo, v51) ; jamais de poursuite, de signal ni de coup.
	p.poursuit_en_exploration = false
	p.ronde_en_exploration = true
	p.son_impact = "sfx_impact_metal"
	return p


## La Souche D-71 (v54, chapitre 7) : boucle nord du jardin. Valeurs indicatives du dossier (04), à
## équilibrer au casque : 3 impulsions, 10 de dégâts, signal 1,4 s, 0,75 m/s, repos 1,8 s.
static func d71() -> ProfilEnnemi:
	var p := ProfilEnnemi.new()
	p.id = "enc_d71"
	p.charges = 3
	p.degats = 10.0
	p.anticipation = 1.4
	p.recuperation = 1.8
	p.portee = 1.4
	p.vitesse = 0.75
	p.zone = RencontresCour.ZONE_D71
	p.interdits = RencontresCour.interdits_jardin()
	p.zone_joueur = CourSilence.ZONES["jardin"]
	# Exploration : ronde passive lente, jamais de poursuite, de signal offensif ni de coup.
	p.poursuit_en_exploration = false
	p.ronde_en_exploration = true
	p.son_impact = "sfx_impact_tissu"
	return p


## L'Entretien G-71 (v54) : boucle sud du jardin. 3 impulsions, 12 de dégâts, signal 1,6 s,
## 0,95 m/s, repos 2 s.
static func g71() -> ProfilEnnemi:
	var p := ProfilEnnemi.new()
	p.id = "enc_g71"
	p.charges = 3
	p.degats = 12.0
	p.anticipation = 1.6
	p.recuperation = 2.0
	p.portee = 1.6
	p.vitesse = 0.95
	p.zone = RencontresCour.ZONE_G71
	p.interdits = RencontresCour.interdits_jardin()
	p.zone_joueur = CourSilence.ZONES["jardin"]
	p.poursuit_en_exploration = false
	p.ronde_en_exploration = true
	p.son_impact = "sfx_impact_metal"
	return p
