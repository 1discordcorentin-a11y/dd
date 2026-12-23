-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/immo/cl_immo.lua















KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
local IM = E.Immo
local CM = E.Commandes
if not (IM and CM and CM.HUD) then return end
local H = CM.HUD


local CROCHETS = { "Think", "HUDPaint", "PostDrawTranslucentRenderables", "PlayerBindPress", "KvnEnt_PleinEcran",
	"RenderScreenspaceEffects", "OnScreenSizeChanged", "KavenCacherPorte" }
for _, c in ipairs(CROCHETS) do hook.Remove(c, "KvnEnt_Immo") end
if IM.cl then
	for _, p in pairs(IM.cl.pnj or {}) do if IsValid(p.csm) then p.csm:Remove() end end
	for _, p in ipairs(IM.cl.sorties or {}) do if IsValid(p.csm) then p.csm:Remove() end end
	if IM.cl.nettoyer then pcall(IM.cl.nettoyer) end
end
IM.cl = { pnj = {}, sorties = {}, alertes = {}, mat = {}, genres = IM.cl and IM.cl.genres or {} }
local S = IM.cl
local R = IM.REACTION
local floor, min, max, Clamp = math.floor, math.min, math.max, math.Clamp
local LEFT, CENTER, TOP = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP



local K = H.K
local C2 = {
	rose = H.Couleur({ 255, 120, 150 }, 1, { 118, 124, 120 }), corail = K.corail, sarcelle = K.sarcelle, jaune = K.jaune,
	["or"] = K["or"], c100 = K.c100, c66 = K.c66, c46 = K.c46, menthe = K.menthe, vert = K.vert,
	mondeC = K.mondeC, mondeC66 = K.mondeC66, ombre = K.ombre, encre = K.encre,
	blanc = Color(255, 255, 255, 255), verre = Color(15, 42, 51, 225), voile = Color(255, 255, 255, 0),
	filet = H.Couleur({ 244, 247, 243 }, 0.10), piste = K.piste, bleu = H.Couleur({ 90, 160, 255 }, 1, { 118, 124, 120 }),
}
S.C = C2

local COUL_REAC = { [R.COEUR] = C2.rose, [R.BOF] = C2.c66, [R.MOUE] = C2.corail, [R.QUESTION] = C2.jaune, [R.COLERE] = C2.corail,
	[R.RIRE] = C2.jaune, [R.MERCI] = C2.sarcelle }
local ICONE_REAC = { [R.COEUR] = "coeur", [R.BOF] = "bof", [R.MOUE] = "moue", [R.QUESTION] = "question", [R.COLERE] = "colere",
	[R.RIRE] = "rire", [R.MERCI] = "merci" }
S.COUL_REAC, S.ICONE_REAC = COUL_REAC, ICONE_REAC

local F = { nom = "KvnEnt.Immo.Nom", texte = "KvnEnt.Immo.Texte", texte2 = "KvnEnt.Immo.Texte2", petit = "KvnEnt.Immo.Petit",
	lettre = "KvnEnt.Immo.Lettre", nom3d = "KvnEnt.Immo.Nom3D", texte3d = "KvnEnt.Immo.Texte3D", titre3d = "KvnEnt.Immo.Titre3D",
	chiffre = "KvnEnt.Immo.Chiffre", nomO = "KvnEnt.Immo.NomO", texteO = "KvnEnt.Immo.TexteO" }
S.F = F
local POLICES = {
	{ F.nom, "Kaven Texte Fort", 18 }, { F.texte, "Kaven Texte Moyen", 20 }, { F.texte2, "Kaven Texte Moyen", 17 },
	{ F.petit, "Kaven Texte Moyen", 15 }, { F.lettre, "Kaven Titre", 46, 1.145 }, { F.chiffre, "Kaven Texte Fort", 17 },
	{ F.nomO, "Kaven Texte Fort", 18, nil, 3 }, { F.texteO, "Kaven Texte Moyen", 20, nil, 3 },
}
function S.Polices()
	local k = min(ScrW() / 1920, ScrH() / 1080)
	S.k = k
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], { font = p[2], size = max(8, floor(p[3] * (p[4] or 1.251) * k + 0.5)), weight = 400,
			antialias = true, extended = true, blursize = p[5] and floor(p[5] * k + 0.5) or nil })
	end

	surface.CreateFont(F.nom3d, { font = "Kaven Texte Fort", size = 40, weight = 400, antialias = true, extended = true })
	surface.CreateFont(F.texte3d, { font = "Kaven Texte Moyen", size = 34, weight = 400, antialias = true, extended = true })
	surface.CreateFont(F.titre3d, { font = "Kaven Titre", size = 96, weight = 400, antialias = true, extended = true })
	S.lay = nil
end


