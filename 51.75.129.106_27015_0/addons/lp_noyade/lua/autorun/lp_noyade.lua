-- oink.industries
-- lua source: addons/lp_noyade/lua/autorun/lp_noyade.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_noyade 1.0.0 (11/11/2026) — noyade sous l'eau
    Garry's Mod ne fait pas perdre de vie à un joueur qui reste sous l'eau : ce système l'ajoute.
    - Tête sous l'eau (WaterLevel 3) : la réserve d'air baisse (20 s). Vide : 10 dégâts de noyade par seconde (DMG_DROWN),
      jusqu'à la mort (coma de lp_secours, comme toute autre mort). Hors de l'eau : l'air revient en 4 s.
    - Pas concernés : mort, noclip, staff en service, joueur dans un véhicule.
    - Client : jauge d'air (10 bulles) au-dessus du HUD dès qu'on manque d'air, écran qui s'assombrit quand elle est vide.
      Calculée chez le joueur avec les mêmes règles : aucun message réseau. Les dégâts sont décidés par le serveur seul.
    Coût serveur : une minuterie de 0,5 s sur les joueurs connectés (un test de niveau d'eau chacun).
    Commandes (superadmin) : lp_noyade_etat, lp_noyade_test (en jeu : état vu par le serveur + essai d'un coup).
---------------------------------------------------------------------------]]
LPNoyade = LPNoyade or {}
LPNoyade.Version = "1.0.2"
LPNoyade.Config = {
    Air        = 20,     -- s d'air sous l'eau avant les premiers dégâts
    Recuperer  = 4,      -- s pour retrouver tout son air hors de l'eau
    Degats     = 10,     -- points de vie perdus par coup une fois l'air vide…
    Intervalle = 1,      -- … toutes les N secondes
    Sons = { "player/pl_drown1.wav", "player/pl_drown2.wav", "player/pl_drown3.wav" },   -- jeu de base (HL2), ignorés s'ils manquent
}

-- le joueur peut-il se noyer en ce moment ? (mêmes règles côté serveur et côté client)
function LPNoyade.Concerne(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    if ply:GetMoveType() == MOVETYPE_NOCLIP or ply:InVehicle() then return false end
    if LPMod and isfunction(LPMod.EnService) and LPMod.EnService(ply) then return false end
    return ply:WaterLevel() >= 3
end

AddCSLuaFile("lp_noyade/cl_noyade.lua")
if SERVER then include("lp_noyade/sv_noyade.lua") else include("lp_noyade/cl_noyade.lua") end

