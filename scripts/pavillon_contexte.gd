class_name ContextePavillon
extends RefCounted
## Chapitre 8 : ce que le joueur a choisi à la fin de l'acte I, vu d'ici (v70).
##
## Le contexte est fourni au pavillon avant sa construction. Il ne change que des phrases : la façon
## dont T-06 s'adresse au joueur et une ligne du rapport. Les énigmes, les réponses, les portes et
## les objets sont les mêmes pour tous.
## La visite n'a pas d'héritage : elle est neutre, et le menu permet d'essayer les deux autres. La
## campagne donnera l'instantané pris à l'entrée de l'acte II (depuis_instantane), jamais le
## chapitre 6 tel qu'il est maintenant, que l'on peut avoir rejoué.

const PRIORITES := ["neutre", "temoin", "copie"]
const NOMS := {"neutre": "sans choix connu", "temoin": "témoin écouté", "copie": "copie gardée"}
## Le mot posé à l'entrée, dans le sas de la cour.
const ENTREE := {
	"neutre": "DOSSIER LOCAL\n\nLes deux versions de la séance sont consultables sur place.\n\nAucune connaissance préalable n'est requise.",
	"temoin": "Vous avez choisi d'écouter quelqu'un.\n\nIci, ce qu'on a vu ne figure pas toujours dans les rapports.\n\nT-06",
	"copie": "Vous avez choisi de garder une trace.\n\nComparez ce qui a été écrit avant et après.\n\nT-06",
}
## Le mot trouvé près de la porte de sortie, une fois la certification refusée.
const SORTIE := {
	"neutre": "DOSSIER LOCAL\n\nLes deux versions restent consultables.\n\nElles ne sont toujours pas d'accord.",
	"temoin": "Vous avez écouté jusqu'au bout.\n\nQuelqu'un l'a vu, et maintenant vous aussi.\n\nT-06",
	"copie": "Ils corrigeront encore.\n\nGardez les deux pages, celle d'avant et celle d'après.\n\nT-06",
}
## Ce qui s'ajoute à la note des affiches (C83) et au message du tableau (E62).
const AFFICHES := {
	"neutre": "",
	"temoin": "\n\nDessous, en plus petit : « Merci d'écouter. »",
	"copie": "\n\nDessous, en plus petit : « Recopiez-le exactement. »",
}
const TABLEAU := {
	"neutre": "",
	"temoin": " Au bord du tableau, T-06 a écrit : « Ce qu'on a vu compte aussi. »",
	"copie": " Au bord du tableau, T-06 a écrit : « Gardez l'avant et l'après. »",
}
## La ligne ajoutée à la main sur le rapport de fin.
const MARGE := {
	"neutre": "Rien n'est écrit dans la marge.",
	"temoin": "Dans la marge, T-06 : « Témoin entendu. »",
	"copie": "Dans la marge, T-06 : « Copie conforme à ce qui s'est passé. »",
}

var priorite := "neutre"


func _init(p := "neutre") -> void:
	priorite = p if PRIORITES.has(p) else "neutre"


## Pour la campagne : l'instantané figé de l'acte II. Tout ce qui n'est pas sûr est neutre.
static func depuis_instantane(d) -> ContextePavillon:
	if d is Dictionary and d.get("source") is String and d["source"] == "chapitre6" and d.get("priorite") is String:
		return ContextePavillon.new(d["priorite"])
	return ContextePavillon.new()


func entree() -> String:
	return ENTREE[priorite]


func sortie() -> String:
	return SORTIE[priorite]


## T-06 écrit à la main, à l'encre bleue ; le dossier local est tapé à la machine.
func encre() -> Color:
	return Color("#22241f") if priorite == "neutre" else Color("#1f3f8f")
