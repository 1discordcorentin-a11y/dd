-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/86-noms.lua


















































































local I = KAVEN.Interface

KAVEN.Noms = KAVEN.Noms or {}
local N = KAVEN.Noms




N.Masques = {}

local PORTEE = 600
local PLEIN = 350
local PROCHE = 40
local PRES, K_LOIN = 150, 0.74
local HAUT = 12
local MAX, MIN = 20, 8
local BUDGET = 0.0001
local RELEVE = 0.2
local RELIRE = 1
local OS_RELU = 0.2
local APPARITION = 0.2
local RICHE_DIST, RICHE_MAX = 300, 4





local TAILLE = 18
local NOM_MAX = 300
local TAILLE_GRADE = 12

local POLICE, HALO, AURA = "Kaven.Nom", "Kaven.Nom.Halo", "Kaven.Nom.Aura"
local POLICE_GRADE, HALO_GRADE = "Kaven.Nom.Grade", "Kaven.Nom.Grade.Halo"
local POLICE_CODE, HALO_CODE = "Kaven.Nom.Code", "Kaven.Nom.Code.Halo"
local TAILLE_CODE = 16

local PORTEE2 = PORTEE * PORTEE
local RICHE2 = RICHE_DIST * RICHE_DIST



local function ancrage(ply)
	if ply:InVehicle() then
		local px, py, pz = ply:GetPos():Unpack()
		local hx, hy, hz = ply:EyePos():Unpack()
		return hx - px, hy - py, hz + 4 - pz
	end
	return 0, 0, ply:GetViewOffset().z + 4
end






local CRAIE = { 255, 255, 255 }
local OMBRE = { 0, 8, 12, 170 }

local GRADE_ARGENT = { 200, 214, 234 }
local GRADE_OR = { 240, 196, 96 }

local OR_GIGN = { 232, 196, 106 }


local STYLE_DE = { ["Carte Gold"] = "gold", ["Carte Platine"] = "platine", ["Carte Black"] = "black" }
local STYLES = {
	gold = {
		arrets = { { 248, 225, 154 }, { 245, 195, 74 }, { 217, 167, 58 } },
		uni = { 245, 195, 74 },
		reflet = { 255, 250, 228 },
	},
	platine = {


		arrets = { { 236, 244, 250 }, { 150, 178, 198 }, { 212, 226, 236 } },
		uni = { 176, 198, 214 },
		reflet = { 255, 255, 255 },
	},
	black = {
		arrets = { { 255, 211, 110 }, { 255, 211, 110 }, { 255, 211, 110 } },
		uni = { 255, 211, 110 },
		irise = 1,
	},
}
N.Styles = STYLES


local IRISE = { { 255, 122, 198 }, { 255, 211, 110 }, { 122, 242, 214 }, { 138, 180, 255 } }
local VITESSE_IRISE = 0.12
local ETENDUE_IRISE = 1


local REFLET_PERIODE, REFLET_DUREE, REFLET_LARGEUR = 5, 1.1, 0.24

local function lisse(x) return x * x * (3 - 2 * x) end


function N.Irise(p)
	p = (p % 1) * 4
	local i = math.floor(p)
	local f = lisse(p - i)
	local a, b = IRISE[i + 1], IRISE[(i + 1) % 4 + 1]
	return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f
end


function N.Degrade(arrets, u)
	local a, b, f
	if u < 0.55 then a, b, f = arrets[1], arrets[2], u / 0.55
	else a, b, f = arrets[2], arrets[3], (u - 0.55) / 0.45 end
	f = math.Clamp(f, 0, 1)
	return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f
end


function N.Reflet(u, t, g)
	local ph = (t + g * REFLET_PERIODE) % REFLET_PERIODE
	if ph > REFLET_DUREE then return 0 end
	local c = -REFLET_LARGEUR + ph / REFLET_DUREE * (1 + 2 * REFLET_LARGEUR)
	local f = 1 - math.abs(u - c) / REFLET_LARGEUR
	if f <= 0 then return 0 end
	return lisse(f) * 0.9
end


function N.Lettre(st, u, t, g)
	local r, v, b = N.Degrade(st.arrets, u)
	if st.irise then
		local ir, iv, ib = N.Irise(t * VITESSE_IRISE + g + u * ETENDUE_IRISE)
		local m = st.irise
		return r + (ir - r) * m, v + (iv - v) * m, b + (ib - b) * m
	end
	local f = N.Reflet(u, t, g)
	if f > 0 then
		local c = st.reflet
		r, v, b = r + (c[1] - r) * f, v + (c[2] - v) * f, b + (c[3] - b) * f
	end
	return r, v, b
