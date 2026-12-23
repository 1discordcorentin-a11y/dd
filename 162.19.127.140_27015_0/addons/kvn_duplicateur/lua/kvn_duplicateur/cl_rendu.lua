-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/kvn_duplicateur/cl_rendu.lua












local C = KvnDupe.Config
local F = KvnDupe.Format
local D = KvnDupe


if D.ViderApercu then D.ViderApercu() end

local MENTHE = Color(127, 232, 220)
local LAGON = Color(34, 201, 190)
local CORAIL = Color(240, 106, 90)
local APERCU_OK = Color(150, 240, 228, 150)
local APERCU_NON = Color(240, 106, 90, 150)


local TRAIT = CreateMaterial("kvn_dupe_trait", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1, ["$translucent"] = 1,
})
local TRAIT_DEVANT = CreateMaterial("kvn_dupe_trait_devant", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1, ["$translucent"] = 1,
	["$ignorez"] = 1,
})

local SEG = 72
local COS, SIN = {}, {}
for i = 0, SEG do
	local a = i / SEG * math.pi * 2
	COS[i], SIN[i] = math.cos(a), math.sin(a)
end

local V = Vector()

local function sommet(x, y, z, r, g, b, a)
	V:SetUnpacked(x, y, z)
	mesh.Position(V)
	mesh.Color(r, g, b, a)
	mesh.AdvanceVertex()
end


local function anneau(mat, cx, cy, z, r0, r1, c, a)
	render.SetMaterial(mat)
	mesh.Begin(MATERIAL_QUADS, SEG)
	local r, g, b = c.r, c.g, c.b
	for i = 0, SEG - 1 do
		local c0, s0, c1, s1 = COS[i], SIN[i], COS[i + 1], SIN[i + 1]
		sommet(cx + c0 * r0, cy + s0 * r0, z, r, g, b, a)
		sommet(cx + c0 * r1, cy + s0 * r1, z, r, g, b, a)
		sommet(cx + c1 * r1, cy + s1 * r1, z, r, g, b, a)
		sommet(cx + c1 * r0, cy + s1 * r0, z, r, g, b, a)
	end
	mesh.End()
end


local function voile(mat, cx, cy, z, rayon, hauteur, c, a)
	render.SetMaterial(mat)
	mesh.Begin(MATERIAL_QUADS, SEG)
	local r, g, b = c.r, c.g, c.b
	for i = 0, SEG - 1 do
		local c0, s0, c1, s1 = COS[i], SIN[i], COS[i + 1], SIN[i + 1]
		sommet(cx + c0 * rayon, cy + s0 * rayon, z, r, g, b, a)
		sommet(cx + c0 * rayon, cy + s0 * rayon, z + hauteur, r, g, b, 0)
		sommet(cx + c1 * rayon, cy + s1 * rayon, z + hauteur, r, g, b, 0)
		sommet(cx + c1 * rayon, cy + s1 * rayon, z, r, g, b, a)
	end
	mesh.End()
end




D.Vue = D.Vue or { actif = false, zone = false, touche = false, centre = Vector(), base = Vector(), ang = Angle(),
	ok = false, raison = nil, rayon = C.RayonDefaut, candidats = 0, origine = false }
local Vue = D.Vue

local raisonPlaces, raisonPlacesCle = nil, nil

local function lireVar(nom) return D.Lire(nom) end

