-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_galons.lua











































local C = KvnPompiers.Config













local R = { plaque = 2.5, decolle = 0.2, droite = 0, haut = 0, eclat = 1, plancher = 0.06,
	casque = 1, casquePlaque = 1.5, casqueDecolle = 0.1, casqueHaut = 0 }

local DISTANCE = 700
local PERIODE = 0.2
local FRACTION = 145 / 160








local PIECES = {
	{
		nom = "poitrine",
		os = {
			{ nom = "ValveBiped.Bip01_Spine4", poids = { 0.7530, 0.7799, 0.4184, 0.4604 },
				centre = { -6.9253, 11.9626, 1.8654 }, droite = { -0.1177, -0.1518, 0.9814 },
				haut = { 0.9696, -0.2309, 0.0806 }, normale = { 0.2144, 0.9611, 0.1744 } },
			{ nom = "ValveBiped.Bip01_Spine2", poids = { 0.1753, 0.1968, 0.3472, 0.2460 },
				centre = { -0.1600, 10.4022, 1.8654 }, droite = { -0.0862, -0.1717, 0.9814 },
				haut = { 0.9960, -0.0395, 0.0806 }, normale = { 0.0250, 0.9844, 0.1744 } },
			{ nom = "ValveBiped.Bip01_Spine1", poids = { 0.0717, 0.0233, 0.2344, 0.2936 },
				centre = { 2.3174, 10.3339, 1.8654 }, droite = { -0.0686, -0.1794, 0.9814 },
				haut = { 0.9949, 0.0604, 0.0806 }, normale = { -0.0737, 0.9819, 0.1744 } },
		},
	},
	{
		nom = "casque",

		os = {
			{ nom = "ValveBiped.Bip01_Head1", poids = { 1, 1, 1, 1 },
				centre = { 0.9331, 4.4558, 0 }, droite = { 0, 0, 1 },
				haut = { 0.9851, 0.1719, 0 }, normale = { -0.1719, 0.9851, 0 } },
		},
	},
}
local POITRINE, CASQUE = 1, 2




local SIGNES = { { -1, 1 }, { 1, 1 }, { 1, -1 }, { -1, -1 } }
local function preparer()
	for p, P in ipairs(PIECES) do
		local plaque, decolle, dx, dy = R.plaque, R.decolle, R.droite, R.haut
		if p == CASQUE then plaque, decolle, dx, dy = R.casquePlaque, R.casqueDecolle, 0, R.casqueHaut end
		local demi = plaque / FRACTION / 2
		for _, o in ipairs(P.os) do
			local c, d, h, n = o.centre, o.droite, o.haut, o.normale
			o.coins = o.coins or {}
			for k = 1, 4 do
				local a = dx + SIGNES[k][1] * demi
				local b = dy + SIGNES[k][2] * demi
				for j = 1, 3 do
					o.coins[3 * (k - 1) + j] = c[j] + n[j] * decolle + d[j] * a + h[j] * b
				end
			end
		end
	end
end
preparer()



local band = bit.band

local PROFONDEUR = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0x40000000, STUDIO_SSAODEPTHTEXTURE or 0x08000000)
local DEUX_PASSES = STUDIO_TWOPASS or 8
local TRANSPARENCE = STUDIO_TRANSPARENCY or 0x80000000

local proches = {}
local etats = setmetatable({}, { __mode = "k" })
local acc = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
local V1, V2, V3, V4 = Vector(), Vector(), Vector(), Vector()
local posLum, norLum = Vector(), Vector()
local exp, sqrt, max, Clamp = math.exp, math.sqrt, math.max, math.Clamp



local function teinte(v)
	return 255 * Clamp((max(v, 0) * R.eclat) ^ (1 / 2.2), R.plancher, 1)
end



