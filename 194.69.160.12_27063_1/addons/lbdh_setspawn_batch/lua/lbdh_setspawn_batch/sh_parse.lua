-- oink.industries
-- lua source: addons/lbdh_setspawn_batch/lua/lbdh_setspawn_batch/sh_parse.lua
--[[---------------------------------------------------------------------------
    LBDH Set Spawn en masse -- partie partagee.

    Transforme le texte colle par l'admin en liste de commandes de jobs, puis
    resout ces commandes en equipes DarkRP (RPExtraTeams).

    Le nettoyage est volontairement permissif : on doit pouvoir coller aussi
    bien une liste brute

        specialite_all_mg
        specialite_all_funker

    qu'un bloc de commandes recopiees depuis un pense-bete

        /setspawn specialite_all_mg   -- MG allemand
        !setspawn specialite_all_funker

    ou une simple enumeration "a, b ; c". Les jokers * et ? sont acceptes.

    L'analyse est refaite cote SERVEUR sur le texte recu : le client ne fait
    que de l'affichage, il ne decide de rien.
-----------------------------------------------------------------------------]]

LBDH_SetSpawnBatch = LBDH_SetSpawnBatch or {}

local M = LBDH_SetSpawnBatch

-- Modes d'application (equivalents des commandes DarkRP d'origine).
M.MODE_SET    = 1 -- /setspawn    : efface les spawns du job et en pose un seul
M.MODE_ADD    = 2 -- /addspawn    : ajoute un spawn supplementaire
M.MODE_REMOVE = 3 -- /removespawn : efface les spawns du job

-- Origine de la position appliquee.
M.POS_SELF = 1 -- la position de l'admin
M.POS_AIM  = 2 -- le point vise (trace calculee cote serveur)

M.MaxTextLength = 32000 -- garde-fou reseau (le net a une limite de 64 ko)
M.MaxTokens     = 512   -- garde-fou sur le nombre d'entrees d'une liste

-- Noms de commandes a jeter quand on colle des lignes completes du type
-- "/setspawn xxx". On ne les jette QUE si le mot ouvre la ligne ou s'il etait
-- prefixe par / ou ! : un job du serveur peut tres bien s'appeler comme une
-- commande (celui de LBDH dont la commande est justement "spawn"), et il ne
-- doit pas disparaitre de la liste.
local KEYWORDS = {
    ["setspawn"]  = true, ["addspawn"]  = true, ["removespawn"]  = true,
    ["setspawns"] = true, ["addspawns"] = true, ["removespawns"] = true,
}

-------------------------------------------------------------------------------
-- ANALYSE DU TEXTE COLLE
-------------------------------------------------------------------------------

