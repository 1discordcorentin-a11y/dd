-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_vehicules.lua


































KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.VehiculesCl = E.VehiculesCl or {}
local VC = E.VehiculesCl
local NET = "kvn_ent_vehicule"

local function CV() return E.Config and E.Config.Vehicules end


for _, t in pairs(VC.Doubles or {}) do for _, c in pairs(t) do if IsValid(c) then c:Remove() end end end
VC.Doubles = nil
hook.Remove("PostDrawOpaqueRenderables", "KvnEnt_LivreesDecoupees")
hook.Remove("PostDrawTranslucentRenderables", "KvnEnt_Decalques")
hook.Remove("PostRenderVGUI", "KvnEnt_Livrees")
VC.Connus = VC.Connus or {}
VC.Proches = VC.Proches or {}



local function enTexte(c) return string.format("[%.3f %.3f %.3f]", c.r / 255, c.g / 255, c.b / 255) end



local function creerJante(nom, c, fort)
	return CreateMaterial(nom, "VertexLitGeneric", {
		["$basetexture"] = "color/white", ["$bumpmap"] = "models/flat_normal", ["$phong"] = 1, ["$envmap"] = "env_cubemap",
		["$model"] = 1, ["$color"] = "[1 1 1]", ["$nodecal"] = 1, ["$color2"] = enTexte(c),
		["$phongexponent"] = 40, ["$phongboost"] = fort and 3 or 2, ["$phongfresnelranges"] = "[0.3 0.7 1]",
		["$envmaptint"] = fort and "[0.45 0.38 0.2]" or "[0.18 0.18 0.18]", ["$envmapfresnel"] = 1,
	})
end
do
	local C = CV()
	VC.Jantes = {}
	for i, c in ipairs(C and C.Couleurs or {}) do VC.Jantes[i] = creerJante("kvn_ent_jante_" .. i, c.c) end
	if C and C.Or then VC.Jantes.Or = creerJante("kvn_ent_jante_or", C.Or, true) end
end



local V3 = "_v3"
local function vernis(base, couleur, plus)
	local t = {
		["$basetexture"] = base, ["$bumpmap"] = "models/flat_normal", ["$model"] = 1, ["$nodecal"] = 1,
		["$phong"] = 1, ["$phongexponent"] = 32, ["$phongboost"] = 1.6, ["$phongfresnelranges"] = "[0.35 0.75 1]",
		["$envmap"] = "env_cubemap", ["$envmaptint"] = "[0.16 0.16 0.16]", ["$envmapfresnel"] = 1,
		["$color2"] = couleur and enTexte(couleur) or "[1 1 1]",
	}
	for k, v in pairs(plus or {}) do t[k] = v end
	return t
end

VC.Mat = VC.Mat or {}
local MAT = VC.Mat
MAT.vide = CreateMaterial("kvn_ent_peinture_vide" .. V3, "VertexLitGeneric", { ["$basetexture"] = "color/white", ["$no_draw"] = 1 })
MAT.corps, MAT.bande, MAT.decor = {}, {}, {}


local function matCorps(i)
	local m = MAT.corps[i]
	if m == nil then
		local C = CV()
		local c = C and C.Couleurs[i] and C.Couleurs[i].c or color_white
		m = CreateMaterial("kvn_ent_peinture_corps_" .. i .. V3, "VertexLitGeneric", vernis("color/white", c))
		MAT.corps[i] = m
	end
	return m
end


local texOk = {}
local function texture(chemin)
	local ok = texOk[chemin]
	if ok == nil then
		local m = CreateMaterial("kvn_ent_essai_tex_" .. util.CRC(chemin) .. V3, "UnlitGeneric", { ["$basetexture"] = chemin })
		local t = m:GetTexture("$basetexture")
		ok = t ~= nil and not t:IsError()
		texOk[chemin] = ok
	end
	return ok
end



local function matCouche(dom, genre, i)
	local cle = dom .. "_" .. genre .. "_" .. (i or 0)
	local m = MAT[genre][cle]
	if m ~= nil then return m or nil end
	local C = CV()
	local chemin = "kaven/entreprises/livrees/" .. dom .. "_" .. genre
	if not texture(chemin) then MAT[genre][cle] = false return nil end
	local c = i and C and C.Couleurs[i] and C.Couleurs[i].c or nil
	local neon = C and C.LivreesNeon and C.LivreesNeon[dom]
	if neon then
		m = CreateMaterial("kvn_ent_peinture_" .. cle .. V3, "UnlitGeneric", {
			["$basetexture"] = chemin, ["$additive"] = 1, ["$model"] = 1, ["$nodecal"] = 1, ["$decal"] = 1,
			["$color2"] = c and enTexte(c) or "[1 1 1]",
		})
	else
		m = CreateMaterial("kvn_ent_peinture_" .. cle .. V3, "VertexLitGeneric",
			vernis(chemin, c, { ["$translucent"] = 1, ["$decal"] = 1 }))
	end
	MAT[genre][cle] = m
	return m
end
VC.MatCouche = matCouche






