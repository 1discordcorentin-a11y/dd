-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_microondes.lua




















local M = KvnCosm.Microondes
local CL = KvnCosm.Client
local Pe = KvnCosm.Peau


local D = {
	cavite = { -1.675, -5.704, -5.656, 6.764, 5.746, 4.976 },
	afficheur = { 5.644, -7.152, -8.409, 0.000, -1.000, 0.000, 1.000, 0.000, 0.000, 1.647, 1.080 },
	lampe = { 5.603, 2.896, -5.244 },
}




local R = {
	air = 0.3,
	k = { 0.85, 1.35 },
	duree = 2.6,
	tours = 1,
	lumiere = { 255, 190, 105 },
	lumiereTaille = 70,
	lumiereEclat = 2.2,
	distanceSon = 1000,
	distanceAfficheur = 400,
	distanceLumiere = 1200,
	segment = Color(90, 255, 140),
	etincelles = 0.22,


	porteY = -6.0, porteZ = -6.9, charniere = { -6.4, 6.6 }, porteAngle = -105, porteDuree = 0.35,
}
M.Reglages = R
local VERSION = 2
local FICHIER = "kvn_cosm/microondes_ajuste.json"
local sqrt, max, min, floor, sin, cos = math.sqrt, math.max, math.min, math.floor, math.sin, math.cos
local Clamp = math.Clamp




local function mesurer(mdl, corps, tete)
	local L = Pe.Os(mdl, corps, tete)
	if not L then return nil end
	local x0, y0, z0, x1, y1, z1 = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	local n = 0
	for i = 1, #L, 4 do
		if L[i + 3] >= 0.5 then
			local x, y, z = L[i], L[i + 1], L[i + 2]
			if x < x0 then x0 = x end
			if x > x1 then x1 = x end
			if y < y0 then y0 = y end
			if y > y1 then y1 = y end
			if z < z0 then z0 = z end
			if z > z1 then z1 = z end
			n = n + 1
		end
		if i % 400 == 1 then Pe.Pause() end
	end
	if n < 20 then return nil end
	local r = function(v) return floor(v * 100 + 0.5) / 100 end
	return { r(x0), r(y0), r(z0), r(x1), r(y1), r(z1) }
end
M.Mesurer = mesurer






local places = setmetatable({}, { __mode = "k" })
local function place(b)
	local p = places[b]
	if p then return p end
	local c = D.cavite
	local a = R.air * 2
	local k = max((b[4] + R.air) / c[4], (b[5] - b[2] + a) / (c[5] - c[2]), (b[6] - b[3] + a) / (c[6] - c[3]))
	k = Clamp(k, R.k[1], R.k[2])
	p = { k, 0, (b[2] + b[5]) / 2 - k * (c[2] + c[5]) / 2, (b[3] + b[6]) / 2 - k * (c[3] + c[6]) / 2 }
	places[b] = p
	return p
end
M.Place = place



local TABLE
local ATTENTE = "attente"
local ajustes = {}
M.Ajustes = ajustes
do
	local t = file.Exists(FICHIER, "DATA") and util.JSONToTable(file.Read(FICHIER, "DATA") or "")
	if t and t.version == VERSION and type(t.liste) == "table" then
		for c, a in pairs(t.liste) do ajustes[c] = a end
	end
end
local function sauver()
	local liste = {}
	for c, a in pairs(ajustes) do if type(a) == "table" then liste[c] = a end end
	file.CreateDir("kvn_cosm")
	file.Write(FICHIER, util.TableToJSON({ version = VERSION, liste = liste }))
end



local tailles = {}
local function cle(ent, e)
	local mdl = ent:GetModel()
	local t = RealTime()
	if e.mdl == mdl and t < (e.tcle or 0) then return e.cle end
	e.mdl, e.tcle = mdl, t + 2
	local tete = mdl and ent:LookupBone("ValveBiped.Bip01_Head1")
	if not tete then e.cle = false return false end
	e.tete = tete
	e.corps = Pe.Corps(ent)
	local taille = tailles[mdl]
	if not taille then
		taille = file.Size(mdl, "GAME") or 0
		tailles[mdl] = taille
	end
	e.cle = mdl:lower() .. "|" .. e.corps .. "|" .. taille
	e.cleTable = mdl:lower() .. "|" .. e.corps
	return e.cle
