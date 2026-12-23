-- oink.industries
-- lua source: addons/zeros_fruitslicer/lua/zfruitslicer/sv/zfs_benefit.lua
if not SERVER then return end
zfs = zfs or {}
zfs.Benefits = zfs.Benefits or {}
util.AddNetworkString("zfs_benefit_FX")
util.AddNetworkString("zfs_screeneffect")

local function BenefitInform(ply, time, abilityname)
	local BenefitInfo_start = string.Replace(zfs.language.Benefit.Start, "$benefitime", time)
	BenefitInfo_start = string.Replace(BenefitInfo_start, "$benefit", abilityname)
	zfs.f.Notify(ply, BenefitInfo_start, 3)

	timer.Simple(time, function()
		if (IsValid(ply)) then
			local BenefitInfo_end = string.Replace(zfs.language.Benefit.End, "$benefit", abilityname)
			zfs.f.Notify(ply, BenefitInfo_end, 3)
		end
	end)
end

zfs.Benefits = {
	--Getting Health
	["Health"] = function(ply, ID)
		-- This is the only ability that can be from a Smoothie or Topping
		local extraHealth = zfs.config.Toppings[ID].ToppingBenefits["Health"]
		local newHealth = ply:Health() + extraHealth

		if (zfs.config.HealthCap and newHealth > ply:GetMaxHealth()) then
			newHealth = ply:GetMaxHealth()
			zfs.f.Notify(ply, zfs.language.Benefit.CantAdd_ExtraHealth, 1)

			return
		end

		ply:SetHealth(newHealth)
		-- This make a nice health effect
		net.Start("zfs_benefit_FX")
		local effectInfo = {}
		effectInfo.effect = "zfs_health_effect"
		effectInfo.parent = ply
		effectInfo.duration = 3
		net.WriteTable(effectInfo)
		net.Broadcast()
	end,
	--Creating a ParticleEffect
	["ParticleEffect"] = function(ply, ID)
		local EffectName = zfs.config.Toppings[ID].ToppingBenefits["ParticleEffect"]
		local EffectDuration = zfs.config.Toppings[ID].ToppingBenefit_Duration
		net.Start("zfs_benefit_FX")
		local effectInfo = {}
		effectInfo.effect = EffectName
		effectInfo.parent = ply
		effectInfo.duration = EffectDuration
		net.WriteTable(effectInfo)
		net.Broadcast()
	end,
	--Gives the Player a SpeedBoost
	["SpeedBoost"] = function(ply, ID)
		local SpeedBoost = zfs.config.Toppings[ID].ToppingBenefits["SpeedBoost"]
		local BenefitDuration = zfs.config.Toppings[ID].ToppingBenefit_Duration

		if (ply.zfs_HasSpeedBoost) then
			zfs.f.Notify(ply, zfs.language.Benefit.CantAdd_Speedboost, 1)

			return
		end

		ply.zfs_HasSpeedBoost = true
		ply.zfs_old_MaxSpeed = ply:GetMaxSpeed()
		ply.zfs_old_WalkSpeed = ply:GetWalkSpeed()
		ply.zfs_old_RunSpeed = ply:GetRunSpeed()
		ply:SetMaxSpeed(ply:GetMaxSpeed() + SpeedBoost)
		ply:SetRunSpeed(ply:GetRunSpeed() + SpeedBoost)
		ply:SetWalkSpeed(ply:GetWalkSpeed() + SpeedBoost / 2)
		BenefitInform(ply, BenefitDuration, "SpeedBoost")
		ply.zfs_speedboost_trail = util.SpriteTrail(ply, ply:LookupAttachment("chest"), Color(0, 125, 255), true, 100, 1, 4, 1 / (15 + 1) * 0.5, "trails/laser.vmt")

		timer.Simple(BenefitDuration, function()
			if (IsValid(ply)) then
				if (ply.zfs_speedboost_trail and IsValid(ply.zfs_speedboost_trail)) then
					ply.zfs_speedboost_trail:Remove()
				end

				ply.zfs_HasSpeedBoost = false
				ply:SetMaxSpeed(ply.zfs_old_MaxSpeed)
				ply:SetRunSpeed(ply.zfs_old_RunSpeed)
				ply:SetWalkSpeed(ply.zfs_old_WalkSpeed)
			end
		end)
	end,
	-- Makes the Player feel very light
	["AntiGravity"] = function(ply, ID)
		local JumpBoost = zfs.config.Toppings[ID].ToppingBenefits["AntiGravity"]
		local BenefitDuration = zfs.config.Toppings[ID].ToppingBenefit_Duration

		if (ply.zfs_HasAntiGravity) then
			zfs.f.Notify(ply, zfs.language.Benefit.CantAdd_AntiGravity, 1)

			return
		end

		ply.zfs_HasAntiGravity = true
		ply.zfs_old_JumpPower = ply:GetJumpPower()
		ply:SetGravity(0.5)
		ply:SetJumpPower(ply:GetJumpPower() + JumpBoost)
		BenefitInform(ply, BenefitDuration, "AntiGravity")

		timer.Simple(BenefitDuration, function()
			if (IsValid(ply)) then
				ply:SetGravity(1)
				ply:SetJumpPower(ply.zfs_old_JumpPower)

				-- Lets make sure the Player dont gets hurt so we add 3 seconds before he can recive fall damage again
				timer.Simple(BenefitDuration + 3, function()
					if (IsValid(ply)) then
						ply.zfs_HasAntiGravity = false
					end
				end)
			end
		end)
	end,
	-- Makes the Player nearly invisible
	["Ghost"] = function(ply, ID)
		local PlayerAlpha = zfs.config.Toppings[ID].ToppingBenefits["Ghost"]
		local BenefitDuration = zfs.config.Toppings[ID].ToppingBenefit_Duration

		if (ply.zfs_HasGhost) then
			zfs.f.Notify(ply, zfs.language.Benefit.CantAdd_Ghost, 1)

			return
		end

		local plyBaseColor = ply:GetColor()
		ply.zfs_HasGhost = true
		ply:SetRenderMode(RENDERMODE_TRANSALPHA)
		ply:SetRenderFX(kRenderFxPulseFast)
		ply:SetColor(Color(0, 255, 0, PlayerAlpha))
		BenefitInform(ply, BenefitDuration, "Ghost")

		timer.Simple(BenefitDuration, function()
			if (IsValid(ply)) then
				ply.zfs_HasGhost = false
				ply:SetRenderMode(RENDERMODE_NORMAL)
				ply:SetColor(plyBaseColor)
				ply:SetRenderFX(kRenderFxNone)
			end
		end)
	end,
	-- Gives the Player a trippy ScreenEffect
	["Drugs"] = function(ply, ID)
		local ScreenEffectName = zfs.config.Toppings[ID].ToppingBenefits["Drugs"]
		local BenefitDuration = zfs.config.Toppings[ID].ToppingBenefit_Duration

		if (ply.zfs_HasScreeneffect) then
			zfs.f.Notify(ply, zfs.language.Benefit.CantAdd_Drugs, 1)

			return
		end

		ply.zfs_HasScreeneffect = true
		net.Start("zfs_screeneffect")
		local screeneffectInfo = {}
		screeneffectInfo.screeneffect = ScreenEffectName
		screeneffectInfo.duration = BenefitDuration
		screeneffectInfo.parent = ply
		net.WriteTable(screeneffectInfo)
		net.Send(ply)
		BenefitInform(ply, BenefitDuration, "Drugs")

		timer.Simple(BenefitDuration, function()
			if (IsValid(ply)) then
				ply.zfs_HasScreeneffect = false
			end
		end)
	end
}

