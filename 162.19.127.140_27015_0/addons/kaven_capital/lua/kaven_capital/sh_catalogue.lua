-- oink.industries
-- lua source: addons/kaven_capital/lua/kaven_capital/sh_catalogue.lua

















































local KC = KavenCapital


KC.Matieres = {
    cafe         = { nom = "Café" },
    alcool       = { nom = "Alcools" },
    alimentaire  = { nom = "Alimentaire" },
    marchandises = { nom = "Marchandises" },
    carburant    = { nom = "Carburant" },
    ["or"]       = { nom = "Or" },
    pieces       = { nom = "Pièces auto" },
    linge        = { nom = "Linge" },
    minerai      = { nom = "Minerai" },
    vehicules    = { nom = "Véhicules neufs" },
    materiaux    = { nom = "Matériaux" },
    gastronomie  = { nom = "Grands crus et épicerie fine" },
}


KC.NomsFamilles = {
    restauration = "Cafés et restaurants", alimentaire = "Alimentation", jeune = "Lieux où sortent les jeunes",
    nuit = "Vie nocturne", alcool = "Bars et boîtes", commerce = "Commerces", braquage = "Commerces exposés",
    vehicules = "Automobile et transport", energie = "Énergie", luxe = "Luxe", immobilier = "Immobilier",
    industrie = "Industrie", lourd = "Industrie lourde", hotellerie = "Hôtels et motels",
}


KC.Depots = {
    torrefacteur   = "Torréfacteur",
    grossiste      = "Grossiste en boissons",
    marche_gros    = "Marché de gros",
    depot_petrole  = "Dépôt pétrolier",
    diamantaire    = "Comptoir des métaux précieux",
    banque         = "Banque centrale",
    gare_vehicules = "Parc de livraison des véhicules",
    quincaillerie  = "Négoce de matériaux",
    comptoir_port  = "Comptoir du port de plaisance",
    pieces         = "Grossiste en pièces auto",
    blanchisserie  = "Blanchisserie du port",
    receleur       = "Receleur",
}

