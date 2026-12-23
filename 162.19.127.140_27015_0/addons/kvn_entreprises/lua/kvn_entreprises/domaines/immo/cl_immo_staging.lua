-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/immo/cl_immo_staging.lua











local E = KvnEntreprises
local IM = E.Immo
local CM = E.Commandes
local S = IM and IM.cl
if not (S and CM and CM.HUD) then return end
local H = CM.HUD
local K = H.K
local C2 = S.C
local F = S.F
local floor, min, max, Clamp = math.floor, math.min, math.max, math.Clamp
local LEFT, CENTER, RIGHT, TOP = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP
local KS = E.Config.Immo.staging

local COUL_STYLE = { chic = C2["or"], moderne = C2.sarcelle, familial = C2.menthe, exterieur = C2.c100 }


local TEINTE = { vert = { 0.35, 1, 0.55 }, rouge = { 1, 0.3, 0.25 } }
local MAT_FANTOME = CreateMaterial("kvn_ent_immo_fantome", "VertexLitGeneric", { ["$basetexture"] = "color/white",
	["$translucent"] = "1", ["$vertexalpha"] = "1", ["$vertexcolor"] = "1" })
local POINT = Color(34, 201, 190, 150)
local HAUT = Vector(0, 0, 1)



local function debut(m)
	m.bien = IM.Bien(net.ReadUInt(8))
	m.style = net.ReadString()
	m.strict = net.ReadBool()
	local dp = net.ReadUInt(4)
	m.cibles, m.cibles_set = {}, {}
	for t = 1, net.ReadUInt(2) do
		local i = net.ReadUInt(4)
		m.cibles[t] = i
		m.cibles_set[i] = true
	end
	m.demande = dp > 0 and { piece = dp, type = "bureau" } or nil
	m.cartons = {}
	for k = 1, net.ReadUInt(4) do
		local mm = IM.Modeles.meubles[net.ReadUInt(6)]
		local p = net.ReadVector()
		m.cartons[k] = { m = mm, pos = p, rayon = 18, haut = 18, prompt = p + Vector(0, 0, 26),
			verbe = mm and ("Prendre : " .. mm.nom) or "Prendre", style = mm and (IM.Styles[mm.style] or mm.style) or "" }
	end
	local nom, modele, pos, lacet = net.ReadString(), net.ReadString(), net.ReadVector(), net.ReadUInt(9)
	S.PoserPnj(1, nom, modele, pos, lacet)
	m.panneau = net.ReadVector()
	m.lacet_panneau = net.ReadUInt(9)
	m.poses, m.liste_poses = {}, {}
	m.chemin = {}
	m.criteres = { du_style = 0, total = 0, meublees = 0, demande_ok = m.demande == nil, etoiles = 1 }
	m.styleNom = IM.Styles[m.style] or m.style
end