hook.Add("GetFallDamage", "zfs_AnitGravity_GetFallDamage", function(ply, speed)
	if ply:IsPlayer() and ply.zfs_HasAntiGravity then
		ply:EmitSound("zfs_sfx_bounce")

		return 0
	end
end)

local function RemoveBenefits(ply)
	if (IsValid(ply)) then
		if (ply.zfs_HasGhost) then
			ply.zfs_HasGhost = false
		end

		if (ply.zfs_HasAntiGravity) then
			ply.zfs_HasAntiGravity = false
		end

		--Removes Speedboost stuff
		if (ply.zfs_HasSpeedBoost) then
			ply.zfs_HasSpeedBoost = false
			ply:SetMaxSpeed(ply.zfs_old_MaxSpeed)
			ply:SetRunSpeed(ply.zfs_old_RunSpeed)
			ply:SetWalkSpeed(ply.zfs_old_WalkSpeed)
		end

		if (ply.zfs_speedboost_trail and IsValid(ply.zfs_speedboost_trail)) then
			ply.zfs_speedboost_trail:Remove()
		end

		if (ply.zfs_HasScreeneffect) then
			ply.zfs_HasScreeneffect = false
		end
	end
end

hook.Add("PlayerDeath", "zfruitslicer_OnPlayerDeath", function(victim, inflictor, attacker)
	RemoveBenefits(victim)
end)

hook.Add("PlayerDisconnected", "zfruitslicer_OnDisconnnect", function(ply)
	RemoveBenefits(ply)
end)

