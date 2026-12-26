-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/cl_scale.lua
--[[ LimuleLib v2 — UI : échelle & helpers de base.
     Tout est dessiné en référence 1440p (2560x1440) puis mis à l'échelle de la
     résolution du joueur. À charger avant le reste de la toolkit. ]]

LimuleLib = LimuleLib or {}
LimuleLib.UI = LimuleLib.UI or {}

function LimuleLib.UI.ScaleH(val)
    return val * (ScrH() / 1440)
end

function LimuleLib.UI.ScaleW(val)
    return val * (ScrW() / 2560)
end

-- Variantes en référence 1080p (1920x1080) — pour des UI dessinées à cette échelle
-- (mêmes nombres que sur un design 1080p). ScaleW/ScaleH restent la référence 1440p.
function LimuleLib.UI.ScaleH1080(val)
    return val * (ScrH() / 1080)
end

function LimuleLib.UI.ScaleW1080(val)
    return val * (ScrW() / 1920)
end

-- Alias de rétrocompatibilité (ancien nommage) — préférer ScaleW/ScaleH.
LimuleLib.UI.h1080ptoany = LimuleLib.UI.ScaleH
LimuleLib.UI.w1080ptoany = LimuleLib.UI.ScaleW

-- Interpolation indépendante du framerate.
function LimuleLib.UI.Lerp(current, target, speed)
    return Lerp(FrameTime() * (speed or 10), current, target)
end

function LimuleLib.UI.LerpColor(current, target, speed)
    speed = speed or 10
    return Color(
        Lerp(FrameTime() * speed, current.r, target.r),
        Lerp(FrameTime() * speed, current.g, target.g),
        Lerp(FrameTime() * speed, current.b, target.b),
        Lerp(FrameTime() * speed, current.a, target.a)
    )
end

-- Valeur d'hover animée (0→1), stockée sur le panel. À appeler dans Paint.
function LimuleLib.UI.GetHoverAnimation(panel)
    panel.HoverVal = panel.HoverVal or 0
    panel.HoverVal = math.Approach(panel.HoverVal, panel:IsHovered() and 1 or 0, FrameTime() * 10)
    return panel.HoverVal
end

-- Majuscules en gérant les accents UTF-8 (string.upper seul rate é/è/à...).
local accentMap = {
    ["\195\160"] = "\195\128", ["\195\162"] = "\195\130", ["\195\164"] = "\195\132",
    ["\195\167"] = "\195\135", ["\195\168"] = "\195\136", ["\195\169"] = "\195\137",
    ["\195\170"] = "\195\138", ["\195\171"] = "\195\139", ["\195\174"] = "\195\142",
    ["\195\175"] = "\195\143", ["\195\180"] = "\195\148", ["\195\182"] = "\195\150",
    ["\195\185"] = "\195\153", ["\195\187"] = "\195\155", ["\195\188"] = "\195\156",
}

local function upperRaw(str)
    local s = string.upper(str)
    for from, to in pairs(accentMap) do s = s:gsub(from, to) end
    return s
end

-- LBDH perf : le HUD repasse les mêmes chaînes à chaque image (pseudo, arme,
-- mode de tir, statut, touches) : 1 upper + 15 gsub par appel. Résultat
-- identique, calculé une fois par chaîne ; cache vidé dès qu'il atteint 2048
-- entrées.
local upperCache, upperCount = {}, 0

function LimuleLib.UI.Upper(str)
    if not str then return "" end
    if not isstring(str) then return upperRaw(str) end

    local s = upperCache[str]
    if s == nil then
        if upperCount >= 2048 then upperCache, upperCount = {}, 0 end
        s = upperRaw(str)
        upperCache[str] = s
        upperCount = upperCount + 1
    end
    return s
end

