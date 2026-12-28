class_name Fin
extends Node
## Fin du chapitre 1 (v19). Le joueur vient de passer le seuil de la chambre :
## le haut-parleur donne l'alerte, la sirène part et le couloir bat en rouge. Il peut encore
## marcher vers la sortie de secours. Puis les issues se verrouillent devant lui, l'écran passe
## au noir et le rapport de sortie s'affiche (signal rapport).
## Tout avance avec avancer(delta) : les tests font défiler la scène sans attendre.

signal rapport

const ANNONCE := "Haut-parleur : « Attention. Le patient numéro 17 a quitté sa chambre. Fermeture de toutes les issues. »"
const VERROU := "[Un lourd verrou claque : la sortie est condamnée]"
## Écran de fin : titre, ce qui vient de se passer, puis (sous le rapport) la suite.
const TITRE := "Chapitre 1 terminé"
const TEXTE := "Tu es sorti de la chambre 17, mais toutes les issues viennent de se refermer. Il ne reste qu'un chemin : l'aile abandonnée."
const SUITE := "La suite t'attend derrière la porte latérale : le chapitre 2, l'aile abandonnée."
## Passage au chapitre 2 (v21) : le bouton de l'écran de fin, puis l'avertissement avant d'entrer.
const BOUTON_AILE := "Continuer : chapitre 2, l'aile abandonnée"
const TITRE_AILE := "Chapitre 2 : l'aile abandonnée"
const TEXTE_AILE := "Toutes les issues sont fermées, sauf une porte sur le côté du couloir. Ta sortie de la chambre 17 et son rapport sont gardés : tu pourras y revenir par le menu Partie."

