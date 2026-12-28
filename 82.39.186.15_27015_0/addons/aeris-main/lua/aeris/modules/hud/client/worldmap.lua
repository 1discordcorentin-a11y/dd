-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/worldmap.lua

local EXTENT_DEFAULT = 4000
local EXTENT_MIN = 800
local EXTENT_MAX = 20000
local ZOOM_STEP = 1.25
local UNITS_TO_METERS = 0.01905
local SCALE_TARGET_PX = 90
local WAYPOINT_ANGLE = 90
local WAYPOINT_HIT_RADIUS = 28
local OTHER_FLOOR_ALPHA = 0.5
local BLIP_SIZE = 34

local matGradientDown = Material("vgui/gradient-d", "smooth noclamp")
local matPattern = Material("aeris/scoreboard/pattern.png")

local COLORS = {
	background = Color(238, 242, 251),
	border = Color(221, 221, 221),
	accent1 = Color(28, 184, 247),
	accent2 = Color(19, 113, 220),
	subtitle = Color(22, 119, 242),
	content = Color(249, 250, 253),
	text = Color(25, 47, 71),
	muted = Color(122, 134, 153),
	water = Color(126, 200, 240),
	shadow = Color(0, 0, 0, 255 * 0.06),
	toggleOff = Color(207, 216, 227),
	pale = Color(230, 238, 252),
	trainer = Color(228, 53, 46),
	pokemon = Color(27, 106, 248),
	playerDot = Color(222, 205, 181),
	playerOutline = Color(215, 125, 0),
	viewCone = Color(215, 125, 100, 200)
}

local ICON_TRAINER = "aeris/scoreboard/trainer.png"
local ICON_POKEMON = "aeris/scoreboard/pokemon.png"
local ICON_VIEW = "aeris/minimap/view.png"
local ICON_CLOSE = "aeris/close_icon.png"

local BLIP_LABELS = {
	["aeris/minimap/blips/quetes.png"] = "Quêtes",
	["aeris/minimap/blips/centrepokemon.png"] = "Centres Pokémon",
	["aeris/minimap/blips/shopnpc.png"] = "Boutiques",
	["aeris/minimap/blips/dppaicon.png"] = "PokéPolice",
	["aeris/minimap/blips/home.png"] = "Mon logement",
	["aeris/minimap/blips/maison_libre.png"] = "Maisons libres",
	["aeris/minimap/blips/maison_occupe.png"] = "Maisons occupées",
	["aeris/minimap/blips/appartement_libre.png"] = "Appartements libres",
	["aeris/minimap/blips/appartement_occupe.png"] = "Appartements occupés",
	["aeris/minimap/blips/missions.png"] = "Rangers",
	["aeris/minimap/blips/montgolfiere.png"] = "Taxi volant",
	["aeris/minimap/blips/academie.png"] = "Académie",
	["aeris/minimap/blips/vetements.png"] = "Vêtements",
	["aeris/minimap/blips/coiffeur.png"] = "Coiffeur",
	["aeris/minimap/blips/tatoueur.png"] = "Tatoueur",
	["aeris/minimap/blips/casino.png"] = "Casino",
	["aeris/minimap/blips/restaurant.png"] = "Restaurant",
	["aeris/minimap/blips/cafe.png"] = "Café",
	["aeris/minimap/blips/velos.png"] = "Vélos",
	["aeris/minimap/blips/musee.png"] = "Musée"
}
local BLIP_LABEL_DEFAULT = "Lieux"
local ARENA_ICON_DIR = "icons_arena"
local ARENA_KEY = "arena"
local BADGE_ICON_DIR = "aeris/badges/"

local KEY_HINTS = {
	{"M", "Ouvrir / fermer"},
	{"Molette", "Zoomer"},
	{"Clic gauche", "Déplacer la carte"},
	{"Clic droit", "Poser / retirer un repère"}
}

local CAMP_CLASS = "ent_aeris_camp"
local CAMP_KEY = "camps"
local CAMP_COLOR = Color(47, 191, 113)

