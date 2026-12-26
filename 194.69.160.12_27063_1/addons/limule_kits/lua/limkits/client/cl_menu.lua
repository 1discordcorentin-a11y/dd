-- oink.industries
-- lua source: addons/limule_kits/lua/limkits/client/cl_menu.lua
--[[ limule_kits : menu de l'armurerie, côté client. Ouverture.
     Ce fichier reçoit l'ordre d'ouverture (message LimKits_OpenMenu, envoyé par le râtelier) et ouvre l'armurerie
     faite avec les composants de LimuleLib v3 (cl_menu_v3.lua, cl_menu_v3_choix.lua, cl_menu_v3_scene.lua).
     Refait le 10/11 : l'ancien menu de repli (cl_menu_v2.lua, sur l'ancienne lib) est retiré. Si LimuleLib v3
     n'est pas prête chez le joueur, une ligne dans le chat le dit ; rien d'autre ne s'ouvre.
     Le menu envoie le message LimKits_SelectLoadout : la sélection { primary, secondary, equip1, equip2 = classe },
     puis une table vide (skins) ; le serveur répond par LimKits_LoadoutResult (11/11, voir cl_menu_v3.lua).
     Les fichiers client sont chargés par LimuleLib v3 (Limule.Addon « limkits », lua/autorun/limkits_loader.lua :
     tout limkits/client/*.lua, triés par nom). ]]

LimKits = LimKits or {}

net.Receive("LimKits_OpenMenu", function()
    LimKits:OpenLoadoutMenu()
end)

--[[ Niveau du joueur, lu dans le MÊME ordre que le serveur (sv_core.lua) : la variable DarkRP « level »
     d'abord. Avant, le client lisait getLevel / GetLevel en premier : si les sources différaient, le menu
     montrait une arme libre que le serveur refusait. ]]
function LimKits:GetPlayerLevel(ply)
    if not IsValid(ply) then return 0 end
    if ply.getDarkRPVar then
        local lvl = ply:getDarkRPVar("level")
        if lvl ~= nil then return tonumber(lvl) or 0 end
    end
    if ply.getLevel then return tonumber(ply:getLevel()) or 0 end
    if ply.GetLevel then return tonumber(ply:GetLevel()) or 0 end
    if ply.GetDarkRPLevel then return tonumber(ply:GetDarkRPLevel()) or 0 end
    if ply.getDarkRPLevel then return tonumber(ply:getDarkRPLevel()) or 0 end
    return 0
end

--[[ Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le chargement : les couleurs sont
     lues au dessin). Renvoie Limule.UI, ou nil si la lib n'est pas prête : le menu ne s'ouvre pas, l'étiquette du
     râtelier se replie sur la police du jeu. ]]
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIScroll" }
function LimKits.UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Surface1 and UI.S and UI.Font and UI.DrawIcon
        and UI.RoundRect and UI.RoundRectEx and UI.Pill and UI.Rect and UI.MaskBegin and UI.MaskEnd
        and UI.Text and UI.TextMid and UI.TextMidFit and UI.DrawFit and UI.TextW and UI.LineH and UI.Wrap
        and UI.Ellipsis and UI.Mix and UI.Alpha and UI.Anim and UI.LerpColor and UI.PC
        and UI.Sound and UI.OpenDialog and UI.Confirm) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    return UI
end

function LimKits:OpenLoadoutMenu()
    if LimKits.UIv3() and LimKits.OpenLoadoutMenuV3 then
        return LimKits:OpenLoadoutMenuV3()
    end
    chat.AddText(Color(210, 160, 50), "[Armurerie] ", color_white, "L'armurerie demande LimuleLib v3.")
end

