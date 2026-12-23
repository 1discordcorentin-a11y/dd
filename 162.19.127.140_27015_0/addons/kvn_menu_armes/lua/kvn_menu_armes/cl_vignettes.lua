-- oink.industries
-- lua source: addons/kvn_menu_armes/lua/kvn_menu_armes/cl_vignettes.lua



















KVN_MA = KVN_MA or {}
local M = KVN_MA
M.Vignettes = M.Vignettes or {}
local V = M.Vignettes

M.Reglages({
	["vig.active"] = 1,
	["vig.parImage"] = 6,
	["vig.budget"] = 4,
	["vig.crochet"] = 0,

	["vig.fov"] = 26,
	["vig.remplir"] = 0.88,
	["vig.lacet"] = 32,



	["vig.lacet.long"] = 56,
	["vig.lacet.bouche"] = -36,
	["vig.lacet.canon"] = -30,
	["vig.lacet.souscanon"] = -30,
	["vig.lacet.laser"] = -34,
	["vig.lacet.crosse"] = 30,
	["vig.lacet.chargeur"] = -28,
	["vig.lacet.poignee"] = 28,
	["vig.tangage"] = 16,
	["vig.arme.lacet"] = -16,
	["vig.arme.tangage"] = 8,
	["vig.arme.remplir"] = 0.94,
	["vig.alpha"] = 1,


	["lum.ambiante"] = 0.6,
	["lum.cle"] = 6.5,
	["lum.contre"] = 4,
	["lum.contre.teinte"] = 1,
	["lum.debouche"] = 1.3,
	["lum.haut"] = 0.6,
	["lum.ton"] = 1,
	["vig.reflets"] = 0.85,





	["vig.cle"] = 1.3, ["vig.contre"] = 2.5, ["vig.ambiante"] = 0.5, ["vig.debouche"] = 0.62,



	["lum.expo"] = 0.5,
	["lum.expo.ref"] = 0.02,
	["lum.expo.max"] = 4,
	["vig.verre"] = 1,


	["vig.cache"] = 2.5,
})
local R = M.R



local BOITE = {
	{ BOX_FRONT, Vector(1, 0, 0) }, { BOX_BACK, Vector(-1, 0, 0) }, { BOX_RIGHT, Vector(0, 1, 0) },
	{ BOX_LEFT, Vector(0, -1, 0) }, { BOX_TOP, Vector(0, 0, 1) }, { BOX_BOTTOM, Vector(0, 0, -1) },
}

local function direction(ang, fond, gauche, haut)


	local d = ang:Forward() * fond - ang:Right() * gauche + ang:Up() * haut
	d:Normalize()
	return -d
end

local lampes = {
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = Vector(1, 0, 0), pos = Vector(0, 0, 0), range = 0,
		quadraticFalloff = 0, linearFalloff = 0, constantFalloff = 1 },
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = Vector(1, 0, 0), pos = Vector(0, 0, 0), range = 0,
		quadraticFalloff = 0, linearFalloff = 0, constantFalloff = 1 },
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = Vector(1, 0, 0), pos = Vector(0, 0, 0), range = 0,
		quadraticFalloff = 0, linearFalloff = 0, constantFalloff = 1 },
}






function V.Eclairer(ang, force, contreJour, kCle, kAmbiante, kDebouche)
	force = force or 1
	render.SuppressEngineLighting(true)
	local amb = R["lum.ambiante"] * force * (kAmbiante or 1)
	local ciel = R["lum.haut"] * force
	local haut = ang:Up()
	for _, b in ipairs(BOITE) do
		local k = math.max(0, b[2]:Dot(haut))
		render.SetModelLighting(b[1], amb + ciel * k, amb + ciel * k, amb + ciel * k * 1.06)
	end
	local cle, contre, deb = R["lum.cle"] * force * (kCle or 1), R["lum.contre"] * force * (contreJour or 1), R["lum.debouche"] * force * (kDebouche or 1)

	lampes[1].dir = direction(ang, -1.0, 0.75, 1.15)
	lampes[1].color = Vector(cle, cle * 0.97, cle * 0.92)

	lampes[2].dir = direction(ang, 0.9, -1.0, 0.55)
	local teinte = math.Clamp(R["lum.contre.teinte"], 0, 1)
	lampes[2].color = Vector(contre * (1 - 0.65 * teinte), contre * (1 - 0.05 * teinte), contre * (1 - 0.10 * teinte))

	lampes[3].dir = direction(ang, -0.7, -1.0, -0.35)
	lampes[3].color = Vector(deb * 0.85, deb * 0.95, deb)
	render.SetLocalModelLights(lampes)
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
end

