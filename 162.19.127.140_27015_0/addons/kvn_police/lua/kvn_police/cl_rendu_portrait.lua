-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_rendu_portrait.lua

















KvnPolice = KvnPolice or {}
local R = KvnPolice.Rendu or {}
KvnPolice.Rendu = R

local file_ = {}
local cache = {}
local rtSS, rtFinal, matSS
local photographe
local DRAPEAUX_RT = 4 + 8 + 256 + 512
local SS = 512
local CRANE, MENTON = 8.2, -2.6

local function cibles()
	if rtSS then return end
	rtSS = GetRenderTargetEx("kvn_police_portrait_ss", SS, SS, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, DRAPEAUX_RT, 0, IMAGE_FORMAT_RGBA8888)
	rtFinal = GetRenderTargetEx("kvn_police_portrait_final", 512, 1024, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, DRAPEAUX_RT, 0, IMAGE_FORMAT_RGBA8888)
	matSS = CreateMaterial("kvn_police_portrait_ss", "UnlitGeneric", { ["$basetexture"] = rtSS:GetName(), ["$vertexcolor"] = 1 })
	matSS:SetTexture("$basetexture", rtSS)
end



local convention
local function mesurerConvention()
	if convention then return end
	local w, h = ScrW(), ScrH()
	cam.Start3D(vector_origin, angle_zero, 60, 0, 0, w, h)
	local p = Vector(100, 0, 100 * math.tan(math.rad(10))):ToScreen()
	cam.End3D()
	local fv = (h / 2 - p.y) / math.tan(math.rad(10))
	if fv <= 0 then convention = "43" return end
	local r = ((h / 2) / fv) / math.tan(math.rad(30))
	convention = math.abs(r - 0.75) <= math.abs(r - h / w) and "43" or "reel"
end

local function fovPour(verticalDeg, w, h)
	local r = (convention == "reel") and (h / w) or 0.75
	return math.deg(2 * math.atan(math.tan(math.rad(verticalDeg / 2)) / r))
end


R.MesurerConvention = mesurerConvention
R.FovPour = fovPour

local function appliquerBodygroups(e, bg)
	for i = 0, e:GetNumBodyGroups() - 1 do e:SetBodygroup(i, 0) end
	if type(bg) ~= "string" then return end
	for i = 1, #bg do
		local c = bg:sub(i, i)
		local v = tonumber(c) or (c:match("%l") and (string.byte(c) - 87)) or 0
		e:SetBodygroup(i - 1, v)
	end
end

local SEQUENCES = { "idle_all_01", "idle_all_02", "pose_standing_01", "idle_subtle", "idle_passive", "idle" }
local function poser(e)
	for _, nom in ipairs(SEQUENCES) do
		local s = e:LookupSequence(nom)
		if s and s >= 0 then e:ResetSequence(s) e:SetCycle(0.15) return end
	end
	e:ResetSequence(0)
end

local function modelePhoto(t)
	util.PrecacheModel(t.modele)
	if not IsValid(photographe) then
		photographe = ClientsideModel(t.modele, RENDERGROUP_OPAQUE)
		if not IsValid(photographe) then return nil end
		photographe:SetNoDraw(true)
	end
	local e = photographe
	if e:GetModel() ~= t.modele then e:SetModel(t.modele) end
	e:SetPos(vector_origin)
	e:SetAngles(angle_zero)
	e:SetSkin(t.skin or 0)
	appliquerBodygroups(e, t.bg)
	poser(e)
	e:SetupBones()
	return e
end

local function tete(e)
	local os_ = e:LookupBone("ValveBiped.Bip01_Head1")
	local m = os_ and e:GetBoneMatrix(os_)
	local p = m and m:GetTranslation()
	if not p or p:Length() < 1 then p = Vector(0, 0, 64) end
	return p
end



local DEGRADE_BAS
local function degrade()
	DEGRADE_BAS = DEGRADE_BAS or Material("gui/gradient_down")
	return DEGRADE_BAS
end

