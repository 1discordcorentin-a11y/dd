-- oink.industries
-- lua source: addons/lbdh_clerge/lua/effects/lbdh_encens.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · fumée d'encens
    Volutes blanches, lentes, éclairées par la scène (SetLighting) : elles
    restent discrètes dans une nef sombre. Magnitude = nombre de volutes.
-----------------------------------------------------------------------------]]

function EFFECT:Init(data)
    local pos = data:GetOrigin()
    local n = math.Clamp(math.floor(data:GetMagnitude()), 1, 20)

    local em = ParticleEmitter(pos)
    if not em then return end

    for _ = 1, n do
        local p = em:Add("particle/smokesprites_000" .. math.random(1, 9), pos + VectorRand() * 1.5)
        if p then
            p:SetVelocity(VectorRand() * 5 + Vector(0, 0, math.Rand(9, 20)))
            p:SetDieTime(math.Rand(3, 5.5))
            p:SetStartAlpha(math.Rand(35, 60))
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(1.5, 3.5))
            p:SetEndSize(math.Rand(14, 26))
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-0.4, 0.4))
            local g = math.random(210, 238)
            p:SetColor(g, g, g - 10)
            p:SetAirResistance(45)
            p:SetGravity(Vector(0, 0, 5))
            p:SetLighting(true)
        end
    end

    em:Finish()
end

function EFFECT:Think() return false end
function EFFECT:Render() end

