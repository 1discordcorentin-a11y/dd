-- oink.industries
-- lua source: addons/limule_deathscreen/lua/limdeath/client/cl_audio.lua
-- limule_deathscreen — couche son. Tout se regle dans Config.Sounds.

LimDeath = LimDeath or {}

local TIMER_START = "LimDeath_AmbientStart"
local TIMER_LOOP  = "LimDeath_AmbientLoop"

local ambient

local function path(key)
    local p = (LimDeath.Config.Sounds or {})[key]
    if not p or p == "" then return nil end
    return p
end

function LimDeath.PlaySound(key)
    local p = path(key)
    if p then surface.PlaySound(p) end
end

-- Sert a enchainer les etapes sans delai en dur.
function LimDeath.SoundLength(key)
    local p = path(key)
    if not p then return 0 end
    return SoundDuration(p) or 0
end

local function playAmbient()
    local p = path("Ambient")
    if not p then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if ambient then ambient:Stop() end
    ambient = CreateSound(ply, p)
    if ambient then ambient:PlayEx(0.75, 100) end
end

-- On relance a chaque fin : un wav ne boucle que s'il a des points de boucle.
function LimDeath.StartAmbient(delay)
    LimDeath.StopAmbient()
    if not path("Ambient") then return end

    local function begin()
        playAmbient()

        local len = LimDeath.SoundLength("Ambient")
        if len > 0.1 then timer.Create(TIMER_LOOP, len, 0, playAmbient) end
    end

    if delay and delay > 0.05 then
        timer.Create(TIMER_START, delay, 1, begin)
    else
        begin()
    end
end

function LimDeath.StopAmbient()
    timer.Remove(TIMER_START)
    timer.Remove(TIMER_LOOP)

    if not ambient then return end
    ambient:Stop()
    ambient = nil
end

