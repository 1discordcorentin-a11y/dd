-- oink.industries
-- lua source: @aphone/apps/contacts/cl_contacts.lua

sql.Query("CREATE TABLE IF NOT EXISTS aphone_Contacts(id INTEGER, name TEXT, ip TEXT)")
aphone.Contacts = aphone.Contacts or {}

local contacts = {}

for _, row in ipairs(sql.Query("SELECT id, name FROM aphone_Contacts WHERE ip = " .. sql.SQLStr(game.GetIPAddress())) or {}) do
local numericID = tonumber(row.id)

if numericID then
contacts[numericID] = row.name
end
end

function aphone.Contacts.GetName(userID)
return contacts[userID]
end

function aphone.GetName(entry)
local isPly = IsValid(entry) and entry:IsPlayer()
local lookupID = isPly and entry:aphone_GetID() or entry
local saved = aphone.Contacts.GetName(lookupID)

if saved then return saved end

if isPly then
if aphone.never_realname then
return entry:aphone_GetNumber()
end

if ParadoxMRP and ParadoxMRP.Identity and ParadoxMRP.Identity.GetDisplayName then
local display = ParadoxMRP.Identity.GetDisplayName(entry, LocalPlayer())

if isstring(display) and display ~= "" and display ~= ParadoxMRP.Identity.Config.strangerName then
return display
end
end

return entry:Nick()
end

return aphone.GetNumber(lookupID)
end

function aphone.Contacts.Add(id, name)
if contacts[id] then return true end

sql.Query("INSERT INTO aphone_Contacts(id, name, ip) VALUES(" .. id .. ", " .. sql.SQLStr(name) .. ", " .. sql.SQLStr(game.GetIPAddress()) .. ")")
contacts[id] = name
end

function aphone.Contacts.ChangeName(id, name)
if not contacts[id] then return end

sql.Query("UPDATE aphone_Contacts SET name = " .. sql.SQLStr(name) .. " WHERE ip = " .. sql.SQLStr(game.GetIPAddress()) .. " AND id = " .. id)
contacts[id] = name
end

function aphone.Contacts.Remove(id)
if not contacts[id] then return end

sql.Query("DELETE FROM aphone_Contacts WHERE id = " .. id .. " AND ip = " .. sql.SQLStr(game.GetIPAddress()))
contacts[id] = nil
end

function aphone.Contacts.GetContacts()
return contacts
end