# Fin du chapitre 2 (v22)
const TITRE_2 := "Chapitre 2 terminé"
const TEXTE_2 := "La grille des archives est ouverte. Quelque part devant toi, une machine cherche le dossier du patient 17."
const SUITE_2 := "La suite t'attend derrière la grille : le chapitre 3, les archives interdites."
## Passage au chapitre 3 (v26 : les lieux ; v27 : les énigmes ; v28 : preuves, gags, voix).
const BOUTON_ARCHIVES := "Continuer : chapitre 3, les archives interdites"
const TITRE_ARCHIVES := "Chapitre 3 : les archives interdites"
const TEXTE_ARCHIVES := "La grille est ouverte. Derrière elle, une imprimante vient de finir son travail. Ton exploration de l'aile et son rapport sont gardés : tu pourras y revenir par le menu Partie."
const INTRO_ARCHIVES := "[Quelque part devant toi, une imprimante termine son travail]"
# Fin du chapitre 3 (v27)
const ANNONCE_NIVEAU := "Haut-parleur : « Accès au niveau inférieur autorisé. Les originaux ne sont pas conservés ici. »"
const NOTE_VESTIBULE := "Sur la porte du fond, quelqu'un a écrit : « Si tu veux savoir qui tu es, ne crois aucun de ces trois dossiers. »"
const TITRE_3 := "Chapitre 3 terminé"
const TEXTE_3 := "Le niveau inférieur est ouvert. Les originaux ne sont pas conservés ici."
const SUITE_3 := "La suite t'attend derrière la porte du vestibule : le chapitre 4, le sous-sol."
## Passage au chapitre 4 (v31 : les lieux, sans énigmes ni rencontres).
const BOUTON_SOUS_SOL := "Continuer : chapitre 4, le sous-sol"
const TITRE_SOUS_SOL := "Chapitre 4 : le sous-sol"
const TEXTE_SOUS_SOL := "Derrière la porte du vestibule, un ascenseur de service descend au niveau -1. Deux rencontres t'y attendent, chacune résoluble en se battant ou sans se battre. Ta consultation des archives et son rapport sont gardés : tu pourras y revenir par le menu Partie."
const INTRO_SOUS_SOL := "[Les portes de l'ascenseur s'ouvrent sur le niveau -1]"
# Fin du chapitre 4 (pas encore jouable en v31)
const TITRE_4 := "Chapitre 4 terminé"
const TEXTE_4 := "Le laboratoire L-04 est ouvert."
## Défaite dans le sous-sol (combat fictif, v34) : rien n'est perdu de ce qui a été résolu.
const TITRE_DEFAITE := "Tu as dû battre en retraite"
const TEXTE_DEFAITE := "Tu reprends au dernier point sûr. Les énigmes résolues, les objets trouvés et les rencontres déjà passées sont gardés ; la rencontre en cours recommence."
const TEXTE_DEFAITE_SANS_ECRITURE := "Tu reprends au dernier point sûr. La sauvegarde n'a pas pu être écrite pour l'instant : ta progression est gardée en mémoire et le jeu réessaiera à la prochaine étape."
const BOUTON_REPRENDRE := "Reprendre au dernier point sûr"
const BOUTON_EXPLORATION := "Passer en mode exploration et reprendre"
const SUITE_4 := "La suite t'attend derrière la porte blindée : le chapitre 5, le Protocole 17."
## Passage au chapitre 5 (v39 : le laboratoire se visite ; énigmes en v40, rencontres en v41).
const BOUTON_LABO := "Continuer : chapitre 5, le Protocole 17"
const TITRE_LABO := "Chapitre 5 : le Protocole 17"
const TEXTE_LABO := "La porte blindée du laboratoire L-04 s'ouvre. Ses deux rencontres se résolvent avec ou sans combat : depuis les refuges, sans se battre, ou avec le stabilisateur O51. Ton passage au sous-sol et son rapport sont gardés : tu pourras y revenir par le menu Partie."
const INTRO_LABO := "Voix du sas : « Matricule 17 reconnu. Vous êtes en retard pour votre propre expérience. »"
# Fin du chapitre 5 (v40) : textes du dossier.
const TITRE_5 := "Chapitre 5 terminé"
const TEXTE_5 := "Le laboratoire a livré ses originaux. Une sortie de service reste à explorer."
const SUITE_5 := "La suite t'attend derrière la porte de service : le chapitre 6, la dernière porte."
## Passage au chapitre 6 (v46 : la sortie de service se visite ; énigmes en v47, Veilleur en v48).
const BOUTON_SORTIE := "Continuer : chapitre 6, la dernière porte"
const TITRE_SORTIE := "Chapitre 6 : la dernière porte"
const TEXTE_SORTIE := "La porte de service s'ouvre sur une sortie trop belle pour être vraie. Il faudra distinguer le décor de la vraie issue. Ton passage au laboratoire et son rapport sont gardés : tu pourras y revenir par le menu Partie."
const INTRO_SORTIE := "Haut-parleur : « Félicitations, patient 17. Votre procédure est terminée. Nous vous souhaitons une excellente réintégration dans le monde extérieur. »"
# Fin du chapitre 6 (v47) : l'acte I se termine, pas le jeu.
const TITRE_6 := "Acte I terminé — La cour du silence"
const TEXTE_6 := "La cour existe. Le périmètre est fermé."
const SUITE_6 := "La suite t'attend derrière la porte du sas : le chapitre 7, la cour du silence."
const BOUTON_COUR := "Continuer : chapitre 7, la cour du silence"
const TITRE_COUR := "Chapitre 7 : la cour du silence"
const TEXTE_COUR := "Acte II. La porte du sas donne sur la cour de service : enfin dehors, mais le périmètre est fermé. Il reste un pavillon au fond, et quelqu'un attend une réponse. Ta sortie de service et son rapport sont gardés, et la priorité que tu as choisie est retenue pour la suite : tu pourras revenir au chapitre 6 par le menu Partie sans la changer."
const INTRO_COUR := "[Derrière toi, la porte de l'atelier s'est refermée. Devant, une porte de service et un pupitre.]"
const TITRE_7 := "Chapitre 7 terminé"
const TEXTE_7 := "Le sas du pavillon est franchi. T-06 est encore de l'autre côté."
const BOUTON_PAVILLON := "Continuer : chapitre 8, le pavillon condamné"
const BOUTON_AUTRE := "Revenir à un autre chapitre"
const TITRE_AUTRE := "Autres chapitres"
const TEXTE_AUTRE := "Chaque chapitre est gardé comme tu l'as laissé. Tu pourras revenir ici par le menu Partie."
const TITRE_PAVILLON := "Chapitre 8 : le pavillon condamné"
const TEXTE_PAVILLON := "On l'a fermé, mais le programme de la journée continue. Personne ne te poursuit ici : il faut comparer ce qui a été écrit et ce qui s'est passé. Ton passage dans la cour et son rapport sont gardés, et le choix que tu as fait à la fin de l'acte I aussi."
const INTRO_PAVILLON := "[Derrière toi, la porte de la cour s'est refermée. Devant, une réception vide et très bien rangée.]"
const TITRE_8 := "Chapitre 8 terminé"
const TEXTE_8 := "Le sas de sortie s'est refermé derrière toi. Le pavillon continue sans toi, au même programme."
const SUITE_8 := "La suite t'attend derrière le sas : le chapitre 9, le centre de contrôle."
const BOUTON_CONTROLE := "Continuer : chapitre 9, le centre de contrôle"
const TITRE_CONTROLE := "Chapitre 9 : le centre de contrôle"
const TEXTE_CONTROLE := "C'est ici que l'on écrivait la version officielle. Chaque salle a gardé un morceau de la séance n° 17 : une voix, une photo, une heure. Personne ne te poursuit, il faut retrouver ce qui a été changé, et par quoi. Ton passage au pavillon et son rapport sont gardés."
const INTRO_CHAPITRE_9 := "[Derrière toi, la porte du pavillon s'est refermée. Devant, des machines tournent encore, sans personne.]"
const TITRE_9 := "Chapitre 9 terminé"
const TEXTE_9 := "Le dernier sas s'est refermé derrière toi. Dans ton dos, les machines ont recommencé à compter. Elles s'arrêtent à cinq."
const SUITE_9 := "La suite t'attend derrière le dernier sas : le chapitre 10, au-delà du périmètre."
const BOUTON_PERIMETRE := "Continuer : chapitre 10, au-delà du périmètre"
const TITRE_PERIMETRE := "Chapitre 10 : au-delà du périmètre"
const TEXTE_PERIMETRE := "Le dernier sas donne dehors. Le jour se lève, et quelqu'un est déjà passé par là. Un bois, un étang, une vieille voie ferrée, et une route au bout. Personne ne te poursuit : l'asile est sûr que tu vas revenir. Ton passage au centre de contrôle et son rapport sont gardés."
const INTRO_CHAPITRE_10 := "[Derrière toi, le centre de contrôle a verrouillé sa porte. Devant, de l'air froid passe sous la dernière.]"
const TITRE_10 := "Chapitre 10 terminé"
const TEXTE_10 := "Sous le banc de l'abribus, une paire de bottes, pointure 41, et la lanterne n° 4, encore tiède. Dans une des bottes, un papier : « Merci de les rapporter. Moi, je ne peux pas. »\n\nLa route est vide. Pour l'instant."
const SUITE_10 := "La suite de l'acte II : à venir dans une prochaine version."
const INTRO_VISITE := "Le pavillon condamné. Une visite à part de la campagne, avec toutes ses énigmes. Ta partie est gardée à part."
const REPRISE_VISITE := "La visite du pavillon reprend là où tu l'avais laissée."
const TITRE_VISITE := "Visite terminée"
const TEXTE_VISITE := "Le sas de sortie s'est refermé derrière toi. Le pavillon continue sans toi, au même programme."


