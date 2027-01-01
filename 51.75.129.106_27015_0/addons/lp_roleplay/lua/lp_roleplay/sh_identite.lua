-- oink.industries
-- lua source: addons/lp_roleplay/lua/lp_roleplay/sh_identite.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : identité du personnage (partagé)
    Identité : personnage actif (addon lp_personnages), sinon nom RP DarkRP.
    Fausses cartes d'identité (plus tard) : le hook « LP_RP_IdentiteCarte »
    pourra modifier les champs affichés (seul le serveur décide).
---------------------------------------------------------------------------]]
LPRP.DISTANCE_CARTE = 110   -- unités : montrer sa carte à quelqu'un de proche
LPRP.DELAI_CARTE    = 2     -- secondes entre deux présentations
LPRP.DUREE_CARTE    = 7     -- secondes d'affichage chez celui qui la regarde

-- Découpe « Prénom Nom Composé » en prénom (premier mot) et nom (le reste)
function LPRP.DecouperNom(nomComplet)
    nomComplet = string.Trim(tostring(nomComplet or ""))
    local prenom, nom = string.match(nomComplet, "^(%S+)%s+(.+)$")
    if not prenom then return nomComplet, "" end
    return prenom, nom
end

-- Majuscules françaises : string.upper ne connaît pas les lettres accentuées
local MAJ = {
    ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
    ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü",
    ["ÿ"] = "Ÿ", ["ç"] = "Ç", ["æ"] = "Æ", ["œ"] = "Œ",
}
function LPRP.Majuscules(s)
    s = string.upper(tostring(s or ""))
    return (string.gsub(s, "[\xC3\xC5][\x80-\xBF]", MAJ))
end

