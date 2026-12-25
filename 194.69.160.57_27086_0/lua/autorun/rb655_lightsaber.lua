-- oink.industries
-- lua source: lua/autorun/rb655_lightsaber.lua
AddCSLuaFile()

CreateConVar("rb655_lightsaber_hiltonbelt", "1", FCVAR_REPLICATED, "If set to non 0, enables the display of hilt model on the player's belt while the player has their lightsaber holstered.")

-- -------------------------------------------------- Lightsaber effects -------------------------------------------------- --

function rb655_DrawHit(trace)
	local pos = trace.HitPos
	local dir = trace.HitNormal

	local effectdata = EffectData()
	effectdata:SetOrigin(pos)
	effectdata:SetNormal(dir)
	util.Effect("StunstickImpact", effectdata, true, true)

	util.Decal("FadingScorch", pos + dir, pos - dir)
end

function rb655_IsLightsaber(ent)
	if not IsValid(ent) then return false end
	if ent.IsLightsaber then return true end
	return false
end

-------------------------------------------------- FORCE POWERS --------------------------------------------------

rb655_gForcePowers = {}

function rb655_AddForcePower(t)
	table.insert(rb655_gForcePowers, t)
end

rb655_AddForcePower({
	name = "Force Leap",
	material = Material("lightsaber_icons/leap.png"),
	description = "Jump longer and higher.\nAim higher to jump higher/further.\nHold CTRL to negate fall damage, but stop moving for 1 sec",
	action = function(self, ply)
		if self:GetForce() < 20 or not ply:IsOnGround() or CLIENT then return end
		self:SetForce(self:GetForce() - 20)

		self:SetNextAttack(0.5)

		ply:SetVelocity(ply:GetAimVector() * 512 + Vector(0, 0, 512))

		self:PlayWeaponSound("lightsaber/force_leap.wav")

		self:CallOnClient("ForceJumpAnim", "")
	end
})

rb655_AddForcePower({
	name = "Force Absorb",
	material = Material("lightsaber_icons/absorb.png"),
	description = "Hold Mouse 2 to protect yourself from harm",
	action = function(self, ply)
		if self:GetForce() < 1 or CLIENT then return end
		self:SetForce(self:GetForce() - 0.1)

		self:SetNextAttack(0.3)
	end
})

rb655_AddForcePower({
	name = "Force Repulse",
	material = Material("lightsaber_icons/repulse.png"),
	description = "Hold to charge for greater distance/damage.\nKill everybody close to you.\nPush back everybody who is a bit farther away but still close enough.",
	think = function(self)
		if self:GetNextSecondaryFire() > CurTime() then return end
		if self:GetForce() < 1 or CLIENT then return end

		local owner = self:GetOwner()
		if not owner:KeyDown(IN_ATTACK2) and not owner:KeyReleased(IN_ATTACK2) then return end
		if not self._ForceRepulse and self:GetForce() < 16 then return end

		if not owner:KeyReleased(IN_ATTACK2) then
			if not self._ForceRepulse then self:SetForce(self:GetForce() - 16) self._ForceRepulse = 1 end

			if not self.NextForceEffect or self.NextForceEffect < CurTime() then
				local ed = EffectData()
				ed:SetOrigin(owner:GetPos() + Vector(0, 0, 36))
				ed:SetRadius(128 * self._ForceRepulse)
				util.Effect("rb655_force_repulse_in", ed, true, true)

				self.NextForceEffect = CurTime() + math.Clamp(self._ForceRepulse / 20, 0.1, 0.5)
			end

			self._ForceRepulse = self._ForceRepulse + 0.025
			self:SetForce(self:GetForce() - 0.5)
			if self:GetForce() > 0.99 then return end
		else
			if not self._ForceRepulse then return end
		end

		local maxdist = 128 * self._ForceRepulse
		local ownerPos = owner:GetPos()

		for _, e in ipairs(ents.FindInSphere(ownerPos, maxdist)) do
			if e == owner then goto skip end

			local entPos = e:GetPos()
			local dist = ownerPos:Distance(entPos)

			if dist >= maxdist then goto skip end

			local mul = (maxdist - dist) / 256

			local v = (ownerPos - entPos):GetNormalized()
			v.z = 0

			if e:IsNPC() and util.IsValidRagdoll(e:GetModel() or "") then

				local dmg = DamageInfo()
				dmg:SetDamagePosition(e:GetPos() + e:OBBCenter())
				dmg:SetDamage(48 * mul)
				dmg:SetDamageType(DMG_GENERIC)
				if (1 - dist / maxdist) > 0.8 then
					dmg:SetDamageType(DMG_DISSOLVE)
					dmg:SetDamage(e:Health() * 3)
				end
				dmg:SetDamageForce(-v * math.min(mul * 40000, 80000))
				dmg:SetInflictor(owner)
				dmg:SetAttacker(owner)
				e:TakeDamageInfo(dmg)

				if e:IsOnGround() then
					e:SetVelocity(v * mul * -2048 + Vector(0, 0, 64))
				elseif not e:IsOnGround() then
					e:SetVelocity(v * mul * -1024 + Vector(0, 0, 64))
				end

			elseif e:IsPlayer() and e:IsOnGround() then
				e:SetVelocity(v * mul * -2048 + Vector(0, 0, 64))
			elseif e:IsPlayer() and not e:IsOnGround() then
				e:SetVelocity(v * mul * -384 + Vector(0, 0, 64))
			elseif e:GetPhysicsObjectCount() > 0 then
				for i = 0, e:GetPhysicsObjectCount() - 1 do
					e:GetPhysicsObjectNum(i):ApplyForceCenter(v * mul * -512 * math.min(e:GetPhysicsObject():GetMass(), 256) + Vector(0, 0, 64))
				end
			end
			::skip::
		end

		local ed = EffectData()
		ed:SetOrigin(owner:GetPos() + Vector(0, 0, 36))
		ed:SetRadius(maxdist)
		util.Effect("rb655_force_repulse_out", ed, true, true)

		self._ForceRepulse = nil

		self:SetNextAttack(1)

		self:PlayWeaponSound("lightsaber/force_repulse.wav")
	end
})

