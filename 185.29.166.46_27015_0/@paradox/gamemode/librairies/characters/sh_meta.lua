-- oink.industries
-- lua source: @paradox/gamemode/librairies/characters/sh_meta.lua
Paradox.Character = Paradox.Character or {}
Paradox.Character.Vars = Paradox.Character.Vars or {}
Paradox.Character.SQLTable = "paradox_character"
Paradox.Character.Revision = Paradox.Character.Revision or 0
Paradox.CharacterMeta = Paradox.CharacterMeta or {}

local CHARACTER = Paradox.CharacterMeta
CHARACTER.__index = CHARACTER

function Paradox:MaxChar(ply)
local maximum = hook.Run("Paradox:MaxChar", ply) or 5
assert(isnumber(maximum) and maximum >= 0 and maximum % 1 == 0,
"Paradox:MaxChar must return a non-negative integer")
return maximum
end

function Paradox.Character.GetOrCreate(ply, id)
ply.paradoxCharacters = ply.paradoxCharacters or {}
local character = ply.paradoxCharacters[id]
if character then return character end
character = setmetatable({ id = id, owner = ply, data = {} }, CHARACTER)
ply.paradoxCharacters[id] = character
return character
end

function Paradox.Character.OnSelectionChanged(ply, id, oldID)
if SERVER then
Paradox.Character.Sync(ply)
hook.Run("Paradox:CharacterChanged", ply, id, oldID)
return
end
local previous = ply.paradoxCharacters and ply.paradoxCharacters[oldID]
if not previous or oldID == id then return end
for name in pairs(previous.data) do
if ply == LocalPlayer() and Paradox.Character.Vars[name].sendPermanently then continue end
previous.data[name] = nil
end
if ply ~= LocalPlayer() then ply.paradoxCharacters[oldID] = nil end
end

function Paradox.RegisterCharacterVar(name, dataType, options)
options = Paradox._internalState.RegisterVar(CHARACTER, Paradox.Character.Vars, "data",
name, dataType, options)
Paradox.Character.Revision = Paradox.Character.Revision + 1
local function write(value)
net.WriteUInt(value.id, 32)
net.WriteBool(value.value ~= nil)
if value.value ~= nil then dataType.write(value.value) end
end
local function read()
local value = { id = net.ReadUInt(32) }
if net.ReadBool() then value.value = dataType.read() end
return value
end
local function apply(ply, value)
local character = Paradox.Character.GetOrCreate(ply, value.id)
character.data[name] = value.value
end
if options.globalShareOnSelect then
options.publicNetwork = "CharacterPublic:" .. name
Paradox:RegisterNetworkedVar(options.publicNetwork, write, read, true, apply)
end
if not options.globalShareOnSelect or options.sendPermanently then
options.privateNetwork = "CharacterPrivate:" .. name
Paradox:RegisterNetworkedVar(options.privateNetwork, write, read, false, apply)
end
options.activeNetwork = options.publicNetwork or options.privateNetwork
options.inactiveNetwork = options.sendPermanently and options.privateNetwork or nil
return options
end

