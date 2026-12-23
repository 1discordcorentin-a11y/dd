-- oink.industries
-- lua source: addons/kvn_chat/lua/kvn_chat/cl_fenetre.lua











local K = KvnChat
local D, C, E, L = K.D, K.C, K.Emojis, K.Lignes
local MSG = K.Messages
local OP = K.OP
K.Fenetre = K.Fenetre or {}
local F = K.Fenetre

if IsValid(F.P) then F.P:Remove() end
F.P = nil

local P, saisie
local equipe = false
local ouverture = 0
local defil, defilVise = 0, 0
local nonLus = 0
local cibles = { n = 0 }
local zones = { n = 0 }
local survolZone, survolCible = nil, nil
local glisser = nil
local info = nil
local suggestions, iSugg = {}, 1
local rappels, iRappel = {}, 0
local completion = nil
local nbJoueurs, enVille = -1, ""
local SURLIGNE = Color(34, 201, 190, 120)



local function zone(x, y, w, h, id, action, curseur)
	local n = zones.n + 1
	zones.n = n
	local z = zones[n]
	if not z then z = {} zones[n] = z end
	z[1], z[2], z[3], z[4], z[5], z[6], z[7] = x, y, w, h, id, action, curseur
end

local function dedans(mx, my, x, y, w, h)
	return mx >= x and my >= y and mx < x + w and my < y + h
end

function F.Info(texte)
	info = { texte = texte, t = RealTime() }
end



local dernierEchap = 0
function F.Echap()
	if RealTime() - dernierEchap < 0.25 then return end
	dernierEchap = RealTime()
	if K.Choix and K.Choix.Ouvert() then K.Choix.Fermer() else K.Fermer() end
end



local ecoute = { t = 0, texte = "", c = C.CraieFaible }
local function quiEntend()
	local cfg = (GAMEMODE or GM or {}).Config or {}
	local t = string.lower(IsValid(saisie) and saisie:GetValue() or "")
	if equipe or string.find(t, "^/g ") then return "ton groupe t'entend", C.LagonClair end
	if string.find(t, "^//") or string.find(t, "^/ooc") or string.find(t, "^/advert") or string.find(t, "^/broadcast") then
		return "tout le monde t'entend", C.LagonClair
	end
	if string.find(t, "^/pm ") then return "message privé", C.LagonClair end
	local d = cfg.talkDistance or 250
	if string.find(t, "^/w ") then d = cfg.whisperDistance or 90
	elseif string.find(t, "^/y ") then d = cfg.yellDistance or 550
	elseif string.find(t, "^/me ") then d = cfg.meDistance or 250
	elseif string.find(t, "^/") then return "", C.CraieFaible end
	local moi = LocalPlayer()
	if not IsValid(moi) then return "", C.CraieFaible end
	local p0, n = moi:GetShootPos(), 0
	for _, p in player.Iterator() do
		if p ~= moi and not p:GetNoDraw() and not (p:GetMoveType() == MOVETYPE_NOCLIP and not p:InVehicle()) and p:GetShootPos():DistToSqr(p0) <= d * d and hook.Run("chatHideRecipient", p) ~= true then
			n = n + 1
		end
	end
	if n == 0 then return "personne ne t'entend", C.Corail end
	return n == 1 and "1 joueur t'entend" or (n .. " joueurs t'entendent"), C.LagonClair
end


local B = {}
local function barre(g)
	local k = D.k
	local b = B
	b.x = g.x + g.marge - math.Round(5 * k)
	b.w = g.w - 2 * (g.marge - math.Round(5 * k))
	b.h = g.saisie
	b.y = g.y + g.h - g.pied - b.h
	b.puce = math.Round(24 * k)
	local police = D.Police("bouton")
	b.canal = equipe and "Équipe" or "Tous"
	b.cw = D.Largeur(b.canal, police) + math.Round(20 * k)
	b.cx, b.cy = b.x + math.Round(7 * k), b.y + math.floor((b.h - b.puce) / 2)
	local droite = b.x + b.w - math.Round(8 * k)
	b.gx, b.gw = nil, nil
	if K.PeutGif(LocalPlayer()) then
		b.gw = math.Round(36 * k)
		b.gx = droite - b.gw
		droite = b.gx - math.Round(6 * k)
	end
	b.ew = b.puce
	b.ex = droite - b.ew
	droite = b.ex - math.Round(8 * k)
	b.sx = b.cx + b.cw + math.Round(9 * k)
	b.sw = droite - b.sx
	return b