rb655_AddForcePower({
	name = "Force Heal",
	material = Material("lightsaber_icons/healing.png"),
	description = "Hold Mouse 2 to slowly heal yourself",
	action = function(self, ply)
		if self:GetForce() < 1 or ply:Health() >= (ply:GetMaxHealth() or 100) or CLIENT then return end
		self:SetForce(self:GetForce() - 1)

		self:SetNextAttack(0.2)

		local ed = EffectData()
		ed:SetOrigin(ply:GetPos())
		util.Effect("rb655_force_heal", ed, true, true)

		ply:SetHealth(ply:Health() + 1)
		ply:Extinguish()
	end
})

rb655_AddForcePower({
	name = "Force Combust",
	material = Material("lightsaber_icons/combust.png"),
	target = 1,
	description = "Ignite stuff infront of you.",
	action = function(self, ply)
		if CLIENT then return end

		if ply:HasGodMode() then self:SetNextAttack(0.2) return end

		local ent = self:SelectTargets(1)[1]

		if not IsValid(ent) or ent:IsOnFire() then self:SetNextAttack(0.2) return end

		if ent:IsPlayer() and ent:HasGodMode() then self:SetNextAttack(0.2) return end

		local time = math.Clamp(512 / ply:GetPos():Distance(ent:GetPos()), 1, 16)
		local neededForce = math.ceil(math.Clamp(time * 2, 10, 32))

		if self:GetForce() < neededForce then self:SetNextAttack(0.2) return end

		ent:Ignite(time, 0)
		self:SetForce(self:GetForce() - neededForce)

		self:SetNextAttack(1)
	end
})

rb655_AddForcePower({
	name = "Force Lightning",
	material = Material("lightsaber_icons/lighting.png"),
	target = 3,
	description = "Torture people ( and monsters ) at will.",
	action = function(self)
		if self:GetForce() < 3 or CLIENT then return end

		local owner = self:GetOwner()
		local foundents = 0
		
		if owner:HasGodMode() then self:SetNextAttack(0.2) return end
		
		for id, ent in ipairs(self:SelectTargets(3)) do
			if not IsValid(ent) then goto skip end

			foundents = foundents + 1
			local ed = EffectData()
			ed:SetOrigin(self:GetSaberPosAng())
			ed:SetEntity(ent)
			util.Effect("rb655_force_lighting", ed, true, true)

			local dmg = DamageInfo()
			dmg:SetAttacker(owner or self)
			dmg:SetInflictor(owner or self)

			dmg:SetDamage(math.Clamp(512 / owner:GetPos():Distance(ent:GetPos()), 1, 10))
			if ent:IsNPC() then dmg:SetDamage(4) end
			ent:TakeDamageInfo(dmg)

			::skip::
		end

		if foundents > 0 then
			self:SetForce(self:GetForce() - foundents)
			if not self.SoundLightning then
				self.SoundLightning = CreateSound(owner, "lightsaber/force_lightning" .. math.random(1, 2) .. ".wav")
				self.SoundLightning:Play()
			else
				self.SoundLightning:Play()
			end

			timer.Create("rb655_force_lighting_soundkill" .. self:EntIndex(), 0.2, 1, function() if self.SoundLightning then self.SoundLightning:Stop() self.SoundLightning = nil end end)
		end
		self:SetNextAttack(0.1)
	end
})

function rb655_GetForcePowers()
	return rb655_gForcePowers
end

