class_name EnigmesCour
extends Node
## Chapitre 7 : les énigmes de la cour du silence (v53), E49 à E56, sans combat.
##
##   E49  OUVRIR au sas (cour.gd) ; le panneau du porche se lit (N71).
##   E50  le plan du parvis (N72) ou la radio posée à côté : la priorité d'origine, figée à l'entrée
##        de l'acte II, donne un indice direct (N72T, N72C) ou un texte neutre (N72N). Les deux
##        branches restent libres.
##   E51  branche nord : la plaque FEUILLE (M71, serre) dans le socle du kiosque, le sélecteur sur
##        T-06, TRANSMETTRE : N74, la cartouche ONDE (A71) sort dans le bac, le raccourci nord
##        s'ouvre. M71 se reprend tant que le signal n'est pas parti ; ensuite elle reste fixée.
##   E52  branche sud : le module SPIRALE (M72, maintenance) au relais, la cote L-04, COPIER : la
##        copie C71 (N76) va au carnet, la cartouche ANNEAU (A72) sort, le raccourci sud s'ouvre.
##   E53  le coffret du parvis : ONDE et ANNEAU dans leurs logements (une cartouche se reprend
##        jusqu'à MARCHE), MARCHE : cartouches fixées, grille du jardin ouverte, reprise au parvis.
##   E54  le jardin : D-71 puis G-71 se signalent (corps dans le jardin ou au refuge, délais, aucun
##        signal sans E53). Depuis le sol vert, sans outil : FEUILLE puis CALMER (D-71) ; STATION,
##        VALIDER, arrivée à quai, CONFIRMER, ou ISOLER puis CONFIRMER (G-71, si le retour est
##        bloqué 10 s, ou tout de suite en Exploration). Modèles provisoires, immobiles hors du
##        retour à quai ; le combat arrive en v54. La première résolution valide gagne.
##   E55  ACCÈS PAVILLON à l'approche imprime B71 (une fois, après E53 et les deux rencontres) ;
##        B71 au lecteur du sas ouvre la porte du pavillon (la carte reste en main).
##   E56  la fin, corps entier dans le sas du pavillon (cour.gd, franchir_seuil).
##
## Chaque validation est atomique ; la reprise remet tout en place sans son, voix ni animation.

const TITRE_N71 := "Périmètre de la cour"
const TITRE_N72 := "Plan de la cour"
## Priorité d'origine → indice du plan (dossier, 02). « neutre » : ancienne partie ou choix non fiable.
const IDS_N72P := {"temoin": "N72T", "copie": "N72C", "neutre": "N72N"}
const TITRES_N72P := {"temoin": "Priorité reçue : témoin", "copie": "Priorité reçue : copie", "neutre": "Priorité non renseignée"}
const TEXTES_N72P := {
	"temoin": "« Signal prioritaire reçu. Kiosque de secours : canal T-06. La copie reste disponible au relais. »",
	"copie": "« Copie prioritaire reçue. Relais de données : cote L-04. Le signal de secours reste disponible au kiosque. »",
	"neutre": "« Aucun ordre de priorité reçu. Les deux circuits sont disponibles. »",
}
const TITRE_N73 := "Consigne du kiosque"
const TEXTE_N73 := "« Plaque optique FEUILLE. Canal du témoin : T-06. TRANSMETTRE pour délivrer ONDE. »"
const TITRE_N74 := "Signal transmis"
const TEXTE_N74 := "« T-06 : Signal reçu. Je suis toujours au pavillon. Continuez ; la copie vous attend au relais. »"
const TEXTE_N74_COPIE_FAITE := "« T-06 : Signal reçu. Je suis toujours au pavillon. Continuez ; la copie est déjà enregistrée. »"
const TITRE_N75 := "Consigne du relais"
const TEXTE_N75 := "« Module SPIRALE. Cote à transférer : L-04. COPIER pour délivrer ANNEAU. »"
## Priorité COPIE : une fiche de transfert de plus au relais (dossier, 01 §5).
const TITRE_N75C := "Fiche de transfert prioritaire"
const TEXTE_N75C := "« Transfert prioritaire demandé par la liaison T-06 : cote L-04, module SPIRALE. »"
const TITRE_N76 := "Copie de registre C71"
const TEXTE_N76 := "« Réseau de sites 02, 04, 11, 17. Copie indépendante, origine non certifiée. La session P-17 figure sur la liste des accès de direction ; ce registre seul ne certifie pas l'identité de son porteur. »"
const TITRE_N77 := "Cour de surveillance"
const TEXTE_N77 := "« Les deux cartouches autorisent le jardin. Sol vert : refuge. D-71 : sélectionner FEUILLE, CALMER. G-71 : STATION puis CONFIRMER ; ISOLER disponible si retour bloqué. »"
const TITRE_V74 := "Signal D-71 (transcription)"
const TEXTE_V74 := "« Anomalie de référence détectée. Refuge accessible. »"
const TITRE_V75 := "Signal G-71 (transcription)"
const TEXTE_V75 := "« Entretien automatique en cours. Zone de sécurité disponible. »"
const TITRE_N78 := "Autorisation pavillon"
const TEXTE_N78 := "« Accès B71. Le pavillon est condamné au public. T-06 vous attend de l'autre côté. »"
## Variantes (dossier, 02) : la seconde branche remercie d'avoir gardé les deux canaux.
const MERCI_COPIE := "T-06 : « Copie reçue. Merci d'avoir gardé les deux canaux. »"
const MERCI_SIGNAL := "T-06 : « Signal reçu. Merci d'avoir gardé les deux canaux. »"
## Priorité TÉMOIN : une courte réponse de plus au kiosque, sans jugement.
const REPONSE_TEMOIN := "T-06 : « Le signal est arrivé en premier, comme convenu. »"

## Listes fermées des sélecteurs (dossier, 03).
const STATIONS := ["T-02", "T-06", "T-11", "T-17"]
const BONNE_STATION := "T-06"
const COTES := ["S-02", "L-04", "R-11", "P-17"]
const BONNE_COTE := "L-04"
## Les quatre objets à loger, le lieu de leur logement, son nom, et l'étape qui les fixe.
const LOGEMENTS := {
	"M71": {"lieu": "kiosque", "nom": "socle FEUILLE", "objet": "la plaque FEUILLE", "verrou": "s7_signal"},
	"M72": {"lieu": "relais", "nom": "logement SPIRALE", "objet": "le module SPIRALE", "verrou": "s7_copie"},
	"A71": {"lieu": "coffret", "nom": "logement ONDE", "objet": "la cartouche ONDE", "verrou": "s7_courant"},
	"A72": {"lieu": "coffret", "nom": "logement ANNEAU", "objet": "la cartouche ANNEAU", "verrou": "s7_courant"},
}
const INSERABLES := ["M71", "M72", "A71", "A72"]
const BRANCHES := ["nord", "sud"]
## Méthodes permises (dossier, 03) ; « combat » : rencontre neutralisée à l'émetteur O71 (v54).
const METHODES := {"d71": ["calmer", "combat"], "g71": ["maintenance", "combat"]}
const ARRETS_G71 := {"maintenance": ["quai", "isole"], "combat": ["neutralise"]}
const NOMS_GARDIENS := {"d71": "D-71", "g71": "G-71"}
## Gardiens du jardin (dossier, 04) : positions, quai, vitesse du retour.
const POSITION_D71 := Vector3(120, 0, 8)
const POSITION_G71 := Vector3(121, 0, 21)
const QUAI_G71 := Vector3(124, 0, 22.5)
const VITESSE_G71 := 0.6
## Le retour est encombré si le corps du joueur est à moins de cette distance du trajet restant.
const DEGAGEMENT_G71 := 0.8
## ISOLER est proposé après 10 s de retour bloqué (tout de suite en Exploration).
const ATTENTE_ISOLER := 10.0
## Signaux : 2 s de présence dans le jardin, G-71 au moins 3 s après D-71, corps à 3 m au moins.
const DELAI_D71 := 2.0
const DELAI_G71 := 3.0
const DISTANCE_SIGNAL := 3.0
## Un gardien occupe ce rayon (téléportation refusée dessus).
const RAYON_GARDIEN := 0.6

var cour: CourSilence
var sockets := {"M71": false, "M72": false, "A71": false, "A72": false}
var selecteurs := {"kiosque": "T-02", "relais": "S-02"}
var ordre_branches: Array = []
var methodes := {}
var arret_g71 := ""
## veille, retour, quai, resolu
var etat_g71 := "veille"
var commande_d71 := ""
var commande_g71 := ""
var isoler_offert := false
var temps_bloque := 0.0
var _t_jardin := 0.0
var _t_g71 := 0.0
var _transaction := false
var resolutions_refusees := 0
var _dernier_refus := -10.0
var _dernier_texte_refus := ""
var _dernier_encombre := -10.0

var boutons: Dictionary = {}
var boutons_logements: Dictionary = {}
var visuels: Dictionary = {}
var retours: Dictionary = {}
var voyants: Dictionary = {}
var etiquettes: Dictionary = {}
var d71: Node3D
var g71: Node3D
var _bandeaux: Dictionary = {}
var _priorite_kiosque: Node3D
var _priorite_relais: Node3D
var fiche_copie: Bouton
## v54 : plateau du pupitre du refuge (la recharge d'O71 s'y pose), volumes provisoires et corps des
## gardiens (le modèle remplace les volumes ; la collision reste).
var plateau_refuge: Transform3D
var _volumes: Dictionary = {}
var _corps: Dictionary = {}
## v54 : trajet de G-71 vers son quai par les points de passage de sa rencontre (recalcul borné).
const RECALCUL_G71 := 0.25
var _cible_retour := Vector3.INF
var _recalcul_dans := 0.0


