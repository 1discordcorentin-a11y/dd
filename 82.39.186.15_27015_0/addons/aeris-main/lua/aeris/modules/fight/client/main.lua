-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/client/main.lua
function Aeris.Fight:SelectSlot(iSlot)
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or pLocal:GetFightAttackSlot(iSlot) == "" then return end

    net.Start("Aeris.Fight:SelectAttack")
        net.WriteUInt(iSlot, 3)
    net.SendToServer()
end

local function RegisterFightBinds()
    if not Aeris.Bind or not Aeris.Bind.RegisterAction then return end

    for iSlot, sActionID in ipairs(Aeris.Fight.Config.BindSlots) do
        Aeris.Bind:RegisterAction(sActionID, function()
            Aeris.Fight:SelectSlot(iSlot)
        end)
    end
end

RegisterFightBinds()
hook.Add("Aeris:Loaded", "Aeris.Fight:Binds", RegisterFightBinds)

Aeris.Fight.Cooldowns = Aeris.Fight.Cooldowns or {}
Aeris.Fight.AttackCharges = Aeris.Fight.AttackCharges or {}

function Aeris.Fight:GetAttackCooldown(sAttackID)
    if not sAttackID or sAttackID == "" then return end

    local tCooldown = self.Cooldowns[sAttackID]
    if not tCooldown then return end

    local fTimeLeft = tCooldown.start + tCooldown.duration - CurTime()
    if fTimeLeft <= 0 then
        self.Cooldowns[sAttackID] = nil
        return
    end

    return {
        start = tCooldown.start,
        duration = tCooldown.duration,
        time_left = fTimeLeft,
    }
end

function Aeris.Fight:GetAttackCharges(sAttackID)
    if not sAttackID or sAttackID == "" then return end

    local tAttack = self:GetAttack(sAttackID)
    if not tAttack or not tAttack.Charges then return end

    local nMax = tAttack.Charges
    local tState = self.AttackCharges[sAttackID]
    local nUsed = tState and tState.used or 0

    return {
        remaining = math.max(nMax - nUsed, 0),
        max = nMax,
        used = nUsed,
    }
end

net.Receive("Aeris.Fight:Cooldown", function()
    local sAttackID = net.ReadString()
    local fDuration = net.ReadFloat()

    if fDuration <= 0 then return end

    Aeris.Fight.Cooldowns[sAttackID] = {
        start = CurTime(),
        duration = fDuration,
    }
end)

net.Receive("Aeris.Fight:AttackCharges", function()
    local sAttackID = net.ReadString()
    local nUsed = net.ReadUInt(8)
    local nMax = net.ReadUInt(8)

    Aeris.Fight.AttackCharges[sAttackID] = {
        used = nUsed,
        max = nMax,
    }
end)

Aeris.Fight.Projectiles = Aeris.Fight.Projectiles or {}

local mGlow = Material("sprites/light_glow02_add")

local tProjectileColors = {
    fire = Color(255, 120, 40, 255),
}

net.Receive("Aeris.Fight:ProjectileSpawn", function()
    local iID = net.ReadUInt(16)
    local vStart = net.ReadVector()
    local vTarget = net.ReadVector()
    local iSpeed = net.ReadFloat()
    local sType = net.ReadString()

    Aeris.Fight.Projectiles[iID] = {
        Start = vStart,
        Target = vTarget,
        Speed = iSpeed,
        Type = sType,
        Pos = Vector(vStart),
        StartTime = CurTime(),
        MaxDist = vStart:Distance(vTarget),
    }
end)

net.Receive("Aeris.Fight:ProjectileRemove", function()
    local iID = net.ReadUInt(16)
    Aeris.Fight.Projectiles[iID] = nil
end)

hook.Add("Think", "Aeris.Fight:Projectiles", function()
    for iID, tProjectile in pairs(Aeris.Fight.Projectiles) do
        local fTraveled = (CurTime() - tProjectile.StartTime) * tProjectile.Speed

        if fTraveled >= tProjectile.MaxDist then
            Aeris.Fight.Projectiles[iID] = nil
            continue
        end

        tProjectile.Pos = tProjectile.Start + (tProjectile.Target - tProjectile.Start):GetNormalized() * fTraveled
    end
end)

hook.Add("PostDrawTranslucentRenderables", "Aeris.Fight:Projectiles", function()
    for iID, tProjectile in pairs(Aeris.Fight.Projectiles) do
        local cColor = tProjectileColors[tProjectile.Type] or tProjectileColors.fire

        render.SetMaterial(mGlow)
        render.DrawSprite(tProjectile.Pos, 24, 24, cColor)

        local dLight = DynamicLight(iID)
        if dLight then
            dLight.pos = tProjectile.Pos
            dLight.r = cColor.r
            dLight.g = cColor.g
            dLight.b = cColor.b
            dLight.brightness = 2
            dLight.decay = 1000
            dLight.size = 64
            dLight.dietime = CurTime() + 0.1
        end
    end
end)

