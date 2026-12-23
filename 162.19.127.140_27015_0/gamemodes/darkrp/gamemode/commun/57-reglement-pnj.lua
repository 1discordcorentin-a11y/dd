-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/57-reglement-pnj.lua

























KAVEN.Terminal = KAVEN.Terminal or {}

KAVEN.Terminal.Reglement = {
	version = "Règlement v2.41 du 22/12/2026",
	aValider = true,
	lien = "https://kavenrp.fr/reglement",

	regles = {
		{ groupe = "Le jeu de rôle", cartes = {
			{ titre = "Freekill", etiquette = "art. 2.1",
				texte = "Tu ne tues personne sans raison RP. Son métier, son apparence ou le fait qu'il soit criminel ne sont pas des raisons. Tirer dans le tas pendant une fusillade non plus." },
			{ titre = "FearRP", etiquette = "art. 2.2",

				texte = "Une arme pointée sur toi à moins de dix mètres : tu obéis. Tu ne dégaines pas, tu ne fuis pas, tu ne montes pas en voiture. Tu peux réagir s'il te perd de vue, ou si un allié armé est déjà sur lui. Un convoyeur du Brinks dans son fourgon blindé fermé à clé n'y est pas soumis.",
				fort = { "moins de dix mètres", "fourgon blindé fermé à clé" } },
			{ titre = "NLR", etiquette = "art. 2.3 et 2.4",
				texte = "Quand tu meurs, tu oublies toute la scène. Tu ne reviens pas sur place tant qu'un de ses participants y est encore, même juste pour regarder. Et tu ne te venges pas sans nouvelle raison RP.",
				fort = { "toute la scène" } },


			{ titre = "Sommations", etiquette = "art. 3.1",
				texte = "Trois sommations claires, à la voix ou par écrit, avant de tirer, avec 3 secondes entre chaque. Sauf si on te tire dessus, ou sur un de tes alliés. Le Tueur à gages n'en fait pas pour exécuter la cible de son contrat.",
				fort = { "Trois sommations claires", "3 secondes entre chaque" } },
		} },
		{ groupe = "Autour d'une scène", cartes = {

			{ titre = "Zones sûres", etiquette = "art. 2.8, 3.4 et 3.9",
				texte = "Le spawn de la mairie est une zone sûre : aucun tir, aucun braquage, aucune prise d'otage. Tuer ou camper à la sortie du spawn est interdit. Poursuivi, tu ne t'y réfugies pas.",
				fort = { "zone sûre" } },
			{ titre = "AFK", etiquette = "art. 2.7",
				texte = "On ne tue pas, on ne braque pas, on ne vole pas un joueur AFK. Laisser tourner tes imprimantes en AFK plus de dix minutes est interdit.",
				fort = { "plus de dix minutes" } },
			{ titre = "Metagaming", etiquette = "art. 2.5",
				texte = "Ton perso ne sait que ce qu'il a vécu en jeu. Discord, stream, tableau des scores, killfeed, nom au-dessus de la tête : tout ça n'existe pas pour lui." },
			{ titre = "Pendant une scène", etiquette = "art. 3.2",
				texte = "Pas de soin, pas de kevlar, pas de changement de métier, pas de construction. Et tu ne ranges pas ton arme." },

			{ titre = "Bunny hop", etiquette = "art. 3.7",
				texte = "Pendant une fusillade, tu n'enchaînes pas les sauts pour éviter les balles et tu ne sautes pas en tirant. Le reste du temps, sauter pour te déplacer est toléré.",
				fort = { "Pendant une fusillade" } },
			{ titre = "Contre-braquage", etiquette = "art. 5.6",
				texte = "Interdit. On n'attaque pas des braqueurs et on ne prend pas leur butin, ni pendant leur braquage, ni pendant leur fuite.",
				fort = { "Interdit" } },
		} },
		{ groupe = "Métiers, police et sanctions", cartes = {
			{ titre = "Métiers légaux", etiquette = "art. 9.1 et 9.12",
				texte = "En Citoyen, rien d'illégal : ni braquage, ni vol, ni crochetage, ni racket, ni enlèvement, ni trafic. Les autres métiers légaux et de farm légal ne braquent personne. Pour ça, prends un métier criminel. Te défendre reste permis.",
				fort = { "rien d'illégal" } },
			{ titre = "Armes et métier", etiquette = "chapitre 9",
				texte = "Tu ne sors que les armes que ton métier autorise, d'où qu'elles viennent : vendeur d'armes, boutique, carte. Les outils de ton métier sont toujours permis. Regarde la liste par métier.",
				fort = { "que ton métier autorise" } },




			{ titre = "Police en ville", etiquette = "chapitres 4 à 7",
				texte = "Il faut des policiers en service : 1 pour un cambriolage ou un racket, 2 pour un braquage ou une prise d'otage, 3 pour la banque et le coffre de la mairie. Pas de minimum de criminels : tu peux agir seul. Mais 5 au plus pour un braquage, une prise d'otage ou toute grosse scène du même genre. On ne tase pas quelqu'un qui tient un otage en joue.",
				fort = { "1 pour un cambriolage ou un racket", "2 pour un braquage ou une prise d'otage", "3 pour la banque et le coffre de la mairie", "5 au plus" } },
			{ titre = "Warns", etiquette = "chapitre 11",
				texte = "Chaque faute te coûte un warn, et mentir au staff en est une. Dès 3 warns, c'est un ban. Un warn s'efface après 2 mois sans sanction. Triche ou script : ban définitif direct.",
				fort = { "Dès 3 warns, c'est un ban", "ban définitif direct" } },
		} },
	},

	armes = {
		{ metiers = { "Tous les métiers" },
			permises = "Selon ton métier (voir ci-dessous)",
			dotation = { "Mains", "Poings", "Clés", "Carte d'identité" },
			achat = { "Balles de pistolet", "Balles de .357", "Cartouches", "Balles de mitraillette", "Balles de fusil", "Balles de sniper" },
			note = "Les munitions sont en vente à tous dans le F4. Les armes s'achètent au Vendeur d'armes ; quand aucun n'est en ville, l'armurier PNJ vend les mêmes, 25 % plus cher. Les armes permanentes de la boutique arrivent dans tous les métiers, mais une arme que ton métier n'autorise pas reste rangée. Aucun permis d'arme n'est demandé. Nouveau en ville : tu ne peux pas tirer pendant tes 30 premières minutes de jeu." },
		{ categorie = "Légal", metiers = { "Vendeur d'armes" },
			permises = "Arme de poing au plus",
			achat = { "Beretta", "Glock-18", "USP-S", "Desert Eagle", "Sawed-Off", "Nova", "XM1014", "MAC-10", "MP9", "MP7", "FAMAS", "AK-47", "M4A1-S", "Scout", "AWP", "Marteau de braqueur", "Téléphone du receleur", "Crochet", "Keypad Cracker", "Corde", "Lien élastique", "Sac de braqueur", "Gilet pare-balles léger (100)", "Gilet pare-balles moyen (150)", "Gilet pare-balles lourd (250)" },
			note = "Tu es le seul à acheter des armes dans le F4, pour les revendre. Sur toi, une arme de poing au plus. Boutique ouverte au public dans les dix minutes après la prise du métier, marge de 40 % maximum, pas de vente aux deux camps pendant une guerre. Métier légal : tu ne braques personne." },

		{ categorie = "Légal", metiers = { "Banquier" },
			permises = "Arme de poing au plus",
			note = "Métier légal : tu ne braques personne. Ton arme de poing sert à défendre la banque et toi-même." },
		{ categorie = "Légal", metiers = { "Citoyen", "Cuisinier", "Gérant du casino", "Journaliste", "Organisateur de combats" },
			permises = "Arme blanche.",
			dotation = { "Journaliste : Caméra de reportage, Tablette", "Organisateur de combats : Mégaphone", "Citoyen, Cuisinier, Gérant du casino : rien" },
			note = "Métier légal : tu ne braques personne. En Citoyen, rien d'illégal du tout. Te défendre reste permis." },
		{ categorie = "Farm légal", metiers = { "Mineur", "Foreur de pétrole", "Vendeur de smoothies", "Mineur de bitcoin" },
			permises = "Arme blanche.",
			dotation = { "Mineur : Pioche, Outil de construction", "Vendeur de smoothies : Couteau à fruits", "Foreur de pétrole, Mineur de bitcoin : rien" },
			note = "Farm légal : tu ne braques personne. Te défendre reste permis." },
		{ categorie = "Farm illégal", metiers = { "Fabricant de meth", "Fabricant d'alcool" },
			permises = "Toutes les armes",
			note = "Ta production ne se fait jamais dans une zone sûre." },
		{ categorie = "Farm illégal", metiers = { "Fabricant de weed" },
			permises = "Toutes les armes",
			dotation = { "Tablette", "Câble", "Arrosoir" },
			note = "Ta tablette (clic droit) livre tout le matériel. La police est prévenue à chaque vente.",
			aConfirmer = "métier absent du tableau du règlement ; les noms de ses trois outils sont à vérifier en jeu (points 2 et 9)" },
		{ categorie = "Criminels", metiers = { "Parrain", "Chef yakuza", "Chef bloodz", "Chef cripz" },
			permises = "Toutes les armes",
			dotation = { "Matraque d'assommage" },
			note = "Crochet et keypad cracker : chez le Vendeur d'armes ou à la boutique (le crochet aussi chez le Ferrailleur). Racket : arme en main, vise et appuie sur G, avec au moins un policier en service. Niveau 5." },
		{ categorie = "Criminels", metiers = { "Mafieux", "Yakuza", "Bloodz", "Cripz", "Tueur à gages" },
			permises = "Toutes les armes",
			note = "Tu démarres sans arme : passe voir le Vendeur d'armes. Gangs : racket avec G, arme en main, au moins un policier en service. Le Tueur à gages est un métier VIP : il n'exécute que la cible d'un contrat qu'il a accepté, sans sommations." },
		{ categorie = "Criminels", metiers = { "Hacker" },
			permises = "Toutes les armes",
			dotation = { "PC portable" },
			achat = { "PC portable" },
			note = "Carte Black, 2 places. Ton PC se saisit à la fouille : tu le rachètes au F4 si tu ne l'as plus, sinon il revient 15 minutes après.",
			aConfirmer = "métier absent du tableau du règlement (point 2)" },
		{ categorie = "Service public", metiers = { "Médecin" },
			permises = "Aucune arme",
			dotation = { "Trousse de soins", "Défibrillateur" },
			note = "Pas de participation à un braquage. Soin facturé 5 000 $ maximum. On ne tire pas sur un médecin qui soigne." },
		{ categorie = "Service public", metiers = { "Pompier" },
			permises = "À confirmer",
			dotation = { "Extincteur", "Hache" },
			note = "La lance à incendie se prend à l'arrière du fourgon.",
			aConfirmer = "métier absent du tableau du règlement : « aucune arme » comme le dit sa fiche, ou « arme blanche au plus » comme tous les autres métiers ? (point 2)" },
		{ categorie = "Service public", metiers = { "URSSAF" },
			permises = "Arme de poing au plus",
			dotation = { "Porte-bloc URSSAF" },
			note = "Métier VIP. Une vraie scène RP avant de sanctionner, jamais de contrôle à la chaîne. Tu ne saisis pas, tu verbalises." },
		{ categorie = "Service public", metiers = { "Chauffeur de bus", "Éboueur" },
			permises = "Arme blanche.",
			dotation = { "Éboueur : Aspirateur à déchets", "Chauffeur de bus : rien" } },
		{ categorie = "Gouvernement", metiers = { "Maire" },
			permises = "Arme de poing au plus",
			dotation = { "Mégaphone" },
			note = "Tes lois restent RP : pas de légalisation du meurtre, du vol, des imprimantes, de la drogue ni des braquages. Niveau 8." },
		{ categorie = "Gouvernement", metiers = { "Garde du maire" },
			permises = "Arme de poing (en dictature, le fusil d'assaut de ta dotation en plus)",
			dotation = { "USP-S (démocratie)", "M4A1-S (dictature)", "Matraque électrique", "Menottes", "Taser", "Badge" },
			note = "Pas de maire, pas de garde. Le jeu te donne l'USP-S en démocratie et l'échange contre la M4A1-S en dictature. Ces armes ne se jettent pas et disparaissent à ta mort. Niveau 6.",
			aConfirmer = "le règlement dit le fusil d'assaut « en plus », le jeu l'échange contre l'USP-S ; le nom du badge est à vérifier en jeu (points 3 et 9)" },


		{ categorie = "Police", metiers = { "Gendarme", (KvnPolice and KvnPolice.Config and KvnPolice.Config.NomsMetiers.commissaire) or "Commissaire" },
			permises = "Armes du métier seulement",
			dotation = { "1 arme à feu de l'armurerie", "Taser", "Bélier", "Carte de gendarmerie", "Menottes", "Carnet d'amendes", "Radar", "Jumelles" },
			note = "Seulement les armes fournies par ton métier, prises à l'armurerie : rien d'acheté (vendeur d'armes, boutique), rien de ramassé. Une seule arme à feu en plus du pistolet ; pour en changer, passe à l'armurerie. Les grades débloquent une arme : USP-S (Gendarme adjoint volontaire), UMP-45 (Gendarme), MP5-SD (Maréchal des logis-chef), Nova (Major), FAMAS (Aspirant), M4A4 (Lieutenant), Five-seveN (Commandant), AUG et Desert Eagle (Lieutenant-colonel), M4A1-S (Colonel). Le chef de la gendarmerie a tout le catalogue." },


		{ categorie = "Police", metiers = { "PSIG" },
			permises = "Armes du métier seulement",
			dotation = { "1 arme à feu de l'armurerie", "Bouclier léger", "Herse", "Tablette du drone", "Taser", "Bélier", "Carte de gendarmerie", "Menottes", "Carnet d'amendes", "Radar", "Jumelles" },
			note = "Comme tout gendarme : seulement les armes de ton métier, une seule arme à feu en plus du pistolet. La M4A4 dès l'entrée, en plus des armes de ton grade. Tu patrouilles, et quand ça dépasse, tu demandes le GIGN au F2. À partir d'Aspirant, sur la liste du commandement." },
		{ categorie = "Police", metiers = { "BAC" },
			permises = "Armes du métier seulement",
			dotation = { "1 arme de poing de l'armurerie", "Taser", "Bélier", "Carte de gendarmerie", "Menottes", "Carnet d'amendes", "Radar" },
			note = "Seulement les armes de ton métier : rien d'acheté, rien de ramassé. En civil, sous un faux nom. À partir d'Aspirant. Armurerie : armes de poing seulement, USP-S par défaut, Five-seveN dès Commandant, Desert Eagle dès Lieutenant-colonel." },
		{ categorie = "Police", metiers = { "GIGN" },
			permises = "Armes du métier seulement",
			dotation = { "1 arme à feu du kit de ta spécialité", "Grenades de ta spécialité", "Taser", "Bélier", "Carte de gendarmerie", "Menottes", "Carnet d'amendes", "Radar", "Jumelles", "Tablette du drone", "Mallette PTS" },
			note = "Seulement les armes du kit de ta spécialité : rien d'acheté, rien de ramassé. Pas de patrouille : tu ne sors que pour une intervention (braquage, prise d'otage, appel de la police). À partir de Lieutenant, sur candidature au Discord (salon wl-gign). Au-dessus de l'unité, son commandant, sur la liste du staff. Assaut : M4A1-S (M4A4 dès Lieutenant), USP-S (Five-seveN dès Commandant), 2 grenades flash, 2 fumigènes. Tireur d'élite : AWP, Five-seveN, 2 fumigènes. Brécheur : M3 (XM1014 dès Lieutenant), USP-S, Bouclier, 3 grenades flash. Médecin : MP5-SD, USP-S, Trousse de soins, Défibrillateur, 2 fumigènes." },
		{ categorie = "Police", metiers = { "Chasseur de primes" },
			permises = "Toutes les armes",
			dotation = { "R8", "Menottes", "Taser", "Bélier" },
			note = "Métier VIP. Tes menottes, ton taser et ton bélier n'agissent que sur la cible d'une prime ouverte. Tu ne chasses que les cibles d'un avis de recherche, tu les ramènes menottées au geôlier, et tu ne les abats qu'en légitime défense." },
		{ categorie = "Police", metiers = { "Agent de sécurité" },
			permises = "Toutes les armes",
			dotation = { "P250", "Matraque électrique", "Détecteur de métaux" },
			note = "Tu n'es pas la police : tu ne peux arrêter personne. Niveau 8." },
		{ categorie = "Police", metiers = { "Brinks" },
			permises = "Toutes les armes",
			dotation = { "Five-seveN", "Nova" },
			note = "Métier privé : tu portes une arme, mais tu n'arrêtes personne. Dans le fourgon blindé fermé à clé, tu n'es pas soumis au FearRP. Niveau 5." },
		{ categorie = "Famille", metiers = { "Mocro Mafia", "Famille Mache", "Poire Family", "Ladepop", "La Marabunta", "Famille Ledoux" },
			permises = "Toutes les armes",
			dotation = { "Crochet", "Keypad Cracker" },
			note = "Familles sur liste blanche. Le métier ne donne aucune arme à feu. Le crochet n'ouvre pas les fading doors." },
		{ categorie = "Famille", metiers = { "Les Jackson" },
			permises = "Toutes les armes",
			note = "Familles sur liste blanche. Le métier ne donne aucune arme.",
			aConfirmer = "Les Jackson : absents du tableau du règlement (point 2)" },
	},
	pied = "Les outils de ton métier sont toujours permis. Une arme que ton métier n'autorise pas reste rangée, d'où qu'elle vienne."
}