func _init(c: CourSilence = null) -> void:
	cour = c


func construire() -> void:
	_porche()
	_plan()
	_objets()
	_kiosque()
	_relais()
	_coffret()
	_gardiens()
	_refuge()
	_approche()
	_lecteur()
	_montrer()


# =========================================================================
# Aides de fabrication
# =========================================================================

func _bouton(nom_noeud: String, nom: String, t: Transform3D, taille: Vector3, centre := Vector3.ZERO) -> Bouton:
	var b := Bouton.new()
	b.name = nom_noeud
	b.nom = nom
	b.transform = t
	cour.add_child(b)
	b.forme_boite(taille, centre)
	return b


func _touche(nom_noeud: String, texte: String, t: Transform3D, taille: Vector3, couleur := Color("#cfc8b1"), police := 24) -> Bouton:
	var b := _bouton(nom_noeud, texte.replace("\n", " "), t, taille + Vector3(0.012, 0.012, 0.012))
	Fab.boite(b, taille, Vector3.ZERO, Fab.simple("touche_" + couleur.to_html(false), couleur, 0.5))
	Fab.texte(b, texte, Vector3(0, 0, taille.z / 2 + 0.001), police, 0.0007)
	boutons[nom_noeud] = b
	return b


## Une touche posée sur le plateau d'un pupitre (x le long du plateau, y vers le haut de la pente).
static func sur(plateau: Transform3D, x: float, y: float) -> Transform3D:
	return plateau * Fab.t_pos(Vector3(x, y, 0.012))


## Socle bas (bac) pour ce que délivre un pupitre ; renvoie le dessus. Visible et solide.
func _bac(zone: String, pos: Vector3, etiquette: String) -> Vector3:
	var taille := Vector3(0.42, 0.8, 0.36)
	cour._bloc(zone, taille, pos + Vector3(0, 0.4, 0), Fab.simple("bac_cour", Color("#5c5a50"), 0.8))
	cour._lot(zone).boite(Vector3(0.36, 0.02, 0.3), Fab.t_pos(pos + Vector3(0, 0.81, 0)), Fab.simple("bac_fond", Color("#2f312d"), 0.8))
	var l := Fab.texte(cour, etiquette, pos + Vector3(0, 0.6, 0.181), 26, 0.0008, Vector3.ZERO, Color("#e9e2cf"))
	l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	return pos + Vector3(0, 0.82, 0)


## Panneau ou papier lisible : la note va au carnet, le texte s'affiche (aucune dépendance au son).
func _lisible(nom_noeud: String, invite: String, t: Transform3D, taille: Vector3, id: String, titre: String, texte: String) -> Bouton:
	var b := _bouton(nom_noeud, invite, t, taille)
	b.fn_invite = func(_t): return invite
	b.sur_activer = func(_t): lire(id, titre, texte)
	boutons[nom_noeud] = b
	return b


func lire(id: String, titre: String, texte: String) -> void:
	Jeu.ajouter_note(id, titre, texte)
	Jeu.lire(titre, texte)


func _voyant(parent: Node3D, pos: Vector3, nom: String) -> MeshInstance3D:
	var v := Fab.boite(parent, Vector3(0.026, 0.026, 0.026), pos, EnigmesAile._mat_voyant("eteint"))
	voyants[nom] = v
	return v


func _refus(texte: String, son := "sfx_erreur") -> void:
	if Jeu.temps() - _dernier_refus < 1.5 and texte == _dernier_texte_refus:
		return
	_dernier_refus = Jeu.temps()
	_dernier_texte_refus = texte
	if cour.is_inside_tree():
		Sons.jouer_ui(son, -10.0)
	Jeu.dire(texte, 3.5)


func _rendre(o: Objet, ancre: Transform3D) -> void:
	if o == null:
		return
	o.consomme = false
	o.activer_objet(true)
	o.ancre_secours = ancre
	o.recuperer()


func _poser(o: Objet, t: Transform3D) -> void:
	o.global_transform = t
	o.linear_velocity = Vector3.ZERO
	o.angular_velocity = Vector3.ZERO


## Délivre un objet à sa place d'origine (une seule fois ; jamais s'il a déjà été pris ou déplacé).
func _imprimer(id: String, avec_son: bool) -> void:
	var o: Objet = Jeu.objets.get(id)
	if o == null or o.consomme or Jeu.a(Objet.DRAPEAUX_PRISE.get(id, "")):
		return
	o.activer_objet(true)
	# Un objet déjà ramené à son point de récupération (sauvegarde corrigée) y reste.
	if not o.deplace:
		_poser(o, o.ancre_secours)
	if avec_son:
		Sons.jouer("sfx_imprimante", o.global_position, -6.0)


func _etiquette(nom: String, texte: String) -> void:
	var l: Label3D = cour.etiquettes.get(nom)
	if l != null:
		l.text = texte


static func priorite() -> String:
	var p := Jeu.priorite_origine()
	return p if IDS_N72P.has(p) else "neutre"


func corps_au_refuge() -> bool:
	var c := cour.corps_joueur()
	return c != null and CourSilence.zone_protegee(c.global_position)


# =========================================================================
# E49–E50 : panneau du porche, plan et radio du parvis
# =========================================================================

func _porche() -> void:
	_lisible("PanneauN71", "Lire le panneau de la cour", Fab.t_pos(Vector3(74.5, 1.6, 8.17)), Vector3(1.24, 0.94, 0.06), "N71", TITRE_N71, CourSilence.TEXTE_N71)


func _plan() -> void:
	var pn := Vector3(86.5, 1.4, 12.0)
	var b := _bouton("PlanN72", "Lire le plan de la cour", Fab.t_pos(pn, Vector3(0, -90, 0)) * Fab.t_pos(Vector3(0, 0, 0.05)), Vector3(1.24, 0.94, 0.06))
	b.fn_invite = func(_t): return "Lire le plan de la cour"
	b.sur_activer = func(_t): consulter_plan("plan", true)
	boutons["PlanN72"] = b
	# La radio du parvis, sur son poteau, à côté du plan : même information, en transcription.
	var pr := Vector3(86.5, 0, 13.25)
	cour._bloc("parvis", Vector3(0.08, 1.0, 0.08), pr + Vector3(0, 0.5, 0), Fab.simple("lampadaire", Color("#2f3331"), 0.5, 0.6))
	var r := _bouton("RadioParvis", "Écouter la radio du parvis", Fab.t_pos(pr + Vector3(0, 1.13, 0), Vector3(0, -90, 0)), Vector3(0.36, 0.24, 0.2))
	Fab.boite(r, Vector3(0.32, 0.2, 0.16), Vector3.ZERO, Fab.simple("radio_parvis", Color("#3d3a33"), 0.6))
	Fab.texte(r, "RADIO\nÉCOUTER", Vector3(0, 0, 0.081), 22, 0.0008, Vector3.ZERO, Color("#e9e2cf"))
	r.fn_invite = func(_t): return "Écouter la radio (transcription au carnet)"
	r.sur_activer = func(_t): consulter_plan("radio", true)
	boutons["RadioParvis"] = r


## E50 : le plan et la priorité reçue, une seule fois au carnet ; relire est toujours possible.
func consulter_plan(source: String, avec_son: bool) -> void:
	var p := priorite()
	var premiere := not Jeu.a("s7_plan")
	if not Jeu.a("s7_arrivee") and not cour.diagnostic:
		Jeu.poser("s7_arrivee")
	Jeu.poser("s7_plan")
	Jeu.ajouter_note("N72", TITRE_N72, CourSilence.TEXTE_N72)
	Jeu.ajouter_note(IDS_N72P[p], TITRES_N72P[p], TEXTES_N72P[p])
	if not avec_son:
		return
	if source == "radio":
		Sons.jouer("sfx_gresillement", boutons["RadioParvis"].global_position, -12.0)
		Jeu.afficher_sous_titre("Radio : " + TEXTES_N72P[p], 7.0)
	else:
		Jeu.lire(TITRE_N72, CourSilence.TEXTE_N72 + "\n\n" + TITRES_N72P[p] + " : " + TEXTES_N72P[p])
	if premiere:
		Jeu.sauvegarder()


# =========================================================================
# Objets de la cour
# =========================================================================

func _objets() -> void:
	# M71 sur la table de la serre (x 89), repère FEUILLE.
	var m71 := cour.objet("M71", "Plaque optique FEUILLE", Vector3(0.12, 0.012, 0.12), Fab.simple("plaque_feuille", Color("#6f9a62"), 0.5, 0.3), Vector3(89.6, 0.857, -5.0), Vector3(0, 12, 0), null, true)
	m71.mass = 0.08
	Fab.texte(m71, "M71\nFEUILLE", Vector3(0, 0.007, 0), 24, 0.0006, Vector3(-90, 0, 0), Color("#f2efe4"))
	# M72 sur la petite table de la maintenance, repère SPIRALE.
	cour._bloc("maintenance", Vector3(0.8, 0.8, 0.6), Vector3(88.5, 0.4, 34.0), Fab.simple("table_maintenance", Color("#6e6250"), 0.85))
	var m72 := cour.objet("M72", "Module SPIRALE", Vector3(0.1, 0.05, 0.14), Fab.simple("module_spirale", Color("#9a7f5a"), 0.5, 0.4), Vector3(88.5, 0.826, 34.0), Vector3(0, -15, 0), null, true)
	m72.mass = 0.15
	Fab.texte(m72, "M72\nSPIRALE", Vector3(0, 0.026, 0), 22, 0.0006, Vector3(-90, 0, 0), Color("#f2efe4"))