end

local function ajustement(e)
	local a = ajustes[e.cle]
	if a ~= nil then return a end
	a = TABLE[e.cleTable]
	if a then ajustes[e.cle] = a return a end
	ajustes[e.cle] = ATTENTE
	local c, mdl, corps, tete = e.cle, e.mdl, e.corps, e.tete
	Pe.Executer(function() return mesurer(mdl, corps, tete) end, function(res)
		ajustes[c] = res or false
		if res then sauver() end
	end, "microondes " .. c)
	return ATTENTE
end




if M.ModeleCS and IsValid(M.ModeleCS) then M.ModeleCS:Remove() end
local MD, IDX_INTERIEUR
local function modele()
	if IsValid(MD) then return MD end
	if M.absent and RealTime() < M.absent then return nil end
	if not file.Exists(M.Modele, "GAME") then M.absent = RealTime() + 30 return nil end
	MD = ClientsideModel(M.Modele, RENDERGROUP_BOTH)
	if not IsValid(MD) then return nil end
	MD:SetNoDraw(true)
	M.ModeleCS = MD
	IDX_INTERIEUR = nil
	for i, m in ipairs(MD:GetMaterials() or {}) do
		if m:find("interieur", 1, true) then IDX_INTERIEUR = i - 1 end
	end
	return MD
end



local tournees = setmetatable({}, { __mode = "k" })
local ANG0 = Angle(0, 0, 0)
local function poserTour(ent, os, a)
	local l = tournees[ent]

	local cur = ent:GetManipulateBoneAngles(os)
	if cur ~= (l and l.ang or ANG0) then
		tournees[ent] = nil
		return false
	end
	local ang = Angle(0, 0, a)
	ent:ManipulateBoneAngles(os, ang)
	tournees[ent] = { os = os, ang = ang, vu = RealTime() }
	return true
end
local function rendreTete(ent)
	local l = tournees[ent]
	if not l then return end
	if IsValid(ent) and ent:GetManipulateBoneAngles(l.os) == l.ang then ent:ManipulateBoneAngles(l.os, ANG0) end
	tournees[ent] = nil
end

timer.Create("KvnCosm_MicroondesTete", 0.25, 0, function()
	local t = RealTime()
	for ent, l in pairs(tournees) do
		if not IsValid(ent) or t - (l.vu or 0) > 0.4 or not KvnCosm.Porte(ent, "microondes") then rendreTete(ent) end
	end
end)




local SEG = {
	["0"] = "abcdef", ["1"] = "bc", ["2"] = "abged", ["3"] = "abgcd", ["4"] = "fgbc", ["5"] = "afgcd",
	["6"] = "afgedc", ["7"] = "abc", ["8"] = "abcdefg", ["9"] = "abcdfg",
}
local function chiffre(ch, x, w, h, ep)
	local s = SEG[ch]
	if not s then return end
	local m = h / 2
	for i = 1, #s do
		local g = s:sub(i, i)
		if g == "a" then surface.DrawRect(x + ep, 0, w - 2 * ep, ep)
		elseif g == "b" then surface.DrawRect(x + w - ep, ep, ep, m - ep)
		elseif g == "c" then surface.DrawRect(x + w - ep, m, ep, m - ep)
		elseif g == "d" then surface.DrawRect(x + ep, h - ep, w - 2 * ep, ep)
		elseif g == "e" then surface.DrawRect(x, m, ep, m - ep)
		elseif g == "f" then surface.DrawRect(x, ep, ep, m - ep)
		elseif g == "g" then surface.DrawRect(x + ep, m - ep / 2, w - 2 * ep, ep) end
	end
end

local function texte(t4, deuxPoints)
	local w, h, ep, pas = 18, 36, 4, 23
	local x = 2
	for i = 1, 4 do
		chiffre(t4:sub(i, i), x, w, h, ep)
		x = x + pas
		if i == 2 then
			if deuxPoints then
				surface.DrawRect(x - 1, 9, ep, ep)
				surface.DrawRect(x - 1, h - 13, ep, ep)
			end
			x = x + 7
		end
	end
end

local AF_ANG = Angle()

