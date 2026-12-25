-- oink.industries
-- lua source: lua/sligwolf_addons/metrotrain/init.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

local SLIGWOLF_BASECHECK = include("sligwolf_addons/basecheck.lua")

if not SLIGWOLF_BASECHECK then
	return
end

SLIGWOLF_BASECHECK.Addonname = "metrotrain"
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
local LIBConstraints = SligWolf_Addons.Constraints
local LIBEntities = SligWolf_Addons.Entities
local LIBPosition = SligWolf_Addons.Position
local LIBVelocity = SligWolf_Addons.Velocity
local LIBCoupling = SligWolf_Addons.Coupling
local LIBPhysics = SligWolf_Addons.Physics
local LIBVehicle = SligWolf_Addons.Vehicle
local LIBModel = SligWolf_Addons.Model
local LIBRail = SligWolf_Addons.Rail
local LIBUtil = SligWolf_Addons.Util
local LIBFont = SligWolf_Addons.Font
local LIBNet = SligWolf_Addons.Net

SLIGWOLF_ADDON.Author = "SligWolf"
SLIGWOLF_ADDON.NiceName = "Metro Train"
SLIGWOLF_ADDON.Version = "1.1.0"
SLIGWOLF_ADDON.hooks = {
	Chat = "PlayerSay",
}

SLIGWOLF_ADDON:LuaInclude("vehicleorder.lua")
SLIGWOLF_ADDON:LuaInclude("sound.lua")
SLIGWOLF_ADDON:LuaInclude("theme.lua")

LIBNet.AddNetworkString("metrotrain_menu")

local components = SLIGWOLF_ADDON:LuaIncludeSimple("vehicleparts.lua")
local buildSnd = SLIGWOLF_ADDON:GetSoundScriptName("build")

local fontDisplayText = LIBFont.AddFont(18, 600, "Arial")
local speedThreshold = LIBVelocity.GetUPSSpeed(90)

local defaultText = "37 - To Nowhere"

local chatMenu = "!sligwolf_metrotrain_menu"
local chatDisplay = "!sligwolf_metrotrain"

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
	br483c_front = function(f_ent, scale)
		local maxwidth = 43 / scale
		local maxheight = 6 / scale

		local station = f_ent:GetNWString("Station", defaultText)
		local color = f_ent:GetColor()

		drawTextInArea(station, fontDisplayText, color, 0, 0, maxwidth, maxheight, "Too long!")
	end,
}

local lightTableFront = {
	lights = {
		"^Light_Front",
		"^Glow_Front",
	},
	allowMidLights = false,
}

local lightTableBack = {
	lights = {
		"^Glow_Back",
	},
	allowMidLights = false,
}

function SLIGWOLF_ADDON:SetupTrain(vehicle, vat, customProperties)
	local affiliation = customProperties.vehicleAffiliation or ""

	LIBCoupling.MarkAsTrailerMain(vehicle)

	local vehicleTable = vehicle:SligWolf_GetTable()
	vehicleTable.vehicleLights = lightTableFront
	vehicleTable.vehicleLightsFront = lightTableFront
	vehicleTable.vehicleLightsBack = lightTableBack

	if affiliation == "front" then
		vehicleTable.vehicleLights = lightTableFront
		vat.activeTrain = true
	else
		vehicleTable.vehicleLights = lightTableBack
		vat.activeTrain = false
	end

	vat.speed = 0
	vat.affiliation = affiliation

	vat.sndDrive = self:SoundCreate(vehicle, "drive")

	self:SoundEdit(vat.sndDrive, 1)

	if affiliation ~= "middle" then
		vat.engine = false
		vat.sndIdle = self:SoundCreate(vehicle, "idle")

		self:SoundEdit(vat.sndIdle, 0)
	end

	LIBEntities.CallOnRemove(vehicle, "Stop_MetroBR483_Drive", function()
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
					Station = v:GetNWString("Station", defaultText),
					Color = v:GetColor(),
				}
			end)
		end,

		pastedAll = function(pastedEnt, data)
			local parts = data.Parts or {}

			LIBEntities.ForEachFilteredChild(pastedEnt, "^Display_", function(f_ent, index, k, v)
				local part = parts[k] or {}

				v:SetNWString("Station", part.Station or defaultText)
				v:SetColor(part.Color or colorDisplay)
			end)
		end
	})
end

function SLIGWOLF_ADDON:PostSetupTrain(vehicle, vat)
	vat.partWheel01 = LIBEntities.GetChildFromPath(vehicle, "Bogie01/AnimatedWheel")
	vat.partWheel02 = LIBEntities.GetChildFromPath(vehicle, "Bogie02/AnimatedWheel")

	self:SetupVehicleLights(vehicle)

	if vat.affiliation ~= "front" then return end

	self:EntityTimerOnce(vehicle, "AssembleTrainAfterAutoConnect", 0.15, function(thisEnt)
		self:AssembleTrain(thisEnt)
	end)
end