function S.Images()
	if S.imagesPretes then return end
	local imgs = KVN_ENT_IMMO_IMAGES
	if not istable(imgs) then return end
	S.imagesPretes = true
	file.CreateDir("kvn_entreprises")
	for nom, b64 in pairs(imgs) do
		local chemin = "kvn_entreprises/immo_" .. nom .. ".png"
		local octets = util.Base64Decode(b64)
		if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
		S.mat[nom] = Material("data/" .. chemin, "smooth noclamp")
	end
	KVN_ENT_IMMO_IMAGES = nil
end


function S.Icone(nom, x, y, w, h, c, a)
	local m = S.mat[nom] or (H.Mat and H.Mat[nom])
	if not m then return false end
	surface.SetMaterial(m)
	surface.SetDrawColor(c.r, c.g, c.b, (c.a or 255) * (a or 1))
	surface.DrawTexturedRect(x, y, w, h)
	return true
end



local menusT, menus = 0, false

function S.Cache()
	if hook.Run("HUDShouldDraw", "KvnEntreprises") == false then return true end
	if gui.IsGameUIVisible() then return true end
	local now = RealTime()
	if now >= menusT then
		menusT = now + 0.2
		local Me = KAVEN and KAVEN.Menus
		menus = (Me and isfunction(Me.Nouveau) and Me.Nouveau(nil, nil) ~= nil) == true
	end
	return menus
end



local SEQ = {}
local function seq(csm, nom, repli)
	local m = csm:GetModel() or ""
	SEQ[m] = SEQ[m] or {}
	local c = SEQ[m][nom]
	if c == nil then
		c = csm:LookupSequence(nom) or -1
		SEQ[m][nom] = c
	end
	if c < 0 and repli then return seq(csm, repli) end
	return c
end

local SEQ_REAC = { [R.MOUE] = "idle_all_angry", [R.COLERE] = "idle_all_angry", [R.RIRE] = "taunt_laugh", [R.COEUR] = "idle_all_02",
	[R.MERCI] = "idle_all_02", [R.QUESTION] = "idle_all_01", [R.BOF] = "idle_all_01" }


function S.PoserPnj(i, nom, modele, pos, lacet)
	local p = S.pnj[i]
	if p and IsValid(p.csm) and p.modele ~= modele then p.csm:Remove() p = nil end
	if not p then
		p = { i = i }
		S.pnj[i] = p
	end
	p.nom, p.modele = nom, modele
	if not IsValid(p.csm) then
		p.csm = ClientsideModel(modele, RENDERGROUP_OPAQUE)
		if IsValid(p.csm) then
			p.csm:SetRenderMode(RENDERMODE_TRANSCOLOR)
			p.col = Color(255, 255, 255, 0)
			p.csm:SetColor(p.col)
		end
	end
	p.s = IM.NouveauSuiveur(pos)
	p.s.lacet = lacet or 0
	p.lacet = lacet or 0
	p.etat = IM.PNJ.ATTEND
	p.apparu = RealTime()
	p.fondu = nil
	p.reac = nil
	p.t0 = RealTime()
	return p
end

local function vue(a, b)
	local tr = util.TraceLine({ start = a + Vector(0, 0, 40), endpos = b + Vector(0, 0, 40), mask = IM.MASQUE })
	return not tr.Hit or (tr.Fraction or 0) >= 0.98
end

local function lerpAngle(a, b, f) return a + math.AngleDifference(b, a) * f end


