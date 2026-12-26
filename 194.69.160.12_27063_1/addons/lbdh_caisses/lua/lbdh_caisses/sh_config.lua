-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/sh_config.lua
--[[
    LBDH - Intendance (caisses) : configuration
    Partagee, envoyee au client : rien de secret ici.
]]

LBDH_Caisses.Config = LBDH_Caisses.Config or {}
local C = LBDH_Caisses.Config

-- Seuls ces SteamID64 peuvent donner ou retirer des points et des objets en jeu.
-- La console serveur le peut aussi : c'est par elle que Tebex passe ses commandes.
C.Proprietaires = {
    ["76561198823240219"] = true,
}

-- Onglet « Gestion » du menu (22/09) : raretes des skins, raretes elles-memes, caisses, retrait d'un skin.
-- Lui seul (demande du proprietaire). Reglages enregistres par le serveur dans data/lbdh_caisses_gestion.json,
-- appliques par-dessus cette configuration (sh_gestion.lua).
C.Gestionnaires = {
    ["76561198823240219"] = true,
}

-- Page de la boutique ouverte par « Acheter des points » si le menu boutique en
-- jeu (lbdh_boutique) n'est pas charge.
C.URLBoutique = "https://la-bataille-des-haies.tebex.io"
-- Page des points de caisses sur le site, ouverte par le « + » a cote du solde (02/10, sa demande) :
-- categorie Tebex « Points de caisses » (3460980, sous Extras).
C.URLPoints = "https://la-bataille-des-haies.tebex.io/category/3460980"

-- Decor anime de l'onglet Caisses (cl_decor.lua, 02/10) : ambiance selon l'heure du SERVEUR, en minutes depuis
-- minuit (18 h = 1080). Avant la premiere heure l'apres-midi : la premiere ; apres minuit : la derniere.
-- force : « jour », « brume » ou « nuit » pour n'en garder qu'une. Reglable dans la Gestion (onglet Ambiance).
C.Ambiance = { jour = 18 * 60, brume = 19 * 60 + 30, nuit = 21 * 60 }

-- Duree de la roulette (s) : normale et « ouverture rapide ». Le serveur refuse une
-- nouvelle ouverture avant la fin (plus une marge) et publie le gain dans le fil
-- « EN DIRECT » a ce moment-la, pour ne rien devoiler avant l'ouvreur.
C.DureeRoulette = 5.6
C.DureeRapide = 1.6

-- Ouvertures multiples proposees (toutes tirees en une seule transaction).
C.Multiples = { 1, 2, 3, 5 }

-- Fil « EN DIRECT » : nombre de gains gardes et envoyes a l'ouverture du menu.
C.FilTaille = 12

-- Raretes, de la plus commune a la plus rare.
C.Raretes = {
    { id = "reglementaire", nom = "Réglementaire", couleur = Color(157, 167, 181) },
    { id = "soigne",        nom = "Soigné",        couleur = Color(76, 141, 255) },
    { id = "rare",          nom = "Rare",          couleur = Color(139, 92, 246) },
    -- 22/09 (son choix) : Legendaire rouge sang, Heroique ivoire dore (« Nacre », avec des eclats de diamant
    -- dans le menu), Distinction violette pour ne pas faire deux rouges dans le menu !camo des chars
    { id = "distinction",   nom = "Distinction",   couleur = Color(200, 70, 225) },
    { id = "legendaire",    nom = "Légendaire",    couleur = Color(196, 38, 44) },
    { id = "heroique",      nom = "Héroïque",      couleur = Color(242, 228, 184) },  -- modeles complets de chars
}

