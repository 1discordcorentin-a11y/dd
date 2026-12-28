-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/devlog/shared/config.lua
Aeris.Devlog.Config = {
	Commands = {
		["!nouveautes"] = true,
		["!nouveautés"] = true,
		["!devlog"] = true,
	},

	Folder = "aeris/devlog/",
	Columns = 4,
	Rows = 7,
	FramesPerSecond = 8,

	Pages = {
		{
			title = "Hauteciel",
			date = "27 décembre 2026",
			file = "hauteciel.jpg",
			text = "Une grande ville au-dessus des nuages, avec boutiques, arènes et 12 logements à louer. Prends le "
				.. "taxi volant au centre pour rejoindre les étages, ou saute dans le cratère : la chute ne fait pas mal.",
		},
		{
			title = "Mini-events",
			date = "27 décembre 2026",
			file = "mini_events.jpg",
			text = "Alpha à battre, pluie de météorites, colis de la Team Rocket ou Magicarpe doré : un event se lance "
				.. "toutes les 25 à 45 min s'il y a assez de joueurs. Suis le repère à l'écran pour y aller.",
		},
		{
			title = "Quêtes secondaires",
			date = "27 décembre 2026",
			file = "quetes.jpg",
			text = "En dresseur, cherche les points d'exclamation sur la carte : quatre habitants te prêtent leur matériel. "
				.. "Ta première réussite de chaque quête donne un objet introuvable en magasin.",
		},
		{
			title = "Rangers",
			date = "27 décembre 2026",
			file = "rangers.jpg",
			text = "Tes 3 missions du jour se prennent et se rendent auprès d'un Ranger, près de chaque Centre Pokémon. "
				.. "Tape !missions ou appuie sur F9 pour trouver le plus proche.",
		},
		{
			title = "Évolution",
			date = "27 décembre 2026",
			file = "evolution.jpg",
			text = "Faire évoluer ton Pokémon lance une vraie cinématique, que les joueurs autour voient aussi. "
				.. "Tu veux aller plus vite ? Appuie sur Espace pour la passer.",
		},
		{
			title = "Nouveaux Pokémon",
			date = "27 décembre 2026",
			file = "nouveaux_pokemon.jpg",
			text = "Caninos, Blizzi, Poichigeon, Khélocrok, Charibari et Duralugon se débloquent au PC. Fais évoluer "
				.. "Minisange pour obtenir Bleuseille, puis Corvaillus.",
		},
		{
			title = "Nouveaux dresseurs",
			date = "26 décembre 2026",
			file = "dresseurs.jpg",
			text = "Les dresseurs prennent le style de Légendes Z-A : règle ton visage, choisis ta coupe, tes couleurs et tes "
				.. "vêtements pièce par pièce. Le vendeur de tenues et le coiffeur ont de nouveaux articles.",
		},
		{
			title = "Attaques Z-A",
			date = "26 décembre 2026",
			file = "attaques.jpg",
			text = "19 attaques ont de nouveaux effets et 14 nouvelles arrivent dans l'arbre. Débloque Surf au niveau 30 et "
				.. "Ultralaser au niveau 50.",
		},
		{
			title = "Verrou et esquive",
			date = "26 décembre 2026",
			file = "verrouillage.jpg",
			text = "En Pokémon, clic droit sur un ennemi pour le verrouiller : tes attaques le suivent. Appuie sur X pour "
				.. "esquiver. Une esquive au bon moment rend l'attaquant vulnérable 2 s : il subit 25 % de dégâts en plus.",
		},
		{
			title = "Porter un Pokémon",
			date = "26 décembre 2026",
			file = "porter.jpg",
			text = "Interagis avec un petit Pokémon pour le prendre dans tes bras : 0,8 m et 20 kg au plus. Clic gauche pour "
				.. "le lancer, clic droit pour le poser.",
		},
		{
			title = "Tatoueur",
			date = "26 décembre 2026",
			file = "tatoueur.jpg",
			text = "Tatouages, cicatrices et peintures : 18 motifs à placer où tu veux, 6 au plus. 2 500 $ par "
				.. "tatouage, 1 000 $ pour en retirer un.",
		},
		{
			title = "Créer un Pokémon",
			date = "26 décembre 2026",
			file = "creation_pokemon.jpg",
			text = "L'écran de création est refait : parcours les 27 Pokémon en 3D, cherche par nom, filtre par type Eau, Feu "
				.. "ou Plante et donne un surnom si tu veux.",
		},
		{
			title = "La météo compte",
			date = "25 décembre 2026",
			file = "meteo.jpg",
			text = "La pluie attire les poissons rares, la neige ralentit la marche, l'orage renforce les attaques "
				.. "Électrik et le brouillard les attaques Spectre. Quand il neige, le sol se couvre peu à peu.",
		},
		{
			title = "Appli Météo",
			date = "25 décembre 2026",
			file = "appli_meteo.jpg",
			text = "Ouvre l'appli Météo de ton Motisma : tu vois le temps qu'il fait, ce que ça change pour toi et "
				.. "les prochains biomes touchés.",
		},
		{
			title = "Attaque de base",
			date = "25 décembre 2026",
			file = "attaque_base.jpg",
			text = "En Pokémon, appuie sur R pour choisir l'attaque de base, puis frappe au clic gauche. Garde le clic "
				.. "enfoncé pour enchaîner les coups.",
		},
		{
			title = "Donjons",
			date = "24 décembre 2026",
			file = "donjons.jpg",
			text = "Quatre donjons de trois salles t'attendent : au volcan, dans les neiges, le désert et la roche. "
				.. "Bats les Pokémon pour ouvrir le passage, évite les pièges, puis affronte le boss.",
		},
		{
			title = "Vol amélioré",
			date = "24 décembre 2026",
			file = "vol.jpg",
			text = "Traînées au bout des ailes, poussière au décollage, éclaboussures au ras de l'eau : le vol des "
				.. "Pokémon donne enfin une vraie sensation de vitesse.",
		},
		{
			title = "Groupes",
			date = "24 décembre 2026",
			file = "groupe.jpg",
			text = "Interagis avec un joueur pour l'inviter dans ton groupe, jusqu'à 10 membres. Leurs PV s'affichent "
				.. "à l'écran et vous ne pouvez plus vous blesser. Tape !groupe pour le gérer.",
		},
		{
			title = "Roucoo",
			date = "24 décembre 2026",
			file = "roucoo.jpg",
			text = "Le réseau social d'Aeris arrive sur ton Motisma : publie tes photos, partage des stories de 24 h "
				.. "et suis tes amis.",
		},
		{
			title = "Nouveaux coffres",
			date = "24 décembre 2026",
			file = "coffres.jpg",
			text = "Les coffres changent d'allure selon le biome et existent en quatre raretés : commun, rare, épique "
				.. "et légendaire. Plus c'est rare, plus le butin est gros.",
		},
	},
}

