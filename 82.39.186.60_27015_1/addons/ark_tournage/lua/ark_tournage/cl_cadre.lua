-- oink.industries
-- lua source: addons/ark_tournage/lua/ark_tournage/cl_cadre.lua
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

-- ArkCam : le cadre 9:16. Un rectangle centre, hauteur = ScrH(), largeur = ScrH() * 9 / 16,
-- traits fins. Il sert a cadrer, puis on le cache pour filmer (arkcam_cadre).
--
-- DESSINE DANS PostRenderVGUI : apres l'interface, et hors de HUDPaint, que le mode propre
-- coupe (CHudGMod). Hook pose a l'affichage, retire au masquage. Rien d'alloue par image :
-- la geometrie et la couleur sont calculees une fois (et au changement de resolution).

if SERVER then return end

local COUL = Color(255, 255, 255, 170)
local EP = 2
local x, y, w, h = 0, 0, 0, 0
local tiers1, tiers2 = 0, 0

local function Mesurer()
    h = ScrH()
    w = math.floor(h * 9 / 16 + 0.5)
    x = math.floor((ScrW() - w) / 2)
    y = 0
    tiers1 = y + math.floor(h / 3)
    tiers2 = y + math.floor(h * 2 / 3)
end

local function Dessiner()
    surface.SetDrawColor(COUL)
    surface.DrawRect(x, y, w, EP)
    surface.DrawRect(x, y + h - EP, w, EP)
    surface.DrawRect(x, y, EP, h)
    surface.DrawRect(x + w - EP, y, EP, h)
    -- reperes des tiers, discrets : aide a placer le sujet
    surface.DrawRect(x, tiers1, 12, 1) surface.DrawRect(x + w - 12, tiers1, 12, 1)
    surface.DrawRect(x, tiers2, 12, 1) surface.DrawRect(x + w - 12, tiers2, 12, 1)
end

function ArkCam.Geometrie916() return x, y, w, h end

function ArkCam.AfficherCadre(oui)
    if oui and not ArkCam.Permis() then return end
    ArkCam.Cadre = oui and true or false
    if ArkCam.Cadre then
        Mesurer()
        hook.Add("PostRenderVGUI", "ArkTournage_Cadre", Dessiner)
        hook.Add("OnScreenSizeChanged", "ArkTournage_Cadre", Mesurer)
    else
        hook.Remove("PostRenderVGUI", "ArkTournage_Cadre")
        hook.Remove("OnScreenSizeChanged", "ArkTournage_Cadre")
    end
    hook.Run("ArkTournage_Change")
end

concommand.Add("arkcam_cadre", function()
    if not ArkCam.Permis() then return end
    ArkCam.AfficherCadre(not ArkCam.Cadre)
end)

