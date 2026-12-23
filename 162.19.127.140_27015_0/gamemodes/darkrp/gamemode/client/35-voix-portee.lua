-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/35-voix-portee.lua








































local C = KAVEN.Charte
local I = KAVEN.Interface

KAVEN.VoixPortee = KAVEN.VoixPortee or {}
local VP = KAVEN.VoixPortee

local NOMS_MAX = 5
local RELEVE = 0.25
local MEGAPHONE = 1500


local LOGO_R, LOGO_MARGE, LOGO_HALO = 42, 32, 1.45
local SOUS_LOGO = 14
local PAD_X, PAD_Y = 14, 10
local LIGNE = 22
local L_MIN, L_MAX = 180, 320
local RAYON = 12
local GLISSE = 10

local P_TITRE, P_NOM, P_PETIT = "Kaven.Minuscule", "Kaven.Petit", "Kaven.Minuscule"
local ECART_TITRE = 1.6


local FOND = Color(15, 42, 51, 214)
local CRAIE = { C.Craie.r, C.Craie.g, C.Craie.b }
local FAIBLE = { C.Craie.r, C.Craie.g, C.Craie.b, 158 }
local MARQUES = {
	radio = { texte = "RADIO", fond = Color(61, 139, 255, 70), a = 70, c = { 170, 214, 255 } },
	staff = { texte = "STAFF", fond = Color(255, 209, 102, 70), a = 70, c = { 255, 220, 140 } },
}

local ENTETES = {
	[1] = { nom = "CHUCHOTER", barres = 1, c = { 176, 160, 255 } },
	[2] = { nom = "PARLER", barres = 2, c = { C.TurquoiseClair.r, C.TurquoiseClair.g, C.TurquoiseClair.b } },
	[3] = { nom = "CRIER", barres = 3, c = { 255, 122, 89 } },
	megaphone = { nom = "MÉGAPHONE", barres = 3, c = { 255, 209, 102 } },
	baillon = { nom = "BÂILLONNÉ", barres = 0, c = { 240, 106, 90 } },
	ville = { nom = "TOUTE LA VILLE", barres = 3, c = { 255, 209, 102 } },
}
local BARRES_H = { 5, 8, 11 }

local drawhud = GetConVar("cl_drawhud")



local function couperDarkRP()
	if not (DarkRP and isfunction(DarkRP.addChatReceiver)) then return end
	DarkRP.addChatReceiver("speak", DarkRP.getPhrase and DarkRP.getPhrase("speak") or "parler", function() return nil end)
end
couperDarkRP()


hook.Add("InitPostEntity", "kaven_voix_portee", function() couperDarkRP() end)



local proches = {}

local memoire, suite = {}, {}
local dernierReleve = 0
local iterer = player.Iterator or function() return ipairs(player.GetAll()) end

local function plusProche(a, b) return a[2] < b[2] end


local function baillonne(moi)
	if not isfunction(moi.IsHandcuffed) then return false end
	local lie, lien = moi:IsHandcuffed()
	return lie and IsValid(lien) and isfunction(lien.GetIsGagged) and lien:GetIsGagged() == true
end

local function megaphone(moi)
	local arme = moi:GetActiveWeapon()
	return IsValid(arme) and arme:GetClass() == "dsr_megaphone" and isfunction(arme.GetTurnedOn) and arme:GetTurnedOn() == true
end

local function radio()
	local H = KvnPolice and KvnPolice.Hud
	if H and isfunction(H.RadioOuverte) and H.RadioOuverte() == true then return "tous les agents en service" end
	local Po = KvnPompiers
	if Po and isfunction(Po.RadioOuverte) and Po.RadioOuverte() == true then return "toute la caserne en service" end
	return nil
end



