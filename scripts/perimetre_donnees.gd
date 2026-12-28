class_name DonneesPerimetre
extends RefCounted
## Textes du chapitre 10 : notes et aides des énigmes E73 à E80 (v78), preuves facultatives et bêtises
## (v79). Seulement des données, sans aucune dépendance (même principe que controle_donnees.gd).

const NOTES := {
	"N101": ["Le rangement à bottes", "Pointures 38, 40, 41, 43 et 45.\n\nDeux places sont vides : la 41 et la 45.\n\nÉtiquette sur la 45 : « Chez le cordonnier depuis mars. Le cordonnier aussi. »"],
	"N102": ["Les crochets à lanternes", "Cinq crochets, deux vides : le 2 et le 4.\n\nÉtiquette sur le 2 : « En réparation. Éclairait trop de choses. »"],
	"N103": ["La feuille collée sur le wagon", "Le LAIT entre en premier.\n\nPassé 6 h 12 il devient fromage, et le fromage dépend d'un autre service."],
	"N104": ["La feuille du heurtoir", "Le COURRIER passe avant le CHARBON.\n\nDepuis l'incident, on ne demande plus lequel des deux brûle le mieux."],
	"N105": ["L'affiche de la halte", "HEURE DE L'ASILE\n\nDepuis la séance n° 17, l'établissement vit dix-sept minutes en avance sur le village.\n\nMotif : être déjà ailleurs quand on nous cherche."],
	"N106": ["La plaque de l'horloge", "Cette horloge donne l'heure du village.\n\nElle s'est arrêtée au passage du car, par politesse. Le car, lui, n'a pas remarqué."],
	"N107": ["Le pommier sans étiquette", "Pas d'étiquette, pas de clou.\n\nÀ la place, un 5 taillé dans l'écorce. L'entaille est propre : quelqu'un la refait chaque année."],
	"N108": ["La feuille de la guérite", "Le TÉLÉPHONE surveille la sirène : si on la coupe, il appelle.\n\nLe PROJECTEUR surveille la lampe : si elle s'éteint, il cherche quelqu'un."],
	"N109": ["La plaque du projecteur", "Personne ne surveille le PROJECTEUR.\n\nC'est prévu au budget de l'année prochaine."],
	"C101": ["La sortie de 4 h 40", "Quelqu'un est sorti par le quai à 4 h 40, avec les bottes de pointure 41 et la lanterne n° 4. Le registre dit « rentré ».\n\nLes bottes et la lanterne ne sont pas de cet avis."],
	"C102": ["Le mot du dernier bouleau", "« Si vous suivez mes marques, ne les effacez pas.\nLa prochaine personne en aura besoin. »\n\nPas de signature. De la boue, pointure 41."],
	"C103": ["Le panneau noyé", "Au fond de l'étang, un panneau de l'établissement :\n« SORTIE DES TÉMOINS ».\n\nOn ne noie que ce qui indique quelque chose."],
	"C104": ["Ce que dit la halte", "Quand le car passe, il est 6 h 12 au village et 6 h 29 à l'asile.\n\nVoilà pourquoi, ici, tout le monde a toujours raté le car."],
	"C105": ["Le cinquième pommier", "Quatre arbres ont leur nom. Le cinquième a été planté le jour de la séance n° 17, et rayé de la liste le lendemain.\n\nC'est celui qui donne le plus."],
	"C106": ["Sous le banc de l'abribus", "Une paire de bottes, pointure 41, bien rangée. La lanterne n° 4, encore tiède.\n\nDans une des bottes, un papier : « Merci de les rapporter. Moi, je ne peux pas. »"],
}

