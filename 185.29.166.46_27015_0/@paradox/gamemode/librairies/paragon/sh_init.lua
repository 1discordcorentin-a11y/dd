-- oink.industries
-- lua source: @paradox/gamemode/librairies/paragon/sh_init.lua
Paragon = Paragon or {}


function Paragon.MaxMinutes()
return math.floor((4294967295 - os.time()) / 60)
end

function Paragon.EscapeLike(text)
return text:gsub("[\\%%_]", "\\%0")
end

function Paragon.RunQuery(statement, params, done, failed)
local onSuccess = done and function(rows) done(rows or {}) end
local query = Paradox.SQL:Prepare(statement, onSuccess, failed)
query.onAborted = failed
for index, value in ipairs(params) do
if isnumber(value) then query:setNumber(index, value) else query:setString(index, value) end
end
query:start()
end

function Paragon.CharacterNameJoin(steamIDColumn, alias)
local steamID = "CONVERT(" .. steamIDColumn .. " USING ascii)"

local steamID64 = ([[(CASE WHEN %s REGEXP '^STEAM_[01]:[01]:[0-9]{1,10}$' THEN
        CAST(76561197960265728 + 2 * CAST(SUBSTRING_INDEX(%s, ':', -1) AS UNSIGNED)
             + CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(%s, ':', 2), ':', -1) AS UNSIGNED) AS CHAR CHARACTER SET ascii)
        WHEN %s REGEXP '^[0-9]{17}$' THEN %s END)]]):format(steamID, steamID, steamID, steamID, steamID)
return " LEFT JOIN paradox_character " .. alias .. " ON " .. alias .. [[.id = (
        SELECT c.id FROM paradox_users u INNER JOIN paradox_character c ON c.user_id = u.user_id
        WHERE u.steamid64 = ]] .. steamID64 .. " ORDER BY c.id DESC LIMIT 1)"
end

function Paragon.IsValidSteamID64(id)
return isstring(id)
and #id == 17
and id:match("^%d+$") ~= nil
and id > "76561197960265728"
and id <= "76561202255233023"
end

function Paragon.NormalizeSteamID(input)
if not isstring(input) then return nil, nil end
if Paragon.IsValidSteamID64(input) then
local steam2 = util.SteamIDFrom64(input)
if isstring(steam2) and steam2:match("^STEAM_[01]:[01]:%d+$") and util.SteamIDTo64(steam2) == input then
return steam2, input
end
return nil, nil
end
if input:match("^STEAM_[01]:[01]:%d+$") then
local steam64 = util.SteamIDTo64(input)
if Paragon.IsValidSteamID64(steam64) then
return util.SteamIDFrom64(steam64), steam64
end
end
return nil, nil
end

