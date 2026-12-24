-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/shared/sh_netstream.lua
local DM = DynamicMinimap

DM.NetStream = DM.NetStream or {}
local NetStream = DM.NetStream

local CHUNK_SIZE   = 24000
local STREAM_TTL   = 60
local MAX_PAYLOAD  = 8 * 1024 * 1024
local MAX_CHUNKS = math.ceil( MAX_PAYLOAD / CHUNK_SIZE )
local MAX_STREAMS = 32
local MAX_BUFFERED = MAX_PAYLOAD * 4

local nextStreamId = 0
local partial = {}
local handlers = {}
local senders = {}
local streamCount, bufferedBytes = 0, 0

local function makeKey( name, sender, streamId )
	return name .. "/" .. sender .. "/" .. streamId
end

local function dropStream( key )
	local stream = partial[key]
	if not stream then return end
	partial[key] = nil
	streamCount = streamCount - 1
	bufferedBytes = bufferedBytes - stream.bytes
	local sender = senders[stream.sender]
	sender.count = sender.count - 1
	sender.bytes = sender.bytes - stream.bytes
	if sender.count == 0 then senders[stream.sender] = nil end
end

local function pruneStreams()
	local now = CurTime()
	for key, stream in pairs( partial ) do
		if now >= stream.deadline then dropStream( key ) end
	end
end

timer.Create( "dm_netstream_expiry", 5, 0, pruneStreams )

if SERVER then
	hook.Add( "PlayerDisconnected", "dm_netstream_cleanup", function( ply )
		for key, stream in pairs( partial ) do
			if stream.sender == ply then dropStream( key ) end
		end
	end )
end

function NetStream.Send( name, payload, target )
	if type( payload ) ~= "string" or #payload > MAX_PAYLOAD then
		DM.Warn( "refusing to send an invalid or oversized payload on ", name )
		return false
	end

	nextStreamId = ( nextStreamId + 1 ) % 65535
	local streamId = nextStreamId

	local chunks = DM.Util.SplitString( payload, CHUNK_SIZE )
	local count = math.max( #chunks, 1 )

	for i = 1, count do
		local chunk = chunks[i] or ""

		net.Start( name )
			net.WriteUInt( streamId, 16 )
			net.WriteUInt( i, 16 )
			net.WriteUInt( count, 16 )
			net.WriteUInt( #chunk, 16 )

			if #chunk > 0 then
				net.WriteData( chunk, #chunk )
			end

		if SERVER then
			if target then net.Send( target ) else net.Broadcast() end
		else
			net.SendToServer()
		end
	end

	return true
end

function NetStream.Receive( name, callback )
	handlers[name] = callback

	net.Receive( name, function( len, ply )
		if len < 64 or ( SERVER and not IsValid( ply ) ) then return end
		local streamId   = net.ReadUInt( 16 )
		local chunkIndex = net.ReadUInt( 16 )
		local chunkCount = net.ReadUInt( 16 )
		local size       = net.ReadUInt( 16 )
		if chunkCount < 1 or chunkCount > MAX_CHUNKS or chunkIndex < 1 or chunkIndex > chunkCount then return end
		if size > CHUNK_SIZE or len < 64 + size * 8 or len >= 72 + size * 8 then return end
		if chunkIndex < chunkCount and size ~= CHUNK_SIZE then return end
		if chunkCount > 1 and size == 0 then return end
		if chunkIndex == chunkCount and ( chunkCount - 1 ) * CHUNK_SIZE + size > MAX_PAYLOAD then return end

		local sender = SERVER and ply or "sv"
		local key = makeKey( name, SERVER and tostring( ply:UserID() ) or "sv", streamId )

		local stream = partial[key]
		if stream and CurTime() >= stream.deadline then
			dropStream( key )
			return
		end
		if not stream then
			pruneStreams()
			local state = senders[sender]
			if streamCount >= MAX_STREAMS or ( state and state.count >= 2 ) then return end
			if SERVER then
				if ply.dmLastStreamStart and CurTime() - ply.dmLastStreamStart < 0.25 then return end
				ply.dmLastStreamStart = CurTime()
			end
			state = state or { count = 0, bytes = 0 }
			state.count = state.count + 1
			senders[sender] = state
			stream = { chunks = {}, count = chunkCount, received = 0, deadline = CurTime() + STREAM_TTL, bytes = 0, sender = sender }
			partial[key] = stream
			streamCount = streamCount + 1
		end

		if stream.count ~= chunkCount then dropStream( key ) return end
		if stream.chunks[chunkIndex] then return end
		local state = senders[sender]
		if stream.bytes + size > MAX_PAYLOAD or state.bytes + size > MAX_PAYLOAD
			or bufferedBytes + size > MAX_BUFFERED then
			dropStream( key )
			return
		end
		local chunk = size > 0 and net.ReadData( size ) or ""
		if type( chunk ) ~= "string" or #chunk ~= size then dropStream( key ) return end

		stream.chunks[chunkIndex] = chunk
		stream.received = stream.received + 1
		stream.bytes = stream.bytes + size
		state.bytes = state.bytes + size
		bufferedBytes = bufferedBytes + size

		if stream.received < stream.count then return end

		dropStream( key )

		local handler = handlers[name]
		if not handler then return end

		local ok, err = pcall( handler, table.concat( stream.chunks, "", 1, stream.count ), ply )
		if not ok then DM.Warn( "incoming stream failed on ", name, ": ", tostring( err ) ) end
	end )
end

