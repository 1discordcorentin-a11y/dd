-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/grades/sh_grades.lua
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

ARK_GRADES = {
    genin = {
        label = "Genin",
        scale = 0.925
    },
    genin_confirme = {
        label = "Genin Conf.",
        scale = 0.925
    },
    chunin = {
        label = "Chunin",
        scale = 0.975
    },
    kakunin = {
        label = "Kakunin",
        scale = 0.975
    },
    tokubetsu_jonin = {
        label = "Tok. Jonin",
        scale = 1
    },
    jonin = {
        label = "Jonin",
        scale = 1
    },
    commandant_jonin = {
        label = "Cmd. Jonin",
        scale = 1
    },
    kage = {
        label = "Kage",
        scale = 1
    },
    sannin = {
        label = "Sannin",
        scale = 1
    }
}

ARK_GRADES_ORDERED = {
    "genin",
    "genin_confirme",
    "chunin",
    "kakunin",
    "tokubetsu_jonin",
    "jonin",
    "commandant_jonin",
    "kage",
    "sannin"
}

-- CHARGE TRANSPORTABLE PAR GRADE, avant ralentissement.
--
-- Elle valait 50 pour tout le monde, du genin au sannin : monter en grade
-- n'apportait rien de ce cote. Ces valeurs sont les DEFAUTS ; le menu
-- d'equilibrage les expose sous « Grade <x> — Charge max (poids) » et ce qu'on
-- y regle prime.
--
-- Le bonus du sac a dos s'ajoute PAR-DESSUS cette base, il ne la remplace pas.
ARK_GRADE_BASE_WEIGHT = {
    genin            = 50,
    genin_confirme   = 55,
    chunin           = 60,
    kakunin          = 70,
    tokubetsu_jonin  = 80,
    jonin            = 90,
    commandant_jonin = 90,
    kage             = 100,
    sannin           = 100,
}

function ARK_GetGradeLabel(key)
    if not key or key == "" then return "Inconnu" end
    local data = ARK_GRADES[key]
    if data and data.label then
        return data.label
    end
    return key
end

ARK_GRADE_MAX_TIER = {
    genin               = 1,
    genin_confirme      = 1,
    chunin              = 2,
    kakunin             = 3,
    tokubetsu_jonin     = 4,
    jonin               = 4,
    commandant_jonin    = 4,
    kage                = 4,
    sannin              = 4
}

function ARK_GetItemTier(itemID)
    if not itemID or itemID == "" then return nil end
    local tier = string.match(itemID, "_t(%d)$")
    return tier and tonumber(tier) or nil
end

function ARK_CanEquipTier(playerGrade, itemID)
    local tier = ARK_GetItemTier(itemID)
    if not tier then return true end
    local maxTier = ARK_GRADE_MAX_TIER[playerGrade]
    if not maxTier then return false end
    return tier <= maxTier
end

ARK_GRADE_MAX_NATURES = {
    genin = 1,
    genin_confirme = 1,
    chunin = 1,
    kakunin = 1,
    tokubetsu_jonin = 2,
    jonin = 2,
    -- La TROISIEME affinite s'ouvre au commandant jonin (decision du 23/09/2026,
    -- retour sur la regle du 05/09 qui la reservait au kage). L'ecran comme le
    -- serveur lisent CETTE table, via ARK_GetMaxNaturesForGrade ; le panel
    -- d'equilibrage peut la surcharger grade par grade (grade_<grade>_natures).
    commandant_jonin = 3,
    kage = 3,
    sannin = 3
}

-- LE PANEL D'EQUILIBRAGE PRIME SUR LA TABLE CI-DESSUS.
--
-- A quel grade tombe la deuxieme, puis la troisieme affinite : c'est un choix
-- de progression, et il ne se reglait qu'ici, dans le code. Le menu
-- d'equilibrage l'expose sous « Grade <x> — Natures de chakra max » ; la table
-- reste la valeur par defaut, et ce qu'on regle au panel l'emporte.
--
-- Le serveur qui accorde ET les ecrans qui grisent les cartes passent tous par
-- cette fonction : ils lisent donc le meme nombre (le client recoit les
-- reglages du panel par ARK_EQ_SyncValues). Lire la table brute d'un cote et le
-- panel de l'autre, c'est des cartes grisees pour une nature que le serveur
-- accepterait.
--
-- Borne a 3 : la base n'a que trois emplacements (nature1..3). Au-dela, le
-- tirage viserait une colonne qui n'existe pas.
function ARK_GetMaxNaturesForGrade(grade)
    local defaut = ARK_GRADE_MAX_NATURES[grade] or 1
    local regle = grade and ARK_E and tonumber(ARK_E("grade_" .. tostring(grade) .. "_natures"))
    if not regle then return defaut end
    return math.Clamp(math.floor(regle), 1, 3)
