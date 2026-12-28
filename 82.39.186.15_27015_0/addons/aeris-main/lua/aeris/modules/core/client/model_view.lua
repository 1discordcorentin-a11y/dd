-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/model_view.lua
Aeris.ModelView = Aeris.ModelView or {}
Aeris.ModelView.Cache = Aeris.ModelView.Cache or {}

Aeris.ModelView.DefaultSettings = {
    fitMode = "full",
    distanceMult = 1.8,
    fovBase = 45,
    yaw = 35,
    fovMin = 25,
    fovMax = 70,
    boundsThreshold = 0.1,
    lookAtZRatio = 0.05,
    camSideMult = 0.65,
    camUpMult = 0.2,
    fovRadiusMult = 2,
    interactive = false,
    orbitYawSpeed = 0.4,
    orbitPitchSpeed = 0.4,
    orbitPitchMin = -35,
    orbitPitchMax = 35,
    zoomSpeed = 0.1,
    zoomMin = 0.6,
    zoomMax = 1.75,
    panSpeed = 0.35,
}

Aeris.ModelView.Presets = {
    CharacterCreator = {
        distanceMult = 1.8,
        fovBase = 45,
        yaw = 35,
        interactive = true,
    },
    HUD = {
        fitMode = "upper",
        distanceMult = 1.8,
        fovBase = 45,
        yaw = 70,
        lookAtZRatio = 0.6,
        upperHeightRatio = 0.7,
        camSideMult = 0.55,
        camUpMult = 0.12,
        Trainer = {
            trainerCamDist = 60,
            trainerCamSide = 0,
            trainerCamForward = 0.5,
            trainerCamUp = 0,
            trainerLookAtUp = 1.5,
            trainerModelHeight = -3,
            trainerFov = 50,
        },
    },
}

function Aeris.ModelView:MergeSettings(tSettings)
    local tMerged = table.Copy(self.DefaultSettings)

    if tSettings then
        for sKey, xValue in pairs(tSettings) do
            tMerged[sKey] = xValue
        end
    end

    return tMerged
end

function Aeris.ModelView:GetPreset(sPreset)
    if not sPreset then return nil end
    return self.Presets and self.Presets[sPreset]
end

function Aeris.ModelView:ResolveSettings(tSettingsOrPreset)
    if isstring(tSettingsOrPreset) then
        local tPreset = table.Copy(self:GetPreset(tSettingsOrPreset) or {})
        tPreset.Trainer = nil
        return self:MergeSettings(tPreset)
    end

    return self:MergeSettings(tSettingsOrPreset)
end

function Aeris.ModelView:ResetOrbit(vPanel)
    if not IsValid(vPanel) then return end

    vPanel.fOrbitYaw = 0
    vPanel.fOrbitPitch = 0
    vPanel.fOrbitZoom = 1
    vPanel.vOrbitPan = Vector(0, 0, 0)
    vPanel.sAerisDragMode = nil
    vPanel.AerisOrbitDragging = false
end

function Aeris.ModelView:GetPanAxes(vPanel)
    local vDir = vPanel.vOrbitCamDir or Vector(1, 1, 0.2)

    local vRight = vDir:Cross(Vector(0, 0, 1))
    if vRight:LengthSqr() < 0.0001 then
        vRight = Vector(0, 1, 0)
    else
        vRight:Normalize()
    end

    local vUp = vRight:Cross(vDir)
    vUp:Normalize()

    return vRight, vUp
end

function Aeris.ModelView:GetPanScale(vPanel, tCfg)
    tCfg = tCfg or vPanel.tModelViewSettings or {}
    local fZoom = vPanel.fOrbitZoom or 1

    return ((vPanel.iOrbitDistance or 50) / math.max(vPanel:GetTall(), 1)) * (tCfg.panSpeed or 0.35) / fZoom
end

