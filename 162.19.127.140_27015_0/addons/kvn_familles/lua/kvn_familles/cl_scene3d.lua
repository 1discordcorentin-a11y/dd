-- oink.industries
-- lua source: addons/kvn_familles/lua/kvn_familles/cl_scene3d.lua























local F = KvnFamilles
local C = F.Config
local SC = C.Scene
local G = KvnGangs
local D = G.Dessin

F.Scene = F.Scene or {}
local S3 = F.Scene




if S3.modeles then
	for _, r in pairs(S3.modeles) do if IsValid(r.ent) then r.ent:Remove() end end
end
S3.modeles = {}
local MOD = S3.modeles

local places, nPlaces = {}, 0
local ordre = {}
local presents = {}
local ZIDS = {}
for i = 1, 16 do ZIDS[i] = "fam_scene_" .. i end

local etat = { actif = false, entreeA = 0, rosterA = 0, sale = true, extra = 0, extraTxt = nil }

local OMBRE = Color(2, 4, 8)
local BORNE_MIN, BORNE_MAX = Vector(-40, -40, -4), Vector(40, 40, 96)
local VIDE = {}





local convention
local function mesurerConvention()
	if convention then return end
	local w, h = ScrW(), ScrH()
	cam.Start3D(vector_origin, angle_zero, 60, 0, 0, w, h)
	local p = Vector(100, 0, 100 * math.tan(math.rad(10))):ToScreen()
	cam.End3D()
	local fv = (h / 2 - p.y) / math.tan(math.rad(10))
	if fv <= 0 then convention = "43" return end
	local r = ((h / 2) / fv) / math.tan(math.rad(30))
	convention = math.abs(r - 0.75) <= math.abs(r - h / w) and "43" or "reel"
end

local function fovPour(vertical, w, h)
	local r = (convention == "reel") and (h / w) or 0.75
	return math.deg(2 * math.atan(math.tan(math.rad(vertical / 2)) / r))
end


local CAM = { pos = Vector(0, 0, 0), ang = Angle(SC.Plongee, 180, 0), fov = 30 }
local SP, CP = 0, 1
local CX, CY, CZ = 0, 0, 0
local FOC, VW, VH = 1, 1, 1


local function projeter(px, py, pz)
	local ax, az = px - CX, pz - CZ
	local z = -ax * CP - az * SP
	if z < 1 then z = 1 end
	return VW / 2 + (py - CY) / z * FOC, VH / 2 - (-ax * SP + az * CP) / z * FOC, z
end

local HAUT_PERSO = 78
local LARGE = 17


local MARGE_HAUT = 0.17






local function cadrer(w, h, piedsY)
	local p = math.rad(SC.Plongee)
	SP, CP = math.sin(p), math.cos(p)
	VW, VH = w, h
	FOC = (h / 2) / math.tan(math.rad(SC.Champ / 2))
	local chef = places[1]
	local cx0, cy0 = chef and chef.x or 0, chef and chef.y or 0
	CY = cy0

	local kk = (VH / 2 - piedsY) / FOC
	local function poser(dist)
		CX = cx0 + dist
		CZ = dist * (SP - kk * CP) / (CP + kk * SP)
	end
	local function distPour(part)
		local lo, hi = 40, 9000
		for _ = 1, 32 do
			local mid = (lo + hi) / 2
			poser(mid)
			local _, yb = projeter(cx0, cy0, 0)
			local _, yh = projeter(cx0, cy0, HAUT_PERSO)
			if yb - yh > part * VH then lo = mid else hi = mid end
		end
		return hi
	end
	local function tient()
		local marge = D.S(14)
		local haut = VH * MARGE_HAUT
		for i = 1, nPlaces do
			local q = places[i]
			local x1 = projeter(q.x, q.y - LARGE, 0)
			local x2 = projeter(q.x, q.y + LARGE, 0)
			local _, yh = projeter(q.x, q.y, HAUT_PERSO)
			if x1 < marge or x2 > VW - marge or yh < haut then return false end
		end
		return true
	end
	poser(distPour(SC.TailleChef))
	if not tient() then
		local lo, hi = SC.TailleChefMin, SC.TailleChef
		for _ = 1, 14 do
			local mid = (lo + hi) / 2
			poser(distPour(mid))
			if tient() then lo = mid else hi = mid end
		end
		poser(distPour(lo))
	end
	CAM.pos:SetUnpacked(CX, CY, CZ)
	CAM.ang:SetUnpacked(SC.Plongee, 180, 0)
	CAM.fov = fovPour(SC.Champ, w, h)
