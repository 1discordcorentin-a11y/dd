-- oink.industries
-- lua source: addons/lp_personnages/lua/lp_personnages/sh_validation.lua
--[[-------------------------------------------------------------------------
    lp_personnages : règles d'identité (partagé)
    Le client s'en sert pour guider le joueur pendant la saisie,
    le SERVEUR les réapplique toujours (seule vérification qui compte).
---------------------------------------------------------------------------]]
local cfg = LPPerso.Config

---------------------------------------------------------------- alphabet
-- Lettres accentuées françaises : minuscule, majuscule, lettre de base
local ACCENTS = {
    { "à", "À", "a" }, { "â", "Â", "a" }, { "ä", "Ä", "a" }, { "á", "Á", "a" },
    { "é", "É", "e" }, { "è", "È", "e" }, { "ê", "Ê", "e" }, { "ë", "Ë", "e" },
    { "î", "Î", "i" }, { "ï", "Ï", "i" }, { "í", "Í", "i" },
    { "ô", "Ô", "o" }, { "ö", "Ö", "o" }, { "ó", "Ó", "o" },
    { "ù", "Ù", "u" }, { "û", "Û", "u" }, { "ü", "Ü", "u" }, { "ú", "Ú", "u" },
    { "ÿ", "Ÿ", "y" }, { "ç", "Ç", "c" }, { "ñ", "Ñ", "n" },
    { "æ", "Æ", "ae" }, { "œ", "Œ", "oe" },
}
local MIN, MAJ, BASE = {}, {}, {}
for _, t in ipairs(ACCENTS) do
    local lo, up = utf8.codepoint(t[1]), utf8.codepoint(t[2])
    MIN[lo], MIN[up] = lo, lo
    MAJ[lo], MAJ[up] = up, up
    BASE[lo], BASE[up] = t[3], t[3]
end
for c = 65, 90 do
    local lo = c + 32
    MIN[c], MIN[lo] = lo, lo
    MAJ[c], MAJ[lo] = c, c
    BASE[c], BASE[lo] = string.char(lo), string.char(lo)
end

local TIRET, APOS, ESPACE = 45, 39, 32
-- Petits mots laissés en minuscules dans un lieu (Aix-en-Provence, Saint-Germain-en-Laye)
local PETITS_MOTS = { de = true, du = true, des = true, la = true, le = true, les = true, l = true, d = true,
    en = true, sur = true, sous = true, et = true, aux = true, au = true }
local APOS_TYPO = 8217 -- ’ converti en '