function Aeris.ModelView:StoreBaseCamera(vPanel, vLookAt, vCamPos, iFov)
    if not IsValid(vPanel) then return end

    vPanel.vOrbitBaseLookAt = Vector(vLookAt)
    vPanel.vOrbitCamDir = (vCamPos - vLookAt)
    if vPanel.vOrbitCamDir:LengthSqr() > 0 then
        vPanel.vOrbitCamDir:Normalize()
    end

    vPanel.iOrbitDistance = vCamPos:Distance(vLookAt)
    vPanel.iOrbitBaseFov = iFov
end

function Aeris.ModelView:StoreBaseCameraFromPanel(vPanel)
    if not IsValid(vPanel) then return end

    self:StoreBaseCamera(vPanel, vPanel:GetLookAt(), vPanel:GetCamPos(), vPanel:GetFOV())
end

function Aeris.ModelView:ApplyOrbitCamera(vPanel)
    if not IsValid(vPanel) or not vPanel.vOrbitBaseLookAt or not vPanel.vOrbitCamDir then return end

    local tCfg = vPanel.tModelViewSettings or {}
    local fZoom = math.Clamp(vPanel.fOrbitZoom or 1, tCfg.zoomMin or 0.6, tCfg.zoomMax or 1.75)
    vPanel.fOrbitZoom = fZoom

    local vLookAt = vPanel.vOrbitBaseLookAt + (vPanel.vOrbitPan or vector_origin)
    local iDist = (vPanel.iOrbitDistance or 0) / fZoom

    vPanel:SetLookAt(vLookAt)
    vPanel:SetCamPos(vLookAt + vPanel.vOrbitCamDir * iDist)
end

function Aeris.ModelView:ApplyEntityAngles(vPanel, ent, tCfg)
    if not IsValid(vPanel) or not IsValid(ent) then return end

    tCfg = tCfg or vPanel.tModelViewSettings or {}

    if tCfg.interactive then
        ent:SetAngles(Angle(vPanel.fOrbitPitch or 0, (tCfg.yaw or 0) + (vPanel.fOrbitYaw or 0), 0))
        vPanel.bAnglesSet = true
        return
    end

    if not vPanel.bAnglesSet then
        ent:SetAngles(Angle(0, tCfg.yaw or 0, 0))
        vPanel.bAnglesSet = true
    end
end

