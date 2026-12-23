-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/sh_ld_handcuffs_breakfree.lua
if SERVER then AddCSLuaFile() end

local buttonHook = "GlorifiedHandcuffs.BreakFree.PlayerButtonDown"
local attempts = setmetatable({}, { __mode = "k" })
local handcuffs

-- Réinitialise la tentative et la progression locale (Player).
local function resetAttempt(ply)
    attempts[ply] = nil
    if CLIENT then handcuffs.BreakFreeTotal = 0 end
end

-- Vérifie que le joueur peut encore tenter de se libérer (Player -> boolean).
local function canBreakFree(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:Alive()
        and handcuffs.Config.BREAK_FREE_ENABLED
        and handcuffs.IsPlayerHandcuffed(ply)
end

-- Termine une tentative expirée et conserve le son d'échec limité à 5 s (Player).
local function failAttempt(ply)
    resetAttempt(ply)
    if CLIENT then return end

    local config = handcuffs.Config
    if not config.BREAK_FREE_SOUND_ON_FAILURE then return end
    local now = CurTime()
    if (ply._ldBreakFreeNextSound or 0) > now then return end
    ply._ldBreakFreeNextSound = now + 5
    ply:EmitSound(config.BREAK_FREE_SOUND_ON_FAILURE_PATH)
end

-- Le serveur valide et applique la libération avec les règles de l'addon (Player).
local function completeAttempt(ply)
    if CLIENT then return end
    resetAttempt(ply)
    local officer = handcuffs.GetPlayerHandcuffer(ply)
    if handcuffs.Config.BREAK_FREE_WANTED and IsValid(officer) and handcuffs.IsPlayerPolice(officer) then
        ply:wanted(officer, handcuffs.i18n.GetPhrase("brokenFreeWanted"), 180)
    end
    handcuffs.SetPlayerHandcuffedStatus(ply, false)
    hook.Run("GlorifiedHandcuffs.PlayerBrokeFree", ply)
end

-- Compte les appuis reçus par le moteur, sans messages de début/échec client (Player, BUTTON_CODE).
local function onButtonDown(ply, key)
    if CLIENT and (ply ~= LocalPlayer() or not IsFirstTimePredicted()) then return end
    local config = handcuffs.Config
    if key ~= config.BREAK_FREE_KEY or not canBreakFree(ply) then return end

    local now = CurTime()
    local attempt = attempts[ply]
    if attempt and now - attempt.lastPress < config.BREAK_FREE_MIN_TIME then return end
    if attempt and now - attempt.lastPress > config.BREAK_FREE_EXPIRY_TIME then
        failAttempt(ply)
        attempt = nil
    end
    if not attempt then
        attempt = { count = 0, started = now }
        attempts[ply] = attempt
    end

    attempt.lastPress = now
    attempt.count = math.min(attempt.count + 1, config.BREAK_FREE_TOTAL)
    if CLIENT then
        handcuffs.BreakFreeTotal = attempt.count
    elseif attempt.count >= config.BREAK_FREE_TOTAL and now > attempt.started + config.BREAK_FREE_TOTAL / 20 then
        completeAttempt(ply)
    end
end

-- Expire uniquement les tentatives en cours et nettoie les changements d'état.
local function expireAttempts()
    local now = CurTime()
    local expiry = handcuffs.Config.BREAK_FREE_EXPIRY_TIME
    for ply, attempt in pairs(attempts) do
        if not canBreakFree(ply) then
            resetAttempt(ply)
        elseif now - attempt.lastPress > expiry then
            failAttempt(ply)
        end
    end
end

-- Installe le traitement LockDown après le chargement du module tiers.
local function installBreakFree()
    local addon = _G.GlorifiedHandcuffs
    if not addon or not addon.Config or not addon.IsPlayerHandcuffed then return end
    handcuffs = addon

    if CLIENT then
        timer.Remove("GlorifiedHandcuffs.BreakFreeTimer")
        if not next(attempts) then handcuffs.BreakFreeTotal = 0 end
    else
        if not handcuffs.SetPlayerHandcuffedStatus then return end
        -- Les anciens clients peuvent encore émettre ces messages. Le serveur compte ses propres appuis.
        local function ignoreLegacyAttempt() end
        net.Receive("GlorifiedHandcuffs.BreakFree.AttemptStarted", ignoreLegacyAttempt)
        net.Receive("GlorifiedHandcuffs.BreakFree.AttemptFailed", ignoreLegacyAttempt)
        net.Receive("GlorifiedHandcuffs.BreakFree.AttemptSuccess", ignoreLegacyAttempt)
        hook.Add("GlorifiedHandcuffs.PlayerHandcuffStatusUpdated", "LD.Handcuffs.BreakFreeReset", resetAttempt)
    end

    hook.Add("PlayerButtonDown", buttonHook, onButtonDown)
    hook.Add("Think", "LD.Handcuffs.BreakFreeExpiry", expireAttempts)
end

hook.Add("GlorifiedHandcuffs.FinishedLoading", "LD.Handcuffs.BreakFree", installBreakFree)
hook.Add("InitPostEntity", "LD.Handcuffs.BreakFree", installBreakFree)
hook.Add("OnReloaded", "LD.Handcuffs.BreakFree", installBreakFree)
installBreakFree()