end

ARK_GRADE_MAX_JUTSU_RANK = {
    genin = "E",
    genin_confirme = "E",
    chunin = "D",
    kakunin = "D",
    tokubetsu_jonin = "C",
    jonin = "S",
    commandant_jonin = "S",
    kage = "S",
    sannin = "S"
}

local JUTSU_RANK_ORDER = {"E", "D", "C", "B", "A", "S"}

function ARK_CanCopyJutsuRank(playerGrade, jutsuRank)
    if not playerGrade or not jutsuRank then return false end

    local maxRank = ARK_GRADE_MAX_JUTSU_RANK[playerGrade]
    if not maxRank then return false end

    local maxIndex = 0
    local jutsuIndex = 0

    for i, rank in ipairs(JUTSU_RANK_ORDER) do
        if rank == maxRank then maxIndex = i end
        if rank == jutsuRank then jutsuIndex = i end
    end

    return jutsuIndex > 0 and jutsuIndex <= maxIndex
end

-- Le Sharingan copie ce que le grade du copieur permet d'APPRENDRE.
--
-- ARK_GRADE_MAX_JUTSU_RANK plafonne un RANG (une etiquette de puissance) et
-- n'est lue nulle part ailleurs que par ARK_CanCopyJutsuRank ; le vrai gate de
-- progression, celui que verifient les quatre handlers d'apprentissage, est
-- prereq_grade. Les deux echelles ne sont pas correlees : la Paume Mystique et
-- le Coup de Pied Arriere s'apprennent des le grade genin et sont classees D,
-- donc le plafond E de genin/genin_confirme les refusait a la copie alors que
-- leur porteur pouvait les apprendre le premier jour.
--
-- Repli volontaire sur le plafond de rang quand la technique ne declare aucun
-- grade requis : les sub-jutsus n'en portent pas, et les ouvrir d'un coup serait
-- une decision d'equilibrage, pas un correctif de bug.
-- Grade inconnu des deux cotes = refus (une primitive d'acces echoue fermee).
function ARK_CanCopyJutsuGrade(playerGrade, prereqGrade, jutsuRank)
    if not playerGrade or playerGrade == "" then return false end
    if not prereqGrade or prereqGrade == "" then
        return ARK_CanCopyJutsuRank(playerGrade, jutsuRank)
    end

    local playerIndex, requiredIndex = 0, 0
    for i = 1, #ARK_GRADES_ORDERED do
        local g = ARK_GRADES_ORDERED[i]
        if g == playerGrade then playerIndex = i end
        if g == prereqGrade then requiredIndex = i end
    end

    if playerIndex == 0 or requiredIndex == 0 then return false end
    return playerIndex >= requiredIndex
end

-- Plages de silhouette ; une taille posee par le staff (/setsize) passe devant.
--
-- PLAFOND PAR GRADE : un bas grade ne sort pas de l'academie en geant. PLANCHER
-- 0,70 pour tous depuis le 15/11/2026 : les petites tailles (RP nain) se
-- choisissent chez le chirurgien, sans passer par le staff.
--
-- `ancienne` : choix fait AVANT le 15/11/2026 (ark_char_taille_libre.json ne
-- le connait pas). Il garde le plancher 0,90 de l'epoque : 324 personnages y
-- portent encore une ancienne valeur par defaut (~0,80) relevee a 0,90 depuis
-- le 24/09, et ils ne doivent pas rapetisser d'un coup.
ARK_TAILLE_PLANCHER, ARK_TAILLE_PLANCHER_ANCIEN = 0.7, 0.9

function ARK_GetTailleBounds(grade, ancienne)
    local mini = ancienne and ARK_TAILLE_PLANCHER_ANCIEN or ARK_TAILLE_PLANCHER
    if grade == "genin" or grade == "genin_confirme" or not ARK_GRADES[grade or ""] then
        return mini, 0.95
    end
    if grade == "chunin" or grade == "kakunin" then return mini, 1.05 end
    return mini, 1.15
end

function ARK_ResolveCharacterScale(charId, grade, choisie)
    local imposee = ARK_PERM_SCALE and tonumber(ARK_PERM_SCALE[tonumber(charId) or 0])
    if imposee and imposee > 0 then return imposee end
    local cfg = ARK_GRADES[grade or ""] or ARK_GRADES.genin
    local libre = ARK_TailleLibre and ARK_TailleLibre(charId)
    local mini, maxi = ARK_GetTailleBounds(grade, not libre)
    return math.Clamp(tonumber(choisie) or cfg.scale, mini, maxi)
end

