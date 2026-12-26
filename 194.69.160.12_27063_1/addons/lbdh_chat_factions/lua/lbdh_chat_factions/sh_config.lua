-- oink.industries
-- lua source: addons/lbdh_chat_factions/lua/lbdh_chat_factions/sh_config.lua
-- lbdh_chat_factions / sh_config.lua
-- Canaux de chat LBDH : /all (Allemands), /us (Americains),
-- /staff (annonce : ecrite par le staff, lue par tout le serveur).
-- Fonctionne comme /advert (echat) mais avec une liste de destinataires filtree.

LBDH_ChatFactions = LBDH_ChatFactions or {}
local FC = LBDH_ChatFactions

--------------------------------------------------------------------------------
-- CHARGEMENT
-- Les fichiers lua/autorun s'executent AVANT le gamemode : `DarkRP` est encore
-- nil a ce moment-la. Toute inscription doit donc attendre DarkRPFinishedLoading,
-- puis un tick de plus pour passer APRES les commandes de job (/staff), qui sont
-- creees pendant ce hook par le chargeur de darkrpmodification.
--------------------------------------------------------------------------------
function FC.OnDarkRPReady(id, callback)
    local run = function() timer.Simple(0, callback) end

    -- lua_refresh : DarkRP est deja la, le hook ne repassera pas.
    if DarkRP and not DarkRP.DARKRP_LOADING then run() end

    hook.Add("DarkRPFinishedLoading", "LBDH_ChatFactions_" .. id, run)

    -- Filet de securite si le hook a ete rate (ordre de chargement exotique).
    hook.Add("InitPostEntity", "LBDH_ChatFactions_" .. id, function()
        timer.Simple(1, callback)
    end)
end

--------------------------------------------------------------------------------
-- CONFIG
--------------------------------------------------------------------------------
FC.Config = {
    -- Un staff (Helpeur -> Super-Admin, animateurs exclus) peut ecrire dans /all
    -- et /us meme s'il n'est pas dans la faction (ex: job Staff = neutre).
    AllowStaffBypass = true,

    -- Un staff recoit /all ET /us meme s'il n'est pas dans la faction.
    -- false = le staff ne lit que le canal de sa propre faction (RP preserve).
    StaffHearAllChannels = false,

    -- Anti-spam (secondes) applique par DarkRP sur chaque commande.
    Delay      = 1.5,
    StaffDelay = 0.5,
}

--------------------------------------------------------------------------------
-- FACTIONS
-- Source de verite = FriendlyNamesConfig (addon faction_playername).
-- La copie ci-dessous n'est qu'un filet de securite si cet addon est retire.
--------------------------------------------------------------------------------
FC.FallbackFactionCategories = {
    us = {
        ["506th PIR (101st Airborne)"] = true,
        ["67th Armored Regiment (2nd Armored)"] = true,
        ["41st Armored Infantry Regiment (2nd Armored)"] = true,
        ["2nd Military Police Platoon"] = true,
        ["USAAF – IX Tactical Air Command"] = true,
    },

    german = {
        ["37. Panzergrenadier-Regiment"] = true,
        ["17. Panzer-Abteilung"] = true,
        ["8. Fallschirmjäger Regiment"] = true,
        ["Feldgendarmerie-Kompanie 17"] = true,
        ["Luftwaffe – Luftflotte 3"] = true,
    },
}

function FC.GetFactionCategories()
    if FriendlyNamesConfig and istable(FriendlyNamesConfig.FactionCategories) then
        return FriendlyNamesConfig.FactionCategories
    end
    return FC.FallbackFactionCategories
end

local function GetJobTable(ply)
    if not IsValid(ply) then return nil end

    if ply.getJobTable then
        local ok, job = pcall(ply.getJobTable, ply)
        if ok and job then return job end
    end

    if RPExtraTeams then return RPExtraTeams[ply:Team()] end
    return nil
end

-- "us", "german" ou nil (neutre / job inconnu)
function FC.GetFaction(ply)
    local job = GetJobTable(ply)
    local category = job and job.category
    if not category then return nil end

    for faction, categories in pairs(FC.GetFactionCategories()) do
        if faction ~= "neutral" and categories[category] then
            return faction
        end
    end

    return nil
end

--------------------------------------------------------------------------------
-- STAFF
-- Whitelist alignee sur LBDH_STAFF_GROUPS (jobs.lua), hierarchie lbdh_staff_ranks.
-- Les ANIMATEURS sont exclus volontairement.
--------------------------------------------------------------------------------
FC.StaffGroups = {
    ["helpeur"]           = true,
    ["moderateur"]        = true,
    ["administrateur"]    = true,
    ["super_admin"]       = true,
    ["admin"]             = true,
    ["superadmin"]        = true,
    ["developpeur"]       = true,
}

