-- oink.industries
-- lua source: addons/ark_camera/lua/catmullromcams/stools/sh_layout.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

local STool = {}

CatmullRomCams.SToolMethods.Layout  = STool
CatmullRomCams.SToolMethods.ToolObj = nil

function STool.LeftClick(self, trace)
	local ply   = self:GetOwner()

	trace = {}
	trace.start  = ply:GetShootPos()
	trace.endpos = trace.start + (ply:GetAimVector() * 99999999)
	trace.filter = ply
	trace = util.TraceLine(trace)

	local key = self:GetClientNumber("key")

	if key == -1 then ply:ChatPrint("You must assign a key to the camera before spawning it!") return false end
	if CLIENT then    return true  end

	local plyID = ply:UniqueID()

	local facetraveldir   = (self:GetClientNumber("facetraveldir") == 1)

	local bank_on_turn    = (self:GetClientNumber("bankonturn") == 1)
	local bank_delta_max  =  self:GetClientNumber("bankdelta_max")
	local bank_multiplyer =  self:GetClientNumber("bank_multi")

	local zoom = self:GetClientNumber("zoom")

	local roll_enabled = (self:GetClientNumber("enable_roll") == 1)
	local roll         =  self:GetClientNumber("roll")

	if trace.Entity then
		if trace.Entity:IsPlayer() then return end

		if (trace.Entity:GetClass() == "sent_catmullrom_camera") and (ply:GetShootPos():Distance(trace.HitPos) < 512) then
			trace.Entity:SetFaceTravelDir(facetraveldir)
			print(bank_on_turn)

			trace.Entity:SetBankOnTurn(bank_on_turn)
			trace.Entity:SetBankDeltaMax(bank_delta_max)
			trace.Entity:SetBankMultiplier(bank_multiplyer)
			print(trace.Entity.BankOnTurn)
			trace.Entity:SetZoom(zoom or 75)

			trace.Entity:SetEnableRoll(roll_enabled)
			trace.Entity:SetRoll(roll)

			return true
		end
	end

	CatmullRomCams.Tracks[plyID]      = CatmullRomCams.Tracks[plyID]      or {}
	CatmullRomCams.Tracks[plyID][key] = CatmullRomCams.Tracks[plyID][key] or {}

	local track_index = #CatmullRomCams.Tracks[plyID][key] + 1
	print(track_index)
	local camera = ents.Create("sent_catmullrom_camera")
	if not (camera and camera.IsValid and camera:IsValid()) then return end

	local ang = ply:EyeAngles()
	ang.r = (self:GetClientNumber("enable_roll") == 1) and roll or 0

	camera:SetAngles(ang)
	camera:SetPos(trace.StartPos)
	camera:Spawn()

	camera:SetPlayer(ply)

	if CatmullRomCams.Tracks[plyID][key][track_index - 1] and CatmullRomCams.Tracks[plyID][key][track_index - 1]:IsValid() then
		CatmullRomCams.Tracks[plyID][key][track_index - 1]:DeleteOnRemove(camera)
		CatmullRomCams.Tracks[plyID][key][track_index - 1]:SetNWEntity("ChildCamera", camera)
	else
		camera:SetNWBool("IsMasterController", true)
		camera:SetNWEntity("ControllingPlayer", ply)

		camera:SetKey(key)

		numpad.OnDown(ply, key, "CatmullRomCamera_Toggle", camera)
	end

	CatmullRomCams.Tracks[plyID][key][track_index] = camera

	camera:SetFaceTravelDir(facetraveldir)

	camera:SetBankOnTurn(bank_on_turn)
	camera:SetBankDeltaMax(bank_delta_max)
	camera:SetBankMultiplier(bank_multiplyer)

	camera:SetZoom(zoom or 75)
	camera:SetEnableRoll(roll_enabled)
	camera:SetRoll(roll)

	camera:SetNWEntity("MasterController", CatmullRomCams.Tracks[plyID][key][1])

	camera.UndoData = {}
	camera.UndoData.PID = plyID
	camera.UndoData.Key = key
	camera.UndoData.TrackIndex = track_index

	undo.Create("CatmullRomCamera")
		undo.AddEntity(camera)

		if track_index ~= 1 then
			undo.AddEntity(constraint.NoCollide(camera, CatmullRomCams.Tracks[plyID][key][1], 0, 0))
		end

		undo.SetPlayer(ply)
	undo.Finish()

	ply:AddCleanup("catmullrom_cameras", camera)

	return true, camera
end

