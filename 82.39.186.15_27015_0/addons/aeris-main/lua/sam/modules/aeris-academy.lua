-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-academy.lua
if SAM_LOADED then return end

local command = sam.command
local PLACE_DISTANCE = 400
local REMOVE_DISTANCE = 300
local WALL_LIMIT = 0.2
local FLOOR_SEARCH = 200

command.set_category("Aeris")

local function findWall(ply)
	local tCfg = Aeris.Academy.Config
	local vEye = ply:EyePos()
	local tWall = util.TraceLine({
		start = vEye,
		endpos = vEye + ply:EyeAngles():Forward() * PLACE_DISTANCE,
		filter = player.GetAll(),
	})
	if not tWall.Hit or tWall.StartSolid or math.abs(tWall.HitNormal.z) > WALL_LIMIT then return end
	if IsValid(tWall.Entity) and tWall.Entity:GetClass() == tCfg.BoardClass then return end

	local vNormal = Vector(tWall.HitNormal.x, tWall.HitNormal.y, 0):GetNormalized()
	local vFront = tWall.HitPos + vNormal * 20
	local tFloor = util.TraceLine({start = vFront, endpos = vFront - Vector(0, 0, FLOOR_SEARCH), filter = player.GetAll()})
	local fHeight = tFloor.Hit and tFloor.HitPos.z + tCfg.FloorHeight or tWall.HitPos.z
	local vPos = Vector(tWall.HitPos.x, tWall.HitPos.y, fHeight)

	return vPos, vNormal:Angle()
end

command.new("addtableau")
	:SetPermission("addtableau", "superadmin")

	:Help("Accroche un tableau de classe au mur que vous regardez (sauvegardé).")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		local vPos, aAng = findWall(ply)
		if not vPos then return ply:sam_send_message("Regardez un mur libre à moins de 7 mètres.") end

		Aeris.Academy:PlaceBoard(vPos, aAng)
		ply:sam_send_message("Tableau accroché et sauvegardé.")
	end)
:End()

command.new("removetableau")
	:SetPermission("removetableau", "superadmin")

	:Help("Supprime le tableau de classe le plus proche, avec son contenu et son historique.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		local tBoard = Aeris.Academy:GetNearestBoard(ply:GetPos(), REMOVE_DISTANCE)
		if not tBoard then return ply:sam_send_message("Aucun tableau à proximité.") end

		Aeris.Academy:RemoveBoard(tBoard)
		ply:sam_send_message("Tableau supprimé.")
	end)
:End()

command.new("professeur")
	:SetPermission("professeur", "admin")

	:AddArg("player", {single_target = true})

	:Help("Nomme un professeur de l'académie, ou lui retire ce rôle.")

	:OnExecute(function(ply, targets)
		local pTarget = targets[1]
		local bTeacher = not Aeris.Academy:IsTeacher(pTarget)
		local sBy = IsValid(ply) and Aeris.Academy:GetName(ply) or "Console"
		local bDone = Aeris.Academy:SetTeacher(pTarget, bTeacher, sBy)
		local sMessage = not bDone and "Ce joueur n'a pas encore de personnage."
			or Aeris.Academy:GetName(pTarget) .. (bTeacher and " est maintenant professeur." or " n'est plus professeur.")
		if IsValid(ply) then ply:sam_send_message(sMessage) else print("[Aeris:Academy] " .. sMessage) end
	end)
:End()