func _cartouche(id: String, nom: String, texte: String, couleur: Color, pos: Vector3) -> Objet:
	var o := cour.objet(id, nom, Vector3(0.16, 0.05, 0.07), Fab.simple("cartouche_" + id, couleur, 0.5, 0.3), pos, Vector3(0, 90, 0), null, true)
	o.mass = 0.12
	Fab.texte(o, texte, Vector3(0, 0.026, 0), 26, 0.0006, Vector3(-90, 0, 0), Color("#f2efe4"))
	o.activer_objet(false)
	return o


## Un logement (socle, logement de cartouche) : il reçoit l'objet attendu ; un autre objet de la
## cour est refusé et reste en main ; on reprend l'objet tant que l'étape n'est pas validée.
func _logement(id: String, t: Transform3D, symbole: String, couleur: Color) -> void:
	var lg: Dictionary = LOGEMENTS[id]
	var b := _bouton("Logement_" + id, "Logement " + str(lg["nom"]), t, Vector3(0.18, 0.18, 0.08))
	Fab.boite(b, Vector3(0.16, 0.16, 0.012), Vector3.ZERO, Fab.m_noir())
	Fab.texte(b, symbole, Vector3(0, 0.055, 0.008), 22, 0.0007, Vector3.ZERO, Color("#b9b49f"))
	var v := Fab.boite(b, Vector3(0.12, 0.07, 0.03), Vector3(0, -0.01, 0.02), Fab.simple("loge_" + id, couleur, 0.5, 0.3))
	Fab.texte(v, id, Vector3(0, 0, 0.016), 24, 0.0007, Vector3.ZERO, Color("#f2efe4"))
	v.visible = false
	visuels[id] = v
	b.add_to_group("reception")
	b.point_reception = Vector3(0, 0, 0.05)
	b.rayon_reception = 0.12
	b.fn_invite = func(tenu):
		if Jeu.a(lg["verrou"]):
			return "%s (fixé)" % str(lg["nom"]).capitalize()
		if sockets[id]:
			return "Reprendre " + str(lg["objet"])
		if tenu != null and INSERABLES.has(tenu.id_objet):
			return "Placer : " + tenu.nom
		return "%s (vide)" % str(lg["nom"]).capitalize()
	b.condition_recevoir = func(o): return INSERABLES.has(o.id_objet) and not sockets[id] and not Jeu.a(lg["verrou"])
	b.sur_recevoir = func(o): placer(id, o, true)
	b.sur_activer = func(tenu):
		if Jeu.a(lg["verrou"]):
			Jeu.dire("%s est fixé." % str(lg["nom"]).capitalize(), 2.5)
		elif sockets[id]:
			retirer(id)
		elif tenu != null and INSERABLES.has(tenu.id_objet):
			placer(id, tenu, true)
		else:
			Jeu.dire("Le %s attend %s." % [lg["nom"], lg["objet"]], 3.0)
	boutons_logements[id] = b


## Un objet dans un logement : le bon s'y loge ; un autre est refusé et reste en main (C7-26, C7-31,
## C7-38). Rend vrai si l'objet a été logé.
func placer(id: String, o: Objet, avec_son: bool) -> bool:
	var lg: Dictionary = LOGEMENTS[id]
	if o == null or sockets[id] or Jeu.a(lg["verrou"]) or cour.chapitre_fini:
		return false
	if o.id_objet != id:
		_refus("Mauvais logement : le %s attend %s." % [lg["nom"], lg["objet"]])
		return false
	sockets[id] = true
	if not o.consomme:
		o.consommer()
	(visuels[id] as Node3D).visible = true
	_montrer()
	if avec_son:
		Sons.jouer("sfx_fixation", (boutons_logements[id] as Node3D).global_position)
		Jeu.dire("%s se loge." % str(lg["objet"]).capitalize(), 2.5)
		Jeu.demander_sauvegarde()
	return true


## Reprendre l'objet avant la validation : il revient sur le bac du pupitre, jamais en double.
func retirer(id: String) -> bool:
	if not sockets[id] or Jeu.a(LOGEMENTS[id]["verrou"]):
		return false
	sockets[id] = false
	(visuels[id] as Node3D).visible = false
	_rendre(Jeu.objets.get(id), retours[id])
	_montrer()
	Jeu.dire("%s reprise : sur le bac." % str(LOGEMENTS[id]["objet"]).capitalize(), 2.5)
	Jeu.demander_sauvegarde()
	return true


## Sélecteur à crans (liste fermée) : chaque appui passe à la valeur suivante.
func tourner(lieu: String) -> void:
	var liste: Array = STATIONS if lieu == "kiosque" else COTES
	var fixe := Jeu.a("s7_signal") if lieu == "kiosque" else Jeu.a("s7_copie")
	if fixe or cour.chapitre_fini:
		Jeu.dire("Sélecteur bloqué : transfert terminé.", 2.5)
		return
	var i := liste.find(selecteurs[lieu])
	selecteurs[lieu] = liste[(i + 1) % liste.size()]
	if cour.is_inside_tree():
		Sons.jouer("sfx_clic", (boutons["Selecteur_" + lieu] as Node3D).global_position, -4.0)
	_montrer()


func _noter_branche(b: String) -> void:
	if not ordre_branches.has(b) and ordre_branches.size() < 2:
		ordre_branches.append(b)


# =========================================================================
# E51 : le kiosque (signal de secours)
# =========================================================================

func _kiosque() -> void:
	var z := "kiosque"
	var plateau := cour._pupitre(z, Vector3(105.0, 0, -4.2), 0.0, "KIOSQUE DE SECOURS", "kiosque")
	_logement("M71", sur(plateau, -0.28, -0.03), "FEUILLE", Color("#6f9a62"))
	var s := _touche("Selecteur_kiosque", "CANAL\nT-02", sur(plateau, 0.0, -0.03), Vector3(0.16, 0.12, 0.03), Color("#bcd0dc"), 24)
	s.fn_invite = func(_t): return "Canal : %s (tourner)" % selecteurs["kiosque"]
	s.sur_activer = func(_t): tourner("kiosque")
	var tr := _touche("Transmettre", "TRANSMETTRE", sur(plateau, 0.28, -0.03), Vector3(0.18, 0.08, 0.02), Color("#cfe0c8"), 22)
	tr.fn_invite = func(_t): return "TRANSMETTRE le signal de secours"
	tr.sur_activer = func(_t): transmettre(true)
	_voyant(cour, sur(plateau, 0.28, 0.06).origin, "kiosque")
	var haut := _bac(z, Vector3(105.85, 0, -4.2), "BAC")
	retours["M71"] = Fab.t_pos(haut + Vector3(-0.08, 0.012, 0), Vector3(0, 12, 0))
	_cartouche("A71", "Cartouche ONDE", "A71\nONDE", Color("#6f8a9a"), haut + Vector3(0.08, 0.03, 0))
	# Consigne N73 au mur ouest, face au pupitre.
	var t := Fab.t_pos(Vector3(102.12, 1.5, -4.2), Vector3(0, 90, 0))
	cour._lot(z).boite(Vector3(0.7, 0.5, 0.02), t, Fab.m_papier())
	var l := Fab.texte(cour, "CONSIGNE\nPlaque FEUILLE\nCanal du témoin : T-06\nTRANSMETTRE → ONDE", Vector3.ZERO, 30, 0.0009, Vector3.ZERO, Color("#22241f"))
	l.transform = t * Fab.t_pos(Vector3(0, 0, 0.012))
	_lisible("ConsigneN73", "Lire la consigne du kiosque", t * Fab.t_pos(Vector3(0, 0, 0.03)), Vector3(0.72, 0.52, 0.05), "N73", TITRE_N73, TEXTE_N73)
	# Priorité TÉMOIN : un voyant fixe, sans clignotement.
	_priorite_kiosque = Node3D.new()
	_priorite_kiosque.name = "PrioriteKiosque"
	cour.add_child(_priorite_kiosque)
	_priorite_kiosque.global_transform = Fab.t_pos(Vector3(105.0, 1.32, -4.47), Vector3.ZERO)
	Fab.boite(_priorite_kiosque, Vector3(0.56, 0.12, 0.02), Vector3.ZERO, Fab.simple("plaque_priorite", Color("#2f3a33"), 0.7))
	Fab.boite(_priorite_kiosque, Vector3(0.04, 0.32, 0.04), Vector3(0, -0.22, -0.02), Fab.simple("lampadaire", Color("#2f3331"), 0.5, 0.6))
	Fab.boite(_priorite_kiosque, Vector3(0.03, 0.03, 0.02), Vector3(-0.22, 0, 0.012), Fab.emissif("voyant_vert", Color("#4c9565"), 2.4))
	Fab.texte(_priorite_kiosque, "SECOURS PRIORITAIRE", Vector3(0.03, 0, 0.012), 30, 0.0009, Vector3.ZERO, Color("#cfe6c4"))