function SLIGWOLF_ADDON:SetupBogie(vehicle, vat)
	vat.sndDrive = self:SoundCreate(vehicle, "drive")
	self:SoundEdit(vat.sndDrive, 4, 0, 0, 0.5, 0)

	LIBEntities.CallOnRemove(vehicle, "Stop_MetroBR483_Bogie_Drive", function()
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

	if vehicle.sligwolf_is_metrotrain_train then
		self:SetupTrain(vehicle, vat, customProperties)
	elseif vehicle.sligwolf_is_metrotrain_bogie then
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

	if vehicle.sligwolf_is_metrotrain_train then
		self:PostSetupTrain(vehicle, vat)
	end

	if vehicle.sligwolf_is_metrotrain_bogie then
		self:PostSetupBogie(vehicle, vat)
	end
end

function SLIGWOLF_ADDON:EngineState(vehicle, vat, engineState)
	if not vehicle.sligwolf_is_metrotrain_train then return end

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
	local lightFront = LIBEntities.GetChild(vehicle, "Light_Front")
	local glowFront = LIBEntities.GetChild(vehicle, "Glow_Front")
	local connectorFront = LIBEntities.GetChild(vehicle, "Connector_Front")

	if IsValid(lightFront) then
		lightFront.sligwolf_linkedConnector = connectorFront
	end

	if IsValid(glowFront) then
		glowFront.sligwolf_linkedConnector = connectorFront
	end

	self:LightsUpdateGlows(vehicle)
end

function SLIGWOLF_ADDON:OnConnectTrailer(VehicleA, VehicleB, Dir)
	local trailerMainA = LIBCoupling.GetTrailerMainVehicle(VehicleA)
	if not IsValid(trailerMainA) then return end

	self:LightsUpdateGlows(trailerMainA)
end

local function SetPosAngForRagdollObj2(ragdoll, objId, veh, name)
	local pos, ang = LIBPosition.GetAttachmentPosAng(veh, name)

	local obj = ragdoll:GetPhysicsObjectNum(objId)

	obj:SetAngles(ang)
	obj:SetPos(pos, true)
end

local function RemoveStalk(veh)
	local ent = LIBEntities.GetChild(veh, "Prop_Stalk")
	if not IsValid(ent) then
		return
	else
		ent:Remove()
	end
end

function SLIGWOLF_ADDON:AssembleTrain(headVeh)
	if CLIENT then return end

	local continueBuildingTrain = false
	local ply = headVeh:GetDriver()

	LIBCoupling.ForEachTrailerVehicles(headVeh, function(k, trailer)
		LIBEntities.EnableMotion(trailer, false)
		LIBCoupling.AutoConnect(trailer, ply)

		local trailerVat = self:GetEntityTable(trailer)

		if IsValid(trailerVat.bendi) then
			trailerVat.bendi:Remove()
		end
	end)

	LIBCoupling.ForEachTrailerVehicles(headVeh, function(k, trailer)
		local trailerVat = self:GetEntityTable(trailer)

		if trailerVat.affiliation == "back" then
			continueBuildingTrain = true
		end
	end)

	if not continueBuildingTrain then
		LIBEntities.EnableMotion(headVeh, true)

		return
	end

	self:EntityTimerOnce(headVeh, "StartAssemble", 0.2, function()
		LIBCoupling.ForEachTrailerVehicles(headVeh, function(k, trailer)
			RemoveStalk(trailer)

			local con = LIBEntities.GetChild(trailer, "Connector_Back")
			if not IsValid(con) then return end

			con:Connect()

			local trailerVat = self:GetEntityTable(trailer)
			if trailerVat.affiliation == "back" then return end

			if IsValid(trailerVat.bendi) then return end

			local otherTrailer = nil

			local possibleTrailer = ents.FindInSphere(trailer:GetPos(), 64)
			for _, v in pairs(possibleTrailer) do
				if v == trailer then continue end
				if not v.sligwolf_vehicle then continue end
				if not v.sligwolf_is_metrotrain_train then continue end

				otherTrailer = v
			end

			if not IsValid(otherTrailer) then return end

			local trailerOwner = LIBEntities.GetOwner(trailer)

			local ent = self:MakeEntEnsured("prop_ragdoll", trailerOwner, trailer, "Bendi")
			if not IsValid(ent) then return end

			LIBModel.SetModel(ent, "models/sligwolf/metrotrain/br483/class_regular/joint.mdl")

			ent:SetAngles(trailer:GetAngles() + Angle(0, 90, 0))
			ent:SetPos(trailer:GetPos())
			ent:Spawn()
			ent:Activate()
			ent:SetCollisionGroup(COLLISION_GROUP_WORLD)

			ent.DoNotDuplicate = true
			ent.sligwolf_blockAllTools = false
			ent:SetNWBool("sligwolf_blockAllTools", false)

			SetPosAngForRagdollObj2(ent, 0, trailer, "jointpos_front")
			SetPosAngForRagdollObj2(ent, 1, otherTrailer, "jointpos_back")

			LIBConstraints.Weld(trailer, ent, {
				bone1 = 0,
				bone2 = 0,
				forcelimit = 0,
				nocollide = true,
			})

			LIBConstraints.Weld(otherTrailer, ent, {
				bone1 = 0,
				bone2 = 1,
				forcelimit = 0,
				nocollide = true,
			})

			LIBConstraints.NoCollide(trailer, otherTrailer)

			LIBEntities.RemoveEntitiesOnDelete(trailer, ent)
			LIBEntities.RemoveEntitiesOnDelete(otherTrailer, ent)

			trailerVat.bendi = ent

			ent:EmitSound(buildSnd)
		end)

		self:EntityTimerOnce(headVeh, "UnfreezeTrains", 0.01, function()
			LIBCoupling.ForEachTrailerVehicles(headVeh, function(k, trailer)
				LIBEntities.EnableMotion(trailer, true)
			end)
		end)
	end)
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

		if trailerVat.affiliation == "middle" then return end

		trailerVat.cabinState = cabinState

		if trailerVat.affiliation == "front" then
			if trailerVat.cabinState then
				vehicleTable.vehicleLights = vehicleTable.vehicleLightsBack
			else
				vehicleTable.vehicleLights = vehicleTable.vehicleLightsFront
			end
		else
			if trailerVat.cabinState then
				vehicleTable.vehicleLights = vehicleTable.vehicleLightsFront
			else
				vehicleTable.vehicleLights = vehicleTable.vehicleLightsBack
			end
		end
	end)

	trailerData.lightState = oldLightState

	self:LightsUpdateGlows(mainVehicle)

	self:EntityTimerNextFrame(mainVehicle, "UpdateCabinControls", function()
		self:UpdateCabinControls(mainVehicle)
	end)
