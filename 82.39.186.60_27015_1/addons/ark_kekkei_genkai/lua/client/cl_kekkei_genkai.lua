-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/client/cl_kekkei_genkai.lua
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

if SERVER then return end

net.Receive("Ark_KG_SyncFull", function()
    local ok = net.ReadBool()
    if not ok then
        LocalPlayer().Ark_Kekkeigenkai = nil
        LocalPlayer().Ark_KG_Jutsus = {}
        return
    end

    local kgName = net.ReadString()
    local jutsus = net.ReadTable()
    local skillPoints = net.ReadInt(16)

    LocalPlayer().Ark_Kekkeigenkai = (kgName ~= "") and kgName or nil
    LocalPlayer().Ark_KG_Jutsus = jutsus or {}
    LocalPlayer():SetNWInt("CharacterSkillPoints", skillPoints)

    hook.Run("OnKGUpdated")
    hook.Run("Ark_JutsusUpdated")
end)

net.Receive("Ark_KG_UpdateSingleJutsu", function()
    local jutsuKey = net.ReadString()
    local level = net.ReadUInt(8)
    local skillPoints = net.ReadUInt(16)

    LocalPlayer().Ark_KG_Jutsus = LocalPlayer().Ark_KG_Jutsus or {}
    LocalPlayer().Ark_KG_Jutsus[jutsuKey] = level
    LocalPlayer():SetNWInt("CharacterSkillPoints", skillPoints)

    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = ARK_COMBAT.LearnedJutsus or {}
    ARK_COMBAT.LearnedJutsus[jutsuKey] = level

    hook.Run("OnKGUpdated")
    hook.Run("Ark_JutsusUpdated")
end)

function ARK_KG_GetPlayerKG()
    return LocalPlayer().Ark_Kekkeigenkai
end

function ARK_KG_GetJutsuLevel(jutsuKey)
    if not LocalPlayer().Ark_KG_Jutsus then return 0 end
    return LocalPlayer().Ark_KG_Jutsus[jutsuKey] or 0
end

function ARK_KG_HasKG()
    return LocalPlayer().Ark_Kekkeigenkai ~= nil
end

function ARK_KG_RequestSync()
    net.Start("Ark_KG_RequestSync")
    net.SendToServer()
end

-- Objets ConVar cachés une fois : GetConVar par frame dans 4 hooks de rendu évité
local cvRantonDebug   = CreateClientConVar("ranton_showdebug", "0", true, false, "1 = wireframes temps réel Laser Circus / Nuage / Noir Total")

local ang0 = Angle(0, 0, 0)

local function drawRantonDebugZones()
    local cv = cvRantonDebug
    if not cv or not cv:GetBool() then return end
    if not render or not render.DrawWireframeBox then return end

    render.SetColorMaterial()

    for _, p in ipairs(player.GetAll()) do
        if IsValid(p) then
            if p:GetNWBool("Ark_RantonCircus_Active", false) then
                local c = p:GetNWVector("Ark_RantonCircus_Origin", vector_origin)
                local r = p:GetNWFloat("Ark_RantonCircus_Rad", 0)
                local zh = p:GetNWFloat("Ark_RantonCircus_ZH", 0)
                if c:LengthSqr() > 4 and r > 1 and zh > 1 then
                    render.DrawWireframeBox(c, ang0, Vector(-r, -r, -zh), Vector(r, r, zh), Color(255, 210, 90, 220), true)
                end
            end

            if p:GetNWBool("Ark_RantonNuage_Active", false) then
                local r = p:GetNWFloat("Ark_RantonNuage_DbgR", 0)
                local zmin = p:GetNWFloat("Ark_RantonNuage_DbgZMin", 0)
                local zmax = p:GetNWFloat("Ark_RantonNuage_DbgZMax", 0)
                if r > 1 and zmax > zmin then
                    local o = p:GetPos()
                    local half = (zmax - zmin) * 0.5
                    local cz = o.z - (zmax + zmin) * 0.5
                    render.DrawWireframeBox(Vector(o.x, o.y, cz), ang0, Vector(-r, -r, -half), Vector(r, r, half), Color(170, 150, 255, 220), true)
                end
            end

            if p:GetNWBool("Ark_RantonNoir_Active", false) then
                local c = p:GetNWVector("Ark_RantonNoir_DbgO", vector_origin)
                local r = p:GetNWFloat("Ark_RantonNoir_DbgR", 0)
                local zh = p:GetNWFloat("Ark_RantonNoir_DbgZH", 0)
                if c:LengthSqr() > 4 and r > 1 and zh > 1 then
                    render.DrawWireframeBox(c, ang0, Vector(-r, -r, -zh), Vector(r, r, zh), Color(160, 160, 200, 220), true)
                end
            end
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ARK_Ranton_ShowDebugZones", drawRantonDebugZones)

