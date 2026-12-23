-- oink.industries
-- lua source: addons/ld_mapscript/lua/autorun/sh_area13_scp914_player_effects.lua
if SERVER then AddCSLuaFile() end

local speedFactors = { [1] = 0.70, [2] = 0.85, [4] = 1.20, [5] = 1.40 }
local jumpFactors = { [4] = 1.15, [5] = 1.30 }
local pendingJumps = {}
local STAGGER_DURATION = 90

-- Renvoie les secondes restantes (number) pour le joueur (Player), ou nil sans effet actif.
local function GetVeryFineTimeLeft(ply)
    local deathAt = ply:GetNW2Float("SCP914_VeryFineDeathAt", 0)
    if deathAt <= 0 or not ply:Alive() then return end
    return math.max(0, deathAt - CurTime())
end

-- Applique le facteur à la limite de déplacement du joueur pour cette commande prédite.
hook.Add("Move", "SCP914_PlayerSpeed", function(ply, move)
    local setting = ply:GetNW2Int("SCP914_PlayerSetting")
    local factor = speedFactors[setting]
    if not factor then return end

    if jumpFactors[setting] and ply:GetMoveType() == MOVETYPE_WALK
        and ply:IsOnGround() and ply:WaterLevel() < 2 and move:KeyPressed(IN_JUMP) then
        pendingJumps[ply] = jumpFactors[setting]
    end

    local limit = move:GetMaxSpeed()
    local clientLimit = move:GetMaxClientSpeed()
    if setting == 1 then
        move:SetButtons(bit.band(move:GetButtons(), bit.bnot(IN_SPEED)))
        limit = math.min(limit, ply:GetWalkSpeed())
        clientLimit = math.min(clientLimit, ply:GetWalkSpeed())
    end
    if ply:GetMoveType() == MOVETYPE_WALK and ply:IsOnGround() and ply:WaterLevel() < 2 then
        local timeLeft = GetVeryFineTimeLeft(ply)
        if timeLeft and timeLeft < STAGGER_DURATION then
            local forward, side = move:GetForwardSpeed(), move:GetSideSpeed()
            local severity = 1 - timeLeft / STAGGER_DURATION
            local elapsed = STAGGER_DURATION - timeLeft
            local sway = math.sin(elapsed * 2.5) * (0.65 + 0.35 * math.sin(elapsed * 0.8))
            local angle = math.rad(30 * severity * sway)
            local cos, sin = math.cos(angle), math.sin(angle)
            move:SetForwardSpeed(forward * cos - side * sin)
            move:SetSideSpeed(forward * sin + side * cos)
            factor = factor * (1 - 0.4 * severity)
        end
    end

    move:SetMaxSpeed(limit * factor)
    move:SetMaxClientSpeed(clientLimit * factor)
end)

-- Renforce l'impulsion verticale une seule fois après le départ du sol.
hook.Add("FinishMove", "SCP914_PlayerJump", function(ply, move)
    local factor = pendingJumps[ply]
    if not factor then return end
    pendingJumps[ply] = nil
    if ply:IsOnGround() then return end

    local velocity = move:GetVelocity()
    if velocity.z <= 0 then return end
    velocity.z = velocity.z * factor
    move:SetVelocity(velocity)
end)

if not CLIENT then return end

local BREATH_SOUND = "pz_breathe_loop1.wav"
local breath
local breathEnd = 0
local nextBreath = 0
local hintStage = 0

