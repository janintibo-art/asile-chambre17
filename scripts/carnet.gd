class_name Carnet
extends RefCounted
## Page Carnet du menu (v64, audit de la v61, A10) : le lieu où l'on se trouve et ce qui est déjà
## fait. Tout se lit dans les drapeaux de la partie : rien de nouveau n'est sauvegardé, et rien
## n'annonce la suite (les aides graduées de l'onglet Aides s'en chargent, après leur délai).

## Au plus tant de lignes « Déjà fait » : la page doit rester courte dans le casque.
const FAITS_MONTRES := 4

## Noms des lieux, par chapitre (clés de ZONES de chaque niveau).
const LIEUX := {
	1: {"chambre": "la chambre 17", "couloir": "le couloir, devant la chambre 17"},
	2: {"couloir_rouge": "le couloir de secours", "couloir": "le couloir de l'aile B", "poste": "le poste des infirmiers",
		"chambre_16": "la chambre 16", "local_technique": "le local technique", "sanitaires": "les sanitaires",
		"chambre_18": "la chambre 18", "archives": "le seuil des archives"},
	3: {"sas": "le sas des archives", "couloir": "le couloir des archives", "reception": "la réception",
		"dossiers": "la salle des dossiers", "administration": "l'administration", "audio": "la salle audio",
		"consultation": "la salle de consultation", "vestibule": "le vestibule du niveau -1"},
	4: {"entree": "l'entrée du sous-sol", "couloir_sur": "le couloir du secteur technique",
		"couloir_confinement": "le couloir du confinement", "sas_labo": "le sas du laboratoire",
		"maintenance": "la maintenance", "chaufferie": "la chaufferie", "confinement": "le contrôle du confinement",
		"reserve": "la réserve", "pompes": "la salle des pompes", "monte_charge": "le monte-charge"},
	5: {"sas_entree": "le sas d'entrée du laboratoire", "couloir": "le couloir du laboratoire", "accueil": "l'accueil des transferts",
		"reference": "la salle de référence", "originaux": "la salle des originaux", "preparation": "la préparation",
		"essai": "la chambre d'essai", "noyau": "le noyau", "sas_sortie": "le sas de sortie"},
	6: {"sas_labo": "le sas du laboratoire", "galerie": "la galerie", "poste": "le poste de sécurité",
		"orientation": "l'orientation", "controle": "le contrôle", "vestiaire": "le vestiaire", "liaison": "la liaison",
		"atelier": "l'atelier de projection", "hall": "le hall de réintégration", "sas_cour": "le sas de la cour"},
	7: {"sas_labo": "le sas de service", "porche": "le porche", "allee_arrivee": "l'allée d'arrivée", "parvis": "le parvis",
		"allee_nord": "l'allée nord", "serre": "la serre", "kiosque": "le kiosque de secours", "allee_sud": "l'allée sud",
		"maintenance": "la maintenance", "relais": "le relais de données", "jardin": "le jardin de surveillance",
		"approche_pavillon": "l'approche du pavillon", "sas_pavillon": "le sas du pavillon"},
	8: {"sas_cour": "le sas de la cour", "reception": "la réception", "activites": "la salle d'activités",
		"souvenirs": "la salle des souvenirs", "atelier": "l'atelier des affiches", "observation": "la salle d'observation",
		"salon": "le salon collectif", "bureau": "le bureau de validation", "sas_sortie": "le sas de sortie"},
	9: {"sas_pavillon": "le sas du pavillon", "postes": "la salle des postes", "relais": "la salle des relais",
		"cabines": "les cabines de voix", "repos": "la salle de repos", "traces": "la salle des traces",
		"incidents": "la salle des incidents", "decision": "l'atelier de décision",
		"liaison": "la liaison", "sas_sortie": "le dernier sas"},
	10: Perimetre.NOMS,
}

