-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/jobs.lua
--[[---------------------------------------------------------------------------
DarkRP custom jobs
---------------------------------------------------------------------------
This file contains your custom jobs.
This file should also contain jobs from DarkRP that you edited.

Note: If you want to edit a default DarkRP job, first disable it in darkrp_config/disabled_defaults.lua
      Once you've done that, copy and paste the job to this file and edit it.

The default jobs can be found here:
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/jobrelated.lua

For examples and explanation please visit this wiki page:
https://darkrp.miraheze.org/wiki/DarkRP:CustomJobFields

Add your custom jobs under the following line:
---------------------------------------------------------------------------]]



--[[---------------------------------------------------------------------------
Liberty Paris : métiers (lot 1 : Citoyen, Cuisinier)
Les métiers par défaut de DarkRP sont désactivés (darkrp_config/disabled_defaults.lua).
Salaires PROVISOIRES (45 € par paie de 160 s) : ils seront fixés par le modèle économique.
Modèles PROVISOIRES : à remplacer par les modèles choisis pour le serveur.
---------------------------------------------------------------------------]]

TEAM_CITOYEN = DarkRP.createJob("Citoyen", {
    color = Color(120, 170, 120, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Habitant de Paris. Libre de vivre sa vie, de travailler pour les autres ou de tenter sa chance... à ses risques.]],
    weapons = {},
    command = "citoyen",
    max = 0,
    salary = 120,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Civils",
})

-- Citoyen VIP : réservé aux joueurs VIP (table lp_vip, lp_personnages → NW2 « LP_VIP »).
-- Même salaire que le Citoyen. Arme de poing GSh-18 donnée à chaque apparition (arme du métier :
-- ni dans l'inventaire, ni lâchée à la mort). Si le VIP est retiré en jeu, retour au Citoyen.
-- Le superadmin peut aussi prendre ce métier (sans être VIP).
TEAM_CITOYEN_VIP = DarkRP.createJob("Citoyen VIP", {
    color = Color(198, 168, 117, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Habitant de Paris, membre VIP de Liberty Paris. Mêmes droits que le Citoyen, avec une arme de poing de défense (GSh-18) à chaque apparition.]],
    weapons = { "fas2_ots33" },
    command = "citoyenvip",
    max = 0,
    salary = 120,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Civils",
    lp_vip = true,
    lp_badge = "VIP",
    modelePersonnage = true,   -- tenue du personnage (menu C, garde-robe), comme le Citoyen
    customCheck = function(ply) return ply:GetNW2Bool("LP_VIP", false) or ply:IsSuperAdmin() end,
    CustomCheckFailMsg = "Réservé aux membres VIP.",
})

-- Enfant (29/10/2026) : réservé aux VIP (VIP et VIP+, statut lp_vip → NW2 « LP_VIP »), comme le Citoyen VIP.
-- Modèle fixe (pas la tenue du personnage) : models/dev&modeling/steve/kid01.mdl (contenu Workshop à avoir dans la collection).
-- Aucune arme, petit salaire (argent de poche, PROVISOIRE). Si le VIP est retiré en jeu, retour au Citoyen (lp_personnages, lp_vip).
TEAM_ENFANT = DarkRP.createJob("Enfant", {
    color = Color(140, 200, 235, 255),
    model = { "models/dev&modeling/steve/kid01.mdl" },
    description = [[Enfant de Paris, membre VIP de Liberty Paris. École, bêtises et vie de famille : joue un enfant de manière crédible.]],
    weapons = {},
    command = "enfant",
    max = 0,
    salary = 60,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Civils",
    lp_vip = true,
    lp_badge = "VIP",
    customCheck = function(ply) return ply:GetNW2Bool("LP_VIP", false) or ply:IsSuperAdmin() end,
    CustomCheckFailMsg = "Réservé aux membres VIP.",
})

