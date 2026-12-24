-- oink.industries
-- lua source: addons/scp_career/lua/sam/modules/sh_scpc_career.lua
-- SCP Career — commandes SAM (permission SCPC_Admin, superadmin par defaut)
local sam = _G.sam
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command
local DEPT_ARG = SERVER and "text" or "scpc_department"

if CLIENT then
	command.new_argument(DEPT_ARG)
		:Menu(function(set_result, _, buttons, argument)
			local combo = buttons:Add("SAM.ComboBox")
			combo:SetTall(25)

			local selected
			function combo:OnSelect(_, label, id)
				selected = id
				set_result(id)
			end

			-- Actualise les choix depuis l'arbre synchronisé et conserve l'ID sélectionné s'il existe encore.
			local function RefreshDepartments(panel)
				panel:Clear()
				local selectedIndex
				local function AddDepartment(id, name)
					local index = panel:AddChoice(name .. " (" .. id .. ")", id)
					if id == selected then selectedIndex = index end
				end

				local tree = SCPC and SCPC.Tree
				for _, dept in ipairs(tree and tree.depts or {}) do
					-- SAM assemble une commande console avec des arguments entre guillemets.
					if not dept.id:find('[%c";\\]') and (not argument.points or (dept.id ~= "all" and dept.id ~= "free")) then
						AddDepartment(dept.id, dept.name)
					end
				end
				if argument.points then
					AddDepartment("all", "Tous les départements")
					AddDepartment("free", "Points libres")
				end

				if selectedIndex then
					panel:ChooseOptionID(selectedIndex)
				else
					panel:SetValue(panel:GetOptionText(1) and "Choisir un département" or "Aucun département disponible")
					selected = nil
					set_result(nil)
				end
			end

			hook.Add("SCPC_TreeUpdated", combo, RefreshDepartments)
			RefreshDepartments(combo)
			return combo
		end)
	:End()
end

local addLevel = command.get_command("scpc_addlevel")
if command.get_command("scpc_addtime_id") and command.get_command("scpc_bypass")
	and addLevel and addLevel.args[2] and addLevel.args[2].name == DEPT_ARG then
	return
end

-- Remplace l'ancienne signature steamid → player / anciennes commandes
do
	for _, name in ipairs({
		"scpc", "scpc_edit",
		"scpcaddlevel", "scpc_addlevel",
		"scpcsetlevel", "scpc_setlevel",
		"scpcgivepoints", "scpc_givepoints",
		"scpcreset", "scpc_reset",
		"scpcaddlevelid", "scpc_addlevel_id",
		"scpcsetlevelid", "scpc_setlevel_id",
		"scpc_givepoints_id", "scpc_reset_id", "scpc_addtime_id",
		"scpc_addtime", "scpcaddtime",
		"scpc_resetdept", "scpcresetdept",
		"scpc_resetall", "scpcresetall",
		"scpc_loaddefault", "scpcloaddefault",
		"scpc_bypass", "scpcbypass",
	}) do
		if command.get_command(name) then
			command.remove_command(name)
		end
	end
end

command.set_category("SCP")

local function NotifyAdmin(ply, msg)
	if IsValid(ply) then
		if SCPC and SCPC.Notify then
			SCPC.Notify(ply, 0, msg)
		else
			ply:ChatPrint("[SCPC] " .. msg)
		end
	else
		print("[SCPC] " .. msg)
	end
end

local function TargetPly(targets)
	local t = targets and targets[1]
	return IsValid(t) and t or nil
end

-- Exécute une commande carrière avec les arguments console déjà validés par SAM.
local function RunCareerCommand(ply, name, args)
	local fn = concommand.GetTable()[name]
	if not fn then return NotifyAdmin(ply, "Commande " .. name .. " indisponible.") end
	fn(ply, name, args)
end

-- Transmet le SteamID validé par SAM si l'administrateur est encore autorisé.
local function WithSteamID(ply, promise, execute)
	promise:done(function(data)
		if not sam.isconsole(ply) and (not IsValid(ply) or not ply:HasPermission("SCPC_Admin")) then return end
		execute(data[1])
	end)
end

command.new("scpc_edit")
	:Aliases("scpc", "scpc_menu")
	:SetPermission("SCPC_Admin", "superadmin")
	:Help("Ouvre l'editeur d'arbre de carriere SCP")
	:DisableNotify()
	:OnExecute(function(ply)
		if not IsValid(ply) then return end
		if SCPC and SCPC.OpenMenu then
			SCPC.OpenMenu(ply, true)
		end
	end)
:End()

