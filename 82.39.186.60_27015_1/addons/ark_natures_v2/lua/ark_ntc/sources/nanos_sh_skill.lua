-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sources/nanos_sh_skill.lua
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

-- FICHIER GENERE, ne pas modifier a la main : texte de ark_ntc/nanos/sh_skill.lua, lu par ARK_NTC.LireSource.
-- Un client de serveur dedie ne relit pas par file.Read un fichier recu par AddCSLuaFile : il recoit ce module.
-- Regenerer apres tout changement du source : natures_lab/outils/generer_sources_ntc.py (Labo_GMod).
return [=[
-- ───────────────────────────────────────────────────────────────
-- © Copyright Arkaïa — Tous droits réservés
-- Hébergé par Safehost — arkaia-community.com
-- Toute reproduction, distribution ou modification de ce code est
-- strictement interdite sans autorisation écrite préalable de Slayn.
-- ───────────────────────────────────────────────────────────────

GM.Modules.Skills = GM.Modules.Skills or {}
GM.Skill = GM.Skill or {}

NW.AddNWString("GM::Skill::Launch")
NW.AddNWString("GM::Skill::LaunchTargeted")
NW.AddNWString("GM::Skill::Attack")
NW.AddNWString("GM::Skill::Guard")
NW.AddNWString("GM::Skill::NPCAttack")
NW.AddNWString("GM::Skill::ChakraReload")
NW.AddNWString("GM::Skill::Cooldown")
NW.AddNWString("GM::Skill::UpdateDecks")
NW.AddNWString("GM::Skill::Permutation")
NW.AddNWString("GM::Skill::Permutation::Sphere")
NW.AddNWString("GM::Skill::Unlock")
NW.AddNWString("GM::Skill::TransferTreeXP")
NW.AddNWString("GM::Skill::Pressed")
NW.AddNWString("GM::Skill::SelectSkill")
NW.AddNWString("GM::Use::Pressed")
NW.AddNWString("GM::Radar::Toggle")
NW.AddNWString("GM::Skill::LaunchCopy")
NW.AddNWString("GM::KG::ResetTree")
NW.AddNWString("GM::Clan::ResetTree")
NW.AddNWString("GM::Skill::QuickAssignCD")
NW.AddNWString("GM::Skill::ModesEnabled")  -- S→C : active/désactive le chip modes d'un skill pour ce joueur
NW.AddNWString("GM::Skill::ModeChanged")   -- C→S : relai du changement de mode runtime (hook serveur)
NW.AddNWString("GM::Skill::ModeMaxIndex")  -- S→C : limite l'index max accessible des modes (gating per-level)
NW.AddNWString("GM::Skill::Overrides")     -- S→C : override d'identité de skill par-joueur (node → MS effectif)
NW.AddNWString("GM::Character::Charge")    -- S→C : lunge/knockback (autorité client applique la vélocité locale)

DMG_PHYSICAL = 1
DMG_CHAKRA = 2
DMG_INFO = 4
DMG_HEAL = 8

GM.Modules.Skills.tDamageTypes = {
    [DMG_PHYSICAL] = {
        cColor = Color(1, 0.449, 0, 1),
    },
    [DMG_CHAKRA] = {
        cColor = Color(0, 0.565, 0.769, 1),
    },
    [DMG_INFO] = {
        cColor = Color(0.7, 0.7, 0.7, 1),
    },
    [DMG_HEAL] = {
        cColor = Color(0.3, 1, 0.4, 1),
    },
}

-- ⚙️ MODE DEV : cooldowns désactivés pour TOUTES les techniques. Chokepoint unique
-- (tout GetCooldown/SetCooldown du jeu passe ici). GetCooldown renvoie toujours 0
-- (jamais en CD -> baseskill:162 laisse toujours lancer) et SetCooldown est un no-op
-- (rien stocké, aucun overlay cooldown au HUD, aucun NW::Skill::Cooldown envoyé).
-- Repasser à false pour réactiver les cooldowns normaux du jeu.
local DEV_NO_COOLDOWN = true

function CharacterSimple:GetCooldown(sClassName)
    if DEV_NO_COOLDOWN then return 0 end
    return (self:GetValue("tCooldowns", {})[sClassName] or {}).nCD or 0
end

function CharacterSimple:SetCooldown(sClass, nTime)
    if DEV_NO_COOLDOWN then return end
    -- Apply CDReduction stat (server-side authoritative). Capped at 80% to keep
    -- a minimum cooldown floor and avoid 0s. Skipped for non-positive durations.
    if Server and nTime and nTime > 0 and self.GetStatTotal then
        local nCDR = self:GetStatTotal("CDReduction") or 0
        if nCDR > 0 then
            nCDR = math.min(nCDR, 80)
            nTime = nTime * (1 - nCDR / 100)
        end
    end

    local tCooldowns = self:GetValue("tCooldowns", {})

    tCooldowns[sClass] = tCooldowns[sClass] or {}
    tCooldowns[sClass].nCD = Server.GetTime() + (nTime * 1000)
    tCooldowns[sClass].nBased = nTime * 1000

    self:SetPrivateValue("tCooldowns", tCooldowns, true)

    if Server then
        local pPlayer = self:GetPlayer()
        if IsValid(pPlayer) then
            NW.Call("GM::Skill::Cooldown", pPlayer, sClass, tCooldowns[sClass], self:CanRecast(sClass))
        end
    end
end

---`🔹 Server`<br>
---Apply a cooldown to all BaseSkills sharing a given tag. Used for "exclusive state"
---mechanics (ex: tag TORNADO → 1 seule tornade active à la fois côté joueur). Wraps
---SetCooldown qui sync nativement le CD au HUD React, donc UX visuelle gratuite.
---
---@param sTag string Tag à matcher dans BaseSkill:GetTags() (ex: "TORNADO")
---@param tOpts table|nil Options:
---  nDuration: number — CD à appliquer immédiatement (en secondes), default 0
---  sExcludeSkill: string|nil — sKind à ne pas locker (typiquement le caster lui-même)
---  eEntity: Entity|nil — auto-release au Destroy de cette entity (Subscribe)
---  nReleaseCD: number|nil — CD à overwrite au release (manual ou auto via eEntity)
---@return function fRelease (nOverrideCD?: number) — appel manuel pour release (idempotent)
function CharacterSimple:LockSkillsByTag(sTag, tOpts)
    tOpts = tOpts or {}
    local nDuration = tOpts.nDuration or 0
    local sExclude = tOpts.sExcludeSkill

    -- Helper interne : applique un CD nCD à tous les skills tagués sTag (sauf sExclude).
    -- ⚠️ N'overwrite PAS un CD existant plus long — un skill qui a 200s de CD ne doit
    -- pas être ramené à 6s par notre lock. On compare les timestamps d'expiration et on
    -- skip si l'existant est déjà plus tard que ce qu'on voudrait appliquer.
    local function ApplyToTagged(nCD)
        if not nCD or nCD <= 0 then return end
        local nNow = Server.GetTime()
        local nNewCDEnd = nNow + nCD * 1000
        for sID, oSkill in pairs(BaseSkill.GetInitialized() or {}) do
            if sID ~= sExclude then
                local tTags = oSkill:GetTags()
                if tTags and table.ArrayHasValue(tTags, sTag) then
                    local nCurrentCDEnd = self:GetCooldown(sID) or 0
                    if nNewCDEnd > nCurrentCDEnd then
                        self:SetCooldown(sID, nCD)
                    end
                end
            end
        end
    end

    -- Application immédiate du CD initial (sans raccourcir un CD existant plus long)
    ApplyToTagged(nDuration)

    -- Release closure (idempotente). nOverrideCD permet de forcer un CD au release.
    -- Comme ApplyToTagged, ne réduit pas un CD existant plus long.
    local bReleased = false
    local fRelease = function(nOverrideCD)
        if bReleased then return end
        bReleased = true
        local nReleaseCD = nOverrideCD or tOpts.nReleaseCD or 0
        ApplyToTagged(nReleaseCD)
    end

    -- Auto-release au Destroy de l'entité (si fourni)
    if tOpts.eEntity and IsValid(tOpts.eEntity) then
        tOpts.eEntity:Subscribe("Destroy", function() fRelease() end)
    end

    return fRelease
end

if Client then
    NW.Subscribe("GM::Skill::Cooldown", function(sClassName, tCooldown, bRecast)
        local eChar = LP:GetControlledCharacter()
        if not IsValid(eChar) then return end
        if type(tCooldown) ~= "table" then return end

        local tCooldowns = eChar:GetValue("tCooldowns", {})
        tCooldowns[sClassName] = tCooldown
        eChar:SetPrivateValue("tCooldowns", tCooldowns)

        if bRecast then return end
        local nNow = CurTime and CurTime() or Client.GetTime()
        local nRemaining = math.max(0, ((tonumber(tCooldown.nCD) or 0) - nNow) / 1000)
        if nRemaining <= 0 then return end

        if sClassName == "Throwable" then return end
        eChar:CreateTimer("Sound::" .. sClassName, nRemaining, 1, function()
            eChar:Sound("bruitage_jutsu_fini_de_cooldown", {nVolume = 0.3})
        end)
    end)
end

if Server then
    NW.Subscribe("GM::Skill::QuickAssignCD", function(pPlayer, sSkillID)
        local eChar = pPlayer:GetControlledCharacter()
        if not IsValid(eChar) then return end

        -- Validate skill exists
        local oBaseSkill = BaseSkill.Get(sSkillID)
        if not oBaseSkill then return end

        -- Apply 3s CD only if current CD is lower
        local nCurrentCD = eChar:GetCooldown(sSkillID)
        if nCurrentCD < Server.GetTime() + 3000 then
            eChar:SetCooldown(sSkillID, 3)
        end
    end)
end

function CharacterSimple:GetSkill(sID)
    return self:GetValue("tSkills", {})[sID]
end

function CharacterSimple:GetGrantSkill(sID, nLevel)
    return self:GetValue("tGrants", {})[sID .. "--" .. nLevel]
end

function CharacterSimple:GetMudra(sID)
    return self:GetValue("tMudras", {})[sID]
end

function CharacterSimple:SetRecast(sID, bRecast)
    local tRecasts = self:GetValue("tRecasts", {})
    tRecasts[sID] = bRecast
    self:SetPrivateValue("tRecasts", tRecasts)
end

function CharacterSimple:CanRecast(sID)
    local tRecasts = self:GetValue("tRecasts", {})
    return tRecasts[sID]
end
]=]

