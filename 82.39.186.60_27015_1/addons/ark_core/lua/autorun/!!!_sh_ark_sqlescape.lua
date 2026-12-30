-- oink.industries
-- lua source: addons/ark_core/lua/autorun/!!!_sh_ark_sqlescape.lua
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

-- ARK_SQLEscape — échappement SQL PUR LUA, sans toucher à la connexion.
--
-- POURQUOI (mesuré en prod, 05/08/2026)
--
-- L'ancien `ArkaiaDB.connection:escape(s)` est une fonction C SYNCHRONE qui prend le
-- mutex de la connexion mysqloo. mysqloo n'a qu'une connexion et un worker :
-- si le worker exécute une requête au moment de l'appel, le MAIN THREAD est
-- bloqué jusqu'à la fin de cette requête. Le tick entier gèle.
--
-- Preuve en live (14 joueurs) : une requête `SELECT SLEEP(0.4)` lancée, puis
-- `connection:escape("x")` 150 ms plus tard sur le main thread → 302 ms de
-- blocage, soit exactement le reliquat du SLEEP.
--
-- Conséquence diagnostique : le hook qui appelait escape apparaît comme le
-- coupable dans les profils alors qu'il n'est que la VICTIME. Le gel du 16h21
-- accusait ArkSecurity_CheckIPSpawn à 638 ms pour cette seule raison. Deux
-- `[SLOW]` aux durées quasi identiques = signature de file d'attente, jamais
-- de deux requêtes réellement lentes.
--
-- Ce helper décorrèle totalement l'échappement du worker : plus aucun mutex,
-- coût constant, aucun gel possible.
--
-- CORRECTION DE L'ÉCHAPPEMENT
--
-- Jeu de caractères STRICTEMENT identique à `mysql_real_escape_string` :
-- NUL, \n, \r, \, ', " et Ctrl-Z (0x1A). Ni plus, ni moins — échapper un
-- caractère de plus (\b, \t…) CHANGERAIT la valeur stockée.
--
-- Sûr octet par octet parce que toutes les tables du projet sont en utf8mb4
-- (ASCII-compatible). Le piège des jeux multi-octets où un octet de
-- continuation peut valoir 0x5C (GBK, Big5, SJIS) ne s'applique pas ici.
--
-- ⚠️ NE JAMAIS remplacer par `sql.SQLStr` : c'est l'échappement SQLite, il ne
-- traite PAS l'antislash → injection SQL directe sur MySQL.

local ESCAPE_MAP = {
    ["\0"]   = "\\0",
    ["\n"]   = "\\n",
    ["\r"]   = "\\r",
    ["\\"]   = "\\\\",
    ["'"]    = "\\'",
    ["\""]   = "\\\"",
    ["\26"]  = "\\Z",
}

local ESCAPE_PATTERN = "[%z\n\r\\'\"\26]"

local gsub, type_ = string.gsub, type
local format, floor = string.format, math.floor

-- Retourne la valeur échappée SANS quotes (comme connection:escape).
-- L'appelant reste responsable de ses quotes, exactement comme avant.
function ARK_SQLEscape(value)
    local t = type_(value)
    if t == "number" then
        -- Un nombre n'a rien à échapper, mais il ne doit SURTOUT pas passer par
        -- tostring() : en LuaJIT tout nombre est un double formaté en "%.14g",
        -- donc un entier long en ressort en notation scientifique
        -- (76561198169682777 -> "7.6561198169683e+16"). Écrire ça dans une
        -- colonne d'ID, c'est la même corruption silencieuse que le SteamID64
        -- passé en clé JSON. "%.0f" donne l'écriture décimale complète, sans
        -- exposant, pour tout entier représentable.
        if value == floor(value) and value < 1e18 and value > -1e18 then
            return format("%.0f", value)
        end
        return format("%.17g", value)
    end
    if t ~= "string" then
        -- Échec BRUYANT sur les autres types, comme l'ancienne fonction C qui
        -- refusait tout ce qui n'était pas une chaîne. Coercer silencieusement
        -- écrirait la chaîne "nil", "true" ou "table: 0x..." en base : une
        -- donnée fausse qui survit au redémarrage, bien pire qu'une erreur Lua
        -- que l'on voit tout de suite. À l'appelant de poser son `or ""`.
        error("ARK_SQLEscape : type non supporte (" .. t .. "). "
            .. "Convertir explicitement avant l'appel.", 2)
    end
    return (gsub(value, ESCAPE_PATTERN, ESCAPE_MAP))
end

-- Confort : valeur échappée ET quotée.
function ARK_SQLQuote(value)
    return "'" .. ARK_SQLEscape(value) .. "'"
end

