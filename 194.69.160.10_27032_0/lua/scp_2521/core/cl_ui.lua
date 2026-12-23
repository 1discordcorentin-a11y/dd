-- oink.industries
-- lua source: lua/scp_2521/core/cl_ui.lua
-- Socle d'interface : helpers de mise à l'échelle (ui.md §2.4) — tailles en pourcentage de l'écran, polices qui suivent
-- la résolution — et thème « terminal institutionnel » (da.md) — couleurs, polices et helpers de dessin des menus.
SCP_2521 = SCP_2521 or {}
SCP_2521.UI = SCP_2521.UI or {}

local UI = SCP_2521.UI
local REF_HEIGHT = 1080
local fonts = {} -- [nom] = { size = number, weight = number, font = string }

--- Convertit un pourcentage de la largeur d'écran en pixels.
-- @param percent number : pourcentage de 0 à 100
-- @return number : largeur en pixels, arrondie
function SCP_2521.UI.W(percent)
    return math.Round(ScrW() * percent / 100)
end

--- Convertit un pourcentage de la hauteur d'écran en pixels.
-- @param percent number : pourcentage de 0 à 100
-- @return number : hauteur en pixels, arrondie
function SCP_2521.UI.H(percent)
    return math.Round(ScrH() * percent / 100)
end

--- Enregistre une police dont la taille suit la hauteur d'écran, et la crée immédiatement.
-- @param name string : nom de la police (ex. "scp_2521_notes_body")
-- @param size number : taille de référence pour un écran de 1080 px de haut
-- @param weight number : graisse (0 à 1000)
-- @param font string|nil : famille de police (par défaut "Roboto")
-- @return nil
function SCP_2521.UI.RegisterFont(name, size, weight, font)
    fonts[name] = { size = size, weight = weight, font = font or "Roboto" }
    surface.CreateFont(name, {
        font = fonts[name].font,
        size = math.max(math.Round(size * ScrH() / REF_HEIGHT), 10),
        weight = weight,
        extended = true, -- caractères accentués et non latins
    })
end

hook.Add("OnScreenSizeChanged", "scp_2521_ui_onscreensizechanged", function(oldW, oldH, newW, newH)
    for name, def in pairs(fonts) do
        SCP_2521.UI.RegisterFont(name, def.size, def.weight, def.font)
    end
    hook.Run("Scp2521.UI.Rescaled", newW, newH)
end)

-- Thème (da.md)

UI.Colors = {
    BLUE = Color(10, 30, 80, 240),
    BLUE_HOVER = Color(15, 43, 112, 240),
    BLACK = Color(7, 0, 44, 150),
    BLACK_BTN = Color(7, 0, 44, 50),
    PANEL = Color(0, 0, 0, 240),
    WHITE = Color(255, 255, 255, 255),
    CLOSE = Color(50, 50, 90, 200),
    CLOSE_HOVER = Color(80, 80, 130, 220),
    CLOSE_TEXT = Color(220, 220, 255, 255),
}

UI.FONT_TITLE = "scp_2521_ui_title"
UI.FONT_BUTTON = "scp_2521_ui_button"
UI.FONT_SMALL = "scp_2521_ui_small"

UI.RegisterFont(UI.FONT_TITLE, 50, 1000, "DermaLarge")
UI.RegisterFont(UI.FONT_BUTTON, 25, 1000, "DermaLarge")
UI.RegisterFont(UI.FONT_SMALL, 20, 0, "DermaLarge")

--- Dessine un rectangle à angles droits : fond plein et contour.
-- @param x number : position horizontale
-- @param y number : position verticale
-- @param w number : largeur
-- @param h number : hauteur
-- @param bgColor Color : couleur du fond
-- @param borderColor Color : couleur du contour
-- @param borderSize number : épaisseur du contour en pixels
-- @return nil
function UI.DrawBorderedRect(x, y, w, h, bgColor, borderColor, borderSize)
    draw.RoundedBox(0, x + borderSize, y + borderSize, w - borderSize * 2, h - borderSize * 2, bgColor)
    surface.SetDrawColor(borderColor)
    surface.DrawOutlinedRect(x, y, w, h, borderSize)
end

--- Retourne le facteur d'un fondu d'ouverture (ease-out), de 0 à 1.
-- @param openTime number : SysTime() à l'ouverture
-- @param duration number|nil : durée du fondu en secondes (1 par défaut)
-- @return number : facteur compris entre 0 et 1
function UI.FadeAlpha(openTime, duration)
    local t = math.Clamp((SysTime() - openTime) / (duration or 1), 0, 1)
    return 1 - (1 - t) ^ 2
end