end


function N.Uni(st, t, g)
	local c = st.uni
	if st.irise then
		local ir, iv, ib = N.Irise(t * VITESSE_IRISE + g)
		local m = st.irise
		return c[1] + (ir - c[1]) * m, c[2] + (iv - c[2]) * m, c[3] + (ib - c[3]) * m
	end
	return c[1], c[2], c[3]
end



local hauteur, hauteurGrade, hauteurCode = 21, 14, 19
local etats = setmetatable({}, { __mode = "k" })




local function polices()
	local famille, poids = "Kaven Texte Gras", 400
	local P = KAVEN.Polices
	for _, f in ipairs(P and P.Absentes or {}) do
		if f == famille then famille, poids = "Segoe UI", 700 end
	end
	local facteur = P and P.Facteurs and P.Facteurs["Kaven Texte Gras"] or 1.251
	local e = math.Clamp(ScrH() / 1080, 0.7, 2)
	local taille = math.max(10, math.Round(TAILLE * e * facteur))

	surface.CreateFont(POLICE, { font = famille, size = taille, weight = poids, antialias = true, extended = true })

	surface.CreateFont(HALO, { font = famille, size = taille, weight = poids, antialias = true, extended = true,
		blursize = math.max(3, math.Round(4 * e)) })

	surface.CreateFont(AURA, { font = famille, size = taille, weight = poids, antialias = true, extended = true,
		blursize = math.max(4, math.Round(7 * e)) })

	local tg = math.max(9, math.Round(TAILLE_GRADE * e * facteur))
	surface.CreateFont(POLICE_GRADE, { font = famille, size = tg, weight = poids, antialias = true, extended = true })
	surface.CreateFont(HALO_GRADE, { font = famille, size = tg, weight = poids, antialias = true, extended = true,
		blursize = math.max(2, math.Round(3 * e)) })

	local tc = math.max(10, math.Round(TAILLE_CODE * e * facteur))
	surface.CreateFont(POLICE_CODE, { font = famille, size = tc, weight = poids, antialias = true, extended = true })
	surface.CreateFont(HALO_CODE, { font = famille, size = tc, weight = poids, antialias = true, extended = true,
		blursize = math.max(3, math.Round(4 * e)) })
	hauteurCode = draw.GetFontHeight(POLICE_CODE) or tc
	hauteur = draw.GetFontHeight(POLICE) or taille
	hauteurGrade = draw.GetFontHeight(POLICE_GRADE) or tg
	for _, st in pairs(etats) do st.page = nil end
end
N.Police = function() return "Kaven Texte Gras" end
polices()
hook.Add("Kaven_PolicesRefaites", "kaven_noms", polices)
hook.Add("OnScreenSizeChanged", "kaven_noms", polices)





file.CreateDir("kvn_noms")
local cartes = {}
local function carte(style)
	local c = cartes[style]
	if c ~= nil then return c or nil end
	cartes[style] = false
	local T = KAVEN.NomsCartes and KAVEN.NomsCartes[style]
	if not T then return nil end
	local brut = util.Base64Decode(T[1])
	if not brut or #brut < 16 then return nil end
	local chemin = "kvn_noms/" .. style .. "_" .. util.CRC(T[1]) .. ".png"
	if file.Size(chemin, "DATA") ~= #brut then
		file.Write(chemin, brut)
		for _, f in ipairs(file.Find("kvn_noms/" .. style .. "_*.png", "DATA") or {}) do
			if "kvn_noms/" .. f ~= chemin then file.Delete("kvn_noms/" .. f) end
		end
	end
	local mat = Material("../data/" .. chemin, "smooth mips")
	if not mat or mat:IsError() then return nil end
	c = { mat = mat, haut = T[2] / 64, h = T[3] / 64 }
	cartes[style] = c
	return c
end







local GALON_U0, GALON_V0, GALON_U1, GALON_V1 = 20 / 128, 156 / 256, 108 / 128, 244 / 256


local galons = {}
local function nomImage(g)
	local C = KvnPolice and KvnPolice.Config
	if g == "colonel" then return C and C.Colonel and C.Colonel.insigne or "grade_8" end
	return C and C.Insignes and C.Insignes[g] or ("grade_" .. g)
