-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/cl_gestes.lua












local S = KvnSerflex
local V = "ValveBiped.Bip01_"
local MODELE = "models/kaven/serflex/mains_v4.mdl"
local OBJETS = { rouleau = 0, bande = 1, foulard = 2, cutter = 3, anneau = 4, sangle = 5, pan = 6 }
local PORTEE2 = 1600 * 1600
local lisse = S.Lisse

S.Fait = S.Fait or {}
S.Subit = S.Subit or {}


function S.Temps(g)
	if g.annule then return g.ta - (CurTime() - g.annule) * 3.2 end
	return CurTime() - g.t0
end



local function modele(chemin)
	local e = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return nil end
	e:SetNoDraw(true)
	return e
end
S.Modele = modele

local function sequence(e, nom)
	e.KvnSeq = e.KvnSeq or {}
	local s = e.KvnSeq[nom]
	if s == nil then
		s = e:LookupSequence(nom) or -1
		e.KvnSeq[nom] = s
	end
	return s
end


local function suite(g)
	if g.face and S.Vues[g.nom .. "_face"] then return g.nom .. "_face" end
	if g.nom == "saisir" and g.enMain then return "saisir_s" end
	return g.nom
end
S.Suite = suite


local function jouer(e, nom, t, boucle)
	local d = S.Vues[nom]
	local s = sequence(e, nom)
	if s < 0 or not d then return false end
	if e:GetSequence() ~= s then e:ResetSequence(s) end
	e:SetPlaybackRate(0)
	e:SetCycle(boucle and (t % d.duree) / d.duree or math.Clamp(t / d.duree, 0, 0.9999))
	for objet, i in pairs(OBJETS) do
		local q, vu = d[objet], 0
		for k = 1, q and #q or 0, 2 do if t >= q[k] and t <= q[k + 1] then vu = 1 end end
		e:SetBodygroup(i, vu)
	end
	return true
end



local function coup(t, a, l)
	local x = (t - a) / l
	if x <= 0 or x > 12 then return 0 end
	return x * math.exp(1 - x)
end