local function animerPnj(p, dt, now, moi)
	local csm = p.csm
	if not IsValid(csm) then return end
	local v = 0
	if p.etat == IM.PNJ.SUIT then
		local meneur = (p.i == 2 and S.pnj[1] and S.pnj[1].etat == IM.PNJ.SUIT) and S.pnj[1].s.pos or moi:GetPos()
		v = IM.Suivre(p.s, meneur, dt, vue, IM.PorteEntre)
	elseif p.etat == IM.PNJ.CHEMIN and p.chemin then
		local q = p.chemin[1]
		if q then
			local d = p.s.pos:Distance(q)
			local pas = 110 * dt
			if d <= pas then
				p.s.pos = Vector(q.x, q.y, q.z)
				table.remove(p.chemin, 1)
			else
				local f = pas / d
				p.s.pos = Vector(p.s.pos.x + (q.x - p.s.pos.x) * f, p.s.pos.y + (q.y - p.s.pos.y) * f, p.s.pos.z + (q.z - p.s.pos.z) * f)
				p.s.lacet = math.deg(math.atan2(q.y - p.s.pos.y, q.x - p.s.pos.x))
			end
			v = 110
		end
	elseif p.cible_pos then

		local d = p.s.pos:Distance(p.cible_pos)
		if d > 1 then
			local f = min(1, dt * 6)
			p.s.pos = LerpVector(f, p.s.pos, p.cible_pos)
			if d > 8 then v = 60 end
		end
	end

	local voulu = p.s.lacet
	if v < 5 then
		local cible = (p.regarde and now < p.regarde_fin) and p.regarde or moi:GetPos()
		local dx, dy = cible.x - p.s.pos.x, cible.y - p.s.pos.y
		if dx * dx + dy * dy > 100 then voulu = math.deg(math.atan2(dy, dx)) end
	end
	p.lacet = lerpAngle(p.lacet, voulu, min(1, dt * 7))
	p.ang = p.ang or Angle()
	p.ang:SetUnpacked(0, p.lacet, 0)
	csm:SetPos(p.s.pos)
	csm:SetAngles(p.ang)

	local nom
	if v > 200 then nom = "run_all_01"
	elseif v > 5 then nom = "walk_all"
	elseif p.reac and now - p.reac.t0 < 1.8 then nom = SEQ_REAC[p.reac.r] or "idle_all_01"
	else nom = "idle_all_01" end
	local s = seq(csm, nom, "idle_all_01")
	if s ~= p.seq then
		p.seq = s
		p.t0 = now
		if s >= 0 then csm:ResetSequence(s) end
	end
	if s >= 0 then
		local duree = max(0.1, csm:SequenceDuration(s) or 1)
		local vitesse = v > 5 and Clamp(v / (v > 200 and 260 or 95), 0.6, 1.8) or 1
		csm:SetCycle(((now - p.t0) * vitesse / duree) % 1)

		csm:SetPoseParameter("move_x", v > 5 and (p.s.recule and -1 or 1) or 0)
		csm:SetPoseParameter("move_y", 0)

		local hoche = (p.reac and (p.reac.r == R.COEUR or p.reac.r == R.MERCI) and now - p.reac.t0 < 1.2) and math.sin((now - p.reac.t0) * 14) * 12 or 0
		csm:SetPoseParameter("head_pitch", hoche)
		csm:InvalidateBoneCache()
	end



	if p.col then
		local a = 255
		if p.fondu then a = 255 * Clamp(1 - (now - p.fondu) / 0.6, 0, 1)
		elseif p.apparu then a = 255 * Clamp((now - p.apparu) / 0.4, 0, 1) end
		local eye = EyePos()
		local ex, ey = eye.x - p.s.pos.x, eye.y - p.s.pos.y
		if eye.z > p.s.pos.z - 10 and eye.z < p.s.pos.z + 80 then
			a = a * Clamp((math.sqrt(ex * ex + ey * ey) - 12) / 16, 0, 1)
		end
		if p.col.a ~= floor(a) then
			p.col.a = floor(a)
			csm:SetColor(p.col)
		end
	end
end



local LIRE = {}

LIRE[IM.OP.DEBUT] = function()
	local genre = net.ReadUInt(3)
	local m = { genre = genre, id = net.ReadUInt(16), t0 = RealTime() }
	local f = S.genres[genre]
	if f and f.debut then f.debut(m) end
	S.m = m
	S.dit = nil
	S.recap = nil
	S.Activer()
end

LIRE[IM.OP.PNJ] = function()
	local i = net.ReadUInt(2)
	local etat = net.ReadUInt(3)
	local pos = net.ReadVector()
	local lacet = net.ReadUInt(9)
	local p = S.pnj[i]
	if not p then return end
	if etat == IM.PNJ.PART then
		p.fondu = RealTime()
		p.apparu = nil
		return
	end
	p.etat = etat
	if etat == IM.PNJ.SUIT then
		if p.s.attend or p.s.pos:Distance(pos) > 90 then p.s.pos = Vector(pos.x, pos.y, pos.z) p.s.piste = {} end
		p.s.attend = false
		p.cible_pos = nil
	else
		p.cible_pos = Vector(pos.x, pos.y, pos.z)
		p.s.lacet = lacet
	end
end

LIRE[IM.OP.DIT] = function()
	local i = net.ReadUInt(2)
	local texte = net.ReadString()
	local reaction = net.ReadUInt(3)
	local duree = net.ReadUInt(8) / 10
	local p = S.pnj[i]
	local now = RealTime()
	S.dit = { qui = p and p.nom or nil, texte = texte, r = reaction, t0 = now, fin = now + duree }
	if p and reaction ~= R.RIEN then
		p.reac = { r = reaction, t0 = now }
		local son = IM.Modeles.sons[reaction == R.COEUR and "coeur" or ((reaction == R.MOUE or reaction == R.COLERE) and "moue" or "")]
		local moi = LocalPlayer()
		if son and IsValid(moi) then moi:EmitSound(son, 55, 100, 0.45, CHAN_STATIC) end
	end
end

LIRE[IM.OP.PHOTO] = function()
	local r = { t = net.ReadUInt(3), score = net.ReadUInt(7), mot = net.ReadUInt(4), cadre = net.ReadUInt(6), recul = net.ReadUInt(6),
		lum = net.ReadUInt(6) }
	local f = S.genres[IM.GENRE.PHOTO]
	if f and f.photo then f.photo(r) end
end

