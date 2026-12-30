-- oink.industries
-- lua source: addons/ark_core/lua/entities/npc_ark_healer/cl_init.lua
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

function ENT:Draw()
    self:DrawModel()
end

net.Receive("Ark_Healer_Fade", function()

    local startTime = CurTime()
    local duration = 4

    hook.Add("HUDPaint", "Ark_HealerFadeEffect", function()
        local t = CurTime() - startTime

        if t >= duration then
            hook.Remove("HUDPaint", "Ark_HealerFadeEffect")
            return
        end

        if t <= 2 then
            local alpha = (t / 2) * 255
            surface.SetDrawColor(0, 0, 0, alpha)
            surface.DrawRect(0, 0, ScrW(), ScrH())

        else
            local alpha = ((duration - t) / 2) * 255
            surface.SetDrawColor(0, 0, 0, alpha)
            surface.DrawRect(0, 0, ScrW(), ScrH())
        end
    end)
end)