-- AUTO-TEST AU CHARGEMENT.
--
-- `%z` (NUL dans une classe de motif) est l'idiome Lua 5.1, donc valide sous le
-- LuaJIT de GMod, mais RETIRÉ en Lua 5.2+. Si ce fichier tournait un jour sur un
-- runtime différent, le motif cesserait de matcher le NUL — en silence, et une
-- primitive de sécurité qui échoue en silence est une faille.
-- On vérifie donc le résultat réel sur les vecteurs qui comptent, au boot.
-- Coût : une poignée de gsub, une seule fois.
do
    local BS, SQ = string.char(92), string.char(39)
    local CASES = {
        { "O" .. SQ .. "Brien",  "O" .. BS .. SQ .. "Brien" },
        { "a" .. BS .. "b",      "a" .. BS .. BS .. "b"     },
        { "l\nf",                "l" .. BS .. "nf"          },
        { "c\rr",                "c" .. BS .. "rr"          },
        { "z\26z",               "z" .. BS .. "Zz"          },
        { "n\0n",                "n" .. BS .. "0n"          },
        { 'q"q',                 "q" .. BS .. '"q'          },
        -- Le vecteur qui distingue un vrai échappement MySQL d'un échappement
        -- SQLite : l'antislash DOIT être doublé, sinon il neutralise la quote
        -- échappée qui suit et rouvre la chaîne.
        { BS .. SQ .. " OR 1=1", BS .. BS .. BS .. SQ .. " OR 1=1" },
    }
    for _, c in ipairs(CASES) do
        local got = ARK_SQLEscape(c[1])
        if got ~= c[2] then
            local msg = "[ARK_SQLEscape] AUTO-TEST ECHOUE : entree " .. string.format("%q", c[1])
                .. " -> " .. string.format("%q", got) .. " au lieu de " .. string.format("%q", c[2])
                .. ". L'ECHAPPEMENT SQL EST CASSE (faille d'injection)."
            ErrorNoHalt(msg .. "\n")

            -- ÉCHEC FERMÉ. Se contenter d'un log laisserait tourner un serveur
            -- dont TOUTES les requêtes deviennent injectables — personne ne lit
            -- la console à temps. On remplace l'échappeur par une fonction qui
            -- lève : chaque construction de requête avorte bruyamment, la
            -- fonctionnalité concernée casse, mais aucune valeur non échappée
            -- n'atteint la base. Une primitive de sécurité doit échouer FERMÉ.
            ARK_SQLEscape = function() error(msg, 2) end
            ARK_SQLQuote  = function() error(msg, 2) end
            break
        end
    end
end

if SERVER then
    -- Attaché aussi à ArkaiaDB pour les appelants qui préfèrent la forme
    -- méthode. ArkaiaDB est défini par le connecteur, HORS de ce dépôt, et
    -- peut charger après ce fichier : on l'accroche au hook de connexion.
    local function AttachToArkaiaDB()
        if ArkaiaDB then ArkaiaDB.Escape = function(_, v) return ARK_SQLEscape(v) end end
    end
    AttachToArkaiaDB()
    hook.Add("ArkaiaDBConnected", "ARK_SQLEscape_Attach", AttachToArkaiaDB)

    -- GARDE-FOU sql_mode.
    --
    -- Si le serveur tourne en NO_BACKSLASH_ESCAPES, l'antislash n'est plus un
    -- caractère d'échappement et il faudrait doubler les quotes à la place :
    -- notre échappement serait alors FAUX, donc une porte d'injection.
    -- mysql_real_escape_string, lui, interroge le mode du serveur.
    -- Ce n'est pas le mode par défaut de MariaDB, mais on ne le SUPPOSE pas :
    -- on le vérifie une fois à la connexion et on hurle si jamais il est actif.
    hook.Add("ArkaiaDBConnected", "ARK_SQLEscape_ModeCheck", function()
        -- Timer NOMME : ce hook refire a chaque reconnexion mysqloo et des
        -- timer.Simple anonymes s'empileraient (une requete de plus par
        -- reconnexion, indefiniment). timer.Create remplace le precedent.
        timer.Create("ARK_SQLEscape_ModeCheck", 25, 1, function()
            if not (ArkaiaDB and ArkaiaDB.ArkaiaRunQuery) then return end
            ArkaiaDB:ArkaiaRunQuery("SELECT @@sql_mode AS m;", function(rows, err)
                if err or not rows or not rows[1] then return end
                local mode = tostring(rows[1].m or "")
                if string.find(mode, "NO_BACKSLASH_ESCAPES", 1, true) then
                    local msg = "[ARK_SQLEscape] DANGER : le serveur MySQL tourne en "
                        .. "NO_BACKSLASH_ESCAPES. L'echappement par antislash est INVALIDE "
                        .. "dans ce mode : ARK_SQLEscape serait une faille d'injection. "
                        .. "Retirer ce mode du sql_mode serveur."
                    ErrorNoHalt(msg .. "\n")

                    -- ÉCHEC FERMÉ, même politique que l'auto-test : on ne laisse
                    -- pas tourner un serveur dont l'échappement est invalide.
                    -- Les écritures casseront bruyamment — c'est le comportement
                    -- voulu face à une injection généralisée.
                    ARK_SQLEscape = function() error(msg, 2) end
                    ARK_SQLQuote  = function() error(msg, 2) end
                end
            end)
        end)
    end)
end

