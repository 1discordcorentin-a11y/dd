-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tattoo/shared/functions.lua
local NUMBERS = {"taille", "angle", "x", "y", "force"}

function Aeris.Tattoo:Write(tTattoo)
	net.WriteString(tTattoo.motif)
	net.WriteString(tTattoo.ancre)
	for _, sKey in ipairs(NUMBERS) do net.WriteFloat(tTattoo[sKey]) end
	for i = 1, 3 do net.WriteUInt(tTattoo.couleur[i], 8) end
end

function Aeris.Tattoo:Read()
	local tTattoo = {motif = net.ReadString(), ancre = net.ReadString()}
	for _, sKey in ipairs(NUMBERS) do tTattoo[sKey] = net.ReadFloat() end
	tTattoo.couleur = {net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)}

	return tTattoo
end

