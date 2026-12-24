-- oink.industries
-- lua source: addons/ld_sam_playerappearance/lua/sam/modules/sh_ld_playerappearance.lua
-- Commandes SAM LockDown pour modifier l'apparence des joueurs.
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

local function valid_material(value)
	if not isstring(value) or #value > 128 then return false end
	if value == "none" or value == "reset" then return true end
	return value ~= "" and value:match("^[%w_/%.-]+$") ~= nil
end

local function notify(message, data)
	if SERVER and sam.player and sam.player.send_message then
		sam.player.send_message(nil, message, data)
	end
end

command.set_category("LockDown")

if not command.get_command("setsize") then
	command.new("setsize")
		:Aliases("size")
		:SetPermission("setsize", "admin")
		:AddArg("player")
		:AddArg("number", { hint = "taille", min = 0.1, max = 3, default = 1 })
		:Help("Définit la taille d'un joueur (0.1 à 3)")
		:OnExecute(function(ply, targets, amount)
			for i = 1, #targets do
				local target = targets[i]
				target:SetModelScale(amount, 0)
				target:SetViewOffset(Vector(0, 0, 64 * amount))
				target:SetViewOffsetDucked(Vector(0, 0, 28 * amount))
			end

			notify("{A} a défini la taille de {T} sur {V}.", {
				A = ply, T = targets, V = amount,
			})
		end)
	:End()
end

if not command.get_command("setcolor") then
	command.new("setcolor")
		:Aliases("playercolor")
		:SetPermission("setcolor", "admin")
		:AddArg("player")
		:AddArg("number", { hint = "rouge", min = 0, max = 255, round = true })
		:AddArg("number", { hint = "vert", min = 0, max = 255, round = true })
		:AddArg("number", { hint = "bleu", min = 0, max = 255, round = true })
		:AddArg("number", { hint = "alpha", min = 0, max = 255, round = true, optional = true, default = 255 })
		:Help("Définit la couleur d'un joueur (R V B, alpha optionnel)")
		:OnExecute(function(ply, targets, red, green, blue, alpha)
			alpha = alpha or 255
			for i = 1, #targets do
				local target = targets[i]
				target:SetColor(Color(red, green, blue, alpha))
				target:SetRenderMode(alpha < 255 and RENDERMODE_TRANSCOLOR or RENDERMODE_NORMAL)
			end

			notify("{A} a défini la couleur de {T} sur {V}.", {
				A = ply, T = targets, V = red .. " " .. green .. " " .. blue .. " " .. alpha,
			})
		end)
	:End()
end

if not command.get_command("setmaterial") then
	command.new("setmaterial")
		:Aliases("playermaterial")
		:SetPermission("setmaterial", "admin")
		:AddArg("player")
		:AddArg("text", { hint = "matériau|none", check = valid_material })
		:Help("Définit le matériau d'un joueur ; 'none' le réinitialise")
		:OnExecute(function(ply, targets, material_name)
			if material_name == "none" or material_name == "reset" then
				material_name = ""
			end

			for i = 1, #targets do
				targets[i]:SetMaterial(material_name)
			end

			notify("{A} a défini le matériau de {T} sur {V}.", {
				A = ply, T = targets, V = material_name ~= "" and material_name or "aucun",
			})
		end)
	:End()
end

if SERVER then
	local permissions = { "setsize", "setcolor", "setmaterial" }

	-- Vérifie si le rang (string) est staff selon la hiérarchie et les droits SAM.
	local function is_staff(name)
		if name == "admin" or name == "superadmin" then return true end

		local ranks = _G.sam.ranks
		local rank = ranks.get_rank(name)
		local visited = {}
		while rank and rank.inherit do
			if visited[rank] then return false end
			visited[rank] = true
			if rank.inherit == "admin" then return true end
			rank = ranks.get_rank(rank.inherit)
		end

		return ranks.has_permission(name, "ban")
			or ranks.has_permission(name, "manage_players")
			or ranks.has_permission(name, "goto")
	end

	local function grant_staff_permissions()
		if not (sam.ranks and sam.ranks.ranks_loaded and sam.ranks.ranks_loaded()) then return end
		local ranks = sam.ranks.get_ranks()
		if not ranks then return end

		for name in pairs(ranks) do
			if is_staff(name) then
				for i = 1, #permissions do
					if not sam.ranks.has_permission(name, permissions[i]) then
						sam.ranks.give_permission(name, permissions[i])
					end
				end
			end
		end
	end

	hook.Add("SAM.LoadedRanks", "LD.PlayerAppearance.GrantPermissions", grant_staff_permissions)
	timer.Simple(0, grant_staff_permissions)
end

