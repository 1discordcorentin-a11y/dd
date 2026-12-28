-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/npc/client/interface.lua
local flDialogCamBlend = 0
local flDialogCamBehind = 20
local flDialogCamSide = -40
local flDialogCamUp = 10

local function Smoothstep(t)
    t = math.Clamp(t, 0, 1)
    return t * t * (3 - 2 * t)
end

function Aeris.NPC:GetDialogCameraView(eNPC)
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or not IsValid(eNPC) then return end

    local vPlayer = pLocal:GetPos() + Vector(0, 0, 50)
    local vNPC = eNPC:GetPos() + Vector(0, 0, eNPC:OBBMaxs().z * 0.55)

    local vDir = vNPC - vPlayer
    vDir.z = 0
    if vDir:LengthSqr() < 1 then
        vDir = eNPC:GetForward()
        vDir.z = 0
    end
    vDir:Normalize()

    local vSide = vDir:Cross(Vector(0, 0, 1))
    local vCam = vPlayer - vDir * flDialogCamBehind - vSide * flDialogCamSide + Vector(0, 0, flDialogCamUp)
    local vLook = LerpVector(0.35, vPlayer, vNPC) + Vector(0, 0, 8)

    local tr = util.TraceLine({
        start = vLook,
        endpos = vCam,
        mask = MASK_SOLID,
        filter = function(ent)
            return ent ~= pLocal and ent ~= eNPC
        end,
    })
    if tr.Hit then
        vCam = tr.HitPos + tr.Normal * 6
    end

    return vCam, (vLook - vCam):Angle()
end

function Aeris.NPC:CalcDialogCamera(ply, origin, angles, fov)
    if not self.bDialogCamera or ply ~= LocalPlayer() then return end

    local tCam = self.DialogCamera
    if not tCam then return end

    local flBlend = Smoothstep((CurTime() - tCam.fStart) / flDialogCamBlend)
    local vTarget, aTarget

    if tCam.bStopping then
        if flBlend >= 1 then
            self.bDialogCamera = false
            self.DialogCamera = nil
            self:ClearDialogNPC()
            hook.Remove("CalcView", "Aeris.NPC:DialogCamera")
            self._bDialogCamHook = false
            return
        end

        vTarget, aTarget = tCam.vTo, tCam.aTo
        return {
            origin = LerpVector(flBlend, tCam.vFrom, vTarget),
            angles = LerpAngle(flBlend, tCam.aFrom, aTarget),
            fov = fov,
            drawviewer = true,
        }
    end

    if not IsValid(tCam.eNPC) then return end

    vTarget, aTarget = self:GetDialogCameraView(tCam.eNPC)
    if not vTarget then return end

    return {
        origin = LerpVector(flBlend, tCam.vFrom, vTarget),
        angles = LerpAngle(flBlend, tCam.aFrom, aTarget),
        fov = fov,
        drawviewer = true,
    }
end

function Aeris.NPC:SetDialogNPC(eNPC)
    self.eDialogNPC = eNPC
end

function Aeris.NPC:ClearDialogNPC()
    local eNPC = self.eDialogNPC
    if IsValid(eNPC) then
        eNPC._flDialogLookYaw = nil
        eNPC._flDialogLookPitch = nil
        eNPC._aDialogStoredAng = nil
        eNPC._flHoldProgress = 0
        eNPC._bHoldSent = false
    end
    self.eDialogNPC = nil
end

function Aeris.NPC:StartDialogCamera(eNPC)
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or not IsValid(eNPC) then return end

    self:SetDialogNPC(eNPC)
    self.bDialogCamera = true
    self.DialogCamera = {
        eNPC = eNPC,
        vFrom = pLocal:EyePos(),
        aFrom = pLocal:EyeAngles(),
        fStart = CurTime(),
    }

    if self._bDialogCamHook then return end
    self._bDialogCamHook = true

    hook.Add("CalcView", "Aeris.NPC:DialogCamera", function(ply, origin, angles, fov)
        return Aeris.NPC:CalcDialogCamera(ply, origin, angles, fov)
    end)
end

function Aeris.NPC:StopDialogCamera()
    if not self.bDialogCamera then return end

    local pLocal = LocalPlayer()
    local tCam = self.DialogCamera
    if not IsValid(pLocal) or not tCam or not IsValid(tCam.eNPC) then
        self.bDialogCamera = false
        self.DialogCamera = nil
        self:ClearDialogNPC()
        hook.Remove("CalcView", "Aeris.NPC:DialogCamera")
        self._bDialogCamHook = false
        return
    end

    local vFrom, aFrom = self:GetDialogCameraView(tCam.eNPC)
    if not vFrom then
        self.bDialogCamera = false
        self.DialogCamera = nil
        self:ClearDialogNPC()
        hook.Remove("CalcView", "Aeris.NPC:DialogCamera")
        self._bDialogCamHook = false
        return
    end

    self.DialogCamera = {
        eNPC = tCam.eNPC,
        bStopping = true,
        vFrom = vFrom,
        aFrom = aFrom,
        vTo = pLocal:EyePos(),
        aTo = pLocal:EyeAngles(),
        fStart = CurTime(),
    }
