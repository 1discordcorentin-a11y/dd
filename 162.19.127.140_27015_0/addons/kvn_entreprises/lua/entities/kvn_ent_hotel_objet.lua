-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_hotel_objet.lua






AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Décor du palace"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Genre")
	self:NetworkVar("String", 1, "Titre")
	self:NetworkVar("Int", 0, "Nombre")
end

if SERVER then
	function ENT:Initialize()
		self:SetSolid(SOLID_NONE)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetCollisionGroup(COLLISION_GROUP_WORLD)
		self:DrawShadow(true)
	end
	function ENT:OnTakeDamage() end
else
	local BLANC = Color(250, 248, 242)
	local OR_ = Color(245, 195, 74)
	local CREME = Color(244, 240, 230)
	local FOND = Color(15, 42, 51, 230)
	local HAUT = Vector(0, 0, 1)
	local POS, ANG = Vector(), Angle()
	local VUE = 900 * 900
	local NAPPE = Material("models/debug/debugwhite")
	surface.CreateFont("KvnEnt.Hot.Theme", { font = "Kaven Texte Fort", size = 44, weight = 500, antialias = true, extended = true })
	surface.CreateFont("KvnEnt.Hot.ThemePetit", { font = "Kaven Texte Moyen", size = 28, weight = 500, antialias = true, extended = true })



	local BOUTEILLES = { "models/kaven/entreprises/seau_champagne.mdl", "models/kaven/entreprises/bouteille_vip.mdl" }
	local csm
	local POS2 = Vector()
	local function bouteille()
		if not IsValid(csm) then
			local m = "models/props_junk/garbage_glassbottle003a.mdl"
			for _, b in ipairs(BOUTEILLES) do if file.Exists(b, "GAME") then m = b break end end
			csm = ClientsideModel(m, RENDERGROUP_OPAQUE)
			if IsValid(csm) then csm:SetNoDraw(true) end
		end
		return csm
	end

	local PLAT = "models/kaven/entreprises/plateau_room_service.mdl"
	local csmPlat
	local function plat()
		if not IsValid(csmPlat) then
			local m = file.Exists(PLAT, "GAME") and PLAT or "models/props_c17/metalpot002a.mdl"
			csmPlat = ClientsideModel(m, RENDERGROUP_OPAQUE)
			if IsValid(csmPlat) then csmPlat:SetNoDraw(true) end
		end
		return csmPlat
	end




	local DESSUS_TRIPO = 34.5
	local SEAU, PLAT_L = Vector(-13, 0, 0), Vector(0, 13, 0)
	local function local_(base, ang, v, z)
		local a = math.rad(ang.y)
		local c, s = math.cos(a), math.sin(a)
		POS2:SetUnpacked(base.x + v.x * c - v.y * s, base.y + v.x * s + v.y * c, z)
		return POS2
	end

	function ENT:Draw()
		self:DrawModel()
		if self:GetGenre() ~= "table" or EyePos():DistToSqr(self:GetPos()) > VUE then return end
		local mx = self:OBBMaxs()
		local base = self:GetPos()
		local tripo = string.find(self:GetModel() or "", "kaven/entreprises", 1, true) ~= nil
		local dessus = base.z + (tripo and DESSUS_TRIPO or mx.z) + 0.3

		if not tripo then
			POS:SetUnpacked(base.x, base.y, base.z + mx.z + 0.3)
			render.SetMaterial(NAPPE)
			render.DrawQuadEasy(POS, HAUT, mx.x * 2 + 8, mx.y * 2 + 8, BLANC, self:GetAngles().y)
		end
		local n = self:GetNombre()
		if bit.band(n, 1) ~= 0 then
			local b = bouteille()
			if IsValid(b) then
				b:SetPos(local_(base, self:GetAngles(), SEAU, dessus))
				b:SetAngles(self:GetAngles())
				b:DrawModel()
			end
		end
		if bit.band(n, 2) ~= 0 then
			local p = plat()
			if IsValid(p) then
				p:SetPos(local_(base, self:GetAngles(), PLAT_L, dessus))
				ANG:SetUnpacked(0, self:GetAngles().y + 90, 0)
				p:SetAngles(ANG)
				p:DrawModel()
			end
		end
	end


	function ENT:DrawTranslucent()
		if self:GetGenre() ~= "pupitre" then return end
		local titre = self:GetTitre()
		if titre == "" or EyePos():DistToSqr(self:GetPos()) > VUE then return end
		local base = self:GetPos()
		POS:SetUnpacked(base.x, base.y, base.z + self:OBBMaxs().z + 22)
		ANG:SetUnpacked(0, EyeAngles().y - 90, 90)
		surface.SetFont("KvnEnt.Hot.Theme")
		local w = surface.GetTextSize(titre)
		cam.Start3D2D(POS, ANG, 0.06)
			draw.RoundedBox(18, -w / 2 - 36, -62, w + 72, 124, FOND)
			draw.RoundedBox(2, -w / 2 - 12, -50, w + 24, 3, OR_)
			draw.SimpleText("SOIRÉE DE GALA", "KvnEnt.Hot.ThemePetit", 0, -24, OR_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(titre, "KvnEnt.Hot.Theme", 0, 18, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end