command.new("scpc_addlevel")
	:Aliases("scpcaddlevel")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg("player", { single_target = true })
	:AddArg(DEPT_ARG, { hint = "departement (id)" })
	:AddArg("number", { hint = "niveaux (+/-)", round = true, min = -99, max = 99 })
	:Help("Ajoute des niveaux dans un département pour un joueur.")
	:OnExecute(function(ply, targets, dept, amount)
		local target = TargetPly(targets)
		if not target then return NotifyAdmin(ply, "Joueur introuvable.") end
		if not (SCPC and SCPC.AddDeptLevels) then
			return NotifyAdmin(ply, "SCPC indisponible.")
		end
		local ok, msg = SCPC.AddDeptLevels(target, dept, amount)
		NotifyAdmin(ply, ok and msg or ("Echec : " .. tostring(msg)))
	end)
:End()

command.new("scpc_setlevel")
	:Aliases("scpcsetlevel")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg("player", { single_target = true })
	:AddArg(DEPT_ARG, { hint = "departement (id)" })
	:AddArg("number", { hint = "niveau", round = true, min = 1, max = 100 })
	:Help("Définit le niveau d’un joueur dans un département.")
	:OnExecute(function(ply, targets, dept, level)
		local target = TargetPly(targets)
		if not target then return NotifyAdmin(ply, "Joueur introuvable.") end
		if not (SCPC and SCPC.SetDeptLevel) then
			return NotifyAdmin(ply, "SCPC indisponible.")
		end
		local ok, msg = SCPC.SetDeptLevel(target, dept, level, false)
		NotifyAdmin(ply, ok and msg or ("Echec : " .. tostring(msg)))
	end)
:End()

command.new("scpc_givepoints")
	:Aliases("scpcgivepoints", "scpc_givepointsid")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg("player", { single_target = true })
	:AddArg(DEPT_ARG, { hint = "dept|all|free", points = true })
	:AddArg("number", { hint = "points (+/-)", round = true })
	:Help("Ajoute des points à un joueur dans un département, dans tous les départements ou en points libres.")
	:OnExecute(function(ply, targets, dept, amount)
		local target = TargetPly(targets)
		if not target then return NotifyAdmin(ply, "Joueur introuvable.") end
		RunCareerCommand(ply, "scpc_givepointsid", { target:SteamID64(), dept, tostring(amount) })
	end)
:End()

command.new("scpc_reset")
	:Aliases("scpcreset", "scpc_resetid")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg("player", { single_target = true })
	:Help("Carriere : reinitialise toute la progression d'un joueur")
	:OnExecute(function(ply, targets)
		local target = TargetPly(targets)
		if not target then return NotifyAdmin(ply, "Joueur introuvable.") end
		RunCareerCommand(ply, "scpc_resetid", { target:SteamID64() })
	end)
:End()

-- Variantes SteamID (hors-ligne)
command.new("scpc_addlevel_id")
	:Aliases("scpcaddlevelid")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg("steamid")
	:AddArg(DEPT_ARG, { hint = "departement (id)" })
	:AddArg("number", { hint = "niveaux (+/-)", round = true, min = -99, max = 99 })
	:Help("Ajoute des niveaux dans un département via SteamID, même si le joueur est hors ligne.")
	:OnExecute(function(ply, promise, dept, amount)
		WithSteamID(ply, promise, function(steamid)
			if not (SCPC and SCPC.AddDeptLevels) then
				return NotifyAdmin(ply, "SCPC indisponible.")
			end
			local ok, msg = SCPC.AddDeptLevels(steamid, dept, amount)
			NotifyAdmin(ply, ok and msg or ("Echec : " .. tostring(msg)))
		end)
	end)
:End()

command.new("scpc_setlevel_id")
	:Aliases("scpcsetlevelid")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg("steamid")
	:AddArg(DEPT_ARG, { hint = "departement (id)" })
	:AddArg("number", { hint = "niveau", round = true, min = 1, max = 100 })
	:Help("Définit le niveau dans un département via SteamID, même si le joueur est hors ligne.")
	:OnExecute(function(ply, promise, dept, level)
		WithSteamID(ply, promise, function(steamid)
			if not (SCPC and SCPC.SetDeptLevel) then
				return NotifyAdmin(ply, "SCPC indisponible.")
			end
			local ok, msg = SCPC.SetDeptLevel(steamid, dept, level, false)
			NotifyAdmin(ply, ok and msg or ("Echec : " .. tostring(msg)))
		end)
	end)
:End()

command.new("scpc_givepoints_id")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg("steamid")
	:AddArg(DEPT_ARG, { hint = "dept|all|free", points = true })
	:AddArg("number", { hint = "points (+/-)", round = true })
	:Help("Ajoute des points via SteamID, même si le joueur est hors ligne.")
	:OnExecute(function(ply, promise, dept, amount)
		WithSteamID(ply, promise, function(steamid)
			RunCareerCommand(ply, "scpc_givepointsid", { steamid, dept, tostring(amount) })
		end)
	end)
