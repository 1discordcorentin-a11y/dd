-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/00_police.lua
-- client/00_police.lua : police Manrope « saine » du kit des entraînements (LBDH_ENTR.UI.Font).
-- Taille demandée = px FINAUX à 1080p (Font(19) = 19 px sur un écran 1080p, mis à l'échelle par UI.S et
-- limule_ui_scale). Banc LBDH du 06/11 : 18 px mal espacé dans toutes les graisses, 16-17 px perdent les espaces
-- sous 700, 22 px serré en 500 : la taille finale est corrigée APRÈS mise à l'échelle (règle PxSain de closetter).
-- Mêmes familles que la lib (UI.Families) ; une police par (graisse, px) créée une seule fois, le nom porte le px :
-- un changement d'échelle donne simplement un nouveau nom.
LBDH_ENTR = LBDH_ENTR or {}
LBDH_ENTR.UI = LBDH_ENTR.UI or {}
local K = LBDH_ENTR.UI
local UI = Limule.UI

local function pxSain(px, w)
    if px == 18 then return 19 end
    if (px == 16 or px == 17) and w < 700 then return 15 end
    if px == 22 and w == 500 then return 21 end
    return px
end
K.PxSain = pxSain

local GRAISSES = { 400, 500, 600, 700 }
K._polices = K._polices or {}   -- nom -> true (survit au rechargement : surface.CreateFont ne se refait pas)
local cache = {}                -- [graisse][taille demandée][échelle] -> nom, sans recréer de chaîne

local function graisse(w)
    w = tonumber(w) or 500
    local best = 400
    for _, g in ipairs(GRAISSES) do
        if math.abs(g - w) < math.abs(best - w) then best = g end
    end
    return best
end

-- Font(pxFinal1080, poids) -> nom de police.
function K.Font(px, poids)
    local w = graisse(poids)
    local echelle = UI.S(1000)
    local parG = cache[w]
    if not parG then parG = {} cache[w] = parG end
    local parT = parG[px]
    if not parT then parT = {} parG[px] = parT end
    local nom = parT[echelle]
    if nom then return nom end

    local final = pxSain(math.max(8, math.Round(UI.S(px))), w)
    nom = "LBDH_ENTR." .. w .. "@" .. final
    if not K._polices[nom] then
        surface.CreateFont(nom, {
            font = (UI.Families and UI.Families.text and UI.Families.text[w]) or "Manrope",
            size = final, weight = w, extended = true, antialias = true,
        })
        K._polices[nom] = true
    end
    parT[echelle] = nom
    return nom
end

-- Changement d'échelle : on oublie les correspondances (les polices déjà créées restent valables).
hook.Add("Limule.UI.ScaleChanged", "lbdh_entr_polices", function() cache = {} end)