## TRANSMETTRE (E51) : plan consulté, plaque au socle, canal T-06. Un canal faux est refusé et la
## plaque reste en place (C7-28). Rend vrai si le signal est parti.
func transmettre(avec_son: bool) -> bool:
	if cour.chapitre_fini:
		return false
	if Jeu.a("s7_signal"):
		Jeu.dire("Signal déjà transmis." + (" La cartouche ONDE attend dans le bac." if not Jeu.a("s7_a71") else ""), 3.0)
		return false
	if not Jeu.a("s7_plan"):
		_refus("Ordre de circuit absent : consulte le plan de la cour, sur le parvis.")
		return false
	if not sockets["M71"]:
		_refus("Socle vide : il manque la plaque optique FEUILLE.")
		return false
	if selecteurs["kiosque"] != BONNE_STATION:
		_refus("Canal %s : aucune réponse. La plaque reste en place." % selecteurs["kiosque"])
		return false
	var copie_faite := Jeu.a("s7_copie")
	Jeu.poser("s7_signal")
	_noter_branche("nord")
	Jeu.ajouter_note("N74", TITRE_N74, TEXTE_N74_COPIE_FAITE if copie_faite else TEXTE_N74)
	_imprimer("A71", avec_son)
	cour.ouvrir_porte("raccourci_nord", avec_son)
	_montrer()
	if avec_son:
		Jeu.point_controle = "cour_nord"
		Sons.jouer("sfx_succes", (boutons["Transmettre"] as Node3D).global_position, -8.0)
		var texte := MERCI_SIGNAL if copie_faite else "T-06 : « Signal reçu. Je suis toujours au pavillon. Continuez ; la copie vous attend au relais. »"
		if priorite() == "temoin":
			texte += "\n" + REPONSE_TEMOIN
		Jeu.afficher_sous_titre(texte, 7.0)
		Jeu.dire("Signal transmis. La cartouche ONDE sort dans le bac ; le raccourci nord s'ouvre.", 4.0)
		Jeu.sauvegarder()
	return true


# =========================================================================
# E52 : le relais (copie en attente)
# =========================================================================

func _relais() -> void:
	var z := "relais"
	var plateau := cour._pupitre(z, Vector3(103.5, 0, 35.2), 180.0, "RELAIS DE DONNÉES", "relais")
	_logement("M72", sur(plateau, -0.28, -0.03), "SPIRALE", Color("#9a7f5a"))
	var s := _touche("Selecteur_relais", "COTE\nS-02", sur(plateau, 0.0, -0.03), Vector3(0.16, 0.12, 0.03), Color("#bcd0dc"), 24)
	s.fn_invite = func(_t): return "Cote : %s (tourner)" % selecteurs["relais"]
	s.sur_activer = func(_t): tourner("relais")
	var cp := _touche("Copier", "COPIER", sur(plateau, 0.28, -0.03), Vector3(0.18, 0.08, 0.02), Color("#cfe0c8"), 24)
	cp.fn_invite = func(_t): return "COPIER la référence"
	cp.sur_activer = func(_t): copier(true)
	_voyant(cour, sur(plateau, 0.28, 0.06).origin, "relais")
	var haut := _bac(z, Vector3(102.65, 0, 35.2), "BAC")
	retours["M72"] = Fab.t_pos(haut + Vector3(0.08, 0.026, 0), Vector3(0, -15, 0))
	_cartouche("A72", "Cartouche ANNEAU", "A72\nANNEAU", Color("#9a7f5a").darkened(0.15), haut + Vector3(-0.08, 0.03, 0))
	# Consigne N75 au mur ouest.
	var t := Fab.t_pos(Vector3(99.12, 1.5, 33.5), Vector3(0, 90, 0))
	cour._lot(z).boite(Vector3(0.7, 0.5, 0.02), t, Fab.m_papier())
	var l := Fab.texte(cour, "CONSIGNE\nModule SPIRALE\nCote à transférer : L-04\nCOPIER → ANNEAU", Vector3.ZERO, 30, 0.0009, Vector3.ZERO, Color("#22241f"))
	l.transform = t * Fab.t_pos(Vector3(0, 0, 0.012))
	_lisible("ConsigneN75", "Lire la consigne du relais", t * Fab.t_pos(Vector3(0, 0, 0.03)), Vector3(0.72, 0.52, 0.05), "N75", TITRE_N75, TEXTE_N75)
	# Priorité COPIE : étiquette « copie prioritaire » et une fiche de transfert de plus.
	_priorite_relais = Node3D.new()
	_priorite_relais.name = "PrioriteRelais"
	cour.add_child(_priorite_relais)
	_priorite_relais.global_transform = Fab.t_pos(Vector3(103.5, 1.32, 35.47), Vector3(0, 180, 0))
	Fab.boite(_priorite_relais, Vector3(0.56, 0.12, 0.02), Vector3.ZERO, Fab.simple("plaque_priorite", Color("#2f3a33"), 0.7))
	Fab.boite(_priorite_relais, Vector3(0.04, 0.32, 0.04), Vector3(0, -0.22, -0.02), Fab.simple("lampadaire", Color("#2f3331"), 0.5, 0.6))
	Fab.boite(_priorite_relais, Vector3(0.03, 0.03, 0.02), Vector3(-0.22, 0, 0.012), Fab.emissif("voyant_vert", Color("#4c9565"), 2.4))
	Fab.texte(_priorite_relais, "COPIE PRIORITAIRE", Vector3(0.03, 0, 0.012), 30, 0.0009, Vector3.ZERO, Color("#cfe6c4"))
	fiche_copie = _lisible("FicheTransfert", "Lire la fiche de transfert", Fab.t_pos(Vector3(104.2, 0.79, 36.85), Vector3(0, 170, 0)), Vector3(0.24, 0.04, 0.3), "N75C", TITRE_N75C, TEXTE_N75C)
	Fab.boite(fiche_copie, Vector3(0.21, 0.003, 0.297), Vector3.ZERO, Fab.m_papier())
	Fab.texte(fiche_copie, "TRANSFERT\nPRIORITAIRE\nL-04", Vector3(0, 0.003, 0), 22, 0.0006, Vector3(-90, 0, 0), Color("#22241f"))


## COPIER (E52) : plan consulté, module au logement, cote L-04. Une cote fausse est refusée sans
## rien perdre (C7-33). Rend vrai si la copie est faite.
func copier(avec_son: bool) -> bool:
	if cour.chapitre_fini:
		return false
	if Jeu.a("s7_copie"):
		Jeu.dire("Copie déjà enregistrée." + (" La cartouche ANNEAU attend dans le bac." if not Jeu.a("s7_a72") else ""), 3.0)
		return false
	if not Jeu.a("s7_plan"):
		_refus("Ordre de circuit absent : consulte le plan de la cour, sur le parvis.")
		return false
	if not sockets["M72"]:
		_refus("Logement vide : il manque le module SPIRALE.")
		return false
	if selecteurs["relais"] != BONNE_COTE:
		_refus("Cote %s : référence introuvable. Le module reste en place." % selecteurs["relais"])
		return false
	var signal_fait := Jeu.a("s7_signal")
	Jeu.poser("s7_copie")
	_noter_branche("sud")
	Jeu.ajouter_note("N76", TITRE_N76, TEXTE_N76)
	_imprimer("A72", avec_son)
	cour.ouvrir_porte("raccourci_sud", avec_son)
	_montrer()
	if avec_son:
		Jeu.point_controle = "cour_sud"
		Sons.jouer("sfx_succes", (boutons["Copier"] as Node3D).global_position, -8.0)
		if signal_fait:
			Jeu.afficher_sous_titre(MERCI_COPIE, 6.0)
		Jeu.lire(TITRE_N76, TEXTE_N76)
		Jeu.dire("Copie enregistrée au carnet. La cartouche ANNEAU sort dans le bac ; le raccourci sud s'ouvre.", 4.0)
		Jeu.sauvegarder()
	return true


# =========================================================================
# E53 : le coffret du portail intérieur
# =========================================================================

## Face ouest du coffret (vers le joueur qui vient du parvis) ; X local = vers le sud.
static func face_coffret() -> Transform3D:
	return Fab.t_pos(Vector3(107.9, 0, 12.0), Vector3(0, -90, 0))


func _coffret() -> void:
	var f := face_coffret()
	_logement("A71", f * Fab.t_pos(Vector3(-0.22, 1.0, 0.012)), "ONDE", Color("#6f8a9a"))
	_logement("A72", f * Fab.t_pos(Vector3(0.22, 1.0, 0.012)), "ANNEAU", Color("#9a7f5a").darkened(0.15))
	var m := _touche("Marche", "MARCHE", f * Fab.t_pos(Vector3(0, 0.75, 0.012)), Vector3(0.2, 0.09, 0.02), Color("#e3c99a"), 26)
	m.fn_invite = func(_t): return "MARCHE : mettre le portail intérieur sous tension"
	m.sur_activer = func(_t): marche(true)
	_voyant(cour, (f * Fab.t_pos(Vector3(0, 0.86, 0.01))).origin, "coffret")
	# Tablette sous les logements : une cartouche reprise avant MARCHE y revient.
	cour._bloc("parvis", Vector3(0.22, 0.04, 0.7), Vector3(107.79, 0.45, 12.0), Fab.simple("bac_cour", Color("#5c5a50"), 0.8))
	retours["A71"] = Fab.t_pos(Vector3(107.79, 0.5, 11.82), Vector3(0, 90, 0))
	retours["A72"] = Fab.t_pos(Vector3(107.79, 0.5, 12.18), Vector3(0, 90, 0))
	var l := Fab.texte(cour, "", Vector3.ZERO, 28, 0.0009, Vector3.ZERO, Color("#e9e2cf"))
	l.transform = f * Fab.t_pos(Vector3(0, 1.22, 0.003))
	cour.etiquettes["coffret"] = l


