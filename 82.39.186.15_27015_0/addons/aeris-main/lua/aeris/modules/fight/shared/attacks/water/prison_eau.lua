-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/attacks/water/prison_eau.lua
local ATTACK = {}

ATTACK.ID = "prison_eau"
ATTACK.Name = "Prison d'eau"
ATTACK.Description = "Une prison d'eau qui soulève et immobilise l'ennemi ciblé"
ATTACK.Type = "water"
ATTACK.Icon = "aeris/attacks/water/water3.png"
ATTACK.Cooldown = 12
ATTACK.AttackDuration = 1

ATTACK.Range = 300
ATTACK.Duration = 3
ATTACK.HoverHeight = 40
ATTACK.LiftDuration = 0.45
ATTACK.ThinkInterval = 0.01
ATTACK.OverlayIntensity = 0.07
ATTACK.Particle = "prison_aqueuse_geams"

if SERVER then
    util.AddNetworkString("Aeris.Fight:PrisonEau")
end

local function SyncPrisonHUD(pAttacker, bActive, nDuration)
    if not SERVER or not IsValid(pAttacker) then return end

    net.Start("Aeris.Fight:PrisonEau")
        net.WriteBool(bActive)
        if bActive then
            net.WriteFloat(nDuration or ATTACK.Duration)
        end
    net.Send(pAttacker)
end

local function GetTimerName(pPlayer)
    return "Aeris.Fight:PrisonEau:" .. pPlayer:EntIndex()
end

local function GetAimedPlayer(pPlayer, nRange, pExpected)
    if not IsValid(pPlayer) then return end

    local eLocked = Aeris.Fight.GetLockedTarget(pPlayer)
    if eLocked and (not pExpected or eLocked == pExpected) then
        return Aeris.Fight.GetAimedPlayer(pPlayer, nRange)
    end

    local vStart = pPlayer:GetShootPos()
    local vEnd = vStart + pPlayer:GetAimVector() * nRange
    local tFilter = {pPlayer}

    local tTrace = util.TraceLine({
        start = vStart,
        endpos = vEnd,
        filter = tFilter,
        mask = MASK_SHOT,
    })

    local pHit = tTrace.Entity
    if IsValid(pHit) and Aeris.Fight.IsTarget(pHit) and pHit:Alive() and not Aeris.Fight.IsFriendly(pPlayer, pHit) then
        if not IsValid(pExpected) or pHit == pExpected then
            return pHit
        end
    end

    tTrace = util.TraceHull({
        start = vStart,
        endpos = vEnd,
        mins = Vector(-20, -20, -20),
        maxs = Vector(20, 20, 20),
        filter = tFilter,
        mask = MASK_SHOT,
    })

    pHit = tTrace.Entity
    if IsValid(pHit) and Aeris.Fight.IsTarget(pHit) and pHit:Alive() and not Aeris.Fight.IsFriendly(pPlayer, pHit) then
        if not IsValid(pExpected) or pHit == pExpected then
            return pHit
        end
    end
end

local function EaseLift(nT)
    nT = math.Clamp(nT, 0, 1)
    return nT * nT * (3 - 2 * nT)
end

local function GetHoverPos(pTarget, nHeight)
    local vPos = pTarget:GetPos()
    local tTrace = util.TraceHull({
        start = vPos,
        endpos = vPos + Vector(0, 0, nHeight),
        mins = pTarget:OBBMins(),
        maxs = pTarget:OBBMaxs(),
        filter = pTarget,
        mask = MASK_SOLID,
    })

    return tTrace.HitPos
end

local function GetLiftPos(vStart, vHover, nStartTime)
    local nF = EaseLift((CurTime() - nStartTime) / ATTACK.LiftDuration)
    return LerpVector(nF, vStart, vHover), nF
end

local function ApplyPrisonStun(pPlayer)
    if not IsValid(pPlayer) then return false end

    local nStun = pPlayer.stunned or 0
    pPlayer:Stun()
    return (pPlayer.stunned or 0) > nStun
end

local function ClearPrisonStun(pPlayer, sKey)
    if not IsValid(pPlayer) or not pPlayer[sKey] then return end

    pPlayer:RemoveStun()
    pPlayer[sKey] = nil