end





local function dirLumiere(avant, cote, elevation)
	local ce, se = math.cos(math.rad(elevation)), math.sin(math.rad(elevation))
	local v = Vector(avant * ce, cote * ce, se)
	v:Normalize()
	return -v
end
local H45 = math.sqrt(0.5)


local function jeuDeLumieres()
	return {

		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = dirLumiere(H45, -H45, 36) },

		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = dirLumiere(-H45, H45, 28) },

		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = dirLumiere(-H45, -H45, 18) },

		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = dirLumiere(H45, H45, 4) },
	}
end
local LUMIERES, LUMIERES_CHEF = jeuDeLumieres(), jeuDeLumieres()

local function couleurs(l, principale, t, k)
	local a = t.accent
	l[1].color:SetUnpacked(principale * k, principale * 0.86 * k, principale * 0.68 * k)
	l[2].color:SetUnpacked(a.r / 255 * 2.4 * k, a.g / 255 * 2.4 * k, a.b / 255 * 2.4 * k)
	l[3].color:SetUnpacked(a.r / 255 * 1.1 * k, a.g / 255 * 1.1 * k, a.b / 255 * 1.1 * k)
	l[4].color:SetUnpacked(0.17 * k, 0.21 * k, 0.27 * k)
end


local function regler(t, allumage)
	couleurs(LUMIERES, 1.95, t, allumage)
	couleurs(LUMIERES_CHEF, 2.45, t, allumage)
end




local function modeleMetier(o)
	local m = o and RPExtraTeams and RPExtraTeams[o.team]
	local md = m and m.model
	if istable(md) then md = md[1] end
	if isstring(md) and md ~= "" then return md end
	return SC.Repli
end

local function premiereSequence(ent, liste)
	for _, nom in ipairs(liste or VIDE) do
		local s = ent:LookupSequence(nom)
		if s and s >= 0 then return s end
	end
	local s = ent:LookupSequence("idle_all_01")
	return (s and s >= 0) and s or 0
end

local function retirerModele(p)
	local r = MOD[p]
	if r and IsValid(r.ent) then r.ent:Remove() end
	MOD[p] = nil
end

local function toutRetirer()
	for p in pairs(MOD) do retirerModele(p) end
end



local function cheminDe(p, m, o)
	local vivant = IsValid(p) and not p:IsDormant()
	local chemin = vivant and p:GetModel() or (m and m.m) or nil
	if not isstring(chemin) or chemin == "" or not util.IsValidModel(chemin) then chemin = modeleMetier(o) end
	if not util.IsValidModel(chemin) then chemin = SC.Repli end
	return chemin
end



local function nouvelleEntite(r, chemin)
	if IsValid(r.ent) then r.ent:Remove() end
	local ent = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	r.ent, r.chemin, r.poses = nil, chemin, nil
	if not IsValid(ent) then return end
	ent:SetNoDraw(true)
	ent:SetIK(false)
	ent:SetRenderBounds(BORNE_MIN, BORNE_MAX)
	ent:SetLOD(0)

	ent.GetPlayerColor = function() return r.couleur end
	if r.pos then ent:SetPos(r.pos) end
	if r.ang then ent:SetAngles(r.ang) end
	r.ent = ent
	r.cligne = ent:GetFlexIDByName("blink")
end



