-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_bureau.lua




























KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
local M = E.Monde
local function cfg() return E.Config or {} end


hook.Remove("PlayerButtonDown", "KvnEnt_Retrait")
hook.Remove("PlayerButtonUp", "KvnEnt_Retrait")
hook.Remove("HUDPaint", "KvnEnt_Retrait")



local S = 0.7
local BASE = 74.77
local PENTE = 0.17262
local X0 = 19.6838
local VITRE = { y0 = -22.31, y1 = 23.58, z0 = 85.18, z1 = 112.22 }
local BORD = 1.871




local Z_PIED = 81.06
local LONG = math.sqrt(1 + PENTE * PENTE)
local MARGE_VITRE = 0.3
local N_LOC = Vector(1, 0, PENTE):GetNormalized()
local L_ACT = (VITRE.y1 - VITRE.y0 - 2 * BORD) * S
local H_ACT = L_ACT * 9 / 16
local Z_HAUT = VITRE.z1 - BORD / math.sqrt(1 + PENTE * PENTE)
local VISUELS = { ecran = "models/imacpro/imacpro.mdl", clavier = "models/keyboard/keyboard.mdl", souris = "models/mouse/mouse.mdl" }



local MATIERE_IMAC = "kaven/entreprises/imac_ordi"
local imacNet
local function matiereImac()
	if imacNet == nil then imacNet = file.Exists("materials/" .. MATIERE_IMAC .. ".vmt", "GAME") end
	return imacNet and MATIERE_IMAC or nil
end

local function vitre(y, z, dn)
	return Vector(-PENTE * z + X0, y, z - BASE) * S + N_LOC * (dn or 0)
end

local R = {}
E.BureauRendu = R



local presents = {}
local function modelePresent(chemin)
	local p = presents[chemin]
	if p == nil then
		p = file.Exists(chemin, "GAME")
		presents[chemin] = p
	end
	return p
end




local function vu(ent)
	local p = LocalPlayer()
	if ent.GetPartage and ent:GetPartage() then
		if IsValid(p) and M and p:GetNW2String(M.NW_DOM, "") == ent:GetDomaine() then
			local pal = p:GetNW2Int(M.NW_PALIER, 1)
			return pal > 0 and pal or 1, p:GetNW2Bool(M.NW_DORE, false), p:GetNW2String(M.NW_NOM, ""), p:GetNW2Int(M.NW_ID, 0), true
		end
		return 1, false, ent:GetNomEntreprise(), 0, false
	end
	return ent:GetPalier(), ent:GetDore(), ent:GetNomEntreprise(), ent:GetIdEntreprise(), ent.GetPatron ~= nil and ent:GetPatron() == p
end
R.Vu = vu


local function repereOrdi(ent)
	local palier = vu(ent)
	local def = (cfg().Bureaux or {})[palier] or {}
	local lacet = tonumber(def.lacet) or 0
	local ang = ent:GetAngles()
	ang:RotateAroundAxis(ang:Up(), -lacet)
	local mn, mx = ent:OBBMins(), ent:OBBMaxs()

	local premier = istable(def.modele) and def.modele[1] or def.modele

	local partage = ent.GetPartage and ent:GetPartage()
	local ordi = isvector(def.ordi) and (ent:GetModel() == premier or (partage and isstring(premier) and modelePresent(premier))) and def.ordi
	local local_ = ordi or Vector((mn.x + mx.x) / 2 - 4, (mn.y + mx.y) / 2, mx.z)
	local pos = LocalToWorld(local_, angle_zero, ent:GetPos(), ang)
	return pos, ang
end



function R.Ecran(ent, dn)
	if not IsValid(ent) then return end
	local p, a = repereOrdi(ent)
	local o = LocalToWorld(vitre(VITRE.y0 + BORD, Z_HAUT, dn or 0.14), angle_zero, p, a)
	local X = a:Right() * -1
	local N = LocalToWorld(N_LOC, angle_zero, vector_origin, a)
	return o, X:AngleEx(N), L_ACT, H_ACT
end


local function rectFace(ent, y, zHaut, l, h, dn)
	local p, a = repereOrdi(ent)
	local o = LocalToWorld(vitre(y, zHaut, dn or 0), angle_zero, p, a)
	local X = a:Right() * -1
	local N = LocalToWorld(N_LOC, angle_zero, vector_origin, a)
	return o, X:AngleEx(N), l * S, h * S
