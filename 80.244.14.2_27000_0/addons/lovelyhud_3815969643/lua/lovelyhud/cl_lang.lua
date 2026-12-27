-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_lang.lua
--[[
    lovelyHud – Languages

    Every text on screen is written in English in the code and goes through LovelyHud.L, which
    puts in the player's language. The translations live in lovelyhud/lang/<code>.lua, keyed by
    the English text, so a text without a translation simply stays English.

    Players pick their language in the editor (or with "lovelyhud_language" in the console):
    "system" (the default) follows the language Garry's Mod is set to, "en" and "de" pick one.
]]

local cvLanguage = CreateClientConVar("lovelyhud_language", "system", true, false, "lovelyHud's language: system (the game's language), en or de")

-- code -> { name = its own name ("Deutsch"), phrases = English text -> translation }
LovelyHud.Languages = LovelyHud.Languages or {}
LovelyHud.LanguageOrder = LovelyHud.LanguageOrder or {} -- codes in the order the editor lists them

local current, phrases = "en", {}

-- The language Garry's Mod is set to, if lovelyHud has it ("de", also for "de-ch"), else English
function LovelyHud.GameLanguage()
    local cv = GetConVar("gmod_language")
    local code = string.lower(cv and cv:GetString() or "")
    if LovelyHud.Languages[code] then return code end
    code = string.match(code, "^%a+") or ""
    return LovelyHud.Languages[code] and code or "en"
end

-- What the player picked: "system" or a language code
function LovelyHud.LanguageSetting()
    local setting = cvLanguage:GetString()
    return LovelyHud.Languages[setting] and setting or "system"
end

-- The language in use: "en", "de", …
function LovelyHud.Language()
    return current
end

-- Switches when the setting or the game's language changed. Open windows that were built in the
-- old language listen for "LovelyHud_LanguageChanged".
local function Refresh()
    local setting = LovelyHud.LanguageSetting()
    local code = setting == "system" and LovelyHud.GameLanguage() or setting
    if code == current then return end
    current, phrases = code, LovelyHud.Languages[code].phrases
    hook.Run("LovelyHud_LanguageChanged", code)
end

function LovelyHud.SetLanguage(setting)
    cvLanguage:SetString(setting)
    Refresh()
end

function LovelyHud.AddLanguage(code, name, list)
    if not LovelyHud.Languages[code] then table.insert(LovelyHud.LanguageOrder, code) end
    LovelyHud.Languages[code] = { name = name, phrases = list }
    if code == current then phrases = list end
    Refresh()
end

LovelyHud.AddLanguage("en", "English", {})

-- The text in the player's language. {1}, {2}, … get the other arguments:
-- L("Area \"{1}\" saved", name)
function LovelyHud.L(text, ...)
    local out = phrases[text] or text
    if select("#", ...) == 0 then return out end

    local args = { ... }
    return (string.gsub(out, "{(%d)}", function(i)
        local value = args[tonumber(i)]
        if value ~= nil then return tostring(value) end
    end))
end

-- The setting can also change in the console, and the game's language in GMod's options
local nextCheck = 0
hook.Add("Think", "LovelyHud_Language", function()
    local now = RealTime()
    if now < nextCheck then return end
    nextCheck = now + 1
    Refresh()
end)

