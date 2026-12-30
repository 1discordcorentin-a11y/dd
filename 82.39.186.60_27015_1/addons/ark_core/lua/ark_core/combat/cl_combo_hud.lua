-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/combat/cl_combo_hud.lua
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

local COMBO_IDLE = 3
local COMBO_FADE = 1
local BUMP_DUR = 0.22
local BUMP_PEAK = 0.14

local COMBO_GLOBAL_SCALE = 0.40

local COMBO_DAMAGE_SCALE_MUL = 0.46

local COMBO_TOP_FRAC = 0.27

local COMBO_MARGIN_FRAC = 0.024

local COMBO_DIGIT_HIT_GAP_MIN_PX = 6
local COMBO_DIGIT_HIT_PULL_FRAC = -0.0015

local MAT_HIT_PRIMARY = "ark_images/combohud/t_ui_announce_hit_text_locl_0"
local MAT_HIT_FALLBACK = "ark_images/combohud/t_ui_announce_flash_02_additive_bc"
local MAT_HIT_FX = "ark_images/combohud/t_ui_announce_hit_fx2"

local COMBO_FX_SCALE_DUR = 0.2

local COMBO_FX_BASE_MUL = 1.06

local COMBO_FX_SIZE_MUL = 3

local COMBO_FX_ROT_SPEED = 90
local COMBO_FX_ROT_BASE = -8

local REF_W, REF_H = 1920, 1080
local function UIScale()
    return math.min(ScrW() / REF_W, ScrH() / REF_H)
end

-- Polices du fallback texte, dimensionnées en fonction de la HAUTEUR d'écran
-- (responsive). Avant, le fallback utilisait DermaDefault/ChatFont (taille fixe)
-- -> minuscule sur grand écran. Rebuild au changement de résolution.
local FB_FONT_BIG, FB_FONT_SMALL = "ARK_ComboFB_Big", "ARK_ComboFB_Small"
local function buildComboFallbackFonts()
    surface.CreateFont(FB_FONT_BIG, {
        font = "Roboto", size = math.max(16, math.floor(ScrH() * 0.042)), weight = 800, antialias = true,
    })
    surface.CreateFont(FB_FONT_SMALL, {
        font = "Roboto", size = math.max(11, math.floor(ScrH() * 0.026)), weight = 600, antialias = true,
    })
end
buildComboFallbackFonts()
hook.Add("OnScreenSizeChanged", "ARK_ComboHUD_FallbackFonts", buildComboFallbackFonts)

local DIGIT_MID_UE = {
    [0] = "0000", [1] = "0008", [2] = "0007", [3] = "0006", [4] = "0005",
    [5] = "0004", [6] = "0003", [7] = "0002", [8] = "0001", [9] = "0000",
}

local function matDigitPathUE(d)
    d = math.Clamp(math.floor(d), 0, 9)
    return string.format("ark_images/combohud/t_ui_announce_hit_digit__%s_%d", DIGIT_MID_UE[d], d)
end

local function matDigitPathFlat(d)
    d = math.Clamp(math.floor(d), 0, 9)
    return string.format("ark_images/combohud/t_ui_announce_hit_digit__0000_%d", d)
end

local hitMat
local comboFxMat
local digitMats = {}

local function loadComboMat(path)
    if not path or path == "" then return nil end
    local lower = string.lower(path)
    if string.sub(lower, -4) == ".png" then
        local m = Material(path)
        if not m:IsError() then return m end
        return Material(string.sub(path, 1, -5))
    end
    local mPng = Material(path .. ".png")
    if not mPng:IsError() then return mPng end
    return Material(path)
end

local function matSize(m)
    if not m or m:IsError() then return 64, 64 end
    local w, h = m:Width(), m:Height()
    if not w or w <= 0 then w = 64 end
    if not h or h <= 0 then h = 64 end
    return w, h
end

local function ensureDigitMat(i)
    if digitMats[i] then return end
    local m = loadComboMat(matDigitPathUE(i))
    if m:IsError() then
        m = loadComboMat(matDigitPathFlat(i))
    end
    digitMats[i] = m
end

local function ensureMats()
    if not hitMat then
        hitMat = loadComboMat(MAT_HIT_PRIMARY)
        if hitMat:IsError() then
            hitMat = loadComboMat(MAT_HIT_FALLBACK)
        end
    end
    for j = 0, 9 do
        ensureDigitMat(j)
    end
    if not comboFxMat then
        comboFxMat = loadComboMat(MAT_HIT_FX)
    end
end

local function spritesUsable()
    if not hitMat or hitMat:IsError() then return false end
    for j = 0, 9 do
        local m = digitMats[j]
        if not m or m:IsError() then return false end
    end
    return true
end