-- Tueur en série (26/12/2026) : remplace le Tueur à gages. Addon payant « dex » (DSK) + addon d'adaptation lp_tueur_serie.
-- Le nom « Tueur en série » est lu par lp_tueur_serie (Config.Metier) : garder ce nom exact.
-- Seule arme de départ : le téléphone du tueur (boutique : table, boîte à trophées, seringue, couteau).
-- 1 place : chaque enlèvement immobilise un joueur plusieurs minutes. Salaire PROVISOIRE (repris du Tueur à gages).
TEAM_TUEURSERIE = DarkRP.createJob("Tueur en série", {
    color = Color(120, 22, 30, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/group01/male_01.mdl",
    },
    description = [[Tu endors tes victimes à la seringue, tu les traînes jusqu'à ta table et tu gardes un trophée de chacune.
Tout s'achète avec le téléphone du tueur. Activité illégale : la police peut te démasquer en fouillant ta boîte à trophées.]],
    weapons = { "dex_phone" },
    command = "tueurenserie",
    max = 1,
    salary = 60,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal",
    modelePersonnage = true,   -- tenue du personnage (menu C, garde-robe), comme le Citoyen
    -- Réservé aux VIP (VIP et VIP+) et au superadmin, comme l'était le Tueur à gages depuis le 19/12/2026.
    -- VIP retiré en jeu : retour au métier par défaut (lp_personnages, métiers marqués lp_vip).
    lp_vip = true,
    lp_badge = "VIP",
    customCheck = function(ply) return ply:GetNW2Bool("LP_VIP", false) or ply:IsSuperAdmin() end,
    CustomCheckFailMsg = "Réservé aux membres VIP.",
})

-- Chauffeur de bus (29/10/2026) : addon lp_bus (tournée des arrêts posés par le staff, payée à l'arrêt).
-- Bus sorti au garage de service « Dépôt de bus » (lp_garage 1.7.5, catégorie « Transports »).
-- Le nom « Chauffeur de bus » est lu par lp_bus (Config.Metier) : garder ce nom exact. Salaire PROVISOIRE.
TEAM_CHAUFFEUR_BUS = DarkRP.createJob("Chauffeur de bus", {
    color = Color(30, 110, 220, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Tu conduis le bus de la ligne. Sors le bus au dépôt, puis arrête-toi à chaque arrêt, dans l'ordre :
tu es payé à chaque arrêt marqué, plus un bonus par passager à bord et un bonus à chaque tour complet.]],
    weapons = {},
    command = "chauffeurbus",
    max = 3,
    salary = 100,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Transports",
    modelePersonnage = true,   -- tenue du personnage (menu C, garde-robe), comme le Citoyen
})

-- Chauffeur de taxi (29/10/2026) : taxi sorti à la « Station de taxis » (lp_garage 1.7.6, garage de service « taxi »).
-- Tenue du personnage, comme le Citoyen. Courses en RP (prix entre le chauffeur et le client). Salaire PROVISOIRE.
TEAM_CHAUFFEUR_TAXI = DarkRP.createJob("Chauffeur de taxi", {
    color = Color(240, 200, 60, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Tu transportes les habitants dans Paris. Sors ton taxi à la station, prends des clients et fixe le prix de la course avec eux.]],
    weapons = {},
    command = "chauffeurtaxi",
    max = 3,
    salary = 100,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Transports",
    modelePersonnage = true,   -- tenue du personnage (menu C, garde-robe), comme le Citoyen
})

-- Livreur (14/11/2026) : addon lp_livraison (appli « Liberty Eats » du téléphone, restaurants et adresses posés par le staff,
-- payé à la livraison) ; sac Liberty Eats sur le dos (pack Workshop « Liberty Paris - Livraison »).
-- Le nom « Livreur » est lu par lp_livraison (Config.Metiers) : garder ce nom exact. Tenue du personnage. Salaire PROVISOIRE.
TEAM_LIVREUR = DarkRP.createJob("Livreur", {
    color = Color(232, 176, 52, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Livreur Liberty Eats. Prends une commande dans l'appli du téléphone ou au comptoir d'un restaurant partenaire,
récupère-la, puis livre-la à pied chez le client. Payé à la course : bonus si tu es rapide, pourboires, moitié en retard.]],
    weapons = {},
    command = "livreur",
    max = 4,
    salary = 100,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Transports",
    modelePersonnage = true,   -- tenue du personnage (menu C, garde-robe), comme le Citoyen
})

-- Cuisinier : seul métier qui nourrit la ville (Realistic Fast Food).
-- « cook = true » : reconnu comme cuisinier par le module faim de DarkRP.
-- Le nom « Cuisinier » est aussi utilisé dans la config de l'addon (RFS.FastFoodJob) : garder le même.
TEAM_CUISINIER = DarkRP.createJob("Cuisinier", {
    color = Color(214, 120, 64, 255),
    model = {"models/ecott/chefcitizen.mdl"},
    description = [[Tu tiens un fast-food : achète ton équipement (F4), prépare burgers, frites et boissons, et vends-les aux habitants grâce aux bornes de commande.
Sans cuisinier en ville, personne n'a faim.]],
    weapons = {},
    command = "cuisinier",
    max = 2,
    salary = 120,
    admin = 0,
    vote = false,
    hasLicense = false,
    cook = true,
    category = "Civils",
})

-- Barman (18/12/2026) : addon lp_bar (comptoir acheté au F4, catégorie « Bar », posé où il veut ; carte, préparation,
-- paiement au moment où le client prend son verre ; alcool et éthylotest de la police). Le nom « Barman » est lu par
-- lp_bar (Config.Metier) : garder ce nom exact. Salaire PROVISOIRE.
TEAM_BARMAN = DarkRP.createJob("Barman", {
    color = Color(198, 163, 94, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Tu tiens un bar. Achète ton comptoir au F4 (catégorie « Bar ») et installe-le où tu veux : le Bar-Tabac, une terrasse…
Fais ton réassort, fixe tes prix, ouvre le bar et prépare les commandes de tes clients. Ils paient en prenant leur verre.]],
    weapons = {},
    command = "barman",
    max = 2,
    salary = 100,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Civils",
    modelePersonnage = true,   -- tenue du personnage (menu C, garde-robe), comme le Citoyen
})

-- Journaliste (05/12/2026) : addon lp_presse (Liberty Info : caméra et direct suivi sur le téléphone, micro, articles,
-- flash info, sujets après les appels 17 / 18, carte de presse) + pack Workshop « Liberty Paris - Presse ».
-- Le nom « Journaliste » est lu par lp_presse (Config.Metiers) : garder ce nom exact. Salaire PROVISOIRE.
TEAM_JOURNALISTE = DarkRP.createJob("Journaliste", {
    color = Color(229, 40, 58, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Journaliste de Liberty Info. Couvre l'actualité de la ville : directs à la caméra (suivis sur le
téléphone), interviews au micro, articles et flashs info. Les sujets à couvrir arrivent sur ta tablette
quand la police ou les pompiers sont appelés. R avec la caméra ou !presse : la rédaction.]],
    weapons = { "lp_presse_camera", "lp_presse_micro", "lp_presse_carte" },
    command = "journaliste",
    max = 3,
    salary = 120,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Civils",
    modelePersonnage = true,   -- tenue du personnage (menu C, garde-robe), comme le Citoyen
})