## Étapes faites, par chapitre, dans l'ordre de l'histoire : [drapeau, phrase].
const FAITS := {
	1: [["cle", "Clé trouvée sous le matelas."], ["tiroir_ouvert", "Tiroir de la table de nuit ouvert."],
		["uv_alimentee", "Lampe UV remise en marche."], ["miroir_lu", "Message lu sur le miroir."],
		["tableau_retire", "Tableau décroché."], ["note_assemblee", "Ordre de service reconstitué."],
		["digicode_alimente", "Digicode réparé."], ["porte_deverrouillee", "Porte de la chambre déverrouillée."]],
	2: [["aile_porte_laterale", "Porte latérale franchie."], ["casier_ouvert", "Casier 2 du poste ouvert."],
		["fiche_lue", "Fiche des sanitaires lue."], ["boite_ouverte", "Boîte de maintenance ouverte."],
		["local_ouvert", "Local technique ouvert."], ["courant", "Courant rétabli."],
		["liaison", "Standard relié aux archives."], ["grille_ouverte", "Grille des archives ouverte."]],
	3: [["a3_ticket", "Ticket de recherche récupéré."], ["a3_catalogue", "Dossiers localisés au catalogue."],
		["a3_comparaison", "Trois dossiers comparés."], ["a3_bande_lue", "Bande de contrôle écoutée."],
		["a3_consultation", "Référence consultée."], ["a3_trace", "Trace de consultation éditée."],
		["a3_armoire", "Armoire de l'administration ouverte."], ["a3_porte", "Porte du niveau -1 ouverte."]],
	4: [["s4_maintenance", "Maintenance ouverte."], ["s4_courant", "Secteur remis sous tension."],
		["s4_confinement", "Accès au confinement autorisé."], ["s4_d41_resolu", "Présence D-41 écartée."],
		["s4_a41", "Autorisation L-04 trouvée."], ["s4_g41_resolu", "Gardien G-41 écarté."],
		["s4_sas", "Sas du laboratoire ouvert."]],
	5: [["s5_transfert", "Transfert consulté à l'accueil."], ["s5_reference", "Salle de référence ouverte."],
		["s5_sync", "Références synchronisées."], ["s5_b51_imprime", "Séquence traduite."],
		["s5_essai", "Chambre d'essai ouverte."], ["s5_r51_resolu", "Trace R-51 stabilisée."],
		["s5_originaux", "Salle des originaux ouverte."], ["s5_lecture", "Dossier original lu."],
		["s5_noyau", "Noyau ouvert."], ["s5_p51_s2", "Conservateur P-51 arrêté."],
		["s5_l51_valide", "Sortie du laboratoire ouverte."]],
	6: [["s6_transfert", "Sortie demandée au poste."], ["s6_hall", "Hall ouvert."],
		["s6_photo", "Photographie relevée."], ["s6_boucle", "Boucle du vitrage relevée."],
		["s6_contradiction", "Simulation reconnue."], ["s6_controle", "Contrôle ouvert."],
		["s6_derivation", "Vraie sortie retrouvée."], ["s6_g61_resolu", "Veilleur G-61 renvoyé à quai."],
		["s6_contact", "Contact établi avec T-06."], ["s6_choix", "Priorité choisie."],
		["s6_l61_valide", "Sas de la cour ouvert."]],
	7: [["s7_sortie", "Porte de la cour ouverte."], ["s7_plan", "Plan de la cour lu."],
		["s7_signal", "Signal de secours émis au kiosque."], ["s7_copie", "Copie enregistrée au relais."],
		["s7_courant", "Coffret du parvis en marche."], ["s7_d71_resolu", "La Souche D-71 apaisée."],
		["s7_g71_resolu", "L'Entretien G-71 renvoyé."], ["s7_b71_valide", "Sas du pavillon ouvert."]],
	8: [["s8_e57", "Programme du jour remis à l'heure."], ["s8_e58", "Table de la séance reconstituée."],
		["s8_e59", "Ligne changée retrouvée dans l'album."], ["s8_e60", "Message des affiches composé."],
		["s8_e61", "Projection remise dans l'ordre."], ["s8_e62", "Conclusions reliées au tableau."],
		["s8_e63", "Certification refusée, sas de sortie ouvert."]],
	9: [["s9_e65", "Planning des postes complété."], ["s9_e66", "Lignes des relais rebranchées."],
		["s9_e67", "Conversation coupée recollée."], ["s9_e68", "Différence trouvée entre le négatif et le tirage."],
		["s9_e69", "Six documents triés : vu, noté ou corrigé."], ["s9_e70", "Conclusion soutenue par les preuves."],
		["s9_e71", "Choix confirmé, dernier sas ouvert."]],
	10: [["s10_e73", "Sortie de 4 h 40 retrouvée dans le registre."], ["s10_e74", "Balises du bois suivies jusqu'au bout."],
		["s10_e75", "Eau de l'étang baissée, panneau noyé retrouvé."], ["s10_e76", "Wagons rangés à la halte."],
		["s10_e77", "Heure de l'asile comprise."], ["s10_e78", "Pommiers étiquetés, sauf le cinquième."],
		["s10_e79", "Trois repères trouvés à la longue-vue."], ["s10_e80", "Dernière barrière levée, sans alerte."]],
}


## Le lieu du joueur (« la salle audio »), ou "" hors d'un lieu connu.
static func lieu() -> String:
	var arbre := Engine.get_main_loop() as SceneTree
	var cam := arbre.root.get_camera_3d() if arbre != null else null
	if cam == null or not cam.is_inside_tree():
		return ""
	return nom_lieu(Jeu.chapitre, cam.global_position)


static func nom_lieu(chapitre: int, p: Vector3) -> String:
	var cle := ""
	match chapitre:
		1:
			cle = "couloir" if p.z > 4.85 else "chambre"
		2:
			cle = Aile.nom_zone(p)
		3:
			cle = Archives.nom_zone(p)
		4:
			cle = SousSol.nom_zone(p)
		5:
			cle = Laboratoire.nom_zone(p)
		6:
			cle = SortieService.nom_zone(p)
		7:
			cle = CourSilence.nom_zone(p)
		8:
			cle = Pavillon.nom_zone(p)
		9:
			cle = CentreControle.nom_zone(p)
		10:
			cle = Perimetre.nom_zone(p)
	return str((LIEUX.get(chapitre, {}) as Dictionary).get(cle, ""))


## Les étapes faites dans le chapitre en cours, dans l'ordre de l'histoire.
static func faits() -> Array:
	var r := []
	for f in FAITS.get(Jeu.chapitre, []):
		if Jeu.a(f[0]):
			r.append(f[1])
	return r
