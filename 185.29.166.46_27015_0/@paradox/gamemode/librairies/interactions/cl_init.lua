-- oink.industries
-- lua source: @paradox/gamemode/librairies/interactions/cl_init.lua
Paradox.Interactions = Paradox.Interactions or {}
local Interactions = Paradox.Interactions
Interactions.Registry = Interactions.Registry or {}
function Paradox.RegisterInteraction(id, definition)
assert(
isstring(id) and isstring(definition.label)
and isfunction(definition.canShow) and isfunction(definition.onClient),
"Invalid client interaction"
)
Interactions.Registry[id] = definition
end

function Interactions.Open()
local ply = LocalPlayer()

if not IsValid(ply) or not ply:InChar() or not ply:Alive() or vgui.CursorVisible() then return false end
local trace = ply:GetEyeTrace()
local target = trace.Entity

if not IsValid(target) or ply:EyePos():DistToSqr(trace.HitPos) > 160 ^ 2 then return false end
local options = {}
for _, definition in SortedPairs(Interactions.Registry) do
if definition.canShow(ply, target) then options[#options + 1] = definition end
end

if #options == 0 then return false end
local menu = DermaMenu()
menu:SetSkin("Paradox")
for _, definition in ipairs(options) do
menu:AddOption(definition.label, function() if IsValid(target) then definition.onClient(target) end end)
end

menu:Open()

return true
end

Paradox.Keybinds.Register("Paradox:interact_menu", KEY_LALT, Interactions.Open, "Interactions au regard")