end

local function ReleaseTarget(pTarget, nMoveType)
    if not IsValid(pTarget) then return end

    if IsValid(pTarget.AerisWaterPrisonParticle) then
        pTarget.AerisWaterPrisonParticle:Remove()
        pTarget.AerisWaterPrisonParticle = nil
    end

    Aeris.Fight.PlaySound(pTarget, Aeris.Fight.Sounds.PrisonEnd, true, 0.9, math.random(95, 105))

    ClearPrisonStun(pTarget, "AerisWaterPrisonStunned")
    pTarget:RemoveWaterOverlay()

    if pTarget:Alive() then
        pTarget:SetMoveType(pTarget:IsPlayer() and MOVETYPE_WALK or nMoveType)
        pTarget:SetLocalVelocity(vector_origin)
    end

    pTarget.AerisWaterPrisonVictim = nil
end

local function StopPrison(pAttacker)
    local tState = IsValid(pAttacker) and pAttacker.AerisWaterPrison or nil
    local sTimer = tState and tState.timer or (IsValid(pAttacker) and GetTimerName(pAttacker))

    if sTimer then
        timer.Remove(sTimer)
    end

    if not tState then return end

    if IsValid(pAttacker) then
        pAttacker.AerisWaterPrison = nil
        ClearPrisonStun(pAttacker, "AerisWaterPrisonCasterStunned")
        SyncPrisonHUD(pAttacker, false)
        Aeris.Fight:StartCooldown(pAttacker, ATTACK.ID, ATTACK.Cooldown)
    end

    ReleaseTarget(tState.target, tState.moveType)
end

local function StartPrison(pAttacker, pTarget)
    StopPrison(pTarget)

    Aeris.Fight:PlayPokemonAnimation(pAttacker, "attack_ar1")
    Aeris.Fight.PlaySound(pAttacker, Aeris.Fight.Sounds.PrisonLaunch, true, 0.95, math.random(96, 104))
    Aeris.Fight.PlaySound(pTarget, Aeris.Fight.Sounds.PrisonReceive, true, 0.9, math.random(96, 104))

    local sTimer = GetTimerName(pAttacker)
    local nMoveType = pTarget:GetMoveType()
    local vStart = pTarget:GetPos()
    local vHover = GetHoverPos(pTarget, ATTACK.HoverHeight)
    local nLiftStart = CurTime()
    local nEndTime = nLiftStart + ATTACK.Duration

    pTarget:SetLocalVelocity(vector_origin)
    pTarget:SetMoveType(MOVETYPE_NONE)
    pTarget.AerisWaterPrisonStunned = ApplyPrisonStun(pTarget)
    pTarget.AerisWaterPrisonVictim = pAttacker
    pAttacker.AerisWaterPrisonCasterStunned = ApplyPrisonStun(pAttacker)
    pTarget:AddWaterOverlay(ATTACK.Duration, ATTACK.OverlayIntensity)

    local eParticle = ents.Create("heal_entity")
    if IsValid(eParticle) then
        eParticle.AerisAttackType = ATTACK.Type
        eParticle:SetOwner(pAttacker)
        eParticle:SetPos(pTarget:GetPos() + Vector(0, 0, 40))
        eParticle:SetParent(pTarget)
        eParticle:SetParticle(ATTACK.Particle)
        eParticle:Spawn()
        pTarget.AerisWaterPrisonParticle = eParticle
    end

    pAttacker.AerisWaterPrison = {
        target = pTarget,
        moveType = nMoveType,
        startPos = vStart,
        hoverPos = vHover,
        liftStart = nLiftStart,
        timer = sTimer,
        endTime = nEndTime,
    }

    SyncPrisonHUD(pAttacker, true, ATTACK.Duration)

    timer.Create(sTimer, ATTACK.ThinkInterval, 0, function()
        if not IsValid(pAttacker) or not pAttacker:Alive() or not pAttacker:KeyDown(IN_ATTACK) then
            if IsValid(pAttacker) then
                StopPrison(pAttacker)
            else
                timer.Remove(sTimer)
                ReleaseTarget(pTarget, nMoveType)
            end
            return
        end

        if not IsValid(pTarget) or not pTarget:Alive() then
            StopPrison(pAttacker)
            return
        end

        if CurTime() >= nEndTime then
            StopPrison(pAttacker)
            return
        end

        if GetAimedPlayer(pAttacker, ATTACK.Range, pTarget) ~= pTarget then
            StopPrison(pAttacker)
            return
        end

        local vLift, nLiftF = GetLiftPos(vStart, vHover, nLiftStart)
        local vWanted = nLiftF < 1 and vLift or vHover
        if not pTarget.AerisDummy and pTarget:GetPos():DistToSqr(vWanted) > 1 then
            pTarget:SetPos(vWanted)
        end

        pTarget:SetLocalVelocity(vector_origin)
    end)
