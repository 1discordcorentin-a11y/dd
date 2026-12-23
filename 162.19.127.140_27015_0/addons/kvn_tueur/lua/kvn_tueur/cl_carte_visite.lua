-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_carte_visite.lua
























KvnTueur = KvnTueur or {}
KvnTueur.CarteVisite = KvnTueur.CarteVisite or {}
local CV = KvnTueur.CarteVisite

CV.RAPPORT = 1.54
CV.LARGEUR = 456
local NBSP = "\194\160"
local ELLIPSE = "\226\128\166"
local LIBELLE = "Contrat exécuté"

local OMBRE_DY, OMBRE_G, OMBRE_A = { 2, 6, 14 }, { 1, 3, 8 }, { 70, 34, 14 }
local OPT_IT, OPT_FIXE, OPT_FIXE_IT = { italique = true }, { fixe = true }, { fixe = true, italique = true }

local ESSAIS_MOT = { { 20, 4 }, { 18, 4 } }
local NOIR = Color(0, 0, 0)
local tl = Color(0, 0, 0)
local lum = 1


local VOILE = {}
for i = 0, 7 do VOILE[i] = Color(25 - i, 24 - i, 23 - i) end



local GRAIN = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAE3ElEQVR42q2b25LiQAxDrRT//8veh61iIHRbRw15mSGEvvkuK1X/r66/6/5/v9zbfV5d9+dq+N3q2Rrm2M3bZo0f967Fl6r9pdtkMpPr5W/fPq/G7pe/7tJi86/fafiN7vPspDxJbJLs7vsCm0u0puCzu32hxZOrze/dQSVmMG22wVgfYzrpUDsvcwA9HHqBv0Ty9PCe12Nh021stjd21Yv/nV8R9DO7Q9Btcwq1VhommjZWw4K2kw0O6z7Hbg2774hTXGrxY7G4ydMLDNxm0h4iwG4jSWSqjXYs13Qtbvbi1Fdq9iq5SRq6jbM60N5Itc2m2xyUjKZKUDIy9u/UuoDZTJ/bqHgBdV+akDYTObufnutQCsRs6Hgd+I6qqr6CU26zuWmi+0JXqr8yqdpklD2YgGAY7arSFSY9MvGYmIDLKl126A6LhNrnGq/BqVC7beOQJimVyd+d95+SHoHo8hYFtEl8ZCQooyEaDq2C4ifx/mXC73Ntl0khqTScZ1+FUIEos9KMyfvTKvDtOVIE0Wpuqiob+gJaNNGaY6xVXLpLwhzJIElqKpDWKtDQHsZuGuqcBIi2TBpQsLJrgFbRMZf3KbhA1dhNSEvWPoTLajDDj1rAVW9JiNzVFQJqShywDkxPYAyLqlQQLSYoij6Toj5VHAT5cII91ASkACJYgWCxZHP3MH+QyVKbSKTNKToYuqHKt9EWai4JVLZFYRpAVPqijnAoUpvqNNWAbaVIYrxgpucOVIfldMEy28X+rcacwN9EfRvA5RX0EIgJEFMdUWFXyt6hLQd2VnFccAJjK0ClG2jjWzksM2gbtaYeuwa80JW3NO2dopLLIWwx1NB7u4KEjHfaeHVtuW0aTHP2DpAba3+h/0kOrmDq3Q8YvpIuUQ9q757vsHM0jaNN5+jtuccP4qlMKBR0jq6pUbDrRADat/vU5ol94fADskcHiiRNXJSVps7nV2lpw7FpSz9Jpfs6KE8VbGh3TyC1nrTnG/T4bczrltgIOBm3cYEKcvIjgnSdhLIz5gaU7pKoYQXqTmAvjPBAQW2pMoRu4nJ8lzBVnVFnaD6SrCmWRh1sJCFcEWLTScSg0QtnUgSppXzDDjSQZKhJhGla1lawYBK7O9A2ykRLyveP7xLKGlH5xPlR6L1/tOGeEqFULSNnc1gIpY62Eq6gQvJSA3ZWGaQ5abd9C4G5esRy8gjtrUMgVAGx4leHtptXV5B1lUF4ZA6M8AcaUmOmjo8MVaYTtSKMUNKAqAP8MD1MDYSp7dwTs6oAE1OV9faSFnuB/kTBdW73dwHp7ooZHUBaNaixFpFoAl0a9iuULOiU219BQ5T29EmGdxz+Vu3xHkJZAjjsWFoFQtbKltMGagykUikmaWjD8SrsBn3TKVoWaI8DcLFBPHdxvo13b8hO75A3tAVc+kBy32ABCU6YVKNJr8IytUkcpmGNvEHSKakBvscw9iRkFteQgq4QRFXYYE0o/ekbMBlaUmdcIYL6pO12ykwbWS0KQkuDFJOmpckrM3XwwsRExKiJKFkhqlMB1TXFFytEhRKsskgiRPp+tcHeCRWehkbBIkiA64g0IOHjnYCp5CVqghkmr+Vu1/aAHVcB21bwXo8OCFCkyCFVrAhV1qmRDtrd03t8Kk6c0iCIBI2uqqp/DWnwgkswl5sAAAAASUVORK5CYII="
local GRAIN_A = 17
local matGrain
local function grain()
	if matGrain == nil then
		local P = KvnTueur.Polices
		matGrain = P and P.Image and P.Image("grain", GRAIN, "noclamp") or false
	end
	return matGrain or nil
