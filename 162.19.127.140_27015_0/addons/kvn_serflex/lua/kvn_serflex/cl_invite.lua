-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/cl_invite.lua
















local S = KvnSerflex
local C, A = S.C, S.A

local I = S.Invite or {}
S.Invite = I
I.sel, I.anim = 1, I.anim or {}



local POLICE = { n = "KvnSerflex.Texte", s = "KvnSerflex.Choisi", t = "KvnSerflex.Touche", o = "KvnSerflex.Ombre", os = "KvnSerflex.OmbreChoisi", v = "KvnSerflex.Voile" }
local k, hN, hS = 1, 22, 24

local function polices()
	k = math.Clamp(ScrH() / 1080, 0.7, 2)
	local famille, poids = "Kaven Texte Gras", 400
	local P = KAVEN and KAVEN.Polices
	for _, f in ipairs(P and P.Absentes or {}) do
		if f == famille then famille, poids = "Segoe UI", 700 end
	end
	local facteur = P and P.Facteurs and P.Facteurs["Kaven Texte Gras"] or 1.251
	local function creer(nom, px, flou)
		surface.CreateFont(nom, { font = famille, size = math.max(10, math.Round(px * k * facteur)), weight = poids,
			antialias = true, extended = true, blursize = flou and math.max(2, math.Round(flou * k)) or 0 })
	end
	creer(POLICE.n, 18)
	creer(POLICE.s, 19.8)
	creer(POLICE.t, 13)
	creer(POLICE.o, 18, 4)
	creer(POLICE.os, 19.8, 4)
	creer(POLICE.v, 18, 16)
	hN, hS = draw.GetFontHeight(POLICE.n) or 22, draw.GetFontHeight(POLICE.s) or 24
end
polices()
hook.Add("Kaven_PolicesRefaites", "KvnSerflex", polices)
hook.Add("OnScreenSizeChanged", "KvnSerflex", polices)



local BLANC, LAGON, OMBRE, VOILE = Color(255, 255, 255), Color(157, 245, 234), Color(0, 8, 12), Color(4, 16, 21)
local TOUCHE, ENCRE, TRAIT = Color(244, 247, 243), Color(10, 31, 38), Color(127, 232, 220)

local function largeur(texte, police)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
end

local function teinte(c, a) return surface.SetTextColor(c.r, c.g, c.b, a) end


local function ecrire(texte, x, y, a, choisi)
	local f, fo, h = choisi and POLICE.s or POLICE.n, choisi and POLICE.os or POLICE.o, choisi and hS or hN
	local haut = math.floor(y - h / 2)
	x = math.floor(x)

	surface.SetFont(POLICE.v)
	teinte(VOILE, a * 0.50)
	surface.SetTextPos(x, math.floor(y - hN / 2) + 1)
	surface.DrawText(texte)
	surface.SetFont(fo)
	teinte(OMBRE, a * 0.72)
	surface.SetTextPos(x, haut + math.Round(2 * k))
	surface.DrawText(texte)
	surface.SetFont(f)
	teinte(choisi and LAGON or BLANC, a)
	surface.SetTextPos(x, haut)
	surface.DrawText(texte)
end


