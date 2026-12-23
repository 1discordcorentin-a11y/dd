-- oink.industries
-- lua source: addons/kvn_mallette/lua/kvn_mallette/cl_mallette.lua


local M = KvnMallette
local C = (KAVEN and KAVEN.Charte) or {}
local ENCRE = C.Encre or Color(15, 42, 51)
local CRAIE = C.Craie or Color(244, 247, 243)
local CRAIE_FAIBLE = C.CraieFaible or Color(244, 247, 243, 158)
local TURQUOISE = C.Turquoise or Color(34, 201, 190)
local ETINCELLE = C.Etincelle or Color(255, 209, 102)



local function police(nom, famille, repli, taille)
	local absente = false
	for _, f in ipairs((KAVEN and KAVEN.Polices and KAVEN.Polices.Absentes) or {}) do
		if f == famille then absente = true end
	end
	surface.CreateFont(nom, { font = absente and repli or famille, size = taille, weight = 400, antialias = true, extended = true })
end
police("KvnMallette.Titre", "Kaven Titre", "Trebuchet MS", 62)
police("KvnMallette.Texte", "Kaven Texte Gras", "Segoe UI Bold", 36)
police("KvnMallette.Touche", "Kaven Texte Gras", "Segoe UI Bold", 30)
police("KvnMallette.HUD", "Kaven Texte Gras", "Segoe UI Bold", 22)




local function rebond(x)
	local c1, c3 = 1.25, 2.25
	return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end
local function doux(x) return x * x * (3 - 2 * x) end

function M.Couvercle(ent, c, o, fermeture)
	local ov = c.ouverture
	if not ov or ov.type == "aucune" then return end

	local k = fermeture and (o * o) or rebond(o)
	if ov.type == "seq" then
		if ent.KvnSeq == nil then ent.KvnSeq = ent:LookupSequence(ov.sequence) or -1 end
		if ent.KvnSeq >= 0 then
			if ent:GetSequence() ~= ent.KvnSeq then ent:SetSequence(ent.KvnSeq) end
			local a, b = ov.debut or 0, ov.fin or 1
			ent:SetCycle(math.Clamp(a + (b - a) * math.Clamp(k, 0, 1.05), 0, 1))
			ent:SetPlaybackRate(0)
		end
	elseif ov.type == "os" then
		if ent.KvnOs == nil then ent.KvnOs = ent:LookupBone(ov.os) or -1 end
		if ent.KvnOs >= 0 then ent:ManipulateBoneAngles(ent.KvnOs, ov.angle * k) end
	elseif ov.type == "bg" then
		ent:SetBodygroup(ov.groupe, k > 0.35 and ov.ouvert or ov.ferme)
	end
end




M.ModelesArme = M.ModelesArme or {}
M.Coques = M.Coques or {}
local modelesArme, coques = M.ModelesArme, M.Coques
local formes = {}


function M.InfosArme(classe)
	local AS = KAVEN and KAVEN.ArmesSol
	if AS and AS.Infos then
		local i = AS.Infos(classe)
		if i then return i.mdl, i.echelle or 1 end
	end
	local s = weapons.GetStored(classe)
	if not s then return nil end
	local mdl = s.MirrorVMWM and (s.WorldModelMirror or s.ViewModel) or s.WorldModel
	local e = (s.WorldModelOffset and s.WorldModelOffset.Scale) or 1
	if not (isstring(mdl) and mdl ~= "" and file.Exists(mdl, "GAME")) then return nil end
	return mdl, e
end



local function osArme(nom)
	return not (nom:find("Bip01") or nom:find("cam") or nom:find("INVALID") or nom:find("strap")
		or nom:find("_L_") or nom:find("_left"))
end

