-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81d-caisses-facade.lua




















local C = KAVEN.Caisses
local V = C.Ville
local N = KAVEN.Net

local ACTIF = CreateClientConVar("kaven_caisses_facade", "1", true, false, "La bande des caisses sur la facade du parking de la mairie (0 pour la couper).")
local sonCvar = GetConVar("kaven_caisses_son")
local imagesCvar = GetConVar("kaven_caisses_images")

C.Facade = C.Facade or {}
local F = C.Facade



local PAGE_L, PAGE_H = 2048, 239
local NIVEAUX = 2
local DRAPEAUX = bit.bor(4, 8, 256, 512)
local LITTERAL = RT_SIZE_LITERAL or 8
local PORTEE_PAGE = 5000
local PORTEE_VUE = 4500



local geo
local function geometrie()
	local e = V.Facade
	if not e or not (KAVEN.Cartes and KAVEN.Cartes.EstRockford and KAVEN.Cartes.EstRockford()) then geo = nil return end
	local n = e.normale:GetNormalized()
	local ang = n:Angle()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	local x, y = ang:Forward(), ang:Right()
	geo = {
		centre = e.centre, normale = n, l = e.l, h = e.h, ang = ang,
		origine = e.centre - x * (e.l / 2) - y * (e.h / 2) + n * (e.decalage or 1),
		rayon = math.sqrt(e.l * e.l + e.h * e.h) / 2,
	}
end
F.Geo = function() return geo end



local function cible(nom, w, h)
	local rt = GetRenderTargetEx(nom, w, h, LITTERAL, MATERIAL_RT_DEPTH_NONE, DRAPEAUX, 0, IMAGE_FORMAT_BGRA8888)
	local mat = CreateMaterial(nom .. "_m", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(), ["$translucent"] = "1",
		["$vertexalpha"] = "1", ["$vertexcolor"] = "1", ["$nolod"] = "1",
	})
	return { rt = rt, mat = mat, w = w, h = h, u = w / rt:Width(), v = h / rt:Height(), tw = rt:Width(), th = rt:Height() }
end

local niveaux
local function lesNiveaux()
	if niveaux then return niveaux end
	niveaux = {}
	for n = 0, NIVEAUX do
		local w, h = math.floor(PAGE_L / 2 ^ n + 0.5), math.floor(PAGE_H / 2 ^ n + 0.5)
		niveaux[n] = cible(string.format("kvn_facade_%d_%dx%d", n, w, h), w, h)
	end
	return niveaux
end


local function uvRecales(u0, v0, u1, v1, tw, th)
	local du, dv = 0.5 / tw, 0.5 / th
	return (u0 - du) / (1 - 2 * du), (v0 - dv) / (1 - 2 * dv), (u1 - du) / (1 - 2 * du), (v1 - dv) / (1 - 2 * dv)
end


local function copier(dest, mat, w, h, tw, th)
	render.PushRenderTarget(dest.rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0)
	cam.Start2D()
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
		local a, b, c, d = uvRecales(0, 0, w / tw, h / th, tw, th)
		surface.DrawTexturedRectUV(0, 0, dest.w, dest.h, a, b, c, d)
		render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()
end



local nav = { etat = "absent", jusqua = 0, pret = false }
F.Nav = nav
local etat = { fil = {}, file = {}, ouverture = nil }
F.Etat = etat

local function js(code) if IsValid(nav.html) then nav.html:QueueJavascript(code) end end
local function versPage(genre, t) js("KavenCaisses.recevoir(" .. string.format("%q", genre) .. "," .. util.TableToJSON(t or {}) .. ")") end


local function animer(s) nav.jusqua = math.max(nav.jusqua, RealTime() + s) end

local function detruire()
	if IsValid(nav.html) then nav.html:Remove() end
	nav.html, nav.etat, nav.pret = nil, "absent", false
end

local function repos()
	versPage("spectRepos", { fil = etat.fil, file = etat.file })
	animer(5)
end



local function lancerOuverture(o)
	local retard = CurTime() - o.debut
	if retard > 1 then return end
	local d = { qui = o.qui, caisse = o.caisse, nombre = o.nombre, lots = o.lots, graine = o.graine }
	local function go()
		if not IsValid(nav.html) or etat.ouverture ~= o then return end
		versPage("spectOuvre", d)
		animer((o.duree or 8) + (o.revele or 6) + 3)
	end
	if retard < 0 then timer.Create("kaven_facade_depart", -retard, 1, go) else go() end
