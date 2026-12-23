-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_casino.lua








local E = KvnEtoile
local C = E.Config
local L = E.Lieux
local D = E.D




local TEINTES = { "kaven/casino/voute_etoiles", "kaven/casino/voute", "kaven/casino/voute_fond", "kaven/casino/mur_led",
	"kaven/casino/mur_led_fond", "kaven/casino/mur_led_rais", "kaven/casino/lum_or", "kaven/casino/lum_lagon" }
local origines = {}

local function teinter(rouge)
	for _, nom in ipairs(TEINTES) do
		local m = Material(nom)
		if m and not m:IsError() then
			if origines[nom] == nil then origines[nom] = m:GetVector("$color") or Vector(1, 1, 1) end
			if rouge then
				m:SetVector("$color", Vector(1.6, 0.18, 0.16))
			else
				m:SetVector("$color", origines[nom])
			end
		end
	end
end

local alerte = false
E.SurEtat.casino = function(et)
	local doit = et.phase == "casse"
	if doit ~= alerte then
		alerte = doit
		teinter(doit)

		if doit and E.MonRole() then E.Musique("alerte") elseif not doit then E.Musique(nil) end
	end
end



local prochaineSirene = 0


local SIRENE = CreateClientConVar("kvn_etoile_sirene", "1", true, false, "0 : coupe la sirène du braquage du casino")
hook.Add("Think", "KvnEtoile_Gyrophares", function()
	if not alerte then return end
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local centre = L.casino.centre
	local loin = moi:GetPos():DistToSqr(centre) > 3500 * 3500
	if CurTime() >= prochaineSirene then
		prochaineSirene = CurTime() + (E.FichierSon("sirene") == "kvn_etoile/sirene.mp3" and 3.9 or 1.6)
		if not loin and SIRENE:GetBool() then
			for _, p in ipairs(L.alarmes or {}) do E.Son("sirene", p, 110, 0.7) end
		end
	end
	if loin then return end
	for i, p in ipairs(L.alarmes or {}) do
		local l = DynamicLight(0x4B00 + i)
		if l then
			local f = (math.sin(CurTime() * 7 + i * 2) + 1) / 2
			l.pos = p
			l.r, l.g, l.b = 255, 30, 20
			l.brightness = 2 + f * 3
			l.Decay = 1000
			l.Size = 700 + f * 300
			l.DieTime = CurTime() + 0.2
		end
	end
end)






hook.Add("KavenCacherPorte", "KvnEtoile", function(ent)
	if E.Etat.phase ~= "casse" then return end
	local s = L.casino and L.casino.salle
	if not s then return end
	local p = ent:GetPos()
	if p.x > s.min.x - 96 and p.x < s.max.x + 96 and p.y > s.min.y - 96 and p.y < s.max.y + 96 and p.z > s.min.z - 32 and p.z < s.max.z then
		return true
	end
end)



local blanc = Material("models/debug/debugwhite")
local function dessinerRideau(ent)
	local f = ent:Ferme()
	if f <= 0 then return end
	local bmin, bmax = ent:GetBMin(), ent:GetBMax()
	local haut = bmax.z
	local hauteur = (bmax.z - bmin.z) * f
	local largeur = bmax.x - bmin.x
	local y = (bmin.y + bmax.y) / 2
	local cx = (bmin.x + bmax.x) / 2
	local lame = 12
	render.SetMaterial(blanc)
	local n = math.ceil(hauteur / lame)
	for i = 0, n - 1 do
		local z1 = haut - i * lame
		local z0 = math.max(haut - hauteur, z1 - lame)
		local clair = (i % 2 == 0) and 150 or 118
		render.DrawBox(Vector(cx, y, (z0 + z1) / 2), angle_zero, Vector(-largeur / 2, -3, -(z1 - z0) / 2),
			Vector(largeur / 2, 3, (z1 - z0) / 2), Color(clair, clair + 4, clair + 10))
	end

	local zb = haut - hauteur
	render.DrawBox(Vector(cx, y + 4, zb + 5), angle_zero, Vector(-largeur / 2, -4, -5), Vector(largeur / 2, 4, 5), Color(255, 196, 40))
end



local modelesRideaux = {}
local function lieuDe(ent)
	local bmin = ent:GetBMin()
	for _, r in ipairs(L.rideaux or {}) do
		if r.min:DistToSqr(bmin) < 4 then return r end
	end
	return nil
end

local function dessinerModeleRideau(ent, r)
	local f = ent:Ferme()
	if f <= 0 then return true end
	local m = modelesRideaux[r.modele]
	if m == nil then
		m = file.Exists(r.modele, "GAME") and ClientsideModel(r.modele, RENDERGROUP_OPAQUE) or false
		if m then m:SetNoDraw(true) end
		modelesRideaux[r.modele] = m
	end
	if not m then return false end
	local bas = Vector((r.min.x + r.max.x) / 2, (r.min.y + r.max.y) / 2, r.min.z + (1 - f) * (r.max.z - r.min.z))
	m:SetPos(bas)
	m:SetAngles(angle_zero)
	m:SetupBones()
	local vieux = render.EnableClipping(true)
	render.PushCustomClipPlane(Vector(0, 0, -1), -r.max.z)
	m:DrawModel()
	render.PopCustomClipPlane()
	render.EnableClipping(vieux)
	return true
