-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/66-animations.lua

























local PL, EN = FindMetaTable("Player"), FindMetaTable("Entity")
if not (PL and EN) then return end

local BASE = "gamemodes/base/gamemode/animations.lua"
local socle = (gamemode and gamemode.Get and gamemode.Get("darkrp_socle")) or GM.BaseClass

local function heritee(nom, debut, fin)
	local f = socle and socle[nom]
	if not isfunction(f) then return false end
	local i = debug.getinfo(f, "S")
	return i ~= nil and string.EndsWith(i.short_src or "", BASE) and i.linedefined == debut and i.lastlinedefined == fin
end

KAVEN.Animations = { remplacees = {} }
local function note(nom) local r = KAVEN.Animations.remplacees r[#r + 1] = nom end



local SEQ = {}
local function sequence(ply, nom)
	local mdl = (PL.GetModel or EN.GetModel)(ply)
	if mdl == nil then
		local s = (PL.LookupSequence or EN.LookupSequence)(ply, nom)
		return s
	end
	local t = SEQ[mdl]
	if t == nil then t = {} SEQ[mdl] = t end
	local s = t[nom]
	if s == nil then
		s = (PL.LookupSequence or EN.LookupSequence)(ply, nom)
		if s ~= nil and (s >= 0 or SERVER) then t[nom] = s end
	end
	return s
end



if heritee("HandlePlayerJumping", 2, 53) then
	note("HandlePlayerJumping")
	function GM:HandlePlayerJumping(ply, velocity, plyTable)
		if not plyTable then plyTable = (PL.GetTable or EN.GetTable)(ply) end

		if (PL.GetMoveType or EN.GetMoveType)(ply) == MOVETYPE_NOCLIP then
			plyTable.m_bJumping = false
			return
		end

		if not plyTable.m_bJumping and not (PL.OnGround or EN.OnGround)(ply) and (PL.WaterLevel or EN.WaterLevel)(ply) <= 0 then
			if not plyTable.m_fGroundTime then
				plyTable.m_fGroundTime = CurTime()
			elseif (CurTime() - plyTable.m_fGroundTime) > 0 and velocity:Length2DSqr() < 0.25 then
				plyTable.m_bJumping = true
				plyTable.m_bFirstJumpFrame = false
				plyTable.m_flJumpStartTime = 0
			end
		end

		if plyTable.m_bJumping then
			if plyTable.m_bFirstJumpFrame then
				plyTable.m_bFirstJumpFrame = false
				local relancer = PL.AnimRestartMainSequence or EN.AnimRestartMainSequence
				relancer(ply)
			end

			if ((PL.WaterLevel or EN.WaterLevel)(ply) >= 2) or ((CurTime() - plyTable.m_flJumpStartTime) > 0.2 and (PL.OnGround or EN.OnGround)(ply)) then
				plyTable.m_bJumping = false
				plyTable.m_fGroundTime = nil
				local relancer = PL.AnimRestartMainSequence or EN.AnimRestartMainSequence
				relancer(ply)
			end

			if plyTable.m_bJumping then
				plyTable.CalcIdeal = ACT_MP_JUMP
				return true
			end
		end

		return false
	end
end



if heritee("HandlePlayerDucking", 55, 69) then
	note("HandlePlayerDucking")
	function GM:HandlePlayerDucking(ply, velocity, plyTable)
		if not plyTable then plyTable = (PL.GetTable or EN.GetTable)(ply) end

		if not (PL.IsFlagSet or EN.IsFlagSet)(ply, FL_ANIMDUCKING) then return false end

		if velocity:Length2DSqr() > 0.25 then
			plyTable.CalcIdeal = ACT_MP_CROUCHWALK
		else
			plyTable.CalcIdeal = ACT_MP_CROUCH_IDLE
		end

		return true
	end
end



if heritee("HandlePlayerNoClipping", 71, 98) then
	note("HandlePlayerNoClipping")
	function GM:HandlePlayerNoClipping(ply, velocity, plyTable)
		if not plyTable then plyTable = (PL.GetTable or EN.GetTable)(ply) end

		if (PL.GetMoveType or EN.GetMoveType)(ply) ~= MOVETYPE_NOCLIP or (PL.InVehicle or EN.InVehicle)(ply) then
			if plyTable.m_bWasNoclipping then
				plyTable.m_bWasNoclipping = nil
				local remettre = PL.AnimResetGestureSlot or EN.AnimResetGestureSlot
				remettre(ply, GESTURE_SLOT_CUSTOM)
				if CLIENT then
					local ik = PL.SetIK or EN.SetIK
					ik(ply, true)
				end
			end

			return
		end

		if not plyTable.m_bWasNoclipping then
			local geste = PL.AnimRestartGesture or EN.AnimRestartGesture
			geste(ply, GESTURE_SLOT_CUSTOM, ACT_GMOD_NOCLIP_LAYER, false)
			if CLIENT then
				local ik = PL.SetIK or EN.SetIK
				ik(ply, false)
			end
		end

		return true
	end
end



if heritee("HandlePlayerVaulting", 100, 111) then
	note("HandlePlayerVaulting")
	function GM:HandlePlayerVaulting(ply, velocity, plyTable)
		if not plyTable then plyTable = (PL.GetTable or EN.GetTable)(ply) end

		if velocity:LengthSqr() < 1000000 then return end
		if (PL.IsOnGround or EN.IsOnGround)(ply) then return end

		plyTable.CalcIdeal = ACT_MP_SWIM

		return true
	end
end



if heritee("HandlePlayerSwimming", 113, 127) then
	note("HandlePlayerSwimming")
	function GM:HandlePlayerSwimming(ply, velocity, plyTable)
		if not plyTable then plyTable = (PL.GetTable or EN.GetTable)(ply) end

		if (PL.WaterLevel or EN.WaterLevel)(ply) < 2 or (PL.IsOnGround or EN.IsOnGround)(ply) then
			plyTable.m_bInSwim = false
			return false
		end

		plyTable.CalcIdeal = ACT_MP_SWIM
		plyTable.m_bInSwim = true

		return true
	end
end



if heritee("HandlePlayerLanding", 129, 137) then
	note("HandlePlayerLanding")
	function GM:HandlePlayerLanding(ply, velocity, WasOnGround)
		if (PL.GetMoveType or EN.GetMoveType)(ply) == MOVETYPE_NOCLIP then return end

		if (PL.IsOnGround or EN.IsOnGround)(ply) and not WasOnGround then
			local geste = PL.AnimRestartGesture or EN.AnimRestartGesture
			geste(ply, GESTURE_SLOT_JUMP, ACT_LAND, true)
		end
	end
end



if heritee("HandlePlayerDriving", 139, 191) then
	note("HandlePlayerDriving")
	function GM:HandlePlayerDriving(ply, plyTable)
		if not plyTable then plyTable = (PL.GetTable or EN.GetTable)(ply) end


		if not (PL.InVehicle or EN.InVehicle)(ply) or not IsValid((PL.GetParent or EN.GetParent)(ply)) then return false end

		local pVehicle = (PL.GetVehicle or EN.GetVehicle)(ply)

		if not pVehicle.HandleAnimation and pVehicle.GetVehicleClass then
			local listEntr = list.GetEntry("Vehicles", pVehicle:GetVehicleClass())
			if listEntr and listEntr.Members and listEntr.Members.HandleAnimation then
				pVehicle.HandleAnimation = listEntr.Members.HandleAnimation
			else
				pVehicle.HandleAnimation = true
			end
		end

		if isfunction(pVehicle.HandleAnimation) then
			local seq = pVehicle:HandleAnimation(ply)
			if seq ~= nil then
				plyTable.CalcSeqOverride = seq
			end
		end

		if plyTable.CalcSeqOverride == -1 then
			local class = pVehicle:GetClass()
			if class == "prop_vehicle_jeep" then
				plyTable.CalcSeqOverride = sequence(ply, "drive_jeep")
			elseif class == "prop_vehicle_airboat" then
				plyTable.CalcSeqOverride = sequence(ply, "drive_airboat")
			elseif class == "prop_vehicle_prisoner_pod" and pVehicle:GetModel() == "models/vehicles/prisoner_pod_inner.mdl" then

				plyTable.CalcSeqOverride = sequence(ply, "drive_pd")
			else
				plyTable.CalcSeqOverride = sequence(ply, "sit_rollercoaster")
			end
		end

		local use_anims = (plyTable.CalcSeqOverride == sequence(ply, "sit_rollercoaster") or plyTable.CalcSeqOverride == sequence(ply, "sit"))
		if use_anims and (PL.GetAllowWeaponsInVehicle or EN.GetAllowWeaponsInVehicle)(ply) and IsValid((PL.GetActiveWeapon or EN.GetActiveWeapon)(ply)) then
			local holdtype = (PL.GetActiveWeapon or EN.GetActiveWeapon)(ply):GetHoldType()
			if holdtype == "smg" then holdtype = "smg1" end

			local seqid = sequence(ply, "sit_" .. holdtype)
			if seqid ~= -1 then
				plyTable.CalcSeqOverride = seqid
			end
		end

		return true
	end
end



local HAUT = Vector(0, 0, 1)
if heritee("UpdateAnimation", 197, 252) then
	note("UpdateAnimation")
	function GM:UpdateAnimation(ply, velocity, maxseqgroundspeed)
		local len = velocity:Length()
		local movement = 1.0

		if len > 0.2 then
			movement = (len / maxseqgroundspeed)
		end

		local rate = math.min(movement, 2)


		if (PL.WaterLevel or EN.WaterLevel)(ply) >= 2 then
			rate = math.max(rate, 0.5)
		elseif not (PL.IsOnGround or EN.IsOnGround)(ply) and len >= 1000 then
			rate = 0.1
		end

		local vitesse = PL.SetPlaybackRate or EN.SetPlaybackRate
		vitesse(ply, rate)

		if (PL.InVehicle or EN.InVehicle)(ply) then



			local Vehicle = (PL.GetVehicle or EN.GetVehicle)(ply)
			local Velocity = Vehicle:GetVelocity()
			local fwd = Vehicle:GetUp()
			local dp = fwd:Dot(HAUT)
			local pose = PL.SetPoseParameter or EN.SetPoseParameter
			pose(ply, "vertical_velocity", (dp < 0 and dp or 0) + fwd:Dot(Velocity) * 0.005)


			local steer = Vehicle:GetPoseParameter("vehicle_steer")

			if Vehicle:GetClass() == "prop_vehicle_prisoner_pod" then


				steer = 0.5


				pose = PL.SetPoseParameter or EN.SetPoseParameter
				pose(ply, "aim_yaw", math.NormalizeAngle((PL.GetAimVector or EN.GetAimVector)(ply):Angle().y - Vehicle:GetAngles().y - 90))
			end


			if CLIENT then steer = steer * 2 - 1 end
			pose = PL.SetPoseParameter or EN.SetPoseParameter
			pose(ply, "vehicle_steer", steer)
		end

		GAMEMODE:GrabEarAnimation(ply)


		if CLIENT then
			GAMEMODE:MouthMoveAnimation(ply)
		end
	end
end



if heritee("GrabEarAnimation", 258, 280) then
	note("GrabEarAnimation")
	function GM:GrabEarAnimation(ply, plyTable)
		if not plyTable then plyTable = (PL.GetTable or EN.GetTable)(ply) end

		plyTable.ChatGestureWeight = plyTable.ChatGestureWeight or 0


		if (PL.IsPlayingTaunt or EN.IsPlayingTaunt)(ply) then return end

		if (PL.IsTyping or EN.IsTyping)(ply) then
			plyTable.ChatGestureWeight = math.Approach(plyTable.ChatGestureWeight, 1, FrameTime() * 5.0)
		else
			plyTable.ChatGestureWeight = math.Approach(plyTable.ChatGestureWeight, 0, FrameTime() * 5.0)
		end

		if plyTable.ChatGestureWeight > 0 then
			local geste = PL.AnimRestartGesture or EN.AnimRestartGesture
			geste(ply, GESTURE_SLOT_VCD, ACT_GMOD_IN_CHAT, true)
			local poids = PL.AnimSetGestureWeight or EN.AnimSetGestureWeight
			poids(ply, GESTURE_SLOT_VCD, plyTable.ChatGestureWeight)
		end
	end
end



if heritee("CalcMainActivity", 305, 330) then
	note("CalcMainActivity")
	function GM:CalcMainActivity(ply, velocity)
		local plyTable = (PL.GetTable or EN.GetTable)(ply)
		plyTable.CalcIdeal = ACT_MP_STAND_IDLE
		plyTable.CalcSeqOverride = -1

		self:HandlePlayerLanding(ply, velocity, plyTable.m_bWasOnGround)

		if not (self:HandlePlayerNoClipping(ply, velocity, plyTable) or
			self:HandlePlayerDriving(ply, plyTable) or
			self:HandlePlayerVaulting(ply, velocity, plyTable) or
			self:HandlePlayerJumping(ply, velocity, plyTable) or
			self:HandlePlayerSwimming(ply, velocity, plyTable) or
			self:HandlePlayerDucking(ply, velocity, plyTable)) then

			local len2d = velocity:Length2DSqr()
			if len2d > 22500 then plyTable.CalcIdeal = ACT_MP_RUN elseif len2d > 0.25 then plyTable.CalcIdeal = ACT_MP_WALK end
		end

		plyTable.m_bWasOnGround = (PL.IsOnGround or EN.IsOnGround)(ply)
		plyTable.m_bWasNoclipping = ((PL.GetMoveType or EN.GetMoveType)(ply) == MOVETYPE_NOCLIP and not (PL.InVehicle or EN.InVehicle)(ply))

		return plyTable.CalcIdeal, plyTable.CalcSeqOverride
	end
end



local IdleActivity = ACT_HL2MP_IDLE
local IdleActivityTranslate = {}
IdleActivityTranslate[ACT_MP_STAND_IDLE]                 = IdleActivity
IdleActivityTranslate[ACT_MP_WALK]                       = IdleActivity + 1
IdleActivityTranslate[ACT_MP_RUN]                        = IdleActivity + 2
IdleActivityTranslate[ACT_MP_CROUCH_IDLE]                = IdleActivity + 3
IdleActivityTranslate[ACT_MP_CROUCHWALK]                 = IdleActivity + 4
IdleActivityTranslate[ACT_MP_ATTACK_STAND_PRIMARYFIRE]   = IdleActivity + 5
IdleActivityTranslate[ACT_MP_ATTACK_CROUCH_PRIMARYFIRE]  = IdleActivity + 5
IdleActivityTranslate[ACT_MP_RELOAD_STAND]               = IdleActivity + 6
IdleActivityTranslate[ACT_MP_RELOAD_CROUCH]              = IdleActivity + 6
IdleActivityTranslate[ACT_MP_JUMP]                       = ACT_HL2MP_JUMP_SLAM
IdleActivityTranslate[ACT_MP_SWIM]                       = IdleActivity + 9
IdleActivityTranslate[ACT_LAND]                          = ACT_LAND

if heritee("TranslateActivity", 348, 359) then
	note("TranslateActivity")

	function GM:TranslateActivity(ply, act)
		local newact = (PL.TranslateWeaponActivity or EN.TranslateWeaponActivity)(ply, act)


		if act == newact then
			return IdleActivityTranslate[act]
		end

		return newact
	end
end