local COUCHEE = Angle(0, 0, 90)
local function forme(m)
	local mdl = m:GetModel()
	local v = formes[mdl]
	if v ~= nil then return v end
	v = false
	m:SetPos(vector_origin)
	m:SetAngles(COUCHEE)
	m:SetupBones()
	local mn, mx = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
	local n = 0
	for b = 0, m:GetBoneCount() - 1 do
		local mat = osArme(m:GetBoneName(b) or "") and m:GetBoneMatrix(b)
		if mat then
			local q = mat:GetTranslation()
			mn = Vector(math.min(mn.x, q.x), math.min(mn.y, q.y), math.min(mn.z, q.z))
			mx = Vector(math.max(mx.x, q.x), math.max(mx.y, q.y), math.max(mx.z, q.z))
			n = n + 1
		end
	end
	if n > 0 then
		v = { centre = (mn + mx) / 2, demi = math.Clamp((mx.z - mn.z) / 2, 0, 2) + 1.1, longueur = (mx.x - mn.x) + 8 }
	end
	formes[mdl] = v
	return v
end

local function modeleArme(ent, classe)
	local m = modelesArme[ent]
	local mdl, echelle = M.InfosArme(classe)
	if not mdl then return nil end
	if IsValid(m) and m:GetModel() == mdl then return m, echelle end
	if IsValid(m) then m:Remove() end
	m = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	local seq = m:LookupSequence("idle")
	if seq and seq >= 0 then m:ResetSequence(seq) end
	modelesArme[ent] = m
	return m, echelle
end



local function eclairer(lieu)
	local l = render.GetLightColor(lieu)
	local r, g, b = math.min(l.x, 1), math.min(l.y, 1), math.min(l.z, 1)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(r * .7 + .09, g * .7 + .09, b * .7 + .09)
	render.SetModelLighting(BOX_TOP, r * 1.5 + .16, g * 1.5 + .16, b * 1.5 + .16)
	render.SetModelLighting(BOX_FRONT, r * 1.0 + .08, g * 1.0 + .08, b * 1.0 + .08)
end

function M.DessinerArme(ent, c, classe, repere, alpha)
	local m, echelleARC9 = modeleArme(ent, classe)
	if not m then return end
	local f = forme(m)
	if not f then return end
	local reglage = (M.Armes[classe] and M.Armes[classe].pose) or {}
	local place = c.arme

	local e = (echelleARC9 or 1) * (reglage.echelle or 1)
	if f.longueur * e > place.longueur then e = place.longueur / f.longueur end
	if m.KvnEchelle ~= e then
		local mat = Matrix()
		mat:Scale(Vector(e, e, e))
		m:EnableMatrix("RenderMultiply", mat)
		m.KvnEchelle = e
	end
	local lacet = (place.ang and place.ang.y or 0) + (reglage.lacet or 0)
	local angLocal = Angle(COUCHEE.p, COUCHEE.y, COUCHEE.r)
	angLocal:RotateAroundAxis(Vector(0, 0, 1), lacet)
	local centreTourne = LocalToWorld(f.centre * e, angle_zero, vector_origin, Angle(0, lacet, 0))
	local voulu = place.pos + Vector(0, 0, f.demi * e) + (reglage.decal or vector_origin)
	local posMonde, angMonde = LocalToWorld(voulu - centreTourne, angLocal, repere.pos, repere.ang)
	m:SetPos(posMonde)
	m:SetAngles(angMonde)
	m:SetupBones()
	eclairer(ent:WorldSpaceCenter() + repere.ang:Up() * 8)
	if alpha < 1 then render.SetBlend(alpha) end
	m:DrawModel()
	if alpha < 1 then render.SetBlend(1) end
	render.SuppressEngineLighting(false)
end

function M.Liberer(ent)
	local m = modelesArme[ent]
	if IsValid(m) then m:Remove() end
	modelesArme[ent] = nil
end

hook.Add("EntityRemoved", "kvn_mallette", function(ent)
	if modelesArme[ent] then M.Liberer(ent) end
	local c = coques[ent]
	if c then
		if IsValid(c) then c:Remove() end
		coques[ent] = nil
	end
end)






