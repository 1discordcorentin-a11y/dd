-- oink.industries
-- lua source: addons/lp_tueur/lua/lp_tueur/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_tueur : réglages et règles communes (partagé). Montants PROVISOIRES (à recaler avec l'économie).
---------------------------------------------------------------------------]]
LPTueur.Config = {
    Metier = "Tueur à gages",      -- nom exact du métier (jobs.lua)

    PrixMin = 5000,                -- € (liquide)
    PrixMax = 200000,
    RaisonMin = 10, RaisonMax = 200,

    DelaiAcceptation = 20 * 60,    -- s : sans preneur, le contrat expire (client remboursé)
    DelaiExecution   = 30 * 60,    -- s après l'acceptation pour remplir le contrat (sinon remboursé)
    DelaiClient      = 10 * 60,    -- s entre deux commandes d'un même client
    ProtectionCible  = 30 * 60,    -- s : une cible tuée sur contrat ne peut pas être visée de nouveau tout de suite

    -- cibles refusées : membre du staff en service (lp_moderation)
    RefuserStaffEnService = true,
    Repere = true,                 -- position de la cible envoyée au tueur à l'acceptation (une seule fois)
}

-- codes des actions du téléphone (canal LPTel.Action ; lp_organisations utilise 100-129)
LPTueur.OP = { ETAT = 130, COMMANDER = 131, ANNULER = 132, ACCEPTER = 133, ABANDONNER = 134 }

-- états d'un contrat
LPTueur.S = { OUVERT = "ouvert", ACCEPTE = "accepte", REMPLI = "rempli", ANNULE = "annule", EXPIRE = "expire" }
LPTueur.LIBELLES = { ouvert = "En attente d'un tueur", accepte = "Accepté par un tueur", rempli = "Rempli",
    annule = "Annulé · remboursé", expire = "Expiré · remboursé" }

function LPTueur.Argent(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
    return r .. " €"
end

function LPTueur.Duree(s)
    s = math.max(0, math.floor(tonumber(s) or 0))
    if s >= 3600 then return math.floor(s / 3600) .. " h " .. string.format("%02d", math.floor(s % 3600 / 60)) end
    if s >= 60 then return math.floor(s / 60) .. " min" end
    return s .. " s"
end

-- nom normalisé pour comparer « prénom nom » (minuscules, sans accents, espaces simples)
local ACCENTS = { ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["á"] = "a", ["ã"] = "a", ["ç"] = "c", ["é"] = "e", ["è"] = "e", ["ê"] = "e",
    ["ë"] = "e", ["î"] = "i", ["ï"] = "i", ["í"] = "i", ["ô"] = "o", ["ö"] = "o", ["ó"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u",
    ["ú"] = "u", ["ÿ"] = "y", ["ñ"] = "n", ["œ"] = "oe", ["æ"] = "ae" }
function LPTueur.Normaliser(s)
    s = string.lower(tostring(s or ""))
    for a, b in pairs(ACCENTS) do s = string.gsub(s, a, b) end
    for a, b in pairs({ ["À"] = "a", ["Â"] = "a", ["Ç"] = "c", ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Î"] = "i", ["Ô"] = "o", ["Ù"] = "u", ["Û"] = "u" }) do
        s = string.gsub(s, a, b)
    end
    s = string.gsub(s, "[%-'’]", " ")
    s = string.gsub(s, "%s+", " ")
    return (string.gsub(s, "^%s*(.-)%s*$", "%1"))
end

function LPTueur.EstTueur(ply)
    return IsValid(ply) and ply:IsPlayer() and team.GetName(ply:Team()) == LPTueur.Config.Metier
end