function Aeris.ModelView:EnableInteractive(vPanel)
    if not IsValid(vPanel) then return end

    local tCfg = vPanel.tModelViewSettings
    if not tCfg or not tCfg.interactive then return end

    vPanel:SetMouseInputEnabled(true)

    vPanel.OnMousePressed = function(self, iMouseCode)
        local iX, iY = self:LocalCursorPos()

        if iMouseCode == MOUSE_LEFT then
            self.sAerisDragMode = "pan"
            self.AerisOrbitDragging = true
            self:MouseCapture(true)
            self.iOrbitPressX = iX
            self.iOrbitPressY = iY
            self.vOrbitPressPan = Vector(self.vOrbitPan or vector_origin)
            return
        end

        if iMouseCode == MOUSE_RIGHT then
            self.sAerisDragMode = "orbit"
            self.AerisOrbitDragging = true
            self:MouseCapture(true)
            self.iOrbitPressX = iX
            self.iOrbitPressY = iY
            self.fOrbitPressYaw = self.fOrbitYaw or 0
            self.fOrbitPressPitch = self.fOrbitPitch or 0
        end
    end

    vPanel.OnMouseReleased = function(self, iMouseCode)
        if iMouseCode == MOUSE_LEFT and self.sAerisDragMode == "pan" then
            self.sAerisDragMode = nil
            self.AerisOrbitDragging = false
            self:MouseCapture(false)
            return
        end

        if iMouseCode == MOUSE_RIGHT and self.sAerisDragMode == "orbit" then
            self.sAerisDragMode = nil
            self.AerisOrbitDragging = false
            self:MouseCapture(false)
        end
    end

    vPanel.OnCursorMoved = function(self, iX, iY)
        if not self.AerisOrbitDragging or not self.sAerisDragMode then return end

        local tSettings = self.tModelViewSettings or {}
        local iDx = iX - (self.iOrbitPressX or iX)
        local iDy = iY - (self.iOrbitPressY or iY)

        if self.sAerisDragMode == "pan" then
            local vRight, vUp = Aeris.ModelView:GetPanAxes(self)
            local fScale = Aeris.ModelView:GetPanScale(self, tSettings)

            self.vOrbitPan = (self.vOrbitPressPan or vector_origin)
                + vRight * iDx * fScale
                + vUp * iDy * fScale

            Aeris.ModelView:ApplyOrbitCamera(self)
            return
        end

        if self.sAerisDragMode == "orbit" then
            self.fOrbitYaw = (self.fOrbitPressYaw or 0) + iDx * (tSettings.orbitYawSpeed or 0.4)
            self.fOrbitPitch = math.Clamp(
                (self.fOrbitPressPitch or 0) + iDy * (tSettings.orbitPitchSpeed or 0.4),
                tSettings.orbitPitchMin or -35,
                tSettings.orbitPitchMax or 35
            )
        end
    end

    vPanel.OnMouseWheeled = function(self, iDelta)
        local tSettings = self.tModelViewSettings or {}
        local fOldZoom = self.fOrbitZoom
        self.fOrbitZoom = math.Clamp(
            (self.fOrbitZoom or 1) + iDelta * (tSettings.zoomSpeed or 0.1),
            tSettings.zoomMin or 0.6,
            tSettings.zoomMax or 1.75
        )
        if self.fOrbitZoom ~= fOldZoom then Aeris:PlaySound(iDelta > 0 and "common_zoom_in" or "common_zoom_out", 0.3) end

        Aeris.ModelView:ApplyOrbitCamera(self)
        return true
    end
end

function Aeris.ModelView:ComputeHudCameraFromBounds(vMin, vMax, tSettings)
    tSettings = self:MergeSettings(tSettings)

    local vCenter = (vMin + vMax) * 0.5
    local vSize = vMax - vMin
    local iRadius = vSize:Length() * 0.5

    if iRadius <= 0 then return end

    local vLookAt, iFitRadius

    if tSettings.fitMode == "upper" then
        local iUpperH = vSize.z * (tSettings.upperHeightRatio or 0.55)
        iFitRadius = math.max(vSize.x, vSize.y, iUpperH) * 0.5
        vLookAt = Vector(vCenter.x, vCenter.y, vMin.z + vSize.z * tSettings.lookAtZRatio)
    else
        iFitRadius = iRadius
        vLookAt = vCenter + Vector(0, 0, vSize.z * tSettings.lookAtZRatio)
    end

    local iDist = iFitRadius * tSettings.distanceMult
    local vCamPos = vLookAt + Vector(
        iDist * tSettings.camSideMult,
        iDist * tSettings.camSideMult,
        iDist * tSettings.camUpMult
    )
    local iFov = math.Clamp(
        tSettings.fovBase + iFitRadius * tSettings.fovRadiusMult,
        tSettings.fovMin,
        tSettings.fovMax
    )

    return vLookAt, vCamPos, iFov
end

function Aeris.ModelView:ComputeHudCamera(ent, tSettings)
    if not IsValid(ent) then return end

    local vMin, vMax = ent:GetRenderBounds()
    return self:ComputeHudCameraFromBounds(vMin, vMax, tSettings)
end

function Aeris.ModelView:PrepareHudEntity(ent, tSettings)
    if not IsValid(ent) then return end

    tSettings = self:MergeSettings(tSettings)

    ent:SetPos(vector_origin)
    ent:SetLocalPos(vector_origin)
    ent:SetAngles(Angle(0, tSettings.yaw or 0, 0))
end

