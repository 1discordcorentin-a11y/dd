-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/sh_anim.lua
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

ARK_ANIM = ARK_ANIM or {}

if SERVER then
    AddCSLuaFile("ark_anims/sh_sequences.lua")
    AddCSLuaFile("ark_anims/cl_fondu.lua")
end
ARK_ANIM.Sequences = include("ark_anims/sh_sequences.lua")

-- Moteur de fondus des gestes (ark_anims/cl_fondu.lua). Killswitch de SESSION :
-- creee des deux cotes (repliquee), sans FCVAR_ARCHIVE — une valeur archivee
-- survivrait au redemarrage et masquerait le defaut du code (lecon de
-- ark_loco_engine_blend et ark_anim_seqcache, sv_anim.lua).
CreateConVar("ark_anim_fondu", "1", FCVAR_REPLICATED,
    "1 = fondus enchaines des gestes (0 = comportement d'avant, pour la session)", 0, 1)
-- 09/12/2026 (FPS) : corps allege d'ARK_Fondu_Base (cl_fondu.lua), meme resultat pour chaque joueur. Session, comme
-- au-dessus : 0 = lectures d'avant.
CreateConVar("ark_anim_fondu_rapide", "1", FCVAR_REPLICATED,
    "1 = fondu de base sans le __index de player.lua, meme resultat (0 = lectures d'avant, pour la session)", 0, 1)

-- ─── Overrides conditionnels ─────────────────────────────────
-- Lus en priorité par ARK_ANIM:ResolveSequence avant la table Sequences.
-- Format : { flag = fn(ply) -> bool, map = { animKey = realSequence, ... } }
ARK_ANIM.Overrides = ARK_ANIM.Overrides or {}

-- Retourne uniquement l'override si actif, sinon nil (utile quand le caller
-- a déjà une sequence hardcodée et veut juste savoir s'il y a un remap).
function ARK_ANIM:GetOverride(ply, animKey)
    if not IsValid(ply) or not animKey or not self.Overrides then return nil end
    for i = 1, #self.Overrides do
        local o = self.Overrides[i]
        if o.flag and o.map and o.flag(ply) and o.map[animKey] then
            return o.map[animKey]
        end
    end
    return nil
end

-- Resolver central : retourne la sequence string finale à passer à LookupSequence.
-- 1. Cherche dans ARK_ANIM.Overrides[i].map[animKey] si Overrides[i].flag(ply) est true
-- 2. Sinon fallback sur ARK_ANIM.Sequences[animKey]
-- 3. Sinon retourne animKey tel quel (cas où on passe déjà une sequence brute)
function ARK_ANIM:ResolveSequence(ply, animKey)
    if not animKey or animKey == "" then return nil end
    local override = self:GetOverride(ply, animKey)
    if override then return override end
    return self.Sequences and self.Sequences[animKey] or animKey
end

