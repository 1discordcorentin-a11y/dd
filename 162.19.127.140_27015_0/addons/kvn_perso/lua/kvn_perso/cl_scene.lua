-- oink.industries
-- lua source: addons/kvn_perso/lua/kvn_perso/cl_scene.lua


















local C = KvnPerso.Config
local Sc = {}
KvnPerso.Scene = Sc



KvnPerso.Profil = KvnPerso.Profil or {}
function KvnPerso.Noter(nom, debut)
	local p = KvnPerso.Profil
	p[#p + 1] = string.format("%s %.1f ms", nom, (SysTime() - debut) * 1000)
	if #p > 40 then table.remove(p, 1) end
end



local M = {}
KvnPerso.Mise = M
function M.Calculer()
	local W, H = ScrW(), ScrH()
	M.W, M.H = W, H
	M.k = math.min(W / 1920, H / 1080)
	M.oy = math.floor((H - 1080 * M.k) / 2)
	M.oxD = W - 1920 * M.k
end
function M.X(v) return math.Round(v * M.k) end
function M.XD(v) return math.Round(M.oxD + v * M.k) end
function M.Y(v) return math.Round(M.oy + v * M.k) end
function M.L(v) return math.Round(v * M.k) end
function M.E(v) return math.max(1, math.Round(v * M.k)) end
M.Calculer()

local function clamp01(x) return x < 0 and 0 or (x > 1 and 1 or x) end
local function sortieCubique(x) x = clamp01(x) return 1 - (1 - x) ^ 3 end
local function entreeSortieCubique(x) x = clamp01(x) return x < 0.5 and 4 * x * x * x or 1 - ((-2 * x + 2) ^ 3) / 2 end
local function sortieRetour(x, s) x = clamp01(x) s = s or 1.70158 return 1 + (s + 1) * (x - 1) ^ 3 + s * (x - 1) ^ 2 end
Sc.SortieCubique, Sc.EntreeSortieCubique, Sc.SortieRetour = sortieCubique, entreeSortieCubique, sortieRetour





local function alphaPlein(x, y, w, h)
	render.OverrideAlphaWriteEnable(true, true)
	render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawRect(x, y, w, h)
	render.OverrideBlend(false)
	render.OverrideAlphaWriteEnable(false)
end
Sc.AlphaPlein = alphaPlein



local decor = { pret = false, cuit = false }
local DRAPEAUX_RT = 4 + 8 + 256 + 512
local ENCRE_DECOR = Color(10, 31, 38)



local function dessinerBrut(alpha, w, h)
	local F = KvnAccueil and KvnAccueil.Fond
	if F then F.Dessiner(true, F.ZOOM_FIN, alpha, w, h) return end
	surface.SetDrawColor(ENCRE_DECOR.r, ENCRE_DECOR.g, ENCRE_DECOR.b, 255 * (alpha or 1))
	surface.DrawRect(0, 0, w or ScrW(), h or ScrH())
end
Sc.DessinerBrut = dessinerBrut


local function cibleDecor()
	local w, h = ScrW(), ScrH()
	if decor.cuite and decor.w == w and decor.h == h then return decor.cuite end
	decor.w, decor.h = w, h
	local suffixe = w .. "x" .. h
	decor.cuite = GetRenderTargetEx("kvn_perso_decor_cuit_" .. suffixe, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
		DRAPEAUX_RT, 0, IMAGE_FORMAT_RGBA8888)
	decor.matCuit = CreateMaterial("kvn_perso_decor_cuit_" .. suffixe, "UnlitGeneric", {
		["$basetexture"] = decor.cuite:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 1,
	})
	return decor.cuite
end


function Sc.PreparerDecor()
	cibleDecor()
	decor.pret, decor.cuit = true, false
	decor.imageCapture = FrameNumber()
end

function Sc.DecorPret() return decor.pret end
function Sc.DecorCuit() return decor.cuit end



function Sc.CuireDecor(dessiner)
	if not decor.pret or decor.cuit then return end
	cibleDecor()
	render.PushRenderTarget(decor.cuite)
	cam.Start2D()
	render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
	dessinerBrut(1, decor.w, decor.h)
	render.OverrideBlend(false)
	render.OverrideAlphaWriteEnable(true, false)
	local ok, err = pcall(dessiner)
	render.OverrideAlphaWriteEnable(false)
	cam.End2D()
	render.PopRenderTarget()
	if not ok then ErrorNoHalt("[kvn_perso] cuisson du décor : " .. tostring(err) .. "\n") end
	decor.cuit = true
	decor.imageCuisson = FrameNumber()
end


function Sc.DessinerDecor(alpha, brut)
	if decor.cuit and not brut then
		surface.SetMaterial(decor.matCuit)
		surface.SetDrawColor(255, 255, 255, 255 * (alpha or 1))
		surface.DrawTexturedRect(0, 0, decor.w, decor.h)
		return
	end
	dessinerBrut(alpha or 1)
end




local function dirLumiere(avant, cote, elevation)

	local ce, se = math.cos(math.rad(elevation)), math.sin(math.rad(elevation))
	local p = Vector(avant * ce, cote * ce, se)
	p:Normalize()
	return -p
end
local H45 = math.sqrt(0.5)
local LUMIERES = {

	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(255, 217, 168) / 255 * 1.6, dir = dirLumiere(H45, -H45, 35) },

	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(63, 224, 208) / 255 * 2.2, dir = dirLumiere(-H45, H45, 40) },

	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(111, 160, 176) / 255 * 0.35, dir = dirLumiere(H45, H45, 0) },
}
local CONTRE_JOUR = Vector(63, 224, 208) / 255
local AMBIANCE = { 14 / 255, 42 / 255, 48 / 255 }
local AMBIANCE_HAUT = { 22 / 255, 64 / 255, 74 / 255 }

