-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/auto/cl_auto.lua















KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
local AU = E.Auto
local CM = E.Commandes
if not (AU and CM) then return end
local C = E.Config
local CA = C.Auto
local M = C.Modeles.auto
local floor, min, max, abs, Clamp = math.floor, math.min, math.max, math.abs, math.Clamp


local CROCHETS = { { "Think", "KvnEnt_Auto" }, { "PostDrawOpaqueRenderables", "KvnEnt_Auto" }, { "HUDPaint", "KvnEnt_Auto" },
	{ "PostDrawOpaqueRenderables", "KvnEnt_AutoNoeud" }, { "Think", "KvnEnt_AutoComplements" } }
for _, h in ipairs(CROCHETS) do hook.Remove(h[1], h[2]) end
if AU.cl then
	for _, m in pairs(AU.cl.modeles or {}) do if IsValid(m) then m:Remove() end end
	for _, m in pairs(AU.cl.assis or {}) do if IsValid(m) then m:Remove() end end
	for _, m in pairs(AU.cl.comp or {}) do if IsValid(m) then m:Remove() end end
	for _, s in pairs(AU.cl.sons or {}) do if s then s:Stop() end end
end
AU.cl = { modeles = {}, sons = {}, bulles = {}, noeuds = {}, faits = {}, anims = {}, mousse = {}, assis = {}, lacets = {}, coul = {},
	comp = {}, finies = {} }
local S = AU.cl



local function mat(nom, shader, cles) return CreateMaterial(nom, shader, cles) end




local RELIEF = "dev/flat_normal"
local MAT = {
	boue = mat("kvn_ent_auto_boue", "VertexLitGeneric", { ["$basetexture"] = "nature/dirtfloor003a", ["$model"] = 1, ["$translucent"] = 1,
		["$decal"] = 1, ["$nodecal"] = 1 }),
	vernis = mat("kvn_ent_auto_vernis_v2", "VertexLitGeneric", { ["$basetexture"] = "color/white", ["$bumpmap"] = RELIEF,
		["$phong"] = 1, ["$phongexponent"] = 30, ["$phongboost"] = 1.2, ["$phongfresnelranges"] = "[0.2 0.6 1]", ["$envmap"] = "env_cubemap",
		["$envmaptint"] = "[0.12 0.12 0.12]", ["$envmapfresnel"] = 1, ["$model"] = 1, ["$translucent"] = 1, ["$decal"] = 1, ["$nodecal"] = 1 }),
	bache = mat("kvn_ent_auto_bache_v2", "VertexLitGeneric", { ["$basetexture"] = "color/white", ["$model"] = 1, ["$translucent"] = 1,
		["$phong"] = 1, ["$phongexponent"] = 6, ["$phongboost"] = 0.35, ["$bumpmap"] = RELIEF }),
	reflet = mat("kvn_ent_auto_reflet", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$model"] = 1, ["$additive"] = 1,
		["$translucent"] = 1 }),
	vide = mat("kvn_ent_auto_vide", "VertexLitGeneric", { ["$basetexture"] = "color/white", ["$no_draw"] = 1 }),
	faisceau = Material("effects/lamp_beam"),
	lueur = Material("sprites/light_glow02_add"),
	eau = Material("effects/splash2"),
	nuage = Material("particle/particle_smokegrenade"),
}
local BOUE_RGB = { 0.5, 0.4, 0.29 }
local BACHE_RGB = { 0.5, 0.05, 0.08 }

local HOUSSE = { long = 193.8, large = 80.4, haut = 52.6 }
local HOUSSE_POS, HOUSSE_ANG = Vector(), Angle()
local OR_RGB = { 0.85, 0.7, 0.35 }
local ORANGE = Color(255, 159, 67)
local BLANC = Color(255, 255, 255)
local BLANC_FAISCEAU = Color(255, 240, 210, 90)
local LUEUR_C = Color(255, 236, 200, 170)
local EAU_C = Color(210, 235, 255, 200)
local MOUSSE_C = Color(240, 244, 236, 255)
local NEON_C = Color(34, 201, 190, 200)
local ROUGE_NOEUD = Color(196, 18, 30)
local FOND_FICHE = Color(15, 42, 51, 225)
local CREME = Color(244, 247, 243)
local JAUNE = Color(255, 209, 102)
local TEINTES = {}
for i, t in ipairs(AU.Teintes) do TEINTES[i] = { t.c[1] / 255, t.c[2] / 255, t.c[3] / 255, Color(t.c[1] * 0.7, t.c[2] * 0.7, t.c[3] * 0.7) } end