function V.FinEclairer()
	render.SetLocalModelLights({})
	render.SuppressEngineLighting(false)
end





local DRAPEAUX = bit.bor(4, 8, 256, 512)
local MATS = {}

local function materiau(rt)
	local nom = rt:GetName()
	local m = MATS[nom]
	if not m then
		m = CreateMaterial("kvn_ma_mat_" .. nom, "UnlitGeneric", {
			["$basetexture"] = nom,
			["$translucent"] = "1",
			["$vertexcolor"] = "1",
			["$vertexalpha"] = "1",
			["$ignorez"] = "1",
			["$nolod"] = "1",
		})
		MATS[nom] = m
	end
	return m
end

local function cible(nom, l, h, profondeur)


	l = math.ceil(l / 128) * 128
	h = math.ceil(h / 64) * 64
	local rt = GetRenderTargetEx(nom .. "_" .. l .. "x" .. h, l, h, RT_SIZE_OFFSCREEN, profondeur and MATERIAL_RT_DEPTH_SEPARATE or MATERIAL_RT_DEPTH_NONE,
		DRAPEAUX, 0, IMAGE_FORMAT_BGRA8888)
	if not rt then return nil end
	return rt, rt:Width(), rt:Height()
end



V.Formats = {
	piece = { l = 160, h = 116 },
	arme = { l = 232, h = 96 },
}
local MAX_VIGNETTES = 200

local function taillesDe(format)
	local f = V.Formats[format] or V.Formats.piece
	local s = ScrH() / 1080

	local l, h = math.max(8, math.floor(f.l * s + 0.5)), math.max(8, math.floor(f.h * s + 0.5))
	return l, h
end


function V.Taille(format) return taillesDe(format) end






local reperes = {}

local function sequenceRepos(arme, ent)
	local seq
	local ok = pcall(function()
		local anim = arme:TranslateAnimation("idle")
		local ae = arme:GetAnimationEntry(anim)
		local source = ae and ae.Source
		if istable(source) then source = source[1] end
		if isstring(source) then seq = ent:LookupSequence(source) end
	end)
	if not ok or not seq or seq < 0 then seq = ent:LookupSequence("idle") end
	return seq
end

local function modeleArme(arme, angle)
	local ent = ClientsideModel(arme.ViewModel, RENDERGROUP_OTHER)
	if not IsValid(ent) then return nil end
	ent:SetNoDraw(true)
	ent:SetPos(vector_origin)
	ent:SetAngles(angle)
	ent:SetRenderOrigin(vector_origin)
	ent:SetRenderAngles(angle)
	local seq = sequenceRepos(arme, ent)
	if seq and seq >= 0 then ent:ResetSequence(seq) end
	ent:SetCycle(0)
	ent:SetPoseParameter("sights", 1)
	return ent
end


local repereRate = {}
function V.Repere(arme)
	local classe = arme:GetClass()
	local r = reperes[classe]
	if r then return r end

	local rate = repereRate[classe]
	if rate and RealTime() - rate.quand < 0.25 then return rate.r end

	local cang = arme.CustomizeAng or Angle(90, 0, 0)
	local a = Angle(0, 0, 0)
	a:RotateAroundAxis(Vector(0, 0, 1), cang.p)
	a:RotateAroundAxis(Vector(0, -1, 0), cang.y)
	a:RotateAroundAxis(Vector(1, 0, 0), cang.r)
	r = { angle = a, os = {} }
	local ent = modeleArme(arme, a)
	if ent then

		ent:InvalidateBoneCache()
		ent:SetupBones()
		for i = 0, (ent:GetBoneCount() or 0) - 1 do
			local nom = ent:GetBoneName(i)
			local m = ent:GetBoneMatrix(i)
			if nom and m then r.os[string.lower(nom)] = { pos = m:GetTranslation(), ang = m:GetAngles() } end
		end
		ent:Remove()
	end

	if next(r.os) ~= nil then
		reperes[classe] = r
		repereRate[classe] = nil
	else
		repereRate[classe] = { quand = RealTime(), r = r }
	end
	return r
end








