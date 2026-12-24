-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/cl_mapdata.lua
local DM = DynamicMinimap
local MapData = DM.MapData

MapData.Client = MapData.Client or {}
local Client = MapData.Client

local live  = MapData.CreateEmpty()
local draft = nil
local received = false
local lastFingerprint = nil
local checkBake

function MapData.Get()
	return draft or live
end

function MapData.GetLive()
	return live
end

function MapData.HasReceived()
	return received
end

function MapData.SetDraft( doc )
	draft = doc
	hook.Run( "DynamicMinimapDataChanged", MapData.Get(), "draft" )
	if not doc and checkBake then checkBake( "editor closed" ) end
end

function MapData.GetDraft()
	return draft
end

function MapData.Upload( doc )
	local encoded, payload = pcall( MapData.Encode, doc )
	if not encoded then
		DM.Warn( "could not encode map data: ", tostring( payload ) )
		notification.AddLegacy( DM.L( "Minimap save failed: %s", tostring( payload ) ), NOTIFY_ERROR, 6 )
		return false
	end
	return DM.NetStream.Send( DM.NET.MAPDATA_SAVE, payload )
end

checkBake = function( reason )
	local fingerprint = MapData.Fingerprint( MapData.Get() )

	if DM.Bake then
		if DM.Bake.Fingerprint == fingerprint and DM.Bake.IsReady() and not DM.Bake.IsBusy() then return end
		if lastFingerprint == fingerprint and DM.Bake.GetJobName() == "bake" then return end
		lastFingerprint = fingerprint
		DM.Bake.Request( reason )
	end
end

MapData.CheckBake = checkBake

DM.NetStream.Receive( DM.NET.MAPDATA, function( payload )
	local doc, err = MapData.Decode( payload )

	if not doc then
		DM.Warn( "failed to decode the map data sent by the server: ", tostring( err ) )
		return
	end

	live = doc
	received = true

	DM.Msg( "map data received: ", MapData.Describe( doc ) )

	hook.Run( "DynamicMinimapDataChanged", MapData.Get(), "server" )
	checkBake( "map data updated" )
end )

net.Receive( DM.NET.MAPDATA_SAVED, function()
	local ok = net.ReadBool()
	local info = net.ReadString()

	if ok then
		DM.Msg( "saved: ", info )
		notification.AddLegacy( DM.L( "Minimap saved (%s)", info ), NOTIFY_GENERIC, 5 )
		surface.PlaySound( "buttons/button9.wav" )
	else
		DM.Warn( "save rejected: ", info )
		notification.AddLegacy( DM.L( "Minimap save failed: %s", info ), NOTIFY_ERROR, 6 )
		surface.PlaySound( "buttons/button10.wav" )
	end

	hook.Run( "DynamicMinimapSaveResult", ok, info )
end )

local function requestMapData()
	if received then return end
	net.Start( DM.NET.MAPDATA_REQUEST )
	net.SendToServer()
end

hook.Add( "InitPostEntity", "dm_mapdata_request", function()
	requestMapData()
end )

timer.Create( "dm_mapdata_retry", 6, 0, function()
	if received then
		timer.Remove( "dm_mapdata_retry" )
		return
	end

	if not IsValid( LocalPlayer() ) then return end
	requestMapData()
end )

concommand.Add( "dm_request_data", function()
	received = false
	requestMapData()
end, nil, "Asks the server to resend the minimap configuration." )

