-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_tenue.lua





















KvnPompiers.Tenue = KvnPompiers.Tenue or {}
local T = KvnPompiers.Tenue
local C = KvnPompiers.Config

local PACK = "models/pompiers_aalderson/"
local CV = CreateClientConVar("kvn_pompiers_inscriptions", "1", true, false,
	"Inscriptions KAVEN sur la tenue des pompiers (0 = dos vide, bouteille d'origine)", 0, 1)










local R = {
	dos = {
		jaune = { 206, 215, 12 },
		{ texte = "SAPEURS-POMPIERS", cx = 261, haut = 83, cap = 42, larg = 409, taille = 72, remplir = true },
		{ texte = "KAVEN", cx = 261, haut = 142, cap = 62, larg = 300, taille = 104 },
	},
	bande = {
		jaune = { 247, 246, 1 }, noir = { 3, 3, 1 },
		x0 = 216, x1 = 497, y0 = 237, y1 = 309,


		{ texte = "KAVEN", cx = 343, haut = 249, cap = 48, larg = 150, taille = 80 },
	},
}




local CELLULE, CAP, HAUT_CAP = 1.200, 0.711, 0.239
local POLICE = "Roboto Condensed"






local FICHIERS = { dos = "kaven/pompiers/dos_kaven", bande = "kaven/pompiers/ari_bande_kaven" }
local function livre(cle) return file.Exists("materials/" .. FICHIERS[cle] .. ".vtf", "GAME") end
T.livre = T.livre or { dos = livre("dos"), bande = livre("bande") }


T.rtDos = T.rtDos or GetRenderTargetEx("kvn_pompiers_dos_rt", 512, 256, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
	bit.bor(4, 8), 0, IMAGE_FORMAT_BGRA8888)
T.rtBande = T.rtBande or GetRenderTargetEx("kvn_pompiers_bande_rt", 1024, 1024, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
	0, 0, IMAGE_FORMAT_BGRA8888)



T.matDos = T.matDos or CreateMaterial("kvn_pompiers_dos", "VertexLitGeneric", {
	["$basetexture"] = T.livre.dos and FICHIERS.dos or "kvn_pompiers_dos_rt",
	["$translucent"] = "1",
	["$alpha"] = "0",
})
local function ari(n)

	return CreateMaterial("kvn_pompiers_ari" .. n, "VertexLitGeneric", {
		["$basetexture"] = PACK .. "accs_diff_00" .. n,
		["$bumpmap"] = PACK .. "accs_diff_00" .. n .. "_n",
		["$phong"] = "1",
		["$phongboost"] = "1",
		["$phongexponent"] = "12",
		["$phongfresnelranges"] = "[0.3 0.6 1]",
		["$alphatest"] = "1",
		["$nocull"] = "1",
		["$detail"] = T.livre.bande and FICHIERS.bande or "kvn_pompiers_bande_rt",
		["$detailscale"] = "1",
		["$detailblendmode"] = "2",
		["$detailblendfactor"] = "0",
	})
end
T.matAri1 = T.matAri1 or ari(1)
T.matAri2 = T.matAri2 or ari(2)



local polices = {}
local function police(taille)
	local nom = polices[taille]
	if nom then return nom end
	nom = "KvnPompiers.Tenue." .. taille
	surface.CreateFont(nom, { font = POLICE, size = taille, weight = 700, antialias = true, extended = true })
	polices[taille] = nom
	return nom
end

local function couleur(c, a)
	local L = KvnPompiers.Dessin and KvnPompiers.Dessin.LUT
	if L then return L[c[1]], L[c[2]], L[c[3]], a end
	return c[1], c[2], c[3], a
end


local matrice = Matrix()
local echelle, decalage = Vector(1, 1, 1), Vector(0, 0, 0)
local function ligne(L)
	local nom = police(L.taille)
	surface.SetFont(nom)
	local w, h = surface.GetTextSize(L.texte)
	if not w or w <= 0 or not h or h <= 0 then return end
	local em = h / CELLULE
	local sy = L.cap / (CAP * em)

	local sx = sy
	if L.remplir or w * sx > L.larg then sx = math.Clamp(L.larg / w, sy * 0.85, sy * 1.15) end
	decalage:SetUnpacked(L.cx - w * sx / 2, L.haut - HAUT_CAP * em * sy, 0)
	echelle:SetUnpacked(sx, sy, 1)
	matrice:Identity()
	matrice:Translate(decalage)
	matrice:Scale(echelle)
	cam.PushModelMatrix(matrice)
	surface.SetTextPos(0, 0)
	surface.DrawText(L.texte)
	cam.PopModelMatrix()
