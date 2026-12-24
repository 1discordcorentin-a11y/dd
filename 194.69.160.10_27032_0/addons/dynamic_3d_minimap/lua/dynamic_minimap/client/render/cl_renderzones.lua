-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/render/cl_renderzones.lua
local DM = DynamicMinimap
local Util = DM.Util

DM.RenderZones = DM.RenderZones or {}
local RenderZones = DM.RenderZones

local SWITCH_DELAY = 0.1
local LAYER_Z_TOLERANCE = 256

local activeStrict = nil
local activeMasks = {}
local candidate = nil
local candidateSince = 0
local strictLookup = {}
local maskLookup = {}
local hasStrict = false
local hasZones = false
local lookupDoc = nil
local lookupCount = 0

local function localLayerPosition()
	local ply = LocalPlayer()
	if not IsValid( ply ) then return nil end
	return ply:GetPos() + Vector( 0, 0, 16 )
end

local function strictZoneAt( pos )
	if not pos then return nil end

	local doc = DM.MapData.Get()
	local inside = nil
	local bestVolume = math.huge

	for _, zone in ipairs( doc.renderZones ) do
		if zone.strict and Util.PointInBox( pos, zone.mins, zone.maxs ) then
			local volume = Util.BoxVolume( zone.mins, zone.maxs )
			if volume < bestVolume then
				inside, bestVolume = zone, volume
			end
		end
	end

	if inside then return inside end

	local nearest = nil
	local nearestZ = math.huge

	for _, zone in ipairs( doc.renderZones ) do
		if zone.strict
			and pos.x >= zone.mins.x and pos.x <= zone.maxs.x
			and pos.y >= zone.mins.y and pos.y <= zone.maxs.y then
			local distanceZ
			if pos.z < zone.mins.z then
				distanceZ = zone.mins.z - pos.z
			elseif pos.z > zone.maxs.z then
				distanceZ = pos.z - zone.maxs.z
			else
				distanceZ = 0
			end

			local volume = Util.BoxVolume( zone.mins, zone.maxs )
			if distanceZ < nearestZ
			or ( distanceZ == nearestZ and volume < bestVolume ) then
				nearest = zone
				nearestZ = distanceZ
				bestVolume = volume
			end
		end
	end

	return nearestZ <= LAYER_Z_TOLERANCE and nearest or nil
end

local function insideMasks( pos, out )
	for id in pairs( out ) do out[id] = nil end
	if not pos then return out end

	local doc = DM.MapData.Get()

	for _, zone in ipairs( doc.renderZones ) do
		if not zone.strict then
			if DM.MapData.PointInZone( zone, pos ) then
				out[zone.id] = true
			elseif pos.x >= zone.mins.x and pos.x <= zone.maxs.x
				and pos.y >= zone.mins.y and pos.y <= zone.maxs.y then
				local distanceZ = 0

				if pos.z < zone.mins.z then
					distanceZ = zone.mins.z - pos.z
				elseif pos.z > zone.maxs.z then
					distanceZ = pos.z - zone.maxs.z
				end

				if distanceZ <= LAYER_Z_TOLERANCE then out[zone.id] = true end
			end
		end
	end

	return out
end

local function rebuildLookup()
	strictLookup = {}
	maskLookup = {}
	hasStrict = false
	hasZones = false
	lookupDoc = DM.MapData.Get()
	lookupCount = #lookupDoc.renderZones

	for _, zone in ipairs( lookupDoc.renderZones ) do
		hasZones = true

		if zone.strict then
			strictLookup[zone.id] = true
			hasStrict = true
		else
			maskLookup[zone.id] = true
		end
	end
end

local function ensureLookup()
	if lookupDoc ~= DM.MapData.Get() or lookupCount ~= #lookupDoc.renderZones then rebuildLookup() end
end

function RenderZones.Invalidate()
	lookupDoc = nil
end

hook.Add( "DynamicMinimapDataChanged", "dm_renderzones_lookup", rebuildLookup )
hook.Add( "InitPostEntity", "dm_renderzones_lookup", function()
	timer.Simple( 1, rebuildLookup )
end )

function RenderZones.Update( immediate )
	ensureLookup()

	if not hasZones then
		activeStrict = nil
		return
	end

	local position = localLayerPosition()
	insideMasks( position, activeMasks )

	if not hasStrict then
		activeStrict = nil
		return
	end

	local inside = strictZoneAt( position )

	if immediate then
		candidate = inside
		candidateSince = RealTime()

		if inside ~= activeStrict then
			activeStrict = inside
			hook.Run( "DynamicMinimapRenderZoneChanged", inside )
		end

		return
	end

	if inside ~= candidate then
		candidate = inside
		candidateSince = RealTime()
	elseif inside ~= activeStrict and RealTime() - candidateSince >= SWITCH_DELAY then
		activeStrict = inside
		hook.Run( "DynamicMinimapRenderZoneChanged", inside )
	end
end

hook.Add( "Think", "dm_renderzones_update", RenderZones.Update )

function RenderZones.PrepareFilter()
	RenderZones.Update( true )
end

function RenderZones.Allows( zoneId )
	if not hasZones then return true end

	if activeStrict then
		return zoneId == activeStrict.id
	end

	if zoneId == 0 then return true end
	if maskLookup[zoneId] then return activeMasks[zoneId] == true end

	return not strictLookup[zoneId]
end

RenderZones.Filter = function( zoneId )
	return RenderZones.Allows( zoneId )
end

