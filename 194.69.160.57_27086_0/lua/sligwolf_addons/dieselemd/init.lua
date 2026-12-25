-- oink.industries
-- lua source: lua/sligwolf_addons/dieselemd/init.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

local SLIGWOLF_BASECHECK = include("sligwolf_addons/basecheck.lua")

if not SLIGWOLF_BASECHECK then
	return
end

SLIGWOLF_BASECHECK.Addonname = "dieselemd"
SLIGWOLF_BASECHECK.RequiredBaseApiVersion = "2.0.6"

if not SLIGWOLF_BASECHECK.CheckBaseAddonExist() then
	return
end

if not SLIGWOLF_ADDON then
	if not SligWolf_Addons.AutoLoadAddon then
		SLIGWOLF_BASECHECK.CheckBaseAddonVersion()
		return SligWolf_Addons.ERROR_BAD_VERSION
	end

	SligWolf_Addons.AutoLoadAddon()
	return
end

local SLIGWOLF_ERROR = SLIGWOLF_BASECHECK.DoRuntimeChecks()
if SLIGWOLF_ERROR then
	return SLIGWOLF_ERROR
end

local CONSTANTS = SligWolf_Addons.Constants

local LIBVehicleControl = SligWolf_Addons.VehicleControl
local LIBEntities = SligWolf_Addons.Entities
local LIBVelocity = SligWolf_Addons.Velocity
local LIBCoupling = SligWolf_Addons.Coupling
local LIBPhysics = SligWolf_Addons.Physics
local LIBVehicle = SligWolf_Addons.Vehicle
local LIBRail = SligWolf_Addons.Rail
local LIBUtil = SligWolf_Addons.Util
local LIBFont = SligWolf_Addons.Font
local LIBNet = SligWolf_Addons.Net

SLIGWOLF_ADDON.Author = "SligWolf"
SLIGWOLF_ADDON.NiceName = "Diesel EMD"
SLIGWOLF_ADDON.Version = "1.1.0"
SLIGWOLF_ADDON.hooks = {
	Chat = "PlayerSay",
}

local defaultNumber = "2903"

local chatMenu = "!sligwolf_dieselemd_menu"
local chatDisplay = "!sligwolf_dieselemd"

SLIGWOLF_ADDON:LuaInclude("vehicleorder.lua")
SLIGWOLF_ADDON:LuaInclude("sound.lua")
SLIGWOLF_ADDON:LuaInclude("theme.lua")

LIBNet.AddNetworkString("dieselemd_menu")

local components = SLIGWOLF_ADDON:LuaIncludeSimple("vehicleparts.lua")

local fontDisplayNumber = LIBFont.AddFont(34, 0, "Arial")
local fontSideDisplayNumber = LIBFont.AddFont(80, 0, "Arial")

local speedThreshold = LIBVelocity.GetUPSSpeed(104)