local caches = {}
function V.OsCaches(arme)
	local classe = arme:GetClass()
	if caches[classe] then return caches[classe] end
	local c = {}
	local rep = V.Repere(arme)
	local T = KVN_MA_BORNES and KVN_MA_BORNES[string.lower(arme.ViewModel or "")]
	if not (T and rep and next(rep.os) ~= nil) then return c end
	local vus = {}
	for _, nom in ipairs(T.loin or {}) do
		vus[nom] = true
		c[#c + 1] = nom
	end
	local ref = T.os and rep.os[string.lower(T.os)]
	if ref and R["vig.cache"] > 0 then
		for nom, rel in pairs(T.p or {}) do
			local o = rep.os[nom]
			if o and not vus[nom] then
				local ici = WorldToLocal(o.pos, Angle(0, 0, 0), ref.pos, ref.ang)
				if ici:Distance(Vector(rel[1], rel[2], rel[3])) > R["vig.cache"] then c[#c + 1] = nom end
			end
		end
	end
	caches[classe] = c
	return c
end



function V.CacherOs(ent, arme)
	for _, nom in ipairs(V.OsCaches(arme)) do
		local i = ent:LookupBone(nom)
		if i then ent:ManipulateBoneScale(i, vector_origin) end
	end
end



function V.AngleMontee(bang, off)
	local a = Angle(bang.p, bang.y, bang.r)
	local f, r, u = a:Forward(), a:Right(), a:Up()
	a:RotateAroundAxis(f, off.r)
	a:RotateAroundAxis(r, off.p)
	a:RotateAroundAxis(u, off.y)
	return a
end



local function coins(b)
	return {
		Vector(b[1], b[2], b[3]), Vector(b[4], b[2], b[3]), Vector(b[1], b[5], b[3]), Vector(b[4], b[5], b[3]),
		Vector(b[1], b[2], b[6]), Vector(b[4], b[2], b[6]), Vector(b[1], b[5], b[6]), Vector(b[4], b[5], b[6]),
	}
end

local function unir(a, b)
	if not a then return { b[1], b[2], b[3], b[4], b[5], b[6] } end
	return { math.min(a[1], b[1]), math.min(a[2], b[2]), math.min(a[3], b[3]), math.max(a[4], b[4]), math.max(a[5], b[5]), math.max(a[6], b[6]) }
end
V.Unir = unir



function V.Bornes(modele, choix)
	local t = KVN_MA_BORNES and KVN_MA_BORNES[string.lower(modele or "")]
	if not t then return nil end
	local b
	for g, liste in ipairs(t.g) do
		local k = (choix and choix[g - 1]) or 0
		local c = liste[k + 1]
		if c then b = unir(b, c) end
	end
	return b, t.os
end


function V.Clarte(modele)
	local t = KVN_MA_BORNES and KVN_MA_BORNES[string.lower(modele or "")]
	return t and t.c or nil
end


function V.Pose(clarte)
	local g = R["lum.expo"]
	if not clarte or clarte <= 0 or g <= 0 then return 1 end
	local borne = math.max(1, R["lum.expo.max"])
	return math.Clamp((R["lum.expo.ref"] / clarte) ^ g, 1 / borne, borne)
end


function V.BornesChoix(modele, groupe, choix)
	local t = KVN_MA_BORNES and KVN_MA_BORNES[string.lower(modele or "")]
	local liste = t and t.g[groupe + 1]
	return liste and liste[choix + 1] or nil
end

local function choixDeChaine(chaine)
	local c = {}
	if isstring(chaine) then
		for i = 1, #chaine do c[i - 1] = tonumber(string.sub(chaine, i, i)) or 0 end
	end
	return c
end



local travail = {}
V.Entrees = V.Entrees or {}
V.Generation = V.Generation or 1
V.Compte = 0
local file_ = {}
local horloge = 0

local ang0 = Angle(0, 0, 0)



local function cadrer(points, lacet, tangage, l, h, remplir)
	local ang = Angle(tangage, lacet, 0)
	local f, d, u = ang:Forward(), ang:Right(), ang:Up()
	local minf, maxf, mind, maxd, minu, maxu = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	for _, p in ipairs(points) do
		local a, b, c = p:Dot(f), p:Dot(d), p:Dot(u)
		minf, maxf = math.min(minf, a), math.max(maxf, a)
		mind, maxd = math.min(mind, b), math.max(maxd, b)
		minu, maxu = math.min(minu, c), math.max(maxu, c)
	end
	local centre = f * ((minf + maxf) / 2) + d * ((mind + maxd) / 2) + u * ((minu + maxu) / 2)
	local demiL, demiH, demiP = (maxd - mind) / 2, (maxu - minu) / 2, (maxf - minf) / 2
	local tanL = math.tan(math.rad(R["vig.fov"]) / 2)
	local tanH = tanL * h / l
	local dist = math.max(demiL / tanL, demiH / tanH, 0.01) / remplir + demiP
	local pos = centre - f * dist
	return pos, ang, math.max(1, dist - demiP * 2 - 8), dist + demiP * 2 + 64
end

local function appliquerGroupes(ent, chaine, groupes)
	if isstring(chaine) and chaine ~= "" then ent:SetBodyGroups(chaine) end
	for _, g in ipairs(groupes or {}) do
		if isnumber(g[1]) then ent:SetBodygroup(g[1], g[2] or 0) end
	end
end


local function preparer(spec)
	local arme = spec.arme
	if not IsValid(arme) then return nil end
	local repere = V.Repere(arme)
	if spec.genre == "arme" then

		local ent = modeleArme(arme, repere.angle)
		if not ent then return nil end
		V.CacherOs(ent, arme)
		appliquerGroupes(ent, arme.DefaultBodygroups, spec.groupes)
		for i, m in pairs(spec.matieres or {}) do ent:SetSubMaterial(i, m) end
		local choix = choixDeChaine(arme.DefaultBodygroups)
		for _, g in ipairs(spec.groupes or {}) do choix[g[1]] = g[2] or 0 end
		local b, nomOs = V.Bornes(arme.ViewModel, choix)
		local seul = false
		if spec.seul and spec.groupes then




			local T = KVN_MA_BORNES and KVN_MA_BORNES[string.lower(arme.ViewModel or "")]
			local miens, vides = {}, {}
			for _, g in ipairs(spec.groupes) do miens[g[1]] = true end
			seul = T ~= nil
			for g, liste in ipairs(T and T.g or {}) do
				if not miens[g - 1] then
					local vide
					for k, c in ipairs(liste) do if c == false then vide = k - 1 end end
					if vide == nil then seul = false else vides[g - 1] = vide end
				end
			end
			if seul then
				for g, k in pairs(vides) do ent:SetBodygroup(g, k) end
				b = nil
				for _, g in ipairs(spec.groupes) do
					local c = V.BornesChoix(arme.ViewModel, g[1], g[2] or 0)
					if c then b = unir(b, c) end
				end
			end
		end
		ent:SetupBones()
		if spec.fenetre then b = spec.fenetre end


		if spec.fenetre and spec.os then nomOs = spec.os end
		local clarte = spec.clarte or V.Clarte(arme.ViewModel)
		local points
		local idx = nomOs and ent:LookupBone(nomOs)
		local mat = idx and ent:GetBoneMatrix(idx)
		if b and mat then
			local bp, ba = mat:GetTranslation(), mat:GetAngles()
			points = {}
			for i, c in ipairs(coins(b)) do points[i] = LocalToWorld(c, ang0, bp, ba) end
		else
			local mn, mx = ent:GetModelRenderBounds()
			points = {}
			for i, c in ipairs(coins({ mn.x, mn.y, mn.z, mx.x, mx.y, mx.z })) do points[i] = LocalToWorld(c, ang0, vector_origin, repere.angle) end
		end
		if seul and b then

			local lacet = R["vig.lacet." .. tostring(spec.emplacement)] or R["vig.lacet"]
			local d = { b[4] - b[1], b[5] - b[2], b[6] - b[3] }
			table.sort(d)
			local k = math.Clamp((d[3] / math.max(0.01, d[2]) - 1.6) / 2.4, 0, 1)
			lacet = lacet + (R["vig.lacet.long"] * (lacet < 0 and -1 or 1) - lacet) * k
			return ent, points, lacet, R["vig.tangage"], R["vig.remplir"], clarte
		end
		return ent, points, R["vig.arme.lacet"], R["vig.arme.tangage"], R["vig.arme.remplir"], clarte
	end

	local ent = ClientsideModel(spec.modele, RENDERGROUP_OTHER)
	if not IsValid(ent) then return nil end
	ent:SetNoDraw(true)
	if spec.peau then ent:SetSkin(spec.peau) end
	if isstring(spec.corps) and spec.corps ~= "" then ent:SetBodyGroups(spec.corps) end
	if spec.matiere then
		for i = 0, 4 do ent:SetSubMaterial(i, spec.matiere) end
	end
	if spec.verre and R["vig.verre"] == 1 then ent:SetSubMaterial(spec.verre, "vgui/black") end
	local os_ = repere.os[string.lower(spec.os or "")]
	local bang = os_ and os_.ang or repere.angle
	local aang = V.AngleMontee(bang, spec.angle or ang0)

	if spec.libre then aang = Angle(0, 0, 0) end
	ent:SetPos(vector_origin)
	ent:SetAngles(aang)
	ent:SetRenderOrigin(vector_origin)
	ent:SetRenderAngles(aang)
	ent:SetupBones()
	local b, nomOs = V.Bornes(spec.modele, choixDeChaine(spec.corps))
	local points = {}
	local idx = nomOs and ent:LookupBone(nomOs)
	local mat = idx and ent:GetBoneMatrix(idx)
	if b and mat then
		local bp, ba = mat:GetTranslation(), mat:GetAngles()
		for i, c in ipairs(coins(b)) do points[i] = LocalToWorld(c, ang0, bp, ba) end
	else
		local mn, mx = ent:GetModelRenderBounds()
		for i, c in ipairs(coins({ mn.x, mn.y, mn.z, mx.x, mx.y, mx.z })) do points[i] = LocalToWorld(c, ang0, vector_origin, aang) end
	end
	local lacet = R["vig.lacet." .. tostring(spec.emplacement)] or R["vig.lacet"]
	if b then

		local d = { b[4] - b[1], b[5] - b[2], b[6] - b[3] }
		table.sort(d)
		local allonge = d[3] / math.max(0.01, d[2])
		local k = math.Clamp((allonge - 1.6) / 2.4, 0, 1)
		local long = R["vig.lacet.long"] * (lacet < 0 and -1 or 1)
		lacet = lacet + (long - lacet) * k
	end

	if spec.cote == -1 then lacet = lacet + 180 end
	return ent, points, lacet, R["vig.tangage"], R["vig.remplir"], V.Clarte(spec.modele)
end


local matOpaque, matInvisible
local function matieresAlpha()
	if not matOpaque then
		matOpaque = CreateMaterial("kvn_ma_alpha_opaque", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$model"] = "1" })
		matInvisible = CreateMaterial("kvn_ma_alpha_rien", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$model"] = "1", ["$translucent"] = "1", ["$alpha"] = "0" })
	end
	return "!kvn_ma_alpha_opaque", "!kvn_ma_alpha_rien"
end

local function rendre(e)
	local spec = e.spec
	local l, h = taillesDe(spec.format)
	local l2, h2, l4, h4 = l * 2, h * 2, l * 4, h * 4
	local tr = travail[spec.format or "piece"]
	if not tr or tr.l4 ~= l4 or tr.h4 ~= h4 then
		local rt, a, b = cible("kvn_ma_travail", l4, h4, true)
		if not rt or a < l4 or b < h4 then return false, "texture de travail refusee" end
		tr = { rt = rt, a = a, b = b, l4 = l4, h4 = h4 }
		travail[spec.format or "piece"] = tr
	end
	if not e.rt or e.l2 ~= l2 or e.h2 ~= h2 then
		local rt, a, b
		if V.Compte >= MAX_VIGNETTES then


			local vieux
			for _, o in pairs(V.Entrees) do
				if o ~= e and o.rt and o.l2 == l2 and o.h2 == h2 and (not vieux or o.vu < vieux.vu) then vieux = o end
			end
			if not vieux or horloge - vieux.vu < 120 then return false, "trop de photos" end
			rt, a, b = vieux.rt, vieux.a, vieux.b
			vieux.rt, vieux.mat, vieux.pret, vieux.generation = nil, nil, false, 0
		else
			V.Compte = V.Compte + 1
			rt, a, b = cible("kvn_ma_vig_" .. V.Compte, l2, h2, false)
		end
		if not rt or a < l2 or b < h2 then return false, "texture refusee" end
		e.rt, e.a, e.b, e.l2, e.h2 = rt, a, b, l2, h2
		e.mat = materiau(rt)
	end
	local ent, points, lacet, tangage, remplir, clarte



	local scene
	if spec.genre == "scene" then
		local ok, r = pcall(spec.scene)
		if not ok or not istable(r) then return false, "scene : " .. tostring(r) end
		scene = r
		points, clarte = scene.points, scene.clarte
		lacet, tangage, remplir = scene.lacet or R["vig.arme.lacet"], scene.tangage or R["vig.arme.tangage"], scene.remplir or R["vig.arme.remplir"]
		if not points or #points == 0 then
			pcall(scene.finir)
			return false, "scene sans points"
		end
	else
		ent, points, lacet, tangage, remplir, clarte = preparer(spec)
		if not ent then return false, "modele introuvable" end
	end
	local pos, ang, pres, loin = cadrer(points, lacet, tangage, l4, h4, remplir)
	local force = V.Pose(clarte)


	render.PushRenderTarget(tr.rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0, true, true)
	local ton
	if R["lum.ton"] == 1 then
		ton = render.GetToneMappingScaleLinear()
		render.SetToneMappingScaleLinear(Vector(1, 1, 1))
	end

	cam.Start({ type = "3D", origin = pos, angles = ang, fov = R["vig.fov"], x = 0, y = 0, w = l4, h = h4, aspect = l4 / h4, znear = pres, zfar = loin })

	local brouillard = render.GetFogMode()
	local ok, err = pcall(function()
		render.FogMode(MATERIAL_FOG_NONE)

		render.SetWriteDepthToDestAlpha(false)
		V.Eclairer(ang, force, R["vig.contre"], R["vig.cle"], R["vig.ambiante"], R["vig.debouche"])
		if scene then
			scene.dessiner(math.Clamp(R["vig.reflets"], 0, 1))
			if R["vig.alpha"] == 1 then

				local opaque, invisible = matieresAlpha()
				render.OverrideColorWriteEnable(true, false)
				cam.IgnoreZ(true)
				scene.alpha(opaque, invisible)
				cam.IgnoreZ(false)
				render.OverrideColorWriteEnable(false, false)
			end
			return
		end



		ent.m_Arc9EnvMapTint = math.Clamp(R["vig.reflets"], 0, 1)
		if spec.silhouette then


			matieresAlpha()
			render.MaterialOverride(matOpaque)
			ent:DrawModel()
			render.MaterialOverride(nil)
		else
			ent:DrawModel()
		end






		if R["vig.alpha"] == 1 then
			local opaque, invisible = matieresAlpha()
			for i, chemin in ipairs(ent:GetMaterials() or {}) do
				local mat = Material(chemin)
				local drapeaux = (mat and not mat:IsError() and mat:GetInt("$flags")) or 0

				local vitre = bit.band(drapeaux, 2097152 + 16384 + 256) ~= 0
				ent:SetSubMaterial(i - 1, vitre and invisible or opaque)
			end
			render.OverrideColorWriteEnable(true, false)
			cam.IgnoreZ(true)
			ent:DrawModel()
			cam.IgnoreZ(false)
			render.OverrideColorWriteEnable(false, false)
		end
	end)
	cam.IgnoreZ(false)
	render.OverrideColorWriteEnable(false, false)
	render.MaterialOverride(nil)
	V.FinEclairer()
	render.SetWriteDepthToDestAlpha(true)
	if brouillard then render.FogMode(brouillard) end
	cam.End3D()
	if ton then render.SetToneMappingScaleLinear(ton) end
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()
	if scene then pcall(scene.finir) else ent:Remove() end
	if not ok then return false, tostring(err) end


	render.PushRenderTarget(e.rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0)
	cam.Start2D()
	render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
	surface.SetMaterial(materiau(tr.rt))
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRectUV(0, 0, l2, h2, 0, 0, l4 / tr.a, h4 / tr.b)
	render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()
	e.u, e.v = l2 / e.a, h2 / e.b
	return true
end






function V.Demander(spec, enFond)
	local e = V.Entrees[spec.cle]
	if not e then
		e = { spec = spec, generation = 0, essais = 0, vu = horloge - 1000 }
		V.Entrees[spec.cle] = e
	elseif e.spec.arme ~= spec.arme then


		e.spec = spec
		e.essais = 0
	end
	if not enFond then e.vu = horloge end
	if e.generation ~= V.Generation and not e.enFile and e.essais < 3 then
		e.enFile = true
		file_[#file_ + 1] = e
	end
	return e
end




function V.Poser(e, cx, cy, mw, mh, alpha, couleur)
	if not (e and e.mat and e.pret) then return false end
	alpha = alpha or 255
	if alpha <= 0 then return true end
	local l, h = e.l2 / 2, e.h2 / 2
	local k = math.min(mw / l, mh / h)

	if k > 0.97 and k < 1.03 then k = 1 end
	local w, hh = math.floor(l * k + 0.5), math.floor(h * k + 0.5)
	local x, y = math.floor(cx - w / 2 + 0.5), math.floor(cy - hh / 2 + 0.5)

	surface.SetMaterial(e.mat)
	if couleur then
		surface.SetDrawColor(couleur.r * alpha / 255, couleur.g * alpha / 255, couleur.b * alpha / 255, alpha)
	else
		surface.SetDrawColor(alpha, alpha, alpha, alpha)
	end
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	surface.DrawTexturedRectUV(x, y, w, hh, 0, 0, e.u, e.v)
	render.OverrideBlend(false)
	return true
end


function V.PoserOmbre(e, cx, cy, mw, mh, alpha)
	if not (e and e.mat and e.pret) or alpha <= 0 then return end
	local l, h = e.l2 / 2, e.h2 / 2
	local k = math.min(mw / l, mh / h)
	if k > 0.97 and k < 1.03 then k = 1 end
	local w, hh = math.floor(l * k + 0.5), math.floor(h * k + 0.5)
	local x, y = math.floor(cx - w / 2 + 0.5), math.floor(cy - hh / 2 + 0.5)
	surface.SetMaterial(e.mat)

	surface.SetDrawColor(0, 0, 0, alpha)
	render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	surface.DrawTexturedRectUV(x, y, w, hh, 0, 0, e.u, e.v)
	render.OverrideBlend(false)
end


function V.Refaire()
	V.Generation = V.Generation + 1
	reperes = {}
	caches = {}
	for _, e in pairs(V.Entrees) do e.essais = 0 end
end




local function rendreLaFile(crochet)
	if R["vig.crochet"] ~= crochet then return end
	horloge = horloge + 1
	if #file_ == 0 or R["vig.active"] ~= 1 then return end
	local n = math.max(1, math.floor(R["vig.parImage"]))
	local debut = SysTime()
	for k = 1, n do



		if k > 1 and (SysTime() - debut) * 1000 > R["vig.budget"] then break end

		local meilleur, rang
		for i, e in ipairs(file_) do
			if not meilleur or e.vu > meilleur.vu then meilleur, rang = e, i end
		end
		if not meilleur then break end



		local visible = meilleur.vu >= horloge - 2
		if not visible and (k > 1 or horloge < (V.Repos or 0)) then break end
		table.remove(file_, rang)
		meilleur.enFile = nil
		local P = M.Profil
		local t0 = SysTime()
		local ok, fait, err = pcall(rendre, meilleur)
		local dt = SysTime() - t0
		if dt > 0.008 then V.Repos = horloge + (visible and 1 or 8) end
		if P then
			P.photoN, P.photoSomme, P.photoPire = P.photoN + 1, P.photoSomme + dt, math.max(P.photoPire, dt)
			if dt > 0.008 then P.photoLentes = P.photoLentes + 1 end
		end
		if ok and fait then
			meilleur.generation = V.Generation
			if not meilleur.pret then meilleur.quand = RealTime() end
			meilleur.pret = true
			meilleur.essais = 0
			V.Faites = (V.Faites or 0) + 1
		else
			meilleur.essais = meilleur.essais + 1
			meilleur.erreur = tostring(ok and err or fait)
			V.Erreur = meilleur.spec.cle .. " : " .. meilleur.erreur

			render.SuppressEngineLighting(false)
		end
	end
end

hook.Add("PostRender", "kvn_menu_armes_vignettes", function() rendreLaFile(0) end)
hook.Add("PreRender", "kvn_menu_armes_vignettes", function() rendreLaFile(1) end)
hook.Add("PreDrawHUD", "kvn_menu_armes_vignettes", function() rendreLaFile(2) end)

hook.Add("OnScreenSizeChanged", "kvn_menu_armes_vignettes", function() V.Refaire() end)


local focus = true
timer.Create("kvn_menu_armes_vignettes_focus", 0.5, 0, function()
	local f = system.HasFocus()
	if f and not focus then V.Refaire() end
	focus = f
end)

