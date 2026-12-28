-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-bosses.lua
if SAM_LOADED then return end

local command = sam.command
local NEAREST_DISTANCE = 1000

command.set_category("Aeris")

local function isDisabled(ply)
	if Aeris.Bosses:IsEnabled() then return false end

	ply:sam_send_message("Les boss sont désactivés. Activez-les avec !togglebosses.")

	return true
end

command.new("togglebosses")
	:SetPermission("togglebosses", "superadmin")

	:Help("Active ou désactive tout le système de boss (sauvegardé).")

	:OnExecute(function(ply)
		local bEnabled = not Aeris.Bosses:IsEnabled()
		Aeris.Bosses:SetEnabled(bEnabled)

		local sState = bEnabled and "activés (" .. #Aeris.Bosses.Portals .. " portails chargés)." or "désactivés."
		if IsValid(ply) then
			ply:sam_send_message("Boss " .. sState)
		else
			print("[Aeris:Bosses] Boss " .. sState)
		end
	end)
:End()

command.new("addboss")
	:SetPermission("addboss", "superadmin")

	:AddArg("text", {
		hint = "ronflex, hippodocus, tyranocif, leviator, mammochon ou dracaufeu",
	})

	:Help("Place un portail de boss à votre position.")

	:OnExecute(function(ply, sBoss)
		if not IsValid(ply) or isDisabled(ply) then return end

		sBoss = string.lower(sBoss)
		local tBoss = Aeris.Bosses.Config.Bosses[sBoss]
		if not tBoss then
			local sBosses = table.concat(table.GetKeys(Aeris.Bosses.Config.Bosses), ", ")

			return ply:sam_send_message("Boss possibles : " .. sBosses)
		end
		if Aeris.Bosses:GetReadyDungeon(sBoss) then
			return ply:sam_send_message(tBoss.name .. " a déjà l'entrée de son donjon sur cette map.")
		end

		Aeris.Bosses:AddPortal(ply:GetPos(), sBoss)
		local sMinimum = " (" .. tBoss.minPlayers .. " joueurs min)."
		ply:sam_send_message("Portail « " .. tBoss.name .. " » placé et sauvegardé" .. sMinimum)
	end)
:End()

command.new("removeboss")
	:SetPermission("removeboss", "superadmin")

	:Help("Supprime le portail de boss le plus proche de vous.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		local iPortal = Aeris.Bosses:GetNearestPortal(ply:GetPos(), NEAREST_DISTANCE)
		if not iPortal then return ply:sam_send_message("Aucun portail à proximité.") end

		if not Aeris.Bosses:RemovePortal(iPortal) then
			return ply:sam_send_message("Entrée de donjon : elle se règle dans la config des boss.")
		end

		ply:sam_send_message("Portail supprimé.")
	end)
:End()

command.new("listboss")
	:SetPermission("listboss", "superadmin")

	:Help("Liste les portails de boss de la map.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		ply:sam_send_message("Portails : " .. #Aeris.Bosses.Portals)
		for i, tPortal in ipairs(Aeris.Bosses.Portals) do
			local tBoss = Aeris.Bosses.Config.Bosses[tPortal.boss]
			ply:sam_send_message(string.format(
				"n°%d %s, %d joueurs min (%d %d %d)",
				i,
				tBoss.name,
				tBoss.minPlayers,
				tPortal.pos.x,
				tPortal.pos.y,
				tPortal.pos.z
			))
		end
	end)
:End()

command.new("startboss")
	:SetPermission("startboss", "superadmin")

	:Help("Lance le boss le plus proche sans minimum de joueurs (test).")

	:OnExecute(function(ply)
		if not IsValid(ply) or isDisabled(ply) then return end

		local iPortal = Aeris.Bosses:GetNearestPortal(ply:GetPos(), NEAREST_DISTANCE)
		if not iPortal then return ply:sam_send_message("Aucun portail à proximité.") end

		local tPortal = Aeris.Bosses.Portals[iPortal]
		tPortal.cooldownUntil = 0
		tPortal.hiddenUntil = nil
		tPortal.bForced = true
		ply:sam_send_message("Lancement forcé : entrez dans le cercle en Pokémon.")
	end)
:End()

command.new("stopboss")
	:SetPermission("stopboss", "superadmin")

	:Help("Arrête les combats de boss en cours et renvoie les joueurs.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end
		if table.IsEmpty(Aeris.Bosses.Sessions) then return ply:sam_send_message("Aucun combat en cours.") end

		for _, tSession in pairs(Aeris.Bosses.Sessions) do
			Aeris.Bosses:EndFight(tSession, false, "Combat arrêté par un administrateur.")
			tSession.tPortal.cooldownUntil = 0
		end
		ply:sam_send_message("Combat arrêté.")
	end)
:End()

command.new("setbossarena")
	:SetPermission("setbossarena", "superadmin")

	:Help("Place la salle de boss : les joueurs ici, le boss devant vous.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		local aLook = Angle(0, ply:EyeAngles().y, 0)
		local vPlayers = ply:GetPos()
		local vBoss = vPlayers + aLook:Forward() * Aeris.Bosses.Config.ArenaBossDistance

		Aeris.Bosses:SetArena(vPlayers, vBoss)
		ply:sam_send_message("Salle de boss placée et sauvegardée pour " .. game.GetMap() .. ".")
	end)
:End()