local cvKomyotonDebug = CreateClientConVar("komyoton_showdebug", "0", true, false, "1 = wireframes temps réel Komyoton")

local function drawKomyotonDebugZones()
    local cv = cvKomyotonDebug
    if not cv or not cv:GetBool() then return end
    if not render or not render.DrawWireframeBox then return end

    render.SetColorMaterial()

    for _, p in ipairs(player.GetAll()) do
        if not IsValid(p) then continue end

        if p:GetNWBool("Ark_Komyoton2_Active", false) and render.DrawWireframeSphere then
            local hr = p:GetNWFloat("Ark_Komyoton2_HealRadius", 0)
            if hr > 1 then
                local c = p:WorldSpaceCenter()
                render.DrawWireframeSphere(c, hr, 22, 14, Color(120, 255, 200, 200), true)
            end
        end

        if p:GetNWBool("Ark_Komyoton3_Active", false) then
            local c = p:GetNWVector("Ark_Komyoton3_Origin", vector_origin)
            local r = p:GetNWFloat("Ark_Komyoton3_Radius", 0)
            local zh = p:GetNWFloat("Ark_Komyoton3_ZHalf", 0)
            if c:LengthSqr() > 4 and r > 1 and zh > 1 then
                render.DrawWireframeBox(c, ang0, Vector(-r, -r, -zh), Vector(r, r, zh), Color(120, 220, 255, 220), true)
            end
        end

        if p:GetNWBool("Ark_Komyoton5_Channeling", false) then
            local radius = p:GetNWFloat("Ark_Komyoton5_Radius", 0)
            local center = p:WorldSpaceCenter()
            if center:LengthSqr() > 4 and radius > 1 then
                render.DrawWireframeBox(
                    center,
                    ang0,
                    Vector(-radius, -radius, -radius),
                    Vector(radius, radius, radius),
                    Color(255, 235, 140, 220),
                    true
                )
            end
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ARK_Komyoton_ShowDebugZones", drawKomyotonDebugZones)

local cvJikutonDebug = CreateClientConVar("jikuton_showdebug", "0", true, false, "1 = wireframes temps réel sorts Jikūton (Slow / Stasis / Disorder)")

