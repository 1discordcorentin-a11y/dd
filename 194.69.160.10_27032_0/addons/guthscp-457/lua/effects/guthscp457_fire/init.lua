-- oink.industries
-- lua source: addons/guthscp-457/lua/effects/guthscp457_fire/init.lua
local profiles = {
    [1] = {count = 6, spread = 26, size = 10, lifetime = 0.45},
    [2] = {count = 14, spread = 85, size = 16, lifetime = 0.6},
    [3] = {count = 36, spread = 210, size = 22, lifetime = 0.9},
}

-- Emet les flammes d'une trainee, d'un lancement ou d'une explosion (EffectData -> nil).
function EFFECT:Init(data)
    local origin = data:GetOrigin()
    local profile = profiles[math.Round(data:GetScale())]
    if not profile then return end
    local emitter = ParticleEmitter(origin)
    if not emitter then return end

    for index = 1, profile.count do
        local particle = emitter:Add("effects/flame", origin + VectorRand() * 5)
        if not particle then break end
        local direction = VectorRand():GetNormalized()
        particle:SetVelocity(direction * math.Rand(profile.spread * 0.3, profile.spread))
        particle:SetGravity(Vector(0, 0, 70))
        particle:SetAirResistance(95)
        particle:SetDieTime(profile.lifetime * math.Rand(0.55, 1))
        particle:SetStartAlpha(225)
        particle:SetEndAlpha(0)
        particle:SetStartSize(math.Rand(profile.size * 0.55, profile.size))
        particle:SetEndSize(profile.size * 0.25)
        particle:SetRoll(math.Rand(0, 2 * math.pi))
        particle:SetRollDelta(math.Rand(-2, 2))
        particle:SetColor(255, index % 3 == 0 and 140 or 205, 95)
    end

    emitter:Finish()
end

-- Les particules vivent dans l'emetteur apres la creation (aucun parametre -> boolean).
function EFFECT:Think()
    return false
end

-- Les particules gerent leur propre rendu (aucun retour).
function EFFECT:Render()
end