end

function SLIGWOLF_ADDON:UpdateCabinControls(vehicle)
	if not IsValid(vehicle) then return end

	local vat = self:GetEntityTable(vehicle)
	vat.activeTrain = false

	LIBCoupling.ForEachTrailerVehicles(vehicle, function(k, trailer)
		if vehicle == trailer then return end

		local trailerVat = self:GetEntityTable(trailer)
		if trailerVat.affiliation == "middle" then return end

		trailerVat.activeTrain = true
	end)
end

function SLIGWOLF_ADDON:TrainBehavior(ent, vat)
	local onRail = LIBRail.IsSystemOnRail(ent, LIBRail.ENUM_RAIL_CHECK_MODE_ANY)

	local Speed = math.abs(LIBVelocity.GetForwardVelocity(ent))
	local pitch = math.Clamp(Speed * 0.125, 0, 175)

	if not onRail then
		pitch = 0
	end

	self:SoundEdit(vat.sndDrive, 2, pitch, 0)
	self:SoundEdit(vat.sndIdle, 2, 100 + pitch / 2, 0)

	local wheel1 = vat.partWheel01
	local wheel2 = vat.partWheel02

	if wheel1 then
		-- front and back only
		wheel1:TurnOn(LIBRail.IsBogieOnRail(wheel1))
	end

	if wheel2 then
		-- front and middle only
		wheel2:TurnOn(LIBRail.IsBogieOnRail(wheel2))
	end

	if not vat.activeTrain then return end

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
	self:SoundEdit(vat.sndIdle, 2, 100 + pitch / 2, 0)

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
	if not vehicle.sligwolf_is_metrotrain_train then return end
	if not vat.activeTrain then return end

	LIBVehicle.VehicleSetEngineState(vehicle, true)
end

function SLIGWOLF_ADDON:LeaveVehicle(ply, vehicle, vat)
	if CLIENT then return end
	if not vehicle.sligwolf_is_metrotrain_train then return end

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

function SLIGWOLF_ADDON:MetrotrainSetDestination(vehicle, textdata)
	textdata = string.Replace(textdata, chatDisplay .. " ", "")

	if textdata == "" then
		textdata = defaultText
	end

	local valid = false

	LIBEntities.ForEachFilteredChild(vehicle, "^Display_", function(f_ent, index, k, v)
		if IsValid(v) then
			v:SetNWString("Station", textdata)

			valid = true
		end
	end)

	LIBCoupling.ForEachTrailerVehicles(vehicle, function(key, trailer)
		LIBEntities.ForEachFilteredChild(trailer, "^Display_", function(f_ent, index, k, v)
			if IsValid(v) then
				v:SetNWString("Station", textdata)

				valid = true
			end
		end)
	end)

	if not valid then return end
	return ""
end

function SLIGWOLF_ADDON:Chat(ply, text, tchat)
	if not IsValid(ply) then return end

	local textdata = string.StartsWith(text, chatDisplay)
	local valid = false

	local vehicle = ply:GetVehicle()
	if not IsValid(vehicle) then return end
	if not vehicle.sligwolf_is_metrotrain_train then return end

	if textdata and text == chatMenu then
		LIBNet.Start("metrotrain_menu")
		LIBNet.Send(ply)
		valid = true
	end

	if textdata and text ~= chatDisplay then
		valid = self:MetrotrainSetDestination(vehicle, text)
	end

	if not valid then return end
	return ""
end

local dermaMenu = nil

LIBNet.Receive("metrotrain_menu", function(len)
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

	textEntry:SetText(defaultText)
	textEntry:SetTooltip("Enter a number and destination for the complete metro train displays here.\n\nIf your entry is to long, the display will show: To Long!")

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