function Aeris.ModelView:ApplyHudCameraFit(vPanel, ent, sModel)
    if not IsValid(vPanel) or not IsValid(ent) or vPanel.bFitted then return false end

    local tSettings = vPanel.tModelViewSettings or {}
    local vMin, vMax = ent:GetRenderBounds()

    if vMax:Distance(vMin) <= (tSettings.boundsThreshold or 0.1) then return false end

    local vLookAt, vCamPos, iFov = self:ComputeHudCamera(ent, tSettings)
    if not vLookAt then return false end

    vPanel:SetLookAng(nil)
    vPanel:SetLookAt(vLookAt)
    vPanel:SetCamPos(vCamPos)
    vPanel:SetFOV(iFov)
    vPanel.bFitted = true

    if sModel and not self:UsesTrainerHudFit(vPanel) then
        self.Cache[self:GetCacheKey(sModel, tSettings)] = {
            cam_pos = Vector(vCamPos),
            lookAt = Vector(vLookAt),
            fov = iFov,
        }
    end

    return true
end

function Aeris.ModelView:AdvanceHudEntityAnimation(vPanel, ent)
    if not IsValid(vPanel) or not IsValid(ent) then return end
    if self:ShouldSkipEntitySequence(vPanel) then return end

    local flNow = CurTime()
    local flLast = vPanel.flHudAnimAdvance or flNow

    ent:FrameAdvance(flNow - flLast)
    vPanel.flHudAnimAdvance = flNow
end


function Aeris.ModelView:FindIdleSequence(ent)
    if not IsValid(ent) or not ent.GetSequenceList then return end

    for _, sSequence in ipairs(ent:GetSequenceList()) do
        if isstring(sSequence) and string.find(string.lower(sSequence), "idle", 1, true) then
            return sSequence
        end
    end
end

function Aeris.ModelView:SetupEntitySequence(ent, vPanel)
    if not IsValid(ent) then return end

    local sIdle = self:FindIdleSequence(ent)
    if not sIdle then return end

    ent:ResetSequence(sIdle)
end

function Aeris.ModelView:IsTrainerPanel(vPanel)
    return IsValid(vPanel) and (vPanel.AerisTrainerHooked or vPanel.fnModelViewExtraBounds)
end

function Aeris.ModelView:ShouldSkipEntitySequence(vPanel)
    if not IsValid(vPanel) then return false end
    if self:IsTrainerPanel(vPanel) then return true end

    
    return self:IsTrainerAvatarPanel(vPanel)
end

function Aeris.ModelView:ResetTrainerHeadSequence(vPanel, ent)
    ent = ent or (IsValid(vPanel) and vPanel.Entity)
    if not IsValid(ent) then return end

    local iSeq = ent:LookupSequence("walk_all")
    if iSeq <= 0 then iSeq = ent:LookupSequence("WalkUnarmed_all") end
    if iSeq <= 0 then iSeq = ent:LookupSequence("walk_all_moderate") end
    if iSeq > 0 then
        ent:ResetSequence(iSeq)
    end

    ent:SetPlaybackRate(0)
    ent:SetCycle(0)

    if IsValid(vPanel) then
        vPanel.bSeqSet = true
    end
end

function Aeris.ModelView:GetPanelPlayer(vPanel)
    if not IsValid(vPanel) or not vPanel.AerisGetPlayer then return end

    local ply = vPanel.AerisGetPlayer()
    if not IsValid(ply) then return end

    return ply
end

function Aeris.ModelView:UsesTrainerHudFit(vPanel)
    if not IsValid(vPanel) or not vPanel.AerisTrainerHooked or not vPanel.AerisGetPlayer then
        return false
    end

    local ply = vPanel.AerisGetPlayer()
    return IsValid(ply) and ply:GetCharacterType() == "trainer"
end

