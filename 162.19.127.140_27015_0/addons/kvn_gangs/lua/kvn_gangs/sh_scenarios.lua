-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/sh_scenarios.lua

















KvnGangs = KvnGangs or {}
local G = KvnGangs
G.Scenarios = G.Scenarios or {}
G.Scn = G.Scn or {}
local S = G.Scn



S.CLASSES = {
	kvn_casse_remorque = "remorque", kvn_casse_coffre = "coffre", kvn_casse_largage = "largage",
	kvn_casse_planque = "planque", kvn_casse_trappe = "planque",
}


function S.Scenario(ent)
	return IsValid(ent) and S.CLASSES[ent:GetClass()] or nil
end



S.DUREES = {
	perceuse = 2,
	relance = 0,
	forcer = 1.5,
	pousser = 3,
	trappe = 1,
}
S.COUPS = 3

function S.DureeReprise()
	local C = G.Config and G.Config.Casse
	return C and C.Reprise or 3
end






function S.Hasard(graine)
	local x = math.floor(math.abs(tonumber(graine) or 1)) % 2147483646 + 1
	return function(a, b)
		x = (x * 48271) % 2147483647
		local f = (x - 1) / 2147483646
		if a == nil then return f end
		if b == nil then return math.floor(f * a) + 1 end
		return math.floor(f * (b - a + 1)) + a
	end
end


function S.Entre(h, a, b) return a + (b - a) * h() end



S.Geo = S.Geo or {}




S.Geo.remorque = {
	conteneur = "models/props_wasteland/cargo_container01b.mdl",

	cmin = Vector(-64.3, -190.1, -60.3), cmax = Vector(63.7, 195.9, 67.7),
	sol = -118.3,
	bout = -190.1,



	centreLieu = -260.1,

	cadenas = Vector(12.6, -196.2, -13),
	cadenasRayon = 9,
	impacts = 4,


	camions = {
		{ modele = "models/tdmcars/trucks/scania_4x2_nojiggle.mdl", y = 209.9, dos = 6, avant = 106.7, demi = 58.6,
			haut = 158.3, groupes = { [7] = 2, [9] = 2 } },
		{ modele = "models/tdmcars/trucks/vol_fh1612_short.mdl", y = 182.9, dos = 33, avant = 118.3, demi = 55.7,
			haut = 128.8, groupes = { [6] = 3, [8] = 2 } },
	},
	caisses = 8,
}


