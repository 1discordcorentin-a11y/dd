-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/shared/functions.lua
local NW_KEY = "AerisDiamonds"

Aeris.Shop.Config.AllowedAmounts = Aeris.Shop.Config.AllowedAmounts or { 1, 3, 5 }

function Aeris.Shop:GetDiamonds(ply)
    ply = ply or (CLIENT and LocalPlayer() or nil)
    if not IsValid(ply) then return 0 end

    if SERVER and ply.AerisDiamondsLoaded then
        return ply.AerisDiamonds or 0
    end

    return ply:GetNWInt(NW_KEY, 0)
end

function Aeris.Shop:AreSaddlesAvailable()
    return os.time() >= self.Config.SaddlesAvailableAt
end

function Aeris.Shop:IsAllowedAmount(iAmount)
    iAmount = tonumber(iAmount)
    if not iAmount or iAmount ~= math.floor(iAmount) then return false end

    for _, iAllowed in ipairs(self.Config.AllowedAmounts or {}) do
        if iAllowed == iAmount then return true end
    end

    return false
end

function Aeris.Shop:GetRarityByChance(iChance)
    iChance = tonumber(iChance) or 0

    local tBest
    for _, tRarity in ipairs(self.Config.Rarities or {}) do
        local iRarityChance = tonumber(tRarity.chance) or 0
        if iChance <= iRarityChance then
            if not tBest or iRarityChance < (tonumber(tBest.chance) or math.huge) then
                tBest = tRarity
            end
        end
    end

    return tBest
end

function Aeris.Shop:GetPackTotalWeight(tPack)
    if not tPack or not tPack.loot_table then return 0 end

    local iTotal = 0
    for _, tLoot in ipairs(tPack.loot_table) do
        iTotal = iTotal + math.max(0, tonumber(tLoot.chance) or 0)
    end

    return iTotal
end

function Aeris.Shop:RollPackLoot(tPack)
    if not tPack or not istable(tPack.loot_table) then return end

    local iTotal = self:GetPackTotalWeight(tPack)
    if iTotal <= 0 then return end

    local iRoll = math.random(1, iTotal)
    local iAcc = 0

    for _, tLoot in ipairs(tPack.loot_table) do
        local iChance = math.max(0, tonumber(tLoot.chance) or 0)
        if iChance <= 0 then continue end

        iAcc = iAcc + iChance
        if iRoll <= iAcc then
            return tLoot.item, iChance, tLoot.rarity
        end
    end
end

function Aeris.Shop:CanUsePack(ply, tPack)
    if not tPack then return false, "invalid_pack" end
    if not isfunction(tPack.canUse) then return true end

    local bOk = tPack.canUse(ply)
    if bOk then return true end

    return false, "cannot_use"
end