local function calculerVue()
	local ply = LocalPlayer()
	Vue.actif = D.OutilActif()
	if not Vue.actif then return end
	local tr = ply:GetEyeTrace()
	Vue.touche = tr.Hit and true or false
	Vue.centre:Set(tr.HitPos)
	Vue.zone = D.ModeZone()
	Vue.rayon = F.Rayon(D.Lire("rayon"))

	local c = D.Presse
	if not c or Vue.zone then
		Vue.ok, Vue.raison = false, nil
		return
	end
	local base, ang, origine = D.PointDeCollage(c, tr.HitPos, D.LireReglages(lireVar))
	Vue.base:Set(base)
	Vue.ang:Set(ang)
	Vue.origine = origine

	local ok, raison = true, nil
	if D.Progres then
		ok, raison = false, "Collage en cours"
	elseif not origine and not tr.Hit then
		ok, raison = false, "Vise le sol ou un mur"
	elseif not D.APortee(base, ply:GetPos()) then
		ok, raison = false, origine and "Trop loin de l'endroit d'origine : rapproche-toi" or "Trop loin : rapproche-toi"
	else
		local restantes, poses = D.PlacesRestantes()
		local props = c.props or #c.objets
		if restantes and props > restantes then
			local cle = props * 100000 + restantes
			if raisonPlacesCle ~= cle then
				raisonPlacesCle = cle
				raisonPlaces = string.format("Il te manque %d place%s de props (%d posés sur %d)",
					props - restantes, props - restantes > 1 and "s" or "", poses, D.Joueur.limite)
			end
			ok, raison = false, raisonPlaces
		end
	end
	Vue.ok, Vue.raison = ok, raison
end



local fantomes = {}
local tetePos, teteAng
local aFaire, aFaireRang
local versionVue = -1
local visibles = false
local couleurOk = nil
local existe = {}
D.ApercuPartiel = false

function D.ViderApercu()
	for _, f in ipairs(fantomes) do
		if IsValid(f.ent) then f.ent:Remove() end
	end
	fantomes = {}
	aFaire, tetePos, teteAng = nil, nil, nil
	couleurOk = nil
end

