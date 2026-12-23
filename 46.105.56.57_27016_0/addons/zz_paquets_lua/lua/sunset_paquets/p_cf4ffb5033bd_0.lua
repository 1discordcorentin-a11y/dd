-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_cf4ffb5033bd.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_sunset_characterscreator/lua/","sunset_characterscreator/client/cl_network.lua",[=[
-- When a player want to open the character menu
net.Receive("SCC:OpenMenu", function(_, pPlayer)

    local iAction = net.ReadUInt(8)

    if iAction == 1 then -- Open the character menu
        
        local tTable, bBool = net.ReadTable(), net.ReadBool()
		SCC:OpenMainMenu(tTable, bBool or false)

    elseif iAction == 2 then -- Close the character menu
        if IsValid(SCC.vMainMenu) then
            -- Anim de fermeture JS + fondu Lua, puis suppression du panel.
            -- (référence locale: SCC.vMainMenu peut avoir été remplacé entre temps)
            local vMenu = SCC.vMainMenu
            if IsValid(vMenu.vHTML) then
                vMenu.vHTML:QueueJavascript("window.SCCClose && SCCClose();")
            elseif vMenu.SCCClose then
                -- Menu Lua (clients 32 bits) : rend la main au joueur
                -- tout de suite, le fondu ci-dessous fait l'animation
                vMenu:SCCClose()
            end
            vMenu:AlphaTo(0, 0.3, 0, function()
                if IsValid(vMenu) then vMenu:Remove() end
            end)
        end
    end
    
end)

