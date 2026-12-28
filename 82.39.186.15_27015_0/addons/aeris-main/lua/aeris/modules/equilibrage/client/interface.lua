-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/equilibrage/client/interface.lua
Aeris.Equilibrage = Aeris.Equilibrage or {}

local function SetupSmoothScroll(vScroll)
    local vBar = vScroll:GetVBar()
    vBar:SetWide(RY(4))
    vBar:SetHideButtons(true)
    vBar.Paint = function(_, w, h)
        Argon.RNDX.Draw(RY(2), 0, 0, w, h, Aeris:Color(255, 255, 255, 25))
    end
    vBar.btnGrip.Paint = function(_, w, h)
        Argon.RNDX.Draw(RY(3), 0, 0, w, h, Aeris:Color(69, 113, 208))
    end

    Aeris.SetupSmoothScroll(vScroll, vBar, { speed = 12, wheelStep = 80 })
end

local function CreateNumberEntry(vParent, nValue)
    local RNDX = Argon.RNDX

    local vBg = vgui.Create("DPanel", vParent)
    vBg:SetTall(RY(40))
    vBg:Dock(TOP)
    vBg:DockMargin(0, 0, 0, RY(8))
    vBg.Paint = function(_, w, h)
        RNDX.Draw(RY(8), 0, 0, w, h, Aeris:Color(30, 30, 30, 200))
        RNDX.DrawOutlined(RY(8), 0, 0, w, h, Aeris:Color(255, 255, 255, 25), RY(1))
    end

    local vEntry = vBg:Add("DTextEntry")
    vEntry:Dock(FILL)
    vEntry:DockMargin(RY(10), RY(6), RY(10), RY(6))
    vEntry:SetFont(Aeris:Font(18, "Light"))
    vEntry:SetTextColor(color_white)
    vEntry:SetCursorColor(Aeris:Color(69, 113, 208))
    vEntry:SetHighlightColor(Aeris:Color(69, 113, 208, 60))
    vEntry:SetDrawLanguageID(false)
    vEntry:SetNumeric(true)
    vEntry:SetText(tostring(nValue or 0))
    vEntry.Paint = function(self, w, h)
        self:DrawTextEntryText(self:GetTextColor(), self:GetHighlightColor(), self:GetCursorColor())
    end

    return vEntry, vBg
end

function Aeris.Equilibrage:CloseMenu()
    if IsValid(self.vFrame) then
        self.vFrame:Remove()
        self.vFrame = nil
    end
end