LIRE[IM.OP.ETAT] = function()
	local quoi = net.ReadUInt(4)
	local m = S.m
	if quoi == IM.ETAT.VENDU then
		local vendu = net.ReadBool()
		if m then m.vendu = vendu and RealTime() or nil end
	elseif quoi == IM.ETAT.REGARDE then
		local pos = net.ReadVector()
		for _, p in pairs(S.pnj) do p.regarde, p.regarde_fin = pos, RealTime() + 2.2 end
	elseif quoi == IM.ETAT.LOCATAIRE then
		local slot = net.ReadUInt(2)
		local nom = net.ReadString()
		local modele = net.ReadString()
		local pos = net.ReadVector()
		local lacet = net.ReadUInt(9)
		S.PoserPnj(slot, nom, modele, pos, lacet)
		local moi = LocalPlayer()
		if IsValid(moi) then moi:EmitSound(IM.Modeles.sons.porte, 55, 100, 0.5, CHAN_STATIC) end
	elseif quoi == IM.ETAT.PRIX then
		local prix = net.ReadUInt(32)
		local b = net.ReadUInt(7)
		if m then m.prix, m.prix_bonus, m.vendu = prix, b, RealTime() end
	elseif quoi == IM.ETAT.SAC then
		local n = net.ReadUInt(4)
		local bon = net.ReadBool()
		if m then m.sac, m.dernier_bon = n / 2, bon end
	else
		local f = m and S.genres[m.genre]
		if f and f.etat then f.etat(quoi, m) end
	end
end

