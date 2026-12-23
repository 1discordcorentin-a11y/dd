-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/common/effects.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable

local fx, sp = nil, game.SinglePlayer()
local shelltype

function SWEP:PCFTracer(bul, hitpos, ovrride)
	local self2 = GetTable(self)
	if bul.PCFTracer then
		self2.UpdateMuzzleAttachment(self)
		local mzp = self2.GetMuzzlePos(self)
		if bul.PenetrationCount > 0 and not ovrride then return end --Taken care of with the pen effect

		if (CLIENT or game.SinglePlayer()) and self2.Scoped and self2.IsCurrentlyScoped(self) and self2.IsFirstPerson(self) then
			TFA.ParticleTracer(bul.PCFTracer, ENTITY.GetOwner(self):GetShootPos() - ENTITY.GetOwner(self):EyeAngles():Up() * 5, hitpos, false, 0, -1)
		else
			local vent = self

			if (CLIENT or game.SinglePlayer()) and self2.IsFirstPerson(self) then
				vent = self2.OwnerViewModel
			end

			if sp and not self2.IsFirstPerson(self) then
				TFA.ParticleTracer(bul.PCFTracer, ENTITY.GetOwner(self):GetShootPos() + ENTITY.GetOwner(self):GetAimVector() * 32, hitpos, false)
			else
				TFA.ParticleTracer(bul.PCFTracer, mzp.Pos, hitpos, false, vent, self2.MuzzleAttachmentRaw or 1)
			end
		end
	end
end

function SWEP:EventShell()
	local self2 = GetTable(self)
	if SERVER and self2.processing_events and sp then return end

	if SERVER then
		net.Start("tfaBaseShellSV", true)
		net.WriteEntity(self)

		if ENTITY.GetOwner(self):IsPlayer() then
			if sp then
				net.Broadcast()
			else
				-- PERF: PVS au lieu de SendOmit (tous les joueurs) -> seuls les
				-- joueurs proches recoivent la douille. Owner exclu (il la predit).
				local rf = RecipientFilter()
				rf:AddPVS(ENTITY.GetOwner(self):GetPos())
				rf:RemovePlayer(ENTITY.GetOwner(self))
				net.Send(rf)
			end
		else
			net.SendPVS(ENTITY.GetPos(self))
		end

		return
	end

	self2.MakeShellBridge(self)
end

function SWEP:MakeShellBridge(ifp)
	if ifp == false then return end

	local self2 = GetTable(self)
	if self2.LuaShellEjectDelay > 0 then
		self2.LuaShellRequestTime = CurTime() + self2.LuaShellEjectDelay / self2.GetAnimationRate(self, ACT_VM_PRIMARYATTACK)
	else
		self2.MakeShell(self)
	end
end

SWEP.ShellEffectOverride = nil -- ???
SWEP.ShellEjectionQueue = 0

function SWEP:GetShellAttachmentID(ent, isVM)
	local self2 = GetTable(self)
	local raw = self2.GetStatL(self, "ShellAttachmentRaw")
	local israw = false
	local attid

	if raw and ent:GetAttachment(raw) then
		attid = raw
		israw = true
	else
		attid = ent:LookupAttachment(self2.GetStatL(self, "ShellAttachment"))
	end

	if self2.GetStatL(self, "IsAkimbo") and not israw then
		return 3 + self2.GetAnimCycle(self)
	end

	if attid and attid <= 0 then attid = 2 end

	attid = math.Clamp(attid and attid or 2, 1, 127)

	return attid
end

function SWEP:GetShellEjectPosition(ent, isVM)
	local attid = self:GetShellAttachmentID(ent, isVM)

	local angpos = ent:GetAttachment(attid)

	if angpos then
		return angpos.Pos, angpos.Ang, attid
	end
end