-- Découpe une chaîne UTF-8 en codes ; nil si la chaîne est invalide
local function Codes(s)
    if not utf8.len(s) then return nil end
    local t = {}
    for _, c in utf8.codes(s) do t[#t + 1] = c end
    return t
end

---------------------------------------------------------------- noms
--[[ Normalise un prénom, un nom ou un lieu.
     genre : "prenom" (tiret seulement), "nom" / "lieu" (tiret, apostrophe, espace)
     Renvoie : texte mis en forme, clé de comparaison (sans accents ni séparateurs)
     ou nil, message d'erreur.                                                   ]]
function LPPerso.Normaliser(texte, genre)
    local libelle = genre == "prenom" and "Le prénom" or genre == "nom" and "Le nom" or "Le lieu de naissance"
    local mini = genre == "prenom" and cfg.PrenomMin or genre == "nom" and cfg.NomMin or cfg.LieuMin
    local maxi = genre == "prenom" and cfg.PrenomMax or genre == "nom" and cfg.NomMax or cfg.LieuMax

    texte = tostring(texte or "")
    if #texte > maxi * 4 then return nil, libelle .. " est trop long." end
    texte = string.Trim(string.gsub(texte, "%s+", " "))

    local codes = Codes(texte)
    if not codes then return nil, libelle .. " contient des caractères invalides." end

    local sortie, cle, mots = {}, {}, {}
    local lettres, motCourant = 0, {}
    local precedent, repetition = nil, 0
    local debutSegment = true
    local segment = 0

    -- Mot (en minuscules sans accents) qui commence à la position i
    local function MotA(i)
        local t = {}
        for k = i, #codes do
            local c = codes[k]
            if c == TIRET or c == APOS or c == ESPACE or c == APOS_TYPO or not BASE[c] then break end
            t[#t + 1] = BASE[c]
        end
        return table.concat(t)
    end

    for i, c in ipairs(codes) do
        if c == APOS_TYPO then c = APOS end
        local estSep = c == TIRET or c == APOS or c == ESPACE
        if estSep then
            if genre == "prenom" and c ~= TIRET then
                return nil, "Le prénom ne peut contenir qu'un tiret (ex. Jean-Pierre)."
            end
            if i == 1 or i == #codes then return nil, libelle .. " ne peut pas commencer ni finir par « " .. utf8.char(c) .. " »." end
            if debutSegment then return nil, libelle .. " contient deux séparateurs à la suite." end
            sortie[#sortie + 1] = c
            debutSegment = true
            if #motCourant > 0 then mots[#mots + 1] = table.concat(motCourant) motCourant = {} end
            precedent, repetition = nil, 0
        else
            if not MIN[c] then
                return nil, libelle .. " ne peut contenir que des lettres" .. (genre == "prenom" and " et un tiret." or ", des tirets, des apostrophes et des espaces.")
            end
            local lo = MIN[c]
            if lo == precedent then
                repetition = repetition + 1
                if repetition >= 2 then return nil, libelle .. " contient trop de lettres répétées." end
            else
                precedent, repetition = lo, 0
            end
            -- Majuscule en début de segment, minuscules ensuite
            local majuscule = debutSegment
            if debutSegment then
                segment = segment + 1
                if genre == "lieu" and segment > 1 and PETITS_MOTS[MotA(i)] then majuscule = false end
            end
            sortie[#sortie + 1] = majuscule and MAJ[c] or lo
            debutSegment = false
            lettres = lettres + 1
            cle[#cle + 1] = BASE[c]
            motCourant[#motCourant + 1] = BASE[c]
        end
    end
    if #motCourant > 0 then mots[#mots + 1] = table.concat(motCourant) end

    if lettres < mini then return nil, libelle .. " doit contenir au moins " .. mini .. " lettres." end
    if #codes > maxi then return nil, libelle .. " ne doit pas dépasser " .. maxi .. " caractères." end

    local resultat = utf8.char(unpack(sortie))
    return resultat, table.concat(cle), mots
end

local function Interdit(cle, mots)
    for _, mot in ipairs(cfg.MotsInterdits) do
        if #mot >= 4 then
            if string.find(cle, mot, 1, true) then return true end
        else
            for _, m in ipairs(mots) do
                if m == mot then return true end
            end
        end
    end
    return false
end

---------------------------------------------------------------- date
local JOURS = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
local function Bissextile(a) return (a % 4 == 0 and a % 100 ~= 0) or a % 400 == 0 end

-- Renvoie « AAAA-MM-JJ » ou nil, erreur
function LPPerso.ValiderDate(j, m, a)
    j, m, a = math.floor(tonumber(j) or 0), math.floor(tonumber(m) or 0), math.floor(tonumber(a) or 0)
    if m < 1 or m > 12 then return nil, "Le mois de naissance est invalide." end
    local max = JOURS[m] + ((m == 2 and Bissextile(a)) and 1 or 0)
    if j < 1 or j > max then return nil, "Le jour de naissance est invalide." end

    local now = os.date("*t")
    local age = now.year - a
    if now.month < m or (now.month == m and now.day < j) then age = age - 1 end
    if age < cfg.AgeMin then return nil, "Ton personnage doit avoir au moins " .. cfg.AgeMin .. " ans." end
    if age > cfg.AgeMax then return nil, "Ton personnage ne peut pas avoir plus de " .. cfg.AgeMax .. " ans." end
    return string.format("%04d-%02d-%02d", a, m, j)
end

---------------------------------------------------------------- modèle
function LPPerso.Modele(sexe, index)
    local liste = cfg.Modeles[sexe]
    return liste and liste[tonumber(index) or 0] or nil
end

---------------------------------------------------------------- identité complète
--[[ t = { prenom, nom, sexe ("H"/"F"), jour, mois, annee, lieu, modele (index) }
     Renvoie une table propre { prenom, nom, nom_cle, sexe, naissance, lieu, modele }
     ou nil, message d'erreur.                                                  ]]
function LPPerso.ValiderIdentite(t)
    local prenom, clePrenom, motsP = LPPerso.Normaliser(t.prenom, "prenom")
    if not prenom then return nil, clePrenom end
    local nom, cleNom, motsN = LPPerso.Normaliser(t.nom, "nom")
    if not nom then return nil, cleNom end
    local lieu, cleLieu = LPPerso.Normaliser(t.lieu, "lieu")
    if not lieu then return nil, cleLieu end

    if Interdit(clePrenom, motsP) or Interdit(cleNom, motsN) then
        return nil, "Ce nom n'est pas autorisé."
    end
    local complet = table.concat(motsP, " ") .. " " .. table.concat(motsN, " ")
    for _, r in ipairs(cfg.NomsReserves) do
        if complet == r then return nil, "Ce nom n'est pas autorisé." end
    end

    if t.sexe ~= "H" and t.sexe ~= "F" then return nil, "Choisis le sexe de ton personnage." end
    local naissance, err = LPPerso.ValiderDate(t.jour, t.mois, t.annee)
    if not naissance then return nil, err end

    local modele = LPPerso.Modele(t.sexe, t.modele)
    if not modele then return nil, "Ce modèle n'est pas disponible." end

    return {
        prenom = prenom, nom = nom,
        nom_cle = clePrenom .. "|" .. cleNom, -- « Éric Le-Gall » = « eric|legall » = « Eric Legall »
        sexe = t.sexe, naissance = naissance, lieu = lieu, modele = modele,
    }
end

-- Clé de comparaison libre (sans limite de longueur) : lettres seules, sans accents
-- ni majuscules. « Jean-Pierre Martin » = « jean pierre MARTIN ».
function LPPerso.Cle(texte)
    local codes = Codes(tostring(texte or ""))
    if not codes then return "" end
    local t = {}
    for _, c in ipairs(codes) do
        if BASE[c] then t[#t + 1] = BASE[c] end
    end
    return table.concat(t)
end