function FC.IsStaff(ply)
    if not IsValid(ply) then return false end

    local group = string.lower(ply:GetUserGroup() or "")
    if string.find(group, "anim", 1, true) then return false end -- jamais la branche animation
    if FC.StaffGroups[group] then return true end

    -- Filet de securite : admin natif (idem LBDH_IsStaff dans jobs.lua).
    if ply:IsAdmin() or ply:IsSuperAdmin() then return true end

    return false
end

--------------------------------------------------------------------------------
-- CANAUX
-- format : memes cles que echat.config.advert_command ({jobclr} {ply} {ply_nick}
-- {steamid} {steamid64}). La derniere balise couleur du format teinte le message.
-- fb* = rendu de secours si echat est retire du serveur.
--------------------------------------------------------------------------------
FC.Channels = {
    {
        cmd         = "all",
        faction     = "german",
        description = "Radio de faction : parle uniquement aux Allemands.",
        listener    = "parler a la radio allemande",
        format      = "<rgb:150,163,128>[RADIO ALL] {ply}<clr:white> → <rgb:206,216,190>",
        fbPrefix    = "[RADIO ALL] ",
        fbColor     = Color(150, 163, 128),
        fbTextColor = Color(206, 216, 190),
        denyMsg     = "Reserve aux joueurs de la faction allemande.",
    },
    {
        cmd         = "us",
        faction     = "us",
        description = "Radio de faction : parle uniquement aux Americains.",
        listener    = "parler a la radio americaine",
        format      = "<rgb:104,158,212>[RADIO US] {ply}<clr:white> → <rgb:178,214,240>",
        fbPrefix    = "[RADIO US] ",
        fbColor     = Color(104, 158, 212),
        fbTextColor = Color(178, 214, 240),
        denyMsg     = "Reserve aux joueurs de la faction americaine.",
    },
    {
        cmd         = "staff",
        staffOnly   = true,
        -- Canal d'ANNONCE : seul le staff peut ecrire, mais TOUT LE SERVEUR lit.
        everyoneHears = true,
        -- /staff est DEJA la commande du job Staff (jobs.lua). On la conserve :
        -- "/staff" seul = prendre le job, "/staff <message>" = annonce staff.
        description = "Annonce staff (vue par tous). /staff seul = prendre le job Staff.",
        listener    = "faire une annonce staff",
        format      = "<rgb:255,72,214>[STAFF] {ply}<clr:white> → <rgb:255,178,238>",
        fbPrefix    = "[STAFF] ",
        fbColor     = Color(255, 72, 214),
        fbTextColor = Color(255, 178, 238),
        denyMsg     = "Reserve au staff.",
    },
}

-- Est-ce que `ply` a le droit d'ECRIRE dans ce canal ?
function FC.CanSpeak(ply, channel)
    if not IsValid(ply) then return false end

    if channel.staffOnly then
        return FC.IsStaff(ply)
    end

    if FC.GetFaction(ply) == channel.faction then return true end
    if FC.Config.AllowStaffBypass and FC.IsStaff(ply) then return true end

    return false
end

-- Est-ce que `listener` recoit un message envoye dans ce canal ?
function FC.CanHear(listener, channel)
    if not IsValid(listener) then return false end

    -- Canal d'annonce : tout le monde recoit (ex: /staff).
    if channel.everyoneHears then return true end

    if channel.staffOnly then
        return FC.IsStaff(listener)
    end

    if FC.GetFaction(listener) == channel.faction then return true end
    if FC.Config.StaffHearAllChannels and FC.IsStaff(listener) then return true end

    return false
end

--------------------------------------------------------------------------------
-- DECLARATION DARKRP (partage : autocomplete echat + menu F1)
-- /staff existe deja (job Staff) : on fusionne avec la declaration d'origine
-- plutot que de l'ecraser.
--------------------------------------------------------------------------------
-- Conditions d'origine, gardees entre deux lua_refresh (sinon on s'imbrique soi-meme).
FC._previousConditions = FC._previousConditions or {}

local function DeclareCommands()
    if not DarkRP or not DarkRP.declareChatCommand then return end

    for _, channel in ipairs(FC.Channels) do
        if FC._previousConditions[channel.cmd] == nil then
            local existing = DarkRP.getChatCommand(channel.cmd)
            FC._previousConditions[channel.cmd] = existing and existing.condition or false
        end

        local previousCondition = FC._previousConditions[channel.cmd]

        DarkRP.declareChatCommand{
            command     = channel.cmd,
            description = channel.description,
            delay       = channel.staffOnly and FC.Config.StaffDelay or FC.Config.Delay,
            condition   = function(ply)
                if FC.CanSpeak(ply, channel) then return true end
                if previousCondition then return previousCondition(ply) end
                return false
            end,
        }
    end
end

FC.OnDarkRPReady("Declare", DeclareCommands)

