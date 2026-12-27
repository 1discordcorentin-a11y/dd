-- oink.industries
-- lua source: addons/floridarp_jour_nuit/lua/floridarp_jour_nuit/sh_clock.lua
-- Calculs purs : calendrier de France metropolitaine et position solaire.
-- Reference geographique configurable : Paris, sans utiliser le fuseau de l'hote.
local Clock = {}

local rad = math.pi / 180
local function clamp(v, lo, hi)
    return math.max(lo, math.min(hi, v))
end
local function lastSunday(t)
    return 31 - ((t.wday - 1 + 31 - t.day) % 7)
end

function Clock.FrenchOffset(utc)
    -- Union europeenne : derniers dimanches de mars et octobre a 01:00 UTC.
    if utc.month < 3 or utc.month > 10 then return 1 end
    if utc.month > 3 and utc.month < 10 then return 2 end
    local day = lastSunday(utc)
    local afterSwitch = utc.day > day or (utc.day == day and utc.hour >= 1)
    if utc.month == 3 then return afterSwitch and 2 or 1 end
    return afterSwitch and 1 or 2
end

function Clock.FrenchTime(epoch)
    local utc = os.date("!*t", epoch)
    local offset = Clock.FrenchOffset(utc)
    return os.date("!*t", epoch + offset * 3600), offset
end

-- Approximation astronomique annuelle : declinaison solaire et equation du temps.
function Clock.Sun(epoch, latitude, longitude)
    local t = os.date("!*t", epoch)
    local leap = t.year % 4 == 0 and (t.year % 100 ~= 0 or t.year % 400 == 0)
    local hours = t.hour + t.min / 60 + t.sec / 3600
    local g = 2 * math.pi / (leap and 366 or 365) * (t.yday - 1 + (hours - 12) / 24)
    local eot = 229.18 * (0.000075 + 0.001868 * math.cos(g) - 0.032077 * math.sin(g)
        - 0.014615 * math.cos(2 * g) - 0.040849 * math.sin(2 * g))
    local dec = 0.006918 - 0.399912 * math.cos(g) + 0.070257 * math.sin(g)
        - 0.006758 * math.cos(2 * g) + 0.000907 * math.sin(2 * g)
        - 0.002697 * math.cos(3 * g) + 0.00148 * math.sin(3 * g)
    local ha = (((hours * 60 + eot + 4 * longitude) % 1440) / 4 - 180) * rad
    local lat = latitude * rad
    local e = -math.cos(dec) * math.sin(ha)
    local n = math.cos(lat) * math.sin(dec) - math.sin(lat) * math.cos(dec) * math.cos(ha)
    local z = math.sin(lat) * math.sin(dec) + math.cos(lat) * math.cos(dec) * math.cos(ha)
    return math.asin(clamp(z, -1, 1)) / rad, e, n, z
end

function Clock.Smooth(a, b, x)
    local t = clamp((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)
end
function Clock.Phase(altitude, east)
    if altitude < -6 then return 0 end
    if altitude > 1 then return 2 end
    return east >= 0 and 1 or 3
end
return Clock