local materiaux = {}
function M.Materiau(c)
	local def = c.materiau
	if not def then return nil end
	local nom = "kvn_mallette_" .. (def.nom or "coque")
	if materiaux[nom] then return materiaux[nom] end
	local m = CreateMaterial(nom, "VertexLitGeneric", def.parametres)
	materiaux[nom] = "!" .. nom
	return materiaux[nom]
end


function M.Habiller(m, c)
	if m.KvnHabille == c then return end
	m:SetSkin(c.skin or 0)
	for g, v in pairs(c.groupes or {}) do m:SetBodygroup(g, v) end
	local mat = M.Materiau(c)
	if mat then
		for i, nomMat in ipairs(m:GetMaterials() or {}) do
			if c.materiau.remplace and string.find(nomMat, c.materiau.remplace, 1, true) then m:SetSubMaterial(i - 1, mat) end
		end
	end
	m.KvnHabille = c
end







local function plan(pos, ang, normaleLocale, point)
	local n = LocalToWorld(normaleLocale, angle_zero, vector_origin, ang)
	local p = LocalToWorld(point, angle_zero, pos, ang)
	return n, n:Dot(p)
end



local unite = Matrix()
local function passe(m, mat, plans, flags)
	m:EnableMatrix("RenderMultiply", mat or unite)
	m:InvalidateBoneCache()
	m:SetupBones()
	for _, p in ipairs(plans) do render.PushCustomClipPlane(p[1], p[2]) end
	m:DrawModel(flags)
	for _ = 1, #plans do render.PopCustomClipPlane() end
end


local cacheAllonge = {}
local function matricesAllonge(a)
	local t = cacheAllonge[a]
	if t then return t end
	local A = a.axe == "x" and Vector(1, 0, 0) or Vector(0, 1, 0)
	local d, f, demi = a.debut, a.fin, a.longueur / 2
	local s = (f - d + demi) / (f - d)
	local echelle = a.axe == "x" and Vector(s, 1, 1) or Vector(1, s, 1)
	t = { A = A, d = d, f = f, demi = demi, tG = Matrix(), tD = Matrix(), eG = Matrix(), eD = Matrix() }
	t.tG:SetTranslation(A * -demi)
	t.tD:SetTranslation(A * demi)
	t.eG:SetTranslation(A * (-d + d * s)) t.eG:Scale(echelle)
	t.eD:SetTranslation(A * (d - d * s)) t.eD:Scale(echelle)
	cacheAllonge[a] = t
	return t
end