function Aeris.Equilibrage:OpenMenu()
    if not self:HasAccess(LocalPlayer()) then
        if DarkRP and DarkRP.notify then
            DarkRP.notify(LocalPlayer(), 1, 4, "Permission refusée.")
        end
        return
    end

    self:CloseMenu()

    local RNDX = Argon.RNDX
    local tByType = self:GetAttacksByType()
    local sHint = "Modifiez les stats des attaques puis sauvegardez. En jeu, les dégâts des joueurs sont multipliés par "
        .. Aeris.Fight.Config.SpellDamageMultiplier .. "."

    local vFrame = vgui.Create("Aeris:Frame")
    vFrame:SetSize(ScrW() * 0.75, ScrH() * 0.75)
    vFrame:Center()
    vFrame:MakePopup()
    vFrame:SetAlpha(0)
    vFrame:AlphaTo(255, 0.2, 0)
    Aeris:DrawBackground(vFrame)
    self.vFrame = vFrame

    vFrame.Paint = function(_, w, h)
        RNDX.Draw(RY(16), 0, RY(90), w, h - RY(90), Aeris:Color(17, 17, 17, 50))
        RNDX.DrawOutlined(RY(16), 0, RY(90), w, h - RY(90), Aeris:Color(255, 255, 255, 25), RY(2))
    end

    local vTop = vFrame:Add("DPanel")
    vTop:Dock(TOP)
    vTop:SetTall(RY(80))
    vTop:DockMargin(0, 0, 0, RY(10))
    vTop.Paint = function(_, w, h)
        RNDX.Draw(RY(16), 0, 0, w, h, Aeris:Color(69, 113, 208, 40))
        RNDX.DrawOutlined(RY(16), 0, 0, w, h, Aeris:Color(255, 255, 255, 25), RY(2))
        draw.SimpleText("Équilibrage", Aeris:Font(28, "Medium"), RY(24), RY(18), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(sHint, Aeris:Font(16, "Regular"), RY(24), RY(50), Aeris:Color(255, 255, 255, 140), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vClose = vTop:Add("Aeris:Button")
    vClose:SetText("")
    vClose:SetSize(RY(42), RY(42))
    vClose.Paint = function(_, w, h)
        RNDX.Draw(RY(8), 0, 0, w, h, Aeris:Color(40, 40, 40, 180))
        draw.SimpleText("✕", Aeris:Font(20, "Medium"), w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    vClose.ClickSound = false
    vClose.DoClick = function()
        self:CloseMenu()
    end
    vTop.PerformLayout = function(_, w, h)
        vClose:SetPos(w - RY(56), h / 2 - RY(21))
    end

    local vTypes = vFrame:Add("DScrollPanel")
    vTypes:Dock(LEFT)
    vTypes:SetWide(ScrW() * 0.14)
    vTypes:DockMargin(RY(16), 0, RY(10), RY(16))
    SetupSmoothScroll(vTypes)

    local vList = vFrame:Add("DScrollPanel")
    vList:Dock(FILL)
    vList:DockMargin(0, 0, RY(10), RY(16))
    SetupSmoothScroll(vList)

    local vRight = vFrame:Add("DPanel")
    vRight:Dock(RIGHT)
    vRight:SetWide(ScrW() * 0.26)
    vRight:DockMargin(0, 0, RY(16), RY(70))
    vRight.Paint = function(_, w, h)
        RNDX.Draw(RY(12), 0, 0, w, h, Aeris:Color(255, 255, 255, 8))
        RNDX.DrawOutlined(RY(12), 0, 0, w, h, Aeris:Color(255, 255, 255, 20), RY(2))

        if vFrame.sSelectedName then
            draw.SimpleText(vFrame.sSelectedName, Aeris:Font(26, "Bold"), w / 2, RY(18), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText(vFrame.sSelectedType or "", Aeris:Font(16, "Regular"), w / 2, RY(48), Aeris:Color(255, 255, 255, 140), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end

    local vDetails = vRight:Add("DScrollPanel")
    vDetails:Dock(FILL)
    vDetails:DockMargin(RY(12), RY(70), RY(12), RY(12))
    SetupSmoothScroll(vDetails)

    local vSave = vFrame:Add("Aeris:Button")
    vSave:SetText("")
    vSave:SetSize(RY(180), RY(42))
    vSave.Paint = function(_, w, h)
        RNDX.Draw(RY(10), 0, 0, w, h, Aeris:Color(69, 113, 208))
        draw.SimpleText("Sauvegarder", Aeris:Font(20, "Medium"), w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    vSave.DoClick = function()
        self:SaveSelectedAttack(vFrame)
    end
    vFrame.PerformLayout = function(_, w, h)
        vSave:SetPos(w - RY(196), h - RY(54))
    end

    vFrame.vDetails = vDetails
    vFrame.vList = vList
    vFrame.tEntries = {}
    vFrame.sSelectedID = nil

    local function PopulateAttacks(tAttackIDs)
        vList:Clear()
        vFrame.vSelectedBtn = nil

        for _, sID in ipairs(tAttackIDs or {}) do
            local tAttack = Aeris.Fight:GetAttack(sID)
            if not tAttack then continue end

            local vBtn = vList:Add("Aeris:Button")
            vBtn:SetText("")
            vBtn:SetTall(RY(58))
            vBtn:Dock(TOP)
            vBtn:DockMargin(0, 0, RY(8), RY(6))
            vBtn.sAttackID = sID

            vBtn.Paint = function(s, w, h)
                local bSelected = vFrame.vSelectedBtn == s
                local cBg = bSelected and Aeris:Color(69, 113, 208, 80) or (s:IsHovered() and Aeris:Color(60, 60, 60, 220) or Aeris:Color(40, 40, 40, 200))
                RNDX.Draw(RY(10), 0, 0, w, h, cBg)
                RNDX.DrawOutlined(RY(10), 0, 0, w, h, Aeris:Color(255, 255, 255, 20), RY(1))
                draw.SimpleText(tAttack.Name or sID, Aeris:Font(18, "Medium"), RY(14), RY(12), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                draw.SimpleText(sID, Aeris:Font(14, "Light"), RY(14), RY(34), Aeris:Color(255, 255, 255, 120), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end

            vBtn.DoClick = function(s)
                vFrame.vSelectedBtn = s
                self:DisplayAttack(vFrame, sID)
            end
        end
    end

    local tTypes = {}
    for sType in pairs(tByType) do
        tTypes[#tTypes + 1] = sType
    end
    table.sort(tTypes)

    for _, sType in ipairs(tTypes) do
        local vBtn = vTypes:Add("Aeris:Button")
        vBtn:SetText("")
        vBtn:SetTall(RY(42))
        vBtn:Dock(TOP)
        vBtn:DockMargin(0, 0, RY(6), RY(6))
        vBtn.Paint = function(s, w, h)
            local cBg = s:IsHovered() and Aeris:Color(255, 255, 255, 25) or Aeris:Color(255, 255, 255, 12)
            RNDX.Draw(RY(8), 0, 0, w, h, cBg)
            RNDX.DrawOutlined(RY(8), 0, 0, w, h, Aeris:Color(255, 255, 255, 20), RY(1))
            draw.SimpleText(sType, Aeris:Font(18, "Regular"), RY(12), h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        vBtn.DoClick = function()
            PopulateAttacks(tByType[sType])
        end
    end

    if tTypes[1] then
        PopulateAttacks(tByType[tTypes[1]])
    end
end

function Aeris.Equilibrage:DisplayAttack(vFrame, sAttackID)
    local tAttack = Aeris.Fight:GetAttack(sAttackID)
    if not tAttack or not IsValid(vFrame) then return end

    vFrame.sSelectedID = sAttackID
    vFrame.sSelectedName = tAttack.Name or sAttackID
    vFrame.sSelectedType = tAttack.Type or "neutral"
    vFrame.tEntries = {}

    local vDetails = vFrame.vDetails
    vDetails:Clear()

    for _, sKey in ipairs(self:GetAttackAttributeKeys(sAttackID)) do
        local vLabel = vDetails:Add("DPanel")
        vLabel:SetTall(RY(22))
        vLabel:Dock(TOP)
        vLabel.Paint = function(_, w, h)
            draw.SimpleText(sKey, Aeris:Font(16, "Medium"), 0, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local vEntry = select(1, CreateNumberEntry(vDetails, tAttack[sKey] or 0))
        vFrame.tEntries[sKey] = vEntry
    end
end

function Aeris.Equilibrage:SaveSelectedAttack(vFrame)
    if not IsValid(vFrame) or not vFrame.sSelectedID then return end

    local tValues = {}
    for sKey, vEntry in pairs(vFrame.tEntries or {}) do
        if IsValid(vEntry) then
            tValues[sKey] = tonumber(vEntry:GetValue()) or 0
        end
    end

    self.Overrides[vFrame.sSelectedID] = tValues
    self:ApplyOverrides(vFrame.sSelectedID, tValues)

    net.Start("Aeris.Equilibrage:SaveAttack")
        net.WriteString(vFrame.sSelectedID)
        net.WriteTable(tValues)
    net.SendToServer()

    if DarkRP and DarkRP.notify then
        DarkRP.notify(LocalPlayer(), 0, 4, "Équilibrage sauvegardé.")
    end
end

concommand.Add("equilibrage", function()
    Aeris.Equilibrage:OpenMenu()
end)

net.Receive("Aeris.Equilibrage:SendOverrides", function()
    local tPayload = net.ReadTable() or {}

    for sAttackID, tValues in pairs(tPayload) do
        Aeris.Equilibrage.Overrides[sAttackID] = tValues
        Aeris.Equilibrage:ApplyOverrides(sAttackID, tValues)
    end

    MsgC(Color(69, 113, 208), "[Equilibrage] ", color_white,
        "Sync reçue (", table.Count(tPayload), ")\n")
end)

