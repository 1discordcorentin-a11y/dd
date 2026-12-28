-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_police_voltorbe/cl_init.lua
include("shared.lua")

local HAND_ATTACHMENT = "anim_attachment_RH"
local HAND_BONE = "ValveBiped.Bip01_R_Hand"
local HAND_SCALE = 0.85
local HAND_OFFSET = Vector(0, 0, 1.5)

local VIEW_BONE = "ValveBiped.Grenade_body"
local VIEW_SCALE = 0.62
local VIEW_ANGLE = Angle(-14, 148, 0)
local VIEW_HIDDEN = "engine/occlusionproxy"

local ARC_SEGMENTS = 28
local ARC_WIDTH = 4.5
local RING_SEGMENTS = 40
local RING_WIDTH = 5
local RING_DROP = Vector(0, 0, 150)
local RING_LOWER = Vector(0, 0, 3)
local COLOR_READY = Color(255, 214, 46)
local COLOR_EMPTY = Color(150, 162, 180)
local COLOR_VALID = Color(92, 245, 143)
local COLOR_REFUSED = Color(255, 92, 92)
local MAT_ARC = Material("trails/laser")

local HINTS_BOTTOM = 40
local ICON = Material(Aeris.PoliceStun.Config.Icon, "smooth mips")
local COLOR_ICON_EMPTY = Color(255, 255, 255, 60)

SWEP.sIcon = ICON

function SWEP:CanThrow(pOwner)
	return Aeris.PoliceStun.IsOfficer(pOwner) and Aeris.PoliceStun.GetCharges(pOwner) >= 1
end

function SWEP:IsWaitingCharge()
	return self:GetRefillTime() > 0 and CurTime() > self:GetRefillTime()
end

local function getHandPos(pOwner)
	local tAttachment = pOwner:GetAttachment(pOwner:LookupAttachment(HAND_ATTACHMENT))
	if tAttachment then return tAttachment.Pos end

	local mBone = pOwner:GetBoneMatrix(pOwner:LookupBone(HAND_BONE) or 0)

	return mBone and mBone:GetTranslation() or pOwner:WorldSpaceCenter()
end

function SWEP:DrawWorldModel()
	local pOwner = self:GetOwner()
	if not IsValid(pOwner) or pOwner:GetNoDraw() or not self:IsBallInHand() then return end

	Aeris.PoliceStun.DrawBall(getHandPos(pOwner) + HAND_OFFSET, Angle(0, pOwner:EyeAngles().y, 0), HAND_SCALE)
end

function SWEP:PreDrawViewModel(eViewModel)
	for iMaterial in ipairs(eViewModel:GetMaterials()) do
		eViewModel:SetSubMaterial(iMaterial - 1, VIEW_HIDDEN)
	end
end

function SWEP:PostDrawViewModel(eViewModel)
	eViewModel:SetSubMaterial()
	if not self:IsBallInHand() then return end

	local mBone = eViewModel:GetBoneMatrix(eViewModel:LookupBone(VIEW_BONE) or 0)
	if not mBone then return end

	local aBall = Angle(VIEW_ANGLE.p, EyeAngles().y + VIEW_ANGLE.y, 0)
	Aeris.PoliceStun.DrawBall(mBone:GetTranslation(), aBall, VIEW_SCALE)
end

local function getAimColor(pOwner, pTarget, iRefusal)
	if Aeris.PoliceStun.GetCharges(pOwner) < 1 then return COLOR_EMPTY end
	if not pTarget then return COLOR_READY end

	return iRefusal and COLOR_REFUSED or COLOR_VALID
end

local function drawRing(vCenter, flRadius, cRing)
	render.StartBeam(RING_SEGMENTS + 1)
	for i = 0, RING_SEGMENTS do
		local flAngle = i / RING_SEGMENTS * math.pi * 2
		local vPoint = vCenter + Vector(math.cos(flAngle) * flRadius, math.sin(flAngle) * flRadius, 0)
		render.AddBeam(vPoint, RING_WIDTH, i, cRing)
	end
	render.EndBeam()
end