local function preparerApercu()
	D.ViderApercu()
	versionVue = D.Version
	D.ApercuPartiel = false
	local c = D.Presse
	if not c then return end
	local n = #c.objets
	local pas = math.max(1, math.ceil(n / C.ApercuMax))
	D.ApercuPartiel = pas > 1
	aFaire, aFaireRang = {}, 1
	for i = 1, n, pas do aFaire[#aFaire + 1] = c.objets[i] end
end

local function creerFantome(o)
	local m = o.modele
	if existe[m] == nil then existe[m] = file.Exists(m, "GAME") end
	if not existe[m] then return end
	local ent = ClientsideModel(m, RENDERGROUP_TRANSLUCENT)
	if not IsValid(ent) then return end
	ent:SetNoDraw(not visibles)
	ent:DrawShadow(false)
	ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
	ent:SetColor(couleurOk == false and APERCU_NON or APERCU_OK)
	if o.skin then ent:SetSkin(o.skin) end
	if o.corps then
		for i, v in ipairs(o.corps) do ent:SetBodygroup(i - 1, v) end
	end
	if o.matiere then ent:SetMaterial(o.matiere) end

	local pos, ang = Vector(o.pos[1], o.pos[2], o.pos[3]), Angle(o.ang[1], o.ang[2], o.ang[3])
	local f = { ent = ent }
	if not tetePos then
		tetePos, teteAng = pos, ang
	else
		f.lp, f.la = WorldToLocal(pos, ang, tetePos, teteAng)
		ent:SetParent(fantomes[1].ent)
		ent:SetLocalPos(f.lp)
		ent:SetLocalAngles(f.la)
	end
	fantomes[#fantomes + 1] = f
end

local function montrer(oui)
	if visibles == oui then return end
	visibles = oui
	for _, f in ipairs(fantomes) do
		if IsValid(f.ent) then f.ent:SetNoDraw(not oui) end
	end
end

local function teinter(ok)
	if couleurOk == ok then return end
	couleurOk = ok
	local col = ok and APERCU_OK or APERCU_NON
	for _, f in ipairs(fantomes) do
		if IsValid(f.ent) then f.ent:SetColor(col) end
	end
end



local candidats, nbCandidats = {}, 0
local prochainReleve = 0
local BAS, HAUT = Vector(), Vector()

local function aMoi(ent, ply, tout)
	if ent:CreatedByMap() then return false end
	if not ent.CPPIGetOwner then return true end
	local o = ent:CPPIGetOwner()
	return o == ply or tout
end

local function releverCandidats()
	local ply = LocalPlayer()
	local c, r = Vue.centre, Vue.rayon
	BAS:SetUnpacked(c.x - r, c.y - r, c.z - C.HauteurMax)
	HAUT:SetUnpacked(c.x + r, c.y + r, c.z + C.HauteurMax)
	local tout = D.Joueur.tout
	local n = 0
	for _, e in ipairs(ents.FindInBox(BAS, HAUT)) do
		if C.Classes[e:GetClass()] and aMoi(e, ply, tout) then
			local p = e:WorldSpaceCenter()
			if F.DansCercle(p.x, p.y, c.x, c.y, r) then
				n = n + 1
				candidats[n] = e
			end
		end
	end
	for i = n + 1, nbCandidats do candidats[i] = nil end
	nbCandidats = n
	Vue.candidats = n
end



local selectionDepuis = 0
hook.Add("KvnDupe_PresseChange", "kvn_dupe_rendu", function()
	selectionDepuis = RealTime()
end)

hook.Add("Think", "kvn_dupe_apercu", function()
	if not D.Presse and #fantomes == 0 and not D.ModeZone() then
		if Vue.actif then Vue.actif = false end
		return
	end
	calculerVue()

	if versionVue ~= D.Version then preparerApercu() end
	if aFaire then
		for _ = 1, C.ApercuParImage do
			local o = aFaire[aFaireRang]
			if not o then aFaire = nil break end
			aFaireRang = aFaireRang + 1
			creerFantome(o)
		end
	end

	local voir = Vue.actif and D.Presse ~= nil and not Vue.zone and (Vue.touche or Vue.origine)
	montrer(voir)
	if voir and fantomes[1] and IsValid(fantomes[1].ent) then
		teinter(Vue.ok)
		local pos, ang = LocalToWorld(tetePos, teteAng, Vue.base, Vue.ang)
		fantomes[1].ent:SetPos(pos)
		fantomes[1].ent:SetAngles(ang)
	end

	if Vue.actif and Vue.zone then
		local t = RealTime()
		if t >= prochainReleve then
			prochainReleve = t + 0.12
			releverCandidats()
		end
	elseif nbCandidats > 0 then
		for i = 1, nbCandidats do candidats[i] = nil end
		nbCandidats = 0
		Vue.candidats = 0
	end
end)

local BOITES_MAX = 200

hook.Add("PostDrawTranslucentRenderables", "kvn_dupe_monde", function(profondeur, ciel)
	if profondeur or ciel or not Vue.actif then return end

	if Vue.zone then
		if not Vue.touche then return end
		local c, r = Vue.centre, Vue.rayon
		local z = c.z + 1.5

		anneau(TRAIT_DEVANT, c.x, c.y, z, r - 3, r + 3, MENTHE, 46)
		voile(TRAIT, c.x, c.y, z, r, 72, LAGON, 70)
		anneau(TRAIT, c.x, c.y, z, 0, r, LAGON, 16)
		anneau(TRAIT, c.x, c.y, z, r - 3, r + 3, MENTHE, 235)
		anneau(TRAIT, c.x, c.y, z, 0, 5, MENTHE, 230)
		for i = 1, math.min(nbCandidats, BOITES_MAX) do
			local e = candidats[i]
			if IsValid(e) then
				render.DrawWireframeBox(e:GetPos(), e:GetAngles(), e:OBBMins(), e:OBBMaxs(), MENTHE, true)
			end
		end
		return
	end


	local age = RealTime() - selectionDepuis
	if D.Presse and age < 8 and #D.Selection > 0 then
		for i = 1, math.min(#D.Selection, BOITES_MAX) do
			local e = Entity(D.Selection[i])
			if IsValid(e) and C.Classes[e:GetClass()] then
				render.DrawWireframeBox(e:GetPos(), e:GetAngles(), e:OBBMins(), e:OBBMaxs(), LAGON, true)
			end
		end
	end


	if D.Presse and (Vue.touche or Vue.origine) then
		local b = Vue.base
		local r = math.max(D.Presse.rayon or 0, 12)
		local col = Vue.ok and MENTHE or CORAIL
		anneau(TRAIT_DEVANT, b.x, b.y, b.z + 1.5, r - 2, r + 2, col, 40)
		anneau(TRAIT, b.x, b.y, b.z + 1.5, r - 2, r + 2, col, 210)
		anneau(TRAIT, b.x, b.y, b.z + 1.5, 0, 4, col, 230)
	end
end)

