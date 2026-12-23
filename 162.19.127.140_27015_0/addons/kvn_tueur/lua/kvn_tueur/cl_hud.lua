-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_hud.lua






















KvnTueur = KvnTueur or {}

local URGENT = 15 * 60
local ENTREE, SORTIE, CHANGE = 0.22, 0.16, 0.18
local ZONE, RANG = "tueur_contrat", 13.6


local nom, temps, urgent = nil, nil, false
local prochain = 0



local vu = { nom = nil, temps = nil, urgent = false, ln = 0, lt = 0 }
local part = { nom = nil, temps = nil, urgent = false, ln = 0, lt = 0 }
local l0, l1, tChange, tFondu = 0, 0, -10, -10
local apparue, sortie = -10, nil
local yAff, cachee = nil, true
local mesure

local function duree(sec)
	sec = math.max(0, math.floor(sec))
	local h, m = math.floor(sec / 3600), math.floor(sec % 3600 / 60)
	if h > 0 then return h .. " h " .. string.format("%02d", m) end
	if m > 0 then return m .. " min" end
	return sec .. " s"
end


local function calculer()
	local e = KvnTueur.Derniere and KvnTueur.Derniere.tueur
	nom, temps = nil, nil
	if not istable(e) or not istable(e.contrats) then return end
	local ecart = (tonumber(e.heure) or os.time()) - (e._recu or os.time())
	local maintenant = os.time() + ecart
	local mieux
	for _, c in ipairs(e.contrats) do
		if c.mien and c.etat == "accepte" and c.fin and (not mieux or c.fin < mieux.fin) then mieux = c end
	end
	if not mieux then return end
	nom = tostring(istable(mieux.cible) and mieux.cible.nom or "Cible")
	local reste = mieux.fin - maintenant
	temps = duree(reste)
	urgent = reste < URGENT
end





local function echelle() return KvnTueur.Natif.Echelle() end

local function policeNom(s) return KvnTueur.Police("serif", math.max(22, 18 / s), 400) end
local function policeTemps() return KvnTueur.Police("sans", 15, 400) end

local function remplir(c, n, tps, urg, fn, ft)
	c.nom, c.temps, c.urgent = n, tps, urg
	surface.SetFont(fn)
	c.ln = surface.GetTextSize(n)
	c.lt = KvnTueur.Natif.LargeurChiffres(tps, ft)
end

local function largeur(c, s)
	return 2 * math.Round(16 * s) + math.max(4, math.Round(6 * s)) + 3 * math.Round(12 * s) + 1 + c.ln + c.lt
end

local function courante(t)
	local q = math.Clamp((t - tChange) / CHANGE, 0, 1)
	return l0 + (l1 - l0) * (1 - (1 - q) ^ 3)
end





local LETTRES = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 éèêëàâäçùûüîïôöœÉÈÊÀÂÇÙÛÎÔŒ'’-."
local pret = false
local function preparer()
	local P = KvnTueur.Polices
	if pret or not (P and P.Chauffer and KvnTueur.Natif and KvnTueur.Natif.ChaufferPoint) then return end
	pret = true
	P.Chauffer("serif", math.max(22, 18 / echelle()), 400, nil, LETTRES)
	P.Chauffer("sans", 15, 400, nil, "0123456789 hmins")
	KvnTueur.Natif.ChaufferPoint(6)
end

hook.Add("KvnTueur_Poussee", "KvnTueur_Hud", function(n, d)
	if n == "tueur" and istable(d) then
		d._recu = os.time()
		prochain = 0
		preparer()
	end
end)
hook.Add("KvnTueur_PolicesRefaites", "KvnTueur_Hud", function()
	prochain, mesure, pret = 0, nil, false
	if KvnTueur.EstTueur and KvnTueur.EstTueur(LocalPlayer()) then preparer() end
end)