local function afficheur(og, X, Y, Z, tx, ty, tz, ks, e, t)
	local a = D.afficheur
	local function monde(x, y, z) return Vector(X.x * x + Y.x * y + Z.x * z, X.y * x + Y.y * y + Z.y * z, X.z * x + Y.z * y + Z.z * z) end
	local P = og + monde(tx + ks * a[1], ty + ks * a[2], tz + ks * a[3])
	local N = monde(a[4], a[5], a[6])
	local H = monde(a[7], a[8], a[9])

	local droite = H:Cross(N)
	AF_ANG:Set(droite:AngleEx(N))
	local ech = min(a[10] * ks / 104, a[11] * ks / 40)
	local origine = P + N * 0.03 - droite * (51 * ech) + H * (18 * ech)
	local txt, dp
	if e.t0 and t - e.t0 < R.duree then
		txt, dp = string.format("00%02d", math.ceil(R.duree - (t - e.t0))), true
	else
		txt, dp = os.date("%H%M"), (floor(CurTime() * 2) % 2) == 0
	end
	cam.Start3D2D(origine, AF_ANG, ech)
		surface.SetDrawColor(R.segment)
		texte(txt, dp)
	cam.End3D2D()
end



local POS, ANG = Vector(), Angle()



local function dessinerOuvert(md, X, Y, Z, ks, u)
	local avant = render.EnableClipping(true)
	local pY = POS + Y * (R.porteY * ks)
	local pZ = POS + Z * (R.porteZ * ks)

	render.PushCustomClipPlane(Y, Y:Dot(pY))
	md:DrawModel()
	render.PopCustomClipPlane()

	local mY, mZ = -Y, -Z
	render.PushCustomClipPlane(mY, mY:Dot(pY))
	render.PushCustomClipPlane(mZ, mZ:Dot(pZ))
	md:DrawModel()
	render.PopCustomClipPlane()
	render.PopCustomClipPlane()

	local e_ = u < 1 and (1 - (1 - u) ^ 3) or 1
	local th = math.rad(R.porteAngle * e_ + (u >= 1 and 0 or 0))
	local c, s = math.cos(th), math.sin(th)
	local Y2, Z2 = Y * c + Z * s, Z * c - Y * s
	local H = POS + Y * (R.charniere[1] * ks) + Z * (R.charniere[2] * ks)
	local d = POS - H
	local P2 = H + X * d:Dot(X) + Y2 * d:Dot(Y) + Z2 * d:Dot(Z)
	local mm = Matrix()
	mm:SetForward(X) mm:SetRight(-Y2) mm:SetUp(Z2)
	md:SetPos(P2) md:SetAngles(mm:GetAngles())
	md:InvalidateBoneCache() md:SetupBones()
	local qY, qZ = P2 + Y2 * (R.porteY * ks), P2 + Z2 * (R.porteZ * ks)
	local mY2 = -Y2
	render.PushCustomClipPlane(mY2, mY2:Dot(qY))
	render.PushCustomClipPlane(Z2, Z2:Dot(qZ))
	md:DrawModel()
	render.PopCustomClipPlane()
	render.PopCustomClipPlane()
	md:SetPos(POS) md:SetAngles(ANG)
	render.EnableClipping(avant)
end

