-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_nature_affinity.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ARK_NATURE — affinité élémentaire d'un jutsu (gemmes de nature).
--
-- Répond à une seule question : « ce coup est-il de nature Katon / Suiton /
-- Doton / Raiton / Futon ? ». Deux sources, dans cet ordre :
--
--   1. Override panel d'équilibrage : ARK_EQ.Values["<jutsuID>_gem_nature"]
--      Valeurs : "(auto)" (défaut), "(aucune)", ou un nom de nature.
--      Rattachement manuel, sans redémarrage, et il prime sur tout le reste.
--   2. Nature DÉCLARÉE en config : le champ `nature = "Suiton"` d'une entrée de
--      SUB_JUTSU_TREE, d'un arbre de Kekkei Genkai ou d'un arbre de clan.
--      Sans elle, une technique élémentaire vivant hors des 5 arbres de nature
--      n'avait aucune nature du tout : le Maelström Aquatique, seule technique
--      Suiton de rang X, ne recevait donc jamais le bonus de la gemme Suiton.
--   3. Auto : appartenance à JUTSU_SKILL_TREES[<nature>], qui couvre d'office
--      les 5 arbres de jutsus de nature.
--
-- Le résultat est mis en cache par jutsuID (le chemin est appelé 2x par coup
-- dans CombatDamage:Apply, en war c'est un hot path). Le cache est vidé quand
-- le panel change une valeur.
--
-- Aucune NWVar, aucun net message : tout est résolu serveur au moment du coup,
-- et l'UI d'inventaire lit ARK_EQ.Values déjà synchronisé.
-- ───────────────────────────────────────────────────────────────

ARK_NATURE = ARK_NATURE or {}

ARK_NATURE.LIST = { "Katon", "Suiton", "Doton", "Raiton", "Futon" }

-- Suffixe des clés de stats d'équipement : NATURE_DMG_<SFX> / NATURE_RES_<SFX>
ARK_NATURE.STAT_SUFFIX = {
    Katon  = "KATON",
    Suiton = "SUITON",
    Doton  = "DOTON",
    Raiton = "RAITON",
    Futon  = "FUTON",
}

ARK_NATURE.EQ_FIELD = "gem_nature"
ARK_NATURE.OPT_AUTO = "(auto)"
ARK_NATURE.OPT_NONE = "(aucune)"

-- Fenêtre du fallback « dernier jutsu lancé », alignée sur celle du reroute de
-- damage_type dans CombatDamage:Apply (projectiles lents, DoT/AoE différés).
ARK_NATURE.LAST_CAST_WINDOW = 10

local _cache = {}   -- jutsuID -> nature (string) | false (aucune)

function ARK_NATURE.InvalidateCache()
    _cache = {}
end

--- Nature écrite noir sur blanc dans la config de la technique.
-- Cherche le champ `nature` là où vivent les techniques hors arbres de nature.
-- Une valeur inconnue est ignorée : seule une des cinq natures compte.
local function ResolveFromConfig(jutsuID)
    local function lire(entry)
        if not istable(entry) then return nil end
        local n = entry.nature
        if isstring(n) and ARK_NATURE.STAT_SUFFIX[n] then return n end
        return nil
    end

    local subs = _G.SUB_JUTSU_TREE
    if istable(subs) then
        local n = lire(subs[jutsuID])
        if n then return n end
    end

    local kg = _G.ARK_KEKKEI_GENKAI_TREES
    if istable(kg) then
        for _, tree in pairs(kg) do
            if istable(tree) then
                local n = lire(tree[jutsuID])
                if n then return n end
            end
        end
    end

    local clans = _G.ARK_CLANS
    if istable(clans) then
        for _, clan in pairs(clans) do
            if istable(clan) and istable(clan.jutsu_tree) then
                local n = lire(clan.jutsu_tree[jutsuID])
                if n then return n end
            end
        end
    end

    return nil
end

local function ResolveFromTrees(jutsuID)
    local trees = _G.JUTSU_SKILL_TREES
    if not istable(trees) then return nil end

    local list = ARK_NATURE.LIST
    for i = 1, #list do
        local tree = trees[list[i]]
        if istable(tree) and tree[jutsuID] ~= nil then return list[i] end
    end
    return nil
end

--- Les arbres sont-ils reellement peuplés ?
-- JUTSU_SKILL_TREES existe comme table vide bien avant d'etre remplie : se fier
-- a istable() suffirait a mettre en cache un « aucune nature » definitif.
local function TreesReady()
    local trees = _G.JUTSU_SKILL_TREES
    if not istable(trees) then return false end

    local list = ARK_NATURE.LIST
    for i = 1, #list do
        local tree = trees[list[i]]
        if istable(tree) and next(tree) ~= nil then return true end
    end
    return false
end

--- Nature d'un jutsu, ou nil.
-- @param jutsuID string
-- @return string|nil  "Katon" | "Suiton" | "Doton" | "Raiton" | "Futon" | nil
function ARK_NATURE.Resolve(jutsuID)
    if not isstring(jutsuID) or jutsuID == "" then return nil end

    local hit = _cache[jutsuID]
    if hit ~= nil then
        return hit or nil
    end

    local nature
    local override = ARK_EQ and ARK_EQ.Values
        and ARK_EQ.Values[jutsuID .. "_" .. ARK_NATURE.EQ_FIELD]

    if isstring(override) and override ~= "" and override ~= ARK_NATURE.OPT_AUTO then
        -- "(aucune)" ou valeur inconnue -> pas de nature (nature reste nil).
        if ARK_NATURE.STAT_SUFFIX[override] then
            nature = override
        end
    else
        nature = ResolveFromConfig(jutsuID) or ResolveFromTrees(jutsuID)
    end

    -- Un résultat positif est toujours sûr. Un "aucune nature" ne l'est que si
    -- les arbres sont réellement peuplés — sinon on figerait pour toute la map
    -- une réponse calculée trop tôt.
    if nature or TreesReady() then
        _cache[jutsuID] = nature or false
    end

    return nature
end

--- Nature du coup en cours de résolution dans CombatDamage:Apply.
-- @param attacker Entity
-- @param dmgType  string
-- @param dmgOpts  table|nil
-- @return string|nil
function ARK_NATURE.ResolveForHit(attacker, dmgType, dmgOpts)
    local jid = istable(dmgOpts) and dmgOpts.jutsu_id or nil

    if not jid and dmgType == "jutsu" and IsValid(attacker) and attacker:IsPlayer()
        and attacker.Ark_LastCastJutsu
        and (CurTime() - (attacker.Ark_LastCastTime or 0)) <= ARK_NATURE.LAST_CAST_WINDOW then
        jid = attacker.Ark_LastCastJutsu
    end

    return ARK_NATURE.Resolve(jid)
end

--- Bonus de dégâts sortants du joueur pour une nature donnée, en %.
function ARK_NATURE.GetDamageBonusPct(ply, nature)
    if not nature or not IsValid(ply) then return 0 end
    local t = ply.Ark_EquipNatureDmgPct
    return (t and t[nature]) or 0
end

--- Résistance du joueur à une nature donnée, en % (négatif = vulnérabilité).
function ARK_NATURE.GetResistPct(ply, nature)
    if not nature or not IsValid(ply) then return 0 end
    local t = ply.Ark_EquipNatureResPct
    return (t and t[nature]) or 0
end

if SERVER then
    local FIELD_SUFFIX = "_" .. ARK_NATURE.EQ_FIELD

    hook.Add("ARK_EQ_ServerValueChanged", "ARK_NATURE_InvalidateCache", function(key)
        if key == nil or (isstring(key) and string.sub(key, -#FIELD_SUFFIX) == FIELD_SUFFIX) then
            ARK_NATURE.InvalidateCache()
        end
    end)

    hook.Add("ARK_EQ_Refreshed", "ARK_NATURE_InvalidateCache", function()
        ARK_NATURE.InvalidateCache()
    end)

    -- Le SEUL signal reellement emis quand le panel change (les deux hooks
    -- ci-dessus dependent de fonctions sans appelant automatique). Sans lui,
    -- un rattachement de nature fait au panel restait inerte jusqu'au
    -- changement de map : le cache gardait le "aucune nature" du premier coup.
    hook.Add("ARK_BalanceReloaded", "ARK_NATURE_InvalidateCacheReload", function()
        ARK_NATURE.InvalidateCache()
    end)

    -- Sans cette trace, un fichier non deploye rend les gemmes totalement
    -- silencieuses : aucun bonus, aucun malus, aucune erreur.
    print("[ARKAIA] ARK_NATURE charge — " .. #ARK_NATURE.LIST
        .. " natures, diagnostic : ark_gemme_debug")
end

