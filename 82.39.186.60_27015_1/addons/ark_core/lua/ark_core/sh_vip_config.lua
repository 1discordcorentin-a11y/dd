-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/sh_vip_config.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

ARK_VIP_CONFIG = {}

ARK_VIP_CONFIG.Tiers = {
    [0] = {
        label = "Joueur",
        skins = {},
        color = Color(255, 255, 255)
    },
    [1] = {
        label = "VIP 1",
        skins = {"models/slayn/arkaia/arkaia_katana/arkaia_katana.mdl"},
        color = Color(200, 200, 200),
        price = 19.99,
        duration = 30
    },
    [2] = {
        label = "VIP 2",
        skins = {"models/weapons/w_katana_vip.mdl", "models/player/vip_skin.mdl"},
        color = Color(255, 215, 0),
        price = 39.99,
        duration = 30
    },
    [3] = {
        label = "VIP 3",
        skins = {
            "skin_katana",
            "skin_katana_exclusif",
            "skin_katana_legendaire",
            "skin_personnage_vip",
            "skin_personnage_premium"
        },
        color = Color(0, 255, 255),
        price = 69.99,
        duration = 30
    }
}

function ARK_VIP_CONFIG:GetTierData(level)
    return self.Tiers[tonumber(level)] or self.Tiers[0]
end


-- ============================================================================
--  AVANTAGES QUOTIDIENS DU VIP (26/09/2026, demande de Slayn)
--
--  Chaque JOUR DE CALENDRIER (heure de Paris, pas « toutes les 24 h ») :
--    - des gemmes bleues, versees apres UNE HEURE DE JEU dans la journee
--      (cumulee sur les connexions du jour, 27/09/2026) ;
--    - des rerolls gratuits (KG ou pupilles) : le tirage ne debite rien.
--  RIEN NE SE CUMULE : un tirage gratuit non utilise est perdu a minuit, et les
--  gemmes d'un jour sans connexion ne sont pas rattrapees. Il faut venir.
--
--  Les chiffres ci-dessous sont les valeurs par defaut ; le panneau
--  d'equilibrage (categorie « Avantages VIP ») a le dernier mot, en direct.
-- ============================================================================
-- Pas de « or » : ce sont des donnees, un rechargement a chaud doit les relire.
-- Gemmes : sur un mois complet, environ 1,5 fois ce que le prix du VIP achete
-- en packs sur le site (27/09/2026, « avantageux mais pas trop »). Au-dessus,
-- le VIP remplace les packs et les rerolls de KG perdent leur rarete.
ARK_VIP_AVANTAGES = {
    [1] = { gemmes_jour = 150, rerolls_gratuits = 2 },
    [2] = { gemmes_jour = 350, rerolls_gratuits = 4 },
    [3] = { gemmes_jour = 650, rerolls_gratuits = 6 },
}

-- Minutes de jeu dans la journee avant de toucher les gemmes (0 = des la
-- connexion). Reglable au panneau : vip_temps_requis_min.
ARK_VIP_TEMPS_REQUIS_MIN = 60

-- Bornes dures : une faute de frappe au panneau ne devient jamais une fuite.
local BORNES = { gemmes_jour = 5000, rerolls_gratuits = 50 }

--- Valeur d'un avantage pour un palier (0 hors VIP).
function ARK_VIP_AVANTAGE(niveau, cle)
    local defaut = ARK_VIP_AVANTAGES[tonumber(niveau) or 0]
    if not defaut then return 0 end
    local v = E and E("vip" .. niveau .. "_" .. cle)
    v = tonumber(v) or tonumber(defaut[cle]) or 0
    return math.Clamp(math.floor(v), 0, BORNES[cle] or 0)
end

local function EnregistrerPanel()
    if not (ARK_EQ and ARK_EQ.Categories and ARK_EQ.Definitions) then return end
    local existe = false
    for _, c in ipairs(ARK_EQ.Categories) do
        if c.id == "vip" then existe = true break end
    end
    if not existe then
        ARK_EQ.Categories[#ARK_EQ.Categories + 1] = {
            id = "vip", name = "Avantages VIP",
            icon = "icon16/star.png", color = Color(255, 205, 90),
        }
    end
    -- { defaut, categorie, libelle, min, max, pas } : bornes explicites, sinon
    -- le panneau devine un curseur d'apres le nom de la cle.
    -- Reecrites a chaque chargement : la valeur par defaut d'une definition EST
    -- la valeur appliquee tant que personne ne l'a changee au panneau (ARK_E).
    -- Les reglages du panneau vivent a part (ARK_EQ.Values), rien n'est perdu.
    for niveau = 1, 3 do
        local d = ARK_VIP_AVANTAGES[niveau]
        local cleG, cleR = "vip" .. niveau .. "_gemmes_jour", "vip" .. niveau .. "_rerolls_gratuits"
        ARK_EQ.Definitions[cleG] = { d.gemmes_jour, "vip", "VIP " .. niveau .. " — gemmes bleues par jour", 0, 2000, 10 }
        ARK_EQ.Definitions[cleR] = { d.rerolls_gratuits, "vip", "VIP " .. niveau .. " — rerolls gratuits par jour", 0, 20, 1 }
    end
    ARK_EQ.Definitions.vip_temps_requis_min = { ARK_VIP_TEMPS_REQUIS_MIN, "vip",
        "VIP — minutes de jeu dans la journée avant les gemmes (0 = à la connexion)", 0, 600, 5 }
    if ARK_EQ.RegisterStaticGroup then
        ARK_EQ.RegisterStaticGroup("vip", "Avantages VIP")
    end
end

-- Ce fichier se charge AVANT le panneau d'equilibrage (sh_ark_core.lua) : on
-- s'inscrit a Initialize, avant que les valeurs enregistrees ne soient relues
-- (InitPostEntity). L'appel direct couvre un rechargement a chaud.
EnregistrerPanel()
hook.Add("Initialize", "ArkVIP_PanelAvantages", EnregistrerPanel)

if CLIENT then
    --- Ce que le serveur dit des avantages du jour : palier, rerolls gratuits
    --- restants et maximum, gemmes du jour. Lu par les ecrans de reroll.
    ARK_VIP_CLIENT = ARK_VIP_CLIENT or { niveau = 0, restants = 0, max = 0, gemmes = 0 }

    net.Receive("ArkVIP_Avantages", function()
        ARK_VIP_CLIENT.niveau   = net.ReadUInt(2)
        ARK_VIP_CLIENT.restants = net.ReadUInt(6)
        ARK_VIP_CLIENT.max      = net.ReadUInt(6)
        ARK_VIP_CLIENT.gemmes   = net.ReadUInt(13)
    end)

    --- Rerolls gratuits restants aujourd'hui (0 hors VIP).
    function ARK_VIP_RerollsGratuits()
        return ARK_VIP_CLIENT.restants or 0, ARK_VIP_CLIENT.max or 0
    end
end

