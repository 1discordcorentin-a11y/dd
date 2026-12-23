-- oink.industries
-- lua source: addons/ld_netui_demo/lua/ld_netui_demo/client/cl_menu.lua
-- LDNet kit demo · commande ldnet · .cursor/DESIGN_NET.md
LD_NetDemo = LD_NetDemo or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Pad = function(k) return LDNet.Pad(k) end

local FRAME
local STAGE -- panel FILL dans tablet._content

--------------------------------------------------------------------
-- Catalogue (rail)
--------------------------------------------------------------------

local CATALOG_NAV = {
	{ section = "VUE D'ENSEMBLE" },
	{ id = "nav", label = "Navigation", hint = "Patterns", default = true },
	{ id = "situation", label = "Situation", hint = "Dashboard" },
	{ section = "KIT" },
	{ id = "tokens", label = "Tokens", hint = "Couleurs" },
	{ id = "typo", label = "Typographie", hint = "Packs" },
	{ id = "controls", label = "Contrôles", hint = "Inputs" },
	{ id = "density", label = "Densité", hint = "Rythme" },
	{ id = "empty", label = "Empty state", hint = "Vide" },
	{ section = "SHELL" },
	{ id = "shell_rail", label = "Rail imbriqué", hint = "Nav" },
	{ id = "shell_tabs", label = "Onglets", hint = "Nav" },
	{ id = "shell_master", label = "Master–détail", hint = "Nav" },
	{ id = "shell_grid", label = "Grille apps", hint = "Nav" },
	{ section = "MODULES" },
	{ id = "personnel", label = "Personnel", hint = "Annuaire" },
	{ id = "documents", label = "Documents", hint = "Dossiers" },
	{ id = "alerts", label = "Alertes", hint = "Protocoles" },
	{ id = "briefing", label = "Briefing", hint = "Quart" },
	{ id = "comms", label = "Messagerie", hint = "Comms" },
	{ id = "tickets", label = "Demandes", hint = "Tickets" },
	{ id = "access", label = "Accès", hint = "Zones" },
	{ id = "identity", label = "Identité", hint = "Badge" },
	{ section = "SESSION" },
	{ id = "hub", label = "← Hub radial", hint = "Produit" },
}

local CATALOG_PAGES = {
	nav = function(h) LD_NetDemo.BuildNavCompare(h) end,
	situation = function(h) LD_NetDemo.BuildSituation(h) end,
	tokens = function(h) LD_NetDemo.BuildTokens(h) end,
	typo = function(h) LD_NetDemo.BuildTypography(h) end,
	controls = function(h) LD_NetDemo.BuildControls(h) end,
	density = function(h) LD_NetDemo.BuildDensity(h) end,
	empty = function(h) LD_NetDemo.BuildEmpty(h) end,
	shell_rail = function(h) LD_NetDemo.BuildShellRail(h) end,
	shell_tabs = function(h) LD_NetDemo.BuildShellTabs(h) end,
	shell_master = function(h) LD_NetDemo.BuildShellMaster(h) end,
	shell_grid = function(h) LD_NetDemo.BuildShellGrid(h) end,
	personnel = function(h) LD_NetDemo.BuildPersonnel(h) end,
	documents = function(h) LD_NetDemo.BuildDocuments(h) end,
	alerts = function(h) LD_NetDemo.BuildAlerts(h) end,
	briefing = function(h) LD_NetDemo.BuildBriefing(h) end,
	comms = function(h) LD_NetDemo.BuildComms(h) end,
	tickets = function(h) LD_NetDemo.BuildTickets(h) end,
	access = function(h) LD_NetDemo.BuildAccess(h) end,
	identity = function(h) LD_NetDemo.BuildIdentity(h) end,
}

--[[
Clearance joueur pour le bandeau tablette.
@return number
]]
local function playerClearance()
	local ply = LocalPlayer()
	if LD_Docs and LD_Docs.GetPlayerClearance then
		return LD_Docs.GetPlayerClearance(ply) or 0
	end
	return 0
end

--[[
Assure STAGE valide dans le contenu tablette.
@return Panel|nil
]]
local function ensureStage()
	if not IsValid(FRAME) then return nil end
	if IsValid(STAGE) then return STAGE end
	local host = FRAME._content
	if not IsValid(host) then return nil end
	STAGE = vgui.Create("DPanel", host)
	STAGE:Dock(FILL)
	STAGE.Paint = function() end
	return STAGE
end

--------------------------------------------------------------------
-- Vues
--------------------------------------------------------------------

