-- oink.industries
-- lua source: addons/lp_lbd/lua/lp_lbd/sh_lbd.lua
--[[-------------------------------------------------------------------------
    lp_lbd : partagé — munition, ralenti prédit (SetupMove), fonctions communes
---------------------------------------------------------------------------]]
local L = LPLBD
local cfg = L.Config

game.AddAmmoType({ name = cfg.Munition, dmgtype = DMG_CLUB, tracer = TRACER_NONE, plydmg = 0, npcdmg = 0, force = 0, maxcarry = 30 })
if CLIENT then language.Add(cfg.Munition .. "_ammo", "Balle de défense 40 mm") end

-- la cible est-elle ralentie ? (NW2Float posé par le serveur : fin du ralenti)
function L.FinRalenti(ply) return ply:GetNW2Float("LP_LBD_Fin", 0) end
function L.EstRalenti(ply) return L.FinRalenti(ply) > CurTime() end

-- agent autorisé à tirer
function L.PeutTirer(ply)
    if not cfg.ReserveAgents then return true end
    if LPPolice and LPPolice.EstAgent then return LPPolice.EstAgent(ply) == true end
    return true        -- lp_police absent : arme libre
end

-- Ralenti : même calcul serveur et client (prédiction), seulement pour un joueur touché.
-- Serveur : le hook n'existe que tant qu'au moins un joueur est ralenti (sv_lbd). Client : joueur local seulement.
function L.Ralentir(ply, mv)
    if L.FinRalenti(ply) <= CurTime() then return end
    local v = mv:GetMaxClientSpeed() * cfg.Ralenti
    mv:SetMaxClientSpeed(v)
    mv:SetMaxSpeed(v)
end
if CLIENT then
    hook.Add("SetupMove", "LPLBD.Ralenti", function(ply, mv) L.Ralentir(ply, mv) end)
end

-- point suivant d'une balle (pas d'intégration identique serveur / client)
function L.Avancer(b, dt)
    local suiv = b.pos + b.vel * dt
    b.vel = b.vel - Vector(0, 0, cfg.Gravite * dt)
    return suiv
end

