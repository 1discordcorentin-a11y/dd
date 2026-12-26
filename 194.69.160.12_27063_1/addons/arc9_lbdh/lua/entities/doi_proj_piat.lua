-- oink.industries
-- lua source: addons/arc9_lbdh/lua/entities/doi_proj_piat.lua
AddCSLuaFile()

ENT.Type 				= "anim"
ENT.Base 				= "arc9_proj_base"
ENT.PrintName 			= "PIAT Rocket"

ENT.Spawnable 			= false
ENT.CollisionGroup = COLLISION_GROUP_PROJECTILE

ENT.Model = "models/weapons/arc9_doi/w_panzerfaust_projectile.mdl"
ENT.Ticks = 0
ENT.FuseTime = 0.75
ENT.Defused = false
ENT.SphereSize = 1
ENT.PhysMat = "grenade"

ENT.SmokeTrail = true
ENT.SmokeTrailMat = "effects/fas_smoke_beam"
ENT.SmokeTrailSize = 6
ENT.SmokeTrailTime = 1

ENT.LifeTime = 20

ENT.ImpactDamage = nil
ENT.ExplodeOnImpact = true

function ENT:PhysicsCollide(colData, physobj)
    if !self:IsValid() then return end

    self.LastHitNormal = colData.HitNormal

    if self.ExplodeOnImpact then
        if CurTime() - self.SpawnTime < self.FuseTime then
            if IsValid(colData.HitEntity) then
                local v = colData.OurOldVelocity:Length() ^ 0.5
                local dmg = DamageInfo()
                dmg:SetAttacker(IsValid(self:GetOwner()) and self:GetOwner() or self)
                dmg:SetInflictor(self)
                dmg:SetDamageType(DMG_CRUSH)
                dmg:SetDamage(v)
                dmg:SetDamagePosition(colData.HitPos)
                dmg:SetDamageForce(colData.OurOldVelocity)
                colData.HitEntity:TakeDamageInfo(dmg)
                self:EmitSound("weapons/rpg/shotdown.wav", 80, math.random(90, 110))
            end
            self:Defuse()
            return
        end

        timer.Simple(0, function()  -- to prevent "Changing collision rules within a callback is likely to cause crashes!" errors
            if !self:IsValid() then return end
            self:EmitSound("")

            self:GetPhysicsObject():EnableMotion(false)

            if self:IsValid() then
                self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
            end
        end)

        local effectdata = EffectData()
            effectdata:SetOrigin( self:GetPos() )

        -- simulate AP damage on vehicles, mainly simfphys
        local tgt = colData.HitEntity
        while IsValid(tgt) do
            if tgt.GetParent and IsValid(tgt:GetParent()) then
                tgt = tgt:GetParent()
            elseif tgt.GetBaseEnt and IsValid(tgt:GetBaseEnt()) then
                tgt = tgt:GetBaseEnt()
            else
                break
            end
        end
    end

    if self.ExplodeOnImpact then
        self.HitPos = colData.HitPos
        self.HitVelocity = colData.OurOldVelocity
        self:Detonate(colData)
    end
end

local bloodmat = {
    [MAT_BLOODYFLESH] = true,
    [MAT_FLESH] = true,
    [MAT_ANTLION] = true
}

function ENT:Detonate(impact)
    if not self:IsValid() then return end
    if self.Defused then return end
    if self:WaterLevel() > 0 then
        local tr = util.TraceLine({
            start = self:GetPos(),
            endpos = self:GetPos() + Vector(0, 0, 1) * 1024,
            filter = self,
        })
        local tr2 = util.TraceLine({
            start = tr.HitPos,
            endpos = self:GetPos(),
            filter = self,
            mask = MASK_WATER
        })
        ParticleEffect("explosion_water", tr2.HitPos + Vector(0, 0, 8), Angle(0, 0, 0), nil)

        // Overpressure radius
        util.BlastDamage(self, IsValid(self:GetOwner()) and self:GetOwner() or self, self:GetPos(), 250, 200)

        self:EmitSound("weapons/arc9_doi/piat/water/piat_water_detonate_0" .. math.random(1, 3) .. ".wav", 100)
        self:EmitSound("weapons/arc9_doi/piat/water/piat_water_detonate_dist_0" .. math.random(1, 3) .. ".wav", 130)
    else
        if impact.TheirSurfaceProps == 126 then
            ParticleEffect("explosion_m79_body", self:GetPos(), (-self.LastHitNormal):Angle(), nil)
        else
            local pos = self:GetPos()
            local ang = (-self.LastHitNormal):Angle()
            ParticleEffect("claymore_dustwave", pos, ang, nil)
            ParticleEffect("claymore_fastsmoke", pos, ang, nil)
            ParticleEffect("claymore_shockwave", pos, ang, nil)
            ParticleEffect("claymore_smoke", pos, ang, nil)
            ParticleEffect("claymore_smoke_b", pos, ang, nil)
            ParticleEffect("explosion_he_m79", pos, ang, nil)
            ParticleEffect("explosion_mortarb", pos, ang, nil)
        end

        // Overpressure radius
        util.BlastDamage(self, IsValid(self:GetOwner()) and self:GetOwner() or self, self:GetPos(), 128, 500)
        // Shrapnel radius
        util.BlastDamage(self, IsValid(self:GetOwner()) and self:GetOwner() or self, self:GetPos(), 1024, 105)

        self:EmitSound("weapons/arc9_doi/piat/piat_detonate_0" .. math.random(1, 3) .. ".wav", 125)
        self:EmitSound("weapons/arc9_doi/piat/piat_detonate_dist_0" .. math.random(1, 3) .. ".wav", 150)
        self:EmitSound("weapons/arc9_doi/piat/piat_detonate_far_dist_0" .. math.random(1, 3) .. ".wav", 175)
    end

    if SERVER then
        local dir = self.HitVelocity or self:GetVelocity()

        self:FireBullets({
            Attacker = IsValid(self:GetOwner()) and self:GetOwner() or self,
            Damage = 0,
            Tracer = 0,
            Distance = 256,
            Dir = dir,
            Src = self:GetPos(),
            Callback = function(att, tr, dmg)
                if self.Scorch then
                    util.Decal("Scorch", tr.StartPos, tr.HitPos - (tr.HitNormal * 16), self)
                end
            end
        })
    end
    self.Defused = true

    SafeRemoveEntityDelayed(self, self.SmokeTrailTime)
    self:SetRenderMode(RENDERMODE_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
end