function Aeris.ModelView:IsTrainerAvatarPanel(vPanel)
    if self:UsesTrainerHudFit(vPanel) then return true end

    local ply = self:GetPanelPlayer(vPanel)
    return IsValid(ply) and ply:GetCharacterType() == "trainer"
end

function Aeris.ModelView:ShouldDeferTrainerFit(vPanel)
    if not IsValid(vPanel) then return false end
    if self:UsesTrainerHudFit(vPanel) then return true end

    local ply = self:GetPanelPlayer(vPanel)
    if IsValid(ply) and ply:GetCharacterType() == "trainer" and not vPanel.AerisTrainerHooked then
        return true
    end

    return false
end

local sTrainerFitHash

function Aeris.ModelView:GetTrainerFitProfileHash()
    local tTrainer = self.Presets.HUD and self.Presets.HUD.Trainer
    if not tTrainer then return "trainer" end

    sTrainerFitHash = sTrainerFitHash or util.CRC(util.TableToJSON(tTrainer))

    return sTrainerFitHash
end

function Aeris.ModelView:GetTrainerAvatarFitToken(vPanel, ent)
    local sModel = IsValid(ent) and ent:GetModel() or ""
    return self:GetTrainerFitProfileHash() .. ":" .. sModel
end

function Aeris.ModelView:GetTrainerHeadFocus(ent)
    if not IsValid(ent) then return end

    for _, sBone in ipairs({
        "ValveBiped.Bip01_Head1",
        "ValveBiped.Bip01_Neck1",
        "head",
    }) do
        local iBone = ent:LookupBone(sBone)
        if iBone then
            local vPos = ent:GetBonePosition(iBone)
            if vPos then return vPos end
        end
    end

    local vMin, vMax = ent:GetRenderBounds()
    local vSize = vMax - vMin

    return ent:LocalToWorld(Vector(0, 0, vMin.z + vSize.z * 0.9))
end

function Aeris.ModelView:ApplyTrainerAvatarFit(vPanel, ent)
    if not self:UsesTrainerHudFit(vPanel) then return end

    ent = ent or vPanel.Entity
    if not IsValid(ent) then return end

    ent:SetLocalPos(vector_origin)

    local tSettings = self:GetPanelFitSettings(vPanel)
    local vHead = self:GetTrainerHeadFocus(ent)
    if not vHead then return end

    local ang = ent:GetAngles()
    local vRight = ang:Right()
    local vForward = ang:Forward()
    local vUp = ang:Up()
    local fDist = tSettings.trainerCamDist or 20

    local vLookAt = vHead + vUp * (tSettings.trainerLookAtUp or 0)
    local vCamPos = vLookAt
        + vRight * fDist * (tSettings.trainerCamSide or 0.5)
        + vForward * fDist * (tSettings.trainerCamForward or 0.3)
        + vUp * fDist * (tSettings.trainerCamUp or 0.05)

    local fModelHeight = tSettings.trainerModelHeight or 0
    if fModelHeight ~= 0 then
        ent:SetLocalPos(Vector(0, 0, fModelHeight))
    end

    local sToken = self:GetTrainerAvatarFitToken(vPanel, ent)

    
    if vPanel.sAerisTrainerFitToken ~= sToken then
        vPanel.fOrbitZoom = 1
        vPanel.vOrbitPan = vector_origin
    end

    vPanel:SetLookAng(nil)
    vPanel:SetLookAt(vLookAt)
    vPanel:SetCamPos(vCamPos)
    vPanel:SetFOV(tSettings.trainerFov or 26)
    self:StoreBaseCamera(vPanel, vLookAt, vCamPos, vPanel:GetFOV())
    self:ApplyOrbitCamera(vPanel)

    vPanel.sAerisTrainerFitToken = sToken
    vPanel.bFitted = true
end