function VP.Releve()
	local moi = LocalPlayer()
	local r = { mode = "liste", noms = {}, autres = 0, radio = radio() }
	if not IsValid(moi) then return r end
	local G = GAMEMODE and GAMEMODE.Config or {}
	if moi:GetNW2Bool("kvn_voix_ville", false) then r.mode = "ville" return r end
	if baillonne(moi) then r.mode = "baillon" r.radio = nil return r end
	if G.voiceradius == false then r.mode = "tous" return r end

	local KV = KAVEN.Voix

	local portee, marge = KV.Portee(moi)
	local fin = portee + marge
	local murs = G.dynamicvoice ~= false
	local mega = megaphone(moi)
	r.megaphone = mega
	r.etat = KV.ModeDe(moi)
	local max = math.max(fin, mega and MEGAPHONE or 0)
	local portee2, fin2, max2 = portee * portee, fin * fin, max * max
	local pos = moi:GetPos()
	local oeil = moi:GetShootPos()
	local t = RealTime()

	if t - dernierReleve > 1 then memoire = {} end
	dernierReleve = t
	for k in pairs(suite) do suite[k] = nil end

	local n = 0
	for _, ply in iterer() do



		if ply ~= moi and not ply:IsBot() and not ply:IsDormant() and ply:Alive() and not ply:GetNoDraw()
			and ply:GetObserverMode() == OBS_MODE_NONE and not (ply:GetMoveType() == MOVETYPE_NOCLIP and not ply:InVehicle())
			and not (ply.sam_get_nwvar and ply:sam_get_nwvar("cloaked") == true) then
			local d2 = pos:DistToSqr(ply:GetPos())
			if d2 < max2 then
				local entend = mega
				local avant = memoire[ply]
				if not entend and (d2 < portee2 or (avant ~= nil and d2 < fin2)) then
					if not murs or not KV.Mur(oeil, ply:GetShootPos(), moi) then
						entend = true
						suite[ply] = false
					elseif avant ~= nil and t - (avant or t) < KV.Garde then
						entend = true
						suite[ply] = avant or t
					end
				end
				if entend then
					n = n + 1
					local p = proches[n] or {}
					p[1], p[2] = ply, d2
					proches[n] = p
				end
			end
		end
	end
	for i = n + 1, #proches do proches[i] = nil end
	memoire, suite = suite, memoire
	table.sort(proches, plusProche)

	local montres = n <= NOMS_MAX + 1 and n or NOMS_MAX
	for i = 1, montres do r.noms[i] = I.Propre(proches[i][1]:Nick()) end
	r.autres = n - montres
	return r
end




local page = { lignes = {}, w = L_MIN, h = 0, e = 0, entete = { lettres = {}, dx = {} } }
local ENTETE_H = 24
local BARRES_W = 3 * 3 + 2 * 2

local function largeur(texte, police)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
end

local function ligne(i, texte, police, couleur, marque)
	local l = page.lignes[i] or {}
	page.lignes[i] = l
	l.texte, l.police, l.couleur, l.marque = texte, police, couleur, marque
	return l
end

local function entete(r)
	if r.mode == "ville" then return ENTETES.ville end
	if r.mode == "baillon" then return ENTETES.baillon end
	if r.megaphone then return ENTETES.megaphone end
	return ENTETES[r.etat or 2] or ENTETES[2]
end

