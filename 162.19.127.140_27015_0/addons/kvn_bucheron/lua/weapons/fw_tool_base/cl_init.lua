-- oink.industries
-- lua source: addons/kvn_bucheron/lua/weapons/fw_tool_base/cl_init.lua
include("shared.lua")

local FW = ForestWorks

local HAND = "ValveBiped.Bip01_R_Hand"





function SWEP:Think()
	if not IsFirstTimePredicted() then return end

	local offset = CurTime() - SysTime()
	local previous = self.FWClockOffset

	if not previous or math.abs(previous - offset) > 0.25 then
		self.FWClockOffset = offset
	else
		self.FWClockOffset = Lerp(0.12, previous, offset)
	end

	self.FWClockSeen = SysTime()
end


function SWEP:DoDrawCrosshair()
	local ent = FW.HUD and FW.HUD.SpotState and FW.HUD.SpotState()

	return IsValid(ent)
end

function SWEP:MarkerTime()
	local seen = self.FWClockSeen


	if not seen or SysTime() - seen > 0.5 then return CurTime() end

	return SysTime() + self.FWClockOffset
end

function SWEP:Holster()
	return true
end

function SWEP:DrawHUD()
	FW.HUD.DrawTool(self)
end

function SWEP:ToolTiers()
	return FW.Config.AxeProgress.Tiers
end

function SWEP:TierDef()
	local tiers = self:ToolTiers()

	return tiers[math.Clamp(self:GetTier(), 1, #tiers)]
end

function SWEP:HandShake()
end

function SWEP:DrawToolInHand(holder, mountName)
	local bone = holder:LookupBone(HAND)
	if not bone then return false end

	local matrix = holder:GetBoneMatrix(bone)
	if not matrix then return false end

	local mount = FW.Config.ToolMount[self.ToolKey]
	local offset = mount[mountName]
	local shake = self:HandShake()

	if shake then offset = offset + shake end

	local facing = mountName == "view" and mount.viewAngle or mount.angle
	local pos, angles = LocalToWorld(offset, facing, matrix:GetTranslation(), matrix:GetAngles())

	FW.Visual.Draw(FW.Visual.Shared(self:TierDef().model), pos, angles)

	return true
end


function SWEP:PreDrawViewModel()
end

hook.Add("PreDrawPlayerHands", "ForestWorks.Hands", function(_, _, _, wep)
	if IsValid(wep) and wep.IsForestWorksTool then render.SetBlend(1) end
end)

function SWEP:PostDrawViewModel()
	local owner = self:GetOwner()

	if FW.Axe and IsValid(owner) and owner == LocalPlayer() and not FW.IsCarrying(owner) then FW.Axe.DrawFirst(owner, self) end
end

function SWEP:CalcView(ply, pos, angles, fov)
	if FW.Axe and ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return FW.Axe.View(self, pos, angles, fov) end

	return pos, angles, fov
end

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()


	if IsValid(owner) and FW.Axe and FW.Axe.Held(self) then return end
	if IsValid(owner) and self:DrawToolInHand(owner, "world") then return end

	FW.Visual.Draw(FW.Visual.Shared(self:TierDef().model), self:GetPos(), self:GetAngles())
end

function SWEP:DrawWorldModelTranslucent()
end


function SWEP:DrawWeaponSelection(x, y, w, h, alpha)
	local size = math.min(w, h) * 0.85

	FW.UI.Icon(self:TierDef().icon, x + (w - size) / 2, y + (h - size) / 2, size, FW.UI.Color("White", alpha))
end


function SWEP:FireAnimationEvent()
	return true
end

