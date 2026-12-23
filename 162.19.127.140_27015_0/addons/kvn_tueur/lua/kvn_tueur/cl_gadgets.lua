-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_gadgets.lua






















KvnTueur = KvnTueur or {}
KvnTueur.GadgetsCl = KvnTueur.GadgetsCl or {}
local GC = KvnTueur.GadgetsCl

local NET = "kvn_tueur_gad"
local MSG = { POISON = 1, POISON_FIN = 2, CARTE = 3, ETRANGLE = 4, CAPTES = 5 }
local NBSP = "\194\160"
local VIDE = {}



local function echelle() return KvnTueur.Natif.Echelle() end




function GC.Compte(cle)
	local g = KvnTueur.Derniere and KvnTueur.Derniere.gadgets
	return istable(g) and tonumber(g[cle]) or 0
end


local pluriels = {}
function GC.Pluriel(n, un, plusieurs)
	n = math.max(0, math.floor(n or 0))
	local t = pluriels[plusieurs]
	if not t then t = {} pluriels[plusieurs] = t end
	local v = t[n]
	if not v then
		v = n == 0 and ("Plus de " .. un) or (n .. " " .. (n > 1 and plusieurs or un))
		t[n] = v
	end
	return v
end


local secondes = {}
function GC.Secondes(x)
	local d = math.max(0, math.ceil((x or 0) * 10))
	local v = secondes[d]
	if not v then
		v = math.floor(d / 10) .. "," .. (d % 10) .. NBSP .. "s"
		secondes[d] = v
	end
	return v
end




local TRA = { mask = MASK_PLAYERSOLID_BRUSHONLY, output = {} }
local TETE = Vector(0, 0, 64)
function GC.Atteint(ply, cible)
	TRA.start, TRA.endpos, TRA.filter = ply:EyePos(), cible:WorldSpaceCenter(), cible
	util.TraceLine(TRA)
	if not TRA.output.Hit then return true end
	TRA.endpos = cible:IsPlayer() and cible:EyePos() or cible:GetPos() + TETE
	util.TraceLine(TRA)
	return not TRA.output.Hit
end








local band, bxor, rshift = bit.band, bit.bxor, bit.rshift
local CRC
local function crc32(s)
	if not CRC then
		CRC = {}
		for i = 0, 255 do
			local c = i
			for _ = 1, 8 do c = band(c, 1) == 1 and bxor(0xEDB88320, rshift(c, 1)) or rshift(c, 1) end
			CRC[i] = c
		end
	end
	local c = 0xFFFFFFFF
	for i = 1, #s do c = bxor(CRC[band(bxor(c, string.byte(s, i)), 255)], rshift(c, 8)) end
	return bxor(c, 0xFFFFFFFF)
end
local function u32(n)
	return string.char(band(rshift(n, 24), 255), band(rshift(n, 16), 255), band(rshift(n, 8), 255), band(n, 255))
