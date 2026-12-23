-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/54-ecrans.lua








































local EC = KAVEN.Ecrans
local N = KAVEN.Net

local VERSION = '20261124-1'
EC.Version = VERSION

local ACTIF = CreateClientConVar("kaven_ecrans", "1", true, false, "Les ecrans de la ville (classements, lois). 0 pour les couper.")

local PARTOUT = CreateClientConVar("kaven_ecrans_partout", "0", false, false, "Essai : dessine les ecrans meme loin.")

EC.Donnees = EC.Donnees or { tab = {}, moi = {}, decalage = 0 }



if EC.Nav and IsValid(EC.Nav.html) then EC.Nav.html:Remove() end
EC.Contenus = {}





local ECRANS = {}








local function murPresent(e, n, x, y, masque)
	for _, k in ipairs({ { 0, 0 }, { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
		local p = e.centre + x * (k[1] * (e.l / 2 - 6)) + y * (k[2] * (e.h / 2 - 6))
		local t = util.TraceLine({ start = p + n * 8, endpos = p - n * 8, mask = masque or MASK_SOLID_BRUSHONLY })
		if not (t.HitWorld and t.HitNormal:Dot(n) > 0.9) then return false end
	end
	return true
end



EC.PlacesJeu = EC.PlacesJeu or {}
local function placee(e)
	local p = EC.Reglables and EC.Reglables[e.type] and EC.PlacesJeu[e.id]
	if not p then return e, false end
	local c = {}
	for k, v in pairs(e) do c[k] = v end
	c.centre = Vector(p.x, p.y, p.z)
	c.normale = Vector(p.nx, p.ny, p.nz)
	c.l = p.l
	c.h = math.floor(p.l * 0.6 + 0.5)
	return c, true
end




local CRITERES_ENT = { "ca", "niv" }

local function geometrie()
	ECRANS = {}
	if not KAVEN.Cartes.EstRockford() then return end
	for _, e0 in ipairs(EC.Liste) do
		local e, choisie = placee(e0)
		local n = e.normale:GetNormalized()
		local ang = n:Angle()
		ang:RotateAroundAxis(ang:Up(), 90)
		ang:RotateAroundAxis(ang:Forward(), 90)

		local x, y = ang:Forward(), ang:Right()
		local present
		if e.type == "affiche" then present = murPresent(e, n, x, y)
		elseif e.type == "entreprise" then present = choisie or murPresent(e, n, x, y, MASK_SOLID)
		else present = true end
		if present then


		local origine = e.centre - x * (e.l / 2) - y * (e.h / 2) + n * (e.decalage or 1)
		local c = e.contenu or e.id
		local alterne
		if e.type == "entreprise" then
			alterne = {}
			for k, cr in ipairs(CRITERES_ENT) do
				local cid = e.id .. "_" .. cr
				alterne[k] = cid
				local ancien = EC.Contenus[cid]

				if ancien and ancien.l ~= e.l then EC.Contenus[cid], ancien = nil, nil end
				if not ancien then
					EC.Contenus[cid] = { id = cid, type = "entreprise", domaine = e.domaine, critere = cr, l = e.l, h = e.h,
						densite = math.min(5.6, 900 / e.l), css = 1000 / e.l, sale = true, classement = true, ent = true }
				end
			end
			c = alterne[1]
		end
		ECRANS[#ECRANS + 1] = {
			id = e.id, type = e.type, contenu = c, alterne = alterne, l = e.l, h = e.h, origine = origine, ang = ang,
			cx = e.centre.x, cy = e.centre.y, cz = e.centre.z, nx = n.x, ny = n.y, nz = n.z,
			ox = origine.x, oy = origine.y, oz = origine.z, ax = x.x, ay = x.y, az = x.z, bx = y.x, by = y.y, bz = y.z,
			rayon = math.sqrt(e.l * e.l + e.h * e.h) / 2,

			zoom = e.type ~= "panneau",
			cacheSi = e.cache_si,

			portee2 = e.portee and e.portee * e.portee,
		}
		if not alterne and not EC.Contenus[c] then

			EC.Contenus[c] = { id = c, type = e.type, l = e.l, h = e.h, densite = e.densite, css = e.css or EC.CssParUnite,
				sale = true, classement = e.type ~= "lois" and e.type ~= "panneau" and e.type ~= "affiche" }
		end
	end end
end
EC.Ecrans = function() return ECRANS end



local DRAPEAUX = bit.bor(4, 8, 256, 512)
local LITTERAL = RT_SIZE_LITERAL or 8
local NIVEAUX = 2
local TUILE = 512
local ATELIER_L, ATELIER_H = 2048, 1536

local function cible(nom, w, h)
	local rt = GetRenderTargetEx(nom, w, h, LITTERAL, MATERIAL_RT_DEPTH_NONE, DRAPEAUX, 0, IMAGE_FORMAT_BGRA8888)


	local mat = CreateMaterial(nom .. "_m", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(), ["$translucent"] = "1",
		["$vertexalpha"] = "1", ["$vertexcolor"] = "1", ["$nolod"] = "1",
	})


	return { rt = rt, mat = mat, w = w, h = h, u = w / rt:Width(), v = h / rt:Height(), tw = rt:Width(), th = rt:Height() }
end


local function textures(c)
	if c.niveaux then return c.niveaux end

	c.densite = math.min(c.densite, ATELIER_L / c.l, ATELIER_H / c.h)
	local W = math.max(8, math.floor(c.l * c.densite))
	local H = math.max(8, math.floor(c.h * c.densite))
	c.W, c.H = W, H
	c.niveaux = {}
	for n = 0, NIVEAUX do
		local w, h = math.max(4, math.floor(W / 2 ^ n + 0.5)), math.max(4, math.floor(H / 2 ^ n + 0.5))
		c.niveaux[n] = cible(string.format("kvn_ecran_%s_%d_%dx%d", c.id, n, w, h), w, h)
	end
	return c.niveaux
end

local atelier
local function lAtelier()
	atelier = atelier or cible("kvn_ecrans_atelier", ATELIER_L, ATELIER_H)
	return atelier
end




local GRAND_L, GRAND_H = 1280, 800
local grand = { pret = false, sale = false }
EC.Grand = grand

local function texGrand()
	local k = math.Clamp(math.floor(ScrH() * 0.84 / GRAND_H * 100) / 100, 1, math.min(ATELIER_L / GRAND_L, ATELIER_H / GRAND_H))
	if not grand.n or grand.k ~= k then
		local w, h = math.floor(GRAND_L * k), math.floor(GRAND_H * k)
		grand.n, grand.k = cible(string.format("kvn_ecrans_grand_%dx%d", w, h), w, h), k
		grand.pret, grand.contenu = false, nil
	end
	return grand.n
end



local function uvRecales(u0, v0, u1, v1, tw, th)
	local du, dv = 0.5 / tw, 0.5 / th
	return (u0 - du) / (1 - 2 * du), (v0 - dv) / (1 - 2 * dv), (u1 - du) / (1 - 2 * du), (v1 - dv) / (1 - 2 * dv)
end




local function reduire(src, dest)
	render.PushRenderTarget(dest.rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0)
	cam.Start2D()
		surface.SetMaterial(src.mat)
		surface.SetDrawColor(255, 255, 255, 255)
		render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
		local a, b, c, d = uvRecales(0, 0, src.w / src.tw, src.h / src.th, src.tw, src.th)
		surface.DrawTexturedRectUV(0, 0, dest.w, dest.h, a, b, c, d)
		render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()
end




local function copier(dest, mat, x, y, w, h, tw, th, vider)
	render.PushRenderTarget(dest.rt)
	render.OverrideAlphaWriteEnable(true, true)
	if vider then render.Clear(0, 0, 0, 0) end
	cam.Start2D()
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
		local a, b, c, d = uvRecales(0, 0, w / tw, h / th, tw, th)
		surface.DrawTexturedRectUV(x, y, w, h, a, b, c, d)
		render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()
end





local nav = { etat = "absent" }
EC.Nav = nav

local function js(code) if IsValid(nav.html) then nav.html:QueueJavascript(code) end end

local function pageComplete()
	local t = KAVEN.EcransWeb
	if not t or not KAVEN.EcransWebTotal then return false end
	for i = 1, KAVEN.EcransWebTotal do if not t[i] then return false end end
	return true
end

local function detruireNavigateur()
	if IsValid(nav.html) then nav.html:Remove() end
	nav.html, nav.etat, nav.travail = nil, "absent", nil
end

local function creerNavigateur()
	if nav.etat ~= "absent" or (nav.echecs or 0) >= 3 or not pageComplete() then return end
	local html = vgui.Create("DHTML")
	nav.html, nav.etat, nav.depuis, nav.dernierTravail = html, "chargement", RealTime(), RealTime()
	html:SetPos(0, 0)

	html:SetSize(TUILE, TUILE)
	html:SetMouseInputEnabled(false)
	html:SetKeyboardInputEnabled(false)
	html:SetAllowLua(false)
	html:SetPaintedManually(true)
	function html:OnDocumentReady()
		self:AddFunction("kavenecrans", "charge", function()
			if nav.html == self then
				nav.etat = "pret"

				if EC.AppliquerDirect then pcall(EC.AppliquerDirect) end



				local cv = GetConVar("kaven_caisses_images")
				local u = cv and cv:GetString() or ""
				if string.match(u, "^https?://[%w%.%-:/]+$") then self:QueueJavascript("if (window.Ecrans && Ecrans.caisses) Ecrans.caisses('" .. u .. "');") end
			end
		end)
		self:AddFunction("kavenecrans", "pret", function(id, jeton, reperes)
			local t = nav.travail
			if t and nav.html == self and t.id == id and tonumber(jeton) == t.jeton then
				t.signal = RealTime()
				local r = isstring(reperes) and util.JSONToTable(reperes) or nil
				if istable(r) and #r > 0 then t.reperes = r end
			end
		end)
		self:AddFunction("kavenecrans", "decale", function(jeton)
			local t = nav.travail
			if t and nav.html == self and tonumber(jeton) == t.jeton then t.signal = RealTime() end
		end)
		self:QueueJavascript("if (window.Ecrans) kavenecrans.charge('ok');")
	end
	function html:ConsoleMessage(message)
		local m = tostring(message)
		if m:find("Error", 1, true) or m:find("Uncaught", 1, true) then ErrorNoHalt("[KAVEN] ecrans (page) : " .. m .. "\n") end
	end
	html:SetHTML(table.concat(KAVEN.EcransWeb, "", 1, KAVEN.EcransWebTotal))
end



local function nombre(n)
	local s = tostring(math.floor(math.abs(tonumber(n) or 0)))
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1\194\160%2") until k == 0
	return s
end



local function maintenant() return os.time() + (EC.Donnees.decalage or 0) end

local function rebours(fin)
	local reste = math.max(0, (tonumber(fin) or 0) - maintenant())
	local j, h, m = math.floor(reste / 86400), math.floor(reste % 86400 / 3600), math.floor(reste % 3600 / 60)
	if j > 0 then return string.format("FIN DANS %d J %d H", j, h) end
	if h > 0 then return string.format("FIN DANS %d H %02d", h, m) end
	return string.format("FIN DANS %d MIN", math.max(1, m))
end




local function arrondi(v)
	v = tonumber(v) or 0
	local a = math.abs(v)
	if a < 1e6 then return math.floor(v) end
	local pas = a >= 1e8 and 1e6 or a >= 1e7 and 1e5 or 1e4
	return (v < 0 and -1 or 1) * math.floor(a / pas + 0.5) * pas
end

local INVITES = {
	fortune = "Gagne de l'argent pour entrer au classement !",
	niveau = "Joue pour gagner de l'XP et monter !",
	vip = "Ta carte sur kavenrp.fr/boutique",
	gains = "Gagne de l'argent cette semaine pour entrer !",
	temps = "Joue cette semaine pour entrer au classement !",
}




local function donneesClassement(c, mode)
	local tab = EC.Donnees.tab[c.type] or {}
	local moiSid = IsValid(LocalPlayer()) and LocalPlayer():SteamID64() or ""
	local mur = mode == "mur"


	if c.type == "skins" then
		local liste = {}
		for i, j in ipairs(tab.liste or {}) do
			if i > (mur and 5 or 8) then break end
			liste[i] = { n = j.n, r = j.r, k = j.k, c = j.c, q = j.q, moi = j.s == moiSid or nil }
		end
		if mur then return { liste = liste } end
		local d = { liste = liste, total = tab.total }
		local m = EC.Donnees.moi.skins
		if m and m.r then d.moi = { r = m.r, c = m.c, tt = m.tt, sv = m.sv, mq = m.mq } end
		return d
	end
	local liste = {}
	for i, j in ipairs(tab.liste or {}) do
		if i > (mur and 5 or 10) then break end
		local e = { n = j.n, r = j.r, p = j.p, moi = j.s == moiSid or nil }
		if mur then
			e.v = (c.type == "fortune" or c.type == "gains") and arrondi(j.v) or j.v
		else
			e.v, e.x, e.m, e.t = j.v, j.x, j.m, j.t
		end
		liste[i] = e
	end
	if mur then return { liste = liste } end
	local d = { liste = liste, total = tab.total, invite = INVITES[c.type] }
	local m = EC.Donnees.moi[c.type]
	if m and m.r then d.moi = { r = m.r, v = m.v, e = m.e, p = m.p } end
	if c.type == "gains" or c.type == "temps" then
		d.etiquette = EC.Donnees.sem and rebours(EC.Donnees.sem.fin) or nil
	elseif c.type == "vip" then
		local n = tonumber(tab.total) or 0
		d.etiquette = n > 0 and (nombre(n) .. (n > 1 and " JOUEURS VIP" or " JOUEUR VIP")) or "LA BOUTIQUE"
	end
	return d
end




local neuve = { index = nil, jusqua = 0 }

local function duree(s)
	s = math.max(0, math.floor(s))
	local h, m = math.floor(s / 3600), math.floor(s % 3600 / 60)
	if h > 0 then return string.format("%d h %02d", h, m) end
	return string.format("%d min", math.max(1, m))
end

local function donneesLois(mode)
	local lois = {}
	local brutes = DarkRP and DarkRP.getLaws and DarkRP.getLaws() or {}
	for i, l in ipairs(brutes) do
		lois[i] = string.Trim((string.gsub(tostring(l), "%s*\n%s*", " ")))
	end
	local d = { lois = lois, regime = 0 }
	local E = KvnMairie and KvnMairie.Etat
	local sid, nom, depuis
	if E and isstring(E.maire) and E.maire ~= "" then
		sid, nom = E.maire, E.maireNom
		d.regime = tonumber(E.regime) or 1
		if tonumber(E.mandatDepuis) and E.mandatDepuis > 0 then
			depuis = "En poste depuis " .. duree((KvnMairie.Maintenant and KvnMairie.Maintenant() or os.time()) - E.mandatDepuis)
		end
	elseif not E and TEAM_MAYOR then

		for _, p in ipairs(player.GetAll()) do
			if p:Team() == TEAM_MAYOR then sid, nom, d.regime = p:SteamID64(), p:Nick(), 1 break end
		end
	end
	if sid then
		for _, p in ipairs(player.GetAll()) do
			if p:SteamID64() == sid then nom = p:Nick() break end
		end
		local m = EC.Donnees.maire
		d.maire = { n = nom or "Le maire", a = m and m.s == sid and m.a or nil }

		if mode ~= "mur" then d.maire.depuis = depuis or "\195\137lu par la ville" end
	end
	if neuve.index and RealTime() < neuve.jusqua then d.neuve = neuve.index end
	return d
end






local function donneesStatue()
	local s = EC.Donnees.statue
	if not istable(s) then return { etat = "fermee", l = {} } end
	local d = { quand = s.quand, voiture = s.voiture, canon = s.canon, l = {} }
	if s.att then
		d.etat = "attente"
		d.l[1] = { n = s.att.n, v = s.att.v, a = s.att.a }
		return d
	end
	if not s.o then d.etat = "fermee" return d end
	d.etat, d.pas = "ouverte", s.pas
	for i, j in ipairs(s.l or {}) do d.l[i] = { n = j.n, v = j.v, a = j.a } end
	local reste = (tonumber(s.fin) or 0) - maintenant()
	if reste <= (tonumber(s.rdv) or 300) then d.rdv = true
	else d.reste = string.gsub(rebours(s.fin), "^FIN DANS ", "") end
	return d
end







local function possedes(A)
	local SS, V, ply, a = KAVEN.SkinsService, KAVEN.VIP, LocalPlayer(), {}
	if not IsValid(ply) then return a end
	local ok, cadeaux = pcall(function() return V and isfunction(V.Cadeaux) and V.Cadeaux(ply) end)
	cadeaux = ok and istable(cadeaux) and cadeaux or {}
	local donne = SS and istable(SS.Possedes) and SS.Possedes[ply:SteamID64() or ""] or nil
	for _, s in ipairs(A.skins) do
		local att = "kvn_" .. s.id
		if cadeaux[s.id] == true or (istable(donne) and (donne.tous == true or donne[A.unite] == true or donne[att] == true)) then
			a[#a + 1] = s.id
		end
	end
	return a
end

local function donneesAffiche(c)
	local A = EC.Affiches and EC.Affiches[c.id]
	if not A then return {} end
	local skins = {}
	for i, s in ipairs(A.skins) do skins[i] = { id = s.id, n = s.arme, q = s.qui } end

	local SS = KAVEN.SkinsService
	return { unite = A.unite, skins = skins, a = possedes(A), prix = A.prix, bonus = SS and tonumber(SS.BonusDegats) or 0,
		touche = string.upper(input.LookupBinding("+use") or "E") }
end




local function lignesEnt(l)
	local moiSid = IsValid(LocalPlayer()) and LocalPlayer():SteamID64() or ""
	local out = {}
	for i, j in ipairs(istable(l) and l or {}) do
		if i > 10 then break end
		out[i] = { n = tostring(j.n or ""), p = j.p, v = tonumber(j.v), l = tonumber(j.l), x = tonumber(j.x), moi = j.s == moiSid or nil }
	end
	return out
end

local function donneesEntreprise(c, mode)
	local ent = EC.Donnees.ent
	local dd = istable(ent) and istable(ent.d) and ent.d[c.domaine] or {}
	if mode == "mur" then return { dom = c.domaine, cr = c.critere, liste = lignesEnt(c.critere == "ca" and dd.ca or dd.niv) } end
	return { dom = c.domaine, ca = lignesEnt(dd.ca), niv = lignesEnt(dd.niv) }
end

local function donnees(c, mode)
	if c.type == "entreprise" then return donneesEntreprise(c, mode) end
	if c.type == "affiche" then return donneesAffiche(c) end
	if c.type == "statue" then return donneesStatue() end
	if c.type == "lois" then return donneesLois(mode) end
	if c.type == "panneau" then return EC.Panneaux[c.id] or {} end
	return donneesClassement(c, mode)
end

local function donneesJSON(c, mode)
	local ok, d = pcall(donnees, c, mode)
	return util.TableToJSON(ok and d or {}) or "{}"
end








local PORTEE_DESSIN = 2600
local PORTEE_VUE = 3400


local vise, zoom = nil, nil

local function tousSales()
	for _, c in pairs(EC.Contenus) do c.sale = true end
	grand.sale = true
end
EC.ToutRedessiner = tousSales



local function donneesPretes(c)
	if c.ent then return EC.Donnees.entRecu == true end
	return not c.classement or EC.Donnees.recu
end
EC.DonneesPretes = donneesPretes

local UN = {}
local function plusProche(oeil)
	local meilleur, dmin
	for _, e in ipairs(ECRANS) do

		local liste = e.alterne
		if not liste then UN[1] = e.contenu liste = UN end
		local choisi
		for k = 1, #liste do
			local c = EC.Contenus[liste[k]]
			if c and c.sale and donneesPretes(c) then choisi = c break end
		end
		if choisi then
			local dx, dy, dz = e.cx - oeil.x, e.cy - oeil.y, e.cz - oeil.z
			local d = dx * dx + dy * dy + dz * dz
			local lim = PORTEE_DESSIN * PORTEE_DESSIN
			if e.portee2 and e.portee2 < lim then lim = e.portee2 end
			if (d < lim or PARTOUT:GetBool()) and (not dmin or d < dmin) then meilleur, dmin = choisi, d end
		end
	end
	return meilleur
end



local function grandVoulu()
	local id = (zoom and zoom.ecran.contenu) or (vise and vise.contenu)
	local c = id and EC.Contenus[id]
	if not c or c.type == "statue" or c.type == "affiche" or not donneesPretes(c) then return nil end


	if c.type == "skins" and KAVEN.CaissesWeb and KAVEN.Caisses and isfunction(KAVEN.Caisses.Ouvrir) then return nil end
	if grand.contenu ~= id or grand.sale or not grand.pret then return c end
end

local jeton = 0







local function attendre(t, temps)
	jeton = jeton + 1
	t.jeton, t.temps, t.signal, t.apres, t.depuis = jeton, temps, nil, 0, RealTime()
end

local function page(t)
	local p = t.passes[t.i]
	attendre(t, "page")
	local e = table.Copy(p.e)
	e.id, e.jeton = t.id, t.jeton
	js(string.format("Ecrans.afficher(%s,%s);", util.TableToJSON(e), t.donnees))
end

local function tuile(t)
	local u = t.tuiles[t.k]
	attendre(t, "tuile")
	js(string.format("Ecrans.decaler(%d,%d,%d);", u.x, u.y, t.jeton))
end

local function tuiles(n)
	local liste = {}
	for y = 0, n.h - 1, TUILE do
		for x = 0, n.w - 1, TUILE do
			liste[#liste + 1] = { x = x, y = y, w = math.min(TUILE, n.w - x), h = math.min(TUILE, n.h - y) }
		end
	end
	return liste
end

local function lancer(c)
	local n = textures(c)[0]
	c.sale = false
	local L, H = math.floor(c.l * c.css + 0.5), math.floor(c.h * c.css + 0.5)
	local t = { id = c.id, c = c, lance = RealTime(), donnees = donneesJSON(c, "mur"), i = 1,
		passes = { { n = n, e = { type = c.type, mode = "mur", l = L, h = H, zoom = n.w / (c.l * c.css) } } } }
	nav.travail = t
	page(t)
end

local function lancerGrand(c)
	local n = texGrand()
	grand.sale = false
	local t = { id = c.id .. ".grand", c = c, grand = true, lance = RealTime(), donnees = donneesJSON(c, "grand"), i = 1,
		passes = { { n = n, e = { type = c.type, mode = "grand", l = GRAND_L, h = GRAND_H, zoom = n.w / GRAND_L } } } }
	nav.travail = t
	page(t)
end



local function copierTuile(t)
	local mat = nav.html:GetHTMLMaterial()
	if not mat then return false end
	local tex = mat:GetTexture("$basetexture")
	local tw, th = tex and tex:Width() or 0, tex and tex:Height() or 0
	if tw < TUILE or th < TUILE then return false end
	local u = t.tuiles[t.k]
	copier(lAtelier(), mat, u.x, u.y, u.w, u.h, tw, th, t.k == 1)
	return true
end



local function publier(t)
	local p, a = t.passes[t.i], lAtelier()
	copier(p.n, a.mat, 0, 0, p.n.w, p.n.h, a.tw, a.th, true)
	p.n.pret = true
	if t.grand then
		grand.contenu, grand.pret = t.c.id, true
	else
		local niv = t.c.niveaux
		for k = 1, NIVEAUX do
			reduire(niv[k - 1], niv[k])
			niv[k].pret = true
		end
		t.c.pret = true
		t.c.reperes = t.reperes
	end
end



local rtChauffe
hook.Add("PostRenderVGUI", "kaven_ecrans", function()
	if not ACTIF:GetBool() or #ECRANS == 0 then return end

	if EC.AppliquerAttente then EC.AppliquerAttente() end
	if nav.etat == "absent" then
		if grandVoulu() or plusProche(EyePos()) then creerNavigateur() end
		return
	end
	local html = nav.html
	if not IsValid(html) then return detruireNavigateur() end

	if nav.etat == "chargement" then
		if RealTime() - nav.depuis > 40 and system.HasFocus() then
			nav.echecs = (nav.echecs or 0) + 1



			MsgN("[KAVEN] ecrans : le navigateur ne repond pas (" .. nav.echecs .. "/3).")
			detruireNavigateur()
		end
		return
	end

	local t = nav.travail
	if not t then
		local g = grandVoulu()
		if g then
			lancerGrand(g)
		else
			local c = plusProche(EyePos())
			if not c then


				if RealTime() - (nav.dernierTravail or 0) > 180 then detruireNavigateur() end
				return
			end
			lancer(c)
		end
		t = nav.travail
	end
	nav.dernierTravail = RealTime()



	html:Think()
	html:UpdateHTMLTexture()
	rtChauffe = rtChauffe or GetRenderTargetEx("kvn_ecrans_chauffe", 64, 64, LITTERAL, MATERIAL_RT_DEPTH_NONE, DRAPEAUX, 0, IMAGE_FORMAT_BGRA8888)
	render.PushRenderTarget(rtChauffe)
	cam.Start2D()
		local ok = pcall(html.PaintManual, html)
	cam.End2D()
	render.PopRenderTarget()
	if not ok then return detruireNavigateur() end




	if t.signal then
		t.apres = t.apres + 1
		if t.apres < 2 then return end
	elseif RealTime() - t.depuis < (t.temps == "page" and 6 or 3) then
		return
	end

	if t.temps == "page" then
		t.tuiles, t.k = tuiles(t.passes[t.i].n), 1
		return tuile(t)
	end
	if not copierTuile(t) then

		if RealTime() - t.depuis > 5 then
			nav.travail = nil
			if t.grand then grand.sale = true else t.c.sale = true end
		end
		return
	end
	if t.k < #t.tuiles then
		t.k = t.k + 1
		return tuile(t)
	end
	publier(t)
	if t.i < #t.passes then
		t.i = t.i + 1
		return page(t)
	end
	local c = t.grand and grand or t.c
	c.dessineA = RealTime()
	c.dessins = (c.dessins or 0) + 1
	c.duree = RealTime() - t.lance
	nav.travail = nil
end)



local MAT_LUEUR = Material("sprites/light_glow02_add")
local VISIBLE = math.cos(math.rad(75))



local function poserNiveaux(c, lod, L, H, alpha)
	local niv = c.niveaux
	local n0 = math.floor(lod)
	local f = lod - n0

	if not niv[n0].pret then
		local m = n0
		while m < NIVEAUX and not niv[m].pret do m = m + 1 end
		if not niv[m].pret then m = n0 while m > 0 and not niv[m].pret do m = m - 1 end end
		n0, f = m, 0
	end
	if f > 0 and not (niv[n0 + 1] and niv[n0 + 1].pret) then f = 0 end
	local a = niv[n0]
	surface.SetMaterial(a.mat)
	surface.SetDrawColor(255, 255, 255, alpha)
	surface.DrawTexturedRectUV(0, 0, L, H, 0, 0, a.u, a.v)
	if f > 0.02 and niv[n0 + 1] then
		local b = niv[n0 + 1]
		surface.SetMaterial(b.mat)
		surface.SetDrawColor(255, 255, 255, math.floor(f * alpha))
		surface.DrawTexturedRectUV(0, 0, L, H, 0, 0, b.u, b.v)
	end
end



local function pagesDuMoment(e, t)
	local A, B = EC.Contenus[e.alterne[1]], EC.Contenus[e.alterne[2]]
	local okA, okB = A and A.pret and A.niveaux, B and B.pret and B.niveaux
	if not (okA and okB) then return okA and A or okB and B or nil, nil, 255 end
	local P = EC.EntrepriseRotation or 15
	local cycle = t / P
	local k = math.floor(cycle) % 2
	local cur, prec = k == 0 and A or B, k == 0 and B or A
	local dans = (cycle - math.floor(cycle)) * P
	local F = EC.EntrepriseFondu or 0.6
	if dans < F then return cur, prec, math.floor(255 * dans / F) end
	return cur, nil, 255
end
EC.PagesDuMoment = pagesDuMoment

hook.Add("PostDrawTranslucentRenderables", "kaven_ecrans", function(profondeur, ciel)
	if profondeur or ciel or not ACTIF:GetBool() then return end
	local n = #ECRANS
	if n == 0 then return end
	local oeil = EyePos()
	local vue = EyeVector()
	local ox, oy, oz = oeil.x, oeil.y, oeil.z
	local vx, vy, vz = vue.x, vue.y, vue.z
	local fov = LocalPlayer():GetFOV() or 75
	local tanDemi = math.tan(math.rad(fov / 2)) * 0.75
	local pxParUniteA1 = ScrH() / (2 * tanDemi)
	local t = RealTime()

	for i = 1, n do
		local e = ECRANS[i]
		local c, cPrec, alpha = EC.Contenus[e.contenu], nil, 255
		if e.alterne then c, cPrec, alpha = pagesDuMoment(e, t) end
		if e.cacheSi and GetGlobalBool(e.cacheSi, false) then c = nil end
		if c and c.pret and c.niveaux and c.niveaux[0] then
			local dx, dy, dz = ox - e.cx, oy - e.cy, oz - e.cz

			local face = dx * e.nx + dy * e.ny + dz * e.nz
			local d2 = dx * dx + dy * dy + dz * dz
			if face > 1 and (d2 < (e.portee2 or PORTEE_VUE * PORTEE_VUE) or PARTOUT:GetBool()) then
				local d = math.sqrt(d2)

				local devant = -(dx * vx + dy * vy + dz * vz)
				if devant + e.rayon > 0 and (devant + e.rayon) >= VISIBLE * math.max(d - e.rayon, 1) then


					local cos = math.max(face / d, 0.2)
					local texelsParPixel = c.densite * d / pxParUniteA1 / math.sqrt(cos)
					local lod = math.Clamp(math.log(math.max(texelsParPixel, 1e-3) / 1.3) / 0.693147, 0, NIVEAUX)
					local echelle = 0.1
					cam.Start3D2D(e.origine, e.ang, echelle)
						local L, H = e.l / echelle, e.h / echelle

						if cPrec then poserNiveaux(cPrec, lod, L, H, 255) end
						poserNiveaux(c, lod, L, H, alpha)


						if c.reperes and d < 1600 then
							local k = 0.5 + 0.5 * math.sin(t * 3.2)
							local css = c.css
							surface.SetMaterial(MAT_LUEUR)
							surface.SetDrawColor(34, 201, 190, math.floor(60 + 150 * k))
							for _, r in ipairs(c.reperes) do
								local s = ((r[3] or 10) / css) / echelle * (3 + 1.6 * k)
								surface.DrawTexturedRect((r[1] / css) / echelle - s / 2, (r[2] / css) / echelle - s / 2, s, s)
							end
						end
					cam.End3D2D()
				end
			end
		end
	end
end)








local ZOOM_PORTEE = 1600


local INVITE_ZOOM = { lois = "Lire les lois", vip = "Voir les configs VIP", skins = "Voir tous les skins", statue = "Enchérir",
	affiche = "Voir la collection", entreprise = "Voir les deux classements" }


local function pageSkins()
	local C = KAVEN.Caisses
	return C and isfunction(C.Ouvrir) and KAVEN.CaissesWeb ~= nil
end

local function touche(bind, defaut)
	local k = input.LookupBinding(bind)
	return k and string.upper(k) or defaut
end

local function fermerZoom()
	zoom = nil
end

local function ouvrirZoom(e)
	local ply = LocalPlayer()
	zoom = { ecran = e, ouvert = RealTime(), pos = IsValid(ply) and ply:GetPos() or vector_origin }
	vise = nil
	surface.PlaySound("ui/buttonclick.wav")
end
EC.OuvrirZoom = function(id)
	for _, e in ipairs(ECRANS) do if e.id == id then return ouvrirZoom(e) end end
end
EC.FermerZoom = fermerZoom

EC.Viser = function(id)
	EC.ViseEssai, vise = nil, nil
	for _, e in ipairs(ECRANS) do
		if e.id == id then
			vise, EC.ViseEssai = e, true
			return true
		end
	end
end




local function viser()
	if EC.ViseEssai then return end
	vise = nil
	if zoom or not ACTIF:GetBool() or #ECRANS == 0 then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end
	local oeil, dir = EyePos(), EyeVector()
	local meilleur, tmin
	for _, e in ipairs(ECRANS) do
		local c = e.zoom and not (e.cacheSi and GetGlobalBool(e.cacheSi, false)) and EC.Contenus[e.contenu]
		if c and c.pret then
			local denom = dir.x * e.nx + dir.y * e.ny + dir.z * e.nz
			if denom < -0.05 then
				local t = ((e.cx - oeil.x) * e.nx + (e.cy - oeil.y) * e.ny + (e.cz - oeil.z) * e.nz) / denom
				if t > 0 and t < ZOOM_PORTEE and (not tmin or t < tmin) then
					local dx = oeil.x + dir.x * t - e.ox
					local dy = oeil.y + dir.y * t - e.oy
					local dz = oeil.z + dir.z * t - e.oz
					local u = dx * e.ax + dy * e.ay + dz * e.az
					local v = dx * e.bx + dy * e.by + dz * e.bz
					if u >= 0 and u <= e.l and v >= 0 and v <= e.h then meilleur, tmin = e, t end
				end
			end
		end
	end
	if not meilleur then return end
	local tr = util.TraceLine({ start = oeil, endpos = oeil + dir * (tmin - 3), mask = MASK_SOLID, filter = ply })
	if tr.Hit then return end
	vise = meilleur
end
timer.Create("kaven_ecrans_viser", 0.1, 0, viser)



local function boite(x, y, l, h, r, couleur)
	local D = KAVEN.Dessin
	if D and D.Boite and D.Boite(x, y, l, h, r, couleur) then return end
	draw.RoundedBox(r, x, y, l, h, couleur)
end

local function E(v)
	local I = KAVEN.Interface
	return I and I.E and I.E(v) or v
end


local ENCRE_VERRE = Color(15, 42, 51, 214)
local LAGON, LAGON_FOND, CRAIE = Color(127, 232, 220), Color(127, 232, 220, 46), Color(244, 247, 243)
local function bulle(cx, y, cle, texte, alpha)
	local pTouche, pTexte = "Kaven.Gras", "Kaven.Fort"
	surface.SetFont(pTexte)
	local lt = surface.GetTextSize(texte)
	surface.SetFont(pTouche)
	local lk = math.max(surface.GetTextSize(cle), E(12))
	local h, pad, kc = E(38), E(8), E(26)
	local wk = lk + E(14)
	local l = pad + wk + E(10) + lt + E(16)
	local x = math.floor(cx - l / 2)
	boite(x, y, l, h, h / 2, Color(ENCRE_VERRE.r, ENCRE_VERRE.g, ENCRE_VERRE.b, ENCRE_VERRE.a * alpha))
	boite(x + pad, y + (h - kc) / 2, wk, kc, E(7), Color(LAGON_FOND.r, LAGON_FOND.g, LAGON_FOND.b, LAGON_FOND.a * alpha))
	draw.SimpleText(cle, pTouche, x + pad + wk / 2, y + h / 2, Color(LAGON.r, LAGON.g, LAGON.b, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(texte, pTexte, x + pad + wk + E(10), y + h / 2, Color(CRAIE.r, CRAIE.g, CRAIE.b, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	return l
end

local function dessinerZoom()
	local e = zoom.ecran
	local W, H = ScrW(), ScrH()

	local k = math.Clamp((RealTime() - zoom.ouvert) / 0.18, 0, 1)
	k = 1 - (1 - k) ^ 3
	surface.SetDrawColor(10, 31, 38, math.floor(215 * k))
	surface.DrawRect(0, 0, W, H)
	local n = grand.n
	if n and grand.pret and grand.contenu == e.contenu then

		zoom.vu = zoom.vu or RealTime()
		local a = math.min(k, math.Clamp((RealTime() - zoom.vu) / 0.15, 0, 1))


		local ratio = GRAND_L / GRAND_H
		local h = H * 0.84
		local l = h * ratio
		if l > W * 0.92 then l = W * 0.92 h = l / ratio end
		local s = math.min(1, (n.w * 1.25) / l)
		local grandir = 0.96 + 0.04 * a
		l, h = l * s * grandir, h * s * grandir
		local x, y = math.floor((W - l) / 2), math.floor((H - h) / 2 - H * 0.025)
		surface.SetMaterial(n.mat)
		surface.SetDrawColor(255, 255, 255, math.floor(255 * a))
		surface.DrawTexturedRectUV(x, y, l, h, 0, 0, n.u, n.v)
	else
		local points = string.rep(".", 1 + math.floor(RealTime() * 3) % 3)
		draw.SimpleText("Chargement" .. points, "Kaven.Titre", W / 2, H / 2, Color(244, 247, 243, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	bulle(W / 2, H - E(64), touche("+use", "E"), "Fermer", k)
end



local BAS_ECRAN = Vector()
function EC.YInvite(e)
	BAS_ECRAN:SetUnpacked(e.cx + e.nx * 2, e.cy + e.ny * 2, e.cz - (e.h or 0) / 2)
	local p = BAS_ECRAN:ToScreen()
	local mini, maxi = ScrH() / 2 + E(40), ScrH() - E(150)
	if not (p and p.visible and p.y) then return maxi end
	return math.Clamp(p.y + E(16), mini, maxi)
end

hook.Add("HUDPaint", "kaven_ecrans_zoom", function()
	if zoom then
		local ply = LocalPlayer()

		if not IsValid(ply) or not ply:Alive() or ply:GetPos():DistToSqr(zoom.pos) > 300 * 300
			or vgui.CursorVisible() or RealTime() - zoom.ouvert > 90 then
			fermerZoom()
			return
		end
		dessinerZoom()
		return
	end
	if vise and ACTIF:GetBool() then
		bulle(ScrW() / 2, EC.YInvite(vise), touche("+use", "E"), INVITE_ZOOM[vise.type] or "Voir le top 10 et ta place", 1)
	end
end)




hook.Add("PlayerBindPress", "kaven_ecrans_zoom", function(_, bind, presse)
	if not presse then return end
	if zoom then
		if string.find(bind, "+use", 1, true) or string.find(bind, "+attack", 1, true) then
			fermerZoom()
			return true
		end
		return
	end
	if vise and string.find(bind, "+use", 1, true) then

		if vise.type == "statue" then
			local ST = KAVEN.Statue
			if ST and ST.Ouvrir then ST.Ouvrir("tableau") surface.PlaySound("ui/buttonclick.wav") end
			return true
		end


		if vise.type == "affiche" then
			local A, B = EC.Affiches and EC.Affiches[vise.contenu], KAVEN.Boutique
			if A and B and isfunction(B.Ouvrir) and RealTime() >= (EC.ProchaineAffiche or 0) then
				EC.ProchaineAffiche = RealTime() + 1
				B.Ouvrir({ A.repli }, "affiche:" .. A.fiche)
				surface.PlaySound("ui/buttonclick.wav")
			end
			return true
		end

		if vise.type == "skins" and pageSkins() then
			if RealTime() >= (EC.ProchainClassement or 0) then
				EC.ProchainClassement = RealTime() + 1
				KAVEN.Caisses.Ouvrir(nil, "classement")
				surface.PlaySound("ui/buttonclick.wav")
			end
			return true
		end
		ouvrirZoom(vise)
		return true
	end
end)
hook.Add("OnPauseMenuShow", "kaven_ecrans_zoom", function()
	if zoom then
		fermerZoom()
		return false
	end
end)
hook.Add("CreateMove", "kaven_ecrans_zoom", function(cmd)
	if zoom then
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
	end
end)





local vus, vusGrand = {}, {}



local function verifier(id)
	local c = EC.Contenus[id]
	if not c then return end
	local mur = donneesJSON(c, "mur")
	if mur ~= vus[id] then
		vus[id] = mur
		c.sale = true
	end
	if c.type == "panneau" then return end
	local g = donneesJSON(c, "grand")
	if g ~= vusGrand[id] then
		vusGrand[id] = g
		local t = nav.travail
		if grand.contenu == id or (t and t.grand and t.c.id == id) then grand.sale = true end
	end
end
EC.Verifier = verifier

local function verifierClassements()
	for _, nom in ipairs(EC.Tableaux) do verifier(nom) end
end









local function lire(z)

	return util.JSONToTable(util.Decompress(z or "", 1048576) or "", false, true)
end

local attente = { tab = nil, tabHeure = nil, moi = nil, ent = nil }

local function appliquerTab()
	local z, heure = attente.tab, attente.tabHeure
	attente.tab, attente.tabHeure = nil, nil
	local t = lire(z)
	if not istable(t) then return end
	EC.Donnees.tab = istable(t.tab) and t.tab or {}
	EC.Donnees.sem = t.sem
	EC.Donnees.maire = t.maire
	EC.Donnees.statue = t.statue
	EC.Donnees.recu = true
	if tonumber(t.t) then EC.Donnees.decalage = t.t - heure end
	verifierClassements()
	verifier("lois")
	verifier("lois_large")
	verifier("statue")
end

timer.Create("kaven_ecrans_statue", 15, 0, function() if EC.Contenus.statue then verifier("statue") end end)

timer.Create("kaven_ecrans_affiches", 10, 0, function()
	for id in pairs(EC.Affiches or {}) do if EC.Contenus[id] then verifier(id) end end
end)

local function appliquerMoi()
	local z = attente.moi
	attente.moi = nil
	local t = lire(z)
	if not istable(t) then return end
	EC.Donnees.moi = t
	verifierClassements()
end




local function verifierEntreprises()
	for id, c in pairs(EC.Contenus) do if c.ent then verifier(id) end end
end

local function appliquerEnt()
	local z = attente.ent
	attente.ent = nil
	local t = lire(z)
	if not (istable(t) and istable(t.d)) then return end
	EC.Donnees.ent = t
	EC.Donnees.entRecu = true
	verifierEntreprises()
end


local function procheEcran()
	if zoom or vise or PARTOUT:GetBool() then return true end
	local o = EyePos()
	local ox, oy, oz = o.x, o.y, o.z
	for i = 1, #ECRANS do
		local e = ECRANS[i]
		local dx, dy, dz = e.cx - ox, e.cy - oy, e.cz - oz
		if dx * dx + dy * dy + dz * dz < PORTEE_VUE * PORTEE_VUE then return true end
	end
	return false
end


local ordreAttente = {}
local function appliquerAttente()
	for i = 1, #ordreAttente do
		local quoi = ordreAttente[i]
		ordreAttente[i] = nil
		if quoi == "tab" and attente.tab then appliquerTab()
		elseif quoi == "moi" and attente.moi then appliquerMoi()
		elseif quoi == "ent" and attente.ent then appliquerEnt() end
	end
end
EC.AppliquerAttente = function() if #ordreAttente > 0 and procheEcran() then appliquerAttente() end end

local function garder(quoi, z)

	for i = #ordreAttente, 1, -1 do
		if ordreAttente[i] == quoi then table.remove(ordreAttente, i) end
	end
	ordreAttente[#ordreAttente + 1] = quoi
	attente[quoi] = z
	if quoi == "tab" then attente.tabHeure = os.time() end
	if procheEcran() then appliquerAttente() end
end

N.RecevoirBrut("kvn.ecrans.tableaux", function()
	local n = net.ReadUInt(16)
	garder("tab", net.ReadData(n))
end)

N.RecevoirBrut("kvn.ecrans.moi", function()
	local n = net.ReadUInt(16)
	garder("moi", net.ReadData(n))
end)

N.RecevoirBrut("kvn.ecrans.entreprises", function()
	local n = net.ReadUInt(16)
	if n < 1 or n > 60000 then return end
	garder("ent", net.ReadData(n))
end)



N.Recevoir("kvn.ecrans.places", function(d)
	local t = util.JSONToTable(d.json or "", false, true)
	local places = {}
	for id, p in pairs(istable(t) and t or {}) do
		if isstring(id) and istable(p) and tonumber(p.x) and tonumber(p.y) and tonumber(p.z) then
			places[id] = { x = tonumber(p.x), y = tonumber(p.y), z = tonumber(p.z), nx = tonumber(p.nx) or 0, ny = tonumber(p.ny) or 0,
				nz = tonumber(p.nz) or 0, l = math.Clamp(tonumber(p.l) or 160, 40, 600) }
		end
	end
	EC.PlacesJeu = places
	geometrie()
	for id, c in pairs(EC.Contenus) do
		if c.ent then vus[id] = nil c.sale = true verifier(id) end
	end
end)



local function verifierLois()
	verifier("lois")
	verifier("lois_large")
end
hook.Add("addLaw", "kaven_ecrans", function(index)
	neuve.index, neuve.jusqua = index, RealTime() + 600
	timer.Simple(0.1, verifierLois)
	timer.Create("kaven_ecrans_loi_neuve", 601, 1, verifierLois)
end)
hook.Add("removeLaw", "kaven_ecrans", function() neuve.index = nil timer.Simple(0.1, verifierLois) end)
hook.Add("resetLaws", "kaven_ecrans", function() neuve.index = nil timer.Simple(0.1, verifierLois) end)

hook.Add("KvnMairie_Etat", "kaven_ecrans", function() verifierLois() end)



timer.Create("kaven_ecrans_minute", 60, 0, function()
	verifier("gains")
	verifier("temps")
	verifierLois()
end)



local avaitFocus = true
timer.Create("kaven_ecrans_focus", 1, 0, function()
	local f = system.HasFocus()
	if f and not avaitFocus then tousSales() end
	avaitFocus = f
end)
timer.Create("kaven_ecrans_rafraichir", 600, 0, tousSales)
hook.Add("OnScreenSizeChanged", "kaven_ecrans", function() tousSales() end)

cvars.AddChangeCallback("kaven_ecrans", function(_, _, v)
	if v == "0" then detruireNavigateur() fermerZoom() else tousSales() end
end, "kaven_ecrans")



local function demarrer()
	geometrie()
	for id in pairs(EC.Contenus) do verifier(id) end


	if util.NetworkStringToID("kvn.ecrans.demande") ~= 0 then N.Envoyer("kvn.ecrans.demande", {}) end
end

hook.Add("InitPostEntity", "kaven_ecrans", function() timer.Simple(3, demarrer) end)
if IsValid(LocalPlayer()) then timer.Simple(1, demarrer) end



concommand.Add("kaven_ecrans_etat", function()
	MsgN(string.format("[KAVEN] ecrans %s : navigateur %s, %d ecran(s) poses, donnees %s, page %s", VERSION, nav.etat,
		#ECRANS, EC.Donnees.recu and "recues" or "EN ATTENTE",
		pageComplete() and ("complete (" .. KAVEN.EcransWebTotal .. " morceaux)") or "INCOMPLETE"))
	for id, c in SortedPairs(EC.Contenus) do
		MsgN(string.format("  %-14s %-8s %s %s %4dx%-4d  %.1f tx/u  dessine %d fois (%.2f s), il y a %s", id, c.type,
			c.pret and "pret " or "vide ", c.sale and "SALE" or "    ", c.W or 0, c.H or 0, c.densite, c.dessins or 0, c.duree or 0,
			c.dessineA and string.format("%.0f s", RealTime() - c.dessineA) or "-"))
	end
	MsgN(string.format("  en grand : %s %s %s, dessinee %d fois (%.2f s)", tostring(grand.contenu), grand.pret and "prete" or "-",
		grand.n and (grand.n.w .. "x" .. grand.n.h) or "", grand.dessins or 0, grand.duree or 0))
end)

EC.Vise = function() return vise and vise.id, zoom and zoom.ecran.id end

concommand.Add("kaven_ecrans_redessiner", function()
	vus, vusGrand = {}, {}
	tousSales()
	MsgN("[KAVEN] ecrans : tout sera redessine.")
end)







EC.Direct = EC.Direct or { css = "", code = "" }

function EC.AppliquerDirect()
	if nav.etat ~= "pret" then return end
	js("if(window.Ecrans&&Ecrans.direct){var o=" .. util.TableToJSON({ c = EC.Direct.css or "", j = EC.Direct.code or "" }) .. ";Ecrans.direct(o.c,o.j);}")
end

local function placer(g)
	if not istable(g) then return end
	for _, e in ipairs(EC.Liste) do
		if e.id == "statue" then
			if tonumber(g.x) and tonumber(g.y) and tonumber(g.z) then e.centre = Vector(tonumber(g.x), tonumber(g.y), tonumber(g.z)) end
			if tonumber(g.l) then e.l = math.Clamp(tonumber(g.l), 20, 1000) end
			if tonumber(g.h) then e.h = math.Clamp(tonumber(g.h), 20, 1000) end
			if tonumber(g.densite) then e.densite = math.Clamp(tonumber(g.densite), 1, 10) end
			if tonumber(g.css) then e.css = math.Clamp(tonumber(g.css), 1, 10) end
			if tonumber(g.decalage) then e.decalage = math.Clamp(tonumber(g.decalage), 0, 20) end
		end
	end

	EC.Contenus.statue = nil
	geometrie()
end

N.Recevoir("kvn.ecrans.direct", function(d)
	local t = util.JSONToTable(d.json or "", false, true)
	if not istable(t) then t = {} end
	EC.Direct.css = isstring(t.css) and t.css or ""
	EC.Direct.code = isstring(t.code) and t.code or ""
	if istable(t.geo) then
		local ok, err = pcall(placer, t.geo)
		if not ok then ErrorNoHalt("[KAVEN] ecrans (direct, place) : " .. tostring(err) .. "\n") end
	end
	pcall(EC.AppliquerDirect)
	vus.statue, vusGrand.statue = nil, nil
	local c = EC.Contenus.statue
	if c then c.sale = true end
end)