end
local function galon(g)
	local m = galons[g]
	if m ~= nil then return m or nil end
	local base = nomImage(g)
	local motif = "^" .. string.gsub(base, "%p", "%%%0") .. "_%d+%.png$"
	for _, f in ipairs(file.Find("kvn_police/img/" .. base .. "_*.png", "DATA") or {}) do
		if string.match(f, motif) then
			local mat = Material("../data/kvn_police/img/" .. f, "smooth mips")
			if mat and not mat:IsError() then galons[g] = mat return mat end
		end
	end
	local D = KvnPolice and KvnPolice.Dessin
	local mat = D and D.Mat and D.Mat[base]
	if mat then return mat end
	return nil
end




local function estAgent(ply)
	local KP = KvnPolice
	if not (KP and isfunction(KP.TeamDe)) then return false end
	local t = ply:Team()
	return t == KP.TeamDe("policier") or t == KP.TeamDe("gipn") or t == KP.TeamDe("colonel") or t == KP.TeamDe("psig")
end


local function estGIGN(ply)
	local KP = KvnPolice
	return KP ~= nil and isfunction(KP.EstGIGN) and KP.EstGIGN(ply) == true
end
local function estColonel(ply)
	local KP = KvnPolice
	return KP ~= nil and isfunction(KP.EstColonelGIGN) and KP.EstColonelGIGN(ply) == true
end

local function estCommandantGN(ply)
	local KP = KvnPolice
	if not (KP and isfunction(KP.TeamDe)) then return false end
	local t = KP.TeamDe("commissaire")
	return t ~= nil and ply:Team() == t
end


local function nbGrades()
	local C = KvnPolice and KvnPolice.Config
	return C and C.Grades and #C.Grades or 12
end






local bacs, bacsDe = {}, nil
local function gradeBAC(ply)
	local KP = KvnPolice
	if not (KP and KP.Moi and KP.Moi.service) then return 0 end
	local liste = KP.Effectif
	if liste ~= bacsDe then
		bacsDe = liste
		for k in pairs(bacs) do bacs[k] = nil end
		for _, a in ipairs(istable(liste) and liste or {}) do
			if istable(a) and a.bac and isnumber(a.e) then bacs[a.e] = math.Clamp(math.floor(tonumber(a.grade) or 1), 1, nbGrades()) end
		end
	end
	local g = bacs[ply:EntIndex()]
	if not g then return 0 end
	local citoyen = (GAMEMODE and GAMEMODE.DefaultTeam) or TEAM_CITIZEN
	if citoyen and ply:Team() ~= citoyen then return 0 end
	return g
end







local function mettreEnPageGIGN(s)
	local KP = KvnPolice
	local C = KP and KP.Config
	surface.SetFont(POLICE_CODE)
	local code = s.code
	local espace = math.max(1, math.Round(hauteurCode * 0.16))
	local lettres, dx = s.cl or {}, s.cdx or {}
	local n, x = 0, 0
	for _, cp in utf8.codes(code) do
		local ch = utf8.char(cp)
		n = n + 1
		lettres[n], dx[n] = ch, x
		x = x + surface.GetTextSize(ch) + espace
	end
	for i = n + 1, #lettres do lettres[i], dx[i] = nil, nil end
	local tw = math.max(0, x - espace)

	local fl, fe = math.Round(hauteurCode * 0.9), math.Round(hauteurCode * 0.4)
	local fh = math.max(1, math.Round(hauteurCode * 0.075))
	local x0 = -math.Round(tw / 2)
	s.cl, s.cdx, s.cn, s.ctw = lettres, dx, n, tw

	local gnom
	if s.colonel then
		gnom = C and C.NomsMetiers and C.NomsMetiers.colonel or "Commandant du GIGN"
	else
		local info = s.grade and s.grade > 0 and KP and KP.InfoGrade and KP.InfoGrade(s.grade)
		gnom = info and info.nom or nil
	end
	if gnom and s.instr then gnom = gnom .. " · " .. (C and C.Instructeur and C.Instructeur.court or "Instructeur") end
	s.gnom = gnom
	local gy = -hauteurGrade
	if gnom then
		surface.SetFont(POLICE_GRADE)
		local gw = surface.GetTextSize(gnom)
		local gm = galon(s.colonel and "colonel" or s.grade)
		local gc = gm and math.Round(hauteurGrade * 0.86) or 0
		local ge = gm and math.Round(hauteurGrade * 0.32) or 0
		local gx0 = -math.Round((gc + ge + gw) / 2)
		s.gMat, s.gc = gm, gc
		s.gtx, s.gty = gx0 + gc + ge, gy
		s.gix, s.giy = gx0, gy + math.Round(hauteurGrade * 0.53 - gc / 2)
		s.gor = s.colonel == true
	else
		gy = 0
	end
	s.tx, s.ty = x0, gy - hauteurCode + math.Round(hauteurGrade * 0.12)
	local ym = s.ty + math.Round(hauteurCode * 0.56)
	s.f1x, s.f2x, s.fy, s.fl, s.fh = x0 - fe - fl, x0 + tw + fe, ym - math.floor(fh / 2), fl, fh
	s.nom, s.n, s.carteMat = code, 0, nil
	s.page = true
