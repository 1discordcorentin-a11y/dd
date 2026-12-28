-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/bodyparts.lua
Aeris.CharacterCreator.BodyParts = Aeris.CharacterCreator.BodyParts or {}
Aeris.CharacterCreator.BodyParts.tPlayerModelPanels = Aeris.CharacterCreator.BodyParts.tPlayerModelPanels or {}

local Corps = Aeris.ZA.Corps

function Aeris.CharacterCreator.BodyParts:GetState(vParent)
    if not IsValid(vParent) then return end

    return { parts = vParent.ZaParts or {} }
end

function Aeris.CharacterCreator.BodyParts:Clear(vParent)
    if vParent and vParent.ZaSheet then Corps.Clear(vParent) end
end

function Aeris.CharacterCreator.BodyParts:ApplyDraft(vParent, tDraft)
    if not IsValid(vParent) or not tDraft then return false end

    local tSheet = Aeris.CharacterCreator:GetSheet(tDraft)
    if vParent:GetModel() ~= Aeris.ZA.Sheet.GetHeadModel(tSheet) then
        self:Clear(vParent)
        return false
    end

    if vParent.ZaSheet ~= tSheet then Corps.Apply(vParent, tSheet) end
    Corps.SetSlot(vParent, tDraft.zaSlot or Corps.sheetSlots[tSheet])

    return true
end

function Aeris.CharacterCreator.BodyParts:LayoutParts(vParent)
    if not IsValid(vParent) then return end

    vParent:InvalidateBoneCache()
    vParent:SetupBones()

    for _, vPart in pairs(vParent.ZaParts or {}) do
        if IsValid(vPart) then vPart:SetupBones() end
    end
end

function Aeris.CharacterCreator.BodyParts:DrawPreviewAssembly(vParent)
    if not IsValid(vParent) then return end

    self:LayoutParts(vParent)
    vParent:DrawModel()

    for _, vPart in pairs(vParent.ZaParts or {}) do
        if IsValid(vPart) then vPart:DrawModel() end
    end
end

function Aeris.CharacterCreator.BodyParts:ClearModelPanel(vPanel)
    if not IsValid(vPanel) then return end

    if IsValid(vPanel.AerisBodyPartsEntity) then
        self:Clear(vPanel.AerisBodyPartsEntity)
    end

    if IsValid(vPanel.Entity) and vPanel.Entity ~= vPanel.AerisBodyPartsEntity then
        self:Clear(vPanel.Entity)
    end

    vPanel.AerisBodyPartsEntity = nil
end

function Aeris.CharacterCreator.BodyParts:UnhookModelPanel(vPanel)
    if not IsValid(vPanel) then return end

    self:ClearModelPanel(vPanel)

    Aeris.ModelView:InitPanel(vPanel, vPanel.tModelViewSettings)
    vPanel.PreDrawModel = function() return true end
    vPanel.PostDrawModel = function() end
    vPanel.AerisTrainerHooked = nil
    vPanel.AerisTrainerHookOnRemove = nil
    vPanel.fnModelViewExtraBounds = nil
    vPanel.bAerisTrainerFitReady = nil
    vPanel.sAerisTrainerFitToken = nil
    vPanel.bFitted = false

    if IsValid(vPanel.Entity) then
        vPanel.Entity:SetLocalPos(vector_origin)
    end
end

function Aeris.CharacterCreator.BodyParts:CloseModelPanel(vPanel)
    if not IsValid(vPanel) then return end

    self:UnhookModelPanel(vPanel)
end

