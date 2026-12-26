-- oink.industries
-- lua source: addons/lbdh_biere_cigarettes/lua/effects/lbdh_fumee_bouffee/init.lua
-- Bouffée recrachée devant la bouche (repris de dmod_lungsmoke).

function EFFECT:Init(data)
    local wep = data:GetEntity()
    if not IsValid(wep) then return end
    local pos = self:GetTracerShootPos(data:GetOrigin(), wep, data:GetAttachment())
    local dir = data:GetNormal()

    local em = ParticleEmitter(pos)
    if not em then return end
    for _ = 1, 3 do
        local p = em:Add("particle/smokesprites_000" .. math.random(1, 9), pos + dir * 8)
        if p then
            p:SetVelocity(dir * 100 + VectorRand() * 9)
            p:SetAirResistance(400)
            p:SetGravity(Vector(0, 0, math.Rand(25, 100)))
            p:SetDieTime(math.Rand(4, 6))
            p:SetStartAlpha(math.Rand(150, 180))
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(4, 6))
            p:SetEndSize(math.Rand(25, 45))
            p:SetRoll(math.Rand(-25, 25))
            p:SetRollDelta(math.Rand(-0.1, 0.1))
            p:SetColor(100, 100, 100)
        end
    end
    em:Finish()
end

function EFFECT:Think()
    return false
end

function EFFECT:Render()
end

