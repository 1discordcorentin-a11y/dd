-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_kirin_flash.lua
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

net.Receive("Ark_Kirin_ScreenFlash", function()
    local flashDuration = 1.5
    local flashStartTime = CurTime()

    hook.Add("HUDPaint", "Kirin_ScreenFlash", function()
        -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
        if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
        local elapsed = CurTime() - flashStartTime

        if elapsed > flashDuration then
            hook.Remove("HUDPaint", "Kirin_ScreenFlash")
            return
        end

        local alpha = 0
        if elapsed < 0.3 then

            alpha = math.Clamp((elapsed / 0.3) * 255, 0, 255)
        else

            local fadeProgress = (elapsed - 0.3) / (flashDuration - 0.3)
            alpha = math.Clamp((1 - fadeProgress) * 255, 0, 255)
        end

        surface.SetDrawColor(255, 255, 255, alpha)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end)
end)