-- Caisses. chances = poids relatifs par rarete (affiches en % dans le menu, ici ecrits en centiemes de %).
-- GAMME A 5 CAISSES (01/10, son choix sur CAISSES-5-EBAUCHES.html) : Caisse du fantassin, les deux Arsenaux,
-- Tresor de guerre, et une caisse qui ne donne que les extras. « Pourcentages faibles pour les raretes
-- elevees » (taux « faibles » des ebauches) ; pas d'Heroique dans les Arsenaux ; Fantassin et Tresor donnent
-- TOUS les skins du serveur, armes et chars (chars = true). Les autres caisses ont quitte le menu : ceux qui
-- en ont gagne des skins les gardent (anciens noms : C.AnciennesCaisses, pour le Registre).
-- gains = true : la caisse donne aussi argent, niveaux, affichage de medaille et guitare ; seulementGains :
-- rien d'autre ; sansGains : que des skins (une caisse sans critere donnerait aussi les lots d'argent). modele3d : caisse maison (Military Stuff 1) ; modele : prop codww2 si le pack manque.
-- prestige = true : mise en scene doree, « a la une ». bientot = true : tuile d'annonce, ne s'ouvre pas.
-- Gamme : la changer remet a zero, une fois, les reglages de caisses de la Gestion (sv_gestion.lua).
-- 02/10 (sa capture : Commun 50, Peu commun 22, Rare 15, Epique 8, Legendaire 4, Heroique 1 %) : « la meme
-- chose pour le Fantassin et les Arsenaux, juste pas d'Heroique » -> 51/22/15/8/4 (le 1 % d'Heroique passe en
-- Commun). Gamme changee pour que ces taux passent devant ceux qu'il avait regles dans la Gestion ; son prix
-- de la Valise (150, Gestion) est repris ici.
C.Gamme = "5-caisses-02-10"
C.Caisses = {
    {
        id = "campagne", nom = "Caisse du fantassin", prix = 250, chars = true, sansGains = true,
        etiquette = "Tous les skins du serveur",
        desc = "Toutes les armes et tous les chars : n'importe quel skin du serveur peut en sortir.",
        modele3d = "models/lbdh/caisses/fantassin.mdl", lacet = -78,  -- lacet : studiomdl tourne le SMD d'un quart de tour
        modele = "models/codww2/auto/us_crate_ammo_30cal_01.mdl", lueur = Color(190, 150, 90),
        -- (02/10 soir, sa demande : « un peu d'Heroique dans la caisse fantassin », puis « mets 0.5% ») 50,5/22/15/8/4/0,5 :
        -- le demi-point vient du Commun
        chances = { reglementaire = 5050, soigne = 2200, rare = 1500, distinction = 800, legendaire = 400, heroique = 50 },
    },
    {
        id = "arsenal_us", nom = "Arsenal américain", prix = 250, camp = "us", chars = true,
        etiquette = "Armes et chars américains",
        desc = "Tout l'arsenal de l'US Army : Garand, Thompson, BAR, M1911… et les camouflages des chars américains.",
        modele3d = "models/lbdh/caisses/arsenal_us.mdl", lacet = -78,
        modele = "models/codww2/auto/usa_carepackage_crate.mdl", lueur = Color(150, 160, 110),
        gains = true, chances = { reglementaire = 5100, soigne = 2200, rare = 1500, distinction = 800, legendaire = 400 },
    },
    {
        id = "arsenal_de", nom = "Arsenal allemand", prix = 250, camp = "de", chars = true,
        etiquette = "Armes et chars allemands",
        desc = "Tout l'arsenal de la Wehrmacht : Kar98k, MP 40, MG 42, Luger… et les camouflages des chars allemands.",
        modele3d = "models/lbdh/caisses/arsenal_de.mdl", lacet = -78,
        modele = "models/codww2/auto/ger_carepackage_crate.mdl", lueur = Color(150, 150, 140),
        gains = true, chances = { reglementaire = 5100, soigne = 2200, rare = 1500, distinction = 800, legendaire = 400 },
    },
    {
        id = "extras", nom = "Valise du permissionnaire", prix = 150, seulementGains = true, gains = true,
        -- 18/12 (sa demande) : la biere (Rare, a reclamer) et le paquet de cigarettes (Legendaire) n'existent que dans
        -- cette caisse (champ caisses des objets, plus bas)
        etiquette = "Extras : argent, niveaux, médaille, guitare, bière, cigarettes",
        desc = "Rien que des extras : de l'argent, des niveaux, un affichage de médaille, la guitare, une bière ou un paquet de cigarettes.",
        modele3d = "models/lbdh/caisses/souvenirs.mdl", lacet = -78,
        modele = "models/codww2/auto/hur_crate_medical_supply_02.mdl", lueur = Color(200, 150, 100),
        chances = { reglementaire = 4500, soigne = 3000, rare = 1600, distinction = 700, legendaire = 200 },
    },
    {
        id = "tresor", nom = "Trésor de guerre", prix = 500, prestige = true, chars = true,
        etiquette = "Caisse de prestige · tout le serveur",
        desc = "Le coffre clouté d'or : tous les skins d'armes et de chars, les extras, et les meilleures chances de Légendaire et d'Héroïque.",
        modele3d = "models/lbdh/caisses/p_tresor.mdl", lacet = -78,
        modele = "models/codww2/auto/ger_carepackage_crate.mdl", lueur = Color(216, 178, 90),
        -- (02/10, sa demande) sur la base du Fantassin, moins de Commun et plus haut partout : 35/24/18/12/8/3 % ;
        -- puis « mets 1.5% au lieu de 3% » : 36,5 / 24 / 18 / 12 / 8 / 1,5 % (le point et demi revient au Commun)
        gains = true, chances = { reglementaire = 3650, soigne = 2400, rare = 1800, distinction = 1200, legendaire = 800, heroique = 150 },
    },
}

-- Caisses retirees du menu (gamme a 5 caisses du 01/10) : leur nom, pour les lignes anciennes du Registre.
C.AnciennesCaisses = {
    etatmajor = "Cantine d'officier", marechal = "Coffre du Maréchal", fusilier = "Caisse du fusilier",
    mitraillettes = "Caisse des mitraillettes", etui = "Étui d'officier", mitrailleur = "Caisse du mitrailleur",
    arsenal = "Caisse de l'arsenal", armurier = "Établi de l'armurier", camouflages = "Atelier de camouflage",
    hiver = "Front d'hiver", gi = "Malle du G.I.", allemand = "Coffre allemand", souvenirs = "Valise des souvenirs",
    ecrin = "Écrin d'apparat", blindes = "Caisse du parc blindé", parc_us = "Parc blindé américain",
    parc_de = "Parc blindé allemand", depot = "Hangar du dépôt", peintures = "Peintures de campagne",
    filets = "Filets et branchages", pavillons = "Draps et pavillons", legende = "Chars de légende",
    caisson = "Caisson d'honneur", as = "Coffre des As",
}

-- Rayons de l'accueil des caisses. Une caisse sans categorie : « chars » si elle a filtre = "chars", sinon
-- « toutes ». Avec 5 caisses, un seul rayon.
C.Categories = {
    { id = "toutes", nom = "Les caisses", sous = "cinq caisses, du skin à l'extra" },
}

-- La caisse du parc blinde (definie par lbdh_blindes) n'entre plus dans le menu : ses camouflages sortent du
-- Fantassin et du Tresor de guerre. true la remet.
C.CaisseParcBlinde = false
-- Reglages de caisses definies ailleurs (la caisse du parc blinde vient de lbdh_blindes).
C.Surcharges = {}

-- Familles d'armes : une finition gagnee vaut pour toutes les classes de la famille
-- (Kar98k = fusil, lunette, lance-grenades). finitions = liste de C.Finitions,
-- peintures = true si l'arme a l'emplacement PEINTURE (arc9_lbdh).
-- Absentes : C96, M712, M1919, MG 34, MG 42, M3, Panzerschreck, S&W M1917. Leur
-- materiau « camo » part de la texture normale, dont l'alpha ne laisse passer la
-- peinture que sur 0 a 19 % de la surface (mesure du 12/09) : peinture invisible.
-- Leur emplacement PEINTURE est cache dans arc9_lbdh.
C.Familles = {
    { id = "k98",         nom = "Kar98k",            type = "fusils",   finitions = "fusil", peintures = true,
      classes = { "arc9_doi_k98", "arc9_doi_k98_gl", "arc9_doi_k98_scoped" } },
    { id = "garand",      nom = "M1 Garand",         type = "fusils",   finitions = "fusil", peintures = true,
      classes = { "arc9_doi_garand", "arc9_doi_garand_gl", "arc9_doi_garand_scoped" } },
    { id = "springfield", nom = "Springfield M1903", type = "fusils",   finitions = "fusil", peintures = true,
      classes = { "arc9_doi_springfield", "arc9_doi_springfield_gl", "arc9_doi_springfield_scoped" } },
    { id = "g43",         nom = "Gewehr 43",         type = "fusils",   finitions = "fusil", peintures = true,
      classes = { "arc9_doi_g43" } },
    { id = "m1a1",        nom = "M1 Carbine",        type = "fusils",   peintures = true, classes = { "arc9_doi_m1a1" } },
    { id = "m1a1para",    nom = "M1A1 Carbine",      type = "fusils",   peintures = true, classes = { "arc9_doi_m1a1para" } },
    { id = "fg42",        nom = "FG 42",             type = "fusils",   peintures = true, classes = { "arc9_doi_fg42" } },
    { id = "stg44",       nom = "StG 44",            type = "fusils",   peintures = true, classes = { "arc9_doi_stg44" } },
    { id = "bar",         nom = "BAR",               type = "lourdes",  peintures = true, classes = { "arc9_doi_bar" } },
    { id = "ithaca",      nom = "Ithaca 37",         type = "fusils",   peintures = true, classes = { "arc9_doi_ithaca" } },
    { id = "thompson",    nom = "M1A1 Thompson",     type = "pm",       peintures = true, classes = { "arc9_doi_thompson" } },
    { id = "tommy",       nom = "Tommy Gun",         type = "pm",       peintures = true,
      classes = { "arc9_doi_tommy", "arc9_doi_tommy_maxed" } },
    { id = "mp40",        nom = "MP 40",             type = "pm",       peintures = true, classes = { "arc9_doi_mp40" } },
    { id = "m1911",       nom = "M1911",             type = "pistolets", peintures = true, classes = { "arc9_doi_m1911" } },
    { id = "browninghp",  nom = "Hi-Power",          type = "pistolets", peintures = true, classes = { "arc9_doi_browninghp" } },
    { id = "luger",       nom = "Luger P08",         type = "pistolets", peintures = true, classes = { "arc9_doi_luger" } },
    { id = "p38",         nom = "Walther P38",       type = "pistolets", peintures = true, classes = { "arc9_doi_p38" } },
    { id = "ppk",         nom = "Walther PPK",       type = "pistolets", finitions = "ppk",
      classes = { "arc9_doi_ppk", "arc9_doi_ppk_upgreaded" } },
    { id = "bazooka",     nom = "M1 Bazooka",        type = "lourdes",  peintures = true,
      classes = { "arc9_doi_bazooka", "arc9_doi_bazooka_gred" } },
    { id = "c96",         nom = "Mauser C96",        type = "pistolets", classes = { "arc9_doi_c96" } },
    { id = "mg42",        nom = "MG 42",             type = "lourdes", classes = { "arc9_doi_mg42" } },
    { id = "g41",         nom = "Gewehr 41",         type = "fusils", classes = { "arc9_doi_g41" } },
    { id = "mkb42w",      nom = "MKb 42(W)",         type = "fusils", classes = { "arc9_doi_mkb42w" } },
    { id = "mp34",        nom = "MP 34",             type = "pm", classes = { "arc9_doi_mp34" } },
    { id = "m3",          nom = "M3 Grease Gun",     type = "pm", classes = { "arc9_doi_m3" } },
    { id = "c96_carbine", nom = "M712 Schnellfeuer", type = "pm", classes = { "arc9_doi_c96_carbine" } },
    { id = "mg34",        nom = "MG 34",             type = "lourdes", classes = { "arc9_doi_mg34" } },
    { id = "m1919",       nom = "M1919",             type = "lourdes", classes = { "arc9_doi_m1919" } },
    { id = "waw_m1919",   nom = "Browning M1919 A4", type = "lourdes", classes = { "arc9_waw_m1919" } },
    { id = "sw1917",      nom = "S&W M1917",         type = "pistolets", classes = { "arc9_doi_sw1917" } },
    { id = "waw_bazooka", nom = "Bazooka M9",        type = "lourdes", classes = { "arc9_waw_bazooka", "arc9_waw_bazooka_gred" } },
    { id = "panzerschreck", nom = "Panzerschreck",     type = "lourdes", classes = { "arc9_doi_panzerschreck", "arc9_doi_panzerschreck_gred" } },
    { id = "panzerfaust", nom = "Panzerfaust",       type = "lourdes",  peintures = true,
      classes = { "arc9_doi_panzerfaust", "arc9_doi_panzerfaust_gred" } },
}

-- Skins realistes par arme (17/09, v4), accessoires de attachments_bulk/lbdh_skins.lua : etats
-- d'usure, gravure, finitions d'epoque, camouflages 3D, marquages.
-- Finition de base (02/10) : ce skin d'usure (lbdh_skin_<arme>_<suffixe>) est pose d'office et libre sur
-- toutes les armes (arc9_lbdh, sh_lbdh_finitions.lua : F.Base) ; il ne sort donc plus des caisses.
C.FinitionDeBase = "etat3"
-- 02/10 (sa demande : « plus d'armes en rarete commun ») : Bien entretenue (etat1) et Veterane du front (etat4)
-- passent de Soigne a Reglementaire (Commun) : 62 skins de plus, 101 skins d'armes en Commun au lieu de 39.

C.Skins = {
    k98 = {
        { att = "lbdh_skin_k98_etat0",                 nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_k98_etat1",                 nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_k98_etat3",                 nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_k98_etat4",                 nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_k98_gravure",               nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_k98_h_apparat",             nom = "Pièce d'apparat",       rarete = "heroique" },
        { att = "lbdh_skin_k98_h_trempe",              nom = "Trempe des maîtres",    rarete = "legendaire" },
        { att = "lbdh_skin_k98_h_sculptee",            nom = "Crosse sculptée",       rarete = "legendaire" },
        { att = "lbdh_skin_k98_chaulage",              nom = "Chaulage d'hiver",      rarete = "distinction" },
        { att = "lbdh_skin_k98_f_hetre",               nom = "Crosse en hêtre",       rarete = "soigne" },
        { att = "lbdh_skin_k98_f_noyer",               nom = "Noyer d'avant-guerre",  rarete = "rare" },
        { att = "lbdh_skin_k98_f_lamelle",             nom = "Crosse lamellée",       rarete = "rare" },
        { att = "lbdh_skin_k98_f_brunissage",          nom = "Bruni à la rouille",    rarete = "soigne" },
        { att = "lbdh_skin_k98_f_fin_guerre",          nom = "Fin de guerre 1945",    rarete = "reglementaire" },
        { att = "lbdh_skin_k98_f_precision",           nom = "Arme de précision",     rarete = "distinction" },
        { att = "lbdh_skin_k98_p_russland",            nom = "Souvenir de Russie",    rarete = "rare" },
        { att = "lbdh_skin_k98_feuillage",             nom = "Feuillage de chêne",    rarete = "distinction" },
        { att = "lbdh_skin_k98_automne",               nom = "Feuillage d'automne",   rarete = "distinction" },
        { att = "lbdh_skin_k98_epicea",                nom = "Rameaux d'épicéa",      rarete = "soigne" },
        { att = "lbdh_skin_k98_fougere",               nom = "Fougères",              rarete = "soigne" },
        { att = "lbdh_skin_k98_neige",                 nom = "Sapin sous la neige",   rarete = "distinction" },
        { att = "lbdh_skin_k98_zeltbahn",              nom = "Lambeaux de Zeltbahn",  rarete = "rare" },
        { att = "lbdh_skin_k98_tarnnetz",              nom = "Filet et raphia",       rarete = "soigne" },
        { att = "lbdh_skin_k98_m_de_tally",            nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_k98_m_de_21pz",             nom = "21. Panzer-Division",   rarete = "rare" },
        { att = "lbdh_skin_k98_m_de_lehr",             nom = "Panzer-Lehr-Division",  rarete = "rare" },
        { att = "lbdh_skin_k98_m_de_edelweiss",        nom = "Edelweiss",             rarete = "distinction" },
        { att = "lbdh_skin_k98_m_de_nom",              nom = "Hans 43",               rarete = "soigne" },
        { att = "lbdh_skin_k98_m_de_gd_tally",         nom = "Großdeutschland et encoches", rarete = "legendaire" },
    },
    springfield = {
        { att = "lbdh_skin_springfield_etat0",         nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_springfield_etat1",         nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_springfield_etat3",         nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_springfield_etat4",         nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_springfield_gravure",       nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_springfield_h_apparat",     nom = "Pièce d'apparat",       rarete = "heroique" },
        { att = "lbdh_skin_springfield_h_trempe",      nom = "Trempe des maîtres",    rarete = "legendaire" },
        { att = "lbdh_skin_springfield_h_sculptee",    nom = "Crosse sculptée",       rarete = "legendaire" },
        { att = "lbdh_skin_springfield_f_bleui_1930",  nom = "Bleui d'avant-guerre",  rarete = "rare" },
        { att = "lbdh_skin_springfield_f_a3_remington", nom = "M1903A3 Remington",     rarete = "soigne" },
        { att = "lbdh_skin_springfield_f_smith_corona", nom = "Smith-Corona 1943",     rarete = "rare" },
        { att = "lbdh_skin_springfield_f_usmc",        nom = "M1903A1 des Marines",   rarete = "distinction" },
        { att = "lbdh_skin_springfield_f_bouleau",     nom = "Crosse en bouleau",     rarete = "reglementaire" },
        { att = "lbdh_skin_springfield_p_argonne",     nom = "Vétéran de 1918",       rarete = "rare" },
        { att = "lbdh_skin_springfield_p_cuir",        nom = "Coussinet de tireur",   rarete = "soigne" },
        { att = "lbdh_skin_springfield_feuillage",     nom = "Feuillage de chêne",    rarete = "distinction" },
        { att = "lbdh_skin_springfield_herbes",        nom = "Herbes sèches",         rarete = "soigne" },
        { att = "lbdh_skin_springfield_jute",          nom = "Toile de jute",         rarete = "soigne" },
        { att = "lbdh_skin_springfield_fougere",       nom = "Fougères",              rarete = "soigne" },
        { att = "lbdh_skin_springfield_lierre",        nom = "Lierre grimpant",       rarete = "rare" },
        { att = "lbdh_skin_springfield_toile_od",      nom = "Toile O.D. et chatterton", rarete = "soigne" },
        { att = "lbdh_skin_springfield_filet",         nom = "Filet de casque garni", rarete = "rare" },
        { att = "lbdh_skin_springfield_m_us_rack",     nom = "Numéro de râtelier",    rarete = "reglementaire" },
        { att = "lbdh_skin_springfield_m_us_cartouche", nom = "Poinçons d'arsenal",    rarete = "reglementaire" },
        { att = "lbdh_skin_springfield_m_us_nom",      nom = "Betty",                 rarete = "soigne" },
        { att = "lbdh_skin_springfield_m_us_ranger",   nom = "2e bataillon de Rangers", rarete = "distinction" },
        { att = "lbdh_skin_springfield_m_us_3id",      nom = "3e division d'infanterie", rarete = "rare" },
        { att = "lbdh_skin_springfield_m_us_tally",    nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_springfield_m_us_2ad",      nom = "2e division blindée",   rarete = "rare" },
    },
    garand = {
        { att = "lbdh_skin_garand_etat0",              nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_garand_etat1",              nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_garand_etat3",              nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_garand_etat4",              nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_garand_gravure",            nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_garand_h_apparat",          nom = "Pièce d'apparat",       rarete = "heroique" },
        { att = "lbdh_skin_garand_h_trempe",           nom = "Trempe des maîtres",    rarete = "legendaire" },
        { att = "lbdh_skin_garand_h_sculptee",         nom = "Crosse sculptée",       rarete = "legendaire" },
        { att = "lbdh_skin_garand_f_springfield44",    nom = "Springfield Armory 1944", rarete = "soigne" },
        { att = "lbdh_skin_garand_f_winchester",       nom = "Winchester",            rarete = "rare" },
        { att = "lbdh_skin_garand_f_reconditionne",    nom = "Reconditionné arsenal", rarete = "soigne" },
        { att = "lbdh_skin_garand_f_bouleau",          nom = "Crosse en bouleau",     rarete = "reglementaire" },
        { att = "lbdh_skin_garand_f_huile_lin",        nom = "Huile de lin",          rarete = "rare" },
        { att = "lbdh_skin_garand_p_omaha_stlo",       nom = "D'Omaha à Saint-Lô",    rarete = "rare" },
        { att = "lbdh_skin_garand_p_rafistole",        nom = "Rafistolé au front",    rarete = "soigne" },
        { att = "lbdh_skin_garand_feuillage",          nom = "Feuillage de chêne",    rarete = "distinction" },
        { att = "lbdh_skin_garand_automne",            nom = "Feuillage d'automne",   rarete = "distinction" },
        { att = "lbdh_skin_garand_jute",               nom = "Toile de jute",         rarete = "soigne" },
        { att = "lbdh_skin_garand_epicea",             nom = "Rameaux d'épicéa",      rarete = "soigne" },
        { att = "lbdh_skin_garand_neige",              nom = "Sapin sous la neige",   rarete = "distinction" },
        { att = "lbdh_skin_garand_toile_od",           nom = "Toile O.D. et chatterton", rarete = "soigne" },
        { att = "lbdh_skin_garand_m_us_tally",         nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_garand_m_us_bro",           nom = "Big Red One",           rarete = "rare" },
        { att = "lbdh_skin_garand_m_us_29",            nom = "29e division « Blue and Gray »", rarete = "rare" },
        { att = "lbdh_skin_garand_m_us_4id",           nom = "4e division « Ivy »",   rarete = "rare" },
        { att = "lbdh_skin_garand_m_us_normandy",      nom = "Normandy 44",           rarete = "soigne" },
        { att = "lbdh_skin_garand_m_us_bro_tally",     nom = "Big Red One et encoches", rarete = "legendaire" },
    },
    g43 = {
        { att = "lbdh_skin_g43_etat0",                 nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_g43_etat1",                 nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_g43_etat3",                 nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_g43_etat4",                 nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_g43_gravure",               nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_g43_h_trempe",              nom = "Trempe des maîtres",    rarete = "legendaire" },
        { att = "lbdh_skin_g43_h_sculptee",            nom = "Crosse sculptée",       rarete = "legendaire" },
        { att = "lbdh_skin_g43_f_walther_ac44",        nom = "Walther ac 44",         rarete = "rare" },
        { att = "lbdh_skin_g43_f_bleui_1943",          nom = "Bleui de 1943",         rarete = "soigne" },
        { att = "lbdh_skin_g43_f_duv",                 nom = "Berlin-Lübecker duv",   rarete = "soigne" },
        { att = "lbdh_skin_g43_feuillage",             nom = "Feuillage de chêne",    rarete = "distinction" },
        { att = "lbdh_skin_g43_herbes",                nom = "Herbes sèches",         rarete = "soigne" },
        { att = "lbdh_skin_g43_hiver",                 nom = "Bandes d'hiver",        rarete = "distinction" },
        { att = "lbdh_skin_g43_lierre",                nom = "Lierre grimpant",       rarete = "rare" },
        { att = "lbdh_skin_g43_bruyere",               nom = "Bruyère en fleur",      rarete = "rare" },
        { att = "lbdh_skin_g43_zeltbahn",              nom = "Lambeaux de Zeltbahn",  rarete = "rare" },
        { att = "lbdh_skin_g43_m_de_rack",             nom = "Numéro de compagnie",   rarete = "reglementaire" },
        { att = "lbdh_skin_g43_m_de_waa",              nom = "Poinçon de réception",  rarete = "reglementaire" },
        { att = "lbdh_skin_g43_m_de_2pz",              nom = "2. Panzer-Division",    rarete = "rare" },
        { att = "lbdh_skin_g43_m_de_116",              nom = "Windhund",              rarete = "legendaire" },
        { att = "lbdh_skin_g43_m_de_tally",            nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_g43_m_de_grete",            nom = "Grete",                 rarete = "rare" },
    },
    g41 = {
        { att = "lbdh_skin_g41_etat0",                 nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_g41_etat1",                 nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_g41_etat3",                 nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_g41_etat4",                 nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_g41_gravure",               nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_g41_f_walther",             nom = "Walther G 41(W)",       rarete = "rare" },
        { att = "lbdh_skin_g41_f_mauser",              nom = "Mauser G 41(M)",        rarete = "distinction" },
        { att = "lbdh_skin_g41_f_phosphate",           nom = "Phosphaté de campagne", rarete = "soigne" },
        { att = "lbdh_skin_g41_p_rafistole",           nom = "Rafistolé au fil de fer", rarete = "soigne" },
        { att = "lbdh_skin_g41_automne",               nom = "Feuillage d'automne",   rarete = "distinction" },
        { att = "lbdh_skin_g41_herbes",                nom = "Herbes sèches",         rarete = "soigne" },
        { att = "lbdh_skin_g41_hiver",                 nom = "Bandes d'hiver",        rarete = "distinction" },
        { att = "lbdh_skin_g41_lierre",                nom = "Lierre grimpant",       rarete = "rare" },
        { att = "lbdh_skin_g41_tarnnetz",              nom = "Filet et raphia",       rarete = "soigne" },
    },
    m1a1 = {
        { att = "lbdh_skin_m1a1_etat0",                nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_m1a1_etat1",                nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_m1a1_etat3",                nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_m1a1_etat4",                nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_m1a1_gravure",              nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_m1a1_h_trempe",             nom = "Trempe des maîtres",    rarete = "legendaire" },
        { att = "lbdh_skin_m1a1_f_inland",             nom = "Inland 1943",           rarete = "soigne" },
        { att = "lbdh_skin_m1a1_f_rockola",            nom = "Rock-Ola",              rarete = "rare" },
        { att = "lbdh_skin_m1a1_f_underwood",          nom = "Underwood",             rarete = "soigne" },
        { att = "lbdh_skin_m1a1_f_reconditionne",      nom = "Reconditionné arsenal", rarete = "reglementaire" },
        { att = "lbdh_skin_m1a1_herbes",               nom = "Herbes sèches",         rarete = "soigne" },
        { att = "lbdh_skin_m1a1_fougere",              nom = "Fougères",              rarete = "soigne" },
        { att = "lbdh_skin_m1a1_lierre",               nom = "Lierre grimpant",       rarete = "rare" },
        { att = "lbdh_skin_m1a1_neige",                nom = "Sapin sous la neige",   rarete = "distinction" },
        { att = "lbdh_skin_m1a1_toile_od",             nom = "Toile O.D. et chatterton", rarete = "soigne" },
        { att = "lbdh_skin_m1a1_filet",                nom = "Filet de casque garni", rarete = "rare" },
        { att = "lbdh_skin_m1a1_m_us_cartouche",       nom = "Poinçons d'arsenal",    rarete = "reglementaire" },
        { att = "lbdh_skin_m1a1_m_us_pinup",           nom = "Lucky Lady",            rarete = "rare" },
        { att = "lbdh_skin_m1a1_m_us_2ad",             nom = "2e division blindée",   rarete = "rare" },
        { att = "lbdh_skin_m1a1_m_us_3id",             nom = "3e division d'infanterie", rarete = "rare" },
        { att = "lbdh_skin_m1a1_m_us_29",              nom = "29e division « Blue and Gray »", rarete = "rare" },
    },
    stg44 = {
        { att = "lbdh_skin_stg44_etat0",               nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_stg44_etat1",               nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_stg44_etat3",               nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_stg44_etat4",               nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_stg44_gravure",             nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_stg44_h_apparat",           nom = "Pièce d'apparat",       rarete = "heroique" },
        { att = "lbdh_skin_stg44_h_sculptee",          nom = "Crosse sculptée",       rarete = "legendaire" },
        { att = "lbdh_skin_stg44_vertgris",            nom = "Phosphaté vert-gris",   rarete = "soigne" },
        { att = "lbdh_skin_stg44_f_mp43",              nom = "MP 43/1 de 1943",       rarete = "rare" },
        { att = "lbdh_skin_stg44_f_phosphate",         nom = "Phosphaté gris",        rarete = "soigne" },
        { att = "lbdh_skin_stg44_f_hetre",             nom = "Crosse en hêtre",       rarete = "reglementaire" },
        { att = "lbdh_skin_stg44_f_haenel",            nom = "Haenel 1945",           rarete = "soigne" },
        { att = "lbdh_skin_stg44_p_falaise",           nom = "Prise de Falaise",      rarete = "rare" },
        { att = "lbdh_skin_stg44_p_rafistole",         nom = "Rafistolé",             rarete = "soigne" },
        { att = "lbdh_skin_stg44_automne",             nom = "Feuillage d'automne",   rarete = "distinction" },
        { att = "lbdh_skin_stg44_hiver",               nom = "Bandes d'hiver",        rarete = "distinction" },
        { att = "lbdh_skin_stg44_epicea",              nom = "Rameaux d'épicéa",      rarete = "soigne" },
        { att = "lbdh_skin_stg44_fougere",             nom = "Fougères",              rarete = "soigne" },
        { att = "lbdh_skin_stg44_lierre",              nom = "Lierre grimpant",       rarete = "rare" },
        { att = "lbdh_skin_stg44_neige",               nom = "Sapin sous la neige",   rarete = "distinction" },
        { att = "lbdh_skin_stg44_zeltbahn",            nom = "Lambeaux de Zeltbahn",  rarete = "rare" },
        { att = "lbdh_skin_stg44_m_de_rack",           nom = "Numéro de compagnie",   rarete = "reglementaire" },
        { att = "lbdh_skin_stg44_m_de_waa",            nom = "Poinçon de réception",  rarete = "reglementaire" },
        { att = "lbdh_skin_stg44_m_de_gd",             nom = "Großdeutschland",       rarete = "distinction" },
        { att = "lbdh_skin_stg44_m_de_116",            nom = "Windhund",              rarete = "legendaire" },
        { att = "lbdh_skin_stg44_m_de_21pz",           nom = "21. Panzer-Division",   rarete = "rare" },
        { att = "lbdh_skin_stg44_m_de_tally",          nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_stg44_m_de_gd_tally",       nom = "Großdeutschland et encoches", rarete = "legendaire" },
    },
    mkb42w = {
        { att = "lbdh_skin_mkb42w_etat0",              nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_mkb42w_etat1",              nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_mkb42w_etat3",              nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_mkb42w_etat4",              nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_mkb42w_gravure",            nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_mkb42w_h_sculptee",         nom = "Crosse sculptée",       rarete = "legendaire" },
        { att = "lbdh_skin_mkb42w_f_walther",          nom = "Walther 1942",          rarete = "rare" },
        { att = "lbdh_skin_mkb42w_f_phosphate",        nom = "Phosphaté de campagne", rarete = "soigne" },
        { att = "lbdh_skin_mkb42w_f_brut",             nom = "Usé à Kholm",           rarete = "reglementaire" },
        { att = "lbdh_skin_mkb42w_feuillage",          nom = "Feuillage de chêne",    rarete = "distinction" },
        { att = "lbdh_skin_mkb42w_hiver",              nom = "Bandes d'hiver",        rarete = "distinction" },
        { att = "lbdh_skin_mkb42w_epicea",             nom = "Rameaux d'épicéa",      rarete = "soigne" },
        { att = "lbdh_skin_mkb42w_neige",              nom = "Sapin sous la neige",   rarete = "distinction" },
        { att = "lbdh_skin_mkb42w_zeltbahn",           nom = "Lambeaux de Zeltbahn",  rarete = "rare" },
        { att = "lbdh_skin_mkb42w_m_de_gd",            nom = "Großdeutschland",       rarete = "distinction" },
        { att = "lbdh_skin_mkb42w_m_de_tally",         nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_mkb42w_m_de_nom",           nom = "Hans 43",               rarete = "soigne" },
    },
    ithaca = {
        { att = "lbdh_skin_ithaca_etat0",              nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_ithaca_etat1",              nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_ithaca_etat3",              nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_ithaca_etat4",              nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_ithaca_gravure",            nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_ithaca_h_trempe",           nom = "Trempe des maîtres",    rarete = "legendaire" },
        { att = "lbdh_skin_ithaca_f_trench_usmc",      nom = "Trench gun des Marines", rarete = "rare" },
        { att = "lbdh_skin_ithaca_f_commercial",       nom = "Modèle 37 commercial",  rarete = "soigne" },
        { att = "lbdh_skin_ithaca_f_navy",             nom = "US Navy 1943",          rarete = "soigne" },
        { att = "lbdh_skin_ithaca_f_use",              nom = "Garde de dépôt",        rarete = "reglementaire" },
        { att = "lbdh_skin_ithaca_p_mp",               nom = "Military Police",       rarete = "soigne" },
        { att = "lbdh_skin_ithaca_automne",            nom = "Feuillage d'automne",   rarete = "distinction" },
        { att = "lbdh_skin_ithaca_jute",               nom = "Toile de jute",         rarete = "soigne" },
        { att = "lbdh_skin_ithaca_epicea",             nom = "Rameaux d'épicéa",      rarete = "soigne" },
        { att = "lbdh_skin_ithaca_fougere",            nom = "Fougères",              rarete = "soigne" },
        { att = "lbdh_skin_ithaca_bruyere",            nom = "Bruyère en fleur",      rarete = "rare" },
        { att = "lbdh_skin_ithaca_toile_od",           nom = "Toile O.D. et chatterton", rarete = "soigne" },
        { att = "lbdh_skin_ithaca_filet",              nom = "Filet de casque garni", rarete = "rare" },
        { att = "lbdh_skin_ithaca_m_us_rack",          nom = "Numéro de râtelier",    rarete = "reglementaire" },
        { att = "lbdh_skin_ithaca_m_us_nom",           nom = "Betty",                 rarete = "soigne" },
        { att = "lbdh_skin_ithaca_m_us_ranger",        nom = "2e bataillon de Rangers", rarete = "distinction" },
        { att = "lbdh_skin_ithaca_m_us_3id",           nom = "3e division d'infanterie", rarete = "rare" },
        { att = "lbdh_skin_ithaca_m_us_tally",         nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_ithaca_m_us_normandy",      nom = "Normandy 44",           rarete = "soigne" },
    },
    thompson = {
        { att = "lbdh_skin_thompson_etat0",            nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_thompson_etat1",            nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_thompson_etat3",            nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_thompson_etat4",            nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_thompson_gravure",          nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_thompson_h_apparat",        nom = "Pièce d'apparat",       rarete = "heroique" },
        { att = "lbdh_skin_thompson_h_sculptee",       nom = "Crosse sculptée",       rarete = "legendaire" },
        { att = "lbdh_skin_thompson_f_savage",         nom = "Savage Arms",           rarete = "soigne" },
        { att = "lbdh_skin_thompson_f_auto_ordnance",  nom = "Auto-Ordnance Bridgeport", rarete = "rare" },
        { att = "lbdh_skin_thompson_f_bouleau",        nom = "Crosse en bouleau",     rarete = "reglementaire" },
        { att = "lbdh_skin_thompson_p_chatterton",     nom = "Chatterton et fil de fer", rarete = "soigne" },
        { att = "lbdh_skin_thompson_feuillage",        nom = "Feuillage de chêne",    rarete = "distinction" },
        { att = "lbdh_skin_thompson_automne",          nom = "Feuillage d'automne",   rarete = "distinction" },
        { att = "lbdh_skin_thompson_jute",             nom = "Toile de jute",         rarete = "soigne" },
        { att = "lbdh_skin_thompson_neige",            nom = "Sapin sous la neige",   rarete = "distinction" },
        { att = "lbdh_skin_thompson_toile_od",         nom = "Toile O.D. et chatterton", rarete = "soigne" },
        { att = "lbdh_skin_thompson_filet",            nom = "Filet de casque garni", rarete = "rare" },
        { att = "lbdh_skin_thompson_m_us_rack",        nom = "Numéro de râtelier",    rarete = "reglementaire" },
        { att = "lbdh_skin_thompson_m_us_ranger",      nom = "2e bataillon de Rangers", rarete = "distinction" },
        { att = "lbdh_skin_thompson_m_us_bro",         nom = "Big Red One",           rarete = "rare" },
        { att = "lbdh_skin_thompson_m_us_pinup",       nom = "Lucky Lady",            rarete = "rare" },
        { att = "lbdh_skin_thompson_m_us_tally",       nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_thompson_m_us_normandy",    nom = "Normandy 44",           rarete = "soigne" },
        { att = "lbdh_skin_thompson_m_us_82",          nom = "82e Airborne",          rarete = "distinction" },
    },
    tommy = {
        { att = "lbdh_skin_tommy_etat0",               nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_tommy_etat1",               nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_tommy_etat3",               nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_tommy_etat4",               nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_tommy_gravure",             nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_tommy_h_trempe",            nom = "Trempe des maîtres",    rarete = "legendaire" },
        { att = "lbdh_skin_tommy_f_colt_1921",         nom = "Colt 1921 bleui",       rarete = "distinction" },
        { att = "lbdh_skin_tommy_f_savage_1928",       nom = "M1928A1 Savage",        rarete = "soigne" },
        { att = "lbdh_skin_tommy_f_navy_1928",         nom = "Modèle Navy 1928",      rarete = "rare" },
        { att = "lbdh_skin_tommy_f_bouleau",           nom = "Crosse en bouleau",     rarete = "reglementaire" },
        { att = "lbdh_skin_tommy_herbes",              nom = "Herbes sèches",         rarete = "soigne" },
        { att = "lbdh_skin_tommy_jute",                nom = "Toile de jute",         rarete = "soigne" },
        { att = "lbdh_skin_tommy_epicea",              nom = "Rameaux d'épicéa",      rarete = "soigne" },
        { att = "lbdh_skin_tommy_lierre",              nom = "Lierre grimpant",       rarete = "rare" },
        { att = "lbdh_skin_tommy_bruyere",             nom = "Bruyère en fleur",      rarete = "rare" },
        { att = "lbdh_skin_tommy_neige",               nom = "Sapin sous la neige",   rarete = "distinction" },
        { att = "lbdh_skin_tommy_filet",               nom = "Filet de casque garni", rarete = "rare" },
        { att = "lbdh_skin_tommy_m_us_rack",           nom = "Numéro de râtelier",    rarete = "reglementaire" },
        { att = "lbdh_skin_tommy_m_us_pinup",          nom = "Lucky Lady",            rarete = "rare" },
        { att = "lbdh_skin_tommy_m_us_nom",            nom = "Betty",                 rarete = "soigne" },
        { att = "lbdh_skin_tommy_m_us_3id",            nom = "3e division d'infanterie", rarete = "rare" },
        { att = "lbdh_skin_tommy_m_us_2ad",            nom = "2e division blindée",   rarete = "rare" },
        { att = "lbdh_skin_tommy_m_us_pique",          nom = "As de pique",           rarete = "rare" },
        { att = "lbdh_skin_tommy_m_us_tally",          nom = "Encoches",              rarete = "soigne" },
    },
    mp40 = {
        { att = "lbdh_skin_mp40_etat0",                nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_mp40_etat1",                nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_mp40_etat3",                nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_mp40_etat4",                nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_mp40_gravure",              nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_mp40_h_apparat",            nom = "Pièce d'apparat",       rarete = "heroique" },
        { att = "lbdh_skin_mp40_chaulage",             nom = "Chaulage d'hiver",      rarete = "distinction" },
        { att = "lbdh_skin_mp40_f_mp38",               nom = "MP 38 bleui",           rarete = "rare" },
        { att = "lbdh_skin_mp40_f_bakelite_rouge",     nom = "Bakélite brun-rouge",   rarete = "soigne" },
        { att = "lbdh_skin_mp40_f_steyr",              nom = "Steyr bnz 1944",        rarete = "soigne" },
        { att = "lbdh_skin_mp40_f_fin_guerre",         nom = "Erma 1945",             rarete = "reglementaire" },
        { att = "lbdh_skin_mp40_m_de_rack",            nom = "Numéro de compagnie",   rarete = "reglementaire" },
        { att = "lbdh_skin_mp40_m_de_edelweiss",       nom = "Edelweiss",             rarete = "distinction" },
        { att = "lbdh_skin_mp40_m_de_lehr",            nom = "Panzer-Lehr-Division",  rarete = "rare" },
    },
    mp34 = {
        { att = "lbdh_skin_mp34_etat0",                nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_mp34_etat1",                nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_mp34_etat3",                nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_mp34_etat4",                nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_mp34_gravure",              nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_mp34_f_steyr_solothurn",    nom = "Steyr-Solothurn bleui", rarete = "rare" },
        { att = "lbdh_skin_mp34_f_police",             nom = "Police autrichienne",   rarete = "soigne" },
        { att = "lbdh_skin_mp34_f_fin_guerre",         nom = "Fin de guerre",         rarete = "reglementaire" },
        { att = "lbdh_skin_mp34_feuillage",            nom = "Feuillage de chêne",    rarete = "distinction" },
        { att = "lbdh_skin_mp34_lierre",               nom = "Lierre grimpant",       rarete = "rare" },
        { att = "lbdh_skin_mp34_neige",                nom = "Sapin sous la neige",   rarete = "distinction" },
        { att = "lbdh_skin_mp34_zeltbahn",             nom = "Lambeaux de Zeltbahn",  rarete = "rare" },
        { att = "lbdh_skin_mp34_tarnnetz",             nom = "Filet et raphia",       rarete = "soigne" },
        { att = "lbdh_skin_mp34_m_de_rack",            nom = "Numéro de compagnie",   rarete = "reglementaire" },
        { att = "lbdh_skin_mp34_m_de_edelweiss",       nom = "Edelweiss",             rarete = "distinction" },
        { att = "lbdh_skin_mp34_m_de_2pz",             nom = "2. Panzer-Division",    rarete = "rare" },
        { att = "lbdh_skin_mp34_m_de_grete",           nom = "Grete",                 rarete = "rare" },
    },
    m3 = {
        { att = "lbdh_skin_m3_etat0",                  nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_m3_etat1",                  nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_m3_etat3",                  nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_m3_etat4",                  nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_m3_f_guide_lamp",           nom = "Guide Lamp 1943",       rarete = "soigne" },
        { att = "lbdh_skin_m3_f_brut",                 nom = "Sortie de chaîne",      rarete = "reglementaire" },
        { att = "lbdh_skin_m3_p_cobra_king",           nom = "Cobra King",            rarete = "rare" },
        { att = "lbdh_skin_m3_m_us_82",                nom = "82e Airborne",          rarete = "distinction" },
        { att = "lbdh_skin_m3_m_us_2ad",               nom = "2e division blindée",   rarete = "rare" },
        { att = "lbdh_skin_m3_m_us_pinup",             nom = "Lucky Lady",            rarete = "rare" },
        { att = "lbdh_skin_m3_m_us_ranger",            nom = "2e bataillon de Rangers", rarete = "distinction" },
    },
    c96_carbine = {
        { att = "lbdh_skin_c96_carbine_etat0",         nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_c96_carbine_etat1",         nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_c96_carbine_etat3",         nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_c96_carbine_etat4",         nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_c96_carbine_gravure",       nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_c96_carbine_f_commercial",  nom = "Schnellfeuer commercial", rarete = "rare" },
        { att = "lbdh_skin_c96_carbine_f_hetre",       nom = "Crosse en hêtre",       rarete = "soigne" },
        { att = "lbdh_skin_c96_carbine_f_chine",       nom = "Copie chinoise",        rarete = "reglementaire" },
        { att = "lbdh_skin_c96_carbine_automne",       nom = "Feuillage d'automne",   rarete = "distinction" },
        { att = "lbdh_skin_c96_carbine_lierre",        nom = "Lierre grimpant",       rarete = "rare" },
        { att = "lbdh_skin_c96_carbine_bruyere",       nom = "Bruyère en fleur",      rarete = "rare" },
        { att = "lbdh_skin_c96_carbine_zeltbahn",      nom = "Lambeaux de Zeltbahn",  rarete = "rare" },
        { att = "lbdh_skin_c96_carbine_tarnnetz",      nom = "Filet et raphia",       rarete = "soigne" },
        { att = "lbdh_skin_c96_carbine_m_de_rack",     nom = "Numéro de compagnie",   rarete = "reglementaire" },
        { att = "lbdh_skin_c96_carbine_m_de_grete",    nom = "Grete",                 rarete = "rare" },
        { att = "lbdh_skin_c96_carbine_m_de_tally",    nom = "Encoches",              rarete = "soigne" },
    },
    bar = {
        { att = "lbdh_skin_bar_etat0",                 nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_bar_etat1",                 nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_bar_etat3",                 nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_bar_etat4",                 nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_bar_gravure",               nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_bar_h_sculptee",            nom = "Crosse sculptée",       rarete = "legendaire" },
        { att = "lbdh_skin_bar_f_new_england",         nom = "New England Small Arms", rarete = "soigne" },
        { att = "lbdh_skin_bar_f_ibm",                 nom = "IBM 1944",              rarete = "rare" },
        { att = "lbdh_skin_bar_f_winchester_1918",     nom = "Winchester 1918 bleui", rarete = "distinction" },
        { att = "lbdh_skin_bar_f_bouleau",             nom = "Crosse en bouleau",     rarete = "reglementaire" },
        { att = "lbdh_skin_bar_p_omaha",               nom = "Omaha Beach",           rarete = "rare" },
        { att = "lbdh_skin_bar_feuillage",             nom = "Feuillage de chêne",    rarete = "distinction" },
        { att = "lbdh_skin_bar_automne",               nom = "Feuillage d'automne",   rarete = "distinction" },
        { att = "lbdh_skin_bar_jute",                  nom = "Toile de jute",         rarete = "soigne" },
        { att = "lbdh_skin_bar_fougere",               nom = "Fougères",              rarete = "soigne" },
        { att = "lbdh_skin_bar_toile_od",              nom = "Toile O.D. et chatterton", rarete = "soigne" },
        { att = "lbdh_skin_bar_filet",                 nom = "Filet de casque garni", rarete = "rare" },
        { att = "lbdh_skin_bar_m_us_29",               nom = "29e division « Blue and Gray »", rarete = "rare" },
        { att = "lbdh_skin_bar_m_us_4id",              nom = "4e division « Ivy »",   rarete = "rare" },
        { att = "lbdh_skin_bar_m_us_tally",            nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_bar_m_us_bro_tally",        nom = "Big Red One et encoches", rarete = "legendaire" },
    },
    mg42 = {
        { att = "lbdh_skin_mg42_etat0",                nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_mg42_etat1",                nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_mg42_etat3",                nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_mg42_etat4",                nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_mg42_f_laque_noir",         nom = "Laqué noir d'usine",    rarete = "rare" },
        { att = "lbdh_skin_mg42_f_phosphate",          nom = "Phosphaté gris",        rarete = "soigne" },
        { att = "lbdh_skin_mg42_f_gustloff",           nom = "Gustloff-Werke 1944",   rarete = "reglementaire" },
    },
    mg34 = {
        { att = "lbdh_skin_mg34_etat0",                nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_mg34_etat1",                nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_mg34_etat3",                nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_mg34_etat4",                nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_mg34_f_bleui_1936",         nom = "Bleui d'avant-guerre",  rarete = "rare" },
        { att = "lbdh_skin_mg34_f_phosphate_1944",     nom = "Phosphaté 1944",        rarete = "soigne" },
        { att = "lbdh_skin_mg34_f_sable_dak",          nom = "Sable Afrikakorps",     rarete = "distinction" },
        { att = "lbdh_skin_mg34_hiver",                nom = "Bandes d'hiver",        rarete = "distinction" },
        { att = "lbdh_skin_mg34_fougere",              nom = "Fougères",              rarete = "soigne" },
        { att = "lbdh_skin_mg34_lierre",               nom = "Lierre grimpant",       rarete = "rare" },
        { att = "lbdh_skin_mg34_bruyere",              nom = "Bruyère en fleur",      rarete = "rare" },
        { att = "lbdh_skin_mg34_neige",                nom = "Sapin sous la neige",   rarete = "distinction" },
        { att = "lbdh_skin_mg34_tarnnetz",             nom = "Filet et raphia",       rarete = "soigne" },
        { att = "lbdh_skin_mg34_m_de_edelweiss",       nom = "Edelweiss",             rarete = "distinction" },
        { att = "lbdh_skin_mg34_m_de_gd",              nom = "Großdeutschland",       rarete = "distinction" },
        { att = "lbdh_skin_mg34_m_de_tally",           nom = "Encoches",              rarete = "soigne" },
    },
    m1919 = {
        { att = "lbdh_skin_m1919_etat0",               nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_m1919_etat1",               nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_m1919_etat3",               nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_m1919_etat4",               nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_m1919_f_parkerise_noir",    nom = "Parkérisé noir",        rarete = "soigne" },
        { att = "lbdh_skin_m1919_f_buffalo_arms",      nom = "Buffalo Arms 1943",     rarete = "soigne" },
        { att = "lbdh_skin_m1919_f_saginaw",           nom = "Saginaw Steering Gear", rarete = "rare" },
        { att = "lbdh_skin_m1919_m_us_2ad",            nom = "2e division blindée",   rarete = "rare" },
        { att = "lbdh_skin_m1919_m_us_29",             nom = "29e division « Blue and Gray »", rarete = "rare" },
        { att = "lbdh_skin_m1919_m_us_bro",            nom = "Big Red One",           rarete = "rare" },
    },
    waw_m1919 = {
        { att = "lbdh_skin_waw_m1919_etat0",           nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_waw_m1919_etat1",           nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_waw_m1919_etat3",           nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_waw_m1919_etat4",           nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_waw_m1919_f_rock_island",   nom = "Rock Island Arsenal",   rarete = "rare" },
        { att = "lbdh_skin_waw_m1919_f_gris_vert",     nom = "Parkérisé gris-vert",   rarete = "soigne" },
        { att = "lbdh_skin_waw_m1919_f_peint_od",      nom = "Peint vert olive",      rarete = "soigne" },
        { att = "lbdh_skin_waw_m1919_p_special_delivery", nom = "Special Delivery",      rarete = "rare" },
        { att = "lbdh_skin_waw_m1919_m_us_4id",        nom = "4e division « Ivy »",   rarete = "rare" },
        { att = "lbdh_skin_waw_m1919_m_us_3id",        nom = "3e division d'infanterie", rarete = "rare" },
        { att = "lbdh_skin_waw_m1919_m_us_82",         nom = "82e Airborne",          rarete = "distinction" },
    },
    luger = {
        { att = "lbdh_skin_luger_etat0",               nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_luger_etat1",               nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_luger_etat3",               nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_luger_etat4",               nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_luger_gravure",             nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_luger_h_apparat",           nom = "Pièce d'apparat",       rarete = "heroique" },
        { att = "lbdh_skin_luger_kriegsmarine",        nom = "Bleui Kriegsmarine",    rarete = "soigne" },
        { att = "lbdh_skin_luger_f_dwm_1917",          nom = "DWM 1917 Artillerie",   rarete = "rare" },
        { att = "lbdh_skin_luger_f_byf41",             nom = "Mauser byf 41",         rarete = "soigne" },
        { att = "lbdh_skin_luger_f_krieghoff",         nom = "Krieghoff de la Luftwaffe", rarete = "distinction" },
        { att = "lbdh_skin_luger_f_erfurt",            nom = "Erfurt 1916",           rarete = "reglementaire" },
        { att = "lbdh_skin_luger_p_ivoire",            nom = "Plaquettes d'ivoire",   rarete = "legendaire" },
        { att = "lbdh_skin_luger_p_nickel",            nom = "Luger nickelé",         rarete = "legendaire" },
        { att = "lbdh_skin_luger_m_de_waa",            nom = "Poinçon de réception",  rarete = "reglementaire" },
        { att = "lbdh_skin_luger_m_de_nom",            nom = "Hans 43",               rarete = "soigne" },
        { att = "lbdh_skin_luger_m_de_tally",          nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_luger_m_de_grete",          nom = "Grete",                 rarete = "rare" },
    },
    p38 = {
        { att = "lbdh_skin_p38_etat0",                 nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_p38_etat1",                 nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_p38_etat3",                 nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_p38_etat4",                 nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_p38_gravure",               nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_p38_f_ac41",                nom = "Walther ac 41",         rarete = "rare" },
        { att = "lbdh_skin_p38_f_cyq",                 nom = "Spreewald cyq",         rarete = "soigne" },
        { att = "lbdh_skin_p38_f_svw45",               nom = "Mauser svw 45",         rarete = "soigne" },
        { att = "lbdh_skin_p38_f_byf44",               nom = "Mauser byf 44",         rarete = "reglementaire" },
        { att = "lbdh_skin_p38_p_rouge",               nom = "Plaquettes rouges de 1940", rarete = "rare" },
        { att = "lbdh_skin_p38_m_de_waa",              nom = "Poinçon de réception",  rarete = "reglementaire" },
        { att = "lbdh_skin_p38_m_de_tally",            nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_p38_m_de_nom",              nom = "Hans 43",               rarete = "soigne" },
    },
    m1911 = {
        { att = "lbdh_skin_m1911_etat0",               nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_m1911_etat1",               nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_m1911_etat3",               nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_m1911_etat4",               nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_m1911_gravure",             nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_m1911_h_apparat",           nom = "Pièce d'apparat",       rarete = "heroique" },
        { att = "lbdh_skin_m1911_f_colt_commercial",   nom = "Colt commercial bleui", rarete = "rare" },
        { att = "lbdh_skin_m1911_f_remington_rand",    nom = "Remington Rand 1943",   rarete = "soigne" },
        { att = "lbdh_skin_m1911_f_union_switch",      nom = "Union Switch & Signal", rarete = "distinction" },
        { att = "lbdh_skin_m1911_p_ivoire",            nom = "Ivoire du général",     rarete = "legendaire" },
        { att = "lbdh_skin_m1911_p_nickel",            nom = "Nickel d'officier",     rarete = "legendaire" },
        { att = "lbdh_skin_m1911_m_us_nom",            nom = "Betty",                 rarete = "soigne" },
        { att = "lbdh_skin_m1911_m_us_tally",          nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_m1911_m_us_pique",          nom = "As de pique",           rarete = "rare" },
        { att = "lbdh_skin_m1911_m_us_82",             nom = "82e Airborne",          rarete = "distinction" },
    },
    browninghp = {
        { att = "lbdh_skin_browninghp_etat0",          nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_browninghp_etat1",          nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_browninghp_etat3",          nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_browninghp_etat4",          nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_browninghp_gravure",        nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_browninghp_f_inglis",       nom = "Inglis canadien",       rarete = "soigne" },
        { att = "lbdh_skin_browninghp_f_fn_1935",      nom = "FN d'avant-guerre",     rarete = "rare" },
        { att = "lbdh_skin_browninghp_f_p640b",        nom = "Pistole 640(b)",        rarete = "reglementaire" },
        { att = "lbdh_skin_browninghp_p_sweetheart",   nom = "Sweetheart",            rarete = "distinction" },
        { att = "lbdh_skin_browninghp_p_liberation",   nom = "Libération 1944",       rarete = "rare" },
    },
    c96 = {
        { att = "lbdh_skin_c96_etat0",                 nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_c96_etat1",                 nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_c96_etat3",                 nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_c96_etat4",                 nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_c96_gravure",               nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_c96_f_commercial",          nom = "Commercial bleui",      rarete = "rare" },
        { att = "lbdh_skin_c96_f_bolo",                nom = "Bolo Mauser",           rarete = "soigne" },
        { att = "lbdh_skin_c96_f_prussien_1916",       nom = "Prussien 1916",         rarete = "reglementaire" },
        { att = "lbdh_skin_c96_p_red9",                nom = "Red 9",                 rarete = "rare" },
        { att = "lbdh_skin_c96_p_ronce",               nom = "Ronce et bleu feu",     rarete = "rare" },
        { att = "lbdh_skin_c96_m_red9",                nom = "Red 9",                 rarete = "distinction" },
        { att = "lbdh_skin_c96_m_de_waa",              nom = "Poinçon de réception",  rarete = "reglementaire" },
        { att = "lbdh_skin_c96_m_de_tally",            nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_c96_m_de_nom",              nom = "Hans 43",               rarete = "soigne" },
    },
    ppk = {
        { att = "lbdh_skin_ppk_etat0",                 nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_ppk_etat1",                 nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_ppk_etat3",                 nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_ppk_etat4",                 nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_ppk_f_commercial",          nom = "Walther commercial bleui", rarete = "soigne" },
        { att = "lbdh_skin_ppk_f_nickele",             nom = "Nickelé",               rarete = "distinction" },
        { att = "lbdh_skin_ppk_f_police",              nom = "Police 1938",           rarete = "reglementaire" },
        { att = "lbdh_skin_ppk_p_nacre",               nom = "Nacre et nickel",       rarete = "legendaire" },
        { att = "lbdh_skin_ppk_m_de_nom",              nom = "Hans 43",               rarete = "soigne" },
        { att = "lbdh_skin_ppk_m_de_tally",            nom = "Encoches",              rarete = "soigne" },
    },
    sw1917 = {
        { att = "lbdh_skin_sw1917_etat0",              nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_sw1917_etat1",              nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_sw1917_etat3",              nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_sw1917_etat4",              nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_sw1917_gravure",            nom = "Gravure d'armurier",    rarete = "legendaire" },
        { att = "lbdh_skin_sw1917_h_trempe",           nom = "Trempe des maîtres",    rarete = "legendaire" },
        { att = "lbdh_skin_sw1917_f_commercial",       nom = "Smith & Wesson commercial", rarete = "rare" },
        { att = "lbdh_skin_sw1917_f_parkerise",        nom = "Parkérisé de réforme",  rarete = "soigne" },
        { att = "lbdh_skin_sw1917_f_bresil_1937",      nom = "Contrat brésilien 1937", rarete = "distinction" },
        { att = "lbdh_skin_sw1917_p_cerf",             nom = "Corne de cerf",         rarete = "rare" },
        { att = "lbdh_skin_sw1917_m_us_nom",           nom = "Betty",                 rarete = "soigne" },
        { att = "lbdh_skin_sw1917_m_us_tally",         nom = "Encoches",              rarete = "soigne" },
        { att = "lbdh_skin_sw1917_m_us_bro",           nom = "Big Red One",           rarete = "rare" },
    },
    bazooka = {
        { att = "lbdh_skin_bazooka_etat0",             nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_bazooka_etat1",             nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_bazooka_etat3",             nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_bazooka_etat4",             nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_bazooka_f_od_neuf",         nom = "Vert olive neuf",       rarete = "soigne" },
        { att = "lbdh_skin_bazooka_f_sable",           nom = "Peint sable, Italie",   rarete = "rare" },
        { att = "lbdh_skin_bazooka_f_chaux",           nom = "Chaulage d'hiver",      rarete = "distinction" },
        { att = "lbdh_skin_bazooka_p_rosie",           nom = "Rosie the Rocketer",    rarete = "distinction" },
        { att = "lbdh_skin_bazooka_m_us_2ad",          nom = "2e division blindée",   rarete = "rare" },
        { att = "lbdh_skin_bazooka_m_us_29",           nom = "29e division « Blue and Gray »", rarete = "rare" },
    },
    waw_bazooka = {
        { att = "lbdh_skin_waw_bazooka_etat0",         nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_waw_bazooka_etat1",         nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_waw_bazooka_etat3",         nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_waw_bazooka_etat4",         nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_waw_bazooka_f_od",          nom = "Vert olive M9",         rarete = "soigne" },
        { att = "lbdh_skin_waw_bazooka_f_sable",       nom = "Peint sable",           rarete = "rare" },
        { att = "lbdh_skin_waw_bazooka_f_chaux",       nom = "Chaulage d'hiver",      rarete = "distinction" },
        { att = "lbdh_skin_waw_bazooka_m_baz_pochoir", nom = "Désignation au pochoir", rarete = "soigne" },
        { att = "lbdh_skin_waw_bazooka_m_us_82",       nom = "82e Airborne",          rarete = "distinction" },
        { att = "lbdh_skin_waw_bazooka_m_us_bro",      nom = "Big Red One",           rarete = "rare" },
    },
    panzerschreck = {
        { att = "lbdh_skin_panzerschreck_etat0",       nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_panzerschreck_etat1",       nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_panzerschreck_etat3",       nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_panzerschreck_etat4",       nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_panzerschreck_f_panzergrau", nom = "Gris panzer 1943",      rarete = "soigne" },
        { att = "lbdh_skin_panzerschreck_f_dunkelgelb", nom = "Dunkelgelb uni",        rarete = "rare" },
        { att = "lbdh_skin_panzerschreck_f_chaux",     nom = "Chaulage d'hiver",      rarete = "distinction" },
        { att = "lbdh_skin_panzerschreck_m_de_rack",   nom = "Numéro de compagnie",   rarete = "reglementaire" },
        { att = "lbdh_skin_panzerschreck_m_de_2pz",    nom = "2. Panzer-Division",    rarete = "rare" },
        { att = "lbdh_skin_panzerschreck_m_de_21pz",   nom = "21. Panzer-Division",   rarete = "rare" },
        { att = "lbdh_skin_panzerschreck_m_de_116",    nom = "Windhund",              rarete = "legendaire" },
    },
    panzerfaust = {
        { att = "lbdh_skin_panzerfaust_etat0",         nom = "Sortie d'arsenal",      rarete = "rare" },
        { att = "lbdh_skin_panzerfaust_etat1",         nom = "Bien entretenue",       rarete = "reglementaire" },
        { att = "lbdh_skin_panzerfaust_etat3",         nom = "Usure de campagne",     rarete = "reglementaire" },
        { att = "lbdh_skin_panzerfaust_etat4",         nom = "Vétérane du front",     rarete = "reglementaire" },
        { att = "lbdh_skin_panzerfaust_f_dunkelgelb",  nom = "Dunkelgelb uni",        rarete = "soigne" },
        { att = "lbdh_skin_panzerfaust_f_ral6003",     nom = "Vert olive RAL 6003",   rarete = "rare" },
        { att = "lbdh_skin_panzerfaust_f_chaux",       nom = "Chaulage d'hiver",      rarete = "distinction" },
        { att = "lbdh_skin_panzerfaust_p_feuerstrahl", nom = "Achtung! Feuerstrahl!", rarete = "reglementaire" },
        { att = "lbdh_skin_panzerfaust_m_pf_achtung",  nom = "Achtung ! Feuerstrahl !", rarete = "soigne" },
        { att = "lbdh_skin_panzerfaust_m_de_rack",     nom = "Numéro de compagnie",   rarete = "reglementaire" },
        { att = "lbdh_skin_panzerfaust_m_de_lehr",     nom = "Panzer-Lehr-Division",  rarete = "rare" },
        { att = "lbdh_skin_panzerfaust_m_de_116",      nom = "Windhund",              rarete = "legendaire" },
    },
}

-- Finitions (accessoires ARC9 de arc9_lbdh/.../attachments_bulk/lbdh_finitions.lua)
C.Finitions = {
    fusil = {
        { att = "lbdh_finition_neuve", nom = "Arme neuve", rarete = "rare" },
        { att = "lbdh_finition_metal", nom = "Métal neuf", rarete = "soigne" },
        { att = "lbdh_finition_bois",  nom = "Bois neuf",  rarete = "soigne" },
    },
    ppk = {
        { att = "lbdh_finition_ppk_acier", nom = "Gravure acier", rarete = "distinction" },
        { att = "lbdh_finition_ppk_or",    nom = "Gravure or",    rarete = "legendaire" },
    },
}

-- Peintures unies RETIREES le 23/09 (sa demande) : accessoires et textures sortis du pack.
-- La table reste, vide, car sh_catalogue la parcourt pour les familles marquees `peintures`.
C.Peintures = {}

-- Extras de la boutique (addon lbdh_extras), donnes par LBDH_Extras.Grant.
C.Extras = {
    -- 01/10 (sa demande) : Titre RP et Tenue d'apparat retires des caisses (ils restent dans lbdh_extras).
    -- 28/09 (sa demande) : la guitare (lbdh_extras la donne a chaque apparition ; tiree seulement si l'arme
    -- existe sur le serveur).
    { extra = "guitare", nom = "Guitare",         rarete = "distinction", arme = "guitar_stalker" },
    -- 18/12 (sa demande : « legendaire ou heroique, a toi de voir » ; Legendaire, la Valise n'a pas d'Heroique) :
    -- un paquet neuf a chaque deploiement (lbdh_extras), Juno cote Axe, Lucky Strike sinon (lbdh_biere_cigarettes).
    -- arme : la classe de base, pour le visuel et pour verifier que l'addon est la. caisses : la Valise seulement.
    { extra = "cigarettes", nom = "Paquet de cigarettes", rarete = "legendaire", arme = "lbdh_cigarettes_base",
        poids = 2, caisses = { extras = true } },
}

-- Lots repetables tires comme les autres objets (type argent DarkRP ou xp).
-- poids : chances relatives face a un skin (poids 1) de la meme rarete.
C.Lots = {
    -- 01/10 (sa demande) : « Prime de solde » (250 $) et « Rapport d'etat » (300 XP, une douzaine de minutes de
    -- jeu, rien passe le niveau 10) retires ; des gains d'argent plus parlants, plus rares a mesure qu'ils montent.
    { id = "argent1000",  nom = "+1 000 $",  type = "argent", valeur = 1000,  rarete = "reglementaire", poids = 4 },
    { id = "argent2000",  nom = "+2 000 $",  type = "argent", valeur = 2000,  rarete = "soigne",        poids = 3 },
    { id = "argent5000",  nom = "+5 000 $",  type = "argent", valeur = 5000,  rarete = "rare",          poids = 3 },
    { id = "argent10000", nom = "+10 000 $", type = "argent", valeur = 10000, rarete = "distinction",   poids = 2 },
    -- 28/09 (sa demande) : des niveaux du systeme de niveaux (addLevels : l'XP en trop d'un niveau est perdue,
    -- ContinueXP = false, d'ou des niveaux entiers plutot que de l'XP) et l'« Affichage de medaille » du pack
    -- Tebex (une demande a choisir avec !mamedaille, validee par la direction).
    { id = "niveau1",   nom = "Promotion : +1 niveau",          type = "niveaux", valeur = 1, rarete = "rare",        poids = 3 },
    { id = "niveau2",   nom = "Citation : +2 niveaux",          type = "niveaux", valeur = 2, rarete = "distinction", poids = 3 },
    { id = "niveau3",   nom = "Tableau d'honneur : +3 niveaux", type = "niveaux", valeur = 3, rarete = "legendaire",  poids = 2 },
    { id = "affichage", nom = "Affichage de médaille",          type = "medaille", valeur = 1, rarete = "legendaire", poids = 2 },
    -- 18/12 (sa demande : « la biere dans rare car c'est un objet limite ; tu la reclames, tu l'as dans ton inventaire
    -- et ca te l'enleve si tu changes de job ») : une bouteille par reclamation (les autres attendent dans le Paquetage),
    -- donnee en main (Hofbrau ou Pschorr cote Axe, Pabst ou Schlitz sinon), perdue au changement de poste ou a la mort
    -- comme toute arme DarkRP. arme : classe de base, pour le visuel. caisses : la Valise seulement.
    { id = "biere",     nom = "Bière",                          type = "biere",    valeur = 1, rarete = "rare",       poids = 3,
        arme = "lbdh_biere_base", caisses = { extras = true } },
}

-- Abonnement Premium (sv_premium.lua) : points verses d'un coup a chaque paiement (achat, puis chaque
-- renouvellement mensuel) ; PAS le grade premium, que le Premium 24 h donne aussi. 01/10, sa demande : 250 a
-- l'achat au lieu de 500 par semaine. jours : duree d'un achat ou d'un renouvellement.
C.Premium = { points = 250, jours = 31 }

-- Points au temps de jeu (sv_temps.lua). 01/10, sa demande : « gagner des points boutique en fonction du temps
-- passe sur le serveur, 5 points par heure, le double pour les staff en service » (l'Officier payeur, argent ->
-- points, est retire le meme jour). points : verses a chaque heure pleine de jeu ; staff : vitesse du job Staff
-- (staff en service, comme le TAB) ; inactif : secondes sans touche ni souris apres lesquelles le temps ne compte
-- plus (AFK).
-- 05/10, sa demande : « multiplie par 2 le nombre de points gagnes par heure et fais un job AFK qui donne 15 par
-- heure » : 10 points par heure (20 en job Staff) ; afk : points par heure du job AFK (TEAM_AFK, isAFK), qui compte
-- meme sans bouger.
-- 05/10 (sa demande : « plus de points pour les staffs en service en fonction du grade, paliers de 5 points a partir
-- de 15 ») : grades = points par heure du job Staff selon le grade SAM (hierarchie lbdh_staff_ranks, animateurs
-- exclus : ils ne sont pas staff). Un grade absent de la liste (pas staff) gagne au rythme normal dans le job Staff.
-- Fondateur (superadmin), developpeur : pas de palier (05/10, sa reponse : « pas besoin pour fonda et co fonda »).
-- Responsable staff et cofondateur n'existent plus depuis la refonte v7 des grades (05/10).
-- staff : ancien multiplicateur, plus utilise que si grades manque.
C.TempsDeJeu = { points = 10, heure = 3600, staff = 2, inactif = 600, afk = 15,
    grades = {
        helpeur = 15, moderateur = 20, administrateur = 25, admin = 25, super_admin = 30,
    },
}

-- Conversion de l'argent du serveur (DarkRP) en points de caisses (22/11, sa demande : « un onglet dans les points
-- de caisses pour convertir l'argent en points, genre 100 000 = 100 points et 500 000 = 600 points »). Onglet
-- « Conversion » du menu (cl_ecran_change.lua), verifie et applique par le serveur (sv_change.lua).
-- paliers : montants fixes, du plus petit au plus gros (12 au plus) ; le menu affiche le bonus de chacun par rapport
-- au taux du premier (500 000 $ -> 600 points au lieu de 500 : « +20 % offerts »).
-- plafond : $ convertis au plus par joueur sur 7 jours glissants (il protege les packs de points de la boutique :
-- sans lui un compte a 10 M$ sortirait 12 000 points d'un coup) ; 0 = pas de plafond. 22/11, sa reponse :
-- « 1 000 000 par semaine » (deux fois le gros palier : 1 200 points par semaine au plus).
C.Change = {
    paliers = {
        { montant = 100000, points = 100 },
        { montant = 500000, points = 600 },
    },
    plafond = 1000000,
}

-- Paliers valides de la conversion (montant et points entiers, positifs), dans l'ordre de la configuration.
function LBDH_Caisses.PaliersChange()
    local out = {}
    for _, p in ipairs(C.Change and C.Change.paliers or {}) do
        local montant, points = math.floor(tonumber(p.montant) or 0), math.floor(tonumber(p.points) or 0)
        if montant > 0 and points > 0 and #out < 12 then out[#out + 1] = { montant = montant, points = points } end
    end
    return out
end

-- Bonus d'un palier (en %, arrondi) par rapport au taux du premier palier ; 0 pour le premier.
function LBDH_Caisses.BonusChange(palier, paliers)
    local base = (paliers or LBDH_Caisses.PaliersChange())[1]
    if not base or not palier then return 0 end
    return math.max(0, math.floor((palier.points / palier.montant) / (base.points / base.montant) * 100 - 100 + 0.5))
end

-- Lot de repli quand un joueur possede deja tout ce que la rarete tiree contient.
C.Repli = {
    reglementaire = { type = "argent", valeur = 250 },
    soigne        = { type = "argent", valeur = 500 },
    rare          = { type = "argent", valeur = 1000 },
    distinction   = { type = "argent", valeur = 2000 },
    legendaire    = { type = "argent", valeur = 5000 },
    heroique      = { type = "argent", valeur = 10000 },
}

-- Cote de chaque rarete (points) : le prix conseille au marche, affiche sur les cartes et propose par defaut
-- dans une annonce. Jusqu'au 25/09 c'etait aussi ce que rapportait la vente instantanee.
C.Valeurs = { reglementaire = 10, soigne = 22, rare = 55, distinction = 125, legendaire = 300, heroique = 750 }

-- Vente instantanee (reprise d'un skin contre des points) : COUPEE le 25/09 a sa demande (« faut enlever la
-- possibilite de revendre sauf au marche »). Une piece ne se revend plus qu'a un autre joueur, au marche. Le
-- serveur refuse la reprise et le menu n'en montre plus rien ; true la rallume telle qu'elle etait.
C.VenteInstantanee = false

-- Marche entre joueurs (points d'Intendance uniquement).
C.Marche = {
    Commission = 0.05,  -- part du prix detruite a chaque vente (personne ne la touche)
    MaxAnnonces = 10,   -- annonces en cours par joueur
    PrixMin = 5,
    PrixMax = 50000,
    Historique = 30,    -- lignes « mes annonces » et « historique » envoyees
    MaxListe = 300,     -- annonces en vente envoyees au menu
}

-- Echanges entre joueurs (23/10, sa demande, pour la MAJ) : skin contre skin, jamais de points. On propose depuis
-- l'onglet Echanges ; chacun verrouille son offre, puis les deux confirment (sv_echanges.lua).
C.Echanges = {
    MaxPieces = 6,      -- pieces par offre
    Delai = 60,         -- secondes entre deux echanges conclus, pour chacun des deux joueurs
    Invitation = 60,    -- une invitation sans reponse expire au bout de ce temps
    Relecture = 3,      -- les deux offres verrouillees : secondes avant de pouvoir confirmer
    DureeMax = 600,     -- un echange encore ouvert au bout de ce temps est annule
}

-- Sons du menu : fichiers de sound/lbdh/intendance/ (pack Military Stuff 1). Sans le
-- pack, le client se rabat sur un son de GMod (cl_style.lua). Fiche sons de la
-- maquette : survol discret (0,25) sur les boutons principaux seulement.
-- Noms de fichiers (sans .wav). cl_style les cherche dans sound/lbdh/caisses/ (sons du 17/09 :
-- interface plus douce, caisse et arret plus physiques, gains qui grandissent avec la rarete),
-- puis dans l'ancien sound/lbdh/intendance/, puis dans les sons de GMod.
C.Sons = {
    clic = { "clic", "ui_clic" }, onglet = { "onglet", "ui_onglet" }, survol = { "survol", "ui_selection" },
    erreur = { "erreur", "ui_erreur" }, secousse = "caisse_secousse", ouverture = "caisse_ouverture",
    menu_ouvrir = "menu_ouvrir", menu_fermer = "menu_fermer",
    roulette_depart = "roulette_depart", roulette_tic = "roulette_tic", roulette_tension = "roulette_tension", roulette_arret = "roulette_arret",
    gain_reglementaire = "gain_reglementaire", gain_soigne = "gain_soigne", gain_rare = "gain_rare",
    gain_distinction = "gain_distinction", gain_legendaire = "gain_legendaire",
    points = "points_recus", vente = "vente_pieces", annonce = "annonce", achat = "achat",
}

-- Logo (materials/lbdh/intendance/logo.png, 1024x512, le logo occupe les 448 premiers
-- pixels de haut) : pack Military Stuff 1. Sans lui, « LBDH » en toutes lettres.
C.Logo = "lbdh/intendance/logo.png"
C.LogoHauteurUtile = 448 / 512

-- PNJ Intendant
C.PNJModele = "models/formal/infantry/nco/formal_nco_01.mdl"