end

ATTACK.OnLaunch = function(pPlayer)
    if not SERVER then return false end
    if not IsValid(pPlayer) or not pPlayer:Alive() then return false end
    if pPlayer.AerisWaterPrison then return false end

    local pTarget = GetAimedPlayer(pPlayer, ATTACK.Range)
    if not IsValid(pTarget) then return false end
    if pTarget.AerisWaterPrisonVictim then return false, true end

    StartPrison(pPlayer, pTarget)
    return false
end

hook.Add("Aeris.Fight:ClearEffects", "Aeris.Fight:PrisonEau", function(pPlayer)
    if pPlayer.AerisWaterPrison then
        StopPrison(pPlayer)
    end

    local pAttacker = pPlayer.AerisWaterPrisonVictim
    if IsValid(pAttacker) and pAttacker.AerisWaterPrison then
        StopPrison(pAttacker)
    end
end)

hook.Add("PlayerDisconnected", "Aeris.Fight:PrisonEau", function(pPlayer)
    if pPlayer.AerisWaterPrison then
        StopPrison(pPlayer)
    end

    local pAttacker = pPlayer.AerisWaterPrisonVictim
    if IsValid(pAttacker) and pAttacker.AerisWaterPrison then
        StopPrison(pAttacker)
    end
end)

Aeris.Fight = Aeris.Fight or {}
Aeris.Fight.Attacks = Aeris.Fight.Attacks or {}
Aeris.Fight.Attacks[ATTACK.ID] = ATTACK

Aeris.Fight.RegisterTargetAimPreview("PrisonEau", ATTACK.ID, ATTACK.Type, 1, function(pLocal)
    return GetAimedPlayer(pLocal, ATTACK.Range)
end)

if CLIENT then
    local tPrisonHUD

    net.Receive("Aeris.Fight:PrisonEau", function()
        if not net.ReadBool() then
            tPrisonHUD = nil
            return
        end

        tPrisonHUD = {
            start = CurTime(),
            duration = net.ReadFloat(),
        }
    end)

    hook.Add("HUDPaint", "Aeris.Fight:PrisonEau", function()
        if not Aeris.HUD.ShouldDraw() then return end
        if not tPrisonHUD then return end

        local RNDX = Argon and Argon.RNDX
        if not RNDX then return end

        local nElapsed = CurTime() - tPrisonHUD.start
        local nDuration = tPrisonHUD.duration
        if nElapsed >= nDuration then
            tPrisonHUD = nil
            return
        end

        local nLeft = nDuration - nElapsed
        local nFrac = math.Clamp(nLeft / nDuration, 0, 1)

        local mMat = Argon:Material("aeris/fight/effect_bar_hud.png")
        local iW, iH = RY(614), RY(22)
        local iX = ScrW() / 2 - iW / 2
        local iY = ScrH() - RY(100) - iH

        RNDX.DrawMaterial(0, iX, iY, iW, iH, Aeris:Color(0, 0, 0, 255*0.77), mMat)

        if nFrac > 0 then
            Argon:StencilMask(function()
                RNDX.Draw(0, iX, iY, iW*nFrac, iH, color_white)
            end, function()
                RNDX.DrawMaterial(0, iX, iY, iW, iH, Aeris:Color(37, 215, 255), mMat)
            end)
        end

        draw.SimpleText("Temps restant : "..ATTACK.Name, Aeris:Font(22, "Medium"), iX, iY - RY(8), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(string.format("%.1fs", nLeft), Aeris:Font(22, "Medium"), iX+iW, iY - RY(8), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end)
end

