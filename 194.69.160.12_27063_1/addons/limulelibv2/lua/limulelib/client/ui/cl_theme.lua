-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/cl_theme.lua
--[[ LimuleLib v2 — thème : TOUTES les variables de couleur (+ sons).
     Le seul fichier à éditer pour reskiner la librairie. ]]

LimuleLib = LimuleLib or {}
LimuleLib.UI = LimuleLib.UI or {}

LimuleLib.UI.Colors = {
    -- Fonds
    Background = Color(25, 25, 30, 253), -- fond principal des fenêtres
    Panel      = Color(40, 40, 45, 255), -- panels internes
    Dark       = Color(20, 20, 25, 255), -- popups, tooltips, fonds sombres

    -- Accent
    Accent = Color(210, 160, 50), -- doré d'accentuation

    -- Texte
    Text      = Color(230, 230, 230), -- texte principal
    TextDim   = Color(150, 150, 150), -- texte secondaire / désactivé
    TextMuted = Color(200, 200, 200), -- texte atténué (descriptions, sous-titres)

    -- Boutons
    Button       = Color(45, 45, 50),
    ButtonHover  = Color(60, 60, 65),
    ButtonActive = Color(210, 160, 50),

    -- Bordures
    Border       = Color(60, 60, 60),        -- bordure standard
    BorderSubtle = Color(255, 255, 255, 10), -- bordure discrète

    -- États
    Success = Color(60, 160, 100),
    Danger  = Color(200, 80, 80),
    Warning = Color(255, 150, 0),

    -- Scrims (assombrissement du fond derrière une fenêtre)
    Overlay         = Color(0, 0, 0, 150),
    OverlayHeavy    = Color(0, 0, 0, 200),
    OverlayBlackout = Color(0, 0, 0, 245),

    -- Notifications (les autres types réutilisent Success / Danger / Accent / Warning)
    NotifLoading = Color(150, 150, 160),
    NotifSaved   = Color(100, 200, 100),
    NotifGeneric = Color(180, 180, 180),
}

LimuleLib.UI.Sounds = {
    Error = "buttons/button10.wav", -- clic refusé
    Click = "buttons/button14.wav", -- clic validé
    Notif = "UI/buttonrollover.wav",
}

