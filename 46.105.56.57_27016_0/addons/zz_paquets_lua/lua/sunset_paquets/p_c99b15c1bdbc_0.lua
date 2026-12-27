-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_c99b15c1bdbc.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_marketplace/lua/","sunseteasy_marketplace/sh_config.lua",[=[
--[[
    SunsetEasyRP - Marketplace
    Configuration partagee (client + serveur)

    Boutique cible = SBuy / opti_sunset_f1menu (menu F1).

    Principe : le DEMANDEUR propose un montant en argent DarkRP contre un produit
    boutique. Chaque produit a un PRIX FIXE en sunCoins (configure ici). Un PRENEUR
    (qui possede des sunCoins) clique "Acheter" : ses sunCoins sont debites, le
    produit est livre au demandeur, et le preneur encaisse l'argent DarkRP.
    => marche sunCoins <-> argent DarkRP, transaction instantanee.

    Le catalogue final = Marketplace.Config.Products + (optionnel) import auto
    des packages SBuy. La livraison vit dans sv_delivery.lua (champ `delivery`).
]]--

Marketplace = Marketplace or {}
Marketplace.Config = Marketplace.Config or {}

local C = Marketplace.Config

-- Logs detailles en console a chaque achat (produit livre, argent + Suncoins
-- du preneur ET du demandeur avant/apres). Mets a false une fois verifie.
C.Debug = true

-- Commande console qui ouvre le menu.
C.OpenCommand = "marketplace"

-- Commandes de chat qui ouvrent le menu (interceptees, non affichees).
C.ChatCommands = { "!marketplace", "!marche", "/marche", "/marketplace" }

-- Logo serveur affiche en haut de la sidebar (meme image que le F4).
C.LogoURL = "https://i.imgur.com/o0W9WLl.png"

-- Modele du PNJ Marketplace (entite "sunseteasy_marketplace_npc" a placer via le
-- spawnmenu, categorie SunsetEasyRP, puis a permaprops). E ouvre le menu.
C.NPCModel = "models/Humans/Group01/male_07.mdl"

-- Nombre maximum de demandes ouvertes simultanees par joueur.
C.MaxOpenOffersPerPlayer = 5

-- Bornes du montant propose (argent DarkRP).
C.MinPrice = 1
C.MaxPrice = 1000000000 -- 1 000 000 000 $

-- Rafraichissement live du menu cote client (secondes).
C.PollInterval = 3

-- Importe automatiquement les packages SBuy (SBuy.Config.ListPackages) comme
-- produits. Desactive : le catalogue est defini explicitement ci-dessous avec
-- les prix convertis (1 EUR = 100 sunCoins), sinon doublons + prix SBuy.
C.AutoImportSBuyPackages = false

-- Categories affichees en haut de la Boutique et du Marketplace. L'ordre ici
-- est l'ordre de base ; a l'ecran, les categories qui ont des demandes passent
-- automatiquement devant.
C.Categories = {
    { id = "suncoins",  name = "SunCoins",  icon = "coin"  },
    { id = "vip",       name = "VIP",       icon = "crown" },
    { id = "armes",     name = "Armes",     icon = "gun"   },
    { id = "avantages", name = "Avantages", icon = "star"  },
    { id = "voitures",  name = "Voitures",  icon = "car"   },
}

-- Categorie des packages SBuy importes automatiquement : defaut + override
-- par id de package.
C.DefaultPackageCategory = "avantages"
C.PackageCategories = {
    -- [34] = "vip",
    -- [35] = "vip",
}

-- Grades autorises a annuler N'IMPORTE QUELLE demande (en plus de IsSuperAdmin).
C.AdminRanks = {
    ["superadmin"]        = true,
    ["responsablestaff"]  = true,
}

-- =====================================================================
-- ACHAT : qui peut payer en Suncoins pour honorer une demande ?
-- =====================================================================
-- Le staff gagne des Suncoins gratuitement -> on l'empeche de les revendre
-- contre de l'argent DarkRP via le marketplace (blanchiment). Le SUPERADMIN
-- reste autorise.
--
-- Liste EXPLICITE des grades staff (le superadmin n'y est PAS : il reste
-- autorise). En plus de cette liste, tout grade marque "admin" cote SAM
-- (ply:IsAdmin) est bloque automatiquement, en filet de securite.
C.BuyBlockedRanks = {
    ["responsablestaff"] = true,
    ["adminsnr"]         = true,
    ["admin"]            = true,
    ["adminjnr"]         = true,
    ["chefmodo"]         = true,
    ["supermodo"]        = true,
    ["modosnr"]          = true,
    ["modo"]             = true,
    ["modojnr"]          = true,
    ["modostg"]          = true,
}

