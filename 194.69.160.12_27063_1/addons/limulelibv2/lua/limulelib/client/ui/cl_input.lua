-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/cl_input.lua
--[[ LimuleLib v2 — UI : noms de touches (traduits FR).
     Évite de hardcoder les touches dans l'UI. ]]

LimuleLib = LimuleLib or {}
LimuleLib.UI = LimuleLib.UI or {}

LimuleLib.UI.KeyTranslations = {
    ["MOUSE1"] = "Clic Gauche", ["MOUSE2"] = "Clic Droit", ["MOUSE3"] = "Clic Molette",
    ["MWHEELUP"] = "Molette Haut", ["MWHEELDOWN"] = "Molette Bas",
    ["SPACE"] = "Espace", ["ENTER"] = "Entrée", ["SHIFT"] = "Maj", ["ALT"] = "Alt",
    ["CTRL"] = "Ctrl", ["TAB"] = "Tab", ["BACKSPACE"] = "Retour",
    ["UPARROW"] = "Flèche Haut", ["DOWNARROW"] = "Flèche Bas",
    ["LEFTARROW"] = "Flèche Gauche", ["RIGHTARROW"] = "Flèche Droite",
    ["PGUP"] = "Page Préc.", ["PGDN"] = "Page Suiv.", ["HOME"] = "Début",
    ["END"] = "Fin", ["INS"] = "Inser", ["DEL"] = "Suppr",
}

-- Nom (traduit) de la touche associée à un bind (ex: "+use"). `default` si non assignée.
function LimuleLib.UI.GetInputName(bind, default)
    local key = input.LookupBinding(bind, true)
    if not key then return default or "Non assigné" end

    key = LimuleLib.UI.Upper(key)
    return LimuleLib.UI.KeyTranslations[key] or key
end

