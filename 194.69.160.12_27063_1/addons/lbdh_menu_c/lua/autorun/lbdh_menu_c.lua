-- oink.industries
-- lua source: addons/lbdh_menu_c/lua/autorun/lbdh_menu_c.lua
--[[ LBDH Menu C v3 (variante A v2) : le menu C de Sandbox au style LimuleLib v3.

     En haut à gauche : tuiles « Serveur » et « Réglages » (à la place des icônes du bureau).
     En haut au centre : « Plans de construction ». En haut à droite : « Liens ».
     En bas à gauche : carte du joueur, section Staff, actions rapides.
     Clic droit sur une entité, C ouvert : menu Propriétés de GMod restylé (mêmes entrées).

     Refait le 10/11 avec les composants de LimuleLib v3 (LimuleUISurface, LimuleUIScroll, LimuleUIGrid,
     LimuleUIButton, LimuleUIIconButton, LimuleUIEntry) : même disposition, mêmes entrées, mêmes fonctions.

     Sans LimuleLib v3, ou avec lbdh_menuc 0 (console client) : menu C d'origine, rien touché.
     Commandes client : lbdh_menuc_test (aperçu sans C), lbdh_menuc_reload. ]]

LBDH_MenuC = LBDH_MenuC or {}

-- Ordre de chargement (client) ; relu par lbdh_menuc_reload.
LBDH_MenuC.Fichiers = {
    "lbdh_menu_c/cl_config.lua",
    "lbdh_menu_c/cl_style.lua",
    "lbdh_menu_c/cl_actions.lua",
    "lbdh_menu_c/cl_montant.lua",
    "lbdh_menu_c/cl_vgui.lua",
    "lbdh_menu_c/cl_menu.lua",
    "lbdh_menu_c/cl_proprietes.lua",
}

if SERVER then
    AddCSLuaFile()
    for _, f in ipairs(LBDH_MenuC.Fichiers) do AddCSLuaFile(f) end
    -- Logos des liens (5 petits PNG) : envoyés par le serveur tant qu'ils ne sont pas dans le pack Workshop.
    for _, f in ipairs({ "lbdh", "aide", "all", "us", "steam" }) do resource.AddFile("materials/lbdh_menu_c/liens/" .. f .. ".png") end
    return
end

for _, f in ipairs(LBDH_MenuC.Fichiers) do include(f) end