local function drawJikutonDebugZones()
    local cv = cvJikutonDebug
    if not cv or not cv:GetBool() then return end
    if not render or not render.DrawWireframeBox then return end

    render.SetColorMaterial()

    local now = CurTime()

    for _, p in ipairs(player.GetAll()) do
        if not IsValid(p) then

        else
            if (p:GetNWFloat("Ark_JikutonDbg_SlowTraceEnd", 0) or 0) > now then
                local len = p:GetNWFloat("Ark_JikutonDbg_SlowTraceLen", 0)
                if len > 32 and render.DrawWireframeSphere then
                    local start = p:GetShootPos()
                    local dir = p:GetAimVector()
                    local seg = math.min(len, 4096)
                    local step = 96
                    local n = math.max(1, math.ceil(seg / step))
                    for i = 0, n do
                        local t = (i / n) * seg
                        local pt = start + dir * t
                        render.DrawWireframeSphere(pt, 7, 6, 6, Color(120, 255, 200, 200), true)
                    end
                end
            end

            if (p:GetNWFloat("Ark_JikutonDbg_StasisEnd", 0) or 0) > now then
                local c = p:GetNWVector("Ark_JikutonDbg_StasisPos", vector_origin)
                local r = p:GetNWFloat("Ark_JikutonDbg_StasisRad", 0)
                local zh = p:GetNWFloat("Ark_JikutonDbg_StasisZH", 0)
                if c:LengthSqr() > 4 and r > 1 and zh > 1 then
                    render.DrawWireframeBox(c, ang0, Vector(-r, -r, -zh), Vector(r, r, zh), Color(160, 220, 255, 220), true)
                end
            end
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ARK_Jikuton_ShowDebugZones", drawJikutonDebugZones)

local cvKutonDebug = CreateClientConVar("kuton_showdebug", "0", true, false, "1 = wireframes temps réel Kūton : rayon Chunin + triggers Horizon")

local function KutonDbg_GetLeftHandPos(ply)
    if not IsValid(ply) then return vector_origin end
    local bone = ply:LookupBone("ValveBiped.Bip01_L_Hand")
    if not bone then
        return ply:GetShootPos() + ply:GetAimVector() * 16
    end
    local mat = ply:GetBoneMatrix(bone)
    if not mat then
        return ply:GetShootPos() + ply:GetAimVector() * 16
    end
    return mat:GetTranslation()
end

local function KutonDbg_BeamWorldEndPos(start, dir, maxDist, ply)
    local traveled = 0
    local pos = start
    local remain = maxDist
    local filterEnts = { ply }

    while remain > 2 do
        local tr = util.TraceLine({
            start = pos,
            endpos = pos + dir * remain,
            filter = filterEnts,
            mask = MASK_SHOT_HULL,
        })

        if not tr.Hit then
            return pos + dir * remain
        end

        local seg = tr.Fraction * remain
        traveled = traveled + seg

        if tr.HitWorld then
            return tr.HitPos
        end

        if IsValid(tr.Entity) and tr.Entity:IsPlayer() then
            pos = tr.HitPos + dir * 3
            remain = maxDist - traveled
            filterEnts[#filterEnts + 1] = tr.Entity
        else
            return tr.HitPos
        end
    end

    return pos
end

local function drawKutonDebugZones()
    local cv = cvKutonDebug
    if not cv or not cv:GetBool() then return end
    if not render or not render.DrawWireframeSphere then return end

    render.SetColorMaterial()

    local now = CurTime()

    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) or not ply:IsPlayer() then continue end

        local laserEnd = ply:GetNWFloat("Ark_KutonLaserEnd", 0) or 0
        if laserEnd > now then
            local range = ply:GetNWFloat("Ark_KutonLaserRange", 1300)
            local beamR = math.max(4, ply:GetNWFloat("Ark_KutonLaserBeamRad", 48))

            local dir = ply:GetAimVector()
            dir:Normalize()
            local hand = KutonDbg_GetLeftHandPos(ply)
            local segStart = hand + dir * 4
            local beamEnd = KutonDbg_BeamWorldEndPos(segStart, dir, range, ply)

            local segLen = segStart:Distance(beamEnd)
            local step = math.max(48, beamR * 1.5)
            local n = math.max(1, math.ceil(segLen / step))
            for i = 0, n do
                local t = i / n
                local pt = LerpVector(t, segStart, beamEnd)
                render.DrawWireframeSphere(pt, beamR * 0.92, 7, 7, Color(200, 90, 255, 200), true)
            end
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ARK_Kuton_ShowDebugZones", drawKutonDebugZones)

