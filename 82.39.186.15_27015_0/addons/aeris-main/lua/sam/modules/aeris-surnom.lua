-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-surnom.lua
if SAM_LOADED then return end

local command = sam.command

command.set_category("Aeris")

command.new("clearsurnom")
	:SetPermission("clearsurnom", "admin")

	:AddArg("player", {single_target = true})
	:AddArg("number", {
		hint = "slot (0 = personnage actuel)",
		optional = true,
		default = 0,
		min = 0,
		max = 4,
		round = true
	})

	:Help("Efface le surnom d'un Pokémon (le joueur doit être en ligne).")

	:OnExecute(function(ply, tTargets, iSlot)
		local pTarget = tTargets[1]
		if iSlot == 0 then iSlot = pTarget.AerisActiveSlot or 0 end

		local sSurnom = Aeris.Surnom:Get(pTarget:SteamID(), iSlot)
		if sSurnom == "" then return ply:sam_send_message("Ce personnage n'a pas de surnom.") end

		Aeris.Surnom:Clear(pTarget, iSlot, function(bCleared)
			if not bCleared then return ply:sam_send_message("Le surnom n'a pas pu être effacé.") end

			DarkRP.notify(pTarget, 1, 5, "Le staff a retiré votre surnom.")
			sam.player.send_message(nil, "{A} a effacé le surnom {V} de {T}.", {A = ply, T = tTargets, V = sSurnom})
		end)
	end)
:End()

