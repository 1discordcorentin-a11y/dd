-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ui/cl_gallery.lua
local UI = Paradox.UI
local frame

concommand.Add("paradoxmrp_ui_demo", function()
if IsValid(frame) then frame:Remove() end

local scale = UI.Scale
frame = UI.Window("MilitaryRP", math.min(ScrW(), scale(540)), math.min(ScrH(), scale(640)))
local canvas = UI.Scroll(frame.Body):GetCanvas()

local function row(control, height)
if control.paradoxClass == "DButton" then control:SetFont(ParadoxMRP.UI.Font("action")) end
control:Dock(TOP)
control:SetTall(scale(height))
control:DockMargin(scale(16), 0, scale(16), scale(10))
end

local function sample(title, kind, icon)
return function()
ParadoxMRP.UI.Toast(kind, title, "Aperçu de la notification", 4, icon)
end
end

row(UI.Button(canvas, "ACCEPTER", "primary", sample("Affectation", "success", "contact")), 48)
row(UI.Button(canvas, "RETOUR", "secondary", sample("Secteur", "info", "sector")), 48)
row(UI.Button(canvas, "IGNORER", "ghost", sample("Solde", "info", "payment")), 48)
row(UI.Button(canvas, "SUPPRIMER", "danger", sample("Accès refusé", "danger", "access")), 48)
row(UI.Choice(canvas, "Notifications", true, "switch"), 40)
row(UI.CheckBox(canvas, "Afficher les détails", true), 36)
local entry = UI.Create("DTextEntry", canvas)
entry:SetPlaceholderText("Rechercher un régiment")
row(entry, 42)
local slider = UI.Create("DNumSlider", canvas)
slider:SetText("Volume")
slider:SetMinMax(0, 100)
slider:SetDecimals(0)
slider:SetValue(60)
row(slider, 88)
end)

