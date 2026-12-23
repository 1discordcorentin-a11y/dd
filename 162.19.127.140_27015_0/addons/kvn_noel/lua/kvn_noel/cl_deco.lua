-- oink.industries
-- lua source: addons/kvn_noel/lua/kvn_noel/cl_deco.lua






local N = KVN_NOEL


local D = N.DecoEtat or {}
N.DecoEtat = D
if D.Liste then
	for _, o in ipairs(D.Liste) do
		if IsValid(o.e) then o.e:Remove() end
	end
end
D.Liste, D.Pose = {}, false
D.Sceaux = {}
N.DecoMesure = N.DecoMesure or {}

local RECHECK_GENE = 10




local function gene(ent)
	if not IsValid(ent) or ent:EntIndex() <= 0 or ent:IsPlayer() or ent:IsWeapon() or ent:IsVehicle() then return false end
	if ent:IsNPC() or (ent.IsNextBot and ent:IsNextBot()) then return true end
	local c = ent:GetClass()
	if string.find(c, "^prop_physics") or string.find(c, "^prop_dynamic") then return true end
	return string.find(c, "npc", 1, true) or string.find(c, "atm", 1, true) or string.find(c, "distrib", 1, true)
		or string.find(c, "vendeur", 1, true) or string.find(c, "pnj", 1, true) or false
end

local function place_libre(o)
	local d = o.d
	if not d.g or d.g <= 0 then return true end
	local g = d.g
	for _, ent in ipairs(ents.FindInBox(d.p - Vector(g, g, -2), d.p + Vector(g, g, d.h or 64))) do
		if gene(ent) then return false end
	end
	return true
end




local function attacher(o)
	local pt = o.d.porte
	for _, ent in ipairs(ents.FindInSphere(pt.o, 6)) do
		if IsValid(ent) and ent:GetClass() == "prop_door_rotating" then
			local lp, la = WorldToLocal(o.d.p, o.d.a, pt.o, pt.a)
			o.e:SetParent(ent)
			o.e:SetLocalPos(lp)
			o.e:SetLocalAngles(la)
			o.attache = ent
			return true
		end
	end
	return false
end


function N.RetirerDeco()
	for _, o in ipairs(D.Liste) do
		if IsValid(o.e) then o.e:Remove() end
	end
	D.Liste = {}
	D.Sceaux = {}
	D.Pose = false
end



function N.PoserDeco(passe)
	passe = passe or N.DecoPasse
	N.RetirerDeco()
	local t0 = SysTime()
	local present, sautes = {}, 0
	for _, d in ipairs(N.Deco or {}) do


		if present[d.m] == nil then present[d.m] = file.Exists(d.m, "GAME") end
		if passe and (d.passe or 1) ~= passe then

		elseif not present[d.m] then
			sautes = sautes + 1
		else
			local e = ClientsideModel(d.m, RENDERGROUP_BOTH)
			if IsValid(e) then
				e:SetPos(d.p)
				e:SetAngles(d.a)
				if d.s and d.s ~= 1 then e:SetModelScale(d.s, 0) end
				e:DrawShadow(false)
				e:SetNoDraw(true)
				D.Liste[#D.Liste + 1] = { e = e, d = d, d2 = d.d * d.d, vu = false, libre = true, prochain = 0,
					centre = e:LocalToWorld(e:OBBCenter()) }
			end
		end
	end
	D.Pose = true
	N.DecoMesure = { ms = (SysTime() - t0) * 1000, poses = #D.Liste, sautes = sautes, vus = 0, caches = 0 }
	MsgN(string.format("[KAVEN] Noël : %d décors posés en %.1f ms (%d sautés faute de contenu)", #D.Liste,
		N.DecoMesure.ms, sautes))
end


local function trier()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	local oeil = lp:EyePos()
	local maintenant = CurTime()
	local vus, caches = 0, 0
	local sceaux = {}
	for _, o in ipairs(D.Liste) do
		local e = o.e
		if IsValid(e) then
			local pres = (o.attache and IsValid(o.attache) and e:GetPos() or o.centre):DistToSqr(oeil) < o.d2
			if pres and o.d.porte and not (o.attache and IsValid(o.attache)) then attacher(o) end
			if pres and maintenant >= o.prochain then
				o.libre = place_libre(o)
				o.prochain = maintenant + RECHECK_GENE
			end
			local vu = pres and o.libre

			if vu ~= o.vu then
				e:SetNoDraw(not vu)
				o.vu = vu
			end
			if vu then
				vus = vus + 1
				if o.d.sceau then sceaux[#sceaux + 1] = o.d.sceau end
			end
			if pres and not o.libre then caches = caches + 1 end
		end
	end
	N.DecoMesure.vus, N.DecoMesure.caches = vus, caches
	D.Sceaux = sceaux
end



local function verifier()
	if N.Pose and not D.Pose then
		N.PoserDeco()
	elseif not N.Pose and D.Pose then
		N.RetirerDeco()
		MsgN("[KAVEN] Noël : déco retirée")
	elseif D.Pose then
		for _, o in ipairs(D.Liste) do
			if not IsValid(o.e) then N.PoserDeco() break end
		end
	end
	if D.Pose then trier() end
end
N.VerifierDeco = verifier






local MAT_MED, MAT_HALO
local BLANC = Color(255, 255, 255, 255)
hook.Add("PostDrawTranslucentRenderables", "kvn_noel_sceau", function(profondeur, ciel)
	local s = D.Sceaux
	if s == nil or s[1] == nil or profondeur or ciel then return end
	MAT_MED = MAT_MED or Material("kaven/noel/deco/medaillon")
	MAT_HALO = MAT_HALO or Material("kaven/noel/deco/medaillon_halo")

	local oeil = EyePos()
	for i = 1, #s do
		local c = s[i]
		local t = c.r * 2
		if c.o:DistToSqr(oeil) > 7000 * 7000 then continue end
		render.SetMaterial(MAT_HALO)
		render.DrawSprite(c.o, t * 2.4, t * 2.4, BLANC)
		render.SetMaterial(MAT_MED)
		render.DrawSprite(c.o, t, t, BLANC)
	end
end)

local function demarrer()
	timer.Create("kvn_noel_deco", 0.5, 0, verifier)
end
hook.Add("InitPostEntity", "kvn_noel_deco", demarrer)
if IsValid(LocalPlayer()) then demarrer() end