function SWEP:DrawAim()
	local pOwner = self:GetOwner()
	if self:GetThrowTime() > 0 or not self:IsBallInHand() then return end

	local vStart, vEnd, flHeight = Aeris.PoliceStun.GetArc(pOwner)
	local pTarget, iRefusal = Aeris.PoliceStun.FindTarget(vEnd, pOwner)
	local cAim = getAimColor(pOwner, pTarget, iRefusal)

	render.SetMaterial(MAT_ARC)
	render.StartBeam(ARC_SEGMENTS + 1)
	for i = 0, ARC_SEGMENTS do
		local flProgress = i / ARC_SEGMENTS
		local vPoint = Aeris.PoliceStun.GetArcPos(vStart, vEnd, flHeight, flProgress)
		render.AddBeam(vPoint, ARC_WIDTH, flProgress, ColorAlpha(cAim, 40 + 215 * flProgress))
	end
	render.EndBeam()

	local vGround = Aeris.PoliceStun.TraceBall(vEnd, vEnd - RING_DROP, pOwner).HitPos
	drawRing(vGround - RING_LOWER, Aeris.PoliceStun.Config.ImpactRadius, cAim)
end

hook.Add("PostDrawTranslucentRenderables", "aeris/police-stun/aim", function(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	local eWeapon = LocalPlayer():GetActiveWeapon()
	if not IsValid(eWeapon) or eWeapon:GetClass() ~= Aeris.PoliceStun.Config.Weapon then return end

	eWeapon:DrawAim()
end)

local function drawPanel(iX, iY, iW, iH)
	local tColors = Aeris.HUD.Colors
	Argon.RNDX.DrawShadows(RY(18), iX, iY, iW, iH, tColors.Shadow, RY(8), RY(20))
	Argon.RNDX.Draw(RY(18), iX, iY, iW, iH, tColors.Panel)
end

local function drawCharges(pOwner, iX, iCY)
	local iSize, iGap = RY(38), RY(6)
	local iCharges, flMissing = Aeris.PoliceStun.GetCharges(pOwner)

	for i = 1, Aeris.PoliceStun.Config.MaxCharges do
		Argon.RNDX.DrawMaterial(0, iX, iCY - iSize / 2, iSize, iSize, i <= iCharges and color_white or COLOR_ICON_EMPTY, ICON)

		if i == iCharges + 1 then
			local iBarH = RY(4)
			local flDone = 1 - (flMissing - math.ceil(flMissing) + 1)
			Argon.RNDX.Draw(iBarH / 2, iX, iCY + iSize / 2 - iBarH, iSize, iBarH, Aeris.HUD.Colors.Surface)
			Argon.RNDX.Draw(iBarH / 2, iX, iCY + iSize / 2 - iBarH, iSize * flDone, iBarH, Aeris.HUD.Colors.Brand)
		end

		iX = iX + iSize + iGap
	end
end

local HINTS = {
	{key = "Clic gauche", text = "Lancer"},
	{key = "Clic droit", text = "Menottes"},
}

function SWEP:DrawHUD()
	if not Aeris.HUD.ShouldDraw() or IsValid(Aeris.NPC.vDialog) then return end

	local tColors = Aeris.HUD.Colors
	local sKeyFont, sTextFont = Aeris.HUD.Font(12, "Bold"), Aeris.HUD.Font(13, "Bold")
	local iPad, iGap, iSpace = RY(14), RY(10), RY(24)
	local iH, iKeyH = RY(56), RY(30)
	local iChargesW = Aeris.PoliceStun.Config.MaxCharges * RY(44) - RY(6)

	local iW = iPad * 2 + iChargesW
	for _, tHint in ipairs(HINTS) do
		tHint.keyW = Argon:GetTextWidth(tHint.key, sKeyFont) + RY(18)
		tHint.width = tHint.keyW + iGap + Argon:GetTextWidth(tHint.text, sTextFont)
		iW = iW + tHint.width + iSpace
	end

	local iX, iY = (ScrW() - iW) / 2, ScrH() - iH - RY(HINTS_BOTTOM)
	local iCY = iY + iH / 2
	drawPanel(iX, iY, iW, iH)
	drawCharges(self:GetOwner(), iX + iPad, iCY)

	iX = iX + iPad + iChargesW + iSpace
	for _, tHint in ipairs(HINTS) do
		Argon.RNDX.Draw(RY(10), iX, iCY - iKeyH / 2, tHint.keyW, iKeyH, tColors.Brand)
		draw.SimpleText(tHint.key, sKeyFont, iX + tHint.keyW / 2, iCY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(tHint.text, sTextFont, iX + tHint.keyW + iGap, iCY, tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		iX = iX + tHint.width + iSpace
	end
end

