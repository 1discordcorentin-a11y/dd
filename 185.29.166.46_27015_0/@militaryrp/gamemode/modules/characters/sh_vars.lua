-- oink.industries
-- lua source: @militaryrp/gamemode/modules/characters/sh_vars.lua
local migrationDate = ParadoxMRP.Settings.schemaMigration


Paradox.RegisterPlayerVar("isVIP", Paradox.Types.BOOL, {
nullable = false,
defaultValue = false,
globalShare = true,
saveSQL = { date = migrationDate },
})

Paradox.RegisterPlayerVar("extraCharSlots", Paradox.Types.SHORT, {
nullable = false,
defaultValue = 0,
globalShare = false,
saveSQL = { date = migrationDate },
})

Paradox.RegisterPlayerVar("boutiquePoints", Paradox.Types.INT, {
nullable = false,
defaultValue = 0,
globalShare = false,
saveSQL = { date = migrationDate },
})

Paradox.RegisterPlayerVar("totalPlaytime", Paradox.Types.INT, {
nullable = false,
defaultValue = 0,
globalShare = true,
saveSQL = { date = "20261128" },
})


Paradox.RegisterCharacterVar("faction", Paradox.Types.STRING, {
nullable = false,
defaultValue = "",
globalShareOnSelect = true,
sendPermanently = true,
saveSQL = { date = migrationDate },
})


Paradox.RegisterCharacterVar("regimentID", Paradox.Types.STRING, {
nullable = false,
defaultValue = "",
globalShareOnSelect = true,
sendPermanently = false,
saveSQL = false,
})

Paradox.RegisterCharacterVar("rankID", Paradox.Types.SHORT, {
nullable = false,
defaultValue = 1,
globalShareOnSelect = true,
sendPermanently = true,
saveSQL = { date = migrationDate },
})

Paradox.RegisterCharacterVar("xp", Paradox.Types.INT, {
nullable = false,
defaultValue = 0,
globalShareOnSelect = false,
sendPermanently = true,
saveSQL = { date = migrationDate },
})

Paradox.RegisterCharacterVar("level", Paradox.Types.SHORT, {
nullable = false,
defaultValue = 1,
globalShareOnSelect = true,
sendPermanently = true,
saveSQL = { date = migrationDate },
})

Paradox.RegisterCharacterVar("sex", Paradox.Types.STRING, {
nullable = false,
defaultValue = "homme",
globalShareOnSelect = false,
sendPermanently = true,
saveSQL = { date = migrationDate },
})

Paradox.RegisterCharacterVar("age", Paradox.Types.SHORT, {
nullable = false,
defaultValue = 20,
globalShareOnSelect = false,
sendPermanently = true,
saveSQL = { date = migrationDate },
})

Paradox.RegisterCharacterVar("description", Paradox.Types.STRING, {
nullable = false,
defaultValue = "",
globalShareOnSelect = false,
sendPermanently = true,
saveSQL = { date = migrationDate },
})

Paradox.RegisterCharacterVar("skin", Paradox.Types.SHORT, {
nullable = false,
defaultValue = 0,
globalShareOnSelect = false,
sendPermanently = true,
saveSQL = { date = migrationDate },
})

Paradox.RegisterCharacterVar("nickname", Paradox.Types.STRING, {
nullable = false,
defaultValue = "",
globalShareOnSelect = true,
sendPermanently = true,
saveSQL = { date = "20261228" },
})

Paradox.RegisterCharacterVar("forceRename", Paradox.Types.BOOL, {
nullable = false,
defaultValue = false,
globalShareOnSelect = false,
sendPermanently = false,
saveSQL = { date = "20261228" },
})

local function hasVIPPrivilege(ply)
local access = ParadoxMRP.Access
if access and isfunction(access.HasPrivilege) then
return access.HasPrivilege(ply, "paradoxmrp.vip_slots") == true
end

return false
end

function ParadoxMRP.IsVIP(ply)
if not IsValid(ply) then return false end

return hasVIPPrivilege(ply) or (isfunction(ply.GetIsVIP) and ply:GetIsVIP() == true)
end

function ParadoxMRP.GetCharacterSlotStatus(ply)
local valid = IsValid(ply)
local hasShopSlot = valid and ply:GetExtraCharSlots() > 0 or false
local isVIP = valid and ParadoxMRP.IsVIP(ply) or false
local unlocked = ParadoxMRP.Settings.defaultCharacterSlots
+ (hasShopSlot and 1 or 0)
+ (isVIP and 1 or 0)
local maxSlots = math.min(unlocked, ParadoxMRP.Settings.maxCharacterSlots)