local function cstr(f, o)
	f:Seek(o)
	local t = {}
	for _ = 1, 128 do
		local c = f:ReadByte()
		if not c or c == 0 then break end
		t[#t + 1] = c
	end
	return string.char(unpack(t))
end

local budgetFin = 0
local function respirer()
	if SysTime() > budgetFin then coroutine.yield() end
end



local function lireCarrosserie(mdl, voulus, groupes)
	local f = file.Open(mdl, "rb", "GAME")
	if not f then return nil, "modèle illisible" end
	f:Seek(156) local nOs, iOs = f:ReadLong(), f:ReadLong()
	f:Seek(204) local nTex, iTex = f:ReadLong(), f:ReadLong()
	f:Seek(220) local nRef, _, iSkin = f:ReadLong(), f:ReadLong(), f:ReadLong()
	f:Seek(232) local nBP, iBP = f:ReadLong(), f:ReadLong()
	if not (nOs and nTex and nBP) or nOs < 1 or nOs > 256 or nTex < 1 or nTex > 256 or nBP < 1 or nBP > 64 then
		f:Close()
		return nil, "en-tête inattendu"
	end
	local slots, voulusIdx = {}, {}
	for k = 0, nTex - 1 do
		f:Seek(iTex + k * 64)
		local nom = string.lower(cstr(f, iTex + k * 64 + f:ReadLong()))
		if voulus[string.match(nom, "([^/\\]+)$") or nom] then voulusIdx[k] = true end
	end
	local skin = {}
	f:Seek(iSkin)
	for k = 0, nRef - 1 do skin[k] = f:ReadShort() end
	local p2b = {}
	for b = 0, nOs - 1 do
		f:Seek(iOs + b * 216 + 96)
		local m = {}
		for k = 1, 12 do m[k] = f:ReadFloat() end
		p2b[b] = Matrix({ { m[1], m[2], m[3], m[4] }, { m[5], m[6], m[7], m[8] }, { m[9], m[10], m[11], m[12] }, { 0, 0, 0, 1 } })
	end
	local mailles = {}
	for bp = 0, nBP - 1 do
		local bo = iBP + bp * 16
		f:Seek(bo + 4)
		local nMod, _, iMod = f:ReadLong(), f:ReadLong(), f:ReadLong()
		local m = math.Clamp(groupes and groupes[bp] or 0, 0, math.max(nMod - 1, 0))
		if nMod > 0 then
			local mo = bo + iMod + m * 148
			f:Seek(mo + 72)
			local nMesh, iMesh, _, iVert = f:ReadLong(), f:ReadLong(), f:ReadLong(), f:ReadLong()
			for me = 0, nMesh - 1 do
				f:Seek(mo + iMesh + me * 116)
				local mat, _, nv, voff = f:ReadLong(), f:ReadLong(), f:ReadLong(), f:ReadLong()
				local slot = skin[mat] or mat
				if voulusIdx[slot] and nv > 0 then
					slots[slot] = true
					mailles[#mailles + 1] = { bp = bp, m = m, me = me, base = math.floor(iVert / 48) + voff, nv = nv }
				end
			end
		end
	end
	f:Close()
	if #mailles == 0 then return nil, "aucun matériau de carrosserie" end

	for slot in pairs(slots) do if slot > 31 then return nil, "matériau de carrosserie n° " .. slot .. " (au-delà de 31)" end end
	local base = string.StripExtension(mdl)
	local vtx = file.Open(base .. ".dx90.vtx", "rb", "GAME")
	local vvd = file.Open(base .. ".vvd", "rb", "GAME")
	if not (vtx and vvd) then
		if vtx then vtx:Close() end
		if vvd then vvd:Close() end
		return nil, "vvd ou vtx illisible"
	end
	vvd:Seek(48)
	local nFix, iFix, iVtx = vvd:ReadLong(), vvd:ReadLong(), vvd:ReadLong()
	local fix = {}
	for k = 0, nFix - 1 do
		vvd:Seek(iFix + k * 12)
		local lod, src, n = vvd:ReadLong(), vvd:ReadLong(), vvd:ReadLong()
		if lod >= 0 then fix[#fix + 1] = { src, n } end
	end
	local function source(j)
		for _, r in ipairs(fix) do
			if j < r[2] then return r[1] + j end
			j = j - r[2]
		end
		return j
	end
	vtx:Seek(28)
	local _, iVbp = vtx:ReadLong(), vtx:ReadLong()
	local out = { os = {}, p2b = p2b, slots = slots, ntri = 0 }
	for _, M in ipairs(mailles) do

		local P, N, B = {}, {}, {}
		for k = 0, M.nv - 1 do
			local o = iVtx + (#fix > 0 and source(M.base + k) or (M.base + k)) * 48
			vvd:Seek(o + 12)
			B[k] = vvd:ReadByte()
			vvd:Seek(o + 16)
			local i = 3 * k
			P[i + 1], P[i + 2], P[i + 3] = vvd:ReadFloat(), vvd:ReadFloat(), vvd:ReadFloat()
			N[i + 1], N[i + 2], N[i + 3] = vvd:ReadFloat(), vvd:ReadFloat(), vvd:ReadFloat()
			if k % 256 == 0 then respirer() end
		end
		local vb = iVbp + M.bp * 8
		vtx:Seek(vb + 4)
		local vm = vb + vtx:ReadLong() + M.m * 8
		vtx:Seek(vm + 4)
		local vl = vm + vtx:ReadLong()
		vtx:Seek(vl + 4)
		local vme = vl + vtx:ReadLong() + M.me * 9
		vtx:Seek(vme)
		local nSG, oSG = vtx:ReadLong(), vtx:ReadLong()

		for _, taille in ipairs({ 25, 33 }) do
			local tris, ok = {}, nSG ~= nil and nSG >= 0 and nSG < 64
			for g = 0, (ok and nSG or 0) - 1 do
				local sg = vme + oSG + g * taille
				vtx:Seek(sg)
				local nverts, oVerts, nIdx, oIdx = vtx:ReadLong(), vtx:ReadLong(), vtx:ReadLong(), vtx:ReadLong()
				if not (nverts and nIdx) or nverts < 0 or nverts > 65536 or nIdx < 0 or nIdx % 3 ~= 0 then ok = false break end
				local orig = {}
				for k = 0, nverts - 1 do
					vtx:Seek(sg + oVerts + k * 9 + 4)
					orig[k] = vtx:ReadUShort()
					if k % 512 == 0 then respirer() end
				end
				vtx:Seek(sg + oIdx)
				for k = 1, nIdx do
					local o = orig[vtx:ReadUShort()]
					if not o or o >= M.nv then ok = false break end
					tris[k] = o
					if k % 1024 == 0 then respirer() end
				end
				if not ok then break end
			end
			if ok then

				for k = 1, #tris, 3 do
					local g = out.os[B[tris[k]]]
					if not g then g = { P = {}, N = {} } out.os[B[tris[k]]] = g end
					local gP, gN = g.P, g.N
					for j = 0, 2 do
						local s, n = 3 * tris[k + j], #gP
						gP[n + 1], gP[n + 2], gP[n + 3] = P[s + 1], P[s + 2], P[s + 3]
						gN[n + 1], gN[n + 2], gN[n + 3] = N[s + 1], N[s + 2], N[s + 3]
					end
					if k % 3000 == 1 then respirer() end
				end
				out.ntri = out.ntri + #tris / 3
				break
			end
		end
	end
	vtx:Close()
	vvd:Close()
	if out.ntri == 0 then return nil, "aucun triangle lu" end
	return out
end

VC.LireCarrosserie = lireCarrosserie



local HLO, HHI, PAD = -1.0, 2.0, 3 / 1024
local function borne(x, a, b) return x < a and a or (x > b and b or x) end


local HDESSUS = 0.55



local function carte(nx, ny, nz, hc, tc, xc)
	local ax, ay = math.abs(nx), math.abs(ny)
	if ay > ax and ay > nz and ay > 0.55 then
		if ny > 0 and tc > 0.8 then return 2 end
		if ny < 0 and tc < 0.2 then return 3 end
	end
	if nz > ax and nz > 0.3 and hc >= HDESSUS then return 1 end
	if math.abs(xc) < 0.75 and tc < 0.04 then return 3 end
	if math.abs(xc) < 0.75 and tc > 0.96 then return 2 end
	return 0
end
local function uvCarte(c, X, T, H)
	local hv = (HHI - H) / (HHI - HLO)
	if c == 2 then return borne((X + 1) / 4, PAD, 0.5 - PAD), borne(0.75 + hv / 4, 0.75 + PAD, 1 - PAD) end
	if c == 3 then return borne(0.5 + (1 - X) / 4, 0.5 + PAD, 1 - PAD), borne(0.75 + hv / 4, 0.75 + PAD, 1 - PAD) end
	if c == 1 then return borne(T, PAD, 1 - PAD), borne(0.5 + (X + 1) / 8, 0.5 + PAD, 0.75 - PAD) end
	return borne(T, PAD, 1 - PAD), borne(hv / 2, PAD, 0.5 - PAD)
end
VC.Carte, VC.UVCarte = carte, uvCarte


local function rectPlace(pl)
	local cote = pl.nom == "porte_g" or pl.nom == "porte_d" or pl.nom == "flanc_g" or pl.nom == "flanc_d"
	local a = pl.ang
	local F, R, U = a:Forward(), a:Right(), a:Up()
	local h = pl.taille * (cote and 0.95 or 1.1)
	local w = cote and h * 4 or h
	return { nom = pl.nom, cote = cote, pos = pl.pos, F = F, R = R, U = U, w = w, h = h }
end




local COUV, GRILLE = {}, 64
local function couverture(dom, genre)
	local cle = dom .. "_" .. genre
	local g = COUV[cle]
	if g ~= nil then return g or nil end
	COUV[cle] = false
	local f = file.Open("materials/kaven/entreprises/livrees/" .. cle .. ".vtf", "rb", "GAME")
	if not f then return nil end
	f:Seek(12)
	local hs = f:ReadLong()
	f:Seek(16)
	local w, h = f:ReadUShort(), f:ReadUShort()
	f:Seek(52)
	local fmt, nm = f:ReadLong(), f:ReadByte()
	local lf, lw, lh = f:ReadLong(), f:ReadByte(), f:ReadByte()
	if fmt ~= 15 or w ~= h or not nm or nm < 3 or w < GRILLE * 4 then f:Close() return nil end
	local o = hs + (lf == 13 and math.max(1, math.ceil(lw / 4)) * math.max(1, math.ceil(lh / 4)) * 8 or 0)
	local cible = GRILLE * 4
	for lvl = nm - 1, 0, -1 do
		local t = math.max(1, math.floor(w / 2 ^ lvl))
		if t == cible then break end
		o = o + math.max(1, math.ceil(t / 4)) ^ 2 * 16
	end
	local plein = {}
	for by = 0, GRILLE - 1 do
		for bx = 0, GRILLE - 1 do

			f:Seek(o + (by * GRILLE + bx) * 16)
			local a0, a1 = f:ReadByte() or 0, f:ReadByte() or 0
			local vu = a0 > 0 or a1 > 0
			if not vu and a0 <= a1 then
				for _ = 1, 2 do
					local x = (f:ReadByte() or 0) + (f:ReadByte() or 0) * 256 + (f:ReadByte() or 0) * 65536
					for _ = 1, 8 do
						if x % 8 == 7 then vu = true end
						x = math.floor(x / 8)
					end
				end
			end
			if vu then plein[by * GRILLE + bx] = true end
			if bx == GRILLE - 1 then respirer() end
		end
	end
	f:Close()
	g = {}
	for k in pairs(plein) do
		local bx, by = k % GRILLE, math.floor(k / GRILLE)
		for dy = -1, 1 do
			for dx = -1, 1 do
				local x, y = bx + dx, by + dy
				if x >= 0 and y >= 0 and x < GRILLE and y < GRILLE then g[y * GRILLE + x] = true end
			end
		end
	end
	COUV[cle] = g
	return g
end
VC.Couverture = couverture

local function touche(g, u0, v0, u1, v1, u2, v2)
	local x0 = math.floor(math.min(u0, u1, u2) * GRILLE)
	local x1 = math.floor(math.max(u0, u1, u2) * GRILLE)
	local y0 = math.floor(math.min(v0, v1, v2) * GRILLE)
	local y1 = math.floor(math.max(v0, v1, v2) * GRILLE)
	for y = math.max(y0, 0), math.min(y1, GRILLE - 1) do
		for x = math.max(x0, 0), math.min(x1, GRILLE - 1) do
			if g[y * GRILLE + x] then return true end
		end
	end
	return false
end


VC.Mesure = VC.Mesure or { vehicules = 0, dessins = 0, image = 0 }
local MES = VC.Mesure






local MORCEAU = 9000
local VP, VN = Vector(), Vector()
local function ecrire(msh, l, d, f)
	local P, N, U, V, coins = l.P, l.N, l.U, l.V, l.coins
	mesh.Begin(msh, MATERIAL_TRIANGLES, (f - d + 1) / 3)
	for i = d, f do
		local k = 3 * coins[i] - 2
		local qx, qy, qz = N[k], N[k + 1], N[k + 2]
		VP:SetUnpacked(P[k], P[k + 1], P[k + 2])
		VN:SetUnpacked(qx, qy, qz)
		mesh.Position(VP)
		mesh.Normal(VN)
		mesh.TexCoord(0, U[i], V[i])

		local tx, ty, tz
		if math.abs(qz) < 0.9 then tx, ty, tz = qy, -qx, 0 else tx, ty, tz = 0, qz, -qy end
		local l = math.sqrt(tx * tx + ty * ty + tz * tz)
		if l > 0 then tx, ty, tz = tx / l, ty / l, tz / l end
		mesh.UserData(tx, ty, tz, 1)
		mesh.AdvanceVertex()
	end
	mesh.End()
end

local function construire(job, L)
	local m = job.m
	local cad = m.cadre
	local Lg, Hh = cad.avant - cad.arriere, cad.ceinture - cad.seuil
	local places = {}
	for _, pl in ipairs(m.places or {}) do places[#places + 1] = rectPlace(pl) end
	local res = { slots = L.slots, morceaux = {}, places = {}, ntri = L.ntri, sommets = 0, couches = {} }

	local couches = {}
	local C = CV()
	for dom, l in pairs(C and C.Paliers or {}) do
		for _, id in ipairs(l) do
			if id == job.id then
				for _, genre in ipairs({ "bande", "decor" }) do
					local g = couverture(dom, genre)
					if g then couches[#couches + 1] = { dom = dom, genre = genre, g = g, listes = {} } end
				end
				break
			end
		end
	end

	for b in pairs(L.os) do
		if not (job.versEntOs[b] and L.p2b[b]) then return nil, "os " .. b .. " sans matrice", true end
	end

	local function liste(b, g) return { os = b, p2b = L.p2b[b], P = g.P, N = g.N, coins = {}, U = {}, V = {} } end
	local function ajouter(l, k, u, v)
		local n = #l.coins + 1
		l.coins[n], l.U[n], l.V[n] = k, u, v
	end
	local corps = {}
	local ex, ey, ez, cu, cv = {}, {}, {}, {}, {}
	for b, g in pairs(L.os) do
		local r11, r12, r13, r14, r21, r22, r23, r24, r31, r32, r33, r34 = (job.versEntOs[b] * L.p2b[b]):Unpack()
		local lc = liste(b, g)
		local sous, dec = {}, {}
		for i = 1, #couches do sous[i] = liste(b, g) end
		for i = 1, #places do dec[i] = liste(b, g) end
		local P, N = g.P, g.N
		for k = 1, #P / 3, 3 do
			local sx, sy, sz = 0, 0, 0
			for j = 0, 2 do
				local i = 3 * (k + j) - 2
				local px, py, pz, qx, qy, qz = P[i], P[i + 1], P[i + 2], N[i], N[i + 1], N[i + 2]
				ex[j] = r11 * px + r12 * py + r13 * pz + r14
				ey[j] = r21 * px + r22 * py + r23 * pz + r24
				ez[j] = r31 * px + r32 * py + r33 * pz + r34
				sx = sx + r11 * qx + r12 * qy + r13 * qz
				sy = sy + r21 * qx + r22 * qy + r23 * qz
				sz = sz + r31 * qx + r32 * qy + r33 * qz
			end
			local l = math.sqrt(sx * sx + sy * sy + sz * sz)
			if l > 0 then sx, sy, sz = sx / l, sy / l, sz / l end
			local c = carte(sx, sy, sz, ((ez[0] + ez[1] + ez[2]) / 3 - cad.seuil) / Hh,
				((ey[0] + ey[1] + ey[2]) / 3 - cad.arriere) / Lg, (ex[0] + ex[1] + ex[2]) / 3 / cad.largeur)
			for j = 0, 2 do
				cu[j], cv[j] = uvCarte(c, ex[j] / cad.largeur, (ey[j] - cad.arriere) / Lg, (ez[j] - cad.seuil) / Hh)
				ajouter(lc, k + j, cu[j], cv[j])
			end
			for i, cc in ipairs(couches) do
				if touche(cc.g, cu[0], cv[0], cu[1], cv[1], cu[2], cv[2]) then
					for j = 0, 2 do ajouter(sous[i], k + j, cu[j], cv[j]) end
				end
			end

			for i, pl in ipairs(places) do
				if sx * pl.U.x + sy * pl.U.y + sz * pl.U.z > 0.35 then
					local amin, amax, bmin, bmax, dedans = math.huge, -math.huge, math.huge, -math.huge, true
					for j = 0, 2 do
						local dx, dy, dz = ex[j] - pl.pos.x, ey[j] - pl.pos.y, ez[j] - pl.pos.z
						local d = dx * pl.U.x + dy * pl.U.y + dz * pl.U.z
						if d < -9 or d > 6 then dedans = false break end
						local a = dx * pl.F.x + dy * pl.F.y + dz * pl.F.z
						local bb = dx * pl.R.x + dy * pl.R.y + dz * pl.R.z
						cu[j], cv[j] = a / pl.w + 0.5, bb / pl.h + 0.5
						amin, amax = math.min(amin, a), math.max(amax, a)
						bmin, bmax = math.min(bmin, bb), math.max(bmax, bb)
					end
					if dedans and amax > -pl.w / 2 and amin < pl.w / 2 and bmax > -pl.h / 2 and bmin < pl.h / 2 then
						for j = 0, 2 do ajouter(dec[i], k + j, cu[j], cv[j]) end
					end
				end
			end
			if k % 600 == 1 then respirer() end
		end
		corps[#corps + 1] = lc
		for i, cc in ipairs(couches) do
			if #sous[i].coins > 0 then cc.listes[#cc.listes + 1] = sous[i] end
		end
		for i, pl in ipairs(places) do
			if #dec[i].coins > 0 then
				res.places[pl.nom] = res.places[pl.nom] or { cote = pl.cote, morceaux = {} }
				local t = res.places[pl.nom].morceaux
				t[#t + 1] = dec[i]
			end
		end
	end

	local function batir(l)
		local out = {}
		for d = 1, #l.coins, MORCEAU do
			coroutine.yield()
			local f = math.min(d + MORCEAU - 1, #l.coins)
			local msh = Mesh()
			local t0 = SysTime()
			ecrire(msh, l, d, f)
			MES.ecrireMs = math.max(MES.ecrireMs or 0, (SysTime() - t0) * 1000)
			out[#out + 1] = { os = l.os, p2b = l.p2b, mesh = msh, n = f - d + 1 }
			res.sommets = res.sommets + f - d + 1
		end
		return out
	end
	for _, l in ipairs(corps) do
		for _, x in ipairs(batir(l)) do res.morceaux[#res.morceaux + 1] = x end
	end
	for _, p in pairs(res.places) do
		local morceaux = {}
		for _, l in ipairs(p.morceaux) do for _, x in ipairs(batir(l)) do morceaux[#morceaux + 1] = x end end
		p.morceaux = morceaux
	end
	for _, cc in ipairs(couches) do
		local morceaux = {}
		for _, l in ipairs(cc.listes) do for _, x in ipairs(batir(l)) do morceaux[#morceaux + 1] = x end end
		res.couches[cc.dom .. "_" .. cc.genre] = morceaux
	end
	return res
end


VC.Carros = VC.Carros or {}
VC.File = {}
VC.Essais = {}

for id, c in pairs(VC.Carros) do if c.etat ~= "pret" then VC.Carros[id] = nil end end
local function liberer(id)
	local c = VC.Carros[id]
	if not c then return end
	for _, x in ipairs(c.morceaux or {}) do if x.mesh then x.mesh:Destroy() end end
	for _, p in pairs(c.places or {}) do for _, x in ipairs(p.morceaux) do if x.mesh then x.mesh:Destroy() end end end
	for _, l in pairs(c.couches or {}) do for _, x in ipairs(l) do if x.mesh then x.mesh:Destroy() end end end
	VC.Carros[id] = nil
end
VC.Liberer = liberer


local function carrosserie(id, veh)
	local c = VC.Carros[id]
	if c then
		c.vu = RealTime()
		return c.etat == "pret" and c or nil
	end
	local C = CV()
	local m = C and C.Modeles and C.Modeles[id]
	if not (m and m.cadre and IsValid(veh)) then return nil end
	local voulus = {}
	for _, n in ipairs(m.carrosserie or {}) do voulus[string.lower(n)] = true end
	veh:SetupBones()
	local W = veh:GetWorldTransformMatrix():GetInverseTR()
	local versEnt = {}
	for b = 0, (veh:GetBoneCount() or 0) - 1 do
		local bm = veh:GetBoneMatrix(b)
		if bm then versEnt[b] = W * bm end
	end
	local groupes = {}
	for _, bg in ipairs(veh:GetBodyGroups() or {}) do groupes[bg.id] = veh:GetBodygroup(bg.id) end
	c = { etat = "attente", vu = RealTime() }
	VC.Carros[id] = c
	VC.File[#VC.File + 1] = { id = id, mdl = string.lower(veh:GetModel()), m = m, voulus = voulus, groupes = groupes,
		versEntOs = versEnt }
	return nil
end
VC.Carrosserie = carrosserie


local enCours
local function avancer()
	local C = CV()
	if not enCours then
		local job = table.remove(VC.File, 1)
		if not job then hook.Remove("Think", "KvnEnt_Carrosseries") return end
		job.co = coroutine.create(function()
			local L, err = lireCarrosserie(job.mdl, job.voulus, job.groupes)
			if not L then return nil, err end
			return construire(job, L)
		end)
		enCours = job
		if VC.Carros[job.id] then VC.Carros[job.id].etat = "lecture" end
	end
	local job = enCours
	local t0 = SysTime()
	budgetFin = t0 + (C and C.BudgetMs or 3) / 1000
	local ok, res, err, reessayer = coroutine.resume(job.co)

	local dt = (SysTime() - t0) * 1000
	job.ms, job.images = (job.ms or 0) + dt, (job.images or 0) + 1
	MES.pireMs = math.max(MES.pireMs or 0, dt)
	if not ok then res, err = nil, res end
	if coroutine.status(job.co) == "dead" then
		enCours = nil
		local c = VC.Carros[job.id]
		if res and c then
			c.etat, c.morceaux, c.places, c.slots, c.ntri, c.sommets = "pret", res.morceaux, res.places, res.slots, res.ntri, res.sommets
			c.couches = res.couches
			c.ms, c.images = job.ms, job.images
		elseif c and reessayer and (VC.Essais[job.id] or 0) < 3 then

			VC.Carros[job.id] = nil
			VC.Essais[job.id] = (VC.Essais[job.id] or 0) + 1
		elseif c then
			c.etat, c.erreur = "echec", tostring(err)
			ErrorNoHalt("[Entreprises] véhicule " .. job.id .. " : carrosserie non peinte (" .. tostring(err) .. "), peinture unie gardée\n")
		end
	end
end



surface.CreateFont("KvnEnt.LettrageNom", { font = "Kaven Titre", size = 150, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnEnt.LettrageMetier", { font = "Kaven Texte Fort", size = 62, weight = 500, antialias = true, extended = true })

local MAT_EMBLEME = {}
local function embleme(dom)
	local m = MAT_EMBLEME[dom]
	if m == nil then
		m = Material("kaven/entreprises/emblemes/" .. dom .. ".png", "smooth mips")
		if not m or m:IsError() then m = false end
		MAT_EMBLEME[dom] = m
	end
	return m or nil
end


local function proportions(mat)
	local w, h = mat:GetInt("$realwidth") or 0, mat:GetInt("$realheight") or 0
	if w <= 0 or h <= 0 then w, h = mat:Width(), mat:Height() end
	if w <= 0 or h <= 0 then return 1, 1 end
	return w, h
end


local NIVEAUX = { 1024, 512, 256, 128 }
VC.Lettrages = {}
local function cible(nom, w, h)





	return GetRenderTargetEx(nom .. "_a", w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 8 + 16 + 8192, 0, IMAGE_FORMAT_BGRA8888)
end









local function materiauLettrage(nom, rt, mode)
	if mode == "ajout" then
		return CreateMaterial(nom .. "_ajout_v5", "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$additive"] = 1,
			["$model"] = 1, ["$nodecal"] = 1 })
	end
	return CreateMaterial(nom .. "_mult_v5", "Modulate", { ["$basetexture"] = rt:GetName(), ["$model"] = 1, ["$nodecal"] = 1 })
end
local function emplacement(i)
	local e = VC.Lettrages[i]
	if e and e.cotes then return e end
	e = e or {}
	e.cotes, e.logos, e.cotesAjout, e.logosAjout, e.rt = {}, {}, {}, {}, {}
	for n, w in ipairs(NIVEAUX) do
		local rc = cible("kvn_ent_lettrage_" .. i .. "_" .. n, w, w / 4)
		local rl = cible("kvn_ent_lettrage_logo_" .. i .. "_" .. n, w / 4, w / 4)
		e.rt[n] = { rc, rl }
		e.cotes[n] = materiauLettrage("kvn_ent_lettrage_" .. i .. "_" .. n, rc, "mult")
		e.logos[n] = materiauLettrage("kvn_ent_lettrage_logo_" .. i .. "_" .. n, rl, "mult")
		e.cotesAjout[n] = materiauLettrage("kvn_ent_lettrage_" .. i .. "_" .. n, rc, "ajout")
		e.logosAjout[n] = materiauLettrage("kvn_ent_lettrage_logo_" .. i .. "_" .. n, rl, "ajout")
	end
	VC.Lettrages[i] = e
	return e
end


local function peindreCote(w, h, p)
	local s = w / 1024
	local marge = 10 * s
	local carre = h - 2 * marge
	local x = marge
	if p.logo then
		local lw, lh = proportions(p.logo)
		local bw, bh = carre, carre
		if lw > lh then bw, bh = math.min(carre * 1.6, carre * lw / lh), math.min(carre * 1.6, carre * lw / lh) * lh / lw
		else bw = carre * lw / lh end
		surface.SetMaterial(p.logo)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(x, (h - bh) / 2, bw, bh)
		x = x + bw + 26 * s
	end
	local dispo = w - x - marge
	surface.SetFont("KvnEnt.LettrageNom")
	local tw, th = surface.GetTextSize(p.nom)
	surface.SetFont("KvnEnt.LettrageMetier")
	local mw, mh = surface.GetTextSize(p.metier)
	local k = math.min(s, dispo / math.max(tw, 1), dispo / math.max(mw, 1))
	local e = s * 0.9 * h / 256
	k = math.min(k, e)
	local total = (th + mh * 0.95) * k
	local y = (h - total) / 2
	local c = p.encre
	local m = Matrix()
	m:Translate(Vector(x, y, 0))
	m:Scale(Vector(k, k, 1))
	cam.PushModelMatrix(m, true)
	surface.SetFont("KvnEnt.LettrageNom")
	surface.SetTextColor(c.r, c.g, c.b, 255)
	surface.SetTextPos(0, 0)
	surface.DrawText(p.nom)
	surface.SetFont("KvnEnt.LettrageMetier")
	surface.SetTextColor(c.r, c.g, c.b, 215)
	surface.SetTextPos(4, th * 0.98)
	surface.DrawText(p.metier)
	cam.PopModelMatrix()
end

local function peindreLogo(w, p)
	if not p.logo then return end
	local lw, lh = proportions(p.logo)
	local marge = w * 0.04
	local cw = w - 2 * marge
	local bw, bh = cw, cw
	if lw > lh then bh = cw * lh / lw else bw = cw * lw / lh end
	surface.SetMaterial(p.logo)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect((w - bw) / 2, (w - bh) / 2, bw, bh)
end


local function peindre(e, p)
	local c = p.encre
	for n, w in ipairs(NIVEAUX) do
		for j, rt in ipairs(e.rt[n]) do
			local cw, ch = (j == 1) and w or w / 4, (j == 1) and w / 4 or w / 4
			render.PushRenderTarget(rt)
			render.OverrideAlphaWriteEnable(true, true)





			local f = p.ajout and 0 or 255
			render.Clear(f, f, f, 255)
			cam.Start2D()
			render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE,
				BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
			if j == 1 then peindreCote(cw, ch, p) else peindreLogo(cw, p) end
			render.OverrideBlend(false)
			cam.End2D()
			render.OverrideAlphaWriteEnable(false)
			render.PopRenderTarget()
		end
	end
	e.peint = RealTime()
end


VC.APeindre = {}
hook.Add("PreRender", "KvnEnt_Lettrages", function()
	local i, p = next(VC.APeindre)
	if not i then return end
	VC.APeindre[i] = nil
	local ok, err = pcall(peindre, emplacement(i), p)
	if not ok then ErrorNoHalt("[Entreprises] lettrage : " .. tostring(err) .. "\n") end
end)



local function lettrage(cle, p, garder)
	local C = CV()
	local max = C and C.LettragesMax or 6
	local libre, vieux, tVieux = nil, nil, math.huge
	for i = 1, max do
		local e = VC.Lettrages[i]
		if e and e.cle == cle then
			e.vu = RealTime()
			garder[i] = true
			if RealTime() - (e.peint or 0) > (C and C.RepeindreS or 10) and not VC.APeindre[i] then VC.APeindre[i] = p end
			return e.cotes and e.peint and e or nil, i
		end
		if not e or not e.cle then libre = libre or i
		elseif not garder[i] and (e.vu or 0) < tVieux then vieux, tVieux = i, e.vu or 0 end
	end
	local i = libre or vieux
	if not i then return nil end
	local e = VC.Lettrages[i] or {}
	e.cle, e.vu, e.peint = cle, RealTime(), nil
	VC.Lettrages[i] = e
	garder[i] = true
	VC.APeindre[i] = p
	return nil, i
end



local MBUF = Matrix()
local copier = FindMetaTable("Entity").CopyBoneMatrix
local function poserOs(ent, os, p2b)
	if copier then
		copier(ent, os, MBUF)
	else
		local m = ent:GetBoneMatrix(os)
		if not m then return false end
		MBUF:Set(m)
	end
	MBUF:Mul(p2b)
	cam.PushModelMatrix(MBUF)
	return true
end

local function dessinerMorceaux(ent, morceaux, mat)
	render.SetMaterial(mat)
	for i = 1, #morceaux do
		local x = morceaux[i]
		if poserOs(ent, x.os, x.p2b) then
			x.mesh:Draw()
			cam.PopModelMatrix()
		end
	end
end




local OPAQUE = STUDIO_RENDER or 1
local TRANSLUCIDE = STUDIO_DRAWTRANSLUCENTSUBMODELS or 4
local function dessiner(ent, flags, P)
	local c = P.carro
	for s in pairs(c.slots) do render.MaterialOverrideByIndex(s, MAT.vide) end
	ent:DrawModel(flags)
	for s in pairs(c.slots) do render.MaterialOverrideByIndex(s, nil) end

	if flags and (bit.band(flags, TRANSLUCIDE) ~= 0 or bit.band(flags, OPAQUE) == 0) then return end
	local r, g, b = render.GetColorModulation()
	local a = render.GetBlend()
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
	dessinerMorceaux(ent, c.morceaux, P.corps)
	if P.bande then dessinerMorceaux(ent, P.mBande, P.bande) end
	if P.decor then dessinerMorceaux(ent, P.mDecor, P.decor) end
	local n = 2 + (P.bande and 1 or 0) + (P.decor and 1 or 0)
	local L = P.lettrage
	if L then

		render.DepthRange(0, 0.99995)
		local cotes, logos = P.ajout and L.cotesAjout or L.cotes, P.ajout and L.logosAjout or L.logos
		for _, pl in pairs(c.places) do
			if pl.cote then dessinerMorceaux(ent, pl.morceaux, cotes[P.niveau]) n = n + 1
			elseif P.floque then dessinerMorceaux(ent, pl.morceaux, logos[P.niveau]) n = n + 1 end
		end
		render.DepthRange(0, 1)
	end
	render.SetColorModulation(r, g, b)
	render.SetBlend(a)
	if FrameNumber() ~= MES.image then MES.image, MES.vehicules, MES.dessins = FrameNumber(), 0, 0 end
	MES.vehicules, MES.dessins = MES.vehicules + 1, MES.dessins + n
end


local function rendu(self, flags)
	local P = self.kvnPeinture
	if not P then return self:DrawModel(flags) end
	local ok, err = pcall(dessiner, self, flags, P)
	if not ok then

		for s in pairs(P.carro.slots) do render.MaterialOverrideByIndex(s, nil) end
		self.kvnPeinture = nil
		ErrorNoHalt("[Entreprises] peinture du véhicule : " .. tostring(err) .. "\n")
		self:DrawModel(flags)
	end
end
VC.Rendu = rendu

local function poserPeinture(veh, P)
	if veh.RenderOverride ~= nil and veh.RenderOverride ~= rendu and veh.RenderOverride ~= veh.kvnRenduPose then return false end
	veh.kvnPeinture = P
	veh.RenderOverride = rendu
	veh.kvnRenduPose = rendu
	return true
end
local function retirerPeinture(veh)
	if not IsValid(veh) then return end
	veh.kvnPeinture = nil
	if veh.RenderOverride == rendu or veh.RenderOverride == veh.kvnRenduPose then veh.RenderOverride = nil end
	veh.kvnRenduPose = nil
end
VC.RetirerPeinture = retirerPeinture





local function lireChaine(s)
	if not isstring(s) or s == "" then return nil end
	local p = string.Explode(";", s)
	if #p < 10 then return nil end
	return { dom = p[1], id = p[2], c1 = tonumber(p[3]) or 1, c2 = tonumber(p[4]) or 3, floque = p[5] == "1",
		jantes = p[6] == "1", neons = p[7] == "1", klaxon = tonumber(p[8]) or 0, prestige = tonumber(p[9]) or 0,
		ent = tonumber(p[10]) or 0 }
end
VC.LireChaine = lireChaine

local function klaxon(veh, f)
	local C = CV()
	local k = f.klaxon > 0 and C.Klaxons[f.klaxon]
	if not k or veh.kvnKlaxon == k.id or not istable(veh.SV_Data) then return end

	veh.SV_Data.Sounds = table.Copy(istable(veh.SV_Data.Sounds) and veh.SV_Data.Sounds or {})
	veh.SV_Data.Sounds.Horn = k.id
	veh.kvnKlaxon = k.id
end


local SOMBRE, CLAIR = Color(27, 42, 51), Color(244, 247, 243)
local function encre(c, prestige)
	local C = CV()
	if prestige >= 6 and C.Or then return C.Or end
	return (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) > 140 and SOMBRE or CLAIR
end


local function niveau(d)
	if d < 450 then return 1 elseif d < 900 then return 2 elseif d < 1800 then return 3 end
	return 4
end

local function nomDe(veh)
	local s = veh:GetNW2String("kvn_ent_nom", "")
	return string.match(s, "^%d+|(.*)$") or s
end


local function peinture(veh, f, m, carro, d, garder)
	local C = CV()
	local corps = matCorps(f.c1)
	if not corps then return nil end
	local P = veh.kvnPeinture
	local cle = f.dom .. ";" .. f.c1 .. ";" .. f.c2 .. ";" .. tostring(f.floque) .. ";" .. f.ent .. ";" .. f.prestige
	if not (P and P.cle == cle and P.carro == carro) then
		P = { cle = cle, carro = carro, corps = corps, bande = matCouche(f.dom, "bande", f.c2), decor = matCouche(f.dom, "decor"),
			floque = f.floque, niveau = 1,

			mBande = carro.couches and carro.couches[f.dom .. "_bande"] or carro.morceaux,
			mDecor = carro.couches and carro.couches[f.dom .. "_decor"] or carro.morceaux }
	end

	local logo = f.floque and E.Logo and E.Logo.DeEntreprise and E.Logo.DeEntreprise(f.ent) or nil
	local mat = logo or embleme(f.dom)
	local nom = nomDe(veh)
	local cc = C.Couleurs[f.c1] and C.Couleurs[f.c1].c or color_white
	local ink = encre(cc, f.prestige)
	local metier = C.Metiers and C.Metiers[f.dom] or ""
	local lcle = (mat and mat:GetName() or "-") .. "|" .. nom .. "|" .. metier .. "|" .. ink.r .. "," .. ink.g .. "," .. ink.b
		.. "|" .. cc.r .. "," .. cc.g .. "," .. cc.b

	local ajout = ink.r + ink.g + ink.b > 382
	P.ajout = ajout
	local L = lettrage(lcle, { logo = mat, nom = nom, metier = string.upper(metier), encre = ink, ajout = ajout }, garder)
	if L then P.lettrage, P.lettrageCle = L, lcle
	elseif P.lettrage then
		for i, e in pairs(VC.Lettrages) do if e == P.lettrage then garder[i] = true end end
	end
	P.floque = f.floque and logo ~= nil and P.lettrageCle == lcle
	P.niveau = niveau(math.sqrt(d))
	return P
end

local function ronde()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local C = CV()
	if not C then return end
	local oeil = moi:EyePos()
	local liste = {}
	for veh in pairs(VC.Connus) do
		if not IsValid(veh) then VC.Connus[veh] = nil
		else
			local f = lireChaine(veh:GetNW2String("kvn_ent_flo", ""))
			if f then liste[#liste + 1] = { veh = veh, f = f, d2 = veh:GetPos():DistToSqr(oeil) }
			elseif veh.kvnPeinture then retirerPeinture(veh) end
		end
	end
	table.sort(liste, function(a, b) return a.d2 < b.d2 end)
	local rayon2 = (C.RayonLivree or 2600) ^ 2
	local max, maxModeles = C.LivreesMax or 8, C.CarrosseriesMax or 5
	local peints, proches, neons, gardeLettrage, modeles, nModeles = 0, {}, 0, {}, {}, 0
	for _, x in ipairs(liste) do
		local veh, f, d2 = x.veh, x.f, x.d2
		local m = C.Modeles and C.Modeles[f.id]
		local dormant = veh:IsDormant()
		local fait = false

		local place = modeles[f.id] or nModeles < maxModeles
		if m and m.cadre and not dormant and d2 < rayon2 and peints < max and place then
			if not modeles[f.id] then modeles[f.id], nModeles = true, nModeles + 1 end
			local carro = carrosserie(f.id, veh)
			if carro then
				local P = peinture(veh, f, m, carro, d2, gardeLettrage)
				if P and poserPeinture(veh, P) then peints, fait = peints + 1, true end
			end
		end
		if not fait and veh.kvnPeinture then retirerPeinture(veh) end
		if not dormant then klaxon(veh, f) end
		if not dormant and d2 < (C.RayonNeons or 950) ^ 2 and f.neons and neons < (C.NeonsMax or 2) then
			neons = neons + 1
			local c2 = C.Couleurs[f.c2] and C.Couleurs[f.c2].c or color_white
			proches[#proches + 1] = { veh = veh, bande = c2 }
		end
	end

	local n, vieux = 0, {}
	for id, c in pairs(VC.Carros) do
		n = n + 1
		if not modeles[id] then vieux[#vieux + 1] = { id = id, vu = c.vu or 0, etat = c.etat } end
	end
	table.sort(vieux, function(a, b) return a.vu < b.vu end)
	local maxC = C.CarrosseriesMax or 5
	for _, v in ipairs(vieux) do
		if n <= maxC and RealTime() - v.vu < (C.GarderS or 120) then break end
		if v.etat ~= "lecture" then liberer(v.id) n = n - 1 end
	end
	VC.Proches = proches
	if neons > 0 then hook.Add("Think", "KvnEnt_Neons", VC.Neons) else hook.Remove("Think", "KvnEnt_Neons") end
	if #VC.File > 0 or enCours then hook.Add("Think", "KvnEnt_Carrosseries", function()
		local ok, err = pcall(avancer)
		if not ok then
			ErrorNoHalt("[Entreprises] carrosserie : " .. tostring(err) .. "\n")
			if enCours and VC.Carros[enCours.id] then VC.Carros[enCours.id].etat = "echec" end
			enCours = nil
		end
	end) end
end
VC.Ronde = ronde
timer.Create("KvnEnt_VehiculesRonde", 0.5, 0, function()
	local ok, err = pcall(ronde)
	if not ok then ErrorNoHalt("[Entreprises] véhicules, ronde : " .. tostring(err) .. "\n") end
end)

hook.Add("OnEntityCreated", "KvnEnt_Vehicules", function(ent)
	if IsValid(ent) and ent:GetClass() == "prop_vehicle_jeep" then VC.Connus[ent] = true end
end)
hook.Add("EntityRemoved", "KvnEnt_Vehicules", function(ent)
	VC.Connus[ent] = nil
end)

for _, e in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
	VC.Connus[e] = true
	if e.kvnPeinture then retirerPeinture(e) end
end


if concommand then
	concommand.Add("kvn_ent_livrees", function()
		local C = CV() or {}
		local nc, txt = 0, {}
		for id, c in pairs(VC.Carros) do
			nc = nc + 1
			txt[#txt + 1] = string.format("%s %s %d tri %d sommets (%.0f ms en %d images)", id, c.etat, c.ntri or 0, c.sommets or 0,
				c.ms or 0, c.images or 0)
		end
		print(string.format("[Entreprises] livrées : %d véhicules peints, %d dessins (image %d) ; %d carrosseries (max %d), préparation : pire image %.1f ms : %s",
			MES.vehicules, MES.dessins, MES.image, nc, C.CarrosseriesMax or 0, MES.pireMs or 0, table.concat(txt, ", ")))
	end)
end


function VC.Neons()
	local t = CurTime()
	for _, p in ipairs(VC.Proches) do
		if IsValid(p.veh) then
			local d = DynamicLight(p.veh:EntIndex() + 8192)
			if d then
				d.pos = p.veh:GetPos()
				d.r, d.g, d.b = p.bande.r, p.bande.g, p.bande.b
				d.brightness = 4
				d.Decay = 1000
				d.Size = 140
				d.DieTime = t + 0.2
			end
		end
	end
end






function VC.HabillerApercu(ent, dom, id, c1, c2)
	local C = CV()
	local m = C and C.Modeles and C.Modeles[id]
	if not (IsValid(ent) and m and m.cadre) then return false end
	local carro = carrosserie(id, ent)
	if #VC.File > 0 then hook.Add("Think", "KvnEnt_Carrosseries", function() pcall(avancer) end) end
	if not carro then return false end
	local f = { dom = dom, c1 = tonumber(c1) or 1, c2 = tonumber(c2) or 3 }
	ent.kvnApercu = { carro = carro, corps = matCorps(f.c1), bande = matCouche(dom, "bande", f.c2), decor = matCouche(dom, "decor"),
		mBande = carro.couches and carro.couches[dom .. "_bande"] or carro.morceaux,
		mDecor = carro.couches and carro.couches[dom .. "_decor"] or carro.morceaux }

	for s in pairs(carro.slots) do ent:SetSubMaterial(s, "!" .. MAT.vide:GetName()) end
	return true
end

function VC.DessinerApercu(ent)
	local a = IsValid(ent) and ent.kvnApercu
	if not a then return end
	dessinerMorceaux(ent, a.carro.morceaux, a.corps)
	if a.bande then dessinerMorceaux(ent, a.mBande, a.bande) end
	if a.decor then dessinerMorceaux(ent, a.mDecor, a.decor) end
end



VC.Etat = VC.Etat or nil
VC.Ops = { SORTIR = 1, RANGER = 2, COULEURS = 3, ACHETER = 4, KLAXON = 5, ETAT = 6 }
VC.Quoi = { flocage = 1, pack = 2, jantes = 3, neons = 4, klaxon = 5 }

function VC.Ordre(op, a, b, c)
	net.Start(NET)
	net.WriteUInt(op, 3)
	net.WriteUInt(math.Clamp(math.floor(tonumber(a) or 0), 0, 7), 3)
	net.WriteUInt(math.Clamp(math.floor(tonumber(b) or 0), 0, 15), 4)
	net.WriteUInt(math.Clamp(math.floor(tonumber(c) or 0), 0, 15), 4)
	net.SendToServer()
end

local function versPage(genre, donnees)
	local O = E.Ordi
	if O and isfunction(O.VersPage) then O.VersPage(genre, donnees) end
end

net.Receive(NET, function()
	local op = net.ReadUInt(3)
	if op == 1 then
		local e = { domaine = net.ReadString(), niveau = net.ReadUInt(6), sorti = net.ReadUInt(3), paliers = {} }
		local C = CV()
		for i = 1, 5 do
			local p = { debloque = net.ReadBool(), floque = net.ReadBool(), carrosserie = net.ReadUInt(4), bande = net.ReadUInt(4),
				modele = net.ReadString() }
			local m = C and C.Modeles and C.Modeles[p.modele]
			p.nomModele = m and m.nom or ""
			p.gabarit = (m and m.cadre and C.Livrees and C.Livrees[e.domaine]) and true or false
			p.niveau = (E.Config and E.Config.Progression and E.Config.Progression.tenues_vehicules or {})[i]
			e.paliers[i] = p
		end
		e.options = { jantes = net.ReadBool(), neons = net.ReadBool(), klaxon = net.ReadUInt(3) }
		e.prix = {}
		for _, quoi in ipairs({ "flocage", "pack", "jantes", "neons", "klaxon" }) do e.prix[quoi] = net.ReadUInt(16) end
		if C then
			e.couleurs = {}
			for i, c in ipairs(C.Couleurs) do e.couleurs[i] = { nom = c.nom, r = c.c.r, g = c.c.g, b = c.c.b } end
			e.klaxons = {}
			for i, k in ipairs(C.Klaxons) do e.klaxons[i] = k.nom end
			e.livree = C.Livrees and C.Livrees[e.domaine]
		end
		VC.Etat = e
		hook.Run("KvnEnt_VehiculeEtat", e)
		versPage("vehicule", e)
	elseif op == 2 then
		local r = { ok = net.ReadBool(), texte = net.ReadString() }
		hook.Run("KvnEnt_VehiculeReponse", r)
		versPage("vehicule_reponse", r)
	end
end)




VC.Actions = {
	vehicule_sortir = function(d) VC.Ordre(VC.Ops.SORTIR, d.palier) end,
	vehicule_ranger = function() VC.Ordre(VC.Ops.RANGER) end,
	vehicule_couleurs = function(d) VC.Ordre(VC.Ops.COULEURS, d.palier, d.carrosserie, d.bande) end,
	vehicule_acheter = function(d) if VC.Quoi[d.quoi] then VC.Ordre(VC.Ops.ACHETER, VC.Quoi[d.quoi], d.palier) end end,
	vehicule_klaxon = function(d) VC.Ordre(VC.Ops.KLAXON, d.choix) end,
	vehicule_etat = function() VC.Ordre(VC.Ops.ETAT) end,
}
hook.Add("KvnEnt_OrdiAction", "KvnEnt_Vehicules", function(nom, json)
	local f = VC.Actions[nom]
	if not f then return end
	local d = isstring(json) and json ~= "" and util.JSONToTable(json) or {}
	f(istable(d) and d or {})
end)

