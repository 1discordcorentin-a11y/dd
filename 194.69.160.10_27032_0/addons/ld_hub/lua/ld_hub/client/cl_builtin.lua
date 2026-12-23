-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/client/cl_builtin.lua
-- LD Hub · register builtin routes
if not CLIENT then return end

LD_Hub = LD_Hub or {}

-- Drop removed routes (persist across lua refresh / hot reload)
LD_Hub.Unregister("settings")
LD_Hub.Unregister("dept_security")
LD_Hub.Unregister("dept_science")
LD_Hub.Unregister("dept_admin")
LD_Hub.Unregister("dept_civil")
LD_Hub.Unregister("dept_scp")
LD_Hub.Unregister("intranet")
LD_Hub.Unregister("staff_intranet")

local function bridgePanel(parent, opts)
	if not LDUI then return parent end
	local S = LDUI.S
	local C = LDUI.C
	-- Transparent host — glass of Frame stays visible (no inset slab)
	local root = vgui.Create("DPanel", parent)
	root:Dock(FILL)
	root.Paint = function() end

	local card = LDUI.Card(root, opts.dept)
	card:Dock(TOP)
	card:SetTall(S(200))
	card:DockMargin(0, 0, S(4), 0)
	card:DockPadding(S(18), S(16), S(16), S(14))

	local over = vgui.Create("DLabel", card)
	over:Dock(TOP)
	over:SetFont("LD.Overline")
	over:SetTextColor(C.muted)
	over:SetText(LDUI.Upper(opts.overline or "MODULE"))
	over:SetTall(S(14))

	local title = vgui.Create("DLabel", card)
	title:Dock(TOP)
	title:SetFont("LD.Headline")
	title:SetTextColor(C.text)
	title:SetText(opts.title or "Module")
	title:SetTall(S(28))
	title:DockMargin(0, S(6), 0, S(8))

	local body = vgui.Create("DLabel", card)
	body:Dock(TOP)
	body:SetFont("LD.Body")
	body:SetTextColor(C.muted)
	body:SetText(opts.body or "")
	body:SetTall(S(48))
	body:SetWrap(true)

	if opts.action then
		local btn = LDUI.Button(card, opts.actionLabel or "Ouvrir", "primary", opts.action)
		btn:Dock(TOP)
		btn:SetTall(S(36))
		btn:DockMargin(0, S(12), S(220), 0)
	end
	return root
end

-- SITE
LD_Hub.Register({
	id = "home",
	label = "Accueil",
	hint = "Terminal",
	icon = "home",
	section = "SITE",
	order = 10,
	build = function(parent)
		return LD_Hub.BuildHome(parent)
	end,
})

LD_Hub.Register({
	id = "rules",
	label = "Règles",
	hint = "Consignes",
	icon = "file",
	section = "SITE",
	order = 12,
	build = function(parent)
		return LD_Hub.BuildRules(parent)
	end,
})

LD_Hub.Register({
	id = "news",
	label = "Patch notes",
	hint = "Mises à jour",
	icon = "alert",
	section = "SITE",
	order = 14,
	build = function(parent)
		return LD_Hub.BuildNews(parent)
	end,
})

LD_Hub.Register({
	id = "tips",
	label = "Astuces",
	hint = "Aide",
	icon = "info",
	section = "SITE",
	order = 16,
	build = function(parent)
		return LD_Hub.BuildTips(parent)
	end,
})

-- CARRIÈRE
LD_Hub.Register({
	id = "career",
	label = "Carrière",
	hint = "Progression",
	icon = "user",
	section = "CARRIÈRE",
	order = 20,
	build = function(parent)
		if SCPC and SCPC.BuildPanel then
			return SCPC.BuildPanel(parent, false)
		end
		return bridgePanel(parent, {
			overline = "CLEARANCE // CAREER",
			title = "Arbre de carrière",
			body = "Module carrière en cours de chargement, ou ouverture autonome.",
			actionLabel = "Ouvrir (F7)",
			action = function()
				if SCPC and SCPC.OpenMenu then
					LD_Hub.Close()
					timer.Simple(0.05, function() SCPC.OpenMenu(false) end)
				end
			end,
		})
	end,
})

LD_Hub.Register({
	id = "jobs",
	label = "Métiers",
	hint = "Rôles",
	icon = "list",
	section = "CARRIÈRE",
	order = 21,
	build = function(parent)
		return LD_Hub.BuildJobs(parent)
	end,
})

LD_Hub.Register({
	id = "entities",
	label = "Entités",
	hint = "Achats du métier",
	icon = "grid",
	section = "CARRIÈRE",
	order = 22,
	build = function(parent)
		return LD_Hub.BuildEntities(parent)
	end,
})

-- SERVICES
LD_Hub.Register({
	id = "suggestions",
	label = "Suggestions",
	hint = "Retours",
	icon = "chat",
	section = "SERVICES",
	order = 50,
	build = function(parent)
		if Suggestions and Suggestions.Client and Suggestions.Client.BuildPanel then
			local pnl = Suggestions.Client.BuildPanel(parent)
			if Suggestions.Client.SetActiveMenu then
				Suggestions.Client.SetActiveMenu(pnl)
			end
			return pnl
		end
		return bridgePanel(parent, {
			overline = "SITE // SUGGESTIONS",
			title = "Suggestions",
			body = "Ouvrir le module suggestions.",
			actionLabel = "Ouvrir",
			action = function()
				if Suggestions and Suggestions.Client and Suggestions.Client.OpenPanel then
					LD_Hub.Close()
					timer.Simple(0.05, function() Suggestions.Client:OpenPanel() end)
				elseif Suggestions and Suggestions.Client and Suggestions.Client.OpenMenu then
					LD_Hub.Close()
					timer.Simple(0.05, function() Suggestions.Client.OpenMenu() end)
				end
			end,
		})
	end,
})

