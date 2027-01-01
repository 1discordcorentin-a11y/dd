-- oink.industries
-- lua source: lua/autorun/client/zspray_settings.lua
-- Spray Paint: settings tab
-- Shows up in the spawn menu (Q) -> Options -> "Spray Paint".
--   * Hand distance / view model FOV / paint size : saved per player
if SERVER then return end

-- the view model placement convars are created by the weapons; creating them here too is harmless
local cvForward = CreateClientConVar("zspray_vm_forward", "-11.5", true, false)
-- userinfo = true: the server reads it with ply:GetInfoNum, so every player has their own size
local cvSize    = CreateClientConVar("zspray_paint_size", "1", true, true, "Spray paint size multiplier", 0.2, 4)
local cvDripFreq = CreateClientConVar("zspray_drip_frequency", "1", true, true, "How often paint drips: 0 = never, 1 = default", 0, 1)
local cvDripLen  = CreateClientConVar("zspray_drip_length",    "1", true, true, "How long the drips get: 0 = tiny, 1 = default", 0, 1.5)
local cvFov     = CreateClientConVar("zspray_vm_fov", "62", true, false, "Spray can view model FOV", 30, 120)

-- ---------------------------------------------------------------- view model FOV
-- SWEP.ViewModelFOV is read by the engine, so it is simply updated on the can that is held
hook.Add("Think", "zspray_vm_fov", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local wep = ply:GetActiveWeapon()
	if IsValid(wep) and string.StartWith(wep:GetClass(), "weapon_zspray") then
		wep.ViewModelFOV = cvFov:GetFloat()
	end
end)

-- ---------------------------------------------------------------- settings panel
local function buildPanel(panel)
	panel:ClearControls()

	-- ---- hands
	panel:Help("Hands")

	-- "distance" is the opposite of the forward offset: bigger = further from the screen
	local dist = panel:NumSlider("Hand distance", nil, 0, 25, 1)
	dist:SetValue(-cvForward:GetFloat())
	dist.OnValueChanged = function(_, v) RunConsoleCommand("zspray_vm_forward", tostring(-math.Round(v, 1))) end

	local fov = panel:NumSlider("View model FOV", "zspray_vm_fov", 30, 120, 0)
	fov:SetTooltip("Lower = hands look bigger and closer, higher = smaller and further away.")

	local reset = panel:Button("Reset hands")
	reset.DoClick = function()
		RunConsoleCommand("zspray_vm_forward", "-11.5")
		RunConsoleCommand("zspray_vm_fov", "62")
		dist:SetValue(11.5)
		fov:SetValue(62)
	end

	-- ---- paint size
	panel:Help("Paint")

	local size = panel:NumSlider("Paint size (%)", nil, 25, 300, 0)
	size:SetValue(cvSize:GetFloat() * 100)
	size.OnValueChanged = function(_, v) RunConsoleCommand("zspray_paint_size", tostring(math.Round(v) / 100)) end
	size:SetTooltip("How big the paint dots (the width of the line) are. 100% is the normal size.")

	local rsz = panel:Button("Reset paint size")
	rsz.DoClick = function() size:SetValue(100) end

	-- ---- dripping (per player)
	panel:Help("Paint dripping")

	local freq = panel:NumSlider("Drip frequency (%)", nil, 0, 100, 0)
	local len  = panel:NumSlider("Drip length (%)",    nil, 0, 150, 0)
	freq:SetValue(cvDripFreq:GetFloat() * 100)
	len:SetValue(cvDripLen:GetFloat() * 100)
	freq.OnValueChanged = function(_, v) RunConsoleCommand("zspray_drip_frequency", tostring(math.Round(v) / 100)) end
	len.OnValueChanged  = function(_, v) RunConsoleCommand("zspray_drip_length", tostring(math.Round(v) / 100)) end
	panel:Help("0% frequency turns dripping off. 100% is the normal amount.")

	local rst = panel:Button("Reset dripping")
	rst.DoClick = function()
		freq:SetValue(100)
		len:SetValue(100)
	end
end

hook.Add("PopulateToolMenu", "zspray_settings", function()
	spawnmenu.AddToolMenuOption("Options", "Spray Paint", "zspray_settings", "Spray Paint", "", "", buildPanel)
end)

