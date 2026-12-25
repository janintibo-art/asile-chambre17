class_name DonneesPavillon
extends RefCounted
## Chapitre 8 : les textes du pavillon (v71, audit de la v67, B10). Rien que des tables, sans aucune
## dépendance : le registre des chapitres (Jeu) les lit comme le décor.

const NOTES := {
	"N81": ["Programme du jour", "9 h : la chanson (rond bleu).\n11 h : le jardin (carré vert).\n15 h : le jeu (triangle ocre).\n\nHier : même programme.\nDemain : même programme."],
	"N82": ["Photo de la séance", "La table vue d'en haut. La tasse est à la place 3. Les trois autres objets sont flous."],
	"N83": ["Feuille de la séance", "On compte les places dans l'ordre 1, 2, 3, 4, puis de nouveau 1.\n\nLa pelote est juste avant la tasse.\nLa radio est juste après la tasse."],
	"N84": ["L'album : page d'origine", ""],
	"N85": ["L'album : version officielle", ""],
	"N86": ["Affiche n° 1", ""], "N87": ["Affiche n° 2", ""], "N88": ["Affiche n° 3", ""], "N89": ["Affiche n° 4", ""],
	"N90": ["Transcription : le goûter", ""], "N91": ["Transcription : le rangement", ""],
	"N92": ["Mot laissé à l'entrée", ""], "N93": ["Mot laissé près de la sortie", ""],
	"C81": ["Conclusion de l'aile nord", "Ils étaient cinq autour de la table. La version officielle n'en garde que quatre."],
	"C82": ["Conclusion de l'aile sud", "Les deux scènes sont un seul après-midi. Entre les cinq qui s'assoient et les quatre qui applaudissent, on a emporté une chaise."],
	"C83": ["Le message des affiches", "Un mot repassé à la main sur chaque affiche : PERSONNE N'EST JAMAIS PARTI. L'encre est celle de T-06."],
}

## Trois niveaux : où regarder, comment faire, la réponse.
const AIDES := {
	"E57": ["Le programme est affiché au mur, près de la porte des activités.", "Chaque heure du programme a une forme et un mot. Mets la même plaque sous la même heure.", "9 h la chanson, 11 h le jardin, 15 h le jeu, puis VALIDER."],
	"E58": ["Il y a une photo au mur et une feuille sur le pupitre. Il faut les deux.", "La photo donne la place de la tasse. La feuille dit ce qui vient juste avant et juste après elle.", "Place 1 le livre, 2 la pelote, 3 la tasse, 4 la radio, puis VALIDER au pupitre."],
	"E59": ["Compare les deux pages ligne par ligne.", "Oublie la façon d'écrire. Cherche la ligne qui ne raconte plus la même chose.", "Marque la quatrième ligne, le nombre de présents, puis CONFIRMER."],
	"E60": ["Quatre affiches sont aux murs de l'atelier. Chacune a un numéro.", "Sur chaque affiche, un mot est repassé à la main. Place les mots dans l'ordre des numéros.", "PERSONNE, N'EST, JAMAIS, PARTI, puis IMPRIMER."],
	"E61": ["Regarde les deux scènes jusqu'au bout.", "Une horloge est visible sur chaque image. Mélange les deux scènes pour suivre les heures.", "Cinq personnes s'assoient, on emporte une chaise, quatre personnes applaudissent, on photographie la table, puis VALIDER."],
	"E62": ["Les cartes viennent des deux ailes. Relis tes conclusions dans le carnet.", "La page d'origine a été vue, la version officielle a été recopiée. L'heure explique le changement.", "En haut : la page d'origine, puis la version officielle. En bas : la projection, puis le message des affiches."],
	"E63": ["Lis ce que le système affirme. Une de tes preuves dit le contraire.", "Le nombre de présents, l'interruption, les départs : chaque phrase a sa preuve.", "Dans l'ordre : la page d'origine, la projection, le message des affiches. CONFIRMER à chaque fois."],
	"E64": ["La certification est refusée, donc tout va bien.", "La porte du bureau s'est ouverte sur le sas de sortie.", "Entre tout entier dans le sas de sortie, au bout du bureau."],
}

## Facultatif : quatre preuves et quatre bêtises (v69).
const PREUVES := {
	"P81": ["Registre du programme", "Hier : 9 h la chanson, 11 h le jardin, 15 h le jeu.\nAujourd'hui : 9 h la chanson, 11 h le jardin, 15 h le jeu.\n\nEn bas de page, à la main :\n« Demande de changement : une promenade. Modification refusée. Motif : ce n'était pas au programme. »"],
	"P82": ["Étiquette de chaise", "CHAISE N° 5\nAttribuée à : (le nom est couvert de blanc)\n\nDessous, une autre écriture :\n« Réattribuée. Nouveau numéro : 0. Ne plus compter. »"],
	"P83": ["Copie annotée", "« Correction administrative n° 17. La ligne des présents a été mise à jour. »\n\nLa date est là, la signature aussi. À la ligne « justification », quelqu'un a écrit :\n« Sans objet. »"],
	"P84": ["Protestation", "Transcription, dossier classé sans suite :\n\n« Votre rapport ne dit pas ce que j'ai vu. J'étais derrière la vitre. Je demande que ma phrase soit gardée telle quelle. »\n\nRéponse du service : « Phrase gardée. Dans un tiroir. »"],
}
const BETISES := {
	"felicitations": "A été félicité d'avoir attendu son tour, seul.",
	"table": "A perdu au jeu de mémoire contre une table.",
	"tampon": "A fait avouer un tampon.",
	"plante": "A consulté le dossier médical d'une plante.",
}
