-- oink.industries
-- lua source: addons/soldbuch/lua/ww2_soldbuch/cl_render.lua
--[[ ============================================================================
    WW2 SOLDBUCH — cl_render.lua  (CLIENT — palette LIVRE PAPIER, fontes, briques)
    ----------------------------------------------------------------------------
    Rendu "livre" realiste : papier vieilli, encre sombre, accents par camp.
    Les briques sont construites en VGUI docke (alignement propre, edition
    inline). Fournit :
      - WW2_SB.UI.*  : couleurs papier/encre/accent
      - WW2_SB.F.*   : fontes (serif pour le corps, condensé pour titres)
      - WW2_SB.R.*   : Section, Pair, Field, TwoCol, Ribbon, Wrap, Paper, etc.
============================================================================ ]]

WW2_SB = WW2_SB or {}
WW2_SB.R = WW2_SB.R or {}

----------------------------------------------------------------------
-- PALETTE PAPIER
----------------------------------------------------------------------
WW2_SB.UI = WW2_SB.UI or {}
local U = WW2_SB.UI

-- Teintes papier = PAPIER CREME DU SITE (#f2e8d0) pour les deux camps (pages identiques ;
-- seule la couverture change de couleur, comme sur le site).
U.PaperBase = function(side) return Color(242, 232, 208) end   -- #f2e8d0 (site)
U.PaperDark = function(side) return Color(232, 220, 192) end   -- vignettage
U.Cover     = function(side) return side=="us" and Color(70,86,104) or Color(96,68,40) end -- couleurs de couverture du dev (V0) : US #465668 bleu-gris / Axe #604428 brun cuir

U.Ink       = function() return Color(44, 36, 22) end          -- texte imprime site #2c2416
U.InkSoft   = function() return Color(92, 77, 55) end          -- labels (site --text-secondary)
U.InkBlue   = function() return Color(26, 58, 106) end         -- ENCRE BLEUE site #1a3a6a (valeurs)
U.InkFaint  = function() return Color(139, 125, 105) end       -- placeholder gris site #8b7d69
U.Line      = function() return Color(44, 36, 22, 90) end      -- traits/regles
U.FieldBg   = function() return Color(0, 0, 0, 14) end         -- creux d'un champ
U.FieldEdit = function() return Color(255, 252, 240, 70) end   -- champ editable (surbrillance creme)

-- Accent du camp (rouge tampon Axe, bleu encre US), utilise pour liseres/sceaux.
U.Accent = function(side)
    if side == "us" then return Color(52, 78, 120) end
    return Color(140, 36, 30)
end
U.Success = function() return Color(40, 96, 52) end
U.Danger  = function() return Color(150, 40, 32) end

-- 10/11 : la palette sombre des anciennes fenêtres annexes (Background, Panel, Text, Button…) est retirée. Le cadre
-- des fenêtres vient de LimuleLib v3 (cl_soldbuch_ui.lua, couleurs de UI.Colors lues au dessin) ; il ne reste ici
-- que le papier et l'encre des documents.

----------------------------------------------------------------------
-- FONTES — serif "machine a ecrire / registre" pour le papier
----------------------------------------------------------------------
WW2_SB.F = WW2_SB.F or {}
local function Mk(key, font, size, weight)
    local name = "WW2SB_"..key
    surface.CreateFont(name, {font=font, size=size, weight=weight, antialias=true, extended=true})
    WW2_SB.F[key] = name
end
-- Police = Courier New (monospace) = police du carnet du site (soldbuch-book.css) + textures 3D.
Mk("Cover",   "Courier New",      34, 800)
Mk("Title",   "Courier New",      24, 800)
Mk("Head",    "Courier New",      20, 800)
Mk("SubHead", "Courier New",      16, 800)
Mk("Body",    "Courier New",      15, 500)
Mk("Small",   "Courier New",      13, 500)
Mk("Tiny",    "Courier New",      11, 700)
Mk("Label",   "Courier New",      12, 800)   -- labels capitales (monospace gras)
Mk("Hand",    "Segoe Script",     20, 500)   -- valeurs "manuscrites" (realisme 1944 : entrees a la main)
Mk("HandSm",  "Segoe Script",     16, 500)
Mk("Mono",    "Courier New",      16, 700)   -- matricules / tampons
Mk("Stamp",   "Courier New",      18, 800)

