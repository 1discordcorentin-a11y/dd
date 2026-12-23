-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/91d-createurs-dessin.lua































KAVEN.Createurs = KAVEN.Createurs or {}
local CR = KAVEN.Createurs
CR.Dessin = CR.Dessin or {}
local D = CR.Dessin

D.Reglages = {
	Droite = 24, Haut = 184,
	EcartCartes = 14,
	Rang = 19,
	Ensemble = 2,
	Decalage = 1.2,
	Oubli = 30 * 60,
	FileMax = 6,
}
local R = D.Reglages



local ENCRE = Color(15, 42, 51)
local CONTOUR = Color(6, 24, 30)
local OMBRE = Color(6, 24, 30, 140)
local CRAIE = Color(244, 247, 243)
local OR = Color(255, 209, 102)
local OR_FONCE = Color(242, 176, 44)
local LAGON = Color(34, 201, 190)
local LAGON_CLAIR = Color(127, 232, 220)
local PISTE = Color(27, 61, 72)
local GRAINS = { Color(95, 230, 217), Color(255, 209, 102), Color(182, 247, 239), Color(255, 243, 196), Color(46, 208, 195) }

local s = 1
local function S(v) return v * s end


local tampons, tour = {}, 0
for i = 1, 32 do tampons[i] = Color(0, 0, 0) end
local function teinte(c, a)
	tour = tour % #tampons + 1
	local t = tampons[tour]
	t.r, t.g, t.b, t.a = c.r, c.g, c.b, math.Clamp(math.floor(a or c.a or 255), 0, 255)
	return t
end


local POLICES = {
	{ "KvnCrea.Montant", "Kaven Titre", 42, 1.145 },
	{ "KvnCrea.Unite", "Kaven Titre", 21, 1.145 },
	{ "KvnCrea.Ligne", "Kaven Texte Moyen", 17, 1.251 },
	{ "KvnCrea.LigneGras", "Kaven Texte Gras", 17, 1.251 },
	{ "KvnCrea.LignePetite", "Kaven Texte Moyen", 15, 1.251 },
	{ "KvnCrea.LignePetiteGras", "Kaven Texte Gras", 15, 1.251 },
	{ "KvnCrea.Video", "Kaven Texte Moyen", 15, 1.251 },
	{ "KvnCrea.Etiquette", "Kaven Texte Gras", 13, 1.251 },
	{ "KvnCrea.Titre", "Kaven Titre", 28, 1.145 },
	{ "KvnCrea.TitreMega", "Kaven Titre", 32, 1.145 },
	{ "KvnCrea.Puce", "Kaven Texte Fort", 13, 1.251 },
}
local function polices()
	s = ScrH() / 1080
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], { font = p[2], size = math.max(8, math.Round(p[3] * p[4] * s)), weight = 400, antialias = true, extended = true })
	end
	for _, m in ipairs(D.Actives or {}) do m.mise = nil end
end
polices()
hook.Add("OnScreenSizeChanged", "kaven_createurs_polices", function() polices() end)

