-- oink.industries
-- lua source: addons/kvn_mort/lua/kvn_mort/cl_mort.lua




local C = KvnMort.Config
local CO = C.Couleurs



local MAT = {}
file.CreateDir("kvn_mort")
for nom, b64 in pairs(KVN_MORT_IMAGES or {}) do
	local chemin = "kvn_mort/" .. nom .. ".png"
	local octets = util.Base64Decode(b64)
	if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
	MAT[nom] = Material("data/" .. chemin, "smooth")
end
local HAUT = Material("gui/gradient_down")
local BAS = Material("gui/gradient_up")





local POLICES = {
	{ "KvnMort.Sur", "Kaven Texte Gras", 17, 1.251 },
	{ "KvnMort.Chrono", "Kaven Titre", 104, 1.145 },
	{ "KvnMort.Info", "Kaven Texte Moyen", 19, 1.251 },
	{ "KvnMort.Touche", "Kaven Titre", 22, 1.145 },
	{ "KvnMort.Action", "Kaven Titre", 38, 1.145 },

	{ "KvnMort.RepNom", "Kaven Texte Fort", 16, 1.251 },
	{ "KvnMort.RepDist", "Kaven Texte Fort", 14, 1.251 },
	{ "KvnMort.Cible", "Kaven Titre", 26, 1.145 },
	{ "KvnMort.Pilule", "Kaven Texte Fort", 15.5, 1.251 },
	{ "KvnMort.Etat", "Kaven Texte Fort", 15, 1.251 },
}
local s = 1
local chiffres
local function polices()
	s = ScrH() / 1080
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], { font = p[2], size = math.max(8, math.Round(p[3] * p[4] * s)), weight = 400, antialias = true, extended = true })
	end
	surface.SetFont("KvnMort.Chrono")
	chiffres = 0
	for k = 0, 9 do chiffres = math.max(chiffres, (surface.GetTextSize(tostring(k)))) end
end
polices()
hook.Add("OnScreenSizeChanged", "kvn_mort", function() polices() end)