end

local function creer()
	if nav.etat ~= "absent" or not KAVEN.CaissesWeb or not C.CataloguePage then return end
	local h = vgui.Create("DHTML")
	nav.html, nav.etat, nav.depuis = h, "chargement", RealTime()
	h:SetPos(0, 0)
	h:SetSize(PAGE_L, PAGE_H)
	h:SetMouseInputEnabled(false)
	h:SetKeyboardInputEnabled(false)
	h:SetAllowLua(false)
	h:SetPaintedManually(true)
	h:AddFunction("kaven", "journal", function(t) MsgN("[KAVEN] facade (page) : " .. string.sub(tostring(t or ""), 1, 300)) end)
	function h:OnDocumentReady()
		if nav.html ~= self then return end
		local images = imagesCvar and imagesCvar:GetString() or ""
		local config = { images = images ~= "" and images or C.Images or "https://kavenrp.fr/caisses/", son = true, volume = 0, spect = true, sid = "" }
		self:QueueJavascript("KavenCaisses.recevoir('init',{catalogue:" .. util.TableToJSON(C.CataloguePage()) .. ",config:" .. util.TableToJSON(config) .. "})")
		nav.etat, nav.pret, nav.volume = "pret", true, nil
		repos()
		if etat.ouverture then lancerOuverture(etat.ouverture) end
	end
	h:SetHTML(table.concat(KAVEN.CaissesWeb))
end



local rtChauffe
local VISIBLE = math.cos(math.rad(75))


local function facadeVisible()
	local oeil = EyePos()
	local dx, dy, dz = oeil.x - geo.centre.x, oeil.y - geo.centre.y, oeil.z - geo.centre.z
	local face = dx * geo.normale.x + dy * geo.normale.y + dz * geo.normale.z
	local d2 = dx * dx + dy * dy + dz * dz
	if face <= 1 or d2 > PORTEE_VUE * PORTEE_VUE then return false end
	local d = math.sqrt(d2)
	local vue = EyeVector()
	local devant = -(dx * vue.x + dy * vue.y + dz * vue.z)
	return not (devant + geo.rayon <= 0 or (devant + geo.rayon) < VISIBLE * math.max(d - geo.rayon, 1)), face, d2, d
end

hook.Add("PostRenderVGUI", "kaven_caisses_facade", function()
	if not geo or not ACTIF:GetBool() then return end
	local d2 = EyePos():DistToSqr(geo.centre)
	if nav.etat == "absent" then
		if d2 < PORTEE_PAGE * PORTEE_PAGE then creer() end
		return
	end
	local html = nav.html
	if not IsValid(html) then return detruire() end

	if d2 > (PORTEE_PAGE + 1500) ^ 2 then
		nav.loin = nav.loin or RealTime()
		if RealTime() - nav.loin > 60 then detruire() end
		return
	end
	nav.loin = nil
	if nav.etat == "chargement" then
		if RealTime() - nav.depuis > 40 then MsgN("[KAVEN] facade : la page ne repond pas.") detruire() nav.etat = "echec" end
		return
	end
	if RealTime() > nav.jusqua or d2 > PORTEE_VUE * PORTEE_VUE then return end

	html:Think()



	if not facadeVisible() then return end
	html:UpdateHTMLTexture()
	rtChauffe = rtChauffe or GetRenderTargetEx("kvn_facade_chauffe", 64, 64, LITTERAL, MATERIAL_RT_DEPTH_NONE, DRAPEAUX, 0, IMAGE_FORMAT_BGRA8888)
	render.PushRenderTarget(rtChauffe)
	cam.Start2D()
		local ok = pcall(html.PaintManual, html)
	cam.End2D()
	render.PopRenderTarget()
	if not ok then return detruire() end
	local mat = html:GetHTMLMaterial()
	local tex = mat and mat:GetTexture("$basetexture")
	local tw, th = tex and tex:Width() or 0, tex and tex:Height() or 0
	if tw < PAGE_L or th < PAGE_H then return end
	local niv = lesNiveaux()
	copier(niv[0], mat, PAGE_L, PAGE_H, tw, th)
	for k = 1, NIVEAUX do copier(niv[k], niv[k - 1].mat, niv[k - 1].w, niv[k - 1].h, niv[k - 1].tw, niv[k - 1].th) end
	nav.copie = RealTime()
end)