local function habiller(r, p, m, o)
	local vivant = IsValid(p) and not p:IsDormant()
	local chemin = cheminDe(p, m, o)
	if r.chemin ~= chemin or not IsValid(r.ent) then nouvelleEntite(r, chemin) end
	local ent = r.ent
	if not IsValid(ent) then return end
	local skin = vivant and p:GetSkin() or (m and tonumber(m.sk)) or 0
	if ent:GetSkin() ~= skin then ent:SetSkin(skin) end
	if vivant then
		for i = 0, math.min(ent:GetNumBodyGroups(), 24) - 1 do
			local v = p:GetBodygroup(i)
			if ent:GetBodygroup(i) ~= v then ent:SetBodygroup(i, v) end
		end
		local c = p:GetPlayerColor()
		if c then r.couleur:SetUnpacked(c.x, c.y, c.z) end
	elseif m then
		local bg = isstring(m.bg) and m.bg or ""
		for i = 1, math.min(#bg, 24) do
			local ch = string.sub(bg, i, i)
			local v = tonumber(ch) or ((string.byte(ch) or 48) - 87)
			if ent:GetBodygroup(i - 1) ~= v then ent:SetBodygroup(i - 1, v) end
		end
		if istable(m.c) then r.couleur:SetUnpacked((m.c[1] or 62) / 255, (m.c[2] or 88) / 255, (m.c[3] or 106) / 255) end
	end
end

local function creerModele(p, m, o)
	local r = { couleur = Vector(0.24, 0.34, 0.41), phase = math.Rand(0, 20), apparu = RealTime() }
	habiller(r, p, m, o)
	if not IsValid(r.ent) then return nil end
	MOD[p] = r
	return r
end


local function poser(r, liste)
	local ent = r.ent
	if r.poses == liste or not IsValid(ent) then return end
	r.poses = liste
	local s = premiereSequence(ent, liste)
	ent:ResetSequence(s)
	r.seq = s
	r.dur = math.max(0.8, ent:SequenceDuration(s) or 1)
end



local function rangDe(fam, p, o)
	if F.EstChef(p, o.id) then return 9 end
	local m = fam.parSid[p:SteamID64() or ""]
	return m and m.rang or 0
end

local function trier(fam, o)
	table.sort(presents, function(a, b)
		local ra, rb = rangDe(fam, a, o), rangDe(fam, b, o)
		if ra ~= rb then return ra > rb end
		return string.lower(a:Nick()) < string.lower(b:Nick())
	end)
end

local function place(i)
	local q = places[i]
	if not q then q = {} places[i] = q end
	return q
end


local function textes(q, fam)
	if q.vide then


		local choisi = F.NomChoisi(q.genre == "chef" and "chef" or "bras_droit", fam.id)
		q.nom = choisi and ("Sans " .. choisi) or (q.genre == "chef" and "Chef absent" or "Bras droit absent")
		q.grade, q.icone = nil, nil
		return
	end
	local m = q.membre
	q.nom = IsValid(q.joueur) and q.joueur:Nick() or (m and m.n) or "?"
	if q.chefEnPlus or (m and m.chef) then
		q.grade, q.icone = F.NomGrade("chef", fam.id), "couronne"
	elseif m then
		q.grade = m.gNom
		q.icone = (m.g == "bras_droit") and "etoile" or nil
	else
		q.grade, q.icone = "Invité", nil
	end
	q.moi = IsValid(q.joueur) and q.joueur == LocalPlayer()
	q.fort = (m and (m.chef or m.bd)) or q.chefEnPlus
end


local function composer(fam, o)
	for i = #presents, 1, -1 do presents[i] = nil end
	local chef, bd
	local LP = LocalPlayer()
	for _, p in ipairs(team.GetPlayers(o.team)) do
		if IsValid(p) then
			local sid = p:SteamID64()
			if not chef and F.EstChef(p, o.id) then
				chef = p
			elseif not bd and ((fam.bd and sid == fam.bd) or (not fam.bd and F.EstBrasDroit(p, o.id))) then
				bd = p
			else
				presents[#presents + 1] = p
			end
		end
	end
	trier(fam, o)





	local centre = chef
	if not centre then
		if bd then
			centre, bd = bd, nil
		elseif presents[1] then
			centre = table.remove(presents, 1)
		end
	end
	local n = 0
	local change = false
	local function poserPlace(genre, x, y, joueur, vide, poses)
		n = n + 1
		local q = place(n)
		if q.joueur ~= joueur or q.vide ~= vide or q.genre ~= genre then change = true end
		q.genre, q.x, q.y, q.joueur, q.vide, q.poses = genre, x, y, joueur, vide, poses
		q.sid = IsValid(joueur) and joueur:SteamID64() or nil
		q.membre = q.sid and fam.parSid[q.sid] or nil
		q.chefEnPlus = genre == "arc" and IsValid(joueur) and F.EstChef(joueur, o.id) or false
		q.zid = ZIDS[n]

		local nomAvant, gradeAvant = q.nom, q.grade
		textes(q, fam)
		if q.nom ~= nomAvant or q.grade ~= gradeAvant then change = true end
	end
	poserPlace("chef", SC.Chef[1], SC.Chef[2], centre, centre == nil, SC.PosesChef)

	if chef and (bd or fam.bd) then poserPlace("bd", SC.BrasDroit[1], SC.BrasDroit[2], bd, bd == nil, SC.PosesBrasDroit) end
	local visibles = math.min(#presents, SC.Visibles, #SC.Arc)
	for i = 1, visibles do
		local a = SC.Arc[i]
		poserPlace("arc", a[1], a[2], presents[i], false, SC.Poses[(i - 1) % #SC.Poses + 1])
	end

	local extra = #presents - visibles
	if extra ~= etat.extra then
		etat.extra = extra
		etat.extraTxt = extra > 0 and ("+" .. extra) or nil
		change = true
	end
	if n ~= nPlaces then change = true end
	for i = n + 1, #places do places[i].joueur, places[i].vide = nil, true end
	nPlaces = n

	for p in pairs(MOD) do
		local garde = false
		for i = 1, nPlaces do if places[i].joueur == p then garde = true break end end
		if not garde then retirerModele(p) end
	end
	local k = 0
	for i = 1, nPlaces do
		local q = places[i]
		if IsValid(q.joueur) then
			local r = MOD[q.joueur]
			if not r then
				r = creerModele(q.joueur, q.membre, o)
				if r then

					k = k + 1
					r.apparu = RealTime() + k * 0.07
				end
			else
				habiller(r, q.joueur, q.membre, o)
			end
			if r then poser(r, q.poses) end
			q.rec = r
		else
			q.rec = nil
		end
	end
	if change then etat.sale = true end
	return change
end



local PLAQUE_H, PLAQUE_VIDE_H, PLAQUE_COMPACTE_H, PAD = 44, 30, 28, 12
local PLAQUE_MIN, PLAQUE_MAX = 86, 176
S3.PLAQUE_H = PLAQUE_H




local poses, nPoses = {}, 0
local function poser_(x, y, w, h, qui)
	nPoses = nPoses + 1
	local r = poses[nPoses]
	if not r then r = {} poses[nPoses] = r end
	r.x, r.y, r.w, r.h, r.qui = x, y, w, h, qui
end



local function libre(cx, y, h, marge, gauche, droite, soi)
	local g, d = gauche, droite
	for i = 1, nPoses do
		local r = poses[i]
		if r.qui ~= soi and y < r.y + r.h + marge and r.y < y + h + marge then
			if r.x >= cx then d = math.min(d, r.x - marge)
			elseif r.x + r.w <= cx then g = math.max(g, r.x + r.w + marge)
			else return cx, cx end
		end
	end
	return g, d
end


local pq, pChoix, pMode, mLarg, mY, mG, mD, mMode
local pBordG, pBordD, pMarge, pPlafond, pFond

local function tenter(py, mode)
	local q = pq
	if py < pPlafond or py + q.plh > pFond then return false end
	local g, d = libre(q.fx, py, q.plh, pMarge, pBordG, pBordD, q)
	if d - g >= q.besoin then
		q.ply, q.plw = py, q.besoin
		q.plx = math.Clamp(q.fx - q.besoin / 2, g, d - q.besoin)
		pChoix, pMode = true, mode
		return true
	end
	if d - g > mLarg then mLarg, mY, mG, mD, mMode = d - g, py, g, d, mode end
	return false
end


local function essais(q)
	local S = D.S
	local sous = q.fy + S(8)
	if tenter(sous, "pieds") then return end
	if not q.vide and tenter(q.hy - S(8) - q.plh, "tete") then return end
	local py = sous
	for _ = 1, 4 do
		local suivant = math.huge
		for j = 1, nPoses do
			local r = poses[j]
			if r.qui ~= q and py < r.y + r.h + pMarge and r.y < py + q.plh + pMarge
				and r.x < q.fx + q.besoin and r.x + r.w > q.fx - q.besoin then
				suivant = math.min(suivant, r.y + r.h + S(8))
			end
		end
		if suivant == math.huge or suivant <= py then return end
		py = suivant
		if tenter(py, "fil") then return end
	end
end







local function placerPlaques(w, h, reserves)
	local S = D.S
	nPoses = 0
	pBordG, pBordD, pMarge = S(10), w - S(10), S(4)
	pPlafond, pFond = S(8), h - S(6)
	for _, r in ipairs(reserves) do poser_(r[1], r[2], r[3], r[4], false) end
	for i = 1, nPlaces do
		local q = places[i]
		if not q.vide then poser_(q.fx - LARGE * q.ech, q.hy, 2 * LARGE * q.ech, q.fy - q.hy, q) end
	end
	for i = 1, nPlaces do
		local q = places[i]
		local sous = q.fy + S(8)
		pq, pChoix, pMode = q, false, nil
		mLarg, mY, mG, mD, mMode = -1, nil, nil, nil, nil
		q.compact = false
		essais(q)
		if not pChoix and not q.vide then

			q.compact, q.plh, q.besoin = true, S(PLAQUE_COMPACTE_H), q.besoinNom
			essais(q)
		end
		q.masque = false
		if not pChoix then
			if mY and mLarg >= S(52) then
				q.ply, pMode = mY, mMode
				q.plw = math.min(q.besoin, mLarg)
				q.plx = math.Clamp(q.fx - q.plw / 2, mG, math.max(mG, mD - q.plw))
			elseif q.vide then
				q.ply, q.plw, pMode = sous, q.besoin, "pieds"
				q.plx = q.fx - q.plw / 2
			else


				q.masque, q.ply, q.plw, q.plx, pMode = true, sous, 0, q.fx, nil
			end
		end
		q.plx = math.Clamp(q.plx, pBordG, math.max(pBordG, pBordD - q.plw))
		q.mode = pMode
		if not q.masque then poser_(q.plx, q.ply, q.plw, q.plh, false) end
	end
	pq = nil
end



local function mettreEnPage(w, h, piedsY, reserves)
	cadrer(w, h, piedsY)
	local S = D.S
	local cx0 = places[1] and places[1].x or 0
	for i = 1, nPlaces do
		local q = places[i]
		local fx, fy, z = projeter(q.x, q.y, 0)
		local _, hy = projeter(q.x, q.y, HAUT_PERSO)
		q.fx, q.fy, q.hy, q.z = fx, fy, hy, z
		q.ech = FOC / z

		q.ombre = 1 - (SC.Recul or 0.28) * math.Clamp((cx0 - q.x) / 160, 0, 1)

		local lacet = math.deg(math.atan2(CY - q.y, CX - q.x))
		if q.genre == "bd" then lacet = lacet + 10
		elseif q.genre == "arc" then lacet = lacet + (q.y > CY and -8 or 8) end
		q.lacet = lacet
		if q.rec then

			q.rec.pos, q.rec.ang = Vector(q.x, q.y, 0), Angle(0, lacet, 0)
			if IsValid(q.rec.ent) then
				q.rec.ent:SetPos(q.rec.pos)
				q.rec.ent:SetAngles(q.rec.ang)
			end
		end

		q.plh = S(q.vide and PLAQUE_VIDE_H or PLAQUE_H)
		local besoin
		if q.vide then
			besoin = D.Largeur(q.nom, "fort", 12.5) + 2 * S(PAD)
		else
			local wg = q.grade and (D.LargeurCapitales(q.grade, 10, 0.1) + (q.icone and S(16) or 0)) or 0
			besoin = math.max(D.Largeur(q.nom, "gras", 14.5), wg) + 2 * S(PAD)
		end
		q.besoin = math.Clamp(besoin, S(PLAQUE_MIN), S(PLAQUE_MAX))
		q.besoinNom = math.Clamp(D.Largeur(q.nom, "gras", 14.5) + 2 * S(PAD), S(56), S(PLAQUE_MAX))
		q.plw = q.besoin
	end
	placerPlaques(w, h, reserves)
	for i = 1, nPlaces do
		local q = places[i]

		local dispo = q.plw - 2 * S(PAD)
		if q.vide then
			q.nomAff = D.Tronquer(q.nom, "fort", 12.5, q.plw - 2 * S(8))
		elseif q.compact then
			q.nomAff, q.gradeAff, q.gradeW = D.Tronquer(q.nom, "gras", 14.5, dispo), nil, 0
		else
			q.nomAff = D.Tronquer(q.nom, "gras", 14.5, dispo)
			local place_ = dispo - (q.icone and S(16) or 0)
			q.gradeAff = q.grade and ((D.LargeurCapitales(q.grade, 10, 0.1) <= place_) and q.grade or nil) or nil
			q.gradeW = (q.gradeAff and D.LargeurCapitales(q.gradeAff, 10, 0.1) or 0) + (q.icone and S(16) or 0)
			if not q.gradeAff and q.icone then q.gradeW = S(12) end
		end

		if q.masque then
			q.zx, q.zy, q.zw, q.zh = q.fx - LARGE * q.ech, q.hy - S(4), 2 * LARGE * q.ech, q.fy - q.hy + S(4)
		else
			local larg = math.max(q.plw, 2 * LARGE * q.ech)
			local haut, bas = math.min(q.hy, q.ply) - S(4), math.max(q.fy, q.ply + q.plh)
			q.zx, q.zy, q.zw, q.zh = math.min(q.fx - larg / 2, q.plx), haut, larg, bas - haut
		end
	end

	for i = #ordre, 1, -1 do ordre[i] = nil end
	for i = 1, nPlaces do ordre[i] = i end
	table.sort(ordre, function(a, b) return places[a].z > places[b].z end)

	local gmin, gmax = math.huge, -math.huge
	for i = 1, nPlaces do gmin, gmax = math.min(gmin, places[i].fx), math.max(gmax, places[i].fx) end
	if nPlaces == 0 then gmin, gmax = w / 2, w / 2 end
	etat.solX = places[1] and places[1].fx or w / 2
	etat.solW = math.max(w * 0.55, (gmax - gmin) + w * 0.25)
	etat.solY = places[1] and places[1].fy or piedsY
	etat.tetes = math.huge
	for i = 1, nPlaces do etat.tetes = math.min(etat.tetes, places[i].hy) end
	if nPlaces == 0 then etat.tetes = h * 0.3 end
end



local function ouvrirFiche(sid)
	if not sid then return end
	F.CL.choix = sid
	local TB = G.Tablette
	if TB and TB.Aller then TB.Aller("membres") end
end

local en3D = false

local function passe3D(x, y, w, h, t, allumage)


	render.ClearDepth()
	cam.Start3D(CAM.pos, CAM.ang, CAM.fov, math.floor(x), math.floor(y), math.floor(w), math.floor(h), 5, 8000)
	en3D = true
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(CAM.pos)
	render.ResetModelLighting(0.03 * allumage, 0.034 * allumage, 0.046 * allumage)
	render.SetModelLighting(BOX_TOP, 0.12 * allumage, 0.13 * allumage, 0.15 * allumage)
	render.SetModelLighting(BOX_FRONT, 0.05 * allumage, 0.047 * allumage, 0.044 * allumage)
	regler(t, allumage)
	local tr = RealTime()
	local fondu = D.Fondu
	for _, i in ipairs(ordre) do
		local q = places[i]
		local r = q.rec
		local ent = r and r.ent
		if IsValid(ent) and tr >= r.apparu then
			local a = math.min(1, (tr - r.apparu) / 0.35)
			ent:SetCycle(((tr + r.phase) / r.dur) % 1)
			if r.cligne then
				local c = (tr + r.phase * 0.37) % 4.3
				ent:SetFlexWeight(r.cligne, c < 0.16 and math.sin(c / 0.16 * math.pi) or 0)
			end
			ent:SetEyeTarget(CAM.pos)

			ent:InvalidateBoneCache()
			ent:SetupBones()
			render.SetLocalModelLights(q.genre == "chef" and LUMIERES_CHEF or LUMIERES)
			render.SetColorModulation(q.ombre, q.ombre, q.ombre)
			render.SetBlend(fondu * (1 - (1 - a) * (1 - a)))
			ent:DrawModel()
		end
	end
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
	render.SetLocalModelLights(VIDE)
	render.SuppressEngineLighting(false)
	cam.End3D()
	en3D = false
end

local function reparer()
	if en3D then cam.End3D() en3D = false end
	render.SetBlend(1)
	render.SetLocalModelLights(VIDE)
	render.SuppressEngineLighting(false)
	render.SetColorModulation(1, 1, 1)
end


local function plaque(q, x, y, t)
	local S = D.S
	local sv = q.sv or 0
	local px, py = x + q.plx, y + q.ply - sv * S(2)
	local pw, ph = q.plw, q.plh
	if q.vide then
		D.Boite(px, py, pw, ph, 10, t.fond, 140)
		D.Filet(px, py, pw, ph, 10, t.filet, 24)
		D.Texte(q.nomAff, "fort", 12.5, px + pw / 2, py + ph / 2 + 12.5 * 0.36 * D.k, t.texte, 1, D.T3)
		return
	end
	D.Ombre(px, py, pw, ph, 10, 90, 3)
	D.Boite(px, py, pw, ph, 10, t.fond, 214)
	D.Boite(px, py, pw, ph, 10, t.verre, 12 + 14 * sv)
	if q.moi then
		D.Filet(px, py, pw, ph, 10, t.accent, 150 + 60 * sv)
	else
		D.Filet(px, py, pw, ph, 10, t.filet, 40 + 50 * sv)
	end
	if q.compact then
		D.Texte(q.nomAff, "gras", 14.5, px + pw / 2, py + ph / 2 + 14.5 * 0.36 * D.k, q.fort and t.accent or t.texte, 1, D.T1)
		return
	end
	D.Texte(q.nomAff, "gras", 14.5, px + pw / 2, py + S(19), t.texte, 1, D.T1)
	local cg = q.fort and t.accent or t.texte
	local ag = q.fort and 255 or D.T2
	local gx = px + pw / 2 - q.gradeW / 2
	if q.icone then
		D.Icone(q.icone, gx, py + S(26.5), S(12), cg, ag)
		gx = gx + S(16)
	end
	if q.gradeAff then D.Capitales(q.gradeAff, 10, gx, py + S(36.5), cg, 0.1, 0, ag) end
end

local reservesTout = {}
local plusR = { 0, 0, 0, 0 }





function S3.Dessiner(x, y, w, h, fam, Z, t, cadre)
	local S = D.S
	local o = G.MonOrga()
	if not o or not fam then return end
	mesurerConvention()
	local tr = RealTime()

	if tr >= etat.rosterA or etat.version ~= fam.version then
		etat.rosterA = tr + 0.5
		etat.version = fam.version
		composer(fam, o)
	end


	local fw, fh = math.floor(w), math.floor(h)
	local bas = cadre and cadre.bas or (h - S(22))
	local cle = cadre and cadre.cle or 0
	if etat.sale or etat.cw ~= fw or etat.ch ~= fh or etat.ck ~= D.k or etat.cb ~= bas or etat.cr ~= cle then
		etat.sale, etat.cw, etat.ch, etat.ck, etat.cb, etat.cr = false, fw, fh, D.k, bas, cle
		for i = #reservesTout, 1, -1 do reservesTout[i] = nil end
		for i, r in ipairs(cadre and cadre.reserves or VIDE) do reservesTout[i] = r end
		if etat.extraTxt then
			local cw, ch = S(84), S(60)
			plusR[1], plusR[2], plusR[3], plusR[4] = w - S(22) - cw, h - S(22) - ch, cw, ch
			reservesTout[#reservesTout + 1] = plusR
		end

		mettreEnPage(w, h, bas - S(14) - S(PLAQUE_H) - S(8), reservesTout)
	end

	for i = 1, nPlaces do
		local q = places[i]
		q.sv = (not q.vide and Z) and Z:Survol(q.zid) or 0
	end


	D.Ombre(x, y, w, h, 20, 110, 6)
	D.Boite(x, y, w, h, 20, t.fond, 255)
	D.Masque(x, y, w, h, 20)
	D.Degrade(x, y, w, h * 0.62, t.fondHaut, 255, true)
	D.Lueur(x + etat.solX, y + etat.tetes + h * 0.12, w * 1.1, h * 1.0, t.lueur, 50)
	D.Lueur(x + etat.solX, y + etat.tetes + h * 0.04, w * 0.46, h * 0.55, t.texte, 12)
	D.Degrade(x, y + etat.solY - h * 0.1, w, h - etat.solY + h * 0.1, OMBRE, 120, true, true)


	D.Lueur(x + etat.solX, y + etat.solY - S(4), etat.solW, etat.solW * 0.22, t.lueur, 62, true)
	for _, i in ipairs(ordre) do
		local q = places[i]
		local sw = 54 * q.ech
		local la = not q.vide and q.rec and tr >= q.rec.apparu

		if q.vide or (la and q.genre == "chef") then
			local rh = sw * math.Clamp(CZ / q.z, 0.16, 0.5)
			D.Image("anneau", x + q.fx - sw / 2, y + q.fy - rh / 2, sw, rh, t.filet, 70)
		end
		if la then
			D.Lueur(x + q.fx, y + q.fy, sw * 1.25, sw * 0.3, OMBRE, 200)
			if q.sv > 0 then D.Lueur(x + q.fx, y + q.fy, sw * 2.2, sw * 0.6, t.lueur, 80 * q.sv, true) end
		end
		if q.mode == "fil" and (q.vide or (q.rec and tr >= q.rec.apparu)) then
			D.Rect(x + q.fx, y + q.fy + S(4), math.max(1, S(1)), q.ply - q.fy - S(4), t.filet, 40 + 30 * q.sv)
		end
	end
	D.Image("vignette", x - w * 0.08, y - h * 0.08, w * 1.16, h * 1.16, t.fond, 0.55)
	D.FinMasque()


	local allumage = 0.22 + 0.78 * D.Sortie((tr - etat.entreeA) / 0.6)
	local ok, err = pcall(passe3D, x, y, w, h, t, allumage)
	if not ok then
		reparer()
		if not etat.erreurDite then
			etat.erreurDite = true
			ErrorNoHalt("[Kaven Familles] scène de l'accueil : " .. tostring(err) .. "\n")
		end
	end
	D.Filet(x, y, w, h, 20, t.filet, 34)


	for _, i in ipairs(ordre) do
		local q = places[i]
		if not q.masque and (q.vide or (q.rec and tr >= q.rec.apparu)) then plaque(q, x, y, t) end
		if not q.vide and q.sid and Z then Z:Ajouter(q.zid, x + q.zx, y + q.zy, q.zw, q.zh, ouvrirFiche, q.sid) end
	end

	if etat.extraTxt then
		local px, py, pw, ph = x + plusR[1], y + plusR[2], plusR[3], plusR[4]
		D.Boite(px, py, pw, ph, 20, t.fond, 186)
		D.Filet(px, py, pw, ph, 20, t.filet, 30)
		D.Texte(etat.extraTxt, "titre", 22, px + pw / 2, py + S(30), t.accent, 1)
		D.Texte("en ville", "moyen", 12.5, px + pw / 2, py + S(48), t.texte, 1, D.T3)
	end
end


function S3.Plaques()
	return places, nPlaces
end


function S3.Entree()
	etat.actif = true
	etat.entreeA = RealTime()
	etat.rosterA = 0
	etat.version = nil
	etat.sale = true
	etat.erreurDite = nil
end


function S3.Sortie()
	etat.actif = false
	toutRetirer()
	for i = 1, #places do places[i].joueur, places[i].rec, places[i].vide = nil, nil, true end
	nPlaces = 0
	etat.extra, etat.extraTxt = 0, nil
end


function S3.Invalider()
	etat.rosterA = 0
end