## MARCHE (E53) : les deux cartouches logées (ordre libre). Sinon « cartouche manquante » (C7-39).
func marche(avec_son: bool) -> bool:
	if cour.chapitre_fini:
		return false
	if Jeu.a("s7_courant"):
		Jeu.dire("Portail intérieur sous tension. Le jardin est ouvert.", 2.5)
		return false
	if not (sockets["A71"] and sockets["A72"]):
		_refus("Cartouche manquante : le coffret demande ONDE et ANNEAU.")
		return false
	Jeu.poser("s7_courant")
	Jeu.ajouter_note("N77", TITRE_N77, TEXTE_N77)
	cour.ouvrir_porte("jardin", avec_son)
	_montrer()
	if avec_son:
		Jeu.point_controle = "cour_parvis"
		Sons.jouer("sfx_succes", (boutons["Marche"] as Node3D).global_position, -6.0)
		Jeu.lire(TITRE_N77, TEXTE_N77)
		Jeu.dire("Les deux circuits alimentent le portail intérieur : le jardin s'ouvre.", 4.0)
		Jeu.sauvegarder()
	return true


# =========================================================================
# E54 : les gardiens du jardin (v54 : mobiles, résolus au pupitre ou à l'émetteur O71)
# =========================================================================

func _gardien(nom: String, pos: Vector3, couleur: Color, roues: bool) -> Node3D:
	var n := Node3D.new()
	n.name = nom
	cour.add_child(n)
	var avant := n.get_child_count()
	var coque := Fab.simple("coque_" + nom, couleur, 0.55, 0.15)
	var sombre := Fab.simple("socle_gardien", Color("#3d4140"), 0.5, 0.4)
	if roues:
		Fab.boite(n, Vector3(0.7, 0.5, 0.9), Vector3(0, 0.4, 0), coque)
		for x in [-0.36, 0.36]:
			for zz in [-0.3, 0.3]:
				Fab.cylindre(n, 0.14, 0.08, Vector3(x, 0.14, zz), sombre, Vector3(0, 0, 90), 12)
		Fab.boite(n, Vector3(0.12, 0.7, 0.12), Vector3(0, 1.0, -0.2), sombre)
		Fab.boite(n, Vector3(0.5, 0.18, 0.2), Vector3(0, 1.4, -0.2), coque)
	else:
		Fab.cylindre(n, 0.34, 0.26, Vector3(0, 0.13, 0), sombre, Vector3.ZERO, 16)
		Fab.boite(n, Vector3(0.5, 0.9, 0.38), Vector3(0, 0.75, 0), coque)
		Fab.boite(n, Vector3(0.56, 0.26, 0.34), Vector3(0, 1.36, 0), coque)
	Fab.texte(n, nom, Vector3(0, 0.75, 0.26 if not roues else 0.46), 48, 0.0011, Vector3.ZERO, Color("#22241f"))
	Fab.texte(n, nom, Vector3(0, 0.75, -0.26 if not roues else -0.46), 48, 0.0011, Vector3(0, 180, 0), Color("#22241f"))
	var vol: Array = []
	for k in range(avant, n.get_child_count()):
		vol.append(n.get_child(k))
	_volumes[nom] = vol
	var bandeau := Fab.texte(n, "", Vector3(0, 1.85, 0), 40, 0.0011, Vector3.ZERO, Color("#8d2f28"))
	bandeau.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	bandeau.outline_size = 8
	_bandeaux[nom] = bandeau
	var corps := StaticBody3D.new()
	corps.name = "Corps" + nom.replace("-", "")
	corps.collision_layer = 1
	corps.collision_mask = 0
	n.add_child(corps)
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.42 if roues else 0.36
	cyl.height = 1.5
	cs.shape = cyl
	cs.position = Vector3(0, 0.75, 0)
	corps.add_child(cs)
	_corps[nom] = corps
	n.position = pos
	return n


## Le modèle original est chargé (v54) : volumes provisoires et étiquettes latérales cachés ; le
## bandeau de lecture et la collision restent.
func cacher_volumes(enc: String) -> void:
	for v in _volumes.get(NOMS_GARDIENS[enc], []):
		if is_instance_valid(v):
			(v as Node3D).visible = false


## La collision du gardien, que ses propres contrôles de trajet ne comptent pas.
func rids_gardien(enc: String) -> Array[RID]:
	var r: Array[RID] = []
	var c = _corps.get(NOMS_GARDIENS[enc])
	if c != null and is_instance_valid(c):
		r.append((c as StaticBody3D).get_rid())
	return r


func _gardiens() -> void:
	d71 = _gardien("D-71", POSITION_D71, Color("#b9c2b5"), false)
	g71 = _gardien("G-71", POSITION_G71, Color("#d9cfb2"), true)
	d71.rotation.y = PI * 0.6
	g71.rotation.y = PI * 0.75


func _refuge() -> void:
	var z := "jardin"
	var plateau := cour._pupitre(z, Vector3(112.0, 0, 12.4), 0.0, "REFUGE", "refuge")
	plateau_refuge = plateau
	var defs := [["Feuille", "FEUILLE", -0.24, 0.02, Color("#cfe0c8")], ["Calmer", "CALMER", -0.04, 0.02, Color("#cfc8b1")],
		["Station", "STATION", -0.33, -0.12, Color("#cfe0c8")], ["Valider", "VALIDER", -0.11, -0.12, Color("#cfc8b1")],
		["Isoler", "ISOLER", 0.11, -0.12, Color("#e3c99a")], ["Confirmer", "CONFIRMER", 0.33, -0.12, Color("#bcd0dc")]]
	for d in defs:
		_touche("Refuge_" + str(d[0]), d[1], sur(plateau, d[2], d[3]), Vector3(0.18, 0.07, 0.02), d[4], 22)
	var l1 := Fab.texte(cour, "D-71", Vector3.ZERO, 26, 0.0008, Vector3.ZERO, Color("#e9e2cf"))
	l1.transform = sur(plateau, -0.39, 0.02)
	var l2 := Fab.texte(cour, "G-71 ↓", Vector3.ZERO, 22, 0.0008, Vector3.ZERO, Color("#e9e2cf"))
	l2.transform = sur(plateau, 0.24, 0.02)
	(boutons["Refuge_Feuille"] as Bouton).sur_activer = func(_t): selectionner_feuille()
	(boutons["Refuge_Calmer"] as Bouton).sur_activer = func(_t): calmer()
	(boutons["Refuge_Station"] as Bouton).sur_activer = func(_t): choisir_g71("station")
	(boutons["Refuge_Isoler"] as Bouton).sur_activer = func(_t): choisir_g71("isoler")
	(boutons["Refuge_Valider"] as Bouton).sur_activer = func(_t): valider_station()
	(boutons["Refuge_Confirmer"] as Bouton).sur_activer = func(_t): confirmer_g71()


## Les commandes du refuge : après le signal du gardien, corps sur le sol vert (la tête seule ne
## suffit pas, C7-44), aucun objet demandé.
func _commande_permise(enc: String) -> bool:
	if cour.chapitre_fini:
		return false
	if Jeu.a("s7_%s_resolu" % enc):
		Jeu.dire("%s déjà résolu." % NOMS_GARDIENS[enc], 2.5)
		return false
	if not Jeu.a("s7_%s_vu" % enc):
		_refus("Aucun signal de %s." % NOMS_GARDIENS[enc])
		return false
	if not corps_au_refuge():
		_refus("Commandes accessibles depuis le sol vert du refuge.")
		return false
	return true


func selectionner_feuille() -> void:
	if not _commande_permise("d71"):
		return
	commande_d71 = "feuille"
	Sons.jouer("sfx_clic", (boutons["Refuge_Feuille"] as Node3D).global_position, -4.0)
	Jeu.dire("Fréquence FEUILLE sélectionnée. CALMER pour apaiser D-71.", 3.0)
	_montrer()


func calmer() -> void:
	if not _commande_permise("d71"):
		return
	if commande_d71 != "feuille":
		_refus("Sélectionner FEUILLE, puis CALMER.")
		return
	resoudre("d71", "calmer", "", true)


func choisir_g71(c: String) -> void:
	if not _commande_permise("g71"):
		return
	if c == "isoler" and not isoler_disponible():
		_refus("ISOLER est proposé si le retour de G-71 reste bloqué.")
		return
	commande_g71 = c
	Sons.jouer("sfx_clic", (boutons["Refuge_" + c.capitalize()] as Node3D).global_position, -4.0)
	if c == "station":
		Jeu.dire("Commande STATION choisie. VALIDER pour renvoyer G-71 à son quai.", 3.5)
	else:
		Jeu.dire("Isolement du jardin : CONFIRMER pour arrêter G-71 sur place.", 3.5)
	_montrer()


