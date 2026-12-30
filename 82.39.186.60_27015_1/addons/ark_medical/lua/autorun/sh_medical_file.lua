-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_file.lua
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

-- ============================================================================
--  ARK_MEDICAL — FICHE PATIENT (partagé)
--  Données médicales d'identité : groupe sanguin, rhésus, allergies,
--  antécédents chroniques, mensurations. Le groupe sanguin et les allergies
--  sont TIRÉS DE FAÇON DÉTERMINISTE à partir de l'id du personnage : la même
--  fiche ressort partout, même si la ligne de base n'existe pas encore.
--  Le client en a besoin (affichage, compatibilités) : ce fichier est shared.
-- ============================================================================

ARK_MEDICAL = ARK_MEDICAL or {}
ARK_MEDICAL.File = ARK_MEDICAL.File or {}

local F = ARK_MEDICAL.File

-- répartition réaliste des groupes (somme = 100)
F.BloodPool = {
    { g = "O+",  w = 36 }, { g = "A+",  w = 37 }, { g = "B+", w = 8 },
    { g = "AB+", w = 3 },  { g = "O-",  w = 6 },  { g = "A-", w = 6 },
    { g = "B-",  w = 3 },  { g = "AB-", w = 1 },
}

-- qui peut RECEVOIR le sang de qui (ABO + rhésus)
F.CanReceiveFrom = {
    ["O-"]  = { "O-" },
    ["O+"]  = { "O-", "O+" },
    ["A-"]  = { "O-", "A-" },
    ["A+"]  = { "O-", "O+", "A-", "A+" },
    ["B-"]  = { "O-", "B-" },
    ["B+"]  = { "O-", "O+", "B-", "B+" },
    ["AB-"] = { "O-", "A-", "B-", "AB-" },
    ["AB+"] = { "O-", "O+", "A-", "A+", "B-", "B+", "AB-", "AB+" },
}

-- à qui on peut DONNER (inverse de la table ci-dessus, calculé une fois)
F.CanGiveTo = {}
for receiver, donors in pairs(F.CanReceiveFrom) do
    for _, d in ipairs(donors) do
        F.CanGiveTo[d] = F.CanGiveTo[d] or {}
        table.insert(F.CanGiveTo[d], receiver)
    end
end
for _, list in pairs(F.CanGiveTo) do table.sort(list) end

F.AllergyPool = {
    "Anesthesiants", "Venin de serpent", "Plantes medicinales", "Pollen",
    "Poussiere de craie", "Antidouleurs", "Encre", "Metaux (kunai)",
}

F.ChronicPool = {
    "Asthme", "Migraines chroniques", "Chakra instable", "Coeur fragile",
    "Ancienne fracture mal ressoudee", "Vue faible",
}

-- générateur déterministe : même personnage = même fiche, sans stockage
local function LCG(seed)
    local s = (tonumber(seed) or 1) * 2654435761 % 2147483647
    if s <= 0 then s = s + 2147483646 end
    return function()
        s = (s * 16807) % 2147483647
        return s / 2147483647
    end
end

-- fiche "de naissance" d'un personnage (avant toute saisie du personnel)
function F.Generate(charId)
    local rnd = LCG(charId)
    local roll = rnd() * 100
    local blood = "O+"
    local acc = 0
    for _, b in ipairs(F.BloodPool) do
        acc = acc + b.w
        if roll <= acc then blood = b.g break end
    end

    local allergies = {}
    local nA = rnd()
    if nA > 0.62 then
        allergies[1] = F.AllergyPool[math.floor(rnd() * #F.AllergyPool) + 1]
        if nA > 0.92 then
            local second = F.AllergyPool[math.floor(rnd() * #F.AllergyPool) + 1]
            if second ~= allergies[1] then allergies[2] = second end
        end
    end

    local chronic = {}
    if rnd() > 0.80 then
        chronic[1] = F.ChronicPool[math.floor(rnd() * #F.ChronicPool) + 1]
    end

    return {
        blood     = blood,
        allergies = table.concat(allergies, ", "),
        chronic   = table.concat(chronic, ", "),
        height    = 150 + math.floor(rnd() * 45),   -- cm
        weight    = 45 + math.floor(rnd() * 45),    -- kg
        remarks   = "",
    }
end