function Aeris.ModelView:WrapPlayerPanelPaint(vPanel)
    if not IsValid(vPanel) or vPanel.AerisTrainerPaintWrapped then return end

    local fnOldPaint = vPanel.Paint

    vPanel.Paint = function(self, w, h)
        if not Aeris.ModelView:UsesTrainerHudFit(self) or not IsValid(self.Entity) then
            return fnOldPaint(self, w, h)
        end

        self:LayoutEntity(self.Entity)
        Aeris.ModelView:ApplyTrainerAvatarFit(self, self.Entity)

        local x, y = self:LocalToScreen(0, 0)
        local ang = self.aLookAngle

        if not ang then
            ang = (self.vLookatPos - self.vCamPos):Angle()
        end

        cam.Start3D(self.vCamPos, ang, self.fFOV, x, y, w, h, 5, self.FarZ or 4096)

        render.SuppressEngineLighting(true)
        render.SetLightingOrigin(self.Entity:GetPos())
        render.ResetModelLighting(self.colAmbientLight.r / 255, self.colAmbientLight.g / 255, self.colAmbientLight.b / 255)
        render.SetColorModulation(self.colColor.r / 255, self.colColor.g / 255, self.colColor.b / 255)
        render.SetBlend((self:GetAlpha() / 255) * (self.colColor.a / 255))

        for i = 0, 6 do
            local col = self.DirectionalLight[i]
            if col then
                render.SetModelLighting(i, col.r / 255, col.g / 255, col.b / 255)
            end
        end

        self:DrawModel()

        render.SuppressEngineLighting(false)
        cam.End3D()

        self.LastPaint = RealTime()
    end

    vPanel.AerisTrainerPaintWrapped = true
end

function Aeris.ModelView:EnsureTrainerAvatarFit(vPanel, ent)
    self:ApplyTrainerAvatarFit(vPanel, ent)
end

function Aeris.ModelView:GetPanelFitSettings(vPanel)
    local tSettings = self:MergeSettings(vPanel and vPanel.tModelViewSettings)

    if not self:UsesTrainerHudFit(vPanel) then
        return tSettings
    end

    local tTrainer = self.Presets.HUD and self.Presets.HUD.Trainer
    if not tTrainer then return tSettings end

    for sKey, xValue in pairs(tTrainer) do
        tSettings[sKey] = xValue
    end

    return tSettings
end

function Aeris.ModelView:GetFitBounds(ent, vPanel, tSettings)
    if not IsValid(ent) then return end

    tSettings = tSettings or self:GetPanelFitSettings(vPanel)

    if tSettings.fitBoundsMode == "head" then
        local vMin, vMax = ent:GetRenderBounds()
        local vSize = vMax - vMin
        local fRatio = tSettings.headHeightRatio or 0.25

        vMin = Vector(vMin.x, vMin.y, vMax.z - vSize.z * fRatio)

        return vMin, vMax
    end

    local vMin, vMax = ent:GetRenderBounds()

    if not vPanel or not vPanel.fnModelViewExtraBounds then
        return vMin, vMax
    end

    for _, vExtra in ipairs(vPanel.fnModelViewExtraBounds(ent) or {}) do
        if IsValid(vExtra) then
            local vExtraMin, vExtraMax = vExtra:GetRenderBounds()
            vMin.x = math.min(vMin.x, vExtraMin.x)
            vMin.y = math.min(vMin.y, vExtraMin.y)
            vMin.z = math.min(vMin.z, vExtraMin.z)
            vMax.x = math.max(vMax.x, vExtraMax.x)
            vMax.y = math.max(vMax.y, vExtraMax.y)
            vMax.z = math.max(vMax.z, vExtraMax.z)
        end
    end

    return vMin, vMax
end

Aeris.ModelView.CacheKeyFields = {
    "fitMode",
    "distanceMult",
    "fovBase",
    "fovMin",
    "fovMax",
    "fovRadiusMult",
    "lookAtZRatio",
    "camSideMult",
    "camUpMult",
    "upperHeightRatio",
    "fitBoundsMode",
    "headHeightRatio",
}