local REACTIONS = {
	ligoter = function(t)

		local prise, k = lisse(t, 0.24, 0.40) * (1 - lisse(t, 0.56, 0.80)), 0
		for i, a in ipairs(S.Gestes.ligoter.tractions) do k = k + coup(t, a[1] + 0.02, 0.07) * (1.25 - i * 0.15) end
		return { -2.2 * prise - 3.6 * k, 7 * prise - 2 * k, 2.5 * prise }, { -3 * k, 14 * prise * (1 - 0.4 * prise), 0 }
	end,
	ligoter_fin = function(t) return { 7 * coup(t, 0.22, 0.10), 0, 0 }, { -6 * coup(t, 0.22, 0.09), 0, 0 } end,
	ruban = function(t, f)
		local non = lisse(t, 0.84, 0.94) * (1 - lisse(t, 1.10, 1.45))
		local k = coup(t, f and 0.69 or 0.77, 0.11)
		return { (f and -3 or -5) * k, 0, 0 }, { (f and -9 or -13) * k, math.sin((t - 0.84) * 21) * 8 * non, 0 }
	end,
	ruban_retirer = function(t) return { 0, (-4) * coup(t, 0.43, 0.10), 0 }, { -4 * coup(t, 0.43, 0.08), -18 * coup(t, 0.43, 0.10), 7 * coup(t, 0.43, 0.10) } end,
	foulard = function(t, f)
		local n = coup(t, f and 1.18 or 1.17, 0.06) + coup(t, f and 1.36 or 1.39, 0.06) * 1.2
		local k = coup(t, f and 0.70 or 0.77, 0.11)
		return { (f and -2.5 or 2) * -n * (f and -1 or 1) - 4 * k, 0, 0 }, { (f and -7 or -12) * k + (f and 4 or -7) * n, math.sin((t - 0.86) * 13) * 5 * lisse(t, 0.86, 0.96) * (1 - lisse(t, 1.10, 1.30)), 0 }
	end,
	foulard_retirer = function(t) return { 0, 0, 0 }, { -9 * coup(t, 0.39, 0.10) + 6 * lisse(t, 0.60, 0.72) * (1 - lisse(t, 0.72, 0.90)), math.sin((t - 0.55) * 14) * 6 * lisse(t, 0.55, 0.65) * (1 - lisse(t, 0.75, 0.92)), 0 } end,
	cutter = function(t) return { -2.5 * coup(t, 0.64, 0.07) + 3 * coup(t, 0.76, 0.09), 0, 0 }, { 3 * coup(t, 0.76, 0.1), 10 * lisse(t, 0.35, 0.55) * (1 - lisse(t, 0.78, 1.1)), 0 } end,
	saisir = function(t) return { -5 * coup(t, 0.34, 0.11), 9 * coup(t, 0.34, 0.12), 2 * coup(t, 0.34, 0.1) }, { 5 * coup(t, 0.34, 0.10), -6 * coup(t, 0.34, 0.1), 0 } end,
	accrocher = function(t) return { 3 * coup(t, 0.44, 0.07) + 2.5 * coup(t, 0.83, 0.08), 0, 2 * coup(t, 0.83, 0.08) }, { 0, 12 * lisse(t, 0.3, 0.45) * (1 - lisse(t, 0.9, 1.15)), 0 } end,
	pousser = function(t) return { 24 * lisse(t, 0.22, 0.46), 0, 0 }, { 18 * lisse(t, 0.20, 0.40), 0, 0 } end,
	palper = function(t) return { 0.8 * math.sin(t * 22) * lisse(t, 0.2, 0.3) * (1 - lisse(t, 0.8, 1)), 2.5 * math.sin(t * 13) * lisse(t, 0.2, 0.35) * (1 - lisse(t, 0.8, 1.05)), 0 }, { 5 * lisse(t, 0.2, 0.4) * (1 - lisse(t, 0.9, 1.2)), 0, 0 } end,
	voler = function(t) return { 1.5 * coup(t, 0.24, 0.1), -6 * coup(t, 0.60, 0.11), -2 * coup(t, 0.60, 0.1) }, { 3 * lisse(t, 0.2, 0.4) * (1 - lisse(t, 0.7, 1)), -14 * lisse(t, 0.3, 0.5) * (1 - lisse(t, 0.75, 1.05)), 0 } end,
	defaire = function(t) return { 1.2 * math.sin(t * 7.8), 1.2 * math.sin(t * 7.8 + 1), 0 }, { 2, 8 * math.sin(t * 1.1), 0 } end,
	secouer = function(t)
		local k = lisse(t, 0, 0.06) * (1 - lisse(t, 0.3, 0.6))
		return { 4 * k, math.sin(t * 34) * 6 * k, math.sin(t * 27) * 3 * k }, { 6 * k, math.sin(t * 34 + 1) * 5 * k, 0 }
	end,
}


local function repos(p, e)
	local id = p:UserID()
	local t = CurTime() + id * 1.73
	local x = t % 7.3
	local k = x < 0.6 and lisse(x, 0, 0.08) * (1 - lisse(x, 0.35, 0.6)) or 0
	local force = { 0.9 * k, math.sin(x * 38) * 0.75 * k, math.sin(x * 31) * 0.6 * k }
	local tete = e.yeux and { -2, 9 * math.sin(t * 0.62) + 4 * math.sin(t * 1.31), 0 } or { 3 * k, math.sin(x * 20) * 3 * k, 0 }
	return { { 0.7 * math.sin(t * 1.9) + 2.5 * k, math.sin(x * 30) * 2.2 * k, 0 }, tete }, force
end



