-- oink.industries
-- lua source: addons/lp_incendies/lua/lp_incendies/sh_base.lua
--[[-------------------------------------------------------------------------
    lp_incendies : fonctions communes + réglages imposés à DarkRP Fire System (partagé)
---------------------------------------------------------------------------]]
local cfg = LPInc.Config

-- Pompier = métier de la catégorie « Sapeurs-pompiers »
function LPInc.EstPompier(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job ~= nil and job.category == cfg.CategoriePompiers
end

function LPInc.Pompiers()
    local l = {}
    for _, p in ipairs(player.GetAll()) do
        if LPInc.EstPompier(p) then l[#l + 1] = p end
    end
    return l
end

function LPInc.EstStaff(ply)
    if not IsValid(ply) then return true end -- console serveur
    if ULib and ULib.ucl and ULib.ucl.query then return ULib.ucl.query(ply, cfg.PermissionStaff) == true end
    return ply:IsAdmin()
end

-- 2.2 : un plafond de nombre à 0 (ou absent) veut dire « sans plafond »
function LPInc.Plafond(v)
    v = tonumber(v) or 0
    if v <= 0 then return math.huge end
    return v
end

-- Réglages imposés à l'addon (après le chargement de sa configuration) et fonctions remplacées
function LPInc.AppliquerConfig()
    if not CH_FireSystem or not CH_FireSystem.Config then return false end
    local C, F = CH_FireSystem.Config, cfg.Feux
    C.Language = F.Langue
    C.MaxFires = (tonumber(F.MaxTotal) or 0) > 0 and F.MaxTotal or 1000000    -- 2.2 : 0 chez nous = sans plafond
    C.SpreadInterval = F.Propagation
    C.AutoTurnOff = F.Extinction
    C.ExtinguishPay = 0                 -- prime d'intervention à la banque (sv_departs), pas d'argent liquide par flamme
    C.ExtinguishCitizenPay = 0
    C.NotifyOnExtinguish = false
    C.DrawActiveFires = false           -- les pompiers ne voient pas les feux à travers les murs : ils sont appelés au 18
    C.EnablePyroJob = false             -- métier Pyromane : le nôtre (jobs.lua)
    C.MaxTrucks = 0                     -- camions : véhicules lp_glide + garage de service
    C.IgniteProps = F.IgniterObjets
    C.RemovePropTimer = 0
    C.FireFightersRequired = cfg.Departs.PompiersMin
    C.ExtinguishAllFiresOnFFLeave = true
    C.EnableXPSupport = false
    C.CabinetCooldown = 1e9             -- armoires à extincteur retirées (jamais posées)

    -- pompier = catégorie DarkRP (au lieu des noms de métiers anglais de l'addon)
    local PMETA = FindMetaTable("Player")
    PMETA.IsFireFighter = function(self) return LPInc.EstPompier(self) end
    return true
end
LPInc.AppliquerConfig()
hook.Add("Initialize", "LPInc.Config", function() LPInc.AppliquerConfig() end)

