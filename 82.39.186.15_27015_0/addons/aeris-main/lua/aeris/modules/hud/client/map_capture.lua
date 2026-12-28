-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/map_capture.lua

local CAPTURE_SIZE = 1024
local GRID_DIVISIONS = 4
local CAPTURE_DIR = "aeris_map"
local FAR_Z = 32768
local COLOR_GRID = Color(255, 255, 255, 90)
local COLOR_CORNER = Color(255, 60, 60)
local COLOR_PLAYER = Color(60, 255, 120)
local COLOR_TEXT = color_white

local tFloor, iFloor, fCamZ, panel
local bShot = false
local bFullbright = true
local LIGHTING_FULLBRIGHT = 1

local function Stop()
	tFloor, iFloor, bShot = nil, nil, false
	if IsValid(panel) then panel.OnRemove = nil panel:Remove() end
	render.SetLightingMode(0)
	hook.Remove("RenderScene", "Aeris/MapCapture")
	hook.Remove("PostRender", "Aeris/MapCapture")
	hook.Remove("HUDPaint", "Aeris/MapCapture")
	hook.Remove("HUDShouldDraw", "Aeris/MapCapture")
end

local function WorldToCapture(vPos)
	local fU = (vPos.x - tFloor.mins.x) / (tFloor.maxs.x - tFloor.mins.x)
	local fV = (tFloor.maxs.y - vPos.y) / (tFloor.maxs.y - tFloor.mins.y)

	return fU * CAPTURE_SIZE, fV * CAPTURE_SIZE
end

local function RenderFloor()
	local vMins, vMaxs = tFloor.mins, tFloor.maxs
	local fHalfX, fHalfY = (vMaxs.x - vMins.x) * 0.5, (vMaxs.y - vMins.y) * 0.5

	render.Clear(0, 0, 0, 255, true, true)
	if bFullbright then render.SetLightingMode(LIGHTING_FULLBRIGHT) end
	render.RenderView({
		origin = Vector((vMins.x + vMaxs.x) * 0.5, (vMins.y + vMaxs.y) * 0.5, fCamZ),
		angles = Angle(90, 90, 0),
		x = 0,
		y = 0,
		w = CAPTURE_SIZE,
		h = CAPTURE_SIZE,
		ortho = {
			left = -fHalfX,
			right = fHalfX,
			top = -fHalfY,
			bottom = fHalfY
		},
		znear = 1,
		zfar = FAR_Z,
		drawviewmodel = false,
		drawmonitors = false
	})
	render.SetLightingMode(0)

	return true
end

local function DrawOverlay()
	if bShot then return end

	local iStep = CAPTURE_SIZE / GRID_DIVISIONS

	surface.SetDrawColor(COLOR_GRID)
	for i = 0, GRID_DIVISIONS do
		surface.DrawLine(i * iStep, 0, i * iStep, CAPTURE_SIZE)
		surface.DrawLine(0, i * iStep, CAPTURE_SIZE, i * iStep)
	end

	surface.SetDrawColor(COLOR_CORNER)
	surface.DrawOutlinedRect(0, 0, CAPTURE_SIZE, CAPTURE_SIZE, 3)

	local vMins, vMaxs = tFloor.mins, tFloor.maxs
	draw.SimpleText(string.format("%d, %d", vMins.x, vMaxs.y), "DermaDefault", 6, 4, COLOR_CORNER)
	draw.SimpleText(string.format("%d, %d", vMaxs.x, vMaxs.y), "DermaDefault", CAPTURE_SIZE - 6, 4, COLOR_CORNER, TEXT_ALIGN_RIGHT)
	draw.SimpleText(string.format("%d, %d", vMins.x, vMins.y), "DermaDefault", 6, CAPTURE_SIZE - 20, COLOR_CORNER)
	draw.SimpleText(string.format("%d, %d", vMaxs.x, vMins.y), "DermaDefault", CAPTURE_SIZE - 6, CAPTURE_SIZE - 20, COLOR_CORNER, TEXT_ALIGN_RIGHT)

	local fPX, fPY = WorldToCapture(LocalPlayer():GetPos())
	surface.SetDrawColor(COLOR_PLAYER)
	surface.DrawRect(fPX - 4, fPY - 4, 8, 8)

	draw.SimpleText(
		string.format("%s | cam Z %d | aeris_mapcap_shot pour capturer", tFloor.name, fCamZ),
		"DermaDefault", CAPTURE_SIZE * 0.5, CAPTURE_SIZE * 0.5, COLOR_TEXT, TEXT_ALIGN_CENTER
	)