local PLAYERS_REFRESH = 1
local HIDDEN_NWVAR = "Aeris.HUD:MapHidden"

local WorldMap = {
	vCenter = Vector(),
	fExtent = EXTENT_DEFAULT,
	tHidden = {},
	tPlayers = {},
	iFloor = 1
}
Aeris.HUD.WorldMap = WorldMap

local tBlipMaterials = {}

local function GetBlipMaterial(sIcon)
	if not tBlipMaterials[sIcon] then
		tBlipMaterials[sIcon] = Material(sIcon, "smooth noclamp")
	end

	local mat = tBlipMaterials[sIcon]
	if mat:IsError() then return end

	return mat
end

local function GetBlipKey(sIcon)
	local bArena = string.find(sIcon, ARENA_ICON_DIR, 1, true) or string.find(sIcon, BADGE_ICON_DIR, 1, true)

	return bArena and ARENA_KEY or sIcon
end

local function GetViewFloor()
	return Aeris.HUD.Config.MapFloors[WorldMap.iFloor]
end

local function GetFloorIndex(fZ)
	local tFloor = Aeris.HUD.GetMapFloor(fZ)

	for i, tConfig in ipairs(Aeris.HUD.Config.MapFloors) do
		if tConfig == tFloor then return i end
	end
end

local function IsInZRange(vPos)
	return Aeris.HUD.IsOnMapFloor(vPos, GetViewFloor())
end

local function NiceMeters(fMeters)
	local fPow = 10 ^ math.floor(math.log10(fMeters))
	local fNorm = fMeters / fPow
	local fNice = fNorm >= 5 and 5 or fNorm >= 2 and 2 or 1

	return fNice * fPow
end

local function GetPixelsPerUnit(w, h)
	return math.max(w, h) / (WorldMap.fExtent * 2)
end

local function WorldToPanel(vPos, w, h)
	local fK = GetPixelsPerUnit(w, h)
	local vCenter = WorldMap.vCenter

	return w / 2 + (vPos.x - vCenter.x) * fK, h / 2 - (vPos.y - vCenter.y) * fK
end

local function PanelToWorld(iX, iY, w, h)
	local fK = GetPixelsPerUnit(w, h)
	local vCenter = WorldMap.vCenter

	return Vector(vCenter.x + (iX - w / 2) / fK, vCenter.y - (iY - h / 2) / fK, LocalPlayer():GetPos().z)
end

local function SetZoom(fExtent, iAnchorX, iAnchorY, w, h)
	local vAnchor = PanelToWorld(iAnchorX, iAnchorY, w, h)
	WorldMap.fExtent = math.Clamp(fExtent, EXTENT_MIN, EXTENT_MAX)

	local vAfter = PanelToWorld(iAnchorX, iAnchorY, w, h)
	WorldMap.vCenter.x = WorldMap.vCenter.x + vAnchor.x - vAfter.x
	WorldMap.vCenter.y = WorldMap.vCenter.y + vAnchor.y - vAfter.y
end

local function Recenter()
	local vPos = LocalPlayer():GetPos()
	WorldMap.vCenter = Vector(vPos)
	WorldMap.iFloor = GetFloorIndex(vPos.z) or WorldMap.iFloor
end

local function DrawMapTexture(w, h)
	local tFloor = GetViewFloor()
	if not tFloor then return end

	local iX1, iY1 = WorldToPanel(Vector(tFloor.mins.x, tFloor.maxs.y, 0), w, h)
	local iX2, iY2 = WorldToPanel(Vector(tFloor.maxs.x, tFloor.mins.y, 0), w, h)

	local mFloor = Aeris.HUD.GetMapFloorMaterial(tFloor)
	surface.SetDrawColor(255, 255, 255)
	if mFloor:IsError() == false then
		surface.SetMaterial(mFloor)
		surface.DrawTexturedRect(iX1, iY1, iX2 - iX1, iY2 - iY1)
	end
	surface.SetMaterial(Aeris.HUD.GetMapFogMaterial(tFloor))
	surface.DrawTexturedRect(iX1, iY1, iX2 - iX1, iY2 - iY1)