-- Banquier (05/11/2026) : métier civil, comme le Citoyen (tenue du personnage, aucune arme).
-- Rôle RP pour l'instant (accueil à la banque, conseils, ouverture de comptes en RP) : aucun système
-- de jeu dédié. Salaire PROVISOIRE, à fixer avec le modèle économique.
TEAM_BANQUIER = DarkRP.createJob("Banquier", {
    color = Color(46, 125, 110, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Tu travailles à la banque de Paris : accueille les clients, conseille-les sur leur argent et leurs projets, et représente la banque en ville.]],
    weapons = {},
    command = "banquier",
    max = 2,
    salary = 150,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Civils",
    modelePersonnage = true,   -- tenue du personnage (menu C, garde-robe), comme le Citoyen
})

-- SDF (05/11/2026) : métier civil, tenue imposée (Tim the Hobo). Même sac à dos que le Citoyen.
-- Armes : guitare (guitar_western, pour faire la manche en musique) et « Envie pressante » (lp_pipi : faire pipi,
-- y compris sur les gens ; vessie limitée, journalisé). Salaire PROVISOIRE (aides sociales), à fixer avec l'économie.
TEAM_SDF = DarkRP.createJob("SDF", {
    color = Color(140, 118, 92, 255),
    model = {"models/timthehobo/timthehobo.mdl"},
    description = [[Tu vis dans la rue : fais la manche en musique avec ta guitare, trouve un coin pour dormir et survis comme tu peux.
Une envie pressante ? Clic gauche maintenu avec « Envie pressante »… même sur les passants.]],
    weapons = {"guitar_western", "lp_pipi", "weapon_bugbait"},
    command = "sdf",
    max = 4,
    salary = 60,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Civils",
})

--[[---------------------------------------------------------------------------
Liberty Paris : services publics (lot 2 : pompiers, police nationale, RAID)
- Tenues : vestiaires lp_tenues (armoires « pompier », « police », « raid ») ;
  le modèle choisi est mémorisé par personnage. Les listes « model » ci-dessous
  ne servent qu'à la première prise de service.
- Whitelist (« WL ») : vérifiée par le hook LP_MetierAutorise(ply, id), fourni
  par l'addon lp_whitelist (WL au personnage, superadmin partout). Sans cet
  addon, le métier est OUVERT à tous (serveur de développement).
- Spécialités de police (Police secours, CRS, BAC, CMP) et du RAID (THP,
  négociateur, médecin) : gérées par ce même futur addon.
- Salaires PROVISOIRES, à fixer avec le modèle économique.
- Armes : équipement DarkRP de base ; les armes TFA seront ajoutées ensuite.
---------------------------------------------------------------------------]]
local function whitelist(id)
    return function(ply)
        local r = hook.Run("LP_MetierAutorise", ply, id)
        return r ~= false
    end
end
-- Arrestations : menottes et officier de garde de l'addon lp_police (touche G), plus de
-- matraques d'arrestation DarkRP (elles contourneraient l'écrou, la consigne et le barème).
-- Le détecteur d'armes DarkRP est remplacé par la fouille de lp_police.
local EQUIPEMENT_POLICE = {}   -- armes de service données par lp_police selon le grade (Config.Dotation)