-- Joue des respirations locales de plus en plus rapprochées et signale le malaise.
hook.Add("Think", "SCP914_VeryFineSymptoms", function()
    local ply = LocalPlayer()
    local timeLeft = IsValid(ply) and GetVeryFineTimeLeft(ply)
    if not timeLeft then
        if breath then breath:Stop() end
        breath = nil
        breathEnd, nextBreath, hintStage = 0, 0, 0
        return
    end

    local now = CurTime()
    if breath and breathEnd > 0 and now >= breathEnd then
        breath:Stop()
        breathEnd = 0
    end

    if timeLeft <= 480 and now >= nextBreath then
        local severity = 1 - timeLeft / 480
        nextBreath = now + Lerp(severity, 55, 10) + math.Rand(0, 10)
        breath = breath or CreateSound(ply, BREATH_SOUND)
        if breath then
            breath:PlayEx(Lerp(severity, 0.25, 0.7), 100)
            breathEnd = now + 3.6
        end
    end

    if timeLeft <= 75 and hintStage < 2 then
        hintStage = 2
        chat.AddText("Tu as de plus en plus de mal à garder les yeux ouverts.")
    elseif timeLeft <= 450 and hintStage == 0 then
        hintStage = 1
        chat.AddText("Tu te sens encore en pleine forme, mais quelque chose cloche dans ta respiration.")
    end
end)

-- Dessine des fermetures de paupières plus longues et rapprochées à l'approche de la mort.
hook.Add("HUDPaint", "SCP914_VeryFineEyelids", function()
    local ply = LocalPlayer()
    local timeLeft = IsValid(ply) and GetVeryFineTimeLeft(ply)
    if not timeLeft or timeLeft >= 240 then return end

    local elapsed = 240 - timeLeft
    local severity = elapsed / 240
    local phase = (elapsed / 16 + elapsed * elapsed / 2500) % 1
    local blink = math.min(phase / Lerp(severity, 0.08, 0.55), 1)
    local closure = math.sin(blink * math.pi) ^ 2 * Lerp(severity, 0.15, 0.95)
    local finalClosure = math.Clamp(1 - timeLeft / 5, 0, 1)
    closure = Lerp(finalClosure, closure, 1)

    local width, height = ScrW(), ScrH()
    local lidHeight = math.Round(height * 0.5 * closure)
    if lidHeight == 0 then return end
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawRect(0, 0, width, lidHeight)
    surface.DrawRect(0, height - lidHeight, width, lidHeight)
end)

local color = {
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0,
}

-- Reprend le rendu des profils D, A et G de ld_amnesiques pour le joueur local.
hook.Add("RenderScreenspaceEffects", "SCP914_PlayerVision", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    local setting = ply:GetNW2Int("SCP914_PlayerSetting")
    local timeLeft = GetVeryFineTimeLeft(ply)
    if setting ~= 1 and setting ~= 2 and setting ~= 5 and not timeLeft then return end

    local drift, darkness, desaturation, blur, peripheral = 0, 0, 0, 0, 0
    if setting == 1 then
        local strength = math.Clamp(1 - ply:Health() / 200, 0.25, 1)
        darkness, desaturation, blur, peripheral = 0.13 * strength, 0.87 * strength, 0.83 * strength, 0.65 * strength
    elseif setting == 2 then
        darkness, desaturation, blur, peripheral = 0.02, 0.225, 0.29, 0.14
    elseif setting == 5 and ply:GetVelocity():Length2DSqr() > ply:GetWalkSpeed() ^ 2 then
        drift = 0.035
    end

    if timeLeft and timeLeft < 480 then
        local severity = 1 - timeLeft / 480
        drift = drift + 0.015 * severity
        darkness = math.max(darkness, 0.09 * severity)
        desaturation = math.max(desaturation, 0.45 * severity)
        blur = math.max(blur, 0.30 * severity ^ 2)
    elseif darkness == 0 and drift == 0 then
        return
    end

    local swing = math.sin(CurTime() * 1.4)
    color["$pp_colour_addr"] = -drift * swing
    color["$pp_colour_addg"] = drift * 0.45
    color["$pp_colour_addb"] = drift * swing
    color["$pp_colour_brightness"] = -darkness
    color["$pp_colour_contrast"] = 1 - darkness
    color["$pp_colour_colour"] = 1 - desaturation
    DrawColorModify(color)
    if blur > 0 then DrawMotionBlur(0.22, blur, 0.012) end
    if peripheral > 0 then DrawToyTown(2, ScrH() * peripheral) end
end)

