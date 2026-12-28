-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pokemon_catch/client/capture_view.lua
local CAMERA_DISTANCE = 95
local CAMERA_HEIGHT = 38
local CAMERA_ORBIT_SPEED = 6
local CAMERA_HULL = Vector(4, 4, 4)
local PANEL_WIDTH, PANEL_HEIGHT = 560, 214
local PANEL_MARGIN = 90
local PADDING = 24
local ICON_SIZE = 84
local BUTTON_HEIGHT = 48
local BAR_HEIGHT = 6
local URGENT_TIME = 3

local COLOR_PANEL = Color(11, 34, 82, 190)
local COLOR_BORDER = Color(255, 255, 255, 50)
local COLOR_TEXT_SOFT = Color(255, 255, 255, 190)
local COLOR_ICON = Color(255, 255, 255, 28)
local COLOR_BAR_BACK = Color(255, 255, 255, 40)
local COLOR_BRAND = Color(28, 123, 236)
local COLOR_BRAND_HOVER = Color(58, 146, 250)
local COLOR_SURFACE = Color(231, 242, 253)
local COLOR_INK = Color(15, 42, 78)
local COLOR_URGENT = Color(255, 92, 92)

local vPrompt

local function closePrompt()
	if IsValid(vPrompt) then vPrompt:Remove() end

	vPrompt = nil
end

local function sendResponse(bAccepted)
	closePrompt()

	net.Start("Aeris.PokemonCatch:RespondCapture")
		net.WriteBool(bAccepted)
	net.SendToServer()
end

local function addButton(vParent, sLabel, cBack, cHover, cText, bAccepted)
	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton.Paint = function(self, w, h)
		local RNDX = Argon.RNDX
		if RNDX then RNDX.Draw(RY(14), 0, 0, w, h, self:IsHovered() and cHover or cBack) end

		draw.SimpleText(sLabel, Aeris:Font(21, "Bold"), w / 2, h / 2, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vButton.DoClick = function() sendResponse(bAccepted) end

	return vButton
end

local function paintPrompt(tView, w, h)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local iPad, iIcon = RY(PADDING), RY(ICON_SIZE)
	local flLeft = math.max(tView.flEnd - CurTime(), 0)
	local iTextX = iPad * 2 + iIcon

	RNDX.Draw(RY(22), 0, 0, w, h, color_white, RNDX.BLUR)
	RNDX.Draw(RY(22), 0, 0, w, h, COLOR_PANEL)
	RNDX.DrawOutlined(RY(22), 0, 0, w, h, COLOR_BORDER, RY(2))
	RNDX.Draw(RY(18), iPad, iPad, iIcon, iIcon, COLOR_ICON)
	if tView.mIcon then
		RNDX.DrawMaterial(0, iPad + RY(8), iPad + RY(8), iIcon - RY(16), iIcon - RY(16), color_white, tView.mIcon)
	end

	draw.SimpleText(tView.sThrower, Aeris:Font(28, "Bold"), iTextX, iPad, color_white)
	draw.SimpleText("veut vous capturer avec une " .. tView.sBallName, Aeris:Font(19, "Medium"), iTextX,
		iPad + RY(34), COLOR_TEXT_SOFT)

	local iBarY, iBarW = iPad + RY(70), w - iTextX - iPad - RY(44)
	local cBar = flLeft <= URGENT_TIME and COLOR_URGENT or COLOR_BRAND
	RNDX.Draw(RY(3), iTextX, iBarY, iBarW, RY(BAR_HEIGHT), COLOR_BAR_BACK)
	RNDX.Draw(RY(3), iTextX, iBarY, iBarW * math.min(flLeft / tView.flDuration, 1), RY(BAR_HEIGHT), cBar)
	draw.SimpleText(math.ceil(flLeft) .. " s", Aeris:Font(19, "Bold"), w - iPad, iBarY + RY(3), color_white,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function openPrompt(tView)
	closePrompt()

	vPrompt = vgui.Create("EditablePanel")
	vPrompt:SetSize(RY(PANEL_WIDTH), RY(PANEL_HEIGHT))
	vPrompt:SetPos(ScrW() / 2 - vPrompt:GetWide() / 2, ScrH() - vPrompt:GetTall() - RY(PANEL_MARGIN))
	vPrompt:MakePopup()
	vPrompt:SetKeyboardInputEnabled(false)
	vPrompt:SetAlpha(0)
	vPrompt:AlphaTo(255, 0.2)
	vPrompt.Paint = function(_, w, h) paintPrompt(tView, w, h) end

	local iPad = RY(PADDING)
	local iWide = (vPrompt:GetWide() - iPad * 2 - RY(12)) / 2
	local iY = vPrompt:GetTall() - iPad - RY(BUTTON_HEIGHT)

	local vRefuse = addButton(vPrompt, "REFUSER", COLOR_SURFACE, color_white, COLOR_INK, false)
	vRefuse:SetSize(iWide, RY(BUTTON_HEIGHT))
	vRefuse:SetPos(iPad, iY)

	local vAccept = addButton(vPrompt, "ACCEPTER", COLOR_BRAND, COLOR_BRAND_HOVER, color_white, true)
	vAccept:SetSize(iWide, RY(BUTTON_HEIGHT))
	vAccept:SetPos(iPad + iWide + RY(12), iY)
end

net.Receive("Aeris.PokemonCatch:CaptureBegin", function()
	local eBall = net.ReadEntity()
	local sThrower = net.ReadString()
	local tItem = Aeris.Items[net.ReadString()]
	local flEnd = net.ReadFloat()

	Aeris.PokemonCatch.tCaptureView = {
		eBall = eBall,
		sThrower = sThrower,
		sBallName = tItem and tItem.name or "Ball",
		mIcon = tItem and Argon:Material(tItem.icon) or nil,
		flStart = CurTime(),
		flEnd = flEnd,
		flDuration = math.max(flEnd - CurTime(), 1),
		flYaw = LocalPlayer():EyeAngles().y,
	}
	openPrompt(Aeris.PokemonCatch.tCaptureView)
end)

net.Receive("Aeris.PokemonCatch:CaptureEnd", function()
	closePrompt()
	Aeris.PokemonCatch.tCaptureView = nil
end)

hook.Add("CalcView", "Aeris.PokemonCatch:CaptureCam", function(pPlayer, _, _, flFov)
	local tView = Aeris.PokemonCatch.tCaptureView
	if not tView or not IsValid(tView.eBall) then return end

	local vecFocus = tView.eBall:GetVisualCenter()
	local angOrbit = Angle(0, tView.flYaw + (CurTime() - tView.flStart) * CAMERA_ORBIT_SPEED, 0)
	local vecWanted = vecFocus - angOrbit:Forward() * CAMERA_DISTANCE + Vector(0, 0, CAMERA_HEIGHT)

	local tr = util.TraceHull({
		start = vecFocus,
		endpos = vecWanted,
		mins = -CAMERA_HULL,
		maxs = CAMERA_HULL,
		filter = {pPlayer, tView.eBall},
		mask = MASK_SOLID_BRUSHONLY,
	})

	return {
		origin = tr.HitPos,
		angles = (vecFocus - tr.HitPos):Angle(),
		fov = flFov,
		drawviewer = true,
	}
end)

