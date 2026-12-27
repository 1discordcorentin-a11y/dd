-- oink.industries
-- lua source: addons/marnal_miradors/lua/entities/marnal_milan_missile.lua
-- Missile filoguidé des miradors : projectile, traînée et alerte de LVS, guidage sur le char visé.
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
AddCSLuaFile()

ENT.Base = "lvs_missile"
ENT.Type = "anim"
ENT.PrintName = "MILAN"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DoNotDuplicate = true
ENT.ExplosionEffect = "lvs_explosion_small"
ENT.MDL = "models/marnal/vehicules/mrp/bdc21dbd83826e58b1d69f89.mdl"

if CLIENT then return end

local LAUNCH, BOOST, LIFE, TURN = 2400, .6, 8, 90
local HULL = Vector(2, 2, 2)

function ENT:Initialize()
	self:SetModel(MarnalPackChemins.Model(self.MDL))
	self:SetModelScale(.64)
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_NONE)
	self:SetRenderMode(RENDERMODE_TRANSALPHA)
end

-- Vol calculé et tracé à chaque tick, sans moteur physique : la rambarde du mirador et les volumes invisibles
-- n'arrêtent plus le missile.
function ENT:Enable()
	if self.IsEnabled then return end
	self.IsEnabled = true
	self.SpawnTime = CurTime()
	self.LastMove = CurTime()
	self.Dir = (self:GetForward() + Vector(0, 0, .02)):GetNormalized()
	self:SetActive(true)
	timer.Simple(0, function() if IsValid(self) then self:NotifyTarget() end end)
	self:NextThink(CurTime())
end

-- Ni perte de cible en virage, ni leurre : le tireur garde le char dans son viseur.
function ENT:GetTarget() return self:GetNWTarget() end

function ENT:Think()
	self:NextThink(CurTime())
	if not self.IsEnabled or self.IsDetonated then return true end
	local now = CurTime()
	local dt, age = now - self.LastMove, now - self.SpawnTime
	self.LastMove = now
	if dt <= 0 then return true end
	if age > LIFE then self:Detonate() return true end
	-- Cible sortie de la zone : le missile s'autodétruit sans dégâts.
	local prey = self:GetNWTarget()
	if IsValid(prey) and self.post and not MarnalMiradors.inside(self.post.side, prey:GetPos()) then
		self.post = nil
		self:Detonate()
		return true
	end
	local speed = Lerp(math.Clamp(age / BOOST, 0, 1), LAUNCH, MarnalMiradors.missileSpeed)
	local pos, v = self:GetPos(), self:GetNWTarget()
	if IsValid(v) then
		local pt = v:LocalToWorld(self.Aim or v:OBBCenter())
		pt = pt + v:GetVelocity() * (pt:Distance(pos) / speed)
		local want = pt - pos
		-- Louvoiement du guidage par fil, amorti à l'approche.
		local sway = math.min(want:Length() / 400000, .008)
		want:Normalize()
		want = want + self:GetRight() * math.sin(age * 9) * sway + self:GetUp() * math.cos(age * 7) * sway
		want:Normalize()
		local angle = math.deg(math.acos(math.Clamp(self.Dir:Dot(want), -1, 1)))
		self.Dir = angle > .01 and LerpVector(math.min(1, TURN * dt / angle), self.Dir, want):GetNormalized() or want
	end
	local goal = pos + self.Dir * speed * dt
	local tr = util.TraceHull({start = pos, endpos = goal, mins = -HULL, maxs = HULL, mask = MASK_SHOT, filter = self})
	local stop = tr.Hit and tr.HitPos or goal
	-- Le centre de certains chars (T-90M) tombe hors de leur volume de collision : passer dessus vaut un coup au but.
	if IsValid(v) and not MarnalMiradors.part(tr.Entity, v) then
		local center = v:LocalToWorld(self.Aim or v:OBBCenter())
		local dist, near = util.DistanceToLine(pos, stop, center)
		if dist < 50 then
			self:SetPos(near)
			self:SetAngles(self.Dir:Angle())
			self:Detonate(v)
			return true
		end
	end
	self:SetPos(stop)
	self:SetAngles(self.Dir:Angle())
	if tr.Hit then self:Detonate(tr.Entity) end
	return true
end

-- Seul le char visé est détruit. Tout autre contact fait exploser le missile sans dégâts.
function ENT:Detonate(hit)
	if not self.IsEnabled or self.IsDetonated then return end
	self.IsDetonated = true
	local pos = self:GetPos()
	local fx = EffectData()
	fx:SetOrigin(pos)
	fx:SetNormal(self:GetForward())
	util.Effect(self.ExplosionEffect, fx, true, true)
	sound.Play("lvs_bmp2/impacts/pierce_heat" .. math.random(1, 4) .. ".wav", pos, 120, math.random(94, 104), 1)
	local v, post = self:GetNWTarget(), self.post
	timer.Simple(0, function()
		if IsValid(v) and post and (MarnalMiradors.part(hit, v) or v:NearestPoint(pos):Distance(pos) < 60) then
			MarnalMiradors.destroy(post, v)
		end
	end)
	SafeRemoveEntityDelayed(self, FrameTime())
end

