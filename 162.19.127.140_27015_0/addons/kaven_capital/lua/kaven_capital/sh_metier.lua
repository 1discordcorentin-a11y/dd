-- oink.industries
-- lua source: addons/kaven_capital/lua/kaven_capital/sh_metier.lua


local KC = KavenCapital
local cfg = KC.Config

local function creerMetier()
    if not DarkRP or not DarkRP.createJob then return end
    local m = cfg.Metier

    for i, job in pairs(RPExtraTeams or {}) do
        if job.command == m.commande then
            KC.TEAM = i
            return
        end
    end
    if not cfg.CreerMetier then
        ErrorNoHalt("[Kaven Capital] aucun métier avec la commande /" .. m.commande .. " : déclare-le dans jobs.lua ou mets CreerMetier = true\n")
        return
    end
    local def = {
        color = m.couleur,
        model = m.modeles,
        description = m.description,
        weapons = { "kaven_tablette" },
        command = m.commande,
        max = m.max or 0,
        salary = m.salaire or 0,
        admin = 0,
        vote = false,
        hasLicense = false,
        candemote = true,
        category = m.categorie,
    }
    if m.niveau then def.level = m.niveau end
    KC.TEAM = DarkRP.createJob(m.nom, def)
    _G.TEAM_ENTREPRENEUR = KC.TEAM
end

hook.Add("loadCustomDarkRPItems", "KavenCapital_Metier", creerMetier)


function KC.EstEntrepreneur(ply)
    if not IsValid(ply) then return false end
    local t = ply:Team()
    if KC.TEAM and t == KC.TEAM then return true end
    local job = RPExtraTeams and RPExtraTeams[t]
    return job ~= nil and job.command == cfg.Metier.commande
end

