-- oink.industries
-- lua source: addons/kvn_armes_visibles/lua/kvn_armes_visibles/cl_armes.lua





































local AV = KvnArmesVisibles
local M = AV.M


if isfunction(AV.Nettoyer) then AV.Nettoyer() end

local cv = GetConVar(AV.ConVar) or CreateClientConVar(AV.ConVar, "1", true, false,
	"Armes des gendarmes visibles sur leur personnage (0 pour les cacher)")

AV.Etats = {}
AV.Modeles = {}
local etats, modeles = AV.Etats, AV.Modeles

local VZERO = Vector(0, 0, 0)



local function creer(mdl)
	if not isstring(mdl) or mdl == "" or not util.IsValidModel(mdl) then return nil end
	local m = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	modeles[m] = true
	return m
end

local function detruire(m)
	if not m then return end
	modeles[m] = nil
	if IsValid(m) then m:Remove() end
end


local function champ(stored, nom)
	local t, n = stored, 0
	while istable(t) and n < 6 do
		local v = t[nom]
		if v ~= nil then return v end
		t = isstring(t.Base) and weapons.GetStored(t.Base) or nil
		n = n + 1
	end
end

local function liste(v)
	if istable(v) then return v end
	if isstring(v) then return { v } end
	return {}
end




local function detruirePlanche(p)
	if not p then return end
	detruire(p.base)
	for _, a in ipairs(p.atts) do detruire(a.m) end
	p.base, p.atts = nil, {}
end



local function habillerAccessoire(pe, poses, nbSlots, valeur, echelle)
	local t, slot = pe.t, pe.slot
	local m = creer(t.WorldModel or t.Model)
	if not m then return nil end
	if t.ModelSkin then m:SetSkin(t.ModelSkin) end
	if isstring(t.ModelBodygroups) then m:SetBodyGroups(t.ModelBodygroups) end
	if isstring(t.ModelMaterial) then
		for k = 0, 4 do m:SetSubMaterial(k, t.ModelMaterial) end
	end
	for k = 0, t.EnableModelSubMaterial and 31 or -1 do
		local v = valeur("ModelSubMaterial" .. k)
		if isstring(v) then m:SetSubMaterial(k, v) end
	end

	if isnumber(t.RTScopeSubmatIndex) then m:SetSubMaterial(t.RTScopeSubmatIndex, "vgui/black") end

	for j = 1, nbSlots do
		local ka = poses[j] and poses[j].t.KavenAccessoires
		local mats = istable(ka) and ka[pe.nom]
		if istable(mats) then
			for k, v in pairs(mats) do m:SetSubMaterial(k, v) end
		end
	end
	local e = (tonumber(t.Scale) or 1) * echelle * (tonumber(slot.Scale) or 1)
	if e ~= 1 then
		local sm = Matrix()
		sm:Scale(Vector(e, e, e))
		m:EnableMatrix("RenderMultiply", sm)
	end
	return m
end