function S.VarianteRemorque(graine)
	local R = S.Geo.remorque
	local h = S.Hasard(graine)
	local v = { camion = h(#R.camions), peau = h(16) - 1, conteneur = h(3) - 1, groupes = {}, caisses = {} }
	for i, n in pairs(R.camions[v.camion].groupes) do v.groupes[i] = h(n) - 1 end
	for i = 1, R.caisses do
		v.caisses[i] = { peau = h(2) - 1, lacet = S.Entre(h, -14, 14), dx = S.Entre(h, -7, 7), dy = S.Entre(h, -6, 6) }
	end
	v.h = h
	return v
end




function S.BoitesRemorque(graine)
	local R = S.Geo.remorque
	local c = R.camions[S.VarianteRemorque(graine).camion]
	local sol = R.sol
	local l = {
		{ Vector(-64, -190, -60.3), Vector(64, 196, 67.7) },
		{ Vector(-48, -186, sol + 6), Vector(48, 194, -60.3) },
		{ Vector(-c.demi + 2, c.y + c.dos - 2, sol + 4), Vector(c.demi - 2, c.y + c.avant, sol + c.haut) },
		{ Vector(-44, 194, sol + 6), Vector(44, c.y + c.dos - 2, -64) },
		{ R.cadenas + Vector(-3.5, -3.6, -7), R.cadenas + Vector(3.5, 6.0, 6.5) },
	}
	local sortie = {}
	for i, b in ipairs(l) do
		local a, z = b[1], b[2]
		sortie[i] = {
			Vector(a.x, a.y, a.z), Vector(z.x, a.y, a.z), Vector(a.x, z.y, a.z), Vector(z.x, z.y, a.z),
			Vector(a.x, a.y, z.z), Vector(z.x, a.y, z.z), Vector(a.x, z.y, z.z), Vector(z.x, z.y, z.z),
		}
	end
	return sortie
end






S.Geo.coffre = {
	modele = "models/sterling/ubs_safe.mdl",
	echelle = 0.75,
	mins = Vector(-16.2, -25.6, -53.5) * 0.75, maxs = Vector(27.1, 26.2, 53.5) * 0.75,
	porte = 27.1 * 0.75,
	perceuse = Vector(27.1 * 0.75, 4, -12),
	etageres = { -41.7 * 0.75, 0.7 * 0.75 },
}


S.Geo.largage = {
	modele = "models/items/ammocrate_smg1.mdl",
	echelle = 1.35,
	mins = Vector(-16.3, -28.3, -16.0) * 1.35, maxs = Vector(17.0, 28.3, 17.8) * 1.35,
	hauteurMax = 2600,
	vitesse = 115,
	decalageMin = 40, decalageMax = 140,
	sacs = 3, liasses = 6,
}


S.Geo.planque = {

	etageres = {
		{ modele = "models/props/cs_office/shelves_metal.mdl", ymin = -32.2, ymax = 32.3, xmin = -14.6, xmax = 14.3, haut = 79.5, metal = true },
		{ modele = "models/props/cs_office/shelves_metal1.mdl", ymin = -32.2, ymax = 32.8, xmin = -19.3, xmax = 14.3, haut = 89.5, metal = true, peaux = 2 },
		{ modele = "models/props/cs_office/shelves_metal2.mdl", ymin = -34.1, ymax = 32.6, xmin = -15.0, xmax = 14.3, haut = 89.6, metal = true, peaux = 2 },
		{ modele = "models/props/cs_office/shelves_metal3.mdl", ymin = -33.5, ymax = 32.3, xmin = -19.8, xmax = 14.3, haut = 89.8, metal = true, peaux = 2 },
		{ modele = "models/props/cs_militia/shelves_wood.mdl", ymin = -64.4, ymax = 64.5, xmin = -16.7, xmax = 16.7, haut = 94.2 },
	},
	trappe = { p = 24, l = 44, fond = 30 },
	marge = 8,
	glisse = 3.6,
	sacs = 2, liasses = 7,
}


function S.VariantePlanque(graine)
	local P = S.Geo.planque
	local h = S.Hasard(graine)
	local e = h(#P.etageres)
	local v = { etagere = e, peau = (P.etageres[e].peaux and h(P.etageres[e].peaux) - 1) or 0, cote = h(2) == 1 and 1 or -1 }
	v.h = h
	return v
end


function S.Glissade(e)
	local P = S.Geo.planque
	return (e.ymax - e.ymin) / 2 + P.trappe.l / 2 + P.marge
end







G.ScenariosInfo = {
	remorque = {
		fantome = { modele = S.Geo.remorque.conteneur, decalage = Vector(-260.1, 0, 118.3), angle = Angle(0, 90, 0) },
		empreinte = { mins = Vector(-580, -100, 0), maxs = Vector(112, 100, 190) },
	},
	coffre = {
		fantome = { modele = S.Geo.coffre.modele, decalage = Vector(0, 0, 53.5 * 0.75), angle = Angle(0, 0, 0), echelle = 0.75 },
		empreinte = { mins = Vector(-13, -20, 0), maxs = Vector(60, 21, 82) },
	},
	largage = {
		fantome = { modele = S.Geo.largage.modele, decalage = Vector(0, 0, 16.0 * 1.35), angle = Angle(0, 0, 0), echelle = 1.35 },
		empreinte = { mins = Vector(-170, -170, 0), maxs = Vector(170, 170, 160) },
	},
	planque = {
		fantome = { modele = S.Geo.planque.etageres[1].modele, decalage = Vector(0, 0, 0), angle = Angle(0, 180, 0) },
		empreinte = { mins = Vector(-16, -100, 0), maxs = Vector(60, 100, 96) },
	},
}







local function nous(ent) return IsValid(ent) and S.CLASSES[ent:GetClass()] ~= nil end
S.EstObjet = nous

hook.Add("PhysgunPickup", "KvnGangs_Scenarios", function(_, ent) if nous(ent) then return false end end)
hook.Add("CanTool", "KvnGangs_Scenarios", function(_, tr) if tr and nous(tr.Entity) then return false end end)
hook.Add("CanProperty", "KvnGangs_Scenarios", function(_, _, ent) if nous(ent) then return false end end)
hook.Add("GravGunPickupAllowed", "KvnGangs_Scenarios", function(_, ent) if nous(ent) then return false end end)
hook.Add("GravGunPunt", "KvnGangs_Scenarios", function(_, ent) if nous(ent) then return false end end)
hook.Add("AllowPlayerPickup", "KvnGangs_Scenarios", function(_, ent) if nous(ent) then return false end end)
hook.Add("CanPlayerUnfreeze", "KvnGangs_Scenarios", function(_, ent) if nous(ent) then return false end end)
hook.Add("canPocket", "KvnGangs_Scenarios", function(_, ent) if nous(ent) then return false, "Impossible." end end)

if CLIENT then return end



local K = function() return G.Casse end


function S.Repere(k)
	local l = k.lieu
	local a = l.ang or Angle()
	return Vector(l.pos), Angle(0, a.y, 0)
end


function S.Monde(pos, ang, x, y, z)
	return (LocalToWorld(Vector(x, y, z), angle_zero, pos, ang))
end

local function trait(a, b)
	return util.TraceLine({ start = a, endpos = b, mask = MASK_SOLID_BRUSHONLY })
end





function S.PlaceLibre(pos, ang, mins, maxs, sol, sansSol)
	local function P(x, y, z) return S.Monde(pos, ang, x, y, z) end
	local z0, z1 = mins.z + 8, maxs.z - 2
	for _, z in ipairs({ z0, (z0 + z1) / 2, z1 }) do
		local a, b, c, d = P(mins.x, mins.y, z), P(maxs.x, mins.y, z), P(maxs.x, maxs.y, z), P(mins.x, maxs.y, z)
		for _, s in ipairs({ { a, b }, { b, c }, { c, d }, { d, a }, { a, c }, { b, d } }) do
			local tr = trait(s[1], s[2])
			if tr.Hit or tr.StartSolid then return false, "un mur ou un pilier traverse la place" end
		end
	end
	for i = 0, 2 do
		for j = 0, 2 do
			local x, y = Lerp(i / 2, mins.x + 2, maxs.x - 2), Lerp(j / 2, mins.y + 2, maxs.y - 2)
			local tr = trait(P(x, y, z1), P(x, y, z0))
			if tr.Hit or tr.StartSolid then return false, "un obstacle dans la place (plafond bas, poutre)" end
		end
	end
	if sansSol then return true end
	sol = sol or 16
	for _, c in ipairs({ { mins.x + 4, mins.y + 4 }, { maxs.x - 4, mins.y + 4 }, { maxs.x - 4, maxs.y - 4 }, { mins.x + 4, maxs.y - 4 }, { (mins.x + maxs.x) / 2, (mins.y + maxs.y) / 2 } }) do
		local tr = trait(P(c[1], c[2], mins.z + 20), P(c[1], c[2], mins.z - sol))
		if not tr.Hit then return false, "pas de sol plat sous la place" end
	end
	return true
end


function S.Sol(p, haut, bas)
	local tr = trait(p + Vector(0, 0, haut or 40), p - Vector(0, 0, bas or 80))
	if tr.Hit and not tr.StartSolid and tr.HitNormal.z > 0.6 then return tr.HitPos end
	return nil
end

local PIEDS = Vector(0, 0, 2)


function S.Degager(pos, ang, mins, maxs)


	local M = K()
	local k = M and M.Courant and M.Courant()
	local concerne = k and M.AuCasse or nil
	for _, p in ipairs(player.GetAll()) do
		if p:Alive() and not p:InVehicle() and (not concerne or concerne(k, p)) then
			local l = WorldToLocal(p:GetPos(), angle_zero, pos, ang)
			if l.x > mins.x - 17 and l.x < maxs.x + 17 and l.y > mins.y - 17 and l.y < maxs.y + 17
				and l.z > mins.z - 70 and l.z < maxs.z + 4 then
				local essais = {
					{ maxs.x + 22, l.y, math.abs(maxs.x - l.x) }, { mins.x - 22, l.y, math.abs(l.x - mins.x) },
					{ l.x, maxs.y + 22, math.abs(maxs.y - l.y) }, { l.x, mins.y - 22, math.abs(l.y - mins.y) },
				}
				table.sort(essais, function(a, b) return a[3] < b[3] end)
				local pmin, pmax = p:OBBMins(), p:OBBMaxs()
				for _, e in ipairs(essais) do
					local w = S.Monde(pos, ang, e[1], e[2], math.max(l.z, mins.z))
					local sol = S.Sol(w, 40, 90) or w
					local tr = util.TraceHull({ start = sol + PIEDS, endpos = sol + PIEDS, mins = pmin, maxs = pmax,
						mask = MASK_PLAYERSOLID, filter = p })
					if not tr.Hit and not tr.StartSolid then
						p:SetPos(sol + PIEDS)
						break
					end
				end
			end
		end
	end
end




function S.Creer(k, classe, pos, ang, nw)
	local e = ents.Create(classe)
	if not IsValid(e) then return nil end
	e:SetPos(pos)
	e:SetAngles(ang)
	e:SetNW2Int("Graine", math.floor(tonumber(k.graine) or 1))
	nw = nw or {}
	for cle, v in pairs(nw.Int or {}) do e:SetNW2Int(cle, v) end
	for cle, v in pairs(nw.Float or {}) do e:SetNW2Float(cle, v) end
	for cle, v in pairs(nw.Vector or {}) do e:SetNW2Vector(cle, v) end
	e:Spawn()
	e:Activate()
	k.ents = k.ents or {}
	k.ents[#k.ents + 1] = e


	local ok, err = pcall(hook.Run, "KvnGangs_EntiteCasse", k, e)
	if not ok then ErrorNoHalt("[Kaven Gangs] KvnGangs_EntiteCasse : " .. tostring(err) .. "\n") end
	return e
end


function S.RetirerTout(k)
	for _, e in ipairs(k.ents or {}) do
		if IsValid(e) then e:Remove() end
	end
	k.ents = {}
end


function S.CasseDe(ent)
	local M = K()
	local k = M and M.Courant and M.Courant()
	if not k or not k.ents then return nil end
	for _, e in ipairs(k.ents) do
		if e == ent then return k end
	end
	return nil
end


function S.Participant(ply)
	local M = K()
	if not (M and M.EstParticipant) then return false end
	local ok, orga = M.EstParticipant(ply)
	return ok == true, orga
end

function S.DansZone(ply)
	local M = K()
	return M ~= nil and M.DansZone ~= nil and M.DansZone(ply) == true
end



function S.Proche(ply)
	local M = K()
	if M and M.Proche then return M.Proche(ply, 2) == true end
	return S.DansZone(ply)
end

local erreurs = setmetatable({}, { __mode = "k" })

function S.Essayer(quoi, ply, ent)
	local M = K()
	local f = M and M[quoi]
	if not f then return false end
	local ok, raison = f(ply, ent)
	if ok then return true end
	if raison and (erreurs[ply] or 0) < CurTime() then
		erreurs[ply] = CurTime() + 3
		G.Notifier(ply, "erreur", raison)
	end
	return false
end


function S.Refuser(ply, texte)
	if (erreurs[ply] or 0) >= CurTime() then return end
	erreurs[ply] = CurTime() + 3
	G.Notifier(ply, "attention", texte)
end













local TROU = 0.25
local PORTEE_E = 120
local presse = setmetatable({}, { __mode = "k" })

hook.Add("KeyPress", "KvnGangs_ScnAppui", function(ply, touche)
	if touche == IN_USE then presse[ply] = CurTime() end
end)



hook.Add("FindUseEntity", "KvnGangs_ScnPortee", function(ply, defaut)
	local M = K()
	local k = M and M.Courant and M.Courant()
	if not k or not k.ents or #k.ents == 0 then return end
	if IsValid(defaut) and S.Scenario(defaut) then return end
	local oeil = ply:EyePos()
	local tr = util.TraceLine({ start = oeil, endpos = oeil + ply:GetAimVector() * PORTEE_E, filter = ply, mask = MASK_SOLID })
	local e = tr.Entity
	if IsValid(e) and S.Scenario(e) and S.CasseDe(e) then return e end
end)


function S.Appui(ent, ply, cle, duree)
	local t = CurTime()
	local l = ent.kvnAppuis
	if not l then l = setmetatable({}, { __mode = "k" }) ent.kvnAppuis = l end
	local a = l[ply]
	if not a or a.cle ~= cle or t - a.dernier > TROU or (presse[ply] or 0) > a.debut then
		a = { cle = cle, debut = t, dernier = t, fait = false }
		l[ply] = a
	end
	a.dernier = t
	if a.fait then return false end
	if t - a.debut >= duree then
		a.fait = true
		return true
	end
	return false
end


function S.Valide(ply, ent, portee)
	return IsValid(ply) and ply:IsPlayer() and ply:Alive() and not ply:InVehicle()
		and ply:EyePos():DistToSqr(ent:NearestPoint(ply:EyePos())) <= (portee or PORTEE_E) ^ 2
end


function S.PointVise(ply, ent)
	local tr = ply:GetEyeTrace()
	if tr.Entity ~= ent then return nil end
	return ent:WorldToLocal(tr.HitPos)
end

local MALLETTE_MIN, MALLETTE_MAX = Vector(-13, -13, 0), Vector(13, 13, 16)


function S.PlacesButin(pos, ang, points, secours)
	local sortie = {}
	local function essayer(w)
		local sol = S.Sol(w, 50, 120)
		if not sol then return false end
		local p = sol + Vector(0, 0, 6)
		local tr = util.TraceHull({ start = p, endpos = p, mins = MALLETTE_MIN, maxs = MALLETTE_MAX, mask = MASK_SOLID })
		if tr.Hit or tr.StartSolid then return false end
		for _, s in ipairs(sortie) do
			if s.pos:DistToSqr(p) < 26 * 26 then return false end
		end
		sortie[#sortie + 1] = { pos = p, ang = Angle(0, ang.y + math.random(-35, 35), 0) }
		return true
	end
	for _, pt in ipairs(points) do
		if #sortie >= 5 then break end
		essayer(S.Monde(pos, ang, pt[1], pt[2], pt[3] or 8))
	end
	secours = secours or pos
	local tour = 0
	while #sortie < 5 and tour < 48 do
		tour = tour + 1
		local r = 60 + 30 * math.floor(tour / 12)
		local a = math.rad(tour * 30)
		essayer(secours + Vector(math.cos(a) * r, math.sin(a) * r, 12))
	end
	while #sortie < 5 do
		sortie[#sortie + 1] = { pos = secours + Vector(0, 0, 16 + 18 * #sortie), ang = Angle(0, ang.y, 0) }
	end
	return sortie
end


function S.Console(texte)
	MsgC(Color(240, 106, 90), "[Kaven Gangs] ", Color(230, 240, 238), texte .. "\n")
end