-- ─────────────────────────────────────────────────────────────────────────
-- Resolution ROBUSTE de sequence (fallback multi-base wiltOS).
-- Une meme action porte des noms differents selon la base d'anim mergee sur le
-- model du joueur (mod18=arkaia_flip, cyber=arkaia_base_doublejump, cancer=arkaia_m_doublejump...).
-- LookupBest essaie : (1) le nom exact, (2) des variantes generiques (prefixe arkaia_,
-- suffixes _2/_seq/_retarget), (3) les groupes d'equivalence ci-dessous. Le nom qui marche
-- est mis en cache PAR MODEL -> aucun cout en boucle (la frame utilise l'id deja resolu).
-- Pour mapper une action qui n'a pas de variante evidente, ajoute un groupe dans SeqEquiv.
-- ─────────────────────────────────────────────────────────────────────────
ARK_ANIM.SeqEquiv = ARK_ANIM.SeqEquiv or {
    -- double-saut / flip (un nom par base)
    { "arkaia_base_doublejump", "arkaia_flip", "base_doublejump",
      "arkaia_m_doublejump", "arkaia_flip_seq", "arkaia_female_flip_seq", "arkaia_wallflip_back" },
    -- portage / piggyback
    { "piggyback_2", "arkaia_piggyback_2", "piggyback_1", "arkaia_piggyback_1",
      "arkaia_kb_mha3_cp021_cooppiggyback", "kb_mha3_cp021_cooppiggyback" },
}
ARK_ANIM._equivIndex = nil
ARK_ANIM._seqCache = ARK_ANIM._seqCache or {}
-- 18/12 : serveur seulement, un nom introuvable sur un modele est garde 60 s. Avant, chaque lancement refaisait
-- jusqu'a 15 LookupSequence sur un modele de ~12 900 sequences. Pas chez le client : un modele pas encore
-- charge y rend -1 un moment, et l'animation doit pouvoir partir des qu'il arrive.
ARK_ANIM._seqMiss = ARK_ANIM._seqMiss or {}
local MISS_DUREE = 60

local function buildEquivIndex()
    local idx = {}
    for _, grp in ipairs(ARK_ANIM.SeqEquiv) do
        for _, n in ipairs(grp) do idx[string.lower(n)] = grp end
    end
    ARK_ANIM._equivIndex = idx
end

local function genVariants(name)
    local n = string.lower(name)
    local out = { name }
    if n ~= name then out[#out + 1] = n end
    local nopfx = (n:sub(1, 7) == "arkaia_") and n:sub(8) or ("arkaia_" .. n)
    out[#out + 1] = nopfx
    for _, b in ipairs({ n, nopfx }) do
        for _, suf in ipairs({ "_2", "_seq", "_retarget" }) do
            out[#out + 1] = b .. suf
        end
    end
    return out
end

-- Retourne (seqid, resolvedName). seqid < 0 si introuvable apres variantes + equivalences.
function ARK_ANIM:LookupBest(ent, name)
    if not IsValid(ent) or not name or name == "" then return -1, name end
    local mdl, miss
    if SERVER then
        mdl = ent:GetModel() or ""
        miss = self._seqMiss[mdl]
        local fin = miss and miss[name]
        if fin then
            if CurTime() < fin then return -1, name end
            miss[name] = nil
        end
    end
    -- fast path : nom exact deja present sur le model
    local id = ent:LookupSequence(name)
    if id and id >= 0 then return id, name end

    if not self._equivIndex then buildEquivIndex() end
    mdl = mdl or ent:GetModel() or ""
    local nl = string.lower(name)

    -- cache par model (un nom qui a deja marche sur ce model)
    local mc = self._seqCache[mdl]
    if mc and mc[nl] then
        local cid = ent:LookupSequence(mc[nl])
        if cid and cid >= 0 then return cid, mc[nl] end
    end

    local tried = { [name] = true }
    local candidates = genVariants(name)
    local grp = self._equivIndex[nl]
    if grp then for _, gn in ipairs(grp) do candidates[#candidates + 1] = gn end end

    for _, cand in ipairs(candidates) do
        if not tried[cand] then
            tried[cand] = true
            local cid = ent:LookupSequence(cand)
            if cid and cid >= 0 then
                self._seqCache[mdl] = self._seqCache[mdl] or {}
                self._seqCache[mdl][nl] = cand
                return cid, cand
            end
        end
    end
    if SERVER then
        if not miss then miss = {} self._seqMiss[mdl] = miss end
        miss[name] = CurTime() + MISS_DUREE
    end
    return -1, name
end

-- Mode Isobu (aura du chakra Sanbi) : combat idle + melee gauche/droit
table.insert(ARK_ANIM.Overrides, {
    flag = function(ply) return ply:GetNWBool("Ark_IsobuAuraActive", false) end,
    map = {
        ["ark_combatant"]   = "arkaia_06_nezuko_a_p0002_v00_c00_basenut01_1",
        ["ark_melee_left"]  = "arkaia_06_nezuko_a_p0002_v00_c00_atkawake01",
        ["ark_melee_right"] = "arkaia_06_nezuko_a_p0002_v00_c00_atkcmbw01",
    },
})

ARK_ANIM.COOLDOWN = 0.5

