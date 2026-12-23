-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/cl_photos.lua










KvnFerrailleur = KvnFerrailleur or {}
local F = KvnFerrailleur
F.Photos = F.Photos or {}
local P = F.Photos

local VL, VH = 384, 216
local PT = 256
local DOSSIER = "kvn_ferrailleur/photos"

local memoire = {}
local attente = {}
local rappels = {}



local function cleDe(genre, modele, skin, groupes, couleur)
	local g = istable(groupes) and table.concat(groupes, ",") or ""
	local c = istable(couleur) and string.format("%d.%d.%d", tonumber(couleur.r) or 255, tonumber(couleur.g) or 255,
		tonumber(couleur.b) or 255) or ""
	return util.CRC(genre .. "|" .. string.lower(modele) .. "|" .. tostring(skin or 0) .. "|" .. g .. "|" .. c)
end

local cibles = {}
local function cible(l, h)
	local nom = "kvn_ferrailleur_photo_" .. l .. "x" .. h
	cibles[nom] = cibles[nom] or GetRenderTargetEx(nom, l, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 12, 0,
		IMAGE_FORMAT_RGBA8888)
	return cibles[nom]
end


local function cadrer(ent, ang, fov, l, h, marge)
	local mn, mx = ent:GetRenderBounds()
	local droite, haut, avant = ang:Right(), ang:Up(), ang:Forward()
	local x0, x1, y0, y1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	for i = 0, 7 do
		local c = Vector(bit.band(i, 1) > 0 and mx.x or mn.x, bit.band(i, 2) > 0 and mx.y or mn.y, bit.band(i, 4) > 0 and mx.z or mn.z)
		local x, y, z = c:Dot(droite), c:Dot(haut), c:Dot(avant)
		x0, x1, y0, y1, z0, z1 = math.min(x0, x), math.max(x1, x), math.min(y0, y), math.max(y1, y), math.min(z0, z), math.max(z1, z)
	end
	local centre = droite * ((x0 + x1) / 2) + haut * ((y0 + y1) / 2) + avant * ((z0 + z1) / 2)
	local t = math.tan(math.rad(fov / 2))
	local dist = math.max((x1 - x0) / 2 * marge / t, (y1 - y0) / 2 * marge / (t * h / l)) + (z1 - z0) / 2
	return centre - avant * dist, dist
end

local blanc = Material("models/debug/debugwhite")



local function dessinerOpaque(ent)
	render.SetWriteDepthToDestAlpha(false)
	ent:DrawModel()
	render.OverrideColorWriteEnable(true, false)
	render.MaterialOverride(blanc)
	ent:DrawModel()
	render.MaterialOverride()
	render.OverrideColorWriteEnable(false)
	render.SetWriteDepthToDestAlpha(true)
end



local function eclairer(genre)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(0.36, 0.38, 0.40)
	if genre == "voiture" then
		render.SetModelLighting(BOX_TOP, 1.10, 1.10, 1.08)
		render.SetModelLighting(BOX_LEFT, 0.95, 0.95, 0.94)
		render.SetModelLighting(BOX_FRONT, 0.80, 0.81, 0.83)
		render.SetModelLighting(BOX_RIGHT, 0.40, 0.44, 0.46)
		render.SetModelLighting(BOX_BACK, 0.34, 0.40, 0.42)
		render.SetModelLighting(BOX_BOTTOM, 0.14, 0.15, 0.16)
	else

		render.SetModelLighting(BOX_FRONT, 1.05, 1.03, 1.00)
		render.SetModelLighting(BOX_TOP, 0.85, 0.87, 0.88)
		render.SetModelLighting(BOX_LEFT, 0.75, 0.76, 0.78)
		render.SetModelLighting(BOX_RIGHT, 0.45, 0.55, 0.58)
		render.SetModelLighting(BOX_BACK, 0.25, 0.30, 0.32)
		render.SetModelLighting(BOX_BOTTOM, 0.20, 0.21, 0.22)
	end
end