## Visite du centre de contrôle (v72, énigmes en v74).
const INTRO_CONTROLE := "Le centre de contrôle. C'est ici que l'on écrivait la version officielle. Une visite à part, ta partie est gardée."
const REPRISE_CONTROLE := "La visite du centre de contrôle reprend là où tu l'avais laissée."
const CHOIX_CONTROLE := ["tu as gardé les faits avec toi", "tu as transmis les faits", "tu as demandé à voir T-06"]


## Le rapport figé au passage du dernier sas (E72).
static func texte_controle(r: Dictionary) -> String:
	var s := int(r["duree"])
	return "Le dossier est cohérent : cinq personnes à la table, et un compte rendu changé à 17 h. À la fin, %s.\n\nDurée : %d min %02d. Lieux vus : %d sur %d. Documents au carnet : %d sur %d. Aides demandées : %d. Preuves facultatives : %d sur %d. Bêtises : %d sur %d." % [
		CHOIX_CONTROLE[clampi(r["choix"], 0, 2)], s / 60, s % 60, r["lieux"], CentreControle.ZONES.size(), r["notes"], EnigmesControle.NOTES.size(), r["aides"],
		r["preuves"], ExtrasControle.PREUVES.size(), r["betises"], ExtrasControle.BETISES.size()]