local function contenu(c, x, l, cy, a, s, fn, ft, point, ap)
	local N, T = KvnTueur.Natif, KvnTueur.Teinte
	local pad, ec, pt = math.Round(16 * s), math.Round(12 * s), math.max(4, math.Round(6 * s))
	if point then
		N.Point(x + pad + pt / 2, cy, 6, c.urgent and T.Rouge or T.Ivoire, (c.urgent and 1 or 0.55) * ap, c.urgent)
	end
	local cx = x + pad + pt + ec
	N.Texte(c.nom, fn, cx, cy - 1, T.Ivoire, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
	surface.SetDrawColor(N.A(T.Ivoire, 0.18 * a))
	surface.DrawRect(math.Round(cx + c.ln + ec), math.Round(cy - 7 * s), 1, math.Round(14 * s))

	N.Chiffres(c.temps, ft, x + l - pad, cy, c.urgent and T.Rouge or T.GrisVerre, a, TEXT_ALIGN_RIGHT)
end

hook.Add("HUDPaint", "KvnTueur_Hud", function()
	local ply = LocalPlayer()
	local montre = IsValid(ply) and ply:Alive() and KvnTueur.EstTueur(ply) and KvnTueur.Police ~= nil
		and not (KvnTueur.Jumelles and KvnTueur.Jumelles.Active and KvnTueur.Jumelles.Active())
	local Tab = KvnTueur.Tab
	if montre and Tab and ((Tab.Etat and Tab.Etat() ~= "ferme") or (Tab.Ouverte and Tab.Ouverte())) then montre = false end
	if not montre then
		cachee, yAff = true, nil
		return
	end
	local t = RealTime()
	if t >= prochain then prochain = t + 1 calculer() end
	local N, T = KvnTueur.Natif, KvnTueur.Teinte
	local s = echelle()
	local fn, ft = policeNom(s), policeTemps()
	if mesure ~= fn then

		mesure = fn
		if vu.nom then remplir(vu, vu.nom, vu.temps, vu.urgent, fn, ft) end
		part.nom = nil
		l0 = vu.nom and largeur(vu, s) or 0
		l1, tChange = l0, -10
	end


	if nom then
		if not vu.nom or sortie then
			remplir(vu, nom, temps, urgent, fn, ft)
			l0 = largeur(vu, s)
			l1, tChange, apparue, sortie, part.nom = l0, -10, t, nil, nil
		elseif nom ~= vu.nom then
			part.nom, part.temps, part.urgent, part.ln, part.lt = vu.nom, vu.temps, vu.urgent, vu.ln, vu.lt
			l0 = courante(t)
			remplir(vu, nom, temps, urgent, fn, ft)
			l1, tChange, tFondu = largeur(vu, s), t, t
		elseif temps ~= vu.temps or urgent ~= vu.urgent then
			local avant = largeur(vu, s)
			remplir(vu, nom, temps, urgent, fn, ft)
			local apres = largeur(vu, s)
			if apres ~= avant then l0, l1, tChange = courante(t), apres, t end
		end
	elseif vu.nom and not sortie then
		sortie = t
	end
	if not vu.nom then return end
	if cachee then cachee, apparue, yAff = false, t, nil end

	local a = math.Clamp((t - apparue) / ENTREE, 0, 1)
	a = 1 - (1 - a) ^ 3
	if sortie then
		local k = 1 - (t - sortie) / SORTIE
		if k <= 0 then
			vu.nom, part.nom, sortie = nil, nil, nil
			return
		end
		a = a * k
	end
	local q = math.Clamp((t - tChange) / CHANGE, 0, 1)
	local l = math.Round(l0 + (l1 - l0) * (1 - (1 - q) ^ 3))


	local f = math.Clamp((t - tFondu) / CHANGE, 0, 1)
	if f >= 1 then part.nom = nil end
	local fPart = 1 - (1 - math.Clamp(2 * f, 0, 1)) ^ 3
	local fVu = 1 - (1 - math.Clamp(2 * f - 1, 0, 1)) ^ 3
	local anime = q < 1 or part.nom ~= nil
	local h = math.max(math.Round(36 * s), math.ceil((KvnTueur.Polices.Capitales[fn] or 0) + 16))


	local x, y = math.Round(ScrW() / 2 - l / 2), math.Round(16 * s)
	local Z = KAVEN and KAVEN.Zones
	if Z and isfunction(Z.Sous) and isfunction(Z.Poser) then
		y = Z.Sous(ZONE, x, y, l, h, RANG, math.Round(8 * s))
		Z.Poser(ZONE, x, y, l, h, RANG)
	end
	yAff = yAff and (yAff + (y - yAff) * (1 - math.exp(-12 * FrameTime()))) or y
	local ya = math.Round(yAff)

	N.Verre(x, ya, l, h, a, nil, vu.urgent and T.Rouge or nil)
	local cy = ya + h / 2
	if anime then render.SetScissorRect(x, ya, x + l, ya + h, true) end
	if part.nom then contenu(part, x, l, cy, a * (1 - fPart), s, fn, ft, false) end
	contenu(vu, x, l, cy, part.nom and a * fVu or a, s, fn, ft, true, a)
	if anime then render.SetScissorRect(0, 0, 0, 0, false) end
	KvnTueur.HudBas, KvnTueur.HudBasImage = ya + h, FrameNumber()
end)

