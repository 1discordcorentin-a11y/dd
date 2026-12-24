-- oink.industries
-- lua source: addons/heracles_metal_detector/lua/heracles_addons/client/cl_networking_metal_detector.lua
--[[
	This file has been copyrighted by Heracles421.
	Do not distribute or copy any files.
]]--

HeraclesMetalDetector.Net = HeraclesMetalDetector.Net or HeraclesCore.Net

-- ----------------------------------------------------------------
-- Metal Detector Netcode
-- ----------------------------------------------------------------
HeraclesMetalDetector.Net:AddProtocol( "metdetect", "HeraclesMetalDetectors" )

HeraclesMetalDetector.Net:RegisterEventHandle( "metdetect", "fnd", function( intMsgLen )
	local eMetalDetector = net.ReadEntity()
	eMetalDetector.bTrigger = true
	eMetalDetector.bHasLicence = net.ReadBool()
end )

HeraclesMetalDetector.Net:RegisterEventHandle( "metdetect", "clr", function( intMsgLen )
	local eMetalDetector = net.ReadEntity()
	eMetalDetector.bTrigger = false
end )
