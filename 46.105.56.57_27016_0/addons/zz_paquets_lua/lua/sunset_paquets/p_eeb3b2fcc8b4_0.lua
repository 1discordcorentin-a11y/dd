-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_eeb3b2fcc8b4.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_sunset_afk_v2/lua/","main/clientside/ui/currencyFrame.lua",[=[
--[[
    ConfirmMenu - sunset_afk_v2 (DHTML)

    Petit menu de confirmation centré (« Êtes-vous sûr de vouloir passer en
    mode AFK ? »), affiché lors du onPlayerRequestGoAFK (commande /afk ou PNJ).
    Refait en DHTML dans le style des autres menus Sunset (F4 / échap / écran
    AFK) : carte centrée sur fond assombri, boutons Oui / Non.

    Signature conservée : sunsetAFK:GenerateConfirmMenu(sTitle, sDesc, fcYes, fcNo)
    (appelée par clientside/network.lua)

    Raccourcis : Entrée = Oui, Échap = Non, clic sur le fond = Non.
]]

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav"
}

-- ============================================================================
-- TEMPLATE HTML (carte centrée)
-- ============================================================================

local sConfirmHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --card:rgba(255,255,255,.04); --card2:rgba(255,255,255,.08);
    --stroke:rgba(255,255,255,.09); --stroke2:rgba(255,255,255,.18);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 60, 100vw / 100))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
button{font-family:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.9));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}

#window{position:absolute;left:50%;top:50%;width:30rem;transform:translate(-50%,-50%);border-radius:1.2rem;overflow:hidden;background:linear-gradient(165deg,#161c3a 0%,#0e1126 55%,#140f24 100%);border:1px solid var(--stroke);box-shadow:0 1.5rem 2rem rgba(0,0,0,.55);animation:popIn .32s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:20rem;height:20rem;left:-8rem;top:-10rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}

body.closing #dim{animation:dimOut .2s ease forwards}
body.closing #window{animation:popOut .2s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}

#head{position:relative;display:flex;align-items:center;gap:.8rem;padding:1.05rem 1.2rem;border-bottom:1px solid var(--stroke);z-index:1}
#head .tile{width:2.6rem;height:2.6rem;border-radius:.75rem;background:var(--grad);display:flex;align-items:center;justify-content:center;flex-shrink:0;box-shadow:0 .35rem 1rem rgba(255,99,79,.35)}
#head .tile svg{width:1.3rem;height:1.3rem;color:#fff}
#head .ht{flex:1;min-width:0}
#head .ht h1{font-size:1rem;font-weight:800}
#head .ht p{font-size:.72rem;color:var(--muted);font-weight:600}
#closeBtn{width:2.2rem;height:2.2rem;border-radius:.6rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:all .15s ease;flex-shrink:0}
#closeBtn svg{width:.95rem;height:.95rem}
#closeBtn:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}

#bodyTxt{position:relative;padding:1.35rem 1.5rem 1.15rem;text-align:center;z-index:1}
#cTitle{font-size:1.12rem;font-weight:800;line-height:1.4;white-space:pre-line}
#cDesc{margin-top:.55rem;font-size:.84rem;font-weight:600;color:var(--muted);line-height:1.55;white-space:pre-line}

#btns{position:relative;display:flex;gap:.8rem;padding:0 1.5rem 1.4rem;z-index:1}
.btn{flex:1;display:flex;align-items:center;justify-content:center;gap:.55rem;padding:.85rem 1rem;border-radius:.8rem;font-weight:800;font-size:.88rem;cursor:pointer;transition:all .15s ease;border:1px solid transparent}
.btn svg{width:1rem;height:1rem}
.btn:active{transform:scale(.97)}
#btnYes{background:rgba(46,230,168,.14);border-color:rgba(46,230,168,.4);color:var(--green)}
#btnYes:hover{background:var(--green);border-color:var(--green);color:#06281c;box-shadow:0 .4rem 1.4rem rgba(46,230,168,.3)}
#btnNo{background:rgba(255,93,108,.12);border-color:rgba(255,93,108,.4);color:var(--red)}
#btnNo:hover{background:var(--red);border-color:var(--red);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,93,108,.3)}

#hint{position:relative;text-align:center;padding:0 1.5rem 1.1rem;font-size:.68rem;font-weight:600;color:var(--muted2);z-index:1}
#hint b{color:var(--muted);font-weight:800}
</style>
</head>
<body>
<div id="dim"></div>
<div id="window">
    <header id="head">
        <div class="tile"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg></div>
        <div class="ht"><h1>Zone AFK</h1><p>Menu de confirmation</p></div>
        <button id="closeBtn"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg></button>
    </header>
    <div id="bodyTxt">
        <div id="cTitle"></div>
        <div id="cDesc"></div>
    </div>
    <div id="btns">
        <button class="btn" id="btnYes"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"/></svg><span>Oui, je suis sûr</span></button>
        <button class="btn" id="btnNo"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg><span>Non, j'annule</span></button>
    </div>
    <div id="hint"><b>Entrée</b> pour confirmer — <b>Échap</b> pour annuler</div>
</div>
<script>
var DATA = __PAYLOAD__;
var state = {closing:false};

function snd(k){try{gmod.PlaySound(k);}catch(e){}}

function answer(bYes){
    if(state.closing) return;
    state.closing = true;
    document.body.classList.add('closing');
    snd('click');
    try{gmod.Answer(!!bYes);}catch(e){}
}

document.getElementById('cTitle').textContent = DATA.title || '';
document.getElementById('cDesc').textContent = DATA.desc || '';

document.getElementById('btnYes').onclick = function(){ answer(true); };
document.getElementById('btnNo').onclick = function(){ answer(false); };
document.getElementById('closeBtn').onclick = function(){ answer(false); };
document.getElementById('dim').onclick = function(){ answer(false); };
document.getElementById('btnYes').onmouseenter = function(){ snd('hover'); };
document.getElementById('btnNo').onmouseenter = function(){ snd('hover'); };

document.addEventListener('keydown', function(e){
    if(e.keyCode === 13){ e.preventDefault(); answer(true); }
    else if(e.keyCode === 27){ e.preventDefault(); answer(false); }
});

try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

-- ============================================================================
-- MENU (Lua)
-- ============================================================================

function sunsetAFK:GenerateConfirmMenu(sTitle, sDesc, fcYes, fcNo)

    -- Clients 32 bits (ou sunset_ui_lua 1) : popup en Lua pur, sans Chromium
    -- (currencyFrame_lua.lua). Le HTML ci-dessous reste la version 64 bits.
    if SunsetUI and SunsetUI.UseLua() and self.GenerateConfirmMenuLua then
        return self:GenerateConfirmMenuLua(sTitle, sDesc, fcYes, fcNo)
    end

    if IsValid(self.vConfirmMenu) then
        self.vConfirmMenu:Remove()
    end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    vFrame.Paint = function() end

    -- Fermeture Échap garantie quel que soit le panel qui a le focus :
    -- input.IsKeyDown lit l'état brut du clavier (indépendant du focus VGUI).
    -- On attend d'abord le relâchement de la touche qui vient d'ouvrir le menu.
    vFrame.bEscArmed = false
    vFrame.Think = function(s)
        if input.IsKeyDown(KEY_ESCAPE) then
            if s.bEscArmed then
                s.bEscArmed = false
                if IsValid(s.vHTML) then
                    s.vHTML:QueueJavascript("document.getElementById('btnNo').click();")
                end
            end
        else
            s.bEscArmed = true
        end
    end

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML

    -- Bridge JS -> Lua : réponse Oui/Non (le JS lance son fondu de fermeture
    -- AVANT d'appeler, le Lua laisse 0.22s à l'animation puis supprime)
    local bAnswered = false
    vHTML:AddFunction("gmod", "Answer", function(bYes)
        if bAnswered then return end
        bAnswered = true

        timer.Simple(0.22, function()
            if IsValid(vFrame) then vFrame:Remove() end
        end)

        local fcCallback = bYes and fcYes or fcNo
        if isfunction(fcCallback) then
            local bOk, sError = pcall(fcCallback)
            if not bOk then print("[SunsetAFK] Confirm callback error:", sError) end
        end
    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- Page prête : focus clavier au CEF (Entrée / Échap gérés par le JS)
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)

    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    local sJson = util.TableToJSON({
        title = sTitle or "Êtes-vous sûr ?",
        desc = sDesc or "",
    }) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = sConfirmHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML lui-même : fix connu pour que la frappe clavier
    -- atteigne réellement le CEF
    vHTML:MakePopup()

    self.vConfirmMenu = vFrame