## Visite du chapitre 10 (v77, énigmes en v78, ambiance en v79).
const INTRO_PERIMETRE := "Dehors. Le jour se lève, et quelqu'un est passé ici avant toi. Une visite à part, ta partie est gardée."
const REPRISE_PERIMETRE := "La visite reprend dehors, là où tu l'avais laissée."


## Le rapport figé à l'abribus.
static func texte_perimetre(r: Dictionary) -> String:
	var s := int(r["duree"])
	return "Sous le banc, une paire de bottes, pointure 41, et la lanterne n° 4, encore tiède. Dans une des bottes, un papier : « Merci de les rapporter. Moi, je ne peux pas. »\n\nDurée : %d min %02d. Lieux vus : %d sur %d. Documents au carnet : %d sur %d. Aides demandées : %d. Preuves facultatives : %d sur %d. Bêtises : %d sur %d." % [
		s / 60, s % 60, r["lieux"], Perimetre.ZONES.size(), r["notes"], EnigmesPerimetre.NOTES.size(), r["aides"],
		r["preuves"], ExtrasPerimetre.PREUVES.size(), r["betises"], ExtrasPerimetre.BETISES.size()]


## Écran de fin de la visite du pavillon : le rapport figé au passage du sas (v70).
static func entrees_visite(rapport: Dictionary) -> Array:
	return [{"type": "titre", "texte": RapportPavillon.TITRE}, {"type": "texte", "texte": RapportPavillon.texte(rapport)}]


const SUITE_7 := "La suite t'attend derrière le sas : le chapitre 8, le pavillon condamné."
const ANNONCE_ARCHIVES := "Haut-parleur : « Accès autorisé. Dossier du patient 17… en cours de recherche. »"
const IMPRIMANTE := "[Derrière la grille, une imprimante se met en route]"
## La sirène part d'abord, la voix un instant après.
const DEBUT_VOIX := 0.6
const DUREE_FONDU := 2.5
enum {ATTENTE, ALERTE, VERROUILLAGE, RAPPORT}

var chambre: Chambre
var interface: Node
## Bloque ou libère le joueur (principal._bloquer).
var bloquer: Callable
var haut_parleur: AudioStreamPlayer3D
var joueur: Node
var etape := ATTENTE
var temps := 0.0
## Moment où les issues se verrouillent : juste après la fin de l'annonce.
var instant_verrou := 8.0
var _voix_lancee := false


func _init(c: Chambre = null, i: Node = null, b := Callable(), hp: AudioStreamPlayer3D = null, j: Node = null) -> void:
	chambre = c
	interface = i
	bloquer = b
	haut_parleur = hp
	joueur = j
	name = "Fin"