local function drawTextInArea(text, font, color, x, y, w, h, backuptext)
	if not font then return end

	surface.SetFont(font)

	x = x or 0
	y = y or 0
	w = w or 0
	h = h or 0
	color = color or color_white

	text = tostring(text or "")
	backuptext = tostring(backuptext or "")

	if text == "" then return end

	local tw, th = surface.GetTextSize(text)
	if tw >= w then
		text = backuptext
	end

	if th >= h then
		text = backuptext
	end

	if text == "" then return end

	tw, th = surface.GetTextSize(text)
	if tw >= w then
		text = ""
	end

	if th >= h then
		text = ""
	end

	if text == "" then return end

	-- surface.SetDrawColor(255, 0, 0)
	-- surface.DrawRect(x, y, w, h)
	draw.SimpleText(text, font, x + w / 2, y + h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

SLIGWOLF_ADDON.EntityFunctions = {}
SLIGWOLF_ADDON.EntityFunctions.sligwolf_display = {
	emd_sd40_2 = function(f_ent, scale)
		local maxwidth = 22 / scale
		local maxheight = 10 / scale

		local number = f_ent:GetNWString("Number", defaultNumber)
		local color = f_ent:GetColor()

		drawTextInArea(number, fontDisplayNumber, color, -44, -20, maxwidth, maxheight, "404")
	end,
	emd_sd40_2_side = function(f_ent, scale)
		local maxwidth = 46 / scale
		local maxheight = 24 / scale

		local number = f_ent:GetNWString("Number", defaultNumber)
		local color = f_ent:GetColor()

		drawTextInArea(number, fontSideDisplayNumber, color, -92, -20, maxwidth, maxheight, "404")
	end,
}

local lightTableFront = {
	lights = {
		"^Light_FrontF",
		"^Glow_FrontF",
		"^Glow_BackF",
	},
	allowMidLights = false,
}

local lightTableBack = {
	lights = {
		"^Light_FrontB",
		"^Glow_FrontB",
		"^Glow_BackB",
	},
	allowMidLights = false,
}

function SLIGWOLF_ADDON:SetupTrain(vehicle, vat, customProperties)
	LIBCoupling.MarkAsTrailerMain(vehicle)

	local vehicleTable = vehicle:SligWolf_GetTable()
	vehicleTable.vehicleLights = lightTableFront
	vehicleTable.vehicleLightsFront = lightTableFront
	vehicleTable.vehicleLightsBack = lightTableBack

	vat.engine = false
	vat.speed = 0

	vat.sndIdle = self:SoundCreate(vehicle, "idle")
	vat.sndDrive = self:SoundCreate(vehicle, "drive")

	self:SoundEdit(vat.sndIdle, 0)
	self:SoundEdit(vat.sndDrive, 1)

	LIBEntities.CallOnRemove(vehicle, "Stop_Diesel_EMD_Drive_Idle", function()
		self:SoundEdit(vat.sndIdle, 0)
		self:SoundEdit(vat.sndDrive, 0)

		vat.sndIdle = nil
		vat.sndDrive = nil
	end)

	self:RegisterEntityDuplicatorModifier(vehicle, {
		copy = function(copiedEnt, data)
			data.Parts = {}
			local parts = data.Parts

			LIBEntities.ForEachFilteredChild(copiedEnt, "^Display_", function(f_ent, index, k, v)
				parts[k] = {
					Number = v:GetNWString("Number", defaultNumber),
				}
			end)
		end,

		pastedAll = function(pastedEnt, data)
			local parts = data.Parts or {}

			LIBEntities.ForEachFilteredChild(pastedEnt, "^Display_", function(f_ent, index, k, v)
				local part = parts[k] or {}

				v:SetNWString("Number", part.Number or defaultNumber)
			end)
		end
	})
end

function SLIGWOLF_ADDON:PostSetupTrain(vehicle, vat)
	vat.partWheelFront = LIBEntities.GetChildFromPath(vehicle, "Bogie01/AnimatedWheel")
	vat.partWheelBack = LIBEntities.GetChildFromPath(vehicle, "Bogie02/AnimatedWheel")

	self:SetupVehicleLights(vehicle)
	self:UpdateCabin(vehicle)
end

function SLIGWOLF_ADDON:SetupBogie(vehicle, vat)
	LIBCoupling.MarkAsTrailer(vehicle)

	vat.sndDrive = self:SoundCreate(vehicle, "drive")

	self:SoundEdit(vat.sndDrive, 1)

	LIBEntities.CallOnRemove(vehicle, "Stop_Diesel_EMD_Bogie_Drive", function()
		self:SoundEdit(vat.sndDrive, 0)

		vat.sndDrive = nil
	end)
end

function SLIGWOLF_ADDON:PostSetupBogie(vehicle, vat)
	vat.partWheel = LIBEntities.GetChild(vehicle, "AnimatedWheel")
end

function SLIGWOLF_ADDON:SpawnVehicle(ply, vehicle, vat, customProperties)
	if CLIENT then return end

	local componentListName = customProperties.componentListName
	local denyToolReload = vehicle.sligwolf_denyToolReload

	if vehicle.sligwolf_is_dieselemd_train then
		self:SetupTrain(vehicle, vat, customProperties)
	elseif vehicle.sligwolf_is_dieselemd_bogie then
		self:SetupBogie(vehicle, vat)
	end

	self:SetUpVehicleParts(
		vehicle,
		components[componentListName],
		denyToolReload,
		ply
	)
end

function SLIGWOLF_ADDON:SpawnVehicleFinished(vehicle, vat, ply)
	if CLIENT then return end

	if vehicle.sligwolf_is_dieselemd_train then
		self:PostSetupTrain(vehicle, vat)
	end

	if vehicle.sligwolf_is_dieselemd_bogie then
		self:PostSetupBogie(vehicle, vat)
	end
end

function SLIGWOLF_ADDON:EngineState(vehicle, vat, engineState)
	if not vehicle.sligwolf_is_dieselemd_train then return end

	if engineState == vat.engineOld then
		return
	end

	vat.engineOld = engineState

	if engineState then
		self:SoundEdit(vat.sndIdle, 1)
	else
		vat.speed = 0

		self:SoundEdit(vat.sndIdle, 0)
	end
end

function SLIGWOLF_ADDON:SetupVehicleLights(vehicle)
	local lightFront = LIBEntities.GetChild(vehicle, "Light_FrontForward")
	local connectorFront = LIBEntities.GetChildFromPath(vehicle, "Bogie01/Connector_Front")

	if IsValid(lightFront) then
		lightFront.sligwolf_linkedConnector = connectorFront
	end

	LIBEntities.ForEachFilteredChild(vehicle, "^Glow_FrontF", function(f_ent, index, k, v)
		v.sligwolf_linkedConnector = connectorFront
	end)

	LIBEntities.ForEachFilteredChild(vehicle, "^Glow_BackB", function(f_ent, index, k, v)
		v.sligwolf_linkedConnector = connectorFront
	end)

	local lightBack = LIBEntities.GetChild(vehicle, "Light_FrontBackward")
	local connectorBack = LIBEntities.GetChildFromPath(vehicle, "Bogie02/Connector_Back")

	if IsValid(lightBack) then
		lightBack.sligwolf_linkedConnector = connectorBack
	end

	LIBEntities.ForEachFilteredChild(vehicle, "^Glow_FrontB", function(f_ent, index, k, v)
		v.sligwolf_linkedConnector = connectorBack
	end)

	LIBEntities.ForEachFilteredChild(vehicle, "^Glow_BackF", function(f_ent, index, k, v)
		v.sligwolf_linkedConnector = connectorBack
	end)

	self:LightsUpdateGlows(vehicle)
end

function SLIGWOLF_ADDON:OnPostDisconnectTrailer(VehicleA, VehicleB, Dir)
	local trailerMainA = LIBCoupling.GetTrailerMainVehicle(VehicleA, true)
	local trailerMainB = LIBCoupling.GetTrailerMainVehicle(VehicleB, true)

	self:LightsUpdateGlows(trailerMainA)
	self:LightsUpdateGlows(trailerMainB)

	self:UpdateCabin(trailerMainA)
	self:UpdateCabin(trailerMainB)
end

function SLIGWOLF_ADDON:OnConnectTrailer(VehicleA, VehicleB, Dir)
	local trailerMainA = LIBCoupling.GetTrailerMainVehicle(VehicleA)
	if not IsValid(trailerMainA) then return end

	self:LightsUpdateGlows(trailerMainA)
	self:UpdateCabin(trailerMainA)
end

function SLIGWOLF_ADDON:IsCabinConnectedBackwards(vehicle, mainVehicle)
	local ang = mainVehicle:WorldToLocalAngles(vehicle:GetAngles())

	local diff = math.abs(ang.y)

	if diff > 75 then
		return true
	end

	return false
end

function SLIGWOLF_ADDON:SwitchCabin(vehicle, newCabinState)
	local vat = self:GetEntityTable(vehicle)
	vat.cabinState = newCabinState

	self:UpdateCabin(vehicle)
end

function SLIGWOLF_ADDON:UpdateCabin(vehicle)
	if not IsValid(vehicle) then
		return
	end

	local vat = self:GetEntityTable(vehicle)
	local cabinState = vat.cabinState

	local mainVehicle = LIBCoupling.GetTrailerMainVehicle(vehicle)
	if not IsValid(mainVehicle) then
		return
	end

	local trailerData = LIBCoupling.GetTrailerData(mainVehicle)

	local oldLightState = trailerData.lightState

	trailerData.lightState = false

	self:LightsUpdateGlows(mainVehicle)

	LIBCoupling.ForEachTrailerVehicles(mainVehicle, function(k, trailer)
		local vehicleTable = trailer:SligWolf_GetTable()
		local trailerVat = self:GetEntityTable(trailer)

		if self:IsCabinConnectedBackwards(trailer, mainVehicle) then
			vtrailerVatat.cabinState = not cabinState
		else
			trailerVat.cabinState = cabinState
		end

		if trailerVat.cabinState then
			vehicleTable.vehicleLights = vehicleTable.vehicleLightsBack
		else
			vehicleTable.vehicleLights = vehicleTable.vehicleLightsFront
		end
	end)

	trailerData.lightState = oldLightState

	self:LightsUpdateGlows(mainVehicle)
end

function SLIGWOLF_ADDON:TrainBehavior(ent, vat)
	local wheel1 = vat.partWheelFront
	local wheel2 = vat.partWheelBack
	local trace1 = LIBRail.IsBogieOnRail(wheel1)
	local trace2 = LIBRail.IsBogieOnRail(wheel2)

	wheel1:TurnOn(trace1)
	wheel2:TurnOn(trace2)

	local onRail = LIBRail.IsSystemOnRail(ent, LIBRail.ENUM_RAIL_CHECK_MODE_ALL)
	local speed = LIBVelocity.GetForwardVelocity(ent)
	local pitch = math.Clamp(math.abs(speed) * 0.125, 0, 175)

	if not onRail and not trace2 then
		pitch = 0
	end

	self:SoundEdit(vat.sndDrive, 2, pitch * 1.5, 0)
	self:SoundEdit(vat.sndIdle, 2, 100 + pitch / 1.5, 0)

	local frameTime = FrameTime()
	local autobrake = frameTime * CONSTANTS.numAutoBrake
	local acceleration = frameTime * CONSTANTS.numAcceleration
	local emergencyBrake = frameTime * CONSTANTS.numEmergencyBrake

	vat.speed = math.Clamp(vat.speed, -speedThreshold, speedThreshold)

	if not onRail then
		if vat.speed >= 2 then
			vat.speed = vat.speed - autobrake
		end
		if vat.speed <= -2 then
			vat.speed = vat.speed + autobrake
		end
	else
		if not vat.engine then return end

		local ply = ent:GetDriver()
		if IsValid(ply) then
			LIBVehicleControl.TrainSpeedOrder(ent, vat, ply, acceleration, emergencyBrake)
		end

		local phys = ent:GetPhysicsObject()
		if not LIBPhysics.IsValidPhysObject(phys) then return end

		local pressure = math.abs(math.Approach(vat.speed, speedThreshold, frameTime))

		phys:SetVelocity(ent:GetForward() * vat.speed - ent:GetUp() * (pressure / 40))
	end
end

function SLIGWOLF_ADDON:BogieBehavior(ent, vat)
	local delay = vat.thinkDelay or 0
	local now = CurTime()

	if delay > now then return end
	vat.thinkDelay = now + 0.2

	local onRail = LIBRail.IsBogieOnRail(ent)
	local speed = LIBVelocity.GetForwardVelocity(ent)
	local pitch = math.Clamp(math.abs(speed) * 0.125, 0, 175)

	if not onRail then
		pitch = 0
	end

	self:SoundEdit(vat.sndDrive, 2, pitch, 0)

	vat.partWheel:TurnOn(onRail)
end

if SERVER then
	function SLIGWOLF_ADDON:Think()
		self:ForEachInEntList("vehicles_train", function(addon, index, ent)
			if not LIBEntities.IsSpawnSystemFinished(ent) then return end

			local vat = self:GetEntityTable(ent)
			self:TrainBehavior(ent, vat)
		end)

		self:ForEachInEntList("vehicles_bogie", function(addon, index, ent)
			if not LIBEntities.IsSpawnSystemFinished(ent) then return end

			local vat = self:GetEntityTable(ent)
			self:BogieBehavior(ent, vat)
		end)
	end
end

function SLIGWOLF_ADDON:EnterVehicle(ply, vehicle, vat)
	if CLIENT then return end
	if not vehicle.sligwolf_is_dieselemd_train then return end

	LIBVehicle.VehicleSetEngineState(vehicle, true)
end

function SLIGWOLF_ADDON:LeaveVehicle(ply, vehicle, vat)
	if CLIENT then return end
	if not vehicle.sligwolf_is_dieselemd_train then return end

	LIBVehicle.VehicleSetEngineState(vehicle, false)
end

function SLIGWOLF_ADDON:KeyPress(ply, key)
	if not IsValid(ply) then return end
	local vehicle = ply:GetVehicle()

	if not IsValid(vehicle) then
		if key == IN_USE then
			self:PressButton(ply)
		end
	end
end

local menuName = "Train Menu"

function SLIGWOLF_ADDON:DieselEMDSetNumber(vehicle, textdata)
	local number = textdata[2] or defaultNumber

	if number == "" then
		number = defaultNumber
	end

	local valid = false

	LIBEntities.ForEachFilteredChild(vehicle, "^Display_", function(f_ent, index, k, v)
		v:SetNWString("Number", number)

		valid = true
	end)

	if not valid then return end

	return ""
end

function SLIGWOLF_ADDON:Chat(ply, text, tchat)
	if not IsValid(ply) then return end

	local textdata = string.Explode(" ", text) or {}
	local valid = false

	local vehicle = ply:GetVehicle()
	if not IsValid(vehicle) then return end
	if not vehicle.sligwolf_is_dieselemd_train then return end

	if textdata[1] == chatMenu then
		LIBNet.Start("dieselemd_menu")
		LIBNet.Send(ply)
		valid = true
	end

	if textdata[1] == chatDisplay then
		valid = self:DieselEMDSetNumber(vehicle, textdata)
	end

	if not valid then return end
	return ""
end

local dermaMenu = nil

LIBNet.Receive("dieselemd_menu", function(len)
	if SERVER then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local X, Y = ScrW() / 2 - 100, ScrH() / 2-10
	local posX = 20
	local wide = 160
	local height = 32

	local buttonPos = 32
	local add = 32
	local gap = 8

	if IsValid(dermaMenu) then
		dermaMenu:Remove()
	end

	dermaMenu = vgui.Create("DFrame")
	if not IsValid(dermaMenu) then return end

	dermaMenu:SetPos(X, Y)
	dermaMenu:SetSize(200, 124)
	dermaMenu:SetTitle(menuName)
	dermaMenu:SetVisible(true)
	dermaMenu:SetDraggable(true)
	dermaMenu:ShowCloseButton(true)
	dermaMenu:MakePopup()
	dermaMenu.Paint = function(self, w, h)
		draw.RoundedBox(8, 0, 0, w, h, Color(94, 97, 99, 255))
	end

	local textEntry = vgui.Create("DTextEntry", dermaMenu)
	LIBUtil.SetDFrameButtonProperties(textEntry, posX, buttonPos, wide, height)
	textEntry:SetText(defaultNumber)
	textEntry:SetTooltip("Enter a number for the train displays here.\n\nIf your entry is to long, the display will show the following:\nFor invalid number: 404")
	buttonPos = buttonPos + add + gap

	local button = vgui.Create("DButton", dermaMenu)
	LIBUtil.SetDFrameButtonProperties(button, posX, buttonPos, wide, height, "Accept")
	buttonPos = buttonPos + add + gap

	function button:DoClick()
		local entry = textEntry:GetText()
		local text = chatDisplay .. " " .. entry
		ply:ConCommand("say " .. text)
	end
end)

return true


