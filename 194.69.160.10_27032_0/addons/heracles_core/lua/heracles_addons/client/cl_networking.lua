-- oink.industries
-- lua source: addons/heracles_core/lua/heracles_addons/client/cl_networking.lua
--[[
	This file has been copyrighted by Heracles421.
	Do not distribute or copy any files.
]]--

HeraclesCore.Net = HeraclesCore.Net or {}
HeraclesCore.Net.m_bVerbose = false
HeraclesCore.Net.m_tblProtocols = HeraclesCore.Net.m_tblProtocols or { Names = {}, IDs = {} }
HeraclesCore.Net.m_tblVarLookup = {
	Write = {
		["UInt4"] = { func = net.WriteUInt, size = 4 },
		["UInt8"] = { func = net.WriteUInt, size = 8 },
		["UInt16"] = { func = net.WriteUInt, size = 16 },
		["UInt32"] = { func = net.WriteUInt, size = 32 },
		["Int4"] = { func = net.WriteInt, size = 4 },
		["Int8"] = { func = net.WriteInt, size = 8 },
		["Int16"] = { func = net.WriteInt, size = 16 },
		["Int32"] = { func = net.WriteInt, size = 32 },
		["Angle"] = { func = net.WriteAngle },
		["Bit"] = { func = net.WriteBit },
		["Bool"] = { func = net.WriteBool },
		["Color"] = { func = net.WriteColor },
		["Double"] = { func = net.WriteDouble },
		["Entity"] = { func = net.WriteEntity },
		["Float"] = { func = net.WriteFloat },
		["Normal"] = { func = net.WriteNormal },
		["String"] = { func = net.WriteString },
		["Table"] = { func = net.WriteTable },
		["Vector"] = { func = net.WriteVector },
	},
	Read = {
		["UInt4"] = { func = net.ReadUInt, size = 4 },
		["UInt8"] = { func = net.ReadUInt, size = 8 },
		["UInt16"] = { func = net.ReadUInt, size = 16 },
		["UInt32"] = { func = net.ReadUInt, size = 32 },
		["Int4"] = { func = net.ReadInt, size = 4 },
		["Int8"] = { func = net.ReadInt, size = 8 },
		["Int16"] = { func = net.ReadInt, size = 16 },
		["Int32"] = { func = net.ReadInt, size = 32 },
		["Angle"] = { func = net.ReadAngle },
		["Bit"] = { func = net.ReadBit },
		["Bool"] = { func = net.ReadBool },
		["Color"] = { func = net.ReadColor },
		["Double"] = { func = net.ReadDouble },
		["Entity"] = { func = net.ReadEntity },
		["Float"] = { func = net.ReadFloat },
		["Normal"] = { func = net.ReadNormal },
		["String"] = { func = net.ReadString },
		["Table"] = { func = net.ReadTable },
		["Vector"] = { func = net.ReadVector },
	},
}

function HeraclesCore.Net:Initialize()
	net.Receive( "heraclescore_netmsg", function( intMsgLen, ... )
		local id, name = net.ReadString(), net.ReadString()
		if not id or not name then return end
		if self.m_bVerbose then print( intMsgLen, id, name ) end

		local event_data = self:GetEventHandleByID( id, name )
		if not event_data then return end
		if event_data.meta then
			event_data.func( event_data.meta, intMsgLen, ... )
		else
			event_data.func( intMsgLen, ... )
		end
	end )
end

function HeraclesCore.Net:AddProtocol( strProtocol, intNetID )
	if self.m_tblProtocols.Names[strProtocol] then return end
	self.m_tblProtocols.Names[strProtocol] = { ID = intNetID, Events = {} }
	self.m_tblProtocols.IDs[intNetID] = self.m_tblProtocols.Names[strProtocol]
end

function HeraclesCore.Net:IsProtocol( strProtocol )
	return self.m_tblProtocols.Names[strProtocol] and true or false
end

function HeraclesCore.Net:RegisterEventHandle( strProtocol, strMsgName, funcHandle, tblHandleMeta )
	if not self:IsProtocol( strProtocol ) then
		return
	end

	self.m_tblProtocols.Names[strProtocol].Events[strMsgName] = { func = funcHandle, meta = tblHandleMeta }
end

function HeraclesCore.Net:GetEventHandle( strProtocol, strMsgName )
	if not self:IsProtocol( strProtocol ) then return end
	return self.m_tblProtocols.Names[strProtocol].Events[strMsgName]
end

function HeraclesCore.Net:GetEventHandleByID( intNetID, strMsgName )
	return self.m_tblProtocols.IDs[intNetID].Events[strMsgName]
end

function HeraclesCore.Net:GetProtocolIDByName( strProtocol )
	return self.m_tblProtocols.Names[strProtocol].ID
end

function HeraclesCore.Net:NewEvent( strProtocol, strMsgName )
	if self.m_bVerbose then print( "New outbound net message: ".. strProtocol.. ":".. strMsgName ) end
	net.Start( "heraclescore_netmsg" )
	net.WriteString( self:GetProtocolIDByName(strProtocol) )
	net.WriteString( strMsgName )
end

function HeraclesCore.Net:FireEvent()
	if self.m_bVerbose then print( "Sending outbound net message to server." ) end
	net.SendToServer()
end


--[[ ----------------------------------------------------------------
-- Example Netcode
-- ----------------------------------------------------------------
HeraclesCore.Net:AddProtocol( "example", 0 )

-- Send a table to the server
function HeraclesCore.Net:SendNetcode( tblArgs )
	self:NewEvent( "example", "send" )
		net.WriteTable( tblArgs or {} )
	self:FireEvent()
end

-- Recieve a table from the server
HeraclesCore.Net:RegisterEventHandle( "example", "recieve", function( intMsgLen, pPlayer )
	local tblData = net.ReadTable()
end )
]]
