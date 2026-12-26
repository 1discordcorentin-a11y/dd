-- oink.industries
-- lua source: addons/boussole/lua/autorun/client/mcompass.lua
fontRatioChangeTable = fontRatioChangeTable || {}

local function loadFonts()

    local h = Mojito.Compass.Height
    local r = Mojito.Compass.Ratio

    if (r != mCompass_oldFontRatio) then

        for k, v in pairs(fontRatioChangeTable) do

            if ("Mojito.Compass.Fonts.Numbers"..r == v.numberName) then

                mCompass_oldFontRatio = r
                return v

            end

        end

        surface.CreateFont("Mojito.Compass.Fonts.Numbers"..r, {
            font = "Roboto",
            size = math.Round((ScrH() * h) / r),
            antialias = true,
            blursize = 0
        })
        surface.CreateFont("Mojito.Compass.Fonts.Letters", {
            font = "Roboto",
            size = ScrH() * h,
            antialias = true,
            blursize = 0
        })
        local t = {
            ratio = r,
            numberName = "Mojito.Compass.Fonts.Numbers"..r
        }

        table.insert(fontRatioChangeTable, t)
        mCompass_oldFontRatio = r

    end

end

loadFonts()

local function v(arg)

    local arg = tonumber(arg)
    return math.Clamp(arg && arg || 255, 0, 255)

end