end

local function mettreEnPage(s)
	if s.code then return mettreEnPageGIGN(s) end
	surface.SetFont(POLICE)
	local e = ScrH() / 1080
	local nom = I.Tronquer(s.nomBrut, POLICE, NOM_MAX * e)
	local tw = surface.GetTextSize(nom)


	local c = s.carte and carte(s.carte)
	local cote, ecart = 0, 0
	if c then
		cote = math.Round(hauteur * 0.62 / c.h)
		ecart = math.Round(hauteur * 0.22)
	end
	local total = cote + ecart + tw
	local x0 = -math.Round(total / 2)
	s.nom, s.tw, s.carteMat = nom, tw, c and c.mat or nil
	s.tx, s.ty = x0 + cote + ecart, -hauteur
	s.cote = cote
	s.ix = x0
	s.iy = c and math.Round(-hauteur + hauteur * 0.54 - (c.haut + c.h / 2) * cote) or 0



	s.gnom = nil
	local info = s.grade and s.grade > 0 and KvnPolice and KvnPolice.InfoGrade and KvnPolice.InfoGrade(s.grade)

	if s.colonel then
		local C = KvnPolice and KvnPolice.Config
		info = { nom = C and C.NomsMetiers and C.NomsMetiers.colonel or "Commandant du GIGN" }
	elseif s.cdtgn then

		local C = KvnPolice and KvnPolice.Config
		info = { nom = C and C.NomsMetiers and C.NomsMetiers.commissaire or "Commandant de la Gendarmerie" }
	end
	local poste = s.colonel == true or s.cdtgn == true
	if info and info.nom then
		local gnom = s.bac and (info.nom .. " · BAC") or info.nom
		if s.instr and not s.bac then
			local C = KvnPolice and KvnPolice.Config
			gnom = gnom .. " · " .. (C and C.Instructeur and C.Instructeur.court or "Instructeur")
		end
		surface.SetFont(POLICE_GRADE)
		local gw = surface.GetTextSize(gnom)
		local gm = galon(poste and "colonel" or s.grade)
		local gc = gm and math.Round(hauteurGrade * 0.86) or 0
		local ge = gm and math.Round(hauteurGrade * 0.32) or 0
		local gx0 = -math.Round((gc + ge + gw) / 2)
		s.gnom, s.gMat, s.gc = gnom, gm, gc
		s.gtx = gx0 + gc + ge
		s.gty = -hauteur - hauteurGrade + math.Round(hauteur * 0.16)
		s.gix, s.giy = gx0, s.gty + math.Round(hauteurGrade * 0.53 - gc / 2)

		s.gor = poste
	end


	if s.carte then



		surface.SetFont(POLICE)
		local lettres, dx, u = s.lettres or {}, s.dx or {}, s.u or {}
		local n = 0
		for p, code in utf8.codes(nom) do
			local ch = utf8.char(code)
			if ch ~= " " then
				n = n + 1
				local avant = surface.GetTextSize(string.sub(nom, 1, p - 1))
				local l = surface.GetTextSize(ch)
				lettres[n], dx[n], u[n] = ch, avant, (avant + l / 2) / math.max(1, tw)
			end
		end
		for i = n + 1, #lettres do lettres[i], dx[i], u[i] = nil, nil, nil end
		s.lettres, s.dx, s.u, s.n = lettres, dx, u, n
	else
		s.n = 0
	end
	s.page = true
end



local masques = {}
local function resoudreMasques()
	for k in pairs(masques) do masques[k] = nil end
	for _, nom in ipairs(N.Masques) do
		local t = _G[nom]
		if isnumber(t) then masques[t] = true end
	end
end



local function siegeLibre(v)
	if v:GetNWBool("playerdynseat", false) then return true end
	return v:GetClass() == "prop_vehicle_prisoner_pod" and not IsValid(v:GetParent())
end


