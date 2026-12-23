-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/cl_scene_persos.lua












KvnGnTab = KvnGnTab or {}
KvnGnTab.Scene = KvnGnTab.Scene or {}
local S = KvnGnTab.Scene
S.Persos = S.Persos or {}
local P = S.Persos

if P.Vider then pcall(P.Vider) end

local C
local function calcul()
	C = C or KvnGnTab.SceneCalcul
	return C
end

local REPLI = "models/player/police.mdl"
local ARME = "models/weapons/w_smg1.mdl"
local POSES = { "idle_passive", "idle_all_01" }
local BORNE_MIN, BORNE_MAX = Vector(-40, -40, -4), Vector(40, 40, 96)
local VIDE = {}

local MOD = {}
local SOLS, nSols = {}, 0




local parSid = {}
local function indexerAgents(inter)
	for k in pairs(parSid) do parSid[k] = nil end
	local a = inter and inter.agents
	if not istable(a) then return end
	for k, v in pairs(a) do
		if istable(v) then parSid[tostring(v.sid or k)] = v end
	end
end

function S.Agent(sid) return parSid[sid] end

local function solSous(x, y, z)
	local E = S.E
	local m = E.modele
	if not m or not m.Rayon or m.pret == false then return z end
	local cle = math.floor(x / 4) .. ":" .. math.floor(y / 4) .. ":" .. math.floor(z / 8)
	local v = SOLS[cle]
	if v ~= nil then return v end
	v = z
	local ok, pos = pcall(m.Rayon, m, Vector(x, y, z + 40), Vector(0, 0, -1), nil)
	if ok and pos then
		local _, _, pz = S.XYZ(pos)

		if math.abs(pz - z) <= 56 then v = pz end
	end
	nSols = nSols + 1
	if nSols > 600 then SOLS, nSols = {}, 1 end
	SOLS[cle] = v
	return v
end

local batSols

function S.Recomposer(force)
	calcul()
	local E = S.E
	local inter = KvnGnTab.Inter
	local moi = KvnGnTab.Moi
	E.interVue = inter
	local ply = LocalPlayer()
	E.moi = (moi and moi.sid and tostring(moi.sid)) or (IsValid(ply) and ply:SteamID64()) or ""
	if batSols ~= E.bat or not E.modele then SOLS, nSols, batSols = {}, 0, E.bat end
	indexerAgents(inter)

	for i = 1, E.nEntrees do E.entrees[i].col, E.entrees[i].couleur = nil, nil end
	local nC, nP = 0, 0
	local coupe
	if E.etage and E.fiche and E.fiche.etages and E.fiche.etages[E.etage] then
		coupe = tonumber(E.fiche.etages[E.etage].coupe)
	end
	if E.actif and E.mode == "inter" and istable(inter) and inter.bat == E.bat and istable(inter.colonnes) then
		for _, col in ipairs(inter.colonnes) do
			nC = nC + 1
			local r = E.colonnes[nC] or { ancre = {} }
			E.colonnes[nC] = r
			r.id = tonumber(col.id) or nC
			r.nom = tostring(col.nom or "?")
			r.couleur = C.Couleur(col.couleur)
			local e = S.EntreeParId(col.entree)
			r.entree = e
			r.valide = C.Ancre(r.ancre, e, istable(col.point) and col.point or nil) ~= nil
			r.n = 0


			if not r.valide then
				r.cache = true
			elseif e then
				r.cache = not (C.EntreeVisible(E.etage, e) or (e.dehors and coupe ~= nil and e.z <= coupe - 4))
			else
				r.cache = coupe ~= nil and r.ancre.z > coupe - 4
			end
			if e then e.col, e.couleur = r.id, r.couleur end
			if r.valide and istable(col.membres) then
				for rang, m in ipairs(col.membres) do
					if rang > C.MEMBRES_MAX then break end
					if istable(m) and m.sid then
						nP = nP + 1
						local p = E.persos[nP] or {}
						E.persos[nP] = p
						p.sid, p.col, p.rang, p.role = tostring(m.sid), r, rang, m.role
						local x, y, z, lacet = C.Place(r.ancre, rang)
						p.x, p.y, p.lacet = x, y, lacet
						p.z = solSous(x, y, z)
						p.agent = parSid[p.sid]
						p.estMoi = p.sid == E.moi
						p.cache = r.cache
						p.enPlace = p.enPlace == true and p.dernierSid == p.sid
						p.dernierSid = p.sid
						r.n = rang
					end
				end
			end
		end
	end
	E.nColonnes, E.nPersos = nC, nP
	P.Habiller()
	local Pl = S.Plaques
	if Pl and Pl.Textes then Pl.Textes() end
	S.Salir()