func valider_station() -> void:
	if not _commande_permise("g71"):
		return
	if commande_g71 != "station":
		_refus("Choisir STATION, puis VALIDER.")
		return
	if etat_g71 == "retour":
		Jeu.dire("G-71 retourne à son quai.", 2.5)
		return
	if etat_g71 == "quai":
		Jeu.dire("G-71 est à quai : CONFIRMER.", 2.5)
		return
	etat_g71 = "retour"
	temps_bloque = 0.0
	Sons.jouer("sfx_touche", (boutons["Refuge_Valider"] as Node3D).global_position)
	Jeu.dire("G-71 : retour vers le quai d'entretien.", 3.0)
	_montrer()


func confirmer_g71() -> void:
	if not _commande_permise("g71"):
		return
	if commande_g71 == "isoler":
		resoudre("g71", "maintenance", "isole", true)
	elif etat_g71 == "quai":
		resoudre("g71", "maintenance", "quai", true)
	elif etat_g71 == "retour":
		_refus("Attendre l'arrivée à quai" + (", ou ISOLER." if isoler_disponible() else "."))
	else:
		_refus("Rien à confirmer : choisir STATION.")


## ISOLER : retour bloqué 10 s au moins, ou difficulté Exploration (dossier, 04).
func isoler_disponible() -> bool:
	return isoler_offert or str(Jeu.reglages.get("difficulte", "normal")) == "exploration"


static func couple_g71_valide(methode: String, arret: String) -> bool:
	return ARRETS_G71.has(methode) and (ARRETS_G71[methode] as Array).has(arret)


static func methode_valide(enc: String, m) -> bool:
	return METHODES.has(enc) and typeof(m) == TYPE_STRING and (METHODES[enc] as Array).has(m)


## Pourquoi une résolution est refusée maintenant ("" : permise). La transition vérifie elle-même
## ses prérequis : gardien signalé et non résolu, chapitre en cours, méthode et arrêt cohérents,
## commande choisie depuis le refuge ; aucune autre résolution en cours. v54 : le combat demande
## une rencontre neutralisée (toutes ses impulsions reçues), quel que soit l'endroit du joueur.
func refus_resolution(enc: String, methode: String, arret: String) -> String:
	if _transaction:
		return "transaction"
	if not METHODES.has(enc):
		return "inconnu"
	if Jeu.a("s7_%s_resolu" % enc):
		return "deja"
	if cour.chapitre_fini:
		return "fin"
	if not methode_valide(enc, methode):
		return "methode"
	if enc == "g71" and not couple_g71_valide(methode, arret):
		return "couple"
	if enc == "d71" and arret != "":
		return "couple"
	if not Jeu.a("s7_courant") or not Jeu.a("s7_%s_vu" % enc):
		return "trop_tot"
	if methode == "combat":
		var r: Rencontre = rencontre(enc)
		return "pas_neutralise" if r == null or r.charges > 0 else ""
	if not corps_au_refuge():
		return "hors_refuge"
	if enc == "d71" and commande_d71 != "feuille":
		return "commande"
	if arret == "quai" and etat_g71 != "quai":
		return "pas_a_quai"
	if arret == "isole" and commande_g71 != "isoler":
		return "pas_isole"
	return ""


## La rencontre animée du gardien (v54), ou null avant son signal.
func rencontre(enc: String) -> Rencontre:
	if cour.rencontres == null:
		return null
	var r = cour.rencontres.rencontres.get(enc)
	return r if r != null and is_instance_valid(r) else null


## Résolution unique et atomique : la première valide gagne.
func resoudre(enc: String, methode: String, arret: String, avec_son: bool) -> bool:
	if refus_resolution(enc, methode, arret) != "":
		resolutions_refusees += 1
		return false
	_appliquer(enc, methode, arret, avec_son)
	return true


## Pour les parcours de mesure et les captures seulement : gardien résolu sans contexte de jeu.
func poser_resolu(enc: String, methode: String, arret: String) -> bool:
	if not METHODES.has(enc) or Jeu.a("s7_%s_resolu" % enc) or _transaction or not methode_valide(enc, methode):
		return false
	if (enc == "g71" and not couple_g71_valide(methode, arret)) or (enc == "d71" and arret != ""):
		return false
	_appliquer(enc, methode, arret, false)
	return true


func _appliquer(enc: String, methode: String, arret: String, avec_son: bool) -> void:
	_transaction = true
	Jeu.poser("s7_%s_vu" % enc)
	Jeu.poser("s7_%s_resolu" % enc)
	methodes[enc] = methode
	if enc == "d71":
		commande_d71 = ""
	else:
		arret_g71 = arret
		etat_g71 = "resolu"
		commande_g71 = ""
		_cible_retour = Vector3.INF
		if arret == "quai":
			g71.position = QUAI_G71
	if cour.rencontres != null:
		cour.rencontres.resolu(enc, methode)
	var deux := Jeu.a("s7_d71_resolu") and Jeu.a("s7_g71_resolu")
	if deux:
		cour.ouvrir_porte("approche", avec_son)
	_montrer()
	_transaction = false
	if avec_son:
		Sons.jouer("sfx_succes", (boutons["Refuge_Confirmer" if enc == "g71" else "Refuge_Calmer"] as Node3D).global_position, -8.0)
		if methode == "combat":
			Jeu.dire("%s neutralisé : l'émetteur l'a mis hors service." % NOMS_GARDIENS[enc], 3.5)
		elif enc == "d71":
			Jeu.dire("D-71 calmé : fréquence FEUILLE acceptée.", 3.5)
		else:
			Jeu.dire("G-71 en maintenance." + (" Arrêté sur place." if arret == "isole" else " À quai."), 3.5)
		if deux:
			Jeu.point_controle = "cour_apres_jardin"
			Jeu.dire("Jardin sous contrôle : l'approche du pavillon s'ouvre.", 4.0)
		Jeu.sauvegarder()


## Signaux (dossier, 04) : seulement après E53, le corps dans le jardin ou au refuge ; D-71 après
## 2 s, G-71 3 s plus tard ; jamais si le corps est à moins de 3 m du gardien hors du refuge.
func suivre_signaux(delta: float) -> void:
	if not Jeu.a("s7_courant") or cour.chapitre_fini or Jeu.en_pause or (Jeu.a("s7_d71_vu") and Jeu.a("s7_g71_vu")):
		return
	var c := cour.corps_joueur()
	if c == null:
		return
	var p := Vector3(c.global_position.x, 0, c.global_position.z)
	var abrite := CourSilence.zone_protegee(p)
	if CourSilence.nom_zone(p) != "jardin" and not abrite:
		# v54 : sorti avant le premier signal, la prochaine entrée recommence le délai.
		if not Jeu.a("s7_d71_vu"):
			_t_jardin = 0.0
		return
	if not Jeu.a("s7_d71_vu"):
		_t_jardin += delta
		if _t_jardin >= DELAI_D71 and (abrite or p.distance_to(d71.position) >= DISTANCE_SIGNAL):
			signaler("d71", true)
	elif not Jeu.a("s7_g71_vu"):
		_t_g71 += delta
		if _t_g71 >= DELAI_G71 and (abrite or p.distance_to(g71.position) >= DISTANCE_SIGNAL):
			signaler("g71", true)


func signaler(enc: String, avec_son: bool) -> void:
	if Jeu.a("s7_%s_vu" % enc) or not Jeu.a("s7_courant"):
		return
	Jeu.poser("s7_%s_vu" % enc)
	var titre := TITRE_V74 if enc == "d71" else TITRE_V75
	var texte := TEXTE_V74 if enc == "d71" else TEXTE_V75
	Jeu.ajouter_note("V74" if enc == "d71" else "V75", titre, texte)
	_montrer()
	if avec_son:
		Jeu.point_controle = "cour_refuge"
		var n: Node3D = d71 if enc == "d71" else g71
		Sons.jouer("sfx_signal_g61" if enc == "g71" else "sfx_souffle_d41", n.global_position + Vector3(0, 1.0, 0), -10.0)
		Jeu.afficher_sous_titre("%s : %s" % [NOMS_GARDIENS[enc], texte], 6.0)
		Jeu.sauvegarder()


## Le chemin restant de G-71 (vers le point visé) est-il encombré par le corps du joueur ?
func chemin_encombre() -> bool:
	var c := cour.corps_joueur()
	if c == null:
		return false
	var q := Vector2(c.global_position.x, c.global_position.z)
	var vise := _cible_retour if _cible_retour != Vector3.INF else QUAI_G71
	var p := Geometry2D.get_closest_point_to_segment(q, Vector2(g71.position.x, g71.position.z), Vector2(vise.x, vise.z))
	return p.distance_to(q) < DEGAGEMENT_G71


