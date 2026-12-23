-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/65-portes-sons.lua













KAVEN.SonsPortes = KAVEN.SonsPortes or {}
local SP = KAVEN.SonsPortes

SP.Classes = { prop_door_rotating = true, func_door = true, func_door_rotating = true }
SP.Niveau = 60
SP.Volume = 0.75


SP.Portes = {
	usine_portail_ouest = {
		niveau = 58, volume = 0.6,
		sons = {
			["doors/gate_move1.wav"] = "doors/door_metal_medium_open1.wav",
			["doors/heavy_metal_stop1.wav"] = "doors/door_metal_medium_close1.wav",
		},
	},
}

local function nomSon(s)
	return string.lower(string.gsub(s or "", "\\", "/"))
end

hook.Add("EntityEmitSound", "kaven_sons_portes", function(d)
	local e = d.Entity
	if not (IsValid(e) and SP.Classes[e:GetClass()]) then return end
	local p = SP.Portes[e:GetName()]
	local niveau, volume = SP.Niveau, SP.Volume
	if p then
		niveau, volume = p.niveau or niveau, p.volume or volume
		local autre = p.sons and p.sons[nomSon(d.SoundName)]
		if autre then d.SoundName = autre end
	end

	local l = d.SoundLevel or 75
	if l == 0 or l > niveau then d.SoundLevel = niveau end
	d.Volume = (d.Volume or 1) * volume
	return true
end)