function SWEP:MakeShell(eject_now)
	if not ENTITY.IsValid(self) then return end -- what
	local self2 = GetTable(self)
	if self2.current_event_iftp == false then return end

	local retVal = hook.Run("TFA_MakeShell", self)

	if retVal ~= nil then
		return retVal
	end

	if self2.GetStatL(self, "ShellEffectOverride") then
		shelltype = self2.GetStatL(self, "ShellEffectOverride")
	elseif TFA.GetLegacyShellsEnabled() then
		shelltype = "tfa_shell_legacy"
	else
		shelltype = "tfa_shell"
	end

	local ent = self
	local isVM = false

	if self2.IsFirstPerson(self) then
		if not eject_now and CLIENT then
			self2.ShellEjectionQueue = self2.ShellEjectionQueue + 1
			return
		end

		ent = self2.OwnerViewModel or self
		isVM = ent == self2.OwnerViewModel
	end

	self2.EjectionSmoke(self, true)

	if not isstring(shelltype) or shelltype == "" then return end -- allows to disable shells by setting override to "" - will shut up all rp fags

	if not IsValid(ent) then return end
	local pos, ang, attid = self2.GetShellEjectPosition(self, ent, isVM)

	if not pos then return end

	fx = EffectData()
	fx:SetEntity(self)
	fx:SetAttachment(attid)
	fx:SetMagnitude(1)
	fx:SetScale(1)
	fx:SetOrigin(pos)
	fx:SetNormal(ang:Forward())
	TFA.Effects.Create(shelltype, fx)
end

--[[
Function Name:  CleanParticles
Syntax: self:CleanParticles().
Returns:  Nothing.
Notes:  Cleans up particles.
Purpose:  FX
]]
--
function SWEP:CleanParticles()
	if not IsValid(self) then return end

	if self.StopParticles then
		ENTITY.StopParticles(self)
	end

	if self.StopParticleEmission then
		ENTITY.StopParticleEmission(self)
	end

	local self2 = GetTable(self)
	if not self2.VMIV(self) then return end
	local vm = self2.OwnerViewModel

	if IsValid(vm) then
		if vm.StopParticles then
			vm:StopParticles()
		end

		if vm.StopParticleEmission then
			vm:StopParticleEmission()
		end
	end
end

--[[
Function Name:  EjectionSmoke
Syntax: self:EjectionSmoke().
Returns:  Nothing.
Notes:  Puff of smoke on shell attachment.
Purpose:  FX
]]
--
function SWEP:EjectionSmoke(ovrr)
	local retVal = hook.Run("TFA_EjectionSmoke",self)
	if retVal ~= nil then
		return retVal
	end
	local self2 = GetTable(self)
	if TFA.GetEJSmokeEnabled() and (self2.GetStatL(self, "EjectionSmokeEnabled") or ovrr) then
		local vm = self2.IsFirstPerson(self) and self2.OwnerViewModel or self

		if IsValid(vm) then
			local att = vm:LookupAttachment(self2.GetStatL(self, "ShellAttachment"))

			if not att or att <= 0 then
				att = 2
			end

			local oldatt = att
			att = self2.GetStatL(self, "ShellAttachmentRaw", att)
			local angpos = vm:GetAttachment(att)

			if not angpos then
				att = oldatt
				angpos = vm:GetAttachment(att)
			end

			if angpos then
				fx = EffectData()
				fx:SetEntity(self)
				fx:SetOrigin(angpos.Pos)
				fx:SetAttachment(att)
				fx:SetNormal(angpos.Ang:Forward())
				TFA.Effects.Create("tfa_shelleject_smoke", fx)
			end
		end
	end
end

--[[
Function Name:  ShootEffectsCustom
Syntax: self:ShootEffectsCustom().
Returns:  Nothing.
Notes:  Calls the proper muzzleflash, muzzle smoke, muzzle light code.
Purpose:  FX
]]
--
local cvFumeeLimitee = CLIENT and GetConVar("cl_tfa_fx_muzzlesmoke_limited") or nil