return {
maxSlots = maxSlots,
totalSlots = ParadoxMRP.Settings.maxCharacterSlots,
hasShopSlot = hasShopSlot,
isVIP = isVIP,
slotPrice = ParadoxMRP.Settings.extraSlotCostPB,
boutiquePoints = valid and ply:GetBoutiquePoints() or 0,
}
end

local NAME_PART_MIN = 2
local NAME_PART_MAX = 32
local NICKNAME_MIN = 2
local NICKNAME_MAX = 20
local CODE_HYPHEN = 0x2D
local CODE_APOSTROPHE = 0x27

local ERR_NAME_LENGTH = "Doit contenir entre 2 et 32 caractères."
local ERR_NAME_CHARS = "Lettres, accents français, tiret (-) et apostrophe (') uniquement "
.. "(sans espaces, chiffres ni guillemets)."
local ERR_LAST_CHARS = "Lettres, accents français, tiret (-), apostrophe (') et espace simple uniquement "
.. "(sans chiffres ni guillemets)."
local ERR_NICK_LENGTH = "Doit contenir entre 2 et 20 caractères."
local ERR_NICK_CHARS = "Lettres, accents français et tiret (-) uniquement "
.. "(sans espaces, chiffres, apostrophes ni guillemets)."

local function isAllowedLatinLetter(cp)
if (cp >= 0x41 and cp <= 0x5A) or (cp >= 0x61 and cp <= 0x7A) then
return true
end

if (cp >= 0xC0 and cp <= 0xD6) or (cp >= 0xD8 and cp <= 0xF6)
or (cp >= 0xF8 and cp <= 0xFF) then
return true
end

return cp == 0x152 or cp == 0x153
end

local function readUTF8Codepoint(str, pos)
local b1 = string.byte(str, pos)

if not b1 then return nil, pos end

if b1 < 0x80 then
return b1, pos + 1
end


if b1 >= 0xC2 and b1 <= 0xDF then
local b2 = string.byte(str, pos + 1)

if not b2 or b2 < 0x80 or b2 > 0xBF then
return nil, pos
end

return (b1 - 0xC0) * 64 + (b2 - 0x80), pos + 2
end

return nil, pos
end

local function validateToken(raw, minLen, maxLen, allowApostrophe, errChars, errLength, allowSpace)
if not isstring(raw) then return false, errChars end

local trimmed = string.Trim(raw)
local byteLen = #trimmed

if byteLen == 0 then return false, errLength end

local pos = 1
local charCount = 0
local prevWasPunct = false

while pos <= byteLen do
local cp, nextPos = readUTF8Codepoint(trimmed, pos)

if not cp then return false, errChars end

charCount = charCount + 1

if charCount > maxLen then return false, errLength end

local isLetter = isAllowedLatinLetter(cp)
local isPunct = cp == CODE_HYPHEN or (allowApostrophe and cp == CODE_APOSTROPHE)
or (allowSpace and cp == 0x20)

if not isLetter and not isPunct then
return false, errChars
end

if isPunct then
if charCount == 1 or prevWasPunct then
return false, errChars
end

prevWasPunct = true
else
prevWasPunct = false
end

pos = nextPos
end

if charCount < minLen then return false, errLength end

if prevWasPunct then return false, errChars end

return true, trimmed
end

function ParadoxMRP.IsValidNamePart(raw)
return validateToken(raw, NAME_PART_MIN, NAME_PART_MAX, true, ERR_NAME_CHARS, ERR_NAME_LENGTH)
end


function ParadoxMRP.IsValidLastName(raw)
return validateToken(raw, NAME_PART_MIN, NAME_PART_MAX, true, ERR_LAST_CHARS, ERR_NAME_LENGTH, true)
end

function ParadoxMRP.IsValidNickname(raw)
if raw == nil then return true, "" end

if not isstring(raw) then return false, ERR_NICK_CHARS end

local trimmed = string.Trim(raw)

if trimmed == "" then return true, "" end

return validateToken(trimmed, NICKNAME_MIN, NICKNAME_MAX, false, ERR_NICK_CHARS, ERR_NICK_LENGTH)
end

function ParadoxMRP.IsStoredCharacterNameValid(fullName)
if not isstring(fullName) or fullName == "" then return false end

if fullName ~= string.Trim(fullName) then return false end