TEAM_POMPIER = DarkRP.createJob("Sapeur Pompier Professionnel WL", {
    color = Color(200, 60, 50, 255),
    model = { "models/pt/male/parispom/parispom_01.mdl", "models/pt/male/parispom/parispom_02.mdl", "models/pt/male/parispom/parispom_03.mdl" },
    description = [[Sapeur-pompier de Paris : incendies, secours à personne, accidents de la route.
Tenues au vestiaire de la caserne.]],
    weapons = { "fire_extinguisher", "fire_axe", "lp_megaphone", "first_aid_kit", "defibrillator", "weapon_lordi_sledgehammer", "analysis_notebook", "realistic_hook" }, -- lance : DarkRP Fire System ; mégaphone : lp_outils ; trousse + défibrillateur : secours à personne (lp_secours) ; grappin (Hat's Hook) : 10/11
    command = "pompier",
    max = 8,
    salary = 180,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Sapeurs-pompiers",
    customCheck = whitelist("pompier"),
    CustomCheckFailMsg = "Métier sous whitelist : passe par la caserne.",
})

TEAM_CHEF_POMPIER = DarkRP.createJob("Chef Sapeur Pompier WL", {
    color = Color(170, 40, 35, 255),
    model = { "models/pt/male/parispom/parispom_01.mdl", "models/pt/male/parispom/parispom_02.mdl" },
    description = [[Chef des sapeurs-pompiers : commande les interventions, gère les effectifs de la caserne.]],
    weapons = { "fire_extinguisher", "fire_axe", "lp_megaphone", "first_aid_kit", "defibrillator", "weapon_lordi_sledgehammer", "analysis_notebook", "realistic_hook" },
    command = "chefpompier",
    max = 2,
    salary = 220,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Sapeurs-pompiers",
    customCheck = whitelist("chef_pompier"),
    CustomCheckFailMsg = "Métier sous whitelist.",
})

-- 03/11 : pompier volontaire : même métier que le professionnel (équipement, caserne, véhicules, incendies, secours,
-- appels 18, radio, tablette), SANS whitelist et SANS grade (lp_pompiers ≥ 1.1.0 : Config.Volontaires).
TEAM_POMPIER_VOLONTAIRE = DarkRP.createJob("Sapeur Pompier Volontaire", {
    color = Color(214, 90, 70, 255),
    model = { "models/pt/male/parispom/parispom_01.mdl", "models/pt/male/parispom/parispom_02.mdl", "models/pt/male/parispom/parispom_03.mdl" },
    description = [[Sapeur-pompier volontaire : ouvert à tous, sans whitelist ni grade.
Mêmes missions que les professionnels : incendies, secours à personne, accidents de la route.
Tenues au vestiaire de la caserne.]],
    weapons = { "fire_extinguisher", "fire_axe", "lp_megaphone", "first_aid_kit", "defibrillator", "weapon_lordi_sledgehammer", "analysis_notebook", "realistic_hook" },
    command = "pompiervolontaire",
    max = 3,
    salary = 150,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Sapeurs-pompiers",
})

-- 19/12/2026 : il faut 1 h de jeu sur le serveur pour devenir policier (superadmin exempté).
-- Temps de jeu = le même que celui du F4 et du TAB : UTime s'il est installé, sinon le compteur de lp_hud
-- (LPHud.TempsBase + temps depuis l'arrivée). Lu côté serveur ET client (le F4 affiche le message).
local LP_TEMPS_POLICE = 3600   -- secondes
local function lpTempsDeJeu(ply)
    if ply.GetUTimeTotalTime then return ply:GetUTimeTotalTime() or 0 end
    return ply:GetNWFloat("LPHud.TempsBase", 0) + math.max(0, CurTime() - ply:GetNWFloat("LPHud.Arrivee", CurTime()))
end

TEAM_POLICE = DarkRP.createJob("Police Nationale", {
    color = Color(40, 80, 170, 255),
    model = { "models/player/mike/police_national_01.mdl", "models/player/mike/police_national_03.mdl", "models/player/mike/police_national_04.mdl",
        "models/slayxi/hyperion/police/pn/police_male_01.mdl",
        "models/slayxi/hyperion/police/pn/police_male_02.mdl",
        "models/slayxi/hyperion/police/pn/police_male_03.mdl",
        "models/slayxi/hyperion/police/pn/police_male_04.mdl",
        "models/slayxi/hyperion/police/pn/police_male_05.mdl",
        "models/slayxi/hyperion/police/pn/police_male_06.mdl",
        "models/slayxi/hyperion/police/pn/police_male_07.mdl",
        "models/slayxi/hyperion/police/pn/police_male_08.mdl",
        "models/slayxi/hyperion/police/pn/police_male_09.mdl",
    },
    description = [[Policier de la Police nationale : patrouilles, contrôles, interpellations.
Base : Police secours. Spécialités (CRS, BAC, CMP) attribuées par les chefs de spécialité et le commissaire.]],
    weapons = EQUIPEMENT_POLICE,
    command = "police",
    max = 12,
    salary = 180,
    admin = 0,
    vote = false,
    hasLicense = true,
    candemote = false,
    category = "Police nationale",
    customCheck = function(ply) return ply:IsSuperAdmin() or lpTempsDeJeu(ply) >= LP_TEMPS_POLICE end,
    CustomCheckFailMsg = function(ply)
        local reste = math.max(1, math.ceil((LP_TEMPS_POLICE - lpTempsDeJeu(ply)) / 60))
        return "Il faut 1 h de jeu sur le serveur pour devenir policier (encore " .. reste .. " min)."
    end,
})

TEAM_COMMISSAIRE = DarkRP.createJob("Commissaire Police Nationale WL", {
    color = Color(25, 55, 130, 255),
    model = { "models/mike/igpn/pariscity_roleplay/male_igpn_01.mdl", "models/mike/igpn/pariscity_roleplay/male_igpn_02.mdl",
        "models/slayxi/hyperion/police/pn/police_male_01.mdl",
        "models/slayxi/hyperion/police/pn/police_male_02.mdl",
        "models/slayxi/hyperion/police/pn/police_male_03.mdl",
        "models/slayxi/hyperion/police/pn/police_male_04.mdl",
        "models/slayxi/hyperion/police/pn/police_male_05.mdl",
        "models/slayxi/hyperion/police/pn/police_male_06.mdl",
        "models/slayxi/hyperion/police/pn/police_male_07.mdl",
        "models/slayxi/hyperion/police/pn/police_male_08.mdl",
        "models/slayxi/hyperion/police/pn/police_male_09.mdl",
    },
    description = [[Commissaire de la Police nationale : dirige le commissariat, attribue grades et spécialités.
Accès à toutes les tenues de police.]],
    weapons = {},                 -- bélier : dotation lp_police (lp_belier), plus door_ram (23/10)
    command = "commissaire",
    max = 2,
    salary = 250,
    admin = 0,
    vote = false,
    hasLicense = true,
    candemote = false,
    chief = true,
    category = "Police nationale",
    customCheck = whitelist("commissaire"),
    CustomCheckFailMsg = "Métier sous whitelist.",
})

TEAM_RAID = DarkRP.createJob("Opérateur du RAID", {
    color = Color(30, 30, 40, 255),
    model = { "models/mike/pariscity_roleplay/raid/male_01.mdl", "models/mike/pariscity_roleplay/raid/male_02.mdl", "models/slayxi/hyperion/police/raid/raid1_m.mdl" },
    description = [[Opérateur de l'unité d'élite RAID : prises d'otages, braquages, interventions à haut risque.
Spécialités : THP, négociateur, médecin RAID.]],
    weapons = { "weapon_lordi_sledgehammer" }, -- masse (28/10)                 -- bélier : dotation lp_police (lp_belier), plus door_ram (23/10)
    command = "raid",
    max = 8,
    salary = 200,
    admin = 0,
    vote = false,
    hasLicense = true,
    candemote = false,
    category = "RAID",
    customCheck = whitelist("raid"),
    CustomCheckFailMsg = "Métier sous whitelist.",
})

TEAM_CHEF_RAID = DarkRP.createJob("Chef du RAID WL", {
    color = Color(15, 15, 22, 255),
    model = { "models/mike/pariscity_roleplay/raid_operationnel/male_01_03.mdl", "models/mike/pariscity_roleplay/raid_operationnel/male_02_03.mdl", "models/slayxi/hyperion/police/raid/raid1_m.mdl" },
    description = [[Chef de l'unité RAID : commande les interventions, gère les opérateurs et leurs spécialités.]],
    weapons = { "weapon_lordi_sledgehammer" }, -- masse (28/10)                 -- bélier : dotation lp_police (lp_belier), plus door_ram (23/10)
    command = "chefraid",
    max = 1,
    salary = 250,
    admin = 0,
    vote = false,
    hasLicense = true,
    candemote = false,
    category = "RAID",
    customCheck = whitelist("chef_raid"),
    CustomCheckFailMsg = "Métier sous whitelist.",
})

-- Préfet de police (15/11/2026) : addon lp_prefet ≥ 1.2.0 (tenue de préfet posée automatiquement ; menu C
-- « Tablette de la préfecture » : effectifs de la police nationale, du RAID et des sapeurs-pompiers, grades au choix,
-- spécialités et chefs, mises à pied, whitelists). Le nom « Préfet de police WL » est lu par lp_prefet (Config.Metiers) :
-- garder ce nom exact. Whitelist « prefet » (lp_whitelist ≥ 1.0.2), gérée par le staff. Salaire PROVISOIRE.
TEAM_PREFET = DarkRP.createJob("Préfet de police WL", {
    color = Color(20, 24, 38, 255),
    model = { "models/player/suits/male_07_closed_tie.mdl" },   -- base de la tenue de préfet (lp_prefet)
    description = [[Préfet de police de Paris : autorité de la police nationale, du RAID et des sapeurs-pompiers.
Depuis la tablette de la préfecture (menu C) : grades, spécialités, mises à pied et whitelists.]],
    weapons = {},
    command = "prefet",
    max = 2,
    salary = 250,
    admin = 0,
    vote = false,
    hasLicense = true,
    candemote = false,
    category = "Police nationale",
    customCheck = whitelist("prefet"),
    CustomCheckFailMsg = "Métier sous whitelist (préfecture).",
})

--[[---------------------------------------------------------------------------
Liberty Paris : auto-école — plus de métier (27/10/2026). Le permis se passe à l'auto-école
(addon lp_autoecole) : code sur le PC puis examen de conduite automatique.
---------------------------------------------------------------------------]]

--[[---------------------------------------------------------------------------
Liberty Paris : métiers illégaux (lot 3 : drogue — Zero's GrowOP 2, addon payant)
- Tenue : celle du personnage (modelePersonnage) ; rien ne les distingue d'un passant.
- Les 3 métiers anglais de zgo2 sont désactivés (settings.lua : DisabledCustomModules["zgo2"]) ;
  la config de zgo2 lit TEAM_ZGO2_AMATEUR / BASIC / PRO : les trois pointent vers le Producteur
  (accès à tout l'équipement). Ne jamais laisser une de ces variables vide : zgo2 considérerait
  alors TOUT LE MONDE comme producteur.
- Équipement : boutique de la tablette (zgo2_multitool). Revente : PNJ zgo2 (Producteur seul depuis le 21/12),
  réglages et journal dans l'addon lp_illegal.
- Salaires faibles (20 €) : l'argent vient de la drogue.
---------------------------------------------------------------------------]]
TEAM_PRODUCTEUR = DarkRP.createJob("Producteur de drogue", {
    color = Color(111, 150, 97, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Tu cultives du cannabis en cachette : achète ton matériel avec la tablette (clic droit),
fais pousser, sèche et mets en bocaux, puis revends ta récolte au PNJ.
Activité illégale : la police peut te démanteler.]],
    weapons = { "zgo2_multitool", "zgo2_backpack" },
    command = "producteur",
    max = 3,
    salary = 60,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal",
    modelePersonnage = true,
})
TEAM_ZGO2_AMATEUR = TEAM_PRODUCTEUR
TEAM_ZGO2_BASIC = TEAM_PRODUCTEUR
TEAM_ZGO2_PRO = TEAM_PRODUCTEUR

TEAM_DEALER = DarkRP.createJob("Dealer", {
    color = Color(140, 110, 160, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Tu achètes la drogue brute au fournisseur (téléphone jetable : Localiser), tu la coupes, la pèses et la mets
en pochons sur ta table de conditionnement (F4, catégorie « Dealer »), puis tu vends tes pochons dans la rue.
Bouge souvent : les témoins appellent la police, et certains clients sont des flics.
Activité illégale : la police peut t'arrêter.]],
    weapons = { "lp_deal_telephone" },   -- 21/12 : plus de sac zgo2 (pochons dans l'inventaire, lp_dealer + lp_illegal 1.12.0)
    command = "dealer",
    max = 4,
    salary = 60,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal",
    modelePersonnage = true,
})

--[[---------------------------------------------------------------------------
Chimiste (28/10) — Zero's Methlab 2 (addon payant), adapté par lp_illegal 1.4.0
- Fabrique la méthamphétamine dans sa tente-laboratoire (tente + caisse d'équipement au F4, entities.lua).
- Le métier anglais « Meth Cook » de zmlab2 est désactivé (settings.lua : DisabledCustomModules["zmlab2"]) ;
  la config de zmlab2 lit TEAM_ZMLAB2_COOK : il pointe vers le Chimiste.
- Vente : PNJ acheteur de meth (Chimiste ; plus le Dealer depuis le 21/12), réglages et journal dans lp_illegal.
---------------------------------------------------------------------------]]
TEAM_CHIMISTE = DarkRP.createJob("Chimiste", {
    color = Color(70, 150, 170, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Tu cuisines de la méthamphétamine dans ta tente-laboratoire : achète la tente et la caisse d'équipement (F4),
construis tes machines, puis chauffe, mélange, filtre, congèle et emballe. Revends tes caisses au PNJ.
Activité illégale : la police peut te démanteler.]],
    weapons = {},
    command = "chimiste",
    max = 2,
    salary = 60,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal",
    modelePersonnage = true,
})
TEAM_ZMLAB2_COOK = TEAM_CHIMISTE

--[[---------------------------------------------------------------------------
Liberty Paris : pyromane (addon lp_incendies, 27/10/2026)
- Apparaît avec une grenade incendiaire et un cocktail Molotov ; seul métier qui en rachète (F4 → Pyromane).
  Pas de bidon d'essence (décision du 27/10). Cargaisons créées par lp_incendies (sh_darkrp.lua), réservées à ce métier.
- Sans pompier en service, AUCUN feu ne prend (règle du serveur) : l'activité dépend de la caserne.
- La commande « pyromane » est lue par lp_incendies (Config.Pyromane.Commande) : la garder.
- Salaire et max PROVISOIRES.
- 17/12/2026 : métier réservé aux VIP (VIP et VIP+).
---------------------------------------------------------------------------]]
TEAM_PYROMANE = DarkRP.createJob("Pyromane", {
    color = Color(210, 95, 35, 255),
    model = {
        "models/player/Group01/Female_01.mdl",
        "models/player/Group01/Female_02.mdl",
        "models/player/Group01/Female_04.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/Group01/Male_02.mdl",
        "models/player/Group01/male_03.mdl",
        "models/player/Group01/Male_04.mdl",
    },
    description = [[Tu allumes des incendies : cocktails Molotov et grenades incendiaires (rachat au F4).
Les feux ne prennent que si des pompiers sont en service.
Activité illégale : la police peut t'arrêter.]],
    weapons = { "fire_incendiary_grenade", "fire_molotov" },   -- 27/10 : une grenade et un Molotov à l'apparition, recharges au F4
    command = "pyromane",
    max = 2,
    salary = 60,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Illégal",
    modelePersonnage = true,
    -- 17/12/2026 : réservé aux VIP (VIP et VIP+), comme le Citoyen VIP et l'Enfant ; superadmin aussi.
    lp_vip = true,
    lp_badge = "VIP",
    customCheck = function(ply) return ply:GetNW2Bool("LP_VIP", false) or ply:IsSuperAdmin() end,
    CustomCheckFailMsg = "Réservé aux membres VIP.",
})

--[[---------------------------------------------------------------------------
Liberty Paris : dépanneur (addon feu_vert depuis le 21/12/2026, remplace lp_depannage)
- Être dans le métier = être en service : appels du 16 (téléphone, onglet Centrale), camions au
  garage de service « depannage » (lp_garage), outils donnés par feu_vert.
- Le nom « Dépanneur » est lu par feu_vert (sv_config.lua, Metiers) ; la catégorie « Dépannage » est lue
  par lp_garage et lp_telephone : garder ces deux noms exacts.
- Salaire PROVISOIRE ; tenue ADAC (models/toju/hgg/adac/male_07.mdl).
---------------------------------------------------------------------------]]
TEAM_DEPANNEUR = DarkRP.createJob("Dépanneur", {
    color = Color(235, 160, 60, 255),
    model = { "models/toju/hgg/adac/male_07.mdl" },
    description = [[Dépanneur : réponds aux appels du 16, répare les véhicules sur place avec tes outils
et remorque ceux qui ne roulent plus. Camions au garage du dépannage. Le prix se fixe en RP avec le client.]],
    weapons = {},   -- 21/12 : outils donnés par feu_vert (sv_config.lua, Metiers)
    command = "depanneur",
    max = 4,
    salary = 120,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Dépannage",
})

--[[---------------------------------------------------------------------------
Liberty Paris : agent de la DIR (Direction interdépartementale des routes, 28/10/2026)
- Équipement : le même qu'un citoyen (aucune arme de métier).
- Véhicule : Renault Trafic DIR au garage de service « dir » (lp_garage), réservé à la catégorie « DIR ».
- La catégorie « DIR » est lue par lp_garage : garder ce nom exact. Salaire PROVISOIRE.
---------------------------------------------------------------------------]]
TEAM_DIR = DarkRP.createJob("Agent de la DIR", {
    color = Color(240, 200, 40, 255),
    model = { "models/mike/dir_01.mdl", "models/mike/dir_02.mdl", "models/mike/dir_03.mdl" },
    description = [[Agent de la Direction interdépartementale des routes : sécurise les accidents et les obstacles,
balise les chantiers et entretient le réseau routier. Fourgon au garage de la DIR.]],
    weapons = {},
    command = "dir",
    max = 4,
    salary = 150,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "DIR",
})

-- 28/10 : convoyeur de fonds (lp_convoyeur) — Brinks au garage du transport de fonds, glock de métier + gilet
TEAM_CONVOYEUR = DarkRP.createJob("Convoyeur de fonds", {
    color = Color(70, 130, 110, 255),
    model = {
        "models/brinks/security/guard_brinks_1.mdl", "models/brinks/security/guard_brinks_2.mdl", "models/brinks/security/guard_brinks_3.mdl",
        "models/brinks/security/guard_brinks_4.mdl", "models/brinks/security/guard_brinks_5.mdl", "models/brinks/security/guard_brinks_6.mdl",
        "models/brinks/security/guard_brinks_7.mdl", "models/brinks/security/guard_brinks_8.mdl", "models/brinks/security/guard_brinks_9.mdl",
    },
    description = [[Transporte les fonds des commerces et approvisionne les distributeurs à bord du fourgon blindé.
Tournées au dépôt (régulateur), paie à chaque tournée, +25 % à deux. Cible des braqueurs : restez vigilants.]],
    weapons = { "lp_fas_glock20_metier" },
    command = "convoyeur",
    max = 4,
    salary = 120,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Convoyeurs de fonds",
    PlayerLoadout = function(ply) ply:SetArmor(50) end,      -- gilet pare-balles léger
})

--[[---------------------------------------------------------------------------
Mairie (28/10) — lp_maire + Slawer Mayor / Slawer Elections
- Maire : UNIQUEMENT par élection (le DLC bloque le F4 ; « mayor = true » est lu par les deux addons).
  Mandat jusqu'à sa mort, sa démission (changement de métier) ou son départ. Au-delà de son plafond de
  retrait, la ville passe en dictature et la police peut l'arrêter (arrestation = destitution).
  Le nom DOIT rester « Maire » (lu par lp_maire, Config.MetierMaire, et par les tenues « mairie » de lp_tenues).
- Garde du maire : métier libre (28/10), glock de métier au spawn (lui seul), gilet léger.
Tenues : menu C « Changer de vêtements » (lp_tenues 1.4.2, type « mairie » sans armoire) ; liste ci-dessous = modèles au F4.
---------------------------------------------------------------------------]]
TEAM_MAIRE = DarkRP.createJob("Maire", {
    color = Color(198, 163, 94, 255),
    model = {
        "models/pt/male/pol/mayor_1.mdl", "models/pt/male/pol/mayor_2.mdl",
        "models/pt/male/pol/mayor_3.mdl", "models/pt/male/pol/mayor_4.mdl",
        "models/pt/male/pol/mayor_5.mdl", "models/pt/male/pol/mayor_6.mdl",
        "models/pt/male/pol/mayor_7.mdl", "models/pt/male/pol/mayor_8.mdl",
        "models/pt/male/pol/mayor_9.mdl", "models/pt/male/pol/mayor_10.mdl",
        "models/pt/male/pol/mayor_11.mdl", "models/pt/female/pol/mayor_f_01.mdl",
        "models/pt/female/pol/mayor_f_02.mdl", "models/pt/female/pol/mayor_f_03.mdl",
        "models/pt/female/pol/mayor_f_04.mdl", "models/pt/female/pol/mayor_f_05.mdl",
        "models/pt/female/pol/mayor_f_06.mdl",
    },
    description = [[Élu par les habitants. Gère la ville depuis l'ordinateur de la mairie : trésor, impôts (50 % au maximum), lois, primes de la police, avis de recherche, annonces, couvre-feu.
Mandat : jusqu'à sa mort ou sa démission. Se servir dans le trésor au-delà du plafond fait basculer la ville en dictature : la police peut alors l'arrêter.]],
    weapons = {},
    command = "maire",
    max = 1,
    salary = 250,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    mayor = true,
    category = "Mairie",
    lp_cacheF4 = true,   -- 29/10 : absent du F4, maire uniquement par élection (refus serveur dans lp_maire 1.0.4)
})

TEAM_GARDE_MAIRE = DarkRP.createJob("Garde du maire", {
    color = Color(150, 125, 80, 255),
    model = {
        "models/player/suits/male_01_closed_tie.mdl", "models/player/suits/male_03_closed_tie.mdl",
        "models/player/suits/male_04_closed_tie.mdl", "models/player/suits/male_08_closed_tie.mdl",
        "models/player/suits/male_09_closed_tie.mdl",
    },
    description = [[Protection rapprochée du maire et sécurité de la mairie. Métier libre.]],
    weapons = { "lp_fas_glock20_metier" },
    command = "gardemaire",
    max = 3,
    salary = 180,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Mairie",
    PlayerLoadout = function(ply) ply:SetArmor(50) end,
})

--[[---------------------------------------------------------------------------
Staff en service (28/10) — réservé aux grades staff (accès ULX « lp_mod_service » :
modo_test, moderateur, resp_modo, admin, resp_staff, superadmin ; modifiable dans XGUI).
Prendre ce métier = mode service de lp_moderation (noclip, invisibilité, invincibilité, pas de faim) ;
le quitter = fin du service. « !service » et le menu C y font entrer / en font sortir.
Le nom DOIT rester « Staff en service » (lu par lp_moderation, Config.Service.Metier).
---------------------------------------------------------------------------]]
TEAM_STAFF = DarkRP.createJob("Staff en service", {
    color = Color(229, 72, 77, 255),
    model = "models/player/combine_super_soldier.mdl",   -- soldat Combine d'élite (jeu de base), choisi le 28/10
    description = [[Réservé au staff. Mode service : noclip, invisibilité, invincibilité.
Outil staff, défibrillateur staff, vérificateur de keypads, vérificateur d'armes, trousse de soins.]],
    weapons = { "lp_outil_staff", "admin_defib", "weapon_keypadchecker", "weaponchecker", "med_kit", "glide_instant_repair" },
    command = "staffservice",
    max = 0,
    salary = 0,                      -- pas de salaire en service
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Staff",
    customCheck = function(ply) return LPMod ~= nil and LPMod.Peut ~= nil and LPMod.Acces ~= nil and LPMod.Peut(ply, LPMod.Acces.service) end,
    CustomCheckFailMsg = "Réservé au staff.",
})

--[[---------------------------------------------------------------------------
Métier à l'arrivée et en cas de rétrogradation
---------------------------------------------------------------------------]]
GAMEMODE.DefaultTeam = TEAM_CITOYEN

--[[---------------------------------------------------------------------------
Forces de l'ordre (« Civil Protection » DarkRP) : arrestations, mandats, recherches.
---------------------------------------------------------------------------]]
GAMEMODE.CivilProtection = {
    [TEAM_POLICE] = true,
    [TEAM_COMMISSAIRE] = true,
    [TEAM_RAID] = true,
    [TEAM_CHEF_RAID] = true,
}

