-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_npc_base/cl_init.lua
include("shared.lua")

local iInteractDistMax = 150
local iInteractDistFull = 90

local flHintRadius = 20
local flHintHeight = 50
local flHintMaxAngle = math.rad(50)
local flHintLerpSpeed = 8
local flHintPitchPull = 0.08
local flHintPitchMax = 4
local flHintPitchLerpSpeed = 5
local flHintIdleAmp = 0.2
local flHintIdleSpeed = 2
local flInteractHoldDuration = 0.5
local flInteractHoldDecay = 2

local function GetInteractAlpha(flDist)
    if flDist >= iInteractDistMax then return 0 end
    if flDist <= iInteractDistFull then return 1 end

    local t = (flDist - iInteractDistFull) / (iInteractDistMax - iInteractDistFull)
    t = t * t * (3 - 2 * t)

    return 1 - t
end

local function LerpRadians(flFrom, flTo, flFrac)
    local flDiff = flTo - flFrom
    if flDiff > math.pi then flDiff = flDiff - 2 * math.pi end
    if flDiff < -math.pi then flDiff = flDiff + 2 * math.pi end
    return flFrom + flDiff * flFrac
end

local function GetHintAxes(self)
    local vForward = self:GetForward()
    local vRight = self:GetRight()
    vForward.z, vRight.z = 0, 0
    vForward:Normalize()
    vRight:Normalize()
    return vForward, vRight
end

local function GetHintTargetAngle(self, pLocal)
    local vAnchor = self:GetPos() + Vector(0, 0, flHintHeight)
    local vForward, vRight = GetHintAxes(self)

    local vToPlayer = pLocal:GetPos() - vAnchor
    vToPlayer.z = 0
    if vToPlayer:LengthSqr() < 1 then return 0 end

    return math.Clamp(math.atan2(vToPlayer:Dot(vRight), vToPlayer:Dot(vForward)), -flHintMaxAngle, flHintMaxAngle)
end

local function GetHintRadialDir(self, flAngle)
    local vForward, vRight = GetHintAxes(self)
    return vForward * math.cos(flAngle) + vRight * math.sin(flAngle)
end

local function GetHintPosFromAngle(self, flAngle)
    local vAnchor = self:GetPos() + Vector(0, 0, flHintHeight)
    return vAnchor + GetHintRadialDir(self, flAngle) * flHintRadius
end

local function GetHintAngFromAngle(self, flAngle)
    local vRadial = GetHintRadialDir(self, flAngle)
    return Angle(0, vRadial:Angle().y + 90, 90)
end

local function GetHintTargetPitchZ(pLocal)
    return math.Clamp(-pLocal:EyeAngles().p * flHintPitchPull, -flHintPitchMax, flHintPitchMax)
end

local function GetHintIdleOffset(self)
    return math.sin(CurTime() * flHintIdleSpeed + self:EntIndex() * 1.37) * flHintIdleAmp
end

local function DrawShadowedText(sText, iFont, iX, iY, cColor, cShadowColor, iAlignX, iAlignY)
    iAlignX = iAlignX or TEXT_ALIGN_LEFT
    iAlignY = iAlignY or TEXT_ALIGN_TOP
    draw.SimpleText(sText, Aeris:Font(iFont, "Book", 10), iX, iY, cShadowColor, iAlignX, iAlignY)
    return draw.SimpleText(sText, Aeris:Font(iFont, "Book"), iX, iY, cColor, iAlignX, iAlignY)
end

local cShadow = Aeris:Color(70, 129, 255)

local function GetUseKeyCode()
    local sBinding = input.LookupBinding("+use")
    return sBinding and input.GetKeyCode(sBinding) or KEY_E
end

local function UpdateInteractHold(self, pLocal)

    if IsValid(Aeris.NPC.vDialog) then
        self._flHoldProgress = 0
        self._bHoldSent = false
        return 0
    end

    if self._bHoldSent then return 1 end

    local eEntity = pLocal:GetEyeTrace().Entity
    local bWatching = IsValid(eEntity) and eEntity == self
    local bHolding = bWatching and input.IsKeyDown(GetUseKeyCode())

    if LocalPlayer():InPVP() then
        bHolding = false
    end

    if bHolding then
        self._flHoldProgress = math.min((self._flHoldProgress or 0) + FrameTime() / flInteractHoldDuration, 1)
    else
        self._flHoldProgress = math.max((self._flHoldProgress or 0) - FrameTime() * flInteractHoldDecay, 0)
        if self._flHoldProgress <= 0 then
            self._bHoldSent = false
        end
    end

    if not bWatching then
        self._flHoldProgress = 0
        self._bHoldSent = false
    end

    if bHolding and self._flHoldProgress >= 1 and not self._bHoldSent then
        self._bHoldSent = true
        net.Start("Aeris.NPC:RequestOpenDialog")
        net.WriteEntity(self)
        net.SendToServer()
    end

    return self._flHoldProgress or 0
end

local flDialogLookSpeed = 8
local flDialogLookMaxYaw = 85
local flDialogLookMaxPitch = 35

function ENT:IsInDialogWithLocal()
    return Aeris and Aeris.NPC and Aeris.NPC.eDialogNPC == self
end