local COTES = { "L", "R" }
local function tierce(p, g, t)
	local d = S.Gestes[g.nom]
	if not IsValid(g.ent) then g.ent = modele(MODELE) end
	local e = g.ent
	if not e then return nil end
	local pos, ang = S.Scene(p, g)
	if not pos then return nil end
	e:SetPos(pos)
	e:SetAngles(ang)
	if not jouer(e, suite(g), t, d.boucle) then return nil end
	e:InvalidateBoneCache()
	e:SetupBones()
	local r = { w = g.nom == "ligoter_fin" and 1 or lisse(t, 0, 0.16) }
	if g.arret then r.w = math.Clamp(1 - (CurTime() - g.arret) / 0.18, 0, 1)
	elseif g.annule then r.w = lisse(t, 0, 0.2)
	elseif not d.boucle and g.nom ~= "ligoter" then r.w = r.w * (1 - lisse(t, d.duree - 0.22, d.duree)) end
	local epaules, loin = p:EyePos() - Vector(0, 0, 9), 0
	for _, c in ipairs(COTES) do
		e.KvnOs = e.KvnOs or {}
		local o = e.KvnOs[c]
		if not o then
			o = { u = e:LookupBone(V .. c .. "_UpperArm"), f = e:LookupBone(V .. c .. "_Forearm"), h = e:LookupBone(V .. c .. "_Hand"), d = {} }
			for k = 0, 4 do o.d[k] = { e:LookupBone(V .. c .. "_Finger" .. k), e:LookupBone(V .. c .. "_Finger" .. k .. "1"), e:LookupBone(V .. c .. "_Finger" .. k .. "2") } end
			e.KvnOs[c] = o
		end
		local mu, mf, mh = e:GetBoneMatrix(o.u), e:GetBoneMatrix(o.f), e:GetBoneMatrix(o.h)
		if not (mu and mf and mh) then return nil end
		local ah = mh:GetAngles()
		local m = { pos = mh:GetTranslation(), vers = ah:Forward(), paume = ah:Right(), doigts = {} }
		m.coude = mf:GetTranslation() - (mu:GetTranslation() + m.pos) * 0.5
		for k = 0, 4 do
			local parent, l = mh, {}
			for j = 1, 3 do
				local q = o.d[k][j] and e:GetBoneMatrix(o.d[k][j])
				if not q then break end
				l[j] = (parent:GetInverseTR() * q):GetAngles()
				parent = q
			end
			m.doigts[k] = l
		end
		if not d.main or d.main == c or g.enMain then
			r[c] = m
			loin = math.max(loin, m.pos:Distance(epaules))
		end
	end

	local devant = Angle(0, ang.y, 0):Forward()
	local bas = math.Clamp((epaules.z - pos.z) / 10, 0, 1)
	r.pas = devant * math.Clamp((loin - 22) * 0.75, 0, 9)
	r.penche = math.Clamp((loin - 22) * 2.4, 0, 18 + 14 * bas)
	return r
end



local function ranger(g)
	if IsValid(g.ent) then g.ent:Remove() end
	if IsValid(g.serflex) then g.serflex:Remove() end
end


local function cacherArme(g, p, oui)
	local w = g.armeCachee
	if IsValid(w) and (not oui or w ~= p:GetActiveWeapon()) then
		w:SetNoDraw(false)
		g.armeCachee = nil
	end
	if not oui then return end
	w = p:GetActiveWeapon()
	if IsValid(w) and w:GetClass() ~= S.Arme and not w:GetNoDraw() then
		w:SetNoDraw(true)
		g.armeCachee = w
	end
end

local function finir(id, g)
	cacherArme(g, nil, false)
	ranger(g)
	if S.Fait[id] == g then S.Fait[id] = nil end
	for o, q in pairs(S.Subit) do if q == g then S.Subit[o] = nil end end
	local e = S.Corps[id]
	if e then e.geste = nil end
end

local function commencer(g)
	if g.par then
		local avant = S.Fait[g.par]
		if avant then finir(g.par, avant) end
		S.Fait[g.par] = g
	end
	if g.o then S.Subit[g.o] = g end
	local w = IsValid(g.qui) and g.qui:GetActiveWeapon()
	g.enMain = IsValid(w) and w:GetClass() == S.Arme
	if g.par and g.qui == LocalPlayer() and S.Gestes[g.nom].cible then S.CadreActif() end
	if S.CorpsActif then S.CorpsActif() end
	return g
end


function S.GesteRecu(id, par, o, t0, duree, mur, normale, face)
	if id == 0 then
		local g = S.Fait[par]
		if g and not g.arret then g.arret = CurTime() end
		return
	end
	local d = S.GesteParId[id]
	if not d then return end
	local t = math.max(t0, CurTime() - 0.12)
	commencer({ nom = d.nom, t0 = t, fin = t + duree, par = not d.seul and par or nil, o = o > 0 and o or nil,
		autre = o > 0 and Player(o) or NULL, qui = par > 0 and Player(par) or NULL, mur = mur, normale = normale, face = face })
