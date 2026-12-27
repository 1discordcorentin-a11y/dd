-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_c9b5a74386f2.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_sunseteasy_policesystem/lua/","mkpolices/sh_config.lua",[=[
-- Invalide l'index de packages en cache (reconstruit à la volée) si la config est (re)chargée
MKPoliceS._tPackageIndex = nil

-- Police Jobs config
MKPoliceS.Config.PoliceJobs = {
    ["*VIP* Chef de Police"] = true,
    ["Policier"] = true
}

-- Cooldown to get new ammo from ammobox
MKPoliceS.Config.AmmoCooldown = 20

-- Amount of ammo to give to the player
MKPoliceS.Config.AmmoAmount = 600

-- Weapons config
MKPoliceS.Config.WeaponsConfig = {

    {
        iUniqueId = 654811,
        sClassName = "tfa_m92beretta",
        sRankName = "Policier",
        sDescription = "Un pistolet semi-automatique fiable, utilisé pour les interventions légères et la formation des nouvelles recrues.",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 654812,
        sClassName = "tfa_ump45",
        sRankName = "Policier",
        sDescription = "Un pistolet-mitrailleur compact, idéal pour les situations rapprochées et le soutien des équipes.",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 654813,
        sClassName = "tfa_usp",
        sRankName = "CRS",
        sDescription = "Un pistolet précis et léger, adapté aux patrouilles des Compagnies Républicaines de Sécurité.",
        bBuyable = true,
        iCoinsPrice = 500,
    },
    {
        iUniqueId = 654814,
        sClassName = "tfa_mp5sd",
        sRankName = "BAC",
        sDescription = "Une version silencieuse de la célèbre MP5, idéale pour les opérations discrètes des forces de l'ordre.",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 654815,
        sClassName = "tfa_famas",
        sRankName = "CRS",
        sDescription = "Le fusil d'assaut emblématique français, utilisé pour les opérations tactiques des CRS.",
        bBuyable = true,
        iCoinsPrice = 1500,
    },
    {
        iUniqueId = 654816,
        sClassName = "tfa_deagle",
        sRankName = "RAID",
        sDescription = "Un pistolet puissant et précis, réservé aux situations où la force de frappe est essentielle.",
        bBuyable = true,
        iCoinsPrice = 600,
    },
    {
        iUniqueId = 654818,
        sClassName = "tfa_l85",
        sRankName = "RAID",
        sDescription = "Un fusil bullpup de précision, conçu pour les interventions exigeant une grande fiabilité.",
        bBuyable = true,
        iCoinsPrice = 1500,
    },
    {
        iUniqueId = 654819,
        sClassName = "tfa_m416",
        sRankName = "RAID",
        sDescription = "Un fusil d'assaut moderne et polyvalent, adapté à toutes les situations tactiques des forces RAID.",
        bBuyable = true,
        iCoinsPrice = 1500,
    },
    {
        iUniqueId = 654820,
        sClassName = "tfa_m16a4_acog",
        sRankName = "RAID",
        sDescription = "Une version équipée d'un viseur ACOG pour une précision accrue à moyenne portée.",
        bBuyable = true,
        iCoinsPrice = 1500,
    }

}

-- Clothes config
MKPoliceS.Config.ClothesConfig = {

    {
        iUniqueId = 745859,
        sModelName = "Policier # 1",
        sModelPlayer = "models/dorian_/sunset/male/pn/pn_02.mdl",
        sRankName = "Policier",
        sDescription = "Skin de Base homme pour la Police National",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 745858,
        sModelName = "Policier # 2",
        sModelPlayer = "models/dorian_/sunset/male/pn/pn_07.mdl",
        sRankName = "Policier",
        sDescription = "Skin de Base homme pour la Police National",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 745857,
        sModelName = "Policier # 3",
        sModelPlayer = "models/dorian_/sunset/female/pn/pn_f_02.mdl",
        sRankName = "Policier",
        sDescription = "Skin de Base femme pour la Police National",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 457621,
        sModelName = "Uniforme de CRS",
        sModelPlayer = "models/dorian_/sunset/male/crs/crs_02.mdl",
        sRankName = "CRS",
        sDescription = "Skin d'intervention des CRS",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 457675,
        sModelName = "Uniforme de la BAC",
        sModelPlayer = "models/player/Group01/Male_02.mdl",
        sRankName = "BAC",
        sDescription = "Skin d'intervention de la BAC",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 254675,
        sModelName = "[NOUVEAU] BAC avec ceinturon Police 1",
        sModelPlayer = "models/dorian_/player/bac/male_07.mdl",
        sRankName = "BAC",
        sDescription = "Skin d'intervention de la BAC",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 465675,
        sModelName = "[NOUVEAU] BAC avec ceinturon Police 2",
        sModelPlayer = "models/dorian_/player/bac/male_02.mdl",
        sRankName = "BAC",
        sDescription = "Skin d'intervention de la BAC",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 457622,
        sModelName = "Uniforme du RAID",
        sModelPlayer = "models/dorian_/sunset/male/raid/raid_02.mdl",
        sRankName = "RAID",
        sDescription = "Skin d'intervention musclé du RAID",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 457154,
        sModelName = "[NOUVEAU] Uniforme du BRI",
        sModelPlayer = "models/dorian_/sunset/male/bri/bri_02.mdl",
        sRankName = "BRI",
        sDescription = "Skin d'intervention Contre terrorisme et autre du BRI",
        bBuyable = true,
        iCoinsPrice = 1000,
    }

}

-- Equips config
MKPoliceS.Config.EquipsConfig = {

    {

        iUniqueId = 572415,
        sEntityName = "Tazer",
        sEntityModel = "models/realistic_police/taser/w_taser.mdl", -- modèle du SWEP weapon_rpt_stungun
        sRankName = "Policier",
        sDescription = "Un outil essentiel pour immobiliser les suspects de manière non létale. Utilisé par les forces de l'ordre pour éviter l'escalade de la violence.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            if pPlayer:HasWeapon("weapon_rpt_stungun") or MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_stungun"] then 
                return DarkRP.notify(pPlayer, 1, 5, "Vous avez déjà un taser sur vous.")
            end

            pPlayer:Give("weapon_rpt_stungun")
            MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_stungun"] = true

            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris un taser.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return pPlayer:HasWeapon("weapon_rpt_stungun")

        end

    },
    {

        iUniqueId = 245415,
        sEntityName = "Radio",
        sEntityModel = "models/realistic_police/radio/w_radio.mdl",
        sRankName = "Policier",
        sDescription = "Super important pour communiquer entre collègues.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            if pPlayer:HasWeapon("weapon_rdo_radio") or MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rdo_radio"] then 
                return DarkRP.notify(pPlayer, 1, 5, "Vous avez déjà une radio sur vous.")
            end

            pPlayer:Give("weapon_rdo_radio")
            MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rdo_radio"] = true

            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris une radio.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return pPlayer:HasWeapon("weapon_rdo_radio")

        end

    },
    {

        iUniqueId = 572815,
        sEntityName = "Menotte",
        sEntityModel = "models/realistic_police/handcuffs/w_handcuffs.mdl", -- modèle du SWEP weapon_rpt_handcuff (gms_police)
        sRankName = "Policier",
        sDescription = "Parfait pour menotter et arreter des suspects.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            if pPlayer:HasWeapon("weapon_rpt_handcuff") or MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_handcuff"] then 
                return DarkRP.notify(pPlayer, 1, 5, "Vous avez déjà des menottes sur vous.")
            end

            pPlayer:Give("weapon_rpt_handcuff")
            MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_handcuff"] = true

            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris une paire de menotte.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return pPlayer:HasWeapon("weapon_rpt_handcuff")

        end

    },
    {

        iUniqueId = 523815,
        sEntityName = "Carnet d'amendes",
        sEntityModel = "models/realistic_police/finebook/w_notebook.mdl",
        sRankName = "Policier",
        sDescription = "Indispensable pour votre travail de policier.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            if pPlayer:HasWeapon("weapon_rpt_finebook") or MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_finebook"] then 
                return DarkRP.notify(pPlayer, 1, 5, "Vous avez déjà un carnet d'amendes sur vous.")
            end

            pPlayer:Give("weapon_rpt_finebook")
            MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["weapon_rpt_finebook"] = true

            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris un carnet d'amendes.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return pPlayer:HasWeapon("weapon_rpt_finebook")

        end

    },
    {

        iUniqueId = 572416,
        sEntityName = "Spray au poivre",
        sEntityModel = "models/weapons/custom/pepperspray.mdl", -- modèle du SWEP dps_weapon (opti_sunset_pepperspray)
        sRankName = "Policier",
        sDescription = "Une arme défensive efficace conçue pour neutraliser temporairement un adversaire. Idéal pour contrôler les foules ou les suspects agressifs.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            if pPlayer:HasWeapon("dps_weapon") or MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["dps_weapon"] then 
                return DarkRP.notify(pPlayer, 1, 5, "Vous avez déjà un spray au poivre sur vous.")
            end

            pPlayer:Give("dps_weapon")
            MKPoliceS.tPlayersWeapons[pPlayer:SteamID64()]["dps_weapon"] = true

            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris un spray au poivre.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return pPlayer:HasWeapon("dps_weapon")

        end

    },
    {

        iUniqueId = 457215,
        sEntityName = "Kevlar 100",
        bRepetable = true, -- pas de blocage « déjà pris » (mkpolices_armory_unified_fix)
        sEntityModel = "models/combine_vests/bluevest.mdl",
        sRankName = "Policier",
        sDescription = "Un gilet pare-balles standard offrant une protection complète contre les menaces courantes. Essentiel pour les interventions sécurisées.",
        bBuyable = false,
        iCoinsPrice = 0,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            -- On peut revenir en prendre autant de fois qu'on veut : ça remet le kevlar au max.
            if pPlayer:Armor() >= 100 then
                return DarkRP.notify(pPlayer, 1, 5, "Votre kevlar est déjà complet.")
            end

            pPlayer:SetArmor(100)
            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris un kevlar 100.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return (pPlayer:Armor() >= 100)

        end

    },
    {

        iUniqueId = 455216,
        sEntityName = "Kevlar 150",
        bRepetable = true, -- pas de blocage « déjà pris » (mkpolices_armory_unified_fix)
        sEntityModel = "models/combine_vests/bluevest.mdl",
        sRankName = "RAID",
        sDescription = "Un gilet pare-balles renforcé offrant une protection accrue contre les menaces balistiques avancées. Idéal pour les interventions à haut risque.",
        bBuyable = true,
        iCoinsPrice = 2500,
        fcTakeAction = function(pPlayer)

            if not IsValid(pPlayer) then return end

            -- On peut revenir en prendre autant de fois qu'on veut : ça remet le kevlar au max.
            if pPlayer:Armor() >= 150 then
                return DarkRP.notify(pPlayer, 1, 5, "Votre kevlar est déjà complet.")
            end

            pPlayer:SetArmor(150)
            DarkRP.notify(pPlayer, 0, 5, "Vous avez pris un kevlar 150.")

        end,
        fcCheckAction = function(pPlayer)

            if not IsValid(pPlayer) then return end
            return (pPlayer:Armor() >= 150)

        end

    }

}

-- Vehicles config
-- Véhicules du garage de police.
--   Gratuits au grade : bBuyable = false + iGradeMin (grade du métier Policier,
--   voir opti_gms_police_rank) et sGradeName (nom affiché dans le menu).
--   Le Chef de Police a accès à tous ces véhicules, quel que soit son grade.
--   Premium : bBuyable = true + iCoinsPrice (SunCoins, achat définitif).
--   iUniqueId ne doit JAMAIS changer : c'est lui qui retient les achats.
MKPoliceS.Config.VehiclesConfig = {

    -- Gratuits, débloqués par le grade
    {
        iUniqueId = 987860,
        sClassName = "mkproddannio_megane4pn",
        sRankName = "Policier",
        sDescription = "[Véhicule standard] Berline compacte de la Police Nationale, idéale pour les patrouilles en ville et les contrôles routiers.",
        iGradeMin = 2,
        sGradeName = "Gardien de la Paix",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 987861,
        sClassName = "mkproddannio_expertpn",
        sRankName = "Policier",
        sDescription = "[Fourgon de police] Fourgon spacieux pour intervenir en équipe et transporter les personnes interpellées.",
        iGradeMin = 7,
        sGradeName = "Lieutenant Stagiaire",
        bBuyable = false,
        iCoinsPrice = 0,
    },
    {
        iUniqueId = 987862,
        sClassName = "mkproddannio_5008pn",
        sRankName = "Policier",
        sDescription = "[Véhicule de commandement] SUV des officiers supérieurs, confortable et rapide pour diriger les opérations sur le terrain.",
        iGradeMin = 10,
        sGradeName = "Commandant",
        bBuyable = false,
        iCoinsPrice = 0,
    },

    -- Premium (SunCoins)
    {
        iUniqueId = 987863,
        sClassName = "mkproddannio_yamahapn",
        sRankName = "Policier",
        sDescription = "[Moto] Moto de police agile, parfaite pour se faufiler dans la circulation et rattraper les fuyards.",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 987855,
        sClassName = "crsk_skoda_rapid_2014_police_nationale",
        sRankName = "CRS",
        sDescription = "[Véhicule d'intervention] Une berline rapide et fiable, utilisée par les CRS pour des interventions efficaces et des patrouilles sur de longues distances.",
        bBuyable = true,
        iCoinsPrice = 1000,
    },
    {
        iUniqueId = 987864,
        sClassName = "mkproddannio_cliobana",
        sRankName = "BAC",
        sDescription = "[Véhicule banalisé] Citadine discrète pour les filatures en ville : personne ne vous voit venir.",
        bBuyable = true,
        iCoinsPrice = 1500,
    },
    {
        iUniqueId = 925855,
        sClassName = "metrohd_merc_cla45",
        sRankName = "BAC",
        sDescription = "[Véhicule banalisé] Berline puissante, la CLA 45 AMG en version banalisée vous fera réussir à coup sûr vos courses-poursuites !",
        bBuyable = true,
        iCoinsPrice = 2000,
    },
    {
        iUniqueId = 987865,
        sClassName = "mkproddannio_passatbana",
        sRankName = "BAC",
        sDescription = "[Véhicule banalisé] Break banalisé, rapide et passe-partout, pour les surveillances et les interpellations surprises.",
        bBuyable = true,
        iCoinsPrice = 2000,
    },
    {
        iUniqueId = 987866,
        sClassName = "mkproddannio_touranraid",
        sRankName = "RAID",
        sDescription = "[Véhicule d'intervention] Monospace du RAID pour déployer une équipe d'intervention au plus vite.",
        bBuyable = true,
        iCoinsPrice = 2500,
    },
    {
        iUniqueId = 987867,
        sClassName = "mkproddannio_macanpn",
        sRankName = "Policier",
        sDescription = "[Véhicule d'intervention] SUV sportif sérigraphié, puissant et à l'aise sur tous les terrains.",
        bBuyable = true,
        iCoinsPrice = 3000,
    },
    {
        iUniqueId = 987868,
        sClassName = "mkproddannio_911gt3pn",
        sRankName = "Policier",
        sDescription = "[Véhicule de poursuite] Porsche 911 GT3 sérigraphiée : aucune course-poursuite ne lui résiste.",
        bBuyable = true,
        iCoinsPrice = 3000,
    },

}

