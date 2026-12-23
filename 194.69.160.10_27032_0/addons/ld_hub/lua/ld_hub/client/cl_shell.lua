-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/client/cl_shell.lua
-- LD Hub · shell LDUI.Frame + F4 bind
if not CLIENT then return end

LD_Hub = LD_Hub or {}

---@type table
local UI = _G.LDUI
if not UI then
	ErrorNoHalt("[ld_hub] LDUI missing - enable addon ld_ui.\n")
	return
end

local S = function(v) return UI.S(v) end

function LD_Hub.Close()
	local fr = LD_Hub.GetFrame()
	if IsValid(fr) then
		fr:Close()
	end
end

function LD_Hub.Open(routeId)
	if not UI then return end
	if LD_Hub.IsJobTransitionActive and LD_Hub.IsJobTransitionActive() then return end

	if LD_Hub.IsOpen() then
		if routeId then LD_Hub.Navigate(routeId, { force = false }) end
		return LD_Hub.GetFrame()
	end

	UI.CreateFonts()

	local ply = LocalPlayer()
	local want = routeId or "home"
	local cfg = LD_Hub.Config or {}

	-- Ensure removed routes never appear (stale registry after live edit)
	LD_Hub.Unregister("settings")

	-- Identity paper yields while hub owns the screen (job change / F4)
	if LD_Identity and LD_Identity.YieldToHub then
		LD_Identity.YieldToHub()
	end

	-- SITE-TERM: bande rouge scalpel fixe (dept = chips / menu only)
	local fr = UI.Frame({
		title = cfg.Title or "LOCKDOWN TERMINAL",
		overline = cfg.Overline or "CLEARANCE // TERMINAL",
		accent = UI.C.red,
		wFrac = cfg.WFrac or 0.82,
		hFrac = cfg.HFrac or 0.80,
		minW = cfg.MinW or 900,
		minH = cfg.MinH or 580,
		maxW = cfg.MaxW or 1800,
		maxH = cfg.MaxH or 1200,
		yBias = cfg.YBias or -28,
		draggable = true,
		footerH = 26,
		menuIdle = true,
		bevel = true,
		bevelCut = 12,
		noSheen = true,
	})

	local hostRoot = fr._content
	hostRoot:DockPadding(S(8), S(6), S(8), S(6))

	local body = vgui.Create("DPanel", hostRoot)
	body:Dock(FILL)
	body.Paint = function() end

	-- Bind host before VerticalMenu so default selection can Navigate
	local content = vgui.Create("DPanel", body)
	content:Dock(FILL)
	content.Paint = function() end
	LD_Hub._BindShell(fr, content, nil)

	local items = LD_Hub.BuildMenuItems(ply, want)
	local opening = true
	local side = UI.VerticalMenu(body, items, function(id)
		if LD_Hub._IsNavLocked() then return end
		LD_Hub.Navigate(id, opening and { silent = true } or nil)
	end, { clickSound = false })
	opening = false
	side:Dock(LEFT)
	side:SetWide(S(cfg.SidebarW or 200))
	side:DockMargin(0, 0, S(8), 0)
	side:MoveToBack()
	LD_Hub._State().side = side

	if IsValid(fr._footer) then
		local badge = UI.FooterBadge(fr._footer, "LOCKDOWN")
		badge:Dock(LEFT)
		badge:DockMargin(S(14), 0, S(10), 0)

		local prompt = vgui.Create("DLabel", fr._footer)
		prompt:Dock(LEFT)
		prompt:SetFont("LD.Mono")
		prompt:SetTextColor(UI.C.muted)
		prompt:SetText("> cd /home")
		prompt:SizeToContentsX()
		prompt._base = "> cd /home"
		prompt.Think = function(self)
			local p = LD_Hub.GetPrompt and LD_Hub.GetPrompt() or "cd /home"
			local blink = (math.floor(CurTime() * 2) % 2 == 0) and "_" or " "
			local line = "> " .. p .. blink
			if line == self._last then return end
			self._last = line
			self:SetText(line)
			self:SizeToContentsX()
		end
		fr._termPrompt = prompt

		local cat = LD_Hub.GetJobCategory(ply) or "-"
		local meta = vgui.Create("DLabel", fr._footer)
		meta:Dock(RIGHT)
		meta:DockMargin(0, 0, S(14), 0)
		meta:SetFont("LD.Mono")
		meta:SetTextColor(UI.C.dim)
		meta._cat = UI.Upper(cat)
		meta._last = ""
		meta.Think = function(self)
			local t = os.date("%H:%M:%S")
			local line = t .. " · link ok · " .. self._cat
			if line == self._last then return end
			self._last = line
			self:SetText(line)
			self:SizeToContentsX()
		end
	end

	-- First route: silent (open already has presence); still set prompt
	if LD_Hub.GetRoute() ~= want then
		LD_Hub.Navigate(want, { force = true, silent = true })
	end

	local hookId = "LD_Hub.JobWatch." .. tostring(fr)
	hook.Add("OnPlayerChangedTeam", hookId, function(p)
		if p ~= LocalPlayer() then return end
		if not IsValid(fr) then
			hook.Remove("OnPlayerChangedTeam", hookId)
			return
		end
		fr:Close()
	end)

	local prevRemove = fr.OnRemove
	fr.OnRemove = function(self)
		hook.Remove("OnPlayerChangedTeam", hookId)
		LD_Hub._UnbindShell(self)
		if isfunction(prevRemove) then prevRemove(self) end
		hook.Run("LD_Hub.UIClosed")
	end

	return fr
