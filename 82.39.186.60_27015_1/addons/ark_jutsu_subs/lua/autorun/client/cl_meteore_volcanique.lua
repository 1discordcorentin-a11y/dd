-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_meteore_volcanique.lua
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

net.Receive("Ark_VM_MeteorImpactFrame", function()
    local pos = net.ReadVector()
    local range = math.max(0, net.ReadFloat() or 0)
    if range <= 0 then return end

    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end

    if lp:GetPos():DistToSqr(pos) > range * range then return end

    timer.Simple(0, function()
        if not IsValid(lp) or not lp:Alive() then return end
        if lp:GetPos():DistToSqr(pos) > range * range then return end
        if ArkEA_TriggerBwImpactFrame then
            local frames = tonumber(ARK_EA_TIMECODE_BW_FRAMES) or 12
            ArkEA_TriggerBwImpactFrame(frames)
        end
    end)
end)

hook.Add("HUDPaint", "Ark_VM_ChargeBar", function()
    local p = LocalPlayer()
    if not IsValid(p) then return end
    if not p:GetNWBool("Ark_VM_Charging") then return end
    if p:GetNWInt("Ark_VM_Phase") ~= 1 then return end

    local startT = p:GetNWFloat("Ark_VM_ChargeStartTime", 0)
    local maxCh = p:GetNWFloat("Ark_VM_MaxCharge", 5)
    if maxCh <= 0 then maxCh = 5 end

    local frac = math.Clamp((CurTime() - startT) / maxCh, 0, 1)

    local w, h = 70, 420
    local x, y = ScrW() * 0.52 - w / 2, ScrH() * 0.28

    draw.RoundedBox(10, x, y, w, h, Color(0, 0, 0, 140))
    draw.RoundedBox(10, x + 3, y + 3 + (h - 6) * (1 - frac), w - 6, (h - 6) * frac, Color(255, 120, 40, 220))

    draw.SimpleText("Charge (clic droit)", "DermaDefault", x + w / 2, y - 22, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)

local wasRmb = false

hook.Add("Think", "Ark_VM_ReleaseMouse", function()
    local p = LocalPlayer()
    if not IsValid(p) then return end

    if not p:GetNWBool("Ark_VM_Charging") or p:GetNWInt("Ark_VM_Phase") ~= 1 then
        wasRmb = false
        return
    end

    local down = input.IsMouseDown(MOUSE_RIGHT)
    if wasRmb and not down then
        net.Start("Ark_VM_Release")
        net.SendToServer()
    end
    wasRmb = down
end)