function SWEP:MuzzleSmoke(spv)
	local self2 = GetTable(self)
	local retVal = hook.Run("TFA_MuzzleSmoke",self)
	if retVal ~= nil then
		return retVal
	end
	if self2.SmokeParticle == nil then
		self2.SmokeParticle = self2.SmokeParticles[self2.DefaultHoldType or self2.HoldType]
	end

	local fumee = self2.GetStatL(self, "SmokeParticle")

	if fumee and fumee ~= "" then
		-- SUNSET PERF 22/12/2026 : l'effet « tfa_muzzlesmoke » ne fait rien dans ces deux cas (premieres lignes de son Init) :
		-- ne plus creer une entite effet a chaque tir des autres joueurs pour rien
		if CLIENT and not sp then
			if not TFA.GetMZSmokeEnabled() then return end
			cvFumeeLimitee = cvFumeeLimitee or GetConVar("cl_tfa_fx_muzzlesmoke_limited")
			if cvFumeeLimitee and cvFumeeLimitee:GetBool() and ENTITY.GetOwner(self) ~= LocalPlayer() then return end
		end

		self2.UpdateMuzzleAttachment(self)
		local att = self2.GetMuzzleAttachment(self)
		fx = EffectData()
		fx:SetOrigin(ENTITY.GetOwner(self):GetShootPos())
		fx:SetNormal(ENTITY.GetOwner(self):EyeAngles():Forward())
		fx:SetEntity(self)
		fx:SetAttachment(att)
		TFA.Effects.Create("tfa_muzzlesmoke", fx)
	end
end

function SWEP:MuzzleFlashCustom(spv)
	local self2 = GetTable(self)
	local retVal = hook.Run("TFA_MuzzleFlash",self)
	if retVal ~= nil then
		return retVal
	end

	local att = self2.GetMuzzleAttachment(self)
	local nom = self2.GetSilenced(self) and self2.GetStatL(self, "MuzzleFlashEffectSilenced")

	if not nom or nom == "" then
		nom = self2.GetStatL(self, "MuzzleFlashEffect", self2.MuzzleFlashEffect or "")
	end

	-- SUNSET PERF 22/12/2026 : les flammes de la base sont dessinees directement (tfa/modules/cl_tfa_particles_lua.lua)
	if CLIENT and TFA.Particles.Flamme(nom, self, att, self2.SunsetTirLoin) then return end

	local owner = ENTITY.GetOwner(self)
	fx = EffectData()
	fx:SetOrigin(owner:GetShootPos())
	fx:SetNormal(owner:EyeAngles():Forward())
	fx:SetEntity(self)
	fx:SetAttachment(att)
	TFA.Effects.Create(nom, fx)
end

-- SUNSET PERF 22/12/2026 : destinataires des effets et des sons d'un tir, gardes un cinquieme de seconde par tireur (une arme
-- automatique tire 10 a 15 fois par seconde : la zone visible / audible et ses joueurs etaient recherches a chaque balle, deux
-- fois). « flash » : zone visible ; « son » : zone audible ; limites a sv_tfa_sound_maxdist, sans le tireur.
if SERVER then
	local tAudience = setmetatable({}, {__mode = "k"})
	local tPositions, fPositions = {}, 0
	local cvDistance

	function TFA.SunsetAudience(arme, genre)
		local owner = ENTITY.GetOwner(arme)
		local joueur = ENTITY.IsValid(owner) and owner:IsPlayer()
		local cle = joueur and owner or arme
		local a = tAudience[cle]

		if not a then
			a = {flash = {fin = 0}, son = {fin = 0}}
			tAudience[cle] = a
		end

		a = a[genre]
		local t = CurTime()
		if t < a.fin and t > a.fin - 0.3 then return a.filtre, a.n end

		local filtre = RecipientFilter()
		local pos = ENTITY.GetPos(joueur and genre == "flash" and owner or arme)

		if genre == "flash" then filtre:AddPVS(pos) else filtre:AddPAS(pos) end
		if joueur then filtre:RemovePlayer(owner) end

		cvDistance = cvDistance or GetConVar("sv_tfa_sound_maxdist")
		local maxd = cvDistance and cvDistance:GetFloat() or 0

		if maxd > 0 then
			maxd = maxd * maxd

			-- position des joueurs gardee un quart de seconde : a la course on fait 80 u pendant ce temps, pour une portee de milliers
			if t > fPositions or t < fPositions - 1 then
				fPositions = t + 0.25
				tPositions = {}
			end

			local L = filtre:GetPlayers()

			for i = 1, #L do
				local p = L[i]
				local v = tPositions[p]

				if not v then
					v = p:GetPos()
					tPositions[p] = v
				end

				if v:DistToSqr(pos) > maxd then
					filtre:RemovePlayer(p)
				end
			end
		end

		a.fin, a.filtre, a.n = t + 0.2, filtre, filtre:GetCount()

		return filtre, a.n
	end