local function fondKaven(w, h, bleu)
	surface.SetDrawColor(10, 31, 38, 255)
	surface.DrawRect(0, 0, w, h)
	local lueur = R.MatLueur and R.MatLueur()
	if lueur then
		surface.SetMaterial(lueur)
		if bleu then surface.SetDrawColor(30, 70, 120, 255) else surface.SetDrawColor(34, 110, 118, 255) end
		surface.DrawTexturedRect(-w * 0.3, -h * 0.25, w * 1.6, h * 1.3)
		surface.SetDrawColor(30, 80, 90, 160)
		surface.DrawTexturedRect(w * 0.1, h * 0.05, w * 0.8, h * 0.8)
	end
end


local function fondIdentite(w, h)
	surface.SetDrawColor(197, 208, 219, 255)
	surface.DrawRect(0, 0, w, h)
	surface.SetMaterial(degrade())
	surface.SetDrawColor(228, 234, 240, 255)
	surface.DrawTexturedRect(0, 0, w, h)
end



local STOPS = { { 0, 31, 60, 110 }, { 0.55, 18, 38, 74 }, { 1, 11, 23, 49 } }
local function couleurCarte(yImage)
	local y = yImage - 78
	local d = math.abs(y - 292) / 262.8
	if d >= 1 then return 11, 23, 49 end
	local a, b = STOPS[1], STOPS[2]
	if d > 0.55 then a, b = STOPS[2], STOPS[3] end
	local k = (d - a[1]) / (b[1] - a[1])
	return Lerp(k, a[2], b[2]), Lerp(k, a[3], b[3]), Lerp(k, a[4], b[4])
end

local function fondPied(w, h, y0, echelle)

	for y = 0, h - 1, 4 do
		local r, g, b = couleurCarte(y0 + (y + 2) / echelle)
		surface.SetDrawColor(r, g, b, 255)
		surface.DrawRect(0, y, w, 4)
	end
end



local function eclairerStudio(pt, bleu)
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(pt)
	render.ResetModelLighting(0.16, 0.18, 0.2)
	render.SetModelLighting(BOX_FRONT, 0.85, 0.8, 0.74)
	render.SetModelLighting(BOX_RIGHT, 0.55, 0.52, 0.48)
	render.SetModelLighting(BOX_LEFT, 0.2, 0.34, 0.36)
	render.SetModelLighting(BOX_TOP, 0.5, 0.5, 0.5)
	render.SetModelLighting(BOX_BACK, 0.25, 0.55, 0.55)
	local contre = bleu and Vector(0.45, 0.85, 1.6) or Vector(0.35, 1.3, 1.25)
	render.SetLocalModelLights({
		{ type = MATERIAL_LIGHT_POINT, color = Vector(1.7, 1.55, 1.35), pos = pt + Angle(0, 45, 0):Forward() * 60 + Vector(0, 0, 25), range = 300,
			quadraticFalloff = 0, linearFalloff = 0, constantFalloff = 1 },
		{ type = MATERIAL_LIGHT_POINT, color = contre, pos = pt + Angle(0, -140, 0):Forward() * 50 + Vector(0, 0, 18), range = 300,
			quadraticFalloff = 0, linearFalloff = 0, constantFalloff = 1 },
	})
end

local function eclairerIdentite(pt)
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(pt)
	render.ResetModelLighting(0.36, 0.37, 0.39)
	render.SetModelLighting(BOX_FRONT, 0.82, 0.8, 0.78)
	render.SetModelLighting(BOX_TOP, 0.55, 0.55, 0.57)
	render.SetModelLighting(BOX_LEFT, 0.5, 0.5, 0.53)
	render.SetModelLighting(BOX_RIGHT, 0.62, 0.6, 0.58)
	render.SetLocalModelLights({
		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1.05, 1.0, 0.95), dir = -Vector(1, -0.35, 0.47):GetNormalized() },
	})
end