-- Positions where the vehicle can be spawned
MKPoliceS.Config.VehiclesSpawn = {

    {
        vecPos = Vector(-7922.376465, -5504.708496, 64.031250),
        angPos = Angle(0, 180, 0)
    },
    {
        vecPos = Vector(-8083.313477, -5504.708496, 64.031250),
        angPos = Angle(0, 180, 0)
    },
    {
        vecPos = Vector(-8083.313477, -5504.708496, 64.031250),
        angPos = Angle(0, 180, 0)
    },
    {
        vecPos = Vector(-8246.435547, -5505.702148, 64.031250),
        angPos = Angle(0, 180, 0)
    },
    {
        vecPos = Vector(-8402.246094, -5523.322754, 64.031250),
        angPos = Angle(0, 180, 0)
    },
    {
        vecPos = Vector(-8506.176758, -6081.973633, 64.031250),
        angPos = Angle(0, -90, 0)
    },
    {
        vecPos = Vector(-8508.081055, -6241.965332, 64.031250),
        angPos = Angle(0, -90, 0)
    },

}]=])
A("addons/opti_sunseteasy_policesystem/lua/","mkpolices/sh_constants.lua",[=[
MKPoliceS.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKPoliceS.Constants["cColors"] = {

	["white"] = color_white,

	["black_bg1"] = Color(20, 20, 20),
	["black_bg2"] = Color(40, 40, 40),
	["black_bg3"] = Color(50, 50, 50),

	["gray_bg1"] = Color(187, 185, 185),

	["red_bg1"] = Color(192, 57, 43),
	["red_bg2"] = Color(128, 23, 11),

	["blue_bg1"] = Color(21, 152, 240),
	["blue_bg2"] = Color(13, 102, 180),

	["green_bg1"] = Color(46, 179, 25),
	["green_bg2"] = Color(30, 110, 18),
	["green_bg3"] = Color(25, 105, 13),

	["yellow_bg1"] = Color(202, 163, 8),
	["yellow_bg2"] = Color(158, 128, 8),

    ["armory_blue"] = Color(0, 63, 255),
    ["armory_green"] = Color(19, 246, 0)

}

-- Query allowed types
MKPoliceS.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/opti_sunseteasy_policesystem/lua/","mkpolices/shared/sh_functions.lua",[=[
-- Get a const from the table MKPoliceS.Constants
function MKPoliceS:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKPoliceS.Constants[sCategoryName] then
        return false, error("MKPoliceS.Constants[sCategory] is not a valid category")
    end

    return MKPoliceS.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKPoliceS.Utils
function MKPoliceS:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKPoliceS:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKPoliceS.Constants
function MKPoliceS:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKPoliceS.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKPoliceS.Constants
function MKPoliceS:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKPoliceS.Constants["cColors"][sColorName]

end

-- Get the infos of a weapon
function MKPoliceS:GetWeaponInfos(sWeaponClass)

    if not isstring(sWeaponClass) then
        return false, error("sWeaponClass is not valid string")
    end

    local tWeaponsList = weapons.GetList()

    for i, t in ipairs(tWeaponsList) do

        if t.ClassName == sWeaponClass then
            return t
        end

    end

    local tWeaponInfos = weapons.Get(sWeaponClass)
    if istable(tWeaponInfos) then
        return tWeaponInfos
    end

    return false

end

-- Get the infos of a vehicle
function MKPoliceS:GetVehicleInfos(sVehicleClass)

    if not isstring(sVehicleClass) then
        return false, error("sVehicleClass is not valid string")
    end

    -- SUNSET PERF 22/12/2026 : list.Get copie toute la liste des vehicules a chaque appel (11 fois par
    -- ouverture du garage). Table d'origine : lecture seule, ne jamais l'ecrire.
    local tInfos = list.GetForEdit("Vehicles")[sVehicleClass]
    if tInfos then return tInfos end

    return false

end


-- Find the nearest NPC Medic
function MKPoliceS:FindNearestEntity(pPlayer, sEntityClass)

    if not sEntityClass then return end

    local iDistance = 300 ^ 2
    local eFindedNPC = nil

    for i, eEntity in ipairs(ents.FindByClass(sEntityClass)) do

        if not IsValid(eEntity) then continue end
        local iDist = pPlayer:GetPos():DistToSqr(eEntity:GetPos())

        if iDist < iDistance then
            iDistance = iDist
            eFindedNPC = eEntity
        end

    end

    return eFindedNPC

end

-- Find a package by his unique id (uses a cached index built once for O(1) lookups)
-- Grade requis pour un véhicule de service gratuit (champ iGradeMin de la config,
-- grade du métier Policier dans opti_gms_police_rank). Le Chef de Police a accès
-- à tous ces véhicules, quel que soit son grade de chef (autre table de grades).
function MKPoliceS:HasVehicleGrade(pPlayer, tVehicle)

    local iMin = istable(tVehicle) and tonumber(tVehicle.iGradeMin) or nil
    if not iMin or iMin <= 1 then return true end
    if not IsValid(pPlayer) then return false end
    if TEAM_CHIEF and pPlayer:Team() == TEAM_CHIEF then return true end

    local iRank = isfunction(pPlayer.GetJobRank) and tonumber(pPlayer:GetJobRank()) or 1
    return (iRank or 1) >= iMin

end

function MKPoliceS:GetPackageByID(iUniqueId)

    if not isnumber(iUniqueId) then
        return false, error("iUniqueId is not valid number")
    end

    if not MKPoliceS._tPackageIndex then

        local tIndex = {}
        local tConfigs = {
            MKPoliceS.Config.WeaponsConfig,
            MKPoliceS.Config.ClothesConfig,
            MKPoliceS.Config.EquipsConfig,
            MKPoliceS.Config.VehiclesConfig
        }

        for _, tConfig in ipairs(tConfigs) do
            for _, t in ipairs(tConfig) do
                if t.iUniqueId then
                    -- on garde la première occurrence (même ordre de priorité que l'ancien scan)
                    tIndex[t.iUniqueId] = tIndex[t.iUniqueId] or t
                end
            end
        end

        MKPoliceS._tPackageIndex = tIndex

    end

    return MKPoliceS._tPackageIndex[iUniqueId] or false

end

-- Check if the player have a package
function MKPoliceS:HavePackageClient(iUniqueId, tPlayerData)

    if not isnumber(iUniqueId) then
        return false, error("iUniqueId is not valid number")
    end

    if not istable(tPlayerData) then
        return false, error("tPlayerData is not valid table")
    end

    for i, t in ipairs(tPlayerData) do

        if t.iUniqueId == iUniqueId then
            return true
        end

    end

    return false

end

-- Check all the config pos and return one with no vehicle in the area
function MKPoliceS:GetRandomSpawnPos()

    local tSpawnPos = MKPoliceS.Config.VehiclesSpawn
    local tVehicles = MKPoliceS.Config.VehiclesConfig

    for i, t in pairs(tSpawnPos) do

        local bIsFree = true
        for _, e in ipairs(ents.FindInSphere(t.vecPos, 200)) do

            if e:IsVehicle() then
                bIsFree = false
                break
            end

        end

        if bIsFree then
            return t
        end

    end

    return false

end]=])
A("addons/opti_sunseteasy_quesjob/lua/","mkquesjobs/client/cl_functions.lua",[=[
MKQuesJobs.ScrW = MKQuesJobs.ScrW or ScrW()
MKQuesJobs.ScrH = MKQuesJobs.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKQuesJobs.ScrW end
RY = RY or function(y) return y / 1080 * MKQuesJobs.ScrH end

function MKQuesJobs:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKQuesJobs:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKQuesJobs:Font:3D2D:%s:%i" or "MKQuesJobs:Font:%s:%i")):format(sFont, iSize)

    if not MKQuesJobs.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKQuesJobs.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKQuesJobs:Font3D2D(sFont, iSize)
    return MKQuesJobs:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function MKQuesJobs:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local iTextSize = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if iTextSize then
			
			iCurrentLine = iCurrentLine + 1
			
			tLines[iCurrentLine] = tLines[iCurrentLine] or ""
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s

		else
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s
		end

	end

	local sShouldDraw = ""
	for i, s in ipairs(tLines) do
		sShouldDraw = sShouldDraw .. (i > 1 and "\n" or "") .. s
	end

	return sShouldDraw

end]=])
A("addons/opti_sunseteasy_quesjob/lua/","mkquesjobs/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKQuesJobs:OnScreenSizeChanged", function()

    MKQuesJobs.ScrW = ScrW()
    MKQuesJobs.ScrH = ScrH()

    MKQuesJobs.tRegistedFonts = {}

end)]=])
A("addons/opti_sunseteasy_quesjob/lua/","mkquesjobs/client/cl_interfaces.lua",[=[
-- Open the main menu
function MKQuesJobs:OpenMainMenu(sTestName, iStageQuestion, bNoAnim)

    if not isstring(sTestName) then return end
    if IsValid(self.vMainMenu) then self.vMainMenu:Remove() end

    iStageQuestion = iStageQuestion or 1
    bNoAnim = bNoAnim or false

    local tConfigTest = MKQuesJobs.Config.JobsQuiz[sTestName]
    local tQuesConfig = tConfigTest.tQuesConfig
    local tCurrentQues = tQuesConfig[iStageQuestion]
    local tQuesAnswers = tCurrentQues.tAnswers

    -- iSelectCount = nombre de réponses sélectionnables (envoyé par le serveur, ne
    -- révèle pas lesquelles sont correctes). Remplace l'ancien comptage des "true".
    local iTotalAnswers = tCurrentQues.iSelectCount or 1

    -- OPTIMISATION (O4) : polices et couleurs résolues UNE seule fois ici, puis
    -- réutilisées dans les Paint. Avant, MKQuesJobs:Font(...) était appelé à chaque
    -- frame (allocation de string via :format, voire Sunset:CreateFont à chaque frame).
    local fBold22 = MKQuesJobs:Font("Bold", 22)
    local fMedium22 = MKQuesJobs:Font("Medium", 22)

    local cWhite = color_white
    local cBg2 = MKQuesJobs:GetColor("blue_bg2")
    local cBg3 = MKQuesJobs:GetColor("blue_bg3")
    local cGreen2 = MKQuesJobs:GetColor("green_bg2")
    local cGreen4 = MKQuesJobs:GetColor("green_bg4")

    local sDescription = MKQuesJobs:AutoWrapText(("n°%i - %s"):format(iStageQuestion, tCurrentQues.sQuesTitle), RX(420), fBold22, 5)
    surface.SetFont(fBold22)
    local _, iTextHeight = surface.GetTextSize(sDescription)

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(600), RY(460 + (iTextHeight - RY(45))))
    vFrame:Center()
    vFrame:SetTitle("Test de connaissance")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vMainMenu = vFrame

    local vQuesPanel = vgui.Create("DPanel", vFrame)
    vQuesPanel:Dock(TOP)
    vQuesPanel:DockMargin(RX(15), RY(15), RX(15), 0)
    vQuesPanel:SetTall(iTextHeight + RY(35))
    function vQuesPanel:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, cBg2)
        draw.DrawText(sDescription, fBold22, RX(15), RY(15), cWhite, 0, 1)

    end

    local vScrollPanel = vgui.Create("DScrollPanel", vFrame)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(15), RY(15), RX(15), RY(15))
    vScrollPanel:GetVBar():SetWide(0)

    local tSelectedAnswers = {}
    for iAnswerCount, sAnswerText in ipairs(tQuesAnswers) do

        local sQuesText = MKQuesJobs:AutoWrapText(("#%i - %s"):format(iAnswerCount, sAnswerText), RX(450), fMedium22, 5)

        surface.SetFont(fMedium22)
        local _, iQuesHeight = surface.GetTextSize(sQuesText)

        local vAnswerButton = vgui.Create("DButton", vScrollPanel)
        vAnswerButton:Dock(TOP)
        vAnswerButton:DockMargin(0, 0, 0, RY(8))
        vAnswerButton:SetTall(RY(25) + iQuesHeight)
        vAnswerButton:SetText("")
        vAnswerButton.iCountAnswer = iAnswerCount
        function vAnswerButton:Paint(w, h)

            local bIsSelected = (tSelectedAnswers[sAnswerText] or false)

            draw.RoundedBox(4, 0, 0, w, h, (bIsSelected and cBg3 or cBg2))
            draw.DrawText(sQuesText, ((self:IsHovered() or bIsSelected) and fBold22 or fMedium22), RX(15), RY(12), cWhite, 0, 1)

        end
        function vAnswerButton:DoClick()

            if tSelectedAnswers[sAnswerText] then
                tSelectedAnswers[sAnswerText] = nil
            else
                if table.Count(tSelectedAnswers) >= iTotalAnswers then return end
                tSelectedAnswers[sAnswerText] = true
            end

        end

    end

    local vConfirmButton = vgui.Create("DButton", vFrame)
    vConfirmButton:Dock(BOTTOM)
    vConfirmButton:DockMargin(RX(15), 0, RX(15), RY(15))
    vConfirmButton:SetTall(RY(40))
    vConfirmButton:SetText("")
    function vConfirmButton:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, (self:IsHovered() and cGreen4 or cGreen2))
        draw.SimpleText((#tQuesConfig == iStageQuestion and "Valider la réponse et finir le test" or ("Question suivante (%i/%i)"):format(iStageQuestion, #tQuesConfig)), fBold22, w/2, h/2, cWhite, 1, 1)

    end
    function vConfirmButton:DoClick()

        if table.Count(tSelectedAnswers) == 0 then
            return notification.AddLegacy("Vous devez sélectionner au moins une réponse.", 1, 5)
        end

        net.Start("MKQuesJobs:ActionsMenu")
            net.WriteUInt((#tQuesConfig == iStageQuestion and 2 or 1), 8)
            net.WriteString(sTestName)
            net.WriteUInt(iStageQuestion, 8)
            net.WriteUInt(table.Count(tSelectedAnswers), 8)
            for sAnswerText, bResult in pairs(tSelectedAnswers) do
                net.WriteString(sAnswerText)
            end

        net.SendToServer()

    end

end
]=])
A("addons/opti_sunseteasy_quesjob/lua/","mkquesjobs/client/cl_network.lua",[=[
-- When a player want to pass a test
net.Receive("MKQuesJobs:ActionsMenu", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then
        
        local sTestName = net.ReadString()
        MKQuesJobs:OpenMainMenu(sTestName, 1, false)

    elseif iAction == 2 then

        local sTestName = net.ReadString()
        local iStageQuestion = net.ReadUInt(8) 

        MKQuesJobs:OpenMainMenu(sTestName, (iStageQuestion or 1), true)

    elseif iAction == 3 then
        
        if IsValid(MKQuesJobs.vMainMenu) then
            MKQuesJobs.vMainMenu:CustomRemove()
        end

    end

end)]=])
A("addons/opti_sunseteasy_quesjob/lua/","mkquesjobs/sh_config.lua",[=[
-- Time to wait before the player can retake the test (quiz) after FAILING it
MKQuesJobs.Config.RetakeTestTime = 30 * 60 -- 30 minutes

-- Note : une fois le test RÉUSSI, l'accès au métier est définitif (pas de durée de
-- validité). Le joueur n'a donc jamais besoin de repasser un test déjà validé.

-- Jobs who need to be taken a test (detect by category)
MKQuesJobs.Config.JobsNeedTest = {
    ["Policier"] = "police_quiz"
}

-- Questions for the quiz (test)
-- SECURITE : ce fichier est envoyé aux clients (AddCSLuaFile). Il ne contient donc
-- QUE le texte des questions/réponses, jamais quelle réponse est correcte.
-- Les bonnes réponses sont définies côté serveur uniquement dans server/sv_answers.lua.
-- "iSelectCount" = nombre de réponses à sélectionner (info d'UI, ne révèle pas lesquelles).
MKQuesJobs.Config.JobsQuiz = {

    ["police_quiz"] = {
        tQuesConfig = { -- List of questions available for the quiz

            {
                sQuesTitle = "Une personne est armée d'une AK47 mais ne représente aucun danger que faites vous dans cette situation ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je lui tire dessus, car il représente une menace",
                    "Je lui demande de ranger son arme calmement",
                    "Je l'écrase avec mon véhicule",
                    "J'essaie de le neutraliser sans aucune sommation",
                },
            },
            {
                sQuesTitle = "Que faites-vous si vous assistez à un comportement suspect dans un lieu public ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je l'ignore, cela ne me concerne pas",
                    "Je l'observe discrètement et informe mes collègues",
                    "Je l'interpelle immédiatement sans précaution",
                    "Je quitte la zone pour éviter tout problème",
                },
            },
            {
                sQuesTitle = "Vous recevez un appel signalant un véhicule volé, que faites-vous ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je me rends sur place et demande des informations aux témoins",
                    "Je m'approche du véhicule sans appeler de renforts",
                    "Je ne fais rien, car ce n'est pas urgent",
                    "Je bloque toutes les routes sans enquête préalable",
                },
            },
            {
                sQuesTitle = "Vous êtes témoin d'une altercation entre deux personnes en pleine rue, comment réagissez-vous ?",
                iSelectCount = 1,
                tAnswers = {
                    "J'interviens calmement pour séparer les individus",
                    "Je les laisse se battre, ce n'est pas mon problème",
                    "Je demande à des passants de gérer la situation",
                    "Je sors mon arme pour les intimider",
                },
            },
            {
                sQuesTitle = "Vous êtes les premiers arrivé sur les lieux d'un braquage de banque que faites vous dans cette situation ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je vais directement négocier avec les preneurs d'otages",
                    "Je fais le périmètre de sécurité et j'appelle mes collègues",
                    "J'interviens directement pour neutraliser les individus",
                    "Je fais comme si je n'avais rien vu",
                },
            },
            {
                sQuesTitle = "Quel type d'arme avez-vous le droit d'utiliser en tant que policier ?",
                iSelectCount = 1,
                tAnswers = {
                    "Toutes les armes",
                    "Seules les armes mises à ma disposition",
                    "Mes armes personnelles",
                    "Les armes du vendeur d'arme",
                },
            },
            {
                sQuesTitle = "Vous entendez des bruits suspects dans un appartement comment réagissez vous ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je fais un mandat",
                    "Je rentre avec mes collègues",
                    "Je toque à la porte et demande si tout va bien",
                    "Je place un périmètre de sécurité",
                },
            },
            {
                sQuesTitle = "Un suspect vous propose de l'argent pour éviter une sanction comment réagissez vous ?",
                iSelectCount = 1,
                tAnswers = {
                    "J'accepte immédiatement",
                    "C'est totalement interdit, je refuse",
                    "Je prends l'argent et lui met une sanction",
                    "Je le tue",
                },
            },
            {
                sQuesTitle = "Dans quel cas pouvez-vous utiliser votre radio vocale ?",
                iSelectCount = 1,
                tAnswers = {
                    "Pour raconter ma vie",
                    "Pour chanter",
                    "Pour peter",
                    "Pour des informations importantes",
                },
            },
            {
                sQuesTitle = "Vous êtes face à deux individus armés possédant un otage que faites vous ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je dialogue, j'appelle les collègues et je sécurise le périmètre",
                    "Je les laisse partir",
                    "Je tire sur les individus dès que j'en ai l'occasion",
                    "Je ne sais pas",
                },
            },

        },
        iPourcentToPass = 70 -- Pourcent to pass the test (like for 70%, 14/20)
    }

}
]=])
A("addons/opti_sunseteasy_quesjob/lua/","mkquesjobs/sh_constants.lua",[=[
MKQuesJobs.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKQuesJobs.Constants["cColors"] = {

	["white"] = color_white,

	["blue_bg1"] = Color(27, 28, 37),
    ["blue_bg2"] = Color(19, 21, 29),
    ["blue_bg3"] = Color(11, 12, 19),
    ["blue_bg4"] = Color(23, 25, 44),

	["green_bg1"] = Color(46, 204, 113),
    ["green_bg2"] = Color(39, 174, 96),
    ["green_bg3"] = Color(76, 209, 55),
    ["green_bg4"] = Color(42, 189, 105),

}

-- Query allowed types
MKQuesJobs.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/opti_sunseteasy_quesjob/lua/","mkquesjobs/shared/sh_functions.lua",[=[
-- Get a const from the table MKQuesJobs.Constants
function MKQuesJobs:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKQuesJobs.Constants[sCategoryName] then
        return false, error("MKQuesJobs.Constants[sCategory] is not a valid category")
    end

    return MKQuesJobs.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKQuesJobs.Utils
function MKQuesJobs:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKQuesJobs:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKQuesJobs.Constants
function MKQuesJobs:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKQuesJobs.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKQuesJobs.Constants
function MKQuesJobs:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKQuesJobs.Constants["cColors"][sColorName]

end

-- Find a job by his test name
function MKQuesJobs:FindTestByJobname(sJobName)

    if not isstring(sJobName) then
        return false, error("sJobName is not valid string")
    end

    -- OPTIMISATION (O3) : la table est déjà indexée par nom de job, accès direct O(1)
    -- au lieu de parcourir toute la table à chaque appel.
    return MKQuesJobs.Config.JobsNeedTest[sJobName] or false

end

-- Find a job ID by his name
function MKQuesJobs:FindJobIdByName(sJobName)

    if not isstring(sJobName) then
        return false, error("sJobName is not valid string")
    end

    for iJobId, tJobData in pairs(RPExtraTeams) do
        if tJobData.name == sJobName then return iJobId end
    end

    return false

end]=])
A("addons/opti_sunseteasy_salaryranks/lua/","jfsr/sh_config.lua",[=[
-- Enable/Disable the addon
JFSR.Config.EnableAddon = true

-- Ranks who can have a multiplicate salary
JFSR.Config.SalaryRanks = {
    ["superadmin"] = 2, -- ex: 4 x salary = x
    ["viplegendary"] = 4,
    ["vipdiamond"] = 2,
    ["vipor"] = 1.5
}

-- Notifications salary per rank
JFSR.Config.SalaryNotifyRanks = {
    ["superadmin"] = "Au vu de votre grade, votre salaire a été multiplié par 2",
    ["viplegendary"] = "Au vu de votre grade, votre salaire a été multiplié par 4",
	["vipdiamond"] = "Étant donné que vous êtes VIP, votre salaire a été multiplié par 2",
    ["vipor"] = "Étant donné que vous êtes VIP, votre salaire a été multiplié par 1.5"
}]=])
A("addons/opti_wks_adv2/lua/","advdupe2/cl_file.lua",[=[
local function AdvDupe2_ReceiveFile(len, ply)
	local AutoSave = net.ReadUInt(8) == 1

	net.ReadStream(nil, function(data)
		AdvDupe2.RemoveProgressBar()
		if(!data)then
			AdvDupe2.Notify("File was not saved!",NOTIFY_ERROR,5)
			return
		end
		local path
		if AutoSave then
			if(LocalPlayer():GetInfo("advdupe2_auto_save_overwrite")~="0")then
				path = AdvDupe2.GetFilename(AdvDupe2.AutoSavePath, true)
			else
				path = AdvDupe2.GetFilename(AdvDupe2.AutoSavePath)
			end
		else
			path = AdvDupe2.GetFilename(AdvDupe2.SavePath)
		end

		local dupefile = file.Open(path, "wb", "DATA")
		if(!dupefile)then
			AdvDupe2.Notify("File was not saved!",NOTIFY_ERROR,5)
			return
		end
		dupefile:Write(data)
		dupefile:Close()
		
		local errored = false
		if(LocalPlayer():GetInfo("advdupe2_debug_openfile")=="1")then
			if(not file.Exists(path, "DATA"))then AdvDupe2.Notify("File does not exist", NOTIFY_ERROR) return end
			
			local readFile = file.Open(path, "rb", "DATA")
			if not readFile then AdvDupe2.Notify("File could not be read", NOTIFY_ERROR) return end
			local readData = readFile:Read(readFile:Size())
			readFile:Close()
			local success,dupe,info,moreinfo = AdvDupe2.Decode(readData)
			if(success)then
				AdvDupe2.Notify("DEBUG CHECK: File successfully opens. No EOF errors.")
			else
				AdvDupe2.Notify("DEBUG CHECK: " .. dupe, NOTIFY_ERROR)
				errored = true
			end
		end
		
		local filename = string.StripExtension(string.GetFileFromFilename( path ))
		if(AutoSave)then
			if(IsValid(AdvDupe2.FileBrowser.AutoSaveNode))then
				local add = true
				for i=1, #AdvDupe2.FileBrowser.AutoSaveNode.Files do
					if(filename==AdvDupe2.FileBrowser.AutoSaveNode.Files[i].Label:GetText())then
						add=false
						break
					end
				end
				if(add)then
					AdvDupe2.FileBrowser.AutoSaveNode:AddFile(filename)
					AdvDupe2.FileBrowser.Browser.pnlCanvas:Sort(AdvDupe2.FileBrowser.AutoSaveNode)
				end
			end
		else
			AdvDupe2.FileBrowser.Browser.pnlCanvas.ActionNode:AddFile(filename)
			AdvDupe2.FileBrowser.Browser.pnlCanvas:Sort(AdvDupe2.FileBrowser.Browser.pnlCanvas.ActionNode)
		end
		if(!errored)then
			AdvDupe2.Notify("File successfully saved!",NOTIFY_GENERIC, 5)
		end
	end)
end
net.Receive("AdvDupe2_ReceiveFile", AdvDupe2_ReceiveFile)

local uploading = nil
function AdvDupe2.UploadFile(ReadPath, ReadArea)
	if uploading then AdvDupe2.Notify("Already opening file, please wait.", NOTIFY_ERROR) return end
	if(ReadArea==0)then
		ReadPath = AdvDupe2.DataFolder.."/"..ReadPath..".txt"
	elseif(ReadArea==1)then
		ReadPath = AdvDupe2.DataFolder.."/-Public-/"..ReadPath..".txt"
	else
		ReadPath = "adv_duplicator/"..ReadPath..".txt"
	end
	
	if(not file.Exists(ReadPath, "DATA"))then AdvDupe2.Notify("File does not exist", NOTIFY_ERROR) return end
	
	local read = file.Read(ReadPath)
	if not read then AdvDupe2.Notify("File could not be read", NOTIFY_ERROR) return end
	local name = string.Explode("/", ReadPath)
	name = name[#name]
	name = string.sub(name, 1, #name-4)
	
	local success, dupe, info, moreinfo = AdvDupe2.Decode(read)
	if(success)then
		net.Start("AdvDupe2_ReceiveFile")
		net.WriteString(name)
		uploading = net.WriteStream(read, function()
			uploading = nil
			AdvDupe2.File = nil
			AdvDupe2.RemoveProgressBar()
		end)
		net.SendToServer()
		
		AdvDupe2.LoadGhosts(dupe, info, moreinfo, name)
	else
		AdvDupe2.Notify("File could not be decoded. ("..dupe..") Upload Canceled.", NOTIFY_ERROR)
	end
end
]=])
A("addons/opti_wks_adv2/lua/","advdupe2/cl_ghost.lua",[=[
function AdvDupe2.LoadGhosts(dupe, info, moreinfo, name, preview)
	AdvDupe2.RemoveGhosts()
	AdvDupe2.Ghosting = true
	AdvDupe2.GhostToSpawn = {}
	local count = 0
	local time, desc, date, creator

	if(info.ad1) then
		local z = dupe.HeadEnt.Z
		local Pos, Ang

		time    = moreinfo.Time    or ""
		desc    = info.Description or ""
		date    = info.Date        or ""
		creator = info.Creator     or ""

		AdvDupe2.HeadEnt = dupe.HeadEnt.Index
		AdvDupe2.HeadPos = dupe.HeadEnt.Pos
		AdvDupe2.HeadZPos = z
		AdvDupe2.HeadPos.Z = AdvDupe2.HeadPos.Z + z

		for k, v in pairs(dupe.Entities) do
			if(v.SavedParentIdx) then
				if(not v.BuildDupeInfo) then v.BuildDupeInfo = {} end
				v.BuildDupeInfo.DupeParentID = v.SavedParentIdx
				Pos = v.LocalPos
				Ang = v.LocalAngle
			else
				Pos, Ang = nil, nil
			end

			for i, p in pairs(v.PhysicsObjects) do
				p.Pos        = Pos or p.LocalPos
				p.Pos.Z      = p.Pos.Z - z
				p.Angle      = Ang or p.LocalAngle
				p.LocalPos   = nil
				p.LocalAngle = nil
			end

			v.LocalPos = nil
			v.LocalAngle = nil
			AdvDupe2.GhostToSpawn[count] =
			{
				Model          = v.Model,
				PhysicsObjects = v.PhysicsObjects
			}

			if(AdvDupe2.HeadEnt == k) then
				AdvDupe2.HeadEnt = count
			end

			count = count + 1
		end

		AdvDupe2.HeadOffset = AdvDupe2.GhostToSpawn[AdvDupe2.HeadEnt].PhysicsObjects[0].Pos
		AdvDupe2.HeadAngle  = AdvDupe2.GhostToSpawn[AdvDupe2.HeadEnt].PhysicsObjects[0].Angle
	else
		time    = info.time        or ""
		desc    = dupe.Description or ""
		date    = info.date        or ""
		creator = info.name        or ""

		AdvDupe2.HeadEnt    = dupe.HeadEnt.Index
		AdvDupe2.HeadZPos   = dupe.HeadEnt.Z
		AdvDupe2.HeadPos    = dupe.HeadEnt.Pos
		AdvDupe2.HeadOffset = dupe.Entities[AdvDupe2.HeadEnt].PhysicsObjects[0].Pos
		AdvDupe2.HeadAngle  = dupe.Entities[AdvDupe2.HeadEnt].PhysicsObjects[0].Angle

		for k, v in pairs(dupe.Entities) do
			AdvDupe2.GhostToSpawn[count] =
			{
				Model          = v.Model,
				PhysicsObjects = v.PhysicsObjects
			}

			if(AdvDupe2.HeadEnt == k) then
				AdvDupe2.HeadEnt = count
			end

			count = count + 1
		end
	end

	if(not preview) then
		AdvDupe2.Info.File:SetText("File: "..name)
		AdvDupe2.Info.Creator:SetText("Creator: "..creator)
		AdvDupe2.Info.Date:SetText("Date: "..date)
		AdvDupe2.Info.Time:SetText("Time: "..time)
		AdvDupe2.Info.Size:SetText("Size: "..string.NiceSize(tonumber(info.size) or 0))
		AdvDupe2.Info.Desc:SetText("Desc: "..(desc or ""))
		AdvDupe2.Info.Entities:SetText("Entities: "..table.Count(dupe.Entities))
		AdvDupe2.Info.Constraints:SetText("Constraints: "..table.Count(dupe.Constraints))
	end

	AdvDupe2.StartGhosting()
	AdvDupe2.Preview = preview
end

-- SUNSET PERF 22/12/2026 : origine du dernier placement (nil = tout reste a placer)
local Goriginpos, Goriginang

function AdvDupe2.RemoveGhosts()
	Goriginpos, Goriginang = nil, nil

	if(AdvDupe2.Ghosting) then
		hook.Remove("Tick", "AdvDupe2_SpawnGhosts")
		AdvDupe2.Ghosting = false

		if(not AdvDupe2.BusyBar) then
			AdvDupe2.RemoveProgressBar()
		end
	end

	if(AdvDupe2.GhostEntities) then
		for k, v in pairs(AdvDupe2.GhostEntities) do
			if(IsValid(v))then
				v:Remove()
			end
		end
	end

	if(IsValid(AdvDupe2.HeadGhost))then
		AdvDupe2.HeadGhost:Remove()
	end

	AdvDupe2.CurrentGhost  = 1
	AdvDupe2.HeadGhost     = nil
	AdvDupe2.GhostEntities = nil
	AdvDupe2.Preview       = false
end

--Creates a ghost from the given entity's table
local function MakeGhostsFromTable(EntTable)

	if(not EntTable) then return end
	if(not EntTable.Model or EntTable.Model:sub(-4,-1) ~= ".mdl") then
		EntTable.Model = "models/error.mdl"
	end

	local GhostEntity = ClientsideModel(EntTable.Model, RENDERGROUP_TRANSLUCENT)

	-- If there are too many entities we might not spawn..
	if not IsValid(GhostEntity) then
		AdvDupe2.RemoveGhosts()
		AdvDupe2.Notify("Too many entities to spawn ghosts!", NOTIFY_ERROR)
		return
	end

	GhostEntity:SetRenderMode( RENDERMODE_TRANSALPHA )	--Was broken, making ghosts invisible
	GhostEntity:SetColor( Color(255, 255, 255, 150) )
	GhostEntity.Phys = EntTable.PhysicsObjects[0]

	if util.IsValidRagdoll(EntTable.Model) then
		local ref, parents, angs = {}, {}, {}

		GhostEntity:SetupBones()
		for k, v in pairs(EntTable.PhysicsObjects) do
			local bone = GhostEntity:TranslatePhysBoneToBone(k)
			local bonp = GhostEntity:GetBoneParent(bone)
			if bonp == -1 then
				ref[bone] = GhostEntity:GetBoneMatrix(bone):GetInverseTR()
			else
				bonp = GhostEntity:TranslatePhysBoneToBone(GhostEntity:TranslateBoneToPhysBone(bonp))
				parents[bone] = bonp
				ref[bone] = GhostEntity:GetBoneMatrix(bone):GetInverseTR() * GhostEntity:GetBoneMatrix(bonp)
			end

			local m = Matrix() m:SetAngles(v.Angle)
			angs[bone] = m
		end

		for bone, ang in pairs( angs ) do
			if parents[bone] and angs[parents[bone]] then
				local localrotation = angs[parents[bone]]:GetInverseTR() * ang
				local m = ref[bone] * localrotation
				GhostEntity:ManipulateBoneAngles(bone, m:GetAngles())
			else
				local pos = GhostEntity:GetBonePosition(bone)
				GhostEntity:ManipulateBonePosition(bone, -pos)
				GhostEntity:ManipulateBoneAngles(bone, ref[bone]:GetAngles())
			end
		end
	end

	return GhostEntity
end

local function SpawnGhosts()

	if AdvDupe2.CurrentGhost == AdvDupe2.HeadEnt then AdvDupe2.CurrentGhost = AdvDupe2.CurrentGhost + 1 end

	local g = AdvDupe2.GhostToSpawn[AdvDupe2.CurrentGhost]
	if g and AdvDupe2.CurrentGhost / AdvDupe2.TotalGhosts * 100 <= GetConVar("advdupe2_limit_ghost"):GetFloat() then
		AdvDupe2.GhostEntities[AdvDupe2.CurrentGhost] = MakeGhostsFromTable(g)
		if(not AdvDupe2.BusyBar) then
			AdvDupe2.ProgressBar.Percent = AdvDupe2.CurrentGhost / AdvDupe2.TotalGhosts * 100
		end

		local index = AdvDupe2.CurrentGhost
		AdvDupe2.CurrentGhost = AdvDupe2.CurrentGhost + 1

		-- Seul le nouveau fantome est place (avant : tous les fantomes, a chaque nouveau)
		if Goriginpos then
			AdvDupe2.UpdateGhosts()
			local ghost = Goriginpos and AdvDupe2.GhostEntities and AdvDupe2.GhostEntities[index]
			if IsValid(ghost) then
				local pos, ang = LocalToWorld(ghost.Phys.Pos, ghost.Phys.Angle, Goriginpos, Goriginang)
				ghost:SetPos(pos)
				ghost:SetAngles(ang)
			end
		else
			AdvDupe2.UpdateGhosts(true)
		end
	else
		AdvDupe2.Ghosting = false
		hook.Remove("Tick", "AdvDupe2_SpawnGhosts")

		if(not AdvDupe2.BusyBar) then
			AdvDupe2.RemoveProgressBar()
		end
	end
end

net.Receive("AdvDupe2_SendGhosts", 	function(len, ply, len2)
	AdvDupe2.RemoveGhosts()
	AdvDupe2.GhostToSpawn = {}
	AdvDupe2.HeadEnt  = net.ReadInt(16)
	AdvDupe2.HeadZPos = net.ReadFloat()
	AdvDupe2.HeadPos  = net.ReadVector()

	local cache = {}
	for i = 1, net.ReadInt(16) do
		cache[i] = net.ReadString()
	end

	for i = 1, net.ReadInt(16) do
		AdvDupe2.GhostToSpawn[i] =
		{
			Model = cache[net.ReadInt(16)],
			PhysicsObjects = {}
		}

		for k = 0, net.ReadInt(8) do
			AdvDupe2.GhostToSpawn[i].PhysicsObjects[k] =
			{
				Angle = net.ReadAngle(),
				Pos   = net.ReadVector()
			}
		end
	end

	AdvDupe2.CurrentGhost  = 1
	AdvDupe2.GhostEntities = {}
	AdvDupe2.HeadGhost     = MakeGhostsFromTable(AdvDupe2.GhostToSpawn[AdvDupe2.HeadEnt])
	AdvDupe2.HeadOffset    = AdvDupe2.GhostToSpawn[AdvDupe2.HeadEnt].PhysicsObjects[0].Pos
	AdvDupe2.HeadAngle     = AdvDupe2.GhostToSpawn[AdvDupe2.HeadEnt].PhysicsObjects[0].Angle
	AdvDupe2.GhostEntities[AdvDupe2.HeadEnt] = AdvDupe2.HeadGhost
	AdvDupe2.TotalGhosts   = #AdvDupe2.GhostToSpawn

	if(AdvDupe2.TotalGhosts > 1) then
		AdvDupe2.Ghosting = true

		if(not AdvDupe2.BusyBar) then
			AdvDupe2.InitProgressBar("Ghosting: ")
			AdvDupe2.BusyBar = false
		end

		hook.Add("Tick", "AdvDupe2_SpawnGhosts", SpawnGhosts)
	else
		AdvDupe2.Ghosting = false
	end
end)

net.Receive("AdvDupe2_AddGhost", function(len, ply, len2)
	local ghost = {Model = net.ReadString(), PhysicsObjects = {}}
	for k = 0, net.ReadInt(8) do
		ghost.PhysicsObjects[k] = {Angle = net.ReadAngle(), Pos = net.ReadVector()}
	end

	AdvDupe2.GhostEntities[AdvDupe2.CurrentGhost] = MakeGhostsFromTable(ghost)
	AdvDupe2.CurrentGhost = AdvDupe2.CurrentGhost + 1
end)

function AdvDupe2.StartGhosting()
	AdvDupe2.RemoveGhosts()
	if(not AdvDupe2.GhostToSpawn) then return end
	AdvDupe2.CurrentGhost  = 1
	AdvDupe2.GhostEntities = {}
	AdvDupe2.Ghosting      = true
	AdvDupe2.HeadGhost     = MakeGhostsFromTable(AdvDupe2.GhostToSpawn[AdvDupe2.HeadEnt])
	AdvDupe2.GhostEntities[AdvDupe2.HeadEnt] = AdvDupe2.HeadGhost
	AdvDupe2.TotalGhosts   = #AdvDupe2.GhostToSpawn

	if AdvDupe2.TotalGhosts > 1 then
		if not AdvDupe2.BusyBar then
			AdvDupe2.InitProgressBar("Ghosting: ")
			AdvDupe2.BusyBar = false
		end
		hook.Add("Tick", "AdvDupe2_SpawnGhosts", SpawnGhosts)
	else
		AdvDupe2.Ghosting = false
	end
end
net.Receive("AdvDupe2_StartGhosting", function()
	AdvDupe2.StartGhosting()
end)

net.Receive("AdvDupe2_RemoveGhosts", AdvDupe2.RemoveGhosts)

--Update the ghost's postion and angles based on where the player is looking and the offsets
local Lheadpos, Lheadang = Vector(), Angle()
function AdvDupe2.UpdateGhosts(force)
	if not IsValid(AdvDupe2.HeadGhost) then
		AdvDupe2.RemoveGhosts()
		AdvDupe2.Notify("Invalid ghost parent!", NOTIFY_ERROR)
		return
	end

	local trace = LocalPlayer():GetEyeTrace()
	if (not trace.Hit) then return end

	local originpos, originang, headpos, headang
	local worigin = GetConVar("advdupe2_offset_world"):GetBool()
	if(GetConVar("advdupe2_original_origin"):GetBool())then
		originang  = Angle()
		originpos  = Vector(AdvDupe2.HeadPos)
		headpos = AdvDupe2.HeadPos + AdvDupe2.HeadOffset
		headang = AdvDupe2.HeadAngle
	else
		local hangle = worigin and Angle(0,0,0) or AdvDupe2.HeadAngle
		local pz = math.Clamp(AdvDupe2.HeadZPos + GetConVar("advdupe2_offset_z"):GetFloat() or 0, -16000, 16000)
		local ap = math.Clamp(GetConVar("advdupe2_offset_pitch"):GetFloat() or 0, -180, 180)
		local ay = math.Clamp(GetConVar("advdupe2_offset_yaw"  ):GetFloat() or 0, -180, 180)
		local ar = math.Clamp(GetConVar("advdupe2_offset_roll" ):GetFloat() or 0, -180, 180)
		originang = Angle(ap, ay, ar)
		originpos = Vector(trace.HitPos); originpos.z = originpos.z + pz
		headpos, headang = LocalToWorld(AdvDupe2.HeadOffset, hangle, originpos, originang)
	end

	if math.abs(Lheadpos.x - headpos.x) > 0.01 or
	   math.abs(Lheadpos.y - headpos.y) > 0.01 or
	   math.abs(Lheadpos.z - headpos.z) > 0.01 or
	   math.abs(Lheadang.p - headang.p) > 0.01 or
	   math.abs(Lheadang.y - headang.y) > 0.01 or
	   math.abs(Lheadang.r - headang.r) > 0.01 or force then

		Lheadpos = headpos
		Lheadang = headang
		Goriginpos, Goriginang = originpos, originang

		AdvDupe2.HeadGhost:SetPos(headpos)
		AdvDupe2.HeadGhost:SetAngles(headang)

		for k, ghost in ipairs(AdvDupe2.GhostEntities) do
			local phys = ghost.Phys
			local pos, ang = LocalToWorld(phys.Pos, phys.Angle, originpos, originang)
			ghost:SetPos(pos)
			ghost:SetAngles(ang)
		end

	end
end
]=])
A("addons/opti_wks_adv2/lua/","advdupe2/file_browser.lua",[=[
--[[
	Title: Adv. Dupe 2 File Browser

	Desc: Displays and interfaces with duplication files.

	Author: TB

	Version: 1.0
]]

local History = {}
local Narrow = {}

local switch = true
local count = 0

local function AddHistory(txt)
	txt = string.lower(txt)
	local char1 = txt[1]
	local char2
	for i = 1, #History do
		char2 = History[i][1]
		if (char1 == char2) then
			if (History[i] == txt) then
				return
			end
		elseif (char1 < char2) then
			break
		end
	end

	table.insert(History, txt)
	table.sort(History, function(a, b) return a < b end)
end

local function NarrowHistory(txt, last)
	txt = string.lower(txt)
	local temp = {}
	if (last <= #txt and last ~= 0 and #txt ~= 1) then
		for i = 1, #Narrow do
			if (Narrow[i][last + 1] == txt[last + 1]) then
				table.insert(temp, Narrow[i])
			elseif (Narrow[i][last + 1] ~= '') then
				break
			end
		end
	else
		local char1 = txt[1]
		local char2
		for i = 1, #History do
			char2 = History[i][1]
			if (char1 == char2) then
				if (#txt > 1) then
					for k = 2, #txt do
						if (txt[k] ~= History[i][k]) then
							break
						end
						if (k == #txt) then
							table.insert(temp, History[i])
						end
					end
				else
					table.insert(temp, History[i])
				end
			elseif (char1 < char2) then
				break
			end
		end
	end

	Narrow = temp
end

local function tableSortNodes(tbl)
    for k, v in ipairs(tbl) do tbl[k] = {string.lower(v.Label:GetText()), v} end
    table.sort(tbl, function(a,b) return a[1]<b[1] end)
    for k, v in ipairs(tbl) do tbl[k] = v[2] end
end

local BROWSERPNL = {}
AccessorFunc(BROWSERPNL, "m_bBackground", "PaintBackground", FORCE_BOOL)
AccessorFunc(BROWSERPNL, "m_bgColor", "BackgroundColor")
Derma_Hook(BROWSERPNL, "Paint", "Paint", "Panel")
Derma_Hook(BROWSERPNL, "PerformLayout", "Layout", "Panel")

local setbrowserpnlsize
local function SetBrowserPnlSize(self, x, y)
	setbrowserpnlsize(self, x, y)
	self.pnlCanvas:SetWide(x)
	self.pnlCanvas.VBar:SetUp(y, self.pnlCanvas:GetTall())
end

function BROWSERPNL:Init()
	setbrowserpnlsize = self.SetSize
	self.SetSize = SetBrowserPnlSize
	self.pnlCanvas = vgui.Create("advdupe2_browser_tree", self)

	self:SetPaintBackground(true)
	self:SetPaintBackgroundEnabled(false)
	self:SetPaintBorderEnabled(false)
	self:SetBackgroundColor(self:GetSkin().text_bright)
end

function BROWSERPNL:OnVScroll(iOffset)
	self.pnlCanvas:SetPos(0, iOffset)
end

derma.DefineControl("advdupe2_browser_panel", "AD2 File Browser", BROWSERPNL, "Panel")

local BROWSER = {}
AccessorFunc(BROWSER, "m_pSelectedItem", "SelectedItem")
Derma_Hook(BROWSER, "Paint", "Paint", "Panel")

local origSetTall
local function SetTall(self, val)
	origSetTall(self, val)
	self.VBar:SetUp(self:GetParent():GetTall(), self:GetTall())
end

function BROWSER:Init()
	self:SetTall(0)
	origSetTall = self.SetTall
	self.SetTall = SetTall

	self.VBar = vgui.Create("DVScrollBar", self:GetParent())
	self.VBar:Dock(RIGHT)
	self.Nodes = 0
	self.ChildrenExpanded = {}
	self.ChildList = self
	self.m_bExpanded = true
	self.Folders = {}
	self.Files = {}
	self.LastClick = CurTime()
end

local function GetNodePath(node)
	local path = node.Label:GetText()
	local area = 0
	local name = ""
	node = node.ParentNode
	if (not node.ParentNode) then
		if (path == "-Public-") then
			area = 1
		elseif (path == "-Advanced Duplicator 1-") then
			area = 2
		end
		return "", area
	end

	while (true) do

		name = node.Label:GetText()
		if (name == "-Advanced Duplicator 2-") then
			break
		elseif (name == "-Public-") then
			area = 1
			break
		elseif (name == "-Advanced Duplicator 1-") then
			area = 2
			break
		end
		path = name .. "/" .. path
		node = node.ParentNode
	end

	return path, area
end

function BROWSER:DoNodeLeftClick(node)
	if (self.m_pSelectedItem == node and CurTime() - self.LastClick <= 0.25) then -- Check for double click
		if (node.Derma.ClassName == "advdupe2_browser_folder") then
			if (node.Expander) then
				node:SetExpanded() -- It's a folder, expand/collapse it
			end
		else
			AdvDupe2.UploadFile(GetNodePath(node))
		end
	else
		self:SetSelected(node) -- A node was clicked, select it
	end
	self.LastClick = CurTime()
end

local function AddNewFolder(node)
	local Controller = node.Control:GetParent():GetParent()
	local name = Controller.FileName:GetValue()
	local char = string.match(name, "[^%w_ ]")
	if char then
		AdvDupe2.Notify("Name contains invalid character ("..char..")!", NOTIFY_ERROR)
		Controller.FileName:SelectAllOnFocus(true)
		Controller.FileName:OnGetFocus()
		Controller.FileName:RequestFocus()
		return
	end
	if (name == "" or name == "Folder_Name...") then
		AdvDupe2.Notify("Name is blank!", NOTIFY_ERROR)
		Controller.FileName:SelectAllOnFocus(true)
		Controller.FileName:OnGetFocus()
		Controller.FileName:RequestFocus()
		return
	end
	local path, area = GetNodePath(node)
	if (area == 0) then
		path = AdvDupe2.DataFolder .. "/" .. path .. "/" .. name
	elseif (area == 1) then
		path = AdvDupe2.DataFolder .. "/=Public=/" .. path .. "/" .. name
	else
		path = "adv_duplicator/" .. path .. "/" .. name
	end

	if (file.IsDir(path, "DATA")) then
		AdvDupe2.Notify("Folder name already exists.", NOTIFY_ERROR)
		Controller.FileName:SelectAllOnFocus(true)
		Controller.FileName:OnGetFocus()
		Controller.FileName:RequestFocus()
		return
	end
	file.CreateDir(path)

	local Folder = node:AddFolder(name)
	node.Control:Sort(node)

	if (not node.m_bExpanded) then
		node:SetExpanded()
	end

	node.Control:SetSelected(Folder)
	if (Controller.Expanded) then
		AdvDupe2.FileBrowser:Slide(false)
	end
end

local function CollapseChildren(node)
	node.m_bExpanded = false
	if (node.Expander) then
		node.Expander:SetExpanded(false)
		node.ChildList:SetTall(0)
		for i = 1, #node.ChildrenExpanded do
			CollapseChildren(node.ChildrenExpanded[i])
		end
		node.ChildrenExpanded = {}
	end
end

local function CollapseParentsComplete(node)
	if (not node.ParentNode.ParentNode) then
		node:SetExpanded(false)
		return
	end
	CollapseParentsComplete(node.ParentNode)
end

function AdvDupe2.GetFilename(path, overwrite)
	if not overwrite and file.Exists(path .. ".txt", "DATA") then
		for i = 1, AdvDupe2.FileRenameTryLimit do
			local p = string.format("%s_%03d.txt", path, i)
			if not file.Exists(p, "DATA") then
				return p
			end
		end
		return false
	end
	return path .. ".txt"
end

local function GetFullPath(node)
	local path, area = GetNodePath(node)
	if (area == 0) then
		path = AdvDupe2.DataFolder .. "/" .. path .. "/"
	elseif (area == 1) then

	else
		path = "adv_duplicator/" .. path .. "/"
	end
	return path
end

local function GetNodeRoot(node)
	local Root
	while (true) do
		if (not node.ParentNode.ParentNode) then
			Root = node
			break
		end
		node = node.ParentNode
	end
	return Root
end

local function RenameFileCl(node, name)
	local path, area = GetNodePath(node)
	local File, FilePath, tempFilePath = "", "", ""
	if (area == 0) then
		tempFilePath = AdvDupe2.DataFolder .. "/" .. path
	elseif (area == 1) then
		tempFilePath = AdvDupe2.DataFolder .. "/=Public=/" .. path
	elseif (area == 2) then
		tempFilePath = "adv_duplicator/" .. path
	end

	File = file.Read(tempFilePath .. ".txt")
	FilePath = AdvDupe2.GetFilename(
		string.sub(tempFilePath, 1, #tempFilePath - #node.Label:GetText()) .. name)

	if (not FilePath) then
		AdvDupe2.Notify("Rename limit exceeded, could not rename.", NOTIFY_ERROR)
		return
	end
	file.Write(FilePath, File)
	if (file.Exists(FilePath, "DATA")) then
		file.Delete(tempFilePath .. ".txt")
		local NewName = string.Explode("/", FilePath)
		NewName = string.sub(NewName[#NewName], 1, -5)
		node.Label:SetText(NewName)
		node.Label:SizeToContents()
		AdvDupe2.Notify("File renamed to " .. NewName)
	else
		AdvDupe2.Notify("File was not renamed.", NOTIFY_ERROR)
	end

	node.Control:Sort(node.ParentNode)
end

local function MoveFileClient(node)
	if (not node) then
		AdvDupe2.Notify("Select a folder to move the file to.", NOTIFY_ERROR)
		return
	end
	if (node.Derma.ClassName == "advdupe2_browser_file") then
		AdvDupe2.Notify("You muse select a folder as a destination.", NOTIFY_ERROR)
		return
	end
	local base = AdvDupe2.DataFolder
	local ParentNode

	local node2 = node.Control.ActionNode
	local path, area = GetNodePath(node2)
	local path2, area2 = GetNodePath(node)

	if (area ~= area2 or path == path2) then
		AdvDupe2.Notify("Cannot move files between these directories.", NOTIFY_ERROR)
		return
	end
	if (area == 2) then base = "adv_duplicator" end

	local savepath = AdvDupe2.GetFilename(
						 base .. "/" .. path2 .. "/" .. node2.Label:GetText())
	local OldFile = base .. "/" .. path .. ".txt"

	local ReFile = file.Read(OldFile)
	file.Write(savepath, ReFile)
	file.Delete(OldFile)
	local name2 = string.Explode("/", savepath)
	name2 = string.sub(name2[#name2], 1, -5)
	node2.Control:RemoveNode(node2)
	node2 = node:AddFile(name2)
	node2.Control:Sort(node)
	AdvDupe2.FileBrowser:Slide(false)
	AdvDupe2.FileBrowser.Info:SetVisible(false)
end

local function DeleteFilesInFolders(path)
	local files, folders = file.Find(path .. "*", "DATA")

	for k, v in pairs(files) do file.Delete(path .. v) end

	for k, v in pairs(folders) do DeleteFilesInFolders(path .. v .. "/") end

	file.Delete(path)
end

local function SearchNodes(node, name)
	local tab = {}
	for k, v in pairs(node.Files) do
		if (string.find(string.lower(v.Label:GetText()), name)) then
			table.insert(tab, v)
		end
	end

	for k, v in pairs(node.Folders) do
		for i, j in pairs(SearchNodes(v, name)) do
			table.insert(tab, j)
		end
	end

	return tab
end

local function Search(node, name)
	local pnFileBr = AdvDupe2.FileBrowser
	pnFileBr.Search = vgui.Create("advdupe2_browser_panel", pnFileBr)
	pnFileBr.Search:SetPos(pnFileBr.Browser:GetPos())
	pnFileBr.Search:SetSize(pnFileBr.Browser:GetSize())
	pnFileBr.Search.pnlCanvas.Search = true
	pnFileBr.Browser:SetVisible(false)
	local Files = SearchNodes(node, name)
	tableSortNodes(Files)
	for k, v in pairs(Files) do
		pnFileBr.Search.pnlCanvas:AddFile(v.Label:GetText()).Ref = v
	end
end

function BROWSER:DoNodeRightClick(node)
	self:SetSelected(node)

	local parent = self:GetParent():GetParent()
	parent.FileName:KillFocus()
	parent.Desc:KillFocus()
	local Menu = DermaMenu()
	local root = GetNodeRoot(node).Label:GetText()
	if (node.Derma.ClassName == "advdupe2_browser_file") then
		if (node.Control.Search) then
			Menu:AddOption("Open", function()
				AdvDupe2.UploadFile(GetNodePath(node.Ref))
			end)
			Menu:AddOption("Preview", function()
				local ReadPath, ReadArea = GetNodePath(node.Ref)
				if (ReadArea == 0) then
					ReadPath = AdvDupe2.DataFolder .. "/" .. ReadPath .. ".txt"
				elseif (ReadArea == 1) then
					ReadPath = AdvDupe2.DataFolder .. "/-Public-/" .. ReadPath .. ".txt"
				else
					ReadPath = "adv_duplicator/" .. ReadPath .. ".txt"
				end
				if (not file.Exists(ReadPath, "DATA")) then
					AdvDupe2.Notify("File does not exist", NOTIFY_ERROR)
					return
				end

				local read = file.Read(ReadPath)
				local name = string.Explode("/", ReadPath)
				name = name[#name]
				name = string.sub(name, 1, #name - 4)
				local success, dupe, info, moreinfo = AdvDupe2.Decode(read)
				if (success) then
					AdvDupe2.LoadGhosts(dupe, info, moreinfo, name, true)
				end
			end)
		else
			Menu:AddOption("Open", function()
				AdvDupe2.UploadFile(GetNodePath(node))
			end)
			Menu:AddOption("Preview", function()
				local ReadPath, ReadArea = GetNodePath(node)
				if (ReadArea == 0) then
					ReadPath = AdvDupe2.DataFolder .. "/" .. ReadPath .. ".txt"
				elseif (ReadArea == 1) then
					ReadPath = AdvDupe2.DataFolder .. "/-Public-/" .. ReadPath .. ".txt"
				else
					ReadPath = "adv_duplicator/" .. ReadPath .. ".txt"
				end
				if (not file.Exists(ReadPath, "DATA")) then
					AdvDupe2.Notify("File does not exist", NOTIFY_ERROR)
					return
				end

				local read = file.Read(ReadPath)
				local name = string.Explode("/", ReadPath)
				name = name[#name]
				name = string.sub(name, 1, #name - 4)
				local success, dupe, info, moreinfo = AdvDupe2.Decode(read)
				if (success) then
					AdvDupe2.LoadGhosts(dupe, info, moreinfo, name, true)
				end
			end)
			Menu:AddSpacer()
			Menu:AddOption("Rename", function()
				if (parent.Expanding) then return end
				parent.Submit:SetMaterial("icon16/page_edit.png")
				parent.Submit:SetTooltip("Rename File")
				parent.Desc:SetVisible(false)
				parent.Info:SetVisible(false)
				parent.FileName.FirstChar = true
				parent.FileName.PrevText = parent.FileName:GetValue()
				parent.FileName:SetVisible(true)
				parent.FileName:SetText(node.Label:GetText())
				parent.FileName:SelectAllOnFocus(true)
				parent.FileName:OnMousePressed()
				parent.FileName:RequestFocus()
				parent.Expanding = true
				AdvDupe2.FileBrowser:Slide(true)
				parent.Submit.DoClick = function()
					local name = parent.FileName:GetValue()
					if (name == "") then
						AdvDupe2.Notify("Name field is blank.", NOTIFY_ERROR)
						parent.FileName:SelectAllOnFocus(true)
						parent.FileName:OnGetFocus()
						parent.FileName:RequestFocus()
						return
					end
					AddHistory(name)
					RenameFileCl(node, name)
					AdvDupe2.FileBrowser:Slide(false)
				end
				parent.FileName.OnEnter = parent.Submit.DoClick
			end)
			Menu:AddOption("Move File", function()
				parent.Submit:SetMaterial("icon16/page_paste.png")
				parent.Submit:SetTooltip("Move File")
				parent.FileName:SetVisible(false)
				parent.Desc:SetVisible(false)
				parent.Info:SetText(
					"Select the folder you want to move \nthe File to.")
				parent.Info:SizeToContents()
				parent.Info:SetVisible(true)
				AdvDupe2.FileBrowser:Slide(true)
				node.Control.ActionNode = node
				parent.Submit.DoClick = function()
					MoveFileClient(node.Control.m_pSelectedItem)
				end
			end)
			Menu:AddOption("Delete", function()
				parent.Submit:SetMaterial("icon16/bin_empty.png")
				parent.Submit:SetTooltip("Delete File")
				parent.FileName:SetVisible(false)
				parent.Desc:SetVisible(false)
				if (#node.Label:GetText() > 22) then
					parent.Info:SetText(
						'Are you sure that you want to delete \nthe FILE, "' ..
							node.Label:GetText() .. '" \nfrom your CLIENT?')
				else
					parent.Info:SetText(
						'Are you sure that you want to delete \nthe FILE, "' ..
							node.Label:GetText() .. '" from your CLIENT?')
				end
				parent.Info:SizeToContents()
				parent.Info:SetVisible(true)
				AdvDupe2.FileBrowser:Slide(true)
				parent.Submit.DoClick = function()
					local path, area = GetNodePath(node)
					if (area == 1) then
						path = "-Public-/" .. path
					end
					if (area == 2) then
						path = "adv_duplicator/" .. path .. ".txt"
					else
						path = AdvDupe2.DataFolder .. "/" .. path .. ".txt"
					end
					node.Control:RemoveNode(node)
					file.Delete(path)
					AdvDupe2.FileBrowser:Slide(false)
				end
			end)
		end
	else
		if (root ~= "-Advanced Duplicator 1-") then
			Menu:AddOption("Save", function()
				if (parent.Expanding) then return end
				parent.Submit:SetMaterial("icon16/page_save.png")
				parent.Submit:SetTooltip("Save Duplication")
				if (parent.FileName:GetValue() == "Folder_Name...") then
					parent.FileName:SetText("File_Name...")
				end
				parent.Desc:SetVisible(true)
				parent.Info:SetVisible(false)
				parent.FileName.FirstChar = true
				parent.FileName.PrevText = parent.FileName:GetValue()
				parent.FileName:SetVisible(true)
				parent.FileName:SelectAllOnFocus(true)
				parent.FileName:OnMousePressed()
				parent.FileName:RequestFocus()
				node.Control.ActionNode = node
				parent.Expanding = true
				AdvDupe2.FileBrowser:Slide(true)
				parent.Submit.DoClick = function()
					local name = parent.FileName:GetValue()
					if (name == "" or name == "File_Name...") then
						AdvDupe2.Notify("Name field is blank.", NOTIFY_ERROR)
						parent.FileName:SelectAllOnFocus(true)
						parent.FileName:OnGetFocus()
						parent.FileName:RequestFocus()
						return
					end
					local desc = parent.Desc:GetValue()
					if (desc == "Description...") then
						desc = ""
					end
					AdvDupe2.SavePath = GetFullPath(node) .. name
					AddHistory(name)
					if (game.SinglePlayer()) then
						RunConsoleCommand("AdvDupe2_SaveFile", name, desc, GetNodePath(node))
					else
						RunConsoleCommand("AdvDupe2_SaveFile", name)
					end
					AdvDupe2.FileBrowser:Slide(false)
				end
				parent.FileName.OnEnter =
					function()
						parent.FileName:KillFocus()
						parent.Desc:SelectAllOnFocus(true)
						parent.Desc.OnMousePressed()
						parent.Desc:RequestFocus()
					end
				parent.Desc.OnEnter = parent.Submit.DoClick
			end)
		end
		Menu:AddOption("New Folder", function()
			if (parent.Expanding) then return end
			parent.Submit:SetMaterial("icon16/folder_add.png")
			parent.Submit:SetTooltip("Add new folder")
			if (parent.FileName:GetValue() == "File_Name...") then
				parent.FileName:SetText("Folder_Name...")
			end
			parent.Desc:SetVisible(false)
			parent.Info:SetVisible(false)
			parent.FileName.FirstChar = true
			parent.FileName.PrevText = parent.FileName:GetValue()
			parent.FileName:SetVisible(true)
			parent.FileName:SelectAllOnFocus(true)
			parent.FileName:OnMousePressed()
			parent.FileName:RequestFocus()
			parent.Expanding = true
			AdvDupe2.FileBrowser:Slide(true)
			parent.Submit.DoClick = function() AddNewFolder(node) end
			parent.FileName.OnEnter = parent.Submit.DoClick
		end)
		Menu:AddOption("Search", function()
			parent.Submit:SetMaterial("icon16/find.png")
			parent.Submit:SetTooltip("Search Files")
			if (parent.FileName:GetValue() == "Folder_Name...") then
				parent.FileName:SetText("File_Name...")
			end
			parent.Desc:SetVisible(false)
			parent.Info:SetVisible(false)
			parent.FileName.FirstChar = true
			parent.FileName.PrevText = parent.FileName:GetValue()
			parent.FileName:SetVisible(true)
			parent.FileName:SelectAllOnFocus(true)
			parent.FileName:OnMousePressed()
			parent.FileName:RequestFocus()
			parent.Expanding = true
			AdvDupe2.FileBrowser:Slide(true)
			parent.Submit.DoClick = function()
				Search(node, string.lower(parent.FileName:GetValue()))
				AddHistory(parent.FileName:GetValue())
				parent.FileName:SetVisible(false)
				parent.Submit:SetMaterial("icon16/arrow_undo.png")
				parent.Submit:SetTooltip("Return to Browser")
				parent.Info:SetVisible(true)
				parent.Info:SetText(#parent.Search.pnlCanvas.Files ..
										' files found searching for, "' ..
										parent.FileName:GetValue() .. '"')
				parent.Info:SizeToContents()
				parent.Submit.DoClick = function()
					parent.Search:Remove()
					parent.Search = nil
					parent.Browser:SetVisible(true)
					AdvDupe2.FileBrowser:Slide(false)
					parent.Cancel:SetVisible(true)
				end
				parent.Cancel:SetVisible(false)
			end
			parent.FileName.OnEnter = parent.Submit.DoClick
		end)
		if (node.Label:GetText()[1] ~= "-") then
			Menu:AddOption("Delete", function()
				parent.Submit:SetMaterial("icon16/bin_empty.png")
				parent.Submit:SetTooltip("Delete Folder")
				parent.FileName:SetVisible(false)
				parent.Desc:SetVisible(false)
				if (#node.Label:GetText() > 22) then
					parent.Info:SetText(
						'Are you sure that you want to delete \nthe FOLDER, "' ..
							node.Label:GetText() .. '" \nfrom your CLIENT?')
				else
					parent.Info:SetText(
						'Are you sure that you want to delete \nthe FOLDER, "' ..
							node.Label:GetText() .. '" from your CLIENT?')
				end
				parent.Info:SizeToContents()
				parent.Info:SetVisible(true)
				AdvDupe2.FileBrowser:Slide(true)
				parent.Submit.DoClick = function()
					local path, area = GetNodePath(node)
					if (area == 1) then
						path = "-Public-/" .. path
					end
					if (area == 2) then
						path = "adv_duplicator/" .. path .. "/"
					else
						path = AdvDupe2.DataFolder .. "/" .. path .. "/"
					end
					node.Control:RemoveNode(node)
					DeleteFilesInFolders(path)
					AdvDupe2.FileBrowser:Slide(false)
				end
			end)
		end
	end
	if (not node.Control.Search) then
		Menu:AddSpacer()
		Menu:AddOption("Collapse Folder", function()
			if (node.ParentNode.ParentNode) then
				node.ParentNode:SetExpanded(false)
			end
		end)
		Menu:AddOption("Collapse Root", function() CollapseParentsComplete(node) end)
		if (parent.Expanded) then
			Menu:AddOption("Cancel Action", function() parent.Cancel:DoClick() end)
		end
	end

	Menu:Open()
end

local function CollapseParents(node, val)
	if (not node) then return end
	node.ChildList:SetTall(node.ChildList:GetTall() - val)
	CollapseParents(node.ParentNode, val)
end

function BROWSER:RemoveNode(node)
	local parent = node.ParentNode
	parent.Nodes = parent.Nodes - 1
	if (node.IsFolder) then
		if (node.m_bExpanded) then
			CollapseParents(parent, node.ChildList:GetTall() + 20)
			for i = 1, #parent.ChildrenExpanded do
				if (node == parent.ChildrenExpanded[i]) then
					table.remove(parent.ChildrenExpanded, i)
					break
				end
			end
		elseif (parent.m_bExpanded) then
			CollapseParents(parent, 20)
		end
		for i = 1, #parent.Folders do
			if (node == parent.Folders[i]) then
				table.remove(parent.Folders, i)
			end
		end
		node.ChildList:Remove()
		node:Remove()
	else
		for i = 1, #parent.Files do
			if (node == parent.Files[i]) then
				table.remove(parent.Files, i)
			end
		end
		CollapseParents(parent, 20)
		node:Remove()
		if (#parent.Files == 0 and #parent.Folders == 0) then
			parent.Expander:Remove()
			parent.Expander = nil
			parent.m_bExpanded = false
		end
	end
	if (self.VBar.Scroll > self.VBar.CanvasSize) then
		self.VBar:SetScroll(self.VBar.Scroll)
	end
	if (self.m_pSelectedItem) then
		self.m_pSelectedItem = nil
	end
end

function BROWSER:OnMouseWheeled(dlta)
	return self.VBar:OnMouseWheeled(dlta)
end

function BROWSER:AddFolder(text)
	local node = vgui.Create("advdupe2_browser_folder", self)
	node.Control = self

	node.Offset = 0
	node.ChildrenExpanded = {}
	node.Icon:SetPos(18, 1)
	node.Label:SetPos(44, 0)
	node.Label:SetText(text)
	node.Label:SizeToContents()
	node.ParentNode = self
	node.IsFolder = true
	self.Nodes = self.Nodes + 1
	node.Folders = {}
	node.Files = {}
	table.insert(self.Folders, node)
	self:SetTall(self:GetTall() + 20)

	return node
end

function BROWSER:AddFile(text)
	local node = vgui.Create("advdupe2_browser_file", self)
	node.Control = self
	node.Offset = 0
	node.Icon:SetPos(18, 1)
	node.Label:SetPos(44, 0)
	node.Label:SetText(text)
	node.Label:SizeToContents()
	node.ParentNode = self
	self.Nodes = self.Nodes + 1
	table.insert(self.Files, node)
	self:SetTall(self:GetTall() + 20)

	return node
end

function BROWSER:Sort(node)
	tableSortNodes(node.Folders)
	tableSortNodes(node.Files)

	for i = 1, #node.Folders do
		node.Folders[i]:SetParent(nil)
		node.Folders[i]:SetParent(node.ChildList)
		node.Folders[i].ChildList:SetParent(nil)
		node.Folders[i].ChildList:SetParent(node.ChildList)
	end
	for i = 1, #node.Files do
		node.Files[i]:SetParent(nil)
		node.Files[i]:SetParent(node.ChildList)
	end
end

function BROWSER:SetSelected(node)
	if (IsValid(self.m_pSelectedItem)) then
		self.m_pSelectedItem:SetSelected(false)
	end
	self.m_pSelectedItem = node
	if (node) then node:SetSelected(true) end
end

local function ExpandParents(node, val)
	if (not node) then return end
	node.ChildList:SetTall(node.ChildList:GetTall() + val)
	ExpandParents(node.ParentNode, val)
end

function BROWSER:Expand(node)
	node.ChildList:SetTall(node.Nodes * 20)
	table.insert(node.ParentNode.ChildrenExpanded, node)
	ExpandParents(node.ParentNode, node.Nodes * 20)
end

local function ExtendParents(node)
	if (not node) then return end
	node.ChildList:SetTall(node.ChildList:GetTall() + 20)
	ExtendParents(node.ParentNode)
end

function BROWSER:Extend(node)
	node.ChildList:SetTall(node.ChildList:GetTall() + 20)
	ExtendParents(node.ParentNode)
end

function BROWSER:Collapse(node)
	CollapseParents(node.ParentNode, node.ChildList:GetTall())

	for i = 1, #node.ParentNode.ChildrenExpanded do
		if (node.ParentNode.ChildrenExpanded[i] == node) then
			table.remove(node.ParentNode.ChildrenExpanded, i)
			break
		end
	end
	CollapseChildren(node)
end

function BROWSER:RenameNode(name)
	self.ActionNode.Label:SetText(name)
	self.ActionNode.Label:SizeToContents()
	self:Sort(self.ActionNode.ParentNode)
end

function BROWSER:MoveNode(name)
	self:RemoveNode(self.ActionNode)
	self.ActionNode2:AddFile(name)
	self:Sort(self.ActionNode2)
end

function BROWSER:DeleteNode()
	self:RemoveNode(self.ActionNode)
end

derma.DefineControl("advdupe2_browser_tree", "AD2 File Browser", BROWSER, "Panel")

local FOLDER = {}

AccessorFunc(FOLDER, "m_bBackground", "PaintBackground", FORCE_BOOL)
AccessorFunc(FOLDER, "m_bgColor", "BackgroundColor")

Derma_Hook(FOLDER, "Paint", "Paint", "Panel")

function FOLDER:Init()
	self:SetMouseInputEnabled(true)

	self:SetTall(20)
	self:SetPaintBackground(true)
	self:SetPaintBackgroundEnabled(false)
	self:SetPaintBorderEnabled(false)
	self:SetBackgroundColor(Color(0, 0, 0, 0))

	self.Icon = vgui.Create("DImage", self)
	self.Icon:SetImage("icon16/folder.png")

	self.Icon:SizeToContents()

	self.Label = vgui.Create("DLabel", self)
	self.Label:SetDark(true)

	self.m_bExpanded = false
	self.Nodes = 0
	self.ChildrenExpanded = {}

	self:Dock(TOP)

	self.ChildList = vgui.Create("Panel", self:GetParent())
	self.ChildList:Dock(TOP)
	self.ChildList:SetTall(0)
end

local function ExpandNode(self)
	self:GetParent():SetExpanded()
end

function FOLDER:AddFolder(text)
	if (self.Nodes == 0) then
		self.Expander = vgui.Create("DExpandButton", self)
		self.Expander.DoClick = ExpandNode
		self.Expander:SetPos(self.Offset, 2)
	end

	local node = vgui.Create("advdupe2_browser_folder", self.ChildList)
	node.Control = self.Control

	node.Offset = self.Offset + 20

	node.Icon:SetPos(18 + node.Offset, 1)
	node.Label:SetPos(44 + node.Offset, 0)
	node.Label:SetText(text)
	node.Label:SizeToContents()
	node.Label:SetDark(true)
	node.ParentNode = self
	node.IsFolder = true
	node.Folders = {}
	node.Files = {}

	self.Nodes = self.Nodes + 1
	table.insert(self.Folders, node)

	if (self.m_bExpanded) then
		self.Control:Extend(self)
	end

	return node
end

function FOLDER:AddFile(text)
	if (self.Nodes == 0) then
		self.Expander = vgui.Create("DExpandButton", self)
		self.Expander.DoClick = ExpandNode
		self.Expander:SetPos(self.Offset, 2)
	end

	local node = vgui.Create("advdupe2_browser_file", self.ChildList)
	node.Control = self.Control
	node.Offset = self.Offset + 20
	node.Icon:SetPos(18 + node.Offset, 1)
	node.Label:SetPos(44 + node.Offset, 0)
	node.Label:SetText(text)
	node.Label:SizeToContents()
	node.Label:SetDark(true)
	node.ParentNode = self

	self.Nodes = self.Nodes + 1
	table.insert(self.Files, node)

	if (self.m_bExpanded) then
		self.Control:Extend(self)
	end

	return node
end

function FOLDER:SetExpanded(bool)
	if (not self.Expander) then return end
	if (bool == nil) then
		self.m_bExpanded = not self.m_bExpanded
	else
		self.m_bExpanded = bool
	end
	self.Expander:SetExpanded(self.m_bExpanded)
	if (self.m_bExpanded) then
		self.Control:Expand(self)
	else
		self.Control:Collapse(self)
	end
end

function FOLDER:SetSelected(bool)
	if (bool) then
		self:SetBackgroundColor(self:GetSkin().bg_color_bright)
	else
		self:SetBackgroundColor(Color(0, 0, 0, 0))
	end
end

function FOLDER:OnMousePressed(code)
	if (code == 107) then
		self.Control:DoNodeLeftClick(self)
	elseif (code == 108) then
		self.Control:DoNodeRightClick(self)
	end
end

derma.DefineControl("advdupe2_browser_folder", "AD2 Browser Folder node", FOLDER, "Panel")

local FILE = {}

AccessorFunc(FILE, "m_bBackground", "PaintBackground", FORCE_BOOL)
AccessorFunc(FILE, "m_bgColor", "BackgroundColor")
Derma_Hook(FILE, "Paint", "Paint", "Panel")

function FILE:Init()
	self:SetMouseInputEnabled(true)

	self:SetTall(20)
	self:SetPaintBackground(true)
	self:SetPaintBackgroundEnabled(false)
	self:SetPaintBorderEnabled(false)
	self:SetBackgroundColor(Color(0, 0, 0, 0))

	self.Icon = vgui.Create("DImage", self)
	self.Icon:SetImage("icon16/page.png")

	self.Icon:SizeToContents()

	self.Label = vgui.Create("DLabel", self)
	self.Label:SetDark(true)

	self:Dock(TOP)
end

function FILE:SetSelected(bool)
	if (bool) then
		self:SetBackgroundColor(self:GetSkin().bg_color_bright)
	else
		self:SetBackgroundColor(Color(0, 0, 0, 0))
	end
end

function FILE:OnMousePressed(code)
	if (code == 107) then
		self.Control:DoNodeLeftClick(self)
	elseif (code == 108) then
		self.Control:DoNodeRightClick(self)
	end
end

derma.DefineControl("advdupe2_browser_file", "AD2 Browser File node", FILE, "Panel")

local PANEL = {}
AccessorFunc(PANEL, "m_bBackground", "PaintBackground", FORCE_BOOL)
AccessorFunc(PANEL, "m_bgColor", "BackgroundColor")
Derma_Hook(PANEL, "Paint", "Paint", "Panel")
Derma_Hook(PANEL, "PerformLayout", "Layout", "Panel")

function PANEL:PerformLayout()
	if (self:GetWide() == self.LastX) then return end
	local x = self:GetWide()

	if (self.Search) then
		self.Search:SetWide(x)
	end

	self.Browser:SetWide(x)
	local x2, y2 = self.Browser:GetPos()
	local BtnX = x - self.Help:GetWide() - 5
	self.Help:SetPos(BtnX, 3)
	BtnX = BtnX - self.Refresh:GetWide() - 5
	self.Refresh:SetPos(BtnX, 3)

	BtnX = x - self.Submit:GetWide() - 15
	self.Cancel:SetPos(BtnX, self.Browser:GetTall() + 20)
	BtnX = BtnX - self.Submit:GetWide() - 5
	self.Submit:SetPos(BtnX, self.Browser:GetTall() + 20)

	self.FileName:SetWide(BtnX - 10)
	self.FileName:SetPos(5, self.Browser:GetTall() + 20)
	self.Desc:SetWide(x - 10)
	self.Desc:SetPos(5, self.Browser:GetTall() + 39)
	self.Info:SetPos(5, self.Browser:GetTall() + 20)

	self.LastX = x
end

local pnlorigsetsize
local function PanelSetSize(self, x, y)
	if (not self.LaidOut) then
		pnlorigsetsize(self, x, y)

		self.Browser:SetSize(x, y - 20)
		self.Browser:SetPos(0, 20)

		if (self.Search) then
			self.Search:SetSize(x, y - 20)
			self.Search:SetPos(0, 20)
		end

		self.LaidOut = true
	else
		pnlorigsetsize(self, x, y)
	end

end

local function PurgeFiles(path, curParent)
	local files, directories = file.Find(path .. "*", "DATA")
	if (directories) then
		for k, v in pairs(directories) do
			curParent = curParent:AddFolder(v)
			PurgeFiles(path .. v .. "/", curParent)
			curParent = curParent.ParentNode
		end
	end

	if (files) then
		for k, v in pairs(files) do
			curParent:AddFile(string.sub(v, 1, #v - 4))
		end
	end
end

local function UpdateClientFiles()

	local pnlCanvas = AdvDupe2.FileBrowser.Browser.pnlCanvas

	for i = 1, 2 do
		if (pnlCanvas.Folders[1]) then
			pnlCanvas:RemoveNode(pnlCanvas.Folders[1])
		end
	end

	PurgeFiles("advdupe2/", pnlCanvas:AddFolder("-Advanced Duplicator 2-"))

	PurgeFiles("adv_duplicator/", pnlCanvas:AddFolder("-Advanced Duplicator 1-"))

	if (pnlCanvas.Folders[2]) then
		if (#pnlCanvas.Folders[2].Folders == 0 and #pnlCanvas.Folders[2].Files == 0) then
			pnlCanvas:RemoveNode(pnlCanvas.Folders[2])
		end

		pnlCanvas.Folders[1]:SetParent(nil)
		pnlCanvas.Folders[1]:SetParent(pnlCanvas.ChildList)
		pnlCanvas.Folders[1].ChildList:SetParent(nil)
		pnlCanvas.Folders[1].ChildList:SetParent(pnlCanvas.ChildList)
	end

end

function PANEL:Init()

	AdvDupe2.FileBrowser = self
	self.Expanded = false
	self.Expanding = false
	self.LastX = 0
	self.LastY = 0
	pnlorigsetsize = self.SetSize
	self.SetSize = PanelSetSize

	self:SetPaintBackground(true)
	self:SetPaintBackgroundEnabled(false)
	self:SetBackgroundColor(self:GetSkin().bg_color_bright)

	self.Browser = vgui.Create("advdupe2_browser_panel", self)
	UpdateClientFiles()
	self.Refresh = vgui.Create("DImageButton", self)
	self.Refresh:SetMaterial("icon16/arrow_refresh.png")
	self.Refresh:SizeToContents()
	self.Refresh:SetTooltip("Refresh Files")
	self.Refresh.DoClick = function(button) UpdateClientFiles() end

	self.Help = vgui.Create("DImageButton", self)
	self.Help:SetMaterial("icon16/help.png")
	self.Help:SizeToContents()
	self.Help:SetTooltip("Help Section")
	self.Help.DoClick = function(btn)
		local Menu = DermaMenu()
		Menu:AddOption("Bug Reporting", function()
			gui.OpenURL("https://github.com/wiremod/advdupe2/issues")
		end)
		Menu:AddOption("Controls", function()
			gui.OpenURL("https://github.com/wiremod/advdupe2/wiki/Controls")
		end)
		Menu:AddOption("Commands", function()
			gui.OpenURL(
				"https://github.com/wiremod/advdupe2/wiki/Server-settings")
		end)
		Menu:Open()
	end

	self.Submit = vgui.Create("DImageButton", self)
	self.Submit:SetMaterial("icon16/page_save.png")
	self.Submit:SizeToContents()
	self.Submit:SetTooltip("Confirm Action")
	self.Submit.DoClick = function()
		self.Expanding = true
		AdvDupe2.FileBrowser:Slide(false)
	end

	self.Cancel = vgui.Create("DImageButton", self)
	self.Cancel:SetMaterial("icon16/cross.png")
	self.Cancel:SizeToContents()
	self.Cancel:SetTooltip("Cancel Action")
	self.Cancel.DoClick = function()
		self.Expanding = true
		AdvDupe2.FileBrowser:Slide(false)
	end

	self.FileName = vgui.Create("DTextEntry", self)
	self.FileName:SetAllowNonAsciiCharacters(true)
	self.FileName:SetText("File_Name...")
	self.FileName.Last = 0

	self.FileName.OnEnter = function()
		self.FileName:KillFocus()
		self.Desc:SelectAllOnFocus(true)
		self.Desc.OnMousePressed()
		self.Desc:RequestFocus()
	end
	self.FileName.OnMousePressed = function()
		self.FileName:OnGetFocus()
		if (self.FileName:GetValue() == "File_Name..." or
			self.FileName:GetValue() == "Folder_Name...") then
			self.FileName:SelectAllOnFocus(true)
		end
	end
	self.FileName:SetUpdateOnType(true)
	self.FileName.OnTextChanged = function()

		if (self.FileName.FirstChar) then
			if (string.lower(self.FileName:GetValue()[1] or "") == string.lower(input.LookupBinding("menu") or "q")) then
				self.FileName:SetText(self.FileName.PrevText)
				self.FileName:SelectAll()
				self.FileName.FirstChar = false
			else
				self.FileName.FirstChar = false
			end
		end

		local new, changed = self.FileName:GetValue():gsub("[^%w_ ]", "")
		if changed > 0 then
			self.FileName:SetText(new)
			self.FileName:SetCaretPos(#new)
		end
		if (#self.FileName:GetValue() > 0) then
			NarrowHistory(self.FileName:GetValue(), self.FileName.Last)
			local options = {}
			if (#Narrow > 4) then
				for i = 1, 4 do table.insert(options, Narrow[i]) end
			else
				options = Narrow
			end
			if (#options ~= 0 and #self.FileName:GetValue() ~= 0) then
				self.FileName.HistoryPos = 0
				self.FileName:OpenAutoComplete(options)
				self.FileName.Menu.Attempts = 1
				if (#Narrow > 4) then
					self.FileName.Menu:AddOption("...", function() end)
				end
			elseif (IsValid(self.FileName.Menu)) then
				self.FileName.Menu:Remove()
			end
		end
		self.FileName.Last = #self.FileName:GetValue()
	end
	self.FileName.OnKeyCodeTyped = function(txtbox, code)
		txtbox:OnKeyCode(code)

		if (code == KEY_ENTER and not txtbox:IsMultiline() and txtbox:GetEnterAllowed()) then
			if (txtbox.HistoryPos == 5 and txtbox.Menu:ChildCount() == 5) then
				if ((txtbox.Menu.Attempts + 1) * 4 < #Narrow) then
					for i = 1, 4 do
						txtbox.Menu:GetChild(i):SetText(Narrow[i + txtbox.Menu.Attempts * 4])
					end
				else
					txtbox.Menu:GetChild(5):Remove()
					for i = 4, (txtbox.Menu.Attempts * 4 - #Narrow) * -1 + 1, -1 do
						txtbox.Menu:GetChild(i):Remove()
					end

					for i = 1, #Narrow - txtbox.Menu.Attempts * 4 do
						txtbox.Menu:GetChild(i):SetText(Narrow[i + txtbox.Menu.Attempts * 4])
					end
				end
				txtbox.Menu:ClearHighlights()
				txtbox.Menu:HighlightItem(txtbox.Menu:GetChild(1))
				txtbox.HistoryPos = 1
				txtbox.Menu.Attempts = txtbox.Menu.Attempts + 1
				return true
			end

			if (IsValid(txtbox.Menu)) then
				txtbox.Menu:Remove()
			end
			txtbox:FocusNext()
			txtbox:OnEnter()
			txtbox.HistoryPos = 0
		end

		if (txtbox.m_bHistory or IsValid(txtbox.Menu)) then
			if (code == KEY_UP) then
				txtbox.HistoryPos = txtbox.HistoryPos - 1;
				if (txtbox.HistoryPos ~= -1 or txtbox.Menu:ChildCount() ~= 5) then
					txtbox:UpdateFromHistory()
				else
					txtbox.Menu:ClearHighlights()
					txtbox.Menu:HighlightItem(txtbox.Menu:GetChild(5))
					txtbox.HistoryPos = 5
				end
			end
			if (code == KEY_DOWN or code == KEY_TAB) then
				txtbox.HistoryPos = txtbox.HistoryPos + 1;
				if (txtbox.HistoryPos ~= 5 or txtbox.Menu:ChildCount() ~= 5) then
					txtbox:UpdateFromHistory()
				else
					txtbox.Menu:ClearHighlights()
					txtbox.Menu:HighlightItem(txtbox.Menu:GetChild(5))
				end
			end

		end
	end
	self.FileName.OnValueChange = function()
		if (self.FileName:GetValue() ~= "File_Name..." and
			self.FileName:GetValue() ~= "Folder_Name...") then
			local new, changed = self.FileName:GetValue():gsub("[^%w_ ]", "")
			if changed > 0 then
				self.FileName:SetText(new)
				self.FileName:SetCaretPos(#new)
			end
		end
	end

	self.Desc = vgui.Create("DTextEntry", self)
	self.Desc.OnEnter = self.Submit.DoClick
	self.Desc:SetText("Description...")
	self.Desc.OnMousePressed = function()
		self.Desc:OnGetFocus()
		if (self.Desc:GetValue() == "Description...") then
			self.Desc:SelectAllOnFocus(true)
		end
	end

	self.Info = vgui.Create("DLabel", self)
	self.Info:SetVisible(false)

end

function PANEL:Slide(expand)
	if (expand) then
		if (self.Expanded) then
			self:SetTall(self:GetTall() - 40)
			self.Expanded = false
		else
			self:SetTall(self:GetTall() + 5)
		end
	else
		if (not self.Expanded) then
			self:SetTall(self:GetTall() + 40)
			self.Expanded = true
		else
			self:SetTall(self:GetTall() - 5)
		end
	end
	count = count + 1
	if (count < 9) then
		timer.Simple(0.01, function() self:Slide(expand) end)
	else
		if (expand) then
			self.Expanded = true
		else
			self.Expanded = false
		end
		self.Expanding = false
		count = 0
	end
end

function PANEL:GetFullPath(node)
	return GetFullPath(node)
end

function PANEL:GetNodePath(node)
	return GetNodePath(node)
end

if (game.SinglePlayer()) then
	net.Receive("AdvDupe2_AddFile", function()
		local asvNode = AdvDupe2.FileBrowser.AutoSaveNode
		local actNode = AdvDupe2.FileBrowser.Browser.pnlCanvas.ActionNode
		if (net.ReadBool()) then
			if (IsValid(asvNode)) then
				local name = net.ReadString()
				for iD = 1, #asvNode.Files do
					if (name == asvNode.Files[i]) then return end
				end
				asvNode:AddFile(name)
				asvNode.Control:Sort(asvNode)
			end
		else
			actNode:AddFile(net.ReadString())
			actNode.Control:Sort(actNode)
		end
	end)
end

vgui.Register("advdupe2_browser", PANEL, "Panel")
]=])
A("addons/opti_wks_adv2/lua/","advdupe2/sh_codec.lua",[=[
--[[
	Title: Adv. Dupe 2 Codec

	Desc: Dupe encoder/decoder.

	Author: emspike

	Version: 2.0
]]

local REVISION = 5
AdvDupe2.CodecRevision = REVISION
AdvDupe2.MaxDupeSize = SERVER and 8e6 or 32e6 -- 32 MB (serveur : 8 Mo, decode d'un seul bloc)

include( "sh_codec_legacy.lua" )
AddCSLuaFile( "sh_codec_legacy.lua" )

local pairs = pairs
local type = type
local error = error
local Vector = Vector
local Angle = Angle
local format = string.format
local char = string.char
local byte = string.byte
local sub = string.sub
local gsub = string.gsub
local find = string.find
local gmatch = string.gmatch
local match = string.match
local concat = table.concat
local compress = util.Compress
local decompress = util.Decompress

--[[
	In-memory byte buffer used instead of round-tripping every encode/decode
	through data/ad2temp.txt on disk. It is a drop-in for the subset of GMod's
	File API the codec relies on, and produces little-endian bytes.

	It is enabled ONLY if a load-time self-test proves it is byte-for-byte
	identical to GMod's File on this build (see the `do ... end` block below).
	Otherwise the original file-based path is kept, so the dupe binary format
	and cross-server portability can never be broken by this optimization.
]]
local floor = math.floor
local frexp = math.frexp
local ldexp = math.ldexp

local POW = {}
for i = 0, 56 do POW[i] = 2 ^ i end

-- IEEE-754 double <-> 8 little-endian bytes (matches File:WriteDouble/ReadDouble)
local function doubleToBytes(x)
	local sign = 0
	if x < 0 then
		sign = 1; x = -x
	elseif x == 0 and 1 / x == -math.huge then
		sign = 1 -- negative zero
	end

	local mantissa, exponent
	if x ~= x then
		exponent, mantissa = 2047, POW[51] -- NaN
	elseif x == math.huge then
		exponent, mantissa = 2047, 0 -- +/- infinity
	elseif x == 0 then
		exponent, mantissa = 0, 0
	else
		mantissa, exponent = frexp(x)
		exponent = exponent - 1 + 1023
		if exponent <= 0 then -- subnormal
			mantissa = floor(ldexp(x, 1074) + 0.5)
			exponent = 0
			if mantissa >= POW[52] then exponent = 1; mantissa = mantissa - POW[52] end
		elseif exponent >= 2047 then -- overflow to infinity
			exponent, mantissa = 2047, 0
		else -- normal (the (m*2-1)*2^52 product is exact for a real double)
			mantissa = floor((mantissa * 2 - 1) * POW[52] + 0.5)
			if mantissa >= POW[52] then
				mantissa = 0; exponent = exponent + 1
				if exponent >= 2047 then exponent, mantissa = 2047, 0 end
			end
		end
	end

	return char(
		mantissa % 256,
		floor(mantissa / POW[8]) % 256,
		floor(mantissa / POW[16]) % 256,
		floor(mantissa / POW[24]) % 256,
		floor(mantissa / POW[32]) % 256,
		floor(mantissa / POW[40]) % 256,
		(exponent % 16) * 16 + floor(mantissa / POW[48]),
		sign * 128 + floor(exponent / 16)
	)
end

local function bytesToDouble(b1, b2, b3, b4, b5, b6, b7, b8)
	local sign = (b8 >= 128) and -1 or 1
	local exponent = (b8 % 128) * 16 + floor(b7 / 16)
	local mantissa = (b7 % 16) * POW[48] + b6 * POW[40] + b5 * POW[32] +
		b4 * POW[24] + b3 * POW[16] + b2 * POW[8] + b1

	if exponent == 0 then
		if mantissa == 0 then return sign < 0 and -0.0 or 0.0 end
		return sign * ldexp(mantissa, -1074)
	elseif exponent == 2047 then
		if mantissa == 0 then return sign * math.huge end
		return 0 / 0
	end
	return sign * ldexp(mantissa + POW[52], exponent - 1075)
end

local Writer = {}
Writer.__index = Writer
function Writer:WriteByte(b) self.n = self.n + 1; self.t[self.n] = char(b % 256) end
function Writer:WriteShort(n)
	n = n % 65536
	self.n = self.n + 1
	self.t[self.n] = char(n % 256, floor(n / 256) % 256)
end
function Writer:WriteULong(n)
	n = n % 4294967296
	self.n = self.n + 1
	self.t[self.n] = char(n % 256, floor(n / POW[8]) % 256, floor(n / POW[16]) % 256, floor(n / POW[24]) % 256)
end
function Writer:WriteDouble(n) self.n = self.n + 1; self.t[self.n] = doubleToBytes(n) end
function Writer:Write(s) self.n = self.n + 1; self.t[self.n] = s end
function Writer:GetString() return concat(self.t, "", 1, self.n) end
local function NewWriter() return setmetatable({ t = {}, n = 0 }, Writer) end

local Reader = {}
Reader.__index = Reader
function Reader:ReadByte() local p = self.pos; self.pos = p + 1; return byte(self.data, p) end
function Reader:ReadShort()
	local p = self.pos; self.pos = p + 2
	local lo, hi = byte(self.data, p, p + 1)
	local v = lo + hi * 256
	if v >= 32768 then v = v - 65536 end
	return v
end
function Reader:ReadULong()
	local p = self.pos; self.pos = p + 4
	local b1, b2, b3, b4 = byte(self.data, p, p + 3)
	return b1 + b2 * POW[8] + b3 * POW[16] + b4 * POW[24]
end
function Reader:ReadDouble()
	local p = self.pos; self.pos = p + 8
	local b1, b2, b3, b4, b5, b6, b7, b8 = byte(self.data, p, p + 7)
	return bytesToDouble(b1, b2, b3, b4, b5, b6, b7, b8)
end
function Reader:Read(len) local p = self.pos; self.pos = p + len; return sub(self.data, p, p + len - 1) end
function Reader:Tell() return self.pos - 1 end
function Reader:Seek(p) self.pos = p + 1 end
local function NewReader(data) return setmetatable({ data = data, pos = 1 }, Reader) end

-- Self-test: only trust the in-memory buffer if it matches File byte-for-byte.
local USE_MEMBUFFER = false
do
	local ok = pcall(function()
		local probe = {
			0, 1, -1, 0.5, -0.5, 2, -2, 1023.5, -1024.25, 16000, -16000,
			123456.789, 0.1, 1 / 3, math.pi, POW[52], POW[53], 1e30, -1e30,
			1e-30, -1e-30, math.huge, -math.huge
		}
		local fname = "advdupe2_codec_selftest.txt"
		local f = file.Open(fname, "wb", "DATA")
		if not f then error("no file handle") end
		for i = 1, #probe do f:WriteDouble(probe[i]) end
		f:WriteShort(0); f:WriteShort(1); f:WriteShort(255); f:WriteShort(256); f:WriteShort(30000)
		f:WriteULong(0); f:WriteULong(1); f:WriteULong(65535); f:WriteULong(123456789); f:WriteULong(4000000000)
		f:WriteByte(0); f:WriteByte(1); f:WriteByte(127); f:WriteByte(255)
		f:Write("Adv\0Dupe\255\1\2 test")
		f:Close()

		f = file.Open(fname, "rb", "DATA")
		local fileBytes = f:Read(f:Size())
		f:Close()

		local w = NewWriter()
		for i = 1, #probe do w:WriteDouble(probe[i]) end
		w:WriteShort(0); w:WriteShort(1); w:WriteShort(255); w:WriteShort(256); w:WriteShort(30000)
		w:WriteULong(0); w:WriteULong(1); w:WriteULong(65535); w:WriteULong(123456789); w:WriteULong(4000000000)
		w:WriteByte(0); w:WriteByte(1); w:WriteByte(127); w:WriteByte(255)
		w:Write("Adv\0Dupe\255\1\2 test")

		if w:GetString() ~= fileBytes then error("writer byte mismatch") end

		local r = NewReader(fileBytes)
		for i = 1, #probe do
			local v, e = r:ReadDouble(), probe[i]
			if e == e and v ~= e then error("reader value mismatch") end
		end
	end)
	pcall(file.Delete, "advdupe2_codec_selftest.txt")
	USE_MEMBUFFER = ok
	if SERVER then
		print("[AdvDupe2] In-memory codec buffer: " .. (ok and "ENABLED" or "DISABLED (file fallback)"))
	end
end

--[[
	Name:	GenerateDupeStamp
	Desc:	Generates an info table.
	Params:	<player> ply
	Return:	<table> stamp
]]
function AdvDupe2.GenerateDupeStamp(ply)
	local stamp = {}
	stamp.name = ply:GetName()
	stamp.time = os.date("%I:%M %p")
	stamp.date = os.date("%d %B %Y")
	stamp.timezone = os.date("%z")
	hook.Call("AdvDupe2_StampGenerated",GAMEMODE,stamp)
	return stamp
end

local function makeInfo(tbl)
	local info = ""
	for k, v in pairs(tbl) do
		info = concat{info,k,"\1",v,"\1"}
	end
	return info.."\2"
end

local AD2FF = "AD2F%s\n%s\n%s"

local tables, buff

local function noserializer() end

local enc = {}
for i = 1, 255 do enc[i] = noserializer end

local function isArray(tbl)
	local ret = true
	local m = 0

	for k, v in pairs(tbl) do
		m = m + 1
		if k ~= m or enc[TypeID(v)] == noserializer then
			ret = false
			break
		end
	end

	return ret
end

local function write(obj)
	enc[TypeID(obj)](obj)
end

local len, tables, tablesLookup

enc[TYPE_TABLE] = function(obj) --table
	if not tablesLookup[obj] then
		tables = tables + 1
		tablesLookup[obj] = tables
	else
		buff:WriteByte(247)
		buff:WriteShort(tablesLookup[obj])
		return
	end

	if isArray(obj) then
		buff:WriteByte(254)
		for i, v in pairs(obj) do
			write(v)
		end
	else
		buff:WriteByte(255)
		for k, v in pairs(obj) do
			if(enc[TypeID(k)] ~= noserializer and enc[TypeID(v)] ~= noserializer) then
				write(k)
				write(v)
			end
		end
	end
	buff:WriteByte(246)
end

enc[TYPE_BOOL] = function(obj) --boolean
	buff:WriteByte(obj and 253 or 252)
end

enc[TYPE_NUMBER] = function(obj) --number
	buff:WriteByte(251)
	buff:WriteDouble(obj)
end

enc[TYPE_VECTOR] = function(obj) --vector
	buff:WriteByte(250)
	buff:WriteDouble(obj.x)
	buff:WriteDouble(obj.y)
	buff:WriteDouble(obj.z)
end

enc[TYPE_ANGLE] = function(obj) --angle
	buff:WriteByte(249)
	buff:WriteDouble(obj.p)
	buff:WriteDouble(obj.y)
	buff:WriteDouble(obj.r)
end

enc[TYPE_STRING] = function(obj) --string
	len = #obj
	if len < 246 then
		buff:WriteByte(len)
		buff:Write(obj)
	else
		buff:WriteByte(248)
		buff:WriteULong(len)
		buff:Write(obj)
	end
end

local function error_nodeserializer()
	buff:Seek(buff:Tell()-1)
	error(format("Couldn't find deserializer for type {typeid:%d}!", buff:ReadByte()))
end

local reference = 0
local read4, read5

do --Version 4
	local dec = {}
	for i = 1, 255 do dec[i] = error_nodeserializer end

	local function read()
		local tt = buff:ReadByte()
		if not tt then
			error("Expected value, got EOF!")
		end
		if tt == 0 then
			return nil
		end
		return dec[tt]()
	end
	read4 = read

	dec[255] = function() --table
		local t = {}
		local k
		reference = reference + 1
		local ref = reference
		repeat
			k = read()
			if k ~= nil then
				t[k] = read()
			end
		until (k == nil)
		tables[ref] = t
		return t
	end

	dec[254] = function() --array
		local t = {}
		local k = 0
		local v
		reference = reference + 1
		local ref = reference
		repeat
			k = k + 1
			v = read()
			if(v ~= nil) then
				t[k] = v
			end

		until (v == nil)
		tables[ref] = t
		return t
	end

	dec[253] = function()
		return true
	end
	dec[252] = function()
		return false
	end
	dec[251] = function()
		return buff:ReadDouble()
	end
	dec[250] = function()
		return Vector(buff:ReadDouble(),buff:ReadDouble(),buff:ReadDouble())
	end
	dec[249] = function()
		return Angle(buff:ReadDouble(),buff:ReadDouble(),buff:ReadDouble())
	end
	dec[248] = function() --null-terminated string
		local start = buff:Tell()
		local slen = 0

		while buff:ReadByte() ~= 0 do
			slen = slen + 1
		end

		buff:Seek(start)

		local retv = buff:Read(slen)
		if(not retv) then retv="" end
		buff:ReadByte()

		return retv
	end
	dec[247] = function() --table reference
		reference = reference + 1
		return tables[buff:ReadShort()]
	end

	for i = 1, 246 do dec[i] = function() return buff:Read(i) end end
end

do --Version 5
	local dec = {}
	for i = 1, 255 do dec[i] = error_nodeserializer end

	local function read()
		local tt = buff:ReadByte()
		if not tt then
			error("Expected value, got EOF!")
		end
		return dec[tt]()
	end
	read5 = read

	dec[255] = function() --table
		local t = {}
		reference = reference + 1
		tables[reference] = t

		for k in read do
			t[k] = read()
		end

		return t
	end

	dec[254] = function() --array
		local t = {}
		reference = reference + 1
		tables[reference] = t

		local k = 1
		for v in read do
			t[k] = v
			k = k + 1
		end

		return t
	end

	dec[253] = function()
		return true
	end
	dec[252] = function()
		return false
	end
	dec[251] = function()
		return buff:ReadDouble()
	end
	dec[250] = function()
		return Vector(buff:ReadDouble(),buff:ReadDouble(),buff:ReadDouble())
	end
	dec[249] = function()
		return Angle(buff:ReadDouble(),buff:ReadDouble(),buff:ReadDouble())
	end
	dec[248] = function() -- Length>246 string
		local slen = buff:ReadULong()
		local retv = buff:Read(slen)
		if(not retv) then retv = "" end
		return retv
	end
	dec[247] = function() --table reference
		return tables[buff:ReadShort()]
	end
	dec[246] = function() --nil
		return
	end

	for i = 1, 245 do dec[i] = function() return buff:Read(i) end end

	dec[0] = function() return "" end
end

local function serialize(tbl)
	tables = 0
	tablesLookup = {}

	if USE_MEMBUFFER then
		buff = NewWriter()
		write(tbl)
		return buff:GetString()
	end

	buff = file.Open("ad2temp.txt", "wb", "DATA")
	if not buff then error("Failed to open file data/ad2temp.txt for writing!") end
	write(tbl)
	buff:Close()

	buff = file.Open("ad2temp.txt","rb","DATA")
	if not buff then error("Failed to open file data/ad2temp.txt for reading!") end
	local ret = buff:Read(buff:Size())
	buff:Close()
	return ret
end


local function deserialize(str, read)

	if(str == nil) then
		error("File could not be decompressed!")
		return {}
	end

	tables = {}
	reference = 0

	if USE_MEMBUFFER then
		buff = NewReader(str)
		local success, tbl = pcall(read)
		if success then
			return tbl
		else
			error(tbl)
		end
	end

	buff = file.Open("ad2temp.txt","wb","DATA")
	if not buff then error("Failed to open file data/ad2temp.txt for writing!") end
	buff:Write(str)
	buff:Flush()
	buff:Close()

	buff = file.Open("ad2temp.txt","rb", "DATA")
	if not buff then error("Failed to open file data/ad2temp.txt for reading!") end
	local success, tbl = pcall(read)
	buff:Close()

	if success then
		return tbl
	else
		error(tbl)
	end
end

--[[
	Name:	Encode
	Desc:	Generates the string for a dupe file with the given data.
	Params:	<table> dupe, <table> info, <function> callback, <...> args
	Return:	runs callback(<string> encoded_dupe, <...> args)
]]
function AdvDupe2.Encode(dupe, info, callback, ...)
	local encodedTable = compress(serialize(dupe))
	info.check = "\r\n\t\n"
	info.size = #encodedTable

	callback(AD2FF:format(char(REVISION), makeInfo(info), encodedTable),...)
end

--seperates the header and body and converts the header to a table
local function getInfo(str)
	local last = str:find("\2")
	if not last then
		error("Attempt to read AD2 file with malformed info block!")
	end
	local info = {}
	local ss = str:sub(1, last - 1)
	for k, v in ss:gmatch("(.-)\1(.-)\1") do
		info[k] = v
	end

	if info.check ~= "\r\n\t\n" then
		if info.check == "\10\9\10" then
			error("Detected AD2 file corrupted in file transfer (newlines homogenized)(when using FTP, transfer AD2 files in image/binary mode, not ASCII/text mode)!")
		else
			error("Attempt to read AD2 file with malformed info block!")
		end
	end
	return info, str:sub(last+2)
end

--decoders for individual versions go here
local versions = {}

versions[1] = AdvDupe2.LegacyDecoders[1]
versions[2] = AdvDupe2.LegacyDecoders[2]

versions[3] = function(encodedDupe)
	encodedDupe = encodedDupe:Replace("\r\r\n\t\r\n", "\t\t\t\t")
	encodedDupe = encodedDupe:Replace("\r\n\t\n", "\t\t\t\t")
	encodedDupe = encodedDupe:Replace("\r\n", "\n")
	encodedDupe = encodedDupe:Replace("\t\t\t\t", "\r\n\t\n")
	return versions[4](encodedDupe)
end

versions[4] = function(encodedDupe)
	local info, dupestring = getInfo(encodedDupe:sub(7))
	return deserialize(decompress(dupestring, AdvDupe2.MaxDupeSize), read4), info
end

versions[5] = function(encodedDupe)
	local info, dupestring = getInfo(encodedDupe:sub(7))
	return deserialize(decompress(dupestring, AdvDupe2.MaxDupeSize), read5), info
end

function AdvDupe2.CheckValidDupe(dupe, info)
	if not dupe.HeadEnt then return false, "Missing HeadEnt table" end
	if not dupe.Entities then return false, "Missing Entities table" end
	if not dupe.Constraints then return false, "Missing Constraints table" end
	if not dupe.HeadEnt.Z then return false, "Missing HeadEnt.Z" end
	if not dupe.HeadEnt.Pos then return false, "Missing HeadEnt.Pos" end
	if not dupe.HeadEnt.Index then return false, "Missing HeadEnt.Index" end
	if not dupe.Entities[dupe.HeadEnt.Index] then return false, "Missing HeadEnt index ["..dupe.HeadEnt.Index.."] from Entities table" end
	for key, data in pairs(dupe.Entities) do
		if not data.PhysicsObjects then return false, "Missing PhysicsObject table from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
		if not data.PhysicsObjects[0] then return false, "Missing PhysicsObject[0] table from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
		if info.ad1 then -- Advanced Duplicator 1
			if not data.PhysicsObjects[0].LocalPos then return false, "Missing PhysicsObject[0].LocalPos from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
			if not data.PhysicsObjects[0].LocalAngle then return false, "Missing PhysicsObject[0].LocalAngle from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
		else -- Advanced Duplicator 2
			if not data.PhysicsObjects[0].Pos then return false, "Missing PhysicsObject[0].Pos from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
			if not data.PhysicsObjects[0].Angle then return false, "Missing PhysicsObject[0].Angle from Entity ["..key.."]["..data.Class.."]["..data.Model.."]" end
		end
	end
	return true, dupe
end

--[[
	Name:	Decode
	Desc:	Generates the table for a dupe from the given string. Inverse of Encode
	Params:	<string> encodedDupe, <function> callback, <...> args
	Return:	runs callback(<boolean> success, <table/string> tbl, <table> info)
]]
function AdvDupe2.Decode(encodedDupe)

	local sig, rev = encodedDupe:match("^(....)(.)")

	if not rev then
		return false, "Malformed dupe (wtf <5 chars long)!"
	end

	rev = rev:byte()

	if sig ~= "AD2F" then
		if sig == "[Inf" then --legacy support, ENGAGE (AD1 dupe detected)
			local success, tbl, info, moreinfo = pcall(AdvDupe2.LegacyDecoders[0], encodedDupe)

			if success then
				info.ad1 = true
				info.size = #encodedDupe
				info.revision = 0

				local index = tonumber(moreinfo.Head) or (istable(tbl.Entities) and next(tbl.Entities))
				if not index then return false, "Missing head index" end
				local pos
				if isstring(moreinfo.StartPos) then
					local spx,spy,spz = moreinfo.StartPos:match("^(.-),(.-),(.+)$")
					pos = Vector(tonumber(spx) or 0, tonumber(spy) or 0, tonumber(spz) or 0)
				else
					pos = Vector()
				end
				local z
				if isstring(moreinfo.HoldPos) then
					z = (tonumber(moreinfo.HoldPos:match("^.-,.-,(.+)$")) or 0)*-1
				else
					z = 0
				end
				tbl.HeadEnt = {
					Index = index,
					Pos = pos,
					Z = z
				}
			else
				ErrorNoHalt(tbl)
			end

			if success then
				success, tbl = AdvDupe2.CheckValidDupe(tbl, info)
			end

			return success, tbl, info, moreinfo
		else
			return false, "Unknown duplication format!"
		end
	elseif rev > REVISION then
		return false, format("Newer codec needed. (have rev %u, need rev %u) Update Advdupe2.",REVISION,rev)
	elseif rev < 1 then
		return false, format("Attempt to use an invalid format revision (rev %d)!", rev)
	else
		local success, tbl, info = pcall(versions[rev], encodedDupe)

		if success then
			success, tbl = AdvDupe2.CheckValidDupe(tbl, info)
		end
		if success then
			info.revision = rev
		end

		return success, tbl, info
	end
end

if CLIENT then

	concommand.Add("advdupe2_to_json", function(_,_,arg)
		if not arg[1] then print("Need AdvDupe2 file name argument!") return end
		local readFileName = "advdupe2/"..arg[1]
		local writeFileName = "advdupe2/"..string.StripExtension(arg[1])..".json"

		local readFile = file.Open(readFileName, "rb", "DATA")
		if not readFile then print("File could not be read or found! ("..readFileName..")") return end
		local readData = readFile:Read(readFile:Size())
		readFile:Close()
		local ok, tbl = AdvDupe2.Decode(readData)
		local writeFile = file.Open(writeFileName, "wb", "DATA")
		if not writeFile then print("File could not be written! ("..writeFileName..")") return end
		writeFile:Write(util.TableToJSON(tbl))
		writeFile:Close()
		print("File written! ("..writeFileName..")")
	end)

	concommand.Add("advdupe2_from_json", function(_,_,arg)
		if not arg[1] then print("Need json file name argument!") return end
		local readFileName = "advdupe2/"..arg[1]
		local writeFileName = "advdupe2/"..string.StripExtension(arg[1])..".txt"

		local readFile = file.Open(readFileName, "rb", "DATA")
		if not readFile then print("File could not be read or found! ("..readFileName..")") return end
		local readData = readFile:Read(readFile:Size())
		readFile:Close()

		AdvDupe2.Encode(util.JSONToTable(readData), {}, function(data)
			local writeFile = file.Open(writeFileName, "wb", "DATA")
			if not writeFile then print("File could not be written! ("..writeFileName..")") return end
			writeFile:Write(data)
			writeFile:Close()
			print("File written! ("..writeFileName..")")
		end)
	end)

end


]=])
A("addons/opti_wks_adv2/lua/","advdupe2/sh_codec_legacy.lua",[=[
--[[
	Title: Adv. Dupe 2 Codec Legacy Support

	Desc: Facilitates opening of dupes from AD1 and earlier AD2 versions.

	Author: emspike

	Version: 2.0
]]

local pairs = pairs
local type = type
local tonumber = tonumber
local error = error
local Vector = Vector
local Angle = Angle
local format = string.format
local char = string.char
local byte = string.byte
local sub = string.sub
local gsub = string.gsub
local find = string.find
local gmatch = string.gmatch
local match = string.match
local concat = table.concat

--[[
	Name:	GenerateDupeStamp
	Desc:	Generates an info table.
	Params:	<player> ply
	Return:	<table> stamp
]]
function AdvDupe2.GenerateDupeStamp(ply)
	local stamp = {}
	stamp.name = ply:GetName()
	stamp.time = os.date("%I:%M %p")
	stamp.date = os.date("%d %B %Y")
	stamp.timezone = os.date("%z")
	hook.Call("AdvDupe2_StampGenerated",GAMEMODE,stamp)
	return stamp
end

local AD2FF = "AD2F%s\n%s\n%s"

local decode_types_v1, decode_types_v2
local tables = 0
local str,pos
local a,b,c,m,n,w,tblref

local function read_v2()
	local t = byte(str, pos+1)
	if t then
		local dt = decode_types_v2[t]
		if dt then
			pos = pos + 1
			return dt()
		else
			error(format("encountered invalid data type (%u)\n",t))
		end
	else
		error("expected value, got EOF\n")
	end
end

decode_types_v2 = {
	[1	] = function()
		error("expected value, got terminator\n")
	end,
	[2	] = function() -- table
		
		m = find(str, "\1", pos)
		if m then
			w = sub(str, pos+1, m-1)
			pos = m
		else
			error("expected table identifier, got EOF\n")
		end
		
		local t = {}
		tables[w] = t
		
		while true do
			if byte(str, pos+1) == 1 then
				pos = pos + 1
				return t
			else
				t[read_v2()] = read_v2()
			end
		end
	end,
	[3	] = function() -- array
		
		m = find(str, "\1", pos)
		if m then
			w = sub(str, pos+1, m-1)
			pos = m
		else
			error("expected table identifier, got EOF\n")
		end
		
		local t, i = {}, 1
		
		tables[w] = t
		
		while true do
			if byte(str,pos+1) == 1 then
				pos = pos+1
				return t
			else
				t[i] = read_v2()
				i = i + 1
			end
		end
	end,
	[4	] = function() -- false boolean
		return false
	end,
	[5	] = function() -- true boolean
		return true
	end,
	[6	] = function() -- number
		m = find(str, "\1", pos)
		if m then
			a = tonumber(sub(str, pos+1, m-1)) or 0
			pos = m
			return a
		else
			error("expected number, got EOF\n")
		end
	end,
	[7	] = function() -- string
		m = find(str,"\1",pos)
		if m then
			w = sub(str, pos+1, m-1)
			pos = m
			return w
		else
			error("expected string, got EOF\n")
		end
	end,
	[8	] = function() -- Vector
		m,n = find(str,".-\1.-\1.-\1", pos)
		if m then
			a,b,c = match(str,"^(.-)\1(.-)\1(.-)\1",pos+1)
			pos = n
			return Vector(tonumber(a), tonumber(b), tonumber(c))
		else
			error("expected vector, got EOF\n")
		end
	end,
	[9	] = function() -- Angle
		m,n = find(str, ".-\1.-\1.-\1", pos)
		if m then
			a,b,c = match(str, "^(.-)\1(.-)\1(.-)\1",pos+1)
			pos = n
			return Angle(tonumber(a), tonumber(b), tonumber(c))
		else
			error("expected angle, got EOF\n")
		end
	end,
	[10	] = function() -- Table Reference
		m = find(str,"\1",pos)
		if m then
			w = sub(str,pos+1,m-1)
			pos = m
		else
			error("expected table identifier, got EOF\n")
		end
		tblref = tables[w]
		
		if tblref then
			return tblref
		else
			error(format("table identifier %s points to nil\n", w))
		end
		
	end
}



local function read_v1()
	local t = byte(str,pos+1)
	if t then
		local dt = decode_types_v1[t]
		if dt then
			pos = pos + 1
			return dt()
		else
			error(format("encountered invalid data type (%u)\n",t))
		end
	else
		error("expected value, got EOF\n")
	end
end

decode_types_v1 = {
	[1	] = function()
		error("expected value, got terminator\n")
	end,
	[2	] = function() -- table
		local t = {}
		while true do
			if byte(str,pos+1) == 1 then
				pos = pos+1
				return t
			else
				t[read_v1()] = read_v1()
			end
		end
	end,
	[3	] = function() -- array
		local t, i = {}, 1
		while true do
			if byte(str,pos+1) == 1 then
				pos = pos+1
				return t
			else
				t[i] = read_v1()
				i = i + 1
			end
		end
	end,
	[4	] = function() -- false boolean
		return false
	end,
	[5	] = function() -- true boolean
		return true
	end,
	[6	] = function() -- number
		m = find(str,"\1",pos)
		if m then
			a = tonumber(sub(str,pos+1,m-1)) or 0
			pos = m
			return a
		else
			error("expected number, got EOF\n")
		end
	end,
	[7	] = function() -- string
		m = find(str,"\1",pos)
		if m then
			w = sub(str,pos+1,m-1)
			pos = m
			return w
		else
			error("expected string, got EOF\n")
		end
	end,
	[8	] = function() -- Vector
		m,n = find(str,".-\1.-\1.-\1",pos)
		if m then
			a,b,c = match(str,"^(.-)\1(.-)\1(.-)\1",pos+1)
			pos = n
			return Vector(tonumber(a), tonumber(b), tonumber(c))
		else
			error("expected vector, got EOF\n")
		end
	end,
	[9	] = function() -- Angle
		m,n = find(str,".-\1.-\1.-\1",pos)
		if m then
			a,b,c = match(str,"^(.-)\1(.-)\1(.-)\1",pos+1)
			pos = n
			return Angle(tonumber(a), tonumber(b), tonumber(c))
		else
			error("expected angle, got EOF\n")
		end
	end
}

local function deserialize_v1(data)
	str = data
	pos = 0
	tables = {}
	return read_v1()
end

local function deserialize_v2(data)
	str = data
	pos = 0
	tables = {}
	return read_v2()
end

local function lzwDecode(encoded)
	local dictionary_length = 256
	local dictionary = {}
	for i = 0, 255 do
		dictionary[i] = char(i)
	end
	
	local pos = 2
	local decompressed = {}
	local decompressed_length = 1
	
	local index = byte(encoded)
	local word = dictionary[index]
	
	decompressed[decompressed_length] = dictionary[index]
	
	local entry
	local encoded_length = #encoded
	local firstbyte --of an index
	while pos <= encoded_length do
		firstbyte = byte(encoded,pos)
		if firstbyte > 252 then --now we know it's a length indicator for a multibyte index
			index = 0
			firstbyte = 256 - firstbyte
			
			--[[if pos+firstbyte > encoded_length then	--will test for performance impact
				error("expected index got EOF")
			end]]
			
			for i = pos+firstbyte, pos+1, -1 do
				index = bit.bor(bit.lshift(index, 8), byte(encoded,i))
			end
			pos = pos + firstbyte + 1
		else
			index = firstbyte
			pos = pos + 1
		end
		entry = dictionary[index] or (word..sub(word,1,1))
		decompressed_length = decompressed_length + 1
		decompressed[decompressed_length] = entry
		dictionary[dictionary_length] = word..sub(entry,1,1)
		dictionary_length = dictionary_length + 1
		word = entry
	end
	return concat(decompressed)
end

--http://en.wikipedia.org/wiki/Huffman_coding#Decompression

local invcodes = {[2]={[0]="\254"},[5]={[22]="\1",[11]="\2"},[6]={[13]="\7",[35]="\6",[37]="\5",[58]="\3",[31]="\8",[9]="\13",[51]="\9",[55]="\10",[57]="\4",[59]="\15"},[7]={[1]="\14",[15]="\16",[87]="\31",[89]="\30",[62]="\26",[17]="\27",[97]="\19",[19]="\43",[10]="\12",[39]="\33",[41]="\24",[82]="\40",[3]="\32",[46]="\41",[47]="\38",[94]="\25",[65]="\23",[50]="\39",[26]="\11",[7]="\28",[33]="\18",[61]="\17",[25]="\42"},[8]={[111]="\101",[162]="\29",[2]="\34",[133]="\21",[142]="\36",[5]="\20",[21]="\37",[170]="\44",[130]="\22",[66]="\35"},[9]={[241]="\121",[361]="\104",[365]="\184",[125]="\227",[373]="\198",[253]="\117",[381]="\57",[270]="\49",[413]="\80",[290]="\47",[294]="\115",[38]="\112",[429]="\74",[433]="\0",[437]="\48",[158]="\183",[453]="\107",[166]="\111",[469]="\182",[477]="\241",[45]="\86",[489]="\69",[366]="\100",[497]="\61",[509]="\76",[49]="\53",[390]="\78",[279]="\196",[283]="\70",[414]="\98",[53]="\55",[422]="\109",[233]="\79",[349]="\89",[369]="\52",[14]="\105",[238]="\56",[319]="\162",[323]="\83",[327]="\63",[458]="\65",[335]="\231",[339]="\225",[337]="\114",[347]="\193",[493]="\139",[23]="\209",[359]="\250",[490]="\68",[42]="\54",[63]="\91",[286]="\97",[254]="\50",[510]="\108",[109]="\73",[67]="\103",[255]="\122",[69]="\170",[70]="\110",[407]="\176",[411]="\119",[110]="\120",[83]="\146",[149]="\163",[151]="\224",[85]="\51",[155]="\177",[79]="\251",[27]="\118",[447]="\159",[451]="\228",[455]="\175",[383]="\174",[463]="\243",[467]="\157",[173]="\210",[475]="\167",[177]="\84",[90]="\45",[487]="\206",[93]="\226",[495]="\245",[207]="\64",[127]="\147",[191]="\155",[511]="\153",[195]="\208",[197]="\85",[199]="\178",[181]="\82",[102]="\116",[103]="\71",[285]="\144",[105]="\102",[211]="\199",[213]="\123",[301]="\66",[305]="\46",[219]="\137",[81]="\67",[91]="\88",[157]="\130",[325]="\95",[29]="\58",[231]="\201",[117]="\99",[341]="\222",[237]="\77",[239]="\211",[71]="\223"},[10]={[710]="\149",[245]="\60",[742]="\172",[774]="\81",[134]="\151",[917]="\145",[274]="\216",[405]="\242",[146]="\194",[838]="\246",[298]="\248",[870]="\189",[1013]="\150",[894]="\190",[326]="\244",[330]="\166",[334]="\217",[465]="\179",[346]="\59",[354]="\180",[966]="\212",[974]="\143",[370]="\148",[998]="\154",[625]="\138",[382]="\161",[194]="\141",[198]="\126",[402]="\96",[206]="\185",[586]="\129",[721]="\187",[610]="\135",[618]="\181",[626]="\72",[226]="\62",[454]="\127",[658]="\113",[462]="\164",[234]="\214",[474]="\140",[242]="\106",[714]="\188",[730]="\87",[498]="\237",[746]="\125",[754]="\229",[786]="\128",[202]="\93",[18]="\255",[810]="\173",[846]="\131",[74]="\192",[842]="\142",[977]="\252",[858]="\235",[78]="\134",[874]="\234",[882]="\90",[646]="\92",[1006]="\160",[126]="\165",[914]="\221",[718]="\94",[738]="\238",[638]="\197",[482]="\230",[34]="\220",[962]="\133",[6]="\213",[706]="\219",[986]="\171",[994]="\233",[866]="\200",[1010]="\247",[98]="\169",[518]="\236",[494]="\207",[230]="\205",[542]="\191",[501]="\202",[530]="\203",[450]="\204",[209]="\158",[106]="\186",[590]="\136",[218]="\232",[733]="\124",[309]="\168",[221]="\152",[757]="\240",[113]="\215",[114]="\156",[362]="\239",[486]="\132",[358]="\249",[262]="\75",[30]="\218",[821]="\195",[546]="\253"}}

local function huffmanDecode(encoded)
	
	local h1,h2,h3 = byte(encoded, 1, 3)
	
	if (not h3) or (#encoded < 4) then
		error("invalid input")
	end
	
	local original_length = bit.bor(bit.lshift(h3,16), bit.lshift(h2,8), h1)
	local encoded_length = #encoded+1
	local decoded = {}
	local decoded_length = 0
	local buffer = 0
	local buffer_length = 0
	local code
	local code_len = 2
	local temp
	local pos = 4
	
	while decoded_length < original_length do
		if code_len <= buffer_length then
			temp = invcodes[code_len]
			code = bit.band(buffer, bit.lshift(1, code_len)-1)
			if temp and temp[code] then --most of the time temp is nil
				decoded_length = decoded_length + 1
				decoded[decoded_length] = temp[code]
				buffer = bit.rshift(buffer, code_len)
				buffer_length = buffer_length - code_len
				code_len = 2
			else
				code_len = code_len + 1
				if code_len > 10 then
					error("malformed code")
				end
			end
		else
			buffer = bit.bor(buffer, bit.lshift(byte(encoded, pos), buffer_length))
			buffer_length = buffer_length + 8
			pos = pos + 1
			if pos > encoded_length then
				error("malformed code")
			end
		end
	end
	
	return concat(decoded)
end

local function invEscapeSub(str)
	local escseq,body = match(str,"^(.-)\n(.-)$")
	
	if not escseq then error("invalid input") end
	
	return gsub(body,escseq,"\26")
end

local dictionary
local subtables

local function deserializeChunk(chunk)
	
	local ctype,val = byte(chunk),sub(chunk,3)
	
	if     ctype == 89 then return dictionary[ val ]
	elseif ctype == 86 then
		local a,b,c = match(val,"^(.-),(.-),(.+)$")
		return Vector( tonumber(a), tonumber(b), tonumber(c) )
	elseif ctype == 65 then
		local a,b,c = match(val,"^(.-),(.-),(.+)$")
		return Angle( tonumber(a), tonumber(b), tonumber(c) )
	elseif ctype == 84 then 
		local t = {}
		local tv = subtables[val]
		if not tv then
			tv = {}
			subtables[ val ] = tv
		end
		tv[#tv+1] = t
		return t
	elseif ctype == 78 then return tonumber(val)
	elseif ctype == 83 then return gsub(sub(val,2,-2),"�",";")
	elseif ctype == 66 then return val == "t"
	elseif ctype == 80 then return 1
	end
	
	error(format("AD1 deserialization failed: invalid chunk (%u:%s)",ctype,val))
	
end

local function deserializeAD1(dupestring)
	
	dupestring = dupestring:Replace("\r\n", "\n")
	local header, extraHeader, dupeBlock, dictBlock = dupestring:match("%[Info%]\n(.+)\n%[More Information%]\n(.+)\n%[Save%]\n(.+)\n%[Dict%]\n(.+)")
	
	if not header then
		error("unknown duplication format")
	end
	
	local info = {}
	for k,v in header:gmatch("([^\n:]+):([^\n]+)") do
		info[k] = v
	end
		
	local moreinfo = {}
	for k,v in extraHeader:gmatch("([^\n:]+):([^\n]+)") do
		moreinfo[k] = v
	end
	
	dictionary = {}
	for k,v in dictBlock:gmatch("(.-):\"(.-)\"\n") do
		dictionary[k] = v
	end

	local dupe = {}
	for key,block in dupeBlock:gmatch("([^\n:]+):([^\n]+)") do
		
		local tables = {}
		subtables = {}
		local head
		
		for id,chunk in block:gmatch('(%w+){(.-)}') do
			
			--check if this table is the trunk
			if byte(id) == 72 then
				id = sub(id,2)
				head = id
			end
			
			tables[id] = {}
			
			for kv in gmatch(chunk,'[^;]+') do
				
				local k,v = match(kv,'(.-)=(.+)')
				
				if k then
					k = deserializeChunk( k )
					v = deserializeChunk( v )
					
					tables[id][k] = v
				else
					v = deserializeChunk( kv )
					local tid = tables[id]
					tid[#tid+1]=v
				end
				
			end
		end
		
		--Restore table references
		for id,tbls in pairs( subtables ) do
			for _,tbl in pairs( tbls ) do
				if not tables[id] then error("attempt to reference a nonexistent table") end
				for k,v in pairs(tables[id]) do
					tbl[k] = v
				end
			end
		end
		
		dupe[key] = tables[ head ]
		
	end
	
	return dupe, info, moreinfo
	
end

--seperates the header and body and converts the header to a table
local function getInfo(str)
	local last = str:find("\2")
	if not last then
		error("attempt to read AD2 file with malformed info block error 1")
	end
	local info = {}
	local ss = str:sub(1,last-1)
	for k,v in ss:gmatch("(.-)\1(.-)\1") do
		info[k] = v
	end
	if info.check ~= "\r\n\t\n" then
		if info.check == "\10\9\10" then
			error("detected AD2 file corrupted in file transfer (newlines homogenized)(when using FTP, transfer AD2 files in image/binary mode, not ASCII/text mode)")
		else
			error("attempt to read AD2 file with malformed info block error 2")
		end
	end
	return info, str:sub(last+2)
end

--decoders for individual versions go here
local versions = {}

versions[2] = function(encodedDupe)
	encodedDupe = encodedDupe:Replace("\r\r\n\t\r\n", "\t\t\t\t")
	encodedDupe = encodedDupe:Replace("\r\n\t\n", "\t\t\t\t")
	encodedDupe = encodedDupe:Replace("\r\n", "\n")
	encodedDupe = encodedDupe:Replace("\t\t\t\t", "\r\n\t\n")
	local info, dupestring = getInfo(encodedDupe:sub(7))
	return deserialize_v2(
				lzwDecode(
					huffmanDecode(
						invEscapeSub(dupestring)
					)
				)
			), info
end

versions[1] = function(encodedDupe)
	encodedDupe = encodedDupe:Replace("\r\r\n\t\r\n", "\t\t\t\t")
	encodedDupe = encodedDupe:Replace("\r\n\t\n", "\t\t\t\t")
	encodedDupe = encodedDupe:Replace("\r\n", "\n")
	encodedDupe = encodedDupe:Replace("\t\t\t\t", "\r\n\t\n")
	local info, dupestring = getInfo(encodedDupe:sub(7))
	return deserialize_v1(
				lzwDecode(
					huffmanDecode(
						invEscapeSub(dupestring)
					)
				)
			), info
end

versions[0] = deserializeAD1

AdvDupe2.LegacyDecoders = versions]=])
A("addons/opti_wks_television/lua/","mediaplayer/cl_idlescreen.lua",[=[
local DefaultIdlescreen = [[
<!doctype html>
<html lang="fr">
<head>
	<meta charset="utf-8">
	<title>MediaPlayer Idlescreen</title>
	<style type="text/css">
	html, body {
		margin: 0;
		padding: 0;
		width: 100%%;
		height: 100%%;
	}
	html {
		background: #fff;
	}
	body {
		overflow: hidden;
		display: -webkit-box;
		display: -moz-box;
		display: box;
		-webkit-box-orient: horizontal;
		-moz-box-orient: horizontal;
		-box-orient: horizontal;
		-webkit-box-pack: center;
		-webkit-box-align: center;
		background: -webkit-radial-gradient(center, ellipse cover,
			transparent 0%%, rgba(0, 0, 0, 0.7) 100%%);
	}
	h1 {
		margin: 0;
		padding: 0;
	}
	.background {
		position: absolute;
		display: block;
		width: 100%%;
		z-index: -1;
		-webkit-filter: blur(8px);
		-webkit-transform: scale(1.2);
		opacity: 0.66;
	}
	.content {
		color: rgba(255, 255, 255, 0.66);
		font-family: sans-serif;
		font-size: 1.5em;
		text-align: center;
		-webkit-box-flex: 1;
		-moz-box-flex: 1;
		box-flex: 1;
	}

	.metastream {
		display: block;
		max-width: 80%%;
		font-size: 18pt;
		font-weight: bold;
		margin: 20px auto 0 auto;
		padding: 16px 24px;
		text-align: center;
		text-decoration: none;
		color: white;
		line-height: 28pt;
		letter-spacing: 0.5px;
		text-shadow: 1px 1px 1px rgba(0,0,0,0.2);
		border-radius: 4px;
		background: -webkit-linear-gradient(
			-20deg,
			#20202f 0%%,
			#273550 40%%,
			#416081 100%%
		);
	}
	.metastream-link {
		color: #f98673;
		text-decoration: underline;
	}
	</style>
</head>
<body>
	<img src="asset://mapimage/gm_construct" class="background">
	<div class="content">
		<h1>Aucune vidéo en cours</h1>
		<p>Appuie sur la touche %s pour ouvrir le menu de la télévision.</p>

		<div class="metastream" style="display: none">
			Hey Media Player fans! The creator of this mod is making something new.
			Check out <span class="metastream-link">getmetastream.com</span>!
		</div>
	</div>
</body>
</html>
]]

local function GetIdlescreenHTML()
	local contextMenuBind = input.LookupBinding( "+menu_context" ) or "C"
	contextMenuBind = contextMenuBind:upper()
	return DefaultIdlescreen:format( contextMenuBind )
end

function MediaPlayer.GetIdlescreen()

	-- Client 32 bits : pas de navigateur d'écran de veille (cf. DrawIdlescreen)
	if SunsetUI and SunsetUI.UseLua() then return end

	if not MediaPlayer._idlescreen then
		local browser = vgui.Create( "DMediaPlayerHTML" )
		browser:SetPaintedManually(true)
		browser:SetKeyBoardInputEnabled(false)
		browser:SetMouseInputEnabled(false)
		browser:SetPos(0,0)

		local resolution = MediaPlayer.Resolution()
		browser:SetSize( resolution * 16/9, resolution )

		-- TODO: set proper browser size

		MediaPlayer._idlescreen = browser

		local setup = hook.Run( "MediaPlayerSetupIdlescreen", browser )
		if not setup then
			MediaPlayer._idlescreen:SetHTML( GetIdlescreenHTML() )
		end
	end

	return MediaPlayer._idlescreen

end
]=])
A("addons/opti_wks_television/lua/","mediaplayer/cl_init.lua",[=[
if MediaPlayer then
	-- TODO: compare versions?
	if MediaPlayer.__refresh then
		MediaPlayer.__refresh = nil
	else
		return -- MediaPlayer has already been registered
	end
end

include "controls/dmediaplayerhtml.lua"
include "controls/dhtmlcontrols.lua"
include "controls/dmediaplayerrequest.lua"
include "shared.lua"
include "cl_requests.lua"
include "cl_idlescreen.lua"
include "cl_screen.lua"

function MediaPlayer.Volume( volume )

	local cur = MediaPlayer.Cvars.Volume:GetFloat()

	if volume then

		-- Normalize volume
		volume = volume > 1 and volume/100 or volume

		-- Set volume convar
		RunConsoleCommand( "mediaplayer_volume", volume )

		-- Apply volume to all media players
		for _, mp in pairs( MediaPlayer.List ) do
			if mp:IsPlaying() then
				local media = mp:CurrentMedia()
				if media then
					media:Volume( volume )
				end
			end
		end

		hook.Run( MP.EVENTS.VOLUME_CHANGED, volume, cur )

		cur = volume

	end

	return cur

end

local muted = false
local previousVolume
function MediaPlayer.ToggleMute()
	if not muted then
		previousVolume = MediaPlayer.Volume()
	end

	local vol = muted and previousVolume or 0
	MediaPlayer.Volume( vol )
	muted = not muted
end

function MediaPlayer.Resolution( resolution )

	if resolution then
		resolution = math.Clamp( resolution, 16, 4096 )
		RunConsoleCommand( "mediaplayer_resolution", resolution )
	end

	return MediaPlayer.Cvars.Resolution:GetFloat()

end


--[[---------------------------------------------------------
	Utility functions
-----------------------------------------------------------]]

local FullscreenCvar = MediaPlayer.Cvars.Fullscreen

function MediaPlayer.SetBrowserSize( browser, w, h )

	local fullscreen = FullscreenCvar:GetBool()

	if fullscreen then
		w, h = ScrW(), ScrH()
	end

	browser:SetSize( w, h, fullscreen )

end

function MediaPlayer.OpenRequestMenu( mp )

	if ValidPanel(MediaPlayer._RequestMenu) then
		return
	end

	-- Réservé aux VIP / staff : pop-up de refus pour les autres
	if MediaPlayer.PlayerCanRequest and not MediaPlayer.PlayerCanRequest( LocalPlayer() ) then
		MediaPlayer.ShowAccessDenied( "Tu dois être VIP pour mettre une vidéo." )
		return
	end

	mp = MediaPlayer.GetByObject( mp )

	if not mp then
		Error( "MediaPlayer.OpenRequestMenu: Invalid media player.\n" )
		return
	end

	local req = vgui.Create( "MPRequestFrame" )
	req:SetMediaPlayer( mp )
	req:MakePopup()
	req:Center()

	req.OnClose = function()
		MediaPlayer._RequestMenu = nil
	end

	MediaPlayer._RequestMenu = req

end

function MediaPlayer.MenuRequest( url )

	local menu = MediaPlayer._RequestMenu

	if not ValidPanel(menu) then
		return
	end

	local mp = menu:GetMediaPlayer()

	menu:Close()

	MediaPlayer.Request( mp, url )

end


--[[---------------------------------------------------------
	Fonts
-----------------------------------------------------------]]

local common = {
	-- font		= "Open Sans Condensed",
	-- font		= "Oswald",
	font		= "Clear Sans Medium",
	antialias	= true,
	weight		= 400
}

surface.CreateFont( "MediaTitle", table.Merge(common, { size = 72 }) )
surface.CreateFont( "MediaRequestButton", table.Merge(common, { size = 26 }) )
]=])
A("addons/opti_wks_television/lua/","mediaplayer/cl_requests.lua",[=[
local function GetMediaPlayerId( obj )
	local mpId

	-- Determine mp parameter type and get the associated ID.
	if isentity(obj) and obj.IsMediaPlayerEntity then
		mpId = obj:GetMediaPlayerID()
	-- elseif isentity(obj) and IsValid( obj:GetMediaPlayer() ) then
	-- 	local mp = mp:GetMediaPlayer()
	-- 	mpId = mp:GetId()
	elseif istable(obj) and obj.IsMediaPlayer then
		mpId = obj:GetId()
	elseif isstring(obj) then
		mpId = obj
	else
		return false -- Invalid parameters
	end

	return mpId
end

---
-- Request to begin listening to a media player.
--
-- @param Entity|Table|String	Media player reference.
--
function MediaPlayer.RequestListen( obj )

	local mpId = GetMediaPlayerId(obj)
	if not mpId then return end

	net.Start( "MEDIAPLAYER.RequestListen" )
		net.WriteString( mpId )
	net.SendToServer()

end

---
-- Request mediaplayer update.
--
-- @param Entity|Table|String	Media player reference.
--
function MediaPlayer.RequestUpdate( obj )

	local mpId = GetMediaPlayerId(obj)
	if not mpId then return end

	net.Start( "MEDIAPLAYER.RequestUpdate" )
		net.WriteString( mpId )
	net.SendToServer()

end

---
-- Request a URL to be played on the given media player.
--
-- @param Entity|Table|String	Media player reference.
-- @param String				Requested media URL.
--
function MediaPlayer.Request( obj, url )

	local mpId = GetMediaPlayerId( obj )
	if not mpId then return end

	if MediaPlayer.DEBUG then
		print("MEDIAPLAYER.Request:", url, mpId)
	end

	local mp = MediaPlayer.GetById( mpId )

	local allowWebpage = MediaPlayer.Cvars.AllowWebpages:GetBool()

	-- Verify valid URL as to not waste time networking
	if not MediaPlayer.ValidUrl( url ) and not allowWebpage then
		LocalPlayer():ChatPrint("L'URL demandée est invalide.")
		return false
	end

	local media = MediaPlayer.GetMediaForUrl( url, allowWebpage )

	local function request( err )
		if err then
			-- TODO: don't use chatprint to notify the user
			LocalPlayer():ChatPrint( "Échec de la demande : " .. err )
			return
		end

		if not IsValid( mp ) then
			-- media player may have been removed before we could finish the
			-- async prerequest action
			return
		end

		net.Start( "MEDIAPLAYER.RequestMedia" )
			net.WriteString( mpId )
			net.WriteString( url )
			media:NetWriteRequest() -- send any additional data
		net.SendToServer()

		if MediaPlayer.DEBUG then
			print("MEDIAPLAYER.Request sent to server")
		end
	end

	-- Prepare any data prior to requesting if necessary
	if media.PrefetchMetadata then
		media:PreRequest(request) -- async
	else
		request() -- sync
	end

end

function MediaPlayer.Pause( mp )

	local mpId = GetMediaPlayerId( mp )
	if not mpId then return end

	net.Start( "MEDIAPLAYER.RequestPause" )
		net.WriteString( mpId )
	net.SendToServer()

end

function MediaPlayer.Skip( mp )

	local mpId = GetMediaPlayerId( mp )
	if not mpId then return end

	net.Start( "MEDIAPLAYER.RequestSkip" )
		net.WriteString( mpId )
	net.SendToServer()

end

---
-- Demande de passer la vidéo par vote. Côté serveur, le staff passe
-- directement la vidéo ; les autres ajoutent/retirent leur vote.
--
-- @param Entity|Table|String	Media player reference.
--
function MediaPlayer.RequestVoteskip( mp )

	local mpId = GetMediaPlayerId( mp )
	if not mpId then return end

	net.Start( "MEDIAPLAYER.RequestVoteskip" )
		net.WriteString( mpId )
	net.SendToServer()

end

---
-- Seek to a specific time in the current media.
--
-- @param Entity|Table|String	Media player reference.
-- @param String				Seek time; HH:MM:SS
--
function MediaPlayer.Seek( mp, time )

	local mpId = GetMediaPlayerId( mp )
	if not mpId then return end

	-- always convert to time in seconds before sending
	if type(time) == 'string' then
		time = MediaPlayerUtils.ParseHHMMSS(time) or 0
	end

	net.Start( "MEDIAPLAYER.RequestSeek" )
		net.WriteString( mpId )
		net.WriteInt( time, 32 )
	net.SendToServer()

end

---
-- Remove the given media.
--
-- @param Entity|Table|String	Media player reference.
-- @param String				Media unique ID.
--
function MediaPlayer.RequestRemove( mp, mediaUID )

	local mpId = GetMediaPlayerId( mp )
	if not mpId then return end

	net.Start( "MEDIAPLAYER.RequestRemove" )
		net.WriteString( mpId )
		net.WriteString( mediaUID )
	net.SendToServer()

end

---
-- Joue immédiatement une vidéo de la file (staff/admin).
--
-- @param Entity|Table|String	Media player reference.
-- @param String				Media unique ID.
--
function MediaPlayer.RequestPlay( mp, mediaUID )

	local mpId = GetMediaPlayerId( mp )
	if not mpId then return end

	net.Start( "MEDIAPLAYER.RequestPlay" )
		net.WriteString( mpId )
		net.WriteString( mediaUID )
	net.SendToServer()

end

function MediaPlayer.RequestRepeat( mp )

	local mpId = GetMediaPlayerId( mp )
	if not mpId then return end

	net.Start( "MEDIAPLAYER.RequestRepeat" )
		net.WriteString( mpId )
	net.SendToServer()

end

function MediaPlayer.RequestShuffle( mp )

	local mpId = GetMediaPlayerId( mp )
	if not mpId then return end

	net.Start( "MEDIAPLAYER.RequestShuffle" )
		net.WriteString( mpId )
	net.SendToServer()

end

function MediaPlayer.RequestLock( mp )

	local mpId = GetMediaPlayerId( mp )
	if not mpId then return end

	net.Start( "MEDIAPLAYER.RequestLock" )
		net.WriteString( mpId )
	net.SendToServer()

end
]=])
A("addons/opti_wks_television/lua/","mediaplayer/cl_screen.lua",[=[
--[[---------------------------------------------------------
	Pass mouse clicks into media player browser
-----------------------------------------------------------]]

local MAX_SCREEN_DISTANCE = 1000

local function getScreenPos( ent, aimVector )
	local w, h, pos, ang = ent:GetMediaPlayerPosition()
	local eyePos = LocalPlayer():EyePos()

	if pos:Distance( eyePos ) > MAX_SCREEN_DISTANCE then
		return
	end

	local screenNormal = ang:Up()

	if screenNormal:Dot( aimVector ) > 0 then
		return -- prevent clicks from behind the screen
	end

	local hitPos = util.IntersectRayWithPlane(
		eyePos,
		aimVector,
		pos,
		screenNormal
	)

	if not hitPos then
		return
	end

	if MediaPlayer.DEBUG then
		debugoverlay.Cross( hitPos, 1, 60 )
	end

	local localPos = WorldToLocal( pos, ang, hitPos, ang )
	local x, y = -localPos.x, localPos.y

	if ( x < 0 or x > w ) or ( y < 0 or y > h ) then
		return -- out of screen bounds
	end

	return x / w, y / h
end

function MediaPlayer.DispatchScreenTrace( func, aimVector )
	if type(func) ~= "function" then return end
	if not aimVector then
		aimVector = LocalPlayer():GetAimVector()
	end

	for name, mp in pairs( MediaPlayer.List ) do
		local ent = mp.Entity
		if IsValid( mp ) and IsValid( ent ) and not ent:IsDormant() then
			local x, y = getScreenPos( ent, aimVector )
			if x and y then
				func(mp, x, y)
			end
		end
	end
end

local function mpMouseReleased( mp, x, y )
	mp:OnMousePressed(x, y)
end

local function mousePressed( mouseCode, aimVector )
	if mouseCode ~= MOUSE_LEFT then
		return
	end

	MediaPlayer.DispatchScreenTrace( mpMouseReleased, aimVector )
end
hook.Add( "GUIMouseReleased", "MediaPlayer.ScreenIntersect", mousePressed )


--[[---------------------------------------------------------
	Pass mouse scrolling into media player browser
-----------------------------------------------------------]]

local mouseScroll = MediaPlayerUtils.Throttle(function( dt )
	MediaPlayer.DispatchScreenTrace(function(mp)
		mp:OnMouseWheeled(dt)
	end, aimVector)
end, 0.01, { trailing = false })

hook.Add( "ContextMenuCreated", "MediaPlayer.Scroll", function( contextMenu )
	if contextMenu.OnMouseWheeled then return end
	contextMenu.OnMouseWheeled = function(panel, scrollDelta)
		mouseScroll(scrollDelta)
	end
end )

--[[
local function checkMouseScroll( ply, cmd )
	local scrollDelta = cmd:GetMouseWheel()
	if scrollDelta == 0 then return end
	mouseScroll(scrollDelta)
end
hook.Add( "StartCommand", "MediaPlayer.Scroll", checkMouseScroll )
]]

--[[---------------------------------------------------------
	Cliquer l'écran avec le clic gauche (attaque), arme en main,
	sans ouvrir le menu contextuel — utile pour cliquer "Skip Ad".

	Pour ne PAS bloquer le combat, ça ne se déclenche que si le
	viseur pointe DIRECTEMENT la TV (trace qui touche l'entité,
	rien entre le joueur et l'écran).
-----------------------------------------------------------]]

local ClickAttackCvar = CreateClientConVar( "mediaplayer_click_attack", "1", true, false,
	"Cliquer sur l'écran TV avec le clic gauche en visant directement la TV (ex: passer une pub)." )

local mpAttackClickHeld = false

hook.Add( "CreateMove", "MediaPlayer.ClickAttack", function( cmd )

	if not ClickAttackCvar:GetBool() then return end

	-- SUNSET PERF 22/12/2026 : rien a faire sans clic, ou sans aucune TV allumee
	if not cmd:KeyDown( IN_ATTACK ) or next( MediaPlayer.List ) == nil then
		mpAttackClickHeld = false
		return
	end

	local ply = LocalPlayer()
	if not ( IsValid(ply) and ply:Alive() ) then
		mpAttackClickHeld = false
		return
	end

	-- Quand le curseur est déjà visible (menu contextuel), c'est l'autre
	-- système (GUIMouseReleased) qui gère le clic.
	if vgui.CursorVisible() then
		mpAttackClickHeld = false
		return
	end

	-- La caméra (gmod_camera) cache le HUD : le clic-écran resterait bloqué
	-- (curseur figé, perso freeze). On l'exclut donc.
	local wep = ply:GetActiveWeapon()
	if IsValid(wep) and wep:GetClass() == "gmod_camera" then
		mpAttackClickHeld = false
		return
	end

	local aimVector = cmd:GetViewAngles():Forward()

	-- Trace depuis les yeux : on n'agit QUE si on vise directement une TV, pour
	-- ne jamais empêcher de tirer sur un joueur/prop devant l'écran.
	local tr = util.TraceLine( {
		start = ply:EyePos(),
		endpos = ply:EyePos() + aimVector * MAX_SCREEN_DISTANCE,
		filter = ply
	} )

	local ent = tr.Entity
	if not ( IsValid(ent) and ent.IsMediaPlayerEntity ) then
		mpAttackClickHeld = false
		return
	end

	local mp = ent:GetMediaPlayer()
	if not IsValid(mp) then
		mpAttackClickHeld = false
		return
	end

	local x, y = getScreenPos( ent, aimVector )
	if not x then
		mpAttackClickHeld = false
		return
	end

	-- Injecte le clic une seule fois par appui (pas à chaque frame maintenu)
	if not mpAttackClickHeld then
		mp:OnMousePressed( x, y )
		mpAttackClickHeld = true
	end

	-- Empêche l'arme de tirer quand on clique sur l'écran
	cmd:RemoveKey( IN_ATTACK )

end )


--[[---------------------------------------------------------
	Prevent weapons from firing while the context menu is
	open and the cursor is aiming at a screen.
-----------------------------------------------------------]]

local function isAimingAtScreen()
	local aimVector = LocalPlayer():GetAimVector()
	for name, mp in pairs( MediaPlayer.List ) do
		local ent = mp.Entity
		if IsValid( mp ) and IsValid( ent ) and not ent:IsDormant() then
			local x, y = getScreenPos( ent, aimVector )
			if x then
				return true
			end
		end
	end
end

local function preventWorldClicker()
	local ply = LocalPlayer()

	if not ply:IsWorldClicking() then return end

	local ent = ply:GetEyeTrace().Entity
	if not ( IsValid(ent) and ent.IsMediaPlayerEntity ) then return end

	if isAimingAtScreen() then
		return true
	end
end
hook.Add( "PreventScreenClicks", "MediaPlayer.PreventWorldClicker", preventWorldClicker )
]=])
A("addons/opti_wks_television/lua/","mediaplayer/config/client.lua",[=[
--[[----------------------------------------------------------------------------
	Media Player client configuration
------------------------------------------------------------------------------]]
MediaPlayer.SetConfig({

	---
	-- HTML content
	--
	html = {

		---
		-- Base URL where HTML content is located.
		-- @type String
		--
		base_url = "http://samuelmaddock.github.io/gm-mediaplayer/"

	},

	---
	-- Request menu
	--
	request = {

		---
		-- URL of the request menu.
		-- @type String
		--
		url = "http://samuelmaddock.github.io/gm-mediaplayer/request.html"

	}

})
]=])
A("addons/opti_wks_television/lua/","mediaplayer/controls/dhtmlcontrols.lua",[=[
--[[__                                       _
 / _| __ _  ___ ___ _ __  _   _ _ __   ___| |__
| |_ / _` |/ __/ _ \ '_ \| | | | '_ \ / __| '_ \
|  _| (_| | (_|  __/ |_) | |_| | | | | (__| | | |
|_|  \__,_|\___\___| .__/ \__,_|_| |_|\___|_| |_|
                   |_| 2010 --]]

--[[---------------------------------------------------------
	Browser controls
-----------------------------------------------------------]]

local urllib = url

local PANEL = {}

AccessorFunc( PANEL, "HomeURL", "HomeURL", FORCE_STRING )

function PANEL:Init()

	local ButtonSize = 32
	local Margins = 2
	local Spacing = 0

	self.BackButton = vgui.Create( "DIconButton", self )
	self.BackButton:SetIcon( "mp-back" )
	self.BackButton:SetSize( ButtonSize, ButtonSize )
	self.BackButton:Dock( LEFT )
	self.BackButton:DockMargin( Spacing*3, Margins, Spacing, Margins )
	self.BackButton.DoClick = function()
		self.BackButton:SetDisabled( true )
		self:HTMLBack()
		self.Cur = self.Cur - 1
		self.Navigating = true
	end

	self.ForwardButton = vgui.Create( "DIconButton", self )
	self.ForwardButton:SetIcon( "mp-forward" )
	self.ForwardButton:SetSize( ButtonSize, ButtonSize )
	self.ForwardButton:Dock( LEFT )
	self.ForwardButton:DockMargin( Spacing, Margins, Spacing, Margins )
	self.ForwardButton.DoClick = function()
		self.ForwardButton:SetDisabled( true )
		self:HTMLForward()
		self.Cur = self.Cur + 1
		self.Navigating = true
	end

	self.RefreshButton = vgui.Create( "MPRefreshButton", self )
	self.RefreshButton:SetSize( ButtonSize, ButtonSize )
	self.RefreshButton:Dock( LEFT )
	self.RefreshButton:DockMargin( Spacing, Margins, Spacing, Margins )
	self.RefreshButton.DoClick = function()
		self.RefreshButton:SetDisabled( true )
		self.Refreshing = true
		self.HTML:Refresh()
	end

	self.HomeButton = vgui.Create( "DIconButton", self )
	self.HomeButton:SetIcon( "mp-home" )
	self.HomeButton:SetSize( ButtonSize, ButtonSize )
	self.HomeButton:Dock( LEFT )
	self.HomeButton:DockMargin( Spacing, Margins, Spacing*3, Margins )
	self.HomeButton.DoClick = function()
		self.HTML:Stop()
		self.HTML:OpenURL( self:GetHomeURL() )
	end

	self.AddressBar = vgui.Create( "DTextEntry", self )
	self.AddressBar:Dock( FILL )
	self.AddressBar:DockMargin( Spacing, Margins * 3, Spacing, Margins * 3 )
	self.AddressBar.OnEnter = function()
		self.HTML:Stop()
		self.HTML:OpenURL( self.AddressBar:GetValue() )
	end

	local AddrSetText = self.AddressBar.SetText
	self.AddressBar.SetText = function (panel, text)
		AddrSetText( panel, urllib.unescape(text) )
	end

	self.RequestButton = vgui.Create( "MPRequestButton", self )
	self.RequestButton:SetDisabled( true )
	self.RequestButton:Dock( RIGHT )
	self.RequestButton:DockMargin( 8, 4, 8, 4 )
	self.RequestButton.DoClick = function()
		MediaPlayer.MenuRequest( self.HTML:GetURL() )
	end

	self:SetHeight( ButtonSize + Margins * 2 )

	self.NavStack = 0
	self.History = {}
	self.Cur = 1

	-- This is the default look, feel free to change it on your created control :)
	self:SetButtonColor( Color( 250, 250, 250, 200 ) )
	self.BorderSize = 4
	self.BackgroundColor = Color( 33, 33, 33, 255 )
	self:SetHomeURL( "http://www.google.com" )

end

function PANEL:SetHTML( html )

	self.HTML = html

	if ( html.URL ) then
		self:SetHomeURL( self.HTML.URL )
	end

	self.RefreshButton:SetHTML(html)
	self.AddressBar:SetText( self:GetHomeURL() )
	self:UpdateHistory( self:GetHomeURL() )

	local OnFinishLoading = self.HTML.OnFinishLoading
	self.HTML.OnFinishLoading = function( panel )

		local url = self.HTML:GetURL()

		self.AddressBar:SetText( url )
		self:FinishedLoading()

		if OnFinishLoading then
			OnFinishLoading( panel )
		end

	end

	local OnURLChanged = self.HTML.OnURLChanged
	self.HTML.OnURLChanged = function ( panel, url )

		self.AddressBar:SetText( url )
		self.NavStack = self.NavStack + 1
		self:StartedLoading()
		self:UpdateHistory( url )

		-- Check for valid URL
		local isValidUrl = MediaPlayer.ValidUrl( url )
		self.RequestButton:SetDisabled( not isValidUrl )

		if ( OnURLChanged ) then
			OnURLChanged( panel, url )
		end

	end

end

function PANEL:UpdateHistory( url )

	--print( "PANEL:UpdateHistory", url )
	self.Cur = math.Clamp( self.Cur, 1, table.Count( self.History ) )

	local top = self.History[self.Cur]

	-- Ignore page refresh
	if top == url then
		return
	end

	if ( self.Refreshing ) then

		self.Refreshing = false
		self.RefreshButton:SetDisabled( false )
		return

	end

	if ( self.Navigating ) then

		self.Navigating = false
		self:UpdateNavButtonStatus()
		return

	end

	-- We were back in the history queue, but now we're navigating
	-- So clear the front out so we can re-write history!!
	if ( self.Cur < table.Count( self.History ) ) then

		for i = self.Cur+1, table.Count( self.History ) do
			self.History[i] = nil
		end

	end

	self.Cur = table.insert( self.History, url )

	self:UpdateNavButtonStatus()

end

function PANEL:HTMLBack()
	if self.Cur <= 1 then return end
	self.Cur = self.Cur - 1
	self.HTML:OpenURL( self.History[ self.Cur ], true )
end

function PANEL:HTMLForward()
	if self.Cur == #self.History then return end
	self.Cur = self.Cur + 1
	self.HTML:OpenURL( self.History[ self.Cur ], true )
end

function PANEL:FinishedLoading()

	self.RefreshButton:SetDisabled( false )

end

function PANEL:StartedLoading()

	self.RefreshButton:SetDisabled( true )

end

function PANEL:UpdateNavButtonStatus()

	--print( self.Cur, table.Count( self.History ) )

	self.ForwardButton:SetDisabled( self.Cur >= table.Count( self.History ) )
	self.BackButton:SetDisabled( self.Cur == 1 )

end

function PANEL:SetButtonColor( col )

	self.BackButton:SetColor( col )
	self.ForwardButton:SetColor( col )
	self.RefreshButton:SetColor( col )
	self.HomeButton:SetColor( col )

end

function PANEL:Paint()

	draw.RoundedBoxEx( self.BorderSize, 0, 0, self:GetWide(), self:GetTall(), self.BackgroundColor, true, true, false, false )

end

derma.DefineControl( "MPHTMLControls", "", PANEL, "Panel" )


--[[---------------------------------------------------------
	Media request button
	Embedded inside of the browser controls.
-----------------------------------------------------------]]

local RequestButton = {}

-- RequestButton.DisabledColor = Color(189, 195, 199)
-- RequestButton.DepressedColor = Color(192, 57, 43)
RequestButton.HoverColor = Color(192, 57, 43)
RequestButton.DefaultColor = Color(231, 76, 60)
RequestButton.DisabledColor = RequestButton.DefaultColor
RequestButton.DepressedColor = RequestButton.DefaultColor

RequestButton.DefaultTextColor = Color(236, 236, 236)
RequestButton.DisabledTextColor = Color(158, 48, 36)

function RequestButton:Init()
	DButton.Init(self)

	local ButtonSize = 32

	self:SetSize( ButtonSize*8, ButtonSize )
	self:SetFont( "MediaRequestButton" )

	self:SetDisabled( true )
end

function RequestButton:SetDisabled( disabled )
	if disabled then
		self:SetText( "RECHERCHER UNE VIDÉO" )
	else
		self:SetText( "AJOUTER L'URL" )
	end

	DButton.SetDisabled( self, disabled )
end

function RequestButton:UpdateColours()
	if self:GetDisabled() then
		return self:SetTextStyleColor( self.DisabledTextColor )
	else
		return self:SetTextStyleColor( self.DefaultTextColor )
	end
end

function RequestButton:Paint( w, h )
	local col

	if self:GetDisabled() then
		col = self.DisabledColor
	elseif self.Depressed or self.m_bSelected then
		col = self.DepressedColor
	elseif self:IsHovered() then
		col = self.HoverColor
	else
		-- Pulse effect
		local h, s, v = ColorToHSV( self.DefaultColor )
		v = 0.7 + math.sin(RealTime() * 10) * 0.3

		col = HSVToColor(h,s,v)
	end

	draw.RoundedBox( 2, 0, 0, w, h, col )
end

derma.DefineControl( "MPRequestButton", "", RequestButton, "DButton" )


--[[---------------------------------------------------------
	Media refresh button
	Embedded inside of the browser controls.
-----------------------------------------------------------]]

local RefreshButton = {}

AccessorFunc( RefreshButton, "HTML", "HTML" )

function RefreshButton:Init()
	self.BaseClass.Init( self )
	self:SetIcon( "mp-refresh" )
	self:SetText( "" )
end

local Matrix = Matrix
local vecTranslate = Vector()
local angRotate = Angle()

function RefreshButton:Paint( w, h )

	if ValidPanel(self.HTML) and self.HTML:IsLoading() then
		local x, y = self:LocalToScreen(0,0)

		vecTranslate.x = x + w / 2
		vecTranslate.y = y + h / 2

		angRotate.y = RealTime() * 512

		local mat = Matrix()
		mat:Translate( vecTranslate )
		mat:Rotate( angRotate )
		mat:Translate( -vecTranslate )
		cam.PushModelMatrix( mat )
		self._PushedMatrix = true
	end

	self.BaseClass.Paint( self, w, h )

end

function RefreshButton:PaintOver()

	if self._PushedMatrix then
		cam.PopModelMatrix()
		self._PushedMatrix = nil
	end

end

derma.DefineControl( "MPRefreshButton", "", RefreshButton, "DIconButton" )
]=])
A("addons/opti_wks_television/lua/","mediaplayer/controls/dmediaplayerhtml.lua",[=[
--
-- DMediaPlayerHTML
--
-- Improves upon the Cinema HTML control by adding:
-- Window object callbacks, HTML and JS console filtering, URL polling,
-- simulated mouse clicks, and proper fullscreen resizing.
--
-- Cinema HTML control reference:
-- https://github.com/pixeltailgames/cinema/blob/master/cinema/gamemode/modules/scoreboard/controls/cl_html.lua
--

local PANEL = {}

DEFINE_BASECLASS( "Panel" )

local DEBUG = false

local JS_CallbackHack = [[(function(){
	var funcname = '%s';
	window[funcname] = function(){
		_gm[funcname].apply(_gm,arguments);
	}
})();]]

local FilterCVar = CreateClientConVar( "js_console_filter", 0, true, false )

local FILTER_ALL = 0
local FILTER_NONE = 1

--[[---------------------------------------------------------

-----------------------------------------------------------]]

function PANEL:Init()

	self.JS = {}
	self.Callbacks = {}
	self.MouseActions = {}

	self.URL = "data:text/html,"

	-- NB : la gestion des clics simulés (HandleMouseActions) est appelée depuis
	-- PANEL:Think (et non HUDPaint), car certaines armes (ex. gmod_camera)
	-- masquent le HUD : HUDPaint s'arrête alors et le curseur resterait bloqué.

end


function PANEL:OnDocumentReady( url )

	--
	-- Implement a console - because awesomium doesn't provide it for us anymore
	--
	local console_funcs = {'log','error','debug','warn','info'}
	for _, func in pairs(console_funcs) do
		self:AddFunction( "console", func, function(param)
			self:ConsoleMessage( param, func )
		end )
	end

	self:AddFunction( "gmod", "getUrl", function( url )
		self:SetURL( url )
	end )

end

function PANEL:Think()

	if self:IsLoading() then

		-- Call started loading
		if not self._loading then

			-- Get the page URL
			self:FetchPageURL()

			self._loading = true
			self:OnStartLoading()

		end

	else

		-- Call finished loading
		if self._loading then

			-- Get the page URL
			self:FetchPageURL()

			-- Hack to add window object callbacks
			if self.Callbacks.window then
				for funcname, callback in pairs(self.Callbacks.window) do
					self:RunJavascript( JS_CallbackHack:format(funcname) )
				end
			end

			self._loading = nil
			self:OnFinishLoading()

		end

		-- Run queued javascript
		if self.JS then
			for k, v in pairs( self.JS ) do
				self:RunJavascript( v )
			end
			self.JS = nil
		end

	end

	-- HACK: Poll page for URL change
	if not self._nextUrlPoll or self._nextUrlPoll < RealTime() then
		self:FetchPageURL()
		self._nextUrlPoll = RealTime() + 1
	end

	-- Clics simulés sur la page (skip pub) : piloté ici plutôt que dans HUDPaint
	-- pour que le nettoyage du curseur ait toujours lieu (HUD parfois masqué).
	self:HandleMouseActions()

end

function PANEL:FetchPageURL()
	local js = [[
		if (typeof gmod === 'object' && typeof gmod.getUrl === 'function') {
			gmod.getUrl(window.location.href);
		}
	]]
	self:RunJavascript(js)
end

function PANEL:GetURL()
	return self.URL
end

function PANEL:SetURL( url )
	local current = self.URL

	if current ~= url then
		self:OnURLChanged( url, current )
	end

	self.URL = url
end

function PANEL:OnURLChanged( new, old )
	if FilterCVar:GetInt() > FILTER_ALL then
		print( "URL Changed: " .. tostring(new) )
	end
end


--[[---------------------------------------------------------
	Awesomium Override Functions
-----------------------------------------------------------]]

function PANEL:SetSize( w, h, fullscreen )

	local keyboardEnabled = self:IsKeyboardInputEnabled()
	local mouseEnabled = self:IsMouseInputEnabled()

	if fullscreen then

		-- Cache fullscreen size
		local cw, ch = self:GetSize()
		self._OrigSize = { w = cw, h = ch }

		-- Render before the HUD
		self:ParentToHUD()

	elseif self._OrigSize then

		-- Restore cached size
		w = self._OrigSize.w
		h = self._OrigSize.h
		self._OrigSize = nil

		-- Reparent due to hud parented panels sometimes being inaccessible
		-- from Lua.
		self:SetParent( vgui.GetWorldPanel() )

	else
		self._OrigSize = nil
	end

	self:SetKeyBoardInputEnabled( keyboardEnabled )
	self:SetMouseInputEnabled( mouseEnabled )

	if not (w and h) then return end

	BaseClass.SetSize( self, w, h )

end

function PANEL:OpenURL( url )

	if DEBUG then
		print("DMediaPlayerHTML.OpenURL", url)
	end

	self:SetURL( url )

	BaseClass.OpenURL( self, url )

end

function PANEL:SetHTML( html )

	if DEBUG then
		print("DMediaPlayerHTML.SetHTML")
		print(html)
	end

	BaseClass.SetHTML( self, html )

end


--[[---------------------------------------------------------
	Window loading events
-----------------------------------------------------------]]

--
-- Called when the page begins loading
--
function PANEL:OnStartLoading()

end

--
-- Called when the page finishes loading all assets
--
function PANEL:OnFinishLoading()

end


--[[---------------------------------------------------------
	Lua => JavaScript queue

	This code only runs when the page is finished loading;
	this means all assets (images, CSS, etc.) must load first!
-----------------------------------------------------------]]

function PANEL:QueueJavascript( js )

	--
	-- Can skip using the queue if there's nothing else in it
	--
	if not ( self.JS or self:IsLoading() ) then
		return self:RunJavascript( js )
	end

	self.JS = self.JS or {}

	table.insert( self.JS, js )
	self:Think()

end

PANEL.QueueJavaScript = PANEL.QueueJavascript
PANEL.Call = PANEL.QueueJavascript


--[[---------------------------------------------------------
	Handle console logging from JavaScript
-----------------------------------------------------------]]

PANEL.ConsoleColors = {
	["default"]	= Color(255,160,255),
	["text"]	= Color(255,255,255),
	["error"]	= Color(235,57,65),
	["warn"]	= Color(227,181,23),
	["info"]	= Color(100,173,229),
}

function PANEL:ConsoleMessage( ... )

	local filterLevel = FilterCVar:GetInt()

	local args = {...}
	local msg = args[1]

	-- Signalement d'erreur de lecture YouTube (auto-skip des vidéos cassées)
	if isstring(msg) and msg:StartWith( "MPYTERROR" ) then
		if self._mpYouTube and self._mpYouTube.OnPlaybackError then
			self._mpYouTube:OnPlaybackError()
		end
		return
	end

	-- Three arguments are passed in if an error occured
	if #args == 3 and filterLevel > FILTER_ALL then

		local script = args[2]
		local linenum = args[3]
		local col = self.ConsoleColors.error

		local out = {
			"[JavaScript]",
			msg,
			",",
			script,
			":",
			linenum,
			"\n"
		}

		MsgC( col, table.concat(out, " ") )

	else

		if not isstring( msg ) then
			msg = "*js variable* (" .. type(msg) .. ": " .. tostring(msg) .. ")"
		end

		-- Run Lua from JavaScript console logging (POTENTIALLY HARMFUL!)
		--[[if msg:StartWith( "RUNLUA:" ) then
			local strLua = msg:sub( 8 )

			SELF = self
			RunString( strLua )
			SELF = nil

			return
		end]]

		-- Play a sound from JavaScript console logging
		if msg:StartWith( "PLAY:" ) then
			local soundpath = msg:sub( 7 )
			surface.PlaySound( soundpath )
			return
		end

		if filterLevel == FILTER_ALL then return end

		local func = args[2]

		-- Output console message with prefix
		local prefixColor = self.ConsoleColors.default
		local prefix = "[HTML"
		if func and func:len() > 0 and func ~= "log" then
			if self.ConsoleColors[func] then
				prefixColor = self.ConsoleColors[func]
			end
			prefix = prefix .. ":" .. func:upper()
		end
		prefix = prefix .. "] "

		MsgC( prefixColor, prefix )
		MsgC( self.ConsoleColors.text, msg, "\n" )

	end

end


--[[---------------------------------------------------------
	JavaScript callbacks
-----------------------------------------------------------]]

local JSObjects = {
	window	= "_gm",
	this	= "_gm",
	_gm		= "window"
}

--
-- Called by the engine when a callback function is called
--
function PANEL:OnCallback( obj, func, args )

	-- Hack for adding window callbacks
	obj = JSObjects[obj] or obj

	if not self.Callbacks[ obj ] then return end

	--
	-- Use AddFunction to add functions to this.
	--
	local f = self.Callbacks[ obj ][ func ]

	if ( f ) then
		return f( unpack( args ) )
	end

end

--
-- Add a function to Javascript
--
function PANEL:AddFunction( obj, funcname, func )

	-- Hack for adding window callbacks
	-- obj = JSObjects[obj] or obj

	if obj == "this" then
		obj = "window"
	end

	-- Create the `object` if it doesn't exist
	if not self.Callbacks[ obj ] then
		self:NewObject( obj )
		self.Callbacks[ obj ] = {}
	end

	-- This creates the function in javascript (which redirects to c++ which calls OnCallback here)
	self:NewObjectCallback( JSObjects[obj] or obj, funcname )

	-- Store the function so OnCallback can find it and call it
	self.Callbacks[ obj ][ funcname ] = func

end


--[[---------------------------------------------------------
	Scrolling
-----------------------------------------------------------]]

local JS_RemoveScrollbars = "document.body.style.overflow = 'hidden';"
local JS_ScrollBy = "window.scrollBy(0, %d);"

function PANEL:RemoveScrollbars()
	self:QueueJavascript(JS_RemoveScrollbars)
end

function PANEL:Scroll( amount )
	self:QueueJavascript( JS_ScrollBy:format(amount) )
end


--[[---------------------------------------------------------
	Compatibility functions
-----------------------------------------------------------]]

function PANEL:OpeningURL( url )
end

function PANEL:FinishedURL( url )
end


--[[---------------------------------------------------------
	Simulated mouse clicks
-----------------------------------------------------------]]

function PANEL:HUDPaint()
	self:HandleMouseActions()
end

function PANEL:InjectMouseClick( x, y )
	if self._handlingMouseAction then
		return
	end

	local w, h = self:GetSize()
	table.insert( self.MouseActions, {
		x = math.Round(x * w),
		y = math.Round(y * h),
		tick = 0
	} )
end

function PANEL:HandleMouseActions()
	if #self.MouseActions == 0 then
		-- sécurité : pas d'action en cours => on s'assure que le flag est libéré
		self._handlingMouseAction = nil
		return
	end

	local action = self.MouseActions[1]
	action.tick = action.tick + 1

	if action.tick == 1 then
		-- show cursor + positionne le navigateur sous le curseur
		self._handlingMouseAction = true
		self:SetZPos( 32767 )
		self:MoveToCursor( action.x, action.y )
		self:MakePopup()
		self:SetMouseInputEnabled( true )
		gui.EnableScreenClicker( true )
		gui.InternalCursorMoved( 0, 0 )
	elseif action.tick == 2 then
		local cx, cy = input.GetCursorPos()
		gui.InternalCursorMoved( cx, cy )
	elseif action.tick == 3 then
		-- presser...
		gui.InternalMousePressed( MOUSE_LEFT )
	elseif action.tick == 4 then
		-- ...puis relâcher une frame plus tard (sinon CEF rate le clic)
		gui.InternalMouseReleased( MOUSE_LEFT )
	elseif action.tick > 4 then
		-- hide cursor
		gui.EnableScreenClicker( false )
		self:SetKeyboardInputEnabled( false )
		self:SetMouseInputEnabled( false )
		self:SetZPos( -32768 )
		table.remove( self.MouseActions, 1 )
		self._handlingMouseAction = nil
	end
end

function PANEL:MoveToCursor( xoffset, yoffset )
	xoffset = xoffset or 0
	yoffset = yoffset or 0

	local cx, cy = input.GetCursorPos()
	self:SetPos( cx - xoffset, cy - yoffset )
end

derma.DefineControl( "DMediaPlayerHTML", "", PANEL, "Awesomium" )
]=])
A("addons/opti_wks_television/lua/","mediaplayer/controls/dmediaplayerrequest.lua",[=[
--[[----------------------------------------------------------------------------
	Fenêtre simple de demande de vidéo

	Au lieu d'une page web avec des services, on affiche juste un champ pour
	coller un lien YouTube et l'envoyer.
------------------------------------------------------------------------------]]

-- Ce fichier est chargé avant shared.lua : on s'assure que la table existe.
MediaPlayer = MediaPlayer or {}

surface.CreateFont( "MP.Req.Title", { font = "Roboto", size = 22, weight = 700, antialias = true } )
surface.CreateFont( "MP.Req.Sub",   { font = "Roboto", size = 13, weight = 400, antialias = true } )
surface.CreateFont( "MP.Req.Btn",   { font = "Roboto", size = 15, weight = 600, antialias = true } )
surface.CreateFont( "MP.Req.Close", { font = "Roboto", size = 26, weight = 500, antialias = true } )

-- Récupère une couleur du thème avec valeur de repli
local function T( key, fallback )
	return ( MP and MP.Theme and MP.Theme[key] ) or fallback
end

-- Couleur "or" pour l'indication VIP
local GoldColor = Color( 255, 205, 40 )


--[[--------------------------------------------
	Pop-up "accès refusé" (réservé VIP)
----------------------------------------------]]

function MediaPlayer.ShowAccessDenied( msg )

	if IsValid( MediaPlayer._DeniedPopup ) then
		MediaPlayer._DeniedPopup:Remove()
	end

	local f = vgui.Create( "DFrame" )
	f:SetSize( 430, 196 )
	f:Center()
	f:SetTitle( "" )
	f:ShowCloseButton( false )
	f:MakePopup()
	MediaPlayer._DeniedPopup = f

	f.Paint = function( s, w, h )
		draw.RoundedBox( 10, 0, 0, w, h, T("Bg", Color(18,19,24,250)) )
		draw.RoundedBoxEx( 10, 0, 0, w, 4, T("Accent", Color(236,72,92)), true, true, false, false )

		draw.SimpleText( "Accès refusé", "MP.Req.Title", w/2, 42, T("Text", color_white),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		-- Indication VIP en or, au-dessus du message
		draw.SimpleText( "(Réservé au VIP)", "MP.Req.Btn", w/2, 76, GoldColor,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		draw.SimpleText( msg, "MP.Req.Sub", w/2, 104, T("SubText", Color(150,152,166)),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	local ok = vgui.Create( "DButton", f )
	ok:SetText( "" )
	ok:SetSize( 130, 36 )
	ok:SetPos( (430 - 130) / 2, 142 )
	ok.DoClick = function() f:Remove() end
	ok.Paint = function( s, w, h )
		local c = s:IsHovered() and T("AccentHover", Color(248,98,116)) or T("Accent", Color(236,72,92))
		draw.RoundedBox( 6, 0, 0, w, h, c )
		draw.SimpleText( "OK", "MP.Req.Btn", w/2, h/2, color_white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

end


--[[--------------------------------------------
	Fenêtre de demande de vidéo
----------------------------------------------]]

local PANEL = {}

AccessorFunc( PANEL, "m_MediaPlayer", "MediaPlayer" )

function PANEL:Init()

	self:SetSize( 540, 210 )
	self:Center()
	self:SetTitle( "" )
	self:ShowCloseButton( false )
	self:SetDraggable( true )
	self:MakePopup()

	-- Bouton fermer (custom)
	self.CloseBtn = vgui.Create( "DButton", self )
	self.CloseBtn:SetText( "" )
	self.CloseBtn:SetSize( 28, 28 )
	self.CloseBtn.DoClick = function() self:Close() end
	self.CloseBtn.Paint = function( s, w, h )
		draw.SimpleText( "×", "MP.Req.Close", w/2, h/2 - 1,
			s:IsHovered() and T("Text", color_white) or T("SubText", Color(150,152,166)),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	-- Champ : coller le lien
	self.Entry = vgui.Create( "DTextEntry", self )
	self.Entry:SetFont( "MP.Req.Sub" )
	self.Entry:SetPlaceholderText( "Colle ton lien YouTube ici…" )
	self.Entry.OnEnter = function() self:Submit() end
	self.Entry.Paint = function( s, w, h )
		draw.RoundedBox( 6, 0, 0, w, h, T("Card", Color(36,38,48)) )
		s:DrawTextEntryText( T("Text", color_white), T("Accent", Color(236,72,92)), T("Text", color_white) )
	end

	-- Bouton envoyer
	self.SendBtn = vgui.Create( "DButton", self )
	self.SendBtn:SetText( "" )
	self.SendBtn.DoClick = function() self:Submit() end
	self.SendBtn.Paint = function( s, w, h )
		local c = s:IsHovered() and T("AccentHover", Color(248,98,116)) or T("Accent", Color(236,72,92))
		draw.RoundedBox( 6, 0, 0, w, h, c )
		draw.SimpleText( "Envoyer", "MP.Req.Btn", w/2, h/2, color_white,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	-- Focus sur le champ
	self.Entry:RequestFocus()

end

function PANEL:PerformLayout( w, h )

	if not IsValid( self.Entry ) then return end

	self.CloseBtn:SetPos( w - 36, 8 )

	local pad = 24
	local btnW = 110

	self.Entry:SetPos( pad, 118 )
	self.Entry:SetSize( w - pad * 2 - btnW - 8, 40 )

	self.SendBtn:SetPos( w - pad - btnW, 118 )
	self.SendBtn:SetSize( btnW, 40 )

end

function PANEL:Paint( w, h )

	draw.RoundedBox( 10, 0, 0, w, h, T("Bg", Color(18,19,24,250)) )
	draw.RoundedBoxEx( 10, 0, 0, w, 4, T("Accent", Color(236,72,92)), true, true, false, false )

	draw.SimpleText( "Mettre une vidéo YouTube", "MP.Req.Title", 24, 42, T("Text", color_white),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	draw.SimpleText( "Colle le lien d'une vidéo YouTube puis clique sur Envoyer.", "MP.Req.Sub",
		24, 76, T("SubText", Color(150,152,166)), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

end

function PANEL:Submit()

	local url = string.Trim( self.Entry:GetValue() or "" )
	if url == "" then return end

	MediaPlayer.Request( self:GetMediaPlayer(), url )
	self:Close()

end

function PANEL:Close()
	self:OnClose()
	self:Remove()
end

function PANEL:OnClose()
end

vgui.Register( "MPRequestFrame", PANEL, "DFrame" )
]=])
A("addons/opti_wks_television/lua/","mediaplayer/players/base/cl_draw.lua",[=[
local pcall = pcall
local Color = Color
local RealTime = RealTime
local ValidPanel = ValidPanel
local Vector = Vector
local cam = cam
local draw = draw
local math = math
local string = string
local surface = surface

local DrawHTMLPanel = MediaPlayerUtils.DrawHTMLPanel
local FormatSeconds = MediaPlayerUtils.FormatSeconds

local TEXT_ALIGN_CENTER	= draw.TEXT_ALIGN_CENTER
local TEXT_ALIGN_TOP	= draw.TEXT_ALIGN_TOP
local TEXT_ALIGN_BOTTOM	= draw.TEXT_ALIGN_BOTTOM
local TEXT_ALIGN_LEFT	= draw.TEXT_ALIGN_LEFT
local TEXT_ALIGN_RIGHT	= draw.TEXT_ALIGN_RIGHT

local TextPaddingX = 12
local TextPaddingY = 12

local TextBoxPaddingX = 8
local TextBoxPaddingY = 2

local TextBgColor = Color(0, 0, 0, 200)
local BarBgColor = Color(0, 0, 0, 200)
local BarFgColor = Color(255, 255, 255, 255)

local function DrawText( text, font, x, y, xalign, yalign )
	return draw.SimpleText( text, font, x, y, color_white, xalign, yalign )
end

local function DrawTextBox( text, font, x, y, xalign, yalign )

	xalign = xalign or TEXT_ALIGN_LEFT
	yalign = yalign or TEXT_ALIGN_TOP

	surface.SetFont( font )
	tw, th = surface.GetTextSize( text )

	if xalign == TEXT_ALIGN_CENTER then
		x = x - tw/2
	elseif xalign == TEXT_ALIGN_RIGHT then
		x = x - tw
	end

	if yalign == TEXT_ALIGN_CENTER then
		y = y - th/2
	elseif yalign == TEXT_ALIGN_BOTTOM then
		y = y - th
	end

	surface.SetDrawColor( TextBgColor )
	surface.DrawRect( x, y,
		tw + TextBoxPaddingX * 2,
		th + TextBoxPaddingY * 2 )

end

local UTF8SubLastCharPattern = "[^\128-\191][\128-\191]*$"
local OverflowString = "..." -- ellipsis

---
-- Limits a rendered string's width based on a maximum width.
--
-- @param text		Text string.
-- @param font		Font.
-- @param w			Maximum width.
-- @return String	String fitting the maximum required width.
--
local widthCache = {}

local function RestrictStringWidth( text, font, w )

	-- This runs every frame while the media-info overlay is visible, but the
	-- title and width almost never change. Cache the computed result keyed by
	-- font + width + original text.
	local cacheKey = font .. "|" .. w .. "|" .. text
	local cached = widthCache[cacheKey]
	if cached ~= nil then
		return cached
	end

	surface.SetFont( font )
	local curwidth = surface.GetTextSize( text )
	local overflow = false

	-- Reduce text by one character until it fits
	while curwidth > w do

		-- Text has overflowed, append overflow string on return
		if not overflow then
			overflow = true
		end

		-- Cut off last character
		text = string.gsub(text, UTF8SubLastCharPattern, "")

		-- Check size again
		curwidth = surface.GetTextSize( text .. OverflowString )

	end

	local result = overflow and (text .. OverflowString) or text
	widthCache[cacheKey] = result

	return result

end

function MEDIAPLAYER:DrawHTML( browser, w, h )
	surface.SetDrawColor( 0, 0, 0, 255 )
	surface.DrawRect( 0, 0, w, h )
	DrawHTMLPanel( browser, w, h )
end

function MEDIAPLAYER:DrawMediaInfo( media, w, h )

	-- TODO: Fadeout media info instead of just hiding
	if not vgui.CursorVisible() and RealTime() - self._LastMediaUpdate > 3 then
		return
	end

	-- Text dimensions
	local tw, th

	-- Title background
	local titleStr = RestrictStringWidth( media:Title(), "MediaTitle",
		w - (TextPaddingX * 2 + TextBoxPaddingX * 2) )

	DrawTextBox( titleStr, "MediaTitle", TextPaddingX, TextPaddingY )

	-- Title
	DrawText( titleStr, "MediaTitle",
		TextPaddingX + TextBoxPaddingX,
		TextPaddingY + TextBoxPaddingY )

	-- Track bar
	if media:IsTimed() then

		local duration = media:Duration()
		local curTime = media:CurrentTime()
		local percent = math.Clamp( curTime / duration, 0, 1 )

		-- Bar height
		local bh = math.Round(h * 1/32)

		-- Bar background
		draw.RoundedBox( 0, 0, h - bh, w, bh, BarBgColor )

		-- Bar foreground (progress)
		draw.RoundedBox( 0, 0, h - bh, w * percent, bh, BarFgColor )

		local timeY = h - bh - TextPaddingY * 2

		-- Current time
		local curTimeStr = FormatSeconds(math.Clamp(math.Round(curTime), 0, duration))

		DrawTextBox( curTimeStr, "MediaTitle", TextPaddingX, timeY,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )
		DrawText( curTimeStr, "MediaTitle", TextPaddingX * 2, timeY,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM )

		-- Duration
		local durationStr = FormatSeconds( duration )

		DrawTextBox( durationStr, "MediaTitle", w - TextPaddingX * 2, timeY,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )
		DrawText( durationStr, "MediaTitle", w - TextBoxPaddingX * 2, timeY,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )

	end

	-- Volume
	local volume = MediaPlayer.Volume()
	local volumeStr = tostring( math.Round( volume * 100 ) )

	-- DrawText( volumeStr, "MediaTitle", w - TextPaddingX, h/2,
		-- TEXT_ALIGN_CENTER )


	-- Loading indicator

end
]=])