local function construire(entree)
	if not (ARC9 and ARC9.Attachments and ARC9.Attachments_Index) then return nil end
	local classe = entree.classe
	local stored = weapons.GetStored(classe)
	local inf = AV.InfoDe(classe, stored)
	if not (istable(stored) and inf) then return nil end
	local off = champ(stored, "WorldModelOffset")
	if not istable(off) then return nil end
	local mdl = champ(stored, "MirrorVMWM") and champ(stored, "WorldModelMirror") or champ(stored, "WorldModel")
	local base = creer(mdl)
	if not base then return nil end
	local echelle = tonumber(off.Scale) or 1
	local p = { cle = entree.cle, classe = classe, type = inf.type, base = base, atts = {}, cree = RealTime(),
		og = M.Neuve(), version = -1, echelle = echelle }


	local slots = liste(champ(stored, "Attachments"))
	local poses = {}
	for emp, id in pairs(entree.atts) do
		local nom = ARC9.Attachments_Index[id]
		local t = nom and ARC9.Attachments[nom]
		if istable(slots[emp]) and istable(t) then poses[emp] = { nom = nom, t = t, slot = slots[emp] } end
	end


	local anims = champ(stored, "Animations")
	local src = istable(anims) and istable(anims.idle) and anims.idle.Source or "idle"
	if istable(src) then src = src[1] end
	local seq = isnumber(src) and src or (isstring(src) and base:LookupSequence(src)) or -1
	if seq >= 0 then base:ResetSequence(seq) end
	if echelle ~= 1 then
		local sm = Matrix()
		sm:Scale(Vector(echelle, echelle, echelle))
		base:EnableMatrix("RenderMultiply", sm)
	end


	local elements = {}
	local function activer(t)
		for _, e in ipairs(liste(t.ActivateElements)) do elements[e] = true end
		for _, c in ipairs(liste(t.Category)) do elements[c] = true end
	end
	for i = 1, #slots do
		local slot, pe = slots[i], poses[i]
		if istable(slot) then
			if pe then
				for _, e in ipairs(liste(slot.InstalledElements)) do elements[e] = true end
				elements[pe.nom] = true
				activer(pe.t)
			else
				for _, e in ipairs(liste(slot.UnInstalledElements)) do elements[e] = true end
			end
		end
	end
	for _, e in ipairs(liste(champ(stored, "DefaultElements"))) do elements[e] = true end
	activer(stored)


	base:SetSkin(tonumber(champ(stored, "DefaultSkin")) or 0)
	base:SetBodyGroups(champ(stored, "DefaultBodygroups") or "")
	local AE = champ(stored, "AttachmentElements") or {}
	local function appliquer(ele)
		if not istable(ele) then return end
		for _, j in pairs(liste(ele.Bodygroups)) do
			if istable(j) and isnumber(j[1]) then base:SetBodygroup(j[1], tonumber(j[2]) or 0) end
		end
		if isnumber(ele.Skin) then base:SetSkin(ele.Skin) end
	end
	for nom in pairs(elements) do appliquer(AE[nom]) end
	for _, pe in pairs(poses) do appliquer(pe.t.Element) end

	local crochet = champ(stored, "Hook_ModifyBodygroups")
	if isfunction(crochet) then
		local facade = { Attachments = {} }
		for i = 1, #slots do facade.Attachments[i] = { Installed = poses[i] and poses[i].nom or nil } end
		function facade.HasElement(_, e) return elements[e] == true end
		function facade.GetElements() return elements end
		pcall(crochet, facade, { model = base, elements = elements })
	end


	local caches = {}
	for _, b in ipairs(liste(champ(stored, "HideBones"))) do
		local bi = isnumber(b) and b or base:LookupBone(b)
		if bi then base:ManipulateBoneScale(bi, VZERO) caches[b] = true end
	end


	local function valeur(nom)
		local v = champ(stored, nom)
		for i = 1, #slots do
			local pe = poses[i]
			if pe and pe.t[nom] ~= nil then v = pe.t[nom] end
		end
		return v
	end
	local mat = valeur("Material")
	if isstring(mat) and mat ~= "" then base:SetMaterial(mat) end
	for ind = 0, 31 do
		local v = valeur("SubMaterial" .. ind)
		if isstring(v) then base:SetSubMaterial(ind, v) end
	end


	for i = 1, #slots do
		local pe = poses[i]
		local slot = pe and pe.slot
		if pe and not slot.NoDraw and not slot.WMBase and isstring(slot.Bone) and not caches[slot.Bone] then
			local m = habillerAccessoire(pe, poses, #slots, valeur, echelle)
			if m then p.atts[#p.atts + 1] = { m = m, slot = slot, t = pe.t } end
		end
	end



	local op = isvector(off.Pos) and off.Pos or VZERO
	local oa = isangle(off.Ang) and off.Ang or Angle(-5, 0, 180)
	local A = Angle(0, 0, 0)
	A:RotateAroundAxis(Vector(1, 0, 0), oa.r)
	A:RotateAroundAxis(Vector(0, -1, 0), oa.p)
	A:RotateAroundAxis(Vector(0, 0, 1), oa.y)
	local g = WorldToLocal(VZERO, Angle(0, 0, 0), Vector(op.x * echelle, -op.y * echelle, op.z * echelle), A)
	p.gx, p.gy, p.gz = g.x, g.y, g.z
	return p
end




local function releverAccessoires(p)
	local base = p.base
	base:SetPos(VZERO)
	base:SetAngles(Angle(0, 0, 0))
	base:InvalidateBoneCache()
	base:SetupBones()
	p.frame = nil
	for _, a in ipairs(p.atts) do
		if a.L == nil then
			local bi = base:LookupBone(a.slot.Bone)
			local bm = bi and base:GetBoneMatrix(bi)
			if bm then
				local bpos, bang = bm:GetTranslation(), bm:GetAngles()
				local sp = isvector(a.slot.Pos) and a.slot.Pos * p.echelle or VZERO
				local apos = LocalToWorld(Vector(sp.x, -sp.y, sp.z), bang, bpos, bang)
				local oa = (isangle(a.slot.Ang) and a.slot.Ang or Angle(0, 0, 0)) + (isangle(a.t.ModelAngleOffset) and a.t.ModelAngleOffset or Angle(0, 0, 0))
				local aang = Angle(bang.p, bang.y, bang.r)
				local f, r, u = bang:Forward(), bang:Right(), bang:Up()
				aang:RotateAroundAxis(f, oa.r)
				aang:RotateAroundAxis(r, oa.p)
				aang:RotateAroundAxis(u, oa.y)
				if isvector(a.t.ModelOffset) then
					local mo = a.t.ModelOffset * (tonumber(a.slot.Scale) or 1) * p.echelle
					apos = apos + aang:Forward() * mo.x + aang:Right() * mo.y + aang:Up() * mo.z
				end
				a.L = M.DepuisAngle(aang.p, aang.y, aang.r, apos.x, apos.y, apos.z)
			else
				a.essais = (a.essais or 0) + 1
				if a.essais >= 8 then a.L = false end
			end
		end
	end
end



local band = bit.band

local PROFONDEUR = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0x40000000, STUDIO_SSAODEPTHTEXTURE or 0x08000000)
local DEUX_PASSES = STUDIO_TWOPASS or 8
local TRANSPARENCE = STUDIO_TRANSPARENCY or 0x80000000

local B, W, W2 = M.Neuve(), M.Neuve(), M.Neuve()
local VPOS, VANG = Vector(), Angle()
local VersAngle, Composer = M.VersAngle, M.Composer

local function poser(ent, m, neuf)
	VPOS:SetUnpacked(m[4], m[8], m[12])
	VANG:SetUnpacked(VersAngle(m))
	ent:SetPos(VPOS)
	ent:SetAngles(VANG)


	if neuf then ent:InvalidateBoneCache() end
end

local function dessinerPlanche(ply, e, p, image)
	local pose = AV.Poses[p.type]
	local idx = pose and e.os[pose.os]
	if not idx then return end
	local bm = ply:GetBoneMatrix(idx)
	if not bm then return end
	if p.version ~= AV.VersionPoses then
		M.PoseArme(pose, p.gx, p.gy, p.gz, p.og)
		p.version = AV.VersionPoses
	end
	local m11, m12, m13, m14, m21, m22, m23, m24, m31, m32, m33, m34 = bm:Unpack()
	B[1], B[2], B[3], B[4], B[5], B[6], B[7], B[8], B[9], B[10], B[11], B[12] =
		m11, m12, m13, m14, m21, m22, m23, m24, m31, m32, m33, m34
	Composer(B, p.og, W)
	local neuf = p.frame ~= image
	p.frame = image
	poser(p.base, W, neuf)
	p.base:DrawModel()
	for _, a in ipairs(p.atts) do
		if a.L then
			Composer(W, a.L, W2)
			poser(a.m, W2, neuf)
			a.m:DrawModel()
		end
	end
end



local function dessinerListe(ply, e, l, actif, image)
	for k = 1, #l do
		local x = l[k]
		if x.classe ~= actif then
			local p = x.p
			if p and not p.ko then
				local ok, err = pcall(dessinerPlanche, ply, e, p, image)
				if not ok then
					p.ko = true
					ErrorNoHalt("[KAVEN armes visibles] " .. tostring(err) .. "\n")
				end
			end
			return
		end
	end
end



local function opacite(ply)
	if ply:GetNoDraw() or ply:GetRenderMode() == RENDERMODE_NONE or ply:GetMaterial() ~= "" then return 0 end
	local _, _, _, a = ply:GetColor4Part()

	local S = KvnSerflex
	if S and S.Voile then a = a * S.Voile(ply) end
	return a
end


local function dessiner(ply, flags)
	local e = etats[ply]
	if not e then return end
	if flags then
		if band(flags, PROFONDEUR) ~= 0 then return end
		if band(flags, DEUX_PASSES) ~= 0 and band(flags, TRANSPARENCE) ~= 0 then return end
	end
	if e.moi and not ply:ShouldDrawLocalPlayer() then return end

	if ply:InVehicle() or ply:GetMoveType() == MOVETYPE_NOCLIP then return end

	if ply:GetModel() ~= e.modele then return end
	local a = opacite(ply)
	if a <= 0 then return end
	local w = ply:GetActiveWeapon()
	local actif = IsValid(w) and w:GetClass() or ""
	local image = FrameNumber()
	if a < 255 then render.SetBlend(a / 255) end
	dessinerListe(ply, e, e.dec.longues, actif, image)
	if not e.cuisseLoin then dessinerListe(ply, e, e.dec.poings, actif, image) end
	if a < 255 then render.SetBlend(1) end
end



local function detruireEtat(ply)
	local e = etats[ply]
	if not e then return end
	for _, p in pairs(e.planches) do detruirePlanche(p or nil) end
	etats[ply] = nil
end



local function preparer(e, l, actif)
	local choisie = false
	for k, x in ipairs(l) do
		local voulue = k == 1 or (not choisie and x.classe ~= actif)
		if x.classe ~= actif then choisie = true end
		if voulue and x.p == nil then
			local p = e.planches[x.cle]
			if p == nil then
				p = construire(x) or false
				e.planches[x.cle] = p
			end
			x.p = p or nil
		end
		local p = x.p
		if p and p.atts[1] and RealTime() - p.cree > 0.3 then
			for _, a in ipairs(p.atts) do
				if a.L == nil then releverAccessoires(p) break end
			end
		end
	end
end

local function lireEtat(ply, e, brut, moi)
	if e.brut ~= brut then
		e.brut = brut
		e.dec = AV.Decoder(brut)

		local garde = {}
		for _, x in ipairs(e.dec.longues) do garde[x.cle] = true end
		for _, x in ipairs(e.dec.poings) do garde[x.cle] = true end
		for cle, p in pairs(e.planches) do
			if not garde[cle] then
				detruirePlanche(p or nil)
				e.planches[cle] = nil
			end
		end
	end
	local mdl = ply:GetModel() or ""
	if e.modele ~= mdl then e.modele, e.os = mdl, {} end
	for _, pose in pairs(AV.Poses) do
		if e.os[pose.os] == nil then e.os[pose.os] = ply:LookupBone(pose.os) or false end
	end
	e.moi = ply == moi
	local w = ply:GetActiveWeapon()
	local actif = IsValid(w) and w:GetClass() or ""
	preparer(e, e.dec.longues, actif)
	preparer(e, e.dec.poings, actif)
end

local branche = false
local function brancher(oui)
	if oui and not branche then
		hook.Add("PostPlayerDraw", "kvn_armes_visibles", dessiner)
	elseif not oui and branche then
		hook.Remove("PostPlayerDraw", "kvn_armes_visibles")
	end
	branche = oui
end

local function toutDetruire()
	for ply in pairs(etats) do detruireEtat(ply) end
	for m in pairs(modeles) do detruire(m) end
end

local ENTREE2, SORTIE2, CUISSE2 = AV.Entree ^ 2, AV.Sortie ^ 2, AV.Cuisse ^ 2

local function releve()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	if not cv:GetBool() or not ARC9 then
		if next(etats) or next(modeles) then toutDetruire() end
		brancher(false)
		return
	end
	local equipes = AV.EquipesPolice()


	local oeil, yeux = EyePos(), moi:EyePos()
	for _, ply in player.Iterator() do
		local brut
		if ply == moi and AV.Essai then
			brut = AV.Essai
		elseif equipes[ply:Team()] then
			brut = ply:GetNW2String(AV.NW, "")
		end
		local e = etats[ply]
		local garder = false
		if brut and brut ~= "" and ply:Alive() and not ply:IsDormant() then
			local pos = ply:GetPos()
			local d2 = math.min(pos:DistToSqr(oeil), pos:DistToSqr(yeux))
			if d2 <= (e and SORTIE2 or ENTREE2) then
				garder = true
				if not e then
					e = { planches = {}, os = {}, brut = nil }
					etats[ply] = e
				end
				e.cuisseLoin = d2 > CUISSE2
				lireEtat(ply, e, brut, moi)
			end
		end
		if e and not garder then detruireEtat(ply) end
	end

	for ply in pairs(etats) do
		if not IsValid(ply) then detruireEtat(ply) end
	end
	brancher(next(etats) ~= nil)
end

timer.Create("kvn_armes_visibles", 0.25, 0, function()
	local ok, err = pcall(releve)
	if not ok and not AV.ErreurDite then
		AV.ErreurDite = true
		ErrorNoHalt("[KAVEN armes visibles] " .. tostring(err) .. "\n")
	end
end)

hook.Add("EntityRemoved", "kvn_armes_visibles", function(ent)
	if etats[ent] then detruireEtat(ent) end
end)

function AV.Nettoyer()
	timer.Remove("kvn_armes_visibles")
	hook.Remove("EntityRemoved", "kvn_armes_visibles")
	brancher(false)
	hook.Remove("PostPlayerDraw", "kvn_armes_visibles")
	toutDetruire()
end
hook.Add("ShutDown", "kvn_armes_visibles", function() AV.Nettoyer() end)












local function afficher()
	MsgN("[KAVEN armes visibles] poses (AV.PosesDefaut) :")
	local types = {}
	for t in pairs(AV.Poses) do types[#types + 1] = t end
	table.sort(types)
	for _, t in ipairs(types) do
		local p = AV.Poses[t]
		MsgN(string.format("\t%-9s = { os = %q, pos = { %g, %g, %g }, ang = { %g, %g, %g } },",
			t, p.os, p.pos[1], p.pos[2], p.pos[3], p.ang[1], p.ang[2], p.ang[3]))
	end
end

local function entreeEssai(moi, classe)
	local w = moi:GetWeapon(classe)
	local atts = {}
	if IsValid(w) and istable(w.Attachments) and ARC9 and ARC9.Attachments then
		for i, slot in ipairs(w.Attachments) do
			local t = istable(slot) and isstring(slot.Installed) and ARC9.Attachments[slot.Installed]
			if t and isnumber(t.ID) then atts[#atts + 1] = { i, t.ID } end
		end
	end
	return { classe = classe, atts = atts }
end

concommand.Add("kvn_armes_visibles_pose", function(_, _, args)
	local a1 = args[1]
	if a1 == "defaut" then
		AV.RemettrePoses()
	elseif a1 == "essai" then
		local moi = LocalPlayer()
		if not IsValid(moi) then return end
		local longues, poings = {}, {}
		for i = 2, #args do
			local classe = args[i]
			local inf = AV.InfoDe(classe, weapons.GetStored(classe))
			if inf then
				local l = inf.longue and longues or poings
				l[#l + 1] = entreeEssai(moi, classe)
			else
				MsgN("[KAVEN armes visibles] « " .. tostring(classe) .. " » : pas une arme montrée (AV.Armes).")
			end
		end
		AV.Essai = (#longues + #poings > 0) and AV.Encoder(longues, poings) or nil
		MsgN("[KAVEN armes visibles] essai : " .. (AV.Essai or "arrêté"))
		return
	elseif a1 and AV.Poses[a1] then
		local n = {}
		for i = 2, 7 do n[i - 1] = tonumber(args[i]) end
		if #n == 6 then
			local p = AV.Poses[a1]
			p.pos = { n[1], n[2], n[3] }
			p.ang = { n[4], n[5], n[6] }
			AV.VersionPoses = AV.VersionPoses + 1
		else
			MsgN("[KAVEN armes visibles] usage : kvn_armes_visibles_pose " .. a1 .. " x y z tangage lacet roulis")
		end
	elseif a1 then
		MsgN("[KAVEN armes visibles] type inconnu : « " .. a1 .. " » (fusil, pompe, pm, precision, pistolet).")
	end
	afficher()
end)