function N.Cache(ply, moi, vue)


	if ply:IsBot() then return "bot (leurre de l'anti-triche)" end
	if not ply:Alive() then return "mort" end
	if ply:IsDormant() then return "hors de portee reseau" end
	if ply:GetNoDraw() then return "invisible" end
	if ply:GetObserverMode() ~= OBS_MODE_NONE then return "spectateur ou assomme" end
	local rm = ply:GetRenderMode()
	if rm == RENDERMODE_NONE or ((rm == RENDERMODE_TRANSALPHA or rm == RENDERMODE_TRANSCOLOR) and ply:GetColor().a == 0) then
		return "invisible"
	end
	if ply.sam_get_nwvar and ply:sam_get_nwvar("cloaked") == true then return "invisible (cloak)" end
	if vue and ply == vue then return "vu par ses yeux" end
	if ply == moi and not moi:ShouldDrawLocalPlayer() then return "soi, 1re personne" end
	if ply:InVehicle() then
		local v = ply:GetVehicle()
		if IsValid(v) and not siegeLibre(v) then return "en vehicule" end
	end
	if masques[ply:Team()] then return "masque" end
	return nil
end



local liste = {}
local cand = {}
local suivante = {}
local plafond = MAX
local richeMax = RICHE_MAX
local actif = false
local vue = { frame = -1000, origine = Vector(), fov = 75 }
local cout = { moyen = 0, pire = 0, pireDepuis = 0, dessines = 0 }
N.Liste = liste

local drawhud = GetConVar("cl_drawhud")
local fovVoulu = GetConVar("fov_desired")
local iterer = player.Iterator or function() return ipairs(player.GetAll()) end

local function etat(ply)
	local s = etats[ply]
	if not s then
		s = { ply = ply, k = 0, cible = 0, relu = 0, osT = 0, d2 = 0,
			graine = (ply:EntIndex() * 0.6180339) % 1, ancre = Vector() }
		etats[ply] = s
	end
	return s
end

local function plusProche(a, b) return a.d2 < b.d2 end

local function releve()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local t = RealTime()


	if cout.moyen > BUDGET then
		plafond = math.max(MIN, plafond - 2)
		richeMax = 0
	elseif cout.moyen < BUDGET * 0.6 then
		plafond = math.min(MAX, plafond + 1)
		richeMax = RICHE_MAX
	end

	actif = not (drawhud and not drawhud:GetBool())
	if actif then
		local arme = moi:GetActiveWeapon()
		if IsValid(arme) and arme:GetClass() == "gmod_camera" then actif = false end
	end
	if actif and hook.Run("HUDShouldDraw", "KavenNoms") == false then actif = false end

	resoudreMasques()
	local S = KvnStaff
	local equipeStaff = S and isfunction(S.Team) and S.Team() or nil
	local V = KAVEN.VIP

	local ox, oy, oz
	if FrameNumber() - vue.frame < 30 then ox, oy, oz = vue.origine:Unpack() else ox, oy, oz = moi:EyePos():Unpack() end

	local pv = GetViewEntity()
	if pv == moi then pv = nil end
	if moi:GetObserverMode() == OBS_MODE_IN_EYE then pv = moi:GetObserverTarget() end

	local n = 0
	if actif then
		for _, ply in iterer() do
			local x, y, z = ply:GetPos():Unpack()
			local dx, dy, dz = x - ox, y - oy, z + 60 - oz
			local d2 = dx * dx + dy * dy + dz * dz
			if d2 < PORTEE2 then
				local s = etat(ply)
				s.pourquoi = N.Cache(ply, moi, pv)
				s.d2 = d2
				if not s.pourquoi then
					n = n + 1
					cand[n] = s
				end
			end
		end
	end
	for i = n + 1, #cand do cand[i] = nil end
	table.sort(cand, plusProche)


	local garde = math.min(n, plafond)
	local riches = 0
	for i = 1, n do
		local s = cand[i]
		if i <= garde then
			s.cible = 1
			s.garde = true
			local ply = s.ply
			if t >= s.relu then
				s.relu = t + RELIRE
				local nom = I.Propre(ply:Nick())
				local palier = V and V.Palier and V.Palier(ply)
				local style = palier and STYLE_DE[palier] or nil
				local grade = estAgent(ply) and ply:GetNW2Int("kvn_grade", 0) or 0
				local bac = false
				if grade <= 0 then
					grade = gradeBAC(ply)
					bac = grade > 0
				end

				local gign = estGIGN(ply)
				local code = gign and ply:GetNW2String("kvn_pol_code", "") or ""
				if code == "" then code = nil end
				local colonel = estColonel(ply)
				local cdtgn = estCommandantGN(ply)
				local instr = not bac and estAgent(ply) and ply:GetNW2Bool("kvn_pol_instr", false) or false
				if code then style = nil end
				local cle = (colonel or cdtgn) and "colonel" or grade

				if nom ~= s.nomBrut or style ~= s.carte or grade ~= s.grade or bac ~= s.bac or code ~= s.code
					or colonel ~= s.colonel or cdtgn ~= s.cdtgn or instr ~= s.instr
					or ((grade > 0 or colonel or cdtgn) and not galons[cle]) then
					s.nomBrut, s.carte, s.grade, s.bac, s.page = nom, style, grade, bac, nil
					s.code, s.colonel, s.cdtgn, s.instr = code, colonel, cdtgn, instr
				end
			end
			if not s.page then mettreEnPage(s) end
			s.staff = equipeStaff ~= nil and ply:Team() == equipeStaff
			s.riche = false
			if s.carte and riches < richeMax and s.d2 < RICHE2 then
				s.riche = true
				riches = riches + 1
			end
		else
			s.cible, s.garde = 0, false
		end
	end


	local m = 0
	for i = 1, garde do
		m = m + 1
		suivante[m] = cand[i]
	end
	for _, s in ipairs(liste) do
		if not s.garde then s.cible = 0 end
		if s.cible == 0 and s.k > 0 and IsValid(s.ply) then
			m = m + 1
			suivante[m] = s
		end
	end
	for i = m + 1, #suivante do suivante[i] = nil end
	for i = 1, m do liste[i] = suivante[i] end
	for i = m + 1, #liste do liste[i] = nil end

	for i = 1, garde do cand[i].garde = false end