function STool.RightClick(self, trace)

	if CLIENT then return true end

	local ply = self:GetOwner()

	if ply:KeyDown(IN_SPEED) and self:ValidTrace(trace) then
		ply:ConCommand("catmullrom_camera_facetraveldir " .. (trace.Entity.FaceTravelDir and 1 or 0) .. "\n")

		ply:ConCommand("catmullrom_camera_bankonturn "    .. (trace.Entity.BankOnTurn and 1 or 0) .. "\n")
		ply:ConCommand("catmullrom_camera_bankdelta_max " .. (trace.Entity.DeltaBankMax or 1) .. "\n")
		ply:ConCommand("catmullrom_camera_bank_multi "    .. (trace.Entity.DeltaBankMulti or 1) .. "\n")

		ply:ConCommand("catmullrom_camera_zoom "        .. (trace.Entity.Zoom or 75) .. "\n")

		ply:ConCommand("catmullrom_camera_enable_roll " .. (trace.Entity.EnableRoll and 1 or 0) .. "\n")
		ply:ConCommand("catmullrom_camera_roll "        .. (trace.Entity.Roll or 0) .. "\n")

		return true
	end

	local _, camera = self:LeftClick(trace)
	if not (camera and camera.IsValid and camera:IsValid()) then return end

	if trace.Entity:IsWorld() then
		camera:SetTracking(ply, trace.Entity:WorldToLocal(trace.HitPos))
	else
		camera:SetTracking(trace.Entity, trace.Entity:WorldToLocal(trace.HitPos))
	end

	return true
end

function STool.Reload(self, trace)
	if not self:ValidTrace(trace) then return end
	if CLIENT then return true end

	local ply = self:GetOwner()

	if ply:KeyDown(IN_SPEED) then
		ply:ConCommand("catmullrom_camera_facetraveldir 0\n")

		ply:ConCommand("catmullrom_camera_bankonturn 0\n")
		ply:ConCommand("catmullrom_camera_bankdelta_max 1\n")
		ply:ConCommand("catmullrom_camera_bank_multi 1\n")

		ply:ConCommand("catmullrom_camera_zoom 75\n")

		ply:ConCommand("catmullrom_camera_enable_roll 0\n")
		ply:ConCommand("catmullrom_camera_roll 0\n")
	else
		trace.Entity:SetFaceTravelDir(false)

		trace.Entity:SetBankOnTurn(false)
		trace.Entity:SetBankDeltaMax(1)
		trace.Entity:SetBankMultiplier(1)

		trace.Entity:SetZoom(75)

		trace.Entity:SetEnableRoll(false)
		trace.Entity.SetRoll(0)
	end

	return true
end

function STool.Think(self)
	if SERVER then return end

	CatmullRomCams.SToolMethods.ToolObj = self
end

function STool.BuildCPanel(panel)

	panel:AddControl("Numpad",   {Label = "Track Trigger Key: ", Command = "catmullrom_camera_key", ButtonSize = 22})

	panel:AddControl("CheckBox", {Label = "Face Direction Of Travel: ", Description = "Should the cameras face the direction in which they are moving?", Command = "catmullrom_camera_facetraveldir"})

	panel:AddControl("CheckBox", {Label = "Bank While Turning: ", Description = "(Requires Face-Direction-Of-Travel) Should the cameras bank/roll when they turn?",                                                                      Command = "catmullrom_camera_bankonturn"})
	panel:AddControl("Slider",   {Label = "Bank Delta: ",         Description = "(Change Speed Max) How fast is the maximum we should be able to bank in one frame? (1 = As much as we want.)", Type = "Float", Min = "0.01", Max = "1", Command = "catmullrom_camera_bankdelta_max"})
	panel:AddControl("Slider",   {Label = "Bank Multiplier: ",    Description = "(Magnify Banking Effect) How much should we multiply the amount we bank in one frame? (1 = No change.)",       Type = "Float", Min = "0.01", Max = "5", Command = "catmullrom_camera_bank_multi"})

	panel:AddControl("Slider",   {Label = "Zoom: ", Description = "Default is 75. Press 'USE' (typically 'e' on your keyboard) to reset Zoom & Roll.", Type = "Float", Min = ".1", Max = "110",   Command = "catmullrom_camera_zoom"})

	panel:AddControl("CheckBox", {Label = "Enable Roll: ", Description = "ROLL-UP-THE-RIM-TO-WIN! Caution! This overrides bank-on-turn.", Command = "catmullrom_camera_enable_roll"})
	panel:AddControl("Slider",   {Label = "Roll: ",        Description = "DO A BARREL ROLL! Beware! Make sure you add a node with '0' if you just want to make part of the track rolling;\nOtherwise the camera will jump!", Type = "Float", Min = "-180", Max = "180", Command = "catmullrom_camera_roll"})

end