local function eclairerStudio(origine, eclat)
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(origine)
	render.ResetModelLighting(AMBIANCE[1], AMBIANCE[2], AMBIANCE[3])
	render.SetModelLighting(BOX_TOP, AMBIANCE_HAUT[1], AMBIANCE_HAUT[2], AMBIANCE_HAUT[3])
	local e, c = eclat or 2.2, LUMIERES[2].color
	c.x, c.y, c.z = CONTRE_JOUR.x * e, CONTRE_JOUR.y * e, CONTRE_JOUR.z * e
	render.SetLocalModelLights(LUMIERES)
end

local LUMIERES_PHOTO = {
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1.05, 1.0, 0.95), dir = dirLumiere(1, -0.35, 25) },
}
local function eclairerPhoto(origine)
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(origine)
	render.ResetModelLighting(0.36, 0.37, 0.39)
	render.SetModelLighting(BOX_FRONT, 0.82, 0.8, 0.78)
	render.SetModelLighting(BOX_TOP, 0.55, 0.55, 0.57)
	render.SetModelLighting(BOX_LEFT, 0.5, 0.5, 0.53)
	render.SetModelLighting(BOX_RIGHT, 0.62, 0.6, 0.58)
	render.SetLocalModelLights(LUMIERES_PHOTO)
end



local SEQUENCES = { "idle_all_01", "idle_all_02", "pose_standing_01", "idle_subtle", "idle_passive" }
local function poseRepos(ent)
	for _, nom in ipairs(SEQUENCES) do
		local s = ent:LookupSequence(nom)
		if s and s >= 0 then ent:ResetSequence(s) return s end
	end
	ent:ResetSequence(0)
	return 0
end



Sc.CraneHaut, Sc.Menton = 8.2, -2.6
local function reperesTete(ent)
	ent:SetupBones()
	local os_ = ent:LookupBone("ValveBiped.Bip01_Head1")
	local m = os_ and ent:GetBoneMatrix(os_)
	local p = m and m:GetTranslation()
	if not p or p:Length() < 1 then p = Vector(0, 0, 64) end
	return p, p.z + Sc.CraneHaut, p.z + Sc.Menton
