-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/client/cl_katon_skills_extended.lua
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

net.Receive("Ark_KatonDragon_StopPFX", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end
    ply:StopParticlesNamed("arkaia_katon_dragon_souffle_2")
end)

local nueeWasHeld = false
local nueeGraceUntil = 0
hook.Add("CreateMove", "Ark_KatonNuee_Trigger", function(cmd)
    local p = LocalPlayer()
    if not IsValid(p) then return end
    if not p:GetNWBool("Ark_NueeCharging", false) then
        nueeWasHeld = false
        nueeGraceUntil = 0
        return
    end

    if nueeGraceUntil == 0 then
        nueeGraceUntil = CurTime() + 0.35
        nueeWasHeld = bit.band(cmd:GetButtons(), IN_ATTACK2) ~= 0 or input.IsMouseDown(MOUSE_RIGHT)
        return
    end

    local held = bit.band(cmd:GetButtons(), IN_ATTACK2) ~= 0 or input.IsMouseDown(MOUSE_RIGHT)
    if CurTime() >= nueeGraceUntil and not nueeWasHeld and held then
        net.Start("Ark_KatonNuee_Trigger")
        net.SendToServer()
    end
    nueeWasHeld = held
end)

local colBg = Color(0, 0, 0, 160)
local colFire = Color(200, 70, 20, 230)

hook.Add("HUDPaint", "Ark_KatonSkills_HUD", function()
    local p = LocalPlayer()
    if not IsValid(p) or not p:Alive() then return end

    if p:GetNWBool("Ark_KatonDragon_Active") then
        local startT = p:GetNWFloat("Ark_KatonDragon_Start", 0)
        local dur = math.max(p:GetNWFloat("Ark_KatonDragon_Dur", 1), 0.1)
        local frac = 1 - math.Clamp((CurTime() - startT) / dur, 0, 1)

        local w, h = 12, 110
        local x, y = ScrW() * 0.56 - w / 2, ScrH() * 0.42
        draw.RoundedBox(6, x, y, w, h, colBg)
        draw.RoundedBox(6, x + 2, y + 2 + (h - 4) * frac, w - 4, (h - 4) * (1 - frac), colFire)
        draw.SimpleText("Souffle", "DermaDefault", x + w / 2, y - 18, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("(durée)", "DermaDefault", x + w / 2, y + h + 6, Color(220, 220, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    if p:GetNWBool("Ark_NueeCharging") then
        local frac = math.Clamp(p:GetNWFloat("Ark_NueeCharge", 0), 0, 1)
        local w, h = 52, 280
        local x, y = ScrW() * 0.58 - w / 2, ScrH() * 0.22
        draw.RoundedBox(10, x, y, w, h, colBg)
        draw.RoundedBox(10, x + 4, y + 4 + (h - 8) * (1 - frac), w - 8, (h - 8) * frac, Color(255, 140, 50, 220))
        draw.SimpleText("Nuée (RMB = déclencher)", "DermaDefault", x + w / 2, y - 22, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end
end)

