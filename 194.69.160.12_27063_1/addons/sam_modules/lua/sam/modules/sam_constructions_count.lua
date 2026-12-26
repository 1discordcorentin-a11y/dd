-- oink.industries
-- lua source: addons/sam_modules/lua/sam/modules/sam_constructions_count.lua
-- ===========================================================================
-- LBDH : commande staff pour voir le nombre de constructions posees par un joueur.
--   Commande : !constructions <joueur>
--   Compte les entites appartenant (CPPI) au joueur : props physiques/dynamiques,
--   outils gmod_ (wire, sieges, portes...), dupes AdvDupe collees, etc.
--   Permission "constructions" (defaut : admin). Pour l'ouvrir a tout le staff,
--   accorde la permission "constructions" aux grades voulus dans !sam, exactement
--   comme les permissions "ban"/"kick".
-- ===========================================================================
timer.Simple(10, function()
	if not sam or not sam.command then return end

	-- Classes comptees comme "construction" (le reste = entites possedees diverses).
	local function IsBuildEntity(class)
		if class == "prop_physics" or class == "prop_physics_multiplayer" or class == "prop_dynamic" then
			return true
		end
		if string.StartWith(class, "gmod_") then return true end
		return false
	end

	local function CountConstructions(target)
		local props, total = 0, 0
		local all = ents.GetAll()
		for i = 1, #all do
			local e = all[i]
			if IsValid(e) and e.CPPIGetOwner then
				if e:CPPIGetOwner() == target then
					total = total + 1
					if IsBuildEntity(e:GetClass()) then
						props = props + 1
					end
				end
			end
		end
		return props, total
	end

	sam.command.new("constructions")
		:SetPermission("constructions", "admin")
		:AddArg("player", {single_target = true})
		:Help("Affiche le nombre de constructions posees par un joueur.")
		:OnExecute(function(ply, targets)
			local target = targets[1]
			if not IsValid(target) then return end

			local props, total = CountConstructions(target)
			sam.player.send_message(ply, target:Name() .. " a pose " .. props ..
				" constructions (" .. total .. " entites possedees au total).")
		end)
	:End()
end)

