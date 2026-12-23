-- oink.industries
-- lua source: addons/kvn_perso/lua/kvn_perso/sh_config.lua




KvnPerso = KvnPerso or {}
local C = {}
KvnPerso.Config = C






C.Prix = 0
C.Devise = "$"

C.Delai = 0
C.DistanceGuichet = 200
C.VersementMairie = true








C.MetiersTenue = { "citoyen", "journaliste", "alcool", "hacker", "afk" }







C.DistanceArmoire = 250



C.AgeMin, C.AgeMax = 18, 55
C.LongueurMin, C.LongueurMax = 2, 16
C.NomCompletMax = 30
C.Gamme = "officielle"









C.Modeles = { M = {}, F = {} }
for _, m in ipairs({
	"models/smalls_civilians/pack2/male/baseballtee/male_01_baseballtee_pm.mdl", "models/smalls_civilians/pack2/male/baseballtee/male_05_baseballtee_pm.mdl", "models/smalls_civilians/pack2/male/baseballtee/male_09_baseballtee_pm.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_02_flannel_pm.mdl", "models/smalls_civilians/pack2/male/flannel/male_06_flannel_pm.mdl", "models/smalls_civilians/pack2/male/flannel/male_08_flannel_pm.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_03_hoodiejeans_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_jeans/male_07_hoodiejeans_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_jeans/male_09_hoodiejeans_pm.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_01_hoodiesweatpants_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_04_hoodiesweatpants_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_sweatpants/male_08_hoodiesweatpants_pm.mdl",
	"models/smalls_civilians/pack2/male/jacket_open/male_02_jacketopen_pm.mdl", "models/smalls_civilians/pack2/male/jacket_open/male_05_jacketopen_pm.mdl", "models/smalls_civilians/pack2/male/jacket_open/male_07_jacketopen_pm.mdl",
	"models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_03_jacketvneck_sweatpants_pm.mdl", "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_06_jacketvneck_sweatpants_pm.mdl", "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_09_jacketvneck_sweatpants_pm.mdl",
	"models/smalls_civilians/pack2/male/leatherjacket/male_01_leather_jacket_pm.mdl", "models/smalls_civilians/pack2/male/leatherjacket/male_04_leather_jacket_pm.mdl", "models/smalls_civilians/pack2/male/leatherjacket/male_06_leather_jacket_pm.mdl",
}) do
	C.Modeles.M[#C.Modeles.M + 1] = { modele = m, peaux = 1 }
end




local function present(m)
	if SERVER then return util.IsValidModel(m) end
	return file.Exists(m, "GAME")
end
for _, m in ipairs({
	"models/smalls_civilians/pack2/female/hoodiezippedjeans/female_02_hoodiezippedjeans_pm.mdl",
	"models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_03_hoodiepulloverjeans_pm.mdl",
}) do
	if present(m) then C.Modeles.F[#C.Modeles.F + 1] = { modele = m, peaux = 1 } end
end







C.ListeNoire = {
	partout = {
		"connard", "connasse", "salope", "salaud", "encule", "enculer", "batard", "pouffiasse", "petasse", "enfoire",
		"tapette", "tafiole", "bougnoul", "youpin", "pedophil", "zoophil", "putain", "merdeux",
		"niquer", "niquetamere", "tamere", "fdp", "ntm", "hitler", "himmler", "goebbels", "nazisme", "jihad", "djihad",
		"terroriste", "porno", "bitch", "fuck", "shit", "nigger", "nigga", "faggot", "whore", "suceur", "branleur",
		"azmor", "pryzen", "kaven",
	},
	mots = {

		"con", "conne", "pute", "bite", "cul", "chier", "merde", "couille", "couilles", "nique", "baise", "baiser",
		"sexe", "anal", "pd", "nazi", "negro", "negre", "moche", "bouffon", "debile", "abruti", "idiot", "cretin",

		"admin", "administrateur", "moderateur", "modo", "staff", "fondateur", "owner", "anonyme", "inconnu",
		"personne", "rien", "test", "joueur", "player", "citoyen", "bot", "null", "nil", "undefined",
		"dieu", "allah", "jesus", "christ", "satan", "lucifer", "diable", "mahomet",

		"macron", "mbappe", "zidane", "ronaldo", "messi", "neymar", "benzema", "griezmann", "sarkozy", "chirac",
		"mitterrand", "melenchon", "zemmour", "lepen", "trump", "obama", "poutine", "putin", "zelensky", "biden",
		"musk", "bezos", "booba", "ninho", "nekfeu", "orelsan", "squeezie", "gotaga", "kameto", "inoxtag",
		"michou", "amixem", "kaaris", "rohff", "gims", "stromae", "shakira", "rihanna", "beyonce", "eminem",
		"kardashian", "einstein", "bonaparte", "mussolini", "staline", "pinochet", "benladen", "escobar",

		"nike", "adidas", "gucci", "prada", "vuitton", "cocacola", "pepsi", "mcdonald", "mcdonalds", "ferrari",
		"lamborghini", "porsche", "bugatti", "peugeot", "renault", "citroen", "tesla", "apple", "google", "amazon",
		"microsoft", "samsung", "nintendo", "playstation", "xbox", "fortnite", "minecraft", "roblox", "discord",
		"twitch", "youtube", "tiktok", "instagram", "facebook", "snapchat", "netflix", "redbull", "heineken",
		"ricard", "marlboro", "lacoste", "decathlon", "carrefour", "auchan",
	},
	couples = {
		{ "Emmanuel", "Macron" }, { "Kylian", "Mbappé" }, { "Zinedine", "Zidane" }, { "Cristiano", "Ronaldo" },
		{ "Lionel", "Messi" }, { "Nicolas", "Sarkozy" }, { "François", "Hollande" }, { "Jacques", "Chirac" },
		{ "Marine", "Le Pen" }, { "Jean-Marie", "Le Pen" }, { "Donald", "Trump" }, { "Barack", "Obama" },
		{ "Vladimir", "Poutine" }, { "Elon", "Musk" }, { "Jeff", "Bezos" }, { "Aya", "Nakamura" },
		{ "Norman", "Thavaud" }, { "Tibo", "Inshape" }, { "Napoléon", "Bonaparte" }, { "Adolf", "Hitler" },
		{ "Pablo", "Escobar" }, { "Tony", "Montana" }, { "Walter", "White" }, { "John", "Wick" },
		{ "Louis", "Vuitton" }, { "Coca", "Cola" }, { "Jean", "Dujardin" }, { "Omar", "Sy" }, { "Kad", "Merad" },
		{ "Gad", "Elmaleh" }, { "Harry", "Potter" }, { "James", "Bond" }, { "Dark", "Vador" }, { "Mario", "Bros" },
		{ "Sherlock", "Holmes" }, { "Lara", "Croft" }, { "Michael", "Jackson" }, { "Bob", "Marley" },
	},
}





C.Prenoms = {
	M = {
		"Julien", "Antoine", "Thomas", "Nicolas", "Maxime", "Alexandre", "Romain", "Guillaume", "Mathieu", "Sébastien",
		"Olivier", "Vincent", "Jérôme", "Benoît", "Damien", "Florian", "Kévin", "Anthony", "Cédric", "Yannick",
		"Loïc", "Hugo", "Lucas", "Théo", "Quentin", "Adrien", "Rémi", "Franck", "Pascal", "Baptiste",
		"Fabien", "Mickaël", "Jonathan", "Valentin", "Pierre", "Jean", "Louis", "Paul", "Marc", "Raphaël",
		"Gaël", "Noé", "Enzo", "Nathan", "Mathis", "Axel", "Victor", "Arthur", "Clément", "Bastien",
		"Jordan", "Joël", "Hervé", "Laurent", "Frédéric", "Christophe", "Yanis", "Sacha", "Jean-Marc", "Jean-Luc",
		"Luca", "Marco", "Matteo", "Lorenzo", "Davide", "Simone", "Giuseppe", "Stefano", "Fabio", "Vincenzo",
		"Pedro", "Tiago", "Rui", "Nuno", "Ricardo", "Miguel", "Diogo", "Rafael", "Filipe", "Jorge",
		"Javier", "Pablo", "Sergio", "Diego", "Carlos", "Manuel", "Alberto", "Fernando", "Enrique", "Ignacio",
		"Karim", "Mehdi", "Yacine", "Sofiane", "Nabil", "Samir", "Rachid", "Mourad", "Bilal", "Amine",
		"Walid", "Hicham", "Khalid", "Youssef", "Omar", "Ilyes", "Farid", "Reda", "Anis", "Nassim",
		"Moussa", "Mamadou", "Ibrahima", "Ousmane", "Abdoulaye", "Seydou", "Cheikh", "Amadou", "Kofi", "Yao",
		"Andrei", "Mihai", "Bogdan", "Vlad", "Marius", "Piotr", "Tomasz", "Pawel", "Jakub", "Marek",
		"Dmitri", "Ivan", "Pavel", "Oleg", "Igor", "Artem", "Anton", "Minh", "Kenji", "Emre",
	},
	F = {
		"Claire", "Julie", "Camille", "Émilie", "Céline", "Aurélie", "Sandrine", "Nathalie", "Stéphanie", "Laura",
		"Manon", "Pauline", "Marion", "Sarah", "Élodie", "Audrey", "Mélanie", "Chloé", "Léa", "Anaïs",
		"Justine", "Charlotte", "Valérie", "Isabelle", "Sophie", "Virginie", "Delphine", "Caroline", "Margaux", "Lucie",
		"Morgane", "Laetitia", "Coralie", "Amandine", "Marie", "Anne", "Louise", "Jeanne", "Hélène", "Élise",
		"Cécile", "Emma", "Jade", "Inès", "Zoé", "Clara", "Lola", "Maëlle", "Juliette", "Agathe",
		"Romane", "Mathilde", "Giulia", "Sofia", "Francesca", "Chiara", "Martina", "Valentina", "Alessia", "Elena",
		"Federica", "Silvia", "Paola", "Serena", "Giorgia", "Ana", "Joana", "Catarina", "Beatriz", "Mariana",
		"Rita", "Carla", "Filipa", "Marta", "Raquel", "Teresa", "Leonor", "Carmen", "Paula", "Andrea",
		"Cristina", "Nuria", "Alba", "Irene", "Pilar", "Natalia", "Lorena", "Marina", "Nadia", "Samira",
		"Leïla", "Yasmina", "Sonia", "Amina", "Fatima", "Karima", "Nora", "Myriam", "Lina", "Salma",
		"Rania", "Imane", "Houda", "Farah", "Meriem", "Kenza", "Djamila", "Soraya", "Nawel", "Sabrina",
		"Aminata", "Fatou", "Mariam", "Awa", "Aïssatou", "Ioana", "Andreea", "Alina", "Roxana", "Bianca",
		"Irina", "Anna", "Magdalena", "Ewa", "Zofia", "Anastasia", "Olga", "Svetlana", "Tatiana", "Daria",
	},
}
C.Noms = {
	"Martin", "Bernard", "Dubois", "Durand", "Lefebvre", "Moreau", "Laurent", "Simon", "Michel", "Garnier",
	"Faure", "Rousseau", "Blanc", "Guérin", "Muller", "Henry", "Roussel", "Perrin", "Morin", "Mathieu",
	"Clément", "Gauthier", "Dumont", "Fontaine", "Chevalier", "Robin", "Masson", "Marchal", "Lambert", "Bonnet",
	"Girard", "Mercier", "Dupuis", "Lemaire", "Brunet", "Carpentier", "Leclerc", "Vidal", "Caron", "Picard",
	"Renard", "Aubert", "Barbier", "Hubert", "Colin", "Arnaud", "Lacroix", "Joly", "Gaillard", "Royer",
	"Charpentier", "Le Gall", "Tessier", "Besnard", "Vasseur", "Leroux", "Bouvier", "Maillard", "Poirier", "Dupont",
	"Petit", "Roux", "David", "Bertrand", "Morel", "Fournier", "Giraud", "Lefèvre", "Boyer", "Rolland",
	"Deschamps", "Marchand", "Lebrun", "Delmas", "Moretti", "Rinaldi", "Russo", "Esposito", "Romano", "Colombo",
	"Ricci", "Marino", "Greco", "Gallo", "Conti", "De Luca", "Mancini", "Costa", "Giordano", "Rizzo",
	"Lombardi", "Barbieri", "Santoro", "Caruso", "Leone", "Vitale", "Coppola", "Bianchi", "Orlando", "Silva",
	"Santos", "Pereira", "Oliveira", "Rodrigues", "Martins", "Sousa", "Fernandes", "Gomes", "Lopes", "Marques",
	"Alves", "Almeida", "Ribeiro", "Pinto", "Carvalho", "Teixeira", "Moreira", "Correia", "Mendes", "Nunes",
	"Soares", "Vieira", "Monteiro", "Cardoso", "Rocha", "Neves", "Gonçalves", "Machado", "Tavares", "Dias",
	"Garcia", "Martinez", "Lopez", "Sanchez", "Gonzalez", "Rodriguez", "Fernandez", "Perez", "Gomez", "Jimenez",
	"Ruiz", "Hernandez", "Diaz", "Moreno", "Alvarez", "Romero", "Alonso", "Navarro", "Torres", "Ramirez",
	"Serrano", "Molina", "Morales", "Ortega", "Delgado", "Castro", "Rubio", "Medina", "Castillo", "Guerrero",
	"Benali", "Haddad", "Mansouri", "Belkacem", "Bouzid", "Amrani", "Cherif", "Brahimi", "Saïdi", "Meziane",
	"Ziani", "Hamidi", "Khelifi", "Rahmani", "Toumi", "Ouali", "Bouaziz", "El Idrissi", "Benjelloun", "Alaoui",
	"Tazi", "Bennani", "Berrada", "El Amrani", "Ben Salah", "Trabelsi", "Gharbi", "Hammami", "Sassi", "Kaci",
	"Aït Ahmed", "Boudiaf", "Larbi", "Messaoudi", "Slimani", "Taleb", "Diallo", "Traoré", "Diop", "Ndiaye",
	"Camara", "Keita", "Coulibaly", "Konaté", "Touré", "Sow", "Cissé", "Kouassi", "Koné", "Mendy",
	"Sylla", "Fofana", "Bamba", "Doumbia", "Sissoko", "Gueye", "Faye", "Sarr", "Diouf", "Nguyen",
	"Tran", "Pham", "Yilmaz", "Kaya", "Demir", "Öztürk", "Nowak", "Wojcik", "Mazur", "Popescu",
	"Ionescu", "Popa", "Dumitru", "Stoica", "Ciobanu", "Rusu", "Munteanu", "Kovalenko", "Bondarenko", "Melnyk",
	{ "Kowalski", "Kowalska" }, { "Wisniewski", "Wisniewska" }, { "Kaminski", "Kaminska" }, { "Zielinski", "Zielinska" },
	{ "Ivanov", "Ivanova" }, { "Petrov", "Petrova" }, { "Smirnov", "Smirnova" }, { "Volkov", "Volkova" },
	{ "Sokolov", "Sokolova" }, { "Morozov", "Morozova" }, { "Orlov", "Orlova" },
}




C.Villes = {
	kaven = { poids = 15, "Kaven" },
	france = { poids = 60,
		"Paris", "Marseille", "Lyon", "Toulouse", "Nice", "Nantes", "Strasbourg", "Montpellier", "Bordeaux", "Lille",
		"Rennes", "Reims", "Le Havre", "Saint-Étienne", "Toulon", "Grenoble", "Dijon", "Angers", "Nîmes", "Villeurbanne",
		"Clermont-Ferrand", "Le Mans", "Aix-en-Provence", "Brest", "Tours", "Amiens", "Limoges", "Annecy", "Perpignan",
		"Metz", "Besançon", "Orléans", "Rouen", "Mulhouse", "Caen", "Nancy", "Argenteuil", "Montreuil", "Saint-Denis",
		"Roubaix", "Tourcoing", "Avignon", "Poitiers", "Pau", "La Rochelle", "Calais", "Cannes", "Bayonne", "Ajaccio",
		"Bastia", "Colmar", "Valence", "Chambéry", "Lorient", "Quimper", "Troyes", "Béziers", "Nanterre", "Créteil",
		"Dunkerque", "Cayenne", "Fort-de-France", "Pointe-à-Pitre", "Saint-Pierre", "Nouméa", "Papeete",
	},
	ailleurs = { poids = 25,
		"Bruxelles", "Liège", "Charleroi", "Genève", "Lausanne", "Luxembourg", "Montréal", "Québec", "Casablanca",
		"Rabat", "Marrakech", "Fès", "Tanger", "Alger", "Oran", "Constantine", "Tunis", "Sfax", "Sousse", "Dakar",
		"Bamako", "Abidjan", "Kinshasa", "Douala", "Yaoundé", "Conakry", "Lisbonne", "Porto", "Braga", "Madrid",
		"Barcelone", "Séville", "Naples", "Milan", "Turin", "Rome", "Palerme", "Varsovie", "Cracovie", "Bucarest",
		"Istanbul", "Ankara", "Hanoï", "Beyrouth", "Port-au-Prince",
	},
}


C.Tailles = { M = { 1.77, 0.07, 1.62, 1.97 }, F = { 1.64, 0.06, 1.52, 1.83 } }






C.AtlasPack = {
	"models/smalls_civilians/pack2/male/baseballtee/male_01_baseballtee_pm.mdl",
	"models/smalls_civilians/pack2/male/baseballtee/male_05_baseballtee_pm.mdl",
	"models/smalls_civilians/pack2/male/baseballtee/male_09_baseballtee_pm.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_02_flannel_pm.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_06_flannel_pm.mdl",
	"models/smalls_civilians/pack2/male/flannel/male_08_flannel_pm.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_03_hoodiejeans_pm.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_07_hoodiejeans_pm.mdl",
	"models/smalls_civilians/pack2/male/hoodie_jeans/male_09_hoodiejeans_pm.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_01_hoodiesweatpants_pm.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_04_hoodiesweatpants_pm.mdl",
	"models/smalls_civilians/pack2/male/hoodie_sweatpants/male_08_hoodiesweatpants_pm.mdl",
	"models/smalls_civilians/pack2/male/jacket_open/male_02_jacketopen_pm.mdl",
	"models/smalls_civilians/pack2/male/jacket_open/male_05_jacketopen_pm.mdl",
	"models/smalls_civilians/pack2/male/jacket_open/male_07_jacketopen_pm.mdl",
	"models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_03_jacketvneck_sweatpants_pm.mdl",
	"models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_06_jacketvneck_sweatpants_pm.mdl",
	"models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_09_jacketvneck_sweatpants_pm.mdl",
	"models/smalls_civilians/pack2/male/leatherjacket/male_01_leather_jacket_pm.mdl",
	"models/smalls_civilians/pack2/male/leatherjacket/male_04_leather_jacket_pm.mdl",
	"models/smalls_civilians/pack2/male/leatherjacket/male_06_leather_jacket_pm.mdl",
	"models/smalls_civilians/pack2/female/hoodiezippedjeans/female_02_hoodiezippedjeans_pm.mdl",
	"models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_03_hoodiepulloverjeans_pm.mdl",
}




KvnPerso.OP = {

	PRET = 1, VERIFIER = 2, CREER = 3, OUVERT = 4, FINI = 5, ANNULER = 6, GUICHET = 7, ERREUR = 8,

	DONNEES = 20, OUVRIR = 21, VERIF = 22, CREE = 23, REFUS = 24, FERMER = 25,
}




function KvnPerso.Devise()
	local n = KvnNotif and KvnNotif.Config
	return (n and isstring(n.Devise) and n.Devise ~= "") and n.Devise or C.Devise
end


function KvnPerso.Argent(n)
	n = math.floor(math.abs(tonumber(n) or 0))
	local t = string.reverse((string.gsub(string.reverse(tostring(n)), "(%d%d%d)", "%1 ")))
	return (string.gsub(t, "^ ", "")) .. " " .. KvnPerso.Devise()
end

