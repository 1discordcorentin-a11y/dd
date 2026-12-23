-- oink.industries
-- lua source: addons/kaven_capital/lua/autorun/kaven_capital.lua











KavenCapital = KavenCapital or {}
KavenCapital.Version = "2.0.0"

local DOSSIER = "kaven_capital/"

local PARTAGES = {
    "sh_config.lua",
    "sh_util.lua",
    "sh_catalogue.lua",
    "sh_metier.lua",
}

local SERVEUR = {
    "sv_donnees.lua",
    "sv_noms.lua",
    "sv_moteur.lua",
    "sv_personnel.lua",
    "sv_evenements.lua",
    "sv_contenu_general.lua",
    "sv_contenu_familles.lua",
    "sv_contenu_lieux.lua",
    "sv_contenu_lieux2.lua",
    "sv_contenu_lieux3.lua",
    "sv_contenu_monde.lua",
    "sv_directeur.lua",
    "sv_finance.lua",
    "sv_missions.lua",
    "sv_services.lua",
    "sv_joueurs.lua",
    "sv_reseau.lua",
    "sv_admin.lua",
    "sv_integration.lua",
    "sv_migration.lua",
    "sv_remboursement_v3.lua",
}

local CLIENT = {
    "cl_polices.lua",
    "cl_app.lua",
    "cl_tablette.lua",
    "cl_hud.lua",
    "cl_monde.lua",
}


local function morceaux(motif)
    local l = file.Find(DOSSIER .. motif, "LUA") or {}
    table.sort(l, function(a, b)
        local na, nb = tonumber(a:match("(%d+)%.lua$")) or 0, tonumber(b:match("(%d+)%.lua$")) or 0
        if na ~= nb then return na < nb end
        return a < b
    end)
    return l
end

if SERVER then
    for _, f in ipairs(PARTAGES) do AddCSLuaFile(DOSSIER .. f) end
    for _, f in ipairs(CLIENT) do AddCSLuaFile(DOSSIER .. f) end

    for _, f in ipairs(file.Find(DOSSIER .. "cl_app_*.lua", "LUA")) do AddCSLuaFile(DOSSIER .. f) end

    for _, f in ipairs(morceaux("cl_tablette3d_tex_*.lua")) do AddCSLuaFile(DOSSIER .. f) end
    if file.Exists(DOSSIER .. "cl_tablette3d.lua", "LUA") then AddCSLuaFile(DOSSIER .. "cl_tablette3d.lua") end
end

for _, f in ipairs(PARTAGES) do include(DOSSIER .. f) end

if SERVER then
    for _, f in ipairs(SERVEUR) do include(DOSSIER .. f) end
else
    for _, f in ipairs(CLIENT) do include(DOSSIER .. f) end
    for _, f in ipairs(morceaux("cl_tablette3d_tex_*.lua")) do include(DOSSIER .. f) end
    if file.Exists(DOSSIER .. "cl_tablette3d.lua", "LUA") then include(DOSSIER .. "cl_tablette3d.lua") end
end

MsgC(Color(34, 201, 190), "[Kaven Capital] ", Color(230, 240, 238), "version " .. KavenCapital.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

