-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/mugen_resonance.lua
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

if SERVER then include("ark_sv_blocs/autorun/mugen_resonance.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/mugen_resonance.lua, plus envoyee aux joueurs

if CLIENT then

    hook.Add("InputMouseApply", "Ark_MugenResonance_MouseInvert", function(cmd, x, y, ang)
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:GetNWBool("Ark_MugenResonance", false) then return end

        local endTime = ply:GetNWFloat("Ark_MugenResonanceEnd", 0)
        if endTime > 0 and CurTime() > endTime then return end

        local ang = cmd:GetViewAngles()
        local sensitivity = 0.022

        ang.pitch = math.Clamp(ang.pitch - (y * sensitivity), -89, 89)

        ang.yaw = ang.yaw + (x * sensitivity)

        cmd:SetViewAngles(ang)

        return true
    end)

    hook.Remove("CreateMove", "Ark_MugenResonance_InvertMouse")

    hook.Add("HUDPaint", "Ark_MugenResonance_Visual_HUD", function()
        -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
        if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:GetNWBool("Ark_MugenResonance", false) then return end

        surface.SetDrawColor(50, 0, 100, 100)
        surface.DrawRect(0, 0, ScrW(), ScrH())

        draw.SimpleText("INVERSION", "DermaLarge", ScrW()/2, ScrH()/2 - 50, Color(200, 50, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Vos sens sont perturbés...", "DermaDefault", ScrW()/2, ScrH()/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end)
end

