-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_mangekyo_sharingan_shisui.lua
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

local JUTSU_ID = "sub_mangekyo_sharingan_shisui"

-- ─── Nuée de Corbeaux : touche E ──────────────────────────────

timer.Simple(1, function()
    hook.Add("PlayerBindPress", "Ark_ShisuiMSJ_NueeE", function(ply, bind, pressed)
        if not pressed then return end
        if ply ~= LocalPlayer() then return end
        if string.lower(bind or "") ~= "+use" then return end
        if not ply:GetNWBool("Ark_ShisuiMSJ_Active", false) then return end
        if not ARK_COMBAT or not ARK_COMBAT.JutsuMode or ARK_COMBAT.SelectedSlot == 0 then return end

        local selected = (ARK_COMBAT.EquippedJutsus or {})[ARK_COMBAT.SelectedSlot]
        -- Pupille unique : le slot équipé est "sub_sharingan".
        if selected ~= JUTSU_ID and selected ~= "sub_sharingan" then return end

        ply.Ark_ShisuiNueeE_Next = ply.Ark_ShisuiNueeE_Next or 0
        if CurTime() < ply.Ark_ShisuiNueeE_Next then return end
        ply.Ark_ShisuiNueeE_Next = CurTime() + 0.35

        if ply:GetNWBool("Ark_ShisuiNueeActive", false) then
            net.Start("Ark_ShisuiMSJ_RequestTeleport")
            net.SendToServer()
        else
            net.Start("Ark_ShisuiMSJ_RequestNuee")
            net.SendToServer()
        end

        return true
    end)
end)

