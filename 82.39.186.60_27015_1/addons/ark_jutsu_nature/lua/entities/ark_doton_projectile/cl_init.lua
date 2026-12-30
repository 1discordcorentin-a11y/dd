-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/ark_doton_projectile/cl_init.lua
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

if not CLIENT then return end

include("shared.lua")

function ENT:Initialize()
end

function ENT:Draw()
    self:DrawModel()
end

local lastShakeTime = 0

hook.Add("Think", "DotonScreenShakeHandler", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local shakeEnd = ply:GetNWFloat("DotonShakeEnd", 0)
    if shakeEnd > CurTime() then
        if CurTime() - lastShakeTime > 0.1 then
            util.ScreenShake(ply:GetPos(), 0.3, 0.3, 0.1, 200)
            lastShakeTime = CurTime()
        end
    end
end)

