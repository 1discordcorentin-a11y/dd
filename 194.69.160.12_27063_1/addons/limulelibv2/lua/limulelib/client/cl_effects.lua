-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/cl_effects.lua
--[[ LimuleLib v2 — effets visuels génériques. CLIENT.
     Porté de la v1 (fonction autonome, aucune dépendance interne).
     LimuleLib.Effects.DrawDamageParticles(ent, pos, pct) : fumée + feu quand une
     entité est endommagée (pct = ratio de vie 0..1 ; rien au-dessus de 0.5). ]]

if not CLIENT then return end
LimuleLib = LimuleLib or {}
LimuleLib.Effects = LimuleLib.Effects or {}

function LimuleLib.Effects.DrawDamageParticles(ent, pos, pct)
    if pct >= 0.5 then return end

    ent.NextFxTimer = ent.NextFxTimer or 0
    if ent.NextFxTimer < CurTime() then

        local rate = pct < 0.1 and 0.05 or 0.1
        ent.NextFxTimer = CurTime() + rate

        if not ent.Emitter then
            ent.Emitter = ParticleEmitter(pos, false)
        end

        local emitter = ent.Emitter
        if IsValid(emitter) then

            local mat = "particle/smokesprites_000" .. math.random(1, 9)
            if math.random(1, 16) > 9 then
                mat = "particle/smokesprites_00" .. math.random(10, 16)
            end

            local smoke = emitter:Add(mat, pos + VectorRand() * 5)
            if smoke then
                smoke:SetVelocity(VectorRand() * 10 + Vector(0, 0, 50))
                smoke:SetDieTime(math.Rand(1, 2))
                smoke:SetStartAlpha(math.Rand(80, 120))
                smoke:SetEndAlpha(0)
                smoke:SetStartSize(math.Rand(10, 20))
                smoke:SetEndSize(math.Rand(50, 70))
                smoke:SetRoll(math.Rand(-1, 1) * 100)
                smoke:SetColor(40, 40, 40)
                smoke:SetAirResistance(100)
                smoke:SetGravity(Vector(0, 0, 100))
                smoke:SetCollide(false)
            end

            if pct < 0.1 then

                local fire = emitter:Add("particles/fire1", pos + VectorRand() * 5)
                if fire then
                    fire:SetVelocity(Vector(0, 0, 70))
                    fire:SetDieTime(math.Rand(0.3, 0.6))
                    fire:SetStartAlpha(255)
                    fire:SetEndAlpha(0)
                    fire:SetStartSize(math.Rand(15, 25))
                    fire:SetEndSize(math.Rand(0, 10))
                    fire:SetRoll(math.Rand(-1, 1) * 180)
                    fire:SetColor(255, 255, 255)
                    fire:SetGravity(Vector(0, 0, 70))
                    fire:SetCollide(false)
                end

                if math.random(1, 3) == 1 then
                    local flamelet = emitter:Add("particles/flamelet" .. math.random(1, 5), pos + VectorRand() * 5)
                    if flamelet then
                        flamelet:SetVelocity(Vector(0, 0, 40))
                        flamelet:SetDieTime(math.Rand(0.2, 0.4))
                        flamelet:SetStartAlpha(255)
                        flamelet:SetEndAlpha(0)
                        flamelet:SetStartSize(math.Rand(10, 15))
                        flamelet:SetEndSize(math.Rand(0, 5))
                        flamelet:SetRoll(math.Rand(-1, 1) * 180)
                        flamelet:SetColor(255, 255, 255)
                        flamelet:SetGravity(Vector(0, 0, 40))
                        flamelet:SetCollide(false)
                    end
                end
            end
        end
    end
end

