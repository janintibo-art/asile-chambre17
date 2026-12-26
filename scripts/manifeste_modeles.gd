class_name ManifesteModeles
extends RefCounted
## Tous les modèles Blender du jeu (v62) : ce que chaque fichier de modeles/ doit contenir, avec la
## taille de chaque modèle en mètres (volume englobant, à 5 mm près).
##
## Pendant le jeu, un modèle qui manque ne bloque rien : le niveau garde son ancien décor en boîtes.
## Mais une version livrée ne doit jamais en arriver là sans qu'on le sache : les tests du groupe
## « modeles » comparent les fichiers à cette liste, construisent les dix décors et échouent au
## premier modèle manquant, en double ou d'une autre taille. Un modèle ajouté, retiré ou
## redimensionné dans outils/modeles/ se note donc ici.

const TOLERANCE := 0.005
const DOSSIER := "res://modeles/"

const FICHIERS := {
	"archives.glb": {
		"CartonsSol": Vector3(1.055, 0.78, 0.781),
		"ChariotDossiers": Vector3(0.9, 1.022, 0.476),
		"ClasseurMetal": Vector3(0.5, 1.3, 0.625),
		"EcranCRT": Vector3(0.42, 0.35, 0.383),
		"Imprimante": Vector3(0.55, 0.312, 0.402),
		"Lutrin": Vector3(0.72, 1.0, 0.42),
		"MachineAEcrire": Vector3(0.514, 0.204, 0.325),
		"MeubleCatalogue": Vector3(0.81, 0.74, 0.53),
		"MeubleImprimante": Vector3(0.71, 0.7, 0.53),
		"PanneauAcoustique": Vector3(1.22, 1.42, 0.065),
		"PanneauLiege": Vector3(0.92, 0.62, 0.04),
		"Photocopieur": Vector3(0.8, 0.882, 0.61),
		"Rayonnage220": Vector3(2.213, 2.0, 0.38),
		"Rayonnage260": Vector3(2.611, 2.0, 0.38),
		"Rayonnage280": Vector3(2.811, 2.0, 0.38),
		"TableComparaison": Vector3(1.5, 0.785, 0.7),
	},
	"controle.glb": {
		"CtArmoireRelais": Vector3(1.2, 2, 0.585),
		"CtBacs": Vector3(2.4, 0.882, 0.8),
		"CtBancBeton": Vector3(1.8, 0.45, 0.45),
		"CtCabine": Vector3(1.9, 2.2, 1.867),
		"CtCalendrier": Vector3(3.2, 1.9, 0.089),
		"CtCasierJetons": Vector3(2.4, 1.6, 0.472),
		"CtDossiersTable": Vector3(2.16, 0.2, 0.637),
		"CtEmetteur": Vector3(2, 1.9, 0.78),
		"CtEtagereBandes": Vector3(2, 1.8, 0.43),
		"CtFauteuil": Vector3(0.63, 0.993, 0.614),
		"CtGrandeTable": Vector3(3.6, 0.755, 1.4),
		"CtLecteur": Vector3(0.8, 1.2, 0.76),
		"CtMachineCafe": Vector3(0.7, 1.7, 0.683),
		"CtMurEcrans": Vector3(3, 1.8, 0.239),
		"CtNegatifs": Vector3(2.4, 1.5, 0.466),
		"CtPlanPostes": Vector3(3, 1.9, 0.12),
		"CtPupitre": Vector3(2.4, 1.15, 0.88),
		"CtPylone": Vector3(0.8, 4.611, 0.8),
		"CtSechoir": Vector3(2.195, 1.9, 0.44),
		"CtSuspension": Vector3(2.4, 1.565, 0.491),
		"CtTableBrassage": Vector3(2, 1.18, 0.9),
		"CtTableLumineuse": Vector3(2, 0.848, 1),
		"CtTableMontage": Vector3(2.2, 0.93, 0.9),
		"CtTableTri": Vector3(2.2, 0.793, 1.1),
		"CtTouret": Vector3(0.85, 0.88, 0.871),
		"CtVestiaire": Vector3(1.6, 1.9, 0.43),
	},
	"cour.glb": {
		"ArbreErable": Vector3(6.484, 6.767, 5.62),
		"ArbrePetit": Vector3(4.403, 5.872, 4.644),
		"ArbreTilleul": Vector3(5.93, 6.955, 5.375),
		"ArmoireSecours": Vector3(0.6, 0.7, 0.22),
		"Banc": Vector3(1.8, 0.91, 0.557),
		"Caisses": Vector3(0.81, 1.16, 0.62),
		"ClasseurMetal": Vector3(0.5, 1.3, 0.625),
		"Comptoir": Vector3(2.06, 1.651, 0.72),
		"Corbeille": Vector3(0.38, 0.9, 0.387),
		"Etabli": Vector3(2.2, 1.13, 1.05),
		"Etagere": Vector3(4.106, 2.065, 0.6),
		"Fenetre": Vector3(1.44, 1.48, 0.315),
		"FenetreHaute": Vector3(1.6, 1.97, 0.16),
		"Feuilles": Vector3(2.875, 0.146, 2.421),
		"Fontaine": Vector3(3.96, 1.66, 3.96),
		"Gouttiere": Vector3(0.18, 3.149, 0.232),
		"Haie": Vector3(3.525, 1.205, 1.549),
		"Herbes": Vector3(2.61, 0.414, 0.666),
		"Jardiniere": Vector3(1.26, 1.207, 0.56),
		"Lampadaire": Vector3(0.314, 3.95, 0.314),
		"Lierre": Vector3(2.19, 3.554, 0.229),
		"Massif": Vector3(4.06, 1.505, 5.06),
		"MeubleRelais": Vector3(3.0, 1.26, 0.8),
		"PanneauLiege": Vector3(0.92, 0.62, 0.04),
		"Pavillon": Vector3(12.5, 13.41, 26.5),
		"Plafonnier": Vector3(1.25, 0.096, 0.18),
		"TableSerre": Vector3(2.42, 1.293, 0.908),
		"ToitRefuge": Vector3(4.7, 0.279, 5.3),
		"Tuyauterie": Vector3(3.0, 0.31, 0.22),
	},
	"d41.glb": {
		"D41_corps": Vector3(0.697, 1.918, 0.384),
	},
	"d71.glb": {
		"D71_corps": Vector3(1.209, 1.515, 0.774),
	},
	"g41.glb": {
		"G41_corps": Vector3(0.983, 1.86, 0.814),
	},
	"g61.glb": {
		"G61_corps": Vector3(0.64, 1.593, 0.62),
	},
	"g71.glb": {
		"G71_corps": Vector3(0.72, 1.097, 0.91),
	},
	"interieur.glb": {
		"Cabines": Vector3(2.615, 1.885, 2.145),
		"ChariotSoins": Vector3(0.64, 1.05, 0.495),
		"DalleTombee": Vector3(0.962, 0.062, 0.886),
		"FauteuilRoulant": Vector3(0.69, 0.986, 0.93),
		"Gravats": Vector3(1.7, 0.005, 1.011),
		"MainCourante": Vector3(2.0, 0.095, 0.13),
		"PapiersSol": Vector3(1.354, 0.02, 1.414),
		"PiedPerfusion": Vector3(0.587, 1.985, 0.613),
		"PlafonnierEteint": Vector3(1.25, 0.177, 0.22),
		"Rideau": Vector3(1.81, 2.33, 0.14),
		"TableauGarde": Vector3(1.24, 0.86, 0.07),
		"TelephoneMural": Vector3(0.17, 0.773, 0.086),
		"TrouPlafond": Vector3(0.753, 0.685, 0.752),
	},
	"labo.glb": {
		"ArmoireEtroite": Vector3(0.5, 1.9, 0.43),
		"BatterieRecharge": Vector3(0.7, 1.601, 0.51),
		"BouteillesGaz": Vector3(0.82, 1.51, 0.26),
		"CageMesure": Vector3(1.04, 3.0, 1.04),
		"ComptoirLabo": Vector3(3.04, 1.0, 0.66),
		"Conservateur": Vector3(1.8, 3.012, 1.8),
		"Desserte": Vector3(1.42, 0.8, 0.523),
		"EtabliLabo": Vector3(2.42, 1.005, 0.827),
		"PiedLampe": Vector3(0.24, 0.24, 0.234),
		"Pupitre": Vector3(0.91, 1.073, 0.563),
		"RayonnageBandes520": Vector3(5.2, 2.1, 0.45),
		"TableLabo": Vector3(1.2, 0.75, 0.6),
		"TelephoneBureau": Vector3(0.22, 0.11, 0.18),
		"TerminalLabo": Vector3(1.02, 1.205, 0.62),
	},
	"meubles.glb": {
		"AbatJour": Vector3(0.229, 0.127, 0.229),
		"AiguilleHeures": Vector3(0.017, 0.091, 0.001),
		"AiguilleMinutes": Vector3(0.013, 0.14, 0.001),
		"Ampoule": Vector3(0.058, 0.065, 0.058),
		"Armoire": Vector3(0.63, 1.95, 1.12),
		"BoitePetite": Vector3(0.121, 0.06, 0.091),
		"BoitierAppel": Vector3(0.123, 0.526, 0.133),
		"BolRepas": Vector3(0.133, 0.055, 0.133),
		"BoutonAppel": Vector3(0.019, 0.046, 0.046),
		"Bureau": Vector3(0.95, 0.76, 0.85),
		"Cache": Vector3(0.236, 0.29, 0.014),
		"CadrePorte": Vector3(1.254, 2.227, 0.255),
		"Carnet": Vector3(0.1, 0.013, 0.152),
		"Carton1": Vector3(0.302, 0.221, 0.28),
		"Carton2": Vector3(0.252, 0.181, 0.3),
		"CartonLourd": Vector3(0.431, 0.281, 0.402),
		"Chaise": Vector3(0.42, 0.851, 0.466),
		"Cle": Vector3(0.1, 0.02, 0.031),
		"Couverture": Vector3(1.003, 0.298, 1.15),
		"Croisillon": Vector3(0.013, 0.061, 0.06),
		"Digicode": Vector3(0.18, 0.26, 0.038),
		"Fenetre": Vector3(1.8, 1.59, 0.26),
		"Flacon": Vector3(0.049, 0.11, 0.049),
		"Flaque": Vector3(0.482, 0.017, 0.499),
		"Fusible": Vector3(0.029, 0.08, 0.029),
		"Gobelet": Vector3(0.095, 0.09, 0.075),
		"HautParleur": Vector3(0.24, 0.47, 0.084),
		"Horloge": Vector3(0.326, 0.326, 0.092),
		"LampeChevet": Vector3(0.15, 0.836, 0.248),
		"LampeUV": Vector3(0.065, 0.065, 0.216),
		"Lavabo": Vector3(0.645, 0.556, 0.749),
		"LingePlie": Vector3(0.305, 0.081, 0.306),
		"Lit": Vector3(0.989, 1.101, 2.09),
		"Livre1": Vector3(0.15, 0.035, 0.22),
		"Livre2": Vector3(0.14, 0.03, 0.2),
		"Logement": Vector3(0.058, 0.11, 0.033),
		"Matelas": Vector3(0.9, 0.174, 1.95),
		"Oreiller": Vector3(0.55, 0.103, 0.35),
		"Panneau": Vector3(0.492, 2.01, 0.078),
		"PapierFroisse": Vector3(0.097, 0.088, 0.101),
		"Pile": Vector3(0.016, 0.059, 0.016),
		"PlateauRepas": Vector3(0.26, 0.044, 0.36),
		"Porte": Vector3(1.111, 2.14, 0.163),
		"PorteArmoireNord": Vector3(0.048, 1.91, 0.545),
		"PorteArmoireSud": Vector3(0.048, 1.91, 0.545),
		"Poubelle": Vector3(0.34, 0.444, 0.34),
		"Poulet": Vector3(0.306, 0.156, 0.063),
		"Radiateur": Vector3(1.89, 0.751, 0.325),
		"Ragout": Vector3(0.114, 0.024, 0.114),
		"Reglette": Vector3(1.25, 0.1, 0.18),
		"Serviette": Vector3(0.045, 0.32, 0.22),
		"TableDeNuit": Vector3(0.58, 0.78, 0.56),
		"Tableau": Vector3(0.48, 0.38, 0.038),
		"Tiroir": Vector3(0.53, 0.15, 0.52),
		"Touche": Vector3(0.036, 0.03, 0.01),
		"Tournevis": Vector3(0.027, 0.028, 0.228),
		"Vetements": Vector3(0.079, 0.68, 0.764),
		"Vis": Vector3(0.022, 0.022, 0.021),
	},
	"pavillon.glb": {
		"PvAffichage": Vector3(1.4, 0.9, 0.035),
		"PvArchives": Vector3(1.6, 1.9, 0.43),
		"PvBancCinema": Vector3(3.6, 0.45, 0.5),
		"PvBancReception": Vector3(2.0, 0.45, 0.5),
		"PvBancSas": Vector3(1.8, 0.45, 0.45),
		"PvBrevet": Vector3(0.26, 0.191, 0.072),
		"PvBureau": Vector3(1.8, 0.84, 0.9),
		"PvCadreAffiche": Vector3(0.942, 1.142, 0.03),
		"PvCadrePhoto": Vector3(1.092, 1.192, 0.035),
		"PvCadreProgramme": Vector3(1.692, 1.192, 0.035),
		"PvCadreVitre": Vector3(2.932, 1.432, 0.08),
		"PvCanape": Vector3(2.0, 0.74, 0.885),
		"PvCasiers": Vector3(2.4, 1.9, 0.485),
		"PvChaises": Vector3(1.1, 0.842, 0.466),
		"PvComptoir": Vector3(3.2, 1.1, 0.7),
		"PvDistributeur": Vector3(0.32, 0.46, 0.181),
		"PvEtagere": Vector3(2.4, 1.8, 0.381),
		"PvFausseFenetre": Vector3(1.6, 1.237, 0.13),
		"PvFauteuil": Vector3(0.9, 0.8, 0.88),
		"PvHorloge": Vector3(0.38, 0.38, 0.062),
		"PvLuminaire": Vector3(0.6, 0.045, 0.6),
		"PvMeubleAffiches": Vector3(1.6, 1.6, 0.484),
		"PvPancarte": Vector3(0.32, 0.42, 0.025),
		"PvPlante": Vector3(0.442, 1.09, 0.442),
		"PvPorteDocuments": Vector3(0.5, 0.014, 0.34),
		"PvPortraits": Vector3(2.24, 0.5, 0.036),
		"PvPosteE57": Vector3(1.648, 2.012, 0.6),
		"PvPosteE58": Vector3(1.248, 2.012, 0.603),
		"PvPosteE59": Vector3(2.348, 2.062, 0.603),
		"PvPosteE60": Vector3(1.848, 2.012, 0.6),
		"PvPosteE61": Vector3(1.8, 1.144, 0.6),
		"PvPosteE62": Vector3(1.948, 2.132, 0.603),
		"PvPosteE63": Vector3(1.848, 2.162, 0.6),
		"PvPresse": Vector3(1.8, 1.182, 0.98),
		"PvProjecteur": Vector3(0.6, 1.265, 0.6),
		"PvRideau": Vector3(0.8, 2.734, 0.058),
		"PvTableBasse": Vector3(1.1, 0.427, 1.1),
		"PvTableDessin": Vector3(2.4, 0.86, 0.8),
		"PvTableJeux": Vector3(1.6, 0.763, 1.6),
		"PvTableSeance": Vector3(1.6, 0.75, 1.6),
		"PvTableSouvenirs": Vector3(1.6, 0.75, 0.8),
		"PvTampon": Vector3(0.156, 0.11, 0.056),
		"PvTapisSalon": Vector3(3.2, 0.006, 2.4),
		"PvTapisSas": Vector3(2.2, 0.006, 1.3),
		"PvTapisSouvenirs": Vector3(2.6, 0.006, 1.8),
		"PvTiroir": Vector3(0.42, 0.15, 0.333),
		"PvTraces": Vector3(2.644, 0.002, 2.642),
		"PvVitrine": Vector3(3, 1.8, 0.445),
	},
	"perimetre.glb": {
		"PeAbribus": Vector3(3.4, 2.5, 1.7),
		"PeAiguille": Vector3(0.807, 1.189, 0.5),
		"PeAuvent": Vector3(5.025, 3.0, 2.02),
		"PeBarque": Vector3(3.027, 0.579, 1.279),
		"PeBloc": Vector3(1.8, 0.8, 0.6),
		"PeBorne": Vector3(0.8, 0.96, 0.5),
		"PeBorneKm": Vector3(0.42, 0.69, 0.24),
		"PeBouleau": Vector3(3.886, 8.271, 4.173),
		"PeBouleauJeune": Vector3(3.652, 5.894, 4.6),
		"PeCagettes": Vector3(1.085, 0.509, 0.444),
		"PeClocher": Vector3(18.492, 22.0, 7.6),
		"PeCorde": Vector3(2.005, 0.145, 0.027),
		"PeDiable": Vector3(0.526, 1.182, 0.514),
		"PeEchelle": Vector3(0.806, 2.111, 1.047),
		"PeFeuilles": Vector3(2.759, 0.012, 2.337),
		"PeFleche": Vector3(1.1, 0.22, 0.03),
		"PeFougere": Vector3(1.504, 0.483, 1.35),
		"PeFuts": Vector3(1.365, 0.9, 0.66),
		"PeGardeCorps": Vector3(2.045, 1.143, 0.14),
		"PeGlissiere": Vector3(2.0, 0.72, 0.175),
		"PeGuerite": Vector3(2.4, 2.8, 2.2),
		"PeHalte": Vector3(6.5, 4.5, 3.331),
		"PeHameau": Vector3(34.796, 9.34, 24.884),
		"PeHautesHerbes": Vector3(1.435, 0.661, 1.086),
		"PeHeurtoir": Vector3(0.868, 1.214, 2.2),
		"PeHorloge": Vector3(0.6, 2.92, 0.32),
		"PeIndicateur": Vector3(0.456, 2.88, 0.468),
		"PeLisse": Vector3(2.084, 1.15, 0.138),
		"PeLisseBarriere": Vector3(5.16, 0.2, 0.12),
		"PeLongueVue": Vector3(0.56, 1.57, 0.676),
		"PeMuret": Vector3(1.995, 0.974, 0.414),
		"PeOrientation": Vector3(1.2, 0.89, 1.2),
		"PePalissade": Vector3(2.05, 1.12, 0.14),
		"PePasserelle": Vector3(2.002, 1.55, 1.634),
		"PePiedBarriere": Vector3(0.5, 1.045, 0.5),
		"PePlan": Vector3(1.8, 2.08, 0.502),
		"PePommes": Vector3(2.804, 4.745, 3.007),
		"PePommier": Vector3(4.952, 5.785, 4.889),
		"PePortillonBois": Vector3(1.36, 1.197, 0.093),
		"PePortillonFer": Vector3(1.39, 2.005, 0.08),
		"PePortillonRustique": Vector3(1.386, 1.17, 0.11),
		"PePoteauBeton": Vector3(0.12, 3.212, 0.377),
		"PePoteauBus": Vector3(0.48, 2.69, 0.4),
		"PeProjecteur": Vector3(1.12, 5.021, 0.574),
		"PeRideauFer": Vector3(3.0, 2.9, 0.26),
		"PeRonces": Vector3(2.443, 1.421, 1.529),
		"PeRoseaux": Vector3(1.552, 1.845, 1.245),
		"PeRuche": Vector3(0.55, 1.055, 0.55),
		"PeSapin": Vector3(4.592, 7.95, 4.703),
		"PeSapinLoin": Vector3(3.802, 8.2, 3.657),
		"PeSignal": Vector3(1.4, 4.6, 0.6),
		"PeSouche": Vector3(0.824, 0.478, 0.859),
		"PeTablePique": Vector3(1.8, 0.778, 1.51),
		"PeTroncCouche": Vector3(3.107, 0.732, 0.484),
		"PeVoie": Vector3(2.0, 0.23, 2.4),
		"PeWagon": Vector3(5.62, 3.11, 2.615),
	},
	"sortie.glb": {
		"BancGalerie": Vector3(1.6, 0.44, 0.4),
		"BancVestiaire": Vector3(2.0, 0.445, 0.4),
		"BanquetteHall": Vector3(1.6, 0.44, 0.4),
		"BureauDirection": Vector3(1.6, 0.75, 0.8),
		"Casiers": Vector3(2.77, 1.94, 0.54),
		"ChaiseTissu": Vector3(0.44, 0.932, 0.472),
		"ComptoirPoste": Vector3(2.64, 1.0, 0.66),
		"ComptoirVestiaire": Vector3(0.92, 0.9, 0.52),
		"MoniteurMural": Vector3(0.9, 0.72, 0.152),
		"PlanteArtificielle": Vector3(0.813, 0.95, 0.733),
		"Presentoir": Vector3(0.37, 1.42, 0.5),
		"ProjecteurDiapo": Vector3(0.6, 1.36, 0.655),
		"ProjecteurScene": Vector3(1.02, 1.25, 0.81),
		"PupitreCreme": Vector3(0.91, 1.073, 0.563),
		"TableLiaison": Vector3(1.4, 0.75, 0.7),
		"TerminalLabo": Vector3(1.02, 1.205, 0.62),
	},
	"sous_sol.glb": {
		"ArmoireMetal": Vector3(0.9, 1.9, 0.53),
		"BancAttente": Vector3(1.2, 0.839, 0.412),
		"Bidons": Vector3(0.825, 0.45, 0.39),
		"CaissesReserve": Vector3(0.773, 0.905, 0.747),
		"Chaudiere": Vector3(1.64, 3.0, 2.07),
		"CoffretElectrique": Vector3(0.5, 1.55, 0.225),
		"Etagere260": Vector3(2.6, 2.1, 0.5),
		"Etagere320": Vector3(3.2, 2.1, 0.5),
		"Etagere540": Vector3(5.4, 2.1, 0.5),
		"Extincteur": Vector3(0.176, 0.559, 0.198),
		"Mannequin": Vector3(0.5, 1.94, 0.5),
		"PanneauOutils": Vector3(2.42, 1.02, 0.075),
		"Pompe": Vector3(0.9, 3.0, 1.6),
		"Pupitre": Vector3(0.91, 1.073, 0.563),
		"Servante": Vector3(0.81, 0.87, 0.458),
	},
}