KC.Catalogue = {

    {
        id = "starducks", nom = "Starducks Coffee", categorie = "Café", image = "starducks", rang = 1,
        prix = 50000, benef = 25000, g = 0.25, risque = 1,
        familles = { "restauration", "alimentaire", "jeune" },
        matiere = "cafe",
        appro = { produit = "Café en grains et lait", depot = "torrefacteur" },
        roles = {
            { id = "barista",  nom = "Barista",  n = 2, cle = true },
            { id = "caissier", nom = "Caissier", n = 1 },
        },
        speciales = {
            { id = "espresso", nom = "Machine à deux groupes", desc = "Deux cafés à la fois, la file avance plus vite.", effet = "benefice", valeur = 0.08 },
            { id = "drive",    nom = "Comptoir à emporter",    desc = "Une vitre sur le trottoir : les pressés ne font plus demi-tour.", effet = "benefice", valeur = 0.06 },
        },
        accroche = "Le café où tout le quartier fait la queue avant le boulot.",
        description = "Deux baristas, une machine qui siffle et des clients pressés. Le ticket est petit, la marge énorme : c'est l'affaire pour apprendre le métier sans y laisser ta chemise.",
    },

    {
        id = "bar", nom = "Le Cocktails", categorie = "Bar", image = "bar", rang = 1,
        prix = 90000, benef = 30000, g = 0.25, risque = 1,
        familles = { "nuit", "alcool", "alimentaire", "jeune" },
        matiere = "alcool",
        appro = { produit = "Alcools et sodas", depot = "grossiste" },
        roles = {
            { id = "barman",  nom = "Barman",  n = 2, cle = true },
            { id = "serveur", nom = "Serveur", n = 1 },
            { id = "videur",  nom = "Videur",  n = 1, securite = true },
        },
        speciales = {
            { id = "terrasse", nom = "Terrasse chauffée", desc = "Les fumeurs restent, et leurs amis aussi.", effet = "benefice", valeur = 0.08 },
            { id = "carte",    nom = "Carte signature",   desc = "Des cocktails qu'on ne boit que chez toi : les clients paient plus sans râler.", effet = "benefice", valeur = 0.06 },
        },
        accroche = "L'angle de rue avec sa terrasse et son néon Cocktails.",
        description = "Le soir, c'est plein. Le matin, tu comptes les verres cassés. Un bon barman fait ta réputation, un mauvais vide ton stock d'alcool pour ses potes.",
    },

    {



        id = "mcdo", nom = "McDonald's", categorie = "Fast-food", image = "mcdo", rang = 1,
        prix = 210000, benef = 37000, g = 0.30, risque = 1,
        familles = { "restauration", "alimentaire" },
        matiere = "alimentaire",
        appro = { produit = "Steaks, pains et frites surgelées", depot = "marche_gros" },
        roles = {
            { id = "cuisinier", nom = "Équipier en cuisine", n = 2, cle = true },
            { id = "caissier",  nom = "Équipier en caisse",  n = 2 },
            { id = "drive",     nom = "Équipier au drive",   n = 1 },
        },
        speciales = {
            { id = "bornes", nom = "Bornes de commande",     desc = "Six écrans dans la salle : plus de file au comptoir, et des menus plus gros.", effet = "benefice", valeur = 0.06 },
            { id = "drive2", nom = "Deuxième file au drive", desc = "Deux voitures commandent en même temps : le drive ne bouchonne plus jusque dans la rue.", effet = "benefice", valeur = 0.08 },
        },
        accroche = "Le fast-food au grand M jaune, avec sa salle, son parking et son drive.",
        description = "Burgers, frites et une file de voitures au drive du matin au soir. Le ticket est petit, le volume énorme : tu vis de la cadence de ta cuisine, et un service raté se lit tout de suite dans les avis.",
    },





    {
        id = "garage", nom = "Garage", categorie = "Mécanique", image = "garage", rang = 1,
        prix = 300000, benef = 41000, g = 0.35, risque = 1,
        familles = { "commerce", "vehicules" },
        matiere = "pieces",
        appro = { produit = "Pièces détachées et huile", depot = "pieces" },
        roles = {
            { id = "mecanicien", nom = "Mécanicien", n = 2, cle = true },
            { id = "carrossier", nom = "Carrossier", n = 1 },
            { id = "depanneur",  nom = "Dépanneur",  n = 1 },
            { id = "magasinier", nom = "Magasinier", n = 1 },
        },
        speciales = {
            { id = "pont",       nom = "Deuxième pont élévateur", desc = "Deux voitures en l'air en même temps : l'atelier ne renvoie plus personne.", effet = "benefice", valeur = 0.08 },
            { id = "depanneuse", nom = "Dépanneuse plateau",      desc = "Les pannes rentrent sur le plateau, pas au bout d'une corde : tes dépannages rapportent moitié plus.", effet = "benefice", valeur = 0.06 },
        },
        accroche = "Quatre baies, deux ponts élévateurs et un bras de remorquage, en plein centre.",
        description = "Vidange, freins, pneus, carrosserie : tout ce qui roule à Kaven finit un jour sur ton pont. Tu deviens le gérant du garage. Les dépannages, c'est toi qui les fais, au volant : c'est là que tu gagnes la confiance des clients, et le plus d'argent.",
    },

    {
        id = "station", nom = "Station essence", categorie = "Carburant", image = "station", rang = 2,
        prix = 550000, benef = 49000, g = 0.50, risque = 2,
        familles = { "commerce", "vehicules", "energie", "braquage" },
        matiere = "carburant",
        appro = { produit = "Citerne de carburant", depot = "depot_petrole", vehicule = true },
        roles = {
            { id = "pompiste",   nom = "Pompiste",   n = 1, cle = true },
            { id = "caissier",   nom = "Caissier",   n = 1 },
            { id = "mecanicien", nom = "Mécanicien", n = 1 },
        },
        speciales = {
            { id = "boutique", nom = "Boutique et lavage", desc = "Un café, un paquet de chips et un lavage pendant que ça remplit.", effet = "benefice", valeur = 0.08 },
            { id = "pompes",   nom = "Cuve de réserve",    desc = "Une cuve de plus sous la piste : tu tiens bien plus longtemps entre deux citernes.", effet = "stock", valeur = 0.5 },
        },
        accroche = "Les pompes, la boutique et la piste de lavage.",
        description = "Le carburant ne rapporte presque rien au litre, c'est le volume qui paie. La moitié de ton chiffre repart en citernes : va les chercher toi-même, l'express te mange la marge.",
    },




    {
        id = "motel", nom = "Motel", categorie = "Hôtellerie", image = "motel", rang = 2,
        prix = 800000, benef = 54000, g = 0.20, risque = 2,
        familles = { "hotellerie", "braquage" },
        matiere = "linge",
        appro = { produit = "Linge propre et produits d'accueil", depot = "blanchisserie" },
        roles = {
            { id = "receptionniste", nom = "Réceptionniste",    n = 2, cle = true },
            { id = "entretien",      nom = "Agent d'entretien", n = 2, cle = true },
            { id = "veilleur",       nom = "Veilleur de nuit",  n = 1, securite = true },
        },
        speciales = {
            { id = "petitdej", nom = "Petit-déjeuner compris", desc = "Café, croissants et jus d'orange à la réception : les routiers reprennent une nuit au retour.", effet = "benefice", valeur = 0.10 },
            { id = "cameras",  nom = "Caméras sur le parking", desc = "Chaque plaque est filmée à l'arrivée : les embrouilles se font rares, et la police te laisse tranquille.", effet = "securite", valeur = 1 },
        },
        accroche = "L'ancien centre commercial, devenu un motel : deux étages de chambres et le parking devant la porte.",
        description = "Des routiers, des touristes perdus, des couples pressés et quelques clients qu'on préfère ne pas regarder de trop près. Tu deviens le gérant du motel : les chambres se louent toutes seules, c'est tout le reste qui t'occupe. Et la police adore lire ton registre.",
    },

    {
        id = "boite", nom = "Boîte de nuit", categorie = "Nuit", image = "boite", rang = 2,
        prix = 1100000, benef = 59000, g = 0.20, risque = 2,
        familles = { "nuit", "alcool", "jeune" },
        matiere = "alcool",
        appro = { produit = "Alcools, champagne et softs", depot = "grossiste", vehicule = true },
        roles = {
            { id = "dj",     nom = "DJ",     n = 1, cle = true },
            { id = "barman", nom = "Barman", n = 2, cle = true },
            { id = "videur", nom = "Videur", n = 2, securite = true },
        },
        speciales = {
            { id = "vip", nom = "Carré VIP",              desc = "Des banquettes, des bouteilles à 800 $ et des clients qui ne regardent pas l'addition.", effet = "benefice", valeur = 0.10 },
            { id = "son", nom = "Système son line-array", desc = "On l'entend du parking, on a envie d'entrer.", effet = "benefice", valeur = 0.06 },
        },
        accroche = "Tapis léopard, lasers et une file jusqu'au trottoir.",
        description = "Un DJ qui a la cote, des videurs qui tiennent la porte, et une licence que la mairie peut te retirer au premier débordement.",
    },

    {
        id = "concession", nom = "Concession auto", categorie = "Automobile", image = "concession", rang = 3,
        prix = 1700000, benef = 67000, g = 0.45, risque = 2,
        familles = { "commerce", "luxe", "vehicules" },
        matiere = "vehicules",
        appro = { produit = "Véhicules neufs", depot = "gare_vehicules", vehicule = true, convoi = true },
        roles = {
            { id = "vendeur",     nom = "Vendeur",     n = 2, cle = true },
            { id = "mecanicien",  nom = "Mécanicien",  n = 2 },
            { id = "preparateur", nom = "Préparateur", n = 1 },
        },
        speciales = {
            { id = "sport",   nom = "Gamme sportive",         desc = "Des modèles qui font tourner les têtes, et les échéances de crédit.", effet = "benefice", valeur = 0.10 },
            { id = "atelier", nom = "Atelier de préparation", desc = "Tu prépares les voitures toi-même : chaque livraison te coûte moins cher.", effet = "marchandise", valeur = 0.15 },
        },
        accroche = "Le showroom vitré de la route principale.",
        description = "Chaque voiture vendue, c'est un gros chèque, mais presque la moitié repart chez le constructeur. Les voitures neuves arrivent en convoi.",
    },

    {
        id = "immobilier", nom = "Résidence Rockford", categorie = "Immobilier", image = "immobilier", rang = 3,
        prix = 2300000, benef = 72000, g = 0.10, risque = 1,
        familles = { "immobilier" },
        matiere = "materiaux",
        appro = { produit = "Matériaux d'entretien", depot = "quincaillerie" },
        roles = {
            { id = "gestionnaire", nom = "Gestionnaire locatif", n = 1, cle = true },
            { id = "technicien",   nom = "Agent technique",      n = 2 },
            { id = "gardien",      nom = "Gardien",              n = 1, securite = true },
        },
        speciales = {
            { id = "renovation",   nom = "Rénovation complète", desc = "Cuisines neuves, parquet, double vitrage : les loyers suivent.", effet = "benefice", valeur = 0.10 },
            { id = "conciergerie", nom = "Conciergerie",        desc = "Un interphone qui répond et un gardien qui connaît tout le monde : moins d'histoires.", effet = "securite", valeur = 1 },
        },
        accroche = "Un immeuble de rapport en brique, vingt-quatre appartements.",
        description = "Des loyers qui tombent quoi qu'il arrive, ou presque. C'est le placement le plus tranquille de la ville, tant que les locataires paient et que la chaudière tient.",
    },

    {
        id = "entrepot", nom = "Entrepôt logistique", categorie = "Logistique", image = "entrepot", rang = 3,
        prix = 3000000, benef = 77000, g = 0.25, risque = 2,
        familles = { "industrie", "vehicules" },
        matiere = "carburant",
        appro = { produit = "Gazole et pièces", depot = "depot_petrole", vehicule = true },
        roles = {
            { id = "cariste",   nom = "Cariste",               n = 3, cle = true },
            { id = "chauffeur", nom = "Chauffeur poids lourd", n = 2, cle = true },
            { id = "chef",      nom = "Chef d'équipe",         n = 1 },
        },
        speciales = {
            { id = "flotte", nom = "Flotte de camions",     desc = "Tes camions livrent tes autres affaires dès que leur stock baisse (+15 %), sauf les convois.", effet = "flotte", valeur = 1 },
            { id = "froid",  nom = "Entrepôt frigorifique", desc = "Tu stockes le frais de toute la ville.", effet = "benefice", valeur = 0.10 },
        },
        accroche = "Les quais du port, les hangars et les conteneurs.",
        description = "Tout ce qui entre en ville passe par tes quais. Avec ta flotte de camions, tes autres affaires se réapprovisionnent sans toi.",
    },

    {
        id = "mine", nom = "Mine", categorie = "Industrie", image = "mine", rang = 4,
        prix = 4200000, benef = 90000, g = 0.25, risque = 3,
        familles = { "industrie", "lourd" },
        matiere = "materiaux",
        appro = { produit = "Explosifs et carburant", depot = "quincaillerie", vehicule = true, convoi = true },
        roles = {
            { id = "mineur",    nom = "Mineur",    n = 4, cle = true },
            { id = "boutefeu",  nom = "Boutefeu",  n = 1, cle = true },
            { id = "ingenieur", nom = "Ingénieur", n = 1 },
        },
        speciales = {
            { id = "foreuse", nom = "Foreuse hydraulique", desc = "Deux fois moins de temps par galerie.", effet = "benefice", valeur = 0.08 },
            { id = "filon",   nom = "Galerie profonde",    desc = "Tu descends chercher le filon d'or. Ça rapporte, et ça s'effondre plus souvent.", effet = "benefice", valeur = 0.12, risque = 0.5 },
        },
        accroche = "Une carrière creusée dans la falaise, du minerai et un filon d'or.",
        description = "Les bonnes semaines, c'est une planche à billets. Un éboulement, et tu arrêtes tout pendant que les inspecteurs comptent. Les explosifs arrivent en convoi.",
    },

    {
        id = "casino", nom = "Casino", categorie = "Jeux", image = "casino", rang = 4,
        prix = 5600000, benef = 94000, g = 0.25, risque = 3,
        familles = { "nuit", "luxe", "alcool", "braquage" },
        matiere = "marchandises",
        appro = { produit = "Fonds de caisse et jetons", depot = "banque", vehicule = true, convoi = true },
        roles = {
            { id = "croupier", nom = "Croupier",          n = 3, cle = true },
            { id = "securite", nom = "Agent de sécurité", n = 2, securite = true },
            { id = "caissier", nom = "Caissier",          n = 1 },
        },
        speciales = {
            { id = "salon",  nom = "Salon privé",       desc = "Une salle pour les gros joueurs. Ils perdent plus, et gagnent parfois très gros.", effet = "benefice", valeur = 0.10, risque = 0.3 },
            { id = "camera", nom = "Vidéosurveillance", desc = "Deux cents caméras et un œil sur chaque table : les tricheurs ne font pas long feu.", effet = "securite", valeur = 1 },
        },
        accroche = "Tables de jeu, machines à sous et gros joueurs.",
        description = "La maison gagne toujours, à la longue. D'ici là, un flambeur peut repartir avec ta soirée. Les fonds de caisse arrivent de la banque, en convoi.",
    },

    {



        id = "hotel", nom = "Hôtel Castelmar", categorie = "Palace", image = "hotel", rang = 5,
        prix = 7500000, benef = 100000, g = 0.30, risque = 3,
        familles = { "hotellerie", "luxe" },
        matiere = "gastronomie",
        appro = { produit = "Grands crus, caviar et linge fin", depot = "comptoir_port", vehicule = true, convoi = true },
        roles = {
            { id = "receptionniste", nom = "Réceptionniste",    n = 2, cle = true },
            { id = "femme_chambre",  nom = "Valet de chambre",  n = 3, cle = true },
            { id = "chef",           nom = "Chef de cuisine",   n = 1, cle = true },
            { id = "voiturier",      nom = "Voiturier",         n = 2 },
            { id = "securite",       nom = "Agent de sécurité", n = 1, securite = true },
        },
        speciales = {
            { id = "spa",       nom = "Spa sous la coupole",    desc = "Hammam, massages et piscine chauffée sous le dôme : les clients rallongent leur séjour.", effet = "benefice", valeur = 0.10 },
            { id = "concierge", nom = "Conciergerie et sûreté", desc = "Un concierge qui connaît tout le monde et des agents discrets à chaque étage : les scandales restent à la porte.", effet = "securite", valeur = 1 },
        },
        accroche = "Le palace à coupole du bord de mer, son hall de marbre et sa suite sous le dôme.",
        description = "Le plus gros bénéfice de la ville et le ticket d'entrée le plus cher. Des clients qui paient une nuit le prix d'une voiture et ne pardonnent rien. Les grands crus et le linge fin arrivent par le port, en convoi, et au moindre scandale, toute la ville en parle.",
    },
}