## Le joueur a passé le seuil : l'alerte commence (une seule fois).
func lancer() -> void:
	if etape != ATTENTE:
		return
	etape = ALERTE
	temps = 0.0
	_voix_lancee = false
	# Le verrou tombe sur les derniers grésillements de l'annonce.
	var flux := Sons.flux("voix_alerte")
	instant_verrou = DEBUT_VOIX + maxf(3.0, (flux.get_length() if flux != null else 9.0) - 0.8)
	if chambre != null:
		chambre.alerte_couloir(true)


## Partie déjà terminée (reprise d'une sauvegarde) : on passe directement au rapport.
func terminer() -> void:
	etape = RAPPORT
	if chambre != null:
		chambre.verrouiller_issue(false)


## Vrai dès que la fin a arrêté le joueur : plus rien ne doit le libérer.
func joueur_arrete() -> bool:
	return etape >= VERROUILLAGE


## La scène ne s'arrête pas quand le carnet est ouvert : la voix et la sirène continuent aussi.
func _process(delta: float) -> void:
	avancer(delta)


func avancer(delta: float) -> void:
	if etape == ATTENTE or etape == RAPPORT:
		return
	temps += delta
	if etape == ALERTE:
		if not _voix_lancee and temps >= DEBUT_VOIX:
			_voix_lancee = true
			_annoncer()
		if temps >= instant_verrou:
			_verrouiller()
	elif temps >= instant_verrou + DUREE_FONDU + 0.3:
		etape = RAPPORT
		if chambre != null:
			chambre.alerte_couloir(false)
		rapport.emit()


func _annoncer() -> void:
	var flux := Sons.flux("voix_alerte")
	if haut_parleur != null and haut_parleur.is_inside_tree():
		Sons.jouer("sfx_gresillement", haut_parleur.global_position, -10.0)
		if flux != null:
			haut_parleur.stream = flux
			haut_parleur.play()
	Jeu.afficher_sous_titre(ANNONCE, instant_verrou - DEBUT_VOIX)
	# La sirène passe derrière la voix, pour qu'on comprenne l'annonce.
	if chambre != null:
		chambre.regler_alarme(Chambre.VOLUME_ALARME_VOIX, 0.5)


func _verrouiller() -> void:
	etape = VERROUILLAGE
	if chambre != null:
		chambre.verrouiller_issue(true)
	Jeu.afficher_sous_titre(VERROU, DUREE_FONDU)
	_vibrer(0.8, 0.3)
	if bloquer.is_valid():
		bloquer.call(true)
	# Un carnet ou une lecture encore ouverts se ferment (v20) : rien ne cache la fin.
	if interface != null and interface.has_method("fermer_menu") and interface.has_method("fermer_lecture"):
		if interface.lecture_ouverte():
			interface.fermer_lecture()
		if interface.menu_ouvert():
			interface.fermer_menu()
	if interface != null and interface.has_method("fondre"):
		interface.fondre(0.0, 1.0, DUREE_FONDU)


func _vibrer(force: float, duree: float) -> void:
	if joueur is JoueurVR:
		for m in [(joueur as JoueurVR).main_g, (joueur as JoueurVR).main_d]:
			if m != null:
				(m as MainVR).vibrer(force, duree)
	else:
		Manette.vibrer(force, duree)


## Sous le texte de l'écran de fin : le rapport de sortie (titre et lignes), puis l'annonce de la suite.
## « espace » : en VR, un peu d'air avant ce paragraphe pour le détacher du rapport.
static func entrees_rapport() -> Array:
	return [
		{"type": "titre", "texte": Jeu.titre_bilan()},
		{"type": "texte", "texte": "\n".join(Jeu.lignes_bilan())},
		{"type": "texte", "texte": [SUITE, SUITE_2, SUITE_3, SUITE_4, SUITE_5, SUITE_6, SUITE_7, SUITE_8, SUITE_9, SUITE_10][clampi(Jeu.chapitre, 1, Jeu.CHAPITRES) - 1], "espace": true},
	]