--- Decoupe `text` en commandes de jobs, dans l'ordre, sans doublon.
--- Ignore les commentaires (--, //, #), les prefixes de chat (/ ! .) et les
--- mots-cles de commande (setspawn...). Separateurs : espaces, tabulations,
--- retours a la ligne, virgules, points-virgules, barres verticales.
function M.Parse(text)
    local out, seen = {}, {}
    if not isstring(text) then return out end

    text = string.sub(text, 1, M.MaxTextLength)
    text = string.gsub(text, "\r", "\n")

    for rawLine in string.gmatch(text .. "\n", "([^\n]*)\n") do
        local line = string.gsub(rawLine, "%-%-.*$", "") -- commentaire Lua
        line = string.gsub(line, "//.*$", "")            -- commentaire //
        line = string.gsub(line, "#.*$", "")             -- commentaire #

        local rank = 0
        for rawToken in string.gmatch(line, "[^%s,;|]+") do
            rank = rank + 1

            local prefixed = string.match(rawToken, "^[/!]") ~= nil

            local token = string.lower(rawToken)
            token = string.gsub(token, "^[/!%.]+", "")          -- /setspawn, !setspawn
            token = string.gsub(token, "[\"'`%(%)%[%]{}]", "")  -- guillemets, parentheses
            token = string.gsub(token, "[,;:%.]+$", "")         -- ponctuation finale

            local isCommandWord = KEYWORDS[token] and (rank == 1 or prefixed)

            if token ~= "" and not isCommandWord and string.match(token, "^[%w_%-%*%?]+$") then
                if not seen[token] then
                    seen[token] = true
                    out[#out + 1] = token
                    if #out >= M.MaxTokens then return out end
                end
            end
        end
    end

    return out
end

-------------------------------------------------------------------------------
-- RESOLUTION EN JOBS DARKRP
-------------------------------------------------------------------------------

function M.HasWildcard(token)
    return string.find(token, "[%*%?]") ~= nil
end

--- Convertit "specialite_*" en motif Lua ancre. PatternSafe echappe les
--- caracteres magiques, on re-ouvre ensuite uniquement * et ?.
function M.TokenToPattern(token)
    local pat = string.PatternSafe(token)
    pat = string.gsub(pat, "%%%*", ".-")
    pat = string.gsub(pat, "%%%?", ".")
    return "^" .. pat .. "$"
end

--- Index des jobs : table commande -> teamID, et liste triee par commande.
--- RPExtraTeams est partage (le client le recoit), donc utilisable des deux
--- cotes -- le menu s'en sert pour l'apercu en direct.
function M.BuildJobIndex()
    local byCmd, list = {}, {}

    for id, t in pairs(RPExtraTeams or {}) do
        if istable(t) and isstring(t.command) and t.command ~= "" then
            local cmd = string.lower(t.command)
            byCmd[cmd] = id
            list[#list + 1] = {id = id, command = cmd, name = t.name or cmd}
        end
    end

    table.sort(list, function(a, b) return a.command < b.command end)

    return byCmd, list
end

--- Resout une liste de commandes (jokers compris) en jobs.
--- Retourne : resolved = { {id, command, name}, ... } (sans doublon, ordre de
--- la liste), unknown = commandes qui ne correspondent a aucun job.
function M.Resolve(tokens)
    local byCmd, list = M.BuildJobIndex()
    local resolved, unknown, seen = {}, {}, {}

    for _, token in ipairs(tokens or {}) do
        if M.HasWildcard(token) then
            local pat, matched = M.TokenToPattern(token), 0

            for _, job in ipairs(list) do
                if string.match(job.command, pat) then
                    matched = matched + 1
                    if not seen[job.id] then
                        seen[job.id] = true
                        resolved[#resolved + 1] = job
                    end
                end
            end

            if matched == 0 then unknown[#unknown + 1] = token end
        else
            local id = byCmd[token]

            if id then
                if not seen[id] then
                    seen[id] = true
                    resolved[#resolved + 1] = {
                        id = id,
                        command = token,
                        name = RPExtraTeams[id].name or token,
                    }
                end
            else
                unknown[#unknown + 1] = token
            end
        end
    end

    return resolved, unknown
end

function M.ModeName(mode)
    if mode == M.MODE_ADD then return "ajout" end
    if mode == M.MODE_REMOVE then return "suppression" end
    return "remplacement"
end

-------------------------------------------------------------------------------
-- DECLARATION DES COMMANDES CHAT (partagee : le client doit les connaitre)
-------------------------------------------------------------------------------

--- Selon l'ordre de chargement, DarkRP peut ne pas encore exister quand
--- lua/autorun tourne : on differe alors sur Initialize.
---
--- Exposee sur M : sv_apply.lua la rappelle juste avant de poser les callbacks.
--- Une commande declaree ici sans son define serveur fait planter sv_chat.lua
--- des qu'un joueur la tape ("attempt to call field 'callback'"), donc cote
--- serveur les deux moities doivent partir du meme endroit.
--- Rejouable : declareChatCommand fusionne dans l'entree existante et ne
--- touche jamais au champ callback.
function M.DeclareChatCommands()
    if not DarkRP or not DarkRP.declareChatCommand then return end

    DarkRP.declareChatCommand{
        command = "setspawns",
        description = "Ouvre le menu de spawn en masse (ou applique la liste donnee en argument)",
        delay = 1.5,
    }

    DarkRP.declareChatCommand{
        command = "addspawns",
        description = "Ajoute un spawn a plusieurs jobs d'un coup (liste de commandes de jobs)",
        delay = 1.5,
    }

    DarkRP.declareChatCommand{
        command = "removespawns",
        description = "Supprime les spawns de plusieurs jobs d'un coup (liste de commandes de jobs)",
        delay = 1.5,
    }
end

-- Le client n'a que ce fichier pour connaitre les commandes (F4, autocompletion).
-- Le serveur, lui, passe par sv_apply.lua qui declare et definit d'un bloc.
M.DeclareChatCommands()
hook.Add("Initialize",            "LBDH_SetSpawnBatch_Declare", M.DeclareChatCommands)
hook.Add("InitPostEntity",        "LBDH_SetSpawnBatch_Declare", M.DeclareChatCommands)
hook.Add("DarkRPFinishedLoading", "LBDH_SetSpawnBatch_Declare", M.DeclareChatCommands)

