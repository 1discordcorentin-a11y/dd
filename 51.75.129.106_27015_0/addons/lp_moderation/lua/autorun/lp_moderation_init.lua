-- oink.industries
-- lua source: addons/lp_moderation/lua/autorun/lp_moderation_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_moderation (outils du staff)
    Ã‰tape 1 : logs serveur + panneau staff (joueurs, fiche, actions, logs).
    Base : ULX / ULib (grades, permissions, bannissements), lp_core (MySQL),
    lp_hud (style). Ouvrir : F6, Â« !staff Â» ou la commande lp_moderation.
    Le nom du dossier assure le chargement aprÃ¨s lp_core et lp_hud.
---------------------------------------------------------------------------]]
local base = "lp_moderation/"
local partages = {
    "sh_config.lua", "sh_permissions.lua", "sh_centre.lua", "sh_vehicules_staff.lua", "sh_annonces.lua",
}
local clients = {
    "cl_panneau.lua", "cl_menus.lua", "cl_service.lua",
    "cl_tickets.lua", "cl_tickets_cartes.lua", "cl_remboursements.lua",
    "cl_casier.lua", "cl_centre.lua", "cl_besoins.lua", "cl_annonces.lua",
}
local serveur = {
    "sv_config.lua", "sv_discord.lua", "sv_logs.lua",
    "sv_spectate.lua", "sv_ips.lua", "sv_net.lua",
    "sv_service.lua", "sv_outil.lua", "sv_tickets.lua",
    "sv_zones.lua", "sv_remboursements.lua", "sv_casier.lua",
    "sv_centre.lua", "sv_controle.lua", "sv_annonces.lua",
}

local function charger()
    LPMod = LPMod or {}
    LPMod.Version = "1.11.1"   -- 28/12 : action « Salle admin » (TAB et fiche F6)
    if SERVER then
        for _, nom in ipairs(partages) do AddCSLuaFile(base .. nom) end
        for _, nom in ipairs(clients) do AddCSLuaFile(base .. nom) end
    end
    for _, nom in ipairs(partages) do include(base .. nom) end
    for _, nom in ipairs(SERVER and serveur or clients) do include(base .. nom) end
end

if CLIENT then
    charger()
    return
end

local function verifier()
    local manquants = {}
    for _, liste in ipairs({partages, clients, serveur}) do
        for _, nom in ipairs(liste) do
            if (file.Size(base .. nom, "LUA") or -1) <= 0 then
                manquants[#manquants + 1] = base .. nom
            end
        end
    end
    if #manquants > 0 then return table.concat(manquants, ", ") end
end

-- Réessayer avant Initialize, sans exécuter deux fois les modules déjà chargés.
local id = "lp_moderation.VerifierFichiers"
local function demarrer(dernierEssai)
    hook.Remove("PostGamemodeLoaded", id)
    local manquants = verifier()
    if manquants then
        if not dernierEssai then
            hook.Add("PostGamemodeLoaded", id, function() demarrer(true) end)
            return
        end
        ErrorNoHalt("[lp_moderation] Chargement annulé. Fichiers absents ou vides dans addons/lp_moderation/lua/ : "
            .. manquants .. ". Restaurer les fichiers et redémarrer.\n")
        return
    end
    charger()
end

demarrer(GAMEMODE ~= nil)

