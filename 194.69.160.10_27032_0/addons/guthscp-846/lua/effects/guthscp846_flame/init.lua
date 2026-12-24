-- oink.industries
-- lua source: addons/guthscp-846/lua/effects/guthscp846_flame/init.lua
-- Jet bref de particules locales : aucun Think permanent, maximum 12 particules par evenement.
function EFFECT:Init(data)
    local origin, direction = data:GetOrigin(), data:GetNormal()
    local reach = math.Clamp(data:GetScale(), 20, 500)
    local emitter = ParticleEmitter(origin)
    if not emitter then return end
    for index = 1, 12 do
        local particle = emitter:Add("sprites/light_glow02_add", origin + direction * index * reach / 18)
        if particle then
            particle:SetVelocity(direction * reach * 1.3 + VectorRand() * 20)
            particle:SetDieTime(math.Rand(0.12, 0.25))
            particle:SetStartAlpha(180)
            particle:SetEndAlpha(0)
            particle:SetStartSize(math.Rand(3, 7))
            particle:SetEndSize(1)
            particle:SetColor(220, 105 + index * 4, 35)
            particle:SetRoll(math.Rand(-180, 180))
            particle:SetLighting(false)
            particle:SetCollide(false)
        end
    end
    emitter:Finish()
end

-- Les particules suivent leur duree propre (aucun parametre -> boolean).
function EFFECT:Think() return false end

-- Aucun rendu supplementaire a maintenir (aucun retour).
function EFFECT:Render() end