end

local function dessinerDos()
	local D = R.dos
	render.PushRenderTarget(T.rtDos)
	render.OverrideAlphaWriteEnable(true, true)

	local r, g, b = couleur(D.jaune, 0)
	render.Clear(r, g, b, 0)
	cam.Start2D()
	render.PushFilterMag(TEXFILTER.LINEAR)
	render.PushFilterMin(TEXFILTER.LINEAR)


	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE,
		BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	surface.SetTextColor(couleur(D.jaune, 255))
	for _, L in ipairs(D) do ligne(L) end
	render.OverrideBlend(false)
	render.PopFilterMin()
	render.PopFilterMag()
	cam.End2D()
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
end

local function dessinerBande()
	local B = R.bande
	render.PushRenderTarget(T.rtBande)
	render.OverrideAlphaWriteEnable(true, true)

	render.Clear(128, 128, 128, 0)
	cam.Start2D()
	render.PushFilterMag(TEXFILTER.LINEAR)
	render.PushFilterMin(TEXFILTER.LINEAR)
	render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
	surface.SetDrawColor(couleur(B.jaune, 255))
	surface.DrawRect(B.x0, B.y0, B.x1 - B.x0, B.y1 - B.y0)
	render.OverrideBlend(false)

	render.OverrideAlphaWriteEnable(true, false)
	surface.SetTextColor(couleur(B.noir, 255))
	for _, L in ipairs(B) do ligne(L) end
	render.PopFilterMin()
	render.PopFilterMag()
	cam.End2D()
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
end


local function appliquer(actif)
	T.matDos:SetFloat("$alpha", actif and 1 or 0)
	T.matAri1:SetFloat("$detailblendfactor", actif and 1 or 0)
	T.matAri2:SetFloat("$detailblendfactor", actif and 1 or 0)
end

local function dessiner()
	hook.Remove("PostRenderVGUI", "KvnPompiers_Tenue")
	if not CV:GetBool() then appliquer(false) return end
	local ok, err = pcall(function()
		if not T.livre.dos then dessinerDos() end
		if not T.livre.bande then dessinerBande() end
	end)
	if not ok then


		render.OverrideBlend(false)
		render.OverrideAlphaWriteEnable(false)
		MsgN("[Kaven Pompiers] inscriptions de la tenue : " .. tostring(err))
		appliquer(false)
		return
	end
	T.dessine = true
	appliquer(true)
end


function T.Redessiner()
	hook.Add("PostRenderVGUI", "KvnPompiers_Tenue", dessiner)
end

T.Redessiner()
hook.Add("OnScreenSizeChanged", "KvnPompiers_Tenue", function() T.Redessiner() end)
cvars.RemoveChangeCallback(CV:GetName(), "KvnPompiers_Tenue")
cvars.AddChangeCallback(CV:GetName(), function() T.Redessiner() end, "KvnPompiers_Tenue")
concommand.Add("kvn_pompiers_inscriptions_refaire", function() T.Redessiner() end)



local MATIERES = {}
for _, I in pairs(C.Inscriptions or {}) do MATIERES[I.matiere] = true end

local TENUES = {}
for _, m in ipairs(C.Modeles or {}) do TENUES[string.lower(m)] = true end


local function habillerCorps(ply, corps)
	local mdl = corps:GetModel()
	if not mdl or string.lower(mdl) ~= string.lower(ply:GetModel() or "") then return end
	if corps:GetSkin() ~= ply:GetSkin() then corps:SetSkin(ply:GetSkin()) end
	for i = 0, ply:GetNumBodyGroups() - 1 do
		local v = ply:GetBodygroup(i)
		if corps:GetBodygroup(i) ~= v then corps:SetBodygroup(i, v) end
	end
	for i = 0, 31 do
		local m = ply:GetSubMaterial(i)
		if MATIERES[m] and corps:GetSubMaterial(i) ~= m then corps:SetSubMaterial(i, m) end
	end
end

local prochainDessin = 0
timer.Create("kvn_pompiers_tenue", 0.5, 0, function()
	local vu = false
	for _, ply in player.Iterator() do
		if TENUES[string.lower(ply:GetModel() or "")] and KvnPompiers.EstPompier(ply) then
			vu = true
			if not ply:Alive() then
				local corps = ply:GetRagdollEntity()
				if IsValid(corps) then habillerCorps(ply, corps) end
			end
		end
	end
	local t = RealTime()
	if vu and t >= prochainDessin then
		prochainDessin = t + 30
		T.Redessiner()
	end
end)