end


function R.Vitre(ent, dn)
	if not IsValid(ent) then return end
	local m = MARGE_VITRE
	return rectFace(ent, VITRE.y0 + m, VITRE.z1 - m / LONG, VITRE.y1 - VITRE.y0 - 2 * m, (VITRE.z1 - VITRE.z0) * LONG - 2 * m, dn)
end



local echelles = {}
local function echelle(s)
	if not echelles[s] then
		local m = Matrix()
		m:Scale(Vector(s, s, s))
		echelles[s] = m
	end
	return echelles[s]
end

local function modeleClient(chemin, pos, ang, s)
	if not (isstring(chemin) and modelePresent(chemin)) then return nil end
	local m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	m:SetPos(pos)
	m:SetAngles(ang)
	if s and s ~= 1 then m:EnableMatrix("RenderMultiply", echelle(s)) end
	m:SetupBones()
	return m
end

function R.Retirer(ent)
	for _, m in ipairs(ent.kvnModeles or {}) do if IsValid(m) then m:Remove() end end
	ent.kvnModeles, ent.kvnCle, ent.kvnPlaces, ent.kvnPose, ent.kvnCorps = nil, nil, nil, nil, nil
end



local function cleRendu(ent)
	local palier, dore, _, id = vu(ent)
	return math.floor(ent:GetModelRadius() * 100) * 16 + palier * 2 + (dore and 1 or 0) + (id % 32768) * 1048576
end





local function memePose(ent)
	local q = ent.kvnPose
	if not q then return false end
	local p, a = ent:GetPos(), ent:GetAngles()
	return math.abs(q[1] - p.x) < 0.01 and math.abs(q[2] - p.y) < 0.01 and math.abs(q[3] - p.z) < 0.01
		and math.abs(math.AngleDifference(q[4], a.p)) < 0.01 and math.abs(math.AngleDifference(q[5], a.y)) < 0.01
		and math.abs(math.AngleDifference(q[6], a.r)) < 0.01
end

local function noterPose(ent)
	local p, a = ent:GetPos(), ent:GetAngles()
	ent.kvnPose = { p.x, p.y, p.z, a.p, a.y, a.r }
end


local function replacer(ent)
	local p, a = repereOrdi(ent)
	local sol = ent:GetPos().z
	if IsValid(ent.kvnCorps) then
		ent.kvnCorps:SetPos(ent:GetPos())
		ent.kvnCorps:SetAngles(ent:GetAngles())
		ent.kvnCorps:SetupBones()
	end
	for _, pl in ipairs(ent.kvnPlaces or {}) do
		local m = pl[1]
		if IsValid(m) then
			local wp, wa = LocalToWorld(pl[2], pl[3], p, a)
			if pl[4] then wp.z = sol end
			m:SetPos(wp)
			m:SetAngles(wa)
			m:SetupBones()
		end
	end
	ent.kvnEcran = { R.Ecran(ent) }
	ent.kvnVitre = { R.Vitre(ent) }
	noterPose(ent)
end
R.Replacer = replacer