end


local function surveiller()
	for _, p in ipairs(player.GetAll()) do
		local w = p:GetActiveWeapon()
		local id = p:UserID()
		local g = S.Fait[id]
		local o = IsValid(w) and w:GetClass() == S.Arme and w.GetCible and w:GetCible() or NULL
		if IsValid(o) then
			if not (g and g.nom == "ligoter" and not g.annule) then
				local t = math.max(w:GetDebut(), CurTime() - 0.12)
				commencer({ nom = "ligoter", t0 = t, fin = t + 30, par = id, o = o:UserID(), autre = o, qui = p })
			end
		elseif g and g.nom == "ligoter" and not g.annule then
			local t = S.Temps(g)
			if IsValid(g.autre) and (S.De(g.autre) or t >= S.Gestes.ligoter.duree - 0.1) then
				commencer({ nom = "ligoter_fin", t0 = CurTime(), fin = CurTime() + S.Gestes.ligoter_fin.duree, par = id, o = g.o, autre = g.autre, qui = p })
			else
				g.annule, g.ta = CurTime(), math.min(t, S.Gestes.ligoter.duree)
			end
		end
	end
end

local function sons(g, d, t)
	if not d.sons or g.annule or g.arret then return end
	local tour = d.boucle and math.floor(t / d.duree) or 0
	local x = d.boucle and t % d.duree or t
	if g.tour ~= tour then g.tour, g.son = tour, 1 end
	local s = d.sons[g.son]
	while s and x >= s[1] do
		g.son = g.son + 1
		if x - s[1] < 0.25 then
			local de = d.cible ~= "mur" and IsValid(g.autre) and g.autre or g.qui
			local son = S.Son[s[2]]
			if istable(son) then son = son[math.random(#son)] end
			if son and IsValid(de) then de:EmitSound(son, 64, math.random(96, 104), s[3] or 0.8, CHAN_STATIC) end
		end
		s = d.sons[g.son]
	end
end

local function premiere(p) return p == LocalPlayer() and not p:ShouldDrawLocalPlayer() end


local function otage(id, p, dt)
	local etat, g = S.Lies[id], S.Subit[id]
	local actif = g and not g.arret
	local voulu, vite = 0, 2.4
	if etat then voulu, vite = 1, 5
	elseif actif and g.nom == "ligoter" then voulu, vite = lisse(S.Temps(g), 0.12, 0.60) * 0.97, 60
	elseif actif and g.nom == "ligoter_fin" then voulu, vite = 1, 60 end
	local e = S.Corps[id]
	if not e and voulu == 0 and not actif then return end
	e = S.CorpsDe(p)
	local m = S.MesuresLues[string.lower(p:GetModel() or "")]
	e.dos = m and m.dos or nil
	e.w = math.Approach(e.w or 0, voulu, dt * vite)

	e.wg, e.wd = nil, nil
	if actif and not etat and g.nom == "ligoter" then
		local t = S.Temps(g)
		e.wg, e.wd = lisse(t, S.Gestes.ligoter.bras[1], S.Gestes.ligoter.bras[2]), lisse(t, S.Gestes.ligoter.bras[3], S.Gestes.ligoter.bras[4])
		e.w = math.max(e.wg, e.wd)
	end
	if etat then e.lie = true
	elseif e.lie then
		e.lie = nil
		e.frotteT = CurTime() + 0.12
	end
	local f
	if e.frotteT and voulu == 0 then
		local t = CurTime() - e.frotteT
		if t > 1.15 or not p:Alive() or p:InVehicle() then e.frotteT = nil
		elseif t > 0 and e.w <= 0.003 then f = { t = t, w = lisse(t, 0.25, 0.5) * (1 - lisse(t, 0.85, 1.15)) * 0.92 } end
	end
	e.frotte = f
	e.force, e.reaction = nil, nil
	local r = actif and REACTIONS[g.nom]
	if r then
		local t = math.max(S.Temps(g), 0)
		local b, h = r(t, g.face)
		e.reaction = { buste = b, tete = h }
		if g.nom == "secouer" then
			local k = lisse(t, 0, 0.06) * (1 - lisse(t, 0.3, 0.6))
			e.force = { 1.6 * k, math.sin(t * 40) * 1.3 * k, math.sin(t * 33) * k }
		end
	elseif etat then
		local q, force = repos(p, etat)
		e.reaction, e.force = { buste = q[1], tete = q[2] }, force
	end
end

local lu = 0
local function animer()
	local t = RealTime()
	if t - lu > 0.04 then
		lu = t
		surveiller()
	end
	if next(S.Fait) == nil and next(S.Subit) == nil and next(S.Corps) == nil and next(S.Lies) == nil then
		if S.Actif then
			S.Actif = nil
			S.CorpsActif()
		end
		return
	end
	S.Actif = true
	local dt = FrameTime()
	local vue = EyePos()
	for id, g in pairs(S.Fait) do
		local p = Player(id)
		local d = S.Gestes[g.nom]
		local x = S.Temps(g)
		if not IsValid(p) or not p:Alive() or (g.arret and CurTime() - g.arret > 0.18) or (g.annule and x <= 0) or (not g.annule and CurTime() > g.fin) then
			finir(id, g)
		else
			sons(g, d, x)
			if not premiere(p) and not p:IsDormant() and p:GetPos():DistToSqr(vue) < PORTEE2 then
				S.CorpsDe(p).geste = tierce(p, g, math.max(x, 0))
				cacherArme(g, p, g.nom ~= "ligoter" and g.nom ~= "ligoter_fin")
			else
				cacherArme(g, p, false)
				if S.Corps[id] then S.Corps[id].geste = nil end
			end
		end
	end
	for id, g in pairs(S.Subit) do
		if not IsValid(g.autre) or (g.arret and CurTime() - g.arret > 0.18) or (not g.annule and CurTime() > g.fin) or (g.annule and S.Temps(g) <= 0) then S.Subit[id] = nil end
		if not g.par then sons(g, S.Gestes[g.nom], S.Temps(g)) end
	end
	local vus = {}
	for _, l in ipairs({ S.Lies, S.Subit, S.Corps }) do
		for id in pairs(l) do
			if not vus[id] then
				vus[id] = true
				local p = Player(id)
				if IsValid(p) then otage(id, p, dt) end
			end
		end
	end
	for id, e in pairs(S.Corps) do

		if IsValid(e.ent) then
			local pris = e.geste ~= nil or (e.w or 0) > 0.02 or e.frotte ~= nil
			if pris then e.ent.ARC9_HoldingProp, e.arc9 = e.ent, true
			elseif e.arc9 then e.ent.ARC9_HoldingProp, e.arc9 = nil, nil end
		end
		if not IsValid(e.ent) or (not S.Lies[id] and not S.Subit[id] and not S.Fait[id] and not e.geste and not e.frotteT and (e.w or 0) <= 0.003) then S.CorpsRange(id) end
	end
end
hook.Add("Think", "KvnSerflex_Gestes", function()
	local ok, err = pcall(animer)
	if not ok and not S.GestesErreur then
		S.GestesErreur = true
		ErrorNoHalt("[Kaven Serflex] gestes : " .. tostring(err) .. "\n")
	end
end)



local M = S.Moi or {}
S.Moi = M
local CHAMP = math.tan(math.rad(38)) / (16 / 9)
local ECHELLE = 0.85


local function mains(p)
	local h = p.GetHands and p:GetHands()
	local chemin, peau, corps
	if IsValid(h) then chemin, peau = h:GetModel(), h:GetSkin() end
	if not chemin or chemin == "" then
		local t = player_manager.TranslatePlayerHands(player_manager.TranslateToPlayerModelName(p:GetModel()))
		if istable(t) then chemin, peau, corps = t.model, t.skin, t.body end
	end
	if not chemin or chemin == "" then return nil end
	if not IsValid(M.mains) or M.chemin ~= chemin then
		if IsValid(M.mains) then M.mains:Remove() end
		M.mains, M.chemin = modele(chemin), chemin
		if not IsValid(M.mains) then return nil end
		M.mains:SetParent(M.bras)
		M.mains:AddEffects(EF_BONEMERGE)
		M.mains.GetPlayerColor = function() local q = LocalPlayer() return IsValid(q) and q:GetPlayerColor() or Vector(1, 1, 1) end
		M.habit = 0
	end
	if RealTime() > (M.habit or 0) then
		M.habit = RealTime() + 1
		M.mains:SetSkin(peau or 0)
		if IsValid(h) then
			for i = 0, (h:GetNumBodyGroups() or 1) - 1 do M.mains:SetBodygroup(i, h:GetBodygroup(i)) end
			for i = 0, #(h:GetMaterials() or {}) - 1 do M.mains:SetSubMaterial(i, h:GetSubMaterial(i)) end
			M.mains:SetColor(h:GetColor())
		elseif isstring(corps) then M.mains:SetBodyGroups(corps) end
	end
	return M.mains
end


local ATTENTE, TOURS = S.Vues.attente.duree, 3
local function maintenant(p)
	if not p:Alive() or p:InVehicle() or S.De(p) then M.depuis = nil return end
	local g = S.Fait[p:UserID()]
	if g and not g.arret then
		local n = suite(g)
		M.depuis = n == "saisir_s" and CurTime() - S.Vues.sortir.duree or nil
		return n, math.max(S.Temps(g), 0), g
	end
	local w = p:GetActiveWeapon()
	if not (IsValid(w) and w:GetClass() == S.Arme) then M.depuis = nil return end
	M.depuis = M.depuis or CurTime()
	local t = CurTime() - M.depuis
	local s = S.Vues.sortir.duree
	if t < s then return "sortir", t end

	t = (t - s) % (ATTENTE * TOURS + S.Vues.manie.duree)
	if t >= ATTENTE * TOURS then return "manie", t - ATTENTE * TOURS end
	return "attente", t
end


local function balancer(ou, pos, oeil, a, dt)
	local d = pos - oeil
	local x, y, z = d:Dot(a:Forward()), d:Dot(a:Right()), d:Dot(a:Up())
	local b = ou.balance
	if not b or dt > 0.1 then
		ou.balance = { x = x, y = y, z = z, p = 0, r = 0, vp = 0, vr = 0, a = a.p, l = a.y }
		return 0, 0
	end
	local lat = (y - b.y) / dt + math.AngleDifference(b.l, a.y) / dt * 0.12
	local haut = (z - b.z) / dt + (x - b.x) / dt * 0.6 + math.AngleDifference(a.p, b.a) / dt * 0.10
	b.x, b.y, b.z, b.a, b.l = x, y, z, a.p, a.y
	local n = math.Clamp(math.ceil(dt / 0.008), 1, 12)
	local h = dt / n
	for _ = 1, n do
		b.vr = b.vr + (-lat * 34 - b.r * 210 - b.vr * 11) * h
		b.vp = b.vp + (-haut * 30 - b.p * 210 - b.vp * 11) * h
		b.r, b.p = math.Clamp(b.r + b.vr * h, -26, 26), math.Clamp(b.p + b.vp * h, -24, 24)
	end
	return b.p, b.r
end




local FACES = { [0] = Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local function doux(v) return v / (1 + v * 0.35) end
local function lumiere(pos, part, gain, gb, releve)
	render.SuppressEngineLighting(true)
	for i = 0, 5 do
		local l = releve and releve[i] or render.ComputeLighting(pos, FACES[i])
		local g = l.x * 0.30 + l.y * 0.59 + l.z * 0.11
		g = math.Clamp(g, 0.05, 1.1)
		render.SetModelLighting(i, doux((l.x + (g - l.x) * part) * gain * (2 - gb)), doux((l.y + (g - l.y) * part) * gain * gb), doux((l.z + (g - l.z) * part) * gain * gb))
	end
end
S.Lumiere = lumiere



local function clarte(p, oeil, dt)
	local t = RealTime()
	local c = M.clarte
	if not c or t - c.t > 0.1 then
		local neuf = not c or t - c.t > 1
		c = c or {}
		c.t = t
		local taille = p:WorldSpaceCenter()
		for i = 0, 5 do
			local a, b = render.ComputeLighting(oeil, FACES[i]), render.ComputeLighting(taille, FACES[i])
			c[i + 10] = Vector(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z))
			if neuf then c[i] = c[i + 10] end
		end
		M.clarte = c
	end
	local k = math.min(dt * 8, 1)
	for i = 0, 5 do c[i] = LerpVector(k, c[i], c[i + 10]) end
	return c
end


local function dessinerVole(e, jour)
	if M.volee ~= M.vole or (M.volSur ~= nil and M.volSur ~= e) then
		if IsValid(M.vol) then M.vol:Remove() end
		M.vol, M.volee, M.volSur = nil, M.vole, nil
		local w = weapons.GetStored(M.vole or "")
		local chemin = w and w.WorldModel
		if isstring(chemin) and chemin ~= "" and file.Exists(chemin, "GAME") then
			M.vol = modele(chemin)

			if IsValid(M.vol) and not M.vol:LookupBone(V .. "R_Hand") then M.vol:Remove() M.vol = nil end
			if IsValid(M.vol) then
				M.vol:SetParent(e)
				M.vol:AddEffects(EF_BONEMERGE)
				M.volSur = e
			end
		end
	end
	if not IsValid(M.vol) then return end
	lumiere(nil, 0.60, 1.5, 1, jour)
	M.vol:InvalidateBoneCache()
	M.vol:SetupBones()
	M.vol:DrawModel()
end

local function dessinerMoi()
	local p = LocalPlayer()
	if not IsValid(p) or p:ShouldDrawLocalPlayer() or GetViewEntity() ~= p then return end
	local nom, t, g = maintenant(p)
	M.actif, M.t = nom, t
	if not nom then return end
	local oeil, a = EyePos(), EyeAngles()
	if oeil:DistToSqr(p:EyePos()) > 10000 then return end
	if not IsValid(M.bras) then M.bras = modele(MODELE) end
	local e = M.bras
	local d = S.Gestes[g and g.nom or nom]
	if not e or not jouer(e, nom, t, d.boucle) then return end
	local dt = math.max(RealFrameTime(), 0.001)

	local vraie = p:EyeAngles()
	local vy, vp = math.AngleDifference(vraie.y, M.y or vraie.y) / dt, math.AngleDifference(vraie.p, M.p or vraie.p) / dt
	M.y, M.p = vraie.y, vraie.p
	local k = math.min(dt * 9, 1)
	M.iy, M.ip = Lerp(k, M.iy or 0, math.Clamp(vy * 0.010, -3.5, 3.5)), Lerp(k, M.ip or 0, math.Clamp(vp * 0.010, -3, 3))
	local pas = math.min(p:GetVelocity():Length2D() / 200, 1.3)
	M.pas = Lerp(math.min(dt * 6, 1), M.pas or 0, p:IsOnGround() and pas or 0)
	local x = CurTime() * 9.2
	local c = g and d.cible and M.fP and M.cadre or 0
	local libre = 1 - c
	local dy, dz = math.sin(x) * 0.22 * M.pas * libre, (math.abs(math.cos(x)) * -0.26 + 0.13) * M.pas * libre
	local cp, ca = M.camP or oeil, M.camA or a
	local ang = Angle(ca.p, ca.y, ca.r)
	ang:RotateAroundAxis(ca:Up(), -M.iy * libre)
	ang:RotateAroundAxis(ca:Right(), M.ip * libre)
	local pos = cp + ca:Right() * dy + ca:Up() * dz
	if c > 0 and M.reste then pos = pos + M.reste * c end
	e:SetPos(pos)
	e:SetAngles(ang)
	e:InvalidateBoneCache()
	e:SetupBones()
	local h = mains(p)

	local monde = c > 0.9
	if not monde then
		local champ = CHAMP * ScrW() / ScrH()
		if M.vueF and (M.cadre or 0) > 0 then
			champ = Lerp(math.min(M.cadre / 0.9, 1), champ, math.tan(math.rad(M.vueF / 2)) * (ScrW() / ScrH()) / (4 / 3))
		end
		cam.Start3D(oeil, a, math.deg(math.atan(champ)) * 2, 0, 0, ScrW(), ScrH(), 1, 4096)
		render.DepthRange(0, 0.1)
	end
	local jour = clarte(p, oeil, dt)

	local voile = render.GetBlend()
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
	render.OverrideDepthEnable(true, true)
	lumiere(nil, 0.75, 1.3, 1, jour)
	e:DrawModel()
	if h then
		lumiere(nil, 0.60, 1.9, 1.22, jour)
		h:InvalidateBoneCache()
		h:SetupBones()
		h:DrawModel()
	end
	if nom == "sortir" or nom == "attente" or nom == "manie" or nom == "saisir_s" or (nom == "ligoter" and t < d.passe) then
		lumiere(nil, 0.80, 1.15, 1, jour)
		S.DessinerTenu(M, e, g, t, dt)
	end
	if nom == "voler" and t >= 0.52 and M.vole then dessinerVole(e, jour) end
	render.OverrideDepthEnable(false)
	render.SetBlend(voile)
	render.SuppressEngineLighting(false)
	if not monde then
		render.DepthRange(0, 1)
		cam.End3D()
	end
end



function S.DessinerTenu(ou, e, g, t, dt)
	if not IsValid(ou.serflex) then ou.serflex = modele("models/kaven/serflex/serflex.mdl") end
	local s = ou.serflex
	local b = e:LookupBone("serflex")
	local m = b and e:GetBoneMatrix(b)
	if not IsValid(s) or not m then return end
	local lie = g and g.nom == "ligoter"
	local pos, ang = m:GetTranslation(), m:GetAngles()
	local k = lie and lisse(t, 0.74, S.Gestes.ligoter.passe) or 0
	if dt and k < 1 then
		local bp, br = balancer(ou, pos, EyePos(), EyeAngles(), dt)
		local n = 1 - (lie and lisse(t, 0.4, 0.7) or 0)
		ang:RotateAroundAxis(EyeAngles():Right(), bp * n)
		ang:RotateAroundAxis(EyeAngles():Forward(), br * n)
	end
	s:SetModelScale(lie and Lerp(lisse(t, 0.3, 0.6), ECHELLE, 1) or ECHELLE)
	local q = sequence(s, lie and t >= 0.5 and "serrage" or "ouvert")
	if q >= 0 and s:GetSequence() ~= q then s:ResetSequence(q) end
	if lie and t >= 0.5 then s:SetCycle(0) end
	s:SetPos(pos)
	s:SetAngles(ang)
	if S.PlacerSurPoignets then S.PlacerSurPoignets(s, k > 0 and g.autre or NULL, k) end
	s:InvalidateBoneCache()
	s:SetupBones()
	s:DrawModel()
end

hook.Add("PostDrawTranslucentRenderables", "KvnSerflex_Moi", function(profondeur, ciel, ciel3d)
	if profondeur or ciel or ciel3d or S.MoiErreur then return end
	local ok, err = pcall(dessinerMoi)
	if not ok then
		S.MoiErreur = true
		render.OverrideDepthEnable(false)
		render.SetBlend(1)
		render.SuppressEngineLighting(false)
		render.DepthRange(0, 1)
		ErrorNoHalt("[Kaven Serflex] mains : " .. tostring(err) .. "\n")
	end
end)



hook.Add("PreDrawViewModel", "KvnSerflex_Moi", function(_, p, w)
	if not M.actif or S.MoiErreur or not IsValid(w) or w:GetClass() == S.Arme then return end
	if S.Fait[p:UserID()] and (M.t or 0) > 0.09 then return true end
end)
local BAS = 0
hook.Add("CalcViewModelView", "KvnSerflex_Moi", function(w, vm, opos, oang, pos, ang)
	local p = LocalPlayer()
	local pris = IsValid(p) and S.Fait[p:UserID()] ~= nil and not S.MoiErreur and IsValid(w) and w:GetClass() ~= S.Arme
	BAS = math.Approach(BAS, pris and 1 or 0, RealFrameTime() / (pris and 0.09 or 0.26))
	if BAS <= 0 or not GAMEMODE.CalcViewModelView then return end
	local q, a = GAMEMODE:CalcViewModelView(w, vm, opos, oang, pos, ang)
	q, a = q or pos, a or ang
	local k = BAS * BAS * (3 - 2 * BAS)
	return q - a:Up() * 11 * k - a:Forward() * 3 * k, a
end)

