-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attack_debug.lua
Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Debug = Aeris.Fight.Debug or {}

local Debug = Aeris.Fight.Debug
local SHAPE_SPHERE = 1
local SHAPE_CONE = 2
local SHAPE_CYLINDER = 3

local tTypeColors = {
	psychic = Color(200, 80, 255, 180),
	dark = Color(90, 30, 140, 180),
	ghost = Color(110, 70, 160, 180),
	air = Color(180, 220, 255, 180),
	water = Color(60, 140, 255, 180),
	fire = Color(255, 120, 40, 180),
	ice = Color(140, 220, 255, 180),
	electrik = Color(255, 230, 60, 180),
	poison = Color(140, 60, 200, 180),
	ground = Color(160, 120, 60, 180),
	fight = Color(255, 80, 80, 180),
	fairy = Color(255, 150, 200, 180),
	rock = Color(150, 140, 120, 180),
	insect = Color(120, 180, 60, 180),
	neutral = Color(220, 220, 220, 180),
}

function Debug.GetTypeColor(sType)
	return tTypeColors[sType] or tTypeColors.neutral
end

function Debug.BuildShapesFromAttack(pPlayer, tAttack)
	if not IsValid(pPlayer) or not tAttack then return {} end

	local tShapes = {}
	local vPos = pPlayer:GetPos()
	local vForward = pPlayer:GetAimVector()
	local cColor = Debug.GetTypeColor(tAttack.Type)
	local nDuration = math.max(tAttack.Duration or 0, tAttack.AttackDuration or 1, 3)

	if tAttack.Radius and tAttack.Radius > 0 and not tAttack.DebugSkipRadius then
		tShapes[#tShapes + 1] = {
			type = "sphere",
			pos = vPos,
			radius = tAttack.Radius,
			duration = nDuration,
			color = cColor,
		}
	end

	local nRange = tAttack.Range or tAttack.Distance
	if nRange and nRange > 0 then
		tShapes[#tShapes + 1] = {
			type = "cone",
			pos = pPlayer:EyePos(),
			forward = vForward,
			distance = nRange,
			angle = tAttack.AngleRange or 45,
			duration = nDuration,
			color = cColor,
		}
	end

	if tAttack.PlaceRadius and tAttack.PlaceRadius > 0 then
		local tTrace = pPlayer:GetEyeTrace()
		local vTarget = tTrace.HitPos
		local nDist = vTarget:Distance(vPos)

		if nDist > tAttack.PlaceRadius then
			vTarget = vPos + (vTarget - vPos):GetNormalized() * tAttack.PlaceRadius
		end

		tShapes[#tShapes + 1] = {
			type = "sphere",
			pos = vTarget,
			radius = tAttack.Radius or 120,
			duration = nDuration,
			color = cColor,
		}
	end

	return tShapes
end

