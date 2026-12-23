-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/87dc-afk-serpent.lua









KAVEN.AFKSerpent = KAVEN.AFKSerpent or {}
local S = KAVEN.AFKSerpent
local D = KAVEN.AFKDessin
local P = D.P

local COL, LIG, CASE = 28, 16, 36
S.COL, S.LIG = COL, LIG
local OPPOSE = { h = "b", b = "h", g = "d", d = "g" }
local DX = { h = 0, b = 0, g = -1, d = 1 }
local DY = { h = -1, b = 1, g = 0, d = 0 }

S.Corps = S.Corps or {}
S.Reserve = S.Reserve or {}
S.Dir, S.File = "d", {}
S.Score, S.Record = S.Score or 0, S.Record or 0
S.EnCours, S.Mort, S.Plein = false, false, false
S.Piece = nil
S.Pas, S.Prochain = 0.125, 0

local function case(x, y)
	local c = table.remove(S.Reserve) or {}
	c[1], c[2] = x, y
	return c
end
local function rendre(c) S.Reserve[#S.Reserve + 1] = c end

local function libre(x, y)
	for _, c in ipairs(S.Corps) do if c[1] == x and c[2] == y then return false end end
	return true
end

local function poserPiece()
	local n = COL * LIG - #S.Corps
	if n <= 0 then S.Piece = nil return end
	local cible = math.random(1, n)
	for x = 0, COL - 1 do
		for y = 0, LIG - 1 do
			if libre(x, y) then
				cible = cible - 1
				if cible == 0 then S.Piece = S.Piece or {} S.Piece[1], S.Piece[2] = x, y return end
			end
		end
	end
end

function S.Nouvelle()
	for i = #S.Corps, 1, -1 do rendre(table.remove(S.Corps, i)) end
	S.Corps[1], S.Corps[2], S.Corps[3] = case(6, 8), case(5, 8), case(4, 8)
	S.Dir, S.File = "d", {}
	S.Score, S.Pas, S.Mort, S.Plein = 0, 0.125, false, false
	poserPiece()
end
if #S.Corps == 0 then S.Nouvelle() end


S.Son = S.Son or function() end
S.Envoyer = S.Envoyer or function() end

local function perdu(plein)
	S.EnCours, S.Mort, S.Plein = false, true, plein == true
	S.Envoyer(2, S.Score)
	local record = S.Score > S.Record
	if record then S.Record = S.Score end
	S.Nouveau = record and S.Score > 0
	S.Son(S.Nouveau and "record" or "perdu")
	S.FinT = RealTime()
end

local function avancer()
	if #S.File > 0 then S.Dir = table.remove(S.File, 1) end
	local t = S.Corps[1]
	local nx, ny = t[1] + DX[S.Dir], t[2] + DY[S.Dir]
	local mange = S.Piece and nx == S.Piece[1] and ny == S.Piece[2]

	local queue = not mange and table.remove(S.Corps) or nil
	if nx < 0 or ny < 0 or nx >= COL or ny >= LIG or not libre(nx, ny) then
		if queue then S.Corps[#S.Corps + 1] = queue end
		return perdu()
	end
	if queue then queue[1], queue[2] = nx, ny table.insert(S.Corps, 1, queue)
	else table.insert(S.Corps, 1, case(nx, ny)) end
	if mange then
		S.Score = S.Score + 1
		S.Pas = math.max(0.070, 0.125 - S.Score * 0.002)
		S.Son("manger")
		poserPiece()
		if not S.Piece then return perdu(true) end
	end
end

function S.Lancer()
	if S.EnCours then return end
	S.Nouvelle()
	S.EnCours = true
	S.Envoyer(1, 0)
	S.Prochain = RealTime() + 0.30
end


function S.Touche(k)
	if k == "espace" then if not S.EnCours then S.Lancer() end return end
	if not S.EnCours or not DX[k] then return end
	local derniere = S.File[#S.File] or S.Dir
	if k == derniere or k == OPPOSE[derniere] or #S.File >= 2 then return end
	S.File[#S.File + 1] = k
end


function S.Tick()
	if not S.EnCours then return end
	local t = RealTime()
	local garde = 0
	while S.EnCours and t >= S.Prochain and garde < 4 do
		avancer()
		S.Prochain = S.Prochain + S.Pas
		garde = garde + 1
	end
	if garde >= 4 then S.Prochain = t + S.Pas end
end


function S.Arreter()
	if S.EnCours then perdu() end
end









function S.Dessiner(x0, y0, c, col, lig, corps, dir, pomme, mort)
	D.Rect(x0, y0, col * c, lig * c, P.herbe2)
	for x = 0, col - 1 do
		for y = (x % 2), lig - 1, 2 do D.Rect(x0 + x * c, y0 + y * c, c, c, P.herbe1) end
	end
	if pomme then D.Contenir("pomme", x0 + pomme[1] * c - c * 0.08, y0 + pomme[2] * c - c * 0.12, c * 1.16, c * 1.16) end



	local n = #corps
	if n == 0 then return end
	local couleur = mort and P.corail or P.lagon
	local e, h2, k = c * 0.76, c / 2, c / 36
	for i = 2, n do
		local q = corps[i]
		D.Image("disque", x0 + q[1] * c + h2 - e / 2, y0 + q[2] * c + h2 - e / 2, e, e, couleur, nil, P.herbe1)
	end
	for i = 2, n do
		local q, r = corps[i], corps[i - 1]
		local cx, cy = x0 + q[1] * c + h2, y0 + q[2] * c + h2
		local sx, sy = x0 + r[1] * c + h2, y0 + r[2] * c + h2
		if sy == cy then D.Rect(math.min(cx, sx), cy - e / 2, math.abs(sx - cx), e, couleur, nil, P.herbe1)
		else D.Rect(cx - e / 2, math.min(cy, sy), e, math.abs(sy - cy), couleur, nil, P.herbe1) end
	end
	local t = corps[1]
	local d = e + 6 * k
	local cx, cy = x0 + t[1] * c + h2, y0 + t[2] * c + h2
	D.Image("disque", cx - d / 2, cy - d / 2, d, d, couleur, nil, P.herbe1)

	local dx, dy = DX[dir] or 1, DY[dir] or 0
	local ox, oy = dy ~= 0 and 7 * k or 0, dx ~= 0 and 7 * k or 0
	for sgn = -1, 1, 2 do
		local ex, ey = cx + dx * 5 * k + sgn * ox, cy + dy * 5 * k + sgn * oy
		D.Image("disque", ex - 6 * k, ey - 6 * k, 12 * k, 12 * k, P.craie, nil, couleur)
		D.Image("disque", ex + dx * 2 * k - 3 * k, ey + dy * 2 * k - 3 * k, 6 * k, 6 * k, P.contour, nil, P.craie)
	end
end


function S.Plateau(x0, y0)
	local W, H = COL * CASE, LIG * CASE
	S.Dessiner(x0, y0, CASE, COL, LIG, S.Corps, S.Dir, S.Piece, S.Mort)

	if not S.EnCours and (not S.Mort or RealTime() - (S.FinT or 0) > 0.45) then
		D.Rect(x0, y0, W, H, P.fond, 150)
		local cx = x0 + W / 2
		local titre = S.Plein and "Grille pleine !" or (S.Mort and (S.Nouveau and "Nouveau record !" or "Perdu") or "Snake")
		D.Texte(titre, "titre", 60, cx, y0 + H / 2 - 22, P.blanc, 1)
		local sous = S.Mort and (S.Score .. (S.Score > 1 and " pommes mangées." or " pomme mangée.")) or "Flèches ou ZQSD pour tourner."
		D.Texte(sous, "moyen", 22, cx, y0 + H / 2 + 20, P.blanc, 1, 220)
		local w1 = D.Largeur("Espace", "fort", 17) / D.k + 18
		local mot = S.Mort and "pour rejouer" or "pour jouer"
		local w2 = D.Largeur(mot, "moyen", 22) / D.k
		local gx = cx - (w1 + 10 + w2) / 2
		KAVEN.AFKVues.Touche(gx, y0 + H / 2 + 72, "Espace", 17)
		D.Texte(mot, "moyen", 22, gx + w1 + 10, y0 + H / 2 + 72, P.blanc, 0)
	end
end






local DC, DL = 10, 9
S.DC, S.DL = DC, DL
local De = S.DemoEtat or { corps = {}, reserve = {}, dir = "d", pomme = { 6, 4 }, prochain = 0, mort = false, finT = 0 }
S.DemoEtat = De
local vu, pile = {}, {}
local DIRS = { "h", "b", "g", "d" }

local function dLibre(x, y, sansQueue)
	if x < 0 or y < 0 or x >= DC or y >= DL then return false end
	local n = #De.corps - (sansQueue and 1 or 0)
	for i = 1, n do local q = De.corps[i] if q[1] == x and q[2] == y then return false end end
	return true
end


local function place(x, y)
	for i = 0, DC * DL - 1 do vu[i] = false end
	for i = 1, #De.corps - 1 do local q = De.corps[i] vu[q[2] * DC + q[1]] = true end
	local n, haut = 0, 1
	pile[1] = y * DC + x
	vu[pile[1]] = true
	while haut > 0 do
		local id = pile[haut]
		haut = haut - 1
		n = n + 1
		local cx, cy = id % DC, math.floor(id / DC)
		for _, d in ipairs(DIRS) do
			local nx, ny = cx + DX[d], cy + DY[d]
			if nx >= 0 and ny >= 0 and nx < DC and ny < DL and not vu[ny * DC + nx] then
				vu[ny * DC + nx] = true
				haut = haut + 1
				pile[haut] = ny * DC + nx
			end
		end
	end
	return n
end

local function dPomme()
	for _ = 1, 60 do
		local x, y = math.random(0, DC - 1), math.random(0, DL - 1)
		if dLibre(x, y) then De.pomme[1], De.pomme[2] = x, y return end
	end
end

local function dNouvelle()
	for i = #De.corps, 1, -1 do De.reserve[#De.reserve + 1] = table.remove(De.corps, i) end
	for i = 0, 2 do
		local c = table.remove(De.reserve) or {}
		c[1], c[2] = 3 - i, 4
		De.corps[i + 1] = c
	end
	De.dir, De.mort = "d", false
	dPomme()
end

local function dPas()
	if De.mort then
		if RealTime() - De.finT > 0.9 then dNouvelle() end
		return
	end
	local t = De.corps[1]
	local mieux, note = nil, -math.huge
	for _, d in ipairs(DIRS) do
		if d ~= OPPOSE[De.dir] then
			local nx, ny = t[1] + DX[d], t[2] + DY[d]
			if dLibre(nx, ny, true) then
				local libres = place(nx, ny)
				local dist = math.abs(nx - De.pomme[1]) + math.abs(ny - De.pomme[2])

				local v = (libres >= #De.corps + 2 and 1000 or libres * 10) - dist * 3 + (d == De.dir and 1 or 0)
				if v > note then mieux, note = d, v end
			end
		end
	end
	if not mieux then De.mort, De.finT = true, RealTime() return end
	De.dir = mieux
	local nx, ny = t[1] + DX[mieux], t[2] + DY[mieux]
	local mange = nx == De.pomme[1] and ny == De.pomme[2]
	local c = mange and (table.remove(De.reserve) or {}) or table.remove(De.corps)
	c[1], c[2] = nx, ny
	table.insert(De.corps, 1, c)
	if mange then
		if #De.corps >= 18 then De.mort, De.finT = true, RealTime() return end
		dPomme()
	end
end


function S.Demo(x0, y0, c)
	if #De.corps == 0 then dNouvelle() end
	local t = RealTime()
	if t >= De.prochain then
		dPas()
		De.prochain = (t - De.prochain > 1) and (t + 0.16) or (De.prochain + 0.16)
	end
	S.Dessiner(x0, y0, c, DC, DL, De.corps, De.dir, De.pomme, De.mort)
end