LIRE[IM.OP.FIN] = function()
	local id = net.ReadUInt(16)
	local m = S.m
	if not m or m.id ~= id then return end
	local f = S.genres[m.genre]
	if f and f.fin then f.fin(m) end
	for i, p in pairs(S.pnj) do
		p.fondu = p.fondu or RealTime()
		S.sorties[#S.sorties + 1] = p
		S.pnj[i] = nil
	end
	S.m = nil
end


LIRE[IM.OP.ALERTE] = function()
	local genre = net.ReadUInt(2)
	local pos = net.ReadVector()
	local rayon = net.ReadUInt(16)
	local fin = net.ReadFloat()
	S.alerte = genre ~= 0 and { genre = genre, pos = pos, rayon = rayon, fin = fin } or nil
	S.Activer()
end
LIRE[IM.OP.BRAQUE] = function()
	local debut, fin = net.ReadFloat(), net.ReadFloat()
	S.braque = fin > 0 and { debut = debut, fin = fin } or nil
	S.Activer()
end

net.Receive(IM.NET, function()
	local op = net.ReadUInt(4)
	local f = LIRE[op]
	if f then f() end
end)



local function k() return S.k or 1 end


function S.PlaceCote(w)
	local kk = k()
	local L = CM.cl and CM.cl.L
	local x, y = floor(376 * kk), floor(172 * kk)
	if L and L.carte then x, y = floor(L.carte.x + L.carte.w + 12 * kk), floor(L.carte.y) end
	return x, y
end


S.boiteCote = { 0, 0, 0, 0 }
function S.Cote(x, y, w, h)
	local b = S.boiteCote
	b[1], b[2], b[3], b[4] = x, y, w, h
	S.coteVu = true
end


local function sousTitre(now)
	local d = S.dit
	if not d then return end
	if now > d.fin + 0.3 then S.dit = nil return end
	local kk = k()
	local W, Hh = ScrW(), ScrH()
	local a = Clamp(min((now - d.t0) / 0.15, (d.fin + 0.3 - now) / 0.3), 0, 1)
	if not d.lignes or d.k ~= kk then
		d.k = kk
		local qui = d.qui and (d.qui .. " ") or ""
		surface.SetFont(F.nom)
		d.wQui = qui ~= "" and surface.GetTextSize(qui) or 0
		d.qui2 = qui
		local wmax = floor(760 * kk) - d.wQui - 76 * kk
		d.lignes = H.Couper(d.qui and ("« " .. d.texte .. " »") or d.texte, F.texte, wmax, 2)
		local lw = 0
		surface.SetFont(F.texte)
		for _, l in ipairs(d.lignes) do lw = max(lw, (surface.GetTextSize(l))) end
		d.w = floor(d.wQui + lw + 76 * kk)
		d.h = floor((#d.lignes > 1 and 70 or 46) * kk)
	end
	local L = CM.cl and CM.cl.L
	local bas = Hh - 96 * kk - 40 * kk - 16 * kk
	if L and L.souris and L.souris[1] then bas = L.souris[1].y - 12 * kk end
	if S.rangeeY then bas = min(bas, S.rangeeY - 12 * kk) end
	local x, y = floor(W / 2 - d.w / 2), floor(bas - d.h)
	S.boiteDit = S.boiteDit or {}
	S.boiteDit[1], S.boiteDit[2], S.boiteDit[3], S.boiteDit[4] = x, y, d.w, d.h
	H.Panneau(x, y, d.w, d.h, a, true)
	local c = COUL_REAC[d.r] or C2.sarcelle
	local ic = ICONE_REAC[d.r]
	local s = 24 * kk
	if not (ic and S.Icone(ic, x + 14 * kk, y + d.h / 2 - s / 2, s, s, c, a)) then
		draw.RoundedBox(floor(5 * kk), x + 20 * kk, y + d.h / 2 - 5 * kk, 10 * kk, 10 * kk, c)
	end
	local tx = x + 48 * kk
	if d.qui then H.Texte(d.qui2, F.nom, tx, y + (#d.lignes > 1 and 22 * kk or d.h / 2), c, LEFT, CENTER, a) end
	for j, l in ipairs(d.lignes) do
		local ly = #d.lignes > 1 and (y + 22 * kk + (j - 1) * 25 * kk) or (y + d.h / 2)
		H.Texte(l, F.texte, tx + d.wQui, ly, C2.c100, LEFT, CENTER, a)
	end
end


function S.Prompt(pos, verbe, touche, force)
	local L = CM.cl and CM.cl.L
	if not L or (not force and CM.cl and CM.cl._boitePrompt) then return end
	local sc = pos:ToScreen()
	if not sc.visible then return end
	local kk = L.k
	surface.SetFont(H.Pol.prompt)
	local tw = surface.GetTextSize(verbe)
	local x, y, w, h = H.PlaquePrompt(L, sc.x, sc.y, tw)
	H.Panneau(x, y, w, h, 1, true)
	local ts = 26 * kk
	local tx, ty = x + 12 * kk, y + (h - ts) / 2
	draw.RoundedBox(floor(7 * kk), tx, ty, ts, ts, K.touche)
	if touche == "clic_g" or touche == "clic_d" then
		S.Icone(touche == "clic_g" and "souris_g" or "souris_d", tx + ts / 2 - 7 * kk, ty + ts / 2 - 9.5 * kk, 14 * kk, 19 * kk, K.encre)
	else
		H.Texte("E", H.Pol.touche, tx + ts / 2, ty + ts / 2, K.encre, CENTER, CENTER)
	end
	H.Texte(verbe, H.Pol.prompt, tx + ts + 10 * kk, y + h / 2, K.c100, LEFT, CENTER)
	S.boitePrompt = S.boitePrompt or {}
	S.boitePrompt[1], S.boitePrompt[2], S.boitePrompt[3], S.boitePrompt[4] = x, y, w, h
end


function S.Vise(liste, portee, rayon, haut)
	local moi = LocalPlayer()
	if not IsValid(moi) then return nil end
	local o, d = moi:EyePos(), moi:GetAimVector()
	local best, bt
	S._p = S._p or Vector()
	for i, x in ipairs(liste) do
		if x.pos and not x.cache then
			S._p:SetUnpacked(x.pos.x, x.pos.y, x.pos.z + (haut or x.haut or 0))
			local ok, t = CM.Viser(o, d, S._p, x.rayon or rayon or 20, portee or 110)
			if ok and (not bt or t < bt) then best, bt = i, t end
		end
	end
	return best
end

local CONQUIS = E.Config.Immo and E.Config.Immo.visite and E.Config.Immo.visite.conquis or 80


local REGLE_VISITE = "Un argument par pièce · signe à " .. CONQUIS .. " %"
local REGLE_RDV = "Un argument par bien · signe à " .. CONQUIS .. " %"

local function fiche(m, now)
	local kk = k()
	local w = floor(300 * kk)
	local x, y = S.PlaceCote(w)
	local pad = 14 * kk
	if not m.ficheH or m.ficheK ~= kk then
		m.ficheK = kk
		local h = pad + 24 * kk + 4 * kk
		for _, l in ipairs(m.fiche) do
			if l.nom ~= "" then h = h + 22 * kk end
			for _, e in ipairs(l.envies) do
				e.lignes = H.Couper(e.texte, F.texte2, w - 2 * pad - 30 * kk, 2)
				h = h + #e.lignes * 21 * kk + 6 * kk
			end
		end

		h = h + 4 * kk + 20 * kk
		m.ficheH = floor(h + pad - 6 * kk)
	end
	local a = Clamp((now - m.t0) / 0.25, 0, 1)
	H.Panneau(x, y + (1 - a) * 8 * kk, w, m.ficheH, a)
	local yy = y + pad + (1 - a) * 8 * kk
	H.Texte(m.titre, F.nom, x + pad, yy, C2.c100, LEFT, TOP, a)
	surface.SetFont(F.nom)
	local tw = surface.GetTextSize(m.titre)
	H.Texte(m.profil, F.petit, x + pad + tw + 8 * kk, yy + 3 * kk, C2.c46, LEFT, TOP, a)
	yy = yy + 28 * kk
	for _, l in ipairs(m.fiche) do
		if l.nom ~= "" then
			H.Texte(l.nom, F.petit, x + pad, yy, C2.c66, LEFT, TOP, a)
			yy = yy + 22 * kk
		end
		for _, e in ipairs(l.envies) do
			local c = e.forte and C2.corail or C2.sarcelle
			S.Icone(e.icone, x + pad, yy + 1 * kk, 20 * kk, 20 * kk, c, a)
			for j, t in ipairs(e.lignes) do
				H.Texte(t, F.texte2, x + pad + 30 * kk, yy + (j - 1) * 21 * kk, e.forte and C2.corail or C2.c100, LEFT, TOP, a)
			end
			yy = yy + #e.lignes * 21 * kk + 6 * kk
		end
	end

	H.Texte(m.bien and REGLE_VISITE or REGLE_RDV, F.petit, x + pad, yy + 2 * kk, C2.c46, LEFT, TOP, a)
	S.Cote(x, y, w, m.ficheH)
end


local function sacoche(m, now)
	if not m.sac then return end
	local kk = k()
	local w, h = floor(260 * kk), floor(64 * kk)
	local x, y = S.PlaceCote(w)
	H.Panneau(x, y, w, h, 1)
	S.Icone("sacoche", x + 14 * kk, y + h / 2 - 14 * kk, 28 * kk, 28 * kk, C2["or"])
	H.Texte("Sacoche des loyers", F.nom, x + 52 * kk, y + 14 * kk, C2.c100, LEFT, TOP)
	local n = m.sac
	if m.sacN ~= n then
		m.sacN = n
		local entier = n == floor(n)
		m.sacTexte = n >= 1 and ((entier and tostring(n) or (string.gsub(string.format("%.1f", n), "%.", ","))) .. " loyer" .. (n >= 2 and "s" or "")
			.. " encaissé" .. (n >= 2 and "s" or "")) or "La moitié d'un loyer"
	end
	H.Texte(m.sacTexte, F.petit, x + 52 * kk, y + 36 * kk, C2.c66, LEFT, TOP)
	S.Cote(x, y, w, h)
end


local function alertes(now)
	local a = S.alerte
	if a and CurTime() > a.fin then S.alerte = nil a = nil end
	local kk = k()
	local W = ScrW()
	if a then
		local moi = LocalPlayer()
		local d = IsValid(moi) and floor(moi:GetPos():Distance(a.pos) / 39.37) or 0
		if S.alerteD ~= d or S.alerteG ~= a.genre or S.alerteK ~= kk then
			S.alerteD, S.alerteG, S.alerteK = d, a.genre, kk
			S.alerteTexte = (a.genre == 1 and "Sacoche des loyers repérée · " or "Agent immobilier à protéger · ") .. CM.Distance(d * 39.37)
			surface.SetFont(F.nom)
			S.alerteW = surface.GetTextSize(S.alerteTexte) + 60 * kk
		end
		local texte = S.alerteTexte
		local w, h = floor(S.alerteW), floor(40 * kk)
		local x, y = floor(W / 2 - w / 2), floor(104 * kk)
		H.Panneau(x, y, w, h, 1, true)
		S.boiteAlerte = S.boiteAlerte or {}
		S.boiteAlerte[1], S.boiteAlerte[2], S.boiteAlerte[3], S.boiteAlerte[4] = x, y, w, h
		local c = a.genre == 1 and C2.corail or C2.bleu
		S.Icone("sacoche", x + 14 * kk, y + h / 2 - 11 * kk, 22 * kk, 22 * kk, c)
		H.Texte(texte, F.nom, x + 44 * kk, y + h / 2, C2.c100, LEFT, CENTER)
		local sc = a.pos:ToScreen()
		if sc.visible and sc.x > 40 * kk and sc.x < W - 40 * kk and sc.y > 160 * kk and sc.y < ScrH() - 220 * kk then
			local r = 18 * kk
			H.Arc(sc.x, sc.y, r, 1, c, 0.8)
		end
	end
	local b = S.braque
	if b then
		local p = Clamp((CurTime() - b.debut) / max(0.1, b.fin - b.debut), 0, 1)
		H.Arc(ScrW() / 2, ScrH() / 2, 30 * kk, p, C2.corail, 1)
		local t = "Garde E : tu arraches la sacoche"
		surface.SetFont(F.nom)
		local tw = surface.GetTextSize(t)
		H.TexteMonde(t, F.nom, F.nomO, ScrW() / 2, ScrH() / 2 + 44 * kk, C2.mondeC, CENTER, TOP)
		S.boiteBraque = S.boiteBraque or {}
		S.boiteBraque[1], S.boiteBraque[2], S.boiteBraque[3], S.boiteBraque[4] = ScrW() / 2 - tw / 2 - 2, ScrH() / 2 - 34 * kk, tw + 4, 34 * kk + 44 * kk + 26 * kk
		if CurTime() > b.fin + 1 then S.braque = nil end
	end
end

local function dessiner()
	local moi = LocalPlayer()
	if not IsValid(moi) or S.Cache() then return end
	local now = RealTime()
	S.coteVu = false


	if not moi:Alive() then
		if S.dit and now > S.dit.fin + 0.3 then S.dit = nil end
		if S.recap and now - (S.recap.t0 or 0) > 6 then S.recap = nil end
		if not S.Actif() then timer.Simple(0, S.Rafraichir) end
		return
	end
	if not S.k then S.Polices() end
	local m = S.m
	local f = m and S.genres[m.genre]
	if f and f.hud then f.hud(m, now) end
	if m and not S.visee then
		if m.genre == IM.GENRE.VISITE and m.fiche then fiche(m, now) end
		if m.genre == IM.GENRE.LOYERS then sacoche(m, now) end
	end
	if S.recap then
		local fr = S.genres[S.recap.genre]
		if fr and fr.recap and not fr.recap(S.recap, now) then S.recap = nil end
	end
	if not S.visee then sousTitre(now) end
	if S.alerte or S.braque then alertes(now) end
	if not S.Actif() then timer.Simple(0, S.Rafraichir) end
end


local ANG = Angle()
local function monde(profondeur, ciel)
	if ciel then return end
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local now = RealTime()
	local eye = EyePos()
	for _, p in pairs(S.pnj) do
		if IsValid(p.csm) and not p.fondu then
			local pos = p.s.pos
			local dx, dy = eye.x - pos.x, eye.y - pos.y
			local d2 = dx * dx + dy * dy
			if d2 < 900 * 900 then
				ANG:SetUnpacked(0, math.deg(math.atan2(dy, dx)) + 90, 90)
				S._t = S._t or Vector()
				S._t:SetUnpacked(pos.x, pos.y, pos.z + 80)
				cam.Start3D2D(S._t, ANG, 0.05)
					surface.SetFont(F.nom3d)
					local tw = surface.GetTextSize(p.nom or "")
					local w, h = tw + 56, 62

					local alpha = Clamp(1.3 - math.sqrt(d2) / 700, 0.35, 1) * Clamp((math.sqrt(d2) - 40) / 50, 0, 1)
					if not H.Neuf("verre_pastille", -w / 2, -h / 2, w, h, alpha, 2) then draw.RoundedBox(16, -w / 2, -h / 2, w, h, C2.verre) end
					surface.SetAlphaMultiplier(alpha)
					draw.SimpleText(p.nom or "", F.nom3d, 0, 0, C2.c100, CENTER, CENTER)
					surface.SetAlphaMultiplier(1)

					if p.reac and p.reac.r ~= R.RIEN and now - p.reac.t0 < 1.8 then
						local age = now - p.reac.t0
						local s = (age < 0.15 and (age / 0.15) * 1.15 or (age < 0.3 and 1.15 - (age - 0.15) or 1)) * 120
						local a = age > 1.4 and (1.8 - age) / 0.4 or 1
						local c = COUL_REAC[p.reac.r] or C2.c100
						local yy = -h / 2 - 20 - s / 2 - age * 30
						if not S.Icone(ICONE_REAC[p.reac.r] or "coeur", -s / 2, yy - s / 2, s, s, c, a) then
							draw.RoundedBox(s / 2, -s / 4, yy - s / 4, s / 2, s / 2, c)
						end
					end
				cam.End3D2D()
			end
		end
	end
	local m = S.m
	if not m then return end

	if m.panneau and m.vendu then
		local age = now - m.vendu
		local dx, dy = eye.x - m.panneau.x, eye.y - m.panneau.y
		ANG:SetUnpacked(0, math.deg(math.atan2(dy, dx)) + 90, 90)
		S._t = S._t or Vector()
		S._t:SetUnpacked(m.panneau.x, m.panneau.y, m.panneau.z + 92)
		local sc = age < 0.2 and (1.4 - age * 2) or 1
		if m.prix and not m.prixTexte then m.prixTexte = "EN LIGNE · " .. E.Somme(m.prix) end
		cam.Start3D2D(S._t, ANG, 0.06 * sc)
			local texte = m.prixTexte or "VENDU"
			surface.SetFont(m.prix and F.nom3d or F.titre3d)
			local tw, th = surface.GetTextSize(texte)
			local w, h = tw + 60, th + 24
			if not H.Neuf("verre_pastille", -w / 2, -h / 2, w, h, 1, 2) then draw.RoundedBox(16, -w / 2, -h / 2, w, h, C2.verre) end
			draw.SimpleText(texte, m.prix and F.nom3d or F.titre3d, 0, 0, m.prix and C2.sarcelle or C2.corail, CENTER, CENTER)
		cam.End3D2D()
	end
	local f = S.genres[m.genre]
	if f and f.monde then f.monde(m, now, eye) end
end

local function think()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local now = RealTime()
	local dt = min(0.1, FrameTime())
	for _, p in pairs(S.pnj) do animerPnj(p, dt, now, moi) end
	for i = #S.sorties, 1, -1 do
		local p = S.sorties[i]
		animerPnj(p, dt, now, moi)
		if not p.fondu or now - p.fondu > 0.7 then
			if IsValid(p.csm) then p.csm:Remove() end
			table.remove(S.sorties, i)
		end
	end
	local m = S.m
	local f = m and S.genres[m.genre]
	if f and f.think then f.think(m, now, dt, moi) end
	if not S.Actif() then timer.Simple(0, S.Rafraichir) end
end



function S.Actif()
	return S.m ~= nil or #S.sorties > 0 or S.recap ~= nil or S.dit ~= nil or S.alerte ~= nil or S.braque ~= nil
end

function S.Rafraichir()
	if S.Actif() then
		if not S.k then S.Polices() end
		S.Images()
		if H and not H.polices then H.Polices() H.polices = true end
		if H then H.Images() end
		hook.Add("HUDPaint", "KvnEnt_Immo", dessiner)
		hook.Add("Think", "KvnEnt_Immo", think)
		hook.Add("PostDrawTranslucentRenderables", "KvnEnt_Immo", monde)
		hook.Add("OnScreenSizeChanged", "KvnEnt_Immo", function() S.Polices() end)



		hook.Add("KavenCacherPorte", "KvnEnt_Immo", function(e) if S.CacherPorte(e) then return true end end)
		for _, f in pairs(S.genres) do if f.crochets then f.crochets(true) end end
	else
		for _, c in ipairs(CROCHETS) do hook.Remove(c, "KvnEnt_Immo") end
		for _, f in pairs(S.genres) do if f.crochets then f.crochets(false) end end
		S.visee = false
	end
end
S.Activer = S.Rafraichir

function S.CacherPorte(e)
	local m = S.m
	if not (m and IsValid(e) and e.WorldSpaceCenter) then return false end
	if e.GetNW2String and e:GetNW2String("kvn_ent_inst", "") ~= "" then return false end
	local moi = LocalPlayer()
	if IsValid(moi) and not moi:Alive() then return true end
	local c = e:WorldSpaceCenter()
	if m.bien and (IM.DansBien(m.bien, c) or c:DistToSqr(m.bien.entree) < 200 * 200) then return true end
	for _, x in ipairs(m.indices or {}) do
		if x.seuil and c:DistToSqr(x.seuil) < 150 * 150 then return true end
	end
	return false
end

function S.nettoyer()
	for _, f in pairs(S.genres) do if f.nettoyer then pcall(f.nettoyer) end end
end



S.genres[IM.GENRE.VISITE] = {
	debut = function(m)
		m.bien = IM.Bien(net.ReadUInt(8))
		local n = net.ReadUInt(2)
		for i = 1, n do
			local nom, modele, pos, lacet = net.ReadString(), net.ReadString(), net.ReadVector(), net.ReadUInt(9)
			S.PoserPnj(i, nom, modele, pos, lacet)
		end
		m.titre = net.ReadString()
		m.profil = net.ReadString()
		m.fiche = {}
		for j = 1, net.ReadUInt(2) do
			local l = { nom = net.ReadString(), envies = {} }
			for e = 1, net.ReadUInt(2) do l.envies[e] = { icone = net.ReadString(), texte = net.ReadString(), forte = net.ReadBool() } end
			m.fiche[j] = l
		end
		m.panneau = net.ReadVector()
		m.lacet_panneau = net.ReadUInt(9)
	end,
}




local function indices(m, now, eye)
	local vise = S.Vise(m.indices, 170, 26, 10)
	for i, x in ipairs(m.indices) do
		local dx, dy, dz = eye.x - x.pos.x, eye.y - x.pos.y, eye.z - x.pos.z
		local d2 = dx * dx + dy * dy + dz * dz
		local montre = x.discret and (vise == i) or (d2 < 450 * 450)
		if montre then
			x.vu = x.vu or now
			local a = Clamp((now - x.vu) / 0.25, 0, 1) * (x.discret and 1 or Clamp(1.4 - math.sqrt(d2) / 450, 0.4, 1))
			ANG:SetUnpacked(0, math.deg(math.atan2(dy, dx)) + 90, 90)
			S._t = S._t or Vector()
			S._t:SetUnpacked(x.pos.x, x.pos.y, x.pos.z + 34)
			cam.Start3D2D(S._t, ANG, 0.045)
				surface.SetFont(F.texte3d)
				local tw = surface.GetTextSize(x.texte)
				local w, h = tw + 96, 64
				if not H.Neuf("verre_pastille", -w / 2, -h / 2, w, h, a, 2) then draw.RoundedBox(16, -w / 2, -h / 2, w, h, C2.verre) end
				S.Icone("loupe", -w / 2 + 18, -18, 36, 36, C2.jaune, a)
				surface.SetAlphaMultiplier(a)
				draw.SimpleText(x.texte, F.texte3d, -w / 2 + 66, 0, C2.c100, LEFT, CENTER)
				surface.SetAlphaMultiplier(1)
			cam.End3D2D()
		else
			x.vu = nil
		end
	end
end

S.genres[IM.GENRE.LOYERS] = {
	debut = function(m)
		m.indices = {}
		for i = 1, net.ReadUInt(3) do m.indices[i] = { pos = net.ReadVector(), texte = net.ReadString(), discret = net.ReadBool(), seuil = net.ReadVector() } end
	end,
	monde = indices,
}