local function sortieDos(t) t = math.Clamp(t, 0, 1) - 1 return 1 + 2.7 * t * t * t + 1.7 * t * t end
local function sortieCube(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t end



local GRADIENT = Material("gui/center_gradient")
local DEGRADE_G = Material("vgui/gradient-l")
local DEGRADE_D = Material("vgui/gradient-r")

local mats = {}




local SITE_IMAGES = "https://kavenrp.fr/createurs/jeu/"
local VERSION_IMAGES = "1"
local DU_SITE = { "kristal", "rayons", "k_piece", "k_pile", "k_poignee", "k_tas", "k_coffre", "k_malle", "k_tresor" }
local function cheminSite(nom) return "kvn_createurs/site" .. VERSION_IMAGES .. "_" .. nom .. ".png" end
local demandes = {}
local function telecharger(nom)
	if demandes[nom] or not table.HasValue(DU_SITE, nom) or file.Exists(cheminSite(nom), "DATA") then return end
	if not (http and http.Fetch) then return end
	demandes[nom] = true
	http.Fetch(SITE_IMAGES .. nom .. ".png?v=" .. VERSION_IMAGES, function(corps, _, _, code)

		if code ~= 200 or not isstring(corps) or #corps < 64 or string.sub(corps, 2, 4) ~= "PNG" then return end
		file.CreateDir("kvn_createurs")
		file.Write(cheminSite(nom), corps)
		mats[nom] = nil
	end, function() end)
end
function D.Prechauffer()
	for _, nom in ipairs(DU_SITE) do telecharger(nom) end
end
timer.Simple(20, function() D.Prechauffer() end)



function D.Mat(nom)
	local m = mats[nom]
	if m ~= nil then return m or nil end
	if nom == "embleme" then
		local lg = Material("kaven/logo.png", "smooth mips")
		if lg and not lg:IsError() then mats[nom] = lg return lg end
	end
	local mt = Material("kaven/createurs/" .. nom .. ".png", "smooth mips")
	if mt and not mt:IsError() then mats[nom] = mt return mt end
	if file.Exists(cheminSite(nom), "DATA") then
		local ms = Material("data/" .. cheminSite(nom), "smooth mips")
		if ms and not ms:IsError() then mats[nom] = ms return ms end
	end
	telecharger(nom)
	local b64 = KAVEN_CREATEURS_IMAGES and KAVEN_CREATEURS_IMAGES[nom]
	if b64 then
		local octets = util.Base64Decode(b64)
		if octets then
			file.CreateDir("kvn_createurs")
			local chemin = "kvn_createurs/" .. nom .. ".png"
			if file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end

			local me = Material("data/" .. chemin, "smooth mips")
			if me and not me:IsError() then mats[nom] = me return me end
		end
	end
	mats[nom] = false
	return nil
end



function D.Tas(nom)
	local m = nom and D.Mat("k_" .. nom)
	if m then return m, 1 end
	return D.Mat("kristal"), 160 / 176
end


local SONS = {
	palier = { "kaven/createurs/kvn_createurs_palier.wav", "ambient/levels/labs/coinslot1.wav" },
	gros_palier = { "kaven/createurs/kvn_createurs_gros_palier.wav", "ambient/levels/labs/coinslot1.wav" },
	annonce = { "kaven/createurs/kvn_createurs_annonce.wav", "garrysmod/save_load1.wav" },
	tictac = { "kaven/createurs/kvn_createurs_tictac.wav", "garrysmod/ui_click.wav" },
}
local function chemin(nom)
	local x = SONS[nom]
	if not x then return nil end
	return file.Exists("sound/" .. x[1], "GAME") and x[1] or x[2]
end
D.Son = chemin

local function jouer(nom)
	local c, p = chemin(nom), LocalPlayer()
	if c and IsValid(p) then p:EmitSound(c, 0, 100, 0.5, CHAN_AUTO) end
end




local function dansBoite(x, y, l, h, r, dessin)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.OverrideColorWriteEnable(true, false)
	draw.RoundedBox(r, x, y, l, h, color_white)
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	dessin()
	render.SetStencilEnable(false)
end


local function autocollant(x, y, w, h, r, contour)
	for i = 1, 3 do
		local e = S(4) * i
		draw.RoundedBox(r + e, x - e, y - e + S(10), w + 2 * e, h + 2 * e, teinte(CONTOUR, 30 / i))
	end
	draw.RoundedBox(r, x, y + S(5), w, h, OMBRE)
	draw.RoundedBox(r, x, y, w, h, contour or CONTOUR)
	draw.RoundedBox(r - S(3), x + S(3), y + S(3), w - S(6), h - S(6), ENCRE)
end


local function barre(x, y, w, h, c, reste)
	local bh = math.max(2, math.Round(S(3)))
	local bx, bw, by = x + S(16), w - S(32), y + h - S(9) - bh
	draw.RoundedBox(0, bx, by, bw, bh, PISTE)
	draw.RoundedBox(0, bx, by, bw * math.Clamp(reste, 0, 1), bh, c)
end


local function reflet(x, y, h, q, de, a)
	if q <= 0 or q >= 1 then return end
	surface.SetMaterial(GRADIENT)
	surface.SetDrawColor(255, 255, 255, 30 * math.sin(q * math.pi))
	surface.DrawTexturedRectRotated(x + S(de + (a - de) * q), y + h / 2, S(90), h * 2, -20)
end

local function texteEspace(texte, police, x, y, couleur, espace)
	surface.SetFont(police)
	surface.SetTextColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	for c in string.gmatch(texte, "[%z\1-\127\194-\244][\128-\191]*") do
		surface.SetTextPos(math.Round(x), math.Round(y))
		surface.DrawText(c)
		x = x + surface.GetTextSize(c) + S(espace or 2.2)
	end
	return x
end

local E = "\194\160"



local function placer(texte, normale, grasse, touche)
	local sortie, x, i, n = {}, 0, 1, #texte
	local tampon = {}
	local function pousser(m)
		surface.SetFont(m.police)
		local l = m.touche and (surface.GetTextSize(m.t) + S(14)) or surface.GetTextSize(m.t)
		m.x, m.l = x, l
		sortie[#sortie + 1] = m
		x = x + l + (m.touche and S(2) or 0)
	end
	local function vider()
		if #tampon > 0 then pousser({ t = table.concat(tampon), police = normale, c = "craie" }) tampon = {} end
	end
	while i <= n do
		local ch = string.sub(texte, i, i)
		local fin = (ch == "[" and string.find(texte, "]", i + 1, true)) or (ch == "*" and string.find(texte, "*", i + 1, true))
		if fin then
			vider()
			local t = string.sub(texte, i + 1, fin - 1)

			if ch == "[" and #t <= 12 and not string.find(t, "[%s\194%$]") and string.find(t, "%a") then
				pousser({ t = t, police = touche, touche = true })
			else
				pousser({ t = t, police = grasse, c = ch == "[" and "or" or "gras" })
			end
			i = fin + 1
		else
			tampon[#tampon + 1] = ch
			i = i + 1
		end
	end
	vider()
	return sortie, x
end

local function dessinerPlace(morceaux, x, y, alphaNormal)
	for _, m in ipairs(morceaux) do
		surface.SetFont(m.police)
		local t = string.gsub(m.t, E, " ")
		if m.touche then

			local kh = S(19)
			local kx, ky = x + m.x, y + S(1)
			draw.RoundedBox(S(5), kx, ky, m.l, kh, teinte(OR, 46))
			draw.RoundedBox(S(5), kx, ky + kh - S(2), m.l, S(2), teinte(OR, 120))
			local lt, ht = surface.GetTextSize(t)
			surface.SetTextColor(OR.r, OR.g, OR.b, 255)
			surface.SetTextPos(math.Round(kx + m.l / 2 - lt / 2), math.Round(ky + kh / 2 - ht / 2))
		else
			local c = m.c == "or" and OR or CRAIE
			surface.SetTextColor(c.r, c.g, c.b, m.c == "craie" and alphaNormal or 255)
			surface.SetTextPos(math.Round(x + m.x), math.Round(y))
		end
		surface.DrawText(t)
	end
end


local function couperA(texte, police, largeur)
	surface.SetFont(police)
	if surface.GetTextSize(texte) <= largeur then return texte end
	local mots = {}
	for c in string.gmatch(texte, "[%z\1-\127\194-\244][\128-\191]*") do mots[#mots + 1] = c end
	local n = #mots
	while n > 0 and surface.GetTextSize(table.concat(mots, "", 1, n) .. "…") > largeur do n = n - 1 end
	return string.TrimRight(table.concat(mots, "", 1, n)) .. "…"
end





local function gerbe(cx, cy, n, force)
	local e = {}
	for i = 1, n do
		e[i] = {
			a = -math.pi / 2 + (math.random() - 0.5) * 3.84,
			v = force * (0.45 + math.random() * 0.65),
			vie = 0.65 + math.random() * 0.25,
			taille = 14 + math.random() * 16,
			rot = math.random() * 360, vr = (math.random() - 0.5) * 9 * 57.3,
			etoile = i % 3 == 0, c = GRAINS[(i - 1) % #GRAINS + 1],
		}
	end
	return { x = cx, y = cy, grains = e }
end

local function dessinerGerbe(g, ox, oy, age)
	if not g or age < 0 then return end
	local grain, etoile = D.Mat("grain"), D.Mat("etoile")
	for _, k in ipairs(g.grains) do
		if age <= k.vie then
			local px = ox + S(g.x) + math.cos(k.a) * S(k.v) * age * (1 - 0.35 * age)
			local py = oy + S(g.y) + math.sin(k.a) * S(k.v) * age + S(900) * age * age / 2
			local mt = k.etoile and etoile or grain
			if mt then surface.SetMaterial(mt) else draw.NoTexture() end
			surface.SetDrawColor(k.c.r, k.c.g, k.c.b, 255 * math.Clamp((k.vie - age) / 0.25, 0, 1))
			surface.DrawTexturedRectRotated(px, py, S(k.taille), S(k.taille), k.rot + k.vr * age)
		end
	end
end





local G = { l = 600, h = 150, r = 20, tas = 104, xTas = 532 }

local function miseGain(m)
	local t = m.textes
	local p = {}
	p.montant = t.montant or 0
	p.ligne, p.lLigne = placer(t.ligne or "", "KvnCrea.Ligne", "KvnCrea.LigneGras", "KvnCrea.Puce")


	if p.lLigne > S(G.xTas - G.tas / 2 - 12 - 112) then
		p.ligne, p.lLigne = placer(t.ligne or "", "KvnCrea.LignePetite", "KvnCrea.LignePetiteGras", "KvnCrea.Puce")
	end
	p.video = (t.video and t.video ~= "") and couperA("« " .. t.video .. " »", "KvnCrea.Video", S(G.xTas - G.tas / 2 - 12 - 112)) or nil


	surface.SetFont("KvnCrea.Montant")
	local lm = surface.GetTextSize("+" .. string.gsub(CR.Textes.Nombre(p.montant), E, " "))
	surface.SetFont("KvnCrea.Unite")
	local lu = surface.GetTextSize("Kristaux")
	p.unite = S(32 + 9) + lm + S(10) + lu <= S(384)
	p.tas, p.ratio = D.Tas(t.tas)
	return p
end

local function dessinerGain(m, x, y)
	local p, t = m.mise, m.textes
	local age, D_ = m.vu, m.duree
	local w, h, r = S(G.l), S(G.h), S(G.r)


	if t.gros then draw.RoundedBox(r + S(4), x - S(4), y - S(4), w + S(8), h + S(8), teinte(OR, 27 + 27 * math.sin(5 * age))) end
	autocollant(x, y, w, h, r, t.gros and OR or CONTOUR)
	local ix, iy, iw, ih = x + S(3), y + S(3), w - S(6), h - S(6)
	dansBoite(ix, iy, iw, ih, r - S(3), function()

		surface.SetMaterial(DEGRADE_G)
		surface.SetDrawColor(OR.r, OR.g, OR.b, 23)
		surface.DrawTexturedRect(ix, iy, S(202), ih)
		reflet(x, y, h, (age - 0.35) / 1.0, -80, 560)
	end)



	local k = 0.4 + 0.6 * sortieDos((age - 0.10) / 0.34)
	local cx, cy = x + S(58), y + S(72)
	local d3 = S(80) * k
	local emb = D.Mat("embleme")
	if emb then
		draw.RoundedBox(d3 / 2, cx - d3 / 2, cy - d3 / 2 + S(4), d3, d3, OMBRE)
		surface.SetMaterial(emb)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(cx - d3 / 2, cy - d3 / 2, d3, d3)
	end


	local v = math.floor(p.montant * sortieCube((age - 0.35) / 0.9) + 0.5)
	local mx, my = x + S(112), y + S(20)
	local kr = D.Mat("kristal")
	if kr then
		surface.SetMaterial(kr)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(mx, my + S(4), S(32), S(38))
	end
	local montant = "+" .. string.gsub(CR.Textes.Nombre(v), E, " ")
	surface.SetFont("KvnCrea.Montant")
	local lm, hm = surface.GetTextSize(montant)
	local tx = mx + S(41)
	surface.SetTextColor(OR.r, OR.g, OR.b, 255)
	surface.SetTextPos(math.Round(tx), math.Round(my + S(23) - hm / 2))
	surface.DrawText(montant)
	if p.unite then

		local lf = lm
		surface.SetFont("KvnCrea.Unite")
		local _, hu = surface.GetTextSize("Kristaux")
		surface.SetTextColor(CRAIE.r, CRAIE.g, CRAIE.b, 255)
		surface.SetTextPos(math.Round(tx + lf + S(10)), math.Round(my + S(23) + S(5.5) - hu / 2))
		surface.DrawText("Kristaux")
	end


	dessinerPlace(p.ligne, x + S(112), y + S(79), 240)
	if p.video then
		surface.SetFont("KvnCrea.Video")
		surface.SetTextColor(CRAIE.r, CRAIE.g, CRAIE.b, 158)
		surface.SetTextPos(math.Round(x + S(112)), math.Round(y + S(106)))
		surface.DrawText(p.video)
	end

	barre(x, y, w, h, OR, 1 - age / D_)



	if p.tas then
		local kt = sortieDos((age - 0.22) / 0.38)
		local cote = S(G.tas) * (0.3 + 0.7 * kt)
		surface.SetMaterial(p.tas)
		surface.SetDrawColor(255, 255, 255, 255 * math.Clamp((age - 0.22) / 0.1, 0, 1))
		surface.DrawTexturedRectRotated(x + S(G.xTas), y + h / 2 - S(4), cote * p.ratio, cote, (1 - kt) * 18)
	end
end

D.Cartes = D.Cartes or {}
D.Actives = D.Actives or {}

local function voieLibre(p)
	local Gd = KAVEN.Guide
	if Gd and Gd.VoieLibre then
		if not Gd.VoieLibre() then return false end
	elseif not p:Alive() or gui.IsGameUIVisible() or vgui.CursorVisible() then
		return false
	end
	local T = KAVEN.Terminal
	if T and T.EstAFK and T.EstAFK(p) then return false end
	local drawhud = GetConVar("cl_drawhud")
	if drawhud and not drawhud:GetBool() then return false end
	return true
end
D.VoieLibre = voieLibre

local derniere = RealTime()
hook.Add("HUDPaint", "kaven_createurs_gain", function()
	local maintenant = RealTime()
	local dt = math.Clamp(maintenant - derniere, 0, 0.1)
	derniere = maintenant
	if #D.Actives == 0 and #D.Cartes == 0 then return end
	local p = LocalPlayer()
	if not IsValid(p) then return end
	local libre = voieLibre(p)
	if not libre then return end


	local derniereActive = D.Actives[#D.Actives]
	if #D.Cartes > 0 and #D.Actives < R.Ensemble and (not derniereActive or derniereActive.vu >= R.Decalage) then
		while #D.Cartes > 0 do
			local m = table.remove(D.Cartes, 1)
			if maintenant - m.recu < R.Oubli then
				m.vu, m.duree = 0, m.textes.duree or 7
				D.Actives[#D.Actives + 1] = m
				jouer(m.textes.son or "palier")
				break
			end
		end
	end

	local ok, err = pcall(function()
		local Z = KAVEN.Zones
		local w, h = S(G.l), S(G.h)
		local x0 = ScrW() - S(R.Droite) - w
		local haut = S(R.Haut)

		if Z and Z.Sous then haut = Z.Sous("createurs_gain", x0, haut, w, h, R.Rang, S(8)) end
		local total = 0
		for i = #D.Actives, 1, -1 do
			local m = D.Actives[i]
			m.vu = m.vu + dt
			if m.vu >= 1.2 and not m.demo then CR.Vu(m) end
			if m.vu >= m.duree then table.remove(D.Actives, i) end
		end
		for i, m in ipairs(D.Actives) do
			m.mise = m.mise or miseGain(m)
			local cible = haut + (i - 1) * (h + S(R.EcartCartes))
			m.y = m.y and (m.y + (cible - m.y) * (1 - math.exp(-dt * 12))) or cible

			local fin = math.Clamp((m.vu - (m.duree - 0.35)) / 0.35, 0, 1)
			local x = x0 + (1 - sortieDos(m.vu / 0.32)) * S(560) + fin * fin * S(80)
			surface.SetAlphaMultiplier(math.Clamp(m.vu / 0.18, 0, 1) * (1 - fin))
			dessinerGain(m, math.Round(x), math.Round(m.y))
			surface.SetAlphaMultiplier(1)
			total = math.max(total, m.y + h - haut)
		end
		if Z and Z.Poser and total > 0 then Z.Poser("createurs_gain", x0, haut, w, total, R.Rang) end
	end)
	surface.SetAlphaMultiplier(1)
	render.SetStencilEnable(false)
	if not ok then
		ErrorNoHalt("[KAVEN] createurs, carte de gain : " .. tostring(err) .. "\n")
		for _, m in ipairs(D.Actives) do if not m.demo then CR.Vu(m) end end
		D.Actives = {}
	end
end)





local function genrePile()
	local g = KvnNotif and KvnNotif.Config and KvnNotif.Config.Genres
	if not g then return false end
	g.createur = g.createur or { couleur = Color(127, 232, 220), icone = "createur", son = chemin("tictac"), hauteur = 100, duree = 6 }
	return true
end

local function petite(m)
	local t = m.textes
	if KvnNotif and KvnNotif.Ajouter and genrePile() then
		KvnNotif.Ajouter({ genre = "createur", label = "CRÉATEURS", texte = t.petit, duree = m.genre == "attente" and 7 or 6 })
	else

		notification.AddLegacy((string.gsub(t.petit, "\n", " ")), NOTIFY_GENERIC, 6)
		jouer("tictac")
	end
	if not m.demo then CR.Vu(m) end
end



hook.Add("DrawOverlay", "kaven_createurs_pile", function()
	local N = KvnNotif
	local pile = N and N.Pile
	if not (pile and #pile > 0 and N.Config) then return end
	if gui.IsGameUIVisible() then return end
	local cv, dh = GetConVar("kvn_notifs"), GetConVar("cl_drawhud")
	if (cv and not cv:GetBool()) or (dh and not dh:GetBool()) then return end
	local p = LocalPlayer()
	if not IsValid(p) then return end
	local arme = p:GetActiveWeapon()
	if IsValid(arme) and arme:GetClass() == "gmod_camera" then return end
	local emb
	local cfg = N.Config
	local ecran = ScrH() / 1080
	local ech = ecran * (cfg.Echelle or 1)
	local droite = ScrW() - (cfg.Marge or 24) * ecran
	local maintenant = RealTime()
	for _, n in ipairs(pile) do
		if n.genre == "createur" and n.mesure and n.y and n.ne then
			emb = emb or D.Mat("embleme")
			if not emb then return end
			local age = maintenant - n.ne
			local dx = (1 - sortieDos(age / 0.32)) * 60 * ech
			local alpha = math.Clamp(age / 0.12, 0, 1)
			if n.part then
				local q = math.Clamp((maintenant - n.part) / 0.24, 0, 1)
				dx, alpha = dx + q * q * 50 * ech, alpha * (1 - q)
			end
			local md = 44 * ech
			local k = 0.4 + 0.6 * sortieDos((age - 0.05) / 0.32)
			local d = md * k
			local cx, cy = droite - n.mesure.l + dx + 15 * ech + md / 2, n.y + n.mesure.h / 2
			surface.SetMaterial(emb)
			surface.SetDrawColor(255, 255, 255, 255 * alpha)
			surface.DrawTexturedRect(cx - d / 2, cy - d / 2, d, d)
		end
	end
end)


function D.Montrer(m)
	if not m.textes.carte then return petite(m) end
	for _, autre in ipairs(D.Cartes) do if autre.id == m.id then return end end
	D.Cartes[#D.Cartes + 1] = m

	while #D.Cartes > R.FileMax do table.remove(D.Cartes, 1) end
end





local function avatar(sid)
	if not (isstring(sid) and string.match(sid, "^%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d$")) then return nil end
	if not IsValid(D.Avatar) then
		D.Avatar = vgui.Create("AvatarImage")
		D.Avatar:SetPaintedManually(true)
		D.Avatar:SetMouseInputEnabled(false)
		D.Avatar:SetKeyboardInputEnabled(false)
	end
	if D.AvatarDe ~= sid then
		D.AvatarDe = sid
		D.Avatar:SetSteamID(sid, 184)
	end
	return D.Avatar
end

local function miseAnnonce(a)
	local x = a.d.kvnAnnonce
	local mega = x.mega
	local p = { mega = mega, l = S(mega and 940 or 860), h = S(mega and 140 or 126) }
	p.ligne = placer(x.ligne, "KvnCrea.Ligne", "KvnCrea.LigneGras", "KvnCrea.Puce")
	p.tas, p.ratio = D.Tas(CR.Textes.Tas(x.vues))
	p.yTitre, p.yLigne, p.yAvatar = mega and 39 or 37, mega and 90 or 80, mega and 28 or 21


	p.cote = mega and 124 or 110
	p.xTas = (mega and 940 or 860) - 82
	p.rayons = { x = p.xTas, y = (mega and 140 or 126) / 2, d = mega and 330 or 270 }
	return p
end

local function dessinAnnonce(a, x, y)
	local p, d = a.mise, a.d.kvnAnnonce
	local age = a.vu
	local w, h, r = p.l, p.h, S(22)

	autocollant(x, y, w, h, r, OR)
	local ix, iy, iw, ih = x + S(3), y + S(3), w - S(6), h - S(6)
	dansBoite(ix, iy, iw, ih, r - S(3), function()

		surface.SetMaterial(DEGRADE_G)
		surface.SetDrawColor(OR.r, OR.g, OR.b, 26)
		surface.DrawTexturedRect(ix, iy, iw * 0.55, ih)
		surface.SetMaterial(DEGRADE_D)
		surface.SetDrawColor(LAGON.r, LAGON.g, LAGON.b, 51)
		surface.DrawTexturedRect(ix + iw * 0.66, iy, iw * 0.34, ih)

		local ray = D.Mat("rayons")
		if ray and age > 0.2 then
			local tr = S(p.rayons.d) * (0.6 + 0.4 * sortieCube((age - 0.2) / 0.5))
			surface.SetMaterial(ray)
			surface.SetDrawColor(OR.r, OR.g, OR.b, 77 * math.Clamp((age - 0.2) / 0.3, 0, 1))
			surface.DrawTexturedRectRotated(x + S(p.rayons.x), y + S(p.rayons.y), tr, tr, -age * 12)
		end
		reflet(x, y, h, (age - 0.45) / 1.0, -80, 1100)
	end)



	local ac = S(84)
	local ax, ay = x + S(22), y + (h - ac) / 2
	local av = avatar(d.compte)
	if av then
		draw.RoundedBox(ac / 2, ax, ay, ac, ac, OR)
		local ox, oy, oc = ax + S(3), ay + S(3), ac - S(6)
		dansBoite(ox, oy, oc, oc, oc / 2, function()
			av:SetPos(math.Round(ox), math.Round(oy))
			av:SetSize(math.Round(oc), math.Round(oc))
			av:PaintManual()
		end)
	else
		local emb = D.Mat("embleme")
		if emb then
			surface.SetMaterial(emb)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(ax, ay, ac, ac)
		end
	end


	local tx = x + S(136)
	local ex = texteEspace("CRÉATEURS KAVEN", "KvnCrea.Etiquette", tx, y + S(19), LAGON_CLAIR)
	texteEspace(" · TIKTOK", "KvnCrea.Etiquette", ex - S(2.2), y + S(19), teinte(CRAIE, 150))
	local q = sortieCube((age - 0.3) / 0.9)
	local vues = math.floor((d.avant + (d.vues - d.avant) * q) / 100 + 0.5) * 100
	local police = p.mega and "KvnCrea.TitreMega" or "KvnCrea.Titre"
	surface.SetFont(police)
	local ty = y + S(p.yTitre)
	local morceaux = { { d.nom .. " : ", CRAIE }, { string.gsub(CR.Textes.Nombre(vues), E, " ") .. " vues", LAGON_CLAIR }, { " !", CRAIE } }
	local cx = tx
	for _, mo in ipairs(morceaux) do
		surface.SetTextColor(mo[2].r, mo[2].g, mo[2].b, 255)
		surface.SetTextPos(math.Round(cx), math.Round(ty))
		surface.DrawText(mo[1])
		cx = cx + surface.GetTextSize(mo[1])
	end
	dessinerPlace(p.ligne, tx, y + S(p.yLigne), 235)

	barre(x, y, w, h, OR, 1 - age / a.duree)


	if p.tas then
		local kt = sortieDos((age - 0.15) / 0.4)
		local cote = S(p.cote) * (0.5 + 0.5 * kt)
		surface.SetMaterial(p.tas)
		surface.SetDrawColor(255, 255, 255, 255 * math.Clamp((age - 0.15) / 0.1, 0, 1))
		surface.DrawTexturedRect(x + S(p.xTas) - cote * p.ratio / 2, y + h / 2 - cote / 2, cote * p.ratio, cote)
	end
end





local function poserStyles(A)
	local annonce = { etiquette = "CRÉATEURS KAVEN", couleur = OR, emoji = "gem", chat = "Créateurs KAVEN",
		son = SONS.annonce[1], sonRepli = SONS.annonce[2], mise = miseAnnonce, dessin = dessinAnnonce,
		duree = function(a) return a.d.kvnAnnonce.mega and 12 or 9 end }
	A.Styles.createurAnnonce = annonce
	A.Styles.createurMega = setmetatable({ son = SONS.gros_palier[1], sonRepli = SONS.gros_palier[2] }, { __index = annonce })
	A.Styles.createurRappel = { etiquette = "CRÉATEURS KAVEN", couleur = LAGON, reflet = true, emoji = "movie_camera",
		chat = "Créateurs KAVEN", son = SONS.tictac[1], sonRepli = SONS.tictac[2],
		iconeMat = function() return D.Mat("lecture") end,
		image = function(a) if a.d.kvnImage then return D.Tas(a.d.kvnImage) end end }
	local function entree(style)
		return { style = style, icone = "createurs", lieu = "TIKTOK",
			titre = function(d) return d.kvnTitre or "" end,
			pour = { autre = function(d) return d.kvnLigne or "" end } }
	end
	A.Catalogue.createurs_annonce = A.Catalogue.createurs_annonce or entree("createurAnnonce")
	A.Catalogue.createurs_mega = A.Catalogue.createurs_mega or entree("createurMega")
	A.Catalogue.createurs_rappel = A.Catalogue.createurs_rappel or entree("createurRappel")
end


function D.Annoncer(d, demo)
	local A = KAVEN.Annonces
	local T = CR.Textes
	if not T then return end
	local id, a = nil, { montant = 0, nombre = 0, duree = 0, lieu = false }
	if d.genre == "palier" then
		a.kvnAnnonce = T.Annonce(d)
		a.kvnAnnonce.compte = d.compte
		id = a.kvnAnnonce.mega and "createurs_mega" or "createurs_annonce"
		a.kvnTitre, a.kvnLigne = a.kvnAnnonce.nom .. " : " .. CR.Textes.Nombre(d.vues) .. " vues !", a.kvnAnnonce.ligne
	else
		local titre, ligne, image = T.Ville(d)
		if not titre then return end
		id, a.kvnTitre, a.kvnLigne, a.kvnImage = "createurs_rappel", titre, ligne or "", image
	end
	if not (A and A.Ajouter and A.Catalogue and A.Styles) then

		chat.AddText(LAGON, "Créateurs KAVEN · ", CRAIE, (string.gsub(a.kvnTitre .. ". " .. (a.kvnLigne or ""), "[%[%]%*]", "")))
		return
	end
	poserStyles(A)
	a.id = id
	A.Ajouter(a)
	if demo then
		for _, x in ipairs(A.File or {}) do
			if x.id == id then x.recu = RealTime() + 600 end
		end
	end
end