KC.ParId = {}

local function arrondiMille(x)
    return math.floor(x / 1000 + 0.5) * 1000
end


local function texteEffet(s)
    if s.effet == "benefice" then
        return "+" .. math.floor(s.valeur * 100 + 0.5) .. " % de bénéfice" .. (s.risque and ", plus de coups durs" or "")
    elseif s.effet == "marchandise" then
        return "Marchandise -" .. math.floor(s.valeur * 100 + 0.5) .. " %"
    elseif s.effet == "stock" then
        return "Stock +" .. math.floor(s.valeur * 100 + 0.5) .. " %"
    elseif s.effet == "securite" then
        return "Deux fois moins de menaces"
    elseif s.effet == "flotte" then
        return "Livraisons automatiques"
    end
    return ""
end
KC.TexteEffetSpeciale = texteEffet

function KC.PreparerCatalogue()
    local cfg = KC.Config
    for i, d in ipairs(KC.Catalogue) do
        d.ordre = i
        d.prix = math.floor(d.prix * (cfg.MultiplicateurPrix or 1))




        d.benefRef = d.benefRef or d.benef * (cfg.Multiplicateur or 1)
        d.avantImpot = d.benefRef / (1 - (cfg.ImpotsCalibrage or cfg.Impots or 0))
        d.benef = d.avantImpot * (1 - (cfg.Impots or 0))
        d.chiffre = d.avantImpot / (1 - d.g)
        d.marchandiseH = d.chiffre - d.avantImpot
        d.beneficeNominal = d.benef
        d.ca = d.chiffre
        d.marge = 1 - d.g
        d.stockMax = cfg.StockBase or 60
        d.coutUnitaire = d.marchandiseH / 60
        d.coutStock = d.coutUnitaire
        d.fixesH = d.chiffre * 0.12
        d.personnel = 0.20
        d.salaireRef = d.chiffre * 0.05
        d.levier = "prix"
        d.cadenceMax = 1.2
        d.autonomie = 1
        d.speciaux = {}
        for _, s in ipairs(d.speciales) do
            s.texte = texteEffet(s)
            d.speciaux[s.id] = s
        end
        d.roleParId = {}
        for _, r in ipairs(d.roles) do d.roleParId[r.id] = r end
        d.familleSet = {}
        for _, f in ipairs(d.familles) do d.familleSet[f] = true end
        KC.ParId[d.id] = d
    end
