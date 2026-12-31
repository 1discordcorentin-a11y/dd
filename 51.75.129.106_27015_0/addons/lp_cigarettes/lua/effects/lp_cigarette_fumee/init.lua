-- oink.industries
-- lua source: addons/lp_cigarettes/lua/effects/lp_cigarette_fumee/init.lua
--[[-------------------------------------------------------------------------
    lp_cigarettes : bouffée de fumée soufflée (vue par tous les joueurs proches)
    Entité = le fumeur ; Normal = direction du regard. 3 particules, durée 4 à 6 s.
---------------------------------------------------------------------------]]
function EFFECT:Init(data)
    local ply = data:GetEntity()
    if not IsValid(ply) then return end
    local pos = data:GetOrigin()
    local att = ply.LookupAttachment and ply:LookupAttachment("mouth")
    if att and att > 0 then
        local a = ply:GetAttachment(att)
        if a then pos = a.Pos end
    end
    local dir = data:GetNormal()
    local em = ParticleEmitter(pos, false)
    if not em then return end
    for _ = 1, 3 do
        local p = em:Add("particle/smokesprites_000" .. math.random(1, 9), pos + dir * 4)
        if p then
            p:SetVelocity(dir * 60 + VectorRand() * 6)
            p:SetAirResistance(300)
            p:SetGravity(Vector(0, 0, math.Rand(20, 60)))
            p:SetDieTime(math.Rand(4, 6))
            p:SetStartAlpha(math.Rand(110, 140))
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(3, 5))
            p:SetEndSize(math.Rand(22, 38))
            p:SetRoll(math.Rand(-25, 25))
            p:SetRollDelta(math.Rand(-0.1, 0.1))
            p:SetColor(170, 170, 170)
        end
    end
    em:Finish()
end

function EFFECT:Think() return false end
function EFFECT:Render() end

