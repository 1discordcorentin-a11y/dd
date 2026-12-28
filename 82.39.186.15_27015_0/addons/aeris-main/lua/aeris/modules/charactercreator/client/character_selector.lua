-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/character_selector.lua
local TEAM_SIZE = 5
local SPACING = 40
local CARD_W, CARD_H = 330, 136
local CARD_GAP = 22
local TEAM_ICON = 34
local GREETING = {key = "za_btl_win", once = true}

local UI = Aeris.ZA.UI
local COLORS = UI.Colors
local Scene = Aeris.ZA.Scene

local function fAskTrainerRename(iSlot, tDraft)
    local tCfg = Aeris.CharacterCreator.Config.Trainer
    local sPrice = DarkRP.formatMoney(tCfg.RenamePrice)
    local sLengths = tCfg.MinNameLength .. " à " .. tCfg.MaxNameLength .. " caractères"

    local function fShowError(sContent)
        Aeris.Modals:CreateModal({
            title = "Renommage impossible",
            content = sContent,
            confirm = "OK",
        })
    end

    if not LocalPlayer():canAfford(tCfg.RenamePrice) then
        fShowError("Il vous faut au moins " .. sPrice .. " sur vous.")
        return
    end

    Aeris.Modals:CreateModal({
        title = "Renommer le personnage",
        content = "Prénom et nom, " .. sLengths .. " chacun. Prix : " .. sPrice,
        type = "textentry",
        placeholder = tDraft.firstName .. " " .. tDraft.lastName,
        confirm = "Renommer",
        callback = function(_, tData)
            local sFirst, sLast = string.match(tData.entry_value, "^%s*(%S+)%s+(.+)$")
            local bValid, sFirstName, sLastName = Aeris.CharacterCreator:ValidateTrainerNames(sFirst, sLast)

            if not bValid then
                fShowError("Entrez un prénom et un nom de " .. sLengths .. " chacun.")
                return
            end

            net.Start("Aeris:CharacterCreator:RenameTrainer")
            net.WriteUInt(iSlot, 3)
            net.WriteString(sFirstName)
            net.WriteString(sLastName)
            net.SendToServer()
        end,
    })
end

local function askDelete(iSlot)
    if not Aeris.CharacterCreator:HasDeleteMoney(LocalPlayer()) then
        local sMinMoney = DarkRP.formatMoney(Aeris.CharacterCreator:GetDeleteMinMoney())
        Aeris.Modals:CreateModal({
            title = "Suppression impossible",
            content = "Il vous faut au moins " .. sMinMoney .. " sur vous.",
            confirm = "OK",
        })
        return
    end

    Aeris.Modals:CreateModal({
        title = "Supprimer le personnage",
        content = "Cette action est définitive. Supprimer ce personnage ?",
        confirm = "Supprimer",
        type = "two-choices",
        second_choice_text = "Annuler",
        callback = function()
            net.Start("Aeris:CharacterCreator:DeleteCharacter")
            net.WriteUInt(iSlot, 3)
            net.SendToServer()
        end,
    })
end

local function getEntries(tSlots, iUnlockedSlots)
    local CC = Aeris.CharacterCreator
    local tEntries = {}

    for iSlot = 1, CC.SlotCount or CC.Config.MaxSlots do
        local tChar = tSlots[iSlot] or {}
        local bAnim = iSlot == CC:GetAnimSlot()
        local tEntry = {slot = iSlot, isLocked = iSlot > iUnlockedSlots and not bAnim, isAnim = bAnim}
        tEntry.trainer = tChar.trainer
        tEntry.pokemon = tChar.type == "pokemon" and CC:GetPokemonByID(tChar.character_id) or nil
        if tEntry.trainer or tEntry.pokemon then tEntry.char = tChar end
        tEntries[iSlot] = tEntry
    end

    return tEntries
end

local function getName(tEntry)
    if tEntry.pokemon then return Aeris.Surnom:Format(tEntry.char.surnom, tEntry.pokemon.name) end

    return tEntry.trainer.firstName .. " " .. tEntry.trainer.lastName
end

local function getRole(tEntry)
    if tEntry.isLocked then return "Réservé aux VIP" end
    if tEntry.isAnim then return "Personnage d'animation" end

    return tEntry.pokemon and "Pokémon" or "Dresseur · Niv. " .. tEntry.char.level
end