end

function SWEP:ShootEffectsCustom(ifp)
	local self2 = GetTable(self)
	if self2.DoMuzzleFlash ~= nil then
		self2.MuzzleFlashEnabled = self2.DoMuzzleFlash
		self2.DoMuzzleFlash = nil
	end

	if not self2.MuzzleFlashEnabled then return end
	if self2.IsFirstPerson(self) and not self2.VMIV(self) then return end
	local owner = ENTITY.GetOwner(self)
	if not owner.GetShootPos then return end
	ifp = ifp or IsFirstTimePredicted()

	if (SERVER and sp and self2.ParticleMuzzleFlash) or (SERVER and not sp) then
		-- PERF: zone visible (PVS) au lieu de tous les joueurs, et seulement a portee (sv_tfa_sound_maxdist, 0 = illimite) :
		-- chaque effet = une quarantaine de particules chez ceux qui le recoivent. Tireur exclu (il le predit).
		if sp or not owner:IsPlayer() then
			net.Start("tfa_base_muzzle_mp", true)
			net.WriteEntity(self)
			net.SendPVS(ENTITY.GetPos(self))
		else
			local filtre, n = TFA.SunsetAudience(self, "flash")

			if n > 0 then
				net.Start("tfa_base_muzzle_mp", true)
				net.WriteEntity(self)
				net.Send(filtre)
			end
		end

		return
	end

	if (CLIENT and ifp and not sp) or (sp and SERVER) then
		self2.UpdateMuzzleAttachment(self)
		self2.MuzzleFlashCustom(self, sp)
		self2.MuzzleSmoke(self, sp)
	end
end

--[[
Function Name:  CanDustEffect
Syntax: self:CanDustEffect( concise material name ).
Returns:  True/False
Notes:  Used for the impact effect.  Should be used with GetMaterialConcise.
Purpose:  Utility
]]
--
local DustEffects = {
	[MAT_DIRT] = true,
	[MAT_CONCRETE] = true,
	[MAT_PLASTIC] = true,
	[MAT_WOOD] = true
}
function SWEP:CanDustEffect(matv)
	if DustEffects[matv] then return true end

	return false
end

--[[
Function Name:  CanSparkEffect
Syntax: self:CanSparkEffect( concise material name ).
Returns:  True/False
Notes:  Used for the impact effect.  Should be used with GetMaterialConcise.
Purpose:  Utility
]]
--
local SparkEffects = {
	[MAT_METAL] = true,
	[MAT_GRATE] = true,
	[MAT_VENT] = true
}
function SWEP:CanSparkEffect(matv)
	if SparkEffects[matv] then return true end

	return false
end

-- Returns muzzle attachment position for HL2 tracers
function SWEP:GetTracerOrigin(...)
	local self2 = GetTable(self)
	local att = self2.GetMuzzleAttachment(self)

	local attpos = (self2.IsFirstPerson(self) and self2.OwnerViewModel or self):GetAttachment(att)

	if attpos and attpos.Pos then
		return attpos.Pos
	end
end