end



local function retirer(sid)
	local r = MOD[sid]
	if not r then return end
	if IsValid(r.arme) then r.arme:Remove() end
	if IsValid(r.ent) then r.ent:Remove() end
	MOD[sid] = nil
end


function P.Vider()
	for sid in pairs(MOD) do retirer(sid) end
	SOLS, nSols = {}, 0
end



local function chemin(p)
	local a = p.agent
	local m = a and a.modele
	if isstring(m) and m ~= "" and util.IsValidModel(m) then return m end
	local ply = player.GetBySteamID64(p.sid)
	if IsValid(ply) and not ply:IsDormant() then
		m = ply:GetModel()
		if isstring(m) and m ~= "" and util.IsValidModel(m) then return m end
	end
	return REPLI
end

local function poser(r)
	local ent = r.ent
	local s = -1
	for _, nom in ipairs(POSES) do
		s = ent:LookupSequence(nom) or -1
		if s >= 0 then break end
	end

	r.essais = (r.essais or 0) + 1
	if s < 0 then
		if r.essais < 40 then return end
		s = 0
	end
	ent:ResetSequence(s)
	ent:SetCycle(0.2)
	ent:SetPlaybackRate(0)
	r.seq = s
end

local function creer(p, r, c)
	if IsValid(r.arme) then r.arme:Remove() end
	if IsValid(r.ent) then r.ent:Remove() end
	r.ent, r.arme, r.chemin, r.seq, r.essais = nil, nil, c, nil, 0
	local ent = ClientsideModel(c, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return end
	ent:SetNoDraw(true)
	ent:SetIK(false)
	ent:SetRenderBounds(BORNE_MIN, BORNE_MAX)
	ent:SetLOD(0)

	ent.GetPlayerColor = function() return r.couleur end
	r.ent = ent
	if S.Reglages.arme and util.IsValidModel(ARME) then
		local arme = ClientsideModel(ARME, RENDERGROUP_OPAQUE)
		if IsValid(arme) then
			arme:SetNoDraw(true)
			arme:SetParent(ent)
			arme:AddEffects(EF_BONEMERGE)
			r.arme = arme
		end
	end
end


local function groupes(ent, corps)
	if not isstring(corps) then return end
	local n = math.min(ent:GetNumBodyGroups() or 0, 32, math.floor(#corps / 2))
	for i = 0, n - 1 do
		local v = tonumber(string.sub(corps, i * 2 + 1, i * 2 + 2)) or 0
		if ent:GetBodygroup(i) ~= v then ent:SetBodygroup(i, v) end
	end
end

local angPerso, posPerso = Angle(0, 0, 0), Vector(0, 0, 0)

function P.Habiller()
	local E = S.E
	local vus = {}
	for i = 1, E.nPersos do
		local p = E.persos[i]
		vus[p.sid] = true
		local r = MOD[p.sid]
		if not r then
			r = { couleur = Vector(0.16, 0.22, 0.36) }
			MOD[p.sid] = r
		end
		local c = chemin(p)
		if r.chemin ~= c or not IsValid(r.ent) then creer(p, r, c) end
		local ent = r.ent
		if IsValid(ent) then
			local a = p.agent
			local skin = a and math.floor(tonumber(a.skin) or 0) or 0
			if ent:GetSkin() ~= skin then ent:SetSkin(skin) end
			if a then groupes(ent, a.corps) end
			posPerso:SetUnpacked(p.x, p.y, p.z)
			angPerso:SetUnpacked(0, p.lacet, 0)
			ent:SetPos(posPerso)
			ent:SetAngles(angPerso)
			if not r.seq then poser(r) end
		end
		p.rec = r
	end
	for sid in pairs(MOD) do
		if not vus[sid] then retirer(sid) end
	end
end




local LUMIERES = {
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = Vector(1, 0, 0) },
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = Vector(1, 0, 0) },
	{ type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1, 1, 1), dir = Vector(1, 0, 0) },
}