LD_Hub.Register({
	id = "warns",
	label = "Avertissements",
	hint = "Discipline",
	icon = "warn",
	section = "SERVICES",
	order = 51,
	build = function(parent)
		return LD_Hub.BuildWarns(parent)
	end,
})

LD_Hub.Register({
	id = "homecoming",
	label = "Homecoming",
	hint = "Archives",
	icon = "file",
	section = "SERVICES",
	order = 52,
	build = function(parent)
		return bridgePanel(parent, {
			overline = "SITE // HOMECOMING",
			title = "Archives personnelles",
			body = "Relancer le protocole Homecoming : reconstruction du dossier legacy (relecture si deja integre).",
			actionLabel = "Lancer Homecoming",
			action = function()
				LD_Hub.Close()
				timer.Simple(0.05, function()
					if LD_Homecoming and LD_Homecoming.RequestOpen then
						LD_Homecoming.RequestOpen("hub")
					else
						RunConsoleCommand("ld_homecoming")
					end
				end)
			end,
		})
	end,
})

LD_Hub.Register({
	id = "fps_booster",
	label = "Optimisation des FPS",
	hint = "Performances",
	icon = "setting",
	section = "SERVICES",
	order = 53,
	canSee = function()
		return _G.LDFPSBooster and _G.LDFPSBooster.BuildPanel ~= nil
	end,
	build = function(parent)
		return _G.LDFPSBooster.BuildPanel(parent)
	end,
})

-- Resolve a menu only after SReport has loaded and verified the player's permission.
local function getSReportCommand(ply, permission, menu, command)
	local report = _G.sReport
	if report and report.config and report.config.permissions
		and isfunction(report.HasPermission) and isfunction(report[menu])
		and report.HasPermission(ply, permission) then
		return command
	end
end

local function openSReportShortcut(parent, resolveCommand)
	local panel = vgui.Create("DPanel", parent)
	panel:Dock(FILL)
	panel.Paint = function() end
	timer.Simple(0, function()
		if not IsValid(panel) or not resolveCommand(LocalPlayer()) then return end
		LD_Hub.Close()
		timer.Simple(0.05, function()
			local command = resolveCommand(LocalPlayer())
			if command then RunConsoleCommand(command) end
		end)
	end)
	return panel
end

local function getPlayerReportCommand(ply)
	return getSReportCommand(ply, "sReport_CreateReport", "openReportMenu", "sreport_menu")
end

LD_Hub.Register({
	id = "sreport_player",
	label = "Faire un signalement",
	icon = "alert",
	section = "SERVICES",
	order = 54,
	canSee = getPlayerReportCommand,
	build = function(parent) return openSReportShortcut(parent, getPlayerReportCommand) end,
})

-- STAFF shortcuts (external UIs — open immediately)

LD_Hub.Register({
	id = "staff_sam",
	label = "SAM",
	hint = "Modération",
	icon = "lock",
	section = "STAFF",
	order = 60,
	canSee = LD_Hub.IsStaff,
	build = function(parent)
		-- Open SAM immediately on sidebar click (no intermediate panel)
		timer.Simple(0, function()
			LD_Hub.Close()
			timer.Simple(0.05, function()
				if sam and sam.menu and sam.menu.open_menu then
					sam.menu.open_menu()
				else
					RunConsoleCommand("sam", "menu")
				end
			end)
		end)
		local dummy = vgui.Create("DPanel", parent)
		dummy:Dock(FILL)
		dummy.Paint = function() end
		return dummy
	end,
})

LD_Hub.Register({
	id = "staff_gas",
	label = "GAS",
	hint = "Logs",
	icon = "grid",
	section = "STAFF",
	order = 61,
	canSee = LD_Hub.IsStaff,
	build = function(parent)
		timer.Simple(0, function()
			LD_Hub.Close()
			timer.Simple(0.05, function()
				LocalPlayer():ConCommand("say !gas")
			end)
		end)
		local dummy = vgui.Create("DPanel", parent)
		dummy:Dock(FILL)
		dummy.Paint = function() end
		return dummy
	end,
})

local function getStaffReportCommand(ply)
	return getSReportCommand(ply, "sReport_AdminMenu", "openAdminMenu", "sreport_admin")
		or getSReportCommand(ply, "sReport_ActiveMenu", "openActiveMenu", "sreport_activemenu")
end

LD_Hub.Register({
	id = "staff_sreport",
	label = "Gérer les signalements",
	icon = "file",
	section = "STAFF",
	order = 62,
	canSee = function(ply)
		return getStaffReportCommand(ply)
			or (_G.sReport and isfunction(_G.sReport.HasPermission) and LD_Hub.IsStaff(ply))
	end,
	build = function(parent)
		if getStaffReportCommand(LocalPlayer()) then
			return openSReportShortcut(parent, getStaffReportCommand)
		end
		return bridgePanel(parent, {
			overline = "STAFF // SREPORT",
			title = "Accès aux signalements",
			body = "Votre rang SAM doit disposer du droit sReport_ActiveMenu ou sReport_AdminMenu pour ouvrir ce menu.",
		})
	end,
})

-- Drop legacy staff_warn bridge (full UI lives in SERVICES // Avertissements)
LD_Hub.Unregister("staff_warn")

