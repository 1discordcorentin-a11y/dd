-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_uchiha_susano_parfait/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

local ALPHA = 200 / 255  -- ~78% opaque, régler entre 0 et 1

function ENT:Draw()
    render.SetColorModulation(161/255, 0, 1)
    render.SetBlend(ALPHA)
    self:DrawModel()
    render.SetBlend(1)
    render.SetColorModulation(1, 1, 1)
end

function ENT:Think()
    local owner = self:GetOwner()
    if owner == LocalPlayer() and IsValid(owner) then
        self:SetRenderOrigin(owner:GetPos())
        self:SetRenderAngles(Angle(0, owner:GetAngles().y, 0))
    end
end

net.Receive("SusanooParfait_StartWave", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end
    ParticleEffect("arkaia_explosions_uw_wave_2_2", ply:GetPos(), Angle(0, 0, 0), nil)
end)

local _rWasDown = false
hook.Add("Think", "ARK_SusanooParfait_RKey", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or not ply:GetNWBool("SusanooParfaitActive", false) then
        _rWasDown = false
        return
    end
    local down = input.IsButtonDown(KEY_R)
    if down and not _rWasDown then
        net.Start("SusanooParfait_FlecheR")
        net.SendToServer()
    end
    _rWasDown = down
end)

