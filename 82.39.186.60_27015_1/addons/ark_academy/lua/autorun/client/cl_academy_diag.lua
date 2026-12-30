-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_diag.lua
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

--[[---------------------------------------------------------------------------
    DIAGNOSTIC DU NAVIGATEUR INTEGRE — fichier ISOLE, sans dependance

    « Le tableau reste transparent » peut venir de quatre etages differents, et
    aucun ne se plaint. Ce fichier ne touche a rien : il ouvre une fenetre NORMALE
    a l'ecran, sans materiau ni dessin 3D2D, pour repondre a une seule question —
    le navigateur integre de GMod fonctionne-t-il chez ce joueur ?

    On ne peut pas utiliser `lua_run_cl` pour ca : `sv_allowcslua` vaut 0 sur un
    serveur public, comme il se doit.

        ark_test_web            page rouge, aucun media
        ark_test_web video      la video, avec les controles
        ark_test_web <url>      n'importe quelle page

    Tout ce que la page voit est renvoye dans la console, prefixe [TEST WEB].
-----------------------------------------------------------------------------]]

local COURS_DEFAUT = "https://hub.arkaia-community.com/cours/media/3"

local PAGE_ROUGE = [==[<!DOCTYPE html><html><head><meta charset="utf-8"></head>
<body style="margin:0;height:100vh;background:#c0392b;color:#fff;
font:700 84px/1.1 sans-serif;display:flex;align-items:center;justify-content:center">
TEST OK
<script>if(window.ark) ark.dire("page rouge affichee : le navigateur fonctionne");</script>
</body></html>]==]

local function PageVideo(url)
    return [==[<!DOCTYPE html><html><head><meta charset="utf-8"></head>
<body style="margin:0;height:100vh;background:#000">
<video id="v" src="]==] .. url .. [==[" autoplay muted controls playsinline
       style="width:100%;height:100%;object-fit:contain"></video>
<script>
var v = document.getElementById('v');
function dire(m){ if (window.ark) ark.dire(m); }
dire("page video montee");
v.addEventListener('loadedmetadata', function(){
    dire("metadonnees lues : " + v.videoWidth + "x" + v.videoHeight + ", " + Math.round(v.duration) + " s");
});
v.addEventListener('playing', function(){ dire("LECTURE EN COURS"); v.muted = false; v.volume = 1; });
v.addEventListener('error', function(){
    var c = v.error ? v.error.code : 0;
    dire("ECHEC video, code " + c + " (1 abandon, 2 reseau, 3 decodage, 4 format refuse)");
});
var p = v.play();
if (p && p.catch) p.catch(function(e){ dire("play() refuse : " + e); });
setTimeout(function(){
    dire("apres 3 s : readyState=" + v.readyState + " paused=" + v.paused + " temps=" + v.currentTime.toFixed(1));
}, 3000);
</script></body></html>]==]
end

local fenetre

concommand.Add("ark_test_web", function(_, _, args)
    local arg = string.Trim(args[1] or "")

    if IsValid(fenetre) then fenetre:Remove() end

    fenetre = vgui.Create("DFrame")
    fenetre:SetSize(math.min(900, ScrW() - 80), math.min(560, ScrH() - 80))
    fenetre:Center()
    fenetre:SetTitle("ARKAIA — test du navigateur integre")
    fenetre:MakePopup()

    local html = vgui.Create("DHTML", fenetre)
    html:Dock(FILL)
    -- La page rend compte de ce qu'elle voit : sans ca, un echec est parfaitement muet.
    html:AddFunction("ark", "dire", function(msg) MsgN("[TEST WEB] ", tostring(msg)) end)

    if arg == "" then
        html:SetHTML(PAGE_ROUGE)
        MsgN("[TEST WEB] page rouge montee — vois-tu un fond ROUGE avec « TEST OK » ?")
    elseif arg == "video" then
        html:SetHTML(PageVideo(COURS_DEFAUT))
        MsgN("[TEST WEB] video montee : ", COURS_DEFAUT)
    elseif string.sub(arg, 1, 4) == "http" then
        html:OpenURL(arg)
        MsgN("[TEST WEB] page ouverte : ", arg)
    else
        html:SetHTML(PageVideo(arg))
        MsgN("[TEST WEB] video montee : ", arg)
    end
end)

MsgN("[TEST WEB] commande disponible : ark_test_web  |  ark_test_web video  |  ark_test_web <url>")

