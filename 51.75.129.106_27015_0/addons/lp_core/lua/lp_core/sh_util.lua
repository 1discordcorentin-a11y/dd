-- oink.industries
-- lua source: addons/lp_core/lua/lp_core/sh_util.lua
--[[-------------------------------------------------------------------------
    lp_core : utilitaires partagés
---------------------------------------------------------------------------]]
local COULEURS = {
    info   = Color(141, 180, 217),
    ok     = Color(143, 191, 154),
    alerte = Color(224, 178, 92),
    erreur = Color(224, 122, 110),
}

-- Journal console : LPCore.Log("personnages", "erreur", "message %s", x)
function LPCore.Log(module, niveau, fmt, ...)
    local ok, texte = pcall(string.format, tostring(fmt), ...)
    if not ok then texte = tostring(fmt) end
    MsgC(COULEURS[niveau] or COULEURS.info, "[LP:" .. tostring(module) .. "] ", color_white, texte, "\n")
    if SERVER and niveau == "erreur" then
        -- Trace persistante des erreurs dans garrysmod/data/lp_logs/erreurs.txt
        file.CreateDir("lp_logs")
        file.Append("lp_logs/erreurs.txt", os.date("[%Y-%m-%d %H:%M:%S] ") .. "[" .. tostring(module) .. "] " .. texte .. "\n")
    end
end

-- Anti-spam par joueur et par action : renvoie true si l'action est permise.
function LPCore.Delai(ply, cle, secondes)
    ply.LPDelais = ply.LPDelais or {}
    local maintenant = CurTime()
    local suivant = ply.LPDelais[cle]
    if suivant and maintenant < suivant then return false end
    ply.LPDelais[cle] = maintenant + secondes
    return true
end

-- Format monétaire « 12 500 € »
function LPCore.Argent(n)
    n = math.floor(tonumber(n) or 0)
    local s = tostring(math.abs(n))
    s = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
    s = string.Trim(s)
    return (n < 0 and "-" or "") .. s .. " €"
end

-- Coupe une chaîne à « max » octets sans casser un caractère UTF-8
function LPCore.Couper(s, max)
    s = tostring(s or "")
    if #s <= max then return s end
    s = string.sub(s, 1, max)
    while #s > 0 and not utf8.len(s) do s = string.sub(s, 1, -2) end
    return s
end

