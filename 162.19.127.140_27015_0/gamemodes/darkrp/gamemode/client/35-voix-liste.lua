-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/35-voix-liste.lua










































local C = KAVEN.Charte
local D = KAVEN.Dessin
local I = KAVEN.Interface

KAVEN.VoixListe = KAVEN.VoixListe or {}
local V = KAVEN.VoixListe


local HAUT = 36
local PAS = 42
local RAYON = 18
local MARGE_D = 40
local BAS = 40
local BAS_ARME = 124
local L_MIN, L_MAX = 120, 280
local PAD_G, PAD_D = 14, 16
local BARRES, BARRE_L, BARRE_E = 4, 3, 2.5
local ONDE_H, ONDE_MIN = 16, 3
local NOM_ECART = 10
local MARQUE_H, MARQUE_PAD, MARQUE_ECART = 18, 7, 9
local OMBRE = 14
local LIGNES_MAX = 5

local APPARITION = 0.18
local TENIR = 1.5
local OUBLI = 1.5




local MONTEE, DESCENTE = 0.045, 0.22
local GAIN = 2.6
local FORME = { 0.55, 1, 0.78, 0.62 }
local VITESSE = { 5.1, 6.7, 4.3, 7.9 }

local POLICE_NOM, POLICE_NOM_PETIT = "Kaven.Moyen", "Kaven.Petit"
local POLICE_MARQUE = "F4.Ti10"
local POLICE_PLUS = "Kaven.Petit"


local VERRE_HAUT = Color(27, 66, 79)
local VERRE = Color(22, 56, 68)
local VERRE_BAS = Color(17, 46, 57)
local LISERE = Color(127, 232, 220, 34)
local REFLET = Color(255, 255, 255, 22)
local NOIR = Color(0, 0, 0)
local VERRE_A = 232



local MARQUES = {
	radio = { texte = "RADIO", onde = Color(140, 200, 255), texteC = Color(170, 214, 255), fond = Color(61, 139, 255, 118) },
	ville = { texte = "STAFF", onde = Color(255, 209, 102), texteC = Color(255, 220, 140), fond = Color(255, 209, 102, 120) },
}
local ONDE = Color(127, 232, 220)

local drawhud = GetConVar("cl_drawhud")







local lignes = {}
local ordre = {}
local suite = 0
local plus = { k = 0, n = 0, texte = "", h = 0, w = L_MIN }
V.Lignes = ordre


function V.Volume(ply, e)
	if IsValid(ply) then return ply:VoiceVolume() end
	local _, volume = util.IsPlayerSpeaking(e)
	return volume or 0
end
function V.Parle(ply, e)
	if IsValid(ply) then return ply:IsSpeaking() end
	return util.IsPlayerSpeaking(e) == true
end

local function indexDe(ply, e)
	if e then return e end
	if IsValid(ply) then return ply:EntIndex() end
end

