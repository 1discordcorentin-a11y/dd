-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/sh_katon_burn_amp.lua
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

if SERVER then
    CreateConVar(
        "ark_katon_burn_multiplier",
        "1.0",
        FCVAR_PROTECTED + FCVAR_ARCHIVE,
        "Multiplicateur global des dégâts par tick (DoT) Katon.",
        0.1, 5.0
    )
    CreateConVar(
        "ark_katon_burn_duration_mul",
        "1.0",
        FCVAR_PROTECTED + FCVAR_ARCHIVE,
        "Multiplicateur global de la durée des brûlures Katon.",
        0.1, 5.0
    )
    CreateConVar(
        "ark_katon_burn_tick_interval",
        "0",
        FCVAR_PROTECTED + FCVAR_ARCHIVE,
        "Override global du tick rate (s) des brûlures Katon. 0 = utilise la valeur de la config du jutsu.",
        0, 10
    )
end

function ARK_KatonBurnMul()
    if not SERVER then return 1 end
    local cv = GetConVar("ark_katon_burn_multiplier")
    return cv and math.Clamp(cv:GetFloat(), 0.1, 5.0) or 1
end

--- Multiplicateur de durée.
function ARK_KatonBurnDurationMul()
    if not SERVER then return 1 end
    local cv = GetConVar("ark_katon_burn_duration_mul")
    return cv and math.Clamp(cv:GetFloat(), 0.1, 5.0) or 1
end

--- Tick rate effectif : si le ConVar est > 0 il s'applique globalement, sinon on garde la valeur du jutsu.
--- @param base number  valeur issue de la config du jutsu
function ARK_KatonBurnTickInterval(base)
    if not SERVER then return base end
    local cv = GetConVar("ark_katon_burn_tick_interval")
    local override = cv and cv:GetFloat() or 0
    if override > 0 then return override end
    return math.max(0.1, tonumber(base) or 1)
end

--- Construit le burnData prêt à passer à ARK_ApplyBurn.
--- Applique automatiquement les trois multiplicateurs globaux.
--- @param baseDuration    number   durée de base (config jutsu)
--- @param baseTickRate    number   tick rate de base (config jutsu)
--- @param baseDmgPerTick  number   dégâts de base par tick (config jutsu)
--- @param jutsuID         string   identifiant du jutsu (ex. "katon_boule_feu")
--- @param extraMul        number?  multiplicateur supplémentaire (soleil, charge…), défaut 1
function ARK_MakeKatonBurnData(baseDuration, baseTickRate, baseDmgPerTick, jutsuID, extraMul)
    extraMul = extraMul or 1
    return {
        duration      = (tonumber(baseDuration) or 1) * ARK_KatonBurnDurationMul(),
        tick_rate     = ARK_KatonBurnTickInterval(baseTickRate),
        damage_per_tick = math.max(1, math.floor(
            (tonumber(baseDmgPerTick) or 1) * ARK_KatonBurnMul() * extraMul
        )),
        jutsu_id = jutsuID,
    }
end

