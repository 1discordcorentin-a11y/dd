-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/client/laser.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable

local vector_origin = Vector()

local att, angpos, attname, elemname, targetent
local col = Color(255, 0, 0, 255)
local pc
local laserline
local laserdot
local laserFOV = 1.5
local traceres

local render = render
local Material = Material
local ProjectedTexture = ProjectedTexture
local math = math

SWEP.LaserDistance = 12 * 50 -- default 50 feet
SWEP.LaserDistanceVisual = 12 * 4 --default 4 feet

local function IsHolstering(wep)
	if IsValid(wep) and TFA.Enum.HolsterStatus[wep:GetStatus()] then return true end

	return false
end

-- SUNSET PERF 29/10/2026 : capture client du 28/10 22h22 : la couleur du laser (GetNW2Vector, un
-- Vector cree) etait lue a chaque dessin de chaque arme TFA, laser monte ou non, alors que col ne
-- sert qu'une fois le point d'attache du laser trouve. Lue juste avant sa 1re utilisation dans les
-- deux chemins (vue et modele monde) : memes valeurs, col est toujours remise avant d'etre lue.
local function LaserCouleur(ply)
	if ply:IsPlayer() then
		local f = ply.GetNW2Vector or ply.GetNWVector
		pc = f(ply, "TFALaserColor", vector_origin)
		col.r = pc.x
		col.g = pc.y
		col.b = pc.z
	else
		col.r = 255
		col.g = 0
		col.b = 0
	end
end

function SWEP:DrawLaser(is_vm)
	local self2 = GetTable(self)

	if not laserline then
		laserline = Material(self2.LaserLine or "cable/smoke")
	end

	if not laserdot then
		laserdot = Material(self2.LaserDot or "effects/tfalaserdot")
	end

	local ply = ENTITY.GetOwner(self)
	if not IsValid(ply) then return end

	if is_vm then
		if not self2.VMIV(self) then
			self2.CleanLaser(self)

			return
		end

		targetent = self2.OwnerViewModel
		elemname = self2.GetStatL(self, "LaserSight_VElement", self2.GetStatL(self, "LaserSight_Element"))

		local ViewModelElements = self2.GetStatRaw(self, "ViewModelElements", TFA.LatestDataVersion)

		if elemname and ViewModelElements[elemname] and IsValid(ViewModelElements[elemname].curmodel) then
			targetent = ViewModelElements[elemname].curmodel
		end

		att = self2.GetStatL(self, "LaserSightAttachment")
		attname = self2.GetStatL(self, "LaserSightAttachmentName")

		if attname then
			att = targetent:LookupAttachment(attname)
		end

		if (not att) or att <= 0 then
			self2.CleanLaser(self)

			return
		end

		angpos = targetent:GetAttachment(att)

		if not angpos then
			self2.CleanLaser(self)

			return
		end

		if self2.LaserDotISMovement and self2.CLIronSightsProgress > 0 then
			local isang = self2.GetStatL(self, "IronSightsAngle")
			angpos.Ang:RotateAroundAxis(angpos.Ang:Right(), isang.y * (self2.ViewModelFlip and -1 or 1) * self2.CLIronSightsProgress)
			angpos.Ang:RotateAroundAxis(angpos.Ang:Up(), -isang.x * self2.CLIronSightsProgress)
		end

		local localProjAng = select(2, WorldToLocal(vector_origin, angpos.Ang, vector_origin, EyeAngles()))
		localProjAng.p = localProjAng.p * ply:GetFOV() / self2.ViewModelFOV
		localProjAng.y = localProjAng.y * ply:GetFOV() / self2.ViewModelFOV
		local wsProjAng = select(2, LocalToWorld(vector_origin, localProjAng, vector_origin, EyeAngles())) --reprojection for trace angle
		traceres = util.QuickTrace(ply:GetShootPos(), wsProjAng:Forward() * 999999, ply)

		LaserCouleur(ply)

		if not IsValid(ply.TFALaserDot) and not IsHolstering(self) then
			local lamp = ProjectedTexture()
			ply.TFALaserDot = lamp
			lamp:SetTexture(laserdot:GetString("$basetexture"))
			lamp:SetFarZ(self2.LaserDistance) -- How far the light should shine
			lamp:SetFOV(laserFOV)
			lamp:SetPos(angpos.Pos)
			lamp:SetAngles(angpos.Ang)
			lamp:SetBrightness(5)
			lamp:SetNearZ(1)
			lamp:SetEnableShadows(false)
			lamp:Update()
		end

		local lamp = ply.TFALaserDot

		if IsValid(lamp) then
			local lamppos = EyePos() + EyeAngles():Up() * 4
			local ang = (traceres.HitPos - lamppos):Angle()
			self2.laserpos_old = traceres.HitPos
			ang:RotateAroundAxis(ang:Forward(), math.Rand(-180, 180))
			lamp:SetPos(lamppos)
			lamp:SetAngles(ang)
			lamp:SetColor(col)
			lamp:SetFOV(laserFOV * math.Rand(0.9, 1.1))
			lamp:Update()
		end

		return
	end

	local cible, n = self2.SunsetLaserAttache(self, self2)

	if not cible then
		self2.CleanLaser(self)

		return
	end

	self2.SunsetLaserMonde(self, ply, cible, n)