end
timer.Create("kaven_noms", RELEVE, 0, function() releve() end)





hook.Add("RenderScene", "kaven_noms", function(origine, _, fov)
	vue.frame = FrameNumber()
	vue.origine:Set(origine)
	if isnumber(fov) then vue.fov = fov end
end)





local PASSES_GIGN = 3
local LISERE = { { -1, -1 }, { 0, -1 }, { 1, -1 }, { -1, 0 }, { 1, 0 }, { -1, 1 }, { 0, 1 }, { 1, 1 } }
local LISERE_COULEUR = { 6, 10, 14, 235 }

local function dessinerGrade(s, a)
	local gx, gy, gnom = s.gtx, s.gty, s.gnom
	surface.SetFont(HALO_GRADE)
	surface.SetTextColor(OMBRE[1], OMBRE[2], OMBRE[3], OMBRE[4] * a)
	for _ = 1, s.code and PASSES_GIGN or 1 do
		surface.SetTextPos(gx, gy + 1)
		surface.DrawText(gnom)
	end
	if s.gMat then
		surface.SetMaterial(s.gMat)
		surface.SetDrawColor(255, 255, 255, 255 * a)
		surface.DrawTexturedRectUV(s.gix, s.giy, s.gc, s.gc, GALON_U0, GALON_V0, GALON_U1, GALON_V1)
	end
	local c = s.gor and GRADE_OR or GRADE_ARGENT
	surface.SetFont(POLICE_GRADE)
	if s.code then
		surface.SetTextColor(LISERE_COULEUR[1], LISERE_COULEUR[2], LISERE_COULEUR[3], LISERE_COULEUR[4] * a)
		for _, o in ipairs(LISERE) do
			surface.SetTextPos(gx + o[1], gy + o[2])
			surface.DrawText(gnom)
		end
	end
	surface.SetTextColor(c[1], c[2], c[3], 255 * a)
	surface.SetTextPos(gx, gy)
	surface.DrawText(gnom)
end

local function dessinerCode(s, a)
	if s.gnom then dessinerGrade(s, a) end
	local tx, ty = s.tx, s.ty
	local lettres, dx = s.cl, s.cdx

	surface.SetFont(HALO_CODE)
	surface.SetTextColor(OMBRE[1], OMBRE[2], OMBRE[3], OMBRE[4] * a)
	for _ = 1, PASSES_GIGN do
		for i = 1, s.cn do
			surface.SetTextPos(tx + dx[i], ty + 2)
			surface.DrawText(lettres[i])
		end
	end

	surface.SetDrawColor(OMBRE[1], OMBRE[2], OMBRE[3], OMBRE[4] * a * 0.8)
	surface.DrawRect(s.f1x, s.fy + 1, s.fl, s.fh)
	surface.DrawRect(s.f2x, s.fy + 1, s.fl, s.fh)
	surface.SetDrawColor(OR_GIGN[1], OR_GIGN[2], OR_GIGN[3], 230 * a)
	surface.DrawRect(s.f1x, s.fy, s.fl, s.fh)
	surface.DrawRect(s.f2x, s.fy, s.fl, s.fh)
	surface.SetFont(POLICE_CODE)
	surface.SetTextColor(LISERE_COULEUR[1], LISERE_COULEUR[2], LISERE_COULEUR[3], LISERE_COULEUR[4] * a)
	for _, o in ipairs(LISERE) do
		for i = 1, s.cn do
			surface.SetTextPos(tx + dx[i] + o[1], ty + o[2])
			surface.DrawText(lettres[i])
		end
	end
	surface.SetTextColor(OR_GIGN[1], OR_GIGN[2], OR_GIGN[3], 255 * a)
	for i = 1, s.cn do
		surface.SetTextPos(tx + dx[i], ty)
		surface.DrawText(lettres[i])
	end
