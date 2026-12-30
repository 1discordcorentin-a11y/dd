-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sources/nanos_baseskill.lua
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

-- FICHIER GENERE, ne pas modifier a la main : texte de ark_ntc/nanos/baseskill.lua, lu par ARK_NTC.LireSource.
-- Un client de serveur dedie ne relit pas par file.Read un fichier recu par AddCSLuaFile : il recoit ce module.
-- Regenerer apres tout changement du source : natures_lab/outils/generer_sources_ntc.py (Labo_GMod).
return [=[
-- ───────────────────────────────────────────────────────────────
-- © Copyright Arkaïa — Tous droits réservés
-- Hébergé par Safehost — arkaia-community.com
-- Toute reproduction, distribution ou modification de ce code est
-- strictement interdite sans autorisation écrite préalable de Slayn.
-- ───────────────────────────────────────────────────────────────

local function AccessorFunc(tClass, sVarName, sName, fCallback)
	if not tClass then debug.Trace() end
	tClass["Get" .. sName] = function(self) return self[sVarName] end
	tClass["Set" .. sName] = function(self, v)
        self[sVarName] = v
        if fCallback then
            fCallback(self, v)
        end
        return self
    end
    return tClass
end

local tSkills = {}

---@class BaseSkill : BaseClass
---@overload fun(): BaseClass
---@field public sID string|nil               -- Identifiant unique de la compétence
---@field private sName string|nil            -- Nom de la compétence
---@field private sDesc string|nil            -- Description de la compétence
---@field private sRank string|nil            -- Rang de la compétence (par exemple, D, C, B, A)
---@field private tLevels table<number, {tStats: table<string, number>, sDesc: string}>
---@field private tRequirements table         -- Liste des prérequis pour utiliser la compétence
---@field private tParents table              -- Liste des parents de la compétence
---@field private nX number                   -- Position X sur une grille ou carte
---@field private nY number                   -- Position Y sur une grille ou carte
---@field private sColor Color                -- Couleur de la compétence
---
BaseSkill = BaseClass.Inherit("BaseSkill")

---comment
---@param sID string
---@return BaseSkill
function BaseSkill.Get(sID)
    return tSkills[sID]
end

function BaseSkill:GetKind()
    return self.sID
end

function BaseSkill.GetInitialized()
    return tSkills
end

-- Alias attendu par sv_skill_config_gen.lua, sh_skill.lua et le selftest. ÉTAIT
-- MANQUANT -> le générateur de config faisait `if not BaseSkill.GetAll then return`
-- -> 0 skills d'arbre enregistrés -> toute la feuille affichait "TBD" (noms/coûts/
-- rangs génériques). Restauré ici = registre complet (~130 skills) exposé.
function BaseSkill.GetAll()
    return tSkills
end

function BaseSkill:Constructor(sID)
    self.sID = sID
    self.tLevels = {}
    self.tParents = {}
    self.tRequirements = {}
    self.sColor = "#FFFFFF"
    if sID then
        tSkills[sID] = self
    end

    BaseClass.Constructor(self)
end

AccessorFunc(BaseSkill, "sName", "Name")
AccessorFunc(BaseSkill, "sDescription", "Description")
AccessorFunc(BaseSkill, "tRequirements", "Requirements")
AccessorFunc(BaseSkill, "tParents", "Parents")
AccessorFunc(BaseSkill, "tLevels", "Levels")
AccessorFunc(BaseSkill, "sRank", "Rank")
AccessorFunc(BaseSkill, "nX", "X")
AccessorFunc(BaseSkill, "nY", "Y")
AccessorFunc(BaseSkill, "sColor", "Color")
AccessorFunc(BaseSkill, "sIcon", "Icon")
AccessorFunc(BaseSkill, "bSchool", "School")
AccessorFunc(BaseSkill, "bTrainable", "Trainable")
AccessorFunc(BaseSkill, "tMudras", "Mudras")
AccessorFunc(BaseSkill, "bHidden", "Hidden")
AccessorFunc(BaseSkill, "tInstructions", "Instructions")
AccessorFunc(BaseSkill, "tModes", "Modes")
AccessorFunc(BaseSkill, "sLinkedPassif", "LinkedPassif")
AccessorFunc(BaseSkill, "tTargeting", "Targeting")

-- Tags for effect/damage categorization (SKILL, NINJUTSU, NATURE, KATON, etc.)
AccessorFunc(BaseSkill, "tTags", "Tags")

-- Lifecycle hooks for passive skills (caracteristiques, etc.)
AccessorFunc(BaseSkill, "fnOnLoad", "OnLoadHook")
AccessorFunc(BaseSkill, "fnOnUnlock", "OnUnlockHook")
AccessorFunc(BaseSkill, "fnOnLevelUp", "OnLevelUpHook")
AccessorFunc(BaseSkill, "fnOnReset", "OnResetHook")

-- Category for filtering skills (caracteristique, nature, clan, etc.)
AccessorFunc(BaseSkill, "sCategory", "Category")

-- Execute lifecycle hooks (Server-side only)
function BaseSkill:ExecuteOnLoad(eChar, nLevel)
    if self.fnOnLoad and Server then
        self.fnOnLoad(self, eChar, nLevel)
    end
end

function BaseSkill:ExecuteOnUnlock(eChar, nLevel)
    if self.fnOnUnlock and Server then
        self.fnOnUnlock(self, eChar, nLevel)
    end
end

function BaseSkill:ExecuteOnLevelUp(eChar, nOldLevel, nNewLevel)
    if self.fnOnLevelUp and Server then
        self.fnOnLevelUp(self, eChar, nOldLevel, nNewLevel)
    end
end

function BaseSkill:ExecuteOnReset(eChar, nLevel)
    if self.fnOnReset and Server then
        self.fnOnReset(self, eChar, nLevel)
    end
end

function BaseSkill:HasModes()
    return self.tModes ~= nil and #self.tModes > 0
end

function BaseSkill:GetMode(nIndex)
    if not self.tModes then return nil end
    return self.tModes[nIndex or 1]
end

function BaseSkill:SetSkill(fCallback)
    local SKILL = ClassLib.GetClassByName(self.sID) or Skill.Inherit(self.sID, ClassLib.FL.ServerAuthority)

    function SKILL:Constructor(...)
        Skill.Constructor(self, ...)
    end

    if Server then
        SKILL.UnsubscribeRemote("Execute")

        SKILL.SubscribeRemote("Execute", function(self, pPlayer, ...)
            local pOwner = self:GetOwner()

            if IsValid(pOwner) then
                local sID = self:GetClassName()

                if not self.GM_bBypass then
                    if self.GM_bAuto and pOwner.GM_nNextAuto and pOwner.GM_nNextAuto >= Server.GetTime() then
                        self:End()
                        return
                    end

                    local sCDKey = self.GM_sCDKey or sID
                    if pOwner:GetCooldown(sCDKey) > Server.GetTime() then
                        self:End()
                        return
                    end
                end
            end

            if not self:CanExecute(...) then
                self:End()
                return
            end

            self:Start()
            self:Execute(...)
        end)
    else
        SKILL.ClassUnsubscribe("Spawn")

        SKILL.ClassSubscribe("Spawn", function(self)
            if not self:CanExecute() then
                return
            end

            self:CallRemote("Execute", self:Execute())
        end)
    end

    fCallback(SKILL)

    self.oSkill = SKILL

    if not self.tLevels[1] then
        self:AddLevel(1, {
            nCD = 1,
            nChakra = 10,
            nStamina = 10,
            tStats = {},
        })
    end

    if not GM.Modules.Configuration or not GM.Modules.Configuration.tSkills then return end
    local tSkill = GM.Modules.Configuration.tSkills[self:GetKind()]
    if not tSkill then return end
    GM.Modules.Configuration.Skill:Create(tSkill)
end

---@return Skill
function BaseSkill:GetSkill()
    return self.oSkill
end

local tOperations = {
    ["ADD"] = "+",
    ["SUBTRACT"] = "-",
    ["MULTIPLY"] = "*",
    ["DIVIDE"] = "/",
    ["MODULO"] = "%",
    ["POWER"] = "^",
}

function BaseSkill:AddLevel(nLevel, tLevel)
    local nDamage = 0
    local tFunctions = {}
    for sStat, tStats in pairs(tLevel.tStats or {}) do
        -- Skip non-table values (DB stores plain numbers like "Damage": 300)
        -- and stats without tModifiers (passive skills like caracteristiques)
        if type(tStats) ~= "table" or not tStats.tModifiers then
            goto continue_stat
        end

        local sFunction = "local tArgs = {...}\nlocal pAttacker = tArgs[1]\nlocal pVictim = tArgs[2]\n\nreturn "

        for _, tOperator in ipairs(tStats.tModifiers) do
            if tOperator.sType == "OPERATOR" then
                sFunction = sFunction .. " " .. tOperations[tOperator.sOperator] .. " "
            elseif tOperator.sType == "CONSTANTE" then
                sFunction = sFunction .. tOperator.nValue
            elseif tOperator.sType == "RATIO" then
                local sEntity = tOperator.sTarget == "ATTACKER" and "pAttacker" or "pVictim"
                local sStat = tOperator.sStat
                local nType = tOperator.nType
                local nRatio = tOperator.nRatio
                if nType == "STAT_TOTAL" then
                    sFunction = sFunction .. nRatio .. " * " .. sEntity .. ":GetStatTotal(\"" .. sStat .. "\")"
                else
                    sFunction = sFunction .. nRatio .. " * " .. sEntity .. ":GetStat(\"" .. sStat .. "\")[" .. nType .. "]"
                end
            end
        end

        tFunctions[sStat] = {
            sFunction = sFunction,
            fFunction = load(sFunction, "Skill::" .. self:GetKind() .. "::" .. sStat),
        }

        ::continue_stat::
    end

    -- Ensure tStats exists
    tLevel.tStats = tLevel.tStats or {}

    for _, tStat in ipairs(self.tDefaultStats or {}) do
        if not tLevel.tStats[tStat.sID] then
            tLevel.tStats[tStat.sID] = {
                sID = tStat.sID,
                sLabel = tStat.sLabel,
                nValue = tStat.aDefault or 1,
                sDescription = tStat.sDescription or "None description",
            }
        elseif type(tLevel.tStats[tStat.sID]) == "table" and not tLevel.tStats[tStat.sID].sLabel then
            tLevel.tStats[tStat.sID].sLabel = tStat.sLabel
        end
    end

    --tLevel.tStats = tStats
    --tLevel.nTotalDamage = nDamage
    tLevel.tFunctions = tFunctions
    self.tLevels[nLevel] = tLevel
    return self
end

function BaseSkill:GetTotalDamage()
    local nLevel = 1
    return self.tLevels[nLevel].nTotalDamage
end

function BaseSkill:GetStat(sID, nDefault)
    local nLevel = 1

    -- 1. Chercher dans les stats configurées (BDD)
    local tLevelStats = self.tLevels[nLevel] and self.tLevels[nLevel].tStats
    if tLevelStats and tLevelStats[sID] then
        local xStat = tLevelStats[sID]
        -- DB may store plain numbers ("Damage": 300) or tables ({nValue = 300})
        if type(xStat) == "number" then
            return xStat
        end
        return xStat.nValue
    end

    -- 2. Fallback sur les defaults enregistrés
    for _, tStat in ipairs(self.tDefaultStats or {}) do
        if tStat.sID == sID then
            return tStat.aDefault
        end
    end

    -- 3. Fallback sur le paramètre
    return nDefault
end

function BaseSkill:AddRequirement(tRequirement)
    self.tRequirements[#self.tRequirements + 1] = tRequirement
    return self
end

function BaseSkill:SetStats(tStats)
    self.tDefaultStats = tStats
    return self
end

-- Déclarer les stats configurables pour ce skill (API structurée)
-- Supporte deux formats:
-- Array:  {{sID = "Damage", sLabel = "...", aDefault = 10}}
-- Dict:   {Damage = {sLabel = "...", aDefault = 10}}
function BaseSkill:RegisterStats(tStats)
    self.tDefaultStats = {}

    for xKey, tStat in pairs(tStats) do
        if type(xKey) == "string" then
            -- Format dictionnaire: Damage = {sLabel = "...", aDefault = 10}
            table.insert(self.tDefaultStats, {
                sID = xKey,
                sLabel = tStat.sLabel or xKey,
                sDescription = tStat.sDescription or "",
                aDefault = tStat.aDefault or 0,
            })
        else
            -- Format array: {sID = "Damage", sLabel = "...", aDefault = 10}
            table.insert(self.tDefaultStats, {
                sID = tStat.sID,
                sLabel = tStat.sLabel or tStat.sID,
                sDescription = tStat.sDescription or "",
                aDefault = tStat.aDefault or 0,
            })
        end
    end

    return self
end

function BaseSkill:Execute()

end

function BaseSkill:CanExecute()

end

-- Rank weight for comparison (D < C < B < A < S < S+)
local tRankWeight = { D = 0, C = 1, B = 2, A = 3, S = 4, ["S+"] = 5 }

-- Limites de rang par arbre. `tTreeRankLimits[sTreeKind][sRank] = nMax` signifie
-- que le joueur ne peut avoir que `nMax` skills de ce rang débloqués (nLevel > 0)
-- simultanément dans cet arbre. Auto-injecte un requirement EXCLUSIVE_TREE_RANK au
-- niveau 1 des skills concernés. Reset d'arbre relâche les compteurs (nLevel=0).
-- Étendre cette table pour ajouter d'autres arbres / rangs.
BaseSkill.tTreeRankLimits = {
    Katon  = { S = 1 },
    Suiton = { S = 1 },
    Doton  = { S = 1 },
    Raiton = { S = 1 },
    Futon  = { S = 1 },
}

-- Limites de rang **cross-tree** : pool partagé entre plusieurs arbres. Chaque entrée
-- = `{tTrees = {...}, sRank = "S+", nMax = 1}` signifie "max nMax skills de rang sRank
-- débloqués TOTAL entre tous les trees listés". Auto-injecte un requirement
-- EXCLUSIVE_TREE_RANK avec param tTrees. Le reset de n'importe quel arbre du pool
-- relâche le compteur global.
BaseSkill.tCrossTreeRankLimits = {
    -- Rang S+ : 1 seul entre toutes les natures de chakra (Kage privilege)
    { tTrees = { "Katon", "Suiton", "Doton", "Raiton", "Futon" }, sRank = "S+", nMax = 1 },
}

---Retourne tous les BaseSkill du même tree (ou des trees listés) que self, ayant le
---rang sRank, autres que self. Si tTrees est nil ou vide → scan self.oTree uniquement.
---Si tTrees fourni → scan l'union des trees résolvables via Tree.Get.
---@param sRank string
---@param tTrees table|nil
---@return BaseSkill[]
function BaseSkill:GetTreeRankSiblings(sRank, tTrees)
    local tResult = {}
    local tTargetTrees = {}
    if tTrees and #tTrees > 0 then
        for _, sTreeID in ipairs(tTrees) do
            local oTree = Tree.Get(sTreeID)
            if oTree then table.insert(tTargetTrees, oTree) end
        end
    elseif self.oTree then
        table.insert(tTargetTrees, self.oTree)
    end

    for _, oTree in ipairs(tTargetTrees) do
        for _, oOther in ipairs(oTree:GetSkills()) do
            if oOther.sID ~= self.sID and oOther:GetRank() == sRank then
                table.insert(tResult, oOther)
            end
        end
    end
    return tResult
end

---Compte combien de skills du/des tree(s) cible(s), du rang sRank et différents de
---self, sont déjà débloqués (nLevel > 0) chez eChar. Utilisé par le checker pour gate
---l'unlock et par la popup pour adapter le warning. Si tTrees fourni → pool cross-tree.
---@param eChar CharacterSimple
---@param sRank string
---@param tTrees table|nil
---@return number
function BaseSkill:CountTreeRankUnlockedSiblings(eChar, sRank, tTrees)
    if not eChar then return 0 end
    local tSkills = eChar:GetValue("tSkills") or {}
    local nCount = 0
    for _, oOther in ipairs(self:GetTreeRankSiblings(sRank, tTrees)) do
        local tHas = tSkills[oOther.sID]
        if tHas and (tHas.nLevel or 0) > 0 then
            nCount = nCount + 1
        end
    end
    return nCount
end

BaseSkill.tChecks = {
    ["HAVE_SKILL"] = function(eChar, sKind, nLevel, tRequirement)
        local tSkill = eChar:GetSkill(tRequirement.sSkill)
        return (tSkill and tSkill.nLevel) and tSkill.nLevel >= tRequirement.nLevel
    end,
    ["POINT"] = function(eChar, sKind, nLevel, tRequirement)
        return eChar:GetValue("nSkillPoint", 0) >= tRequirement.nPoint
    end,
    ["LEVEL"] = function(eChar, sKind, nLevel, tRequirement)
        return eChar:GetLevel() >= tRequirement.nLevel
    end,
    ["TRAME"] = function(eChar, sKind, nLevel)
        return eChar:GetGrantSkill(sKind, nLevel) ~= nil
    end,
    ["SCHOOL"] = function(eChar, sKind, nLevel, tRequirement)
        -- Vérifier si la technique a été apprise via mudra (bLearned = true)
        local tMudraData = eChar:GetMudra(sKind)
        return tMudraData and tMudraData.bLearned == true
    end,
    ["XP"] = function(eChar, sKind, nLevel, tRequirement)
        -- Vérifier si la compétence a assez d'XP pour passer au niveau supérieur
        local tSkill = eChar:GetSkill(sKind)
        if not tSkill then return false end

        local nCurrentXP = tSkill.nXP or 0
        local nRequiredXP = tRequirement.nXP or 0

        return nCurrentXP >= nRequiredXP
    end,
    ["HAVE_TENKETSU"] = function(eChar, sKind, nLevel, tRequirement)
        local nTenketsu = eChar:GetValue("nTenketsu", 0)
        return nTenketsu >= (tRequirement.nTenketsu or 0)
    end,
    ["HAVE_SKILL_ANY"] = function(eChar, sKind, nLevel, tRequirement)
        -- Il faut au moins UN des skills parents
        for _, sSkill in ipairs(tRequirement.tSkills) do
            local tSkill = eChar:GetSkill(sSkill)
            if tSkill and tSkill.nLevel and tSkill.nLevel >= tRequirement.nLevel then
                return true
            end
        end
        return false
    end,
    ["RANK"] = function(eChar, sKind, nLevel, tRequirement)
        local tRankData = eChar:GetRankData()
        if not tRankData then return false end

        -- Compare by nPosition (exact hierarchy) instead of sRank letter (too coarse)
        local nPlayerPosition = tRankData.nPosition or 0

        -- Find the minimum nPosition among all ranks with this sRank letter.
        -- Sentinel = nil (PAS 0) : un grade réel PEUT être en nPosition 0 (genin,
        -- lettre "E"). Avec 0 comme sentinel, l'ordre arbitraire de pairs() pouvait
        -- laisser nRequiredPosition à une valeur > 0 pour une lettre existant en
        -- position 0 -> genin bloqué de ses propres skills E. nil distingue
        -- "aucun grade avec cette lettre" (-> fallback) de "grade en position 0".
        local sRequiredRank = tRequirement.sRank
        local nRequiredPosition = nil
        local tRanks = GM.Modules.Configuration and GM.Modules.Configuration.tRanks
        if tRanks then
            for _, tRank in pairs(tRanks) do
                if tRank.sRank == sRequiredRank then
                    if nRequiredPosition == nil or tRank.nPosition < nRequiredPosition then
                        nRequiredPosition = tRank.nPosition
                    end
                end
            end
        end

        -- Fallback comparaison par lettre si aucun grade ne porte cette lettre
        -- (ex. rang "B"/"A" : l'échelle GMod n'a pas de grade B/A -> on compare le
        -- poids de lettre : jonin "S" >= "B" OK, tokubetsu "C" < "B" bloqué).
        if nRequiredPosition == nil then
            local sPlayerRank = tRankData.sRank
            if sPlayerRank and not tRankWeight[sPlayerRank] then
                sPlayerRank = string.upper(sPlayerRank)
            end
            return (tRankWeight[sPlayerRank] or 0) >= (tRankWeight[sRequiredRank] or 0)
        end

        return nPlayerPosition >= nRequiredPosition
    end,
    ["MINIMUM_RANK"] = function(eChar, sKind, nLevel, tRequirement)
        local tRankData = eChar:GetRankData()
        if not tRankData then return false end

        local nPlayerPosition = tRankData.nPosition or 0
        local tRanks = GM.Modules.Configuration and GM.Modules.Configuration.tRanks
        local tRequired = tRanks and tRanks[tRequirement.sRankKind]
        if not tRequired then return false end

        return nPlayerPosition >= (tRequired.nPosition or 0)
    end,
    ["BIBLIO"] = function(eChar, sKind, nLevel, tRequirement)
        local tLibraryScrolls = eChar:GetValue("tLibraryScrolls", {})
        return tLibraryScrolls[sKind] == true
    end,
    ["HAVE_NATURE"] = function(eChar, sKind, nLevel, tRequirement)
        return eChar:HasNature(tRequirement.sNature)
    end,
    ["HAVE_SPECIALISATION"] = function(eChar, sKind, nLevel, tRequirement)
        local sSpec = eChar:GetValue("sSpecialisation")
        if tRequirement.sSpecialisation then
            -- Comparaison case-insensitive : les sID de spec sont stockés en
            -- lowercase ("ravageur") mais les tags skill sont capitalisés
            -- ("Ravageur") — on normalise pour éviter les faux négatifs.
            return sSpec and sSpec:lower() == tRequirement.sSpecialisation:lower()
        end
        return sSpec ~= nil and sSpec ~= ""
    end,
    ["HAVE_CLAN"] = function(eChar, sKind, nLevel, tRequirement)
        -- Accepte sClan (string) OU tClans (liste) pour permettre une whitelist de clans.
        local sPlayerClan = eChar:GetValue("sClan")
        if not sPlayerClan or sPlayerClan == "" then return false end
        if tRequirement.tClans then
            for _, sClan in ipairs(tRequirement.tClans) do
                if sClan == sPlayerClan then return true end
            end
            return false
        end
        if tRequirement.sClan then
            return sPlayerClan == tRequirement.sClan
        end
        return true
    end,
    -- Limite N skills de rang R par arbre OU pool cross-tree (R = req.sRank, N = req.nMax,
    -- tTrees optionnel = pool). Auto-injecté par ParseRequirements selon
    -- BaseSkill.tTreeRankLimits (per-tree) ou BaseSkill.tCrossTreeRankLimits (cross-tree).
    -- Si tRequirement.tTrees présent → scan l'union de ces trees ; sinon → tree de self.
    -- Bypass si self déjà débloqué (relevel autorisé). Reset d'arbre relâche le compteur.
    ["EXCLUSIVE_TREE_RANK"] = function(eChar, sKind, nLevel, tRequirement)
        local oSkill = BaseSkill.Get(sKind)
        if not oSkill then return true end
        local sRank = tRequirement.sRank or "S"
        local nMax = tRequirement.nMax or 1

        -- Si self est déjà débloqué (relevel ≥ 2), on ne le re-bloque pas.
        local tSkills = eChar:GetValue("tSkills") or {}
        local tSelfHas = tSkills[sKind]
        if tSelfHas and (tSelfHas.nLevel or 0) > 0 then return true end

        -- Compte les autres siblings du même rang déjà débloqués → fail si seuil atteint.
        local nUnlocked = oSkill:CountTreeRankUnlockedSiblings(eChar, sRank, tRequirement.tTrees)
        return nUnlocked < nMax
    end,
}

BaseSkill.tTranslates = {
    ["HAVE_SKILL"] = function(tRequirement)
        return "Avoir le skill '" .. tRequirement.sSkill .. "' au niveau " .. tRequirement.nLevel
    end,
    ["HAVE_SKILL_ANY"] = function(tRequirement)
        local tNames = {}
        for _, sSkill in ipairs(tRequirement.tSkills) do
            table.insert(tNames, "'" .. sSkill .. "'")
        end
        return "Avoir l'un des skills: " .. table.concat(tNames, " ou ") .. " au niveau " .. tRequirement.nLevel
    end,
    ["POINT"] = function(tRequirement)
        return "Avoir au moins " .. tRequirement.nPoint .. " points de compétence"
    end,
    ["LEVEL"] = function(tRequirement)
        return "Avoir au moins le niveau " .. tRequirement.nLevel
    end,
    ["TRAME"] = function()
        return "Avoir la trame débloquée"
    end,
    ["SCHOOL"] = function()
        return "Apprendre la compétence à l'école (via mudras)"
    end,
    ["XP"] = function(tRequirement)
        return "Avoir au moins " .. (tRequirement.nXP or 0) .. " XP"
    end,
    ["HAVE_TENKETSU"] = function(tRequirement)
        local n = tRequirement.nTenketsu or 0
        return n == 1 and "1 point de Tenketsu" or n .. " points de Tenketsu"
    end,
    ["RANK"] = function(tRequirement)
        -- Find the rank with the LOWEST nPosition for this letter (= minimum grade)
        local sRequired = tRequirement.sRank or "D"
        local tRanks = GM.Modules.Configuration and GM.Modules.Configuration.tRanks or {}
        local sLabel = nil
        local nMinPosition = math.huge
        for _, tRank in pairs(tRanks) do
            if tRank.sRank == sRequired and (tRank.nPosition or 0) < nMinPosition then
                nMinPosition = tRank.nPosition or 0
                sLabel = "Être au minimum " .. (tRank.sName or tRank.sKind)
            end
        end
        return sLabel or ("Rang " .. sRequired .. " requis")
    end,
    ["MINIMUM_RANK"] = function(tRequirement)
        local tRanks = GM.Modules.Configuration and GM.Modules.Configuration.tRanks or {}
        local tRank = tRanks[tRequirement.sRankKind]
        if tRank then
            return "Être au minimum " .. (tRank.sName or tRank.sKind)
        end
        return "Grade " .. (tRequirement.sRankKind or "?") .. " requis"
    end,
    ["BIBLIO"] = function()
        return "Doit être apprise à la bibliothèque"
    end,
    ["HAVE_NATURE"] = function(tRequirement)
        return "Affinité " .. (tRequirement.sNature or "élémentaire")
    end,
    ["HAVE_SPECIALISATION"] = function(tRequirement)
        return "Spécialisation " .. (tRequirement.sSpecialisation or "requise")
    end,
    ["HAVE_CLAN"] = function(tRequirement)
        if tRequirement.tClans and #tRequirement.tClans > 0 then
            return "Clan " .. table.concat(tRequirement.tClans, " ou ") .. " requis"
        end
        return "Clan " .. (tRequirement.sClan or "requis") .. " requis"
    end,
    ["EXCLUSIVE_TREE_RANK"] = function(tRequirement)
        local sRank = tRequirement.sRank or "S"
        local nMax = tRequirement.nMax or 1
        local sScope = (tRequirement.tTrees and #tRequirement.tTrees > 1)
            and "entre toutes les natures de chakra"
            or "par arbre"
        if nMax == 1 then
            return "Maximum 1 rang " .. sRank .. " débloqué " .. sScope
        end
        return "Maximum " .. nMax .. " rangs " .. sRank .. " débloqués " .. sScope
    end,
}

function BaseSkill:ParseRequirements()
    local tDefaultRequirements = self.tRequirements or {}

    for _, tLevel in ipairs(self.tLevels) do
        local tRequirements = {}

        if _ == 1 then
            for _, tRequirement in ipairs(tDefaultRequirements) do
                table.insert(tRequirements, tRequirement)
            end

            if self:GetParents() and #self:GetParents() > 0 then
                if #self:GetParents() == 1 then
                    -- Un seul parent: requirement classique
                    table.insert(tRequirements, {
                        sType = "HAVE_SKILL",
                        sSkill = self:GetParents()[1],
                        nLevel = 1,
                    })
                else
                    -- Plusieurs parents: il faut l'un OU l'autre
                    -- Copy table to avoid shared reference (nanos network detects it as recursive)
                    local tParentsCopy = {}
                    for _, v in ipairs(self:GetParents()) do
                        tParentsCopy[#tParentsCopy + 1] = v
                    end
                    table.insert(tRequirements, {
                        sType = "HAVE_SKILL_ANY",
                        tSkills = tParentsCopy,
                        nLevel = 1,
                    })
                end
            end
        else
            table.insert(tRequirements, {
                sType = "HAVE_SKILL",
                sSkill = self:GetKind(),
                nLevel = _ - 1,
            })
        end

        if tLevel.nPoint and tLevel.nPoint > 0 then
            table.insert(tRequirements, {
                sType = "POINT",
                nPoint = tLevel.nPoint
            })
        end

        if tLevel.nTenketsu and tLevel.nTenketsu > 0 then
            table.insert(tRequirements, {
                sType = "HAVE_TENKETSU",
                nTenketsu = tLevel.nTenketsu
            })
        end

        if tLevel.nLevel and tLevel.nLevel > 0 then
            table.insert(tRequirements, {
                sType = "LEVEL",
                nLevel = tLevel.nLevel
            })
        end

        if tLevel.bTrame then
            table.insert(tRequirements, {
                sType = "TRAME",
            })
        end

        -- Rank requirement: le joueur doit avoir un grade suffisant
        -- Skip if this level has a specific sMinimumRank (it takes priority)
        if _ == 1 and self:GetRank() and tRankWeight[self:GetRank()] and not tLevel.sMinimumRank then
            -- Find the rank with the LOWEST nPosition for this letter (= minimum grade)
            local sRankLabel = "Rang " .. self:GetRank() .. " requis"
            local tRanks = GM.Modules.Configuration and GM.Modules.Configuration.tRanks
            if tRanks then
                local nMinPosition = math.huge
                for _, tRank in pairs(tRanks) do
                    if tRank.sRank == self:GetRank() and (tRank.nPosition or 0) < nMinPosition then
                        nMinPosition = tRank.nPosition or 0
                        sRankLabel = "Être au minimum " .. (tRank.sName or tRank.sKind)
                    end
                end
            end
            table.insert(tRequirements, {
                sType = "RANK",
                sRank = self:GetRank(),
                sLabel = sRankLabel,
            })
        end

        -- Minimum rank per level (uses rank kind like "chunin", not letter)
        if tLevel.sMinimumRank then
            local sRankLabel = tLevel.sMinimumRank
            local tRanks = GM.Modules.Configuration and GM.Modules.Configuration.tRanks
            if tRanks and tRanks[tLevel.sMinimumRank] then
                sRankLabel = tRanks[tLevel.sMinimumRank].sName or tLevel.sMinimumRank
            end
            table.insert(tRequirements, {
                sType = "MINIMUM_RANK",
                sRankKind = tLevel.sMinimumRank,
                sLabel = "Être au minimum " .. sRankLabel,
            })
        end

        -- Si c'est une compétence d'école, ajouter le prérequis SCHOOL
        if self:GetSchool() and _ == 1 then
            table.insert(tRequirements, {
                sType = "SCHOOL",
            })
        end

        -- Skills nature rang B/A : doivent passer par la bibliothèque
        if _ == 1 then
            local tTags = self:GetTags()
            if tTags and table.ArrayHasValue(tTags, "NATURE") then
                local sRank = self:GetRank()
                if sRank == "B" or sRank == "A" then
                    table.insert(tRequirements, { sType = "BIBLIO" })
                end
            end
        end

        -- Skills nature : doivent avoir la nature correspondante
        if _ == 1 then
            local tTags = self:GetTags()
            if tTags and table.ArrayHasValue(tTags, "NATURE") then
                local tNatureNames = { "Katon", "Suiton", "Doton", "Futon", "Raiton" }
                for _, sNature in ipairs(tNatureNames) do
                    if table.ArrayHasValue(tTags, sNature:upper()) then
                        table.insert(tRequirements, { sType = "HAVE_NATURE", sNature = sNature })
                        break
                    end
                end
            end
        end

        -- Skills appartenant à un arbre listé dans tTreeRankLimits avec un cap sur
        -- leur rang : auto-injecte le requirement EXCLUSIVE_TREE_RANK. Générique —
        -- pas limité aux natures, n'importe quel tree peut configurer ses limites.
        if _ == 1 and self.oTree then
            local tLimits = BaseSkill.tTreeRankLimits[self.oTree:GetKind()]
            if tLimits then
                local sRank = self:GetRank()
                local nMax = tLimits[sRank]
                if nMax then
                    table.insert(tRequirements, {
                        sType = "EXCLUSIVE_TREE_RANK",
                        sRank = sRank,
                        nMax = nMax,
                    })
                end
            end
        end

        -- Limites cross-tree (pool partagé entre plusieurs arbres) : si self appartient
        -- à un des trees listés ET son rang matche celui du pool, auto-injecte le
        -- requirement EXCLUSIVE_TREE_RANK avec param tTrees. Le checker scannera
        -- alors les siblings sur l'union des trees du pool, pas seulement self.oTree.
        if _ == 1 and self.oTree then
            local sTreeKind = self.oTree:GetKind()
            local sRank = self:GetRank()
            for _, tEntry in ipairs(BaseSkill.tCrossTreeRankLimits or {}) do
                if tEntry.sRank == sRank and table.ArrayHasValue(tEntry.tTrees, sTreeKind) then
                    -- Deep-copy de tTrees pour éviter de partager la ref de la config
                    local tTreesCopy = {}
                    for i, v in ipairs(tEntry.tTrees) do tTreesCopy[i] = v end
                    table.insert(tRequirements, {
                        sType = "EXCLUSIVE_TREE_RANK",
                        sRank = sRank,
                        nMax = tEntry.nMax,
                        tTrees = tTreesCopy,
                    })
                end
            end
        end

        -- Skills spécialisation : doivent avoir la spécialisation correspondante
        if _ == 1 then
            local tTags = self:GetTags()
            if tTags and table.ArrayHasValue(tTags, "SPECIALISATION") then
                local tSpecNames = { "Guerisseur", "Ravageur", "Rempart", "Traqueur" }
                for _, sSpec in ipairs(tSpecNames) do
                    if table.ArrayHasValue(tTags, sSpec:upper()) then
                        table.insert(tRequirements, { sType = "HAVE_SPECIALISATION", sSpecialisation = sSpec })
                        break
                    end
                end
            end
        end

        -- Ajouter le requirement XP pour les niveaux > 1 (seulement si trainable)
        -- Skip pour les spécialisations et les skills de clan (pas d'entraînement XP)
        local tTags = self:GetTags()
        local bIsSpecialisation = tTags and table.ArrayHasValue(tTags, "SPECIALISATION")
        local bIsClan = tTags and table.ArrayHasValue(tTags, "CLAN")
        if _ > 1 and self:GetTrainable() and not bIsSpecialisation and not bIsClan then
            -- Paliers XP par rang de compétence et par niveau
            local tXPByRank = {
                ["D"]  = { [2] = 500,  [3] = 1000 },
                ["C"]  = { [2] = 650,  [3] = 1250 },
                ["B"]  = { [2] = 800,  [3] = 1500 },
                ["A"]  = { [2] = 1000, [3] = 1800 },
                ["S"]  = { [2] = 1500, [3] = 2300 },
                ["S+"] = { [2] = 2000, [3] = 3000 },
            }

            local sSkillRank = self:GetRank()
            local tRankXP = sSkillRank and tXPByRank[sSkillRank]

            -- Utiliser nRequiredXP s'il est défini, sinon le palier par rang, sinon fallback
            local nRequiredXP = tLevel.nRequiredXP or (tRankXP and tRankXP[_]) or (_ * 2000)

            if nRequiredXP > 0 then
                table.insert(tRequirements, {
                    sType = "XP",
                    nXP = nRequiredXP,
                })
            end
        end

        tLevel.tRequirements = tRequirements
    end
end

function BaseSkill:Parse()
    local tParsed = {
        sID = self.sID,
        sName = self:GetName(),
        sIcon = self:GetIcon(),
        sDesc = self:GetDesc(),
        sRank = self:GetRank(),
        nX = self:GetX(),
        nY = self:GetY(),
        tLevels = {},
        tRequirements = {},
        tParents = self:GetParents(),
        sColor = self:GetColor(),
        sTree = self.oTree and self.oTree:GetKind() or nil,
    }


    for nLevel, tLevel in pairs(self:GetLevels()) do
        tParsed.tLevels[nLevel] = {
            tStats = tLevel.tStats,
            sDesc = tLevel.sDesc,
            nCD = tLevel.nCD,
            nChakra = tLevel.nChakra,
            nStamina = tLevel.nStamina,
        }
    end

    for _, tRequirement in ipairs(self:GetRequirements()) do
        table.insert(tParsed.tRequirements, {
            sName = tRequirement.sName,
        })
    end

    return tParsed
end

function BaseSkill:GetLevel(nLevel)
    return self.tLevels[nLevel]
end]=]

