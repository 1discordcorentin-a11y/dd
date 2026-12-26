-- oink.industries
-- lua source: addons/limule/lua/limule/core/sh_log.lua
--[[ Logs : Limule.Log(tag) donne un logger info / warn / error / debug.
     log.info("%d fichiers", n) formate seulement s'il y a des arguments.
     debug s'affiche avec limule_debug 1, ou une liste de tags : limule_debug "limdiscord,limule". ]]--

Limule._loggers = Limule._loggers or {}

local REALM = SERVER and "[SV]" or "[CL]"
local COL_REALM = SERVER and Color(137, 222, 255) or Color(255, 222, 102)
local COL_TAG = Color(200, 200, 200)
local COLORS = {
    info  = Color(235, 235, 235),
    warn  = Color(240, 190, 70),
    error = Color(240, 90, 90),
    debug = Color(150, 150, 150),
}

local cvDebug = CreateConVar("limule_debug", "0", FCVAR_ARCHIVE, "LimuleLib debug logs: 0, 1, or a comma list of tags")

-- Tags actifs en debug : false = aucun, true = tous, table = liste.
local debugTags = false

local function parseDebug(value)
    value = string.Trim(value or "")
    if value == "" or value == "0" then debugTags = false return end
    if value == "1" then debugTags = true return end

    debugTags = {}
    for _, tag in ipairs(string.Explode(",", value)) do
        tag = string.Trim(tag)
        if tag ~= "" then debugTags[tag] = true end
    end
end

parseDebug(cvDebug:GetString())
cvars.AddChangeCallback("limule_debug", function(_, _, new) parseDebug(new) end, "Limule.Log")

function Limule.IsDebug(tag)
    if debugTags == true then return true end
    return debugTags ~= false and debugTags[tag] == true
end

local function format(msg, ...)
    msg = tostring(msg)
    if select("#", ...) == 0 then return msg end

    local ok, out = pcall(string.format, msg, ...)
    if ok then return out end

    -- Format raté : on colle les arguments plutôt que de perdre le message.
    local parts = { msg }
    for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
    return table.concat(parts, " ")
end

function Limule.Log(tag)
    tag = tostring(tag or "limule")
    local cached = Limule._loggers[tag]
    if cached then return cached end

    local prefix = "[" .. tag .. "] "
    local function emit(level, msg, ...)
        MsgC(COL_REALM, REALM, COL_TAG, prefix, COLORS[level], format(msg, ...), "\n")
    end

    local log = {
        info  = function(msg, ...) emit("info", msg, ...) end,
        warn  = function(msg, ...) emit("warn", msg, ...) end,
        error = function(msg, ...) emit("error", msg, ...) end,
        debug = function(msg, ...)
            if Limule.IsDebug(tag) then emit("debug", msg, ...) end
        end,
    }

    Limule._loggers[tag] = log
    return log
end

local function traceback(err)
    return debug.traceback(tostring(err), 2)
end

local function pack(...)
    return { n = select("#", ...), ... }
end

--[[ Appel protégé : une erreur est affichée avec sa trace, sans casser l'appelant.
     Renvoie ok, puis les retours de fn (ou le message d'erreur). ]]--
function Limule.Try(label, fn, ...)
    local res = pack(xpcall(fn, traceback, ...))
    if not res[1] then
        ErrorNoHalt(REALM .. "[LimuleLib] " .. tostring(label) .. " failed:\n" .. tostring(res[2]) .. "\n")
        -- Collecteur d'erreurs (onglet Santé) : ErrorNoHalt ne passe pas forcément par OnLuaError.
        if Limule.ErrorLog and Limule.ErrorLog.FromTry then Limule.ErrorLog.FromTry(res[2]) end
    end
    return unpack(res, 1, res.n)
end

