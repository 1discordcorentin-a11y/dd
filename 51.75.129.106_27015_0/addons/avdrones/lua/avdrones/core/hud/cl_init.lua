-- oink.industries
-- lua source: addons/avdrones/lua/avdrones/core/hud/cl_init.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-03-07 11:34

surface.CreateFont( "AVDrones.BigFont", {
	font = "Arial", --  Use the font-name which is shown to you by your operating system Font Viewer, not the file name
	extended = false,
	size = 64,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})

surface.CreateFont( "AVDrones.SmallFont", {
	font = "Arial", --  Use the font-name which is shown to you by your operating system Font Viewer, not the file name
	extended = false,
	size = 24,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})

surface.CreateFont( "AVDrones.SmallSmallFont", {
	font = "Arial", --  Use the font-name which is shown to you by your operating system Font Viewer, not the file name
	extended = false,
	size = 16,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})

surface.CreateFont( "AVDrones.Font_Controller", {
	font = "Arial", --  Use the font-name which is shown to you by your operating system Font Viewer, not the file name
	extended = false,
	size = 4,
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
})

function AVDrones.ShowSignal(offsetX, offsetY)
	local font = "AVDrones.SmallFont"
	surface.SetFont(font)

	local signalText;
	local signal = 0

	if AVDrones.GetDrone() then
		signal = AVDrones.GetDrone():GetSignal()
		local distancePercent = math.Clamp(math.floor(signal * 100 + 0.5), 0, 100)
		signalText = AVDrones.Lang.DroneSignal..": "..distancePercent.."%";
		if signal <= 0 then signalText = AVDrones.Lang.DroneSignalLost end
	else
		signalText = AVDrones.Lang.DroneNotConnected
	end

	local textW, textH = surface.GetTextSize(signalText);

	--draw.RoundedBox(8, offsetX - textW / 2 - 5, offsetY - textH / 2 - 5, textW + 10, textH + 10, Color(0, 0, 0, 200))
	draw.SimpleText(signalText, font, offsetX, offsetY, signal <= 0.2 and Color(255,145,151) or (signal < 0.5 and Color(198,163,94) or Color(126,224,174)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("HUDShouldDraw", "AVDrones.HideHUD", function(name)
	if AVDrones.IsDroneActive()then
		if (name == "CHudWeaponSelection") then return false end
	end
end)
