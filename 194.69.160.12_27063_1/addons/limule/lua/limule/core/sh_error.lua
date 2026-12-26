-- oink.industries
-- lua source: addons/limule/lua/limule/core/sh_error.lua
--[[ Erreurs structurées, passées aux callbacks : cb(false, err).
       local err = Limule.Error("limule.http.rate_limited", { wait = 3 }, { retryable = true })
       err.code, err.vars, err.retryable, err.data, err.cause
       err:Message()     -- traduit, via la clé <ns>.error.<reste>, ici limule.error.http.rate_limited
       err:Message(ply)  -- dans la langue du joueur (serveur)
       err:Text()        -- { clé, vars } à traduire plus tard (Limule.Text), par exemple chez le joueur
     Le code commence toujours par le namespace de l'addon. ]]--

Limule.Errors = Limule.Errors or {}
local E = Limule.Errors

local meta = E.Meta or {}
E.Meta = meta
meta.__index = meta

-- Clé de traduction du code : "limdiscord.link.expired" -> "limdiscord.error.link.expired".
local function langKey(code)
    local ns, rest = string.match(code, "^([^%.]+)%.(.+)$")
    if not ns then return code end
    return ns .. ".error." .. rest
end

function meta:Message(target)
    if self.translated then return self.translated end
    local key = langKey(self.code)
    local text = Limule.L(key, self.vars, target)
    if text ~= key then return text end
    return self.fallback or self.code
end

-- Texte à traduire à l'affichage (Limule.Text), pour l'envoyer à un joueur qui le traduira chez lui.
function meta:Text()
    if self.translated then return self.translated end
    local key = langKey(self.code)
    if Limule.I18n.Known[key] then return { key, self.vars } end
    return self.fallback or self.code
end

function meta:__tostring()
    return "[" .. self.code .. "] " .. self:Message()
end

--[[ opts = {
       retryable = false,   -- réessayer peut marcher (réseau, 429, timeout)
       data = nil,          -- détails pour le code appelant (statut HTTP, requête...)
       cause = nil,         -- erreur d'origine (texte ou Limule.Error)
       message = nil,       -- texte de secours si la traduction manque
       translated = nil,    -- texte déjà traduit, gardé tel quel (erreur reçue du serveur, ex. Limule.Net.Call)
     } ]]--
function Limule.Error(code, vars, opts)
    opts = opts or {}
    return setmetatable({
        code = tostring(code),
        vars = vars,
        retryable = opts.retryable == true,
        data = opts.data,
        cause = opts.cause,
        fallback = opts.message,
        translated = opts.translated,
    }, meta)
end

function Limule.IsError(v)
    return getmetatable(v) == meta
end

-- Transforme n'importe quelle valeur d'échec (texte, nil...) en Limule.Error.
function E.From(v, code)
    if Limule.IsError(v) then return v end
    local cause = v ~= nil and tostring(v) or nil
    -- Le message ne garde que la première ligne ; la trace complète reste dans cause.
    local short = cause and string.match(cause, "^[^\n]*") or "?"
    return Limule.Error(code or "limule.internal", { cause = short }, { cause = cause })
end

