-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/62b-munitions-infinies.lua


























KAVEN.Munitions = KAVEN.Munitions or {}
local M = KAVEN.Munitions
local V = KAVEN.VIP

M.Module = "munitions_infinies"

M.Exclues = { grenade = true, rpg_round = true, smg1_grenade = true, ar2altfire = true, slam = true }



function M.A(ply)
	if not (IsValid(ply) and ply:IsPlayer()) then return false end
	local t = SysTime()
	if ply.KvnMunT and t < ply.KvnMunT then return ply.KvnMunV end
	ply.KvnMunT = t + 1
	ply.KvnMunV = V and V.A and V.A(ply, M.Module) == true or false
	return ply.KvnMunV
end


M.Classes = M.Classes or {}
function M.Eligible(w)
	local classe = w:GetClass()
	local e = M.Classes[classe]
	if e == nil then
		local munition = isstring(w.Ammo) and string.lower(w.Ammo) or ""
		e = munition ~= "" and not M.Exclues[munition] and not w.Throwable and not w.PrimaryBash and not w.Disposable
			and not w.ShootEnt
		M.Classes[classe] = e
	end
	return e
end


function M.Pour(w)
	if w.GetUBGL and w:GetUBGL() then return false end
	if not M.Eligible(w) then return false end
	return M.A(w:GetOwner())
end





local function envelopper(t)
	if t.KvnMunitions or not isfunction(t.GetInfiniteAmmo) then return false end
	local avant = t.GetInfiniteAmmo
	t.KvnMunitions = true
	t.GetInfiniteAmmo = function(self, ...)
		return avant(self, ...) or M.Pour(self)
	end
	return true
end


function M.Poser()
	local base = weapons.GetStored("arc9_base")
	if not base then return 0 end
	local n = envelopper(base) and 1 or 0

	for _, s in ipairs(weapons.GetList()) do
		local st = s.ClassName and weapons.GetStored(s.ClassName)
		if st and rawget(st, "GetInfiniteAmmo") and envelopper(st) then n = n + 1 end
	end

	for _, w in ipairs(ents.GetAll()) do
		if w.ARC9 and w:IsWeapon() and envelopper(w) then n = n + 1 end
	end
	return n
end
hook.Add("InitPostEntity", "kaven_munitions", function() M.Poser() end)

if GAMEMODE then M.Poser() end

hook.Add("OnEntityCreated", "kaven_munitions", function(e)
	if not (IsValid(e) and e:IsWeapon()) then return end
	timer.Simple(0, function() if IsValid(e) and e.ARC9 then envelopper(e) end end)
end)



if CLIENT then
	M.Prochaine = 0
	M.Ecart = 12



	hook.Add("KeyPress", "kaven_munitions", function(ply, touche)
		if touche ~= IN_ATTACK and touche ~= IN_RELOAD then return end
		if ply ~= LocalPlayer() or not IsFirstTimePredicted() or RealTime() < M.Prochaine then return end
		local w = ply:GetActiveWeapon()
		if not (IsValid(w) and w.ARC9 and isfunction(w.GetInfiniteAmmo)) or w:GetInfiniteAmmo() or not M.Eligible(w) then return end
		if (w.GetUBGL and w:GetUBGL()) or w:Clip1() > 0 then return end
		local munition = w:GetPrimaryAmmoType()
		if munition < 0 or ply:GetAmmoCount(munition) > 0 then return end
		M.Prochaine = RealTime() + M.Ecart
		local B = KAVEN.Boutique
		if B and B.ProposerLocal then
			B.ProposerLocal("Plus de balles ? Avec les munitions infinies, ta réserve ne se vide plus jamais. À toi pour toujours.",
				{ M.Module }, "prop:munitions")
		end
	end)
end

