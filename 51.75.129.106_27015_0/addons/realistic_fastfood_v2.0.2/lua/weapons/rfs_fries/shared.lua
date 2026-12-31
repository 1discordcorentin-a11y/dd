-- oink.industries
-- lua source: addons/realistic_fastfood_v2.0.2/lua/weapons/rfs_fries/shared.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/


AddCSLuaFile()

SWEP.PrintName = "Fries"
SWEP.Category = "Realistic Fastfood"
SWEP.Author = "Kobralost & Jimmy"
SWEP.Purpose = ""

SWEP.Slot = 0
SWEP.SlotPos = 4

SWEP.Spawnable = true

SWEP.ViewModel = "models/weapons/rfs_view_fries.mdl"
SWEP.WorldModel = "models/weapons/rfs_world_fries.mdl"
SWEP.ViewModelFOV = 47
SWEP.DrawAmmo = false

SWEP.UseHands = true
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize() 
	self:SetHoldType("slam")
end

function SWEP:CanPrimaryAttack() end
function SWEP:CanSecondaryAttack() end

function SWEP:PrimaryAttack()
	if timer.Exists("rfs_eat_swep:"..self:EntIndex()) then return end
	
	local viewModel = self.Owner:GetViewModel()
	if not IsValid(viewModel) then return end

	local sequence = viewModel:LookupSequence("eat")
	if not isnumber(sequence) then return end

	viewModel:SendViewModelMatchingSequence(sequence)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7e0f5b034e759b8348ed67ed5df1761ff849e1caea79d1de3401282661ce2f0f

	if SERVER then
		timer.Simple(0.25, function()
			if not IsValid(self) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

			if not IsValid(self.fries) && not RFS.DisableSoundWhenEating then
				self.fries = CreateSound(self.Owner, RFS.Sounds["eatSound"])
				self.fries:Play()		
			end
		end)
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3e94f21a7e032025b4b0210696501c634e23a14bc6a0ba6214c2019bdf909f29

	timer.Create("rfs_eat_swep:"..self:EntIndex(), 1.5, 1, function()
		if CLIENT then return end

		local wep = self.Owner:GetWeapon("rfs_fries")
		if IsValid(wep) then
			self.Owner:RFSEatSomething(self)
			self.Owner:StripWeapon("rfs_fries")
		end
	end)
end

function SWEP:SecondaryAttack()
	if SERVER then
		if timer.Exists("rfs_eat_swep:"..self:EntIndex()) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

		local curTime = CurTime()

		self.Owner.spamSwep = self.Owner.spamSwep or 0
		if self.Owner.spamSwep > curTime then return end
		self.Owner.spamSwep = curTime + 1

        local trace = util.TraceLine({
            start = self.Owner:EyePos(),
            endpos = self.Owner:EyePos() + self.Owner:EyeAngles():Forward() * 100,
            filter = function(ent) if ent:GetClass() != "player" then return true end end
        })

		local fries = ents.Create("rfs_friesbag")
		fries:SetPos(trace.HitPos)
		fries:Spawn()
		fries:Activate()
		fries:SetBodygroup(1, 1)
		
		local phys = fries:GetPhysicsObject()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 64e36d126aa04e42e6cf3c581742278ae995028b286b14fe05c0765820558cf1

		if IsValid(phys) then
			phys:EnableMotion(true)
		end

		if self.Owner.RFS && isstring(self.Owner.RFS["oldWeapon"]) then
			self.Owner:SelectWeapon(self.Owner.RFS["oldWeapon"])
		end

		local class = self:GetClass()
		local wep = self.Owner:GetWeapon(class)

		if IsValid(wep) then
			self.Owner:StripWeapon(class)
		end
	end
end

function SWEP:DrawHUD()
	surface.SetDrawColor(RFS.Colors["black25200"])
	surface.SetMaterial(RFS.Materials["leftMouse"])
	surface.DrawTexturedRect(RFS.ScrW*0.95, RFS.ScrH*0.45, 40, 40)

	draw.DrawText(RFS.GetSentence("leftClick"), "RFS:Font:04", RFS.ScrW*0.95, RFS.ScrH*0.45, RFS.Colors["orange2"], TEXT_ALIGN_RIGHT)
	draw.DrawText(RFS.GetSentence("descLeftSwep"), "RFS:Font:05", RFS.ScrW*0.95, RFS.ScrH*0.483, RFS.Colors["white246200"], TEXT_ALIGN_RIGHT)

	surface.SetDrawColor(RFS.Colors["black25200"])
	surface.SetMaterial(RFS.Materials["rightMouse"])
	surface.DrawTexturedRect(RFS.ScrW*0.95, RFS.ScrH*0.55, 40, 40)

	draw.DrawText(RFS.GetSentence("rightClick"), "RFS:Font:04", RFS.ScrW*0.95, RFS.ScrH*0.55, RFS.Colors["orange2"], TEXT_ALIGN_RIGHT)
	draw.DrawText(RFS.GetSentence("descRightSwep"), "RFS:Font:05", RFS.ScrW*0.95, RFS.ScrH*0.583, RFS.Colors["white246200"], TEXT_ALIGN_RIGHT)
end

