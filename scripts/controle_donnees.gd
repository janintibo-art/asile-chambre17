class_name DonneesControle
extends RefCounted
## Textes du chapitre 9 (v74) : notes et aides des énigmes E65 à E72. Seulement des données, sans
## aucune dépendance (même principe que pavillon_donnees.gd).

const NOTES := {
	"N94": ["Plaque sous les horloges", "Losange rouge : VOIX.\n\nTout ce que disent les haut-parleurs part d'ici. Merci de ne pas demander l'heure à la voix, elle répondrait."],
	"N95": ["Plaque au-dessus du casier", "Carré vert : COPIE.\n\nOn recopie ici ce qui s'est passé. Prière d'attendre que ce soit fini avant de l'améliorer."],
	"N96": ["Plaque près de la porte des relais", "Triangle ocre : FILS.\n\nQui tient les fils tient la porte. Refermer derrière soi."],
	"N97": ["Plaque sur l'armoire à relais", "Règle n° 1. Un relais ne change jamais la couleur d'une ligne.\n\nBleu entre, bleu sort. Ocre entre, ocre sort."],
	"N98": ["Règle affichée près de la porte", "Règle n° 2. Un relais retourne toujours la forme d'une ligne.\n\nUn rond entre, un carré sort. Un carré entre, un rond sort."],
	"N99": ["Transcription des cinq bandes", ""],
	"C91": ["Le négatif 17-A", "Le négatif montre cinq personnes à la table. Sur le tirage 17-B, une plante verte occupe la place de l'une d'elles.\n\nLe tirage a été refait. La plante, elle, n'a jamais été interrogée."],
	"C92": ["Six documents sur la table de tri", ""],
	"C93": ["La conclusion que les faits soutiennent", "Le compte rendu de la séance n° 17 a été changé après coup.\n\nLe négatif montre cinq personnes. La bande dit qu'on emporte une chaise à 15 h 20. Le tampon du registre dit 17 h."],
	"C94": ["Le mot du dernier sas", ""],
}

const AIDES := {
	"E65": [
		"Il manque deux informations : où est chaque poste, et qui y travaillait. Elles ne sont pas au même endroit.",
		"Le grand plan au mur donne la place de chaque numéro. Trois plaques dans la salle, à ces mêmes places, montrent une forme.",
		"Poste 1 : triangle. Poste 2 : losange. Poste 3 : carré. Poste 4 : rond.",
	],
	"E66": [
		"Une ligne ne va pas dans la prise qui lui ressemble. Deux règles sont affichées dans la salle.",
		"La couleur reste la même, la forme change : un rond va dans un carré, un carré va dans un rond.",
		"Annonces vers haut-parleurs. Téléphones vers réception. Séance n° 17 vers cabine 2. Portes vers serrures.",
	],
	"E67": [
		"Chaque bande a été coupée : la fin de l'une va avec le début d'une autre.",
		"Regarde les formes aux deux bouts. La bande qui commence par DÉBUT est la première, puis la forme de droite retrouve la même à gauche.",
		"L'ordre est C, E, A, D, B.",
	],
	"E68": [
		"Un négatif se lit parfois à l'envers. Regarde de quel côté est l'horloge.",
		"Retourne le négatif, puis déplace-le jusqu'à ce que les croix des quatre coins se recouvrent. Compare alors chaque place.",
		"Retourne-le, trois pas à gauche et deux pas vers le haut. La différence est à la place D.",
	],
	"E69": [
		"L'heure écrite dans un document n'est pas toujours l'heure où il a été écrit.",
		"Quelqu'un était là : événement. Une machine l'a noté au même moment : enregistrement. Écrit plus tard pour remplacer : correction.",
		"Documents 1 et 5 : événement. Documents 2 et 4 : enregistrement. Documents 3 et 6 : correction.",
	],
	"E70": [
		"Chaque preuve ne parle que d'une seule conclusion. Elle peut la soutenir, ou la contredire.",
		"Le négatif parle du nombre de personnes, la bande parle de 15 h 20, le tampon parle du moment où l'on a écrit.",
		"Négatif, tampon, bande, de gauche à droite. Garde la conclusion du milieu : le compte rendu a été changé.",
	],
	"E71": [
		"Il n'y a pas de mauvaise réponse ici. Les trois choix ouvrent le dernier sas.",
		"Choisis une carte, relis ce qu'elle annonce, puis confirme. Tant que tu n'as pas confirmé, tu peux changer.",
		"Prends celui qui te ressemble. L'histoire s'en souviendra, la porte non.",
	],
	"E72": [
		"Ton choix est confirmé, il n'y a plus rien à résoudre.",
		"La porte de la liaison s'est ouverte sur le dernier sas.",
		"Entre tout entier dans le dernier sas, à l'est de la liaison.",
	],
}

## Preuves facultatives et bêtises (v75).
const PREUVES := {
	"P91": ["Étiquette d'une boîte de bande", "BANDE N° 17, CABINE 2\n\nContenu : effacé.\nMotif : une voix de trop.\n\nÀ la main, dessous :\n« On a effacé les cinq pour être sûrs d'avoir la bonne. »"],
	"P92": ["Étiquette du crochet vide", "CROCHET EN TROP\n\nRendu au service à 15 h 25. Le manteau est à réclamer au magasin.\n\nRéponse du magasin, agrafée derrière :\n« Quel manteau ? Il n'y a jamais eu de crochet. »"],
	"P93": ["Papier pincé sur le séchoir", "Vue 17-A retirée du fil à 17 h 05.\nRemplacée par la vue 17-B, refaite avec du matériel emprunté à la salle de repos.\n\nMerci de rendre le matériel et de l'arroser."],
	"P94": ["Brouillon de la version officielle", "« Ils étaient » : cinq, barré. Quatre, barré. « Au complet », gardé.\n\nDans la marge :\n« Plus court. Plus calme. Et si quelqu'un compte, dites que c'est une question de point de vue. »"],
}
const BETISES := {
	"cafe": "A bu trois cafés, dont un seul contenait du café.",
	"antenne": "A parlé dans un micro qui lui a demandé de se taire, poliment.",
	"employe": "A consulté le palmarès des employés du mois. Une chaise est en tête.",
	"temoin": "A interrogé une plante verte sur son emploi du temps.",
}