-- LBDH perf : la boussole tourne a chaque image. L'ancienne version, pour
-- chacun des ~51 traits, allouait 3 tables et 2 a 5 Color(), effacait tout le
-- pochoir de l'ecran (render.ClearStencil) et reglait 12 etats du pochoir.
-- Ici : deux effacements par image au lieu de ~51 (au premier trait, puis
-- juste avant le dernier, pour laisser aux dessins suivants le meme pochoir
-- qu'avant), les etats fixes regles une fois, aucune allocation.
-- Les deux rectangles-masques (noir, alpha 1/255) sont toujours
-- dessines avant CHAQUE trait, dans le meme ordre qu'avant : leur empilement
-- assombrit le fond et les premiers traits exactement comme avant, et le
-- pochoir laisse passer exactement les memes pixels (les masques d'une image
-- ont tous la meme position et la meme largeur ; un trait court ne descend
-- qu'au quart de la hauteur, un long a la moitie). Rendu identique au pixel.
local render_ClearStencil = render.ClearStencil
local render_SetStencilEnable = render.SetStencilEnable
local render_SetStencilFailOperation = render.SetStencilFailOperation
local render_SetStencilZFailOperation = render.SetStencilZFailOperation
local render_SetStencilPassOperation = render.SetStencilPassOperation
local render_SetStencilCompareFunction = render.SetStencilCompareFunction
local render_SetStencilWriteMask = render.SetStencilWriteMask
local render_SetStencilReferenceValue = render.SetStencilReferenceValue
local render_SetStencilTestMask = render.SetStencilTestMask
local surface_SetDrawColor = surface.SetDrawColor
local surface_SetTextColor = surface.SetTextColor
local surface_DrawRect = surface.DrawRect
local surface_DrawLine = surface.DrawLine
local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local surface_SetTextPos = surface.SetTextPos
local surface_DrawText = surface.DrawText
local math_Round = math.Round
local math_abs = math.abs
local math_Clamp = math.Clamp

-- sEfface : pochoir deja efface pendant cette image ; sActif : pochoir actif
-- et regle (il est coupe pour dessiner les libelles, comme avant).
local sEfface, sActif = false, false

local function compassDrawLine(m1x, m2x, my, mw, mh, lx, ly1, ly2, r, g, b, a)

    if not sActif then
        if not sEfface then
            render_ClearStencil()
            sEfface = true
        end
        render_SetStencilEnable(true)
        render_SetStencilFailOperation(STENCILOPERATION_KEEP)
        render_SetStencilZFailOperation(STENCILOPERATION_KEEP)
        render_SetStencilPassOperation(STENCILOPERATION_REPLACE)
        render_SetStencilWriteMask(1)
        render_SetStencilReferenceValue(1)
        render_SetStencilTestMask(1)
        sActif = true
    end

    render_SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
    surface_SetDrawColor(0, 0, 0, 1)
    surface_DrawRect(m1x, my, mw, mh)
    surface_DrawRect(m2x, my, mw, mh)

    render_SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    surface_SetDrawColor(r, g, b, a)
    surface_DrawLine(lx, ly1, lx, ly2)

end

local function compassStencilOff()

    if sActif then
        render_SetStencilEnable(false)
        sActif = false
    end

end

local compassTable = {
    [0] = "N",
    [45] = "NE",
    [90] = "E",
    [135] = "SE",
    [180] = "S",
    [225] = "SW",
    [270] = "W",
    [315] = "NW",
    [360] = "N"
}
local matboussole = Material("mcompass/v.png", "smooth")
hook.Add("HUDPaint", "Mojito.Compass.HUDPaint", function()

    local ply = LocalPlayer()

    local ang = ply:GetAngles()
    local angy = ang.y
    local compassX, compassY = ScrW() * Mojito.Compass.X, ScrH() * Mojito.Compass.Y
    local width, height = ScrW() * Mojito.Compass.Width, ScrH() * Mojito.Compass.Height
    local cl_spacing = Mojito.Compass.Spacing
    local ratio = Mojito.Compass.Ratio
    local color = Mojito.Compass.Color
    local cr, cg, cb = color.r, color.g, color.b
    local offset = 0

    local spacing = (width * cl_spacing) / 360
    local numOfLines = width / spacing
    local fadeDistMultiplier = 1
    local fadeDistance = (width / 2) / fadeDistMultiplier

    local fontNumbers = "Mojito.Compass.Fonts.Numbers" .. ratio

    surface_SetFont(fontNumbers)
    local compassBearingTextW = surface_GetTextSize(math_Round(360 - ((angy - offset) % 360)))

    -- Masques identiques pour tous les traits de l'image (seule la hauteur change).
    local maskX1 = compassX - width / 2 - fadeDistance
    local maskX2 = compassX + (compassBearingTextW / 1.5)
    local maskW = width / 2 + fadeDistance - (compassBearingTextW / 1.5)
    local halfW = width / 2
    local left = compassX - halfW
    local yLong, yShort = compassY + height * 0.5, compassY + height * 0.25
    local yText = compassY + height * 0.55
    local h2 = height * 2

    sEfface, sActif = false, false

    local start = math_Round(-angy) % 360
    local stop = start + numOfLines
    for i = start, stop do

        local x = (left + (((i + angy) % 360) * spacing))
        local value = math_abs(x - compassX)
        local calc = 1 - ((value + (value - fadeDistance)) / halfW)
        local calculation = 255 * math_Clamp(calc, 0.001, 1)

        local i_offset = -(math_Round(i - offset - (numOfLines / 2))) % 360
        if (i_offset % 30 == 0 and i_offset >= 0) then

            local a = i_offset
            local text = compassTable[360 - (a % 360)] && compassTable[360 - (a % 360)] || 360 - (a % 360)
            local font = type(text) == "string" && "Mojito.Compass.Fonts.Letters" || fontNumbers
            surface_SetFont(font)
            local w = surface_GetTextSize(text)

            surface_SetTextColor(cr, cg, cb, calculation)

            compassDrawLine(maskX1, maskX2, compassY, maskW, h2, x, compassY, yLong, cr, cg, cb, calculation)
            compassStencilOff()
            surface_SetTextPos(x - w / 2, yText)
            surface_DrawText(text)

            compassDrawLine(maskX1, maskX2, compassY, maskW, h2, x, compassY, yLong, cr, cg, cb, calculation)

        end

        if (i_offset % 5 == 0) then

            -- Dernier trait court de l'image (un seul parmi les 5 derniers i) :
            -- pochoir coupe puis efface juste avant, comme l'original le
            -- faisait pour chaque trait. L'image reste la meme ; le pochoir
            -- laisse en fin de hook redevient celui d'avant (masques du dernier
            -- trait seulement).
            if i > stop - 5 then
                compassStencilOff()
                render_ClearStencil()
            end
            compassDrawLine(maskX1, maskX2, compassY, maskW, height, x, compassY, yShort, cr, cg, cb, calculation)

        end

    end

    compassStencilOff()

    local triangleSize = 8

    surface_SetDrawColor(255, 255, 255, 205)
    surface.SetMaterial(matboussole)
    surface.DrawTexturedRect(compassX - 25, compassY - 30, 52, 40   )

    local text = math_Round(-angy - offset) % 360
    surface_SetFont(fontNumbers)
    local w, h = surface_GetTextSize(text)
    surface_SetTextColor(255, 255, 255, 255)
    surface_SetTextPos(compassX - w/2, compassY - h - (triangleSize * 2))
    surface_DrawText(text)

end)

