-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_instances.lua












KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
local I = E.Instances
local OP = I.OP


hook.Remove("HUDPaint", "KvnEnt_InstFondu")
hook.Remove("HUDPaint", "KvnEnt_InstInvite")
hook.Remove("PostDrawTranslucentRenderables", "KvnEnt_InstBornes")
hook.Remove("OnScreenSizeChanged", "KvnEnt_Inst")
hook.Remove("PlayerBindPress", "KvnEnt_InstChoix")
hook.Remove("KavenCacherPorte", "KvnEnt_Inst")
timer.Remove("KvnEnt_InstVue")

E.InstanceClient = E.InstanceClient or { dans = false, acces = {} }
local IC = E.InstanceClient
IC.acces = IC.acces or {}
local function R() return (E.Config or {}).InstancesReglages or {} end



local NOIR = Color(0, 0, 0, 255)
local ENCRE = Color(14, 18, 22, 232)
local TURQUOISE = Color(34, 201, 190, 255)
local OR_ = Color(245, 195, 74, 255)
local ROUGE = Color(240, 106, 90, 255)
local GRIS = Color(150, 160, 165, 255)
local CREME = Color(240, 236, 226, 255)
local CREME_F = Color(240, 236, 226, 170)
local CADRE = Color(127, 232, 220, 40)
local OMBRE = Color(0, 0, 0, 200)
local JAUNE = Color(242, 196, 48, 235)
local SOMBRE = Color(28, 28, 30, 235)
local FOND_SOL = Color(16, 20, 24, 225)
local polices = false
local K = 1
local function creerPolices()
	K = math.min(ScrW() / 1920, ScrH() / 1080)
	local function f(n, police, taille, poids)
		surface.CreateFont(n, { font = police, size = math.max(11, math.floor(taille * K)), weight = poids, antialias = true, extended = true })
	end
	f("KvnEnt.InstEt", "Kaven Texte Fort", 15, 700)
	f("KvnEnt.Inst", "Kaven Texte Fort", 26, 600)
	f("KvnEnt.InstP", "Kaven Texte Moyen", 18, 500)
	f("KvnEnt.InstT", "Kaven Texte Fort", 15, 700)
	f("KvnEnt.InstA", "Kaven Texte Fort", 19, 600)
	surface.CreateFont("KvnEnt.InstSol", { font = "Kaven Texte Fort", size = 64, weight = 700, antialias = true, extended = true })
	polices = true
end
hook.Add("OnScreenSizeChanged", "KvnEnt_Inst", function() if polices then creerPolices() end end)




function E.DecorHorsInstance(t)
	local a = IC.acces[t]
	if not (a and a.soi) then return false end
	return not (IC.dans and IC.type == t and IC.patron)
end

local function nomType(t)
	local d = I.Type(t)
	return d and d.nom or "ton lieu"
end



local F = { phase = 0, t0 = 0, duree = 0.3 }
local function dessinerFondu()
	local now = RealTime()
	local a
	if F.phase == 1 then
		a = math.min(1, (now - F.t0) / math.max(F.duree, 0.01))

		if now - F.t0 > 2 then F.phase, F.t0, F.duree = 2, now, 0.3 end
	else
		a = 1 - (now - F.t0) / math.max(F.duree, 0.01)
		if a <= 0 then
			F.phase = 0
			hook.Remove("HUDPaint", "KvnEnt_InstFondu")
			return
		end
	end
	NOIR.a = math.floor(255 * math.Clamp(a, 0, 1))
	surface.SetDrawColor(NOIR)
	surface.DrawRect(-2, -2, ScrW() + 4, ScrH() + 4)
end
local function fondu(phase, duree)
	F.phase, F.t0, F.duree = phase, RealTime(), duree
	hook.Add("HUDPaint", "KvnEnt_InstFondu", dessinerFondu)
end



local BORNES = {}
local SEGMENTS = {}
local CONE = "models/props_junk/TrafficCone001a.mdl"
local TEXTE_LIMITE = "LIMITE DE TON QUAI"