function Aeris.ModelView:GetCacheKey(sModel, tSettings)
    local tParts = { sModel }

    for _, sField in ipairs(self.CacheKeyFields) do
        local xValue = tSettings[sField]
        tParts[#tParts + 1] = xValue == nil and "_" or tostring(xValue)
    end

    return table.concat(tParts, ":")
end

function Aeris.ModelView:AutoFit(vPanel, ent, sModel, tSettings, vMin, vMax)
    tSettings = tSettings or vPanel.tModelViewSettings

    if not tSettings.interactive then
        self:PrepareHudEntity(ent, tSettings)
        return self:ApplyHudCameraFit(vPanel, ent, sModel)
    end

    vMin, vMax = vMin or self:GetFitBounds(ent, vPanel, tSettings)
    if not vMin or not vMax then return end

    local vLookAt, vCamPos, iFov = self:ComputeHudCameraFromBounds(vMin, vMax, tSettings)
    if not vLookAt then return end

    vPanel:SetLookAt(vLookAt)
    vPanel:SetCamPos(vCamPos)
    vPanel:SetFOV(iFov)
    self:StoreBaseCamera(vPanel, vLookAt, vCamPos, iFov)
    self:ApplyOrbitCamera(vPanel)

    if sModel then
        self.Cache[self:GetCacheKey(sModel, tSettings)] = {
            cam_pos = Vector(vCamPos),
            lookAt = Vector(vLookAt),
            fov = iFov,
        }
    end
end

function Aeris.ModelView:TryAutoFit(vPanel, ent, sModel, tSettings)
    if not IsValid(vPanel) or not IsValid(ent) or vPanel.bFitted then return end

    tSettings = tSettings or vPanel.tModelViewSettings

    if not tSettings.interactive then
        self:ApplyHudCameraFit(vPanel, ent, sModel)
        return
    end

    tSettings = self:GetPanelFitSettings(vPanel)

    local vMin, vMax = self:GetFitBounds(ent, vPanel, tSettings)
    if not vMin or not vMax or vMax:Distance(vMin) <= tSettings.boundsThreshold then return end

    self:AutoFit(vPanel, ent, sModel, tSettings, vMin, vMax)
    vPanel.bFitted = true
end

function Aeris.ModelView:InitPanel(vPanel, tSettings)
    vPanel.tModelViewSettings = self:MergeSettings(tSettings)
    vPanel:SetPaintBackground(false)
    vPanel:SetText("")

    vPanel.LayoutEntity = function(self, ent)
        local tCfg = self.tModelViewSettings

        if Aeris.ModelView:ShouldDeferTrainerFit(self) then
            Aeris.ModelView:ApplyEntityAngles(self, ent, tCfg)

            if not self.bSeqSet and Aeris.ModelView:ShouldSkipEntitySequence(self) then
                self.bSeqSet = true
            end

            return
        end

        if tCfg.interactive then
            Aeris.ModelView:ApplyEntityAngles(self, ent, tCfg)

            if not self.bSeqSet and not Aeris.ModelView:ShouldSkipEntitySequence(self) then
                Aeris.ModelView:SetupEntitySequence(ent, self)
                self.bSeqSet = true
            elseif not self.bSeqSet then
                self.bSeqSet = true
            end

            Aeris.ModelView:TryAutoFit(self, ent, self.sModelPath)
            return
        end

        
        Aeris.ModelView:PrepareHudEntity(ent, tCfg)

        if not self.bFitted then
            Aeris.ModelView:ApplyHudCameraFit(self, ent, self.sModelPath)
        end

        if not Aeris.ModelView:ShouldSkipEntitySequence(self) then
            if not self.bSeqSet then
                Aeris.ModelView:SetupEntitySequence(ent, self)
                self.bSeqSet = true
            end

            Aeris.ModelView:AdvanceHudEntityAnimation(self, ent)
        elseif not self.bSeqSet then
            self.bSeqSet = true
        end
    end

    self:EnableInteractive(vPanel)
end

function Aeris.ModelView:ApplyModel(vPanel, sModel, tSettingsOrPreset)
    if not IsValid(vPanel) then return end

    tSettings = self:ResolveSettings(tSettingsOrPreset or vPanel.tModelViewSettings)
    vPanel.tModelViewSettings = tSettings
    vPanel.sModelPath = sModel
    vPanel.bAnglesSet = false
    vPanel.bSeqSet = false
    vPanel.bFitted = false
    vPanel.bAerisTrainerFitReady = nil
    vPanel.sAerisTrainerFitToken = nil
    vPanel.flHudAnimAdvance = nil
    self:ResetOrbit(vPanel)
    self:EnableInteractive(vPanel)
    vPanel:SetModel(sModel)

    if IsValid(vPanel.Entity) then
        self:SetupEntitySequence(vPanel.Entity, vPanel)
        vPanel.bSeqSet = true
    end

    local bDeferFit = self:ShouldDeferTrainerFit(vPanel)

    local tCached = not bDeferFit and self.Cache[self:GetCacheKey(sModel, tSettings)]
    if tCached then
        vPanel:SetCamPos(tCached.cam_pos)
        vPanel:SetLookAt(tCached.lookAt)
        vPanel:SetFOV(tCached.fov)
        vPanel.bFitted = true

        if tSettings.interactive then
            self:StoreBaseCameraFromPanel(vPanel)
            self:ApplyOrbitCamera(vPanel)
        end
    elseif not bDeferFit then
        timer.Simple(0, function()
            if not IsValid(vPanel) or not IsValid(vPanel.Entity) or vPanel.bFitted then return end

            if tSettings.interactive then
                Aeris.ModelView:TryAutoFit(vPanel, vPanel.Entity, sModel, tSettings)
            else
                Aeris.ModelView:PrepareHudEntity(vPanel.Entity, tSettings)
                Aeris.ModelView:ApplyHudCameraFit(vPanel, vPanel.Entity, sModel)
            end
        end)
    end

    if self:IsTrainerPanel(vPanel) then
        self:ResetTrainerHeadSequence(vPanel)
    end
end


function Aeris.ModelView:SetupPanel(vParent, tOptions)
    tOptions = tOptions or {}

    local sKey = tOptions.key or "vModelPanel"
    local tSettings = self:ResolveSettings(tOptions.preset or tOptions.settings)
    local vPanel = tOptions.panel

    if not IsValid(vPanel) then
        if IsValid(vParent) then
            vPanel = vParent:Add("DModelPanel")
            vParent[sKey] = vPanel
        else
            vPanel = vgui.Create("DModelPanel")
        end

        self:InitPanel(vPanel, tSettings)

        if tOptions.think then
            vPanel.ModelViewThink = tOptions.think
            vPanel.Think = function(self)
                self:ModelViewThink(vParent)
            end
        end

        if tOptions.paintedManually then
            vPanel:SetPaintedManually(true)
        end

        if tOptions.size then
            vPanel:SetSize(tOptions.size[1], tOptions.size[2])
        end

        if tOptions.pos then
            vPanel:SetPos(tOptions.pos[1], tOptions.pos[2])
        end
    else
        vPanel.tModelViewSettings = tSettings
        self:EnableInteractive(vPanel)
    end

    if tOptions.model then
        self:ApplyModel(vPanel, tOptions.model, tSettings)
    end

    return vPanel
end

function Aeris.ModelView:OverlayLayout(vPanel, vParent, fnGetAnim, iOverlayW)
    if not IsValid(vPanel) or not IsValid(vParent) then return end

    local iAnim = fnGetAnim()
    iOverlayW = iOverlayW or RY(835)

    vPanel:SetPos(vParent:GetWide() - iOverlayW * iAnim, 0)
    vPanel:SetSize(iOverlayW, vParent:GetTall())
end

