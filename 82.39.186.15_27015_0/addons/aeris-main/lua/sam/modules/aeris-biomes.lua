-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-biomes.lua
if SAM_LOADED then return end

local command = sam.command

command.set_category("Aeris")

command.new("eruption")
	:SetPermission("eruption", "superadmin")

	:AddArg("number", {
		hint = "cratère (0 = le plus proche)",
		optional = true,
		default = 0,
		min = 0,
		round = true
	})

	:Help("Déclenche une éruption sur un cratère du volcan (1 = le sommet).")

	:OnExecute(function(ply, iCrater)
		if iCrater == 0 and IsValid(ply) then iCrater = Aeris.Biomes.GetNearestCrater(ply:GetPos()) end

		local sResult = "Impossible : cratère inconnu ou éruption déjà en cours."
		if Aeris.Biomes.Erupt(iCrater) then sResult = "Éruption lancée sur le cratère " .. iCrater .. "." end
		if IsValid(ply) then return ply:sam_send_message(sResult) end

		print("[Aeris:Biomes] " .. sResult)
	end)
:End()

