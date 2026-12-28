-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/shared/trainer.lua
Aeris.CharacterCreator.TRAINER_CHARACTER_ID = "trainer"

function Aeris.CharacterCreator:GetTrainerNameLength(sName)
    if utf8 and utf8.len then
        return utf8.len(sName) or 0
    end

    return #(sName or "")
end

function Aeris.CharacterCreator:IsValidTrainerName(sName, tCfg)
    sName = string.Trim(sName or "")
    tCfg = tCfg or self.Config.Trainer or {}
    return self:GetTrainerNameLength(sName) >= (tCfg.MinNameLength or 2)
end

function Aeris.CharacterCreator:TrainerDraftFromRow(tRow)
    if not tRow then return end

    return {
        firstName = tRow.first_name or "",
        lastName = tRow.last_name or "",
        age = tonumber(tRow.age) or 18,
        height = tonumber(tRow.height) or 181,
        gender = tRow.gender or "male",
        hairColor = tonumber(tRow.hair_color) or 1,
        skin = tonumber(tRow.skin) or 1,
    }
end

function Aeris.CharacterCreator:ValidateTrainerNames(sFirstName, sLastName, tCfg)
    tCfg = tCfg or self.Config.Trainer or {}
    sFirstName = string.Trim(sFirstName or "")
    sLastName = string.Trim(sLastName or "")

    if not self:IsValidTrainerName(sFirstName, tCfg) then
        return false, "invalid_first_name"
    end

    if not self:IsValidTrainerName(sLastName, tCfg) then
        return false, "invalid_last_name"
    end

    local iMaxName = tCfg.MaxNameLength or 12
    if self:GetTrainerNameLength(sFirstName) > iMaxName then
        return false, "first_name_too_long"
    end

    if self:GetTrainerNameLength(sLastName) > iMaxName then
        return false, "last_name_too_long"
    end

    return true, sFirstName, sLastName
end

function Aeris.CharacterCreator:GetSheet(tDraft)
    if not tDraft.za then
        tDraft.za = Aeris.ZA.Sheet.FromLegacy(tDraft)
    end

    return tDraft.za
end

function Aeris.CharacterCreator:ValidateTrainerDraft(tDraft, tCfg)
    tCfg = tCfg or self.Config.Trainer or {}
    if not tDraft or not tDraft.za then return false, "invalid_look" end

    local bValid, xFirstName, sLastName = self:ValidateTrainerNames(tDraft.firstName, tDraft.lastName, tCfg)
    if not bValid then return false, xFirstName end

    local tSheet = Aeris.ZA.Sheet.StripReserved(tDraft.za, { objets = {} })
    tSheet.tatouages = {}

    return true, {
        firstName = xFirstName,
        lastName = sLastName,
        age = math.Clamp(tonumber(tDraft.age) or tCfg.DefaultAge or 18, tCfg.MinAge or 10, tCfg.MaxAge or 99),
        height = Aeris.ZA.Sheet.GetHeight(tSheet),
        gender = tSheet.sexe == "f" and "female" or "male",
        za = tSheet,
        zaDone = true,
    }
end

function Aeris.CharacterCreator:WriteTrainerDraft(tDraft)
    net.WriteString(tDraft.firstName or "")
    net.WriteString(tDraft.lastName or "")
    net.WriteUInt(tDraft.age or 18, 7)
    net.WriteUInt(tDraft.height or 181, 8)
    net.WriteString(tDraft.gender or "male")
    Aeris.ZA.Sheet.Write(self:GetSheet(tDraft))
end

function Aeris.CharacterCreator:ReadTrainerDraft()
    return {
        firstName = net.ReadString(),
        lastName = net.ReadString(),
        age = net.ReadUInt(7),
        height = net.ReadUInt(8),
        gender = net.ReadString(),
        za = Aeris.ZA.Sheet.Read(),
    }
end

function Aeris.CharacterCreator:GetTrainerHeadModel(tDraft)
    return Aeris.ZA.Sheet.GetHeadModel(self:GetSheet(tDraft or self:GetDefaultTrainerDraft()))
end

