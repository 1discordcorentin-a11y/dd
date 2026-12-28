-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/interaction/client/interface.lua
local TITLE = "INTERAGIR AVEC"
local TITLE_SPACING = 0.1
local HEADER_H = 66
local ROW_H = 50
local PAD = 8
local CHIP_SIZE = 36
local INSET = 15
local OFFSET_X = 170
local HOVER_RATE = 14
local FADE_TIME = 0.12

local COLOR_CHIP_HOVER = Color(255, 255, 255, 255 * 0.2)

local function getInteractions(pTarget)
    local pLocal = LocalPlayer()
    local tList = {}
    for _, tInteraction in ipairs(Aeris.Interaction.Config.Interactions) do
        if tInteraction.condition and not tInteraction.condition(pLocal, pTarget) then continue end

        tList[#tList + 1] = tInteraction
    end

    return tList
end

local function getMenuWidth(sName, tList)
    local iTitleW = Aeris.HUD.DrawSpacedText(TITLE, Aeris.HUD.Font(11, "Bold"), 0, 0, nil, TITLE_SPACING)
    local iW = math.max(iTitleW, Argon:GetTextWidth(sName, Aeris.HUD.Font(18, "Bold"))) + RY(INSET * 2)
    for _, tInteraction in ipairs(tList) do
        local iTextW = Argon:GetTextWidth(tInteraction.name, Aeris.HUD.Font(15, "Bold"))
        iW = math.max(iW, iTextW + RY(PAD * 2 + 7 + CHIP_SIZE + 12 + 20))
    end

    return math.ceil(iW)
end

local function addRow(vFrame, pTarget, tInteraction)
    local RNDX, tColors = Argon.RNDX, Aeris.HUD.Colors
    local cBack = ColorAlpha(tColors.Brand, 0)
    local iIconW, iIconH = RY(tInteraction.sizeIcon[1]), RY(tInteraction.sizeIcon[2])
    local flHover = 0

    local vButton = vFrame:Add("Aeris:Button")
    vButton:SetText("")
    vButton:Dock(TOP)
    vButton:SetTall(RY(ROW_H))
    vButton:DockMargin(RY(PAD), 0, RY(PAD), 0)
    vButton.Paint = function(self, w, h)
        local bHovered = self:IsHovered()
        flHover = Lerp(math.min(FrameTime() * HOVER_RATE, 1), flHover, bHovered and 1 or 0)
        cBack.a = 255 * flHover
        RNDX.Draw(RY(14), 0, 0, w, h, cBack)

        local iChip = RY(CHIP_SIZE)
        local iChipX = (h - iChip) / 2
        RNDX.Draw(RY(10), iChipX, iChipX, iChip, iChip, bHovered and COLOR_CHIP_HOVER or tColors.Surface)
        RNDX.DrawMaterial(0, iChipX + (iChip - iIconW) / 2, (h - iIconH) / 2, iIconW, iIconH,
            bHovered and color_white or tColors.Brand, tInteraction.icon)
        draw.SimpleText(tInteraction.name, Aeris.HUD.Font(15, "Bold"), iChipX + iChip + RY(12), h / 2,
            bHovered and color_white or tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    vButton.DoClick = function()
        if not IsValid(pTarget) or not isfunction(tInteraction.function_callback) then return end

        tInteraction.function_callback(pTarget)
    end
end

local function paintMenu(sName)
    local RNDX, tColors = Argon.RNDX, Aeris.HUD.Colors

    return function(_, w, h)
        local bClipping = DisableClipping(true)
        RNDX.DrawShadows(RY(22), 0, 0, w, h, tColors.Shadow, RY(10), RY(24))
        DisableClipping(bClipping)

        RNDX.Draw(RY(22), 0, 0, w, h, color_white)
        Aeris.HUD.DrawSpacedText(TITLE, Aeris.HUD.Font(11, "Bold"), RY(INSET), RY(13), tColors.Muted, TITLE_SPACING)
        draw.SimpleText(sName, Aeris.HUD.Font(18, "Bold"), RY(INSET), RY(43), tColors.Ink, TEXT_ALIGN_LEFT,
            TEXT_ALIGN_CENTER)
        RNDX.Draw(0, RY(INSET), RY(HEADER_H - 2), w - RY(INSET * 2), math.max(RY(2), 1), tColors.Surface)
    end
end

function Aeris.Interaction:OpenMenu(pTarget)
    if not IsValid(pTarget) then return end

    if IsValid(Aeris.Interaction.vFrame) then
        Aeris.Interaction.vFrame:Remove()
    end

    local tList = getInteractions(pTarget)
    if #tList == 0 then return end

    local sName = pTarget:Nick()
    local vFrame = vgui.Create("Aeris:Frame")
    vFrame:SetSize(getMenuWidth(sName, tList), RY(HEADER_H + PAD * 2 + ROW_H * #tList))
    vFrame:SetX(math.min(ScrW() / 2 + RY(OFFSET_X), ScrW() - vFrame:GetWide() - RY(20)))
    vFrame:CenterVertical()
    vFrame:DockPadding(0, RY(HEADER_H + PAD), 0, 0)
    vFrame:MakePopup()
    vFrame:SetKeyboardInputEnabled(false)
    vFrame.Paint = paintMenu(sName)
    vFrame:SetAlpha(0)
    vFrame:AlphaTo(255, FADE_TIME)
    Aeris.Interaction.vFrame = vFrame

    local fnThink = vFrame.Think
    vFrame.Think = function(self)
        fnThink(self)
        if Aeris.Interaction.vFrame ~= self then return end
        if Aeris.Interaction.IsTargetable(pTarget)
            and Aeris.Interaction.IsInReach(LocalPlayer(), pTarget, Aeris.Interaction.Config.DistanceMargin) then
            return
        end

        Aeris.Interaction:CloseMenu()
    end

    for _, tInteraction in ipairs(tList) do
        addRow(vFrame, pTarget, tInteraction)
    end
end

function Aeris.Interaction:CloseMenu()
    local vFrame = Aeris.Interaction.vFrame
    if not IsValid(vFrame) then return end

    Aeris.Interaction.vFrame = nil
    vFrame:SetMouseInputEnabled(false)
    vFrame:AlphaTo(0, FADE_TIME, 0, function()
        if IsValid(vFrame) then vFrame:Remove() end
    end)
end

hook.Add("OnContextMenuOpen", "Aeris:Interaction:OnContextMenuOpen", function()
    local pTarget = Aeris.Interaction.GetTargetPlayer()
    if not pTarget then return end

    Aeris.Interaction:OpenMenu(pTarget)
    return true
end)

hook.Add("OnContextMenuClose", "Aeris:Interaction:OnContextMenuClose", function()
    Aeris.Interaction:CloseMenu()
end)

