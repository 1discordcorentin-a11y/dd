-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/69-staff-garde.lua




local ALERTE, OR, TURQ, CRAIE = Color(240, 106, 90), Color(255, 209, 102), Color(34, 201, 190), Color(244, 247, 243)


local TONS = {
	[0] = { ALERTE, "[Staff] " },
	[1] = { OR, "[Garde du staff] " },
	[2] = { TURQ, "[Staff] " },
}

net.Receive("kaven_staff_garde", function()
	local ton = TONS[net.ReadUInt(2)] or TONS[0]
	local texte = net.ReadString()
	chat.AddText(ton[1], ton[2], CRAIE, texte)
	if ton == TONS[1] then surface.PlaySound("buttons/button17.wav") end
end)

