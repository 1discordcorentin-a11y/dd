-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-tips.lua
if SAM_LOADED then return end

local command = sam.command

local function isAllowed(ply)
	if sam.isconsole(ply) or Aeris.Tips:IsManager(ply) then return true end

	ply:sam_send_message("Réservé aux superadmins et aux animateurs.")

	return false
end

command.set_category("Aeris")

command.new("astuce")
	:SetPermission("astuce", "animateur")

	:AddArg("text", {
		hint = "message",
		check = function(sText)
			return sText:match("%S") ~= nil
		end,
	})
	:GetRestArgs()

	:Help("Affiche tout de suite un message à l'écran de tous les joueurs.")

	:OnExecute(function(ply, sText)
		if not isAllowed(ply) then return end

		Aeris.Tips:Announce("Message du staff", sText, "")
	end)
:End()

command.new("astuces")
	:SetPermission("astuces", "animateur")

	:Help("Ouvre le menu pour créer, modifier et supprimer les astuces.")

	:OnExecute(function(ply)
		if not IsValid(ply) or not isAllowed(ply) then return end

		Aeris.Tips:OpenMenu(ply)
	end)
:End()