const AIDES := {
	"E73": [
		"Le registre dit que tout le monde est rentré. Regarde sur le quai ce qui manque vraiment.",
		"Une place vide avec une étiquette a une explication. Il reste une paire de bottes et une lanterne sans explication : 41 et 4.",
		"La ligne de 4 h 40 : bottes 41, lanterne 4.",
	],
	"E74": [
		"Pars du bouleau marqué DÉPART, près de l'entrée. Sa flèche montre le bouleau suivant.",
		"Note le numéro de chaque arbre en suivant les flèches. Une croix rouge veut dire que tu n'es pas sur le bon chemin.",
		"4, 7, 2, 5, 1, 6.",
	],
	"E75": [
		"Chaque vanne change le niveau de la même façon à chaque fois. Ouvre-les une par une et regarde l'échelle.",
		"Le trait rouge est à 40. Il faut trois vannes ouvertes, et l'une d'elles ajoute de l'eau.",
		"Ouvre MOULIN, VERGER et SOURCE. Ferme les deux autres.",
	],
	"E76": [
		"Trois règles donnent l'ordre d'arrivée : une ici, une sur le wagon rouge, une sur le heurtoir au bout de la voie.",
		"Lait, courrier, charbon, vide. Mets d'abord de côté ce qui gêne, et ne pose jamais un wagon devant celui dont tu auras besoin avant lui.",
		"Vide au garage 1, courrier au garage 2, charbon au garage 1, puis lait, courrier, charbon et vide à la halte.",
	],
	"E77": [
		"L'horloge du quai donne l'heure du village. L'affiche, près de la porte de la halte, parle de celle de l'asile.",
		"Le car passe à 6 h 12 au village. L'asile a dix-sept minutes d'avance.",
		"6 h 12 plus 17 minutes : règle le cadran sur 6 h 29.",
	],
	"E78": [
		"Chaque étiquette décrit ce qu'il y a autour de son arbre. Un des cinq arbres n'en aura pas.",
		"Cherche les ruches, l'échelle, le portillon de la halte et ce bureau. Prends l'arbre le plus proche de chacun.",
		"Reinette près des ruches, Calville près de l'échelle, Boskoop près du portillon de la halte, Court-pendu près du bureau. L'arbre marqué 5 reste sans étiquette.",
	],
	"E79": [
		"Tourne la longue-vue et regarde dans l'oculaire. Chaque phrase décrit une chose que l'on peut voir d'ici.",
		"Ce qui surveille a un feu rouge. Ce qui dort est une maison au fond de la vallée. Ce qui attend est au bord de la route.",
		"Le pylône est à l'OUEST, le village à 150°, l'abribus à l'EST. Vise, puis appuie sur la phrase.",
	],
	"E80": [
		"Chaque appareil est surveillé par un autre. On ne peut couper que celui que personne ne surveille plus. Il y a aussi une feuille sur la guérite et une plaque sur le projecteur.",
		"Commence par celui que personne ne surveille. Le moteur se lance en dernier.",
		"Projecteur, lampe, téléphone, sirène, moteur.",
	],
	"E81": [
		"La barrière est levée, il n'y a plus rien à résoudre.",
		"L'abribus est juste en face, de l'autre côté de la route.",
		"Traverse la route et entre tout entier sous l'abribus.",
	],
}

## Preuves facultatives et bêtises (v79).
const PREUVES := {
	"P101": ["Carte corrigée du domaine", "CARTE DE LA COMMUNE, ÉDITION CORRIGÉE\n\nÀ la place de l'asile : « forêt ».\n\nEn bas, au crayon :\n« Erreur signalée dix-sept fois à l'imprimeur. Il répond qu'il a dessiné ce qu'on lui a demandé de voir. »"],
	"P102": ["Boîte à biscuits sur la souche", "Sur le couvercle : « Pour la personne suivante. »\n\nDedans, quatre biscuits, une place vide, et un papier :\n« J'en ai pris un. Les autres sont comptés, mais par moi. »"],
	"P103": ["Compte des billets de la ligne 17", "LIGNE 17, LE SOIR DE LA SÉANCE\n\nBillets vendus : cinq.\nBillets compostés : quatre.\nÉcart : normal.\n\nDessous, une autre écriture :\n« Le cinquième est encore valable. Il n'y a pas de date dessus. »"],
	"P104": ["Cahier d'observation du belvédère", "4 h 39 : rien.\n4 h 40 : quelqu'un, une lanterne, vers le bois.\n4 h 41 : rien, sur ordre.\n\nLes pages suivantes disent toutes « rien », d'une écriture de plus en plus appliquée."],
}
const BETISES := {
	"caillou": "A jeté trois cailloux dans l'étang. L'étang en a rendu un.",
	"guichet": "A sonné trois fois à un guichet fermé, ouvert, puis complet.",
	"ruche": "A frappé à une ruche, par politesse. Les abeilles ont apprécié, de loin.",
	"interphone": "A sonné à une guérite vide, qui a nié.",
}

## Le courrier de T-06, dans la boîte du quai (v80). Il dépend du choix d'E71, dans la campagne
## seulement : [la lettre, le mot dans la marge du rapport].
const ID_COURRIER := "C107"
const TITRE_COURRIER := "Le courrier de la sortie"
const COURRIER := {
	"garder": ["Une chemise cartonnée, vide, marquée 17.\n\n« Pour ranger votre copie. Dehors, il y a du vent, et les faits s'envolent plus vite que les versions officielles.\n\nT-06 »", "Dans la marge : « Un dossier manque. L'asile n'a pas osé demander lequel. T-06 »"],
	"transmettre": ["Un télégramme, reçu au village : « BIEN REÇU. CINQ. »\n\n« Ils recomptent depuis cette nuit. Ils tombent juste à chaque fois, et ça les inquiète.\n\nT-06 »", "Dans la marge : « Au village, on recompte. Toujours cinq. T-06 »"],
	"voir": ["Un carton d'invitation. Lieu : « plus loin ». Heure : « à l'heure ».\n\n« Vous êtes sur le bon chemin. C'est le seul qui sorte. J'ai prévu deux chaises.\n\nT-06 »", "Dans la marge : « Rendez-vous maintenu. Les deux chaises aussi. T-06 »"],
}