end






local rideaux, rideauxJusque = {}, 0
hook.Add("PostDrawOpaqueRenderables", "KvnEtoile_Rideaux", function(profondeur, ciel, ciel3d)
	if ciel3d then return end
	local maintenant = RealTime()
	if maintenant >= rideauxJusque then
		rideaux, rideauxJusque = ents.FindByClass("kvn_etoile_rideau"), maintenant + 1
	end
	for _, ent in ipairs(rideaux) do
		if IsValid(ent) then
			local r = lieuDe(ent)
			if not (r and r.modele and dessinerModeleRideau(ent, r)) then dessinerRideau(ent) end
		end
	end
end)


E.SurMoment.bouclage = function(t)

	local duree = t.duree or C.Bouclage
	local fois = math.max(1, math.floor(duree / 5.8))
	timer.Create("KvnEtoile_SonRideaux", 5.8, fois, function()
		for _, r in ipairs(L.rideaux or {}) do E.Son("rideau", (r.min + r.max) / 2, 95, 0.8) end
	end)
	for _, r in ipairs(L.rideaux or {}) do E.Son("rideau", (r.min + r.max) / 2, 95, 0.8) end
	timer.Simple(duree, function()
		for _, r in ipairs(L.rideaux or {}) do E.Son("rideau_fin", (r.min + r.max) / 2, 100) end
	end)
end



local modeles = {}
local function modeleClient(cle)
	local m = modeles[cle]
	if m ~= nil then return IsValid(m) and m or nil end
	local chemin = E.Modele(cle)
	if not chemin then modeles[cle] = false return nil end
	m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(m) then modeles[cle] = false return nil end
	m:SetNoDraw(true)
	modeles[cle] = m
	return m
end

local function dessinerSur(ply, cle, os_, decal, angle, echelle)
	local mdl = modeleClient(cle)
	if not mdl then return end
	local b = ply:LookupBone(os_)
	if not b then return end
	local mat = ply:GetBoneMatrix(b)
	if not mat then return end
	local pos, ang = LocalToWorld(decal, angle, mat:GetTranslation(), mat:GetAngles())
	mdl:SetPos(pos)
	mdl:SetAngles(ang)
	mdl:SetModelScale(echelle or 1)
	mdl:SetupBones()
	mdl:DrawModel()
end


local MASQUE_DECAL, MASQUE_ANG = Vector(3.5, -2.5, 0), Angle(-90, -90, 0)
local SAC_DECAL, SAC_ANG = Vector(2, -9, 0), Angle(0, 90, 90)











local MASQUE_ECHELLE, MASQUE_RECUL, MASQUE_BAS = 0.78, 2.1, 0.70
local function dessinerMasque(ply, cle)
	local mdl = modeleClient(cle)
	if not mdl then return end
	local id = ply:LookupAttachment("eyes")
	local a = id and id > 0 and ply:GetAttachment(id)
	if not a then
		dessinerSur(ply, cle, "ValveBiped.Bip01_Head1", MASQUE_DECAL, MASQUE_ANG, MASQUE_ECHELLE)
		return
	end
	local k = ply:GetModelScale() or 1
	local ang = a.Ang
	mdl:SetPos(a.Pos - ang:Forward() * (MASQUE_RECUL * k) - ang:Up() * (MASQUE_BAS * k))
	mdl:SetAngles(ang)
	mdl:SetModelScale(k * MASQUE_ECHELLE)
	mdl:SetupBones()
	mdl:DrawModel()
end

hook.Add("PostPlayerDraw", "KvnEtoile_Porte", function(ply)
	local n = ply:GetNW2Int("KvnEtoileMasque", 0)
	if n > 0 then
		local m = C.Masques[n]
		if m then dessinerMasque(ply, "masque_" .. m.id) end
	end
	local pieces = ply:GetNW2Int("KvnEtoilePieces", 0)
	if pieces > 0 then
		local r = pieces / C.PiecesMax
		local taille = r >= 0.75 and 3 or (r >= 0.375 and 2 or 1)

		dessinerSur(ply, "sac_" .. taille, "ValveBiped.Bip01_Spine2", SAC_DECAL, SAC_ANG, 0.6 + taille * 0.06)
	end
	if ply:GetNW2Bool("KvnEtoileEtoile", false) then
		dessinerSur(ply, "etoile", "ValveBiped.Bip01_Spine2", Vector(10, 16, 0), Angle(0, 90, 90), 0.6)
	end
end)

