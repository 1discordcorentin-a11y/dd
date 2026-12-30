-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sources/nanos_skill.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- FICHIER GENERE, ne pas modifier a la main : texte de ark_ntc/nanos/skill.lua, lu par ARK_NTC.LireSource.
-- Un client de serveur dedie ne relit pas par file.Read un fichier recu par AddCSLuaFile : il recoit ce module.
-- Regenerer apres tout changement du source : natures_lab/outils/generer_sources_ntc.py (Labo_GMod).
return [=[
-- ───────────────────────────────────────────────────────────────
-- © Copyright Arkaïa — Tous droits réservés
-- Hébergé par Safehost — arkaia-community.com
-- Toute reproduction, distribution ou modification de ce code est
-- strictement interdite sans autorisation écrite préalable de Slayn.
-- ───────────────────────────────────────────────────────────────

---`🔸 Client`<br>`🔹 Server`<br>
---@class Skill : BaseClass
---@overload fun(): Skill
---
Skill = BaseClass.Inherit("Skill", ClassLib.FL.ServerAuthority)

function Skill:GetPlayerNetwork()
    return self.pAutority
end

function Skill:GetNetworkAuthority()
    return self.pAutority
end

---comment
---@param pAutority Player
---@param eChar CharacterSimple
---@param oBaseSkill BaseSkill
function Skill:Constructor(pAutority, eChar, oBaseSkill, nLevel)
    self.pAutority = pAutority
    self.GM_pOwner = eChar -- Direct cache for fast access
    self.oBaseSkill = oBaseSkill
    self:SetValue("eOwner", eChar, true) -- Still replicate for client

    if Server then
        self.tLevel = oBaseSkill:GetLevel(nLevel or 1)
    end

    -- RAII cascade: destroying the skill instance must release all registered side-effects.
    -- End() is idempotent so the regular End → Wait(30) → Destroy path stays safe.
    self:Subscribe("Destroy", function()
        if not self.GM_bEnded then
            self:End()
        end
    end)
end

---@return CharacterSimple
function Skill:GetOwner()
    return self.GM_pOwner or self:GetValue("eOwner", LC)
end

function Skill:CanExecute()
    return true
end

function Skill:Execute() end

function Skill:GetRate()
    return self.nRate or 1.0
end

function Skill:GetTimeRate()
    return 1 / self:GetRate()
end

function Skill:GetStat(sID, tData)
    tData = tData or {}

    if self.tLevel then
        -- 1. Check for formula-based stat (tFunctions)
        local tFunctions = self.tLevel.tFunctions
        if tFunctions and tFunctions[sID] and tFunctions[sID].fFunction then
            return tFunctions[sID].fFunction(self:GetOwner(), tData.pVictim or self:GetVictim())
        end

        -- 2. Check for simple stat in tLevel.tStats (from DB)
        local tLevelStats = self.tLevel.tStats
        if tLevelStats and tLevelStats[sID] then
            local xStat = tLevelStats[sID]
            -- DB may store plain numbers ("Damage": 300) or tables ({nValue = 300})
            if type(xStat) == "number" then
                return xStat
            end
            return xStat.nValue
        end
    end

    -- 3. Fallback to BaseSkill:GetStat (checks defaults from RegisterStats)
    if self.oBaseSkill then
        return self.oBaseSkill:GetStat(sID, tData.nDefault)
    end

    return tData.nDefault
end

function Skill:GetVictim()
    return nil
end


---@param pVictim CharacterSimple
function Skill:Hit(pVictim, tData, ...)
    if self.GM_bParaded then return end

    local pAttacker = self:GetOwner()

    if pVictim:GetValue("GM_StaffMode") then
        return
    end

    if pVictim:CallHook("CanReceiveHit", pAttacker) == false then
        if not pVictim.GM_bKamuiActive then
            pVictim:HitMarker(pAttacker, "inatteignable", {nType = DMG_PHYSICAL})
        end
        return
    end

    -- Get skill tags early (reused for NoHit check + block/parry behavior)
    local tTags = self:GetTags()

    -- NoHit check: global (no args) + tag-based (AA, etc.)
    if pVictim:IsNoHit(tTags, pAttacker) then
        if not pVictim.GM_bKamuiActive then
            pVictim:HitMarker(pAttacker, "inatteignable", {nType = DMG_PHYSICAL})
        end
        return
    end

    -- Check dodge via passif event (ex: bouclier de passif)
    -- Valeur par defaut: false (pas de dodge), les passifs peuvent retourner true
    if pVictim:CallPassifEvent("EVENT_DODGE_HIT", false, pAttacker, self) then
        pVictim:HitMarker(pAttacker, "Esquive", {nType = DMG_PHYSICAL})
        return false
    end

    -- AUTO-ATTAQUE qui touche -> on STOPPE le mini-dash du caster (sinon il glisse
    -- à travers la cible). Plus logique : le contact arrête l'élan. (Server only.)
    if Server and self.GM_bAuto and IsValid(pAttacker) and pAttacker.StopCharge then
        pcall(function() pAttacker:StopCharge() end)
    end

    -- Skill tags for block/parry behavior (set lookup, O(1))
    local bIsNinjutsu = tTags["NINJUTSU"]
    local bIsTaijutsu = tTags["SKILL"] and tTags["TAIJUTSU"]
    local bIsParable = tTags["PARABLE"]

    -- PARADE CHECK FIRST
    -- NINJUTSU sans PARABLE traverse la parade
    if pVictim:IsParading() then
        if (bIsNinjutsu or bIsTaijutsu) and not bIsParable then
            -- NINJUTSU traverse la parade → désactiver et continuer vers guard/OnHit
            pVictim:Guard(false)
            -- Ne pas return, continuer vers le check de garde
        else
            -- Parade normale (TAIJUTSU, AA, ou NINJUTSU+PARABLE)
            if pAttacker:CanBeAffectBy(pVictim, {tEffects = self:GetTags("STUN")}) then
                if pAttacker:IsFalling() then
                    pAttacker:Anim("arkaia-game::Beaten_CustomMan_Beaten_SpinBlowOff_Bound_Loop", {bLoop = true})

                    local tRot = pVictim:GetRotation()
                    pAttacker:SetLookAt(pVictim:GetLocation())
                    pAttacker:ResetGravity()
                    pAttacker:DestroyTimer("Gravity")
                    pAttacker:StopCharge()
                    pAttacker:Projection(Vector(0, 0, -1200) + pVictim:GetRotation():GetForwardVector() * 900, nil, function()
                        pAttacker:Anim("arkaia-game::Beaten_CustomMan_Beaten_Aerial_DownToFloor_Conect_toStand")
                        pAttacker:Stun(1.25)
                    end)
                else
                    pAttacker:Anim("arkaia-game::Guard_CustomMan_Guard_GuardBreak_Start", nil, function(nTime)
                        if nTime >= 0.8 then
                            pAttacker:Anim("arkaia-game::Guard_CustomMan_Guard_GuardBreak_Loop", {bLoop = true}, function(nTime)
                                if nTime >= 0.8 then
                                    pAttacker:Anim("arkaia-game::Guard_CustomMan_Guard_GuardBreak_End")
                                end
                            end)
                        end
                    end)

                    pAttacker:StopCharge()
                    pAttacker:Stun(2)
                    pAttacker:Charge(Vector(-1, 0, 0), 300, 0.8)
                end
            end

            pVictim:Particle("arkaia-game::ARK_Shield_Parade")
            local nParadeDmg = self:GetGuardDamage(pVictim, tData, ...)
            pVictim:TakeGuardDamage(pAttacker, nParadeDmg, true)
            pVictim:Sound("taijutsu_10")
            pVictim.GM_bParadeHit = true
            self.GM_bParaded = true
            return false
        end
    end

    -- GUARD CHECK
    if pVictim:IsGuarding() then
        local tPosVictim, tRotVictim = pVictim:GetLocation(), pVictim:GetRotation()
        local tPosAttacker, tRotAttacker = pAttacker:GetLocation(), pAttacker:GetRotation()
        -- Check if the attacker is in front of the victim
        local vToAttacker = (tPosAttacker - tPosVictim)
        vToAttacker.Z = 0
        vToAttacker = vToAttacker:GetSafeNormal()
        local vVictimForward = tRotVictim:GetForwardVector()
        vVictimForward.Z = 0
        vVictimForward = vVictimForward:GetSafeNormal()
        local fDot = vVictimForward:Dot(vToAttacker)

        local nGuardDmg = self:GetGuardDamage(pVictim, tData, ...)

        if fDot >= 0 then
            -- Attacker is in front
            if bIsNinjutsu and not bIsParable then
                -- BLOCAGE PARTIEL NINJUTSU:
                -- 1. Dégâts à la garde (basés sur les dégâts du skill)
                pVictim:TakeGuardDamage(pAttacker, nGuardDmg)
                -- 2. Stocker le multiplicateur pour OnHit (75% passent)
                self.nBlockReduction = 0.75
                -- 3. Continuer vers OnHit (effets s'appliquent)
            else
                -- Blocage normal (100% bloqué, pas de OnHit)
                pVictim:TakeGuardDamage(pAttacker, nGuardDmg)
                return false
            end
        else
            -- Attacker is behind - guard fails
            pVictim:Guard(false)
        end
    end

    -- Call OnHit (with reduction if partially blocked)
    self:OnHit(pVictim, ...)

    -- Clean up block reduction
    self.nBlockReduction = nil

    if self.PostHit then
        self:PostHit(pVictim, ...)
    end

    return true
end

function Skill:SetPassGuard(bBool)
    self.bPassGuard = bBool
end

function Skill:GetPassGuard()
    return self.bPassGuard
end

function Skill:SetBypass(bBool)
    self.bByPass = bBool
end

function Skill:GetBypass()
    return self.bByPass
end

---comment
---@param pVictim CharacterSimple
function Skill:OnHit(pVictim)

end

function Skill:Start(bForce)
    if self.fStart then
        self.fStart(bForce)
    end
end

function Skill:OnStart(fCallback)
    self.fStart = fCallback
end

function Skill:OnBlock(pVictim) end

--- Register an OnEnd callback. Additive: multiple callbacks are stacked and
--- all run on End(), in reverse registration order (LIFO).
--- Backwards-compatible: still works as the historical setter pattern
--- (`oSkill:OnEnd(fn)` registers fn). Calling without a callback is now a
--- safe no-op — used to silently wipe fEnd.
---@param fCallback function|nil
function Skill:OnEnd(fCallback)
    if not fCallback then return end
    self.GM_tOnEnd = self.GM_tOnEnd or {}
    self.GM_tOnEnd[#self.GM_tOnEnd + 1] = fCallback
end

function Skill:End()
    if self.GM_bEnded then return end
    self.GM_bEnded = true

    -- Run RAII cleanups in reverse order (LIFO), guarded by pcall so a single
    -- broken cleanup never blocks the others. Cleanups release owner/victim
    -- side-effects BEFORE OnEnd callbacks so the latter see a clean state.
    if self.GM_tCleanups then
        local tCleanups = self.GM_tCleanups
        self.GM_tCleanups = nil
        for i = #tCleanups, 1, -1 do
            local bOk, sErr = pcall(tCleanups[i])
            if not bOk then
                Console.Warn("[Skill:End] cleanup error on " .. self:GetClassName() .. ": " .. tostring(sErr))
            end
        end
    end

    -- OnEnd callbacks (LIFO) — last-registered runs first so per-skill
    -- callbacks run before the framework's GM_oSkill = nil + Wait(30) Destroy.
    if self.GM_tOnEnd then
        local tOnEnd = self.GM_tOnEnd
        self.GM_tOnEnd = nil
        for i = #tOnEnd, 1, -1 do
            local bOk, sErr = pcall(tOnEnd[i])
            if not bOk then
                Console.Warn("[Skill:End] OnEnd callback error on " .. self:GetClassName() .. ": " .. tostring(sErr))
            end
        end
    end
end

--- Register a cleanup callback that fires when the skill ends or is destroyed.
--- Cleanups run in reverse order (LIFO) so that the last side-effect posted is the
--- first one released — matches the natural lifetime of resource ownership.
---@param fCleanup function
function Skill:RegisterCleanup(fCleanup)
    if not fCleanup then return end
    if self.GM_bEnded then
        -- Skill already ended → run immediately so callers don't leak side-effects
        local bOk, sErr = pcall(fCleanup)
        if not bOk then
            Console.Warn("[Skill:RegisterCleanup] late cleanup error on " .. self:GetClassName() .. ": " .. tostring(sErr))
        end
        return
    end
    self.GM_tCleanups = self.GM_tCleanups or {}
    self.GM_tCleanups[#self.GM_tCleanups + 1] = fCleanup
end

function Skill:CreateTimer(sID, nTime, nInterval, fCallback)
    local sFullID = "skill_" .. self:GetClassName() .. "_" .. sID
    local pOwner = self:GetOwner()
    pOwner:CreateTimer(sFullID, nTime, nInterval, fCallback)

    -- Auto-cleanup: a skill timer that survives End() can re-fire a dead
    -- chain. Registering the destroy is symmetrical to RAII for hooks/hitboxes.
    self:RegisterCleanup(function()
        if IsValid(pOwner) then
            pOwner:DestroyTimer(sFullID)
        end
    end)
end

function Skill:DestroyTimer(sID)
    self:GetOwner():DestroyTimer("skill_" .. self:GetClassName() .. "_" .. sID)
end

--- Wait wrapper that no-ops if the skill has ended (or instance is invalid).
--- Use instead of raw Wait() inside skill chains: with reactive cancellation,
--- any Wait callback can land on a dead skill and re-trigger side-effects.
---@param nTime number
---@param fCallback function
function Skill:SafeWait(nTime, fCallback)
    Wait(nTime, function()
        if not IsValid(self) then return end
        if self.GM_bEnded then return end
        fCallback()
    end)
end

-- ============================================================================
-- RAII helpers for owner side-effects
-- ----------------------------------------------------------------------------
-- Each helper applies a side-effect on the skill's owner (Charge, SkyFreeze,
-- Canalisation, MultiStatID, hooks, hitboxes, …) and registers an automatic
-- cleanup that runs when Skill:End() / Skill:Destroy() fire. Skills no longer
-- need to hand-balance their side-effects across every branch.
--
-- Server-only by design: the existing skills only post these effects from the
-- Server side. Client-side calls are no-ops (early return on missing Server).
-- ============================================================================

--- Charge the owner with auto StopCharge() on End/Destroy.
---@param tDir Vector
---@param nSpeed number
---@param nTime number|nil If nil, the cleanup is the *only* path that stops the charge.
---@param tSetting table|nil Same options as CharacterSimple:Charge
function Skill:OwnerCharge(tDir, nSpeed, nTime, tSetting)
    if not Server then return end
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    pOwner:Charge(tDir, nSpeed, nTime, tSetting)

    self:RegisterCleanup(function()
        if not IsValid(pOwner) then return end
        if pOwner.GM_bCharging then
            pOwner:StopCharge()
        end
    end)
end

--- SkyFreeze the owner with auto SkyUnFreeze() on End/Destroy.
---@param bCancelVelocity boolean|nil
function Skill:OwnerSkyFreeze(bCancelVelocity)
    if not Server then return end
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    pOwner:SkyFreeze(bCancelVelocity)

    self:RegisterCleanup(function()
        if not IsValid(pOwner) then return end
        pOwner:SkyUnFreeze()
    end)
end

--- Canalisation on the owner. Releases via the fRemove returned by Canalisation
--- on End/Destroy. Safe even if nTime auto-released first (fRemove is one-shot).
---@param nTime number|nil
---@param tData table|nil
function Skill:OwnerCanalisation(nTime, tData)
    if not Server then return end
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    local fRemove = pOwner:Canalisation(nTime, tData)
    if fRemove then
        self:RegisterCleanup(fRemove)
    end
end

--- FreezeMovement on the owner with auto UnFreezeMovement on End/Destroy.
--- The native FreezeMovement is reference-counted; this helper owns the entire
--- timer lifecycle (we pass nil to FreezeMovement so it does NOT schedule its
--- own UnFreezeMovement) and guarantees exactly one paired -1 for our +1.
--- This avoids over-releasing concurrent freezes from other sources.
---@param nTime number|nil If set, auto-releases after nTime (whichever comes first: nTime or End).
function Skill:OwnerFreezeMovement(nTime)
    if not Server then return end
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    -- Pass nil so FreezeMovement does not schedule its own UnFreezeMovement.
    -- We own the release window entirely.
    pOwner:FreezeMovement()

    local bReleased = false
    local fRelease = function()
        if bReleased then return end
        bReleased = true
        if IsValid(pOwner) then
            pOwner:UnFreezeMovement()
        end
    end

    if nTime then
        Wait(nTime, fRelease)
    end
    self:RegisterCleanup(fRelease)
end

--- Set the owner's gravity with auto-restore on End/Destroy. Captures the
--- previous gravity at apply time (via CharacterSimple:GetGravity, which
--- shadows the last applied SetGravity value) and restores it on cleanup so
--- concurrent gravity systems don't get clobbered by a blind ResetGravity().
---@param nGravity number
function Skill:OwnerGravity(nGravity)
    if not Server then return end
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    local nPrev = pOwner:GetGravity()
    pOwner:SetGravity(nGravity)

    self:RegisterCleanup(function()
        if IsValid(pOwner) then
            pOwner:SetGravity(nPrev)
        end
    end)
end

--- Spawn a persistent (`nTime = -1`) owner-attached particle with auto
--- StopParticle on End/Destroy. Requires `tData.sID` to be set so the
--- particle can be referenced for stop later. Returns nothing — the cleanup
--- is the only canonical release.
---@param sParticleAsset string
---@param tData table With `sID` (required) and any other Particle settings.
function Skill:OwnerParticle(sParticleAsset, tData)
    if not Server then return end
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) or not tData or not tData.sID then return end

    local sID = tData.sID
    pOwner:Particle(sParticleAsset, tData)

    self:RegisterCleanup(function()
        if IsValid(pOwner) then
            pOwner:StopParticle(sID, {bDestroy = true})
        end
    end)
end

--- Apply a stat multiplier on the owner with auto RemoveStatID on End/Destroy.
---@param sID string
---@param sStat string
---@param nValue number
function Skill:OwnerMultiStatID(sID, sStat, nValue)
    if not Server then return end
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    pOwner:MultiStatID(sID, sStat, nValue)

    self:RegisterCleanup(function()
        if not IsValid(pOwner) then return end
        pOwner:RemoveStatID(sID)
    end)
end

--- Add a hook on the owner with auto RemoveHook on End/Destroy.
---@param sEvent string
---@param sName string
---@param fCallback function
function Skill:OwnerHook(sEvent, sName, fCallback)
    if not Server then return end
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    pOwner:AddHook(sEvent, sName, fCallback)

    self:RegisterCleanup(function()
        if not IsValid(pOwner) then return end
        pOwner:RemoveHook(sEvent, sName)
    end)
end

--- Wrapper around CharacterSimple:OnTouchGround that auto-removes the OnLand
--- hook on End/Destroy (otherwise the hook can fire on a stale skill if the
--- skill ends before landing).
--- The user callback is wrapped to no-op if the skill already ended (race guard).
---@param sName string Hook name (kept skill-unique to avoid collisions)
---@param fCallback function
function Skill:OwnerOnTouchGround(sName, fCallback)
    if not Server then return end
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    if pOwner:IsOnGround() or pOwner:WaterLevel() > 0 then
        fCallback()
        return
    end

    local fSafe
    fSafe = function()
        if self.GM_bEnded then return end
        if not IsValid(pOwner) then return end
        pOwner:RemoveHook("OnLand", sName)
        fCallback()
    end
    pOwner:AddHook("OnLand", sName, fSafe)

    self:RegisterCleanup(function()
        if not IsValid(pOwner) then return end
        pOwner:RemoveHook("OnLand", sName)
    end)
end

--- Register an arbitrary cleanup tied to a specific victim. Returns an opaque
--- release handle: calling it triggers the cleanup once (idempotent), and the
--- skill's End/Destroy also runs it once. Multiple calls on the same victim
--- yield independent handles — each releases exactly once.
---
--- Use when the skill mutates a victim's state (SkyFreeze, MultiStatID, hooks
--- on the victim, …) and you want symmetrical release without writing the
--- bVictimX boolean closure pattern manually.
---@param pVictim CharacterSimple
---@param fCleanup fun(pVictim: CharacterSimple)
---@return function|nil release Idempotent release handle, or nil if the victim was invalid.
function Skill:VictimCleanup(pVictim, fCleanup)
    if not Server then return end
    if not IsValid(pVictim) or not fCleanup then return end

    local bReleased = false
    local fRelease = function()
        if bReleased then return end
        bReleased = true
        if IsValid(pVictim) then
            fCleanup(pVictim)
        end
    end

    self:RegisterCleanup(fRelease)
    return fRelease
end

--- SkyFreeze a victim with auto SkyUnFreeze on End/Destroy. Returns a release
--- handle that the chain can fire mid-flow (e.g. when launching the slam).
--- Calling the handle is idempotent; not calling it is fine — End() will.
---@param pVictim CharacterSimple
---@param bCancelVelocity boolean|nil
---@return function|nil release Idempotent release handle.
function Skill:VictimSkyFreeze(pVictim, bCancelVelocity)
    if not Server then return end
    if not IsValid(pVictim) then return end

    pVictim:SkyFreeze(bCancelVelocity)
    return self:VictimCleanup(pVictim, function(pV) pV:SkyUnFreeze() end)
end

--- Create an AOI hitbox owned by this skill. Auto-destroyed on End/Destroy.
---@param tData table
---@return table eHitBox
function Skill:CreateAOIHitBox(tData)
    if not Server then return end
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    local eHitBox = pOwner:AOIHitBox(tData)
    if not eHitBox then return end

    self:RegisterCleanup(function()
        if eHitBox and eHitBox:IsValid() then
            eHitBox:Destroy()
        end
    end)

    return eHitBox
end

---Get a stat of the skill based on the level
---@param sStat string
---@return any
--[[function Skill:GetStat(sStat)
    return self.oBaseSkill:GetStat(sStat)
end]]

---Get the total damage of the skill based on the level
---@return number
function Skill:GetTotalDamage()
    return self.oBaseSkill:GetTotalDamage()
end

function Skill:StartCD(nCD)
    --print("Skill:StartCD", nCD)
    nCD = nCD or self.tLevel.nCD or 0
    --if nCD <= 0 then return end

    local sCDKey = self.GM_sCDKey or self:GetClassName()
    self:GetOwner():SetCooldown(sCDKey, nCD)
end

function Skill:SetRecast(bRecast)
    self:GetOwner():SetRecast(self:GetClassName(), bRecast)
end

--- Override les mudras requis pour le PROCHAIN cast de ce skill (par owner,
--- keyé par CD key). Survit entre instances (chaque recast = nouvelle instance),
--- donc à appeler dans Execute avant End()/StartCD() pour que le prochain recast
--- demande une séquence différente. Sans argument → efface l'override
--- (retour à BaseSkill:GetMudras()).
---@vararg string Mudra IDs, ex: SetMudra("tigre", "cheval", "lievre")
function Skill:SetMudra(...)
    local eOwner = self:GetOwner()
    if not IsValid(eOwner) then return self end

    local sKey = self.GM_sCDKey or self:GetClassName()
    eOwner.GM_tMudraOverrides = eOwner.GM_tMudraOverrides or {}

    local tMudras = {...}
    eOwner.GM_tMudraOverrides[sKey] = (#tMudras > 0) and tMudras or nil
    return self
end

function Skill:CanRecast()
    return self:GetOwner():CanRecast(self:GetClassName())
end

-- Mode system
function Skill:SetMode(tMode)
    self.tMode = tMode
end

function Skill:GetMode()
    return self.tMode
end

function Skill:GetModeID()
    return self.tMode and self.tMode.sID
end

function Skill:GetModeFilter()
    return self.tMode and self.tMode.fFilter
end

--- Get tags for effect/damage categorization
--- Combines static tags from BaseSkill with dynamic runtime tags
--- Returns an associative table (set) for O(1) lookups: {NINJUTSU = true, AA = true, ...}
---@param sEffectType string|nil Optional effect type (DAMAGE, STUN, SLOW, etc.)
---@return table Tags set for use in Damage(), CanBeAffectBy(), etc.
function Skill:GetTags(sEffectType)
    -- Build static tags once per skill instance (BaseSkill tags, rank, kind, AA stage)
    if not self.GM_tStaticTags then
        local tBaseTags = self.oBaseSkill:GetTags() or {}
        local tStatic = {}
        for _, sTag in ipairs(tBaseTags) do
            tStatic[sTag] = true
        end

        local sRank = self.oBaseSkill:GetRank()
        if sRank then tStatic[sRank] = true end

        local sKind = self.oBaseSkill:GetKind()
        if sKind then tStatic[sKind] = true end

        -- AA stage
        if sKind and sKind:match("^AA_") then
            local nStage = sKind:match("_(%d+)_")
            if nStage then tStatic["S" .. nStage] = true end
        end

        self.GM_tStaticTags = tStatic
    end

    local pOwner = self:GetOwner()
    local bFalling = pOwner and pOwner:IsFalling() or false

    -- Fast path: no effectType → return cached runtime tags (avoids table alloc)
    if not sEffectType then
        local sPos = bFalling and "AIR" or "GROUND"
        if self.GM_tCachedRuntimeTags and self.GM_sCachedPos == sPos then
            return self.GM_tCachedRuntimeTags
        end

        local tTags = {}
        for sTag, _ in pairs(self.GM_tStaticTags) do
            tTags[sTag] = true
        end
        tTags[sPos] = true

        self.GM_tCachedRuntimeTags = tTags
        self.GM_sCachedPos = sPos
        return tTags
    end

    -- Slow path: with effectType → must allocate new table
    local tTags = {}
    for sTag, _ in pairs(self.GM_tStaticTags) do
        tTags[sTag] = true
    end
    tTags[sEffectType] = true
    tTags[bFalling and "AIR" or "GROUND"] = true

    return tTags
end

--- Check if the skill has a specific tag
---@param sTag string The tag to check for
---@return boolean
function Skill:HasTag(sTag)
    return self:GetTags()[sTag] == true
end

--- Apply damage from this skill to a victim
--- Automatically handles tags, block reduction, and owner
--- Get the damage value this skill should deal to guard.
--- Skills can override by defining OnGuardDamage(pVictim, tData, ...) in their SetSkill block.
--- Receives the same params as Hit() so the skill can track state (first hit, etc.)
--- Fallback: AA combo damage > GetStat("Damage") > 100
function Skill:GetGuardDamage(pVictim, tData, ...)
    -- 1. Skill defines custom guard damage logic
    if self.OnGuardDamage then
        return self:OnGuardDamage(pVictim, tData, ...)
    end

    -- 2. AA combo damage
    if self.GM_nComboDamagePerHit then return self.GM_nComboDamagePerHit end

    -- 3. Standard Damage stat
    return self:GetStat("Damage") or 100
end

---@param pVictim CharacterSimple The target to damage
---@param nDamage number The base damage amount
---@param tSetting table|nil Optional settings (nType, sEffectType, etc.)
function Skill:Damage(pVictim, nDamage, tSetting)
    tSetting = tSetting or {}

    -- Override damage with combo damage per hit if set (AA combo total system)
    if self.GM_nComboDamagePerHit then
        nDamage = self.GM_nComboDamagePerHit
    end

    -- Auto-add tags if not specified
    if not tSetting.tTags then
        tSetting.tTags = self:GetTags(tSetting.sEffectType or "DAMAGE")
    end

    -- Auto-inject analytics source (skill class name like "Doton_09") if not set
    if not tSetting.sSource then
        tSetting.sSource = self:GetClassName()
    end

    -- Auto-apply block reduction if skill was partially blocked
    if self.nBlockReduction and not tSetting.nBlockReduction then
        tSetting.nBlockReduction = self.nBlockReduction
    end

    pVictim:Damage(nDamage, self:GetOwner(), tSetting)
end]=]

