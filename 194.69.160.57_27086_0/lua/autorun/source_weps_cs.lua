-- oink.industries
-- lua source: lua/autorun/source_weps_cs.lua
local swcs = swcs or {}
_G.swcs = swcs

AddCSLuaFile("swcs/cl_rendertarget.lua")
AddCSLuaFile("swcs/cl_tab.lua")
AddCSLuaFile("swcs/cl_killicon.lua")
AddCSLuaFile("swcs/cl_matproxy.lua")

include("swcs/sh_cvars.lua")
include("swcs/sh_surfaces.lua")
include("swcs/sh_util.lua")

include("swcs/sh_crosshaircode.lua")

include("swcs/classes/sh_timer.lua")
include("swcs/classes/sh_random.lua")

include("swcs/sh_player.lua")
include("swcs/sh_effects.lua")
include("swcs/sh_econ.lua")

swcs.InSandbox = true

if CLIENT then
	include("swcs/cl_rendertarget.lua")
	include("swcs/cl_tab.lua")
	include("swcs/cl_killicon.lua")
	include("swcs/cl_matproxy.lua")
	
	CreateClientConVar("swcs_viewmodel_fov", "68.0", nil, nil, "")
end

--local PLAYER_FALL_PUNCH_THRESHOLD = 350
swcs.PLAYER_FATAL_FALL_SPEED = 922.5 -- hl2 == 922.5f, csgo == 1024
function swcs._CheckFalling(ply, wep)
	local flFallVel = ply.m_flFallVelocity or 0

	-- this function really deals with landing, not falling, so ignore everything else
	if ply:GetGroundEntity() == NULL or flFallVel < 0 then return end

	if flFallVel > 16.0 and flFallVel <= swcs.PLAYER_FATAL_FALL_SPEED then
		-- punch view when we hit the ground
		local punchAngle = wep:GetUninterpolatedViewPunchAngle()
		punchAngle.x = (flFallVel * 0.001)

		if punchAngle.x < 0.75 then
			punchAngle.x = 0.75
		end

		wep:SetViewPunchAngle(punchAngle)
	end

	if wep.OnLand then
		wep:OnLand(flFallVel)
	end

	ply.m_flFallVelocity = 0
end
local CheckFalling = swcs._CheckFalling

-- weapon slowdown & defusing c4 freeze
local swcs_view_dip_anim = CLIENT and CreateClientConVar("swcs_view_dip_anim", "1")
hook.Add("SetupMove", "swcs.movement", function(ply, move, cmd)
	if not ply:IsValid() then return end

	local plyTable = ply:GetTable()

	if not plyTable.m_flFallVelocity then
		plyTable.m_flFallVelocity = 0
	end

	local wep = ply:GetActiveWeapon()

	-- done to fix gmod's shoot pos being behind 1 tick on client
	plyTable.m_vSavedShootPos = ply:GetShootPos()

	if wep:IsValid() then
		local wepTable = wep:GetTable()
		if wepTable.IsSWCSWeapon then
			local flMaxSpeed = wepTable.GetMaxSpeed and wepTable.GetMaxSpeed(wep) or 250
			local mult = flMaxSpeed / 250
			if mult < 0 then
				mult = 1
			end

			if cmd:KeyDown(IN_ATTACK) and wepTable.GetShotsFired(wep) >= 1 and wep:Clip1() > 0 then
				mult = mult * wepTable.GetAttackMovespeedFactor(wep)
			end

			-- freeze
			if flMaxSpeed == 0 then
				move:SetMaxClientSpeed(1)
				move:SetMaxSpeed(1)
			else
				move:SetMaxClientSpeed(move:GetMaxClientSpeed() * mult)
				move:SetMaxSpeed(move:GetMaxSpeed() * mult)
			end

			CheckFalling(ply, wep)
			local flFallVel = -move:GetVelocity().z

			plyTable.m_flFallVelocity = flFallVel

			-- if we just landed, dip the player's view
			local flOldFallVel = plyTable.m_flOldFallVelocity or 0

			if
				CLIENT
				and IsFirstTimePredicted()
				and not plyTable.m_bInLanding
				and swcs_view_dip_anim and swcs_view_dip_anim:GetBool()
				and ply:OnGround()
				and flFallVel <= 0.1
				and flOldFallVel > 10.0
				and flOldFallVel <= swcs.PLAYER_FATAL_FALL_SPEED
			then
				plyTable.m_bInLanding = true
				plyTable.m_flLandingTime = UnPredictedCurTime()
				plyTable.m_flFallDipVelocity = flOldFallVel
			end

			if wepTable.OnMove then
				wepTable.OnMove(wep, ply, move, cmd, wepTable)
			end

			plyTable.m_flOldFallVelocity = flFallVel

			if SERVER then
				local bEnableZoom = ply:GetInfoNum("swcs_enable_zoom", 0) > 0
				local bContextualZoom = ply:GetInfoNum("swcs_contextual_zoom", 1) > 0

				if not bEnableZoom or (bContextualZoom and wepTable.GetHasZoom(wep)) or wepTable.IsZoomed(wep) then
					if plyTable.swcs_canzoom == nil then
						plyTable.swcs_canzoom = ply:GetCanZoom()
					end

					ply:SetCanZoom(false)
				elseif plyTable.swcs_canzoom ~= nil then
					ply:SetCanZoom(plyTable.swcs_canzoom)
					plyTable.swcs_canzoom = nil
				end
			end
		else
			-- restore & set nil when we switch off a swcs weapon
			if SERVER and plyTable.swcs_canzoom ~= nil then
				ply:SetCanZoom(plyTable.swcs_canzoom)
				plyTable.swcs_canzoom = nil
			end
		end
	end
end)

-- third person recoil
hook.Add("UpdateAnimation", "swcs.ply_anim", function(ply)
	local wep = ply:GetActiveWeapon()
	if wep.IsSWCSWeapon then
		local flEyePitch = ply:GetPoseParameter("aim_pitch")
		if CLIENT then
			local iPoseParam = ply:LookupPoseParameter("aim_pitch")

			if iPoseParam ~= -1 then
				local flMin, flMax = ply:GetPoseParameterRange(iPoseParam)
				flEyePitch = math.Remap(flEyePitch, 0, 1, flMin, flMax)
			end
		end

		flEyePitch = math.NormalizeAngle(flEyePitch + wep:GetNW2Float("m_flThirdpersonRecoil", 0))
		ply:SetPoseParameter("aim_pitch", flEyePitch)
	end
end)

if SERVER then
	--resource.AddSingleFile("resource/localization/en/swcs.properties")
	--resource.AddWorkshop("2193997180")

	hook.Add("PlayerSpawn", "swcs.playerspawn", function(ply, transition)
		-- map transition SWEP:Initialize()
		if transition then
			for _, w in ipairs(ply:GetWeapons()) do
				if w.IsSWCSWeapon then
					w:Initialize(false, true)
				end
			end
		end
	end)
end