end
]=])
A("addons/opti_sunset_afk_v2/lua/","main/clientside/ui/currencyFrame_lua.lua",[=[
--[[
    ConfirmMenu - sunset_afk_v2 (version Lua pure, clients 32 bits)

    Même popup que currencyFrame.lua (DHTML), dessinée en VGUI + surface avec
    le kit SunsetUI (opti_lib_sunsetlibrary/client/cl_sui.lua). En 32 bits,
    chaque DHTML lance un Chromium qui fait déborder la mémoire du jeu.

    Routage : sunsetAFK:GenerateConfirmMenu bascule ici quand
    SunsetUI.UseLua() est vrai (même signature, mêmes callbacks).

    Raccourcis : Entrée = Oui, Échap / clic sur le fond / X = Non.
    Une seule réponse par popup ; une nouvelle popup remplace l'ancienne sans
    appeler ses callbacks (comme la version HTML).

    Définit aussi le bouton "SunsetAFK.Button", réutilisé par body_lua.lua.
]]

local sunsetAFK = sunsetAFK
local SUI = SunsetUI
local C = SUI and SUI.Col

local mOpaqueLeft   = Material("vgui/gradient-l") -- opaque à gauche -> transparent à droite
local mOpaqueRight  = Material("vgui/gradient-r") -- opaque à droite -> transparent à gauche
local mOpaqueTop    = Material("vgui/gradient-u") -- opaque en haut -> transparent en bas

-- Couleurs du CSS pré-mélangées sur le fond de la carte (opaques)
local cDim     = Color(6, 8, 18, 200)     -- radial rgba(10,13,28,.62) -> rgba(4,6,14,.9)
local cYesBg   = Color(21, 49, 60)        -- rgba(46,230,168,.14)
local cYesLine = Color(29, 104, 92)       -- rgba(46,230,168,.4)
local cYesTxtH = Color(6, 40, 28)         -- #06281c (texte sur vert plein)
local cNoBg    = Color(46, 29, 50)        -- rgba(255,93,108,.12)
local cNoLine  = Color(112, 49, 68)       -- rgba(255,93,108,.4)

-- ============================================================================
-- STENCIL SANS FONCTION ANONYME (rien d'alloué par image)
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

-- ============================================================================
-- BOUTON "SunsetAFK.Button" : fond / liseré / texte qui glissent vers les
-- couleurs de survol, icône seule ou icône + texte centrés.
-- (aussi utilisé par l'écran AFK : body_lua.lua)
-- ============================================================================

local BUTTON = {}

function BUTTON:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.fHover = 0
    self.iRadius = 6
    self.iIcon = 16
    self.iGap = 0
    self.iTextW = 0
    self.cTmpBg = Color(0, 0, 0)
    self.cTmpLine = Color(0, 0, 0)
    self.cTmpTxt = Color(0, 0, 0)
end

-- Couleurs repos -> survol : fond, liseré, texte (et icône)
function BUTTON:SetColors(cBg, cBgH, cLine, cLineH, cTxt, cTxtH)
    self.cBg, self.cBgH = cBg, cBgH
    self.cLine, self.cLineH = cLine, cLineH
    self.cTxt, self.cTxtH = cTxt, cTxtH
end

-- Contenu : icône seule (sLabel nil) ou icône + texte
function BUTTON:SetContent(sIcon, iIcon, sLabel, sFont, iGap)
    self.sIcon, self.iIcon = sIcon, iIcon
    self.sLabel, self.sFont = sLabel, sFont
    self.iGap = iGap or 0
    self.iTextW = (sLabel and sFont) and SUI.TextSize(sLabel, sFont) or 0
end

-- Largeur idéale avec iPadX de chaque côté
function BUTTON:GetContentWide(iPadX)
    local iW = self.iIcon + self.iTextW
    if self.sLabel then iW = iW + self.iGap end
    return iW + (iPadX or 0) * 2
end

function BUTTON:OnCursorEntered()
    if self.OnHover then self:OnHover() end
end

function BUTTON:Paint(w, h)
    self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
    local f = self.fHover

    SUI.BoxStroke(self.iRadius, 0, 0, w, h,
        SUI.LerpColor(f, self.cBg, self.cBgH, self.cTmpBg),
        SUI.LerpColor(f, self.cLine, self.cLineH, self.cTmpLine))
    local cTxt = SUI.LerpColor(f, self.cTxt, self.cTxtH, self.cTmpTxt)

    local iIcon = self.iIcon
    local y = math.Round((h - iIcon) / 2)
    if not self.sLabel then
        SUI.DrawIcon(self.sIcon, math.Round((w - iIcon) / 2), y, iIcon, cTxt)
        return true
    end

    local x = math.Round((w - iIcon - self.iGap - self.iTextW) / 2)
    SUI.DrawIcon(self.sIcon, x, y, iIcon, cTxt)
    draw.SimpleText(self.sLabel, self.sFont, x + iIcon + self.iGap, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return true
end

vgui.Register("SunsetAFK.Button", BUTTON, "DButton")

-- ============================================================================
-- MENU (Lua)
-- ============================================================================

function sunsetAFK:GenerateConfirmMenuLua(sTitle, sDesc, fcYes, fcNo)

    -- Une nouvelle popup remplace l'ancienne (sans réponse, comme en HTML)
    if IsValid(self.vConfirmMenu) then
        self.vConfirmMenu:Remove()
    end

    sTitle = tostring(sTitle or "Êtes-vous sûr ?")
    sDesc = tostring(sDesc or "")

    local R = SUI.R

    -- Polices (résolues une fois, jamais dans un Paint)
    local sFontHead    = SUI.Font("Bold", 1)
    local sFontHeadSub = SUI.Font("SemiBold", 0.72)
    local sFontTitle   = SUI.Font("Bold", 1.12)
    local sFontDesc    = SUI.Font("SemiBold", 0.84)
    local sFontBtn     = SUI.Font("Bold", 0.88)
    local sFontHintB   = SUI.Font("Bold", 0.68)
    local sFontHint    = SUI.Font("SemiBold", 0.68)

    -- Mise en page (rem du CSS d'origine)
    local iW = math.min(R(30), ScrW() - R(1))
    local iPadX = R(1.5)
    local iTextW = iW - iPadX * 2

    local iHeadPadX = R(1.2)
    local iTile = R(2.6)
    local iHeadH = R(1.05) * 2 + iTile
    local iHeadMid = math.Round(iHeadH / 2)
    local iHeadTextX = iHeadPadX + iTile + R(0.8)
    local iCloseS = R(2.2)

    -- Titre / description : "white-space:pre-line" (retours à la ligne + césure)
    local tTitle = SUI.Wrap(sTitle, sFontTitle, iTextW)
    local tDesc = (sDesc ~= "") and SUI.Wrap(sDesc, sFontDesc, iTextW) or {}
    local iTitleStep = R(1.12 * 1.4)
    local iDescStep = R(0.84 * 1.55)

    local iTitleY = iHeadH + 1 + R(1.35)
    local iDescY = iTitleY + #tTitle * iTitleStep + R(0.55)
    local iBodyEnd = (#tDesc > 0) and (iDescY + #tDesc * iDescStep) or (iTitleY + #tTitle * iTitleStep)
    iBodyEnd = iBodyEnd + R(1.15)

    local iBtnY = iBodyEnd
    local iBtnH = R(2.8)
    local iBtnGap = R(0.8)
    local iBtnW = math.floor((iTextW - iBtnGap) / 2)

    local iHintCY = iBtnY + iBtnH + R(1.4) + math.Round(R(0.68 * 1.4) / 2)
    local iH = iHintCY + math.Round(R(0.68 * 1.4) / 2) + R(1.1)

    -- Indice clavier : "<b>Entrée</b> pour confirmer - <b>Échap</b> pour annuler"
    local tHint = {
        { "Entrée", sFontHintB, C.Muted },
        { " pour confirmer - ", sFontHint, C.Muted2 },
        { "Échap", sFontHintB, C.Muted },
        { " pour annuler", sFontHint, C.Muted2 },
    }
    local iHintW = 0
    for _, t in ipairs(tHint) do
        t[4] = SUI.TextSize(t[1], t[2])
        iHintW = iHintW + t[4]
    end

    -- Menu plein écran assombri (Échap / clic dehors = SUI.Menu:Close)
    local vMenu, vWin = SUI.CreateMenu({ w = 30, h = 20, cDim = cDim })
    vMenu.bSunsetLua = true
    vWin:SetSize(iW, math.min(iH, ScrH() - R(1)))
    vWin:Center()

    -- Réponse unique : Oui / Non (Échap, fond, X et Non passent tous par ici)
    local bAnswered = false
    local function Answer(bYes)
        if bAnswered then return end
        bAnswered = true

        SUI.Sound("click")
        if IsValid(vMenu) then vMenu:Close() end

        local fcCallback = bYes and fcYes or fcNo
        if isfunction(fcCallback) then
            local bOk, sError = pcall(fcCallback)
            if not bOk then print("[SunsetAFK] Confirm callback error:", sError) end
        end
    end

    -- Toute fermeture qui n'est pas un "Oui" vaut "Non"
    function vMenu:OnClose()
        Answer(false)
    end

    -- Petite entrée en glissant vers le haut + Entrée = Oui
    local iY0 = vWin:GetY()
    local iSlide = R(0.6)
    local fSlide = 1
    vWin:SetY(iY0 + iSlide)
    vMenu.bEnterArmed = false

    function vMenu:OnThink()
        if fSlide > 0 then
            fSlide = SUI.Approach(fSlide, 0, 12)
            if IsValid(vWin) then vWin:SetY(iY0 + math.Round(iSlide * fSlide)) end
        end

        -- État brut du clavier : marche quel que soit le focus. On attend que la
        -- touche soit relâchée (la popup peut s'ouvrir sur l'Entrée du chat).
        if input.IsKeyDown(KEY_ENTER) or input.IsKeyDown(KEY_PAD_ENTER) then
            if self.bEnterArmed and not self.bClosing and SUI.tOpen[#SUI.tOpen] == self and not gui.IsGameUIVisible() then
                self.bEnterArmed = false
                Answer(true)
            end
        else
            self.bEnterArmed = true
        end
    end

    function vWin:Paint(w, h)
        PaintWindow(self.iRadius, w, h)

        -- En-tête : tuile dégradée + lune, titres, séparateur
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(1, iHeadH, w - 2, 1)

        local iTileY = iHeadMid - iTile / 2
        AccentBox(R(0.75), iHeadPadX, iTileY, iTile, iTile)
        SUI.DrawIconC("moon", iHeadPadX + iTile / 2, iHeadMid, R(1.3), C.White)

        draw.SimpleText("Zone AFK", sFontHead, iHeadTextX, iHeadMid + R(0.12), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("Menu de confirmation", sFontHeadSub, iHeadTextX, iHeadMid + R(0.06), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- Titre + description centrés
        local cx = w / 2
        for i = 1, #tTitle do
            draw.SimpleText(tTitle[i], sFontTitle, cx, iTitleY + (i - 0.5) * iTitleStep, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        for i = 1, #tDesc do
            draw.SimpleText(tDesc[i], sFontDesc, cx, iDescY + (i - 0.5) * iDescStep, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- Indice clavier
        local x = math.Round((w - iHintW) / 2)
        for i = 1, #tHint do
            local t = tHint[i]
            draw.SimpleText(t[1], t[2], x, iHintCY, t[3], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + t[4]
        end
    end

    -- Bouton X (= Non)
    local vClose = vWin:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetRadius(R(0.6))
    vClose:SetClickSound(false) -- le son est joué par Answer
    vClose:SetSize(iCloseS, iCloseS)
    vClose:SetPos(iW - iHeadPadX - iCloseS, math.Round((iHeadH - iCloseS) / 2))
    function vClose:DoClick() Answer(false) end

    -- Oui (vert) / Non (rouge) : fond teinté, plein au survol
    local vYes = vWin:Add("SunsetAFK.Button")
    vYes:SetPos(iPadX, iBtnY)
    vYes:SetSize(iBtnW, iBtnH)
    vYes.iRadius = R(0.8)
    vYes:SetColors(cYesBg, C.Green, cYesLine, C.Green, C.Green, cYesTxtH)
    vYes:SetContent("check", R(1), "Oui, je suis sûr", sFontBtn, R(0.55))
    function vYes:OnHover() SUI.Sound("hover") end
    function vYes:DoClick() Answer(true) end

    local vNo = vWin:Add("SunsetAFK.Button")
    vNo:SetPos(iPadX + iTextW - iBtnW, iBtnY)
    vNo:SetSize(iBtnW, iBtnH)
    vNo.iRadius = R(0.8)
    vNo:SetColors(cNoBg, C.Red, cNoLine, C.Red, C.Red, C.White)
    vNo:SetContent("x", R(1), "Non, j'annule", sFontBtn, R(0.55))
    function vNo:OnHover() SUI.Sound("hover") end
    function vNo:DoClick() Answer(false) end

    self.vConfirmMenu = vMenu
    return vMenu

end
]=])
A("addons/opti_sunset_afk_v2/lua/","main/sh_config.lua",[=[
-- ============================================================
-- SHARED CONFIG - sunset_afk_v2
-- Tout ce qui est ici est accessible côté serveur ET client
-- (le cookie clicker a été retiré : plus de VIP / niveaux / coûts d'upgrade)
-- ============================================================

if sunsetAFK.config then table.Empty(sunsetAFK.config)
else sunsetAFK.config={} end

local cfg = sunsetAFK.config

cfg.command = "/afk"
cfg.secondsCooldown = 5
cfg.moneyGeneratedPerGeneration = 500
cfg.sunCoinGeneratedPerGeneration = 1
cfg.secondsPerMoneyGeneration = 60
cfg.moneyGenerationsPerSunCoinGeneration = 10  -- 10 x 60s = 10 min

cfg.afkPosition = Vector(673, -292, -12598)

-- Textes de l'écran AFK (DHTML)
cfg.welcomeText = "Bienvenue en Zone AFK !"
cfg.motivationText = "Reste AFK ici et gagne des Suncoins boutique F1 et de l'argent !"
cfg.nightModeOffText = "Appuie sur n'importe quelle touche pour quitter le mode nuit."

-- ============================================================
-- AUTO-AFK POLICE
-- Si un joueur sur un job police reste immobile (position ET angle de vue
-- inchangés) pendant un certain temps, il est automatiquement envoyé en zone AFK.
-- ============================================================

cfg.policeAutoAFK = {
    enabled = true,

    -- Durée d'inactivité avant l'envoi automatique en zone AFK (en secondes)
    inactivitySeconds = 15 * 60,    -- 15 minutes

    -- Fréquence de vérification (en secondes). Plus c'est bas, plus c'est précis,
    -- mais plus le serveur fait de checks. 5s est un bon compromis.
    checkInterval = 5,

    -- Jobs police concernés. On résout d'abord via les globals DarkRP
    -- (TEAM_POLICE / TEAM_CHIEF) s'ils existent, sinon on compare par nom de job.
    jobNames = {
        ["Policier"]              = true,   -- TEAM_POLICE
        ["*VIP* Chef de Police"]  = true,   -- TEAM_CHIEF
    },

    -- Tolérances : en-dessous, on considère que le joueur n'a pas bougé.
    minMoveDistance = 4,    -- units (distance de déplacement mini pour être "actif")
    minAngleDelta   = 5,    -- degrés (variation d'angle de vue mini pour être "actif")
}

-- ============================================================
-- Calculs dérivés (NE PAS modifier ces lignes)
-- ============================================================

cfg.secondsPerSunCoinGeneration = cfg.moneyGenerationsPerSunCoinGeneration * cfg.secondsPerMoneyGeneration
]=])
A("addons/opti_sunset_characterscreator/lua/","sunset_characterscreator/client/cl_interfaces.lua",[=[
--[[
    Sunset Characters Creator - Interfaces Client (UI DHTML)

    Toute l'interface (slots, création, renommage, confirmation de suppression)
    est rendue en HTML/CSS/JS dans un panel DHTML plein écran, même pattern que
    opti_sunset_f4menu / opti_sunset_playerload.

    Communication:
      - Lua -> JS : payload JSON injecté dans le HTML à l'ouverture,
                    toasts d'erreur via QueueJavascript (SCCToast)
      - JS -> Lua : interface "gmod" (DHTML:AddFunction)

    Les aperçus 3D (slots, tuiles de modèles, aperçu de création) et l'avatar
    Steam restent des panels Lua (DModelPanel / Sunset:CercleAvatar) superposés
    au HTML : le JS envoie les rectangles (getBoundingClientRect) où les placer,
    après la fin des animations d'entrée (mesurer pendant un transform fausse
    les rects).
]]

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav"
}

-- Échappe une string pour l'injecter dans un string literal JS entre quotes
local function JsStr(s)
    s = tostring(s or "")
    return (s:gsub("\\", "\\\\"):gsub("'", "\\'"):gsub("\r", ""):gsub("\n", "\\n"))
end

-- ============================================
-- VÉRIFICATIONS DE NOM
-- ============================================

-- Valide une identité complète. Retourne nil si ok, sinon le message d'erreur.
-- Les règles (caractères autorisés + mots interdits) viennent des helpers
-- partagés de sh_config : client et serveur appliquent EXACTEMENT la même chose.
local function CheckIdentity(sFirstName, sLastName)

    -- ---- Prénom ----
    if not isstring(sFirstName) or sFirstName == "" or #sFirstName < 3 then
        return "Vous devez avoir un minimum de 3 caractères dans votre prénom"
    elseif #sFirstName > SCC.Config.MaxCharFirstName then
        return ("Vous ne devez pas dépasser la limite de %i caractères dans votre prénom"):format(SCC.Config.MaxCharFirstName)
    end

    if not SCC:IsNameCharsValid(sFirstName) then
        return "Votre prénom ne doit contenir ni espace, ni chiffre, ni caractère spécial"
    end

    if SCC:ContainsBlockedWord(sFirstName, SCC.Config.DisableWordsFirstName) then
        return "Vous avez utilisé un mot interdit dans votre prénom, veuillez en choisir un autre"
    end

    -- ---- Nom de famille ----
    if not isstring(sLastName) or sLastName == "" or #sLastName < 4 then
        return "Vous devez avoir un minimum de 4 caractères dans votre nom de famille"
    elseif #sLastName > SCC.Config.MaxCharLastName then
        return ("Vous ne devez pas dépasser la limite de %i caractères dans votre nom"):format(SCC.Config.MaxCharLastName)
    end

    if not SCC:IsNameCharsValid(sLastName) then
        return "Votre nom de famille ne doit contenir ni espace, ni chiffre, ni caractère spécial"
    end

    if SCC:ContainsBlockedWord(sLastName, SCC.Config.DisableWordsLastName) then
        return "Vous avez utilisé un mot interdit dans votre nom, veuillez en choisir un autre"
    end

    return nil

end

-- ============================================
-- PAYLOAD
-- ============================================

local function BuildPayload(tChars, bNoAnim)

    local sGroup = IsValid(LocalPlayer()) and LocalPlayer():GetUserGroup() or "user"
    local bAccessThree = SCC.Config.RanksAccessCharThree[sGroup] and true or false
    -- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026)
    if not bAccessThree and SunsetVIP and IsValid(LocalPlayer()) then bAccessThree = SunsetVIP.Dans(LocalPlayer(), SCC.Config.RanksAccessCharThree) end

    local tSlots = {}
    for i = 1, 3 do
        if tChars[i] then
            tSlots[i] = { used = true, name = tChars[i].sName or "" }
        else
            tSlots[i] = { used = false, locked = (i == 3 and not bAccessThree) }
        end
    end

    return {
        noAnim = bNoAnim and true or false,
        server = SCC.Config.ServerName or "",
        logo = SCC.Config.LogoURL or "",
        player = IsValid(LocalPlayer()) and LocalPlayer():SteamName() or "Chargement...",
        slots = tSlots,
        models = #SCC.Config.ModelsAvailable,
        maxFirst = SCC.Config.MaxCharFirstName,
        maxLast = SCC.Config.MaxCharLastName
    }

end

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#0a0d1c; --bg1:#0f1326;
    --card:rgba(255,255,255,.035); --card2:rgba(255,255,255,.07);
    --stroke:rgba(255,255,255,.08); --stroke2:rgba(255,255,255,.16);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit}
input{font-family:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}

#win{position:absolute;left:50%;top:50%;width:70rem;height:44.5rem;transform:translate(-50%,-50%);display:flex;flex-direction:column;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#win:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.14),transparent 65%);pointer-events:none}
#win:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-16rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}
body.noanim #dim{animation-duration:0s}
body.noanim #win{animation-duration:0s}

body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #win{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}

/* ---------- Header ---------- */
#top{height:4.8rem;flex-shrink:0;display:flex;align-items:center;gap:.9rem;padding:0 1.4rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015);position:relative;z-index:2}
#brand{flex:1;min-width:0;display:flex;align-items:center;gap:.9rem}
#logoImg{height:3rem;max-width:15rem;object-fit:contain;filter:drop-shadow(0 .3rem .8rem rgba(0,0,0,.45))}
#brandFb{display:none;align-items:center;gap:.7rem;min-width:0}
#brandFb h1{font-size:1.2rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.brandIco{width:2.7rem;height:2.7rem;border-radius:.8rem;background:var(--grad);display:flex;align-items:center;justify-content:center;flex-shrink:0;box-shadow:0 .35rem 1rem rgba(255,99,79,.35)}
.brandIco svg{width:1.3rem;height:1.3rem;color:#fff}
#brandSep{width:1px;height:2.1rem;background:var(--stroke2);flex-shrink:0}
#brandSub{font-size:.82rem;color:var(--muted);font-weight:700;white-space:nowrap}
#plyChip{display:flex;align-items:center;gap:.7rem;padding:.45rem .6rem .45rem .45rem;border-radius:2rem;background:var(--card);border:1px solid var(--stroke)}
#avRing{width:2.7rem;height:2.7rem;border-radius:50%;padding:2px;background:var(--grad);flex-shrink:0}
#avSlot{width:100%;height:100%;border-radius:50%;background:#0c1024;overflow:hidden}
#plyChip .ptx{min-width:0;padding-right:.4rem}
#plyChip b{display:block;font-size:.88rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#plyChip span{display:block;font-size:.7rem;color:var(--acc1);font-weight:800}

/* ---------- Slots ---------- */
#slots{flex:1;min-height:0;display:flex;gap:1rem;padding:1.1rem 1.4rem;position:relative;z-index:1}
.slot{flex:1;min-width:0;display:flex;flex-direction:column;background:var(--card);border:1px solid var(--stroke);border-radius:1rem;overflow:hidden;position:relative;opacity:0;animation:rise .5s cubic-bezier(.2,.7,.3,1) forwards}
.slot:nth-child(1){animation-delay:.10s}
.slot:nth-child(2){animation-delay:.18s}
.slot:nth-child(3){animation-delay:.26s}
body.noanim .slot{animation-duration:0s;animation-delay:0s}
@keyframes rise{from{opacity:0;transform:translateY(.9rem)}to{opacity:1;transform:translateY(0)}}
/* Label centré en haut du panneau, sans fond ni bordure (juste le texte).
   text-indent = letter-spacing compense l'espace de fin du letter-spacing. */
.slotTag{position:absolute;top:.95rem;left:0;right:0;text-align:center;line-height:1;font-size:.64rem;font-weight:800;letter-spacing:.16em;text-indent:.16em;color:var(--muted2);z-index:2;pointer-events:none}

/* bordure solide (le CEF GMod casse les tirets dans les coins arrondis).
   margin-top large : laisse une bande propre pour le label "SLOT n" centré */
.modelArea{flex:1;min-height:0;margin:2.4rem .9rem 0;border:1px solid rgba(255,255,255,.10);border-radius:.8rem;background:radial-gradient(ellipse at 50% 88%,rgba(255,122,72,.12),transparent 70%)}
.ident{padding:.75rem 1rem .15rem;text-align:center;flex-shrink:0}
.ident span{font-size:.62rem;letter-spacing:.18em;text-transform:uppercase;color:var(--muted2);font-weight:800}
.ident b{display:block;font-size:1.12rem;margin-top:.15rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.btns{padding:.85rem .9rem .9rem;display:flex;flex-direction:column;gap:.55rem;flex-shrink:0}
.btnRow{display:flex;gap:.55rem}
.btnRow .btn{flex:1}

.btn{padding:.72rem .9rem;border-radius:.7rem;border:none;font-weight:800;font-size:.86rem;cursor:pointer;transition:all .15s ease;display:flex;align-items:center;justify-content:center;gap:.45rem}
.btn svg{width:.95rem;height:.95rem}
.btn.go{background:var(--grad);color:#fff;box-shadow:0 .4rem 1.2rem rgba(255,99,79,.3)}
.btn.go:hover{filter:brightness(1.12);transform:translateY(-1px)}
.btn.go:active{transform:scale(.97)}
.btn.ghost{background:var(--card2);color:var(--muted);border:1px solid var(--stroke)}
.btn.ghost:hover{color:var(--txt);border-color:var(--stroke2)}
.btn.danger{background:var(--card2);color:var(--muted);border:1px solid var(--stroke)}
.btn.danger:hover{color:#fff;background:rgba(255,93,108,.16);border-color:rgba(255,93,108,.5)}
.btn.dangerFull{background:linear-gradient(135deg,#ff5d6c,#ff2e63);color:#fff;box-shadow:0 .4rem 1.2rem rgba(255,46,99,.3)}
.btn.dangerFull:hover{filter:brightness(1.1)}

/* Slot vide / verrouillé */
.ctr{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.45rem;padding:1rem;text-align:center}
.plus{width:5.4rem;height:5.4rem;border-radius:50%;border:2px dashed rgba(255,255,255,.22);background:transparent;display:flex;align-items:center;justify-content:center;color:var(--muted);cursor:pointer;transition:all .2s ease;margin-bottom:.7rem}
.plus svg{width:1.9rem;height:1.9rem}
.plus:hover{border-color:transparent;background:var(--grad);color:#fff;box-shadow:0 .6rem 2rem rgba(255,99,79,.4);transform:scale(1.06)}
.plus:active{transform:scale(.98)}
.ctr h3{font-size:1.08rem;font-weight:800}
.ctr .sub{font-size:.8rem;color:var(--muted);font-weight:600}
.ctr .hint{font-size:.74rem;color:var(--muted2);font-weight:500;max-width:14rem;line-height:1.5;margin-top:.4rem}
.lockIco{width:5.4rem;height:5.4rem;border-radius:50%;background:rgba(255,194,75,.08);border:1px solid rgba(255,194,75,.3);display:flex;align-items:center;justify-content:center;color:var(--gold);margin-bottom:.7rem}
.lockIco svg{width:1.9rem;height:1.9rem}
.bdg{display:inline-flex;align-items:center;gap:.3rem;font-size:.6rem;font-weight:800;padding:.25rem .6rem;border-radius:.4rem;letter-spacing:.08em}
.bdg.vip{background:linear-gradient(135deg,#ffd34b,#ff9d2b);color:#3a2300}
.slot.locked{border-color:rgba(255,194,75,.22)}

/* ---------- Footer ---------- */
#foot{flex-shrink:0;padding:.65rem 1.4rem .95rem;display:flex;align-items:center;justify-content:center;gap:.5rem;color:var(--muted2);font-size:.76rem;font-weight:600;position:relative;z-index:1}
#foot svg{width:.85rem;height:.85rem;color:var(--acc1);opacity:.8}

/* ---------- Modales ---------- */
.modal{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(5,8,18,.66);display:flex;align-items:center;justify-content:center;opacity:0;pointer-events:none;transition:opacity .2s ease;z-index:10}
.modal.open{opacity:1;pointer-events:auto}
.mCard{background:linear-gradient(165deg,#1d2348,#131734);border:1px solid var(--stroke2);border-radius:1.1rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6);padding:1.3rem;transform:scale(.93) translateY(.6rem);transition:transform .25s cubic-bezier(.2,.85,.3,1.12)}
.modal.open .mCard{transform:scale(1) translateY(0)}
#crCard{width:47rem;max-width:94%;display:flex;gap:1.2rem}
#rnCard{width:30rem;max-width:92%}
#cfCard{width:26rem;max-width:92%}

.dHead{display:flex;align-items:flex-start;gap:.6rem}
.dHead h2{font-size:1.1rem;font-weight:800;line-height:1.25}
.dHead p{font-size:.78rem;color:var(--muted);font-weight:500;margin-top:.2rem}
.iconBtn{width:2.2rem;height:2.2rem;border-radius:.6rem;background:var(--card2);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;cursor:pointer;transition:all .15s ease;flex-shrink:0;margin-left:auto}
.iconBtn svg{width:.95rem;height:.95rem}
.iconBtn:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}

/* Création: colonne aperçu */
.crLeft{width:15rem;flex-shrink:0;display:flex;flex-direction:column}
#pvArea{flex:1;min-height:18rem;border:1px solid rgba(255,255,255,.12);border-radius:.9rem;background:radial-gradient(ellipse at 50% 85%,rgba(255,122,72,.12),transparent 70%)}
#pvLabel{text-align:center;font-size:.74rem;color:var(--muted2);font-weight:700;margin-top:.6rem;min-height:1rem}
.crRight{flex:1;min-width:0;display:flex;flex-direction:column}

.fLabel{font-size:.64rem;font-weight:800;text-transform:uppercase;letter-spacing:.12em;color:var(--muted2);margin:.95rem 0 .45rem}
.fLabel:first-child{margin-top:0}
.inRow{display:flex;gap:.7rem}
.field{flex:1;min-width:0}
.field input{width:100%;background:var(--card);border:1px solid var(--stroke);border-radius:.65rem;padding:.65rem .8rem;color:var(--txt);font-size:.9rem;font-weight:600;outline:none;-webkit-user-select:text;user-select:text;transition:border-color .15s}
.field input::placeholder{color:var(--muted2)}
.field input:focus{border-color:var(--acc2)}
.cnt{display:block;text-align:right;font-size:.64rem;color:var(--muted2);font-weight:700;margin-top:.25rem}

#tiles{display:grid;grid-template-columns:repeat(7,1fr);gap:.5rem}
/* hauteur fixe (aspect-ratio nécessite Chromium 88+, le CEF GMod est en 86) */
.tile{position:relative;height:3.5rem;border-radius:.6rem;background:rgba(255,255,255,.045);border:1px solid var(--stroke);cursor:pointer;transition:all .15s ease;overflow:hidden}
.tile:hover{border-color:var(--stroke2);background:rgba(255,255,255,.08)}
.tile.sel{border-color:var(--acc2);box-shadow:0 0 .9rem rgba(255,122,72,.45), inset 0 0 0 1px var(--acc2)}
.tile.sel:after{content:'';position:absolute;right:.25rem;top:.25rem;width:.55rem;height:.55rem;border-radius:50%;background:var(--grad)}

.cta{display:flex;gap:.7rem;margin-top:1.1rem}
.cta .btn{flex:1;padding:.8rem}

.cfTxt{font-size:.88rem;color:var(--muted);font-weight:500;line-height:1.55;margin:.9rem 0 .2rem}
.cfTxt b{color:var(--txt)}

/* ---------- Toast ---------- */
#toast{position:absolute;bottom:1.2rem;left:50%;transform:translateX(-50%) translateY(1rem);opacity:0;transition:all .25s ease;background:rgba(18,22,46,.97);border:1px solid var(--stroke2);padding:.7rem 1.3rem;border-radius:.7rem;font-size:.85rem;font-weight:700;z-index:50;pointer-events:none;white-space:nowrap;box-shadow:0 .6rem 2rem rgba(0,0,0,.5)}
#toast.show{opacity:1;transform:translateX(-50%) translateY(0)}
#toast.err{border-color:rgba(255,93,108,.5)}

/* ---------- Cooldown actions (anti-spam serveur: 1 action / 2s) ---------- */
body.busy .btn,body.busy .plus{pointer-events:none;opacity:.55}
</style>
</head>
<body>
<div id="dim"></div>
<div id="win">
    <header id="top">
        <div id="brand">
            <img id="logoImg" alt="">
            <div id="brandFb"><div class="brandIco" id="brandIco"></div><h1 id="srvName"></h1></div>
            <div id="brandSep"></div>
            <p id="brandSub">Création de personnage</p>
        </div>
        <div id="plyChip">
            <div id="avRing"><div id="avSlot"></div></div>
            <div class="ptx"><b id="plyName"></b><span id="charCount"></span></div>
        </div>
    </header>
    <section id="slots"></section>
    <footer id="foot"><span id="footIco"></span><span>Choisissez un personnage pour entrer en ville — vous pourrez en changer auprès du PNJ « Menu Personnage ».</span></footer>

    <div class="modal" id="crModal"><div class="mCard" id="crCard"></div></div>
    <div class="modal" id="rnModal"><div class="mCard" id="rnCard"></div></div>
    <div class="modal" id="cfModal"><div class="mCard" id="cfCard"></div></div>
    <div id="toast"></div>
</div>
<script>
var DATA = __PAYLOAD__;

/* ---------- Icônes (style feather, stroke) ---------- */
var ICONS = {
    sun:'<circle cx="12" cy="12" r="4"/><line x1="12" y1="2" x2="12" y2="4"/><line x1="12" y1="20" x2="12" y2="22"/><line x1="4.93" y1="4.93" x2="6.34" y2="6.34"/><line x1="17.66" y1="17.66" x2="19.07" y2="19.07"/><line x1="2" y1="12" x2="4" y2="12"/><line x1="20" y1="12" x2="22" y2="12"/><line x1="4.93" y1="19.07" x2="6.34" y2="17.66"/><line x1="17.66" y1="6.34" x2="19.07" y2="4.93"/>',
    plus:'<line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>',
    lock:'<rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>',
    check:'<polyline points="20 6 9 17 4 12"/>',
    x:'<line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/>',
    edit:'<path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.12 2.12 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/>',
    trash:'<polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>',
    user:'<path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>',
    info:'<circle cx="12" cy="12" r="10"/><line x1="12" y1="16" x2="12" y2="12"/><line x1="12" y1="8" x2="12.01" y2="8"/>',
    alert:'<path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/>'
};
function I(n){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+(ICONS[n]||ICONS.user)+'</svg>';}
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function snd(k){try{gmod.PlaySound(k||'click');}catch(e){}}

var state={sel:0,crSlot:0,rnSlot:0,cfSlot:0,closing:false};

var toastTimer;
function SCCToast(msg,err){
    var t=document.getElementById('toast');
    t.textContent=msg;
    t.className=err?'show err':'show';
    clearTimeout(toastTimer);
    toastTimer=setTimeout(function(){t.classList.remove('show');},2200);
}
window.SCCToast=SCCToast;

/* Cooldown anti-spam: le Lua bloque les boutons d'action le temps de la file */
var busyTimer;
window.SCCBusy=function(ms){
    document.body.classList.add('busy');
    clearTimeout(busyTimer);
    busyTimer=setTimeout(function(){document.body.classList.remove('busy');},Math.max(120,Number(ms)||500));
};

/* ---------- Placement des overlays Lua (avatar + models des slots) ---------- */
function placeOverlays(){
    var a=document.getElementById('avSlot').getBoundingClientRect();
    try{gmod.PlaceAvatar(a.left,a.top,a.width,a.height);}catch(e){}
    DATA.slots.forEach(function(s,ix){
        if(!s.used)return;
        var el=document.getElementById('ma'+(ix+1));
        if(!el)return;
        var b=el.getBoundingClientRect();
        try{gmod.ShowSlotModel(ix+1,b.left,b.top,b.width,b.height);}catch(e){}
    });
}
function hideOverlays(){try{gmod.HideOverlays();}catch(e){}}

/* ---------- Rendu des slots ---------- */
function renderSlots(){
    var host=document.getElementById('slots');
    host.innerHTML='';
    var used=0;
    DATA.slots.forEach(function(s,ix){
        var i=ix+1;
        var el=document.createElement('div');
        if(s.used){
            used++;
            el.className='slot';
            el.innerHTML='<span class="slotTag">SLOT '+i+'</span>'
                +'<div class="modelArea" id="ma'+i+'"></div>'
                +'<div class="ident"><span>Identité du personnage</span><b>'+esc(s.name)+'</b></div>'
                +'<div class="btns">'
                    +'<button class="btn go" data-sel="'+i+'">'+I('check')+'Choisir ce personnage</button>'
                    +'<div class="btnRow">'
                        +'<button class="btn ghost" data-rn="'+i+'">'+I('edit')+'Renommer</button>'
                        +'<button class="btn danger" data-del="'+i+'">'+I('trash')+'Supprimer</button>'
                    +'</div>'
                +'</div>';
        }else if(s.locked){
            el.className='slot locked';
            el.innerHTML='<span class="slotTag">SLOT '+i+'</span>'
                +'<div class="ctr">'
                    +'<div class="lockIco">'+I('lock')+'</div>'
                    +'<h3>Personnage #'+i+'</h3>'
                    +'<span class="bdg vip">RÉSERVÉ VIP</span>'
                    +'<p class="hint">Cet emplacement est réservé aux membres VIP. Rendez-vous sur la boutique pour le débloquer.</p>'
                +'</div>';
        }else{
            el.className='slot empty';
            el.innerHTML='<span class="slotTag">SLOT '+i+'</span>'
                +'<div class="ctr">'
                    +'<button class="plus" data-new="'+i+'">'+I('plus')+'</button>'
                    +'<h3>Personnage #'+i+'</h3>'
                    +'<span class="sub">Emplacement libre</span>'
                    +'<p class="hint">Cliquez sur le + pour créer un nouveau personnage.</p>'
                +'</div>';
        }
        host.appendChild(el);
    });
    document.getElementById('charCount').textContent=used+' personnage(s)';

    host.querySelectorAll('[data-sel]').forEach(function(b){
        b.onclick=function(){snd();try{gmod.SelectChar(parseInt(b.dataset.sel,10));}catch(e){}};
        b.onmouseenter=function(){snd('hover');};
    });
    host.querySelectorAll('[data-rn]').forEach(function(b){
        b.onclick=function(){snd();openRename(parseInt(b.dataset.rn,10));};
        b.onmouseenter=function(){snd('hover');};
    });
    host.querySelectorAll('[data-del]').forEach(function(b){
        b.onclick=function(){snd();openConfirm(parseInt(b.dataset.del,10));};
        b.onmouseenter=function(){snd('hover');};
    });
    host.querySelectorAll('[data-new]').forEach(function(b){
        b.onclick=function(){snd();openCreation(parseInt(b.dataset.new,10));};
        b.onmouseenter=function(){snd('hover');};
    });
}

/* ---------- Helpers champs identité ---------- */
function fieldHtml(id,ph,max){
    return '<div class="field"><input id="'+id+'" type="text" placeholder="'+esc(ph)+'" maxlength="'+max+'"><span class="cnt" id="'+id+'Cnt">0 / '+max+'</span></div>';
}
function bindCounter(id,max){
    var el=document.getElementById(id);
    el.addEventListener('input',function(){
        document.getElementById(id+'Cnt').textContent=el.value.length+' / '+max;
    });
}
function checkNames(f,l){
    if(f.length<3)return 'Vous devez avoir un minimum de 3 caractères dans votre prénom';
    if(f.length>DATA.maxFirst)return 'Vous ne devez pas dépasser la limite de '+DATA.maxFirst+' caractères dans votre prénom';
    if(l.length<4)return 'Vous devez avoir un minimum de 4 caractères dans votre nom de famille';
    if(l.length>DATA.maxLast)return 'Vous ne devez pas dépasser la limite de '+DATA.maxLast+' caractères dans votre nom';
    return null;
}

/* ---------- Modale de création ---------- */
function openCreation(iSlot){
    state.crSlot=iSlot;
    state.sel=0;
    var tiles='';
    for(var i=1;i<=DATA.models;i++){
        tiles+='<div class="tile" id="tile'+i+'" data-t="'+i+'"></div>';
    }
    document.getElementById('crCard').innerHTML=
        '<div class="crLeft"><div id="pvArea"></div><div id="pvLabel">Choisissez un modèle</div></div>'
        +'<div class="crRight">'
            +'<div class="dHead"><div><h2>Création — emplacement #'+iSlot+'</h2><p>Définissez l\'identité et l\'apparence de votre personnage.</p></div><button class="iconBtn" id="crClose">'+I('x')+'</button></div>'
            +'<div class="fLabel" style="margin-top:1rem">Identité du personnage</div>'
            +'<div class="inRow">'+fieldHtml('crFirst','Prénom',DATA.maxFirst)+fieldHtml('crLast','Nom de famille',DATA.maxLast)+'</div>'
            +'<div class="fLabel">Modèle du personnage</div>'
            +'<div id="tiles">'+tiles+'</div>'
            +'<div class="cta"><button class="btn ghost" id="crCancel">Annuler</button><button class="btn go" id="crGo">'+I('check')+'Créer le personnage</button></div>'
        +'</div>';

    hideOverlays();
    document.getElementById('crModal').classList.add('open');

    bindCounter('crFirst',DATA.maxFirst);
    bindCounter('crLast',DATA.maxLast);
    document.getElementById('crClose').onclick=function(){snd();closeCreation();};
    document.getElementById('crCancel').onclick=function(){snd();closeCreation();};
    document.getElementById('crGo').onclick=function(){snd();submitCreation();};
    document.querySelectorAll('#tiles .tile').forEach(function(t){
        t.onclick=function(){
            snd();
            state.sel=parseInt(t.dataset.t,10);
            document.querySelectorAll('#tiles .tile').forEach(function(o){o.classList.toggle('sel',o===t);});
            document.getElementById('pvLabel').textContent='Modèle '+state.sel+' / '+DATA.models;
            var r=document.getElementById('pvArea').getBoundingClientRect();
            try{gmod.ShowPreview(state.sel,r.left,r.top,r.width,r.height);}catch(e){}
        };
    });
    [document.getElementById('crFirst'),document.getElementById('crLast')].forEach(function(el){
        el.addEventListener('keydown',function(e){if(e.keyCode===13){e.preventDefault();submitCreation();}});
    });

    // Les mini-aperçus 3D sont placés une fois la transition de la carte finie
    // (mesurer pendant un transform:scale fausse les rects)
    setTimeout(function(){
        if(!document.getElementById('crModal').classList.contains('open'))return;
        for(var i=1;i<=DATA.models;i++){
            var t=document.getElementById('tile'+i);
            if(!t)continue;
            var b=t.getBoundingClientRect();
            try{gmod.ShowTile(i,b.left,b.top,b.width,b.height);}catch(e){}
        }
        setTimeout(function(){if(document.getElementById('crFirst'))document.getElementById('crFirst').focus();},40);
    },300);
}
function submitCreation(){
    var f=document.getElementById('crFirst').value.trim();
    var l=document.getElementById('crLast').value.trim();
    var err=checkNames(f,l);
    if(err)return SCCToast(err,true);
    if(!state.sel)return SCCToast('Veuillez choisir un modèle',true);
    try{gmod.CreateChar(state.crSlot,f,l,state.sel);}catch(e){}
}
function closeCreation(){
    if(!state.crSlot)return;
    state.crSlot=0;
    try{gmod.HideCreationModels();}catch(e){}
    document.getElementById('crModal').classList.remove('open');
    placeOverlays();
}

/* ---------- Modale de renommage ---------- */
function openRename(iSlot){
    state.rnSlot=iSlot;
    var s=DATA.slots[iSlot-1]||{};
    document.getElementById('rnCard').innerHTML=
        '<div class="dHead"><div><h2>Renommer — emplacement #'+iSlot+'</h2><p>Identité actuelle : <b style="color:var(--txt)">'+esc(s.name||'')+'</b></p></div><button class="iconBtn" id="rnClose">'+I('x')+'</button></div>'
        +'<div class="fLabel" style="margin-top:1rem">Nouvelle identité</div>'
        +'<div class="inRow">'+fieldHtml('rnFirst','Prénom',DATA.maxFirst)+fieldHtml('rnLast','Nom de famille',DATA.maxLast)+'</div>'
        +'<div class="cta"><button class="btn ghost" id="rnCancel">Annuler</button><button class="btn go" id="rnGo">'+I('check')+'Valider la nouvelle identité</button></div>';

    hideOverlays();
    document.getElementById('rnModal').classList.add('open');

    bindCounter('rnFirst',DATA.maxFirst);
    bindCounter('rnLast',DATA.maxLast);
    document.getElementById('rnClose').onclick=function(){snd();closeRename();};
    document.getElementById('rnCancel').onclick=function(){snd();closeRename();};
    document.getElementById('rnGo').onclick=function(){snd();submitRename();};
    [document.getElementById('rnFirst'),document.getElementById('rnLast')].forEach(function(el){
        el.addEventListener('keydown',function(e){if(e.keyCode===13){e.preventDefault();submitRename();}});
    });
    setTimeout(function(){if(document.getElementById('rnFirst'))document.getElementById('rnFirst').focus();},280);
}
function submitRename(){
    var f=document.getElementById('rnFirst').value.trim();
    var l=document.getElementById('rnLast').value.trim();
    var err=checkNames(f,l);
    if(err)return SCCToast(err,true);
    try{gmod.RenameChar(state.rnSlot,f,l);}catch(e){}
}
function closeRename(){
    if(!state.rnSlot)return;
    state.rnSlot=0;
    document.getElementById('rnModal').classList.remove('open');
    placeOverlays();
}

/* ---------- Confirmation de suppression ---------- */
function openConfirm(iSlot){
    state.cfSlot=iSlot;
    var s=DATA.slots[iSlot-1]||{};
    document.getElementById('cfCard').innerHTML=
        '<div class="dHead"><div><h2>Supprimer ce personnage ?</h2></div><button class="iconBtn" id="cfClose">'+I('x')+'</button></div>'
        +'<p class="cfTxt">Le personnage <b>'+esc(s.name||'')+'</b> (emplacement #'+iSlot+') sera définitivement supprimé. Cette action est irréversible.</p>'
        +'<div class="cta"><button class="btn ghost" id="cfCancel">Annuler</button><button class="btn dangerFull" id="cfGo">'+I('trash')+'Supprimer</button></div>';

    hideOverlays();
    document.getElementById('cfModal').classList.add('open');

    document.getElementById('cfClose').onclick=function(){snd();closeConfirm();};
    document.getElementById('cfCancel').onclick=function(){snd();closeConfirm();};
    document.getElementById('cfGo').onclick=function(){
        snd();
        var i=state.cfSlot;
        closeConfirm();
        try{gmod.DeleteChar(i);}catch(e){}
    };
}
function closeConfirm(){
    if(!state.cfSlot)return;
    state.cfSlot=0;
    document.getElementById('cfModal').classList.remove('open');
    placeOverlays();
}

/* ---------- Fermeture (appelée depuis le Lua) ---------- */
window.SCCClose=function(){
    if(state.closing)return;
    state.closing=true;
    document.body.classList.add('closing');
};

/* ---------- Init ---------- */
function init(){
    if(DATA.noAnim)document.body.classList.add('noanim');
    document.getElementById('brandIco').innerHTML=I('sun');
    document.getElementById('footIco').innerHTML=I('info');
    document.getElementById('srvName').textContent=DATA.server||'';
    document.getElementById('plyName').textContent=DATA.player||'';

    // Logo en haut à gauche (même visuel que le playerload), fallback
    // tuile soleil + nom du serveur si l'image ne charge pas
    var lg=document.getElementById('logoImg');
    if(DATA.logo){
        lg.src=DATA.logo;
        lg.onerror=function(){lg.style.display='none';document.getElementById('brandFb').style.display='flex';};
    }else{
        lg.style.display='none';
        document.getElementById('brandFb').style.display='flex';
    }
    renderSlots();

    // Backdrop des modales: cliquer à côté de la carte ferme la modale
    document.getElementById('crModal').addEventListener('click',function(e){
        if(e.target.closest&&e.target.closest('#crCard'))return;
        snd();closeCreation();
    });
    document.getElementById('rnModal').addEventListener('click',function(e){
        if(e.target.closest&&e.target.closest('#rnCard'))return;
        snd();closeRename();
    });
    document.getElementById('cfModal').addEventListener('click',function(e){
        if(e.target.closest&&e.target.closest('#cfCard'))return;
        snd();closeConfirm();
    });

    // Avatar + models placés une fois TOUTES les animations d'entrée finies
    // (fenêtre .35s + slots .26s de délai + .5s de rise)
    setTimeout(placeOverlays,DATA.noAnim?80:850);

    // Re-placement si la résolution change (les overlays Lua sont en px figés)
    var rsTimer;
    window.addEventListener('resize',function(){
        clearTimeout(rsTimer);
        rsTimer=setTimeout(function(){
            if(state.crSlot||state.rnSlot||state.cfSlot)return;
            placeOverlays();
        },150);
    });
    try{gmod.Ready();}catch(e){}
}
init();
</script>
</body>
</html>]==]

-- ============================================
-- FILE D'ATTENTE DES ACTIONS (anti-spam serveur)
-- ============================================

-- Le serveur (sv_network) ignore SILENCIEUSEMENT toute action reçue moins de
-- 2s après la précédente. Plutôt que de perdre le clic (impression de bouton
-- mort quand on enchaîne vite), on diffère l'envoi côté client et on grise
-- les boutons pendant l'attente. SCC.fNextActionTime vit sur la table SCC :
-- le menu est recréé par le serveur après chaque action, le cooldown doit
-- survivre à la recréation.
local ACTION_INTERVAL = 2.1 -- marge sur les 2s serveur (latence comprise)

local function QueueNetAction(vHTML, fcSend)

    local fNow = CurTime()
    local fAt = math.max(fNow, SCC.fNextActionTime or 0)
    local fDelay = fAt - fNow
    SCC.fNextActionTime = fAt + ACTION_INTERVAL

    if fDelay <= 0.01 then
        fcSend()
    else
        timer.Simple(fDelay, function()
            -- Le serveur a pu fermer le menu entre temps (perso choisi) :
            -- une action qui arriverait menu fermé serait flaguée en exploit
            if not IsValid(SCC.vMainMenu) then return end
            fcSend()
        end)
    end

    -- Grise les boutons d'action le temps de la file + un délai de grâce
    -- (évite aussi les double-clics quand l'envoi est immédiat)
    if IsValid(vHTML) and vHTML.SCCBusy then
        -- Menu Lua (cl_interfaces_lua.lua, clients 32 bits) : mêmes appels,
        -- sur des fonctions Lua du panel au lieu du JavaScript
        vHTML:SCCBusy(math.floor((fDelay + 0.4) * 1000))
        if fDelay > 0.75 then
            vHTML:SCCToast("Un instant...")
        end
    elseif IsValid(vHTML) then
        vHTML:QueueJavascript("window.SCCBusy && SCCBusy(" .. math.floor((fDelay + 0.4) * 1000) .. ");")
        if fDelay > 0.75 then
            vHTML:QueueJavascript("window.SCCToast && SCCToast('Un instant...');")
        end
    end

end

-- ============================================
-- OVERLAYS LUA (avatar + aperçus 3D)
-- ============================================

-- Crée un DModelPanel superposé au HTML (enfant du DHTML: un enfant se
-- dessine au-dessus de son parent, coordonnées identiques au plein écran)
local function CreateModelOverlay(vParent, sModel, x, y, w, h, vLookAt, iFOV, bRotate)

    local vModel = vgui.Create("DModelPanel", vParent)
    vModel:SetPos(math.Round(tonumber(x) or 0), math.Round(tonumber(y) or 0))
    vModel:SetSize(math.Round(tonumber(w) or 0), math.Round(tonumber(h) or 0))
    vModel:SetModel(sModel)
    vModel:SetCamPos(Vector(300, 0, vLookAt.z))
    vModel:SetLookAt(vLookAt)
    vModel:SetFOV(iFOV)
    vModel:SetMouseInputEnabled(false)

    if IsValid(vModel.Entity) then
        local iSeq = vModel.Entity:LookupSequence("pose_standing_02")
        if iSeq and iSeq > 0 then vModel.Entity:SetSequence(iSeq) end
    end

    if bRotate then
        function vModel:LayoutEntity(eEnt)
            -- Rotation lente, purement cosmétique
            eEnt:SetAngles(Angle(0, RealTime() * 20 % 360, 0))
        end
    else
        function vModel:LayoutEntity(eEnt) return end
    end

    return vModel

end

-- ============================================
-- PARTAGE AVEC LA VERSION LUA (cl_interfaces_lua.lua)
-- ============================================

-- Le menu Lua (clients 32 bits) appelle EXACTEMENT les mêmes fonctions :
-- mêmes validations, même file d'envoi, mêmes données, mêmes aperçus 3D.
SCC.CheckIdentity = CheckIdentity
SCC.BuildPayload = BuildPayload
SCC.QueueNetAction = QueueNetAction
SCC.CreateModelOverlay = CreateModelOverlay

-- ============================================
-- MENU PRINCIPAL
-- ============================================

function SCC:OpenMainMenu(tChars, bNoAnim)

    -- Clients 32 bits (ou sunset_ui_lua 1) : le DHTML lance un navigateur
    -- Chromium qui fait crasher le jeu, on ouvre la version Lua pure
    if SunsetUI and SunsetUI.UseLua() then return self:OpenMainMenuLua(tChars, bNoAnim) end

    tChars = tChars or {}
    bNoAnim = bNoAnim or false

    if IsValid(self.vMainMenu) then self.vMainMenu:Remove() end

    self.tChars = tChars

    -- Accès au slot 3 (VIP)
    local sGroup = IsValid(LocalPlayer()) and LocalPlayer():GetUserGroup() or "user"
    local bAccessThree = SCC.Config.RanksAccessCharThree[sGroup] and true or false
    -- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026)
    if not bAccessThree and SunsetVIP and IsValid(LocalPlayer()) then bAccessThree = SunsetVIP.Dans(LocalPlayer(), SCC.Config.RanksAccessCharThree) end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint(w, h) end

    self.vMainMenu = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    -- Sans ça, le clavier reste capté par le DPanel parent (MakePopup) et
    -- les champs HTML (prénom/nom) ne reçoivent jamais la frappe
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    vFrame.vHTML = vHTML

    -- Overlays Lua superposés au HTML
    vFrame.vAvatar = nil
    vFrame.tSlotModels = {}
    vFrame.tTiles = {}
    vFrame.vPreview = nil

    local function RemoveOverlays()
        if IsValid(vFrame.vAvatar) then vFrame.vAvatar:Remove() end
        for _, v in pairs(vFrame.tSlotModels) do
            if IsValid(v) then v:Remove() end
        end
        vFrame.tSlotModels = {}
    end

    local function RemoveCreationModels()
        for _, v in pairs(vFrame.tTiles) do
            if IsValid(v) then v:Remove() end
        end
        vFrame.tTiles = {}
        if IsValid(vFrame.vPreview) then vFrame.vPreview:Remove() end
    end

    -- ============================================
    -- BRIDGE JS -> LUA
    -- ============================================

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- Appelé par le JS quand la page est prête: on (re)donne le focus clavier
    -- au CEF maintenant qu'il est chargé, pour que la saisie fonctionne
    vHTML:AddFunction("gmod", "Ready", function()
        if IsValid(vHTML) then vHTML:RequestFocus() end
    end)

    -- Avatar Steam (cercle) dans le header
    vHTML:AddFunction("gmod", "PlaceAvatar", function(x, y, w, h)
        if not IsValid(vFrame) then return end
        if IsValid(vFrame.vAvatar) then vFrame.vAvatar:Remove() end

        local vAvatar = vgui.Create("Sunset:CercleAvatar", vHTML)
        vAvatar:SetPos(math.Round(tonumber(x) or 0), math.Round(tonumber(y) or 0))
        vAvatar:SetSize(math.Round(tonumber(w) or 0), math.Round(tonumber(h) or 0))
        vAvatar:SetPlayer(LocalPlayer(), 512)
        vAvatar:SetMouseInputEnabled(false)
        vFrame.vAvatar = vAvatar
    end)

    -- Aperçu 3D du personnage d'un slot
    vHTML:AddFunction("gmod", "ShowSlotModel", function(iSlot, x, y, w, h)
        if not IsValid(vFrame) then return end

        iSlot = math.floor(tonumber(iSlot) or 0)
        local tChar = SCC.tChars[iSlot]
        if not tChar or not isstring(tChar.sModel) then return end

        if IsValid(vFrame.tSlotModels[iSlot]) then vFrame.tSlotModels[iSlot]:Remove() end
        vFrame.tSlotModels[iSlot] = CreateModelOverlay(vHTML, tChar.sModel, x, y, w, h, Vector(0, 0, 38), 15, true)
    end)

    vHTML:AddFunction("gmod", "HideOverlays", function()
        if not IsValid(vFrame) then return end
        RemoveOverlays()
    end)

    -- Mini-aperçu 3D d'un modèle (grille de la modale de création)
    vHTML:AddFunction("gmod", "ShowTile", function(iModel, x, y, w, h)
        if not IsValid(vFrame) then return end

        iModel = math.floor(tonumber(iModel) or 0)
        local sModel = SCC.Config.ModelsAvailable[iModel]
        if not isstring(sModel) then return end

        if IsValid(vFrame.tTiles[iModel]) then vFrame.tTiles[iModel]:Remove() end
        -- Cadré buste/visage comme l'ancienne grille (lookat haut, FOV serré)
        vFrame.tTiles[iModel] = CreateModelOverlay(vHTML, sModel, x, y, w, h, Vector(0, 0, 61), 5, false)
    end)

    -- Grand aperçu du modèle sélectionné (colonne gauche de la création)
    vHTML:AddFunction("gmod", "ShowPreview", function(iModel, x, y, w, h)
        if not IsValid(vFrame) then return end

        iModel = math.floor(tonumber(iModel) or 0)
        local sModel = SCC.Config.ModelsAvailable[iModel]
        if not isstring(sModel) then return end

        if IsValid(vFrame.vPreview) then vFrame.vPreview:Remove() end
        vFrame.vPreview = CreateModelOverlay(vHTML, sModel, x, y, w, h, Vector(0, 0, 38), 15, true)
    end)

    vHTML:AddFunction("gmod", "HideCreationModels", function()
        if not IsValid(vFrame) then return end
        RemoveCreationModels()
    end)

    -- ---- Actions ----

    vHTML:AddFunction("gmod", "SelectChar", function(iSlot)
        iSlot = math.floor(tonumber(iSlot) or 0)
        if not SCC.tChars[iSlot] then return end

        QueueNetAction(vHTML, function()
            net.Start("SCC:ActionsChar", true)
                net.WriteUInt(4, 8)
                net.WriteUInt(iSlot, 8)
            net.SendToServer()
        end)
    end)

    vHTML:AddFunction("gmod", "DeleteChar", function(iSlot)
        iSlot = math.floor(tonumber(iSlot) or 0)
        if not SCC.tChars[iSlot] then return end

        QueueNetAction(vHTML, function()
            net.Start("SCC:ActionsChar", true)
                net.WriteUInt(2, 8)
                net.WriteUInt(iSlot, 8)
            net.SendToServer()
        end)
    end)

    -- Toast d'erreur côté JS
    local function Toast(sMsg)
        if IsValid(vHTML) then
            vHTML:QueueJavascript("window.SCCToast && SCCToast('" .. JsStr(sMsg) .. "',true);")
        end
    end

    vHTML:AddFunction("gmod", "CreateChar", function(iSlot, sFirstName, sLastName, iModel)

        iSlot = math.floor(tonumber(iSlot) or 0)
        if iSlot < 1 or iSlot > 3 or SCC.tChars[iSlot] then return end

        if iSlot == 3 and not bAccessThree then
            return Toast("Vous devez être VIP pour accéder à cet emplacement de personnage")
        end

        local sError = CheckIdentity(sFirstName, sLastName)
        if sError then return Toast(sError) end

        iModel = math.floor(tonumber(iModel) or 0)
        if not SCC.Config.ModelsAvailable[iModel] then
            return Toast("Veuillez choisir un modèle")
        end

        QueueNetAction(vHTML, function()
            net.Start("SCC:ActionsChar", true)
                net.WriteUInt(1, 8)
                net.WriteUInt(iSlot, 8)
                net.WriteString(sFirstName)
                net.WriteString(sLastName)
                net.WriteUInt(iModel, 10)
            net.SendToServer()
        end)

    end)

    vHTML:AddFunction("gmod", "RenameChar", function(iSlot, sFirstName, sLastName)

        iSlot = math.floor(tonumber(iSlot) or 0)
        if not SCC.tChars[iSlot] then return end

        local sError = CheckIdentity(sFirstName, sLastName)
        if sError then return Toast(sError) end

        QueueNetAction(vHTML, function()
            net.Start("SCC:ActionsChar", true)
                net.WriteUInt(3, 8)
                net.WriteUInt(iSlot, 8)
                net.WriteString(sFirstName)
                net.WriteString(sLastName)
            net.SendToServer()
        end)

    end)

    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    local sJson = util.TableToJSON(BuildPayload(tChars, bNoAnim)) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    -- MakePopup sur le DHTML lui-même: c'est le fix connu pour que la frappe
    -- clavier atteigne réellement le CEF (RequestFocus seul ne suffit pas
    -- toujours, le focus reste sinon sur le panel Lua parent)
    vHTML:MakePopup()

end
]=])
A("addons/opti_sunset_characterscreator/lua/","sunset_characterscreator/client/cl_interfaces_lua.lua",[=[
--[[
    Sunset Characters Creator - Interfaces Client (version Lua, clients 32 bits)

    Même menu que la version DHTML (cl_interfaces.lua), rendu en VGUI avec le
    kit SunsetUI (opti_lib_sunsetlibrary). Choisie par SCC:OpenMainMenu quand
    SunsetUI.UseLua() : client 32 bits (le navigateur Chromium du DHTML n'y
    trouve plus de mémoire et fait crasher le jeu), ou "sunset_ui_lua 1".

    Tout ce qui compte est partagé avec la version HTML (cl_interfaces.lua) :
      - SCC.BuildPayload        données des slots (utilisé / libre / VIP)
      - SCC.CheckIdentity       validation prénom + nom (mêmes messages)
      - SCC.QueueNetAction      file d'envoi (2.1 s entre deux actions) ; elle
                                appelle vMenu:SCCBusy / vMenu:SCCToast à la
                                place des fonctions JS du même nom
      - SCC.CreateModelOverlay  aperçus 3D (DModelPanel)
    Fermeture : net "SCC:OpenMenu" action 2 (cl_network.lua) -> vMenu:SCCClose()
    puis fondu + Remove, comme la version HTML.

    Le joueur ne peut PAS fermer ce menu (ni X, ni Échap, ni clic à côté) :
    il se ferme sur ordre du serveur, ou il est rouvert (sans animation)
    après chaque création / renommage / suppression.
]]

SCC = SCC or {}

local SUI = SunsetUI
local C = SUI and SUI.Col

-- Polices : 6 combinaisons (poids, rem) + celle des boutons du kit (Bold 0.9).
-- Peu de combinaisons = atlas de glyphes qui ne grossit pas (32 bits).
local tFontDefs = {
    title = { "Bold", 1.1 },        -- titres : slots, identité, popups, nom du serveur
    sub   = { "Bold", 0.85 },       -- sous-titre du header, pseudo Steam (= toasts du kit)
    small = { "Bold", 0.7 },        -- compteur de personnages, libellé du modèle
    tag   = { "Bold", 0.64 },       -- "SLOT n", libellés en capitales, compteurs, badge VIP
    text  = { "SemiBold", 0.85 },   -- texte courant (= champs de saisie du kit)
    hint  = { "Medium", 0.76 },     -- aides, pied de page, sous-titres des popups
}
local F = {}

local function ResolveFonts()
    for sKey, t in pairs(tFontDefs) do F[sKey] = SUI.Font(t[1], t[2]) end
end

local function R(n) return SUI.R(n) end

-- Couleurs propres au menu (créées une seule fois, pré-mélangées si opaques)
local cAreaLine = Color(47, 50, 70)             -- rgba(255,255,255,.10) sur la carte du slot
local cPvLine   = Color(255, 255, 255, 31)      -- rgba(255,255,255,.12) (aperçu du popup)
local cGlow     = Color(255, 122, 72, 38)       -- lueur orange au pied des aperçus 3D
local cHeadBg   = Color(255, 255, 255, 4)       -- rgba(255,255,255,.015)
local cLockLine = Color(69, 59, 52)             -- rgba(255,194,75,.22) sur la fenêtre
local cLockBg   = Color(42, 40, 52)             -- rgba(255,194,75,.08) sur la carte
local cLockRing = Color(93, 77, 58)             -- rgba(255,194,75,.30) sur la carte
local cVipA     = Color(255, 211, 75)           -- #ffd34b
local cVipB     = Color(255, 157, 43)           -- #ff9d2b
local cVipMid   = Color(255, 184, 59)
local cVipTxt   = Color(58, 35, 0)              -- #3a2300
local cAvatarBg = Color(12, 16, 36)             -- #0c1024
local cTileBg   = Color(31, 35, 64)             -- rgba(255,255,255,.045) sur le popup
local cTileBgH  = Color(40, 44, 71)             -- rgba(255,255,255,.08)
local cRedA     = Color(255, 93, 108)           -- #ff5d6c
local cRedB     = Color(255, 46, 99)            -- #ff2e63
local cRedMid   = Color(255, 70, 104)
local cToastErr = Color(136, 57, 77)            -- rgba(255,93,108,.5) sur le fond du toast
local cFootIco  = Color(255, 177, 85, 204)      -- --acc1, opacité .8

-- Logo distant lent ou en échec : les ouvertures suivantes affichent tout de
-- suite le repli (tuile soleil + nom du serveur) au lieu d'attendre
local bLogoSlow = false

-- ============================================
-- HELPERS
-- ============================================

-- Coupe une chaîne à iMax OCTETS sans casser un caractère UTF-8
local function CutBytes(s, iMax)
    if #s <= iMax then return s end
    local i = iMax
    while i > 0 do
        local iByte = s:byte(i + 1)
        if not iByte or iByte < 128 or iByte >= 192 then break end
        i = i - 1
    end
    return s:sub(1, i)
end

-- Contrôles de longueur du JS (checkNames), comptés en OCTETS comme
-- CheckIdentity et le serveur (#). Mêmes messages que la version HTML.
local function CheckNamesLength(sFirst, sLast, iMaxFirst, iMaxLast)
    if #sFirst < 3 then return "Vous devez avoir un minimum de 3 caractères dans votre prénom" end
    if #sFirst > iMaxFirst then return ("Vous ne devez pas dépasser la limite de %i caractères dans votre prénom"):format(iMaxFirst) end
    if #sLast < 4 then return "Vous devez avoir un minimum de 4 caractères dans votre nom de famille" end
    if #sLast > iMaxLast then return ("Vous ne devez pas dépasser la limite de %i caractères dans votre nom"):format(iMaxLast) end
end

-- Texte multi-couleur découpé en lignes (mot par mot). Calculé une fois à la
-- création : renvoie { { mot, x, ligne, couleur }, ... } et le nombre de lignes
local function RichWrap(tSegments, sFont, iMaxW)
    surface.SetFont(sFont)
    local iSpace = surface.GetTextSize(" ")
    local tItems, iLine, x = {}, 1, 0
    for _, tSeg in ipairs(tSegments) do
        for sWord in string.gmatch(tSeg[1], "%S+") do
            local iW = surface.GetTextSize(sWord)
            if x > 0 and x + iSpace + iW > iMaxW then
                iLine = iLine + 1
                x = 0
            end
            if x > 0 then x = x + iSpace end
            tItems[#tItems + 1] = { sWord, x, iLine, tSeg[2] }
            x = x + iW
        end
    end
    return tItems, iLine
end

-- Angle de caméra figé une fois pour toutes : sinon DModelPanel le recalcule
-- (Vector + Angle alloués) à chaque frame
local function FixLookAng(vModel)
    if not IsValid(vModel) then return end
    vModel:SetLookAng((vModel:GetLookAt() - vModel:GetCamPos()):Angle())
end

-- Rotation lente sans allouer d'Angle par frame (remplace celle de
-- CreateModelOverlay, même vitesse)
local function SetSpin(vModel)
    if not IsValid(vModel) then return end
    vModel.aSpin = Angle(0, 0, 0)
    function vModel:LayoutEntity(eEnt)
        self.aSpin.y = RealTime() * 20 % 360
        eEnt:SetAngles(self.aSpin)
    end
end

-- Aperçu 3D en pied (slots + grand aperçu de la création) : même cadrage que
-- la version HTML (ShowSlotModel / ShowPreview)
local function CreateBodyModel(vParent, sModel)
    local vModel = SCC.CreateModelOverlay(vParent, sModel, 1, 1, vParent:GetWide() - 2, vParent:GetTall() - 2, Vector(0, 0, 38), 15, true)
    SetSpin(vModel)
    FixLookAng(vModel)
    return vModel
end

-- ---------------------------------------------------------------------------
-- Dessins sous stencil SANS closure par frame (SUI.Gradient / SUI.Accent /
-- SUI.Outline en créent deux à chaque appel) : les fonctions de masque et de
-- rendu sont créées une seule fois et lisent leurs paramètres ici.
-- ---------------------------------------------------------------------------
local mR, mX, mY, mW, mH = 0, 0, 0, 0, 0                -- masque
local gX, gY, gW, gH, gC, gCL, gCR = 0, 0, 0, 0, nil, nil, nil -- rendu

local function MaskRounded() draw.RoundedBox(mR, mX, mY, mW, mH, color_white) end
local function MaskRoundedInner() draw.RoundedBox(math.max(mR - 1, 0), mX + 1, mY + 1, mW - 2, mH - 2, color_white) end
local function MaskDisc() SUI.Disc(mX, mY, mR, color_white) end

-- Dégradé horizontal : gC au milieu, gCL à gauche, gCR à droite
-- (GradL = opaque à gauche, GradR = opaque à droite)
local function RenderGrad()
    surface.SetDrawColor(gC)
    surface.DrawRect(gX, gY, gW, gH)
    surface.SetMaterial(SUI.Mat.GradL)
    surface.SetDrawColor(gCL)
    surface.DrawTexturedRect(gX, gY, gW, gH)
    surface.SetMaterial(SUI.Mat.GradR)
    surface.SetDrawColor(gCR)
    surface.DrawTexturedRect(gX, gY, gW, gH)
end

-- Lueur qui monte du bas (remplace le radial-gradient du CSS)
-- GradD = opaque en bas -> transparent en haut
local function RenderGlow()
    surface.SetMaterial(SUI.Mat.GradD)
    surface.SetDrawColor(gC)
    surface.DrawTexturedRect(gX, gY, gW, gH)
end

local function RenderRing() draw.RoundedBox(mR, mX, mY, mW, mH, gC) end

-- Boîte arrondie en dégradé horizontal
local function DrawGradBox(r, x, y, w, h, cMid, cLeft, cRight)
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    mR, mX, mY, mW, mH = r, x, y, w, h
    gX, gY, gW, gH, gC, gCL, gCR = x, y, w, h, cMid, cLeft, cRight
    Sunset:DrawStencilMask(MaskRounded, RenderGrad)
end

-- Boîte arrondie en dégradé d'accent du CSS (--grad : orange -> corail -> rose)
local function DrawAccentBox(r, x, y, w, h)
    DrawGradBox(r, x, y, w, h, C.Acc2, C.Acc1, C.Acc3)
end

-- Disque en dégradé d'accent (bouton +, anneau de l'avatar, pastille)
local function DrawAccentDisc(cx, cy, iRadius, iAlpha)
    iAlpha = iAlpha or 255
    mX, mY, mR = cx, cy, iRadius
    gX, gY, gW, gH = cx - iRadius, cy - iRadius, iRadius * 2, iRadius * 2
    gC, gCL, gCR = SUI.Alpha(C.Acc2, iAlpha), SUI.Alpha(C.Acc1, iAlpha), SUI.Alpha(C.Acc3, iAlpha)
    Sunset:DrawStencilMask(MaskDisc, RenderGrad)
end

-- Lueur orange au pied d'une zone arrondie
local function DrawBottomGlow(r, x, y, w, h, c)
    mR, mX, mY, mW, mH = r, x, y, w, h
    gX, gY, gW, gH, gC = x, y + math.Round(h * 0.35), w, h - math.Round(h * 0.35), c
    Sunset:DrawStencilMask(MaskRounded, RenderGlow)
end

-- Liseré 1px seul, sur fond translucide (anneau via stencil inversé)
local function DrawOutline(r, x, y, w, h, c)
    mR, mX, mY, mW, mH, gC = r, x, y, w, h, c
    Sunset:DrawStencilMask(MaskRoundedInner, RenderRing, true)
end

-- ---------------------------------------------------------------------------
-- Widgets locaux
-- ---------------------------------------------------------------------------

-- Bouton rouge plein (.btn.dangerFull du CSS), absent du kit : on dessine le
-- fond puis on laisse SUI.Button dessiner icône + texte (style inconnu du
-- kit = pas de fond, texte blanc)
local function MakeRedButton(vBtn)
    vBtn:SetStyle("sccred")
    local fnBase = vBtn.Paint
    function vBtn:Paint(w, h)
        local iA = self:IsEnabled() and 255 or 110
        local r = self.iRadius or R(0.7)
        DrawGradBox(r, 0, 0, w, h, SUI.Alpha(cRedMid, iA), SUI.Alpha(cRedA, iA), SUI.Alpha(cRedB, iA))
        local f = self.fHover or 0
        if f > 0 then draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.White, 25 * f)) end
        return fnBase(self, w, h)
    end
end

-- Champ prénom / nom. Longueur max en OCTETS : CheckIdentity et le serveur
-- comptent avec #, un "é" vaut 2. Sans ça, un nom accentué passerait le
-- compteur puis serait refusé à la validation. Compteur "n / max" dans sCount.
local function NameField(vParent, sPlaceholder, iMax, x, y, w, h)
    local vField = vParent:Add("SUI.Entry")
    vField:SetPos(x, y)
    vField:SetSize(w, h)
    vField:SetPlaceholder(sPlaceholder)
    vField:SetMaxLength(iMax) -- borne du kit en caractères (toujours >= octets)
    vField.sCount = "0 / " .. iMax

    vField:SetFilter(function(sChar)
        return #vField:GetValue() + #sChar <= iMax
    end)

    function vField:OnChange(sValue)
        sValue = sValue or ""
        if #sValue > iMax then
            -- collage trop long : coupé à la limite sans casser un caractère
            sValue = CutBytes(sValue, iMax)
            self.vEntry:SetText(sValue)
            self.vEntry:SetCaretPos(utf8.len(sValue) or #sValue)
        end
        self.sCount = #sValue .. " / " .. iMax
    end

    return vField
end

-- Bouton X d'un popup (.iconBtn)
local function CloseButton(vCard, vOv, x, y, iSize)
    local vX = vCard:Add("SUI.Button")
    vX:SetStyle("close")
    vX:SetIcon("x")
    vX:SetRadius(R(0.6))
    vX:SetPos(x, y)
    vX:SetSize(iSize, iSize)
    function vX:DoClick() vOv:Close() end
    return vX
end

-- ============================================
-- MÉTHODES DU MENU (copiées sur le panel SUI.Menu)
-- ============================================

local LMENU = {}

-- ---- Équivalents Lua des fonctions JS SCCBusy / SCCToast / SCCClose ----

-- Bouton d'action à griser pendant la file d'envoi (body.busy .btn / .plus)
function LMENU:AddBusy(vBtn)
    self.tBusyBtns[vBtn] = true
    if self.bBusy then vBtn:SetEnabled(false) end
    return vBtn
end

function LMENU:UpdateBusy()
    local bBusy = RealTime() < self.fBusyUntil
    if bBusy == self.bBusy then return end
    self.bBusy = bBusy
    for vBtn in pairs(self.tBusyBtns) do
        if IsValid(vBtn) then vBtn:SetEnabled(not bBusy) else self.tBusyBtns[vBtn] = nil end
    end
end

-- Appelé par SUI.Menu:Think
LMENU.OnThink = LMENU.UpdateBusy

-- Anti-spam : grise les boutons d'action pendant iMs millisecondes
function LMENU:SCCBusy(iMs)
    local fMs = tonumber(iMs)
    if not fMs or fMs == 0 then fMs = 500 end
    self.fBusyUntil = RealTime() + math.max(120, fMs) / 1000
    self:UpdateBusy()
end

-- Message bref en bas de la fenêtre (rouge si bErr)
function LMENU:SCCToast(sMsg, bErr)
    if not IsValid(self.vWin) then return end
    SUI.Toast(self.vWin, tostring(sMsg or ""), 2.2, bErr and cToastErr or nil)
end

-- Fermeture demandée par le serveur (cl_network) : rend la souris et le
-- clavier au joueur tout de suite, cl_network fait le fondu puis le Remove
function LMENU:SCCClose()
    if self.bClosing then return end
    self.bClosing = true
    SUI.PopMenu(self)
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    if IsValid(self.vModal) then self.vModal:Remove() end
    -- Les DModelPanel ne suivent pas l'alpha de leur parent : fondu à part
    for _, vModel in pairs(self.tSlotModels) do
        if IsValid(vModel) then vModel:AlphaTo(0, 0.25) end
    end
end

-- ---- Aperçus 3D des slots ----

-- Retirés pendant un popup (comme hideOverlays / placeOverlays du JS) :
-- jusqu'à 18 DModelPanel en même temps, c'est trop pour un client 32 bits
function LMENU:ShowSlotModels(bShow)
    for _, vModel in pairs(self.tSlotModels) do
        if IsValid(vModel) then vModel:Remove() end
    end
    self.tSlotModels = {}
    if not bShow then return end

    for iSlot, vArea in pairs(self.tSlotAreas) do
        local tChar = SCC.tChars and SCC.tChars[iSlot]
        if IsValid(vArea) and tChar and isstring(tChar.sModel) then
            self.tSlotModels[iSlot] = CreateBodyModel(vArea, tChar.sModel)
        end
    end
end

-- ---- Popups ----

-- Un seul popup à la fois, au-dessus de la fenêtre
function LMENU:OpenModal(iW, iH, fnOnClose)
    if IsValid(self.vModal) then self.vModal:Remove() end
    self:ShowSlotModels(false)

    local vMenu = self
    local vCard, vOv = SUI.Modal(self.vWin, iW, iH)
    self.vModal = vOv

    function vOv:OnClose()
        if fnOnClose then fnOnClose() end
        if vMenu.vModal == self then
            vMenu.vModal = nil
            if not vMenu.bClosing then vMenu:ShowSlotModels(true) end
        end
    end

    return vCard, vOv
end

-- ---- Actions (mêmes contrôles et mêmes net que le pont JS -> Lua) ----

function LMENU:SelectChar(iSlot)
    iSlot = math.floor(tonumber(iSlot) or 0)
    if not SCC.tChars[iSlot] then return end

    SCC.QueueNetAction(self, function()
        net.Start("SCC:ActionsChar", true)
            net.WriteUInt(4, 8)
            net.WriteUInt(iSlot, 8)
        net.SendToServer()
    end)
end

function LMENU:DeleteChar(iSlot)
    iSlot = math.floor(tonumber(iSlot) or 0)
    if not SCC.tChars[iSlot] then return end

    SCC.QueueNetAction(self, function()
        net.Start("SCC:ActionsChar", true)
            net.WriteUInt(2, 8)
            net.WriteUInt(iSlot, 8)
        net.SendToServer()
    end)
end

function LMENU:CreateChar(iSlot, sFirstName, sLastName, iModel)
    iSlot = math.floor(tonumber(iSlot) or 0)
    if iSlot < 1 or iSlot > 3 or SCC.tChars[iSlot] then return end

    if iSlot == 3 and not self.bAccessThree then
        return self:SCCToast("Vous devez être VIP pour accéder à cet emplacement de personnage", true)
    end

    local sError = SCC.CheckIdentity(sFirstName, sLastName)
    if sError then return self:SCCToast(sError, true) end

    iModel = math.floor(tonumber(iModel) or 0)
    if not SCC.Config.ModelsAvailable[iModel] then
        return self:SCCToast("Veuillez choisir un modèle", true)
    end

    SCC.QueueNetAction(self, function()
        net.Start("SCC:ActionsChar", true)
            net.WriteUInt(1, 8)
            net.WriteUInt(iSlot, 8)
            net.WriteString(sFirstName)
            net.WriteString(sLastName)
            net.WriteUInt(iModel, 10)
        net.SendToServer()
    end)
end

function LMENU:RenameChar(iSlot, sFirstName, sLastName)
    iSlot = math.floor(tonumber(iSlot) or 0)
    if not SCC.tChars[iSlot] then return end

    local sError = SCC.CheckIdentity(sFirstName, sLastName)
    if sError then return self:SCCToast(sError, true) end

    SCC.QueueNetAction(self, function()
        net.Start("SCC:ActionsChar", true)
            net.WriteUInt(3, 8)
            net.WriteUInt(iSlot, 8)
            net.WriteString(sFirstName)
            net.WriteString(sLastName)
        net.SendToServer()
    end)
end

-- ============================================
-- POPUP DE CRÉATION
-- ============================================

function LMENU:OpenCreation(iSlot)

    local vMenu = self
    local tData = self.tData
    local iModels = math.max(0, math.floor(tonumber(tData.models) or 0))
    local iMaxFirst, iMaxLast = tData.maxFirst, tData.maxLast

    -- Mise en page (rem du CSS : #crCard 47rem, padding 1.3rem, colonnes 15rem + 1.2rem)
    local iPad, iW = R(1.3), R(47)
    local iLeftW = R(15)
    local iRX = iPad + iLeftW + R(1.2)
    local iRW = iW - iRX - iPad
    local hTitle, hHint, hTag = draw.GetFontHeight(F.title), draw.GetFontHeight(F.hint), draw.GetFontHeight(F.tag)
    local iXBtn = R(2.2)
    local iSubY = iPad + hTitle + R(0.2)
    local iHeadB = iPad + math.max(hTitle + R(0.2) + hHint, iXBtn)
    local iLbl1Y = iHeadB + R(1)
    local iFieldY = iLbl1Y + hTag + R(0.45)
    local iFieldH = R(2.5)
    local iFieldGap = R(0.7)
    local iFieldW = math.floor((iRW - iFieldGap) / 2)
    local iCntY = iFieldY + iFieldH + R(0.25)
    local iLbl2Y = iCntY + hTag + R(0.95)
    local iTilesY = iLbl2Y + hTag + R(0.45)
    local iCols, iTileGap, iTileH = 7, R(0.5), R(3.5)
    local iTileW = math.floor((iRW - iTileGap * (iCols - 1)) / iCols)
    local iRows = math.max(1, math.ceil(iModels / iCols))
    local iCtaY = iTilesY + iRows * iTileH + (iRows - 1) * iTileGap + R(1.1)
    local iCtaH = R(2.8)
    local iNavH = R(1.7)
    local iH = math.max(iCtaY + iCtaH + iPad, iPad + R(18) + R(0.6) + iNavH + iPad)
    local iPvH = iH - iPad * 2 - R(0.6) - iNavH
    local iNavY = iPad + iPvH + R(0.6)

    local tState = { iSel = 0, sPv = "Choisissez un modèle" }
    local tTiles = {}

    -- Fermeture : les aperçus 3D partent tout de suite (HideCreationModels)
    local vCard, vOv = self:OpenModal(iW, iH, function()
        tState.bClosed = true
        if IsValid(tState.vPreview) then tState.vPreview:Remove() end
        for _, vTile in ipairs(tTiles) do
            if IsValid(vTile) and IsValid(vTile.vModel) then vTile.vModel:Remove() end
        end
    end)

    -- ---- Colonne gauche : grand aperçu + navigation ----
    local vPv = vCard:Add("DPanel")
    vPv:SetPos(iPad, iPad)
    vPv:SetSize(iLeftW, iPvH)
    vPv:SetMouseInputEnabled(false)
    local iPvR = R(0.9)
    function vPv:Paint(w, h)
        DrawBottomGlow(iPvR, 0, 0, w, h, cGlow)
        DrawOutline(iPvR, 0, 0, w, h, cPvLine)
    end

    local function SelectModel(iModel)
        local sModel = SCC.Config.ModelsAvailable[iModel]
        if not isstring(sModel) or tState.bClosed then return end
        tState.iSel = iModel
        tState.sPv = ("Modèle %i / %i"):format(iModel, iModels)
        if IsValid(tState.vPreview) then tState.vPreview:Remove() end
        tState.vPreview = CreateBodyModel(vPv, sModel)
    end

    local vPrev = vCard:Add("SUI.Button")
    vPrev:SetStyle("flat")
    vPrev:SetIcon("chevl")
    vPrev:SetPos(iPad, iNavY)
    vPrev:SetSize(iNavH, iNavH)
    function vPrev:DoClick()
        if iModels < 1 then return end
        SelectModel(tState.iSel <= 1 and iModels or tState.iSel - 1)
    end

    local vNext = vCard:Add("SUI.Button")
    vNext:SetStyle("flat")
    vNext:SetIcon("chevr")
    vNext:SetPos(iPad + iLeftW - iNavH, iNavY)
    vNext:SetSize(iNavH, iNavH)
    function vNext:DoClick()
        if iModels < 1 then return end
        SelectModel(tState.iSel >= iModels and 1 or tState.iSel + 1)
    end

    -- ---- Colonne droite ----
    CloseButton(vCard, vOv, iW - iPad - iXBtn, iPad, iXBtn)

    local vFirst = NameField(vCard, "Prénom", iMaxFirst, iRX, iFieldY, iFieldW, iFieldH)
    local vLast = NameField(vCard, "Nom de famille", iMaxLast, iRX + iFieldW + iFieldGap, iFieldY, iRW - iFieldW - iFieldGap, iFieldH)

    -- Tuiles des modèles (7 colonnes). Le DModelPanel de chaque tuile est
    -- figé (pas de rotation, LayoutEntity vide) : 14 aperçus restent légers
    local iTileR, iDot, iDotOff = R(0.6), R(0.55), R(0.25)
    for i = 1, iModels do
        local iCol, iRow = (i - 1) % iCols, math.floor((i - 1) / iCols)
        local vTile = vCard:Add("DButton")
        vTile:SetText("")
        vTile:SetCursor("hand")
        vTile:SetPos(iRX + iCol * (iTileW + iTileGap), iTilesY + iRow * (iTileH + iTileGap))
        vTile:SetSize(iTileW, iTileH)
        vTile.fHover = 0
        vTile.cTmpBg = Color(0, 0, 0)
        vTile.cTmpLine = Color(0, 0, 0)

        function vTile:Paint(w, h)
            self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
            local f = self.fHover
            local bSel = tState.iSel == i
            SUI.BoxStroke(iTileR, 0, 0, w, h, SUI.LerpColor(f, cTileBg, cTileBgH, self.cTmpBg),
                bSel and C.Acc2 or SUI.LerpColor(f, C.StrokeO, C.Stroke2O, self.cTmpLine), bSel and 2 or 1)
            return true
        end

        -- Pastille de sélection par-dessus le modèle
        function vTile:PaintOver(w, h)
            if tState.iSel == i then
                DrawAccentDisc(w - iDotOff - iDot / 2, iDotOff + iDot / 2, iDot / 2)
            end
        end

        function vTile:DoClick()
            SUI.Sound("click")
            SelectModel(i)
        end

        tTiles[i] = vTile
    end

    -- Aperçus des tuiles posés après le fondu du popup (comme le JS), puis
    -- focus sur le prénom
    timer.Simple(0.15, function()
        if not IsValid(vCard) or tState.bClosed then return end
        for i, vTile in ipairs(tTiles) do
            local sModel = SCC.Config.ModelsAvailable[i]
            if IsValid(vTile) and isstring(sModel) then
                -- Cadré buste/visage (lookat haut, FOV serré), comme ShowTile
                vTile.vModel = SCC.CreateModelOverlay(vTile, sModel, 2, 2, vTile:GetWide() - 4, vTile:GetTall() - 4, Vector(0, 0, 61), 5, false)
                FixLookAng(vTile.vModel)
            end
        end
        if IsValid(vFirst) then vFirst:RequestFocus() end
    end)

    local function Submit()
        if tState.bClosed then return end
        local sFirst = string.Trim(vFirst:GetValue())
        local sLast = string.Trim(vLast:GetValue())
        local sErr = CheckNamesLength(sFirst, sLast, iMaxFirst, iMaxLast)
        if sErr then return vMenu:SCCToast(sErr, true) end
        if tState.iSel == 0 then return vMenu:SCCToast("Veuillez choisir un modèle", true) end
        vMenu:CreateChar(iSlot, sFirst, sLast, tState.iSel)
    end
    function vFirst:OnEnter() Submit() end
    function vLast:OnEnter() Submit() end

    -- Deux moitiés comme le CSS, sauf si le texte (Montserrat, plus large que
    -- la police du HTML) ne tient pas : le bouton principal s'élargit
    local vGo = vMenu:AddBusy(vCard:Add("SUI.Button"))
    vGo:SetStyle("accent")
    vGo:SetIcon("check")
    vGo:SetLabel("Créer le personnage")
    local iGoW = math.min(math.max(vGo:GetContentWide(), iRW - iFieldW - iFieldGap), iRW - iFieldGap - R(6))
    vGo:SetPos(iRX + iRW - iGoW, iCtaY)
    vGo:SetSize(iGoW, iCtaH)
    function vGo:DoClick() Submit() end

    local vCancel = vMenu:AddBusy(vCard:Add("SUI.Button"))
    vCancel:SetStyle("ghost")
    vCancel:SetLabel("Annuler")
    vCancel:SetPos(iRX, iCtaY)
    vCancel:SetSize(iRW - iGoW - iFieldGap, iCtaH)
    function vCancel:DoClick() vOv:Close() end

    -- ---- Textes ----
    local sTitle = "Création - emplacement #" .. iSlot
    local sSub = "Définissez l'identité et l'apparence de votre personnage."
    local sLbl1 = SUI.Upper("Identité du personnage")
    local sLbl2 = SUI.Upper("Modèle du personnage")
    local iFirstR, iLastR = iRX + iFieldW, iRX + iRW
    local iPvCX, iNavCY = iPad + iLeftW / 2, iNavY + iNavH / 2

    function vCard:PaintOver(w, h)
        draw.SimpleText(sTitle, F.title, iRX, iPad, C.Txt)
        draw.SimpleText(sSub, F.hint, iRX, iSubY, C.Muted)
        draw.SimpleText(sLbl1, F.tag, iRX, iLbl1Y, C.Muted2)
        draw.SimpleText(vFirst.sCount, F.tag, iFirstR, iCntY, C.Muted2, TEXT_ALIGN_RIGHT)
        draw.SimpleText(vLast.sCount, F.tag, iLastR, iCntY, C.Muted2, TEXT_ALIGN_RIGHT)
        draw.SimpleText(sLbl2, F.tag, iRX, iLbl2Y, C.Muted2)
        draw.SimpleText(tState.sPv, F.small, iPvCX, iNavCY, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

end

-- ============================================
-- POPUP DE RENOMMAGE
-- ============================================

function LMENU:OpenRename(iSlot)

    local vMenu = self
    local tData = self.tData
    local tSlot = tData.slots[iSlot] or {}
    local iMaxFirst, iMaxLast = tData.maxFirst, tData.maxLast

    -- Mise en page (#rnCard 30rem)
    local iPad, iW = R(1.3), R(30)
    local iInW = iW - iPad * 2
    local hTitle, hHint, hTag = draw.GetFontHeight(F.title), draw.GetFontHeight(F.hint), draw.GetFontHeight(F.tag)
    local iXBtn = R(2.2)
    local iSubY = iPad + hTitle + R(0.2)
    local iHeadB = iPad + math.max(hTitle + R(0.2) + hHint, iXBtn)
    local iLblY = iHeadB + R(1)
    local iFieldY = iLblY + hTag + R(0.45)
    local iFieldH = R(2.5)
    local iGap = R(0.7)
    local iFieldW = math.floor((iInW - iGap) / 2)
    local iCntY = iFieldY + iFieldH + R(0.25)
    local iCtaY = iCntY + hTag + R(1.1)
    local iCtaH = R(2.8)
    local iH = iCtaY + iCtaH + iPad

    local tState = {}
    local vCard, vOv = self:OpenModal(iW, iH, function() tState.bClosed = true end)

    CloseButton(vCard, vOv, iW - iPad - iXBtn, iPad, iXBtn)

    local vFirst = NameField(vCard, "Prénom", iMaxFirst, iPad, iFieldY, iFieldW, iFieldH)
    local vLast = NameField(vCard, "Nom de famille", iMaxLast, iPad + iFieldW + iGap, iFieldY, iInW - iFieldW - iGap, iFieldH)

    local function Submit()
        if tState.bClosed then return end
        local sFirst = string.Trim(vFirst:GetValue())
        local sLast = string.Trim(vLast:GetValue())
        local sErr = CheckNamesLength(sFirst, sLast, iMaxFirst, iMaxLast)
        if sErr then return vMenu:SCCToast(sErr, true) end
        vMenu:RenameChar(iSlot, sFirst, sLast)
    end
    function vFirst:OnEnter() Submit() end
    function vLast:OnEnter() Submit() end

    -- "Valider la nouvelle identité" ne tient pas sur une demi-largeur :
    -- le bouton prend la place dont il a besoin, Annuler le reste
    local vGo = vMenu:AddBusy(vCard:Add("SUI.Button"))
    vGo:SetStyle("accent")
    vGo:SetIcon("check")
    vGo:SetLabel("Valider la nouvelle identité")
    local iGoW = math.min(math.max(vGo:GetContentWide(), iFieldW), iInW - iGap - R(6))
    vGo:SetPos(iW - iPad - iGoW, iCtaY)
    vGo:SetSize(iGoW, iCtaH)
    function vGo:DoClick() Submit() end

    local vCancel = vMenu:AddBusy(vCard:Add("SUI.Button"))
    vCancel:SetStyle("ghost")
    vCancel:SetLabel("Annuler")
    vCancel:SetPos(iPad, iCtaY)
    vCancel:SetSize(iInW - iGoW - iGap, iCtaH)
    function vCancel:DoClick() vOv:Close() end

    timer.Simple(0.15, function()
        if IsValid(vFirst) and not tState.bClosed then vFirst:RequestFocus() end
    end)

    -- ---- Textes ----
    local sTitle = "Renommer - emplacement #" .. iSlot
    local sPrefix = "Identité actuelle : "
    local iPrefixW = SUI.TextSize(sPrefix, F.hint)
    local sName = SUI.Ellipsis(tostring(tSlot.name or ""), F.hint, iInW - iXBtn - R(0.6) - iPrefixW)
    local sLbl = SUI.Upper("Nouvelle identité")
    local iFirstR, iLastR = iPad + iFieldW, iPad + iInW

    function vCard:PaintOver(w, h)
        draw.SimpleText(sTitle, F.title, iPad, iPad, C.Txt)
        draw.SimpleText(sPrefix, F.hint, iPad, iSubY, C.Muted)
        draw.SimpleText(sName, F.hint, iPad + iPrefixW, iSubY, C.Txt)
        draw.SimpleText(sLbl, F.tag, iPad, iLblY, C.Muted2)
        draw.SimpleText(vFirst.sCount, F.tag, iFirstR, iCntY, C.Muted2, TEXT_ALIGN_RIGHT)
        draw.SimpleText(vLast.sCount, F.tag, iLastR, iCntY, C.Muted2, TEXT_ALIGN_RIGHT)
    end

end

-- ============================================
-- CONFIRMATION DE SUPPRESSION
-- ============================================

function LMENU:OpenConfirm(iSlot)

    local vMenu = self
    local tSlot = self.tData.slots[iSlot] or {}

    -- Mise en page (#cfCard 26rem)
    local iPad, iW = R(1.3), R(26)
    local iInW = iW - iPad * 2
    local iXBtn = R(2.2)
    local iHeadB = iPad + math.max(draw.GetFontHeight(F.title), iXBtn)
    local iTxtY = iHeadB + R(0.9)
    local tItems, iLines = RichWrap({
        { "Le personnage ", C.Muted },
        { tostring(tSlot.name or ""), C.Txt },
        { " (emplacement #" .. iSlot .. ") sera définitivement supprimé. Cette action est irréversible.", C.Muted },
    }, F.text, iInW)
    local iLineH = math.Round(draw.GetFontHeight(F.text) * 1.4)
    local iCtaY = iTxtY + iLines * iLineH + R(0.2) + R(1.1)
    local iCtaH = R(2.8)
    local iGap = R(0.7)
    local iBtnW = math.floor((iInW - iGap) / 2)
    local iH = iCtaY + iCtaH + iPad

    local vCard, vOv = self:OpenModal(iW, iH)

    CloseButton(vCard, vOv, iW - iPad - iXBtn, iPad, iXBtn)

    local vCancel = vMenu:AddBusy(vCard:Add("SUI.Button"))
    vCancel:SetStyle("ghost")
    vCancel:SetLabel("Annuler")
    vCancel:SetPos(iPad, iCtaY)
    vCancel:SetSize(iBtnW, iCtaH)
    function vCancel:DoClick() vOv:Close() end

    local vGo = vMenu:AddBusy(vCard:Add("SUI.Button"))
    MakeRedButton(vGo)
    vGo:SetIcon("trash")
    vGo:SetLabel("Supprimer")
    vGo:SetPos(iPad + iBtnW + iGap, iCtaY)
    vGo:SetSize(iInW - iBtnW - iGap, iCtaH)
    function vGo:DoClick()
        -- comme le JS : on ferme d'abord, puis on envoie
        vOv:Close()
        vMenu:DeleteChar(iSlot)
    end

    local sTitle = "Supprimer ce personnage ?"
    function vCard:PaintOver(w, h)
        draw.SimpleText(sTitle, F.title, iPad, iPad, C.Txt)
        for i = 1, #tItems do
            local t = tItems[i]
            draw.SimpleText(t[1], F.text, iPad + t[2], iTxtY + (t[3] - 1) * iLineH, t[4])
        end
    end

end

-- ============================================
-- CONSTRUCTION DE LA FENÊTRE
-- ============================================

-- En-tête : logo (ou repli tuile soleil + nom du serveur), "Création de
-- personnage", pastille joueur (avatar rond, pseudo Steam, n personnage(s))
local function BuildHeader(vMenu, vWin, tData)

    local iWinW = vWin:GetWide()
    local iPadX = R(1.4)
    local iWinR = vWin.iRadius or R(1.2)

    local vHead = vWin:Add("DPanel")
    vHead:SetPos(0, 0)
    vHead:SetSize(iWinW, R(4.8))

    -- Logo distant (même visuel que le playerload)
    vHead.fFallbackAt = 0
    local sLogo = tData.logo
    if isstring(sLogo) and sLogo ~= "" then
        vHead.mLogo = SUI.WebMaterial(sLogo, function(m)
            if IsValid(vHead) then vHead.mLogo = m end
        end)
        if not vHead.mLogo and not bLogoSlow then vHead.fFallbackAt = RealTime() + 2.5 end
    end

    local iLogoH, iLogoMaxW, iLogoWait = R(3), R(15), R(10)
    local iIco, iIcoR, iSun = R(2.7), R(0.8), R(1.3)
    local iGapBrand, iGapIco, iSepH = R(0.9), R(0.7), R(2.1)
    local sServer = SUI.Ellipsis(tostring(tData.server or ""), F.title, R(15))
    local iServerW = SUI.TextSize(sServer, F.title)
    local sSub = "Création de personnage"

    function vHead:Paint(w, h)
        draw.RoundedBoxEx(iWinR, 0, 0, w, h, cHeadBg, true, true, false, false)
        surface.SetDrawColor(C.Stroke)
        surface.DrawRect(1, h - 1, w - 2, 1)

        local x, cy = iPadX, math.Round(h / 2)
        local m = self.mLogo
        if m then
            local iLW = math.min(iLogoMaxW, math.Round(iLogoH * m:Width() / math.max(m:Height(), 1)))
            SUI.DrawMaterialContain(m, x, cy - iLogoH / 2, iLW, iLogoH)
            x = x + iLW
        elseif RealTime() >= self.fFallbackAt then
            -- Repli : tuile dégradée + soleil, puis nom du serveur
            bLogoSlow = true
            DrawAccentBox(iIcoR, x, cy - iIco / 2, iIco, iIco)
            SUI.DrawIconC("sun", x + iIco / 2, cy, iSun, C.White)
            x = x + iIco + iGapIco
            draw.SimpleText(sServer, F.title, x, cy, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + iServerW
        else
            x = x + iLogoWait -- logo en cours de téléchargement : place réservée
        end

        x = x + iGapBrand
        surface.SetDrawColor(C.Stroke2)
        surface.DrawRect(x, cy - iSepH / 2, 1, iSepH)
        x = x + 1 + iGapBrand
        draw.SimpleText(sSub, F.sub, x, cy, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- ---- Pastille joueur ----
    local iUsed = 0
    for i = 1, 3 do
        if tData.slots[i] and tData.slots[i].used then iUsed = iUsed + 1 end
    end
    local sCount = iUsed .. " personnage(s)"
    local sName = SUI.Ellipsis(tostring(tData.player or ""), F.sub, R(14))
    local iAv = R(2.7)
    local iPadL, iGapTxt = R(0.45), R(0.7)
    local iTxtW = math.max(SUI.TextSize(sName, F.sub), SUI.TextSize(sCount, F.small))
    local iChipH = iAv + R(0.9)
    local iChipW = iPadL + iAv + iGapTxt + iTxtW + R(0.4) + R(0.6)
    local iNameOff = R(0.06)

    local vChip = vHead:Add("DPanel")
    vChip:SetSize(iChipW, iChipH)
    vChip:SetPos(iWinW - iPadX - iChipW, math.Round((vHead:GetTall() - iChipH) / 2))
    vChip:SetMouseInputEnabled(false)
    function vChip:Paint(w, h)
        SUI.BoxStroke(math.floor(h / 2), 0, 0, w, h, C.CardO, C.StrokeO)
        local cx, cy = iPadL + iAv / 2, h / 2
        -- anneau dégradé (2px) autour de l'avatar
        DrawAccentDisc(cx, cy, iAv / 2)
        SUI.Disc(cx, cy, iAv / 2 - 2, cAvatarBg)
        local x = iPadL + iAv + iGapTxt
        draw.SimpleText(sName, F.sub, x, cy + iNameOff, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sCount, F.small, x, cy + iNameOff, C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vAvatar = vChip:Add("Sunset:CercleAvatar")
    vAvatar:SetPos(iPadL + 2, math.Round((iChipH - iAv) / 2) + 2)
    vAvatar:SetSize(iAv - 4, iAv - 4)
    vAvatar:SetMouseInputEnabled(false)
    if IsValid(LocalPlayer()) then
        vAvatar:SetPlayer(LocalPlayer(), iAv > 64 and 184 or 64)
    end

    return vHead

end

-- Pile centrée des slots libres / VIP : renvoie les positions verticales
local function StackLayout(h, iIcon, iMidH, tHint, iLineH)
    local iTitleH = draw.GetFontHeight(F.title)
    local iGap = R(0.45)
    local iTotal = iIcon + R(0.7) + iGap + iTitleH + iGap + iMidH + iGap + R(0.4) + #tHint * iLineH
    local yIcon = math.Round((h - iTotal) / 2)
    local yTitle = yIcon + iIcon + R(0.7) + iGap
    local yMid = yTitle + iTitleH + iGap
    local yHint = yMid + iMidH + iGap + R(0.4)
    return yIcon, yTitle, yMid, yHint
end

-- Un slot : personnage existant, emplacement libre ou réservé VIP
local function BuildSlot(vMenu, vWin, i, tSlot, x, y, w, h, bNoAnim)

    local vSlot = vWin:Add("DPanel")
    vSlot:SetPos(x, y)
    vSlot:SetSize(w, h)

    local iCardR = R(1)
    local sTag = "SLOT " .. i
    local iTagY = R(0.95)
    local iPad = R(0.9)
    local cx = math.Round(w / 2)

    if tSlot.used then

        -- ---- Personnage existant ----
        local iBtnH, iGap = R(2.5), R(0.55)
        local iBtnsH = R(0.85) + iBtnH + iGap + iBtnH + R(0.9)
        local iIdentH = R(3.15)
        local iAreaY = R(2.4)
        local iAreaH = h - iAreaY - iIdentH - iBtnsH
        local iAreaR = R(0.8)

        local vArea = vSlot:Add("DPanel")
        vArea:SetPos(iPad, iAreaY)
        vArea:SetSize(w - iPad * 2, iAreaH)
        vArea:SetMouseInputEnabled(false)
        function vArea:Paint(aw, ah)
            SUI.BoxStroke(iAreaR, 0, 0, aw, ah, C.CardO, cAreaLine)
            DrawBottomGlow(iAreaR - 1, 1, 1, aw - 2, ah - 2, cGlow)
        end
        vMenu.tSlotAreas[i] = vArea

        local iIdentY = iAreaY + iAreaH + R(0.75)
        local iNameY = iIdentY + draw.GetFontHeight(F.tag) + R(0.15)
        local sIdent = SUI.Upper("Identité du personnage")
        local sName = SUI.Ellipsis(tostring(tSlot.name or ""), F.title, w - R(2))

        function vSlot:Paint(sw, sh)
            SUI.BoxStroke(iCardR, 0, 0, sw, sh, C.CardO, C.StrokeO)
            draw.SimpleText(sTag, F.tag, cx, iTagY, C.Muted2, TEXT_ALIGN_CENTER)
            draw.SimpleText(sIdent, F.tag, cx, iIdentY, C.Muted2, TEXT_ALIGN_CENTER)
            draw.SimpleText(sName, F.title, cx, iNameY, C.Txt, TEXT_ALIGN_CENTER)
        end

        local iBy = h - R(0.9) - iBtnH - iGap - iBtnH
        local iInW = w - iPad * 2

        local vGo = vMenu:AddBusy(vSlot:Add("SUI.Button"))
        vGo:SetStyle("accent")
        vGo:SetIcon("check")
        vGo:SetLabel("Choisir ce personnage")
        vGo:SetHoverSound(true)
        vGo:SetPos(iPad, iBy)
        vGo:SetSize(iInW, iBtnH)
        function vGo:DoClick() vMenu:SelectChar(i) end

        local iHalf = math.floor((iInW - iGap) / 2)

        local vRn = vMenu:AddBusy(vSlot:Add("SUI.Button"))
        vRn:SetStyle("ghost")
        vRn:SetIcon("edit")
        vRn:SetLabel("Renommer")
        vRn:SetHoverSound(true)
        vRn:SetPos(iPad, iBy + iBtnH + iGap)
        vRn:SetSize(iHalf, iBtnH)
        function vRn:DoClick() vMenu:OpenRename(i) end

        -- .btn.danger : neutre au repos, rouge au survol (= style "close" du kit)
        local vDel = vMenu:AddBusy(vSlot:Add("SUI.Button"))
        vDel:SetStyle("close")
        vDel:SetIcon("trash")
        vDel:SetLabel("Supprimer")
        vDel:SetHoverSound(true)
        vDel:SetPos(iPad + iHalf + iGap, iBy + iBtnH + iGap)
        vDel:SetSize(iInW - iHalf - iGap, iBtnH)
        function vDel:DoClick() vMenu:OpenConfirm(i) end

    elseif tSlot.locked then

        -- ---- Réservé VIP ----
        local iIcon, iGlyph = R(5.4), R(1.9)
        local sTitle = "Personnage #" .. i
        local sBadge = "RÉSERVÉ VIP"
        local iBdgTW, iBdgTH = SUI.TextSize(sBadge, F.tag)
        local iBdgW, iBdgH, iBdgR = iBdgTW + R(1.2), iBdgTH + R(0.5), R(0.4)
        local tHint = SUI.Wrap("Cet emplacement est réservé aux membres VIP. Rendez-vous sur la boutique pour le débloquer.", F.hint, R(14))
        local iLineH = math.Round(draw.GetFontHeight(F.hint) * 1.4)
        local yIcon, yTitle, yBdg, yHint = StackLayout(h, iIcon, iBdgH, tHint, iLineH)
        local cyIcon = yIcon + iIcon / 2

        function vSlot:Paint(sw, sh)
            SUI.BoxStroke(iCardR, 0, 0, sw, sh, C.CardO, cLockLine)
            draw.SimpleText(sTag, F.tag, cx, iTagY, C.Muted2, TEXT_ALIGN_CENTER)
            SUI.Disc(cx, cyIcon, iIcon / 2, cLockRing)
            SUI.Disc(cx, cyIcon, iIcon / 2 - 1, cLockBg)
            SUI.DrawIconC("lock", cx, cyIcon, iGlyph, C.Gold)
            draw.SimpleText(sTitle, F.title, cx, yTitle, C.Txt, TEXT_ALIGN_CENTER)
            DrawGradBox(iBdgR, cx - iBdgW / 2, yBdg, iBdgW, iBdgH, cVipMid, cVipA, cVipB)
            draw.SimpleText(sBadge, F.tag, cx, yBdg + iBdgH / 2, cVipTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            for k = 1, #tHint do
                draw.SimpleText(tHint[k], F.hint, cx, yHint + (k - 1) * iLineH, C.Muted2, TEXT_ALIGN_CENTER)
            end
        end

    else

        -- ---- Emplacement libre : gros bouton + ----
        local iIcon, iGlyph = R(5.4), R(1.9)
        local sTitle = "Personnage #" .. i
        local sFree = "Emplacement libre"
        local tHint = SUI.Wrap("Cliquez sur le + pour créer un nouveau personnage.", F.hint, R(14))
        local iLineH = math.Round(draw.GetFontHeight(F.hint) * 1.4)
        local yIcon, yTitle, yFree, yHint = StackLayout(h, iIcon, draw.GetFontHeight(F.text), tHint, iLineH)

        function vSlot:Paint(sw, sh)
            SUI.BoxStroke(iCardR, 0, 0, sw, sh, C.CardO, C.StrokeO)
            draw.SimpleText(sTag, F.tag, cx, iTagY, C.Muted2, TEXT_ALIGN_CENTER)
            draw.SimpleText(sTitle, F.title, cx, yTitle, C.Txt, TEXT_ALIGN_CENTER)
            draw.SimpleText(sFree, F.text, cx, yFree, C.Muted, TEXT_ALIGN_CENTER)
            for k = 1, #tHint do
                draw.SimpleText(tHint[k], F.hint, cx, yHint + (k - 1) * iLineH, C.Muted2, TEXT_ALIGN_CENTER)
            end
        end

        -- Anneau pointillé précalculé (bordure 2px dashed du CSS)
        local iBox = math.Round(iIcon * 1.1) -- marge pour le grossissement au survol
        local fRad = iIcon / 2 - 1
        local iDashes = 26
        local iDashL = math.max(2, math.Round(2 * math.pi * fRad / iDashes * 0.55))
        local iDashT = math.max(2, R(0.1))
        local tDash = {}
        for k = 1, iDashes do
            local fAng = (k - 1) / iDashes * math.pi * 2
            tDash[k] = { math.cos(fAng) * fRad, math.sin(fAng) * fRad, 90 - math.deg(fAng) }
        end

        local vPlus = vMenu:AddBusy(vSlot:Add("DButton"))
        vPlus:SetText("")
        vPlus:SetCursor("hand")
        vPlus:SetSize(iBox, iBox)
        vPlus:SetPos(cx - math.Round(iBox / 2), yIcon + math.Round((iIcon - iBox) / 2))
        vPlus.fHover = 0
        vPlus.cTmp = Color(0, 0, 0)

        function vPlus:Paint(pw, ph)
            local bOn = self:IsEnabled()
            self.fHover = SUI.Approach(self.fHover, (bOn and self:IsHovered()) and 1 or 0, 14)
            local f = self.fHover
            local fA = bOn and 1 or 0.55
            local pcx, pcy = pw / 2, ph / 2
            local fS = 1 + 0.06 * f

            if f > 0.01 then
                DrawAccentDisc(pcx, pcy, math.Round(iIcon / 2 * fS), 255 * f * fA)
            end
            if f < 0.99 then
                draw.NoTexture()
                surface.SetDrawColor(SUI.Alpha(C.White, 56 * (1 - f) * fA))
                for k = 1, iDashes do
                    local d = tDash[k]
                    surface.DrawTexturedRectRotated(pcx + d[1] * fS, pcy + d[2] * fS, iDashL, iDashT, d[3])
                end
            end

            local cIco = SUI.LerpColor(f, C.Muted, C.White, self.cTmp)
            cIco.a = 255 * fA
            SUI.DrawIconC("plus", pcx, pcy, iGlyph, cIco)
            return true
        end

        function vPlus:OnCursorEntered()
            if self:IsEnabled() then SUI.Sound("hover") end
        end

        function vPlus:DoClick()
            SUI.Sound("click")
            vMenu:OpenCreation(i)
        end

    end

    -- Entrée en cascade des slots (pas d'animation à la réouverture)
    if not bNoAnim then
        vSlot:SetAlpha(0)
        vSlot:AlphaTo(255, 0.5, 0.10 + (i - 1) * 0.08)
    end

    return vSlot

end

-- Pied de page : info + rappel du PNJ
local function BuildFooter(vWin, iH)

    local vFoot = vWin:Add("DPanel")
    vFoot:SetPos(0, vWin:GetTall() - iH)
    vFoot:SetSize(vWin:GetWide(), iH)
    vFoot:SetMouseInputEnabled(false)

    local sFoot = "Choisissez un personnage pour entrer en ville - vous pourrez en changer auprès du PNJ « Menu Personnage »."
    local iIco, iGap = R(0.85), R(0.5)
    local iTotalW = iIco + iGap + SUI.TextSize(sFoot, F.hint)
    local iCY = R(0.65) + math.Round(draw.GetFontHeight(F.hint) / 2)

    function vFoot:Paint(w, h)
        local x = math.Round((w - iTotalW) / 2)
        SUI.DrawIcon("info", x, iCY - iIco / 2, iIco, cFootIco)
        draw.SimpleText(sFoot, F.hint, x + iIco + iGap, iCY, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

end

-- ============================================
-- MENU PRINCIPAL (version Lua)
-- ============================================

function SCC:OpenMainMenuLua(tChars, bNoAnim)

    tChars = tChars or {}
    bNoAnim = bNoAnim or false

    if IsValid(self.vMainMenu) then self.vMainMenu:Remove() end

    self.tChars = tChars

    SUI = SunsetUI
    C = SUI.Col
    ResolveFonts()

    -- Mêmes données que le payload JSON de la version HTML
    local tData = SCC.BuildPayload(tChars, bNoAnim)

    -- Accès au slot 3 (VIP)
    local sGroup = IsValid(LocalPlayer()) and LocalPlayer():GetUserGroup() or "user"
    local bAccessThree = SCC.Config.RanksAccessCharThree[sGroup] and true or false
    -- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026)
    if not bAccessThree and SunsetVIP and IsValid(LocalPlayer()) then bAccessThree = SunsetVIP.Dans(LocalPlayer(), SCC.Config.RanksAccessCharThree) end

    -- Menu verrouillé : ni clic à côté, ni Échap (Échap est avalé tant
    -- qu'il est ouvert, le menu pause ne s'ouvre pas)
    local vMenu, vWin = SUI.CreateMenu({ w = 70, h = 44.5, bCloseOnDim = false, bCloseOnEscape = false })
    self.vMainMenu = vMenu

    if bNoAnim then
        -- Réouverture après une action : pas de fondu d'entrée
        vMenu:Stop()
        vMenu:SetAlpha(255)
    end

    for sKey, fn in pairs(LMENU) do vMenu[sKey] = fn end
    vMenu.bSCCLua = true
    vMenu.vWin = vWin
    vMenu.tData = tData
    vMenu.bAccessThree = bAccessThree
    vMenu.tBusyBtns = {}
    vMenu.fBusyUntil = 0
    vMenu.bBusy = false
    vMenu.tSlotAreas = {}
    vMenu.tSlotModels = {}

    -- ---- Mise en page (rem du CSS) ----
    local iWinW, iWinH = vWin:GetWide(), vWin:GetTall()
    local iHeadH = R(4.8)
    local iFootH = R(0.65) + draw.GetFontHeight(F.hint) + R(0.95)
    local iPadX, iPadY, iGap = R(1.4), R(1.1), R(1)
    local iSlotW = math.floor((iWinW - iPadX * 2 - iGap * 2) / 3)
    local iSlotH = iWinH - iHeadH - iFootH - iPadY * 2

    BuildHeader(vMenu, vWin, tData)

    for i = 1, 3 do
        BuildSlot(vMenu, vWin, i, tData.slots[i] or {}, iPadX + (i - 1) * (iSlotW + iGap), iHeadH + iPadY, iSlotW, iSlotH, bNoAnim)
    end

    BuildFooter(vWin, iFootH)

    -- Aperçus 3D posés à la fin de l'entrée en cascade (les DModelPanel ne
    -- suivent pas l'alpha de leur parent), tout de suite à la réouverture
    if bNoAnim then
        vMenu:ShowSlotModels(true)
    else
        timer.Simple(0.75, function()
            if not IsValid(vMenu) or vMenu.bClosing or IsValid(vMenu.vModal) then return end
            if next(vMenu.tSlotModels) == nil then vMenu:ShowSlotModels(true) end
        end)
    end

    return vMenu

end

-- Changement de résolution : tailles figées en pixels, on reconstruit
-- (après le hook du kit qui recalcule les unités)
hook.Add("OnScreenSizeChanged", "SCC:RebuildLuaMenu", function()
    timer.Simple(0, function()
        local vMenu = SCC.vMainMenu
        if IsValid(vMenu) and vMenu.bSCCLua and not vMenu.bClosing then
            SCC:OpenMainMenuLua(SCC.tChars, true)
        end
    end)
end)
]=])

