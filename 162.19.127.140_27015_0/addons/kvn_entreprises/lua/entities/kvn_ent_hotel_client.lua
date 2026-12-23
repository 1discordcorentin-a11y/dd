-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_hotel_client.lua




AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Client du palace"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Patron")
	self:NetworkVar("String", 0, "Nom")
	self:NetworkVar("String", 1, "Bulle")
	self:NetworkVar("Float", 0, "BulleFin")
	self:NetworkVar("Float", 1, "HumeurT")
	self:NetworkVar("Float", 2, "Fondu")
	self:NetworkVar("Int", 0, "Humeur")
end

if SERVER then
	function ENT:Initialize()
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(Vector(-13, -13, 0), Vector(13, 13, 72))
		self:SetMoveType(MOVETYPE_NONE)

		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)
		local E = KvnEntreprises
		if E and E.PoserAttente then E.PoserAttente(self) end
	end


	function ENT:UpdateTransmitState() return TRANSMIT_PVS end
	function ENT:OnTakeDamage() end
else
	local SEQ = {
		[0] = { "idle_all_01", "idle_subtle", "idle" },
		[1] = { "idle_all_02", "idle_all_01", "idle" },
		[2] = { "idle_all_angry", "idle_all_01", "idle" },
		[3] = { "walk_all", "walk_all_moderate", "walk" },
		[4] = { "taunt_cheer", "idle_all_02", "idle" },
		[5] = { "idle_all_angry", "idle_all_01", "idle" },
		[6] = { "sit", "sit_zen", "idle_all_01" },
	}
	local UNE_FOIS = { [4] = true }
	local FOND = Color(15, 42, 51, 235)
	local FILET = Color(255, 255, 255, 26)
	local CREME = Color(244, 240, 230)
	local CREME_66 = Color(244, 240, 230, 168)
	local OR_ = Color(245, 195, 74)
	local CORAIL = Color(240, 106, 90)
	local OMBRE = Color(0, 0, 0, 200)
	local QUEUE = { { x = -14, y = 0 }, { x = 14, y = 0 }, { x = 0, y = 18 } }
	local ANG, POS = Angle(), Vector()
	local VUE = 600 * 600
	local NOM = 320 * 320
	surface.CreateFont("KvnEnt.Hot.Bulle", { font = "Kaven Texte Moyen", size = 34, weight = 500, antialias = true, extended = true })
	surface.CreateFont("KvnEnt.Hot.Nom", { font = "Kaven Texte Fort", size = 28, weight = 500, antialias = true, extended = true })


	local function sequence(self, h)
		self.kvnSeqs = self.kvnSeqs or {}
		local m = self:GetModel()
		if self.kvnSeqsModele ~= m then self.kvnSeqs, self.kvnSeqsModele = {}, m end
		local s = self.kvnSeqs[h]
		if s == nil then
			s = false
			for _, nom in ipairs(SEQ[h] or SEQ[0]) do
				local i = self:LookupSequence(nom)
				if i and i > 0 then s = i break end
			end
			self.kvnSeqs[h] = s
		end
		return s or nil
	end

	local function animer(self)
		local h = self:GetHumeur()
		local t0 = self:GetHumeurT()
		local now = CurTime()
		if UNE_FOIS[h] then
			local s = sequence(self, h)
			local duree = s and math.max(self:SequenceDuration(s), 0.5) or 1
			if s and now - t0 < duree then
				if self:GetSequence() ~= s then self:SetSequence(s) end
				self:SetCycle(math.Clamp((now - t0) / duree, 0, 1))
				return
			end
			h = 1
		end
		local s = sequence(self, h)
		if not s then return end
		if self:GetSequence() ~= s then self:SetSequence(s) end
		local duree = math.max(self:SequenceDuration(s), 0.5)
		self:SetCycle((now / duree) % 1)
	end




	local ASSIS = 6
	local BASSIN = {}
	local BASSIN_REPLI = Vector(-2, 0, 5)
	local RO, ANG_N = Vector(), Angle()
	local function bassin(self)
		local m = self:GetModel()
		local o = BASSIN[m]
		if o then return o end
		o = BASSIN_REPLI
		local b = self:LookupBone("ValveBiped.Bip01_Pelvis")
		if b then
			self:SetupBones()
			local mat = self:GetBoneMatrix(b)
			if mat then
				local l = WorldToLocal(mat:GetTranslation(), ANG_N, self:GetPos(), self:GetAngles())
				if l.z > -10 and l.z < 40 and math.abs(l.x) < 25 and math.abs(l.y) < 25 then o = l end
			end
		end
		BASSIN[m] = o
		return o
	end
	local function dessinerAssis(self)
		local o = bassin(self)
		local p, a = self:GetPos(), self:GetAngles()
		local r = math.rad(a.y)
		local c, s = math.cos(r), math.sin(r)
		RO:SetUnpacked(p.x - (o.x * c - o.y * s), p.y - (o.x * s + o.y * c), p.z - o.z)
		self:SetRenderOrigin(RO)
		self:SetupBones()
		self:DrawModel()
		self:SetRenderOrigin(nil)
	end

	local function fondu(self)
		local f = self:GetFondu()
		if f == 0 then return 1 end
		local now = CurTime()
		if f > 0 then return math.Clamp((now - f) / 0.5, 0, 1) end
		return 1 - math.Clamp((now + f) / 0.5, 0, 1)
	end


	local function lignes(self, txt)
		if self.kvnBulleTxt ~= txt then
			self.kvnBulleTxt = txt
			local l = {}
			for ligne in string.gmatch(txt .. "\n", "([^\n]*)\n") do if ligne ~= "" then l[#l + 1] = ligne end end
			surface.SetFont("KvnEnt.Hot.Bulle")
			local w = 0
			for _, x in ipairs(l) do w = math.max(w, (surface.GetTextSize(x))) end
			self.kvnBulle, self.kvnBulleW = l, w
		end
		return self.kvnBulle, self.kvnBulleW
	end



	function ENT:Draw()
		animer(self)
		if fondu(self) < 1 then return end
		if self:GetHumeur() == ASSIS then dessinerAssis(self) else self:DrawModel() end
	end

	function ENT:DrawTranslucent()
		local a = fondu(self)
		if a <= 0 then return end
		if a < 1 then
			animer(self)
			render.SetBlend(a)
			self:DrawModel()
			render.SetBlend(1)
		end
		local d2 = EyePos():DistToSqr(self:GetPos())
		if d2 > VUE or fondu(self) < 1 then return end
		local txt = self:GetBulle()
		local fin = self:GetBulleFin()
		local base = self:GetPos()
		ANG:SetUnpacked(0, EyeAngles().y - 90, 90)
		if txt ~= "" and (fin == 0 or CurTime() < fin) then
			local l, w = lignes(self, txt)
			local h = #l * 40 + 28

			POS:SetUnpacked(base.x, base.y, base.z + (self:GetHumeur() == ASSIS and 48 or 84) + h * 0.06)
			local fache = self:GetHumeur() == 2 or self:GetHumeur() == 5
			cam.Start3D2D(POS, ANG, 0.06)
				local x0 = -w / 2 - 26
				draw.RoundedBox(18, x0, 0, w + 52, h, FOND)
				draw.NoTexture()
				surface.SetDrawColor(fache and CORAIL or FILET)
				surface.DrawRect(x0 + 18, 0, w + 16, 2)
				surface.SetDrawColor(FOND)
				QUEUE[1].y, QUEUE[2].y, QUEUE[3].y = h, h, h + 18
				surface.DrawPoly(QUEUE)
				for i, x in ipairs(l) do
					draw.SimpleText(x, "KvnEnt.Hot.Bulle", 0, 14 + (i - 1) * 40 + 20, i == 1 and CREME or CREME_66, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			cam.End3D2D()
		elseif d2 < NOM then
			local nom = self:GetNom()
			if nom == "" then return end
			POS:SetUnpacked(base.x, base.y, base.z + 80)
			cam.Start3D2D(POS, ANG, 0.05)
				draw.SimpleText(nom, "KvnEnt.Hot.Nom", 1, 1, OMBRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(nom, "KvnEnt.Hot.Nom", 0, 0, OR_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
end

