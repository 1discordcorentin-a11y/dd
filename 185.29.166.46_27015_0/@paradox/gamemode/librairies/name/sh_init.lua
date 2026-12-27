-- oink.industries
-- lua source: @paradox/gamemode/librairies/name/sh_init.lua
local PLAYER = FindMetaTable("Player")
local originalName = Paradox._internalState.originalPlayerName or PLAYER.GetName
Paradox._internalState.originalPlayerName = originalName

local MIN_NAME_CHARS = 4
local MAX_NAME_BYTES = 64
local BYTE_SPACE = 32
local BYTE_APOSTROPHE = 39
local BYTE_HYPHEN = 45

local function isAsciiLetter(b)
return (b >= 65 and b <= 90) or (b >= 97 and b <= 122)
end

local function isAllowedTwoByteLetter(b1, b2)
if not b2 then return false end

if b1 == 195 then
return b2 >= 128 and b2 <= 191 and b2 ~= 151 and b2 ~= 183
end

if b1 == 197 then
return b2 == 146 or b2 == 147 or b2 == 184
end

if b1 == 208 then
return b2 >= 128 and b2 <= 191
end

if b1 == 209 then
return b2 >= 128 and b2 <= 159
end

return false
end

function Paradox.VerifyName(name)
if not isstring(name) then return end

local len = #name

if len < MIN_NAME_CHARS or len > MAX_NAME_BYTES then return end

local pos = 1
local chars = 0
local hasLetter = false
local prevSpace = false

while pos <= len do
local b1 = string.byte(name, pos)

if isAsciiLetter(b1) then
hasLetter = true
prevSpace = false
pos = pos + 1
elseif b1 == BYTE_SPACE then
if pos == 1 or pos == len or prevSpace then return end

prevSpace = true
pos = pos + 1
elseif b1 == BYTE_HYPHEN or b1 == BYTE_APOSTROPHE then
prevSpace = false
pos = pos + 1
elseif isAllowedTwoByteLetter(b1, string.byte(name, pos + 1)) then
hasLetter = true
prevSpace = false
pos = pos + 2
else
return
end

chars = chars + 1
end

if chars < MIN_NAME_CHARS or not hasLetter then return end

return true
end

function PLAYER:GetName()
local character = self:GetChar()
local name = character and character:GetName()
return name and name ~= "" and name or originalName(self)
end

function PLAYER:Nick() return self:GetName() end
function PLAYER:Name() return self:GetName() end

