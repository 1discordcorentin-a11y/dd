-- oink.industries
-- lua source: addons/kvn_entreprises/lua/weapons/kvn_ent_outil.lua









AddCSLuaFile()

SWEP.PrintName = "Mains"
SWEP.Author = "KAVEN"
SWEP.Instructions = ""
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 0
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = false
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize()
	self:SetHoldType("normal")
end






function SWEP:NomEnMain()
	local p = self:GetOwner()
	local n = IsValid(p) and p.GetNW2String and p:GetNW2String("kvn_ent_main", "") or ""
	return n ~= "" and n or "Mains"
end

function SWEP:PrimaryAttack() self:SetNextPrimaryFire(CurTime() + 0.2) end
function SWEP:SecondaryAttack() self:SetNextSecondaryFire(CurTime() + 0.2) end
function SWEP:Reload() end



function SWEP:Think()
	local p = self:GetOwner()
	if not IsValid(p) then return end
	local porte = p:GetNW2String("kvn_ent_porte", "") ~= ""
	local objet = p:GetNW2String("kvn_ent_outil", "") ~= ""
	local h = porte and "physgun" or (objet and "camera" or "normal")
	if h ~= self.kvnHold then
		self.kvnHold = h
		self:SetHoldType(h)
	end
	local n = self:NomEnMain()
	if self.PrintName ~= n then self.PrintName = n end
end

if CLIENT then

	local MODELES = {}
	local function modele(chemin)
		local m = MODELES[chemin]
		if m == nil then
			m = ClientsideModel(chemin, RENDERGROUP_OPAQUE) or false
			if m then m:SetNoDraw(true) end
			MODELES[chemin] = m
		end
		return m ~= false and IsValid(m) and m or nil
	end

	local POS, ANG = Vector(), Angle()

	function SWEP:PreDrawViewModel(vm, _, ply)
		ply = IsValid(ply) and ply or self:GetOwner()
		local chemin = IsValid(ply) and ply:GetNW2String("kvn_ent_outil", "") or ""

		local E = KvnEntreprises
		if chemin ~= "" and not (E and E.OutilCache) then
			local m = modele(chemin)
			local CM = E and E.Commandes
			if m and CM and CM.PlaceVueOutil then

				local d, dr, dh = CM.PlaceVueOutil(m:GetModelRadius())
				local o, a = EyePos(), EyeAngles()
				POS:Set(o)
				POS:Add(a:Forward() * d)
				POS:Add(a:Right() * dr)
				POS:Add(a:Up() * dh)
				ANG:Set(a)
				ANG:RotateAroundAxis(a:Up(), 8)
				m:SetPos(POS)
				m:SetAngles(ANG)
				m:SetupBones()
				m:DrawModel()
			end
		end
		return true
	end

	function SWEP:DrawWorldModel()
		local p = self:GetOwner()
		if not IsValid(p) then return end

		local moi = LocalPlayer()
		if p ~= moi and p.kvnBarman and IsValid(moi) and moi.kvnBarman then return end
		local chemin = p:GetNW2String("kvn_ent_outil", "")

		if chemin == "" or chemin == p:GetNW2String("kvn_ent_porte", "") then return end
		local m = modele(chemin)
		local os = p:LookupBone("ValveBiped.Bip01_R_Hand")
		if not (m and os) then return end
		local bp, ba = p:GetBonePosition(os)
		if not bp then return end
		POS:Set(bp)
		POS:Add(ba:Forward() * 4)
		POS:Add(ba:Right() * 1.5)
		m:SetPos(POS)
		m:SetAngles(ba)
		m:SetupBones()
		m:DrawModel()
	end
end

