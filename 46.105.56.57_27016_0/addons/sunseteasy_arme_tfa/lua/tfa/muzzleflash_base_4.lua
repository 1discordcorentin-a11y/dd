-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/muzzleflash_base.lua
EFFECT.Life = 0.1
EFFECT.XFlashSize = 1
EFFECT.FlashSize = 1
EFFECT.SmokeSize = 1
EFFECT.SparkSize = 1
EFFECT.HeatSize = 1
EFFECT.Color = Color(255, 192, 64)
EFFECT.ColorSprites = false
EFFECT.UseDynamicLight = false -- PERF: lumiere dynamique muzzle coupee (tueur de FPS client en gros combat)

-- SUNSET PERF 22/12/2026 : le dessin est dans tfa/modules/cl_tfa_particles_lua.lua (TFA.Particles.Flammes). Les armes TFA l'appellent
-- directement (SWEP:MuzzleFlashCustom) ; ce fichier sert a ceux qui passent encore par util.Effect, avec le meme resultat.
EFFECT.SunsetFlamme = true

function EFFECT:SunsetInit(data)
	local arme = data:GetEntity()
	if not IsValid(arme) then return end

	self.WeaponEnt = arme
	self.Attachment = data:GetAttachment()
	if self.SunsetPreparer then self:SunsetPreparer(arme) end
	self.vOffset, self.Forward = TFA.Particles.Flammes(self, arme, self.Attachment, data:GetOrigin(), data:GetNormal())
	self.Position = self.vOffset

	if self.vOffset then
		if self.SunsetApres then self:SunsetApres(self.vOffset, self.Forward) end

		if self.UseDynamicLight then
			local porteur = arme:GetOwner()
			if not IsValid(porteur) then porteur = LocalPlayer() end

			local lum = DynamicLight(porteur:EntIndex())

			if lum then
				lum.pos = self.vOffset
				lum.r, lum.g, lum.b = self.Color.r, self.Color.g, self.Color.b
				lum.brightness = 4.5
				lum.decay = 200 / self.Life
				lum.size = self.FlashSize * 96
				lum.dietime = CurTime() + self.Life
			end
		end
	end
end

EFFECT.Init = EFFECT.SunsetInit

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

