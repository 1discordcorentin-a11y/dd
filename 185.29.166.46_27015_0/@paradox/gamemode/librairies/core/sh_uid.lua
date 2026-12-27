-- oink.industries
-- lua source: @paradox/gamemode/librairies/core/sh_uid.lua
Paradox.UID = Paradox.UID or {}

Paradox._internalState.UIDContainer = Paradox._internalState.UIDContainer or {}

local c = Paradox._internalState.UIDContainer

function Paradox.UID:RegisterUniqueID(cat, str)
if c[cat] and c[cat].str[str] then return end

c[cat] = c[cat] or {
str = {},
ids = {},
}

local n = #c[cat].ids + 1
c[cat].str[str] = n
c[cat].ids[n] = str

return n
end

function Paradox.UID:GetUniqueByStr(cat, str)
assert(c[cat], "Paradox UID: This category doesn't exist")
return c[cat].str[str]
end

function Paradox.UID:GetUniqueByID(cat, id)
assert(c[cat], "Paradox UID: This category doesn't exist")
return c[cat].ids[id]
end