----------------------------------------------------------------------
-- TEXTE : wrap multi-lignes
----------------------------------------------------------------------
function WW2_SB.R.Wrap(text, font, maxW)
    text = WW2_SB.Clean(text, "")
    surface.SetFont(font)
    local lines = {}
    for _, paragraph in ipairs(string.Explode("\n", text)) do
        if paragraph == "" then lines[#lines+1] = ""
        else
            local cur = ""
            for _, word in ipairs(string.Explode(" ", paragraph)) do
                local test = cur == "" and word or (cur.." "..word)
                if surface.GetTextSize(test) <= maxW then cur = test
                else if cur ~= "" then lines[#lines+1] = cur end cur = word end
            end
            if cur ~= "" then lines[#lines+1] = cur end
        end
    end
    return lines
end

local R = WW2_SB.R

----------------------------------------------------------------------
-- PAPIER : fond d'une feuille (degrade + grain leger + bord interne)
----------------------------------------------------------------------
function R.PaintPaper(x, y, w, h, side, withSpineShadow, spineOnLeft)
    local base = U.PaperBase(side)
    local dark = U.PaperDark(side)
    -- fond
    surface.SetDrawColor(base); surface.DrawRect(x, y, w, h)
    -- vignettage doux dans les coins
    surface.SetDrawColor(dark.r, dark.g, dark.b, 90)
    surface.DrawRect(x, y, w, 3)
    surface.DrawRect(x, y+h-3, w, 3)
    -- ombre de reliure (cote interne)
    if withSpineShadow then
        for i=0,28 do
            local a = 60 * (1 - i/28)
            surface.SetDrawColor(40, 30, 18, a)
            if spineOnLeft then surface.DrawRect(x+i, y, 1, h)
            else surface.DrawRect(x+w-1-i, y, 1, h) end
        end
    end
end

-- grain discret (appelé avec parcimonie)
function R.Grain(x, y, w, h, amount)
    for i=1,(amount or 50) do
        surface.SetDrawColor(70, 55, 30, math.random(5, 16))
        surface.DrawRect(x+math.random(0,w), y+math.random(0,h), math.random(1,2), math.random(1,2))
    end
end

----------------------------------------------------------------------
-- BRIQUE : titre de section (filet + libelle encre)
----------------------------------------------------------------------
function R.Section(parent, title, side)
    local acc = U.Accent(side)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP); p:SetTall(30); p:DockMargin(0, 10, 0, 8)
    p.Paint = function(self, w, h)
        draw.SimpleText(WW2_SB.Upper(title), WW2_SB.F.SubHead, 0, 2,
            U.Ink(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(acc.r, acc.g, acc.b, 200)
        surface.DrawRect(0, h-4, 46, 2)
        surface.SetDrawColor(70, 60, 45, 90)
        surface.DrawRect(48, h-3, w-48, 1)
    end
    return p
end

----------------------------------------------------------------------
-- BRIQUE : paire label/valeur en LECTURE SEULE — espacement corrige
--   (label au-dessus, valeur dessous, hauteur suffisante, trait fin)
----------------------------------------------------------------------
function R.Pair(parent, label, value)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP); p:SetTall(46); p:DockMargin(0, 0, 0, 6)
    p.Paint = function(self, w, h)
        draw.SimpleText(WW2_SB.Upper(label), WW2_SB.F.Label, 0, 2,
            U.InkSoft(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(WW2_SB.Clean(value, "—"), WW2_SB.F.Hand, 2, 20,
            U.InkBlue(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(70, 60, 45, 70)
        surface.DrawRect(0, h-3, w, 1)
    end
    return p
end

----------------------------------------------------------------------
-- BRIQUE : champ EDITABLE inline sur papier
--   readOnly => rendu papier simple. Sinon DTextEntry "encre sur papier".
----------------------------------------------------------------------
-- [C50] `note` = mention discrète alignée à DROITE de l'intitulé (ex. « Figé — validé le 07/08/1944 »).
-- Sans elle, un champ verrouillé est juste un champ grisé de plus : le porteur croit à un bug.
function R.Field(parent, label, value, readOnly, tall, multiline, ph, note)
    tall = tall or 30
    local labelH = 18
    local wrap = vgui.Create("Panel", parent)
    wrap:Dock(TOP); wrap:DockMargin(0,0,0,10)
    wrap:SetTall(labelH + tall)
    wrap.Paint = function(self, w, h)
        draw.SimpleText(WW2_SB.Upper(label), WW2_SB.F.Label, 0, 0,
            U.InkSoft(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if note and note ~= "" then
            draw.SimpleText(note, WW2_SB.F.Tiny, w - 2, 3, Color(140, 60, 42, 215),
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end

    if readOnly or not (WW2_SB.K and WW2_SB.K.UIv3()) then
        local box = vgui.Create("Panel", wrap)
        box:Dock(FILL); box:DockMargin(0, labelH, 0, 0)
        box.Paint = function(self, w, h)
            surface.SetDrawColor(U.FieldBg()); surface.DrawRect(0,0,w,h)
            surface.SetDrawColor(70,60,45,90); surface.DrawRect(0, h-1, w, 1)
            if multiline then
                local lines = R.Wrap(value, WW2_SB.F.Body, w-12)
                for i, ln in ipairs(lines) do
                    if 4 + i*20 > h then break end
                    draw.SimpleText(ln, WW2_SB.F.Body, 6, 4 + (i-1)*20, U.Ink(),
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                end
            else
                draw.SimpleText(WW2_SB.Clean(value, "—"), WW2_SB.F.Hand, 6, h/2,
                    U.InkBlue(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        return nil
    end

    -- 10/11 : le champ est un LimuleUIEntry de la lib, dessiné à l'encre sur le papier (K.Champ, cl_soldbuch_ui.lua) :
    -- creux crème, ligne à remplir, texte d'attente en encre pâle. Clic droit = fermer le livret (pas de menu du
    -- jeu ; copier-coller = Ctrl+C / Ctrl+V).
    local K = WW2_SB.K
    local e = K.Champ(K.UIv3(), wrap, multiline, WW2_SB.F.Body, K.P.axe)
    e:Dock(FILL); e:DockMargin(0, labelH, 0, 0)
    e:SetText(value or "")
    if ph and ph ~= "" then e:SetPlaceholderText(ph) end
    return e
end

----------------------------------------------------------------------
-- BRIQUE : deux colonnes
----------------------------------------------------------------------
function R.TwoCol(parent, gap, tall)
    gap = gap or 16
    local row = vgui.Create("Panel", parent)
    row:Dock(TOP); row:SetTall(tall or 60); row.Paint = nil
    local left = vgui.Create("Panel", row);  left:Dock(LEFT);  left.Paint = nil
    local right = vgui.Create("Panel", row); right:Dock(RIGHT); right.Paint = nil
    row.PerformLayout = function(self, w, h)
        local cw = math.floor((w - gap) / 2)
        left:SetWide(cw); right:SetWide(cw)
    end
    return left, right, row
end

----------------------------------------------------------------------
-- RUBANS de medailles (couleurs historiques)
----------------------------------------------------------------------
function R.Ribbon(x, y, w, h, pattern, a)
    pattern = pattern or {Color(95,35,30), Color(220,210,160), Color(40,65,95)}
    a = a or 255
    local n = #pattern
    local segW = w / math.max(n, 1)
    for i, col in ipairs(pattern) do
        surface.SetDrawColor(col.r, col.g, col.b, a)
        surface.DrawRect(x + (i-1)*segW, y, math.ceil(segW), h)
    end
    surface.SetDrawColor(30,25,18,220); surface.DrawOutlinedRect(x, y, w, h, 1)
    surface.SetDrawColor(255,255,255,40); surface.DrawRect(x, y, w, 2)
end

----------------------------------------------------------------------
-- [C53-2] LÉGENDES DE MARQUES — anti-chevauchement
-- Sous chaque tampon ou signature apposé, on inscrit qui a signé et quand. Avec un tampon
-- de 92 px et deux lignes espacées de 10 px, deux marques posées côte à côte rendaient les
-- mentions illisibles — surtout sur les laissez-passer et les accès refusés, là où on en
-- accumule le plus.
--
-- Deux corrections combinées :
--   1. nom et date tiennent sur UNE ligne (« Nom · 07-08-1944 21:15 ») — moitié moins de hauteur ;
--   2. si la place est déjà prise, la légende DESCEND jusqu'à trouver un creux.
--
-- Usage, dans un Paint :
--     local place = R.LabelStacker()
--     place(cx, cy + 44, "Nom · date", col, maxW)
-- Le placeur est recréé à chaque frame : il ne mémorise rien entre deux rendus.
----------------------------------------------------------------------
function R.LabelStacker()
    local used = {}   -- rectangles déjà occupés dans CETTE frame
    return function(cx, y, txt, col, maxW)
        if not (isstring(txt) and txt ~= "") then return end
        surface.SetFont(WW2_SB.F.Tiny)
        -- Tronque au lieu de déborder de la page.
        -- ⚠️ On repart TOUJOURS de la chaîne d'origine (`base`) : la version naïve recoupait `txt`
        -- déjà suffixé de « … », or « … » fait 3 OCTETS en UTF-8 et `string.sub` compte en octets.
        -- On rognait donc l'ellipsis au lieu du texte, la chaîne grandissait d'un octet par tour et
        -- la boucle ne terminait JAMAIS — gel complet du client, dans un Paint.
        if maxW and maxW > 24 and surface.GetTextSize(txt) > maxW then
            local base = txt
            local n = #base
            while n > 1 do
                n = n - 1
                -- reculer jusqu'à une frontière de caractère (ne pas couper un octet de continuation)
                while n > 1 and bit.band(string.byte(base, n + 1) or 0, 0xC0) == 0x80 do n = n - 1 end
                txt = string.sub(base, 1, n) .. "…"
                if surface.GetTextSize(txt) <= maxW then break end
            end
        end
        local tw, th = surface.GetTextSize(txt)
        local x1, x2 = cx - tw * 0.5, cx + tw * 0.5
        -- descend tant que ça recouvre une légende déjà posée (8 essais : au-delà, on laisse)
        for _ = 1, 8 do
            local hit = false
            for _, r in ipairs(used) do
                if x1 < r.x2 + 4 and x2 > r.x1 - 4 and y < r.y2 + 2 and y + th > r.y1 - 2 then
                    hit = true break
                end
            end
            if not hit then break end
            y = y + th + 2
        end
        used[#used + 1] = { x1 = x1, x2 = x2, y1 = y, y2 = y + th }
        draw.SimpleText(txt, WW2_SB.F.Tiny, cx, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
end

-- Assemble « Nom · date » en une seule mention, en tolérant l'absence de l'un ou de l'autre.
function R.MarkLabel(name, date)
    local who  = (isstring(name) and name ~= "") and name or nil
    local when = (isstring(date) and date ~= "") and ((WW2_SB.RPFormat and WW2_SB.RPFormat(date)) or date) or nil
    if who and when then return who .. "  ·  " .. when end
    return who or when or ""
end

----------------------------------------------------------------------
-- TAMPON encreur (cercle + texte), pour pages controles/couverture
----------------------------------------------------------------------
function R.Stamp(cx, cy, title, sub, side)
    local col = U.Accent(side)
    surface.DrawCircle(cx, cy, 46, col.r, col.g, col.b, 150)
    surface.DrawCircle(cx, cy, 39, col.r, col.g, col.b, 110)
    draw.SimpleText(WW2_SB.Upper(title or ""), WW2_SB.F.Stamp, cx, cy-10,
        Color(col.r, col.g, col.b, 210), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(WW2_SB.Upper(sub or ""), WW2_SB.F.Tiny, cx, cy+12,
        Color(col.r, col.g, col.b, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