end

local function dessinerNom(s, a, t)
	if s.code then return dessinerCode(s, a) end
	local st = s.carte and STYLES[s.carte]
	local tx, ty, nom = s.tx, s.ty, s.nom
	if s.gnom then dessinerGrade(s, a) end


	surface.SetFont(HALO)
	surface.SetTextColor(OMBRE[1], OMBRE[2], OMBRE[3], OMBRE[4] * a)
	surface.SetTextPos(tx, ty + 2)
	surface.DrawText(nom)

	if not st then
		surface.SetFont(POLICE)
		surface.SetTextColor(CRAIE[1], CRAIE[2], CRAIE[3], 255 * a)
		surface.SetTextPos(tx, ty)
		surface.DrawText(nom)
		return
	end


	if s.carteMat then
		surface.SetMaterial(s.carteMat)
		surface.SetDrawColor(255, 255, 255, 255 * a)
		surface.DrawTexturedRect(s.ix, s.iy, s.cote, s.cote)
	end

	surface.SetFont(POLICE)
	if s.riche and s.n > 0 then
		local g, al = s.graine, 255 * a
		local lettres, dx, u = s.lettres, s.dx, s.u
		for i = 1, s.n do
			local r, v, b = N.Lettre(st, u[i], t, g)
			surface.SetTextColor(r, v, b, al)
			surface.SetTextPos(tx + dx[i], ty)
			surface.DrawText(lettres[i])
		end
	else
		local r, v, b = N.Uni(st, t, s.graine)
		surface.SetTextColor(r, v, b, 255 * a)
		surface.SetTextPos(tx, ty)
		surface.DrawText(nom)
	end
end

local dernier = RealTime()
local mesureA, mesureB = Vector(), Vector()

