-- oink.industries
-- lua source: addons/ark_jutsu_taijutsu/lua/autorun/client/cl_tai_lotus_flash.lua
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

net.Receive("ARK_LotusFlash", function()

    local flashDuration = 0.5
    local flashAlpha = 255

    hook.Add("HUDPaint", "ARK_LotusFlashEffect", function()
        -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
        if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
        if not flashAlpha or flashAlpha <= 0 then
            hook.Remove("HUDPaint", "ARK_LotusFlashEffect")
            return
        end

        surface.SetDrawColor(255, 255, 255, flashAlpha)
        surface.DrawRect(0, 0, ScrW(), ScrH())

        flashAlpha = flashAlpha - (255 / flashDuration) * FrameTime()
    end)
end)