local cacheTuiles = {}
local function tuiles(a)
	local t = cacheTuiles[a]
	if t then return t end
	local A = a.axe == "x" and Vector(1, 0, 0) or Vector(0, 1, 0)
	local d, demi = a.debut, a.longueur / 2
	local s0, s1 = a.source[1], a.source[2]
	local w = s1 - s0
	t = { A = A, d = d, demi = demi, bouts = { Matrix(), Matrix() }, copies = {} }
	t.bouts[1]:SetTranslation(A * -demi)
	t.bouts[2]:SetTranslation(A * demi)
	local debut = d
	while debut < d + demi - 1e-3 do
		local fin = math.min(debut + w, d + demi)
		local mD, mG = Matrix(), Matrix()
		mD:SetTranslation(A * (debut - s0))
		mG:SetTranslation(A * (-debut - s1))
		t.copies[#t.copies + 1] = { mat = mD, de = debut, a = fin }
		t.copies[#t.copies + 1] = { mat = mG, de = -fin, a = -debut }
		debut = fin
	end
	cacheTuiles[a] = t
	return t
end




function M.DessinerCoque(m, c, flags)
	local a = c.allonge
	if not a then
		m:DisableMatrix("RenderMultiply")
		m:DrawModel(flags)
		return
	end
	local pos, ang = m:GetPos(), m:GetAngles()
	if not m.KvnPoignee and a.os_poignee then
		local b = m:LookupBone(a.os_poignee)
		if b and b >= 0 then m.KvnPoignee = b end
	end
	local poignee = m.KvnPoignee or -1
	if a.source and poignee >= 0 and M.CvTuiles:GetBool() then
		local t = tuiles(a)
		local A, d, demi = t.A, t.d, t.demi
		local ancien = render.EnableClipping(true)

		local n1, d1 = plan(pos, ang, -A, A * (-d - demi))
		passe(m, t.bouts[1], { { n1, d1 } }, flags)
		local n2, d2 = plan(pos, ang, A, A * (d + demi))
		passe(m, t.bouts[2], { { n2, d2 } }, flags)
		local n3, d3 = plan(pos, ang, A, A * -d)
		local n4, d4 = plan(pos, ang, -A, A * d)
		passe(m, nil, { { n3, d3 }, { n4, d4 } }, flags)

		m:ManipulateBoneScale(poignee, vector_origin)
		for _, q in ipairs(t.copies) do
			local na, da = plan(pos, ang, A, A * q.de)
			local nb, db = plan(pos, ang, -A, A * q.a)
			passe(m, q.mat, { { na, da }, { nb, db } }, flags)
		end
		m:ManipulateBoneScale(poignee, Vector(1, 1, 1))
		render.EnableClipping(ancien)
		m:DisableMatrix("RenderMultiply")
		m:InvalidateBoneCache()
		return
	end

	local t = matricesAllonge(a)
	local A, d, f, demi = t.A, t.d, t.f, t.demi
	local ancien = render.EnableClipping(true)
	local n1, d1 = plan(pos, ang, -A, A * (-f - demi))
	passe(m, t.tG, { { n1, d1 } }, flags)
	local n2, d2 = plan(pos, ang, A, A * (f + demi))
	passe(m, t.tD, { { n2, d2 } }, flags)
	local n3, d3 = plan(pos, ang, A, A * (-f - demi))
	local n4, d4 = plan(pos, ang, -A, A * -d)
	passe(m, t.eG, { { n3, d3 }, { n4, d4 } }, flags)
	local n5, d5 = plan(pos, ang, A, A * d)
	local n6, d6 = plan(pos, ang, -A, A * (f + demi))
	passe(m, t.eD, { { n5, d5 }, { n6, d6 } }, flags)
	local n7, d7 = plan(pos, ang, A, A * -d)
	local n8, d8 = plan(pos, ang, -A, A * d)
	passe(m, nil, { { n7, d7 }, { n8, d8 } }, flags)
	render.EnableClipping(ancien)
	m:DisableMatrix("RenderMultiply")
	m:InvalidateBoneCache()
end



local function coque(ent, c)
	local m = coques[ent]
	if IsValid(m) and m:GetModel() == c.modele then return m end
	if IsValid(m) then m:Remove() end
	m = ClientsideModel(c.modele, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	coques[ent] = m
	return m
end

function M.DessinerMallette(ent, flags)
	local c = ent:Config()
	if not ent.KvnBornes then

		local mn, mx = c.boite[1], c.boite[2]
		local l = math.max(mx.x - mn.x, mx.y - mn.y)
		ent:SetRenderBounds(Vector(mn.x - l * 0.6, mn.y - 4, mn.z), Vector(mx.x + 4, mx.y + 4, mx.z + l * 0.8))
		ent.KvnBornes = true
	end
	local o = ent:Ouverture()

	local ombre = o <= 0 and not c.allonge
	if ent.KvnOmbre ~= ombre then ent:DrawShadow(ombre) ent.KvnOmbre = ombre end
	local alpha = ent:Opacite()
	local pos, ang = ent:GetPos(), ent:GetAngles()
	if alpha < 1 then render.SetBlend(alpha) end
	if c.allonge then
		local m = coque(ent, c)
		if m then
			M.Habiller(m, c)
			m:SetPos(pos)
			m:SetAngles(ang)
			M.Couvercle(m, c, o, ent:GetEtat() == M.REFERMEE)
			m:SetupBones()
			M.DessinerCoque(m, c, flags)
		end
	else
		M.Habiller(ent, c)
		M.Couvercle(ent, c, o, ent:GetEtat() == M.REFERMEE)
		ent:DrawModel(flags)
	end
	if alpha < 1 then render.SetBlend(1) end
	local classe = ent:GetClasse()
	if classe ~= "" and o > 0.02 then
		M.DessinerArme(ent, c, classe, { pos = pos, ang = ang }, alpha, ent)
	elseif modelesArme[ent] and o <= 0 then
		M.Liberer(ent)
	end

	if ent:ContientArme() then
		M.NoterEtiquette(ent, pos.x, pos.y, pos.z + c.boite[2].z + M.Etiquette.envol + M.Etiquette.levee * doux(o), pos.z, ent, 0)
	end
end










local ETIQ = {
	plein = 180,
	nul = 260,
	envol = 12,
	levee = 20,
	aide = 108,
	avance = 10,
	echelle = 0.055,
}
M.Etiquette = ETIQ

local RAYON, LISERE = 16, 4
local MARGE_X, MARGE_HAUT, MARGE_BAS = 34, 10, 14
local INTERLIGNE = -4
local FOND = 0.92
local LAGON = C.TurquoiseClair or Color(127, 232, 220)
local TURQUOISE_FOND = Color(TURQUOISE.r, TURQUOISE.g, TURQUOISE.b, 70)
local AIDE_PORTER = "Maintenir E  Porter"

local POS, ANG = Vector(), Angle(0, 0, 90)
local liste, nListe, imageListe = {}, 0, -1


local function mesurer(f, nom, fam)
	f.nom, f.fam = nom, fam
	surface.SetFont("KvnMallette.Titre")
	f.lNom, f.hNom = surface.GetTextSize(nom)
	local l, h = f.lNom, MARGE_HAUT + f.hNom + MARGE_BAS
	if fam ~= "" then
		surface.SetFont("KvnMallette.Touche")
		local lFam, hFam = surface.GetTextSize(fam)
		l, h = math.max(l, lFam), h + INTERLIGNE + hFam
	end
	f.l, f.h = l + 2 * MARGE_X, h
end



function M.NomDeSecours(classe)
	local s = classe ~= "" and weapons.GetStored(classe)
	local nom = s and s.PrintName
	if not (isstring(nom) and nom ~= "") then return classe end
	if string.sub(nom, 1, 1) == "#" then return language.GetPhrase(string.sub(nom, 2)) end
	return nom
end






function M.NoterEtiquette(obj, x, y, z, zc, posee, avance)
	local image = FrameNumber()
	local f = obj.KvnEtiq
	if not f then
		f = { relu = 0 }
		obj.KvnEtiq = f
	end
	if f.image == image then return end
	f.image = image
	f.x, f.y, f.z, f.zc, f.posee, f.avance = x, y, z, zc, posee, avance
	local t = RealTime()
	if t >= f.relu or f.nom == "" then
		f.relu = t + 1
		local nom = obj:GetNom()
		if nom == "" then nom = M.NomDeSecours(obj:GetClasse()) end
		local fam = obj.GetFamille and obj:GetFamille() or ""
		if nom ~= f.nom or fam ~= f.fam then mesurer(f, nom, fam) end
	end
	if not f.nom or f.nom == "" then return end
	if imageListe ~= image then imageListe, nListe = image, 0 end
	nListe = nListe + 1
	liste[nListe] = f
end


local appui = { ent = nil, debut = 0 }

function M.ProgressionMaintien(ent)
	local ply = LocalPlayer()
	local tr = ply:GetEyeTrace()
	local vise = tr.Entity == ent and tr.HitPos:DistToSqr(ply:EyePos()) <= (M.Distance + 12) ^ 2
	if vise and ply:KeyDown(IN_USE) then
		if appui.ent ~= ent then appui.ent, appui.debut = ent, CurTime() end
		return math.Clamp((CurTime() - appui.debut) / M.Temps.maintien, 0, 1), true
	end
	if appui.ent == ent then appui.ent = nil end
	return 0, vise
end


local function aide(ent, alpha, y0)
	local part, vise = M.ProgressionMaintien(ent)
	if not vise then return end
	local premier
	if ent:GetEtat() == M.FERMEE then premier = "E  Ouvrir"
	elseif ent:Prenable() then premier = "E  Prendre l'arme" end
	local l1, h1 = 0, 0
	if premier then
		surface.SetFont("KvnMallette.Texte")
		l1, h1 = surface.GetTextSize(premier)
	end
	surface.SetFont("KvnMallette.Touche")
	local l2, h2 = surface.GetTextSize(AIDE_PORTER)
	local l = math.max(l1, l2) + 2 * MARGE_X
	local h = 9 + h1 + h2 + 6 + 6 + 9
	local x = -l / 2
	surface.SetAlphaMultiplier(alpha * FOND)
	draw.RoundedBox(RAYON, x, y0, l, h, ENCRE)
	surface.SetAlphaMultiplier(alpha)
	local y = y0 + 9
	if premier then
		draw.SimpleText(premier, "KvnMallette.Texte", 0, y, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		y = y + h1
	end
	draw.SimpleText(AIDE_PORTER, "KvnMallette.Touche", 0, y, part > 0 and ETINCELLE or CRAIE_FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

	local gx, gy, gl = x + MARGE_X, y0 + h - 15, l - 2 * MARGE_X
	draw.RoundedBox(3, gx, gy, gl, 6, TURQUOISE_FOND)
	if part > 0 then draw.RoundedBox(3, gx, gy, math.max(gl * part, 6), 6, ETINCELLE) end
end

local function etiquette(f, ex, ey, ez)
	local dx, dy, dz = ex - f.x, ey - f.y, ez - f.zc
	local plan = dx * dx + dy * dy
	local d = math.sqrt(plan + dz * dz)
	if d >= ETIQ.nul then return end
	local alpha = d <= ETIQ.plein and 1 or (ETIQ.nul - d) / (ETIQ.nul - ETIQ.plein)
	if alpha < 0.02 then return end

	POS.x, POS.y, POS.z = f.x, f.y, f.z
	if f.avance > 0 and plan > 1 then
		local k = f.avance / math.sqrt(plan)
		POS.x, POS.y = f.x + dx * k, f.y + dy * k
	end

	ANG.y = math.deg(math.atan2(dy, dx)) + 90

	local l, h = f.l, f.h
	local x, y = -l / 2, -h
	cam.Start3D2D(POS, ANG, ETIQ.echelle)
		surface.SetAlphaMultiplier(alpha * FOND)
		draw.RoundedBox(RAYON + LISERE, x - LISERE, y - LISERE, l + 2 * LISERE, h + 2 * LISERE, TURQUOISE)
		draw.RoundedBox(RAYON, x, y, l, h, ENCRE)
		surface.SetAlphaMultiplier(alpha)
		draw.SimpleText(f.nom, "KvnMallette.Titre", 0, y + MARGE_HAUT, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		if f.fam ~= "" then
			draw.SimpleText(f.fam, "KvnMallette.Touche", 0, y + MARGE_HAUT + f.hNom + INTERLIGNE, LAGON, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
		if f.posee and d < ETIQ.aide then aide(f.posee, alpha, LISERE + 10) end
	cam.End3D2D()
	surface.SetAlphaMultiplier(1)
end



hook.Add("PostDrawTranslucentRenderables", "kvn_mallette_etiquette", function(profondeur, ciel, ciel3d)
	if profondeur or ciel or ciel3d or nListe == 0 or imageListe ~= FrameNumber() then return end
	if render.GetRenderTarget() ~= nil then return end
	local oeil = EyePos()
	local ex, ey, ez = oeil.x, oeil.y, oeil.z
	for i = 1, nListe do etiquette(liste[i], ex, ey, ez) end
end)

