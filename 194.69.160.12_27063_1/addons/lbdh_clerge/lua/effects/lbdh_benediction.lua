-- oink.industries
-- lua source: addons/lbdh_clerge/lua/effects/lbdh_benediction.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · effet de bénédiction
    Poussière dorée qui monte, halo, et une croix de lumière qui apparaît puis
    s'efface. Remplace l'explosion de boule combine (cball_explode) et le son
    d'explosion électrique de l'ancienne version.
-----------------------------------------------------------------------------]]

local lueur = Material("sprites/light_glow02_add")

function EFFECT:Init(data)
    self.Pos    = data:GetOrigin()
    self.Taille = math.Clamp(data:GetScale(), 0.5, 4)
    self.Debut  = CurTime()
    self.Duree  = 1.8

    local r = 70 * self.Taille
    self:SetRenderBoundsWS(self.Pos - Vector(r, r, r), self.Pos + Vector(r, r, r * 1.5))

    local em = ParticleEmitter(self.Pos)
    if not em then return end

    for _ = 1, math.floor(22 * self.Taille) do
        local p = em:Add("particle/particle_glow_04_additive", self.Pos + VectorRand() * 16 * self.Taille)
        if p then
            p:SetVelocity(Vector(math.Rand(-7, 7), math.Rand(-7, 7), math.Rand(16, 42)))
            p:SetDieTime(math.Rand(0.9, 1.9))
            p:SetStartAlpha(210)
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(1.2, 2.6))
            p:SetEndSize(0)
            p:SetColor(255, math.random(190, 225), math.random(90, 140))
            p:SetGravity(Vector(0, 0, -5))
            p:SetAirResistance(25)
            p:SetRoll(math.Rand(0, 360))
        end
    end

    em:Finish()
end

function EFFECT:Think()
    return CurTime() - self.Debut < self.Duree
end

function EFFECT:Render()
    local f = (CurTime() - self.Debut) / self.Duree
    local a = math.sin(math.Clamp(f, 0, 1) * math.pi)
    local s = self.Taille

    render.SetMaterial(lueur)
    render.DrawSprite(self.Pos, 60 * s, 60 * s, Color(255, 205, 120, 80 * a))

    -- Croix de lumière : un montant et une traverse, face à la caméra.
    local c = Color(255, 222, 155, 120 * a)
    render.DrawSprite(self.Pos + Vector(0, 0, 4 * s), 5 * s, 46 * s, c)
    render.DrawSprite(self.Pos + Vector(0, 0, 12 * s), 30 * s, 5 * s, c)
end

