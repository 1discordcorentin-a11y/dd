-- oink.industries
-- lua source: addons/lbdh_menu_c/lua/lbdh_menu_c/cl_style.lua
--[[ Menu C : accès à LimuleLib v3 et teintes de survol.
     Limule est lue au moment de s'en servir (elle se charge après nous, ordre alphabétique).

     Refait le 10/11 avec les composants de la lib : plus de polices ni de cadres maison ici. Les polices sont
     celles de UI.Font aux tailles sûres (13, 14, 20), les cadres ceux de LimuleUISurface et de UI.Box, la barre
     de défilement celle de LimuleUIScroll. Les tailles de police évitées et le « j » de Manrope sont réglés pour
     tous les menus par l'addon lbdh_limule3. ]]

local M = LBDH_MenuC

local cvActif = CreateClientConVar("lbdh_menuc", "1", true, false, "Menu C LBDH v3 (0 = menu C de Sandbox)", 0, 1)
M.cvActif = cvActif

-- Composants de la lib dont le menu se sert (les tuiles, les lignes et les liens en dérivent).
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll", "LimuleUISurface", "LimuleUIGrid" }
local prete -- Limule.UI une fois vérifiée (même table pour toute la session)

-- Limule.UI complète, composants compris, ou nil.
function M.UI()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if UI and UI == prete then return UI end
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Surface1 and UI.Colors.Veil and UI.RoundRect and UI.Box
        and UI.Pill and UI.Font and UI.DrawIcon and UI.Icon and UI.S and UI.TextMid and UI.TextMidFit and UI.TextW
        and UI.Ellipsis
        and UI.Mix and UI.Alpha and UI.LerpColor and UI.PC and UI.Anim and UI.Play and UI.Progress and UI.Playing
        and UI.Ease and UI.Motion and UI.Sound) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    prete = UI
    return UI
end

-- Le menu C v3 est-il en service ?
function M.Actif()
    return cvActif:GetBool() and M.UI() ~= nil
end

function M.Son(nom)
    local UI = M.UI()
    if UI then UI.Sound(nom) end
end

--[[ La version anglaise (lbdh_langue) traduit les textes au moment où ils sont dessinés, par le texte français
     entier. Un texte qu'on recoupe avant de le dessiner (nom du poste sans son symbole) lui échappe : traduit ici. ]]
function M.Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

--[[ Nom d'un poste sans le symbole de camp en tête (✠, ✪) : Manrope ne les a pas, ils sortent en petit rectangle.
     Même remède que l'armurerie et le menu des spawns. Traduit d'abord : la version anglaise connaît le nom
     entier, symbole compris. ]]
function M.SansSymbole(nom)
    nom = M.Tr(tostring(nom or ""))
    for _ = 1, 3 do
        local s = string.gsub(nom, "^[\226-\239][\128-\191][\128-\191]%s*", "")
        if s == nom then break end
        nom = s
    end
    return string.Trim(nom)
end

-- Teintes de survol (lues à chaque image : l'or de lbdh_limule3 arrive après le chargement).
function M.Hov()    local C = Limule.UI.Colors return Limule.UI.Mix(C.Surface1, C.Accent, 0.12) end
function M.HovBad() local C = Limule.UI.Colors return Limule.UI.Mix(C.Surface1, C.Bad, 0.09) end

--[[ Pilule bordée (rond de lien, badge de camp, pastille « à toi »). UI.Pill ne fait que des pilules couchées :
     pour une forme plus haute que large (la gélule des liens), passer par UI.Box avec un rayon de w / 2. ]]
function M.PiluleFilet(x, y, w, h, fond, filet)
    local UI = Limule.UI
    UI.Pill(x, y, w, h, filet)
    UI.Pill(x + 1, y + 1, w - 2, h - 2, fond)
end

-- Filet d'un pixel, couleur du thème.
function M.Filet(x, y, w, h)
    local c = Limule.UI.Colors.Line
    surface.SetDrawColor(c.r, c.g, c.b, c.a or 255)
    surface.DrawRect(x, y, w, h)
end

-- Nombre « 1 240 » (séparateur des milliers : espace).
function M.Milliers(n)
    n = math.floor(tonumber(n) or 0)
    local s = tostring(math.abs(n))
    local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    out = out:gsub("^ ", "")
    return (n < 0 and "-" or "") .. out
end

