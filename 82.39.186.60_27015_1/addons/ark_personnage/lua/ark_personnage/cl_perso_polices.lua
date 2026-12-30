-- oink.industries
-- lua source: addons/ark_personnage/lua/ark_personnage/cl_perso_polices.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Polices JANSINA du menu Personnage.
--
-- Reconstruites a chaque ouverture : leur taille suit l'echelle de l'ecran, et
-- une police posee a la mauvaise taille se fait ROGNER par draw.SimpleText, qui
-- ne retrecit pas (piege documente dans CLAUDE.md sec.26). Tailles = points Figma x echelle du menu,
-- reconstruites a chaque changement de resolution (pattern HUD/menus valides).
ARK_PERSO = ARK_PERSO or {}

local FACE = "JANSINA"

-- Tailles Figma (commentaires CSS de f4/index.html)
local SIZES = {
    { "ArkPerso_Hint",       24 },  -- "Faites votre choix..." (ls -3% negligeable)
    { "ArkPerso_Points",     24 },  -- "195 points disponible" (ls 58% -> par caractere)
    { "ArkPerso_BtnLabel",   24 },  -- "Changer de nature" / "Reset points"
    { "ArkPerso_BtnCost",    13 },  -- "cout : 200 gemmes"
    { "ArkPerso_PopupTitle", 36 },  -- "BOULE DE FEU"
    { "ArkPerso_PopupDesc",  16 },  -- description (ls 14% -> par caractere)
    { "ArkPerso_Upgrade",    20 },  -- "AMELIORER" (ls 4%)
    { "ArkPerso_Confirm",    24 },  -- modal confirmation
    { "ArkPerso_Badge",      16 },  -- niveau dans le losange
    { "ArkPerso_Cycle",      13 },  -- boutons dev "suivant"
}

function ARK_PERSO.ConstruirePolices(k)
    for _, f in ipairs(SIZES) do
        surface.CreateFont(f[1], {
            font = FACE,
            size = math.max(7, math.Round(f[2] * k)),
            weight = 400,
            antialias = true,
            extended = true,
        })
    end
end