function ENT:GetDialogLookAngles()
    local pLocal = LocalPlayer()
    local aEnt = self:GetAngles()
    if not IsValid(pLocal) then return aEnt end

    local aTo = (pLocal:EyePos() - (self:GetPos() + Vector(0, 0, 50))):Angle()
    local flTargetYaw = math.NormalizeAngle(aTo.y - aEnt.y)
    local flTargetPitch = math.Clamp(aTo.p, -flDialogLookMaxPitch, flDialogLookMaxPitch)

    self._flDialogLookYaw = self._flDialogLookYaw or 0
    self._flDialogLookPitch = self._flDialogLookPitch or 0

    local flLerp = math.min(FrameTime() * flDialogLookSpeed, 1)
    self._flDialogLookYaw = Lerp(flLerp, self._flDialogLookYaw, math.Clamp(flTargetYaw, -flDialogLookMaxYaw, flDialogLookMaxYaw))
    self._flDialogLookPitch = Lerp(flLerp, self._flDialogLookPitch, flTargetPitch)

    return Angle(0, aEnt.y + self._flDialogLookYaw, aEnt.r)
end

function ENT:ApplyDialogHeadLook()
    local iHead = self:LookupBone("ValveBiped.Bip01_Head")
    if not iHead then return end

    self:ManipulateBoneAngles(iHead, Angle(self._flDialogLookPitch or 0, 0, 0))
end

function ENT:ResetDialogHeadLook()
    local iHead = self:LookupBone("ValveBiped.Bip01_Head")
    if not iHead then return end

    self:ManipulateBoneAngles(iHead, angle_zero)
end

function ENT:BuildBonePositions(len)
    if self:IsInDialogWithLocal() then
        self:ApplyDialogHeadLook()
    else
        self:ResetDialogHeadLook()
    end
end

function ENT:ApplyClientLookForDraw()
    if not self:IsInDialogWithLocal() then
        self._flDialogLookYaw = nil
        self._flDialogLookPitch = nil
        self._aDialogStoredAng = nil
        self:ResetDialogHeadLook()
        return
    end

    self._aDialogStoredAng = self:GetAngles()
    self:SetAngles(self:GetDialogLookAngles())
end

function ENT:RestoreDrawAngles()
    if self._aDialogStoredAng then
        self:SetAngles(self._aDialogStoredAng)
        self._aDialogStoredAng = nil
    end
end

function ENT:Draw()
    local tData = Aeris.NPC.Config[self:GetClass()]
    if not tData then self:DrawModel() return end

    local bDialog = self:IsInDialogWithLocal()

    if bDialog then
        self:ApplyClientLookForDraw()
    end

    self:DrawModel()

    if bDialog then
        self:RestoreDrawAngles()
        return
    end

    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return end

    local flDist = pLocal:GetPos():Distance(self:GetPos())
    local flAlpha = GetInteractAlpha(flDist)
    if flAlpha <= 0 then
        self._flHintAngle = nil
        self._flHintPitchZ = nil
        return
    end

    local flTargetAngle = GetHintTargetAngle(self, pLocal)
    local flLerp = math.min(FrameTime() * flHintLerpSpeed, 1)
    self._flHintAngle = self._flHintAngle and LerpRadians(self._flHintAngle, flTargetAngle, flLerp) or flTargetAngle

    local flTargetPitchZ = GetHintTargetPitchZ(pLocal)
    local flPitchLerp = math.min(FrameTime() * flHintPitchLerpSpeed, 1)
    self._flHintPitchZ = self._flHintPitchZ and Lerp(self._flHintPitchZ, flTargetPitchZ, flPitchLerp) or flTargetPitchZ

    surface.SetAlphaMultiplier(flAlpha)

    local vPos = GetHintPosFromAngle(self, self._flHintAngle)
    vPos.z = vPos.z + self._flHintPitchZ + GetHintIdleOffset(self)
    local aAng = GetHintAngFromAngle(self, self._flHintAngle)

    local iBaseX = 50

    local RNDX = Argon.RNDX

    local sUseBindName = (input.LookupBinding("+use") or "e"):upper()
    local flPressedLerp = UpdateInteractHold(self, pLocal)

    local sNPCName = tData.name

    cam.Start3D2D(vPos, aAng, 0.08)

        local iIconX = iBaseX
        local iIconR = 48
        RNDX.DrawCircle(iIconX, 0, iIconR, Aeris:Color(226, 226, 226))
        --surface.SetAlphaMultiplier(flPressedLerp*flAlpha)
        RNDX.DrawCircle(iIconX, 0, iIconR*flPressedLerp, cShadow)
        --surface.SetAlphaMultiplier(flAlpha)
        draw.SimpleText(sUseBindName, Aeris:Font(34, "Medium"), iIconX, 0, Aeris:Color(85, 87, 95), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        local iTextX = iIconX+iIconR/2+RY(14)
        DrawShadowedText("Parler", 46, iTextX, 0, color_white, cShadow, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        RNDX.DrawMaterial(0, iTextX, 25, 200, 4, color_white, Argon:Material("aeris/npc/separator.png"))
        DrawShadowedText(sNPCName, 46, iTextX, 50, color_white, cShadow, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    cam.End3D2D()

    surface.SetAlphaMultiplier(1)
end

function ENT:MakeIdleSequence()

    for _, sequence in ipairs(self:GetSequenceList()) do
        if string.find(sequence, "idle") then
            self:ResetSequence(sequence)
            return
        end
    end
    print("no sequence found for " .. self:GetClass())

end

function ENT:Think()
    if not self.IdleSequence then return end

    local iIdle = self:LookupSequence(self.IdleSequence)
    if iIdle < 1 then return end

    if self:GetSequence() ~= iIdle then self:ResetSequence(iIdle) end
    self:SetCycle(CurTime() / self:SequenceDuration(iIdle) % 1)
end

function ENT:Initialize()
    timer.Create("Aeris.NPC:MakeIdleSequence."..self:EntIndex(), 5, 0, function()
        if not IsValid(self) then return end
        if self:GetSequence() != 0 then return end
        self:MakeIdleSequence()
    end)
end
