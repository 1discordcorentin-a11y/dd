-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_e148a9db37d7.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_visuel/lua/","sunseteasy_visuel/cl_options.lua",[=[
--[[
    Sunset EasyRP - VISUEL
    cl_options.lua : entree dans l'onglet "Options" du spawnmenu (menu Q),
    categorie generique "EasyRP Option" (comme la radio et le piano).

    Le joueur y trouve l'essentiel (couper / doser / ouvrir l'outil) ;
    le reglage fin se fait dans le menu !visuel.
]]--

hook.Add("AddToolMenuCategories", "SunsetVisuel_OptionsCategory", function()
    spawnmenu.AddToolCategory("Options", "EasyRP Option", "EasyRP Option")
end)

hook.Add("PopulateToolMenu", "SunsetVisuel_OptionsMenu", function()
    spawnmenu.AddToolMenuOption(
        "Options",
        "EasyRP Option",
        "sunsetvisuel_filtres",     -- identifiant unique
        "Visuel - Filtres d'image", -- nom affiche
        "", "",
        function(panel)
            panel:ClearControls()

            panel:Help("Filtres d'image du serveur (saturation, bloom, nettete, " ..
                "vignette). Reglage PERSONNEL : il n'affecte que TOI.")

            panel:CheckBox("Activer les filtres visuels", "sunset_visuel_enabled")
            panel:ControlHelp("Decoche pour retrouver le rendu GMod d'origine.")

            local slider = panel:NumSlider("Intensite globale", "sunset_visuel_intensity", 0, 150, 0)
            if IsValid(slider) then
                slider:SetTooltip("0 % = aucun effet   |   100 % = reglage du serveur")
            end

            -- L'outil de reglage complet n'est propose qu'aux superadmin.
            if SunsetVisuel.IsAdmin() then
                local open = panel:Button("Ouvrir l'outil de reglage")
                if IsValid(open) then
                    open.DoClick = function()
                        RunConsoleCommand(SunsetVisuel.Config.ConCommand)
                    end
                end
            end

            local reset = panel:Button("Revenir a la config du serveur")
            if IsValid(reset) then
                reset.DoClick = function()
                    SunsetVisuel.Reset()
                end
            end
        end
    )
end)
]=])
A("addons/sunseteasy_visuel/lua/","sunseteasy_visuel/sh_config.lua",[=[
--[[
    Sunset EasyRP - VISUEL
    sh_config.lua : CONFIG UNIVERSELLE + description des reglages.

    ---------------------------------------------------------------------
    C'est LE fichier a editer pour changer le rendu de tout le serveur.
    La table Config.Default ci-dessous est la config appliquee a TOUS les
    joueurs qui n'ont rien touche. Le menu en jeu (!visuel) permet de
    regler chaque valeur en direct, puis d'exporter le resultat au format
    exact de cette table ("Exporter la config") : il n'y a plus qu'a coller
    le bloc renvoye a la place de Config.Default.
    ---------------------------------------------------------------------
]]--

SunsetVisuel = SunsetVisuel or {}
SunsetVisuel.Config = SunsetVisuel.Config or {}

local C = SunsetVisuel.Config

-- =====================================================================
--  1) ACCES / OUVERTURE
-- =====================================================================

-- Commandes de chat qui ouvrent le menu (le message n'apparait pas dans le chat).
C.ChatCommands = { "!visuel", "/visuel", "!filtre", "!filtres" }

-- Commande console client equivalente.
C.ConCommand = "sunset_visuel"

-- L'outil de reglage (!visuel : tous les sliders + export) est reserve aux
-- SUPERADMIN, point. Les joueurs gardent seulement le menu
-- Q > Options > EasyRP Option pour couper ou doser les filtres.

-- true  = personne ne peut modifier son rendu, la config du serveur est imposee
--         (le joueur garde uniquement le droit de tout couper).
-- false = chaque joueur peut ajuster son propre rendu (sauvegarde en local).
C.ForceDefault = false

-- Force "mat_hdr_level 0" chez le client : le HDR de GMod (auto-exposition qui
-- assombrit / eblouit tout seul) est mal fait et se bagarre avec les filtres.
-- Le bloom de l'addon (DrawBloom) est un post-process ecran, il continue de
-- fonctionner sans HDR.
-- Note : la valeur est bien poussee des le chargement, mais le moteur ne la
-- prend completement en compte qu'au chargement de map suivant.
C.ForceNoHDR = true

-- =====================================================================
--  2) CONFIG UNIVERSELLE (valeurs par defaut de TOUS les joueurs)
-- =====================================================================
--  Unites internes (celles passees aux fonctions GMod) :
--    saturation/contrast : 1 = neutre
--    brightness          : 0 = neutre
--    temperature         : -50 (froid/bleu) .. 0 .. +50 (chaud/orange)
--    tint*               : teinte additionnelle par canal, 0 = aucune
--  Le menu affiche tout en % : c'est juste de la cosmetique d'affichage.

-- Reglage valide en jeu le 26/08/2026 (export du menu !visuel).
C.Default = {
    enabled         = true,   -- filtres actives pour TOUT LE MONDE par defaut
    intensity       = 0.86,   -- dosage global

    -- --- Couleur (DrawColorModify) -------------------------------------
    saturation      = 1.3,
    contrast        = 1.04,
    brightness      = 0.02,
    temperature     = 1,
    tintR           = 0,
    tintG           = 0,
    tintB           = 0,

    -- --- Bloom (DrawBloom) ---------------------------------------------
    bloom           = true,
    bloomMultiply   = 0.22,
    bloomDarken     = 0.82,
    bloomSize       = 5,
    bloomPasses     = 1,
    bloomR          = 1,
    bloomG          = 0.96,
    bloomB          = 0.9,

    -- --- Nettete (DrawSharpen) -----------------------------------------
    -- SUNSET PERF 24/09/2026 : sharpen desactive par defaut (une copie d'ecran +
    -- une passe plein ecran de moins par image). Un joueur qui a sauvegarde son
    -- propre choix (menu !visuel, fichier data local) le garde : seules les
    -- valeurs jamais touchees suivent ce defaut.
    sharpen         = false,
    sharpenContrast = 0.37,
    sharpenDistance = 0.07,

    -- --- Vignette (maison, dessinee sous le HUD) ------------------------
    vignette        = false,
    vignetteAlpha   = 0.36,
    vignetteSize    = 0.07,

    -- --- Rayons de soleil (DrawSunbeams) --------------------------------
    sunbeams        = false,
    sunMultiply     = 0.66,
    sunDarken       = 0.26,
    sunSize         = 0.16,

    -- --- Flou de mouvement (DrawMotionBlur) ------------------------------
    motionblur      = false,
    mbAdd           = 0.12,
    mbDraw          = 1,
    mbDelay         = 0.008,
}

-- =====================================================================
--  3) DESCRIPTION DES REGLAGES (menu + bornes + export)
-- =====================================================================
--  Une seule source de verite : le menu, le clamp, le dosage global et
--  l'export sont tous generes a partir de cette liste.
--    min/max      : en unites d'AFFICHAGE (ce que voit le joueur)
--    scale        : affichage -> valeur interne (interne = affichage * scale)
--    neutral      : valeur interne "aucun effet" (dosage global)
--    blend        : true = le slider "Intensite" agit sur ce reglage
--    adv          : true = visible seulement en mode "reglages avances"

SunsetVisuel.Params = {
    -- Couleur
    { key = "saturation",  group = "couleur", label = "Saturation",  min = 0,   max = 200, scale = 0.01, unit = "%", neutral = 1, blend = true,
      help = "Vivacite des couleurs. 100 % = rendu GMod d'origine." },
    { key = "contrast",    group = "couleur", label = "Contraste",   min = 50,  max = 150, scale = 0.01, unit = "%", neutral = 1, blend = true },
    { key = "brightness",  group = "couleur", label = "Luminosite",  min = -40, max = 40,  scale = 0.01, unit = "",  neutral = 0, blend = true },
    { key = "temperature", group = "couleur", label = "Temperature", min = -50, max = 50,  scale = 1,    unit = "",  neutral = 0, blend = true,
      help = "Negatif = image froide (bleutee), positif = chaude (orangee)." },
    { key = "tintR", group = "couleur", label = "Teinte rouge", min = 0, max = 40, scale = 0.01, unit = "%", neutral = 0, blend = true, adv = true },
    { key = "tintG", group = "couleur", label = "Teinte verte", min = 0, max = 40, scale = 0.01, unit = "%", neutral = 0, blend = true, adv = true },
    { key = "tintB", group = "couleur", label = "Teinte bleue", min = 0, max = 40, scale = 0.01, unit = "%", neutral = 0, blend = true, adv = true },

    -- Bloom
    { key = "bloomMultiply", group = "bloom", label = "Intensite",      min = 0, max = 300, scale = 0.01, unit = "%",  neutral = 0, blend = true,
      help = "Force de la lueur sur les zones claires." },
    { key = "bloomDarken",   group = "bloom", label = "Seuil (darken)", min = 0, max = 150, scale = 0.01, unit = "%",  neutral = 1, blend = false,
      help = "Plus c'est haut, moins de zones deviennent lumineuses." },
    { key = "bloomSize",     group = "bloom", label = "Rayon",          min = 1, max = 30,  scale = 1,    unit = "px", neutral = 9, blend = false },
    { key = "bloomPasses",   group = "bloom", label = "Passes",         min = 1, max = 3,   scale = 1,    unit = "",   neutral = 1, blend = false, adv = true,
      help = "Cout GPU : garder 1 sur un serveur RP charge." },
    { key = "bloomR", group = "bloom", label = "Lueur rouge", min = 0, max = 100, scale = 0.01, unit = "%", neutral = 1, blend = false, adv = true },
    { key = "bloomG", group = "bloom", label = "Lueur verte", min = 0, max = 100, scale = 0.01, unit = "%", neutral = 1, blend = false, adv = true },
    { key = "bloomB", group = "bloom", label = "Lueur bleue", min = 0, max = 100, scale = 0.01, unit = "%", neutral = 1, blend = false, adv = true },

    -- Nettete
    { key = "sharpenContrast", group = "nettete", label = "Force", min = 0, max = 200, scale = 0.01, unit = "%", neutral = 0, blend = true },
    { key = "sharpenDistance", group = "nettete", label = "Rayon", min = 0, max = 300, scale = 0.01, unit = "%", neutral = 0, blend = false,
      help = "Au-dela de ~150 % l'image devient bruitee." },

    -- Vignette
    { key = "vignetteAlpha", group = "vignette", label = "Opacite", min = 0, max = 100, scale = 0.01, unit = "%", neutral = 0,    blend = true },
    { key = "vignetteSize",  group = "vignette", label = "Largeur", min = 5, max = 60,  scale = 0.01, unit = "%", neutral = 0.28, blend = false },

    -- Rayons de soleil
    { key = "sunMultiply", group = "soleil", label = "Intensite", min = 0, max = 200, scale = 0.01, unit = "%", neutral = 0,    blend = true },
    { key = "sunDarken",   group = "soleil", label = "Seuil",     min = 0, max = 100, scale = 0.01, unit = "%", neutral = 0.95, blend = false },
    { key = "sunSize",     group = "soleil", label = "Taille",    min = 0, max = 50,  scale = 0.01, unit = "%", neutral = 0.12, blend = false },

    -- Flou de mouvement
    { key = "mbAdd",   group = "flou", label = "Trainee", min = 0, max = 100, scale = 0.01,  unit = "%",  neutral = 0,     blend = true },
    { key = "mbDraw",  group = "flou", label = "Opacite", min = 0, max = 100, scale = 0.01,  unit = "%",  neutral = 1,     blend = false, adv = true },
    { key = "mbDelay", group = "flou", label = "Delai",   min = 0, max = 50,  scale = 0.001, unit = "ms", neutral = 0.008, blend = false, adv = true },
}

-- Groupes affiches dans le menu (ordre = ordre d'affichage).
-- toggle = cle booleenne de Config.Default qui allume/coupe tout le groupe.
SunsetVisuel.Groups = {
    { id = "couleur",  label = "Couleur",           toggle = nil,          icon = "C" },
    { id = "bloom",    label = "Bloom",             toggle = "bloom",      icon = "B",
      note = "Effet le plus couteux en FPS." },
    { id = "nettete",  label = "Nettete",           toggle = "sharpen",    icon = "N" },
    { id = "vignette", label = "Vignette",          toggle = "vignette",   icon = "V" },
    { id = "soleil",   label = "Rayons de soleil",  toggle = "sunbeams",   icon = "S",
      note = "Visible seulement en exterieur, soleil a l'ecran." },
    { id = "flou",     label = "Flou de mouvement", toggle = "motionblur", icon = "F",
      note = "Desactive par defaut : beaucoup de joueurs n'aiment pas." },
}

-- =====================================================================
--  4) PRESETS (boutons du menu). Valeurs PARTIELLES fusionnees au defaut.
-- =====================================================================
SunsetVisuel.Presets = {
    { id = "neutre", label = "Neutre", values = {
        saturation = 1, contrast = 1, brightness = 0, temperature = 0,
        tintR = 0, tintG = 0, tintB = 0,
        bloom = false, sharpen = false, vignette = false, sunbeams = false, motionblur = false,
    } },
    { id = "leger", label = "Leger", values = {
        saturation = 1.06, contrast = 1.02, brightness = 0, temperature = 3,
        bloom = false, sharpen = true, sharpenContrast = 0.35, sharpenDistance = 0.6,
        vignette = true, vignetteAlpha = 0.1, sunbeams = false, motionblur = false,
    } },
    { id = "sunset", label = "Sunset", values = {} }, -- = Config.Default
    { id = "cinema", label = "Cinema", values = {
        saturation = 1.05, contrast = 1.14, brightness = -0.02, temperature = 9,
        bloom = true, bloomDarken = 0.8, bloomMultiply = 1.0, bloomSize = 12,
        sharpen = true, sharpenContrast = 0.4, sharpenDistance = 0.7,
        vignette = true, vignetteAlpha = 0.3, vignetteSize = 0.34,
        sunbeams = false, motionblur = false,
    } },
    { id = "vif", label = "Vif", values = {
        saturation = 1.32, contrast = 1.1, brightness = 0.02, temperature = 8,
        bloom = true, bloomDarken = 0.68, bloomMultiply = 1.5, bloomSize = 10,
        sharpen = true, sharpenContrast = 0.9, sharpenDistance = 0.8,
        vignette = true, vignetteAlpha = 0.14, sunbeams = false, motionblur = false,
    } },
}
]=])
A("addons/sunseteasy_zonegf/lua/","sunseteasy_zonegf/cl_hud.lua",[=[
--[[
    SunsetEasyRP - Zone GF
    HUD bas-droite (DHTML) affiche tant qu'on est dans la zone GF.

    Badge "LOBBY GLOBAL" + nb de joueurs, et barre KILLS / DEATHS / K/D RATIO
    (totaux persistants, pousses par le serveur via "ZoneGF:HUD" a chaque
    kill/mort/entree/sortie -- pas de repaint par frame, le DHTML est statique).
]]--

ZoneGF = ZoneGF or {}

local sHudHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
  --txt:#eef0ff;--muted:#9aa0c3;--stroke:rgba(255,255,255,.08);
  --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;background:transparent;color:var(--txt);display:flex;align-items:flex-end;justify-content:flex-end}
#wrap{display:flex;flex-direction:column;align-items:flex-end;animation:slide .35s ease}
@keyframes slide{from{opacity:0;transform:translateX(3vh)}to{opacity:1;transform:none}}
#top{display:flex;align-items:center}
#badge{background:var(--grad);color:#fff;font-weight:800;font-size:12.5vh;letter-spacing:.18em;text-transform:uppercase;padding:6vh 13vh 5vh;border-radius:5vh 5vh 0 0;box-shadow:0 2vh 8vh rgba(255,99,79,.3)}
#cnt{display:flex;align-items:center;gap:4vh;color:#fff;font-weight:800;font-size:12vh;margin-left:7vh;text-shadow:0 1vh 4vh rgba(0,0,0,.6)}
#cnt svg{width:13vh;height:13vh}
#bar{display:flex;align-items:stretch;background:rgba(10,13,28,.88);border:1px solid var(--stroke);border-radius:5vh 0 5vh 5vh;overflow:hidden}
.st{display:flex;flex-direction:column;align-items:center;justify-content:center;padding:7vh 15vh 8vh}
.st b{font-size:29vh;font-weight:800;line-height:1.05;white-space:nowrap}
.st span{font-size:9vh;color:var(--muted);font-weight:800;letter-spacing:.16em;text-transform:uppercase;margin-top:1.5vh;white-space:nowrap}
.st.kd b{background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
.sep{width:1px;background:var(--stroke);margin:8vh 0}
#hint{margin-top:3.5vh;font-size:9vh;font-weight:700;color:var(--muted);text-shadow:0 1vh 4vh rgba(0,0,0,.7)}
#hint b{color:#ff7a48}
</style>
</head>
<body>
<div id="wrap">
  <div id="top">
    <div id="badge">Zone GF</div>
    <div id="cnt"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/></svg><span id="cv">0</span></div>
  </div>
  <div id="bar">
    <div class="st"><b id="k">0</b><span>Kills</span></div>
    <div class="sep"></div>
    <div class="st"><b id="d">0</b><span>Deaths</span></div>
    <div class="sep"></div>
    <div class="st kd"><b id="r">0.00</b><span>K/D Ratio</span></div>
  </div>
  <div id="hint">Appuie sur <b>F4</b> pour quitter la Zone GF</div>
</div>
<script>
window.ZGFHud=function(t){
  var k=t.kills||0,d=t.deaths||0;
  document.getElementById('cv').textContent=t.count||0;
  document.getElementById('k').textContent=k;
  document.getElementById('d').textContent=d;
  document.getElementById('r').textContent=(d>0?k/d:k).toFixed(2);
};
</script>
</body>
</html>]==]

-- Cree (ou retourne) le panel HUD
local function ensurePanel()
    if IsValid(ZoneGF.vHUD) then return ZoneGF.vHUD end

    local iH = math.Round(ScrH() * 0.115)
    local iW = math.Round(iH * 4.8)
    local iM = math.Round(ScrH() * 0.015)

    local vHUD = vgui.Create("DHTML")
    vHUD:SetSize(iW, iH)
    vHUD:SetPos(ScrW() - iW - iM, ScrH() - iH - iM)
    vHUD:SetMouseInputEnabled(false)
    vHUD:SetKeyBoardInputEnabled(false)
    vHUD:SetHTML(sHudHTML)

    ZoneGF.vHUD = vHUD
    return vHUD
end

local function pushHud(sJson)
    local vHUD = ensurePanel()
    -- sJson vient du serveur (TableToJSON) : injection JS directe sure
    vHUD:QueueJavascript("window.ZGFHud && ZGFHud(" .. sJson .. ");")
end

-- Client 32 bits (SunsetUI) : HUD dessiné en HUDPaint, sans DHTML (un
-- navigateur Chromium gardé en vie tant qu'on est en zone = crash mémoire)
local function UseLua()
    return SunsetUI and SunsetUI.UseLua()
end

net.Receive("ZoneGF:HUD", function()
    local sJson = net.ReadString()
    ZoneGF.sHudData = sJson
    if UseLua() then
        ZoneGF.tHudLua = util.JSONToTable(sJson) or {}
        if IsValid(ZoneGF.vHUD) then ZoneGF.vHUD:Remove() end
        ZoneGF.vHUD = nil
        return
    end
    pushHud(sJson)
end)

-- Version Lua : mêmes proportions que le HTML (unités en % de la hauteur du HUD)
local cBarBg = Color(10, 13, 28, 224)
local cHintShadow = Color(0, 0, 0, 160)

local function DrawStat(sValue, sLabel, x, y, w, fNum, fLab, cNum, vh)
    local SUI = SunsetUI
    draw.SimpleText(sValue, fNum, x + w / 2, y + 7 * vh, cNum, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(sLabel, fLab, x + w / 2, y + 7 * vh + draw.GetFontHeight(fNum) + 1.5 * vh, SUI.Col.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

hook.Add("HUDPaint", "ZoneGF:HUDLua", function()
    local t = ZoneGF.tHudLua
    if not t or not UseLua() then return end

    local SUI = SunsetUI
    local C = SUI.Col
    local iH = math.Round(ScrH() * 0.115)
    local vh = iH / 100
    local iM = math.Round(ScrH() * 0.015)
    local xR, yB = ScrW() - iM, ScrH() - iM

    local fNum, fLab = SUI.Font("Bold", 1.7), SUI.Font("Bold", 0.55)
    local fBadge, fHint = SUI.Font("Bold", 0.75), SUI.Font("SemiBold", 0.6)

    -- Indication tout en bas
    local sHintA, sHintKey, sHintB = "Appuie sur ", "F4", " pour quitter la Zone GF"
    local wB = SUI.TextSize(sHintB, fHint)
    local wK = SUI.TextSize(sHintKey, fHint)
    local wA = SUI.TextSize(sHintA, fHint)
    local iHintH = draw.GetFontHeight(fHint)
    local yHint = yB - iHintH
    draw.SimpleText(sHintB, fHint, xR, yHint, C.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText(sHintKey, fHint, xR - wB, yHint, C.Acc2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText(sHintA, fHint, xR - wB - wK, yHint, C.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    -- Barre Kills | Deaths | K/D
    local iK, iD = tonumber(t.kills) or 0, tonumber(t.deaths) or 0
    local tStats = {
        { tostring(iK), "KILLS" },
        { tostring(iD), "DEATHS" },
        { string.format("%.2f", iD > 0 and iK / iD or iK), "K/D RATIO" },
    }
    local iStatW = 0
    for _, s in ipairs(tStats) do
        iStatW = math.max(iStatW, SUI.TextSize(s[1], fNum), SUI.TextSize(s[2], fLab))
    end
    iStatW = iStatW + 30 * vh
    local iBarW = iStatW * 3 + 2
    local iBarH = 7 * vh + draw.GetFontHeight(fNum) + 1.5 * vh + draw.GetFontHeight(fLab) + 8 * vh
    local xBar, yBar = xR - iBarW, yHint - 3.5 * vh - iBarH
    local r = math.Round(5 * vh)
    draw.RoundedBoxEx(r, xBar, yBar, iBarW, iBarH, cBarBg, true, false, true, true)
    for i, s in ipairs(tStats) do
        local x = xBar + (i - 1) * (iStatW + 1)
        DrawStat(s[1], s[2], x, yBar, iStatW, fNum, fLab, i == 3 and C.Acc2 or C.Txt, vh)
        if i < 3 then
            surface.SetDrawColor(C.Stroke)
            surface.DrawRect(x + iStatW, yBar + 8 * vh, 1, iBarH - 16 * vh)
        end
    end

    -- Ligne du haut : badge "ZONE GF" + nombre de joueurs
    local sCount = tostring(tonumber(t.count) or 0)
    local wCount = SUI.TextSize(sCount, fBadge)
    local iIco = math.Round(13 * vh)
    local yTop = yBar
    draw.SimpleText(sCount, fBadge, xR, yTop - 2 * vh, C.White, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    SUI.DrawIcon("users", xR - wCount - 4 * vh - iIco, yTop - 2 * vh - draw.GetFontHeight(fBadge) / 2 - iIco / 2, iIco, C.White)

    local sBadge = "ZONE GF"
    local wBadge = SUI.TextSize(sBadge, fBadge) + 26 * vh
    local hBadge = draw.GetFontHeight(fBadge) + 11 * vh
    local xBadge = xR - wCount - 4 * vh - iIco - 7 * vh - wBadge
    SUI.Gradient(r, xBadge, yTop - hBadge, wBadge, hBadge, C.Acc2, C.Acc1, C.Acc3, { true, true, false, false })
    draw.SimpleText(sBadge, fBadge, xBadge + wBadge / 2, yTop - hBadge / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- Watcher : enleve le HUD en sortant de zone, le recree si besoin en zone
-- (ex: ecran redimensionne). Throttle 0.5s, cout nul.
local nextCheck = 0
hook.Add("Think", "ZoneGF:HUDWatch", function()
    if CurTime() < nextCheck then return end
    nextCheck = CurTime() + 0.5

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local bInZone = lp:GetNWBool("ZoneGF:InZone", false)

    if not bInZone then
        if IsValid(ZoneGF.vHUD) then ZoneGF.vHUD:Remove() end
        ZoneGF.vHUD = nil
        ZoneGF.sHudData = nil
        ZoneGF.tHudLua = nil
        return
    end

    -- Version Lua (32 bits) : les données arrivent déjà décodées, pas de panel
    if UseLua() then
        if ZoneGF.sHudData and not ZoneGF.tHudLua then
            ZoneGF.tHudLua = util.JSONToTable(ZoneGF.sHudData) or {}
        end
        return
    end

    if ZoneGF.sHudData and not IsValid(ZoneGF.vHUD) then
        pushHud(ZoneGF.sHudData)
    end
end)

-- Recree a la bonne taille si la resolution change
hook.Add("OnScreenSizeChanged", "ZoneGF:HUDResize", function()
    if IsValid(ZoneGF.vHUD) then ZoneGF.vHUD:Remove() end
    ZoneGF.vHUD = nil
end)
]=])
A("addons/sunseteasy_zonegf/lua/","sunseteasy_zonegf/cl_killcam.lua",[=[
--[[
    SunsetEasyRP - Zone GF
    Killcam (client)

    A la mort en zone GF : vue 3e personne sur le tueur (sinon sur le lieu de
    mort) pendant ZoneGF.Config.KillcamTime, puis le serveur respawn. Pas
    d'ecran de coma medicmod (court-circuite via le NWBool ZoneGF:InZone).
]]--

ZoneGF = ZoneGF or {}

surface.CreateFont("ZoneGF:KCBig", {
    font = "Montserrat", size = 46, weight = 800, antialias = true, extended = true,
})
surface.CreateFont("ZoneGF:KCSmall", {
    font = "Montserrat", size = 24, weight = 700, antialias = true, extended = true,
})

local function killcamActive(lp)
    return IsValid(lp) and not lp:Alive() and lp:GetNWFloat("ZoneGF:KillcamUntil", 0) > CurTime()
end

-- Camera : on cadre le tueur (ou le lieu de mort)
hook.Add("CalcView", "ZoneGF:Killcam", function(ply, pos, angles, fov)
    if not killcamActive(ply) then return end

    local view = { fov = fov, drawviewer = false }
    local killer = ply:GetNWEntity("ZoneGF:Killer")

    if IsValid(killer) and killer:IsPlayer() and killer ~= ply then
        local vTarget = killer:EyePos()
        local aKiller = killer:EyeAngles()
        local vCam = vTarget + aKiller:Forward() * 120 + aKiller:Up() * 16 + aKiller:Right() * 12
        view.origin = vCam
        view.angles = (vTarget - vCam):Angle()
    else
        local vDeath = ply:GetNWVector("ZoneGF:DeathPos", ply:GetPos())
        local vCam = vDeath + Vector(70, 70, 95)
        view.origin = vCam
        view.angles = (vDeath - vCam):Angle()
    end

    return view
end)

-- HUD : "Elimine par X" + compte a rebours du respawn
hook.Add("HUDPaint", "ZoneGF:KillcamHUD", function()
    local lp = LocalPlayer()
    if not killcamActive(lp) then return end

    local killer = lp:GetNWEntity("ZoneGF:Killer")
    local sName = (IsValid(killer) and killer:IsPlayer() and killer ~= lp) and killer:Nick() or nil
    local iLeft = math.max(0, math.ceil(lp:GetNWFloat("ZoneGF:KillcamUntil", 0) - CurTime()))

    local cx = ScrW() * 0.5
    local y  = ScrH() * 0.78

    if sName then
        draw.SimpleTextOutlined("ÉLIMINÉ PAR", "ZoneGF:KCSmall", cx, y,
            Color(255, 150, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        draw.SimpleTextOutlined(sName, "ZoneGF:KCBig", cx, y + 36,
            Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
    else
        draw.SimpleTextOutlined("ÉLIMINÉ", "ZoneGF:KCBig", cx, y + 20,
            Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
    end

    draw.SimpleTextOutlined(("Réapparition dans %d…"):format(iLeft), "ZoneGF:KCSmall", cx, y + 82,
        Color(255, 209, 179), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end)
]=])
A("addons/sunseteasy_zonegf/lua/","sunseteasy_zonegf/cl_marker.lua",[=[
--[[
    SunsetEasyRP - Zone GF
    Ouverture du menu (client)

    L'entree de la zone se fait via le PNJ "sunseteasy_zonegf_npc" : appuyer sur E
    dessus -> net ZoneGF:OpenMenu (cf. son init.lua). On recoit ici l'ordre
    d'ouverture du menu. (L'ancien totem 3D au sol a ete remplace par le PNJ.)
]]--

ZoneGF = ZoneGF or {}

net.Receive("ZoneGF:OpenMenu", function()
    ZoneGF:OpenMenu()
end)
]=])
A("addons/sunseteasy_zonegf/lua/","sunseteasy_zonegf/cl_menu.lua",[=[
--[[
    SunsetEasyRP - Zone GF
    Menu DHTML (thème Sunset F4, structure calquee sur les screens Gunfight)

    Sidebar : LOBBIES / CLASSEMENT GLOBAL / CLASSEMENT K/D + bouton FERMER.
    Pas de creation de lobby : uniquement le Lobby Global (cap config).

    Pattern identique au F4 : HTML/CSS/JS en long-string, payload pousse en
    chunks via QueueJavascript, bridge JS->Lua "gmod.*".
]]--

ZoneGF = ZoneGF or {}

local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
}

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
  --bg0:#0a0d1c;--bg1:#0f1326;--bg2:#151a33;
  --card:rgba(255,255,255,.035);--card2:rgba(255,255,255,.07);
  --stroke:rgba(255,255,255,.08);--stroke2:rgba(255,255,255,.16);
  --txt:#eef0ff;--muted:#9aa0c3;--muted2:#6e7494;
  --acc1:#ffb155;--acc2:#ff7a48;--acc3:#ff4d6d;
  --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
  --green:#2ee6a8;--red:#ff5d6c;--gold:#ffc24b;--silver:#c9d4ef;--bronze:#e29a63;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent;display:flex;align-items:center;justify-content:center}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit;cursor:pointer;border:none;background:none;color:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}
#win{position:relative;z-index:1;width:72rem;height:46rem;display:flex;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:scale(.94)}100%{opacity:1;transform:scale(1)}}
#win:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}
#win:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-16rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}
body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #win{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:scale(.95)}}

/* ---------- Sidebar ---------- */
#side{width:16.5rem;flex-shrink:0;background:rgba(7,9,20,.55);border-right:1px solid var(--stroke);display:flex;flex-direction:column;padding:1.2rem;position:relative;z-index:2}
/* Logo serveur (meme PNG que le F4 : carre avec grandes marges transparentes
   haut/bas -> conteneur au ratio du contenu reel + object-fit:cover) */
#brand{display:flex;flex-direction:column;align-items:center;gap:.45rem;padding:.2rem .2rem .9rem;border-bottom:1px solid var(--stroke)}
#brand .logo{width:12rem;height:3.8rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;overflow:hidden}
#brand .logo img{width:100%;height:100%;object-fit:cover}
#brand .logo #brandIco{display:none}
#brand .logo.noimg{width:3.2rem;height:3.2rem;border-radius:.9rem;background:var(--grad);box-shadow:0 .4rem 1.2rem rgba(255,99,79,.4)}
#brand .logo.noimg #brandIco{display:flex}
#brand .logo svg{width:1.7rem;height:1.7rem;color:#fff}
#brand b{display:block;font-size:1.05rem;font-weight:800;letter-spacing:.18em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
#tabs{margin-top:1.1rem;display:flex;flex-direction:column;gap:.35rem}
.tab{display:flex;align-items:center;gap:.8rem;padding:.8rem .9rem;border-radius:.7rem;color:var(--muted);font-weight:800;font-size:.8rem;letter-spacing:.08em;text-transform:uppercase;cursor:pointer;transition:all .15s ease}
.tab svg{width:1.05rem;height:1.05rem}
.tab span{white-space:nowrap;overflow:hidden;text-overflow:ellipsis;line-height:1.25}
.tab:hover{color:var(--txt);background:var(--card2)}
.tab.on{color:#fff;background:var(--grad);box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
#closeWrap{margin-top:auto}
#closeBtn{width:100%;display:flex;align-items:center;justify-content:center;gap:.6rem;padding:.8rem;border-radius:.7rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:800;font-size:.8rem;letter-spacing:.12em;text-transform:uppercase;transition:all .15s ease}
#closeBtn:hover{background:rgba(255,93,108,.14);color:var(--red);border-color:rgba(255,93,108,.45)}
#closeBtn svg{width:.95rem;height:.95rem}

/* ---------- Main ---------- */
#main{flex:1;min-width:0;display:flex;flex-direction:column;position:relative;z-index:1}
#top{height:4.6rem;flex-shrink:0;display:flex;align-items:center;gap:1rem;padding:0 1.5rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015)}
#tabTitle{font-size:1.3rem;font-weight:800;letter-spacing:.06em;text-transform:uppercase;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#tabSub{margin-left:auto;font-size:.74rem;color:var(--muted2);font-weight:800;letter-spacing:.14em;text-transform:uppercase;white-space:nowrap}
#content{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;padding:1.2rem 1.5rem;position:relative}
::-webkit-scrollbar{width:.45rem;height:.45rem}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:1rem}
::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.25)}
.fadeIn{animation:fade .25s ease}
@keyframes fade{from{opacity:0;transform:translateY(.4rem)}to{opacity:1;transform:translateY(0)}}

/* ---------- Page Lobbies ---------- */
.lobbyRow{display:flex;align-items:center;gap:1rem;padding:.95rem 1.1rem;background:var(--card);border:1px solid var(--stroke);border-radius:1rem}
.lobbyRow .ico{width:2.7rem;height:2.7rem;border-radius:.8rem;background:var(--card2);border:1px solid var(--stroke);display:flex;align-items:center;justify-content:center;color:var(--acc2);flex-shrink:0}
.lobbyRow .ico svg{width:1.3rem;height:1.3rem}
.lobbyRow .tx{flex:1;min-width:0}
.lobbyRow .tx b{display:block;font-size:1rem;font-weight:800}
.lobbyRow .tx span{display:block;font-size:.76rem;color:var(--muted);font-weight:600;margin-top:.1rem}
.lobbyRow .cnt{display:flex;align-items:center;gap:.45rem;font-size:.9rem;font-weight:800;color:var(--txt);white-space:nowrap}
.lobbyRow .cnt svg{width:1rem;height:1rem;color:var(--muted)}
.lobbyRow .cnt em{font-style:normal;color:var(--muted2)}
.lobbyRow .cnt.full,.lobbyRow .cnt.full em{color:var(--red)}
.btnJoin{padding:.65rem 1.4rem;border-radius:.65rem;font-weight:800;font-size:.78rem;letter-spacing:.1em;text-transform:uppercase;background:transparent;border:1px solid rgba(255,122,72,.55);color:var(--acc2);transition:all .15s ease;flex-shrink:0}
.btnJoin:hover{background:var(--grad);border-color:transparent;color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
.btnJoin.leave{border-color:rgba(255,93,108,.5);color:var(--red)}
.btnJoin.leave:hover{background:rgba(255,93,108,.16);box-shadow:none;color:var(--red)}
.btnJoin.disabled{border-color:var(--stroke);color:var(--muted2);cursor:not-allowed}
.btnJoin.disabled:hover{background:transparent;box-shadow:none}
.secTitle{font-size:.68rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2);margin:1.3rem .2rem .6rem}
#inLobby{display:flex;flex-direction:column;gap:.45rem}
.pl{display:flex;align-items:center;gap:.7rem;padding:.55rem .7rem;background:var(--card);border:1px solid var(--stroke);border-radius:.7rem}
.pl .av{width:2rem;height:2rem;border-radius:50%;background:var(--grad);display:flex;align-items:center;justify-content:center;font-weight:800;font-size:.78rem;color:#fff;flex-shrink:0}
.pl .nm{flex:1;min-width:0;font-size:.85rem;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.pl .kd{font-size:.74rem;color:var(--muted);font-weight:700;flex-shrink:0}
.emptyBox{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.6rem;color:var(--muted2);font-size:.85rem;font-weight:600;padding:2.2rem 0}
.emptyBox svg{width:2.2rem;height:2.2rem;opacity:.4}

/* ---------- Classements ---------- */
table{width:100%;border-collapse:collapse}
thead th{position:sticky;top:-1.3rem;z-index:3;background:#11152b;font-size:.66rem;letter-spacing:.14em;text-transform:uppercase;color:var(--muted2);font-weight:800;text-align:left;padding:.6rem .8rem}
thead th.r{text-align:right}
tbody tr{border-top:1px solid rgba(255,255,255,.04)}
tbody tr:hover{background:rgba(255,255,255,.03)}
tbody tr.top{background:var(--card2)}
tbody tr.top:hover{background:rgba(255,255,255,.09)}
tbody tr.meRow{background:rgba(255,122,72,.10)}
tbody td{padding:.58rem .8rem;font-size:.86rem;font-weight:600;white-space:nowrap}
td.nm{font-weight:800;max-width:24rem;overflow:hidden;text-overflow:ellipsis}
td.r{text-align:right;font-weight:800}
td.val{color:var(--acc2)}
td.val .suf{font-size:.66rem;color:var(--muted2);font-weight:800;letter-spacing:.08em;margin-left:.45rem}
.rkW{display:inline-flex;align-items:center;gap:.45rem}
.rk{min-width:1.9rem;font-weight:800;font-size:.9rem;color:var(--muted)}
.rk.g1{color:var(--gold)}.rk.g2{color:var(--silver)}.rk.g3{color:var(--bronze)}
.medal{width:1.15rem;height:1.15rem;display:inline-flex}
.medal svg{width:100%;height:100%}

/* ---------- Pop-up choix du pack ---------- */
#kitOverlay{position:absolute;left:0;top:0;right:0;bottom:0;z-index:10;display:none;align-items:center;justify-content:center;background:rgba(5,7,16,.82)}
#kitOverlay.show{display:flex;animation:fade .2s ease}
#kitBox{width:52rem;background:linear-gradient(160deg,#161c3a,#0d1024);border:1px solid var(--stroke2);border-radius:1.2rem;padding:1.7rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6)}
#kitTitle{text-align:center;font-size:1.35rem;font-weight:800;letter-spacing:.03em;margin-bottom:.3rem}
#kitSub{text-align:center;font-size:.82rem;color:var(--muted);font-weight:600;margin-bottom:1.3rem}
#kitGrid{display:flex;gap:1rem}
.kit{flex:1;background:var(--card);border:1px solid var(--stroke);border-radius:1rem;padding:1.1rem;display:flex;flex-direction:column;cursor:pointer;transition:all .15s ease}
.kit:hover{border-color:transparent;box-shadow:0 0 0 2px var(--acc2),0 .6rem 1.6rem rgba(255,99,79,.3);transform:translateY(-.25rem)}
.kit .kn{font-size:.68rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2);margin-bottom:.8rem}
.kit ul{list-style:none;display:flex;flex-direction:column;gap:.5rem;flex:1}
.kit li{display:flex;align-items:center;gap:.6rem;font-size:.95rem;font-weight:700}
.kit li:before{content:'';width:.5rem;height:.5rem;border-radius:50%;background:var(--grad);flex-shrink:0}
.kit .karm{margin-top:1rem;font-size:.8rem;font-weight:800;color:var(--green)}
.kit.kit3 .karm{color:var(--muted)}
.kit .kgo{margin-top:1rem;text-align:center;padding:.6rem;border-radius:.6rem;background:var(--card2);font-weight:800;font-size:.74rem;letter-spacing:.1em;text-transform:uppercase;color:var(--muted);transition:all .15s ease}
.kit:hover .kgo{background:var(--grad);color:#fff;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.35)}
#kitCancel{display:block;margin:1.3rem auto 0;padding:.6rem 1.8rem;border-radius:.6rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:800;font-size:.76rem;letter-spacing:.1em;text-transform:uppercase;transition:all .15s ease}
#kitCancel:hover{color:var(--red);border-color:rgba(255,93,108,.4)}
</style>
</head>
<body>
<div id="dim"></div>
<div id="win">
  <div id="side">
    <div id="brand">
      <div class="logo" id="logoBox">
        <img src="__LOGO__" onerror="document.getElementById('logoBox').className='logo noimg';this.style.display='none';">
        <div id="brandIco"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="2.6"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/></svg></div>
      </div>
      <b>GUNFIGHT</b>
    </div>
    <div id="tabs">
      <div class="tab on" data-tab="lobbies" onclick="setTab('lobbies')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2l9 5-9 5-9-5 9-5z"/><path d="M3 12l9 5 9-5"/><path d="M3 17l9 5 9-5"/></svg><span>Lobbies</span></div>
      <div class="tab" data-tab="global" onclick="setTab('global')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0V4zM7 4H4v2a3 3 0 0 0 3 3M17 4h3v2a3 3 0 0 1-3 3"/></svg><span>Classement Global</span></div>
      <div class="tab" data-tab="kd" onclick="setTab('kd')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 17l6-6 4 4 8-8"/><path d="M14 7h7v7"/></svg><span>Classement K/D</span></div>
    </div>
    <div id="closeWrap">
      <button id="closeBtn" onclick="closeMenu()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M6 6l12 12M18 6L6 18"/></svg>Fermer</button>
    </div>
  </div>

  <div id="main">
    <div id="top"><div id="tabTitle">Lobbies disponibles</div><div id="tabSub"></div></div>
    <div id="content"></div>
  </div>

  <div id="kitOverlay">
    <div id="kitBox">
      <div id="kitTitle">Choisis ton équipement</div>
      <div id="kitSub">Tu garderas ce pack à chaque respawn tant que tu restes en zone</div>
      <div id="kitGrid">
        <div class="kit" onclick="pickKit(1)">
          <div class="kn">Pack 1</div>
          <ul><li>USP</li><li>UMP-45</li><li>G36</li></ul>
          <div class="karm">+ 100 armure</div>
          <div class="kgo">Choisir</div>
        </div>
        <div class="kit" onclick="pickKit(2)">
          <div class="kn">Pack 2</div>
          <ul><li>Colt 1911</li><li>P90</li><li>TAR-21</li></ul>
          <div class="karm">+ 100 armure</div>
          <div class="kgo">Choisir</div>
        </div>
        <div class="kit kit3" onclick="pickKit(3)">
          <div class="kn">Pack 3</div>
          <ul><li>Tes armes perms</li></ul>
          <div class="karm">Équipement inchangé</div>
          <div class="kgo">Choisir</div>
        </div>
      </div>
      <button id="kitCancel" onclick="closeKit()">Annuler</button>
    </div>
  </div>
</div>

<script>
var DATA = __PAYLOAD__;
var state = {tab:'lobbies'};

function snd(){try{gmod.PlaySound('click');}catch(e){}}
function esc(s){return String(s==null?'':s).replace(/[&<>"]/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c];});}
function initial(n){n=String(n||'?').trim();return esc((n.charAt(0)||'?').toUpperCase());}
function fmt(n){n=Math.round(n||0);return String(n).replace(/\B(?=(\d{3})+(?!\d))/g,' ');}
function kd(k,d){var r=d>0?k/d:k;return (r%1===0)?fmt(r):(Math.round(r*10)/10).toFixed(1);}

var MEDALS={
 1:'<svg viewBox="0 0 24 24" fill="#ffc24b"><path d="M5 3h14v2h2v3a4 4 0 0 1-4 4h-.35A6 6 0 0 1 13 15.65V18h3v3H8v-3h3v-2.35A6 6 0 0 1 7.35 12H7a4 4 0 0 1-4-4V5h2V3zm0 4v1a2 2 0 0 0 2 2V7H5zm14 0h-2v3a2 2 0 0 0 2-2V7z"/></svg>',
 2:'<svg viewBox="0 0 24 24" fill="#c9d4ef"><circle cx="12" cy="14" r="6"/><path d="M8 2h3l1.5 5L14 2h3l-3.5 7h-3L8 2z" opacity=".7"/></svg>',
 3:'<svg viewBox="0 0 24 24" fill="#e29a63"><circle cx="12" cy="14" r="6"/><path d="M8 2h3l1.5 5L14 2h3l-3.5 7h-3L8 2z" opacity=".7"/></svg>'
};

var TITLES={
 lobbies:['Lobbies disponibles',''],
 global:['Classement Global','Top 50 - Par nombre de kills'],
 kd:['Classement K/D','Top 50 - Par ratio kill/death']
};

function setTab(t){
  if(state.tab===t)return;
  snd();
  state.tab=t;
  var tabs=document.querySelectorAll('.tab');
  for(var i=0;i<tabs.length;i++)tabs[i].className='tab'+(tabs[i].getAttribute('data-tab')===t?' on':'');
  render(true);
}

function renderLobbies(d,you){
  var count=d.count||0,max=d.max||10,full=count>=max;
  var btnCls='btnJoin',btnTxt='Rejoindre';
  if(you.inZone){btnCls+=' leave';btnTxt='Quitter';}
  else if(full){btnCls+=' disabled';btnTxt='Complet';}

  var h='<div class="lobbyRow">'
    +'<div class="ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.5 2.6 3.9 5.7 3.9 9S14.5 18.4 12 21c-2.5-2.6-3.9-5.7-3.9-9S9.5 5.6 12 3z"/></svg></div>'
    +'<div class="tx"><b>Lobby Global</b><span>Lobby FFA ouvert à tous les joueurs</span></div>'
    +'<div class="cnt'+(full?' full':'')+'"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/></svg>'+count+' <em>/ '+max+'</em></div>'
    +'<button class="'+btnCls+'" onclick="toggleJoin()">'+btnTxt+'</button>'
    +'</div>';

  var lobby=d.lobby||[];
  h+='<div class="secTitle">Dans le lobby</div>';
  if(!lobby.length){
    h+='<div class="emptyBox"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/></svg>Personne dans la zone pour le moment</div>';
  }else{
    h+='<div id="inLobby">';
    for(var i=0;i<lobby.length;i++){var p=lobby[i];
      h+='<div class="pl"><div class="av">'+initial(p.name)+'</div><div class="nm">'+esc(p.name)+'</div><div class="kd">'+(p.kills||0)+' kills · '+(p.deaths||0)+' morts</div></div>';
    }
    h+='</div>';
  }
  return h;
}

function rankCell(r){
  var g=r<=3?(' g'+r):'';
  var m=MEDALS[r]?'<span class="medal">'+MEDALS[r]+'</span>':'';
  return '<span class="rkW"><span class="rk'+g+'">'+r+'</span>'+m+'</span>';
}

function renderGlobal(d,you){
  var board=d.boardKills||[];
  if(!board.length)return '<div class="emptyBox"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M7 4h10v5a5 5 0 0 1-10 0V4z"/></svg>Aucune stat enregistrée</div>';
  var h='<table><thead><tr><th>#</th><th>Joueur</th><th class="r">Kills</th></tr></thead><tbody>';
  for(var i=0;i<board.length;i++){var r=board[i];
    var cls=(r.rank<=3?'top':'')+((you.name&&r.name===you.name)?' meRow':'');
    h+='<tr class="'+cls+'"><td>'+rankCell(r.rank)+'</td><td class="nm">'+esc(r.name)+'</td><td class="r val">'+fmt(r.kills)+'<span class="suf">KILLS</span></td></tr>';
  }
  return h+'</tbody></table>';
}

function renderKD(d,you){
  var board=d.boardKD||[];
  if(!board.length)return '<div class="emptyBox"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M3 17l6-6 4 4 8-8"/></svg>Aucune stat enregistrée</div>';
  var h='<table><thead><tr><th>#</th><th>Joueur</th><th class="r">K/D</th><th class="r">Kills</th><th class="r">Deaths</th></tr></thead><tbody>';
  for(var i=0;i<board.length;i++){var r=board[i];
    var cls=(r.rank<=3?'top':'')+((you.name&&r.name===you.name)?' meRow':'');
    h+='<tr class="'+cls+'"><td>'+rankCell(r.rank)+'</td><td class="nm">'+esc(r.name)+'</td><td class="r val">'+kd(r.kills||0,r.deaths||0)+'</td><td class="r">'+fmt(r.kills)+'</td><td class="r">'+fmt(r.deaths)+'</td></tr>';
  }
  return h+'</tbody></table>';
}

function render(anim){
  var d=DATA||{},you=d.you||{};
  var t=TITLES[state.tab]||TITLES.lobbies;
  document.getElementById('tabTitle').textContent=t[0];
  document.getElementById('tabSub').textContent=t[1];

  var c=document.getElementById('content');
  var h='';
  if(state.tab==='lobbies')h=renderLobbies(d,you);
  else if(state.tab==='global')h=renderGlobal(d,you);
  else h=renderKD(d,you);
  c.innerHTML=anim?('<div class="fadeIn">'+h+'</div>'):h;
}

function toggleJoin(){
  var you=(DATA&&DATA.you)||{};
  var full=((DATA&&DATA.count)||0)>=((DATA&&DATA.max)||10);
  if(you.inZone){snd();try{gmod.Leave();}catch(e){}return;}
  if(full)return;
  openKit();
}
function openKit(){snd();document.getElementById('kitOverlay').classList.add('show');}
function closeKit(){snd();document.getElementById('kitOverlay').classList.remove('show');}
function pickKit(n){snd();try{gmod.JoinKit(n);}catch(e){}}

function closeMenu(){
  if(document.body.classList.contains('closing'))return;
  snd();
  document.body.classList.add('closing');
  setTimeout(function(){try{gmod.Close();}catch(e){}},180);
}

window.ZGFUpdate=function(d){DATA=d;render(false);};
window.ZGFClose=function(){document.body.classList.add('closing');};

render(true);
try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

-- Pousse le payload JSON au JS (chunké pour la limite de RunJavascript)
function ZoneGF:PushData(sJson)
    -- Menu Lua (32 bits) : les données vont directement aux panneaux
    if IsValid(self.vFrame) and self.vFrame.bSUI then
        if self.PushDataLua then self:PushDataLua(sJson) end
        return
    end

    local vHTML = self.vHTML
    if not IsValid(vHTML) then return end

    vHTML:QueueJavascript("window.__zgfbuf='';")
    local iChunk = 4096
    local i, iTotal = 1, #sJson
    while i <= iTotal do
        local j = math.min(i + iChunk - 1, iTotal)
        -- SUNSET 22/12/2026 : jamais de coupure au milieu d'un caractere accentue (octet suivant = 10xxxxxx)
        while j < iTotal and j > i and bit.band(sJson:byte(j + 1), 0xC0) == 0x80 do j = j - 1 end
        local sPart = sJson:sub(i, j):gsub("\\", "\\\\"):gsub("'", "\\'")
        vHTML:QueueJavascript("window.__zgfbuf+='" .. sPart .. "';")
        i = j + 1
    end
    vHTML:QueueJavascript("window.ZGFUpdate && ZGFUpdate(JSON.parse(window.__zgfbuf));")
end

local function reqData()
    net.Start("ZoneGF:Net")
        net.WriteUInt(1, 8)
    net.SendToServer()
end

function ZoneGF:OpenMenu()
    if IsValid(self.vFrame) then self.vFrame:Remove() end

    -- Client 32 bits : version Lua (cl_menu_lua.lua), le DHTML épuise la mémoire
    if SunsetUI and SunsetUI.UseLua() and self.OpenMenuLua then return self:OpenMenuLua() end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint() end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then ZoneGF:CloseMenu() end
    end
    -- Poll live du lobby toutes les 2s tant que le menu est ouvert
    function vFrame:Think()
        if (self.nextReq or 0) > CurTime() then return end
        self.nextReq = CurTime() + 2
        if IsValid(ZoneGF.vHTML) then reqData() end
    end
    self.vFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    self.vHTML = vHTML

    vHTML:AddFunction("gmod", "Close", function() ZoneGF:CloseMenu() end)
    -- Rejoindre avec un pack d'armes (1/2/3) ; ferme le menu (on arrive en zone)
    vHTML:AddFunction("gmod", "JoinKit", function(n)
        local iKit = math.Clamp(math.floor(tonumber(n) or 3), 1, 3)
        net.Start("ZoneGF:Net") net.WriteUInt(2, 8) net.WriteUInt(iKit, 8) net.SendToServer()
        ZoneGF:CloseMenu()
    end)
    vHTML:AddFunction("gmod", "Leave", function()
        net.Start("ZoneGF:Net") net.WriteUInt(3, 8) net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "RequestData", function() reqData() end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        if tUISounds[sKey] then surface.PlaySound(tUISounds[sKey]) end
    end)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
        reqData()
    end)

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return "{}" end, 1)
    -- Logo serveur (URL de la config, echappee pour l'attribut HTML)
    local sLogo = tostring(ZoneGF.Config.LogoURL or ""):gsub("[\"<>]", "")
    sHtml = sHtml:gsub("__LOGO__", function() return sLogo end, 1)
    vHTML:SetHTML(sHtml)
    vHTML:MakePopup()
end

function ZoneGF:CloseMenu()
    -- Menu Lua (32 bits) : fermeture animée du kit SunsetUI
    if IsValid(self.vFrame) and self.vFrame.bSUI then
        local vMenu = self.vFrame
        self.vFrame = nil
        self.vHTML = nil
        vMenu:Close()
        return
    end

    if IsValid(self.vHTML) then
        self.vHTML:QueueJavascript("window.ZGFClose && ZGFClose();")
    end
    local vFrame = self.vFrame
    self.vFrame = nil
    self.vHTML = nil
    timer.Simple(0.22, function() if IsValid(vFrame) then vFrame:Remove() end end)
end

-- Reception des donnees serveur
net.Receive("ZoneGF:Data", function()
    local sJson = net.ReadString()
    ZoneGF:PushData(sJson)
end)

-- L'ouverture du menu se fait UNIQUEMENT via le totem (E -> net ZoneGF:OpenMenu,
-- cf. cl_marker.lua). Plus de commande console.
]=])
A("addons/sunseteasy_zonegf/lua/","sunseteasy_zonegf/cl_menu_lua.lua",[=[
--[[
    SunsetEasyRP - Zone GF
    Menu en Lua pur (clients 32 bits)

    Même menu que la version DHTML (cl_menu.lua), rendu en VGUI avec le kit
    SunsetUI (opti_lib_sunsetlibrary). Choisi par ZoneGF:OpenMenu quand
    SunsetUI.UseLua() : client 32 bits, ou "sunset_ui_lua 1" pour tester.

    Mêmes échanges que le pont JS :
      - ZoneGF:Net 1 toutes les 2 s tant que le menu est ouvert (données)
      - ZoneGF:Net 2 + pack (1/2/3) pour rejoindre, puis fermeture du menu
      - ZoneGF:Net 3 pour quitter
    Les données (net ZoneGF:Data) arrivent par ZoneGF:PushData ->
    ZoneGF:PushDataLua. Les panneaux se redessinent depuis ces données sans
    être reconstruits : l'onglet, le défilement et le popup restent en place.

    SunsetUI est résolu à l'ouverture, jamais au chargement du fichier.
]]--

ZoneGF = ZoneGF or {}

local SUI, C -- kit SunsetUI (résolu à l'ouverture du menu)

-- Couleurs propres au menu (créées une fois)
local cHeadTop   = Color(255, 255, 255, 4)    -- rgba(255,255,255,.015)
local cJoinLine  = Color(151, 79, 62)         -- rgba(255,122,72,.55) sur la carte
local cLeaveLine = Color(140, 60, 79)         -- rgba(255,93,108,.5)
local cLeaveBgH  = Color(61, 38, 59)          -- rgba(255,93,108,.16)
local cCancelH   = Color(116, 53, 73)         -- rgba(255,93,108,.4)
local cThBg      = Color(17, 21, 43)          -- #11152b (en-tête de tableau)
local cRowLine   = Color(255, 255, 255, 10)   -- rgba(255,255,255,.04)
local cRowHover  = Color(255, 255, 255, 8)    -- rgba(255,255,255,.03)
local cRowTop    = Color(255, 255, 255, 18)   -- --card2 (top 3)
local cRowTopH   = Color(255, 255, 255, 23)   -- rgba(255,255,255,.09)
local cRowMe     = Color(255, 122, 72, 26)    -- rgba(255,122,72,.10)
local cKitDim    = Color(5, 7, 16, 209)       -- rgba(5,7,16,.82)

-- Polices (peu de combinaisons : partagées avec le reste du kit)
local tFontDefs = {
    title = { "Bold", 1.3 },      -- titre de l'en-tête, titre du popup
    brand = { "Bold", 1.05 },     -- GUNFIGHT
    name  = { "Bold", 1 },        -- "Lobby Global"
    bodyb = { "Bold", 0.88 },     -- cellules, pseudos, compteur, armes des packs
    tab   = { "Bold", 0.78 },     -- onglets, boutons
    small = { "SemiBold", 0.78 }, -- sous-titres, textes d'état vide, K/D des joueurs
    tiny  = { "Bold", 0.68 },     -- titres de section, en-têtes de colonnes
}
local tFontCache = {}

local function F(sKey)
    local sFont = tFontCache[sKey]
    if sFont then return sFont end
    local t = tFontDefs[sKey] or tFontDefs.small
    sFont = SUI.Font(t[1], t[2])
    tFontCache[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "ZoneGF:LuaFonts", function()
    tFontCache = {}
end)

-- Onglets (icônes du kit les plus proches des SVG du HTML)
local tTabs = {
    { id = "lobbies", label = "Lobbies",           icon = "map",      title = "Lobbies disponibles", sub = "" },
    { id = "global",  label = "Classement Global", icon = "trophy",   title = "Classement Global",   sub = "Top 50 - Par nombre de kills" },
    { id = "kd",      label = "Classement K/D",    icon = "activity", title = "Classement K/D",      sub = "Top 50 - Par ratio kill/death" },
}

-- Packs d'armes (mêmes cartes que le HTML)
local tKits = {
    { sName = "Pack 1", tItems = { "USP", "UMP-45", "G36" }, sArmor = "+ 100 armure" },
    { sName = "Pack 2", tItems = { "Colt 1911", "P90", "TAR-21" }, sArmor = "+ 100 armure" },
    { sName = "Pack 3", tItems = { "Tes armes perms" }, sArmor = "Équipement inchangé", bMuted = true },
}

-- Médailles du top 3 (trophée pour le 1er, médaille pour les 2e / 3e)
local tMedals = { "trophy", "award", "award" }

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

local function ReqData()
    net.Start("ZoneGF:Net")
        net.WriteUInt(1, 8)
    net.SendToServer()
end

-- Nombre arrondi avec espaces de milliers (fmt du JS)
local function Fmt(n)
    local s = tostring(math.floor((tonumber(n) or 0) + 0.5))
    local sSign, sDigits = s:match("^(%-?)(%d+)$")
    if not sDigits then return s end
    sDigits = sDigits:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return sSign .. string.TrimLeft(sDigits)
end

-- Ratio K/D (kd du JS) : entier tel quel, sinon une décimale
local function KD(iK, iD)
    local f = iD > 0 and iK / iD or iK
    if f % 1 == 0 then return Fmt(f) end
    return string.format("%.1f", math.floor(f * 10 + 0.5) / 10)
end

-- Équivalent du "x || défaut" du JS pour un nombre
local function NumOr(v, fDefault)
    v = tonumber(v)
    if not v or v == 0 then return fDefault end
    return v
end

local function HoverStep(v)
    v.fHover = SUI.Approach(v.fHover or 0, v:IsHovered() and 1 or 0, 14)
    return v.fHover
end

-- Bloc "vide" du HTML (.emptyBox) : icône estompée + texte
local function DrawEmptyBox(w, h, sIcon, sText)
    local iI = SUI.R(2.2)
    local sF = F("small")
    local iTotal = iI + SUI.R(0.6) + draw.GetFontHeight(sF)
    local y = (h - iTotal) / 2
    SUI.DrawIcon(sIcon, (w - iI) / 2, y, iI, SUI.Alpha(C.Muted2, 102))
    draw.SimpleText(sText, sF, w / 2, y + iI + SUI.R(0.6), C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- Rejoindre avec un pack d'armes (pont gmod.JoinKit) : on arrive en zone
local function PickKit(iKit)
    SUI.Sound("click")
    iKit = math.Clamp(math.floor(tonumber(iKit) or 3), 1, 3)
    net.Start("ZoneGF:Net") net.WriteUInt(2, 8) net.WriteUInt(iKit, 8) net.SendToServer()
    ZoneGF:CloseMenu()
end

-- Quitter la zone (pont gmod.Leave)
local function Leave()
    net.Start("ZoneGF:Net") net.WriteUInt(3, 8) net.SendToServer()
end

-- ---------------------------------------------------------------------------
-- Popup "Choisis ton équipement"
-- ---------------------------------------------------------------------------
local function KitCard(vParent, iKit, k)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.fHover = 0
    v.cTmpLine, v.cTmpTxt = Color(0, 0, 0), Color(0, 0, 0)
    local sName = SUI.Upper(k.sName)
    local sGo = SUI.Upper("Choisir")

    function v:Paint(w, h)
        local f = HoverStep(self)
        local iLift = SUI.R(0.25)
        local y0 = math.Round(iLift * (1 - f))
        local hh = h - iLift
        SUI.BoxStroke(SUI.R(1), 0, y0, w, hh, C.CardO, SUI.LerpColor(f, C.StrokeO, C.Acc2, self.cTmpLine), f > 0.5 and 2 or 1)

        local iPad = SUI.R(1.1)
        local x, y = iPad, y0 + iPad
        draw.SimpleText(sName, F("tiny"), x, y, C.Muted2)
        y = y + draw.GetFontHeight(F("tiny")) + SUI.R(0.8)

        local iLine = draw.GetFontHeight(F("bodyb"))
        local iDot = SUI.R(0.5)
        for _, s in ipairs(k.tItems) do
            SUI.Disc(x + iDot / 2, y + iLine / 2, iDot / 2, C.Acc2)
            draw.SimpleText(s, F("bodyb"), x + iDot + SUI.R(0.6), y + iLine / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            y = y + iLine + SUI.R(0.5)
        end

        -- Bas de carte : bouton "Choisir" puis la ligne armure au-dessus
        local iGoH = SUI.R(2.1)
        local yGo = y0 + hh - iPad - iGoH
        local iGoW = w - iPad * 2
        local rGo = SUI.R(0.6)
        draw.RoundedBox(rGo, x, yGo, iGoW, iGoH, C.Card2O)
        if f > 0 then SUI.Accent(rGo, x, yGo, iGoW, iGoH, nil, 255 * f) end
        draw.SimpleText(sGo, F("tab"), w / 2, yGo + iGoH / 2, SUI.LerpColor(f, C.Muted, C.White, self.cTmpTxt), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(k.sArmor, F("tab"), x, yGo - SUI.R(1), k.bMuted and C.Muted or C.Green, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        return true
    end
    function v:DoClick() PickKit(iKit) end
    return v
end

local function OpenKit(ctx)
    if IsValid(ctx.vKit) and not ctx.vKit.bClosing then return end
    SUI.Sound("click")

    local iPad = SUI.R(1.7)
    local iTitleH = draw.GetFontHeight(F("title"))
    local iHeadH = iTitleH + SUI.R(0.3) + draw.GetFontHeight(F("small")) + SUI.R(1.3)
    local iLine = draw.GetFontHeight(F("bodyb"))
    -- hauteur d'une carte : marge de survol + pack + 3 armes + armure + bouton
    local iKitH = SUI.R(0.25) + SUI.R(1.1) * 2 + draw.GetFontHeight(F("tiny")) + SUI.R(0.8)
        + iLine * 3 + SUI.R(0.5) * 2 + SUI.R(1) + draw.GetFontHeight(F("tab")) + SUI.R(1) + SUI.R(2.1)
    local iFootH = SUI.R(2.15)

    local vCard, vOv = SUI.Modal(ctx.vWin, SUI.R(52), iPad * 2 + iHeadH + iKitH + SUI.R(1.3) + iFootH, { bLocked = true })
    local iR = SUI.R(1.2)
    function vOv:Paint(w, h) draw.RoundedBox(iR, 0, 0, w, h, cKitDim) end
    function vOv:OnClose() if ctx.vKit == self then ctx.vKit = nil end end
    ctx.vKit = vOv
    vCard.iRadius = SUI.R(1.2)
    vCard:DockPadding(iPad, iPad, iPad, iPad)

    local vHead = vCard:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(iHeadH)
    vHead:SetMouseInputEnabled(false)
    function vHead:Paint(w, h)
        draw.SimpleText("Choisis ton équipement", F("title"), w / 2, 0, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("Tu garderas ce pack à chaque respawn tant que tu restes en zone", F("small"), w / 2, iTitleH + SUI.R(0.3), C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- Annuler (centré sous les cartes)
    local vFoot = SUI.Container(vCard)
    vFoot:Dock(BOTTOM)
    vFoot:SetTall(iFootH)
    vFoot:DockMargin(0, SUI.R(1.3), 0, 0)
    local sCancel = SUI.Upper("Annuler")
    local vCancel = vFoot:Add("DButton")
    vCancel:SetText("")
    vCancel:SetCursor("hand")
    vCancel:SetSize(SUI.TextSize(sCancel, F("tab")) + SUI.R(1.8) * 2, iFootH)
    vCancel.fHover = 0
    vCancel.cTmpLine, vCancel.cTmpTxt = Color(0, 0, 0), Color(0, 0, 0)
    function vFoot:PerformLayout(w)
        vCancel:SetPos(math.floor((w - vCancel:GetWide()) / 2), 0)
    end
    function vCancel:Paint(w, h)
        local f = HoverStep(self)
        SUI.BoxStroke(SUI.R(0.6), 0, 0, w, h, C.CardO, SUI.LerpColor(f, C.StrokeO, cCancelH, self.cTmpLine))
        draw.SimpleText(sCancel, F("tab"), w / 2, h / 2, SUI.LerpColor(f, C.Muted, C.Red, self.cTmpTxt), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return true
    end
    function vCancel:DoClick()
        SUI.Sound("click")
        vOv:Close()
    end

    -- Les 3 packs, colonnes égales
    local vGrid = SUI.Container(vCard)
    vGrid:Dock(FILL)
    for i, k in ipairs(tKits) do KitCard(vGrid, i, k) end
    function vGrid:PerformLayout(w, h)
        local iGap = SUI.R(1)
        local iW = math.floor((w - iGap * 2) / 3)
        for i, v in ipairs(self:GetChildren()) do
            v:SetPos((i - 1) * (iW + iGap), 0)
            v:SetSize(iW, h)
        end
    end
end

-- Bouton Rejoindre / Quitter (toggleJoin du JS)
local function ToggleJoin(ctx)
    if ctx.you.inZone then
        SUI.Sound("click")
        Leave()
        return
    end
    if ctx.bFull then return end
    OpenKit(ctx)
end

-- ---------------------------------------------------------------------------
-- Pages (une fonction par onglet). Chaque page peut poser ctx.fnUpdate,
-- appelée à chaque réception de données pour se mettre à jour sur place.
-- ---------------------------------------------------------------------------
local Pages = {}

local function PlayerRow(vParent, p, iRowH)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(iRowH)
    v:DockMargin(0, 0, 0, SUI.R(0.45))
    v.p = p

    local iAv = SUI.R(2)
    local vAv = SUI.Avatar(v, iAv, p.sid ~= nil and tostring(p.sid) or nil, p.sName)
    vAv:SetPos(SUI.R(0.7), math.floor((iRowH - iAv) / 2))

    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, C.CardO, C.StrokeO)
        local x = SUI.R(0.7) + iAv + SUI.R(0.7)
        local kw = draw.SimpleText(self.p.sKD, F("small"), w - SUI.R(0.7), h / 2, C.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local iMax = w - SUI.R(0.7) - kw - SUI.R(0.7) - x
        draw.SimpleText(SUI.Ellipsis(self.p.sName, F("bodyb"), iMax), F("bodyb"), x, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return v
end

function Pages.lobbies(vPage, ctx)
    local vScroll = vPage:Add("SUI.Scroll")
    vScroll:Dock(FILL)

    -- Ligne "Lobby Global" : compteur + bouton redessinés depuis les données
    local iRowH = SUI.R(4.6)
    local vRow = vScroll:Add("DPanel")
    vRow:Dock(TOP)
    vRow:SetTall(iRowH)
    vRow:DockPadding(0, 0, SUI.R(1.1), 0)

    local iBtnH = SUI.R(2.3)
    local iBtnM = math.floor((iRowH - iBtnH) / 2)
    local vJoin = vRow:Add("DButton")
    vJoin:Dock(RIGHT)
    vJoin:DockMargin(SUI.R(1), iBtnM, 0, iRowH - iBtnH - iBtnM)
    vJoin:SetText("")
    vJoin.fHover = 0
    vJoin.cTmpBg, vJoin.cTmpTxt = Color(0, 0, 0), Color(0, 0, 0)
    function vJoin:Paint(w, h)
        local sState = self.sState
        local bOn = sState ~= "full"
        self.fHover = SUI.Approach(self.fHover, (bOn and self:IsHovered()) and 1 or 0, 14)
        local f = self.fHover
        local r = SUI.R(0.65)
        local cTxt
        if sState == "join" then
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, cJoinLine)
            if f > 0 then SUI.Accent(r, 0, 0, w, h, nil, 255 * f) end
            cTxt = SUI.LerpColor(f, C.Acc2, C.White, self.cTmpTxt)
        elseif sState == "leave" then
            SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, C.CardO, cLeaveBgH, self.cTmpBg), cLeaveLine)
            cTxt = C.Red
        else
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, C.StrokeO)
            cTxt = C.Muted2
        end
        draw.SimpleText(self.sLabel or "", F("tab"), w / 2, h / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return true
    end
    function vJoin:DoClick() ToggleJoin(ctx) end

    local sLobbyName = "Lobby Global"
    local sLobbySub = "Lobby FFA ouvert à tous les joueurs"
    function vRow:Paint(w, h)
        SUI.BoxStroke(SUI.R(1), 0, 0, w, h, C.CardO, C.StrokeO)
        local iBox = SUI.R(2.7)
        local x = SUI.R(1.1)
        SUI.BoxStroke(SUI.R(0.8), x, (h - iBox) / 2, iBox, iBox, C.Card2O, C.StrokeO)
        local iI = SUI.R(1.3)
        SUI.DrawIcon("target", x + (iBox - iI) / 2, (h - iI) / 2, iI, C.Acc2)

        -- Compteur "n / max" (rouge quand c'est plein)
        local xR = vJoin:GetX() - SUI.R(1)
        local mw = draw.SimpleText(ctx.sMax, F("bodyb"), xR, h / 2, ctx.bFull and C.Red or C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local cw = draw.SimpleText(ctx.sCount, F("bodyb"), xR - mw - SUI.R(0.25), h / 2, ctx.bFull and C.Red or C.Txt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local iU = SUI.R(1)
        local ux = xR - mw - SUI.R(0.25) - cw - SUI.R(0.45) - iU
        SUI.DrawIcon("users", ux, (h - iU) / 2, iU, C.Muted)

        local tx = x + iBox + SUI.R(1)
        local iMax = ux - SUI.R(1) - tx
        draw.SimpleText(SUI.Ellipsis(sLobbyName, F("name"), iMax), F("name"), tx, h / 2 + SUI.R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(sLobbySub, F("small"), iMax), F("small"), tx, h / 2 + SUI.R(0.15), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    -- Titre de section
    local sSec = SUI.Upper("Dans le lobby")
    local vSec = vScroll:Add("DPanel")
    vSec:Dock(TOP)
    vSec:DockMargin(SUI.R(0.2), SUI.R(1.3), SUI.R(0.2), SUI.R(0.6))
    vSec:SetTall(draw.GetFontHeight(F("tiny")))
    vSec:SetMouseInputEnabled(false)
    function vSec:Paint() draw.SimpleText(sSec, F("tiny"), 0, 0, C.Muted2) end

    -- Liste des joueurs : reconstruite seulement quand la composition change
    local vList = SUI.Container(vScroll)
    vList:Dock(TOP)
    vList.tRows = {}

    local iPlH, iGap, iEmptyH = SUI.R(3.1), SUI.R(0.45), SUI.R(8.3)
    local function BuildList(tLobby)
        vList:Clear()
        vList.tRows = {}
        if #tLobby == 0 then
            local vEmpty = vList:Add("DPanel")
            vEmpty:Dock(TOP)
            vEmpty:SetTall(iEmptyH)
            vEmpty:SetMouseInputEnabled(false)
            function vEmpty:Paint(w, h) DrawEmptyBox(w, h, "user", "Personne dans la zone pour le moment") end
            vList:SetTall(iEmptyH)
        else
            for i, p in ipairs(tLobby) do vList.tRows[i] = PlayerRow(vList, p, iPlH) end
            vList:SetTall(#tLobby * (iPlH + iGap) - iGap)
        end
        vScroll:InvalidateLayout()
    end

    local tLabels = { join = "REJOINDRE", leave = "QUITTER", full = "COMPLET" }
    ctx.fnUpdate = function()
        -- Bouton : libellé et largeur selon l'état
        local sState = ctx.you.inZone and "leave" or (ctx.bFull and "full" or "join")
        if vJoin.sState ~= sState then
            vJoin.sState = sState
            vJoin.sLabel = tLabels[sState]
            vJoin:SetWide(SUI.TextSize(vJoin.sLabel, F("tab")) + SUI.R(1.4) * 2)
            vJoin:SetCursor(sState == "full" and "no" or "hand")
        end

        -- Joueurs : même composition -> on met juste à jour kills / morts
        local tLobby = ctx.tLobby
        if ctx.sLobbySig ~= vList.sSig then
            vList.sSig = ctx.sLobbySig
            BuildList(tLobby)
        else
            for i, v in ipairs(vList.tRows) do
                if IsValid(v) and tLobby[i] then v.p = tLobby[i] end
            end
        end
    end
end

-- Tableau de classement (en-tête fixe, lignes dessinées depuis les données)
local function BoardPage(vPage, ctx, sBoard, tCols, sEmptyIcon)
    local vEmpty = vPage:Add("DPanel")
    vEmpty:Dock(TOP)
    vEmpty:SetTall(SUI.R(8.3))
    vEmpty:SetMouseInputEnabled(false)
    function vEmpty:Paint(w, h) DrawEmptyBox(w, h, sEmptyIcon, "Aucune stat enregistrée") end

    local vTable = SUI.Container(vPage)
    vTable:Dock(FILL)

    local iRowH = SUI.R(2.3)
    local vHead = vTable:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(2.05))

    local vScroll = vTable:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    local vRows = vScroll:Add("DPanel")
    vRows:Dock(TOP)
    vRows:SetTall(0)

    -- Colonnes : largeurs fixes en rem, la colonne "Joueur" prend le reste
    for _, col in ipairs(tCols) do col.sHead = SUI.Upper(col.sHead) end
    local function Layout(w)
        if tCols.iLayoutW == w then return end
        tCols.iLayoutW = w
        local iFixed = 0
        for _, col in ipairs(tCols) do
            if col.iW then iFixed = iFixed + SUI.R(col.iW) end
        end
        local x = 0
        for _, col in ipairs(tCols) do
            local iColW = col.iW and SUI.R(col.iW) or math.max(0, w - iFixed)
            col.x0, col.x1 = x, x + iColW
            x = x + iColW
        end
    end

    function vHead:Paint(w, h)
        local iW = vRows:GetWide()
        Layout(iW)
        surface.SetDrawColor(cThBg)
        surface.DrawRect(0, 0, iW, h)
        local iPad = SUI.R(0.8)
        for _, col in ipairs(tCols) do
            if col.bRight then
                draw.SimpleText(col.sHead, F("tiny"), col.x1 - iPad, h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(col.sHead, F("tiny"), col.x0 + iPad, h / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end

    function vRows:Paint(w, h)
        Layout(w)
        local tRows = ctx.tBoards[sBoard]
        local n = #tRows
        if n == 0 then return end

        -- Seules les lignes visibles sont dessinées
        local iScroll = vScroll:GetVBar():GetScroll()
        local iFirst = math.max(1, math.floor(iScroll / iRowH) + 1)
        local iLast = math.min(n, math.ceil((iScroll + vScroll:GetTall()) / iRowH))
        local iHover = 0
        if self:IsHovered() then
            local _, my = self:CursorPos()
            iHover = math.floor(my / iRowH) + 1
        end

        local iPad = SUI.R(0.8)
        local iMedal = SUI.R(1.15)
        local c1, c2 = tCols[1], tCols[2]
        local iNameMax = math.min(c2.x1 - c2.x0 - iPad * 2, SUI.R(24))
        for i = iFirst, iLast do
            local r = tRows[i]
            local y = (i - 1) * iRowH
            local cy = y + iRowH / 2

            -- Fond : top 3, ma ligne, survol (même priorité que le CSS)
            local bHover = i == iHover
            local cBg
            if r.bTop and bHover then cBg = cRowTopH
            elseif r.bMe then cBg = cRowMe
            elseif r.bTop then cBg = cRowTop
            elseif bHover then cBg = cRowHover end
            if cBg then
                surface.SetDrawColor(cBg)
                surface.DrawRect(0, y, w, iRowH)
            end
            surface.SetDrawColor(cRowLine)
            surface.DrawRect(0, y, w, 1)

            -- Rang (or / argent / bronze) + médaille
            local cRank = ctx.tRankCols[r.iRank] or C.Muted
            local rw = draw.SimpleText(r.sRank, F("bodyb"), c1.x0 + iPad, cy, cRank, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local sMedal = tMedals[r.iRank]
            if sMedal then
                SUI.DrawIcon(sMedal, c1.x0 + iPad + math.max(rw, SUI.R(1.9)) + SUI.R(0.45), cy - iMedal / 2, iMedal, cRank)
            end

            draw.SimpleText(SUI.Ellipsis(r.sName, F("bodyb"), iNameMax), F("bodyb"), c2.x0 + iPad, cy, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            for j = 3, #tCols do
                local col = tCols[j]
                local xR = col.x1 - iPad
                if col.sSuffix then
                    local sw = draw.SimpleText(col.sSuffix, F("tiny"), xR, cy, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    xR = xR - sw - SUI.R(0.45)
                end
                draw.SimpleText(r[col.sKey], F("bodyb"), xR, cy, col.bAcc and C.Acc2 or C.Txt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end

    ctx.fnUpdate = function()
        local n = #ctx.tBoards[sBoard]
        vEmpty:SetVisible(n == 0)
        vTable:SetVisible(n > 0)
        local iH = n * iRowH
        if vRows:GetTall() ~= iH then
            vRows:SetTall(iH)
            vScroll:InvalidateLayout()
        end
        vPage:InvalidateLayout()
    end
end

function Pages.global(vPage, ctx)
    BoardPage(vPage, ctx, "kills", {
        { sHead = "#", iW = 5.2 },
        { sHead = "Joueur" },
        { sHead = "Kills", iW = 11, bRight = true, sKey = "sKills", bAcc = true, sSuffix = "KILLS" },
    }, "trophy")
end

function Pages.kd(vPage, ctx)
    BoardPage(vPage, ctx, "kd", {
        { sHead = "#", iW = 5.2 },
        { sHead = "Joueur" },
        { sHead = "K/D", iW = 7, bRight = true, sKey = "sKD", bAcc = true },
        { sHead = "Kills", iW = 7, bRight = true, sKey = "sKills" },
        { sHead = "Deaths", iW = 7, bRight = true, sKey = "sDeaths" },
    }, "activity")
end

-- ---------------------------------------------------------------------------
-- Données (même payload que window.ZGFUpdate du HTML)
-- Toutes les chaînes affichées sont construites ici, pas dans les Paint.
-- ---------------------------------------------------------------------------
local function ApplyData(ctx, d)
    d = istable(d) and d or {}
    ctx.d = d
    local you = istable(d.you) and d.you or {}
    ctx.you = you

    ctx.iCount = tonumber(d.count) or 0
    ctx.iMax = NumOr(d.max, 10)
    ctx.bFull = ctx.iCount >= ctx.iMax
    ctx.sCount = tostring(ctx.iCount)
    ctx.sMax = "/ " .. tostring(ctx.iMax)

    -- Joueurs en zone (+ signature pour savoir si la liste a changé)
    local tLobby, tSig = {}, {}
    for _, p in ipairs(istable(d.lobby) and d.lobby or {}) do
        if istable(p) then
            p.sName = tostring(p.name or "")
            p.sKD = tostring(tonumber(p.kills) or 0) .. " kills · " .. tostring(tonumber(p.deaths) or 0) .. " morts"
            tLobby[#tLobby + 1] = p
            tSig[#tSig + 1] = tostring(p.sid or "") .. "\1" .. p.sName
        end
    end
    ctx.tLobby = tLobby
    ctx.sLobbySig = table.concat(tSig, "\2")

    -- Classements
    local sMe = (isstring(you.name) and you.name ~= "") and you.name or nil
    local function Board(t)
        local tOut = {}
        for _, r in ipairs(istable(t) and t or {}) do
            if istable(r) then
                local iK, iD = tonumber(r.kills) or 0, tonumber(r.deaths) or 0
                local iRank = tonumber(r.rank) or (#tOut + 1)
                tOut[#tOut + 1] = {
                    iRank = iRank,
                    sRank = tostring(r.rank or iRank),
                    sName = tostring(r.name or ""),
                    sKills = Fmt(iK),
                    sDeaths = Fmt(iD),
                    sKD = KD(iK, iD),
                    bTop = iRank <= 3,
                    bMe = sMe ~= nil and r.name == sMe,
                }
            end
        end
        return tOut
    end
    ctx.tBoards = { kills = Board(d.boardKills), kd = Board(d.boardKD) }

    if ctx.fnUpdate then ctx.fnUpdate() end
end

-- ---------------------------------------------------------------------------
-- Menu
-- ---------------------------------------------------------------------------
function ZoneGF:OpenMenuLua()
    SUI = SunsetUI
    if not SUI then return end
    C = SUI.Col

    if IsValid(self.vFrame) then self.vFrame:Remove() end

    -- Pas de fermeture au clic à côté (le #dim du HTML n'en a pas)
    local vMenu, vWin = SUI.CreateMenu({ w = 72, h = 46, bCloseOnDim = false })
    vMenu.bSUI = true
    self.vFrame = vMenu
    self.vHTML = nil

    local ctx = { vMenu = vMenu, vWin = vWin, sTab = "lobbies", tRankCols = { C.Gold, C.Silver, C.Bronze } }
    vMenu.ctx = ctx
    ApplyData(ctx, {})

    -- Titres déjà en majuscules (text-transform du CSS)
    local tTitles = {}
    for _, t in ipairs(tTabs) do
        tTitles[t.id] = { SUI.Upper(t.title), SUI.Upper(t.sub) }
    end

    -- Poll du lobby toutes les 2 s tant que le menu est ouvert
    vMenu.fNextReq = 0
    function vMenu:OnThink()
        if self.bClosing or self.fNextReq > CurTime() then return end
        self.fNextReq = CurTime() + 2
        ReqData()
    end
    function vMenu:OnClose()
        if ZoneGF.vFrame == self then ZoneGF.vFrame = nil end
    end
    function vMenu:OnRemoved()
        if ZoneGF.vFrame == self then ZoneGF.vFrame = nil end
    end

    -- ----- Barre latérale -----
    local iR = SUI.R(1.2)
    local vSide = vWin:Add("DPanel")
    vSide:Dock(LEFT)
    vSide:SetWide(SUI.R(16.5))
    vSide:DockPadding(SUI.R(1.2), SUI.R(1.2), SUI.R(1.2), SUI.R(1.2))
    function vSide:Paint(w, h)
        draw.RoundedBoxEx(iR, 1, 1, w - 1, h - 2, C.Side, true, false, true, false)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(w - 1, 1, 1, h - 2)
    end

    -- Logo serveur (config) ; repli : tuile dégradée + viseur
    local iLogoY, iLogoH = SUI.R(0.2), SUI.R(3.8)
    local iBrandTxtY = iLogoY + iLogoH + SUI.R(0.45)
    local vBrand = vSide:Add("DPanel")
    vBrand:Dock(TOP)
    vBrand:SetTall(iBrandTxtY + draw.GetFontHeight(F("brand")) + SUI.R(0.9))
    local vLogo = vBrand:Add("SUI.Image")
    vLogo:SetURL(tostring(ZoneGF.Config and ZoneGF.Config.LogoURL or ""), "cover")
    function vBrand:PerformLayout(w)
        vLogo:SetSize(SUI.R(12), iLogoH)
        vLogo:SetPos(math.floor((w - SUI.R(12)) / 2), iLogoY)
    end
    function vBrand:Paint(w, h)
        if not vLogo:HasImage() then
            local iT = SUI.R(3.2)
            local y = iLogoY + (iLogoH - iT) / 2
            SUI.Accent(SUI.R(0.9), (w - iT) / 2, y, iT, iT)
            local iI = SUI.R(1.7)
            SUI.DrawIcon("crosshair", (w - iI) / 2, y + (iT - iI) / 2, iI, C.White)
        end
        draw.SimpleText("GUNFIGHT", F("brand"), w / 2, iBrandTxtY, C.Acc2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w, 1)
    end

    -- Bouton Fermer (en bas)
    local vClose = vSide:Add("SUI.Button")
    vClose:Dock(BOTTOM)
    vClose:SetTall(SUI.R(2.6))
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetLabel(SUI.Upper("Fermer"))
    vClose:SetFontSize(0.78)
    function vClose:DoClick() ZoneGF:CloseMenu() end

    local vTabs = SUI.Container(vSide)
    vTabs:Dock(TOP)
    vTabs:DockMargin(0, SUI.R(1.1), 0, 0)
    vTabs:SetTall(#tTabs * (SUI.R(2.65) + SUI.R(0.35)))

    -- ----- Zone principale -----
    local vMain = SUI.Container(vWin)
    vMain:Dock(FILL)

    local vTop = vMain:Add("DPanel")
    vTop:Dock(TOP)
    vTop:SetTall(SUI.R(4.6))
    function vTop:Paint(w, h)
        draw.RoundedBoxEx(iR, 0, 1, w - 1, h - 2, cHeadTop, false, true, false, false)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w - 1, 1)
        local t = tTitles[ctx.sTab]
        local iSubW = 0
        if t[2] ~= "" then
            iSubW = draw.SimpleText(t[2], F("tiny"), w - SUI.R(1.5), h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) + SUI.R(1)
        end
        local iMax = w - SUI.R(3) - iSubW
        draw.SimpleText(SUI.Ellipsis(t[1], F("title"), iMax), F("title"), SUI.R(1.5), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vContent = SUI.Container(vMain)
    vContent:Dock(FILL)
    vContent:DockPadding(SUI.R(1.5), SUI.R(1.2), SUI.R(1.5), SUI.R(1.2))

    local function RenderPage(bAnim)
        vContent:Clear()
        ctx.fnUpdate = nil
        local vPage = SUI.Container(vContent)
        vPage:Dock(FILL)
        if bAnim then
            vPage:SetAlpha(0)
            vPage:AlphaTo(255, 0.15)
        end
        local fnPage = Pages[ctx.sTab]
        if fnPage then fnPage(vPage, ctx) end
        if ctx.fnUpdate then ctx.fnUpdate() end
    end
    ctx.RenderPage = RenderPage

    local tTabButtons = {}
    for _, t in ipairs(tTabs) do
        local v = vTabs:Add("SUI.SideTab")
        v:Dock(TOP)
        v:SetTall(SUI.R(2.65))
        v:DockMargin(0, 0, 0, SUI.R(0.35))
        v:SetFontSize(0.78)
        v:SetLabel(SUI.Upper(t.label))
        v:SetIcon(t.icon)
        v:SetActive(t.id == ctx.sTab)
        function v:DoClick()
            -- setTab du JS : rien si l'onglet est déjà actif (le son vient du SideTab)
            if ctx.sTab == t.id then return end
            ctx.sTab = t.id
            for sId, vBtn in pairs(tTabButtons) do
                if IsValid(vBtn) then vBtn:SetActive(sId == t.id) end
            end
            RenderPage(true)
        end
        tTabButtons[t.id] = v
    end

    RenderPage(true)
end

-- Données reçues (net ZoneGF:Data) pour le menu Lua ouvert
function ZoneGF:PushDataLua(sJson)
    local vMenu = self.vFrame
    if not IsValid(vMenu) or not vMenu.bSUI or not vMenu.ctx or vMenu.bClosing then return end
    SUI = SunsetUI
    if not SUI then return end
    C = SUI.Col
    local d = util.JSONToTable(tostring(sJson or ""))
    if not istable(d) then return end
    ApplyData(vMenu.ctx, d)
end
]=])
A("addons/sunseteasy_zonegf/lua/","sunseteasy_zonegf/cl_zonegf.lua",[=[
--[[
    SunsetEasyRP - Zone GF
    Logique client

    NOTE : l'ancienne isolation "instance" (cacher les joueurs de l'autre cote
    via SetNoDraw, couper leurs sons/pas, prediction de collision) a ete RETIREE
    -> c'etait du calcul par frame inutile (boucle sur tous les joueurs + filtre
    sur chaque son). Il reste ici : interception du F4 pour quitter la zone,
    blocage du menu echap RP en zone, et le clignotement anti spawn-kill.
]]--

-- F4 EN ZONE GF = QUITTER : on intercepte le bind AVANT qu'il parte au
-- serveur -> le menu F4 ne s'ouvre jamais en zone, la touche fait Leave.
hook.Add("PlayerBindPress", "ZoneGF:F4Leave", function(ply, sBind, bPressed)
    if not bPressed then return end
    if not sBind:find("gm_showspare2", 1, true) then return end

    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("ZoneGF:InZone", false) then return end

    net.Start("ZoneGF:Net")
        net.WriteUInt(3, 8) -- action Leave
    net.SendToServer()

    -- Si le menu zone GF est ouvert, on le ferme aussi
    if ZoneGF.CloseMenu and IsValid(ZoneGF.vFrame) then ZoneGF:CloseMenu() end

    return true -- bloque l'ouverture du menu F4
end)

-- MENU ECHAP EN ZONE GF : on retire le menu echap RP (opti_sunset_echapmenu)
-- tant qu'on est en zone. ESC rouvre alors le menu GMod par defaut
-- (Deconnexion / Options restent accessibles). On retire/restaure proprement
-- son hook OnPauseMenuShow selon l'etat de la zone (fiable quel que soit
-- l'ordre des hooks GMod).
local sEchapHookName = "SEchap:OnPauseMenuShow"
local fcSavedEchapHook
local bLastEchapZone

local function ZoneGF_SetEchapBlocked(bBlock)
    if bBlock then
        local tHooks = hook.GetTable()["OnPauseMenuShow"]
        local fc = tHooks and tHooks[sEchapHookName]
        if fc then
            fcSavedEchapHook = fc
            hook.Remove("OnPauseMenuShow", sEchapHookName)
        end
    elseif fcSavedEchapHook then
        hook.Add("OnPauseMenuShow", sEchapHookName, fcSavedEchapHook)
        fcSavedEchapHook = nil
    end
end

hook.Add("Think", "ZoneGF:EchapMenu", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local bInZone = lp:GetNWBool("ZoneGF:InZone", false)
    if bInZone == bLastEchapZone then return end
    bLastEchapZone = bInZone

    ZoneGF_SetEchapBlocked(bInZone)
end)

-- ANTI SPAWN-KILL : les joueurs proteges (NWFloat pose par le serveur au
-- respawn) sont rendus transparents clignotants
--
-- JOUEURS GF VUS DE LOIN : la salle de l'arene est aussi le decor lointain de la
-- ville (skybox 3D). Sans ce test, on les verrait flotter au-dessus de la mer.
--
-- SUNSET PERF 21/12/2026 : un joueur hors de la zone et pas protege n'est reverifie que 4 fois par seconde
-- (avant : deux lectures reseau par joueur dessine et par image, pour toute la ville).
local tRien = setmetatable({}, { __mode = "k" })
local bBlend = false
hook.Add("PrePlayerDraw", "ZoneGF:ProtBlink", function(p)
    local fT = CurTime()
    if (tRien[p] or 0) > fT then return end
    if not IsValid(p) then return end
    local bDedans = p:GetNWBool("ZoneGF:InZone", false)
    if bDedans then
        local lp = LocalPlayer()
        if IsValid(lp) and not lp:GetNWBool("ZoneGF:InZone", false)
            and EyePos():DistToSqr(GetGlobalVector("ZoneGF:Center", vector_origin)) > 16000000 then return true end
    end
    if p:GetNWFloat("ZoneGF:ProtUntil", 0) <= fT then
        if not bDedans then tRien[p] = fT + 0.25 end
        return
    end

    -- Clignotement entre ~25% et ~60% d'opacite
    local iAlpha = 0.25 + 0.35 * math.abs(math.sin(CurTime() * 8))
    render.SetBlend(iAlpha)
    bBlend = true
end)

hook.Add("PostPlayerDraw", "ZoneGF:ProtBlinkEnd", function(p)
    if bBlend then
        render.SetBlend(1)
        bBlend = false
    end
end)
]=])
A("addons/sunseteasy_zonegf/lua/","sunseteasy_zonegf/sh_config.lua",[=[
--[[
    SunsetEasyRP - Zone GF
    Configuration partagee
]]--

ZoneGF = ZoneGF or {}
ZoneGF.Config = ZoneGF.Config or {}

-- Commande console qui fait entrer / sortir de la zone GF (toggle).
-- Le joueur la tape dans sa console : "zonegf".
ZoneGF.Config.Command = "zonegf"

-- Position de teleportation quand on rejoint la zone GF.
ZoneGF.Config.JoinPos = Vector(-6949.774902, 3065.812500, 4864.031250)

-- Rayon de la "bulle audio" de l'arene (autour de JoinPos). Tout son emis a
-- l'interieur n'est entendu QUE par les joueurs en zone GF, et inversement.
-- Sert a couper les sons non rattaches a un joueur (impacts de balles, etc.).
-- L'arene etant un coin isole, ce rayon peut etre large sans gener le RP.
ZoneGF.Config.ArenaRadius = 4000

-- Nombre max de joueurs dans le lobby global.
ZoneGF.Config.MaxPlayers = 10

-- Distance max (en unites) du centre de la zone avant d'etre TP sur un spawn.
-- Le centre = point "center" pose via zonegf_addpoint, sinon JoinPos.
-- Ne sert que sans l'arene modele (addon sunseteasy_arene_gf) : avec elle, la
-- limite est sa boite, et ses 22 points remplacent ceux poses a la main.
ZoneGF.Config.MaxDistance = 1500

-- On ne reapparait pas a moins de cette distance (unites) d'un joueur GF vivant,
-- tant qu'un autre point est libre.
ZoneGF.Config.SpawnLibre = 450

-- Grades autorises a poser/effacer les points (en plus de IsSuperAdmin).
ZoneGF.Config.AdminRanks = {
    ["superadmin"] = true,
    ["responsablestaff"] = true,
}

-- Reserve de munitions donnee en entrant dans la zone et a chaque respawn
-- (les armes TFA utilisent les types de munitions standards du moteur).
ZoneGF.Config.AmmoAmount = 999

-- Duree (secondes) de la protection anti spawn-kill apres un respawn :
-- joueur transparent clignotant + degats bloques. Tirer annule la protection.
ZoneGF.Config.SpawnProtTime = 3

-- Duree (secondes) de la killcam (vue 3e personne sur le tueur) avant respawn.
-- En zone GF : pas d'ecran de coma medicmod, pas de zone NLR.
ZoneGF.Config.KillcamTime = 3

-- Recompense de frag : a chaque kill GF<->GF, le tueur regagne toute sa vie et
-- son kevlar est remonte a cette valeur (jamais reduit si deja superieur).
ZoneGF.Config.KillArmor = 100

-- Packs d'armes proposes dans le pop-up avant de rejoindre (classes TFA).
--   weapons    = armes donnees (le joueur est strip avant)
--   armor      = armure donnee UNIQUEMENT si le joueur en a MOINS (on n'ecrase
--                pas l'armure boutique, ex: 150)
--   ownWeapons = true -> le joueur garde ses armes perms (rien n'est touche)
ZoneGF.Config.Kits = {
    [1] = { weapons = { "tfa_usp", "tfa_ump45", "tfa_g36" }, armor = 100 },
    [2] = { weapons = { "tfa_colt1911", "tfa_smgp90", "tfa_tar21" }, armor = 100 },
    [3] = { ownWeapons = true },
}

-- Armes RETIREES en zone GF (physgun / gravity gun / toolgun) : strippees a
-- l'entree et au respawn, et impossibles a recuperer tant qu'on est en zone.
ZoneGF.Config.BannedWeapons = {
    ["weapon_physgun"]    = true, -- Physgun
    ["weapon_physcannon"] = true, -- Gravity gun
    ["gmod_tool"]         = true, -- Toolgun
    ["keys"]              = true, -- Clefs DarkRP
    ["itemstore_pickup"]  = true, -- Ramassage itemstore
    ["weapon_keypadchecker"] = true, -- Keypad checker
    ["weapon_fists"]      = true, -- Poings
    ["gmod_camera"]       = true, -- Camera
}

-- Entree de la zone = PNJ (entite "sunseteasy_zonegf_npc" a placer via le
-- spawnmenu, categorie SunsetEasyRP, puis a permaprops). Appuyer sur E dessus
-- ouvre le menu de la zone. (Remplace l'ancien totem 3D au sol.)
ZoneGF.Config.NPCModel = "models/Humans/Group01/male_07.mdl"

-- Nombre d'entrees affichees dans le classement.
ZoneGF.Config.LeaderboardCount = 50

-- Logo du serveur affiche en haut de la sidebar du menu (meme image que le F4).
ZoneGF.Config.LogoURL = "https://i.imgur.com/o0W9WLl.png"
]=])
A("gamemodes/","darkrp/gamemode/config/addentities.lua",[=[
DarkRP.createShipment("Desert eagle", {
    model = "models/weapons/w_pist_deagle.mdl",
    entity = "weapon_deagle2",
    price = 215,
    amount = 10,
    separate = true,
    pricesep = 215,
    noship = true,
    allowed = {TEAM_GUN},
    category = "Pistols",
})

DarkRP.createShipment("Fiveseven", {
    model = "models/weapons/w_pist_fiveseven.mdl",
    entity = "weapon_fiveseven2",
    price = 0,
    amount = 10,
    separate = true,
    pricesep = 205,
    noship = true,
    allowed = {TEAM_GUN},
    category = "Pistols",
})

DarkRP.createShipment("Glock", {
    model = "models/weapons/w_pist_glock18.mdl",
    entity = "weapon_glock2",
    price = 0,
    amount = 10,
    separate = true,
    pricesep = 160,
    noship = true,
    allowed = {TEAM_GUN},
    category = "Pistols",
})

DarkRP.createShipment("P228", {
    model = "models/weapons/w_pist_p228.mdl",
    entity = "weapon_p2282",
    price = 0,
    amount = 10,
    separate = true,
    pricesep = 185,
    noship = true,
    allowed = {TEAM_GUN},
    category = "Pistols",
})

DarkRP.createShipment("AK47", {
    model = "models/weapons/w_rif_ak47.mdl",
    entity = "weapon_ak472",
    price = 2450,
    amount = 10,
    separate = false,
    pricesep = nil,
    noship = false,
    allowed = {TEAM_GUN},
    category = "Rifles",
})

DarkRP.createShipment("MP5", {
    model = "models/weapons/w_smg_mp5.mdl",
    entity = "weapon_mp52",
    price = 2200,
    amount = 10,
    separate = false,
    pricesep = nil,
    noship = false,
    allowed = {TEAM_GUN},
    category = "Rifles",
})

DarkRP.createShipment("M4", {
    model = "models/weapons/w_rif_m4a1.mdl",
    entity = "weapon_m42",
    price = 2450,
    amount = 10,
    separate = false,
    pricesep = nil,
    noship = false,
    allowed = {TEAM_GUN},
    category = "Rifles",
})

DarkRP.createShipment("Mac 10", {
    model = "models/weapons/w_smg_mac10.mdl",
    entity = "weapon_mac102",
    price = 2150,
    amount = 10,
    separate = false,
    pricesep = nil,
    noship = false,
    allowed = {TEAM_GUN}
})

DarkRP.createShipment("Pump shotgun", {
    model = "models/weapons/w_shot_m3super90.mdl",
    entity = "weapon_pumpshotgun2",
    price = 1750,
    amount = 10,
    separate = false,
    pricesep = nil,
    noship = false,
    allowed = {TEAM_GUN},
    category = "Shotguns",
})

DarkRP.createShipment("Sniper rifle", {
    model = "models/weapons/w_snip_g3sg1.mdl",
    entity = "ls_sniper",
    price = 3750,
    amount = 10,
    separate = false,
    pricesep = nil,
    noship = false,
    allowed = {TEAM_GUN},
    category = "Snipers",
})

DarkRP.createEntity("Drug lab", {
    ent = "drug_lab",
    model = "models/props_lab/crematorcase.mdl",
    price = 400,
    max = 3,
    cmd = "buydruglab",
    allowed = {TEAM_GANG, TEAM_MOB}
})

DarkRP.createEntity("Money printer", {
    ent = "money_printer",
    model = "models/props_c17/consolebox01a.mdl",
    price = 1000,
    max = 2,
    cmd = "buymoneyprinter"
})

DarkRP.createEntity("Tip Jar", {
    ent = "darkrp_tip_jar",
    model = "models/props_lab/jar01a.mdl",
    price = 0,
    max = 2,
    cmd = "tipjar",
    allowTools = true,
})

DarkRP.createEntity("Gun lab", {
    ent = "gunlab",
    model = "models/props_c17/TrapPropeller_Engine.mdl",
    price = 500,
    max = 1,
    cmd = "buygunlab",
    allowed = TEAM_GUN
})

if not DarkRP.disabledDefaults["modules"]["hungermod"] then
    DarkRP.createEntity("Microwave", {
        ent = "microwave",
        model = "models/props/cs_office/microwave.mdl",
        price = 400,
        max = 1,
        cmd = "buymicrowave",
        allowed = TEAM_COOK
    })
end

DarkRP.createCategory{
    name = "Other",
    categorises = "entities",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}

DarkRP.createCategory{
    name = "Other",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}

DarkRP.createCategory{
    name = "Rifles",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 100,
}

DarkRP.createCategory{
    name = "Shotguns",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 101,
}

DarkRP.createCategory{
    name = "Snipers",
    categorises = "shipments",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 102,
}

DarkRP.createCategory{
    name = "Pistols",
    categorises = "weapons",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 100,
}

DarkRP.createCategory{
    name = "Other",
    categorises = "weapons",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}

DarkRP.createCategory{
    name = "Other",
    categorises = "vehicles",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}
]=])
A("gamemodes/","darkrp/gamemode/config/ammotypes.lua",[=[
DarkRP.createAmmoType("pistol", {
    name = "Pistol ammo",
    model = "models/Items/BoxSRounds.mdl",
    price = 30,
    amountGiven = 24
})

DarkRP.createAmmoType("buckshot", {
    name = "Shotgun ammo",
    model = "models/Items/BoxBuckshot.mdl",
    price = 50,
    amountGiven = 8
})

DarkRP.createAmmoType("smg1", {
    name = "Rifle ammo",
    model = "models/Items/BoxMRounds.mdl",
    price = 80,
    amountGiven = 30
})

DarkRP.createCategory{
    name = "Other",
    categorises = "ammo",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}
]=])
A("gamemodes/","darkrp/gamemode/config/config.lua",[=[
--[[-------------------------------------------------------------------------
DarkRP config settings.
-----------------------------------------------------------------------------

This is the settings file of DarkRP. Every DarkRP setting is listed here.

Warning:
If this file is missing settings (because of e.g. an update), DarkRP will assume default values for these settings.
Don't worry about updating this file. If a new setting is added you can manually add them to this file.
---------------------------------------------------------------------------]]


--[[
Toggle settings.
Set to true or false.
]]

-- voice3D - Enable/disable 3DVoice is enabled.
GM.Config.voice3D                       = true
-- AdminsCopWeapons - Enable/disable admins spawning with cop weapons.
GM.Config.AdminsCopWeapons              = true
-- adminBypassJobCustomCheck - Enable/disable whether an admin can force set a job with whenever customCheck returns false.
GM.Config.adminBypassJobRestrictions    = true
-- Acts/Taunts - Enable/disable Taunts (e.g. act salute)
GM.Config.allowActs                     = false
-- allow people getting their own custom jobs.
GM.Config.allowjobswitch                = true
-- allowrpnames - Allow Players to Set their RP names using the /rpname command.
GM.Config.allowrpnames                  = true
-- allowsprays - Enable/disable the use of sprays on the server.
GM.Config.allowsprays                   = true
-- allowvehicleowning - Enable/disable whether people can own vehicles.
GM.Config.allowvehicleowning            = true
-- allowvnocollide - Enable/disable the ability to no-collide a vehicle (for security).
GM.Config.allowvnocollide               = false
-- alltalk - Enable for global chat, disable for local chat.
GM.Config.alltalk                       = false
-- antimultirun - Disallow people joining your server(s) twice on the same account.
GM.Config.antimultirun                  = true
-- autovehiclelock - Enable/Disable automatic locking of a vehicle when a player exits it.
GM.Config.autovehiclelock               = false
-- babygod - people spawn godded (prevent spawn killing).
GM.Config.babygod                       = true
-- canforcedooropen - whether players can force an unownable door open with lockpick or battering ram or w/e.
GM.Config.canforcedooropen              = true
-- chatsounds - sounds are played when some things are said in chat.
GM.Config.chatsounds                    = true
-- chiefjailpos - Allow the Chief to set the jail positions.
GM.Config.chiefjailpos                  = true
-- cit_propertytax - Enable/disable property tax that is exclusive only for citizens.
GM.Config.cit_propertytax               = false
-- copscanunfreeze - Enable/disable the ability of cops to unfreeze other people's props.
GM.Config.copscanunfreeze               = true
-- copscanunweld - Enable/disable the ability of cops to unweld other people's props.
GM.Config.copscanunweld                 = false
-- cpcanarrestcp - Allow/Disallow CPs to arrest other CPs.
GM.Config.cpcanarrestcp                 = true
-- currencyLeft - The position of the currency symbol. true for left, false for right.
GM.Config.currencyLeft                  = true
-- customjobs - Enable/disable the /job command (personalized job names).
GM.Config.customjobs                    = true
-- customspawns - Enable/disable whether custom spawns should be used.
GM.Config.customspawns                  = true
-- deathblack - Whether or not a player sees black on death.
GM.Config.deathblack                    = false
-- showdeaths - Display kill information in the upper right corner of everyone's screen.
GM.Config.showdeaths                    = true
-- deadtalk - Enable/disable whether people talk and use commands while dead.
GM.Config.deadtalk                      = true
-- deadvoice - Enable/disable whether people talk through the microphone while dead.
GM.Config.deadvoice                     = true
-- deathpov - Enable/disable whether people see their death in first person view.
GM.Config.deathpov                      = false
-- decalcleaner - Enable/Disable clearing every player's decals.
GM.Config.decalcleaner                  = false
-- disallowClientsideScripts - Clientside scripts can be very useful for customizing the HUD or to aid in building. This option bans those scripts.
GM.Config.disallowClientsideScripts     = false
-- doorwarrants - Enable/disable Warrant requirement to enter property.
GM.Config.doorwarrants                  = true
-- dropmoneyondeath - Enable/disable whether people drop money on death.
GM.Config.dropmoneyondeath              = false
-- droppocketarrest - Enable/disable whether people drop the stuff in their pockets when they get arrested.
GM.Config.droppocketarrest              = false
-- droppocketdeath - Enable/disable whether people drop the stuff in their pockets when they die.
GM.Config.droppocketdeath               = true
-- dropweapondeath - Enable/disable whether people drop their current weapon when they die.
GM.Config.dropweapondeath               = false
-- Whether players can drop the weapons they spawn with.
GM.Config.dropspawnedweapons            = false
-- dynamicvoice - Enable/disable whether only people in the same room as you can hear your mic.
GM.Config.dynamicvoice                  = true
-- earthquakes - Enable/disable earthquakes.
GM.Config.earthquakes                   = false
-- enablebuypistol - Turn /buy on of off.
GM.Config.enablebuypistol               = true
-- enforceplayermodel - Whether or not to force players to use their role-defined character models.
GM.Config.enforceplayermodel            = true
-- globalshow - Whether or not to display player info above players' heads in-game.
GM.Config.globalshow                    = false
-- ironshoot - Enable/disable whether people need iron sights to shoot.
GM.Config.ironshoot                     = true
-- showjob - Whether or not to display a player's job above their head in-game.
GM.Config.showjob                       = true
-- letters - Enable/disable letter writing / typing.
GM.Config.letters                       = true
-- license - Enable/disable People need a license to be able to pick up guns.
GM.Config.license                       = false
-- lockdown - Enable/Disable initiating lockdowns for mayors.
GM.Config.lockdown                      = true
-- lockpickfading - Enable/disable the lockpicking of fading doors.
GM.Config.lockpickfading                = true
-- logging - Enable/disable logging everything that happens.
GM.Config.logging                       = true
-- lottery - Enable/disable creating lotteries for mayors.
GM.Config.lottery                       = true
-- showname - Whether or not to display a player's name above their head in-game.
GM.Config.showname                      = true
-- showhealth - Whether or not to display a player's health above their head in-game.
GM.Config.showhealth                    = true
-- needwantedforarrest - Enable/disable Cops can only arrest wanted people.
GM.Config.needwantedforarrest           = false
-- noguns - Enabling this feature bans Guns and Gun Dealers.
GM.Config.noguns                        = false
-- norespawn - Enable/Disable that people don't have to respawn when they change job.
GM.Config.norespawn                     = true
-- keepPickedUp - Enable/Disable keeping picked up weapons when switching jobs.
GM.Config.keepPickedUp                  = false
-- instantjob - Enable/Disable instantly respawning when norespawn is false
GM.Config.instantjob                    = false
-- npcarrest - Enable/disable arresting npc's.
GM.Config.npcarrest                     = true
-- ooc - Whether or not OOC tags are enabled.
GM.Config.ooc                           = true
-- propertytax - Enable/disable property tax.
GM.Config.propertytax                   = false
-- proppaying - Whether or not players should pay for spawning props.
GM.Config.proppaying                    = false
-- propspawning - Enable/disable props spawning. Applies to admins too.
GM.Config.propspawning                  = true
-- removeclassitems - Enable/disable shipments/microwaves/etc. removal when someone changes team.
GM.Config.removeclassitems              = true
-- removeondisconnect - Enable/disable shipments/microwaves/etc. removal when someone disconnects.
GM.Config.removeondisconnect            = true
-- respawninjail - Enable/disable whether people can respawn in jail when they die.
GM.Config.respawninjail                 = true
-- restrictallteams - Enable/disable Players can only be citizen until an admin allows them.
GM.Config.restrictallteams              = false
-- restrictbuypistol - Enabling this feature makes /buy available only to Gun Dealers.
GM.Config.restrictbuypistol             = false
-- restrictdrop - Enable/disable restricting the weapons players can drop. Setting this to true disallows weapons from shipments from being dropped.
GM.Config.restrictdrop                  = false
-- revokeLicenseOnJobChange - Whether licenses are revoked when a player changes jobs.
GM.Config.revokeLicenseOnJobChange      = true
-- shouldResetLaws - Enable/Disable resetting the laws back to the default law set when the mayor changes.
GM.Config.shouldResetLaws               = false
-- strictsuicide - Whether or not players should spawn where they suicided.
GM.Config.strictsuicide                 = false
-- telefromjail - Enable/disable teleporting from jail.
GM.Config.telefromjail                  = true
-- teletojail - Enable/disable teleporting to jail.
GM.Config.teletojail                    = true
-- unlockdoorsonstart - Enable/Disable unlocking all doors on map start.
GM.Config.unlockdoorsonstart            = false
-- voiceradius - Enable/disable local voice chat.
GM.Config.voiceradius                   = true
-- tax - Whether players pay taxes on their wallets.
GM.Config.wallettax                     = false
-- wantedrespawn - Whether players remain wanted on respawn.
GM.Config.wantedrespawn                 = false
-- wantedsuicide - Enable/Disable suiciding while you are wanted by the police.
GM.Config.wantedsuicide                 = false
-- realisticfalldamage - Enable/Disable dynamic fall damage. Setting mp_falldamage to 1 will over-ride this.
GM.Config.realisticfalldamage           = true
-- printeroverheat - Whether the default money printer can overheat on its own.
GM.Config.printeroverheat               = true
-- weaponCheckerHideDefault - Hide default weapons when checking weapons.
GM.Config.weaponCheckerHideDefault      = true
-- weaponCheckerHideNoLicense - Hide weapons that do not require a license.
GM.Config.weaponCheckerHideNoLicense    = false

--[[
Value settings
]]
-- adminnpcs - Whether or not NPCs should be admin only. 0 = everyone, 1 = admin or higher, 2 = superadmin or higher, 3 = rcon only
GM.Config.adminnpcs                     = 3
-- adminsents - Whether or not SENTs should be admin only. 0 = everyone, 1 = admin or higher, 2 = superadmin or higher, 3 = rcon only
GM.Config.adminsents                    = 1
-- adminvehicles - Whether or not vehicles should be admin only. 0 = everyone, 1 = admin or higher, 2 = superadmin or higher, 3 = rcon only
GM.Config.adminvehicles                 = 3
-- adminweapons - Who can spawn weapons: 0: admins only, 1: supadmins only, 2: no one, 3: everyone
GM.Config.adminweapons                  = 1
-- arrestspeed - Sets the max arrest speed.
GM.Config.arrestspeed                   = 120
-- babygodtime - How long the babygod lasts.
GM.Config.babygodtime                   = 5
-- chatsoundsdelay - How long to wait before letting a player emit a sound from their chat again.
-- Leave this on at least a few seconds to prevent people from spamming sounds. Set to 0 to disable.
GM.Config.chatsoundsdelay               = 5
-- deathfee - the amount of money someone drops when dead.
GM.Config.deathfee                      = 30
-- decaltimer - Sets the time to clear clientside decals (in seconds).
GM.Config.decaltimer                    = 120
-- demotetime - Number of seconds before a player can rejoin a team after demotion from that team.
GM.Config.demotetime                    = 120
-- doorcost - Sets the cost of a door.
GM.Config.doorcost                      = 30
-- EntitySpamTime - Antispam time between spawning entities.
GM.Config.EntitySpamTime                = 2
-- entremovedelay - how long to wait before removing a bought entity after disconnect.
GM.Config.entremovedelay                = 0
-- gunlabweapon - The weapon that the gunlab spawns.
GM.Config.gunlabweapon                  = "weapon_p2282"
-- jailtimer - Sets the jailtimer (in seconds).
GM.Config.jailtimer                     = 120
-- lockdowndelay - The amount of time a mayor must wait before starting the next lockdown.
GM.Config.lockdowndelay                 = 120
-- maxadvertbillboards - The maximum number of /advert billboards a player can place.
GM.Config.maxadvertbillboards           = 3
-- maxCheques - The maximum number of cheques someone can write
GM.Config.maxCheques                    = 5
-- maxdoors - Sets the max amount of doors one can own.
GM.Config.maxdoors                      = 20
-- maxdrugs - Sets max drugs.
GM.Config.maxdrugs                      = 2
-- maxfoods - Sets the max food cartons per Microwave owner.
GM.Config.maxfoods                      = 2
-- maxfooditems - Sets the max amount of food items a player can buy from the F4 menu.
GM.Config.maxfooditems                  = 20
-- maxlawboards - The maximum number of law boards the mayor can place.
GM.Config.maxlawboards                  = 2
-- maxletters - Sets max letters.
GM.Config.maxletters                    = 10
-- maxlotterycost - Maximum payment the mayor can set to join a lottery.
GM.Config.maxlotterycost                = 250
-- maxvehicles - Sets how many vehicles one can buy.
GM.Config.maxvehicles                   = 5
-- microwavefoodcost - Sets the sale price of Microwave Food.
GM.Config.microwavefoodcost             = 30
-- gunlabguncost - Sets the initial price of a gun from a gunlab. Note that the
-- gunlab owner can change this price.
GM.Config.gunlabguncost                 = 200
-- druglabdrugcost - Sets the initial price of drugs from a drugs lab. Note that
-- the drugs lab owner can change this price.
GM.Config.druglabdrugcost               = 100
-- minlotterycost - Minimum payment the mayor can set to join a lottery.
GM.Config.minlotterycost                = 30
-- Money packets will get removed if they don't get picked up after a while. Set to 0 to disable.
GM.Config.moneyRemoveTime               = 600
-- mprintamount - Value of the money printed by the money printer.
GM.Config.mprintamount                  = 250
-- normalsalary - Sets the starting salary for newly joined players.
GM.Config.normalsalary                  = 45
-- npckillpay - Sets the money given for each NPC kill.
GM.Config.npckillpay                    = 10
-- paydelay - Sets how long it takes before people get salary.
GM.Config.paydelay                      = 160
-- pocketitems - Sets the amount of objects the pocket can carry.
GM.Config.pocketitems                   = 10
-- pricecap - The maximum price of items (using /price).
GM.Config.pricecap                      = 500
-- pricemin - The minimum price of items (using /price).
GM.Config.pricemin                      = 50
-- propcost - How much prop spawning should cost (prop paying must be enabled for this to have an effect).
GM.Config.propcost                      = 10
-- quakechance - Chance of an earthquake happening.
GM.Config.quakechance                   = 4000
-- respawntime - Minimum amount of seconds a player has to wait before respawning.
GM.Config.respawntime                   = 1
-- changejobtime - Minimum amount of seconds a player has to wait before changing job.
GM.Config.changejobtime                 = 10
-- runspeed - Sets the max running speed.
GM.Config.runspeed                      = 240
-- runspeed - Sets the max running speed for CP teams.
GM.Config.runspeedcp                    = 255
-- searchtime - Number of seconds for which a search warrant is valid.
GM.Config.searchtime                    = 30
-- ShipmentSpamTime - Antispam time between spawning shipments.
GM.Config.ShipmentSpamTime              = 3
-- shipmenttime - The number of seconds it takes for a shipment to spawn.
GM.Config.shipmentspawntime             = 10
-- startinghealth - the health when you spawn.
GM.Config.startinghealth                = 100
-- startingmoney - your wallet when you join for the first time.
GM.Config.startingmoney                 = 500
-- stunstickdamage - amount of damage the stunstick will do to entities.
-- When between 0 and 1, the damage is relative, where 1 takes the entire health of the entity.
-- When above 1, the damage is absolute
GM.Config.stunstickdamage               = 1000
-- vehiclecost - Sets the cost of a vehicle (To own it).
GM.Config.vehiclecost                   = 40
-- wallettaxmax - Maximum percentage of tax to be paid.
GM.Config.wallettaxmax                  = 5
-- wallettaxmin - Minimum percentage of tax to be paid.
GM.Config.wallettaxmin                  = 1
-- wallettaxtime - Time in seconds between taxing players. Requires server restart.
GM.Config.wallettaxtime                 = 600
-- wantedtime - Number of seconds for which a player is wanted for.
GM.Config.wantedtime                    = 120
-- walkspeed - Sets the max walking speed.
GM.Config.walkspeed                     = 160
-- falldamagedamper - The damper on realistic fall damage. Default is 15. Decrease this for more damage.
GM.Config.falldamagedamper              = 15
-- falldamageamount - The base damage taken from falling for static fall damage. Default is 10.
GM.Config.falldamageamount              = 10
-- printeroverheatchance - The likelyhood of a printer overheating. The higher this number, the less likely (minimum 3, default 22).
GM.Config.printeroverheatchance         = 22
-- printerreward - Reward for destroying a money printer.
GM.Config.printerreward                 = 950

--[[---------------------------------------------------------------------------
Chat distance settings
Distance is in source units (similar to inches)
---------------------------------------------------------------------------]]
GM.Config.talkDistance    = 250
GM.Config.whisperDistance = 90
GM.Config.yellDistance    = 550
GM.Config.meDistance      = 250
GM.Config.voiceDistance   = 550

--[[---------------------------------------------------------------------------
Other settings
---------------------------------------------------------------------------]]

-- The classname of money packets. Use this to create your own money entity!
-- Note: the money packet must support the "Setamount" method (or the amount DTVar).
GM.Config.MoneyClass = "spawned_money"
-- In case you do wish to keep the default money, but change the model, this option is the way to go:
GM.Config.moneyModel = "models/props/cs_assault/money.mdl"
-- You can set your own, custom sound to be played for all players whenever a lockdown is initiated.
-- Note: Remember to include the folder where the sound file is located.
GM.Config.lockdownsound = "npc/overwatch/cityvoice/f_confirmcivilstatus_1_spkr.wav"

-- The skin DarkRP uses. Set to "default" to use the GMod default derma theme.
GM.Config.DarkRPSkin = "DarkRP"
GM.Config.currency = "$"
GM.Config.currencyThousandSeparator = ","
GM.Config.chatCommandPrefix = "/"
GM.Config.F1MenuHelpPage = "https://darkrp.miraheze.org/wiki/Main_Page"
GM.Config.F1MenuHelpPageTitle = "DarkRP Wiki"

-- The sound that plays when you get a DarkRP notification
GM.Config.notificationSound = "buttons/lightswitch2.wav"

-- Put Steam ID's and ranks in this list, and the players will have that rank when they join.
GM.Config.DefaultPlayerGroups = {
    ["STEAM_0:0:00000000"] = "superadmin",
    ["STEAM_0:0:11111111"] = "admin",
}

-- Custom modules in this addon that are disabled.
GM.Config.DisabledCustomModules = {
    ["hudreplacement"] = false,
    ["extraf4tab"] = false,
}

-- The list of weapons that players are not allowed to drop. Items set to true are not allowed to be dropped.
GM.Config.DisallowDrop = {
    ["arrest_stick"] = true,
    ["door_ram"] = true,
    ["gmod_camera"] = true,
    ["gmod_tool"] = true,
    ["keys"] = true,
    ["lockpick"] = true,
    ["med_kit"] = true,
    ["pocket"] = true,
    ["stunstick"] = true,
    ["unarrest_stick"] = true,
    ["weapon_keypadchecker"] = true,
    ["weapon_physcannon"] = true,
    ["weapon_physgun"] = true,
    ["weaponchecker"] = true,
}

-- The list of weapons people spawn with.
GM.Config.DefaultWeapons = {
    "keys",
    "weapon_physcannon",
    "gmod_camera",
    "gmod_tool",
    "pocket",
    "weapon_physgun",
}

-- Override categories.
-- NOTE: categories are to be set in the "category" field of the custom jobs/shipments/entities/ammo/pistols/vehicles.
-- Use this only to override the categories of _default_ things.
-- This will NOT work for your own custom stuff.
-- Make sure the category is created in the darkrp_customthings/categories.lua, otherwise it won't work!
GM.Config.CategoryOverride = {
    jobs = {
        ["Citizen"]                             = "Citizens",
        ["Hobo"]                                = "Citizens",
        ["Gun Dealer"]                          = "Citizens",
        ["Medic"]                               = "Citizens",
        ["Civil Protection"]                    = "Civil Protection",
        ["Gangster"]                            = "Gangsters",
        ["Mob boss"]                            = "Gangsters",
        ["Civil Protection Chief"]              = "Civil Protection",
        ["Mayor"]                               = "Civil Protection",
    },
    entities = {
        ["Drug lab"]                            = "Other",
        ["Money printer"]                       = "Other",
        ["Gun lab"]                             = "Other",

    },
    shipments = {
        ["AK47"]                                = "Rifles",
        ["MP5"]                                 = "Rifles",
        ["M4"]                                  = "Rifles",
        ["Mac 10"]                              = "Other",
        ["Pump shotgun"]                        = "Shotguns",
        ["Sniper rifle"]                        = "Snipers",

    },
    weapons = {
        ["Desert eagle"]                        = "Pistols",
        ["Fiveseven"]                           = "Pistols",
        ["Glock"]                               = "Pistols",
        ["P228"]                                = "Pistols",
    },
    vehicles = {}, -- There are no default vehicles.
    ammo = {
        ["Pistol ammo"]                         = "Other",
        ["Shotgun ammo"]                        = "Other",
        ["Rifle ammo"]                          = "Other",
    },
}

-- The list of weapons admins spawn with, in addition to the default weapons, a job's weapons and GM.Config.AdminsCopWeapons.
GM.Config.AdminWeapons = {
    "weapon_keypadchecker",
}

-- These are the default laws, they're unchangeable in-game.
GM.Config.DefaultLaws = {
    "Do not attack other citizens except in self-defence.",
    "Do not steal or break into people's homes.",
    "Money printers/drugs are illegal.",
}

GM.Config.PocketBlacklist = {
    ["fadmin_jail"] = true,
    ["meteor"] = true,
    ["door"] = true,
    ["func_"] = true,
    ["player"] = true,
    ["beam"] = true,
    ["worldspawn"] = true,
    ["env_"] = true,
    ["path_"] = true,
    ["prop_physics"] = true,
    ["money_printer"] = true,
    ["gunlab"] = true,
    ["prop_dynamic"] = true,
    ["prop_vehicle_prisoner_pod"] = true,
    ["keypad_wire"] = true,
    ["gmod_button"] = true,
    ["gmod_rtcameraprop"] = true,
    ["gmod_cameraprop"] = true,
    ["gmod_dynamite"] = true,
    ["gmod_thruster"] = true,
    ["gmod_light"] = true,
    ["gmod_lamp"] = true,
    ["gmod_emitter"] = true,
}

-- These weapons are classed as 'legal' in the weapon checker and are not stripped when confiscating weapons.
-- This setting is used IN ADDITION to GM.Config.weaponCheckerHideDefault and GM.Config.weaponCheckerHideNoLicense.
-- You should use the former if you want to class the default weapons (GM.Config.DefaultWeapons and, if admin, GM.Config.AdminWeapons) and a player's job weapons as legal.
-- The latter takes GM.NoLicense weapons as legal (see licenseweapons.lua).
-- The format of this config is similar to GM.Config.DisallowDrop.
GM.Config.noStripWeapons = {

}

-- The entities listed here will not be removed when a player changes their job.
-- This only applies when removeclassitems is set to true.
-- Note: entities will only be removed when the player changes to a job that is not allowed to have the entity.
GM.Config.preventClassItemRemoval = {
    ["gunlab"] = false,
    ["microwave"] = false,
    ["spawned_shipment"] = false,
}

-- Properties set to true are allowed to be used. Values set to false or are missing from this list are blocked.
GM.Config.allowedProperties = {
    remover = true,
    ignite = false,
    extinguish = true,
    keepupright = true,
    gravity = true,
    collision = true,
    skin = true,
    bodygroups = true,
}

--[[---------------------------------------------------------------------------
F4 menu
---------------------------------------------------------------------------]]
-- hide the items that you can't buy and the jobs you can't get (instead of graying them out).
-- this option hides items when you don't have enough money, when the maximum is reached for a job or any other reason.
GM.Config.hideNonBuyable = false

-- Hide only the items that you have the wrong job for (or for which the customCheck says no).
-- When you set this option to true and hideNonBuyable to false, you WILL see e.g. items that are too expensive for you to buy.
-- but you won't see gundealer shipments when you have the citizen job.
GM.Config.hideTeamUnbuyable = true

--[[---------------------------------------------------------------------------
AFK module
---------------------------------------------------------------------------]]
-- The time of inactivity before being demoted.
GM.Config.afkdemotetime = 600
-- Prevent people from spamming AFK.
GM.Config.AFKDelay = 300

--[[---------------------------------------------------------------------------
Hitmenu module
---------------------------------------------------------------------------]]
-- The minimum price for a hit.
GM.Config.minHitPrice = 200
-- The maximum price for a hit.
GM.Config.maxHitPrice = 50000
-- The minimum distance between a hitman and his customer when they make the deal.
GM.Config.minHitDistance = 150
-- The text that tells the player he can press use on the hitman to request a hit.
GM.Config.hudText = "I am a hitman.\nPress E on me to request a hit!"
-- The text above a hitman when he's got a hit.
GM.Config.hitmanText = "Hit\naccepted!"
-- The cooldown time for a hit target (so they aren't spam killed).
GM.Config.hitTargetCooldown = 120
-- How long a customer has to wait to be able to buy another hit (from the moment the hit is accepted).
GM.Config.hitCustomerCooldown = 240

--[[---------------------------------------------------------------------------
Hungermod module
---------------------------------------------------------------------------]]
-- hungerspeed <Amount> - Set the rate at which players will become hungry (2 is the default).
GM.Config.hungerspeed = 2
-- starverate <Amount> - How much health that is taken away every second the player is starving  (3 is the default).
GM.Config.starverate = 3
]=])
A("gamemodes/","darkrp/gamemode/config/jobrelated.lua",[=[
-- People often copy jobs. When they do, the GM table does not exist anymore.
-- This line makes the job code work both inside and outside of gamemode files.
-- You should not copy this line into your code.
local GAMEMODE = GAMEMODE or GM
--[[--------------------------------------------------------
Default teams. Please do not edit this file. Please use the darkrpmod addon instead.
--------------------------------------------------------]]
TEAM_CITIZEN = DarkRP.createJob("Citizen", {
    color = Color(20, 150, 20, 255),
    model = {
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
    },
    description = [[The Citizen is the most basic level of society you can hold besides being a hobo. You have no specific role in city life.]],
    weapons = {},
    command = "citizen",
    max = 0,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    category = "Citizens",
})

TEAM_POLICE = DarkRP.createJob("Civil Protection", {
    color = Color(25, 25, 170, 255),
    model = {"models/player/police.mdl", "models/player/police_fem.mdl"},
    description = [[The protector of every citizen that lives in the city.
        You have the power to arrest criminals and protect innocents.
        Hit a player with your arrest baton to put them in jail.
        Bash a player with a stunstick and they may learn to obey the law.
        The Battering Ram can break down the door of a criminal, with a warrant for their arrest.
        The Battering Ram can also unfreeze frozen props (if enabled).
        Type /wanted <name> to alert the public to the presence of a criminal.]],
    weapons = {"arrest_stick", "unarrest_stick", "weapon_glock2", "stunstick", "door_ram", "weaponchecker"},
    command = "cp",
    max = 4,
    salary = GAMEMODE.Config.normalsalary * 1.45,
    admin = 0,
    vote = true,
    hasLicense = true,
    ammo = {
        ["pistol"] = 60,
    },
    category = "Civil Protection",
})

TEAM_GANG = DarkRP.createJob("Gangster", {
    color = Color(75, 75, 75, 255),
    model = {
        "models/player/Group03/Female_01.mdl",
        "models/player/Group03/Female_02.mdl",
        "models/player/Group03/Female_03.mdl",
        "models/player/Group03/Female_04.mdl",
        "models/player/Group03/Female_06.mdl",
        "models/player/group03/male_01.mdl",
        "models/player/Group03/Male_02.mdl",
        "models/player/Group03/male_03.mdl",
        "models/player/Group03/Male_04.mdl",
        "models/player/Group03/Male_05.mdl",
        "models/player/Group03/Male_06.mdl",
        "models/player/Group03/Male_07.mdl",
        "models/player/Group03/Male_08.mdl",
        "models/player/Group03/Male_09.mdl"},
    description = [[The lowest person of crime.
        A gangster generally works for the Mobboss who runs the crime family.
        The Mob boss sets your agenda and you follow it or you might be punished.]],
    weapons = {},
    command = "gangster",
    max = 3,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Gangsters",
})

TEAM_MOB = DarkRP.createJob("Mob boss", {
    color = Color(25, 25, 25, 255),
    model = "models/player/gman_high.mdl",
    description = [[The Mob boss is the boss of the criminals in the city.
        With their power they coordinate the gangsters and form an efficient crime organization.
        They have the ability to break into houses by using a lockpick.
        The Mob boss posesses the ability to unarrest you.]],
    weapons = {"lockpick", "unarrest_stick"},
    command = "mobboss",
    max = 1,
    salary = GAMEMODE.Config.normalsalary * 1.34,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Gangsters",
})

TEAM_GUN = DarkRP.createJob("Gun Dealer", {
    color = Color(255, 140, 0, 255),
    model = "models/player/monk.mdl",
    description = [[A Gun Dealer is the only person who can sell guns to other people.
        Make sure you aren't caught selling illegal firearms to the public! You might get arrested!]],
    weapons = {},
    command = "gundealer",
    max = 2,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    category = "Citizens",
})

TEAM_MEDIC = DarkRP.createJob("Medic", {
    color = Color(47, 79, 79, 255),
    model = "models/player/kleiner.mdl",
    description = [[With your medical knowledge you work to restore players to full health.
        Without a medic, people cannot be healed.
        Left click with the Medical Kit to heal other players.
        Right click with the Medical Kit to heal yourself.]],
    weapons = {"med_kit"},
    command = "medic",
    max = 3,
    salary = GAMEMODE.Config.normalsalary,
    admin = 0,
    vote = false,
    hasLicense = false,
    medic = true,
    category = "Citizens",
})

TEAM_CHIEF = DarkRP.createJob("Civil Protection Chief", {
    color = Color(20, 20, 255, 255),
    model = "models/player/combine_soldier_prisonguard.mdl",
    description = [[The Chief is the leader of the Civil Protection unit.
        Coordinate the police force to enforce law in the city.
        Hit a player with arrest baton to put them in jail.
        Bash a player with a stunstick and they may learn to obey the law.
        The Battering Ram can break down the door of a criminal, with a warrant for their arrest.
        Type /wanted <name> to alert the public to the presence of a criminal.
        Type /jailpos to set the Jail Position]],
    weapons = {"arrest_stick", "unarrest_stick", "weapon_deagle2", "stunstick", "door_ram", "weaponchecker"},
    command = "chief",
    max = 1,
    salary = GAMEMODE.Config.normalsalary * 1.67,
    admin = 0,
    vote = false,
    hasLicense = true,
    chief = true,
    NeedToChangeFrom = TEAM_POLICE,
    ammo = {
        ["pistol"] = 60,
    },
    category = "Civil Protection",
})

TEAM_MAYOR = DarkRP.createJob("Mayor", {
    color = Color(150, 20, 20, 255),
    model = "models/player/breen.mdl",
    description = [[The Mayor of the city creates laws to govern the city.
    If you are the mayor you may create and accept warrants.
    Type /wanted <name>  to warrant a player.
    Type /jailpos to set the Jail Position.
    Type /lockdown initiate a lockdown of the city.
    Everyone must be inside during a lockdown.
    The cops patrol the area.
    /unlockdown to end a lockdown]],
    weapons = {},
    command = "mayor",
    max = 1,
    salary = GAMEMODE.Config.normalsalary * 1.89,
    admin = 0,
    vote = true,
    hasLicense = false,
    mayor = true,
    category = "Civil Protection",
})

TEAM_HOBO = DarkRP.createJob("Hobo", {
    color = Color(80, 45, 0, 255),
    model = "models/player/corpse1.mdl",
    description = [[The lowest member of society. Everybody laughs at you.
        You have no home.
        Beg for your food and money
        Sing for everyone who passes to get money
        Make your own wooden home somewhere in a corner or outside someone else's door]],
    weapons = {"weapon_bugbait"},
    command = "hobo",
    max = 5,
    salary = 0,
    admin = 0,
    vote = false,
    hasLicense = false,
    candemote = false,
    hobo = true,
    category = "Citizens",
})

if not DarkRP.disabledDefaults["modules"]["hungermod"] then
    TEAM_COOK = DarkRP.createJob("Cook", {
        color = Color(238, 99, 99, 255),
        model = "models/player/mossman.mdl",
        description = [[As a cook, it is your responsibility to feed the other members of your city.
            You can spawn a microwave and sell the food you make:
            /buymicrowave]],
        weapons = {},
        command = "cook",
        max = 2,
        salary = 45,
        admin = 0,
        vote = false,
        hasLicense = false,
        cook = true
    })
end

-- Compatibility for when default teams are disabled
TEAM_CITIZEN = TEAM_CITIZEN  or -1
TEAM_POLICE  = TEAM_POLICE   or -1
TEAM_GANG    = TEAM_GANG     or -1
TEAM_MOB     = TEAM_MOB      or -1
TEAM_GUN     = TEAM_GUN      or -1
TEAM_MEDIC   = TEAM_MEDIC    or -1
TEAM_CHIEF   = TEAM_CHIEF    or -1
TEAM_MAYOR   = TEAM_MAYOR    or -1
TEAM_HOBO    = TEAM_HOBO     or -1
TEAM_COOK    = TEAM_COOK     or -1

-- Door groups
AddDoorGroup("Cops and Mayor only", TEAM_CHIEF, TEAM_POLICE, TEAM_MAYOR)
AddDoorGroup("Gundealer only", TEAM_GUN)


-- Agendas
DarkRP.createAgenda("Gangster's agenda", TEAM_MOB, {TEAM_GANG})
DarkRP.createAgenda("Police agenda", {TEAM_MAYOR, TEAM_CHIEF}, {TEAM_POLICE})

-- Group chats
DarkRP.createGroupChat(function(ply) return ply:isCP() end)
DarkRP.createGroupChat(TEAM_MOB, TEAM_GANG)
DarkRP.createGroupChat(function(listener, ply) return not ply or ply:Team() == listener:Team() end)

-- Initial team when first spawning
GAMEMODE.DefaultTeam = TEAM_CITIZEN

-- Teams that belong to Civil Protection
GAMEMODE.CivilProtection = {
    [TEAM_POLICE] = true,
    [TEAM_CHIEF] = true,
    [TEAM_MAYOR] = true,
}

-- Hitman team
DarkRP.addHitmanTeam(TEAM_MOB)

-- Demote groups
DarkRP.createDemoteGroup("Cops", {TEAM_POLICE, TEAM_CHIEF})
DarkRP.createDemoteGroup("Gangsters", {TEAM_GANG, TEAM_MOB})

-- Default categories
DarkRP.createCategory{
    name = "Citizens",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 100,
}

DarkRP.createCategory{
    name = "Civil Protection",
    categorises = "jobs",
    startExpanded = true,
    color = Color(25, 25, 170, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 101,
}

DarkRP.createCategory{
    name = "Gangsters",
    categorises = "jobs",
    startExpanded = true,
    color = Color(75, 75, 75, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 101,
}

DarkRP.createCategory{
    name = "Other",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 107, 0, 255),
    canSee = fp{fn.Id, true},
    sortOrder = 255,
}
]=])
A("gamemodes/","darkrp/gamemode/config/licenseweapons.lua",[=[
GM.NoLicense["weapon_physcannon"] = true
GM.NoLicense["weapon_physgun"] = true
GM.NoLicense["weapon_bugbait"] = true
GM.NoLicense["gmod_tool"] = true
GM.NoLicense["gmod_camera"] = true
]=])
A("gamemodes/","darkrp/gamemode/libraries/disjointset.lua",[=[
/*---------------------------------------------------------------------------
Disjoint-set forest implementation
Inspired by the book Introduction To Algorithms (third edition)

by FPtje Atheos

Running time per operation (Union/FindSet): O(a(n)) where a is the inverse of the Ackermann function.
---------------------------------------------------------------------------*/

local ipairs = ipairs
local setmetatable = setmetatable
local string = string
local table = table
local tostring = tostring

module("disjoint")

local metatable

-- Make a singleton set. Parent parameter is optional, must be a disjoint-set as well.
function MakeSet(x, parent)
    local set  = {}
    set.value  = x
    set.rank   = 0
    set.parent = parent or set

    setmetatable(set, metatable)

    return set
end

local function Link(x, y)
    if x == y then return x end

    -- Union by rank
    if x.rank > y.rank then
        y.parent = x
        return x
    end

    x.parent = y

    if x.rank == y.rank then
        y.rank = y.rank + 1
    end

    return y
end

-- Apply the union operation between two sets.
function Union(x, y)
    return Link(FindSet(x), FindSet(y))
end

function FindSet(x)
    local parent = x
    local listParents

    -- Go up the tree to find the parent
    while parent ~= parent.parent do
        parent = parent.parent

        listParents = listParents or {}
        table.insert(listParents, parent)
    end

    -- Path compression, update all parents to refer to the top parent
    if listParents then
        for _, v in ipairs(listParents) do
            v.parent = parent
        end
    end

    return parent
end

function Disconnect(x)
    x.parent = x

    return x
end


metatable = {
    __tostring = function(self)
        return string.format("Disjoint-Set [value: %s][Rank: %s][Parent: %s]", tostring(self.value), self.rank, tostring(self.parent.value))
    end,
    __metatable = true, -- restrict access to metatable
    __add = Union
}
]=])
A("gamemodes/","darkrp/gamemode/libraries/fn.lua",[=[
/*---------------------------------------------------------------------------
Functional library

by FPtje Atheos
---------------------------------------------------------------------------*/

/*---------------------------------------------------------------------------
Function currying
    Take a function with n parameters.
    Currying is the procedure of storing k < n parameters "in the function"
     in such a way that the remaining function can be called with n - k parameters

    Example:
    DebugPrint = fp{print, "[DEBUG]"}
    DebugPrint("TEST")
    > [DEBUG] TEST
---------------------------------------------------------------------------*/
function fp(tbl)
    local func = tbl[1]

    return function(...)
        local fnArgs = {}
        local arg = {...}
        local tblN = table.maxn(tbl)

        for i = 2, tblN do fnArgs[i - 1] = tbl[i] end
        for i = 1, table.maxn(arg) do fnArgs[tblN + i - 1] = arg[i] end

        return func(unpack(fnArgs, 1, table.maxn(fnArgs)))
    end
end

local unpack = unpack
local table = table
local pairs = pairs
local ipairs = ipairs
local error = error
local math = math
local select = select
local type = type
local _G = _G
local fp = fp


module("fn")

/*---------------------------------------------------------------------------
Parameter manipulation
---------------------------------------------------------------------------*/
Id = function(...) return ... end

Flip = function(f)
    if not f then error("not a function") end
    return function(b, a, ...)
        return f(a, b, ...)
    end
end

-- Definition from http://lua-users.org/wiki/CurriedLua
ReverseArgs = function(...)

   --reverse args by building a function to do it, similar to the unpack() example
   local function reverse_h(acc, v, ...)
      if select('#', ...) == 0 then
         return v, acc()
      else
         return reverse_h(function () return v, acc() end, ...)
      end
   end

   -- initial acc is the end of the list
   return reverse_h(function () return end, ...)
end

/*---------------------------------------------------------------------------
Misc functions
---------------------------------------------------------------------------*/
-- function composition
do
    local function comp_h(a, b, ...)
        if b == nil then return a end
        b = comp_h(b, ...)
        return function(...)
            return a(b(...))
        end
    end
    Compose = function(funcs, ...)
        if type(funcs) == "table" then
            return comp_h(unpack(funcs))
        else
            return comp_h(funcs, ...)
        end
    end
end

_G.fc = Compose

-- Definition from http://lua-users.org/wiki/CurriedLua
Curry = function(func, num_args)
    if not num_args then error("Missing argument #2: num_args") end
    if not func then error("Function does not exist!", 2) end
    -- helper
    local function curry_h(argtrace, n)
        if n == 0 then
            -- reverse argument list and call function
            return func(ReverseArgs(argtrace()))
        else
            -- "push" argument (by building a wrapper function) and decrement n
            return function(x)
                return curry_h(function() return x, argtrace() end, n - 1)
            end
        end
   end

   -- no sense currying for 1 arg or less
   if num_args > 1 then
      return curry_h(function() return end, num_args)
   else
      return func
   end
end

-- Thanks Lexic!
Partial = function(func, ...)
    local args = {...}
    return function(...)
        return func(unpack(table.Add( args, {...})))
    end
end

Apply = function(f, ...) return f(...) end

Const = function(a, b) return a end
Until = function(cmp, fn, val)
    if cmp(val) then
        return val
    end
    return Until(cmp, fn, fn(val))
end

Seq = function(f, x) f(x) return x end

GetGlobalVar = function(key) return _G[key] end

/*---------------------------------------------------------------------------
Mathematical operators and functions
---------------------------------------------------------------------------*/
Add = function(a, b) return a + b end
Sub = function(a, b) return a - b end
Mul = function(a, b) return a * b end
Div = function(a, b) return a / b end
Mod = function(a, b) return a % b end
Neg = function(a)    return -a    end

Eq  = function(a, b) return a == b end
Neq = function(a, b) return a ~= b end
Gt  = function(a, b) return a > b  end
Lt  = function(a, b) return a < b  end
Gte = function(a, b) return a >= b end
Lte = function(a, b) return a <= b end

Succ = Compose{Add, 1}
Pred = Compose{Flip(Sub), 1}
Even = Compose{fp{Eq, 0}, fp{Flip(Mod), 2}}
Odd  = Compose{Not, Even}

/*---------------------------------------------------------------------------
Functional logical operators and conditions
---------------------------------------------------------------------------*/
FAnd = function(fns)
    return function(...)
        local val
        for _, f in pairs(fns) do
            val = {f(...)}
            if not val[1] then return unpack(val) end
        end
        if val then return unpack(val) end
    end
end

FOr = function(fns)
    return function(...)
        local val
        for _, f in pairs(fns) do
            val = {f(...)}
            if val[1] then return unpack(val) end
        end
        return false, unpack(val, 2)
    end
end

Not = function(x) return not x end

If = function(f, Then, Else)
    return function(x)
        if f(x) then
            return Then
        else
            return Else
        end
    end
end

/*---------------------------------------------------------------------------
List operations
---------------------------------------------------------------------------*/
Map = function(f, xs)
    for k, v in pairs(xs) do
        xs[k] = f(v)
    end
    return xs
end

Append = function(xs, ys)
    return table.Add(xs, ys)
end

Filter = function(f, xs)
    local res = {}
    for k,v in pairs(xs) do
        if f(v) then res[k] = v end
    end
    return res
end

ForEach = function(f, xs)
    for k,v in pairs(xs) do
        local val = f(k, v)
        if val ~= nil then return val end
    end
end

Head = function(xs)
    return table.GetFirstValue(xs)
end

Last = function(xs)
    return xs[#xs] or table.GetLastValue(xs)
end

Tail = function(xs)
    table.remove(xs, 1)
    return xs
end

Init = function(xs)
    xs[#xs] = nil
    return xs
end

GetValue = function(i, xs)
    return xs[i]
end

Null = function(xs)
    for k, v in pairs(xs) do
        return false
    end
    return true
end

Length = function(xs)
    return #xs
end

Index = function(xs, i)
    return xs[i]
end

Reverse = function(xs)
    local res = {}
    for i = #xs, 1, -1 do
        res[#xs - i + 1] = xs[i]
    end
    return res
end

/*---------------------------------------------------------------------------
Folds
---------------------------------------------------------------------------*/
Foldr = function(func, val, xs)
    for i = #xs, 1, -1 do
        val = func(xs[i], val)
    end

    return val
end

Foldl = function(func, val, xs)
    for k, v in ipairs(xs) do
        val = func(val, v)
    end

    return val
end

And = function(xs)
    for k, v in pairs(xs) do
        if v ~= true then return false end
    end
    return true
end

Or = function(xs)
    for k, v in pairs(xs) do
        if v == true then return true end
    end
    return false
end

Any = function(func, xs)
    for k, v in pairs(xs) do
        if func(v) == true then return true end
    end
    return false
end

All = function(func, xs)
    for k, v in pairs(xs) do
        if func(v) ~= true then return false end
    end
    return true
end

Sum = _G.fp{Foldr, Add, 0}

Product = _G.fp{Foldr, Mul, 1}

Concat = _G.fp{Foldr, Append, {}}

Maximum = _G.fp{Foldl, math.Max, -math.huge}

Minimum = _G.fp{Foldl, math.Min, math.huge}

Snd = _G.fp{select, 2}

Thrd = _G.fp{select, 3}
]=])
A("gamemodes/","darkrp/gamemode/libraries/interfaceloader.lua",[=[
module("DarkRP", package.seeall)

MetaName = "DarkRP"

-- Variables that maintain the existing stubs and hooks
local stubs = {}
local hookStubs = {}

-- Contains the functions that the hooks call by default
hooks = {}

-- Delay the calling of methods until the functions are implemented
local delayedCalls = {}

local returnsLayout, isreturns
local parameterLayout, isparameters
local isdeprecated
local checkStub

local hookLayout

local realm -- State variable to manage the realm of the stubs

--[[---------------------------------------------------------------------------
Methods that check whether certain fields are valid
---------------------------------------------------------------------------]]
isreturns = function(tbl)
    if not istable(tbl) then return false end
    for _, v in pairs(tbl) do
        if not checkStub(v, returnsLayout) then return false end
    end
    return true
end

isparameters = function(tbl)
    if not istable(tbl) then return false end
    for _, v in pairs(tbl) do
        if not checkStub(v, parameterLayout) then return false end
    end
    return true
end

isdeprecated = function(val)
    return val == nil or isstring(val)
end

--[[---------------------------------------------------------------------------
The layouts of stubs
---------------------------------------------------------------------------]]
local stubLayout = {
    name = isstring,
    description = isstring,
    deprecated = isdeprecated,
    parameters = isparameters, -- the parameters of a method
    returns = isreturns, -- the return values of a method
    metatable = istable -- DarkRP, Player, Entity, Vector, ...
}

hookLayout = {
    name = isstring,
    description = isstring,
    deprecated = isdeprecated,
    parameters = isreturns, -- doesn't have the 'optional' field
    returns = isreturns,
}

returnsLayout = {
    name = isstring,
    description = isstring,
    type = isstring
}

parameterLayout = {
    name = isstring,
    description = isstring,
    type = isstring,
    optional = isbool
}

--[[---------------------------------------------------------------------------
Check the validity of a stub
---------------------------------------------------------------------------]]
checkStub = function(tbl, stub)
    if not istable(tbl) then return false, "table" end

    for name, check in pairs(stub) do
        if not check(tbl[name]) then
            return false, name
        end
    end

    return true
end

--[[---------------------------------------------------------------------------
When a stub is called, the calling of the method is delayed
---------------------------------------------------------------------------]]
local function notImplemented(name, args, thisFunc)
    if stubs[name] and stubs[name].metatable[name] ~= thisFunc then -- when calling the not implemented function after the function was implemented
        return stubs[name].metatable[name](unpack(args))
    end
    table.insert(delayedCalls, {name = name, args = args})

    return nil -- no return value because the method is not implemented
end

--[[---------------------------------------------------------------------------
Generate a stub
---------------------------------------------------------------------------]]
function stub(tbl)
    local isStub, field = checkStub(tbl, stubLayout)
    if not isStub then
        error("Invalid DarkRP method stub! Field \"" .. field .. "\" is invalid!", 2)
    end

    tbl.realm = tbl.realm or realm
    stubs[tbl.name] = tbl

    local function retNotImpl(...)
        return notImplemented(tbl.name, {...}, retNotImpl)
    end

    return retNotImpl
end

--[[---------------------------------------------------------------------------
Generate a hook stub
---------------------------------------------------------------------------]]
function hookStub(tbl)
    local isStub, field = checkStub(tbl, hookLayout)
    if not isStub then
        error("Invalid DarkRP hook! Field \"" .. field .. "\" is invalid!", 2)
    end

    tbl.realm = tbl.realm or realm
    hookStubs[tbl.name] = tbl
end

--[[---------------------------------------------------------------------------
Retrieve the stubs
---------------------------------------------------------------------------]]
function getStubs()
    return table.Copy(stubs)
end

--[[---------------------------------------------------------------------------
Retrieve the hooks
---------------------------------------------------------------------------]]
function getHooks()
    return table.Copy(hookStubs)
end

--[[---------------------------------------------------------------------------
Call the cached methods
---------------------------------------------------------------------------]]
function finish()
    local calls = table.Copy(delayedCalls) -- Loop through a copy, so the notImplemented function doesn't get called again
    for _, tbl in ipairs(calls) do
        local name = tbl.name

        if not stubs[name] then ErrorNoHalt("Calling non-existing stub \"" .. name .. "\"") continue end

        stubs[name].metatable[name](unpack(tbl.args))
    end

    delayedCalls = {}
end

--[[---------------------------------------------------------------------------
Load the interface files
---------------------------------------------------------------------------]]
local function loadInterfaces()
    local root = GM.FolderName .. "/gamemode/modules"

    local _, folders = file.Find(root .. "/*", "LUA")

    ENTITY = FindMetaTable("Entity")
    PLAYER = FindMetaTable("Player")
    VECTOR = FindMetaTable("Vector")

    for _, folder in SortedPairs(folders, true) do
        local interfacefile = string.format("%s/%s/%s_interface.lua", root, folder, "%s")
        local client = string.format(interfacefile, "cl")
        local shared = string.format(interfacefile, "sh")
        local server = string.format(interfacefile, "sv")

        if file.Exists(shared, "LUA") then
            if SERVER then AddCSLuaFile(shared) end
            realm = "Shared"
            include(shared)
        end

        if SERVER and file.Exists(client, "LUA") then
            AddCSLuaFile(client)
        end

        if SERVER and file.Exists(server, "LUA") then
            realm = "Server"
            include(server)
        end

        if CLIENT and file.Exists(client, "LUA") then
            realm = "Client"
            include(client)
        end
    end

    ENTITY, PLAYER, VECTOR = nil, nil, nil
end
loadInterfaces()
]=])
A("gamemodes/","darkrp/gamemode/libraries/modificationloader.lua",[=[
-- Modification loader.
-- Dependencies:
--     - fn
--     - simplerr

--[[---------------------------------------------------------------------------
Disabled defaults
---------------------------------------------------------------------------]]
DarkRP.disabledDefaults = {}
DarkRP.disabledDefaults["modules"] = {
    ["afk"]              = true,
    ["chatsounds"]       = false,
    ["events"]           = false,
    ["fpp"]              = false,
    ["hitmenu"]          = false,
    ["hud"]              = false,
    ["hungermod"]        = true,
    ["playerscale"]      = false,
    ["sleep"]            = false,
}

DarkRP.disabledDefaults["agendas"]          = {}
DarkRP.disabledDefaults["ammo"]             = {}
DarkRP.disabledDefaults["demotegroups"]     = {}
DarkRP.disabledDefaults["doorgroups"]       = {}
DarkRP.disabledDefaults["entities"]         = {}
DarkRP.disabledDefaults["food"]             = {}
DarkRP.disabledDefaults["groupchat"]        = {}
DarkRP.disabledDefaults["hitmen"]           = {}
DarkRP.disabledDefaults["jobs"]             = {}
DarkRP.disabledDefaults["shipments"]        = {}
DarkRP.disabledDefaults["vehicles"]         = {}
DarkRP.disabledDefaults["workarounds"]      = {}

-- The client cannot use simplerr.runLuaFile because of restrictions in GMod.
local doInclude = CLIENT and include or fc{simplerr.wrapError, simplerr.wrapLog, simplerr.runFile}

if file.Exists("darkrp_config/disabled_defaults.lua", "LUA") then
    if SERVER then AddCSLuaFile("darkrp_config/disabled_defaults.lua") end
    doInclude("darkrp_config/disabled_defaults.lua")
end

--[[---------------------------------------------------------------------------
Config
---------------------------------------------------------------------------]]
local configFiles = {
    "darkrp_config/settings.lua",
    "darkrp_config/licenseweapons.lua",
}

for _, File in pairs(configFiles) do
    if not file.Exists(File, "LUA") then continue end

    if SERVER then AddCSLuaFile(File) end
    doInclude(File)
end
if SERVER and file.Exists("darkrp_config/mysql.lua", "LUA") then doInclude("darkrp_config/mysql.lua") end

--[[---------------------------------------------------------------------------
Modules
---------------------------------------------------------------------------]]
local function loadModules()
    local fol = "darkrp_modules/"

    local _, folders = file.Find(fol .. "*", "LUA")

    for _, folder in SortedPairs(folders, true) do
        if folder == "." or folder == ".." or GAMEMODE.Config.DisabledCustomModules[folder] then continue end
        -- Sound but incomplete way of detecting the error of putting addons in the darkrpmod folder
        if file.Exists(fol .. folder .. "/addon.txt", "LUA") or file.Exists(fol .. folder .. "/addon.json", "LUA") then
            DarkRP.errorNoHalt("Addon detected in the darkrp_modules folder.", 2, {
                "This addon is not supposed to be in the darkrp_modules folder.",
                "It is supposed to be in garrysmod/addons/ instead.",
                "Whether a mod is to be installed in darkrp_modules or addons is the author's decision.",
                "Please read the readme of the addons you're installing next time."
            },
            "<darkrpmod addon>/lua/darkrp_modules/" .. folder, -1)
            continue
        end

        for _, File in SortedPairs(file.Find(fol .. folder .. "/sh_*.lua", "LUA"), true) do
            if SERVER then
                AddCSLuaFile(fol .. folder .. "/" .. File)
            end

            if File == "sh_interface.lua" then continue end
            doInclude(fol .. folder .. "/" .. File)
        end

        if SERVER then
            for _, File in SortedPairs(file.Find(fol .. folder .. "/sv_*.lua", "LUA"), true) do
                if File == "sv_interface.lua" then continue end
                doInclude(fol .. folder .. "/" .. File)
            end
        end

        for _, File in SortedPairs(file.Find(fol .. folder .. "/cl_*.lua", "LUA"), true) do
            if File == "cl_interface.lua" then continue end

            if SERVER then
                AddCSLuaFile(fol .. folder .. "/" .. File)
            else
                doInclude(fol .. folder .. "/" .. File)
            end
        end
    end
end

local function loadLanguages()
    local fol = "darkrp_language/"

    local files, _ = file.Find(fol .. "*", "LUA")
    for _, File in pairs(files) do
        if SERVER then AddCSLuaFile(fol .. File) end
        doInclude(fol .. File)
    end
end

local customFiles = {
    "darkrp_customthings/jobs.lua",
    "darkrp_customthings/shipments.lua",
    "darkrp_customthings/entities.lua",
    "darkrp_customthings/vehicles.lua",
    "darkrp_customthings/food.lua",
    "darkrp_customthings/ammo.lua",
    "darkrp_customthings/groupchats.lua",
    "darkrp_customthings/categories.lua",
    "darkrp_customthings/agendas.lua", -- has to be run after jobs.lua
    "darkrp_customthings/doorgroups.lua", -- has to be run after jobs.lua
    "darkrp_customthings/demotegroups.lua", -- has to be run after jobs.lua
}
local function loadCustomDarkRPItems()
    for _, File in pairs(customFiles) do
        if not file.Exists(File, "LUA") then continue end
        if File == "darkrp_customthings/food.lua" and DarkRP.disabledDefaults["modules"]["hungermod"] then continue end

        if SERVER then AddCSLuaFile(File) end
        doInclude(File)
    end
end


function GM:DarkRPFinishedLoading()
    -- GAMEMODE gets set after the last statement in the gamemode files is run. That is not the case in this hook
    GAMEMODE = GAMEMODE or GM

    loadLanguages()
    loadModules()
    loadCustomDarkRPItems()
    hook.Call("loadCustomDarkRPItems", self)
    hook.Call("postLoadCustomDarkRPItems", self)
end
]=])
A("gamemodes/","darkrp/gamemode/libraries/sh_cami.lua",[=[
--[[
CAMI - Common Admin Mod Interface.
Copyright 2020 CAMI Contributors

Makes admin mods intercompatible and provides an abstract privilege interface
for third party addons.

Follows the specification on this page:
https://github.com/glua/CAMI/blob/master/README.md

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
]]

-- Version number in YearMonthDay format.
local version = 20211019

if CAMI and CAMI.Version >= version then return end

CAMI = CAMI or {}
CAMI.Version = version


--- @class CAMI_USERGROUP
--- defines the charactaristics of a usergroup
--- @field Name string @The name of the usergroup
--- @field Inherits string @The name of the usergroup this usergroup inherits from
--- @field CAMI_Source string @The source specified by the admin mod which registered this usergroup (if any, converted to a string)

--- @class CAMI_PRIVILEGE
--- defines the charactaristics of a privilege
--- @field Name string @The name of the privilege
--- @field MinAccess "'user'" | "'admin'" | "'superadmin'" @Default group that should have this privilege
--- @field Description string | nil @Optional text describing the purpose of the privilege
local CAMI_PRIVILEGE = {}
--- Optional function to check if a player has access to this privilege
--- (and optionally execute it on another player)
---
--- ⚠ **Warning**: This function may not be called by all admin mods
--- @param actor GPlayer @The player
--- @param target GPlayer | nil @Optional - the target
--- @return boolean @If they can or not
--- @return string | nil @Optional reason
function CAMI_PRIVILEGE:HasAccess(actor, target)
end

--- Contains the registered CAMI_USERGROUP usergroup structures.
--- Indexed by usergroup name.
--- @type CAMI_USERGROUP[]
local usergroups = CAMI.GetUsergroups and CAMI.GetUsergroups() or {
    user = {
        Name = "user",
        Inherits = "user",
        CAMI_Source = "Garry's Mod",
    },
    admin = {
        Name = "admin",
        Inherits = "user",
        CAMI_Source = "Garry's Mod",
    },
    superadmin = {
        Name = "superadmin",
        Inherits = "admin",
        CAMI_Source = "Garry's Mod",
    }
}

--- Contains the registered CAMI_PRIVILEGE privilege structures.
--- Indexed by privilege name.
--- @type CAMI_PRIVILEGE[]
local privileges = CAMI.GetPrivileges and CAMI.GetPrivileges() or {}

--- Registers a usergroup with CAMI.
---
--- Use the source parameter to make sure CAMI.RegisterUsergroup function and
--- the CAMI.OnUsergroupRegistered hook don't cause an infinite loop
--- @param usergroup CAMI_USERGROUP @The structure for the usergroup you want to register
--- @param source any @Identifier for your own admin mod. Can be anything.
--- @return CAMI_USERGROUP @The usergroup given as an argument
function CAMI.RegisterUsergroup(usergroup, source)
    if source then
        usergroup.CAMI_Source = tostring(source)
    end
    usergroups[usergroup.Name] = usergroup

    hook.Call("CAMI.OnUsergroupRegistered", nil, usergroup, source)
    return usergroup
end

--- Unregisters a usergroup from CAMI. This will call a hook that will notify
--- all other admin mods of the removal.
---
--- ⚠ **Warning**: Call only when the usergroup is to be permanently removed.
---
--- Use the source parameter to make sure CAMI.UnregisterUsergroup function and
--- the CAMI.OnUsergroupUnregistered hook don't cause an infinite loop
--- @param usergroupName string @The name of the usergroup.
--- @param source any @Identifier for your own admin mod. Can be anything.
--- @return boolean @Whether the unregistering succeeded.
function CAMI.UnregisterUsergroup(usergroupName, source)
    if not usergroups[usergroupName] then return false end

    local usergroup = usergroups[usergroupName]
    usergroups[usergroupName] = nil

    hook.Call("CAMI.OnUsergroupUnregistered", nil, usergroup, source)

    return true
end

--- Retrieves all registered usergroups.
--- @return CAMI_USERGROUP[] @Usergroups indexed by their names.
function CAMI.GetUsergroups()
    return usergroups
end

--- Receives information about a usergroup.
--- @param usergroupName string
--- @return CAMI_USERGROUP | nil @Returns nil when the usergroup does not exist.
function CAMI.GetUsergroup(usergroupName)
    return usergroups[usergroupName]
end

--- Checks to see if potentialAncestor is an ancestor of usergroupName.
--- All usergroups are ancestors of themselves.
---
--- Examples:
--- * `user` is an ancestor of `admin` and also `superadmin`
--- * `admin` is an ancestor of `superadmin`, but not `user`
--- @param usergroupName string @The usergroup to query
--- @param potentialAncestor string @The ancestor to query
--- @return boolean @Whether usergroupName inherits potentialAncestor.
function CAMI.UsergroupInherits(usergroupName, potentialAncestor)
    repeat
        if usergroupName == potentialAncestor then return true end

        usergroupName = usergroups[usergroupName] and
                         usergroups[usergroupName].Inherits or
                         usergroupName
    until not usergroups[usergroupName] or
          usergroups[usergroupName].Inherits == usergroupName

    -- One can only be sure the usergroup inherits from user if the
    -- usergroup isn't registered.
    return usergroupName == potentialAncestor or potentialAncestor == "user"
end

--- Find the base group a usergroup inherits from.
---
--- This function traverses down the inheritence chain, so for example if you have
--- `user` -> `group1` -> `group2`
--- this function will return `user` if you pass it `group2`.
---
--- ℹ **NOTE**: All usergroups must eventually inherit either user, admin or superadmin.
--- @param usergroupName string @The name of the usergroup
--- @return "'user'" | "'admin'" | "'superadmin'" @The name of the root usergroup
function CAMI.InheritanceRoot(usergroupName)
    if not usergroups[usergroupName] then return end

    local inherits = usergroups[usergroupName].Inherits
    while inherits ~= usergroups[usergroupName].Inherits do
        usergroupName = usergroups[usergroupName].Inherits
    end

    return usergroupName
end

--- Registers an addon privilege with CAMI.
---
--- ⚠ **Warning**: This should only be used by addons. Admin mods must *NOT*
---  register their privileges using this function.
--- @param privilege CAMI_PRIVILEGE
--- @return CAMI_PRIVILEGE @The privilege given as argument.
function CAMI.RegisterPrivilege(privilege)
    privileges[privilege.Name] = privilege

    hook.Call("CAMI.OnPrivilegeRegistered", nil, privilege)

    return privilege
end

--- Unregisters a privilege from CAMI.
--- This will call a hook that will notify any admin mods of the removal.
---
--- ⚠ **Warning**: Call only when the privilege is to be permanently removed.
--- @param privilegeName string @The name of the privilege.
--- @return boolean @Whether the unregistering succeeded.
function CAMI.UnregisterPrivilege(privilegeName)
    if not privileges[privilegeName] then return false end

    local privilege = privileges[privilegeName]
    privileges[privilegeName] = nil

    hook.Call("CAMI.OnPrivilegeUnregistered", nil, privilege)

    return true
end

--- Retrieves all registered privileges.
--- @return CAMI_PRIVILEGE[] @All privileges indexed by their names.
function CAMI.GetPrivileges()
    return privileges
end

--- Receives information about a privilege.
--- @param privilegeName string
--- @return CAMI_PRIVILEGE | nil
function CAMI.GetPrivilege(privilegeName)
    return privileges[privilegeName]
end

-- Default access handler
local defaultAccessHandler = {["CAMI.PlayerHasAccess"] =
    function(_, actorPly, privilegeName, callback, targetPly, extraInfoTbl)
        -- The server always has access in the fallback
        if not IsValid(actorPly) then return callback(true, "Fallback.") end

        local priv = privileges[privilegeName]

        local fallback = extraInfoTbl and (
            not extraInfoTbl.Fallback and actorPly:IsAdmin() or
            extraInfoTbl.Fallback == "user" and true or
            extraInfoTbl.Fallback == "admin" and actorPly:IsAdmin() or
            extraInfoTbl.Fallback == "superadmin" and actorPly:IsSuperAdmin())


        if not priv then return callback(fallback, "Fallback.") end

        local hasAccess =
            priv.MinAccess == "user" or
            priv.MinAccess == "admin" and actorPly:IsAdmin() or
            priv.MinAccess == "superadmin" and actorPly:IsSuperAdmin()

        if hasAccess and priv.HasAccess then
            hasAccess = priv:HasAccess(actorPly, targetPly)
        end

        callback(hasAccess, "Fallback.")
    end,
    ["CAMI.SteamIDHasAccess"] =
    function(_, _, _, callback)
        callback(false, "No information available.")
    end
}

--- @class CAMI_ACCESS_EXTRA_INFO
--- @field Fallback "'user'" | "'admin'" | "'superadmin'" @Fallback status for if the privilege doesn't exist. Defaults to `admin`.
--- @field IgnoreImmunity boolean @Ignore any immunity mechanisms an admin mod might have.
--- @field CommandArguments table @Extra arguments that were given to the privilege command.

--- Checks if a player has access to a privilege
--- (and optionally can execute it on targetPly)
---
--- This function is designed to be asynchronous but will be invoked
---  synchronously if no callback is passed.
---
--- ⚠ **Warning**: If the currently installed admin mod does not support
---                 synchronous queries, this function will throw an error!
--- @param actorPly GPlayer @The player to query
--- @param privilegeName string @The privilege to query
--- @param callback fun(hasAccess: boolean, reason: string|nil) @Callback to receive the answer, or nil for synchronous
--- @param targetPly GPlayer | nil @Optional - target for if the privilege effects another player (eg kick/ban)
--- @param extraInfoTbl CAMI_ACCESS_EXTRA_INFO | nil @Table of extra information for the admin mod
--- @return boolean | nil @Synchronous only - if the player has the privilege
--- @return string | nil @Synchronous only - optional reason from admin mod
function CAMI.PlayerHasAccess(actorPly, privilegeName, callback, targetPly,
extraInfoTbl)
    local hasAccess, reason = nil, nil
    local callback_ = callback or function(hA, r) hasAccess, reason = hA, r end

    hook.Call("CAMI.PlayerHasAccess", defaultAccessHandler, actorPly,
        privilegeName, callback_, targetPly, extraInfoTbl)

    if callback ~= nil then return end

    if hasAccess == nil then
        local err = [[The function CAMI.PlayerHasAccess was used to find out
        whether Player %s has privilege "%s", but an admin mod did not give an
        immediate answer!]]
        error(string.format(err,
            actorPly:IsPlayer() and actorPly:Nick() or tostring(actorPly),
            privilegeName))
    end

    return hasAccess, reason
end

--- Get all the players on the server with a certain privilege
--- (and optionally who can execute it on targetPly)
---
--- ℹ **NOTE**: This is an asynchronous function!
--- @param privilegeName string @The privilege to query
--- @param callback fun(players: GPlayer[]) @Callback to receive the answer
--- @param targetPly GPlayer | nil @Optional - target for if the privilege effects another player (eg kick/ban)
--- @param extraInfoTbl CAMI_ACCESS_EXTRA_INFO | nil @Table of extra information for the admin mod
function CAMI.GetPlayersWithAccess(privilegeName, callback, targetPly,
extraInfoTbl)
    local allowedPlys = {}
    local allPlys = player.GetAll()
    local countdown = #allPlys

    local function onResult(ply, hasAccess, _)
        countdown = countdown - 1

        if hasAccess then table.insert(allowedPlys, ply) end
        if countdown == 0 then callback(allowedPlys) end
    end

    for _, ply in ipairs(allPlys) do
        CAMI.PlayerHasAccess(ply, privilegeName,
            function(...) onResult(ply, ...) end,
            targetPly, extraInfoTbl)
    end
end

--- @class CAMI_STEAM_ACCESS_EXTRA_INFO
--- @field IgnoreImmunity boolean @Ignore any immunity mechanisms an admin mod might have.
--- @field CommandArguments table @Extra arguments that were given to the privilege command.

--- Checks if a (potentially offline) SteamID has access to a privilege
--- (and optionally if they can execute it on a target SteamID)
---
--- ℹ **NOTE**: This is an asynchronous function!
--- @param actorSteam string | nil @The SteamID to query
--- @param privilegeName string @The privilege to query
--- @param callback fun(hasAccess: boolean, reason: string|nil) @Callback to receive  the answer
--- @param targetSteam string | nil @Optional - target SteamID for if the privilege effects another player (eg kick/ban)
--- @param extraInfoTbl CAMI_STEAM_ACCESS_EXTRA_INFO | nil @Table of extra information for the admin mod
function CAMI.SteamIDHasAccess(actorSteam, privilegeName, callback,
targetSteam, extraInfoTbl)
    hook.Call("CAMI.SteamIDHasAccess", defaultAccessHandler, actorSteam,
        privilegeName, callback, targetSteam, extraInfoTbl)
end

--- Signify that your admin mod has changed the usergroup of a player. This
--- function communicates to other admin mods what it thinks the usergroup
--- of a player should be.
---
--- Listen to the hook to receive the usergroup changes of other admin mods.
--- @param ply GPlayer @The player for which the usergroup is changed
--- @param old string @The previous usergroup of the player.
--- @param new string @The new usergroup of the player.
--- @param source any @Identifier for your own admin mod. Can be anything.
function CAMI.SignalUserGroupChanged(ply, old, new, source)
    hook.Call("CAMI.PlayerUsergroupChanged", nil, ply, old, new, source)
end

--- Signify that your admin mod has changed the usergroup of a disconnected
--- player. This communicates to other admin mods what it thinks the usergroup
--- of a player should be.
---
--- Listen to the hook to receive the usergroup changes of other admin mods.
--- @param steamId string @The steam ID of the player for which the usergroup is changed
--- @param old string @The previous usergroup of the player.
--- @param new string @The new usergroup of the player.
--- @param source any @Identifier for your own admin mod. Can be anything.
function CAMI.SignalSteamIDUserGroupChanged(steamId, old, new, source)
    hook.Call("CAMI.SteamIDUsergroupChanged", nil, steamId, old, new, source)
end
]=])

