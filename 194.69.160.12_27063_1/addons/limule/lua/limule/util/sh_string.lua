-- oink.industries
-- lua source: addons/limule/lua/limule/util/sh_string.lua
-- Chaînes : gabarits, UTF-8, nettoyage des textes venus des joueurs.

Limule.String = Limule.String or {}
local S = Limule.String

local EMPTY = {}

-- "Salut {name}" + { name = "Gael" } -> "Salut Gael". Une variable absente reste telle quelle.
function S.Template(str, vars)
    str = tostring(str)
    if not vars then return str end
    return (string.gsub(str, "{([%w_]+)}", function(k)
        local v = vars[k]
        if v ~= nil then return tostring(v) end
    end))
end

-- Longueur en caractères ; en octets si la chaîne n'est pas de l'UTF-8 valide.
function S.Len(str)
    return utf8.len(str) or #str
end

--[[ Majuscules qui connaissent les accents : string.upper ne touche qu'à l'ASCII (« Durée » -> « DURéE »).
     En UTF-8, à..þ s'écrivent C3 A0..BE et leurs majuscules 0x20 plus bas (÷ C3 B7 exclu) ; œ C5 93 -> Œ C5 92.
     Cyrillique : а..п D0 B0..BF -> А..П D0 90..9F, р..я D1 80..8F -> Р..Я D0 A0..AF, ё D1 91 -> Ё D0 81. ]]--
function S.Upper(str)
    str = string.upper(tostring(str))
    str = string.gsub(str, "\195([\160-\190])", function(b)
        if b == "\183" then return nil end
        return "\195" .. string.char(string.byte(b) - 32)
    end)
    str = string.gsub(str, "\197\147", "\197\146")
    str = string.gsub(str, "\208([\176-\191])", function(b) return "\208" .. string.char(string.byte(b) - 32) end)
    str = string.gsub(str, "\209([\128-\143])", function(b) return "\208" .. string.char(string.byte(b) + 32) end)
    return (string.gsub(str, "\209\145", "\208\129"))
end

-- Minuscules qui connaissent les accents (l'inverse de Upper) ; même longueur en octets, pour surligner une recherche.
function S.Lower(str)
    str = string.lower(tostring(str))
    str = string.gsub(str, "\195([\128-\158])", function(b)
        if b == "\151" then return nil end -- × C3 97 n'a pas de minuscule
        return "\195" .. string.char(string.byte(b) + 32)
    end)
    str = string.gsub(str, "\197\146", "\197\147")
    str = string.gsub(str, "\208([\144-\159])", function(b) return "\208" .. string.char(string.byte(b) + 32) end)
    str = string.gsub(str, "\208([\160-\175])", function(b) return "\209" .. string.char(string.byte(b) - 32) end)
    return (string.gsub(str, "\208\129", "\209\145"))
end

-- Lettres « à plat » pour chercher : sans accent (é -> e), ligatures dépliées (œ -> oe), apostrophes droites.
local FOLD = {}
local function fold(chars, to)
    for c in string.gmatch(chars, "[%z\1-\127\194-\244][\128-\191]*") do FOLD[c] = to end
end
fold("àáâãäå", "a") fold("æ", "ae") fold("ç", "c") fold("èéêë", "e") fold("ìíîï", "i") fold("ñ", "n")
fold("òóôõöø", "o") fold("ùúûü", "u") fold("ýÿ", "y") fold("ß", "ss") fold("œ", "oe") fold("’‘", "'")
fold("\194\160", " ") -- espace insécable
fold("ё", "е")         -- en russe, on tape souvent е pour ё

--[[ Version à plat d'un texte : minuscules, sans accents. Renvoie aussi, pour chaque octet du résultat, le premier
     et le dernier octet du caractère d'origine : une trouvaille dans la version à plat se surligne dans le vrai texte. ]]--
local cache, cached = {}, 0
function S.Fold(str)
    str = tostring(str)
    local hit = cache[str]
    if hit then return hit[1], hit[2], hit[3] end
    local low = S.Lower(str) -- même longueur en octets : ses positions sont celles de str
    local out, from, to, n = {}, {}, {}, 0
    local i, len = 1, #low
    while i <= len do
        local c = string.byte(low, i)
        local j = math.min(i + (c < 0x80 and 1 or c < 0xE0 and 2 or c < 0xF0 and 3 or 4) - 1, len)
        local ch = string.sub(low, i, j)
        local f = FOLD[ch] or ch
        out[#out + 1] = f
        for _ = 1, #f do
            n = n + 1
            from[n], to[n] = i, j
        end
        i = j + 1
    end
    local flat = table.concat(out)
    if cached > 4000 then cache, cached = {}, 0 end -- textes de l'interface : on garde, sans grossir sans fin
    cache[str], cached = { flat, from, to }, cached + 1
    return flat, from, to
end

--[[ Où q apparaît dans text, sans tenir compte des majuscules ni des accents (« theme » trouve « Thème ») :
     début et fin en octets dans text, ou nil. Pour les recherches de la lib (filtre de page, recherche du menu). ]]--
function S.FindPlain(text, q)
    if not q or q == "" then return nil end
    local flatQ = S.Fold(q)
    local flat, from, to = S.Fold(text)
    local a, b = string.find(flat, flatQ, 1, true)
    if not a then return nil end
    return from[a], to[b]
end

-- Dernier octet du n-ième caractère d'une chaîne UTF-8 valide.
-- Pas d'utf8.offset : celui de GMod saute n caractères au lieu de n - 1 (décalé d'un par rapport à Lua 5.3).
local function byteEnd(str, n)
    local pos = 1
    for _ = 1, n do
        local c = string.byte(str, pos)
        if not c then break end
        pos = pos + (c < 0x80 and 1 or c < 0xE0 and 2 or c < 0xF0 and 3 or 4)
    end
    return pos - 1
end

-- Coupe à `max` caractères sans casser un caractère UTF-8. `suffix` compte dans `max`.
function S.Truncate(str, max, suffix)
    str, suffix = tostring(str), suffix or ""
    if S.Len(str) <= max then return str end

    local keep = math.max(0, max - S.Len(suffix))
    if not utf8.len(str) then return string.sub(str, 1, keep) .. suffix end
    return string.sub(str, 1, byteEnd(str, keep)) .. suffix
end

--[[ Nettoie un texte venu d'un joueur : UTF-8 réparé, caractères de contrôle
     et d'inversion de sens (RTL) retirés, espaces aux bords coupés, longueur bornée.
     opts = { max = 255, newlines = false } ]]--
function S.Sanitize(str, opts)
    if not isstring(str) then return "" end
    opts = opts or EMPTY

    if utf8.force then str = utf8.force(str) end

    if opts.newlines then
        str = string.gsub(str, "\r\n?", "\n")
        str = string.gsub(str, "[%z\1-\8\11\12\14-\31\127]", "")
    else
        str = string.gsub(str, "[\t\r\n]+", " ")
        str = string.gsub(str, "[%z\1-\31\127]", "")
    end

    -- U+200B-U+200F, U+202A-U+202E, U+2066-U+2069
    str = string.gsub(str, "\226\128[\139-\143\170-\174]", "")
    str = string.gsub(str, "\226\129[\166-\169]", "")

    str = string.Trim(str)
    return S.Truncate(str, opts.max or 255)
end

