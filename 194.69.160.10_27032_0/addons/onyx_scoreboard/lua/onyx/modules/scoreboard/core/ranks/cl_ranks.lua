-- oink.industries
-- lua source: addons/onyx_scoreboard/lua/onyx/modules/scoreboard/core/ranks/cl_ranks.lua
-- by p1ng :D

onyx.scoreboard.nameEffects = {}

--- Register (or replace) a player-name visual effect.
-- @param id string Effect id
-- @param func function Draw callback
-- @return nil
function onyx.scoreboard:RegisterNameEffect(id, func)
    for index, data in ipairs(onyx.scoreboard.nameEffects) do
        if (data.id == id) then
            data.func = func
            return
        end
    end

    table.insert(onyx.scoreboard.nameEffects, {
        id = id,
        func = func,
        name = ('scoreboard_eff_' .. id)
    })
end

function onyx.scoreboard:FindNameEffect(id)
    for index, data in ipairs(self.nameEffects) do
        if (data.id == id) then
            return data, index
        end
    end
end

do
    local COLOR_SHADOW = Color(0, 0, 0, 100)
    local COLOR_BASE = color_white -- readable name; rank color is accent only
    local SHADOW_DISTANCE = 2
    local FONT_GLOW = 'onyx.scoreboard.NameGlow'

    local ColorAlpha = ColorAlpha
    local SimpleText = draw.SimpleText

    --- Resolve body + matching blur font (same family/size — avoids double-name ghosting).
    -- @return string, string fontCommon, fontGlow
    local function getNameFonts()
        local LD = onyx.scoreboard.LD
        local common = (LD and LD.font and LD.font.body) or onyx.Font('Comfortaa SemiBold@16')
        return common, FONT_GLOW
    end

    --- Prefer LD text token when available; honor optional override from rank textMode.
    -- @param override Color|nil
    -- @return Color
    local function resolveBase(override)
        if (istable(override) and override.r and override.g and override.b) then
            return override
        end
        local LD = onyx.scoreboard.LD
        return (LD and LD.C and LD.C.text) or COLOR_BASE
    end

    --- Resolve body color from rank textMode id.
    -- @param mode string|nil white|color|black
    -- @param accent Color Rank accent color
    -- @return Color
    function onyx.scoreboard.ResolveNameBaseColor(mode, accent)
        if (mode == 'color' and istable(accent)) then
            return accent
        end
        if (mode == 'black') then
            return color_black
        end
        return resolveBase(nil)
    end

    --- Build glow font from the active LD body pack (or Comfortaa fallback).
    -- @return nil
    local function rebuildGlowFont()
        local face = 'Tahoma'
        local size = 15
        local weight = 500

        if (LDUI and LDUI.FontPacks) then
            local packId = LDUI.ActiveFontPack or 'lockdown'
            for _, pack in ipairs(LDUI.FontPacks) do
                if (pack.id == packId) then
                    face = pack.body or face
                    break
                end
            end
            size = (LDUI.S and LDUI.S(15)) or size
        else
            size = onyx.ScaleTall(16)
        end

        surface.CreateFont(FONT_GLOW, {
            font = face,
            size = size,
            weight = weight,
            blursize = 2,
            extended = true,
            antialias = true,
        })
    end

    rebuildGlowFont()

    hook.Add('OnScreenSizeChanged', 'onyx.scoreboard.NameGlowFont', rebuildGlowFont)

    -- Common: base body + soft rank-color wash
    onyx.scoreboard:RegisterNameEffect('default', function(text, x, y, color, ax, ay, _rx, _ry, baseColor)
        local fontCommon, fontGlow = getNameFonts()
        local base = resolveBase(baseColor)
        SimpleText(text, fontCommon, x + SHADOW_DISTANCE, y + SHADOW_DISTANCE, COLOR_SHADOW, ax, ay)
        SimpleText(text, fontGlow, x, y, ColorAlpha(color, 40), ax, ay)
        SimpleText(text, fontCommon, x, y, base, ax, ay)
    end)

    -- Glow: base body, animated rank-color glow
    onyx.scoreboard:RegisterNameEffect('glow', function(text, x, y, color, ax, ay, _rx, _ry, baseColor)
        local fontCommon, fontGlow = getNameFonts()
        local base = resolveBase(baseColor)
        SimpleText(text, fontCommon, x + SHADOW_DISTANCE, y + SHADOW_DISTANCE, COLOR_SHADOW, ax, ay)
        SimpleText(text, fontGlow, x, y, ColorAlpha(color, 80 + 80 * math.abs(math.sin(CurTime() * 2))), ax, ay)
        SimpleText(text, fontCommon, x, y, base, ax, ay)
    end)

    -- Rainbow accents over base body
    onyx.scoreboard:RegisterNameEffect('rainbow', function(text, x, y, color, ax, ay, _rx, _ry, baseColor)
        local fontCommon, fontGlow = getNameFonts()
        local base = resolveBase(baseColor)
        local lastX = x
        local counter = 0
        local speed = CurTime() * 50

        SimpleText(text, fontCommon, x + SHADOW_DISTANCE, y + SHADOW_DISTANCE, COLOR_SHADOW, ax, ay)
        SimpleText(text, fontCommon, x, y, base, ax, ay)

        for _, code in utf8.codes(text) do
            local offset = counter * 5
            local charColor = HSVToColor((speed + offset) % 360, 1, 1)

            counter = counter + 1
            lastX = lastX + select(1, SimpleText(utf8.char(code), fontGlow, lastX, y, ColorAlpha(charColor, 140), ax, ay))
        end
    end)

    -- Wavy Dual: base ↔ rank color
    onyx.scoreboard:RegisterNameEffect('wavy_dual', function(text, x, y, color, ax, ay, _rx, _ry, baseColor)
        local fontCommon = getNameFonts()
        local base = resolveBase(baseColor)
        local lastX = x
        local counter = 0
        local speed = CurTime() * 5

        for _, code in utf8.codes(text) do
            local offset = math[counter % 2 == 0 and 'cos' or 'sin'](speed)
            local fraction = math.abs(offset)
            local charColor = onyx.LerpColor(fraction, base, color)
            local char = utf8.char(code)

            counter = counter + 1

            SimpleText(char, fontCommon, lastX + SHADOW_DISTANCE, y + offset * .05 + SHADOW_DISTANCE, COLOR_SHADOW, ax, ay)
            lastX = lastX + select(1, SimpleText(char, fontCommon, lastX, y + offset * .05, charColor, ax, ay))
        end
    end)

    -- Gradient: base body, rank-color lower band
    onyx.scoreboard:RegisterNameEffect('gradient_invert', function(text, x, y, color, ax, ay, realX, realY, baseColor)
        local fontCommon = getNameFonts()
        local base = resolveBase(baseColor)

        SimpleText(text, fontCommon, x + SHADOW_DISTANCE, y + SHADOW_DISTANCE, COLOR_SHADOW, ax, ay)
        local textW, textH = SimpleText(text, fontCommon, x, y, base, ax, ay)

        local realYStart = realY - textH * .5

        render.SetScissorRect(realX, realYStart + textH * .65, realX + textW, realYStart + textH, true)
            SimpleText(text, fontCommon, x, y, color, ax, ay)
        render.SetScissorRect(0, 0, 0, 0, false)
    end)

    -- Scanning: base body, rank-color scan line
    onyx.scoreboard:RegisterNameEffect('scanning_vertical', function(text, x, y, color, ax, ay, realX, realY, baseColor)
        local fontCommon, fontGlow = getNameFonts()
        local base = resolveBase(baseColor)
        SimpleText(text, fontCommon, x + SHADOW_DISTANCE, y + SHADOW_DISTANCE, COLOR_SHADOW, ax, ay)
        SimpleText(text, fontGlow, x, y, ColorAlpha(color, 30), ax, ay)
        local textW, textH = SimpleText(text, fontCommon, x, y, base, ax, ay)

        local realYStart = realY - textH * .5
        local animYStart = realYStart + textH * ((CurTime() * .5) % 1.5)
        local scanLineRadius = textH * .15

        render.SetScissorRect(realX, animYStart, realX + textW, animYStart + scanLineRadius, true)
            SimpleText(text, fontCommon, x, y, color, ax, ay)
        render.SetScissorRect(0, 0, 0, 0, false)
    end)

    onyx.scoreboard:RegisterNameEffect('scanning_horizontal', function(text, x, y, color, ax, ay, realX, realY, baseColor)
        local fontCommon, fontGlow = getNameFonts()
        local base = resolveBase(baseColor)
        SimpleText(text, fontCommon, x + SHADOW_DISTANCE, y + SHADOW_DISTANCE, COLOR_SHADOW, ax, ay)
        SimpleText(text, fontGlow, x, y, ColorAlpha(color, 30), ax, ay)
        local textW, textH = SimpleText(text, fontCommon, x, y, base, ax, ay)

        local realYStart = realY - textH * .5
        local animXStart = realX + textW * ((CurTime() * 1) % 1.5)
        local scanLineRadius = textW * .1

        render.SetScissorRect(animXStart, realYStart, animXStart + scanLineRadius, realYStart + textH, true)
            SimpleText(text, fontCommon, x, y, color, ax, ay)
        render.SetScissorRect(0, 0, 0, 0, false)
    end)
end

net.Receive('onyx.scoreboard:SyncRanks', function(length)
    local rawData = net.ReadData(length)
    local parsedData = pon.decode(rawData)

    onyx.scoreboard.ranks = parsedData
    onyx.scoreboard:Print('Synchronized ranks.')

    hook.Run('onyx.scoreboard.SyncedRanks')
end)