end

local iTypewriterCPS = 50
local iTypewriterSoundStep = 3
local fSkipCooldown = 0.3

local function GetStepTexts(tStep)
    if tStep.texts and #tStep.texts > 0 then return tStep.texts end
    if tStep.description then return { tStep.description } end
    return { "" }
end

local function GetButtonLabel(tButton)
    local sLabel = tButton.label or tButton.text
    if isfunction(sLabel) then return sLabel() end
    return sLabel or ""
end

local function GetTypewriterLength(sText)
    if utf8 then return utf8.len(sText) end
    return #sText
end

function Aeris.NPC:OpenDialog(sClass, eNPC)

    if IsValid(self.vDialog) then
        self.vDialog._bForceRemove = true
        self.vDialog:_fnBaseRemove()
        self.vDialog = nil
        self.bClosingDialog = false
    end

    Aeris:PlaySound("message", 0.4)

    local tData = Aeris.NPC.Config[sClass]
    if not tData then return end

    local tSteps = tData.steps
    if not tSteps then return end

    local vFrame = vgui.Create("EditablePanel")
    vFrame._fnBaseRemove = vFrame.Remove
    vFrame.Remove = function(self)
        if self._bForceRemove then
            return self:_fnBaseRemove()
        end
        Aeris.NPC:CloseDialog()
    end

    vFrame:MakePopup()
    self.vDialog = vFrame
    self:SetDialogNPC(eNPC)

    vFrame.iCurrStep = 1
    vFrame.iCurrText = 1
    vFrame.bShowSelector = false
    vFrame.sTypewriterFull = ""
    vFrame.iTypewriterChars = 0
    vFrame.fTypewriterStart = 0
    vFrame.fNextSkip = 0

    local vSelector = vgui.Create("DPanel")
    vSelector:SetVisible(false)
    vFrame.vSelector = vSelector

    local function GetCurrentStep()
        return tSteps[vFrame.iCurrStep]
    end

    local function GetNPCName()
        local tStep = GetCurrentStep()
        return (tStep and tStep.name) or tData.name or "NPC"
    end

    local function ResetTypewriter(sText)
        vFrame.sTypewriterFull = sText or ""
        vFrame.iTypewriterChars = 0
        vFrame.fTypewriterStart = CurTime()
    end

    local function GetTypewriterMax()
        return GetTypewriterLength(vFrame.sTypewriterFull or "")
    end

    function vFrame:IsTypewriterComplete()
        return self.iTypewriterChars >= GetTypewriterMax()
    end

    function vFrame:CanSkipText()
        return not self.bShowSelector
    end

    local function UpdateSelectorPosition()
        if not IsValid(vSelector) then return end
        vFrame:LayoutSelector()
    end

    local function LoadCurrentText()
        local tTexts = GetStepTexts(GetCurrentStep())
        ResetTypewriter(tTexts[vFrame.iCurrText] or "")
    end

    local function ShowSelector()
        local tStep = GetCurrentStep()
        local tButtons = tStep.buttons or {}
        if #tButtons == 0 then
            Aeris.NPC:CloseDialog()
            return
        end

        vFrame.bShowSelector = true
        vSelector:SetVisible(true)
        vSelector:MakePopup()
        UpdateSelectorPosition()
    end

    function vFrame:TrySkip()
        if not self:CanSkipText() or RealTime() < self.fNextSkip then return end
        self.fNextSkip = RealTime() + fSkipCooldown

        if not self:IsTypewriterComplete() then
            self.iTypewriterChars = GetTypewriterMax()
            self.fTypewriterStart = -math.huge
            return
        end

        Aeris:PlaySound("common_decide", 0.4)

        local tTexts = GetStepTexts(GetCurrentStep())
        if self.iCurrText < #tTexts then
            self.iCurrText = self.iCurrText + 1
            LoadCurrentText()
            return
        end

        ShowSelector()
    end

    local function ReloadSelector()
        vSelector:Clear()
        local tButtons = GetCurrentStep().buttons or {}
        vFrame:BuildChoices(tButtons, GetButtonLabel)
    end

    vFrame.GetNPCName = GetNPCName

    function vFrame:GetTexts()
        return GetStepTexts(GetCurrentStep())
    end

    self:StyleDialog(vFrame, eNPC)
    ReloadSelector()

    function vFrame:Think()
        if self.bShowSelector then return end

        local iMax = GetTypewriterMax()
        local iTarget = math.floor((CurTime() - (self.fTypewriterStart or 0)) * iTypewriterCPS)
        local iChars = math.min(iTarget, iMax)
        if math.ceil(iChars / iTypewriterSoundStep) > math.ceil(self.iTypewriterChars / iTypewriterSoundStep) then
            Aeris:PlaySound("common_item_count", 0.25, math.random(95, 105))
        end
        self.iTypewriterChars = iChars

        UpdateSelectorPosition()
    end

    function vFrame:GoToStep(iStep)
        self.iCurrStep = iStep
        if not tSteps[self.iCurrStep] then
            self:Remove()
            return
        end

        self.iCurrText = 1
        self.bShowSelector = false
        vSelector:SetVisible(false)
        LoadCurrentText()
        ReloadSelector()
    end

    local sUseBinding = input.LookupBinding("+use")
    local iUseKey = sUseBinding and input.GetKeyCode(sUseBinding) or KEY_E

    hook.Add("PlayerButtonDown", "Aeris.NPC:DialogSkip", function(ply, iButton)
        if ply ~= LocalPlayer() then return end
        if not IsValid(vFrame) or vFrame.bShowSelector then return end

        if iButton == KEY_SPACE or iButton == MOUSE_LEFT or iButton == iUseKey then
            vFrame:TrySkip()
        end
    end)

    vFrame.OnRemove = function()
        hook.Remove("PlayerButtonDown", "Aeris.NPC:DialogSkip")
        if IsValid(vSelector) then
            vSelector:Remove()
        end
        if vFrame._bForceRemove then
            Aeris.NPC.vDialog = nil
            Aeris.NPC.bClosingDialog = false
        end
    end

    LoadCurrentText()

    vFrame:SetAlpha(0)
    vFrame:AlphaTo(255, 0.2, 0)

    return vFrame