local function eclairerPied(centre)
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(centre)
	render.ResetModelLighting(0.2, 0.22, 0.26)
	render.SetModelLighting(BOX_FRONT, 1.0, 0.96, 0.9)
	render.SetModelLighting(BOX_TOP, 0.7, 0.7, 0.72)
	render.SetModelLighting(BOX_LEFT, 0.35, 0.45, 0.6)
	render.SetModelLighting(BOX_RIGHT, 0.6, 0.58, 0.55)
	render.SetModelLighting(BOX_BACK, 0.3, 0.45, 0.8)
	render.SetLocalModelLights({
		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1.6, 1.5, 1.35), dir = -Angle(-30, 35, 0):Forward() },
		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.5, 0.9, 1.9), dir = -Angle(-35, 150, 0):Forward() },
	})
end






local function cadrage(t, e)
	local pt = tete(e)
	local crane, menton = pt.z + CRANE, pt.z + MENTON
	local mode = t.mode
	if mode.genre == "pied" then
		local ppu = mode.ppu or 6.85
		local dist = 320
		local hautU = t.h / ppu
		local centreZ = crane - (t.h / 2 - (mode.crane or 96)) / ppu
		local dir = Angle(0, mode.lacet or 18, 0):Forward()
		local vise = Vector(0, 0, centreZ)
		return { pos = vise + dir * dist, vise = vise, fovV = math.deg(2 * math.atan((hautU / 2) / dist)), dist = dist, ppu = ppu,
			eclairer = function() eclairerPied(Vector(0, 0, pt.z - 20)) end,
			fond = fondPied }
	elseif mode.genre == "identite" then
		local hauteur = (crane - menton) / 0.46
		local vise = Vector(0, 0, crane - 0.42 * hauteur)
		local dist = 90
		return { pos = vise + Vector(dist, 0, 0), vise = vise, fovV = math.deg(2 * math.atan((hauteur / 2) / dist)), dist = dist,
			eclairer = function() eclairerIdentite(pt) end,
			fond = function(w, h) fondIdentite(w, h) end }
	elseif mode.genre == "vignette" then
		local hauteur = (crane - menton) / 0.32
		local vise = Vector(0, 0, crane - 0.40 * hauteur)
		local dist = 80
		return { pos = vise + Angle(0, 10, 0):Forward() * dist, vise = vise, fovV = math.deg(2 * math.atan((hauteur / 2) / dist)), dist = dist,
			eclairer = function() eclairerStudio(pt, true) end,
			fond = function(w, h) fondKaven(w, h, true) end }
	end

	local cg, cd = e:LookupBone("ValveBiped.Bip01_L_Clavicle"), e:LookupBone("ValveBiped.Bip01_R_Clavicle")
	local ep = 13
	if cg and cd then
		local a, b = e:GetBonePosition(cg), e:GetBonePosition(cd)
		if a and b then ep = math.Clamp(a:Distance(b), 9, 18) end
	end
	local hauteurCadre = 1.7 * ep + 5
	local vise = pt + Vector(0, 0, -hauteurCadre * 0.17)
	local dist = 90
	return { pos = vise + Angle(0, 18, 0):Forward() * dist + Vector(0, 0, 2), vise = vise,
		fovV = math.deg(2 * math.atan((hauteurCadre / 2) / dist)), dist = dist,
		eclairer = function() eclairerStudio(pt, false) end,
		fond = function(w, h) fondKaven(w, h, false) end }
end