end

local function CaptureShot()
	if not bShot then return end
	bShot = false

	local tParams = {
		format = "png",
		x = 0,
		y = 0,
		w = CAPTURE_SIZE,
		h = CAPTURE_SIZE
	}
	local sData = render.Capture(tParams)
	local sExt = "png"

	if not sData or #sData == 0 then
		tParams.format, tParams.quality = "jpeg", 100
		sData, sExt = render.Capture(tParams), "jpg"
	end

	if not sData or #sData == 0 then
		print("[Aeris] render.Capture a renvoyé des données vides")

		return
	end

	file.CreateDir(CAPTURE_DIR)

	local sPath = string.format("%s/%d.%s", CAPTURE_DIR, iFloor, sExt)
	file.Write(sPath, sData)
	print("[Aeris] Capture enregistrée : garrysmod/data/" .. sPath)
end

local function SelectFloor(fZ)
	for i, tConfig in ipairs(Aeris.HUD.Config.MapFloors) do
		if fZ >= tConfig.zMin and fZ < tConfig.zMax then
			tFloor, iFloor = tConfig, i

			return
		end
	end
end

local function OpenPanel()
	local tFloors = Aeris.HUD.Config.MapFloors
	local fMinZ, fMaxZ = tFloors[1].zMin, tFloors[1].zMax
	for _, tConfig in ipairs(tFloors) do
		fMinZ, fMaxZ = math.min(fMinZ, tConfig.zMin), math.max(fMaxZ, tConfig.zMax)
	end

	local pFrame = vgui.Create("DFrame")
	pFrame:SetTitle("Aeris - Capture de la carte")
	pFrame:SetPos(CAPTURE_SIZE + 10, 10)
	pFrame:SetSize(360, 150)
	pFrame:SetDeleteOnClose(true)
	pFrame:ShowCloseButton(false)
	pFrame:MakePopup()
	pFrame:SetKeyboardInputEnabled(false)

	local pSlider = vgui.Create("DNumSlider", pFrame)
	pSlider:Dock(TOP)
	pSlider:SetText("Hauteur Z")
	pSlider:SetMinMax(fMinZ, fMaxZ)
	pSlider:SetDecimals(0)
	pSlider:SetValue(fCamZ)
	pSlider.OnValueChanged = function(_, fValue)
		fCamZ = fValue
		SelectFloor(fValue)
	end

	local pLight = vgui.Create("DCheckBoxLabel", pFrame)
	pLight:Dock(TOP)
	pLight:DockMargin(4, 4, 0, 0)
	pLight:SetText("Sans ombres (fullbright)")
	pLight:SetValue(bFullbright)
	pLight.OnChange = function(_, bValue) bFullbright = bValue end

	local pShot = vgui.Create("DButton", pFrame)
	pShot:Dock(TOP)
	pShot:DockMargin(0, 6, 0, 0)
	pShot:SetText("Capturer")
	pShot.DoClick = function() bShot = true end

	local pClose = vgui.Create("DButton", pFrame)
	pClose:Dock(TOP)
	pClose:DockMargin(0, 4, 0, 0)
	pClose:SetText("Quitter")
	pClose.DoClick = function() Stop() end

	pFrame.OnRemove = function() Stop() end
	panel = pFrame
end

local function Start()
	if ScrW() < CAPTURE_SIZE or ScrH() < CAPTURE_SIZE then
		print("[Aeris] Écran trop petit : il faut au moins " .. CAPTURE_SIZE .. "x" .. CAPTURE_SIZE)

		return
	end

	fCamZ = math.floor(LocalPlayer():GetPos().z)
	SelectFloor(fCamZ)
	if not tFloor then
		tFloor, iFloor = Aeris.HUD.Config.MapFloors[1], 1
	end

	hook.Add("RenderScene", "Aeris/MapCapture", RenderFloor)
	hook.Add("PostRender", "Aeris/MapCapture", CaptureShot)
	hook.Add("HUDPaint", "Aeris/MapCapture", DrawOverlay)
	hook.Add("HUDShouldDraw", "Aeris/MapCapture", function(sName)
		if sName ~= "CHudGMod" then return false end
	end)

	OpenPanel()
end

concommand.Add("aeris_mapcap", function()
	if tFloor then return Stop() end

	Start()
end)

