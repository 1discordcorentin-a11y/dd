-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/sh_etat.lua









local S = KvnSerflex
local C = S.C

if CLIENT then S.Lies = S.Lies or {} end


function S.De(p)
	if not (IsValid(p) and p:IsPlayer()) then return nil end
	if SERVER then return p.KvnSerflex end
	return S.Lies[p:UserID()]
end

function S.Ligote(p) return S.De(p) ~= nil end


function S.Traine(p)
	if not IsValid(p) then return nil end
	if SERVER then
		local o = p.KvnSerflexTraine
		local e = IsValid(o) and o.KvnSerflex
		if e and e.tire == p then return o end
		return nil
	end
	for id, e in pairs(S.Lies) do
		if e.tire == p then
			local o = Player(id)
			if IsValid(o) then return o end
		end
	end
	return nil
end




local SANS = bit.bnot(bit.bor(IN_JUMP, IN_SPEED))
hook.Add("SetupMove", "KvnSerflex", function(ply, mv)
	local e = S.De(ply)
	if not e or ply:InVehicle() then return end
	mv:SetButtons(bit.band(mv:GetButtons(), SANS))
	mv:SetMaxClientSpeed(C.Vitesse)
	mv:SetMaxSpeed(C.Vitesse)
	local o = mv:GetOrigin()
	local a = e.tire

	local g = S.GesteSur(ply)
	local qui = g and (SERVER and g.autre or g.qui)
	if IsValid(qui) then
		mv:SetForwardSpeed(0)
		mv:SetSideSpeed(0)
		local v = mv:GetVelocity()
		v.x, v.y = v.x * 0.5, v.y * 0.5
		if S.Gestes[g.nom].approche and not e.ancre then
			local d = qui:GetPos() - o
			d.z = 0
			local l = d:Length()
			if l > C.GesteDistance and l < C.TireRayon then
				d:Mul(math.min((l - C.GesteDistance) * 9, 220) / l)
				v.x, v.y = d.x, d.y
			end
		end
		mv:SetVelocity(v)
		return
	end
	if IsValid(a) and not a:InVehicle() then

		local d = a:GetPos() - o
		d.z = 0
		local l = d:Length()
		mv:SetForwardSpeed(0)
		mv:SetSideSpeed(0)
		if l < C.TireRayon then
			local v = mv:GetVelocity()
			if l > C.TireDistance then
				d:Mul(math.min((l - C.TireDistance) * C.TireGain, C.TireMax) / l)
				v.x, v.y = d.x, d.y
			else
				v.x, v.y = v.x * 0.6, v.y * 0.6
			end
			mv:SetVelocity(v)
		end
		return
	end
	if e.ancre then

		local d = o - e.ancre
		d.z = 0
		local l = d:Length()
		if l > C.Corde then
			d:Mul(1 / l)
			local v = mv:GetVelocity()
			local sort = v.x * d.x + v.y * d.y
			if sort > 0 then v.x, v.y = v.x - d.x * sort, v.y - d.y * sort end
			local tire = math.min((l - C.Corde) * 8, 170)
			v.x, v.y = v.x - d.x * tire, v.y - d.y * tire
			mv:SetVelocity(v)
		end
	end
end)



hook.Add("SetupMove", "KvnSerflex_Ligote", function(ply, mv)
	local w = ply:GetActiveWeapon()
	if not IsValid(w) or w:GetClass() ~= S.Arme or not w.GetCible then return end
	local c = w:GetCible()
	if not IsValid(c) then return end
	local d = c:GetPos() - mv:GetOrigin()
	d.z = 0
	local l = d:Length()
	mv:SetButtons(bit.band(mv:GetButtons(), SANS))
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
	local v = mv:GetVelocity()
	local ecart = l - C.GesteDistance
	if l > 1 and math.abs(ecart) > 2 then
		d:Mul(math.Clamp(ecart * 10, -90, CurTime() - w:GetDebut() < 0.4 and 260 or 165) / l)
		v.x, v.y = d.x, d.y
	else
		v.x, v.y = v.x * 0.5, v.y * 0.5
	end
	mv:SetVelocity(v)
end)


hook.Add("PlayerSwitchWeapon", "KvnSerflex", function(ply, _, nouvelle)
	if not S.De(ply) then return end
	if IsValid(nouvelle) and nouvelle:GetClass() == S.ArmeLie then return end
	return true
end)

