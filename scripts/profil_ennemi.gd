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
