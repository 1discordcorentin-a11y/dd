-- oink.industries
-- lua source: addons/lbdh_map/lua/lbdh_map/cl_minimap.lua
--[[---------------------------------------------------------------------------
    LBDH Map - réglages du quadrillage de la carte "M". CLIENT.

    Depuis le retrait de mg_capture_the_flag (24/10), la carte "M" est la
    « Carte du front » de lbdh_capture (cl_carte.lua). C'est elle qui trace le
    quadrillage, ses libellés et son interrupteur. Elle lit ici :

      - LBDH_Map.Config.GridColumns (sh_config.lua) : le nombre de colonnes ;
      - la convar lbdh_map_grid : quadrillage affiché ou non. Choix du joueur,
        archivé ; le nom est gardé pour que personne ne perde son réglage.

    lbdh_entrainements lit aussi GridColumns pour nommer les cases (« H12 »).

    Retiré le 10/11 : la greffe sur MG_CTF.OpenMiniMap (passe de dessin du
    quadrillage, deux boutons au thème de mg_ctf, police LBDH_Map_Grid, réessai
    sur Think pendant 30 s). MG_CTF n'est plus défini nulle part : ce code ne
    pouvait plus s'exécuter, et la Carte du front se déclare déjà équipée
    (LBDH_MapHooked). Cet addon n'a donc plus aucune interface : il n'y avait
    rien à refaire avec LimuleLib v3 ici. Ce que le joueur voit (lignes, « B3 »,
    bouton du quadrillage) se trouve dans lbdh_capture/cl_carte.lua.
-----------------------------------------------------------------------------]]

local cvGrid    = CreateClientConVar("lbdh_map_grid",    LBDH_Map.Config.DefaultGrid    and "1" or "0", true, false,
    "Afficher le quadrillage sur la carte M.")

-- Plus lue par personne depuis le retrait de mg_ctf (la Carte du front montre
-- toujours les points). Gardée telle quelle : valeur archivée chez les joueurs.
local cvCapture = CreateClientConVar("lbdh_map_capture", LBDH_Map.Config.DefaultCapture and "1" or "0", true, false,
    "Afficher les points de capture sur la carte M.")

--[[---------------------------------------------------------------------------
    Diagnostic

    lbdh_map_diag : situe en une commande un quadrillage absent ou aberrant
    (convar à 0, carte du front absente, côté de case démesuré).
-----------------------------------------------------------------------------]]

-- Côté d'une case, en unités monde, déduit de la largeur du terrain : la même
-- formule que la Carte du front (lbdh_capture, Grille) et que les cases des
-- entraînements. Constant pour une map donnée : une case désigne toujours le
-- même endroit, quel que soit le zoom -- sans quoi annoncer « ennemi en B3 » à
-- la radio n'aurait aucun sens. Rend nil tant que le monde n'est pas prêt.
function LBDH_Map.DebugCellSize()
    local ok, cote = pcall(function()
        local mins, maxs = game.GetWorld():GetRenderBounds()
        local span = math.max(maxs.y - mins.y, 1)

        return span / math.max(LBDH_Map.Config.GridColumns, 1)
    end)

    return ok and cote or nil
end

concommand.Add("lbdh_map_diag", function()
    MsgN("---- LBDH Map : diagnostic carte M ----")
    MsgN("Carte du front presente : ", tostring(istable(LBDH_Capture) and istable(LBDH_Capture.Carte)))
    MsgN("Colonnes du quadrillage : ", tostring(LBDH_Map.Config.GridColumns))
    MsgN("lbdh_map_grid           : ", cvGrid:GetString())
    MsgN("lbdh_map_capture        : ", cvCapture:GetString())
    MsgN("Cote d'une case (unites): ", math.Round(LBDH_Map.DebugCellSize() or -1))
    MsgN("---------------------------------------")
end)

