-- oink.industries
-- lua source: addons/realistic_fastfood/lua/weapons/rfs_fries/shared.lua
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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 50113cccd82a167cb7f186b131cc0bc7d5758f5bb65e5fb7882ac917b581fd1d

	if SERVER then
		timer.Simple(0.25, function()
			if not IsValid(self) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

			if not IsValid(self.fries) && not RFS.DisableSoundWhenEating then
				self.fries = CreateSound(self.Owner, RFS.Sounds["eatSound"])
				self.fries:Play()		
			end
		end)
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 89cd627618f536a322974a7bcf9f0fee5ac9084d8980a0d929293250034fcf0e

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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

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
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8c8769988dd9a63d2e03f2b39604a03c081728b0e0b4db1e03c1a19255399d12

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