surface.CreateFont("Ark_KutonDebugHUD_Title", {
    font = "Tahoma",
    size = 15,
    weight = 800,
    antialias = true,
})
surface.CreateFont("Ark_KutonDebugHUD_Body", {
    font = "Tahoma",
    size = 14,
    weight = 500,
    antialias = true,
})

hook.Add("HUDPaint", "ARK_KutonDebug_PortalBuffHUD", function()
    local cv = cvKutonDebug
    if not cv or not cv:GetBool() then return end

    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end

    local rows = {}
    local body = lp.ARK_KutonPortalHUD or ""
    if body ~= "" then
        for _, line in ipairs(string.Explode("\n", body)) do
            if line ~= "" then rows[#rows + 1] = line end
        end
    end

    local selfEnd = lp:GetNWFloat("Ark_KutonPortalSelfBuffEnd", 0)
    if selfEnd > CurTime() then
        local remain = math.max(0, math.ceil(selfEnd - CurTime()))
        local selfMult = tonumber(lp:GetNWFloat("Ark_KutonPortalSelfBuffMult", 1)) or 1
        local selfPct = math.max(0, math.floor(((selfMult - 1) * 100) + 0.5))
        rows[#rows + 1] = string.format("Traversee lanceur : +%d%% (%ds)", selfPct, remain)
    end

    local voidStacks = math.max(0, lp.ARK_KutonPassive_stacks or 0)
    local voidPct    = math.max(0, math.floor((lp.ARK_KutonPassive_pct or 0) * 100 + 0.5))
    if voidStacks > 0 then
        rows[#rows + 1] = string.format("Passif marques : +%d%% (x%d)", voidPct, voidStacks)
    end

    if #rows == 0 then return end

    local title = "Kuton Debug - Bonus portails"
    local margin = 16
    local lineGap = 2

    surface.SetFont("Ark_KutonDebugHUD_Title")
    local tw, th = surface.GetTextSize(title)
    surface.SetFont("Ark_KutonDebugHUD_Body")
    local maxW = tw
    local bh = 0
    for _, r in ipairs(rows) do
        local w, h = surface.GetTextSize(r)
        if w > maxW then maxW = w end
        bh = bh + h + lineGap
    end
    bh = bh - lineGap

    local padX, padY = 10, 8
    local boxW = maxW + padX * 2
    local titleH = th + 4
    local boxH = padY * 2 + titleH + bh
    local x0 = ScrW() - margin - boxW
    local y0 = ScrH() - margin - boxH

    draw.RoundedBox(6, x0, y0, boxW, boxH, Color(10, 8, 16, 205))
    draw.RoundedBoxEx(6, x0, y0, boxW, titleH + padY, Color(160, 90, 255, 45), true, true, false, false)
    draw.SimpleTextOutlined(title, "Ark_KutonDebugHUD_Title", x0 + boxW - padX, y0 + padY + 2,
        Color(210, 170, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 220))

    local cy = y0 + padY + titleH + 2
    local rx = x0 + boxW - padX
    for _, r in ipairs(rows) do
        local col = Color(236, 234, 245)
        if r:find("%(%d+s%)", 1) then
            col = Color(255, 210, 160)
        end
        draw.SimpleTextOutlined(r, "Ark_KutonDebugHUD_Body", rx, cy, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 200))
        surface.SetFont("Ark_KutonDebugHUD_Body")
        local _, h = surface.GetTextSize(r)
        cy = cy + h + lineGap
    end
end)

concommand.Add("ark_kuton_showdebug", function(_, _, args)
    local v = tonumber(args[1] or "1") or 0
    RunConsoleCommand("kuton_showdebug", v > 0 and "1" or "0")
end)

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

-- Le rendu du laser Chrono Disorder a ete RETIRE avec la technique : le
-- serveur n'ecrit plus Ark_JikutonDbg_DisorderEnd, plus rien ne l'activait.
-- La bulle de Dilatation Temporelle qui la remplace se rend toute seule
-- (entite ent_jikuton_zone_temporelle).

print("[ARK KG] Client handler loaded")

