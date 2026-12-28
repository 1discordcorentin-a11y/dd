-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/network.lua
Aeris.CharacterCreator.PlayerTrainerDrafts = Aeris.CharacterCreator.PlayerTrainerDrafts or {}

net.Receive("Aeris:CharacterCreator:SyncTrainerAppearance", function()
    local sSteamID = net.ReadString()
    if sSteamID == "" then return end

    local pPlayer = player.GetBySteamID(sSteamID)

    if not net.ReadBool() then
        Aeris.CharacterCreator.PlayerTrainerDrafts[sSteamID] = nil

        if IsValid(pPlayer) then
            Aeris.CharacterCreator:ClearTrainerCharacter(pPlayer)
        end

        return
    end

    local tDraft = Aeris.CharacterCreator:ReadTrainerDraft()
    Aeris.CharacterCreator.PlayerTrainerDrafts[sSteamID] = tDraft

    if not IsValid(pPlayer) then return end

    Aeris.CharacterCreator:ScheduleTrainerBodyPartsReload()
end)

net.Receive("Aeris:CharacterCreator:OnCharacterLoaded", function()
    local sSteamID = net.ReadString()
    local sType = net.ReadString()
    if sSteamID == "" or sType == "trainer" then return end

    local pPlayer = player.GetBySteamID(sSteamID)
    if not IsValid(pPlayer) then return end

    Aeris.CharacterCreator.PlayerTrainerDrafts[sSteamID] = nil
    Aeris.CharacterCreator:ClearTrainerCharacter(pPlayer)
end)

net.Receive("Aeris:CharacterCreator:TrainerCreated", function()
    local iSlot = net.ReadUInt(3)

    Aeris.CharacterCreator.CreatingSlot = iSlot

    Aeris.ZA.Creator.Remove()

    if IsValid(Aeris.CharacterCreator.vMainFrame) then
        Aeris.CharacterCreator.vMainFrame:Remove()
    end

    hook.Run("Aeris:CharacterCreator:TrainerCreated", iSlot)
end)

net.Receive("Aeris:CharacterCreator:OpenCreator", function()
    Aeris.CharacterCreator.CreatingSlot = 1

    Aeris.CharacterCreator:CloseCharacterSelector()

    Aeris.ZA.Creator.Remove()

    local function fOpen()
        Aeris.CharacterCreator:OpenMainFrame()
    end

    if Aeris.TitleScreen and Aeris.TitleScreen:DeferAction(fOpen) then return end
    fOpen()
end)

Aeris.CharacterCreator.MyCharacters = Aeris.CharacterCreator.MyCharacters or {}

net.Receive("Aeris:CharacterCreator:RenameTrainer", function()
    local tChar = Aeris.CharacterCreator.MyCharacters[net.ReadUInt(3)]
    if not tChar or not tChar.trainer then return end

    tChar.trainer.firstName = net.ReadString()
    tChar.trainer.lastName = net.ReadString()
end)

net.Receive("Aeris:CharacterCreator:OpenSelector", function()
    local iUnlockedSlots = net.ReadUInt(3)
    local iSlotCount = net.ReadUInt(3)
    local tSlots = {}

    for iSlot = 1, iSlotCount do
        if net.ReadBool() then
            tSlots[iSlot] = {
                type = net.ReadString(),
                character_id = net.ReadString(),
                level = net.ReadUInt(10),
            }

            if tSlots[iSlot].type == "trainer" then
                tSlots[iSlot].trainer = Aeris.CharacterCreator:ReadTrainerDraft()
                tSlots[iSlot].isLookPending = net.ReadBool()
            else
                tSlots[iSlot].surnom = net.ReadString()
            end
        end
    end

    local bClosable = net.ReadBool()

    Aeris.CharacterCreator.MyCharacters = tSlots
    Aeris.CharacterCreator.UnlockedSlots = iUnlockedSlots
    Aeris.CharacterCreator.SlotCount = iSlotCount

    if IsValid(Aeris.CharacterCreator.vMainFrame) then
        Aeris.CharacterCreator.vMainFrame:Remove()
    end

    Aeris.ZA.Creator.Remove()

    local function fOpen()
        Aeris.CharacterCreator:OpenCharacterSelector(tSlots, iUnlockedSlots, bClosable)
    end

    if Aeris.TitleScreen and Aeris.TitleScreen:DeferAction(fOpen) then return end
    fOpen()
end)

