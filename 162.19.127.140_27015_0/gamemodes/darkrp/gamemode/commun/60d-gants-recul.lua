-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/60d-gants-recul.lua
























KAVEN = KAVEN or {}
KAVEN.GantsRecul = KAVEN.GantsRecul or {}
local R = KAVEN.GantsRecul
R.Version = (R.Version or 0) + 1
local VERSION = R.Version


function R.Mult(ply)
	local C = KAVEN.Caisses
	if not (C and C.ReculJoueur and IsValid(ply) and ply:IsPlayer()) then return 1 end
	local pct = C.ReculJoueur(ply) or 0
	if pct <= 0 then return 1 end
	return 1 - math.min(pct, 50) / 100
end

local function envelopper(dessous)
	return function(self, ...)
		local a, b, c = dessous(self, ...)
		if VERSION ~= R.Version then return a, b, c end
		local o = self:GetOwner()
		if IsValid(o) and o:IsPlayer() and self.GetRecoilUp and self.SetRecoilUp and self.GetRecoilSide and self.SetRecoilSide then
			local m = R.Mult(o)
			if m < 1 then
				self:SetRecoilUp(self:GetRecoilUp() * m)
				self:SetRecoilSide(self:GetRecoilSide() * m)
			end
		end
		return a, b, c
	end
end


function R.Poser()
	local base = weapons.GetStored("arc9_base")
	if not (base and isfunction(base.ApplyRecoil)) then return false end
	if R.Posee and R.Posee == base.ApplyRecoil and R.PoseeVersion == VERSION then return true end
	local f = envelopper(base.ApplyRecoil)
	base.ApplyRecoil = f
	R.Posee, R.PoseeVersion = f, VERSION

	for _, e in ipairs(ents.GetAll()) do
		if e.ARC9 and e.IsWeapon and e:IsWeapon() and isfunction(e.ApplyRecoil) then e.ApplyRecoil = f end
	end
	return true
end



hook.Add("InitPostEntity", "kaven_gants_recul", function()
	R.Demarre = true
	R.Poser()
end)
if R.Demarre then R.Poser() end