:End()

command.new("scpc_reset_id")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg("steamid")
	:Help("Réinitialise toute la progression via SteamID, même si le joueur est hors ligne.")
	:OnExecute(function(ply, promise)
		WithSteamID(ply, promise, function(steamid)
			RunCareerCommand(ply, "scpc_resetid", { steamid })
		end)
	end)
:End()

command.new("scpc_addtime")
	:Aliases("scpcaddtime")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg("player", { single_target = true })
	:AddArg("number", { hint = "minutes (+)", round = true, min = 1, max = 100000 })
	:Help("Carriere : ajoute du temps de jeu (minutes) a un joueur")
	:OnExecute(function(ply, targets, minutes)
		local target = TargetPly(targets)
		if not target then return NotifyAdmin(ply, "Joueur introuvable.") end
		-- concommand: args[1]=minutes, args[2]=joueur
		RunCareerCommand(ply, "scpc_addtime", { tostring(minutes), target:SteamID64() })
	end)
:End()

command.new("scpc_addtime_id")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg("steamid")
	:AddArg("number", { hint = "minutes (+)", round = true, min = 1, max = 100000 })
	:Help("Ajoute du temps de jeu via SteamID. Hors ligne, seul le temps global augmente.")
	:OnExecute(function(ply, promise, minutes)
		WithSteamID(ply, promise, function(steamid)
			RunCareerCommand(ply, "scpc_addtimeid", { steamid, tostring(minutes) })
		end)
	end)
:End()

command.new("scpc_resetdept")
	:Aliases("scpcresetdept")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg(DEPT_ARG, { hint = "departement (id)" })
	:Help("Réinitialise les déverrouillages d’un département et rembourse les points.")
	:OnExecute(function(ply, dept)
		local fn = concommand.GetTable()["scpc_resetdept"]
		if not fn then
			return NotifyAdmin(ply, "Commande scpc_resetdept indisponible.")
		end
		fn(ply, "scpc_resetdept", { tostring(dept) })
	end)
:End()

command.new("scpc_resetall")
	:Aliases("scpcresetall")
	:SetPermission("SCPC_Admin", "superadmin")
	:Help("Carriere : retire tous les unlocks et rembourse les points")
	:OnExecute(function(ply)
		local fn = concommand.GetTable()["scpc_resetall"]
		if not fn then
			return NotifyAdmin(ply, "Commande scpc_resetall indisponible.")
		end
		fn(ply, "scpc_resetall", {})
	end)
:End()

command.new("scpc_loaddefault")
	:Aliases("scpcloaddefault")
	:SetPermission("SCPC_Admin", "superadmin")
	:Help("Carriere : recharge l'arbre par defaut (ecrase l'arbre en jeu)")
	:OnExecute(function(ply)
		local fn = concommand.GetTable()["scpc_loaddefault"]
		if not fn then
			return NotifyAdmin(ply, "Commande scpc_loaddefault indisponible.")
		end
		fn(ply, "scpc_loaddefault", {})
	end)
:End()

command.new("scpc_bypass")
	:Aliases("scpcbypass")
	:SetPermission("SCPC_Admin", "superadmin")
	:AddArg("number", { hint = "0|1", round = true, min = 0, max = 1 })
	:Help("Carriere : bascule scpc_bypass_unlocks (beta : ignore les deverrouillages)")
	:OnExecute(function(ply, val)
		if not SERVER then return end
		RunConsoleCommand("scpc_bypass_unlocks", tostring(val))
		NotifyAdmin(ply, "scpc_bypass_unlocks = " .. tostring(val))
		if IsValid(ply) then
			ply:sam_send_message("{A} a mis scpc_bypass_unlocks a {V}.", {
				A = ply, V = tostring(val),
			})
		end
	end)
:End()

if SERVER then
	local function lock_scpc_perm()
		if not (sam.ranks and sam.ranks.ranks_loaded and sam.ranks.ranks_loaded()) then return end
		local ranks = sam.ranks.get_ranks()
		if not ranks then return end

		for name, _ in pairs(ranks) do
			if name == "superadmin" then
				if not sam.ranks.has_permission(name, "SCPC_Admin") then
					sam.ranks.give_permission(name, "SCPC_Admin")
				end
			elseif sam.ranks.has_permission(name, "SCPC_Admin") then
				sam.ranks.take_permission(name, "SCPC_Admin")
			end
		end
	end

	hook.Add("SAM.LoadedRanks", "SCPC_SAM_SuperadminOnly", lock_scpc_perm)
	timer.Simple(0, lock_scpc_perm)
	timer.Simple(3, lock_scpc_perm)
end

