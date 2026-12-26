-- oink.industries
-- lua source: addons/limule/lua/limule/i18n/sh_i18n.lua
--[[ Traductions.
       Limule.Lang("limdiscord", "fr", { link = { ok = "Compte lié, {name} !" } })
       Limule.L("limdiscord.link.ok", { name = "Gael" })
       local L = Limule.I18n.For("limdiscord")  ->  L("link.ok", { name = "Gael" })
     Langue du joueur : la préférence lang s'il l'a choisie, sinon celle de son jeu.
     Repli : langue demandée, sa base (pt-br -> pt), anglais, puis la clé elle-même. ]]--

Limule.I18n = Limule.I18n or {}
local I = Limule.I18n
I.Strings = I.Strings or {}  -- [lang][clé complète] = texte
I.Known = I.Known or {}      -- [clé complète] = true, toutes langues confondues

local FALLBACK = "en"

local function normalize(code)
    code = string.lower(string.Trim(tostring(code or "")))
    return code ~= "" and code or nil
end

function Limule.Lang(ns, lang, strings)
    lang = normalize(lang)
    if not isstring(ns) or not lang or not istable(strings) then
        Limule.Log("limule").error("Limule.Lang(%s, %s): bad arguments", tostring(ns), tostring(lang))
        return
    end

    -- Les menus traduisent chez le joueur : des textes chargés seulement par le serveur n'y arriveraient pas.
    if SERVER then
        local src = string.lower(debug.getinfo(2, "S").short_src or "")
        if string.find(src, "/server/", 1, true) or string.find(src, "/sv_", 1, true) then
            Limule.Log("limule").warn("Limule.Lang(%s, %s) in a server-only file (%s): players will not see these texts", ns, lang, src)
        end
    end

    local dst = I.Strings[lang] or {}
    I.Strings[lang] = dst
    for key, text in pairs(Limule.Table.Flatten(strings)) do
        dst[ns .. "." .. key] = tostring(text)
        I.Known[ns .. "." .. key] = true
    end
end

local chains = {}