if CLIENT then
    Aeris.Shop.OwnedPacks = Aeris.Shop.OwnedPacks or {}

    function Aeris.Shop:GetOwnedPackAmount(iPack)
        local tOwned = self.OwnedPacks or {}
        local iAmount = tOwned[iPack] or tOwned[tonumber(iPack)] or tOwned[tostring(iPack)]
        return tonumber(iAmount) or 0
    end

    function Aeris.Shop:GetOwnedPacksTotal()
        local iTotal = 0
        for _, iAmount in pairs(self.OwnedPacks or {}) do
            iTotal = iTotal + (tonumber(iAmount) or 0)
        end
        return iTotal
    end

    function Aeris.Shop:RequestSyncPacks()
        net.Start("Aeris.Shop:RequestSyncPacks")
        net.SendToServer()
    end

    function Aeris.Shop:SendGift(sSteamID, tPacks, sMessage)
        if not isstring(sSteamID) or sSteamID == "" then return end
        if not istable(tPacks) then return end

        local tEntries = {}
        for _, tPack in ipairs(tPacks) do
            local iQty = math.floor(tonumber(tPack.quantity) or 0)
            local iId = tonumber(tPack.id)
            if iId and iQty > 0 then
                tEntries[#tEntries + 1] = { id = iId, qty = iQty }
            end
        end

        if #tEntries == 0 then return end

        net.Start("Aeris.Shop:SendGift")
        net.WriteString(sSteamID)
        net.WriteUInt(#tEntries, 8)
        for _, tEntry in ipairs(tEntries) do
            net.WriteUInt(tEntry.id, 8)
            net.WriteUInt(math.min(tEntry.qty, 65535), 16)
        end
        net.WriteString(string.sub(sMessage or "", 1, 256))
        net.SendToServer()
    end

    function Aeris.Shop:OpenOwnedPack(iPack, iAmount)
        iPack = tonumber(iPack)
        iAmount = tonumber(iAmount) or 1
        if not iPack or not self:IsAllowedAmount(iAmount) then return end
        if not self.Config.Packs[iPack] then return end
        if self:GetOwnedPackAmount(iPack) < iAmount then return end

        self.UnlockedSnapshot = table.Copy(Aeris.PC.UnlockedPokemons or {})

        net.Start("Aeris.Shop:OpenOwnedPack")
        net.WriteUInt(iPack, 8)
        net.WriteUInt(iAmount, 8)
        net.SendToServer()
    end

end

function Aeris.Shop:GetChestLootChance(tLoot)
    return math.max(0, tonumber(tLoot and (tLoot.chance or tLoot.probability)) or 0)
end

local function ResolveLootGender(sGender)
    if sGender or SERVER or not Aeris.Wardrobe then return sGender end

    local tDraft = Aeris.Wardrobe:GetLocalDraft()

    return tDraft and Aeris.Wardrobe:NormalizeGender(tDraft.gender)
end

function Aeris.Shop:GetChestLootClass(tLoot, sGender)
    if not tLoot then return end
    if not tLoot.wear then return tLoot.classname or tLoot.item end

    sGender = ResolveLootGender(sGender)
    local sKey = sGender and Aeris.Wardrobe and tLoot.wear[sGender]

    return sKey and Aeris.Wardrobe.Config.LootClass .. ":" .. sKey or nil
end

function Aeris.Shop:GetChestLootWeight(tLoot, tExcluded, sGender)
    local sClass = self:GetChestLootClass(tLoot, sGender)
    if not sClass or tExcluded and tExcluded[sClass] then return 0 end

    return self:GetChestLootChance(tLoot)
end

function Aeris.Shop:GetChestTotalWeight(tChest, tExcluded, sGender)
    if not tChest or not tChest.items then return 0 end

    local flTotal = 0
    for _, tLoot in ipairs(tChest.items) do
        flTotal = flTotal + self:GetChestLootWeight(tLoot, tExcluded, sGender)
    end

    return flTotal
end

function Aeris.Shop:RollChestLoot(tChest, tExcluded, sGender)
    if not tChest or not istable(tChest.items) then return end

    local flTotal = self:GetChestTotalWeight(tChest, tExcluded, sGender)
    if flTotal <= 0 then return end

    local flRoll = math.Rand(0, flTotal)
    local flAcc = 0

    for _, tLoot in ipairs(tChest.items) do
        local flChance = self:GetChestLootWeight(tLoot, tExcluded, sGender)
        if flChance <= 0 then continue end

        flAcc = flAcc + flChance
        if flRoll <= flAcc then
            return self:GetChestLootClass(tLoot, sGender), flChance
        end
    end
end


function Aeris.Shop:GetPackPokemons(tPack)
	local iTotal = self:GetPackTotalWeight(tPack)
	if iTotal <= 0 then return {} end

	local tById, tList = {}, {}
	for _, tLoot in ipairs(tPack.loot_table) do
		local iChance = math.max(0, tonumber(tLoot.chance) or 0)
		if iChance <= 0 then continue end

		local tEntry = tById[tLoot.item]
		if not tEntry then
			tEntry = {id = tLoot.item, weight = 0, rarity = tLoot.rarity}
			tById[tLoot.item] = tEntry
			tList[#tList + 1] = tEntry
		end
		tEntry.weight = tEntry.weight + iChance
	end

	for _, tEntry in ipairs(tList) do
		tEntry.percent = tEntry.weight / iTotal * 100
	end
	table.sort(tList, function(a, b) return a.percent > b.percent end)

	return tList
end

function Aeris.Shop:GetChestLootPercent(tChest, tLoot, sGender)
	local flTotal = self:GetChestTotalWeight(tChest, nil, sGender)
	if flTotal <= 0 then return 0 end

	return self:GetChestLootWeight(tLoot, nil, sGender) / flTotal * 100
end

