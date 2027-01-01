-- oink.industries
-- lua source: addons/lp_depannage/lua/lp_depannage/sh_depannage.lua
--[[-------------------------------------------------------------------------
    lp_depannage : fonctions partagées
    - D.EstDepanneur(ply)      : métier de la catégorie Config.Categorie (être dans le métier = en service)
    - D.VehiculeDe(ent)        : véhicule Glide d'une entité visée (carrosserie, roue, siège)
    - D.Diagnostic(v)          : état lu dans les variables réseau de Glide (même résultat client et serveur)
    - D.RoueVisee(v, pos)      : roue crevée la plus proche d'un point (≤ Config.Reparation.Roue)
---------------------------------------------------------------------------]]
local D = LPDep
local cfg = D.Config

function D.EstDepanneur(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job ~= nil and job.category == cfg.Categorie
end

-- nombre de dépanneurs en ville (le garagiste PNJ n'ouvre que s'il n'y en a aucun) ; même résultat client et serveur
function D.DepanneursEnVille()
    local n = 0
    for _, p in ipairs(player.GetAll()) do if D.EstDepanneur(p) then n = n + 1 end end
    return n
end

function D.VehiculeDe(e)
    if not IsValid(e) then return nil end
    if e.IsGlideVehicle then return e end
    local p = e:GetParent()
    if IsValid(p) and p.IsGlideVehicle then return p end
    return nil
end

-- → { carrosserie 0..1, moteur 0..1, feu, pneus, creves, detruit }
function D.Diagnostic(v)
    local max = math.max(1, v.MaxChassisHealth or 1000)
    local d = {
        carrosserie = math.Clamp((v.GetChassisHealth and v:GetChassisHealth() or max) / max, 0, 1),
        moteur = math.Clamp(v.GetEngineHealth and v:GetEngineHealth() or 1, 0, 1),
        feu = v.GetIsEngineOnFire and v:GetIsEngineOnFire() or false,
        pneus = 0, creves = 0,
        detruit = v.hasExploded == true,
    }
    if istable(v.wheels) then
        for _, r in pairs(v.wheels) do
            if IsValid(r) then
                d.pneus = d.pneus + 1
                if r.IsBlown and r:IsBlown() then d.creves = d.creves + 1 end
            end
        end
    end
    return d
end

function D.RoueVisee(v, pos)
    if not istable(v.wheels) then return nil end
    local meilleure, md = nil, cfg.Reparation.Roue ^ 2
    for _, r in pairs(v.wheels) do
        if IsValid(r) and r.IsBlown and r:IsBlown() then
            local d = r:GetPos():DistToSqr(pos)
            if d < md then meilleure, md = r, d end
        end
    end
    return meilleure
end

-- nom affiché d'un joueur (lp_hud / lp_reconnaissance si présents : on ne révèle pas un nom inconnu)
function D.Nom(ply)
    if not IsValid(ply) then return "?" end
    if CLIENT and LPHud and LPHud.NomVisible then
        local n = LPHud.NomVisible(ply)
        if isstring(n) and n ~= "" then return n end
    end
    return ply:Nick()
end

---------------------------------------------------------------- atelier (lot 2) : pont sous le véhicule ?
-- centre du véhicule dans la zone d'un pont (repère du pont : x = axe du pont, y = largeur) ; même calcul client et serveur
function D.PontDe(v)
    if not IsValid(v) then return nil end
    local A = cfg.Atelier
    local c = v:LocalToWorld(v:OBBCenter())
    for _, p in ipairs(ents.FindByClass("lp_depannage_pont")) do
        local l = WorldToLocal(c, angle_zero, p:GetPos(), p:GetAngles())
        if math.abs(l.x) <= A.Demi[1] and math.abs(l.y) <= A.Demi[2] and l.z > -20 and l.z < 120 then return p end
    end
    return nil
end

-- plafond et vitesse de réparation pour ce véhicule (atelier si posé sur un pont)
function D.Plafond(v)
    if D.PontDe(v) then return cfg.Atelier.Plafond, cfg.Atelier.Vitesse, true end
    return cfg.Reparation.Plafond, cfg.Reparation.Vitesse, false
end