local function mesurer(l)
	local cx = (acc[1] + acc[4] + acc[7] + acc[10]) * 0.25
	local cy = (acc[2] + acc[5] + acc[8] + acc[11]) * 0.25
	local cz = (acc[3] + acc[6] + acc[9] + acc[12]) * 0.25

	local dx, dy, dz = acc[4] - acc[1], acc[5] - acc[2], acc[6] - acc[3]
	local hx, hy, hz = acc[1] - acc[10], acc[2] - acc[11], acc[3] - acc[12]
	local nx, ny, nz = dy * hz - dz * hy, dz * hx - dx * hz, dx * hy - dy * hx
	local n = sqrt(nx * nx + ny * ny + nz * nz)
	if n < 1e-6 then return end
	nx, ny, nz = nx / n, ny / n, nz / n
	posLum:SetUnpacked(cx + nx, cy + ny, cz + nz)
	norLum:SetUnpacked(nx, ny, nz)
	local s = render.ComputeLighting(posLum, norLum)
	local d = render.ComputeDynamicLighting(posLum, norLum)
	l.cr, l.cv, l.cb = teinte(s.x + d.x), teinte(s.y + d.y), teinte(s.z + d.z)
	if not l.lr then l.lr, l.lv, l.lb = l.cr, l.cv, l.cb end
end



local function piece(ent, e, p, t)
	local P = PIECES[p]
	local idx = e.idx[p]
	for i = 1, 12 do acc[i] = 0 end
	for i, o in ipairs(P.os) do
		local m = ent:GetBoneMatrix(idx[i])
		if not m then return end
		local m11, m12, m13, m14, m21, m22, m23, m24, m31, m32, m33, m34 = m:Unpack()
		local L, W = o.coins, o.poids
		for k = 1, 4 do
			local w, j = W[k], 3 * k - 2
			local x, y, z = L[j], L[j + 1], L[j + 2]
			acc[j] = acc[j] + w * (m11 * x + m12 * y + m13 * z + m14)
			acc[j + 1] = acc[j + 1] + w * (m21 * x + m22 * y + m23 * z + m24)
			acc[j + 2] = acc[j + 2] + w * (m31 * x + m32 * y + m33 * z + m34)
		end
	end
	V1:SetUnpacked(acc[1], acc[2], acc[3])
	V2:SetUnpacked(acc[4], acc[5], acc[6])
	V3:SetUnpacked(acc[7], acc[8], acc[9])
	V4:SetUnpacked(acc[10], acc[11], acc[12])
	local l = e.lum[p]
	if t >= l.prochaine then
		l.prochaine = t + PERIODE
		mesurer(l)
	end
	if l.lr then

		local k = 1 - exp(-8 * RealFrameTime())
		l.lr, l.lv, l.lb = l.lr + (l.cr - l.lr) * k, l.lv + (l.cv - l.lv) * k, l.lb + (l.cb - l.lb) * k
		local c = l.couleur
		c.r, c.g, c.b = l.lr, l.lv, l.lb
	end
	l.couleur.a = e.alpha

	render.DrawQuad(V1, V2, V3, V4, l.couleur)
end


local function dessinerSur(ent, flags)
	local e = proches[ent]
	if not e then return end
	if flags then
		if band(flags, PROFONDEUR) ~= 0 then return end

		if band(flags, DEUX_PASSES) ~= 0 and band(flags, TRANSPARENCE) ~= 0 then return end
	end
	if e.moi and not ent:ShouldDrawLocalPlayer() then return end

	if ent:GetModel() ~= e.modele then return end
	local t = RealTime()
	render.SetMaterial(e.mat)
	piece(ent, e, POITRINE, t)
	if e.casque then piece(ent, e, CASQUE, t) end
end


local function rendreCorps(self, flags)
	self:DrawModel(flags)
	dessinerSur(self, flags)
end



local NOMS = {}
for g = 1, #C.Grades do NOMS[g] = "galon_" .. g end

local tenues
local osDeModele = {}
local casqueDeModele = {}

local function indicesOs(ent, mdl)
	local idx = osDeModele[mdl]
	if idx then return idx end
	idx = {}
	for p, P in ipairs(PIECES) do
		idx[p] = {}
		for i, o in ipairs(P.os) do
			local b = ent:LookupBone(o.nom)
			if not b then return nil end
			idx[p][i] = b
		end
	end
	osDeModele[mdl] = idx
	return idx
end



