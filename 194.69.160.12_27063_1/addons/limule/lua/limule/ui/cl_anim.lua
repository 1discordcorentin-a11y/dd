-- oink.industries
-- lua source: addons/limule/lua/limule/ui/cl_anim.lua
--[[ Animations : deux outils, rangés dans le panneau lui-même (pas de table globale à nettoyer).
       UI.Anim(pnl, "hover", pnl:IsHovered() and 1 or 0)      -- valeur qui glisse vers sa cible (survol, état)
       UI.Play(pnl, "open", 0.2, delay) ; UI.Progress(pnl, "open") -- 0 -> 1 en 0.2 s, avec courbe
     Vitesse de UI.Anim : 14 = réactif (~0,2 s), 8 = plus doux. Réglée sur UI.Motion. ]]--

Limule.UI = Limule.UI or {}
local UI = Limule.UI

local exp, abs, min, max = math.exp, math.abs, math.min, math.max

UI.Ease = {
    linear = function(t) return t end,
    out = function(t) t = 1 - t return 1 - t * t * t end,              -- cubique, pour ce qui arrive
    inOut = function(t) if t < 0.5 then return 4 * t * t * t end t = -2 * t + 2 return 1 - t * t * t / 2 end,
    back = function(t) local c = 1.4 t = t - 1 return 1 + (c + 1) * t * t * t + c * t * t end, -- léger dépassement
}

local function store(pnl)
    local a = pnl._anim
    if not a then a = {} pnl._anim = a end
    return a
end

-- Valeur qui rejoint target en douceur (lissage exponentiel, indépendant du nombre d'images par seconde).
function UI.Anim(pnl, key, target, speed)
    local a = store(pnl)
    local v = a[key]
    if v == nil then
        a[key] = target
        return target
    end
    if v == target then return v end
    v = v + (target - v) * (1 - exp(-(speed or 14) * RealFrameTime()))
    if abs(target - v) < 0.002 then v = target end
    a[key] = v
    return v
end

-- Force la valeur (pas d'animation cette fois).
function UI.AnimSet(pnl, key, value)
    store(pnl)[key] = value
end

-- Lance une animation minutée ; delay en secondes.
function UI.Play(pnl, key, duration, delay)
    local a = store(pnl)
    a["t:" .. key] = RealTime() + (delay or 0)
    a["d:" .. key] = duration or UI.Motion.base
end

-- Avancement 0 -> 1 d'une animation lancée par UI.Play (1 si jamais lancée), passé par la courbe.
function UI.Progress(pnl, key, ease)
    local a = store(pnl)
    local start = a["t:" .. key]
    if not start then return 1 end
    local t = min(max((RealTime() - start) / a["d:" .. key], 0), 1)
    return (ease or UI.Ease.out)(t)
end

function UI.Playing(pnl, key)
    local a = store(pnl)
    local start = a["t:" .. key]
    return start ~= nil and RealTime() < start + a["d:" .. key]
end