end



local perso = {}

CreateMaterial("kvn_perso_invisible", "UnlitGeneric", {
	["$basetexture"] = "vgui/white", ["$alpha"] = 0, ["$translucent"] = 1, ["$nocull"] = 1,
})
local LACET_REPOS = -8
local VITESSE_MAX = 720

function Sc.ChangerModele(modele, skin, immediat)
	if IsValid(perso.ent) and perso.modele == modele then
		if perso.skin ~= skin then perso.ent:SetSkin(skin) perso.skin = skin end
		return
	end

	if IsValid(perso.ent) and not immediat then
		perso.suivant = { modele = modele, skin = skin }
		perso.change = RealTime()
		return
	end
	Sc.PoserModele(modele, skin)
end

function Sc.PoserModele(modele, skin)
	if IsValid(perso.ent) then perso.ent:Remove() end
	util.PrecacheModel(modele)
	local ent = ClientsideModel(modele, RENDERGROUP_OPAQUE)
	perso.ent, perso.modele, perso.skin = nil, modele, skin
	if not IsValid(ent) then return end
	ent:SetNoDraw(true)
	ent:SetPos(vector_origin)
	ent:SetAngles(Angle(0, perso.lacet or LACET_REPOS, 0))
	ent:SetSkin(skin or 0)
	poseRepos(ent)
	ent:SetCycle(math.Rand(0, 1))
	ent:SetPlaybackRate(1)
	perso.ent = ent
	perso.cligne = ent:GetFlexIDByName("blink")

	perso.yeux, perso.yeuxCaches = {}, false
	local mats = ent:GetMaterials()
	if type(mats) == "table" then
		for i, m in ipairs(mats) do
			if string.find(string.lower(m), "eye", 1, true) then perso.yeux[#perso.yeux + 1] = i - 1 end
		end
	end
	local _, crane = reperesTete(ent)
	perso.crane = crane
	perso.cadre = nil
end


function Sc.RetirerPerso()
	if IsValid(perso.ent) then perso.ent:Remove() end
	perso.ent, perso.modele, perso.suivant = nil, nil, nil
end



function Sc.Tourner(dx)
	local d = dx * 0.4
	perso.lacet = (perso.lacet or LACET_REPOS) + d
	perso.cumul = (perso.cumul or 0) + d
	perso.touche = RealTime()
	perso.tourne = true
end
function Sc.Attraper()
	perso.tenu, perso.vitesse, perso.cumul, perso.retour, perso.entree = true, 0, 0, nil, nil
	perso.touche = RealTime()
end
function Sc.Lacher() perso.tenu = false perso.touche = RealTime() end
function Sc.Tenu() return perso.tenu == true end
function Sc.AFaitTourner() return perso.tourne == true end
function Sc.EtatRotation() return perso.lacet, perso.vitesse, perso.tenu end

local function avancer(dt)
	local ent = perso.ent
	local maintenant = RealTime()

	if perso.suivant and maintenant - perso.change >= 0.06 then
		local s = perso.suivant
		perso.suivant = nil
		Sc.PoserModele(s.modele, s.skin)
		ent = perso.ent
	end
	if not IsValid(ent) then return end

	if perso.entree and maintenant < perso.entree then
		perso.lacet = 20
	elseif perso.entree then
		local t = maintenant - perso.entree
		if t < 0.7 then
			perso.lacet = Lerp(sortieRetour(t / 0.7, 1.2), 20, LACET_REPOS)
		else
			perso.entree = nil
			perso.lacet = LACET_REPOS
		end
	elseif perso.tenu then
		local instant = (perso.cumul or 0) / math.max(dt, 1 / 1000)
		perso.cumul = 0
		local k = 1 - math.exp(-math.max(dt, 0) / 0.06)
		perso.vitesse = math.Clamp(Lerp(k, perso.vitesse or 0, instant), -VITESSE_MAX, VITESSE_MAX)
	else
		perso.cumul = 0
		perso.vitesse = (perso.vitesse or 0) * math.exp(-6 * dt)
		perso.lacet = (perso.lacet or LACET_REPOS) + perso.vitesse * dt
		if maintenant - (perso.touche or 0) > 4 then
			if not perso.retour then
				local l = perso.lacet % 360
				if l > 180 then l = l - 360 end
				perso.retour = { debut = maintenant, depuis = l }
			end
			local u = entreeSortieCubique((maintenant - perso.retour.debut) / 0.8)
			perso.lacet = Lerp(u, perso.retour.depuis, LACET_REPOS)
			perso.vitesse = 0
		else
			perso.retour = nil
		end
	end
	ent:SetAngles(Angle(0, perso.lacet or LACET_REPOS, 0))
	ent:FrameAdvance(dt)
	if perso.cligne then
		local c = (maintenant + 0.7) % 3.3
		ent:SetFlexWeight(perso.cligne, c < 0.16 and math.sin(c / 0.16 * math.pi) or 0)
	end
end


local function effetsChangement()
	local t = perso.change and (RealTime() - perso.change) or 99
	local echelle = 1
	if t < 0.06 then echelle = Lerp(sortieCubique(t / 0.06), 1, 0.97)
	elseif t < 0.18 then echelle = Lerp(sortieRetour((t - 0.06) / 0.12), 0.97, 1) end
	local eclat = 2.2
	if t < 0.12 then eclat = Lerp(t / 0.12, 2.2, 3.5) elseif t < 0.24 then eclat = Lerp((t - 0.12) / 0.12, 3.5, 2.2) end
	return echelle, eclat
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
	Sc.Convention, Sc.RatioMesure = convention, r
end
Sc.MesurerConvention = mesurerConvention
local function fovPour(verticalDeg, w, h)
	local r = (convention == "reel") and (h / w) or 0.75
	return math.deg(2 * math.atan(math.tan(math.rad(verticalDeg / 2)) / r))
end



local PLONGEE = math.rad(3)
local FOV_V = 26
local function cadrer()
	mesurerConvention()
	local H = M.H
	local fovParam = fovPour(FOV_V, M.W, M.H)
	local f = (H / 2) / math.tan(math.rad(FOV_V / 2))
	local yCrane, yPieds, xAxe = M.Y(195), M.Y(1010), M.XD(1180)
	local uc = math.atan((yCrane - H / 2) / f) + PLONGEE
	local up = math.atan((yPieds - H / 2) / f) + PLONGEE
	local crane = perso.crane or 72
	local d = crane / (math.tan(up) - math.tan(uc))
	local h = d * math.tan(up)
	local lateral = (xAxe - M.W / 2) * d / f
	perso.cadre = { pos = Vector(d, -lateral, h), ang = Angle(3, 180, 0), fov = fovParam, modele = perso.modele }
end


function Sc.DessinerPerso(fondu, echelleEntree)
	local ent = perso.ent
	local maintenant = RealTime()
	local dt = math.min(maintenant - (perso.dernier or maintenant), 0.1)
	perso.dernier = maintenant
	avancer(dt)
	ent = perso.ent
	if not IsValid(ent) then return end
	if not perso.cadre or perso.cadre.modele ~= perso.modele then cadrer() end
	local c = perso.cadre
	local echelle, eclat = effetsChangement()
	echelle = echelle * (echelleEntree or 1)
	if math.abs((perso.echelle or 1) - echelle) > 0.0005 then
		ent:SetModelScale(echelle, 0)
		perso.echelle = echelle
	end
	ent:SetEyeTarget(c.pos)
	render.ClearDepth(false)
	cam.Start3D(c.pos, c.ang, c.fov, 0, 0, M.W, M.H, 8, 2000)
	eclairerStudio(Vector(0, 0, 40), eclat)
	render.SetColorModulation(1, 1, 1)



	local cacher = (fondu or 1) < 0.6
	if cacher ~= perso.yeuxCaches and perso.yeux then
		for _, i in ipairs(perso.yeux) do ent:SetSubMaterial(i, cacher and "!kvn_perso_invisible" or "") end
		perso.yeuxCaches = cacher
	end
	if (fondu or 1) < 0.999 and render.OverrideColorWriteEnable then
		render.OverrideColorWriteEnable(true, false)
		ent:DrawModel()
		render.OverrideColorWriteEnable(false)
	end
	render.SetBlend(fondu or 1)
	ent:DrawModel()
	render.SetBlend(1)
	render.SuppressEngineLighting(false)
	cam.End3D()

	render.ClearDepth(false)
	Sc.Vue = c
end


function Sc.EntreePerso(debut)
	perso.entree = debut or RealTime()
	perso.lacet = 20
	perso.touche = perso.entree + 0.7
	perso.tourne = false
	perso.tenu = false
	perso.vitesse, perso.cumul = 0, 0
end



local ATLAS = 1024
local CASE = 128
local PHOTO_X, PHOTO_Y, PHOTO_W, PHOTO_H = 768, 768, 200, 256
local atlas = { faits = {}, file = {}, enFile = {} }
Sc.Compteurs = { photos = 0, ms = 0, chargements = 0, pire = 0 }



local function cibleAtlas()
	if atlas.rt then return atlas.rt end
	atlas.rt = GetRenderTargetEx("kvn_perso_atlas_2d", ATLAS, ATLAS, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
		DRAPEAUX_RT, 0, IMAGE_FORMAT_RGBA8888)
	atlas.mat = CreateMaterial("kvn_perso_atlas", "UnlitGeneric", {
		["$basetexture"] = atlas.rt:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
	})

	atlas.ss = GetRenderTargetEx("kvn_perso_ss", 512, 512, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
		DRAPEAUX_RT, 0, IMAGE_FORMAT_RGBA8888)
	atlas.ssMat = CreateMaterial("kvn_perso_ss", "UnlitGeneric", {
		["$basetexture"] = atlas.ss:GetName(), ["$vertexcolor"] = 1,
	})
	return atlas.rt
end

local function caseDe(sexe, i)
	local n = (sexe == "F" and #C.Modeles.M or 0) + i - 1
	local col, ligne = n % 8, math.floor(n / 8)
	return col * CASE, ligne * CASE
end

local function uv(x, y, w, h)
	return (x + 0.5) / ATLAS, (y + 0.5) / ATLAS, (x + w - 0.5) / ATLAS, (y + h - 0.5) / ATLAS
end









local PACK = {}
local PACK_PHOTO_COL = 10
local function pack()
	if PACK.ok ~= nil then return PACK.ok end
	PACK.ok = false
	local liste = C.AtlasPack
	if not (istable(liste) and #liste > 0) then return false end
	if not (file.Exists("materials/kaven/perso/tenues_vignettes.jpg", "GAME") and file.Exists("materials/kaven/perso/tenues_photos.jpg", "GAME")) then return false end
	local mv, mp = Material("kaven/perso/tenues_vignettes.jpg", "smooth mips"), Material("kaven/perso/tenues_photos.jpg", "smooth")
	if mv:IsError() or mp:IsError() then return false end
	PACK.vign, PACK.photo, PACK.index = mv, mp, {}
	for i, m in ipairs(liste) do PACK.index[string.lower(m)] = i end
	PACK.ok = true
	return true
end
Sc.Pack = pack

local function indexPack(modele)
	return pack() and PACK.index[string.lower(modele or "")] or nil
end

local function uvVignettePack(n)
	local col, ligne = (n - 1) % 8, math.floor((n - 1) / 8)
	local x, y = col * CASE, ligne * CASE
	return (x + 0.5) / ATLAS, (y + 0.5) / ATLAS, (x + CASE - 0.5) / ATLAS, (y + CASE - 0.5) / ATLAS
end

local function uvPhotoPack(n)
	local col, ligne = (n - 1) % PACK_PHOTO_COL, math.floor((n - 1) / PACK_PHOTO_COL)
	local x, y = col * PHOTO_W, ligne * PHOTO_H
	return (x + 0.5) / 2048, (y + 0.5) / 1024, (x + PHOTO_W - 0.5) / 2048, (y + PHOTO_H - 0.5) / 1024
end

local photographe
local function modelePhoto(modele, skin)
	util.PrecacheModel(modele)
	if not IsValid(photographe) then
		photographe = ClientsideModel(modele, RENDERGROUP_OPAQUE)
		if not IsValid(photographe) then return nil end
		photographe:SetNoDraw(true)
	end
	local ent = photographe
	if ent:GetModel() ~= modele then ent:SetModel(modele) end
	ent:SetSkin(skin or 0)
	ent:SetPos(vector_origin)
	ent:SetAngles(angle_zero)
	poseRepos(ent)
	ent:SetCycle(0.15)
	return ent
end


local function fondVignette(w, h, matHalo)
	surface.SetDrawColor(10, 31, 38, 255)
	surface.DrawRect(0, 0, w, h)
	if matHalo then
		surface.SetMaterial(matHalo)
		surface.SetDrawColor(34, 201, 190, 150)
		surface.DrawTexturedRect(-w * 0.25, -h * 0.2, w * 1.5, h * 1.35)
	end
end


local DEGRADE_BAS = Material("gui/gradient_down")
local function fondPhoto(w, h)
	surface.SetDrawColor(197, 208, 219, 255)
	surface.DrawRect(0, 0, w, h)
	surface.SetMaterial(DEGRADE_BAS)
	surface.SetDrawColor(228, 234, 240, 255)
	surface.DrawTexturedRect(0, 0, w, h)
end


local function photographier(modele, skin, x, y, w, h, genre, rtCible)
	local debut = SysTime()
	local charge = util.IsModelLoaded and util.IsModelLoaded(modele)
	local ent = modelePhoto(modele, skin)
	if not ent then return false end
	local tete, crane, menton = reperesTete(ent)
	local W2, H2 = w * 2, h * 2
	local pos, vise, fovV
	if genre == "vignette" then

		local hauteur = (crane - menton) / 0.32
		local centre = crane - 0.40 * hauteur
		local dist = 80
		fovV = math.deg(2 * math.atan((hauteur / 2) / dist))
		vise = Vector(0, 0, centre)
		pos = vise + Angle(0, 10, 0):Forward() * dist
	else

		local hauteur = (crane - menton) / 0.46
		local centre = crane - 0.42 * hauteur
		local dist = 90
		fovV = math.deg(2 * math.atan((hauteur / 2) / dist))
		vise = Vector(0, 0, centre)
		pos = vise + Vector(dist, 0, 0)
	end
	ent:SetEyeTarget(pos)
	ent:SetupBones()

	mesurerConvention()
	local fovParam = fovPour(fovV, W2, H2)
	cibleAtlas()
	render.PushRenderTarget(atlas.ss, 0, 0, W2, H2)
	render.Clear(10, 31, 38, 255, true, true)
	cam.Start2D()
	if genre == "vignette" then fondVignette(W2, H2, Sc.MatHalo) else fondPhoto(W2, H2) end
	cam.End2D()
	cam.Start3D(pos, (vise - pos):Angle(), fovParam, 0, 0, W2, H2, 5, 400)
	if genre == "vignette" then eclairerStudio(tete, 2.2) else eclairerPhoto(tete) end
	ent:DrawModel()
	render.SuppressEngineLighting(false)
	cam.End3D()
	render.PopRenderTarget()

	render.PushRenderTarget(rtCible or atlas.rt)
	cam.Start2D()
	render.PushFilterMin(TEXFILTER.LINEAR)
	render.PushFilterMag(TEXFILTER.LINEAR)
	surface.SetMaterial(atlas.ssMat)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRectUV(x, y, w, h, 0, 0, W2 / 512, H2 / 512)
	render.PopFilterMag()
	render.PopFilterMin()
	alphaPlein(x, y, w, h)
	cam.End2D()
	render.PopRenderTarget()
	local ms = (SysTime() - debut) * 1000
	local cpt = Sc.Compteurs
	cpt.photos, cpt.ms = cpt.photos + 1, cpt.ms + ms
	if not charge then cpt.chargements = cpt.chargements + 1 end
	if ms > cpt.pire then cpt.pire = ms end
	if Sc.Debug then print(string.format("[kvn_perso] photo %s %s : %.1f ms%s", genre, modele, ms, charge and "" or " (chargement)")) end
	return true
end


function Sc.Vignette(sexe, i, prioritaire)
	local m = C.Modeles[sexe] and C.Modeles[sexe][i]
	local n = m and indexPack(m.modele)
	if n then
		local u0, v0, u1, v1 = uvVignettePack(n)
		return u0, v0, u1, v1, PACK.vign
	end
	local cle = sexe .. i
	local f = atlas.faits[cle]
	if f then return f[1], f[2], f[3], f[4], atlas.mat end
	if not atlas.enFile[cle] then
		atlas.enFile[cle] = true
		local t = { cle = cle, sexe = sexe, i = i }
		if prioritaire then table.insert(atlas.file, 1, t) else atlas.file[#atlas.file + 1] = t end
	end
end


function Sc.PreparerVignettes(sexe, autour)
	local liste = C.Modeles[sexe]
	for d = 0, #liste do
		for _, i in ipairs({ autour + d, autour - d }) do
			if i >= 1 and i <= #liste then Sc.Vignette(sexe, i) end
		end
	end
end

function Sc.MatAtlas() return atlas.mat end




function Sc.Photo(modele, skin, rappel)
	local n = (skin or 0) == 0 and indexPack(modele)
	if n then
		atlas.photoVoulue = nil
		if rappel then rappel(PACK.photo, uvPhotoPack(n)) end
		return
	end
	local cle = modele .. "#" .. (skin or 0)
	if atlas.photo == cle then
		if rappel then rappel(atlas.mat, uv(PHOTO_X, PHOTO_Y, PHOTO_W, PHOTO_H)) end
		return
	end
	if not atlas.photoVoulue or atlas.photoVoulue.cle ~= cle then
		atlas.photoVoulue = { modele = modele, skin = skin or 0, cle = cle, rappel = rappel }
	end
	return atlas.photo and uv(PHOTO_X, PHOTO_Y, PHOTO_W, PHOTO_H) or nil
end
function Sc.AtlasFini() return #atlas.file == 0 and atlas.photoVoulue == nil end



function Sc.TravaillerAtlas()
	local img = FrameNumber()

	if not decor.imageCapture or img - decor.imageCapture < 3 or img == decor.imageCuisson then return end
	cibleAtlas()
	local limite = SysTime() + 0.004
	local p = atlas.photoVoulue
	if p then
		atlas.photoVoulue = nil
		local charge = not util.IsModelLoaded or util.IsModelLoaded(p.modele)
		local debut = SysTime()
		if photographier(p.modele, p.skin, PHOTO_X, PHOTO_Y, PHOTO_W, PHOTO_H, "photo") then
			atlas.photo = p.cle
			if p.rappel then p.rappel(atlas.mat, uv(PHOTO_X, PHOTO_Y, PHOTO_W, PHOTO_H)) end
			KvnPerso.Noter("photo d'identité (rendu dans l'atlas)", debut)
		end
		if not charge then return end
	end
	local n = 0
	while #atlas.file > 0 and n < 3 and SysTime() < limite do
		local t = atlas.file[1]
		local m = C.Modeles[t.sexe][t.i]
		local charge = not m or not util.IsModelLoaded or util.IsModelLoaded(m.modele)

		if not charge and n > 0 then break end
		table.remove(atlas.file, 1)
		local x, y = caseDe(t.sexe, t.i)
		if m and photographier(m.modele, 0, x, y, CASE, CASE, "vignette") then
			local u0, v0, u1, v1 = uv(x, y, CASE, CASE)
			atlas.faits[t.cle] = { u0, v0, u1, v1 }
		end
		atlas.enFile[t.cle] = nil
		n = n + 1
		if not charge then break end
	end

	if #atlas.file == 0 and not atlas.photoVoulue and IsValid(photographe) then
		photographe:Remove()
		photographe = nil
	end
end





function Sc.PreparerCibles()
	cibleDecor()
	cibleAtlas()
end



function Sc.ModelesAPrechauffer()
	local l = {}
	for _, sexe in ipairs({ "M", "F" }) do
		for _, m in ipairs(C.Modeles[sexe]) do l[#l + 1] = m.modele end
	end
	return l
end



function Sc.Ouvrir()
	M.Calculer()
	decor.pret, decor.cuit = false, false
	decor.imageCapture, decor.imageCuisson = nil, nil
	perso.lacet, perso.vitesse, perso.tenu, perso.dernier, perso.retour, perso.cumul = LACET_REPOS, 0, false, nil, nil, 0
	perso.entree, perso.suivant, perso.change, perso.echelle, perso.tourne = nil, nil, nil, nil, false

	atlas.faits, atlas.file, atlas.enFile = {}, {}, {}
	atlas.photo, atlas.photoVoulue = nil, nil
	Sc.Compteurs = { photos = 0, ms = 0, chargements = 0, pire = 0 }
end

function Sc.Fermer()
	if IsValid(perso.ent) then perso.ent:Remove() end
	if IsValid(photographe) then photographe:Remove() end
	perso.ent, perso.modele, perso.skin, perso.cligne, perso.cadre, perso.suivant = nil, nil, nil, nil, nil, nil
	photographe = nil
	atlas.file, atlas.enFile = {}, {}
	Sc.Vue = nil
	decor.pret, decor.cuit = false, false
end







concommand.Add("kvn_perso_exporter_atlas", function()
	local lp = LocalPlayer()
	if not (IsValid(lp) and lp:IsSuperAdmin()) then print("[kvn_perso] réservé aux superadmins") return end
	if KvnPerso.Dessin and KvnPerso.Dessin.Images then KvnPerso.Dessin.Images() end
	local liste = {}
	for _, sexe in ipairs({ "M", "F" }) do
		for _, m in ipairs(C.Modeles[sexe]) do liste[#liste + 1] = m.modele end
	end
	file.CreateDir("kvn_perso_atlas")
	local rt = GetRenderTargetEx("kvn_perso_export", 512, 512, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
		DRAPEAUX_RT, 0, IMAGE_FORMAT_RGBA8888)
	local i, attente, genre = 1, 0, "vignette"
	print("[kvn_perso] tirage de l'atlas : " .. #liste .. " tenues")
	hook.Add("DrawOverlay", "KvnPerso_Export", function()
		local m = liste[i]
		if not m then
			hook.Remove("DrawOverlay", "KvnPerso_Export")
			file.Write("kvn_perso_atlas/liste.txt", table.concat(liste, "\n"))
			if IsValid(photographe) then photographe:Remove() photographe = nil end
			print("[kvn_perso] atlas tiré : " .. #liste .. " tenues dans data/kvn_perso_atlas/")
			return
		end

		if attente == 0 then modelePhoto(m, 0) end
		attente = attente + 1
		if attente < 6 then return end
		local w, h = (genre == "vignette") and CASE or PHOTO_W, (genre == "vignette") and CASE or PHOTO_H
		if photographier(m, 0, 0, 0, w, h, genre, rt) then
			render.PushRenderTarget(rt)
			local png = render.Capture({ format = "png", x = 0, y = 0, w = w, h = h, alpha = false })
			render.PopRenderTarget()
			if png then file.Write(string.format("kvn_perso_atlas/%s_%02d.png", genre == "vignette" and "v" or "p", i), png) end
		end
		if genre == "vignette" then
			genre, attente = "photo", 5
		else
			genre, attente, i = "vignette", 0, i + 1
		end
	end)
end)

