-- oink.industries
-- lua source: addons/ark_camera/lua/catmullromcams/stools/sh_hitchcock_effect.lua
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

CatmullRomCams.SToolMethods.HitchcockEffect = STool

local function Calc(width, end_fov)
	return (width / (2 * math.tan(math.pi * (end_fov / 360))))
end

local function MakeLabel()
	return ("Distance required for shot: " .. Calc(STool.DurationSlider:GetValue(), STool.EndFOVSlider:GetValue()) .. " Meters")
end

local function CreateNode(ply, plyID, key, pos, ang, fov, width)
	local track_index = #CatmullRomCams.Tracks[plyID][key] + 1
	local camera = ents.Create("sent_catmullrom_camera")
	if not (camera and camera.IsValid and camera:IsValid()) then return end

	camera:SetAngles(ang)
	camera:SetPos(pos)
	camera:Spawn()

	camera:SetPlayer(ply)

	CatmullRomCams.Tracks[plyID][key][track_index - 1]:DeleteOnRemove(camera)
	CatmullRomCams.Tracks[plyID][key][track_index - 1]:SetNWEntity("ChildCamera", camera)

	CatmullRomCams.Tracks[plyID][key][track_index] = camera

	camera:SetFaceTravelDir(false)

	camera:SetBankOnTurn(false)
	camera:SetBankDeltaMax(1)
	camera:SetBankMultiplier(1)

	camera:SetZoom(fov)
	camera:SetEnableRoll(false)
	camera:SetRoll(0)

	camera:SetNWEntity("MasterController", CatmullRomCams.Tracks[plyID][key][1])

	camera.UndoData = {}
	camera.UndoData.PID = plyID
	camera.UndoData.Key = key
	camera.UndoData.TrackIndex = track_index

	ply:AddCleanup("catmullrom_cameras", camera)

	return {camera, constraint.NoCollide(camera, CatmullRomCams.Tracks[plyID][key][1], 0, 0)}
end

function STool.CheckDistances(pos, aim, dist, ply)
	local endpos = pos + (aim * (CatmullRomCams.SH.MetersToUnits(dist) * -1 - 20))
	local trace  = {}
	trace.start  = pos
	trace.endpos = endpos
	trace.mask   = MASK_NPCWORLDSTATIC

	trace = util.TraceLine(trace)

	local dist_a   = CatmullRomCams.SH.UnitsToMeters(pos:Distance(trace.HitPos))

	if (trace.Fraction == 1) then return true end
	local TextA = "Error: You do not have enough clearance room to make this shot!"
	local TextB = "Error: Clearance is " .. math.Round(dist_a) .. " of " .. math.Round(dist) .. " meters. An additional " .. ((1 - trace.Fraction) * dist) .. " meters is required."

	ply:SendLua("GAMEMODE:AddNotify('" .. TextA .. "', NOTIFY_GENERIC, 10)")
	ply:SendLua("GAMEMODE:AddNotify('" .. TextB .. "', NOTIFY_GENERIC, 10)")

	ply:SendLua("surface.PlaySound('ambient/water/drip" .. math.random(1, 4) .. ".wav')")
end

local function UndoHitchcock(ent)
	if ent and ent.IsValid and ent:IsValid() and ent.SetHitchcockEffect then
		ent:SetHitchcockEffect(nil)
	end
end

function STool.LeftClick(self, trace)
	if not self:ValidTrace(trace) then return end

	local ply   = self:GetOwner()
	local plyID = ply:UniqueID()
	local pos   = trace.Entity:GetPos()
	local aim   = trace.Entity:GetForward()
	local ang   = trace.Entity:GetAngles()
	local fov   = self:GetClientNumber("endfov")
	local width = self:GetClientNumber("width")
	local dist  = Calc(width, fov)

	if not STool.CheckDistances(pos, aim, dist, ply) then return end
	if CLIENT then return true end

	local key = trace.Entity.UndoData.Key

	trace.Entity:SetHitchcockEffect(width)

	undo.Create("CatmullRomCamsHitchcockEffect")
		for i = 1, 2 do
			local pos = (i == 1) and (pos + (aim * CatmullRomCams.SH.MetersToUnits(dist) * -1)) or (pos + (aim * (CatmullRomCams.SH.MetersToUnits(dist) * -1 - 20)))
			local tbl = CreateNode(ply, plyID, key, pos, ang, fov, width)

			undo.AddEntity(tbl[1])
			undo.AddEntity(tbl[2])
		end

		undo.AddFunction(UndoHitchcock, trace.Entity)
		undo.SetPlayer(ply)
	undo.Finish()

	return true
end

function STool.RightClick(self, trace)
end

function STool.Reload(self, trace)
end

function STool.Think(self)
end

function STool.BuildCPanel(panel)
	STool.DurationSlider = panel:AddControl("Slider", {Label = "Scene Width (Meters): ",          Type = "Float", Min = "0.1", Max = "25",  Command = "catmullrom_camera_hitchcock_width"})
	STool.EndFOVSlider   = panel:AddControl("Slider", {Label = "End FOV: ", Type = "Float", Min = "0.1", Max = "110", Command = "catmullrom_camera_hitchcock_endfov"})
	STool.ETDLabel       = panel:AddControl("Label",  {Text = MakeLabel(), Description = "How much space do we need for this shot?"})

	function STool.DurationSlider:OnValueChanged(val)
		return STool.ETDLabel:SetText(MakeLabel())
	end

	function STool.EndFOVSlider:OnValueChanged(val)
		return STool.ETDLabel:SetText(MakeLabel())
	end
end