--[[
Hub produit : radial + CTA catalogue.
]]
local function showHub()
	local stage = ensureStage()
	if not IsValid(stage) then return end
	stage:Clear()

	if IsValid(FRAME) and FRAME.SetTitle then
		FRAME:SetTitle("A.R.O.S.")
	end

	local stack = vgui.Create("DPanel", stage)
	stack:Dock(FILL)
	stack.Paint = function() end

	local footer = vgui.Create("DPanel", stack)
	footer:Dock(BOTTOM)
	footer:SetTall(S(56))
	footer:DockMargin(Pad("screen"), 0, Pad("screen"), Pad("screen"))
	footer.Paint = function() end

	local catalogBtn = LDNet.Button(footer, "Catalogue design", "secondary", function()
		LD_NetDemo.ShowCatalog("nav")
	end)
	catalogBtn:Dock(RIGHT)
	catalogBtn:SetWide(S(180))

	local hint = vgui.Create("DPanel", footer)
	hint:Dock(FILL)
	hint.Paint = function(_, w, h)
		draw.SimpleText(
			"Hub produit · choisissez un département ou ouvrez le catalogue UI",
			"LDN.Caption",
			0, h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
		)
	end

	local radialHost = vgui.Create("DPanel", stack)
	radialHost:Dock(FILL)
	radialHost.Paint = function() end

	LDNet.HomeRadial(radialHost, {
		onSelect = function(id)
			LD_NetDemo.ShowDept(id)
		end,
	})
end

--[[
Fiche departement (depuis hub).
@param deptId string
]]
function LD_NetDemo.ShowDept(deptId)
	local stage = ensureStage()
	if not IsValid(stage) then return end
	stage:Clear()

	local info = LD_NetDemo.DeptModules and LD_NetDemo.DeptModules[deptId]
	if IsValid(FRAME) and FRAME.SetTitle then
		FRAME:SetTitle(info and info.title or "Département")
	end

	LD_NetDemo.BuildDept(stage, deptId, showHub, function(moduleId)
		LD_NetDemo.ShowCatalog(moduleId)
	end)
end

--[[
Catalogue rail + pages.
@param pageId string?
]]
function LD_NetDemo.ShowCatalog(pageId)
	local stage = ensureStage()
	if not IsValid(stage) then return end
	stage:Clear()

	if IsValid(FRAME) and FRAME.SetTitle then
		FRAME:SetTitle("Kit UI")
	end

	local pad = Pad("screen")
	local main = vgui.Create("DPanel", stage)
	main:Dock(FILL)
	main:DockMargin(Pad("gap"), pad, pad, pad)
	main.Paint = function() end

	local function showPage(id)
		if id == "hub" then
			showHub()
			return
		end
		if not IsValid(main) then return end
		main:Clear()
		local fn = CATALOG_PAGES[id]
		if fn then fn(main) end
	end

	LD_NetDemo._showCatalogPage = showPage

	-- Marquer default sur la page demandee
	local nav = {}
	for _, item in ipairs(CATALOG_NAV) do
		local copy = {}
		for k, v in pairs(item) do copy[k] = v end
		if copy.id then
			copy.default = (copy.id == (pageId or "nav"))
		end
		nav[#nav + 1] = copy
	end

	local rail = LDNet.Rail(stage, nav, function(id)
		showPage(id)
	end)
	rail:Dock(LEFT)
	rail:SetWide(S(LDNet.Space.railW or 216))
	rail:DockMargin(pad, pad, 0, pad)

	showPage(pageId or "nav")
end

--------------------------------------------------------------------
-- Open / close
--------------------------------------------------------------------

--[[
Ferme la tablette demo.
]]
function LD_NetDemo.Close()
	if not IsValid(FRAME) then return end
	FRAME:Close()
	FRAME = nil
	STAGE = nil
	LD_NetDemo._frame = nil
	LD_NetDemo._showCatalogPage = nil
end

--[[
@return boolean
]]
function LD_NetDemo.IsOpen()
	return IsValid(FRAME)
end

--[[
Ouvre la tablette demo (AuthGate optionnel → hub radial).
]]
function LD_NetDemo.Open()
	if LD_NetDemo.IsOpen() then
		LD_NetDemo.Close()
		return
	end

	local fr = LDNet.Tablet({
		title = "A.R.O.S.",
		clearance = playerClearance(),
		wFrac = 0.88,
		hFrac = 0.90,
		onClose = function()
			FRAME = nil
			STAGE = nil
			LD_NetDemo._frame = nil
			LD_NetDemo._showCatalogPage = nil
		end,
		onRemove = function()
			FRAME = nil
			STAGE = nil
			LD_NetDemo._frame = nil
			LD_NetDemo._showCatalogPage = nil
		end,
	})
	FRAME = fr
	LD_NetDemo._frame = fr

	local host = fr._content
	STAGE = vgui.Create("DPanel", host)
	STAGE:Dock(FILL)
	STAGE:SetVisible(false)
	STAGE.Paint = function() end

	local cfg = LD_NetDemo.Config or {}
	local function enter()
		if not IsValid(STAGE) then return end
		STAGE:SetVisible(true)
		STAGE:SetAlpha(0)
		STAGE:AlphaTo(255, 0.12, 0)
		showHub()
	end

	if cfg.AuthGate ~= false then
		LDNet.AuthGate(host, {
			charDelay = 0.04,
			hold = 0.15,
			fade = 0.18,
		}, enter)
	else
		enter()
	end
end

concommand.Add((LD_NetDemo.Config and LD_NetDemo.Config.Command) or "ldnet", function()
	LD_NetDemo.Open()
end)