local function numberToDigitWidths(n)
    local s = tostring(math.max(0, math.floor(n + 0.5)))
    local wsum, hmax = 0, 0
    for i = 1, #s do
        local d = tonumber(string.sub(s, i, i)) or 0
        ensureMats()
        local dw, dh = matSize(digitMats[d])
        wsum = wsum + dw
        if dh > hmax then hmax = dh end
    end
    return s, wsum, hmax
end

local ECH, ALLEGE = 1, false   -- 19/12 : en bataille le compteur est plus petit, plus transparent, sans l'étoile qui tourne
local combo = {
    active = false,
    hits = 0,
    total = 0,
    lastHit = 0,
    fading = false,
    fadeStart = 0,
    bumpStart = 0,
}

net.Receive("ARK_ComboCounterUpdate", function()
    local mode = net.ReadUInt(2)
    if mode == 0 then
        combo.active = false
        combo.fading = false
        return
    end

    combo.active = true
    combo.hits = net.ReadUInt(16)
    combo.total = net.ReadFloat()
    combo.lastHit = CurTime()
    combo.fading = false
    combo.bumpStart = CurTime()
end)

local function drawDigitRowScaled(str, x0, y0, alpha, scaleMul)
    local x = x0
    for i = 1, #str do
        local d = tonumber(string.sub(str, i, i)) or 0
        local m = digitMats[d] or digitMats[0]
        local dw, dh = matSize(m)
        local dw2 = math.max(1, math.floor(dw * scaleMul))
        local dh2 = math.max(1, math.floor(dh * scaleMul))
        surface.SetMaterial(m)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.DrawTexturedRect(x, y0, dw2, dh2)
        x = x + dw2
    end
    return x
end

local function comboRightMarginPx()
    return math.max(3, math.floor(ScrW() * COMBO_MARGIN_FRAC))
end

local function comboTopPx()
    return ScrH() * COMBO_TOP_FRAC
end

local function drawComboHitFx(cx, cy, baseFxW, baseFxH, alpha, now)
    if ALLEGE then return end
    if not comboFxMat or comboFxMat:IsError() then return end
    if baseFxW < 2 or baseFxH < 2 then return end

    local intro = math.min(1, (now - combo.bumpStart) / COMBO_FX_SCALE_DUR)
    local bumpT = math.Clamp((now - combo.bumpStart) / BUMP_DUR, 0, 1)
    local bumpScale = 1 + BUMP_PEAK * math.sin(bumpT * math.pi)
    local matScale = intro * bumpScale

    local ang = COMBO_FX_ROT_BASE + math.fmod(now * COMBO_FX_ROT_SPEED, 360)

    local mtx = Matrix()
    mtx:SetTranslation(Vector(cx, cy, 0))
    mtx:Rotate(Angle(0, 0, ang))
    mtx:Scale(Vector(math.max(matScale, 0.001), math.max(matScale, 0.001), 1))

    cam.PushModelMatrix(mtx)
    surface.SetMaterial(comboFxMat)
    surface.SetDrawColor(255, 255, 255, alpha)
    surface.DrawTexturedRect(-math.floor(baseFxW * 0.5), -math.floor(baseFxH * 0.5), baseFxW, baseFxH)
    cam.PopModelMatrix()
end