end

local function DrawBlips(RNDX, w, h)
	for _, tBlip in ipairs(Aeris.HUD.Config.MinimapBlips) do
		if not tBlip.pos or WorldMap.tHidden[GetBlipKey(tBlip.icon)] then continue end
		if not IsInZRange(tBlip.pos) or not Aeris.HUD.IsDiscovered(tBlip.pos) then continue end

		local iSize = RY(tBlip.mapSize or BLIP_SIZE)
		local iX, iY = WorldToPanel(tBlip.pos, w, h)
		local mat = GetBlipMaterial(tBlip.icon)

		if mat then
			RNDX.DrawMaterial(0, iX - iSize / 2, iY - iSize / 2, iSize, iSize, color_white, mat)
		else
			RNDX.DrawCircle(iX, iY, iSize, color_black)
		end
	end
end

local function DrawCamps(RNDX, w, h)
	if WorldMap.tHidden[CAMP_KEY] then return end

	local iOuter, iInner = RY(22), RY(16)

	for _, eCamp in ipairs(ents.FindByClass(CAMP_CLASS)) do
		local vPos = eCamp:GetPos()
		if not IsInZRange(vPos) or not Aeris.HUD.IsDiscovered(vPos) then continue end

		local iX, iY = WorldToPanel(vPos, w, h)
		local tDifficulty = Aeris.Camps:GetDifficulty(eCamp:GetMaxLevel())
		RNDX.DrawCircle(iX, iY, iOuter, color_white)
		RNDX.DrawCircle(iX, iY, iInner, tDifficulty.color)
	end
end

local function DrawPlayers(RNDX, w, h)
	local iSize = RY(22)

	for _, tEntry in ipairs(WorldMap.tPlayers) do
		local pPlayer = tEntry.pPlayer
		if not IsValid(pPlayer) then continue end

		local sType = pPlayer:GetCharacterType()
		if sType ~= "trainer" and sType ~= "pokemon" then continue end
		if WorldMap.tHidden[sType] or not IsInZRange(tEntry.vPos) then continue end
		if not Aeris.HUD.IsDiscovered(tEntry.vPos) then continue end

		local iX, iY = WorldToPanel(tEntry.vPos, w, h)
		local bTrainer = sType == "trainer"
		local mat = Argon:Material(bTrainer and ICON_TRAINER or ICON_POKEMON)
		local cColor = bTrainer and COLORS.trainer or COLORS.pokemon

		RNDX.DrawMaterial(0, iX - iSize / 2, iY - iSize / 2, iSize, iSize, cColor, mat)
	end
end

