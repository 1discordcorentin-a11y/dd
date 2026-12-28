-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/dark/foudre_enfer.lua
local ATTACK = {}

ATTACK.ID = "foudre_enfer"
ATTACK.Name = "Cataclysme"
ATTACK.Description = "Une foudre des enfers qui s'abat sur la zone ciblée"
ATTACK.Type = "dark"
ATTACK.Icon = "aeris/attacks/dark/dark4.png"
ATTACK.Cooldown = 10
ATTACK.AttackDuration = 1
ATTACK.WaitingAttack = true

ATTACK.Damage = 53
ATTACK.Radius = 140
ATTACK.PlaceRadius = 2400
ATTACK.FlashRadius = 900
ATTACK.MapHeight = 1400
ATTACK.MapFov = 120
ATTACK.ParticleLaser = "[9]_effffffff"
ATTACK.HitFlashDuration = 1.4
ATTACK.HitFlashRate = 14
ATTACK.FlashKeys = {
	{t = 0, brightness = 0, contrast = 1, colour = 1, inv = 0},
	{t = 0.08, brightness = 0.55, contrast = 1.4, colour = 0.2, inv = 0},
	{t = 0.18, brightness = 0.9, contrast = 2.2, colour = 0, inv = 0},
	{t = 0.35, brightness = 0.35, contrast = 1.3, colour = 0.55, inv = 0},
	{t = 0.7, brightness = 0, contrast = 1, colour = 1, inv = 0},
	{t = 1.4, brightness = 0, contrast = 1, colour = 1, inv = 0}
}

local NET_OPEN = "Aeris.Fight:FoudreEnfer.Open"
local NET_CONFIRM = "Aeris.Fight:FoudreEnfer.Confirm"
local NET_CANCEL = "Aeris.Fight:FoudreEnfer.Cancel"
local NET_STRIKE = "Aeris.Fight:FoudreEnfer.Strike"

if SERVER then
	util.AddNetworkString(NET_OPEN)
	util.AddNetworkString(NET_CONFIRM)
	util.AddNetworkString(NET_CANCEL)
	util.AddNetworkString(NET_STRIKE)
end

local function SnapToGround(vPos, tFilter)
	local tTrace = util.TraceLine({
		start = vPos + Vector(0, 0, 96),
		endpos = vPos - Vector(0, 0, 768),
		filter = tFilter,
		mask = MASK_SOLID_BRUSHONLY
	})

	if tTrace.Hit then
		return tTrace.HitPos
	end

	return vPos
end

local function ClampPlacePos(pPlayer, vTarget)
	local vPlayer = pPlayer:GetPos()
	local nMax = ATTACK.PlaceRadius
	local vFlat = Vector(vTarget.x, vTarget.y, vPlayer.z)

	if vFlat:Distance(vPlayer) > nMax then
		local vDir = (vFlat - vPlayer):GetNormalized()
		vFlat = vPlayer + vDir * nMax
	end

	return SnapToGround(vFlat, pPlayer)
end

local function ClearTargeting(pPlayer)
	if not IsValid(pPlayer) then return end

	pPlayer.AerisWaitingAttack = nil
	pPlayer.AerisFoudreEnferTargeting = nil
end