local spacePos = string.find(fullName, " ", 1, true)

if not spacePos then return false end

local firstName = string.sub(fullName, 1, spacePos - 1)
local lastName = string.sub(fullName, spacePos + 1)
local okFirst, cleanFirst = ParadoxMRP.IsValidNamePart(firstName)

if not okFirst or cleanFirst ~= firstName then return false end

local okLast, cleanLast = ParadoxMRP.IsValidLastName(lastName)

return okLast and cleanLast == lastName
end

function ParadoxMRP.FormatCharacterDisplayName(name, nickname)
local cleanName = isstring(name) and name or ""
local cleanNick = isstring(nickname) and string.Trim(nickname) or ""

if cleanName == "" or cleanNick == "" then
return cleanName
end

local first, last = string.match(cleanName, "^(%S+)%s+(.+)$")

if first and last then
return first .. " \"" .. cleanNick .. "\" " .. last
end

return cleanName
end

function ParadoxMRP.GetCharacterDisplayName(plyOrChar)
if not plyOrChar then return "" end

if isentity(plyOrChar) then
if not IsValid(plyOrChar) then return "" end

local char = plyOrChar.GetChar and plyOrChar:GetChar()

if char then
local name = char.GetName and char:GetName() or ""

if name ~= "" then
local nick = char.GetNickname and char:GetNickname() or ""

return ParadoxMRP.FormatCharacterDisplayName(name, nick)
end
end

return plyOrChar.Nick and plyOrChar:Nick() or ""
end

if not istable(plyOrChar) then return "" end

local name = isfunction(plyOrChar.GetName) and plyOrChar:GetName()
or (isstring(plyOrChar.name) and plyOrChar.name or "")
local nick = isfunction(plyOrChar.GetNickname) and plyOrChar:GetNickname()
or (isstring(plyOrChar.nickname) and plyOrChar.nickname or "")

return ParadoxMRP.FormatCharacterDisplayName(name, nick)
end

function ParadoxMRP.ValidateCharacterProfile(input, isVIP)
if not istable(input) then return nil, "Profil de personnage invalide." end

local faction = ParadoxMRP.GetFaction(input.faction)

if not faction then return nil, "Faction inconnue." end

local sex = input.sex == "femme" and "femme" or (input.sex == "homme" and "homme" or nil)

if not sex then return nil, "Sexe invalide." end

local pool = sex == "femme" and faction.femaleModels or faction.maleModels

if #pool == 0 then return nil, "Aucun modèle disponible pour ce choix." end

local faceIndex = tonumber(input.face)

if not faceIndex or faceIndex % 1 ~= 0 or not pool[faceIndex] then
return nil, "Visage indisponible pour cette faction."
end

local okFirst, firstName = ParadoxMRP.IsValidNamePart(input.firstName)

if not okFirst then
return nil, "Prénom invalide : " .. firstName
end

local okLast, lastName = ParadoxMRP.IsValidLastName(input.lastName)

if not okLast then
return nil, "Nom invalide : " .. lastName
end

local rawNick = isstring(input.nickname) and string.Trim(input.nickname) or ""
local cleanNick = ""

if rawNick ~= "" then
if isVIP ~= true then
return nil, "Les surnoms sont réservés aux joueurs VIP."
end

local okNick, nickOrErr = ParadoxMRP.IsValidNickname(rawNick)

if not okNick then
return nil, "Surnom invalide : " .. nickOrErr
end

cleanNick = nickOrErr
end

local age = tonumber(input.age)

if not age or age % 1 ~= 0 or age < 18 or age > 99 then
return nil, "L'âge doit être compris entre 18 et 99 ans."
end

local description = string.Trim(tostring(input.description or ""):gsub("\r\n", "\n"):gsub("\r", "\n"))
local descLength = utf8 and utf8.len(description) or #description

if not descLength or descLength > 500 or description:find("[%z\1-\8\11-\31\127]") then
return nil, "La description ne peut pas dépasser 500 caractères ni contenir de caractères de contrôle."
end

return {
faction = faction.id,
job = faction.initialJobID,
sex = sex,
face = faceIndex,
model = pool[faceIndex],
firstName = firstName,
lastName = lastName,
name = firstName .. " " .. lastName,
nickname = cleanNick,
forceRename = false,
money = ParadoxMRP.Settings.initialMoney,
age = age,
description = description,
rankID = 1,
xp = 0,
level = 1,
skin = 0,
}
end