local function touche(lettre, x, y, a, echelle)
	local d = math.Round(20 * k * (echelle or 1))
	local l = math.max(d, largeur(lettre, POLICE.t) + math.Round(10 * k))
	local x0, y0 = math.floor(x), math.floor(y - d / 2)
	draw.RoundedBox(math.Round(6 * k), x0, y0 + math.Round(2 * k), l, d, Color(0, 8, 12, a * 0.38))
	draw.RoundedBox(math.Round(6 * k), x0, y0, l, d, Color(TOUCHE.r, TOUCHE.g, TOUCHE.b, a))
	draw.SimpleText(lettre, POLICE.t, x0 + l / 2, y0 + d / 2, Color(ENCRE.r, ENCRE.g, ENCRE.b, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return l
end

local function trait(x, y, l, f, a)
	local h = math.max(2, math.Round(2 * k))
	surface.SetDrawColor(0, 8, 12, a * 0.35)
	surface.DrawRect(x, y + 1, l, h)
	surface.SetDrawColor(TRAIT.r, TRAIT.g, TRAIT.b, a)
	surface.DrawRect(x, y, math.floor(l * math.Clamp(f, 0, 1)), h)
end
S.Ecrire, S.TraitFin, S.PetiteTouche = ecrire, trait, touche
function S.Largeur(texte, choisi) return largeur(texte, choisi and POLICE.s or POLICE.n) end
function S.Echelle() return k end

local function nomTouche(bind, defaut)
	local t = input.LookupBinding(bind)
	return t and string.upper(t) or defaut
end


local function fondu(cle, oui)
	local v = I.anim[cle] or 0
	v = math.Approach(v, oui and 1 or 0, FrameTime() / (oui and 0.16 or 0.12))
	I.anim[cle] = v
	return v
end



local function armeAFeu(p)
	local w = p:GetActiveWeapon()
	return IsValid(w) and string.sub(w:GetClass(), 1, 5) == "arc9_"
end


local function regarder(p)
	local t = RealTime()
	if t < (I.lu or 0) then return end
	I.lu = t + 0.05
	I.otage, I.gere, I.mur, I.vehicule, I.descendre = nil, false, nil, nil, nil
	if next(S.Lies) == nil or S.De(p) or p:InVehicle() or not p:Alive() then return end

	local mene = S.Traine(p)
	if mene then I.vehicule = S.VehiculeVise(p, mene) end
	local e = S.Vise(p, C.PorteeActe)
	if e and e:IsPlayer() and S.De(e) then
		I.otage, I.gere = e, S.Gere(p, e)
		return
	end
	if mene then
		if not I.vehicule then I.mur = S.MurVise(p, mene) end
		return
	end

	local v = S.VehiculeVise(p)
	if v then
		for id in pairs(S.Lies) do
			local q = Player(id)
			if IsValid(q) and q:InVehicle() and S.Gere(p, q) and q:GetPos():DistToSqr(v:GetPos()) < 260 * 260 then I.descendre = v return end
		end
	end
end



local function gabarit(o, droite)
	local pied = o:GetPos()
	local f = S.FicheOs and S.FicheOs(o)
	local haut, large = Vector(0, 0, 48), 12
	if f then
		local m = o:GetBoneMatrix(f.haut)
		if m then haut = m:GetTranslation() - pied end
		large = 0
		for _, b in ipairs({ f.L.u, f.L.f, f.L.h, f.R.u, f.R.f, f.R.h, f.tete }) do
			local q = o:GetBoneMatrix(b)
			if q then large = math.max(large, math.abs((q:GetTranslation() - pied - haut):Dot(droite))) end
		end
		large = math.Clamp(large, 7, 20)
	end
	local g = I.gab
	if not g or g.o ~= o then
		g = { o = o, haut = haut, large = large }
		I.gab = g
	end
	local v = math.min(FrameTime() * 8, 1)
	g.haut, g.large = LerpVector(v, g.haut, haut), Lerp(v, g.large, large)
	return pied + g.haut - Vector(0, 0, 5), g.large
end




function S.ACote(o, l, q)
	if not IsValid(o) then return q.x, q.y end
	if q.o ~= o then q.o, q.gauche, q.cote = o, nil, nil end
	local droite = EyeAngles():Right()
	local c, large = gabarit(o, droite)
	local d, g = (c + droite * (large + 4)):ToScreen(), (c - droite * (large + 4)):ToScreen()
	if not d.visible or not g.visible then return q.x, q.y end
	local xd, xg = d.x + 12 * k, g.x - 12 * k - l
	local bord = 24 * k
	if q.garde then
	elseif q.gauche then
		if xd + l < ScrW() - bord - 70 * k or xg < bord then q.gauche = false end
	elseif xd + l > ScrW() - bord and xg >= bord then q.gauche = true end
	local but = q.gauche and 1 or 0
	q.cote = math.Approach(q.cote or but, but, FrameTime() / 0.14)
	local u = q.cote * q.cote * (3 - 2 * q.cote)
	q.x = math.Clamp(xd + (xg - xd) * u, bord, math.max(bord, ScrW() - bord - l))
	q.y = math.Clamp((d.y + g.y) / 2, 130 * k, ScrH() - 190 * k)
	return q.x, q.y
end


local function enVue(p, o)
	if o:GetPos():DistToSqr(p:GetPos()) > (C.PorteeActe + 45) ^ 2 then return false end
	local s = o:WorldSpaceCenter():ToScreen()
	return s.visible and s.x > -60 * k and s.x < ScrW() + 60 * k
end



local function actes(o)
	local e = S.De(o)
	if not e then return {} end
	return {
		{ A.MENER, e.ancre and "Décrocher" or (e.tire == LocalPlayer() and "Lâcher") or "Emmener" },
		{ A.BAILLON, e.baillon and "Enlever le bâillon" or "Bâillonner", S.Gestes[e.baillon and "ruban_retirer" or "ruban"].effet },
		{ A.YEUX, e.yeux and "Enlever le bandeau" or "Bander les yeux", S.Gestes[e.yeux and "foulard_retirer" or "foulard"].effet },
		{ A.LIBRE, "Libérer", S.Gestes.cutter.effet },
	}
end
S.Actes = actes


local function molette(oui)
	local p = LocalPlayer()
	local w = IsValid(p) and p:GetActiveWeapon()
	if IsValid(I.armeMolette) and (not oui or I.armeMolette ~= w) then
		I.armeMolette.VeutMolette = I.moletteAvant
		I.armeMolette, I.moletteAvant = nil, nil
	end
	if oui and IsValid(w) and I.armeMolette ~= w then
		I.armeMolette, I.moletteAvant = w, rawget(w:GetTable(), "VeutMolette")
		w.VeutMolette = function() return I.menu ~= nil end
	end
end


I.servi = I.servi or {}

function S.OuvrirMenu(o)
	if S.FermerFenetre then S.FermerFenetre(true) end
	I.menu, I.sel, I.t0, I.geste, I.perdu = o, 1, RealTime(), nil, nil
	I.lignes = actes(o)
	I.dernier = { o = o }
	molette(true)
	S.JouerUI(S.Son.ouvre)
	I.servi[o:UserID()] = true
end

function S.FermerMenu(muet)
	if not I.menu then return end
	I.menu, I.geste = nil, nil
	I.fin = RealTime()
	molette(false)
	if not muet then S.JouerUI(S.Son.ferme) end
end

local function choisir(pas)
	if not I.menu or I.geste then return end
	I.sel = (I.sel - 1 + pas) % #I.lignes + 1
	S.JouerUI(S.Son.survol)
end

local function valider()
	if not I.menu or I.geste then return end
	local l = I.lignes[I.sel]
	if not l or not S.De(I.menu) then return S.FermerMenu() end
	S.Demander(l[1], I.menu)
	if l[3] then
		I.geste = { t = RealTime(), duree = l[3] }
	else
		S.JouerUI(S.Son.clic)
		S.FermerMenu(true)
	end
end

local function dessinerMenu(x, y)
	local lignes = I.lignes
	if not lignes then return end
	local ouvert = I.menu ~= nil
	local t = RealTime()
	local pas = 31 * k
	local haut = y - pas * (#lignes - 1) / 2
	for i, l in ipairs(lignes) do
		local f
		if ouvert then f = math.Clamp((t - I.t0 - (i - 1) * 0.024) / 0.2, 0, 1) f = 1 - (1 - f) ^ 3
		else f = 1 - math.Clamp((t - (I.fin or 0)) / 0.12, 0, 1) end
		local choisi = i == I.sel
		local a = 255 * f * (choisi and 1 or (I.geste and 0 or 0.82))
		if I.gesteVu and not choisi and not ouvert then a = 0 end
		local ly = haut + (i - 1) * pas
		local lx = x + 29 * k + (1 - f) * -7 * k
		if a > 1 then ecrire(l[2], lx, ly, a, choisi) end
		local v = fondu("sel" .. i, choisi and ouvert)
		if v > 0.02 then touche(nomTouche("+use", "E"), x - (1 - v) * 3 * k, ly, 255 * v * f, 0.6 + 0.4 * v) end
		if choisi and I.geste then
			trait(math.floor(lx), math.floor(ly + 14 * k), S.Largeur(l[2], true), (t - I.geste.t) / I.geste.duree, 255)
		end
	end
	if not ouvert and t - (I.fin or 0) > 0.14 then I.lignes, I.gesteVu = nil, nil end
end




local function ligne(cle, oui, x, y, lettre, texte, progres)
	local v = fondu(cle, oui)
	if v <= 0.01 then return end
	if oui then I.anim[cle .. "_t"], I.anim[cle .. "_l"] = texte, lettre end
	texte, lettre = I.anim[cle .. "_t"] or texte, I.anim[cle .. "_l"] or lettre
	if not texte then return end
	x = x - (1 - v) * 6 * k
	local d = 0
	if lettre then d = touche(lettre, x, y, 255 * v) + 9 * k end
	ecrire(texte, x + d, y, 255 * v)
	if progres and oui then trait(math.floor(x + d), math.floor(y + 13 * k), S.Largeur(texte), progres, 255 * v) end
end

local function peindre()
	local p = LocalPlayer()
	if not IsValid(p) then return end
	local w = p:GetActiveWeapon()
	local tient = IsValid(w) and w:GetClass() == S.Arme
	local mot = S.Mots.texte and RealTime() - S.Mots.t < 2.2
	if not tient and next(S.Lies) == nil and not mot and not I.lignes and not I.vif then return end
	if hook.Run("HUDShouldDraw", "KvnSerflex") == false then return end
	local cx, cy = ScrW() / 2, ScrH() / 2
	regarder(p)


	if I.menu then
		local o = I.menu
		if not (IsValid(o) and S.De(o) and S.Gere(p, o)) or not p:Alive() or p:InVehicle() then S.FermerMenu()
		elseif I.geste and RealTime() - I.geste.t > I.geste.duree + 0.05 then
			I.gesteVu = true
			S.FermerMenu(true)
		elseif not enVue(p, o) then
			I.perdu = I.perdu or RealTime()
			if RealTime() - I.perdu > 0.6 then S.FermerMenu() end
		else I.perdu = nil end
	end
	local cible = tient and w.GetCible and w:GetCible() or nil
	local lie = IsValid(cible)

	local E, R = nomTouche("+use", "E"), nomTouche("+reload", "R")
	local lui = I.menu or (lie and cible) or I.otage
	local l = 0
	for _, t in ipairs(I.lignes and { "Enlever le bandeau" } or lie and { "Ligoter" } or { "Couper le lien", "Inspecter" }) do l = math.max(l, S.Largeur(t, true) + 29 * k) end
	I.place = I.place or {}
	local x, y = S.ACote(lui, l, I.place)
	x, y = x or cx + 44 * k, y or cy
	if I.lignes then dessinerMenu(x, y) end

	local libre = not I.menu and not I.lignes and not (S.FenetreOuverte and S.FenetreOuverte())


	ligne("lier", lie, x, y, nil, "Ligoter", lie and (CurTime() - w:GetDebut()) / C.DureeLier or nil)


	local aide = libre and not lie and I.otage ~= nil and I.gere and not I.servi[I.otage:UserID()] and not S.Occupe(p, I.otage)
	ligne("aide1", aide, x, y - 15 * k, E, "Menu")
	ligne("aide2", aide, x, y + 15 * k, R, "Inspecter")


	local ami = libre and I.otage ~= nil and not I.gere and not S.De(p)
	if I.amiT and not (ami and I.amiDe == I.otage) then S.AmiLacher() end
	local duree = S.Agent(p) and C.DureePolice or C.DureeAmi
	ligne("ami", ami, x, y, E, S.Agent(p) and "Couper le lien" or "Détacher", I.amiT and (RealTime() - I.amiT) / duree or nil)


	ligne("mur", libre and I.mur ~= nil, cx + 36 * k, cy, E, "Accrocher ici")
	local D = nomTouche("+attack2", "MOUSE2")
	if D == "MOUSE2" then D = "CLIC DROIT" end
	ligne("monter", libre and I.vehicule ~= nil, cx + 36 * k, I.otage and cy + 34 * k or cy, D, "Faire monter")
	ligne("descendre", libre and I.descendre ~= nil, cx + 36 * k, cy, D, "Faire descendre")


	local vm = fondu("mot", mot)
	if vm > 0.01 and S.Mots.texte then
		ecrire(S.Mots.texte, cx - S.Largeur(S.Mots.texte) / 2, cy + 148 * k, 255 * vm)
	end
	I.vif = false
	for cle, v in pairs(I.anim) do
		if isnumber(v) and v > 0.01 and v <= 1 then I.vif = true break end
	end
end
hook.Add("HUDPaint", "KvnSerflex", function()
	local ok, err = pcall(peindre)
	if not ok and not I.erreur then
		I.erreur = true
		ErrorNoHalt("[Kaven Serflex] texte : " .. tostring(err) .. "\n")
	end
end)



function S.AmiLacher()
	if not I.amiT then return end
	I.amiT, I.amiDe = nil, nil
	S.Demander(A.AMI_FIN)
end

hook.Add("Think", "KvnSerflex_Ami", function()
	if not I.amiT then return end
	local t = input.LookupBinding("+use")
	local code = t and input.GetKeyCode(t) or KEY_E
	if not input.IsButtonDown(code) or not IsValid(I.amiDe) or not S.De(I.amiDe) then S.AmiLacher() end
end)




hook.Add("PlayerBindPress", "KvnSerflex", function(p, bind, presse)
	if not presse or next(S.Lies) == nil then return end
	if S.FenetreOuverte and S.FenetreOuverte() then return end
	bind = string.lower(bind)
	if S.De(p) then
		if string.find(bind, "+jump", 1, true) and S.EssaiOtage then S.EssaiOtage() return true end
		return
	end
	if I.menu then
		if string.find(bind, "invnext", 1, true) then choisir(1) return true end
		if string.find(bind, "invprev", 1, true) then choisir(-1) return true end
		if string.find(bind, "+use", 1, true) then valider() return true end
		if string.find(bind, "+attack2", 1, true) then S.FermerMenu() return true end
		if string.find(bind, "+attack", 1, true) and not armeAFeu(p) then valider() return true end
	end

	if string.find(bind, "+attack2", 1, true) then
		I.lu = 0
		regarder(p)
		if I.vehicule or I.descendre then
			if not S.Occupe(p) then S.Demander(A.VEHICULE) end
			return true
		end
		return
	end
	if string.find(bind, "+use", 1, true) then
		I.lu = 0
		regarder(p)
		if I.otage then
			if I.gere then S.OuvrirMenu(I.otage)
			elseif not I.amiT then
				I.amiT, I.amiDe = RealTime(), I.otage
				S.Demander(A.AMI, I.otage)
			end
			return true
		end
		if I.mur then
			S.Demander(A.ACCROCHER)
			return true
		end
	elseif string.find(bind, "+reload", 1, true) then
		I.lu = 0
		regarder(p)
		if I.otage and I.gere then
			S.FermerMenu(true)
			I.servi[I.otage:UserID()] = true
			S.Demander(A.INSPECTER, I.otage)
			return true
		end
	end
end)


hook.Add("OnPauseMenuShow", "KvnSerflex", function()
	if S.FenetreOuverte and S.FenetreOuverte() then S.FermerFenetre() return false end
	if I.menu then S.FermerMenu() return false end
end)


function S.Change(id, e, avant)
	if not e or not avant then I.servi[id] = nil end
	if I.menu and I.menu:IsValid() and I.menu:UserID() == id then
		if not e then S.FermerMenu() elseif not I.geste then I.lignes = actes(I.menu) end
	end
	if S.FenetreChange then S.FenetreChange(id, e) end
	if S.OtageChange then S.OtageChange(id, e) end
end