## Retour de G-71 au quai, vitesse limitée ; il attend si le joueur est sur son trajet et ISOLER est
## proposé après 10 s. Jamais en pause, menu ou lecture. v54 : depuis n'importe quel point de sa
## ronde, par les points de passage de sa rencontre (jamais à travers le massif ni le refuge) ; le
## plus court chemin est recalculé 4 fois par seconde au plus, chaque pas réel reste contrôlé. Avant
## le signal (pas encore de rencontre), il est à son poste : la ligne droite vers le quai est libre.
func avancer_g71(delta: float) -> void:
	if etat_g71 != "retour" or Jeu.en_pause or cour.chapitre_fini:
		_cible_retour = Vector3.INF
		_recalcul_dans = 0.0
		return
	if cour.combat != null and not cour.combat.monde_actif():
		return
	var r := rencontre("g71")
	_recalcul_dans -= delta
	if _cible_retour == Vector3.INF or _recalcul_dans <= 0.0 or g71.position.distance_to(_cible_retour) < 0.01:
		_cible_retour = r.prochain_point(g71.position, QUAI_G71) if r != null else QUAI_G71
		_recalcul_dans = RECALCUL_G71
	if chemin_encombre() or (r != null and r.en_attente):
		_attendre_g71(delta)
		return
	var cible := _cible_retour
	var d := cible - g71.position
	d.y = 0.0
	var pas := VITESSE_G71 * delta
	if r != null and d.length() > 0.001 and not r.segment_permis(g71.position, g71.position + d.normalized() * minf(pas, d.length())):
		_recalcul_dans = 0.0
		_attendre_g71(delta)
		return
	temps_bloque = 0.0
	if r != null and d.length() > 0.001:
		r.distance_parcourue += minf(pas, d.length())
		r.temps_roulage += delta
	if d.length() <= pas and cible.distance_to(QUAI_G71) > 0.01:
		g71.position = Vector3(cible.x, g71.position.y, cible.z)
		_recalcul_dans = 0.0
		return
	if d.length() <= pas:
		g71.position = QUAI_G71
		etat_g71 = "quai"
		_cible_retour = Vector3.INF
		if cour.is_inside_tree():
			Sons.jouer("sfx_fixation", g71.global_position + Vector3(0, 0.3, 0), -6.0)
		Jeu.dire("G-71 à quai : CONFIRMER.", 4.0)
		_montrer()
		return
	g71.position += d.normalized() * pas
	g71.rotation.y = lerp_angle(g71.rotation.y, atan2(-d.x, -d.z), clampf(delta * 4.0, 0.0, 1.0))


func _attendre_g71(delta: float) -> void:
	temps_bloque += delta
	if Jeu.temps() - _dernier_encombre > 6.0:
		_dernier_encombre = Jeu.temps()
		Jeu.dire("G-71 attend : passage encombré.", 3.0)
	if temps_bloque >= ATTENTE_ISOLER and not isoler_offert:
		isoler_offert = true
		Jeu.dire("Retour bloqué. ISOLER est disponible au refuge.", 4.0)
		_montrer()


## Un gardien occupe-t-il ce point (téléportation) ?
func occupe(q: Vector2) -> bool:
	for n in [d71, g71]:
		if n != null and Vector2(n.position.x, n.position.z).distance_to(q) < RAYON_GARDIEN:
			return true
	return false


# =========================================================================
# E55 : l'autorisation B71 et le lecteur du pavillon
# =========================================================================

func _approche() -> void:
	var z := "approche_pavillon"
	var plateau := cour._pupitre(z, Vector3(131.0, 0, 12.0), -90.0, "APPROCHE — PAVILLON", "approche")
	var b := _touche("AccesPavillon", "ACCÈS\nPAVILLON", sur(plateau, 0.0, -0.03), Vector3(0.2, 0.1, 0.02), Color("#cfe0c8"), 24)
	b.fn_invite = func(_t): return "ACCÈS PAVILLON"
	b.sur_activer = func(_t): demander_acces(true)
	var haut := _bac(z, Vector3(131.0, 0, 12.8), "BAC")
	var o := cour.objet("B71", "Autorisation B71", Vector3(0.086, 0.004, 0.054), Fab.simple("badge_B71", Color("#d8c27a"), 0.5), haut + Vector3(0, 0.004, 0), Vector3(0, 90, 0), null, true)
	o.mass = 0.02
	o.est_papier = false
	o.titre_lecture = TITRE_N78
	o.texte_lecture = TEXTE_N78
	Fab.texte(o, "B71\nPAVILLON", Vector3(0, 0.003, 0), 22, 0.0006, Vector3(-90, 0, 0), Color("#1d1d1b"))
	o.activer_objet(false)


## ACCÈS PAVILLON : une seule carte, après E53 et les deux rencontres (C7-46, C7-47).
func demander_acces(avec_son: bool) -> bool:
	if cour.chapitre_fini:
		return false
	if Jeu.a("s7_b71_imprime"):
		Jeu.dire("Autorisation B71 déjà délivrée." + (" Elle attend dans le bac." if not Jeu.a("s7_b71") else ""), 3.0)
		return false
	if not (Jeu.a("s7_courant") and Jeu.a("s7_d71_resolu") and Jeu.a("s7_g71_resolu")):
		_refus("Accès refusé : le jardin est encore sous surveillance.")
		return false
	Jeu.poser("s7_b71_imprime")
	_imprimer("B71", avec_son)
	_montrer()
	if avec_son:
		Jeu.dire("Autorisation B71 imprimée : présente-la au lecteur du sas.", 3.5)
		Jeu.sauvegarder()
	return true


func _lecteur() -> void:
	var t := CourSilence.repere_porte("pavillon") * Fab.t_pos(Vector3(0.95, 1.1, CourSilence.E / 2 + 0.03))
	var b := _bouton("Lecteur_pavillon", "Lecteur du pavillon", t, Vector3(0.14, 0.22, 0.08))
	Fab.boite(b, Vector3(0.12, 0.2, 0.04), Vector3.ZERO, Fab.m_metal_brut())
	Fab.boite(b, Vector3(0.08, 0.012, 0.01), Vector3(0, -0.04, 0.022), Fab.m_noir())
	_voyant(cour, t * Vector3(0, 0.07, 0.025), "pavillon")
	b.add_to_group("reception")
	b.point_reception = Vector3(0, 0, 0.04)
	b.rayon_reception = 0.1
	b.fn_invite = func(tenu):
		if Jeu.a("s7_b71_valide"):
			return "Lecteur (accès autorisé)"
		return "Présenter : " + tenu.nom if tenu != null and tenu.id_objet == "B71" else "Lecteur du pavillon"
	b.condition_recevoir = func(o): return o.id_objet == "B71" and not Jeu.a("s7_b71_valide")
	b.sur_recevoir = func(o): presenter(o, true)
	b.sur_activer = func(tenu):
		if Jeu.a("s7_b71_valide"):
			Jeu.dire("Accès B71 accepté. Le pavillon est condamné au public.", 2.5)
		else:
			presenter(tenu, true)
	boutons["Lecteur_pavillon"] = b


## B71 au lecteur : la porte du pavillon s'ouvre ; la carte reste en main.
func presenter(o: Objet, avec_son: bool) -> bool:
	if Jeu.a("s7_b71_valide") or cour.chapitre_fini:
		return false
	if o == null or o.id_objet != "B71" or not Jeu.a("s7_b71_imprime"):
		_refus(CourSilence.MESSAGES_VERROU["pavillon"])
		return false
	Jeu.poser("s7_b71_valide")
	Jeu.ajouter_note("N78", TITRE_N78, TEXTE_N78)
	cour.ouvrir_porte("pavillon", avec_son)
	_montrer()
	if avec_son:
		Sons.jouer("sfx_succes", (boutons["Lecteur_pavillon"] as Node3D).global_position, -8.0)
		Jeu.lire(TITRE_N78, TEXTE_N78)
		Jeu.sauvegarder()
	return true


# =========================================================================
# Affichage de l'état
# =========================================================================

