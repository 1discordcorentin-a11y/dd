-- oink.industries
-- lua source: addons/ark_tournage/lua/ark_tournage/cl_propre.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ArkCam : le MODE PROPRE. Rien ne reste a l'ecran que le monde et les personnages.
--
-- METHODE, une seule regle plutot que 179 retouches :
--   * HUDShouldDraw -> false pour TOUS les elements de base tant que le mode est actif.
--     Parmi eux, `CHudGMod`, l'element qui appelle GM:HUDPaint : les ~179 hooks HUDPaint
--     d'Arkaia se taisent d'un coup. Avec lui CHudChat (chat de base) et CHudCrosshair.
--     Hors mode propre, le hook n'existe pas (il est pose et retire ici).
--   * PreDrawViewModel / PreDrawPlayerHands -> true : ni arme en main, ni mains.
--   * Ce qui ne passe pas par HUDPaint (DrawOverlay, PostRenderVGUI, PostDrawHUD, noms et
--     barres 3D, panneaux vgui permanents) teste `ArkCam.Propre` a sa premiere ligne, dans son
--     propre fichier. ArkCam.PanneauxHUD liste les panneaux vgui caches puis rendus.
--
-- POURQUOI PAS `cl_drawhud 0` : il couperait aussi les HUDPaint, mais c'est une cvar moteur a
-- restaurer dans tous les cas de sortie (mort, deconnexion, crash du jeu), et sa protection
-- n'a pas pu etre verifiee sur un client (pas de GMod dans l'environnement de developpement).
-- CHudGMod donne le meme resultat, sans rien laisser derriere soi.
--
-- DEUX DRAPEAUX depuis le 10/12/2026. `PropreStaff` : ce mode-ci, reserve au staff. `Propre` : ce mode-ci OU l'ecran
-- vide des joueurs (F6, ark_core/cam/cl_ark_ecran_vide.lua). Un affichage passif teste `Propre` ; ce qu'un joueur ne
-- doit pas rater (ecran de KO, alerte AFK, fiche d'un objet survole) teste `PropreStaff`.

if SERVER then return end

local NOM = "ArkTournage_Propre"

-- Panneaux vgui permanents du HUD : fonction -> panneau (ou nil). Remplie ici et par les
-- addons qui ont un tel panneau. Caches a l'entree, rendus a la sortie s'ils etaient visibles.
ArkCam.PanneauxHUD = ArkCam.PanneauxHUD or {}
local caches = {}

local function Rien() return false end
local function Vrai() return true end

local function CacherPanneaux(oui)
    if oui then
        for nom, f in pairs(ArkCam.PanneauxHUD) do
            local ok, p = pcall(f)
            if ok and IsValid(p) and p:IsVisible() then
                p:SetVisible(false)
                caches[nom] = p
            end
        end
    else
        for nom, p in pairs(caches) do
            if IsValid(p) then p:SetVisible(true) end
            caches[nom] = nil
        end
    end
end

function ArkCam.MajPropre()
    ArkCam.Propre = ArkCam.PropreStaff or _G.ARK_ECRAN_VIDE == true
end

function ArkCam.ActiverPropre(oui)
    if oui and not ArkCam.Permis() then return end
    oui = oui and true or false
    if oui == ArkCam.PropreStaff then return end
    ArkCam.PropreStaff = oui
    ArkCam.MajPropre()
    if oui then
        hook.Add("HUDShouldDraw", NOM, Rien)
        hook.Add("PreDrawViewModel", NOM, Vrai)
        hook.Add("PreDrawPlayerHands", NOM, Vrai)
        if ArkCam.FermerPanneau then ArkCam.FermerPanneau() end
        if IsValid(g_ContextMenu) then g_ContextMenu:Close() end
        CacherPanneaux(true)
    else
        hook.Remove("HUDShouldDraw", NOM)
        hook.Remove("PreDrawViewModel", NOM)
        hook.Remove("PreDrawPlayerHands", NOM)
        CacherPanneaux(false)
    end
    hook.Run("ArkTournage_Change")
end

--- Tout rendre (mort, deconnexion, changement de map) : mode propre, camera, cadre, panneau.
function ArkCam.ToutArreter()
    if ArkCam.Arreter then ArkCam.Arreter() end
    ArkCam.ActiverPropre(false)
    if ArkCam.AfficherCadre and ArkCam.Cadre then ArkCam.AfficherCadre(false) end
    if ArkCam.FermerPanneau then ArkCam.FermerPanneau() end
end

concommand.Add("arkcam_propre", function()
    if not ArkCam.Permis() then return end
    ArkCam.ActiverPropre(not ArkCam.PropreStaff)
end)