local function photographier(a)
	local modele = a.modele
	if not isstring(modele) or modele == "" or not util.IsValidModel(modele) then return nil end
	local ent = ClientsideModel(modele, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return nil end
	ent:SetNoDraw(true)
	local l, h, ang, fov, marge
	if a.genre == "voiture" then
		if tonumber(a.skin) and tonumber(a.skin) > 0 then ent:SetSkin(tonumber(a.skin)) end
		for i, v in ipairs(istable(a.groupes) and a.groupes or {}) do
			if tonumber(v) and tonumber(v) > 0 then ent:SetBodygroup(i - 1, tonumber(v)) end
		end
		l, h, fov, marge = VL, VH, 26, 1.04
		ang = Angle(17, -128, 0)
	else

		l, h, fov, marge = PT, PT, 22, 1
		ang = Angle(4, 180, 0)
		local seq = ent:LookupSequence("idle_all_01")
		if not seq or seq < 0 then seq = ent:LookupSequence("idle_subtle") end
		if seq and seq >= 0 then
			ent:ResetSequence(seq)
			ent:SetCycle(0)
		end
	end
	ent:SetupBones()
	local pos, dist
	if a.genre == "voiture" then
		pos, dist = cadrer(ent, ang, fov, l, h, marge)
	else
		local tete = ent:LookupBone("ValveBiped.Bip01_Head1")
		local p = tete and ent:GetBonePosition(tete) or Vector(0, 0, 64)
		local vise = Vector(p.x, p.y, p.z - 6)
		dist = 52
		pos = vise - ang:Forward() * dist
	end
	local rt = cible(l, h)
	local col = istable(a.couleur) and a.couleur or nil
	local donnees
	render.PushRenderTarget(rt)
		render.OverrideAlphaWriteEnable(true, true)
		render.Clear(14, 18, 22, 0, true, true)
		cam.Start3D(pos, ang, fov, 0, 0, l, h, 1, dist * 4)
			eclairer(a.genre)
			if col then
				render.SetColorModulation((tonumber(col.r) or 255) / 255, (tonumber(col.g) or 255) / 255, (tonumber(col.b) or 255) / 255)
			else
				render.SetColorModulation(1, 1, 1)
			end
			render.SetBlend(1)
			dessinerOpaque(ent)
			render.SetColorModulation(1, 1, 1)
			render.SuppressEngineLighting(false)
		cam.End3D()
		donnees = render.Capture({ format = "png", x = 0, y = 0, w = l, h = h, alpha = true })
		render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
	ent:Remove()
	return donnees
end

local function servir(c, url)
	memoire[c] = url or false
	local l = rappels[c]
	rappels[c] = nil
	for _, f in ipairs(l or {}) do
		local ok, err = pcall(f, url)
		if not ok then ErrorNoHalt("[Kaven Ferrailleur] photo : " .. tostring(err) .. "\n") end
	end
end

local function suivante()
	local a = table.remove(attente, 1)
	if not a then
		hook.Remove("PreRender", "KvnFerrailleur_Photos")
		return
	end
	local ok, png = pcall(photographier, a)
	if not ok then
		ErrorNoHalt("[Kaven Ferrailleur] photo de " .. tostring(a.modele) .. " : " .. tostring(png) .. "\n")
		png = nil
	end
	if png and #png > 0 then
		file.CreateDir(DOSSIER)
		file.Write(DOSSIER .. "/" .. a.cle .. ".png", png)
		servir(a.cle, "data:image/png;base64," .. util.Base64Encode(png, true))
	else
		servir(a.cle, nil)
	end
end

local function demander(c, a, rappel)
	local deja = memoire[c]
	if deja ~= nil then
		rappel(deja or nil)
		return
	end

	local chemin = DOSSIER .. "/" .. c .. ".png"
	if file.Exists(chemin, "DATA") then
		local png = file.Read(chemin, "DATA")
		if png and #png > 0 then
			memoire[c] = "data:image/png;base64," .. util.Base64Encode(png, true)
			rappel(memoire[c])
			return
		end
	end
	if rappels[c] then table.insert(rappels[c], rappel) return end
	rappels[c] = { rappel }
	a.cle = c
	attente[#attente + 1] = a
	hook.Add("PreRender", "KvnFerrailleur_Photos", suivante)
end




function P.Voiture(apparence, rappel)
	if not istable(apparence) or not isstring(apparence.modele) or apparence.modele == "" then return rappel(nil) end
	local c = cleDe("voiture", apparence.modele, apparence.skin, apparence.groupes, apparence.couleur)
	demander(c, { genre = "voiture", modele = apparence.modele, skin = apparence.skin, groupes = apparence.groupes,
		couleur = apparence.couleur }, rappel)
end


function P.Portrait(modele, rappel)
	if not isstring(modele) or modele == "" then return rappel(nil) end
	demander(cleDe("portrait", modele), { genre = "portrait", modele = modele }, rappel)
end


function P.Oublier()
	memoire, attente, rappels = {}, {}, {}
	for _, f in ipairs(file.Find(DOSSIER .. "/*.png", "DATA") or {}) do file.Delete(DOSSIER .. "/" .. f) end
end
concommand.Add("kvn_ferrailleur_photos_oublier", function() P.Oublier() end)

