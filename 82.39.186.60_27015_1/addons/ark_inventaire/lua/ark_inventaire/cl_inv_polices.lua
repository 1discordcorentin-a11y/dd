-- oink.industries
-- lua source: addons/ark_inventaire/lua/ark_inventaire/cl_inv_polices.lua
-- ───────────────────────────────────────────────────────────────
-- Arkaia — Inventaire — les polices, et le cadre 16/9 sur lequel tout se pose.
--
-- LE CADRE EST CALCULE, PAS SUPPOSE. La maquette est dessinee en 1920x1080 et
-- toutes ses coordonnees sont des FRACTIONS de ce cadre. On prend donc le plus
-- grand 16/9 qui tient dans l'ecran et on le centre : l'interface se contient,
-- rien ne sort, quel que soit le format — ultra-large compris.
--
-- Les polices sont rebaties UNIQUEMENT quand la largeur du cadre change. Les
-- reconstruire a chaque ouverture, comme le faisait l'ancien ecran avec ses sept
-- surface.CreateFont, est un cout inutile a chaque fois qu'on appuie sur la
-- touche.
-- ───────────────────────────────────────────────────────────────
if not CLIENT then return end

ARK_INV = ARK_INV or {}
local ArkInv = ARK_INV

-- Tailles relevées sur la maquette @1920.
local SIZES = { 12, 14, 16, 18, 20, 22, 24, 30, 32, 40, 48 }

local lastStageW = 0

-- Largeur du "stage" 16/9 centré (identique au HTML : min(100vw, 177.78vh)).
function ArkInv.StageRect()
    local w = math.min(ScrW(), ScrH() * 16 / 9)
    local h = w * 9 / 16
    return math.floor((ScrW() - w) / 2), math.floor((ScrH() - h) / 2), w, h
end

function ArkInv.RebuildFonts()
    local _, _, stageW = ArkInv.StageRect()
    if stageW == lastStageW then return end
    lastStageW = stageW
    local scale = stageW / 1920
    for _, s in ipairs(SIZES) do
        surface.CreateFont("ArkInv_" .. s, {
            font = "JANSINA",
            size = math.max(6, math.Round(s * scale)),
            weight = 400,
            antialias = true,
        })
        surface.CreateFont("ArkInv_Lecture_" .. s, {
            font = "Poppins", size = math.max(6, math.Round(s * scale)),
            weight = 500, antialias = true,
        })
    end
    -- Troisieme onglet (« SKINS ») : les images d'onglet de la maquette sont en
    -- JANSINA ; a 28 @1920, « OBJET » y fait 74 x 24 px, comme son image.
    surface.CreateFont("ArkInv_Onglet", {
        font = "JANSINA", size = math.max(10, math.Round(28 * scale)),
        weight = 500, antialias = true
    })
    surface.CreateFont("ArkInv_TitreFiche", {
        font = "Chinese Rocks Rg", size = math.max(12, math.Round(26 * scale)),
        weight = 500, antialias = true
    })
end

-- Nom de police pour une taille @1920 (arrondie à la taille connue la + proche).
function ArkInv.Font(size1920)
    local best, bd = 16, math.huge
    for _, s in ipairs(SIZES) do
        local d = math.abs(s - size1920)
        if d < bd then bd, best = d, s end
    end
    return "ArkInv_" .. best
end

ArkInv.RebuildFonts()

