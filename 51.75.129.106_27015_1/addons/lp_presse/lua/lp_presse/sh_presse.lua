-- oink.industries
-- lua source: addons/lp_presse/lua/lp_presse/sh_presse.lua
-- lp_presse : fonctions partagées
local P = LPPresse
local cfg = P.Config

-- actions client → serveur (LPPresse.Action, UInt 4)
P.OP = { LISTE = 1, LIRE = 2, PUBLIER = 3, FLASH = 4, DIRECT = 5, REGARDER = 6, RETIRER = 7, SUJETS = 8, ARRETER = 9 }
P.BITS = 4

function P.EstJournaliste(ply)
    if not IsValid(ply) or not ply.Team then return false end
    local t = RPExtraTeams and RPExtraTeams[ply:Team()]
    return t ~= nil and cfg.Metiers[t.name] == true
end

-- en direct : NW2 sur le journaliste
function P.EnDirect(ply) return IsValid(ply) and ply:GetNW2Bool("lpp_direct", false) end

-- texte nettoyé : sans caractères de contrôle (sauf retours à la ligne si multi), espaces resserrés, longueur max en caractères
function P.Nettoyer(t, max, multi)
    if not isstring(t) then return "" end
    t = t:gsub("[%z\1-\9\11-\31\127]", "")
    if multi then
        t = t:gsub("\r", ""):gsub("\n\n\n+", "\n\n"):gsub("[ \t]+", " ")
    else
        t = t:gsub("\n", " "):gsub("%s+", " ")
    end
    t = string.Trim(t)
    if utf8 and utf8.len(t) == nil then t = t:gsub("[\128-\255]", "") end      -- UTF-8 invalide : on retire les octets hauts
    if max and #t > 0 then
        local n = utf8 and utf8.len(t) or #t
        if n > max then
            local fin = utf8 and utf8.offset(t, max + 1) or (max + 1)
            t = t:sub(1, fin - 1)
        end
    end
    return t
end

local ACCENTS = { ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["î"] = "i", ["ï"] = "i",
    ["ô"] = "o", ["ö"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["ç"] = "c", ["œ"] = "oe", ["æ"] = "ae" }
function P.Simplifier(t)
    t = string.lower(t or "")
    for a, b in pairs(ACCENTS) do t = t:gsub(a, b) end
    return (t:gsub("[%.%-_*0]", function(c) return c == "0" and "o" or "" end))
end

-- renvoie le mot refusé trouvé, ou nil
function P.MotInterdit(t)
    local s = " " .. P.Simplifier(t) .. " "
    for _, m in ipairs(cfg.MotsInterdits) do
        if s:find(P.Simplifier(m), 1, true) then return string.Trim(m) end
    end
end

function P.Categorie(i) return cfg.Categories[i] end

-- numéro de carte de presse (stable par personnage)
function P.NumeroCarte(ply)
    local id = ply.LPPerso and tonumber(ply.LPPerso.id) or ply:GetNW2Int("lpp_perso", 0)
    if (id or 0) <= 0 then id = (tonumber(string.sub(ply:SteamID64() or "0", -5)) or 0) end
    return string.format("LI-%05d", id % 100000)
end

function P.Duree(s)
    s = math.max(0, math.floor(s or 0))
    if s >= 3600 then return string.format("%d:%02d:%02d", math.floor(s / 3600), math.floor(s / 60) % 60, s % 60) end
    return string.format("%02d:%02d", math.floor(s / 60), s % 60)
end