local function construire(ent)
	R.Retirer(ent)
	local palier, dore = vu(ent)
	local def = (cfg().Bureaux or {})[palier] or {}
	local p, a = repereOrdi(ent)
	local t, places = {}, {}


	local premier = istable(def.modele) and def.modele[1] or def.modele
	if ent.GetPartage and ent:GetPartage() and isstring(premier) and (premier ~= ent:GetModel() or dore) and modelePresent(premier) then
		local corps = modeleClient(premier, ent:GetPos(), ent:GetAngles(), 1)
		if corps then
			local skin = (cfg().BureauOr or {}).skin
			if dore and skin and corps:SkinCount() > skin then corps:SetSkin(skin) end
			t[#t + 1] = corps
			ent.kvnCorps = corps
		end
	end
	local function ajouter(chemin, lpos, lang, s)
		local wp, wa = LocalToWorld(lpos, lang, p, a)
		local m = modeleClient(chemin, wp, wa, s)
		if m then
			t[#t + 1] = m
			places[#places + 1] = { m, lpos, lang, false }
		end
		return m
	end
	local imac = ajouter(VISUELS.ecran, Vector(0, 0, -BASE * S), angle_zero, S)
	local mi = imac and matiereImac()
	if mi then imac:SetMaterial(mi) end
	ajouter(VISUELS.clavier, Vector(13.5, 0, 0.18), Angle(0, 90, 0), 0.42)
	ajouter(VISUELS.souris, Vector(13.5, 12, 0), Angle(0, 90, 0), 0.5)

	local sol = ent:GetPos().z
	local c = def.chaise
	local chaise = c and c.modele
	if istable(chaise) then
		local trouve
		for _, chemin in ipairs(chaise) do
			if isstring(chemin) and modelePresent(chemin) then trouve = chemin break end
		end
		chaise = trouve
	end
	if chaise then
		local wp, wa = LocalToWorld(c.pos or vector_origin, c.ang or angle_zero, p, a)
		wp.z = sol
		local m = modeleClient(chaise, wp, wa, 1)
		if m then

			local skin = (cfg().BureauOr or {}).skin
			if dore and skin and m:SkinCount() > skin then m:SetSkin(skin) end
			t[#t + 1] = m
			places[#places + 1] = { m, c.pos or vector_origin, c.ang or angle_zero, true }
		end
	end



	local logos = {}
	for _, d in ipairs(def.deco or {}) do
		local chemin = d.modele
		if istable(chemin) then
			local trouve
			for _, c2 in ipairs(chemin) do
				if isstring(c2) and modelePresent(c2) then trouve = c2 break end
			end
			chemin = trouve
		end
		local m = chemin and ajouter(chemin, d.pos or vector_origin, d.ang or angle_zero, d.echelle or 1)
		if m then
			local skin = dore and d.skin_or or d.skin
			if skin and m:SkinCount() > skin then m:SetSkin(skin) end
			if d.logo then logos[#logos + 1] = m end
		end
	end
	ent.kvnLogos = #logos > 0 and logos or nil
	ent.kvnLogoOk = false
	ent.kvnModeles, ent.kvnPlaces = t, places
	ent.kvnCle = cleRendu(ent)
	ent.kvnEcran = { R.Ecran(ent) }
	ent.kvnVitre = { R.Vitre(ent) }
	noterPose(ent)
end



local W, H = 1600, 900
surface.CreateFont("KvnEnt.VeilleInitiale", { font = "Kaven Titre", size = 150, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnEnt.VeilleNom", { font = "Kaven Titre", size = 74, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnEnt.VeilleTexte", { font = "Kaven Texte Fort", size = 34, weight = 400, antialias = true, extended = true })
local FOND = Color(10, 31, 38)
local VERRE = Color(5, 6, 8)
local DISQUE = Color(34, 201, 190)
local DISQUE_OR = Color(255, 209, 102)
local DISQUE_FOND = Color(15, 42, 51)
local CRAIE = Color(244, 247, 243)
local CRAIE_DOUX = Color(244, 247, 243, 150)
local disques = {}

local CX, CY = W / 2, 300
local function disque(r)
	local p = disques[r]
	if not p then
		p = {}
		for i = 0, 47 do
			local a = i / 48 * math.pi * 2
			p[#p + 1] = { x = CX + math.cos(a) * r, y = CY + math.sin(a) * r }
		end
		disques[r] = p
	end
	surface.DrawPoly(p)
end

local function initiale(nom)
	return string.upper(string.match(nom or "", "^[%z\1-\127\194-\244][\128-\191]*") or "E")
end


local VEILLE_PATRON, VEILLE_AUTRE, VEILLE_PARTAGE = "Appuie sur E pour ouvrir ton ordi", "Réservé au patron", "Réservé aux patrons"

local function veille(ent)
	local _, dore, nom, id, mien = vu(ent)
	surface.SetDrawColor(FOND)
	surface.DrawRect(0, 0, W, H)
	draw.NoTexture()
	surface.SetDrawColor(dore and DISQUE_OR or DISQUE)
	disque(150)
	surface.SetDrawColor(DISQUE_FOND)
	disque(140)
	if ent.kvnNom ~= nom then ent.kvnNom, ent.kvnInitiale = nom, initiale(nom) end

	local KL = E.Logo
	local logo = id > 0 and KL and KL.DeEntreprise and KL.DeEntreprise(id)
	if logo then
		surface.SetMaterial(logo)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(CX - 100, CY - 100, 200, 200)
	else
		draw.SimpleText(ent.kvnInitiale, "KvnEnt.VeilleInitiale", CX, CY, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	draw.SimpleText(nom, "KvnEnt.VeilleNom", W / 2, 540, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	local sous = mien and VEILLE_PATRON or (ent.GetPartage and ent:GetPartage() and VEILLE_PARTAGE or VEILLE_AUTRE)
	draw.SimpleText(sous, "KvnEnt.VeilleTexte", W / 2, 630, CRAIE_DOUX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end



local PROCHE = 1500 * 1500
local ECRAN = 600 * 600

function R.Dessiner(ent)
	local dist = EyePos():DistToSqr(ent:GetPos())
	if dist > PROCHE then ent:DrawModel() return end
	if ent.kvnCle ~= cleRendu(ent) or not ent.kvnModeles then construire(ent)
	elseif ent.kvnPose and not memePose(ent) then replacer(ent) end

	if not IsValid(ent.kvnCorps) then ent:DrawModel() end

	if ent.kvnLogos and not ent.kvnLogoOk and CurTime() > (ent.kvnLogoEssai or 0) then
		ent.kvnLogoEssai = CurTime() + 1
		local KL = E.Logo
		if KL and KL.PoserSurModele then
			local ok = true
			local _, _, _, idVu = vu(ent)
			for _, m in ipairs(ent.kvnLogos) do
				local pose = KL.PoserSurModele(m, idVu)


				if not pose and KL.PoserEmbleme and ent.GetDomaine then KL.PoserEmbleme(m, ent:GetDomaine()) end
				ok = pose and ok
			end
			ent.kvnLogoOk = ok
		end
	end
	for _, m in ipairs(ent.kvnModeles) do if IsValid(m) then m:DrawModel() end end


	local v = ent.kvnVitre
	if v and v[1] and (EyePos() - v[1]):Dot(v[2]:Up()) > 0 then
		cam.Start3D2D(v[1] + v[2]:Up() * math.max(0.07, math.sqrt(dist) * 0.00025), v[2], 0.01)
			surface.SetDrawColor(VERRE)
			surface.DrawRect(0, 0, math.floor(v[3] * 100 + 0.5), math.floor(v[4] * 100 + 0.5))
		cam.End3D2D()
	end
	if dist > ECRAN then return end



	local ordi = E.Ordi
	if ordi and ordi.PageVisible and ordi.PageVisible(ent) then return end
	local o, a, l = ent.kvnEcran[1], ent.kvnEcran[2], ent.kvnEcran[3]
	if not o or (EyePos() - o):Dot(a:Up()) <= 0 then return end
	cam.Start3D2D(o - a:Up() * 0.02, a, l / W)
		veille(ent)
	cam.End3D2D()
end

function R.DessinerTranslucide() end



E.Ordi = E.Ordi or {}
local API = E.Ordi
local O = { file = {} }
local DUREE, FOV = 0.8, 60


local REMPLI_H, REMPLI_L = 0.94, 0.94
local PAGE_L, PAGE_H = 1600, 900

local function tangentes(fov)
	local tv = math.tan(math.rad(fov / 2)) * 0.75
	return tv * ScrW() / ScrH(), tv
end



local function dalle(ent)
	local o, a, l, h = R.Ecran(ent, 0)
	if not o then return end
	local X, Y, N = a:Forward(), a:Right(), a:Up()


	local fo = o - X * (BORD * S) - Y * (BORD * S)
	local fl, fh = (VITRE.y1 - VITRE.y0) * S, (VITRE.z1 - Z_PIED) * LONG * S
	return { o = o, X = X, Y = Y, N = N, l = l, h = h, centre = o + X * (l / 2) + Y * (h / 2),
		face = { o = fo, l = fl, h = fh, centre = fo + X * (fl / 2) + Y * (fh / 2) } }
end

local function vueCible(d)
	local th, tv = tangentes(FOV)
	local f = d.face
	local dist = math.max((f.h / 2) / (REMPLI_H * tv), (f.l / 2) / (REMPLI_L * th))
	local ang = (-d.N):Angle()
	local r0, u0 = ang:Right(), ang:Up()
	local roulis = math.deg(math.atan2(d.X:Dot(u0), d.X:Dot(r0)))
	local a1 = Angle(ang.p, ang.y, ang.r)
	a1:RotateAroundAxis(a1:Forward(), roulis)
	if a1:Right():Dot(d.X) < 0.99 then
		a1 = Angle(ang.p, ang.y, ang.r)
		a1:RotateAroundAxis(a1:Forward(), -roulis)
	end
	return { pos = f.centre + d.N * dist, ang = a1, fov = FOV }
end

local function coins(d)
	return { d.o, d.o + d.X * d.l, d.o + d.Y * d.h, d.o + d.X * d.l + d.Y * d.h }
end

local function rectCalcule(d, vue)
	local th, tv = tangentes(vue.fov)
	local F, Rr, U = vue.ang:Forward(), vue.ang:Right(), vue.ang:Up()
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for _, p in ipairs(coins(d)) do
		local v = p - vue.pos
		local z = v:Dot(F)
		if z <= 0.1 then return nil end
		local x = ScrW() / 2 * (1 + v:Dot(Rr) / (z * th))
		local y = ScrH() / 2 * (1 - v:Dot(U) / (z * tv))
		x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
	end
	return { x0, y0, x1 - x0, y1 - y0 }
end






local function vueDessinee()
	local f = render and render.GetViewSetup
	local v = isfunction(f) and f() or nil
	if istable(v) and isvector(v.origin) and isangle(v.angles) and tonumber(v.fov) and tonumber(v.width) and tonumber(v.height)
		and v.width > 0 and v.height > 0 then
		local w, h = v.width, v.height
		local fov = v.fov


		if tonumber(v.fov_unscaled) and math.abs(fov - v.fov_unscaled) < 1e-3 and math.abs(w / h - 4 / 3) > 1e-3 then
			fov = math.deg(2 * math.atan(math.tan(math.rad(fov / 2)) * 0.75 * w / h))
		end
		local th = math.tan(math.rad(fov / 2))
		return { pos = v.origin, ang = v.angles, th = th, tv = th * h / w, x = tonumber(v.x) or 0, y = tonumber(v.y) or 0, w = w, h = h }
	end
	local d = O.derniere
	if not d then return nil end
	local th, tv = tangentes(d.fov)
	return { pos = d.pos, ang = d.ang, th = th, tv = tv, x = 0, y = 0, w = ScrW(), h = ScrH() }
end
API.VueDessinee = vueDessinee


local function rectProjete(d, v)
	if not v then return nil end
	local F, Rr, U = v.ang:Forward(), v.ang:Right(), v.ang:Up()
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for _, p in ipairs(coins(d)) do
		local q = p - v.pos
		local z = q:Dot(F)
		if z <= 0.1 then return nil end
		local x = v.x + v.w / 2 * (1 + q:Dot(Rr) / (z * v.th))
		local y = v.y + v.h / 2 * (1 - q:Dot(U) / (z * v.tv))
		x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
	end
	return { x0, y0, x1 - x0, y1 - y0 }
end
API.RectProjete = function(ent, v) local d = dalle(ent) return d and rectProjete(d, v or vueDessinee()) end


function API.VersPage(type_, donnees)
	local code = "if(window.KO)KO.recevoir(" .. string.format("%q", tostring(type_)) .. ","
		.. (donnees ~= nil and util.TableToJSON({ donnees }) or "[null]") .. "[0])"

	local T = API.Tablette
	if T and T.Ouverte and T.Ouverte() then return T.Js(code) end
	if IsValid(O.html) and O.pret then O.html:RunJavascript(code) else O.file[#O.file + 1] = code end
end

local function envoyerTaille()
	if not (IsValid(O.html) and O.pret) then return end
	local w, h = O.html:GetWide(), O.html:GetTall()
	local z = math.min(h / PAGE_H, w / PAGE_L)
	if z > 0 then O.html:RunJavascript(string.format("if(window.KO&&KO.taille)KO.taille(%.2f,%.2f,%.5f)", w / z, h / z, z)) end
end


local function pixels(r)
	local x, y = math.floor(r[1] + 0.5), math.floor(r[2] + 0.5)
	return x, y, math.floor(r[1] + r[3] + 0.5) - x, math.floor(r[2] + r[4] + 0.5) - y
end
API.Pixels = pixels

local function poserPage(r)
	if not (IsValid(O.html) and r) then return end
	local x, y, w, h = pixels(r)
	if w < 64 or h < 40 then return end
	local ox, oy = O.html:GetPos()
	if ox ~= x or oy ~= y then O.html:SetPos(x, y) end
	if O.html:GetWide() ~= w or O.html:GetTall() ~= h then
		O.html:SetSize(w, h)
		envoyerTaille()
	end
end


local function pageVide(nom)
	nom = string.gsub(nom or "", "[<>&\"]", "")
	return "<!DOCTYPE html><html><head><meta charset='utf-8'><style>html,body{margin:0;height:100%;background:#0A1F26;"
		.. "color:#F4F7F3;font:28px sans-serif;display:flex;align-items:center;justify-content:center;flex-direction:column}"
		.. "b{font-size:44px;margin-bottom:14px}</style></head><body><b>" .. nom .. "</b><span>Ordinateur de l'entreprise</span>"
		.. "<script>window.KO={recevoir:function(){},taille:function(){}};</script></body></html>"
end

local actions = {}
local function actionPage(nom, json)
	nom = tostring(nom or "")
	if nom == "fermer" then API.Fermer() return end
	if O.phase ~= "ouvert" or #nom > 40 then return end
	local t = RealTime()
	for i = #actions, 1, -1 do if t - actions[i] > 1 then table.remove(actions, i) end end
	if #actions >= 5 then return end
	actions[#actions + 1] = t
	json = isstring(json) and json or ""
	if #json > 4000 then return end
	hook.Run("KvnEnt_OrdiAction", nom, json, O.ent)
end

local montrerPage
local function creerPage()
	local fond = vgui.Create("EditablePanel")
	fond:SetPos(0, 0)
	fond:SetSize(ScrW(), ScrH())
	fond.Paint = function() end
	fond.OnMousePressed = function() if O.phase == "ouvert" then API.Fermer() end end
	fond.OnKeyCodePressed = function(_, k) if k == KEY_ESCAPE then API.Fermer() end end
	local html = vgui.Create("DHTML", fond)
	html:SetAllowLua(false)
	html:SetPaintedManually(true)
	html:SetMouseInputEnabled(false)



	local r = O.dalle and O.cible and rectCalcule(O.dalle, O.cible)
	local x0, y0, w0, h0
	if r then x0, y0, w0, h0 = pixels(r) end
	if w0 and w0 >= 64 and h0 >= 40 then
		html:SetPos(x0, y0)
		html:SetSize(w0, h0)
	else
		html:SetSize(math.floor(ScrW() * 0.8), math.floor(ScrH() * 0.8))
	end
	html.OnDocumentReady = function(self)
		if O.html ~= self then return end
		self:AddFunction("gmod", "action", function(nom, json)
			local ok, err = pcall(actionPage, nom, json)
			if not ok then ErrorNoHalt("[Entreprises] ordinateur, action " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
		end)
		O.pret = true
		envoyerTaille()
		for _, code in ipairs(O.file) do self:RunJavascript(code) end
		O.file = {}
		montrerPage()
	end
	O.pret, O.file = false, {}
	local page = isfunction(API.PageHTML) and API.PageHTML()
	html:SetHTML(isstring(page) and page ~= "" and page or pageVide(IsValid(O.ent) and O.ent:GetNomEntreprise()))
	fond:MakePopup()
	fond:SetKeyboardInputEnabled(true)
	O.fond, O.html = fond, html
end

function montrerPage()
	if O.visible or not (IsValid(O.html) and O.pret) or O.phase ~= "ouvert" then return end
	local r = rectCalcule(O.dalle, O.cible)
	if not r then return end
	poserPage(r)
	O.html:SetPaintedManually(false)
	O.html:SetMouseInputEnabled(true)
	O.visible = true
	API.VersPage("afficher", {})
end


local function sortie(x)
	x = math.Clamp(x, 0, 1)
	if x < 0.5 then return 4 * x * x * x end
	local y = -2 * x + 2
	return 1 - y * y * y / 2
end
local finirRetour

hook.Add("CalcView", "KvnEnt_Ordinateur", function(_, origine, angles, fov)
	if not O.phase then return end
	local c = O.cible
	local k = sortie((RealTime() - O.debut) / DUREE)
	local vue
	if O.phase == "aller" then
		local d = O.depart or { pos = origine, ang = angles, fov = fov }
		vue = { pos = LerpVector(k, d.pos, c.pos), ang = LerpAngle(k, d.ang, c.ang), fov = Lerp(k, d.fov or fov, c.fov) }
		if k >= 1 then O.phase = "ouvert" montrerPage() end
	elseif O.phase == "ouvert" then
		vue = c
	else
		local d = O.depart or c
		vue = { pos = LerpVector(k, d.pos, origine), ang = LerpAngle(k, d.ang, angles), fov = Lerp(k, d.fov, fov) }
		if k >= 1 then finirRetour() end
	end
	O.derniere = vue
	return { origin = vue.pos, angles = vue.ang, fov = vue.fov, drawviewer = false }
end)






local CACHES = {
	CHudHealth = true, CHudBattery = true, CHudAmmo = true, CHudSecondaryAmmo = true, CHudCrosshair = true,
	CHudWeaponSelection = true, CHudDamageIndicator = true, CHudZoom = true, DarkRP_HUD = true, DarkRP_EntityDisplay = true,
	DarkRP_LocalPlayerHUD = true, DarkRP_Agenda = true, DarkRP_Hungermod = true, DarkRP_LockdownHUD = true,
	DarkRP_ChatReceivers = true,
	KavenHUD = true, KavenLevelForge = true, KavenCleDuJour = true, KavenNoms = true,
	KvnPolice = true, KvnGangs = true, KvnCombat = true, KvnChasseur = true, KvnEntreprises = true,



	KavenZoneSure = true, KvnNotif = true, KvnChat = true,
}
API.HUDCache = CACHES


local function notifications()
	local I = KAVEN and KAVEN.Interface
	if I and isfunction(I.DessinerNotifications) then I.DessinerNotifications() end
end

local function surveiller()
	if O.phase ~= "aller" and O.phase ~= "ouvert" then return end
	local p, ent = LocalPlayer(), O.ent
	local portee = (cfg().BureauPorteeOrdi or 110) + 40
	if not IsValid(ent) or not IsValid(p) or not p:Alive() or p:GetPos():DistToSqr(ent:GetPos()) > portee * portee
		or gui.IsGameUIVisible() or (RealTime() - O.ouvertA > 2 and not (ent.GetPartage and ent:GetPartage()) and ent:GetUtilisateur() ~= p) then
		API.Fermer()
		return
	end


	local cle = cleRendu(ent)
	if cle ~= O.cle then
		O.cle = cle
		local d = dalle(ent)
		if d then O.dalle, O.cible = d, vueCible(d) end
	end
	if O.phase == "ouvert" and not O.visible then montrerPage() end
end

local HOOKS = { "HUDShouldDraw", "PreDrawViewModel", "PreDrawPlayerHands", "PrePlayerDraw", "OnPauseMenuShow",
	"PostDrawHUD", "OnScreenSizeChanged", "HUDPaint" }

local function poserHooks()
	hook.Add("HUDShouldDraw", "KvnEnt_Ordinateur", function(nom) if CACHES[nom] then return false end end)
	hook.Add("HUDPaint", "KvnEnt_Ordinateur", notifications)
	hook.Add("PreDrawViewModel", "KvnEnt_Ordinateur", function() return true end)
	hook.Add("PreDrawPlayerHands", "KvnEnt_Ordinateur", function() return true end)
	hook.Add("PrePlayerDraw", "KvnEnt_Ordinateur", function(p) if p == LocalPlayer() then return true end end)
	hook.Add("OnPauseMenuShow", "KvnEnt_Ordinateur", function()
		if O.phase == "aller" or O.phase == "ouvert" then
			API.Fermer()
			return false
		end
	end)

	hook.Add("PostDrawHUD", "KvnEnt_Ordinateur", function()
		if O.phase ~= "ouvert" or not O.visible then return end
		local r = rectProjete(O.dalle, vueDessinee())
		if r then poserPage(r) end
	end)
	hook.Add("OnScreenSizeChanged", "KvnEnt_Ordinateur", function()
		if not (O.phase and O.dalle) then return end
		if IsValid(O.fond) then O.fond:SetSize(ScrW(), ScrH()) end
		O.cible = vueCible(O.dalle)
		if O.visible then poserPage(rectCalcule(O.dalle, O.cible)) end
	end)
	timer.Create("KvnEnt_Ordinateur", 0.25, 0, surveiller)
end

local function retirerHooks()
	for _, h in ipairs(HOOKS) do hook.Remove(h, "KvnEnt_Ordinateur") end
	timer.Remove("KvnEnt_Ordinateur")
end

function finirRetour()
	O.phase, O.depart, O.derniere, O.cible, O.dalle, O.ent = nil, nil, nil, nil, nil, nil
	retirerHooks()
	if API.GProtectHUD then API.GProtectHUD(false) end
end

function API.EstOuvert() return O.phase == "aller" or O.phase == "ouvert" end

function API.PageVisible(ent) return O.visible == true and O.phase == "ouvert" and O.ent == ent end
function API.Entite() return O.ent end



function API.Inscrire()
	local Me = KAVEN and KAVEN.Menus
	if not (Me and Me.Enregistrer) then return nil end
	Me.Enregistrer("entreprise", function() return API.EstOuvert() end, function() API.Fermer() end)
	Me.Enregistrer("entreprise_chambre", function() return isfunction(API.ChambreOuverte) and API.ChambreOuverte() == true end,
		function() API.FermerChambre() end)
	return Me
end
hook.Add("InitPostEntity", "KvnEnt_Menus", function() API.Inscrire() end)
API.Inscrire()





local function cacherForge()
	local F = KAVEN and KAVEN.Forge
	if not istable(F) then return end
	if IsValid(F.Panel) then F.Panel:SetVisible(false) end
	if istable(F.Plein) and IsValid(F.Plein.Panel) then F.Plein.Panel:SetVisible(false) end
	F.Shown = false
end
API.CacherForge = cacherForge





local function gProtectHUD(ouvrir)
	local cfgG = istable(gProtect) and istable(gProtect.config) and gProtect.config or nil
	if not cfgG then return end
	if ouvrir then
		if O.gpHUD == nil then O.gpHUD = cfgG.EnableOwnershipHUD end
		cfgG.EnableOwnershipHUD = false
	elseif O.gpHUD ~= nil then
		cfgG.EnableOwnershipHUD = O.gpHUD
		O.gpHUD = nil
	end
end
API.GProtectHUD = gProtectHUD



function API.Ouvrir(ent, depart, guide)
	if not IsValid(ent) or API.EstOuvert() then return end

	if API.Tablette and API.Tablette.Ouverte and API.Tablette.Ouverte() then API.Tablette.Fermer(true) end
	local d = dalle(ent)
	if not d then return end
	local Me = API.Inscrire()
	if Me and Me.FermerAutres then Me.FermerAutres("entreprise") end
	O.depart = O.phase == "retour" and O.derniere or nil
	if not O.depart and istable(depart) and isvector(depart.pos) and isangle(depart.ang) then
		O.depart = { pos = depart.pos, ang = depart.ang }
	end
	O.ent, O.dalle, O.cle = ent, d, cleRendu(ent)
	O.cible = vueCible(d)
	O.phase, O.debut, O.ouvertA, O.visible = "aller", RealTime(), RealTime(), false
	retirerHooks()
	poserHooks()
	cacherForge()
	gProtectHUD(true)
	creerPage()

	if guide then API.VersPage("guide", { etape = "commande" }) end
	hook.Run("KvnEnt_OrdiOuvert", ent)
end


function API.Fermer(serveur)
	if not API.EstOuvert() then return end
	if IsValid(O.fond) then O.fond:Remove() end
	O.fond, O.html, O.pret, O.visible, O.file = nil, nil, false, false, {}
	O.depart = O.derniere or O.cible
	O.phase, O.debut = "retour", RealTime()
	timer.Remove("KvnEnt_Ordinateur")
	if not serveur then
		net.Start("kvn_ent_bureau")
		net.WriteUInt(2, 2)
		net.SendToServer()
	end
	hook.Run("KvnEnt_OrdiFerme")
	timer.Create("KvnEnt_OrdiRetour", DUREE + 0.5, 1, function() if O.phase == "retour" then finirRetour() end end)
end

net.Receive("kvn_ent_bureau", function()
	local op = net.ReadUInt(2)
	if op == 1 then
		local ent = net.ReadEntity()
		local depart
		if net.ReadBool() then depart = { pos = net.ReadVector(), ang = net.ReadAngle() } end
		local guide = net.ReadBool()
		API.Ouvrir(ent, depart, guide)
	elseif op == 2 then
		API.Fermer(true)
	end
end)

gameevent.Listen("entity_killed")
hook.Add("entity_killed", "KvnEnt_Ordinateur", function(d)
	local p = LocalPlayer()
	if API.EstOuvert() and IsValid(p) and d.entindex_killed == p:EntIndex() then API.Fermer() end
end)