function V.Debut(ply, e)
	e = indexDe(ply, e)
	local moi = LocalPlayer()
	if not e or (IsValid(moi) and e == moi:EntIndex()) then return end
	local l = lignes[e]
	if l then
		l.fin, l.silence, l.oubli = nil, nil, nil
		if IsValid(ply) then l.ply = ply end
		return
	end
	suite = suite + 1
	l = { ply = IsValid(ply) and ply or nil, e = e, n = suite, k = 0, niveau = 0, nom = "", w = L_MIN, relu = 0 }
	lignes[e] = l
	ordre[#ordre + 1] = l
end

local finMoteur = {}

function V.Fin(ply, e)
	e = indexDe(ply, e)
	if e then finMoteur[e] = RealTime() end
	local l = e and lignes[e]
	if l and not l.fin then l.fin = RealTime() end
end

local function oublier(i)
	local l = table.remove(ordre, i)
	lignes[l.e] = nil
end









local iterer = player.Iterator or function() return ipairs(player.GetAll()) end
local entendus = {}
timer.Create("kaven_voix_liste_filet", 0.1, 0, function()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local t = RealTime()
	for e in pairs(entendus) do entendus[e] = entendus[e] - 1 if entendus[e] < 0 then entendus[e] = nil end end
	for _, ply in iterer() do
		if ply ~= moi and ply:IsSpeaking() and ply:VoiceVolume() > 0.01 then
			local e = ply:EntIndex()
			local l = lignes[e]
			if (not l and t - (finMoteur[e] or -math.huge) > 1) or (l and l.oubli) then
				entendus[e] = (entendus[e] or 0) + 2
				if entendus[e] >= 3 then
					entendus[e] = nil
					V.Debut(ply, e)
					local J = KAVEN.VoixJournal
					if J and J.Actif then J.Ecrire("liste", "ligne rendue par le filet (le moteur n'avait rien dit) : " .. J.Qui(ply, e)) end
				end
			else
				entendus[e] = nil
			end
		end
	end
end)




function GM:PlayerStartVoice(ply, e)
	if IsValid(ply) and ply == LocalPlayer() then
		ply.DRPIsTalking = true
		return
	end
	V.Debut(ply, e)
end

function GM:PlayerEndVoice(ply, e)
	if IsValid(ply) and ply == LocalPlayer() then
		ply.DRPIsTalking = false
		return
	end
	V.Fin(ply, e)
end





local function marqueDe(ply, e)
	if GetGlobal2Bool("kvn_voix_ville_" .. e, false) or (ply and ply:GetNW2Bool("kvn_voix_ville", false)) then return "ville" end
	local R = KvnPolice and KvnPolice.Radio
	local p = R and R.parleurs and R.parleurs[e]
	if p and not p.moi then return "radio" end
	local RP = KvnPompiers and KvnPompiers.Radio
	if RP and RP[e] then return "radio" end
	return nil
end

local function nomDe(ply, e)
	if ply then return I.Propre(ply:Nick()) end
	local R = KvnPolice and KvnPolice.Radio
	local p = R and R.parleurs and R.parleurs[e]
	if p and p.nom then return I.Propre(p.nom) end
	local RP = KvnPompiers and KvnPompiers.Radio
	if RP and RP[e] and RP[e].nom then return I.Propre(RP[e].nom) end
	local s = GetGlobal2String("kvn_voix_ville_nom_" .. e, "")
	if s ~= "" then return I.Propre(s) end
	return nil
end

local function largeur(texte, police)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
end


local function preparerMarque(m, e)
	if m.e == e then return end
	m.e, m.lettres, m.dx = e, {}, {}
	surface.SetFont(POLICE_MARQUE)
	local x = 0
	for _, point in utf8.codes(m.texte) do
		local c = utf8.char(point)
		m.lettres[#m.lettres + 1] = c
		m.dx[#m.dx + 1] = math.Round(x)
		x = x + surface.GetTextSize(c) + 0.8 * e
	end
	m.l = (x - 0.8 * e) / e
	m.y = I.Centre(POLICE_MARQUE, 0)
end



local function mettreEnPage(l, nom, marque, e)
	local debutNom = PAD_G + (BARRES * BARRE_L + (BARRES - 1) * BARRE_E) + NOM_ECART
	local fixe = debutNom + PAD_D
	local m = marque and MARQUES[marque]
	l.lMarque = 0
	if m then
		preparerMarque(m, e)
		l.lMarque = m.l + MARQUE_PAD * 2
		fixe = fixe + MARQUE_ECART + l.lMarque
	end
	local place = (L_MAX - fixe) * e
	local police = POLICE_NOM
	if largeur(nom, police) > place then
		police = POLICE_NOM_PETIT
		if largeur(nom, police) > place then nom = I.Tronquer(nom, police, place) end
	end
	l.nom, l.police = nom, police
	l.lNom = largeur(nom, police) / e
	l.w = math.Clamp(math.ceil(fixe + l.lNom), L_MIN, L_MAX)
	l.xNom, l.yNom = debutNom * e, I.Centre(police, 0)
	l.xMarque = (l.w - PAD_D - l.lMarque + MARQUE_PAD) * e

	l.nomBrut, l.marque, l.h = l.nomEntree, marque, ScrH()
end













local MODELE = 2 * RAYON + 12
local DRAPEAUX = bit.bor(4, 8, 256, 512)
local MATS = {}
local function cible(nom, L, Hh)
	L, Hh = math.ceil(L / 64) * 64, math.ceil(Hh / 64) * 64
	return GetRenderTargetEx("kaven_voix_" .. nom .. "_" .. L .. "x" .. Hh, L, Hh, RT_SIZE_LITERAL,
		MATERIAL_RT_DEPTH_SEPARATE, DRAPEAUX, 0, IMAGE_FORMAT_BGRA8888)
end
local function materiau(rt)
	local nom = rt:GetName()
	local m = MATS[nom]
	if not m then
		m = CreateMaterial("kaven_voix_" .. nom, "UnlitGeneric", { ["$basetexture"] = nom, ["$translucent"] = "1",
			["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$ignorez"] = "1", ["$nolod"] = "1" })
		MATS[nom] = m
	end
	return m
end



local function carte(ox, oy, u, w)
	local h, r = HAUT * u, RAYON * u
	local x, y = ox + OMBRE * u, oy + OMBRE * u
	w = w * u
	D.Lueur(x, y + 3 * u, w, h, r, 10 * u, NOIR, 0.30)
	D.Degrade(D.Contour(x, y, w, h, r, 16), x, y, w, h, 180, VERRE_HAUT, VERRE, VERRE_BAS, VERRE_A, 0.55)
	D.Forme(D.Contour(x + r, y + u, w - 2 * r, u, 0, 1), REFLET)
	D.Anneau(x, y, w, h, r, u, LISERE, 16)
end


local function pastille(ox, oy, u)
	local h = MARQUE_H * u
	D.Forme(D.Contour(ox + u, oy + u, (2 * MARQUE_H + 4) * u, h, h / 2, 12), color_white)
end


local modeles = {
	carte = { nom = "carte", l = MODELE + 2 * OMBRE, h = HAUT + 2 * OMBRE, bout = OMBRE + RAYON, fn = function(u) carte(0, 0, u, MODELE) end },
	pastille = { nom = "pastille", l = 2 * MARQUE_H + 6, h = MARQUE_H + 2, bout = 1 + MARQUE_H / 2, fn = function(u) pastille(0, 0, u) end },
}

local function peindre(m, e)
	local L4, H4 = math.ceil(m.l * e * 4 / 2) * 2, math.ceil(m.h * e * 4 / 2) * 2
	local hi = cible("hi", L4, H4)
	local lo = cible(m.nom, L4 / 2, H4 / 2)
	render.PushRenderTarget(hi)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0)
	cam.Start2D()

	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD,
		BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	m.fn(4 * e)
	render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()

	render.PushRenderTarget(lo)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0)
	cam.Start2D()
	render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
	surface.SetMaterial(materiau(hi))
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRectUV(0, 0, L4 / 2, H4 / 2, 0, 0, L4 / hi:Width(), H4 / hi:Height())
	render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()


	local W, Hh = lo:Width(), lo:Height()
	m.mat, m.pl, m.ph = materiau(lo), L4 / 4, H4 / 4
	m.b = math.ceil(m.bout * e * 2) / 2
	m.v = (H4 / 2) / Hh
	m.u1, m.u2 = m.b * 2 / W, (m.b * 2 + 1) / W
	m.u3, m.u4 = (L4 / 2 - m.b * 2) / W, (L4 / 2) / W
	m.rt, m.e = lo, e
end












local aRepeindre, suivante = true, 0
local function aRefaire() aRepeindre = true end
hook.Add("GameContentChanged", "kaven_voix_liste_repeindre", aRefaire)
hook.Add("OnScreenSizeChanged", "kaven_voix_liste_repeindre", aRefaire)
local avaitFocus, avaitMenu = true, false
timer.Create("kaven_voix_liste_repeindre", 0.5, 0, function()
	local focus, menu = system.HasFocus(), gui.IsGameUIVisible()
	if (focus and not avaitFocus) or (avaitMenu and not menu) then aRepeindre = true end
	avaitFocus, avaitMenu = focus, menu
end)
local function intactes(t)
	if t >= suivante then aRepeindre = true end
	if not aRepeindre then return true end
	aRepeindre, suivante = false, t + 30
	return false
end


local function prets(e)
	if not D.Utilisable() then return false end
	if not intactes(RealTime()) then
		for _, m in pairs(modeles) do m.e = nil end
	end
	for _, m in pairs(modeles) do
		if m.e ~= e then peindre(m, e) end
	end
	return true
end


local function etirer(m, x, y, l, r, g, b, a)
	x, y, l = math.Round(x), math.Round(y), math.Round(l)
	surface.SetMaterial(m.mat)
	surface.SetDrawColor(r, g, b, a)
	surface.DrawTexturedRectUV(x, y, m.b, m.ph, 0, 0, m.u1, m.v)
	surface.DrawTexturedRectUV(x + m.b, y, l - 2 * m.b, m.ph, m.u1, 0, m.u2, m.v)
	surface.DrawTexturedRectUV(x + l - m.b, y, m.b, m.ph, m.u3, 0, m.u4, m.v)
end


local function poserCarte(x, y, w, a, e, marque, lMarque)
	if not prets(e) then

		surface.SetAlphaMultiplier(a)
		carte(x - OMBRE * e, y - OMBRE * e, e, w)
		local mq = marque and MARQUES[marque]
		if mq then
			local mh = MARQUE_H * e
			draw.RoundedBox(mh / 2, x + (w - PAD_D - lMarque) * e, y + (HAUT - MARQUE_H) * e / 2, lMarque * e, mh, mq.fond)
		end
		surface.SetAlphaMultiplier(1)
		return
	end
	local o = 255 * a
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	etirer(modeles.carte, x - OMBRE * e, y - OMBRE * e, (w + 2 * OMBRE) * e, o, o, o, o)
	local mq = marque and MARQUES[marque]
	if mq then
		local f = mq.fond
		local k = f.a / 255 * a
		etirer(modeles.pastille, x + (w - PAD_D - lMarque - 1) * e, y + ((HAUT - MARQUE_H) / 2 - 1) * e, (lMarque + 2) * e,
			f.r * k, f.g * k, f.b * k, 255 * k)
	end
	render.OverrideBlend(false)
end



local function barre(x, w, cy, hb, c, a)
	local haut, bas = cy - hb / 2, cy + hb / 2
	local y0, y1 = math.ceil(haut), math.floor(bas)
	surface.SetDrawColor(c.r, c.g, c.b, a)
	if y1 > y0 then surface.DrawRect(x, y0, w, y1 - y0) end
	local fh, fb = y0 - haut, bas - y1
	if fh > 0.02 then
		surface.SetDrawColor(c.r, c.g, c.b, a * fh)
		surface.DrawRect(x, y0 - 1, w, 1)
	end
	if fb > 0.02 then
		surface.SetDrawColor(c.r, c.g, c.b, a * fb)
		surface.DrawRect(x, y1, w, 1)
	end
end

local function sortie(t) return 1 - (1 - t) ^ 3 end

local function dessinerLigne(l, droite, y, k, t, e)
	local a = sortie(k)
	if a <= 0.004 then return end
	local dx = (1 - a) * 14 * e
	local x = droite - l.w * e + dx
	poserCarte(x, y, l.w, a, e, l.marque, l.lMarque)

	local cy = y + HAUT * e / 2
	local m = l.marque and MARQUES[l.marque]
	local c = m and m.onde or ONDE
	local bw = math.max(2, math.Round(BARRE_L * e))
	local bx = x + PAD_G * e
	local alpha = 235 * a
	for i = 1, BARRES do
		local resp = 0.8 + 0.2 * math.sin(t * VITESSE[i] + l.n * 1.7 + i * 2.1)
		local hb = (ONDE_MIN + (ONDE_H - ONDE_MIN) * l.niveau * FORME[i] * resp) * e
		barre(math.Round(bx + (i - 1) * (BARRE_L + BARRE_E) * e), bw, cy, math.max(hb, bw), c, alpha)
	end

	surface.SetFont(l.police)
	surface.SetTextColor(C.Craie.r, C.Craie.g, C.Craie.b, 255 * a)
	surface.SetTextPos(math.Round(x + l.xNom), math.Round(cy + l.yNom))
	surface.DrawText(l.nom)

	if m then

		local tc = m.texteC
		surface.SetFont(POLICE_MARQUE)
		surface.SetTextColor(tc.r, tc.g, tc.b, tc.a * a)
		local mx, my = math.Round(x + l.xMarque), math.Round(cy + m.y)
		for i = 1, #m.lettres do
			surface.SetTextPos(mx + m.dx[i], my)
			surface.DrawText(m.lettres[i])
		end
	end
end




hook.Add("HUDPaint", "kaven_voix_liste_modeles", function()
	if not IsValid(LocalPlayer()) then return end
	hook.Remove("HUDPaint", "kaven_voix_liste_modeles")
	prets(ScrH() / 1080)
end)




local function menuOuvert()
	if gui.IsGameUIVisible() then return "menu Echap" end
	local K = KAVEN
	if K.F4 and IsValid(K.F4.Panel) and K.F4.Panel:IsVisible() then return "F4" end
	if K.Tab and K.Tab.Visible then return "TAB" end
	if K.MenuC and K.MenuC.Visible then return "menu C" end
	local R = KvnRec and KvnRec.Menu
	if R and isfunction(R.Ouvert) and R.Ouvert() then return "F6" end
	local Kp = KvnPolice
	if Kp and isfunction(Kp.PageOuverte) then
		local ok, v = pcall(Kp.PageOuverte)
		if ok and v then return "page de la police" end
	end
	return nil
end


local function munitions(moi)
	if not moi:Alive() then return false end
	local arme = moi:GetActiveWeapon()
	if not IsValid(arme) then return false end
	if arme:Clip1() >= 0 then return true end
	local at = arme:GetPrimaryAmmoType()
	return at >= 0 and moi:GetAmmoCount(at) > 0
end


local function plafond(gauche, droite, bas, e)
	local haut = 0
	local Z = KAVEN.Zones
	if Z and Z.Zones then
		local t = RealTime()
		for nom, z in pairs(Z.Zones) do
			if nom ~= "voix_liste" and t - z.t <= Z.Vie and z.x < droite and z.x + z.w > gauche and z.y < bas then
				haut = math.max(haut, z.y + z.h)
			end
		end
	end
	local pile = KvnNotif and KvnNotif.Pile
	if istable(pile) then
		for _, n in ipairs(pile) do
			if n.y and n.mesure and not n.part then haut = math.max(haut, n.y + n.mesure.h) end
		end
	end
	return haut + 12 * e
end



local bas = nil
local dernier = RealTime()

hook.Add("HUDPaint", "kaven_voix_liste", function()
	if ordre[1] == nil then return end

	local t = RealTime()
	local dt = math.Clamp(t - dernier, 0, 0.1)
	dernier = t
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local W, H = ScrW(), ScrH()
	local e = H / 1080


	local s = math.min(W / 1920, H / 1080)
	local cible = H - BAS * e
	local M = KvnMort and KvnMort._Etat
	if M and M.actif then
		cible = H - math.Round(H * 0.055) - 28 * e
	elseif munitions(moi) then
		cible = H - BAS_ARME * s
	end
	bas = bas and (bas + (cible - bas) * (1 - math.exp(-dt * 12))) or cible
	local droite = W - MARGE_D * e
	local gauche = droite - L_MAX * e
	local maxLignes = math.Clamp(math.floor((bas - plafond(gauche, droite, bas, e) + (PAS - HAUT) * e) / (PAS * e)), 1, LIGNES_MAX)


	local actifs = 0
	for _, l in ipairs(ordre) do

		local ply = l.ply
		if not IsValid(ply) then
			local ent = Entity(l.e)
			ply = IsValid(ent) and ent:IsPlayer() and ent or nil
			l.ply = ply
		end
		if not l.fin then
			if V.Parle(ply, l.e) then l.silence = nil
			elseif not l.silence then l.silence = t
			elseif t - l.silence > OUBLI then l.fin, l.oubli = t, true end
		end
		l.vivant = not l.fin or t - l.fin < TENIR
		l.actif = l.vivant and not (ply and ply:IsMuted())
		if l.actif then

			if t >= l.relu or l.h ~= H then
				l.relu = t + 0.25
				local nom, marque = nomDe(ply, l.e), marqueDe(ply, l.e)
				if nom and (nom ~= l.nomBrut or marque ~= l.marque or l.h ~= H) then
					l.nomEntree = nom
					mettreEnPage(l, nom, marque, e)
				end
			end

			l.actif = l.nomBrut ~= nil
		end
		if l.actif then
			actifs = actifs + 1
			local v = math.Clamp(V.Volume(ply, l.e) * GAIN, 0, 1) ^ 0.6
			l.niveau = l.niveau + (v - l.niveau) * (1 - math.exp(-dt / (v > l.niveau and MONTEE or DESCENTE)))
		else
			l.niveau = l.niveau * math.exp(-dt / DESCENTE)
		end
	end


	local places = actifs > maxLignes and maxLignes - 1 or maxLignes
	local n, caches = 0, 0
	for _, l in ipairs(ordre) do
		if n < places and (l.actif or l.k > 0) then
			l.idx = l.idx and (l.idx + (n - l.idx) * (1 - math.exp(-dt * 14))) or n
			l.k = math.Approach(l.k, l.actif and 1 or 0, dt / APPARITION)
			n = n + 1
		else
			if l.actif then caches = caches + 1 end
			l.k = math.Approach(l.k, 0, dt / APPARITION)
			if l.k > 0 then l.idx = l.idx or n end
		end
	end
	if caches > 0 then
		plus.n = caches
		plus.idx = plus.k > 0 and (plus.idx + (n - plus.idx) * (1 - math.exp(-dt * 14))) or n
	end
	plus.k = math.Approach(plus.k, caches > 0 and 1 or 0, dt / APPARITION)

	for i = #ordre, 1, -1 do
		local l = ordre[i]
		if not l.vivant and l.k <= 0 then oublier(i) end
	end


	V.Places, V.Caches = maxLignes, caches
	V.Cache = nil
	if drawhud and not drawhud:GetBool() then V.Cache = "cl_drawhud 0" return end
	if hook.Run("HUDShouldDraw", "KavenVoixListe") == false then V.Cache = "un addon cache le HUD" return end
	local arme = moi:GetActiveWeapon()
	if IsValid(arme) and arme:GetClass() == "gmod_camera" then V.Cache = "appareil photo" return end
	local menu = menuOuvert()
	if menu then V.Cache = menu return end

	local hauteur = 0
	for _, l in ipairs(ordre) do
		if l.k > 0 and l.idx then
			local y = bas - HAUT * e - l.idx * PAS * e
			dessinerLigne(l, droite, y, l.k, t, e)
			hauteur = math.max(hauteur, (l.idx + 1) * PAS * e)
		end
	end
	if plus.k > 0 then
		local a = sortie(plus.k)
		if plus.n ~= plus.vu or plus.h ~= H then
			plus.vu, plus.h = plus.n, H
			plus.texte = "+" .. plus.n
			plus.w = math.ceil(largeur(plus.texte, POLICE_PLUS) / e + 2 * PAD_D)
			plus.y = I.Centre(POLICE_PLUS, 0)
		end
		local y = bas - HAUT * e - plus.idx * PAS * e
		local x = droite - plus.w * e + (1 - a) * 14 * e
		poserCarte(x, y, plus.w, a, e)
		surface.SetFont(POLICE_PLUS)
		local c = C.CraieFaible
		surface.SetTextColor(c.r, c.g, c.b, c.a * a)
		surface.SetTextPos(math.Round(x + PAD_D * e), math.Round(y + HAUT * e / 2 + plus.y))
		surface.DrawText(plus.texte)
		hauteur = math.max(hauteur, (plus.idx + 1) * PAS * e)
	end

	local Z = KAVEN.Zones
	if Z and hauteur > 0 then
		Z.Poser("voix_liste", math.floor(gauche), math.floor(bas - hauteur), math.ceil(L_MAX * e), math.ceil(hauteur), Z.RANG and Z.RANG.voix_liste or 25)
	end
end)


hook.Add("EntityRemoved", "kaven_voix_liste", function(ent)
	local l = lignes[ent:EntIndex()]
	if l and l.ply == ent and not l.fin then l.fin = RealTime() - TENIR end
end)



hook.Add("Kaven_PolicesRefaites", "kaven_voix_liste", function()
	for _, m in pairs(MARQUES) do m.e = nil end
	for _, l in ipairs(ordre) do l.h = 0 end
	plus.h = 0
end)

