-- oink.industries
-- lua source: addons/realistic-police_v1.10.0/lua/weapons/weapon_rpt_cuffed/shared.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.10.0 (stable)
*/


AddCSLuaFile()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a86c3d368b12bbef9b48824761d383577c444b82e8b457534978b8a7d5605b48

SWEP.PrintName = "Cuffed"
SWEP.Author = "Kobralost"
SWEP.Purpose = ""

SWEP.Slot = 2
SWEP.SlotPos = 1

SWEP.Spawnable = false

SWEP.Category = "Realistic Police"

SWEP.ViewModel = Model( "" )
SWEP.WorldModel = Model("models/realistic_police/handcuffs/w_deploy_handcuffs.mdl")
SWEP.ViewModelFOV = 75
SWEP.UseHands = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379546

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a86c3d368b12bbef9b48824761d383577c444b82e8b457534978b8a7d5605b48

SWEP.DrawAmmo = false

SWEP.HitDistance = 125

SWEP.DarkRPCanLockpick = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- bc4204b147d6bb71ba6a9b733bc1da9726b03905583ed036460097f25123eff4

function SWEP:Deploy()
	local Owner = self:GetOwner()
	-- Manipulate the Bone of the Player 
	timer.Simple(0.2, function()
		if IsValid(Owner) then

			for k, v in pairs(Realistic_Police.ManipulateBoneCuffed) do
				local bone = Owner:LookupBone(k)
				if bone then
					Owner:ManipulateBoneAngles(bone, v)
				end
			end
		end


		if IsValid(self) then
			self:SetHoldType("passive")
		end
	end) 
end 

if CLIENT then
	local WorldModel = ClientsideModel(SWEP.WorldModel)

	WorldModel:SetSkin(1)
	WorldModel:SetNoDraw(true)

	function SWEP:DrawWorldModel()
		local _Owner = self:GetOwner()

		if (IsValid(_Owner)) then

			local offsetVec = Vector(5, 1, -9)
			local offsetAng = Angle(190, 140, -20)
			
			local boneid = _Owner:LookupBone("ValveBiped.Bip01_R_Hand")
			if !boneid then return end

			local matrix = _Owner:GetBoneMatrix(boneid)
			if !matrix then return end

			local newPos, newAng = LocalToWorld(offsetVec, offsetAng, matrix:GetTranslation(), matrix:GetAngles())
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ff2e56c03ac0379f5ba20b0eee5c3c51932f105e418d3b3b22798ac714529f5b

			WorldModel:SetPos(newPos)
			WorldModel:SetAngles(newAng)
            WorldModel:SetupBones()
		else
			WorldModel:SetPos(self:GetPos())
			WorldModel:SetAngles(self:GetAngles())
		end

		WorldModel:DrawModel()
	end
	WorldModel:SetModelScale( WorldModel:GetModelScale() * 1.3, 0 )
end

if CLIENT then
	function SWEP:DrawHUD()
		draw.SimpleTextOutlined(Realistic_Police.GetSentence("youArrest"),"rpt_font_9", ScrW()/2, ScrH()/15, Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM,2, Realistic_Police.Colors["black"])
		if math.Round(LocalPlayer():GetNWInt("rpt_arrest_time") - CurTime()) > 0 then 
			draw.SimpleTextOutlined("[ "..math.Round(LocalPlayer():GetNWInt("rpt_arrest_time") - CurTime()).." ] - "..Realistic_Police.GetSentence("seconds"),"rpt_font_9", ScrW()/2, ScrH()/11, Realistic_Police.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM,2, Realistic_Police.Colors["black"])
		end 
	end
end

function SWEP:CanPrimaryAttack() end
function SWEP:CanSecondaryAttack() end

