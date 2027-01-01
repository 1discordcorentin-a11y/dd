-- oink.industries
-- lua source: addons/realistic-woodcutter_v2.3.0/lua/weapons/rwc_swep_small_log/shared.lua
/*
    Addon id: 0bfa7c6e-0f6c-4756-928b-083281ad04b3
    Version: v2.3.0 (stable)
*/

SWEP.Category = "Woodcutter_Weapons"
SWEP.PrintName = "Small Log"
SWEP.Author = "Kobralost and jhon Smith"
SWEP.ViewModel = "models/wasted/kobralost_rwc_swep_rodin_small_c.mdl"
SWEP.ViewModelFOV = 45
SWEP.WorldModel = "models/props_rwc/rwc_small_log.mdl"
SWEP.HoldType = "grenade"
SWEP.Spawnable = false
SWEP.AdminOnly = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e8dd8885efe6b790978c0e0944fa3fe96ab9375af27d59454fb76ada65e7a8c6

SWEP.HoldType = "grenade"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f5f5b42427a9a50ef59365c4f6369509f32b4a22486400a9c1a6b2a3cc71e0f6

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:CanPrimaryAttack() end
function SWEP:CanSecondaryAttack() end

if CLIENT then
	local WorldModel = ClientsideModel(SWEP.WorldModel)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

	WorldModel:SetSkin(1)
	WorldModel:SetNoDraw(true)

	function SWEP:DrawWorldModel()
		local _Owner = self:GetOwner()

		if (IsValid(_Owner)) then

			local offsetVec = Vector(-2, 10, -8)
			local offsetAng = Angle(180, 180, -90)
			
			local boneid = _Owner:LookupBone("ValveBiped.Bip01_R_Hand")
			if !boneid then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e8dd8885efe6b790978c0e0944fa3fe96ab9375af27d59454fb76ada65e7a8c6

			local matrix = _Owner:GetBoneMatrix(boneid)
			if !matrix then return end

			local newPos, newAng = LocalToWorld(offsetVec, offsetAng, matrix:GetTranslation(), matrix:GetAngles())
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f5f5b42427a9a50ef59365c4f6369509f32b4a22486400a9c1a6b2a3cc71e0f6

			WorldModel:SetPos(newPos)
			WorldModel:SetAngles(newAng)

			local mat = Matrix()
			mat:Scale(Vector(0.5,0.5,0.5))
			WorldModel:EnableMatrix("RenderMultiply", mat)

            WorldModel:SetupBones()
		else
			WorldModel:SetPos(self:GetPos())
			WorldModel:SetAngles(self:GetAngles())
		end

		WorldModel:DrawModel()
	end
	WorldModel:SetModelScale( WorldModel:GetModelScale() * 1.5, 0 )
end