if SERVER then
	util.AddNetworkString("Aeris.Fight:AttackDebugToggle")
	util.AddNetworkString("Aeris.Fight:AttackDebugShapes")

	local function WriteShape(tShape)
		local sType = tShape.type or "sphere"
		local nType = SHAPE_SPHERE
		if sType == "cone" then
			nType = SHAPE_CONE
		elseif sType == "cylinder" then
			nType = SHAPE_CYLINDER
		end

		net.WriteUInt(nType, 3)
		net.WriteVector(tShape.pos or vector_origin)
		net.WriteFloat(tShape.radius or 0)
		net.WriteVector(tShape.forward or Vector(1, 0, 0))
		net.WriteFloat(tShape.distance or 0)
		net.WriteFloat(tShape.angle or 45)
		net.WriteFloat(tShape.duration or 4)
		net.WriteColor(tShape.color or tTypeColors.neutral)
		net.WriteString(tShape.label or "")
	end

	local function SendShapes(pPlayer, tShapes)
		if not IsValid(pPlayer) or not pPlayer.AerisFightAttackDebug then return end
		if not tShapes or #tShapes == 0 then return end

		net.Start("Aeris.Fight:AttackDebugShapes")
			net.WriteUInt(#tShapes, 8)
			for _, tShape in ipairs(tShapes) do
				WriteShape(tShape)
			end
		net.Send(pPlayer)
	end

	function Debug.SetEnabled(pPlayer, bEnabled)
		if not IsValid(pPlayer) then return end
		pPlayer.AerisFightAttackDebug = bEnabled == true
	end

	function Debug.IsEnabled(pPlayer)
		return IsValid(pPlayer) and pPlayer.AerisFightAttackDebug == true
	end

	function Debug.AddShape(pPlayer, tShape)
		if not Debug.IsEnabled(pPlayer) or not tShape then return end
		SendShapes(pPlayer, {tShape})
	end

	function Debug.OnAttackLaunch(pPlayer, tAttack, tExtraShapes)
		if not Debug.IsEnabled(pPlayer) then return end

		local tShapes = Debug.BuildShapesFromAttack(pPlayer, tAttack)
		if tExtraShapes then
			for _, tShape in ipairs(tExtraShapes) do
				tShapes[#tShapes + 1] = tShape
			end
		end

		SendShapes(pPlayer, tShapes)
	end

	net.Receive("Aeris.Fight:AttackDebugToggle", function(_, pPlayer)
		if not IsValid(pPlayer) then return end
		Debug.SetEnabled(pPlayer, net.ReadBool())
	end)
end

if CLIENT then
	Debug.Enabled = false
	Debug.Shapes = Debug.Shapes or {}

	local function AddClientShape(tShape)
		tShape.endTime = CurTime() + (tShape.duration or 4)
		Debug.Shapes[#Debug.Shapes + 1] = tShape
	end

	local function ReadShape()
		local nType = net.ReadUInt(3)
		local sType = "sphere"
		if nType == SHAPE_CONE then
			sType = "cone"
		elseif nType == SHAPE_CYLINDER then
			sType = "cylinder"
		end

		return {
			type = sType,
			pos = net.ReadVector(),
			radius = net.ReadFloat(),
			forward = net.ReadVector(),
			distance = net.ReadFloat(),
			angle = net.ReadFloat(),
			duration = net.ReadFloat(),
			color = net.ReadColor(),
			label = net.ReadString(),
		}
	end

	function Debug.SetEnabled(bEnabled)
		Debug.Enabled = bEnabled == true

		net.Start("Aeris.Fight:AttackDebugToggle")
			net.WriteBool(Debug.Enabled)
		net.SendToServer()

		local sState = Debug.Enabled and "activé" or "désactivé"
		chat.AddText(Color(120, 200, 255), "[Aeris.Fight] ", color_white, "Mode debug attaques " .. sState)
	end

	net.Receive("Aeris.Fight:AttackDebugShapes", function()
		if not Debug.Enabled then return end

		local nCount = net.ReadUInt(8)
		for _ = 1, nCount do
			AddClientShape(ReadShape())
		end
	end)

	local function DrawCone(vOrigin, vForward, nDistance, nHalfAngleDeg, cColor)
		local nSegments = 24
		local nRadStep = (math.pi * 2) / nSegments
		local vUp = math.abs(vForward.z) > 0.95 and Vector(0, 1, 0) or Vector(0, 0, 1)
		local vRight = vForward:Cross(vUp):GetNormalized()
		vUp = vRight:Cross(vForward):GetNormalized()
		local nTan = math.tan(math.rad(nHalfAngleDeg))

		render.DrawLine(vOrigin, vOrigin + vForward * nDistance, cColor, true)

		local vLast
		for iSegment = 0, nSegments do
			local nAngle = iSegment * nRadStep
			local vDir = (vForward + vRight * math.cos(nAngle) * nTan + vUp * math.sin(nAngle) * nTan)
			vDir:Normalize()
			local vEnd = vOrigin + vDir * nDistance

			render.DrawLine(vOrigin, vEnd, cColor, true)

			if vLast then
				render.DrawLine(vLast, vEnd, cColor, true)
			end

			vLast = vEnd
		end
	end

	hook.Add("PostDrawTranslucentRenderables", "Aeris.Fight:AttackDebugDraw", function()
		if not Debug.Enabled or #Debug.Shapes == 0 then return end

		local nNow = CurTime()
		render.SetColorMaterial()

		for iIndex = #Debug.Shapes, 1, -1 do
			local tShape = Debug.Shapes[iIndex]
			if nNow >= tShape.endTime then
				table.remove(Debug.Shapes, iIndex)
				continue
			end

			local cColor = tShape.color or tTypeColors.neutral
			local nAlphaPulse = 0.65 + 0.35 * math.sin(nNow * 6)
			local cDraw = Color(cColor.r, cColor.g, cColor.b, cColor.a * nAlphaPulse)

			if tShape.type == "cone" then
				DrawCone(tShape.pos, tShape.forward, tShape.distance, tShape.angle, cDraw)
			elseif tShape.type == "cylinder" then
				render.DrawWireframeSphere(tShape.pos, tShape.radius, 20, 12, cDraw, true)
			else
				render.DrawSphere(tShape.pos, tShape.radius, 24, 24, cDraw)
				render.DrawWireframeSphere(tShape.pos, tShape.radius, 16, 16, Color(255, 255, 255, cDraw.a * 0.6), true)
			end
		end
	end)

	concommand.Add("aeris_fight_attack_debug", function()
		Debug.SetEnabled(not Debug.Enabled)
	end)
end

