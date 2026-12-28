-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_fishingrod/cl_init.lua
include("shared.lua")

-- Bout de la canne exprimé dans le repère de l'os R_Hand (os 8 du modèle, poseToBone * sommet le plus éloigné)
local ROD_TIP_LOCAL = Vector(-13.69, 17.69, -44.33)
local HAND_BONE = "ValveBiped.Bip01_R_Hand"
local ROPE_COLOR = Color(255, 255, 255, 255)

local function getRodTip(eEntity)
    local iBone = eEntity:LookupBone(HAND_BONE)
    if not iBone then return end

    local mBone = eEntity:GetBoneMatrix(iBone)
    if not mBone then return end

    mBone = Matrix(mBone)
    mBone:Translate(ROD_TIP_LOCAL)

    return mBone:GetTranslation()
end

local function drawRope(vecStart, eBobber)
    render.SetMaterial(Argon:Material("cable/cable2"))
    render.DrawBeam(vecStart, eBobber.vFishMouth or eBobber:GetPos(), 1, 0, 1, ROPE_COLOR)
end

local MODEL_GRIP = Vector(-24.1, 3, 35)
local MODEL_TIP = Vector(-26.06, -42.33, 62.19)
local MODEL_ANGLE = Angle(0, 90, 0)
local TREMBLE_PITCH_SPEED = 37
local TREMBLE_YAW_SPEED = 29
local DEFAULT_COOLDOWN = 1
local CAST_SOUND = "weapons/slam/throw.wav"

local function getTargetPitch(eWeapon, tMotion)
	local flCast = CurTime() - (eWeapon.flCastAt or -math.huge)
	if flCast < tMotion.WindupTime then return tMotion.WindupPitch end
	if flCast < tMotion.WindupTime + tMotion.ReleaseTime then return tMotion.ReleasePitch end

	if IsValid(Aeris.Fishing.vInterface) then
		return tMotion.FightPitch + tMotion.BendPitch * (Aeris.Fishing.flProgress or 0)
	end

	local eBobber = eWeapon:GetNWEntity("Bobber")
	if IsValid(eBobber) and eBobber:GetNWFloat("FishCaughtAt", 0) > 0 then return tMotion.PullPitch end

	return 0
end

local function getFightMotion(tMotion)
	if not IsValid(Aeris.Fishing.vInterface) then return 0, 0 end

	local flIntensity = Aeris.Fishing.flIntensity or 1
	local flSinceBite = CurTime() - (Aeris.Fishing.flBiteAt or 0)
	local flKick = tMotion.BiteKick * flIntensity * math.exp(-flSinceBite * tMotion.BiteKickDecay)
	local flTremble = tMotion.Tremble * flIntensity
	local flSurge = Aeris.Fishing:GetSurge(Aeris.Fishing.flSurgeAt, Aeris.Fishing.iSurgeSide)
	local flPitch = flKick + math.abs(flSurge) * tMotion.SurgePitch
	local flYaw = -flSurge * tMotion.SurgeYaw
	flPitch = flPitch + math.sin(RealTime() * TREMBLE_PITCH_SPEED) * flTremble
	flYaw = flYaw + math.sin(RealTime() * TREMBLE_YAW_SPEED) * flTremble

	return flPitch, flYaw
end

function SWEP:GetViewModelPosition(vecEye, angEye)
	local tView = Aeris.Fishing.Config.ViewModel
	local tMotion = Aeris.Fishing.Config.ViewMotion
	local flFraction = math.min(FrameTime() * tMotion.Speed, 1)
	self.flPitch = Lerp(flFraction, self.flPitch or 0, getTargetPitch(self, tMotion))

	local flPitch, flYaw = getFightMotion(tMotion)
	local angView = tView.Angle
	local angHold = Angle(angView.p + self.flPitch + flPitch, angView.y + flYaw, angView.r)
	local vecOffset = Vector(tView.Forward, -tView.Right, tView.Up)
	local vecGrip, angRod = LocalToWorld(vecOffset, angHold, vecEye, angEye)
	local _, angModel = LocalToWorld(vector_origin, MODEL_ANGLE, vector_origin, angRod)
	local vecModel = vecGrip - LocalToWorld(MODEL_GRIP, angle_zero, vector_origin, angModel)

	self.vecViewTip = LocalToWorld(MODEL_TIP, angle_zero, vecModel, angModel)

	return vecModel, angModel
end

local function getViewRodTip(eWeapon)
	if not eWeapon.vecViewTip then return end

	local tSetup = render.GetViewSetup()
	local angView = tSetup.angles
	local vecDelta = eWeapon.vecViewTip - tSetup.origin
	local flScale = math.tan(math.rad(tSetup.fov / 2)) / math.tan(math.rad(tSetup.fovviewmodel / 2))
	local vecForward = angView:Forward() * vecDelta:Dot(angView:Forward())

	return tSetup.origin + vecForward + (vecDelta - vecForward) * flScale
end

function SWEP:PrimaryAttack()
	local tConfig = Aeris.PokemonCatch and Aeris.PokemonCatch.Config or {}
	self:SetNextPrimaryFire(CurTime() + (tConfig.Cooldown or DEFAULT_COOLDOWN))

	if not IsFirstTimePredicted() then return end

	self.flCastAt = CurTime()
	self:EmitSound(CAST_SOUND)
