-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/sh_ld_awesome_hands.lua
if SERVER then AddCSLuaFile() end

local handsClass = "weapon_awesome_hands"

if SERVER then
    -- Interdit le dépôt DarkRP, y compris via les commandes de LockDown (Player, Weapon).
    hook.Add("canDropWeapon", "LD.AwesomeHands.NoDrop", function(_, weapon)
        if IsValid(weapon) and weapon:GetClass() == handsClass then return false end
    end)

    -- Empêche également le désarmement par les SCP (Player, Player, Weapon).
    hook.Add("LD.SCPCanDisarm", "LD.AwesomeHands.NoDrop", function(_, _, weapon)
        if IsValid(weapon) and weapon:GetClass() == handsClass then return false end
    end)
end

local nextConfiscation = setmetatable({}, { __mode = "k" })

-- Protège les mains dans le menu et lors des confiscations serveur de GlorifiedHandcuffs.
local function protectHandsConfiscation()
    local handcuffs = _G.GlorifiedHandcuffs
    local config = handcuffs and handcuffs.Config
    if not config or not config.WEAPON_BLACKLIST then return end

    config.WEAPON_BLACKLIST[handsClass] = not config.WEAPON_BLACKLIST_IS_WHITELIST or nil
    if CLIENT then return end

    -- Le message individuel tiers ne vérifie pas la liste noire utilisée par le menu.
    net.Receive("GlorifiedHandcuffs.InteractionMenu.StripWeapon", function(_, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        local now = CurTime()
        if (nextConfiscation[ply] or 0) > now then return end
        nextConfiscation[ply] = now + 0.1

        local target = net.ReadEntity()
        local class = net.ReadString()
        if not IsValid(target) or not target:IsPlayer() then return end
        local weapon = target:GetWeapon(class)
        if not IsValid(weapon) then return end
        class = weapon:GetClass()
        if class == handsClass then return end
        if not handcuffs.IsPlayerHandcuffed(target) or handcuffs.GetPlayerHandcuffer(target) ~= ply then return end
        if not config.WEAPON_BLACKLIST_IS_WHITELIST and config.WEAPON_BLACKLIST[class] then return end
        if config.WEAPON_BLACKLIST_IS_WHITELIST and not config.WEAPON_BLACKLIST[class] then return end
        if target.getJobTable and table.HasValue(target:getJobTable().weapons or {}, class) then return end

        target:StripWeapon(class)
        if not handcuffs.IsPlayerPolice(ply) then
            ply:Give(class)
        end
    end)
end

hook.Add("GlorifiedHandcuffs.FinishedLoading", "LD.AwesomeHands.NoConfiscation", protectHandsConfiscation)
hook.Add("InitPostEntity", "LD.AwesomeHands.NoConfiscation", protectHandsConfiscation)
hook.Add("OnReloaded", "LD.AwesomeHands.NoConfiscation", protectHandsConfiscation)
protectHandsConfiscation()

---@class LDAwesomeHandsWeapon : Weapon
---@field ModeData table
---@field ModeNames table
---@field GetCurrentMode fun(self: LDAwesomeHandsWeapon): number
---@field GetPrimaryContextText fun(self: LDAwesomeHandsWeapon): string
---@field SetPrimaryContext fun(self: LDAwesomeHandsWeapon, context: string)
---@field GetSecondaryContextText fun(self: LDAwesomeHandsWeapon): string
---@field SetSecondaryContext fun(self: LDAwesomeHandsWeapon, context: string)
---@field SetNextIdle fun(self: LDAwesomeHandsWeapon, time: number)
---@field PlayAnimation fun(self: LDAwesomeHandsWeapon, sequence: string, extraTime: number)
---@field SwitchHandModeSilent fun(self: LDAwesomeHandsWeapon, newMode: string, oldMode: string|nil)
---@field JankShove fun(self: LDAwesomeHandsWeapon, target: Entity|nil)

--- Applique la posture et les délais du mode mains à l'arme.
---@param weapon LDAwesomeHandsWeapon
---@param holdType string
local function resetHandsState(weapon, holdType)
    local nextFire = CurTime() + 0.2
    weapon:SetHoldType(holdType)
    weapon:SetNextPrimaryFire(nextFire)
    weapon:SetNextSecondaryFire(nextFire)
    weapon.FistsOut = false
end

--- Protège l'activation du mode mains quand le modèle de vue est indisponible.
---@param swep table
---@return boolean changed
local function protectHandsMode(swep)
    if not swep.SwitchHandMode or swep.SwitchHandMode == swep.LDProtectedSwitchHandMode then return false end

    local switchHandMode = swep.SwitchHandMode

    --- Vérifie le modèle de vue au moment de jouer les animations du mode mains.
    ---@param weapon LDAwesomeHandsWeapon
    ---@param newMode string
    ---@param oldMode string|nil
    local function switchWithViewModelCheck(weapon, newMode, oldMode)
        if newMode ~= "hands" then
            return switchHandMode(weapon, newMode, oldMode)
        end

        local handMode = weapon.ModeData.hands
        local owner = weapon:GetOwner()
        if IsValid(owner) and owner:IsPlayer() and IsValid(owner:GetViewModel()) and IsValid(owner:GetActiveWeapon()) then
            handMode.SwitchTo = function()
                resetHandsState(weapon, handMode.holdType)
                local currentOwner = weapon:GetOwner()
                local viewModel = IsValid(currentOwner) and currentOwner:IsPlayer() and currentOwner:GetViewModel()
                if not IsValid(viewModel) then
                    weapon:SetNextIdle(0)
                    return
                end

                viewModel:SendViewModelMatchingSequence(viewModel:LookupSequence("elevator_idle"))
                weapon:PlayAnimation("seq_admire", 0.2)
            end
            return switchHandMode(weapon, newMode, oldMode)
        end

        resetHandsState(weapon, handMode.holdType)
        weapon:SetNextIdle(0)
        weapon:SwitchHandModeSilent(newMode, oldMode)
        weapon.ViewModelFOV = handMode.fov or weapon.ViewModelFOV
    end

    swep.LDProtectedSwitchHandMode = switchWithViewModelCheck
    swep.SwitchHandMode = switchWithViewModelCheck
    return true
end

--- Empêche Awesome Hands de pousser le marchand minier.
---@param swep table
---@return boolean changed
local function protectMinerShove(swep)
    if not swep.JankShove or swep.JankShove == swep.LDProtectedJankShove then return false end

    local shove = swep.JankShove

    --- Vérifie la cible initiale et celle utilisée par la poussée elle-même.
    ---@param weapon LDAwesomeHandsWeapon
    ---@param target Entity|nil
    local function shoveWithMinerCheck(weapon, target)
        local owner = weapon:GetOwner()
        if not IsValid(owner) or not owner:IsPlayer() then return end

        if owner.LagCompensation then owner:LagCompensation(true) end
        local hit = owner:GetEyeTrace(MASK_SHOT).Entity
        if owner.LagCompensation then owner:LagCompensation(false) end

        if (IsValid(target) and target:GetClass() == "cms_miner_npc")
            or (IsValid(hit) and hit:GetClass() == "cms_miner_npc") then
            weapon:SetNextPrimaryFire(CurTime() + 1)
            return
        end
        return shove(weapon, target)
    end

    swep.LDProtectedJankShove = shoveWithMinerCheck
    swep.JankShove = shoveWithMinerCheck
    return true
end

-- Actualise les deux indications du HUD avec une seule trace et un seul propriétaire.
---@param weapon LDAwesomeHandsWeapon
---@param owner Player
---@param pocketEnabled boolean
local function updateHandsContexts(weapon, owner, pocketEnabled)
    local primary, secondary = "", ""
    local trace
    if DarkRP and not weapon.Drag then
        trace = owner:GetEyeTrace()
        local door = trace.Entity
        if IsValid(door) and door:isDoor() and owner:EyePos():DistToSqr(trace.HitPos) <= 200 * 200 then
            primary = "Frapper à la porte"
        end
    end

    if pocketEnabled then
        trace = trace or owner:GetEyeTrace()
        local canPickup, message = hook.Call("canPocket", GAMEMODE, owner, trace.Entity)
        if canPickup then
            secondary = "Pocket Item"
        elseif message then
            secondary = "Can't Pocket"
        end
    end

    if weapon:GetPrimaryContextText() ~= primary then weapon:SetPrimaryContext(primary) end
    if weapon:GetSecondaryContextText() ~= secondary then weapon:SetSecondaryContext(secondary) end
end

-- Les appels de contexte restent présents dans le Think tiers, mais le timer les actualise.
local function skipContextThink() end

-- Les contextes servent uniquement au HUD, les attaques conservent leurs contrôles d'origine (table -> booléen).
local function optimizeHandsContexts(swep)
    if not SERVER or not swep.ThinkHarderPrimary or not swep.ThinkHarderSecondary then return false end
    if swep.ThinkHarderPrimary == skipContextThink and swep.ThinkHarderSecondary == skipContextThink then return false end

    swep.ThinkHarderPrimary = skipContextThink
    swep.ThinkHarderSecondary = skipContextThink
    return true
end

if SERVER then
    timer.Create("LD.AwesomeHands.Contexts", 0.15, 0, function()
        local pocket = GetConVar("sv_ah_enable_feature_darkrp_pocket")
        local pocketEnabled = DarkRP and pocket and pocket:GetBool() or false
        for _, owner in ipairs(player.GetAll()) do
            local weapon = owner:GetActiveWeapon()
            if not IsValid(weapon) or weapon:GetClass() ~= handsClass or not weapon.ModeNames then continue end
            ---@cast weapon LDAwesomeHandsWeapon
            if weapon.ModeNames[weapon:GetCurrentMode()] ~= "hands" then continue end
            optimizeHandsContexts(weapon)
            updateHandsContexts(weapon, owner, pocketEnabled)
        end
    end)
end

hook.Add("PreRegisterSWEP", "LD.AwesomeHands.ViewModel", function(swep, class)
    if class == handsClass then
        protectHandsMode(swep)
        protectMinerShove(swep)
        optimizeHandsContexts(swep)
    end
end)

--- Applique aussi les correctifs si l'arme est déjà enregistrée.
local function refreshHandsMode()
    local swep = weapons.GetStored(handsClass)
    if not swep then return end
    local protected = protectHandsMode(swep)
    local shoveProtected = protectMinerShove(swep)
    if optimizeHandsContexts(swep) or protected or shoveProtected then
        weapons.Register(swep, handsClass)
    end

    for _, weapon in ipairs(ents.FindByClass(handsClass)) do
        if IsValid(weapon) then protectMinerShove(weapon) end
    end
end

hook.Add("InitPostEntity", "LD.AwesomeHands.RefreshViewModel", refreshHandsMode)
hook.Add("OnReloaded", "LD.AwesomeHands.RefreshViewModel", refreshHandsMode)
refreshHandsMode()