local function opacite(ent)
	if ent:GetNoDraw() or ent:GetRenderMode() == RENDERMODE_NONE or ent:GetMaterial() ~= "" then return 0 end
	local _, _, _, a = ent:GetColor4Part()
	return a
end

local function nouvelEtat()
	local e = { lum = {} }
	for p = 1, #PIECES do e.lum[p] = { couleur = Color(255, 255, 255, 255), prochaine = 0 } end
	return e
end



local function candidat(ply, ent, moi, oeil, yeux, t)
	local image = NOMS[ply:GetNW2Int("kvnp_grade", 0)]
	if not image then return nil end
	local p = ent:GetPos()
	if p:DistToSqr(oeil) > DISTANCE * DISTANCE and p:DistToSqr(yeux) > DISTANCE * DISTANCE then return nil end
	local a = opacite(ent)
	if a <= 0 then return nil end
	local D = KvnPompiers.Dessin
	local mat = D and D.Mat[image]
	if not mat or mat:IsError() then return nil end
	local e = etats[ent]
	if not e then
		e = nouvelEtat()
		etats[ent] = e
	end
	local mdl = ent:GetModel() or ""
	if e.modele ~= mdl then e.modele, e.tenue, e.idx = mdl, tenues[string.lower(mdl)] == true, nil end
	if not e.tenue then return nil end
	e.idx = e.idx or indicesOs(ent, mdl)
	if not e.idx then return nil end

	local cg = casqueDeModele[mdl]
	if not cg then
		cg = ent:FindBodygroupByName("Casque")
		casqueDeModele[mdl] = cg
	end
	e.casque = R.casque ~= 0 and cg >= 0 and ent:GetBodygroup(cg) > 0

	if t - (e.vu or -1) > 2 * PERIODE then
		for _, l in ipairs(e.lum) do l.prochaine, l.lr = 0, nil end
	end
	e.vu = t
	e.mat, e.moi, e.alpha = mat, ent == moi, a
	return e
end

local branche = false
local function releve()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	if not tenues then
		tenues = {}
		for _, m in ipairs(C.Modeles or {}) do tenues[string.lower(m)] = true end
	end


	local oeil, yeux, t, n = EyePos(), moi:EyePos(), RealTime(), 0
	for p in pairs(proches) do proches[p] = nil end
	for _, ply in player.Iterator() do
		if KvnPompiers.EstPompier(ply) and not ply:IsDormant() then
			if ply:Alive() then
				local e = candidat(ply, ply, moi, oeil, yeux, t)
				if e then
					proches[ply] = e
					n = n + 1
				end
			else
				local corps = ply:GetRagdollEntity()
				if IsValid(corps) then
					local e = candidat(ply, corps, moi, oeil, yeux, t)
					if e then
						proches[corps] = e

						if corps.RenderOverride == nil then corps.RenderOverride = rendreCorps end
					end
				end
			end
		end
	end
	if n > 0 and not branche then
		hook.Add("PostPlayerDraw", "KvnPompiers_Galons", dessinerSur)
		branche = true
	elseif n == 0 and branche then
		hook.Remove("PostPlayerDraw", "KvnPompiers_Galons")
		branche = false
	end
end


hook.Remove("PostPlayerDraw", "KvnPompiers_Galons")

local prochain = 0
hook.Add("Think", "KvnPompiers_Galons", function()
	local t = RealTime()
	if t < prochain then return end
	prochain = t + PERIODE
	releve()
end)











concommand.Add("kvn_pompiers_galon_regler", function(_, _, args)
	local cle, v = args[1], tonumber(args[2] or "")
	if cle and v and R[cle] ~= nil then
		R[cle] = v
		preparer()
	end
	MsgN(string.format("[Kaven Pompiers] galon : plaque %.2f  decolle %.2f  droite %.2f  haut %.2f  eclat %.2f"
		.. "  plancher %.2f  casque %d  casquePlaque %.2f  casqueDecolle %.2f  casqueHaut %.2f", R.plaque, R.decolle,
		R.droite, R.haut, R.eclat, R.plancher, R.casque, R.casquePlaque, R.casqueDecolle, R.casqueHaut))
end)