function Aeris.CharacterCreator.BodyParts:HookModelPanel(vPanel, fnGetDraft)
    if not IsValid(vPanel) then return end

    local tBodyParts = self
    local fnBaseLayout = vPanel.LayoutEntity

    local fnBasePreDraw = vPanel.PreDrawModel
    local fnBasePostDraw = vPanel.PostDrawModel

    if not vPanel.AerisTrainerHookOnRemove then
        local fnPanelOnRemove = vPanel.OnRemove

        vPanel.OnRemove = function(self)
            tBodyParts:ClearModelPanel(self)
            tBodyParts:UnhookModelPanel(self)

            if fnPanelOnRemove then
                fnPanelOnRemove(self)
            end
        end

        vPanel.AerisTrainerHookOnRemove = true
    end

    vPanel.fnModelViewExtraBounds = function(vParent)
        local tExtra = {}

        for _, vPart in pairs(vParent.ZaParts or {}) do
            if IsValid(vPart) then
                tExtra[#tExtra + 1] = vPart
            end
        end

        return tExtra
    end

    vPanel.LayoutEntity = function(self, ent)
        if fnBaseLayout then fnBaseLayout(self, ent) end
        if not IsValid(ent) then return end

        if self.AerisBodyPartsEntity ~= ent then
            if IsValid(self.AerisBodyPartsEntity) then
                tBodyParts:Clear(self.AerisBodyPartsEntity)
            end

            self.AerisBodyPartsEntity = ent
            self.bFitted = false
            self.bAerisTrainerFitReady = nil
            Aeris.ModelView:ResetTrainerHeadSequence(self, ent)
        end

        tBodyParts:ApplyDraft(ent, fnGetDraft())
        tBodyParts:LayoutParts(ent)

        if Aeris.ModelView then
            Aeris.ModelView:ApplyTrainerAvatarFit(self, ent)
        end
    end

    vPanel.PreDrawModel = function(self, ent)
        if not IsValid(ent) then return false end

        tBodyParts:DrawPreviewAssembly(ent)

        if fnBasePreDraw then
            fnBasePreDraw(self, ent)
        end

        return false
    end

    vPanel.PostDrawModel = function(self, ent)
        if fnBasePostDraw then
            fnBasePostDraw(self, ent)
        end
    end

    vPanel.AerisBodyPartsEntity = IsValid(vPanel.Entity) and vPanel.Entity or nil
    vPanel.bFitted = false

    if IsValid(vPanel.Entity) then
        Aeris.ModelView:ResetTrainerHeadSequence(vPanel, vPanel.Entity)
        self:ApplyDraft(vPanel.Entity, fnGetDraft())
    end

    vPanel.AerisTrainerHooked = true
    vPanel.sAerisTrainerFitToken = nil

    if Aeris.ModelView and IsValid(vPanel.Entity) then
        Aeris.ModelView:ApplyTrainerAvatarFit(vPanel, vPanel.Entity)
    end
end

function Aeris.CharacterCreator.BodyParts:SyncPlayerModelPanel(vPanel, fnGetPlayer)
    if not IsValid(vPanel) then return end

    fnGetPlayer = fnGetPlayer or vPanel.AerisGetPlayer or function() return LocalPlayer() end

    local ply = fnGetPlayer()
    local bTrainer = IsValid(ply) and ply:GetCharacterType() == "trainer"
    local tDraft = IsValid(ply) and ply:GetTrainerDraft()

    if bTrainer and tDraft then
        if not vPanel.AerisTrainerHooked then
            self:HookModelPanel(vPanel, function()
                local p = fnGetPlayer()
                if not IsValid(p) then return end
                return p:GetTrainerDraft()
            end)
        elseif Aeris.ModelView and IsValid(vPanel.Entity) then
            Aeris.ModelView:ApplyTrainerAvatarFit(vPanel, vPanel.Entity)
        end

        return
    end

    vPanel.bAerisTrainerFitReady = nil
    vPanel.sAerisTrainerFitToken = nil

    if not vPanel.AerisTrainerHooked then return end

    self:UnhookModelPanel(vPanel)
end

function Aeris.CharacterCreator.BodyParts:RefreshPlayerModelPanels()
    for vPanel in pairs(self.tPlayerModelPanels) do
        if IsValid(vPanel) then
            if vPanel.AerisTrainerHooked and IsValid(vPanel.Entity) then
                local fnGetPlayer = vPanel.AerisGetPlayer or function() return LocalPlayer() end
                local ply = fnGetPlayer()
                local tDraft = IsValid(ply) and ply:GetTrainerDraft()

                if tDraft then
                    self:ApplyDraft(vPanel.Entity, tDraft)
                end
            end

            self:SyncPlayerModelPanel(vPanel)
        else
            self.tPlayerModelPanels[vPanel] = nil
        end
    end
end

function Aeris.CharacterCreator.BodyParts:SetupPlayerModelPanel(vParent, tOptions)
    tOptions = tOptions or {}

    local fnGetPlayer = tOptions.getPlayer or function() return LocalPlayer() end
    local ply = fnGetPlayer()
    local sLastModel = IsValid(ply) and ply:GetModel() or ""
    local sLastCharType = IsValid(ply) and ply:GetCharacterType() or ""
    local fnUserThink = tOptions.think

    local vPanel = Aeris.ModelView:SetupPanel(vParent, {
        model = sLastModel ~= "" and sLastModel or "models/error.mdl",
        preset = tOptions.preset or "HUD",
        key = tOptions.key,
        paintedManually = tOptions.paintedManually,
        size = tOptions.size,
        pos = tOptions.pos,
        think = function(vPanel, vParent)
            local ply = fnGetPlayer()
            if not IsValid(ply) then return end

            local sModel = ply:GetModel()
            local sCharType = ply:GetCharacterType()

            if sModel ~= sLastModel or sCharType ~= sLastCharType then
                sLastModel = sModel
                sLastCharType = sCharType

                if vPanel.AerisTrainerHooked then
                    self:UnhookModelPanel(vPanel)
                else
                    self:ClearModelPanel(vPanel)
                end

                Aeris.ModelView:ApplyModel(vPanel, sModel, tOptions.preset or "HUD")
            end

            self:SyncPlayerModelPanel(vPanel, fnGetPlayer)

            if fnUserThink then
                fnUserThink(vPanel, vParent)
            end
        end,
    })

    vPanel.AerisGetPlayer = fnGetPlayer
    Aeris.ModelView:WrapPlayerPanelPaint(vPanel)
    self.tPlayerModelPanels[vPanel] = true

    local fnOnRemove = vPanel.OnRemove
    vPanel.OnRemove = function(panel)
        Aeris.CharacterCreator.BodyParts:ClearModelPanel(panel)

        Aeris.CharacterCreator.BodyParts.tPlayerModelPanels[panel] = nil
        panel.AerisTrainerHooked = nil

        if fnOnRemove then
            fnOnRemove(panel)
        end
    end

    self:SyncPlayerModelPanel(vPanel, fnGetPlayer)

    return vPanel
end

function Aeris.CharacterCreator:SetupPlayerModelPanel(vParent, tOptions)
    return self.BodyParts:SetupPlayerModelPanel(vParent, tOptions)
end

