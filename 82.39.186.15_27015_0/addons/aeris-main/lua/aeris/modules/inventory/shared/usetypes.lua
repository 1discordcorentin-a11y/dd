-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/inventory/shared/usetypes.lua
Aeris.Inventory.Config = Aeris.Inventory.Config or {}

Aeris.Inventory.Config.UseTypes = Aeris.Inventory.Config.UseTypes or {}

Aeris.Inventory.Config.UseTypeAllowedCharacter = {
    fishingrod = "trainer",
    pickaxe = "trainer",
    handcuffs = "trainer",
    bag = "trainer",
    drink = "trainer",
    pokeball = "trainer",
    ["pokemon-inventory-equipable-by-trainer"] = "trainer",
    ["pokemon-candy"] = "pokemon",
}

Aeris.Inventory.Config.BatchUses = {
    food = {
        getValue = function(pPlayer) return Aeris.Hunger:Get(pPlayer) end,
        getMax = function() return Aeris.Hunger.Config.Max end,
        recap = function(iOld, iNew)
            return string.format("+%d points de faim (%d/%d)", iNew - iOld, iNew, Aeris.Hunger.Config.Max)
        end,
    },
    ["pokemon-candy"] = {
        getValue = function(pPlayer) return Aeris.Leveling:GetPokemonLevel(pPlayer) end,
        getMax = function() return Aeris.Leveling.Config.MaxLevel end,
        recap = function(iOld, iNew, iXP)
            local tParts = {}
            if iXP > 0 then tParts[#tParts + 1] = "+" .. string.Comma(iXP, " ") .. " XP" end
            if iNew > iOld then tParts[#tParts + 1] = "niveau " .. iNew .. " atteint" end

            return table.concat(tParts, ", ")
        end,
    },
}

local function isTrainer(pPlayer)
    return IsValid(pPlayer) and pPlayer:GetCharacterType() == "trainer"
end

Aeris.Inventory.Config.UseTypes["food"] = function(pPlayer, tItem)
    if Aeris.Hunger:Get(pPlayer) >= Aeris.Hunger.Config.Max then
        DarkRP.notify(pPlayer, 1, 5, "Vous n'avez pas faim.")
        return false
    end

    Aeris.Hunger:Add(pPlayer, tItem.hunger or 0)

    return true
end

Aeris.Inventory.Config.UseTypes["drink"] = function(pPlayer, tItem)
    Aeris.Cafe:Toggle(pPlayer, tItem.classname)

    return false
end

Aeris.Inventory.Config.UseTypes["fishingrod"] = function(pPlayer, tItem)
    if not isTrainer(pPlayer) then return false end

    local eRod = pPlayer:GetWeapon("aeris_fishingrod")

    local sClassname = tItem.classname
    
    if IsValid(eRod) then
        eRod.classname = nil
        pPlayer:StripWeapon("aeris_fishingrod")
    else
        eRod = pPlayer:Give("aeris_fishingrod")
        eRod.classname = sClassname
    end

    return false
end

Aeris.Inventory.Config.UseTypes["pickaxe"] = function(pPlayer, tItem)
    if not isTrainer(pPlayer) then return false end

    local ePickaxe = pPlayer:GetWeapon("aeris_pickaxe")

    local sClassname = tItem.classname

    if IsValid(ePickaxe) then
        ePickaxe.classname = nil
        pPlayer:StripWeapon("aeris_pickaxe")
    else
        ePickaxe = pPlayer:Give("aeris_pickaxe")
        ePickaxe.classname = sClassname
    end

    return false
end

Aeris.Inventory.Config.UseTypes["handcuffs"] = function(pPlayer)
    local sWeapon = Aeris.Interaction.Config.Cuffs.Weapon

    if pPlayer:HasWeapon(sWeapon) then
        pPlayer:StripWeapon(sWeapon)
        pPlayer:SelectWeapon("keys")
        return false
    end

    pPlayer:Give(sWeapon)
    pPlayer:SelectWeapon(sWeapon)
    DarkRP.notify(pPlayer, 0, 5, "Menottes en main : clic gauche pour menotter, clic droit pour libérer.")

    return false
end

Aeris.Inventory.Config.UseTypes["pokeball"] = function(pPlayer, tItem)
    if not isTrainer(pPlayer) then return false end

    local eBall = pPlayer:GetWeapon("aeris_pokeball")

    local sClassname = tItem.classname

    if IsValid(eBall) then
        if eBall:GetChargingThrow() or IsValid(eBall:GetThrownBall()) then return false end

        local bSameBall = eBall:GetBallClassname() == sClassname
        pPlayer:StripWeapon("aeris_pokeball")

        if bSameBall then
            pPlayer:SelectWeapon("keys")
            DarkRP.notify(pPlayer, 0, 5, tItem.name .. " rangée.")
            return false
        end
    end

    eBall = pPlayer:Give("aeris_pokeball")
    if not IsValid(eBall) then return false end

    eBall:ApplyBallData({
        rate = tItem.rate,
        model = tItem.model,
        classname = sClassname,
    })
    pPlayer:SelectWeapon("aeris_pokeball")
    DarkRP.notify(pPlayer, 0, 5, tItem.name .. " en main. Réutilisez-la pour la ranger.")

    return false
end

local HEAL_COOLDOWN = 20

local CURES = {
    burn = {state = "AerisBurn", clear = "ClearBurn"},
    freeze = {state = "AerisFrozen", clear = "ClearFreeze"},
    sleep = {state = "AerisSleep", clear = "ClearSleep"},
    poison = {state = "AerisResidueTimers", clear = "ClearPoison"},
    paralysis = {state = "AerisParalysis", clear = "ClearParalysis"},
}

local function cureStatuses(pTarget, tStatuses)
    local bCured = false

    for _, sStatus in ipairs(tStatuses or {}) do
        local tCure = CURES[sStatus]
        if pTarget[tCure.state] then
            Aeris.Fight.Status[tCure.clear](pTarget)
            bCured = true
        end
    end

    return bCured
end

local function getHealWait(pTarget)
    return math.ceil((pTarget.fAerisNextHeal or 0) - CurTime())
end

local function refuseSelfHeal(pPlayer, sMessage)
    DarkRP.notify(pPlayer, 1, 5, sMessage)
    return false
end

local function healSelf(pPlayer, tItem)
    local iPercent = tItem.useData and tItem.useData.giveHealth
    if not iPercent then return refuseSelfHeal(pPlayer, "Seul un dresseur peut utiliser cet objet.") end

    local tCatch = Aeris.PokemonCatch
    if tCatch:GetPokemonOwnerTrainer(pPlayer) then
        return refuseSelfHeal(pPlayer, "Votre dresseur est connecté : lui seul peut vous soigner.")
    end

    if not pPlayer:Alive() or tCatch:IsPokemonFainting(pPlayer) or tCatch:IsPokemonFainted(pPlayer) then
        return refuseSelfHeal(pPlayer, "Vous ne pouvez pas vous soigner dans cet état.")
    end

    if pPlayer:InPVP() then
        return refuseSelfHeal(pPlayer, "Vous ne pouvez pas vous soigner en combat.")
    end

    local iWait = getHealWait(pPlayer)
    if iWait > 0 then return refuseSelfHeal(pPlayer, "Attendez " .. iWait .. " s avant de vous soigner à nouveau.") end

    Aeris.Fight:ApplyDerivedStats(pPlayer)

    local iHealth, iMaxHealth = pPlayer:Health(), pPlayer:GetMaxHealth()
    if iHealth >= iMaxHealth then return refuseSelfHeal(pPlayer, "Vous êtes déjà en pleine santé.") end

    pPlayer.fAerisNextHeal = CurTime() + HEAL_COOLDOWN
    pPlayer:SetHealth(math.min(iHealth + iMaxHealth * iPercent / 100, iMaxHealth))
    cureStatuses(pPlayer, tItem.useData.cures)
    DarkRP.notify(pPlayer, 0, 5, "Vous vous êtes soigné avec " .. tItem.name .. " !")
    return true
end

Aeris.Inventory.Config.UseTypes["pokemon-equipable-by-trainer"] = function(pPlayer, tItem, pPokemon)
    if not IsValid(pPlayer) then return false end
    if pPlayer:GetCharacterType() == "pokemon" then return healSelf(pPlayer, tItem) end
    if pPlayer:GetCharacterType() != "trainer" then return false end

    if not IsValid(pPokemon) then return false end
    if pPokemon:GetCharacterType() != "pokemon" then return false end

    local tCatch = Aeris.PokemonCatch
    if tCatch:IsPokemonFainting(pPokemon) or tCatch:IsPokemonFainted(pPokemon) then
        DarkRP.notify(pPlayer, 1, 5, "Ce Pokémon est K.O. : seul le Centre Pokémon peut le soigner.")
        return false
    end

    local tUseData = tItem.useData or {}

    local bSuccess = false

    if tUseData.giveHealth then
        local iWait = getHealWait(pPokemon)
        if iWait > 0 then
            DarkRP.notify(pPlayer, 1, 5, "Attendez " .. iWait .. " s avant de soigner à nouveau ce pokemon.")
            return false
        end

        if Aeris.Fight and Aeris.Fight.ApplyDerivedStats then
            Aeris.Fight:ApplyDerivedStats(pPokemon)
        end

        local iPourcentage = tUseData.giveHealth
        local iHealth = pPokemon:Health()
        local iMaxHealth = pPokemon:GetMaxHealth()
        local iNewHealth = iHealth + (iMaxHealth * (iPourcentage / 100))

        if iHealth < iMaxHealth then
            bSuccess = true
            pPokemon.fAerisNextHeal = CurTime() + HEAL_COOLDOWN
            pPokemon:SetHealth(math.min(iNewHealth, iMaxHealth))
            DarkRP.notify(pPokemon, 1, 5, "Vous avez été soigné par " .. tItem.name .. " !")
            DarkRP.notify(pPlayer, 1, 5, "Vous avez soigné " .. pPokemon:Nick() .. " par " .. tItem.name .. " !")
        end
    end

    if cureStatuses(pPokemon, tUseData.cures) then
        bSuccess = true
        DarkRP.notify(pPlayer, 0, 5, tItem.name .. " a soigné le statut de " .. pPokemon:Nick() .. ".")
    end

    if not bSuccess then
        DarkRP.notify(pPlayer, 1, 5, "Ce Pokémon n'a rien à soigner avec cet objet.")
    end

    return bSuccess
end

Aeris.Inventory.Config.UseTypes["accessory"] = function(pPlayer, tItem)
    if not Aeris.ACC or not Aeris.ACC.CanUseAccessories then return false end
    if not Aeris.ACC:CanUseAccessories(pPlayer) then return false end
    if not Aeris.ACC.EquipAccessory then return false end

    local sClassname = tItem.classname
    if not sClassname then return false end

    for _, tAcc in ipairs(pPlayer.Accessories or {}) do
        if tAcc.accessoryid == sClassname then
            Aeris.ACC:UnequipAccessory(pPlayer, sClassname)

            return false
        end
    end

    Aeris.ACC:EquipAccessory(pPlayer, sClassname, true)

    return false
end

Aeris.Inventory.Config.UseTypes["bag"] = function(pPlayer)
    Aeris.ACC:ToggleInventoryBag(pPlayer)

    return false
end

Aeris.Inventory.Config.UseTypes["pokemon-inventory-equipable-by-trainer"] = function()
    return false
end

Aeris.Inventory.Config.UseTypes["pokemon-candy"] = function(pPlayer, tItem)
    if pPlayer:GetCharacterType() ~= "pokemon" then return false end

    if Aeris.Leveling:GetPokemonLevel(pPlayer) >= Aeris.Leveling.Config.MaxLevel then
        DarkRP.notify(pPlayer, 1, 5, "Vous êtes déjà au niveau maximum.")
        return false
    end

    if not tItem.xp and not pPlayer:IsXPRegulated() then
        return Aeris.Leveling:AddPokemonLevel(pPlayer, tItem.levels or 1, "item") == true
    end

    local iXP = tItem.xp or Aeris.Leveling:GetXPRequired(Aeris.Leveling:GetPokemonLevel(pPlayer), "pokemon")
    local xGiven = Aeris.Leveling:AddPokemonXP(pPlayer, iXP, "item")
    if not xGiven then return false end

    if not pPlayer.AerisBatchUse then pPlayer:Notification("+" .. xGiven .. " XP", NOTIFY_HINT, 3) end
    return true, xGiven
end