local function dessinerMicroondes(ent, e, joueur, mort)
	local c = cle(ent, e)
	if not c then return end
	local b = ajustement(e)
	if type(b) ~= "table" then return end
	local a = place(b)
	local md = modele()
	if not md then return end
	local t = RealTime()
	local o = EyePos()
	local p = ent:GetPos()
	local d2 = (o.x - p.x) ^ 2 + (o.y - p.y) ^ 2 + (o.z - p.z) ^ 2

	if joueur then
		local h = ent:Health() + ent:Armor()

		if e.hp and h < e.hp and (ent:Health() > 0 or ent.KvnMannequin) and not (e.t0 and t - e.t0 < R.duree + 0.15) then
			e.t0, e.ding = t, false
			if d2 < R.distanceSon ^ 2 then ent:EmitSound(M.SonBourdon, 68, 100, 0.75) end
		end
		e.hp = h
	end
	if mort and not e.dingMort then
		e.dingMort = true
		e.porteT = t + 0.25
		if d2 < R.distanceSon ^ 2 then
			ent:EmitSound(M.SonDing, 75, 96, 1)
			timer.Simple(0.25, function() if IsValid(ent) then ent:EmitSound("buttons/latchunlocked2.wav", 70, 115, 0.8) end end)
		end
	end
	local marche = e.t0 and t - e.t0 < R.duree
	if e.t0 and not marche and not e.ding then
		e.ding = true
		if joueur and d2 < R.distanceSon ^ 2 then ent:EmitSound(M.SonDing, 75, 100, 1) end
	end

	local tour = 0
	if joueur then
		if marche then
			local u = (t - e.t0) / R.duree
			u = u * u * (3 - 2 * u)
			tour = 360 * R.tours * u
			if not poserTour(ent, e.tete, tour) then tour = 0 end
		elseif tournees[ent] then
			rendreTete(ent)
		end
		if tournees[ent] then tournees[ent].vu = t end
	end
	local m = ent:GetBoneMatrix(e.tete)
	if not m then return end



	local pb = ent:GetBoneParent(e.tete)
	local mc = pb and pb >= 0 and ent:GetBoneMatrix(pb)
	if mc then
		if tournees[ent] then
			if e.relCou then m = mc * e.relCou end
		else
			local inv = mc:GetInverse()
			if inv then e.relCou = inv * m end
		end
	end
	local s = m:GetForward():Length()
	local X, Y, Z = m:GetForward(), -m:GetRight(), m:GetUp()
	if s > 0 then X:Div(s) Y:Div(s) Z:Div(s) end
	local k = a[1]
	local tx, ty, tz = a[2] * s, a[3] * s, a[4] * s
	local og = m:GetTranslation()
	POS:SetUnpacked(og.x + X.x * tx + Y.x * ty + Z.x * tz, og.y + X.y * tx + Y.y * ty + Z.y * tz, og.z + X.z * tx + Y.z * ty + Z.z * tz)
	ANG:Set(m:GetAngles())
	local ks = k * s
	if md.kvnEchelle ~= ks then md:SetModelScale(ks, 0) md.kvnEchelle = ks end
	md:SetPos(POS)
	md:SetAngles(ANG)
	if marche and IDX_INTERIEUR then md:SetSubMaterial(IDX_INTERIEUR, M.MatiereAllumee) end
	md:SetupBones()
	local ouvre = mort and e.porteT and Clamp((t - e.porteT) / R.porteDuree, 0, 1) or 0
	if ouvre > 0 then
		dessinerOuvert(md, X, Y, Z, ks, ouvre)
	else
		md:DrawModel()
	end
	if marche and IDX_INTERIEUR then md:SetSubMaterial(IDX_INTERIEUR, "") end

	if marche and d2 < R.distanceLumiere ^ 2 and t > (e.etinc or 0) then
		e.etinc = t + R.etincelles * math.Rand(0.6, 1.4)
		local cv = D.cavite
		local cx = tx + ks * math.Rand(cv[1] + 1, cv[4] - 1)
		local cy = ty + ks * math.Rand(cv[2] + 0.5, cv[2] + 2.5)
		local cz = tz + ks * math.Rand(cv[3] + 1, cv[6] - 1)
		local ed = EffectData()
		ed:SetOrigin(Vector(og.x + X.x * cx + Y.x * cy + Z.x * cz, og.y + X.y * cx + Y.y * cy + Z.y * cz, og.z + X.z * cx + Y.z * cy + Z.z * cz))
		ed:SetNormal(-Y)
		ed:SetMagnitude(1) ed:SetScale(1) ed:SetRadius(2)
		util.Effect("ElectricSpark", ed)
		if math.random() < 0.5 then
			ed:SetMagnitude(1) ed:SetScale(0.25) ed:SetRadius(1)
			util.Effect("Sparks", ed)
		end
	end

	if marche and d2 < R.distanceLumiere ^ 2 then
		local l = D.lampe
		local lx, ly, lz = tx + ks * l[1], ty + ks * l[2], tz + ks * l[3]
		local dl = DynamicLight(ent:EntIndex() + 4096)
		if dl then
			dl.pos = Vector(og.x + X.x * lx + Y.x * ly + Z.x * lz, og.y + X.y * lx + Y.y * ly + Z.y * lz, og.z + X.z * lx + Y.z * ly + Z.z * lz)
			dl.r, dl.g, dl.b = R.lumiere[1], R.lumiere[2], R.lumiere[3]
			dl.brightness = R.lumiereEclat
			dl.size = R.lumiereTaille * ks
			dl.decay = 2000
			dl.dietime = CurTime() + 0.1
		end
	end

	if d2 < R.distanceAfficheur ^ 2 then afficheur(og, X, Y, Z, tx, ty, tz, ks, e, t) end