local function photographier(t)
	cibles()
	mesurerConvention()
	local e = modelePhoto(t)
	if not e then return nil end
	local cam_ = cadrage(t, e)
	e:SetEyeTarget(cam_.pos)
	e:SetupBones()

	local W, H = t.l, t.h
	local k = math.min(2, SS / W)
	local bande = math.max(1, math.floor(SS / k))
	local haut = cam_.pos - cam_.vise
	local droite = haut:Cross(Vector(0, 0, 1)):GetNormalized()
	local hautEcran = droite:Cross(haut:GetNormalized()):GetNormalized()

	local uParPx = 2 * math.tan(math.rad(cam_.fovV / 2)) * cam_.dist / H

	render.PushRenderTarget(rtFinal)
	render.Clear(10, 31, 38, 255, true, true)
	render.PopRenderTarget()

	for y0 = 0, H - 1, bande do
		local hb = math.min(bande, H - y0)
		local W2, H2 = math.floor(W * k + 0.5), math.floor(hb * k + 0.5)

		local decalage = (H / 2 - (y0 + hb / 2)) * uParPx
		local pos = cam_.pos + hautEcran * decalage
		local vise = cam_.vise + hautEcran * decalage
		local fovV = math.deg(2 * math.atan((hb * uParPx / 2) / cam_.dist))
		render.PushRenderTarget(rtSS, 0, 0, W2, H2)
			render.Clear(10, 31, 38, 255, true, true)
			cam.Start2D()
				cam_.fond(W2, H2, y0, k)
			cam.End2D()
			cam.Start3D(pos, (vise - pos):Angle(), fovPour(fovV, W2, H2), 0, 0, W2, H2, 4, 800)
				cam_.eclairer()
				render.SetColorModulation(1, 1, 1)
				e:DrawModel()
				render.SetLocalModelLights({})
				render.SuppressEngineLighting(false)
			cam.End3D()
		render.PopRenderTarget()

		render.PushRenderTarget(rtFinal)
			cam.Start2D()
				render.PushFilterMin(TEXFILTER.LINEAR)
				render.PushFilterMag(TEXFILTER.LINEAR)
				surface.SetMaterial(matSS)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRectUV(0, y0, W, hb, 0, 0, W2 / SS, H2 / SS)
				render.PopFilterMag()
				render.PopFilterMin()
			cam.End2D()
		render.PopRenderTarget()
	end

	render.PushRenderTarget(rtFinal)
	local brut = render.Capture({ format = "jpeg", quality = 90, x = 0, y = 0, w = W, h = H })
	render.PopRenderTarget()
	if not brut then return nil end
	return "data:image/jpeg;base64," .. string.gsub(util.Base64Encode(brut), "\n", "")
end

local function cle(t)
	local m = t.mode
	return table.concat({ t.modele, t.skin or 0, t.bg or "", t.l, t.h, m.genre or "buste", m.lacet or "", m.crane or "", m.ppu or "" }, "|")
end

hook.Add("PostRender", "KvnPolice_Portraits", function()
	local t = table.remove(file_, 1)
	if not t then
		if IsValid(photographe) then photographe:Remove() photographe = nil end
		return
	end
	local ok, url = pcall(photographier, t)
	if not ok then
		ErrorNoHalt("[Kaven Police] portrait : " .. tostring(url) .. "\n")
		url = nil
	end

	if not ok then
		render.SetLocalModelLights({})
		render.SuppressEngineLighting(false)
	end
	if url then cache[t.cle] = url end
	for _, r in ipairs(t.rappels) do
		local ok2, err = pcall(r, url)
		if not ok2 then ErrorNoHalt("[Kaven Police] portrait (rappel) : " .. tostring(err) .. "\n") end
	end
end)

function R.PortraitDataURL(modele, skin, bg, rappel, largeur, hauteur, mode)
	if isstring(mode) then mode = { genre = mode } end
	mode = istable(mode) and mode or { genre = "buste" }
	local l = math.Clamp(math.floor(tonumber(largeur) or 128), 16, 512)
	local h = math.Clamp(math.floor(tonumber(hauteur) or l), 16, 1024)
	if not isstring(modele) or modele == "" or not util.IsValidModel(modele) then
		if rappel then rappel(nil) end
		return nil
	end
	local t = { modele = string.lower(modele), skin = tonumber(skin) or 0, bg = isstring(bg) and bg or "", l = l, h = h, mode = mode }
	t.cle = cle(t)
	if cache[t.cle] then
		if rappel then rappel(cache[t.cle]) end
		return cache[t.cle]
	end
	for _, x in ipairs(file_) do
		if x.cle == t.cle then
			x.rappels[#x.rappels + 1] = rappel or function() end
			return nil
		end
	end
	t.rappels = { rappel or function() end }
	file_[#file_ + 1] = t
	return nil
end


function R.ViderPortraits()
	file_ = {}
end

