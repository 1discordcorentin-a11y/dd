-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-police.lua
if SAM_LOADED then return end

local command = sam.command
local REMOVE_DISTANCE = 200
local TRACE_DOWN = Vector(0, 0, 200)
local FRONT_DISTANCE = 70
local FULL_TURN = 180

command.set_category("Aeris")

command.new("setpolice")
	:SetPermission("setpolice", "superadmin")

	:AddArg("player", {single_target = true})
	:AddArg("number", {
		hint = "0 civil, 1 recrue, 2 agent, 3 lieutenant, 4 commissaire",
		min = 0,
		max = 4,
		round = true,
	})

	:Help("Nomme un joueur dans la PokéPolice (0 pour le renvoyer).")

	:OnExecute(function(ply, tTargets, iGrade)
		local pTarget = tTargets[1]
		if pTarget:GetCharacterType() ~= "trainer" then
			return ply:sam_send_message("Ce joueur doit être sur son personnage dresseur.")
		end

		local sName = Aeris.Police.GetName(pTarget)
		local sAuthor = IsValid(ply) and ply:Nick() or "la console"
		local bChanged = Aeris.Police.SetGrade(pTarget:SteamID(), pTarget:GetCharacterSlot(), sName, iGrade, sAuthor)

		ply:sam_send_message(bChanged and sName .. " : " .. Aeris.Police.GetGradeName(iGrade) .. "."
			or "Aucun changement.")
	end)
:End()

command.new("addpoliceterminal")
	:SetPermission("addpoliceterminal", "superadmin")

	:Help("Place une borne PokéPolice devant vous, tournée vers vous.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		local aFacing = Angle(0, ply:EyeAngles().y, 0)
		local vStart = ply:GetPos() + Vector(0, 0, 40) + aFacing:Forward() * FRONT_DISTANCE
		local tTrace = util.TraceLine({start = vStart, endpos = vStart - TRACE_DOWN, filter = ply})

		Aeris.Police.AddTerminal(tTrace.HitPos, math.Round(math.NormalizeAngle(aFacing.y + FULL_TURN)))
		ply:sam_send_message("Borne placée et sauvegardée.")
	end)
:End()

command.new("removepoliceterminal")
	:SetPermission("removepoliceterminal", "superadmin")

	:Help("Supprime la borne PokéPolice la plus proche.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		local bRemoved = Aeris.Police.RemoveNearestPlace("terminals", ply:GetPos(), REMOVE_DISTANCE)
		ply:sam_send_message(bRemoved and "Borne supprimée." or "Aucune borne à proximité.")
	end)
:End()

command.new("addpolicecell")
	:SetPermission("addpolicecell", "superadmin")

	:Help("Place une cellule à votre position.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		local iCell = Aeris.Police.AddCell(ply:GetPos(), math.Round(ply:EyeAngles().y))
		ply:sam_send_message("Cellule n°" .. iCell .. " placée et sauvegardée.")
	end)
:End()

command.new("removepolicecell")
	:SetPermission("removepolicecell", "superadmin")

	:Help("Supprime la cellule la plus proche.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		local bRemoved = Aeris.Police.RemoveNearestPlace("cells", ply:GetPos(), REMOVE_DISTANCE)
		ply:sam_send_message(bRemoved and "Cellule supprimée." or "Aucune cellule à proximité.")
	end)
:End()

command.new("setpolicerelease")
	:SetPermission("setpolicerelease", "superadmin")

	:Help("Définit l'endroit où les prisonniers sont libérés.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		Aeris.Police.SetReleasePoint(ply:GetPos(), math.Round(ply:EyeAngles().y))
		ply:sam_send_message("Point de libération enregistré.")
	end)
:End()