surface.CreateFont("KvnEnt.Auto.Fiche", { font = "Kaven Texte Fort", size = 40, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnEnt.Auto.FicheT", { font = "Kaven Texte Moyen", size = 30, weight = 400, antialias = true, extended = true })



local function modele(cle, chemin)
	local m = S.modeles[cle]
	if IsValid(m) and m:GetModel() == chemin then return m end
	if IsValid(m) then m:Remove() end
	m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	S.modeles[cle] = m
	return m
end

local function retirerModeles()
	for k, m in pairs(S.modeles) do if IsValid(m) then m:Remove() end S.modeles[k] = nil end
	for k, m in pairs(S.assis) do if IsValid(m) then m:Remove() end S.assis[k] = nil end
end


local matieresDe = {}
local function matieres(mdl)
	mdl = string.lower(mdl or "")
	if matieresDe[mdl] then return matieresDe[mdl] end
	local liste = {}
	local f = file.Open(mdl, "rb", "GAME")
	if f then
		f:Seek(204)
		local n, debut = f:ReadLong(), f:ReadLong()
		if n and debut and n > 0 and n <= 256 then
			for k = 0, n - 1 do
				f:Seek(debut + k * 64)
				local o = f:ReadLong()
				if not o then break end
				f:Seek(debut + k * 64 + o)
				local octets = {}
				for _ = 1, 128 do
					local c = f:ReadByte()
					if not c or c == 0 then break end
					octets[#octets + 1] = c
				end
				liste[k + 1] = string.lower(string.char(unpack(octets)))
			end
		end
		f:Close()
	end
	matieresDe[mdl] = liste
	return liste
end








local SOUS_MAX = 32
local AUCUN = {}




local function double(genre, chemin, noms, m)
	local liste = noms and matieres(chemin)
	if noms and #liste == 0 then return nil end
	local d = modele("double_" .. genre, chemin)
	if not d or d.kvnGenre == chemin then return d end
	d.kvnGenre = chemin
	if noms then
		local voulus = {}
		for k, v in pairs(noms) do voulus[string.lower(isnumber(k) and v or k)] = true end
		local cible, vide = "!" .. m:GetName(), "!" .. MAT.vide:GetName()
		for i = 1, min(#liste, SOUS_MAX) do
			local nom = liste[i]
			d:SetSubMaterial(i - 1, voulus[string.match(nom, "([^/\\]+)$") or nom] and cible or vide)
		end
	end
	return d
end


local function horsPortee(chemin) return #matieres(chemin) > SOUS_MAX end



local peignable = {}
local function peignables(chemin, noms)
	local r = peignable[chemin]
	if r == nil then
		r = false
		local liste = matieres(chemin)
		for i = 1, min(#liste, SOUS_MAX) do
			local court = string.match(liste[i], "([^/\\]+)$") or liste[i]
			for k, v in pairs(noms) do if string.lower(isnumber(k) and v or k) == court then r = true end end
		end
		peignable[chemin] = r
	end
	return r
end





local function poserPochoir(chemin, car)
	local l = AU.Complements[chemin]
	local d = horsPortee(chemin) and double("masque", chemin, AUCUN, MAT.vide) or nil
	local d2 = l and horsPortee(l[1]) and double("masque1", l[1], AUCUN, MAT.vide) or nil
	if not (d or d2) then return false end
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.OverrideColorWriteEnable(true, false)
	render.OverrideDepthEnable(true, false)
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
	if d then
		d:SetPos(car:GetPos())
		d:SetAngles(car:GetAngles())
		d:DrawModel()
	end
	if d2 then
		d2:SetPos(car:GetPos())
		d2:SetAngles(car:GetAngles())
		d2:DrawModel()
	end
	render.OverrideDepthEnable(false, false)
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	return true
end



local function tirer(genre, chemin, noms, m, car)
	local d = double(genre, chemin, noms, m)
	if d then
		d:SetPos(car:GetPos())
		d:SetAngles(car:GetAngles())
		d:DrawModel()
	end
	local l = AU.Complements[chemin]
	if not l then return end
	for k = 1, #l do
		local c = double(genre .. k, l[k], noms, m)
		if c then
			c:SetPos(car:GetPos())
			c:SetAngles(car:GetAngles())
			c:DrawModel()
		end
	end
end






local function suivreComplements()
	for cle, c in pairs(S.comp) do
		local de = IsValid(c) and c.kvnDe
		if not IsValid(de) then
			if IsValid(c) then c:Remove() end
			S.comp[cle] = nil
		else
			local cache = de:GetNoDraw()
			if c.kvnCache ~= cache then
				c.kvnCache = cache
				c:SetNoDraw(cache)
			end
			local r, g, b, a
			if de.GetColor4Part then
				r, g, b, a = de:GetColor4Part()
			else
				local x = de:GetColor()
				r, g, b, a = x.r, x.g, x.b, x.a
			end
			local mode = de:GetRenderMode()
			if c.kvnA ~= a or c.kvnR ~= r or c.kvnG ~= g or c.kvnB ~= b or c.kvnMode ~= mode then
				c.kvnA, c.kvnR, c.kvnG, c.kvnB, c.kvnMode = a, r, g, b, mode
				local col = c.kvnCouleur
				col.r, col.g, col.b, col.a = r, g, b, a
				c:SetRenderMode(mode)
				c:SetColor(col)
			end
		end
	end
	if not next(S.comp) then hook.Remove("Think", "KvnEnt_AutoComplements") end
end


local function completer(oid, csm)
	local l = AU.Complements[csm:GetModel() or ""]
	if not l then return end
	for k = 1, #l do
		local cle = oid * 8 + k
		local c = S.comp[cle]
		if not (IsValid(c) and c.kvnDe == csm) then
			if IsValid(c) then c:Remove() end
			c = E.ModeleValide(l[k]) and ClientsideModel(l[k], RENDERGROUP_OPAQUE) or nil
			if IsValid(c) then
				c.kvnDe = csm
				c.kvnCouleur = Color(255, 255, 255, 255)
				c:SetParent(csm)
				c:SetLocalPos(vector_origin)
				c:SetLocalAngles(angle_zero)
				S.comp[cle] = c
				hook.Add("Think", "KvnEnt_AutoComplements", suivreComplements)
			end
		end
	end
end



local function couvrir(car, cle)
	if car.kvnCouvert == cle then return end
	car.kvnCouvert = cle
	local t = C.Vehicules and C.Vehicules.Couvrir and C.Vehicules.Couvrir[cle]
	if not t then return end
	local liste = matieres(car:GetModel())
	for i = 1, min(#liste, SOUS_MAX) do
		local par = t[string.match(liste[i], "([^/\\]+)$") or liste[i]]
		if par then car:SetSubMaterial(i - 1, par) end
	end
end



local LECTEURS = {}

LECTEURS[AU.OP.SCENE] = function()
	local s = { id = net.ReadUInt(16), mode = net.ReadUInt(2), oid = net.ReadUInt(6), cle = net.ReadString(), lacet = net.ReadFloat(),
		luxe = net.ReadBool(), sale = {}, couches = {} }
	for z = 1, 6 do s.sale[z] = net.ReadUInt(8) / 255 end
	s.teinte = net.ReadUInt(3)
	for z = 1, 6 do s.couches[z] = net.ReadUInt(8) / 127.5 end
	s.balayage = net.ReadUInt(2)
	s.coulure_s = net.ReadUInt(5) / 10
	s.pieces = {}
	for i = 1, net.ReadUInt(3) do s.pieces[i] = { i = net.ReadUInt(3), outil = net.ReadUInt(2), fait = net.ReadBool() } end
	s.coulures = {}
	for i = 1, net.ReadUInt(3) do s.coulures[i] = net.ReadVector() end
	s.tuning = net.ReadUInt(2)
	s.tuning_faits = net.ReadUInt(4)
	s.arrivee, s.depart, s.brille = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
	s.fiche = net.ReadString()
	s.vehicule = net.ReadUInt(13)
	s.bache, s.bache_t = net.ReadUInt(2), net.ReadFloat()
	s.projecteurs = net.ReadUInt(2)
	s.podium = net.ReadBool()
	if net.ReadBool() then s.edition = { net.ReadUInt(8) / 255, net.ReadUInt(8) / 255, net.ReadUInt(8) / 255 } end
	if net.ReadBool() then s.lampe = net.ReadVector() end
	s.pnj = {}
	for _ = 1, net.ReadUInt(3) do
		local oid = net.ReadUInt(6)
		local p = { anim = net.ReadUInt(3), fin = net.ReadFloat(), etiquette = net.ReadString() }
		if net.ReadBool() then

			local c = { t0 = net.ReadFloat(), v = net.ReadUInt(9), fondu = net.ReadBool(), saut = net.ReadBool(), pts = {}, cum = { 0 } }
			for i = 1, net.ReadUInt(4) do c.pts[i] = net.ReadVector() end
			for i = 2, #c.pts do c.cum[i] = c.cum[i - 1] + c.pts[i - 1]:Distance(c.pts[i]) end
			c.long = c.cum[#c.cum] or 0
			p.chemin = c
		end
		local genre = net.ReadUInt(2)
		if genre > 0 then
			local si = { genre = genre, modele = net.ReadString(), t0 = net.ReadFloat(), sortie = net.ReadBool(), porte = net.ReadVector() }
			if genre == 1 then
				si.veh = net.ReadUInt(13)
				if net.ReadBool() then si.lpos, si.lang = net.ReadVector(), net.ReadAngle() end
			elseif genre == 2 then
				si.oid, si.conducteur = net.ReadUInt(6), net.ReadBool()
			else
				si.pos, si.lacet = net.ReadVector(), net.ReadFloat()
			end
			p.siege = si
		end
		s.pnj[oid] = p
	end
	local avant = S.s

	s.sale_sv, s.couches_sv = {}, {}
	for z = 1, 6 do s.sale_sv[z], s.couches_sv[z] = s.sale[z], s.couches[z] end
	if avant and avant.id == s.id then




		local z = S.viseZone
		if z then
			s.sale[z] = min(s.sale[z], avant.sale[z])
			s.couches[z] = max(s.couches[z], avant.couches[z])
		end
		for _, p in ipairs(s.pieces) do
			local q
			for _, x in ipairs(avant.pieces) do if x.i == p.i then q = x end end
			p.fait_t = q and q.fait_t or (p.fait and RealTime() or nil)
			if p.fait and not (q and q.fait) then p.fait_t = RealTime() end
		end
		s.rot = avant.rot
		s.zones = avant.zones

		if #s.coulures > #avant.coulures then S.tenu, S.trop, S.ancre, S.coule, S.alerte = 0, 0, false, 0, false end
	else
		S.faits = {}
		S.anims = {}
		S.at, S.place, S.placeVeh, S.centre = nil, nil, nil, nil
		S.viseZone, S.recaler = nil, nil
		S.finies = {}
	end
	local v = AU.Voiture(s.cle)
	s.cadre = v and v.cadre or {}
	s.carrosserie = v and v.carrosserie or nil
	s.jantes = v and v.jantes or nil
	s.recu = RealTime()
	S.s = s
end

LECTEURS[AU.OP.BULLE] = function()
	local b = { texte = net.ReadString(), genre = net.ReadUInt(2), oid = net.ReadUInt(6), son = net.ReadUInt(2), f = net.ReadBool(), t = RealTime() }

	for i = #S.bulles, 1, -1 do if S.bulles[i].oid == b.oid then table.remove(S.bulles, i) end end
	table.insert(S.bulles, b)
	while #S.bulles > 2 do table.remove(S.bulles, 1) end
	local p = LocalPlayer()
	local SN = M.sons
	local nom = ({ "ravi", "peur", "decu" })[b.son]
	if nom and IsValid(p) then p:EmitSound(SN[nom][b.f and "f" or "h"], 55, 100, 0.55) end
	S.reaction = { genre = b.genre, t = RealTime() }
end

LECTEURS[AU.OP.FIN] = function()
	net.ReadUInt(16)
	S.s = nil
	S.bulles = {}
	S.mousse = {}
	retirerModeles()
end

LECTEURS[AU.OP.ACHETEUR] = function()
	if net.ReadBool() then
		S.acheteur = { pos = net.ReadVector(), texte = net.ReadString(), fin = net.ReadFloat() }
	else
		S.acheteur = nil
	end
end



local function objet(oid)
	local o = CM.cl and CM.cl.objets and CM.cl.objets[oid]
	return o and IsValid(o.csm) and o.csm or nil
end


local SEQ = {
	[AU.ANIM.ATTENTE] = E.SequencesAttente or { "idle_all_01" },
	[AU.ANIM.MARCHE] = { "walk_all", "walk_all_moderate" },
	[AU.ANIM.ASSIS] = { "sit_rollercoaster", "drive_jeep", "sit" },
	[AU.ANIM.BRAVO] = { "taunt_cheer", "gesture_agree" },
	[AU.ANIM.SALUT] = { "gesture_bow", "taunt_salute", "gesture_salute" },
	[AU.ANIM.NON] = { "gesture_disagree", "taunt_persistence" },
}
local seqCache = {}
local function sequence(csm, anim)
	local mdl = csm:GetModel() or ""
	local c = seqCache[mdl]
	if not c then c = {} seqCache[mdl] = c end
	if c[anim] == nil then
		c[anim] = false
		for _, n in ipairs(SEQ[anim] or SEQ[0]) do
			local i = csm:LookupSequence(n)
			if i and i > 0 then c[anim] = i break end
		end
		if not c[anim] and anim ~= 0 then c[anim] = sequence(csm, 0) or false end
	end
	return c[anim] or nil
end

local function estPnj(csm)
	local m = csm:GetModel()
	return m ~= nil and string.find(m, "/player/", 1, true) ~= nil
end






local SIEGE_VEH, SIEGE_OBJ, SIEGE_CHAISE = 1, 2, 3
local SONS_PORTIERE = { "vehicles/atv_ammo_open.wav", "vehicles/atv_ammo_close.wav" }



AU.ReglageSiege = { [SIEGE_VEH] = Vector(0, 0, 0), [SIEGE_OBJ] = Vector(0, 0, 0), [SIEGE_CHAISE] = Vector(-6, 0, 19) }
local ENTRER, SORTIR = 0.9, 0.8
local PW, AW, AL = Vector(), Angle(), Angle()
local AREACT = Angle()


local function alpha(oid, csm, a)
	local c = S.coul[oid]
	if not c then c = Color(255, 255, 255, 255) S.coul[oid] = c end
	if a >= 0.999 then
		if c.a ~= 255 then c.a = 255 csm:SetColor(c) csm:SetRenderMode(RENDERMODE_NORMAL) end
		return
	end
	c.a = floor(255 * max(0, a))
	csm:SetRenderMode(RENDERMODE_TRANSALPHA)
	csm:SetColor(c)
end

local assisSeq = {}


local function sequenceAssise(csm, conducteur)
	local cle = (csm:GetModel() or "") .. (conducteur and "|v" or "|a")
	local i = assisSeq[cle]
	if i == nil then
		i = false
		if conducteur then
			local k = csm:LookupSequence("drive_jeep")
			if k and k > 0 then i = k end
		end
		if not i then
			local k = ACT_HL2MP_SIT and csm:SelectWeightedSequence(ACT_HL2MP_SIT)
			if k and k > 0 then i = k end
		end
		if not i then
			for _, n in ipairs({ "sit", "sit_rollercoaster" }) do
				local k = csm:LookupSequence(n)
				if k and k > 0 then i = k break end
			end
		end
		assisSeq[cle] = i
	end
	return i or nil
end

local PIEDS_POD

local function piedsPod()
	if PIEDS_POD ~= nil then return PIEDS_POD or nil end
	PIEDS_POD = false
	local m = ClientsideModel("models/nova/airboat_seat.mdl", RENDERGROUP_OTHER)
	if IsValid(m) then
		m:SetPos(vector_origin) m:SetAngles(angle_zero) m:SetNoDraw(true) m:SetupBones()
		local k = m:LookupAttachment("vehicle_feet_passenger0")
		local a = k and k > 0 and m:GetAttachment(k)
		if a and a.Pos then PIEDS_POD = { Vector(a.Pos.x, a.Pos.y, a.Pos.z), Angle(a.Ang.p, a.Ang.y, a.Ang.r) } end
		m:Remove()
	end
	return PIEDS_POD or nil
end

local piedsModele = {}

local function piedsConducteur(ent)
	local mdl = ent:GetModel() or ""
	local c = piedsModele[mdl]
	if c == nil then
		c = false
		local k = ent:LookupAttachment("vehicle_feet_passenger0")
		ent:SetupBones()
		local a = k and k > 0 and ent:GetAttachment(k)
		if a and a.Pos then c = { ent:WorldToLocal(a.Pos), ent:WorldToLocalAngles(a.Ang) } end
		piedsModele[mdl] = c
	end
	return c or nil
end


local function poseSiege(si)
	local r = AU.ReglageSiege[si.genre] or vector_origin
	if si.genre == SIEGE_CHAISE then
		AL:SetUnpacked(0, si.lacet, 0)
		local p = LocalToWorld(r, angle_zero, si.pos, AL)
		return nil, p, AL
	end
	local parent = si.genre == SIEGE_VEH and Entity(si.veh) or objet(si.oid)
	if not IsValid(parent) then return false end
	local lp, la
	if si.genre == SIEGE_VEH and si.lpos then
		local pp = piedsPod()
		if pp then lp, la = LocalToWorld(pp[1], pp[2], si.lpos, si.lang) else lp, la = si.lpos, si.lang end
	else
		local pd = piedsConducteur(parent)
		if not pd then return false end
		lp, la = Vector(pd[1].x, pd[1].y, pd[1].z), Angle(pd[2].p, pd[2].y, pd[2].r)

		if si.genre == SIEGE_VEH or si.conducteur == false then lp.x = -lp.x end
	end
	lp, la = LocalToWorld(r, angle_zero, lp, la)
	return parent, lp, la
end

local function lisse2(u) return u * u * (3 - 2 * u) end



local function assis(oid, p, ct, now)
	local si = p.siege
	local m = S.assis[oid]
	if not si then
		if IsValid(m) then m:Remove() end
		S.assis[oid] = nil
		return false
	end
	local parent, lp, la = poseSiege(si)
	if parent == false then
		if IsValid(m) then m:SetNoDraw(true) end
		return false
	end
	if not IsValid(m) or m:GetModel() ~= si.modele then
		if IsValid(m) then m:Remove() end
		if si.modele == "" then return false end
		m = ClientsideModel(si.modele, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return false end
		S.assis[oid] = m
	end
	m:SetNoDraw(false)
	local u = Clamp((ct - si.t0) / (si.sortie and SORTIR or ENTRER), 0, 1)

	if si.genre ~= SIEGE_CHAISE then
		local etat = si.t0 .. (si.sortie and "s" or "e")
		if m.kvnSon ~= etat then m.kvnSon = etat m:EmitSound(SONS_PORTIERE[1], 58, 100, 0.7) end
		if u >= 1 and m.kvnFerme ~= etat then m.kvnFerme = etat m:EmitSound(SONS_PORTIERE[2], 58, 100, 0.8) end
	end

	local wp, wa
	if parent then wp, wa = LocalToWorld(lp, la, parent:GetPos(), parent:GetAngles()) else wp, wa = lp, la end
	local debout = (si.sortie and u >= 0.85) or (not si.sortie and u < 0.25)
	local seq = debout and sequence(m, AU.ANIM.ATTENTE) or sequenceAssise(m, si.genre == SIEGE_OBJ and si.conducteur ~= false)
	if seq and m:GetSequence() ~= seq then m:ResetSequence(seq) end
	if debout then m:SetCycle((now * 0.2) % 1) else m:SetCycle(0) end
	local k = si.sortie and (1 - lisse2(Clamp(u / 0.85, 0, 1))) or lisse2(Clamp((u - 0.25) / 0.75, 0, 1))
	if k >= 0.999 and parent then

		if m:GetParent() ~= parent then m:SetParent(parent) end
		m:SetLocalPos(lp)
		m:SetLocalAngles(la)
	else
		if IsValid(m:GetParent()) then m:SetParent(nil) end
		local q = si.porte

		local yaw = math.deg(math.atan2(wp.y - q.y, wp.x - q.x))
		if k >= 0.999 then
			m:SetPos(wp)
			m:SetAngles(wa)
		else
			PW:SetUnpacked(q.x + (wp.x - q.x) * k, q.y + (wp.y - q.y) * k, q.z + (wp.z - q.z) * k)
			AW:SetUnpacked(0, yaw + math.AngleDifference(wa.y, yaw) * k, 0)
			m:SetPos(PW)
			m:SetAngles(AW)
		end
	end

	if si.genre == SIEGE_VEH then
		local r = S.reaction
		local tete = m:LookupBone("ValveBiped.Bip01_Head1")
		if tete then
			local v = r and (now - r.t) / 0.8 or 1
			if v < 1 then
				AREACT:SetUnpacked(0, 0, math.sin(v * math.pi * (r.genre == 1 and 4 or 1)) * (r.genre == 2 and -22 or 14))
				m:ManipulateBoneAngles(tete, AREACT)
			else
				m:ManipulateBoneAngles(tete, angle_zero)
			end
		end
	end

	if si.genre == SIEGE_OBJ and parent then
		if parent:GetNoDraw() then m:SetNoDraw(true) else alpha("a" .. oid, m, parent:GetColor().a / 255) end
	end

	if si.sortie and u >= 1 then
		local o = objet(oid)
		if o and not o:GetNoDraw() then m:SetNoDraw(true) end
	end
	return true
end


local function marcher(oid, csm, p, ct, now)
	local c = p.chemin
	if c.saut then

		local u = (ct - c.t0) / 0.8
		csm:SetPos(u < 0.5 and c.pts[1] or c.pts[#c.pts])
		alpha(oid, csm, (c.fondu and u >= 0.5) and 0 or Clamp(u < 0.5 and 1 - u * 2 or (u - 0.5) * 2, 0, 1))
		return false
	end
	if ct < c.t0 then
		csm:SetPos(c.pts[1])
		alpha(oid, csm, 1)
		return false
	end
	local d = max(0, (ct - c.t0) * c.v)
	local n = #c.pts
	if d >= c.long or n < 2 then
		csm:SetPos(c.pts[n])
		if c.fondu then alpha(oid, csm, 1 - Clamp((ct - c.t0 - c.long / max(c.v, 1)) / 0.4, 0, 1)) end
		return false
	end
	local i = 1
	while i < n - 1 and c.cum[i + 1] < d do i = i + 1 end
	local a, b = c.pts[i], c.pts[i + 1]
	local seg = c.cum[i + 1] - c.cum[i]
	local u = seg > 0 and (d - c.cum[i]) / seg or 1
	PW:SetUnpacked(a.x + (b.x - a.x) * u, a.y + (b.y - a.y) * u, a.z + (b.z - a.z) * u)
	csm:SetPos(PW)
	local voulu = math.deg(math.atan2(b.y - a.y, b.x - a.x))
	local y = S.lacets[oid] or voulu
	y = math.ApproachAngle(y, voulu, FrameTime() * 320)
	S.lacets[oid] = y
	AW:SetUnpacked(0, y, 0)
	csm:SetAngles(AW)
	alpha(oid, csm, 1)

	local seq = sequence(csm, AU.ANIM.MARCHE)
	if seq then
		if csm:GetSequence() ~= seq then csm:ResetSequence(seq) end
		local gs, du = csm:GetSequenceGroundSpeed(seq) or 0, csm:SequenceDuration(seq) or 1
		csm:SetCycle(gs > 1 and du > 0 and (d / (gs * du)) % 1 or (now / max(du, 0.5)) % 1)
	end
	return true
end



local function atelierDe(pos)
	for _, a in ipairs(CA.ateliers) do
		if a.pos:DistToSqr(pos) < 60 * 60 then return a end
	end
end

local PT, PA = Vector(), Angle()

local function surChemin(at, u)
	local e = at.entree
	local fin = at.pos
	if #e < 2 then
		local p0 = e[1]
		PT:SetUnpacked(p0.x + (fin.x - p0.x) * u, p0.y + (fin.y - p0.y) * u, fin.z)
		PA:SetUnpacked(0, at.lacet - 90, 0)
		return PT, PA
	end
	local p0, p1 = e[1], e[2]
	local cx, cy = fin.x, p1.y
	local d1 = p0:Distance(p1)
	local d2 = 1.4 * abs(p1.x - fin.x)
	local s = u * (d1 + d2)
	local x, y, tx, ty
	if s <= d1 then
		local t = s / d1
		x, y = p0.x + (p1.x - p0.x) * t, p0.y + (p1.y - p0.y) * t
		tx, ty = p1.x - p0.x, p1.y - p0.y
	else
		local t = (s - d1) / d2
		local a, b = (1 - t) * (1 - t), 2 * (1 - t) * t
		local c = t * t
		x, y = a * p1.x + b * cx + c * fin.x, a * p1.y + b * cy + c * fin.y
		tx, ty = 2 * (1 - t) * (cx - p1.x) + 2 * t * (fin.x - cx), 2 * (1 - t) * (cy - p1.y) + 2 * t * (fin.y - cy)
	end
	PT:SetUnpacked(x, y, fin.z)

	PA:SetUnpacked(0, math.deg(math.atan2(ty, tx)) + 180 - 90, 0)
	return PT, PA
end



local ARRIVEE, DEPART = 4, 2.2
local ANG_TOUR = Angle()
local FONDU_C = Color(255, 255, 255, 255)
local function lisse(u) return u * u * (3 - 2 * u) end



local trJ, trJR = { mask = MASK_PLAYERSOLID_BRUSHONLY or 81931 }, {}
trJ.output = trJR
local function enVue(o, p)
	trJ.start, trJ.endpos = o, p
	util.TraceLine(trJ)
	return not trJR.Hit or (trJR.Fraction or 0) >= 0.97 or (trJR.HitPos ~= nil and trJR.HitPos:DistToSqr(p) < 576)
end


local function viser(s, car, ply, ct)
	if not (car and s.balayage > 0 and IsValid(ply) and ply:Alive() and not ply:InVehicle() and ply:KeyDown(IN_ATTACK)) then return nil end
	if ct < (s.arrivee or 0) + 4.2 or CM.PleinEcran() then return nil end
	local w = ply:GetActiveWeapon()
	if not (IsValid(w) and w:GetClass() == C.Commandes.outil) then return nil end
	local o = ply:EyePos()
	local z, point = AU.Toucher(o, ply:GetAimVector(), car:GetPos(), s.lacet, s.cadre, CA.balayage_portee)
	if not z or not enVue(o, point) then return nil end
	return z, point
end



local AVANCE_BOUE, AVANCE_COUCHE, RECALER = 0.4, 0.8, 0.6

local ALERTE = 0.45
local ANCRE_JET = Vector()




local function predire(s, car, ply, now, ct)
	local z, point = viser(s, car, ply, ct)
	S.vise = point
	if not z then
		if S.viseZone then S.viseZone, S.recaler = nil, now + RECALER end
		if S.recaler and now >= S.recaler then
			S.recaler = nil
			for k = 1, 6 do s.sale[k], s.couches[k] = s.sale_sv[k], s.couches_sv[k] end
		end
		S.tenu, S.trop, S.ancre, S.coule, S.alerte = 0, 0, false, 0, false
		return
	end
	S.viseZone, S.recaler = z, nil
	local f = (s.luxe and CA.luxe_facteur or 1)
	local dt = FrameTime()
	if s.balayage == 1 then
		s.sale[z] = max(0, s.sale_sv[z] - AVANCE_BOUE, s.sale[z] - dt / (CA.lavage_s * f))
	else



		if s.couches[z] >= 2 then S.trop = (S.trop or 0) + dt else S.trop = 0 end
		if S.ancre and ANCRE_JET:DistToSqr(point) <= CA.coulure_rayon * CA.coulure_rayon then
			S.tenu = (S.tenu or 0) + dt
		else
			ANCRE_JET:Set(point)
			S.ancre, S.tenu = true, 0
		end
		S.coule = max(S.tenu, S.trop) / max(s.coulure_s or 1.3, 0.1)
		local alerte = S.coule >= ALERTE
		if alerte and not S.alerte then CM.Son("avertir") end
		S.alerte = alerte
		s.couches[z] = min(2, s.couches_sv[z] + AVANCE_COUCHE, s.couches[z] + dt / (CA.peinture_s * f))
	end

	local finie = (s.balayage == 1 and s.sale[z] <= 0.001) or (s.balayage == 2 and s.couches[z] >= 1.999)
	if finie and not S.finies[s.balayage * 8 + z] then
		S.finies[s.balayage * 8 + z] = true
		CM.Son("prise")
	end
	if (S.mousse_t or 0) <= now then
		S.mousse_t = now + 0.06
		S.mousse[#S.mousse + 1] = { p = point, t = now, r = 6 + math.random() * 10 }
		if #S.mousse > 24 then table.remove(S.mousse, 1) end
	end
end

local function penser()
	local s = S.s
	local now, ct = RealTime(), CurTime()
	if s then
		local car = objet(s.oid)

		if car and s.mode == 1 then
			local at = atelierDe(car:GetPos()) or S.at
			S.at = at
			if at and at.entree then
				if s.depart > 0 and ct >= s.depart then
					local u = Clamp((ct - s.depart) / DEPART, 0, 1)

					local p, a = surChemin(at, 1 - u * u)
					car:SetPos(p) car:SetAngles(a)
					S.fondu = 1 - Clamp((u - 0.7) / 0.3, 0, 1)
					car:SetRenderMode(RENDERMODE_TRANSALPHA)
					FONDU_C.a = floor(255 * S.fondu)
					car:SetColor(FONDU_C)
				elseif ct - s.arrivee < ARRIVEE and s.arrivee > 0 then
					local u = lisse(Clamp((ct - s.arrivee) / ARRIVEE, 0, 1))
					local p, a = surChemin(at, u)
					car:SetPos(p) car:SetAngles(a)
					if (S.bip or 0) <= now and u < 0.98 then
						S.bip = now + 0.55
						car:EmitSound(M.sons.recul, 60, 100, 0.4)
					end

					S.fondu = Clamp((ct - s.arrivee) / 0.5, 0, 1)
					car:SetRenderMode(RENDERMODE_TRANSALPHA)
					FONDU_C.a = floor(255 * S.fondu)
					car:SetColor(FONDU_C)
				else
					S.fondu = 1
				end
			end
		end

		if car and s.mode == 3 and s.podium then
			s.rot = ((s.rot or 0) + FrameTime() * 14) % 360
			ANG_TOUR:SetUnpacked(0, -90 + s.rot, 0)
			car:SetAngles(ANG_TOUR)
		end

		for oid, o in pairs(CM.cl and CM.cl.objets or {}) do
			local csm = o.csm
			if IsValid(csm) and AU.Complements[csm:GetModel() or ""] then completer(oid, csm) end
			if IsValid(csm) and estPnj(csm) then
				local p = s.pnj[oid]
				local enMarche = false
				if p and p.chemin then
					enMarche = marcher(oid, csm, p, ct, now)
				else
					S.lacets[oid] = nil
					alpha(oid, csm, 1)
				end
				if p and p.siege then assis(oid, p, ct, now) end
				if not enMarche then
					local anim = p and (p.fin == 0 or ct < p.fin) and p.anim or 0
					if anim == AU.ANIM.MARCHE or anim == AU.ANIM.ASSIS then anim = 0 end
					local i = sequence(csm, anim)
					if i then
						local a = S.anims[oid]
						if not a or a.anim ~= anim or a.csm ~= csm then
							a = { anim = anim, t0 = now, csm = csm, duree = max(csm:SequenceDuration(i), 0.5) }
							S.anims[oid] = a
							csm:ResetSequence(i)
						end
						local u = (now - a.t0) / a.duree
						csm:SetCycle(anim >= AU.ANIM.BRAVO and min(u, 0.999) or u % 1)
					end
				else
					S.anims[oid] = nil
				end
			end
		end

		for oid, m in pairs(S.assis) do
			if not (s.pnj[oid] and s.pnj[oid].siege) then
				if IsValid(m) then m:Remove() end
				S.assis[oid] = nil
			end
		end

		if s.lampe and EyePos():DistToSqr(s.lampe) < 900 * 900 then
			local dl = DynamicLight(53127)
			if dl then
				dl.pos, dl.r, dl.g, dl.b, dl.brightness = s.lampe, 255, 206, 140, 1.4
				dl.decay, dl.size, dl.dietime = 0, 300, ct + 0.3
			end
		end
		local ply = LocalPlayer()
		predire(s, car, ply, now, ct)
		local son = S.vise and (s.balayage == 1 and "ambient/water/water_spray1.wav" or "ambient/gas/steam_loop1.wav")
		if son ~= S.sonNom then
			if S.sons.jet then S.sons.jet:Stop() S.sons.jet = nil end
			S.sonNom = son
			if son and IsValid(ply) then
				S.sons.jet = CreateSound(ply, son)
				S.sons.jet:PlayEx(0.45, 100)
			end
		elseif S.sons.jet and isfunction(S.sons.jet.IsPlaying) and not S.sons.jet:IsPlaying() then
			S.sons.jet:PlayEx(0.45, 100)
		end

		local m = CM.cl and CM.cl.m
		local vise = false
		if car and s.mode == 1 and IsValid(ply) and ply:KeyDown(IN_USE) and m and m.porte ~= "" then
			local o, d = ply:EyePos(), ply:GetAimVector()
			for _, p in ipairs(s.pieces) do
				local def = p.i == AU.Echappement.i and AU.Echappement or AU.Pieces[p.i]
				if def and not p.fait and CM.Viser(o, d, AU.PlacePiece(car:GetPos(), s.lacet, s.cadre, def.l), 16, 100) then vise = true break end
			end
		end
		if vise and not S.vrombit then car:EmitSound(M.sons.visseuse, 62, 100, 0.6) end
		S.vrombit = vise
	elseif S.sons.jet then
		S.sons.jet:Stop()
		S.sons.jet, S.sonNom = nil, nil
	end
end



local NX, NY, NZ = Vector(), Vector(), Vector()
local NW = Vector()
local O = Vector()
local nPlans = 0
local WINDOWS = system.IsWindows()


local function plan(nx, ny, d)
	NW:SetUnpacked(NX.x * nx + NY.x * ny, NX.y * nx + NY.y * ny, NX.z * nx + NY.z * ny)
	render.PushCustomClipPlane(NW, d + NW:Dot(O))
	nPlans = nPlans + 1
end
local function lacher() for _ = 1, nPlans do render.PopCustomClipPlane() end nPlans = 0 end



local function planZone(z, av, ar)
	local cote = z <= 3 and -1 or 1
	plan(cote, 0, 0)
	if not WINDOWS then return end
	local b = (z - 1) % 3
	local tiers = (av - ar) / 3
	if b > 0 then plan(0, 1, ar + b * tiers) end
	if b < 2 then plan(0, -1, -(ar + (b + 1) * tiers)) end
end

local function placerDouble(d, car)
	d:SetPos(car:GetPos())
	d:SetAngles(car:GetAngles())
end

local SEG_BANDES = { { 0.25, 9 }, { -0.35, 0.25 }, { -9, -0.35 } }



local function couches(s, car, mdl, av, ar, fondu)

	render.SetColorModulation(BOUE_RGB[1], BOUE_RGB[2], BOUE_RGB[3])
	for z = 1, 6 do
		if s.sale[z] > 0.02 then
			planZone(z, av, ar)


			render.SetBlend(min(1, 0.35 + s.sale[z] * 0.65) * fondu)
			tirer("boue", mdl, s.carrosserie, MAT.boue, car)
			lacher()
		end
	end

	local t = TEINTES[s.teinte]
	if t then
		render.SetColorModulation(t[1], t[2], t[3])
		for z = 1, 6 do
			if s.couches[z] > 0.02 then
				planZone(z, av, ar)
				render.SetBlend(min(1, 0.25 + s.couches[z] * 0.375) * fondu)
				tirer("vernis", mdl, s.carrosserie, MAT.vernis, car)
				lacher()
			end
		end
	end
	if s.edition then
		render.SetColorModulation(s.edition[1], s.edition[2], s.edition[3])
		render.SetBlend(0.97 * fondu)
		tirer("vernis", mdl, s.carrosserie, MAT.vernis, car)
	end
	if s.tuning == 2 and s.tuning_faits > 0 then
		local clair = (s.teinte == 4 or s.teinte == 6)
		render.SetColorModulation(clair and 0.08 or 0.95, clair and 0.08 or 0.95, clair and 0.1 or 0.95)
		render.SetBlend(fondu)
		for k = 1, 3 do
			if bit.band(s.tuning_faits, bit.lshift(1, k - 1)) ~= 0 then
				plan(1, 0, -7) plan(-1, 0, -7)
				if WINDOWS then
					local lo, hi = SEG_BANDES[k][1], SEG_BANDES[k][2]
					plan(0, 1, lo >= 0 and lo * av or -lo * ar)
					plan(0, -1, -(hi >= 0 and hi * av or -hi * ar))
				end
				tirer("vernis", mdl, s.carrosserie, MAT.vernis, car)
				lacher()
			end
		end
	end

	if s.jantes_or then
		render.SetColorModulation(OR_RGB[1], OR_RGB[2], OR_RGB[3])
		render.SetBlend(fondu)
		tirer("jantes", mdl, s.jantes, MAT.vernis, car)
	end
end

local function dessinerVoiture(s, car, now, ct)
	local mdl = car:GetModel()
	local L, av, ar, _, toit = AU.Cotes(s.cadre)
	local fondu = S.fondu or 1
	O:Set(car:GetPos())
	local a = car:GetAngles()
	NX:Set(a:Forward())
	NY:Set(a:Right())
	NY:Mul(-1)
	NZ:Set(a:Up())
	couvrir(car, s.cle)

	s.jantes_or = s.tuning == 1 and s.tuning_faits == 15 and s.jantes ~= nil and next(s.jantes) ~= nil and peignables(mdl, s.jantes)
	local ancien = render.EnableClipping(true)

	local quelque = s.edition ~= nil or s.jantes_or or (s.tuning == 2 and s.tuning_faits > 0)
	if not quelque then
		local t = TEINTES[s.teinte]
		for z = 1, 6 do
			if s.sale[z] > 0.02 or (t and s.couches[z] > 0.02) then quelque = true break end
		end
	end
	if quelque then
		local pochoir = poserPochoir(mdl, car)
		local ok, err = pcall(couches, s, car, mdl, av, ar, fondu)
		if pochoir then render.SetStencilEnable(false) end
		lacher()
		render.SetBlend(1)
		render.SetColorModulation(1, 1, 1)
		if not ok and S.erreur ~= err then
			S.erreur = err
			ErrorNoHalt("[Entreprises] automobile, couches de la voiture : " .. tostring(err) .. "\n")
		end
	end

	if s.bache > 0 then
		local u = s.bache == 2 and Clamp((ct - s.bache_t) / 1.3, 0, 1) or 0
		local housse = M.bache and M.bache[1]
		if u < 1 and E.ModeleValide(housse) then

			local b = modele("bache", housse)
			if b then
				if b.kvnL ~= L or b.kvnAv ~= av or b.kvnAr ~= ar or b.kvnToit ~= toit then
					local m = Matrix()
					m:Scale(Vector((av - ar + 8) / HOUSSE.long, (2 * L + 8) / HOUSSE.large, (toit + 3) / HOUSSE.haut))
					b:EnableMatrix("RenderMultiply", m)
					b.kvnL, b.kvnAv, b.kvnAr, b.kvnToit = L, av, ar, toit
				end

				local p = car:GetPos()
				local mil = (av + ar) / 2 - (av - ar) * 0.9 * u * u
				local bas = u * u * 24
				HOUSSE_POS:SetUnpacked(p.x + NY.x * mil - NZ.x * bas, p.y + NY.y * mil - NZ.y * bas, p.z + NY.z * mil - NZ.z * bas)
				local ac = car:GetAngles()
				HOUSSE_ANG:SetUnpacked(ac.p, ac.y + 90, ac.r)
				b:SetPos(HOUSSE_POS)
				b:SetAngles(HOUSSE_ANG)
				render.SetBlend(1 - u * u)
				b:DrawModel()
				render.SetBlend(1)
			end
		elseif u < 1 then
			local b = modele("bache", mdl)
			if b then
				if not b.kvnEchelle then
					local m = Matrix()
					m:Scale(Vector(1 + 10 / max(2 * L, 1), 1 + 10 / max(av - ar, 1), 1 + 5 / max(toit, 1)))
					b:EnableMatrix("RenderMultiply", m)
					b.kvnEchelle = true
				end
				local p = car:GetPos()
				local recul = (av - ar) * 0.9 * u * u
				b:SetPos(p - NY * recul - NZ * (u * u * 24))
				b:SetAngles(car:GetAngles())
				render.MaterialOverride(MAT.bache)
				render.SetColorModulation(BACHE_RGB[1], BACHE_RGB[2], BACHE_RGB[3])
				render.SetBlend(1 - u * u)
				b:DrawModel()
				render.MaterialOverride(nil)
				render.SetBlend(1)
				render.SetColorModulation(1, 1, 1)
			end
		end
	end

	local rb = ct - (s.brille or 0)
	if s.brille > 0 and rb >= 0 and rb < 1.1 then
		local y = av - (av - ar) * (rb / 1.1)
		local r = modele("reflet", mdl)
		if r then
			placerDouble(r, car)
			plan(0, 1, y - 14) plan(0, -1, -(y + 14))
			render.MaterialOverride(MAT.reflet)
			render.SetBlend(0.35 * (1 - rb / 1.1))
			r:DrawModel()
			local comp = AU.Complements[mdl]
			local r2 = comp and modele("reflet1", comp[1])
			if r2 then
				placerDouble(r2, car)
				r2:DrawModel()
			end
			render.MaterialOverride(nil)
			render.SetBlend(1)
			lacher()
		end
	end
	render.EnableClipping(ancien)

	if s.tuning == 1 and s.tuning_faits > 0 and not s.jantes_or then
		render.SetMaterial(MAT.lueur)
		for k, l in ipairs(AU.Tunings.jantes.points) do
			if bit.band(s.tuning_faits, bit.lshift(1, k - 1)) ~= 0 then render.DrawSprite(AU.PlacePiece(O, s.lacet, s.cadre, l), 30, 30, LUEUR_C) end
		end
	end

	if s.tuning == 3 then
		render.SetMaterial(MAT.lueur)
		for k, cote in ipairs({ -1, 1 }) do
			if bit.band(s.tuning_faits, bit.lshift(1, k - 1)) ~= 0 then
				for _, y in ipairs({ ar * 0.5, 0, av * 0.5 }) do
					render.DrawSprite(AU.Monde(O, s.lacet, cote * (L - 4), y, 4), 70, 26, NEON_C)
				end
			end
		end
	end

	local t = TEINTES[s.teinte]
	if t and #s.coulures > 0 then
		render.SetColorMaterial()
		for _, p in ipairs(s.coulures) do

			s.gouttes = s.gouttes or {}
			local g = s.gouttes[p]
			if not g then
				local n = p - O
				n.z = 0
				n:Normalize()
				g = { p + n * 0.6, n, p + n * 0.6 - Vector(0, 0, 5) }
				s.gouttes[p] = g
			end
			render.DrawQuadEasy(g[1], g[2], 2.4, 10, t[4], 0)
			render.DrawSphere(g[3], 1.4, 6, 6, t[4])
		end
	end
end

local ANNEAU = {}
for k = 0, 23 do
	local a0, a1 = math.rad(k * 15), math.rad((k + 1) * 15)
	ANNEAU[k + 1] = {
		{ x = math.cos(a0) * 36, y = math.sin(a0) * 36 }, { x = math.cos(a1) * 36, y = math.sin(a1) * 36 },
		{ x = math.cos(a1) * 28, y = math.sin(a1) * 28 }, { x = math.cos(a0) * 28, y = math.sin(a0) * 28 },
	}
end
local A3D, AOUTIL = Angle(), Angle()
local VP, VD = Vector(), Vector()


local function dessinerPieces(s, car, now)
	local eye = EyePos()
	local pos = car:GetPos()
	for _, p in ipairs(s.pieces) do
		local def = p.i == AU.Echappement.i and AU.Echappement or AU.Pieces[p.i]
		if def then
			local w = AU.PlacePiece(pos, s.lacet, s.cadre, def.l)
			if not p.fait then
				VD:Set(eye) VD:Sub(w)
				A3D:SetUnpacked(0, math.deg(math.atan2(VD.y, VD.x)) + 90, 90)
				VD:Normalize()
				VP:Set(VD) VP:Mul(3) VP:Add(w)
				cam.Start3D2D(VP, A3D, 0.42)
					draw.NoTexture()
					surface.SetDrawColor(ORANGE)
					for _, q in ipairs(ANNEAU) do surface.DrawPoly(q) end
				cam.End3D2D()
				local o = AU.Outils[p.outil]
				local m = o and modele("outil_" .. o.id, E.Modele(M.outils[o.id]))
				if m then
					VP:Set(VD) VP:Mul(4) VP:Add(w) VP.z = VP.z - 3
					m:SetPos(VP)
					AOUTIL:SetUnpacked(0, (now * 50) % 360, 30)
					m:SetAngles(AOUTIL)
					m:SetModelScale(0.85, 0)
					m:DrawModel()
				end
			elseif p.fait_t and now - p.fait_t < 0.9 then
				render.SetMaterial(MAT.lueur)
				render.DrawSprite(w, 60 * (1 - (now - p.fait_t) / 0.9), 60 * (1 - (now - p.fait_t) / 0.9), BLANC)
			end
		end
	end
end

local SARCELLE = Color(34, 201, 190)
local FOND_ZONE = Color(15, 42, 51, 210)
local TRAIT = { {}, {}, {}, {} }

local function trait(x0, y0, x1, y1, e)
	local dx, dy = x1 - x0, y1 - y0
	local l = math.sqrt(dx * dx + dy * dy)
	local nx, ny = -dy / l * e, dx / l * e
	for sens = 1, 2 do
		TRAIT[1].x, TRAIT[1].y = x0 + nx, y0 + ny
		TRAIT[2].x, TRAIT[2].y = x1 + nx, y1 + ny
		TRAIT[3].x, TRAIT[3].y = x1 - nx, y1 - ny
		TRAIT[4].x, TRAIT[4].y = x0 - nx, y0 - ny
		surface.DrawPoly(TRAIT)
		nx, ny = -nx, -ny
	end
end




local function dessinerZones(s, car)
	local Z = s.zones
	if not Z then
		local L, av, ar, _, _, ce = AU.Cotes(s.cadre)
		local pos = car:GetPos()
		Z = {}
		for z = 1, 6 do
			Z[z] = AU.Monde(pos, s.lacet, (z <= 3 and -1 or 1) * (L + 9), ar + ((z - 1) % 3 + 0.5) * (av - ar) / 3, ce * 0.5)
		end
		s.zones = Z
	end
	local eye = EyePos()
	for z = 1, 6 do
		local w = Z[z]
		local finie, part
		if s.balayage == 1 then finie, part = s.sale[z] <= 0.001, 1 - s.sale[z] else finie, part = s.couches[z] >= 1.999, s.couches[z] / 2 end
		VD:Set(eye) VD:Sub(w)
		A3D:SetUnpacked(0, math.deg(math.atan2(VD.y, VD.x)) + 90, 90)
		cam.Start3D2D(w, A3D, 0.16)
			draw.NoTexture()
			surface.SetDrawColor(finie and SARCELLE or FOND_ZONE)
			for k = 1, 24 do surface.DrawPoly(ANNEAU[k]) end
			if finie then
				surface.SetDrawColor(BLANC)
				trait(-13, 1, -4, 10, 3.5)
				trait(-4, 10, 14, -10, 3.5)
			else
				surface.SetDrawColor((z == S.viseZone and (S.coule or 0) >= ALERTE) and ORANGE or JAUNE)
				for k = 1, floor(part * 24 + 0.5) do surface.DrawPoly(ANNEAU[k]) end
			end
		cam.End3D2D()
	end
end

local FA = Angle()

local function dessinerFiche(s, car)
	if s.fiche == "" or (s.depart > 0) then return end
	local pos = car:GetPos()
	if EyePos():DistToSqr(pos) > 900 * 900 then return end
	local _, av, _, _, toit = AU.Cotes(s.cadre)
	local p = AU.Monde(pos, s.lacet, 0, av * 0.18, toit + 16)
	FA:SetUnpacked(0, (EyePos() - p):Angle().y + 90, 90)
	cam.Start3D2D(p, FA, 0.06)
		surface.SetFont("KvnEnt.Auto.FicheT")
		local w = surface.GetTextSize(s.fiche)
		w = max(w, 300) + 56
		draw.RoundedBox(18, -w / 2, -58, w, 108, FOND_FICHE)
		draw.SimpleText("FICHE", "KvnEnt.Auto.Fiche", -w / 2 + 28, -30, JAUNE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(s.fiche, "KvnEnt.Auto.FicheT", -w / 2 + 28, 18, CREME, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end


local function dessinerEtiquettes(s)
	local eye = EyePos()
	for oid, p in pairs(s.pnj) do
		if p.etiquette ~= "" then
			local csm = objet(oid)
			if csm and not csm:GetNoDraw() and eye:DistToSqr(csm:GetPos()) < 700 * 700 then
				local pos = VP
				pos:Set(csm:GetPos())
				pos.z = pos.z + 82
				FA:SetUnpacked(0, math.deg(math.atan2(eye.y - pos.y, eye.x - pos.x)) + 90, 90)
				cam.Start3D2D(pos, FA, 0.05)
					surface.SetFont("KvnEnt.Auto.FicheT")
					local w = surface.GetTextSize(p.etiquette) + 44
					draw.RoundedBox(16, -w / 2, -24, w, 48, FOND_FICHE)
					draw.SimpleText(p.etiquette, "KvnEnt.Auto.FicheT", 0, 0, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				cam.End3D2D()
			end
		end
	end
end





local DISQUE
local MPOD, VPOD, APOD = Matrix(), Vector(), Angle()
local CIBLE = Vector()
local PROJ = {}

local function anneau(n, r0, r1, z, c0, c1)
	for k = 0, n - 1 do
		local a0, a1 = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n
		local p00, p01 = Vector(math.cos(a0) * r0, math.sin(a0) * r0, z), Vector(math.cos(a1) * r0, math.sin(a1) * r0, z)
		local p10, p11 = Vector(math.cos(a0) * r1, math.sin(a0) * r1, z), Vector(math.cos(a1) * r1, math.sin(a1) * r1, z)
		for _, t in ipairs({ { p00, c0, p10, c1, p11, c1 }, { p00, c0, p11, c1, p01, c0 }, { p00, c0, p11, c1, p10, c1 }, { p00, c0, p01, c0, p11, c1 } }) do
			for i = 1, 5, 2 do mesh.Position(t[i]) mesh.Color(t[i + 1][1], t[i + 1][2], t[i + 1][3], 255) mesh.AdvanceVertex() end
		end
	end
end
local function tranche(n, r, z0, z1, c)
	for k = 0, n - 1 do
		local a0, a1 = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n
		local b0, b1 = Vector(math.cos(a0) * r, math.sin(a0) * r, z0), Vector(math.cos(a1) * r, math.sin(a1) * r, z0)
		local h0, h1 = Vector(math.cos(a0) * r, math.sin(a0) * r, z1), Vector(math.cos(a1) * r, math.sin(a1) * r, z1)
		for _, t in ipairs({ { b0, b1, h1 }, { b0, h1, h0 }, { b0, h1, b1 }, { b0, h0, h1 } }) do
			for i = 1, 3 do mesh.Position(t[i]) mesh.Color(c[1], c[2], c[3], 255) mesh.AdvanceVertex() end
		end
	end
end
local function plateau()
	local n, R, H = 64, AU.PodiumR or 150, AU.PodiumH or 5
	local m = Mesh()
	mesh.Begin(m, MATERIAL_TRIANGLES, n * 20)
	anneau(n, 0, R - 8, H, { 66, 69, 74 }, { 44, 46, 50 })
	anneau(n, R - 8, R, H, { 168, 172, 178 }, { 120, 124, 130 })
	tranche(n, R, 0, H * 0.4, { 30, 32, 35 })
	tranche(n, R, H * 0.4, H * 0.6, { 34, 201, 190 })
	tranche(n, R, H * 0.6, H, { 30, 32, 35 })
	mesh.End()
	return m
end
local function podium(s, c)
	if s.podium or s.bache > 0 then
		if not DISQUE then DISQUE = plateau() end

		VPOD:SetUnpacked(c.x, c.y, c.z - (AU.PodiumH or 5) - 1)
		APOD:SetUnpacked(0, s.rot or 0, 0)
		MPOD:SetTranslation(VPOD)
		MPOD:SetAngles(APOD)
		render.SetColorMaterial()
		cam.PushModelMatrix(MPOD)
			DISQUE:Draw()
		cam.PopModelMatrix()
	end
	if s.projecteurs > 0 then
		CIBLE:SetUnpacked(c.x, c.y, c.z + 40)
		for k = 1, 2 do PROJ[k] = PROJ[k] or AU.Vitrine(CA.vitrine.projecteurs[k], 14) end
		render.SetMaterial(MAT.faisceau)
		for k = 1, 2 do
			if bit.band(s.projecteurs, k) ~= 0 then render.DrawBeam(PROJ[k], CIBLE, 90, 0, 1, BLANC_FAISCEAU) end
		end
		render.SetMaterial(MAT.lueur)
		for k = 1, 2 do
			if bit.band(s.projecteurs, k) ~= 0 then render.DrawSprite(PROJ[k], 48, 48, LUEUR_C) end
		end
	end
end


local function jet(s, now)
	local ply = LocalPlayer()
	if S.vise and IsValid(ply) then
		local ang = ply:EyeAngles()
		local main = ply:EyePos() + ang:Forward() * 18 + ang:Right() * 7 - ang:Up() * 9
		if s.balayage == 1 then
			render.SetMaterial(MAT.eau)
			render.DrawBeam(main, S.vise, 5, now * 3 % 1, now * 3 % 1 + 1, EAU_C)
		else
			local t = TEINTES[s.teinte]
			render.SetMaterial(MAT.nuage)
			local c = t and t[4] or BLANC
			for k = 1, 3 do
				local u = k / 3
				render.DrawSprite(LerpVector(u, main, S.vise), 4 + 12 * u, 4 + 12 * u, c)
			end
		end
	end
	if #S.mousse > 0 then
		render.SetMaterial(MAT.nuage)
		local t = TEINTES[s.teinte]
		for i = #S.mousse, 1, -1 do
			local m = S.mousse[i]
			local age = now - m.t
			if age > 0.6 then table.remove(S.mousse, i)
			else
				local r = m.r * (1 + age * 2)
				local c = s.balayage == 1 and MOUSSE_C or (t and t[4] or BLANC)
				render.DrawSprite(m.p, r, r, c)
			end
		end
	end
end

local derniere = -1
local function monde(profondeur, ciel, ciel3d)
	if profondeur or ciel or ciel3d or render.GetRenderTarget() ~= nil then return end
	local fn = FrameNumber()
	if fn == derniere then return end
	derniere = fn
	local s = S.s
	if not s then return end
	local now, ct = RealTime(), CurTime()
	local car = objet(s.oid)
	if car and not car:GetNoDraw() then
		if s.mode == 3 then podium(s, car:GetPos()) end
		dessinerVoiture(s, car, now, ct)
		if s.mode == 1 then
			dessinerPieces(s, car, now)
			if s.balayage > 0 and ct >= (s.arrivee or 0) + 4.2 then dessinerZones(s, car) end
			dessinerFiche(s, car)
		end
	elseif s.mode == 3 and s.projecteurs > 0 then
		S.centre = S.centre or AU.Vitrine(CA.vitrine.podium, (AU.PodiumH or 5) + 1)
		podium(s, S.centre)
	end
	jet(s, now)
	dessinerEtiquettes(s)
end



local BULLE_W = 420
local RB, RP = { 0, 0, 0, 0 }, Vector()

local function boiteRepere(k, W, Hh)
	local m = CM.cl and CM.cl.m
	local r = m and m.repere
	if not r then return nil end
	RP:SetUnpacked(r.pos.x, r.pos.y, r.pos.z + 47)
	local sc = RP:ToScreen()
	if not (sc.visible and sc.x >= 0 and sc.x <= W and sc.y >= 0 and sc.y <= Hh) then return nil end
	local e = r.vehicule and 1.3 or 1
	RB[1], RB[2], RB[3], RB[4] = sc.x - 90 * k, sc.y - 11 * k * e - 26 * k, 180 * k, 26 * k + 22 * k * e + 30 * k
	return RB
end

local ANCRE = Vector()
local function ancre(b, ply)
	if b.oid > 0 then

		local m = S.assis[b.oid]
		local csm = (IsValid(m) and not m:GetNoDraw()) and m or objet(b.oid)
		if csm and not csm:GetNoDraw() then
			ANCRE:Set(csm:GetPos())
			ANCRE.z = ANCRE.z + (csm == m and 66 or 92)
			return ANCRE, false
		end
	end
	local s = S.s
	if s and s.vehicule > 0 then
		local veh = Entity(s.vehicule)
		if IsValid(veh) then
			ANCRE:Set(veh:GetPos())
			ANCRE.z = ANCRE.z + 80
			return ANCRE, ply:InVehicle()
		end
	end
	return nil, true
end



local function bulles(W, Hh, now)
	local H = CM.HUD
	if not (H and H.Panneau and H.Pol) then return end
	local k = min(W / 1920, Hh / 1080)
	local ply = LocalPlayer()
	local y0 = nil
	for i = #S.bulles, 1, -1 do
		local b = S.bulles[i]
		local age = now - b.t
		if age > 3.6 then table.remove(S.bulles, i)
		else
			local a = Clamp(age / 0.2, 0, 1) * Clamp((3.6 - age) / 0.4, 0, 1)
			surface.SetFont(H.Pol.consigne2)
			local tw = surface.GetTextSize(b.texte)
			local w = min(BULLE_W * k, tw + 56 * k)
			local h = 46 * k
			local pos, cabine = ancre(b, ply)
			local x, y
			if pos and not cabine then
				local sc = pos:ToScreen()
				if sc.visible then x, y = sc.x - w / 2, sc.y - h end
			end
			if not x then x, y = W / 2 + 130 * k, Hh * 0.6 end
			x = Clamp(x, 400 * k, W - 360 * k - w)
			y = Clamp(y, 180 * k, Hh * 0.68)
			if y0 then y = min(y, y0 - h - 8 * k) end


			local rb = boiteRepere(k, W, Hh)
			if rb and x < rb[1] + rb[3] + 8 * k and x + w > rb[1] - 8 * k and y < rb[2] + rb[4] + 8 * k and y + h > rb[2] - 8 * k then
				y = rb[2] + rb[4] + 8 * k
				if y + h > Hh * 0.68 then y = rb[2] - h - 8 * k end
			end
			local L = CM.cl and CM.cl.L
			if L and L.zones and H.Ecarter then x, y = H.Ecarter(x, y, w, h, L.zones, W, Hh, 4 * k) end
			y0 = y
			H.Panneau(x, y, w, h, a, true)
			local acc = b.genre == 1 and H.K.sarcelle or (b.genre == 2 and H.K.corail or H.K.c66)
			surface.SetDrawColor(acc.r, acc.g, acc.b, 255 * a)
			surface.DrawRect(x + 14 * k, y + 13 * k, 4 * k, h - 26 * k)
			H.Texte(b.texte, H.Pol.consigne2, x + 30 * k, y + h / 2, H.K.c100, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
		end
	end
end

local function acheteurHud(W, Hh)
	local A = S.acheteur
	local H = CM.HUD
	if not (A and H and H.TexteMonde) then return end
	local ply = LocalPlayer()
	local sc = (A.pos + Vector(0, 0, 70)):ToScreen()
	local k = min(W / 1920, Hh / 1080)
	local d = IsValid(ply) and ply:GetPos():Distance(A.pos) or 0
	local x = Clamp(sc.visible and sc.x or W / 2, 400 * k, W - 400 * k)
	local y = Clamp(sc.visible and sc.y or 200 * k, 190 * k, Hh * 0.7)
	local m = floor(d / 39.37)
	if S.acheteurM ~= m then S.acheteurM, S.acheteurD = m, CM.Distance(d) end
	H.TexteMonde(A.texte, H.Pol.repere, H.Pol.repereO, x, y, H.K.mondeS, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1)
	H.TexteMonde(S.acheteurD, H.Pol.repereE, H.Pol.repereEO, x, y + 4 * k, H.K.mondeC, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
end

local ALERTES = { "Bouge le pistolet : ça va couler", "Zone finie : passe à une autre" }

local function alerteCoulure(W, Hh)
	local H = CM.HUD
	if not (H and H.Panneau and H.Pol) then return end
	local k = min(W / 1920, Hh / 1080)
	local texte = ALERTES[(S.trop or 0) > (S.tenu or 0) and 2 or 1]
	surface.SetFont(H.Pol.consigne2)
	local w, h = surface.GetTextSize(texte) + 56 * k, 52 * k
	local x, y = W / 2 - w / 2, Hh / 2 + 64 * k
	local L = CM.cl and CM.cl.L
	if L and L.zones and H.Ecarter then x, y = H.Ecarter(x, y, w, h, L.zones, W, Hh, 4 * k) end
	H.Panneau(x, y, w, h, 1, true)
	H.Texte(texte, H.Pol.consigne2, x + w / 2, y + 21 * k, H.K.c100, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1)
	local acc = H.K.corail
	surface.SetDrawColor(acc.r, acc.g, acc.b, 255)
	surface.DrawRect(x + 16 * k, y + h - 11 * k, (w - 32 * k) * Clamp(S.coule or 0, 0, 1), 4 * k)
end

local function hud()
	if CM.PleinEcran() then return end

	local moi = LocalPlayer()
	if IsValid(moi) and not moi:Alive() then return end
	local W, Hh = ScrW(), ScrH()
	local now = RealTime()
	if S.s and S.alerte then alerteCoulure(W, Hh) end
	if #S.bulles > 0 then bulles(W, Hh, now) end
	if S.acheteur then acheteurHud(W, Hh) end
	if not (S.s or #S.bulles > 0 or S.acheteur) then timer.Simple(0, AU.Rafraichir) end
end



local function noeuds(profondeur, ciel, ciel3d)
	if profondeur or ciel or ciel3d or render.GetRenderTarget() ~= nil then return end
	local eye = EyePos()
	render.SetColorMaterial()
	for veh in pairs(S.noeuds) do
		if not IsValid(veh) then S.noeuds[veh] = nil
		elseif eye:DistToSqr(veh:GetPos()) < 1500 * 1500 then
			local cle = veh.kvnAutoCle
			if cle == nil then
				cle = false
				for k, m in pairs(C.Vehicules and C.Vehicules.Modeles or {}) do if m.modele == veh:GetModel() then cle = k end end
				veh.kvnAutoCle = cle
			end
			local v = cle and AU.Voiture(cle)
			local L, av, ar, _, toit, ce = AU.Cotes(v and v.cadre)
			local p, a = veh:GetPos(), veh:GetAngles().y + 90
			local haut = toit + 1
			render.DrawBeam(AU.Monde(p, a, 0, av, ce * 0.7), AU.Monde(p, a, 0, av * 0.45, ce + 2), 7, 0, 1, ROUGE_NOEUD)
			render.DrawBeam(AU.Monde(p, a, 0, av * 0.45, ce + 2), AU.Monde(p, a, 0, 0, haut), 7, 0, 1, ROUGE_NOEUD)
			render.DrawBeam(AU.Monde(p, a, 0, 0, haut), AU.Monde(p, a, 0, ar * 0.6, ce + 2), 7, 0, 1, ROUGE_NOEUD)
			render.DrawBeam(AU.Monde(p, a, -L, 0, ce * 0.8), AU.Monde(p, a, 0, 0, haut), 7, 0, 1, ROUGE_NOEUD)
			render.DrawBeam(AU.Monde(p, a, 0, 0, haut), AU.Monde(p, a, L, 0, ce * 0.8), 7, 0, 1, ROUGE_NOEUD)
			local n = AU.Monde(p, a, 0, 0, haut + 3)
			render.DrawSphere(n, 4, 10, 10, ROUGE_NOEUD)
			render.DrawSphere(AU.Monde(p, a, -7, 0, haut + 6), 5, 10, 10, ROUGE_NOEUD)
			render.DrawSphere(AU.Monde(p, a, 7, 0, haut + 6), 5, 10, 10, ROUGE_NOEUD)
		end
	end
	if not next(S.noeuds) then hook.Remove("PostDrawOpaqueRenderables", "KvnEnt_AutoNoeud") end
end

hook.Add("EntityNetworkedVarChanged", "KvnEnt_AutoNoeud", function(ent, nom, _, nouveau)
	if nom ~= "kvn_auto_noeud" or not IsValid(ent) then return end
	S.noeuds[ent] = nouveau == true or nil
	if next(S.noeuds) then hook.Add("PostDrawOpaqueRenderables", "KvnEnt_AutoNoeud", noeuds)
	else hook.Remove("PostDrawOpaqueRenderables", "KvnEnt_AutoNoeud") end
end)



function AU.Rafraichir()
	local actif = S.s ~= nil or #S.bulles > 0 or S.acheteur ~= nil
	if actif then
		local H = CM.HUD
		if H and not H.polices then H.Polices() H.polices = true end
		if H and H.Images then H.Images() end
		hook.Add("Think", "KvnEnt_Auto", penser)
		hook.Add("PostDrawOpaqueRenderables", "KvnEnt_Auto", monde)
		hook.Add("HUDPaint", "KvnEnt_Auto", hud)
	else
		hook.Remove("Think", "KvnEnt_Auto")
		hook.Remove("PostDrawOpaqueRenderables", "KvnEnt_Auto")
		hook.Remove("HUDPaint", "KvnEnt_Auto")
		if S.sons.jet then S.sons.jet:Stop() S.sons.jet, S.sonNom = nil, nil end
		retirerModeles()
	end
end






surface.CreateFont("KvnEnt.Auto.Enseigne", { font = "Kaven Texte Fort", size = 96, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnEnt.Auto.EnseigneS", { font = "Kaven Texte Moyen", size = 46, weight = 400, antialias = true, extended = true })
local VENTE = AU.cl_vente or {}
AU.cl_vente = VENTE
local FOND_ENSEIGNE = Color(18, 22, 26, 238)
local TEAL = Color(34, 201, 190, 255)
local CREME_E = Color(244, 240, 230, 255)
local CREME_D = Color(244, 240, 230, 150)
local ANG_E = Angle()
local POS_E = Vector()
local VERRE = Color(186, 214, 228, 38)
local JOINT = Color(226, 240, 246, 70)
local BORD = Color(226, 240, 246, 46)
local REFLET = Color(255, 255, 255, 20)
local OUEST_EST = Vector()


local function deFace(pos, lecteur)
	local r = math.rad(lecteur)
	return (EyePos().x - pos.x) * math.cos(r) + (EyePos().y - pos.y) * math.sin(r) > 0
end


local function nomCentre(nom, y, largeur)
	surface.SetFont("KvnEnt.Auto.Enseigne")
	local police = surface.GetTextSize(nom) > largeur and "KvnEnt.Auto.EnseigneS" or "KvnEnt.Auto.Enseigne"
	draw.SimpleText(nom, police, 0, y, CREME_E, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function enseigne(profondeur, ciel)
	if profondeur or ciel or render.GetRenderTarget() ~= nil then return end
	local B = VENTE.B
	if not B then return end
	local nom = VENTE.nom ~= "" and VENTE.nom or "Concession"
	if deFace(POS_E, VENTE.lecteur) then
		cam.Start3D2D(POS_E, ANG_E, 0.1)
			local w, h = 1700, 420
			draw.RoundedBox(24, -w / 2, -h / 2, w, h, FOND_ENSEIGNE)
			surface.SetDrawColor(TEAL)
			surface.DrawRect(-w / 2, h / 2 - 14, w, 14)
			local logo = VENTE.logo
			local x0 = -w / 2 + 70
			if logo then
				surface.SetMaterial(logo)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRect(x0, -140, 280, 280)
				x0 = x0 + 330
			end
			surface.SetFont("KvnEnt.Auto.Enseigne")
			local police = surface.GetTextSize(nom) > (w / 2 - x0 - 60) and "KvnEnt.Auto.EnseigneS" or "KvnEnt.Auto.Enseigne"
			draw.SimpleText(nom, police, x0, -30, CREME_E, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("Bureau des ventes", "KvnEnt.Auto.EnseigneS", x0 + 4, 70, CREME_D, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end

	for _, l in ipairs(AU.LettragesAtelier or {}) do
		if deFace(l.pos, l.lecteur) then
			cam.Start3D2D(l.pos, l.ang, l.echelle)
				if l.id == "mur" and VENTE.logo then
					surface.SetMaterial(VENTE.logo)
					surface.SetDrawColor(255, 255, 255, 255)
					surface.DrawTexturedRect(-130, -400, 260, 260)
				end
				nomCentre(nom, -40, l.id == "mur" and 1900 or 1100)
				surface.SetDrawColor(TEAL)
				surface.DrawRect(-260, 22, 520, 8)
				draw.SimpleText(l.sous_titre or "", "KvnEnt.Auto.EnseigneS", 0, 70, CREME_D, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
end


local function vitrine(profondeur, ciel)
	if profondeur or ciel or render.GetRenderTarget() ~= nil then return end
	render.SetColorMaterial()
	for _, v in ipairs(AU.VitresAtelier or {}) do
		local n = v.normale
		render.DrawQuadEasy(v.centre, n, v.largeur, v.hauteur, VERRE, 0)
		render.DrawQuadEasy(v.centre, -n, v.largeur, v.hauteur, VERRE, 0)
		for _, j in ipairs(v.joints or {}) do
			OUEST_EST:Set(v.centre)
			if n.x ~= 0 then OUEST_EST.y = j else OUEST_EST.x = j end
			render.DrawQuadEasy(OUEST_EST, n, 1.2, v.hauteur, JOINT, 0)
			render.DrawQuadEasy(OUEST_EST, -n, 1.2, v.hauteur, JOINT, 0)
		end
		OUEST_EST:Set(v.centre)
		OUEST_EST.z = v.centre.z + v.hauteur / 2 - 1
		render.DrawQuadEasy(OUEST_EST, n, v.largeur, 2, BORD, 0)
		render.DrawQuadEasy(OUEST_EST, -n, v.largeur, 2, BORD, 0)

		local axe = n.x ~= 0 and "y" or "x"
		local bornes = { v.centre[axe] - v.largeur / 2 }
		for _, j in ipairs(v.joints or {}) do bornes[#bornes + 1] = j end
		bornes[#bornes + 1] = v.centre[axe] + v.largeur / 2
		table.sort(bornes)
		for k = 1, #bornes - 1 do
			OUEST_EST:Set(v.centre)
			OUEST_EST[axe] = (bornes[k] + bornes[k + 1]) / 2
			render.DrawQuadEasy(OUEST_EST, n, 7, 64, REFLET, 28)
			render.DrawQuadEasy(OUEST_EST, -n, 7, 64, REFLET, -28)
		end
	end
end

local CHAUD, FROID = { 255, 196, 132 }, { 214, 228, 255 }
local function lumiere(i, pos, b, taille, teinte)
	local dl = DynamicLight(53130 + i)
	if dl then
		teinte = teinte or CHAUD
		dl.pos, dl.r, dl.g, dl.b, dl.brightness = pos, teinte[1], teinte[2], teinte[3], b
		dl.decay, dl.size, dl.dietime = 0, taille, CurTime() + 1.3
	end
end

local ATELIER_L = { { Vector(-8384, 8202, 330), 0.9, 900 }, { Vector(-8560, 8600, 168), 1.1, 300 }, { Vector(-8250, 8600, 168), 1.1, 300 } }

local function ronde()
	local IC = E.InstanceClient
	local dans = IC and IC.dans and IC.type == "auto"
	local B = dans and (VENTE.B or AU.BureauVentes and AU.BureauVentes())
	local proche = B and EyePos():DistToSqr(B.patron) < 1400 * 1400
	if proche then
		if not VENTE.B then

			local a = B.lacet_patron or 90
			local ang = AU.AngleAffiche(a)
			ANG_E:SetUnpacked(ang.p, ang.y, ang.r)
			local d = Angle(0, a, 0):Forward()
			POS_E:Set(B.enseigne)
			POS_E:Add(d * 1.5)
			for _, l in ipairs(AU.LettragesAtelier or {}) do l.ang = AU.AngleAffiche(l.lecteur) end
			for _, m in ipairs(B.meubles) do if m.id == "lampadaire" then VENTE.lampadaire = m.pos + Vector(0, 0, 66) end end
			VENTE.lecteur = a
			VENTE.B = B
		end



		local KL, nom, id = E.Logo, nil, 0
		if IC.patron and istable(E.Moi) then
			nom, id = E.Moi.nom, tonumber(E.Moi.id) or 0
		else
			for _, b in ipairs(ents.FindByClass("kvn_ent_bureau")) do
				if IsValid(b) and b.GetNomEntreprise and b:GetNomEntreprise() ~= "" then
					nom, id = b:GetNomEntreprise(), b.GetIdEntreprise and b:GetIdEntreprise() or 0
					break
				end
			end
			nom = nom or (IC.nom ~= "" and IC.nom or nil)
		end
		VENTE.nom = isstring(nom) and nom or ""
		VENTE.logo = id > 0 and KL and KL.DeEntreprise and KL.DeEntreprise(id) or nil
		lumiere(1, B.lampe, 1.6, 260)
		if VENTE.lampadaire then lumiere(2, VENTE.lampadaire, 1.2, 300) end
		if not VENTE.actif then
			VENTE.actif = true
			hook.Add("PostDrawOpaqueRenderables", "KvnEnt_AutoVente", enseigne)
			hook.Add("PostDrawTranslucentRenderables", "KvnEnt_AutoVitrine", vitrine)
		end
	elseif VENTE.actif then
		VENTE.actif = false
		hook.Remove("PostDrawOpaqueRenderables", "KvnEnt_AutoVente")
		hook.Remove("PostDrawTranslucentRenderables", "KvnEnt_AutoVitrine")
	end

	local SA = dans and C.Auto.salle_atelier
	local o = SA and EyePos()
	if o and o.x > SA.x0 - 200 and o.x < SA.x1 + 200 and o.y > SA.y0 - 200 and o.y < SA.y1 + 200 then


		local Inst = E.Instances
		local module = Inst and Inst.ModuleInterieurs and Inst.ModuleInterieurs()
		for k, l in ipairs(ATELIER_L) do
			if not (module and k == 1) then lumiere(2 + k, l[1], l[2], l[3], FROID) end
		end
	end
end
timer.Create("KvnEnt_AutoVente", 1, 0, function()
	local ok, err = pcall(ronde)
	if not ok then ErrorNoHalt("[Entreprises] automobile, coin de vente : " .. tostring(err) .. "\n") end
end)


net.Receive(AU.NET, function()
	local op = net.ReadUInt(3)
	local f = LECTEURS[op]
	if f then f() end
	AU.Rafraichir()
end)