end

net.Receive("Aeris.NPC:Healed", function()
    notification.AddLegacy("Vous vous êtes soigné", NOTIFY_HINT, 4)
end)

local flTransitionFade = 0.2
local flTransitionHold = 1

local function PlayScreenTransition(fOnBlack, fOnDone)
    local RNDX = Argon.RNDX

    local vOverlay = vgui.Create("EditablePanel")
    vOverlay:SetSize(ScrW(), ScrH())
    vOverlay:MakePopup()
    vOverlay:Center()
    vOverlay:SetAlpha(0)
    vOverlay.Paint = function(_, w, h)
        RNDX.Draw(0, 0, 0, w, h, Aeris:Color(10, 10, 10))
    end

    vOverlay:AlphaTo(255, flTransitionFade, 0, function()
        if not IsValid(vOverlay) then return end
        if fOnBlack then fOnBlack() end

        timer.Simple(flTransitionHold, function()
            if not IsValid(vOverlay) then return end
            vOverlay:AlphaTo(0, flTransitionFade, 0, function()
                if IsValid(vOverlay) then vOverlay:Remove() end
                if fOnDone then fOnDone() end
            end)
        end)
    end)
end

local function Transition(eNPC, fCallback)
    PlayScreenTransition(function()
        if IsValid(eNPC) then
            Aeris.NPC:StartDialogCamera(eNPC)
        end
    end, fCallback)
end

function Aeris.NPC:CloseDialogNow()
    local vDialog = self.vDialog
    if IsValid(vDialog) then
        vDialog._bForceRemove = true
        vDialog:Remove()
    end

    self.vDialog = nil
    self.bClosingDialog = false
    self.bDialogCamera = false
    self.DialogCamera = nil
    self._bDialogCamHook = false
    hook.Remove("CalcView", "Aeris.NPC:DialogCamera")
    self:ClearDialogNPC()
end

function Aeris.NPC:CloseDialog()
    if self.bClosingDialog then return end
    if not IsValid(self.vDialog) then
        self:ClearDialogNPC()
        self:StopDialogCamera()
        return
    end

    self.bClosingDialog = true

    local vDialog = self.vDialog
    local vSelector = vDialog.vSelector

    hook.Remove("PlayerButtonDown", "Aeris.NPC:DialogSkip")

    if IsValid(vSelector) then
        vSelector:SetVisible(false)
    end

    vDialog:AlphaTo(0, flTransitionFade, 0, function()
        if not IsValid(vDialog) then
            self.bClosingDialog = false
            return
        end

        PlayScreenTransition(function()
            if IsValid(vSelector) then vSelector:Remove() end
            self:StopDialogCamera()
            self:ClearDialogNPC()
        end, function()
            if IsValid(vDialog) then
                vDialog._bForceRemove = true
                vDialog:_fnBaseRemove()
            end
            self.vDialog = nil
            self.bClosingDialog = false
        end)
    end)
end


net.Receive("Aeris.NPC:OpenDialog", function()

    local eNPC = net.ReadEntity()
    if not IsValid(eNPC) then return end
    local sClass = eNPC:GetClass()

    Transition(eNPC, function()
        Aeris.NPC:OpenDialog(sClass, eNPC)
    end)

end)