func _montrer() -> void:
	if not is_instance_valid(cour):
		return
	var p := priorite()
	if _priorite_kiosque != null:
		_priorite_kiosque.visible = p == "temoin"
		_priorite_relais.visible = p == "copie"
		fiche_copie.visible = p == "copie"
		fiche_copie.desactive = p != "copie"
		fiche_copie.collision_layer = Interactif.COUCHE if p == "copie" else 0
	# Sélecteurs et voyants.
	if boutons.has("Selecteur_kiosque"):
		(boutons["Selecteur_kiosque"].get_child(2) as Label3D).text = "CANAL\n" + str(selecteurs["kiosque"])
		(boutons["Selecteur_relais"].get_child(2) as Label3D).text = "COTE\n" + str(selecteurs["relais"])
	for c in [["kiosque", "s7_signal"], ["relais", "s7_copie"], ["coffret", "s7_courant"], ["pavillon", "s7_b71_valide"]]:
		if voyants.has(c[0]):
			(voyants[c[0]] as MeshInstance3D).material_override = EnigmesAile._mat_voyant("vert" if Jeu.a(c[1]) else "eteint")
	for id in INSERABLES:
		if visuels.has(id):
			(visuels[id] as Node3D).visible = sockets[id]
	_etiquette("kiosque", "SIGNAL TRANSMIS\nT-06" if Jeu.a("s7_signal") else "KIOSQUE DE SECOURS")
	_etiquette("relais", "COPIE ENREGISTRÉE\nL-04" if Jeu.a("s7_copie") else "RELAIS DE DONNÉES")
	var manque := []
	for id in ["A71", "A72"]:
		if not sockets[id]:
			manque.append({"A71": "ONDE", "A72": "ANNEAU"}[id])
	_etiquette("coffret", "PORTAIL INTÉRIEUR\nSOUS TENSION" if Jeu.a("s7_courant") else ("PORTAIL INTÉRIEUR\nPRÊT : MARCHE" if manque.is_empty() else "PORTAIL INTÉRIEUR\nMANQUE : " + " / ".join(PackedStringArray(manque))))
	_etiquette("approche", "B71 DÉLIVRÉE" if Jeu.a("s7_b71_imprime") else "APPROCHE — PAVILLON")
	# Refuge : état des deux gardiens.
	var e_d := ("NEUTRALISÉ" if methodes.get("d71", "") == "combat" else "CALMÉ") if Jeu.a("s7_d71_resolu") else ("FEUILLE : CALMER" if commande_d71 == "feuille" else ("ACTIF" if Jeu.a("s7_d71_vu") else "EN VEILLE"))
	var e_g := "NEUTRALISÉ" if methodes.get("g71", "") == "combat" else "EN MAINTENANCE"
	if not Jeu.a("s7_g71_resolu"):
		e_g = {"retour": "VERS LE QUAI", "quai": "À QUAI : CONFIRMER"}.get(etat_g71, "ACTIF" if Jeu.a("s7_g71_vu") else "EN VEILLE")
		if commande_g71 == "isoler":
			e_g = "ISOLER : CONFIRMER"
		elif commande_g71 == "station" and etat_g71 == "veille":
			e_g = "STATION : VALIDER"
		if isoler_disponible() and commande_g71 != "isoler":
			e_g += " · ISOLER"
	_etiquette("refuge", "D-71 : %s\nG-71 : %s" % [e_d, e_g])
	if _bandeaux.has("D-71"):
		var bd: Label3D = _bandeaux["D-71"]
		bd.text = ("D-71 — NEUTRALISÉ" if methodes.get("d71", "") == "combat" else "D-71 — CALMÉ") if Jeu.a("s7_d71_resolu") else ("ANOMALIE — S'ÉLOIGNER" if Jeu.a("s7_d71_vu") else "D-71 — EN VEILLE")
		bd.modulate = Color("#2f5a3a") if Jeu.a("s7_d71_resolu") else Color("#8d2f28")
		var bg: Label3D = _bandeaux["G-71"]
		bg.text = ("G-71 — NEUTRALISÉ" if methodes.get("g71", "") == "combat" else "G-71 — EN MAINTENANCE") if Jeu.a("s7_g71_resolu") else ("ENTRETIEN — S'ÉLOIGNER" if Jeu.a("s7_g71_vu") else "G-71 — EN VEILLE")
		bg.modulate = Color("#2f5a3a") if Jeu.a("s7_g71_resolu") else Color("#8d2f28")


func _physics_process(delta: float) -> void:
	suivre_signaux(delta)
	avancer_g71(delta)


func arreter_tout() -> void:
	set_physics_process(false)
	if etat_g71 == "retour":
		etat_g71 = "veille"


# =========================================================================
# Sauvegarde (room_state version 1, dossier 03)
# =========================================================================

func etat_pieces() -> Dictionary:
	var d := {
		"sockets": sockets.duplicate(),
		"selecteurs": selecteurs.duplicate(),
		"ordre_branches": ordre_branches.duplicate(),
		"methodes": methodes.duplicate(),
	}
	if arret_g71 != "":
		d["g71_arret"] = arret_g71
	return d


## Types et listes fermées. Une méthode inconnue ne rend pas le bloc invalide : elle retire
## seulement son étape à la relecture (Jeu, normalisation du chapitre 7).
static func pieces_valides(d) -> bool:
	if typeof(d) != TYPE_DICTIONARY:
		return false
	if d.has("sockets"):
		var s = d["sockets"]
		if typeof(s) != TYPE_DICTIONARY:
			return false
		for k in s:
			if not INSERABLES.has(k) or typeof(s[k]) != TYPE_BOOL:
				return false
	if d.has("selecteurs"):
		var se = d["selecteurs"]
		if typeof(se) != TYPE_DICTIONARY:
			return false
		for k in se:
			var liste: Array = STATIONS if k == "kiosque" else (COTES if k == "relais" else [])
			if liste.is_empty() or typeof(se[k]) != TYPE_STRING or not liste.has(se[k]):
				return false
	if d.has("ordre_branches"):
		var o = d["ordre_branches"]
		if typeof(o) != TYPE_ARRAY or (o as Array).size() > 2:
			return false
		for x in o:
			if typeof(x) != TYPE_STRING or not BRANCHES.has(x) or (o as Array).count(x) != 1:
				return false
	if d.has("methodes") and typeof(d["methodes"]) != TYPE_DICTIONARY:
		return false
	if d.has("g71_arret") and (typeof(d["g71_arret"]) != TYPE_STRING or not ["quai", "isole", "neutralise"].has(d["g71_arret"])):
		return false
	return true


## Méthode relue d'un gardien, ou "" si elle est absente ou inconnue.
static func methode_relue(pieces, enc: String) -> String:
	if typeof(pieces) != TYPE_DICTIONARY:
		return ""
	var m = (pieces as Dictionary).get("methodes", {})
	if typeof(m) != TYPE_DICTIONARY:
		return ""
	var x = (m as Dictionary).get(enc, "")
	return str(x) if methode_valide(enc, x) else ""


## Remet les énigmes dans l'état de la partie relue, sans son, voix ni animation. Ce qui contredit
## les étapes (logement vide d'une étape validée, objet logé sans avoir été pris) est ramené à
## l'état sûr le plus proche : rien n'est perdu ni en double.
func restaurer_etat() -> void:
	for id in Jeu.etats_objets:
		if Jeu.objets.has(id) and typeof(Jeu.etats_objets[id]) == TYPE_DICTIONARY:
			(Jeu.objets[id] as Objet).restaurer(Jeu.etats_objets[id])
	var pieces: Dictionary = Jeu.etats_pieces if typeof(Jeu.etats_pieces) == TYPE_DICTIONARY and pieces_valides(Jeu.etats_pieces) else {}
	var s: Dictionary = pieces.get("sockets", {})
	for id in INSERABLES:
		var pris := Jeu.a(Objet.DRAPEAUX_PRISE[id])
		sockets[id] = Jeu.a(LOGEMENTS[id]["verrou"]) or (bool(s.get(id, false)) and pris)
	var se: Dictionary = pieces.get("selecteurs", {})
	selecteurs = {"kiosque": str(se.get("kiosque", "T-02")), "relais": str(se.get("relais", "S-02"))}
	if Jeu.a("s7_signal"):
		selecteurs["kiosque"] = BONNE_STATION
	if Jeu.a("s7_copie"):
		selecteurs["relais"] = BONNE_COTE
	ordre_branches = []
	for b in pieces.get("ordre_branches", []):
		if (b == "nord" and Jeu.a("s7_signal")) or (b == "sud" and Jeu.a("s7_copie")):
			_noter_branche(str(b))
	# Une branche validée dont l'ordre n'est pas écrit : ajoutée sans inventer un ordre (nord d'abord).
	if Jeu.a("s7_signal"):
		_noter_branche("nord")
	if Jeu.a("s7_copie"):
		_noter_branche("sud")
	# Gardiens : une rencontre non résolue repart de zéro (gardien à sa place, aucune commande).
	methodes = {}
	commande_d71 = ""
	commande_g71 = ""
	arret_g71 = ""
	etat_g71 = "veille"
	isoler_offert = false
	temps_bloque = 0.0
	_t_jardin = 0.0
	_t_g71 = 0.0
	_cible_retour = Vector3.INF
	g71.position = POSITION_G71
	d71.position = POSITION_D71
	d71.rotation.y = PI * 0.6
	g71.rotation.y = PI * 0.75
	if Jeu.a("s7_d71_resolu"):
		methodes["d71"] = methode_relue(pieces, "d71")
	if Jeu.a("s7_g71_resolu"):
		methodes["g71"] = methode_relue(pieces, "g71")
		var ar = pieces.get("g71_arret", "")
		arret_g71 = str(ar) if typeof(ar) == TYPE_STRING and couple_g71_valide(methodes["g71"], str(ar)) else ("neutralise" if methodes["g71"] == "combat" else "quai")
		etat_g71 = "resolu"
		g71.position = QUAI_G71 if arret_g71 == "quai" else POSITION_G71
	_reparer_objets()
	_montrer()


## Les objets suivent les étapes franchies : ni perdus, ni en double, ni visibles trop tôt.
func _reparer_objets() -> void:
	var utilises := {"M71": sockets["M71"], "M72": sockets["M72"], "A71": sockets["A71"], "A72": sockets["A72"], "B71": false}
	var existe := {"M71": true, "M72": true, "A71": Jeu.a("s7_signal"), "A72": Jeu.a("s7_copie"), "B71": Jeu.a("s7_b71_imprime")}
	for id in utilises:
		var o: Objet = Jeu.objets.get(id)
		if o == null:
			continue
		if utilises[id]:
			if not o.consomme:
				o.consommer()
		elif o.consomme:
			_rendre(o, retours.get(id, o.ancre_secours))
		if not existe[id] and not o.consomme:
			o.activer_objet(false)
		elif existe[id] and not o.consomme and not o.actif:
			o.activer_objet(true)


func liste_methodes() -> Dictionary:
	return methodes.duplicate()