local function viser(l, c, avant, cote, haut)

	local x = -c.fx * avant + c.rx * cote
	local y = -c.fy * avant + c.ry * cote
	local z = haut
	local n = math.sqrt(x * x + y * y + z * z)
	l.dir:SetUnpacked(-x / n, -y / n, -z / n)
end

local SEG = 28
local COS, SIN = {}, {}
for i = 0, SEG do
	COS[i], SIN[i] = math.cos(i / SEG * math.pi * 2), math.sin(i / SEG * math.pi * 2)
end
local v1 = Vector(0, 0, 0)

local function sommet(x, y, z, r, g, b, a)
	v1:SetUnpacked(x, y, z)
	mesh.Position(v1)
	mesh.Color(r, g, b, a)
	mesh.AdvanceVertex()
end


local function couronne(x, y, z, r0, r1, r, g, b, a0, a1)
	mesh.Begin(MATERIAL_TRIANGLES, SEG * 4)
	for i = 0, SEG - 1 do
		local c0, s0, c1, s1 = COS[i], SIN[i], COS[i + 1], SIN[i + 1]
		local ax, ay, bx, by = x + c0 * r0, y + s0 * r0, x + c1 * r0, y + s1 * r0
		local cx, cy, dx, dy = x + c0 * r1, y + s0 * r1, x + c1 * r1, y + s1 * r1
		sommet(ax, ay, z, r, g, b, a0) sommet(bx, by, z, r, g, b, a0) sommet(dx, dy, z, r, g, b, a1)
		sommet(ax, ay, z, r, g, b, a0) sommet(dx, dy, z, r, g, b, a1) sommet(cx, cy, z, r, g, b, a1)
		sommet(ax, ay, z, r, g, b, a0) sommet(dx, dy, z, r, g, b, a1) sommet(bx, by, z, r, g, b, a0)
		sommet(ax, ay, z, r, g, b, a0) sommet(cx, cy, z, r, g, b, a1) sommet(dx, dy, z, r, g, b, a1)
	end
	mesh.End()
end

local en = false
local function fin()
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
	render.SetLocalModelLights(VIDE)
	render.SuppressEngineLighting(false)
	en = false
end


function P.Dessiner(c)
	local E = S.E
	if E.nPersos == 0 then return end
	local LUT, COUL = S.LUT, S.COULEURS


	render.SetColorMaterial()
	for i = 1, E.nPersos do
		local p = E.persos[i]
		if not p.cache then
			local k = COUL[p.col.couleur]
			local r, g, b = LUT[k[1]], LUT[k[2]], LUT[k[3]]
			couronne(p.x, p.y, p.z + 0.6, 0, 22, 0, 0, 0, 120, 0)
			local large = (p.estMoi or p.col.id == E.colonneChoisie) and 5.5 or 3.5
			couronne(p.x, p.y, p.z + 0.9, 15, 15 + large, r, g, b, 255, 255)
			couronne(p.x, p.y, p.z + 0.9, 15 + large, 21 + large, r, g, b, 110, 0)
			if p.estMoi then couronne(p.x, p.y, p.z + 1.1, 22 + large, 24 + large, 255, 255, 255, 235, 235) end
		end
	end

	viser(LUMIERES[1], c, 0.62, -0.5, 0.78)
	viser(LUMIERES[2], c, -0.8, 0.45, 0.5)
	viser(LUMIERES[3], c, 0.7, 0.6, 0.12)
	LUMIERES[1].color:SetUnpacked(1.55, 1.48, 1.38)
	LUMIERES[3].color:SetUnpacked(0.28, 0.32, 0.4)

	en = true
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(0.34, 0.36, 0.42)
	render.SetModelLighting(BOX_TOP, 0.62, 0.64, 0.7)
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)
	for i = 1, E.nPersos do
		local p = E.persos[i]
		local r = p.rec
		local ent = r and r.ent
		if not p.cache and IsValid(ent) then
			if not r.seq then poser(r) end
			local k = COUL[p.col.couleur]
			LUMIERES[2].color:SetUnpacked(k[1] / 255 * 1.5, k[2] / 255 * 1.5, k[3] / 255 * 1.5)
			render.SetLocalModelLights(LUMIERES)

			ent:InvalidateBoneCache()
			ent:SetupBones()
			ent:DrawModel()
			if IsValid(r.arme) then r.arme:DrawModel() end
		end
	end
	fin()
end


function P.Reparer()
	if en then fin() end
end