end

CL.microondes = {
	distance = 2500,
	dessiner = function(ply, e) e.dingMort = nil e.porteT = nil dessinerMicroondes(ply, e, true, false) end,
	ragdoll = function(rag, _, e) dessinerMicroondes(rag, e, false, true) end,
}




TABLE = {
	["models/atuvi/nypd_swat_06.mdl|0"] = { -2.29, -6.87, -3.66, 8.52, 3.51, 3.85 },
	["models/humans/mafia/male_02.mdl|0"] = { -1.79, -8.22, -6.50, 9.10, 6.15, 6.83 },
	["models/humans/mafia/male_04.mdl|0"] = { -2.72, -8.29, -6.03, 9.83, 6.87, 6.35 },
	["models/humans/mafia/male_06.mdl|0"] = { -2.29, -8.90, -6.36, 10.08, 6.84, 6.69 },
	["models/humans/mafia/male_07.mdl|0"] = { -2.63, -7.78, -5.86, 9.26, 6.58, 6.17 },
	["models/humans/mafia/male_08.mdl|0"] = { -2.19, -7.54, -6.00, 9.85, 6.88, 6.31 },
	["models/humans/mafia/male_09.mdl|0"] = { -1.98, -7.97, -6.58, 9.74, 7.01, 6.92 },
	["models/kaven/psig/psig.mdl|0"] = { -2.21, -7.43, -5.21, 8.41, 4.65, 4.95 },
	["models/player/arctic.mdl|0"] = { -1.96, -6.64, -3.75, 9.59, 4.30, 3.76 },
	["models/player/barney.mdl|0"] = { -2.01, -6.37, -3.48, 7.76, 4.37, 3.74 },
	["models/player/breen.mdl|0"] = { -2.69, -5.87, -3.41, 7.40, 3.89, 3.77 },
	["models/player/combine_super_soldier.mdl|0"] = { -1.73, -7.02, -4.54, 9.30, 6.29, 4.56 },
	["models/player/gman_high.mdl|0"] = { -0.79, -5.66, -3.32, 8.82, 3.35, 3.63 },
	["models/player/group01/male_01.mdl|0"] = { -1.77, -6.80, -3.60, 8.02, 3.68, 3.60 },
	["models/player/group01/male_02.mdl|0"] = { -1.79, -6.20, -3.46, 7.56, 3.35, 3.46 },
	["models/player/group01/male_03.mdl|0"] = { -1.90, -6.36, -3.48, 7.58, 3.16, 3.27 },
	["models/player/group01/male_04.mdl|0"] = { -2.72, -6.03, -3.63, 7.99, 3.63, 3.63 },
	["models/player/group01/male_05.mdl|0"] = { -2.42, -5.74, -3.56, 7.61, 3.72, 3.67 },
	["models/player/group01/male_06.mdl|0"] = { -2.29, -6.87, -3.66, 8.52, 3.51, 3.85 },
	["models/player/group01/male_07.mdl|0"] = { -2.64, -6.13, -3.39, 7.67, 4.21, 3.68 },
	["models/player/group01/male_08.mdl|0"] = { -2.19, -5.91, -3.60, 7.66, 4.04, 3.74 },
	["models/player/group01/male_09.mdl|0"] = { -1.98, -6.42, -3.69, 7.86, 3.84, 3.80 },
	["models/player/group02/male_02.mdl|0"] = { -1.79, -6.20, -3.46, 7.56, 3.35, 3.46 },
	["models/player/group02/male_04.mdl|0"] = { -2.72, -6.03, -3.63, 7.99, 3.63, 3.63 },
	["models/player/group02/male_06.mdl|0"] = { -2.72, -6.03, -3.63, 7.99, 3.63, 3.63 },
	["models/player/group02/male_08.mdl|0"] = { -2.19, -5.91, -3.60, 7.66, 4.04, 3.74 },
	["models/player/group03/male_01.mdl|0"] = { -2.76, -6.93, -3.85, 8.24, 4.03, 3.86 },
	["models/player/group03/male_02.mdl|0"] = { -2.08, -6.22, -3.83, 8.24, 4.03, 3.83 },
	["models/player/group03/male_03.mdl|0"] = { -2.02, -6.37, -3.55, 8.24, 4.04, 3.57 },
	["models/player/group03/male_04.mdl|0"] = { -1.53, -6.06, -3.88, 8.24, 4.14, 3.88 },
	["models/player/group03m/male_01.mdl|0"] = { -2.76, -6.80, -3.59, 8.02, 3.68, 3.56 },
	["models/player/group03m/male_02.mdl|0"] = { -2.45, -6.22, -3.46, 7.53, 3.34, 3.46 },
	["models/player/group03m/male_03.mdl|0"] = { -2.72, -6.03, -3.63, 7.99, 3.63, 3.63 },
	["models/player/group03m/male_04.mdl|0"] = { -2.99, -6.04, -3.63, 7.97, 3.61, 3.63 },
	["models/player/group03m/male_05.mdl|0"] = { -3.09, -5.75, -3.56, 7.59, 3.71, 3.67 },
	["models/player/group03m/male_06.mdl|0"] = { -3.15, -6.88, -3.66, 8.49, 3.49, 3.85 },
	["models/player/group03m/male_07.mdl|0"] = { -3.36, -6.13, -3.39, 7.65, 4.20, 3.68 },
	["models/player/group03m/male_08.mdl|0"] = { -2.63, -5.92, -3.60, 7.63, 4.03, 3.74 },
	["models/player/group03m/male_09.mdl|0"] = { -2.70, -6.43, -3.69, 7.89, 3.74, 3.80 },
	["models/player/guerilla.mdl|0"] = { -0.69, -6.42, -4.26, 9.25, 5.03, 4.24 },
	["models/player/hostage/hostage_02.mdl|0"] = { -2.29, -6.87, -3.59, 8.52, 3.51, 3.77 },
	["models/player/hostage/hostage_03.mdl|0"] = { -2.19, -5.91, -3.60, 7.66, 4.04, 3.74 },
	["models/player/kleiner.mdl|0"] = { -1.54, -5.68, -3.63, 7.31, 4.05, 3.50 },
	["models/player/leet.mdl|0"] = { -1.66, -6.53, -3.89, 10.16, 4.17, 4.29 },
	["models/player/magnusson.mdl|0"] = { -2.79, -5.25, -3.97, 7.10, 3.95, 3.93 },
	["models/player/odessa.mdl|0"] = { -1.67, -6.37, -3.84, 8.15, 3.70, 3.92 },
	["models/player/p2_chell.mdl|0"] = { -7.58, -5.50, -3.74, 7.47, 7.24, 4.15 },
	["models/player/phoenix.mdl|0"] = { -2.12, -6.90, -3.82, 9.72, 4.54, 3.79 },
	["models/player/police.mdl|0"] = { -3.24, -9.25, -4.36, 8.13, 4.11, 4.25 },
	["models/player/riot.mdl|0"] = { -1.36, -7.63, -5.07, 10.75, 5.65, 5.07 },
	["models/player/soldier_stripped.mdl|0"] = { -1.60, -4.74, -3.28, 5.65, 3.79, 3.40 },
	["models/player/suits/group1/male_07_open_tie.mdl|0"] = { -2.63, -6.11, -3.39, 7.67, 4.21, 3.68 },
	["models/player/suits/group2/male_08_open.mdl|0"] = { -2.19, -5.91, -3.60, 7.66, 4.04, 3.74 },
	["models/player/swat.mdl|0"] = { -1.54, -8.60, -4.84, 10.37, 4.82, 4.79 },
	["models/player/urban.mdl|0"] = { -1.62, -7.53, -4.75, 10.74, 4.64, 4.74 },
	["models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_03_hoodiepulloverjeans_pm.mdl|0"] = { -2.27, -6.19, -3.60, 6.72, 4.07, 3.74 },
	["models/smalls_civilians/pack2/female/hoodiezippedjeans/female_02_hoodiezippedjeans_pm.mdl|0"] = { -3.24, -9.25, -4.36, 8.13, 4.11, 4.25 },
	["models/smalls_civilians/pack2/male/flannel/male_02_flannel_pm.mdl|0"] = { -1.90, -6.20, -3.46, 7.56, 3.35, 3.46 },
}