-- =====================================================================
-- CATALOGUE DE BASE
-- =====================================================================
-- Champs :
--   id        : identifiant unique stable (cle en base)
--   name/desc : affichage
--   icon      : gem coin box gun car crown ticket star
--   delivery  : handler dans sv_delivery.lua
--               "sbuy_coins" "sbuy_package" "sbuy_weapon" "sam_rank" "rcd_car"
--   coinCost  : PRIX en sunCoins paye par le preneur (obligatoire)
--   amount    : (sbuy_coins) nombre de sunCoins livres au demandeur
--               (par defaut = coinCost ; transfert 1:1)
--   param     : (sbuy_package) id package | (sbuy_weapon) classe d'arme
--               | (sam_rank) grade VIP de sunseteasy_vip (ex: "vipor") : plus un grade SAM depuis le 14/12/2026
--   length    : (sam_rank) duree du grade TEMPORAIRE (ex: "4w", "30d", "12h").
--               Vide/0 = permanent.
--
-- Prix : 1 EUR boutique = 100 sunCoins, arrondi a la centaine.
C.Products = {
    -- ========================= SUNCOINS =========================
    -- Revente directe de sunCoins (transfert 1:1 : le preneur donne exactement
    -- ce que le demandeur recoit).
    { id = "coins_1000",  name = "1 000 SunCoins",  desc = "1 000 sunCoins livres",  icon = "coin", category = "suncoins", delivery = "sbuy_coins", coinCost = 1000,  amount = 1000  },
    { id = "coins_2500",  name = "2 500 SunCoins",  desc = "2 500 sunCoins livres",  icon = "gem",  category = "suncoins", delivery = "sbuy_coins", coinCost = 2500,  amount = 2500  },
    { id = "coins_5000",  name = "5 000 SunCoins",  desc = "5 000 sunCoins livres",  icon = "box",  category = "suncoins", delivery = "sbuy_coins", coinCost = 5000,  amount = 5000  },
    { id = "coins_10000", name = "10 000 SunCoins", desc = "10 000 sunCoins livres", icon = "box",  category = "suncoins", delivery = "sbuy_coins", coinCost = 10000, amount = 10000 },

    -- =========================== VIP ============================
    -- VIP TEMPORAIRE attribue au demandeur par l'addon sunseteasy_vip (il garde son grade SAM, staff compris).
    -- Modifie `length` pour changer la duree de l'abonnement.
    { id = "vip_or",        name = "VIP Or",        desc = "Grade VIP Or (4 semaines)",        icon = "crown", category = "vip", delivery = "sam_rank", param = "vipor",        length = "4w", coinCost = 1000 },
    { id = "vip_diamond",   name = "VIP Diamond",   desc = "Grade VIP Diamond (4 semaines)",   icon = "crown", category = "vip", delivery = "sam_rank", param = "vipdiamond",   length = "4w", coinCost = 2000 },
    { id = "vip_legendary", name = "VIP Legendary", desc = "Grade VIP Legendary (4 semaines)", icon = "crown", category = "vip", delivery = "sam_rank", param = "viplegendary", length = "4w", coinCost = 5000 },

    -- ========================= AVANTAGES ========================
    -- Packages SBuy (ids verifies dans SBuy.Config.ListPackages).
    { id = "kevlar_100",   name = "Kevlar 100",          desc = "Armure 100 a chaque respawn",  icon = "box",    category = "avantages", delivery = "sbuy_package", param = 34, coinCost = 2500 },
    { id = "kevlar_150",   name = "Kevlar 150",          desc = "Armure 150 a chaque respawn",  icon = "box",    category = "avantages", delivery = "sbuy_package", param = 35, coinCost = 4000 },
    { id = "munitions",    name = "Munitions Illimitees",desc = "Munitions quasi illimitees",   icon = "box",    category = "avantages", delivery = "sbuy_package", param = 36, coinCost = 1500 },
    { id = "licence_arme", name = "Licence d'arme perm", desc = "Licence d'arme permanente",    icon = "ticket", category = "avantages", delivery = "sbuy_package", param = 39, coinCost = 500  },
    -- Vapes : SWEPs livrees comme armes perm (verifier les classes).
    { id = "vape_us",    name = "Vape Americaine",    desc = "Vape boutique",  icon = "star", category = "avantages", delivery = "sbuy_weapon", param = "weapon_vape_american",      coinCost = 800 },
    { id = "vape_juicy", name = "Vape Juicy",         desc = "Vape boutique",  icon = "star", category = "avantages", delivery = "sbuy_weapon", param = "weapon_vape_juicy",         coinCost = 800 },
    { id = "vape_hallu", name = "Vape Hallucinogene", desc = "Vape boutique",  icon = "star", category = "avantages", delivery = "sbuy_weapon", param = "weapon_vape_hallucinogenic", coinCost = 800 },
    -- /!\ Livraison in-game introuvable dans les scripts -> a completer avant activation :
    -- { id = "pack_voleur", name = "Pack Voleur",  icon = "box", category = "avantages", delivery = "???", param = nil, coinCost = 1500 },
    -- { id = "plaque_perso",name = "Plaque Perso", icon = "box", category = "avantages", delivery = "???", param = nil, coinCost = 1000 },

    -- =========================== ARMES ==========================
    -- Armes perm boutique (sbuy_givelifeweapon <classe>). PrintName -> classe.
    { id = "couteau_squid", name = "Couteau Squid", desc = "Couteau (50 degats)",  icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "weapon_squid_knife",                       coinCost = 500  },
    { id = "dsr1",    name = "DSR1 Nikke", desc = "Sniper (120 degats)",     icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_warface_amp_dsr1_nikke_d", coinCost = 6000 },
    { id = "arx160",  name = "ARX 160",    desc = "Fusil (28 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_arx160",                  coinCost = 2500 },
    { id = "arc",     name = "Arc",        desc = "Arc (50 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "rust_bow",                         coinCost = 1000 },
    { id = "revolver",name = "Revolver",   desc = "Revolver (25 degats)",    icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_m29satan",                     coinCost = 1000 },
    { id = "deagle",  name = "Deagle",     desc = "Deagle (25 degats)",      icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_deagle",                       coinCost = 1000 },
    { id = "vector",  name = "Vector",     desc = "SMG (20 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_vector",                       coinCost = 1500 },
    { id = "mp40",    name = "MP40",       desc = "SMG (20 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_wpn_steyrmp40",                         coinCost = 1500 },
    { id = "mp5k",    name = "MP5K",       desc = "SMG (20 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_wpn_hkmp5kpdw",           coinCost = 1500 },
    { id = "scarh",   name = "SCAR-H",     desc = "Fusil (25 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_scar_h_ssr",                         coinCost = 2000 },
    { id = "famas",   name = "FAMAS",      desc = "Fusil (25 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_famas",                        coinCost = 2000 },
    { id = "m4a1",    name = "M4A1",       desc = "Fusil (25 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_eftm4a1",                         coinCost = 2000 },
    { id = "mk18",    name = "MK18",       desc = "Fusil (28 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_mk18",                    coinCost = 2500 },
    { id = "ak47",    name = "AK-47",      desc = "Fusil (28 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ak47",                         coinCost = 2500 },
    { id = "l85",     name = "L85",        desc = "Fusil (28 degats)",       icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_l85a2",                          coinCost = 2500 },
    { id = "spas12",  name = "SPAS12",     desc = "Fusil a pompe (48 degats)",icon = "gun",category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_spas12",                       coinCost = 3000 },
    { id = "m870",    name = "M870",       desc = "Fusil a pompe (48 degats)",icon = "gun",category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_remington_m870",          coinCost = 3000 },
    { id = "canon_scie",name = "Canon Scie",desc = "Fusil a pompe (48 degats)",icon="gun",category = "armes", delivery = "sbuy_weapon", param = "tfa_custom_ranger",                coinCost = 3000 },
    { id = "m24",     name = "M24",        desc = "Sniper (80 degats)",      icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_remington_m24_sws",                          coinCost = 4000 },
    { id = "l115a3",  name = "L115A3",     desc = "Sniper (80 degats)",      icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_cod_accuracy_international_l115a3", coinCost = 4000 },
    { id = "m200",    name = "M200",       desc = "Sniper (80 degats)",      icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_ins2_warface_cheytac_m200",    coinCost = 4000 },
    { id = "minigun", name = "Minigun",    desc = "LMG (15 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_minigun",                      coinCost = 5000 },
    { id = "m249",    name = "M249",       desc = "LMG (20 degats)",         icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_m249lmg",                       coinCost = 5000 },
    { id = "couteau_lapin", name = "Couteau Lapin", desc = "Couteau (50 degats)", icon = "gun", category = "armes", delivery = "sbuy_weapon", param = "tfa_knif_pool_m", coinCost = 1000 },

    -- ========================= VOITURES =========================
    -- Livrees via Realistic Car Dealer : rcd_give_vehicle <sid> <id>.
    -- param = id RCD, coinCost = coinsPrice de la boutique.
    { id = "car_22", name = "2010 Porsche Panamera",                  icon = "car", category = "voitures", delivery = "rcd_car", param = 22, coinCost = 1000 },
    { id = "car_23", name = "2011 BMW X5M",                           icon = "car", category = "voitures", delivery = "rcd_car", param = 23, coinCost = 1500 },
    { id = "car_24", name = "2013 Mclaren 570s",                      icon = "car", category = "voitures", delivery = "rcd_car", param = 24, coinCost = 3000 },
    { id = "car_25", name = "2015 Range Rover Sport",                 icon = "car", category = "voitures", delivery = "rcd_car", param = 25, coinCost = 1000 },
    { id = "car_26", name = "2020 Audi RS6 Avant",                    icon = "car", category = "voitures", delivery = "rcd_car", param = 26, coinCost = 2000 },
    { id = "car_27", name = "Shelby",                                 icon = "car", category = "voitures", delivery = "rcd_car", param = 27, coinCost = 2000 },
    { id = "car_28", name = "Koenigsegg Gemera",                      icon = "car", category = "voitures", delivery = "rcd_car", param = 28, coinCost = 3000 },
    { id = "car_29", name = "Mclaren Senna GTR",                      icon = "car", category = "voitures", delivery = "rcd_car", param = 29, coinCost = 3000 },
    { id = "car_30", name = "Mercedes Benz S63 AMG Coupe",            icon = "car", category = "voitures", delivery = "rcd_car", param = 30, coinCost = 2000 },
    { id = "car_31", name = "Aston Martin DBX 2023",                  icon = "car", category = "voitures", delivery = "rcd_car", param = 31, coinCost = 2500 },
    { id = "car_32", name = "Aston Martin Vantage V12 2023",          icon = "car", category = "voitures", delivery = "rcd_car", param = 32, coinCost = 3000 },
    { id = "car_33", name = "Audi RS3 Sportback 2021",                icon = "car", category = "voitures", delivery = "rcd_car", param = 33, coinCost = 1500 },
    { id = "car_34", name = "Bentley Continental GT Convertible 2020",icon = "car", category = "voitures", delivery = "rcd_car", param = 34, coinCost = 2500 },
    { id = "car_35", name = "BMW M3 2021",                            icon = "car", category = "voitures", delivery = "rcd_car", param = 35, coinCost = 2000 },
    { id = "car_36", name = "Brabus G900 6x6 G Wagon 2021",           icon = "car", category = "voitures", delivery = "rcd_car", param = 36, coinCost = 3000 },
    { id = "car_37", name = "Brabus G900 G Wagon 2021",               icon = "car", category = "voitures", delivery = "rcd_car", param = 37, coinCost = 2500 },
    { id = "car_38", name = "Cadillac CT5-V Blackwing 2022",          icon = "car", category = "voitures", delivery = "rcd_car", param = 38, coinCost = 2000 },
    { id = "car_39", name = "Mercedes-AMG A 45 S 2020",               icon = "car", category = "voitures", delivery = "rcd_car", param = 39, coinCost = 1500 },
    { id = "car_40", name = "Mercedes-AMG E63s 2021",                 icon = "car", category = "voitures", delivery = "rcd_car", param = 40, coinCost = 2000 },
    { id = "car_41", name = "Porsche 718 Cayman GT4 2022",            icon = "car", category = "voitures", delivery = "rcd_car", param = 41, coinCost = 2500 },
    { id = "car_42", name = "Porsche 911 Turbo S 2021",               icon = "car", category = "voitures", delivery = "rcd_car", param = 42, coinCost = 2500 },
    { id = "car_43", name = "Volkswagen Golf GTI 2020",               icon = "car", category = "voitures", delivery = "rcd_car", param = 43, coinCost = 1500 },
    { id = "car_44", name = "Volvo V60 2018",                         icon = "car", category = "voitures", delivery = "rcd_car", param = 44, coinCost = 1500 },
    { id = "car_45", name = "Alfa Romeo Giulia GTAm",                 icon = "car", category = "voitures", delivery = "rcd_car", param = 45, coinCost = 2000 },
    { id = "car_46", name = "Lamborghini Revuelto",                   icon = "car", category = "voitures", delivery = "rcd_car", param = 46, coinCost = 3000 },
    { id = "car_47", name = "Bugatti Vision Gran Turismo 2015",       icon = "car", category = "voitures", delivery = "rcd_car", param = 47, coinCost = 3000 },
    { id = "car_48", name = "Honda Civic Type R FK8 '17",             icon = "car", category = "voitures", delivery = "rcd_car", param = 48, coinCost = 2000 },
    { id = "car_49", name = "Fiat Multipla",                          icon = "car", category = "voitures", delivery = "rcd_car", param = 49, coinCost = 1000 },
    { id = "car_50", name = "MINI JCW Convertible",                   icon = "car", category = "voitures", delivery = "rcd_car", param = 50, coinCost = 1500 },
    { id = "car_54", name = "Peugeot 406 Taxi",                       icon = "car", category = "voitures", delivery = "rcd_car", param = 54, coinCost = 500  },
    { id = "car_55", name = "Skoda Karoq 2018",                       icon = "car", category = "voitures", delivery = "rcd_car", param = 55, coinCost = 500  },
    { id = "car_57", name = "Lamborghini Huracan Sterrato 2024",      icon = "car", category = "voitures", delivery = "rcd_car", param = 57, coinCost = 3000 },
}
]=])
A("addons/sunseteasy_marketplace/lua/","sunseteasy_marketplace/sh_util.lua",[=[
--[[
    SunsetEasyRP - Marketplace
    Helpers partages
]]--

Marketplace = Marketplace or {}

-- Catalogue complet = produits de base + import auto des packages SBuy.
-- Construit cote serveur (SBuy est server-only) ; le client recoit la liste
-- toute prete dans le payload du menu.
function Marketplace.BuildCatalog()
    local t = {}
    for _, p in ipairs(Marketplace.Config.Products or {}) do
        t[#t + 1] = p
    end

    if SERVER and Marketplace.Config.AutoImportSBuyPackages
        and SBuy and SBuy.Config and istable(SBuy.Config.ListPackages) then
        for id, pkg in pairs(SBuy.Config.ListPackages) do
            if pkg.bEnabled ~= false then
                t[#t + 1] = {
                    id       = "pkg_" .. id,
                    name     = pkg.sName or ("Package " .. id),
                    desc     = "Package boutique",
                    icon     = "ticket",
                    category = Marketplace.Config.PackageCategories[id]
                        or Marketplace.Config.DefaultPackageCategory or "avantages",
                    delivery = "sbuy_package",
                    param    = id,
                    coinCost = tonumber(pkg.iPrice) or 0,
                }
            end
        end
    end

    Marketplace._catalog = t
    return t
end

-- Retourne le catalogue (construit une fois, mis en cache).
function Marketplace.GetCatalog()
    return Marketplace._catalog or Marketplace.BuildCatalog()
end

-- Retourne la table produit par son id (ou nil).
function Marketplace.GetProduct(sId)
    for _, p in ipairs(Marketplace.GetCatalog()) do
        if p.id == sId then return p end
    end
    return nil
end

-- Prix en sunCoins paye par le preneur pour honorer une demande sur ce produit.
function Marketplace.CoinPrice(prod)
    if not prod then return 0 end
    return math.floor(tonumber(prod.coinCost) or 0)
end

-- Nombre de sunCoins livres au demandeur (produits "sbuy_coins").
function Marketplace.CoinAmount(prod)
    if not prod then return 0 end
    return math.floor(tonumber(prod.amount) or tonumber(prod.coinCost) or 0)
end

-- Prix valide : entier fini borne par MinPrice/MaxPrice. Renvoie nil si invalide.
-- /!\ net.ReadDouble peut livrer NaN / +-Inf via un message forge, et math.Clamp
-- ne neutralise PAS NaN (toute comparaison avec NaN est fausse) -> on rejette
-- explicitement avant tout calcul (sinon addMoney(-NaN) corromprait l'argent).
function Marketplace.SanitizePrice(iPrice)
    iPrice = tonumber(iPrice)
    if not iPrice then return nil end
    if iPrice ~= iPrice then return nil end                 -- NaN
    if iPrice == math.huge or iPrice == -math.huge then return nil end -- +-Inf
    iPrice = math.floor(iPrice)
    return math.Clamp(iPrice, Marketplace.Config.MinPrice or 1, Marketplace.Config.MaxPrice or 1e9)
end

if SERVER then
    -- Construit le catalogue une fois SBuy charge (import des packages).
    hook.Add("Initialize", "Marketplace:BuildCatalog", function()
        timer.Simple(1, function() Marketplace.BuildCatalog() end)
    end)

    -- Un joueur peut-il administrer (annuler) n'importe quelle demande ?
    function Marketplace.IsAdmin(ply)
        if not IsValid(ply) then return false end
        if ply:IsSuperAdmin() then return true end
        return Marketplace.Config.AdminRanks[ply:GetUserGroup()] == true
    end

    -- Un joueur peut-il PAYER en Suncoins pour honorer une demande ?
    -- Le staff gagne des Suncoins gratuitement : on l'empeche de les blanchir
    -- en argent DarkRP. Le superadmin reste autorise. (cf. C.BuyBlockedRanks)
    function Marketplace.CanBuy(ply)
        if not IsValid(ply) then return false end
        if ply:IsSuperAdmin() then return true end          -- owner : toujours autorise
        if ply:IsAdmin() then return false end              -- staff admin-flag : bloque
        if Marketplace.Config.BuyBlockedRanks[ply:GetUserGroup()] then return false end
        return true
    end

    -- Notification standardisee (DarkRP, fallback ChatPrint).
    function Marketplace.Notify(ply, iType, sMsg)
        if not IsValid(ply) then return end
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, iType or 0, 6, sMsg)
        else
            ply:ChatPrint(sMsg)
        end
    end
end
]=])
A("addons/sunseteasy_megaphone/lua/","sunseteasy_megaphone/cl_megaphone.lua",[=[
--[[
    SunsetEasyRP - Megaphone
    Client

      - volume de la voix des porteurs de megaphone (2D lointain, mur) : regle
        joueur par joueur avec SetVoiceVolumeScale, puis rendu tel quel ;
      - sons : petit larsen au debut de chaque phrase, claquement a la fin, souffle
        du haut-parleur pendant qu'il parle (etouffes derriere un mur) ;
      - anneau au sol autour du porteur : jusqu'ou on l'entend ;
      - commande de reglage du modele de vue : sunset_megaphone_vm.

    Le moteur ne permet pas de filtrer la voix elle-meme en Lua (pas d'egaliseur
    sur le flux vocal) : l'effet "megaphone" vient des sons ajoutes, l'effet
    "etouffe" de la baisse de volume + des sons passes en DSP passe-bas.
]]--

local C = SunsetMegaphone.Config

function SunsetMegaphone:HoldsEnabled(pPlayer)
    if not IsValid(pPlayer) then return false end
    local wep = pPlayer:GetActiveWeapon()
    return IsValid(wep) and wep:GetClass() == C.WeaponClass and wep.GetEnabled ~= nil and wep:GetEnabled()
end

-- ---------------------------------------------------------------------------
-- Volume des parleurs
-- ---------------------------------------------------------------------------

local tTargets = {}  -- [parleur] = { vol = 0..1, muffled = bool, b3D = bool }
local tOrig = {}     -- [parleur] = volume choisi par le joueur avant le megaphone
local tCur = {}      -- [parleur] = volume applique en ce moment
local tHiss = {}     -- [parleur] = CSoundPatch du souffle
local tHissMuffled = {} -- [parleur] = le souffle a ete lance etouffe (DSP)

local function StopHiss(pTalker)
    local snd = tHiss[pTalker]
    if snd then
        snd:Stop()
        tHiss[pTalker] = nil
    end
    tHissMuffled[pTalker] = nil
end

local StartHiss

local function Restore(pTalker)
    if tOrig[pTalker] ~= nil and IsValid(pTalker) then
        pTalker:SetVoiceVolumeScale(tOrig[pTalker])
    end
    tOrig[pTalker], tCur[pTalker] = nil, nil
    StopHiss(pTalker)
end

net.Receive("SunsetMegaphone.Vol", function()
    local tNew = {}
    for _ = 1, net.ReadUInt(7) do
        local iIndex = net.ReadUInt(8)
        local fVol = net.ReadUInt(5) / 20
        local bMuffled = net.ReadBool()
        local b3D = net.ReadBool()
        local pTalker = Entity(iIndex)
        if IsValid(pTalker) and pTalker:IsPlayer() and not pTalker:IsBot() then
            tNew[pTalker] = { vol = fVol, muffled = bMuffled, b3D = b3D }
        end
    end

    for pTalker in pairs(tTargets) do
        if not tNew[pTalker] then Restore(pTalker) end
    end
    tTargets = tNew

    -- le souffle suit le volume pendant que le porteur parle (relance si un mur
    -- apparait ou disparait : le DSP se choisit au lancement)
    for pTalker, snd in pairs(tHiss) do
        local t = tTargets[pTalker]
        if t then
            if t.muffled ~= tHissMuffled[pTalker] then
                StartHiss(pTalker, t)
            else
                snd:ChangeVolume(C.HissVolume * t.vol, 0.2)
            end
        end
    end
end)

-- Approche en douceur du volume voulu (pas de saut quand on passe un mur)
hook.Add("Think", "SunsetMegaphone:Volume", function()
    if not next(tTargets) then return end
    local fStep = FrameTime() * 2.5
    for pTalker, t in pairs(tTargets) do
        if not IsValid(pTalker) then
            tTargets[pTalker] = nil
            tOrig[pTalker], tCur[pTalker] = nil, nil
            StopHiss(pTalker)
        else
            if tOrig[pTalker] == nil then
                tOrig[pTalker] = pTalker:GetVoiceVolumeScale() or 1
                tCur[pTalker] = tOrig[pTalker]
            end
            local fWant = tOrig[pTalker] * t.vol
            local fCur = tCur[pTalker]
            if fCur ~= fWant then
                fCur = math.Approach(fCur, fWant, fStep)
                tCur[pTalker] = fCur
                pTalker:SetVoiceVolumeScale(fCur)
            end
        end
    end
end)

-- Le volume regle reste en memoire de GMod jusqu'a sa fermeture : on le rend
hook.Add("ShutDown", "SunsetMegaphone:Restore", function()
    for pTalker in pairs(tTargets) do Restore(pTalker) end
end)

-- ---------------------------------------------------------------------------
-- Sons
-- ---------------------------------------------------------------------------

-- 3D (porteur proche et transmis) : son pose sur le porteur ; sinon son "2D".
local function PlayMega(pTalker, sSound, fVolume, t)
    local pMe = LocalPlayer()
    local iDSP = (t and t.muffled) and C.MuffleDSP or 0
    local fVol = fVolume * (t and t.vol or 1)
    if pTalker == pMe or (t and t.b3D and not pTalker:IsDormant()) then
        pTalker:EmitSound(sSound, 80, 100, fVol, CHAN_AUTO, 0, iDSP)
    else
        pMe:EmitSound(sSound, 0, 100, fVol, CHAN_AUTO, 0, iDSP)
    end
end

StartHiss = function(pTalker, t)
    StopHiss(pTalker)
    if (C.HissVolume or 0) <= 0 then return end
    local bOnTalker = t.b3D and not pTalker:IsDormant()
    local snd = CreateSound(bOnTalker and pTalker or LocalPlayer(), C.Sounds.Hiss)
    if not snd then return end
    snd:SetSoundLevel(bOnTalker and 80 or 0)
    if t.muffled and C.MuffleDSP ~= 0 then snd:SetDSP(C.MuffleDSP) end
    snd:PlayEx(C.HissVolume * t.vol, 100)
    tHiss[pTalker] = snd
    tHissMuffled[pTalker] = t.muffled
end

hook.Add("PlayerStartVoice", "SunsetMegaphone:Start", function(pTalker)
    if not IsValid(pTalker) then return end
    if pTalker == LocalPlayer() then
        if SunsetMegaphone:HoldsEnabled(pTalker) then PlayMega(pTalker, C.Sounds.Key, C.KeyVolume * 0.6) end
        return
    end
    local t = tTargets[pTalker]
    if not t then return end
    PlayMega(pTalker, C.Sounds.Key, C.KeyVolume, t)
    StartHiss(pTalker, t)
end)

hook.Add("PlayerEndVoice", "SunsetMegaphone:End", function(pTalker)
    if not IsValid(pTalker) then return end
    if pTalker == LocalPlayer() then
        if SunsetMegaphone:HoldsEnabled(pTalker) then PlayMega(pTalker, C.Sounds.Unkey, C.KeyVolume * 0.6) end
        return
    end
    StopHiss(pTalker)
    local t = tTargets[pTalker]
    if t then PlayMega(pTalker, C.Sounds.Unkey, C.KeyVolume, t) end
end)

-- La liste DarkRP "qui vous entend" ne connait que la portee normale : masquee
-- tant que le megaphone est allume (l'anneau au sol la remplace)
hook.Add("HUDShouldDraw", "SunsetMegaphone:Receivers", function(sName)
    if sName == "DarkRP_ChatReceivers" and SunsetMegaphone:HoldsEnabled(LocalPlayer()) then return false end
end)

-- ---------------------------------------------------------------------------
-- Anneau au sol
-- ---------------------------------------------------------------------------

local mRing = Material("trails/laser")   -- halo lumineux autour de la ligne
-- coeur plein de la ligne (le laser seul est trop fin et trop sombre de loin)
local mRingCore = CreateMaterial("SunsetMegaphoneRingCore", "UnlitGeneric", {
    ["$basetexture"] = "color/white",
    ["$vertexcolor"] = 1,
    ["$vertexalpha"] = 1,
    ["$translucent"] = 1,
    ["$nocull"] = 1,
})
local tRing = {}             -- points (Vector) de l'anneau, colles au sol
local vRingBuilt, fRingNext = nil, 0
local tGround = { mask = MASK_SOLID_BRUSHONLY, collisiongroup = COLLISION_GROUP_WORLD }
local colRing = Color(255, 255, 255, 255)

local function BuildRing(vCenter, fRadius, tOut, bFlat)
    local n = C.RingSegments
    -- la ligne fait face a la camera : on la souleve de sa demi-largeur pour
    -- qu'elle ne s'enfonce pas a moitie dans le sol
    local fLift = C.RingWidth * 0.5 + 2
    for i = 1, n do
        local a = (i - 1) / n * math.pi * 2
        local x, y = vCenter.x + math.cos(a) * fRadius, vCenter.y + math.sin(a) * fRadius
        local z = vCenter.z
        if not bFlat then
            tGround.start = Vector(x, y, vCenter.z + 48)
            tGround.endpos = Vector(x, y, vCenter.z - 600)
            local tr = util.TraceLine(tGround)
            if tr.Hit and not tr.StartSolid then z = tr.HitPos.z end
        end
        local v = tOut[i]
        if v then
            v:SetUnpacked(x, y, z + fLift)
        else
            tOut[i] = Vector(x, y, z + fLift)
        end
    end
end

local function DrawStrip(tPts, fWidth, r, g, b, a)
    local n = #tPts
    if n < 3 then return end
    colRing.r, colRing.g, colRing.b, colRing.a = r, g, b, a
    render.StartBeam(n + 1)
    for i = 1, n + 1 do
        render.AddBeam(tPts[(i - 1) % n + 1], fWidth, (i - 1) / n * 40, colRing)
    end
    render.EndBeam()
end

local function DrawRing(tPts, fAlpha)
    local col = C.RingColor
    local w = C.RingWidth
    -- ligne pleine + halo, caches par les murs comme le reste du decor
    render.SetMaterial(mRingCore)
    DrawStrip(tPts, w, col.r, col.g, col.b, 235 * fAlpha)
    render.SetMaterial(mRing)
    DrawStrip(tPts, w * 2.5, col.r * fAlpha, col.g * fAlpha, col.b * fAlpha, 255 * fAlpha)
end

local tOtherRing = {}

hook.Add("PostDrawTranslucentRenderables", "SunsetMegaphone:Ring", function(bDepth, bSkybox, bSkybox3D)
    if bDepth or bSkybox or bSkybox3D or not C.ShowRing then return end
    local pMe = LocalPlayer()
    if not IsValid(pMe) then return end

    if SunsetMegaphone:HoldsEnabled(pMe) and pMe:Alive() then
        local vPos = pMe:GetPos()
        local fNow = RealTime()
        if not vRingBuilt or fNow >= fRingNext or vRingBuilt:DistToSqr(vPos) > 24 * 24 then
            BuildRing(vPos, C.Range, tRing)
            vRingBuilt = vPos
            fRingNext = fNow + 0.5
        end
        local fAlpha = pMe:IsSpeaking() and (0.85 + 0.15 * math.sin(fNow * 9)) or 0.8
        DrawRing(tRing, fAlpha)
    else
        vRingBuilt = nil
    end

    if not C.RingOthers then return end
    for _, p in ipairs(player.GetAll()) do
        if p ~= pMe and not p:IsDormant() and p:IsSpeaking() and SunsetMegaphone:HoldsEnabled(p) then
            BuildRing(p:GetPos(), C.Range, tOtherRing, true)
            DrawRing(tOtherRing, 0.5)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Reglage du modele de vue en jeu
--   sunset_megaphone_vm idle x y z p y r   /   sunset_megaphone_vm talk x y z p y r
-- Recopier ensuite la ligne affichee dans sh_config.lua.
-- ---------------------------------------------------------------------------

concommand.Add("sunset_megaphone_vm", function(_, _, tArgs)
    local sWhich = tArgs[1] == "talk" and "Talk" or "Idle"
    local n = function(i) return tonumber(tArgs[i]) or 0 end
    if #tArgs >= 4 then C["VM" .. sWhich .. "Pos"] = Vector(n(2), n(3), n(4)) end
    if #tArgs >= 7 then C["VM" .. sWhich .. "Ang"] = Angle(n(5), n(6), n(7)) end
    for _, s in ipairs({ "Idle", "Talk" }) do
        local v, a = C["VM" .. s .. "Pos"], C["VM" .. s .. "Ang"]
        print(string.format("C.VM%sPos = Vector(%.3f, %.3f, %.3f)  C.VM%sAng = Angle(%.2f, %.2f, %.2f)",
            s, v.x, v.y, v.z, s, a.p, a.y, a.r))
    end
end)
]=])
A("addons/sunseteasy_megaphone/lua/","sunseteasy_megaphone/sh_config.lua",[=[
--[[
    SunsetEasyRP - Megaphone
    Configuration partagee (client + serveur)

    Le megaphone est un SWEP (weapon_sunseteasy_megaphone). Clic gauche : on / off.
    Allume et en main, la voix du porteur :
      - porte jusqu'a Config.Range (au lieu de voiceDistance de DarkRP, 550) ;
      - traverse les murs, mais arrive etouffee (volume reduit) derriere un mur ;
      - reste spatialisee (3D) de pres, puis passe en 2D avec une baisse de volume
        progressive jusqu'au bout de la portee (le moteur ne sait pas regler la
        distance d'attenuation de la voix 3D).
    Le porteur voit au sol un anneau qui marque jusqu'ou on l'entend.

    Distances en unites Source (1 unite ~ 2,5 cm : 400 ~ 10 m).
]]--

SunsetMegaphone = SunsetMegaphone or {}
SunsetMegaphone.Config = SunsetMegaphone.Config or {}

local C = SunsetMegaphone.Config

-- Logs en console (activation, nombre d'auditeurs). Laisser a false en production.
C.Debug = false

C.WeaponClass = "weapon_sunseteasy_megaphone"

-- Portee de la voix avec le megaphone allume (DarkRP : voiceDistance = 550).
-- 825 ~ 21 m.
C.Range = 825

-- En dessous de cette distance (et si le porteur est dans le champ du moteur de
-- l'auditeur), la voix reste en 3D (on entend d'ou elle vient). Au-dela : 2D.
C.Range3D = 600

-- Volume de la voix en 2D : C.FarVolumeStart juste apres Range3D, puis baisse
-- lineaire jusqu'a C.FarVolumeEnd au bout de la portee (0 a 1).
C.FarVolumeStart = 0.8
C.FarVolumeEnd = 0.3

-- Voix entendue a travers un mur : volume multiplie par cette valeur (0 a 1).
C.MuffleVolume = 0.45

-- Frequence de recalcul des auditeurs (secondes). DarkRP recalcule toutes les 0,3 s.
C.UpdateInterval = 0.25

-- Sons (generes pour l'addon, envoyes aux joueurs par sv_resources.lua)
C.Sounds = {
    On    = "sunseteasy_megaphone/megaphone_on.wav",     -- allumage (clic gauche)
    Off   = "sunseteasy_megaphone/megaphone_off.wav",    -- extinction
    Key   = "sunseteasy_megaphone/megaphone_key.wav",    -- debut de parole (petit larsen)
    Unkey = "sunseteasy_megaphone/megaphone_unkey.wav",  -- fin de parole
    Hiss  = "sunseteasy_megaphone/megaphone_hiss.wav",   -- souffle du haut-parleur (boucle)
}
C.KeyVolume = 0.55
-- Souffle continu du haut-parleur pendant que le porteur parle (0 = desactive).
C.HissVolume = 0.16
-- Effet DSP applique aux sons du megaphone entendus a travers un mur
-- (31 = "Lowpass 2", son etouffe). 0 = aucun.
C.MuffleDSP = 31

-- Anneau au sol (vu par le porteur, megaphone allume en main)
C.ShowRing = true
C.RingColor = Color(255, 80, 60)
C.RingSegments = 72
-- Largeur de la ligne (unites) : ligne pleine, halo lumineux 2,5 fois plus large.
C.RingWidth = 16
-- Voir aussi l'anneau des AUTRES megaphones allumes pendant qu'ils parlent.
C.RingOthers = false

-- Tenue du megaphone vue par les autres (holdtypes HL2) : au repos / en parlant.
C.HoldTypeIdle = "normal"
C.HoldTypeTalk = "pistol"

-- Premiere personne : decalage du modele de vue (repere de l'oeil :
-- Vector(avant, gauche, haut), Angle(tangage, lacet, roulis)). Au repos, le
-- megaphone est tenu sur le cote ; quand on parle, le micro vient a la bouche.
-- Reglable en jeu : sunset_megaphone_vm idle|talk x y z p y r
C.VMIdlePos = Vector(-3.111, -6.995, 1.091)
C.VMIdleAng = Angle(0, 12, -4)
C.VMTalkPos = Vector(-17.797, 5.896, -4.661)
C.VMTalkAng = Angle(-3.32, -10.26, 0.29)
-- Vitesse du mouvement vers la bouche (1 = une seconde, 6 = ~0,17 s).
C.VMTalkSpeed = 6

-- Envoyer modeles, textures et sons aux joueurs (resource.AddSingleFile).
-- Mettre a false une fois le contenu ajoute a la collection workshop.
C.SendResources = true

for _, sSound in pairs(C.Sounds) do util.PrecacheSound(sSound) end
util.PrecacheModel("models/sunseteasy_megaphone/c_megaphone.mdl")
util.PrecacheModel("models/sunseteasy_megaphone/w_megaphone.mdl")
]=])
A("addons/sunseteasy_platup/lua/","sunseteasy_platup/cl_book.lua",[=[
--[[
    Sunset EasyRP - PlateUp
    Livre de recettes (DHTML, pattern payload/bridge du F4).
    Ouverture : R avec les mains de cuisinier, !recettes, clic gauche sur le panneau menu,
    commande console platup_recettes. Fermeture : Échap, R, bouton.
]]--

PlateUp = PlateUp or {}
local C = PlateUp.Config

local tApplianceNames = {
    counter = "Plan de travail", hob = "Plaque de cuisson", oven = "Four", sink = "Évier",
    platestack = "Pile d'assiettes", bin = "Poubelle", table = "Table",
}

local function buildPayload()
    local today = PlateUp.GetDishOfDay()
    local tDishes = {}
    for _, d in ipairs(PlateUp.Dishes) do
        local ing, app, ex = {}, {}, {}
        for _, id in ipairs(d.ingredients) do ing[#ing + 1] = PlateUp.ProviderName(id) end
        for _, k in ipairs(d.appliances) do app[#app + 1] = tApplianceNames[k] or k end
        for _, e in ipairs(d.extras or {}) do ex[#ex + 1] = PlateUp.ExtraLabel(e.id) end
        tDishes[#tDishes + 1] = {
            id = d.id, name = d.name, icon = d.icon or "", priceMult = d.priceMult or 1,
            ingredients = ing, appliances = app, extras = ex, extrasMax = d.extrasMax or 0,
            steps = d.steps or {}, variants = d.variants or {},
        }
    end
    local lp = LocalPlayer()
    local tUp = {}
    for id, u in SortedPairs(C.Upgrades) do
        tUp[#tUp + 1] = { id = id, name = u.name, desc = u.desc, owned = PlateUp.HasUpgrade(lp, id),
            price = math.max(0, math.floor(u.price or C.UpgradePrice or 500)) }
    end
    -- solde Suncoins (NWVar SBuy, lisible côté client) ; nil si la boutique est absente
    local iCoins = (lp.GetSunCoins and tonumber(lp:GetSunCoins())) or nil
    return {
        today = today and today.id or "",
        dishes = tDishes,
        upgrades = tUp,
        coins = iCoins,
        shopHelp = C.ShopHelp or "",
        money = { plate = C.PricePerPlate, extra = C.PricePerExtra },
        controls = {
            { "Clic gauche", "Prendre, poser, combiner, dresser sur une assiette, prendre la commande, servir, ramasser les assiettes sales : tout se fait au clic gauche." },
            { "Clic droit (maintenir)", "Découper, pétrir, plier, servir une portion (avec une assiette en main), laver une assiette à l'évier : elle arrive propre en main, rangez-la sur la pile puis revenez pour la suivante." },
            { "Touche E", "Manger : appuyez sur E sur un plat dressé posé sur un plan de travail (n'importe quel joueur, avec n'importe quelle arme), ou maintenez E avec le plat en main. Le joueur est nourri, l'assiette sale revient en cuisine." },
            { "Donner un plat", "Clic gauche sur un joueur avec un plat dressé en main : il le reçoit et peut le manger (touche E maintenue), l'assiette sale revient toute seule en cuisine. Pratique pour vendre vos plats en RP." },
            { "Touche R", "Ouvrir / fermer ce livre de recettes (aussi : !recettes dans le chat). !cuisine réaffiche le panneau d'aide." },
            { "Plaque / Four", "Posez l'aliment et attendez : la barre indique la cuisson. Un aliment oublié finit par brûler, il faut alors le jeter à la poubelle." },
            { "Clients", "Ils s'installent seuls. Quand un « ! » apparaît, prenez la commande (clic gauche sur la table), préparez ce qui est affiché au-dessus de chaque client, servez, puis ramassez les assiettes sales et lavez-les à l'évier." },
        },
    }
end

local sBookHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#0a0d1c; --bg1:#0f1326; --bg2:#151a33;
    --card:rgba(255,255,255,.035); --card2:rgba(255,255,255,.07);
    --stroke:rgba(255,255,255,.08); --stroke2:rgba(255,255,255,.16);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
button{font-family:inherit}
#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}
#window{position:absolute;left:50%;top:50%;width:68rem;height:44rem;transform:translate(-50%,-50%);display:flex;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 1rem 2rem rgba(0,0,0,.55);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.14),transparent 65%);pointer-events:none}
body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #window{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}

#side{width:17rem;background:rgba(7,9,20,.55);border-right:1px solid var(--stroke);display:flex;flex-direction:column;padding:1.2rem;position:relative;z-index:2}
#brand{display:flex;flex-direction:column;gap:.2rem;padding:.2rem .4rem .9rem}
#brand b{font-size:1.15rem;font-weight:800;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
#brand span{font-size:.7rem;color:var(--muted);font-weight:800;letter-spacing:.2em;text-transform:uppercase}
#list{flex:1;overflow-y:auto;display:flex;flex-direction:column;gap:.3rem;padding-right:.3rem}
#list::-webkit-scrollbar{width:.35rem}#list::-webkit-scrollbar-thumb{background:var(--card2);border-radius:1rem}
.dish{display:flex;align-items:center;gap:.7rem;padding:.6rem .75rem;border-radius:.7rem;color:var(--muted);font-weight:700;font-size:.9rem;cursor:pointer;border:1px solid transparent;transition:all .15s ease}
.dish:hover{color:var(--txt);background:var(--card2)}
.dish.active{color:var(--txt);background:var(--card2);border-color:var(--stroke2)}
.dish .ico{width:1.9rem;height:1.9rem;border-radius:.55rem;background:var(--card2);display:flex;align-items:center;justify-content:center;font-size:1.1rem;flex-shrink:0}
.dish.today .ico{background:var(--grad)}
.dish .tag{margin-left:auto;font-size:.6rem;font-weight:800;letter-spacing:.08em;text-transform:uppercase;color:#1a0d05;background:var(--acc1);padding:.15rem .4rem;border-radius:.4rem}
#sidefoot{font-size:.7rem;color:var(--muted2);padding-top:.8rem;line-height:1.5}
#sidefoot kbd{font-family:inherit;background:var(--card2);border:1px solid var(--stroke2);border-radius:.3rem;padding:0 .3rem;color:var(--txt);font-weight:700}

#main{flex:1;display:flex;flex-direction:column;min-width:0;position:relative;z-index:2}
#head{display:flex;align-items:center;gap:1rem;padding:1.2rem 1.5rem 1rem;border-bottom:1px solid var(--stroke)}
#head .big{width:3.6rem;height:3.6rem;border-radius:1rem;background:var(--grad);display:flex;align-items:center;justify-content:center;font-size:2rem;box-shadow:0 .4rem 1rem rgba(255,99,79,.35)}
#head h1{font-size:1.5rem;font-weight:800;line-height:1.1}
#head .sub{font-size:.78rem;color:var(--muted);font-weight:600;margin-top:.15rem}
#close{margin-left:auto;width:2.4rem;height:2.4rem;border-radius:.7rem;border:1px solid var(--stroke2);background:var(--card);color:var(--muted);font-size:1.1rem;font-weight:800;cursor:pointer}
#close:hover{color:var(--txt);background:var(--card2)}
#content{flex:1;overflow-y:auto;padding:1.2rem 1.5rem 1.5rem;display:flex;flex-direction:column;gap:1.1rem}
#content::-webkit-scrollbar{width:.4rem}#content::-webkit-scrollbar-thumb{background:var(--card2);border-radius:1rem}
.chips{display:flex;flex-wrap:wrap;gap:.4rem}
.chip{font-size:.74rem;font-weight:700;padding:.3rem .6rem;border-radius:.5rem;background:var(--card2);border:1px solid var(--stroke);color:var(--txt)}
.chip.k{color:var(--acc1)}
.sec{background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;padding:1rem 1.1rem}
.sec h2{font-size:.72rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted);margin-bottom:.7rem}
.steps{list-style:none;display:flex;flex-direction:column;gap:.55rem;counter-reset:s}
.steps li{display:flex;gap:.75rem;align-items:flex-start;font-size:.9rem;line-height:1.45;font-weight:500}
.steps li:before{counter-increment:s;content:counter(s);flex-shrink:0;width:1.6rem;height:1.6rem;border-radius:.5rem;background:var(--grad);color:#1a0d05;font-weight:800;font-size:.8rem;display:flex;align-items:center;justify-content:center}
.vars{display:grid;grid-template-columns:1fr 1fr;gap:.6rem}
.var{background:var(--card2);border:1px solid var(--stroke);border-radius:.7rem;padding:.7rem .8rem}
.var b{display:block;font-size:.85rem;margin-bottom:.35rem;color:var(--acc1)}
.var p{font-size:.78rem;color:var(--muted);line-height:1.45;font-weight:500}
.kv{display:flex;flex-direction:column;gap:.5rem}
.kv div{display:flex;gap:.8rem;align-items:flex-start;font-size:.8rem;line-height:1.45;color:var(--muted);font-weight:500}
.kv kbd{font-family:inherit;flex-shrink:0;min-width:8.5rem;text-align:center;background:var(--card2);border:1px solid var(--stroke2);border-radius:.4rem;padding:.2rem .5rem;color:var(--txt);font-weight:700;font-size:.74rem}
.ups{display:grid;grid-template-columns:1fr 1fr;gap:.6rem}
.up{display:flex;gap:.7rem;align-items:flex-start;background:var(--card2);border:1px solid var(--stroke);border-radius:.7rem;padding:.7rem .8rem;transition:all .15s ease}
.up.buy{cursor:pointer}
.up.buy:hover{background:rgba(255,255,255,.11);border-color:rgba(255,194,75,.45)}
.up .dot{width:.7rem;height:.7rem;border-radius:50%;background:var(--muted2);flex-shrink:0;margin-top:.3rem}
.up.owned .dot{background:var(--green);box-shadow:0 0 .6rem rgba(46,230,168,.6)}
.up .txt{flex:1;min-width:0}
.up b{display:block;font-size:.84rem}
.up p{font-size:.74rem;color:var(--muted);line-height:1.4;font-weight:500}
.up .price{flex-shrink:0;text-align:right;font-weight:800;color:var(--gold);font-size:1.05rem;line-height:1.05;padding-left:.5rem}
.up .price small{display:block;font-size:.58rem;font-weight:800;letter-spacing:.08em;text-transform:uppercase;color:var(--gold);opacity:.85;margin-top:.15rem}
.up.owned .price,.up.owned .price small{color:var(--green)}
.upshead{display:flex;align-items:center;gap:.8rem;margin-bottom:.7rem}
.upshead h2{margin:0;flex:1}
.coinbal{font-size:.78rem;font-weight:800;color:var(--gold);background:rgba(255,194,75,.12);border:1px solid rgba(255,194,75,.35);border-radius:.5rem;padding:.25rem .6rem}
.hint{font-size:.72rem;color:var(--muted2);font-weight:500;margin-top:.6rem}
#modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(4,6,14,.62);display:none;align-items:center;justify-content:center;z-index:5}
#modal.on{display:flex}
.mbox{width:27rem;max-width:90%;background:linear-gradient(160deg,#171d3d,#0f1329);border:1px solid var(--stroke2);border-radius:1rem;padding:1.2rem 1.3rem;box-shadow:0 1rem 2rem rgba(0,0,0,.5)}
.mbox h3{font-size:1.05rem;font-weight:800;margin-bottom:.4rem}
.mbox p{font-size:.82rem;color:var(--muted);line-height:1.5;font-weight:500;margin-bottom:.45rem}
.mbox p b{color:var(--txt)}
.mbox .big{font-size:1.5rem;font-weight:800;color:var(--gold);margin:.25rem 0 .6rem}
.mbox .ok{color:var(--green)} .mbox .bad{color:var(--red)}
.mbox .btns{display:flex;gap:.6rem;justify-content:flex-end;margin-top:.9rem}
.btn{border:1px solid var(--stroke2);background:var(--card2);color:var(--txt);border-radius:.6rem;padding:.5rem .95rem;font-weight:700;font-size:.82rem;cursor:pointer}
.btn:hover{background:rgba(255,255,255,.12)}
.btn.p{background:var(--grad);color:#1a0d05;border-color:transparent}
.btn.p:hover{filter:brightness(1.08)}
.btn[disabled]{opacity:.5;cursor:default}
.money{display:flex;gap:.6rem;flex-wrap:wrap}
.money div{flex:1;min-width:9rem;background:var(--card2);border:1px solid var(--stroke);border-radius:.7rem;padding:.7rem .8rem}
.money b{display:block;font-size:1.1rem;font-weight:800;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
.money span{font-size:.72rem;color:var(--muted);font-weight:600}
</style>
</head>
<body>
<div id="dim"></div>
<div id="window">
  <div id="side">
    <div id="brand"><b>Livre de recettes</b><span>Cuisine Sunset</span></div>
    <div id="list"></div>
    <div id="sidefoot"><kbd>Échap</kbd> ou <kbd>R</kbd> pour fermer<br>Un plat différent chaque jour</div>
  </div>
  <div id="main">
    <div id="head">
      <div class="big" id="hIco"></div>
      <div><h1 id="hName"></h1><div class="sub" id="hSub"></div></div>
      <button id="close" title="Fermer">✕</button>
    </div>
    <div id="content"></div>
  </div>
  <div id="modal"><div class="mbox" id="mbox"></div></div>
</div>
<script>
var DATA = __PAYLOAD__;
var current = DATA.today;

function esc(s){return String(s==null?'':s).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c];});}
function money(n){return String(Math.round(n)).replace(/\B(?=(\d{3})+(?!\d))/g,' ')+' $';}
function coins(n){return String(Math.round(n||0)).replace(/\B(?=(\d{3})+(?!\d))/g,' ');}
function findUp(id){var u=null;DATA.upgrades.forEach(function(x){if(x.id===id)u=x;});return u;}

// ---- Améliorations : prix en Suncoins, achat au clic (confirmation), vérifié serveur ----
function upgradesHtml(){
  var have=(DATA.coins==null)?null:DATA.coins;
  var h='<div class="sec"><div class="upshead"><h2>Améliorations (boutique)</h2>'+(have==null?'':'<span class="coinbal">Mes Suncoins : '+coins(have)+'</span>')+'</div><div class="ups">';
  h+=DATA.upgrades.map(function(u){
    return '<div class="up'+(u.owned?' owned':' buy')+'" data-id="'+esc(u.id)+'"><div class="dot"></div><div class="txt"><b>'+esc(u.name)+'</b><p>'+esc(u.desc)+'</p></div><div class="price">'+(u.owned?'✓<small>débloquée</small>':coins(u.price)+'<small>Suncoins</small>')+'</div></div>';
  }).join('');
  return h+'</div><p class="hint">Cliquez sur une amélioration pour l\'acheter avec vos Suncoins. Les achats sont définitifs et conservés d\'une session à l\'autre.</p></div>';
}
var pending=null;
function modal(html){document.getElementById('mbox').innerHTML=html;document.getElementById('modal').className='on';if(window.gmod&&gmod.Modal)gmod.Modal(true);}
function closeModal(){document.getElementById('modal').className='';pending=null;if(window.gmod&&gmod.Modal)gmod.Modal(false);}
function openBuy(id){
  var u=findUp(id); if(!u||u.owned)return;
  if(window.gmod&&gmod.PlaySound)gmod.PlaySound('click');
  var have=(DATA.coins==null)?null:DATA.coins;
  var head='<h3>'+esc(u.name)+'</h3><p>'+esc(u.desc)+'</p><div class="big">'+coins(u.price)+' Suncoins</div>';
  if(have!=null&&have<u.price){
    modal(head+'<p class="bad"><b>Il vous manque '+coins(u.price-have)+' Suncoins</b> (vous en avez '+coins(have)+').</p><p>'+esc(DATA.shopHelp)+'</p><div class="btns"><button class="btn p" onclick="closeModal()">Compris</button></div>');
    return;
  }
  pending=id;
  modal(head+'<p>En confirmant, <b>'+coins(u.price)+' Suncoins</b> seront débités de votre compte'+(have!=null?' (solde actuel : <b>'+coins(have)+'</b>)':'')+'. L\'amélioration est définitive et conservée entre les sessions.</p><div class="btns"><button class="btn" onclick="closeModal()">Annuler</button><button class="btn p" id="mconfirm" onclick="confirmBuy()">Payer '+coins(u.price)+' Suncoins</button></div>');
}
function confirmBuy(){
  if(!pending)return;
  var b=document.getElementById('mconfirm'); if(b){b.disabled=true;b.textContent='Achat en cours…';}
  if(window.gmod&&gmod.Buy)gmod.Buy(pending);
}
window.PUBuyResult=function(r){
  if(r.owned){DATA.upgrades.forEach(function(u){u.owned=r.owned.indexOf(u.id)>=0;});}
  if(r.have!=null)DATA.coins=r.have;
  var u=findUp(r.id); var h='<h3>'+esc(u?u.name:r.id)+'</h3>';
  if(r.status==='ok'){h+='<p class="ok"><b>Amélioration débloquée !</b></p><p>'+coins(r.price)+' Suncoins débités. Nouveau solde : <b>'+coins(r.have)+' Suncoins</b>.</p>';}
  else if(r.status==='poor'){h+='<p class="bad"><b>Il vous manque '+coins(r.price-r.have)+' Suncoins</b> (vous en avez '+coins(r.have)+').</p><p>'+esc(DATA.shopHelp)+'</p>';}
  else if(r.status==='owned'){h+='<p class="ok">Vous possédez déjà cette amélioration.</p>';}
  else if(r.status==='wait'){h+='<p>Vos améliorations sont en train de se charger. Réessayez dans quelques secondes.</p>';}
  else if(r.status==='unavailable'){h+='<p class="bad">La boutique Suncoins n\'est pas disponible pour le moment. Aucun Suncoin n\'a été débité.</p>';}
  else {h+='<p class="bad">L\'achat n\'a pas pu être enregistré. Aucun Suncoin n\'a été débité, réessayez plus tard.</p>';}
  h+='<div class="btns"><button class="btn p" onclick="closeModal()">OK</button></div>';
  pending=null; var sc=document.getElementById('content').scrollTop; renderDish(); document.getElementById('content').scrollTop=sc; modal(h);
};

function renderList(){
  var el=document.getElementById('list'); var h='';
  DATA.dishes.forEach(function(d){
    var today=d.id===DATA.today;
    h+='<div class="dish'+(today?' today':'')+(d.id===current?' active':'')+'" data-id="'+d.id+'"><div class="ico">'+esc(d.icon)+'</div><span>'+esc(d.name)+'</span>'+(today?'<span class="tag">Aujourd\'hui</span>':'')+'</div>';
  });
  el.innerHTML=h;
  Array.prototype.forEach.call(el.querySelectorAll('.dish'),function(n){n.onclick=function(){current=n.getAttribute('data-id');render();if(window.gmod&&gmod.PlaySound)gmod.PlaySound('click');};});
}

function renderDish(){
  var d=null; DATA.dishes.forEach(function(x){if(x.id===current)d=x;}); if(!d)d=DATA.dishes[0]; if(!d)return;
  document.getElementById('hIco').textContent=d.icon;
  document.getElementById('hName').textContent=d.name;
  var base=DATA.money.plate*d.priceMult;
  document.getElementById('hSub').textContent=(d.id===DATA.today?'Plat du jour · ':'')+money(base)+' par assiette'+(d.extras.length?' + '+money(DATA.money.extra*d.priceMult)+' par variante':'');
  var h='';
  h+='<div class="chips">'+d.appliances.map(function(a){return '<span class="chip k">'+esc(a)+'</span>';}).join('')+d.ingredients.map(function(a){return '<span class="chip">'+esc(a)+'</span>';}).join('')+'</div>';
  h+='<div class="sec"><h2>Préparation</h2><ol class="steps">'+d.steps.map(function(s){return '<li>'+esc(s)+'</li>';}).join('')+'</ol></div>';
  if(d.variants.length){
    h+='<div class="sec"><h2>Variantes'+(d.extrasMax?' · jusqu\'à '+d.extrasMax+' par commande':'')+'</h2><div class="vars">'+d.variants.map(function(v){return '<div class="var"><b>'+esc(v.name)+'</b><p>'+v.steps.map(esc).join('<br>')+'</p></div>';}).join('')+'</div></div>';
  }
  if(DATA.upgrades.length)h+=upgradesHtml();
  h+='<div class="sec"><h2>Rappels</h2><div class="kv">'+DATA.controls.map(function(c){return '<div><kbd>'+esc(c[0])+'</kbd><span>'+esc(c[1])+'</span></div>';}).join('')+'</div></div>';
  h+='<div class="sec"><h2>Gains</h2><div class="money"><div><b>'+money(DATA.money.plate)+'</b><span>par assiette servie (base)</span></div><div><b>+'+money(DATA.money.extra)+'</b><span>par variante demandée</span></div><div><b>× plat</b><span>chaque plat a son multiplicateur (raviolis, sauté… payent plus)</span></div></div></div>';
  var el=document.getElementById('content');
  el.innerHTML=h;
  el.scrollTop=0;
  Array.prototype.forEach.call(el.querySelectorAll('.up.buy'),function(n){n.onclick=function(){openBuy(n.getAttribute('data-id'));};});
}

function render(){renderList();renderDish();}

function closeBook(){ if(document.body.className==='closing')return; document.body.className='closing'; if(window.gmod&&gmod.Close)gmod.Close(); }
window.PUClose=function(){document.body.className='closing';};

document.getElementById('close').onclick=closeBook;
document.addEventListener('keydown',function(e){
  if(e.key==='Escape'||e.keyCode===27||e.key==='r'||e.key==='R'){
    e.preventDefault();
    if(document.getElementById('modal').className==='on'){closeModal();}else{closeBook();}
  }
});
render();
if(window.gmod&&gmod.Ready)gmod.Ready();
</script>
</body>
</html>]==]

local tUISounds = { click = "ui/buttonclick.wav", open = "ui/buttonclickrelease.wav", buy = "garrysmod/content_downloaded.wav" }

function PlateUp.CloseBook()
    local vFrame = PlateUp.BookFrame
    if not IsValid(vFrame) or vFrame.bClosing then return end
    -- Livre Lua (32 bits) : fermeture animée du kit, popup compris
    if vFrame.bSUI then
        vFrame.bForceClose = true
        vFrame:Close()
        return
    end
    vFrame.bClosing = true
    if IsValid(vFrame.vHTML) then vFrame.vHTML:QueueJavascript("window.PUClose && PUClose();") end
    timer.Simple(0.22, function()
        if IsValid(vFrame) then vFrame:Remove() end
    end)
end

function PlateUp.OpenBookLocal()
    if IsValid(PlateUp.BookFrame) then
        PlateUp.CloseBook()
        return
    end
    -- réservé aux cuisiniers (et admins)
    local lp = LocalPlayer()
    if not (PlateUp.CanCook(lp) or PlateUp.IsAdmin(lp)) then return end

    -- Client 32 bits : version Lua (cl_book_lua.lua), le DHTML épuise la mémoire
    if SunsetUI and SunsetUI.UseLua() and PlateUp.OpenBookLua then return PlateUp.OpenBookLua(buildPayload()) end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint(w, h) end
    -- Échap / R : ferme d'abord la fenêtre d'achat si elle est ouverte, sinon le livre
    function vFrame:CloseRequest()
        if self.bModal and IsValid(self.vHTML) then
            self.vHTML:QueueJavascript("window.closeModal && closeModal();")
        else
            PlateUp.CloseBook()
        end
    end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE or iKey == KEY_R then self:CloseRequest() end
    end
    -- R ferme quel que soit le panel qui a le focus (on attend d'abord le relâchement)
    vFrame.bArmed = false
    function vFrame:Think()
        if input.IsKeyDown(KEY_R) or input.IsKeyDown(KEY_ESCAPE) then
            if self.bArmed then
                self.bArmed = false
                self:CloseRequest()
            end
        else
            self.bArmed = true
        end
    end
    PlateUp.BookFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML

    vHTML:AddFunction("gmod", "Close", function() PlateUp.CloseBook() end)
    vHTML:AddFunction("gmod", "Ready", function() if IsValid(vHTML) then vHTML:RequestFocus() end end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local s = tUISounds[sKey]
        if s then surface.PlaySound(s) end
    end)
    vHTML:AddFunction("gmod", "Modal", function(bOpen) vFrame.bModal = tobool(bOpen) end)
    -- achat d'une amélioration : simple demande, tout est vérifié et débité côté serveur
    vHTML:AddFunction("gmod", "Buy", function(sId)
        if not isstring(sId) or #sId > 32 or not C.Upgrades[sId] then return end
        if (PlateUp.NextBuy or 0) > CurTime() then return end
        PlateUp.NextBuy = CurTime() + 1
        net.Start("PlateUp_BuyUpgrade")
        net.WriteString(sId)
        net.SendToServer()
    end)

    local sJson = util.TableToJSON(buildPayload()) or "{}"
    sJson = sJson:gsub("</", "<\\/")
    local sHtml = sBookHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)
    vHTML:MakePopup()
    surface.PlaySound(tUISounds.open)
end

net.Receive("PlateUp_OpenBook", function() PlateUp.OpenBookLocal() end)

-- Résultat d'un achat : la fenêtre du livre affiche le message et met à jour la liste
net.Receive("PlateUp_BuyResult", function()
    local t = {
        status = net.ReadString(),
        id = net.ReadString(),
        have = net.ReadInt(32),
        price = net.ReadInt(32),
        owned = {},
    }
    for _, id in ipairs(string.Explode(",", net.ReadString())) do
        if id ~= "" then t.owned[#t.owned + 1] = id end
    end
    if t.status == "ok" then surface.PlaySound(tUISounds.buy) end
    local vFrame = PlateUp.BookFrame
    -- Livre Lua (32 bits) : le popup de résultat est géré côté Lua
    if IsValid(vFrame) and vFrame.bSUI then
        if PlateUp.BookLuaBuyResult then PlateUp.BookLuaBuyResult(vFrame, t) end
        return
    end
    if IsValid(vFrame) and IsValid(vFrame.vHTML) then
        local sJson = (util.TableToJSON(t) or "{}"):gsub("</", "<\\/")
        vFrame.vHTML:QueueJavascript("window.PUBuyResult && PUBuyResult(" .. sJson .. ");")
    end
end)
concommand.Add("platup_recettes", function() PlateUp.OpenBookLocal() end)
]=])
A("addons/sunseteasy_platup/lua/","sunseteasy_platup/cl_book_lua.lua",[=[
--[[
    Sunset EasyRP - PlateUp
    Livre de recettes en Lua pur (clients 32 bits)

    Même livre que la version DHTML (cl_book.lua), rendu en VGUI avec le kit
    SunsetUI (opti_lib_sunsetlibrary). Choisi par PlateUp.OpenBookLocal quand
    SunsetUI.UseLua() : client 32 bits, ou "sunset_ui_lua 1" pour tester.

    Données : le même payload que le HTML (buildPayload de cl_book.lua).
    Achat d'une amélioration : même demande que le pont gmod.Buy
    (PlateUp_BuyUpgrade, 1 s minimum entre deux demandes) ; le résultat
    (PlateUp_BuyResult) arrive dans PlateUp.BookLuaBuyResult.
    R / Échap : ferment d'abord la fenêtre d'achat si elle est ouverte.

    Les icônes des plats sont des emoji dans le HTML : ici une tuile avec
    l'initiale du plat (couleur propre au plat, dégradé pour le plat du jour).

    SunsetUI est résolu à l'ouverture, jamais au chargement du fichier.
]]--

PlateUp = PlateUp or {}

local SUI, C -- kit SunsetUI (résolu à l'ouverture du livre)

local tUISounds = { click = "ui/buttonclick.wav", open = "ui/buttonclickrelease.wav" }

-- Couleurs propres au livre (créées une fois)
local cDarkTxt  = Color(26, 13, 5)          -- #1a0d05 (texte sur dégradé / pastille)
local cIcoBg    = Color(255, 255, 255, 18)  -- --card2 (tuile d'un plat)
local cCoinBg   = Color(52, 47, 53)         -- rgba(255,194,75,.12) sur la carte
local cCoinLine = Color(105, 85, 59)        -- rgba(255,194,75,.35)
local cUpHover  = Color(49, 52, 73)         -- rgba(255,255,255,.11)
local cUpLineH  = Color(133, 107, 65)       -- rgba(255,194,75,.45)
local cModalDim = Color(4, 6, 14, 158)      -- rgba(4,6,14,.62)
local cBtnBg    = Color(38, 42, 72)         -- .btn : --card2 sur le popup
local cBtnBgH   = Color(50, 53, 82)         -- rgba(255,255,255,.12)
local cBtnLine  = Color(59, 63, 90)         -- --stroke2 sur le popup

-- Couleur de l'initiale de chaque plat (remplace l'emoji du HTML)
local tDishColors = {
    steak = Color(232, 104, 92),     salad = Color(120, 214, 120),   pizza = Color(255, 184, 77),
    dumplings = Color(240, 214, 170), burger = Color(236, 150, 70),  sandwich = Color(240, 200, 110),
    turkey = Color(206, 140, 92),    pies = Color(226, 166, 96),     spaghetti = Color(255, 128, 96),
    fish = Color(110, 184, 244),     tacos = Color(250, 204, 70),    hotdogs = Color(240, 116, 84),
    fajitas = Color(232, 172, 104),  breakfast = Color(255, 218, 96), stirfry = Color(200, 132, 236),
}

-- Polices (peu de combinaisons : partagées avec le reste du kit)
local tFontDefs = {
    title  = { "Bold", 1.5 },     -- nom du plat, gros prix du popup, initiale de l'en-tête
    brand  = { "Bold", 1.15 },    -- "Livre de recettes"
    price  = { "Bold", 1.05 },    -- prix des améliorations, gains, titre du popup
    dish   = { "Bold", 0.9 },     -- liste des plats
    body   = { "Medium", 0.9 },   -- étapes de préparation
    smallb = { "Bold", 0.8 },     -- pastilles, touches, noms, boutons
    small  = { "Medium", 0.78 },  -- textes secondaires
    tiny   = { "Bold", 0.66 },    -- titres de section, étiquettes
}
local tFontCache = {}

local function F(sKey)
    local sFont = tFontCache[sKey]
    if sFont then return sFont end
    local t = tFontDefs[sKey] or tFontDefs.small
    sFont = SUI.Font(t[1], t[2])
    tFontCache[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "PlateUp:BookLuaFonts", function()
    tFontCache = {}
end)

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- Glyphes hors Latin-1 des textes de config -> ASCII (atlas des polices en 32 bits)
local tGlyphs = {
    ["→"] = "->", ["…"] = "...", ["’"] = "'", ["‘"] = "'", ["“"] = "\"", ["”"] = "\"",
    ["—"] = "-", ["–"] = "-", ["œ"] = "oe", ["Œ"] = "OE",
}
local function Clean(s)
    s = tostring(s or "")
    if not s:find("[\196-\244]") then return s end
    for sFrom, sTo in pairs(tGlyphs) do s = s:gsub(sFrom, sTo) end
    -- le reste (emoji, symboles) est retiré
    s = s:gsub("[\196-\244][\128-\191]+", "")
    return s
end

-- Nombre arrondi avec espaces de milliers
local function Spaced(n)
    local s = tostring(math.floor((tonumber(n) or 0) + 0.5))
    local sSign, sDigits = s:match("^(%-?)(%d+)$")
    if not sDigits then return s end
    sDigits = sDigits:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return sSign .. string.TrimLeft(sDigits)
end
local function Money(n) return Spaced(n) .. " $" end   -- money() du JS
local function Coins(n) return Spaced(n or 0) end      -- coins() du JS

local function HoverStep(v, bAllowed)
    v.fHover = SUI.Approach(v.fHover or 0, (bAllowed ~= false and v:IsHovered()) and 1 or 0, 14)
    return v.fHover
end

local function FindUp(DATA, sId)
    for _, u in ipairs(DATA.upgrades) do
        if u.id == sId then return u end
    end
end

local function FindDish(DATA, sId)
    for _, d in ipairs(DATA.dishes) do
        if d.id == sId then return d end
    end
end

-- Paragraphe riche (texte normal + <b>) découpé en lignes à la largeur iMaxW.
-- tRuns = { { "texte", bGras }, ... }. Calculé une fois, dessiné tel quel.
local function WrapRuns(tRuns, iMaxW, cBase, cBold)
    local tLines, tLine, x = {}, {}, 0
    local bSpace = false
    for _, r in ipairs(tRuns) do
        local s = Clean(r[1])
        local sFont = r[2] and F("smallb") or F("small")
        local c = r[2] and cBold or cBase
        local iSpace = SUI.TextSize(" ", sFont)
        for sGap, sWord in s:gmatch("(%s*)(%S+)") do
            if sGap ~= "" then bSpace = true end
            local iW = SUI.TextSize(sWord, sFont)
            local iLead = (bSpace and #tLine > 0) and iSpace or 0
            if #tLine > 0 and x + iLead + iW > iMaxW then
                tLines[#tLines + 1] = tLine
                tLine, x, iLead = {}, 0, 0
            end
            local sPart = (iLead > 0 and " " or "") .. sWord
            local tLast = tLine[#tLine]
            if tLast and tLast.sFont == sFont and tLast.c == c then
                tLast.s = tLast.s .. sPart
            else
                tLine[#tLine + 1] = { s = sPart, sFont = sFont, c = c, x = x }
            end
            x = x + iLead + iW
            bSpace = false
        end
        if s:find("%s$") then bSpace = true end
    end
    if #tLine > 0 then tLines[#tLines + 1] = tLine end
    return tLines
end

-- Demande d'achat : même contrôle que le pont gmod.Buy (tout est vérifié serveur)
local function Buy(sId)
    local CFG = PlateUp.Config
    if not isstring(sId) or #sId > 32 or not CFG.Upgrades[sId] then return end
    if (PlateUp.NextBuy or 0) > CurTime() then return end
    PlateUp.NextBuy = CurTime() + 1
    net.Start("PlateUp_BuyUpgrade")
    net.WriteString(sId)
    net.SendToServer()
end

-- ---------------------------------------------------------------------------
-- Fenêtre d'achat (popup interne)
-- tParts : { "h3", s } | { "p", tRuns, cCouleur } | { "big", s }
-- tBtns  : { { sLabel, bPrimary, fn(vBtn) }, ... } alignés à droite
-- ---------------------------------------------------------------------------
local function ModalButton(vParent, sLabel, bPrimary)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.sLabel = sLabel
    v.bPrimary = bPrimary
    v.fHover = 0
    v.cTmp = Color(0, 0, 0)
    function v:SizeToLabel()
        self:SetSize(SUI.TextSize(self.sLabel, F("smallb")) + SUI.R(0.95) * 2 + 2, draw.GetFontHeight(F("smallb")) + SUI.R(1) + 2)
    end
    v:SizeToLabel()
    function v:Paint(w, h)
        local bOn = self:IsEnabled()
        local f = HoverStep(self, bOn)
        local r = SUI.R(0.6)
        local iA = bOn and 255 or 128
        if self.bPrimary then
            SUI.Accent(r, 0, 0, w, h, nil, iA)
            if f > 0 then draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.White, 20 * f)) end
            draw.SimpleText(self.sLabel, F("smallb"), w / 2, h / 2, SUI.Alpha(cDarkTxt, iA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, cBtnBg, cBtnBgH, self.cTmp), cBtnLine)
            draw.SimpleText(self.sLabel, F("smallb"), w / 2, h / 2, SUI.Alpha(C.Txt, iA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return true
    end
    return v
end

local function CloseModal(ctx)
    if IsValid(ctx.vModal) then ctx.vModal:Close() end
end

local function ShowModal(ctx, tParts, tBtns)
    -- Un seul popup à la fois : le nouveau contenu remplace l'ancien sans fondu
    local bReplace = IsValid(ctx.vModal) and not ctx.vModal.bClosing
    if IsValid(ctx.vModal) then ctx.vModal:Remove() end
    ctx.vModal = nil

    local iW = SUI.R(27)
    local iPadX, iPadY = SUI.R(1.3), SUI.R(1.2)
    local iInner = iW - iPadX * 2

    -- Mise en page des blocs (marges verticales fusionnées comme en CSS)
    local tBlocks = {}
    local y, iPrevMB = iPadY, nil
    for _, t in ipairs(tParts) do
        local blk = { sKind = t[1] }
        local iMT, iMB, iH = 0, 0, 0
        if blk.sKind == "h3" then
            blk.tLines = SUI.Wrap(Clean(t[2]), F("price"), iInner)
            blk.iLine = draw.GetFontHeight(F("price"))
            iH = #blk.tLines * blk.iLine
            iMB = SUI.R(0.4)
        elseif blk.sKind == "big" then
            blk.s = Clean(t[2])
            iH = draw.GetFontHeight(F("title"))
            iMT, iMB = SUI.R(0.25), SUI.R(0.6)
        else
            blk.tLines = WrapRuns(t[2], iInner, t[3] or C.Muted, C.Txt)
            blk.iLine = math.Round(draw.GetFontHeight(F("small")) * 1.2)
            iH = #blk.tLines * blk.iLine
            iMB = SUI.R(0.45)
        end
        if iPrevMB then y = y + math.max(iPrevMB, iMT) end
        blk.y = y
        y = y + iH
        iPrevMB = iMB
        tBlocks[#tBlocks + 1] = blk
    end
    local iBtnH = draw.GetFontHeight(F("smallb")) + SUI.R(1) + 2
    local iBtnY = y + math.max(iPrevMB or 0, SUI.R(0.9))

    -- Pas de fermeture au clic à côté (comme le #modal du HTML)
    local vCard, vOv = SUI.Modal(ctx.vWin, iW, iBtnY + iBtnH + iPadY, { bLocked = true })
    if bReplace then
        vOv:Stop()
        vOv:SetAlpha(255)
    end
    local iR = SUI.R(1.2)
    function vOv:Paint(w, h) draw.RoundedBox(iR, 0, 0, w, h, cModalDim) end
    function vOv:OnClose()
        if ctx.vModal == self then
            ctx.vModal = nil
            ctx.sPending = nil -- closeModal du JS
        end
    end
    vCard.iRadius = SUI.R(1)
    ctx.vModal = vOv

    local vBody = vCard:Add("DPanel")
    vBody:SetPos(0, 0)
    vBody:SetSize(vCard:GetWide(), iBtnY)
    vBody:SetMouseInputEnabled(false)
    function vBody:Paint()
        for _, blk in ipairs(tBlocks) do
            if blk.sKind == "h3" then
                for i, s in ipairs(blk.tLines) do
                    draw.SimpleText(s, F("price"), iPadX, blk.y + (i - 1) * blk.iLine, C.Txt)
                end
            elseif blk.sKind == "big" then
                draw.SimpleText(blk.s, F("title"), iPadX, blk.y, C.Gold)
            else
                for i, tLine in ipairs(blk.tLines) do
                    local ly = blk.y + (i - 1) * blk.iLine
                    for _, seg in ipairs(tLine) do
                        draw.SimpleText(seg.s, seg.sFont, iPadX + seg.x, ly, seg.c)
                    end
                end
            end
        end
    end

    -- Boutons alignés à droite (re-placés si un libellé change)
    local tBtnPanels = {}
    local function LayoutBtns()
        local x = vCard:GetWide() - iPadX
        for i = #tBtnPanels, 1, -1 do
            local v = tBtnPanels[i]
            v:SetPos(x - v:GetWide(), iBtnY)
            x = x - v:GetWide() - SUI.R(0.6)
        end
    end
    for i, t in ipairs(tBtns) do
        local v = ModalButton(vCard, t.sLabel, t.bPrimary)
        v.fnRelayout = LayoutBtns
        function v:DoClick() t.fn(self) end
        tBtnPanels[i] = v
    end
    LayoutBtns()
end

-- openBuy du JS : confirmation, ou "pas assez de Suncoins"
local function OpenBuy(ctx, sId)
    local DATA = ctx.DATA
    local u = FindUp(DATA, sId)
    if not u or u.owned then return end
    surface.PlaySound(tUISounds.click)

    local iHave = tonumber(DATA.coins) -- nil : boutique Suncoins absente
    local iPrice = tonumber(u.price) or 0
    local tParts = {
        { "h3", u.name },
        { "p", { { u.desc } } },
        { "big", Coins(iPrice) .. " Suncoins" },
    }

    if iHave and iHave < iPrice then
        tParts[#tParts + 1] = { "p", { { "Il vous manque " .. Coins(iPrice - iHave) .. " Suncoins", true }, { " (vous en avez " .. Coins(iHave) .. ")." } }, C.Red }
        tParts[#tParts + 1] = { "p", { { DATA.shopHelp } } }
        ShowModal(ctx, tParts, { { sLabel = "Compris", bPrimary = true, fn = function() CloseModal(ctx) end } })
        return
    end

    local tRuns = { { "En confirmant, " }, { Coins(iPrice) .. " Suncoins", true }, { " seront débités de votre compte" } }
    if iHave then
        tRuns[#tRuns + 1] = { " (solde actuel : " }
        tRuns[#tRuns + 1] = { Coins(iHave), true }
        tRuns[#tRuns + 1] = { ")" }
    end
    tRuns[#tRuns + 1] = { ". L'amélioration est définitive et conservée entre les sessions." }
    tParts[#tParts + 1] = { "p", tRuns }

    ShowModal(ctx, tParts, {
        { sLabel = "Annuler", fn = function() CloseModal(ctx) end },
        { sLabel = "Payer " .. Coins(iPrice) .. " Suncoins", bPrimary = true, fn = function(vBtn)
            -- confirmBuy du JS
            if not ctx.sPending then return end
            vBtn:SetEnabled(false)
            vBtn.sLabel = "Achat en cours..."
            vBtn:SizeToLabel()
            vBtn.fnRelayout()
            Buy(ctx.sPending)
        end },
    })
    ctx.sPending = sId
end

-- ---------------------------------------------------------------------------
-- Blocs du contenu (une carte ".sec" = titre + corps mesuré puis dessiné)
-- ---------------------------------------------------------------------------
local function Section(vParent, sTitle)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(1.1))
    v.sTitle = SUI.Upper(Clean(sTitle))
    function v:PerformLayout(w)
        local iPadX, iPadY = SUI.R(1.1), SUI.R(1)
        local iHeadH = self.GetHeadH and self:GetHeadH() or draw.GetFontHeight(F("tiny"))
        self.iHeadH = iHeadH
        local iBodyY = iPadY + iHeadH + SUI.R(0.7)
        local iBodyH = self.LayoutBody and self:LayoutBody(iPadX, iBodyY, w - iPadX * 2) or 0
        local iTall = iBodyY + iBodyH + iPadY
        if self:GetTall() ~= iTall then
            self:SetTall(iTall)
            self:InvalidateParent()
        end
    end
    function v:Paint(w, h)
        if not self.iHeadH then return end
        SUI.BoxStroke(SUI.R(0.9), 0, 0, w, h, C.CardO, C.StrokeO)
        draw.SimpleText(self.sTitle, F("tiny"), SUI.R(1.1), SUI.R(1) + self.iHeadH / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if self.PaintBody then self:PaintBody(w, h) end
    end
    return v
end

-- Pastilles appareils (orange) + ingrédients
local function ChipsBlock(vParent, d)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(1.1))
    v:SetMouseInputEnabled(false)
    local tChips = {}
    for _, s in ipairs(d.appliances or {}) do tChips[#tChips + 1] = { s = Clean(s), bKey = true } end
    for _, s in ipairs(d.ingredients or {}) do tChips[#tChips + 1] = { s = Clean(s) } end

    function v:PerformLayout(w)
        local sF = F("smallb")
        local iPadX, iGap = SUI.R(0.6), SUI.R(0.4)
        local iH = draw.GetFontHeight(sF) + SUI.R(0.6) + 2
        local x, y = 0, 0
        for _, t in ipairs(tChips) do
            local cw = SUI.TextSize(t.s, sF) + iPadX * 2 + 2
            if x > 0 and x + cw > w then x, y = 0, y + iH + iGap end
            t.x, t.y, t.w = x, y, cw
            x = x + cw + iGap
        end
        self.iChipH = iH
        local iTall = (#tChips > 0) and (y + iH) or 0
        if self:GetTall() ~= iTall then
            self:SetTall(iTall)
            self:InvalidateParent()
        end
    end
    function v:Paint()
        if not self.iChipH then return end
        local sF = F("smallb")
        local iH = self.iChipH
        for _, t in ipairs(tChips) do
            SUI.BoxStroke(SUI.R(0.5), t.x, t.y, t.w, iH, C.Card2O, C.StrokeO)
            draw.SimpleText(t.s, sF, t.x + t.w / 2, t.y + iH / 2, t.bKey and C.Acc1 or C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

-- Préparation : étapes numérotées
local function StepsBlock(vParent, d)
    local v = Section(vParent, "Préparation")
    local tSteps = {}
    for i, s in ipairs(d.steps or {}) do tSteps[i] = { sNum = tostring(i), s = Clean(s) } end

    function v:LayoutBody(x, y, w)
        local iNum = SUI.R(1.6)
        local iLine = math.Round(draw.GetFontHeight(F("body")) * 1.15)
        local yy = y
        for _, t in ipairs(tSteps) do
            t.tLines = SUI.Wrap(t.s, F("body"), w - iNum - SUI.R(0.75))
            t.x, t.y = x, yy
            yy = yy + math.max(iNum, #t.tLines * iLine) + SUI.R(0.55)
        end
        self.iNum, self.iLine = iNum, iLine
        return (#tSteps > 0) and (yy - SUI.R(0.55) - y) or 0
    end
    function v:PaintBody()
        local iNum, iLine = self.iNum, self.iLine
        local iOff = math.max(0, math.floor((iNum - iLine) / 2)) -- 1re ligne centrée sur le numéro
        for _, t in ipairs(tSteps) do
            SUI.Accent(SUI.R(0.5), t.x, t.y, iNum, iNum)
            draw.SimpleText(t.sNum, F("smallb"), t.x + iNum / 2, t.y + iNum / 2, cDarkTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local tx = t.x + iNum + SUI.R(0.75)
            for i, s in ipairs(t.tLines) do
                draw.SimpleText(s, F("body"), tx, t.y + iOff + (i - 1) * iLine, C.Txt)
            end
        end
    end
end

-- Variantes : grille 2 colonnes, hauteur de ligne = carte la plus haute
local function VariantsBlock(vParent, d)
    local sTitle = "Variantes"
    if (tonumber(d.extrasMax) or 0) ~= 0 then sTitle = sTitle .. " · jusqu'à " .. d.extrasMax .. " par commande" end
    local v = Section(vParent, sTitle)
    local tVars = {}
    for _, var in ipairs(d.variants) do
        local tSteps = {}
        for i, s in ipairs(var.steps or {}) do tSteps[i] = tostring(s) end
        tVars[#tVars + 1] = { sName = Clean(var.name), sText = Clean(table.concat(tSteps, "\n")) }
    end

    function v:LayoutBody(x, y, w)
        local iGap = SUI.R(0.6)
        local iColW = math.floor((w - iGap) / 2)
        local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
        local iNameH = draw.GetFontHeight(F("smallb"))
        local iLine = math.Round(draw.GetFontHeight(F("small")) * 1.15)
        local yRow = y
        for i = 1, #tVars, 2 do
            local iRowH = 0
            for j = i, math.min(i + 1, #tVars) do
                local t = tVars[j]
                t.tLines = SUI.Wrap(t.sText, F("small"), iColW - iPadX * 2)
                iRowH = math.max(iRowH, iPadY * 2 + iNameH + SUI.R(0.35) + #t.tLines * iLine)
            end
            for j = i, math.min(i + 1, #tVars) do
                local t = tVars[j]
                t.x, t.y, t.w, t.h = x + ((j - i) == 1 and (iColW + iGap) or 0), yRow, iColW, iRowH
            end
            yRow = yRow + iRowH + iGap
        end
        self.iNameH, self.iLine = iNameH, iLine
        return (#tVars > 0) and (yRow - iGap - y) or 0
    end
    function v:PaintBody()
        local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
        for _, t in ipairs(tVars) do
            SUI.BoxStroke(SUI.R(0.7), t.x, t.y, t.w, t.h, C.Card2O, C.StrokeO)
            draw.SimpleText(SUI.Ellipsis(t.sName, F("smallb"), t.w - iPadX * 2), F("smallb"), t.x + iPadX, t.y + iPadY, C.Acc1)
            local ly = t.y + iPadY + self.iNameH + SUI.R(0.35)
            for i, s in ipairs(t.tLines) do
                draw.SimpleText(s, F("small"), t.x + iPadX, ly + (i - 1) * self.iLine, C.Muted)
            end
        end
    end
end

-- Améliorations : solde Suncoins, grille 2 colonnes cliquable, aide
local function UpgradesBlock(vParent, ctx)
    local DATA = ctx.DATA
    local v = Section(vParent, "Améliorations (boutique)")
    local sUnlocked, sCoinsLbl = SUI.Upper("débloquée"), SUI.Upper("Suncoins")
    local sHint = "Cliquez sur une amélioration pour l'acheter avec vos Suncoins. Les achats sont définitifs et conservés d'une session à l'autre."

    -- En-tête : la pastille du solde donne la hauteur de la ligne de titre
    local function PillH() return draw.GetFontHeight(F("smallb")) + SUI.R(0.5) + 2 end
    function v:GetHeadH()
        if ctx.sCoinBal then return PillH() end
        return draw.GetFontHeight(F("tiny"))
    end

    local tCards = {}
    for _, u in ipairs(DATA.upgrades) do
        local vUp = v:Add("DButton")
        vUp:SetText("")
        vUp.u = u
        vUp.sName = Clean(u.name)
        vUp.sDesc = Clean(u.desc)
        vUp.sPrice = Coins(u.price)
        vUp.fHover = 0
        vUp.cTmpBg, vUp.cTmpLine = Color(0, 0, 0), Color(0, 0, 0)
        vUp:SetCursor(u.owned and "arrow" or "hand")

        function vUp:Paint(w, h)
            if not self.tName then return true end
            local bOwned = self.u.owned
            local f = HoverStep(self, not bOwned)
            SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, SUI.LerpColor(f, C.Card2O, cUpHover, self.cTmpBg), SUI.LerpColor(f, C.StrokeO, cUpLineH, self.cTmpLine))

            local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
            local iDot = SUI.R(0.7)
            local dx, dy = iPadX + iDot / 2, iPadY + SUI.R(0.3) + iDot / 2
            if bOwned then
                SUI.Disc(dx, dy, iDot, SUI.Alpha(C.Green, 45)) -- halo
                SUI.Disc(dx, dy, iDot / 2, C.Green)
            else
                SUI.Disc(dx, dy, iDot / 2, C.Muted2)
            end

            local tx = iPadX + iDot + SUI.R(0.7)
            local y = iPadY
            local iNameH = v.iNameH
            for _, s in ipairs(self.tName) do
                draw.SimpleText(s, F("smallb"), tx, y, C.Txt)
                y = y + iNameH
            end
            for _, s in ipairs(self.tDesc) do
                draw.SimpleText(s, F("small"), tx, y, C.Muted)
                y = y + v.iLine
            end

            -- Prix (ou coche "débloquée")
            local xR = w - iPadX
            local iPriceH = draw.GetFontHeight(F("price"))
            local cCol = bOwned and C.Green or C.Gold
            if bOwned then
                local iC = math.Round(iPriceH * 0.8)
                SUI.DrawIcon("check", xR - iC, iPadY + (iPriceH - iC) / 2, iC, cCol)
            else
                draw.SimpleText(self.sPrice, F("price"), xR, iPadY, cCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            end
            draw.SimpleText(bOwned and sUnlocked or sCoinsLbl, F("tiny"), xR, iPadY + iPriceH + SUI.R(0.15), bOwned and cCol or SUI.Alpha(cCol, 217), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            return true
        end
        function vUp:DoClick()
            if not self.u.owned then OpenBuy(ctx, self.u.id) end
        end
        tCards[#tCards + 1] = vUp
    end

    function v:LayoutBody(x, y, w)
        local iGap = SUI.R(0.6)
        local iColW = math.floor((w - iGap) / 2)
        local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
        local iDot = SUI.R(0.7)
        local iNameH = draw.GetFontHeight(F("smallb"))
        local iLine = math.Round(draw.GetFontHeight(F("small")) * 1.15)
        local iPriceH = draw.GetFontHeight(F("price")) + SUI.R(0.15) + draw.GetFontHeight(F("tiny"))
        self.iNameH, self.iLine = iNameH, iLine

        local yRow = y
        for i = 1, #tCards, 2 do
            local iRowH = 0
            for j = i, math.min(i + 1, #tCards) do
                local c = tCards[j]
                local iPW
                if c.u.owned then
                    iPW = math.max(draw.GetFontHeight(F("price")), SUI.TextSize(sUnlocked, F("tiny")))
                else
                    iPW = math.max(SUI.TextSize(c.sPrice, F("price")), SUI.TextSize(sCoinsLbl, F("tiny")))
                end
                local iTxtW = iColW - iPadX * 2 - iDot - SUI.R(0.7) * 2 - SUI.R(0.5) - iPW
                c.tName = SUI.Wrap(c.sName, F("smallb"), iTxtW)
                c.tDesc = SUI.Wrap(c.sDesc, F("small"), iTxtW)
                iRowH = math.max(iRowH, iPadY * 2 + math.max(#c.tName * iNameH + #c.tDesc * iLine, iPriceH))
            end
            for j = i, math.min(i + 1, #tCards) do
                local c = tCards[j]
                c:SetPos(x + ((j - i) == 1 and (iColW + iGap) or 0), yRow)
                c:SetSize(iColW, iRowH)
            end
            yRow = yRow + iRowH + iGap
        end
        local iGridH = (#tCards > 0) and (yRow - iGap - y) or 0

        self.tHint = SUI.Wrap(sHint, F("small"), w)
        self.iHintX, self.iHintY = x, y + iGridH + SUI.R(0.6)
        return iGridH + SUI.R(0.6) + #self.tHint * iLine
    end
    function v:PaintBody(w)
        -- Pastille "Mes Suncoins : n" à droite du titre
        local sBal = ctx.sCoinBal
        if sBal then
            local iH = PillH()
            local bw = SUI.TextSize(sBal, F("smallb")) + SUI.R(0.6) * 2 + 2
            local bx, by = w - SUI.R(1.1) - bw, SUI.R(1)
            SUI.BoxStroke(SUI.R(0.5), bx, by, bw, iH, cCoinBg, cCoinLine)
            draw.SimpleText(sBal, F("smallb"), bx + bw / 2, by + iH / 2, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        if self.tHint then
            for i, s in ipairs(self.tHint) do
                draw.SimpleText(s, F("small"), self.iHintX, self.iHintY + (i - 1) * self.iLine, C.Muted2)
            end
        end
    end

    -- Après un achat : solde et "possédée" relus, cartes re-mesurées
    function v:Refresh()
        for _, c in ipairs(tCards) do c:SetCursor(c.u.owned and "arrow" or "hand") end
        self:InvalidateLayout()
    end
    return v
end

-- Rappels : touche + explication
local function ControlsBlock(vParent, DATA)
    local v = Section(vParent, "Rappels")
    local tRows = {}
    for _, c in ipairs(DATA.controls or {}) do
        tRows[#tRows + 1] = { sKey = Clean(c[1]), sText = Clean(c[2]) }
    end

    function v:LayoutBody(x, y, w)
        local iKbdH = draw.GetFontHeight(F("smallb")) + SUI.R(0.4) + 2
        local iLine = math.Round(draw.GetFontHeight(F("small")) * 1.15)
        local yy = y
        for _, t in ipairs(tRows) do
            t.iKbdW = math.max(SUI.R(8.5), SUI.TextSize(t.sKey, F("smallb")) + SUI.R(0.5) * 2 + 2)
            t.tLines = SUI.Wrap(t.sText, F("small"), w - t.iKbdW - SUI.R(0.8))
            t.x, t.y = x, yy
            yy = yy + math.max(iKbdH, #t.tLines * iLine) + SUI.R(0.5)
        end
        self.iKbdH, self.iLine = iKbdH, iLine
        return (#tRows > 0) and (yy - SUI.R(0.5) - y) or 0
    end
    function v:PaintBody()
        local iKbdH, iLine = self.iKbdH, self.iLine
        local iOff = math.max(0, math.floor((iKbdH - iLine) / 2))
        for _, t in ipairs(tRows) do
            SUI.BoxStroke(SUI.R(0.4), t.x, t.y, t.iKbdW, iKbdH, C.Card2O, C.Stroke2O)
            draw.SimpleText(t.sKey, F("smallb"), t.x + t.iKbdW / 2, t.y + iKbdH / 2, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local tx = t.x + t.iKbdW + SUI.R(0.8)
            for i, s in ipairs(t.tLines) do
                draw.SimpleText(s, F("small"), tx, t.y + iOff + (i - 1) * iLine, C.Muted)
            end
        end
    end
end

-- Gains : 3 cartes de même hauteur
local function MoneyBlock(vParent, DATA)
    local v = Section(vParent, "Gains")
    local tMoney = istable(DATA.money) and DATA.money or {}
    local tCards = {
        { sVal = Money(tMoney.plate), sText = "par assiette servie (base)" },
        { sVal = "+" .. Money(tMoney.extra), sText = "par variante demandée" },
        { sVal = "× plat", sText = "chaque plat a son multiplicateur (raviolis, sauté... payent plus)" },
    }

    function v:LayoutBody(x, y, w)
        local iGap = SUI.R(0.6)
        local iColW = math.floor((w - iGap * 2) / 3)
        local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
        local iLine = math.Round(draw.GetFontHeight(F("small")) * 1.15)
        local iH = 0
        for i, t in ipairs(tCards) do
            t.tLines = SUI.Wrap(t.sText, F("small"), iColW - iPadX * 2)
            t.x, t.y, t.w = x + (i - 1) * (iColW + iGap), y, iColW
            iH = math.max(iH, iPadY * 2 + draw.GetFontHeight(F("price")) + #t.tLines * iLine)
        end
        self.iCardH, self.iLine = iH, iLine
        return iH
    end
    function v:PaintBody()
        local iPadX, iPadY = SUI.R(0.8), SUI.R(0.7)
        local iValH = draw.GetFontHeight(F("price"))
        for _, t in ipairs(tCards) do
            SUI.BoxStroke(SUI.R(0.7), t.x, t.y, t.w, self.iCardH, C.Card2O, C.StrokeO)
            draw.SimpleText(t.sVal, F("price"), t.x + iPadX, t.y + iPadY, C.Acc2)
            for i, s in ipairs(t.tLines) do
                draw.SimpleText(s, F("small"), t.x + iPadX, t.y + iPadY + iValH + (i - 1) * self.iLine, C.Muted)
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Livre
-- ---------------------------------------------------------------------------
function PlateUp.OpenBookLua(DATA)
    SUI = SunsetUI
    if not SUI then return end
    C = SUI.Col

    if IsValid(PlateUp.BookFrame) then PlateUp.BookFrame:Remove() end

    DATA = istable(DATA) and DATA or {}
    DATA.dishes = istable(DATA.dishes) and DATA.dishes or {}
    DATA.upgrades = istable(DATA.upgrades) and DATA.upgrades or {}
    DATA.money = istable(DATA.money) and DATA.money or {}

    -- Chaînes et couleurs des plats (une fois)
    for _, d in ipairs(DATA.dishes) do
        d.sName = Clean(d.name)
        d.sInitial = SUI.Upper(d.sName:match(utf8.charpattern) or "?")
        d.cColor = tDishColors[d.id] or SUI.HashColor(d.id)
        d.extras = istable(d.extras) and d.extras or {}
        d.variants = istable(d.variants) and d.variants or {}
    end

    -- R referme (après relâchement de la touche qui a ouvert), pas de clic à côté
    local vMenu, vWin = SUI.CreateMenu({ w = 68, h = 44, iToggleKey = KEY_R, bCloseOnDim = false })
    vMenu.bSUI = true
    PlateUp.BookFrame = vMenu

    local ctx = { vMenu = vMenu, vWin = vWin, DATA = DATA, sCurrent = DATA.today }
    vMenu.ctx = ctx

    -- R / Échap : la fenêtre d'achat se ferme d'abord (CloseRequest du HTML)
    function vMenu:CanClose()
        if self.bForceClose then return true end
        if IsValid(ctx.vModal) and not ctx.vModal.bClosing then
            CloseModal(ctx)
            return false
        end
        return true
    end
    function vMenu:OnRemoved()
        if PlateUp.BookFrame == self then PlateUp.BookFrame = nil end
    end

    local function UpdateCoins()
        ctx.sCoinBal = (DATA.coins ~= nil) and ("Mes Suncoins : " .. Coins(DATA.coins)) or nil
    end
    UpdateCoins()

    -- ----- Barre latérale -----
    local iR = SUI.R(1.2)
    local vSide = vWin:Add("DPanel")
    vSide:Dock(LEFT)
    vSide:SetWide(SUI.R(17))
    vSide:DockPadding(SUI.R(1.2), SUI.R(1.2), SUI.R(1.2), SUI.R(1.2))
    function vSide:Paint(w, h)
        draw.RoundedBoxEx(iR, 1, 1, w - 1, h - 2, C.Side, true, false, true, false)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(w - 1, 1, 1, h - 2)
    end

    local sBrandSub = SUI.Upper("Cuisine Sunset")
    local iBrandH = draw.GetFontHeight(F("brand"))
    local vBrand = vSide:Add("DPanel")
    vBrand:Dock(TOP)
    vBrand:SetTall(SUI.R(0.2) + iBrandH + SUI.R(0.2) + draw.GetFontHeight(F("tiny")) + SUI.R(0.9))
    vBrand:SetMouseInputEnabled(false)
    function vBrand:Paint()
        draw.SimpleText("Livre de recettes", F("brand"), SUI.R(0.4), SUI.R(0.2), C.Acc2)
        draw.SimpleText(sBrandSub, F("tiny"), SUI.R(0.4), SUI.R(0.2) + iBrandH + SUI.R(0.2), C.Muted)
    end

    -- Pied : "[Échap] ou [R] pour fermer" + plat du jour
    local iFootLine = math.Round(draw.GetFontHeight(F("small")) * 1.3)
    local vFoot = vSide:Add("DPanel")
    vFoot:Dock(BOTTOM)
    vFoot:SetTall(SUI.R(0.8) + iFootLine * 2)
    vFoot:SetMouseInputEnabled(false)
    local function Kbd(s, x, cy)
        local kw = SUI.TextSize(s, F("tiny")) + SUI.R(0.3) * 2
        local kh = draw.GetFontHeight(F("tiny")) + 2
        SUI.BoxStroke(SUI.R(0.3), x, cy - kh / 2, kw, kh, C.Card2O, C.Stroke2O)
        draw.SimpleText(s, F("tiny"), x + kw / 2, cy, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return kw
    end
    function vFoot:Paint()
        local y = SUI.R(0.8)
        local cy = y + iFootLine / 2
        local x = 0
        x = x + Kbd("Échap", x, cy)
        x = x + draw.SimpleText(" ou ", F("small"), x, cy, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + Kbd("R", x, cy)
        draw.SimpleText(" pour fermer", F("small"), x, cy, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Un plat différent chaque jour", F("small"), 0, cy + iFootLine, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vList = vSide:Add("SUI.Scroll")
    vList:Dock(FILL)

    -- ----- Zone principale -----
    local vMain = SUI.Container(vWin)
    vMain:Dock(FILL)

    local iTile = SUI.R(3.6)
    local vHead = vMain:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(1.2) + iTile + SUI.R(1))
    local vClose = vHead:Add("SUI.Button")
    vClose:SetStyle("icon")
    vClose:SetIcon("x")
    vClose:SetSize(SUI.R(2.4), SUI.R(2.4))
    function vClose:DoClick() PlateUp.CloseBook() end
    function vHead:PerformLayout(w)
        vClose:SetPos(w - SUI.R(1.5) - vClose:GetWide(), SUI.R(1.2) + math.floor((iTile - vClose:GetTall()) / 2))
    end
    function vHead:Paint(w, h)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w - 1, 1)
        local d = ctx.tDish
        if not d then return end
        local x, y = SUI.R(1.5), SUI.R(1.2)
        SUI.Accent(SUI.R(1), x, y, iTile, iTile)
        draw.SimpleText(d.sInitial, F("title"), x + iTile / 2, y + iTile / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local tx = x + iTile + SUI.R(1)
        local iMax = vClose:GetX() - SUI.R(1) - tx
        local cy = y + iTile / 2
        draw.SimpleText(SUI.Ellipsis(d.sName, F("title"), iMax), F("title"), tx, cy + SUI.R(0.1), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(ctx.sHeadSub or "", F("small"), iMax), F("small"), tx, cy + SUI.R(0.25), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vContent = SUI.Container(vMain)
    vContent:Dock(FILL)
    vContent:DockPadding(SUI.R(1.5), SUI.R(1.2), SUI.R(1.5), SUI.R(1.5))
    local vScroll = vContent:Add("SUI.Scroll")
    vScroll:Dock(FILL)

    -- renderDish du JS : contenu reconstruit, défilement remis en haut
    local function RenderDish()
        local d = FindDish(DATA, ctx.sCurrent) or DATA.dishes[1]
        if not d then return end
        ctx.tDish = d

        local fMult = tonumber(d.priceMult) or 1
        ctx.sHeadSub = (d.id == DATA.today and "Plat du jour · " or "") .. Money((tonumber(DATA.money.plate) or 0) * fMult) .. " par assiette"
            .. ((#d.extras > 0) and (" + " .. Money((tonumber(DATA.money.extra) or 0) * fMult) .. " par variante") or "")

        vScroll:Clear()
        ctx.vUpgrades = nil
        ChipsBlock(vScroll, d)
        StepsBlock(vScroll, d)
        if #d.variants > 0 then VariantsBlock(vScroll, d) end
        if #DATA.upgrades > 0 then ctx.vUpgrades = UpgradesBlock(vScroll, ctx) end
        ControlsBlock(vScroll, DATA)
        MoneyBlock(vScroll, DATA)
        vScroll:GetVBar():SetScroll(0)
        vScroll:InvalidateLayout()
    end

    -- Après un résultat d'achat : seul le bloc améliorations change (défilement gardé)
    function ctx.RefreshUpgrades()
        UpdateCoins()
        if IsValid(ctx.vUpgrades) then ctx.vUpgrades:Refresh() end
    end

    -- Liste des plats
    local sToday = SUI.Upper("Aujourd'hui")
    for _, d in ipairs(DATA.dishes) do
        local v = vList:Add("DButton")
        v:Dock(TOP)
        v:SetTall(SUI.R(3.15))
        v:DockMargin(0, 0, 0, SUI.R(0.3))
        v:SetText("")
        v:SetCursor("hand")
        v.fHover = 0
        v.cTmp = Color(0, 0, 0)
        function v:Paint(w, h)
            local f = HoverStep(self)
            local bActive = ctx.sCurrent == d.id
            local bToday = d.id == DATA.today
            local r = SUI.R(0.7)
            if bActive then
                SUI.BoxStroke(r, 0, 0, w, h, C.Card2O, C.Stroke2O)
            elseif f > 0 then
                draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.Card2O, 255 * f))
            end
            local cTxt = bActive and C.Txt or SUI.LerpColor(f, C.Muted, C.Txt, self.cTmp)

            -- Tuile : initiale du plat (dégradé pour le plat du jour)
            local iT = SUI.R(1.9)
            local x, y = SUI.R(0.75), (h - iT) / 2
            if bToday then
                SUI.Accent(SUI.R(0.55), x, y, iT, iT)
            else
                draw.RoundedBox(SUI.R(0.55), x, y, iT, iT, cIcoBg)
            end
            draw.SimpleText(d.sInitial, F("dish"), x + iT / 2, y + iT / 2, bToday and C.White or d.cColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local tx = x + iT + SUI.R(0.7)
            local iRight = w - SUI.R(0.75)
            if bToday then
                local sF = F("tiny")
                local tw, th = SUI.TextSize(sToday, sF)
                local bw, bh = tw + SUI.R(0.4) * 2, th + SUI.R(0.3)
                draw.RoundedBox(SUI.R(0.4), iRight - bw, (h - bh) / 2, bw, bh, C.Acc1)
                draw.SimpleText(sToday, sF, iRight - bw / 2, h / 2, cDarkTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                iRight = iRight - bw - SUI.R(0.7)
            end
            draw.SimpleText(SUI.Ellipsis(d.sName, F("dish"), iRight - tx), F("dish"), tx, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return true
        end
        function v:DoClick()
            ctx.sCurrent = d.id
            RenderDish()
            surface.PlaySound(tUISounds.click)
        end
    end

    RenderDish()
    surface.PlaySound(tUISounds.open)
end

-- Résultat d'un achat (net PlateUp_BuyResult) pour le livre Lua ouvert
function PlateUp.BookLuaBuyResult(vMenu, r)
    if not IsValid(vMenu) or not vMenu.ctx or vMenu.bClosing then return end
    SUI = SunsetUI
    if not SUI then return end
    C = SUI.Col

    local ctx = vMenu.ctx
    local DATA = ctx.DATA
    if istable(r.owned) then
        local tOwned = {}
        for _, sId in ipairs(r.owned) do tOwned[sId] = true end
        for _, u in ipairs(DATA.upgrades) do u.owned = tOwned[u.id] == true end
    end
    if r.have ~= nil then DATA.coins = r.have end

    local u = FindUp(DATA, r.id)
    local tParts = { { "h3", u and u.name or r.id } }
    local s = r.status
    if s == "ok" then
        tParts[2] = { "p", { { "Amélioration débloquée !", true } }, C.Green }
        tParts[3] = { "p", { { Coins(r.price) .. " Suncoins débités. Nouveau solde : " }, { Coins(r.have) .. " Suncoins", true }, { "." } } }
    elseif s == "poor" then
        tParts[2] = { "p", { { "Il vous manque " .. Coins((tonumber(r.price) or 0) - (tonumber(r.have) or 0)) .. " Suncoins", true }, { " (vous en avez " .. Coins(r.have) .. ")." } }, C.Red }
        tParts[3] = { "p", { { DATA.shopHelp } } }
    elseif s == "owned" then
        tParts[2] = { "p", { { "Vous possédez déjà cette amélioration." } }, C.Green }
    elseif s == "wait" then
        tParts[2] = { "p", { { "Vos améliorations sont en train de se charger. Réessayez dans quelques secondes." } } }
    elseif s == "unavailable" then
        tParts[2] = { "p", { { "La boutique Suncoins n'est pas disponible pour le moment. Aucun Suncoin n'a été débité." } }, C.Red }
    else
        tParts[2] = { "p", { { "L'achat n'a pas pu être enregistré. Aucun Suncoin n'a été débité, réessayez plus tard." } }, C.Red }
    end

    ctx.sPending = nil
    ctx.RefreshUpgrades()
    ShowModal(ctx, tParts, { { sLabel = "OK", bPrimary = true, fn = function() CloseModal(ctx) end } })
end
]=])
A("addons/sunseteasy_platup/lua/","sunseteasy_platup/cl_hud.lua",[=[
--[[
    Sunset EasyRP - PlateUp
    HUD (cuisiniers uniquement), style « Épuré » du serveur (13/12/2026) : pas de boîte,
    textes contourés, trait de couleur et touches dessinées (outils Sunset.Epure de la lib),
    rangé avec les autres affichages (E.Pile) :
      - bas centre : objet tenu, appareil visé, actions possibles (touche + action)
      - haut gauche : plat du jour + commandes prises (PlateUp.DrawOrdersPanel)
      - aide en haut à droite pendant HelpDuration s (5 min) à la prise du métier
        (revient avec !cuisine), avec le conseil « prochaine étape » déduit de l'objet tenu
      - réticule : point + anneau, anneau accentué quand l'appareil visé est utilisable
      (pas de halo : la bibliothèque halo recopie tout l'écran à chaque image -> image
      fantôme décalée et chute de FPS)
    Tout est en Lua (par-frame) selon la convention Sunset.
]]--

PlateUp = PlateUp or {}
local C = PlateUp.Config
local T = PlateUp.Colors
local Items = PlateUp.Items

local cCross = Color(255, 255, 255, 130)

-- Outils Sunset.Epure de la lib, pris à la première image (la lib peut se charger après ce fichier)
local E

-- ---------------------------------------------------------------------------
--  Cible visée (même trace que le SWEP)
-- ---------------------------------------------------------------------------
-- SUNSET PERF 29/10/2026 : PlateUp_HUD = 175 Ko/s de dechets dans la capture du 28/10, alors
-- que l'admin n'etait pas cuisinier : findTarget tourne a chaque image pour TOUT le monde
-- (plat dresse a manger vise) et recreait 2 tables de trace, 2 tables de resultat et
-- 2 Vector de boite. Memes traces, mais tables reutilisees (champ output du moteur).
local tTrLine = { mask = MASK_SOLID }
local tTrHull = { mask = MASK_SOLID, mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6) }
local tTrRes = {}
tTrLine.output = tTrRes
tTrHull.output = tTrRes

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : PlateUp_HUD encore 122 Ko/s. Le bout de la trace
-- (vStart + vise * distance) est calcule dans un Vector reutilise : meme produit puis meme addition
-- composante par composante (l'addition ne depend pas de l'ordre), et le moteur copie start / endpos.
-- 2 Vector de moins par recherche.
local vTrEnd = Vector(0, 0, 0)
local function finTrace(ply, vStart)
    vTrEnd:Set(ply:GetAimVector())
    vTrEnd:Mul(C.UseDistance)
    vTrEnd:Add(vStart)
    return vTrEnd
end

local function findTarget(ply)
    local vStart = ply:EyePos()
    local vEnd = finTrace(ply, vStart)
    tTrLine.start, tTrLine.endpos, tTrLine.filter = vStart, vEnd, ply
    tTrRes.Entity = nil -- jamais l'entite d'une trace precedente
    local tr = util.TraceLine(tTrLine)
    if IsValid(tr.Entity) and tr.Entity.PlatupKind then return tr.Entity end
    tTrHull.start, tTrHull.endpos, tTrHull.filter = vStart, vEnd, ply
    tTrRes.Entity = nil
    tr = util.TraceHull(tTrHull)
    if IsValid(tr.Entity) and tr.Entity.PlatupKind then return tr.Entity end
    return nil
end

-- SUNSET PERF 30/10/2026 : ce HUD tourne a chaque image chez TOUS les joueurs, partout sur la carte,
-- et findTarget lance 2 traces meme a l'autre bout de la ville, loin de tout objet PlateUp. Une trace
-- de C.UseDistance ne peut toucher un objet PlateUp que s'il est a moins de C.UseDistance + son rayon de
-- l'oeil.
-- SUNSET PERF 22/12/2026 : 4 fois par seconde, on mesure de combien l'oeil peut bouger avant d'avoir
-- un objet PlateUp a portee (fMarge) ; tant qu'il n'a pas bouge d'autant, findTarget n'est pas appele
-- (il ne pouvait rien trouver). Avant : 2 traces par image a moins de ~1 100 u d'une cuisine.
-- MARGE_PROCHE : un objet deplace entre deux mesures. Mesure refaite si un objet PlateUp apparait.
-- Meme cible, meme HUD.
local MARGE_PROCHE = 100
local tObjetsPlatup = setmetatable({}, { __mode = "k" })
local fMarge, fProchainTest = 0, 0
local vDernierOeil = Vector(0, 0, 0)
-- classe "platup_*" : connue des la creation (contrairement aux variables reseau) ; PlatupKind est
-- verifie au test (l'arme platup_hands n'en a pas et n'est jamais visee)
local function suivre(e)
    if string.find(e:GetClass(), "^platup_") then tObjetsPlatup[e] = true fProchainTest = 0 end
end
for _, e in ipairs(ents.GetAll()) do suivre(e) end -- lua refresh
hook.Add("OnEntityCreated", "PlateUp_HUD_Objets", suivre)
local function procheDePlatup(ply)
    local vOeil = ply:EyePos()
    local t = RealTime()
    if t >= fProchainTest then
        fProchainTest = t + 0.25
        vDernierOeil:Set(vOeil)
        fMarge = math.huge
        for e in pairs(tObjetsPlatup) do
            if IsValid(e) then
                if e.PlatupKind then
                    local d = e:WorldSpaceCenter():Distance(vOeil) - e:BoundingRadius() - C.UseDistance - MARGE_PROCHE
                    if d < fMarge then fMarge = d end
                end
            else
                tObjetsPlatup[e] = nil
            end
        end
    end
    return fMarge <= 0 or vOeil:DistToSqr(vDernierOeil) >= fMarge * fMarge
end

-- Joueur visé (donner un plat dressé)
local function findPlayerTarget(ply)
    local vStart = ply:EyePos()
    tTrLine.start, tTrLine.endpos, tTrLine.filter = vStart, finTrace(ply, vStart), ply
    tTrRes.Entity = nil
    local tr = util.TraceLine(tTrLine)
    if IsValid(tr.Entity) and tr.Entity:IsPlayer() and tr.Entity:Alive() then return tr.Entity end
    return nil
end

local tKindNames = {
    provider = "Caisse", counter = "Plan de travail", hob = "Plaque de cuisson", oven = "Four",
    sink = "Évier", platestack = "Pile d'assiettes", bin = "Poubelle", table = "Table", customer = "Client", board = "Menu du jour",
}

-- ---------------------------------------------------------------------------
--  Conseil « prochaine étape » déduit des règles de l'objet tenu (sh_items)
-- ---------------------------------------------------------------------------
local tPlaceNames = { hob = "la plaque de cuisson", oven = "le four", any = "la plaque ou le four" }
local tAddCache = {}

-- Objets sur lesquels on peut poser l'objet tenu (règles `add` des autres objets)
local function addTargets(sId)
    local t = tAddCache[sId]
    if t then return t end
    t = {}
    for id, d in pairs(Items) do
        if d.add and d.add[sId] and id ~= sId then t[#t + 1] = d.name end
    end
    table.sort(t)
    tAddCache[sId] = t
    return t
end

local function nextStep(hand)
    if not hand then
        return "Quand un « ! » apparaît au-dessus d'une table, clic gauche dessus pour prendre la commande. Les ingrédients sont dans les caisses."
    end
    local d = Items[hand.id]
    if not d then return nil end
    if hand.plated then return "Servez-le au client qui l'a commandé : clic gauche sur le client (ou sur sa table). Clic gauche sur un joueur : vous le lui donnez. Touche E maintenue : vous le mangez." end
    if d.isDirtyPlate then return "Déposez-la dans l'évier (clic gauche), puis lavez : clic droit maintenu sur l'évier." end
    if d.isPlate then return "Rangez-la sur la pile d'assiettes, ou posez-la sur un plat prêt pour le dresser." end
    if d.act then return "Posez sur un plan de travail, puis clic droit maintenu : " .. string.lower(d.act.verb or "préparer") .. "." end
    if d.cook then return "Posez sur " .. (tPlaceNames[d.cook.on] or tPlaceNames.any) .. " : la cuisson démarre toute seule. Reprenez-le avant qu'il brûle." end
    if d.portion then
        if d.portion.needsPlate then
            return "Posez sur un plan de travail, prenez une assiette, puis clic droit maintenu dessus pour servir une portion."
        end
        return "Posez sur un plan de travail, puis clic droit maintenu pour couper une part."
    end
    if d.fill then return "Remplissez d'eau : clic gauche sur l'évier." end
    if d.plate or d.plateable then return "Dressez sur une assiette : clic gauche sur la pile d'assiettes." end
    local t = addTargets(hand.id)
    if #t > 0 then
        return "À poser sur : " .. table.concat(t, ", ", 1, math.min(#t, 3)) .. (#t > 3 and "..." or "") .. " (clic gauche sur l'objet posé)."
    end
    return nil
end

-- ---------------------------------------------------------------------------
--  Aide au démarrage (haut droite)
-- ---------------------------------------------------------------------------
local fHelpUntil = 0
local tHelp = {
    { side = "left",  key = "Clic gauche", txt = "Prendre, poser, dresser, servir, prendre la commande, ramasser" },
    { side = "right", key = "Clic droit",  txt = "Maintenir : découper, pétrir, laver, servir une portion" },
    { side = nil,     key = "E",    txt = "Manger : E sur un plat dressé posé, ou maintenir avec le plat en main" },
    { side = "left",  key = "Clic gauche", txt = "Sur un joueur, plat en main : le lui donner (il le mange avec E)" },
    { side = nil,     key = "R",    txt = "Livre de recettes : le plat du jour, étape par étape" },
}
local sHelpFoot = "Le conseil en bas de l'écran indique quoi faire ensuite.  ·  !cuisine pour revoir cette aide"

net.Receive("PlateUp_Help", function()
    fHelpUntil = CurTime() + (C.HelpDuration or 60)
end)

-- SUNSET PERF 22/12/2026 : lignes gardées tant que le conseil, la largeur et la police ne changent pas
local tFoot, tHint, sHintVu, iMaxWVu, pPetitVu

local function drawHelp(sHint)
    local fLeft = fHelpUntil - CurTime()
    if fLeft <= 0 then return end
    local fA = math.Clamp(fLeft / 1.5, 0, 1) -- fondu de sortie

    local U = E.U
    local pPetit, pTitre = Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 16)
    local hTitre, hCmd, hLigne = U(22), U(24), U(18)

    local iKeyW, iTxtW = 0, 0
    for _, l in ipairs(tHelp) do
        iKeyW = math.max(iKeyW, E.LargeurTouche(l.key, 12))
        iTxtW = math.max(iTxtW, (E.Largeur(l.txt, pPetit)))
    end
    local iMaxW = iKeyW + U(8) + iTxtW
    if not tFoot or sHint ~= sHintVu or iMaxW ~= iMaxWVu or pPetit ~= pPetitVu then
        sHintVu, iMaxWVu, pPetitVu = sHint, iMaxW, pPetit
        tFoot = PlateUp.WrapText(sHelpFoot, pPetit, iMaxW)
        tHint = sHint and PlateUp.WrapText(sHint, pPetit, iMaxW) or nil
    end
    local h = hTitre + #tHelp * hCmd + U(4) + #tFoot * hLigne
    if tHint then h = h + U(6) + hLigne + #tHint * hLigne end

    -- en haut à droite, sous le logo du serveur
    local x, y = ScrW() - U(25) - iMaxW, math.max(U(90), math.floor(ScrH() * 0.095))
    E.Trait(x - U(12), y + U(2), h - U(4), T.acc1, fA)

    local tw = E.Texte("COMMENT JOUER", pPetit, x, y + hTitre / 2, T.acc1, nil, nil, fA)
    E.Texte("Mains de cuisinier", pTitre, x + tw + U(9), y + hTitre / 2, E.cTexte, nil, nil, fA)
    local ly = y + hTitre
    for _, l in ipairs(tHelp) do
        E.Touche(x, ly + hCmd / 2, l.key, 12, fA)
        E.Texte(l.txt, pPetit, x + iKeyW + U(8), ly + hCmd / 2, E.cTexte, nil, nil, fA)
        ly = ly + hCmd
    end
    ly = ly + U(4)
    for _, s in ipairs(tFoot) do
        E.Texte(s, pPetit, x, ly + hLigne / 2, E.cGris, nil, nil, fA)
        ly = ly + hLigne
    end
    -- conseil « prochaine étape » selon l'objet tenu
    if tHint then
        ly = ly + U(6)
        E.Texte("PROCHAINE ÉTAPE", pPetit, x, ly + hLigne / 2, T.acc1, nil, nil, fA)
        ly = ly + hLigne
        for _, s in ipairs(tHint) do
            E.Texte(s, pPetit, x, ly + hLigne / 2, E.cTexte, nil, nil, fA)
            ly = ly + hLigne
        end
    end
end

-- ---------------------------------------------------------------------------
--  Réticule
-- ---------------------------------------------------------------------------
local function drawCrosshair(bAny, bOk)
    local cx, cy = math.floor(ScrW() / 2), math.floor(ScrH() / 2)
    local c = bOk and T.acc1 or (bAny and T.muted or cCross)
    surface.SetDrawColor(c)
    surface.DrawRect(cx - 1, cy - 1, 3, 3)
    surface.DrawCircle(cx, cy, bAny and 9 or 6, c)
end

-- ---------------------------------------------------------------------------
--  HUD principal
-- ---------------------------------------------------------------------------
hook.Add("HUDPaint", "PlateUp_HUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if IsValid(PlateUp.BookFrame) then return end
    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local bCook = PlateUp.CanCook(ply)
    local hand = PlateUp.GetHand(ply)
    local entAim = procheDePlatup(ply) and findTarget(ply) or nil
    -- plat dressé posé sur l'appareil visé : n'importe qui peut le manger (touche E)
    local slotDish = nil
    if entAim and entAim.PlatupKind ~= "customer" and entAim.PlatupKind ~= "table" and not (entAim.GetFire and entAim:GetFire()) then
        local it = PlateUp.GetEntItem(entAim)
        if it and it.plated then slotDish = it end
    end
    -- non-cuisinier : rien du tout, sauf un plat à manger (posé devant lui, ou en main
    -- s'il l'a reçu du cuisinier) : petite carte « Touche E : manger »
    local fEatNow = ply:GetNWFloat("pu_eatprog", 0)
    if not bCook and not (hand and hand.plated) and not slotDish and fEatNow <= 0 then return end

    local wep = ply:GetActiveWeapon()
    local bHands = bCook and IsValid(wep) and wep:GetClass() == "platup_hands"
    local ent = bCook and entAim or nil
    local plyTarget = (bHands and hand and hand.plated) and findPlayerTarget(ply) or nil

    -- panneau « Comment jouer » (déclenché par le serveur à la prise du métier / !cuisine),
    -- visible même sans les mains équipées, avec le conseil « prochaine étape »
    if bCook and fHelpUntil > CurTime() then drawHelp(nextStep(hand)) end

    if not hand and not bHands and not ent and not slotDish and fEatNow <= 0 then return end

    -- lignes d'action
    local tLines = {}
    local bTargetOk = false
    if ent and C.RequireHands and not bHands then
        tLines[#tLines + 1] = { key = "Mains", label = "Équipez les mains de cuisinier pour utiliser la cuisine", ok = false }
    elseif ent then
        local use = PlateUp.ResolveUse(ply, ent, hand)
        if use and use.label and use.label ~= "" then
            tLines[#tLines + 1] = { key = "Clic gauche", side = "left", label = use.label, ok = use.ok ~= false }
            if use.ok ~= false then bTargetOk = true end
        end
        local act = PlateUp.ResolveAct(ply, ent, hand)
        if act and act.label and act.label ~= "" then
            tLines[#tLines + 1] = { key = "Clic droit", side = "right", label = act.label .. (act.ok ~= false and "  (maintenir)" or ""), ok = act.ok ~= false }
            if act.ok ~= false then bTargetOk = true end
        end
    end

    -- plat dressé en main + joueur visé : on peut le lui donner
    if IsValid(plyTarget) then
        tLines[#tLines + 1] = { key = "Clic gauche", side = "left", label = "Donner : " .. PlateUp.ItemName(hand) .. " à " .. plyTarget:Nick(), ok = true }
        bTargetOk = true
    end

    -- plat dressé en main (cuisinier ou non) : touche E maintenue pour le manger ;
    -- plat dressé posé sur l'appareil visé : touche E pour le manger (n'importe qui)
    if hand and hand.plated then
        local fEat = ply:GetNWFloat("pu_eatprog", 0)
        tLines[#tLines + 1] = { key = "E", label = "Manger le plat  (maintenir)" .. (fEat > 0 and ("  " .. math.floor(fEat * 100) .. " %") or ""), ok = true }
    elseif slotDish or fEatNow > 0 then
        tLines[#tLines + 1] = { key = "E", label = (fEatNow > 0 and ("Miam...  " .. math.floor(fEatNow * 100) .. " %") or ("Manger : " .. PlateUp.ItemName(slotDish))), ok = true }
    end

    -- bloc du bas de l'écran : objet tenu, appareil visé, puis une ligne par action
    -- (rangé au-dessus du grade et du conteneur : E.Pile, zone "bc", 5 = mains du cuisinier)
    local U = E.U
    local pTitre, pPetit, pLigne = Sunset:CreateFont("Bold", 16), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
    local sTitle = hand and ((bCook and "Mains : " or "Vous tenez : ") .. PlateUp.ItemName(hand)) or (bCook and "Mains vides" or (slotDish and ("Plat : " .. PlateUp.ItemName(slotDish)) or "Bon appétit"))
    local sEntName = entAim and (tKindNames[entAim.PlatupKind] or entAim.PrintName or "") or nil

    local iMaxW = (E.Largeur(sTitle, pTitre))
    if sEntName then iMaxW = math.max(iMaxW, (E.Largeur(sEntName, pPetit))) end
    local iKeyW = 0
    for _, l in ipairs(tLines) do iKeyW = math.max(iKeyW, E.LargeurTouche(l.key, 12)) end
    for _, l in ipairs(tLines) do iMaxW = math.max(iMaxW, iKeyW + U(8) + (E.Largeur(l.label, pLigne))) end

    local hTitre, hNom, hLigne = U(24), U(18), U(25)
    local h = hTitre + (sEntName and hNom or 0) + #tLines * hLigne
    local x = math.floor((ScrW() - iMaxW - U(12)) / 2)
    local y = E.Pile("bc", "cuisine", 5, h)

    E.Trait(x, y + U(2), h - U(4), T.acc1)
    local tx = x + U(12)
    E.Texte(sTitle, pTitre, tx, y + hTitre / 2, hand and E.cTexte or E.cGris)
    local ly = y + hTitre
    if sEntName then
        E.Texte(sEntName, pPetit, tx, ly + hNom / 2 - U(2), T.acc1)
        ly = ly + hNom
    end
    for _, l in ipairs(tLines) do
        E.Touche(tx, ly + hLigne / 2, l.key, 12, l.ok and 1 or 0.6)
        E.Texte(l.label, pLigne, tx + iKeyW + U(8), ly + hLigne / 2, l.ok and E.cTexte or E.cGris, nil, nil, l.ok and 1 or 0.8)
        ly = ly + hLigne
    end

    if bHands then
        drawCrosshair(ent ~= nil or plyTarget ~= nil, bTargetOk)

        -- plat du jour + commandes prises (coin haut GAUCHE)
        local d = PlateUp.GetDishOfDay()
        if d then PlateUp.DrawOrdersPanel(ply, d) end
    end
end)

-- ---------------------------------------------------------------------------
--  Panneau haut gauche : plat du jour et liste des commandes dont on a pris note
-- ---------------------------------------------------------------------------
local tOrdersCache, fOrdersAt = {}, 0

-- Commandes en attente, regroupées par table (numérotées par ordre de création)
local function collectOrders(ply)
    if fOrdersAt > CurTime() then return tOrdersCache end
    fOrdersAt = CurTime() + 0.5
    local tTables = {}
    for _, e in ipairs(ents.FindByClass("platup_table*")) do
        if IsValid(e) and e.PlatupKind == "table" then tTables[#tTables + 1] = e end
    end
    table.sort(tTables, function(a, b) return a:EntIndex() < b:EntIndex() end)
    local tIndex = {}
    for i, t in ipairs(tTables) do tIndex[t] = i end

    local fMaxD = (C.CookNearbyDistance or 2500) ^ 2
    local vPos = ply:GetPos()
    local tGroups = {}
    for _, c in ipairs(ents.FindByClass("platup_customer")) do
        if IsValid(c) and c:GetCState() == 3 and c:GetPos():DistToSqr(vPos) < fMaxD then
            local tbl = c:GetTableEnt()
            local iNum = IsValid(tbl) and tIndex[tbl] or 0
            local o = PlateUp.OrderFromString(c:GetOrderStr())
            if o then
                tGroups[iNum] = tGroups[iNum] or { num = iNum, orders = {}, p0 = c:GetP0(), p1 = c:GetP1() }
                table.insert(tGroups[iNum].orders, PlateUp.OrderName(o))
            end
        end
    end
    local t = {}
    for _, g in pairs(tGroups) do t[#t + 1] = g end
    table.sort(t, function(a, b) return a.num < b.num end)
    tOrdersCache = t
    return t
end

function PlateUp.DrawOrdersPanel(ply, d)
    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local U = E.U
    local tGroups = collectOrders(ply)

    local pTitre, pPetit, pVal = Sunset:CreateFont("Bold", 15), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
    local hTitre, hCmd, hLigne = U(22), U(24), U(20)

    local iLines = 0
    for _, g in ipairs(tGroups) do iLines = iLines + #g.orders end
    local h = hTitre + hCmd + hLigne + #tGroups * hLigne + iLines * hLigne

    -- rangé avec les autres affichages du haut gauche (E.Pile, 5 = récapitulatif du métier)
    local x = U(25)
    local y = E.Pile("hg", "cuisine", 5, h)
    local xT = x + E.Trait(x, y + U(2), h - U(4), T.acc1) + U(9)

    -- plat du jour, et la touche du livre de recettes
    local cy = y + hTitre / 2
    local tw = E.Texte("PLAT DU JOUR", pPetit, xT, cy, T.acc1)
    E.Texte(d.name, pTitre, xT + tw + U(9), cy, E.cTexte)
    cy = y + hTitre + hCmd / 2
    local kw = E.Touche(xT, cy, "R", 12)
    E.Texte("Livre de recettes", pPetit, xT + kw + U(8), cy, E.cGris)

    -- commandes prises, par table, avec la patience restante
    local ly = y + hTitre + hCmd
    tw = E.Texte("COMMANDES", pPetit, xT, ly + hLigne / 2, T.acc1)
    if iLines == 0 then
        E.Texte("aucune pour l'instant", pPetit, xT + tw + U(9), ly + hLigne / 2, E.cGris)
        return
    end
    ly = ly + hLigne

    for _, g in ipairs(tGroups) do
        local my = ly + hLigne / 2
        local gw = E.Texte(g.num > 0 and ("Table " .. g.num) or "Table", pPetit, xT, my, E.cGris)
        if g.p1 > g.p0 then
            local fFrac = math.Clamp((g.p1 - CurTime()) / (g.p1 - g.p0), 0, 1)
            local bh = math.max(3, U(4))
            E.Barre(xT + gw + U(10), my - bh / 2, U(60), bh, fFrac, fFrac > 0.5 and E.cVert or (fFrac > 0.25 and E.cAmbre or E.cRouge))
        end
        ly = ly + hLigne
        for _, s in ipairs(g.orders) do
            E.Texte("• " .. s, pVal, xT + U(6), ly + hLigne / 2, E.cTexte)
            ly = ly + hLigne
        end
    end
end
]=])
A("addons/sunseteasy_platup/lua/","sunseteasy_platup/cl_render.lua",[=[
--[[
    Sunset EasyRP - PlateUp
    Rendu client : polices, objets 3D (modèles clientside partagés, couleurs
    cuites ou modulées), garnitures posées sur les plats, étiquettes 3D2D,
    barres de progression, objet tenu en main (3e personne).
]]--

PlateUp = PlateUp or {}
local C = PlateUp.Config
local Items = PlateUp.Items

PlateUp.LabelDistSqr = 450 * 450

-- ---------------------------------------------------------------------------
--  Palette (style global Sunset)
-- ---------------------------------------------------------------------------
PlateUp.Colors = {
    bg      = Color(21, 26, 51, 242),
    bg2     = Color(15, 19, 38, 230),
    stroke  = Color(255, 255, 255, 20),
    txt     = Color(238, 240, 255),
    muted   = Color(154, 160, 195),
    muted2  = Color(110, 116, 148),
    acc1    = Color(255, 177, 85),
    acc2    = Color(255, 122, 72),
    acc3    = Color(255, 77, 109),
    green   = Color(46, 230, 168),
    red     = Color(255, 93, 108),
    blue    = Color(55, 138, 221),
    gold    = Color(255, 194, 75),
    white   = Color(255, 255, 255),
}
local T = PlateUp.Colors

-- ---------------------------------------------------------------------------
--  Polices (Montserrat si installée, sinon police par défaut de GMod)
-- ---------------------------------------------------------------------------
local function mkfont(sName, iSize, iWeight, sFamily)
    surface.CreateFont(sName, {
        font = sFamily or "Montserrat Medium",
        size = iSize,
        weight = iWeight or 500,
        extended = true,
        antialias = true,
    })
end
mkfont("PU_3D_S", 30, 500)
mkfont("PU_3D_M", 40, 700, "Montserrat Bold")
mkfont("PU_3D_L", 60, 800, "Montserrat Bold")
mkfont("PU_HUD_S", math.max(14, math.floor(ScreenScale(6))), 500)
mkfont("PU_HUD_M", math.max(17, math.floor(ScreenScale(7.5))), 700, "Montserrat Bold")
mkfont("PU_HUD_L", math.max(22, math.floor(ScreenScale(10))), 800, "Montserrat Bold")

-- ---------------------------------------------------------------------------
--  Modèles clientside partagés (un par chemin, repositionnés à chaque dessin)
-- ---------------------------------------------------------------------------
-- SUNSET PERF 29/10/2026 : le cache est garde dans PlateUp (survit au lua refresh) au lieu
-- d'etre vide par un hook OnReloaded : ce hook etait remplace par celui du fichier recharge,
-- qui ne voyait que sa nouvelle table vide -> les modeles de l'ancienne table restaient
-- orphelins a chaque refresh. Au premier refresh vers ce code, l'ancien hook
-- "PlateUp_ClearCS" (plus jamais remplace) supprime une derniere fois ses propres modeles.
PlateUp.tCS = PlateUp.tCS or {}
local tCS = PlateUp.tCS

-- SUNSET PERF 17/12/2026 : la premiere creation de chaque modele coute ~13 ms au jeu. En arrivant
-- devant les 8 caisses auto, une image creait 14 modeles d'un coup : 181 ms de gel (test du 17/12
-- sur le DEV). Maintenant un seul toutes les ECART_CS s : les aliments apparaissent un par un en
-- une demi-seconde (l'appelant saute la piece tant qu'elle n'est pas prete).
local ECART_CS = 0.03
local fProchainCS = 0

local function getCS(sPath)
    local e = tCS[sPath]
    if IsValid(e) then return e end
    local fNow = SysTime()
    if fNow < fProchainCS then return nil end
    e = ClientsideModel(sPath, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    e.CurScale = 1
    tCS[sPath] = e
    fProchainCS = SysTime() + ECART_CS
    return e
end

-- SUNSET PERF 29/10/2026 : capture du 28/10 (~90 joueurs) : pics de 27,5 ms (Draw de
-- platup_table2), 14,1 ms (Draw de platup_counter) et 13,4 ms (PlateUp_HeldItem) dans
-- la meme image de 93,7 ms, sans ramasse-miettes. C'est le chargement de chaque modele
-- (fichiers + materiaux) au premier dessin d'un objet, plus le file.Exists de PlateUp.Model.
-- SUNSET PERF 17/12/2026 : les 409 modeles etaient charges d'un coup pendant l'ecran de
-- chargement : 350 a 1 330 ms de jeu fige a chaque connexion (98 connexions relevees), et wOS
-- les rechargeait tous juste apres (voir fix_wos_rechargement.lua). Maintenant, un modele a
-- la fois (~1 ms) a partir de DELAI s apres l'arrivee : fini en ~20 s, sans gel visible. Si les
-- images sont lentes, on ralentit (un par LENT s) sans jamais s'arreter. Rien lors d'un lua
-- refresh (joueurs en jeu) : les modeles se chargent alors au premier dessin.
-- SUNSET PERF 17/12/2026 (soir) : util.PrecacheModel ne fait rien cote joueur (0,0 ms mesure). Ce
-- qui est utile ici est la recherche de chaque fichier (file.Exists de PlateUp.Model, ~0,8 ms).
if not IsValid(LocalPlayer()) then
    local DELAI = 15      -- s apres l'arrivee : laisse passer les chargements du debut
    local PAS = 0.05      -- s entre deux modeles, au plus vite
    local LENT = 0.5      -- s entre deux modeles quand l'image est lente
    local FACTEUR = 10    -- attente apres un modele lourd = 10 fois son temps de chargement
    local IMAGE_LENTE = 1 / 25

    local function demarrer()
        local tCles, tVu, tFait = {}, {}, {}
        for _, t in ipairs({ PlateUp.ModelInfo or {}, C.Models or {} }) do
            for sKey in pairs(t) do
                if not tVu[sKey] then
                    tVu[sKey] = true
                    tCles[#tCles + 1] = sKey
                end
            end
        end
        local i, iN, fTemps, fPire, fDernier, fProchain = 0, 0, 0, 0, 0, 0
        timer.Create("PlateUp_Precharge", PAS, 0, function()
            local now = RealTime()
            if now < fProchain or gui.IsGameUIVisible() then return end
            if RealFrameTime() > IMAGE_LENTE and now - fDernier < LENT then return end
            i = i + 1
            local sKey = tCles[i]
            if not sKey then
                timer.Remove("PlateUp_Precharge")
                print(("[PlateUp] %d modeles verifies en %d ms (en %d fois, pire %.1f ms)"):format(
                    iN, math.floor(fTemps * 1000), i - 1, fPire * 1000))
                return
            end
            local fT0 = SysTime()
            local sMdl = PlateUp.Model(sKey).mdl
            if not tFait[sMdl] then
                tFait[sMdl] = true
                iN = iN + 1
            end
            local dt = SysTime() - fT0
            fTemps = fTemps + dt
            if dt > fPire then fPire = dt end
            fDernier = now
            fProchain = now + dt * FACTEUR
        end)
    end
    hook.Add("InitPostEntity", "PlateUp_Precharge", function() timer.Simple(DELAI, demarrer) end)
end

-- Hauteur d'un modèle (unités), depuis sh_modelinfo.lua généré
function PlateUp.ModelH(sKey)
    local info = PlateUp.ModelInfo and PlateUp.ModelInfo[sKey]
    if info then return info.h end
    local m = PlateUp.Model(sKey)
    return m.top or 5
end

-- Un modèle existe-t-il vraiment (pas de repli) ?
function PlateUp.HasModel(sKey)
    return not PlateUp.Model(sKey).fallback
end

function PlateUp.DrawPart(sKey, col, vPos, aAng, fScale)
    local m = PlateUp.Model(sKey)
    local e = getCS(m.mdl)
    if not e then return end
    fScale = fScale or 1
    local s = fScale * (m.scale or 1)
    if math.abs((e.CurScale or 1) - s) > 0.001 then
        e:SetModelScale(s, 0)
        e.CurScale = s
    end
    -- SUNSET PERF 29/10/2026 : modeles compiles = zoff 0 -> vPos + Up * 0 == vPos :
    -- 3 Vector de moins par piece dessinee (des dizaines de pieces par image en cuisine)
    local fZ = (m.zoff or 0) * fScale
    e:SetPos(fZ ~= 0 and (vPos + aAng:Up() * fZ) or vPos)
    e:SetAngles(aAng)
    e:SetupBones()
    if col then
        render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
    else
        render.SetColorModulation(1, 1, 1)
    end
    e:DrawModel()
    render.SetColorModulation(1, 1, 1)
end

-- Même chose sans éclairage du moteur : la pièce "émet" (plaque rouge, lampe du four)
function PlateUp.DrawPartUnlit(sKey, col, vPos, aAng, fScale)
    render.SuppressEngineLighting(true)
    PlateUp.DrawPart(sKey, col, vPos, aAng, fScale)
    render.SuppressEngineLighting(false)
end

-- Apparence à utiliser (variante "toast" du sandwich, etc.)
local function pickVis(def, tItem)
    if def.visAlt and tItem.extras then
        for e, v in pairs(def.visAlt) do
            if PlateUp.HasExtra(tItem, e) then return v end
        end
    end
    return def.vis or {}
end

local function baseTop(vis)
    local fTop = 0
    for _, p in ipairs(vis) do
        if not p.after then fTop = math.max(fTop, (p.z or 0) + PlateUp.ModelH(p.mdl) * (p.scale or 1)) end
    end
    return fTop
end

-- Modèle de variante cuit ("pizza_raw__onion", "burger__cheese_tomato"...) s'il existe
local tVariantCache = {}
function PlateUp.VariantModel(def, tItem)
    if not tItem.extras or #tItem.extras == 0 then return nil end
    local sBase = def.variantBase or (def.vis and def.vis[1] and def.vis[1].mdl)
    if not sBase then return nil end
    local t = table.Copy(tItem.extras)
    table.sort(t)
    local sKey = sBase .. "__" .. table.concat(t, "_")
    local cached = tVariantCache[sKey]
    if cached == nil then
        cached = PlateUp.HasModel(sKey) and sKey or false
        tVariantCache[sKey] = cached
    end
    return cached or nil
end

-- Modèle "portions restantes" ("pizza_cooked_p3", "bread_p6"...) s'il existe.
-- sBase = modèle de variante ou modèle unique de l'objet.
local tPortionCache = {}
function PlateUp.PortionModel(sBase, tItem, def)
    if not sBase or not def.portion then return nil end
    local n = tItem.portions or def.portion.count
    local sKey = sBase .. "_p" .. n
    local cached = tPortionCache[sKey]
    if cached == nil then
        cached = PlateUp.HasModel(sKey) and sKey or false
        tPortionCache[sKey] = cached
    end
    return cached or nil
end

-- Modèle unique à dessiner pour cet objet (variante et/ou portions), sinon nil
-- SUNSET PERF 22/12/2026 : gardé sur l'objet (puSingle, false = aucun). Côté client, un objet
-- n'est jamais modifié : il est relu en entier quand sa chaîne réseau change.
local function singleModel(def, tItem, vis)
    local s = tItem.puSingle
    if s ~= nil then return s or nil end
    local sVar = PlateUp.VariantModel(def, tItem)
    local sBase = sVar or ((#vis == 1 and not vis[1].after) and vis[1].mdl or nil)
    local sPort = PlateUp.PortionModel(sBase, tItem, def)
    s = sPort or sVar
    tItem.puSingle = s or false
    return s
end

-- Hauteur totale d'un objet (assiette + parties + garnitures), avant échelle
function PlateUp.ItemHeight(tItem)
    local def = Items[tItem.id]
    if not def then return 5 end
    local vis = pickVis(def, tItem)
    local fBase = tItem.plated and PlateUp.ModelH("plate") or 0
    local sVar = singleModel(def, tItem, vis)
    if sVar then return fBase + PlateUp.ModelH(sVar) end
    local fTop = baseTop(vis)
    local n = tItem.extras and #tItem.extras or 0
    local fStack = 0
    if n > 0 then
        if def.extraMode == "stack" then
            for _, e in ipairs(tItem.extras) do
                local sMdl = PlateUp.ExtraModels[e]
                fStack = fStack + ((sMdl and PlateUp.HasModel(sMdl)) and PlateUp.ModelH(sMdl) or 1.8) + 0.05
            end
        else
            fTop = math.max(fTop, (def.extraZ or fTop) + 1.2)
        end
    end
    local fAfter = 0
    for _, p in ipairs(vis) do
        if p.after then fAfter = math.max(fAfter, (p.z or 0) + fStack + PlateUp.ModelH(p.mdl) * (p.scale or 1)) end
    end
    return fBase + math.max(fTop, fAfter)
end

-- Dessine un objet : assiette éventuelle, parties, garnitures, parties du dessus
function PlateUp.DrawItem(tItem, vPos, aAng, fScale)
    if not tItem then return end
    local def = Items[tItem.id]
    if not def then return end
    fScale = fScale or 1
    -- SUNSET PERF 29/10/2026 : Right/Forward seulement pour les garnitures, et vPos tel quel
    -- quand le decalage vaut 0 (vPos + up * 0 == vPos) : 2 a 5 Vector de moins par objet
    local up = aAng:Up()
    local vis = pickVis(def, tItem)

    local fBase = 0
    if tItem.plated then
        PlateUp.DrawPart("plate", nil, vPos, aAng, fScale)
        fBase = PlateUp.ModelH("plate") * fScale
    end

    -- variante cuite (garnitures modélisées) et/ou portions restantes : un seul modèle
    local sVar = singleModel(def, tItem, vis)
    if sVar then
        PlateUp.DrawPart(sVar, nil, fBase ~= 0 and (vPos + up * fBase) or vPos, aAng, fScale)
        return
    end

    for _, p in ipairs(vis) do
        if not p.after then
            local fZ = fBase + (p.z or 0) * fScale
            PlateUp.DrawPart(p.mdl, p.col, fZ ~= 0 and (vPos + up * fZ) or vPos, aAng, fScale * (p.scale or 1))
        end
    end

    local tExtras = tItem.extras or {}
    local fExtraZ = fBase + (def.extraZ or baseTop(vis)) * fScale
    local fStack = 0
    if #tExtras > 0 then
        local right, fwd = aAng:Right(), aAng:Forward()
        local bStack = def.extraMode == "stack"
        local fSpread = (def.extraSpread or 1.6) * fScale
        local iSide = 0
        for i, e in ipairs(tExtras) do
            local sMdl = PlateUp.ExtraModels[e]
            if tItem.plated and PlateUp.SideExtras and PlateUp.SideExtras[e] then
                -- accompagnement : à côté du plat (gauche puis droite), pas dessus
                iSide = iSide + 1
                local vSide = vPos + up * fBase + right * ((iSide == 1 and -1 or 1) * 4.8 * fScale)
                if sMdl and PlateUp.HasModel(sMdl) then
                    PlateUp.DrawPart(sMdl, nil, vSide, Angle(aAng.p, aAng.y + iSide * 25, aAng.r), fScale * 0.85)
                else
                    PlateUp.DrawPart("cube", PlateUp.ExtraColors[e] or T.white, vSide, aAng, fScale * 0.4)
                end
            elseif sMdl and PlateUp.HasModel(sMdl) then
                if bStack then
                    PlateUp.DrawPart(sMdl, nil, vPos + up * (fExtraZ + fStack), Angle(aAng.p, aAng.y + i * 37, aAng.r), fScale)
                    fStack = fStack + (PlateUp.ModelH(sMdl) + 0.05) * fScale
                else
                    local a = math.rad(i * 137.5)
                    local aRot = Angle(aAng.p, aAng.y + i * 53, aAng.r)
                    PlateUp.DrawPart(sMdl, nil, vPos + up * fExtraZ + right * (math.cos(a) * fSpread * 0.6) + fwd * (math.sin(a) * fSpread * 0.6), aRot, fScale)
                end
            else
                local off = (i - (#tExtras + 1) / 2) * 3.2 * fScale
                PlateUp.DrawPart("cube", PlateUp.ExtraColors[e] or T.white, vPos + up * (fExtraZ + fStack) + right * off, aAng, fScale * 0.36)
                if bStack then fStack = fStack + 1.85 * fScale end
            end
        end
    end

    for _, p in ipairs(vis) do
        if p.after then
            PlateUp.DrawPart(p.mdl, p.col, vPos + up * (fBase + (p.z or 0) * fScale + fStack), aAng, fScale * (p.scale or 1))
        end
    end
end

-- ---------------------------------------------------------------------------
--  3D2D
-- ---------------------------------------------------------------------------
function PlateUp.Billboard(vPos, fScale, fn)
    local ang = Angle(0, EyeAngles().y - 90, 90)
    cam.Start3D2D(vPos, ang, fScale)
        local bOk, sErr = pcall(fn)
    cam.End3D2D()
    if not bOk then ErrorNoHalt("[PlateUp] " .. tostring(sErr) .. "\n") end
end

local tBarColors = {
    cook = T.acc2, burn = T.red, act = T.green, wash = T.blue, done = T.green, eat = T.green,
}

-- Barre de progression arrondie. sType = cook|burn|act|wash|done|eat|patience
function PlateUp.DrawProgressBar(x, y, w, h, fFrac, sType)
    fFrac = math.Clamp(fFrac or 0, 0, 1)
    draw.RoundedBox(h / 2, x, y, w, h, Color(255, 255, 255, 22))
    if fFrac <= 0 then return end
    local col
    if sType == "patience" then
        col = fFrac > 0.5 and T.green or (fFrac > 0.25 and T.gold or T.red)
    else
        col = tBarColors[sType] or T.green
    end
    draw.RoundedBox(h / 2, x, y, math.max(h, w * fFrac), h, col)
end

-- Découpe un texte en lignes qui tiennent dans iMaxW (unités de la police)
function PlateUp.WrapText(sText, sFont, iMaxW)
    surface.SetFont(sFont)
    local tLines, sCur = {}, ""
    for word in string.gmatch(sText, "%S+") do
        local sTry = sCur == "" and word or (sCur .. " " .. word)
        if surface.GetTextSize(sTry) > iMaxW and sCur ~= "" then
            tLines[#tLines + 1] = sCur
            sCur = word
        else
            sCur = sTry
        end
    end
    if sCur ~= "" then tLines[#tLines + 1] = sCur end
    return tLines
end

local tStateText = {
    cook = "Cuisson en cours",
    burn = "Attention : ça brûle !",
    act  = "En cours...",
    wash = "Lavage...",
    done = "Prêt",
}

-- Étiquette standard au-dessus de l'objet posé sur un appareil
function PlateUp.DrawSlotLabel(ent)
    local item = ent:GetItem()
    if not item then return end
    local sType = ent:GetPType()
    local fProg = ent:GetProg()

    local vPos = ent:GetTopPos() + Vector(0, 0, PlateUp.ItemHeight(item) + (ent.LabelHeight or 14))
    local sName = PlateUp.ItemName(item)
    local bBurnt = item.id == "burnt"
    local bFire = ent:GetFire()
    local sState = bFire and ("EN FEU ! Éteignez-le : " .. ent:GetFireHits() .. " coup(s)") or (bBurnt and "À jeter" or tStateText[sType])
    local bBar = sType ~= "" and sType ~= "done" and not bBurnt and not bFire
    -- plat dressé posé : n'importe quel joueur peut le manger avec E
    local sHint = (item.plated and not bFire) and "Touche E : manger" or nil

    PlateUp.Billboard(vPos, 0.06, function()
        surface.SetFont("PU_3D_M")
        local tw, th = surface.GetTextSize(sName)
        local w = math.max(tw + 48, 180)
        local h = th + 20 + (sState and 28 or 0) + (bBar and 22 or 0) + (sHint and 28 or 0)
        draw.RoundedBox(14, -w / 2, -h, w, h, T.bg2)
        local y = -h + 10
        draw.SimpleText(sName, "PU_3D_M", 0, y, bBurnt and T.red or T.txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + th + 2
        if sState then
            local cState = (sType == "burn" or bBurnt or bFire) and T.red or (sType == "done" and T.green or T.muted)
            draw.SimpleText(sState, "PU_3D_S", 0, y, cState, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + 28
        end
        if sHint then
            draw.SimpleText(sHint, "PU_3D_S", 0, y, T.acc1, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + 28
        end
        if bBar then
            PlateUp.DrawProgressBar(-w / 2 + 20, y + 4, w - 40, 10, fProg, sType)
        end
    end)
end

-- ---------------------------------------------------------------------------
--  Objet tenu en main (3e personne ; la 1re personne est gérée par le SWEP)
-- ---------------------------------------------------------------------------
-- Position de la main droite : os ValveBiped (tous les modèles joueurs), sinon point d'attache
local function rightHandPos(ply)
    local iBone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    if iBone then
        local m = ply:GetBoneMatrix(iBone)
        if m then return m:GetTranslation() end
    end
    local iAtt = ply:LookupAttachment("anim_attachment_RH")
    if iAtt and iAtt > 0 then
        local t = ply:GetAttachment(iAtt)
        if t then return t.Pos end
    end
    return nil
end

-- SUNSET PERF 21/12/2026 : un joueur qui ne porte rien n'est revérifié que 5 fois par seconde, plus à chaque image
local tMainVide = setmetatable({}, { __mode = "k" })
hook.Add("PostPlayerDraw", "PlateUp_HeldItem", function(ply)
    local fNow = RealTime()
    if (tMainVide[ply] or 0) > fNow then return end
    if not IsValid(ply) or not ply:Alive() then return end
    local item = PlateUp.GetHand(ply)
    if not item then
        tMainVide[ply] = fNow + 0.2
        return
    end
    local vHand = rightHandPos(ply)
    if not vHand then return end

    -- l'objet est tenu à plat, un peu devant la main (posture "slam" : bras tendus devant)
    local aFlat = Angle(0, ply:GetAngles().y, 0)
    local vPos = vHand + aFlat:Forward() * 3 - aFlat:Right() * 1.5 - Vector(0, 0, 1)
    PlateUp.DrawItem(item, vPos, aFlat, 0.85)
end)

-- Style de mains "none" : pas de modèle de mains, l'objet est dessiné devant la caméra
hook.Add("PostDrawTranslucentRenderables", "PlateUp_HeldItemFP", function(bDepth, bSkybox)
    if bDepth or bSkybox then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or ply:GetNWString("pu_hand", "") == "" then return end -- mains vides : presque toujours
    if not ply:Alive() or ply:ShouldDrawLocalPlayer() then return end
    -- mains de cuisinier équipées : c'est le gant du SWEP qui porte l'objet. Sinon (style
    -- "none", ou joueur sans les mains qui tient un plat offert) on le dessine ici.
    if C.HandsStyle ~= "none" then
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and wep:GetClass() == "platup_hands" then return end
    end
    local item = PlateUp.GetHand(ply)
    if not item then return end
    local ang = ply:EyeAngles()
    local pos = ply:EyePos() + ang:Forward() * 24 + ang:Right() * 10 - ang:Up() * 10
    PlateUp.DrawItem(item, pos, Angle(0, ang.y, 0), 0.7)
end)
]=])
A("addons/sunseteasy_platup/lua/","sunseteasy_platup/sh_config.lua",[=[
--[[
    Sunset EasyRP - PlateUp
    Configuration (partagee client/serveur)
]]--

PlateUp = PlateUp or {}
PlateUp.Config = PlateUp.Config or {}
local C = PlateUp.Config

-- ---------------------------------------------------------------------------
--  General
-- ---------------------------------------------------------------------------
C.Prefix = "[PlateUp]"

-- Grades autorises a placer / sauvegarder la cuisine et a utiliser les commandes admin
C.AdminRanks = {
    ["superadmin"] = true,
    ["owner"] = true,
}

-- Métiers autorisés à cuisiner (nom du job DarkRP). Table VIDE = tout le monde.
-- Les métiers DarkRP marqués `cook = true` (TEAM_COOK du hungermod) sont acceptés aussi.
C.Jobs = { ["Cuisinier"] = true }
C.AllowCookFlag = true

-- Manger un plat dressé (touche E maintenue, cuisinier ou joueur qui l'a reçu) : l'assiette
-- devient sale et le joueur est nourri (hungermod DarkRP si présent)
C.EatDuration = 2.5       -- s
C.EatEnergy = 40          -- points de faim rendus (Energy DarkRP, sur 100)

-- Nettoyage automatique : un objet / une assiette sale qui traîne plus de StaleTime
-- secondes sur un appareil, une table ou dans l'évier est retiré (les assiettes
-- reviennent sur la pile la plus proche). 0 = désactivé.
C.StaleTime = 1800

-- Ajoute les modeles/materiaux au FastDL (resource.AddFile). Mettre false si
-- le contenu est déjà fourni par un workshop.
C.AddResources = true

-- ---------------------------------------------------------------------------
--  Argent (DarkRP)
-- ---------------------------------------------------------------------------
C.PricePerPlate = 800     -- gain de base par assiette servie
C.PricePerExtra = 150     -- bonus par variante demandée (oignon, fromage...)
-- Pas de pourboire lié à la rapidité : le gain par assiette est fixe
-- (PricePerPlate x multiplicateur du plat + PricePerExtra par variante, puis améliorations).

-- ---------------------------------------------------------------------------
--  Clients
-- ---------------------------------------------------------------------------
C.ThinkTime = 3           -- s : les clients "réfléchissent" avant d'appeler le serveur
C.ServicePatience = 180   -- s : attente maximale avant que la commande soit prise
C.FoodPatience = 240      -- s : attente maximale du plat une fois la commande prise
C.EatTime = 10            -- s : duree du repas
C.SpawnDelay = { 8, 20 }  -- s : delai aleatoire avant l'arrivee d'un nouveau groupe (table libre et propre)
C.GroupSize = { 1, 2 }    -- taille des groupes (bornee par le nombre de chaises)
C.MaxCustomers = 40       -- garde-fou : jamais plus de clients PNJ que ça sur la map
C.RequireCookNearby = true   -- pas de clients si aucun cuisinier (mains equipees) a moins de...
C.CookNearbyDistance = 2500  -- ...cette distance de la table
C.SeatHeight = 18         -- hauteur (unites) de l'assise des chaises des modeles de table
C.CustomerModels = {
    "models/player/Group01/male_01.mdl", "models/player/Group01/male_02.mdl",
    "models/player/Group01/male_03.mdl", "models/player/Group01/male_04.mdl",
    "models/player/Group01/male_05.mdl", "models/player/Group01/male_06.mdl",
    "models/player/Group01/male_07.mdl", "models/player/Group01/male_08.mdl",
    "models/player/Group01/male_09.mdl", "models/player/Group01/female_01.mdl",
    "models/player/Group01/female_02.mdl", "models/player/Group01/female_03.mdl",
    "models/player/Group01/female_04.mdl", "models/player/Group01/female_05.mdl",
    "models/player/Group01/female_06.mdl",
}

-- ---------------------------------------------------------------------------
--  Cuisine
-- ---------------------------------------------------------------------------
C.UseDistance = 110       -- distance max d'interaction (unites)
C.ActionSpeed = 1.0       -- multiplicateur global des actions (decoupe, pétrissage...)
C.CookSpeed = 1.0         -- multiplicateur global des cuissons
C.BurnEnabled = true      -- un plat oublie sur le feu finit par brûler
C.FireEnabled = true      -- ...et l'appareil prend feu : plus rien n'est utilisable dessus tant qu'il brûle
C.FireHits = 4            -- nombre de clics gauches (mains équipées) pour éteindre
C.WashTime = 2.5          -- s par assiette lavee
C.PlateStackStart = 6     -- assiettes propres au depart sur une pile
C.PlateStackMax = 12
C.PlateRegen = 0          -- s : régénération d'assiettes sur la pile (0 = désactivée). Les assiettes
                          -- sont conservées : à la mort / déconnexion, celle tenue en main revient
                          -- sur la pile (propre) ou dans l'évier (sale) le plus proche.
C.HandDropOnDeath = true  -- perd l'objet tenu a la mort
C.RequireHands = true     -- il faut avoir les mains de cuisinier équipées pour interagir (E ne sert qu'à manger)

-- Rotation du plat du jour : basée sur la date serveur (même plat pour tout le monde,
-- change à minuit, indépendant des reboots). Chaque cycle de 15 jours passe par TOUS
-- les plats une fois avant qu'un plat revienne.
-- ShuffleRotation = true : l'ordre est mélangé à chaque cycle (jamais le même plat deux
-- jours de suite) ; false : toujours l'ordre de la liste sh_recipes.lua.
-- DayOffset décale la rotation sans toucher à la liste des plats.
C.ShuffleRotation = true
C.RotationMinGap = 7      -- un plat servi dans les 7 derniers jours d'un cycle ne revient pas
                          -- dans les 7 premiers du suivant (=> au moins 8 jours entre deux passages)
C.DayOffset = 0

-- Commandes chat qui ouvrent le livre de recettes
C.ChatCommands = { "!recettes", "/recettes", "!recette", "!platup" }

-- Aide en jeu (panneau « Comment jouer » en haut à droite) : affichée HelpDuration s
-- chaque fois qu'un joueur prend le métier de cuisinier (rien n'est sauvegardé), et à
-- la demande via ces commandes chat
C.HelpCommands = { "!cuisine", "/cuisine", "!aidecuisine" }
C.HelpDuration = 300      -- 5 minutes

-- ---------------------------------------------------------------------------
--  Améliorations : achetées en SUNCOINS depuis le livre de recettes (clic sur
--  l'amélioration -> confirmation -> débit SBuy), conservées en MySQL par joueur.
--  price = prix en Suncoins (défaut UpgradePrice). Tout est vérifié côté serveur.
--  API serveur : PlateUp.GiveUpgrade(steamid64, id), PlateUp.RemoveUpgrade(...)
-- ---------------------------------------------------------------------------
C.UpgradePrice = 500
-- Explication affichée quand le joueur n'a pas assez de Suncoins
C.ShopHelp = "Les Suncoins s'achètent dans la boutique du serveur (menu F4 → Boutique) ou auprès d'autres joueurs via le Marketplace (!marche dans le chat)."
C.Upgrades = {
    ["tips_1"] = {
        name = "Pourboire +25 %",
        desc = "Chaque assiette servie rapporte 25 % de plus.",
        price = 500,
        tips = 0.25,
    },
    ["knife"] = {
        name = "Couteau affûté",
        desc = "Découpe, pétrissage et dressage 40 % plus rapides.",
        price = 500,
        actSpeed = 1.4,
    },
    ["oven"] = {
        name = "Four rapide",
        desc = "Cuissons 40 % plus rapides et vos plats ne brûlent jamais.",
        price = 500,
        cookSpeed = 1.4,
        noBurn = true,
    },
    ["dishwasher"] = {
        name = "Lave-vaisselle",
        desc = "Les assiettes sales déposées dans l'évier se lavent toutes seules et reviennent sur la pile d'assiettes.",
        price = 500,
        autoWash = true,
    },
    ["regulars"] = {
        name = "Restaurant réputé",
        desc = "Les clients dont vous prenez la commande patientent 50 % plus longtemps et reviennent deux fois plus vite.",
        price = 500,
        patience = 1.5,
        spawnSpeed = 2.0,
    },
}

-- ---------------------------------------------------------------------------
--  Modeles. Chaque cle = modele compile de l'addon + repli sur un bloc hunter
--  (origine au centre -> zoff = demi-hauteur pour poser au sol) si le fichier
--  manque. scale : echelle appliquee au repli.
-- ---------------------------------------------------------------------------
local sM = "models/sunseteasy_platup/"
local sH = "models/hunter/blocks/"
C.Models = {
    -- appareils (origine au sol, hauteur de la surface de travail dans "top")
    counter    = { mdl = sM .. "counter.mdl",    top = 36, fallback = { mdl = sH .. "cube1x1x075.mdl", zoff = 17.8, top = 35.6 } },
    hob        = { mdl = sM .. "hob.mdl",        top = 37, fallback = { mdl = sH .. "cube1x1x075.mdl", zoff = 17.8, top = 35.6 } },
    oven       = { mdl = sM .. "oven_v2.mdl",    top = 36, fallback = { mdl = sH .. "cube1x1x075.mdl", zoff = 17.8, top = 35.6 } },
    sink       = { mdl = sM .. "sink.mdl",       top = 35, fallback = { mdl = sH .. "cube1x1x075.mdl", zoff = 17.8, top = 35.6 } },
    crate      = { mdl = sM .. "crate.mdl",      top = 28, fallback = { mdl = sH .. "cube075x075x075.mdl", zoff = 17.8, top = 35.6 } },
    platestack = { mdl = sM .. "platestack.mdl", top = 26, fallback = { mdl = sH .. "cube075x075x075.mdl", zoff = 17.8, top = 35.6 } },
    bin        = { mdl = sM .. "bin.mdl",        top = 34, fallback = { mdl = sH .. "cube05x05x05.mdl", zoff = 11.9, top = 23.7 } },
    table2     = { mdl = sM .. "table2.mdl",     top = 30, fallback = { mdl = sH .. "cube1x1x05.mdl", zoff = 11.9, top = 23.7 } },
    table4     = { mdl = sM .. "table4.mdl",     top = 30, fallback = { mdl = sH .. "cube1x1x05.mdl", zoff = 11.9, top = 23.7 } },
    board      = { mdl = sM .. "board.mdl",      top = 72, fallback = { mdl = sH .. "cube05x05x05.mdl", zoff = 11.9, top = 23.7 } },

    -- Les objets (aliments, assiettes, garnitures) ne sont pas listes ici :
    -- PlateUp.Model("xxx") cherche models/sunseteasy_platup/xxx.mdl (hauteur
    -- dans sh_modelinfo.lua, genere) et retombe sur la petite boite hunter.
}

-- ---------------------------------------------------------------------------
--  Mains de cuisinier (vue première personne)
--   "gloves" : un gant blanc modélisé (main droite) avec 3 postures : vide,
--              portant un objet (paume vers le haut), en action (défaut)
--   "none"   : aucune main, l'objet tenu flotte en bas à droite
--  Réglage en direct côté client : platup_hand_offset / platup_hand_ang / platup_hand_scale
-- ---------------------------------------------------------------------------
C.HandsStyle = "gloves"

-- Positions des chaises / assiettes autour des tables (repere du modele, origine au sol).
-- yaw = orientation du client (il regarde vers le centre de la table).
C.TableSeats = {
    [2] = {
        { pos = Vector(32, 0, 0),  yaw = 180, dish = Vector(13, 0, 30) },
        { pos = Vector(-32, 0, 0), yaw = 0,   dish = Vector(-13, 0, 30) },
    },
    [4] = {
        { pos = Vector(32, 0, 0),  yaw = 180, dish = Vector(13, 0, 30) },
        { pos = Vector(-32, 0, 0), yaw = 0,   dish = Vector(-13, 0, 30) },
        { pos = Vector(0, 32, 0),  yaw = 270, dish = Vector(0, 13, 30) },
        { pos = Vector(0, -32, 0), yaw = 90,  dish = Vector(0, -13, 30) },
    },
}
]=])

