-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/client/effects.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable

local vector_up = Vector(0, 0, 1)
local math = math
local render = render
local LerpVector = LerpVector

--[[
Function Name:  ComputeSmokeLighting
Syntax: self:ComputeSmokeLighting(pos, nrm, pcf).
Returns:  Nothing.
Notes:	Used to light the muzzle smoke trail, by setting its PCF Control Point 1
Purpose:  FX
]]--
function SWEP:ComputeSmokeLighting( pos, nrm, pcf )
	if not IsValid(pcf) then return end
	local licht = render.ComputeLighting(pos, nrm)
	local lichtFloat = math.Clamp((licht.r + licht.g + licht.b) / 3, 0, TFA.Particles.SmokeLightingClamp) / TFA.Particles.SmokeLightingClamp
	local lichtFinal = LerpVector(lichtFloat, TFA.Particles.SmokeLightingMin, TFA.Particles.SmokeLightingMax)
	pcf:SetControlPoint(1, lichtFinal)
end

--[[
Function Name:  SmokePCFLighting
Syntax: self:SmokePCFLighting().
Returns:  Nothing.
Notes:	Used to loop through all of our SmokePCF tables and call ComputeSmokeLighting on them
Purpose:  FX
]]--
function SWEP:SmokePCFLighting()
	local self2 = GetTable(self)
	-- SUNSET PERF 21/12/2026 : aucune fumee en cours (elle est coupee sur le serveur) : ne pas chercher la bouche du canon
	local vmFumee = self2.OwnerViewModel
	if not self2.SmokePCF and not (IsValid(vmFumee) and vmFumee.SmokePCF) then return end

	local mzPos = self2.GetMuzzlePos(self)
	if not mzPos or not mzPos.Pos then return end
	local pos = mzPos.Pos
	if self2.SmokePCF then
		for _, v in pairs(self2.SmokePCF) do
			self2.ComputeSmokeLighting(self, pos, vector_up, v)
		end
	end
	if not self2.VMIV(self) then return end
	local vm = self2.OwnerViewModel
	if vm.SmokePCF then
		for _, v in pairs(vm.SmokePCF) do
			self2.ComputeSmokeLighting(self, pos, vector_up, v)
		end
	end
end

--[[
Function Name:  FireAnimationEvent
Syntax: self:FireAnimationEvent( position, angle, event id, options).
Returns:  Nothing.
Notes:	Used to capture and disable viewmodel animation events, unless you disable that feature.
Purpose:  FX
]]--
function SWEP:FireAnimationEvent(pos, ang, event, options)
	local self2 = GetTable(self)
	if self2.CustomMuzzleFlash or not self2.MuzzleFlashEnabled then
		-- Disables animation based muzzle event
		if (event == 21) then return true end
		-- Disable thirdperson muzzle flash
		if (event == 5003) then return true end

		-- Disable CS-style muzzle flashes, but chance our muzzle flash attachment if one is given.
		if (event == 5001 or event == 5011 or event == 5021 or event == 5031) then
			if self2.AutoDetectMuzzleAttachment then
				self2.MuzzleAttachmentRaw = math.Clamp(math.floor((event - 4991) / 10), 1, 4)
				self2.ShootEffectsCustom(self, true)
			end

			return true
		end
	end

	-- PERF EasyRP: douilles TOTALEMENT coupees. L'event moteur 5004 = ejection
	-- de la douille du viewmodel (joue encore meme avec LuaShellEject=false).
	-- On le supprime toujours -> zero douille.
	if event == 5004 then return true end

	if (self2.LuaShellEject and event ~= 5004) then return true end
end

--[[
Function Name:  MakeMuzzleSmoke
Syntax: self:MakeMuzzleSmoke( entity, attachment).
Returns:  Nothing.
Notes:	Deprecated. Used to make the muzzle smoke effect, clientside.
Purpose:  FX
]]--

local limit_particle_cv  = GetConVar("cl_tfa_fx_muzzlesmoke_limited")