local function getNewLabel(tEntry)
    if tEntry.isLocked then return "Réservé aux VIP" end

    return tEntry.isAnim and "Personnage d'animation" or "Nouveau personnage"
end

local function drawTeam(tEntry, iX, iY)
    local tTeam = Aeris.PokemonCatch and Aeris.PokemonCatch:GetClientTeam(tEntry.slot) or {}
    for i = 1, TEAM_SIZE do
        local tPokemon = tTeam[i]
        if tPokemon and tPokemon.character_id then
            Aeris.PokemonIcon:Draw(Argon.RNDX, tPokemon.character_id, iX, iY, RY(TEAM_ICON), RY(TEAM_ICON))
            iX = iX + RY(TEAM_ICON + 8)
        end
    end
end

local function drawNewCard(tEntry, w, h, flHover)
    Argon.RNDX.Draw(RY(24), 0, 0, w, h, tEntry.isLocked and COLORS.Dark or COLORS.Dark:Lerp(COLORS.Brand, flHover))
    local iTextX = RY(80)
    if tEntry.isLocked then
        iTextX = RY(28)
    else
        Argon.RNDX.DrawMaterial(0, RY(28), h / 2 - RY(17), RY(34), RY(34), color_white, UI.Icon("plus"))
    end
    UI.Text(getNewLabel(tEntry), 22, "Bold", iTextX, h / 2, color_white)
end

local function drawCard(tEntry, w, h, flHover, bActive)
    local RNDX = Argon.RNDX
    RNDX.DrawShadows(RY(24), 0, 0, w, h, COLORS.Shadow, RY(6), RY(16))
    RNDX.Draw(RY(24), 0, 0, w, h, bActive and COLORS.Brand or COLORS.Panel)
    if flHover > 0.02 and not bActive then
        RNDX.DrawOutlined(RY(24), 0, 0, w, h, ColorAlpha(COLORS.Brand, flHover * 255), RY(3))
    end

    local cText, cSoft = bActive and color_white or COLORS.Text, bActive and color_white or COLORS.Soft
    UI.Text(getName(tEntry), 25, "Bold", RY(26), RY(34), cText)
    UI.Text(getRole(tEntry), 19, "Medium", RY(26), RY(64), cSoft)
    if tEntry.char.isLookPending then
        UI.Text("Apparence à refaire, gratuitement", 18, "SemiBold", RY(26), RY(102), cText)
    elseif tEntry.trainer then
        drawTeam(tEntry, RY(26), RY(84))
    end
end

local function sendSelect(tEntry)
    net.Start("Aeris:CharacterCreator:SelectCharacter")
    net.WriteUInt(tEntry.slot, 3)
    net.WriteString(tEntry.char.type)
    net.WriteString(tEntry.char.character_id)
    net.SendToServer()

    if Aeris.PokemonCatch then
        Aeris.PokemonCatch.ActiveCharacterSlot = tEntry.slot
    end
end

function Aeris.CharacterCreator:CloseCharacterSelector()
    if not IsValid(self.vCharacterSelector) then return end

    self.vCharacterSelector:Remove()
    self.vCharacterSelector = nil
    Scene.Close()
end

local function create(tEntry)
    Aeris.CharacterCreator:CloseCharacterSelector()
    Aeris:PlaySound("common_decide", 0.4)
    Aeris.CharacterCreator.CreatingSlot = tEntry.slot

    net.Start("Aeris:CharacterCreator:EnterWaitingZone")
    net.WriteUInt(tEntry.slot, 3)
    net.SendToServer()

    Aeris.CharacterCreator:OpenMainFrame()
end

local function play(tEntry)
    Aeris.CharacterCreator:CloseCharacterSelector()
    if tEntry.char.isLookPending then
        Aeris.ZA.Creator.OpenLook(tEntry.slot, tEntry.trainer.za, function() sendSelect(tEntry) end)
        return
    end

    Aeris:PlaySound("ccc/play", 0.4)
    sendSelect(tEntry)
end

