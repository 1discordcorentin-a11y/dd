-- oink.industries
-- lua source: addons/kvn_bateaux/lua/entities/kvn_xmax_gendarmerie.lua




















AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "glide_2023xmax"
ENT.PrintName = "Yamaha XMAX Gendarmerie"
ENT.Author = "KAVEN"
ENT.GlideCategory = "Tcars"
ENT.Spawnable = true
ENT.AdminOnly = true

DEFINE_BASECLASS("glide_2023xmax")


local BLEU = Color(28, 74, 168)


ENT.CanSwitchSiren = true

if SERVER then
	AddCSLuaFile("kvn_bateaux/cl_xmax_gn_maillage.lua")
	AddCSLuaFile("kvn_bateaux/cl_xmax_gn_gyro.lua")

	function ENT:CreateFeatures()
		BaseClass.CreateFeatures(self)
		self:SetColor(BLEU)
	end
end

if CLIENT then


	ENT.SirenLoopSound = "svmod/siren/french_gendarmerie.wav"
	ENT.SirenLoopAltSound = "glide/horns/car_horn_light_1.wav"
	ENT.SirenInterruptSound = "buttons/lightswitch2.wav"
	ENT.SirenVolume = 0.8
	ENT.SirenCycle = 0.9



	ENT.KvnVolumeMoteur = 0.5
	function ENT:OnCreateEngineStream(stream)
		BaseClass.OnCreateEngineStream(self, stream)
		stream.volume = (stream.volume or 1) * self.KvnVolumeMoteur
		stream.updateWebJSON = nil
	end









	local GYRO
	local function lireGyro()
		if GYRO ~= nil then return GYRO end
		local ok, g = pcall(include, "kvn_bateaux/cl_xmax_gn_gyro.lua")
		GYRO = ok and istable(g) and g or false
		return GYRO
	end
	local FEU = Color(30, 80, 255)
	local DUREE = 0.08
	local ECLATS = { feu1 = { 0.00, 0.13 }, feu2 = { 0.50, 0.63 } }
	local AVANT, ARRIERE = Vector(1, 0, 0), Vector(-1, 0, 0)
	local function feu(pos, dir, t, lumiere, taille)
		return { offset = pos, dir = dir, time = t, duration = DUREE, color = FEU, size = taille or 38, lightRadius = lumiere or 0 }
	end

	local function lumieresGyro(c)
		local function v(k) return Vector(c[k][1], c[k][2], c[k][3]) end
		local l = {}
		for groupe, cote in pairs({ feu1 = "1", feu2 = "2" }) do
			for k, t in ipairs(ECLATS[groupe]) do
				table.insert(l, feu(v("dome" .. cote), nil, t, k == 1 and 200, 48))
				table.insert(l, feu(v("avant" .. cote), AVANT, t, k == 1 and 140, 34))
			end
		end
		return l
	end
	do
		ENT.SirenLights = {
			feu(Vector(35.6, 9.5, 23.5), AVANT, 0.00, 160), feu(Vector(35.6, 9.5, 23.5), AVANT, 0.13),
			feu(Vector(-44.4, 3.5, 28), ARRIERE, 0.25, 160), feu(Vector(-44.4, 3.5, 28), ARRIERE, 0.38),
			feu(Vector(35.6, -9.5, 23.5), AVANT, 0.50, 160), feu(Vector(35.6, -9.5, 23.5), AVANT, 0.63),
			feu(Vector(-44.4, -3.5, 28), ARRIERE, 0.75, 160), feu(Vector(-44.4, -3.5, 28), ARRIERE, 0.88),
		}
	end



	local MATERIAUX = {
		flancs = Material("kaven/xmax_gn/flancs"),
		face = Material("kaven/xmax_gn/face"),
		peinture = Material("kaven/xmax_gn/peinture"),
	}

	local DISTANCE = 2500 ^ 2


	local livree

	local function construire(g)
		local v, idx = g.v, g.i
		local m = Mesh()
		mesh.Begin(m, MATERIAL_TRIANGLES, #idx / 3)
		local ok, err = pcall(function()
			for k = 1, #idx do
				local b = (idx[k] - 1) * 8
				mesh.Position(Vector(v[b + 1], v[b + 2], v[b + 3]))
				mesh.Normal(Vector(v[b + 4], v[b + 5], v[b + 6]))
				mesh.TexCoord(0, v[b + 7], v[b + 8])
				mesh.Color(255, 255, 255, 255)
				mesh.AdvanceVertex()
			end
		end)
		mesh.End()
		if not ok then
			m:Destroy()
			error(err)
		end
		return m
	end

	local function charger()
		if livree ~= nil then return livree end
		livree = false

		if MATERIAUX.flancs:IsError() or MATERIAUX.face:IsError() then return livree end
		local ok, donnees = pcall(include, "kvn_bateaux/cl_xmax_gn_maillage.lua")
		if not ok or not istable(donnees) then return livree end
		local poses, groupes = {}, {}
		for nom, p in pairs(donnees.pose) do
			poses[nom] = Matrix({
				{ p[1], p[2], p[3], p[4] }, { p[5], p[6], p[7], p[8] }, { p[9], p[10], p[11], p[12] }, { 0, 0, 0, 1 },
			})
		end
		for _, g in ipairs(donnees.groupes) do
			local okm, m = pcall(construire, g)
			if okm then groupes[#groupes + 1] = { os = g.os, pose = poses[g.os], mat = MATERIAUX[g.mat], peinture = g.mat == "peinture", mesh = m } end
		end
		livree = { groupes = groupes }
		return livree
	end




	local DIRECTIONS = {
		[0] = Vector(1, 0, 0), [1] = Vector(-1, 0, 0), [2] = Vector(0, 1, 0),
		[3] = Vector(0, -1, 0), [4] = Vector(0, 0, 1), [5] = Vector(0, 0, -1),
	}

	local function eclairer(centre)
		render.SuppressEngineLighting(true)
		for i, dir in pairs(DIRECTIONS) do
			local c = render.ComputeLighting(centre, dir) + render.ComputeDynamicLighting(centre, dir)
			render.SetModelLighting(i, c.x, c.y, c.z)
		end
	end

	local function dessinerLivree(self)
		if EyePos():DistToSqr(self:GetPos()) > DISTANCE then return end
		local l = charger()
		if not l then return end
		eclairer(self:WorldSpaceCenter())
		local couleur = self:GetColor()
		for _, g in ipairs(l.groupes) do
			local os = self:LookupBone(g.os)
			local mtx = os and self:GetBoneMatrix(os)
			if mtx and g.pose then
				if g.peinture then
					render.SetColorModulation(couleur.r / 255, couleur.g / 255, couleur.b / 255)
				else
					render.SetColorModulation(1, 1, 1)
				end
				cam.PushModelMatrix(mtx * g.pose)
				render.SetMaterial(g.mat)
				g.mesh:Draw()
				cam.PopModelMatrix()
			end
		end
		render.SetColorModulation(1, 1, 1)
		render.SuppressEngineLighting(false)
	end









	local MAT_GYRO = CreateMaterial("kvn_xmax_gn_gyro", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$vertexcolor"] = 1 })
	local DISTANCE_GYRO = 5000 ^ 2
	local COULEURS = { noir = { 9, 9, 11 }, chrome = { 150, 150, 158 }, eteint = { 20, 42, 128 }, allume = { 120, 182, 255 } }
	local SOLEIL = Vector(-0.35, 0.45, 0.82):GetNormalized()
	local gyro, feuxGyro



	local ORDRE = { 0, 1, 2, 0, 2, 1 }
	local function construireGyro(v, couleur, plein)
		local m = Mesh()
		local n = math.floor(#v / 18)
		mesh.Begin(m, MATERIAL_TRIANGLES, n * 2)
		local ok, err = pcall(function()
			for t = 0, n - 1 do
				for _, j in ipairs(ORDRE) do
					local k = t * 18 + j * 6 + 1
					local normale = Vector(v[k + 3], v[k + 4], v[k + 5])
					local r, g, b = couleur[1], couleur[2], couleur[3]
					if plein then

						local h = math.max(0, normale.z) * 0.4
						r, g, b = r + (255 - r) * h, g + (255 - g) * h, b + (255 - b) * h
					else
						local f = 0.45 + 0.55 * math.max(0, normale:Dot(SOLEIL))
						r, g, b = r * f, g * f, b * f
					end
					mesh.Position(Vector(v[k], v[k + 1], v[k + 2]))
					mesh.Normal(normale)
					mesh.TexCoord(0, 0, 0)
					mesh.Color(r, g, b, 255)
					mesh.AdvanceVertex()
				end
			end
		end)
		mesh.End()
		if not ok then
			m:Destroy()
			error(err)
		end
		return m
	end

	local function chargerGyro()
		if gyro ~= nil then return gyro end
		gyro = false
		local GYRO = lireGyro()
		if not GYRO then return gyro end
		if istable(GYRO.centres) then
			local classe = scripted_ents.GetStored("kvn_xmax_gendarmerie")
			local okl, l = pcall(lumieresGyro, GYRO.centres)
			if okl then
				feuxGyro = l
				if classe and istable(classe.t) then classe.t.SirenLights = l end
			end
		end
		local m = {}
		for nom, quoi in pairs({ noir = { "noir", "noir" }, chrome = { "chrome", "chrome" }, feu1 = { "feu1", "eteint" },
			feu2 = { "feu2", "eteint" }, feu1_plein = { "feu1", "allume", true }, feu2_plein = { "feu2", "allume", true } }) do
			local v = GYRO[quoi[1]]
			if istable(v) and #v >= 18 then
				local ok, x = pcall(construireGyro, v, COULEURS[quoi[2]], quoi[3])
				if ok then m[nom] = x end
			end
		end
		gyro = m
		return gyro
	end


	local function allume(self, groupe)
		if (self:GetSirenState() or 0) < 1 then return false end
		local cycle = self.SirenCycle or 0.9
		local t = (CurTime() % cycle) / cycle
		for _, debut in ipairs(ECLATS[groupe]) do
			if t > debut and t < debut + DUREE then return true end
		end
		return false
	end

	local function dessinerGyro(self)
		if EyePos():DistToSqr(self:GetPos()) > DISTANCE_GYRO then return end
		local g = chargerGyro()
		if not g then return end

		if feuxGyro and self.SirenLights ~= feuxGyro then self.SirenLights = feuxGyro end
		cam.PushModelMatrix(self:GetWorldTransformMatrix())
		render.SetMaterial(MAT_GYRO)
		if g.noir then g.noir:Draw() end
		if g.chrome then g.chrome:Draw() end
		for _, nom in ipairs({ "feu1", "feu2" }) do
			local x = allume(self, nom) and g[nom .. "_plein"] or g[nom]
			if x then x:Draw() end
		end
		cam.PopModelMatrix()
	end




	function ENT:Draw(flags)
		self:DrawModel(flags)
		dessinerLivree(self)
		dessinerGyro(self)
	end
end

