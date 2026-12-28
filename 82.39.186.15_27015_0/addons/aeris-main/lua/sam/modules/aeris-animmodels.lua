-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-animmodels.lua
if SAM_LOADED then return end

local command = sam.command

command.set_category("Aeris")

command.new("modele")
	:SetPermission("modele", "animateur")

	:AddArg("text", {
		hint = "nom du modèle",
		optional = true
	})
	:GetRestArgs()

	:Help("Change le modèle de votre dresseur d'animation. Sans nom : liste des modèles.")

	:OnExecute(function(ply, sName)
		if not IsValid(ply) then return end

		local _, sMessage = Aeris.CharacterCreator:SetAnimModel(ply, sName)
		if sMessage then
			ply:sam_send_message(sMessage)
		end
	end)
:End()