local function addActors(tEntries)
    for iSlot, tEntry in ipairs(tEntries) do
        local iOffset = (iSlot - (#tEntries + 1) / 2) * SPACING
        if tEntry.trainer then
            tEntry.actor = Scene.AddActor(tEntry.trainer.za, iOffset, iSlot)
        elseif tEntry.pokemon then
            tEntry.actor = Scene.AddPokemon(tEntry.pokemon.model, iOffset)
        end
    end
end

local function addCard(vFrame, tState, tEntry, iTotal)
    local iW = RY(CARD_W)
    local iSpan = iTotal * iW + (iTotal - 1) * RY(CARD_GAP)

    local vCard = vgui.Create("DButton", vFrame)
    vCard:SetText("")
    vCard:SetSize(iW, RY(CARD_H))
    vCard:SetPos((ScrW() - iSpan) / 2 + (tEntry.slot - 1) * (iW + RY(CARD_GAP)), ScrH() - RY(262))
    vCard:SetCursor(tEntry.isLocked and "no" or "hand")
    vCard.Paint = function(self, w, h)
        self.flHover = Lerp(RealFrameTime() * 12, self.flHover or 0, self:IsHovered() and 1 or 0)
        if tEntry.char then
            drawCard(tEntry, w, h, self.flHover, tState.selected == tEntry)
        else
            drawNewCard(tEntry, w, h, self.flHover)
        end

        return true
    end
    vCard.DoClick = function()
        if tEntry.char then
            UI.Click()
            tState.select(tEntry)
        elseif not tEntry.isLocked then
            create(tEntry)
        end
    end
end

local function addActions(vFrame, tState)
    local function hasSelection() return tState.selected ~= nil end
    local function canPlay() return hasSelection() and not tState.selected.isLocked end
    local tActions = {
        {label = "Jouer", icon = "jouer", w = 210, color = COLORS.Brand, hover = COLORS.BrandHover,
            isEnabled = canPlay, click = function() play(tState.selected) end},
        {label = "Renommer", icon = "modifier", w = 210,
            isEnabled = function() return canPlay() and tState.selected.trainer ~= nil end,
            click = function() fAskTrainerRename(tState.selected.slot, tState.selected.trainer) end},
        {label = "Supprimer", icon = "corbeille", w = 210, hover = COLORS.Danger, isEnabled = hasSelection,
            click = function() askDelete(tState.selected.slot) end}
    }
    local iX = (ScrW() - RY(210) * #tActions - RY(14) * (#tActions - 1)) / 2
    for _, tAction in ipairs(tActions) do
        tAction.w, tAction.h, tAction.size, tAction.iconSize = RY(tAction.w), RY(60), 21, RY(24)
        UI.Button(vFrame, tAction):SetPos(iX, ScrH() - RY(100))
        iX = iX + tAction.w + RY(14)
    end
end

function Aeris.CharacterCreator:OpenCharacterSelector(tSlots, iUnlockedSlots, bClosable)
    self:CloseCharacterSelector()

    local tEntries = getEntries(tSlots or {}, iUnlockedSlots or 1)
    local tState = {}
    function tState.select(tEntry)
        tState.selected = tEntry
        if tEntry.trainer then Scene.Play(tEntry.actor, GREETING) end
    end

    Scene.Open()
    Scene.Clear()
    Scene.focus, Scene.shift = nil, 0
    Scene.SetView("groupe", true)
    addActors(tEntries)

    local vFrame = vgui.Create("EditablePanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:MakePopup()
    self.vCharacterSelector, Scene.owner = vFrame, vFrame

    local function fClose()
        self:CloseCharacterSelector()
        net.Start("Aeris:CharacterCreator:CloseSelector")
        net.SendToServer()
    end

    vFrame.OnKeyCodePressed = function(_, iKey)
        if not bClosable or iKey ~= KEY_ESCAPE then return end

        gui.HideGameUI()
        fClose()
    end

    local vTitle = UI.Panel(vFrame, RY(36), RY(36), RY(300), RY(88))
    local fnPaint = vTitle.Paint
    vTitle.Paint = function(panel, w, h)
        fnPaint(panel, w, h)
        UI.Text("Vos personnages", 28, "Bold", RY(24), RY(34), COLORS.Text)
        UI.Text("Choisissez qui vous incarnez", 18, "Medium", RY(24), RY(62), COLORS.Soft)
    end

    for _, tEntry in ipairs(tEntries) do addCard(vFrame, tState, tEntry, #tEntries) end
    addActions(vFrame, tState)
    if bClosable then
        UI.Button(vFrame, {w = RY(54), h = RY(54), icon = "fermer", iconSize = RY(22), click = fClose})
            :SetPos(ScrW() - RY(90), RY(36))
    end

    for _, tEntry in ipairs(tEntries) do
        if tEntry.char then return tState.select(tEntry) end
    end
end