local function drawComboTextFallback(alpha)
    local now = CurTime()
    local u = UIScale() * ECH
    local bumpT = math.Clamp((now - combo.bumpStart) / BUMP_DUR, 0, 1)
    local bumpScale = 1 + BUMP_PEAK * math.sin(bumpT * math.pi)
    local sMain = COMBO_GLOBAL_SCALE * u * bumpScale

    local margin = comboRightMarginPx()
    local x = ScrW() - margin
    local y = comboTopPx()
    local sh = Color(0, 0, 0, math.min(220, alpha))

    local line1 = string.format("%d HIT", combo.hits)
    surface.SetFont(FB_FONT_BIG)
    local tw1, h1 = surface.GetTextSize(line1)
    h1 = math.max(h1, 14)

    surface.SetFont(FB_FONT_SMALL)
    local dmgStr = string.format("%.0f HP", combo.total)
    local _, h2 = surface.GetTextSize(dmgStr)

    local cx = x - tw1 * 0.5
    local blockMidY = math.floor(y + (h1 + 3 + h2) * 0.5)
    if comboFxMat and not comboFxMat:IsError() then
        local fW, fH = matSize(comboFxMat)
        local baseFxW = math.max(32, math.floor(fW * COMBO_GLOBAL_SCALE * COMBO_FX_BASE_MUL * COMBO_FX_SIZE_MUL))
        local baseFxH = math.max(32, math.floor(fH * COMBO_GLOBAL_SCALE * COMBO_FX_BASE_MUL * COMBO_FX_SIZE_MUL))
        drawComboHitFx(cx, blockMidY, baseFxW, baseFxH, alpha, now)
    end

    draw.SimpleTextOutlined(line1, FB_FONT_BIG, x, y, Color(255, 210, 96, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 2, sh)
    draw.SimpleTextOutlined(dmgStr, FB_FONT_SMALL, cx, y + h1 + 3, Color(200, 220, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, sh)
end

local function drawComboSprites(alpha)
    local now = CurTime()
    local u = UIScale() * ECH
    local bumpT = math.Clamp((now - combo.bumpStart) / BUMP_DUR, 0, 1)
    local bumpScale = 1 + BUMP_PEAK * math.sin(bumpT * math.pi)
    local sMain = COMBO_GLOBAL_SCALE * u * bumpScale

    local hitW, hitH = matSize(hitMat)
    local hitsStr, hitsW, hitsH = numberToDigitWidths(combo.hits)
    local totStr, totW, totH = numberToDigitWidths(combo.total)

    local hitDrawW = math.max(1, math.floor(hitW * sMain))
    local hitDrawH = math.max(1, math.floor(hitH * sMain))

    local sHitsDigits = hitDrawH / math.max(hitsH, 1)
    local digitHitsW = math.max(1, math.floor(hitsW * sHitsDigits))
    local digitHitsH = math.max(1, math.floor(hitsH * sHitsDigits))
    local sDmg = sHitsDigits * COMBO_DAMAGE_SCALE_MUL

    local refPullPx = REF_W * COMBO_DIGIT_HIT_PULL_FRAC
    local gapDigitsHit = math.floor((COMBO_DIGIT_HIT_GAP_MIN_PX + (refPullPx * bumpScale)) * u)
    gapDigitsHit = math.max(gapDigitsHit, -math.floor(digitHitsW * 0.35))
    local row1H = math.max(hitDrawH, digitHitsH)

    local margin = comboRightMarginPx()
    local right = ScrW() - margin
    local y0 = comboTopPx()

    local col = Color(255, 255, 255, alpha)

    local xHit = right - hitDrawW
    local yHit = y0 + math.floor((row1H - hitDrawH) * 0.5)
    local xDigits = xHit - gapDigitsHit - digitHitsW
    local yDig = y0 + math.floor((row1H - digitHitsH) * 0.5)

    local digitTotW = math.max(1, math.floor(totW * sDmg))
    local digitTotH = math.max(1, math.floor(totH * sDmg))
    local gapRow = math.max(4, math.floor(8 * sMain))
    local yTot = y0 + row1H + gapRow
    local blockLeft = xDigits
    local blockW = right - blockLeft
    local cx = blockLeft + blockW * 0.5
    local xTot = math.floor(cx - digitTotW * 0.5)

    if comboFxMat and not comboFxMat:IsError() then
        local fW, fH = matSize(comboFxMat)
        local baseFxW = math.max(32, math.floor(fW * COMBO_GLOBAL_SCALE * COMBO_FX_BASE_MUL * COMBO_FX_SIZE_MUL))
        local baseFxH = math.max(32, math.floor(fH * COMBO_GLOBAL_SCALE * COMBO_FX_BASE_MUL * COMBO_FX_SIZE_MUL))
        local blockBottom = yTot + digitTotH
        local fxCy = math.floor((y0 + blockBottom) * 0.5)
        drawComboHitFx(cx, fxCy, baseFxW, baseFxH, alpha, now)
    end

    surface.SetMaterial(hitMat)
    surface.SetDrawColor(col.r, col.g, col.b, col.a)
    surface.DrawTexturedRect(xHit, yHit, hitDrawW, hitDrawH)

    drawDigitRowScaled(hitsStr, xDigits, yDig, alpha, sHitsDigits)
    drawDigitRowScaled(totStr, xTot, yTot, alpha, sDmg)
end

hook.Add("HUDPaint", "ARK_ComboHUD_Draw", function()
    ensureMats()

    local showCombo = combo.active
    local now = CurTime()
    local alpha = 255

    if showCombo then
        if not combo.fading then
            if now - combo.lastHit >= COMBO_IDLE then
                combo.fading = true
                combo.fadeStart = now
            end
        else
            local t = (now - combo.fadeStart) / COMBO_FADE
            if t >= 1 then
                combo.active = false
                combo.fading = false
                showCombo = false
            else
                alpha = math.floor(255 * (1 - t))
            end
        end
    end

    if not showCombo then return end

    ALLEGE = ArkHUD and ArkHUD.Allege and ArkHUD.Allege() or false
    ECH = ALLEGE and 0.6 or 1
    if ALLEGE then alpha = math.floor(alpha * 0.55) end

    if spritesUsable() then
        drawComboSprites(alpha)
    else
        drawComboTextFallback(alpha)
    end
end)

