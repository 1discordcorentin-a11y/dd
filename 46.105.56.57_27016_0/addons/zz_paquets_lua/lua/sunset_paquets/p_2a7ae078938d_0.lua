-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_2a7ae078938d.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_sunset_f4menu/lua/","sunset_f4menu/client/cl_network.lua",[=[
-- When a player want to open/close the F4 menu
net.Receive("SF4:ActionsMenu", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then
        SF4:OpenMainMenu()
    elseif iAction == 2 then
        SF4:CloseMainMenu()
    end

end)
]=])
A("addons/opti_sunset_f4menu/lua/","sunset_f4menu/client/cl_tabs.lua",[=[
SF4Tabs = SF4Tabs or {}
SF4Tabs.__index = SF4Tabs
SF4Tabs.tRegisteredTabs = SF4Tabs.tRegisteredTabs or {}

-- Register a new tab in the F4
-- UI DHTML: chaque onglet fournit ses données (fcBuildData) + ses icônes imgur
-- (off = repos, on = survol/actif), le rendu est fait côté JS dans cl_interfaces.lua
function SF4Tabs:Register(iOrder, sTabId, sTabName, sTabIconOff, sTabIconOn, fcBuildData)

    if not isnumber(iOrder) then
        return false, error("iOrder is not a number")
    end

    if not isstring(sTabId) then
        return false, error("sTabId is not a string")
    end

    if not isstring(sTabName) then
        return false, error("sTabName is not a string")
    end

    if not isfunction(fcBuildData) then
        return false, error("fcBuildData is not a function")
    end

    local tInstance = {
        iOrder = iOrder,
        sTabId = sTabId,
        sTabName = sTabName,
        sTabIconOff = (isstring(sTabIconOff) and sTabIconOff or nil),
        sTabIconOn = (isstring(sTabIconOn) and sTabIconOn or nil),
        fcBuildData = fcBuildData,
    }

    for i, t in ipairs(self.tRegisteredTabs) do

        if t.sTabId == sTabId then
            self.tRegisteredTabs[i] = tInstance
            return tInstance
        end

    end

    table.insert(self.tRegisteredTabs, tInstance)
    return tInstance

end

setmetatable(SF4Tabs, {__call = SF4Tabs.Register})
]=])
A("addons/opti_sunset_f4menu/lua/","sunset_f4menu/client/tabs/cl_commands.lua",[=[
local TAB = {}

-- Construit les données de l'onglet (rendu JS, voir cl_interfaces.lua)
-- L'exécution passe par le bridge gmod.RunCommand dans cl_interfaces.lua
function TAB:BuildData()

    local tList = {}
    for _, t in ipairs(SF4.Config.Shortcuts or {}) do

        local tFields = {}
        for _, f in ipairs(t.tFields or {}) do
            tFields[#tFields + 1] = {
                label = f.sLabel or "",
                placeholder = f.sPlaceholder or "",
                area = f.bArea and true or false,
                optional = f.bOptional and true or false
            }
        end

        tList[#tList + 1] = {
            name = t.sName or t.sCmd or "",
            desc = t.sDesc or "",
            icon = t.sIcon,
            cmd = t.sCmd or "",
            console = t.bConsole and true or false,
            fields = tFields
        }

    end

    return { shortcuts = tList }

end

SF4Tabs(2, "commands", SF4.Config.TabsConfig[5].sName, SF4.Config.TabsConfig[5].sImgurOff, SF4.Config.TabsConfig[5].sImgurOn, function() return TAB:BuildData() end)
]=])
A("addons/opti_sunset_f4menu/lua/","sunset_f4menu/client/tabs/cl_entities.lua",[=[
local TAB = {}

-- Construit les données de l'onglet (rendu JS, voir cl_interfaces.lua)
-- L'achat est géré par le bridge gmod.BuyEntity dans cl_interfaces.lua
function TAB:BuildData()

    local iLocalTeam = LocalPlayer():Team()
    local tCats, tIndex = {}, {}

    -- Une seule passe avec filtre "allowed" appliqué directement
    for _, t in ipairs(DarkRPEntities or {}) do

        if istable(t.allowed) and not table.HasValue(t.allowed, iLocalTeam) then continue end

        local tCat = tIndex[t.category]
        if not tCat then
            tCat = { name = t.category, items = {} }
            tIndex[t.category] = tCat
            tCats[#tCats + 1] = tCat
        end

        tCat.items[#tCat.items + 1] = {
            name = t.name,
            price = Sunset:FormatMoney(t.price or 0),
            buy = t.cmd
        }

    end

    return { cats = tCats }

end

SF4Tabs(4, "entities", SF4.Config.TabsConfig[3].sName, SF4.Config.TabsConfig[3].sImgurOff, SF4.Config.TabsConfig[3].sImgurOn, function() return TAB:BuildData() end)
]=])
A("addons/opti_sunset_f4menu/lua/","sunset_f4menu/client/tabs/cl_jobs.lua",[=[
local TAB = {}

-- Le bouton rouge « Job perso », sous les catégories : comment acheter son job perso, avec le lien de la boutique.
-- Ici et pas dans sh_config.lua : relire ce fichier en jeu viderait les jobs perso de SF4.Config.JobsList
-- (sunseteasy_jobperso les y ajoute). Le prix est celui de js/job-perso-options.js, sur la boutique.
local tJobPerso = {
    nom = "Job perso",
    titre = "Votre job perso",
    texte = "Un métier rien qu'à vous : son nom, votre skin du Workshop, vos armes et votre salaire. À partir de 14,99 € par mois.",
    etapes = {
        "Composez votre métier sur la boutique, avec le lien de votre skin.",
        "Envoyez votre demande : elle ouvre un ticket au support. Rien n'est débité.",
        "L'équipe accepte votre demande, puis vous payez avec PayPal.",
        "Votre métier arrive ici, dans le F4. Vous seul pouvez le prendre.",
    },
    bouton = "Ouvrir la boutique",
    lien = "https://sunsetgames.fr/boutique-easyrp/#/job-perso",
}

-- Construit les données de l'onglet (rendu JS, voir cl_interfaces.lua)
-- Le changement de métier et l'aperçu 3D du model sont gérés par le bridge
-- gmod.SelectJob / gmod.ShowModel dans cl_interfaces.lua
function TAB:BuildData()

    -- Correspondance nom -> {job, id} en une seule passe (évite du O(n²))
    local tJobsByName = {}
    for iJobId, tJob in pairs(RPExtraTeams or {}) do
        tJobsByName[tJob.name] = { job = tJob, id = iJobId }
    end

    local tJobs = {}
    for sJob, sCat in pairs(SF4.Config.JobsList) do

        local tFound = tJobsByName[sJob]
        if tFound then

            local tJob = tFound.job
            tJobs[#tJobs + 1] = {
                name = tJob.name,
                cat = sCat,
                salary = Sunset:FormatMoney(tJob.salary or 0),
                count = team.NumPlayers(tFound.id) or 0,
                max = tonumber(tJob.max) or 0,
                icon = SF4.Config.JobsIconList[sJob],
                vip = SF4.Config.JobsVIPs[sJob] and true or false,
                new = SF4.Config.JobsNew[sJob] and true or false,
                models = (istable(tJob.model) and #tJob.model or 1),
                desc = tJob.description or ""
            }

        end

    end

    table.sort(tJobs, function(a, b) return a.name < b.name end)

    return {
        categories = SF4.Config.CategoriesAvailable,
        jobs = tJobs,
        perso = tJobPerso
    }

end

SF4Tabs(3, "jobs", SF4.Config.TabsConfig[2].sName, SF4.Config.TabsConfig[2].sImgurOff, SF4.Config.TabsConfig[2].sImgurOn, function() return TAB:BuildData() end)
]=])
A("addons/opti_sunset_f4menu/lua/","sunset_f4menu/client/tabs/cl_shipments.lua",[=[
local TAB = {}

-- Construit les données de l'onglet (rendu JS, voir cl_interfaces.lua)
-- L'achat est géré par le bridge gmod.BuyShipment dans cl_interfaces.lua
-- L'onglet n'est envoyé au JS que si le métier est dans SF4.Config.JobsSeeWeapons
function TAB:BuildData()

    local iLocalTeam = LocalPlayer():Team()
    local tCats, tIndex = {}, {}

    -- Une seule passe avec filtre "allowed" appliqué directement
    for _, t in ipairs(CustomShipments or {}) do

        if istable(t.allowed) and not table.HasValue(t.allowed, iLocalTeam) then continue end

        local tCat = tIndex[t.category]
        if not tCat then
            tCat = { name = t.category, items = {} }
            tIndex[t.category] = tCat
            tCats[#tCats + 1] = tCat
        end

        tCat.items[#tCat.items + 1] = {
            name = t.name,
            price = Sunset:FormatMoney(t.price or 0),
            buy = t.name,
            amount = tonumber(t.amount) or nil
        }

    end

    return { cats = tCats }

end

SF4Tabs(5, "shipments", SF4.Config.TabsConfig[4].sName, SF4.Config.TabsConfig[4].sImgurOff, SF4.Config.TabsConfig[4].sImgurOn, function() return TAB:BuildData() end)
]=])
A("addons/opti_sunset_f4menu/lua/","sunset_f4menu/client/tabs/cl_warns.lua",[=[
local TAB = {}

-- Onglet "Casier admin" du F4 : le casier perso du joueur (jails + bans),
-- alimenté par sunseteasy_log (SunsetLog.PlayerCasier, déjà formaté côté
-- serveur depuis MySQL casier_jails / casier_bans). Rendu JS : rWarns() dans
-- cl_interfaces.lua. (L'ancien système de warns MKWarns a été retiré.)
function TAB:BuildData()

    local tCasier = (SunsetLog and SunsetLog.PlayerCasier) or {}

    return {
        jails = tCasier.jails or {},
        bans  = tCasier.bans  or {},
    }

end

SF4Tabs(6, "warns", "Casier admin", "https://i.imgur.com/amk3tkj.png", "https://i.imgur.com/MAVF55c.png", function() return TAB:BuildData() end)
]=])
A("addons/opti_sunset_f4menu/lua/","sunset_f4menu/client/tabs/cl_welcome.lua",[=[
local TAB = {}

-- Construit les données de l'onglet (rendu JS, voir cl_interfaces.lua)
function TAB:BuildData()

    local pLocal = LocalPlayer()

    -- Staff connecté
    local tStaff = {}
    for _, p in ipairs(player.GetAll()) do

        if IsValid(p) and SF4.Config.StaffRanksConnected[p:GetUserGroup()] then
            tStaff[#tStaff + 1] = {
                name = p:Nick(),
                id64 = p:SteamID64(),
                rank = p:GetUserGroup(),
                admin = (isfunction(p.IsInAdminMod) and p:IsInAdminMod()) and true or false
            }
        end

    end

    -- Les plus riches (top 10)
    local tPlayers = table.Copy(player.GetAll())
    table.sort(tPlayers, function(a, b) return (IsValid(a) and (isfunction(a.getDarkRPVar) and a:getDarkRPVar("money", 0)) or 0) > (IsValid(b) and (isfunction(b.getDarkRPVar) and b:getDarkRPVar("money", 0)) or 0) end)

    local tRich = {}
    for i = 1, math.min(10, #tPlayers) do

        local p = tPlayers[i]
        if IsValid(p) then
            tRich[#tRich + 1] = {
                name = p:Nick(),
                id64 = p:SteamID64(),
                money = Sunset:FormatMoney(p:getDarkRPVar("money") or 0)
            }
        end

    end

    -- Les plus actifs du mois (top 3, envoyé par le serveur dans tSQLInfos)
    local tActive = {}
    local tLeaderSQL = pLocal.tSQLInfos or {}
    for i = 1, 3 do

        if istable(tLeaderSQL[i]) then
            tActive[#tActive + 1] = {
                name = tLeaderSQL[i].name or "Inconnu",
                -- Joueur possiblement hors-ligne: on n'a l'avatar que si le SQL renvoie un SteamID64
                id64 = tLeaderSQL[i].id64 or tLeaderSQL[i].steamid64 or tLeaderSQL[i].steamid,
                time = Sunset:SecondsToTime(tLeaderSQL[i].time or 0)
            }
        end

    end

    return {
        player = {
            money = Sunset:FormatMoney(pLocal:getDarkRPVar("money") or 0),
            job = pLocal:getDarkRPVar("job") or "",
            suncoins = Sunset:FormatCoins(tonumber(isfunction(pLocal.GetSunCoins) and pLocal:GetSunCoins() or 0)),
            afkcoins = Sunset:FormatCoins(tonumber(pLocal.GetAFKCoins and pLocal:GetAFKCoins() or 0))
        },
        staff = tStaff,
        rich = tRich,
        active = tActive
    }

end

SF4Tabs(1, "welcome", SF4.Config.TabsConfig[1].sName, SF4.Config.TabsConfig[1].sImgurOff, SF4.Config.TabsConfig[1].sImgurOn, function() return TAB:BuildData() end)
]=])
A("addons/opti_sunset_f4menu/lua/","sunset_f4menu/sh_config.lua",[=[
SF4 = SF4 or {}
SF4.Config = SF4.Config or {}

-- List of the available categories (ordre d'affichage dans la colonne du F4)
SF4.Config.CategoriesAvailable = {
    "Mairie",
    "Police & Pompier",
    "Services Publics",
    "Légal",
    "Illégal",
    "Fun"
}

-- Jobs who can be see in the Jobs Tab
SF4.Config.JobsList = {

    ["Maire"] = "Mairie",
    ["Garde du maire"] = "Mairie",
    ["Secretaire du Maire"] = "Mairie",

    ["Policier"] = "Police & Pompier",
    ["*VIP* Chef de Police"] = "Police & Pompier",
    ["Sapeur-pompier"] = "Police & Pompier",
    ["*VIP* Chef des pompiers"] = "Police & Pompier",

    ["Vendeur d'armes"] = "Services Publics",
    ["Medecin"] = "Services Publics",
    ["Cuisinier"] = "Services Publics",
    ["Banquier"] = "Services Publics",

    ["Citoyen"] = "Légal",
    ["PDG d'entreprise"] = "Légal",
    ["Pecheur"] = "Légal",
    ["Conducteur de Taxi"] = "Légal",
    ["Livreur"] = "Légal",
    ["Journaliste"] = "Légal",
    --["Mineur"] = "Légal",
    ["Agent de sécurité"] = "Légal",
    ["Agent d'entretien"] = "Légal",
    ["Réparateur de caméra"] = "Légal",
    ["Mecanicien"] = "Légal",

    ["Clochard"] = "Fun",
    ["Chien"] = "Fun",
    ["Chat"] = "Fun",
    ["BigFoot"] = "Fun",
    ["Père Noel"] = "Fun",
    ["Psychopathe"] = "Fun",

    ["Cannabis"] = "Illégal",
    ["Cannabis VIP"] = "Illégal",
    ["Producteur de Meth"] = "Illégal",
    ["Cannabis EasyRP"] = "Illégal",
    ["Cocaine"] = "Illégal",
    ["Meth"] = "Illégal",
    ["Voleur"] = "Illégal",
    ["Braqueur"] = "Illégal",
    ["Pyromane"] = "Illégal",
    ["Tueur à gage"] = "Illégal",
    ["Bloods"] = "Illégal",
    ["Crips"] = "Illégal",
    
}

-- Colours of the top
SF4.Config.ColorsTop = {
    [1] = Sunset:GetColor("top1"),
    [2] = Sunset:GetColor("top2"),
    [3] = Sunset:GetColor("top3")
}

-- Jobs who his restricted to the VIPs
SF4.Config.JobsVIPs = {
    ["Père Noel"] = true,
    ["*VIP* Chef de Police"] = true,
    ["*VIP* Chef des pompiers"] = true,
    ["Cannabis VIP"] = true,
    ["Pyromane"] = true
}

-- Jobs who his new on the server
SF4.Config.JobsNew = {
    ["Sapeur-pompier"] = true,
    ["*VIP* Chef des pompiers"] = true,
    ["Pyromane"] = true,
    ["Journaliste"] = true,
    ["Conducteur de Taxi"] = true,
}

-- Jobs who have a icon in the Jobs Tabs
SF4.Config.JobsIconList = {
    ["Medecin"] = "https://i.imgur.com/Pyh1cgI.png",
    -- icone livree avec l'addon sunseteasy_pompier (lue sur le disque du joueur, pas d'imgur)
    ["Sapeur-pompier"] = "asset://garrysmod/materials/sunseteasy_pompier/job_pompier.png",
    ["*VIP* Chef des pompiers"] = "asset://garrysmod/materials/sunseteasy_pompier/job_pompier.png",
    ["Pyromane"] = "asset://garrysmod/materials/entities/weapon_sunseteasy_molotov.png",
    -- icone livree avec l'addon sunseteasy_journaliste
    ["Journaliste"] = "asset://garrysmod/materials/sunseteasy_journal/job_journaliste.png",
    ["Réparateur de caméra"] = "https://i.imgur.com/AlOrb1W.png",
    ["Clochard"] = "https://i.imgur.com/KgwlJCu.png",
    ["Citoyen"] = "https://i.imgur.com/quJSgdP.png",
    ["Conducteur de Taxi"] = "https://i.imgur.com/LKAxF9I.png",
    ["Vendeur d'armes"] = "https://i.imgur.com/aBT6Xdp.png",
    ["Mecanicien"] = "https://i.imgur.com/vAcRrIQ.png",
    ["Agent de sécurité"] = "https://i.imgur.com/v7ZhEcd.png",
    ["Banquier"] = "https://i.imgur.com/K8ut97x.png",
    ["Cuisinier"] = "https://i.imgur.com/0sUThIQ.png",
    ["Pecheur"] = "https://i.imgur.com/5kChxaU.png",
    ["Agent d'entretien"] = "https://i.imgur.com/jXcu6JU.png",
    ["Chien"] = "https://i.imgur.com/ILvqtoN.png",
    ["Chat"] = "https://i.imgur.com/FwLr0v1.png",
    ["BigFoot"] = "https://i.imgur.com/ilSCMw3.png",
    ["Policier"] = "https://i.imgur.com/VPSVvXC.png",
    ["*VIP* Chef de Police"] = "https://i.imgur.com/sIFcquu.png",
    ["Garde du maire"] = "https://i.imgur.com/pL0Ea5T.png",
    ["Secretaire du Maire"] = "https://i.imgur.com/vUhjewa.png",
    ["Maire"] = "https://i.imgur.com/me6URR2.png",
    ["Cannabis"] = "https://i.imgur.com/LYijgUn.png",
    ["Producteur de Meth"] = "https://i.imgur.com/42SK7Dy.png",
    ["Cannabis VIP"] = "https://i.imgur.com/LYijgUn.png",
    ["Cannabis EasyRP"] = "https://i.imgur.com/LYijgUn.png",
    ["Cocaine"] = "https://i.imgur.com/1Yoj0Ly.png",
    ["Meth"] = "https://i.imgur.com/K5AguXK.png",
    ["Psychopathe"] = "https://i.imgur.com/fTwEGtb.png",
    ["Voleur"] = "https://i.imgur.com/B9ds5Qd.png",
    ["Braqueur"] = "https://i.imgur.com/0yAHyQN.png",
    ["Conducteur de Taxi"] = "https://i.imgur.com/E69w6PC.png",
    ["Tueur à gage"] = "https://i.imgur.com/8Ifxq74.png",
    ["Bloods"] = "https://i.imgur.com/ELHusx6.png",
    ["Crips"] = "https://i.imgur.com/dXttWLS.png",
    ["PDG d'entreprise"] = "https://i.imgur.com/ilLd68M.png",
    ["Père Noel"] = "https://i.imgur.com/FKc0H3B.png",
    ["Livreur"] = "https://i.imgur.com/XEELoSS.png",
}

-- List of ranks who can be see in the administrators connected
SF4.Config.StaffRanksConnected = {
    ["superadmin"] = true,
    ["responsablestaff"] = true,
    ["adminsnr"] = true,
    ["admin"] = true,
    ["adminjnr"] = true,
    ["chefmodo"] = true,
    ["supermodo"] = true,
    ["modosnr"] = true,
    ["modo"] = true,
    ["modojnr"] = true,
    ["modostg"] = true
}

-- Jobs who can see the tab "Weapons"
SF4.Config.JobsSeeWeapons = {
    ["pipi"] = true,
}

-- Logo (imgur) et titre affichés en haut à gauche du menu
SF4.Config.LogoImgur = "https://i.imgur.com/o0W9WLl.png"
SF4.Config.BrandName = "Sunset EasyRP"
SF4.Config.BrandSub = "Menu F4"

-- VIP Promo image imgur
SF4.Config.VIPPromoImgur = "https://i.imgur.com/lUxbfU3.png"

-- New Pormo Image Imgur
SF4.Config.NewPromoImgur = "https://i.imgur.com/ceOqbUu.png"

-- List of tabs config
SF4.Config.TabsConfig = {

    [1] = {
        sName = "Accueil",
        sImgurOff = "https://i.imgur.com/TWqFcpg.png",
        sImgurOn = "https://i.imgur.com/1xBPh1x.png"
    },
    [2] = {
        sName = "Métiers",
        sImgurOff = "https://i.imgur.com/gDMFUKP.png",
        sImgurOn = "https://i.imgur.com/83pvIKx.png"
    },
    [3] = {
        sName = "Entités",
        sImgurOff = "https://i.imgur.com/78UWLiL.png",
        sImgurOn = "https://i.imgur.com/QI6zmYt.png"
    },
    [4] = {
        sName = "Armement",
        sImgurOff = "https://i.imgur.com/yLwKtj8.png",
        sImgurOn = "https://i.imgur.com/G2SedYp.png"
    },
    [5] = {
        sName = "Raccourcis",
        sImgurOff = "https://i.imgur.com/LDYEuYm.png",
        sImgurOn = "https://i.imgur.com/G4AvMaL.png"
    },

}

-- List of the link imgur
SF4.Config.ImgurLinks = {
    ["purchasePackageOff"] = "https://i.imgur.com/3bzcPni.png",
    ["purchasePackageOn"] = "https://i.imgur.com/5Su26z0.png"
}

-- Raccourcis affichés en tuiles dans l'onglet "Raccourcis".
-- Un clic exécute la commande puis ferme le menu F4.
-- Par défaut le résultat (sCmd + valeurs saisies) est envoyé dans le chat
-- (ex: "/advert <message>"). tFields vide = envoi direct sans popup de saisie.
--   sIcon     : clé d'icône (megaphone, send, chat, help, clock, alert, car,
--               wallet, drop, gang, doors, action, mute, letter...) - fallback auto
--   bConsole  : exécute une commande console côté client au lieu du chat (ex: stopsound)
--   tFields[].bArea     : champ multi-ligne (zone de texte) au lieu d'une ligne
--   tFields[].bOptional : champ facultatif (n'empêche pas l'envoi s'il est vide)
SF4.Config.Shortcuts = {

    {
        sName = "Annonce Publicitaire",
        sDesc = "Diffuser un message à tout le serveur",
        sIcon = "megaphone",
        sCmd = "/advert",
        tFields = {
            { sLabel = "Message", sPlaceholder = "Votre annonce publicitaire...", bArea = true }
        }
    },
    {
        sName = "Message privé",
        sDesc = "Envoyer un SMS privé à un joueur",
        sIcon = "send",
        sCmd = "/pm",
        tFields = {
            -- Un seul mot: GMod ne prend que le premier mot comme cible
            { sLabel = "Destinataire (un seul mot)", sPlaceholder = "Prénom OU nom du joueur" },
            { sLabel = "Message", sPlaceholder = "Votre message..." }
        }
    },
    {
        sName = "Action RP",
        sDesc = "Décrire une action dans le chat de proximité",
        sIcon = "action",
        sCmd = "/me",
        tFields = {
            { sLabel = "Action", sPlaceholder = "Ex: ouvre lentement la porte...", bArea = true }
        }
    },
    {
        sName = "Écrire une lettre",
        sDesc = "Rédiger et déposer une lettre",
        sIcon = "letter",
        sCmd = "/write",
        tFields = {
            { sLabel = "Contenu de la lettre", sPlaceholder = "Votre texte...", bArea = true }
        }
    },
    {
        sName = "Hors Roleplay",
        sDesc = "Parler hors du contexte RP (OOC)",
        sIcon = "chat",
        sCmd = "//",
        tFields = {
            { sLabel = "Message", sPlaceholder = "Votre message OOC...", bArea = true }
        }
    },
    {
        sName = "Ticket Admin",
        sDesc = "Demander de l'aide à un membre du staff",
        sIcon = "help",
        sCmd = "///",
        tFields = {
            { sLabel = "Message", sPlaceholder = "Décrivez votre problème...", bArea = true }
        }
    },
    {
        sName = "Déposer de l'argent",
        sDesc = "Lâcher une somme d'argent au sol",
        sIcon = "wallet",
        sCmd = "/dropmoney",
        tFields = {
            { sLabel = "Montant", sPlaceholder = "Ex: 5000" }
        }
    },
    {
        sName = "Poser son arme",
        sDesc = "Lâcher l'arme en main au sol",
        sIcon = "drop",
        sCmd = "/drop",
        tFields = {}
    },
    {
        sName = "Vendre mes portes",
        sDesc = "Revendre toutes vos portes achetées",
        sIcon = "doors",
        sCmd = "/sellalldoors",
        tFields = {}
    },
    {
        sName = "Familles illégales",
        sDesc = "Ouvrir le menu des gangs",
        sIcon = "gang",
        sCmd = "!gang",
        tFields = {}
    },
    {
        sName = "Appel d'urgence",
        sDesc = "Appeler Police, Médecin, Pompiers ou Garagiste",
        sIcon = "alert",
        sCmd = "!911",
        tFields = {}
    },
    {
        sName = "Temps de jeu",
        sDesc = "Voir votre temps passé sur le serveur",
        sIcon = "clock",
        sCmd = "!time",
        tFields = {}
    },
    {
        sName = "Couper les sons",
        sDesc = "Arrêter les bruits en cours",
        sIcon = "mute",
        sCmd = "stopsound",
        bConsole = true,
        tFields = {}
    },
    {
        sName = "Raccourcis Véhicule",
        sDesc = "Configurer vos touches de voiture (VCMod)",
        sIcon = "car",
        sCmd = "!vcmod",
        tFields = {}
    },

}

-- List of the linkButtons
SF4.Config.ButtonsLink = {

    [1] = {
        sName = "Boutique",
        sIconOff = "https://i.imgur.com/78UWLiL.png",
        sIconOn = "https://i.imgur.com/QI6zmYt.png",
        sLink = "https://sunsetgames.fr/boutique-easyrp/"
    },
    [2] = {
        sName = "Workshop",
        sIconOff = "https://i.imgur.com/KCSzDo7.png",
        sIconOn = "https://i.imgur.com/097Vh3d.png",
        sLink = "https://steamcommunity.com/sharedfiles/filedetails/?id=3350286359"
    },
    [3] = {
        sName = "Discord",
        sIconOff = "https://i.imgur.com/Qozvx9C.png",
        sIconOn = "https://i.imgur.com/fKrplpd.png",
        sLink = "https://discord.gg/mPabjxarMP"
    },
    [4] = {
        sName = "Règlement",
        sIconOff = "https://i.imgur.com/ivIRAye.png",
        sIconOn = "https://i.imgur.com/ObunOX7.png",
        sLink = "https://docs.google.com/spreadsheets/d/14vMdGK1GxNPS_HpK7AYX5__XGuLCrtmNfVuqakhjv40/edit?gid=823296460#gid=823296460"
    },

}]=])
A("addons/opti_sunset_f5menu/lua/","sunset_f5menu/client/cl_hooks.lua",[=[
hook.Add("OnContextMenuOpen", "SF5Menu:OnContextMenuOpen", function()
    --SF5Menu:OpenMainMenu(false)
end)

-- Open/close the F5 menu (detected fully client-side).
-- Doing this client-side instead of routing the keypress through the server
-- avoids running a global PlayerButtonDown hook on the server for every key of
-- every player (huge load at 100 players) and removes the net round-trip that
-- could be spammed by a malicious client.
hook.Add("PlayerButtonDown", "SF5Menu:OpenMenu", function(pPlayer, iButton)

    -- PlayerButtonDown is a predicted hook: it fires several times for a single
    -- physical key press. Without this guard the open/close toggle below runs an
    -- even number of times and cancels out, so the menu flashes open then closes
    -- again and looks like it never opened.
    if not IsFirstTimePredicted() then return end

    if iButton ~= SF5Menu.Config.ButtonMenu then return end
    if pPlayer ~= LocalPlayer() then return end
    if not pPlayer:Alive() then return end
    -- Purge d'Halloween (sunseteasy_purge) : la meme touche ouvre le menu de la purge
    if GetGlobalInt("SPurge:Phase", 0) ~= 0 and SunsetPurge and SunsetPurge.Config and SunsetPurge.Config.ToucheMenu == iButton then return end

    if IsValid(Sunset.vGTAMenu) then
        return Sunset.vGTAMenu:CustomRemove()
    end

    SF5Menu:OpenMainMenu(false)

end)
]=])
A("addons/opti_sunset_f5menu/lua/","sunset_f5menu/client/cl_interfaces.lua",[=[
--[[---------------------------------------------------------------------------
    F6 : les pages du menu (refonte du 12/12/2026)

    Menu principal : fiche du joueur, Mon véhicule (en voiture), Informations,
    Animations, Actions rapides, Options (Affichage, Sons et voix, Graphismes,
    Caméra, S'asseoir), ticket, Aide, Boutique, Discord.
    Les pages s'empilent (vFrame:OpenPage) : Effacer revient à la page d'avant,
    sur la ligne d'où on venait.
---------------------------------------------------------------------------]]

SF5Menu = SF5Menu or {}

-- Couleurs du composant (chargé après ce fichier : on les lit au dessin)
local function Col() return Sunset.GTAColors end

local tFonts = {}
local function Font(sWeight, iSize)
    local k = sWeight .. iSize
    if not tFonts[k] then tFonts[k] = Sunset:CreateFont(sWeight, iSize) or "DermaDefault" end
    return tFonts[k]
end
hook.Add("Sunset:Library:OnScreenSizeChanged", "SF5Menu:Polices", function() tFonts = {} end)

local cPillRed = Color(255, 93, 108, 46)
local cPillNew = Color(255, 177, 85, 46)

-- ---------------------------------------------------------------------------
-- Petits outils
-- ---------------------------------------------------------------------------
local function GradeName(ply)
    local sGroup = ply:GetUserGroup() or "user"
    local sName = SF5Menu.Config.GradeNames and SF5Menu.Config.GradeNames[sGroup]
    if not sName then sName = (sGroup:gsub("^%l", string.upper)) end
    -- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026) : « VIP Or » pour un joueur, « Admin + VIP Or » pour un staff
    local sVIP = SunsetVIP and SunsetVIP.Nom(ply)
    if sVIP and not (SunsetVIP.Grades and SunsetVIP.Grades[sGroup]) then
        return sGroup == "user" and sVIP or (sName .. " + " .. sVIP)
    end
    return sName
end

local function Initials(s)
    local t = {}
    for sWord in string.gmatch(s or "", "%S+") do
        local bOk, iCode = pcall(utf8.codepoint, sWord, 1)
        t[#t + 1] = (bOk and iCode) and utf8.char(iCode) or string.sub(sWord, 1, 1)
        if #t == 2 then break end
    end
    local sOut = table.concat(t)
    if SunsetUI and SunsetUI.Upper then return SunsetUI.Upper(sOut) end
    return string.upper(sOut)
end

local function Meters(fUnits)
    local m = fUnits * 0.01905
    if m < 1000 then return ("%i m"):format(math.Round(m)) end
    return ("%.1f km"):format(m / 1000)
end

-- Ligne qui ouvre une sous-page
local function PageRow(vFrame, t, sId, fcBuild)
    t.bChevron = true
    t.fcAction = function() vFrame:OpenPage(sId, fcBuild) end
    return vFrame:AddRow(t)
end

-- Interrupteur branché sur une convar d'un autre addon (caché si elle n'existe pas)
local function CvarToggle(vFrame, sCvar, t, bInverse)
    if not SF5Menu.Has(sCvar) then return end
    t.sType = "toggle"
    t.fcGet = function()
        local b = SF5Menu.GetBool(sCvar)
        if bInverse then return not b end
        return b
    end
    t.fcSet = function(b)
        if bInverse then b = not b end
        SF5Menu.Set(sCvar, b)
    end
    return vFrame:AddRow(t)
end

-- Choix branché sur une convar : la valeur affichée est le choix le plus proche
local function CvarChoice(vFrame, sCvar, t)
    if not SF5Menu.Has(sCvar) then return end
    t.sType = "choice"
    t.fcGet = function()
        local f = SF5Menu.GetNum(sCvar, 0)
        local best, fBest = t.tChoices[1][2], math.huge
        for _, c in ipairs(t.tChoices) do
            local d = math.abs((tonumber(c[2]) or 0) - f)
            if d < fBest then best, fBest = c[2], d end
        end
        return best
    end
    t.fcSet = function(v) SF5Menu.Set(sCvar, v) end
    return vFrame:AddRow(t)
end

-- Curseur 0-100 % branché sur une convar 0-1
local function CvarSlider01(vFrame, sCvar, t)
    if not SF5Menu.Has(sCvar) then return end
    t.sType = "slider"
    t.iMin, t.iMax, t.iStep = 0, 100, t.iStep or 10
    t.fcGet = function() return math.Round(SF5Menu.GetNum(sCvar, 0) * 100) end
    t.fcSet = function(v) SF5Menu.Set(sCvar, ("%.2f"):format(v / 100)) end
    return vFrame:AddRow(t)
end

-- ---------------------------------------------------------------------------
-- Ouverture
-- ---------------------------------------------------------------------------
function SF5Menu:OpenMainMenu(bNoAnim)

    if IsValid(Sunset.vGTAMenu) then Sunset.vGTAMenu:Remove() end

    local vFrame = vgui.Create("Sunset:GTAMenu")
    vFrame:SetSize(Sunset:RX(460), Sunset:RY(400))
    vFrame:SetPos(Sunset:RX(50), Sunset:RY(50))
    if not bNoAnim then vFrame:ActiveOpenAnim(true, 0.3) end
    vFrame:ActiveCloseAnim(true)
    vFrame:SetCloseKey("F6")

    vFrame:SetPage("main", function(v) SF5Menu:BuildMain(v) end)

    Sunset.vGTAMenu = vFrame
    return vFrame

end

-- ---------------------------------------------------------------------------
-- Menu principal
-- ---------------------------------------------------------------------------
local function GetMyVehicle()
    if not SVMOD then return end
    local v = LocalPlayer():GetVehicle()
    if not IsValid(v) then return end
    if SVMOD:IsVehicle(v) and v.SV_GetDriverSeat then
        local main = v:SV_GetDriverSeat()
        if IsValid(main) and main.SV_Data then return main, v end
    end
    local parent = v:GetParent()
    if IsValid(parent) and SVMOD:IsVehicle(parent) and parent.SV_Data then
        return parent, v
    end
end

function SF5Menu:BuildMain(vFrame)

    local ply = LocalPlayer()
    vFrame:SetPath({ "Menu principal" })

    -- Fiche du joueur
    vFrame:AddBlock(Sunset:RY(62), function(pnl, w, h)
        local C = Col()
        local x = Sunset:RX(14)
        local r = Sunset:RY(18)
        local cy = h / 2
        -- Photo Steam dans un liseré orange (initiales si elle ne peut pas s'afficher)
        draw.RoundedBox(r, x, cy - r, r * 2, r * 2, C.Acc2)
        local iIn = Sunset:RY(2)
        if not (Sunset.GTAAvatar and Sunset.GTAAvatar(ply, x + iIn, cy - r + iIn, r * 2 - iIn * 2, pnl)) then
            draw.SimpleText(Initials(ply:Nick()), Font("Bold", 15), x + r, cy, C.TxtSel, 1, 1)
        end
        x = x + r * 2 + Sunset:RX(12)

        local sJob = ply.getDarkRPVar and (ply:getDarkRPVar("job") or "") or ""
        local xRight = w - Sunset:RX(14)
        local iMoney = ply.getDarkRPVar and (ply:getDarkRPVar("money") or 0) or 0
        draw.SimpleText(Sunset:FormatMoney(iMoney), Font("Bold", 16), xRight, cy - Sunset:RY(9), C.Green, 2, 1)
        if SBuy and ply.GetSunCoins then
            draw.SimpleText(Sunset:FormatCoins(tonumber(ply:GetSunCoins()) or 0) .. " SunCoins", Font("Medium", 14), xRight, cy + Sunset:RY(10), C.Gold, 2, 1)
        end

        draw.SimpleText(ply:Nick(), Font("Medium", 18), x, cy - Sunset:RY(9), C.Txt, 0, 1)
        draw.SimpleText(sJob .. "  ·  " .. GradeName(ply), Font("Medium", 14), x, cy + Sunset:RY(10), C.Muted, 0, 1)
    end)

    if (SF5Menu.iCinema or 0) ~= 0 then
        vFrame:AddRow({
            sLabel = "Quitter le mode cinéma", sIcon = "glasses",
            cColor = Color(255, 177, 85),
            sDesc = "Le HUD et les noms reviennent.",
            fcAction = function()
                SF5Menu:SetCinema(0)
                vFrame:RefreshPage()
                vFrame:Flash("Mode cinéma coupé.", true)
            end
        })
    end

    if GetMyVehicle() then
        PageRow(vFrame, { sLabel = "Mon véhicule", sIcon = "car", sDesc = "Essence, état, verrou, phares, clignotants et passagers." },
            "vehicule", function(v) SF5Menu:BuildVehicle(v) end)
    end

    PageRow(vFrame, { sLabel = "Informations", sIcon = "wallet", sDesc = "Ton argent, ta banque, tes SunCoins et ton temps de jeu." },
        "infos", function(v) SF5Menu:BuildInfos(v) end)
    PageRow(vFrame, { sLabel = "Animations", sIcon = "sparkle", sDesc = "Saluer, applaudir, danser… Tout le monde autour de toi le voit." },
        "anims", function(v) SF5Menu:BuildAnimations(v) end)
    PageRow(vFrame, { sLabel = "Actions rapides", sIcon = "zap", sDesc = "Jeter ton arme, supprimer tes props, copier ton SteamID…" },
        "actions", function(v) SF5Menu:BuildActions(v) end)
    PageRow(vFrame, { sLabel = "Options", sIcon = "bulb", sDesc = "Affichage, sons, graphismes, caméra… Tes réglages sont gardés." },
        "options", function(v) SF5Menu:BuildOptions(v) end)

    vFrame:AddSeparator("Aide et liens")

    vFrame:AddRow({
        sLabel = "Ouvrir un ticket", sIcon = "chat", cIcon = Color(255, 93, 108),
        sPill = "Aide staff", cPill = cPillRed, cPillTxt = Color(255, 138, 149),
        sDesc = "Un problème avec un joueur, ou un bug ? Écris-le, un staff te répond.",
        fcAction = function()
            vFrame:CustomRemove()
            SF5Menu:OpenTicketMenu()
        end
    })
    PageRow(vFrame, { sLabel = "Aide : touches et commandes", sIcon = "help", sDesc = "Toutes les touches utiles du serveur." },
        "aide", function(v) SF5Menu:BuildHelp(v) end)
    vFrame:AddRow({
        sLabel = "Boutique", sIcon = "cart", cIcon = Color(255, 194, 75), sHint = "Ouvre le site",
        sDesc = "La boutique du serveur s'ouvre dans le navigateur de Steam.",
        fcAction = function()
            vFrame:CustomRemove()
            gui.OpenURL("https://sunsetgames.fr/boutique-easyrp/")
        end
    })
    vFrame:AddRow({
        sLabel = "Discord", sIcon = "users", cIcon = Color(143, 155, 255), sHint = "Ouvre le site",
        sDesc = "Les annonces, les events et l'aide entre joueurs.",
        fcAction = function()
            vFrame:CustomRemove()
            gui.OpenURL("https://discord.gg/mPabjxarMP")
        end
    })

end

-- ---------------------------------------------------------------------------
-- Informations
-- ---------------------------------------------------------------------------
function SF5Menu:BuildInfos(vFrame)

    local ply = LocalPlayer()
    local C = Col()
    vFrame:SetPath({ "Menu", "Informations" })

    local function Info(sLabel, fcValue, cValue)
        vFrame:AddRow({ sType = "info", sLabel = sLabel, fcValue = fcValue, cValue = cValue })
    end

    Info("Nom RP", function() return ply:Nick() end)
    Info("Métier", function() return ply.getDarkRPVar and ply:getDarkRPVar("job") or "" end)
    Info("Grade", function() return GradeName(ply) end)
    Info("Argent", function() return Sunset:FormatMoney(ply.getDarkRPVar and ply:getDarkRPVar("money") or 0) end, C.Green)

    if SlownLS and SlownLS.ATM and ply.SlownLS_ATM_Balance then
        Info("Argent en banque", function() return Sunset:FormatMoney(ply:SlownLS_ATM_Balance()) end, C.Green)
    end
    if SBuy and ply.GetSunCoins then
        Info("SunCoins", function() return Sunset:FormatCoins(tonumber(ply:GetSunCoins()) or 0) end, C.Gold)
    end
    if SAFK and ply.GetAFKCoins then
        Info("AFKCoins", function() return Sunset:FormatCoins(tonumber(ply:GetAFKCoins()) or 0) end)
    end
    if sam and ply.sam_get_play_time then
        Info("Temps sur le serveur", function() return Sunset:SecondsToTime(tonumber(ply:sam_get_play_time()) or 0) end)
    end

end

-- ---------------------------------------------------------------------------
-- Animations
-- ---------------------------------------------------------------------------
local fNextAnim = 0

function SF5Menu:BuildAnimations(vFrame)

    vFrame:SetPath({ "Menu", "Animations" })

    -- Jouées par le serveur (server/sv_network.lua) : l'arme est rangée
    for i, t in ipairs(SF5Menu.Config.Animations or {}) do
        if t.sSeq or t.iAct then
            vFrame:AddRow({
                sLabel = t.sName, sIcon = "sparkle",
                sPill = t.bAjout and "nouveau" or nil, cPill = cPillNew,
                sDesc = "Tout le monde autour de toi le voit. Ton arme est rangée pendant l'animation : la ressortir l'arrête.",
                sEnterLabel = "Jouer",
                fcAction = function()
                    if CurTime() < fNextAnim then return end
                    fNextAnim = CurTime() + 1
                    SF5Menu:PlayAnim(i)
                end
            })
        end
    end

    vFrame:AddSeparator()
    vFrame:AddRow({
        sLabel = "Arrêter l'animation", sIcon = "x",
        sDesc = "Coupe l'animation en cours, par exemple une danse.",
        fcAction = function()
            SF5Menu:PlayAnim(0)
            vFrame:Flash("Animation arrêtée.", true)
        end
    })

end

-- ---------------------------------------------------------------------------
-- Actions rapides
-- ---------------------------------------------------------------------------
function SF5Menu:BuildActions(vFrame)

    vFrame:SetPath({ "Menu", "Actions rapides" })

    for _, t in ipairs(SF5Menu.Config.ActionsMenu or {}) do
        if not t.fcShow or t.fcShow() then
            vFrame:AddRow({
                sLabel = t.sName, sIcon = t.sIcon, sDesc = t.sDesc, bConfirm = t.bConfirm,
                fcAction = function(vRow, vF)
                    local sMsg = t.fcAction and t.fcAction(vF)
                    if isstring(sMsg) and IsValid(vF) then vF:Flash(sMsg, true) end
                end
            })
        end
    end

end

-- ---------------------------------------------------------------------------
-- Options
-- ---------------------------------------------------------------------------
function SF5Menu:BuildOptions(vFrame)

    vFrame:SetPath({ "Menu", "Options" })

    -- Qualité des effets (14/12/2026). Le dernier choix, « Perso », n'est
    -- jamais choisi : on l'atteint seulement en sortant d'un bout de la liste
    -- (Ultra → Perso ou Basse → Perso), donc on passe à l'autre bout.
    local tChoixQualite = {}
    for _, q in ipairs(SF5Menu.tQualites) do tChoixQualite[#tChoixQualite + 1] = { q.label, q.id } end
    tChoixQualite[#tChoixQualite + 1] = { "Perso", "perso" }
    local tPerso = tChoixQualite[#tChoixQualite]
    local sPremier, sDernier = tChoixQualite[1][2], tChoixQualite[#tChoixQualite - 1][2]

    vFrame:AddRow({
        sType = "choice", sLabel = "Qualité des effets", sIcon = "sparkle", sPill = "nouveau", cPill = cPillNew,
        tChoices = tChoixQualite,
        sDesc = function()
            local sFin = " Tu peux ensuite régler chaque effet dans Graphismes."
            if SF5Menu.CV.PC:GetBool() then
                return "Le mode PC modeste est actif. Choisir un niveau le coupe et règle tous les effets d'un coup." .. sFin
            end
            local q = SF5Menu.GetQualiteInfo(SF5Menu.GetQualite())
            if not q then
                return "Perso : tu as changé des réglages toi-même. Choisis un niveau pour tout régler d'un coup." .. sFin
            end
            return q.label .. " : " .. q.desc .. sFin
        end,
        fcGet = function()
            tPerso[1] = SF5Menu.CV.PC:GetBool() and "PC modeste" or "Perso"
            return SF5Menu.GetQualite()
        end,
        fcSet = function(v, vRow, vF)
            if v == "perso" then
                local sCur = SF5Menu.GetQualite()
                if sCur == sDernier then v = sPremier
                elseif sCur == sPremier then v = sDernier
                else return end
            end
            local bPC = SF5Menu:SetQualite(v)
            local q = SF5Menu.GetQualiteInfo(v)
            if q and IsValid(vF) then
                vF:Flash("Qualité " .. q.label .. " appliquée" .. (bPC and ", mode PC modeste coupé." or "."), true)
            end
        end
    })

    vFrame:AddRow({
        sType = "toggle", sLabel = "Mode PC modeste", sIcon = "zap", sHint = "Tout baisser d'un coup",
        sDesc = "Coupe la neige, les feuilles, le brouillard, les filtres de couleur, les routes HD, les ombres des menus et la fumée des armes, et réduit la distance des tags. Le couper remet tes réglages d'avant.",
        fcGet = function() return SF5Menu.CV.PC:GetBool() end,
        fcSet = function(b, vRow, vF)
            SF5Menu:SetPCModeste(b)
            vF:Flash(b and "Mode PC modeste activé." or "Tes réglages d'avant sont revenus.", true)
        end
    })

    vFrame:AddSeparator("Réglages")

    PageRow(vFrame, { sLabel = "Affichage", sIcon = "glasses", sHint = "HUD, filtres, cinéma" }, "opt_affichage", function(v) SF5Menu:BuildOptDisplay(v) end)
    PageRow(vFrame, { sLabel = "Sons et voix", sIcon = "megaphone", sHint = "Voix, télés, musiques" }, "opt_sons", function(v) SF5Menu:BuildOptSound(v) end)
    PageRow(vFrame, { sLabel = "Graphismes", sIcon = "sun", sHint = "Saisons, filtres" }, "opt_graph", function(v) SF5Menu:BuildOptGraphics(v) end)
    PageRow(vFrame, { sLabel = "Caméra", sIcon = "crosshair", sHint = "Vue, épaule" }, "opt_camera", function(v) SF5Menu:BuildOptCamera(v) end)
    if SF5Menu.Has("sitting_ground_sit") or SF5Menu.Has("sitting_allow_on_me") then
        PageRow(vFrame, { sLabel = "S'asseoir", sIcon = "home", sHint = "Par terre, touche Alt" }, "opt_sit", function(v) SF5Menu:BuildOptSit(v) end)
    end

    vFrame:AddSeparator("Autre")

    vFrame:AddRow({
        sLabel = "Remettre les réglages par défaut", sIcon = "arrowl", bConfirm = true,
        sConfirm = "Appuie encore sur Entrée : tous tes réglages reviennent comme au début.",
        sDesc = "Si tu as tout déréglé : tout revient comme à ta première connexion.",
        fcAction = function(vRow, vF)
            SF5Menu:ResetSettings()
            vF:Flash("Réglages remis par défaut.", true)
        end
    })

end

function SF5Menu:BuildOptDisplay(vFrame)

    local CV = SF5Menu.CV
    vFrame:SetPath({ "Options", "Affichage" })

    -- Convar créée par le HUD (opti_sunset_hud, fin de cl_design.lua)
    CvarChoice(vFrame, "sunset_hud_style", {
        sLabel = "Style du HUD", sPill = "nouveau", cPill = cPillNew,
        tChoices = { { "Épuré", 0 }, { "Capsules", 1 }, { "Anneaux", 2 }, { "Tuiles", 3 }, { "Dock", 4 }, { "Ancien", 5 } },
        sDesc = "L'apparence de ta vie, ton armure, ta faim, ton argent et tes munitions. Change de style ici : tu vois le résultat tout de suite. « Ancien » remet le HUD d'avant."
    })

    vFrame:AddRow({
        sType = "toggle", sLabel = "HUD", sDesc = "Ton nom, ton métier, ton argent et le logo du serveur. La vie et les munitions restent affichées.",
        fcGet = function() return CV.HUD:GetBool() end,
        fcSet = function(b) RunConsoleCommand("sunset_f6_hud", b and "1" or "0") end
    })

    -- Convar créée par le HUD (opti_sunset_hud, cl_hooks.lua)
    CvarChoice(vFrame, "sunset_rappel_touches", {
        sLabel = "Rappel des touches", sPill = "nouveau", cPill = cPillNew,
        tChoices = { { "Auto", 0 }, { "Complet", 1 }, { "Touches seules", 2 }, { "Caché", 3 } },
        sDesc = "F1 Boutique, F4 Métiers, F6 Menu perso en haut à gauche. Auto : complet au début, puis seulement les touches."
    })

    local tJobHud = {}
    for _, s in ipairs({ "taxi_hud", "pompier_hud", "journal_hud" }) do
        if SF5Menu.Has(s) then tJobHud[#tJobHud + 1] = s end
    end
    if #tJobHud > 0 then
        vFrame:AddRow({
            sType = "toggle", sLabel = "HUD de mon métier", sHint = "Taxi, pompier, journaliste",
            sDesc = "Le récapitulatif en haut à gauche quand tu es taxi, pompier ou journaliste.",
            fcGet = function()
                for _, s in ipairs(tJobHud) do
                    if not SF5Menu.GetBool(s) then return false end
                end
                return true
            end,
            fcSet = function(b)
                for _, s in ipairs(tJobHud) do SF5Menu.Set(s, b) end
            end
        })
    end

    CvarToggle(vFrame, "sunseteasy_speedo", { sLabel = "Compteur de vitesse", sDesc = "La vitesse en bas de l'écran quand tu conduis." })

    vFrame:AddRow({
        sType = "toggle", sLabel = "Noms au-dessus des joueurs", sDesc = "Le nom et la barre de vie au-dessus des autres joueurs.",
        fcGet = function() return CV.Noms:GetBool() end,
        fcSet = function(b) RunConsoleCommand("sunset_f6_noms", b and "1" or "0") end
    })

    vFrame:AddRow({
        sType = "toggle", sLabel = "Compteur de FPS", sPill = "nouveau", cPill = cPillNew,
        sDesc = "Tes images par seconde en haut à droite de l'écran.",
        fcGet = function() return CV.FPS:GetBool() end,
        fcSet = function(b) RunConsoleCommand("sunset_f6_fps", b and "1" or "0") end
    })

    vFrame:AddSeparator("Photos et vidéos")

    -- Filtres définis dans cl_settings.lua (SF5Menu.tFiltres)
    local tChoixFiltres = {}
    for _, f in ipairs(SF5Menu.tFiltres or {}) do tChoixFiltres[#tChoixFiltres + 1] = { f.label, f.id } end

    vFrame:AddRow({
        sType = "choice", sLabel = "Filtre photo", sPill = "nouveau", cPill = cPillNew,
        tChoices = tChoixFiltres,
        sDesc = function()
            local f = SF5Menu.GetFiltre()
            if f.id == "aucun" then
                return "Des filtres comme sur les applis photo : Doré, Vintage, Noir et blanc… Change avec les flèches et regarde le décor derrière le menu : le rendu change en direct."
            end
            return f.label .. " : " .. f.desc .. " Le menu et le HUD ne sont pas filtrés. Le filtre reste quand tu te reconnectes."
        end,
        fcGet = function() return SF5Menu.GetFiltre().id end,
        fcSet = function(v) RunConsoleCommand("sunset_f6_filtre", v) end
    })

    vFrame:AddRow({
        sType = "slider", sLabel = "Force du filtre", iMin = 10, iMax = 100, iStep = 10,
        sDesc = "Dose le filtre : à 100 %, il est complet ; plus bas, il est plus léger.",
        fcDisabled = function() return SF5Menu.GetFiltre().id == "aucun" end,
        fcGet = function() return CV.FiltreForce:GetInt() end,
        fcSet = function(v) RunConsoleCommand("sunset_f6_filtre_force", tostring(v)) end
    })

    vFrame:AddRow({
        sType = "choice", sLabel = "Mode cinéma", sPill = "nouveau", cPill = cPillNew,
        tChoices = { { "Coupé", 0 }, { "Sans HUD", 1 }, { "Bandes noires", 2 } },
        sDesc = function()
            local i = SF5Menu.iCinema or 0
            if i == 1 then
                return "Sans HUD : le HUD, les noms au-dessus des joueurs et les notifications sont cachés pour filmer ou faire une capture. Pour tout remettre : F6."
            elseif i == 2 then
                return "Bandes noires : comme « Sans HUD », avec des bandes en haut et en bas comme au cinéma. Pour tout remettre : F6."
            end
            return "Pour filmer ou faire une belle capture : cache le HUD, les noms et les notifications, avec ou sans bandes noires. Ça s'enlève tout seul à la reconnexion."
        end,
        fcGet = function() return SF5Menu.iCinema or 0 end,
        fcSet = function(v) SF5Menu:SetCinema(v) end
    })

end

function SF5Menu:BuildOptSound(vFrame)

    vFrame:SetPath({ "Options", "Sons et voix" })

    vFrame:AddRow({
        sType = "slider", sLabel = "Volume des voix", iMin = 0, iMax = 100, iStep = 10,
        sDesc = "Le volume des autres joueurs quand ils parlent.",
        fcGet = function() return SF5Menu.CV.Voix:GetInt() end,
        fcSet = function(v) RunConsoleCommand("sunset_f6_voix", tostring(v)) end
    })

    if SF5Menu.Has("cz_musicvolume") and SF5Menu.Has("cz_musictoggle") then
        vFrame:AddRow({
            sType = "slider", sLabel = "Musique des zones", iMin = 0, iMax = 100, iStep = 10,
            sDesc = "La musique qui se lance quand tu entres dans certaines zones. 0 % = coupée.",
            fcGet = function()
                if SF5Menu.GetNum("cz_musictoggle", 0) ~= 0 then return 0 end
                return math.Round(SF5Menu.GetNum("cz_musicvolume", 1) * 100)
            end,
            fcSet = function(v)
                if v <= 0 then
                    SF5Menu.Set("cz_musictoggle", 1)
                else
                    SF5Menu.Set("cz_musictoggle", 0)
                    SF5Menu.Set("cz_musicvolume", ("%.2f"):format(v / 100))
                end
            end
        })
    end

    CvarSlider01(vFrame, "mediaplayer_volume", { sLabel = "Son des télévisions", iStep = 5, sDesc = "Les télés, les radios et les vidéos YouTube en jeu." })
    CvarSlider01(vFrame, "saisons_sons", { sLabel = "Ambiance de saison", sDesc = "Le vent, les cloches et les sons des décors de saison." })
    CvarToggle(vFrame, "sunset_purge_sons", { sLabel = "Sons de la purge", sDesc = "La sirène et les cris pendant la purge." })
    CvarToggle(vFrame, "mediaplayer_mute_unfocused", { sLabel = "Couper les télés si je change de fenêtre", sDesc = "Le son des télés se coupe quand Garry's Mod n'est plus au premier plan." })

    vFrame:AddSeparator("Joueurs")

    PageRow(vFrame, { sLabel = "Couper la voix d'un joueur", sIcon = "mute", sHint = "Pour moi seulement",
        sDesc = "Tu n'entends plus ce joueur. Lui ne le sait pas." },
        "mute", function(v) SF5Menu:BuildMuteList(v) end)

end

function SF5Menu:BuildMuteList(vFrame)

    local me = LocalPlayer()
    vFrame:SetPath({ "Sons et voix", "Couper une voix" })

    local tPlayers = {}
    local vMe = me:GetPos()
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= me and not ply:IsBot() then
            tPlayers[#tPlayers + 1] = { ply = ply, fDist = vMe:DistToSqr(ply:GetPos()) }
        end
    end
    table.sort(tPlayers, function(a, b) return a.fDist < b.fDist end)

    if #tPlayers == 0 then
        vFrame:AddSeparator("Personne d'autre n'est connecté")
        return
    end

    vFrame:AddSeparator("Les plus proches en premier")

    for i, t in ipairs(tPlayers) do
        if i > 40 then break end
        local ply = t.ply
        vFrame:AddRow({
            sType = "toggle",
            sLabel = function() return IsValid(ply) and ply:Nick() or "Joueur parti" end,
            sSub = function() return IsValid(ply) and ("à " .. Meters(me:GetPos():Distance(ply:GetPos()))) or "" end,
            sDesc = "Interrupteur orange : tu n'entends plus sa voix. Lui ne le sait pas.",
            fcGet = function() return IsValid(ply) and ply:IsMuted() or false end,
            fcSet = function(b) if IsValid(ply) then ply:SetMuted(b) end end
        })
    end

end

function SF5Menu:BuildOptGraphics(vFrame)

    vFrame:SetPath({ "Options", "Graphismes" })

    if SF5Menu.Has("saisons_qualite") then
        vFrame:AddSeparator("Saisons")
        CvarChoice(vFrame, "saisons_qualite", {
            sLabel = "Neige et feuilles qui tombent",
            tChoices = { { "Aucune", 0 }, { "Réduit", 1 }, { "Complet", 2 } },
            sDesc = "Moins de flocons et de feuilles : gros gain de FPS sur les petits PC, surtout en ville."
        })
        CvarToggle(vFrame, "saisons_decors", { sLabel = "Décorations de saison", sDesc = "Sapins, guirlandes, citrouilles… selon la saison." })
        CvarToggle(vFrame, "saisons_textures", { sLabel = "Végétation et sols de saison", sDesc = "Les arbres et le sol changent de couleur avec la saison." })
        CvarToggle(vFrame, "saisons_brouillard", { sLabel = "Brouillard", sDesc = "La brume de saison au loin." })
        CvarToggle(vFrame, "saisons_filtre", { sLabel = "Filtre de couleur de saison", sDesc = "La teinte de l'image selon la saison." })
    end

    vFrame:AddSeparator("Image")

    if SF5Menu.Has("sunset_visuel_intensity") and SF5Menu.Has("sunset_visuel_enabled") then
        vFrame:AddRow({
            sType = "slider", sLabel = "Filtres visuels Sunset", iMin = 0, iMax = 150, iStep = 10,
            sDesc = "Les couleurs du serveur. 0 % = le rendu normal de Garry's Mod, un peu plus de FPS.",
            fcGet = function()
                if not SF5Menu.GetBool("sunset_visuel_enabled") then return 0 end
                return math.Round(SF5Menu.GetNum("sunset_visuel_intensity", 100))
            end,
            fcSet = function(v)
                if v <= 0 then
                    SF5Menu.Set("sunset_visuel_enabled", 0)
                else
                    SF5Menu.Set("sunset_visuel_enabled", 1)
                    SF5Menu.Set("sunset_visuel_intensity", v)
                end
            end
        })
    end

    CvarChoice(vFrame, "cl_sunset_tag_distance", {
        sLabel = "Distance des tags",
        tChoices = { { "Proche", 1000 }, { "Moyenne", 2000 }, { "Loin", 3000 }, { "Très loin", 5000 } },
        sDesc = "Jusqu'où tu vois les graffitis des joueurs. Plus proche = plus de FPS."
    })
    CvarToggle(vFrame, "mediaplayer_draw_thumbnails", { sLabel = "Images des télévisions éteintes", sDesc = "L'image de la dernière vidéo sur les télés éteintes." })
    CvarChoice(vFrame, "pompier_qualite", {
        sLabel = "Qualité du feu (pompiers)",
        tChoices = { { "Bas", 0 }, { "Moyen", 1 }, { "Haut", 2 } },
        sDesc = "Les flammes et la fumée des incendies."
    })

    vFrame:AddSeparator("Performances")

    vFrame:AddRow({
        sType = "toggle", sLabel = "Ombres des menus",
        sDesc = "Les couper donne un peu plus de FPS. C'était l'option « Performances (FPS) » de l'ancien menu.",
        fcGet = function() return SF5Menu.CV.Ombres:GetBool() end,
        fcSet = function(b) RunConsoleCommand("sunset_f6_ombres", b and "1" or "0") end
    })
    CvarToggle(vFrame, "cl_multicore", { sLabel = "Multicœur", sHint = "Plus de FPS",
        sDesc = "Utilise plusieurs cœurs du processeur : plus de FPS sur la plupart des PC. À couper seulement si tu as des crashs." })

end

function SF5Menu:BuildOptCamera(vFrame)

    vFrame:SetPath({ "Options", "Caméra" })

    if SF5Menu.Has("simple_thirdperson_enabled") then
        vFrame:AddRow({
            sType = "choice", sLabel = "Vue",
            tChoices = { { "1re personne", false }, { "3e personne", true } },
            sDesc = "Raccourci : F8.",
            fcGet = function() return SF5Menu.GetBool("simple_thirdperson_enabled") end,
            fcSet = function(b) SF5Menu.Set("simple_thirdperson_enabled", b) end
        })
        CvarChoice(vFrame, "simple_thirdperson_cam_distance", {
            sLabel = "Distance de la caméra",
            tChoices = { { "Proche", 50 }, { "Normale", 100 }, { "Loin", 120 } },
            sDesc = "En 3e personne : la caméra plus ou moins loin derrière toi."
        })
        CvarChoice(vFrame, "simple_thirdperson_cam_right", {
            sLabel = "Épaule",
            tChoices = { { "Gauche", -10 }, { "Centre", 0 }, { "Droite", 10 } },
            sDesc = "En 3e personne : la caméra au-dessus de quelle épaule."
        })
        CvarToggle(vFrame, "simple_thirdperson_hide_crosshair", { sLabel = "Viseur en 3e personne", sDesc = "Le petit viseur au centre de l'écran en 3e personne." }, true)
    end

    CvarChoice(vFrame, "svmod_camera_smooth", {
        sLabel = "Caméra de la voiture",
        tChoices = { { "Rigide", 0 }, { "Douce", 0.15 }, { "Très douce", 0.35 } },
        sDesc = "En voiture, vue de l'extérieur : la caméra suit la voiture plus ou moins en douceur."
    })

end

function SF5Menu:BuildOptSit(vFrame)

    vFrame:SetPath({ "Options", "S'asseoir" })

    CvarToggle(vFrame, "sitting_ground_sit", { sLabel = "S'asseoir par terre", sDesc = "Pouvoir s'asseoir directement sur le sol." })
    CvarToggle(vFrame, "sitting_use_walk", { sLabel = "Alt + E pour s'asseoir",
        sDesc = "Coupé : E suffit pour s'asseoir, mais tu risques de t'asseoir sans le vouloir." })
    CvarToggle(vFrame, "sitting_allow_on_me", { sLabel = "Les autres peuvent s'asseoir sur moi", sDesc = "Les autres joueurs peuvent s'asseoir sur ta tête ou tes épaules." })

end

-- ---------------------------------------------------------------------------
-- Aide : touches et commandes
-- ---------------------------------------------------------------------------
function SF5Menu:BuildHelp(vFrame)

    vFrame:SetPath({ "Menu", "Aide" })

    local function Key(sLabel, sKey)
        vFrame:AddRow({ sType = "info", sLabel = sLabel, fcValue = sKey, cValue = Col().Acc1 })
    end

    vFrame:AddSeparator("Touches")
    Key("Boutique du serveur", "F1")
    Key("Participer à un giveaway", "F2")
    Key("Métiers et achats", "F4")
    Key("Ce menu", "F6")
    Key("1re ou 3e personne", "F8")
    Key("Carte", "M")
    Key("Faire un tag", "J")
    Key("S'asseoir", "Alt + E")

    vFrame:AddSeparator("En voiture")
    Key("Verrouiller", "N")
    Key("Klaxon", "R")
    Key("Clignotants", "Clic gauche / droit")
    Key("Warnings", "Virgule")
    Key("Changer de place", "1, 2, 3…")
    Key("Faire descendre un passager", "Alt + 2, 3…")

    vFrame:AddSeparator("Chat")
    Key("Jeter ton arme", "/drop")
    Key("Appeler un service", "!911")

end

-- ---------------------------------------------------------------------------
-- Mon véhicule (SVMod)
-- ---------------------------------------------------------------------------
local function IsPoliceCar(veh)
    return veh.SV_Data and veh.SV_Data.FlashingLights and #veh.SV_Data.FlashingLights > 0
end

-- Les passagers de la voiture, vus côté client (GetDriver n'existe que
-- côté serveur) : les joueurs assis dans un siège accroché à la voiture
local function GetPassengers(veh)
    local t = {}
    for _, p in ipairs(player.GetAll()) do
        local seat = p:GetVehicle()
        if IsValid(seat) and seat ~= veh and seat:GetParent() == veh then
            t[#t + 1] = { ply = p, seat = seat }
        end
    end
    return t
end

local function CountOccupants(veh)
    local n = 0
    for _, p in ipairs(player.GetAll()) do
        local seat = p:GetVehicle()
        if IsValid(seat) and (seat == veh or seat:GetParent() == veh) then n = n + 1 end
    end
    return n
end

-- Numéro de place (comme Alt + chiffre) d'un siège passager
local function SeatIndex(veh, seat)
    local tSeats = veh.SV_Data and veh.SV_Data.Seats
    if not tSeats then return end
    local vPos = seat:GetLocalPos()
    local iBest, fBest
    for i = 2, #tSeats do
        local s = tSeats[i]
        if s and s.Position then
            local d = vPos:DistToSqr(s.Position)
            if not fBest or d < fBest then iBest, fBest = i, d end
        end
    end
    return iBest
end

function SF5Menu:BuildVehicle(vFrame)

    vFrame:SetPath({ "Menu", "Mon véhicule" })

    local veh, mySeat = GetMyVehicle()
    if not IsValid(veh) then
        vFrame:AddSeparator("Tu n'es plus dans une voiture")
        return
    end

    -- Essence, état, places
    local iPlaces, fNextCount = 1, 0
    vFrame:AddBlock(Sunset:RY(60), function(pnl, w, h)
        local C = Col()
        if not IsValid(veh) then return end
        if RealTime() > fNextCount then
            iPlaces, fNextCount = CountOccupants(veh), RealTime() + 0.5
        end
        local tCols = {
            { "ESSENCE", veh.SV_GetPercentFuel and (math.Round(veh:SV_GetPercentFuel()) .. " %") or "?", C.Gold },
            { "ÉTAT", veh.SV_GetPercentHealth and (math.Round(math.Clamp(veh:SV_GetPercentHealth(), 0, 100)) .. " %") or "?", C.Green },
            { "PLACES", iPlaces .. " / " .. ((veh.SV_Data and veh.SV_Data.Seats and #veh.SV_Data.Seats) or "?"), C.Txt },
        }
        local cw = w / 3
        for i, t in ipairs(tCols) do
            local x = (i - 1) * cw + Sunset:RX(14)
            if i > 1 then
                surface.SetDrawColor(255, 255, 255, 20)
                surface.DrawRect((i - 1) * cw, 0, 1, h)
            end
            draw.SimpleText(t[1], Font("Bold", 13), x, h / 2 - Sunset:RY(11), C.Muted, 0, 1)
            draw.SimpleText(t[2], Font("Bold", 18), x, h / 2 + Sunset:RY(9), t[3], 0, 1)
        end
    end)

    local bDriver = (mySeat == veh) and veh.SV_IsDriverSeat and veh:SV_IsDriverSeat()
    if not bDriver then
        vFrame:AddSeparator("Commandes : conducteur seulement")
        return
    end

    local function Gone() return not IsValid(veh) or LocalPlayer():GetVehicle() ~= mySeat end

    vFrame:AddRow({
        sLabel = "Verrouiller ou ouvrir", sIcon = "doors", sDesc = "Ferme ou ouvre les portes. Raccourci au volant : N.",
        fcAction = function(vRow, vF)
            if Gone() then return end
            SVMOD:SwitchLockState()
            vF:Flash("Verrou changé.", true)
        end
    })

    if veh.SV_GetHeadlightsState and SVMOD.SetHeadlightsState then
        vFrame:AddRow({
            sType = "toggle", sLabel = "Phares", sIcon = "bulb", sDesc = "Allume ou éteint les phares de ta voiture.",
            fcGet = function() return IsValid(veh) and veh:SV_GetHeadlightsState() or false end,
            fcSet = function(b) if not Gone() then SVMOD:SetHeadlightsState(b) end end
        })
    end

    if IsPoliceCar(veh) and veh.SV_GetFlashingLightsState and SVMOD.SetFlashingLightsState then
        vFrame:AddRow({
            sType = "toggle", sLabel = "Gyrophares", sIcon = "alert", sDesc = "Raccourci au volant : clic gauche.",
            fcGet = function() return IsValid(veh) and veh:SV_GetFlashingLightsState() or false end,
            fcSet = function(b) if not Gone() then SVMOD:SetFlashingLightsState(b) end end
        })
        if veh.SV_GetSirenState and SVMOD.SetSirenState then
            vFrame:AddRow({
                sType = "toggle", sLabel = "Sirène", sIcon = "megaphone", sDesc = "Raccourci au volant : clic droit.",
                fcGet = function() return IsValid(veh) and veh:SV_GetSirenState() or false end,
                fcSet = function(b) if not Gone() then SVMOD:SetSirenState(b) end end
            })
        end
    end

    if veh.SV_GetHazardLightsState and SVMOD.SetHazardLightsState then
        vFrame:AddRow({
            sType = "toggle", sLabel = "Warnings", sIcon = "alert", sDesc = "Les feux de détresse. Raccourci au volant : virgule.",
            fcGet = function() return IsValid(veh) and veh:SV_GetHazardLightsState() or false end,
            fcSet = function(b) if not Gone() then SVMOD:SetHazardLightsState(b) end end
        })
    end

    if not IsPoliceCar(veh) and veh.SV_GetLeftBlinkerState and SVMOD.SetLeftBlinkerState then
        vFrame:AddRow({
            sType = "choice", sLabel = "Clignotant", sIcon = "arrowl",
            tChoices = { { "Aucun", 0 }, { "Gauche", 1 }, { "Droite", 2 } },
            sDesc = "Raccourci au volant : clic gauche ou clic droit.",
            fcGet = function()
                if not IsValid(veh) then return 0 end
                if veh:SV_GetLeftBlinkerState() then return 1 end
                if veh:SV_GetRightBlinkerState() then return 2 end
                return 0
            end,
            fcSet = function(v)
                if Gone() then return end
                SVMOD:SetLeftBlinkerState(v == 1)
                SVMOD:SetRightBlinkerState(v == 2)
            end
        })
    end

    -- Passagers
    local tPassengers = {}
    for _, t in ipairs(GetPassengers(veh)) do
        local iIndex = SeatIndex(veh, t.seat)
        if iIndex then
            tPassengers[#tPassengers + 1] = { ply = t.ply, iIndex = iIndex }
        end
    end

    if #tPassengers > 0 then
        vFrame:AddSeparator("Passagers")
        for _, t in ipairs(tPassengers) do
            vFrame:AddRow({
                sLabel = "Faire descendre " .. t.ply:Nick(), sIcon = "users", bConfirm = true,
                sConfirm = "Appuie encore sur Entrée pour faire descendre " .. t.ply:Nick() .. ".",
                sDesc = "Le passager sort de la voiture. Raccourci au volant : Alt + " .. t.iIndex .. ".",
                fcAction = function(vRow, vF)
                    if Gone() then return end
                    net.Start("SV_KickSeat")
                        net.WriteUInt(t.iIndex, 4)
                    net.SendToServer()
                    vF:Flash(t.ply:Nick() .. " descend de la voiture.", true)
                    timer.Simple(0.5, function()
                        if IsValid(vF) and vF.tCurPage and vF.tCurPage.sId == "vehicule" then vF:RefreshPage() end
                    end)
                end
            })
        end
    end

end

-- ---------------------------------------------------------------------------
-- Ouvrir un ticket (fenêtre partagée avec le système staff)
-- ---------------------------------------------------------------------------
function SF5Menu:OpenTicketMenu()

    -- Une seule fenêtre « Ouvrir un ticket », celle du système staff (même style que ce menu)
    if SAdmin and SAdmin.OpenTicketMenu then SAdmin:OpenTicketMenu() end

end
]=])
A("addons/opti_sunset_f5menu/lua/","sunset_f5menu/client/cl_network.lua",[=[
-- Le menu s'ouvre et se ferme côté client (client/cl_hooks.lua).
--
-- Animations du F6 (13/12/2026, voir server/sv_network.lua) : la séquence est
-- jouée par son NOM. Jouer l'activité (ce que fait DarkRP) tirait une danse
-- au hasard du pack workshop Custom Taunt, qui réutilise ACT_GMOD_TAUNT_LAUGH
-- et ACT_GMOD_TAUNT_DANCE pour ses propres danses.

net.Receive("SF5Menu:Anim", function()

    local ply = net.ReadEntity()
    local i = net.ReadUInt(6)
    if not IsValid(ply) then return end

    if i == 0 then
        ply:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM)
        return
    end

    local t = SF5Menu.Config.Animations and SF5Menu.Config.Animations[i]
    if not t then return end

    local iSeq = t.sSeq and ply:LookupSequence(t.sSeq) or -1
    if iSeq and iSeq >= 0 then
        ply:AddVCDSequenceToGestureSlot(GESTURE_SLOT_CUSTOM, iSeq, 0, true)
    elseif t.iAct then
        ply:AnimRestartGesture(GESTURE_SLOT_CUSTOM, t.iAct, true)
    end

end)

-- Demande une animation au serveur (0 = arrêter)
function SF5Menu:PlayAnim(i)
    net.Start("SF5Menu:Anim")
        net.WriteUInt(math.Clamp(math.floor(tonumber(i) or 0), 0, 63), 6)
    net.SendToServer()
end
]=])
A("addons/opti_sunset_f5menu/lua/","sunset_f5menu/client/cl_settings.lua",[=[
--[[---------------------------------------------------------------------------
    F6 : réglages du joueur (refonte du 12/12/2026)

    - Les options du F6 sont maintenant des convars sauvegardées : avant, le
      HUD, les noms et le « mode performances » revenaient à zéro à chaque
      connexion (simples variables en mémoire).
    - SF5Menu.GlobalVars reste rempli pour le HUD et la librairie, qui le lisent
      (bShowLocalHUD, bShowPlayerHUD, bFPSActive = ombres coupées).
    - Compteur de FPS, mode cinéma, mode PC modeste, volume des voix,
      voix coupée d'un joueur, remise à zéro des réglages.
    - 13/12/2026 : filtres photo + bandes noires visibles sous le menu.
    - 14/12/2026 : qualité des effets en 4 niveaux (Basse à Ultra).
---------------------------------------------------------------------------]]

SF5Menu = SF5Menu or {}
SF5Menu.GlobalVars = SF5Menu.GlobalVars or {}
local GV = SF5Menu.GlobalVars

local cvHUD    = CreateClientConVar("sunset_f6_hud", "1", true, false, "HUD Sunset (0 = masqué)", 0, 1)
local cvNoms   = CreateClientConVar("sunset_f6_noms", "1", true, false, "Noms au-dessus des joueurs (0 = masqués)", 0, 1)
local cvOmbres = CreateClientConVar("sunset_f6_ombres", "1", true, false, "Ombres des menus et du HUD (0 = coupées, un peu plus de FPS)", 0, 1)
local cvFPS    = CreateClientConVar("sunset_f6_fps", "0", true, false, "Compteur de FPS en haut à droite (1 = affiché)", 0, 1)
local cvVoix   = CreateClientConVar("sunset_f6_voix", "100", true, false, "Volume des voix des autres joueurs, en %", 0, 100)
local cvPC     = CreateClientConVar("sunset_f6_pc_modeste", "0", true, false, "Mode PC modeste (1 = actif)", 0, 1)

SF5Menu.CV = { HUD = cvHUD, Noms = cvNoms, Ombres = cvOmbres, FPS = cvFPS, Voix = cvVoix, PC = cvPC }

-- Mode cinéma : 0 coupé, 1 sans HUD, 2 sans HUD + bandes noires.
-- Jamais sauvegardé : on ne veut pas qu'un joueur revienne sans HUD.
SF5Menu.iCinema = SF5Menu.iCinema or 0

function SF5Menu:SyncGlobalVars()
    GV.bShowLocalHUD = cvHUD:GetBool()
    GV.bShowPlayerHUD = cvNoms:GetBool() and (SF5Menu.iCinema or 0) == 0
    GV.bFPSActive = not cvOmbres:GetBool()
end
SF5Menu:SyncGlobalVars()

for _, s in ipairs({ "sunset_f6_hud", "sunset_f6_noms", "sunset_f6_ombres" }) do
    cvars.AddChangeCallback(s, function() SF5Menu:SyncGlobalVars() end, "SF5Menu")
end

-- ---------------------------------------------------------------------------
-- Petits outils sur les convars des autres addons
-- ---------------------------------------------------------------------------
function SF5Menu.Has(sCvar)
    return ConVarExists(sCvar)
end

function SF5Menu.GetNum(sCvar, fDefault)
    local cv = GetConVar(sCvar)
    if not cv then return fDefault or 0 end
    return cv:GetFloat()
end

function SF5Menu.GetBool(sCvar)
    local cv = GetConVar(sCvar)
    return cv and cv:GetBool() or false
end

function SF5Menu.Set(sCvar, v)
    if not ConVarExists(sCvar) then return end
    if isbool(v) then v = v and 1 or 0 end
    RunConsoleCommand(sCvar, tostring(v))
end

-- ---------------------------------------------------------------------------
-- Compteur de FPS
-- ---------------------------------------------------------------------------
local iFrames, fStart, iFPS = 0, 0, 0
local cFpsBg = Color(10, 13, 28, 215)
local cGood, cMid, cBad = Color(46, 230, 168), Color(255, 194, 75), Color(255, 93, 108)
local sFpsFont
hook.Add("Sunset:Library:OnScreenSizeChanged", "SF5Menu:PoliceFPS", function() sFpsFont = nil end)

hook.Add("HUDPaint", "SF5Menu:CompteurFPS", function()

    if not cvFPS:GetBool() then return end

    local t = RealTime()
    iFrames = iFrames + 1
    if t - fStart >= 0.5 then
        iFPS = math.Round(iFrames / (t - fStart))
        iFrames, fStart = 0, t
    end

    local sText = iFPS .. " FPS"
    sFpsFont = sFpsFont or Sunset:CreateFont("Bold", 16) or "DermaDefault"
    surface.SetFont(sFpsFont)
    local tw, th = surface.GetTextSize(sText)
    local w, h = tw + Sunset:RX(20), th + Sunset:RY(8)
    local x, y = ScrW() - w - Sunset:RX(16), Sunset:RY(16)

    draw.RoundedBox(6, x, y, w, h, cFpsBg)
    draw.SimpleText(sText, sFpsFont, x + w / 2, y + h / 2, iFPS >= 60 and cGood or (iFPS >= 30 and cMid or cBad), 1, 1)

end)

-- ---------------------------------------------------------------------------
-- Mode cinéma
-- ---------------------------------------------------------------------------
function SF5Menu:SetCinema(iMode)
    SF5Menu.iCinema = math.Clamp(math.floor(tonumber(iMode) or 0), 0, 2)
    SF5Menu:SyncGlobalVars()
    if IsValid(g_VoicePanelList) then
        g_VoicePanelList:SetVisible(SF5Menu.iCinema == 0)
    end
end

-- « CHudGMod » coupé = plus aucun HUDPaint (HUD Sunset, DarkRP, addons)
hook.Add("HUDShouldDraw", "SF5Menu:ModeCinema", function()
    if (SF5Menu.iCinema or 0) ~= 0 then return false end
end)

-- ---------------------------------------------------------------------------
-- Filtres photo (inspirés des filtres des applis photo) et bandes noires du
-- mode cinéma (13/12/2026).
-- Tout est dessiné sur le décor, SOUS le HUD et les menus : le F6 reste net
-- et le joueur voit le rendu en direct derrière lui. Avant, les bandes
-- étaient en DrawOverlay et cachées tant que le F6 était ouvert : on ne
-- voyait jamais rien en les choisissant.
--
-- Réglages d'un filtre (tous facultatifs, « neutre » si absent) :
--   sat  saturation (1 = normal, 0 = noir et blanc)
--   k    contraste autour du gris moyen (1 = normal)
--   b    luminosité ajoutée (0 = normal)
--   mul  teinte multipliée {r, g, b} : colore l'image, les noirs restent noirs
--   scr  teinte « écran » {r, g, b} : colore et éclaircit les zones sombres
--   fade voile {r, g, b, a} posé sur toute l'image (a de 0 à 1)
--   vig  coins assombris (0 à 1)
-- ---------------------------------------------------------------------------
local cvFiltre = CreateClientConVar("sunset_f6_filtre", "aucun", true, false, "Filtre photo de l'écran (aucun, eclat, dore, rose, givre, vintage, pastel, cine, neon, sepia, nb, noir)")
local cvForce  = CreateClientConVar("sunset_f6_filtre_force", "100", true, false, "Force du filtre photo, en %", 10, 100)
SF5Menu.CV.Filtre, SF5Menu.CV.FiltreForce = cvFiltre, cvForce

SF5Menu.tFiltres = {
    { id = "aucun",   label = "Aucun",
      desc = "L'image normale du serveur." },
    { id = "eclat",   label = "Éclat",
      desc = "Couleurs vives et plus de contraste : l'image claque.",
      sat = 1.3, k = 1.12, scr = { 0, 6, 14 }, vig = 0.18 },
    { id = "dore",    label = "Doré",
      desc = "Lumière chaude de fin de journée, comme au coucher du soleil.",
      sat = 1.12, k = 1.04, b = 0.01, mul = { 255, 232, 196 }, scr = { 42, 22, 0 }, vig = 0.22 },
    { id = "rose",    label = "Rosé",
      desc = "Une touche rose et douce, ambiance été.",
      sat = 1.02, k = 0.95, b = 0.01, mul = { 255, 228, 236 }, scr = { 48, 16, 30 } },
    { id = "givre",   label = "Givré",
      desc = "Tons froids et bleutés, parfait avec la neige.",
      sat = 0.85, k = 1.04, b = 0.01, mul = { 222, 238, 255 }, scr = { 0, 12, 34 } },
    { id = "vintage", label = "Vintage",
      desc = "Couleurs passées et voile crème, comme une vieille photo de vacances.",
      sat = 0.7, k = 0.9, mul = { 255, 236, 204 }, fade = { 245, 224, 186, 0.14 }, vig = 0.32 },
    { id = "pastel",  label = "Pastel",
      desc = "Doux et lumineux, avec peu de contraste.",
      sat = 0.8, k = 0.85, b = 0.03, fade = { 255, 248, 240, 0.12 } },
    { id = "cine",    label = "Ciné",
      desc = "Ombres bleu-vert et tons chauds, façon film d'action.",
      sat = 1.1, k = 1.08, mul = { 255, 236, 212 }, scr = { 0, 36, 46 }, vig = 0.25 },
    { id = "neon",    label = "Néon",
      desc = "Violet et bleu électrique, pour les photos de nuit.",
      sat = 1.35, k = 1.1, b = -0.02, mul = { 236, 206, 255 }, scr = { 40, 0, 62 }, vig = 0.3 },
    { id = "sepia",   label = "Sépia",
      desc = "Tons bruns d'une photo d'époque.",
      sat = 0, k = 0.95, mul = { 255, 224, 178 }, scr = { 40, 20, 0 }, vig = 0.25 },
    { id = "nb",      label = "Noir et blanc",
      desc = "Noir et blanc doux, sans aucune couleur.",
      sat = 0, k = 1.02 },
    { id = "noir",    label = "Noir intense",
      desc = "Noir et blanc très contrasté, ambiance film policier.",
      sat = 0, k = 1.35, b = -0.03, vig = 0.4 },
}

local tFiltreById = {}
for _, f in ipairs(SF5Menu.tFiltres) do tFiltreById[f.id] = f end

function SF5Menu.GetFiltre()
    return tFiltreById[cvFiltre:GetString()] or SF5Menu.tFiltres[1]
end

-- Valeurs finales calculées une fois par changement de réglage, jamais par image
local tFiltre
-- Toujours passer les 9 champs : DrawColorModify garde sinon la valeur
-- laissée par le dernier addon qui l'a appelé.
local tCM = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

function SF5Menu:ComputeFiltre()
    local f = SF5Menu.GetFiltre()
    if f.id == "aucun" then tFiltre = nil return end

    local s = math.Clamp(cvForce:GetInt(), 10, 100) / 100
    local k = Lerp(s, 1, f.k or 1)
    local t = {
        sat = Lerp(s, 1, f.sat or 1),
        k = k,
        -- le contraste de GMod multiplie les couleurs : on recentre sur le gris
        b = (f.b or 0) * s + 0.5 * (1 - k),
        vig = (f.vig or 0) * s,
    }
    if f.mul then t.mul = { Lerp(s, 255, f.mul[1]), Lerp(s, 255, f.mul[2]), Lerp(s, 255, f.mul[3]) } end
    if f.scr then t.scr = { f.scr[1] * s, f.scr[2] * s, f.scr[3] * s } end
    if f.fade then t.fade = Color(f.fade[1], f.fade[2], f.fade[3], f.fade[4] * 255 * s) end
    tFiltre = t
end
SF5Menu:ComputeFiltre()

for _, s in ipairs({ "sunset_f6_filtre", "sunset_f6_filtre_force" }) do
    cvars.AddChangeCallback(s, function() SF5Menu:ComputeFiltre() end, "SF5Menu")
end

-- Bandes au format cinémascope (2,39:1), entre 6 % et 14 % de l'écran
local function BarHeight(w, h)
    return math.floor(math.Clamp((h - w / 2.39) / 2, h * 0.06, h * 0.14))
end

local mGradL, mGradR = Material("vgui/gradient-l"), Material("vgui/gradient-r") -- opaques à gauche / à droite
local mGradU, mGradD = Material("vgui/gradient-u"), Material("vgui/gradient-d") -- opaques en haut / en bas
local fBars = 0

hook.Add("RenderScreenspaceEffects", "SF5Menu:FiltresPhoto", function()

    -- Pas dans les rendus secondaires (caméras, écrans de télé…)
    if render.GetRenderTarget() ~= nil then return end

    fBars = math.Approach(fBars, SF5Menu.iCinema == 2 and 1 or 0, FrameTime() * 2.5)
    local t = tFiltre
    if not t and fBars <= 0 then return end

    if t then
        tCM["$pp_colour_brightness"] = t.b
        tCM["$pp_colour_contrast"] = t.k
        tCM["$pp_colour_colour"] = t.sat
        DrawColorModify(tCM)
    end

    local w, h = ScrW(), ScrH()
    cam.Start2D()

    if t then
        -- Teinte multipliée (résultat = image × couleur). L'alpha ne compte pas
        -- avec ce mélange : il est bas pour rester discret si le mélange
        -- n'était pas pris en compte.
        if t.mul then
            render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
            surface.SetDrawColor(t.mul[1], t.mul[2], t.mul[3], 40)
            surface.DrawRect(0, 0, w, h)
            render.OverrideBlend(false)
        end
        -- Teinte « écran » (résultat = 1 - (1 - image) × (1 - couleur))
        if t.scr then
            render.OverrideBlend(true, BLEND_ONE_MINUS_DST_COLOR, BLEND_ONE, BLENDFUNC_ADD)
            surface.SetDrawColor(t.scr[1], t.scr[2], t.scr[3], 40)
            surface.DrawRect(0, 0, w, h)
            render.OverrideBlend(false)
        end
        if t.fade then
            surface.SetDrawColor(t.fade)
            surface.DrawRect(0, 0, w, h)
        end
        if t.vig > 0 then
            local vw, vh = math.floor(w * 0.3), math.floor(h * 0.35)
            surface.SetDrawColor(0, 0, 0, t.vig * 255)
            surface.SetMaterial(mGradL) surface.DrawTexturedRect(0, 0, vw, h)
            surface.SetMaterial(mGradR) surface.DrawTexturedRect(w - vw, 0, vw, h)
            surface.SetMaterial(mGradU) surface.DrawTexturedRect(0, 0, w, vh)
            surface.SetMaterial(mGradD) surface.DrawTexturedRect(0, h - vh, w, vh)
        end
    end

    if fBars > 0 then
        local fEase = fBars * fBars * (3 - 2 * fBars)
        local iBar = math.floor(BarHeight(w, h) * fEase)
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, w, iBar)
        surface.DrawRect(0, h - iBar, w, iBar)
    end

    cam.End2D()

end)

-- ---------------------------------------------------------------------------
-- Volume des voix des autres joueurs
-- ---------------------------------------------------------------------------
local function ApplyVoice(ply)
    if not IsValid(ply) or ply == LocalPlayer() or not ply.SetVoiceVolumeScale then return end
    ply:SetVoiceVolumeScale(math.Clamp(cvVoix:GetInt(), 0, 100) / 100)
end

hook.Add("PlayerStartVoice", "SF5Menu:VolumeVoix", function(ply)
    ApplyVoice(ply)
end)

cvars.AddChangeCallback("sunset_f6_voix", function()
    for _, ply in ipairs(player.GetAll()) do ApplyVoice(ply) end
end, "SF5Menu")

-- ---------------------------------------------------------------------------
-- Qualité des effets (14/12/2026) : 4 niveaux au choix, à côté du mode PC
-- modeste. Un niveau règle d'un coup les effets du serveur (saisons, feu,
-- tags, routes HD, effets des armes…).
-- « Haute » = les réglages d'origine du serveur (ceux de cl_perf_tfa pour les
-- armes) : un nouveau joueur y est déjà. Si le joueur change un réglage à la
-- main, le menu affiche « Perso ».
-- Seulement des réglages du serveur : rien ne touche à la config de Garry's
-- Mod du joueur pour les autres serveurs. Un réglage absent est ignoré.
-- ---------------------------------------------------------------------------
SF5Menu.tQualites = {
    { id = "basse",   label = "Basse",
      desc = "Pour les petits PC : peu de neige et de feuilles, ni brouillard ni filtres de couleur, routes d'origine, feu simple, tags proches, et presque pas de fumée ni d'étincelles sur les armes." },
    { id = "moyenne", label = "Moyenne",
      desc = "Le bon compromis : neige et feuilles réduites, feu moyen, tags à distance moyenne, moins de fumée et pas de ricochets sur les armes." },
    { id = "haute",   label = "Haute",
      desc = "Le réglage d'origine du serveur : tous les effets, comme prévu." },
    { id = "ultra",   label = "Ultra",
      desc = "Pour les gros PC : tags visibles de très loin, images des télés éteintes, fumée au bout du canon, lunettes de visée nettes et détails des armes visibles de plus loin." },
}

-- Valeur de chaque réglage, dans l'ordre des niveaux ci-dessus
SF5Menu.tQualiteReglages = {
    --  réglage                              basse moyenne haute ultra
    { "saisons_qualite",                       1,    1,     2,    2 },    -- neige et feuilles qui tombent
    { "saisons_brouillard",                    0,    1,     1,    1 },
    { "saisons_filtre",                        0,    1,     1,    1 },
    { "sunset_visuel_enabled",                 0,    1,     1,    1 },    -- filtres visuels Sunset
    { "sunset_textures_hd",                    0,    1,     1,    1 },    -- routes et trottoirs HD
    { "pompier_qualite",                       0,    1,     2,    2 },    -- feu des pompiers
    { "cl_sunset_tag_distance",             1000, 2000,  3000, 5000 },
    { "mediaplayer_draw_thumbnails",           0,    0,     0,    1 },    -- images des télés éteintes
    { "sunset_f6_ombres",                      0,    1,     1,    1 },    -- ombres des menus
    { "cl_tfa_fx_impact_enabled",              0,    1,     1,    1 },    -- impacts de balles
    { "cl_tfa_fx_impact_ricochet_enabled",     0,    0,     1,    1 },    -- étincelles des ricochets
    { "cl_tfa_fx_muzzlesmoke",                 0,    1,     1,    1 },    -- traînée de fumée du canon
    { "cl_tfa_fx_muzzleflashsmoke",            0,    0,     0,    1 },    -- fumée à chaque tir
    { "cl_tfa_ballistics_fx_tracers_mp",       0,    1,     1,    1 },    -- traçantes des autres joueurs
    { "cl_tfa_3dscope_quality",                2,    1,     1,    0 },    -- lunettes (0 = pleine résolution)
    { "cl_tfa_fx_rtscopeblur_passes",          1,    1,     1,    3 },    -- flou autour des lunettes
    { "cl_tfa_perf_wmodel_distance",         800, 1000,  1500, 3000 },    -- détails des armes des autres
}

local tQualiteIdx = {}
for i, q in ipairs(SF5Menu.tQualites) do tQualiteIdx[q.id] = i end

function SF5Menu.GetQualiteInfo(sId)
    return SF5Menu.tQualites[tQualiteIdx[sId] or 0]
end

-- Valeur d'un réglage pour un niveau (nil si le réglage n'en fait pas partie)
function SF5Menu.QualiteValeur(sId, sCvar)
    local i = tQualiteIdx[sId]
    if not i then return end
    for _, r in ipairs(SF5Menu.tQualiteReglages) do
        if r[1] == sCvar then return r[i + 1] end
    end
end

-- Niveau qui correspond aux réglages actuels, sinon « perso ».
-- Les commandes ne s'appliquent qu'à l'image suivante : juste après un
-- choix, on garde le niveau choisi une demi-seconde pour que le menu ne
-- clignote pas sur « Perso ». Résultat gardé 0,2 s (lu à chaque image).
local sQualiteChoisie, fQualiteChoisie = nil, 0
local sQualiteCache, fQualiteCache = nil, 0

function SF5Menu.GetQualite()
    local t = RealTime()
    if sQualiteChoisie and t < fQualiteChoisie then return sQualiteChoisie end
    if sQualiteCache and t < fQualiteCache then return sQualiteCache end

    local sFound = "perso"
    for i, q in ipairs(SF5Menu.tQualites) do
        local bOk = true
        for _, r in ipairs(SF5Menu.tQualiteReglages) do
            local cv = GetConVar(r[1])
            if cv and math.abs(cv:GetFloat() - r[i + 1]) > 0.01 then bOk = false break end
        end
        if bOk then sFound = q.id break end
    end

    sQualiteCache, fQualiteCache = sFound, t + 0.2
    return sFound
end

-- Applique un niveau. Coupe le mode PC modeste s'il était actif (sans remettre
-- les réglages d'avant : le niveau choisi les remplace). Renvoie vrai si le
-- mode PC modeste vient d'être coupé.
function SF5Menu:SetQualite(sId)

    local i = tQualiteIdx[sId]
    if not i then return false end

    for _, r in ipairs(SF5Menu.tQualiteReglages) do
        if ConVarExists(r[1]) then RunConsoleCommand(r[1], tostring(r[i + 1])) end
    end

    local bPC = SF5Menu.CV.PC:GetBool()
    if bPC then
        RunConsoleCommand("sunset_f6_pc_modeste", "0")
        local sSave = "sunset_f6/avant_pc_modeste.json"
        if file.Exists(sSave, "DATA") then file.Delete(sSave) end
    end

    sQualiteChoisie, fQualiteChoisie = sId, RealTime() + 0.5
    sQualiteCache = nil
    return bPC

end

-- ---------------------------------------------------------------------------
-- Mode PC modeste : baisse tout d'un coup, et remet les réglages d'avant
-- quand on le coupe (gardés dans data/sunset_f6/)
-- ---------------------------------------------------------------------------
local SAVE_DIR, SAVE_FILE = "sunset_f6", "sunset_f6/avant_pc_modeste.json"

SF5Menu.tPCModeste = {
    { "saisons_qualite", "0" },             -- ni neige ni feuilles qui tombent
    { "saisons_brouillard", "0" },
    { "saisons_filtre", "0" },
    { "sunset_visuel_enabled", "0" },       -- filtres visuels Sunset
    { "sunset_f6_ombres", "0" },            -- ombres des menus
    { "cl_sunset_tag_distance", "1000" },   -- tags proches seulement
    { "mediaplayer_draw_thumbnails", "0" }, -- images des télés éteintes
    { "pompier_qualite", "0" },             -- feu des pompiers
    { "sunset_textures_hd", "0" },          -- routes et trottoirs HD (addon sunseteasy_textures_hd), ignoré s'il n'est pas là
    -- effets des armes (14/12/2026)
    { "cl_tfa_fx_impact_enabled", "0" },
    { "cl_tfa_fx_impact_ricochet_enabled", "0" },
    { "cl_tfa_fx_muzzlesmoke", "0" },
    { "cl_tfa_fx_muzzleflashsmoke", "0" },
    { "cl_tfa_ballistics_fx_tracers_mp", "0" },
    { "cl_tfa_3dscope_quality", "2" },
    { "cl_tfa_fx_rtscopeblur_passes", "1" },
    { "cl_tfa_perf_wmodel_distance", "600" },
    { "cl_multicore", "1" },
}

function SF5Menu:SetPCModeste(bOn)

    if bOn then
        local tSave = {}
        for _, t in ipairs(SF5Menu.tPCModeste) do
            local cv = GetConVar(t[1])
            if cv then
                tSave[t[1]] = cv:GetString()
                RunConsoleCommand(t[1], t[2])
            end
        end
        if not file.IsDir(SAVE_DIR, "DATA") then file.CreateDir(SAVE_DIR) end
        file.Write(SAVE_FILE, util.TableToJSON(tSave))
    else
        local tSave = util.JSONToTable(file.Read(SAVE_FILE, "DATA") or "") or {}
        for _, t in ipairs(SF5Menu.tPCModeste) do
            local cv = GetConVar(t[1])
            if cv then
                -- Sans sauvegarde : le niveau « Haute » (= réglages d'origine du
                -- serveur), sinon la valeur par défaut de l'addon
                local vHaute = SF5Menu.QualiteValeur("haute", t[1])
                RunConsoleCommand(t[1], tSave[t[1]] or (vHaute and tostring(vHaute)) or cv:GetDefault())
            end
        end
        if file.Exists(SAVE_FILE, "DATA") then file.Delete(SAVE_FILE) end
    end

    RunConsoleCommand("sunset_f6_pc_modeste", bOn and "1" or "0")

end

-- ---------------------------------------------------------------------------
-- Remettre les réglages par défaut
-- ---------------------------------------------------------------------------
SF5Menu.tResetList = {
    "sunset_f6_hud", "sunset_f6_noms", "sunset_f6_ombres", "sunset_f6_fps", "sunset_f6_voix", "sunset_f6_pc_modeste",
    "sunset_f6_filtre", "sunset_f6_filtre_force",
    "sunset_hud_style", "sunset_rappel_touches", "taxi_hud", "pompier_hud", "journal_hud", "sunseteasy_speedo",
    "cz_musictoggle", "cz_musicvolume", "mediaplayer_volume", "mediaplayer_mute_unfocused", "saisons_sons", "sunset_purge_sons",
    "saisons_qualite", "saisons_decors", "saisons_brouillard", "saisons_filtre", "saisons_textures",
    "sunset_visuel_enabled", "sunset_visuel_intensity", "cl_sunset_tag_distance", "mediaplayer_draw_thumbnails",
    "pompier_qualite", "sunset_textures_hd", "cl_multicore",
    "simple_thirdperson_enabled", "simple_thirdperson_cam_distance", "simple_thirdperson_cam_right", "simple_thirdperson_hide_crosshair",
    "svmod_camera_smooth",
    "sitting_ground_sit", "sitting_use_walk", "sitting_allow_on_me",
}

function SF5Menu:ResetSettings()
    for _, s in ipairs(SF5Menu.tResetList) do
        local cv = GetConVar(s)
        if cv then RunConsoleCommand(s, cv:GetDefault()) end
    end
    if file.Exists(SAVE_FILE, "DATA") then file.Delete(SAVE_FILE) end
    -- Effets des armes inclus : remis au niveau « Haute » (= origine du serveur)
    SF5Menu:SetQualite("haute")
    SF5Menu:SetCinema(0)
end
]=])
A("addons/opti_sunset_f5menu/lua/","sunset_f5menu/sh_config.lua",[=[
SF5Menu = SF5Menu or {}
SF5Menu.Config = SF5Menu.Config or {}
SF5Menu.GlobalVars = SF5Menu.GlobalVars or {}

-- Button to open the menu
SF5Menu.Config.ButtonMenu = KEY_F6

-- VIP Ranks
SF5Menu.Config.VIPRanks = {
    ["superadmin"] = true,
    ["responsable"] = true,
    ["admin"] = true,
    ["admintest"] = true,
    ["modovip"] = true,
    ["modotestvip"] = true,
    ["vipdiamond"] = true,
    ["vipor"] = true
}

-- Nom affiché des grades (sinon le nom du groupe avec une majuscule)
SF5Menu.Config.GradeNames = {
    ["superadmin"] = "Fondateur",
    ["responsable"] = "Responsable",
    ["admin"] = "Admin",
    ["admintest"] = "Admin test",
    ["modovip"] = "Modo VIP",
    ["modotestvip"] = "Modo test VIP",
    ["vipdiamond"] = "VIP Diamant",
    ["vipor"] = "VIP Or",
    ["vip"] = "VIP",
    ["user"] = "Joueur",
}

--[[ Actions rapides
     sName, sIcon (icône du kit SunsetUI), sDesc = phrase d'aide
     bConfirm = demande un 2e appui sur Entrée
     fcShow() = false pour cacher la ligne
     fcAction(vFrame) : peut renvoyer un texte, affiché en vert sous le menu
     (« Changer d'apparence » retiré le 12/12/2026 : la garde-robe qu'il
     ouvrait n'existe plus, la ligne fermait juste le menu. « Changer de vue »
     est dans Options › Caméra, et reste sur F8.) ]]
SF5Menu.Config.ActionsMenu = {
    {
        sName = "Jeter mon arme",
        sIcon = "drop",
        sDesc = "Pose l'arme que tu as en main par terre.",
        fcAction = function(vFrame)
            RunConsoleCommand("say", "/drop")
        end
    },
    {
        sName = "Supprimer tous mes props",
        sIcon = "box",
        bConfirm = true,
        sDesc = "Retire tous les props que tu as posés. Moins d'objets sur la map, c'est plus de FPS pour tout le monde.",
        fcAction = function(vFrame)
            RunConsoleCommand("gmod_cleanup", "props")
            return "Tes props ont été supprimés."
        end
    },
    {
        sName = "Passer AFK",
        sIcon = "moon",
        bConfirm = true,
        sDesc = "Tu passes en mode AFK : tu peux gagner des SunCoins et de l'argent en attendant.",
        fcShow = function() return sunsetAFK ~= nil end,
        fcAction = function(vFrame)
            vFrame:CustomRemove()
            RunConsoleCommand("sunsetAFK_goAFK")
        end
    },
    {
        sName = "Copier mon SteamID",
        sIcon = "letter",
        sDesc = "Le staff et la boutique te le demandent souvent.",
        fcAction = function(vFrame)
            SetClipboardText(LocalPlayer():SteamID())
            return "Ton SteamID est copié. Colle-le dans un ticket ou sur la boutique avec Ctrl + V."
        end
    },
    {
        sName = "Appeler un service",
        sIcon = "alert",
        sDesc = "Police, médecins, dépanneuse… Le menu d'appel s'ouvre.",
        fcAction = function(vFrame)
            vFrame:CustomRemove()
            RunConsoleCommand("say", "!911")
        end
    },
    {
        sName = "Arrêter les sons ambiants",
        sIcon = "mute",
        sDesc = "Coupe d'un coup les sons qui restent bloqués (alarme, musique…).",
        fcAction = function(vFrame)
            RunConsoleCommand("stopsound")
            return "Sons arrêtés."
        end
    }
}

--[[ Animations (page Animations du F6)
     Ce sont les animations de base des joueurs de Garry's Mod (« act » de la
     console), rien à télécharger.

     13/12/2026 : elles sont jouées par le NOM de leur séquence (sSeq), plus
     par leur activité (iAct). Le pack workshop « [wOS] Animation Extension -
     Custom Taunt » (2274808442, danses de la boutique) range ses 552 danses
     Fortnite sous ACT_GMOD_TAUNT_LAUGH et ses 45 danses MMD sous
     ACT_GMOD_TAUNT_DANCE : en jouant l'activité, le jeu tirait une danse au
     hasard parmi elles (« Rire » et « Danser » donnaient n'importe quoi).
     Envoi et arme rangée : server/sv_network.lua et client/cl_network.lua.
     iAct sert seulement de secours si la séquence manque sur un modèle.

     Celles marquées bAjout n'existent pas dans le menu d'animations de
     DarkRP : elles lui sont ajoutées plus bas (ce fichier est partagé). ]]
SF5Menu.Config.Animations = {
    { sName = "Saluer de la main", sSeq = "gesture_wave", iAct = ACT_GMOD_GESTURE_WAVE },
    { sName = "Salut militaire", sSeq = "gesture_salute", iAct = ACT_GMOD_TAUNT_SALUTE, bAjout = true },
    { sName = "Pouce levé", sSeq = "gesture_agree", iAct = ACT_GMOD_GESTURE_AGREE },
    { sName = "Non de la tête", sSeq = "gesture_disagree", iAct = ACT_GMOD_GESTURE_DISAGREE },
    { sName = "Suis-moi", sSeq = "gesture_becon", iAct = ACT_GMOD_GESTURE_BECON },
    { sName = "Stop !", sSeq = "gesture_signal_halt", iAct = ACT_SIGNAL_HALT, bAjout = true },
    { sName = "En avant", sSeq = "gesture_signal_forward", iAct = ACT_SIGNAL_FORWARD, bAjout = true },
    { sName = "Applaudir", sSeq = "taunt_cheer", iAct = ACT_GMOD_TAUNT_CHEER, bAjout = true },
    { sName = "Rire", sSeq = "taunt_laugh", iAct = ACT_GMOD_TAUNT_LAUGH },
    { sName = "S'incliner", sSeq = "gesture_bow", iAct = ACT_GMOD_GESTURE_BOW },
    { sName = "Danser", sSeq = "taunt_dance", iAct = ACT_GMOD_TAUNT_DANCE },
    { sName = "Danse 2", sSeq = "taunt_muscle", iAct = ACT_GMOD_TAUNT_MUSCLE },
    { sName = "Danse du robot", sSeq = "taunt_robot", iAct = ACT_GMOD_TAUNT_ROBOT, bAjout = true },
    { sName = "Prendre la pose", sSeq = "taunt_persistence", iAct = ACT_GMOD_TAUNT_PERSISTENCE },
}
-- Arme « mains vides » prise pendant une animation (les clés DarkRP)
SF5Menu.Config.AnimHolster = "keys"

local function AjouterAnimations()
    if not DarkRP or not DarkRP.addPlayerGesture then return end
    for _, t in ipairs(SF5Menu.Config.Animations) do
        if t.bAjout and t.iAct then
            DarkRP.addPlayerGesture(t.iAct, t.sName)
        end
    end
end
-- Au démarrage : DarkRP remplit sa liste dans ce hook (après les addons)
hook.Add("loadCustomDarkRPItems", "SF5Menu:Animations", AjouterAnimations)
-- Au rechargement à chaud de ce fichier
AjouterAnimations()

-- Valeurs par défaut (les vraies sont dans les convars, cf. client/cl_settings.lua)
if SF5Menu.GlobalVars.bShowMinimap == nil then SF5Menu.GlobalVars.bShowMinimap = true end
if SF5Menu.GlobalVars.bShowLocalHUD == nil then SF5Menu.GlobalVars.bShowLocalHUD = true end
if SF5Menu.GlobalVars.bFPSActive == nil then SF5Menu.GlobalVars.bFPSActive = false end
if SF5Menu.GlobalVars.bShowPlayerHUD == nil then SF5Menu.GlobalVars.bShowPlayerHUD = true end
]=])