end

function LD_Hub.Toggle(routeId)
	if LD_Hub.IsOpen() then
		LD_Hub.Close()
	else
		LD_Hub.Open(routeId)
	end
end

concommand.Add("ld_hub", function(_, _, args)
	local route = args and args[1]
	if route and route ~= "" then
		LD_Hub.Open(route)
	else
		LD_Hub.Toggle()
	end
end)

concommand.Add("ld_hub_close", function()
	LD_Hub.Close()
end)

--------------------------------------------------------------------
-- F4 toggle (press to open, press again to close)
-- DarkRP ShowSpare2 fires on press+release → we no-op toggleF4Menu and
-- own the bind. While the Frame has focus, PlayerBindPress may not fire,
-- so the real toggle is a key edge in Think (DarkRP F4 panel pattern).
--------------------------------------------------------------------
local f4Key
local f4Down = false

local function resolveF4Key()
	local name = input.LookupBinding("gm_showspare2")
	if not name then return nil end
	return input.KeyNameToNumber(name)
end

local function bindF4()
	if DarkRP then
		DarkRP.openF4Menu = function() LD_Hub.Open() end
		DarkRP.closeF4Menu = function() LD_Hub.Close() end
		DarkRP.toggleF4Menu = function() end
	end
	f4Key = resolveF4Key()
end

hook.Add("InitPostEntity", "LD_Hub.F4", function()
	timer.Simple(0, bindF4)
	timer.Simple(2, bindF4)
end)
bindF4()

hook.Add("PlayerBindPress", "LD_Hub.F4", function(_, bind, pressed)
	if not string.find(string.lower(bind), "gm_showspare2", 1, true) then return end
	f4Key = input.KeyNameToNumber(input.LookupBinding(bind)) or f4Key
	-- Swallow bind; Think handles the actual toggle on key edge
	return true
end)

hook.Add("Think", "LD_Hub.F4Think", function()
	f4Key = f4Key or resolveF4Key()
	if not f4Key then return end

	local down = input.IsKeyDown(f4Key)
	if f4Down and not down then
		f4Down = false
	elseif not f4Down and down then
		f4Down = true
		LD_Hub.Toggle()
	end
end)

hook.Add("DarkRPFinishedLoading", "LD_Hub.F4", bindF4)