local function retirerBornes()
	for _, m in ipairs(BORNES) do if IsValid(m) then m:Remove() end end
	BORNES, SEGMENTS = {}, {}
	hook.Remove("PostDrawTranslucentRenderables", "KvnEnt_InstBornes")
end

local function dessinerBornes(_, ciel)
	if ciel then return end
	for _, s in ipairs(SEGMENTS) do
		cam.Start3D2D(s.centre, s.ang, 0.5)
			surface.SetDrawColor(SOMBRE)
			surface.DrawRect(-s.long, -14, s.long * 2, 28)
			surface.SetDrawColor(JAUNE)
			for x = -s.long, s.long - 40, 80 do surface.DrawRect(x, -14, 40, 28) end
		cam.End3D2D()

		cam.Start3D2D(s.texte, s.ang_texte, 0.25)
			draw.RoundedBox(12, -s.tw / 2 - 24, -44, s.tw + 48, 88, FOND_SOL)
			draw.SimpleText(TEXTE_LIMITE, "KvnEnt.InstSol", 0, 0, JAUNE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end



function I.LacetLisible(fx, fy)
	return math.deg(math.atan2(-fx, fy))
end

local function poserBornes(t)
	retirerBornes()
	local d = I.Type(t)
	if not (d and d.limites) then return end
	if not polices then creerPolices() end
	surface.SetFont("KvnEnt.InstSol")
	local tw = surface.GetTextSize(TEXTE_LIMITE)
	local b = d.boite
	local cx, cy = (b[1].x + b[2].x) / 2, (b[1].y + b[2].y) / 2
	for _, seg in ipairs(d.limites) do
		local a, b2 = seg[1], seg[2]
		local dx, dy = b2.x - a.x, b2.y - a.y
		local long = math.sqrt(dx * dx + dy * dy)
		if long > 1 then
			local ux, uy = dx / long, dy / long
			local lacet = math.deg(math.atan2(uy, ux))
			local n = math.max(1, math.floor(long / 72))
			for k = 0, n do
				local p = Vector(a.x + ux * long * k / n, a.y + uy * long * k / n, a.z)
				local m = ClientsideModel(CONE, RENDERGROUP_OPAQUE)
				if IsValid(m) then
					local mn = m:GetModelBounds()
					m:SetPos(Vector(p.x, p.y, p.z - (mn and mn.z or 0)))
					BORNES[#BORNES + 1] = m
				end
			end
			local c = Vector(a.x + dx / 2, a.y + dy / 2, a.z + 0.6)

			local fx, fy = -uy, ux
			if (c.x - cx) * fx + (c.y - cy) * fy < 0 then fx, fy = -fx, -fy end
			SEGMENTS[#SEGMENTS + 1] = { centre = c, ang = Angle(0, lacet, 0), long = long, tw = tw,
				texte = Vector(c.x - fx * 56, c.y - fy * 56, c.z + 0.4), ang_texte = Angle(0, I.LacetLisible(fx, fy), 0) }
		end
	end
	if #SEGMENTS > 0 then hook.Add("PostDrawTranslucentRenderables", "KvnEnt_InstBornes", dessinerBornes) end
end





local INV = { d = nil, jusqua = 0 }
local CHX = { ouvert = false, t = nil, noms = {}, sel = 1, t0 = 0, pos = nil, envoye = 0 }

local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["ô"] = "Ô", ["î"] = "Î", ["ç"] = "Ç" }
local maj = {}
local function majuscules(s)
	local m = maj[s]
	if m then return m end
	m = string.upper(s)
	for a, b in pairs(ACCENTS) do m = string.gsub(m, a, b) end
	maj[s] = m
	return m
end

local function carte(d, surligne)
	local W, H = ScrW(), ScrH()
	local pad = math.floor(16 * K)
	local lignes = d.lignes or {}
	surface.SetFont("KvnEnt.Inst")
	local lt, ht = surface.GetTextSize(d.titre)
	local l = lt
	surface.SetFont("KvnEnt.InstP")
	local _, hl = surface.GetTextSize("Ag")
	for _, t in ipairs(lignes) do l = math.max(l, (surface.GetTextSize(t))) end
	local kw, la = math.floor(30 * K), 0
	if d.action then
		surface.SetFont("KvnEnt.InstT")
		kw = math.max(kw, surface.GetTextSize(d.touche or "E") + math.floor(12 * K))
		surface.SetFont("KvnEnt.InstA")
		la = surface.GetTextSize(d.action) + kw + math.floor(10 * K)
	end
	l = math.max(l, la + math.floor(24 * K), math.floor(260 * K))
	local he = math.floor(16 * K)
	local h = pad + he + math.floor(2 * K) + ht + #lignes * (hl + math.floor(2 * K)) + (d.action and math.floor(40 * K) or 0) + pad
	local w = l + pad * 2 + math.floor(6 * K)
	local x = math.floor((W - w) / 2)
	local y = math.floor(H / 2 + 34 * K)
	draw.RoundedBox(math.floor(14 * K), x, y, w, h, ENCRE)
	draw.RoundedBoxEx(math.floor(14 * K), x, y, math.floor(6 * K), h, d.accent, true, false, true, false)
	surface.SetDrawColor(CADRE)
	surface.DrawOutlinedRect(x, y, w, h, 1)
	local cx, cy = x + math.floor(6 * K) + pad, y + pad
	draw.SimpleText(majuscules(d.etiquette), "KvnEnt.InstEt", cx, cy, d.accent)
	cy = cy + he + math.floor(2 * K)
	draw.SimpleText(d.titre, "KvnEnt.Inst", cx + 1, cy + 1, OMBRE)
	draw.SimpleText(d.titre, "KvnEnt.Inst", cx, cy, CREME)
	cy = cy + ht
	for i, t in ipairs(lignes) do
		draw.SimpleText(t, "KvnEnt.InstP", cx, cy + math.floor(2 * K), (surligne == i) and d.accent or CREME_F)
		cy = cy + hl + math.floor(2 * K)
	end
	if d.action then
		local by = y + h - pad - math.floor(32 * K)
		local ax = x + w - pad
		draw.SimpleText(d.action, "KvnEnt.InstA", ax, by + math.floor(16 * K), CREME, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		surface.SetFont("KvnEnt.InstA")
		local lw = surface.GetTextSize(d.action)
		local k = math.floor(30 * K)
		local kx = ax - lw - math.floor(8 * K) - kw
		draw.RoundedBox(math.floor(8 * K), kx, by + 1, kw, k, CREME)
		draw.SimpleText(d.touche or "E", "KvnEnt.InstT", kx + kw / 2, by + 1 + k / 2, ENCRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function dessiner()
	if CHX.ouvert and CHX.d then
		carte(CHX.d, CHX.sel)
		return
	end
	if not INV.d then return end

	if not timer.Exists("KvnEnt_InstVue") and RealTime() > INV.jusqua then
		INV.d = nil
		hook.Remove("HUDPaint", "KvnEnt_InstInvite")
		return
	end
	carte(INV.d)
end

local function poserCarte(d, vue)
	if not vue then INV.jusqua = RealTime() + 0.4 end
	if INV.d == d then return end
	INV.d = d
	if d or CHX.ouvert then
		if not polices then creerPolices() end
		hook.Add("HUDPaint", "KvnEnt_InstInvite", dessiner)
	else
		hook.Remove("HUDPaint", "KvnEnt_InstInvite")
	end
end



local function nomPorte(e, t)
	local n = e:GetNW2String("kvn_ent_inst_nom", "")
	if n ~= "" then return n end
	local tt = isfunction(e.getKeysTitle) and e:getKeysTitle() or nil
	if isstring(tt) and tt ~= "" then
		tt = string.gsub(tt, " · E pour entrer$", "")
		if tt ~= "" then return tt end
	end
	local d = I.Type(t)
	return d and d.titre or "Lieu privé"
end


local CARTES = setmetatable({}, { __mode = "k" })
local GEN = 0


local function carteDe(e, t)
	local c = CARTES[e]
	if c and c.gen == GEN then return c.d end
	local d
	local nom = nomPorte(e, t)
	if IC.dans then
		if e:GetNW2Bool("kvn_ent_inst_sortie", false) and t == IC.type then

			d = { accent = TURQUOISE, etiquette = IC.patron and nomType(t) or ("Chez " .. (IC.nom ~= "" and IC.nom or "ton hôte")), titre = "Sortir",
				lignes = IC.patron and { "Tu ressors par la porte d'où tu es entré", "Inviter un ami : écris !inviter et son nom" }
					or { "Tu ressors par la porte d'où tu es entré" }, action = "Sortir" }
		end
	else
		local a = IC.acces[t]
		local n = a and #a.noms or 0
		if IC.casse and IC.casse.t == t then

			local chez = IC.casse.nom ~= "" and IC.casse.nom or "le patron visé"
			d = { accent = ROUGE, etiquette = "Casse", titre = nom,
				lignes = { "Le casse se joue ici, chez " .. chez, "La marchandise est dedans : entre par cette porte" }, action = "Entrer" }
		elseif a and a.soi and n == 0 then
			d = { accent = TURQUOISE, etiquette = "Chez toi", titre = nom,
				lignes = { "Ton lieu privé : toi et tes invités", "Un ami avec toi ? Regarde-le et appuie sur E" }, action = "Entrer" }
		elseif a and not a.soi and n == 1 then
			d = { accent = OR_, etiquette = "Invitation", titre = nom, lignes = { "Chez " .. a.noms[1] .. " : il t'a invité" }, action = "Entrer" }
		elseif a and (a.soi and 1 or 0) + n >= 2 then
			local l = a.soi and { "Chez toi" } or {}
			for _, x in ipairs(a.noms) do l[#l + 1] = "Chez " .. x end
			d = { accent = TURQUOISE, etiquette = "Plusieurs lieux", titre = nom, lignes = { table.concat(l, " · ") }, action = "Choisir" }
		else
			local p = LocalPlayer()
			local police = IsValid(p) and isfunction(p.isCP) and p:isCP()

			d = { accent = GRIS, etiquette = "Privé", titre = nom,
				lignes = { police and "Gendarmerie : mandat, avis de recherche ou casse en cours" or "Réservé à son patron et à ses invités" },
				action = police and "Perquisitionner" or nil }
		end
	end
	CARTES[e] = { gen = GEN, d = d }
	return d
end
I.CarteDe = carteDe





I.CartesPortes = I.CartesPortes or {}
local function carteDomaine(e)
	for _, f in pairs(I.CartesPortes) do
		local ok, d = pcall(f, e)
		if ok and d ~= nil then return d end
	end
	return nil
end
I.CarteDomaine = carteDomaine




hook.Add("KavenCacherPorte", "KvnEnt_Inst", function(e)
	if not (IsValid(e) and e.GetNW2String) then return end
	local t = e:GetNW2String("kvn_ent_inst", "")
	local d
	if t == "" then
		d = carteDomaine(e)
		if d == nil then return end
	else
		d = carteDe(e, t)
	end

	if not timer.Exists("KvnEnt_InstVue") then poserCarte(d or nil, false) end
	return true
end)



local function fermerChoix()
	CHX.ouvert, CHX.d = false, nil
	hook.Remove("PlayerBindPress", "KvnEnt_InstChoix")
	if not INV.d then hook.Remove("HUDPaint", "KvnEnt_InstInvite") end
end

local function choisir(i)
	if not (CHX.ouvert and CHX.noms[i]) then return end
	net.Start(I.NET)
	net.WriteUInt(OP.ENTRER, 4)
	net.WriteUInt(i, 4)
	net.SendToServer()
	CHX.envoye = RealTime()
	fermerChoix()
end
I.Choisir = choisir

local function majCarteChoix()
	local l = {}
	for i, x in ipairs(CHX.noms) do l[i] = i .. " · " .. (x == "" and "Chez toi" or ("Chez " .. x)) end
	local d = I.Type(CHX.t)
	CHX.d = { accent = TURQUOISE, etiquette = d and d.titre or "Lieu privé", titre = "Où veux-tu entrer ?", lignes = l,
		action = "Entrer", touche = "E" }
end



local function touches(_, bind, presse)
	if not (presse and CHX.ouvert and isstring(bind)) then return end
	local n = tonumber(string.match(bind, "^slot(%d)$"))
	if n then
		if CHX.noms[n] then choisir(n) end
		return true
	end
	if bind == "invprev" or bind == "invnext" then
		CHX.sel = (CHX.sel - 1 + (bind == "invnext" and 1 or -1)) % #CHX.noms + 1
		return true
	end
	if bind == "+use" then choisir(CHX.sel) return true end
end

local function ouvrirChoix(t, noms)
	if IC.dans or RealTime() - CHX.envoye < 1 then return end
	local p = LocalPlayer()
	CHX.ouvert, CHX.t, CHX.noms, CHX.sel, CHX.t0 = true, t, noms, 1, RealTime()
	CHX.pos = IsValid(p) and p:GetPos() or nil
	majCarteChoix()
	if not polices then creerPolices() end
	hook.Add("HUDPaint", "KvnEnt_InstInvite", dessiner)
	hook.Add("PlayerBindPress", "KvnEnt_InstChoix", touches)
end



local trC = { mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6) }




local function porteDe(e)
	if not (IsValid(e) and e.GetNW2String) then return nil end
	if e:GetNW2String("kvn_ent_inst", "") ~= "" then return e end
	local d = carteDomaine(e)
	if d ~= nil then return e, d end
	return nil
end
local function porteVisee(ply)
	local tr = ply:GetEyeTrace()
	local e = tr and tr.Entity
	local o = ply:EyePos()
	if IsValid(e) and tr.HitPos:DistToSqr(o) < 110 * 110 then
		local p, d = porteDe(e)
		if p then return p, d end
	end
	if not util.TraceHull then return nil end
	trC.start, trC.endpos, trC.filter = o, o + ply:GetAimVector() * 110, ply
	local h = util.TraceHull(trC)
	return porteDe(h and h.Entity)
end

local ALERTE = { accent = JAUNE, etiquette = "Limite", titre = "", lignes = { "Tu ressortiras par ta porte d'entrée" } }





local VOISIN = { pos = nil, t = 0, type = nil, ok = false }
local function entreeAPortee(ply, t)
	local p = ply:GetPos()
	local now = RealTime()
	if VOISIN.pos and VOISIN.type == t and now - VOISIN.t < 1 and p:DistToSqr(VOISIN.pos) < 64 * 64 then return VOISIN.ok end
	local r = R().porte_invite or 400
	local ok = false
	for _, e in ipairs(ents.FindInSphere(p, r + 200)) do
		if IsValid(e) and e.GetNW2String and e:GetNW2String("kvn_ent_inst", "") == t then
			local c = e.WorldSpaceCenter and e:WorldSpaceCenter() or e:GetPos()
			if c:DistToSqr(p) <= r * r then ok = true break end
		end
	end
	VOISIN.pos, VOISIN.type, VOISIN.t, VOISIN.ok = p, t, now, ok
	return ok
end

local INVITES_C = setmetatable({}, { __mode = "k" })
local function carteInviter(ply)
	if IC.dans then return nil end
	local t
	for ty, a in pairs(IC.acces) do if a.soi then t = ty break end end
	if not t then return nil end
	local tr = ply:GetEyeTrace()
	local q = tr and tr.Entity
	if not (IsValid(q) and q:IsPlayer() and q ~= ply) then return nil end
	local pi = R().portee_invite or 250
	if q:GetPos():DistToSqr(ply:GetPos()) > pi * pi or not entreeAPortee(ply, t) then return nil end
	local nom = q:Nick()

	local deja = string.find("," .. ply:GetNW2String("kvn_ent_invites", "") .. ",", "," .. (q:SteamID64() or "?") .. ",", 1, true) ~= nil
	local c = INVITES_C[q]
	if not (c and c.nom == nom and c.deja == deja) then
		c = { nom = nom, deja = deja, d = deja
			and { accent = TURQUOISE, etiquette = "Invité", titre = nom, lignes = { "Il entre chez toi par E sur la porte" } }
			or { accent = OR_, etiquette = "Inviter", titre = nom, lignes = { "Il entrera chez toi par cette porte" }, action = "Inviter" } }
		INVITES_C[q] = c
	end
	return c.d
end


local function regarder()
	local ply = LocalPlayer()
	if CHX.ouvert then
		local loin = CHX.pos and IsValid(ply) and ply:GetPos():DistToSqr(CHX.pos) > 160 * 160
		if not (IsValid(ply) and ply:Alive()) or IC.dans or loin or RealTime() - CHX.t0 > (R().choix_s or 20) - 2 then fermerChoix() end
	end
	if not IsValid(ply) or not ply:Alive() then return poserCarte(nil, true) end
	if IC.dans then
		local d = I.Type(IC.type)
		local pos = ply:GetPos()

		if d and d.boite and not I.DansBoite(I.Scelle(d), pos) and I.DistanceLimite(d.boite, pos) < (R().alerte_limite or 100) then
			local titre = "Plus loin, tu sors de " .. nomType(IC.type)
			if ALERTE.titre ~= titre then ALERTE = { accent = JAUNE, etiquette = "Limite", titre = titre, lignes = ALERTE.lignes } end
			return poserCarte(ALERTE, true)
		end
	end

	local CMc = E.Commandes
	if CMc and isfunction(CMc.CibleVisee) and CMc.CibleVisee() then return poserCarte(nil, true) end
	local e, d = porteVisee(ply)
	if e and d ~= nil then return poserCarte(d or nil, true) end
	if e then return poserCarte(carteDe(e, e:GetNW2String("kvn_ent_inst", "")), true) end
	poserCarte(carteInviter(ply), true)
end

local function majVue()
	local besoin = IC.dans or next(IC.acces) ~= nil or IC.casse ~= nil
	if besoin and not timer.Exists("KvnEnt_InstVue") then
		timer.Create("KvnEnt_InstVue", 0.15, 0, regarder)
	elseif not besoin then
		timer.Remove("KvnEnt_InstVue")
		poserCarte(nil, true)
		fermerChoix()
	end
end



net.Receive(I.NET, function()
	local op = net.ReadUInt(4)
	if op == OP.ETAT then
		local dans = net.ReadBool()
		if dans then
			IC.dans = true
			IC.type = I.ORDRE[net.ReadUInt(4)]
			IC.patron = net.ReadBool()
			IC.nom = net.ReadString()
			poserBornes(IC.type)
			fermerChoix()
		else
			IC.dans, IC.type, IC.patron, IC.nom = false, nil, false, ""
			retirerBornes()
		end
		GEN = GEN + 1
		majVue()
	elseif op == OP.FONDU then
		local phase = net.ReadUInt(2)
		local duree = net.ReadFloat()
		fondu(phase, duree)
	elseif op == OP.ACCES then
		local n = net.ReadUInt(4)
		local t = {}
		for _ = 1, n do
			local ty = I.ORDRE[net.ReadUInt(4)]
			local qui = net.ReadString()
			if ty then
				local a = t[ty] or { soi = false, noms = {} }
				t[ty] = a
				if qui == "" then a.soi = true else a.noms[#a.noms + 1] = qui end
			end
		end
		IC.acces = t
		GEN = GEN + 1
		majVue()
	elseif op == OP.CASSE then
		local ty = I.ORDRE[net.ReadUInt(4)]
		local nom = net.ReadString()
		IC.casse = ty and { t = ty, nom = nom } or nil
		GEN = GEN + 1
		majVue()
	elseif op == OP.CHOIX then
		local ty = I.ORDRE[net.ReadUInt(4)]
		local n = net.ReadUInt(4)
		local noms = {}
		for i = 1, n do noms[i] = net.ReadString() end
		if ty and n >= 1 then ouvrirChoix(ty, noms) end
	end
end)


function E.InstanceInviter(cible, oui)
	if not (IsValid(cible) and cible:IsPlayer()) then return end
	net.Start(I.NET)
	net.WriteUInt(oui == false and OP.RETIRER or OP.INVITER, 4)
	net.WriteUInt(cible:EntIndex(), 16)
	net.SendToServer()
end


if IC.dans and IC.type then poserBornes(IC.type) end
majVue()

