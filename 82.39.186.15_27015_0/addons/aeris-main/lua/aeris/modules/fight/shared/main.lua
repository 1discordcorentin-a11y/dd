-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/main.lua
local tConfig = Aeris.Fight.Config

function Aeris.Fight:GetAttack(sAttackID)

    if not sAttackID or sAttackID == "" then return end
    if not Aeris.Fight.Attacks[sAttackID] then return end
    return Aeris.Fight.Attacks[sAttackID]

end

function Aeris.Fight:GetLoadoutForPlayer(pPlayer)
    if not IsValid(pPlayer) then return {"", "", "", ""} end

    if pPlayer.AerisSkilltreeLoadout then
        return pPlayer.AerisSkilltreeLoadout
    end

    if IsValid(pPlayer) and pPlayer.GetCharacterType and pPlayer:GetCharacterType() ~= "pokemon" then
        return {"", "", "", ""}
    end

    local tLoadouts = tConfig.Loadouts or {}
    local sKey = pPlayer:SteamID64() or "default"
    local tLoadout = tLoadouts[sKey] or tLoadouts["default"] or {}

    local tResult = {}
    for iSlot = 1, tConfig.MaxSlots do
        tResult[iSlot] = tLoadout[iSlot] or ""
    end

    return tResult
end

function Aeris.Fight:GetTypeHUDColors(sType)
    local tType = Aeris.Config.PokemonTypes[sType] or Aeris.Config.PokemonTypes["neutral"]

    return {
        background_color = ColorAlpha(tType.color2, 255 * 0.85),
        primary_color = tType.color1,
    }
end

function Aeris.Fight:GetAttackHUDData(sAttackID)
    local tAttack = self:GetAttack(sAttackID)
    if not tAttack then return end

    return {
        id = tAttack.ID,
        name = tAttack.Name,
        icon = tAttack.Icon or "aeris/attacks/feu_follet.png",
        type = tAttack.Type or "neutral",
        cooldown = tAttack.Cooldown or 0,
    }
end

function Aeris.Fight:GetAttackCooldownDuration(sAttackID)
    local tAttack = self:GetAttack(sAttackID)
    if not tAttack then return 0 end
    return tAttack.Cooldown or 0
end

function Aeris.Fight:GetAttackDuration(sAttackID)
    local tAttack = self:GetAttack(sAttackID)
    if not tAttack then return 1 end
    return tAttack.AttackDuration or 1
end

function Aeris.Fight:IsAttackOnCooldown(pPlayer, sAttackID)
    if not IsValid(pPlayer) or not sAttackID or sAttackID == "" then return false end

    if SERVER then
        if self.IsAttackLocked and self:IsAttackLocked(pPlayer, sAttackID) then
            return true
        end

        if not pPlayer.AerisFightCooldowns then return false end
        return CurTime() < (pPlayer.AerisFightCooldowns[sAttackID] or 0)
    end

    return self.GetAttackCooldown and self:GetAttackCooldown(sAttackID) ~= nil
end

function Aeris.Fight:HasBasicAttack(pPlayer)
    if not self.IsPokemonPlayer(pPlayer) then return false end

    local tBasic = tConfig.BasicAttack
    local tPokemon = pPlayer:GetCharacterPokemon()
    if not tPokemon or tBasic.NoAnimation[tPokemon.id] then return false end

    return pPlayer:LookupSequence(tBasic.Sequence) >= 0
end

function Aeris.Fight:GetHUDAttacks(pPlayer)
    if not IsValid(pPlayer) then return {} end

    local tHUD = {}

    if self:HasBasicAttack(pPlayer) then
        local tBasic = tConfig.BasicAttack
        tHUD[1] = {
            slot = tBasic.Slot,
            bind_id = tConfig.BindSlots[tBasic.Slot],
            id = tBasic.ID,
            name = tBasic.Name,
            icon = tBasic.Icon,
            type = "neutral",
        }
    end

    if self.IsPokemonPlayer(pPlayer) then
        local tDodge = tConfig.Dodge
        table.insert(tHUD, 1, {
            slot = tDodge.ID,
            bind_id = tDodge.BindID,
            id = tDodge.ID,
            name = tDodge.Name,
            icon = tDodge.Icon,
            type = "neutral",
        })
    end

    for iSlot = tConfig.MaxSlots, 1, -1 do
        local sAttackID = pPlayer:GetFightAttackSlot(iSlot)
        local tEntry = {
            slot = iSlot,
            bind_id = tConfig.BindSlots[iSlot],
            id = sAttackID,
            empty = sAttackID == "",
        }

        if sAttackID ~= "" then
            local tAttackData = self:GetAttackHUDData(sAttackID)
            if tAttackData then
                tEntry.name = tAttackData.name
                tEntry.icon = tAttackData.icon
                tEntry.type = tAttackData.type
            else
                tEntry.name = sAttackID
                tEntry.icon = "aeris/attacks/feu_follet.png"
                tEntry.type = "neutral"
            end
        else
            tEntry.name = "Vide"
            tEntry.icon = nil
            tEntry.type = "neutral"
        end

        tHUD[#tHUD + 1] = tEntry
    end

    return tHUD
end

function Aeris.Fight:GetAimPos(pPlayer, iRange)

    if not IsValid(pPlayer) then return end

    local vStart = pPlayer:GetShootPos()
    local vAim = pPlayer:GetAimVector()

    local tr = util.TraceLine({
        start = vStart,
        endpos = vStart + vAim * iRange,
        filter = pPlayer,
        mask = MASK_SHOT,
    })

    return tr.HitPos, (tr.HitPos - vStart):GetNormalized()

end

