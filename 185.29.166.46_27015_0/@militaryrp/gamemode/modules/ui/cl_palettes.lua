-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ui/cl_palettes.lua

local UI = Paradox.UI
local Palettes = {
DefaultBeforeFaction = "neutral",
ByFaction = {france = {"blue"}, russie = {"green"}},
FactionLabels = {france = "France", russie = "Russie"},
Definitions = {}
}
ParadoxMRP.Palettes = Palettes

local previews = {}
local function define(id, label, base, hover, down, finish, hoverEnd, downEnd, focus, tint, shade)
local roles = {
gold = base, goldHover = hover, goldDown = down, goldBot = finish,
goldHoverBot = hoverEnd, goldDownBot = downEnd, focus = focus,
selected = tint, selectedTop = tint, selectedBot = shade,
rowSelected = {base[1], base[2], base[3], 44},
goldLight = {base[1], base[2], base[3], 41},
blueLight = {base[1], base[2], base[3], 61},
armour = {154, 204, 248}
}

local function surface(fr, ru, ...)
local value = id == "green" and ru or fr
for i = 1, select("#", ...) do
local key = select(i, ...)
roles[key] = value
end
end
surface({16, 20, 25}, {17, 21, 16}, "canvas", "pressed", "onGold", "controlPressedTop", "controlPressedBot")
surface({23, 30, 37}, {26, 32, 24}, "surface", "popup", "surfaceTop")
surface({32, 42, 52}, {36, 45, 33}, "raised", "rowSurface", "disabledTop")
surface({43, 56, 68}, {49, 60, 45}, "hover", "controlHoverTop", "rowHoverTop", "rowHoverBot")
surface({17, 24, 32}, {20, 26, 18}, "input", "inputTop", "inputBot")
surface({16, 22, 29, 236}, {18, 24, 17, 236}, "window")
surface({48, 61, 72}, {54, 65, 50}, "border", "grid", "tableBorder", "divider")
surface({82, 99, 113}, {89, 104, 85}, "line")
surface({242, 246, 249}, {244, 247, 241}, "text")
surface({175, 191, 204}, {185, 196, 177}, "muted")
surface({125, 141, 154}, {137, 150, 129}, "disabled")
surface({23, 30, 37, 220}, {26, 32, 24, 220}, "glass")
surface({23, 30, 37, 230}, {26, 32, 24, 230}, "card")
surface({38, 50, 61}, {43, 53, 39}, "controlTop")
surface({28, 37, 46}, {32, 40, 30}, "controlBot")
surface({35, 46, 57}, {40, 49, 37}, "controlHoverBot")
surface({30, 39, 48}, {34, 41, 31}, "disabledBot")
surface({20, 27, 34}, {23, 29, 21}, "surfaceBot")
local colors = {}
for key, rgba in pairs(roles) do
colors[key] = Color(rgba[1], rgba[2], rgba[3], rgba[4] or 255)
end
Palettes.Definitions[id] = {id = id, label = label, colors = roles}
previews[id] = setmetatable(colors, {__index = UI.Theme.colors})
end

define("neutral", "Neutre", {192, 204, 214}, {217, 226, 232}, {151, 165, 178},
{169, 183, 197}, {196, 209, 219}, {137, 151, 164}, {221, 231, 238}, {43, 56, 68}, {32, 42, 52})
define("blue", "France", {85, 173, 255}, {134, 201, 255}, {68, 149, 228},
{73, 158, 238}, {121, 193, 255}, {59, 140, 212}, {180, 221, 255}, {25, 51, 74}, {23, 42, 58})
define("green", "Russie", {196, 223, 153}, {216, 239, 175}, {157, 190, 110},
{179, 215, 124}, {204, 231, 162}, {143, 177, 95}, {229, 248, 199}, {43, 59, 36}, {36, 48, 31})

local active, revision, preview
local selecting = false

function Palettes.GetActiveID()
return active
end

function Palettes.GetAllowedForFaction(id)
return Palettes.ByFaction[id] or {}
end

function Palettes.GetDefaultForFaction(id)
local allowed = Palettes.ByFaction[id]

return allowed and allowed[1] or Palettes.DefaultBeforeFaction
end
Palettes.GetPreferenceForFaction = Palettes.GetDefaultForFaction

function Palettes.IsAllowedForFaction(id, name)
return Palettes.ByFaction[id] ~= nil and Palettes.GetDefaultForFaction(id) == name
end

function Palettes.GetFactionPreviewColors(id)
return previews[Palettes.GetDefaultForFaction(id)]
end

function Palettes.GetActiveFaction()
if selecting then return end
local ply = LocalPlayer()
local char = IsValid(ply) and ply:GetChar()
local id = char and char:GetFaction()

if Palettes.ByFaction[id] then return id end
end

local function apply(name)
if name == active and revision == UI.ThemeRevision then return true end

active = name
if UI.GetActivePalette() == "firstlight" then UI.SetPalette("blue") end
UI.SetPalette(previews[name])
revision = UI.ThemeRevision

return true
end

function Palettes.ApplyForCurrentState(id)
if not id then id = selecting and preview or Palettes.GetActiveFaction() end

return apply(Palettes.GetDefaultForFaction(id))
end

function Palettes.SelectForFaction(id, name)
if not Palettes.IsAllowedForFaction(id, name) then return false end
if id == Palettes.GetActiveFaction() or (selecting and id == preview) then apply(name) end

return true
end

function Palettes.SetSelectionPreviewFaction(id)
preview = id
if selecting then Palettes.ApplyForCurrentState() end
end

function Palettes.SetSelectionScreenActive(enabled)
selecting, preview = enabled == true, nil
Palettes.ApplyForCurrentState()
end

function Palettes.ResetDefaults()
Palettes.ApplyForCurrentState()
end

local function refresh()
Palettes.ApplyForCurrentState()
end

hook.Add("Paradox_ReceiveVar", "ParadoxMRP:PaletteFactionSync", function(name, _, ent)
if ent ~= LocalPlayer() then return end
if name == "Player:charID" or name == "CharacterPublic:faction" or name == "CharacterPrivate:faction" then
timer.Simple(0, refresh)
end
end)
hook.Add("InitPostEntity", "ParadoxMRP:PaletteInit", refresh)

concommand.Add("paradoxmrp_palette", function(_, _, args)
local name = args[1]
if name == "auto" then return refresh() end

if previews[name] and not Palettes.GetActiveFaction() then
apply(name)
else
refresh()
end
end)

refresh()

