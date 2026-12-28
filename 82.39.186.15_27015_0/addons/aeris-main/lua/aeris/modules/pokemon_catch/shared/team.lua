-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pokemon_catch/shared/team.lua
Aeris.PokemonCatch = Aeris.PokemonCatch or {}

function Aeris.PokemonCatch:GetTeamMaxSlots()
    return (self.Config and self.Config.TeamMaxSlots) or 5
end

function Aeris.PokemonCatch:GetVipTeamSlot()
    return (self.Config and self.Config.VipTeamSlot) or self:GetTeamMaxSlots()
end

function Aeris.PokemonCatch:GetTrainerRanks()
    return (self.Config and self.Config.TrainerRanks) or {}
end

function Aeris.PokemonCatch:GetTrainerLevel(pPlayer)
    if not IsValid(pPlayer) or not pPlayer.GetAerisLevel then return 1 end

    return math.max(1, math.floor(tonumber(pPlayer:GetAerisLevel()) or 1))
end

function Aeris.PokemonCatch:GetTrainerRank(pPlayer)
    local tRanks = self:GetTrainerRanks()
    local tCurrent = tRanks[1]
    local iLevel = self:GetTrainerLevel(pPlayer)
    local iBestLevel = -1

    for _, tRank in ipairs(tRanks) do
        local iMinLevel = tonumber(tRank.minLevel) or 1
        if iLevel >= iMinLevel and iMinLevel >= iBestLevel then
            tCurrent = tRank
            iBestLevel = iMinLevel
        end
    end

    return tCurrent
end

function Aeris.PokemonCatch:GetRankUnlockedSlots(pPlayer)
    local tRank = self:GetTrainerRank(pPlayer)
    local iVipSlot = self:GetVipTeamSlot()
    local iSlots = tRank and tonumber(tRank.slots) or 1

    return math.Clamp(math.floor(iSlots), 1, iVipSlot - 1)
end

function Aeris.PokemonCatch:GetRankForTeamSlot(iTeamSlot)
    iTeamSlot = math.floor(tonumber(iTeamSlot) or 0)
    if iTeamSlot < 1 or iTeamSlot >= self:GetVipTeamSlot() then return end

    local tBest
    local iBestSlots = math.huge

    for _, tRank in ipairs(self:GetTrainerRanks()) do
        local iSlots = tonumber(tRank.slots) or 0
        if iSlots >= iTeamSlot and iSlots < iBestSlots then
            tBest = tRank
            iBestSlots = iSlots
        end
    end

    return tBest
end

function Aeris.PokemonCatch:IsDiplomaTeamSlot(iTeamSlot)
    return self.Config.DiplomaTeamSlots[iTeamSlot] == true
end

function Aeris.PokemonCatch:GetTeamSlotLockKind(pPlayer, iTeamSlot)
    if not IsValid(pPlayer) then return end
    if self:IsTeamSlotUnlocked(pPlayer, iTeamSlot) then return end

    iTeamSlot = math.floor(tonumber(iTeamSlot) or 0)
    if iTeamSlot == self:GetVipTeamSlot() then return "vip" end
    if self:GetRankForTeamSlot(iTeamSlot) then return "rank" end
    if self:IsDiplomaTeamSlot(iTeamSlot) then return "diploma" end
end

function Aeris.PokemonCatch:IsTeamSlotUnlocked(pPlayer, iTeamSlot, iCharacterSlot)
    if not IsValid(pPlayer) then return false end

    iTeamSlot = math.floor(tonumber(iTeamSlot) or 0)
    if iTeamSlot < 1 or iTeamSlot > self:GetTeamMaxSlots() then return false end

    if iTeamSlot == self:GetVipTeamSlot() then
        return Aeris:IsVIP(pPlayer) or Aeris:IsVIPPlus(pPlayer)
    end

    if iTeamSlot <= self:GetRankUnlockedSlots(pPlayer) then return true end

    return self:IsDiplomaTeamSlot(iTeamSlot) and Aeris.Academy:HasDiploma(pPlayer, iCharacterSlot)
end

function Aeris.PokemonCatch:IsTeamSlotUsable(pPlayer, iTeamSlot, tEntry)
    if self:IsTeamSlotUnlocked(pPlayer, iTeamSlot) then return true end

    return tEntry ~= nil and iTeamSlot ~= self:GetVipTeamSlot()
end

function Aeris.PokemonCatch:GetUnlockedTeamSlotCount(pPlayer)
    local iCount = 0

    for iSlot = 1, self:GetTeamMaxSlots() do
        if self:IsTeamSlotUnlocked(pPlayer, iSlot) then
            iCount = iCount + 1
        end
    end

    return iCount
end

function Aeris.PokemonCatch:GetTeamSlotRestriction(iTeamSlot)
    iTeamSlot = math.floor(tonumber(iTeamSlot) or 0)

    if iTeamSlot == self:GetVipTeamSlot() then
        return "VIP"
    end

    local tRank = self:GetRankForTeamSlot(iTeamSlot)
    if tRank then
        return "Niv. " .. (tRank.minLevel or 1)
    end

    if self:IsDiplomaTeamSlot(iTeamSlot) then return "Diplôme" end
end

function Aeris.PokemonCatch:GetTeamSlotLabel(pPlayer, iTeamSlot, tEntry)
    if not IsValid(pPlayer) then return "Slot vide" end

    if not self:IsTeamSlotUsable(pPlayer, iTeamSlot, tEntry) then
        return self:GetTeamSlotRestriction(iTeamSlot) or "Verrouillé"
    end

    local pPokemon = self:GetTeamPokemonPlayer(tEntry)
    if IsValid(pPokemon) then
        local sLiveId = pPokemon:GetCharacterID()
        if sLiveId and sLiveId ~= "" then
            return sLiveId
        end
    end

    if tEntry and tEntry.character_id and tEntry.character_id ~= "" then
        return tEntry.character_id
    end

    return "Slot vide"
end

function Aeris.PokemonCatch:GetTeamPokemonPlayer(tEntry)
    if not tEntry or not tEntry.pokemon_steamid then return end

    local iSlot = tonumber(tEntry.pokemon_slot)
    if not iSlot or iSlot < 1 then return end

    local pPlayer = player.GetBySteamID(tEntry.pokemon_steamid)
    if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end

    if pPlayer.GetCharacterSlot and pPlayer:GetCharacterSlot() ~= iSlot then return end
    if pPlayer:GetCharacterType() ~= "pokemon" then return end

    return pPlayer
end

function Aeris.PokemonCatch:GetTeamPokemonLiveStats(tEntry)
    local pPlayer = self:GetTeamPokemonPlayer(tEntry)
    if not IsValid(pPlayer) then return end

    local iLevel = pPlayer:GetAerisPokemonLevel()
    local _, iXP, iXPRequired = pPlayer:GetAerisPokemonXPProgress()

    return {
        player = pPlayer,
        health = pPlayer:Health(),
        maxHealth = pPlayer:GetMaxHealth(),
        level = iLevel,
        xp = iXP,
        xpRequired = iXPRequired,
    }
end

function Aeris.PokemonCatch:GetHeldItem(tEntry)
    if not tEntry then return end

    local sClassname = tEntry.held_item
    if not isstring(sClassname) or sClassname == "" then return end

    return sClassname
end