local function mettreEnPage(r, e)
	local n = 0
	local function ajouter(texte, police, couleur, marque)
		n = n + 1
		return ligne(n, texte, police, couleur, marque)
	end
	if r.mode == "ville" then
		ajouter("Toute la ville t'entend", P_NOM, CRAIE, "staff")
	elseif r.mode == "tous" then
		ajouter("Tout le monde t'entend", P_NOM, CRAIE)
	elseif r.mode == "baillon" or #r.noms == 0 then
		ajouter(r.megaphone and "Personne ne t'entend, même au mégaphone" or "Personne ne t'entend", P_NOM, FAIBLE)
	else
		for _, nom in ipairs(r.noms) do ajouter(nom, P_NOM, CRAIE) end
		if r.autres > 0 then ajouter("+ " .. r.autres .. (r.autres > 1 and " autres" or " autre"), P_PETIT, FAIBLE) end
	end
	if r.radio then ajouter(r.radio, P_PETIT, CRAIE, "radio") end
	for i = n + 1, #page.lignes do page.lignes[i] = nil end


	local en = page.entete
	local d = entete(r)
	en.c, en.barres = d.c, d.barres
	for i = #en.lettres, 1, -1 do en.lettres[i] = nil en.dx[i] = nil end
	surface.SetFont(P_TITRE)
	local x = 0
	for _, code in utf8.codes(d.nom) do
		local ch = utf8.char(code)
		en.lettres[#en.lettres + 1] = ch
		en.dx[#en.dx + 1] = math.Round(x)
		x = x + surface.GetTextSize(ch) + ECART_TITRE * e
	end
	en.wNom = x - ECART_TITRE * e
	en.th = select(2, surface.GetTextSize("H"))



	local VMO = KAVEN.VoixMode
	local moi = LocalPlayer()
	en.touche = nil
	if r.mode == "liste" and not r.megaphone and VMO and isfunction(VMO.Touche) and IsValid(moi) then
		en.touche = "(" .. string.upper(input.GetKeyName(VMO.Touche()) or "K") .. ")"
	end
	en.wTouche = en.touche and largeur(en.touche, P_PETIT) or 0
	local total = #r.noms + (r.autres or 0)
	en.droite = (r.mode == "liste" and total > 0) and (total .. (total > 1 and " t'entendent" or " t'entend")) or nil
	en.wDroite = en.droite and largeur(en.droite, P_PETIT) or 0
	local wEntete = (BARRES_W + 8) * e + en.wNom + (en.touche and (6 * e + en.wTouche) or 0)
		+ (en.droite and (14 * e + en.wDroite) or 0)


	local wMax = wEntete
	local y = (PAD_Y + ENTETE_H) * e
	for _, l in ipairs(page.lignes) do
		local w = largeur(l.texte, l.police)
		local m = l.marque and MARQUES[l.marque]
		l.mw = 0
		if m then
			l.mw = largeur(m.texte, P_PETIT) + 12 * e
			w = w + l.mw + 8 * e
		end
		l.w, l.y = w, y
		surface.SetFont(l.police)
		l.th = select(2, surface.GetTextSize("Hg"))
		l.h = LIGNE * e
		y = y + l.h
		wMax = math.max(wMax, w)
	end

	local wBoite = math.Clamp(wMax + 2 * PAD_X * e, L_MIN * e, L_MAX * e)
	local place = wBoite - 2 * PAD_X * e
	for _, l in ipairs(page.lignes) do
		if l.w > place then l.texte = I.Tronquer(l.texte, l.police, place - l.mw - (l.mw > 0 and 8 * e or 0)) end
	end
	page.w = math.ceil(wBoite)
	page.h = math.ceil(y + (PAD_Y - 4) * e)
	page.e = e
	surface.SetFont(P_PETIT)
	page.mh = select(2, surface.GetTextSize("RADIO"))
end



local visible = 0
local parlait = false
local suivant = 0
local releve = nil
local hEcran = 0

local function sortie(t) return 1 - (1 - t) ^ 3 end

hook.Add("HUDPaint", "kaven_voix_portee", function()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end

	local VM = KAVEN.VoixMoi
	local parle = moi.DRPIsTalking == true or (VM ~= nil and isfunction(VM.Anticipe) and VM.Anticipe())
	if not parle and visible <= 0 then
		parlait = false
		return
	end

	local t = RealTime()
	local W, H = ScrW(), ScrH()
	local e = H / 1080
	if parle and (not parlait or t >= suivant or hEcran ~= H) then
		suivant = t + RELEVE
		hEcran = H
		releve = VP.Releve()
		mettreEnPage(releve, e)
	end
	parlait = parle
	visible = math.Approach(visible, parle and 1 or 0, RealFrameTime() / C.Transition)
	if visible <= 0 or not releve then return end

	if drawhud and not drawhud:GetBool() then return end
	if hook.Run("HUDShouldDraw", "KavenVoix") == false or hook.Run("HUDShouldDraw", "KavenVoixPortee") == false then return end
	local arme = moi:GetActiveWeapon()
	if IsValid(arme) and arme:GetClass() == "gmod_camera" then return end

	local k = sortie(visible)
	local x = math.Round(W - LOGO_MARGE * e - page.w)
	local y = math.Round(H / 2 + (LOGO_R * LOGO_HALO + SOUS_LOGO) * e - (1 - k) * GLISSE * e)
	local en = page.entete
	local c = en.c

	local rayon = math.Round(RAYON * e)
	FOND.a = 214 * k
	draw.RoundedBox(rayon, x, y, page.w, page.h, FOND)

	surface.SetDrawColor(c[1], c[2], c[3], 190 * k)
	surface.DrawRect(x + rayon, y, page.w - 2 * rayon, math.max(1, math.Round(2 * e)))


	local px = x + PAD_X * e
	local cy = y + (PAD_Y + ENTETE_H / 2 - 2) * e
	local bas = math.Round(cy + 5.5 * e)
	for i = 1, 3 do
		local bh = math.Round(BARRES_H[i] * e)
		local bx = math.Round(px + (i - 1) * 5 * e)
		if i <= en.barres then
			local onde = 0.55 + 0.45 * math.max(0, 1 - math.abs((t * 2.4 - (i - 1) * 0.25) % 1 - 0.3) * 3)
			surface.SetDrawColor(c[1], c[2], c[3], 255 * onde * k)
		else
			surface.SetDrawColor(CRAIE[1], CRAIE[2], CRAIE[3], 45 * k)
		end
		surface.DrawRect(bx, bas - bh, math.max(2, math.Round(3 * e)), bh)
	end
	surface.SetFont(P_TITRE)
	surface.SetTextColor(c[1], c[2], c[3], 255 * k)
	local nx = math.Round(px + (BARRES_W + 8) * e)
	local ny = math.Round(cy - en.th / 2)
	for i = 1, #en.lettres do
		surface.SetTextPos(nx + en.dx[i], ny)
		surface.DrawText(en.lettres[i])
	end
	if en.touche then
		surface.SetFont(P_PETIT)
		surface.SetTextColor(FAIBLE[1], FAIBLE[2], FAIBLE[3], FAIBLE[4] * k)
		surface.SetTextPos(math.Round(nx + en.wNom + 6 * e), math.Round(cy - page.mh / 2))
		surface.DrawText(en.touche)
	end
	if en.droite then
		surface.SetFont(P_PETIT)
		surface.SetTextColor(FAIBLE[1], FAIBLE[2], FAIBLE[3], FAIBLE[4] * k)
		surface.SetTextPos(math.Round(x + page.w - PAD_X * e - en.wDroite), math.Round(cy - page.mh / 2))
		surface.DrawText(en.droite)
	end


	for _, l in ipairs(page.lignes) do
		local m = l.marque and MARQUES[l.marque]
		local tx = px
		local ly = y + l.y + l.h / 2
		if m then
			local mh = math.Round(16 * e)
			m.fond.a = m.a * k
			draw.RoundedBox(math.floor(mh / 2), px, math.Round(ly - mh / 2), l.mw, mh, m.fond)
			surface.SetFont(P_PETIT)
			surface.SetTextColor(m.c[1], m.c[2], m.c[3], 255 * k)
			surface.SetTextPos(math.Round(px + 6 * e), math.Round(ly - page.mh / 2))
			surface.DrawText(m.texte)
			tx = px + l.mw + 8 * e
		end
		local lc = l.couleur
		surface.SetFont(l.police)
		surface.SetTextColor(lc[1], lc[2], lc[3], (lc[4] or 255) * k)
		surface.SetTextPos(math.Round(tx), math.Round(ly - l.th / 2))
		surface.DrawText(l.texte)
	end

	local Z = KAVEN.Zones
	if Z and Z.Poser then Z.Poser("voix_portee", x, y, page.w, page.h, Z.RANG and Z.RANG.fixe or 10) end
end)

concommand.Add("kaven_voix_portee", function()
	local r = VP.Releve()
	local quoi = r.mode == "ville" and "toute la ville (!voix)" or r.mode == "tous" and "tout le monde (voix sans portee)"
		or r.mode == "baillon" and "personne (baillonne)" or (#r.noms == 0 and "personne")
		or (table.concat(r.noms, ", ") .. (r.autres > 0 and (" + " .. r.autres) or ""))
	local KV = KAVEN.Voix
	local mode = KV.Modes[KV.ModeDe(LocalPlayer())]
	print("[KAVEN] si tu parlais maintenant (" .. (mode and mode.nom or "?") .. "), t'entendraient : " .. quoi .. (r.megaphone and " (megaphone)" or "")
		.. (r.radio and (" · radio : " .. r.radio) or ""))
end, nil, "Qui t'entendrait si tu parlais maintenant (meme calcul que l'encadre sous le logo de la voix)")