-- Langues à essayer, dans l'ordre.
local function chain(lang)
    local c = chains[lang]
    if c then return c end

    c = { lang }
    local base = string.match(lang, "^(%a+)[%-_]")
    if base and base ~= lang then c[#c + 1] = base end
    if lang ~= FALLBACK and base ~= FALLBACK then c[#c + 1] = FALLBACK end

    chains[lang] = c
    return c
end

local warned = {}

local function langOf(target)
    local lang
    if isstring(target) then lang = normalize(target)
    elseif target ~= nil then lang = I.Of(target) end
    return lang or I.Current()
end

-- Table par langue ({ fr = ..., en = ... }) : la langue voulue, sa base, l'anglais, sinon la première trouvée.
function I.Pick(v, lang)
    if not istable(v) then return v end
    for _, code in ipairs(chain(langOf(lang))) do
        if v[code] ~= nil then return v[code] end
    end
    for _, x in pairs(v) do return x end
end

-- Variables dont la valeur est elle-même un texte à traduire (table : voir Limule.Text).
local function resolveVars(vars, target)
    if not istable(vars) then return vars end
    local out
    for k, x in pairs(vars) do
        if istable(x) then
            out = out or table.Copy(vars)
            out[k] = Limule.Text(x, target)
        end
    end
    return out or vars
end

--[[ Texte traduit. `target` : un code de langue, un joueur (serveur), ou rien
     pour la langue courante (celle du joueur côté client, du serveur côté serveur).
     Une variable qui est une table est traduite d'abord : { name = { "limdiscord.name" } }. ]]--
function Limule.L(key, vars, target)
    local lang = langOf(target)

    for _, code in ipairs(chain(lang)) do
        local strings = I.Strings[code]
        local text = strings and strings[key]
        if text then return Limule.String.Template(text, resolveVars(vars, target)) end
    end

    if not warned[key] then
        warned[key] = true
        Limule.Log("limule").debug("missing translation: %s", key)
    end
    return key
end

--[[ Texte à traduire à l'affichage (libellés des addons, données du menu envoyées par le serveur) :
       "texte"                       -> tel quel
       "limdiscord.config.name"      -> traduit si c'est une clé connue
       { "limdiscord.x", { n = 2 } } -> traduit avec ses variables (un texte simple garde ses {variables} remplies)
       { fr = "...", en = "..." }    -> la langue voulue (I.Pick)
     nil reste nil ; target comme pour Limule.L. ]]--
function Limule.Text(v, target)
    if v == nil then return nil end
    if istable(v) then
        local key = v[1]
        if key == nil then
            local picked = I.Pick(v, target)
            return picked ~= nil and tostring(picked) or ""
        end
        if not isstring(key) then return "" end
        if I.Known[key] then return Limule.L(key, v[2], target) end
        return Limule.String.Template(key, resolveVars(v[2], target))
    end
    v = tostring(v)
    if I.Known[v] then return Limule.L(v, nil, target) end
    return v
end

--[[ Pluriel. Chaque langue choisit sa forme selon le nombre (règles CLDR) :
       "one"  : le singulier (1 ; en français aussi 0 : « 0 erreur ») ;
       "few"  : « peu », seulement dans certaines langues (russe : 2 à 4, 22 à 24..., mais pas 12 à 14) ;
       "many" : tout le reste.
     Limule.Plural("monaddon.errors", n, vars, cible) lit monaddon.errors_one / _few / _many, avec {n} ; une langue
     sans _few retombe sur _many. ]]--
local function slavic(n)
    local d, dd = n % 10, n % 100
    if d == 1 and dd ~= 11 then return "one" end
    if d >= 2 and d <= 4 and (dd < 12 or dd > 14) then return "few" end
    return "many"
end
local PLURAL = {
    fr = function(n) return n <= 1 and "one" or "many" end,
    ru = slavic, uk = slavic, be = slavic,
}

function I.PluralForm(lang, n)
    n = math.abs(tonumber(n) or 0)
    if n ~= math.floor(n) then return "many" end -- décimal : la forme générale
    local rule = PLURAL[lang] or PLURAL[string.match(lang or "", "^(%a+)") or ""]
    if rule then return rule(n) end
    return n == 1 and "one" or "many"
end

-- La clé existe dans cette langue ou une de ses langues de repli.
local function has(key, lang)
    for _, code in ipairs(chain(lang)) do
        if I.Strings[code] and I.Strings[code][key] then return true end
    end
    return false
end

function Limule.Plural(key, n, vars, target)
    vars = vars or {}
    vars.n = n
    local lang = langOf(target)
    local form = I.PluralForm(lang, n)
    if form == "few" and not has(key .. "_few", lang) then form = "many" end
    return Limule.L(key .. "_" .. form, vars, target)
end

-- Traducteur d'un addon : les clés sont préfixées par son id.
function I.For(ns)
    local prefix = ns .. "."
    return function(key, vars, target)
        return Limule.L(prefix .. key, vars, target)
    end
end

-- Langues qui ont au moins un texte.
function I.Available()
    local out = table.GetKeys(I.Strings)
    table.sort(out)
    return out
end

if SERVER then
    local cvServer = CreateConVar("limule_sv_lang", FALLBACK, FCVAR_ARCHIVE, "LimuleLib: language of server messages")

    function I.Current()
        return normalize(cvServer:GetString()) or FALLBACK
    end

    -- Le client annonce sa langue par une convar userinfo (messages envoyés par le serveur : notifications, chat).
    function I.Of(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return I.Current() end
        return normalize(ply:GetInfo("limule_lang_active")) or FALLBACK
    end
else
    local Prefs = Limule.Prefs
    Prefs.Migrate("lang", "limule_lang", "string")
    local cvGame = GetConVar("gmod_language")
    CreateClientConVar("limule_lang_active", FALLBACK, false, true, "LimuleLib: resolved language, sent to the server")

    --[[ Langues encore en test : jamais prises par le mode automatique (un joueur au GMod en russe reste en anglais) ;
         seulement si le joueur les choisit lui-même (Préférences, fonctions expérimentales allumées). ]]--
    I.Experimental = I.Experimental or { ru = true }

    local function resolve()
        local chosen = normalize(tostring(Prefs.Get("lang", "")))
        if chosen then return chosen end
        local game = cvGame and normalize(cvGame:GetString())
        if game and not I.Experimental[game] then return game end
        return FALLBACK
    end

    I.Lang = I.Lang or resolve()

    function I.Current() return I.Lang end
    function I.Of() return I.Lang end

    local function refresh()
        local lang = resolve()
        RunConsoleCommand("limule_lang_active", lang)
        if lang == I.Lang then return end
        I.Lang = lang
        Limule.Hooks.Run("Limule.LanguageChanged", lang)
    end

    Prefs.OnChange("lang", "Limule.I18n", refresh)
    cvars.AddChangeCallback("gmod_language", refresh, "Limule.I18n")
    refresh()
end

