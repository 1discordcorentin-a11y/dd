-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/panels/cl_textentry.lua
--[[ LimuleLib v2 — panel : champ de texte (LimuleTextEntry, hérite DTextEntry).
     Couleurs du thème + bordure d'accent au focus. ]]

local PANEL = {}

function PANEL:Init()
    self:SetDrawLanguageID(false)
    self:SetFont("LimuleLib_Font_Body")
    self:SetTextColor(LimuleLib.UI.Colors.Text)
    self:SetDrawBackground(false)
    self:SetPaintBackground(false)
    -- Commit la valeur à la frappe (sinon OnValueChange n'est appelé qu'à Entrée /
    -- perte de focus -> une valeur tapée puis "Enregistrer" direct serait perdue).
    self:SetUpdateOnType(true)
end

-- SetMultiline n'a pas de getter cote moteur : on retient l'etat nous-memes
-- pour savoir, dans PerformLayout, s'il faut centrer verticalement.
function PANEL:SetMultiline(b)
    self.IsMultilineEntry = b
    self.BaseClass.SetMultiline(self, b)
end

--[[ Centre le texte verticalement dans la hauteur du champ.

     Le moteur ancre le texte en haut par defaut (pense pour la hauteur
     standard de 20px) : au-dela, le texte tapé colle au bord superieur au lieu
     de suivre le fond du champ. On recalcule l'inset a chaque changement de
     taille, pas seulement a l'Init, puisque les listes deroulantes redimensionnent
     leur champ de recherche apres coup.

     Laisse intact sur un champ multiligne : y centrer reviendrait a decaler
     tout le paragraphe vers le bas au lieu de l'ancrer en haut. ]]--
function PANEL:PerformLayout(w, h)
    if self.IsMultilineEntry then return end

    surface.SetFont(self:GetFont())
    local _, fontH = surface.GetTextSize("Ag")
    self:SetTextInset(5, math.max(0, math.floor((h - fontH) / 2)))
end

function PANEL:Paint(w, h)
    draw.RoundedBox(4, 0, 0, w, h, LimuleLib.UI.Colors.Button)

    if self:GetText() == "" and self:GetPlaceholderText() then
        draw.SimpleText(self:GetPlaceholderText(), "LimuleLib_Font_Body", 5, h / 2, LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    self:DrawTextEntryText(LimuleLib.UI.Colors.Text, LimuleLib.UI.Colors.Accent, LimuleLib.UI.Colors.Text)

    if self:IsEditing() then
        surface.SetDrawColor(LimuleLib.UI.Colors.Accent)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
end

vgui.Register("LimuleTextEntry", PANEL, "DTextEntry")

