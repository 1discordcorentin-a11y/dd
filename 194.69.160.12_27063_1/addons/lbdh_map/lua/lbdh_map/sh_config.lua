-- oink.industries
-- lua source: addons/lbdh_map/lua/lbdh_map/sh_config.lua
LBDH_Map = LBDH_Map or {}

LBDH_Map.Config = {
    --[[ Quadrillage ]]-----------------------------------------------------

    -- Nombre de colonnes sur toute la largeur du terrain. Le côté d'une case
    -- en découle. Lu par la Carte du front (lbdh_capture/cl_carte.lua) et par
    -- les cases des entraînements (lbdh_entrainements/shared/30_case.lua).
    --
    -- Surtout ne pas revenir à une taille de case en dur : au zoom d'ouverture
    -- de l'ancienne carte, une case de 2048 unités faisait 1024 px de côté et
    -- on se retrouvait à l'intérieur d'une seule case, sans jamais voir une
    -- ligne. Dériver la case du terrain garantit un quadrillage lisible quelle
    -- que soit la map.
    --
    -- 26 = A..Z : au-delà les colonnes passent à AA, AB...
    GridColumns = 26,

    -- Les seuils de dézoom et les couleurs du quadrillage (GridMinLabelPx,
    -- GridMinLinePx, GridColor, GridLabelColor) ont été retirés le 10/11 avec la
    -- greffe sur mg_ctf, seule à les lire : la Carte du front a les siens.

    --[[ Valeurs par défaut des interrupteurs ]]----------------------------

    DefaultGrid    = true, -- quadrillage affiché (convar lbdh_map_grid)
    DefaultCapture = true, -- convar lbdh_map_capture, plus lue depuis le retrait de mg_ctf
}