-- ===========================================================================
-- Pop-up « Mise à jour » (13/12/2026)
-- Une fois par connexion, 2 s après le choix du personnage (SCC:CharId passe
-- de 0 à un numéro), sauf si le joueur a déjà cliqué « Passer » pour cette
-- version (cookie sur son PC). Échap = il revient à la prochaine connexion.
-- 64 bits : DHTML. 32 bits : même fenêtre en Lua (le DHTML les fait planter).
-- Placé ici (fichier déjà chargé) pour partir en lua refresh, sans reboot.
-- « Ce que tu as raté » : sous la dernière version, le pop-up montre aussi toutes celles sorties
-- depuis le dernier « Passer » du joueur (toutes s'il n'a jamais cliqué).
-- Prochaine mise à jour : ajouter UN bloc en haut de M.Versions ci-dessous et donner à l'ancien
-- son adresse (Lien). Ne pas retirer les anciens : ce sont eux qui servent au rattrapage.
-- Console : sunset_maj (rouvrir), sunset_maj_oublier (effacer « Passer »),
--           sunset_maj_oublier 2.05 (faire comme si la dernière vue était la 2.05).
-- Source de la maquette : Dev EasyRP/_outils/maj_popup
-- ===========================================================================
do
    SunsetMaj = SunsetMaj or {}
    local M = SunsetMaj

    local SITE = "https://sunsetgames.fr/patchnote_easyrp/"
    M.Logo = "https://i.imgur.com/o0W9WLl.png"

    -- La plus récente en premier. Num : des chiffres à comparer (2.06 < 2.07 < 2.10).
    -- Img : dossier des vignettes ; Fond : image de gauche, en jpg (le Lua 32 bits ne lit pas le webp).
    M.Versions = {
        {
            Num = "2.08", Date = "18 décembre 2026", Lien = SITE .. "2.08/",
            Img = SITE .. "img/208/", Fond = SITE .. "img/208/popup.jpg",
            Intro = "Le vieux cinéma est devenu le Sunset Casino, avec un hôtel au-dessus. Les règles et les touches sont dans le patchnote.",
            Cases = {
                { "pop-casino.webp",    "Sunset Casino",  "Néons, marbre et tapis rouge à la place du cinéma." },
                { "pop-machines.webp",  "Machines à sous", "46 machines, 7 jeux. Assieds-toi avec E et joue." },
                { "pop-blackjack.webp", "Blackjack",      "6 tables, jusqu'à 5 joueurs contre la banque." },
                { "pop-roulette.webp",  "Roulette",       "Pose tes jetons, la caméra suit la bille." },
                { "pop-poker.webp",     "Poker",          "Texas Hold'em entre joueurs, de 2 à 8 par table." },
                { "pop-hotel.webp",     "Hôtel Sunset",   "8 chambres et 2 suites, avec vue sur la ville." },
            },
            Aussi = "une connexion plus rapide, la villa comprise dans le VIP Légendaire et plusieurs corrections.",
        },
        {
            Num = "2.07", Date = "16 décembre 2026", Lien = SITE .. "2.07/",
            Img = SITE .. "img/207/", Fond = SITE .. "img/207/popup.jpg",
            Intro = "Une villa sur son île, un métier rien qu'à toi et une nouvelle arène. Tout le détail est dans le patchnote.",
            Cases = {
                { "pop-villa.webp",  "Les villas",        "Une piscine, une île, et rien que ton groupe dedans." },
                { "pop-essai.webp",  "Essai gratuit",     "15 minutes offertes, puis location à la semaine." },
                { "pop-soiree.webp", "Soirée à la villa", "Billard, fléchettes, arcade, bar et mode soirée." },
                { "pop-radio.webp",  "Télé et radios",    "YouTube et 12 radios, avec le même son pour tous." },
                { "pop-job.webp",    "Job perso",         "Ton métier à toi : nom, skin, armes et paie." },
                { "pop-arene.webp",  "Arène de Noël",     "La Zone GF devient un marché de Noël enneigé." },
            },
            Aussi = "des peines de prison mieux enregistrées, des accessoires mieux affichés et moins de petits gels.",
        },
        {
            Num = "2.06", Date = "15 décembre 2026", Lien = SITE .. "2.06/",
            Img = SITE .. "img/206/", Fond = SITE .. "img/206/popup.jpg",
            Cases = {
                { "pop-easybuild.webp", "EasyBuild",           "Construis en deux clics. VIP Diamant et Légendaire." },
                { "pop-objets.webp",    "Objets animés",       "20 objets 3D à la place des PNJ de service." },
                { "pop-coffre.webp",    "Coffre de la banque", "Porte blindée et infos du braquage à l'écran." },
                { "pop-vote.webp",      "Élection du maire",   "Le vote, avec la photo Steam des candidats." },
                { "pop-neige.webp",     "Neige en ville",      "Elle s'entasse le long des trottoirs." },
                { "pop-qualite.webp",   "Qualité des effets",  "4 niveaux, de Basse à Ultra, dans le F6." },
            },
            Aussi = "le tazer suit la même règle avec les armes récentes, et un message te prévient quand ton VIP se termine.",
        },
        {
            Num = "2.05", Date = "13 décembre 2026", Lien = SITE .. "2.05/",
            Img = SITE .. "img/", Fond = SITE .. "img/partage.jpg",
            Cases = {
                { "hud-epure.webp",    "Nouveau HUD",      "Plus léger, sans fond. 6 styles au choix dans le F6." },
                { "caisse.webp",       "36 couteaux CS",   "Et une caisse qui ne donne jamais deux fois le même." },
                { "f6-menu.webp",      "Menu F6 refait",   "Tes réglages gardés d'une connexion à l'autre." },
                { "reroll-canon.webp", "Le Reroll",        "Améliore tes armes dans la boutique F1." },
                { "residence-1.webp",  "Résidence Sunset", "Un logement sur le toit de la banque." },
                { "hd-1-apres.webp",   "Rockford en HD",   "Premier aperçu : routes et trottoirs refaits." },
            },
            Aussi = "recul des armes revu, police rééquipée, filtres photo, l'hiver en ville et plein de corrections.",
        },
    }
    M.Version = M.Versions[1].Num

    local COOKIE = "sunset_maj_passee"

    -- Les versions à montrer et le titre du rattrapage (nil s'il n'a rien raté)
    function M:AMontrer()
        local iVue = tonumber(cookie.GetString(COOKIE, "")) or 0
        local sTitre = "Ce que tu as raté"
        if iVue == 0 then
            sTitre = "Ce que tu as peut-être raté"           -- jamais cliqué « Passer » : on ne sait pas
        elseif iVue >= tonumber(self.Version) then
            iVue, sTitre = 0, "Les mises à jour précédentes" -- rouvert à la main avec sunset_maj
        end
        local t = {}
        for i, v in ipairs(self.Versions) do
            if i == 1 or tonumber(v.Num) > iVue then t[#t + 1] = v end
        end
        return t, #t > 1 and sTitre or nil
    end

    local function Liste(t)
        local tNoms = {}
        for i = 2, #t do tNoms[#tNoms + 1] = "V" .. t[i].Num end
        return table.concat(tNoms, ", ")
    end

    -- -----------------------------------------------------------------------
    -- Version HTML (64 bits)
    -- -----------------------------------------------------------------------
    local HTML = [==[<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Inter+Tight:wght@600;700;800&family=JetBrains+Mono:wght@500;600&display=swap" rel="stylesheet">
<style>
:root{--bg:#0e1014;--bg2:#14171c;--line:rgba(255,255,255,.08);--line2:rgba(255,255,255,.14);--text:#eceef1;--muted:#8d939d;--soft:#b9bec6;--accent:#ff6a2b;--accent2:#ffae5c}
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:100%;height:100%;overflow:hidden;background:transparent;font-family:Inter,"Segoe UI",Arial,sans-serif;color:var(--text);-webkit-font-smoothing:antialiased;user-select:none}
.scene{position:fixed;top:0;right:0;bottom:0;left:0;display:flex;align-items:center;justify-content:center;zoom:{{ZOOM}}}
.carte{width:1000px;height:{{HAUT}}px;display:flex;border-radius:14px;overflow:hidden;background:var(--bg);border:1px solid var(--line2);box-shadow:0 30px 80px rgba(0,0,0,.6);animation:entree .35s cubic-bezier(.2,.8,.2,1) both}
@keyframes entree{from{opacity:0;transform:translateY(14px) scale(.98)}to{opacity:1;transform:none}}
.gauche{position:relative;width:360px;flex:none;background:#000;overflow:hidden}
.gauche>.fond{position:absolute;z-index:0;top:0;right:0;bottom:0;left:0;background-position:center;background-size:cover;opacity:0;transition:opacity .35s}
.gauche>.fond.on{opacity:1}
.gauche::after{content:"";position:absolute;top:0;right:0;bottom:0;left:0;background:linear-gradient(180deg,rgba(8,9,11,.35) 0%,rgba(8,9,11,.15) 35%,rgba(8,9,11,.92) 78%,#0e1014 100%)}
.gauche>*{position:relative;z-index:1}
.logo{position:absolute;top:22px;left:24px;height:78px;filter:drop-shadow(0 2px 8px rgba(0,0,0,.45))}
.version{position:absolute;left:28px;right:28px;bottom:30px}
.version .mini{font:600 12px/1 "JetBrains Mono",monospace;letter-spacing:.18em;color:var(--accent2);text-transform:uppercase}
.version .num{font:800 104px/.9 "Inter Tight",Inter,sans-serif;letter-spacing:-.04em;margin:12px 0 10px;background:linear-gradient(180deg,#fff 30%,#ffd2b3);-webkit-background-clip:text;color:transparent}
.version .num span{color:var(--accent);-webkit-text-fill-color:var(--accent)}
.version .date{font:500 14px/1.3 Inter,sans-serif;color:var(--soft)}
.puces{display:flex;flex-wrap:wrap;gap:8px;margin-top:18px}
.puces button{font:600 13px/1 "Inter Tight",Inter,sans-serif;color:var(--soft);background:rgba(14,16,20,.7);border:1px solid var(--line2);border-radius:99px;padding:8px 13px;cursor:pointer;transition:border-color .15s,color .15s,background .15s}
.puces button:hover{border-color:rgba(255,255,255,.35);color:#fff}
.puces button.on{background:var(--accent);border-color:var(--accent);color:#14080a}
.droite{flex:1;min-width:0;display:flex;flex-direction:column;padding:0 0 26px}
.defile{flex:1;min-height:0;overflow-x:hidden;overflow-y:auto;position:relative;padding:32px 36px 4px}
.defile::-webkit-scrollbar{width:8px}
.defile::-webkit-scrollbar-track{background:transparent}
.defile::-webkit-scrollbar-thumb{background:rgba(255,255,255,.16);border-radius:8px}
.defile::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.3)}
.rate{display:flex;align-items:center;gap:14px;margin:56px 0 4px;font:700 25px/1.15 "Inter Tight",Inter,sans-serif;letter-spacing:-.02em;color:var(--accent2)}
.rate::after{content:"";flex:1;height:1px;background:var(--line2)}
.tv{display:flex;align-items:baseline;gap:12px;padding-top:20px}
.tv b{font:700 21px/1 "Inter Tight",Inter,sans-serif}
.tv span{font-size:13px;color:var(--muted)}
.tv a{margin-left:auto;font-size:13px;font-weight:600;color:var(--accent2);cursor:pointer}
.tv a:hover{text-decoration:underline}
.ancien .grille{margin:12px 0 11px}
.ancien:last-child{padding-bottom:18px}
.saut{display:flex;align-items:center;gap:10px;margin:8px 36px 0;padding:12px 16px;border-radius:9px;border:1px solid rgba(255,106,43,.4);background:rgba(255,106,43,.1);color:var(--text);font:600 14px/1.2 Inter,sans-serif;cursor:pointer;text-align:left;transition:background .15s}
.saut:hover{background:rgba(255,106,43,.2)}
.saut span{color:var(--soft);font-weight:500}
.saut i{margin-left:auto;font-style:normal;color:var(--accent2)}
.kicker{display:flex;align-items:center;gap:10px;font:600 12px/1 "JetBrains Mono",monospace;letter-spacing:.16em;color:var(--accent);text-transform:uppercase}
.kicker i{width:8px;height:8px;border-radius:50%;background:var(--accent);box-shadow:0 0 0 4px rgba(255,106,43,.18)}
h1{font:700 34px/1.1 "Inter Tight",Inter,sans-serif;letter-spacing:-.02em;margin:14px 0 8px}
.intro{font-size:15px;line-height:1.5;color:var(--soft)}
.grille{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:10px 14px;margin:20px 0 14px}
.item{display:flex;gap:12px;align-items:center;padding:9px;border-radius:10px;background:var(--bg2);border:1px solid var(--line)}
.item img{width:74px;height:46px;object-fit:cover;border-radius:6px;flex:none;background:#1b1f26}
.item b{display:block;font:600 14px/1.2 Inter,sans-serif;margin-bottom:3px}
.item p{font-size:12.5px;line-height:1.35;color:var(--muted)}
.aussi{font-size:13px;line-height:1.45;color:var(--muted)}
.aussi strong{color:var(--soft);font-weight:600}
.bas{margin:14px 36px 0;display:flex;align-items:center;gap:12px}
.btn{font:600 15px/1 Inter,sans-serif;border-radius:9px;padding:14px 20px;cursor:pointer;border:1px solid transparent;transition:background .15s,border-color .15s,transform .1s}
.btn:active{transform:translateY(1px)}
.btn.lire{background:var(--accent);color:#14080a}.btn.lire:hover{background:#ff7d45}
.btn.passer{background:transparent;color:var(--text);border-color:var(--line2)}.btn.passer:hover{background:rgba(255,255,255,.06);border-color:rgba(255,255,255,.28)}
.aide{margin-left:auto;text-align:right;font-size:12px;line-height:1.5;color:var(--muted)}
.aide b{color:var(--soft);font-weight:600}
.aide kbd{font:600 11px/1 "JetBrains Mono",monospace;color:var(--soft);border:1px solid var(--line2);border-radius:4px;padding:2px 5px}
</style></head><body>
<div class="scene"><div class="carte">
<div class="gauche">{{FONDS}}<img class="logo" src="{{LOGO}}" alt="">
<div class="version"><div class="mini">Mise à jour</div><div class="num" id="num">{{NUM}}</div><div class="date" id="date">{{DATE}}</div>{{PUCES}}</div></div>
<div class="droite"><div class="defile" id="defile">
<section data-num="{{VERSION}}" data-date="{{DATE}}">
<div class="kicker"><i></i>Nouvelle mise à jour</div>
<h1>Sunset EasyRP passe en V{{VERSION}}</h1>
<p class="intro">{{INTRO}}</p>
<div class="grille">{{CASES}}</div>
<p class="aussi"><strong>Et aussi :</strong> {{AUSSI}}</p>
</section>{{ANCIENS}}</div>
{{SAUT}}
<div class="bas">
<button class="btn lire" onclick="appel('lire',1)">Lire le patchnote ↗</button>
<button class="btn passer" onclick="appel('passer')">Passer</button>
<div class="aide"><b>Passer</b> : tu ne le reverras plus.<br><kbd>Échap</kbd> : il reviendra à ta prochaine connexion.</div>
</div></div></div></div>
<script>
function appel(n,a){if(window.sunset&&sunset[n])sunset[n](a);}
(function(){
  var d=document.getElementById('defile'),s=[].slice.call(d.querySelectorAll('section')),p=[].slice.call(document.querySelectorAll('.puces button'));
  var f=[].slice.call(document.querySelectorAll('.fond')),j=document.getElementById('saut'),r=document.getElementById('rate'),ici=-1,bas=null,vise=-1,fin=0;
  function haut(i){return i===0?0:(i===1&&r?r:s[i]).offsetTop-18}
  window.aller=function(i){vise=i;clearTimeout(fin);fin=setTimeout(function(){vise=-1;suivre()},900);d.scrollTo({top:haut(i),behavior:'smooth'});montrer(i)};
  window.sauter=function(){aller(bas?0:1)};
  function montrer(n){
    if(n===ici)return;ici=n;
    document.getElementById('num').innerHTML='V'+s[n].getAttribute('data-num').replace('.','<span>.</span>');
    document.getElementById('date').textContent=s[n].getAttribute('data-date');
    p.forEach(function(b,i){b.className=i===n?'on':''});
    f.forEach(function(e,i){e.className=i===n?'fond on':'fond'});
    var b=n>0;
    if(j&&b!==bas){bas=b;j.innerHTML=b?'Revenir à la V'+s[0].getAttribute('data-num')+'<i>↑</i>':j.getAttribute('data-texte')+'<i>↓</i>'}
  }
  function suivre(){
    if(vise>=0)return;
    var y=d.scrollTop,n=0;
    s.forEach(function(e,i){if(i&&y+d.clientHeight*.4>=(i===1&&r?r:e).offsetTop)n=i});
    if(s.length>1&&y+d.clientHeight>=d.scrollHeight-4)n=s.length-1;
    montrer(n);
  }
  d.addEventListener('scroll',suivre);suivre();
})();
</script>
</body></html>]==]

    local function esc(s)
        return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
    end

    local function CasesHtml(v)
        local t = {}
        for _, c in ipairs(v.Cases) do
            t[#t + 1] = ('<div class="item"><img src="%s%s" alt=""><div><b>%s</b><p>%s</p></div></div>')
                :format(esc(v.Img), esc(c[1]), esc(c[2]), esc(c[3]))
        end
        return table.concat(t)
    end

    function M:Html(fZoom, tListe, sTitre)
        local v1 = tListe[1]
        local tFonds, tPuces, tAnciens = {}, {}, {}
        for i, v in ipairs(tListe) do
            tFonds[i] = ('<div class="fond%s" style="background-image:url(%s)"></div>'):format(i == 1 and " on" or "", esc(v.Fond))
            tPuces[i] = ('<button onclick="aller(%d)">V%s</button>'):format(i - 1, esc(v.Num))
            if i > 1 then
                tAnciens[#tAnciens + 1] = ('<section class="ancien" data-num="%s" data-date="%s"><div class="tv"><b>V%s</b><span>%s</span><a onclick="appel(\'lire\',%d)">Tout le détail ↗</a></div><div class="grille">%s</div><p class="aussi"><strong>Et aussi :</strong> %s</p></section>')
                    :format(esc(v.Num), esc(v.Date), esc(v.Num), esc(v.Date), i, CasesHtml(v), esc(v.Aussi))
            end
        end
        local sSaut, bRate = "", sTitre ~= nil
        if bRate then
            local sTexte = esc(sTitre) .. " <span>" .. esc(Liste(tListe)) .. "</span>"
            sSaut = ('<button class="saut" id="saut" onclick="sauter()" data-texte="%s">%s<i>↓</i></button>'):format(esc(sTexte), sTexte)
        end
        local tVars = {
            ZOOM = ("%.4f"):format(fZoom), HAUT = bRate and "650" or "580", LOGO = esc(self.Logo),
            NUM = "V" .. esc(v1.Num):gsub("%.", "<span>.</span>", 1), DATE = esc(v1.Date), VERSION = esc(v1.Num),
            INTRO = esc(v1.Intro), CASES = CasesHtml(v1), AUSSI = esc(v1.Aussi),
            FONDS = table.concat(tFonds), PUCES = bRate and '<div class="puces">' .. table.concat(tPuces) .. "</div>" or "",
            ANCIENS = bRate and '<div class="rate" id="rate">' .. esc(sTitre) .. "</div>" .. table.concat(tAnciens) or "",
            SAUT = sSaut,
        }
        return (HTML:gsub("{{(%u+)}}", function(k) return tVars[k] or "" end))
    end

    -- -----------------------------------------------------------------------
    -- Ouverture / fermeture
    -- -----------------------------------------------------------------------
    function M:Fermer(bPasser)
        if bPasser then cookie.Set(COOKIE, self.Version) end
        local v = self.Panel
        self.Panel = nil
        if SunsetUI and SunsetUI.PopMenu and IsValid(v) then SunsetUI.PopMenu(v) end
        if IsValid(v) then
            v.bClosing = true
            v:SetMouseInputEnabled(false)
            v:SetKeyboardInputEnabled(false)
            v:AlphaTo(0, 0.2, 0, function() if IsValid(v) then v:Remove() end end)
        end
    end

    local function UseLua()
        if SunsetUI and SunsetUI.UseLua then return SunsetUI.UseLua() end
        return not (jit and jit.arch == "x64")
    end

    -- Échelle commune aux deux versions : la carte est pensée pour du 1080p
    local function Echelle()
        return math.min(ScrH() / 1080, ScrW() / 1100)
    end

    function M:Ouvrir()
        if IsValid(self.Panel) then return end
        local tListe, sTitre = self:AMontrer()

        local v = vgui.Create("EditablePanel")
        v:SetSize(ScrW(), ScrH())
        v:SetPos(0, 0)
        v:SetAlpha(0)
        v:AlphaTo(255, 0.25)
        v:MakePopup()
        v.fStart = SysTime()
        v.Close = function() M:Fermer(false) end -- Échap (SunsetUI.CloseTop)
        v.Paint = function(s, w, h)
            Derma_DrawBackgroundBlur(s, s.fStart)
            surface.SetDrawColor(5, 6, 8, 160)
            surface.DrawRect(0, 0, w, h)
        end
        self.Panel = v
        if SunsetUI and SunsetUI.PushMenu then SunsetUI.PushMenu(v) end

        if UseLua() then
            local bOk, sErr = pcall(self.RemplirLua, self, v, tListe, sTitre)
            if not bOk then
                ErrorNoHalt("[SunsetMaj] " .. tostring(sErr) .. "\n")
                self:Fermer(false)
            end
        else
            local html = vgui.Create("DHTML", v)
            html:Dock(FILL)
            html:SetAlpha(0)
            html:AddFunction("sunset", "lire", function(i) gui.OpenURL((tListe[tonumber(i) or 1] or tListe[1]).Lien) end)
            html:AddFunction("sunset", "passer", function() M:Fermer(true) end)
            html:AddFunction("sunset", "plustard", function() M:Fermer(false) end)
            html.OnDocumentReady = function(s) if IsValid(s) then s:AlphaTo(255, 0.15) end end
            html:SetHTML(self:Html(Echelle(), tListe, sTitre))
            -- filet de sécurité si OnDocumentReady n'arrive pas
            timer.Simple(3, function() if IsValid(html) and html:GetAlpha() < 255 then html:SetAlpha(255) end end)
        end
    end

    -- -----------------------------------------------------------------------
    -- Version Lua (32 bits) : même mise en page, sans les vignettes (webp)
    -- -----------------------------------------------------------------------
    local cBg, cBg2 = Color(14, 16, 20), Color(20, 23, 28)
    local cLine, cLine2 = Color(30, 32, 36), Color(46, 48, 52)
    local cText, cSoft, cMuted = Color(236, 238, 241), Color(185, 190, 198), Color(141, 147, 157)
    local cAcc, cAccH, cAcc2 = Color(255, 106, 43), Color(255, 125, 69), Color(255, 174, 92)
    local cDark = Color(20, 8, 10)

    function M:RemplirLua(v, tListe, sTitre)
        local SUI = SunsetUI
        local f = Echelle()
        local function S(n) return math.Round(n * f) end
        -- police : taille en pixels d'une maquette 1080p
        local function F(sPoids, iPx)
            if SUI and SUI.Font then return SUI.Font(sPoids, iPx * f / (math.min(ScrH() / 52, ScrW() / 82))) end
            return "DermaLarge"
        end

        local W, H = S(1000), S(sTitre and 650 or 580)
        local X, Y = math.Round((ScrW() - W) / 2), math.Round((ScrH() - H) / 2)
        local LW = S(360)
        local R = math.max(S(18), 17) -- arrondi > 16 px : lisse en jeu

        local tFonds, mLogo = {}
        local iIci = 1 -- version affichée à gauche, suit le défilement
        if SUI and SUI.WebMaterial then
            for i, t in ipairs(tListe) do SUI.WebMaterial(t.Fond, function(m) tFonds[i] = m end) end
            SUI.WebMaterial(self.Logo, function(m) mLogo = m end)
        end

        local fTitre, fIntro, fKick = F("Bold", 34), F("Medium", 15), F("SemiBold", 12)
        local fCase, fCaseTxt, fAide = F("SemiBold", 14), F("Medium", 13), F("Medium", 12)
        local fNum, fDate, fBtn = F("Bold", 96), F("Medium", 14), F("SemiBold", 15)

        local carte = vgui.Create("DPanel", v)
        carte:SetPos(X, Y)
        carte:SetSize(W, H)
        local function Peindre(s, w, h)
            draw.RoundedBox(R, 0, 0, w, h, cLine2)
            draw.RoundedBox(R, 1, 1, w - 2, h - 2, cBg)

            -- colonne de gauche (image, logo, version)
            if SUI and SUI.ClipBegin then
                SUI.ClipBegin(R, 1, 1, LW, h - 2, true, false, true, false)
                if tFonds[iIci] then SUI.DrawMaterialCover(tFonds[iIci], 1, 1, LW, h - 2) end
                surface.SetDrawColor(8, 9, 11, 90)
                surface.DrawRect(1, 1, LW, h - 2)
                -- fondu vers le bas (gradient-d : opaque en BAS), dans la découpe arrondie
                surface.SetMaterial(SUI.Mat.GradD)
                surface.SetDrawColor(cBg)
                surface.DrawTexturedRect(1, math.Round(h * 0.3), LW, math.Round(h * 0.7))
                SUI.ClipEnd()
            end
            if mLogo and SUI then SUI.DrawMaterialContain(mLogo, S(24), S(22), S(160), S(78)) end
            local yV = h - (sTitre and S(42) or 0) -- place des boutons de version
            draw.SimpleText(SUI and SUI.Upper("Mise à jour") or "MISE À JOUR", fKick, S(28), yV - S(150), cAcc2)
            draw.SimpleText("V" .. tListe[iIci].Num, fNum, S(24), yV - S(132), cText)
            draw.SimpleText(tListe[iIci].Date, fDate, S(28), yV - S(48), cSoft)

            -- aide en bas à droite
            draw.SimpleText("Passer : tu ne le reverras plus.", fAide, w - S(36), h - S(62), cSoft, TEXT_ALIGN_RIGHT)
            draw.SimpleText("Échap : il reviendra à ta prochaine connexion.", fAide, w - S(36), h - S(42), cMuted, TEXT_ALIGN_RIGHT)
        end
        -- une erreur de dessin ferme la fenêtre au lieu de bloquer l'écran du joueur
        carte.Paint = function(s, w, h)
            local bOk, sErr = pcall(Peindre, s, w, h)
            if not bOk then
                if SUI and SUI.ClipEnd then pcall(SUI.ClipEnd) end
                ErrorNoHalt("[SunsetMaj] " .. tostring(sErr) .. "\n")
                M:Fermer(false)
            end
        end

        local function Bouton(sTexte, bPlein, x, w, fnClic)
            local b = vgui.Create("DButton", carte)
            b:SetText("")
            b:SetPos(x, H - S(26) - S(44))
            b:SetSize(w, S(44))
            b.Paint = function(s, bw, bh)
                local bHov = s:IsHovered()
                if bPlein then
                    draw.RoundedBox(S(8), 0, 0, bw, bh, bHov and cAccH or cAcc)
                    draw.SimpleText(sTexte, fBtn, bw / 2, bh / 2, cDark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                else
                    draw.RoundedBox(S(8), 0, 0, bw, bh, bHov and cLine2 or cLine)
                    draw.RoundedBox(S(8), 1, 1, bw - 2, bh - 2, bHov and cBg2 or cBg)
                    draw.SimpleText(sTexte, fBtn, bw / 2, bh / 2, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
            b.DoClick = fnClic
            return b
        end
        local x = LW + S(36)
        Bouton("Lire le patchnote", true, x, S(170), function() gui.OpenURL(tListe[1].Lien) end)
        Bouton("Passer", false, x + S(180), S(100), function() M:Fermer(true) end)

        if not SUI then return end

        -- colonne de droite : un bloc par version, dans une zone qui défile
        local wR = W - x - S(36)
        local vZone = vgui.Create(sTitre and "SUI.Scroll" or "DPanel", carte)
        vZone:SetPos(x, S(30))
        vZone:SetSize(wR + S(22), H - S(30) - S(84) - (sTitre and S(54) or 0))
        vZone.Paint = function() end

        local gx, gy = S(14), S(10)
        local cw, ch = math.floor((wR - gx) / 2), S(64)
        local tY, y = {}, 0
        local function Bloc(h, fnPeindre)
            local p = vgui.Create("DPanel", vZone)
            p:Dock(TOP)
            p:SetTall(h)
            p.Paint = function(s, w, hh)
                local bOk, sErr = pcall(fnPeindre, w, hh)
                if not bOk then
                    s.Paint = function() end
                    ErrorNoHalt("[SunsetMaj] " .. tostring(sErr) .. "\n")
                end
            end
            y = y + h
            return p
        end
        local function Cases(t, y1)
            for i, c in ipairs(t.Cases) do
                local cx = ((i - 1) % 2) * (cw + gx)
                local cy = y1 + math.floor((i - 1) / 2) * (ch + gy)
                draw.RoundedBox(S(6), cx, cy, cw, ch, cLine)
                draw.RoundedBox(S(6), cx + 1, cy + 1, cw - 2, ch - 2, cBg2)
                draw.RoundedBox(S(2), cx + S(10), cy + S(12), S(3), ch - S(24), cAcc)
                draw.SimpleText(c[2], fCase, cx + S(24), cy + S(10), cText)
                SUI.DrawLines(c.tLignes, fCaseTxt, cx + S(24), cy + S(29), cMuted, nil, 1.15)
            end
        end
        local function Lignes(s, sFont, iMax, fH)
            surface.SetFont(sFont)
            local _, iH = surface.GetTextSize("Ag")
            local t = SUI.Wrap(s, sFont, wR, iMax)
            return t, #t * math.Round(iH * fH)
        end

        local hCases = 3 * ch + 2 * gy
        local fRate, fVer = F("Bold", 25), F("Bold", 21)
        for i, t in ipairs(tListe) do
            for _, c in ipairs(t.Cases) do c.tLignes = SUI.Wrap(c[3], fCaseTxt, cw - S(34), 2) end
            local tAussi, hAussi = Lignes("Et aussi : " .. t.Aussi, fAide, 2, 1.35)
            if i == 1 then
                local tIntro, hIntro = Lignes(t.Intro, fIntro, 2, 1.3)
                local y1 = S(68) + hIntro + S(18)
                tY[1] = 0
                Bloc(y1 + hCases + S(14) + hAussi, function()
                    draw.RoundedBox(S(4), 0, S(4), S(8), S(8), cAcc)
                    draw.SimpleText(SUI.Upper("Nouvelle mise à jour"), fKick, S(18), S(2), cAcc)
                    draw.SimpleText("Sunset EasyRP passe en V" .. t.Num, fTitre, 0, S(22), cText)
                    SUI.DrawLines(tIntro, fIntro, 0, S(68), cSoft, nil, 1.3)
                    Cases(t, y1)
                    SUI.DrawLines(tAussi, fAide, 0, y1 + hCases + S(14), cMuted, nil, 1.35)
                end)
            else
                if i == 2 then
                    tY[2] = y + S(38)
                    Bloc(S(86), function()
                        draw.SimpleText(sTitre, fRate, 0, S(52), cAcc2)
                        local iT = SUI.TextSize(sTitre, fRate)
                        surface.SetDrawColor(cLine2)
                        surface.DrawRect(iT + S(14), S(68), wR - iT - S(14), 1)
                    end)
                else
                    tY[i] = y
                end
                local y1 = S(48)
                local p = Bloc(y1 + hCases + S(11) + hAussi + S(6), function()
                    draw.SimpleText("V" .. t.Num, fVer, 0, S(16), cText)
                    local iT = SUI.TextSize("V" .. t.Num, fVer)
                    draw.SimpleText(t.Date, fAide, iT + S(12), S(24), cMuted)
                    Cases(t, y1)
                    SUI.DrawLines(tAussi, fAide, 0, y1 + hCases + S(11), cMuted, nil, 1.35)
                end)
                local b = vgui.Create("DButton", p)
                b:SetText("")
                b:SetSize(S(120), S(26))
                b:SetPos(wR - S(120), S(16))
                b.Paint = function(s, bw, bh)
                    draw.SimpleText("Tout le détail", fAide, bw, bh / 2, s:IsHovered() and cText or cAcc2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
                b.DoClick = function() gui.OpenURL(t.Lien) end
            end
        end
        if not sTitre then return end

        -- aller à une version : boutons de gauche et bandeau « Ce que tu as raté »
        local vBar = vZone:GetVBar()
        local iVise, fVise = 0, 0
        local function Aller(i)
            iVise, fVise, iIci = i, RealTime() + 0.6, i
            vBar:AnimateTo(tY[i], 0.4)
        end
        local hZone = vZone:GetTall()
        carte.Think = function()
            if RealTime() < fVise then iIci = iVise return end
            local yS = vBar:GetScroll()
            local n = 1
            for i = 2, #tListe do if yS + hZone * 0.4 >= tY[i] then n = i end end
            if yS + hZone >= y - 4 then n = #tListe end
            iIci = n
        end

        local xP = S(28)
        for i, t in ipairs(tListe) do
            local b = vgui.Create("DButton", carte)
            b:SetText("")
            b:SetPos(xP, H - S(58))
            b:SetSize(S(62), S(30))
            b.Paint = function(s, bw, bh)
                local bOn = iIci == i
                draw.RoundedBox(S(8), 0, 0, bw, bh, bOn and cAcc or (s:IsHovered() and cLine2 or cLine))
                draw.SimpleText("V" .. t.Num, fCase, bw / 2, bh / 2, bOn and cDark or cSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function() Aller(i) end
            xP = xP + S(70)
        end

        local cSaut, cSautH = Color(42, 27, 24), Color(62, 36, 28)
        local sSaut = Liste(tListe)
        local b = vgui.Create("DButton", carte)
        b:SetText("")
        b:SetPos(x, H - S(84) - S(46))
        b:SetSize(wR, S(40))
        b.Paint = function(s, bw, bh)
            draw.RoundedBox(S(8), 0, 0, bw, bh, s:IsHovered() and cSautH or cSaut)
            local bBas = iIci > 1
            local sT = bBas and ("Revenir à la V" .. tListe[1].Num) or sTitre
            draw.SimpleText(sT, fCase, S(16), bh / 2, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if not bBas then draw.SimpleText(sSaut, fCase, S(16) + SUI.TextSize(sT, fCase) + S(8), bh / 2, cSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
            draw.SimpleText(bBas and "↑" or "↓", fCase, bw - S(16), bh / 2, cAcc2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() Aller(iIci > 1 and 1 or 2) end
    end

    -- -----------------------------------------------------------------------
    -- Déclenchement : une fois par connexion, après le choix du personnage
    -- -----------------------------------------------------------------------
    local function CharId()
        local lp = LocalPlayer()
        if not IsValid(lp) then return 0 end
        return lp:GetNWInt("SCC:CharId", 0)
    end

    -- Fichier rechargé (lua refresh) alors que le joueur joue déjà : rien.
    if M.Etat == nil then
        M.Etat = (CharId() > 0) and "fait" or "attente"
    end

    timer.Create("SunsetMaj:Attente", 1, 0, function()
        if M.Etat ~= "attente" then timer.Remove("SunsetMaj:Attente") return end
        if CharId() <= 0 then return end
        if SCC and IsValid(SCC.vMainMenu) then return end -- menu perso encore ouvert
        if SPL and SPL.IsInMenu and IsValid(SPL.MainMenu) then return end

        M.Etat = "fait"
        timer.Remove("SunsetMaj:Attente")
        if cookie.GetString(COOKIE, "") == M.Version then return end
        timer.Simple(2, function() ProtectedCall(function() M:Ouvrir() end) end)
    end)

    concommand.Add("sunset_maj", function() M:Ouvrir() end)
    concommand.Add("sunset_maj_oublier", function(_, _, tArgs)
        if tonumber(tArgs and tArgs[1]) then
            cookie.Set(COOKIE, tArgs[1])
            MsgN("[Sunset] Dernière mise à jour vue : V" .. tArgs[1] .. ". Tape sunset_maj pour voir le rattrapage.")
            return
        end
        cookie.Delete(COOKIE)
        MsgN("[Sunset] « Passer » oublié : le pop-up de mise à jour reviendra à la prochaine connexion.")
    end)
end
]=])
A("addons/opti_sunset_characterscreator/lua/","sunset_characterscreator/sh_config.lua",[=[
SCC = SCC or {}
SCC.Config = SCC.Config or {}

-- Name of this server
SCC.Config.ServerName = "Sunset EasyRP"

-- Logo affiché en haut à gauche du menu (même logo que le playerload).
-- Si l'image ne charge pas, le nom du serveur est affiché à la place.
SCC.Config.LogoURL = "https://i.imgur.com/iSbIve0.png"

-- Max char for the firstname
SCC.Config.MaxCharFirstName = 10

-- Max char for the lastname
SCC.Config.MaxCharLastName = 10

-- Mots interdits communs au PRÉNOM et au NOM DE FAMILLE.
-- Détection insensible à la casse et même en plein milieu d'un mot
-- (ex : "bitexx" est bloqué par "bite").
-- Beaucoup d'entrées sont des RACINES : "encul" bloque encule/enculé/enculer,
-- "salop" bloque salope/salopard/saloperie, "merd" bloque merde/merdeux/merdique,
-- "fuck" bloque fuck/fucker/motherfucker, etc. (couvre aussi les accents).
-- /!\ C'est une recherche par fragment : évitez les fragments trop courts
-- qui se retrouvent dans de vrais prénoms. Exemples volontairement EXCLUS :
--   "nique" -> bloquerait Monique / Dominique / Véronique
--   "con"   -> bloquerait Connor / Conan
--   "nig"   -> bloquerait Nigel
-- Quelques entrées peuvent toucher de rares noms de famille (ex : "cretin",
-- "pedo" -> Pedone) : à retirer si un de vos joueurs est concerné.
SCC.Config.DisableWords = {
    -- Vulgarités / insultes (FR)
    "bite", "pute", "putain", "putasse", "pouffiasse", "salop", "salaud",
    "connard", "conard", "connasse", "conasse", "couillon", "couille", "ducon",
    "encul", "enfoire", "foutre", "branl", "trouduc", "merd", "batard",
    "chiotte", "raclure", "ordure", "grognasse", "morpion", "boloss", "cassos",
    "abruti", "cretin", "debile", "attarde", "mongol", "triso", "fdp", "ntm",
    "tagueule",
    -- Anatomie / sexe explicite
    "chatte", "zboub", "zgeg", "zgueg", "teub", "teuch", "penis", "vagin",
    "nichon", "nibard", "burnes", "fellat", "masturb", "sodom", "ejacul",
    "orgasme", "suceur", "suceuse", "sexe", "violeur", "violer", "pedo",
    "pedophil", "pedocriminel", "porn",
    -- Slurs LGBT
    "pedale", "tafiole", "tarlou", "fiotte", "gouine",
    -- Vulgarités / insultes (EN)
    "fuck", "shit", "bitch", "bastard", "cunt", "asshole", "jackass", "dumbass",
    "douchebag", "whore", "slut", "skank", "faggot", "wanker", "dickhead",
    "pussy", "prick", "twat", "bollocks", "retard", "rapist",
    -- Racisme / haine / nazisme
    "adolf", "hitler", "fuhrer", "nazi", "gestapo", "swastika", "kkk",
    "mussolini", "goebbels", "himmler", "stalin", "petain", "daesh",
    "terroriste", "negro", "negre", "nigger", "nigga", "macaque", "raton",
    "bamboula", "chinetoque", "bougnoul", "youpin", "bicot", "feuj", "facho",
    "fascist",
}

-- Mots interdits SPÉCIFIQUES au prénom (s'ajoutent à DisableWords ci-dessus)
SCC.Config.DisableWordsFirstName = {
    "jeancule",
}

-- Mots interdits SPÉCIFIQUES au nom de famille (s'ajoutent à DisableWords)
SCC.Config.DisableWordsLastName = {
}

-- Jobs who the model is set
SCC.Config.JobsSetModel = {
    ["Citoyen"] = true
}

-- Ranks who have access to the character 3
SCC.Config.RanksAccessCharThree = {
    
    ["superadmin"] = true,
    ["viplegendary"] = true,
    ["vipdiamond"] = true,
    ["vipor"] = true,

}

-- Enable/Disable the logs on the server
SCC.Config.EnableServerLogs = true

-- Distance to see the 3D2D of the NPC
SCC.Config.DistanceNPC3D2D = 500 ^ 2

-- List of the models available for the characters
SCC.Config.ModelsAvailable = {

    "models/player/Group01/Female_01.mdl",
    "models/player/Group01/Female_02.mdl",
    "models/player/Group01/Female_03.mdl",
    "models/player/Group01/Female_04.mdl",
    "models/player/Group01/Female_06.mdl",
    "models/player/group01/male_01.mdl",
    "models/player/Group01/Male_02.mdl",
    "models/player/Group01/male_03.mdl",
    "models/player/Group01/Male_04.mdl",
    "models/player/Group01/Male_05.mdl",
    "models/player/Group01/Male_06.mdl",
    "models/player/Group01/Male_07.mdl",
    "models/player/Group01/Male_08.mdl",
    "models/player/Group01/Male_09.mdl"

}

-- ============================================================
-- VALIDATION DES NOMS (partagé client + serveur, source unique)
-- ============================================================

-- Caractères autorisés dans un nom : lettres (accents compris), tiret et
-- apostrophe pour les noms composés (Jean-Pierre, D'Artagnan). Tout le reste
-- (espaces, chiffres, ponctuation, symboles, emojis) est refusé.
function SCC:IsNameCharsValid(sName)

    if not isstring(sName) then return false end

    -- Espace / tabulation / retour à la ligne interdits
    if string.find(sName, "%s") then return false end
    -- Chiffres interdits
    if string.find(sName, "%d") then return false end
    -- Caractères de contrôle interdits
    if string.find(sName, "%c") then return false end
    -- Ponctuation / symboles interdits, SAUF le tiret et l'apostrophe.
    -- (les octets accentués UTF-8 ne sont pas de la ponctuation en locale C,
    --  donc é/à/ç... passent sans souci)
    if string.find(string.gsub(sName, "[%-']", ""), "%p") then return false end
    -- Doit contenir au moins une vraie lettre (ASCII a-z ou octet accentué),
    -- sinon un nom comme "--" ou "''" passerait
    if not string.find(sName, "%a") and not string.find(sName, "[\128-\255]") then
        return false
    end

    return true

end

-- Renvoie true si le nom contient un mot interdit (DisableWords + liste
-- spécifique optionnelle). Recherche insensible à la casse et "plain"
-- (4e arg = true) pour empêcher toute injection de pattern Lua via le nom.
function SCC:ContainsBlockedWord(sName, tExtra)

    if not isstring(sName) then return true end

    local sLower = string.lower(sName)

    local function scan(tList)
        if not istable(tList) then return false end
        for _, sWord in ipairs(tList) do
            if isstring(sWord) and sWord ~= ""
                and string.find(sLower, string.lower(sWord), 1, true) then
                return true
            end
        end
        return false
    end

    if scan(SCC.Config.DisableWords) then return true end
    if scan(tExtra) then return true end

    return false

end
]=])
A("addons/opti_sunset_characterscreator/lua/","sunset_characterscreator/shared/sh_meta.lua",[=[
local PLAYER = FindMetaTable("Player")

-- Get the current player character
function PLAYER:GetCurrentChar()
    return self:GetNWInt("SCC:CharId", 0)
end]=])
A("addons/opti_sunset_echapmenu/lua/","sunset_echapmenu/client/cl_functions.lua",[=[
-- Open the echap menu
function SEchap:Open()

	self:Close(true)

	-- L'animation d'ouverture (fade + pop) est jouée par le JS du DHTML
	-- (ou par le SUI.Menu en version Lua, cf. cl_interface_lua.lua)
	self.vFrame = self:Create()

end

-- Close the echap menu (anim JS puis suppression du panel)
function SEchap:Close(bForce)

	local vFrame = self.vFrame
	if not IsValid(vFrame) then return end

	if bForce then
		return vFrame:Remove()
	end

	-- Version Lua (clients 32 bits) : fondu du SUI.Menu puis suppression
	if vFrame.bSunsetLua then
		return vFrame:Close()
	end

	if vFrame.bClosing then return end
	vFrame.bClosing = true

	-- L'avatar est un panel Lua dessiné AU-DESSUS du HTML : il ne suit pas le
	-- fondu JS, on le retire donc dès le début de la fermeture pour qu'il ne
	-- reste pas affiché seul pendant/après la disparition du menu.
	if IsValid(vFrame.vAvatarPanel) then
		vFrame.vAvatarPanel:Remove()
	end

	if IsValid(vFrame.vHTML) then
		vFrame.vHTML:QueueJavascript("window.SEchapClose && SEchapClose();")
	end

	timer.Simple(0.25, function()
		if IsValid(vFrame) then vFrame:Remove() end
	end)

end

-- Activate the echap menu
function SEchap:Activate()

	-- Version Lua (clients 32 bits) : Échap ferme d'abord le menu Lua du
	-- dessus (F4, boutique, confirmation AFK... ou ce menu lui-même, inscrit
	-- dans SunsetUI.tOpen) au lieu d'empiler le menu Échap par-dessus.
	if SunsetUI and SunsetUI.UseLua() then

		if SunsetUI.CloseTop() then return end

		-- Menu HTML encore ouvert (convar changée en cours de partie)
		if IsValid(self.vFrame) and not self.vFrame.bSunsetLua and not self.vFrame.bClosing then
			return self:Close()
		end

		return self:Open()

	end

	if IsValid(self.vFrame) then
		self:Close()
	else
		self:Open()
	end

end
]=])
A("addons/opti_sunset_echapmenu/lua/","sunset_echapmenu/client/cl_hooks.lua",[=[
-- Detect when the player want to open the menu
hook.Add("OnPauseMenuShow", "SEchap:OnPauseMenuShow", function()
    SEchap:Activate()
    return false
end)]=])
A("addons/opti_sunset_echapmenu/lua/","sunset_echapmenu/client/cl_interface.lua",[=[
--[[
    Sunset - Menu Échap (UI DHTML)

    Menu centré au milieu de l'écran, dans le style du menu F4
    (opti_sunset_f4menu) : profil du joueur, boutons d'action et boîte à
    suggestions. Tout le visuel est rendu en HTML/CSS/JS dans un panel DHTML
    plein écran (transparent), le menu lui-même est une carte centrée.

    Communication:
      - Lua -> JS : payload JSON injecté dans le HTML à l'ouverture
      - JS -> Lua : interface "gmod" (DHTML:AddFunction)

    L'avatar Steam reste un AvatarImage Lua superposé au HTML, le JS envoie le
    rectangle (getBoundingClientRect) où le placer.
]]

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav"
}

-- ============================================================================
-- PAYLOAD Lua -> JS
-- ============================================================================

-- Type visuel d'un bouton de la config (le JS choisit icône + style)
local function GetButtonKind(sText)
    sText = sText or ""
    if sText == "DISCORD" then return "discord" end
    if sText == "BOUTIQUE WEB" then return "web" end
    if sText == "BOUTIQUE INGAME" then return "ingame" end
    if sText == "PARAMETRES" then return "settings" end
    if sText:find("AFK") then return "afk" end
    if sText == "MENU PRINCIPAL" then return "main" end
    if sText == "RETOUR" then return "back" end
    return "default"
end

local function BuildPayload()

    -- Boutons dans l'ordre de la config (i = index d'origine pour retrouver le
    -- bon fcCallback au clic). Le JS rend le bouton "afk" en pleine largeur.
    local tButtons = {}
    for i, t in ipairs(SEchap.Config.Buttons) do
        tButtons[#tButtons + 1] = { i = i, text = t.sText, kind = GetButtonKind(t.sText) }
    end

    return {
        buttons = tButtons,
        -- Logo serveur récupéré du menu F4 (SF4.Config.LogoImgur) ; fallback sur
        -- le logo local si l'addon F4 n'est pas chargé.
        logo = (SF4 and SF4.Config and SF4.Config.LogoImgur) or SEchap.Config.Logo,
        minChars = SEchap.Config.MinChars or 10,
        player = {
            name = LocalPlayer():Nick(),
            steamid = LocalPlayer():SteamID(),
            money = (DarkRP and Sunset:FormatMoney(LocalPlayer():getDarkRPVar("money") or 0)) or "$0"
        },
        -- Encart de vote Top Serveurs (cl_network.lua)
        vote = SEchap:VoteInfos()
    }

end

-- Même payload pour la version Lua (cl_interface_lua.lua)
SEchap.BuildPayload = BuildPayload

-- ============================================================================
-- TEMPLATE HTML (menu centré)
-- ============================================================================

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Press+Start+2P&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#0a0d1c; --bg1:#0f1326; --bg2:#151a33;
    --card:rgba(255,255,255,.035); --card2:rgba(255,255,255,.07);
    --stroke:rgba(255,255,255,.08); --stroke2:rgba(255,255,255,.16);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b;
    --blurple:#5865f2;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 60, 100vw / 100))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.9));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}

/* ---------- Carte centrée ---------- */
#window{position:absolute;left:50%;top:50%;width:44rem;transform:translate(-50%,-50%);display:flex;flex-direction:column;border-radius:1.3rem;overflow:hidden;background:linear-gradient(165deg,#161c3a 0%,#0e1126 55%,#140f24 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:26rem;height:26rem;left:-10rem;top:-12rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}
#window:after{content:'';position:absolute;width:28rem;height:28rem;right:-12rem;bottom:-14rem;background:radial-gradient(circle,rgba(120,80,255,.13),transparent 65%);pointer-events:none}

body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #window{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}

/* ---------- Header / bannière ---------- */
#head{position:relative;display:flex;align-items:center;gap:.9rem;padding:1.2rem 1.3rem;border-bottom:1px solid var(--stroke);z-index:1}
/* Comme le F4 : le PNG du logo est carré avec de grandes marges transparentes
   haut/bas -> conteneur au ratio du contenu réel (~3.2:1), object-fit:cover
   coupe le vide. Pas de fond ni bordure. */
#head .logo{width:9.5rem;height:3rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;overflow:hidden}
#head .logo img{width:100%;height:100%;object-fit:cover}
/* Fallback si le logo ne charge pas : tuile dégradé + icône soleil */
#head .logo.noimg{width:3rem;height:3rem;border-radius:.85rem;background:var(--grad);box-shadow:0 .4rem 1.2rem rgba(255,99,79,.4)}
#head .logo svg{display:none;width:1.6rem;height:1.6rem;color:#fff}
#head .logo.noimg svg{display:block}
#head .logo.noimg img{display:none}
#head .ht{flex:1;min-width:0}
#head .ht h1{font-size:1.2rem;font-weight:800;letter-spacing:.01em}
#head .ht p{font-size:.78rem;color:var(--muted);font-weight:500}
.iconBtn{width:2.4rem;height:2.4rem;border-radius:.65rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:all .15s ease;flex-shrink:0}
.iconBtn svg{width:1rem;height:1rem}
.iconBtn:hover{color:#fff;border-color:var(--stroke2)}
#closeBtn:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}

/* ---------- Profil ---------- */
#profile{display:flex;align-items:center;gap:1rem;padding:1.1rem 1.3rem;position:relative;z-index:1}
/* L'avatar Lua est superposé sur #avatarSlot (statique) ; l'anneau tourne derrière */
#avatarWrap{position:relative;width:4.4rem;height:4.4rem;flex-shrink:0}
#avatarRing{position:absolute;left:0;top:0;right:0;bottom:0;border-radius:50%;background:conic-gradient(from 0deg,#ffb155,#ff7a48,#ff4d6d,#ffb155);animation:spin 6s linear infinite}
@keyframes spin{to{transform:rotate(360deg)}}
#avatarSlot{position:absolute;left:.22rem;top:.22rem;right:.22rem;bottom:.22rem;border-radius:50%;background:#0c0f20}
#pInfo{flex:1;min-width:0}
#pName{font-size:1.1rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#pSteam{font-size:.72rem;color:var(--muted2);font-weight:600;margin-top:.1rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#pMoney{display:flex;align-items:center;gap:.5rem;padding:.55rem 1rem;border-radius:2rem;background:rgba(46,230,168,.1);border:1px solid rgba(46,230,168,.25);color:var(--green);font-weight:800;font-size:.95rem;flex-shrink:0;white-space:nowrap}
#pMoney svg{width:1rem;height:1rem}

/* ---------- Boutons ---------- */
.sep{font-size:.62rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2);padding:0 1.4rem;margin-bottom:.6rem}
#acts{display:grid;grid-template-columns:1fr 1fr;gap:.7rem;padding:0 1.3rem}
.act{display:flex;align-items:center;gap:.7rem;padding:.78rem .85rem;border-radius:.85rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:700;font-size:.86rem;cursor:pointer;transition:all .15s ease}
.act:hover{color:var(--txt);background:var(--card2);border-color:var(--stroke2);transform:translateY(-2px)}
.act:active{transform:scale(.98)}
.act .aIco{width:2.15rem;height:2.15rem;border-radius:.6rem;background:var(--card2);display:flex;align-items:center;justify-content:center;flex-shrink:0;transition:all .15s ease}
.act .aIco svg{width:1.1rem;height:1.1rem}
.act span{flex:1;min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
/* .tag est un <span>: il faut neutraliser le flex:1 hérité de ".act span" */
.act .tag{flex:0 0 auto;font-size:.6rem;font-weight:800;padding:.18rem .45rem;border-radius:.4rem;letter-spacing:.04em}
/* Bouton AFK "hero" : pleine largeur en haut, plus grand et centré */
.act.hero{grid-column:1/-1;justify-content:center;gap:.85rem;padding:1.05rem;font-size:1.05rem;font-weight:800;color:var(--txt);letter-spacing:.04em;margin-bottom:.15rem}
.act.hero .aIco{width:2.5rem;height:2.5rem;border-radius:.7rem}
.act.hero .aIco svg{width:1.3rem;height:1.3rem}
.act.hero span{flex:0 0 auto;overflow:visible}

.act.web .aIco{color:var(--gold)} .act.web .tag{background:linear-gradient(135deg,#ffd34b,#ff9d2b);color:#3a2300}
.act.web:hover{border-color:rgba(255,194,75,.5);box-shadow:0 .4rem 1.4rem rgba(255,194,75,.2)}
.act.web:hover .aIco{background:rgba(255,194,75,.16)}
.act.ingame .aIco{color:var(--green)} .act.ingame .tag{background:rgba(46,230,168,.18);color:var(--green)}
.act.ingame:hover{border-color:rgba(46,230,168,.5);box-shadow:0 .4rem 1.4rem rgba(46,230,168,.18)}
.act.ingame:hover .aIco{background:rgba(46,230,168,.16)}
.act.discord .aIco{color:var(--blurple)}
.act.discord:hover{background:var(--blurple);border-color:var(--blurple);color:#fff;box-shadow:0 .4rem 1.4rem rgba(88,101,242,.35)}
.act.discord:hover .aIco{background:rgba(255,255,255,.15);color:#fff}
.act.afk{position:relative;border-color:transparent;background:linear-gradient(#11142b,#11142b) padding-box,linear-gradient(110deg,#ff4d6d,#ffb155,#2ee6a8,#5865f2,#ff4d6d) border-box;background-size:auto,300% 100%;animation:rainbow 5s linear infinite}
@keyframes rainbow{to{background-position:0 0,300% 0}}
.act.afk .aIco{color:var(--acc1);background:rgba(255,177,85,.12)}
.act.afk:hover{box-shadow:0 .5rem 1.6rem rgba(255,122,72,.28)}
.act.main:hover .aIco{background:rgba(255,122,72,.14);color:var(--acc1)}

/* ---------- Suggestion ---------- */
#composer{display:flex;align-items:center;gap:.8rem;padding:1.1rem 1.3rem 1.3rem;margin-top:.3rem}
#composer .cIco{width:2.6rem;height:2.6rem;border-radius:.7rem;background:var(--grad);display:flex;align-items:center;justify-content:center;flex-shrink:0;box-shadow:0 .3rem .9rem rgba(255,99,79,.3)}
#composer .cIco svg{width:1.2rem;height:1.2rem;color:#fff}
#sugWrap{flex:1;min-width:0;display:flex;align-items:center;gap:.6rem;background:var(--card);border:1px solid var(--stroke);border-radius:.75rem;padding:.7rem .9rem;transition:border-color .15s}
#sugWrap:focus-within{border-color:var(--acc2)}
#sug{flex:1;min-width:0;background:transparent;border:none;outline:none;color:var(--txt);font-family:inherit;font-size:.88rem;font-weight:600;-webkit-user-select:text;user-select:text}
#sug::placeholder{color:var(--muted2)}
#sugCnt{font-size:.66rem;font-weight:800;color:var(--muted2);flex-shrink:0}
#sugCnt.ok{color:var(--green)}
#sugSend{display:flex;align-items:center;gap:.5rem;padding:.75rem 1.2rem;border-radius:.75rem;border:none;font-weight:800;font-size:.85rem;cursor:pointer;transition:all .15s ease;background:var(--card2);color:var(--muted2);flex-shrink:0}
#sugSend svg{width:.95rem;height:.95rem}
#sugSend.on{background:var(--grad);color:#fff;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35)}
#sugSend.on:hover{filter:brightness(1.12)}
#sugSend.on:active{transform:scale(.97)}

/* ---------- Vote Top Serveurs ---------- */
#vote{display:flex;align-items:center;gap:.8rem;padding:.95rem 1.3rem 1.05rem;border-top:1px solid var(--stroke);background:rgba(255,194,75,.045);position:relative;z-index:1}
#vote .vIco{width:2.6rem;height:2.6rem;border-radius:.7rem;background:rgba(255,194,75,.14);color:var(--gold);display:flex;align-items:center;justify-content:center;flex-shrink:0}
#vote .vIco svg{width:1.25rem;height:1.25rem}
#vote .vTxt{flex:1;min-width:0}
#vTitre{font-size:.92rem;font-weight:800}
#vSous{font-size:.74rem;font-weight:600;color:var(--muted);margin-top:.1rem}
#vSous b{color:var(--green);font-weight:800}
#vBtn{display:flex;align-items:center;justify-content:center;min-width:8.6rem;padding:.75rem 1.2rem;border-radius:.75rem;border:none;font-weight:800;font-size:.85rem;cursor:pointer;transition:all .15s ease;background:linear-gradient(135deg,#ffd34b,#ff9d2b);color:#3a2300;flex-shrink:0}
#vBtn:hover{filter:brightness(1.1)}
#vBtn:active{transform:scale(.97)}
#vChrono{display:none;align-items:center;justify-content:center;gap:.5rem;min-width:8.6rem;padding:.7rem 1rem;border-radius:.75rem;background:var(--card2);border:1px solid var(--stroke);font-weight:800;font-size:.95rem;font-variant-numeric:tabular-nums;flex-shrink:0}
#vChrono svg{width:1rem;height:1rem;color:var(--gold)}
#vote.attente #vBtn{background:var(--card2);color:var(--txt)}
#vote.fait{background:rgba(46,230,168,.04)}
#vote.fait .vIco{background:rgba(46,230,168,.14);color:var(--green)}
#vote.fait #vBtn{display:none}
#vote.fait #vChrono{display:flex}

/* ---------- Accroche AFK (flèche + texte pixel rétro doré) ---------- */
/* Placé hors du #window (qui a overflow:hidden) et positionné par le JS à
   droite du menu, aligné verticalement sur le bouton ZONE AFK. */
/* top/left posés par le JS ; la pointe de la flèche est alignée sur le bouton.
   La flèche est calée au bord GAUCHE du bloc et le texte est décalé vers la
   droite : rien ne déborde à gauche de la pointe (donc jamais sur le menu).
   Le nudge ne joue que sur X (va-et-vient vers le bouton). */
#callout{position:absolute;display:flex;flex-direction:column;align-items:flex-start;gap:.4rem;opacity:0;pointer-events:none;z-index:30;transition:opacity .5s ease}
#callout.show{opacity:1;animation:coNudge 1.15s ease-in-out infinite}
body.closing #callout{opacity:0;animation:none;transition:opacity .18s ease}
@keyframes coNudge{0%,100%{transform:translateX(0)}50%{transform:translateX(-13px)}}
.coText{font-family:'Press Start 2P','Courier New',monospace;font-size:.66rem;line-height:1.85;text-align:center;white-space:nowrap;margin-left:5.5rem;color:#ffd76a;text-shadow:0 .14rem 0 #6b3d00,.1rem .1rem 0 #b9741a,0 0 .7rem rgba(255,194,75,.55)}
.coArrow{color:#ffd055;filter:drop-shadow(0 .15rem .35rem rgba(255,170,40,.5))}
.coArrow svg{width:7.5rem;height:auto;display:block}

/* ---------- Toast ---------- */
#toast{position:absolute;bottom:1.2rem;left:50%;transform:translateX(-50%) translateY(1rem);opacity:0;transition:all .25s ease;background:rgba(18,22,46,.97);border:1px solid var(--stroke2);padding:.7rem 1.3rem;border-radius:.7rem;font-size:.85rem;font-weight:700;z-index:50;pointer-events:none;white-space:nowrap;box-shadow:0 .6rem 2rem rgba(0,0,0,.5)}
#toast.show{opacity:1;transform:translateX(-50%) translateY(0)}
</style>
</head>
<body>
<div id="dim"></div>
<div id="window">
    <header id="head">
        <div class="logo"><span id="brandIco"></span></div>
        <div class="ht"><h1>Menu Échap</h1><p id="headSub"></p></div>
        <button class="iconBtn" id="closeBtn"></button>
    </header>
    <section id="profile">
        <div id="avatarWrap"><div id="avatarRing"></div><div id="avatarSlot"></div></div>
        <div id="pInfo"><div id="pName"></div><div id="pSteam"></div></div>
        <div id="pMoney"><span id="moneyIco"></span><span id="pMoneyVal"></span></div>
    </section>
    <div class="sep">Raccourcis</div>
    <nav id="acts"></nav>
    <footer id="composer">
        <div class="cIco" id="sugIco"></div>
        <div id="sugWrap">
            <input id="sug" placeholder="Une idée pour améliorer le serveur ?">
            <span id="sugCnt"></span>
        </div>
        <button id="sugSend"></button>
    </footer>
    <section id="vote">
        <div class="vIco" id="vIco"></div>
        <div class="vTxt"><div id="vTitre"></div><div id="vSous"></div></div>
        <button id="vBtn"></button>
        <div id="vChrono"><span id="vHorloge"></span><span id="vTemps"></span></div>
    </section>
    <div id="toast"></div>
</div>
<div id="callout">
    <div class="coText">Argent et Suncoins<br>à gagner<br>gratuitement !</div>
    <div class="coArrow"><svg viewBox="0 0 120 60" fill="none" stroke="currentColor" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"><path d="M112 8 C 104 38, 70 52, 14 30"/><path d="M14 30 L 29 49"/><path d="M14 30 L 38 26"/></svg></div>
</div>
<script>
var DATA = __PAYLOAD__;

/* ---------- Icones (style feather, stroke) ---------- */
var ICONS = {
    sun:'<circle cx="12" cy="12" r="4"/><line x1="12" y1="2" x2="12" y2="4"/><line x1="12" y1="20" x2="12" y2="22"/><line x1="4.93" y1="4.93" x2="6.34" y2="6.34"/><line x1="17.66" y1="17.66" x2="19.07" y2="19.07"/><line x1="2" y1="12" x2="4" y2="12"/><line x1="20" y1="12" x2="22" y2="12"/><line x1="4.93" y1="19.07" x2="6.34" y2="17.66"/><line x1="17.66" y1="6.34" x2="19.07" y2="4.93"/>',
    msg:'<path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"/>',
    crown:'<path d="M2 18h20l-2-11-5 4-3-7-3 7-5-4z"/><line x1="5" y1="21" x2="19" y2="21"/>',
    cart:'<circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>',
    gear:'<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/>',
    moon:'<path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/>',
    home:'<path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/>',
    back:'<line x1="19" y1="12" x2="5" y2="12"/><polyline points="12 19 5 12 12 5"/>',
    x:'<line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/>',
    wallet:'<rect x="1" y="4" width="22" height="16" rx="2"/><line x1="1" y1="10" x2="23" y2="10"/>',
    send:'<line x1="22" y1="2" x2="11" y2="13"/><polygon points="22 2 15 22 11 13 2 9 22 2"/>',
    bulb:'<path d="M9 18h6"/><path d="M10 22h4"/><path d="M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.4 1 2.3h6c0-.9.4-1.8 1-2.3A7 7 0 0 0 12 2z"/>',
    star:'<polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/>',
    check:'<polyline points="20 6 9 17 4 12"/>',
    clock:'<circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>',
    zap:'<polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/>'
};
function I(n){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+(ICONS[n]||ICONS.zap)+'</svg>';}

var KINDMETA = {
    discord: {icon:'msg'},
    web:     {icon:'crown', tag:'WEB'},
    ingame:  {icon:'cart',  tag:'F1'},
    afk:     {icon:'moon'},
    main:    {icon:'home'},
    default: {icon:'zap'}
};

var state = {closing:false};

/* ---------- Helpers ---------- */
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function snd(){try{gmod.PlaySound('click');}catch(e){}}
var toastTimer;
function toast(msg){
    var t=document.getElementById('toast');
    t.textContent=msg;t.classList.add('show');
    clearTimeout(toastTimer);
    toastTimer=setTimeout(function(){t.classList.remove('show');},1800);
}

/* ---------- Rendu ---------- */
function renderProfile(){
    var p=DATA.player||{};
    document.getElementById('pName').textContent=p.name||'';
    document.getElementById('pSteam').textContent=p.steamid||'';
    document.getElementById('pMoneyVal').textContent=p.money||'$0';
}
function renderActs(){
    var nav=document.getElementById('acts');nav.innerHTML='';
    (DATA.buttons||[]).forEach(function(b){
        var m=KINDMETA[b.kind]||KINDMETA['default'];
        var el=document.createElement('div');
        // Le bouton AFK est rendu en "hero" pleine largeur tout en haut
        el.className='act '+b.kind+(b.kind==='afk'?' hero':'');
        el.innerHTML='<div class="aIco">'+I(m.icon)+'</div><span>'+esc(b.text)+'</span>'+(m.tag?'<span class="tag">'+m.tag+'</span>':'');
        el.onclick=function(){snd();try{gmod.ButtonAction(b.i);}catch(e){}};
        el.onmouseenter=function(){try{gmod.PlaySound('hover');}catch(e){}};
        nav.appendChild(el);
    });
}

/* ---------- Suggestion ---------- */
function bindComposer(){
    var inp=document.getElementById('sug');
    var btn=document.getElementById('sugSend');
    var cnt=document.getElementById('sugCnt');
    function refresh(){
        var len=inp.value.trim().length;
        var min=DATA.minChars||10;
        var ok=len>=min;
        btn.classList.toggle('on',ok);
        cnt.classList.toggle('ok',ok);
        cnt.textContent=len+' / '+min;
    }
    function doSend(){
        var txt=inp.value.trim();
        if(txt.length<(DATA.minChars||10)){
            toast('Votre suggestion doit contenir au moins '+(DATA.minChars||10)+' caractères.');
            return;
        }
        try{gmod.Suggest(txt);}catch(e){}
        inp.value='';refresh();
        toast('Suggestion envoyée, merci !');
    }
    inp.addEventListener('input',refresh);
    inp.addEventListener('keydown',function(e){
        if(e.keyCode===13){e.preventDefault();doSend();}
    });
    btn.onclick=function(){snd();doSend();};
    refresh();
}

/* ---------- Vote Top Serveurs ---------- */
/* etat : 1 = peut voter, 2 = en train de voter, 3 = déjà voté (chrono de 2 h).
   Le Lua rappelle SEchapVote(...) dès que le serveur a vérifié le vote. */
var vote={etat:1,gain:'',fin:0}, voteTimer;
function chrono(s){
    var h=Math.floor(s/3600),m=Math.floor(s%3600/60),x=s%60;
    function z(n){return (n<10?'0':'')+n;}
    return h+':'+z(m)+':'+z(x);
}
function renderVote(){
    var reste=Math.max(0,Math.ceil((vote.fin-Date.now())/1000));
    if(vote.etat===3&&reste<=0)vote.etat=1;
    var b=document.getElementById('vote'),e=vote.etat;
    b.className=e===3?'fait':(e===2?'attente':'');
    document.getElementById('vIco').innerHTML=I(e===3?'check':'star');
    document.getElementById('vTitre').textContent=e===3?'Merci pour ton vote !':(e===2?'Vote en cours...':'Vote pour le serveur');
    document.getElementById('vSous').innerHTML=e===3?'Prochain vote et <b>'+esc(vote.gain)+'</b> dans':
        (e===2?'Laisse le numéro déjà rempli, puis valide. L\'argent arrive tout seul.':'Gagne <b>'+esc(vote.gain)+'</b> en jeu à chaque vote, toutes les 2 h');
    document.getElementById('vBtn').textContent=e===2?'Rouvrir la page':'Voter';
    document.getElementById('vTemps').textContent=chrono(reste);
    clearInterval(voteTimer);
    if(e===3)voteTimer=setInterval(function(){
        var r=Math.max(0,Math.ceil((vote.fin-Date.now())/1000));
        document.getElementById('vTemps').textContent=chrono(r);
        if(r<=0)renderVote();
    },500);
}
window.SEchapVote=function(d){
    vote={etat:d.etat||1,gain:d.gain||'',fin:Date.now()+(d.reste||0)*1000};
    renderVote();
};

/* ---------- Avatar (panel Lua superposé) ---------- */
function placeAvatar(){
    var slot=document.getElementById('avatarSlot');
    var r=slot.getBoundingClientRect();
    try{gmod.PlaceAvatar(r.left,r.top,r.width,r.height);}catch(e){}
}

/* ---------- Accroche AFK ---------- */
/* Positionne le callout à droite du menu : la POINTE de la flèche est alignée
   sur le bord droit du menu (donc pointe vers le bouton ZONE AFK) et centrée
   verticalement sur lui. offsetLeft/offsetTop ignorent le transform (nudge),
   donc les mesures restent stables même pendant l'animation. */
function placeCallout(){
    var co=document.getElementById('callout');
    var btn=document.querySelector('.act.afk');
    var win=document.getElementById('window');
    if(!co||!btn||!win)return;
    var arrow=co.querySelector('.coArrow');
    var br=btn.getBoundingClientRect();
    var wr=win.getBoundingClientRect();
    // Position de la flèche DANS le callout (indépendante du transform)
    var arrowLeft=arrow.offsetLeft;
    var arrowMidY=arrow.offsetTop+arrow.offsetHeight/2;
    // Bord gauche de la flèche ~2px à droite du menu -> sa pointe vise le bouton
    co.style.left=(wr.right - arrowLeft + 2)+'px';
    // Flèche centrée verticalement sur le bouton ZONE AFK
    co.style.top=(br.top + br.height/2 - arrowMidY)+'px';
    co.classList.add('show');
}

/* ---------- Fermeture ---------- */
function requestClose(){
    if(state.closing)return;
    state.closing=true;
    document.body.classList.add('closing');
    // Prévenir le Lua TOUT DE SUITE (pas après l'anim) : l'avatar est un panel
    // Lua au-dessus du HTML, il doit être retiré dès le début du fondu sinon
    // il reste affiché seul quelques instants après la fermeture du menu.
    // Le Lua laisse 0.25s à l'animation JS avant de supprimer le panel.
    try{gmod.CloseMenu();}catch(e){}
}
window.SEchapClose=function(){
    if(state.closing)return;
    state.closing=true;
    document.body.classList.add('closing');
};

/* ---------- Init ---------- */
function init(){
    document.getElementById('brandIco').innerHTML=I('sun');
    document.getElementById('headSub').textContent=(DATA.player&&DATA.player.name)?('Bienvenue, '+DATA.player.name):'Accès rapide';
    var lg=document.querySelector('#head .logo');
    if(DATA.logo){
        var lim=document.createElement('img');
        lim.src=DATA.logo;
        lim.onerror=function(){lg.className='logo noimg';};
        lg.insertBefore(lim,lg.firstChild);
    }else{
        lg.className='logo noimg';
    }
    document.getElementById('moneyIco').innerHTML=I('wallet');
    document.getElementById('sugIco').innerHTML=I('bulb');
    document.getElementById('sugSend').innerHTML=I('send')+'<span>Envoyer</span>';
    document.getElementById('closeBtn').innerHTML=I('x');
    document.getElementById('closeBtn').onclick=function(){snd();requestClose();};
    document.getElementById('dim').onclick=requestClose;
    document.addEventListener('keydown',function(e){
        if(e.keyCode===27){e.preventDefault();requestClose();}
    });
    renderProfile();
    renderActs();
    bindComposer();
    document.getElementById('vHorloge').innerHTML=I('clock');
    document.getElementById('vBtn').onclick=function(){snd();try{gmod.Voter();}catch(e){}};
    window.SEchapVote(DATA.vote||{});
    // L'avatar Lua et l'accroche sont placés une fois l'anim d'ouverture finie
    setTimeout(placeAvatar,380);
    setTimeout(placeCallout,400);
    // Signale au Lua que la page est prête pour récupérer le focus clavier
    try{gmod.Ready();}catch(e){}
}
init();
</script>
</body>
</html>]==]

-- ============================================================================
-- MENU (Lua)
-- ============================================================================

function SEchap:Create()

    -- Clients 32 bits (ou sunset_ui_lua 1) : menu en Lua pur, sans Chromium
    -- (cl_interface_lua.lua). Le HTML ci-dessus reste la version 64 bits.
    if SunsetUI and SunsetUI.UseLua() and self.CreateLua then
        self:VoteDemander()
        return self:CreateLua()
    end

    self:VoteDemander()

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint(w, h) end

    -- Fermeture Échap garantie quel que soit le panel qui a le focus:
    -- input.IsKeyDown lit l'état brut du clavier (indépendant du focus VGUI).
    -- On attend d'abord le relâchement de la touche qui vient d'ouvrir le menu.
    vFrame.bEscArmed = false
    function vFrame:Think()
        if input.IsKeyDown(KEY_ESCAPE) then
            if self.bEscArmed then
                self.bEscArmed = false
                SEchap:Close()
            end
        else
            self.bEscArmed = true
        end
    end

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    -- Sans ça, le clavier reste capté par le DPanel parent (MakePopup) et
    -- le champ de suggestion ne reçoit jamais la frappe
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML

    -- Bridge JS -> Lua (les callbacks peuvent arriver après fermeture: tout est guardé)
    vHTML:AddFunction("gmod", "CloseMenu", function()
        SEchap:Close()
    end)

    vHTML:AddFunction("gmod", "ButtonAction", function(iIndex)

        local tButton = SEchap.Config.Buttons[math.Round(tonumber(iIndex) or 0)]
        if not tButton or not isfunction(tButton.fcCallback) then return end

        local bOk, sError = pcall(tButton.fcCallback)
        if not bOk then
            print("[SEchap] Button error:", sError)
        end

    end)

    vHTML:AddFunction("gmod", "Suggest", function(sText)

        if not isstring(sText) or #sText < (SEchap.Config.MinChars or 10) then return end
        if #sText > 500 then sText = sText:sub(1, 500) end

        net.Start("SEchap:SuggestPlayer")
            net.WriteString(sText)
        net.SendToServer()

    end)

    vHTML:AddFunction("gmod", "Voter", function()
        SEchap:VoteOuvrir()
    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- Avatar Steam circulaire: AvatarImage superposé au HTML, positionné par le JS
    vHTML:AddFunction("gmod", "PlaceAvatar", function(x, y, w, h)
        SEchap:ShowAvatar(x, y, w, h)
    end)

    -- Appelé par le JS quand la page est prête: on (re)donne le focus clavier
    -- au CEF maintenant qu'il est chargé, pour que la saisie fonctionne
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)

    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    local sJson = util.TableToJSON(BuildPayload()) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML lui-même: c'est le fix connu pour que la frappe
    -- clavier atteigne réellement le CEF (RequestFocus seul ne suffit pas
    -- toujours, le focus reste sinon sur le panel Lua parent)
    vHTML:MakePopup()

    return vFrame

end

-- ============================================================================
-- AVATAR (panel Lua superposé au HTML)
-- ============================================================================

-- SUNSET PERF 22/12/2026 : sommets calculés à part, une fois par taille (avant : ~100 tables par image)
local function CirclePoly(x, y, radius, seg)

    local tCir = {}
    table.insert(tCir, { x = x, y = y, u = 0.5, v = 0.5 })
    for i = 0, seg do
        local a = math.rad((i / seg) * -360)
        table.insert(tCir, { x = x + math.sin(a) * radius, y = y + math.cos(a) * radius, u = math.sin(a) / 2 + 0.5, v = math.cos(a) / 2 + 0.5 })
    end
    return tCir

end

function SEchap:ShowAvatar(x, y, w, h)

    local vFrame = self.vFrame
    if not IsValid(vFrame) then return end

    if IsValid(vFrame.vAvatarPanel) then
        vFrame.vAvatarPanel:Remove()
    end

    x, y = math.Round(tonumber(x) or 0), math.Round(tonumber(y) or 0)
    w, h = math.Round(tonumber(w) or 0), math.Round(tonumber(h) or 0)
    if w <= 0 or h <= 0 then return end

    -- Enfant du DHTML (qui est un popup): un enfant se dessine au-dessus de
    -- son parent, sinon l'avatar serait caché derrière le HTML.
    local vParent = IsValid(vFrame.vHTML) and vFrame.vHTML or vFrame
    local vPanel = vgui.Create("DPanel", vParent)
    vPanel:SetPos(x, y)
    vPanel:SetSize(w, h)
    vPanel:SetMouseInputEnabled(false)

    local vAvatar = vgui.Create("AvatarImage", vPanel)
    vAvatar:SetSize(w, h)
    vAvatar:SetPos(0, 0)
    vAvatar:SetPlayer(LocalPlayer(), 184)
    vAvatar:SetPaintedManually(true)

    local iPolyW, iPolyH, tMask, tDotBorder, tDot
    function vPanel:Paint(pw, ph)

        if iPolyW ~= pw or iPolyH ~= ph then
            iPolyW, iPolyH = pw, ph
            local iRadius = math.min(pw, ph) / 2
            local iDotX, iDotY = pw - iRadius * 0.32, ph - iRadius * 0.32
            tMask = CirclePoly(pw / 2, ph / 2, iRadius - 1, 48)
            tDotBorder = CirclePoly(iDotX, iDotY, 7, 24)
            tDot = CirclePoly(iDotX, iDotY, 4.5, 24)
        end

        -- Masque circulaire (stencil) pour l'avatar carré
        render.ClearStencil()
        render.SetStencilEnable(true)
        render.SetStencilWriteMask(1)
        render.SetStencilTestMask(1)
        render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
        render.SetStencilPassOperation(STENCILOPERATION_ZERO)
        render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
        render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
        render.SetStencilReferenceValue(1)

        draw.NoTexture()
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawPoly(tMask)

        render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
        render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
        vAvatar:PaintManual()

        render.SetStencilEnable(false)

        -- Point de statut (en ligne) en bas à droite
        draw.NoTexture()
        surface.SetDrawColor(14, 17, 38, 255)
        surface.DrawPoly(tDotBorder)
        surface.SetDrawColor(46, 230, 168, 255)
        surface.DrawPoly(tDot)

    end

    vFrame.vAvatarPanel = vPanel

end
]=])
A("addons/opti_sunset_echapmenu/lua/","sunset_echapmenu/client/cl_interface_lua.lua",[=[
--[[
    Sunset - Menu Échap (version Lua pure, clients 32 bits)

    Même menu que cl_interface.lua (DHTML), dessiné en VGUI + surface avec le
    kit SunsetUI (opti_lib_sunsetlibrary/client/cl_sui.lua) : en 32 bits,
    chaque DHTML lance un Chromium qui fait déborder la mémoire du jeu.

    Routage : SEchap:Create() bascule ici quand SunsetUI.UseLua() est vrai.
    Données : SEchap.BuildPayload() (le même payload que le HTML). Actions :
    mêmes callbacks de la config (pcall), même net "SEchap:SuggestPlayer".

    Le menu est un SUI.Menu (inscrit dans SunsetUI.tOpen) : Échap le ferme
    via SunsetUI.CloseTop() (cf. SEchap:Activate dans cl_functions.lua).

    Simplifications : pas de lueurs radiales dans la fenêtre, anneau de
    l'avatar en dégradé tournant (au lieu du conic-gradient), accroche AFK en
    texte + flèche droite (au lieu de la police pixel et de la flèche courbe).
]]

SEchap = SEchap or {}

local SUI = SunsetUI
local C = SUI and SUI.Col

local mOpaqueLeft   = Material("vgui/gradient-l") -- opaque à gauche -> transparent à droite
local mOpaqueRight  = Material("vgui/gradient-r") -- opaque à droite -> transparent à gauche
local mOpaqueTop    = Material("vgui/gradient-u") -- opaque en haut -> transparent en bas

-- Fond moyen de la fenêtre : les rgba() du CSS y sont pré-mélangées (opaques)
local function Blend(r, g, b, a)
    return Color(math.Round(18 + (r - 18) * a), math.Round(21 + (g - 21) * a), math.Round(44 + (b - 44) * a))
end

local cDim        = Color(6, 8, 18, 200)          -- radial rgba(10,13,28,.62) -> rgba(4,6,14,.9)
local cActBg      = Blend(255, 255, 255, 0.035)   -- --card
local cActBgH     = Blend(255, 255, 255, 0.07)    -- --card2
local cActLine    = Blend(255, 255, 255, 0.08)    -- --stroke
local cActLineH   = Blend(255, 255, 255, 0.16)    -- --stroke2
local cBlurple    = Color(88, 101, 242)           -- --blurple
local cGold       = Color(255, 194, 75)           -- --gold
local cGreen      = Color(46, 230, 168)           -- --green
local cGoldLine   = Blend(255, 194, 75, 0.5)
local cGoldSoft   = Blend(255, 194, 75, 0.16)
local cGreenLine  = Blend(46, 230, 168, 0.5)
local cGreenSoft  = Blend(46, 230, 168, 0.16)
local cMainSoft   = Blend(255, 122, 72, 0.14)
local cDiscordIco = Color(113, 124, 244)          -- rgba(255,255,255,.15) sur #5865f2
local cAfkInner   = Color(17, 20, 43)             -- #11142b
local cAfkIco     = Color(46, 39, 48)             -- rgba(255,177,85,.12) sur #11142b
local cTagGoldA   = Color(255, 211, 75)           -- #ffd34b
local cTagGoldB   = Color(255, 157, 43)           -- #ff9d2b
local cTagGoldTxt = Color(58, 35, 0)              -- #3a2300
local cTagGreen   = Color(30, 66, 74)             -- rgba(46,230,168,.18) sur le bouton
local cMoneyBg    = Blend(46, 230, 168, 0.1)
local cMoneyLine  = Blend(46, 230, 168, 0.25)
local cSlot       = Color(12, 15, 32)             -- #0c0f20
local cDotRing    = Color(14, 17, 38)
local cCallout    = Color(255, 215, 106)          -- #ffd76a
local cCalloutSh1 = Color(107, 61, 0)             -- #6b3d00
local cCalloutSh2 = Color(185, 116, 26)           -- #b9741a
local cArrow      = Color(255, 208, 85)           -- #ffd055

-- Contour arc-en-ciel animé du bouton ZONE AFK (le dernier = le premier)
local tRainbow = {
    Color(255, 77, 109), Color(255, 177, 85), Color(46, 230, 168), Color(88, 101, 242), Color(255, 77, 109),
}

-- Icône + étiquette par type de bouton (KINDMETA du JS)
local tKinds = {
    discord = { sIcon = "msg" },
    web     = { sIcon = "crown", sTag = "WEB" },
    ingame  = { sIcon = "cart",  sTag = "F1" },
    afk     = { sIcon = "moon" },
    main    = { sIcon = "home" },
    default = { sIcon = "zap" },
}

-- ============================================================================
-- HELPERS DE DESSIN (aucune allocation par image)
-- ============================================================================

local function StencilBegin()
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
end

local function StencilApply()
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
end

local function StencilEnd()
    render.SetStencilEnable(false)
    render.ClearStencil()
end

-- Dégradé horizontal plein (cLeft -> cRight), à utiliser sous stencil
local function HGrad(x, y, w, h, cLeft, cRight)
    surface.SetDrawColor(cLeft)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mOpaqueRight)
    surface.SetDrawColor(cRight)
    surface.DrawTexturedRect(x, y, w, h)
end

-- Boîte arrondie au dégradé d'accent (orange -> corail -> rose)
local function AccentBox(r, x, y, w, h)
    StencilBegin()
    draw.RoundedBox(r, x, y, w, h, color_white)
    StencilApply()
    surface.SetDrawColor(C.Acc2)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mOpaqueLeft)
    surface.SetDrawColor(C.Acc1)
    surface.DrawTexturedRect(x, y, w, h)
    surface.SetMaterial(mOpaqueRight)
    surface.SetDrawColor(C.Acc3)
    surface.DrawTexturedRect(x, y, w, h)
    StencilEnd()
end

-- Fond de fenêtre (liseré + dégradé vertical), équivalent de SUI.DrawWindow
local function PaintWindow(r, w, h)
    draw.RoundedBox(r, 0, 0, w, h, C.StrokeO)
    StencilBegin()
    draw.RoundedBox(math.max(r - 1, 0), 1, 1, w - 2, h - 2, color_white)
    StencilApply()
    surface.SetDrawColor(C.WinBot)
    surface.DrawRect(1, 1, w - 2, h - 2)
    surface.SetMaterial(mOpaqueTop)
    surface.SetDrawColor(C.WinTop)
    surface.DrawTexturedRect(1, 1, w - 2, h - 2)
    StencilEnd()
end

-- Anneau de l'avatar (conic-gradient tournant du CSS) : dégradé linéaire
-- orange -> corail -> rose qui tourne, découpé en disque par le stencil
local function DrawRing(cx, cy, iRadius, fAngle)
    do return end -- halos/lueurs retires (empilement de boites = bandes visibles en jeu)
    StencilBegin()
    SUI.Disc(cx, cy, iRadius, color_white)
    StencilApply()
    local iSize = iRadius * 2
    surface.SetDrawColor(C.Acc2)
    surface.DrawRect(cx - iRadius, cy - iRadius, iSize, iSize)
    local iRot = math.ceil(iSize * 1.42)
    surface.SetMaterial(mOpaqueLeft)
    surface.SetDrawColor(C.Acc1)
    surface.DrawTexturedRectRotated(cx, cy, iRot, iRot, fAngle)
    surface.SetMaterial(mOpaqueRight)
    surface.SetDrawColor(C.Acc3)
    surface.DrawTexturedRectRotated(cx, cy, iRot, iRot, fAngle)
    StencilEnd()
end

-- Lettres espacées (letter-spacing du CSS) : positions calculées une fois
local function BuildSpaced(sText, sFont, iSpacing)
    surface.SetFont(sFont)
    local t = { sFont = sFont }
    local x = 0
    for _, iCode in utf8.codes(sText) do
        local sChar = utf8.char(iCode)
        t[#t + 1] = { sChar, x }
        x = x + surface.GetTextSize(sChar) + iSpacing
    end
    t.iWide = math.max(0, x - iSpacing)
    return t
end

local function DrawSpaced(t, x, y, cColor, iAlignY)
    local sFont = t.sFont
    for i = 1, #t do
        local tL = t[i]
        draw.SimpleText(tL[1], sFont, x + tL[2], y, cColor, TEXT_ALIGN_LEFT, iAlignY or TEXT_ALIGN_TOP)
    end
end

-- ============================================================================
-- ACTIONS (mêmes codes que le pont JS -> Lua du HTML)
-- ============================================================================

-- gmod.ButtonAction : callback du bouton de la config, protégé
local function ButtonAction(iIndex)
    local tButton = SEchap.Config.Buttons[math.Round(tonumber(iIndex) or 0)]
    if not tButton or not isfunction(tButton.fcCallback) then return end

    local bOk, sError = pcall(tButton.fcCallback)
    if not bOk then
        print("[SEchap] Button error:", sError)
    end
end

-- gmod.Suggest : envoi de la suggestion au serveur
local function SendSuggest(sText)
    if not isstring(sText) or #sText < (SEchap.Config.MinChars or 10) then return end
    if #sText > 500 then sText = sText:sub(1, 500) end

    net.Start("SEchap:SuggestPlayer")
        net.WriteString(sText)
    net.SendToServer()
end

-- ============================================================================
-- BOUTON DE RACCOURCI ("SEchap.LuaAct")
-- ============================================================================

local ACT = {}

function ACT:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.fHover = 0
    self.cTmpBg = Color(0, 0, 0)
    self.cTmpLine = Color(0, 0, 0)
    self.cTmpTxt = Color(0, 0, 0)
    self.cTmpTile = Color(0, 0, 0)
    self.cTmpIco = Color(0, 0, 0)
end

-- tBtn = entrée du payload { i, text, kind }
function ACT:Setup(tBtn, tF)
    local R = SUI.R
    self.tBtn = tBtn
    self.sKind = tKinds[tBtn.kind] and tBtn.kind or "default"
    self.tMeta = tKinds[self.sKind]
    self.bHero = self.sKind == "afk"     -- ZONE AFK : pleine largeur, centré
    self.sLabel = tostring(tBtn.text or "")
    self.sFont = self.bHero and tF.hero or tF.act
    self.sFontTag = tF.tag

    self.iLift = math.max(2, R(0.1))     -- translateY(-2px) au survol
    self.iRadius = R(0.85)
    self.iPadX = R(0.85)
    self.iTile = self.bHero and R(2.5) or R(2.15)
    self.iTileR = self.bHero and R(0.7) or R(0.6)
    self.iGlyph = self.bHero and R(1.3) or R(1.1)
    self.iGap = self.bHero and R(0.85) or R(0.7)
    self.iLabelW = SUI.TextSize(self.sLabel, self.sFont)

    if self.tMeta.sTag then
        local tw, th = SUI.TextSize(self.tMeta.sTag, tF.tag)
        self.iTagW = tw + R(0.45) * 2
        self.iTagH = th + R(0.18) * 2
        self.iTagR = R(0.4)
    end
end

function ACT:PerformLayout(w, h)
    -- texte tronqué une seule fois (largeur fixe)
    if self.bHero then
        self.sShown = self.sLabel
        return
    end
    local iMax = w - self.iPadX * 2 - self.iTile - self.iGap
    if self.iTagW then iMax = iMax - self.iTagW - self.iGap end
    self.sShown = SUI.Ellipsis(self.sLabel, self.sFont, iMax)
end

function ACT:OnCursorEntered()
    SUI.Sound("hover")
end

-- Contour dégradé qui défile (background-size:300%, 2 cycles en 5 s)
function ACT:PaintRainbow(r, y, w, h)
    StencilBegin()
    draw.RoundedBox(r, 0, y, w, h, color_white)
    StencilApply()
    local fSeg = w * 0.75
    local fPeriod = fSeg * 4
    local x = -((RealTime() * w * 1.2) % fPeriod)
    local i = 1
    while x < w do
        if x + fSeg > 0 then
            surface.SetDrawColor(tRainbow[i])
            surface.DrawRect(x, y, fSeg + 1, h)
            surface.SetMaterial(mOpaqueRight)
            surface.SetDrawColor(tRainbow[i + 1])
            surface.DrawTexturedRect(x, y, fSeg + 1, h)
        end
        x = x + fSeg
        i = (i % 4) + 1
    end
    StencilEnd()
end

function ACT:Paint(w, h)
    self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
    local f = self.fHover
    local k = self.sKind
    local r = self.iRadius
    local y = math.Round(self.iLift * (1 - f))
    local bh = h - self.iLift

    -- Fond, liseré et couleurs du contenu selon le type
    local cTxt, cTile, cIco
    if k == "afk" then
        self:PaintRainbow(r, y, w, bh)
        draw.RoundedBox(math.max(r - 1, 0), 1, y + 1, w - 2, bh - 2, cAfkInner)
        cTxt, cTile, cIco = C.Txt, cAfkIco, C.Acc1
    else
        local cBgTo, cLineTo = cActBgH, cActLineH
        if k == "discord" then
            cBgTo, cLineTo = cBlurple, cBlurple
        elseif k == "web" then
            cLineTo = cGoldLine
        elseif k == "ingame" then
            cLineTo = cGreenLine
        end
        SUI.BoxStroke(r, 0, y, w, bh, SUI.LerpColor(f, cActBg, cBgTo, self.cTmpBg), SUI.LerpColor(f, cActLine, cLineTo, self.cTmpLine))

        if k == "discord" then
            cTxt = SUI.LerpColor(f, C.Muted, C.White, self.cTmpTxt)
            cTile = SUI.LerpColor(f, cActBgH, cDiscordIco, self.cTmpTile)
            cIco = SUI.LerpColor(f, cBlurple, C.White, self.cTmpIco)
        else
            cTxt = SUI.LerpColor(f, C.Muted, C.Txt, self.cTmpTxt)
            if k == "web" then
                cTile, cIco = SUI.LerpColor(f, cActBgH, cGoldSoft, self.cTmpTile), cGold
            elseif k == "ingame" then
                cTile, cIco = SUI.LerpColor(f, cActBgH, cGreenSoft, self.cTmpTile), cGreen
            elseif k == "main" then
                cTile, cIco = SUI.LerpColor(f, cActBgH, cMainSoft, self.cTmpTile), SUI.LerpColor(f, C.Muted, C.Acc1, self.cTmpIco)
            else
                cTile, cIco = cActBgH, cTxt
            end
        end
    end

    -- Tuile icône + texte
    local iTile = self.iTile
    local cy = y + bh / 2
    local x = self.bHero and math.Round((w - iTile - self.iGap - self.iLabelW) / 2) or self.iPadX
    draw.RoundedBox(self.iTileR, x, cy - iTile / 2, iTile, iTile, cTile)
    SUI.DrawIconC(self.tMeta.sIcon, x + iTile / 2, cy, self.iGlyph, cIco)
    draw.SimpleText(self.sShown or self.sLabel, self.sFont, x + iTile + self.iGap, cy, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- Étiquette F1 / WEB à droite
    if self.iTagW then
        local tx = w - self.iPadX - self.iTagW
        local ty = math.Round(cy - self.iTagH / 2)
        if k == "web" then
            StencilBegin()
            draw.RoundedBox(self.iTagR, tx, ty, self.iTagW, self.iTagH, color_white)
            StencilApply()
            HGrad(tx, ty, self.iTagW, self.iTagH, cTagGoldA, cTagGoldB)
            StencilEnd()
            draw.SimpleText(self.tMeta.sTag, self.sFontTag, tx + self.iTagW / 2, cy, cTagGoldTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.RoundedBox(self.iTagR, tx, ty, self.iTagW, self.iTagH, cTagGreen)
            draw.SimpleText(self.tMeta.sTag, self.sFontTag, tx + self.iTagW / 2, cy, cGreen, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    return true
end

vgui.Register("SEchap.LuaAct", ACT, "DButton")

-- ============================================================================
-- VOTE TOP SERVEURS : bandeau en bas du menu (tuile, 2 lignes, bouton ou chrono)
-- Panneau à part : CreateLua est déjà près de la limite de 60 variables de Lua.
-- ============================================================================

local function AjouterVote(vWin, tF, iW, iY, iH)

    local R = SUI.R
    local iPad, iTile, iTileR, iGlyph = R(1.3), R(2.6), R(0.7), R(1.2)
    local iTY = R(1)
    local iCY = iTY + math.Round(iTile / 2)
    local iBtnR = R(0.75)
    local iBtnW = math.max(R(8.6), SUI.TextSize("Rouvrir la page", tF.send) + R(1.2) * 2)
    local iBtnX = iW - iPad - iBtnW
    local iTxtX = iPad + iTile + R(0.8)
    local iTxtMax = iBtnX - R(0.8) - iTxtX
    local iOffT, iOffB = R(0.1), R(0.14)

    local vVote = vWin:Add("DPanel")
    vVote:SetPos(0, iY)
    vVote:SetSize(iW, iH)
    vVote.iEtat = 0
    vVote.fSuite = 0
    vVote.sTemps = ""

    local vBtn = vVote:Add("DButton")
    vBtn:SetText("")
    vBtn:SetCursor("hand")
    vBtn:SetPos(iBtnX, iTY)
    vBtn:SetSize(iBtnW, iTile)
    vBtn.fHover = 0

    -- Etat relu 4 fois par seconde : le serveur peut répondre menu ouvert
    function vVote:Think()
        if RealTime() < self.fSuite then return end
        self.fSuite = RealTime() + 0.25

        local t = SEchap:VoteInfos()
        self.sTemps = ("%d:%02d:%02d"):format(math.floor(t.reste / 3600), math.floor(t.reste / 60) % 60, t.reste % 60)
        if t.etat == self.iEtat then return end
        self.iEtat = t.etat

        if t.etat == 3 then
            self.sTitre, self.tSous = "Merci pour ton vote !", { "Prochain vote et ", t.gain, " dans" }
        elseif t.etat == 2 then
            self.sTitre = "Vote en cours..."
            self.tSous = { SUI.Ellipsis("Laisse le numéro déjà rempli, puis valide. L'argent arrive tout seul.", tF.steam, iTxtMax) }
        else
            self.sTitre, self.tSous = "Vote pour le serveur", { "Gagne ", t.gain, " en jeu à chaque vote, toutes les 2 h" }
        end

        local x = iTxtX
        self.tX = {}
        for i, s in ipairs(self.tSous) do
            self.tX[i] = x
            x = x + SUI.TextSize(s, tF.steam)
        end
        vBtn:SetVisible(t.etat ~= 3)
    end
    vVote:Think()

    function vVote:Paint(w, h)
        local bFait = self.iEtat == 3
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(1, 0, w - 2, 1)
        draw.RoundedBox(iTileR, iPad, iTY, iTile, iTile, bFait and cGreenSoft or cGoldSoft)
        SUI.DrawIconC(bFait and "check" or "star", iPad + iTile / 2, iCY, iGlyph, bFait and cGreen or cGold)
        draw.SimpleText(self.sTitre, tF.act, iTxtX, iCY + iOffT, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        for i = 1, #self.tSous do
            draw.SimpleText(self.tSous[i], tF.steam, self.tX[i], iCY + iOffB, i == 2 and cGreen or C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        if bFait then
            SUI.BoxStroke(iBtnR, iBtnX, iTY, iBtnW, iTile, cActBgH, cActLine)
            SUI.DrawIconC("clock", iBtnX + iBtnW / 2 - R(2), iCY, R(1), cGold)
            draw.SimpleText(self.sTemps, tF.money, iBtnX + iBtnW / 2 + R(0.8), iCY, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return true
    end

    function vBtn:Paint(w, h)
        self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
        if vVote.iEtat == 2 then
            draw.RoundedBox(iBtnR, 0, 0, w, h, cActBgH)
            draw.SimpleText("Rouvrir la page", tF.send, w / 2, h / 2, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            StencilBegin()
            draw.RoundedBox(iBtnR, 0, 0, w, h, color_white)
            StencilApply()
            HGrad(0, 0, w, h, cTagGoldA, cTagGoldB)
            StencilEnd()
            draw.SimpleText("Voter", tF.send, w / 2, h / 2, cTagGoldTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        if self.fHover > 0 then draw.RoundedBox(iBtnR, 0, 0, w, h, SUI.Alpha(C.White, 28 * self.fHover)) end
        return true
    end

    function vBtn:DoClick()
        SUI.Sound("click")
        SEchap:VoteOuvrir()
    end

end

-- ============================================================================
-- MENU (Lua)
-- ============================================================================

function SEchap:CreateLua()

    local R = SUI.R
    local tData = self.BuildPayload()
    local tPlayer = tData.player or {}
    local iMin = tonumber(tData.minChars) or 10

    -- Polices (résolues une fois, jamais dans un Paint)
    local tF = {
        head    = SUI.Font("Bold", 1.2),
        headSub = SUI.Font("Medium", 0.78),
        name    = SUI.Font("Bold", 1.1),
        steam   = SUI.Font("SemiBold", 0.72),
        money   = SUI.Font("Bold", 0.95),
        sep     = SUI.Font("Bold", 0.62),      -- "RACCOURCIS", étiquettes F1 / WEB
        act     = SUI.Font("Bold", 0.86),
        hero    = SUI.Font("Bold", 1.05),
        count   = SUI.Font("Bold", 0.66),
        send    = SUI.Font("Bold", 0.85),
        callout = SUI.Font("Bold", 0.78),
    }
    tF.tag = tF.sep

    -- ------------------------------------------------------------------------
    -- Mise en page (rem du CSS d'origine)
    -- ------------------------------------------------------------------------
    local iW = math.min(R(44), ScrW() - R(1))
    local iPadX = R(1.3)
    local iInnerW = iW - iPadX * 2

    -- En-tête : logo 9.5 x 3rem (ou tuile soleil 3rem), titres, bouton X
    local iHeadH = R(1.2) * 2 + R(3)
    local iHeadMid = math.Round(iHeadH / 2)
    local sLogo = (isstring(tData.logo) and tData.logo ~= "") and tData.logo or nil
    local iLogoW, iLogoH = R(9.5), R(3)
    local iTile, iTileR, iTileGlyph = R(3), R(0.85), R(1.6)
    local iHeadTextX = iPadX + (sLogo and iLogoW or iTile) + R(0.9)
    local iCloseS = R(2.4)
    local iCloseX = iW - iPadX - iCloseS
    local iHeadOffT, iHeadOffB = R(0.18), R(0.1)

    local sHeadSub = (isstring(tPlayer.name) and tPlayer.name ~= "") and ("Bienvenue, " .. tPlayer.name) or "Accès rapide"
    sHeadSub = SUI.Ellipsis(sHeadSub, tF.headSub, iCloseX - R(0.9) - iHeadTextX)

    -- Profil : avatar 4.4rem dans son anneau, nom / SteamID, argent
    local iProfY = iHeadH + 1
    local iProfH = R(1.1) * 2 + R(4.4)
    local iProfCY = iProfY + math.Round(iProfH / 2)
    local iRing = R(4.4)
    local iRingCX = iPadX + math.Round(iRing / 2)
    local iSlot = iRing - R(0.22) * 2
    local iSlotX, iSlotY = iRingCX - math.Round(iSlot / 2), iProfCY - math.Round(iSlot / 2)
    local iDotX, iDotY = iSlotX + iSlot * 0.84, iSlotY + iSlot * 0.84
    local iDotR, iDotR2 = R(0.36), R(0.23)
    local iInfoX = iPadX + iRing + R(1)
    local iNameOff, iSteamOff = R(0.15), R(0.22)

    local sMoney = tostring(tPlayer.money or "$0")
    local iMoneyIco = R(1)
    local iMoneyPad = R(1)
    local iMoneyH = R(0.55) * 2 + R(0.95 * 1.26)
    local iMoneyR = math.floor(iMoneyH / 2)
    local iMoneyW = iMoneyPad * 2 + iMoneyIco + R(0.5) + SUI.TextSize(sMoney, tF.money)
    local iMoneyX = iW - iPadX - iMoneyW
    local iMoneyY = iProfCY - math.Round(iMoneyH / 2)
    local iMoneyTX = iMoneyX + iMoneyPad + iMoneyIco + R(0.5)

    local iInfoMaxW = iMoneyX - R(1) - iInfoX
    local sName = SUI.Ellipsis(tostring(tPlayer.name or ""), tF.name, iInfoMaxW)
    local sSteam = SUI.Ellipsis(tostring(tPlayer.steamid or ""), tF.steam, iInfoMaxW)

    -- Séparateur "RACCOURCIS" (majuscules espacées .16em)
    local iSepY = iProfY + iProfH
    local iSepH = R(0.62 * 1.26)
    local iSepX = R(1.4)
    local tSep = BuildSpaced(SUI.Upper("Raccourcis"), tF.sep, R(0.62 * 0.16))
    local iActsY = iSepY + iSepH + R(0.6)

    -- Grille : un bouton "afk" prend toute une rangée (grid-column:1/-1),
    -- les autres remplissent 2 colonnes dans l'ordre de la config
    local iGap = R(0.7)
    local iColW = math.floor((iInnerW - iGap) / 2)
    local iRowH = R(0.78) * 2 + R(2.15)
    local iHeroH = R(1.05) * 2 + R(2.5)
    local tPlace = {}
    local iCol, iY = 0, 0
    for _, tBtn in ipairs(tData.buttons or {}) do
        if tBtn.kind == "afk" then
            if iCol ~= 0 then
                iY = iY + iRowH + iGap
                iCol = 0
            end
            tPlace[#tPlace + 1] = { tBtn, 0, iY, iInnerW, iHeroH }
            iY = iY + iHeroH + R(0.15) + iGap
        else
            local iX = (iCol == 0) and 0 or (iColW + iGap)
            local iCW = (iCol == 0) and iColW or (iInnerW - iColW - iGap)
            tPlace[#tPlace + 1] = { tBtn, iX, iY, iCW, iRowH }
            iCol = iCol + 1
            if iCol == 2 then
                iCol = 0
                iY = iY + iRowH + iGap
            end
        end
    end
    if iCol ~= 0 then iY = iY + iRowH + iGap end
    local iActsH = math.max(0, iY - iGap)

    -- Suggestion : tuile ampoule, champ + compteur, bouton Envoyer
    local iCompY = iActsY + iActsH + R(0.3) + R(1.1)
    local iCompH = R(2.6)
    local iCompTile, iCompTileR, iCompGlyph = R(2.6), R(0.7), R(1.2)
    local iSendPad, iSendIco, iSendGap = R(1.2), R(0.95), R(0.5)
    local iSendW = iSendPad * 2 + iSendIco + iSendGap + SUI.TextSize("Envoyer", tF.send)
    local iSendR = R(0.75)
    local iEntryX = iPadX + iCompTile + R(0.8)
    local iEntryW = iW - iPadX - iSendW - R(0.8) - iEntryX

    -- Bandeau de vote tout en bas
    local iVoteY = iCompY + iCompH + R(1.3)
    local iVoteH = R(1) * 2 + R(2.6)

    local iWinH = iVoteY + iVoteH

    -- ------------------------------------------------------------------------
    -- Menu plein écran assombri + fenêtre centrée
    -- ------------------------------------------------------------------------
    local vMenu, vWin = SUI.CreateMenu({ w = 44, h = 30, cDim = cDim })
    vMenu.bSunsetLua = true
    vWin.iRadius = R(1.3)
    vWin:SetSize(iW, math.min(iWinH, ScrH() - R(1)))
    vWin:Center()

    -- Entrée en glissant vers le haut (popIn du CSS, sans mise à l'échelle)
    local iY0 = vWin:GetY()
    local iSlide = R(0.8)
    local fSlide = 1
    local fOpenAt = RealTime()
    vWin:SetY(iY0 + iSlide)

    function vMenu:OnThink()
        if fSlide > 0 then
            fSlide = SUI.Approach(fSlide, 0, 11)
            if IsValid(vWin) then vWin:SetY(iY0 + math.Round(iSlide * fSlide)) end
        end
    end

    -- Logo serveur ; tuile soleil si absent ou pas arrivé au bout de 1.5 s
    local fLogoFallbackAt = RealTime() + 1.5
    local mLogo
    if sLogo then
        mLogo = SUI.WebMaterial(sLogo, function(m) mLogo = m end)
    end

    function vWin:Paint(w, h)
        PaintWindow(self.iRadius, w, h)

        -- En-tête
        if mLogo then
            SUI.DrawMaterialCover(mLogo, iPadX, iHeadMid - iLogoH / 2, iLogoW, iLogoH)
        elseif not sLogo or RealTime() > fLogoFallbackAt then
            AccentBox(iTileR, iPadX, iHeadMid - iTile / 2, iTile, iTile)
            SUI.DrawIconC("sun", iPadX + iTile / 2, iHeadMid, iTileGlyph, C.White)
        end
        draw.SimpleText("Menu Échap", tF.head, iHeadTextX, iHeadMid + iHeadOffT, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sHeadSub, tF.headSub, iHeadTextX, iHeadMid + iHeadOffB, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(1, iHeadH, w - 2, 1)

        -- Profil : anneau qui tourne (6 s / tour), fond de l'avatar, infos
        DrawRing(iRingCX, iProfCY, iRing / 2, (RealTime() * 60) % 360)
        SUI.Disc(iRingCX, iProfCY, iSlot / 2, cSlot)
        draw.SimpleText(sName, tF.name, iInfoX, iProfCY + iNameOff, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sSteam, tF.steam, iInfoX, iProfCY + iSteamOff, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        SUI.BoxStroke(iMoneyR, iMoneyX, iMoneyY, iMoneyW, iMoneyH, cMoneyBg, cMoneyLine)
        SUI.DrawIcon("wallet", iMoneyX + iMoneyPad, iProfCY - iMoneyIco / 2, iMoneyIco, cGreen)
        draw.SimpleText(sMoney, tF.money, iMoneyTX, iProfCY, cGreen, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- Séparateur
        DrawSpaced(tSep, iSepX, iSepY + iSepH / 2, C.Muted2, TEXT_ALIGN_CENTER)

        -- Tuile ampoule de la suggestion
        AccentBox(iCompTileR, iPadX, iCompY, iCompTile, iCompTile)
        SUI.DrawIconC("bulb", iPadX + iCompTile / 2, iCompY + iCompTile / 2, iCompGlyph, C.White)
    end

    -- Point "en ligne" par-dessus l'avatar
    function vWin:PaintOver(w, h)
        SUI.Disc(iDotX, iDotY, iDotR, cDotRing)
        SUI.Disc(iDotX, iDotY, iDotR2, cGreen)
    end

    -- Bouton X
    local vClose = vWin:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetRadius(R(0.65))
    vClose:SetSize(iCloseS, iCloseS)
    vClose:SetPos(iCloseX, iHeadMid - math.Round(iCloseS / 2))
    function vClose:DoClick() SEchap:Close() end

    -- Avatar Steam rond (dans l'anneau)
    local vAvatar = vWin:Add("Sunset:CercleAvatar")
    vAvatar:SetPos(iSlotX, iSlotY)
    vAvatar:SetSize(iSlot, iSlot)
    vAvatar:SetMouseInputEnabled(false)
    vAvatar:SetPlayer(LocalPlayer(), 184)

    -- ------------------------------------------------------------------------
    -- Raccourcis
    -- ------------------------------------------------------------------------
    local tHero
    for _, tP in ipairs(tPlace) do
        local tBtn = tP[1]
        local vAct = vWin:Add("SEchap.LuaAct")
        vAct:Setup(tBtn, tF)
        -- la marge du haut laisse la place au décalage de survol (-2px)
        vAct:SetPos(iPadX + tP[2], iActsY + tP[3] - vAct.iLift)
        vAct:SetSize(tP[4], tP[5] + vAct.iLift)
        function vAct:DoClick()
            SUI.Sound("click")
            ButtonAction(tBtn.i)
        end
        if vAct.bHero and not tHero then
            tHero = { y = iActsY + tP[3], h = tP[5] }
        end
    end

    -- ------------------------------------------------------------------------
    -- Suggestion
    -- ------------------------------------------------------------------------
    local vEntry = vWin:Add("SUI.Entry")
    vEntry:SetPos(iEntryX, iCompY)
    vEntry:SetSize(iEntryW, iCompH)
    vEntry:SetFontSize(0.88)
    vEntry:SetPlaceholder("Une idée pour améliorer le serveur ?")
    local iCountW = SUI.TextSize("000 / " .. iMin, tF.count)
    vEntry:DockPadding(vEntry.iPadX, 0, vEntry.iPadX + iCountW + R(0.6), 0)
    vEntry.sCount = "0 / " .. iMin
    vEntry.bOk = false

    -- Compteur "n / MinChars" (vert une fois le minimum atteint)
    function vEntry:PaintOver(w, h)
        draw.SimpleText(self.sCount, tF.count, w - self.iPadX, h / 2, self.bOk and cGreen or C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local vSend = vWin:Add("DButton")
    vSend:SetText("")
    vSend:SetCursor("hand")
    vSend:SetPos(iW - iPadX - iSendW, iCompY)
    vSend:SetSize(iSendW, iCompH)
    vSend.fHover = 0
    vSend.bOn = false

    -- Gris tant que le minimum n'est pas atteint, dégradé ensuite (toujours
    -- cliquable : le clic trop tôt affiche le rappel, comme en HTML)
    function vSend:Paint(w, h)
        self.fHover = SUI.Approach(self.fHover, (self.bOn and self:IsHovered()) and 1 or 0, 14)
        local cTxt
        if self.bOn then
            AccentBox(iSendR, 0, 0, w, h)
            if self.fHover > 0 then draw.RoundedBox(iSendR, 0, 0, w, h, SUI.Alpha(C.White, 28 * self.fHover)) end
            cTxt = C.White
        else
            draw.RoundedBox(iSendR, 0, 0, w, h, cActBgH)
            cTxt = C.Muted2
        end
        SUI.DrawIcon("send", iSendPad, math.Round((h - iSendIco) / 2), iSendIco, cTxt)
        draw.SimpleText("Envoyer", tF.send, iSendPad + iSendIco + iSendGap, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end

    local function Refresh()
        local sTxt = string.Trim(vEntry:GetValue())
        local iLen = utf8.len(sTxt) or #sTxt
        vEntry.bOk = iLen >= iMin
        vEntry.sCount = iLen .. " / " .. iMin
        vSend.bOn = vEntry.bOk
    end

    local function DoSend()
        local sTxt = string.Trim(vEntry:GetValue())
        if (utf8.len(sTxt) or #sTxt) < iMin then
            SUI.Toast(vWin, "Votre suggestion doit contenir au moins " .. iMin .. " caractères.", 1.8)
            return
        end
        SendSuggest(sTxt)
        vEntry:SetValue("")
        Refresh()
        SUI.Toast(vWin, "Suggestion envoyée, merci !", 1.8)
    end

    function vEntry:OnChange() Refresh() end
    function vEntry:OnEnter()
        DoSend()
        if IsValid(self) then self:RequestFocus() end
    end
    function vSend:DoClick()
        SUI.Sound("click")
        DoSend()
    end

    -- ------------------------------------------------------------------------
    -- Accroche "Argent et Suncoins à gagner gratuitement !" à droite du menu,
    -- flèche pointée sur ZONE AFK, va-et-vient horizontal (coNudge 1.15 s)
    -- ------------------------------------------------------------------------
    if tHero then
        local tLines = { "Argent et Suncoins", "à gagner", "gratuitement !" }
        local iLineStep = R(0.78 * 1.6)
        local iTextW = 0
        for _, s in ipairs(tLines) do iTextW = math.max(iTextW, SUI.TextSize(s, tF.callout)) end

        local iArrow = R(3.2)
        local iNudge = R(0.7)
        local iSh = math.max(1, R(0.1))
        local iArrowX = vWin:GetX() + iW + R(0.3)                -- position de repos
        local iArrowCY = iY0 + tHero.y + math.Round(tHero.h / 2)
        local iTextCX = iArrowX + R(2.6) + math.Round(iTextW / 2)
        local iTextY = iArrowCY - R(1.1) - #tLines * iLineStep

        local iPanX = iArrowX - iNudge - R(0.2)
        local iPanY = iTextY - R(0.2)
        local iPanW = iTextCX + math.ceil(iTextW / 2) + R(0.4) - iPanX
        local iPanH = iArrowCY + math.ceil(iArrow / 2) + R(0.2) - iPanY

        -- seulement s'il y a la place à droite du menu
        if iPanX + iPanW <= ScrW() then
            local vCallout = vMenu:Add("DPanel")
            vCallout:SetPos(iPanX, iPanY)
            vCallout:SetSize(iPanW, iPanH)
            vCallout:SetMouseInputEnabled(false)

            -- coordonnées locales au panel
            local iAX, iACY = iArrowX - iPanX, iArrowCY - iPanY
            local iTCX, iTY = iTextCX - iPanX, iTextY - iPanY

            function vCallout:Paint(w, h)
                local fT = RealTime() - fOpenAt
                local fA = math.Clamp((fT - 0.4) / 0.5, 0, 1)
                if fA <= 0 then return end

                local dx = -iNudge * (0.5 - 0.5 * math.cos(fT / 1.15 * math.pi * 2))
                local cMain = SUI.Alpha(cCallout, 255 * fA)
                local cSh1 = SUI.Alpha(cCalloutSh1, 255 * fA)
                local cSh2 = SUI.Alpha(cCalloutSh2, 255 * fA)
                for i = 1, #tLines do
                    local ly = iTY + (i - 1) * iLineStep
                    local lx = iTCX + dx
                    draw.SimpleText(tLines[i], tF.callout, lx, ly + iSh * 2, cSh1, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    draw.SimpleText(tLines[i], tF.callout, lx + iSh, ly + iSh, cSh2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    draw.SimpleText(tLines[i], tF.callout, lx, ly, cMain, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                end
                SUI.DrawIcon("arrowl", iAX + dx, iACY - iArrow / 2, iArrow, SUI.Alpha(cArrow, 255 * fA))
            end
        end
    end

    Refresh()
    AjouterVote(vWin, tF, iW, iVoteY, iVoteH)

    return vMenu

end
]=])
A("addons/opti_sunset_echapmenu/lua/","sunset_echapmenu/client/cl_network.lua",[=[
-- Vote Top Serveurs : état reçu du serveur, affiché par l'encart en bas du menu
-- (cl_interface.lua en HTML, cl_interface_lua.lua en 32 bits).
-- iEtat : 1 = peut voter, 2 = en train de voter, 3 = déjà voté (chrono)
SEchap.tVoteEtat = SEchap.tVoteEtat or { iEtat = 1, fFin = 0 }

-- 40000 -> « 40 000 € »
function SEchap:VoteArgent()
	local s = tostring(math.floor(self.Config.Vote.iGain))
	s = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
	return string.Trim(s) .. " €"
end

-- Etat actuel et secondes restantes avant le prochain vote
function SEchap:VoteInfos()
	local t = self.tVoteEtat
	local iReste = math.max(0, math.ceil(t.fFin - RealTime()))
	local iEtat = t.iEtat
	if iEtat == 3 and iReste <= 0 then iEtat = 1 end
	return { etat = iEtat, reste = iReste, gain = self:VoteArgent() }
end

-- Menu ouvert : on demande l'état au serveur
function SEchap:VoteDemander(bVote)
	net.Start("SEchap:VoteDemande")
		net.WriteBool(bVote == true)
	net.SendToServer()
end

-- Clic sur « Voter » : page de vote avec le SteamID64 déjà rempli
function SEchap:VoteOuvrir()
	if self:VoteInfos().etat == 3 then return end
	gui.OpenURL(self.Config.Vote.sUrl .. "?pseudo=" .. LocalPlayer():SteamID64())
	self:VoteDemander(true)
end

net.Receive("SEchap:Vote", function()
	local t = SEchap.tVoteEtat
	t.iEtat = net.ReadUInt(2)
	t.fFin = RealTime() + net.ReadUInt(13)

	-- La version Lua relit VoteInfos() toute seule, le HTML doit être prévenu
	local vFrame = SEchap.vFrame
	if IsValid(vFrame) and IsValid(vFrame.vHTML) then
		vFrame.vHTML:QueueJavascript("window.SEchapVote && SEchapVote(" .. util.TableToJSON(SEchap:VoteInfos()) .. ");")
	end
end)
]=])
A("addons/opti_sunset_echapmenu/lua/","sunset_echapmenu/sh_config.lua",[=[
SEchap = SEchap or {}
SEchap.Config = SEchap.Config or {}

-- Time before a player can send a suggest
SEchap.Config.SuggestCooldown = 10 * 60

-- Minimun chars to send a suggest
SEchap.Config.MinChars = 10

-- Imgur link of the logo (aussi utilisé par la lib opti_lib_sunsetlibrary/cl_gtamenu)
SEchap.Config.Logo = "https://i.imgur.com/MFNeoVq.png"

-- Vote sur Top Serveurs (encart en bas du menu). La clé de l'API est côté serveur
-- seulement, dans server/sv_network.lua.
SEchap.Config.Vote = {
	iGain = 40000, -- argent du jeu versé par vote
	sUrl = "https://top-serveurs.net/garrys-mod/vote/sunset-easyrp",
}

-- Buttons configuration
-- L'ordre définit l'affichage : le bouton "ZONE AFK" (kind afk) est rendu en
-- pleine largeur tout en haut, les suivants forment la grille 2 colonnes.
SEchap.Config.Buttons = {

	{
		sText = "ZONE AFK",
		fcCallback = function()
			if CLIENT and sunsetAFK then
				sunsetAFK:GenerateConfirmMenu("Êtes-vous sûr de vouloir passer en mode AFK ?", "En passant en mode AFK, vous pourriez gagner des\nSuncoins boutique et de l'argent !", function()
					SEchap:Close()
					RunConsoleCommand("sunsetAFK_goAFK")
				end)
			end
		end
	},
	{
		sText = "BOUTIQUE INGAME",
		fcCallback = function()
			if CLIENT then
				SEchap:Close()
				-- Ouvre la boutique du script "ashop" (la vraie boutique F1) via sa
				-- concommand serveur, équivalent direct de l'appui sur la touche F1.
				RunConsoleCommand("ashop_menu")
			end
		end
	},
	{
		sText = "BOUTIQUE WEB",
		fcCallback = function()
			if CLIENT then
				gui.OpenURL("https://sunsetgames.fr/boutique-easyrp/")
			end
		end
	},
	{
		sText = "DISCORD",
		fcCallback = function()
			if CLIENT then
				gui.OpenURL("https://discord.gg/mPabjxarMP")
			end
		end
	},
	{
		sText = "MENU PRINCIPAL",
		fcCallback = function()
			if CLIENT then
				SEchap:Close()
				gui.ActivateGameUI()
			end
		end
	},

}

]=])
A("addons/opti_sunset_f1menu/lua/","sunset_f1menu/client/cl_functions.lua",[=[
SBuy.fcLastFunction = SBuy.fcLastFunction or notification.AddLegacy
notification.AddLegacy = function(sNotifyMessage, iNotifyType, iNotifyTime)

    -- Correction centralisée des notifs mal typées (cf. SBuy.Config.NotifyTypeRemap)
    if isstring(sNotifyMessage) and istable(SBuy.Config.NotifyTypeRemap) then
        for sPattern, iForcedType in pairs(SBuy.Config.NotifyTypeRemap) do
            if string.find(sNotifyMessage, sPattern, 1, true) then
                iNotifyType = iForcedType
                break
            end
        end
    end

    if not SBuy.Config.ListColorsTypes[iNotifyType] then return end
    local cNotifyColor = SBuy.Config.ListColorsTypes[iNotifyType]

    SBuy:Notify(sNotifyMessage, iNotifyTime, cNotifyColor, iNotifyType)

end

--[[
    Notifications « Épuré trait » (13/12/2026) : plus de carte.
    En haut à gauche, sous le rappel des touches : un petit trait de couleur
    debout (il se vide avec le temps restant) et le message, sans fond.
    Le texte a un fin contour sombre et l'ombre du HUD pour rester lisible
    sur la neige. Rien que des rectangles et du texte.
]]

-- Police du message. Mise en cache par le lib Sunset.
function SBuy:GetNotifyFonts()
    return Sunset:CreateFont("Bold", 22)
end

-- Coupe le message en lignes qui tiennent dans iMaxW (les retours à la ligne du message sont gardés)
local function notifyLines(sMessage, sFont, iMaxW)

    surface.SetFont(sFont)

    local tLines, iW = {}, 0
    for _, sPart in ipairs(string.Explode("\n", sMessage)) do

        local sLine = ""
        for sWord in string.gmatch(sPart, "%S+") do
            local sTry = sLine == "" and sWord or (sLine .. " " .. sWord)
            if sLine ~= "" and (surface.GetTextSize(sTry)) > iMaxW then
                tLines[#tLines + 1] = sLine
                sLine = sWord
            else
                sLine = sTry
            end
        end

        if sLine ~= "" then tLines[#tLines + 1] = sLine end

    end

    for _, sLine in ipairs(tLines) do
        iW = math.max(iW, (surface.GetTextSize(sLine)))
    end

    return tLines, iW

end

-- Send a notification to the LocalPlayer
function SBuy:Notify(sMessage, iTime, cColor, iType)

    if not isstring(sMessage) then return end

    iTime = tonumber(iTime) or 5
    if iTime <= 0 then iTime = 5 end
    cColor = cColor or color_white

    local sFont = SBuy:GetNotifyFonts()
    if not sFont then return end

    local iBarW   = math.max(3, math.Round(Sunset:RY(3)))
    local iTextX  = iBarW + math.Round(Sunset:RY(10))
    local iLineH  = draw.GetFontHeight(sFont)

    local tLines, iTextW = notifyLines(sMessage, sFont, Sunset:RX(SBuy.Config.NotifyWidth))
    if #tLines == 0 then return end

    local tNew = {
        ["sMessage"]    = sMessage,
        ["tLines"]      = tLines,
        ["sFont"]       = sFont,
        ["cColor"]      = cColor,
        ["iType"]       = iType,
        ["iEnd"]        = CurTime() + iTime,
        ["iDuration"]   = iTime,
        ["w"]           = iTextX + iTextW,
        ["h"]           = iLineH * #tLines,
        ["iLineH"]      = iLineH,
        ["iBarW"]       = iBarW,
        ["iTextX"]      = iTextX,
        ["iAnim"]       = 0,
        ["iY"]          = nil
    }

    table.insert(SBuy.Notifys, tNew)

end

-- Une passe de texte : toutes les lignes, à partir de (x, y)
local function notifyText(tNotify, x, y)
    for i = 1, #tNotify.tLines do
        surface.SetTextPos(x, y + (i - 1) * tNotify.iLineH)
        surface.DrawText(tNotify.tLines[i])
    end
end

-- Draw a single notification on the LocalPlayer Screen
-- a = facteur d'opacité 0..1 (arrivée / fondu géré par le hook)
function SBuy:DrawNotify(tNotify, x, y, a)

    if not tNotify.tLines then return end -- notif créée avant un lua refresh (ancien format)

    a = a or 1
    x, y = math.Round(x), math.Round(y)

    local cColor = tNotify.cColor
    local cText  = SBuy.Config.NotifyColors.cMessage
    local h      = tNotify.h

    -- Trait debout : la piste sombre, puis la couleur qui se vide par le haut
    local iBarW = tNotify.iBarW
    local iInset = math.Round(Sunset:RY(2))
    local iBarY = y + iInset
    local iBarH = h - iInset * 2
    local iFrac = math.Clamp((tNotify.iEnd - CurTime()) / tNotify.iDuration, 0, 1)
    local iFill = math.max(iBarW, math.Round(iBarH * iFrac))

    surface.SetDrawColor(0, 0, 0, 150 * a)
    surface.DrawRect(x, iBarY, iBarW, iBarH)
    surface.SetDrawColor(cColor.r, cColor.g, cColor.b, 255 * a)
    surface.DrawRect(x, iBarY + iBarH - iFill, iBarW, iFill)

    -- Message : contour fin (3 passes), ombre, puis le texte
    local iTextX = x + tNotify.iTextX
    local o1, o2 = math.max(1, math.Round(Sunset:RY(1))), math.max(1, math.Round(Sunset:RY(2)))

    surface.SetFont(tNotify.sFont)

    surface.SetTextColor(0, 0, 0, 150 * a)
    notifyText(tNotify, iTextX - o1, y)
    notifyText(tNotify, iTextX + o1, y)
    notifyText(tNotify, iTextX, y - o1)

    surface.SetTextColor(0, 0, 0, 215 * a)
    notifyText(tNotify, iTextX + o1, y + o2)

    surface.SetTextColor(cText.r, cText.g, cText.b, 255 * a)
    notifyText(tNotify, iTextX, y)

end
]=])
A("addons/opti_sunset_f1menu/lua/","sunset_f1menu/client/cl_hooks.lua",[=[
SBuy.Notifys = SBuy.Notifys or {}

-- Show the notifications to the localPlayer (haut gauche, sous le rappel des touches, la plus récente en haut)
hook.Add("DrawOverlay", "SBuy:DrawOverlay", function()

    local iCount = #SBuy.Notifys
    if iCount == 0 then return end

    local iMarginX  = Sunset:RX(SBuy.Config.PosNotifys.iMarginX)
    local iMarginY  = Sunset:RY(SBuy.Config.PosNotifys.iMarginY)
    -- Sous ce qui est déjà affiché en haut à gauche (rappel des touches, radio, cartes de famille) :
    -- Sunset.Epure.Pile donne la première place libre, jamais plus haut que iMarginY
    if Sunset.Epure then iMarginY = math.max(iMarginY, Sunset.Epure.Pile("hg", "notifs", 9, 0)) end
    local iGap      = Sunset:RY(7)
    local iSlide    = Sunset:RX(28)
    local iFrameDt  = FrameTime()
    local fNow      = CurTime()

    -- Pas plus de NotifyMax à l'écran : les plus anciennes partent tout de suite
    local iMax = SBuy.Config.NotifyMax or 6
    for i = 1, iCount - iMax do
        local tNotify = SBuy.Notifys[i]
        if tNotify.iEnd > fNow then tNotify.iEnd = fNow end
    end

    -- Position Y cible de chaque notif (la plus récente en haut, les autres dessous)
    local iStackY = iMarginY
    for i = iCount, 1, -1 do
        local tNotify = SBuy.Notifys[i]
        tNotify.iTargetY = iStackY
        iStackY = iStackY + tNotify.h + iGap
    end

    for i = iCount, 1, -1 do

        local tNotify = SBuy.Notifys[i]
        if not tNotify then continue end

        local bExpired = fNow >= tNotify.iEnd

        -- Arrivée par la gauche + fondu (0 = invisible, 1 = en place)
        tNotify.iAnim = Lerp(math.min(1, iFrameDt * 9), tNotify.iAnim, bExpired and 0 or 1)
        -- Empilement vertical lissé
        tNotify.iY = tNotify.iY and Lerp(math.min(1, iFrameDt * 14), tNotify.iY, tNotify.iTargetY) or tNotify.iTargetY

        local iAnim = math.Clamp(tNotify.iAnim, 0, 1)

        SBuy:DrawNotify(tNotify, iMarginX - (1 - iAnim) * iSlide, tNotify.iY, iAnim)

        -- Retrait une fois expirée et effacée
        if bExpired and tNotify.iAnim <= 0.02 then
            table.remove(SBuy.Notifys, i)
        end

    end

end)
]=])
A("addons/opti_sunset_f1menu/lua/","sunset_f1menu/client/cl_interfaces.lua",[=[

-- Open the main menu
function SBuy:OpenMainMenu()

    if IsValid(self.vMainMenu) then
        self.vMainMenu:Remove()
    end

    local vBG = vgui.Create("DFrame")
    vBG:SetSize(Sunset.ScrW, Sunset.ScrH)
    vBG:Center()
    vBG:SetTitle("")
    vBG:MakePopup()
    vBG:SetDraggable(false)
    vBG:ShowCloseButton(false)
    vBG:SetAlpha(0)
    function vBG:Paint(w, h)
        Sunset:DrawBlur(self, 5)
        draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(color_black, 170))
    end

    local vFrame = vgui.Create("DPanel", vBG)
    vFrame:SetSize(Sunset:RX(1120), Sunset:RY(800))
    vFrame:Center()
    vFrame:SetText("")
    function vFrame:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(15, 20, 25))
    end
    function vFrame:OnRemove()
        vBG:Remove()
    end
    function vFrame:OnClose()
        vBG:Remove()
    end

    vBG:AlphaTo(255, 0.3, 0, nil)
    self.vMainMenu = vFrame

    local vClose = vgui.Create("DButton", vFrame)
    vClose:SetSize(Sunset:RX(25), Sunset:RY(25))
    vClose:SetPos(vFrame:GetWide() - Sunset:RX(35), Sunset:RY(8))
    vClose:SetText("")
    function vClose:Paint(w, h)
        draw.SimpleText("✕", Sunset:CreateFont(22), w / 2, h / 2, color_white, 1, 1)
    end
    function vClose:DoClick()
        vBG:AlphaTo(0, 0.3, 0, function() vBG:Remove() end)
    end

end

-- Generate the panel for category
function SBuy:GeneratePanel()

    if not IsValid(self.vMainMenu) then return end
    local vFrame = self.vMainMenu

    if IsValid(vFrame.vPanelMenu) then
        vFrame.vPanelMenu:Remove()
    end

    local vPanel = vgui.Create("DPanel", vFrame)
    vPanel:SetSize(vFrame:GetWide(), vFrame:GetTall() - Sunset:RY(20))
    vPanel:SetPos(0, Sunset:RY(20))
    vPanel:SetText("")
    vPanel.Paint = nil

    vFrame.vPanelMenu = vPanel

end

local function FindWeaponName(sClass)

    if not isstring(sClass) then return end

    for i, t in ipairs(weapons.GetList()) do

        if t.ClassName == sClass then
            return t
        end

    end

    return nil

end

-- Show the storemenu menu
function SBuy:ShowWeaponMenu(vPanel)

    SBuy:GeneratePanel()

    local vList = vgui.Create("DScrollPanel", vPanel)
    vList:Dock(FILL)
    vList:DockMargin(Sunset:RX(20), Sunset:RY(0), Sunset:RX(20), Sunset:RY(35))
    function vList:OnMousePressed(iMouse)

        if iMouse == MOUSE_LEFT then
            if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
        end

    end

    local vIcons = vgui.Create("DIconLayout", vList)
    vIcons:Dock(FILL)
    vIcons:SetSpaceX(Sunset:RX(25))
    vIcons:SetSpaceY(Sunset:RY(20))
    function vIcons:OnMousePressed(iMouse)

        if iMouse == MOUSE_LEFT then
            if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
        end

    end

    local vBar = vList:GetVBar()
    vBar:SetWide(0)

    for i, t in ipairs(SBuy.tWeaponsInventory) do

        local tWeapon = FindWeaponName(t.class) or {}

        local vPackage = vIcons:Add("DPanel")
        vPackage:SetSize(Sunset:RX(233), Sunset:RY(370))
        function vPackage:Paint(w, h)

            draw.RoundedBox(18, 0, 0, w, h, Color(56, 52, 39))
            draw.RoundedBox(16, RX(1), RY(1), w - RX(2), h - RY(2), Color(32, 29, 21))

            draw.RoundedBoxEx(16, RX(1), RY(1), w - RX(2), h - RY(110), Color(43, 39, 28), true, true, false, false)
            draw.RoundedBox(0, 0, h - RY(112), w, RY(2), Color(255, 0, 0))
            
            draw.SimpleText(tWeapon.PrintName or "Arme", Sunset:CreateFont(22, "SemiBold"), RX(20), h - Sunset:RY(85), color_white, 0, 1)

        end
        function vPackage:OnMousePressed(iMouse)

            if iMouse == MOUSE_LEFT then
                if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
            end

        end

        local vModel = vgui.Create("SpawnIcon", vPackage)
        vModel:SetSize(vPackage:GetWide(), vPackage:GetTall() - Sunset:RY(110))
        vModel:SetPos(0, 0)
        vModel:SetModel(tWeapon.WorldModel or "models/weapons/w_rif_ak47.mdl")
        vModel.PaintOver = nil

        local vWeapon = vgui.Create("DButton", vPackage)
        vWeapon:SetSize(vPackage:GetWide() - Sunset:RX(40), Sunset:RY(40))
        vWeapon:SetPos(Sunset:RX(20), vPackage:GetTall() - Sunset:RY(60))
        vWeapon:SetText("")
        function vWeapon:Paint(w, h)

            local bIsEquiped = SBuy.tEquipedWeapons[t.class]
            
            draw.RoundedBox(8, 0, 0, w, h, bIsEquiped and Color(233, 139, 25) or Color(65, 223, 3))
            draw.SimpleText(bIsEquiped and "Desequiper l'arme" or "Equiper l'arme", Sunset:CreateFont(20, "Bold"), w / 2, h / 2, color_black, 1, 1)

        end
        function vWeapon:DoClick()

            net.Start("SBuy:WeaponAction")
                net.WriteString(t.class)
            net.SendToServer()

        end

    end

end

-- Show the storemenu menu
function SBuy:ShowStoreMenu()

    if not IsValid(self.vMainMenu) then return end
    local vFrame = self.vMainMenu

    local sSelected = "all"
    local vList, vIcons

    local function generateInv(sType)

        if IsValid(vList) then vList:Remove() end
        if IsValid(vIcons) then vIcons:Remove() end

        vList = vgui.Create("DScrollPanel", vFrame.vPanelMenu)
        vList:Dock(FILL)
        vList:DockMargin(Sunset:RX(30), Sunset:RY(65), Sunset:RX(30), Sunset:RY(35))
        vList:GetVBar():SetWide(0)
        function vList:OnMousePressed(iMouse)

            if iMouse == MOUSE_LEFT then
                if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
            end

        end

        vIcons = vgui.Create("DIconLayout", vList)
        vIcons:Dock(FILL)
        vIcons:SetSpaceX(Sunset:RX(20))
        vIcons:SetSpaceY(Sunset:RY(20))
        function vIcons:OnMousePressed(iMouse)

            if iMouse == MOUSE_LEFT then
                if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
            end

        end

        local sbar = vList:GetVBar()
        function sbar:Paint(w, h) end
        function sbar.btnUp:Paint(w, h) end
        function sbar.btnDown:Paint(w, h) end
        function sbar.btnGrip:Paint(w, h)
            draw.RoundedBox(8, 0, 0, w, h, Sunset:GetColor("black_bg3"))
        end
    
        for i, t in ipairs(SBuy.Config.ListPackages) do

            if t.sType ~= sType and sType ~= "all" then continue end
            if SBuy:IsOwnedPackage(i) then continue end
            if not t.bEnabled then continue end

            -- Fetch the Imgur material once at build time instead of allocating a closure every frame in Paint
            local mPackageIcon
            WasiedImgur:GetMaterial(t.sImgur, function(mIcon)
                mPackageIcon = mIcon
            end)

            local vPackage = vIcons:Add("DPanel")
            vPackage:SetSize(Sunset:RX(338), Sunset:RY(380))
            function vPackage:Paint(w, h)

                draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg1"))

                if mPackageIcon then

                    surface.SetDrawColor(color_white)
                    surface.SetMaterial(mPackageIcon)
                    surface.DrawTexturedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165))

                end

                surface.SetDrawColor(Sunset:GetColor("orange_bg2"))
                surface.DrawOutlinedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165), 3)

                draw.SimpleText(t.sName, Sunset:CreateFont(22), w / 2, Sunset:RY(210), color_white, 1, 1)

                if t.bDiscount or t.bDayPromo then

                    surface.SetDrawColor(ColorAlpha(Sunset:GetColor("red_bg6"), math.ceil(CurTime() * 2) % 2 == 0 and 255 or 0))
                    surface.DrawOutlinedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165), 4)

                    Sunset:DrawStencilMask(function()
                        draw.RoundedBox(0, w - Sunset:RX(95), Sunset:RY(20), Sunset:RX(75), Sunset:RY(75), color_white)
                    end, function()
                    
                        surface.SetDrawColor(color_white)
                        surface.SetMaterial(SBuy:GetMaterial("discount"))
                        surface.DrawTexturedRect(w - Sunset:RX(95), Sunset:RY(8), Sunset:RX(90), Sunset:RY(70))
                    
                    end)

                    surface.SetFont(Sunset:CreateFont(22, "Bold"))
                    local iTextW = surface.GetTextSize(t.iPrice)

                    Sunset:MultiColorText(Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(235), 1, 1, Sunset:GetColor("red_bg1"), math.Round(t.iPrice * t.iDiscountPrice), " ", ColorAlpha(Sunset:GetColor("gray_bg1"), 50), t.iPrice, color_white, " Suncoins")
                    draw.RoundedBox(0, w / 2 - iTextW / 2 - Sunset:RX(22), Sunset:RY(235), iTextW, Sunset:RY(2), ColorAlpha(Sunset:GetColor("gray_bg1"), 50))

                else
                    draw.SimpleText(("%s Suncoins"):format(t.iPrice), Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(235), color_white, 1, 1)
                end

            end
            function vPackage:OnMousePressed(iMouse)

                if iMouse == MOUSE_LEFT then
                    if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
                end
    
            end

            local vBuy = vgui.Create("DButton", vPackage)
            vBuy:SetSize(Sunset:RX(300), Sunset:RY(40))
            vBuy:SetPos(Sunset:RX(20), vPackage:GetTall() - Sunset:RY(60))
            vBuy:SetText("")
            function vBuy:Paint(w, h)

                surface.SetDrawColor(color_white)
                surface.SetMaterial(SBuy:GetMaterial("buy_button"))
                surface.DrawTexturedRect(0, 0, w, h)

                draw.SimpleText("Acheter ce package", Sunset:CreateFont((self:IsHovered() and 22 or 20), (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)

            end
            function vBuy:DoClick()

                SBuy:OpenVerificationMenu("Êtes-vous sûr de vouloir acheter ce pack ?\nCette action sera irréversible", 185, function(vFrame)

                    vFrame:AlphaTo(0, 0.3, 0, function() vFrame:Remove() end)
                
                    net.Start("SBuy:StoreActions")
                        net.WriteUInt(1, 8)
                        net.WriteUInt(i, 12)
                    net.SendToServer()

                end)

            end

            local vDetails = vgui.Create("DButton", vPackage)
            vDetails:SetSize(Sunset:RX(300), Sunset:RY(40))
            vDetails:SetPos(Sunset:RX(20), vPackage:GetTall() - Sunset:RY(110))
            vDetails:SetText("")
            function vDetails:Paint(w, h)

                draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("orange_bg2"))
                draw.SimpleText("Voir les détails", Sunset:CreateFont((self:IsHovered() and 22 or 20), (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)

                surface.SetDrawColor(Sunset:GetColor("orange_bg1"))
                surface.DrawOutlinedRect(0, 0, w, h, 2)

            end
            function vDetails:DoClick()
                SBuy:ShowDetailsMenu(i)
            end

        end

    end

    vFrame.sSelectedFrame = "store1"
    SBuy:GeneratePanel()

    generateInv("promo")
    sSelected = "promo"

    local vInventory = vgui.Create("DButton", vFrame.vPanelMenu)
    vInventory:SetSize(Sunset:RX(165), Sunset:RY(40))
    vInventory:SetPos(Sunset:RX(920), Sunset:RY(10))
    vInventory:SetText("")
    function vInventory:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg2"))
        draw.SimpleText("Inventaire", Sunset:CreateFont(22, "Bold"), w / 2 + Sunset:RX(15), h / 2, (vFrame.sSelectedFrame == "store2" and color_white or Sunset:GetColor("gray_bg1")), 1, 1)

        surface.SetDrawColor(color_white)
        surface.SetMaterial(SBuy:GetMaterial((vFrame.sSelectedFrame == "store2" and "suitcase_on" or "suitcase_off")))
        surface.DrawTexturedRect(Sunset:RX(25), Sunset:RY(9), Sunset:RX(22), Sunset:RY(22))

    end
    function vInventory:DoClick()

        if vFrame.sSelectedFrame == "store2" then return end
        vFrame.sSelectedFrame = "store2"

        SBuy:ShowStoreInvMenu()

    end

    local vPromos = vgui.Create("DButton", vFrame.vPanelMenu)
    vPromos:SetSize(Sunset:RX(165), Sunset:RY(40))
    vPromos:SetPos(Sunset:RX(30), Sunset:RY(10))
    vPromos:SetText("")
    function vPromos:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "promo" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Promos du jour", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vPromos:DoClick()

        if sSelected == "promo" then return end
        sSelected = "promo"

        generateInv("promo")

    end

    local vWeapons = vgui.Create("DButton", vFrame.vPanelMenu)
    vWeapons:SetSize(Sunset:RX(100), Sunset:RY(40))
    vWeapons:SetPos(Sunset:RX(205), Sunset:RY(10))
    vWeapons:SetText("")
    function vWeapons:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "weapon" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Armes", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vWeapons:DoClick()

        if sSelected == "weapon" then return end
        sSelected = "weapon"

        generateInv("weapon")

    end

    local vPacks = vgui.Create("DButton", vFrame.vPanelMenu)
    vPacks:SetSize(Sunset:RX(100), Sunset:RY(40))
    vPacks:SetPos(Sunset:RX(315), Sunset:RY(10))
    vPacks:SetText("")
    function vPacks:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "packs" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Packs", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vPacks:DoClick()

        if sSelected == "packs" then return end
        sSelected = "packs"

        generateInv("packs")

    end

    local vBooster = vgui.Create("DButton", vFrame.vPanelMenu)
    vBooster:SetSize(Sunset:RX(110), Sunset:RY(40))
    vBooster:SetPos(Sunset:RX(425), Sunset:RY(10))
    vBooster:SetText("")
    function vBooster:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "booster" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Boosters", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vBooster:DoClick()

        if sSelected == "booster" then return end
        sSelected = "booster"

        generateInv("booster")

    end

    local vVehicules = vgui.Create("DButton", vFrame.vPanelMenu)
    vVehicules:SetSize(Sunset:RX(110), Sunset:RY(40))
    vVehicules:SetPos(Sunset:RX(545), Sunset:RY(10))
    vVehicules:SetText("")
    function vVehicules:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "vehicule" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Voitures", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vVehicules:DoClick()

        if sSelected == "vehicule" then return end
        sSelected = "vehicule"

        generateInv("vehicule")

    end

    local vAlls = vgui.Create("DButton", vFrame.vPanelMenu)
    vAlls:SetSize(Sunset:RX(100), Sunset:RY(40))
    vAlls:SetPos(Sunset:RX(665), Sunset:RY(10))
    vAlls:SetText("")
    function vAlls:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "all" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Tout", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vAlls:DoClick()

        if sSelected == "all" then return end
        sSelected = "all"

        generateInv("all")

    end

end

-- Show the storeinv menu
function SBuy:ShowStoreInvMenu()

    if not IsValid(self.vMainMenu) then return end
    local vFrame = self.vMainMenu

    local sSelected = "all"
    local vList, vIcons

    local function generateInv(sType)

        if IsValid(vList) then vList:Remove() end
        if IsValid(vIcons) then vIcons:Remove() end

        vList = vgui.Create("DScrollPanel", vFrame.vPanelMenu)
        vList:Dock(FILL)
        vList:DockMargin(Sunset:RX(30), Sunset:RY(65), Sunset:RX(30), Sunset:RY(35))
        vList:GetVBar():SetWide(0)
        function vList:OnMousePressed(iMouse)

            if iMouse == MOUSE_LEFT then
                if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
            end

        end
    
        vIcons = vgui.Create("DIconLayout", vList)
        vIcons:Dock(FILL)
        vIcons:SetSpaceX(Sunset:RX(20))
        vIcons:SetSpaceY(Sunset:RY(20))
        function vIcons:OnMousePressed(iMouse)

            if iMouse == MOUSE_LEFT then
                if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
            end

        end

        local sbar = vList:GetVBar()
        function sbar:Paint(w, h) end
        function sbar.btnUp:Paint(w, h) end
        function sbar.btnDown:Paint(w, h) end
        function sbar.btnGrip:Paint(w, h)
            draw.RoundedBox(8, 0, 0, w, h, Sunset:GetColor("black_bg3"))
        end
    
        for i, t in ipairs(SBuy.tStoreInventory) do
            
            local tPackage = SBuy.Config.ListPackages[tonumber(t.packageid)]
            if not tPackage then continue end

            if tPackage.sType ~= sType and sType ~= "all" then continue end
            if not tPackage.bEnabled then continue end
			
			local mPackageIcon = Material(("../data/sbuy/%s"):format(tPackage.sImgur:gsub("https://i.imgur.com/", ""):gsub(".jpeg", ".jpg"):lower()))
            local vPackage = vIcons:Add("DPanel")

            vPackage:SetSize(Sunset:RX(338), Sunset:RY(340))
            function vPackage:Paint(w, h)

                draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg1"))

                surface.SetDrawColor(color_white) -- FUCK JOEYY
                surface.SetMaterial(mPackageIcon)
                surface.DrawTexturedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165))

                surface.SetDrawColor(Sunset:GetColor("orange_bg2"))
                surface.DrawOutlinedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165), 3)

                draw.SimpleText(tPackage.sName, Sunset:CreateFont(22), w / 2, Sunset:RY(210), color_white, 1, 1)

                if tPackage.bDiscount or tPackage.bDayPromo then

                    surface.SetDrawColor(ColorAlpha(Sunset:GetColor("red_bg6"), math.ceil(CurTime() * 2) % 2 == 0 and 255 or 0))
                    surface.DrawOutlinedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(300), Sunset:RY(165), 4)

                    Sunset:DrawStencilMask(function()
                        draw.RoundedBox(0, w - Sunset:RX(95), Sunset:RY(20), Sunset:RX(75), Sunset:RY(75), color_white)
                    end, function()
                    
                        surface.SetDrawColor(color_white)
                        surface.SetMaterial(SBuy:GetMaterial("discount"))
                        surface.DrawTexturedRect(w - Sunset:RX(95), Sunset:RY(8), Sunset:RX(90), Sunset:RY(70))
                    
                    end)

                    surface.SetFont(Sunset:CreateFont(22, "Bold"))
                    local iTextW = surface.GetTextSize(tPackage.iPrice)

                    Sunset:MultiColorText(Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(235), 1, 1, Sunset:GetColor("red_bg1"), math.Round(tPackage.iPrice * tPackage.iDiscountPrice), " ", ColorAlpha(Sunset:GetColor("gray_bg1"), 50), tPackage.iPrice, color_white, " Suncoins")
                    draw.RoundedBox(0, w / 2 - iTextW / 2 - Sunset:RX(22), Sunset:RY(235), iTextW, Sunset:RY(2), ColorAlpha(Sunset:GetColor("gray_bg1"), 50))

                else
                    draw.SimpleText(("%s Suncoins"):format(tPackage.iPrice), Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(235), color_white, 1, 1)
                end

            end
            function vPackage:OnMousePressed(iMouse)

                if iMouse == MOUSE_LEFT then
                    if IsValid(SBuy.vDetailsMenu) then SBuy.vDetailsMenu:Remove() end
                end
    
            end

            local vDetails = vgui.Create("DButton", vPackage)
            vDetails:SetSize(Sunset:RX(300), Sunset:RY(40))
            vDetails:SetPos(Sunset:RX(20), vPackage:GetTall() - Sunset:RY(60))
            vDetails:SetText("")
            function vDetails:Paint(w, h)

                draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("orange_bg2"))
                draw.SimpleText("Voir les détails", Sunset:CreateFont((self:IsHovered() and 22 or 20), (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)

                surface.SetDrawColor(Sunset:GetColor("orange_bg1"))
                surface.DrawOutlinedRect(0, 0, w, h, 2)

            end
            function vDetails:DoClick()
                SBuy:ShowDetailsMenu(tonumber(t.packageid), true)
            end

        end

    end

    vFrame.sSelectedFrame = "store2"
    SBuy:GeneratePanel()

    generateInv("all")

    local vStore = vgui.Create("DButton", vFrame.vPanelMenu)
    vStore:SetSize(Sunset:RX(165), Sunset:RY(40))
    vStore:SetPos(Sunset:RX(920), Sunset:RY(10))
    vStore:SetText("")
    function vStore:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg2"))
        draw.SimpleText("Magasin", Sunset:CreateFont(22, "Bold"), w / 2 + Sunset:RX(10), h / 2, (vFrame.sSelectedFrame == "store1" and color_white or Sunset:GetColor("gray_bg1")), 1, 1)

        surface.SetDrawColor(color_white)
        surface.SetMaterial(SBuy:GetMaterial((vFrame.sSelectedFrame == "store1" and "box_on" or "box_off")))
        surface.DrawTexturedRect(Sunset:RX(30), Sunset:RY(9), Sunset:RX(22), Sunset:RY(22))

    end
    function vStore:DoClick()

        if vFrame.sSelectedFrame == "store1" then return end

        vFrame.sSelectedFrame = "store1"
        SBuy:ShowStoreMenu()

    end

    local vPromos = vgui.Create("DButton", vFrame.vPanelMenu)
    vPromos:SetSize(Sunset:RX(165), Sunset:RY(40))
    vPromos:SetPos(Sunset:RX(30), Sunset:RY(10))
    vPromos:SetText("")
    function vPromos:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "promo" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Promos du jour", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vPromos:DoClick()

        if sSelected == "promo" then return end
        sSelected = "promo"

        generateInv("promo")

    end

    local vWeapons = vgui.Create("DButton", vFrame.vPanelMenu)
    vWeapons:SetSize(Sunset:RX(100), Sunset:RY(40))
    vWeapons:SetPos(Sunset:RX(205), Sunset:RY(10))
    vWeapons:SetText("")
    function vWeapons:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "weapon" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Armes", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vWeapons:DoClick()

        if sSelected == "weapon" then return end
        sSelected = "weapon"

        generateInv("weapon")

    end

    local vPacks = vgui.Create("DButton", vFrame.vPanelMenu)
    vPacks:SetSize(Sunset:RX(100), Sunset:RY(40))
    vPacks:SetPos(Sunset:RX(315), Sunset:RY(10))
    vPacks:SetText("")
    function vPacks:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "packs" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Packs", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vPacks:DoClick()

        if sSelected == "packs" then return end
        sSelected = "packs"

        generateInv("packs")

    end

    local vBooster = vgui.Create("DButton", vFrame.vPanelMenu)
    vBooster:SetSize(Sunset:RX(110), Sunset:RY(40))
    vBooster:SetPos(Sunset:RX(425), Sunset:RY(10))
    vBooster:SetText("")
    function vBooster:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "booster" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Boosters", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vBooster:DoClick()

        if sSelected == "booster" then return end
        sSelected = "booster"

        generateInv("booster")

    end

    local vVehicules = vgui.Create("DButton", vFrame.vPanelMenu)
    vVehicules:SetSize(Sunset:RX(110), Sunset:RY(40))
    vVehicules:SetPos(Sunset:RX(545), Sunset:RY(10))
    vVehicules:SetText("")
    function vVehicules:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "vehicule" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Voitures", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vVehicules:DoClick()

        if sSelected == "vehicule" then return end
        sSelected = "vehicule"

        generateInv("vehicule")

    end

    local vAlls = vgui.Create("DButton", vFrame.vPanelMenu)
    vAlls:SetSize(Sunset:RX(100), Sunset:RY(40))
    vAlls:SetPos(Sunset:RX(665), Sunset:RY(10))
    vAlls:SetText("")
    function vAlls:Paint(w, h)

        local bOn = false 
        if self:IsHovered() or sSelected == "all" then
            bOn = true
        else
            bOn = false 
        end

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor((bOn and "black_bg2" or "black_bg1")))
        draw.SimpleText("Tout", Sunset:CreateFont(23, "Bold"), w / 2, h / 2, color_white, 1, 1)

    end
    function vAlls:DoClick()

        if sSelected == "all" then return end
        sSelected = "all"

        generateInv("all")

    end

end

-- Show the details menu
function SBuy:ShowDetailsMenu(iPackageId, bNoBuyButton)

    bNoBuyButton = bNoBuyButton or false

    if not isnumber(iPackageId) or not SBuy.Config.ListPackages[iPackageId] then return end
    if not IsValid(self.vMainMenu) then return end

    local tPackage = SBuy.Config.ListPackages[iPackageId]

    local vFrame = self.vMainMenu
    if IsValid(self.vDetailsMenu) then self.vDetailsMenu:Remove() end

    local vPanel = vgui.Create("DPanel", vFrame)
    vPanel:SetSize(Sunset:RX(300), vFrame:GetTall() - Sunset:RY(85))
    vPanel:SetPos(vFrame:GetWide(), Sunset:RY(85))
    function vPanel:Paint(w, h)

        if vFrame.sSelectedFrame == "store1" or vFrame.sSelectedFrame == "store2" then
        else
            return self:Remove()
        end

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("black_bg1"))

        -- Title
        draw.SimpleText("Détails du package", Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(210), color_white, 1, 1)
        draw.SimpleText(tPackage.sName, Sunset:CreateFont(22, "Medium"), w / 2, Sunset:RY(230), color_white, 1, 1)

        -- Price
        draw.SimpleText("Prix du package", Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(265), color_white, 1, 1)
        draw.SimpleText(("%i Suncoins"):format((tPackage.bDiscount and math.Round(tPackage.iPrice * tPackage.iDiscountPrice) or tPackage.iPrice)), Sunset:CreateFont(22, "Medium"), w / 2, Sunset:RY(285), color_white, 1, 1)

        -- Image
        -- surface.SetDrawColor(color_white)
        -- surface.SetMaterial(JFImgur:GetImgurImage(("f1menu_%s"):format(sName))) -- WTF JOEYY? THIS IS NOT DEFINED
        -- surface.DrawTexturedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(260), Sunset:RY(155))

        surface.SetDrawColor(Sunset:GetColor("orange_bg2"))
        surface.DrawOutlinedRect(Sunset:RX(20), Sunset:RY(20), Sunset:RX(260), Sunset:RY(155), 3)

        -- Description
        draw.SimpleText("Description", Sunset:CreateFont(22, "Bold"), w / 2, Sunset:RY(320), color_white, 1, 1)

    end

    vPanel:MoveTo(vFrame:GetWide() - Sunset:RX(300), Sunset:RY(85), 0.3, 0, -1)
    self.vDetailsMenu = vPanel

    local vDesc = vgui.Create("RichText", vPanel)
    vDesc:SetSize(vPanel:GetWide() - Sunset:RX(40), vPanel:GetTall() - Sunset:RY(470))
    vDesc:SetPos(Sunset:RX(20), Sunset:RY(340))
    vDesc:InsertColorChange(255, 255, 255, 255)
    vDesc:AppendText(tPackage.sDesc)
    function vDesc:PerformLayout()
        self:SetFontInternal(Sunset:CreateFont(20))
    end

    if not bNoBuyButton then

        local vBuy = vgui.Create("DButton", vPanel)
        vBuy:SetSize(Sunset:RX(260), Sunset:RY(45))
        vBuy:SetPos(Sunset:RX(20), vPanel:GetTall() - Sunset:RY(120))
        vBuy:SetText("")
        function vBuy:Paint(w, h)
    
            surface.SetDrawColor(color_white)
            surface.SetMaterial(SBuy:GetMaterial("buy_button"))
            surface.DrawTexturedRect(0, 0, w, h)
    
            draw.SimpleText("Acheter ce package", Sunset:CreateFont((self:IsHovered() and 22 or 20), (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)
    
        end
        function vBuy:DoClick()
    
            SBuy:OpenVerificationMenu("Êtes-vous sûr de vouloir acheter ce pack ?\nCette action sera irréversible", 185, function(vFrame)
    
                vFrame:AlphaTo(0, 0.3, 0, function() vFrame:Remove() end)
                
                net.Start("SBuy:StoreActions")
                    net.WriteUInt(1, 8)
                    net.WriteUInt(iPackageId, 12)
                net.SendToServer()
    
            end)
    
        end

    end

    local vClose = vgui.Create("DButton", vPanel)
    vClose:SetSize(vPanel:GetWide() - Sunset:RX(40), Sunset:RY(45))
    vClose:SetPos(Sunset:RX(20), vPanel:GetTall() - Sunset:RY(65))
    vClose:SetText("")
    function vClose:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("red_bg6"))
        
        surface.SetDrawColor(Sunset:GetColor("red_bg5"))
        surface.DrawOutlinedRect(0, 0, w, h, 3)

        draw.SimpleText("Fermer les détails", Sunset:CreateFont((self:IsHovered() and 22 or 20), (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)

    end
    function vClose:DoClick()
        vPanel:MoveTo(vFrame:GetWide(), Sunset:RY(85), 0.3, 0, -1, function() vPanel:Remove() end)
    end

end


-- Show the winning menu
function SBuy:OpenVerificationMenu(sTitle, iTall, fcYes)

    if IsValid(self.vVerify) then
        self.vVerify:Remove()
    end

    local vFrame = vgui.Create("DFrame")
    vFrame:SetSize(Sunset:RX(450), Sunset:RY(iTall))
    vFrame:Center()
    vFrame:SetTitle("")
    vFrame:SetDraggable(false)
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)
    vFrame:SetAlpha(0)
    function vFrame:Paint(w, h)

        draw.RoundedBox(8, 0, 0, w, h, Sunset:GetColor("black_bg1"))

        draw.SimpleText("Menu de validation", Sunset:CreateFont(32, "Bold"), w / 2, Sunset:RY(40), Sunset:GetColor("green_bg2"), 1, 1)
        draw.DrawText(sTitle, Sunset:CreateFont(22), w / 2, Sunset:RY(65), color_white, 1, 1)

    end

    vFrame:AlphaTo(255, 0.3, 0)
    self.vVerify = vFrame

    local vYes = vgui.Create("DButton", vFrame)
    vYes:SetSize(Sunset:RX(210), Sunset:RY(40))
    vYes:SetPos(Sunset:RX(10), vFrame:GetTall() - Sunset:RY(50))
    vYes:SetText("")
    function vYes:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("green_bg1"))
        draw.SimpleText("Oui", Sunset:CreateFont(22, (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)
    end
    function vYes:DoClick()

        if not isfunction(fcYes) then return end
        fcYes(vFrame)

    end

    local vNo = vgui.Create("DButton", vFrame)
    vNo:SetSize(Sunset:RX(210), Sunset:RY(40))
    vNo:SetPos(Sunset:RX(230), vFrame:GetTall() - Sunset:RY(50))
    vNo:SetText("")
    function vNo:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("red_bg1"))
        draw.SimpleText("Non", Sunset:CreateFont(22, (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)
    end
    function vNo:DoClick()
        vFrame:AlphaTo(0, 0.3, 0, function() vFrame:Remove() end)
    end

    local vClose = vgui.Create("DButton", vFrame)
    vClose:SetSize(Sunset:RX(25), Sunset:RY(25))
    vClose:SetPos(vFrame:GetWide() - Sunset:RX(35), Sunset:RY(10))
    vClose:SetText("")
    function vClose:Paint(w, h)

        surface.SetDrawColor(color_white)
        surface.SetMaterial(SBuy:GetMaterial("closebut"))
        surface.DrawTexturedRect(0, 0, w, h)

    end
    function vClose:DoClick()
        vFrame:AlphaTo(0, 0.3, 0, function() vFrame:Remove() end)
    end

end

]=])
A("addons/opti_sunset_f1menu/lua/","sunset_f1menu/client/cl_network.lua",[=[
-- Called when the server want to notify a player
net.Receive("SBuy:SendNotification", function()

    if not IsValid(LocalPlayer()) then return end

    local tNotifyType = {
        ["general"] = 0,
        ["error"] = 1,
        ["undo"] = 2,
        ["hint"] = 3,
        ["cleanup"] = 4
    }

    local sMessage = net.ReadString()
    local iTime = net.ReadUInt(16)
    local sType = net.ReadString()

    notification.AddLegacy(sMessage, tNotifyType[sType], iTime)
    
end)

-- Called when a player want to reset all his notifys
net.Receive("SBuy:ResetNotifys", function()
    if not IsValid(LocalPlayer()) then return end
    SBuy.Notifys = {}
end)

-- Called when the server send the promos of the day
SBuy.tPromosDay = SBuy.tPromosDay or {}
SBuy.tWeaponsInventory = SBuy.tWeaponsInventory or {}
SBuy.tEquipedWeapons = SBuy.tEquipedWeapons or {}

net.Receive("SBuy:StoreActions", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then -- Receive the promo of the day

        local tPromos = net.ReadTable()
        SBuy.tPromosDay = tPromos

        for iTableId, iPackageId in ipairs(tPromos) do
            
            if not SBuy.Config.ListPackages[iPackageId] then continue end
            local tPackage = SBuy.Config.ListPackages[iPackageId]

            tPackage.bDayPromo = true
            tPackage.sType = "promo"
            tPackage.iDiscountPrice = SBuy.Config.PromoPackageOfTheDay

        end

    elseif iAction == 2 then -- Receive the Weapons Inventory and Equiped Weapons

        local tWepInventory = net.ReadTable()
        local tEquiped = net.ReadTable()

        SBuy.tWeaponsInventory = tWepInventory
        SBuy.tEquipedWeapons = tEquiped
        SBuy.bWeaponsReceived = true -- le menu DHTML sait que l'inventaire est arrivé

        -- Le menu boutique DHTML (gms_ashop, skin SunsetShop) se rafraîchit via ce hook
        hook.Run("SBuy_WeaponsInventoryUpdated")

        if table.Count(tWepInventory) == 0 then

            -- Le nouveau menu DHTML affiche son propre état vide dans l'onglet armes
            if SunsetShop and IsValid(SunsetShop.vFrame) then return end

            ashop.ui.popAskbox("Vous n'avez pas d'armes permanentes", "Cliquer en dessous pour en acheter une", function()
                return gui.OpenURL(ashop.Config.StoreLink)
            end, nil, false, "Acheter des suncoins")

            return

        end

        -- if ashop.menu then
        --     ashop.menu:Remove()
        -- end

        -- if not IsValid(SBuy.vMainMenu) then
        --     SBuy:OpenMainMenu()
        -- end
        
        -- SBuy:ShowWeaponMenu()

    end

end)

-- Called when the server need to open the menu to a player
net.Receive("SBuy:OpenMenu", function()

    if not IsValid(LocalPlayer()) then return end

    -- The compressed table is still read to consume the bytes sent by the server
    Sunset:ReceiveTableCompressed()

    local tStoreInv = net.ReadTable()
    SBuy.tStoreInventory = tStoreInv

    local iAction = net.ReadUInt(16)

    if iAction == 1 then -- Open the Main Menu
        SBuy:OpenMainMenu()
    elseif iAction == 4 then -- Open the store package

        SBuy:OpenMainMenu()
        SBuy:ShowStoreMenu()

    elseif iAction == 5 then -- Open the store inventory

        SBuy:OpenMainMenu()
        SBuy:ShowStoreInvMenu()

    end

end)]=])
A("addons/opti_sunset_f1menu/lua/","sunset_f1menu/sh_config.lua",[=[
SBuy = SBuy or {}
SBuy.Config = SBuy.Config or {}
SBuy.Constants = SBuy.Constants or {}

-- Command to add somes suncoins
SBuy.Config.CommandAddCoins = "sbuy_coins_add"

-- Command to remove somes suncoins
SBuy.Config.CommandRemoveCoins = "sbuy_coins_remove"

-- Command to send a notification for all the players
SBuy.Config.CommandNotifyPlayers = "sbuy_notify"


-- Command to reset notifys to all players
SBuy.Config.CommandResetNotifys = "sbuy_resetnotifys"

-- Command to refresh the notifys system
SBuy.Config.CommandRefreshNotifys = "sbuy_refreshnotifys"

-- Command to give a permanent weapon to a SteamID/SteamID64
SBuy.Config.CommandWeaponPermGive = "sbuy_givelifeweapon"

-- Command to give a package from the store to a SteamID/SteamID64
SBuy.Config.CommandPackageGive = "sbuy_givepackage"

-- Every x time for a player to win somes suncoins
SBuy.Config.WinningTime = 30 * 60 -- 30 * 60 = 30 mn

-- Link of the reel store online
SBuy.Config.LinkStore = "https://sunsetgames.fr/boutique-easyrp/"

-- Command of the menu
SBuy.Config.CommandMenu = "/sunmenu"

-- The key to open the menu
SBuy.Config.KeyOpenMenu = KEY_F1

-- CarDealer used on this server | RCD = Realistic Car Dealer | FCD = Fresh Car Dealer
SBuy.Config.CarDealerUsed = "RCD"

-- Max of promo days
SBuy.Config.MaxPromoDays = 6

-- Promo for the package of the day
SBuy.Config.PromoPackageOfTheDay = 0.90 -- -10% of the price

-- List of the packages in the store
SBuy.Config.ListPackages = {

    [34] = {
        bEnabled = true,
        sName = "ARMURE 100",
        sImgur = "https://i.imgur.com/tPqglAO.png",
        sDesc = [[
            Le kit armure Essentiel à votre survie! (Sera à chaque respawn sur vous)
            Utilisable pour tout les METIER.

            Finito les galères bonjour le bonheur.
        ]],
        sType = "booster",
        iPrice = 2000,
        bDiscount = false,
        iDiscountPrice = 0.20, -- 0.20 = 20% of the price
        fcPackageAction = function(pPlayer, tSQLInfos)

            if tonumber(tSQLInfos.givenalready) == 0 then
                SBuy:SendLogDiscord(pPlayer, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].sName, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].iPrice, false)
                -- SUNSET PERF 21/12/2026 : ecrit une seule fois (avant : une requete a chaque reapparition)
                SBuy:Query("UPDATE sbuy_storeinv SET givenalready = ? WHERE id64 = ? AND packageid = ?", 1, pPlayer:SteamID64(), 34)
            end

            pPlayer:SetArmor(100)
        
        end,
        bDayPromo = false -- DON'T TOUCH THIS VALUE !!!
    },
    [35] = {
        bEnabled = true,
        sName = "ARMURE 150",
        sImgur = "https://i.imgur.com/f4EeRlG.png",
        sDesc = [[
            Le kit armure ULTIME ! (Sera à chaque respawn sur vous)
            Utilisable pour tout les METIER.
            Offrez vous la sécuriter absolu.
        ]],
        sType = "booster",
        iPrice = 4000,
        bDiscount = false,
        iDiscountPrice = 0.20, -- 0.20 = 20% of the price
        fcPackageAction = function(pPlayer, tSQLInfos)            
        
            if tonumber(tSQLInfos.givenalready) == 0 then
                SBuy:SendLogDiscord(pPlayer, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].sName, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].iPrice, false)
                -- SUNSET PERF 21/12/2026 : ecrit une seule fois (avant : une requete a chaque reapparition)
                SBuy:Query("UPDATE sbuy_storeinv SET givenalready = ? WHERE id64 = ? AND packageid = ?", 1, pPlayer:SteamID64(), 35)
            end

            pPlayer:SetArmor(150)
        
        end,
        bDayPromo = false -- DON'T TOUCH THIS VALUE !!!
    },
    [36] = {
        bEnabled = true,
        sName = "MUNITIONS ILLIMITÉES",
        sImgur = "https://i.imgur.com/3B1YdR9.jpeg",
        sDesc = [[
            Fini la galère des munitions ! (UNIQUEMENT POUR LES ARMES PERMS)
            Valable pour Armes perm Boutique, et armes des jobs perso
            
            Attention : Ce n'est pas vraiment illimité, mais un très grand nombre suffisant pour ne pas à en acheter à chaque respawn.
        ]],
        sType = "booster",
        iPrice = 1000,
        bDiscount = false,
        iDiscountPrice = 0.20, -- 0.20 = 20% of the price
        fcPackageAction = function(pPlayer, tSQLInfos)            
        
            if tonumber(tSQLInfos.givenalready) == 0 then
                SBuy:SendLogDiscord(pPlayer, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].sName, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].iPrice, false)
                -- SUNSET PERF 21/12/2026 : ecrit une seule fois (avant : une requete a chaque reapparition)
                SBuy:Query("UPDATE sbuy_storeinv SET givenalready = ? WHERE id64 = ? AND packageid = ?", 1, pPlayer:SteamID64(), 36)
            end
        
            RunConsoleCommand("sam", "giveammo", pPlayer:SteamID64(), "99999")
        
        end,
        bDayPromo = false -- DON'T TOUCH THIS VALUE !!!
    },
    [39] = {
        bEnabled = true,
        sName = "LICENSE D'ARME PERM",
        sImgur = "https://i.imgur.com/95TteEb.jpg",
        sDesc = [[
            Fini la galère des munitions ! (UNIQUEMENT POUR LES ARMES PERMS)
            Valable pour Armes perm Boutique, et armes des jobs perso
            
            Attention : Ce n'est pas vraiment illimité, mais un très grand nombre suffisant pour ne pas à en acheter à chaque respawn.
        ]],
        sType = "booster",
        iPrice = 1000,
        bDiscount = false,
        iDiscountPrice = 0.20, -- 0.20 = 20% of the price
        fcPackageAction = function(pPlayer, tSQLInfos)            
        
            if tonumber(tSQLInfos.givenalready) == 0 then
                SBuy:SendLogDiscord(pPlayer, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].sName, SBuy.Config.ListPackages[tonumber(tSQLInfos.packageid)].iPrice, false)
                -- SUNSET PERF 21/12/2026 : ecrit une seule fois (avant : une requete a chaque reapparition)
                SBuy:Query("UPDATE sbuy_storeinv SET givenalready = ? WHERE id64 = ? AND packageid = ?", 1, pPlayer:SteamID64(), 39)
            end
            
            RunConsoleCommand("DarkRP", "setlicense", pPlayer:Nick())
        
        end,
        bDayPromo = false -- DON'T TOUCH THIS VALUE !!!
    },

}

-- List of the VIPs ranks (suncoins gagnés toutes les SBuy.Config.WinningTime)
-- Le staff n'est plus ici : il est payé par le staffmod (SAdmin.Config.AmountWinSuncoins).
-- Ces grades ne touchent pas non plus les suncoins Discord (sunseteasy_discord_lua).
SBuy.Config.VIPsRanks = {
    ["vipor"] = 1,
    ["vipdiamond"] = 2,
    ["viplegendary"] = 5,
}

-- The link of the store for the button reload
SBuy.Config.LinkStore = "https://sunsetgames.fr/boutique-easyrp/"

-- The list of the hours to not winning coins (02h00 -> 11h59 : reprise à 12h00)
-- Pendant ces heures le compteur VIP est en pause, rien n'est perdu.
SBuy.Config.NotWinningHours = {
    ["02"] = true,
    ["03"] = true,
    ["04"] = true,
    ["05"] = true,
    ["06"] = true,
    ["07"] = true,
    ["08"] = true,
    ["09"] = true,
    ["10"] = true,
    ["11"] = true
}

-- Couleur du trait de chaque notif, par type
SBuy.Config.ListColorsTypes = {
    [0] = Color(46, 230, 168),  -- general / info  (vert sunset)
    [1] = Color(255, 93, 108),  -- error           (rouge)
    [2] = Color(55, 138, 221),  -- undo            (bleu)
    [3] = Color(255, 194, 75),  -- hint            (or)
    [4] = Color(255, 122, 72)   -- cleanup         (orange)
}

-- Nom de chaque type. Plus affiché depuis les notifs « Épuré trait » du 13/12/2026 (gardé pour mémoire).
SBuy.Config.ListLabelsTypes = {
    [0] = "Info",      -- le type vert est le fourre-tout générique => libellé neutre
    [1] = "Erreur",
    [2] = "Annulé",
    [3] = "Astuce",
    [4] = "Nettoyage"
}

-- Correction centralisée des notifs mal typées par un addon/DarkRP.
-- Clé = bout de texte (recherche littérale, sans motif), valeur = type forcé (0-4).
-- Pratique quand le type est imposé par le cœur DarkRP ou un framework qu'on ne peut pas éditer.
-- ATTENTION : forcer le type change aussi la COULEUR (type 0 = vert, 1 = rouge, etc.).
SBuy.Config.NotifyTypeRemap = {
    ["salaire a été multiplier"] = 0, -- salaire (jfsr -> payday DarkRP) envoyé en "nettoyage" => repassé en "info"
}

-- Couleurs des notifications (sans fond depuis le 13/12/2026 : seul le texte a une couleur)
SBuy.Config.NotifyColors = {
    cMessage    = Color(238, 240, 255)      -- texte du message
}

-- Largeur maximale du texte d'une notification, au-delà il passe à la ligne (px, réf. 1920x1080)
SBuy.Config.NotifyWidth = 560

-- Nombre maximum de notifications à l'écran (les plus anciennes s'effacent pour laisser la place)
SBuy.Config.NotifyMax = 6

-- Position des notifications : coin haut-gauche, sous le rappel des touches (marges en px, réf. 1920x1080)
SBuy.Config.PosNotifys = {
    iMarginX = 25, -- distance depuis le bord gauche (aligné sur le rappel des touches)
    iMarginY = 70  -- distance depuis le haut de l'écran
}]=])
A("addons/opti_sunset_f1menu/lua/","sunset_f1menu/sh_constants.lua",[=[
-- Icons list
SBuy.Constants["mIcons"] = {

    ["menu"] = Material("materials/sbuy/others/menu.png", "smooth"),
    ["rect"] = Material("materials/sbuy/others/rect.png", "smooth"),
    ["suitcase_off"] = Material("materials/sbuy/off/suitcase_off.png", "smooth"),
    ["suitcase_on"] = Material("materials/sbuy/on/suitcase_on.png", "smooth"),
    ["suitcase_white"] = Material("materials/sbuy/others/suitcase_white.png", "smooth"),
    ["box_off"] = Material("materials/sbuy/off/box_off.png", "smooth"),
    ["box_on"] = Material("materials/sbuy/on/box_on.png", "smooth"),
    ["weapon_off"] = Material("materials/sbuy/off/weapon_off.png", "smooth"),
    ["weapon_on"] = Material("materials/sbuy/on/weapon_on.png", "smooth"),
    ["reload_off"] = Material("materials/sbuy/off/reload_off.png", "smooth"),
    ["reload_on"] = Material("materials/sbuy/on/reload_on.png", "smooth"),
    ["shop_off"] = Material("materials/sbuy/off/shop_off.png", "smooth"),
    ["shop_on"] = Material("materials/sbuy/on/shop_on.png", "smooth"),
    ["pricebut_off"] = Material("materials/sbuy/off/pricebut_off.png", "smooth"),
    ["pricebut_on"] = Material("materials/sbuy/on/pricebut_on.png", "smooth"),
    ["buy_button"] = Material("materials/sbuy/buttons/buy_button.png", "smooth"),
    ["buy_text"] = Material("materials/sbuy/buttons/buy.png", "smooth"),
    ["content_case"] = Material("materials/sbuy/others/content_case.png"),
    ["cas_def"] = Material("materials/sbuy/cases/default.png", "smooth"),
    ["cas_ak"] = Material("materials/sbuy/cases/ak.png", "smooth"),
    ["models_off"] = Material("materials/sbuy/off/models_off.png", "smooth"),
    ["models_on"] = Material("materials/sbuy/on/models_on.png", "smooth"),
    ["1"] = Material("materials/sbuy/rare/commun.png", "smooth"),
    ["2"] = Material("materials/sbuy/rare/rare.png", "smooth"),
    ["3"] = Material("materials/sbuy/rare/high-rare.png", "smooth"),
    ["4"] = Material("materials/sbuy/rare/notnormal.png", "smooth"),
    ["5"] = Material("materials/sbuy/rare/epique.png", "smooth"),
    ["share"] = Material("materials/sbuy/others/send.png", "smooth"),
    ["replay_off"] = Material("materials/sbuy/off/replay_off.png", "smooth"),
    ["replay_on"] = Material("materials/sbuy/on/replay_on.png", "smooth"),
    ["inv_off"] = Material("materials/sbuy/off/inv_off.png", "smooth"),
    ["inv_on"] = Material("materials/sbuy/on/inv_on.png", "smooth"),
    ["sell_off"] = Material("materials/sbuy/off/sell_off.png", "smooth"),
    ["sell_on"] = Material("materials/sbuy/on/sell_on.png", "smooth"),
    ["sell_text"] = Material("materials/sbuy/buttons/sell_text.png", "smooth"),
    ["closebut"] = Material("materials/sbuy/others/cross.png", "smooth"),
    ["gemmes"] = Material("materials/sbuy/others/gemmes.png", "smooth"),
    ["refresh"] = Material("materials/sbuy/others/refresh.png", "smooth"),
    ["caddie"] = Material("materials/sbuy/others/caddie.png", "smooth"),
    ["discount"] = Material("materials/sbuy/others/promo.png", "alphatest smooth")

}

-- Query allowed types
SBuy.Constants["sQueryTypes"] = {
	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true
}

]=])
A("addons/opti_sunset_f1menu/lua/","sunset_f1menu/shared/sh_functions.lua",[=[
-- Get a const from the constants
function SBuy:GetConst(sCategory, sName)
    return self.Constants[sCategory or "cColors"][sName or "black_bg1"]
end

-- Get a material from the constants
function SBuy:GetMaterial(sName)
    return self:GetConst("mIcons", sName or "background")
end

-- Get a QueryType from the constants
function SBuy:GetQueryType(sName)
    return self:GetConst("sQueryTypes", sName or "string")
end

-- Check if the LocalPlayer own the item or not by his id
function SBuy:IsOwnedPackage(iPackageId)

    if not isnumber(iPackageId) then return end

    for iTableId, t in ipairs(SBuy.tStoreInventory or {}) do
        if tonumber(t.packageid) == iPackageId then return true end
    end

    return false

end]=])
A("addons/opti_sunset_f1menu/lua/","sunset_f1menu/shared/sh_meta.lua",[=[
local PLAYER = FindMetaTable("Player")

-- Get the suncoins amount
function PLAYER:GetSunCoins()
    return self:GetLocalNWVar("SBuy:SunsetCoins", 0)
end]=])

