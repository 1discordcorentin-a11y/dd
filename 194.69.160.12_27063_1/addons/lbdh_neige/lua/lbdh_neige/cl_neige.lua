-- oink.industries
-- lua source: addons/lbdh_neige/lua/lbdh_neige/cl_neige.lua
-- LBDH Neige : côté client
-- Sol et toits : chaque matériau listé dans sh_config reçoit sa texture enneigée, préparée
-- à l'avance selon la zone (posée une seule fois : aucun coût par image). Végétation : simple teinte de ses matériaux. Chute de neige :
-- flocons légers autour du joueur, sans collision par flocon (la hauteur du sol de chaque
-- case de 128 unités est mesurée une seule fois puis gardée).

local N = LBDH_Neige

local cvFlocons = CreateClientConVar("lbdh_neige_flocons", "2", true, false,
	"Chute de neige affichée : 0 aucune, 1 légère, 2 normale, 3 dense", 0, 3)

local QUALITE = { [0] = 0, [1] = 0.5, [2] = 1, [3] = 1.6 }

-- gardés dans LBDH_Neige pour survivre à un rechargement du fichier
N.Etat = N.Etat or { niveau = -1, sol = false }
local etat = N.Etat

---------------------------------------------------------------------------
-- Matériaux : sauvegarde des valeurs d'origine et remise en état
---------------------------------------------------------------------------

N.Originaux = N.Originaux or {}

local function Origine(nom)
	local o = N.Originaux[nom]
	if not o then
		o = { tex = {}, flottants = {}, vecteurs = {} }
		N.Originaux[nom] = o
	end
	return o
end

local function PoserTexture(nom, mat, param, rt)
	local o = Origine(nom)
	if o.tex[param] == nil then
		o.tex[param] = mat:GetTexture(param) or false
	end
	mat:SetTexture(param, rt)
end

local function PoserTeinte(nom, mat, teinte)
	local shader = mat:GetShader() or ""
	local param = string.find(shader, "VertexLit", 1, true) and "$color2" or "$color"
	local o = Origine(nom)
	if o.vecteurs[param] == nil then
		o.vecteurs[param] = mat:GetVector(param) or Vector(1, 1, 1)
	end
	mat:SetVector(param, teinte)
end

local function Restaurer()
	for nom, o in pairs(N.Originaux) do
		local mat = Material(nom)
		for param, tex in pairs(o.tex) do
			if tex then mat:SetTexture(param, tex) end
		end
		for param, v in pairs(o.flottants) do
			mat:SetFloat(param, v)
		end
		for param, v in pairs(o.vecteurs) do
			mat:SetVector(param, v)
		end
	end
	N.Originaux = {}
end

-- Matériaux des modèles de végétation (lus une fois, en créant puis supprimant un modèle client)
local vegetationMats

