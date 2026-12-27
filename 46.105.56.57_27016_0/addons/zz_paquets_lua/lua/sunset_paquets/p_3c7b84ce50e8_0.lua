-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_3c7b84ce50e8.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_svmod/lua/","svmod/health/sh_parts.lua",[=[
hook.Add("SV_LoadVehicle", "SV_LoadVehicle_Parts", function(veh)
	for _, p in ipairs(veh.SV_Data.Parts) do
		if p.Type == "engine" then
			p.GetHealth = function()
				return veh:SV_GetHealth()
			end
			p.SetHealth = function(_, value)
				veh:SV_SetHealth(value)
			end
		elseif p.Type == "wheel_fl" then
			p.WheelID = veh:SV_GetWheelID("wheel_fl")
			p.GetHealth = function()
				return veh:SV_GetWheelFLHealth()
			end
			p.SetHealth = function(_, value)
				veh:SV_SetWheelFLHealth(math.Clamp(value, 0, 100))
			end
		elseif p.Type == "wheel_fr" then
			p.WheelID = veh:SV_GetWheelID("wheel_fr")
			p.GetHealth = function()
				return veh:SV_GetWheelFRHealth()
			end
			p.SetHealth = function(_, value)
				veh:SV_SetWheelFRHealth(math.Clamp(value, 0, 100))
			end
		elseif p.Type == "wheel_rl" then
			p.WheelID = veh:SV_GetWheelID("wheel_rl")
			p.GetHealth = function()
				return veh:SV_GetWheelRLHealth()
			end
			p.SetHealth = function(_, value)
				veh:SV_SetWheelRLHealth(math.Clamp(value, 0, 100))
			end
		elseif p.Type == "wheel_rr" then
			p.WheelID = veh:SV_GetWheelID("wheel_rr")
			p.GetHealth = function()
				return veh:SV_GetWheelRRHealth()
			end
			p.SetHealth = function(_, value)
				veh:SV_SetWheelRRHealth(math.Clamp(value, 0, 100))
			end
		end
	end
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/health/sh_wheel.lua",[=[
hook.Add("SV_LoadVehicle", "SV_InitWheels", function(veh)
	for _, v in ipairs(veh:GetAttachments()) do
		if v.name == "wheel_fl" then
			veh.SV_WheelFrontLeftID = v.id
		elseif v.name == "wheel_fr" then
			veh.SV_WheelFrontRightID = v.id
		elseif v.name == "wheel_rl" then
			veh.SV_WheelRearLeftID = v.id
		elseif v.name == "wheel_rr" then
			veh.SV_WheelRearRightID = v.id
		end
	end
end)

function SVMOD.Metatable:SV_GetWheelFLHealth()
	local veh = self:SV_GetDriverSeat()
	return veh:GetNW2Int("SV_WheelFLHealth", 0)
end

function SVMOD.Metatable:SV_GetWheelFRHealth()
	local veh = self:SV_GetDriverSeat()
	return veh:GetNW2Int("SV_WheelFRHealth", 0)
end

function SVMOD.Metatable:SV_GetWheelRLHealth()
	local veh = self:SV_GetDriverSeat()
	return veh:GetNW2Int("SV_WheelRLHealth", 0)
end

function SVMOD.Metatable:SV_GetWheelRRHealth()
	local veh = self:SV_GetDriverSeat()
	return veh:GetNW2Int("SV_WheelRRHealth", 0)
end

function SVMOD.Metatable:SV_IsWheelFLPunctured()
	return self:GetNW2Bool("SV_IsWheelFLPunctured", false)
end

function SVMOD.Metatable:SV_IsWheelFRPunctured()
	return self:GetNW2Bool("SV_IsWheelFRPunctured", false)
end

function SVMOD.Metatable:SV_IsWheelRLPunctured()
	return self:GetNW2Bool("SV_IsWheelRLPunctured", false)
end

function SVMOD.Metatable:SV_IsWheelRRPunctured()
	return self:GetNW2Bool("SV_IsWheelRRPunctured", false)
end

function SVMOD.Metatable:SV_GetWheelID(type)
	for _, v in ipairs(self:GetAttachments()) do
		if v.name == type then
			return v.id
		end
	end
end

function SVMOD.Metatable:SV_GetNearestWheel(pos)
	local bestWheel
	local bestDistance = 999999

	for _, part in ipairs(self.SV_Data.Parts) do
		if part.WheelID then
			local distance = part.Position:DistToSqr(pos)
			if distance < bestDistance then
				bestWheel = part.WheelID
				bestDistance = distance
			end
		end
	end

	return bestWheel, bestDistance
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/horn/cl_horn.lua",[=[
-- @class SVMOD
-- @clientside

-- Sets the horn state of the vehicle driven by the player.
-- @tparam boolean result True for honking
function SVMOD:SetHornState(value)
	local Vehicle = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(Vehicle) or not Vehicle:SV_IsDriverSeat() then return end

	if not value then
		value = false
	end

	net.Start("SV_SetHornState")
	net.WriteBool(value)
	net.SendToServer()
end

-- SUNSET PERF 29/10/2026 : corps du message SV_TurnHorn mis dans une fonction, pour que
-- cl_vehicles.lua applique de la meme facon l'etat publie en NW2 ("SV_Klaxon").
function SVMOD:SV_EtatKlaxon(Vehicle, State)
	if State then
		Vehicle.SV_States.Horn = true

		-- SUNSET 25/09/2026 : un 2e « klaxon on » (resynchro) ecrasait l'ancien son sans
		-- l'arreter -> klaxon bloque pour toujours
		if Vehicle.SV_HornSound then
			Vehicle.SV_HornSound:Stop()
		end

		Vehicle.SV_HornSound = CreateSound(Vehicle, "svmod/horn/" .. (Vehicle.SV_Data.Sounds.Horn or "normal") .. ".wav")
		Vehicle.SV_HornSound:SetSoundLevel(75)
		Vehicle.SV_HornSound:Play()
		Vehicle.SV_HornSound:ChangePitch(100, 0)
		timer.Simple(0.1, function()
			if Vehicle.SV_HornSound then
				Vehicle.SV_HornSound:ChangeVolume(SVMOD.CFG.Sounds.Horn * 2, 0)
			end
		end)

	else
		Vehicle.SV_States.Horn = false

		if Vehicle.SV_HornSound then
			Vehicle.SV_HornSound:Stop()
		end
	end
end

net.Receive("SV_TurnHorn", function()
	local Vehicle = net.ReadEntity()
	if not SVMOD:IsVehicle(Vehicle) then return end

	SVMOD:SV_EtatKlaxon(Vehicle, net.ReadBool())
end)

-- SUNSET 25/09/2026 : voiture supprimee en plein klaxon -> le son passait a l'entite
-- suivante qui reprend le meme numero (souvent l'arme d'un joueur)
hook.Add("SV_UnloadVehicle", "SV_StopHornOnRemove", function(veh)
	if veh.SV_HornSound then
		veh.SV_HornSound:Stop()
	end
	if veh.SV_TireBlowoutSound then
		veh.SV_TireBlowoutSound:Stop()
	end
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/horn/sh_horn.lua",[=[
-- @class SV_Vehicle
-- @shared

-- Returns the horn state of the vehicle.
-- @treturn boolean True if enabled, false if disabled
function SVMOD.Metatable:SV_GetHornState()
	return self.SV_States.Horn
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/lights/backlights/cl_backlights.lua",[=[
net.Receive("SV_TurnBackLights", function()
	local veh = net.ReadEntity()
	if not SVMOD:IsVehicle(veh) then return end
	veh = veh:SV_GetDriverSeat()

	veh.SV_States.BackLights = net.ReadBool()

	-- SUNSET PERF 22/12/2026 : nom garde, sinon le minuteur d'une voiture supprimee tournait sans fin (son EntIndex change)
	local sNom = "SV_DetectReversing_" .. veh:EntIndex()

	if veh.SV_States.BackLights then
		veh.SV_IsReversing = false

		timer.Create(sNom, 0.1, 0, function()
			if not SVMOD:IsVehicle(veh) then
				timer.Remove(sNom)
				return
			end

			local speed = veh:SV_GetSpeed()

			if veh.SV_PreviousSpeed and speed > veh.SV_PreviousSpeed then
				veh.SV_IsReversing = true

				-- Remove the timer because the vehicle can not brake after reversing.
				timer.Remove(sNom)
			else
				veh.SV_IsReversing = false
			end

			veh.SV_PreviousSpeed = speed
		end)
	else
		timer.Remove(sNom)

		veh.SV_PreviousSpeed = nil
	end
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/lights/backlights/sh_backlights.lua",[=[
-- @class SV_Vehicle
-- @shared

-- Gets the state of the vehicle's back lights.
-- @treturn boolean True if enabled, false if disabled
function SVMOD.Metatable:SV_GetBackLightsState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.BackLights
	end
	return self.SV_States.BackLights
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/lights/blinker/cl_blinker.lua",[=[
-- @class SVMOD
-- @clientside

-- Sets the state of the left blinker of the vehicle
-- driven by the player.
-- @tparam boolean result True to enable the left blinker, false to disable
function SVMOD:SetLeftBlinkerState(value)
	local veh = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(veh) or not veh:SV_IsDriverSeat() then return end

	if not value then
		value = false
	end

	net.Start("SV_SetLeftBlinkerState")
	net.WriteBool(value)
	net.SendToServer()
end

-- Sets the state of the right blinker of the vehicle
-- driven by the player.
-- @tparam boolean result True to enable the right blinker, false to disable
function SVMOD:SetRightBlinkerState(value)
	local Vehicle = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(Vehicle) or not Vehicle:SV_IsDriverSeat() then return end

	if not value then
		value = false
	end

	net.Start("SV_SetRightBlinkerState")
	net.WriteBool(value)
	net.SendToServer()
end

net.Receive("SV_TurnLeftBlinker", function()
	local veh = net.ReadEntity()
	if not SVMOD:IsVehicle(veh) then return end
	veh = veh:SV_GetDriverSeat()

	veh.SV_States.LeftBlinkers = net.ReadBool()
	veh.SV_States.RightBlinkers = false

	if veh.SV_States.LeftBlinkers then
		veh:EmitSound("svmod/blinker/switch_on.wav")
	else
		veh:EmitSound("svmod/blinker/switch_off.wav")
	end
end)

net.Receive("SV_TurnRightBlinker", function()
	local veh = net.ReadEntity()
	if not SVMOD:IsVehicle(veh) then return end
	veh = veh:SV_GetDriverSeat()

	veh.SV_States.RightBlinkers = net.ReadBool()
	veh.SV_States.LeftBlinkers = false

	if veh.SV_States.RightBlinkers then
		veh:EmitSound("svmod/blinker/switch_on.wav")
	else
		veh:EmitSound("svmod/blinker/switch_off.wav")
	end
end)

hook.Add("SV_PlayerEnteredVehicle", "SV_AddBlinkerDisablerHook", function(_, veh)
	if not SVMOD.CFG.Lights.DisableBlinkersOnTurn then return end

	hook.Add("VehicleMove", "SV_BlinkerDisabler", function(ply, veh, mv)
		if not SVMOD:IsVehicle(veh) or not veh:SV_IsDriverSeat() then
			hook.Remove("VehicleMove", "SV_BlinkerDisabler")
			return
		end

		if veh:SV_GetLeftBlinkerState() and mv:KeyReleased(IN_MOVELEFT) then
			SVMOD:SetLeftBlinkerState(false)
		elseif veh:SV_GetRightBlinkerState() and mv:KeyReleased(IN_MOVERIGHT) then
			SVMOD:SetRightBlinkerState(false)
		end
	end)
end)

hook.Add("SV_PlayerLeaveVehicle", "SV_RemoveBlinkerDisablerHook", function()
	hook.Remove("VehicleMove", "SV_BlinkerDisabler")
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/lights/blinker/sh_blinker.lua",[=[
-- @class SV_Vehicle
-- @shared

-- Gets the state of the left blinkers.
-- @treturn boolean True if enabled, false if disabled
function SVMOD.Metatable:SV_GetLeftBlinkerState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.LeftBlinkers
	end
	return self.SV_States.LeftBlinkers
end

-- Gets the state of the right blinkers.
-- @treturn boolean True if enabled, false if disabled
function SVMOD.Metatable:SV_GetRightBlinkerState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.RightBlinkers
	end
	return self.SV_States.RightBlinkers
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/lights/cl_lights.lua",[=[
-- @class SVMOD
-- @clientside

local spriteMaterial = Material("sprites/light_ignorez")

local function rotateAroundAxis(ang1, ang2)
	ang1:RotateAroundAxis(ang1:Forward(), ang2.p)
	ang1:RotateAroundAxis(ang1:Right(), ang2.r)
	ang1:RotateAroundAxis(ang1:Up(), ang2.y)

	return ang1
end

local vehicleList = {}
local renderList = {}

-- SUNSET PERF 24/09/2026 : une ProjectedTexture de phare = une passe de rendu de plus pour
-- tout ce qu'elle eclaire. Seuls le vehicule du joueur et les MAX_PT_HEADLIGHTS vehicules
-- les plus proches (phares allumes) en ont ; les autres gardent leurs sprites de phares.
local MAX_PT_HEADLIGHTS = 2
local tPTAllowed = {}      -- [vehicule] = true : droit aux ProjectedTexture de phares
local fNextPTSelect = 0

-- SUNSET PERF 22/12/2026 : [groupe de feux] = true quand RenderLights y a cree une ProjectedTexture.
-- clearGroupPT est appele 4 fois par vehicule et par image : il ne parcourt plus que ces groupes.
local tGroupesPT = setmetatable({}, { __mode = "k" })

local function clearGroupPT(lights)
	if not lights or not tGroupesPT[lights] then return end
	tGroupesPT[lights] = nil
	for _, l in ipairs(lights) do
		if l.ProjectedTexture and l.ProjectedTexture.Entity then
			if IsValid(l.ProjectedTexture.Entity) then l.ProjectedTexture.Entity:Remove() end
			l.ProjectedTexture.Entity = nil
		end
	end
end

-- Choix des vehicules qui gardent les ProjectedTexture de phares (2 fois par seconde)
local function selectHeadlightPT()
	local tNew = {}
	local ply = LocalPlayer()
	local own
	if IsValid(ply) then
		local seat = ply:GetVehicle()
		if SVMOD:IsVehicle(seat) then own = seat:SV_GetDriverSeat() end
	end
	local vEye = EyePos()
	local tCand = {}
	for _, veh in ipairs(renderList) do
		if IsValid(veh) and veh.SV_States and veh.SV_States.Headlights then
			if veh == own then
				tNew[veh] = true
			else
				tCand[#tCand + 1] = { veh = veh, d = veh:GetPos():DistToSqr(vEye) }
			end
		end
	end
	table.sort(tCand, function(a, b) return a.d < b.d end)
	for i = 1, math.min(MAX_PT_HEADLIGHTS, #tCand) do tNew[tCand[i].veh] = true end
	-- ceux qui perdent le droit : leurs ProjectedTexture de phares sont retirees
	for veh in pairs(tPTAllowed) do
		if not tNew[veh] and IsValid(veh) and veh.SV_Data then clearGroupPT(veh.SV_Data.Headlights) end
	end
	tPTAllowed = tNew
end

local function updateRenderList()
	local Position = LocalPlayer():GetPos()

	renderList = {}

	for _, v in ipairs(vehicleList) do
		if IsValid(v) then
			-- [OPTIM] 2000 units de portee (des sprites de phares sont invisibles
		-- au-dela ; etait ~5477)
		if v:WaterLevel() < 3 and v:GetPos():DistToSqr(Position) < 4000000 then
				table.insert(renderList, v)
				if not v.SV_IsRendered then
					-- SUNSET PERF 29/10/2026 : fonction du fichier et non la copie posee sur le vehicule a son
					-- chargement (apres un lua refresh, cette copie relancerait les anciens minuteurs)
					SVMOD.Metatable.SV_StartAlphaTimer(v)
					v.SV_IsRendered = true
				end
			elseif v.SV_IsRendered then
				v:SV_ClearProjectedTexture()
				SVMOD.Metatable.SV_StopAlphaTimer(v)
				v.SV_IsRendered = false
			end
		end
	end
end

local function startRender(bGarderPhase)
	-- [OPTIM] Ne rendre que la vraie passe monde : l'original redessinait
	-- toutes les lumieres pendant les passes profondeur ET skybox (2-3x/frame)
	hook.Add("PostDrawTranslucentRenderables", "SV_PostDrawVehicle", function(bDepth, bSky)
		if bDepth or bSky then return end
		SVMOD:Render()
	end)

	-- SUNSET PERF 29/10/2026 : au lua refresh, la prochaine mise a jour de la liste garde son heure.
	-- Relancer le minuteur decalait de 0 a 2 s les feux des vehicules qui entrent ou sortent de portee
	-- (et le depart de leurs gyrophares).
	local fReste = bGarderPhase and timer.TimeLeft("SV_Render")
	if fReste and fReste > 0 then
		timer.Create("SV_Render", fReste, 1, function()
			updateRenderList()
			timer.Create("SV_Render", 2, 0, updateRenderList)
		end)
	else
		timer.Create("SV_Render", 2, 0, updateRenderList)
	end
end

hook.Add("SV_Enabled", "SV_InitRenderVehicle", function()
	vehicleList = {}
	renderList = {}

	startRender()
end)

hook.Add("SV_Disabled", "SV_DestroyRenderVehicle", function()
	hook.Remove("PostDrawTranslucentRenderables", "SV_PostDrawVehicle")

	timer.Remove("SV_Render")
end)

hook.Add("SV_LoadVehicle", "SV_AddDrawHook", function(veh)
	table.insert(vehicleList, veh)
end)

hook.Add("SV_UnloadVehicle", "SV_RemoveDrawHook", function(veh)
	table.RemoveByValue(vehicleList, veh)
	table.RemoveByValue(renderList, veh) -- SUNSET 22/12/2026 : sinon rendue jusqu'a la prochaine mise a jour (2 s)

	if veh.SV_IsRendered then
		veh:SV_ClearProjectedTexture()
		SVMOD.Metatable.SV_StopAlphaTimer(veh)
		veh.SV_IsRendered = nil
	end
end)

-- SUNSET PERF 28/10/2026 : lua refresh de ce fichier en pleine partie. Les listes ci-dessus
-- repartaient vides et le timer SV_Render restait sur les anciennes : plus aucun feu de vehicule
-- jusqu'au prochain SV_Enabled. Si SVMod tourne deja, on reprend les vehicules charges (ceux qui
-- ont recu SV_LoadVehicle : SV_Data et SV_States poses) et on relance le rendu (memes noms de
-- hook et de timer : rien en double). La liste a portee de l'ancien timer = les vehicules marques
-- SV_IsRendered, dans le meme ordre. Les vehicules qui ont deja des ProjectedTexture de phares sont
-- remis dans tPTAllowed pour que la prochaine selection retire celles qui n'ont plus lieu.
do
	local tRendu = hook.GetTable().PostDrawTranslucentRenderables
	if tRendu and tRendu.SV_PostDrawVehicle then
		for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
			if IsValid(veh) and veh.SV_Data and veh.SV_States then
				vehicleList[#vehicleList + 1] = veh
				if veh.SV_IsRendered then renderList[#renderList + 1] = veh end
				-- SUNSET PERF 22/12/2026 : ses ProjectedTexture deja posees restent connues de clearGroupPT
				local d = veh.SV_Data
				for _, lights in ipairs({ d.Headlights, d.Back.BrakeLights, d.Back.ReversingLights, d.Blinkers.LeftLights, d.Blinkers.RightLights }) do
					tGroupesPT[lights] = true
				end
				for _, l in ipairs(veh.SV_Data.Headlights or {}) do
					if l.ProjectedTexture and l.ProjectedTexture.Entity then tPTAllowed[veh] = true break end
				end
			end
		end
		startRender(true)
	end
end

-- SUNSET PERF 30/10/2026 : 447 Ko/s de dechets a la capture joueur du 30/10 (SV_PostDrawVehicle).
-- Il restait un veh:LocalToWorld (un Vector neuf) par sprite et par image, et pour chaque
-- ProjectedTexture de phare un GetAngles, 3 Vector (Forward/Right/Up) et un LocalToWorld. Ces
-- resultats ne dependent que de la position et des angles du vehicule et de la position locale :
-- ils sont gardes tant que ces nombres sont exactement les memes (vehicules gares, gyrophares d'une
-- voiture de police a l'arret). Pose lue au plus une fois par vehicule et par passe, seulement s'il
-- dessine quelque chose : GetPos d'abord ; si elle a change, le vehicule a bouge et GetAngles n'est
-- pas lu (rien a reprendre). Chaque pose recoit un numero unique (iVersionPose) qui n'est garde que
-- si position ET angles sont confirmes identiques. DrawSprite, PixelVisible, SetAngles et SetPos
-- copient le Vector / l'Angle recu : le resultat garde n'est jamais modifie. Memes appels de
-- dessin, memes arguments, meme ordre. Tables a cles faibles : rien n'est ajoute dans SV_Data
-- (copie par l'editeur a l'envoi).
local tPoseVeh = setmetatable({}, { __mode = "k" })  -- [vehicule] = { x, y, z, p, y, r, angles lus, version }
local tPosMonde = setmetatable({}, { __mode = "k" }) -- [sprite / ligne / PT] = { [n] = { version, lx, ly, lz, resultat } }
local iVersionPose = 0
local vehPose, iPoseVer -- vehicule en cours dans SVMOD:Render, version de sa pose (nil = pas encore lue)

local function lireVersionPose(veh)
	local x, y, z = veh:GetPos():Unpack()
	local e = tPoseVeh[veh]
	if not e then
		e = {}
		tPoseVeh[veh] = e
	end
	if e[1] == x and e[2] == y and e[3] == z then
		local p, yw, r = veh:GetAngles():Unpack()
		if e[7] and e[4] == p and e[5] == yw and e[6] == r then return e[8] end
		e[4], e[5], e[6], e[7] = p, yw, r, true
	else
		e[1], e[2], e[3], e[7] = x, y, z, false
	end
	iVersionPose = iVersionPose + 1
	e[8] = iVersionPose
	return iVersionPose
end

-- veh:LocalToWorld(position or Vector(0, 0, 0)), garde par (pose, position locale)
local function posMonde(veh, tCle, n, position)
	if not iPoseVer then iPoseVer = lireVersionPose(veh) end
	local lx, ly, lz = 0, 0, 0
	if position then lx, ly, lz = position:Unpack() end
	local tN = tPosMonde[tCle]
	if not tN then
		tN = {}
		tPosMonde[tCle] = tN
	end
	local c = tN[n]
	if c and c[1] == iPoseVer and c[2] == lx and c[3] == ly and c[4] == lz then return c[5] end
	local vMonde = veh:LocalToWorld(position or Vector(0, 0, 0))
	if not c then
		c = {}
		tN[n] = c
	end
	c[1], c[2], c[3], c[4], c[5] = iPoseVer, lx, ly, lz, vMonde
	return vMonde
end

function SVMOD:Render()
	-- SUNSET PERF 24/09/2026 : selection des phares a ProjectedTexture
	if CurTime() >= fNextPTSelect then
		fNextPTSelect = CurTime() + 0.5
		selectHeadlightPT()
	end

	for _, veh in ipairs(renderList) do
		vehPose = nil -- SUNSET PERF 30/10/2026 : pose lue a la demande (voir posMonde)
		if not IsValid(veh) then continue end -- SUNSET 22/12/2026 : « return » eteignait les voitures suivantes de la liste
		vehPose, iPoseVer = veh, nil

		-- SUNSET PERF 22/12/2026 : champs lus dans la table de l'entite (veh.x passe par un __index Lua). Cette liste ne
		-- contient que des voitures (SV_Data pose) : les etats des clignotants sont ceux de SV_States.
		local t = veh:GetTable()
		local tEtats, tFeux = t.SV_States, t.SV_Data

		if tEtats.Headlights then
			self:RenderLights(veh, tFeux.Headlights, not tPTAllowed[veh])
		end

		local HazardLightsState = tEtats.HazardLights
		local LeftBlinkerLightsState = tEtats.LeftBlinkers
		local RightBlinkerLightsState = tEtats.RightBlinkers
		if HazardLightsState or LeftBlinkerLightsState or RightBlinkerLightsState then
			if not t.SV_BlinkersTimer or CurTime() >= t.SV_BlinkersTimer then
				if not t.SV_BlinkersDrawn then
					t.SV_BlinkersDrawn = true
					veh:EmitSound("svmod/blinker/" .. (tFeux.Sounds.Blinkers or "normal") .. "_turn_on.wav")
				else
					t.SV_BlinkersDrawn = false
					veh:EmitSound("svmod/blinker/" .. (tFeux.Sounds.Blinkers or "normal") .. "_turn_off.wav")
				end
				t.SV_BlinkersTimer = CurTime() + 0.5
			end

			if t.SV_BlinkersDrawn then
				if HazardLightsState or LeftBlinkerLightsState then
					self:RenderLights(veh, tFeux.Blinkers.LeftLights)
				end

				if HazardLightsState or RightBlinkerLightsState then
					self:RenderLights(veh, tFeux.Blinkers.RightLights)
				end
			end
		end

		-- SUNSET PERF 24/09/2026 : ProjectedTexture des clignotants retirees a l'extinction
		-- (elles restaient allumees jusqu'a ce que le vehicule sorte de portee)
		if not (HazardLightsState or LeftBlinkerLightsState) then clearGroupPT(tFeux.Blinkers.LeftLights) end
		if not (HazardLightsState or RightBlinkerLightsState) then clearGroupPT(tFeux.Blinkers.RightLights) end

		if tEtats.BackLights then
			if not t.SV_IsReversing then
				self:RenderLights(veh, tFeux.Back.BrakeLights)
			else
				-- TODO: Reversing sound
				self:RenderLights(veh, tFeux.Back.ReversingLights)
			end
		end

		-- SUNSET PERF 24/09/2026 : ProjectedTexture des feux stop / de recul retirees a l'extinction
		if not tEtats.BackLights or t.SV_IsReversing then clearGroupPT(tFeux.Back.BrakeLights) end
		if not (tEtats.BackLights and t.SV_IsReversing) then clearGroupPT(tFeux.Back.ReversingLights) end

		if tEtats.FlashingLights then
			self:RenderLights(veh, tFeux.FlashingLights)
		end
	end
	vehPose = nil
end

local mathCos = math.cos
local mathSin = math.sin

-- SUNSET PERF 28/10/2026 : 161 Ko/s de dechets a la capture joueur du 28/10 : une Color neuve par
-- sprite de feu et par image, plus un Vector par point des lignes et des cercles de sprites.
-- Une couleur et un Vector reutilises (DrawSprite et LocalToWorld les lisent tout de suite) ;
-- memes valeurs que Color() (plafonnees a 255). Les vehicules gardent une copie de
-- SV_DrawSprite faite a leur chargement : RenderLights appelle directement drawSprite, pour que
-- le correctif s'applique aussi aux vehicules deja charges apres un lua refresh. Rendu identique.
local colSprite = Color(255, 255, 255, 255)
local vSprite = Vector(0, 0, 0)

-- SUNSET PERF 30/10/2026 : tCle / n = ou garder la position du monde (voir posMonde) ; sans tCle, ou
-- hors de SVMOD:Render (SV_DrawSprite), LocalToWorld comme avant.
local function drawSprite(veh, material, position, width, height, color, handler, tCle, n)
	if not handler then
		handler = util.GetPixelVisibleHandle()
	end

	local Position
	if tCle and veh == vehPose then
		Position = posMonde(veh, tCle, n, position)
	else
		Position = veh:LocalToWorld(position or Vector(0, 0, 0))
	end

	colSprite.r = math.min(tonumber(color.r or 255), 255)
	colSprite.g = math.min(tonumber(color.g or 255), 255)
	colSprite.b = math.min(tonumber(color.b or 255), 255)
	colSprite.a = math.min(tonumber(util.PixelVisible(Position, 1, handler) * color.a), 255)

	-- SUNSET PERF 22/12/2026 : feu cache ou gyrophare en phase eteinte (alpha 0) : rien a dessiner
	if colSprite.a > 0 then
		render.SetMaterial(material)
		render.DrawSprite(
			Position,
			width or 20,
			height or 20,
			colSprite
		)
	end

	return handler
end

-- SUNSET PERF 29/10/2026 : clignotement des gyrophares sans minuteurs. L'ancien code relancait un
-- timer.Create (avec une fonction neuve) a chaque bascule de chaque sprite : 18 315 + 18 285
-- timer.Create en 5 min au recensement du 28/10 (~120/s a 74 joueurs, ~0,6 Ko/s de dechets par
-- sprite a la capture). Et SV_StopAlphaTimer ne retirait rien (boucle sur les champs d'une lumiere) :
-- les minuteurs des vehicules sortis de portee ou supprimes tournaient jusqu'a la deconnexion.
-- Meme machine a etats, avancee au dessin, sur le sprite : SV_AlphaProchain = CurTime de la prochaine
-- bascule (nil = arretee), SV_AlphaAllume = cette bascule allume (255, puis ActiveTime) ou eteint
-- (0, puis HiddenTime), SV_AlphaImage = derniere image ou elle a ete avancee. Sprite dessine a chaque
-- image : la bascule tombe a la meme image que le minuteur et la suivante part de cette image, comme
-- lui (meme motif, meme petite derive). Sprite pas dessine pendant un moment (gyrophares eteints,
-- hors de portee) : rattrapage aux durees exactes au retour. Color.a reste ecrit comme avant.

-- Une bascule (activeTime / hiddenTime de l'ancien code). Renvoie la duree jusqu'a la suivante, nil
-- si ce n'est pas un nombre (timer.Create plantait : le sprite restait dans cet etat).
local function basculerAlpha(sprite)
	local fDuree
	if sprite.SV_AlphaAllume then
		sprite.Color.a = 255
		fDuree = sprite.ActiveTime
	else
		sprite.Color.a = 0
		fDuree = sprite.HiddenTime
	end
	sprite.SV_AlphaAllume = not sprite.SV_AlphaAllume

	fDuree = tonumber(fDuree)
	if not fDuree then sprite.SV_AlphaProchain = nil end
	return fDuree
end

-- Bascules manquees pendant que le sprite n'etait pas dessine, aux durees exactes
local function rattraperAlpha(sprite, fNow)
	local fProchain = sprite.SV_AlphaProchain
	local fA, fH = tonumber(sprite.ActiveTime), tonumber(sprite.HiddenTime)
	local fCycle = (fA and fH) and (fA + fH) or 0
	-- cycles entiers sautes : meme etat a la fin
	if fCycle > 0 and fNow - fProchain >= fCycle then
		fProchain = fProchain + math.floor((fNow - fProchain) / fCycle) * fCycle
	end

	-- au plus 2 bascules restent ; borne pour les durees nulles ou negatives
	for _ = 1, 4 do
		if fNow < fProchain then break end
		local fDuree = basculerAlpha(sprite)
		if not fDuree then return end
		fProchain = fProchain + fDuree
	end
	sprite.SV_AlphaProchain = fProchain
end

local function avancerAlpha(sprite)
	local iImage = FrameNumber()
	local iVue = sprite.SV_AlphaImage
	if iVue == iImage then return end -- deja fait a cette image
	sprite.SV_AlphaImage = iImage

	local fNow = CurTime()
	if fNow < sprite.SV_AlphaProchain then return end

	if iVue == iImage - 1 then
		-- vu a l'image d'avant : une bascule, la suivante part de maintenant (comme le minuteur)
		local fDuree = basculerAlpha(sprite)
		if fDuree then sprite.SV_AlphaProchain = fNow + fDuree end
	else
		rattraperAlpha(sprite, fNow)
	end
end

local function demarrerAlpha(sprite, fNow, iImage)
	if not (sprite and sprite.ActiveTime and sprite.ActiveTime ~= 0) then return end

	-- l'ancien minuteur tournait encore jusqu'a ce redemarrage : on finit ses bascules d'abord
	if sprite.SV_AlphaProchain and fNow >= sprite.SV_AlphaProchain then rattraperAlpha(sprite, fNow) end

	sprite.SV_AlphaProchain = fNow + sprite.ActiveTime + (sprite.OffsetTime or 0)
	sprite.SV_AlphaAllume = true
	sprite.SV_AlphaImage = iImage
end

-- SUNSET PERF 30/10/2026 : rotateAroundAxis(veh:GetAngles(), PT.Angles or Angle(0, 0, 0)), garde par
-- (pose, angles du PT) ; cle 1 de tPosMonde[PT] (la 0 est sa position)
local function anglesPT(veh, tPT)
	if not iPoseVer then iPoseVer = lireVersionPose(veh) end
	local ang = tPT.Angles
	local ap, ay, ar = 0, 0, 0
	if ang then ap, ay, ar = ang:Unpack() end
	local tN = tPosMonde[tPT]
	if not tN then
		tN = {}
		tPosMonde[tPT] = tN
	end
	local c = tN[1]
	if c and c[1] == iPoseVer and c[2] == ap and c[3] == ay and c[4] == ar then return c[5] end
	local aMonde = rotateAroundAxis(veh:GetAngles(), ang or Angle(0, 0, 0))
	if not c then
		c = {}
		tN[1] = c
	end
	c[1], c[2], c[3], c[4], c[5] = iPoseVer, ap, ay, ar, aMonde
	return aMonde
end

-- SUNSET 09/12/2026 : un feu de la config peut porter "Bodygroup": "<nom>" (champ ignore par le SVMod
-- d'origine) : il n'est pas dessine quand ce bodygroup du vehicule n'est pas sur son premier modele
-- (gyrophare magnetique retire, par ex. la Passat banalisee). Index du bodygroup cherche une fois par
-- vehicule et par nom (-1 si le modele ne l'a pas : le feu reste affiche).
local function feuRetire(veh, sNom)
	local tIdx = veh.SV_BodygroupIdx
	if not tIdx then
		tIdx = {}
		veh.SV_BodygroupIdx = tIdx
	end
	local iIdx = tIdx[sNom]
	if not iIdx then
		iIdx = veh:FindBodygroupByName(sNom)
		tIdx[sNom] = iIdx
	end
	return iIdx >= 0 and veh:GetBodygroup(iIdx) ~= 0
end

-- SUNSET PERF 24/09/2026 : bNoPT = pas de ProjectedTexture pour ce groupe (sprites seuls)
function SVMOD:RenderLights(veh, lights, bNoPT)
	for _, v in ipairs(lights) do
		if v.Bodygroup and feuRetire(veh, v.Bodygroup) then goto suivant end

		if v.Sprite then
			local sprite = v.Sprite
			if sprite.SV_AlphaProchain then avancerAlpha(sprite) end
			sprite.Handler = drawSprite(veh,
				spriteMaterial,
				sprite.Position,
				sprite.Width,
				sprite.Height,
				sprite.Color,
				sprite.Handler,
				sprite, 0
			)
		end

		if v.SpriteLine then
			local spriteLine = v.SpriteLine

			local A = spriteLine.Position1
			local B = spriteLine.Position2
			local C = spriteLine.Position3 or spriteLine.Position2

			for i = 0, spriteLine.Count do
				if not spriteLine.Handler then
					spriteLine.Handler = {}
				end

				local t = i * 1 / spriteLine.Count

				vSprite:SetUnpacked(
					(1 - t)^2 * A.x + 2 * (1 - t) * t * B.x + t^2 * C.x,
					(1 - t)^2 * A.y + 2 * (1 - t) * t * B.y + t^2 * C.y,
					(1 - t)^2 * A.z + 2 * (1 - t) * t * B.z + t^2 * C.z
					-- A.x + (Vect.x / spriteLine.Count) * i,
					-- A.y + (Vect.y / spriteLine.Count) * i,
					-- A.z + (Vect.z / spriteLine.Count) * i
				)
				spriteLine.Handler[i] = drawSprite(veh,
					spriteMaterial,
					vSprite,
					spriteLine.Width,
					spriteLine.Height,
					spriteLine.Color,
					spriteLine.Handler[i],
					spriteLine, i
				)
			end
		end

		if v.SpriteCircle then
			local spriteCircle = v.SpriteCircle
			if spriteCircle.SV_AlphaProchain then avancerAlpha(spriteCircle) end

			spriteCircle.CurrentAngle = ((spriteCircle.CurrentAngle or 0) % 360) + (spriteCircle.Speed / (1 / FrameTime()) * 60)

			vSprite:SetUnpacked(
				spriteCircle.Position.x + mathCos(spriteCircle.CurrentAngle) * (spriteCircle.Radius / 5),
				spriteCircle.Position.y + mathSin(spriteCircle.CurrentAngle) * (spriteCircle.Radius / 5),
				spriteCircle.Position.z
			)

			spriteCircle.Handler = drawSprite(veh,
				spriteMaterial,
				vSprite,
				spriteCircle.Width,
				spriteCircle.Height,
				spriteCircle.Color,
				spriteCircle.Handler,
				spriteCircle, 0
			)
		end

		if v.ProjectedTexture and not bNoPT then
			if SVMOD.CFG.Lights.DrawProjectedLights and not v.ProjectedTexture.Entity then
				tGroupesPT[lights] = true -- SUNSET PERF 22/12/2026 : voir clearGroupPT
				v.ProjectedTexture.Entity = veh:SV_CreateProjectedTexture(
					v.ProjectedTexture.Position,
					v.ProjectedTexture.Angles,
					v.ProjectedTexture.Color,
					v.ProjectedTexture.Size,
					v.ProjectedTexture.FOV
				)
			end

			if v.ProjectedTexture.Entity then
				if veh == vehPose then
					-- SUNSET PERF 30/10/2026 : angles et position gardes par (pose, Angles, Position)
					v.ProjectedTexture.Entity:SetAngles(anglesPT(veh, v.ProjectedTexture))
					v.ProjectedTexture.Entity:SetPos(posMonde(veh, v.ProjectedTexture, 0, v.ProjectedTexture.Position))
				else
					v.ProjectedTexture.Entity:SetAngles(rotateAroundAxis(veh:GetAngles(), v.ProjectedTexture.Angles or Angle(0, 0, 0)))
					v.ProjectedTexture.Entity:SetPos(veh:LocalToWorld(v.ProjectedTexture.Position or Vector(0, 0, 0)))
				end
				v.ProjectedTexture.Entity:Update()
			end
		end

		::suivant::
	end
end

-- @class SV_Vehicle

-- Draw a sprite on a vehicle.
-- @tparam Material material Material
-- @tparam Vector position World coordinates
-- @tparam number width Width
-- @tparam number height Height
-- @tparam Color color Color
-- @tparam "pixelvis handle t" handler PixVis handle
-- @internal
function SVMOD.Metatable:SV_DrawSprite(material, position, width, height, color, handler)
	return drawSprite(self, material, position, width, height, color, handler)
end

-- Creates a projected texture.
-- @tparam Vector position World coordinates
-- @tparam Angle angle Angle
-- @tparam Color color Color
-- @tparam number size Size
-- @tparam number fov Field of view
-- @internal
function SVMOD.Metatable:SV_CreateProjectedTexture(position, angle, color, size, fov)
	local PTexture = ProjectedTexture()

	PTexture:SetAngles(rotateAroundAxis(self:GetAngles(), angle or Angle(0, 0, 0)))
	PTexture:SetPos(self:LocalToWorld(position or Vector(0, 0, 0)))

	PTexture:Update()

	PTexture:SetEnableShadows(SVMOD.CFG.Lights.DrawShadows)
	PTexture:SetColor(color)
	PTexture:SetFarZ(size or 600)
	PTexture:SetFOV(fov or 110)
	PTexture:SetNearZ(32) -- lower than this value decreases framerate!
	PTexture:SetTexture("effects/flashlight001")

	PTexture:Update()

	return PTexture
end

-- Cleans the projected textures related to the vehicle.
-- @internal
function SVMOD.Metatable:SV_ClearProjectedTexture()
	local function ClearProjectedTexture(tab)
		for _, l in ipairs(tab) do
			if l.ProjectedTexture and l.ProjectedTexture.Entity then
				l.ProjectedTexture.Entity:Remove()
				l.ProjectedTexture.Entity = nil
			end
		end
	end

	ClearProjectedTexture(self.SV_Data.Headlights)
	ClearProjectedTexture(self.SV_Data.Back.BrakeLights)
	ClearProjectedTexture(self.SV_Data.Back.ReversingLights)
	ClearProjectedTexture(self.SV_Data.Blinkers.LeftLights)
	ClearProjectedTexture(self.SV_Data.Blinkers.RightLights)
end

-- Starts all alpha timer for transitions.
-- @internal
-- SUNSET PERF 29/10/2026 : plus de minuteurs, voir avancerAlpha. Premiere bascule (allume) apres
-- ActiveTime + OffsetTime, comme le premier minuteur ; Color.a garde sa valeur jusque-la.
function SVMOD.Metatable:SV_StartAlphaTimer()
	local fNow, iImage = CurTime(), FrameNumber()

	for _, v in ipairs(self.SV_Data.FlashingLights) do
		demarrerAlpha(v.Sprite, fNow, iImage)
		demarrerAlpha(v.SpriteCircle, fNow, iImage)
	end
end

-- Stops all alpha timer for transitions.
-- @internal
-- SUNSET PERF 29/10/2026 : l'ancienne version ne retirait aucun minuteur (ipairs sur une lumiere) :
-- le clignotement continuait hors de portee. Rien a arreter ici : il est rattrape au redemarrage.
function SVMOD.Metatable:SV_StopAlphaTimer()
end

-- SUNSET PERF 29/10/2026 : lua refresh depuis l'ancien code a minuteurs.
-- - Les vehicules charges gardent une copie des anciennes SV_StartAlphaTimer / SV_StopAlphaTimer
--   (posee a leur chargement, appelee par l'editeur) : remplacees par celles-ci.
-- - Leurs minuteurs SV_LightAlpha_<id>_<type>_<n> sont retires et repris tels quels : prochaine
--   bascule a la meme heure (timer.TimeLeft), allumage si Color.a ~= 255, extinction sinon (sauf si
--   le reste depasse ActiveTime : c'est le premier minuteur, qui allume).
-- - Ceux des vehicules deja supprimes ne sont plus joignables (pas de liste des minuteurs) : pendant
--   30 s, timer.Create ignore les noms SV_LightAlpha_*, que plus rien ne cree ; chacun s'arrete a sa
--   prochaine bascule (5 s au plus avec les reglages de l'editeur).
do
	local bAncienCode = not SVMOD.SV_AlphaSansMinuteur
	SVMOD.SV_AlphaSansMinuteur = true

	local tRendu = hook.GetTable().PostDrawTranslucentRenderables
	if bAncienCode and tRendu and tRendu.SV_PostDrawVehicle then
		local fNow, iImage = CurTime(), FrameNumber()

		local function reprendre(sprite, sNom)
			if not timer.Exists(sNom) then return end
			local fReste = timer.TimeLeft(sNom)
			timer.Remove(sNom)
			if not (sprite and sprite.Color and fReste) then return end

			sprite.SV_AlphaProchain = fNow + math.max(fReste, 0)
			sprite.SV_AlphaAllume = sprite.Color.a ~= 255 or fReste > (tonumber(sprite.ActiveTime) or 0)
			sprite.SV_AlphaImage = iImage
		end

		for _, veh in ipairs(vehicleList) do
			if IsValid(veh) and veh.SV_Data then
				veh.SV_StartAlphaTimer = SVMOD.Metatable.SV_StartAlphaTimer
				veh.SV_StopAlphaTimer = SVMOD.Metatable.SV_StopAlphaTimer

				local sId = "SV_LightAlpha_" .. veh:EntIndex()
				for i, v in ipairs(veh.SV_Data.FlashingLights) do
					reprendre(v.Sprite, sId .. "_Sprite_" .. i)
					reprendre(v.SpriteCircle, sId .. "_SpriteCircle_" .. i)
				end
			end
		end

		local fCreate = timer.Create
		local function fFiltre(sNom, ...)
			if isstring(sNom) and string.find(sNom, "SV_LightAlpha_", 1, true) == 1 then return end
			return fCreate(sNom, ...)
		end
		timer.Create = fFiltre
		timer.Simple(30, function()
			if timer.Create == fFiltre then timer.Create = fCreate end
		end)
	end
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/lights/flashinglights/cl_flashinglights.lua",[=[
-- @class SVMOD
-- @clientside

-- Sets the state of the flashing lights of the vehicle
-- driven by the player.
-- @tparam boolean result True to enable the flashing lights, false to disable
function SVMOD:SetFlashingLightsState(value)
	local Vehicle = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(Vehicle) or not Vehicle:SV_IsDriverSeat() then return end

	if not value then
		value = false
	end

	net.Start("SV_SetFlashingLightsState")
	net.WriteBool(value)
	net.SendToServer()
end

-- Sets the state of the siren (sound only) of the vehicle
-- driven by the player.
-- @tparam boolean value True to enable the siren, false to disable
function SVMOD:SetSirenState(value)
	local veh = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(veh) or not veh:SV_IsDriverSeat() then return end

	net.Start("SV_SetSirenState")
	net.WriteBool(value and true or false)
	net.SendToServer()
end

local function startFlashingSound(veh)
	if veh.SV_Data.Sounds.Siren and #veh.SV_Data.Sounds.Siren > 0 then
		-- SUNSET 25/09/2026 : arreter l'ancienne sirene avant d'en creer une autre,
		-- sinon elle tourne pour toujours (plus aucune reference pour l'arreter)
		if veh.SV_FlashingLightSound then
			veh.SV_FlashingLightSound:Stop()
		end

		veh.SV_FlashingLightSound = CreateSound(veh, "svmod/siren/" .. veh.SV_Data.Sounds.Siren .. ".wav")
		veh.SV_FlashingLightSound:SetSoundLevel(75)
		veh.SV_FlashingLightSound:Play()
		veh.SV_FlashingLightSound:ChangePitch(100, 0)
		timer.Simple(0.1, function()
			if veh.SV_FlashingLightSound then
				veh.SV_FlashingLightSound:ChangeVolume(SVMOD.CFG.Sounds.Siren, 0)
			end
		end)
	end
end

local function stopFlashingSound(veh)
	if veh.SV_FlashingLightSound then
		veh.SV_FlashingLightSound:Stop()
	end
end

net.Receive("SV_TurnFlashingLights", function()
	local veh = net.ReadEntity()
	if not SVMOD:IsVehicle(veh) then return end
	veh = veh:SV_GetDriverSeat()

	local state = net.ReadBool()

	-- Gyrophares (lumières uniquement) : le son de la sirène est géré
	-- séparément via SV_TurnFlashingSound.
	if state then
		veh.SV_States.FlashingLights = true
		veh:EmitSound("svmod/headlight/switch_on.wav")
	else
		veh.SV_States.FlashingLights = false
		veh:EmitSound("svmod/headlight/switch_off.wav")
	end
end)

-- SUNSET PERF 29/10/2026 : corps du message SV_TurnFlashingSound mis dans une fonction, pour
-- que cl_vehicles.lua applique de la meme facon l'etat publie en NW2 ("SV_Sirene").
function SVMOD:SV_EtatSirene(veh, state)
	-- Mémorise l'état sirène sur le siège conducteur (pour le toggle clavier)
	local driver = veh:SV_GetDriverSeat()
	if driver and driver.SV_States then
		driver.SV_States.Siren = state
	end

	if state then
		startFlashingSound(veh)
	else
		stopFlashingSound(veh)
	end
end

net.Receive("SV_TurnFlashingSound", function()
	local veh = net.ReadEntity()
	if not SVMOD:IsVehicle(veh) then return end

	SVMOD:SV_EtatSirene(veh, net.ReadBool())
end)

hook.Add("SV_UnloadVehicle", "SV_TurnOffFlashingLightsOnRemove", function(veh)
	stopFlashingSound(veh)
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/lights/flashinglights/sh_flashinglights.lua",[=[
-- @class SV_Vehicle
-- @shared

-- Gets the state of the vehicle's flashing lights.
-- @treturn boolean True if enabled, false if disabled
function SVMOD.Metatable:SV_GetFlashingLightsState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.FlashingLights
	end
	return self.SV_States.FlashingLights
end

-- Gets the state of the vehicle's siren (sound only).
-- @treturn boolean True if enabled, false if disabled
function SVMOD.Metatable:SV_GetSirenState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.Siren
	end
	return self.SV_States.Siren
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/lights/hazardlights/cl_hazardlights.lua",[=[
-- @class SVMOD
-- @clientside

-- Sets the state of the hazard lights of the vehicle
-- driven by the player.
-- @tparam boolean result True to enable the hazard lights, false to disable
function SVMOD:SetHazardLightsState(value)
	local Vehicle = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(Vehicle) or not Vehicle:SV_IsDriverSeat() then return end

	if not value then
		value = false
	end

	net.Start("SV_SetHazardLightsState")
	net.WriteBool(value)
	net.SendToServer()
end

net.Receive("SV_TurnHazardLights", function()
	local veh = net.ReadEntity()
	if not SVMOD:IsVehicle(veh) then return end
	veh = veh:SV_GetDriverSeat()

	veh.SV_States.HazardLights = net.ReadBool()

	if veh.SV_States.HazardLights then
		veh:EmitSound("svmod/blinker/switch_on.wav")
	else
		veh:EmitSound("svmod/blinker/switch_off.wav")
	end
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/lights/hazardlights/sh_hazardlights.lua",[=[
-- @class SV_Vehicle
-- @shared

-- Returns the state of the vehicle's left turn signals.
-- @treturn boolean True if enabled, false if disabled
function SVMOD.Metatable:SV_GetHazardLightsState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.HazardLights
	end
	return self.SV_States.HazardLights
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/lights/headlights/cl_headlights.lua",[=[
-- @class SVMOD
-- @clientside

-- Sets the state of the headlights of the vehicle
-- driven by the player.
-- @tparam boolean result True to enable the headlights, false to disable
function SVMOD:SetHeadlightsState(value)
	local veh = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(veh) or not veh:SV_IsDriverSeat() then
		return
	end

	if not value then
		value = false
	end

	net.Start("SV_SetHeadlightsState")
	net.WriteBool(value)
	net.SendToServer()
end

net.Receive("SV_TurnHeadlights", function()
	local veh = net.ReadEntity()
	if not SVMOD:IsVehicle(veh) then return end
	veh = veh:SV_GetDriverSeat()

	local state = net.ReadBool()

	if state then
		veh.SV_States.Headlights = true

		veh:EmitSound("svmod/headlight/switch_on.wav")
	else
		veh.SV_States.Headlights = false

		for _, v in ipairs(veh.SV_Data.Headlights) do
			if v.ProjectedTexture and IsValid(v.ProjectedTexture.Entity) then
				v.ProjectedTexture.Entity:Remove()
				v.ProjectedTexture.Entity = nil
			end
		end

		veh:EmitSound("svmod/headlight/switch_off.wav")
	end
end)

hook.Add("EntityRemoved", "SV_RemoveHeadlights", function(ent)
	if not SVMOD:IsVehicle(ent) or not ent:SV_IsDriverSeat() then return end

	for _, v in pairs(ent.SV_Data.Headlights) do
		if v.ProjectedTexture and IsValid(v.ProjectedTexture.Entity) then
			v.ProjectedTexture.Entity:Remove()
		end
	end
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/lights/headlights/sh_headlights.lua",[=[
-- @class SV_Vehicle
-- @shared

-- Gets the state of the headlights.
-- @treturn boolean True if enabled, false if disabled
function SVMOD.Metatable:SV_GetHeadlightsState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.Headlights
	end

	return self.SV_States.Headlights
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/lock/cl_lock.lua",[=[
-- @class SVMOD
-- @clientside

-- Sets the lock of the vehicle driven by the player.
-- @tparam boolean result True to lock, false to unlock
function SVMOD:SetLockState(value)
	local Vehicle = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(Vehicle) or not Vehicle:SV_IsDriverSeat() then return end

	if not value then
		value = false
	end

	net.Start("SV_SetLockState")
	net.WriteBool(value)
	net.SendToServer()
end

-- Switch the lock of the vehicle driven by the player.
function SVMOD:SwitchLockState()
	local Vehicle = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(Vehicle) or not Vehicle:SV_IsDriverSeat() then return end

	net.Start("SV_SwitchLockState")
	net.SendToServer()
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/seats/cl_seats.lua",[=[
hook.Add("PlayerBindPress", "SV_EnterExitVehicle", function(ply, bind, pressed)
	-- Return if the player does not attempt to use something
	if not pressed or bind ~= "+use" then return end

	if ply:InVehicle() then

		-- |
		-- EXIT VEHICLE
		-- |

		-- Return if not a SVMod vehicle
		if not SVMOD:IsVehicle(ply:GetVehicle()) then return end

		-- Check if shortcut is not in cooldown
		if CurTime() >= SVMOD.ShortcutTime then
			net.Start("SV_ExitVehicle")
			net.SendToServer()

			SVMOD.ShortcutTime = CurTime() + SVMOD.FCFG.ShortcutTime
		end

	else

		-- |
		-- ENTER VEHICLE
		-- |

		-- Get the vehicle
		local veh = ply:GetEyeTrace().Entity

		-- Return if not a vehicle
		if not SVMOD:IsVehicle(veh) then
			return -- DO NOT RETURN TRUE HERE!
		end

		-- Return if the vehicle is picked up from the physgun
		if veh.SV_PhysgunPickup then
			return true
		end

		-- Return if too far
		if ply:GetShootPos():DistToSqr(veh:GetPos()) > 30000 then
			return true
		end

		-- Check if shortcut is not in cooldown
		if CurTime() >= SVMOD.ShortcutTime then
			net.Start("SV_EnterVehicle")
			net.SendToServer()

			SVMOD.ShortcutTime = CurTime() + SVMOD.FCFG.ShortcutTime
		end

	end

	-- Prevent the bind
	return true
end)

hook.Add("PlayerBindPress", "SV_SwitchSeat", function(ply, bind, pressed)
	local veh = ply:GetVehicle()
	if not SVMOD:IsVehicle(veh) then
		return
	end

	-- Return if the player does not attempt to switch seat
	if not pressed or not string.match(bind, "slot") then
		return
	end

	local SeatIndex = tonumber(string.Replace(bind, "slot", ""))
	if not isnumber(SeatIndex) then return end

	-- Check if shortcut is not in cooldown
	if CurTime() >= SVMOD.ShortcutTime then
		-- Conducteur + ALT maintenu + numéro de la place => expulse le passager
		-- de ce siège. Sans ALT, on change simplement de place.
		if veh:SV_IsDriverSeat() and (input.IsKeyDown(KEY_LALT) or input.IsKeyDown(KEY_RALT)) then
			net.Start("SV_KickSeat")
			net.WriteUInt(SeatIndex, 4) -- max: 15
			net.SendToServer()

			SVMOD.SV_PlayerKickedFromSeat = true
		else
			net.Start("SV_SwitchSeat")
			net.WriteUInt(SeatIndex, 4) -- max: 15
			net.SendToServer()
		end

		SVMOD.ShortcutTime = CurTime() + SVMOD.FCFG.ShortcutTime
	end

	-- Prevent the bind
	return true
end)

function SVMOD:CreateCSSeat(veh)
	local seat = ents.CreateClientProp()
	seat:SetModel("models/nova/jeep_seat.mdl")
	seat:SetParent(veh)
	seat:SetLocalPos(Vector(0, 0, 0))
	seat:SetLocalAngles(Angle(0, 0, 0))
	seat:Spawn()

	return seat
end

hook.Add("PhysgunPickup", "SV_DisableEnterOnPhysgunPickup", function(ply, ent)
	if SVMOD:IsVehicle(ent) then
		ent.SV_PhysgunPickup = true
	end
end)

hook.Add("PhysgunDrop", "SV_DisableEnterOnPhysgunDrop", function(ply, ent)
	if SVMOD:IsVehicle(ent) then
		ent.SV_PhysgunPickup = false
	end
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/seats/sh_seats.lua",[=[
--[[---------------------------------------------------------
   Name: SV_Vehicle:SV_IsDriverSeat()
   Type: Shared
   Desc: Returns true if it is a driver seat, false
		 otherwise.
-----------------------------------------------------------]]
function SVMOD.Metatable:SV_IsDriverSeat()
	-- return not self:SV_IsPassengerSeat()
	return self.SV_Data ~= nil
end

--[[---------------------------------------------------------
   Name: SV_Vehicle:SV_GetDriverSeat()
   Type: Shared
   Desc: Returns the driver seat of the vehicle, self if the
		 vehicle is already the driver seat.
-----------------------------------------------------------]]
function SVMOD.Metatable:SV_GetDriverSeat()
	local parent = self:GetParent()

	if IsValid(parent) and SVMOD:IsVehicle(parent) then
		return parent
	end

	return self
end

--[[---------------------------------------------------------
   Name: SV_Vehicle:SV_IsPassengerSeat()
   Type: Shared
   Desc: Returns true if it is a passenger seat, false
		 otherwise.
-----------------------------------------------------------]]
function SVMOD.Metatable:SV_IsPassengerSeat()
	-- return IsValid(self:GetParent()) and self:GetParent():IsVehicle()
	return self.SV_Data == nil
end

--[[---------------------------------------------------------
   Name: SV_Vehicle:SV_GetPassengerSeats()
   Type: Shared
   Desc: Returns a list of all passenger seats of the
		 vehicle. Returns a list of all passenger seats of
		 the vehicle. Seats with no seated player are not
		 created, and therefore cannot be included in this
		 table.
-----------------------------------------------------------]]
function SVMOD.Metatable:SV_GetPassengerSeats()
	local passengerSeats = {}

	for _, child in ipairs(self:SV_GetDriverSeat():GetChildren()) do
		if child:GetClass() == "prop_vehicle_prisoner_pod" then
			table.insert(passengerSeats, child)
		end
	end

	return passengerSeats
end

--[[---------------------------------------------------------
   Name: SV_Vehicle:SV_GetAllPlayers()
   Type: Shared
   Desc: Returns a table with the driver and passengers of a
		 vehicle.
-----------------------------------------------------------]]
function SVMOD.Metatable:SV_GetAllPlayers()
	local players = {}

	if IsValid(self:SV_GetDriverSeat():GetDriver()) then
		table.insert(players, self:SV_GetDriverSeat():GetDriver())
	end

	for _, veh in ipairs(self:SV_GetPassengerSeats()) do
		if IsValid(veh:GetDriver()) then
			table.insert(players, veh:GetDriver())
		end
	end

	return players
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/sh_main.lua",[=[
-- @class SV_Vehicle
-- @shared

hook.Add("SV_Enabled", "SV_PrintConsole", function()
	if SERVER then
		SVMOD:PrintConsole(SVMOD.LOG.Info, "Addon enabled server-side.")
	else -- CLIENT
		SVMOD:PrintConsole(SVMOD.LOG.Info, "Addon enabled client-side.")
	end
end)

hook.Add("SV_Disabled", "SV_PrintConsole", function()
	if SERVER then
		SVMOD:PrintConsole(SVMOD.LOG.Info, "Addon disabled server-side.")
	else -- CLIENT
		SVMOD:PrintConsole(SVMOD.LOG.Info, "Addon disabled client-side.")
	end
end)

-- Gets the state of the SVMod.
--
-- Can return nil if the addon does not yet know its
-- status.
-- @treturn boolean True if enabled, false if disabled, nil if unknown.
-- @internal
function SVMOD:GetAddonState()
	if SERVER then
		-- From the configuration file
		return self.CFG.IsEnabled
	else -- CLIENT
		-- Given by the server, can be nil
		return self.IsEnabled
	end
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/sh_utilitaries.lua",[=[
function SVMOD:AddPlurial(value)
	if value > 1 then
		return "s"
	end
	return ""
end

if SERVER then
	local nextAction = {}

	-- Per-player rate limiter for networked actions.
	-- Prevents a modified client from spamming state toggles
	-- (horn, lights, blinkers...) that each broadcast a net message.
	-- @treturn boolean False if the action is still on cooldown.
	function SVMOD:Throttle(ply, key, delay)
		if not IsValid(ply) then return false end

		local id = ply:UserID()
		local actions = nextAction[id]
		if not actions then
			actions = {}
			nextAction[id] = actions
		end

		if (actions[key] or 0) > CurTime() then
			return false
		end

		actions[key] = CurTime() + (delay or 0.15)
		return true
	end

	hook.Add("PlayerDisconnected", "SV_ClearThrottle", function(ply)
		nextAction[ply:UserID()] = nil
	end)
end

function SVMOD:RotateAroundAxis(ang1, ang2)
	ang1:RotateAroundAxis(ang1:Forward(), ang2.p)
	ang1:RotateAroundAxis(ang1:Right(), ang2.r)
	ang1:RotateAroundAxis(ang1:Up(), ang2.y)

	return ang1
end

-- SUNSET PERF 22/12/2026 : une seule passe. Avant, table.Copy (deja recursif) etait refait a chaque niveau : les
-- feuilles d'une fiche vehicule etaient copiees 3 a 5 fois. Metatables gardees (Color), comme table.Copy.
function SVMOD:DeepCopy(tab)
	local result = setmetatable({}, debug.getmetatable(tab))

	for k, v in pairs(tab) do
		if istable(v) then
			result[k] = SVMOD:DeepCopy(v)
		elseif isvector(v) then
			result[k] = Vector(v.x, v.y, v.z)
		elseif isangle(v) then
			result[k] = Angle(v.x, v.y, v.z)
		elseif type(v) ~= "pixelvis_handle_t" and type(v) ~= "ProjectedTexture" then
			result[k] = v
		end
	end

	return result
end

SVMOD.LOG = {
	Info = Color(102, 181, 255),
	Alert = Color(255, 186, 102),
	Error = Color(255, 102, 102)
}

function SVMOD:PrintConsole(type, message)
	MsgC(type, "[VCMod] ", Color(255, 255, 255), message, "\n")
end

function SVMOD:GetVehicleList()
	local result = {}

	-- SUNSET PERF 22/12/2026 : GetForEdit = la vraie liste, sans copie profonde. Les appelants ne font que lire.
	for _, veh in pairs(list.GetForEdit("Vehicles")) do
		if not SVMOD.FCFG.BlacklistedModels[veh.Model:lower()] then
			table.insert(result, veh)
		end
	end

	return result
end

function SVMOD:GetConflictList()
	local result = ""

	for _, v in ipairs(self.FCFG.ConflictList) do
		if _G[v.Variable] ~= nil then
			result = result .. v.Name .. ", "
		end
	end

	if #result > 0 then
		result = string.sub(result, 1, -3)
	end

	return result
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/shortcuts/cl_shortcuts.lua",[=[
hook.Add("SV_PlayerEnteredVehicle", "SV_StartShortcutsThink", function(_, veh)
	local LastShortcut
	hook.Add("Think", "SV_DetectShortcuts", function()
		-- Return if menu open
		if vgui.CursorVisible() then return end

		-- Return if not driver seat
		local veh = LocalPlayer():GetVehicle()
		if not SVMOD:IsVehicle(veh) or not veh:SV_IsDriverSeat() then return end

		if LastShortcut and not (input.IsKeyDown(LastShortcut.Key) or input.IsMouseDown(LastShortcut.Key)) then
			if LastShortcut.ReleasedFunction then
				LastShortcut.ReleasedFunction(veh)

				if not LastShortcut.BypassTimer then
					SVMOD.ShortcutTime = CurTime() + SVMOD.FCFG.ShortcutTime
				end
			end

			LastShortcut = nil
		end

		-- Return if shortcut in cooldown
		if CurTime() < SVMOD.ShortcutTime then
			return
		end

		for _, s in ipairs(SVMOD.Shortcuts) do
			if (input.IsKeyDown(s.Key) or input.IsMouseDown(s.Key)) and (not LastShortcut or s.Key ~= LastShortcut.Key) then
				if s.PressedFunction then
					s.PressedFunction(veh)

					if not s.BypassTimer then
						SVMOD.ShortcutTime = CurTime() + SVMOD.FCFG.ShortcutTime
					end
				end

				LastShortcut = s

				break
			end
		end
	end)
end)

hook.Add("SV_PlayerLeaveVehicle", "SV_StopShortcutsThink", function()
	hook.Remove("Think", "SV_DetectShortcuts")
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/shortcuts/sh_shortcuts.lua",[=[
-- Une "voiture de police" = un véhicule équipé de gyrophares ELS.
-- Sur ces véhicules, le clic gauche pilote les gyrophares et le clic droit
-- la sirène (au lieu des clignotants).
local function isPoliceCar(veh)
	return veh.SV_Data and veh.SV_Data.FlashingLights and #veh.SV_Data.FlashingLights > 0
end

SVMOD.Shortcuts = {
	{
		Name = "svmod.shortcuts.honking",
		DefaultKey = KEY_R,
		Key = KEY_R,
		BypassTimer = true,
		PressedFunction = function(veh)
			SVMOD:SetHornState(true)
		end,
		ReleasedFunction = function(veh)
			SVMOD:SetHornState(false)
		end
	},
	{
		Name = "svmod.shortcuts.lock",
		DefaultKey = KEY_N,
		Key = KEY_N,
		ReleasedFunction = function(veh)
			if SVMOD.SV_PlayerKickedFromSeat then
				SVMOD.SV_PlayerKickedFromSeat = nil
			else
				SVMOD:SwitchLockState()
			end
		end
	},
	{
		Name = "svmod.shortcuts.left_blinkers",
		DefaultKey = MOUSE_LEFT,
		Key = MOUSE_LEFT,
		PressedFunction = function(veh)
			if isPoliceCar(veh) then
				-- Voiture de police : gyrophares (lumières)
				SVMOD:SetFlashingLightsState(not veh:SV_GetFlashingLightsState())
			elseif veh:SV_GetLeftBlinkerState() then
				SVMOD:SetLeftBlinkerState(false)
			else
				SVMOD:SetLeftBlinkerState(true)
			end
		end
	},
	{
		Name = "svmod.shortcuts.right_blinkers",
		DefaultKey = MOUSE_RIGHT,
		Key = MOUSE_RIGHT,
		PressedFunction = function(veh)
			if isPoliceCar(veh) then
				-- Voiture de police : sirène (son)
				SVMOD:SetSirenState(not veh:SV_GetSirenState())
			elseif veh:SV_GetRightBlinkerState() then
				SVMOD:SetRightBlinkerState(false)
			else
				SVMOD:SetRightBlinkerState(true)
			end
		end
	},
	{
		Name = "svmod.shortcuts.hazard",
		DefaultKey = KEY_COMMA,
		Key = KEY_COMMA,
		PressedFunction = function(veh)
			if veh:SV_GetHazardLightsState() then
				SVMOD:SetHazardLightsState(false)
			else
				SVMOD:SetHazardLightsState(true)
			end
		end
	}
}]=])
A("addons/sunseteasy_svmod/lua/","svmod/vehicles/cl_vehicles.lua",[=[
game.AddParticles("particles/fire_01.pcf")
PrecacheParticleSystem("smoke_small_01")

hook.Add("InitPostEntity", "SV_InitializeCS", function()
	SVMOD.ShortcutTime = CurTime()
end)

net.Receive("SV_PlayerEnteredVehicle", function()
	local veh = net.ReadEntity()

	hook.Run("SV_PlayerEnteredVehicle", LocalPlayer(), veh)
end)

net.Receive("SV_PlayerLeaveVehicle", function()
	local veh = net.ReadEntity()

	hook.Run("SV_PlayerLeaveVehicle", LocalPlayer(), veh)
end)

-- SUNSET PERF 29/10/2026 : capture du 28/10 (85 joueurs) : SV_GetVehicleStates recu 49 fois/s
-- (0,065 ms/tick et 47 Ko/s de dechets cote serveur, 2 messages renvoyes a chaque fois), presque
-- tout venant de NotifyShouldTransmit plus bas. Le serveur publie maintenant klaxon et sirene
-- en NW2 sur la voiture ("SV_Klaxon", "SV_Sirene") : on les lit ici, sans aller-retour.
-- Ancien serveur (pas de drapeau SV_KlaxonNW2 / SV_SireneNW2) ou cl_horn / cl_flashinglights
-- pas encore recharges : on redemande au serveur comme avant.
local function sonsParNW2()
	return SVMOD.SV_EtatKlaxon and SVMOD.SV_EtatSirene and GetGlobal2Bool("SV_KlaxonNW2") and GetGlobal2Bool("SV_SireneNW2")
end

-- Un changement de NW2 qui arrive apres le retour de la voiture dans la vue : on l'applique
-- s'il differe de ce qu'on a (en temps normal le message SV_TurnHorn / SV_TurnFlashingSound
-- est arrive avant et il n'y a rien a faire). Voiture hors de vue : rien, NotifyShouldTransmit
-- lira la valeur a son retour.
local function proxyKlaxon(veh, _, _, new)
	if veh:IsDormant() or not sonsParNW2() or not SVMOD:IsVehicle(veh) then return end

	new = new and true or false
	if (veh.SV_States.Horn and true or false) ~= new then
		SVMOD:SV_EtatKlaxon(veh, new)
	end
end

local function proxySirene(veh, _, _, new)
	if veh:IsDormant() or not sonsParNW2() or not SVMOD:IsVehicle(veh) then return end

	new = new and true or false
	if (veh.SV_States.Siren and true or false) ~= new then
		SVMOD:SV_EtatSirene(veh, new)
	end
end

local function suivreSons(veh)
	veh:SetNW2VarProxy("SV_Klaxon", proxyKlaxon)
	veh:SetNW2VarProxy("SV_Sirene", proxySirene)
end

hook.Add("SV_LoadVehicle", "SV_GetVehicleStates", function(veh)
	suivreSons(veh)

	net.Start("SV_GetVehicleStates")
	net.WriteEntity(veh)
	net.WriteBool(false)
	net.SendToServer()
end)

-- Lua refresh : voitures deja chargees
for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
	if SVMOD:IsVehicle(veh) and veh.SV_Data then
		suivreSons(veh)
	end
end

-- SUNSET 25/09/2026 : klaxon / sirene bloques. Leurs ordres on/off partent en SendPVS :
-- une voiture qui sort de notre vue en klaxonnant ne nous envoie jamais le « off », et le
-- son restait en boucle la ou on l'avait vue pour la derniere fois. On coupe donc ces sons
-- quand la voiture sort de notre vue, et on redemande leur etat quand elle revient.
hook.Add("NotifyShouldTransmit", "SV_SonsHorsDeVue", function(veh, visible)
	if not veh:IsVehicle() then return end -- SUNSET PERF 22/12/2026 : appele pour toutes les entites, tri le moins cher d'abord
	if not SVMOD:IsVehicle(veh) or not veh:SV_IsDriverSeat() then return end

	if not visible then
		if veh.SV_HornSound then veh.SV_HornSound:Stop() end
		if veh.SV_FlashingLightSound then veh.SV_FlashingLightSound:Stop() end
		return
	end

	-- SUNSET PERF 29/10/2026 : meme effet que la reponse du serveur (klaxon et sirene, allumes
	-- ou eteints), sans attendre l'aller-retour
	if sonsParNW2() then
		SVMOD:SV_EtatKlaxon(veh, veh:GetNW2Bool("SV_Klaxon"))
		SVMOD:SV_EtatSirene(veh, veh:GetNW2Bool("SV_Sirene"))
		return
	end

	net.Start("SV_GetVehicleStates")
	net.WriteEntity(veh)
	net.WriteBool(true) -- sons seulement (klaxon + sirene, etat on OU off)
	net.SendToServer()
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/vehicles/cl_view.lua",[=[
hook.Add("SV_PlayerEnteredVehicle", "SV_AddWheelMouse", function()
	hook.Add("StartCommand", "SV_Wheel", function(ply, cmd)
		local veh = ply:GetVehicle()
		if not SVMOD:IsVehicle(veh) then return end

		veh = veh:SV_GetDriverSeat()

		if ply:GetVehicle():GetThirdPersonMode() and cmd:GetMouseWheel() ~= 0 then
			local A, B = veh:GetModelBounds() -- SUNSET PERF 22/12/2026 : lu seulement quand la molette bouge
			local Width = B.y - A.y
			veh:SetCameraDistance(math.Clamp(veh:GetCameraDistance() + (-cmd:GetMouseWheel() / 40), Width / 1000 * 3, Width / 1000 * 7))
		end

		-- Disable default camera distance
		cmd:SetMouseWheel(0)
	end)
end)

hook.Add("SV_PlayerLeaveVehicle", "SV_RemoveWheelMouse", function()
	hook.Remove("StartCommand", "SV_Wheel")
end)

-- Souplesse de la camera exterieure : temps (en secondes) que met la camera a
-- rattraper l'orientation du vehicule. Plus la valeur est haute, plus la camera
-- traine en virage. 0 = camera rigide (ancien comportement).
-- Ne concerne QUE les mouvements du vehicule : la souris reste rigide.
local cvSmooth = CreateClientConVar("svmod_camera_smooth", "0.15", true, false,
	"Souplesse de la camera exterieure en vehicule (secondes de rattrapage, 0 = rigide)", 0, 1)

local smoothVehAng, smoothFrame

-- Interpolation d'angle en passant par le plus court chemin (gere le franchissement
-- de la limite 180/-180, sinon la camera fait un tour complet).
-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 15h44 : SV_VehicleView 151 Ko/s de dechets en
-- conduisant (~2,9 Ko par image : une fonction de filtre, 2 tables de trace, ~15 Vector / Angle).
-- L'angle lisse (a nous, jamais rendu : LocalToWorld le copie) est mis a jour sur place, composante par
-- composante, chacune calculee a partir de l'ancienne valeur de la meme composante : memes nombres.
local function ApproachAngle(cur, target, frac)
	cur.p = cur.p + math.AngleDifference(target.p, cur.p) * frac
	cur.y = cur.y + math.AngleDifference(target.y, cur.y) * frac
	cur.r = cur.r + math.AngleDifference(target.r, cur.r) * frac
	return cur
end

-- SUNSET PERF 30/10/2026 : trace de la camera avec des tables gardees (le moteur copie start / endpos /
-- mins / maxs et remplit output), et un filtre unique qui lit le vehicule et le joueur de l'image en
-- cours (fPly / fSiege / fVehicule, poses juste avant la trace) : memes regles que l'ancien filtre.
local fPly, fSiege, fVehicule
local function filtreCamera(e)
	-- Le filtre doit retourner true pour que l'entite bloque la camera.
	-- Retourner nil revient a tout ignorer (bug : la camera traversait les props).
	if e == fPly or e == fSiege or e == fVehicule then return false end
	if e:IsVehicle() then return false end
	if e:IsPlayer() or e:IsNPC() then return false end

	-- Tout ce qui est accroche au vehicule (sieges, accessoires, feux SVMOD...)
	local parent = e:GetParent()
	while IsValid(parent) do
		if parent == fVehicule or parent == fSiege or parent:IsVehicle() then return false end
		parent = parent:GetParent()
	end

	if not e:IsSolid() then return false end

	local group = e:GetCollisionGroup()
	if group == COLLISION_GROUP_DEBRIS or group == COLLISION_GROUP_DEBRIS_TRIGGER
		or group == COLLISION_GROUP_WEAPON or group == COLLISION_GROUP_IN_VEHICLE
		or group == COLLISION_GROUP_PROJECTILE then
		return false
	end

	return true
end
local tTrCamera = { filter = filtreCamera, mask = MASK_SOLID, mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4) }
local tTrCameraRes = {}
tTrCamera.output = tTrCameraRes
local vHautFocus = Vector(0, 0, 75)
local vRecul, vOrigineCam = Vector(0, 0, 0), Vector(0, 0, 0)

hook.Add("CalcVehicleView", "SV_VehicleView", function(veh, ply, view)
	local veh = ply:GetVehicle()
	if not SVMOD:IsVehicle(veh) or not veh:GetThirdPersonMode() then return end

	local vehicle = veh
	veh = veh:SV_GetDriverSeat()

	if veh:GetCameraDistance() == 0 then
		veh:SetCameraDistance(0.8)
	end

	-- On ne lisse que l'orientation du vehicule.
	-- Si la vue exterieure n'etait pas active a la frame precedente (montee dans le
	-- vehicule, bascule 1ere/3eme personne, respawn...), on repart de l'angle reel
	-- pour eviter que la camera balaye tout l'ecran au premier affichage.
	local vehAng = veh:GetAngles()
	local smoothTime = cvSmooth:GetFloat()
	if smoothTime <= 0 or smoothFrame ~= FrameNumber() - 1 or not smoothVehAng then
		if smoothVehAng then smoothVehAng:Set(vehAng) else smoothVehAng = Angle(vehAng.p, vehAng.y, vehAng.r) end
	else
		-- Lissage exponentiel : independant du framerate, sans depassement.
		local frac = math.Clamp(1 - math.exp(-FrameTime() / smoothTime), 0, 1)
		smoothVehAng = ApproachAngle(smoothVehAng, vehAng, frac)
	end
	smoothFrame = FrameNumber()

	-- On isole l'orientation donnee par le joueur (exprimee dans le repere du
	-- vehicule), puis on la recompose sur le repere lisse. La souris agit donc a
	-- l'image pres, seule la rotation de la voiture traine.
	local _, mouseAng = WorldToLocal(vector_origin, view.angles, vector_origin, vehAng)
	local _, camAng = LocalToWorld(vector_origin, mouseAng, vector_origin, smoothVehAng)

	-- SUNSET PERF 30/10/2026 : focus = veh:GetPos() (Vector neuf, a nous) + (0, 0, 75) sur place ;
	-- origin = focus - (Forward * 250) * distance dans des Vector gardes (memes operations, meme ordre)
	local focus = veh:GetPos()
	focus:Add(vHautFocus)
	vRecul:Set(camAng:Forward())
	vRecul:Mul(250)
	vRecul:Mul(veh:GetCameraDistance())
	vOrigineCam:Set(focus)
	vOrigineCam:Sub(vRecul)

	fPly, fSiege, fVehicule = ply, veh, vehicle
	tTrCamera.start, tTrCamera.endpos = view.origin, vOrigineCam
	local tr = util.TraceHull(tTrCamera)
	tTrCamera.start = nil
	fPly, fSiege, fVehicule = nil, nil, nil

	view.origin = tr.HitPos
	view.drawviewer = true

	if tr.Hit and not tr.StartSolid then
		view.origin = view.origin + tr.HitNormal * 4
	end

	-- On vise le vehicule depuis la position finale de la camera : il reste centre
	-- meme quand la camera traine en virage ou qu'elle est repoussee par un mur.
	-- SUNSET PERF 30/10/2026 : focus (a nous, plus lu ensuite) devient focus - view.origin sur place
	focus:Sub(view.origin)
	local look = focus
	if look:LengthSqr() > 1 then
		view.angles = look:Angle()
	end

	return view
end)
]=])
A("addons/sunseteasy_svmod/lua/","svmod/vehicles/sh_speed.lua",[=[
-- @class SV_Vehicle
-- @shared

-- Gets the vehicle speed in km/h.
--
-- You should use the cached version if you are going to
-- call it often (like in a draw).
-- @treturn number Vehicle speed in km/h
function SVMOD.Metatable:SV_GetSpeed()
	local veh = self
	if self:SV_IsPassengerSeat() then
		veh = self:SV_GetDriverSeat()
	end

	return math.Round(veh:GetVelocity():Length() / 10.936133)
end

-- Returns the vehicle cached speed in km/h. This value
-- is updated once every 0.2 second.
--
-- You can call it every frame in a draw.
-- @treturn number Vehicle speed in km/h
function SVMOD.Metatable:SV_GetCachedSpeed()
	if not self.SV_SavedSpeed or not self.SV_SavedSpeedTime or CurTime() > self.SV_SavedSpeedTime then
		self.SV_SavedSpeed = self:SV_GetSpeed()
		self.SV_SavedSpeedTime = CurTime() + 0.2
	end

	return self.SV_SavedSpeed
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/vehicles/sh_vehicles.lua",[=[
-- @class SVMOD
-- @shared

-- Checks if the entity is a SV_Vehicle or not.
-- @treturn boolean True if the entity is a SV_Vehicle, false otherwise
function SVMOD:IsVehicle(veh)
	return IsValid(veh) and (veh.SV_IsEditMode or (veh.SV_GetDriverSeat and veh:SV_GetDriverSeat().SV_States ~= nil))
end

hook.Add("OnEntityCreated", "SV_LoadVehicle", function(ent)
	if not IsValid(ent) or not ent:IsVehicle() then return end

	if not SVMOD:GetAddonState() then
		-- Addon disabled or we do not know the state of the addon yet
		return
	end

	-- SVMod not loaded yet?!
	if not SVMOD.Data then
		return
	end

	if SERVER then
		-- Wait, because the entity is not fully loaded on the server!
		timer.Simple(FrameTime(), function()
			-- SVMOD:Compatiblity_VCMod_Seat_Fix()
			SVMOD:LoadVehicle(ent)
		end)
	else -- CLIENT
		SVMOD:LoadVehicle(ent)
	end
end)

hook.Add("EntityRemoved", "SV_UnloadVehicle", function(ent)
	if SVMOD:IsVehicle(ent) then
		-- Same as SVMOD:UnloadVehicle without removing pointers
		-- because it is unnecessary
		hook.Run("SV_UnloadVehicle", ent)
		hook.Run("SV_VehicleUnloaded", ent)
	end
end)

hook.Add("SV_Enabled", "SV_UpdateAndLoad", function()
	SVMOD:Data_Update(function()
		SVMOD:LoadAllVehicles()
	end)
end)

hook.Add("SV_Disabled", "SV_Unload", function()
	SVMOD:UnloadAllVehicles()
end)

-- Loads a vehicle, which allows it to become an SV Vehicle.
-- @tparam Vehicle Vehicle to be loaded
-- @internal
function SVMOD:LoadVehicle(veh)
	if not IsValid(veh) or not veh:IsVehicle() then
		return
	end

	local data = SVMOD:GetData(veh:GetModel())

	if (veh.SV_IsEditMode or data) or veh:GetNW2Bool("SV_IsSeat", false) then
		if SERVER and data then -- Is a driver seat
			local driver = veh:GetDriver()
			if IsValid(driver) then
				driver:ExitVehicle()
			end
		end

		-- Add pointers to the vehicle metatable
		for k, v in pairs(SVMOD.Metatable) do
			veh[k] = v
		end

		-- Get configuration and call InitEntity on driver seat ONLY
		if veh:GetModel() ~= "models/nova/airboat_seat.mdl" then
			veh.SV_States = {
				Headlights = false,
				BackLights = false,
				LeftBlinkers = false,
				RightBlinkers = false,
				HazardLights = false,
				FlashingLights = false,
				Siren = false,
				Horn = false
			}

			if data then
				veh.SV_Data = SVMOD:DeepCopy(data)

				hook.Run("SV_LoadVehicle", veh)
				hook.Run("SV_VehicleLoaded", veh)
			end
		end
	end
end

-- Unloads a vehicle, which allows it to become a basic vehicle.
-- @tparam SV_Vehicle SV_Vehicle to be unloaded
-- @internal
function SVMOD:UnloadVehicle(veh)
	if IsValid(veh) then
		hook.Run("SV_UnloadVehicle", veh)
		hook.Run("SV_VehicleUnloaded", ent)

		-- Remove pointers to the vehicle metatable
		for k, _ in pairs(SVMOD.Metatable) do
			veh[k] = nil
		end
	end
end

-- Loads all vehicles of the game.
-- @internal
function SVMOD:LoadAllVehicles()
	for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
		if SERVER and IsValid(veh) then
			local ply = veh:GetDriver()
			if IsValid(ply) then
				ply:ExitVehicle()
			end
		end

		SVMOD:LoadVehicle(veh)
	end
end

-- Unloads all vehicles of the game.
-- @internal
function SVMOD:UnloadAllVehicles()
	for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
		if SVMOD:IsVehicle(veh) then
			if SERVER then
				for _, ply in ipairs(veh:SV_GetAllPlayers()) do
					ply:ExitVehicle()
				end
			end

			timer.Simple(FrameTime() * 4, function()
				SVMOD:UnloadVehicle(veh)
			end)
		end
	end
end]=])
A("addons/sunseteasy_tags/lua/","sunseteasy_tags/cl_tags.lua",[=[
--[[
    SunsetEasyRP - Tags : client (rendu, touche, grille de choix)

    Rendu : un quad texture pose sur la surface (pas un decal du moteur) :
    aucune limite de decals, aucun souci d'orientation, visible par les
    joueurs qui arrivent apres. Eclairage approche par render.GetLightColor.

    Reglages joueur (console) :
      cl_sunset_tag_distance    distance d'affichage des tags
      cl_sunset_tag_luminosite  0 = tags en pleine lumiere, 1 = eclaires comme la map
]]--

local T = SunsetTags
local C = T.Config
local NET = T.NET

local cv_distance = CreateClientConVar("cl_sunset_tag_distance", tostring(C.DistanceAffichage), true, false, "Tags : distance d'affichage", 0, 20000)
local cv_lumiere = CreateClientConVar("cl_sunset_tag_luminosite", "1", true, false, "Tags : eclairage (0 = pleine lumiere)", 0, 3)

T.Tags = T.Tags or {}   -- [id] = tag
T.Ordre = T.Ordre or {} -- du plus ancien au plus recent (ordre de dessin)
T.Selection = T.Selection or cookie.GetString("sunset_tag_sel", "")

--[[----------------------------------------------------------------------
    Materiaux : un par sticker. Les VTF des stickers sont stockes retournes
    verticalement (pour les decals des armes) : on les remet a l'endroit par
    les coordonnees de texture (haut de l'image = v 1), dans le monde comme
    dans la grille.
------------------------------------------------------------------------]]
local mats = {}

local function Mat(id)
    local m = mats[id]
    if m then return m end

    -- catalogue TFA pas encore charge : on reessaiera
    local def = T.Sticker(id)
    if not def then return end

    m = CreateMaterial("sunsettag_" .. id, "UnlitGeneric", {
        ["$basetexture"] = def.decal,
        ["$translucent"] = 1,
        ["$vertexcolor"] = 1,
        ["$vertexalpha"] = 1,
        ["$nocull"] = 1
    })

    mats[id] = m
    return m
end

--[[----------------------------------------------------------------------
    Messages
------------------------------------------------------------------------]]
local dernierMsg, dernierMsgT = nil, 0

local function Info(ok, text)
    -- le meme refus en boucle ne remplit pas le chat
    if text == dernierMsg and RealTime() - dernierMsgT < 1.5 then return end
    dernierMsg, dernierMsgT = text, RealTime()

    chat.AddText(Color(255, 157, 43), "[Tags] ", ok and Color(235, 238, 245) or Color(255, 93, 108), text)

    if not ok then
        surface.PlaySound("buttons/button10.wav")
    end
end

net.Receive(NET.Msg, function()
    T.AchatAttente = nil
    Info(net.ReadBool(), net.ReadString())
end)

--[[----------------------------------------------------------------------
    Etat du joueur (envoye par le serveur) : tags debloques, delai restant
------------------------------------------------------------------------]]
T.Debloques = T.Debloques or {} -- [id] = true
T.EtatRecu = T.EtatRecu or false
T.FinDelai = T.FinDelai or 0

net.Receive(NET.Etat, function()
    local recu = net.ReadBool()
    local deb = {}

    for _ = 1, net.ReadUInt(12) do
        deb[net.ReadString()] = true
    end

    local reste = net.ReadFloat()

    -- tag tout juste debloque : son de reussite
    if T.EtatRecu then
        for id in pairs(deb) do
            if not T.Debloques[id] then
                surface.PlaySound("garrysmod/content_downloaded.wav")
                break
            end
        end
    end

    T.Debloques, T.EtatRecu = deb, recu
    T.FinDelai = CurTime() + reste
    T.AchatAttente = nil
end)

local function Debloque(id)
    return id ~= nil and T.Debloques[id] == true
end

local function DelaiRestant()
    return math.max(0, (T.FinDelai or 0) - CurTime())
end

local function Suncoins()
    local me = LocalPlayer()
    local v = IsValid(me) and me.GetLocalNWVar and me:GetLocalNWVar("SBuy:SunsetCoins", 0)
    return tonumber(v) or 0
end

local function Nombre(v)
    return string.Replace(string.Comma(math.floor(v)), ",", " ")
end

--[[----------------------------------------------------------------------
    Liste locale
------------------------------------------------------------------------]]
local APPARITION = 0.45

-- tags qui se chevauchent : le plus recent est dessine un peu au-dessus
-- (sinon les deux scintillent)
local function Couche(tag)
    local c = 0

    for _, o in ipairs(T.Ordre) do
        if o.n:Dot(tag.n) > 0.9 and o.pos:DistToSqr(tag.pos) < ((o.t + tag.t) * 0.71) ^ 2 then
            c = math.max(c, o.couche + 1)
        end
    end

    return math.min(c, 12)
end

-- petit nuage de peinture a la pose
local function EffetPose(tag)
    local em = ParticleEmitter(tag.pos)
    if not em then return end

    for _ = 1, 14 do
        local p = em:Add("particle/particle_smokegrenade", tag.pos + tag.n * 2 + VectorRand() * tag.t * 0.2)

        if p then
            p:SetVelocity(tag.n * math.Rand(10, 30) + VectorRand() * 12)
            p:SetDieTime(math.Rand(0.5, 0.9))
            p:SetStartAlpha(70)
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(3, 6))
            p:SetEndSize(math.Rand(10, 16))
            p:SetRoll(math.Rand(0, 360))
            p:SetAirResistance(60)
            p:SetColor(220, 220, 225)
        end
    end

    em:Finish()
end

local function RetirerLocal(id)
    local tag = T.Tags[id]
    if not tag then return end

    T.Tags[id] = nil

    for i = #T.Ordre, 1, -1 do
        if T.Ordre[i] == tag then
            table.remove(T.Ordre, i)
            break
        end
    end
end

local function AjouterLocal(tag, anim)
    RetirerLocal(tag.id)

    tag.n:Normalize()
    tag.u = tag.u - tag.n * tag.n:Dot(tag.u)
    tag.u:Normalize()
    tag.r = tag.u:Cross(tag.n)
    tag.couche = Couche(tag)

    -- coins (haut-gauche, haut-droite, bas-droite, bas-gauche), vus de face
    local hu, hr = tag.u * (tag.t * 0.5), tag.r * (tag.t * 0.5)
    tag.q = { tag.pos + hu - hr, tag.pos + hu + hr, tag.pos - hu + hr, tag.pos - hu - hr }

    if anim then
        tag.debut = RealTime()
        EffetPose(tag)
    end

    T.Tags[tag.id] = tag
    T.Ordre[#T.Ordre + 1] = tag
end

net.Receive(NET.Ajout, function()
    local anim = net.ReadBool()

    for _ = 1, net.ReadUInt(8) do
        AjouterLocal(T.LireTag(), anim)
    end
end)

net.Receive(NET.Retrait, function()
    for _ = 1, net.ReadUInt(16) do
        RetirerLocal(net.ReadUInt(16))
    end
end)

net.Receive(NET.Vider, function()
    T.Tags = {}
    T.Ordre = {}
end)

local function DemanderListe()
    net.Start(NET.Sync)
    net.SendToServer()
end

hook.Add("InitPostEntity", "SunsetTags_Sync", DemanderListe)

-- rechargement du fichier en cours de partie
if IsValid(LocalPlayer()) then
    DemanderListe()
end

--[[----------------------------------------------------------------------
    Rendu dans le monde : apres le decor et les modeles opaques (les pieds
    d'un joueur debout sur un tag le cachent), avant les vitres et l'eau.
------------------------------------------------------------------------]]
local function Lumiere(tag)
    local k = cv_lumiere:GetFloat()
    if k <= 0 then return 255, 255, 255 end

    -- lumiere lineaire -> ecran : x2 comme les lightmaps du moteur, puis gamma
    local l = render.GetLightColor(tag.pos + tag.n * 4)

    local function canal(v)
        return math.Clamp(((math.max(v, 0) * 2) ^ (1 / 2.2)) * k, 0.06, 1) * 255
    end

    return canal(l.x), canal(l.y), canal(l.z)
end

local vOff = Vector()
local vTmp = Vector()
local UV = { { 0, 1 }, { 1, 1 }, { 1, 0 }, { 0, 0 } }

local function Dessiner(tag, d, maxD, now)
    if not tag.lumT or now > tag.lumT then
        tag.lr, tag.lg, tag.lb = Lumiere(tag)
        tag.lumT = now + 2 + math.random()
    end

    local alpha, echelle = 1, 1

    if tag.debut then
        local p = (now - tag.debut) / APPARITION

        if p >= 1 then
            tag.debut = nil
        else
            alpha = p
            echelle = 0.8 + 0.2 * math.sin(p * math.pi * 0.5)
        end
    end

    -- s'efface en fondu sur ses 3 dernieres secondes (le serveur le retire ensuite)
    if tag.fin then
        local reste = tag.fin - CurTime()
        if reste <= 0 then return end
        alpha = alpha * math.Clamp(reste / 3, 0, 1)
    end

    -- fondu sur les derniers 15 % de la distance d'affichage
    alpha = alpha * math.Clamp((maxD - d) / (maxD * 0.15), 0, 1)
    if alpha <= 0 then return end

    -- decolle de la surface (plus loin, plus decolle : precision du z-buffer)
    vOff:Set(tag.n)
    vOff:Mul(0.25 + tag.couche * 0.08 + d * 0.0006)

    local r, g, b, a = tag.lr, tag.lg, tag.lb, alpha * 245

    render.SetMaterial(tag.mat)
    mesh.Begin(MATERIAL_QUADS, 1)

    for i = 1, 4 do
        local q = tag.q[i]

        if echelle < 1 then
            vTmp:Set(q)
            vTmp:Sub(tag.pos)
            vTmp:Mul(echelle)
            vTmp:Add(tag.pos)
        else
            vTmp:Set(q)
        end

        vTmp:Add(vOff)

        mesh.Position(vTmp)
        mesh.TexCoord(0, UV[i][1], UV[i][2])
        mesh.Color(r, g, b, a)
        mesh.AdvanceVertex()
    end

    mesh.End()
end

hook.Add("PostDrawOpaqueRenderables", "SunsetTags", function(depth, skybox, sky3d)
    if depth or skybox or sky3d then return end

    local list = T.Ordre
    if #list == 0 then return end

    local maxD = cv_distance:GetFloat()
    if maxD <= 0 then return end

    local eye, fwd = EyePos(), EyeVector()
    local maxD2 = maxD * maxD
    local now = RealTime()

    for i = 1, #list do
        local tag = list[i]

        if not tag.mat then
            tag.mat = Mat(tag.s)
        end

        if tag.mat then
            vTmp:Set(eye)
            vTmp:Sub(tag.pos)

            local d2 = vTmp:LengthSqr()

            -- trop loin, vu de dos (derriere le mur / sous le sol) ou derriere la camera
            if d2 < maxD2 and vTmp:Dot(tag.n) > 0 and -vTmp:Dot(fwd) > -tag.t then
                Dessiner(tag, math.sqrt(d2), maxD, now)
            end
        end
    end
end)

--[[----------------------------------------------------------------------
    Grille de choix des stickers
------------------------------------------------------------------------]]
local matBlur = Material("pp/blurscreen")

local COL = {
    voile = Color(8, 10, 22, 140),
    panel = Color(14, 17, 36, 235),
    carte = Color(24, 29, 58, 235),
    carteSurvol = Color(36, 43, 82, 245),
    accent = Color(255, 157, 43),
    texte = Color(240, 241, 247),
    gris = Color(165, 170, 196),
    mauvais = Color(255, 93, 108),
    bon = Color(110, 220, 140)
}

local polices = {}

local function Police(graisse, taille)
    local key = graisse .. taille .. "_" .. ScrH()
    local name = polices[key]
    if name then return name end

    name = "SunsetTags_" .. key
    surface.CreateFont(name, {
        font = "Montserrat " .. graisse,
        size = math.max(10, math.Round(taille * ScrH() / 1080)),
        weight = graisse == "Bold" and 800 or 600,
        extended = true,
        antialias = true
    })

    polices[key] = name
    return name
end

local function NomTouche()
    local k = input.GetKeyName(C.Touche)
    return k and string.upper(k) or "la touche"
end

-- etat de la touche : appui = heure de l'appui (nil = relachee)
local etat = { appui = nil, source = nil, menu = nil }

local Taguer

local function Temps(s)
    s = math.ceil(s)
    if s < 60 then return s .. " s" end
    return ("%d min %02d s"):format(math.floor(s / 60), s % 60)
end

-- cadenas dessine a la main (x, y : coin haut-gauche, s : cote)
local function Cadenas(x, y, s, col)
    local t = math.max(1, math.Round(s * 0.14))
    local corps = math.Round(s * 0.6)
    local cy = y + s - corps
    local aw = math.Round(s * 0.64)
    local ax = x + math.Round((s - aw) / 2)
    local ay = y + math.Round(s * 0.06)

    surface.SetDrawColor(col)
    surface.DrawRect(ax, ay, aw, t)
    surface.DrawRect(ax, ay, t, cy - ay + 1)
    surface.DrawRect(ax + aw - t, ay, t, cy - ay + 1)
    draw.RoundedBox(math.max(1, math.Round(s * 0.12)), x, cy, s, corps, col)
end

-- debloquer un tag : le serveur verifie le solde et debite
local function Acheter(id)
    T.AchatAttente = RealTime() + 6
    T.AchatId = id

    net.Start(NET.Acheter)
    net.WriteString(id)
    net.SendToServer()
end

local function AchatEnCours(id)
    return T.AchatAttente and RealTime() < T.AchatAttente and (id == nil or T.AchatId == id)
end

local function OuvrirMenu(maintien)
    if IsValid(etat.menu) then etat.menu:Remove() end

    local list = T.Stickers()

    if #list == 0 then
        Info(false, "Catalogue des stickers introuvable (addon des armes TFA).")
        return
    end

    local sc = ScrH() / 1080
    local cols = 10
    local rows = math.ceil(#list / cols)
    local gap = math.Round(8 * sc)
    local pad = math.Round(26 * sc)
    local head = math.Round(78 * sc)
    local foot = math.Round(62 * sc)
    local rad = math.Round(8 * sc)

    -- petits ecrans : les cases retrecissent pour que tout tienne
    local cell = math.floor(84 * sc)
    cell = math.min(cell, math.floor((ScrH() * 0.94 - head - foot - pad * 2 - gap * (rows - 1)) / rows))

    local gw = cols * cell + (cols - 1) * gap
    local gh = rows * cell + (rows - 1) * gap
    local bw, bh = gw + pad * 2, head + gh + foot + pad * 2
    local bx, by = math.floor((ScrW() - bw) / 2), math.floor((ScrH() - bh) / 2)
    local gx, gy = bx + pad, by + pad + head

    local cases = {}

    for i, def in ipairs(list) do
        local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
        cases[i] = { def = def, x = gx + c * (cell + gap), y = gy + r * (cell + gap) }
    end

    local pnl = vgui.Create("EditablePanel")
    pnl:SetPos(0, 0)
    pnl:SetSize(ScrW(), ScrH())
    pnl:MakePopup()
    -- le clavier reste au jeu : on peut bouger en choisissant, et la touche est lue
    pnl:SetKeyboardInputEnabled(false)
    pnl.Maintien = maintien
    pnl.Ouvert = RealTime()
    etat.menu = pnl

    -- touche des tags = touche de reddition de Realistic Police : on annule la reddition (sv_tags.lua)
    if Realistic_Police and Realistic_Police.SurrenderKey == C.Touche then
        net.Start(NET.Menu)
        net.SendToServer()
    end

    function pnl:OnRemove()
        if etat.menu == self then etat.menu = nil end
    end

    function pnl:Think()
        local me = LocalPlayer()

        if not IsValid(me) or not me:Alive() or not T.PeutTagger(me) or gui.IsGameUIVisible() then
            self:Remove()
            return
        end

        -- curseur pose sur le sticker deja choisi : relacher sans bouger le retague
        if not self.CurseurPlace then
            self.CurseurPlace = true
            local cx, cy = ScrW() / 2, ScrH() / 2

            for _, cs in ipairs(cases) do
                if cs.def.id == T.Selection then
                    cx, cy = cs.x + cell / 2, cs.y + cell / 2
                    break
                end
            end

            input.SetCursorPos(cx, cy)
        end

        local mx, my = self:CursorPos()
        self.Survol = nil

        for _, cs in ipairs(cases) do
            if mx >= cs.x and mx < cs.x + cell and my >= cs.y and my < cs.y + cell then
                self.Survol = cs.def.id
                break
            end
        end

        if self.Survol ~= self.DernierSurvol then
            if self.Survol and self.DernierSurvol ~= nil then
                surface.PlaySound("garrysmod/ui_hover.wav")
            end

            self.DernierSurvol = self.Survol or false
        end

        -- surface visee, testee 10 fois par seconde
        if not self.ProchainTest or RealTime() > self.ProchainTest then
            self.ProchainTest = RealTime() + 0.1
            local pos, raison = T.Placement(me)
            self.SurfaceOk, self.SurfaceRaison = pos ~= nil, raison
        end
    end

    function pnl:OnMousePressed(code)
        local mx, my = self:CursorPos()

        if code == MOUSE_LEFT and self.Survol then
            local id = self.Survol

            if Debloque(id) then
                -- la touche encore maintenue ne retaguera pas en la relachant
                etat.appui = nil
                self:Remove()
                Taguer(id)
                return
            end

            -- tag a acheter : 1er clic arme, 2e clic (dans les 4 s) achete
            if AchatEnCours() then return end

            if self.Arme == id and RealTime() < self.ArmeFin then
                self.Arme = nil
                Acheter(id)
            else
                self.Arme, self.ArmeFin = id, RealTime() + 4
            end

            surface.PlaySound("garrysmod/ui_click.wav")
        elseif code == MOUSE_RIGHT or mx < bx or mx > bx + bw or my < by or my > by + bh then
            etat.appui = nil
            self:Remove()
        end
    end

    function pnl:Paint(w, h)
        local p = math.Clamp((RealTime() - self.Ouvert) / 0.12, 0, 1)

        -- decor flou et assombri
        surface.SetMaterial(matBlur)
        surface.SetDrawColor(255, 255, 255, 255)

        for i = 1, 2 do
            matBlur:SetFloat("$blur", i * 2 * p)
            matBlur:Recompute()
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(0, 0, w, h)
        end

        surface.SetDrawColor(COL.voile.r, COL.voile.g, COL.voile.b, COL.voile.a * p)
        surface.DrawRect(0, 0, w, h)

        surface.SetAlphaMultiplier(p)

        draw.RoundedBox(math.Round(12 * sc), bx, by, bw, bh, COL.panel)

        -- en-tete
        draw.SimpleText("TAGS", Police("Bold", 30), bx + pad, by + pad - math.Round(4 * sc), COL.texte)
        surface.SetDrawColor(COL.accent)
        surface.DrawRect(bx + pad, by + pad + math.Round(34 * sc), math.Round(46 * sc), math.max(2, math.Round(3 * sc)))
        local regle = ("Appui bref sur %s : retague le dernier · 1 tag à la fois"):format(NomTouche())

        if C.Duree > 0 then
            regle = regle .. (", effacé après %s"):format(C.Duree % 60 == 0 and (C.Duree / 60 .. " min") or Temps(C.Duree))
        end

        draw.SimpleText(regle, Police("Medium", 15), bx + pad, by + pad + math.Round(44 * sc), COL.gris)

        -- a droite : delai avant le prochain tag, sinon etat de la surface visee
        local reste = DelaiRestant()
        local txt, col

        if reste > 0 then
            txt, col = "Prochain tag dans " .. Temps(reste), COL.accent
        elseif self.SurfaceOk then
            txt, col = "Surface OK", COL.bon
        else
            txt, col = self.SurfaceRaison or "...", COL.mauvais
        end

        local f = Police("Medium", 16)
        surface.SetFont(f)
        local tw = surface.GetTextSize(txt)
        local ty = by + pad + math.Round(14 * sc)
        local dot = math.Round(10 * sc)

        draw.SimpleText(txt, f, bx + bw - pad, ty, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.RoundedBox(dot / 2, bx + bw - pad - tw - dot - math.Round(8 * sc), ty - dot / 2, dot, dot, col)

        local solde = T.EtatRecu and ("Solde : %s Suncoins"):format(Nombre(Suncoins())) or "Chargement de tes tags..."
        draw.SimpleText(solde, Police("Medium", 15), bx + bw - pad, by + pad + math.Round(44 * sc), COL.gris, TEXT_ALIGN_RIGHT)

        -- stickers
        local nbDeb = 0
        -- 21/12/2026 : au plus 6 images de tag ouvertes par image du jeu (avant : les 80 d'un coup a la premiere ouverture, le
        -- jeu se figeait) ; celui qui est survole passe toujours
        local iNeufs = 0
        local fp = Police("Bold", 13)
        local lock = math.Round(cell * 0.17)

        for _, cs in ipairs(cases) do
            local id = cs.def.id
            local survol = id == self.Survol
            local deb = Debloque(id)
            local arme = self.Arme == id and RealTime() < self.ArmeFin

            if deb then nbDeb = nbDeb + 1 end

            if survol or arme then
                draw.RoundedBox(rad + 2, cs.x - 2, cs.y - 2, cell + 4, cell + 4, COL.accent)
            end

            draw.RoundedBox(rad, cs.x, cs.y, cell, cell, survol and COL.carteSurvol or COL.carte)

            local m = mats[id]

            if not m and (iNeufs < 6 or survol) then
                iNeufs = iNeufs + 1
                m = Mat(id)
            end

            if m then
                local ins = math.Round(cell * (survol and 0.05 or 0.12))
                surface.SetMaterial(m)
                surface.SetDrawColor(255, 255, 255, deb and 255 or (survol and 150 or 70))
                surface.DrawTexturedRectUV(cs.x + ins, cs.y + ins, cell - ins * 2, cell - ins * 2, 0, 1, 1, 0)
            end

            if deb then
                -- dernier tag choisi
                if id == T.Selection then
                    local s = math.Round(8 * sc)
                    draw.RoundedBox(s / 2, cs.x + cell - s - math.Round(5 * sc), cs.y + math.Round(5 * sc), s, s, COL.accent)
                end
            else
                Cadenas(cs.x + cell - lock - math.Round(6 * sc), cs.y + math.Round(6 * sc), lock, COL.texte)

                -- prix en bas de la case
                local prix = AchatEnCours(id) and "..." or (arme and "ACHETER ?" or Nombre(C.Prix))
                surface.SetFont(fp)
                local pw, ph = surface.GetTextSize(prix)
                pw, ph = pw + math.Round(12 * sc), ph + math.Round(2 * sc)
                local px, py = cs.x + math.Round((cell - pw) / 2), cs.y + cell - ph - math.Round(5 * sc)

                draw.RoundedBox(math.Round(ph / 2), px, py, pw, ph, arme and COL.accent or COL.panel)
                draw.SimpleText(prix, fp, cs.x + cell / 2, py + ph / 2, arme and COL.panel or COL.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        -- pied : tag survole (nom + etat) et aide
        local fy = gy + gh + math.Round(foot / 2) + math.Round(4 * sc)
        local def = T.Sticker(self.Survol)
        local ligne, colLigne

        if not def then
            ligne, colLigne = ("%d / %d tags débloqués"):format(nbDeb, #cases), COL.gris
        elseif Debloque(def.id) then
            ligne, colLigne = "Débloqué · utilisable à volonté", COL.bon
        elseif AchatEnCours(def.id) then
            ligne, colLigne = "Achat en cours...", COL.gris
        elseif self.Arme == def.id and RealTime() < self.ArmeFin then
            ligne, colLigne = ("Clique encore pour l'acheter (%s Suncoins)"):format(Nombre(C.Prix)), COL.accent
        else
            ligne, colLigne = ("%s Suncoins · débloqué pour toujours"):format(Nombre(C.Prix)), COL.accent
        end

        draw.SimpleText(def and def.nom or "Aucun tag survolé", Police("Bold", 21), bx + pad, fy - math.Round(9 * sc),
            def and COL.texte or COL.gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(ligne, Police("Medium", 14), bx + pad, fy + math.Round(13 * sc), colLigne, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local aide = self.Maintien
            and ("Relâche %s sur un tag débloqué pour taguer · ailleurs pour annuler"):format(NomTouche())
            or "Clic : taguer ou acheter · clic droit : fermer"

        draw.SimpleText(aide, Police("Medium", 15), bx + bw - pad, fy, COL.gris, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        surface.SetAlphaMultiplier(1)
    end
end

--[[----------------------------------------------------------------------
    Touche : appui bref = dernier sticker, maintenue = grille
------------------------------------------------------------------------]]
local MAINTIEN = 0.2

function Taguer(id)
    if not T.Sticker(id) then return end

    if not Debloque(id) then
        Info(false, ("Débloque d'abord ce tag (%s Suncoins) : maintiens %s."):format(Nombre(C.Prix), NomTouche()))
        return
    end

    T.Selection = id
    cookie.Set("sunset_tag_sel", id)

    -- verifications locales pour un retour immediat (le serveur refait tout)
    local reste = DelaiRestant()

    if reste > 0 then
        Info(false, "Prochain tag dans " .. Temps(reste) .. ".")
        return
    end

    local pos, raison = T.Placement(LocalPlayer())

    if not pos then
        Info(false, raison)
        return
    end

    -- en attendant la reponse : le serveur renvoie le vrai delai si le tag est pose
    T.FinDelai = CurTime() + 1

    net.Start(NET.Poser)
    net.WriteString(id)
    net.SendToServer()
end

local function Appuyer(source)
    if etat.appui then return end

    local me = LocalPlayer()
    if not T.PeutTagger(me) then return end

    -- grille ouverte au clic : la touche la referme
    if IsValid(etat.menu) then
        if not etat.menu.Maintien then etat.menu:Remove() end
        return
    end

    -- touche tapee dans le chat, une zone de texte ou un autre menu ouvert : ignoree
    if vgui.CursorVisible() or vgui.GetKeyboardFocus() or gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
    if me:IsTyping() or not me:Alive() or me:InVehicle() then return end

    etat.appui, etat.source = RealTime(), source
end

local function Relacher()
    if not etat.appui then return end
    etat.appui = nil

    local menu = etat.menu

    if IsValid(menu) and menu.Maintien then
        local id = menu.Survol

        -- tag pas encore achete : la grille reste ouverte (au clic) pour l'acheter
        if id and not Debloque(id) then
            menu.Maintien = false
            return
        end

        menu:Remove()
        if id then Taguer(id) end
        return
    end

    -- appui bref : dernier tag choisi, sinon la grille
    if Debloque(T.Selection) then
        Taguer(T.Selection)
    else
        OuvrirMenu(false)
    end
end

local function ToucheEnfoncee(code)
    if not code or code <= 0 then return false end

    if code >= MOUSE_FIRST and code <= MOUSE_LAST then
        return input.IsMouseDown(code)
    end

    return input.IsKeyDown(code)
end

-- touche de la config (J), lue directement au clavier
local toucheAvant = false

hook.Add("Think", "SunsetTags_Touche", function()
    local bas = ToucheEnfoncee(C.Touche)
    local vientDAppuyer = bas and not toucheAvant
    toucheAvant = bas

    if vientDAppuyer then
        Appuyer("touche")
    end

    if not etat.appui then return end

    if etat.source == "touche" and not bas then
        Relacher()
        return
    end

    if not IsValid(etat.menu) and RealTime() - etat.appui >= MAINTIEN then
        OuvrirMenu(true)
    end
end)

-- ancienne version (touche spray T) : hook retire au rechargement du fichier
hook.Remove("PlayerBindPress", "SunsetTags")

-- autre touche : bind <touche> +sunset_tag
concommand.Add("+sunset_tag", function()
    Appuyer("cmd")
end)

concommand.Add("-sunset_tag", function()
    if etat.source == "cmd" then Relacher() end
end)

-- grille sans touche (clic pour taguer)
concommand.Add("sunset_tag_menu", function()
    if T.PeutTagger(LocalPlayer()) then
        OuvrirMenu(false)
    end
end)
]=])
A("addons/sunseteasy_tags/lua/","sunseteasy_tags/sh_config.lua",[=[
--[[
    SunsetEasyRP - Tags : configuration
]]--

SunsetTags.Config = {
    -- touche des tags (enums KEY_*) : appui bref = dernier sticker, maintenue = grille.
    -- G est deja pris (ceinture du concessionnaire, mute de la radio), T aussi (reddition police)
    Touche = KEY_J,

    -- distance max entre les yeux du joueur et la surface taguee (unites)
    Distance = 110,

    -- cote du tag (unites, ~1 unite = 2 cm)
    Taille = 52,

    -- prix d'un tag en Suncoins : une fois achete, il est debloque pour toujours
    -- (utilisations illimitees), garde en base MySQL
    Prix = 300,

    -- delai entre deux tags d'un meme joueur (secondes), garde meme s'il se reconnecte
    Delai = 60,

    -- tags gardes par joueur : au-dela, son plus ancien tag disparait
    MaxParJoueur = 1,

    -- tags gardes sur la map en tout : au-dela, le plus ancien disparait
    MaxTotal = 150,

    -- duree de vie d'un tag (secondes), 0 = jusqu'au reboot / cleanup de la map
    Duree = 600,

    -- son joue a la pose
    Son = "player/sprayer.wav",

    -- distance d'affichage par defaut (le joueur peut la changer : cl_sunset_tag_distance)
    DistanceAffichage = 3000,
}

-- grille ouverte a tous ; pour taguer il faut en plus avoir achete le tag
function SunsetTags.PeutTagger(ply)
    return IsValid(ply)
end

-- moderation : sunset_tag_effacer, sunset_tag_vider
function SunsetTags.EstAdmin(ply)
    return IsValid(ply) and ply:IsSuperAdmin()
end
]=])
A("addons/sunseteasy_tags/lua/","sunseteasy_tags/sh_tags.lua",[=[
--[[
    SunsetEasyRP - Tags : partage (catalogue, placement, reseau)
]]--

local T = SunsetTags
local C = T.Config

T.NET = {
    Poser = "SunsetTags_Poser",     -- client -> serveur : taguer (id du sticker), le serveur fait sa propre trace
    Sync = "SunsetTags_Sync",       -- client -> serveur : liste complete a l'arrivee en jeu
    Menu = "SunsetTags_Menu",       -- client -> serveur : grille ouverte (annule la reddition sur T)
    Acheter = "SunsetTags_Acheter", -- client -> serveur : debloquer un tag (id du sticker)
    Etat = "SunsetTags_Etat",       -- serveur -> joueur : tags debloques + delai restant
    Ajout = "SunsetTags_Ajout",     -- serveur -> clients : nouveaux tags
    Retrait = "SunsetTags_Retrait", -- serveur -> clients : tags effaces
    Vider = "SunsetTags_Vider",     -- serveur -> clients : plus aucun tag
    Msg = "SunsetTags_Msg"          -- serveur -> joueur : resultat d'une action
}

--[[----------------------------------------------------------------------
    Catalogue : les stickers d'armes (tfa_sunset_stickers.lua). TFA se
    charge apres cet addon : on le lit a la demande, jamais au chargement.
------------------------------------------------------------------------]]
function T.Stickers()
    local S = TFA and TFA.Sunset
    return S and S.StickerList or {}
end

function T.Sticker(id)
    local S = TFA and TFA.Sunset
    return isstring(id) and S and S.StickerById and S.StickerById[id] or nil
end

--[[----------------------------------------------------------------------
    Placement : le meme calcul cote client (retour immediat) et cote serveur
    (seul a faire foi).
------------------------------------------------------------------------]]
local WORLD_UP = Vector(0, 0, 1)

-- Repere du tag. n : normale de la surface, eyeUp : haut de l'ecran du joueur.
-- Renvoie u (haut de l'image) et r (droite de l'image vue de face).
--  * mur : l'image reste droite (haut = haut du monde) ;
--  * sol / plafond : l'image est lisible depuis l'endroit ou se tient le joueur.
function T.Repere(n, eyeUp)
    local u

    if math.abs(n.z) < 0.7 then
        u = WORLD_UP - n * n.z
    else
        u = eyeUp - n * n:Dot(eyeUp)

        if u:LengthSqr() < 1e-4 then
            u = Vector(1, 0, 0) - n * n.x
        end
    end

    u:Normalize()
    return u, u:Cross(n)
end

local function SurfaceInterdite(tr)
    if tr.HitSky or tr.HitNoDraw then return true end
    if bit.band(tr.SurfaceFlags or 0, SURF_NODECALS or 8192) ~= 0 then return true end

    -- brosses outils (murs invisibles, clips...)
    return string.sub(string.upper(tr.HitTexture or ""), 1, 6) == "TOOLS/"
end

local COINS = { { -1, 1 }, { 1, 1 }, { 1, -1 }, { -1, -1 } }

-- Renvoie pos, n, u (point vise, normale, haut de l'image) ou nil, raison
function T.Placement(ply)
    local start = ply:GetShootPos()
    local ang = ply:EyeAngles()

    local tr = util.TraceLine({
        start = start,
        endpos = start + ang:Forward() * C.Distance,
        filter = ply,
        mask = MASK_SOLID
    })

    if not tr.Hit then
        return nil, "Approche-toi d'un mur ou du sol."
    end

    if not tr.HitWorld then
        return nil, "Tu ne peux taguer que sur la map (pas sur un objet)."
    end

    if SurfaceInterdite(tr) then
        return nil, "Impossible de taguer ici."
    end

    local n = tr.HitNormal
    local u, r = T.Repere(n, Angle(ang.p, ang.y, 0):Up())

    -- les 4 coins doivent etre sur la meme surface : pas de tag a moitie dans
    -- le vide au bord d'un mur, ni a moitie dans un mur au pied d'un autre
    local h = C.Taille * 0.45

    for _, k in ipairs(COINS) do
        local c = tr.HitPos + r * (k[1] * h) + u * (k[2] * h)

        local tc = util.TraceLine({
            start = c + n * 3,
            endpos = c - n * 4,
            mask = MASK_SOLID_BRUSHONLY
        })

        if tc.StartSolid or not tc.Hit or tc.HitNormal:Dot(n) < 0.8 or SurfaceInterdite(tc) then
            return nil, "Pas assez de place ici."
        end
    end

    return tr.HitPos, n, u
end

--[[----------------------------------------------------------------------
    Reseau : un tag = { id, s (sticker), pos, n (normale), u (haut), t (taille),
    fin (CurTime de disparition, nil = jamais) }. La fin part en secondes
    restantes (horloges client / serveur pas forcement identiques).
------------------------------------------------------------------------]]
local function EcrireVec(v)
    net.WriteFloat(v.x)
    net.WriteFloat(v.y)
    net.WriteFloat(v.z)
end

local function LireVec()
    return Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat())
end

function T.EcrireTag(tag)
    net.WriteUInt(tag.id, 16)
    net.WriteString(tag.s)
    EcrireVec(tag.pos)
    EcrireVec(tag.n)
    EcrireVec(tag.u)
    net.WriteUInt(tag.t, 8)
    -- 0 = sans fin
    net.WriteUInt(tag.fin and math.Clamp(math.ceil(tag.fin - CurTime()), 1, 65535) or 0, 16)
end

function T.LireTag()
    local tag = {
        id = net.ReadUInt(16),
        s = net.ReadString(),
        pos = LireVec(),
        n = LireVec(),
        u = LireVec(),
        t = net.ReadUInt(8)
    }

    local restant = net.ReadUInt(16)
    tag.fin = restant > 0 and (CurTime() + restant) or nil

    return tag
end
]=])