end


function KC.CoutNiveau(d, n)
    local h = KC.Config.CoutNiveaux[n - 1]
    if not h then return nil end
    return math.max(1000, arrondiMille((d.benefRef or d.benef) * h * (KC.Config.MultiplicateurPrix or 1)))
end

function KC.CoutSpeciale(d, id)
    if not d.speciaux[id] then return nil end
    return math.max(1000, arrondiMille((d.benefRef or d.benef) * (KC.Config.CoutSpeciale or 0.75) * (KC.Config.MultiplicateurPrix or 1)))
end


function KC.CatalogueVue()
    local floor = math.floor
    local cfg = KC.Config
    local c = { ordre = {}, lieux = {}, rangs = {}, places = cfg.Places or 3, depots = KC.Depots }
    for i, d in ipairs(KC.Catalogue) do
        c.ordre[i] = d.id
        local speciales = {}
        for _, s in ipairs(d.speciales) do
            speciales[#speciales + 1] = { id = s.id, nom = s.nom, desc = s.desc, effet = s.texte, cout = KC.CoutSpeciale(d, s.id) }
        end
        c.lieux[d.id] = {
            id = d.id, nom = d.nom, categorie = d.categorie, rang = d.rang, prix = d.prix,
            benefH = floor(d.benef), chiffreH = floor(d.chiffre), marchandiseH = floor(d.marchandiseH),
            stock = d.stockMax, accroche = d.accroche, description = d.description,
            produit = d.appro.produit, depotNom = KC.Depots[d.appro.depot] or d.appro.depot,
            convoi = d.appro.convoi or false, vehicule = d.appro.vehicule or false,
            speciales = speciales, familles = d.familles,
        }
    end
    for i, r in ipairs(cfg.Rangs) do c.rangs[i] = { nom = r.nom, xp = r.xp } end
    return c
end


local MODELES_CAISSE = {
    cafe = "models/props_junk/cardboard_box001a.mdl",
    alcool = "models/props_junk/cardboard_box002a.mdl",
    alimentaire = "models/props_junk/cardboard_box001a.mdl",
    marchandises = "models/props_junk/wood_crate001a.mdl",
    carburant = "models/props_junk/gascan001a.mdl",
    ["or"] = "models/props_c17/BriefCase001a.mdl",
    pieces = "models/props_junk/wood_crate001a.mdl",
    linge = "models/props_junk/cardboard_box002a.mdl",
    vehicules = "models/props_junk/wood_crate002a.mdl",
    materiaux = "models/props_junk/wood_crate001a.mdl",
    gastronomie = "models/props_junk/wood_crate001a.mdl",
}
function KC.ModeleCaisse(typeId)
    local d = KC.ParId[typeId]
    return MODELES_CAISSE[d and d.matiere or "marchandises"] or MODELES_CAISSE.marchandises
end

function KC.RangPour(xp)
    local r = 1
    for i, rg in ipairs(KC.Config.Rangs) do
        if xp >= rg.xp then r = i end
    end
    return r
end

KC.PreparerCatalogue()

