-- oink.industries
-- lua source: addons/lp_compat_radio/lua/autorun/client/lp_compat_radio.lua
--[[-------------------------------------------------------------------------
    lp_compat_radio 1.0.0 (21/12/2026) — correctif client pour 3D Stream Radio
    Erreur : streamradio_core/lib.lua:91: attempt to call method 'GetViewEntity' (a nil value)
    (GetCameraEnt ← … ← InternalThink de sent_streamradio, à chaque image).
    Cause probable : la radio demande la vue d'une entité qui n'est pas (encore) un joueur valide,
    par exemple LocalPlayer() pendant la connexion. Player:GetViewEntity n'existe que sur les joueurs :
    sur une autre entité, ou sur l'entité NULL, la méthode n'existe pas.
    Correctif : pour toute entité qui n'en a pas, GetViewEntity renvoie l'entité elle-même
    (même résultat que pour un joueur qui ne regarde pas à travers une caméra).
    Les joueurs gardent leur vraie fonction. Aucun fichier de 3D Stream Radio n'est modifié.
---------------------------------------------------------------------------]]
local ENT = FindMetaTable("Entity")
if ENT and not ENT.GetViewEntity then
    function ENT:GetViewEntity()
        return self
    end
end

