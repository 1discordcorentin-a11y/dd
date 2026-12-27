-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_default.lua
local UI = Paradox.UI
local preference = CreateClientConVar("paradox_ui_enabled", "1", true, false,
"Use Paradox for native in-game Derma controls", 0, 1)

function UI.IsGlobalSkinEnabled()
return preference:GetBool()
end


hook.Add("ForceDermaSkin", "Paradox.UI.DefaultSkin", function()
if preference:GetBool() then return UI.GetSkinName() end
end)



local labels = {DLabel = true, DLabelURL = true, DListViewLabel = true}

local function refreshLabels(panel)
if not IsValid(panel) then return end

if not panel.paradoxClass and labels[panel.ClassName] and panel.ApplySchemeSettings then
panel:ApplySchemeSettings()
end

for _, child in ipairs(panel:GetChildren()) do
refreshLabels(child)
end
end

local function refreshRoots()
local world, hud = vgui.GetWorldPanel(), GetHUDPanel()
refreshLabels(world)

if IsValid(hud) and hud ~= world and (not IsValid(world) or not hud:HasParent(world)) then
refreshLabels(hud)
end
end

local function refreshDefault()
derma.RefreshSkins()
refreshRoots()
end

cvars.AddChangeCallback("paradox_ui_enabled", refreshDefault, "Paradox.UI.DefaultSkin")
hook.Add("Paradox.UISkinChanged", "Paradox.UI.DefaultSkin", refreshDefault)
hook.Add("Paradox.UIPaletteChanged", "Paradox.UI.DefaultSkin", refreshRoots)
refreshDefault()

