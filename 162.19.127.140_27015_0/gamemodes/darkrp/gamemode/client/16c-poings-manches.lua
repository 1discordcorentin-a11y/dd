-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/16c-poings-manches.lua















local BAS = 2.5
local COUPS = { fists_left = true, fists_right = true, fists_uppercut = true }
local MONTE, DESCEND, FIN = 0.15, 0.55, 0.8

local function poids(vm)
	local seq, c = vm:GetSequenceName(vm:GetSequence()), vm:GetCycle()
	if not COUPS[seq] then return 0 end
	local w = c < MONTE and c / MONTE or c <= DESCEND and 1 or math.max(0, (FIN - c) / (FIN - DESCEND))
	return w * w * (3 - 2 * w)
end

local function poser()
	local s = weapons.GetStored("weapon_fists")
	if not s or s.KavenPoings then return end
	s.KavenPoings = true
	local origine = s.GetViewModelPosition
	s.GetViewModelPosition = function(self, pos, ang)
		if origine then pos, ang = origine(self, pos, ang) end
		local o = self:GetOwner()
		local vm = IsValid(o) and o:IsPlayer() and o:GetViewModel()
		local w = IsValid(vm) and poids(vm) or 0
		if w <= 0 then return pos, ang end
		return pos - ang:Up() * (BAS * w), ang
	end
end
hook.Add("InitPostEntity", "KvnPoingsManches", function() poser() end)
poser()