end



local function ajouterRappel(texte)
	if rappels[1] ~= texte then table.insert(rappels, 1, texte) end
	while #rappels > K.Config.Rappels do table.remove(rappels) end
	iRappel = 0
end

local dernierEnvoi = 0
local function partir(texte)
	texte = K.Nettoyer(texte)
	if texte == "" then return end
	if RealTime() - dernierEnvoi < K.Config.Ecart then return end
	dernierEnvoi = RealTime()
	net.Start("kvn_chat")
	net.WriteUInt(OP.ENVOYER, 4)
	net.WriteBool(equipe)
	net.WriteString(texte)
	net.SendToServer()
end



function F.Envoyer()
	if not IsValid(saisie) then return end
	if #suggestions > 0 and suggestions[iSugg] then return F.InsererSuggestion() end
	local texte = string.Trim(saisie:GetValue())
	if texte == "" then return K.Fermer() end
	local gif = K.Gif.Lire(texte)
	if gif then
		if not K.PeutGif(LocalPlayer()) then
			F.Info("Les GIF sont réservés à la carte Black.")
			return
		end
		K.Choix.GifUtilise(gif)
	end
	ajouterRappel(texte)
	partir(texte)
	K.Fermer()
end


function F.EnvoyerGif(code)
	local jeton = K.Gif.Jeton(code)
	local texte = IsValid(saisie) and string.Trim(saisie:GetValue()) or ""

	if K.Gif.Lire(texte) then texte = "" end
	texte = string.Trim(K.Couper(texte, K.Config.Longueur - #jeton - 1))
	partir((texte ~= "" and (texte .. " ") or "") .. jeton)
	K.Fermer()
end




local function motEnCours()
	local v = saisie:GetValue()
	local avant, mot = string.match(v, "^(.-)(%S*)$")
	return avant or "", mot or ""
end

local function poserTexte(t)
	saisie:SetText(t)
	saisie:SetCaretPos(utf8.len(t) or #t)
	saisie:OnChange()
end

local function majSuggestions()
	suggestions, iSugg = {}, 1
	local _, mot = motEnCours()
	local q = string.match(mot, "^:([%w_%+%-]+)$")
	if q and #q >= 2 then
		local r = E.Chercher(q)
		for i = 1, math.min(8, #r) do suggestions[i] = r[i] end
	end
end

function F.InsererSuggestion(nom)
	nom = nom or suggestions[iSugg]
	if not nom then return end
	local avant = motEnCours()
	poserTexte(avant .. ":" .. nom .. ": ")
	E.Utilise(nom)
	suggestions, iSugg = {}, 1
end


function F.Completer()
	if #suggestions > 0 then return F.InsererSuggestion() end
	local avant, mot = motEnCours()
	if completion and completion.texte == saisie:GetValue() then
		completion.i = completion.i % #completion.noms + 1
		local t = completion.avant .. completion.noms[completion.i] .. " "

		completion.texte = t
		poserTexte(t)
		return
	end
	if mot == "" then return end
	local q = string.lower(mot)
	local noms = {}


	for _, p in player.Iterator() do
		if not p:IsBot() then
			local n = p:Nick()
			if string.sub(string.lower(n), 1, #q) == q then noms[#noms + 1] = n end
		end
	end
	if #noms == 0 then return end
	table.sort(noms)
	local t = avant .. noms[1] .. " "
	completion = { avant = avant, noms = noms, i = 1, texte = t }
	poserTexte(t)
end

function F.Rappel(sens)
	if #rappels == 0 then return end
	iRappel = math.Clamp(iRappel + sens, 0, #rappels)
	poserTexte(iRappel == 0 and "" or rappels[iRappel])
end


function F.Inserer(t)
	if not IsValid(saisie) then return end
	local v = saisie:GetValue()
	if v ~= "" and not string.find(v, "%s$") then v = v .. " " end
	if #v + #t > K.Config.Longueur then return end
	poserTexte(v .. t)
	saisie:RequestFocus()
end

function F.Saisie() return saisie end


function F.Barre() return barre(K.Geometrie()) end



local function hauteurTotale(g)
	local h = 0
	for i = 1, #MSG do h = h + L.Mise(MSG[i], g.mw).h end
	return h
end

local function defiler(delta)
	local g = K.Geometrie()
	defilVise = math.Clamp(defilVise + delta, 0, math.max(0, hauteurTotale(g) - g.mh))
	if defilVise <= 1 then nonLus = 0 end
end

function F.Nouveau(m, mise, repete)
	if not F.Ouverte() or repete then return end
	if defilVise > 1 then
		defilVise, defil = defilVise + mise.h, defil + mise.h
		nonLus = nonLus + 1
	end
end



local function peindre(_, sw, sh)
	local g = K.Geometrie()
	local k = D.k
	local maintenant = RealTime()
	local a = math.min(1, (maintenant - ouverture) / 0.12)
	local montee = math.Round((1 - a) * 6 * k)
	zones.n = 0
	local x, y, w, h = g.x, g.y + montee, g.w, g.h
	local r = math.Round(16 * k)



	D.Ombre(x, y, w, h, math.Round(22 * k), 0.38 * a)
	D.Boite(x, y, w, h, r, C.LagonClair, 0.13 * a)
	D.Boite(x + 1, y + 1, w - 2, h - 2, r - 1, C.Encre, 0.86 * a)


	local titre = D.Police("titre")
	surface.SetFont(titre)
	local tw, tth = surface.GetTextSize("KAVEN")
	local ty = y + math.floor((g.entete - tth) / 2) + math.Round(2 * k)
	D.Texte("KAVEN", titre, x + g.marge, ty, C.Craie, 0.92 * a, false)
	local petit = D.Police("petit")
	local nb = player.GetCount()
	if nb ~= nbJoueurs then nbJoueurs, enVille = nb, nb .. " en ville" end
	local en = enVille
	D.Texte(en, petit, x + g.marge + tw + math.Round(9 * k), y + math.floor((g.entete - D.M.petitCellule) / 2) + math.Round(2 * k), C.CraieFaible, a, false)
	local ir = math.Round(17 * k)
	local gx, gy = x + w - g.marge - ir, y + math.floor((g.entete - ir) / 2) + math.Round(1 * k)
	if ecoute.texte ~= "" then
		local ew = D.Largeur(ecoute.texte, petit)
		D.Texte(ecoute.texte, petit, gx - math.Round(12 * k) - ew, y + math.floor((g.entete - D.M.petitCellule) / 2) + math.Round(2 * k), ecoute.c, 0.9 * a, false)
	end
	local mat = D.Image("i_reglages")
	if mat then
		local sur = survolZone == "reglages" or (K.Choix and K.Choix.Ouvert() == "reglages")
		surface.SetMaterial(mat)
		surface.SetDrawColor(C.Craie.r, C.Craie.g, C.Craie.b, (sur and 235 or 130) * a)
		surface.DrawTexturedRect(gx, gy, ir, ir)
	end
	zone(gx - 6, gy - 6, ir + 12, ir + 12, "reglages", function() K.Choix.Basculer("reglages") end, "hand")

	zone(x + w - math.Round(10 * k), y, math.Round(10 * k), math.Round(10 * k), "taille", nil, "sizenesw")
	zone(x, y, w, g.entete, "deplacer", nil, "sizeall")
	surface.SetDrawColor(C.LagonClair.r, C.LagonClair.g, C.LagonClair.b, 18 * a)
	surface.DrawRect(x + g.marge, y + g.entete - 1, w - 2 * g.marge, 1)


	defil = defil + (defilVise - defil) * math.min(1, FrameTime() * 18)
	if math.abs(defilVise - defil) < 0.5 then defil = defilVise end
	cibles.n = 0
	local my = g.my + montee
	render.SetScissorRect(g.mx - math.Round(10 * k), my, g.mx + g.mw + 2, my + g.mh, true)
	local bas = my + g.mh + math.Round(defil) + (defil == 0 and K.Glissement(maintenant) or 0)
	local yy = bas
	for i = #MSG, 1, -1 do
		local m = MSG[i]
		local mise = L.Mise(m, g.mw)
		yy = yy - mise.h
		if yy + mise.h < my then break end
		if yy <= my + g.mh then
			L.Dessiner(m, g.mx, yy, a, false, my, my + g.mh, cibles)

			local n = cibles.n + 1
			cibles.n = n
			local c = cibles[n]
			if not c then c = {} cibles[n] = c end
			c[1], c[2], c[3], c[4], c[5], c[6] = g.mx, yy, g.mw, mise.h, false, m
		end
	end
	render.SetScissorRect(0, 0, 0, 0, false)


	if nonLus > 0 and defilVise > 1 then
		local police = D.Police("bouton")
		local t = nonLus == 1 and "1 nouveau message" or (nonLus .. " nouveaux messages")
		local pw = D.Largeur(t, police) + math.Round(40 * k)
		local ph = math.Round(24 * k)
		local px, py = g.mx + math.floor((g.mw - pw) / 2), my + g.mh - ph - math.Round(6 * k)
		local sur = survolZone == "bas"
		D.Boite(px, py, pw, ph, ph / 2, C.Nuit, 0.92 * a)
		D.Boite(px, py, pw, ph, ph / 2, C.Lagon, (sur and 0.32 or 0.2) * a)
		D.Texte(t, police, px + math.Round(14 * k), py + math.floor((ph - D.M.petitCellule) / 2), C.Craie, a, false)
		local ch = D.Image("i_chevron")
		if ch then
			local s = math.Round(12 * k)
			surface.SetMaterial(ch)
			surface.SetDrawColor(C.Craie.r, C.Craie.g, C.Craie.b, 220 * a)
			surface.DrawTexturedRect(px + pw - s - math.Round(12 * k), py + math.floor((ph - s) / 2), s, s)
		end
		zone(px, py, pw, ph, "bas", function() defilVise, nonLus = 0, 0 end, "hand")
	end


	local b = barre(g)
	local by = b.y + montee
	local actif = IsValid(saisie) and saisie:HasFocus()
	D.Boite(b.x, by, b.w, b.h, math.Round(12 * k), C.LagonClair, (actif and 0.34 or 0.12) * a)
	D.Boite(b.x + 1, by + 1, b.w - 2, b.h - 2, math.Round(12 * k) - 1, C.Nuit, 0.86 * a)

	local police = D.Police("bouton")
	local sur = survolZone == "canal"
	D.Boite(b.cx, b.cy + montee, b.cw, b.puce, b.puce / 2, equipe and C.Lagon or C.LagonClair, ((equipe and 0.3 or 0.1) + (sur and 0.08 or 0)) * a)
	D.Texte(b.canal, police, b.cx + math.Round(10 * k), b.cy + montee + math.floor((b.puce - D.M.petitCellule) / 2), equipe and C.LagonClair or C.CraieDouce, a, false)
	zone(b.cx, b.cy, b.cw, b.puce, "canal", function()
		equipe = not equipe
		saisie:RequestFocus()
	end, "hand")

	local ie = D.Image("i_emoji")
	local eSur = survolZone == "emojis" or (K.Choix and K.Choix.Ouvert() == "emojis")
	if ie then
		local s = math.Round(19 * k)
		surface.SetMaterial(ie)
		surface.SetDrawColor(C.Craie.r, C.Craie.g, C.Craie.b, (eSur and 240 or 140) * a)
		surface.DrawTexturedRect(b.ex + math.floor((b.ew - s) / 2), by + math.floor((b.h - s) / 2), s, s)
	end
	zone(b.ex, b.y, b.ew, b.h, "emojis", function() K.Choix.Basculer("emojis") end, "hand")

	if b.gx then
		local gSur = survolZone == "gifs" or (K.Choix and K.Choix.Ouvert() == "gifs")
		local gh = b.puce - math.Round(4 * k)
		local gyy = by + math.floor((b.h - gh) / 2)
		D.Boite(b.gx, gyy, b.gw, gh, math.Round(7 * k), C.Iris[4], (gSur and 0.3 or 0.16) * a)
		local tg = "GIF"
		local wg = D.Largeur(tg, police)
		local xg = b.gx + math.floor((b.gw - wg) / 2)
		local yg = gyy + math.floor((gh - D.M.petitCellule) / 2)
		surface.SetFont(police)
		local dx = 0
		for i = 1, 3 do
			local ch = string.sub(tg, i, i)
			local rr, gg, bb = D.Irise(i, K.Reglages.effets:GetBool() and maintenant or 0)
			surface.SetTextColor(rr, gg, bb, 255 * a)
			surface.SetTextPos(xg + dx, yg)
			surface.DrawText(ch)
			dx = dx + D.Largeur(ch, police)
		end
		zone(b.gx, b.y, b.gw, b.h, "gifs", function() K.Choix.Basculer("gifs") end, "hand")
	end

	if IsValid(saisie) then
		local n = #saisie:GetValue()
		if n > K.Config.Longueur - 26 then
			local t = n .. "/" .. K.Config.Longueur
			local pp = D.Police("petit")
			D.Texte(t, pp, b.sx + b.sw - D.Largeur(t, pp), by - math.Round(17 * k), n >= K.Config.Longueur and C.Corail or C.CraieFaible, a, false)
		end
	end


	local hautBarre = by - math.Round(6 * k)
	if #suggestions > 0 then
		local s = math.Round(24 * k)
		local pad = math.Round(6 * k)
		local nom = suggestions[iSugg]
		local pp = D.Police("petit")
		local libelle = ":" .. nom .. ":"
		local lw = D.Largeur(libelle, pp)
		local bw = #suggestions * (s + pad) + pad + lw + math.Round(12 * k)
		local bh = s + 2 * pad
		local bx, byy = b.x, hautBarre - bh
		D.Boite(bx, byy, bw, bh, math.Round(10 * k), C.Nuit, 0.94 * a)
		D.Boite(bx, byy, bw, bh, math.Round(10 * k), C.LagonClair, 0.06 * a)
		for i, n in ipairs(suggestions) do
			local ex = bx + pad + (i - 1) * (s + pad)
			if i == iSugg then D.Boite(ex - 3, byy + pad - 3, s + 6, s + 6, math.Round(7 * k), C.Lagon, 0.28 * a) end
			local mm = E.Materiau(n)
			if mm then
				surface.SetMaterial(mm)
				surface.SetDrawColor(255, 255, 255, 255 * a)
				surface.DrawTexturedRect(ex, byy + pad, s, s)
			end
			zone(ex - 3, byy + pad - 3, s + 6, s + 6, "sugg" .. i, function() F.InsererSuggestion(n) end, "hand")
		end
		D.Texte(libelle, pp, bx + pad + #suggestions * (s + pad) + math.Round(4 * k), byy + math.floor((bh - D.M.petitCellule) / 2), C.CraieDouce, a, false)
		hautBarre = byy - math.Round(6 * k)
	end
	if info then
		local age = maintenant - info.t
		if age > 4 then
			info = nil
		else
			local pp = D.Police("petit")
			local ia = math.min(1, (4 - age) / 0.4) * a
			local iw = D.Largeur(info.texte, pp) + math.Round(22 * k)
			local ih = math.Round(24 * k)
			local ix, iy = b.x, hautBarre - ih
			D.Boite(ix, iy, iw, ih, ih / 2, C.Nuit, 0.94 * ia)
			D.Boite(ix, iy, iw, ih, ih / 2, C.Or, 0.12 * ia)
			D.Texte(info.texte, pp, ix + math.Round(11 * k), iy + math.floor((ih - D.M.petitCellule) / 2), C.Or, ia, false)
		end
	end
end



local function cibleSous(mx, my)

	for i = 1, cibles.n do
		local c = cibles[i]
		if c[5] and dedans(mx, my, c[1], c[2], c[3], c[4]) then return c end
	end
	for i = 1, cibles.n do
		local c = cibles[i]
		if not c[5] and dedans(mx, my, c[1], c[2], c[3], c[4]) then return c end
	end
	return nil
end

local function zoneSous(mx, my)
	for i = 1, zones.n do
		local z = zones[i]
		if dedans(mx, my, z[1], z[2], z[3], z[4]) then return z end
	end
	return nil
end

local function penser(self)
	local mx, my = gui.MousePos()
	local g = K.Geometrie()






	if IsValid(saisie) then
		if saisie.gen ~= D.Gen then
			saisie.gen = D.Gen
			saisie:SetFont(D.Police("texte"))
		end
		local b = barre(g)
		local hh = D.M.cellule + math.Round(8 * D.k)
		local montee = math.Round((1 - math.min(1, (RealTime() - ouverture) / 0.12)) * 6 * D.k)
		local sx, sy, sw2 = b.sx, b.y + montee + math.floor((b.h - hh) / 2), math.max(20, b.sw)
		local x0, y0, w0, h0 = saisie:GetBounds()
		if x0 ~= sx or y0 ~= sy or w0 ~= sw2 or h0 ~= hh then
			saisie:SetPos(sx, sy)
			saisie:SetSize(sw2, hh)
		end
	end
	if glisser then
		if not input.IsMouseDown(MOUSE_LEFT) then
			glisser = nil
		elseif glisser.mode == "deplacer" then
			local nx = math.Clamp(glisser.x + (mx - glisser.mx), 0, ScrW() - g.w)
			local nb = math.Clamp(glisser.bas + (my - glisser.my), g.h, ScrH())
			K.Reglages.x:SetFloat(nx / ScrW())
			K.Reglages.bas:SetFloat(nb / ScrH())
		else
			local nw = math.Clamp(glisser.w + (mx - glisser.mx), math.Round(340 * D.k), ScrW() * 0.6)
			local nh = math.Clamp(glisser.h - (my - glisser.my), math.Round(190 * D.k), ScrH() * 0.8)
			K.Reglages.l:SetFloat(nw / ScrW())
			K.Reglages.h:SetFloat(nh / ScrH())
			defilVise, defil = 0, 0
		end
	end
	local z = zoneSous(mx, my)
	survolZone = z and z[5] or nil
	local c = (not z) and cibleSous(mx, my) or nil
	L.Survol = c and c[5] or nil
	survolCible = c
	local curseur = "arrow"
	if glisser then curseur = glisser.mode == "deplacer" and "sizeall" or "sizenesw"
	elseif z and z[7] then curseur = z[7]
	elseif c and c[5] and (c[5].fx == "lien" or c[5].joueur) then curseur = "hand" end
	if self.curseur ~= curseur then self:SetCursor(curseur) self.curseur = curseur end
	if RealTime() - ecoute.t > 0.25 then
		ecoute.t = RealTime()
		ecoute.texte, ecoute.c = quiEntend()
	end

	local a = math.min(1, (RealTime() - ouverture) / 0.12)
	if a < 1 then self:SetAlpha(255 * a) elseif self:GetAlpha() ~= 255 then self:SetAlpha(255) end
end


local function menuMessage(m, el)
	local options = {}
	options[#options + 1] = { "Copier le message", function() SetClipboardText(m.brut or "") end }
	if m.nom then options[#options + 1] = { "Copier le pseudo", function() SetClipboardText(IsValid(m.joueur) and m.joueur:Nick() or m.nom) end } end
	if m.sid then
		options[#options + 1] = { "Voir le profil Steam", function() gui.OpenURL("https://steamcommunity.com/profiles/" .. m.sid) end }
	end
	local gif = el and el.k == "g" and el or nil
	if not gif then
		for _, p in ipairs(m.pieces) do
			if p.k == "g" then gif = p break end
		end
	end
	if gif and K.PeutGif(LocalPlayer()) then
		local fav = K.Choix.EstFavori(gif.code)
		options[#options + 1] = { fav and "Retirer des favoris" or "Ajouter le GIF aux favoris", function() K.Choix.BasculerFavori(gif.code) end }
	end
	K.Choix.Menu(options)
end

local function presser(self, code)
	local mx, my = gui.MousePos()
	local z = zoneSous(mx, my)
	local ouvert = K.Choix and K.Choix.Ouvert()
	if ouvert then
		K.Choix.Fermer()
		if z and z[5] == ouvert then return end
	end
	if code == MOUSE_LEFT and z then
		if z[5] == "deplacer" or z[5] == "taille" then
			local g = K.Geometrie()
			glisser = { mode = z[5], mx = mx, my = my, x = g.x, bas = g.y + g.h, w = g.w, h = g.h }
			return
		end
		if z[6] then z[6]() end
		return
	end
	local c = survolCible
	if code == MOUSE_LEFT and c and c[5] then
		local el = c[5]
		if el.fx == "lien" and el.url then gui.OpenURL(el.url) return end
		if el.joueur and IsValid(el.joueur) then F.Inserer(el.joueur:Nick() .. " ") return end
	elseif code == MOUSE_RIGHT and c then
		return menuMessage(c[6], c[5] or nil)
	end
	if IsValid(saisie) then saisie:RequestFocus() end
end



local function creer()
	if IsValid(P) then return end
	P = vgui.Create("EditablePanel")
	F.P = P
	P:SetSize(ScrW(), ScrH())
	P:SetPos(0, 0)
	P:SetVisible(false)
	P.Paint = peindre
	P.Think = penser
	P.OnMousePressed = presser
	P.OnMouseWheeled = function(_, delta)
		local mx, my = gui.MousePos()
		if K.Choix and K.Choix.Molette(mx, my, delta) then return end
		defiler(delta * D.M.ligne * 3)
	end

	saisie = vgui.Create("DTextEntry", P)
	saisie:SetFont(D.Police("texte"))
	saisie.gen = D.Gen
	saisie:SetDrawLanguageID(false)
	saisie:SetUpdateOnType(true)
	saisie:SetHistoryEnabled(false)
	saisie:SetMultiline(false)
	saisie:SetEnterAllowed(true)
	saisie.Paint = function(s, w, h)
		if s:GetValue() == "" then
			surface.SetFont(D.Police("texte"))
			local _, th = surface.GetTextSize("Ég")
			surface.SetTextColor(C.CraieFaible.r, C.CraieFaible.g, C.CraieFaible.b, 150)
			surface.SetTextPos(3, math.floor((h - th) / 2))
			surface.DrawText(equipe and "Écris à ton équipe…" or "Écris à la ville…")
		end
		s:DrawTextEntryText(C.Craie, SURLIGNE, C.LagonClair)
	end
	saisie.AllowInput = function(s, ch)

		return #s:GetValue() + #ch > K.Config.Longueur
	end
	saisie.OnChange = function(s)
		local v = s:GetValue()
		if #v > K.Config.Longueur then
			v = K.Couper(v, K.Config.Longueur)
			s:SetText(v)
			s:SetCaretPos(utf8.len(v) or #v)
		end
		majSuggestions()
		if completion and completion.texte ~= v then completion = nil end
		hook.Run("ChatTextChanged", v)
	end
	saisie.OnKeyCodeTyped = function(s, code)
		if code == KEY_ENTER or code == KEY_PAD_ENTER then F.Envoyer() return true end
		if code == KEY_ESCAPE then F.Echap() return true end
		if code == KEY_TAB then F.Completer() return true end
		if code == KEY_UP then
			if #suggestions > 0 then iSugg = (iSugg - 2) % #suggestions + 1 else F.Rappel(1) end
			return true
		end
		if code == KEY_DOWN then
			if #suggestions > 0 then iSugg = iSugg % #suggestions + 1 else F.Rappel(-1) end
			return true
		end
		if code == KEY_PAGEUP then defiler(K.Geometrie().mh * 0.8) return true end
		if code == KEY_PAGEDOWN then defiler(-K.Geometrie().mh * 0.8) return true end
	end
end

function F.Ouverte()
	return IsValid(P) and P:IsVisible()
end

function F.Ouvrir(eq)
	creer()
	equipe = eq == true
	ouverture = RealTime()
	defil, defilVise, nonLus = 0, 0, 0
	glisser, info, completion = nil, nil, nil
	suggestions, iSugg, iRappel = {}, 1, 0
	P:SetSize(ScrW(), ScrH())
	P:SetAlpha(0)
	P:SetVisible(true)
	P:MakePopup()
	P:SetKeyboardInputEnabled(true)
	saisie:SetText("")
	saisie:RequestFocus()
end

function F.Fermer()
	if not IsValid(P) then return end
	if K.Choix then K.Choix.Fermer() end
	saisie:SetText("")
	hook.Run("ChatTextChanged", "")
	P:SetVisible(false)
	P:SetMouseInputEnabled(false)
	P:SetKeyboardInputEnabled(false)
	L.Survol = nil
	glisser = nil
end


hook.Add("OnPauseMenuShow", "kvn_chat", function()
	if F.Ouverte() then
		F.Echap()
		return false
	end
end)

hook.Add("OnScreenSizeChanged", "kvn_chat_fenetre", function()
	if IsValid(P) then P:SetSize(ScrW(), ScrH()) end
end)