local function A(c, a) return Color(c.r, c.g, c.b, a) end
local function sortie(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
local function douce(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end
local function approche(actuel, cible, vitesse, dt) return actuel + (cible - actuel) * (1 - math.exp(-vitesse * dt)) end

local function texte(t, police, x, y, col, ax, ay, ombre)
	surface.SetFont(police)
	local w, h = surface.GetTextSize(t)
	x = x - w * (ax or 0)
	y = y - h * (ay or 0)
	if ombre then
		surface.SetTextColor(A(CO.profond, ombre))
		surface.SetTextPos(math.Round(x), math.Round(y + 2 * s))
		surface.DrawText(t)
	end
	surface.SetTextColor(col)
	surface.SetTextPos(math.Round(x), math.Round(y))
	surface.DrawText(t)
	return w, h
end


local function largeurEspacee(t, police, esp)
	surface.SetFont(police)
	local w, n = 0, 0
	for _, c in utf8.codes(t) do w = w + surface.GetTextSize(utf8.char(c)) n = n + 1 end
	return w + esp * math.max(0, n - 1)
end
local function texteEspace(t, police, cx, y, col, esp, ombre)
	local x = cx - largeurEspacee(t, police, esp) / 2
	surface.SetFont(police)
	for _, c in utf8.codes(t) do
		local ch = utf8.char(c)
		local w = surface.GetTextSize(ch)
		if ombre then
			surface.SetTextColor(A(CO.profond, ombre))
			surface.SetTextPos(math.Round(x), math.Round(y + 2 * s))
			surface.DrawText(ch)
		end
		surface.SetTextColor(col)
		surface.SetTextPos(math.Round(x), math.Round(y))
		surface.DrawText(ch)
		x = x + w + esp
	end
end


local function chrono(t, cx, y, col, ombre)
	surface.SetFont("KvnMort.Chrono")
	local deuxPoints = surface.GetTextSize(":")
	local w = 0
	for i = 1, #t do w = w + (t:sub(i, i) == ":" and deuxPoints or chiffres) end
	local x = cx - w / 2
	for i = 1, #t do
		local ch = t:sub(i, i)
		local cw = ch == ":" and deuxPoints or chiffres
		local gw = surface.GetTextSize(ch)
		local gx = math.Round(x + (cw - gw) / 2)
		if ombre then
			surface.SetTextColor(A(CO.profond, ombre))
			surface.SetTextPos(gx, math.Round(y + 4 * s))
			surface.DrawText(ch)
		end
		surface.SetTextColor(col)
		surface.SetTextPos(gx, math.Round(y))
		surface.DrawText(ch)
		x = x + cw
	end
end

local function arrondi(x, y, w, h, col)
	draw.RoundedBox(math.floor(math.min(w, h) / 2), math.Round(x), math.Round(y), math.Round(w), math.Round(h), col)
end



local QUAD = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function anneau(cx, cy, r, ep, a0, a1, cr, cg, cb, ca)
	if a1 <= a0 then return end
	draw.NoTexture()
	surface.SetDrawColor(cr, cg, cb, ca)
	local n = math.max(2, math.ceil((a1 - a0) / 7))
	local ri, re = r - ep / 2, r + ep / 2
	local pa = math.rad(a0 - 90)
	local q1, q2, q3, q4 = QUAD[1], QUAD[2], QUAD[3], QUAD[4]
	for i = 1, n do
		local b = math.rad(a0 + (a1 - a0) * i / n - 90)
		local cpa, spa, cbb, sbb = math.cos(pa), math.sin(pa), math.cos(b), math.sin(b)
		q1.x, q1.y = cx + cpa * re, cy + spa * re
		q2.x, q2.y = cx + cbb * re, cy + sbb * re
		q3.x, q3.y = cx + cbb * ri, cy + sbb * ri
		q4.x, q4.y = cx + cpa * ri, cy + spa * ri
		surface.DrawPoly(QUAD)
		pa = b
	end
end



local E = {
	actif = false,
	vuVivant = false,
	debut = 0,
	pret = nil,
	barre = 0,
	derniereVue = nil,
	cam = nil,
}

local function mort(ply)
	return IsValid(ply) and not ply:Alive() and (E.vuVivant or ply:GetNW2Float("kvn_mort_t0", 0) > 0)
end










local fsEmpreinte = nil
local function empreinteFSpectate()
	local depart = net.Receivers and net.Receivers["fspectate"]
	if not isfunction(depart) then return nil end
	local function est(f, debut, fin)
		local i = isfunction(f) and debug.getinfo(f, "S")
		return i and string.EndsWith(i.short_src or "", "modules/fspectate/cl_init.lua")
			and i.linedefined == debut and i.lastlinedefined == fin or false
	end
	if not est(depart, 400, 425) then return false end

	local touches, arret
	for i = 1, 60 do
		local n, v = debug.getupvalue(depart, i)
		if not n then break end
		if n == "specBinds" then touches = v end
	end
	if not est(touches, 183, 220) then return false end
	for i = 1, 60 do
		local n, v = debug.getupvalue(touches, i)
		if not n then break end
		if n == "stopSpectating" then arret = v end
	end
	return est(arret, 432, 449)
end
local function fspectate()
	if fsEmpreinte == nil then fsEmpreinte = empreinteFSpectate() end
	if fsEmpreinte then return timer.Exists("FSpectatePosUpdate") end
	local cv = hook.GetTable().CalcView
	return cv and cv.FSpectate and true or false
end

local specteImage, specteVal = -1, false
local function specte()
	local f = FrameNumber()
	if f == specteImage then return specteVal end
	specteImage = f
	if fspectate() then specteVal = true return true end
	local ply = LocalPlayer()
	local cible = ply:GetObserverTarget()
	specteVal = IsValid(cible) and cible ~= ply
	return specteVal
end

hook.Add("Think", "kvn_mort", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if ply:Alive() then
		E.vuVivant = true
		if E.actif then E.actif = false E.cam = nil E.pret = nil end
		return
	end
	if not E.actif and mort(ply) then
		E.actif = true
		E.debut = RealTime()
		E.pret = nil
		E.barre = 0
		E.cam = nil
	end
end)




hook.Add("CalcView", "kvn_mort_memoire", function(ply, origine, angles)
	if ply:Alive() then E.derniereVue = { origine = origine, angles = angles } end
end)

local function centreCorps(ply)
	local corps = ply:GetRagdollEntity()
	if IsValid(corps) then
		local os_ = corps:LookupBone("ValveBiped.Bip01_Spine2")
		if os_ then
			local p = corps:GetBonePosition(os_)
			if p and p ~= vector_origin then return p end
		end
		return corps:WorldSpaceCenter()
	end
	return ply:GetNW2Vector("kvn_mort_pos", ply:GetPos()) + Vector(0, 0, 16)
end

local function filtreCamera(e)
	return not (e:IsPlayer() or e:IsRagdoll() or e:IsNPC() or e:IsWeapon())
end
local BOITE = Vector(6, 6, 6)

hook.Add("CalcView", "kvn_mort", function(ply, origine, angles, fov)
	if not E.actif or ply:Alive() or specte() then return end
	local dt = math.min(FrameTime(), 0.1)
	local t = RealTime() - E.debut
	local brut = centreCorps(ply)
	local cam = E.cam
	if not cam then
		local depart = E.derniereVue or { origine = origine, angles = angles }
		cam = { cible = brut, oeil0 = ply:EyeAngles(), depart = depart, dist = 60, derive = 0 }
		cam.lacet0 = depart.angles.y
		E.cam = cam
	end

	cam.cible = LerpVector(1 - math.exp(-7 * dt), cam.cible, brut)


	local oeil = ply:EyeAngles()
	cam.derive = cam.derive + dt * 3
	local lacet = cam.lacet0 + math.AngleDifference(oeil.y, cam.oeil0.y) + cam.derive
	local tangage = math.Clamp(34 + math.AngleDifference(oeil.p, cam.oeil0.p) * 0.6, 6, 70)
	local ang = Angle(tangage, lacet, 0)


	local voulu = 90 + 60 * douce(t / 6)
	local tr = util.TraceHull({ start = cam.cible, endpos = cam.cible - ang:Forward() * voulu, mins = -BOITE, maxs = BOITE, mask = MASK_SOLID, filter = filtreCamera })
	local libre = voulu * tr.Fraction

	cam.dist = libre < cam.dist and libre or approche(cam.dist, libre, 2.5, dt)
	local pos = cam.cible - ang:Forward() * cam.dist


	local k = sortie(t / 1.5)
	if k < 1 then
		pos = LerpVector(k, cam.depart.origine, pos)
		ang = LerpAngle(k, cam.depart.angles, ang)
	end
	return { origin = pos, angles = ang, fov = fov - 6 * douce(t / 20), drawviewer = false }
end)



hook.Add("RenderScreenspaceEffects", "kvn_mort", function()
	if not E.actif or specte() then return end
	local a = sortie((RealTime() - E.debut) / 1.2)
	DrawColorModify({
		["$pp_colour_addr"] = 0,
		["$pp_colour_addg"] = 0.01 * a,
		["$pp_colour_addb"] = 0.02 * a,
		["$pp_colour_brightness"] = -0.03 * a,
		["$pp_colour_contrast"] = 1 + 0.04 * a,
		["$pp_colour_colour"] = 1 - 0.62 * a,
		["$pp_colour_mulr"] = 0,
		["$pp_colour_mulg"] = 0,
		["$pp_colour_mulb"] = 0,
	})
end)


local CACHER = {
	CHudHealth = true, CHudBattery = true, CHudAmmo = true, CHudSecondaryAmmo = true, CHudCrosshair = true,
	CHudDamageIndicator = true, CHudWeaponSelection = true, CHudPoisonDamageIndicator = true, CHudSquadStatus = true,
	DarkRP_LocalPlayerHUD = true, DarkRP_Hungermod = true, KavenLevelForge = true,
}
hook.Add("HUDShouldDraw", "kvn_mort", function(nom)
	if E.actif and CACHER[nom] then return false end
end)



local function libelleMedecins(n)
	if n <= 0 then return "Aucun médecin en service" end
	if n == 1 then return "1 médecin en service" end
	return n .. " médecins en service"
end

local function dessinerMort()
	local ply = LocalPlayer()
	local W, H = ScrW(), ScrH()
	local t = RealTime() - E.debut
	local dt = math.min(RealFrameTime(), 0.1)
	local a = sortie(t / 0.9)


	surface.SetDrawColor(A(CO.turquoise, 26 * a))
	surface.DrawRect(0, 0, W, H)
	surface.SetMaterial(BAS)
	surface.SetDrawColor(A(CO.profond, 215 * a))
	surface.DrawTexturedRect(0, H * 0.42, W, H * 0.58 + 1)
	surface.SetMaterial(HAUT)
	surface.SetDrawColor(A(CO.profond, 120 * a))
	surface.DrawTexturedRect(0, 0, W, H * 0.3)
	if MAT.vignette then
		surface.SetMaterial(MAT.vignette)
		surface.SetDrawColor(A(CO.profond, 190 * a))
		local d = math.max(W, H) * 1.18
		surface.DrawTexturedRect(W / 2 - d / 2, H / 2 - d / 2, d, d)
	end

	local bande = math.Round(H * 0.055 * sortie((t - 0.1) / 0.8))
	if bande > 0 then
		surface.SetDrawColor(6, 19, 24, 240)
		surface.DrawRect(0, 0, W, bande)
		surface.DrawRect(0, H - bande, W, bande)
	end

	local t0 = ply:GetNW2Float("kvn_mort_t0", 0)
	if t0 <= 0 then return end
	local fin = ply:GetNW2Float("kvn_mort_fin", 0)
	local maintenant = CurTime()
	local enPrison = fin < 0
	local reste = enPrison and math.huge or math.max(0, fin - maintenant)
	local pret = not enPrison and reste <= 0
	if pret and not E.pret then
		E.pret = RealTime()
		surface.PlaySound("garrysmod/ui_return.wav")
	elseif not pret then
		E.pret = nil
	end

	local medecins = KvnMort.NombreMedecins(ply)
	local rel = ply:GetNW2Float("kvn_mort_rel", 0)

	local soin = rel > 0 and KvnMort.Soigneur(ply) ~= nil
	local progresSoin = soin and math.Clamp((maintenant - rel) / C.DureeCharge, 0, 1) or 0


	local function entree(retard) local k = sortie((t - 0.35 - retard) / 0.55) return k, (1 - k) * 18 * s end
	local cx = W / 2
	local basBloc = H - bande - 64 * s


	local kI, dI = entree(0.24)
	local yInfo = basBloc - 26 * s + dI
	local info, pastille
	if soin then
		info, pastille = "Un médecin te relève", CO.vert
	elseif enPrison then
		info, pastille = "Tu réapparaîtras à la fin de ta peine", CO.corail
	else
		info, pastille = libelleMedecins(medecins), medecins > 0 and CO.vert or A(CO.craie, 90)
	end
	surface.SetFont("KvnMort.Info")
	local wI, hI = surface.GetTextSize(info)
	local p = 9 * s
	local xI = cx - (wI + p + 10 * s) / 2
	local pouls = (medecins > 0 or soin) and (0.55 + 0.45 * math.abs(math.sin(RealTime() * 2.2))) or 1
	if MAT.halo and (medecins > 0 or soin) then
		surface.SetMaterial(MAT.halo)
		surface.SetDrawColor(A(pastille, 110 * kI * pouls))
		surface.DrawTexturedRect(xI + p / 2 - 12 * s, yInfo + hI / 2 - 12 * s, 24 * s, 24 * s)
	end
	arrondi(xI, yInfo + hI / 2 - p / 2, p, p, A(pastille, 255 * kI))
	texte(info, "KvnMort.Info", xI + p + 10 * s, yInfo, A(CO.craie, 170 * kI), 0, 0, 120 * kI)


	local kB = entree(0.16)
	local largeur, epaisseur = 300 * s, math.max(2, math.Round(4 * s))
	local yBarre = yInfo - 22 * s
	local total = math.max(1, fin - t0)
	local cible = soin and progresSoin or (enPrison and 0 or math.Clamp((maintenant - t0) / total, 0, 1))
	E.barre = approche(E.barre, cible, soin and 20 or 6, dt)
	local kPret = E.pret and sortie((RealTime() - E.pret) / 0.5) or 0
	local aBarre = kB * (soin and 1 or (1 - kPret))
	if aBarre > 0.01 then
		arrondi(cx - largeur / 2, yBarre, largeur, epaisseur, A(CO.craie, 38 * aBarre))
		local w = math.max(epaisseur, largeur * E.barre)
		arrondi(cx - largeur / 2, yBarre, w, epaisseur, A(soin and CO.vert or CO.lagon, 255 * aBarre))
	end


	local kC, dC = entree(0.08)
	surface.SetFont("KvnMort.Chrono")
	local _, hC = surface.GetTextSize("0")
	local yChrono = yBarre - hC - 2 * s + dC
	if enPrison then
		chrono("--:--", cx, yChrono, A(CO.craie, 120 * kC), 110 * kC)
	elseif kPret < 1 then
		local n = math.ceil(reste)
		local aC = kC * (1 - kPret)
		chrono(string.format("%d:%02d", math.floor(n / 60), n % 60), cx, yChrono - kPret * 14 * s, A(CO.craie, 255 * aC), 150 * aC)
	end
	if kPret > 0 then

		local respire = 0.82 + 0.18 * (0.5 + 0.5 * math.sin((RealTime() - E.pret) * 3))
		local yA = yChrono + hC / 2 + (1 - kPret) * 16 * s
		surface.SetFont("KvnMort.Touche")
		local wT, hT = surface.GetTextSize("ESPACE")
		local tw, th = wT + 26 * s, hT + 12 * s
		surface.SetFont("KvnMort.Action")
		local wA, hA = surface.GetTextSize("pour réapparaître")
		local ecart = 16 * s
		local x0 = cx - (tw + ecart + wA) / 2

		draw.RoundedBox(math.Round(10 * s), math.Round(x0), math.Round(yA - th / 2 + 4 * s), math.Round(tw), math.Round(th), A(CO.encre, 230 * kPret))
		draw.RoundedBox(math.Round(10 * s), math.Round(x0), math.Round(yA - th / 2), math.Round(tw), math.Round(th), A(CO.lagon, 255 * kPret * respire))
		texte("ESPACE", "KvnMort.Touche", x0 + tw / 2, yA, A(CO.encre, 255 * kPret), 0.5, 0.5)
		texte("pour réapparaître", "KvnMort.Action", x0 + tw + ecart, yA, A(CO.craie, 255 * kPret), 0, 0.5, 150 * kPret)
	end


	local kS, dS = entree(0)
	local titre = (medecins > 0 or soin) and "TU ES À TERRE" or "TU ES MORT"
	surface.SetFont("KvnMort.Sur")
	local _, hS = surface.GetTextSize("T")
	texteEspace(titre, "KvnMort.Sur", cx, yChrono - hS + 6 * s + dS - dC, A(CO.lagon, 255 * kS), 4 * s, 140 * kS)
end




local TMP = Color(0, 0, 0, 0)
local function coul(c, a)
	TMP.r, TMP.g, TMP.b, TMP.a = c.r, c.g, c.b, a
	return TMP
end

local function rond(cx, cy, r, c, a)
	local d = math.Round(r * 2)
	draw.RoundedBox(math.floor(d / 2), math.Round(cx - r), math.Round(cy - r), d, d, coul(c, a))
end


local function ecrire(t, police, x, y, c, a, ax, ay, ombre)
	surface.SetFont(police)
	local w, h = surface.GetTextSize(t)
	x = math.Round(x - w * (ax or 0))
	y = math.Round(y - h * (ay or 0))
	if ombre and ombre > 0 then
		surface.SetTextColor(CO.profond.r, CO.profond.g, CO.profond.b, ombre)
		surface.SetTextPos(x, y + math.Round(2 * s))
		surface.DrawText(t)
	end
	surface.SetTextColor(c.r, c.g, c.b, a)
	surface.SetTextPos(x, y)
	surface.DrawText(t)
	return w, h
end



local ECLAIR = {}
do
	local p = { { 2, -20 }, { -10, 3 }, { 0, 3 }, { -3, 20 }, { 10, -4 }, { 0, -4 } }
	for _, t in ipairs({ { 1, 2, 6 }, { 2, 3, 6 }, { 3, 4, 5 }, { 3, 5, 6 } }) do
		local a, b, c = p[t[1]], p[t[2]], p[t[3]]
		if (b[1] - a[1]) * (c[2] - a[2]) - (b[2] - a[2]) * (c[1] - a[1]) < 0 then b, c = c, b end
		ECLAIR[#ECLAIR + 1] = { a[1], a[2], b[1], b[2], c[1], c[2] }
	end
end
local TRI = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function eclair(cx, cy, k, c, a)
	draw.NoTexture()
	surface.SetDrawColor(c.r, c.g, c.b, a)
	local t1, t2, t3 = TRI[1], TRI[2], TRI[3]
	for i = 1, #ECLAIR do
		local e = ECLAIR[i]
		t1.x, t1.y = cx + e[1] * k, cy + e[2] * k
		t2.x, t2.y = cx + e[3] * k, cy + e[4] * k
		t3.x, t3.y = cx + e[5] * k, cy + e[6] * k
		surface.DrawPoly(TRI)
	end
end

local function eclairCerne(cx, cy, k, c, a, ep)
	for dx = -1, 1, 2 do
		for dy = -1, 1, 2 do eclair(cx + dx * ep, cy + dy * ep, k, CO.profond, a) end
	end
	eclair(cx, cy, k, c, a)
end


local TXT_CHARGE, TXT_RECHARGE = {}, {}
for n = 1, math.ceil(C.DureeCharge) do TXT_CHARGE[n] = "maintenu : charge… " .. n .. " s" end
for n = 1, math.ceil(C.Recharge) do TXT_RECHARGE[n] = "Recharge… " .. n .. " s" end





local REP = { n = 0 }
for i = 1, C.ReperesMax do REP[i] = { v = NULL, pos = Vector(), m = 0, a = 0, nom = "", dist = "" } end
local HAUT_REPERE = 34

local function inserer(v, centre, m)
	local n, max = REP.n, C.ReperesMax
	if n >= max and m >= REP[n].m then return end
	local i = n < max and n + 1 or n
	local place = REP[i]
	while i > 1 and REP[i - 1].m > m do
		REP[i] = REP[i - 1]
		i = i - 1
	end
	REP[i] = place
	place.v, place.m = v, m
	place.pos:Set(centre)
	place.pos.z = place.pos.z + HAUT_REPERE
	if n < max then REP.n = n + 1 end
end

local function majReperes(ply)
	REP.n = 0
	local oeil = ply:EyePos()
	local f0, f1 = C.RepereFondu[1], C.RepereFondu[2]
	local p0, p1 = C.RepereProche[1], C.RepereProche[2]
	for _, v in player.Iterator() do
		if v ~= ply and KvnMort.EstATerre(v) then
			local centre = centreCorps(v)
			local m = oeil:Distance(centre) * C.MetresParUnite
			if m < f1 then inserer(v, centre, m) end
		end
	end
	for i = 1, REP.n do
		local r = REP[i]
		r.a = (1 - math.Clamp((r.m - f0) / (f1 - f0), 0, 1)) * math.Clamp((r.m - p0) / (p1 - p0), 0, 1)
		r.nom = r.v:Nick()
		r.dist = math.floor(r.m + 0.5) .. " m"
	end
end


local FLECHE = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function dessinerRepere(r, x, y)
	local a = r.a
	surface.SetFont("KvnMort.RepNom")
	local wN = surface.GetTextSize(r.nom)
	surface.SetFont("KvnMort.RepDist")
	local wD = surface.GetTextSize(r.dist)
	local h = math.Round(34 * s)
	local w = math.Round(6 * s + 24 * s + 8 * s + wN + 8 * s + wD + 14 * s)
	local fh, fw = 9 * s, 8 * s
	local x0, y0 = math.Round(x - w / 2), math.Round(y - fh - 4 * s - h)

	if MAT.halo then
		surface.SetMaterial(MAT.halo)
		surface.SetDrawColor(CO.profond.r, CO.profond.g, CO.profond.b, 120 * a)
		surface.DrawTexturedRect(x0 - 24 * s, y0 - 10 * s, w + 48 * s, h + 34 * s)
	end
	local b = math.max(1, math.Round(2 * s))
	draw.RoundedBox(math.floor(h / 2), x0, y0, w, h, coul(CO.profond, 240 * a))
	draw.RoundedBox(math.floor(h / 2) - b, x0 + b, y0 + b, w - 2 * b, h - 2 * b, coul(CO.encre, 235 * a))
	local q1, q2, q3 = FLECHE[1], FLECHE[2], FLECHE[3]
	q1.x, q1.y = x - fw, y - fh
	q2.x, q2.y = x + fw, y - fh
	q3.x, q3.y = x, y
	draw.NoTexture()
	surface.SetDrawColor(CO.encre.r, CO.encre.g, CO.encre.b, 235 * a)
	surface.DrawPoly(FLECHE)

	local ix, iy = x0 + 6 * s + 12 * s, y0 + h / 2
	rond(ix, iy, 12 * s, CO.corail, 255 * a)
	local bl, be = math.Round(11 * s), math.max(2, math.Round(3.4 * s))
	surface.SetDrawColor(CO.craie.r, CO.craie.g, CO.craie.b, 255 * a)
	surface.DrawRect(math.Round(ix - bl / 2), math.Round(iy - be / 2), bl, be)
	surface.DrawRect(math.Round(ix - be / 2), math.Round(iy - bl / 2), be, bl)

	local tx = x0 + 6 * s + 24 * s + 8 * s
	ecrire(r.nom, "KvnMort.RepNom", tx, y0 + h / 2, CO.craie, 255 * a, 0, 0.5)
	ecrire(r.dist, "KvnMort.RepDist", tx + wN + 8 * s, y0 + h / 2 + 1 * s, CO.lagon, 255 * a, 0, 0.5)
end

local function dessinerReperes(masque)
	for i = 1, REP.n do
		local r = REP[i]
		if r.a > 0.01 and r.v ~= masque and IsValid(r.v) and not r.v:Alive() then
			local e = r.pos:ToScreen()
			if e.visible then dessinerRepere(r, e.x, e.y) end
		end
	end
end



local VISEE = { cible = NULL }
local inv = { a = 0, cible = NULL, nom = "" }

local tick = 0
timer.Create("kvn_mort_medecin", 0.05, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if not ply:Alive() or not KvnMort.EstMedecin(ply) then
		VISEE.cible = NULL
		REP.n = 0
		return
	end
	VISEE.cible = KvnMort.CibleMedecin(ply) or NULL
	tick = tick + 1
	if tick % 2 == 0 then majReperes(ply) end
end)


local function pilule(cx, y, txt, souris, a)
	surface.SetFont("KvnMort.Pilule")
	local tw = surface.GetTextSize(txt)
	local h = math.Round(32 * s)
	local ms = souris and 30 * s or 0
	local w = math.Round(24 * s + ms + tw)
	local x = math.Round(cx - w / 2)
	y = math.Round(y)
	draw.RoundedBox(math.Round(10 * s), x, y, w, h, coul(CO.encre, 232 * a))
	local tx = x + 12 * s
	if souris then
		local sx, sy = math.Round(tx), math.Round(y + h / 2 - 14 * s)
		local sw, sh = math.Round(22 * s), math.Round(28 * s)
		local b = math.max(1, math.Round(2 * s))
		draw.RoundedBox(math.floor(sw / 2), sx, sy, sw, sh, coul(CO.craie, 255 * a))
		draw.RoundedBox(math.floor(sw / 2) - b, sx + b, sy + b, sw - 2 * b, sh - 2 * b, coul(CO.encre, 255 * a))
		draw.RoundedBoxEx(math.Round(4 * s), sx + b + 1, sy + b + 1, math.Round(7 * s), math.Round(10 * s),
			coul(CO.turquoise, 255 * a), true, false, false, false)
		tx = tx + ms
	end
	ecrire(txt, "KvnMort.Pilule", tx, y + h / 2, CO.craie, 255 * a, 0, 0.5)
end

local function dessinerViseur(ply, w)
	local cx, cy = math.Round(ScrW() / 2), math.Round(ScrH() / 2)
	local t = CurTime()
	local dt = math.min(RealFrameTime(), 0.1)
	local t0 = w and w:GetChargeT0() or 0
	local pretA = w and w:GetPretA() or 0
	local chocT = w and w:GetChocT() or 0
	local kChoc = (chocT > 0 and t >= chocT) and 1 - math.Clamp((t - chocT) / 0.8, 0, 1) or 0
	local cible = VISEE.cible
	if t0 > 0 and IsValid(w:GetCible()) then cible = w:GetCible() end
	if IsValid(cible) and cible ~= inv.cible then inv.cible, inv.nom = cible, cible:Nick() end
	inv.a = approche(inv.a, (IsValid(cible) or kChoc > 0) and 1 or 0, IsValid(cible) and 16 or 9, dt)
	local a = inv.a


	if w and a < 0.98 then
		rond(cx, cy, 3.5 * s, CO.profond, 190 * (1 - a))
		rond(cx, cy, 2 * s, CO.craie, 235 * (1 - a))
	end
	if a < 0.01 then return end

	if not w then

		pilule(cx, cy + 40 * s, "Sors ton défibrillateur", false, a)
		return
	end

	local enRecharge = t < pretA

	local autre = IsValid(cible) and KvnMort.Soigneur(cible)
	local prisAilleurs = IsValid(autre) and autre ~= ply


	local r = 40 * s
	anneau(cx, cy, r, 12 * s, 0, 360, CO.profond.r, CO.profond.g, CO.profond.b, 205 * a)
	anneau(cx, cy, r, 8 * s, 0, 360, CO.craie.r, CO.craie.g, CO.craie.b, 46 * a)
	local k, cp, ap = 0, CO.turquoise, 255 * a
	if kChoc > 0 then
		k, cp = 1, CO.etincelle
	elseif t0 > 0 then
		k = math.Clamp((t - t0) / C.DureeCharge, 0, 1)
	elseif enRecharge then
		k, cp, ap = math.Clamp(1 - (pretA - t) / C.Recharge, 0, 1), CO.craie, 110 * a
	end
	if k > 0 then
		anneau(cx, cy, r, 8 * s, 0, 360 * k, cp.r, cp.g, cp.b, ap)

		rond(cx, cy - r, 4 * s, cp, ap)
		local bout = math.rad(360 * k - 90)
		rond(cx + math.cos(bout) * r, cy + math.sin(bout) * r, 4 * s, cp, ap)
	end
	if kChoc > 0 then
		rond(cx, cy, 22 * s, CO.etincelle, 255 * a)
		eclair(cx, cy, s, CO.profond, 255 * a)
	else
		local ce = t0 > 0 and CO.etincelle or ((enRecharge or prisAilleurs) and CO.craie or CO.lagon)
		eclairCerne(cx, cy, s, ce, (enRecharge or prisAilleurs) and 140 * a or 255 * a, math.max(1, 1.5 * s))
	end


	local yNom = cy + 64 * s
	local _, hN = ecrire(inv.nom, "KvnMort.Cible", cx, yNom, CO.craie, 255 * a, 0.5, 0, 200 * a)
	local yP = yNom + hN + 6 * s
	if kChoc > 0 then
		pilule(cx, yP, "Choc !", false, a)
	elseif t0 > 0 then
		local n = math.Clamp(math.ceil(C.DureeCharge - (t - t0)), 1, #TXT_CHARGE)
		pilule(cx, yP, TXT_CHARGE[n], true, a)
	elseif prisAilleurs then
		pilule(cx, yP, "Un autre médecin s'en occupe", false, a)
	elseif enRecharge then
		local n = math.Clamp(math.ceil(pretA - t), 1, #TXT_RECHARGE)
		pilule(cx, yP, TXT_RECHARGE[n], false, a)
	else
		pilule(cx, yP, "Maintiens clic gauche", true, a)
	end
end


local function dessinerEtat(w)
	local t = CurTime()
	local pretA = w:GetPretA()
	local enRecharge = t < pretA
	local lw, lh = math.Round(260 * s), math.Round(44 * s)
	local x, y = math.Round(ScrW() / 2 - lw / 2), math.Round(ScrH() - 36 * s - lh)
	local b = math.max(1, math.Round(2 * s))
	draw.RoundedBox(math.Round(14 * s), x, y, lw, lh, coul(CO.profond, 235))
	draw.RoundedBox(math.Round(12 * s), x + b, y + b, lw - 2 * b, lh - 2 * b, coul(CO.encre, 235))
	local cy = y + lh / 2
	eclairCerne(x + 14 * s + 11 * s, cy, 0.45 * s, CO.etincelle, enRecharge and 150 or 255, math.max(1, s))
	ecrire(enRecharge and "Recharge…" or "Défibrillateur", "KvnMort.Etat", x + 14 * s + 22 * s + 10 * s, cy,
		CO.craie, enRecharge and 190 or 255, 0, 0.5)
	local k = enRecharge and math.Clamp(1 - (pretA - t) / C.Recharge, 0, 1) or 1
	local sw, sh, se = math.Round(10 * s), math.Round(18 * s), math.Round(3 * s)
	local sx = x + lw - math.Round(14 * s) - 4 * sw - 3 * se
	for i = 1, 4 do
		local plein = k >= i / 4
		local c, al = CO.craie, 51
		if plein then
			c, al = CO.turquoise, 255
		elseif k > (i - 1) / 4 then

			c, al = CO.turquoise, 90 + 90 * math.abs(math.sin(RealTime() * 5))
		end
		draw.RoundedBox(se, sx + (i - 1) * (sw + se), math.Round(cy - sh / 2), sw, sh, coul(c, al))
	end
end

local function dessinerMedecin(ply)
	if not KvnMort.EstMedecin(ply) then return end
	local w = ply:GetActiveWeapon()
	if not (IsValid(w) and w.KvnDefib) then w = nil end

	dessinerReperes(inv.a > 0.5 and inv.cible or nil)
	dessinerViseur(ply, w)
	if w then dessinerEtat(w) end
end



hook.Add("HUDPaint", "kvn_mort", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if E.actif then
		if not specte() then dessinerMort() end
	elseif ply:Alive() then
		dessinerMedecin(ply)
	end
end)


KvnMort._Etat = E
KvnMort._Medecin = { reperes = REP, visee = VISEE, invite = inv }