function SWEP:MakeMuzzleSmoke(entity, attachment)
	local self2 = GetTable(self)
	if ( not limit_particle_cv ) or limit_particle_cv:GetBool() then
		self2.CleanParticles(self)
	end
	local ht = self2.DefaultHoldType and self2.DefaultHoldType or self2.HoldType

	if (CLIENT and TFA.GetMZSmokeEnabled() and IsValid(entity) and attachment and attachment ~= 0) then
		ParticleEffectAttach(self2.SmokeParticles[ht], PATTACH_POINT_FOLLOW, entity, attachment)
	end
end

--[[
Function Name:  ImpactEffect
Syntax: self:ImpactEffect( position, normal (ang:Up()), materialt ype).
Returns:  Nothing.
Notes:	Used to make the impact effect.  See utilities code for CanDustEffect.
Purpose:  FX
]]--

function SWEP:DoImpactEffect(tr, dmgtype)
	if tr.HitSky then return true end
	local self2 = GetTable(self)
	local ib = self2.BashBase and IsValid(self) and self2.GetBashing(self)

	-- SUNSET PERF 22/12/2026 : le type de degats est lu directement (un objet DamageInfo etait cree a chaque balle pour ca)
	if bit.band(dmgtype, DMG_SLASH) ~= 0 or (ib and self2.Secondary_TFA.BashDamageType == DMG_SLASH and tr.MatType ~= MAT_FLESH and tr.MatType ~= MAT_ALIENFLESH) or (self and self2.DamageType and self2.DamageType == DMG_SLASH) then
		util.Decal("ManhackCut", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal)

		return true
	end

	if ib and self2.Secondary_TFA.BashDamageType == DMG_GENERIC then return true end
	if ib then return end

	if IsValid(self) then
		self2.ImpactEffectFunc(self, tr.HitPos, tr.HitNormal, tr.MatType)
	end

	if self2.ImpactDecal and self2.ImpactDecal ~= "" then
		util.Decal(self2.ImpactDecal, tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal)

		return true
	end
end

local impact_cl_enabled = GetConVar("cl_tfa_fx_impact_enabled")
local impact_sv_enabled = GetConVar("sv_tfa_fx_impact_override")

function SWEP:ImpactEffectFunc(pos, normal, mattype)
	local enabled

	if impact_cl_enabled then
		enabled = impact_cl_enabled:GetBool()
	else
		enabled = true
	end

	if impact_sv_enabled and impact_sv_enabled:GetInt() >= 0 then
		enabled = impact_sv_enabled:GetBool()
	end

	local self2 = GetTable(self)
	if enabled then
		local fx = EffectData()
		fx:SetOrigin(pos)
		fx:SetNormal(normal)

		if self2.CanDustEffect(self, mattype) then
			TFA.Effects.Create("tfa_dust_impact", fx)
		end

		if self2.CanSparkEffect(self, mattype) then
			TFA.Effects.Create("tfa_metal_impact", fx)
		end

		-- SUNSET PERF 22/12/2026 : « tfa_bullet_impact » ne dessine que l'air chaud (cl_tfa_fx_gasblur, coupe par defaut) : sans
		-- lui, ne plus creer une entite effet vide a chaque balle
		local air = TFA.GetGasEnabled() or TFA.Effects.GetOverride("tfa_bullet_impact") ~= "tfa_bullet_impact"

		if air or self2.ImpactEffect then
			local scal = math.sqrt(self2.GetStatL(self, "Primary.Damage") / 30)
			if mattype == MAT_FLESH then
				scal = scal * 0.25
			end
			fx:SetEntity(ENTITY.GetOwner(self))
			fx:SetMagnitude(mattype or 0)
			fx:SetScale( scal )

			if air then
				TFA.Effects.Create("tfa_bullet_impact", fx)
			end

			if self2.ImpactEffect then
				TFA.Effects.Create(self2.ImpactEffect, fx)
			end
		end
	end
end
