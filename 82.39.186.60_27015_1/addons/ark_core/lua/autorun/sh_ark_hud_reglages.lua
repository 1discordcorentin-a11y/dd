-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_hud_reglages.lua
-- ============================================================================
--  COUPE-CIRCUITS DU HUD ET DES INDICATEURS A L'ECRAN (09/12/2026, chantier FPS).
--
--  Poses par le SERVEUR et repliques a tous les clients : en cas de souci
--  visuel, `ark_<nom> 0` dans la console du serveur revient a l'ancien chemin
--  pour tout le monde, sans redemarrage.
--
--  FCVAR_REPLICATED SEUL, jamais FCVAR_ARCHIVE (OPTIMISATION.md §8 bis).
--  Cote client, chaque fichier relit la convar au moment de l'usage.
-- ============================================================================

if SERVER then AddCSLuaFile() end

ARK_HUD_REGLAGES = {
    {"ark_hud_boussole_rapide", "Boussole : texte a contour dessine en direct, tailles en cache (cl_orientation_bar.lua)"},
    {"ark_hud_cercles_rapides", "Cercles au sol : rien de dessine hors du champ de la camera ni loin dans le reflet de l eau (cl_foot_circle.lua)"},
    {"ark_ultra_pluie_reduite", "Mode /fps ULTRA : pluie forte et diluvienne a moitie moins de gouttes (cl_meteo.lua)"},
    {"ark_ultra_shaders_bas", "Mode /fps ULTRA : effets visuels en qualite Bas par defaut, un choix du joueur reste prioritaire (cl_ark_shaders.lua)"},
    {"ark_hud_cercles_lot", "Cercles au sol : dessines par lots (un mesh par materiau) quand ils ne se recouvrent pas a l'ecran (cl_foot_circle.lua)"},
    {"ark_hud_masquage_rapide", "HUDShouldDraw : etat lu une fois par image, noms a cacher gardes par nom (cl_hide_default.lua, catmullromcams)"},
    {"ark_hud_noms_cone", "Noms au-dessus des tetes : test d'invisibilite seulement pour qui est dans le cone de visee (ark_knowlist/cl_hud.lua)"},
    {"ark_hud_menus_materiaux", "Menus : materiau des icones et boutons resolu une fois par chemin (techniques, promo, ecrans de personnage)"},
    {"ark_portes_rapides", "Portes : cadre et battant replaces seulement quand la porte bouge ou s'ouvre, pas a chaque image (ark_door/cl_init.lua)"},
    {"ark_hud_contour_rapide", "Textes a contour (draw.SimpleTextOutlined) : police, mesure et couleur une fois par texte, pas une par passe du contour (cl_ark_contour_rapide.lua)"},
    {"ark_hud_etiquettes_lot", "Etiquettes 3D (coffres, lits, places...) : un FindInSphere par groupe de minuteurs au lieu d'un par classe (cl_ark_label3d.lua)"},
    {"ark_hud_allege_convoi", "HUD allege pendant la bataille du convoi : portraits d'escouade retires, portrait du bas fige, carte de mission cachee (cl_hud_figma.lua, cl_hud.lua)"},
    {"ark_hud_allege_melee", "HUD allege dans une grosse melee (8 joueurs a moins de 1800 unites, en combat) : memes allegements que le convoi (cl_hud_figma.lua)"},
    {"ark_hud_sol_rapide", "Objets au sol : la boucle de rendu ne repasse que sur les objets proches, plus sur toute la carte a chaque image (ark_img_cl.lua)"},
}

for _, r in ipairs(ARK_HUD_REGLAGES) do
    if not ConVarExists(r[1]) then
        CreateConVar(r[1], "1", FCVAR_REPLICATED, r[2], 0, 1)
    end
end

-- Vrai si le coupe-circuit est leve (ou pas encore cree : chemin rapide par defaut).
function ARK_HudReglage(cv)
    return cv == nil or cv:GetBool()
end

if SERVER then
    hook.Add("InitPostEntity", "ARK_HudReglages_Annonce", function()
        for _, r in ipairs(ARK_HUD_REGLAGES) do
            local v = GetConVar(r[1]):GetString()
            MsgC(v == "1" and Color(120, 200, 120) or Color(255, 90, 90),
                string.format("[ARK HUD] %s = %s%s\n", r[1], v,
                    v == "1" and "" or "   <-- COUPE (anormal hors incident)"))
        end
    end)
end