local function DrawWaypoint(RNDX, w, h)
	local vWaypoint = Aeris.HUD.vWaypoint
	if not vWaypoint then return end

	local iX, iY = WorldToPanel(vWaypoint, w, h)
	local iSize = RY(26)
	local sDistance, iFloorSide = Aeris.HUD.GetWaypointLabel()
	local sLabel = "Repère · " .. sDistance
	local sFont = Aeris:Font(18, "Bold")
	local iTextW = Argon:GetTextWidth(sLabel, sFont)
	local iLabelW = iTextW + RY(20)
	local iLabelX, iLabelY = iX + iSize, iY - iSize
	if iX < w and iLabelX + iLabelW > w then iLabelX = iX - iSize - iLabelW end
	local fAlpha = surface.GetAlphaMultiplier()

	surface.SetAlphaMultiplier(IsInZRange(vWaypoint) and fAlpha or fAlpha * OTHER_FLOOR_ALPHA)
	Aeris.HUD.DrawWaypointPin(iX, iY, iSize, WAYPOINT_ANGLE, iFloorSide)
	RNDX.Draw(RY(8), iLabelX, iLabelY - RY(14), iLabelW, RY(28), color_white)
	draw.SimpleText(sLabel, sFont, iLabelX + RY(10), iLabelY, COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(fAlpha)
end

local function DrawSelf(RNDX, w, h)
	local pLocal = LocalPlayer()
	if not IsInZRange(pLocal:GetPos()) then return end

	local iX, iY = WorldToPanel(pLocal:GetPos(), w, h)
	local fYaw = pLocal:EyeAngles().y
	local fRad = math.rad(fYaw)
	local iViewW, iViewH = RY(30), RY(34)

	surface.SetMaterial(Argon:Material(ICON_VIEW))
	surface.SetDrawColor(COLORS.viewCone)
	surface.DrawTexturedRectRotated(
		iX + math.cos(fRad) * iViewH / 2,
		iY - math.sin(fRad) * iViewH / 2,
		iViewW,
		iViewH,
		fYaw - 90
	)

	RNDX.DrawCircle(iX, iY, RY(16), COLORS.playerDot)
	RNDX.DrawCircleOutlined(iX, iY, RY(16), COLORS.playerOutline, RY(2))
end

local function DrawScaleAndCompass(RNDX, w, h)
	local fK = GetPixelsPerUnit(w, h)
	local fMeters = NiceMeters(RY(SCALE_TARGET_PX) / fK * UNITS_TO_METERS)
	local iBarW = fMeters / UNITS_TO_METERS * fK
	local sLabel = fMeters >= 1000 and string.format("%g km", fMeters / 1000) or string.format("%i m", fMeters)
	local sFont = Aeris:Font(18, "Bold")
	local iBoxW = iBarW + Argon:GetTextWidth(sLabel, sFont) + RY(40)
	local iBoxY = h - RY(52)

	RNDX.Draw(RY(10), RY(16), iBoxY, iBoxW, RY(36), color_white)
	RNDX.Draw(RY(2), RY(30), iBoxY + RY(16), iBarW, RY(4), COLORS.text)
	draw.SimpleText(sLabel, sFont, RY(40) + iBarW, iBoxY + RY(18), COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local iCompassX, iCompassY = w - RY(44), RY(44)
	RNDX.DrawCircle(iCompassX, iCompassY, RY(52), color_white)
	draw.SimpleText("N", Aeris:Font(24, "ExtraBold"), iCompassX, iCompassY, COLORS.trainer, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function CreateMapButton(vParent, sLabel, fnClick)
	local vButton = vParent:Add("Aeris:Button")
	vButton:SetSize(RY(44), RY(44))
	vButton:SetText("")
	vButton.Paint = function(self, w, h)
		local cColor = self:IsHovered() and COLORS.subtitle or COLORS.text
		draw.SimpleText(sLabel, Aeris:Font(28, "Bold"), w / 2, h / 2, cColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vButton.DoClick = fnClick

	return vButton
end

local function CreateFloorSelector(vParent, RNDX)
	local tFloors = Aeris.HUD.Config.MapFloors
	local iRowH, iPad = RY(36), RY(6)

	local vFloors = vParent:Add("DPanel")
	vFloors:SetSize(RY(170), #tFloors * iRowH + iPad * 2)
	vFloors:SetPos(RY(16), RY(16))
	vFloors.Paint = function(_, w, h)
		RNDX.DrawShadows(RY(12), 0, RY(2), w, h, COLORS.shadow, RY(2), RY(4))
		RNDX.Draw(RY(12), 0, 0, w, h, color_white)
	end

	for i = #tFloors, 1, -1 do
		local vButton = vFloors:Add("Aeris:Button")
		vButton:SetSize(RY(170) - iPad * 2, iRowH)
		vButton:SetPos(iPad, iPad + (tFloors[i].row or #tFloors - i) * iRowH)
		vButton:SetText("")
		vButton.Paint = function(self, w, h)
			local bActive = WorldMap.iFloor == i
			if bActive or self:IsHovered() then
				RNDX.Draw(RY(8), 0, 0, w, h, bActive and COLORS.subtitle or COLORS.pale)
			end

			local cText = bActive and color_white or COLORS.text
			draw.SimpleText(tFloors[i].name, Aeris:Font(18, "Bold"), RY(12), h / 2, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if GetFloorIndex(LocalPlayer():GetPos().z) == i then
				RNDX.DrawCircle(w - RY(14), h / 2, RY(10), bActive and color_white or COLORS.playerOutline)
			end
		end
		vButton.DoClick = function()
			WorldMap.iFloor = i
		end
	end
end

local function CreateMapPanel(vParent, iW, iH)
	local RNDX = Argon.RNDX
	local vMap = vParent:Add("DPanel")
	vMap:SetSize(iW, iH)
	vMap:SetCursor("sizeall")

	vMap.Paint = function(self, w, h)
		Argon:StencilMask(function()
			RNDX.Draw(RY(14), 0, 0, w, h, color_white)
		end, function()
			RNDX.Draw(0, 0, 0, w, h, COLORS.water)
			DrawMapTexture(w, h)
			DrawBlips(RNDX, w, h)
			DrawCamps(RNDX, w, h)
			DrawPlayers(RNDX, w, h)
			DrawWaypoint(RNDX, w, h)
			DrawSelf(RNDX, w, h)
			DrawScaleAndCompass(RNDX, w, h)
		end)
	end

	vMap.OnMousePressed = function(self, iCode)
		local iX, iY = self:CursorPos()

		if iCode == MOUSE_LEFT then
			self.tDrag = {iX = iX, iY = iY, vCenter = Vector(WorldMap.vCenter)}
			return
		end

		if iCode ~= MOUSE_RIGHT then return end

		local w, h = self:GetSize()
		local vWaypoint = Aeris.HUD.vWaypoint
		if vWaypoint then
			local iWX, iWY = WorldToPanel(vWaypoint, w, h)
			if math.Distance(iX, iY, iWX, iWY - RY(WAYPOINT_HIT_RADIUS / 2)) < RY(WAYPOINT_HIT_RADIUS) then
				Aeris.HUD.vWaypoint = nil
				return
			end
		end

		Aeris.HUD.vWaypoint = Aeris.HUD.GetWaypointGround(PanelToWorld(iX, iY, w, h), GetViewFloor())
	end

	vMap.Think = function(self)
		if not self.tDrag then return end
		if not input.IsMouseDown(MOUSE_LEFT) then
			self.tDrag = nil
			return
		end

		local iX, iY = self:CursorPos()
		local fK = GetPixelsPerUnit(self:GetSize())
		local tDrag = self.tDrag
		WorldMap.vCenter = Vector(
			tDrag.vCenter.x - (iX - tDrag.iX) / fK,
			tDrag.vCenter.y + (iY - tDrag.iY) / fK,
			tDrag.vCenter.z
		)
	end

	vMap.OnMouseWheeled = function(self, iDelta)
		local iX, iY = self:CursorPos()
		local fFactor = iDelta > 0 and 1 / ZOOM_STEP or ZOOM_STEP
		SetZoom(WorldMap.fExtent * fFactor, iX, iY, self:GetSize())

		return true
	end

	local vZoom = vMap:Add("DPanel")
	vZoom:SetSize(RY(44), RY(132))
	vZoom:SetPos(iW - RY(60), iH - RY(148))
	vZoom.Paint = function(_, w, h)
		RNDX.DrawShadows(RY(12), 0, RY(2), w, h, COLORS.shadow, RY(2), RY(4))
		RNDX.Draw(RY(12), 0, 0, w, h, color_white)
	end

	local tZoomButtons = {
		{"+", function() SetZoom(WorldMap.fExtent / ZOOM_STEP, iW / 2, iH / 2, iW, iH) end},
		{"−", function() SetZoom(WorldMap.fExtent * ZOOM_STEP, iW / 2, iH / 2, iW, iH) end},
		{"◎", Recenter}
	}
	for i, tButton in ipairs(tZoomButtons) do
		CreateMapButton(vZoom, tButton[1], tButton[2]):SetPos(0, (i - 1) * RY(44))
	end

	CreateFloorSelector(vMap, RNDX)

	return vMap
end

local function GetLegendEntries()
	local tEntries = {}
	local tByKey = {}

	for _, tBlip in ipairs(Aeris.HUD.Config.MinimapBlips) do
		if not tBlip.icon then continue end

		local sKey = GetBlipKey(tBlip.icon)
		local tEntry = tByKey[sKey]
		if not tEntry then
			local sLabel = sKey == ARENA_KEY and "Arènes" or BLIP_LABELS[sKey] or BLIP_LABEL_DEFAULT
			tEntry = {key = sKey, label = sLabel, icon = tBlip.icon, count = 0}
			tByKey[sKey] = tEntry
			tEntries[#tEntries + 1] = tEntry
		end
		tEntry.count = tEntry.count + 1
	end

	local iCamps = #ents.FindByClass(CAMP_CLASS)
	tEntries[#tEntries + 1] = {key = CAMP_KEY, label = "Camps sauvages", color = CAMP_COLOR, count = iCamps}
	tEntries[#tEntries + 1] = {key = "trainer", label = "Dresseurs", color = COLORS.trainer, players = true}
	tEntries[#tEntries + 1] = {key = "pokemon", label = "Pokémon joueurs", color = COLORS.pokemon, players = true}

	return tEntries
end

local function CountPlayers(sType)
	local iCount = 0

	for _, tEntry in ipairs(WorldMap.tPlayers) do
		if IsValid(tEntry.pPlayer) and tEntry.pPlayer:GetCharacterType() == sType then
			iCount = iCount + 1
		end
	end

	return iCount
end

local function PaintLegendRow(RNDX, tEntry, w, h, bHovered, bVisible)
	local iIcon = RY(30)
	local iCY = h / 2

	RNDX.Draw(RY(10), 0, 0, w, h, bHovered and COLORS.pale or color_white)

	local mat = tEntry.icon and GetBlipMaterial(tEntry.icon)
	if mat then
		RNDX.DrawMaterial(0, RY(12), iCY - iIcon / 2, iIcon, iIcon, color_white, mat)
	else
		RNDX.DrawCircle(RY(12) + iIcon / 2, iCY, RY(16), tEntry.color or color_black)
	end

	local cText = bVisible and COLORS.text or COLORS.muted
	local iCount = tEntry.players and CountPlayers(tEntry.key) or tEntry.count
	draw.SimpleText(tEntry.label, Aeris:Font(22, "Bold"), RY(54), iCY, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if iCount then
		draw.SimpleText(iCount, Aeris:Font(18, "Bold"), w - RY(70), iCY, COLORS.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local iToggleW, iToggleH = RY(40), RY(24)
	local iToggleX = w - RY(12) - iToggleW
	local iKnob = RY(18)
	local iKnobX = bVisible and iToggleX + iToggleW - iKnob / 2 - RY(3) or iToggleX + iKnob / 2 + RY(3)
	RNDX.Draw(iToggleH / 2, iToggleX, iCY - iToggleH / 2, iToggleW, iToggleH, bVisible and COLORS.subtitle or COLORS.toggleOff)
	RNDX.DrawCircle(iKnobX, iCY, iKnob, color_white)
end

local function CreateLegendPanel(vParent, iW, iH)
	local RNDX = Argon.RNDX
	local vLegend = vParent:Add("DPanel")
	vLegend:SetSize(iW, iH)
	vLegend:SetPaintBackground(false)

	local function AddTitle(sText, iDock)
		local vTitle = vLegend:Add("DPanel")
		vTitle:Dock(iDock)
		vTitle:DockMargin(0, RY(4), 0, RY(8))
		vTitle:SetTall(RY(22))
		vTitle.Paint = function(_, _, h)
			draw.SimpleText(sText, Aeris:Font(20, "ExtraBold"), 0, h / 2, COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	local tInvisible = {label = "Mode invisible", color = COLORS.muted}
	local vInvisible = vLegend:Add("Aeris:Button")
	vInvisible:Dock(TOP)
	vInvisible:DockMargin(0, 0, RY(10), RY(8))
	vInvisible:SetTall(RY(44))
	vInvisible:SetText("")
	vInvisible.Paint = function(self, w, h)
		PaintLegendRow(RNDX, tInvisible, w, h, self:IsHovered(), LocalPlayer():GetNWBool(HIDDEN_NWVAR))
	end
	vInvisible.DoClick = function()
		net.Start(HIDDEN_NWVAR)
			net.WriteBool(not LocalPlayer():GetNWBool(HIDDEN_NWVAR))
		net.SendToServer()
	end

	AddTitle("LÉGENDE", TOP)

	local vHints = vLegend:Add("DPanel")
	vHints:Dock(BOTTOM)
	vHints:DockMargin(0, RY(12), 0, 0)
	vHints:SetTall(#KEY_HINTS * RY(30))
	vHints.Paint = function(_, w, h)
		local sKeyFont = Aeris:Font(16, "Bold")

		for i, tHint in ipairs(KEY_HINTS) do
			local iY = (i - 1) * RY(30)
			local iKeyW = Argon:GetTextWidth(tHint[1], sKeyFont) + RY(16)
			RNDX.Draw(RY(6), 0, iY, iKeyW, RY(24), color_white)
			RNDX.DrawOutlined(RY(6), 0, iY, iKeyW, RY(24), COLORS.border, RY(1))
			draw.SimpleText(tHint[1], sKeyFont, iKeyW / 2, iY + RY(12), COLORS.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(tHint[2], Aeris:Font(17, "Medium"), iKeyW + RY(10), iY + RY(12), COLORS.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	local vScroll = vLegend:Add("DScrollPanel")
	vScroll:Dock(FILL)

	local vBar = vScroll:GetVBar()
	vBar:SetWide(RY(6))
	vBar:SetHideButtons(true)
	vBar.Paint = function(_, w, h)
		RNDX.Draw(RY(3), 0, 0, w, h, COLORS.pale)
	end
	vBar.btnGrip.Paint = function(_, w, h)
		RNDX.Draw(RY(3), 0, 0, w, h, COLORS.subtitle)
	end
	Aeris.SetupSmoothScroll(vScroll, vBar)

	for _, tEntry in ipairs(GetLegendEntries()) do
		local vRow = vScroll:Add("Aeris:Button")
		vRow:Dock(TOP)
		vRow:DockMargin(0, 0, RY(10), RY(8))
		vRow:SetTall(RY(44))
		vRow:SetText("")
		vRow.Paint = function(self, w, h)
			PaintLegendRow(RNDX, tEntry, w, h, self:IsHovered(), not WorldMap.tHidden[tEntry.key])
		end
		vRow.DoClick = function()
			WorldMap.tHidden[tEntry.key] = not WorldMap.tHidden[tEntry.key] or nil
		end
	end

	return vLegend
end

function WorldMap.Close()
	local vFrame = WorldMap.vFrame
	if not IsValid(vFrame) or vFrame.bClosing then return end

	vFrame.bClosing = true
	vFrame:AlphaTo(0, 0.12, 0, function()
		if IsValid(vFrame) then vFrame:Remove() end
	end)
end

function WorldMap.Open()
	if IsValid(WorldMap.vFrame) then return end

	local pLocal = LocalPlayer()
	if not pLocal:Alive() then return end

	local RNDX = Argon.RNDX
	if not RNDX then return end

	local iPadding = RY(34)
	local iFrameW, iFrameH = RY(1338), RY(738)
	local iContentY, iContentH = RY(114), RY(590)
	local iContentW = iFrameW - iPadding * 2
	local iInner = RY(15)
	local iLegendW = RY(362)

	local vFrame = vgui.Create("Aeris:Frame")
	vFrame:SetSize(iFrameW, iFrameH)
	vFrame:Center()
	vFrame:MakePopup()
	WorldMap.vFrame = vFrame
	Aeris:DrawBackground(vFrame, true)

	Recenter()
	WorldMap.tPlayers = {}

	vFrame.Paint = function(_, w, h)
		RNDX.DrawShadows(0, 0, 0, w, h, Color(255, 255, 255, 255 * 0.5), RY(20), RY(40))
		RNDX.Draw(RY(20), 0, 0, w, h, COLORS.background)

		local tScoreboard = Aeris.Scoreboard
		if tScoreboard and tScoreboard.DrawFigmaPatternFill then
			local cPattern = tScoreboard.Config.Colors.pattern
			tScoreboard.DrawFigmaPatternFill(RNDX, 0, 0, w, h, matPattern, cPattern, {corner = RY(20)})
		end

		RNDX.DrawOutlined(RY(20), 0, 0, w, h, COLORS.border, RY(6))

		RNDX.Draw(RY(14), iPadding, RY(24), RY(15), RY(60), COLORS.accent1)
		RNDX.DrawMaterial(RY(14), iPadding, RY(24), RY(15), RY(60), COLORS.accent2, matGradientDown)

		local tFloor = GetViewFloor()
		local sFloor = tFloor and tFloor.name or "Hors carte"
		local sSubtitle = string.format("Région d’Aeris · %s · %i joueurs connectés", sFloor, player.GetCount())
		draw.SimpleText("CARTE", Aeris:Font(48, "ExtraBold"), iPadding + RY(40), RY(20), color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(sSubtitle, Aeris:Font(24, "Bold"), iPadding + RY(40), RY(64), COLORS.subtitle, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		RNDX.Draw(RY(20), iPadding, iContentY, iContentW, iContentH, COLORS.content)
	end

	local vClose = vFrame:Add("Aeris:Button")
	vClose:SetSize(RY(52), RY(52))
	vClose:SetPos(iFrameW - iPadding - RY(52), RY(34))
	vClose:SetText("")
	vClose.ClickSound = false
	vClose.Paint = function(self, w, h)
		local bHovered = self:IsHovered()
		RNDX.DrawShadows(RY(13), 0, RY(4), w, h, Color(0, 0, 0, 255 * 0.25), RY(4), RY(8))
		RNDX.Draw(RY(13), 0, 0, w, h, bHovered and Color(255, 235, 235) or color_white)
		RNDX.DrawMaterial(0, w / 2 - RY(8), h / 2 - RY(8), RY(16), RY(16), bHovered and COLORS.trainer or color_black, Argon:Material(ICON_CLOSE))
	end
	vClose.DoClick = WorldMap.Close

	local iMapW = iContentW - iInner * 3 - iLegendW
	local vMap = CreateMapPanel(vFrame, iMapW, iContentH - iInner * 2)
	vMap:SetPos(iPadding + iInner, iContentY + iInner)

	local vLegend = CreateLegendPanel(vFrame, iLegendW, iContentH - iInner * 2)
	vLegend:SetPos(iPadding + iInner * 2 + iMapW, iContentY + iInner)

	vFrame.OnKeyCodePressed = function(_, iKey)
		if iKey == Aeris.Bind:GetBindCode("aeris_world_map_key", KEY_M) then
			WorldMap.Close()
		end
	end

	local fnBaseThink = vFrame.Think
	vFrame.Think = function(self)
		fnBaseThink(self)
		if not IsValid(self) then return end
		if (self.fNextPlayers or 0) > RealTime() then return end
		self.fNextPlayers = RealTime() + PLAYERS_REFRESH

		net.Start("Aeris.HUD:MapPlayers")
		net.SendToServer()
	end

	vFrame:SetAlpha(0)
	vFrame:AlphaTo(255, 0.15, 0)
end

net.Receive("Aeris.HUD:MapPlayers", function()
	local tPlayers = {}

	for i = 1, net.ReadUInt(8) do
		tPlayers[i] = {pPlayer = net.ReadPlayer(), vPos = net.ReadVector()}
	end

	WorldMap.tPlayers = tPlayers
end)

Aeris.Bind:RegisterAction("world_map_toggle", function()
	if IsValid(WorldMap.vFrame) then
		WorldMap.Close()
		return
	end

	WorldMap.Open()
end)