end

function SWEP:SecondaryAttack()
end

hook.Add("PostDrawOpaqueRenderables", "Aeris:Fishing:DrawRope", function(bDepth, bSky)
    if bSky then return end

    for _, pPlayer in player.Iterator() do
        local eWeapon = pPlayer:GetActiveWeapon()
        if not IsValid(eWeapon) or eWeapon:GetClass() ~= "aeris_fishingrod" then continue end

        local eBobber = eWeapon:GetNWEntity("Bobber")
        if not IsValid(eBobber) then continue end

        local bFirstPerson = pPlayer == LocalPlayer() and not pPlayer:ShouldDrawLocalPlayer()
        local vecTip = bFirstPerson and getViewRodTip(eWeapon) or not bFirstPerson and getRodTip(pPlayer)
        if vecTip then
            drawRope(vecTip, eBobber)
        end
    end
end)

Aeris.Fishing = Aeris.Fishing or {}

Aeris.Fishing.iSelectedBait = 0

local tBaitsAlpha = {}
local tBaitsCount = {}
local tBaitsButtons = {}

function SWEP:DrawHUD()

    local RNDX = Argon.RNDX

    local iBaits = table.Count(Aeris.Fishing.Config.Baits)

    local iStartX = ScrW()/2 - (RY(50)*iBaits+RY(80)*(iBaits-1))/2
    local iX = iStartX
    local iY = ScrH() - RY(180)

    local iBait = 1
    for sBait, tBait in SortedPairsByMemberValue(Aeris.Fishing.Config.Baits, "order") do

        tBaitsAlpha[sBait] = tBaitsAlpha[sBait] or 30
        tBaitsCount[sBait] = tBaitsCount[sBait] or 0
        tBaitsButtons[iBait] = sBait
        if iBait == Aeris.Fishing.iSelectedBait then
            tBaitsAlpha[sBait] = Lerp(FrameTime()*10, tBaitsAlpha[sBait], 40)
        else
            tBaitsAlpha[sBait] = Lerp(FrameTime()*10, tBaitsAlpha[sBait], 30)
        end

        RNDX.DrawShadows(0, iX, iY, RY(50), RY(35)+RY(50), color_black, tBaitsAlpha[sBait], 100)

        draw.SimpleText(iBait, Aeris:Font(30,"Medium"), iX+RY(50)/2, iY, color_white, TEXT_ALIGN_CENTER)

        local sIcon = Aeris.Items[sBait].icon

        RNDX.DrawMaterial(0, iX, iY+RY(35), RY(50), RY(50), color_white, Argon:Material(sIcon))
        draw.SimpleText("x"..tBaitsCount[sBait], Aeris:Font(20,"Medium"), iX+RY(50)+RY(5), iY+RY(50)+RY(35)+RY(5), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)


        iX = iX + RY(80) + RY(50)
        iBait = iBait + 1

    end

    local tItems = Aeris.Inventory.Client and Aeris.Inventory.Client.items or {}
    tBaitsCount = {}
    for sBait in pairs(Aeris.Fishing.Config.Baits) do
        tBaitsCount[sBait] = tItems[sBait] or 0
    end

end

/*hook.Add("PlayerButtonDown","Aeris:Fishing:SelectBait",function(pPlayer, iButton)

    if not IsFirstTimePredicted() then return end
    local eWeapon = pPlayer:GetActiveWeapon()
    if not IsValid(eWeapon) then return end
    if eWeapon:GetClass() != "aeris_fishingrod" then return end

    iButton = iButton - 1

    local sBait = tBaitsButtons[iButton]
    if not sBait then return end

    if Aeris.Fishing.iSelectedBait == iButton then
        Aeris.Fishing.iSelectedBait = 0
    else
        Aeris.Fishing.iSelectedBait = iButton
    end

    net.Start("Aeris:Fishing:SelectBait")

    if not tBaitsButtons[Aeris.Fishing.iSelectedBait] then
        net.WriteString("")
    else
        net.WriteString(tBaitsButtons[Aeris.Fishing.iSelectedBait])
    end
    net.SendToServer()

end)*/

local tBinds = {
    ["slot1"] = 1,
    ["slot2"] = 2,
    ["slot3"] = 3,
}

hook.Add("PlayerBindPress", "Aeris:Fishing:SelectBait", function(pPlayer, sBind, bPressed)
    local eWeapon = pPlayer:GetActiveWeapon()
    if not IsValid(eWeapon) then return end
    if eWeapon:GetClass() != "aeris_fishingrod" then return end

    if not tBinds[sBind] then return end

    local iSlot = tBinds[sBind]
    if not iSlot then return end

    local sBait = tBaitsButtons[iSlot]
    if not sBait then return end

    if Aeris.Fishing.iSelectedBait == iSlot then
        Aeris.Fishing.iSelectedBait = 0
    else
        Aeris.Fishing.iSelectedBait = iSlot
    end

    net.Start("Aeris:Fishing:SelectBait")

    if not tBaitsButtons[Aeris.Fishing.iSelectedBait] then
        net.WriteString("")
    else
        net.WriteString(tBaitsButtons[Aeris.Fishing.iSelectedBait])
    end
    net.SendToServer()
    
    return true
end)
