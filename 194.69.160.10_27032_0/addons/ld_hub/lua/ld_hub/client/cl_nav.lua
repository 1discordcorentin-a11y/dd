-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/client/cl_nav.lua
-- LD Hub · navigation / lazy host
if not CLIENT then return end

LD_Hub = LD_Hub or {}

local State = {
	frame = nil,
	host = nil,
	side = nil,
	route = nil,
	panel = nil,
	navLock = false,
	prompt = "cd /home",
}

-- Short terminal click (stock Source — pas ui/buttonclick)
local TERM_CLICK = "buttons/button15.wav"

function LD_Hub.PlayTermClick()
	surface.PlaySound(TERM_CLICK)
end

function LD_Hub.GetPrompt()
	return State.prompt or "cd /home"
end

local function setPrompt(id)
	State.prompt = "cd /" .. tostring(id or "home")
end

function LD_Hub._State()
	return State
end

function LD_Hub.IsOpen()
	return IsValid(State.frame) and not State.frame._closing
end

function LD_Hub.GetRoute()
	return State.route
end

function LD_Hub.GetHost()
	return State.host
end

function LD_Hub.GetFrame()
	return State.frame
end

--[[ Coupe les DModelPanel avant Clear/Remove (DrawModel ignore alpha + saigne entre onglets).
	@param root Panel ]]
function LD_Hub.KillModelPanels(root)
	if not IsValid(root) then return end
	local function walk(pnl)
		if not IsValid(pnl) then return end
		if pnl.ClassName == "DModelPanel" then
			pnl:SetVisible(false)
			pnl:SetAlpha(0)
			pnl.Paint = function() end
			pnl.Think = function() end
			pnl.LayoutEntity = function() end
			if pnl.SetModel then pnl:SetModel("") end
		end
		for _, ch in ipairs(pnl:GetChildren()) do
			walk(ch)
		end
	end
	walk(root)
end

--[[ Modele preview safe : nil si absent / error.mdl / fichier manquant.
	@param path string|nil
	@return string|nil ]]
function LD_Hub.ResolvePreviewModel(path)
	if not isstring(path) or path == "" then return nil end
	local lower = string.lower(path)
	if lower == "models/error.mdl" or string.EndsWith(lower, "/error.mdl") then
		return nil
	end
	-- file.Exists plus fiable client que util.IsValidModel (precache)
	if file.Exists(path, "GAME") then return path end
	if util.IsValidModel and util.IsValidModel(path) then return path end
	return nil
end

--[[ Clear content host — only one live panel at a time ]]
function LD_Hub.ClearHost()
	local host = State.host
	if not IsValid(host) then
		State.panel = nil
		return
	end
	LD_Hub.KillModelPanels(host)
	-- Remove peut etre differe : masquer les anciennes pages avant le prochain build.
	for _, child in ipairs(host:GetChildren()) do
		child:SetVisible(false)
		child:SetMouseInputEnabled(false)
		child:SetKeyboardInputEnabled(false)
		child:Remove()
	end
	State.panel = nil
end

--[[ Navigate to registry id — destroy previous panel, build new ]]
function LD_Hub.Navigate(id, opts)
	opts = opts or {}
	if not id then return false end
	if not LD_Hub.IsOpen() then return false end
	if not IsValid(State.host) then return false end

	if State.route == id and IsValid(State.panel) and not opts.force then
		return true
	end

	local def = LD_Hub.Get(id)
	if not def then return false end

	local ply = LocalPlayer()
	if isfunction(def.canSee) and not def.canSee(ply) then
		return false
	end

	local routeChanged = State.route ~= id
	LD_Hub.ClearHost()
	State.route = id
	setPrompt(id)

	if routeChanged and not opts.silent then
		LD_Hub.PlayTermClick()
	end

	local ok, panel = xpcall(def.build, function(err)
		ErrorNoHalt("[ld_hub] build(" .. tostring(id) .. "): " .. tostring(err) .. "\n")
	end, State.host)

	if ok and IsValid(panel) then
		State.panel = panel
	elseif ok and IsValid(State.host) then
		-- Ignorer les anciennes pages masquees en attente de suppression.
		for _, child in ipairs(State.host:GetChildren()) do
			if IsValid(child) and child:IsVisible() then
				State.panel = child
				break
			end
		end
	end

	if IsValid(State.side) and State.side.SetActive and State.side:GetActive() ~= id then
		State.navLock = true
		State.side:SetActive(id)
		State.navLock = false
	end

	return true
end

function LD_Hub._BindShell(frame, host, side)
	State.frame = frame
	State.host = host
	State.side = side
	State.route = nil
	State.panel = nil
	State.prompt = "cd /home"
end

function LD_Hub._UnbindShell(frame)
	if State.frame == frame then
		State.frame = nil
		State.host = nil
		State.side = nil
		State.route = nil
		State.panel = nil
		State.prompt = "cd /home"
	end
end

function LD_Hub._IsNavLocked()
	return State.navLock
end