local function StrikeAt(pPlayer, vPos)
	if not IsValid(pPlayer) or not pPlayer:Alive() then return end

	vPos = ClampPlacePos(pPlayer, vPos)
	ClearTargeting(pPlayer)

	Aeris.Fight:PlayPokemonAnimation(pPlayer, "attack_ar1")

	PrecacheParticleSystem(ATTACK.ParticleLaser)
	ParticleEffect(ATTACK.ParticleLaser, vPos + Vector(0, 0, 4), angle_zero)
	Aeris.Fight.PlaySound(vPos, Aeris.Fight.Sounds.DarkLaser, true, 1, math.random(92, 108))
	Aeris.Fight.PlaySound(vPos, Aeris.Fight.Sounds.DarkLaserImpact, true, 1, math.random(94, 106))

	local tHit = {}
	for _, ent in ipairs(ents.FindInSphere(vPos, ATTACK.Radius)) do
		if not IsValid(ent) or not Aeris.Fight.IsTarget(ent) or not ent:Alive() or Aeris.Fight.IsFriendly(pPlayer, ent) then continue end
		if #tHit >= 15 then break end

		local dmg = DamageInfo()
		dmg:SetDamage(ATTACK.Damage)
		dmg:SetAttacker(pPlayer)
		dmg:SetInflictor(pPlayer)
		dmg:SetDamageType(DAMAGE_ORANGE)
		dmg:SetDamagePosition(ent:GetPos())
		ent:TakeDamageInfo(dmg)

		tHit[#tHit + 1] = ent
	end

	local tFlashReceivers = {}
	local nFlashRadiusSqr = ATTACK.FlashRadius * ATTACK.FlashRadius
	for _, pOther in ipairs(player.GetAll()) do
		if pOther ~= pPlayer and Aeris.Fight.IsStaffOnDuty(pOther) then continue end

		if IsValid(pOther) and pOther:Alive() and pOther:GetPos():DistToSqr(vPos) <= nFlashRadiusSqr then
			tFlashReceivers[#tFlashReceivers + 1] = pOther
		end
	end

	if #tFlashReceivers > 0 then
		net.Start(NET_STRIKE)
			net.WriteVector(vPos)
			net.WriteUInt(#tHit, 4)
			for i = 1, #tHit do
				net.WriteEntity(tHit[i])
			end
		net.Send(tFlashReceivers)
	end

	Aeris.Fight:StartCooldown(pPlayer, ATTACK.ID, ATTACK.Cooldown)
	Aeris.Fight:SetPlayerInPVP(pPlayer, true)
end

ATTACK.OnLaunch = function(pPlayer)
	if not SERVER then return false end
	if not IsValid(pPlayer) or not pPlayer:Alive() then return false end

	if pPlayer.AerisFoudreEnferTargeting then
		ClearTargeting(pPlayer)
		net.Start(NET_CANCEL)
		net.Send(pPlayer)

		return false, true
	end

	pPlayer.AerisWaitingAttack = ATTACK.ID
	pPlayer.AerisFoudreEnferTargeting = true
	pPlayer.AerisFoudreEnferNextConfirm = 0

	Aeris.Fight.PlaySound(pPlayer, Aeris.Fight.Sounds.DarkCast, true, 0.95, math.random(96, 104))

	net.Start(NET_OPEN)
		net.WriteFloat(ATTACK.PlaceRadius)
		net.WriteFloat(ATTACK.MapHeight)
		net.WriteFloat(ATTACK.MapFov)
	net.Send(pPlayer)

	return false
end

if SERVER then
	net.Receive(NET_CONFIRM, function(_, pPlayer)
		if pPlayer.AerisWaitingAttack ~= ATTACK.ID then return end
		if not pPlayer.AerisFoudreEnferTargeting then return end

		if not Aeris.Fight:IsAbleToAttack(pPlayer) then
			ClearTargeting(pPlayer)
			return
		end

		local nNow = CurTime()
		if nNow < (pPlayer.AerisFoudreEnferNextConfirm or 0) then return end
		pPlayer.AerisFoudreEnferNextConfirm = nNow + 0.35

		local vPos = net.ReadVector()
		if not isvector(vPos) then return end
		if vPos.x ~= vPos.x or vPos.y ~= vPos.y or vPos.z ~= vPos.z then return end

		local nDist = pPlayer:GetPos():Distance(Vector(vPos.x, vPos.y, pPlayer:GetPos().z))
		if nDist > ATTACK.PlaceRadius + 80 then return end

		StrikeAt(pPlayer, vPos)
	end)

	net.Receive(NET_CANCEL, function(_, pPlayer)
		if not IsValid(pPlayer) then return end
		if pPlayer.AerisWaitingAttack ~= ATTACK.ID then return end

		ClearTargeting(pPlayer)
	end)

	hook.Add("Aeris.Fight:ClearEffects", "Aeris.Fight:FoudreEnfer", function(pPlayer)
		if not pPlayer.AerisFoudreEnferTargeting then return end

		ClearTargeting(pPlayer)
		net.Start(NET_CANCEL)
		net.Send(pPlayer)
	end)

	hook.Add("PlayerDisconnected", "Aeris.Fight:FoudreEnfer", ClearTargeting)
end

if CLIENT then
	local TEX_SIZE = 512
	local rtMap = GetRenderTarget("Aeris_Fight_FoudreEnferMap", TEX_SIZE, TEX_SIZE)
	local matMap = CreateMaterial("Aeris_Fight_FoudreEnferMapMat", "UnlitGeneric", {
		["$basetexture"] = rtMap:GetName(),
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1
	})

	local tMap = {
		active = false,
		placeRadius = ATTACK.PlaceRadius,
		mapHeight = ATTACK.MapHeight,
		mapFov = ATTACK.MapFov,
		yaw = 0,
		origin = vector_origin,
		cursor = nil
	}

	local tFlash = {
		start = 0,
		victims = {}
	}

	local nNextMapRT = 0
	local MAP_RT_INTERVAL = 1 / 30
	local FLASH_RADIUS_SQR = ATTACK.FlashRadius * ATTACK.FlashRadius

	local sPokemonIcon = "aeris/scoreboard/pokemon.png"
	local sTrainerIcon = "aeris/scoreboard/trainer.png"
	local sViewIcon = "aeris/minimap/view.png"
	local cPlayerDot = Color(222, 205, 181)
	local cTrainerIcon = Color(228, 53, 46)
	local cPokemonIcon = Color(27, 106, 248)
	local cViewIcon = Color(215, 125, 100)

	local mHitWhite

	local function GetHitWhiteMaterial()
		if mHitWhite and not mHitWhite:IsError() then
			return mHitWhite
		end

		mHitWhite = CreateMaterial("AerisFightFoudreEnferWhite", "UnlitGeneric", {
			["$basetexture"] = "color/white",
			["$model"] = 1,
			["$vertexcolor"] = 1
		})

		if not mHitWhite or mHitWhite:IsError() then
			mHitWhite = Material("models/debug/debugwhite")
		end

		return mHitWhite
	end

	local function GetFlashModify(nElapsed)
		local tKeys = ATTACK.FlashKeys
		local tLast = tKeys[#tKeys]
		if nElapsed < 0 or nElapsed > tLast.t then return end

		local tFrom = tKeys[1]
		local tTo = tLast

		for i = 1, #tKeys - 1 do
			if nElapsed >= tKeys[i].t and nElapsed <= tKeys[i + 1].t then
				tFrom = tKeys[i]
				tTo = tKeys[i + 1]
				break
			end
		end

		local nSpan = math.max(tTo.t - tFrom.t, 0.0001)
		local nF = math.Clamp((nElapsed - tFrom.t) / nSpan, 0, 1)

		return {
			["$pp_colour_addr"] = 0,
			["$pp_colour_addg"] = 0,
			["$pp_colour_addb"] = 0,
			["$pp_colour_brightness"] = Lerp(nF, tFrom.brightness, tTo.brightness),
			["$pp_colour_contrast"] = Lerp(nF, tFrom.contrast, tTo.contrast),
			["$pp_colour_colour"] = Lerp(nF, tFrom.colour, tTo.colour),
			["$pp_colour_mulr"] = 0,
			["$pp_colour_mulg"] = 0,
			["$pp_colour_mulb"] = 0,
			["$pp_colour_inv"] = Lerp(nF, tFrom.inv, tTo.inv)
		}
	end

	local function GetViewRadius()
		return tMap.mapHeight * math.tan(math.rad(tMap.mapFov * 0.5))
	end

	local function WorldToMap(vWorldPos, nMapRadius)
		local nViewRadius = GetViewRadius()
		if nViewRadius <= 0 then return 0, 0 end

		local vDelta = Vector(vWorldPos.x - tMap.origin.x, vWorldPos.y - tMap.origin.y, 0)
		local aYaw = Angle(0, tMap.yaw, 0)
		local nScale = nMapRadius / nViewRadius

		return vDelta:Dot(aYaw:Right()) * nScale, -vDelta:Dot(aYaw:Forward()) * nScale
	end

	local function MapToWorld(nPX, nPY, nMapRadius)
		local nViewRadius = GetViewRadius()
		local nScale = nMapRadius / nViewRadius
		local aYaw = Angle(0, tMap.yaw, 0)
		local vDelta = aYaw:Right() * (nPX / nScale) - aYaw:Forward() * (nPY / nScale)

		return SnapToGround(tMap.origin + vDelta, LocalPlayer())
	end

	local function CloseMap(bNotifyServer)
		if not tMap.active then return end

		tMap.active = false
		tMap.cursor = nil
		gui.EnableScreenClicker(false)

		if bNotifyServer then
			net.Start(NET_CANCEL)
			net.SendToServer()
		end
	end

	local function ConfirmCursor()
		if not tMap.active or not tMap.cursor then return end

		local vPos = tMap.cursor
		CloseMap(false)

		net.Start(NET_CONFIRM)
			net.WriteVector(vPos)
		net.SendToServer()
	end

	local function UpdateMapRT()
		local pLocal = LocalPlayer()
		if not IsValid(pLocal) then return end

		local tView = {
			origin = tMap.origin + Vector(0, 0, tMap.mapHeight),
			angles = Angle(90, tMap.yaw, 0),
			x = 0,
			y = 0,
			w = TEX_SIZE,
			h = TEX_SIZE,
			fov = tMap.mapFov,
			drawviewmodel = false,
			drawhud = false,
			drawmonitors = false,
			drawviewer = false,
			dopostprocess = false,
			bloom = false
		}

		local bNoDraw = pLocal:GetNoDraw()

		render.PushRenderTarget(rtMap)
		render.Clear(0, 0, 0, 255, true, true)
		pLocal:SetNoDraw(true)
		render.RenderView(tView)
		pLocal:SetNoDraw(bNoDraw)
		render.PopRenderTarget()
	end

	local function GetMapLayout()
		local nSize = math.min(ScrW(), ScrH()) * 0.62
		local nX = (ScrW() - nSize) * 0.5
		local nY = (ScrH() - nSize) * 0.5

		return nX, nY, nSize, nSize * 0.5
	end

	local function CursorFromMouse(nMX, nMY)
		local nX, nY, nSize, nRadius = GetMapLayout()
		local nCX = nX + nRadius
		local nCY = nY + nRadius
		local nPX = nMX - nCX
		local nPY = nMY - nCY

		if math.sqrt(nPX * nPX + nPY * nPY) > nRadius then
			return
		end

		local vWorld = MapToWorld(nPX, nPY, nRadius)
		local vPlayer = LocalPlayer():GetPos()
		local vFlat = Vector(vWorld.x, vWorld.y, vPlayer.z)

		if vFlat:Distance(vPlayer) > tMap.placeRadius then
			local vDir = (vFlat - vPlayer):GetNormalized()
			vWorld = SnapToGround(vPlayer + vDir * tMap.placeRadius, LocalPlayer())
		end

		return vWorld
	end

	net.Receive(NET_OPEN, function()
		local pLocal = LocalPlayer()
		if not IsValid(pLocal) then return end

		tMap.placeRadius = net.ReadFloat()
		tMap.mapHeight = net.ReadFloat()
		tMap.mapFov = net.ReadFloat()
		tMap.origin = pLocal:GetPos()
		tMap.yaw = pLocal:EyeAngles().y
		tMap.cursor = SnapToGround(tMap.origin, pLocal)
		tMap.active = true

		gui.EnableScreenClicker(true)
		UpdateMapRT()
	end)

	net.Receive(NET_CANCEL, function()
		CloseMap(false)
	end)

	net.Receive(NET_STRIKE, function()
		local vPos = net.ReadVector()
		local nCount = net.ReadUInt(4)
		local tVictims = {}

		for _ = 1, nCount do
			local pVictim = net.ReadEntity()
			if IsValid(pVictim) then
				tVictims[pVictim] = true
			end
		end

		tFlash.start = CurTime()
		tFlash.victims = tVictims
		tFlash.origin = vPos
	end)

	hook.Add("Think", "Aeris.Fight:FoudreEnfer", function()
		if not tMap.active then return end

		local pLocal = LocalPlayer()
		if not IsValid(pLocal) or not pLocal:Alive() then
			CloseMap(true)

			return
		end

		tMap.cursor = CursorFromMouse(gui.MouseX(), gui.MouseY()) or tMap.cursor

		local nNow = CurTime()
		if nNow >= nNextMapRT then
			nNextMapRT = nNow + MAP_RT_INTERVAL
			UpdateMapRT()
		end
	end)

	hook.Add("CreateMove", "Aeris.Fight:FoudreEnfer", function(tCmd)
		if not tMap.active then return end

		tCmd:SetForwardMove(0)
		tCmd:SetSideMove(0)
		tCmd:SetUpMove(0)
		tCmd:RemoveKey(IN_JUMP)
		tCmd:RemoveKey(IN_DUCK)
		tCmd:RemoveKey(IN_SPEED)
		tCmd:RemoveKey(IN_ATTACK)
		tCmd:RemoveKey(IN_ATTACK2)
	end)

	hook.Add("PlayerButtonDown", "Aeris.Fight:FoudreEnfer", function(_, nButton)
		if not tMap.active then return end

		if nButton == KEY_ESCAPE or nButton == MOUSE_RIGHT then
			CloseMap(true)

			return true
		end

		if nButton == MOUSE_LEFT then
			tMap.cursor = CursorFromMouse(gui.MouseX(), gui.MouseY()) or tMap.cursor
			ConfirmCursor()

			return true
		end
	end)

	hook.Add("PrePlayerDraw", "Aeris.Fight:FoudreEnfer", function(pPlayer)
		if (CurTime() - (tFlash.start or 0)) > ATTACK.HitFlashDuration then return end
		if not tFlash.victims[pPlayer] then return end
		if (CurTime() * ATTACK.HitFlashRate) % 1 >= 0.5 then return end

		render.MaterialOverride(GetHitWhiteMaterial())
		render.SetColorModulation(1, 1, 1)
		render.SuppressEngineLighting(true)
	end)

	hook.Add("PostPlayerDraw", "Aeris.Fight:FoudreEnfer", function(pPlayer)
		if not tFlash.victims[pPlayer] then return end

		render.MaterialOverride()
		render.SetColorModulation(1, 1, 1)
		render.SuppressEngineLighting(false)
	end)

	local function IsFlashViewer()
		if (tFlash.start or 0) <= 0 then return false end
		if not tFlash.origin then return false end

		local pLocal = LocalPlayer()
		if not IsValid(pLocal) then return false end

		return pLocal:GetPos():DistToSqr(tFlash.origin) <= FLASH_RADIUS_SQR
	end

	hook.Add("RenderScreenspaceEffects", "Aeris.Fight:FoudreEnfer", function()
		local nElapsed = CurTime() - (tFlash.start or 0)
		if nElapsed < 0 or nElapsed > ATTACK.HitFlashDuration then return end
		if not IsFlashViewer() then return end

		local tModify = GetFlashModify(nElapsed)
		if tModify then
			DrawColorModify(tModify)
		end
	end)

	hook.Add("PostDrawHUD", "Aeris.Fight:FoudreEnfer.Flash", function()
		local nElapsed = CurTime() - (tFlash.start or 0)
		if nElapsed < 0 or nElapsed > ATTACK.HitFlashDuration then return end
		if not IsFlashViewer() then return end

		local nPulse = math.abs(math.sin(CurTime() * ATTACK.HitFlashRate))
		surface.SetDrawColor(255, 255, 255, 90 + nPulse * 110)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	end)

	hook.Add("HUDPaint", "Aeris.Fight:FoudreEnfer", function()
		if not Aeris.HUD.ShouldDraw() then return end
		if not tMap.active then return end

		local pLocal = LocalPlayer()
		if not IsValid(pLocal) then return end

		local nX, nY, nSize, nRadius = GetMapLayout()
		local nCX = nX + nRadius
		local nCY = nY + nRadius
		local RNDX = Argon and Argon.RNDX

		surface.SetDrawColor(0, 0, 0, 180)
		surface.DrawRect(0, 0, ScrW(), ScrH())

		if RNDX then
			RNDX.DrawCircle(nCX, nCY, nSize + 18, Color(18, 12, 22, 230))
			RNDX.DrawCircle(nCX, nCY, nSize + 8, Color(48, 28, 58, 255))

			if Argon.StencilMask then
				Argon:StencilMask(function()
					RNDX.DrawCircle(nCX, nCY, nSize, color_white)
				end, function()
					RNDX.DrawMaterial(0, nX, nY, nSize, nSize, color_white, matMap)
				end)
			else
				surface.SetMaterial(matMap)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRect(nX, nY, nSize, nSize)
			end

			RNDX.DrawCircleOutlined(nCX, nCY, nSize, Color(140, 70, 190, 220), 3)
		else
			surface.SetMaterial(matMap)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(nX, nY, nSize, nSize)
		end

		local nViewRadius = GetViewRadius()
		local nRangePx = (tMap.placeRadius / nViewRadius) * nRadius
		surface.SetDrawColor(180, 80, 255, 70)
		if RNDX then
			RNDX.DrawCircleOutlined(nCX, nCY, nRangePx * 2, Color(180, 80, 255, 160), 2)
		end

		if RNDX then
			local nIconSize = (RY and RY(18)) or 18
			local matPokemon = Argon:Material(sPokemonIcon)
			local matTrainer = Argon:Material(sTrainerIcon)
			local matView = Argon:Material(sViewIcon)
			local nViewW = (RY and RY(24)) or 24
			local nViewH = (RY and RY(26)) or 26
			local nDotSize = (RY and RY(13)) or 13

			for _, pOther in ipairs(Aeris.Fight.GetTargets()) do
				if not IsValid(pOther) or not pOther:Alive() or pOther == pLocal then continue end

				local sType = pOther.GetCharacterType and pOther:GetCharacterType()
				if not sType then continue end

				local nPX, nPY = WorldToMap(pOther:GetPos(), nRadius)
				if math.sqrt(nPX * nPX + nPY * nPY) > nRadius then continue end

				local nIconX = nCX + nPX - nIconSize * 0.5
				local nIconY = nCY + nPY - nIconSize * 0.5

				if sType == "trainer" then
					RNDX.DrawMaterial(0, nIconX, nIconY, nIconSize, nIconSize, cTrainerIcon, matTrainer)
				elseif sType == "pokemon" then
					RNDX.DrawMaterial(0, nIconX, nIconY, nIconSize, nIconSize, cPokemonIcon, matPokemon)
				end
			end

			local nViewAlpha = math.sin(CurTime() * 2) * 0.5 + 0.5
			RNDX.DrawMaterial(
				0,
				nCX - nViewW * 0.5,
				nCY - nViewH,
				nViewW,
				nViewH,
				Color(cViewIcon.r, cViewIcon.g, cViewIcon.b, 255 * nViewAlpha),
				matView
			)
			RNDX.DrawCircle(nCX, nCY, nDotSize, cPlayerDot)
			RNDX.DrawCircleOutlined(nCX, nCY, nDotSize, Color(215, 125, 0), (RY and RY(2)) or 2)
		else
			for _, pOther in ipairs(Aeris.Fight.GetTargets()) do
				if not IsValid(pOther) or not pOther:Alive() or pOther == pLocal then continue end

				local nPX, nPY = WorldToMap(pOther:GetPos(), nRadius)
				if math.sqrt(nPX * nPX + nPY * nPY) > nRadius then continue end

				surface.SetDrawColor(220, 70, 70, 230)
				surface.DrawRect(nCX + nPX - 4, nCY + nPY - 4, 8, 8)
			end

			surface.SetDrawColor(230, 210, 170, 255)
			surface.DrawRect(nCX - 5, nCY - 5, 10, 10)
		end

		if tMap.cursor then
			local nPX, nPY = WorldToMap(tMap.cursor, nRadius)
			local nAim = (ATTACK.Radius / nViewRadius) * nRadius

			surface.SetDrawColor(255, 230, 120, 220)
			surface.DrawOutlinedRect(nCX + nPX - nAim, nCY + nPY - nAim, nAim * 2, nAim * 2)
			surface.DrawLine(nCX + nPX - 8, nCY + nPY, nCX + nPX + 8, nCY + nPY)
			surface.DrawLine(nCX + nPX, nCY + nPY - 8, nCX + nPX, nCY + nPY + 8)
		end

		draw.SimpleText(
			"Foudre des Enfers — clic gauche pour frapper, clic droit / Échap pour annuler",
			"DermaLarge",
			ScrW() * 0.5,
			nY + nSize + 28,
			Color(235, 220, 255, 230),
			TEXT_ALIGN_CENTER,
			TEXT_ALIGN_TOP
		)
	end)
end

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