local function MateriauxVegetation(cfg)
	if vegetationMats then return vegetationMats end
	vegetationMats = {}

	local vus = {}
	for _, mdl in ipairs(cfg.vegetation or {}) do
		if util.IsValidModel(mdl) then
			local ent = ClientsideModel(mdl, RENDERGROUP_OTHER)
			if IsValid(ent) then
				for _, nom in ipairs(ent:GetMaterials() or {}) do
					nom = string.lower(nom)
					if not vus[nom] then
						vus[nom] = true
						vegetationMats[#vegetationMats + 1] = nom
					end
				end
				ent:Remove()
			end
		end
	end

	return vegetationMats
end

local function EstChamp(nom)
	for _, motif in ipairs(N.MotifChamps or {}) do
		if string.find(nom, motif, 1, true) then return true end
	end
	return false
end

local function EstEcorce(nom)
	return string.find(nom, "bark", 1, true) or string.find(nom, "trunk", 1, true)
		or string.find(nom, "wood", 1, true) or string.find(nom, "branch", 1, true)
		or string.find(nom, "ecorce", 1, true)
end

-- Reflets (« $envmap ») : sur une texture enneigée ils donnent un aspect de marbre mouillé
local function EteindreReflets(nom, mat)
	if not mat:GetString("$envmap") then return end
	local o = Origine(nom)
	if o.vecteurs["$envmaptint"] == nil then
		o.vecteurs["$envmaptint"] = mat:GetVector("$envmaptint") or Vector(1, 1, 1)
	end
	mat:SetVector("$envmaptint", Vector(0.04, 0.04, 0.05))
end

local function Enneiger(cfg)
	for nom, params in pairs(cfg.sols) do
		local mat = Material(nom)
		if not mat:IsError() then
			for param, tex in pairs(params) do
				if N.TexturePresente(tex) then PoserTexture(nom, mat, param, tex) end
			end

			-- le « detail » de certains sols (cailloux, herbe) se verrait par-dessus la neige
			local detail = mat:GetFloat("$detailblendfactor")
			if detail and detail > 0 then
				local o = Origine(nom)
				if o.flottants["$detailblendfactor"] == nil then
					o.flottants["$detailblendfactor"] = detail
				end
				mat:SetFloat("$detailblendfactor", 0)
			end

			EteindreReflets(nom, mat)
		end
	end

	for nom, tex in pairs(cfg.toits) do
		local mat = Material(nom)
		if not mat:IsError() and N.TexturePresente(tex) then
			PoserTexture(nom, mat, "$basetexture", tex)
			EteindreReflets(nom, mat)
		end
	end

	for _, nom in ipairs(MateriauxVegetation(cfg)) do
		local mat = Material(nom)
		if not mat:IsError() then
			local teinte = N.TeinteFeuillage
			if EstChamp(nom) then
				teinte = N.TeinteChamps
			elseif EstEcorce(nom) then
				teinte = N.TeinteEcorce
			end
			PoserTeinte(nom, mat, teinte)
		end
	end

	if cfg.detail then
		local mat = Material(cfg.detail)
		if not mat:IsError() then
			PoserTeinte(cfg.detail, mat, N.TeinteDetail)
		end
	end
end

---------------------------------------------------------------------------
-- Brouillard d'hiver
---------------------------------------------------------------------------

local brouillard

local function Brouillard()
	if not brouillard then return end
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(brouillard.debut)
	render.FogEnd(brouillard.fin)
	render.FogMaxDensity(brouillard.densite)
	render.FogColor(brouillard.couleur.r, brouillard.couleur.g, brouillard.couleur.b)
	return true
end

local function BrouillardCiel(echelle)
	if not brouillard then return end
	render.FogMode(MATERIAL_FOG_LINEAR)
	render.FogStart(brouillard.debut * echelle)
	render.FogEnd(brouillard.fin * echelle)
	render.FogMaxDensity(brouillard.densite)
	render.FogColor(brouillard.couleur.r, brouillard.couleur.g, brouillard.couleur.b)
	return true
end

local function RegleBrouillard(niveau)
	brouillard = N.Brouillard[niveau]
	if brouillard then
		hook.Add("SetupWorldFog", "lbdh_neige", Brouillard)
		hook.Add("SetupSkyboxFog", "lbdh_neige", BrouillardCiel)
	else
		hook.Remove("SetupWorldFog", "lbdh_neige")
		hook.Remove("SetupSkyboxFog", "lbdh_neige")
	end
end

---------------------------------------------------------------------------
-- Chute de neige
---------------------------------------------------------------------------

local CASE = 128
local RAYON = 1100
local DUREE_MAX = 11

local cases = {}
local budgetCases = 0
local emetteur
local matFlocon
local reliquat = 0
local chute

local function MateriauFlocon()
	if matFlocon then return matFlocon end
	for _, nom in ipairs({ "particle/snow", "particle/particle_glow_04", "sprites/light_glow02_add" }) do
		local m = Material(nom)
		if not m:IsError() then
			matFlocon = m
			return m
		end
	end
	matFlocon = Material("sprites/light_glow02_add")
	return matFlocon
end

local MASQUE = bit.bor(MASK_SOLID_BRUSHONLY, MASK_WATER)

-- Hauteur du premier obstacle sous le ciel (toit, sol, eau) pour une case, mesurée une fois
local function Case(x, y, plafond)
	local cx, cy = math.floor(x / CASE), math.floor(y / CASE)
	local cle = cx * 65536 + cy
	local c = cases[cle]
	if c ~= nil then return c end
	if budgetCases <= 0 then return nil end
	budgetCases = budgetCases - 1

	local px, py = (cx + 0.5) * CASE, (cy + 0.5) * CASE
	c = false

	for essai = 0, 7 do
		local z = plafond - essai * 128
		local tr = util.TraceLine({
			start = Vector(px, py, z),
			endpos = Vector(px, py, z - 6000),
			mask = MASQUE,
		})

		if not tr.StartSolid then
			if tr.Hit and not tr.HitSky then
				c = { sol = tr.HitPos.z, ciel = z }
			end
			break
		end
	end

	cases[cle] = c
	return c
end

local function Flocons()
	local cfg = N.ConfigCarte()
	local ply = LocalPlayer()
	if not cfg or not chute or not IsValid(ply) then return end

	local qualite = QUALITE[cvFlocons:GetInt()] or 1
	if qualite <= 0 then return end

	local oeil = ply:EyePos()
	if not emetteur then
		emetteur = ParticleEmitter(oeil, false)
		if not emetteur then return end
	end
	emetteur:SetPos(oeil)

	budgetCases = 30

	reliquat = reliquat + chute.debit * qualite * FrameTime()
	local nombre = math.floor(reliquat)
	reliquat = reliquat - nombre
	if nombre <= 0 then return end
	nombre = math.min(nombre, 60)

	-- on fait tomber la neige en avance sur le déplacement du joueur, et en amont du vent
	local centre = oeil + ply:GetVelocity() * 0.8
	local mat = MateriauFlocon()

	for _ = 1, nombre do
		local ang = math.Rand(0, math.pi * 2)
		local dist = RAYON * math.sqrt(math.Rand(0, 1))
		local vz = math.Rand(chute.chuteMin, chute.chuteMax)
		local hauteur = math.Rand(250, 700)
		local duree = hauteur / vz
		local x = centre.x + math.cos(ang) * dist - chute.vent.x * duree * 0.5
		local y = centre.y + math.sin(ang) * dist - chute.vent.y * duree * 0.5

		local c = Case(x, y, cfg.plafond)
		if c then
			local z = math.min(oeil.z + hauteur, c.ciel - 8)
			local tombe = z - c.sol
			if tombe > 16 then
				duree = math.min(tombe / vz, DUREE_MAX)
				local p = emetteur:Add(mat, Vector(x, y, c.sol + duree * vz))
				if p then
					local t = chute.turbulence
					p:SetVelocity(Vector(chute.vent.x + math.Rand(-t, t), chute.vent.y + math.Rand(-t, t), -vz))
					p:SetDieTime(duree)
					p:SetStartAlpha(230)
					p:SetEndAlpha(230)
					local taille = math.Rand(chute.tailleMin, chute.tailleMax)
					p:SetStartSize(taille)
					p:SetEndSize(taille)
					p:SetRoll(math.Rand(0, 360))
					p:SetRollDelta(math.Rand(-2, 2))
					p:SetColor(255, 255, 255)
					p:SetAirResistance(0)
					p:SetGravity(vector_origin)
					p:SetCollide(false)
				end
			end
		end
	end
end

local function RegleChute(niveau)
	chute = N.Chute[niveau]
	if chute and cvFlocons:GetInt() > 0 then
		hook.Add("Think", "lbdh_neige", Flocons)
	else
		hook.Remove("Think", "lbdh_neige")
		if emetteur then
			emetteur:Finish()
			emetteur = nil
		end
	end
end

cvars.AddChangeCallback("lbdh_neige_flocons", function()
	if etat.niveau >= 0 then RegleChute(etat.niveau) end
end, "lbdh_neige")

---------------------------------------------------------------------------
-- Application du niveau choisi par le serveur
---------------------------------------------------------------------------

local function Appliquer(niveau)
	local cfg = N.ConfigCarte()
	if not cfg then niveau = 0 end

	etat.niveau = niveau

	if niveau > 0 and not etat.sol then
		Enneiger(cfg)
		etat.sol = true
	elseif niveau <= 0 and etat.sol then
		Restaurer()
		etat.sol = false
	end

	RegleBrouillard(niveau)
	RegleChute(niveau)
end

timer.Create("lbdh_neige", 1, 0, function()
	local niveau = N.Niveau()
	if niveau ~= etat.niveau then
		Appliquer(niveau)
	end
end)