hook.Add("PostDrawTranslucentRenderables", "kaven_noms", function(profondeur, ciel)
	if profondeur or ciel then return end
	local n = #liste
	if n == 0 then return end

	local ex, ey, ez = EyePos():Unpack()
	local fn = FrameNumber()
	if vue.frame == fn then
		local vx, vy, vz = vue.origine:Unpack()
		local dx, dy, dz = ex - vx, ey - vy, ez - vz
		if dx * dx + dy * dy + dz * dz > 64 then return end
	end

	local debut = SysTime()
	local t = RealTime()
	local dt = math.Clamp(t - dernier, 0, 0.1)
	dernier = t
	local pas = dt / APPARITION
	local lissage = 1 - math.exp(-dt * 12)

	local fx, fy, fz = EyeVector():Unpack()
	local ang = EyeAngles()
	local ux, uy, uz = ang:Up():Unpack()
	ang:RotateAroundAxis(ang:Up(), -90)
	ang:RotateAroundAxis(ang:Forward(), 90)



	local parPx
	mesureA:SetUnpacked(ex + fx * 100, ey + fy * 100, ez + fz * 100)
	mesureB:SetUnpacked(ex + fx * 100 + ux * 10, ey + fy * 100 + uy * 10, ez + fz * 100 + uz * 10)
	local sa, sb = mesureA:ToScreen(), mesureB:ToScreen()
	local px = math.sqrt((sa.x - sb.x) ^ 2 + (sa.y - sb.y) ^ 2)
	if px > 0.5 and px < 100000 then
		parPx = 10 / (px * 100)
	else
		local fov = vue.frame == fn and vue.fov or (fovVoulu and fovVoulu:GetFloat() or 75)
		parPx = 2 * 0.75 * math.tan(math.rad(math.Clamp(fov, 10, 170)) / 2) / ScrH()
	end

	local S = KvnStaff
	local etiq = S and S.Etiquette
	local hautStaff = etiq and isnumber(etiq.hauteur) and etiq.hauteur or 14

	local dessines = 0
	for i = n, 1, -1 do
		local s = liste[i]
		local ply = s.ply
		if IsValid(ply) then
			s.k = math.Approach(s.k, s.cible, pas)
			if s.k > 0 then
				local x, y, z
				if s.cible == 1 then
					x, y, z = ply:GetPos():Unpack()
					if not s.ox then
						s.ox, s.oy, s.oz = ancrage(ply)
						s.cx, s.cy, s.cz = s.ox, s.oy, s.oz
						s.osT = 0
					end
					s.ox = s.ox + (s.cx - s.ox) * lissage
					s.oy = s.oy + (s.cy - s.oy) * lissage
					s.oz = s.oz + (s.cz - s.oz) * lissage

					x, y, z = x + s.ox, y + s.oy, z + s.oz
					s.px, s.py, s.pz = x, y, z
				else

					x, y, z = s.px, s.py, s.pz
				end
				if x then
					local dx, dy, dz = x - ex, y - ey, z + HAUT - ez
					local d = math.sqrt(dx * dx + dy * dy + dz * dz)
					if d > PROCHE and d < PORTEE and dx * fx + dy * fy + dz * fz > 0.35 * d then

						if s.cible == 1 and t >= s.osT then
							s.osT = t + OS_RELU + s.graine * 0.05
							s.cx, s.cy, s.cz = ancrage(ply)
						end

						local fondu = d <= PLEIN and 1 or lisse(1 - (d - PLEIN) / (PORTEE - PLEIN))
						local a = s.k * fondu
						if a > 0.01 then
							local k = 1 - (1 - K_LOIN) * math.Clamp((d - PRES) / (PORTEE - PRES), 0, 1)
							local h = HAUT

							if s.staff then h = hautStaff + 62 * 0.075 * math.Clamp(d / 500, 1, 1.8) + 1.5 end
							s.ancre:SetUnpacked(x, y, z + h)
							cam.Start3D2D(s.ancre, ang, k * d * parPx)
								dessinerNom(s, a, t)
							cam.End3D2D()
							dessines = dessines + 1
						end
					end
				end
			end
		else
			s.k, s.cible = 0, 0
		end
	end


	for i = #liste, 1, -1 do
		local s = liste[i]
		if s.cible == 0 and s.k <= 0 then table.remove(liste, i) end
	end

	local c = SysTime() - debut
	cout.moyen = cout.moyen + (c - cout.moyen) * 0.05
	if c > cout.pire or t - cout.pireDepuis > 5 then cout.pire, cout.pireDepuis = c, t end
	cout.dessines = dessines
end)


hook.Add("EntityRemoved", "kaven_noms", function(ent)
	local s = etats[ent]
	if s then
		s.k, s.cible = 0, 0
		etats[ent] = nil
	end
end)



concommand.Add("kaven_noms", function()
	local moi = LocalPlayer()
	print(string.format("[KAVEN] noms : %s · %d dans la liste · %d dessines a la derniere image · plafond %d/%d · effets de pres %d · cout moyen %.1f us, pire %.1f us (budget %.0f us) · champ %.0f",
		actif and "affiches" or "coupes (cl_drawhud 0, appareil photo ou HUDShouldDraw)", #liste, cout.dessines, plafond, MAX, richeMax,
		cout.moyen * 1e6, cout.pire * 1e6, BUDGET * 1e6, vue.fov))
	local lignes = {}
	for ply, s in pairs(etats) do
		if IsValid(ply) and s.d2 and s.d2 < PORTEE2 then lignes[#lignes + 1] = s end
	end
	table.sort(lignes, plusProche)
	for _, s in ipairs(lignes) do
		print(string.format("        %-28s %5.0f u  %-8s %s%s%s%s", tostring(s.nomBrut or s.ply:Nick()), math.sqrt(s.d2),
			s.carte or "-", s.pourquoi and ("cache : " .. s.pourquoi) or (s.garde and "affiche" or "hors plafond"),
			s.riche and " · effets" or "", s.staff and " · sous la pastille STAFF" or "",
			s.gnom and (" · grade " .. s.gnom .. (s.gMat and galons[s.grade] and "" or " (galon sans mipmaps)")) or ""))
	end
	if IsValid(moi) then
		local V = KAVEN.VIP
		print("        toi : " .. (V and V.Palier and V.Palier(moi) or "sans carte") .. (moi:ShouldDrawLocalPlayer() and " (3e personne : ton nom se voit)" or ""))
	end
end, nil, "Les noms au-dessus des tetes : cout, plafond, et pourquoi chaque joueur proche a (ou n'a pas) son nom")