end


local function c(t, a, f)
	local o = KvnTueur.Natif.A(t, a, f)
	tl.r, tl.g, tl.b, tl.a = o.r * lum, o.g * lum, o.b * lum, o.a
	return tl
end



local function pol(famille, px, k, fixe, italique, poids)
	if fixe then return KvnTueur.Police(famille, math.max(6, math.Round(px * k)), poids or 400, italique and OPT_FIXE_IT or OPT_FIXE) end
	return KvnTueur.Police(famille, px, poids or 400, italique and OPT_IT or nil)
end





local function morceaux(mot, largeur)
	local out, cur = {}, ""
	for ch in string.gmatch(mot, utf8.charpattern) do
		local essai = cur .. ch
		if cur ~= "" and surface.GetTextSize(essai) > largeur then
			out[#out + 1] = cur
			cur = ch
		else
			cur = essai
		end
	end
	if cur ~= "" then out[#out + 1] = cur end
	return out
end



local function couper(texte, police, largeur, maxi)
	surface.SetFont(police)
	local lignes, ligne = {}, ""
	for mot in string.gmatch(texte, "%S+") do
		local bouts = surface.GetTextSize(mot) > largeur and morceaux(mot, largeur) or nil
		for j = 1, bouts and #bouts or 1 do
			local m = bouts and bouts[j] or mot
			local essai = ligne == "" and m or (ligne .. " " .. m)
			if ligne ~= "" and ((bouts and j > 1) or surface.GetTextSize(essai) > largeur) then
				lignes[#lignes + 1] = ligne
				if #lignes >= maxi then return lignes, true end
				ligne = m
			else
				ligne = essai
			end
		end
	end
	if ligne ~= "" then lignes[#lignes + 1] = ligne end
	return lignes, false
end



local function equilibrer(texte, police, largeur, maxi)
	local lignes, trop = couper(texte, police, largeur, maxi)
	if trop then return lignes, true end
	local n, l = #lignes, largeur
	while n > 1 and l > largeur * 0.5 do
		local essai, t2 = couper(texte, police, l - 8, maxi + 1)
		if t2 or #essai ~= n then break end
		lignes, l = essai, l - 8
	end
	return lignes, false
end



local MOT_FINAL = "^(.-)%s+%S+$"
local CAR_FINAL = "^(.*)" .. utf8.charpattern .. "$"
local function finir(lignes, police, largeur)
	surface.SetFont(police)
	local fin = ELLIPSE .. NBSP .. "»"
	local l = string.gsub(lignes[#lignes], "[%s,;:]+$", "")
	while l ~= "" and surface.GetTextSize(l .. fin) > largeur do
		l = string.match(l, MOT_FINAL) or string.match(l, CAR_FINAL) or ""
		l = string.gsub(l, "[%s,;:]+$", "")
	end
	lignes[#lignes] = l .. fin
end




function CV.Nouvelle(code, grade, message)
	message = string.Trim(tostring(message or ""))
	if message ~= "" then
		message = "«" .. NBSP .. string.gsub(message, "'", "\226\128\153") .. NBSP .. "»"
	end
	return { code = tostring(code or "Inconnu"), grade = tostring(grade or ""), message = message }
end



function CV.Preparer(d, fixe, k)
	local P = KvnTueur.Polices
	if not (P and P.Chauffer) or not istable(d) then return end
	local o, oi = fixe and OPT_FIXE or nil, fixe and OPT_FIXE_IT or OPT_IT
	local function px(v) return fixe and math.max(6, math.Round(v * (k or 1))) or v end
	P.Chauffer("sans", px(12), 400, o, LIBELLE .. " " .. d.grade)
	P.Chauffer("serif", px(64), 400, o, d.code)
	P.Chauffer("serif", px(44), 400, o, d.code)
	if d.message ~= "" then
		for _, e in ipairs(ESSAIS_MOT) do P.Chauffer("serif", px(e[1]), 400, oi, d.message .. ELLIPSE) end
	end
	P.ChaufferImage(grain())
end



function CV.Dessiner(d, x, y, w, a, o)
	local T = KvnTueur.Teinte
	local P = KvnTueur.Polices
	if not T or not KvnTueur.Police or not KvnTueur.Natif then return 0 end
	local fixe = o and o.fixe or false
	lum = o and o.lum or 1
	local k = w / CV.LARGEUR
	local s = k
	local h = math.Round(w / CV.RAPPORT)
	x, y, w = math.Round(x), math.Round(y), math.Round(w)


	if not o or o.ombre ~= false then
		for i = 1, 3 do
			local dy, g, al = OMBRE_DY[i] * s, OMBRE_G[i] * s, OMBRE_A[i]
			draw.RoundedBox(math.Round(3 * s + g), math.Round(x - g), math.Round(y + dy - g), math.Round(w + 2 * g),
				math.Round(h + 2 * g), c(NOIR, al / 255 * a, P.MONDE))
		end
	end


	local r = math.max(1, math.Round(2 * s))
	local hv = math.Round(h * 0.55)
	local haut = y
	for i = 0, 6 do
		local bas = y + math.Round(hv * (i + 0.5) / 7)
		if bas > haut then
			if i == 0 then
				draw.RoundedBoxEx(r, x, haut, w, bas - haut, c(VOILE[i], a, P.MONDE), true, true, false, false)
			else
				surface.SetDrawColor(c(VOILE[i], a, P.MONDE))
				surface.DrawRect(x, haut, w, bas - haut)
			end
			haut = bas
		end
	end
	draw.RoundedBoxEx(r, x, haut, w, y + h - haut, c(VOILE[7], a, P.MONDE), false, false, true, true)
	local m = grain()
	if m then
		surface.SetMaterial(m)
		surface.SetDrawColor(255, 255, 255, GRAIN_A * a)
		surface.DrawTexturedRectUV(x, y, w, h, 0, 0, w / 64, h / 64)
	end

	surface.SetDrawColor(c(T.Ivoire, 14 / 255 * a, T.Carton))
	surface.DrawOutlinedRect(x, y, w, h, 1)
	surface.SetDrawColor(c(T.Ivoire, 26 / 255 * a, VOILE[0]))
	surface.DrawRect(x + math.Round(2 * s), y, w - math.Round(4 * s), 1)


	local fs = pol("sans", 12, k, fixe)
	local mg = 26 * s
	draw.SimpleText(LIBELLE, fs, x + mg, y + 24 * s, c(T.Gris, a, VOILE[1]), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if d.grade ~= "" then
		draw.SimpleText(d.grade, fs, x + w - mg, y + 24 * s, c(T.Gris, a, VOILE[1]), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end


	local fc = pol("serif", 64, k, fixe)
	if d.cleNom ~= fc then
		d.cleNom = fc
		surface.SetFont(fc)
		d.petitNom = surface.GetTextSize(d.code) > w - 2 * mg
	end
	if d.petitNom then fc = pol("serif", 44, k, fixe) end



	local lignes, fm, hl = nil, nil, 0
	if d.message ~= "" and (not o or o.message ~= false) then
		local cle = pol("serif", 20, k, fixe, true)
		if d.cleMot ~= cle or d.largeurMot ~= w then
			d.cleMot, d.largeurMot = cle, w
			local mesure = w - 64 * s
			for n, e in ipairs(ESSAIS_MOT) do
				local p = pol("serif", e[1], k, fixe, true)
				local lg, trop = equilibrer(d.message, p, mesure, e[2])
				d.lignes, d.policeMot, d.hlMot = lg, p, 1.3 * e[1] * s
				if not trop then break end
				if n == #ESSAIS_MOT then finir(lg, p, mesure) end
			end
		end
		lignes, fm, hl = d.lignes, d.policeMot, d.hlMot
	end
	local bloc = 64 * s + (lignes and (24 * s + #lignes * hl) or 0)
	local hautBloc, basBloc = y + 40 * s, y + h - 18 * s
	local cy = hautBloc + (basBloc - hautBloc - bloc) / 2 + 32 * s
	local cx = x + w / 2


	draw.SimpleText(d.code, fc, cx, cy + 1, c(NOIR, 200 / 255 * a, T.Carton), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(d.code, fc, cx, cy - 1, c(T.Ivoire, 34 / 255 * a, T.Carton), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(d.code, fc, cx, cy, c(T.IvoireCarte, a, T.Carton), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	local ry = math.Round(cy + 36 * s)
	surface.SetDrawColor(c(T.Rouge, 230 / 255 * a, T.Carton))
	surface.DrawRect(math.Round(cx - 20 * s), ry, math.max(8, math.Round(40 * s)), 1)

	if lignes then
		for i = 1, #lignes do
			draw.SimpleText(lignes[i], fm, cx, ry + 24 * s + (i - 1) * hl, c(T.Ivoire, 205 / 255 * a, T.Carton),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
	end
	return h
end



local carte
local OPT_ECRAN = { ombre = true }

hook.Add("KvnTueur_Poussee", "KvnTueur_Carte", function(nom, d)
	if nom ~= "carte" or not istable(d) then return end
	carte = CV.Nouvelle(d.code, d.grade, d.message)
	carte.debut = RealTime() + 1.1
	CV.Preparer(carte, false)
end)

hook.Add("HUDPaint", "KvnTueur_Carte", function()
	if not carte then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if ply:Alive() and ply:GetNW2Float("kvn_mort_t0", 0) <= 0 then
		if RealTime() > carte.debut + 2 then carte = nil end
		return
	end
	local t = RealTime() - carte.debut
	if t < 0 then return end
	local a = math.Clamp(t / 0.6, 0, 1)
	a = 1 - (1 - a) ^ 3


	local N = KvnTueur.Natif
	if not (N and N.Echelle) then return end
	local s = N.Echelle()
	local w = CV.LARGEUR * s

	CV.Dessiner(carte, ScrW() / 2 - w / 2, ScrH() * 0.16 + (1 - a) * 8 * s, w, a, OPT_ECRAN)
end)

