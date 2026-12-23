-- oink.industries
-- lua source: addons/kvn_gangs/lua/weapons/kvn_gangs_mallette_main.lua









AddCSLuaFile()

SWEP.PrintName = "Mallette"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : poser la mallette"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 10
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = false
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"
SWEP.HoldType = "normal"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false
SWEP.KvnMalletteFamilles = true

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.6)
	self:SetNextSecondaryFire(CurTime() + 0.6)
	if SERVER then
		local M = KvnGangs and KvnGangs.Mallette
		if M and M.Poser then M.Poser(self:GetOwner()) end
	end
end

function SWEP:SecondaryAttack() self:PrimaryAttack() end
function SWEP:Reload() end

if SERVER then

	function SWEP:Holster(vers)
		local ply = self:GetOwner()
		if IsValid(ply) and ply.kvnMallette and IsValid(vers) and vers ~= self then
			timer.Simple(0, function()
				local M = KvnGangs and KvnGangs.Mallette
				if IsValid(ply) and ply.kvnMallette and M and M.Lacher then M.Lacher("arme", ply:GetPos()) end
			end)
		end
		return true
	end


	function SWEP:Think()
		local ply = self:GetOwner()
		if IsValid(ply) and not ply.kvnMallette and not self.KvnRetrait then
			self.KvnRetrait = true
			local classe = self:GetClass()
			timer.Simple(0, function() if IsValid(ply) and not ply.kvnMallette then ply:StripWeapon(classe) end end)
		end
	end

	function SWEP:OnDrop()
		if IsValid(self) then self:Remove() end
	end
	return
end



local function modele()
	local C = KvnGangs and KvnGangs.Config and KvnGangs.Config.Mallette
	local m = C and C.Modele
	if isstring(m) and util.IsValidModel(m) then return m end
	return "models/props_c17/briefcase001a.mdl"
end

local tenues = {}

local function ranger(w)
	local t = tenues[w]
	if t and IsValid(t.m) then t.m:Remove() end
	tenues[w] = nil
end

hook.Add("EntityRemoved", "KvnGangs_MalletteMain", function(e)
	if tenues[e] then ranger(e) end
end)



local function tenue(w)
	local t = tenues[w]
	if t and IsValid(t.m) then return t end
	if t then ranger(w) end
	local m = ClientsideModel(modele(), RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	local mn, mx = m:GetModelBounds()
	local longX = (mx.x - mn.x) >= (mx.y - mn.y)
	t = { m = m, s = 0, tourne = longX and 0 or 90,
		poignee = Vector(-(mn.x + mx.x) / 2, -(mn.y + mx.y) / 2, -mx.z) }
	tenues[w] = t
	return t
end

local BAS, AVANCE = 1.5, 0.6

function SWEP:DrawWorldModel()
	local ply = self:GetOwner()
	if not IsValid(ply) then return end
	local b = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local mat = b and ply:GetBoneMatrix(b)
	if not mat then return end
	local t = tenue(self)
	if not t then return end
	local lacet = ply:GetRenderAngles().y
	local avant = Angle(0, lacet, 0):Forward()

	local v = ply:GetVelocity()
	local cible = math.Clamp(-v:Dot(avant) / 30, -9, 9) + math.sin(CurTime() * 7.5) * math.min(v:Length2D() / 200, 1) * 3
	t.s = Lerp(math.min(FrameTime() * 6, 1), t.s, cible)
	local poing = mat:GetTranslation() - Vector(0, 0, BAS) + avant * AVANCE
	local ang = Angle(t.s, lacet + t.tourne, 0)
	local pos = LocalToWorld(t.poignee, angle_zero, poing, ang)
	t.m:SetPos(pos)
	t.m:SetAngles(ang)
	t.m:SetupBones()
	t.m:DrawModel()
end

function SWEP:DrawWorldModelTranslucent() end


function SWEP:PreDrawViewModel() return true end

function SWEP:Holster() ranger(self) return true end
function SWEP:OnRemove() ranger(self) end