end
local function bloc(nom, donnees) return u32(#donnees) .. nom .. donnees .. u32(crc32(nom .. donnees)) end


local function png(cote, alpha)
	local lignes = {}
	for j = 0, cote - 1 do
		local l = { "\0" }
		for i = 0, cote - 1 do l[i + 2] = "\255\255\255" .. string.char(alpha[j * cote + i + 1]) end
		lignes[j + 1] = table.concat(l)
	end
	local brut = table.concat(lignes)
	local a, b = 1, 0
	for i = 1, #brut do
		a = (a + string.byte(brut, i)) % 65521
		b = (b + a) % 65521
	end
	local n, nn = #brut, bxor(#brut, 0xFFFF)
	local zlib = "\120\1\1" .. string.char(band(n, 255), band(rshift(n, 8), 255), band(nn, 255), band(rshift(nn, 8), 255))
		.. brut .. u32(b * 65536 + a)
	return "\137PNG\r\n\26\n" .. bloc("IHDR", u32(cote) .. u32(cote) .. "\8\6\0\0\0") .. bloc("IDAT", zlib)
		.. bloc("IEND", "")
end
GC.Png = png


local function couverture(i, j, R)
	local n = 0
	for sy = 0.125, 1, 0.25 do
		for sx = 0.125, 1, 0.25 do
			local x, y = i + sx - R, j + sy - R
			local dist = math.sqrt(x * x + y * y)
			if dist <= R and dist >= R - 1 then n = n + 1 end
		end
	end
	return math.floor(n / 16 * 255 + 0.5)
end


local anneaux = {}
local function anneau(d)
	local r = anneaux[d]
	if r ~= nil then return r or nil end
	anneaux[d] = false
	if d < 4 or d > 64 then return nil end
	local cote = d <= 32 and 32 or 64
	local alpha = {}
	for j = 0, cote - 1 do
		for i = 0, cote - 1 do
			alpha[j * cote + i + 1] = (i < d and j < d) and couverture(i, j, d / 2) or 0
		end
	end
	local chemin = "kvn_tueur/img/touche_" .. d .. ".png"
	file.CreateDir("kvn_tueur")
	file.CreateDir("kvn_tueur/img")
	file.Write(chemin, png(cote, alpha))
	local m = Material("data/" .. chemin)
	if not m or m:IsError() then return nil end
	r = { mat = m, cote = cote }
	anneaux[d] = r
	return r
end


local function capsule(x, y, l, d)
	local an = anneau(d)
	if not an then
		surface.DrawOutlinedRect(x, y, l, d, 1)
		return
	end
	local r = d / 2
	local u, v = r / an.cote, d / an.cote
	surface.SetMaterial(an.mat)
	surface.DrawTexturedRectUV(x, y, r, d, 0, 0, u, v)
	surface.DrawTexturedRectUV(x + l - r, y, r, d, u, 0, 2 * u, v)
	if l > d then
		surface.DrawRect(x + r, y, l - d, 1)
		surface.DrawRect(x + r, y + d - 1, l - d, 1)
	end
end






local A_TOUCHE, A_FILET, A_PISTE, A_TRAIT = 84 / 255, 46 / 255, 30 / 255, 235 / 255
local A_BARRES, A_VOIX = 90 / 255, 160 / 255




local INVITE_H, TOUCHE_H = 34, 20
local function toucheH(s)
	local fk = KvnTueur.Police("sans", 12, 500)
	local kh = math.max(math.Round(TOUCHE_H * s), math.ceil((KvnTueur.Polices.Capitales[fk] or 0) + 8))
	return kh + kh % 2
end






local BARRE_H, BARRE_TEXTE, BARRE_TRAIT = 44, 16, 32
local FIN_PLEINE, FIN_FONDU = 0.12, 0.16
local derniere = { image = -10, t = -10, f = 0, texte = "", letal = false }


local function fin()
	local d = derniere
	if d.f < 0.98 or d.image >= FrameNumber() then return 0 end
	local t = RealTime() - d.t
	if t <= FIN_PLEINE then return 1 end
	local k = (t - FIN_PLEINE) / FIN_FONDU
	if k >= 1 then return 0 end
	return 1 - k * k * (3 - 2 * k)
end



function GC.Invite(touche, texte, sous, faible, rang)
	local P, N, T = KvnTueur.Police, KvnTueur.Natif, KvnTueur.Teinte
	if not P then return end
	rang = rang or 0
	if rang == 0 and fin() > 0 then return end
	local s = echelle()
	local a = faible and 0.72 or 1
	local fk, fx, fp = P("sans", 12, 500), P("sans", 15, 400), P("sans", 13, 400)
	local kh = toucheH(s)
	local h = math.max(math.Round(INVITE_H * s), math.ceil((KvnTueur.Polices.Capitales[fx] or 0) + 16), kh + 4)
	if (h - kh) % 2 == 1 then h = h + 1 end
	local pad, ec = math.Round(16 * s), math.Round(10 * s)
	local lk = 0
	if touche then

		surface.SetFont(fk)
		lk = #touche == 1 and kh or math.max(kh, surface.GetTextSize(touche) + 2 * math.Round(8 * s))
	end
	surface.SetFont(fx)
	local lx = surface.GetTextSize(texte)
	local lp = 0
	if sous then
		surface.SetFont(fp)
		lp = surface.GetTextSize(sous) + ec + 1 + ec
	end
	local l = pad + (touche and (lk + ec) or 0) + lx + lp + pad
	local x = math.Round(ScrW() / 2 - l / 2)
	local y = math.Round(ScrH() / 2 + (64 + rang * 52) * s)
	N.Verre(x, y, l, h, a)
	local cx, cy = x + pad, y + h / 2
	if touche then
		surface.SetDrawColor(N.A(T.Ivoire, A_TOUCHE * a))
		capsule(cx, y + (h - kh) / 2, lk, kh)
		N.Texte(touche, fk, cx + lk / 2, cy, T.Ivoire, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, a * 0.92)
		cx = cx + lk + ec

		N.Neon(texte, "sans", 15, 400, cx, cy, T.Ivoire, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a, 0.55)
	else
		N.Texte(texte, fx, cx, cy, T.GrisVerre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
	end
	if sous then
		cx = cx + lx + ec
		surface.SetDrawColor(N.A(T.Ivoire, A_FILET * a))
		surface.DrawRect(math.Round(cx), math.Round(cy - 6 * s), 1, math.Round(12 * s))
		N.Texte(sous, fp, cx + 1 + ec, cy, T.GrisVerre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
	end
end


local function barre(f, texte, reste, letal, a)
	local P, N, T = KvnTueur.Police, KvnTueur.Natif, KvnTueur.Teinte
	local s = echelle()
	local fx = P("sans", 15, 400)
	local l = math.Round(300 * s)
	local h = math.max(math.Round(BARRE_H * s), math.ceil((KvnTueur.Polices.Capitales[fx] or 0) + 16))
	local x, y = math.Round(ScrW() / 2 - l / 2), math.Round(ScrH() / 2 + 64 * s)
	N.Verre(x, y, l, h, a, nil, letal and T.Rouge or nil)
	local cy = y + math.Round(h * BARRE_TEXTE / BARRE_H)
	local pad = math.Round(20 * s)
	N.Texte(texte, fx, x + pad, cy, T.Ivoire, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
	if reste then N.Chiffres(GC.Secondes(reste), P("sans", 13, 400), x + l - pad, cy, T.GrisVerre, a, TEXT_ALIGN_RIGHT) end
	local tx, ty = x + pad, y + math.Round(h * BARRE_TRAIT / BARRE_H)
	local tw, th = l - pad * 2, math.max(2, math.Round(2 * s))
	surface.SetDrawColor(N.A(T.Ivoire, A_PISTE * a))
	surface.DrawRect(tx, ty, tw, th)
	local fw = math.Round(tw * math.Clamp(f or 0, 0, 1))
	if fw <= 0 then return end



	if letal and fw > th + 1 then
		N.Halo(tx, ty, fw, th, T.Rouge, 0.95 * a)
		return
	end
	surface.SetDrawColor(letal and N.A(T.Rouge, 0.95 * a) or N.A(T.Ivoire, A_TRAIT * a))
	surface.DrawRect(tx, ty, fw, th)
end


function GC.Barre(f, texte, reste, letal)
	if not KvnTueur.Police then return end
	f = math.Clamp(f or 0, 0, 1)
	local d = derniere
	d.image, d.t, d.f, d.texte, d.letal = FrameNumber(), RealTime(), f, texte, letal == true
	barre(f, texte, reste, letal, 1)
end



local drawhud = GetConVar("cl_drawhud")
hook.Add("PostDrawHUD", "KvnTueur_GadgetsFin", function()
	local a = fin()
	if a <= 0 or not KvnTueur.Police or gui.IsGameUIVisible() or (drawhud and not drawhud:GetBool()) then return end
	local ply = LocalPlayer()
	if not (IsValid(ply) and ply:Alive()) then return end
	barre(1, derniere.texte, 0, derniere.letal, a)
end)



local poison
local etrangle
local relache, relacheT
local RELACHE = 0.4
local coeur
local ecouteLieu
local captes = {}
local niveaux = { 0, 0, 0, 0 }

local function dureeEtranglement() return KvnTueur.Config.DureeEtranglement end

local function arreterCoeur()
	if coeur then coeur:Stop() end
	coeur = nil
	timer.Remove("KvnTueur_Coeur")
end

local function lireCarte(e)
	if not IsValid(e) then return end
	local L = GC.Lecture
	if L and L.ent == e then GC.Lecture = nil return end
	local CV = KvnTueur.CarteVisite
	if not CV then return end
	GC.Lecture = { ent = e, debut = RealTime(),
		carte = CV.Nouvelle(e:GetNW2String("kvn_code", "Inconnu"), e:GetNW2String("kvn_grade", ""), e:GetNW2String("kvn_message", "")) }
end

net.Receive(NET, function()
	local genre = net.ReadUInt(3)
	if genre == MSG.POISON then
		poison = { debut = net.ReadFloat(), fin = net.ReadFloat() }
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		arreterCoeur()
		coeur = CreateSound(ply, "player/heartbeat1.wav")

		timer.Create("KvnTueur_Coeur", 0.1, 0, function()
			if not (poison and coeur and IsValid(LocalPlayer()) and LocalPlayer():Alive()) then arreterCoeur() return end
			local k = math.Clamp((CurTime() - poison.debut) / math.max(poison.fin - poison.debut, 1), 0, 1)
			if coeur:IsPlaying() then
				coeur:ChangePitch(92 + 38 * k, 0.1)
				coeur:ChangeVolume(0.25 + 0.55 * k, 0.1)
			else
				coeur:PlayEx(0.25 + 0.55 * k, 92 + 38 * k)
			end
		end)
	elseif genre == MSG.POISON_FIN then
		poison = nil
		arreterCoeur()
	elseif genre == MSG.CARTE then
		lireCarte(net.ReadEntity())
	elseif genre == MSG.ETRANGLE then
		local jusqua = net.ReadFloat()
		if jusqua > 0 then
			etrangle, relache = jusqua, nil
		else


			local f = etrangle and math.Clamp(1 - (etrangle - CurTime()) / dureeEtranglement(), 0, 1) or 0
			etrangle = nil
			if f > 0 then relache, relacheT = f, CurTime() else relache = nil end
		end
	elseif genre == MSG.CAPTES then
		for k in pairs(captes) do captes[k] = nil end
		for _ = 1, math.min(net.ReadUInt(8), 128) do captes[net.ReadUInt(8)] = true end
	end
end)



local CM = {
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}


local function forcePoison()
	if not poison then return 0, 0 end
	local t = CurTime()
	if t > poison.fin + 3 then poison = nil arreterCoeur() return 0, 0 end
	local k = math.Clamp((t - poison.debut) / math.max(poison.fin - poison.debut, 1), 0, 1)
	local frequence = 1.15 + 1.2 * k
	local b = math.max(0, math.sin(t * frequence * math.pi * 2)) ^ 8
	return k, b
end



local function forceEtrangle()
	if relache then
		local f = relache * (1 - (CurTime() - relacheT) / RELACHE)
		if f > 0 then return f end
		relache = nil
		return 0
	end
	if not etrangle then return 0 end
	local reste = etrangle - CurTime()
	if reste < -0.4 then etrangle = nil return 0 end
	return math.Clamp(1 - reste / dureeEtranglement(), 0, 1)
end

hook.Add("RenderScreenspaceEffects", "KvnTueur_Gadgets", function()
	if not poison and not etrangle and not relache then return end
	local ply = LocalPlayer()
	if not (IsValid(ply) and ply:Alive()) then
		poison, etrangle, relache = nil, nil, nil
		arreterCoeur()
		return
	end
	local k, b = forcePoison()
	local e = forceEtrangle()
	if k <= 0 and e <= 0 then return end


	CM["$pp_colour_colour"] = math.max(0, 1 - 0.55 * k - 0.8 * e)
	CM["$pp_colour_contrast"] = 1 + 0.12 * k
	CM["$pp_colour_brightness"] = -0.04 * k - 0.07 * b * k - 0.85 * e * e
	DrawColorModify(CM)


	local m = math.max(k, e)
	DrawMotionBlur(math.max(0.12, 0.38 - 0.24 * k), (0.5 + 0.35 * m) * (k > 0 and 1 or math.min(1, e * 4)), 0.01)
	if k > 0.6 then DrawToyTown(2, ScrH() * (k - 0.6) * 0.8) end
end)











local ZONE, RANG = "tueur_ecoute", 13.7
local ENTREE, SORTIE, CHANGE = 0.22, 0.16, 0.18
local MOT = "Écoute"



local vu = { lieu = nil, lp = 0 }
local part = { lieu = nil, lp = 0 }
local l0, l1, tChange, tFondu = 0, 0, -10, -10
local apparue, sortie = -10, nil
local yAff, cachee = nil, true
local mesure

hook.Add("KvnTueur_Poussee", "KvnTueur_Gadgets", function(nom, d)

	if nom == "tueur" then GC.Preparer() return end
	if nom ~= "gadgets" or not istable(d) then return end
	local avant = ecouteLieu
	ecouteLieu = nil
	for _, m in ipairs(istable(d.micros) and d.micros or VIDE) do
		if istable(m) and m.ecoute then
			ecouteLieu = tostring(m.lieu or "Micro")
			break
		end
	end
	if not ecouteLieu then
		for k in pairs(captes) do captes[k] = nil end
	elseif not avant then
		niveaux[1], niveaux[2], niveaux[3], niveaux[4] = 0, 0, 0, 0
	end
	GC.Preparer()
end)



timer.Create("KvnTueur_Niveaux", 0.1, 0, function()
	if not ecouteLieu then return end
	local v = 0
	for i in pairs(captes) do
		local p = Entity(i)
		local parle, vol
		if IsValid(p) and p:IsPlayer() then
			parle, vol = p:IsSpeaking(), p:VoiceVolume()
		elseif isfunction(util.IsPlayerSpeaking) then
			parle, vol = util.IsPlayerSpeaking(i)
		end
		if parle and vol then v = math.max(v, vol) end
	end
	niveaux[1], niveaux[2], niveaux[3] = niveaux[2], niveaux[3], niveaux[4]
	niveaux[4] = math.Clamp(v * 2.2, 0, 1)
end)



local function gabarit(s)
	local fn = KvnTueur.Police("serif", math.max(22, 18 / s), 400)
	local h = math.max(math.Round(36 * s), math.ceil((KvnTueur.Polices.Capitales[fn] or 0) + 16))
	return h, math.Round(16 * s), math.Round(12 * s), math.max(4, math.Round(6 * s))
end

local function largeur(lp, lx, s)
	local _, pad, ec, pt = gabarit(s)
	return pad + pt + ec + lx + ec + 1 + ec + lp + ec + math.Round(5 * s) * 3 + math.max(2, math.Round(2 * s)) + pad
end

local function courante(t)
	local q = math.Clamp((t - tChange) / CHANGE, 0, 1)
	return l0 + (l1 - l0) * (1 - (1 - q) ^ 3)
end


local function mesurer(texte, police)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
end


local function cacherEcoute()
	cachee, yAff = true, nil
	if not ecouteLieu or sortie then vu.lieu, part.lieu, sortie = nil, nil, nil end
end

local function pastilleEcoute(ply)
	local Tab, J = KvnTueur.Tab, KvnTueur.Jumelles
	if not KvnTueur.EstTueur(ply) or (J and J.Active and J.Active())
		or (Tab and ((Tab.Etat and Tab.Etat() ~= "ferme") or (Tab.Ouverte and Tab.Ouverte()))) then
		cacherEcoute()
		return
	end
	local lieu = ecouteLieu
	if not lieu and not vu.lieu then cacherEcoute() return end
	local P, N, T = KvnTueur.Police, KvnTueur.Natif, KvnTueur.Teinte
	local t = RealTime()
	local s = echelle()
	local h, pad, ec, pt = gabarit(s)
	local fx, fp = P("sans", 15, 400), P("sans", 13, 400)
	surface.SetFont(fx)
	local lx = surface.GetTextSize(MOT)
	if mesure ~= fp then

		mesure = fp
		if vu.lieu then vu.lp = mesurer(vu.lieu, fp) end
		part.lieu = nil
		l0 = vu.lieu and largeur(vu.lp, lx, s) or 0
		l1, tChange = l0, -10
	end

	if lieu then
		if not vu.lieu or sortie then
			vu.lieu, vu.lp = lieu, mesurer(lieu, fp)
			l0 = largeur(vu.lp, lx, s)
			l1, tChange, apparue, sortie, part.lieu = l0, -10, t, nil, nil
		elseif lieu ~= vu.lieu then
			part.lieu, part.lp = vu.lieu, vu.lp
			l0 = courante(t)
			vu.lieu, vu.lp = lieu, mesurer(lieu, fp)
			l1, tChange, tFondu = largeur(vu.lp, lx, s), t, t
		end
	elseif not sortie then
		sortie = t
	end
	if cachee then cachee, apparue, yAff = false, t, nil end
	local a = math.Clamp((t - apparue) / ENTREE, 0, 1)
	a = 1 - (1 - a) ^ 3
	if sortie then
		local k = 1 - (t - sortie) / SORTIE
		if k <= 0 then
			vu.lieu, part.lieu, sortie = nil, nil, nil
			cachee, yAff = true, nil
			return
		end
		a = a * k
	end
	local q = math.Clamp((t - tChange) / CHANGE, 0, 1)
	local l = math.Round(l0 + (l1 - l0) * (1 - (1 - q) ^ 3))

	local f = math.Clamp((t - tFondu) / CHANGE, 0, 1)
	if f >= 1 then part.lieu = nil end
	local fPart = 1 - (1 - math.Clamp(2 * f, 0, 1)) ^ 3
	local fVu = 1 - (1 - math.Clamp(2 * f - 1, 0, 1)) ^ 3
	local anime = q < 1 or part.lieu ~= nil



	local x = math.Round(ScrW() / 2 - l / 2)
	local ecart = math.Round(8 * s)
	local contrat = (KvnTueur.HudBasImage or 0) >= FrameNumber() - 1 and KvnTueur.HudBas
	local y = contrat and (contrat + ecart) or math.Round(16 * s)
	local Z = KAVEN and KAVEN.Zones
	if Z and isfunction(Z.Sous) and isfunction(Z.Poser) then
		y = Z.Sous(ZONE, x, y, l, h, RANG, ecart)
		Z.Poser(ZONE, x, y, l, h, RANG)
	end



	if t > apparue then
		local vite = contrat and yAff and yAff < contrat + ecart - 1
		yAff = yAff and (yAff + (y - yAff) * (1 - math.exp(-(vite and 40 or 12) * FrameTime()))) or y
	end
	local ya = math.Round(yAff or y)

	N.Verre(x, ya, l, h, a)
	local cy = ya + h / 2
	N.Point(x + pad + pt / 2, cy, 6, T.Ivoire, 0.55 * a, false)
	local cx = x + pad + pt + ec
	N.Texte(MOT, fx, cx, cy, T.Ivoire, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
	cx = cx + lx + ec
	surface.SetDrawColor(N.A(T.Ivoire, A_FILET * a))
	surface.DrawRect(math.Round(cx), math.Round(cy - 7 * s), 1, math.Round(14 * s))
	cx = cx + 1 + ec
	if anime then render.SetScissorRect(x, ya, x + l, ya + h, true) end
	if part.lieu then N.Texte(part.lieu, fp, cx, cy, T.GrisVerre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a * (1 - fPart)) end
	N.Texte(vu.lieu, fp, cx, cy, T.GrisVerre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, part.lieu and a * fVu or a)

	local pas, bw = math.Round(5 * s), math.max(2, math.Round(2 * s))
	local bx = x + l - pad - (pas * 3 + bw)
	for i = 1, 4 do
		local n = niveaux[i]
		local hb = math.max(2, math.Round(12 * s * n))
		surface.SetDrawColor(N.A(T.Glacier, (A_BARRES + A_VOIX * n) * a))
		surface.DrawRect(bx + (i - 1) * pas, math.Round(cy + 6 * s - hb), bw, hb)
	end
	if anime then render.SetScissorRect(0, 0, 0, 0, false) end
end








local TOUCHES = "Clic gauche tenu E"
local ACTIONS = "Piquer Exécuter Poser la balise le micro Monter Ranger le fusil Retirer Lire la carte"
local LETTRES = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyzÉÈÊÀÂÇÎÔÙÛŒéèêëàâçùûîïôœ0123456789,.'’-/ "
local LETTRES_SOUS = LETTRES .. NBSP
local pret = false
function GC.Preparer()
	local P, N = KvnTueur.Polices, KvnTueur.Natif
	if pret or not (P and P.Chauffer and N and N.ChaufferPoint and KvnTueur.Police) then return end
	pret = true
	P.Chauffer("sans", 12, 500, nil, TOUCHES)
	P.Chauffer("sans", 15, 400, nil, LETTRES)
	P.Chauffer("sans", 15, 400, N.OPT_NEON, ACTIONS)
	P.Chauffer("sans", 13, 400, nil, LETTRES_SOUS)
	N.ChaufferPoint(6)
	anneau(toucheH(echelle()))
end
hook.Add("KvnTueur_PolicesRefaites", "KvnTueur_Gadgets", function()
	pret, mesure = false, nil
	local ply = LocalPlayer()
	if IsValid(ply) and KvnTueur.EstTueur and KvnTueur.EstTueur(ply) then GC.Preparer() end
end)



local DUREE_LECTURE = 9
local OPT_LECTURE = { ombre = true }
local function carteLue()
	local L = GC.Lecture
	local ply = LocalPlayer()
	local CV = KvnTueur.CarteVisite
	if not (CV and IsValid(L.ent) and IsValid(ply) and ply:Alive()) or ply:EyePos():DistToSqr(L.ent:GetPos()) > 220 * 220 then
		GC.Lecture = nil
		return
	end
	local t = RealTime() - L.debut
	if t > DUREE_LECTURE then GC.Lecture = nil return end
	local a = math.Clamp(t / 0.6, 0, 1)
	a = (1 - (1 - a) ^ 3) * math.Clamp((DUREE_LECTURE - t) / 0.6, 0, 1)
	local s = echelle()
	local w = CV.LARGEUR * s
	local h = w / CV.RAPPORT
	CV.Dessiner(L.carte, ScrW() / 2 - w / 2, ScrH() * 0.5 - h - 40 * s + (1 - a) * 8 * s, w, a, OPT_LECTURE)
end



local RETIRER = { balise = "Retirer la balise", micro = "Retirer le micro" }

hook.Add("HUDPaint", "KvnTueur_Gadgets", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not KvnTueur.Police then return end
	if not ply:Alive() then cacherEcoute() return end


	local tr = ply:GetEyeTrace()
	local ent = tr.Entity
	local p = KvnTueur.Config.PorteeRetirer
	if IsValid(ent) and (ent.KvnTueurMouchard or ent.KvnTueurCarte) and tr.HitPos:DistToSqr(ply:EyePos()) < p * p then
		if ent.KvnTueurCarte then
			if not (GC.Lecture and GC.Lecture.ent == ent) then GC.Invite("E", "Lire la carte", nil, false, 1) end
		else
			GC.Invite("E", RETIRER[ent.KvnTueurMouchard] or RETIRER.balise, nil, false, 1)
		end
	end
	if GC.Lecture then carteLue() end

	pastilleEcoute(ply)
end)


timer.Remove("KvnTueur_Fils")
hook.Remove("PostDrawTranslucentRenderables", "KvnTueur_Fils")

