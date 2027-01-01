-- oink.industries
-- lua source: addons/lp_organisations/lua/lp_organisations/sh_org.lua
--[[-------------------------------------------------------------------------
    lp_organisations : constantes et règles communes (partagé)
---------------------------------------------------------------------------]]
local cfg = LPOrg.Config

-- permissions d'un grade (bits). Le chef a tout, plus les actions réservées (niveau, réglages, chef, dissoudre).
LPOrg.PERM = {
    INVITER = 1, EXCLURE = 2, GRADES = 4, DEPOSER = 8, RETIRER = 16,
    POINTS = 32, DIPLO = 64, GUERRE = 128, MESSAGES = 256,
}
LPOrg.PERM_TOUT = 511
LPOrg.PERM_NOMS = {
    { "INVITER", "Inviter", "Inviter le joueur visé" },
    { "EXCLURE", "Exclure", "Exclure un membre de grade inférieur" },
    { "GRADES", "Grades", "Gérer les grades inférieurs, promouvoir" },
    { "DEPOSER", "Déposer", "Déposer de l'argent dans la caisse" },
    { "RETIRER", "Retirer", "Retirer de la caisse (plafond par jour)" },
    { "POINTS", "Points de deal", "Lancer une prise de point" },
    { "DIPLO", "Diplomatie", "Proposer ou accepter une alliance" },
    { "GUERRE", "Guerre", "Déclarer la guerre, se rendre" },
    { "MESSAGES", "Messages", "Écrire dans le fil" },
}

-- actions de l'appli Réseau (passent par le canal du téléphone, « LPTel.Action » : UInt 8). 100 à 129 réservés.
LPOrg.OP = {
    ETAT = 100, CREER = 101, INVITER = 102, INVITATION = 103, QUITTER = 104, EXCLURE = 105,
    GRADE_MEMBRE = 106, GRADE_SAUVER = 107, GRADE_SUPPRIMER = 108, GRADE_ORDRE = 109, CHEF = 110,
    DEPOSER = 111, RETIRER = 112, MESSAGE = 113, CLASSEMENT = 114, PRISE = 116, DIPLO = 117,
    NIVEAU = 118, LOT = 119, REGLAGES = 120, DISSOUDRE = 121,
}
LPOrg.DIPLO = { PROPOSER = 1, ACCEPTER = 2, ROMPRE = 3, GUERRE = 4, RENDRE = 5, REFUSER = 6 }

-- événements serveur → client (net « LPOrg.Evt », UInt 4)
LPOrg.EVT = { MAJ = 1, ALERTE = 2, PRISE = 3, MEMBRES = 4, INVITATION = 5 }

function LPOrg.APerm(perms, nom) return bit.band(tonumber(perms) or 0, LPOrg.PERM[nom] or 0) ~= 0 end

function LPOrg.Couleur(i) return cfg.Couleurs[tonumber(i) or 1] or cfg.Couleurs[1] end
function LPOrg.Embleme(i) return cfg.Emblemes[tonumber(i) or 1] or cfg.Emblemes[1] end
function LPOrg.Niveau(n) return cfg.Niveaux[math.Clamp(tonumber(n) or 1, 1, #cfg.Niveaux)] end

---------------------------------------------------------------- noms
local function minuscules(s)
    s = string.lower(s)
    local r = { ["À"] = "à", ["Â"] = "â", ["Ä"] = "ä", ["É"] = "é", ["È"] = "è", ["Ê"] = "ê", ["Ë"] = "ë", ["Î"] = "î",
        ["Ï"] = "ï", ["Ô"] = "ô", ["Ö"] = "ö", ["Ù"] = "ù", ["Û"] = "û", ["Ü"] = "ü", ["Ç"] = "ç" }
    for a, b in pairs(r) do s = string.Replace(s, a, b) end
    return s
end
local function sansAccents(s)
    local r = { ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["î"] = "i",
        ["ï"] = "i", ["ô"] = "o", ["ö"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["ç"] = "c" }
    for a, b in pairs(r) do s = string.Replace(s, a, b) end
    return s
end

-- clé de comparaison (unicité) : minuscules, sans accents, sans espaces ni ponctuation
function LPOrg.Cle(s)
    return (string.gsub(sansAccents(minuscules(tostring(s or ""))), "[^%w]", ""))
end

-- nom d'organisation → nom nettoyé | nil, raison
function LPOrg.ValiderNom(nom)
    nom = string.Trim(tostring(nom or ""))
    nom = string.gsub(nom, "%s+", " ")
    local n = utf8.len(nom)
    if not n then return nil, "Nom invalide." end
    if n < cfg.Nom.Min or n > cfg.Nom.Max then return nil, "Le nom doit faire de " .. cfg.Nom.Min .. " à " .. cfg.Nom.Max .. " caractères." end
    -- lettres (accents compris), chiffres, espace, - ' & .
    local propre = sansAccents(minuscules(nom))
    if string.find(propre, "[^%w %-'&%.]") then return nil, "Lettres, chiffres, espaces et - ' & . seulement." end
    if #LPOrg.Cle(nom) < 2 then return nil, "Nom trop court." end
    local cle = LPOrg.Cle(nom)
    for _, mot in ipairs(cfg.MotsInterdits) do
        if string.find(cle, LPOrg.Cle(mot), 1, true) then return nil, "Ce nom n'est pas autorisé." end
    end
    return nom
end

function LPOrg.ValiderSigle(s)
    s = string.upper(string.Trim(tostring(s or "")))
    if not string.match(s, "^[A-Z0-9]+$") then return nil, "Sigle : lettres et chiffres seulement." end
    if #s < cfg.Sigle.Min or #s > cfg.Sigle.Max then return nil, "Sigle : " .. cfg.Sigle.Min .. " à " .. cfg.Sigle.Max .. " caractères." end
    local cle = LPOrg.Cle(s)
    for _, mot in ipairs(cfg.MotsInterdits) do
        if #mot <= #cle and string.find(cle, LPOrg.Cle(mot), 1, true) then return nil, "Ce sigle n'est pas autorisé." end
    end
    return s
end

function LPOrg.ValiderNomGrade(s)
    s = string.Trim(string.gsub(tostring(s or ""), "%s+", " "))
    local n = utf8.len(s)
    if not n or n < 2 or n > 20 then return nil, "Nom du grade : 2 à 20 caractères." end
    if string.find(sansAccents(minuscules(s)), "[^%w %-'%.]") then return nil, "Nom du grade : lettres, chiffres, espaces." end
    return s
end

-- argent lisible
function LPOrg.Argent(n) return LPCore and LPCore.Argent and LPCore.Argent(n) or (tostring(math.floor(tonumber(n) or 0)) .. " €") end

-- durée lisible « 1 h 05 », « 12 min », « 40 s »
function LPOrg.Duree(s)
    s = math.max(0, math.floor(tonumber(s) or 0))
    if s >= 86400 then return math.floor(s / 86400) .. " j " .. math.floor((s % 86400) / 3600) .. " h" end
    if s >= 3600 then return string.format("%d h %02d", math.floor(s / 3600), math.floor((s % 3600) / 60)) end
    if s >= 60 then return math.floor(s / 60) .. " min" end
    return s .. " s"
end