end

-- SUNSET PERF 22/12/2026 : modele et point d'attache du laser vu de l'exterieur (rien = pas de laser monte). Lus a part : le dessin
-- de l'arme (client/mods.lua) les garde dans son plan au lieu de relire 6 stats par dessin de chaque arme, laser ou pas.
function SWEP:SunsetLaserAttache(self2)
	local cible = self
	local nom = self2.GetStatL(self, "LaserSight_WElement", self2.GetStatL(self, "LaserSight_Element"))
	local WorldModelElements = self:GetStatRaw("WorldModelElements", TFA.LatestDataVersion)

	if nom and WorldModelElements and WorldModelElements[nom] and IsValid(WorldModelElements[nom].curmodel) then
		cible = WorldModelElements[nom].curmodel
	end

	local n = self2.GetStatL(self, "LaserSightAttachmentWorld", self2.GetStatL(self, "LaserSightAttachment"))
	local nomAttache = self2.GetStatL(self, "LaserSightAttachmentWorldName", self2.GetStatL(self, "LaserSightAttachmentName"))

	if nomAttache then
		n = cible:LookupAttachment(nomAttache)
	end

	if (not n) or n <= 0 then return end

	return cible, n
end

local trace = {start = Vector(), endpos = Vector(), output = {}}

-- laser d'une arme vue de l'exterieur : le point (lampe projetee) et le debut du faisceau
function SWEP:SunsetLaserMonde(ply, cible, n)
	if not IsValid(cible) then return end

	angpos = cible:GetAttachment(n) or cible:GetAttachment(1)

	local self2 = GetTable(self)
	if not angpos then
		self2.CleanLaser(self)

		return
	end

	local pos, ang = angpos.Pos, angpos.Ang

	LaserCouleur(ply)

	if not IsValid(ply.TFALaserDot) and not IsHolstering(self) then
		if not laserdot then
			laserdot = Material(self2.LaserDot or "effects/tfalaserdot")
		end

		local lamp = ProjectedTexture()
		ply.TFALaserDot = lamp
		lamp:SetTexture(laserdot:GetString("$basetexture"))
		lamp:SetFarZ(self2.LaserDistance) -- How far the light should shine
		lamp:SetFOV(laserFOV)
		lamp:SetPos(pos)
		lamp:SetAngles(ang)
		lamp:SetBrightness(5)
		lamp:SetNearZ(1)
		lamp:SetEnableShadows(false)
		lamp:Update()
	end

	local avant = ang:Forward()
	local lamp = ply.TFALaserDot

	if IsValid(lamp) then
		ang:RotateAroundAxis(avant, math.Rand(-180, 180))
		lamp:SetPos(pos)
		lamp:SetAngles(ang)
		lamp:SetColor(col)
		lamp:SetFOV(laserFOV * math.Rand(0.9, 1.1))
		lamp:Update()
	end

	if not laserline then
		laserline = Material(self2.LaserLine or "cable/smoke")
	end

	-- SUNSET PERF 22/12/2026 : le faisceau dessine s'arrete a LaserDistanceVisual (48 u) : le trait n'est cherche que jusque la
	-- (avant : 600 u, une table et 6 vecteurs de plus par dessin)
	local fin = avant
	fin:Mul(math.min(self2.LaserDistance, self2.LaserDistanceVisual))
	fin:Add(pos)
	trace.start, trace.endpos, trace.filter = pos, fin, ply
	util.TraceLine(trace)

	render.SetMaterial(laserline)
	render.SetColorModulation(1, 1, 1)
	render.StartBeam(2)
	col.r = math.sqrt(col.r / 255) * 255
	col.g = math.sqrt(col.g / 255) * 255
	col.b = math.sqrt(col.b / 255) * 255
	render.AddBeam(pos, self2.LaserBeamWidth or 0.25, 0, col)
	col.a = 0
	render.AddBeam(trace.output.HitPos, 0, 0, col)
	render.EndBeam()
end

function SWEP:CleanLaser()
	local ply = ENTITY.GetOwner(self)

	if IsValid(ply) and IsValid(ply.TFALaserDot) then
		ply.TFALaserDot:Remove()
	end
end