## Modèles demandés mais absents, et noms en double, depuis le dernier oublier() : [fichier, nom].
static var manquants: Array = []
static var doublons: Array = []


static func oublier() -> void:
	manquants.clear()
	doublons.clear()


static func signaler(fichier: String, nom: String) -> void:
	if not manquants.has([fichier, nom]):
		manquants.append([fichier, nom])


static func signaler_doublon(fichier: String, nom: String) -> void:
	if not doublons.has([fichier, nom]):
		doublons.append([fichier, nom])


## Compare un fichier à la liste ; renvoie les défauts en clair (vide : tout va bien).
static func defauts(fichier: String) -> Array:
	var r := []
	var attendus: Dictionary = FICHIERS.get(fichier, {})
	if not ResourceLoader.exists(DOSSIER + fichier):
		return ["%s : fichier absent" % fichier]
	var racine := (load(DOSSIER + fichier) as PackedScene).instantiate()
	var vus := {}
	for n in racine.find_children("*", "MeshInstance3D", true, false):
		var nom := String(n.name)
		if vus.has(nom):
			r.append("%s : « %s » en double" % [fichier, nom])
		vus[nom] = true
		if not attendus.has(nom):
			r.append("%s : « %s » n'est pas dans la liste" % [fichier, nom])
			continue
		var m := (n as MeshInstance3D).mesh
		if m == null or m.get_surface_count() == 0:
			r.append("%s : « %s » est vide" % [fichier, nom])
			continue
		var ecart: Vector3 = (m.get_aabb().size - attendus[nom]).abs()
		if maxf(ecart.x, maxf(ecart.y, ecart.z)) > TOLERANCE:
			r.append("%s : « %s » mesure %s au lieu de %s" % [fichier, nom, m.get_aabb().size.snappedf(0.001), attendus[nom]])
		for s in m.get_surface_count():
			if m.surface_get_material(s) == null:
				r.append("%s : « %s » a une surface sans matériau" % [fichier, nom])
	for nom in attendus:
		if not vus.has(nom):
			r.append("%s : « %s » manque" % [fichier, nom])
	racine.free()
	return r