local function listePoses(m)
	local l = m.liste_poses
	for i = #l, 1, -1 do l[i] = nil end
	for n, p in pairs(m.poses) do l[#l + 1] = p end
end

local function etat(quoi, m)
	if quoi == IM.ETAT.MEUBLE then
		local idx, rot = net.ReadUInt(6), net.ReadUInt(3)
		m.porte = idx > 0 and IM.Modeles.meubles[idx] or nil
		m.rot = rot
	elseif quoi == IM.ETAT.POSE then
		local n = net.ReadUInt(5)
		if net.ReadBool() then
			local pos, idx, lacet = net.ReadVector(), net.ReadUInt(6), net.ReadUInt(9)
			local mm = IM.Modeles.meubles[idx]


			local em = mm and IM.Emprise(mm) or { prof = 20, larg = 20, haut = 40, lever = 0, cx = 0, cy = 0, face = 0 }
			local c, front = IM.CentreMeuble(em, pos, lacet)
			local h = math.min(40, em.haut * 0.5)
			m.poses[n] = { pos = c, c = c, front = front, prof = em.prof, larg = em.larg, rayon = math.max(20, math.min(em.prof, em.larg)),
				piece = IM.PieceDe(m.bien, c), sol = mm and mm.sol, haut = h, prompt = c + Vector(0, 0, h) }
		else
			m.poses[n] = nil
		end
		listePoses(m)
	elseif quoi == IM.ETAT.CRITERES then
		local c = m.criteres
		c.du_style, c.total, c.meublees, c.demande_ok, c.etoiles = net.ReadUInt(4), net.ReadUInt(4), net.ReadUInt(2), net.ReadBool(), net.ReadUInt(3)
		m.lignes = nil
	elseif quoi == IM.ETAT.CARTON then
		local n = net.ReadUInt(4)
		if m.cartons[n] then m.cartons[n].cache = true end
	elseif quoi == IM.ETAT.CHEMIN then
		local marche = net.ReadBool()
		local pts = {}
		for j = 1, net.ReadUInt(6) do pts[j] = net.ReadVector() end
		if marche then

			local p = S.pnj[1]
			if p then p.etat = IM.PNJ.CHEMIN p.chemin = pts end
			m.captureFin = true
			m.porte = nil
		else
			m.cheminServeur = pts
		end
	end
end



local function fantome(m, modele)
	if IsValid(m.fantome) and m.fantomeModele == modele then return m.fantome end
	if IsValid(m.fantome) then m.fantome:Remove() end
	m.fantome = ClientsideModel(modele, RENDERGROUP_TRANSLUCENT)
	m.fantomeModele = modele
	if IsValid(m.fantome) then m.fantome:SetNoDraw(true) end
	return m.fantome
end

local TR = { mask = IM.MASQUE }
local function think(m, now, dt, moi)
	local cm = CM.cl and CM.cl.m
	local etape = cm and cm.i or 0

	if etape >= 2 and not m.cheminServeur and not m.cheminFini then
		local p = moi:GetPos()
		local c = m.chemin
		if #c == 0 or c[#c]:DistToSqr(p) > 400 then c[#c + 1] = Vector(p.x, p.y, p.z) end
		local i = IM.PieceDe(m.bien, p)
		if i and m.cibles_set[i] then
			m.cheminFini = true

			m.vue = { origine = moi:EyePos(), piece = i }
		end
	end

	local mm = m.porte
	if mm and etape >= 2 then
		local f = fantome(m, E.Modele(mm.modele))
		if IsValid(f) then
			local eye, aim = moi:EyePos(), moi:GetAimVector()
			TR.start = eye
			TR.endpos = eye + aim * (KS.portee + 40)
			TR.filter = moi
			local tr = util.TraceLine(TR)


			local q, a2, posR, lacetR = IM.PlacerMeuble(m.bien, m.cibles_set, tr, mm, m.rot, EyeAngles().y, m.liste_poses,
				m.cheminServeur or m.chemin, eye)
			m.angF = m.angF or Angle()
			if q then
				m.raison = nil
				f:SetPos(q)
				m.angF:SetUnpacked(0, a2, 0)
				f:SetAngles(m.angF)
				m.fantomeEtat = "vert"
			else
				m.raison = a2
				local p2 = isvector(posR) and posR or (tr.Hit and tr.HitPos or nil)
				if p2 then
					f:SetPos(p2)
					m.angF:SetUnpacked(0, isnumber(lacetR) and lacetR or (EyeAngles().y + 180 + (m.rot or 0) * 45), 0)
					f:SetAngles(m.angF)
					m.fantomeEtat = "rouge"
				else
					m.fantomeEtat = nil
				end
			end
		end
	elseif IsValid(m.fantome) then
		m.fantome:Remove()
		m.fantome = nil
	end
end


local function criteres(m, now)
	local kk = S.k or 1
	local c = m.criteres
	if not m.lignes then
		local nom = string.lower(m.styleNom)
		local besoin = KS.par_piece * #m.cibles
		m.lignes = {
			{ c.total > 0 and c.du_style == c.total, c.du_style .. " meuble" .. (c.du_style > 1 and "s " or " ") .. nom .. (c.du_style > 1 and "s" or "") .. " sur " .. max(c.total, besoin) },
			{ c.meublees >= #m.cibles, #m.cibles > 1 and ("Chaque pièce meublée (" .. c.meublees .. "/" .. #m.cibles .. ")") or (c.meublees >= 1 and "La pièce est meublée" or "Meuble la pièce (" .. KS.par_piece .. " meubles)") },
			{ true, "Passages libres" },
		}
		if m.demande then m.lignes[#m.lignes + 1] = { c.demande_ok, "Un coin bureau dans la chambre" } end
	end
	local w = floor(290 * kk)
	local h = floor((14 + 26 + #m.lignes * 25 + 8 + 22 + 12) * kk)
	local x, y = S.PlaceCote(w)
	H.Panneau(x, y, w, h, 1)
	H.Texte("Style : ", F.nom, x + 14 * kk, y + 14 * kk, C2.c66, LEFT, TOP)
	surface.SetFont(F.nom)
	local tw = surface.GetTextSize("Style : ")
	H.Texte(m.styleNom, F.nom, x + 14 * kk + tw, y + 14 * kk, COUL_STYLE[m.style] or C2.c100, LEFT, TOP)
	for j, l in ipairs(m.lignes) do
		local yy = y + (14 + 26 + (j - 1) * 25) * kk
		S.Icone(l[1] and "coche" or "croix", x + 14 * kk, yy + 2 * kk, 16 * kk, 16 * kk, l[1] and C2.sarcelle or C2.c46)
		H.Texte(l[2], F.texte2, x + 38 * kk, yy, l[1] and C2.c100 or C2.c66, LEFT, TOP)
	end
	local ys = y + (14 + 26 + #m.lignes * 25 + 8) * kk
	for e = 1, 5 do
		local on = c.total > 0 and e <= (c.etoiles or 0)
		S.Icone("etoile", x + 14 * kk + (e - 1) * 24 * kk, ys, 20 * kk, 20 * kk, on and C2["or"] or C2.piste)
	end
	if m.strict then H.Texte("Style pur exigé", F.petit, x + w - 14 * kk, ys + 2 * kk, C2.corail, RIGHT, TOP) end
	S.Cote(x, y, w, h)
end


local function rangee(m, now)
	local kk = S.k or 1
	local W, Hh = ScrW(), ScrH()
	local texte = m.raison and (IM.MotsStaging[m.raison] or "Pas ici") or "Clic gauche : poser"
	local bon = m.raison == nil
	if m.rangeeTexte ~= texte or m.rangeeK ~= kk then
		m.rangeeTexte, m.rangeeK = texte, kk
		surface.SetFont(H.Pol.prompt)
		m.rangeeW1 = surface.GetTextSize(texte) + 2 * 14 * kk + (bon and 22 * kk or 0)
		m.rangeeW2 = surface.GetTextSize("Clic droit : tourner") + 2 * 14 * kk + 22 * kk
	end
	local gap = 16 * kk
	local tot = m.rangeeW1 + gap + m.rangeeW2
	local y = floor(Hh - 96 * kk - 40 * kk - 16 * kk - 44 * kk)
	local x = floor(W / 2 - tot / 2)
	local h = floor(44 * kk)
	H.Panneau(x, y, m.rangeeW1, h, 1, true)
	if bon then S.Icone("souris_g", x + 14 * kk, y + h / 2 - 10 * kk, 15 * kk, 20 * kk, C2.c100) end
	H.Texte(texte, H.Pol.prompt, x + 14 * kk + (bon and 22 * kk or 0), y + h / 2, bon and C2.c100 or C2.corail, LEFT, CENTER)
	local x2 = x + m.rangeeW1 + gap
	H.Panneau(x2, y, m.rangeeW2, h, 1, true)
	S.Icone("souris_d", x2 + 14 * kk, y + h / 2 - 10 * kk, 15 * kk, 20 * kk, C2.c100)
	H.Texte("Clic droit : tourner", H.Pol.prompt, x2 + 14 * kk + 22 * kk, y + h / 2, C2.c100, LEFT, CENTER)
	S.rangeeY = y
	S.boiteRangee = S.boiteRangee or {}
	S.boiteRangee[1], S.boiteRangee[2], S.boiteRangee[3], S.boiteRangee[4] = x, y, tot, h
end




local function vueFinale(m)
	local i = (m.vue and m.vue.piece) or m.cibles[1]
	local pc = m.bien and m.bien.pieces[i]
	if not pc then return nil end
	local cx, cy, cz, n = 0, 0, 0, 0
	for _, p in pairs(m.poses) do
		if p.piece == i then cx, cy, cz, n = cx + p.pos.x, cy + p.pos.y, cz + p.pos.z, n + 1 end
	end
	local centre = n > 0 and Vector(cx / n, cy / n, cz / n + 24) or Vector(pc.pos.x, pc.pos.y, pc.pos.z + 40)



	local base = Vector(pc.pos.x, pc.pos.y, pc.pos.z + 62)


	local etale = 50
	for _, p in pairs(m.poses) do
		if p.piece == i then etale = math.max(etale, math.sqrt((p.pos.x - centre.x) ^ 2 + (p.pos.y - centre.y) ^ 2) + 50) end
	end
	local voulue = Clamp(etale * 1.9, 110, 280)
	local o, od
	for k = 0, 15 do
		local a = math.rad(k * 22.5)
		local d = Vector(math.cos(a), math.sin(a), 0)
		local tr = util.TraceLine({ start = base, endpos = base + d * 420, mask = IM.MASQUE })
		local l = (tr.Hit and (tr.Fraction or 1) or 1) * 420 - 18
		if l > 30 and not tr.StartSolid then
			local q = base + d * l
			local tv = util.TraceLine({ start = q, endpos = centre, mask = IM.MASQUE })
			local dc = q:Distance(centre)

			if dc > voulue + 20 then
				local qq = centre + (q - centre):GetNormalized() * voulue
				qq.z = q.z
				if IM.PieceDe(m.bien, Vector(qq.x, qq.y, pc.pos.z)) == i then q, dc = qq, voulue end
			end
			local ecart = math.abs(dc - voulue)
			if (not tv.Hit or (tv.Fraction or 0) > 0.97) and IM.PieceDe(m.bien, Vector(q.x, q.y, pc.pos.z)) == i and dc > 60
				and (not od or ecart < od) then o, od = q, ecart end
		end
	end
	o = o or base
	if o:DistToSqr(centre) < 400 then centre = centre + Vector(60, 0, -20) end
	local dir = centre - o
	local ang = dir:Angle()

	local demi = 25
	local df = dir:GetNormalized()
	for _, p in pairs(m.poses) do
		if p.piece == i then
			local v = (p.pos + Vector(0, 0, 20) - o):GetNormalized()
			demi = math.max(demi, math.deg(math.acos(Clamp(v:Dot(df), -1, 1))) + 12)
		end
	end
	return o, ang, Clamp(2 * demi, 60, 100)
end

local function photosFin(m)
	local o, ang, champ = vueFinale(m)
	if not o then return end
	m.apres = S.Capturer(9, 1, o, ang, champ)

	local caches = {}
	for _, x in pairs(CM.cl and CM.cl.objets or {}) do
		if IsValid(x.csm) and not x.csm:GetNoDraw() then caches[#caches + 1] = x.csm x.csm:SetNoDraw(true) end
	end
	for _, p in pairs(S.pnj) do
		if IsValid(p.csm) and not p.csm:GetNoDraw() then caches[#caches + 1] = p.csm p.csm:SetNoDraw(true) end
	end
	m.avant = S.Capturer(9, 0, o, ang, champ)
	for _, c in ipairs(caches) do c:SetNoDraw(false) end
end

local function hud(m, now)
	if m.captureFin then
		m.captureFin = nil
		photosFin(m)
	end
	criteres(m, now)
	S.rangeeY = nil
	if m.porte then rangee(m, now)
	else

		local vc = S.Vise(m.cartons, 110, 18, 18)
		if vc then S.Prompt(m.cartons[vc].prompt, m.cartons[vc].verbe, "e")
		else
			local vp = S.Vise(m.liste_poses, 130, 26, 24)
			if vp then S.Prompt(m.liste_poses[vp].prompt, "Reprendre le meuble", "e") end
		end
	end
end


local ANG = Angle()
local O = Vector()
local function monde(m, now, eye)



	local vise = not m.porte and S.Vise(m.cartons, 110, 18, 18) or nil
	for k, c in ipairs(m.cartons) do
		if not c.cache and c.m then
			local dx, dy = eye.x - c.pos.x, eye.y - c.pos.y
			local d2 = dx * dx + dy * dy
			if d2 < 640 * 640 then
				local quart = math.floor((math.deg(math.atan2(dy, dx)) + 45) / 90) * 90
				ANG:SetUnpacked(0, quart + 90, 0)
				O:SetUnpacked(c.pos.x, c.pos.y, c.pos.z + 2 * IM.CARTON.demi + 0.4)
				cam.Start3D2D(O, ANG, 0.05)
					surface.SetFont(F.nom3d)
					local tw = surface.GetTextSize(c.m.nom)
					local w = Clamp(tw + 40, 300, 620)
					local h = 150
					local a = k == vise and 1 or Clamp(1.3 - math.sqrt(d2) / 640, 0.55, 0.92)
					surface.SetDrawColor(246, 242, 232, 255 * a)
					surface.DrawRect(-w / 2, -h / 2, w, h)
					local cs = COUL_STYLE[c.m.style] or C2.c66
					surface.SetDrawColor(cs.r, cs.g, cs.b, 255 * a)
					surface.DrawRect(-w / 2, -h / 2, w, 26)
					surface.SetAlphaMultiplier(a)
					draw.SimpleText(c.m.nom, F.nom3d, 0, -2, C2.encre, CENTER, CENTER)
					draw.SimpleText(c.style, F.texte3d, 0, 44, C2.encre, CENTER, CENTER)
					surface.SetAlphaMultiplier(1)
				cam.End3D2D()
			end
		end
	end

	local f = m.fantome
	if m.porte and m.fantomeEtat and IsValid(f) then
		local t = TEINTE[m.fantomeEtat]
		render.MaterialOverride(MAT_FANTOME)
		render.SetColorModulation(t[1], t[2], t[3])
		render.SetBlend(0.55)
		f:DrawModel()
		render.SetBlend(1)
		render.SetColorModulation(1, 1, 1)
		render.MaterialOverride(nil)
	end
	if m.porte then
		local ch = m.cheminServeur or m.chemin
		render.SetColorMaterial()
		for j = 1, #ch - 1 do
			local a, b = ch[j], ch[j + 1]
			local l = a:Distance(b)
			local n = math.max(1, floor(l / 26))
			for s = 0, n - 1 do
				local f = s / n
				O:SetUnpacked(a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f, a.z + (b.z - a.z) * f + 2)
				render.DrawQuadEasy(O, HAUT, 5, 5, POINT, 0)
			end
		end
	end
end


local function recap(r, now)
	local age = now - r.t0
	if age > 6 then return false end
	local L = CM.cl and CM.cl.L
	local rb = L and L.recap
	if not rb then return age < 1 end
	local kk = L.k
	local pw, ph, gap = floor(228 * kk), floor(128 * kk), floor(16 * kk)
	local tot = 2 * pw + gap
	local x = floor(L.W / 2 - tot / 2)
	local y = rb.y + rb.h + floor(14 * kk)
	local a = Clamp(min((age - 0.6) / 0.3, (6 - age) / 0.4), 0, 1)
	local bord = max(2, floor(4 * kk))
	local bas = floor(28 * kk)
	for j = 0, 1 do
		local px = x + j * (pw + gap)
		surface.SetDrawColor(250, 248, 240, 255 * a)
		surface.DrawRect(px - bord, y - bord, pw + 2 * bord, ph + 2 * bord + bas)
		S.DessinerPhoto(9, j, px, y, pw, ph, a)
		H.Texte(j == 0 and "AVANT" or "APRÈS", F.nom, px + 4 * kk, y + ph + 1 * kk, j == 0 and C2.encre or K.encre, LEFT, TOP, a)
	end
	S.boiteRecap = S.boiteRecap or {}
	S.boiteRecap[1], S.boiteRecap[2], S.boiteRecap[3], S.boiteRecap[4] = x - bord, y - bord, tot + 2 * bord, ph + 2 * bord + bas
	return true
end

local function fin(m)
	if IsValid(m.fantome) then m.fantome:Remove() end
	m.fantome = nil
	if m.avant and m.apres then S.recap = { genre = IM.GENRE.STAGING, t0 = RealTime() } end
end

S.genres[IM.GENRE.STAGING] = { debut = debut, etat = etat, think = think, hud = hud, monde = monde, recap = recap, fin = fin,
	nettoyer = function() local m = S.m if m and IsValid(m.fantome) then m.fantome:Remove() end end }