hook.Add("PostDrawTranslucentRenderables", "kaven_caisses_facade", function(profondeur, ciel)
	if profondeur or ciel or not geo or not nav.copie or not ACTIF:GetBool() then return end
	local visible, face, d2, d = facadeVisible()
	if not visible then return end

	local fov = LocalPlayer():GetFOV() or 75
	local pxParUniteA1 = ScrH() / (2 * math.tan(math.rad(fov / 2)) * 0.75)
	local cos = math.max(face / d, 0.2)
	local texelsParPixel = (PAGE_L / geo.l) * d / pxParUniteA1 / math.sqrt(cos)
	local lod = math.Clamp(math.log(math.max(texelsParPixel, 1e-3) / 1.3) / 0.693147, 0, NIVEAUX)
	local n0 = math.floor(lod)
	local f = lod - n0
	local niv = lesNiveaux()
	local echelle = 0.1
	cam.Start3D2D(geo.origine, geo.ang, echelle)
		local L, H = geo.l / echelle, geo.h / echelle
		local a = niv[n0]
		surface.SetMaterial(a.mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRectUV(0, 0, L, H, 0, 0, a.u, a.v)
		if f > 0.02 and niv[n0 + 1] then
			local b = niv[n0 + 1]
			surface.SetMaterial(b.mat)
			surface.SetDrawColor(255, 255, 255, math.floor(f * 255))
			surface.DrawTexturedRectUV(0, 0, L, H, 0, 0, b.u, b.v)
		end
	cam.End3D2D()
end)



timer.Create("kaven_caisses_facade_son", 0.25, 0, function()
	if not geo or not nav.pret then return end
	local d = EyePos():Distance(geo.centre)
	local on = ACTIF:GetBool() and (not sonCvar or sonCvar:GetBool())

	local v = on and 0.9 * math.Clamp(1 - (d - 500) / 2000, 0, 1) ^ 1.5 or 0
	if not nav.volume or math.abs(nav.volume - v) > 0.02 then
		nav.volume = v
		versPage("spectSon", { on = v > 0, volume = v })
	end
end)




local avaitFocus = true
timer.Create("kaven_caisses_facade_focus", 1, 0, function()
	local f = system.HasFocus()
	if f and not avaitFocus then animer(1.5) end
	avaitFocus = f
end)

local OR_, CRAIE = Color(255, 209, 102), Color(244, 247, 243)

N.RecevoirBrut("kvn.caisses.ecran", function()
	local genre = net.ReadString()
	local n = net.ReadUInt(32)
	local d = util.JSONToTable(util.Decompress(net.ReadData(n)) or "", false, true)
	if not istable(d) then return end
	if genre == "repos" then
		etat.fil, etat.file, etat.ouverture = istable(d.fil) and d.fil or {}, istable(d.file) and d.file or {}, nil
		if nav.pret then repos() end
	elseif genre == "fil" then
		etat.fil = istable(d.fil) and d.fil or {}
		if nav.pret and not etat.ouverture then repos() end
	elseif genre == "file" then
		etat.file = istable(d.file) and d.file or {}
		if nav.pret and not etat.ouverture then repos() end
	elseif genre == "ouverture" then
		etat.ouverture = { qui = d.qui, caisse = d.caisse, nombre = d.nombre, lots = d.lots, graine = d.graine,
			debut = tonumber(d.debut) or CurTime(), duree = tonumber(d.duree) or 8, revele = tonumber(d.revele) or 6 }
		etat.file = istable(d.file) and d.file or etat.file

		if nav.pret and geo and EyePos():DistToSqr(geo.centre) < PORTEE_PAGE * PORTEE_PAGE then lancerOuverture(etat.ouverture) end
	elseif genre == "numeroUn" then
		chat.AddText(OR_, "★ ", CRAIE, tostring(d.nom or "?"), Color(200, 210, 212), " a maintenant les plus beaux skins de la ville.")
	end
end)






local ENCRE, PROFOND = Color(15, 42, 51), Color(10, 31, 38)
local ROUGE_SECRET = Color(255, 110, 100)
local TURQ = Color(34, 201, 190)

local polices = {}
local function police(famille, taille)
	local nom = "KvnBorne." .. famille .. taille
	if not polices[nom] then
		surface.CreateFont(nom, { font = famille == "T" and "Kaven Titre" or "Kaven Texte Gras", size = taille, weight = 400, antialias = true, extended = true })
		polices[nom] = true
	end
	return nom
end

local function texte(t, pol, x, y, c, ax, ay) draw.SimpleText(t, pol, x, y, c, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP) end



local web = {}
local function imageCaisse(id)
	local m = web[id]
	if m ~= nil then return m or nil end
	web[id] = false
	local chemin = "kaven_caisses/n/" .. id .. ".png"
	local function charger()
		local mat = Material("../data/" .. chemin, "smooth mips")
		web[id] = (mat and not mat:IsError()) and mat or false
	end
	if file.Exists(chemin, "DATA") then charger() return web[id] or nil end
	local base = (imagesCvar and imagesCvar:GetString() ~= "" and imagesCvar:GetString()) or C.Images or "https://kavenrp.fr/caisses/"
	http.Fetch(base .. "n/c/" .. id .. ".png", function(corps, _, _, code)
		if code ~= 200 or #corps < 500 or string.sub(corps, 2, 4) ~= "PNG" then return end
		file.CreateDir("kaven_caisses/n")
		file.Write(chemin, corps)
		charger()
	end)
	return nil
end

local function etoile(cx, cy, r, branches, creux, c)
	local pts = {}
	for i = 0, branches * 2 - 1 do
		local a = math.pi * i / branches - math.pi / 2
		local rr = (i % 2 == 0) and r or r * creux
		pts[#pts + 1] = { x = cx + math.cos(a) * rr, y = cy + math.sin(a) * rr }
	end
	draw.NoTexture()
	surface.SetDrawColor(c)
	for i = 1, #pts do surface.DrawPoly({ { x = cx, y = cy }, pts[i], pts[i % #pts + 1] }) end
end




local SOCLE, PIED, COQUE = Color(8, 24, 32), Color(15, 42, 51), Color(18, 52, 63)
local function teinte(c, k) return Color(math.min(255, c.r * k), math.min(255, c.g * k), math.min(255, c.b * k)) end

local function quad(a, b, c, d, col)
	render.DrawQuad(a, b, c, d, col)
	render.DrawQuad(d, c, b, a, col)
end


local function sol() return V.BorneSol or 0 end


local function boite(ent, mi, ma, c)
	local z0 = sol()
	local function p(x, y, z) return ent:LocalToWorld(Vector(x, y, z + z0)) end
	local a, b, cc, d = p(ma.x, mi.y, mi.z), p(ma.x, ma.y, mi.z), p(ma.x, ma.y, ma.z), p(ma.x, mi.y, ma.z)
	local e, f, g, h = p(mi.x, mi.y, mi.z), p(mi.x, ma.y, mi.z), p(mi.x, ma.y, ma.z), p(mi.x, mi.y, ma.z)
	quad(a, b, cc, d, c)
	quad(f, e, h, g, teinte(c, 0.7))
	quad(e, a, d, h, teinte(c, 0.82))
	quad(b, f, g, cc, teinte(c, 0.82))
	quad(d, cc, g, h, teinte(c, 1.35))
end


local ECRAN_L, ECRAN_H = 44, 30
local N_ECRAN = Vector(0.819, 0, 0.574)
local BAS, HAUT = Vector(10, 0, 38), Vector(-7.2, 0, 62.6)

local function coque(ent)
	local z0 = Vector(0, 0, sol())
	local function p(v) return ent:LocalToWorld(v + z0) end
	local dos = -N_ECRAN * 5
	local g, d = Vector(0, -ECRAN_L / 2 - 2, 0), Vector(0, ECRAN_L / 2 + 2, 0)
	local hb, hh = BAS + Vector(1.2, 0, -1.6), HAUT + Vector(-1.2, 0, 1.6)
	local a, b, c, e = p(hb + g), p(hb + d), p(hh + d), p(hh + g)
	local a2, b2, c2, e2 = p(hb + g + dos), p(hb + d + dos), p(hh + d + dos), p(hh + g + dos)
	quad(a, b, c, e, COQUE)
	quad(b2, a2, e2, c2, teinte(COQUE, 0.6))
	quad(e, c, c2, e2, teinte(COQUE, 1.3))
	quad(a2, b2, b, a, teinte(COQUE, 0.5))
	quad(a2, a, e, e2, teinte(COQUE, 0.8))
	quad(b, b2, c2, c, teinte(COQUE, 0.8))
end

local function faceBorne(w, h)
	draw.RoundedBox(26, 0, 0, w, h, Color(34, 201, 190))
	draw.RoundedBox(22, 5, 5, w - 10, h - 10, Color(11, 32, 40))

	etoile(44, 46, 23, 20, 0.79, PROFOND)
	etoile(44, 46, 19, 20, 0.79, TURQ)
	texte("K", police("T", 22), 44, 47, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	texte("CAISSES", police("T", 40), 76, 46, CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)



	local l = {}
	for _, x in ipairs(C.Liste) do
		if C.AVendre(x) then l[#l + 1] = x end
	end
	local c = l[math.floor(CurTime() / 2.4) % #l + 1]
	local moment = C.MomentDe(c)
	local img = imageCaisse(c.id)
	if img and img:Width() > 0 then
		local iw, ih = img:Width(), img:Height()
		local bw, bh = 196, 196 * ih / iw
		if bh > 170 then bh = 170 bw = bh * iw / ih end
		surface.SetMaterial(img)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(math.floor(122 - bw / 2), math.floor(186 - bh / 2), math.floor(bw), math.floor(bh))
	end
	texte(c.nom, police("T", 28), 232, 110, OR_, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	local t, x, y = 50, 232, 150
	draw.RoundedBox(11, x, y + 4, t, t, PROFOND)
	draw.RoundedBox(11, x, y, t, t, Color(236, 242, 240))
	texte("E", police("T", 30), x + t / 2, y + t / 2, ENCRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if moment then


		local date = c.evenement.jusque and "25 décembre" or nil
		texte(moment == "avant" and "Black Friday" or date and "Jusqu'au" or "Ouverte jusqu'à", police("G", 21), x + t + 11, y + 13, CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		texte(date or C.QuandTexte(moment == "avant" and c.evenement.debut or c.evenement.fin), police("G", 21), x + t + 11, y + 37, ROUGE_SECRET, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		texte("Ouvre ta caisse", police("G", 21), x + t + 11, y + 13, CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		texte("devant la ville", police("G", 21), x + t + 11, y + 37, Color(127, 232, 220), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

function C.DessinerBorne(ent)
	if not ACTIF:GetBool() or EyePos():DistToSqr(ent:GetPos()) > 2500 * 2500 then return end
	render.SetColorMaterial()
	boite(ent, Vector(-17, -23, 0), Vector(17, 23, 3), SOCLE)
	boite(ent, Vector(-8, -13, 3), Vector(6, 13, 40), PIED)

	boite(ent, Vector(6, -2, 6), Vector(6.4, 2, 34), Color(34, 201, 190))
	coque(ent)

	local n = ent:LocalToWorldAngles(N_ECRAN:Angle()):Forward()
	if (EyePos() - ent:GetPos()):Dot(n) < 0 or EyePos():DistToSqr(ent:GetPos()) > 1200 * 1200 then return end
	local ang = n:Angle()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	local centre = ent:LocalToWorld((BAS + HAUT) / 2 + Vector(0, 0, sol())) + n * 0.25
	local k = 0.1
	cam.Start3D2D(centre - ang:Forward() * (ECRAN_L / 2) - ang:Right() * (ECRAN_H / 2), ang, k)
		faceBorne(ECRAN_L / k, ECRAN_H / k)
	cam.End3D2D()
end



hook.Add("InitPostEntity", "kaven_caisses_facade", function() timer.Simple(2, geometrie) end)
if IsValid(LocalPlayer()) then geometrie() end

cvars.AddChangeCallback("kaven_caisses_facade", function(_, _, v)
	if v == "0" then detruire() elseif nav.pret then animer(2) end
end, "kaven_caisses_facade")

concommand.Add("kaven_caisses_facade_etat", function()
	MsgN(string.format("[KAVEN] facade : %s, page %s, copiee il y a %s, ouverture %s, %d gros tirage(s), volume %.2f",
		geo and "posee" or "PAS POSEE (carte ?)", nav.etat, nav.copie and string.format("%.1f s", RealTime() - nav.copie) or "-",
		etat.ouverture and (etat.ouverture.qui .. " / " .. tostring(etat.ouverture.caisse)) or "aucune", #etat.fil, nav.volume or 0))
end)

