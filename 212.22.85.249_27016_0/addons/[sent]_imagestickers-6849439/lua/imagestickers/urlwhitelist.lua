-- oink.industries
-- lua source: addons/[sent]_imagestickers-6849439/lua/imagestickers/urlwhitelist.lua
-- The local player's image URL whitelist: gurl's defaults, minus rules the user disabled,
-- plus rules the user added. Persisted to data/imagestickers/url_whitelist.json.
-- Fires the "march.imagestickers.whitelistchanged" hook whenever the effective rules change.
local gurl = ImageStickers.gurl

ImageStickers.URLWhitelist = {}
local Store = ImageStickers.URLWhitelist

local savePath = "imagestickers/url_whitelist.json"

local state = {
    disabled = {}, -- [entry key] = true, for defaults and custom rules alike
    custom = {}    -- list of {type, text}
}
local compiled

local function rebuild()
    local entries = {}
    for _, rule in ipairs(Store.GetRules()) do
        if rule.enabled then
            entries[#entries + 1] = {rule.type, rule.text}
        end
    end

    compiled = gurl.new(entries)
    hook.Run("march.imagestickers.whitelistchanged")
end

local function save()
    local disabled = table.GetKeys(state.disabled)
    table.sort(disabled)

    file.CreateDir(string.GetPathFromFilename(savePath))
    file.Write(savePath, util.TableToJSON({disabled = disabled, custom = state.custom}, true))
end

local function load()
    local data = util.JSONToTable(file.Read(savePath, "DATA") or "") or {}

    state.disabled = {}
    for _, key in ipairs(data.disabled or {}) do
        state.disabled[key] = true
    end

    state.custom = {}
    for _, entry in ipairs(data.custom or {}) do
        local typ, txt = tonumber(entry[1]), entry[2]
        if gurl.validate_entry(typ, txt) then
            state.custom[#state.custom + 1] = {typ, txt}
        end
    end
end

local function findCustom(key)
    for i, entry in ipairs(state.custom) do
        if gurl.entry_key(entry[1], entry[2]) == key then return i end
    end
end

---@return {key: string, type: number, text: string, default: boolean, enabled: boolean}[]
function Store.GetRules()
    local rules = {}
    local function add(entry, isDefault)
        local key = gurl.entry_key(entry[1], entry[2])
        rules[#rules + 1] = {
            key = key,
            type = entry[1],
            text = entry[2],
            default = isDefault,
            enabled = not state.disabled[key]
        }
    end

    for _, entry in ipairs(gurl.default_entries) do add(entry, true) end
    for _, entry in ipairs(state.custom) do add(entry, false) end
    return rules
end

---@return boolean ok
---@return string reason
function Store.Check(url)
    return compiled:check_url(url)
end

function Store.SetEnabled(key, enabled)
    state.disabled[key] = (not enabled) or nil
    save()
    rebuild()
end

---@return boolean ok
---@return string? err
function Store.AddCustom(typ, txt)
    txt = gurl.normalize_entry(typ, txt)
    local ok, err = gurl.validate_entry(typ, txt)
    if not ok then return false, err end

    local key = gurl.entry_key(typ, txt)
    for _, rule in ipairs(Store.GetRules()) do
        if rule.key == key then
            if rule.enabled then return false, "rule already exists" end
            -- Re-adding a disabled rule just turns it back on
            Store.SetEnabled(key, true)
            return true
        end
    end

    state.custom[#state.custom + 1] = {typ, txt}
    save()
    rebuild()
    return true
end

---Removes a user-added rule. Default rules can only be disabled.
function Store.RemoveCustom(key)
    local index = findCustom(key)
    if not index then return end

    table.remove(state.custom, index)
    state.disabled[key] = nil
    save()
    rebuild()
end

function Store.ResetToDefaults()
    state.disabled = {}
    state.custom = {}
    save()
    rebuild()
end

load()
rebuild()

