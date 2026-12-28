-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/montures/client/cl_model.lua
local GAIT_RATE = 4
local BOUNDS_PADDING = Vector(200, 200, 200)

local function SetPadded(ply, bPadded)
	if (ply.AerisMountPadded or false) == bPadded then return end

	ply.AerisMountPadded = bPadded
	local vMins, vMaxs = ply:GetModelRenderBounds()
	local vPadding = bPadded and BOUNDS_PADDING or vector_origin
	ply:SetRenderBounds(vMins - vPadding, vMaxs + vPadding)
end

local function SetHidden(ply, bHidden)
	if (ply.AerisMountHidden or false) == bHidden then return end

	ply.AerisMountHidden = bHidden
	ply:SetNoDraw(bHidden)
end

local function GetBone(pPokemon, sBone)
	local iBone = sBone and pPokemon:LookupBone(sBone)

	return iBone and pPokemon:GetBoneMatrix(iBone)
end

local function UpdatePose(pPokemon, tMount)
	pPokemon.AerisMountFrame = FrameNumber()

	local flGait = math.min(pPokemon:GetVelocity():Length2D() / tMount.sprint, 1)
	pPokemon.AerisMountGait = Lerp(math.min(FrameTime() * GAIT_RATE, 1), pPokemon.AerisMountGait or 0, flGait)

	local bPosed = Aeris.Fight:ApplyFlyTilt(pPokemon) or Aeris.Waves and Aeris.Waves.PoseSwimmer(pPokemon)
	if not bPosed then pPokemon:SetupBones() end
	pPokemon:SetRenderOrigin(nil)

	pPokemon.AerisMountSeat = GetBone(pPokemon, tMount.bone)
	pPokemon.AerisMountGrip = GetBone(pPokemon, tMount.gripBone)
	if Aeris.Waves then Aeris.Waves.ResetSwimmer(pPokemon) end
end

function Aeris.Montures:GetSeat(pPokemon, tMount)
	local mBone = pPokemon.AerisMountSeat
	if not mBone then return end

	local angBone = mBone:GetAngles()
	local vSeat = tMount.seat * pPokemon:GetModelScale()

	return LocalToWorld(vSeat, angle_zero, mBone:GetTranslation(), angBone), angBone
end

function Aeris.Montures:GetModel(ply)
	local pPokemon = self:GetPokemon(ply)
	if not pPokemon or pPokemon:IsDormant() then return end

	if pPokemon.AerisMountFrame ~= FrameNumber() then
		UpdatePose(pPokemon, self:GetPokemonMount(pPokemon))
	end

	return pPokemon
end

hook.Add("PreDrawOpaqueRenderables", "Aeris.Montures:Place", function()
	local pLocal = LocalPlayer()
	local bFirstPerson = pLocal:ShouldDrawLocalPlayer() == false

	for _, ply in player.Iterator() do
		local bRiding = Aeris.Montures:GetMount(ply) ~= nil
		SetPadded(ply, bRiding or ply ~= pLocal and Aeris.Montures:GetRider(ply) ~= nil)
		SetHidden(ply, bRiding and bFirstPerson and Aeris.Montures:GetPokemon(ply) == pLocal)
		if bRiding then Aeris.Montures:GetModel(ply) end
	end
end)

