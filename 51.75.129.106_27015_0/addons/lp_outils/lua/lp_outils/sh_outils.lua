-- oink.industries
-- lua source: addons/lp_outils/lua/lp_outils/sh_outils.lua
--[[-------------------------------------------------------------------------
    lp_outils : partagé (même décision chez le client, qui prédit le tir, et le serveur)
---------------------------------------------------------------------------]]
local O = LPOutils
local CT = O.Config.Taser

-- le tireur a-t-il le droit de se servir du taser ? → true, ou false + raison
function O.PeutTirer(att)
    if not IsValid(att) or not att:Alive() or att:InVehicle() then return false end
    if LPReddition and LPReddition.Entrave and LPReddition.Entrave(att) then return false end
    if LPPolice and LPPolice.EstMenotte and LPPolice.EstMenotte(att) then return false end
    if CT.ReserveAgents and LPPolice and LPPolice.EstAgent and not LPPolice.EstAgent(att) then
        return false, "Le taser est réservé aux agents en service."
    end
    return true
end

