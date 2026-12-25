-- oink.industries
-- lua source: addons/partysystem/lua/autorun/partysharedfunctions.lua
local meta = FindMetaTable("Player")

function meta:GetParty()-- Returns the party the player is currently in
local party								
	for v, k in pairs(parties) do
		if table.HasValue(parties[v].members, self:SteamID64()) then
			party = v	
		end
	end
	return party
end

function meta:GetPartyName()							-- Returns the party name
	if self:GetParty() != nil then
		return parties[self:GetParty()].name
	end
end

if CLIENT then
	 concommand.Add( "PrintParty", function(ply,_e,args)
		if ply:GetParty() then
			PrintTable(parties[ply:GetParty()])
		end
	 end )
end

