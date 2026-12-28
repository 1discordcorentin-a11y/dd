-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_cafe_drink/cl_init.lua
include("shared.lua")

local VIEW_BONE = "ValveBiped.Grenade_body"
local VIEW_HIDDEN = "engine/occlusionproxy"
local VIEW_CUP = Vector(27.6, -5.7, -7.8)
local VIEW_YAW = 180
local VIEW_LIFT = Vector(-8, 5, 4)

local HINTS = {
	{key = "Clic gauche", text = "Boire"},
	{key = "Clic droit", text = "Ranger"}
}

SWEP.sIcon = Material("aeris/items/cafe/cafe_noir.png", "smooth mips")

function SWEP:DrawWorldModel()
	local pOwner = self:GetOwner()
	if not IsValid(pOwner) or pOwner:GetNoDraw() then return end

	local vCup, aCup = Aeris.Cafe:GetHandCup(pOwner)
	if not vCup then return end

	local _, flLevel = self:GetDrinkState()
	Aeris.Cafe:DrawCup(vCup, aCup, self:GetDrink(), flLevel)
end

function SWEP:GetViewModelPosition(vPos, aView)
	local flLift, flLevel = self:GetDrinkState()
	local aTilted = Angle(aView)
	aTilted:RotateAroundAxis(aView:Right(), Aeris.Cafe:GetTilt(flLift, flLevel))

	local vCup = LocalToWorld(VIEW_CUP + VIEW_LIFT * flLift, angle_zero, vPos, aView)
	local vShift = LocalToWorld(VIEW_CUP, angle_zero, vector_origin, aTilted)

	return vCup - vShift, aTilted
end

function SWEP:PreDrawViewModel(eViewModel)
	for iMaterial in ipairs(eViewModel:GetMaterials()) do
		eViewModel:SetSubMaterial(iMaterial - 1, VIEW_HIDDEN)
	end
end

function SWEP:PostDrawViewModel(eViewModel)
	eViewModel:SetSubMaterial()
	local mBone = eViewModel:GetBoneMatrix(eViewModel:LookupBone(VIEW_BONE) or 0)
	if not mBone then return end

	local flLift, flLevel = self:GetDrinkState()
	local aCup = Angle(0, EyeAngles().y + VIEW_YAW, 0)
	aCup:RotateAroundAxis(EyeAngles():Right(), Aeris.Cafe:GetTilt(flLift, flLevel))
	local vCup = mBone:GetTranslation() + aCup:Right() * Aeris.Cafe.Config.CupHandle
	Aeris.Cafe:DrawCup(vCup, aCup, self:GetDrink(), flLevel)
end

function SWEP:DrawHUD()
	Aeris.HUD.DrawKeyHints(HINTS)
end

